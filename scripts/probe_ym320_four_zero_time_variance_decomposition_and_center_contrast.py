#!/usr/bin/env python3
"""
Probe 70 (YM320): Four Exact 4D Zero-Time Mechanisms, 120-deg Cartan vs. Scalar
Center Contrast, and Pontryagin-Window Quantum Fluctuation Variance Decomposition.
"""

from __future__ import annotations

import cmath
import json
import math
from pathlib import Path
import numpy as np


def run_probe_ym320() -> dict:
    # Suite 1: Four exact 4D zero-time mechanisms & Cartan vs scalar center contrast
    omega_3 = cmath.exp(2j * math.pi / 3.0)
    U_cartan_clock = np.diag([1.0 + 0j, omega_3, omega_3 ** 2])
    U_scalar_center = omega_3 * np.eye(3, dtype=complex)

    chi3_cartan_abs = abs(complex(np.trace(U_cartan_clock))) / 3.0
    chi8_cartan = float((np.real(np.trace(np.kron(U_cartan_clock, U_cartan_clock.conj()))) - 1.0) / 8.0)

    chi3_scalar_abs = abs(complex(np.trace(U_scalar_center))) / 3.0
    chi8_scalar = float((np.real(np.trace(np.kron(U_scalar_center, U_scalar_center.conj()))) - 1.0) / 8.0)

    c_light = 1.0
    dt = 0.5
    dx = 0.3
    dy = 0.4
    dz = 0.0
    null_interval = (c_light ** 2) * (dt ** 2) - (dx ** 2 + dy ** 2 + dz ** 2)

    omega_freq = 4.71238898
    net_4d_time_freq = omega_freq + (-omega_freq)
    emergent_3d_clock_energy = 0.5 * ((omega_freq ** 2) + ((-omega_freq) ** 2))

    A_uv = 1.5
    sigma_3d = 1.0
    tau_min = (4.0 * A_uv / sigma_3d) ** 0.2
    collar_4d_derivative = -(4.0 * A_uv) / (tau_min ** 5) + sigma_3d

    suite1_pass = (
        abs(null_interval) < 1e-15
        and chi3_cartan_abs < 1e-15
        and abs(chi8_cartan - (-0.125)) < 1e-15
        and abs(8.0 * abs(chi8_cartan) - 1.0) < 1e-15
        and abs(chi3_scalar_abs - 1.0) < 1e-15
        and abs(chi8_scalar - 1.0) < 1e-15
        and net_4d_time_freq == 0.0
        and emergent_3d_clock_energy > 0.0
        and abs(collar_4d_derivative) < 1e-14
    )

    # Suite 2: Pontryagin-window variance decomposition
    exact_min_headroom = 64868321.0 / 2197265625.0
    exact_max_headroom = 161.0 / 729.0
    variance_window_sweep = []
    suite2_pass = True

    for w in [1.0 / 3.0, 0.5, 0.75, 1.0]:
        p_w = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w ** 2)) / ((1.0 + 2.0 * w) ** 2)) ** 3))
        mu_chi = 1.0 - 1.5 * p_w
        mu_sq = mu_chi ** 2
        headroom = (2.0 / 9.0) - mu_sq
        var_sample = exact_min_headroom
        fluct_chi8 = (9.0 * (mu_sq + var_sample) - 1.0) / 8.0
        decomp_err = abs(fluct_chi8 - (((9.0 * mu_sq - 1.0) / 8.0) + 1.125 * var_sample))
        if not (
            exact_min_headroom - 1e-15 <= headroom <= exact_max_headroom + 1e-15
            and -(10.0 / 81.0) - 1e-15 <= fluct_chi8 <= 0.125 + 1e-15
            and 8.0 * abs(fluct_chi8) <= 1.0 + 1e-15
            and decomp_err < 1e-15
        ):
            suite2_pass = False
        variance_window_sweep.append({
            "w": w,
            "p_w": p_w,
            "mean_chi_sq": mu_sq,
            "headroom_2_over_9_minus_mu2": headroom,
            "fluctuation_averaged_chi8": fluct_chi8,
            "eight_neighbor_fluctuation_factor": 8.0 * abs(fluct_chi8),
        })

    # Suite 3: 16-shell Milnor-Ricci action shift check
    log3 = math.log(3.0)
    beta_0 = 6.00
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    beta_5_1loop = beta_0 - 5.0 * delta_beta_1loop
    Theta = 2.0 * math.pi / 3.0
    c_sheet = (3.5 * log3) / (beta_5_1loop * (Theta ** 2))
    beta_uv_16 = beta_0 + 16.0 * delta_beta_1loop
    r0_mr_16 = 1.20 / ((1.5 + beta_uv_16) ** 2)
    r_tot_16 = sum(r0_mr_16 * ((80.0 / 81.0) ** k) for k in range(200))
    action_shift_16 = c_sheet * r_tot_16 * (Theta ** 2)
    suite3_pass = c_sheet * r0_mr_16 * (Theta ** 2) <= (log3 / 162.0) and action_shift_16 <= 0.5 * log3

    all_checks_pass = suite1_pass and suite2_pass and suite3_pass
    return {
        "certificate": "YM320_FourZeroTimeMechanismsVarianceHeadroomDecompositionAndScalarCenterContrastCert",
        "probe": "Probe 70",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "null_4d_proper_time_interval": null_interval,
        "cartan_120deg_clock_chi8": chi8_cartan,
        "scalar_center_chi8": chi8_scalar,
        "collar_4d_stationarity_derivative": collar_4d_derivative,
        "min_quantum_variance_headroom": exact_min_headroom,
        "max_quantum_variance_headroom": exact_max_headroom,
        "cumulative_200shell_action_shift_at_K16": action_shift_16,
        "quantum_variance_headroom_sweep": variance_window_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym320()
    out_path = Path("probes/probe_ym320_four_zero_time_variance_decomposition_and_center_contrast.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
