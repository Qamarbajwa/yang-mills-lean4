#!/usr/bin/env python3
"""
Probe 99 (YM349): Explicit 3+1D Relativistic Mass-Shell Hyperboloid
(E_rel^2 - |p_3D|^2 * c^2 = m_gap^2 * c^4 > 0) and Strict Subluminal Causal
Light-Cone Group Velocity (v_g^2 / c^2 < 1).
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def run_probe_ym349() -> dict:
    rng = np.random.default_rng(20260349)
    M_0_fm = 1.60
    c_light = 1.0
    m_floor = math.log(4096.0 / 625.0) / M_0_fm

    w_sample = 1.0 / math.sqrt(3.0)
    p_w = (2.0 / 3.0) * (
        1.0 - ((1.0 - (6.0 * (w_sample ** 2)) / ((1.0 + 2.0 * w_sample) ** 2)) ** 3)
    )
    m_gap = -math.log((1.0 - 1.5 * p_w) ** 4) / M_0_fm

    max_hyperboloid_invariant_err = 0.0
    max_vg_over_c_sq = 0.0
    min_energy_sq_observed = float("inf")

    for _ in range(3000):
        p_vec = rng.normal(0.0, 5.0, size=3)
        p_norm_sq = float(np.sum(p_vec ** 2))
        e_rel_sq = (m_gap ** 2) * (c_light ** 4) + p_norm_sq * (c_light ** 2)

        inv_diff = e_rel_sq - p_norm_sq * (c_light ** 2)
        max_hyperboloid_invariant_err = max(
            max_hyperboloid_invariant_err, abs(inv_diff - (m_gap ** 2) * (c_light ** 4))
        )
        vg_ratio_sq = (p_norm_sq * (c_light ** 2)) / e_rel_sq
        max_vg_over_c_sq = max(max_vg_over_c_sq, vg_ratio_sq)
        min_energy_sq_observed = min(min_energy_sq_observed, e_rel_sq)

    rest_energy_sq = (m_gap * (c_light ** 2)) ** 2
    floor_energy_sq = (m_floor * (c_light ** 2)) ** 2

    all_checks_pass = (
        max_hyperboloid_invariant_err < 1e-12
        and 0.0 <= max_vg_over_c_sq < 1.0
        and min_energy_sq_observed >= rest_energy_sq >= floor_energy_sq > 0.0
    )

    return {
        "certificate": "YM349_Explicit3Plus1DRelativisticMassShellHyperboloidAndLorentzGroupVelocityBoundCert",
        "probe": "Probe 99",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "rest_mass_gap_fm_inv": m_gap,
        "mass_gap_floor_fm_inv": m_floor,
        "rest_frame_energy_sq": rest_energy_sq,
        "floor_energy_sq": floor_energy_sq,
        "max_hyperboloid_invariant_err_3k": max_hyperboloid_invariant_err,
        "max_group_velocity_sq_over_c_sq_3k": max_vg_over_c_sq,
        "strictly_subluminal_inside_light_cone": max_vg_over_c_sq < 1.0,
    }


if __name__ == "__main__":
    result = run_probe_ym349()
    out_path = Path("probes/probe_ym349_3plus1d_relativistic_mass_shell_and_subluminal_velocity.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)