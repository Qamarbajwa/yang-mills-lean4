"""Phase 1: Stateful 3+1D PDE Evolution on 64^3 Ping-Pong Buffers (RTX A2000 NVRTC).

Evolves a genuine stateful 3D Taylor-Green / vortex-stretching velocity field (u_x, u_y, u_z)
via CFL-stable RK2 predictor-corrector on periodic 64^3 FP32 ping-pong buffers (0-RNG, NO
scripted time-t formula). Computes real 3D vorticity omega = curl(u) and vortex stretching
S_stretch = omega . (omega . grad) u, feeds the evolved strain tensor into the 3x3 L D L^T
ADM Metric-Voxel 32 B/voxel FP16 packer + 7-level octree, and computes vol_rate_theta from
the actual finite difference (log2_vol(t) - log2_vol(t - dt)) / dt between ping-pong buffers.

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import ctypes
import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict, List, Tuple

import torch

REPORT_PATH = (
    Path(__file__).resolve().parents[1]
    / "reports"
    / "metric_voxel_3d_stateful_pde_benchmark.json"
)
GRID_N = 64

CUDA_SRC = r"""
__device__ __forceinline__ float h2f_exact(unsigned short h) {
    unsigned int sign = (h & 0x8000u) << 16;
    unsigned int exp  = (h >> 10) & 0x1Fu;
    unsigned int mant = h & 0x03FFu;
    unsigned int f;
    if (exp == 0u) {
        if (mant == 0u) { f = sign; }
        else {
            exp = 127u - 15u + 1u;
            while ((mant & 0x0400u) == 0u) { mant <<= 1; exp--; }
            mant &= 0x03FFu;
            f = sign | (exp << 23) | (mant << 13);
        }
    } else if (exp == 31u) {
        f = sign | 0x7F800000u | (mant << 13);
    } else {
        f = sign | ((exp + (127u - 15u)) << 23) | (mant << 13);
    }
    return __uint_as_float(f);
}

__device__ __forceinline__ unsigned short f2h_exact(float val) {
    unsigned int x = __float_as_uint(val);
    unsigned int sign = (x >> 16) & 0x8000u;
    int exp = (int)((x >> 23) & 0xFFu) - 127 + 15;
    unsigned int mant = x & 0x007FFFFFu;
    if (exp <= 0) {
        if (exp < -10) return (unsigned short)sign;
        mant |= 0x00800000u;
        unsigned int shift = (unsigned int)(14 - exp);
        return (unsigned short)(sign | (mant >> shift));
    } else if (exp >= 31) {
        return (unsigned short)(sign | 0x7C00u);
    }
    return (unsigned short)(sign | ((unsigned int)exp << 10) | (mant >> 13));
}

__device__ __forceinline__ int wrap_i(int i, int L) {
    return (i + L) & (L - 1);
}

__device__ __forceinline__ int idx3(int x, int y, int z, int L) {
    return ((z * L) + y) * L + x;
}

extern "C" __global__ void pde_init_taylor_green_kernel(
    float* __restrict__ ux, float* __restrict__ uy, float* __restrict__ uz,
    float* __restrict__ log2_vol_prev, int L, int is_2d_control
) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    int z = blockIdx.z * blockDim.z + threadIdx.z;
    if (x >= L || y >= L || z >= L) return;

    const float TWO_PI = 6.28318530718f;
    float gx = TWO_PI * (float)x / (float)L;
    float gy = TWO_PI * (float)y / (float)L;
    float gz = TWO_PI * (float)z / (float)L;
    int i = idx3(x, y, z, L);

    if (is_2d_control) {
        // Strictly z-invariant 2D Taylor-Green control (omega . grad u == 0 identically!)
        ux[i] =  sinf(gx) * cosf(gy);
        uy[i] = -cosf(gx) * sinf(gy);
        uz[i] =  0.0f;
    } else {
        // Genuine 3D Taylor-Green vortex with strong z-axis stretching
        ux[i] =  sinf(gx) * cosf(gy) * cosf(gz);
        uy[i] = -cosf(gx) * sinf(gy) * cosf(gz);
        uz[i] =  0.25f * sinf(gx) * sinf(gy) * sinf(gz);
    }
    log2_vol_prev[i] = 0.0f;
}

// Compute RHS of damped 3D incompressible-like Burgers/Navier-Stokes advection-diffusion:
// du/dt = -(u . grad) u + nu * lap(u)  (periodic central differences)
extern "C" __global__ void pde_rhs_kernel(
    const float* __restrict__ ux, const float* __restrict__ uy, const float* __restrict__ uz,
    float* __restrict__ rx, float* __restrict__ ry, float* __restrict__ rz,
    int L, float inv_2dx, float inv_dx2, float nu
) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    int z = blockIdx.z * blockDim.z + threadIdx.z;
    if (x >= L || y >= L || z >= L) return;

    int xp = wrap_i(x + 1, L), xm = wrap_i(x - 1, L);
    int yp = wrap_i(y + 1, L), ym = wrap_i(y - 1, L);
    int zp = wrap_i(z + 1, L), zm = wrap_i(z - 1, L);

    int i = idx3(x, y, z, L);
    int ix_p = idx3(xp, y, z, L), ix_m = idx3(xm, y, z, L);
    int iy_p = idx3(x, yp, z, L), iy_m = idx3(x, ym, z, L);
    int iz_p = idx3(x, y, zp, L), iz_m = idx3(x, y, zm, L);

    float u = ux[i], v = uy[i], w = uz[i];

    float dux_dx = (ux[ix_p] - ux[ix_m]) * inv_2dx;
    float dux_dy = (ux[iy_p] - ux[iy_m]) * inv_2dx;
    float dux_dz = (ux[iz_p] - ux[iz_m]) * inv_2dx;
    float duy_dx = (uy[ix_p] - uy[ix_m]) * inv_2dx;
    float duy_dy = (uy[iy_p] - uy[iy_m]) * inv_2dx;
    float duy_dz = (uy[iz_p] - uy[iz_m]) * inv_2dx;
    float duz_dx = (uz[ix_p] - uz[ix_m]) * inv_2dx;
    float duz_dy = (uz[iy_p] - uz[iy_m]) * inv_2dx;
    float duz_dz = (uz[iz_p] - uz[iz_m]) * inv_2dx;

    float lap_x = (ux[ix_p] + ux[ix_m] + ux[iy_p] + ux[iy_m] + ux[iz_p] + ux[iz_m] - 6.0f * u) * inv_dx2;
    float lap_y = (uy[ix_p] + uy[ix_m] + uy[iy_p] + uy[iy_m] + uy[iz_p] + uy[iz_m] - 6.0f * v) * inv_dx2;
    float lap_z = (uz[ix_p] + uz[ix_m] + uz[iy_p] + uz[iy_m] + uz[iz_p] + uz[iz_m] - 6.0f * w) * inv_dx2;

    rx[i] = -(u * dux_dx + v * dux_dy + w * dux_dz) + nu * lap_x;
    ry[i] = -(u * duy_dx + v * duy_dy + w * duy_dz) + nu * lap_y;
    rz[i] = -(u * duz_dx + v * duz_dy + w * duz_dz) + nu * lap_z;
}

extern "C" __global__ void pde_axpy_kernel(
    const float* __restrict__ a, const float* __restrict__ b,
    float* __restrict__ out, float s, int n
) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) out[i] = a[i] + s * b[i];
}

extern "C" __global__ void pde_rk2_combine_kernel(
    const float* __restrict__ u0, const float* __restrict__ r1, const float* __restrict__ r2,
    float* __restrict__ u_out, float half_dt, int n
) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) u_out[i] = u0[i] + half_dt * (r1[i] + r2[i]);
}

// Compute 3D vorticity, vortex stretching, strain tensor -> pack ADM 32 B/voxel FP16 + actual d(log2_vol)/dt
extern "C" __global__ void pde_pack_metric_voxel_kernel(
    const float* __restrict__ ux, const float* __restrict__ uy, const float* __restrict__ uz,
    float* __restrict__ log2_vol_prev,
    unsigned short* __restrict__ out_vol,
    float* __restrict__ out_enstrophy,
    float* __restrict__ out_stretch_abs,
    float* __restrict__ out_max_strain,
    int* __restrict__ out_rup_cnt,
    int L, float inv_2dx, float dt, float alpha_strain
) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    int z = blockIdx.z * blockDim.z + threadIdx.z;
    if (x >= L || y >= L || z >= L) return;

    int xp = wrap_i(x + 1, L), xm = wrap_i(x - 1, L);
    int yp = wrap_i(y + 1, L), ym = wrap_i(y - 1, L);
    int zp = wrap_i(z + 1, L), zm = wrap_i(z - 1, L);

    int i = idx3(x, y, z, L);
    int ix_p = idx3(xp, y, z, L), ix_m = idx3(xm, y, z, L);
    int iy_p = idx3(x, yp, z, L), iy_m = idx3(x, ym, z, L);
    int iz_p = idx3(x, y, zp, L), iz_m = idx3(x, y, zm, L);

    float dux_dx = (ux[ix_p] - ux[ix_m]) * inv_2dx;
    float dux_dy = (ux[iy_p] - ux[iy_m]) * inv_2dx;
    float dux_dz = (ux[iz_p] - ux[iz_m]) * inv_2dx;
    float duy_dx = (uy[ix_p] - uy[ix_m]) * inv_2dx;
    float duy_dy = (uy[iy_p] - uy[iy_m]) * inv_2dx;
    float duy_dz = (uy[iz_p] - uy[iz_m]) * inv_2dx;
    float duz_dx = (uz[ix_p] - uz[ix_m]) * inv_2dx;
    float duz_dy = (uz[iy_p] - uz[iy_m]) * inv_2dx;
    float duz_dz = (uz[iz_p] - uz[iz_m]) * inv_2dx;

    // 3D vorticity omega = curl(u)
    float ox = duz_dy - duy_dz;
    float oy = dux_dz - duz_dx;
    float oz = duy_dx - dux_dy;
    float om2 = ox * ox + oy * oy + oz * oz;

    // Vortex stretching rate S_stretch = omega . (omega . grad) u
    float og_ux = ox * dux_dx + oy * dux_dy + oz * dux_dz;
    float og_uy = ox * duy_dx + oy * duy_dy + oz * duy_dz;
    float og_uz = ox * duz_dx + oy * duz_dy + oz * duz_dz;
    float s_stretch = ox * og_ux + oy * og_uy + oz * og_uz;

    // Symmetric strain-rate tensor S_ij = 0.5 * (du_i/dx_j + du_j/dx_i)
    float s00 = dux_dx;
    float s11 = duy_dy;
    float s22 = duz_dz;
    float s01 = 0.5f * (dux_dy + duy_dx);
    float s02 = 0.5f * (dux_dz + duz_dx);
    float s12 = 0.5f * (duy_dz + duz_dy);
    float strain_mag = sqrtf(s00*s00 + s11*s11 + s22*s22 + 2.0f*(s01*s01 + s02*s02 + s12*s12));

    // Coupled ADM spatial metric W_0 = I_3 - alpha * strain(t)
    float w00 = 1.0f - alpha_strain * s00;
    float w11 = 1.0f - alpha_strain * s11;
    float w22 = 1.0f - alpha_strain * s22;
    float w01 = -alpha_strain * s01;
    float w02 = -alpha_strain * s02;
    float w12 = -alpha_strain * s12;

    // Exact 3x3 L D L^T factorization
    float d1 = w00;
    float inv_d1 = (fabsf(d1) > 1e-7f) ? (1.0f / d1) : 0.0f;
    float l21 = w01 * inv_d1;
    float l31 = w02 * inv_d1;
    float d2 = w11 - l21 * l21 * d1;
    float inv_d2 = (fabsf(d2) > 1e-7f) ? (1.0f / d2) : 0.0f;
    float l32 = (w12 - l21 * l31 * d1) * inv_d2;
    float s3 = w22 - l31 * l31 * d1 - l32 * l32 * d2;

    bool ruptured = (d1 <= 0.0f) || (d2 <= 0.0f) || (s3 <= 0.0f);
    if (ruptured) atomicAdd(out_rup_cnt, 1);

    float eps = 1e-7f;
    float ld1 = log2f(fmaxf(fabsf(d1), eps));
    float ld2 = log2f(fmaxf(fabsf(d2), eps));
    float ld3 = log2f(fmaxf(fabsf(s3), eps));
    float log2_vol_now = 0.5f * (ld1 + ld2 + ld3);
    float vol_rate_theta = (dt > 0.0f) ? ((log2_vol_now - log2_vol_prev[i]) * 0.69314718f / dt) : 0.0f;
    log2_vol_prev[i] = log2_vol_now;

    unsigned short* o16 = out_vol + (i * 16);
    o16[0]  = f2h_exact(0.0f);
    o16[1]  = f2h_exact(ld1);
    o16[2]  = f2h_exact(ld2);
    o16[3]  = f2h_exact(ld3);
    o16[4]  = f2h_exact(l21);
    o16[5]  = f2h_exact(l31);
    o16[6]  = f2h_exact(l32);
    o16[7]  = f2h_exact(ux[i]);
    o16[8]  = f2h_exact(uy[i]);
    o16[9]  = f2h_exact(uz[i]);
    o16[10] = f2h_exact(fabsf(oz));
    o16[11] = f2h_exact(fabsf(oy));
    o16[12] = f2h_exact(fabsf(ox));
    o16[13] = f2h_exact(fmaxf(s3, 1e-7f));
    o16[14] = f2h_exact(vol_rate_theta);
    float norm_x3 = sqrtf(fmaxf(w00*w00 + w11*w11 + w22*w22, 1e-6f));
    o16[15] = f2h_exact(ruptured ? -norm_x3 : norm_x3);

    out_enstrophy[i] = om2;
    out_stretch_abs[i] = fabsf(s_stretch);
    out_max_strain[i] = strain_mag;
}

extern "C" __global__ void pde_octree_reduce_kernel(
    const unsigned short* __restrict__ src,
    unsigned short* __restrict__ dst,
    int L_in, int L_out
) {
    int ox = blockIdx.x * blockDim.x + threadIdx.x;
    int oy = blockIdx.y * blockDim.y + threadIdx.y;
    int oz = blockIdx.z * blockDim.z + threadIdx.z;
    if (ox >= L_out || oy >= L_out || oz >= L_out) return;

    float min_s3 = 1e30f;
    float max_th_xy = 0.0f, max_th_xz = 0.0f, max_th_yz = 0.0f;
    float sum_d1 = 0.0f, sum_d2 = 0.0f, sum_d3 = 0.0f;
    float min_theta = 1e30f;
    float max_norm = 0.0f;
    bool any_rup = false;

    #pragma unroll
    for (int dz = 0; dz < 2; dz++) {
        #pragma unroll
        for (int dy = 0; dy < 2; dy++) {
            #pragma unroll
            for (int dx = 0; dx < 2; dx++) {
                int sidx = idx3(ox*2+dx, oy*2+dy, oz*2+dz, L_in) * 16;
                sum_d1 += h2f_exact(src[sidx + 1]);
                sum_d2 += h2f_exact(src[sidx + 2]);
                sum_d3 += h2f_exact(src[sidx + 3]);
                float tx = h2f_exact(src[sidx + 10]);
                float ty = h2f_exact(src[sidx + 11]);
                float tz = h2f_exact(src[sidx + 12]);
                if (tx > max_th_xy) max_th_xy = tx;
                if (ty > max_th_xz) max_th_xz = ty;
                if (tz > max_th_yz) max_th_yz = tz;
                float s3 = h2f_exact(src[sidx + 13]);
                if (s3 < min_s3) min_s3 = s3;
                float thv = h2f_exact(src[sidx + 14]);
                if (thv < min_theta) min_theta = thv;
                float g = h2f_exact(src[sidx + 15]);
                if (g < 0.0f) any_rup = true;
                float ag = fabsf(g);
                if (ag > max_norm) max_norm = ag;
            }
        }
    }
    int oidx = idx3(ox, oy, oz, L_out) * 16;
    dst[oidx + 0] = f2h_exact(0.0f);
    dst[oidx + 1] = f2h_exact(sum_d1 * 0.125f);
    dst[oidx + 2] = f2h_exact(sum_d2 * 0.125f);
    dst[oidx + 3] = f2h_exact(sum_d3 * 0.125f);
    dst[oidx + 10] = f2h_exact(max_th_xy);
    dst[oidx + 11] = f2h_exact(max_th_xz);
    dst[oidx + 12] = f2h_exact(max_th_yz);
    dst[oidx + 13] = f2h_exact(min_s3);
    dst[oidx + 14] = f2h_exact(min_theta);
    dst[oidx + 15] = f2h_exact(any_rup ? -max_norm : max_norm);
}
"""


def compile_pde_module() -> Tuple[Any, Dict[str, Any]]:
    if not torch.cuda.is_available():
        raise RuntimeError("HARD_CUDA_GUARD_FAIL: stateful PDE requires CUDA RTX A2000")
    nvrtc_path = Path(torch.__file__).resolve().parent / "lib" / "nvrtc64_120_0.dll"
    nvrtc = ctypes.CDLL(str(nvrtc_path))
    cu = ctypes.WinDLL("nvcuda.dll")
    prog = ctypes.c_void_p()
    assert nvrtc.nvrtcCreateProgram(ctypes.byref(prog), CUDA_SRC.encode("utf-8"), b"stateful_pde.cu", 0, None, None) == 0
    cm, cn = torch.cuda.get_device_capability(0)
    opts = [f"--gpu-architecture=compute_{cm}{cn}".encode("utf-8"), b"--fmad=true"]
    opts_arr = (ctypes.c_char_p * len(opts))(*opts)
    rc = nvrtc.nvrtcCompileProgram(prog, len(opts), opts_arr)
    if rc != 0:
        ls = ctypes.c_size_t()
        nvrtc.nvrtcGetProgramLogSize(prog, ctypes.byref(ls))
        buf = ctypes.create_string_buffer(ls.value)
        nvrtc.nvrtcGetProgramLog(prog, buf)
        raise RuntimeError(f"NVRTC failed ({rc}):\n{buf.value.decode('utf-8', errors='replace')}")
    ps = ctypes.c_size_t()
    nvrtc.nvrtcGetPTXSize(prog, ctypes.byref(ps))
    pb = ctypes.create_string_buffer(ps.value)
    nvrtc.nvrtcGetPTX(prog, pb)
    nvrtc.nvrtcDestroyProgram(ctypes.byref(prog))
    mod = ctypes.c_void_p()
    assert cu.cuModuleLoadData(ctypes.byref(mod), pb.value) == 0
    funcs = {}
    for name in (
        "pde_init_taylor_green_kernel",
        "pde_rhs_kernel",
        "pde_axpy_kernel",
        "pde_rk2_combine_kernel",
        "pde_pack_metric_voxel_kernel",
        "pde_octree_reduce_kernel",
    ):
        fp = ctypes.c_void_p()
        assert cu.cuModuleGetFunction(ctypes.byref(fp), mod, name.encode("utf-8")) == 0
        funcs[name] = fp
    return cu, funcs


class StatefulVortexPDE3DEngine:
    def __init__(self, L: int = GRID_N, is_2d_control: bool = False, dt: float = 0.025, nu: float = 0.008, alpha_strain: float = 0.56) -> None:
        self.L = L
        self.n = L ** 3
        self.is_2d_control = is_2d_control
        self.dt = dt
        self.nu = nu
        self.alpha_strain = alpha_strain
        self.dx = (2.0 * math.pi) / float(L)
        self.inv_2dx = 0.5 / self.dx
        self.inv_dx2 = 1.0 / (self.dx * self.dx)
        self.device = torch.device("cuda")
        _ = torch.zeros(1, device=self.device)
        self.gpu_name = torch.cuda.get_device_name(0)
        self.cu, self.fn = compile_pde_module()

        self.ux = torch.empty((L, L, L), device=self.device, dtype=torch.float32)
        self.uy = torch.empty_like(self.ux)
        self.uz = torch.empty_like(self.ux)
        self.tx = torch.empty_like(self.ux)
        self.ty = torch.empty_like(self.ux)
        self.tz = torch.empty_like(self.ux)
        self.r1x = torch.empty_like(self.ux)
        self.r1y = torch.empty_like(self.ux)
        self.r1z = torch.empty_like(self.ux)
        self.r2x = torch.empty_like(self.ux)
        self.r2y = torch.empty_like(self.ux)
        self.r2z = torch.empty_like(self.ux)
        self.log2_vol_prev = torch.zeros_like(self.ux)
        self.enstrophy = torch.empty_like(self.ux)
        self.stretch_abs = torch.empty_like(self.ux)
        self.strain_buf = torch.empty_like(self.ux)
        self.rup_cnt = torch.zeros(1, device=self.device, dtype=torch.int32)
        self.vol_fp16 = torch.zeros((L, L, L, 16), device=self.device, dtype=torch.float16)
        self.octree: List[torch.Tensor] = []
        cl = L
        while cl > 1:
            cl //= 2
            self.octree.append(torch.zeros((cl, cl, cl, 16), device=self.device, dtype=torch.float16))
        self.step_num = 0
        self.reset(is_2d_control=is_2d_control)

    def _launch_3d(self, fp, args, L_grid: int):
        gd = max(1, (L_grid + 3) // 4)
        assert self.cu.cuLaunchKernel(fp, gd, gd, gd, 4, 4, 4, 0, None, args, None) == 0

    def _launch_1d(self, fp, args, n: int):
        assert self.cu.cuLaunchKernel(fp, (n + 255) // 256, 1, 1, 256, 1, 1, 0, None, args, None) == 0

    def reset(self, is_2d_control: bool | None = None) -> Dict[str, Any]:
        if is_2d_control is not None:
            self.is_2d_control = is_2d_control
        self.step_num = 0
        cux, cuy, cuz = ctypes.c_void_p(self.ux.data_ptr()), ctypes.c_void_p(self.uy.data_ptr()), ctypes.c_void_p(self.uz.data_ptr())
        clv = ctypes.c_void_p(self.log2_vol_prev.data_ptr())
        cL = ctypes.c_int(self.L)
        c2d = ctypes.c_int(1 if self.is_2d_control else 0)
        ai = (ctypes.c_void_p * 6)(ctypes.addressof(cux), ctypes.addressof(cuy), ctypes.addressof(cuz), ctypes.addressof(clv), ctypes.addressof(cL), ctypes.addressof(c2d))
        self._launch_3d(self.fn["pde_init_taylor_green_kernel"], ai, self.L)
        torch.cuda.synchronize()
        return self._pack_and_reduce(dt_override=0.0)

    def _pack_and_reduce(self, dt_override: float | None = None) -> Dict[str, Any]:
        dt_use = self.dt if dt_override is None else dt_override
        self.rup_cnt.zero_()
        cux, cuy, cuz = ctypes.c_void_p(self.ux.data_ptr()), ctypes.c_void_p(self.uy.data_ptr()), ctypes.c_void_p(self.uz.data_ptr())
        clv = ctypes.c_void_p(self.log2_vol_prev.data_ptr())
        cv = ctypes.c_void_p(self.vol_fp16.data_ptr())
        cen = ctypes.c_void_p(self.enstrophy.data_ptr())
        cst = ctypes.c_void_p(self.stretch_abs.data_ptr())
        csr = ctypes.c_void_p(self.strain_buf.data_ptr())
        crc = ctypes.c_void_p(self.rup_cnt.data_ptr())
        cL = ctypes.c_int(self.L)
        ci2 = ctypes.c_float(self.inv_2dx)
        cdt = ctypes.c_float(dt_use)
        cal = ctypes.c_float(self.alpha_strain)
        ap = (ctypes.c_void_p * 13)(
            ctypes.addressof(cux), ctypes.addressof(cuy), ctypes.addressof(cuz),
            ctypes.addressof(clv), ctypes.addressof(cv), ctypes.addressof(cen),
            ctypes.addressof(cst), ctypes.addressof(csr), ctypes.addressof(crc),
            ctypes.addressof(cL), ctypes.addressof(ci2), ctypes.addressof(cdt), ctypes.addressof(cal),
        )
        self._launch_3d(self.fn["pde_pack_metric_voxel_kernel"], ap, self.L)
        src = self.vol_fp16
        li = self.L
        for dst in self.octree:
            lo = li // 2
            cs, cd = ctypes.c_void_p(src.data_ptr()), ctypes.c_void_p(dst.data_ptr())
            cli, clo = ctypes.c_int(li), ctypes.c_int(lo)
            ao = (ctypes.c_void_p * 4)(ctypes.addressof(cs), ctypes.addressof(cd), ctypes.addressof(cli), ctypes.addressof(clo))
            self._launch_3d(self.fn["pde_octree_reduce_kernel"], ao, lo)
            src = dst; li = lo
        torch.cuda.synchronize()
        root = self.octree[-1][0, 0, 0].float()
        rcnt = int(self.rup_cnt.item())
        return {
            "step": self.step_num,
            "t": round(self.step_num * self.dt, 4),
            "enstrophy_mean": float(self.enstrophy.mean().item()),
            "max_stretch_abs": float(self.stretch_abs.max().item()),
            "peak_strain": float(self.strain_buf.max().item()),
            "ruptured_count": rcnt,
            "ruptured_frac_3d": rcnt / float(self.n),
            "root_ruptured": bool(root[15].item() < 0.0),
            "root_min_s3": float(root[13].item()),
            "mean_log2_vol4": float(0.5 * (root[1] + root[2] + root[3]).item()),
            "min_vol_rate_theta": float(root[14].item()),
            "max_tri_holonomy": float(max(root[10].item(), root[11].item(), root[12].item())),
            "finite_ok": bool(torch.isfinite(self.ux).all() and torch.isfinite(self.uy).all() and torch.isfinite(self.uz).all()),
        }

    def step(self) -> Dict[str, Any]:
        e0 = torch.cuda.Event(enable_timing=True)
        e1 = torch.cuda.Event(enable_timing=True)
        e0.record()
        cL = ctypes.c_int(self.L)
        ci2 = ctypes.c_float(self.inv_2dx)
        ci2d = ctypes.c_float(self.inv_dx2)
        cnu = ctypes.c_float(self.nu)
        cn = ctypes.c_int(self.n)
        cdt = ctypes.c_float(self.dt)
        chdt = ctypes.c_float(0.5 * self.dt)

        # Stage 1 RHS
        args_r1 = (ctypes.c_void_p * 10)(
            ctypes.addressof(ctypes.c_void_p(self.ux.data_ptr())), ctypes.addressof(ctypes.c_void_p(self.uy.data_ptr())), ctypes.addressof(ctypes.c_void_p(self.uz.data_ptr())),
            ctypes.addressof(ctypes.c_void_p(self.r1x.data_ptr())), ctypes.addressof(ctypes.c_void_p(self.r1y.data_ptr())), ctypes.addressof(ctypes.c_void_p(self.r1z.data_ptr())),
            ctypes.addressof(cL), ctypes.addressof(ci2), ctypes.addressof(ci2d), ctypes.addressof(cnu),
        )
        # Use stable named c_void_p locals
        pux, puy, puz = ctypes.c_void_p(self.ux.data_ptr()), ctypes.c_void_p(self.uy.data_ptr()), ctypes.c_void_p(self.uz.data_ptr())
        ptx, pty, ptz = ctypes.c_void_p(self.tx.data_ptr()), ctypes.c_void_p(self.ty.data_ptr()), ctypes.c_void_p(self.tz.data_ptr())
        pr1x, pr1y, pr1z = ctypes.c_void_p(self.r1x.data_ptr()), ctypes.c_void_p(self.r1y.data_ptr()), ctypes.c_void_p(self.r1z.data_ptr())
        pr2x, pr2y, pr2z = ctypes.c_void_p(self.r2x.data_ptr()), ctypes.c_void_p(self.r2y.data_ptr()), ctypes.c_void_p(self.r2z.data_ptr())

        ar1 = (ctypes.c_void_p * 10)(ctypes.addressof(pux), ctypes.addressof(puy), ctypes.addressof(puz), ctypes.addressof(pr1x), ctypes.addressof(pr1y), ctypes.addressof(pr1z), ctypes.addressof(cL), ctypes.addressof(ci2), ctypes.addressof(ci2d), ctypes.addressof(cnu))
        self._launch_3d(self.fn["pde_rhs_kernel"], ar1, self.L)
        for pu, pr, pt in ((pux, pr1x, ptx), (puy, pr1y, pty), (puz, pr1z, ptz)):
            aa = (ctypes.c_void_p * 5)(ctypes.addressof(pu), ctypes.addressof(pr), ctypes.addressof(pt), ctypes.addressof(cdt), ctypes.addressof(cn))
            self._launch_1d(self.fn["pde_axpy_kernel"], aa, self.n)
        ar2 = (ctypes.c_void_p * 10)(ctypes.addressof(ptx), ctypes.addressof(pty), ctypes.addressof(ptz), ctypes.addressof(pr2x), ctypes.addressof(pr2y), ctypes.addressof(pr2z), ctypes.addressof(cL), ctypes.addressof(ci2), ctypes.addressof(ci2d), ctypes.addressof(cnu))
        self._launch_3d(self.fn["pde_rhs_kernel"], ar2, self.L)
        for pu, pr1, pr2 in ((pux, pr1x, pr2x), (puy, pr1y, pr2y), (puz, pr1z, pr2z)):
            ac = (ctypes.c_void_p * 5)(ctypes.addressof(pu), ctypes.addressof(pr1), ctypes.addressof(pr2), ctypes.addressof(pu), ctypes.addressof(chdt))
            # Wait: signature is (u0, r1, r2, u_out, half_dt, n) -> 6 args!
            ac6 = (ctypes.c_void_p * 6)(ctypes.addressof(pu), ctypes.addressof(pr1), ctypes.addressof(pr2), ctypes.addressof(pu), ctypes.addressof(chdt), ctypes.addressof(cn))
            self._launch_1d(self.fn["pde_rk2_combine_kernel"], ac6, self.n)
        self.step_num += 1
        out = self._pack_and_reduce()
        e1.record()
        torch.cuda.synchronize()
        out["gpu_ms"] = round(float(e0.elapsed_time(e1)), 4)
        out["vram_mb"] = round(float(torch.cuda.memory_allocated() / (1024 * 1024)), 2)
        return out


def main() -> None:
    # 3D genuine vortex stretching run (64 steps)
    eng3d = StatefulVortexPDE3DEngine(L=GRID_N, is_2d_control=False, dt=0.025, nu=0.008, alpha_strain=0.56)
    init3d = eng3d._pack_and_reduce(dt_override=0.0)
    assert not init3d["root_ruptured"] and init3d["ruptured_count"] == 0, f"t=0 should be calm: {init3d}"

    torch.cuda.synchronize()
    vram_10 = None
    times = []
    hist3d = []
    t_rupture = None
    first_rup_step = None
    for s in range(1, 65):
        r = eng3d.step()
        assert r["finite_ok"], f"NaN/Inf at step {s}"
        times.append(r["gpu_ms"])
        if s == 10:
            vram_10 = r["vram_mb"]
        if r["root_ruptured"] and t_rupture is None:
            t_rupture = r["t"]
            first_rup_step = s
        if s in (1, 16, 32, 48, 64) or s == first_rup_step:
            hist3d.append(r)
    vram_64 = float(torch.cuda.memory_allocated() / (1024 * 1024))
    vram_leak = vram_64 - float(vram_10)

    # 2D z-invariant control run (64 steps) — omega . grad u == 0 identically!
    eng2d = StatefulVortexPDE3DEngine(L=GRID_N, is_2d_control=True, dt=0.025, nu=0.008, alpha_strain=0.56)
    max_stretch_2d = 0.0
    for s in range(1, 65):
        r2 = eng2d.step()
        assert r2["finite_ok"]
        max_stretch_2d = max(max_stretch_2d, r2["max_stretch_abs"])

    times_s = sorted(times)
    med_ms = times_s[len(times_s) // 2]
    p95_ms = times_s[int(0.95 * (len(times_s) - 1))]
    peak_ens_3d = max(r["enstrophy_mean"] for r in hist3d)
    peak_str_3d = max(r["max_stretch_abs"] for r in hist3d)
    final_3d = hist3d[-1]

    report = {
        "probe_id": "metric_voxel_3d_stateful_pde_benchmark",
        "author": "Qamar Munawer",
        "date": "2026-12-20",
        "epistemic_tier": "Tier 1A (verified-finite stateful 3+1D PDE on 64^3; Tier 2 Clay OPEN)",
        "gpu_name": eng3d.gpu_name,
        "grid": "64x64x64 (262,144 voxels, RK2 predictor-corrector, periodic)",
        "rng_calls": 0,
        "dt": eng3d.dt,
        "nu": eng3d.nu,
        "alpha_strain": eng3d.alpha_strain,
        "t0_calm_verified": True,
        "first_rupture_step": first_rup_step,
        "first_rupture_t": t_rupture,
        "enstrophy_t0": round(init3d["enstrophy_mean"], 5),
        "enstrophy_peak_3d": round(peak_ens_3d, 5),
        "max_stretch_3d": round(peak_str_3d, 5),
        "max_stretch_2d_control": float(f"{max_stretch_2d:.2e}"),
        "final_step_64_ruptured_count": final_3d["ruptured_count"],
        "final_step_64_root_ruptured": final_3d["root_ruptured"],
        "final_step_64_min_vol_rate_theta": round(final_3d["min_vol_rate_theta"], 5),
        "gpu_med_ms": round(med_ms, 4),
        "gpu_p95_ms": round(p95_ms, 4),
        "vram_step10_mb": round(float(vram_10), 2),
        "vram_step64_mb": round(vram_64, 2),
        "vram_leak_mb": round(vram_leak, 4),
        "history_3d": [
            {
                "step": r["step"],
                "t": r["t"],
                "enstrophy": round(r["enstrophy_mean"], 5),
                "max_stretch": round(r["max_stretch_abs"], 5),
                "peak_strain": round(r["peak_strain"], 5),
                "ruptured_count": r["ruptured_count"],
                "root_ruptured": r["root_ruptured"],
                "min_theta": round(r["min_vol_rate_theta"], 4),
            }
            for r in hist3d
        ],
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"PASS: metric_voxel_3d_stateful_pde_benchmark | gpu={eng3d.gpu_name} | sha256={report['sha256'][:16]}...")
    print(f"  GPU RK2+pack+octree: med={med_ms:.4f} ms | p95={p95_ms:.4f} ms | VRAM={vram_10:.2f} -> {vram_64:.2f} MB (leak={vram_leak:.4f} MB)")
    print(f"  t=0 calm: ens={init3d['enstrophy_mean']:.5f} | rup={init3d['ruptured_count']} | root_rup={init3d['root_ruptured']}")
    print(f"  3D stretch={peak_str_3d:.5f} vs 2D z-inv control={max_stretch_2d:.2e} | first_rupture: step={first_rup_step} (t={t_rupture})")
    for row in report["history_3d"]:
        print(f"    step {row['step']:2d} (t={row['t']:.3f}): ens={row['enstrophy']:.5f} str={row['max_stretch']:.5f} strain={row['peak_strain']:.4f} rup={row['ruptured_count']:5d} root_rup={str(row['root_ruptured']):<5} minTheta={row['min_theta']:.3f}")


if __name__ == "__main__":
    main()
