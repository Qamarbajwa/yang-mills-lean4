#!/usr/bin/env python3
"""
Probe 694: Photonic Architecture Solver Applied to 4D D4 Yang-Mills F167 Resolvents.

Author: Qamar Munawer (ai is being used as a tool.)
Epistemic Tier: Tier 1A (0-RNG deterministic finite-lattice verification; enforces max_vram_gb = 3.5).
  Does NOT modify or weaken WitnessBoundSUN3Tier2HorizonLock true false false.
  Wall 1 ([1/12, beta_max]), FLAG2, FLAG3, Hypothesis 4.1, and all 4 Clay Millennium Problems
  remain strictly OPEN under Tier 2.

Tests (ALL solved on BOTH real NVIDIA RTX A2000 cuSOLVER FP64 AND Photonic Architecture Solver
       = low-bit signed dual-rail WDM truncated-Neumann preconditioner + exact FP64 residual refinement):
  1. 4D D4 Even Torus (L=8, N=2,048 sites, exact 24 roots): F167 Neumann resolvent
     (I - 12*beta*(W/24)) x = delta_0 across beta in [0.02, 0.0825], crossing F164's 1/16 wall
     into F167's new [1/16, 1/12) band! Verifies exact susceptibility 1/(1 - 12*beta).
  2. 4D D4 Screened Mass-Gap Propagator ((24 + m^2) I - W) G = delta_0 (L=8, N=2,048, m=1.0):
     Verifies exact time-slice correlator C(t) matches analytic 1D periodic cosh law
     cosh(m_slice) = 1 + m^2 / 12 (m_slice = acosh(13/12) = 0.405465...).
  3. Actual 4D D4 Undirected Link-Adjacency Matrix L_adj (L=4, N_links=1,536, exact degree 16):
     Verifies F164/F167 exact 16-neighbor triangle-sharing matrix & solves the actual link
     Dobrushin resolvent (I - (12*beta/16)*L_adj) u = delta_e0 at beta=1/16 and beta=0.075.
"""
from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np
import torch

ROOT = Path(r"d:\Comfy UI\yang mills and the mass gap")
OUT = ROOT / "reports" / "probe_694_photonic_architecture_solver_d4_f167_resolvent.json"


def d4_roots_24() -> list[tuple[int, int, int, int]]:
    roots = []
    for i in range(4):
        for j in range(i + 1, 4):
            for si in (-1, 1):
                for sj in (-1, 1):
                    v = [0, 0, 0, 0]
                    v[i] = si
                    v[j] = sj
                    roots.append((v[0], v[1], v[2], v[3]))
    assert len(roots) == 24
    return roots


def d4_positive_12_roots() -> list[tuple[int, int, int, int]]:
    pos = []
    for r in d4_roots_24():
        for c in r:
            if c != 0:
                if c > 0:
                    pos.append(r)
                break
    assert len(pos) == 12
    return pos


def build_d4_site_adjacency(L: int, dev: torch.device) -> tuple[torch.Tensor, list[tuple[int, int, int, int]]]:
    assert L % 2 == 0 and L >= 4
    sites = [
        (t, x, y, z)
        for t in range(L)
        for x in range(L)
        for y in range(L)
        for z in range(L)
        if (t + x + y + z) % 2 == 0
    ]
    idx = {s: i for i, s in enumerate(sites)}
    N = len(sites)
    assert N == (L ** 4) // 2
    W = np.zeros((N, N), dtype=np.float64)
    roots = d4_roots_24()
    for i, (t, x, y, z) in enumerate(sites):
        for rt, rx, ry, rz in roots:
            nb = ((t + rt) % L, (x + rx) % L, (y + ry) % L, (z + rz) % L)
            W[i, idx[nb]] += 1.0
    assert np.allclose(W, W.T)
    assert np.allclose(W.diagonal(), 0.0)
    assert np.allclose(W.sum(axis=1), 24.0)
    return torch.tensor(W, dtype=torch.float64, device=dev), sites


def build_d4_link_adjacency(L: int, dev: torch.device) -> tuple[torch.Tensor, int]:
    """Build exact undirected D4 link-adjacency matrix (two links adjacent iff sharing an equilateral triangle)."""
    assert L % 2 == 0 and L >= 4
    sites = [
        (t, x, y, z)
        for t in range(L)
        for x in range(L)
        for y in range(L)
        for z in range(L)
        if (t + x + y + z) % 2 == 0
    ]
    site_set = set(sites)
    pos12 = d4_positive_12_roots()
    links = []
    link_idx = {}
    for s in sites:
        for r in pos12:
            t = tuple((s[k] + r[k]) % L for k in range(4))
            assert t in site_set
            e = tuple(sorted((s, t)))
            if e not in link_idx:
                link_idx[e] = len(links)
                links.append(e)
    N_links = len(links)
    assert N_links == len(sites) * 12

    # Build vertex -> incident links map and exact triangles
    roots24 = d4_roots_24()
    L_adj = np.zeros((N_links, N_links), dtype=np.float64)
    for e_i, (a, b) in enumerate(links):
        # Compute displacement r1 = b - a mod L in {-1, 0, 1}
        def mod_diff(u, v):
            return tuple(((v[k] - u[k] + L // 2) % L) - L // 2 for k in range(4))
        r1 = mod_diff(a, b)
        assert sum(c * c for c in r1) == 2
        # Third vertex c = a + u with u in roots24 and dot(u, r1) == 1
        for u in roots24:
            if sum(u[k] * r1[k] for k in range(4)) == 1:
                c = tuple((a[k] + u[k]) % L for k in range(4))
                e_ac = link_idx[tuple(sorted((a, c)))]
                e_bc = link_idx[tuple(sorted((b, c)))]
                L_adj[e_i, e_ac] = 1.0
                L_adj[e_i, e_bc] = 1.0

    assert np.allclose(L_adj, L_adj.T)
    assert np.allclose(L_adj.diagonal(), 0.0)
    assert np.all(L_adj.sum(axis=1) == 16.0), f"Expected exact degree 16, got {set(L_adj.sum(axis=1).tolist())}"
    return torch.tensor(L_adj, dtype=torch.float64, device=dev), N_links


def quantize_dual_rail(M: torch.Tensor, bits: int) -> tuple[torch.Tensor, float]:
    max_abs = float(M.abs().max().item())
    if max_abs == 0.0:
        return torch.zeros_like(M), 0.0
    levels = float(2 ** bits)
    Mp = torch.clamp(M / max_abs, min=0.0)
    Mn = torch.clamp(-M / max_abs, min=0.0)
    return max_abs * (torch.round(Mp * levels) / levels - torch.round(Mn * levels) / levels), max_abs


def photonic_arch_solve(
    A: torch.Tensor,
    b: torch.Tensor,
    x_ref: torch.Tensor,
    K_mat: torch.Tensor,
    d_inv: float,
    neumann_order: int = 3,
    bits_candidates: tuple[int, ...] = (6, 8, 10),
    tol: float = 1e-12,
    max_iters: int = 300,
) -> dict:
    """
    Canonical Photonic Architecture Solver:
      - Builds truncated Neumann optical core M_ideal = d_inv * sum_{j=0}^{order-1} K^j.
      - Transcribes onto passive signed dual-rail weights quantized to B bits.
      - Enforces strict contraction guard eta < 1 (automatically falls back to higher B if needed!).
      - Runs exact FP64 residual refinement x_{k+1} = x_k + M_hat @ (b - A x_k).
    """
    N = A.shape[0]
    dev = A.device
    I_N = torch.eye(N, dtype=torch.float64, device=dev)
    M_ideal = I_N.clone()
    Kp = I_N.clone()
    for _ in range(1, neumann_order):
        Kp = Kp @ K_mat
        M_ideal = M_ideal + Kp
    M_ideal = d_inv * M_ideal

    chosen = None
    fallback_trace = []
    for bits in bits_candidates:
        M_hat, max_abs = quantize_dual_rail(M_ideal, bits=bits)
        E_mat = I_N - A @ M_hat
        n1 = float(torch.linalg.matrix_norm(E_mat, ord=1).item())
        ninf = float(torch.linalg.matrix_norm(E_mat, ord=float("inf")).item())
        # Exact Holder upper bound on ||E||_2 (fast & conservative)
        eta_ub = math.sqrt(n1 * ninf)
        fallback_trace.append({"bits": bits, "eta_holder_ub": round(eta_ub, 6)})
        if eta_ub < 1.0:
            chosen = (bits, M_hat, max_abs, eta_ub)
            break

    if chosen is None:
        return {
            "converged": False,
            "fallback_required": True,
            "fallback_trace": fallback_trace,
        }

    bits, M_hat, max_abs, eta_ub = chosen
    x = torch.zeros_like(b)
    iters = 0
    for k in range(1, max_iters + 1):
        r = b - A @ x
        x = x + M_hat @ r
        iters = k
        if float(torch.linalg.norm(b - A @ x).item()) < tol:
            break
    res = float(torch.linalg.norm(b - A @ x).item())
    err_vs_gpu = float(torch.linalg.norm(x - x_ref).item())
    return {
        "converged": bool(res < tol),
        "fallback_required": False,
        "bits_used": bits,
        "neumann_order": neumann_order,
        "dual_rail_max_abs": round(max_abs, 6),
        "eta_holder_ub": round(eta_ub, 6),
        "iters": iters,
        "final_residual": res,
        "err_vs_cusolver_fp64": err_vs_gpu,
        "fallback_trace": fallback_trace,
        "solution": x,
    }


def main() -> None:
    assert torch.cuda.is_available(), "CUDA required"
    dev = torch.device("cuda:0")
    gpu_name = torch.cuda.get_device_name(0)
    torch.cuda.reset_peak_memory_stats(dev)

    # ---------- TEST 1: D4 (L=8, N=2,048) F167 1/12 Dobrushin Resolvent Sweep ----------
    W_d4, sites8 = build_d4_site_adjacency(L=8, dev=dev)
    N8 = W_d4.shape[0]
    I8 = torch.eye(N8, dtype=torch.float64, device=dev)
    P_d4 = W_d4 / 24.0
    delta0_8 = torch.zeros(N8, dtype=torch.float64, device=dev)
    delta0_8[0] = 1.0

    betas = [0.02, 0.04, 0.06, 1.0 / 16.0, 0.075, 0.080, 0.0825]
    test1_rows = []
    for beta in betas:
        rho = 12.0 * beta
        A = I8 - rho * P_d4
        x_gpu = torch.linalg.solve(A, delta0_8)
        chi_exact = 1.0 / (1.0 - rho)
        chi_gpu = float(x_gpu.sum().item())
        assert abs(chi_gpu - chi_exact) < 1e-10
        res_ph = photonic_arch_solve(
            A, delta0_8, x_gpu, rho * P_d4, d_inv=1.0,
            neumann_order=4, bits_candidates=(6, 8, 10, 12), tol=1e-13, max_iters=1500,
        )
        chi_ph = float(res_ph["solution"].sum().item()) if res_ph["converged"] else None
        chi_err = abs(chi_ph - chi_exact) if chi_ph is not None else None
        band = (
            "F164_LEGACY_[0,1/16)" if beta < 1.0 / 16.0 else
            "F164_WALL_1/16" if abs(beta - 1.0 / 16.0) < 1e-12 else
            "F167_NEW_GAIN_(1/16,1/12)"
        )
        test1_rows.append({
            "beta": round(beta, 6),
            "twelve_beta": round(rho, 6),
            "window_band": band,
            "kappa_exact": round((1.0 + rho) / (1.0 - rho), 4),
            "chi_exact": round(chi_exact, 8),
            "chi_err_photonic": chi_err,
            "converged": res_ph["converged"],
            "bits_used": res_ph.get("bits_used"),
            "eta_holder_ub": res_ph.get("eta_holder_ub"),
            "iters": res_ph.get("iters"),
            "err_vs_cusolver_fp64": res_ph.get("err_vs_cusolver_fp64"),
            "fallback_trace": res_ph["fallback_trace"],
        })

    # ---------- TEST 2: 4D D4 Screened Mass-Gap Propagator (L=8, m=1.0) ----------
    m_bare = 1.0
    diag_mass = 24.0 + m_bare * m_bare
    A_mass = diag_mass * I8 - W_d4
    K_mass = W_d4 / diag_mass
    G_gpu = torch.linalg.solve(A_mass, delta0_8)
    ph_mass = photonic_arch_solve(
        A_mass, delta0_8, G_gpu, K_mass, d_inv=1.0 / diag_mass,
        neumann_order=4, bits_candidates=(6, 8, 10), tol=1e-14, max_iters=300,
    )
    assert ph_mass["converged"], "Screened D4 propagator must converge!"
    G_ph = ph_mass["solution"].cpu().numpy()

    # Exact 1D periodic slice correlator C(t) = sum_{x,y,z} G(t,x,y,z)
    # Analytically solves: (12 + m^2) C(t) - 6 C(t+1) - 6 C(t-1) = delta_{t,0} on Z/8Z!
    T_mat = np.zeros((8, 8), dtype=np.float64)
    for t in range(8):
        T_mat[t, t] = 12.0 + m_bare * m_bare
        T_mat[t, (t + 1) % 8] = -6.0
        T_mat[t, (t - 1) % 8] = -6.0
    C_analytic = np.linalg.solve(T_mat, np.array([1.0] + [0.0] * 7))
    C_ph = np.zeros(8, dtype=np.float64)
    for i, (t, x, y, z) in enumerate(sites8):
        C_ph[t] += G_ph[i]
    slice_max_err = float(np.max(np.abs(C_ph - C_analytic)))
    m_slice_exact = math.acosh(1.0 + (m_bare * m_bare) / 12.0)
    m_eff_cosh_1 = math.acosh((C_ph[0] + C_ph[2]) / (2.0 * C_ph[1]))
    m_eff_cosh_2 = math.acosh((C_ph[1] + C_ph[3]) / (2.0 * C_ph[2]))
    assert slice_max_err < 1e-12, f"slice_max_err={slice_max_err}"

    # ---------- TEST 3: Actual 4D D4 Link-Adjacency Matrix (L=4, N_links=1,536, degree 16) ----------
    L_adj, N_links = build_d4_link_adjacency(L=4, dev=dev)
    I_link = torch.eye(N_links, dtype=torch.float64, device=dev)
    delta_link = torch.zeros(N_links, dtype=torch.float64, device=dev)
    delta_link[0] = 1.0
    test3_rows = []
    for beta in (1.0 / 16.0, 0.075):
        rho = 12.0 * beta
        A_lnk = I_link - (rho / 16.0) * L_adj
        u_gpu = torch.linalg.solve(A_lnk, delta_link)
        chi_exact = 1.0 / (1.0 - rho)
        assert abs(float(u_gpu.sum().item()) - chi_exact) < 1e-10
        ph_lnk = photonic_arch_solve(
            A_lnk, delta_link, u_gpu, (rho / 16.0) * L_adj, d_inv=1.0,
            neumann_order=4, bits_candidates=(6, 8, 10), tol=1e-14, max_iters=400,
        )
        assert ph_lnk["converged"]
        chi_lnk_ph = float(ph_lnk["solution"].sum().item())
        test3_rows.append({
            "beta": round(beta, 6),
            "twelve_beta": round(rho, 6),
            "exact_chi": round(chi_exact, 8),
            "chi_err_photonic": abs(chi_lnk_ph - chi_exact),
            "bits_used": ph_lnk["bits_used"],
            "eta_holder_ub": ph_lnk["eta_holder_ub"],
            "iters": ph_lnk["iters"],
            "err_vs_cusolver_fp64": ph_lnk["err_vs_cusolver_fp64"],
            "pass": bool(ph_lnk["err_vs_cusolver_fp64"] < 1e-12),
        })

    peak_vram_gb = float(torch.cuda.max_memory_allocated(dev) / (1024 ** 3))
    assert peak_vram_gb < 3.5, f"VRAM limit exceeded: {peak_vram_gb:.4f} GB"

    all_pass = bool(
        all(r["converged"] for r in test1_rows)
        and slice_max_err < 1e-12
        and abs(m_eff_cosh_2 - m_slice_exact) < 1e-12
        and all(r["pass"] for r in test3_rows)
    )
    report = {
        "probe": "probe_694_photonic_architecture_solver_d4_f167_resolvent",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "epistemic_tier": "Tier 1A (0-RNG deterministic finite-lattice verification)",
        "horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false (UNTOUCHED)",
        "device": gpu_name,
        "peak_vram_gb": round(peak_vram_gb, 5),
        "vram_limit_gb": 3.5,
        "test1_d4_site_resolvent_L8_N2048": test1_rows,
        "test2_d4_screened_propagator_L8_m1": {
            "L": 8,
            "N_sites": N8,
            "m_bare": m_bare,
            "bits_used": ph_mass["bits_used"],
            "eta_holder_ub": ph_mass["eta_holder_ub"],
            "iters": ph_mass["iters"],
            "err_vs_cusolver_fp64": ph_mass["err_vs_cusolver_fp64"],
            "slice_correlator_C_t": [round(float(v), 10) for v in C_ph],
            "slice_max_err_vs_analytic_cosh": slice_max_err,
            "m_slice_exact_acosh_13_12": round(m_slice_exact, 12),
            "m_eff_cosh_t1_raw_contact": round(m_eff_cosh_1, 8),
            "m_eff_cosh_t2_exact": round(m_eff_cosh_2, 12),
            "m_eff_cosh_t2_err": abs(m_eff_cosh_2 - m_slice_exact),
            "pass": bool(slice_max_err < 1e-12 and abs(m_eff_cosh_2 - m_slice_exact) < 1e-12),
        },
        "test3_d4_link_adjacency_resolvent_L4_N1536": {
            "L": 4,
            "N_links": N_links,
            "exact_degree": 16,
            "rows": test3_rows,
        },
        "all_pass": all_pass,
    }
    raw = json.dumps(report, indent=2).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps(report, indent=2))
    print(f"\nALL_PASS={all_pass}")
    print(f"SAVED={OUT}")


if __name__ == "__main__":
    main()
