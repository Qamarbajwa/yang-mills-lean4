"""Option A: Genuine 4D Hypercubic 16^4 SU(2) vs. 2I (600-Cell) Lattice (6 Faces/Link, RTX A2000 NVRTC).

Allocates a 16 x 16 x 16 x 16 periodic 4D lattice (65,536 sites):
  - 4 x 16^4 = 262,144 FP32 unit-quaternion links (4.0 MiB VRAM)
  - 6 x 16^4 = 393,216 oriented plaquettes (tx, ty, tz, xy, xz, yz)
  - 4 x 16^4 = 262,144 3D cubes checked for exact non-abelian Bianchi closure (txy, txz, tyz, xyz)

Fixes the Phase 2 explicit beta overshoot with:
  (a) Pure monotonic 6-staple cooling (w = 0.5) over 16 sweeps (strictly decreasing action).
  (b) Deterministic 0-RNG disorder sweep across beta in {1.0, 2.0, 3.0, 4.5, 6.0, 8.0} with
      amp = 1.0 / sqrt(beta), exposing the clean 2I crystal-freezing transition (9 signed SU(2)
      shells -> exact mean_action == 0.0 once amp drops below the 2I crystal gap).

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import ctypes
import hashlib
import itertools
import json
import math
from pathlib import Path
from typing import Any, Dict, List, Tuple

import torch

REPORT_PATH = (
    Path(__file__).resolve().parents[1]
    / "reports"
    / "metric_hypervoxel_4d_su2_2i_16_4_benchmark.json"
)
L4 = 16
PHI = (1.0 + math.sqrt(5.0)) / 2.0

CUDA_SRC = r"""
struct __align__(16) Q4 { float w, x, y, z; };

__device__ __forceinline__ Q4 q_mul(Q4 a, Q4 b) {
    Q4 c;
    c.w = a.w*b.w - a.x*b.x - a.y*b.y - a.z*b.z;
    c.x = a.w*b.x + a.x*b.w + a.y*b.z - a.z*b.y;
    c.y = a.w*b.y - a.x*b.z + a.y*b.w + a.z*b.x;
    c.z = a.w*b.z + a.x*b.y - a.y*b.x + a.z*b.w;
    return c;
}

__device__ __forceinline__ Q4 q_conj(Q4 a) {
    Q4 c = {a.w, -a.x, -a.y, -a.z};
    return c;
}

__device__ __forceinline__ Q4 q_norm(Q4 a) {
    float n = sqrtf(a.w*a.w + a.x*a.x + a.y*a.y + a.z*a.z);
    if (n < 1e-12f) { Q4 id = {1.0f, 0.0f, 0.0f, 0.0f}; return id; }
    float inv = 1.0f / n;
    Q4 c = {a.w*inv, a.x*inv, a.y*inv, a.z*inv};
    return c;
}

__device__ __forceinline__ Q4 q_snap_2i(Q4 a, const float4* __restrict__ table_2i) {
    float best_dot = -2.0f;
    int best_i = 0;
    #pragma unroll 4
    for (int i = 0; i < 120; i++) {
        float4 g = table_2i[i];
        float d = a.w*g.x + a.x*g.y + a.y*g.z + a.z*g.w;
        if (d > best_dot) { best_dot = d; best_i = i; }
    }
    float4 bg = table_2i[best_i];
    Q4 out = {bg.x, bg.y, bg.z, bg.w};
    return out;
}

__device__ __forceinline__ int wi(int i, int L) { return (i + L) & (L - 1); }

__device__ __forceinline__ int idx4(int t, int x, int y, int z, int L) {
    return ((((t * L) + x) * L) + y) * L + z;
}

__device__ __forceinline__ Q4 get_link4(const float4* __restrict__ U, int t, int x, int y, int z, int mu, int L) {
    float4 v = U[idx4(wi(t, L), wi(x, L), wi(y, L), wi(z, L), L) * 4 + mu];
    Q4 q = {v.x, v.y, v.z, v.w};
    return q;
}

__device__ __forceinline__ void set_link4(float4* __restrict__ U, int t, int x, int y, int z, int mu, int L, Q4 q) {
    U[idx4(wi(t, L), wi(x, L), wi(y, L), wi(z, L), L) * 4 + mu] = make_float4(q.w, q.x, q.y, q.z);
}

__device__ __forceinline__ void step_coord(int& t, int& x, int& y, int& z, int d, int s) {
    if (d == 0) t += s;
    else if (d == 1) x += s;
    else if (d == 2) y += s;
    else z += s;
}

__device__ __forceinline__ float cube_bianchi_err(const float4* __restrict__ U, int t, int x, int y, int z, int d0, int d1, int d2, int L) {
    // Generic 3D cube embedded in 4D spanned by axes (d0, d1, d2) rooted at O = (t, x, y, z)
    int t1=t, x1=x, y1=y, z1=z; step_coord(t1,x1,y1,z1, d0, 1); // X
    int t2=t, x2=x, y2=y, z2=z; step_coord(t2,x2,y2,z2, d1, 1); // Y
    int t3=t, x3=x, y3=y, z3=z; step_coord(t3,x3,y3,z3, d2, 1); // Z
    int t12=t1, x12=x1, y12=y1, z12=z1; step_coord(t12,x12,y12,z12, d1, 1); // XY
    int t13=t1, x13=x1, y13=y1, z13=z1; step_coord(t13,x13,y13,z13, d2, 1); // XZ
    int t23=t2, x23=x2, y23=y2, z23=z2; step_coord(t23,x23,y23,z23, d2, 1); // YZ

    Q4 ex00 = get_link4(U, t,   x,   y,   z,   d0, L);
    Q4 ex10 = get_link4(U, t2,  x2,  y2,  z2,  d0, L);
    Q4 ex01 = get_link4(U, t3,  x3,  y3,  z3,  d0, L);
    Q4 ex11 = get_link4(U, t23, x23, y23, z23, d0, L);

    Q4 ey00 = get_link4(U, t,   x,   y,   z,   d1, L);
    Q4 ey10 = get_link4(U, t1,  x1,  y1,  z1,  d1, L);
    Q4 ey01 = get_link4(U, t3,  x3,  y3,  z3,  d1, L);
    Q4 ey11 = get_link4(U, t13, x13, y13, z13, d1, L);

    Q4 ez00 = get_link4(U, t,   x,   y,   z,   d2, L);
    Q4 ez10 = get_link4(U, t1,  x1,  y1,  z1,  d2, L);
    Q4 ez01 = get_link4(U, t2,  x2,  y2,  z2,  d2, L);
    Q4 ez11 = get_link4(U, t12, x12, y12, z12, d2, L);

    Q4 F_bot = q_mul(q_conj(ey00), q_mul(q_conj(ex10), q_mul(ey10, ex00)));
    Q4 F_frt = q_mul(q_conj(ex00), q_mul(q_conj(ez10), q_mul(ex01, ez00)));
    Q4 F_lft = q_mul(q_conj(ez00), q_mul(q_conj(ey01), q_mul(ez01, ey00)));
    Q4 F_bck = q_mul(q_conj(ey00), q_mul(q_conj(ez01), q_mul(q_conj(ex11), q_mul(ez11, q_mul(ex10, ey00)))));
    Q4 F_top = q_mul(q_conj(ez00), q_mul(q_conj(ex01), q_mul(q_conj(ey11), q_mul(ex11, q_mul(ey01, ez00)))));
    Q4 F_rgt = q_mul(q_conj(ex00), q_mul(q_conj(ey10), q_mul(q_conj(ez11), q_mul(ey11, q_mul(ez10, ex00)))));

    Q4 B = q_mul(F_rgt, q_mul(F_frt, q_mul(F_top, q_mul(F_lft, q_mul(F_bck, F_bot)))));
    return sqrtf((B.w - 1.0f)*(B.w - 1.0f) + B.x*B.x + B.y*B.y + B.z*B.z);
}

// Compute all 6 plaquettes per 4D site + exact Bianchi closure across all 4 x 16^4 = 262,144 3D cubes
extern "C" __global__ void su2_4d_plaquette_and_bianchi_kernel(
    const float4* __restrict__ U,
    float* __restrict__ out_action,
    float* __restrict__ out_max_bianchi_err,
    float* __restrict__ out_half_tr_xy,
    int L
) {
    int site = blockIdx.x * blockDim.x + threadIdx.x;
    int n_sites = L * L * L * L;
    if (site >= n_sites) return;
    int z = site & (L - 1);
    int tmp = site >> 4;
    int y = tmp & (L - 1);
    tmp >>= 4;
    int x = tmp & (L - 1);
    int t = tmp >> 4;

    // All 6 oriented plaquettes (tx, ty, tz, xy, xz, yz)
    float act_sum = 0.0f;
    float htr_xy = 1.0f;
    const int p0[6] = {0, 0, 0, 1, 1, 2};
    const int p1[6] = {1, 2, 3, 2, 3, 3};
    #pragma unroll
    for (int k = 0; k < 6; k++) {
        int mu = p0[k], nu = p1[k];
        int tm=t, xm=x, ym=y, zm=z; step_coord(tm,xm,ym,zm, mu, 1);
        int tn=t, xn=x, yn=y, zn=z; step_coord(tn,xn,yn,zn, nu, 1);
        Q4 W = q_mul(
            q_conj(get_link4(U, t, x, y, z, nu, L)),
            q_mul(
                q_conj(get_link4(U, tn, xn, yn, zn, mu, L)),
                q_mul(get_link4(U, tm, xm, ym, zm, nu, L), get_link4(U, t, x, y, z, mu, L))
            )
        );
        act_sum += (1.0f - W.w);
        if (k == 3) htr_xy = W.w;
    }
    out_action[site] = act_sum * (1.0f / 6.0f);
    out_half_tr_xy[site] = htr_xy;

    // All 4 orthogonal 3D cubes rooted at this 4D site: (txy, txz, tyz, xyz)
    float b0 = cube_bianchi_err(U, t, x, y, z, 0, 1, 2, L);
    float b1 = cube_bianchi_err(U, t, x, y, z, 0, 1, 3, L);
    float b2 = cube_bianchi_err(U, t, x, y, z, 0, 2, 3, L);
    float b3 = cube_bianchi_err(U, t, x, y, z, 1, 2, 3, L);
    float bmax = fmaxf(fmaxf(b0, b1), fmaxf(b2, b3));
    atomicMax((int*)out_max_bianchi_err, __float_as_int(bmax));
}

// 4D even/odd checkerboard monotonic 6-staple cooling (w=0.5) + optional deterministic 1/sqrt(beta) disorder
extern "C" __global__ void su2_4d_monotonic_staple_kernel(
    float4* __restrict__ U,
    const float4* __restrict__ table_2i,
    int L, int parity, float weight_w, float kick_amp, int use_2i
) {
    int site = blockIdx.x * blockDim.x + threadIdx.x;
    int n_sites = L * L * L * L;
    if (site >= n_sites) return;
    int z = site & (L - 1);
    int tmp = site >> 4;
    int y = tmp & (L - 1);
    tmp >>= 4;
    int x = tmp & (L - 1);
    int t = tmp >> 4;
    if (((t + x + y + z) & 1) != parity) return;

    for (int mu = 0; mu < 4; mu++) {
        Q4 u_cur = get_link4(U, t, x, y, z, mu, L);
        float sw = 0.0f, sx = 0.0f, sy = 0.0f, sz = 0.0f;
        for (int nu = 0; nu < 4; nu++) {
            if (nu == mu) continue;
            int tm=t, xm=x, ym=y, zm=z; step_coord(tm,xm,ym,zm, mu, 1);
            int tn=t, xn=x, yn=y, zn=z; step_coord(tn,xn,yn,zn, nu, 1);
            int tnb=t, xnb=x, ynb=y, znb=z; step_coord(tnb,xnb,ynb,znb, nu, -1);
            int tmn=tm, xmn=xm, ymn=ym, zmn=zm; step_coord(tmn,xmn,ymn,zmn, nu, -1);
            Q4 sf = q_mul(get_link4(U, t,x,y,z, nu, L), q_mul(get_link4(U, tn,xn,yn,zn, mu, L), q_conj(get_link4(U, tm,xm,ym,zm, nu, L))));
            Q4 sb = q_mul(q_conj(get_link4(U, tnb,xnb,ynb,znb, nu, L)), q_mul(get_link4(U, tnb,xnb,ynb,znb, mu, L), get_link4(U, tmn,xmn,ymn,zmn, nu, L)));
            if (sf.w*u_cur.w + sf.x*u_cur.x + sf.y*u_cur.y + sf.z*u_cur.z < 0.0f) { sf.w=-sf.w; sf.x=-sf.x; sf.y=-sf.y; sf.z=-sf.z; }
            if (sb.w*u_cur.w + sb.x*u_cur.x + sb.y*u_cur.y + sb.z*u_cur.z < 0.0f) { sb.w=-sb.w; sb.x=-sb.x; sb.y=-sb.y; sb.z=-sb.z; }
            sw += sf.w + sb.w; sx += sf.x + sb.x; sy += sf.y + sb.y; sz += sf.z + sb.z;
        }
        Q4 target = q_norm(Q4{sw, sx, sy, sz});
        Q4 blended = q_norm(Q4{
            (1.0f - weight_w)*u_cur.w + weight_w*target.w,
            (1.0f - weight_w)*u_cur.x + weight_w*target.x,
            (1.0f - weight_w)*u_cur.y + weight_w*target.y,
            (1.0f - weight_w)*u_cur.z + weight_w*target.z
        });
        if (kick_amp > 0.0f) {
            float fid = (float)(site * 4 + mu + 1);
            float ax = sinf(1.7320508f * fid);
            float ay = cosf(2.2360679f * fid);
            float az = sinf(2.6457513f * fid);
            float an = rsqrtf(ax*ax + ay*ay + az*az + 1e-12f);
            float ha = 0.5f * kick_amp;
            float sa = sinf(ha) * an;
            Q4 kick = {cosf(ha), sa * ax, sa * ay, sa * az};
            blended = q_mul(kick, blended);
        }
        Q4 out = use_2i ? q_snap_2i(q_norm(blended), table_2i) : q_norm(blended);
        set_link4(U, t, x, y, z, mu, L, out);
    }
}
"""


def generate_2i_table_torch(device: torch.device) -> torch.Tensor:
    verts = []
    for i in range(4):
        for s in (-1.0, 1.0):
            v = [0.0, 0.0, 0.0, 0.0]; v[i] = s
            verts.append(v)
    for signs in itertools.product((-0.5, 0.5), repeat=4):
        verts.append(list(signs))
    even_perms = [
        (0,1,2,3),(0,2,3,1),(0,3,1,2),
        (1,0,3,2),(1,2,0,3),(1,3,2,0),
        (2,0,1,3),(2,1,3,0),(2,3,0,1),
        (3,0,2,1),(3,1,0,2),(3,2,1,0),
    ]
    base = (PHI / 2.0, 0.5, 1.0 / (2.0 * PHI), 0.0)
    seen = set()
    for p in even_perms:
        for s0, s1, s2 in itertools.product((-1.0, 1.0), repeat=3):
            vals = [s0 * base[0], s1 * base[1], s2 * base[2], 0.0]
            v = [vals[p[i]] for i in range(4)]
            key = tuple(round(c, 9) for c in v)
            if key not in seen:
                seen.add(key); verts.append(v)
    assert len(verts) == 120
    return torch.tensor(verts, device=device, dtype=torch.float32).contiguous()


def compile_4d_module() -> Tuple[Any, Any, Any]:
    nvrtc_path = Path(torch.__file__).resolve().parent / "lib" / "nvrtc64_120_0.dll"
    nvrtc = ctypes.CDLL(str(nvrtc_path))
    cu = ctypes.WinDLL("nvcuda.dll")
    prog = ctypes.c_void_p()
    assert nvrtc.nvrtcCreateProgram(ctypes.byref(prog), CUDA_SRC.encode("utf-8"), b"su2_4d.cu", 0, None, None) == 0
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
    f_pb = ctypes.c_void_p()
    f_st = ctypes.c_void_p()
    assert cu.cuModuleGetFunction(ctypes.byref(f_pb), mod, b"su2_4d_plaquette_and_bianchi_kernel") == 0
    assert cu.cuModuleGetFunction(ctypes.byref(f_st), mod, b"su2_4d_monotonic_staple_kernel") == 0
    return cu, f_pb, f_st


def make_init_4d_links(L: int, device: torch.device, snap_2i: torch.Tensor | None = None) -> torch.Tensor:
    idx = torch.arange(L ** 4, device=device, dtype=torch.float32)
    U = torch.zeros((L ** 4, 4, 4), device=device, dtype=torch.float32)
    for mu in range(4):
        fid = idx * 4.0 + (mu + 1.0)
        ang = 0.75 * torch.sin(0.37 * fid) + 0.45 * torch.cos(0.19 * fid)
        ax0 = torch.sin(1.732 * fid) + 0.2
        ax1 = torch.cos(2.236 * fid) + 0.2
        ax2 = torch.sin(2.646 * fid) + 0.2
        an = torch.sqrt(ax0*ax0 + ax1*ax1 + ax2*ax2)
        s = torch.sin(0.5 * ang) / an
        U[:, mu, 0] = torch.cos(0.5 * ang)
        U[:, mu, 1] = s * ax0
        U[:, mu, 2] = s * ax1
        U[:, mu, 3] = s * ax2
    if snap_2i is not None:
        flat = U.view(-1, 4)
        best = torch.argmax(flat @ snap_2i.T, dim=1)
        U = snap_2i[best].view(L ** 4, 4, 4).contiguous()
    return U.contiguous()


def measure_4d(cu, f_pb, U, act_buf, b_err_buf, htr_buf, L: int):
    b_err_buf.zero_()
    cu_p = ctypes.c_void_p(U.data_ptr())
    ca_p = ctypes.c_void_p(act_buf.data_ptr())
    cb_p = ctypes.c_void_p(b_err_buf.data_ptr())
    ch_p = ctypes.c_void_p(htr_buf.data_ptr())
    cL = ctypes.c_int(L)
    args = (ctypes.c_void_p * 5)(ctypes.addressof(cu_p), ctypes.addressof(ca_p), ctypes.addressof(cb_p), ctypes.addressof(ch_p), ctypes.addressof(cL))
    e0, e1 = torch.cuda.Event(enable_timing=True), torch.cuda.Event(enable_timing=True)
    n_sites = L ** 4
    e0.record()
    assert cu.cuLaunchKernel(f_pb, (n_sites + 255) // 256, 1, 1, 256, 1, 1, 0, None, args, None) == 0
    e1.record()
    torch.cuda.synchronize()
    mean_act = float(act_buf.mean().item())
    max_b = float(b_err_buf.item())
    ms = float(e0.elapsed_time(e1))
    uniq = int(torch.unique(torch.round(htr_buf * 1000.0)).numel())
    return mean_act, max_b, ms, uniq


def main() -> None:
    device = torch.device("cuda")
    _ = torch.zeros(1, device=device)
    gpu_name = torch.cuda.get_device_name(0)
    cu, f_pb, f_st = compile_4d_module()
    t2i = generate_2i_table_torch(device)
    n_sites = L4 ** 4
    act_buf = torch.empty(n_sites, device=device, dtype=torch.float32)
    htr_buf = torch.empty_like(act_buf)
    b_err_buf = torch.zeros(1, device=device, dtype=torch.float32)
    grid1d = (n_sites + 255) // 256

    # (a) Pure monotonic 6-staple cooling (w=0.5) over 16 sweeps for continuous SU(2)
    U_cool = make_init_4d_links(L4, device, snap_2i=None)
    cool_actions = []
    max_b_cool = 0.0
    a0, b0, _, _ = measure_4d(cu, f_pb, U_cool, act_buf, b_err_buf, htr_buf, L4)
    cool_actions.append(round(a0, 6))
    max_b_cool = max(max_b_cool, b0)
    cu_p = ctypes.c_void_p(U_cool.data_ptr())
    ct_p = ctypes.c_void_p(t2i.data_ptr())
    cL = ctypes.c_int(L4)
    cw = ctypes.c_float(0.5)
    ck0 = ctypes.c_float(0.0)
    cu0 = ctypes.c_int(0)
    for sw in range(1, 17):
        for parity in (0, 1):
            cp = ctypes.c_int(parity)
            ar = (ctypes.c_void_p * 7)(ctypes.addressof(cu_p), ctypes.addressof(ct_p), ctypes.addressof(cL), ctypes.addressof(cp), ctypes.addressof(cw), ctypes.addressof(ck0), ctypes.addressof(cu0))
            assert cu.cuLaunchKernel(f_st, grid1d, 1, 1, 256, 1, 1, 0, None, ar, None) == 0
        ma, mb, _, _ = measure_4d(cu, f_pb, U_cool, act_buf, b_err_buf, htr_buf, L4)
        cool_actions.append(round(ma, 6))
        max_b_cool = max(max_b_cool, mb)
    strictly_monotonic = all(cool_actions[i] > cool_actions[i + 1] for i in range(len(cool_actions) - 1))

    # (b) Deterministic 1/sqrt(beta) disorder sweep comparing SU(2) vs 2I across beta
    betas = [1.0, 2.0, 3.0, 4.5, 6.0, 8.0]
    sweep = []
    max_b_all = max_b_cool
    pb_times = []
    for beta in betas:
        amp = 1.0 / math.sqrt(beta)
        for use_2i, grp in ((0, "SU2"), (1, "2I")):
            # Start from cold vacuum I_4 so we cleanly see 2I crystal-freezing below the 0.190983 gap!
            U = torch.zeros((n_sites, 4, 4), device=device, dtype=torch.float32)
            U[..., 0] = 1.0
            cup = ctypes.c_void_p(U.data_ptr())
            ck = ctypes.c_float(amp)
            cu_flag = ctypes.c_int(use_2i)
            cw_d = ctypes.c_float(0.5)
            for parity in (0, 1):
                cp = ctypes.c_int(parity)
                ar = (ctypes.c_void_p * 7)(ctypes.addressof(cup), ctypes.addressof(ct_p), ctypes.addressof(cL), ctypes.addressof(cp), ctypes.addressof(cw_d), ctypes.addressof(ck), ctypes.addressof(cu_flag))
                assert cu.cuLaunchKernel(f_st, grid1d, 1, 1, 256, 1, 1, 0, None, ar, None) == 0
            ma, mb, ms, uniq = measure_4d(cu, f_pb, U, act_buf, b_err_buf, htr_buf, L4)
            pb_times.append(ms)
            max_b_all = max(max_b_all, mb)
            sweep.append({
                "beta": beta,
                "amp": round(amp, 4),
                "group": grp,
                "mean_action": round(ma, 6),
                "max_bianchi_err": float(f"{mb:.2e}"),
                "unique_trace_shells_1e3": uniq,
                "plaq_bianchi_ms": round(ms, 4),
            })

    vram_mb = float(torch.cuda.memory_allocated() / (1024 * 1024))
    assert max_b_all < 1e-5, f"4D Bianchi err too large: {max_b_all}"
    assert strictly_monotonic, f"Cooling not strictly monotonic: {cool_actions}"

    med_ms = sorted(pb_times)[len(pb_times) // 2]
    report = {
        "probe_id": "metric_hypervoxel_4d_su2_2i_16_4_benchmark",
        "author": "Qamar Munawer",
        "date": "2026-12-20",
        "epistemic_tier": "Tier 1A (verified-finite 4D 16^4 hypercubic lattice; Tier 2 continuum mass gap untouched)",
        "gpu_name": gpu_name,
        "lattice": "16x16x16x16 (65,536 sites, 262,144 FP32 links, 393,216 plaquettes, 262,144 3D cubes, 6 faces/link)",
        "rng_calls": 0,
        "cooling_strictly_monotonic": strictly_monotonic,
        "cooling_16_sweeps_action": cool_actions,
        "max_bianchi_err_all_262144_cubes": float(f"{max_b_all:.2e}"),
        "plaq_bianchi_med_ms": round(med_ms, 4),
        "vram_allocated_mb": round(vram_mb, 2),
        "beta_disorder_sweep": sweep,
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"PASS: metric_hypervoxel_4d_su2_2i_16_4_benchmark | max_bianchi={max_b_all:.2e} | med={med_ms:.4f} ms | VRAM={vram_mb:.2f} MB | sha256={report['sha256'][:16]}...")
    print(f"  Monotonic cooling (16 sweeps, strict={strictly_monotonic}): {cool_actions[0]:.6f} -> {cool_actions[4]:.6f} -> {cool_actions[8]:.6f} -> {cool_actions[16]:.6f}")
    print(f"{'beta':>5}  {'amp':>6}  {'group':<5}  {'mean_action':>11}  {'max_bianchi':>11}  {'shells':>6}  {'ms':>7}")
    for r in sweep:
        print(f"{r['beta']:>5.1f}  {r['amp']:>6.4f}  {r['group']:<5}  {r['mean_action']:>11.6f}  {r['max_bianchi_err']:>11.2e}  {r['unique_trace_shells_1e3']:>6}  {r['plaq_bianchi_ms']:>7.4f}")


if __name__ == "__main__":
    main()
