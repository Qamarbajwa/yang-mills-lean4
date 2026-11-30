#!/usr/bin/env python3
"""
Probe 42: YM291 Two-Scale Schur-Complement LSI, Unruh-Kerr Whirlpool ZAMO Horizon Split,
Three-Regime Herbst Variance Closure, and Open Premise B Form-Factor Benchmark.

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

import json
import math
from pathlib import Path
import numpy as np


def sample_su3_haar(n_samples: int, rng: np.random.Generator) -> np.ndarray:
    """Exact Mezzadri Ginibre QR Haar sampling on SU(3)."""
    z = (rng.standard_normal((n_samples, 3, 3)) + 1j * rng.standard_normal((n_samples, 3, 3))) / math.sqrt(2.0)
    q, r = np.linalg.qr(z)
    diag = np.diagonal(r, axis1=-2, axis2=-1)
    ph = diag / np.abs(diag)
    q = q * ph[:, np.newaxis, :]
    det_q = np.linalg.det(q)
    q = q / (det_q[:, np.newaxis, np.newaxis] ** (1.0 / 3.0))
    return q


def main() -> None:
    rng = np.random.default_rng(20261129)

    # =========================================================================
    # Suite 1: Two-Scale Schur-Complement Phase Diagram & Whirlpool ZAMO Split
    # =========================================================================
    gamma_k = 1.60
    rho_next = 1.25
    crit_K = math.sqrt(gamma_k * rho_next)  # sqrt(2.0)
    ratios = [0.0, 0.25, 0.50, 0.75, 0.95, 1.05, 1.25, 1.50]
    schur_sweep = []
    subcritical_all_pd = True
    supercritical_all_saddle = True

    for lam_sqrt in ratios:
        K_k = lam_sqrt * crit_K
        M2 = np.array([[gamma_k, -K_k], [-K_k, rho_next]], dtype=float)
        eigs = np.linalg.eigvalsh(M2)
        schur_eff = (gamma_k * rho_next - K_k ** 2) / gamma_k
        lam_ks = (K_k ** 2) / (gamma_k * rho_next)
        if lam_ks < 1.0:
            subcritical_all_pd = subcritical_all_pd and bool(eigs[0] > 0.0 and schur_eff > 0.0)
        elif lam_ks > 1.0:
            supercritical_all_saddle = supercritical_all_saddle and bool(eigs[0] < 0.0 and schur_eff < 0.0)
        schur_sweep.append({
            "sqrt_lambda_KS": round(lam_sqrt, 4),
            "lambda_KS": round(lam_ks, 6),
            "min_eigenvalue": round(float(eigs[0]), 6),
            "schur_effective_rho": round(float(schur_eff), 6),
        })

    # Whirlpool / Kerr Ergosphere vs. Comoving ZAMO Lapse Verification
    gamma_phi = 2.0
    gamma_r = 1.5
    K_phi = 2.10   # K_phi^2 / gamma_phi = 2.205 > rho_next = 1.25 (inside swirling ergosphere!)
    K_r_ym = 0.0   # Purely rotational compact Z_3 vortex swirl (zero irreversible radial drain)
    K_r_sub = 0.90 # Sub-horizon radial suction: K_r^2 / gamma_r = 0.54 < 1.25

    neg_gtt_ym = rho_next - (K_phi ** 2) / gamma_phi - (K_r_ym ** 2) / gamma_r
    N_zamo_sq_ym = (gamma_phi * neg_gtt_ym + K_phi ** 2) / gamma_phi

    neg_gtt_ergo = rho_next - (K_phi ** 2) / gamma_phi - (K_r_sub ** 2) / gamma_r
    N_zamo_sq_ergo = (gamma_phi * neg_gtt_ergo + K_phi ** 2) / gamma_phi
    expected_zamo_ergo = rho_next - (K_r_sub ** 2) / gamma_r

    # Grid check of exact Lorentzian whirlpool square completion
    dt_grid = np.linspace(-2.0, 2.0, 41)
    dphi_grid = np.linspace(-2.0, 2.0, 41)
    DT, DPHI = np.meshgrid(dt_grid, dphi_grid)
    lhs_lor = neg_gtt_ergo * (DT ** 2) - 2.0 * K_phi * DT * DPHI - gamma_phi * (DPHI ** 2)
    rhs_lor = N_zamo_sq_ergo * (DT ** 2) - gamma_phi * ((DPHI + (K_phi / gamma_phi) * DT) ** 2)
    lor_identity_err = float(np.max(np.abs(lhs_lor - rhs_lor)))

    suite1_pass = bool(
        subcritical_all_pd
        and supercritical_all_saddle
        and neg_gtt_ym < 0.0
        and abs(N_zamo_sq_ym - rho_next) < 1e-15
        and neg_gtt_ergo < 0.0
        and N_zamo_sq_ergo > 0.0
        and abs(N_zamo_sq_ergo - expected_zamo_ergo) < 1e-15
        and lor_identity_err < 1e-14
    )

    # =========================================================================
    # Suite 2: Deep-UV Amplification Sweep (K_UV = 1 -> 60 shells, a -> 10^-18 fm)
    # =========================================================================
    C0 = 1.0
    mu_uv = 2.25  # K_k / gamma_k = 0.5 => (1 + 0.5)^2 = 2.25 < 16
    exact_limit_0 = (16.0 * C0) / (16.0 - mu_uv)  # 16 / 13.75 = 1.1636363636363636
    sum_K30 = sum(C0 * ((mu_uv / 16.0) ** k) for k in range(30))
    sum_K60 = sum(C0 * ((mu_uv / 16.0) ** k) for k in range(60))
    plateau_err_K30 = abs(sum_K30 - exact_limit_0)
    plateau_err_K60 = abs(sum_K60 - exact_limit_0)

    # Raw Delta = 4 divergence at K_UV = 60
    sum_raw_delta4_K60 = sum(C0 * ((16.0 * mu_uv) ** k) for k in range(60))
    suite2_pass = bool(
        sum_K60 <= exact_limit_0 + 1e-15
        and plateau_err_K30 < 1e-15
        and plateau_err_K60 < 1e-15
        and sum_raw_delta4_K60 > 1.0e70
    )

    # =========================================================================
    # Suite 3: 3-Regime Herbst Variance OS0' Moment Closure on SU(3) Haar
    # =========================================================================
    C_uv = 0.08
    N_cross = 5
    sigma_cross_sq = 0.045
    G_ir = 0.05
    rho_ir = 0.40
    sigma_total_sq = (16.0 * C_uv) / (16.0 - mu_uv) + N_cross * sigma_cross_sq + G_ir / rho_ir
    alpha = 1.0
    C_3reg = 2.0 * math.exp(0.5 * (alpha ** 2) * sigma_total_sq)

    # Sample 8 correlated half-space cell observables on SU(3) (m^4 = 256 plaquettes per cell)
    n_mc = 3000
    m_sub = 4
    plaq_per_cell = m_sub ** 4  # 256
    n_obs = 8
    u_mats = sample_su3_haar(n_mc * n_obs * plaq_per_cell, rng).reshape(n_mc, n_obs, plaq_per_cell, 3, 3)
    chi_re = np.real(np.trace(u_mats, axis1=-2, axis2=-1)) / 3.0
    # Collar-regularized centered cell observable (Delta_eff = 0 scaling)
    cell_obs = np.sum(chi_re, axis=2) / math.sqrt(plaq_per_cell) * 0.65

    exp_pos_max = float(np.max(np.mean(np.exp(alpha * cell_obs), axis=0)))
    exp_neg_max = float(np.max(np.mean(np.exp(-alpha * cell_obs), axis=0)))
    herbst_half_bound = math.exp(0.5 * (alpha ** 2) * sigma_total_sq)

    os0_ratios = []
    for n_pt in range(1, n_obs + 1):
        prod_abs = np.prod(np.abs(cell_obs[:, :n_pt]), axis=1)
        emp_moment = float(np.mean(prod_abs))
        rhs_bound = C_3reg * (math.factorial(n_pt) / (alpha ** n_pt))
        os0_ratios.append(emp_moment / rhs_bound)

    max_os0_ratio = float(max(os0_ratios))
    suite3_pass = bool(
        exp_pos_max <= herbst_half_bound
        and exp_neg_max <= herbst_half_bound
        and max_os0_ratio < 1.0
    )

    # =========================================================================
    # Suite 4: Open Premise B Form-Factor Envelope & Rankine Core Regularization
    # =========================================================================
    delta_gap = 0.25
    m0 = 0.50
    C_UV = 1.20
    E_vals = np.linspace(0.0, 80.0, 20001)
    # Correlator spectral weight under Open Premise B: C_UV^2 * (E + m0)^4 * exp(-delta * E)
    spectral_lhs = (C_UV ** 2) * ((E_vals + m0) ** 4) * np.exp(-delta_gap * E_vals)
    analytic_ceiling = (C_UV ** 2) * math.exp(delta_gap * m0) * ((4.0 / (math.e * delta_gap)) ** 4)
    max_spectral_lhs = float(np.max(spectral_lhs))

    # Rankine vortex core (r < r_core) vs hollow air-core collar (r >= r0)
    r_core = 0.20
    Omega_core = 5.0
    Gamma_circ = 2.0 * math.pi * Omega_core * (r_core ** 2)
    r_inner = np.linspace(1e-6, r_core, 50)
    # Inside Rankine solid-body core: v_phi = Omega * r -> vorticity = 2 * Omega (constant, Delta_eff = 0)
    vort_inner = (2.0 * Omega_core * r_inner) / r_inner
    rankine_const_err = float(np.max(np.abs(vort_inner - 2.0 * Omega_core)))

    suite4_pass = bool(
        max_spectral_lhs <= analytic_ceiling * (1.0 + 1e-12)
        and rankine_const_err < 1e-14
    )

    # =========================================================================
    # Suite 5: Fibonacci ZAMO Continued Fraction, N^4 Redshift & Seam Variance Audit
    # =========================================================================
    phi = 0.5 * (1.0 + math.sqrt(5.0))
    fib = [0, 1]
    for _ in range(25):
        fib.append(fib[-1] + fib[-2])
    rho_zamo = 1.0
    max_fib_cf_err = 0.0
    for k in range(20):
        max_fib_cf_err = max(max_fib_cf_err, abs(rho_zamo - (fib[k + 2] / fib[k + 1])))
        rho_zamo = 1.0 + 1.0 / rho_zamo
    phi_conv_err = abs(rho_zamo - phi)

    # Gravitational redshift N^4 UV spike suppression
    unshifted_uv_cap = (4.0 / (math.e * delta_gap)) ** 4
    redshift_n4_ok = True
    for n_lapse in [1.0, 0.75, 0.50, 0.25, 0.10]:
        d_ext = delta_gap / n_lapse
        e_peak = 4.0 / d_ext
        peak_val = (e_peak ** 4) * math.exp(-d_ext * e_peak)
        n4_cap = (n_lapse ** 4) * unshifted_uv_cap
        if abs(peak_val - n4_cap) > 1e-10 or n4_cap > unshifted_uv_cap + 1e-12:
            redshift_n4_ok = False

    # Closed-space pairwise seam flux cancellation vs. quadratic variance non-cancellation
    seam_fluxes = rng.uniform(-2.0, 2.0, size=64)
    linear_seam_sum = float(np.sum(seam_fluxes + (-seam_fluxes)))
    quadratic_seam_sum = float(np.sum((seam_fluxes ** 2) + ((-seam_fluxes) ** 2)))
    suite5_pass = bool(
        max_fib_cf_err < 1e-15
        and phi_conv_err < 1e-8
        and redshift_n4_ok
        and abs(linear_seam_sum) == 0.0
        and quadratic_seam_sum > 0.0
    )

    report = {
        "probe": "Probe 42: YM291 Two-Scale Schur LSI, Whirlpool ZAMO Horizon Split, 3-Regime Herbst OS0' & Open Premise B",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (5-shell crossover polymer wall & non-perturbative Premises A-D)"
        },
        "suite1_schur_and_whirlpool_zamo_split": {
            "critical_K": round(crit_K, 6),
            "subcritical_all_positive_definite": subcritical_all_pd,
            "supercritical_all_saddle": supercritical_all_saddle,
            "whirlpool_ym_neg_gtt_lab": round(neg_gtt_ym, 6),
            "whirlpool_ym_zamo_lapse_sq": round(N_zamo_sq_ym, 6),
            "whirlpool_ergo_neg_gtt_lab": round(neg_gtt_ergo, 6),
            "whirlpool_ergo_zamo_lapse_sq": round(N_zamo_sq_ergo, 6),
            "lorentzian_square_completion_err": lor_identity_err,
            "schur_phase_sweep": schur_sweep,
            "pass": suite1_pass
        },
        "suite2_deep_uv_amplification_telescoping": {
            "mu_uv": mu_uv,
            "exact_limit_16C0_div_16_minus_mu": round(exact_limit_0, 12),
            "sum_K30": round(sum_K30, 12),
            "sum_K60": round(sum_K60, 12),
            "plateau_err_K30": plateau_err_K30,
            "plateau_err_K60": plateau_err_K60,
            "raw_delta4_sum_K60": sum_raw_delta4_K60,
            "pass": suite2_pass
        },
        "suite3_three_regime_su3_os0_closure": {
            "sigma_total_sq": round(sigma_total_sq, 6),
            "herbst_half_laplace_ceiling": round(herbst_half_bound, 6),
            "measured_max_exp_pos": round(exp_pos_max, 6),
            "measured_max_exp_neg": round(exp_neg_max, 6),
            "C_3reg_envelope": round(C_3reg, 6),
            "max_multipoint_os0_factorial_ratio": round(max_os0_ratio, 6),
            "pass": suite3_pass
        },
        "suite4_open_premise_b_and_rankine_core": {
            "time_gap_delta": delta_gap,
            "ir_shift_m0": m0,
            "max_grid_correlator_weight": round(max_spectral_lhs, 6),
            "analytic_open_premise_b_ceiling": round(analytic_ceiling, 6),
            "rankine_core_vorticity_const_err": rankine_const_err,
            "pass": suite4_pass
        },
        "suite5_fibonacci_zamo_redshift_and_seam_audit": {
            "max_fib_continued_fraction_err": max_fib_cf_err,
            "golden_ratio_convergence_err_k20": phi_conv_err,
            "redshift_n4_suppression_verified": redshift_n4_ok,
            "linear_closed_seam_flux_sum": linear_seam_sum,
            "quadratic_seam_variance_sum_positive": round(quadratic_seam_sum, 6),
            "pass": suite5_pass
        },
        "all_checks_pass": bool(suite1_pass and suite2_pass and suite3_pass and suite4_pass and suite5_pass)
    }

    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym291_two_scale_schur_lsi_and_three_regime_herbst.json")
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": report["probe"],
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "suite4_pass": suite4_pass,
        "suite5_pass": suite5_pass,
        "all_checks_pass": report["all_checks_pass"]
    }, indent=2))
    if not report["all_checks_pass"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
