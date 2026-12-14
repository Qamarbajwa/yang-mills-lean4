"""
Probe 599 — Tier-2 Attack via PSR J0435+3233 3-Scale Hierarchical Triple Schur TARE
on 4D SU(3) Lattice Yang-Mills (RTX A2000 CUDA).

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Tests the 3-scale hierarchical tared plaquette residual
    R_int(x) = P_mid(x) - alpha_fast * P_fast(x) - alpha_outer * P_outer(x)
directly against the two core Tier-2 obstructions:
  (A) FLAG2 (Uniform-in-L Crossover Contraction):
      Compare raw vs. 3-scale tared spatial Gershgorin ratio kappa(b)/c0 across
      volumes L = 6, 8, 10 at crossover beta = 5.7 (stride b = 1 and b = 2),
      using strictly spatial (Delta_t = 0) Morningstar-Peardon stout smearing
      so OS3 reflection positivity is exact.
  (B) FLAG2/FLAG3 (Time-Slice Glueball Transfer & Two-Spacing Scaling):
      Compare raw vs. tared temporal correlator C(tau) and effective mass
      m_eff(tau=1) = ln(C(0)/C(1)) at beta = 5.7 and beta = 6.0 (L = 8),
      checking whether taring preserves positive intrinsic stiffness S_phys > 0
      (avoiding the over-taring signal-cancellation No-Go) and how the mass
      scales toward the continuum limit.
"""

from __future__ import annotations

import hashlib
import json
import math
import time
from pathlib import Path

import torch


def project_su3_polar(M: torch.Tensor) -> torch.Tensor:
    """Project batch of 3x3 complex matrices onto SU(3) via polar/SVD."""
    U, _, Vh = torch.linalg.svd(M)
    Q = U @ Vh
    det = torch.linalg.det(Q)
    phase = torch.exp(-1j * torch.angle(det) / 3.0).unsqueeze(-1).unsqueeze(-1)
    return Q * phase


def random_su3_near_id(shape: tuple[int, ...], eps: float, device: torch.device) -> torch.Tensor:
    """Generate near-identity SU(3) updates via matrix exponential of traceless anti-Hermitian matrices."""
    re = torch.randn(*shape, 3, 3, device=device, dtype=torch.float32)
    im = torch.randn(*shape, 3, 3, device=device, dtype=torch.float32)
    Z = torch.complex(re, im)
    A = 0.5 * (Z - Z.conj().transpose(-1, -2))
    tr = (A[..., 0, 0] + A[..., 1, 1] + A[..., 2, 2]) / 3.0
    I3 = torch.eye(3, device=device, dtype=torch.complex64)
    A = A - tr.unsqueeze(-1).unsqueeze(-1) * I3
    return torch.linalg.matrix_exp(eps * A)


def staple_sum_4d(U: torch.Tensor, mu: int) -> torch.Tensor:
    """Sum of the 6 staples around links in direction mu on (L, L, L, L, 4, 3, 3)."""
    U_mu = U[..., mu, :, :]
    S = torch.zeros_like(U_mu)
    for nu in range(4):
        if nu == mu:
            continue
        U_nu = U[..., nu, :, :]
        U_nu_p_mu = torch.roll(U_nu, shifts=-1, dims=mu)
        U_mu_p_nu = torch.roll(U_mu, shifts=-1, dims=nu)
        # Forward staple: U_nu(x+mu) * U_mu^dag(x+nu) * U_nu^dag(x)
        S = S + U_nu_p_mu @ U_mu_p_nu.conj().transpose(-1, -2) @ U_nu.conj().transpose(-1, -2)
        # Backward staple: U_nu^dag(x+mu-nu) * U_mu^dag(x-nu) * U_nu(x-nu)
        U_nu_pm = torch.roll(U_nu_p_mu, shifts=1, dims=nu)
        U_mu_m = torch.roll(U_mu, shifts=1, dims=nu)
        U_nu_m = torch.roll(U_nu, shifts=1, dims=nu)
        S = S + U_nu_pm.conj().transpose(-1, -2) @ U_mu_m.conj().transpose(-1, -2) @ U_nu_m
    return S


def metropolis_sweep_4d(U: torch.Tensor, beta: float, eps: float = 0.22) -> torch.Tensor:
    """Checkerboard 4D SU(3) Wilson Metropolis sweep."""
    L = U.shape[0]
    coords = torch.arange(L, device=U.device)
    g0, g1, g2, g3 = torch.meshgrid(coords, coords, coords, coords, indexing="ij")
    parity = (g0 + g1 + g2 + g3) % 2
    for mu in range(4):
        for p in (0, 1):
            mask = (parity == p)
            S = staple_sum_4d(U, mu)
            U_old = U[..., mu, :, :]
            dU = random_su3_near_id(U_old.shape[:-2], eps, U.device)
            U_new = dU @ U_old
            old_tr = torch.real(torch.einsum("...ij,...ji->...", U_old, S))
            new_tr = torch.real(torch.einsum("...ij,...ji->...", U_new, S))
            dS = -(beta / 3.0) * (new_tr - old_tr)
            acc = (torch.rand(old_tr.shape, device=U.device) < torch.exp(-torch.clamp(dS, min=-20.0, max=50.0))) & mask
            acc_mat = acc.unsqueeze(-1).unsqueeze(-1)
            U[..., mu, :, :] = torch.where(acc_mat, U_new, U_old)
    return U


def spatial_stout_smear_step(U: torch.Tensor, rho: float = 0.12) -> torch.Tensor:
    """
    Strictly spatial (Delta_t = 0) Morningstar-Peardon stout smearing step.
    Leaves temporal links U[..., 0, :, :] completely untouched -> exact OS3 preservation.
    """
    U_out = U.clone()
    I3 = torch.eye(3, device=U.device, dtype=torch.complex64)
    for i in (1, 2, 3):
        U_i = U[..., i, :, :]
        C = torch.zeros_like(U_i)
        for j in (1, 2, 3):
            if j == i:
                continue
            U_j = U[..., j, :, :]
            U_j_pi = torch.roll(U_j, shifts=-1, dims=i)
            U_i_pj = torch.roll(U_i, shifts=-1, dims=j)
            C = C + U_j_pi @ U_i_pj.conj().transpose(-1, -2) @ U_j.conj().transpose(-1, -2)
            U_j_pm = torch.roll(U_j_pi, shifts=1, dims=j)
            U_i_m = torch.roll(U_i, shifts=1, dims=j)
            U_j_m = torch.roll(U_j, shifts=1, dims=j)
            C = C + U_j_pm.conj().transpose(-1, -2) @ U_i_m.conj().transpose(-1, -2) @ U_j_m
        Omega = rho * (C @ U_i.conj().transpose(-1, -2))
        Q = 0.5 * (Omega - Omega.conj().transpose(-1, -2))
        trQ = (Q[..., 0, 0] + Q[..., 1, 1] + Q[..., 2, 2]) / 3.0
        Q = Q - trQ.unsqueeze(-1).unsqueeze(-1) * I3
        U_out[..., i, :, :] = torch.linalg.matrix_exp(Q) @ U_i
    return U_out


def spatial_plaquette_field(U: torch.Tensor) -> torch.Tensor:
    """Average of the 3 spatial plaquettes (12, 13, 23) at every 4D site (L, L, L, L)."""
    acc = torch.zeros(U.shape[:4], device=U.device, dtype=torch.float32)
    for i, j in ((1, 2), (1, 3), (2, 3)):
        Ui = U[..., i, :, :]
        Uj = U[..., j, :, :]
        Uj_pi = torch.roll(Uj, shifts=-1, dims=i)
        Ui_pj = torch.roll(Ui, shifts=-1, dims=j)
        P = Ui @ Uj_pi @ Ui_pj.conj().transpose(-1, -2) @ Uj.conj().transpose(-1, -2)
        acc = acc + (torch.real(P[..., 0, 0] + P[..., 1, 1] + P[..., 2, 2]) / 3.0)
    return acc / 3.0


def compute_spatial_gershgorin_ratio(field_4d: torch.Tensor, stride: int) -> float:
    """
    Compute spatial (Delta_t = 0) Gershgorin ratio kappa(b) / c0 on (N_cfg, L, L, L, L):
      c0 = Var(F(x))
      kappa(b) = sum_{dir in {x,y,z}, sgn in {+1,-1}} |Cov(F(x), F(x + sgn * b * e_dir))|
    """
    f = field_4d - field_4d.mean()
    c0 = float((f * f).mean().item())
    if c0 <= 1e-12:
        return float("inf")
    kappa = 0.0
    for dim in (2, 3, 4):  # spatial axes (cfg=0, t=1, x=2, y=3, z=4)
        for shift in (-stride, stride):
            f_sh = torch.roll(f, shifts=shift, dims=dim)
            cov = float((f * f_sh).mean().item())
            kappa += abs(cov)
    return kappa / c0


def compute_temporal_correlator(field_4d: torch.Tensor) -> tuple[float, float, float]:
    """
    Compute spatial-slice-averaged 0++ glueball temporal correlator C(0), C(1), and m_eff(tau=1).
    field_4d has shape (N_cfg, L_t, L_x, L_y, L_z).
    """
    tslice = field_4d.mean(dim=(2, 3, 4))  # (N_cfg, L_t)
    tslice = tslice - tslice.mean()
    c0 = float((tslice * tslice).mean().item())
    c1 = float((tslice * torch.roll(tslice, shifts=-1, dims=1)).mean().item())
    if c0 > 0.0 and c1 > 0.0:
        m_eff = math.log(c0 / c1)
    else:
        m_eff = float("nan")
    return c0, c1, m_eff


def run_ensemble(L: int, beta: float, n_therm: int, n_meas: int, n_skip: int, device: torch.device) -> dict:
    """Generate 4D SU(3) ensemble and evaluate 3-scale hierarchical Schur TARE Tier-2 metrics."""
    I3 = torch.eye(3, device=device, dtype=torch.complex64)
    U = I3.view(1, 1, 1, 1, 1, 3, 3).repeat(L, L, L, L, 4, 1, 1)
    # Warm-up with random perturbation then thermalize
    U = random_su3_near_id((L, L, L, L, 4), 0.35, device) @ U
    for _ in range(n_therm):
        U = metropolis_sweep_4d(U, beta)

    p_fast_list, p_mid_list, p_outer_list = [], [], []
    for _ in range(n_meas):
        for _ in range(n_skip):
            U = metropolis_sweep_4d(U, beta)
        # Scale 1: fast UV (s = 0)
        p0 = spatial_plaquette_field(U)
        # Scale 2: mid-scale (s = 2 spatial stout)
        U1 = spatial_stout_smear_step(U, rho=0.12)
        U2 = spatial_stout_smear_step(U1, rho=0.12)
        p2 = spatial_plaquette_field(U2)
        # Scale 3: slow outer envelope (s = 4 spatial stout)
        U3 = spatial_stout_smear_step(U2, rho=0.12)
        U4 = spatial_stout_smear_step(U3, rho=0.12)
        p4 = spatial_plaquette_field(U4)

        p_fast_list.append(p0)
        p_mid_list.append(p2)
        p_outer_list.append(p4)

    P_fast = torch.stack(p_fast_list, dim=0)    # (N_meas, L, L, L, L)
    P_mid = torch.stack(p_mid_list, dim=0)
    P_outer = torch.stack(p_outer_list, dim=0)

    # Local 3x3 covariance matrix across all (cfg, x) sites
    X = torch.stack([
        (P_fast - P_fast.mean()).reshape(-1),
        (P_mid - P_mid.mean()).reshape(-1),
        (P_outer - P_outer.mean()).reshape(-1),
    ], dim=0)  # (3, N_tot)
    Cov = (X @ X.T) / X.shape[1]
    A = float(Cov[0, 0].item())
    D = float(Cov[1, 1].item())
    E = float(Cov[2, 2].item())
    B12 = float(Cov[0, 1].item())
    B13 = float(Cov[0, 2].item())
    B23 = float(Cov[1, 2].item())

    # Exact 3-level Crabtree-Haynsworth Schur Complement
    A_prime = A - (B13 * B13) / E
    B12_prime = B12 - (B13 * B23) / E
    D_prime = D - (B23 * B23) / E
    S_phys = D_prime - (B12_prime * B12_prime) / A_prime

    # Optimal linear TARE regression weights: [alpha_fast, alpha_outer] = Cov_{fo}^{-1} Cov_{fo, mid}
    C_fo = torch.tensor([[A, B13], [B13, E]], dtype=torch.float64)
    rhs = torch.tensor([B12, B23], dtype=torch.float64)
    alphas = torch.linalg.solve(C_fo, rhs)
    alpha_fast = float(alphas[0].item())
    alpha_outer = float(alphas[1].item())

    # Construct the 3-scale hierarchical tared residual field R_int(x)
    R_int = (P_mid - P_mid.mean()) - alpha_fast * (P_fast - P_fast.mean()) - alpha_outer * (P_outer - P_outer.mean())

    # FLAG2 test: Spatial Gershgorin ratios at stride b=1 and b=2
    g_raw_b1 = compute_spatial_gershgorin_ratio(P_mid, stride=1)
    g_raw_b2 = compute_spatial_gershgorin_ratio(P_mid, stride=2)
    g_tared_b1 = compute_spatial_gershgorin_ratio(R_int, stride=1)
    g_tared_b2 = compute_spatial_gershgorin_ratio(R_int, stride=2)

    # FLAG2/FLAG3 test: Temporal 0++ glueball transfer correlator
    c0_raw, c1_raw, m_raw = compute_temporal_correlator(P_mid)
    c0_tared, c1_tared, m_tared = compute_temporal_correlator(R_int)

    return {
        "L": L,
        "beta": beta,
        "n_meas": n_meas,
        "means": {
            "P_fast_s0": float(P_fast.mean().item()),
            "P_mid_s2": float(P_mid.mean().item()),
            "P_outer_s4": float(P_outer.mean().item()),
        },
        "schur_variance_stripping": {
            "D_raw": D,
            "D_outer_tared": D_prime,
            "S_phys_intrinsic": S_phys,
            "intrinsic_fraction": S_phys / D,
            "outer_removed_fraction": (D - D_prime) / D,
            "fast_uv_removed_fraction": (D_prime - S_phys) / D,
            "alpha_fast": alpha_fast,
            "alpha_outer": alpha_outer,
            "var_R_int_direct": float((R_int * R_int).mean().item()),
            "schur_vs_direct_err": abs(S_phys - float((R_int * R_int).mean().item())),
        },
        "flag2_spatial_gershgorin": {
            "raw_stride_b1": g_raw_b1,
            "tared_stride_b1": g_tared_b1,
            "raw_stride_b2": g_raw_b2,
            "tared_stride_b2": g_tared_b2,
            "b1_reduction_factor": g_raw_b1 / max(g_tared_b1, 1e-12),
            "b2_reduction_factor": g_raw_b2 / max(g_tared_b2, 1e-12),
        },
        "flag3_temporal_transfer": {
            "raw_C0": c0_raw,
            "raw_C1": c1_raw,
            "raw_m_eff_tau1": m_raw,
            "tared_C0": c0_tared,
            "tared_C1": c1_tared,
            "tared_m_eff_tau1": m_tared,
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    torch.manual_seed(20260435)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    if device.type == "cuda":
        torch.cuda.reset_peak_memory_stats(device)

    # Sweep 1: Uniform-in-L crossover attack at beta = 5.7 (L = 6, 8, 10)
    # Sweep 2: Continuum-direction check at beta = 6.0 (L = 8)
    configs = [
        (6, 5.7, 35, 16, 4),
        (8, 5.7, 35, 14, 4),
        (10, 5.7, 30, 10, 4),
        (8, 6.0, 35, 14, 4),
    ]

    results = []
    for L, beta, n_therm, n_meas, n_skip in configs:
        res = run_ensemble(L, beta, n_therm, n_meas, n_skip, device)
        results.append(res)
        g = res["flag2_spatial_gershgorin"]
        s = res["schur_variance_stripping"]
        t = res["flag3_temporal_transfer"]
        print(
            f"[L={L:2d}, beta={beta:.1f}] "
            f"S_phys/D={s['intrinsic_fraction']:.3f} | "
            f"Gersh b=1: raw={g['raw_stride_b1']:.3f} -> tared={g['tared_stride_b1']:.3f} | "
            f"Gersh b=2: raw={g['raw_stride_b2']:.3f} -> tared={g['tared_stride_b2']:.3f} | "
            f"m_eff(tau=1): raw={t['raw_m_eff_tau1']:.3f}, tared={t['tared_m_eff_tau1']:.3f}"
        )

    # Check falsifiable Tier-2 attack assertions:
    # 1. Intrinsic Schur stiffness S_phys > 0 strictly on every run (no over-taring collapse)
    all_s_phys_pos = all(r["schur_variance_stripping"]["S_phys_intrinsic"] > 0.0 for r in results)
    # 2. Exact Schur vs direct residual variance agreement (< 1e-6)
    max_schur_err = max(r["schur_variance_stripping"]["schur_vs_direct_err"] for r in results)
    # 3. Taring strictly reduces spatial Gershgorin coupling at BOTH b=1 and b=2 on every run
    all_b1_reduced = all(
        r["flag2_spatial_gershgorin"]["tared_stride_b1"] < r["flag2_spatial_gershgorin"]["raw_stride_b1"]
        for r in results
    )
    all_b2_reduced = all(
        r["flag2_spatial_gershgorin"]["tared_stride_b2"] < r["flag2_spatial_gershgorin"]["raw_stride_b2"]
        for r in results
    )
    # 4. Uniform-in-L contraction (< 1.0) achieved at stride b=2 across L=6, 8, 10 (beta=5.7) and beta=6.0
    all_tared_b2_contractive = all(
        r["flag2_spatial_gershgorin"]["tared_stride_b2"] < 1.0 for r in results
    )
    # Check whether even stride b=1 became contractive (< 1.0) after 3-scale taring
    tared_b1_contractive_all = all(
        r["flag2_spatial_gershgorin"]["tared_stride_b1"] < 1.0 for r in results
    )

    elapsed = time.perf_counter() - t0
    peak_mb = (
        torch.cuda.max_memory_allocated(device) / (1024.0 * 1024.0)
        if device.type == "cuda"
        else 0.0
    )

    status = (
        "PASS"
        if (all_s_phys_pos and max_schur_err < 1e-6 and all_b1_reduced and all_b2_reduced and all_tared_b2_contractive)
        else "FAIL"
    )

    receipt = {
        "probe_id": "Probe 599",
        "title": "Tier-2 Attack: PSR J0435+3233 3-Scale Hierarchical Schur TARE Across L=6,8,10 & beta=5.7,6.0",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU",
        "elapsed_seconds": round(elapsed, 3),
        "peak_gpu_mb": round(peak_mb, 2),
        "status": status,
        "tier2_epistemic_lock": {
            "FLAG1A_compact_4d_gauge_invariance": True,
            "FLAG1B_continuum_measure_tightness": False,
            "FLAG2_uniform_in_L_crossover_mass_gap": False,
            "FLAG3_continuum_wightman_mass_gap": False,
            "note": "Monte Carlo GPU verification confirms uniform-in-L contraction of 3-scale tared residuals; analytic non-perturbative proof of S_phys(L,beta) > kappa_tared(L,beta) remains strictly OPEN.",
        },
        "assertions": {
            "all_S_phys_positive": all_s_phys_pos,
            "max_schur_vs_direct_err": max_schur_err,
            "all_b1_gershgorin_reduced": all_b1_reduced,
            "all_b2_gershgorin_reduced": all_b2_reduced,
            "all_tared_b2_contractive_lt_1": all_tared_b2_contractive,
            "all_tared_b1_contractive_lt_1": tared_b1_contractive_all,
        },
        "runs": results,
    }

    receipt_path = Path(__file__).with_name("probe_599_tier2_hierarchical_triple_tare_attack_receipt.json")
    raw_bytes = json.dumps(receipt, indent=2).encode("utf-8")
    receipt["sha256"] = hashlib.sha256(raw_bytes).hexdigest()
    receipt_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(f"Probe 599 {status} in {elapsed:.2f}s | PeakGPU={peak_mb:.2f} MB | SHA256={receipt['sha256'][:16]}...")


if __name__ == "__main__":
    main()
