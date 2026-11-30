#!/usr/bin/env python3
"""
Probe 41: 4D Multiscale Variance Dimension Dichotomy (Delta < 2 vs Delta = 4),
Pointwise-Unbounded Herbst Sub-Gaussian SU(3) OS0' Closure as Sub-Cell Count m^4 -> 4096,
and Separated Half-Space Time-Gap UV Energy Damping (YM290).

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def run_suite1_multiscale_dimension_dichotomy() -> dict:
    K_shells = 20
    k = np.arange(K_shells, dtype=np.float64)

    # Subcritical Delta_eff = 0 (Dirichlet (-Delta_+ + mu^2)^(-2) O_ren): r = 1/16 -> <= 16/15
    sum_delta0 = float(np.sum((1.0 / 16.0) ** k))
    # Subcritical Delta = 1: r = 1/4 -> <= 4/3
    sum_delta1 = float(np.sum((1.0 / 4.0) ** k))
    # Marginal Delta = 2: r = 1 -> K
    sum_delta2 = float(np.sum(np.ones_like(k)))
    # Supercritical raw Delta = 4: r = 16 -> explodes ~ 16^19
    sum_delta4 = float(np.sum(16.0**k))

    # Exact O(a^2) link-sensitivity cancellation across a_grid
    L_cell = 0.8
    c_lip = 1.35
    target = 4.0 * (L_cell**4) * (c_lip**2)
    max_link_err = max(
        abs(4.0 * ((L_cell / a) ** 4) * ((c_lip * (a**2)) ** 2) - target)
        for a in (0.4, 0.1, 0.025, 0.005, 1e-4)
    )

    return {
        "K_dyadic_shells": K_shells,
        "sum_delta_eff_0_dirichlet": round(sum_delta0, 10),
        "ceiling_16_div_15": round(16.0 / 15.0, 10),
        "sum_delta_1": round(sum_delta1, 10),
        "ceiling_4_div_3": round(4.0 / 3.0, 10),
        "sum_delta_2_marginal": sum_delta2,
        "sum_delta_4_raw_divergent": sum_delta4,
        "link_sensitivity_O_a2_cancellation_err": max_link_err,
        "pass": bool(
            sum_delta0 <= 16.0 / 15.0
            and sum_delta1 <= 4.0 / 3.0
            and sum_delta4 > 1e20
            and max_link_err < 1e-14
        ),
    }


def run_suite2_pointwise_unbounded_herbst_su3_os0() -> dict:
    # Exact 1-plaquette SU(3) Wilson distribution at beta = 5.7 via 2D Weyl grid + inverse-CDF sampling
    N_grid = 128
    th = np.linspace(-math.pi, math.pi, N_grid, endpoint=False)
    t1, t2 = np.meshgrid(th, th, indexing="ij")
    t3 = -t1 - t2
    e1, e2, e3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    chi = (np.real(e1 + e2 + e3) / 3.0).ravel()
    haar = ((np.abs(e1 - e2) ** 2) * (np.abs(e1 - e3) ** 2) * (np.abs(e2 - e3) ** 2)).ravel()
    beta = 5.7
    probs = haar * np.exp(beta * chi)
    probs = probs / float(np.sum(probs))

    mean_chi = float(np.sum(probs * chi))
    var_chi = float(np.sum(probs * ((chi - mean_chi) ** 2)))

    # Sub-cell refinement m = L_cell / a in {2, 4, 6, 8} -> m^4 = {16, 256, 1296, 4096} plaquettes!
    # Critical O(a^2) weight w_m = m^(-2):
    #   - Worst-case pointwise cap M(m) = m^4 * m^(-2) * (1 + |mean|) ~ 1.40 * m^2 -> BLOWS UP!
    #   - Herbst sub-Gaussian variance proxy Sigma_*^2 = var_chi (CONSTANT across all m -> infty!)
    rng = np.random.default_rng(20261129)
    n_trials = 2048
    alpha = 1.0
    # Hoeffding bounded-range sub-Gaussian constant per centered plaquette in [-1-mu, 1-mu] (width <= 2):
    # Sigma_*^2 <= 1.0 (since width^2 / 4 = 4 / 4 = 1.0, and empirically var_chi ~ 0.0672!)
    sigma_sq_proxy = 1.0
    herbst_ceiling = 2.0 * math.exp(0.5 * (alpha**2) * sigma_sq_proxy)

    refinement_rows = []
    max_os0_ratio = 0.0
    for m in (2, 4, 6, 8):
        n_plaq = m**4
        idx = rng.choice(len(chi), size=(n_trials, n_plaq), p=probs)
        centered = chi[idx] - mean_chi
        X_m = (1.0 / (m**2)) * np.sum(centered, axis=1)

        pointwise_worst_cap = n_plaq * (1.0 / (m**2)) * (1.0 + abs(mean_chi))
        exp_abs_moment = float(np.mean(np.exp(alpha * np.abs(X_m))))
        # Check n = 1..6 moments against Herbst M-free OS0' bound C_herbst * n! / alpha^n
        for n_ord in range(1, 7):
            mom_n = float(np.mean(np.abs(X_m) ** n_ord))
            bound_n = herbst_ceiling * (math.factorial(n_ord) / (alpha**n_ord))
            max_os0_ratio = max(max_os0_ratio, mom_n / bound_n)

        refinement_rows.append({
            "subdivisions_m": m,
            "plaquettes_m4": n_plaq,
            "diverging_pointwise_cap_M": round(pointwise_worst_cap, 4),
            "measured_exp_abs_moment": round(exp_abs_moment, 6),
            "herbst_uniform_ceiling": round(herbst_ceiling, 6),
        })

    return {
        "beta": beta,
        "single_plaquette_var": round(var_chi, 6),
        "herbst_uniform_ceiling": round(herbst_ceiling, 6),
        "max_m_free_os0_factorial_ratio": round(max_os0_ratio, 6),
        "subcell_refinement_sweep": refinement_rows,
        "pass": bool(
            all(r["measured_exp_abs_moment"] < herbst_ceiling for r in refinement_rows)
            and refinement_rows[-1]["diverging_pointwise_cap_M"] > 80.0
            and max_os0_ratio < 0.25
        ),
    }


def run_suite3_separated_time_gap_uv_damping() -> dict:
    delta = 0.25
    E_grid = np.linspace(0.0, 200.0, 20001)
    vals = (E_grid**4) * np.exp(-delta * E_grid)
    max_grid_val = float(np.max(vals))
    exact_envelope = (4.0 / (math.e * delta)) ** 4
    E_star = 4.0 / delta
    val_at_star = (E_star**4) * math.exp(-delta * E_star)

    tau_min = 0.15
    reflected_pole_cap = (2.0 * tau_min) ** (-8)

    return {
        "time_gap_delta": delta,
        "peak_energy_E_star": E_star,
        "max_grid_E4_exp_minus_delta_E": round(max_grid_val, 8),
        "exact_envelope_4_over_e_delta_pow4": round(exact_envelope, 8),
        "peak_identity_err": abs(val_at_star - exact_envelope),
        "tau_min": tau_min,
        "reflected_pole_ceiling_2tau_minus8": round(reflected_pole_cap, 4),
        "pass": bool(
            max_grid_val <= exact_envelope + 1e-10
            and abs(val_at_star - exact_envelope) < 1e-11
        ),
    }


def main() -> None:
    s1 = run_suite1_multiscale_dimension_dichotomy()
    s2 = run_suite2_pointwise_unbounded_herbst_su3_os0()
    s3 = run_suite3_separated_time_gap_uv_damping()
    all_pass = bool(s1["pass"] and s2["pass"] and s3["pass"])

    report = {
        "probe": "Probe 41: YM290 Half-Space Time-Gap UV Damping, Multiscale Variance Dichotomy & Pointwise-Unbounded Herbst OS0'",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (4D SU(3) continuum crossover & non-perturbative contact subtraction)",
        },
        "suite1_multiscale_dimension_dichotomy": s1,
        "suite2_pointwise_unbounded_herbst_su3_os0": s2,
        "suite3_separated_time_gap_uv_damping": s3,
        "all_checks_pass": all_pass,
    }

    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym290_half_space_uv_damping_multiscale_and_herbst_os0.json")
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"[Probe 41] all_checks_pass = {all_pass}")
    print(f"  Suite 1: Delta_eff=0 sum={s1['sum_delta_eff_0_dirichlet']:.6f} <= {s1['ceiling_16_div_15']:.6f}, Delta=4 sum={s1['sum_delta_4_raw_divergent']:.2e}, O(a^2) err={s1['link_sensitivity_O_a2_cancellation_err']:.2e}")
    print(f"  Suite 2: m=8 (4096 plaqs) pointwise_M={s2['subcell_refinement_sweep'][-1]['diverging_pointwise_cap_M']} (diverging!) vs <exp|X_m|>={s2['subcell_refinement_sweep'][-1]['measured_exp_abs_moment']} <= {s2['herbst_uniform_ceiling']}, max_OS0_ratio={s2['max_m_free_os0_factorial_ratio']}")
    print(f"  Suite 3: E^4 exp(-d E) max={s3['max_grid_E4_exp_minus_delta_E']} == {s3['exact_envelope_4_over_e_delta_pow4']} (err={s3['peak_identity_err']:.2e})")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
