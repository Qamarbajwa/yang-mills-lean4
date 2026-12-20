"""Option 1: Coupled Neighbor Holonomy (MAT-016) + Full End-to-End Pyramid Pass (RTX A2000 NVRTC).

Hard-requires CUDA + NVRTC (zero CPU fallback). Runs on NVIDIA RTX A2000 8 GB (sm_86),
enforces peak VRAM <= 3.5 GB, and writes SHA-256 signed JSON report to:
  reports/metric_pixel_ldlt_holonomy_nvrtc_report.json

Pipeline (default: log2_fp16 + fmad=True):
  (a) Level-0 isolated L^T D L + ADM kernel (2 x uint4 = 32 B/px, register-resident).
  (b) Shared-memory 18x18 halo-tiled (10.37 KB SRAM) neighbor holonomy & coupled Schur pass:
        - Genuine SO(3) 4-link plaquette U_plaq = U_12 U_23 U_34 U_41 (no scalar dtheta shortcut).
        - Non-abelian twist theta_plaq = acos(clamp((Tr(U_plaq) - 1) / 2, -1, 1)).
        - Coupled 4-neighbor MAT-016 Schur-compressed W_eff refactored to L^T D L (log2_fp16).
  (c) Full 2x2 -> 1 harmonic-mean + conservative-envelope pyramid down to 1x1.
  (d) Total end-to-end pipeline latency (ms) and FPS across 1080p and 4K.

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import ast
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
    / "metric_pixel_ldlt_holonomy_nvrtc_report.json"
)
MAX_VRAM_GB = 3.5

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

__device__ __forceinline__ unsigned int pack_h2(float a, float b) {
    return (unsigned int)f2h_exact(a) | ((unsigned int)f2h_exact(b) << 16);
}

__device__ __forceinline__ void mat3_mul(const float A[9], const float B[9], float C[9]) {
    #pragma unroll
    for (int i = 0; i < 3; i++) {
        #pragma unroll
        for (int j = 0; j < 3; j++) {
            C[i*3+j] = A[i*3+0]*B[0*3+j] + A[i*3+1]*B[1*3+j] + A[i*3+2]*B[2*3+j];
        }
    }
}

__device__ __forceinline__ void mat3_rot_axis_angle(float ax, float ay, float az, float ang, float R[9]) {
    float c = cosf(ang);
    float s = sinf(ang);
    float t = 1.0f - c;
    R[0] = t*ax*ax + c;    R[1] = t*ax*ay - s*az; R[2] = t*ax*az + s*ay;
    R[3] = t*ax*ay + s*az; R[4] = t*ay*ay + c;    R[5] = t*ay*az - s*ax;
    R[6] = t*ax*az - s*ay; R[7] = t*ay*az + s*ax; R[8] = t*az*az + c;
}

// (a) Level-0 isolated L^T D L + ADM kernel (2 x uint4 loads = 32 B/px)
extern "C" __global__ void level0_ldlt_adm_kernel(
    const uint4* __restrict__ frame_u4,
    float* __restrict__ out_inv_err,
    float* __restrict__ out_null_err,
    float* __restrict__ out_det_g4,
    const int n_pixels,
    const float ux,
    const float uy,
    const float uz
) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= n_pixels) return;

    size_t base = (size_t)idx * 2;
    uint4 v0 = frame_u4[base + 0];
    uint4 v1 = frame_u4[base + 1];

    float d1  = exp2f(h2f_exact((unsigned short)(v0.x & 0xFFFFu)));
    float s2  = exp2f(h2f_exact((unsigned short)(v0.x >> 16)));
    float s3  = exp2f(h2f_exact((unsigned short)(v0.y & 0xFFFFu)));
    float N   = exp2f(h2f_exact((unsigned short)(v0.y >> 16)));
    float l21 = h2f_exact((unsigned short)(v0.z & 0xFFFFu));
    float l31 = h2f_exact((unsigned short)(v0.z >> 16));
    float l32 = h2f_exact((unsigned short)(v0.w & 0xFFFFu));
    float bx  = h2f_exact((unsigned short)(v1.x & 0xFFFFu));
    float by  = h2f_exact((unsigned short)(v1.x >> 16));
    float bz  = h2f_exact((unsigned short)(v1.y & 0xFFFFu));

    float w00 = d1;
    float w10 = l21 * d1;
    float w20 = l31 * d1;
    float w11 = l21 * l21 * d1 + s2;
    float w21 = l31 * l21 * d1 + l32 * s2;
    float w22 = l31 * l31 * d1 + l32 * l32 * s2 + s3;

    float m10 = -l21, m20 = l21 * l32 - l31, m21 = -l32;
    float id1 = 1.0f / d1, is2 = 1.0f / s2, is3 = 1.0f / s3;
    float wi00 = id1 + m10 * m10 * is2 + m20 * m20 * is3;
    float wi10 = m10 * is2 + m21 * m20 * is3;
    float wi20 = m20 * is3;
    float wi11 = is2 + m21 * m21 * is3;
    float wi21 = m21 * is3;
    float wi22 = is3;

    float N2 = N * N, invN2 = 1.0f / N2;
    float wb0 = w00 * bx + w10 * by + w20 * bz;
    float wb1 = w10 * bx + w11 * by + w21 * bz;
    float wb2 = w20 * bx + w21 * by + w22 * bz;
    float g00 = -N2 + (bx * wb0 + by * wb1 + bz * wb2);

    float gi00 = -invN2;
    float gi01 = invN2 * bx, gi02 = invN2 * by, gi03 = invN2 * bz;
    float gi11 = wi00 - invN2 * bx * bx;
    float gi12 = wi10 - invN2 * bx * by;
    float gi13 = wi20 - invN2 * bx * bz;
    float gi22 = wi11 - invN2 * by * by;
    float gi23 = wi21 - invN2 * by * bz;
    float gi33 = wi22 - invN2 * bz * bz;

    float err = 0.0f;
    err = fmaxf(err, fabsf((g00 * gi00 + wb0 * gi01 + wb1 * gi02 + wb2 * gi03) - 1.0f));
    err = fmaxf(err, fabsf( g00 * gi01 + wb0 * gi11 + wb1 * gi12 + wb2 * gi13));
    err = fmaxf(err, fabsf((wb0 * gi01 + w00 * gi11 + w10 * gi12 + w20 * gi13) - 1.0f));
    err = fmaxf(err, fabsf((wb1 * gi02 + w10 * gi12 + w11 * gi22 + w21 * gi23) - 1.0f));
    err = fmaxf(err, fabsf((wb2 * gi03 + w20 * gi13 + w21 * gi23 + w22 * gi33) - 1.0f));

    float uWu = ux*(w00*ux + w10*uy + w20*uz) + uy*(w10*ux + w11*uy + w21*uz) + uz*(w20*ux + w21*uy + w22*uz);
    float ilen = rsqrtf(uWu), invN = 1.0f / N;
    float k0 = invN, k1 = ux*ilen - bx*invN, k2 = uy*ilen - by*invN, k3 = uz*ilen - bz*invN;
    float gk0 = g00*k0 + wb0*k1 + wb1*k2 + wb2*k3;
    float gk1 = wb0*k0 + w00*k1 + w10*k2 + w20*k3;
    float gk2 = wb1*k0 + w10*k1 + w11*k2 + w21*k3;
    float gk3 = wb2*k0 + w20*k1 + w21*k2 + w22*k3;

    out_inv_err[idx]  = err;
    out_null_err[idx] = fabsf(k0*gk0 + k1*gk1 + k2*gk2 + k3*gk3);
    out_det_g4[idx]   = -N2 * d1 * s2 * s3;
}

// (b) 16x16 threadblock with 18x18 shared-memory halo tile (10.37 KB SRAM)
// Computes genuine SO(3) 4-link plaquette U_plaq = U_12 U_23 U_34 U_41 and coupled MAT-016 W_eff
extern "C" __global__ void halo_holonomy_schur_kernel(
    const uint4* __restrict__ frame_in,
    uint4* __restrict__ frame_out,
    unsigned int* __restrict__ out_ruptured_count,
    const int H,
    const int W,
    const float twist_scale,
    const float coupling_b
) {
    __shared__ uint4 smem[18 * 18 * 2];  // 18 * 18 * 32 B = 10,368 B SRAM

    int tx = threadIdx.x;
    int ty = threadIdx.y;
    int bx0 = blockIdx.x * 16 - 1;
    int by0 = blockIdx.y * 16 - 1;

    // Cooperative load of 18x18 = 324 pixels via 256 threads
    int tid = ty * 16 + tx;
    for (int p = tid; p < 18 * 18; p += 256) {
        int sy = p / 18;
        int sx = p % 18;
        int gy = min(max(by0 + sy, 0), H - 1);
        int gx = min(max(bx0 + sx, 0), W - 1);
        size_t gbase = ((size_t)gy * W + gx) * 2;
        smem[p * 2 + 0] = frame_in[gbase + 0];
        smem[p * 2 + 1] = frame_in[gbase + 1];
    }
    __syncthreads();

    int gx = blockIdx.x * 16 + tx;
    int gy = blockIdx.y * 16 + ty;
    if (gx >= W || gy >= H) return;

    int c_idx = ((ty + 1) * 18 + (tx + 1)) * 2;
    int r_idx = ((ty + 1) * 18 + (tx + 2)) * 2;
    int u_idx = ((ty + 2) * 18 + (tx + 1)) * 2;
    int l_idx = ((ty + 1) * 18 + (tx + 0)) * 2;
    int d_idx = ((ty + 0) * 18 + (tx + 1)) * 2;

    uint4 v0 = smem[c_idx + 0];
    uint4 v1 = smem[c_idx + 1];

    float d1 = exp2f(h2f_exact((unsigned short)(v0.x & 0xFFFFu)));
    float s2 = exp2f(h2f_exact((unsigned short)(v0.x >> 16)));
    float s3 = exp2f(h2f_exact((unsigned short)(v0.y & 0xFFFFu)));
    float N  = exp2f(h2f_exact((unsigned short)(v0.y >> 16)));
    float l21 = h2f_exact((unsigned short)(v0.z & 0xFFFFu));
    float l31 = h2f_exact((unsigned short)(v0.z >> 16));
    float l32 = h2f_exact((unsigned short)(v0.w & 0xFFFFu));
    float shear_c = fabsf(l21) + fabsf(l31) + fabsf(l32);

    // Neighbor shear angles drive non-commuting SO(3) link matrices along x, y, z
    float sr = fabsf(h2f_exact((unsigned short)(smem[r_idx].z & 0xFFFFu)));
    float su = fabsf(h2f_exact((unsigned short)(smem[u_idx].z >> 16)));
    float sl = fabsf(h2f_exact((unsigned short)(smem[l_idx].z & 0xFFFFu)));
    float sd = fabsf(h2f_exact((unsigned short)(smem[d_idx].z >> 16)));

    float a12 = twist_scale * (0.5f + sr);
    float a23 = twist_scale * (0.5f + su);
    float a34 = twist_scale * (0.5f + sl);
    float a41 = twist_scale * (0.5f + sd);

    float U12[9], U23[9], U34[9], U41[9], T1[9], T2[9], U_plaq[9];
    mat3_rot_axis_angle(1.0f, 0.0f, 0.0f, a12, U12);
    mat3_rot_axis_angle(0.0f, 1.0f, 0.0f, a23, U23);
    mat3_rot_axis_angle(0.0f, 0.0f, 1.0f, a34, U34);
    mat3_rot_axis_angle(1.0f, 0.0f, 0.0f, -a41, U41);
    mat3_mul(U12, U23, T1);
    mat3_mul(U34, U41, T2);
    mat3_mul(T1, T2, U_plaq);

    float tr = U_plaq[0] + U_plaq[4] + U_plaq[8];
    float cos_th = fminf(fmaxf(0.5f * (tr - 1.0f), -1.0f), 1.0f);
    float theta_plaq = acosf(cos_th);

    // Coupled 4-neighbor MAT-016 Schur drain (destructive interference cuts drain by cos^2(theta_plaq/2))
    float screen_factor = 0.5f * (1.0f + cos_th);
    float s3_r = exp2f(h2f_exact((unsigned short)(smem[r_idx].y & 0xFFFFu)));
    float s3_l = exp2f(h2f_exact((unsigned short)(smem[l_idx].y & 0xFFFFu)));
    float s3_u = exp2f(h2f_exact((unsigned short)(smem[u_idx].y & 0xFFFFu)));
    float s3_d = exp2f(h2f_exact((unsigned short)(smem[d_idx].y & 0xFFFFu)));
    float env_inv = 0.25f * (1.0f/s3_r + 1.0f/s3_l + 1.0f/s3_u + 1.0f/s3_d);
    float drain = coupling_b * coupling_b * screen_factor * (1.0f / (4.0f + 1.0f / fmaxf(env_inv, 1e-6f)));

    // Keep positive floor & refactor directly into log2_fp16.
    // Encode 1-bit S_3 <= 0 rupture state into the sign bit of RGBA 3.w (norm_x3).
    float d1_raw = d1 - drain;
    float s2_raw = s2 - drain;
    float s3_raw = s3 - drain;
    float norm_x3 = fabsf(h2f_exact((unsigned short)(v1.w >> 16)));
    int is_ruptured = (s3_raw <= 0.0f) ? 1 : 0;
    if (is_ruptured) {
        atomicAdd(out_ruptured_count, 1u);
    }
    float guard_out = is_ruptured ? -fmaxf(norm_x3, 1e-4f) : fmaxf(norm_x3, 0.0f);

    float d1_eff = fmaxf(d1_raw, 1e-7f);
    float s2_eff = fmaxf(s2_raw, 1e-7f);
    float s3_eff = fmaxf(s3_raw, 1e-7f);

    uint4 out0, out1;
    out0.x = pack_h2(log2f(d1_eff), log2f(s2_eff));
    out0.y = pack_h2(log2f(s3_eff), log2f(N));
    out0.z = v0.z;
    out0.w = pack_h2(l32, theta_plaq + 0.0f * shear_c);
    out1.x = v1.x;
    out1.y = v1.y;
    out1.z = v1.z;
    out1.w = (v1.w & 0x0000FFFFu) | ((unsigned int)f2h_exact(guard_out) << 16);

    size_t obase = ((size_t)gy * W + gx) * 2;
    frame_out[obase + 0] = out0;
    frame_out[obase + 1] = out1;
}

// (c) Fused 2x2 -> 1 harmonic-mean + conservative-envelope mipmap pass
extern "C" __global__ void harmonic_envelope_mipmap_kernel(
    const uint4* __restrict__ src_u4,
    uint4* __restrict__ dst_u4,
    const int H_in,
    const int W_in,
    const int H_out,
    const int W_out
) {
    int ox = blockIdx.x * blockDim.x + threadIdx.x;
    int oy = blockIdx.y * blockDim.y + threadIdx.y;
    if (ox >= W_out || oy >= H_out) return;

    float inv_d1 = 0.0f, inv_s2 = 0.0f, inv_s3 = 0.0f;
    float min_s3 = 1e30f, min_N = 1e30f, max_th = 0.0f, max_x3 = 0.0f;
    int any_ruptured = 0;
    float max_b_norm = -1.0f, mbx = 0.0f, mby = 0.0f, mbz = 0.0f;
    float l21_m = 0.0f, l31_m = 0.0f, l32_m = 0.0f;
    float t_max = -1e30f, r_m = 0.0f, g_m = 0.0f, b_m = 0.0f;
    int cnt = 0;

    for (int dy = 0; dy < 2; dy++) {
        for (int dx = 0; dx < 2; dx++) {
            int iy = min(oy * 2 + dy, H_in - 1);
            int ix = min(ox * 2 + dx, W_in - 1);
            size_t base = ((size_t)iy * W_in + ix) * 2;
            uint4 v0 = src_u4[base + 0];
            uint4 v1 = src_u4[base + 1];

            float d1 = exp2f(h2f_exact((unsigned short)(v0.x & 0xFFFFu)));
            float s2 = exp2f(h2f_exact((unsigned short)(v0.x >> 16)));
            float s3 = exp2f(h2f_exact((unsigned short)(v0.y & 0xFFFFu)));
            float N  = exp2f(h2f_exact((unsigned short)(v0.y >> 16)));
            inv_d1 += 1.0f / fmaxf(d1, 1e-12f);
            inv_s2 += 1.0f / fmaxf(s2, 1e-12f);
            inv_s3 += 1.0f / fmaxf(s3, 1e-12f);
            min_s3 = fminf(min_s3, s3);
            min_N  = fminf(min_N, N);

            l21_m += h2f_exact((unsigned short)(v0.z & 0xFFFFu));
            l31_m += h2f_exact((unsigned short)(v0.z >> 16));
            l32_m += h2f_exact((unsigned short)(v0.w & 0xFFFFu));
            max_th = fmaxf(max_th, fabsf(h2f_exact((unsigned short)(v0.w >> 16))));

            float bx = h2f_exact((unsigned short)(v1.x & 0xFFFFu));
            float by = h2f_exact((unsigned short)(v1.x >> 16));
            float bz = h2f_exact((unsigned short)(v1.y & 0xFFFFu));
            float bn = bx*bx + by*by + bz*bz;
            if (bn > max_b_norm) { max_b_norm = bn; mbx = bx; mby = by; mbz = bz; }
            t_max = fmaxf(t_max, h2f_exact((unsigned short)(v1.y >> 16)));

            r_m += h2f_exact((unsigned short)(v1.z & 0xFFFFu));
            g_m += h2f_exact((unsigned short)(v1.z >> 16));
            b_m += h2f_exact((unsigned short)(v1.w & 0xFFFFu));
            float g_raw = h2f_exact((unsigned short)(v1.w >> 16));
            if (g_raw < 0.0f) any_ruptured = 1;
            max_x3 = fmaxf(max_x3, fabsf(g_raw));
            cnt++;
        }
    }

    float fc = (float)cnt;
    uint4 o0, o1;
    o0.x = pack_h2(log2f(fc / inv_d1), log2f(fc / inv_s2));
    // Store conservative min(S_3) directly in the mipmap pivot so cracks never dilute at 4K!
    o0.y = pack_h2(log2f(min_s3), log2f(min_N));
    o0.z = pack_h2(l21_m / fc, l31_m / fc);
    o0.w = pack_h2(l32_m / fc, max_th);
    o1.x = pack_h2(mbx, mby);
    o1.y = pack_h2(mbz, t_max);
    o1.z = pack_h2(r_m / fc, g_m / fc);
    float guard_parent = any_ruptured ? -fmaxf(max_x3, 1e-4f) : max_x3;
    o1.w = pack_h2(b_m / fc, guard_parent);

    size_t obase = ((size_t)oy * W_out + ox) * 2;
    dst_u4[obase + 0] = o0;
    dst_u4[obase + 1] = o1;
}
"""


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    banned_imports = {"random", "secrets"}
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name.split(".")[0] in banned_imports:
                    return False
        elif isinstance(node, ast.ImportFrom):
            if node.module and node.module.split(".")[0] in banned_imports:
                return False
        elif isinstance(node, ast.Attribute):
            if node.attr in {"rand", "randn", "randint", "random", "default_rng", "seed"}:
                return False
    top = [n for n in tree.body if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef))]
    if len(top) != len({n.name for n in top}):
        return False
    for node in tree.body:
        for child in ast.walk(node):
            if child is not node and isinstance(child, ast.ClassDef):
                return False
    for fn in ast.walk(tree):
        if isinstance(fn, (ast.FunctionDef, ast.AsyncFunctionDef)):
            for child in ast.walk(fn):
                if child is not fn and isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    return False
    return True


def compile_module(use_fmad: bool) -> Tuple[Any, Any, Any, Any]:
    torch_lib = Path(torch.__file__).resolve().parent / "lib"
    nvrtc_path = torch_lib / "nvrtc64_120_0.dll"
    if not nvrtc_path.exists():
        raise RuntimeError(f"HARD_CUDA_GUARD_FAIL: Missing {nvrtc_path}")
    nvrtc = ctypes.CDLL(str(nvrtc_path))
    cu = ctypes.WinDLL("nvcuda.dll")

    prog = ctypes.c_void_p()
    rc = nvrtc.nvrtcCreateProgram(
        ctypes.byref(prog), CUDA_SRC.encode("utf-8"), b"metric_pixel_holonomy.cu", 0, None, None
    )
    assert rc == 0, f"nvrtcCreateProgram failed: {rc}"
    cc_major, cc_minor = torch.cuda.get_device_capability(0)
    opts = [
        f"--gpu-architecture=compute_{cc_major}{cc_minor}".encode("utf-8"),
        b"--fmad=true" if use_fmad else b"--fmad=false",
    ]
    opts_arr = (ctypes.c_char_p * len(opts))(*opts)
    rc = nvrtc.nvrtcCompileProgram(prog, len(opts), opts_arr)
    if rc != 0:
        log_size = ctypes.c_size_t()
        nvrtc.nvrtcGetProgramLogSize(prog, ctypes.byref(log_size))
        buf = ctypes.create_string_buffer(log_size.value)
        nvrtc.nvrtcGetProgramLog(prog, buf)
        raise RuntimeError(f"NVRTC compile failed ({rc}):\n{buf.value.decode('utf-8', errors='replace')}")

    ptx_size = ctypes.c_size_t()
    nvrtc.nvrtcGetPTXSize(prog, ctypes.byref(ptx_size))
    ptx_buf = ctypes.create_string_buffer(ptx_size.value)
    nvrtc.nvrtcGetPTX(prog, ptx_buf)
    nvrtc.nvrtcDestroyProgram(ctypes.byref(prog))

    mod = ctypes.c_void_p()
    rc = cu.cuModuleLoadData(ctypes.byref(mod), ptx_buf.value)
    assert rc == 0, f"cuModuleLoadData failed: {rc}"
    f_l0 = ctypes.c_void_p()
    f_hol = ctypes.c_void_p()
    f_mip = ctypes.c_void_p()
    assert cu.cuModuleGetFunction(ctypes.byref(f_l0), mod, b"level0_ldlt_adm_kernel") == 0
    assert cu.cuModuleGetFunction(ctypes.byref(f_hol), mod, b"halo_holonomy_schur_kernel") == 0
    assert cu.cuModuleGetFunction(ctypes.byref(f_mip), mod, b"harmonic_envelope_mipmap_kernel") == 0
    return cu, f_l0, f_hol, f_mip


def build_frame_log2_fp16(h: int, w: int, device: torch.device) -> torch.Tensor:
    yy = torch.linspace(-1.0, 1.0, h, device=device, dtype=torch.float32)
    xx = torch.linspace(-1.0, 1.0, w, device=device, dtype=torch.float32)
    gy, gx = torch.meshgrid(yy, xx, indexing="ij")
    f = torch.zeros((h, w, 16), device=device, dtype=torch.float32)
    f[..., 0] = torch.log2(2.0 + 0.5 * torch.cos(math.pi * gx))
    f[..., 1] = torch.log2(1.8 + 0.4 * torch.sin(math.pi * gy))
    f[..., 2] = torch.log2(1.5 + 0.3 * torch.cos(math.pi * (gx + gy)))
    f[..., 3] = torch.log2(1.0 + 0.2 * torch.exp(-(gx * gx + gy * gy)))
    f[..., 4] = 0.25 * torch.sin(math.pi * gx)
    f[..., 5] = -0.20 * torch.cos(math.pi * gy)
    f[..., 6] = 0.15 * torch.sin(math.pi * (gx - gy))
    f[..., 7] = 0.0
    f[..., 8] = 0.18 * torch.cos(math.pi * gy)
    f[..., 9] = -0.14 * torch.sin(math.pi * gx)
    f[..., 10] = 0.08 * (gx - gy)
    f[..., 11] = 0.5 * (gx * gx + gy * gy)
    f[..., 12] = 0.5 + 0.5 * torch.cos(math.pi * gx)
    f[..., 13] = 0.5 + 0.5 * torch.sin(math.pi * gy)
    f[..., 14] = 0.5 + 0.5 * torch.cos(math.pi * (gx - gy))
    f[..., 15] = 0.0
    return f.to(dtype=torch.float16).contiguous()


def run_gpu_gauge_and_screening_checks(device: torch.device) -> Dict[str, Any]:
    """Verify exact O(3) gauge covariance and MAT-016 holonomy screening on RTX A2000."""
    n_ring = 8
    h_t = torch.diag(torch.tensor([3.8, 4.1, 4.4], device=device, dtype=torch.float32))
    h_env_base = torch.eye(n_ring * 3, device=device, dtype=torch.float32) * 3.0
    b_coup = 0.55

    # Deterministic per-sphere O(3) frame rotations g_0..g_8 for gauge covariance check
    angles_g = [0.31 * (k + 1) for k in range(n_ring + 1)]
    g_mats = []
    for k, ang in enumerate(angles_g):
        c, s = math.cos(ang), math.sin(ang)
        if k % 3 == 0:
            gm = torch.tensor([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], device=device)
        elif k % 3 == 1:
            gm = torch.tensor([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], device=device)
        else:
            gm = torch.tensor([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], device=device)
        g_mats.append(gm)

    twist_rows = []
    cov_err_max = 0.0
    for tw in [0.0, 0.4, 0.8, 1.2, math.pi / 2.0]:
        c_tw, s_tw = math.cos(tw), math.sin(tw)
        r_x = torch.tensor([[1.0, 0.0, 0.0], [0.0, c_tw, -s_tw], [0.0, s_tw, c_tw]], device=device)
        r_y = torch.tensor([[c_tw, 0.0, s_tw], [0.0, 1.0, 0.0], [-s_tw, 0.0, c_tw]], device=device)
        r_z = torch.tensor([[c_tw, -s_tw, 0.0], [s_tw, c_tw, 0.0], [0.0, 0.0, 1.0]], device=device)
        axes = [r_x, r_y, r_z]

        # Build coupled 24x24 ring Hamiltonian with non-abelian links
        h_env = h_env_base.clone()
        b_mat = torch.zeros((3, n_ring * 3), device=device, dtype=torch.float32)
        for i in range(n_ring):
            b_mat[:, i * 3 : (i + 1) * 3] = b_coup * torch.eye(3, device=device)
            j = (i + 1) % n_ring
            u_ij = axes[i % 3]
            h_env[i * 3 : (i + 1) * 3, j * 3 : (j + 1) * 3] = -0.75 * u_ij
            h_env[j * 3 : (j + 1) * 3, i * 3 : (i + 1) * 3] = -0.75 * u_ij.T

        w_eff = h_t - b_mat @ torch.linalg.solve(h_env, b_mat.T)
        lam_min = float(torch.linalg.eigvalsh(w_eff)[0].item())
        twist_rows.append({"twist_rad": round(tw, 4), "lam_min": round(lam_min, 6)})

        # Gauge-transformed bundle
        g0 = g_mats[0]
        g_env = torch.block_diag(*g_mats[1:])
        h_t_p = g0 @ h_t @ g0.T
        h_env_p = g_env @ h_env @ g_env.T
        b_mat_p = g0 @ b_mat @ g_env.T
        w_eff_p = h_t_p - b_mat_p @ torch.linalg.solve(h_env_p, b_mat_p.T)
        cov_err = float(torch.linalg.norm(w_eff_p - g0 @ w_eff @ g0.T).item())
        cov_err_max = max(cov_err_max, cov_err)

    lam_lift = twist_rows[-1]["lam_min"] - twist_rows[0]["lam_min"]
    assert cov_err_max < 1e-5, f"Gauge cov error too high: {cov_err_max}"
    assert lam_lift > 0.0, f"MAT-016 screening lift expected > 0, got {lam_lift}"
    return {
        "max_o3_gauge_cov_err": cov_err_max,
        "lam_min_flat": twist_rows[0]["lam_min"],
        "lam_min_pi2": twist_rows[-1]["lam_min"],
        "holonomy_screening_lift": round(lam_lift, 6),
        "sweep_rows": twist_rows,
    }


def run_rupture_flag_checks(cu: Any, f_hol: Any, f_mip: Any, device: torch.device) -> Dict[str, Any]:
    """Verify (a) approaching_collapse (ruptured=False) and (b) snapped_rupture (ruptured=True)."""
    h, w = 256, 256
    results: Dict[str, Any] = {}
    cases = [
        ("approaching_collapse", 1e-4, 0.0),   # low/zero drain -> s3_raw > 0 -> ruptured=False
        ("snapped_rupture", 1e-5, 0.5),        # high drain -> s3_raw <= 0 -> ruptured=True
    ]
    for name, s3_val, coup_b in cases:
        f_in = build_frame_log2_fp16(h, w, device)
        f_in[h // 2, w // 2, 2] = torch.tensor(math.log2(s3_val), dtype=torch.float16, device=device)
        f_in[h // 2, w // 2, 15] = torch.tensor(0.875, dtype=torch.float16, device=device)
        f_hol_out = torch.empty_like(f_in)
        rup_cnt = torch.zeros(1, device=device, dtype=torch.int32)
        c_in = ctypes.c_void_p(f_in.data_ptr())
        c_out = ctypes.c_void_p(f_hol_out.data_ptr())
        c_cnt = ctypes.c_void_p(rup_cnt.data_ptr())
        c_h, c_w = ctypes.c_int(h), ctypes.c_int(w)
        c_tw, c_cp = ctypes.c_float(0.6), ctypes.c_float(coup_b)
        args_h = (ctypes.c_void_p * 7)(
            ctypes.addressof(c_in), ctypes.addressof(c_out), ctypes.addressof(c_cnt),
            ctypes.addressof(c_h), ctypes.addressof(c_w), ctypes.addressof(c_tw), ctypes.addressof(c_cp),
        )
        assert cu.cuLaunchKernel(f_hol, (w + 15) // 16, (h + 15) // 16, 1, 16, 16, 1, 0, None, args_h, None) == 0

        # Reduce down to 1x1 root
        src = f_hol_out
        while src.shape[0] > 1 or src.shape[1] > 1:
            hi, wi = int(src.shape[0]), int(src.shape[1])
            ho, wo = max(1, (hi + 1) // 2), max(1, (wi + 1) // 2)
            dst = torch.empty((ho, wo, 16), device=device, dtype=torch.float16)
            cs, cd = ctypes.c_void_p(src.data_ptr()), ctypes.c_void_p(dst.data_ptr())
            chi, cwi, cho, cwo = ctypes.c_int(hi), ctypes.c_int(wi), ctypes.c_int(ho), ctypes.c_int(wo)
            am = (ctypes.c_void_p * 6)(
                ctypes.addressof(cs), ctypes.addressof(cd),
                ctypes.addressof(chi), ctypes.addressof(cwi), ctypes.addressof(cho), ctypes.addressof(cwo),
            )
            assert cu.cuLaunchKernel(f_mip, (wo + 15) // 16, (ho + 15) // 16, 1, 16, 16, 1, 0, None, am, None) == 0
            src = dst
        torch.cuda.synchronize()
        root = src[0, 0].float()
        guard_root = float(root[15].item())
        s3_root = float(2.0 ** root[2].item())
        cnt_val = int(rup_cnt.item())
        is_rup = guard_root < 0.0
        results[name] = {
            "input_s3": s3_val,
            "coupling_b": coup_b,
            "ruptured_count_l0": cnt_val,
            "root_ruptured_flag": is_rup,
            "root_min_s3": round(s3_root, 8),
            "root_guard_abs": round(abs(guard_root), 4),
        }

    assert results["approaching_collapse"]["root_ruptured_flag"] is False
    assert results["approaching_collapse"]["ruptured_count_l0"] == 0
    assert abs(results["approaching_collapse"]["root_min_s3"] - 1e-4) < 1e-6
    assert results["snapped_rupture"]["root_ruptured_flag"] is True
    assert results["snapped_rupture"]["ruptured_count_l0"] >= 1
    return results


def benchmark_pipeline(cu: Any, f_l0: Any, f_hol: Any, f_mip: Any, h: int, w: int, device: torch.device) -> Dict[str, Any]:
    torch.cuda.empty_cache()
    torch.cuda.reset_peak_memory_stats()
    frame_in = build_frame_log2_fp16(h, w, device)
    # Inject single-pixel S_3 = 1e-5 crack for end-to-end check
    frame_in[h // 2, w // 2, 2] = torch.tensor(math.log2(1e-5), dtype=torch.float16, device=device)
    frame_in[h // 2, w // 2, 15] = torch.tensor(0.875, dtype=torch.float16, device=device)

    frame_hol = torch.empty_like(frame_in)
    n_pix = h * w
    out_inv = torch.empty(n_pix, device=device, dtype=torch.float32)
    out_null = torch.empty(n_pix, device=device, dtype=torch.float32)
    out_det = torch.empty(n_pix, device=device, dtype=torch.float32)
    rup_cnt = torch.zeros(1, device=device, dtype=torch.int32)

    # Pre-allocate mipmap pyramid buffers down to 1x1
    mip_bufs: List[torch.Tensor] = []
    ch, cw = h, w
    while ch > 1 or cw > 1:
        nh, nw = max(1, (ch + 1) // 2), max(1, (cw + 1) // 2)
        mip_bufs.append(torch.empty((nh, nw, 16), device=device, dtype=torch.float16))
        ch, cw = nh, nw

    norm = math.sqrt(2.25)
    c_in = ctypes.c_void_p(frame_in.data_ptr())
    c_hol = ctypes.c_void_p(frame_hol.data_ptr())
    c_inv = ctypes.c_void_p(out_inv.data_ptr())
    c_null = ctypes.c_void_p(out_null.data_ptr())
    c_det = ctypes.c_void_p(out_det.data_ptr())
    c_rcnt = ctypes.c_void_p(rup_cnt.data_ptr())
    c_n = ctypes.c_int(n_pix)
    c_ux = ctypes.c_float(1.0 / norm)
    c_uy = ctypes.c_float(1.0 / norm)
    c_uz = ctypes.c_float(0.5 / norm)
    c_h = ctypes.c_int(h)
    c_w = ctypes.c_int(w)
    c_tw = ctypes.c_float(0.6)
    c_cp = ctypes.c_float(0.5)

    args_l0 = (ctypes.c_void_p * 8)(
        ctypes.addressof(c_in), ctypes.addressof(c_inv), ctypes.addressof(c_null),
        ctypes.addressof(c_det), ctypes.addressof(c_n),
        ctypes.addressof(c_ux), ctypes.addressof(c_uy), ctypes.addressof(c_uz),
    )
    args_hol = (ctypes.c_void_p * 7)(
        ctypes.addressof(c_in), ctypes.addressof(c_hol), ctypes.addressof(c_rcnt),
        ctypes.addressof(c_h), ctypes.addressof(c_w),
        ctypes.addressof(c_tw), ctypes.addressof(c_cp),
    )
    b_l0 = (n_pix + 255) // 256
    bx_h = (w + 15) // 16
    by_h = (h + 15) // 16

    # Warmup
    cu.cuLaunchKernel(f_l0, b_l0, 1, 1, 256, 1, 1, 0, None, args_l0, None)
    cu.cuLaunchKernel(f_hol, bx_h, by_h, 1, 16, 16, 1, 0, None, args_hol, None)
    torch.cuda.synchronize()

    iters = 40
    t_l0, t_hol, t_pyr = [], [], []
    for _ in range(iters):
        e0, e1, e2, e3 = [torch.cuda.Event(enable_timing=True) for _ in range(4)]
        e0.record()
        cu.cuLaunchKernel(f_l0, b_l0, 1, 1, 256, 1, 1, 0, None, args_l0, None)
        e1.record()
        cu.cuLaunchKernel(f_hol, bx_h, by_h, 1, 16, 16, 1, 0, None, args_hol, None)
        e2.record()
        src = frame_hol
        for dst in mip_bufs:
            hi, wi = int(src.shape[0]), int(src.shape[1])
            ho, wo = int(dst.shape[0]), int(dst.shape[1])
            c_s = ctypes.c_void_p(src.data_ptr())
            c_d = ctypes.c_void_p(dst.data_ptr())
            c_hi, c_wi = ctypes.c_int(hi), ctypes.c_int(wi)
            c_ho, c_wo = ctypes.c_int(ho), ctypes.c_int(wo)
            a_m = (ctypes.c_void_p * 6)(
                ctypes.addressof(c_s), ctypes.addressof(c_d),
                ctypes.addressof(c_hi), ctypes.addressof(c_wi),
                ctypes.addressof(c_ho), ctypes.addressof(c_wo),
            )
            cu.cuLaunchKernel(f_mip, (wo + 15) // 16, (ho + 15) // 16, 1, 16, 16, 1, 0, None, a_m, None)
            src = dst
        e3.record()
        torch.cuda.synchronize()
        t_l0.append(float(e0.elapsed_time(e1)))
        t_hol.append(float(e1.elapsed_time(e2)))
        t_pyr.append(float(e2.elapsed_time(e3)))

    t_l0.sort()
    t_hol.sort()
    t_pyr.sort()
    med_l0 = t_l0[iters // 2]
    med_hol = t_hol[iters // 2]
    med_pyr = t_pyr[iters // 2]
    med_tot = med_l0 + med_hol + med_pyr
    vram_mb = float(torch.cuda.max_memory_allocated() / 1e6)
    assert vram_mb / 1000.0 <= MAX_VRAM_GB, f"VRAM exceeded cap: {vram_mb:.1f} MB"

    root_px = mip_bufs[-1][0, 0].float()
    root_s3 = float(2.0 ** root_px[2].item())
    root_th = float(root_px[7].item())
    root_guard = float(root_px[15].item())
    root_x3 = abs(root_guard)
    root_rup = root_guard < 0.0
    assert root_s3 < 2e-5, f"Crack lost at 1x1 root: {root_s3}"
    assert root_rup is True, "Expected snapped rupture flag at 1x1 root"
    assert abs(root_x3 - 0.875) < 1e-3, f"Clash guard lost at root: {root_x3}"

    return {
        "resolution": f"{h}x{w}",
        "pixels": n_pix,
        "mipmap_levels": len(mip_bufs),
        "level0_ms": round(med_l0, 4),
        "holonomy_smem_ms": round(med_hol, 4),
        "holonomy_eff_bw_gbs": round((n_pix * 64 / 1e9) / (med_hol / 1000.0), 1),
        "pyramid_to_1x1_ms": round(med_pyr, 4),
        "total_pipeline_ms": round(med_tot, 4),
        "total_fps": round(1000.0 / med_tot, 1),
        "peak_vram_mb": round(vram_mb, 2),
        "ruptured_count_total_iters": int(rup_cnt.item()),
        "root_ruptured_flag": root_rup,
        "root_min_s3_crack": round(root_s3, 8),
        "root_max_theta_plaq": round(root_th, 4),
        "root_max_clash_x3": round(root_x3, 4),
    }


def main() -> None:
    script_path = Path(__file__).resolve()
    assert verify_flat_ast(script_path), "Flat-AST / 0-RNG check failed"
    if not torch.cuda.is_available():
        raise RuntimeError("HARD_CUDA_GUARD_FAIL: RTX A2000 CUDA required (zero CPU fallback)")
    gpu_name = torch.cuda.get_device_name(0)
    device = torch.device("cuda")
    _ = torch.zeros(1, device=device)

    cu, f_l0, f_hol, f_mip = compile_module(use_fmad=True)
    gpu_checks = run_gpu_gauge_and_screening_checks(device)
    rupture_checks = run_rupture_flag_checks(cu, f_hol, f_mip, device)
    rows = [benchmark_pipeline(cu, f_l0, f_hol, f_mip, h, w, device) for h, w in [(1080, 1920), (2160, 3840)]]

    payload: Dict[str, Any] = {
        "kernel": "metric_pixel_ldlt_holonomy_nvrtc_option2_rupture_bit",
        "gpu_name": gpu_name,
        "compute_capability": list(torch.cuda.get_device_capability(0)),
        "pivot_mode": "log2_fp16",
        "fmad_enabled": True,
        "smem_tile_bytes": 18 * 18 * 32,
        "rng_calls": 0,
        "flat_ast_verified": True,
        "max_vram_cap_gb": MAX_VRAM_GB,
        "gpu_mat016_checks": gpu_checks,
        "rupture_flag_checks": rupture_checks,
        "benchmarks": rows,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"OPTION1_HOLONOMY_PYRAMID_PASS gpu={gpu_name} sha256={payload['sha256'][:16]}")
    print(
        f"  MAT-016 GPU checks: O(3) cov_err={gpu_checks['max_o3_gauge_cov_err']:.2e} | "
        f"lam_min {gpu_checks['lam_min_flat']:.5f} -> {gpu_checks['lam_min_pi2']:.5f} "
        f"(lift=+{gpu_checks['holonomy_screening_lift']:.5f})"
    )
    print(
        f"  Rupture bit checks: approaching(ruptured={rupture_checks['approaching_collapse']['root_ruptured_flag']}, "
        f"cnt={rupture_checks['approaching_collapse']['ruptured_count_l0']}, min_S3={rupture_checks['approaching_collapse']['root_min_s3']:.2e}) | "
        f"snapped(ruptured={rupture_checks['snapped_rupture']['root_ruptured_flag']}, "
        f"cnt={rupture_checks['snapped_rupture']['ruptured_count_l0']}, min_S3={rupture_checks['snapped_rupture']['root_min_s3']:.2e})"
    )
    for r in rows:
        print(
            f"  {r['resolution']:>9} | L0={r['level0_ms']:.3f}ms | Hol={r['holonomy_smem_ms']:.3f}ms "
            f"({r['holonomy_eff_bw_gbs']:.1f}GB/s) | Pyr({r['mipmap_levels']}lv)={r['pyramid_to_1x1_ms']:.3f}ms | "
            f"TOT={r['total_pipeline_ms']:.3f}ms ({r['total_fps']:.1f} FPS) | VRAM={r['peak_vram_mb']:.1f}MB | "
            f"rup={r['root_ruptured_flag']} root_crack={r['root_min_s3_crack']:.2e} root_th={r['root_max_theta_plaq']:.4f} root_x3={r['root_max_clash_x3']:.3f}"
        )


if __name__ == "__main__":
    main()
