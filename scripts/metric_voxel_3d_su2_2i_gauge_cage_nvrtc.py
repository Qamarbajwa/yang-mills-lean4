"""Phase 2: 64^3 SU(2) vs. 2I (600-Cell) 3D Cubic Gauge Cage (4 Faces/Link, RTX A2000 NVRTC).

Stores 3 x 64^3 directional unit-quaternion links (U_x, U_y, U_z) in FP32 (float4, 12.0 MiB),
computes all 3 x 64^3 oriented plaquettes (W_xy, W_xz, W_yz) + exact non-abelian 3D cubic
Bianchi product across ALL 262,144 cubes in CUDA, and runs checkerboard 4-staple relaxation
comparing continuous SU(2) vs. discrete 120-element 600-cell subgroup 2I across beta.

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
    / "metric_voxel_3d_su2_2i_gauge_cage_benchmark.json"
)
GRID_N = 64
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
__device__ __forceinline__ int idx3(int x, int y, int z, int L) { return ((z * L) + y) * L + x; }

// Left-multiplied link getter for cube edge (dir 0=x, 1=y, 2=z)
__device__ __forceinline__ Q4 get_link(const float4* __restrict__ U, int x, int y, int z, int dir, int L) {
    float4 v = U[idx3(wi(x, L), wi(y, L), wi(z, L), L) * 3 + dir];
    Q4 q = {v.x, v.y, v.z, v.w};
    return q;
}

__device__ __forceinline__ void set_link(float4* __restrict__ U, int x, int y, int z, int dir, int L, Q4 q) {
    U[idx3(wi(x, L), wi(y, L), wi(z, L), L) * 3 + dir] = make_float4(q.w, q.x, q.y, q.z);
}

// Compute all 3 plaquettes (XY, XZ, YZ) and exact 3D non-abelian cubic Bianchi product
// across ALL 262,144 cubes (matching Probe 690 verified cancellation order!)
extern "C" __global__ void su2_3d_plaquette_and_bianchi_kernel(
    const float4* __restrict__ U,
    float* __restrict__ out_action_sum,
    float* __restrict__ out_max_bianchi_err,
    float* __restrict__ out_half_tr_xy,
    int L
) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    int z = blockIdx.z * blockDim.z + threadIdx.z;
    if (x >= L || y >= L || z >= L) return;

    int xp = wi(x + 1, L), yp = wi(y + 1, L), zp = wi(z + 1, L);
    // 12 edges of unit cube at (x, y, z)
    Q4 ex00 = get_link(U, x, y, z, 0, L);
    Q4 ex10 = get_link(U, x, yp, z, 0, L);
    Q4 ex01 = get_link(U, x, y, zp, 0, L);
    Q4 ex11 = get_link(U, x, yp, zp, 0, L);

    Q4 ey00 = get_link(U, x, y, z, 1, L);
    Q4 ey10 = get_link(U, xp, y, z, 1, L);
    Q4 ey01 = get_link(U, x, y, zp, 1, L);
    Q4 ey11 = get_link(U, xp, y, zp, 1, L);

    Q4 ez00 = get_link(U, x, y, z, 2, L);
    Q4 ez10 = get_link(U, xp, y, z, 2, L);
    Q4 ez01 = get_link(U, x, yp, z, 2, L);
    Q4 ez11 = get_link(U, xp, yp, z, 2, L);

    // 6 oriented faces rooted at O=(x,y,z) via left-multiplication (exact Probe 690 order):
    // Bottom (z=0): O -> X -> XY -> Y -> O
    Q4 F_bot = q_mul(q_conj(ey00), q_mul(q_conj(ex10), q_mul(ey10, ex00)));
    // Front (y=0): O -> Z -> XZ -> X -> O
    Q4 F_frt = q_mul(q_conj(ex00), q_mul(q_conj(ez10), q_mul(ex01, ez00)));
    // Left (x=0): O -> Y -> YZ -> Z -> O
    Q4 F_lft = q_mul(q_conj(ez00), q_mul(q_conj(ey01), q_mul(ez01, ey00)));
    // Back (y=1): O -> Y -> XY -> XYZ -> YZ -> Y -> O
    Q4 F_bck = q_mul(q_conj(ey00), q_mul(q_conj(ez01), q_mul(q_conj(ex11), q_mul(ez11, q_mul(ex10, ey00)))));
    // Top (z=1): O -> Z -> YZ -> XYZ -> XZ -> Z -> O
    Q4 F_top = q_mul(q_conj(ez00), q_mul(q_conj(ex01), q_mul(q_conj(ey11), q_mul(ex11, q_mul(ey01, ez00)))));
    // Right (x=1): O -> X -> XZ -> XYZ -> XY -> X -> O
    Q4 F_rgt = q_mul(q_conj(ex00), q_mul(q_conj(ey10), q_mul(q_conj(ez11), q_mul(ey11, q_mul(ez10, ex00)))));

    // Exact non-abelian 3D cubic Bianchi product: R * F * T * L * Bk * B == I
    Q4 B = q_mul(F_rgt, q_mul(F_frt, q_mul(F_top, q_mul(F_lft, q_mul(F_bck, F_bot)))));
    float b_err = sqrtf((B.w - 1.0f)*(B.w - 1.0f) + B.x*B.x + B.y*B.y + B.z*B.z);

    // Atomic max for float >= 0 via int bitcast (exact IEEE-754 ordering for non-negative floats)
    atomicMax((int*)out_max_bianchi_err, __float_as_int(b_err));

    float act = ((1.0f - F_bot.w) + (1.0f - F_frt.w) + (1.0f - F_lft.w)) * (1.0f / 3.0f);
    int i = idx3(x, y, z, L);
    out_action_sum[i] = act;
    out_half_tr_xy[i] = F_bot.w;
}

// Deterministic checkerboard 4-staple relaxation in 3D (continuous SU(2) or discrete 2I snap)
extern "C" __global__ void su2_3d_staple_relax_kernel(
    float4* __restrict__ U,
    const float4* __restrict__ table_2i,
    int L, int parity, float beta, int use_2i
) {
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    int z = blockIdx.z * blockDim.z + threadIdx.z;
    if (x >= L || y >= L || z >= L) return;
    if (((x + y + z) & 1) != parity) return;

    float mix = fminf(0.85f, 0.14f * beta);
    for (int mu = 0; mu < 3; mu++) {
        Q4 u_cur = get_link(U, x, y, z, mu, L);
        float sw = 0.0f, sx = 0.0f, sy = 0.0f, sz = 0.0f;
        for (int nu = 0; nu < 3; nu++) {
            if (nu == mu) continue;
            // Forward staple
            int x1 = x + (mu == 0 ? 1 : 0), y1 = y + (mu == 1 ? 1 : 0), z1 = z + (mu == 2 ? 1 : 0);
            int x2 = x + (nu == 0 ? 1 : 0), y2 = y + (nu == 1 ? 1 : 0), z2 = z + (nu == 2 ? 1 : 0);
            Q4 s_f = q_mul(get_link(U, x1, y1, z1, nu, L), q_mul(q_conj(get_link(U, x2, y2, z2, mu, L)), q_conj(get_link(U, x, y, z, nu, L))));
            // Backward staple
            int xm = x - (nu == 0 ? 1 : 0), ym = y - (nu == 1 ? 1 : 0), zm = z - (nu == 2 ? 1 : 0);
            int x1m = x1 - (nu == 0 ? 1 : 0), y1m = y1 - (nu == 1 ? 1 : 0), z1m = z1 - (nu == 2 ? 1 : 0);
            Q4 s_b = q_mul(q_conj(get_link(U, x1m, y1m, z1m, nu, L)), q_mul(q_conj(get_link(U, xm, ym, zm, mu, L)), get_link(U, xm, ym, zm, nu, L)));
            // Keep hemisphere coherent with current link
            if (s_f.w*u_cur.w + s_f.x*u_cur.x + s_f.y*u_cur.y + s_f.z*u_cur.z < 0.0f) { s_f.w=-s_f.w; s_f.x=-s_f.x; s_f.y=-s_f.y; s_f.z=-s_f.z; }
            if (s_b.w*u_cur.w + s_b.x*u_cur.x + s_b.y*u_cur.y + s_b.z*u_cur.z < 0.0f) { s_b.w=-s_b.w; s_b.x=-s_b.x; s_b.y=-s_b.y; s_b.z=-s_b.z; }
            sw += s_f.w + s_b.w; sx += s_f.x + s_b.x; sy += s_f.y + s_b.y; sz += s_f.z + s_b.z;
        }
        Q4 target = {sw * 0.25f, sx * 0.25f, sy * 0.25f, sz * 0.25f};
        target = q_norm(target);
        Q4 blended = {(1.0f - mix)*u_cur.w + mix*target.w, (1.0f - mix)*u_cur.x + mix*target.x, (1.0f - mix)*u_cur.y + mix*target.y, (1.0f - mix)*u_cur.z + mix*target.z};
        Q4 out = use_2i ? q_snap_2i(q_norm(blended), table_2i) : q_norm(blended);
        set_link(U, x, y, z, mu, L, out);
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


def compile_cage_module() -> Tuple[Any, Any, Any]:
    if not torch.cuda.is_available():
        raise RuntimeError("HARD_CUDA_GUARD_FAIL: gauge cage requires CUDA RTX A2000")
    nvrtc_path = Path(torch.__file__).resolve().parent / "lib" / "nvrtc64_120_0.dll"
    nvrtc = ctypes.CDLL(str(nvrtc_path))
    cu = ctypes.WinDLL("nvcuda.dll")
    prog = ctypes.c_void_p()
    assert nvrtc.nvrtcCreateProgram(ctypes.byref(prog), CUDA_SRC.encode("utf-8"), b"su2_cage.cu", 0, None, None) == 0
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
    f_rl = ctypes.c_void_p()
    assert cu.cuModuleGetFunction(ctypes.byref(f_pb), mod, b"su2_3d_plaquette_and_bianchi_kernel") == 0
    assert cu.cuModuleGetFunction(ctypes.byref(f_rl), mod, b"su2_3d_staple_relax_kernel") == 0
    return cu, f_pb, f_rl


def make_init_links(L: int, device: torch.device, snap_2i: torch.Tensor | None = None) -> torch.Tensor:
    zz, yy, xx = torch.meshgrid(
        torch.arange(L, device=device, dtype=torch.float32),
        torch.arange(L, device=device, dtype=torch.float32),
        torch.arange(L, device=device, dtype=torch.float32),
        indexing="ij",
    )
    U = torch.zeros((L, L, L, 3, 4), device=device, dtype=torch.float32)
    two_pi = 2.0 * math.pi / float(L)
    for mu in range(3):
        ang = 0.65 * torch.sin(two_pi * (xx + 0.7 * mu)) * torch.cos(two_pi * (yy - 0.5 * mu)) + 0.55 * torch.cos(two_pi * (zz + 0.4 * mu))
        ax0 = torch.sin(two_pi * (yy + mu)) + 0.25
        ax1 = torch.cos(two_pi * (zz - mu)) + 0.25
        ax2 = torch.sin(two_pi * (xx + yy)) + 0.25
        an = torch.sqrt(ax0*ax0 + ax1*ax1 + ax2*ax2)
        s = torch.sin(0.5 * ang) / an
        U[..., mu, 0] = torch.cos(0.5 * ang)
        U[..., mu, 1] = s * ax0
        U[..., mu, 2] = s * ax1
        U[..., mu, 3] = s * ax2
    if snap_2i is not None:
        flat = U.view(-1, 4)
        dots = flat @ snap_2i.T
        best = torch.argmax(dots, dim=1)
        U = snap_2i[best].view(L, L, L, 3, 4).contiguous()
    return U.contiguous()


def run_measure(cu, f_pb, U: torch.Tensor, act_buf: torch.Tensor, b_err_buf: torch.Tensor, htr_buf: torch.Tensor, L: int) -> Tuple[float, float, float, int]:
    b_err_buf.zero_()
    cu_p = ctypes.c_void_p(U.data_ptr())
    ca_p = ctypes.c_void_p(act_buf.data_ptr())
    cb_p = ctypes.c_void_p(b_err_buf.data_ptr())
    ch_p = ctypes.c_void_p(htr_buf.data_ptr())
    cL = ctypes.c_int(L)
    args = (ctypes.c_void_p * 5)(ctypes.addressof(cu_p), ctypes.addressof(ca_p), ctypes.addressof(cb_p), ctypes.addressof(ch_p), ctypes.addressof(cL))
    e0, e1 = torch.cuda.Event(enable_timing=True), torch.cuda.Event(enable_timing=True)
    e0.record()
    gd = (L + 3) // 4
    assert cu.cuLaunchKernel(f_pb, gd, gd, gd, 4, 4, 4, 0, None, args, None) == 0
    e1.record()
    torch.cuda.synchronize()
    mean_act = float(act_buf.mean().item())
    max_b = float(b_err_buf.item())
    ms = float(e0.elapsed_time(e1))
    # Count unique trace shells rounded to 1e-3 (2I has 5 exact shells!)
    uniq = int(torch.unique(torch.round(htr_buf * 1000.0)).numel())
    return mean_act, max_b, ms, uniq


def main() -> None:
    device = torch.device("cuda")
    _ = torch.zeros(1, device=device)
    cu, f_pb, f_rl = compile_cage_module()
    gpu_name = torch.cuda.get_device_name(0)
    t2i = generate_2i_table_torch(device)
    act_buf = torch.empty((GRID_N, GRID_N, GRID_N), device=device, dtype=torch.float32)
    htr_buf = torch.empty_like(act_buf)
    b_err_buf = torch.zeros(1, device=device, dtype=torch.float32)

    betas = [1.0, 2.5, 4.5, 6.5]
    sweep = []
    max_bianchi_all = 0.0
    pb_times = []
    for beta in betas:
        for use_2i, grp in ((0, "SU2"), (1, "2I")):
            U = make_init_links(GRID_N, device, snap_2i=t2i if use_2i else None)
            cu_p = ctypes.c_void_p(U.data_ptr())
            ct_p = ctypes.c_void_p(t2i.data_ptr())
            cL = ctypes.c_int(GRID_N)
            cb = ctypes.c_float(beta)
            cu2 = ctypes.c_int(use_2i)
            for _ in range(4):
                for parity in (0, 1):
                    cp = ctypes.c_int(parity)
                    ar = (ctypes.c_void_p * 6)(ctypes.addressof(cu_p), ctypes.addressof(ct_p), ctypes.addressof(cL), ctypes.addressof(cp), ctypes.addressof(cb), ctypes.addressof(cu2))
                    gd = (GRID_N + 3) // 4
                    assert cu.cuLaunchKernel(f_rl, gd, gd, gd, 4, 4, 4, 0, None, ar, None) == 0
            mean_act, max_b, ms, uniq = run_measure(cu, f_pb, U, act_buf, b_err_buf, htr_buf, GRID_N)
            pb_times.append(ms)
            max_bianchi_all = max(max_bianchi_all, max_b)
            sweep.append({
                "beta": beta,
                "group": grp,
                "mean_action": round(mean_act, 6),
                "max_bianchi_err": float(f"{max_b:.2e}"),
                "unique_trace_shells_1e3": uniq,
                "plaq_bianchi_ms": round(ms, 4),
            })

    vram_mb = float(torch.cuda.memory_allocated() / (1024 * 1024))
    assert max_bianchi_all < 1e-5, f"Bianchi err too large: {max_bianchi_all}"

    med_ms = sorted(pb_times)[len(pb_times) // 2]
    report = {
        "probe_id": "metric_voxel_3d_su2_2i_gauge_cage_benchmark",
        "author": "Qamar Munawer",
        "date": "2026-12-20",
        "epistemic_tier": "Tier 1A (verified-finite 64^3 3D cubic gauge cage; Tier 2 Clay OPEN)",
        "gpu_name": gpu_name,
        "grid": "64x64x64 (262,144 cubes, 3 x 64^3 FP32 unit-quaternion links = 12.0 MiB)",
        "rng_calls": 0,
        "group_2i_order": 120,
        "group_2i_min_action_gap": round(1.0 - PHI / 2.0, 6),
        "max_bianchi_err_all_262144_cubes": float(f"{max_bianchi_all:.2e}"),
        "plaq_bianchi_med_ms": round(med_ms, 4),
        "vram_allocated_mb": round(vram_mb, 2),
        "beta_sweep": sweep,
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"PASS: metric_voxel_3d_su2_2i_gauge_cage_benchmark | max_bianchi={max_bianchi_all:.2e} | med={med_ms:.4f} ms | VRAM={vram_mb:.2f} MB | sha256={report['sha256'][:16]}...")
    print(f"{'beta':>5}  {'group':<5}  {'mean_action':>11}  {'max_bianchi':>11}  {'shells':>6}  {'ms':>7}")
    for r in sweep:
        print(f"{r['beta']:>5.1f}  {r['group']:<5}  {r['mean_action']:>11.6f}  {r['max_bianchi_err']:>11.2e}  {r['unique_trace_shells_1e3']:>6}  {r['plaq_bianchi_ms']:>7.4f}")


if __name__ == "__main__":
    main()
