#!/usr/bin/env python3
"""
Probe 704 (0-RNG deterministic) — v4 Silicon-Photonics Physics Verification:
  1. Shot-noise optical power wall: 6->8, 8->12, 8->16 bits (exact 65,536x check).
  2. Silicon thermo-optic drift (`dn/dT = 1.86e-4 K^-1`): phase drift & MRR shift (pm/K).
  3. MRR Broadcast-and-Weight bank thermal stability:
       PID locked (dT = 0.00, 0.01 C) vs unlocked (dT = 0.10, 0.50, 1.00 C).
  4. Impact on D4 Yang-Mills resolvent (L=6, N=648, beta=0.075, chi=10) via
     exact Orthomin(1) residual loop using thermally drifted MRR weights.

Author: Qamar Munawer (ai is being used as a tool.)
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np

from prism_photonic_unit import (
    MRRWeightBank,
    mrr_resonance_shift_pm,
    neumann_preconditioner,
    shot_noise_power_ratio,
    silicon_thermo_optic_phase_drift_rad,
)
from probe_701_prism_photonic_unit_conversion_benchmark import build_d4_site_adjacency


def main() -> None:
    # 1. Shot-noise power scaling law
    p_6_8 = shot_noise_power_ratio(6, 8)
    p_8_12 = shot_noise_power_ratio(8, 12)
    p_8_16 = shot_noise_power_ratio(8, 16)
    assert p_6_8 == 16.0 and p_8_12 == 256.0 and p_8_16 == 65536.0

    # 2. Silicon thermo-optic drift at 1550 nm
    shift_1k = mrr_resonance_shift_pm(1.0)
    phase_1k_100um = silicon_thermo_optic_phase_drift_rad(1.0, length_um=100.0)
    assert 70.0 <= shift_1k <= 100.0, f"Unexpected shift: {shift_1k}"

    # 3. MRR weight bank sweep on D4 order-2 preconditioner (L=6, N=648, beta=0.075)
    adj = build_d4_site_adjacency(6)
    n = adj.shape[0]
    M_sys = np.eye(n) - (12.0 * 0.075) * adj
    b_src = np.zeros(n, dtype=np.float64)
    b_src[0] = 1.0
    ref_x = np.linalg.solve(M_sys, b_src)
    M_pre = neumann_preconditioner(M_sys, order=2)

    mrr_sweep = []
    for dt_c in (0.0, 0.01, 0.10, 0.50, 1.00):
        bank = MRRWeightBank.from_weights(M_pre, fwhm_pm=150.0, delta_t_c=dt_c, bits=6)
        # Measure contraction spectral radius proxy & run 25-step fixed-point residual check
        x = np.zeros(n, dtype=np.float64)
        b_norm = float(np.linalg.norm(b_src))
        for _ in range(25):
            r = b_src - M_sys @ x
            x = x + bank.matvec(r)
        rel_res = float(np.linalg.norm(b_src - M_sys @ x)) / b_norm
        rel_err = float(np.linalg.norm(x - ref_x) / np.linalg.norm(ref_x))
        mrr_sweep.append({
            "delta_t_c": dt_c,
            "shift_pm": round(bank.wavelength_shift_pm, 3),
            "max_weight_err": round(bank.max_weight_err, 5),
            "rms_weight_err": round(bank.rms_weight_err, 6),
            "res_after_25_fp": rel_res,
            "err_after_25_fp": rel_err,
            "stable_25_fp": bool(rel_res < 0.1),
        })

    # Verify PID lock (0.01 C) stays strictly stable and far tighter than 1.0 C unlocked!
    all_pass = (
        p_8_16 == 65536.0
        and 70.0 <= shift_1k <= 100.0
        and mrr_sweep[1]["stable_25_fp"]
        and mrr_sweep[1]["rms_weight_err"] < 0.02 * mrr_sweep[4]["rms_weight_err"]
    )

    report = {
        "probe": "probe_704_silicon_photonics_thermo_mrr_v4",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_used": 0,
        "shot_noise_power_ratios": {"6_to_8": p_6_8, "8_to_12": p_8_12, "8_to_16": p_8_16},
        "thermo_optic_1550nm": {
            "mrr_shift_pm_per_K": round(shift_1k, 4),
            "wg_100um_phase_rad_per_K": round(phase_1k_100um, 5),
        },
        "mrr_thermal_sweep_d4_beta_075": mrr_sweep,
        "ALL_PASS": bool(all_pass),
    }
    out = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\probe_704_silicon_photonics_thermo_mrr_v4.json")
    raw = json.dumps(report, indent=2) + "\n"
    out.write_text(raw, encoding="utf-8")
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    print(f"WROTE {out.name} | SHA256={sha} | ALL_PASS={all_pass}")
    print(f"Shot-noise ratios: 6->8 = {p_6_8:.0f}x | 8->12 = {p_8_12:.0f}x | 8->16 = {p_8_16:.0f}x")
    print(f"Silicon 1550 nm thermo-optic: {shift_1k:.2f} pm/K | {phase_1k_100um:.4f} rad/K per 100 um")
    print("=== MRR WEIGHT BANK THERMAL SWEEP (D4 L=6, beta=0.075, 6-bit, 25 FP steps) ===")
    for r in mrr_sweep:
        print(f"  dT={r['delta_t_c']:4.2f} C | shift={r['shift_pm']:6.2f} pm | rms_w_err={r['rms_weight_err']:.5f} | res25={r['res_after_25_fp']:.3e} | stable={r['stable_25_fp']}")


if __name__ == "__main__":
    main()
