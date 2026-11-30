#!/usr/bin/env python3
"""
Probe 44: YM293 Z_3 Pressure-Point Fourth-Cumulant Non-Gaussianity (Premise D),
Coherent Vortex N0^16 * N0^-16 = 1 Continuum Survival vs. N0^-4 Triviality,
and Toroidal Polar-Nozzle / Interlocking Heegaard pi^2 + pi^2 = 2*pi^2 Space Partition.

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

import json
import math
from pathlib import Path
import numpy as np


def main() -> None:
    rng = np.random.default_rng(2026112944)

    # =========================================================================
    # Suite 1: Z_3 Pressure-Point Cumulant & Standardized Kurtosis on [1/4, 2/3]
    # =========================================================================
    p_grid = np.linspace(0.25, 2.0 / 3.0, 2001)
    q_grid = p_grid * (1.0 - p_grid)
    k2_grid = (9.0 / 4.0) * q_grid
    k4_grid = (81.0 / 16.0) * q_grid * (1.0 - 6.0 * q_grid)
    kurt_abs_grid = np.abs(k4_grid) / (k2_grid ** 2)

    min_q = float(np.min(q_grid))
    max_k4 = float(np.max(k4_grid))  # most close to 0 (least negative) at p = 1/4: -243/2048
    min_k4 = float(np.min(k4_grid))  # most negative at p = 1/2: -81/128 = -0.6328125
    min_abs_kurt = float(np.min(kurt_abs_grid))
    exact_neg_243_2048 = -243.0 / 2048.0

    # Accidental Gaussian zero outside [1/4, 2/3]: p = (1 - 1/sqrt(3))/2 ~ 0.2113248654
    p_gauss = 0.5 * (1.0 - 1.0 / math.sqrt(3.0))
    k4_at_gauss = (81.0 / 16.0) * p_gauss * (1.0 - p_gauss) * (1.0 - 6.0 * p_gauss * (1.0 - p_gauss))

    suite1_pass = bool(
        abs(min_q - 3.0 / 16.0) < 1e-15
        and min_q > (1.0 / 6.0)
        and abs(max_k4 - exact_neg_243_2048) < 1e-15
        and max_k4 < 0.0
        and abs(min_abs_kurt - (2.0 / 3.0)) < 1e-14
        and abs(k4_at_gauss) < 1e-15
    )

    # =========================================================================
    # Suite 2: Coherent Vortex N0^16 * N0^-16 = 1 Survival vs. N0^-4 Triviality
    # =========================================================================
    c_xi = 0.75
    p_test = 0.40
    k2_test = (9.0 / 4.0) * p_test * (1.0 - p_test)
    k4_test = (81.0 / 16.0) * p_test * (1.0 - p_test) * (1.0 - 6.0 * p_test * (1.0 - p_test))
    expected_coh_u4 = (c_xi ** 16) * abs(k4_test)
    floor_coh_u4 = (243.0 / 2048.0) * (c_xi ** 16)

    n0_list = [2, 4, 8, 16, 32, 64]
    max_coh_cancel_err = 0.0
    uncorr_u4_sweep = []
    for n0 in n0_list:
        coh_val = ((((c_xi * n0) ** 4) ** 4) / ((n0 ** 4) ** 4)) * abs(k4_test)
        max_coh_cancel_err = max(max_coh_cancel_err, abs(coh_val - expected_coh_u4))
        uncorr_kurt = abs(k4_test) / ((n0 ** 4) * (k2_test ** 2))
        uncorr_u4_sweep.append({"N0": n0, "N0_pow4": n0 ** 4, "uncorrelated_abs_kurtosis": uncorr_kurt})

    # Empirical Monte Carlo check at N0 = 4 (256 hypercubes): coherent vs independent Z_3 piercing
    n_mc = 40000
    # Coherent block flip (+1 with prob 1-p_test, -0.5 with prob p_test)
    x_coh = np.where(rng.random(n_mc) < p_test, -0.5, 1.0)
    x_coh_c = x_coh - np.mean(x_coh)
    emp_k4_coh = float(np.mean(x_coh_c ** 4) - 3.0 * (np.mean(x_coh_c ** 2) ** 2))
    # Uncorrelated average of 256 independent sub-cells
    x_ind = np.mean(np.where(rng.random((n_mc, 256)) < p_test, -0.5, 1.0), axis=1)
    x_ind_c = x_ind - np.mean(x_ind)
    emp_kurt_ind = abs(float(np.mean(x_ind_c ** 4) - 3.0 * (np.mean(x_ind_c ** 2) ** 2))) / (float(np.mean(x_ind_c ** 2)) ** 2)

    suite2_pass = bool(
        max_coh_cancel_err < 1e-15
        and expected_coh_u4 >= floor_coh_u4
        and uncorr_u4_sweep[-1]["uncorrelated_abs_kurtosis"] < 2.0e-7
        and emp_k4_coh < -0.10
        and emp_kurt_ind < 0.05
    )

    # =========================================================================
    # Suite 3: Toroidal Kerr Polar Nozzle Unlock & Heegaard pi^2 + pi^2 = 2*pi^2
    # =========================================================================
    a_spin = 0.85
    gamma = 2.0
    rho = 1.5
    K_eq = 1.65  # K_eq^2 = 2.7225 < gamma * rho = 3.0
    theta_grid = np.linspace(0.0, math.pi, 181)
    sigma_r0 = (a_spin ** 2) * (np.cos(theta_grid) ** 2)
    sigma_pole = float(sigma_r0[0])
    n_sq_theta = 1.0 - ((K_eq * (np.sin(theta_grid) ** 2)) ** 2) / (gamma * rho)
    n_sq_pole = float(n_sq_theta[0])
    n_sq_eq = float(n_sq_theta[90])

    # Numerical quadrature of S^3 solid-torus volumes: int_0^(pi/4) 4*pi^2 cos(eta) sin(eta) d_eta
    eta_in = np.linspace(0.0, 0.25 * math.pi, 10001)
    eta_out = np.linspace(0.25 * math.pi, 0.50 * math.pi, 10001)
    vol_inner_num = float(np.trapezoid(4.0 * (math.pi ** 2) * np.cos(eta_in) * np.sin(eta_in), eta_in))
    vol_outer_num = float(np.trapezoid(4.0 * (math.pi ** 2) * np.cos(eta_out) * np.sin(eta_out), eta_out))
    exact_pi_sq = math.pi ** 2

    suite3_pass = bool(
        abs(sigma_pole - (a_spin ** 2)) < 1e-15
        and abs(n_sq_pole - 1.0) < 1e-15
        and 0.0 < n_sq_eq < n_sq_pole
        and abs(vol_inner_num - exact_pi_sq) < 1e-7
        and abs(vol_outer_num - exact_pi_sq) < 1e-7
        and abs((vol_inner_num + vol_outer_num) - 2.0 * exact_pi_sq) < 2e-7
    )

    report = {
        "probe": "Probe 44: YM293 Premise D Z_3 Cumulant Survival, Toroidal Polar-Nozzle Unlock & Heegaard Space Partition",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (5-shell crossover polymer/piercing hypotheses remain explicit in Gate 5)"
        },
        "suite1_z3_fourth_cumulant_floor": {
            "min_p_one_minus_p": round(min_q, 8),
            "least_negative_k4_minus_243_div_2048": round(max_k4, 10),
            "most_negative_k4_at_half": round(min_k4, 10),
            "min_standardized_abs_kurtosis_2_div_3": round(min_abs_kurt, 10),
            "gaussian_zero_outside_window_p": round(p_gauss, 8),
            "pass": suite1_pass
        },
        "suite2_coherent_survival_vs_triviality": {
            "c_xi": c_xi,
            "coherent_u4_magnitude": round(expected_coh_u4, 10),
            "analytic_floor_243_2048_c_xi_16": round(floor_coh_u4, 10),
            "max_N0_16_cancellation_err": max_coh_cancel_err,
            "uncorrelated_N64_kurtosis": uncorr_u4_sweep[-1]["uncorrelated_abs_kurtosis"],
            "mc_coherent_k4": round(emp_k4_coh, 6),
            "mc_uncorrelated_256_kurtosis": round(emp_kurt_ind, 6),
            "pass": suite2_pass
        },
        "suite3_toroidal_nozzle_and_heegaard_s3": {
            "polar_throat_sigma_r0": round(sigma_pole, 6),
            "polar_lapse_sq": round(n_sq_pole, 6),
            "equatorial_lapse_sq": round(n_sq_eq, 6),
            "vol_inner_donut": round(vol_inner_num, 8),
            "vol_outer_donut": round(vol_outer_num, 8),
            "exact_pi_sq": round(exact_pi_sq, 8),
            "pass": suite3_pass
        },
        "all_checks_pass": bool(suite1_pass and suite2_pass and suite3_pass)
    }

    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym293_z3_cumulant_survival_and_interlocking_torus_nozzle.json")
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": report["probe"],
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "all_checks_pass": report["all_checks_pass"]
    }, indent=2))
    if not report["all_checks_pass"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
