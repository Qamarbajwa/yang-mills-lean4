import argparse
import ctypes
import glob
import json
import math
import os
import time
from pathlib import Path
import torch

def load_nvrtc_kernels(device):
    major, minor = torch.cuda.get_device_capability(0)
    torch_dir = Path(torch.__file__).resolve().parent
    site_dir = torch_dir.parent
    nvrtc = None
    for d in (torch_dir / "lib", site_dir / "nvidia" / "cuda_nvrtc" / "bin", Path(os.environ.get("CUDA_PATH", "")) / "bin"):
        if d.is_dir():
            if hasattr(os, "add_dll_directory"):
                os.add_dll_directory(str(d))
            matches = sorted(glob.glob(str(d / "nvrtc64_*.dll")))
            if matches:
                nvrtc = ctypes.CDLL(matches[-1])
                break
    if nvrtc is None:
        raise FileNotFoundError("nvrtc64_*.dll not found")
    nvcuda = ctypes.CDLL("nvcuda.dll")

    nvrtc.nvrtcCreateProgram.argtypes = [ctypes.POINTER(ctypes.c_void_p), ctypes.c_char_p, ctypes.c_char_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p]
    nvrtc.nvrtcCompileProgram.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_char_p)]
    nvrtc.nvrtcGetCUBINSize.argtypes = [ctypes.c_void_p, ctypes.POINTER(ctypes.c_size_t)]
    nvrtc.nvrtcGetCUBIN.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    nvrtc.nvrtcGetPTXSize.argtypes = [ctypes.c_void_p, ctypes.POINTER(ctypes.c_size_t)]
    nvrtc.nvrtcGetPTX.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    nvrtc.nvrtcDestroyProgram.argtypes = [ctypes.POINTER(ctypes.c_void_p)]

    nvcuda.cuModuleLoadData.argtypes = [ctypes.POINTER(ctypes.c_void_p), ctypes.c_void_p]
    nvcuda.cuModuleGetFunction.argtypes = [ctypes.POINTER(ctypes.c_void_p), ctypes.c_void_p, ctypes.c_char_p]
    nvcuda.cuLaunchKernel.argtypes = [
        ctypes.c_void_p,
        ctypes.c_uint, ctypes.c_uint, ctypes.c_uint,
        ctypes.c_uint, ctypes.c_uint, ctypes.c_uint,
        ctypes.c_uint, ctypes.c_void_p,
        ctypes.POINTER(ctypes.c_void_p), ctypes.c_void_p,
    ]

    src = r"""
    struct __align__(16) Quat { float w, x, y, z; };

    __device__ __forceinline__ Quat qmul(const Quat& a, const Quat& b) {
        return {
            a.w*b.w - a.x*b.x - a.y*b.y - a.z*b.z,
            a.w*b.x + a.x*b.w + a.y*b.z - a.z*b.y,
            a.w*b.y - a.x*b.z + a.y*b.w + a.z*b.x,
            a.w*b.z + a.x*b.y - a.y*b.x + a.z*b.w
        };
    }

    __device__ __forceinline__ Quat qconj(const Quat& a) {
        return {a.w, -a.x, -a.y, -a.z};
    }

    __device__ __forceinline__ Quat qnorm(const Quat& a) {
        float inv = rsqrtf(fmaxf(a.w*a.w + a.x*a.x + a.y*a.y + a.z*a.z, 1e-24f));
        return {a.w*inv, a.x*inv, a.y*inv, a.z*inv};
    }

    __device__ __forceinline__ int wrap_c(int c, int L) {
        if (c < 0) c += L;
        else if (c >= L) c -= L;
        return c;
    }

    __device__ __forceinline__ int pack_d4(int x0, int x1, int x2, int x3, int L, int half_L) {
        return (((x0 * L + x1) * L + x2) * half_L) + (x3 >> 1);
    }

    __device__ __forceinline__ Quat eval_tri_v(
        const Quat* __restrict__ U, const int* __restrict__ tbl, const int* __restrict__ dx,
        int idx, int d, int L, int half_L, int N
    ) {
        int x3_p = idx % half_L;
        int tmp  = idx / half_L;
        int x2   = tmp % L;
        tmp     /= L;
        int x1   = tmp % L;
        int x0   = tmp / L;
        int x3   = (x3_p << 1) | ((x0 ^ x1 ^ x2) & 1);

        int fx0 = wrap_c(x0 + dx[4*d + 0], L), fx1 = wrap_c(x1 + dx[4*d + 1], L);
        int fx2 = wrap_c(x2 + dx[4*d + 2], L), fx3 = wrap_c(x3 + dx[4*d + 3], L);
        int idx_f = pack_d4(fx0, fx1, fx2, fx3, L, half_L);

        Quat acc = {0.0f, 0.0f, 0.0f, 0.0f};
        const int* row = tbl + d * 32;
        #pragma unroll
        for (int t = 0; t < 8; ++t) {
            int dc = row[4*t + 0], sc = row[4*t + 1];
            int db = row[4*t + 2], sb = row[4*t + 3];
            Quat uc;
            if (sc == 1) {
                uc = U[dc * N + idx_f];
            } else {
                int i_c = pack_d4(
                    wrap_c(fx0 - dx[4*dc + 0], L), wrap_c(fx1 - dx[4*dc + 1], L),
                    wrap_c(fx2 - dx[4*dc + 2], L), wrap_c(fx3 - dx[4*dc + 3], L), L, half_L
                );
                uc = qconj(U[dc * N + i_c]);
            }
            Quat ub;
            if (sb == 1) {
                ub = U[db * N + idx];
            } else {
                int i_b = pack_d4(
                    wrap_c(x0 - dx[4*db + 0], L), wrap_c(x1 - dx[4*db + 1], L),
                    wrap_c(x2 - dx[4*db + 2], L), wrap_c(x3 - dx[4*db + 3], L), L, half_L
                );
                ub = qconj(U[db * N + i_b]);
            }
            Quat p = qmul(uc, qconj(ub));
            acc.w += p.w; acc.x += p.x; acc.y += p.y; acc.z += p.z;
        }
        return qconj(acc);
    }

    extern "C" __global__ void d4_tri_staple_kernel(
        const Quat* __restrict__ U, Quat* __restrict__ v_out,
        const int* __restrict__ tbl, const int* __restrict__ dx,
        int d, int L, int half_L, int N
    ) {
        int idx = blockIdx.x * blockDim.x + threadIdx.x;
        if (idx < N) v_out[idx] = eval_tri_v(U, tbl, dx, idx, d, L, half_L, N);
    }

    extern "C" __global__ void d4_overrelax_kernel(
        Quat* __restrict__ U, const int* __restrict__ tbl, const int* __restrict__ dx,
        int d, int L, int half_L, int N
    ) {
        int idx = blockIdx.x * blockDim.x + threadIdx.x;
        if (idx < N) {
            Quat v_hat = qnorm(eval_tri_v(U, tbl, dx, idx, d, L, half_L, N));
            Quat u_old = U[d * N + idx];
            U[d * N + idx] = qnorm(qmul(qmul(v_hat, qconj(u_old)), v_hat));
        }
    }
    """.encode("utf-8")

    _ = torch.empty(1, device=device)
    prog = ctypes.c_void_p()
    assert nvrtc.nvrtcCreateProgram(ctypes.byref(prog), src, b"d4_fused_gen.cu", 0, None, None) == 0
    opts = (ctypes.c_char_p * 1)(f"--gpu-architecture=sm_{major}{minor}".encode("utf-8"))
    assert nvrtc.nvrtcCompileProgram(prog, 1, opts) == 0
    sz = ctypes.c_size_t()
    if nvrtc.nvrtcGetCUBINSize(prog, ctypes.byref(sz)) == 0 and sz.value > 0:
        buf = ctypes.create_string_buffer(sz.value)
        assert nvrtc.nvrtcGetCUBIN(prog, buf) == 0
    else:
        assert nvrtc.nvrtcGetPTXSize(prog, ctypes.byref(sz)) == 0
        buf = ctypes.create_string_buffer(sz.value)
        assert nvrtc.nvrtcGetPTX(prog, buf) == 0
    nvrtc.nvrtcDestroyProgram(ctypes.byref(prog))

    mod, fn_st, fn_or = ctypes.c_void_p(), ctypes.c_void_p(), ctypes.c_void_p()
    assert nvcuda.cuModuleLoadData(ctypes.byref(mod), ctypes.cast(buf, ctypes.c_void_p)) == 0
    assert nvcuda.cuModuleGetFunction(ctypes.byref(fn_st), mod, b"d4_tri_staple_kernel") == 0
    assert nvcuda.cuModuleGetFunction(ctypes.byref(fn_or), mod, b"d4_overrelax_kernel") == 0
    return nvcuda, fn_st, fn_or

def build_d4_geometry(L, device):
    assert L >= 4 and L % 2 == 0, "L must be an even integer >= 4"
    half_L = L // 2
    N = (L ** 4) // 2
    D4_DX = [(1,1,0,0),(1,-1,0,0),(1,0,1,0),(1,0,-1,0),(1,0,0,1),(1,0,0,-1),
             (0,1,1,0),(0,1,-1,0),(0,1,0,1),(0,1,0,-1),(0,0,1,1),(0,0,1,-1)]
    ALL_24 = [(d, +1, v) for d, v in enumerate(D4_DX)] + [(d, -1, tuple(-c for c in v)) for d, v in enumerate(D4_DX)]
    VEC_TO_DIR = {v: (d, s) for d, s, v in ALL_24}

    idx_all = torch.arange(N, device=device, dtype=torch.int64)
    x3_p = idx_all % half_L
    tmp = idx_all // half_L
    x2 = tmp % L
    tmp = tmp // L
    x1 = tmp % L
    x0 = tmp // L
    x3 = (x3_p << 1) | ((x0 ^ x1 ^ x2) & 1)

    def shift_idx(v):
        nx0, nx1 = (x0 + v[0]) % L, (x1 + v[1]) % L
        nx2, nx3 = (x2 + v[2]) % L, (x3 + v[3]) % L
        return (((nx0 * L + nx1) * L + nx2) * half_L) + (nx3 >> 1)

    nb_fwd = [shift_idx(v) for v in D4_DX]
    nb_bwd = [shift_idx(tuple(-c for c in v)) for v in D4_DX]

    tri_tbl, spatial_staples = [], {}
    for d, vd in enumerate(D4_DX):
        s4, s3 = [], []
        for db, sb, vb in ALL_24:
            if sum(a * b for a, b in zip(vd, vb)) == 1:
                vc = tuple(b - a for a, b in zip(vd, vb))
                dc, sc = VEC_TO_DIR[vc]
                s4.append([dc, sc, db, sb])
                if vd[0] == 0 and vb[0] == 0 and vc[0] == 0:
                    s3.append((dc, sc, db, sb))
        tri_tbl.append(s4)
        if d >= 6:
            spatial_staples[d] = s3

    return dict(
        L=L, half_L=half_L, N=N, slice_n=N // L, idx_all=idx_all,
        dirs=D4_DX,
        nb_fwd=nb_fwd, nb_bwd=nb_bwd, spatial_staples=spatial_staples,
        tbl_dev=torch.tensor(tri_tbl, device=device, dtype=torch.int32).contiguous(),
        dx_dev=torch.tensor(D4_DX, device=device, dtype=torch.int32).contiguous(),
    )

def qmul(a, b):
    return torch.stack([
        a[..., 0]*b[..., 0] - a[..., 1]*b[..., 1] - a[..., 2]*b[..., 2] - a[..., 3]*b[..., 3],
        a[..., 0]*b[..., 1] + a[..., 1]*b[..., 0] + a[..., 2]*b[..., 3] - a[..., 3]*b[..., 2],
        a[..., 0]*b[..., 2] - a[..., 1]*b[..., 3] + a[..., 2]*b[..., 0] + a[..., 3]*b[..., 1],
        a[..., 0]*b[..., 3] + a[..., 1]*b[..., 2] - a[..., 2]*b[..., 1] + a[..., 3]*b[..., 0],
    ], dim=-1)

def qconj(a): return torch.stack([a[..., 0], -a[..., 1], -a[..., 2], -a[..., 3]], dim=-1)
def qnorm(a): return a / a.square().sum(dim=-1, keepdim=True).sqrt().clamp_min(1e-12)

def qexp_mul(Z, U):
    theta = Z.square().sum(dim=-1, keepdim=True).sqrt()
    sinc = torch.where(theta > 1e-4, torch.sin(theta) / theta.clamp_min(1e-12), 1.0 - theta.square() / 6.0)
    expZ = torch.cat([torch.cos(theta), Z * sinc], dim=-1)
    return qnorm(qmul(expZ, U))

def compute_spatial_staple(U, d, g):
    acc = torch.zeros((g["N"], 4), device=U.device, dtype=torch.float32)
    xf = g["nb_fwd"][d]
    for dc, sc, db, sb in g["spatial_staples"][d]:
        uc = U[dc, xf] if sc == 1 else qconj(U[dc, g["nb_bwd"][dc][xf]])
        ub = U[db, g["idx_all"]] if sb == 1 else qconj(U[db, g["nb_bwd"][db][g["idx_all"]]])
        acc = acc + qmul(uc, qconj(ub))
    return acc

def sample_a0_exact(alpha):
    dev = alpha.device
    a0 = torch.ones_like(alpha)
    tiny, small, large = alpha < 1e-4, (alpha >= 1e-4) & (alpha < 1.5), alpha >= 1.5
    if tiny.any():
        a0[tiny] = qnorm(torch.randn((int(tiny.sum().item()), 4), device=dev))[:, 0]
    for mask_r, is_large in ((small, False), (large, True)):
        active = mask_r.nonzero(as_tuple=True)[0]
        for _ in range(128):
            if active.numel() == 0: break
            a_sub = alpha[active]
            if not is_large:
                x = (1.0 + torch.log1p(-torch.rand_like(a_sub) * (-torch.expm1(-2.0 * a_sub))) / a_sub).clamp(-1.0, 1.0)
                ok = (torch.rand_like(a_sub) ** 2) <= (1.0 - x * x).clamp_min(0.0)
                a0[active[ok]] = x[ok]
            else:
                w = -torch.log(torch.rand_like(a_sub).clamp_min(1e-12)) + 0.5 * (torch.randn_like(a_sub) ** 2)
                lam2 = w / (2.0 * a_sub)
                ok = (torch.rand_like(a_sub) ** 2) <= (1.0 - lam2)
                a0[active[ok]] = (1.0 - 2.0 * lam2[ok]).clamp(-1.0, 1.0)
            active = active[~ok]
    return a0

def solve_cosh(c0, c1, t0, L):
    if c0 <= 0.0 or c1 <= 0.0 or c0 <= c1: return float("nan")
    ratio, half = c0 / c1, 0.5 * L
    a0, a1 = abs(t0 - half), abs(t0 + 1 - half)
    def f(m):
        lc = lambda z: abs(z) + math.log1p(math.exp(-2.0 * abs(z))) - math.log(2.0)
        return math.exp(lc(m * a0) - lc(m * a1))
    lo, hi = 1e-5, 12.0
    for _ in range(60):
        mid = 0.5 * (lo + hi)
        if f(mid) < ratio: lo = mid
        else: hi = mid
    return 0.5 * (lo + hi)

def interp_t0(t_grid, E_curve, target_c):
    t2E = [t * t * e for t, e in zip(t_grid, E_curve)]
    for k in range(1, len(t_grid)):
        if t2E[k] >= target_c:
            y0, y1 = t2E[k - 1], t2E[k]
            frac = (target_c - y0) / max(y1 - y0, 1e-18)
            return t_grid[k - 1] + frac * (t_grid[k] - t_grid[k - 1])
    return float("nan")

def jk_err(vals):
    valid = [x for x in vals if not math.isnan(x)]
    if len(valid) != len(vals) or len(valid) < 2:
        return float("nan")
    n = len(valid)
    mean = sum(valid) / n
    return math.sqrt(((n - 1) / n) * sum((x - mean) ** 2 for x in valid))

def run_gevp_and_flow(args):
    device = torch.device("cuda")
    nvcuda, fn_st, fn_or = load_nvrtc_kernels(device)
    g = build_d4_geometry(args.L, device)
    N = g["N"]
    grid_x = (N + 255) // 256
    smear_lvls = tuple(int(x) for x in args.smear.split(","))
    M = len(smear_lvls)
    v_buf = torch.empty((N, 4), device=device, dtype=torch.float32)

    p_tbl = ctypes.c_void_p(g["tbl_dev"].data_ptr())
    p_dx = ctypes.c_void_p(g["dx_dev"].data_ptr())
    c_L, c_hL, c_N = ctypes.c_int(args.L), ctypes.c_int(g["half_L"]), ctypes.c_int(N)

    def launch_staple(U_field, d):
        stream = ctypes.c_void_p(torch.cuda.current_stream().cuda_stream)
        p_u, p_v = ctypes.c_void_p(U_field.data_ptr()), ctypes.c_void_p(v_buf.data_ptr())
        c_d = ctypes.c_int(d)
        args_k = (ctypes.c_void_p * 8)(*[ctypes.cast(ctypes.byref(x), ctypes.c_void_p) for x in (p_u, p_v, p_tbl, p_dx, c_d, c_L, c_hL, c_N)])
        assert nvcuda.cuLaunchKernel(fn_st, grid_x, 1, 1, 256, 1, 1, 0, stream, args_k, None) == 0

    def heatbath_fused(U, beta):
        for d in range(12):
            launch_staple(U, d)
            k = v_buf.square().sum(dim=-1).sqrt()
            v_hat = v_buf / k.clamp_min(1e-12).unsqueeze(-1)
            a0 = sample_a0_exact(beta * k)
            vec = torch.randn((N, 3), device=device)
            vec = vec / vec.square().sum(dim=-1, keepdim=True).sqrt().clamp_min(1e-12)
            r = torch.cat([a0.unsqueeze(-1), vec * (1.0 - a0 * a0).clamp_min(0.0).sqrt().unsqueeze(-1)], dim=-1)
            U[d] = qnorm(qmul(r, v_hat))

    def overrelax_fused(U):
        stream = ctypes.c_void_p(torch.cuda.current_stream().cuda_stream)
        p_u = ctypes.c_void_p(U.data_ptr())
        for d in range(12):
            c_d = ctypes.c_int(d)
            args_k = (ctypes.c_void_p * 7)(*[ctypes.cast(ctypes.byref(x), ctypes.c_void_p) for x in (p_u, p_tbl, p_dx, c_d, c_L, c_hL, c_N)])
            assert nvcuda.cuLaunchKernel(fn_or, grid_x, 1, 1, 256, 1, 1, 0, stream, args_k, None) == 0

    def flow_force_and_E(W):
        Z = torch.empty((12, N, 3), device=device, dtype=torch.float32)
        plaq_acc = 0.0
        for d in range(12):
            launch_staple(W, d)
            W_tri = qmul(W[d], qconj(v_buf))
            plaq_acc += W_tri[:, 0].double().mean().item() / 8.0
            Z[d] = -1.5 * W_tri[:, 1:]
        return Z, 32.0 * (1.0 - plaq_acc / 12.0)

    def measure_flow_curve(U_in, dt, n_steps):
        W = U_in.clone().contiguous()
        E_hist = []
        for _ in range(n_steps):
            Z0, E_val = flow_force_and_E(W)
            E_hist.append(E_val)
            W = qexp_mul((0.25 * dt) * Z0, W)
            Z1, _ = flow_force_and_E(W)
            W = qexp_mul(((8.0 / 9.0) * dt) * Z1 - ((17.0 / 36.0) * dt) * Z0, W)
            Z2, _ = flow_force_and_E(W)
            W = qexp_mul(((3.0 / 4.0) * dt) * Z2 - ((8.0 / 9.0) * dt) * Z1 + ((17.0 / 36.0) * dt) * Z0, W)
        _, E_last = flow_force_and_E(W)
        E_hist.append(E_last)
        return E_hist

    def ape_step(U_sm, alpha=0.5):
        U_next = U_sm.clone()
        for d in range(6, 12):
            st = qconj(compute_spatial_staple(U_sm, d, g))
            U_next[d] = qnorm((1.0 - alpha) * U_sm[d] + (alpha / 4.0) * st)
        return U_next

    def measure_0pp(U_sm):
        sv = torch.zeros(N, device=device, dtype=torch.float64)
        for d in range(6, 12):
            sv += qmul(U_sm[d], compute_spatial_staple(U_sm, d, g))[:, 0].double() / 4.0
        return (sv / 6.0).view(args.L, g["slice_n"]).mean(dim=1)

    n_flow_steps = int(round(args.flow_tmax / args.flow_dt))
    t_grid = [s * args.flow_dt for s in range(n_flow_steps + 1)]
    block_sz = args.flow_stride if args.flow_stride > 0 else max(1, args.cfgs // 50)
    n_blocks = args.cfgs // block_sz
    used_cfgs = n_blocks * block_sz

    print(
        f"Device: {torch.cuda.get_device_name(0)} | Fixed-EV NVRTC D4 {args.L}^4/2 = {N:,} sites | "
        f"beta={args.beta:.2f} | cfgs={used_cfgs} ({n_blocks}x{block_sz}) | APE={smear_lvls}"
    )
    torch.manual_seed(args.seed)
    U = qnorm(torch.randn((12, N, 4), device=device, dtype=torch.float32)).contiguous()

    t0_wall = time.perf_counter()
    for _ in range(args.therm):
        heatbath_fused(U, args.beta)
        for _ in range(4): overrelax_fused(U)

    O = torch.empty((used_cfgs, M, args.L), device=device, dtype=torch.float64)
    E_flows = []
    for c in range(used_cfgs):
        for _ in range(2):
            heatbath_fused(U, args.beta)
            for _ in range(4): overrelax_fused(U)
        U_sm, idx = U.clone(), 0
        for s in range(1, max(smear_lvls) + 1):
            U_sm = ape_step(U_sm)
            if s == smear_lvls[idx]:
                O[c, idx] = measure_0pp(U_sm); idx += 1
        if args.flow_stride > 0 and (c + 1) % block_sz == 0:
            E_flows.append(measure_flow_curve(U, args.flow_dt, n_flow_steps))

    torch.cuda.synchronize()
    elapsed = time.perf_counter() - t0_wall
    O_blk = O.cpu().view(n_blocks, block_sz, M, args.L)

    def gevp_fixed(samples, t_ref=1):
        dO = samples - samples.mean(dim=(0, 2), keepdim=True)
        half_T = args.L // 2
        C = torch.zeros((half_T + 1, M, M), dtype=torch.float64)
        for dt in range(half_T + 1):
            cm = torch.einsum("cal,cbl->ab", dO, torch.roll(dO, shifts=-dt, dims=2)) / (samples.shape[0] * args.L)
            C[dt] = 0.5 * (cm + cm.T)
        ev0, vec0 = torch.linalg.eigh(C[0])
        isq = vec0 @ torch.diag(ev0.clamp_min(1e-18).rsqrt()) @ vec0.T
        m_ref = isq @ C[t_ref] @ isq
        _, vec_ref = torch.linalg.eigh(0.5 * (m_ref + m_ref.T))
        v0 = isq @ vec_ref[:, -1]
        return torch.einsum("a,tab,b->t", v0, C, v0)

    c_full = gevp_fixed(O_blk.reshape(-1, M, args.L), t_ref=1)
    c_jk = torch.stack([
        gevp_fixed(torch.cat([O_blk[:b], O_blk[b + 1:]], dim=0).reshape(-1, M, args.L), t_ref=1)
        for b in range(n_blocks)
    ])
    c_err = torch.sqrt(((n_blocks - 1) / n_blocks) * ((c_jk - c_jk.mean(dim=0)) ** 2).sum(dim=0))

    flow_summary = {}
    s8_full, s8_jk = {}, {}
    if E_flows:
        E_t = torch.tensor(E_flows, dtype=torch.float64)
        E_mean = E_t.mean(dim=0).tolist()
        E_jk = [(E_t.sum(dim=0) - E_t[b]) / (n_blocks - 1) for b in range(n_blocks)]
        print(f"\nDone in {elapsed:.2f} s | Flow checkpoints t^2<E(t)>:")
        for t_chk in sorted({0.5, 1.0, 2.0, args.flow_tmax}):
            k = min(n_flow_steps, int(round(t_chk / args.flow_dt)))
            t_v = t_grid[k]
            print(f"  t={t_v:4.2f}: t^2<E(t)> = {t_v*t_v*E_mean[k]:.5f} (P_tri={1.0 - E_mean[k]/32.0:.6f})")
        for c_ref in (0.10, 0.15):
            key = f"c={c_ref:.2f}"
            t0_v = interp_t0(t_grid, E_mean, c_ref)
            t0_jk_v = [interp_t0(t_grid, E_jk[b].tolist(), c_ref) for b in range(n_blocks)]
            s8_v = math.sqrt(8.0 * t0_v) if not math.isnan(t0_v) else float("nan")
            s8_jk_v = [math.sqrt(8.0 * x) if not math.isnan(x) else float("nan") for x in t0_jk_v]
            t0_e, s8_e = jk_err(t0_jk_v), jk_err(s8_jk_v)
            flow_summary[key] = dict(t0=t0_v, t0_err=t0_e, sqrt8t0=s8_v, sqrt8t0_err=s8_e)
            s8_full[key], s8_jk[key] = s8_v, s8_jk_v
            print(f"  Scale ({key}): t0 = {t0_v:.4f} +/- {t0_e:.4f} | sqrt(8 t0)/a = {s8_v:.4f} +/- {s8_e:.4f}")
    else:
        print(f"\nDone in {elapsed:.2f} s")

    print(f"\n{'dt':>2} | {'C_proj(dt) [fixed v0]':>21} | {'S/N':>6} | {'m_eff(dt->dt+1)':>21} | {'sqrt(8t0)*m [c=0.15]':>22}")
    print("-" * 84)
    rows = []
    for dt in range(5):
        v, e = c_full[dt].item(), c_err[dt].item()
        sn = v / e if (dt > 0 and e > 1e-12) else 0.0
        m_str, r15_str = "—", "—"
        m_val, m_e = float("nan"), float("nan")
        r10_v, r10_e, r15_v, r15_e = float("nan"), float("nan"), float("nan"), float("nan")
        if dt < 4:
            m_val = solve_cosh(c_full[dt].item(), c_full[dt + 1].item(), dt, args.L)
            m_jk_list = [solve_cosh(c_jk[b, dt].item(), c_jk[b, dt + 1].item(), dt, args.L) for b in range(n_blocks)]
            m_e = jk_err(m_jk_list)
            m_str = f"{m_val:.4f} +/- {m_e:.4f}" if not math.isnan(m_e) else f"{m_val:.4f} (noisy)"
            for key in ("c=0.10", "c=0.15"):
                if key in s8_full and not math.isnan(s8_full[key]) and not math.isnan(m_val):
                    rv = s8_full[key] * m_val
                    re = jk_err([s8_jk[key][b] * m_jk_list[b] for b in range(n_blocks)])
                    if key == "c=0.10":
                        r10_v, r10_e = rv, re
                    else:
                        r15_v, r15_e = rv, re
                        r15_str = f"{rv:.4f} +/- {re:.4f}" if not math.isnan(re) else f"{rv:.4f} (noisy)"
        print(f"{dt:2d} | {v:9.5f} +/- {e:7.5f} | {sn:5.1f}s | {m_str:>21} | {r15_str:>22}")
        rows.append(dict(
            dt=dt, c_proj=v, c_proj_err=e, snr=sn, m_eff=m_val, m_eff_err=m_e,
            sqrt8t0_m_c10=r10_v, sqrt8t0_m_c10_err=r10_e,
            sqrt8t0_m_c15=r15_v, sqrt8t0_m_c15_err=r15_e,
        ))

    out_path = Path(__file__).with_name(f"d4_fixed_L{args.L}_b{args.beta:.2f}_c{used_cfgs}.json")
    out_path.write_text(json.dumps(dict(
        method="fixed_eigenvector_tref1", beta=args.beta, L=args.L, cfgs=used_cfgs,
        n_blocks=n_blocks, smear=smear_lvls, elapsed_s=elapsed, flow=flow_summary, spectrum=rows
    ), indent=2), encoding="utf-8")
    print(f"\nSaved calibrated JSON artifact: {out_path}")


# --- D4 16-Plane Equilateral Tight Frame & 48-Pair Isoclinic Topological Charge ---
# Canonical 2*w_a in {-1, 0, 1}^6 in basis (e01, e02, e03, e12, e13, e23)
D4_B16 = (
    (0, 0, 0, 1, -1, -1), (0, 0, 0, 1, -1, 1), (0, 0, 0, 1, 1, -1), (0, 0, 0, 1, 1, 1),
    (0, 1, -1, 0, 0, -1), (0, 1, -1, 0, 0, 1), (0, 1, 1, 0, 0, -1), (0, 1, 1, 0, 0, 1),
    (1, -1, 0, -1, 0, 0), (1, -1, 0, 1, 0, 0), (1, 0, -1, 0, -1, 0), (1, 0, -1, 0, 1, 0),
    (1, 0, 1, 0, -1, 0), (1, 0, 1, 0, 1, 0), (1, 1, 0, -1, 0, 0), (1, 1, 0, 1, 0, 0),
)
D4_ISO48 = (
    (0, 6, 1), (0, 7, 1), (0, 8, -1), (0, 9, -1), (0, 10, -1), (0, 11, -1),
    (1, 6, 1), (1, 7, 1), (1, 12, 1), (1, 13, 1), (1, 14, 1), (1, 15, 1),
    (2, 4, -1), (2, 5, -1), (2, 10, -1), (2, 11, -1), (2, 14, -1), (2, 15, -1),
    (3, 4, -1), (3, 5, -1), (3, 8, 1), (3, 9, 1), (3, 12, 1), (3, 13, 1),
    (4, 9, -1), (4, 11, -1), (4, 13, -1), (4, 15, -1),
    (5, 8, 1), (5, 10, 1), (5, 12, 1), (5, 14, 1),
    (6, 8, -1), (6, 11, -1), (6, 13, -1), (6, 14, -1),
    (7, 9, 1), (7, 10, 1), (7, 12, 1), (7, 15, 1),
    (8, 11, 1), (8, 12, -1), (9, 10, -1), (9, 13, 1),
    (10, 14, 1), (11, 15, -1), (12, 15, 1), (13, 14, -1),
)


def build_d4_hexagon_clover(L, device):
    """Build 6 canonically oriented equilateral triangles per plane (hexagon clover around site x)."""
    D4_DX = [(1,1,0,0),(1,-1,0,0),(1,0,1,0),(1,0,-1,0),(1,0,0,1),(1,0,0,-1),
             (0,1,1,0),(0,1,-1,0),(0,1,0,1),(0,1,0,-1),(0,0,1,1),(0,0,1,-1)]
    ALL_24 = [(d, +1, v) for d, v in enumerate(D4_DX)] + [(d, -1, tuple(-c for c in v)) for d, v in enumerate(D4_DX)]
    VEC_TO_DIR = {v: (d, s) for d, s, v in ALL_24}
    pairs = [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]
    b16_map = {r: i for i, r in enumerate(D4_B16)}
    plane_tris = [[] for _ in range(16)]
    for d1, s1, v1 in ALL_24:
        for d2, s2, v2 in ALL_24:
            if sum(a * b for a, b in zip(v1, v2)) == 1:
                w = tuple(v1[i] * v2[j] - v1[j] * v2[i] for (i, j) in pairs)
                if w in b16_map:
                    vc = tuple(b - a for a, b in zip(v1, v2))
                    dc, sc = VEC_TO_DIR[vc]
                    plane_tris[b16_map[w]].append((d1, s1, dc, sc, d2, s2))
    assert all(len(lst) == 6 for lst in plane_tris)
    return plane_tris, D4_DX


def measure_q_d4_field(U, g, plane_tris, use_log=False):
    """Compute exact 48-pair isoclinic topological charge density q_site(x), Q_D4, and action density."""
    idx = g["idx_all"]
    N = g["N"]
    dtype = U.dtype

    def gl(d, s, si):
        return U[d, si] if s == 1 else qconj(U[d, g["nb_bwd"][d][si]])

    q_planes = []
    act_site = torch.zeros(N, device=U.device, dtype=torch.float64)
    for p in range(16):
        acc = torch.zeros((N, 3), device=U.device, dtype=torch.float64)
        for (d1, s1, dc, sc, d2, s2) in plane_tris[p]:
            xf = g["nb_fwd"][d1] if s1 == 1 else g["nb_bwd"][d1][idx]
            utri = qmul(qmul(gl(d1, s1, idx), gl(dc, sc, xf)), qconj(gl(d2, s2, idx)))
            if use_log:
                vec = utri[:, 1:].double()
                vn = vec.square().sum(dim=-1, keepdim=True).sqrt()
                ang = torch.atan2(vn, utri[:, :1].double())
                scale = torch.where(vn > 1e-12, ang / vn.clamp_min(1e-12), torch.ones_like(vn))
                acc += vec * scale
            else:
                acc += utri[:, 1:].double()
        qm = acc / 6.0
        q_planes.append(qm)
        act_site += qm.square().sum(dim=-1)

    ss = torch.zeros(N, device=U.device, dtype=torch.float64)
    for a, b, sgn in D4_ISO48:
        ss += sgn * (q_planes[a] * q_planes[b]).sum(dim=-1)
    q_site = ss / (8.0 * math.pi * math.pi)
    s_site = (2.0 * act_site) / (8.0 * math.pi * math.pi)
    return q_site, s_site


def run_topo_and_bpst(args):
    """Run deterministic BPST instanton check + GPU Wilson-flowed Q_D4(t), chi_top & 0-+ correlator."""
    import hashlib
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = args.L
    g = build_d4_geometry(L, device)
    plane_tris, D4_DX = build_d4_hexagon_clover(L, device)
    N = g["N"]
    half_L = g["half_L"]
    idx = g["idx_all"]
    x3_p = idx % half_L; tmp = idx // half_L; x2 = tmp % L; tmp = tmp // L; x1 = tmp % L; x0 = tmp // L
    x3 = (x3_p << 1) | ((x0 ^ x1 ^ x2) & 1)
    X = torch.stack([x0, x1, x2, x3], dim=-1).double()
    x0_c = torch.tensor([L / 2.0 - 0.5] * 4, dtype=torch.float64, device=device)
    r_site = (X - x0_c).square().sum(dim=-1).sqrt()

    def make_eta(sd):
        sgn = 1.0 if sd else -1.0
        E = torch.zeros((3, 4, 4), dtype=torch.float64, device=device)
        E[0, 0, 1] = 1; E[0, 1, 0] = -1; E[0, 2, 3] = sgn; E[0, 3, 2] = -sgn
        E[1, 0, 2] = 1; E[1, 2, 0] = -1; E[1, 3, 1] = sgn; E[1, 1, 3] = -sgn
        E[2, 0, 3] = 1; E[2, 3, 0] = -1; E[2, 1, 2] = sgn; E[2, 2, 1] = -sgn
        return E

    def build_bpst(rho, sd, wrap=True):
        s_sd = 1.0 if sd else -1.0
        eta = make_eta(sd)
        U = torch.empty((12, N, 4), dtype=torch.float64, device=device)
        n_sub = 10
        for d, v in enumerate(D4_DX):
            vt = torch.tensor(v, dtype=torch.float64, device=device)
            u_acc = torch.zeros((N, 4), dtype=torch.float64, device=device)
            u_acc[:, 0] = 1.0
            v_eta = torch.einsum("m,amn->an", vt, eta)
            for k in range(n_sub):
                s = (k + 0.5) / n_sub
                dx = X + s * vt - x0_c
                if wrap:
                    dx = dx - L * torch.round(dx / L)
                r2 = dx.square().sum(dim=-1, keepdim=True)
                Av = (2.0 * s_sd / (r2 + rho * rho)) * (dx @ v_eta.T)
                ang = 0.5 * (Av / n_sub)
                th = ang.square().sum(dim=-1, keepdim=True).sqrt()
                sinc = torch.where(th > 1e-8, torch.sin(th) / th.clamp_min(1e-12), 1.0 - th * th / 6.0)
                u_acc = qmul(u_acc, torch.cat([torch.cos(th), ang * sinc], dim=-1))
            U[d] = qnorm(u_acc)
        return U

    print(f"=== D4 16-Plane / 48-Pair Isoclinic BPST Validation (L={L}, {N:,} sites, {device}) ===")
    bpst_rows = []
    for rho in (2.5, 3.5, 4.5):
        U_sd = build_bpst(rho, True, wrap=False)
        U_asd = build_bpst(rho, False, wrap=False)
        q_sd, s_sd = measure_q_d4_field(U_sd, g, plane_tris, use_log=False)
        q_asd, _ = measure_q_d4_field(U_asd, g, plane_tris, use_log=False)
        q_sd_log, s_sd_log = measure_q_d4_field(U_sd, g, plane_tris, use_log=True)
        q_exact = 2.0 * (6.0 * (rho ** 4) / (math.pi ** 2)) / ((r_site ** 2 + rho ** 2) ** 4)
        m = r_site <= 3.5
        i0 = int(torch.argmin(r_site).item())
        row = dict(
            rho=rho,
            inner_q_over_cont=round(float((q_sd[m].sum() / q_exact[m].sum()).item()), 6),
            inner_q_over_cont_log=round(float((q_sd_log[m].sum() / q_exact[m].sum()).item()), 6),
            inner_bog_ratio=round(float((q_sd[m].sum() / s_sd[m].sum()).item()), 6),
            center_bog_ratio=round(float((q_sd[i0] / s_sd[i0]).item()), 6),
            sd_asd_asym=float(abs((q_sd.sum() + q_asd.sum()).item())),
        )
        bpst_rows.append(row)
        print(
            f"  rho={rho:.1f} | inner q/cont={row['inner_q_over_cont']:.5f} (log={row['inner_q_over_cont_log']:.5f}) "
            f"| inner q/s_bog={row['inner_bog_ratio']:.6f} | center q/s_bog={row['center_bog_ratio']:.6f} "
            f"| SD+ASD asym={row['sd_asd_asym']:.2e}"
        )

    # Gauge invariance test on rho=3.5 SD
    U_ref = build_bpst(3.5, True, wrap=True)
    q_raw, _ = measure_q_d4_field(U_ref, g, plane_tris, use_log=False)
    torch.manual_seed(123)
    G = qnorm(torch.randn((N, 4), dtype=torch.float64, device=device))
    U_gt = torch.empty_like(U_ref)
    for d in range(12):
        U_gt[d] = qmul(qmul(G, U_ref[d]), qconj(G[g["nb_fwd"][d]]))
    q_gt, _ = measure_q_d4_field(U_gt, g, plane_tris, use_log=False)
    gauge_diff = float(abs((q_raw.sum() - q_gt.sum()).item()))
    print(f"  Gauge invariance |Q_raw - Q_gt| = {gauge_diff:.2e}")

    topo_mc = {}
    if args.topo_flow and torch.cuda.is_available():
        nvcuda, fn_st, fn_or = load_nvrtc_kernels(device)
        grid_x = (N + 255) // 256
        v_buf = torch.empty((N, 4), device=device, dtype=torch.float32)
        p_tbl = ctypes.c_void_p(g["tbl_dev"].data_ptr())
        p_dx = ctypes.c_void_p(g["dx_dev"].data_ptr())
        c_L, c_hL, c_N = ctypes.c_int(L), ctypes.c_int(half_L), ctypes.c_int(N)

        def launch_staple(U_field, d):
            stream = ctypes.c_void_p(torch.cuda.current_stream().cuda_stream)
            p_u, p_v = ctypes.c_void_p(U_field.data_ptr()), ctypes.c_void_p(v_buf.data_ptr())
            c_d = ctypes.c_int(d)
            args_k = (ctypes.c_void_p * 8)(*[ctypes.cast(ctypes.byref(x), ctypes.c_void_p) for x in (p_u, p_v, p_tbl, p_dx, c_d, c_L, c_hL, c_N)])
            assert nvcuda.cuLaunchKernel(fn_st, grid_x, 1, 1, 256, 1, 1, 0, stream, args_k, None) == 0

        def heatbath_fused(U, beta):
            for d in range(12):
                launch_staple(U, d)
                k = v_buf.square().sum(dim=-1).sqrt()
                v_hat = v_buf / k.clamp_min(1e-12).unsqueeze(-1)
                a0 = sample_a0_exact(beta * k)
                vec = torch.randn((N, 3), device=device)
                vec = vec / vec.square().sum(dim=-1, keepdim=True).sqrt().clamp_min(1e-12)
                r = torch.cat([a0.unsqueeze(-1), vec * (1.0 - a0 * a0).clamp_min(0.0).sqrt().unsqueeze(-1)], dim=-1)
                U[d] = qnorm(qmul(r, v_hat))

        def overrelax_fused(U):
            stream = ctypes.c_void_p(torch.cuda.current_stream().cuda_stream)
            p_u = ctypes.c_void_p(U.data_ptr())
            for d in range(12):
                c_d = ctypes.c_int(d)
                args_k = (ctypes.c_void_p * 7)(*[ctypes.cast(ctypes.byref(x), ctypes.c_void_p) for x in (p_u, p_tbl, p_dx, c_d, c_L, c_hL, c_N)])
                assert nvcuda.cuLaunchKernel(fn_or, grid_x, 1, 1, 256, 1, 1, 0, stream, args_k, None) == 0

        def flow_force(W):
            Z = torch.empty((12, N, 3), device=device, dtype=torch.float32)
            plaq_acc = 0.0
            for d in range(12):
                launch_staple(W, d)
                W_tri = qmul(W[d], qconj(v_buf))
                plaq_acc += W_tri[:, 0].double().mean().item() / 8.0
                Z[d] = -1.5 * W_tri[:, 1:]
            return Z, 32.0 * (1.0 - plaq_acc / 12.0)

        def rk3_flow(U_in, dt, steps):
            W = U_in.clone().contiguous()
            for _ in range(steps):
                Z0, _ = flow_force(W)
                W = qexp_mul((0.25 * dt) * Z0, W)
                Z1, _ = flow_force(W)
                W = qexp_mul(((8.0 / 9.0) * dt) * Z1 - ((17.0 / 36.0) * dt) * Z0, W)
                Z2, _ = flow_force(W)
                W = qexp_mul(((3.0 / 4.0) * dt) * Z2 - ((8.0 / 9.0) * dt) * Z1 + ((17.0 / 36.0) * dt) * Z0, W)
            _, E_last = flow_force(W)
            return W, E_last

        n_steps = int(round(args.flow_tmax / args.flow_dt))
        torch.manual_seed(args.seed)
        U = qnorm(torch.randn((12, N, 4), device=device, dtype=torch.float32)).contiguous()
        t0_wall = time.perf_counter()
        for _ in range(args.therm):
            heatbath_fused(U, args.beta)
            for _ in range(4):
                overrelax_fused(U)

        Q_vals, Q_log_vals, E_vals, q_slices = [], [], [], []
        for _ in range(args.topo_cfgs):
            for _ in range(2):
                heatbath_fused(U, args.beta)
                for _ in range(4):
                    overrelax_fused(U)
            W, E_end = rk3_flow(U, args.flow_dt, n_steps)
            qs, _ = measure_q_d4_field(W, g, plane_tris, use_log=False)
            ql, _ = measure_q_d4_field(W, g, plane_tris, use_log=True)
            Q_vals.append(float(qs.sum().item()))
            Q_log_vals.append(float(ql.sum().item()))
            E_vals.append(float(E_end))
            q_slices.append(qs.view(L, g["slice_n"]).sum(dim=1).cpu())
        torch.cuda.synchronize()
        elapsed = time.perf_counter() - t0_wall
        V_phys = float(L ** 4)  # D4 even sublattice has V_site = 2, N = L^4/2 => total volume = L^4
        qt = torch.tensor(Q_vals, dtype=torch.float64)
        qlt = torch.tensor(Q_log_vals, dtype=torch.float64)
        qs_t = torch.stack(q_slices, dim=0)  # (C, L)
        chi_top = float((qt * qt).mean().item() / V_phys)
        chi_top_log = float((qlt * qlt).mean().item() / V_phys)
        C_0mp = [float((qs_t * torch.roll(qs_t, shifts=-dt, dims=1)).mean().item()) for dt in range(5)]
        m_0mp_01 = solve_cosh(C_0mp[0], C_0mp[1], 0, L) if (C_0mp[0] > C_0mp[1] > 0) else float("nan")
        topo_mc = dict(
            beta=args.beta, L=L, cfgs=args.topo_cfgs, flow_tmax=args.flow_tmax, flow_dt=args.flow_dt,
            elapsed_s=round(elapsed, 2), Q_mean=round(float(qt.mean().item()), 5),
            Q_std=round(float(qt.std(unbiased=False).item()), 5),
            Q_log_std=round(float(qlt.std(unbiased=False).item()), 5),
            Q_samples=[round(x, 4) for x in Q_vals[:12]],
            Q_log_samples=[round(x, 4) for x in Q_log_vals[:12]],
            chi_top=chi_top, chi_top_log=chi_top_log,
            E_flow_end_mean=round(sum(E_vals) / len(E_vals), 6),
            C_0mp_dt0_4=[round(x, 8) for x in C_0mp],
            m_0mp_eff_01=round(m_0mp_01, 5) if not math.isnan(m_0mp_01) else None,
        )
        print(
            f"\n=== GPU D4 Wilson-Flowed Q_D4 & 0-+ (beta={args.beta:.2f}, L={L}, cfgs={args.topo_cfgs}, "
            f"t={args.flow_tmax:.2f}, {elapsed:.2f}s) ==="
        )
        print(f"  <Q>={topo_mc['Q_mean']:+.4f} | std(Q)={topo_mc['Q_std']:.4f} (log={topo_mc['Q_log_std']:.4f}) | chi_top={chi_top:.3e} (log={chi_top_log:.3e})")
        print(f"  C_0-+(0..4)={[round(x, 6) for x in C_0mp]} | m_eff(0->1)={topo_mc['m_0mp_eff_01']}")
        print(f"  Peak VRAM: {torch.cuda.max_memory_allocated() / 1e6:.2f} MB")

    report = dict(
        probe_id="d4_16plane_isoclinic_q_d4_and_0mp",
        author="Qamar Munawer",
        date="2026-12-23",
        epistemic_tier="Tier 1A (BPST deterministic validation) + Lattice MC (Q_D4 heatbath flow; Tier 2 continuum mass gap strictly OPEN)",
        L=L,
        gauge_diff=gauge_diff,
        bpst_validation=bpst_rows,
        topo_mc=topo_mc,
    )
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    rep_dir = Path(__file__).resolve().parent / "reports"
    rep_dir.mkdir(parents=True, exist_ok=True)
    rep_path = rep_dir / f"d4_isoclinic_topo_L{L}_b{args.beta:.2f}.json"
    rep_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"Saved report: {rep_path} | sha256={report['sha256'][:16]}...")


# ==============================================================================
# MULTI-STREAM Q_D4 (Z_Q, tau_int, t0/2t0) + 3D SPATIAL-APE NEGATIVE-TAIL 0-+
# ==============================================================================
import hashlib as _hashlib
import numpy as _np

# Exact calibrated c=0.15 anchors verified from d4_fixed_L16_b{1.38,1.42,1.46}_c1000.json (dt=1->2)
D4_CALIBRATED_ANCHORS = {
    "1.38": {"t0_15": 0.694027, "s8t0_15": 2.356314, "m0pp_12": 1.355411},
    "1.42": {"t0_15": 1.364685, "s8t0_15": 3.304161, "m0pp_12": 1.046462},
    "1.46": {"t0_15": 2.657962, "s8t0_15": 4.611257, "m0pp_12": 0.864445},
    "1.50": {"t0_15": 4.703623, "s8t0_15": 6.134247, "m0pp_12": 0.590191},
}


def build_spatial_fcc_staples(link_dirs, time_axis=0):
    """Derives the 6 purely spatial D4 links (dt=0) and their 4 purely spatial FCC staples."""
    dir_map = {}
    spatial_ids = []
    for idx, v in enumerate(link_dirs):
        vt = tuple(int(c) for c in v)
        dir_map[vt] = (idx, +1)
        dir_map[tuple(-c for c in vt)] = (idx, -1)
        if vt[time_axis] == 0:
            spatial_ids.append(idx)
    if len(spatial_ids) != 6:
        raise ValueError(f"Expected 6 spatial links, found {len(spatial_ids)}")
    staples = {}
    for d in spatial_ids:
        vd = tuple(int(c) for c in link_dirs[d])
        st = []
        for d1 in spatial_ids:
            for s1 in (+1, -1):
                u = tuple(s1 * int(c) for c in link_dirs[d1])
                w = tuple(vd[k] - u[k] for k in range(4))
                if w in dir_map and w[time_axis] == 0:
                    d2, s2 = dir_map[w]
                    st.append((d1, s1, d2, s2))
        if len(st) != 4:
            raise ValueError(f"Expected 4 spatial FCC staples for d={d}, found {len(st)}")
        staples[d] = st
    return spatial_ids, staples


def ape_smear_spatial_3d_step(U, nb_fwd, nb_bwd, sp_ids, sp_staples, alpha_ape=0.50):
    """One strictly time-local (dt=0) 3D spatial-only FCC APE step on d=6..11."""
    U_nxt = U.clone()
    for d in sp_ids:
        staple_sum = torch.zeros_like(U[d])
        for d1, s1, d2, s2 in sp_staples[d]:
            if s1 == 1:
                L1 = U[d1]
                x1 = nb_fwd[d1]
            else:
                x1 = nb_bwd[d1]
                L1 = qconj(U[d1, x1])
            if s2 == 1:
                L2 = U[d2, x1]
            else:
                L2 = qconj(U[d2, nb_bwd[d2][x1]])
            staple_sum = staple_sum + qmul(L1, L2)
        U_nxt[d] = qnorm((1.0 - alpha_ape) * U[d] + (alpha_ape / 4.0) * staple_sum)
    return U_nxt


def tau_int_madras_sokal_multistream(streams, c_win=5.0):
    """Wolff / Madras-Sokal automatic-windowed tau_int pooled across S independent chains."""
    arr = _np.asarray(streams, dtype=_np.float64)
    S, M = arr.shape
    N_tot = S * M
    d = arr - float(arr.mean())
    gamma0 = float(_np.mean(d * d))
    if gamma0 <= 1e-30 or M < 4:
        return {"tau_int": 0.5, "tau_int_err": 0.0, "window_W": 0, "lag1_r": 0.0, "n_eff": float(N_tot)}
    max_lag = M // 2
    gammas = [gamma0]
    for lag in range(1, max_lag + 1):
        gammas.append(float(_np.mean(d[:, :-lag] * d[:, lag:])))
    tau = 0.5
    W_sel = max_lag
    for W in range(1, max_lag + 1):
        tau += gammas[W] / gamma0
        if tau < 0.5:
            tau = 0.5
        if W >= c_win * tau:
            W_sel = W
            break
    tau_err = tau * math.sqrt(2.0 * (2 * W_sel + 1) / max(1, N_tot))
    return {
        "tau_int": float(tau), "tau_int_err": float(tau_err),
        "window_W": int(W_sel), "lag1_r": float(gammas[1] / gamma0),
        "n_eff": float(N_tot / (2.0 * tau)),
    }


def fit_zq_optimal(Q_flat, z_min=0.75, z_max=1.05, grid_n=3001):
    """Minimizes mean (Q/Z - round(Q/Z))^2 to find finite-spacing renormalization Z_Q."""
    q = _np.asarray(Q_flat, dtype=_np.float64).ravel()
    zs = _np.linspace(z_min, z_max, grid_n)
    frac = (q[None, :] / zs[:, None]) - _np.round(q[None, :] / zs[:, None])
    z_best = float(zs[int(_np.argmin(_np.mean(frac * frac, axis=1)))])
    q_ren = q / z_best
    return {
        "Z_Q": z_best,
        "mean_abs_frac_raw": float(_np.mean(_np.abs(q - _np.round(q)))),
        "mean_abs_frac_ren": float(_np.mean(_np.abs(q_ren - _np.round(q_ren)))),
    }


def make_stream_respecting_blocks(streams, blocks_per_stream):
    """Partitions [S, M, ...] into [B, block_len, ...] without crossing stream boundaries."""
    S, M = streams.shape[0], streams.shape[1]
    bps = max(1, min(blocks_per_stream, M))
    b_len = M // bps
    return streams[:, : bps * b_len].reshape(S * bps, b_len, *streams.shape[2:])


def jackknife_mean_err(jk_vals):
    v = _np.asarray(jk_vals, dtype=_np.float64)
    v = v[_np.isfinite(v)]
    B = len(v)
    if B < 2:
        return (float(v[0]) if B == 1 else float("nan")), float("nan")
    m = float(_np.mean(v))
    return m, math.sqrt((B - 1.0) / B * float(_np.sum((v - m) ** 2)))


def _solve_cosh_meff_neg(y0, y1, dt, T):
    """Inverts cosh(m*(dt+1-T/2)) / cosh(m*(dt-T/2)) = y1 / y0 via bisection."""
    if not (y0 > 0.0 and y1 > 0.0 and y1 < y0):
        return float("nan")
    target = y1 / y0
    def f(m):
        return math.cosh(m * (dt + 1 - 0.5 * T)) / math.cosh(m * (dt - 0.5 * T)) - target
    lo, hi = 1e-6, 12.0
    if f(lo) * f(hi) > 0.0:
        return -math.log(target)
    for _ in range(60):
        mid = 0.5 * (lo + hi)
        if f(lo) * f(mid) <= 0.0:
            hi = mid
        else:
            lo = mid
    return 0.5 * (lo + hi)


def analyze_topological_streams(Q_streams, L, t0_15, m0pp_ref, blocks_per_stream=5):
    V_z4 = float(L ** 4)
    Q_flat = Q_streams.ravel()
    tau_info = tau_int_madras_sokal_multistream(Q_streams)
    zq_full = fit_zq_optimal(Q_flat)
    blocks = make_stream_respecting_blocks(Q_streams, blocks_per_stream)
    B = blocks.shape[0]
    jk = {k: [] for k in (
        "zq", "qmean", "chi_raw", "chi_ren", "chi_int",
        "t02_raw", "t02_ren", "t02_int", "rat_raw", "rat_ren", "rat_int",
    )}
    for b_skip in range(B):
        q_jk = _np.delete(blocks, b_skip, axis=0).ravel()
        z_j = fit_zq_optimal(q_jk, grid_n=601)["Z_Q"]
        q_ren = q_jk / z_j
        q_int = _np.round(q_ren)
        c_raw = float(_np.mean(q_jk * q_jk)) / V_z4
        c_ren = float(_np.mean(q_ren * q_ren)) / V_z4
        c_int = float(_np.mean(q_int * q_int)) / V_z4
        jk["zq"].append(z_j)
        jk["qmean"].append(float(_np.mean(q_jk)))
        for tag, c_val in (("raw", c_raw), ("ren", c_ren), ("int", c_int)):
            jk[f"chi_{tag}"].append(c_val)
            jk[f"t02_{tag}"].append((t0_15 ** 2) * c_val)
            jk[f"rat_{tag}"].append((c_val ** 0.25) / m0pp_ref)

    def pack(key):
        m, e = jackknife_mean_err(_np.asarray(jk[key]))
        return {"val": m, "err": e}

    q_int_all = _np.round(Q_flat / zq_full["Z_Q"]).astype(int)
    vals_h, cnts_h = _np.unique(q_int_all, return_counts=True)
    return {
        "n_streams": int(Q_streams.shape[0]), "cfgs_per_stream": int(Q_streams.shape[1]),
        "total_cfgs": int(Q_streams.size), "n_blocks": int(B), "block_len": int(blocks.shape[1]),
        "Q_mean": pack("qmean"), "Q_rms": float(_np.sqrt(_np.mean(Q_flat * Q_flat))),
        "tau_int": tau_info,
        "Z_Q": {**zq_full, "err": jackknife_mean_err(_np.asarray(jk["zq"]))[1]},
        "chi_top_raw": pack("chi_raw"), "chi_top_ren": pack("chi_ren"), "chi_top_int": pack("chi_int"),
        "t02_chi_raw": pack("t02_raw"), "t02_chi_ren": pack("t02_ren"), "t02_chi_int": pack("t02_int"),
        "chi14_over_m0pp_raw": pack("rat_raw"), "chi14_over_m0pp_ren": pack("rat_ren"), "chi14_over_m0pp_int": pack("rat_int"),
        "integer_sector_hist": {str(int(k)): int(v) for k, v in zip(vals_h, cnts_h)},
    }


def analyze_pseudoscalar_neg_tail(q_slices_streams, ape_levels, blocks_per_stream=5, max_dt=6, gevp_lock_dt=2):
    """Extracts reflection-odd negative-tail C_0-+(dt) and m_eff(dt->dt+1) across APE_sp."""
    S, M, K_ape, T = q_slices_streams.shape
    C_all = _np.zeros((S, M, K_ape, K_ape, max_dt + 1), dtype=_np.float64)
    for dt in range(max_dt + 1):
        rolled = _np.roll(q_slices_streams, shift=-dt, axis=-1)
        c_fwd = _np.einsum("smit,smjt->smij", q_slices_streams, rolled) / float(T)
        C_all[..., dt] = 0.5 * (c_fwd + _np.swapaxes(c_fwd, -1, -2))
    blocks = make_stream_respecting_blocks(C_all, blocks_per_stream)
    B = blocks.shape[0]
    block_means = blocks.mean(axis=1)
    full_sum = block_means.sum(axis=0)
    per_level = {}
    for k_i, lv in enumerate(ape_levels):
        rows = []
        for dt in range(max_dt + 1):
            jk_c = _np.array([(full_sum[k_i, k_i, dt] - block_means[b, k_i, k_i, dt]) / (B - 1) for b in range(B)])
            c_val, c_err = jackknife_mean_err(jk_c)
            m_val, m_err = float("nan"), float("nan")
            if dt < max_dt:
                jk_m = [
                    _solve_cosh_meff_neg(
                        -(full_sum[k_i, k_i, dt] - block_means[b, k_i, k_i, dt]) / (B - 1),
                        -(full_sum[k_i, k_i, dt + 1] - block_means[b, k_i, k_i, dt + 1]) / (B - 1),
                        dt, T,
                    )
                    for b in range(B)
                ]
                m_val, m_err = jackknife_mean_err(_np.asarray(jk_m))
            rows.append({
                "dt": dt, "C": c_val, "C_err": c_err,
                "neg_SNR": (-c_val / c_err) if (dt > 0 and _np.isfinite(c_err) and c_err > 1e-12) else 0.0,
                "m_eff_neg": m_val, "m_eff_neg_err": m_err,
            })
        per_level[f"APE_{lv}"] = rows

    jk_proj = _np.full((B, max_dt + 1), _np.nan, dtype=_np.float64)
    jk_meff_proj = _np.full((B, max_dt), _np.nan, dtype=_np.float64)
    for b in range(B):
        C_j = (full_sum - block_means[b]) / (B - 1)
        C0 = 0.5 * (C_j[:, :, 0] + C_j[:, :, 0].T)
        evals0, evecs0 = _np.linalg.eigh(C0)
        if _np.min(evals0) <= 1e-12:
            continue
        isq = (evecs0 / _np.sqrt(evals0)) @ evecs0.T
        M_tmp = isq @ (-C_j[:, :, gevp_lock_dt]) @ isq
        M_lock = 0.5 * (M_tmp + M_tmp.T)
        _, uvecs = _np.linalg.eigh(M_lock)
        v0 = isq @ uvecs[:, -1]
        norm0 = float(v0 @ C0 @ v0)
        if norm0 > 0.0:
            v0 = v0 / math.sqrt(norm0)
        for dt in range(max_dt + 1):
            jk_proj[b, dt] = float(-(v0 @ C_j[:, :, dt] @ v0))
        for dt in range(max_dt):
            jk_meff_proj[b, dt] = _solve_cosh_meff_neg(jk_proj[b, dt], jk_proj[b, dt + 1], dt, T)

    proj_rows = []
    for dt in range(max_dt + 1):
        yv, ye = jackknife_mean_err(jk_proj[:, dt])
        mv, me = jackknife_mean_err(jk_meff_proj[:, dt]) if dt < max_dt else (float("nan"), float("nan"))
        proj_rows.append({
            "dt": dt, "neg_C_proj": yv, "neg_C_proj_err": ye,
            "neg_SNR": (yv / ye) if (dt > 0 and _np.isfinite(ye) and ye > 1e-12) else 0.0,
            "m_eff_neg": mv, "m_eff_neg_err": me,
        })
    return {
        "ape_levels": [int(x) for x in ape_levels], "gevp_lock_dt": int(gevp_lock_dt),
        "per_level": per_level, "fixed_eigvec_neg_proj": proj_rows,
    }


def run_multistream_cli(args):
    """CLI runner for multi-stream Q_D4 (t0, 2t0) + 3D spatial-only FCC APE negative-tail 0-+."""
    device = torch.device("cuda")
    L = args.L
    beta = args.beta
    b_key = f"{beta:.2f}"
    if b_key not in D4_CALIBRATED_ANCHORS:
        raise KeyError(
            f"No calibrated t0(0.15) anchor for beta={b_key}. "
            f"Known anchors: {sorted(D4_CALIBRATED_ANCHORS.keys())}. "
            "Refusing silent fallback to beta=1.42."
        )
    anchor = D4_CALIBRATED_ANCHORS[b_key]
    t0_target = float(anchor["t0_15"])
    step_t0 = max(1, int(round(t0_target / args.flow_dt)))
    step_2t0 = max(step_t0 + 1, int(round((2.0 * t0_target) / args.flow_dt)))

    nvcuda, fn_st, fn_or = load_nvrtc_kernels(device)
    g = build_d4_geometry(L, device)
    plane_tris, _ = build_d4_hexagon_clover(L, device)
    sp_ids, sp_staples = build_spatial_fcc_staples(g["dirs"], time_axis=0)
    N = g["N"]
    grid_x = (N + 255) // 256
    v_buf = torch.empty((N, 4), device=device, dtype=torch.float32)
    p_tbl = ctypes.c_void_p(g["tbl_dev"].data_ptr())
    p_dx = ctypes.c_void_p(g["dx_dev"].data_ptr())
    c_L, c_hL, c_N = ctypes.c_int(L), ctypes.c_int(g["half_L"]), ctypes.c_int(N)

    def launch_staple(U_field, d):
        stream = ctypes.c_void_p(torch.cuda.current_stream().cuda_stream)
        p_u, p_v = ctypes.c_void_p(U_field.data_ptr()), ctypes.c_void_p(v_buf.data_ptr())
        c_d = ctypes.c_int(d)
        ak = (ctypes.c_void_p * 8)(*[ctypes.cast(ctypes.byref(x), ctypes.c_void_p) for x in (p_u, p_v, p_tbl, p_dx, c_d, c_L, c_hL, c_N)])
        assert nvcuda.cuLaunchKernel(fn_st, grid_x, 1, 1, 256, 1, 1, 0, stream, ak, None) == 0

    def heatbath_fused(U, b):
        for d in range(12):
            launch_staple(U, d)
            k = v_buf.square().sum(dim=-1).sqrt()
            vh = v_buf / k.clamp_min(1e-12).unsqueeze(-1)
            a0 = sample_a0_exact(b * k)
            vec = torch.randn((N, 3), device=device)
            vec = vec / vec.square().sum(dim=-1, keepdim=True).sqrt().clamp_min(1e-12)
            r = torch.cat([a0.unsqueeze(-1), vec * (1.0 - a0 * a0).clamp_min(0.0).sqrt().unsqueeze(-1)], dim=-1)
            U[d] = qnorm(qmul(r, vh))

    def overrelax_fused(U):
        stream = ctypes.c_void_p(torch.cuda.current_stream().cuda_stream)
        p_u = ctypes.c_void_p(U.data_ptr())
        for d in range(12):
            c_d = ctypes.c_int(d)
            ak = (ctypes.c_void_p * 7)(*[ctypes.cast(ctypes.byref(x), ctypes.c_void_p) for x in (p_u, p_tbl, p_dx, c_d, c_L, c_hL, c_N)])
            assert nvcuda.cuLaunchKernel(fn_or, grid_x, 1, 1, 256, 1, 1, 0, stream, ak, None) == 0

    def flow_force(W):
        Z = torch.empty((12, N, 3), device=device, dtype=torch.float32)
        for d in range(12):
            launch_staple(W, d)
            W_tri = qmul(W[d], qconj(v_buf))
            Z[d] = -1.5 * W_tri[:, 1:]
        return Z

    def rk3_step(W, dt):
        Z0 = flow_force(W)
        W = qexp_mul((0.25 * dt) * Z0, W)
        Z1 = flow_force(W)
        W = qexp_mul(((8.0 / 9.0) * dt) * Z1 - ((17.0 / 36.0) * dt) * Z0, W)
        Z2 = flow_force(W)
        W = qexp_mul(((3.0 / 4.0) * dt) * Z2 - ((8.0 / 9.0) * dt) * Z1 + ((17.0 / 36.0) * dt) * Z0, W)
        return W

    ape_sorted = sorted(int(x) for x in args.ape_sp.split(",") if x.strip())
    S, M = args.streams, args.cfgs_per_stream
    Q_t0_log = _np.zeros((S, M), dtype=_np.float64)
    Q_t0_sin = _np.zeros((S, M), dtype=_np.float64)
    Q_2t0_log = _np.zeros((S, M), dtype=_np.float64)
    Q_2t0_sin = _np.zeros((S, M), dtype=_np.float64)
    q_slices_ape = _np.zeros((S, M, len(ape_sorted), L), dtype=_np.float64)

    t_start = time.perf_counter()
    print(
        f"=== MULTI-STREAM D4 Q_D4 + 0-+ | beta={b_key} L={L} ({N:,} sites) | "
        f"{S}x{M}={S*M} cfgs | sep={args.sep} | step_t0={step_t0} ({step_t0*args.flow_dt:.2f}) | "
        f"step_2t0={step_2t0} ({step_2t0*args.flow_dt:.2f}) | APE_sp={ape_sorted} ===",
        flush=True,
    )
    for s in range(S):
        torch.manual_seed(args.seed + 1009 * s)
        U = qnorm(torch.randn((12, N, 4), device=device, dtype=torch.float32)).contiguous()
        for _ in range(args.therm):
            heatbath_fused(U, beta)
            for _ in range(4):
                overrelax_fused(U)
        for m in range(M):
            for _ in range(args.sep):
                heatbath_fused(U, beta)
                for _ in range(4):
                    overrelax_fused(U)
            # Branch A: Matched Wilson flow to t0 and 2*t0 in one pass
            W = U.clone().contiguous()
            for step in range(1, step_2t0 + 1):
                W = rk3_step(W, args.flow_dt)
                if step == step_t0:
                    ql, _ = measure_q_d4_field(W, g, plane_tris, use_log=True)
                    qs, _ = measure_q_d4_field(W, g, plane_tris, use_log=False)
                    Q_t0_log[s, m] = float(ql.sum().item())
                    Q_t0_sin[s, m] = float(qs.sum().item())
                elif step == step_2t0:
                    ql, _ = measure_q_d4_field(W, g, plane_tris, use_log=True)
                    qs, _ = measure_q_d4_field(W, g, plane_tris, use_log=False)
                    Q_2t0_log[s, m] = float(ql.sum().item())
                    Q_2t0_sin[s, m] = float(qs.sum().item())
            # Branch B: Strictly time-local 3D spatial-only FCC APE (use_log=False avoids pi branch cut)
            U_sp = U.clone()
            cur_ape = 0
            for k_i, target_ape in enumerate(ape_sorted):
                for _ in range(target_ape - cur_ape):
                    U_sp = ape_smear_spatial_3d_step(U_sp, g["nb_fwd"], g["nb_bwd"], sp_ids, sp_staples, alpha_ape=args.ape_alpha)
                cur_ape = target_ape
                qs_sp, _ = measure_q_d4_field(U_sp, g, plane_tris, use_log=False)
                q_slices_ape[s, m, k_i] = qs_sp.view(L, g["slice_n"]).sum(dim=1).cpu().numpy()
        print(
            f"  [Stream {s+1}/{S}] beta={b_key} | Q(2t0) mean={Q_2t0_log[s].mean():+.2f}, "
            f"rms={_np.sqrt(_np.mean(Q_2t0_log[s]**2)):.2f} | elapsed={time.perf_counter()-t_start:.1f}s",
            flush=True,
        )
    torch.cuda.synchronize()
    elapsed = time.perf_counter() - t_start

    res_t0 = analyze_topological_streams(Q_t0_log, L, t0_target, anchor["m0pp_12"], args.blocks_per_stream)
    res_2t0 = analyze_topological_streams(Q_2t0_log, L, t0_target, anchor["m0pp_12"], args.blocks_per_stream)
    res_0mp = analyze_pseudoscalar_neg_tail(q_slices_ape, ape_sorted, blocks_per_stream=args.blocks_per_stream, max_dt=6, gevp_lock_dt=args.gevp_lock_dt)

    report = {
        "probe_id": f"d4_multistream_topo_0mp_L{L}_b{b_key}_s{S}x{M}",
        "author": "Qamar Munawer",
        "date": "2026-12-23",
        "epistemic_tier": "Lattice MC (multi-stream D4 SU(2) Q_D4 + 3D spatial-APE 0-+; Tier 2 continuum mass gap strictly OPEN)",
        "meta": {
            "beta_tri": beta, "L": L, "N_sites": N, "V_Z4": L ** 4,
            "n_streams": S, "cfgs_per_stream": M, "total_cfgs": S * M,
            "therm": args.therm, "sep": args.sep, "or_per_hb": 4, "flow_dt": args.flow_dt,
            "t_t0": round(step_t0 * args.flow_dt, 4), "t_2t0": round(step_2t0 * args.flow_dt, 4),
            "anchor_c015": anchor, "ape_sp_levels": ape_sorted, "ape_alpha": args.ape_alpha,
            "elapsed_sec": round(elapsed, 2), "peak_vram_mb": round(torch.cuda.max_memory_allocated() / 1e6, 2),
        },
        "Q_at_t0_log": res_t0,
        "Q_at_2t0_log": res_2t0,
        "Q_raw_series": {
            "t0_log": Q_t0_log.tolist(), "t0_sin": Q_t0_sin.tolist(),
            "2t0_log": Q_2t0_log.tolist(), "2t0_sin": Q_2t0_sin.tolist(),
        },
        "pseudoscalar_0mp_neg_tail": res_0mp,
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = _hashlib.sha256(raw).hexdigest()
    rep_dir = Path(__file__).resolve().parent / "reports"
    rep_dir.mkdir(parents=True, exist_ok=True)
    out_path = rep_dir / f"d4_multistream_topo_0mp_L{L}_b{b_key}_s{S}x{M}.json"
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"\n=== SUMMARY (beta={b_key}, {S}x{M}={S*M} cfgs, {elapsed:.1f}s, VRAM={report['meta']['peak_vram_mb']:.1f} MB) ===")
    for lbl, r in ((f"t=t0 ({step_t0*args.flow_dt:.2f})", res_t0), (f"t=2t0 ({step_2t0*args.flow_dt:.2f})", res_2t0)):
        print(
            f"  {lbl:<14} | <Q>={r['Q_mean']['val']:+.2f}+/-{r['Q_mean']['err']:.2f} | "
            f"tau_int={r['tau_int']['tau_int']:.2f}+/-{r['tau_int']['tau_int_err']:.2f} (W={r['tau_int']['window_W']}) | "
            f"Z_Q={r['Z_Q']['Z_Q']:.4f}+/-{r['Z_Q']['err']:.4f} (frac {r['Z_Q']['mean_abs_frac_raw']:.3f}->{r['Z_Q']['mean_abs_frac_ren']:.3f})"
        )
        print(
            f"    t0^2*chi_top : raw={r['t02_chi_raw']['val']:.3e}+/-{r['t02_chi_raw']['err']:.1e} | "
            f"ren={r['t02_chi_ren']['val']:.3e}+/-{r['t02_chi_ren']['err']:.1e} | "
            f"int={r['t02_chi_int']['val']:.3e}+/-{r['t02_chi_int']['err']:.1e}"
        )
        print(
            f"    chi^(1/4)/m  : raw={r['chi14_over_m0pp_raw']['val']:.4f}+/-{r['chi14_over_m0pp_raw']['err']:.4f} | "
            f"ren={r['chi14_over_m0pp_ren']['val']:.4f}+/-{r['chi14_over_m0pp_ren']['err']:.4f} | "
            f"int={r['chi14_over_m0pp_int']['val']:.4f}+/-{r['chi14_over_m0pp_int']['err']:.4f}"
        )
    print(f"  0-+ Fixed-Eigvec Negative Tail (APE_sp={ape_sorted}, locked dt={args.gevp_lock_dt}):")
    for row in res_0mp["fixed_eigvec_neg_proj"]:
        print(
            f"    dt={row['dt']}: -C_proj={row['neg_C_proj']:+.5f} +/- {row['neg_C_proj_err']:.5f} "
            f"(SNR={row['neg_SNR']:5.1f}s) | m_0-+={row['m_eff_neg']:.4f} +/- {row['m_eff_neg_err']:.4f}"
        )
    print(f"  Saved report -> {out_path} | sha256={report['sha256'][:16]}...\n", flush=True)


if __name__ == "__main__":
    p = argparse.ArgumentParser(description="Fixed-EV NVRTC D4 SU(2) GEVP + Gradient Flow + Q_D4/0-+ Suite")
    p.add_argument("--L", type=int, default=16)
    p.add_argument("--beta", type=float, default=1.38)
    p.add_argument("--therm", type=int, default=60)
    p.add_argument("--cfgs", type=int, default=1000)
    p.add_argument("--smear", type=str, default="2,6,12")
    p.add_argument("--flow-stride", type=int, default=20)
    p.add_argument("--flow-tmax", type=float, default=4.0)
    p.add_argument("--flow-dt", type=float, default=0.04)
    p.add_argument("--seed", type=int, default=42)
    p.add_argument("--bpst-test", action="store_true", help="Run deterministic D4 BPST instanton Q_D4 validation")
    p.add_argument("--topo-flow", action="store_true", help="Run GPU Wilson-flowed Q_D4(t), chi_top & 0-+ correlator")
    p.add_argument("--topo-cfgs", type=int, default=24)
    p.add_argument("--multistream-topo", action="store_true", help="Run multi-stream Q_D4 (t0, 2t0) + 3D spatial APE 0-+ sweep")
    p.add_argument("--streams", type=int, default=4, help="Independent Markov streams S")
    p.add_argument("--cfgs-per-stream", type=int, default=50, help="Saved configs per stream M")
    p.add_argument("--sep", type=int, default=12, help="HB+OR cycles between saved configs")
    p.add_argument("--ape-sp", type=str, default="2,4,8", help="Comma-separated 3D spatial-only FCC APE levels")
    p.add_argument("--ape-alpha", type=float, default=0.50, help="3D spatial APE smearing weight")
    p.add_argument("--blocks-per-stream", type=int, default=5, help="Jackknife blocks per stream")
    p.add_argument("--gevp-lock-dt", type=int, default=2, help="Time slice to lock 3x3 negative-tail 0-+ eigenvector")
    args = p.parse_args()
    if args.multistream_topo:
        run_multistream_cli(args)
    elif args.bpst_test or args.topo_flow:
        run_topo_and_bpst(args)
    else:
        run_gevp_and_flow(args)
