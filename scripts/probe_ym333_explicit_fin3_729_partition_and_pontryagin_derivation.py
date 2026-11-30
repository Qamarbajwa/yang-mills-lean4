#!/usr/bin/env python3
"""
Probe 83 (YM333): Explicit Fin 3 and Fin 3 x Fin 3 Six-Plane 729-Sector Partition Sum,
Dual-Plane Linking Sum 6*w^2, Exact 729-State Enumeration, and Pontryagin Piercing Derivation.
"""

from __future__ import annotations

import itertools
import json
import math
from pathlib import Path


def z3_weight(w: float, k: int) -> float:
    return 1.0 if k == 0 else w


def z3_phase_re(k1: int, k2: int) -> float:
    return 1.0 if (k1 * k2) % 3 == 0 else -0.5


def run_probe_ym333() -> dict:
    w_grid = [0.0, 0.1, 1.0 / 3.0, 0.5, 0.75, 1.0]

    max_one_plane_err = 0.0
    max_dual_plane_err = 0.0
    max_six_plane_729_err = 0.0
    max_dual_link_err = 0.0
    max_piercing_match_err = 0.0

    # Exact 729-state enumeration in F_3^6
    all_729_states = list(itertools.product([0, 1, 2], repeat=6))
    assert len(all_729_states) == 729

    for w in w_grid:
        z_one = sum(z3_weight(w, k) for k in range(3))
        max_one_plane_err = max(max_one_plane_err, abs(z_one - (1.0 + 2.0 * w)))

        z_dual = sum(
            z3_weight(w, k1) * z3_weight(w, k2)
            for k1 in range(3)
            for k2 in range(3)
        )
        max_dual_plane_err = max(max_dual_plane_err, abs(z_dual - (1.0 + 2.0 * w) ** 2))

        z_dual_link = sum(
            z3_weight(w, k1) * z3_weight(w, k2) * (1.0 - z3_phase_re(k1, k2))
            for k1 in range(3)
            for k2 in range(3)
        )
        max_dual_link_err = max(max_dual_link_err, abs(z_dual_link - 6.0 * (w ** 2)))

        # Full 729-state enumeration of Z(w) and Q_P != 0 (mod 3) piercing probability
        z_729 = 0.0
        pierced_weight_729 = 0.0
        for k0, k1, k2, k3, k4, k5 in all_729_states:
            wt = (
                z3_weight(w, k0)
                * z3_weight(w, k1)
                * z3_weight(w, k2)
                * z3_weight(w, k3)
                * z3_weight(w, k4)
                * z3_weight(w, k5)
            )
            z_729 += wt
            q_p = (k0 * k1 + k2 * k3 + k4 * k5) % 3
            if q_p != 0:
                pierced_weight_729 += wt

        max_six_plane_729_err = max(max_six_plane_729_err, abs(z_729 - (1.0 + 2.0 * w) ** 6))
        max_six_plane_729_err = max(max_six_plane_729_err, abs(z_729 - z_dual ** 3))

        p_enum = pierced_weight_729 / z_729
        p_formula = (2.0 / 3.0) * (1.0 - (1.0 - (6.0 * (w ** 2)) / ((1.0 + 2.0 * w) ** 2)) ** 3)
        max_piercing_match_err = max(max_piercing_match_err, abs(p_enum - p_formula))

    # Specific counts at w = 1
    z_at_1 = sum(
        z3_weight(1.0, k0) * z3_weight(1.0, k1) * z3_weight(1.0, k2)
        * z3_weight(1.0, k3) * z3_weight(1.0, k4) * z3_weight(1.0, k5)
        for k0, k1, k2, k3, k4, k5 in all_729_states
    )
    pierced_count_at_1 = sum(
        1 for (k0, k1, k2, k3, k4, k5) in all_729_states
        if (k0 * k1 + k2 * k3 + k4 * k5) % 3 != 0
    )

    all_checks_pass = (
        len(all_729_states) == 729
        and abs(z_at_1 - 729.0) < 1e-12
        and pierced_count_at_1 == 468
        and max_one_plane_err < 1e-13
        and max_dual_plane_err < 1e-13
        and max_six_plane_729_err < 1e-11
        and max_dual_link_err < 1e-13
        and max_piercing_match_err < 1e-13
    )

    return {
        "certificate": "YM333_ExplicitFin3SixPlane729PartitionFunctionAndPontryaginPiercingDerivationCert",
        "probe": "Probe 83",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "sector_count": len(all_729_states),
        "z_six_plane_at_1": z_at_1,
        "pierced_sector_count_at_1": pierced_count_at_1,
        "piercing_prob_at_1": pierced_count_at_1 / 729.0,
        "exact_52_over_81": 52.0 / 81.0,
        "max_one_plane_err": max_one_plane_err,
        "max_dual_plane_err": max_dual_plane_err,
        "max_six_plane_729_err": max_six_plane_729_err,
        "max_dual_link_6w2_err": max_dual_link_err,
        "max_729_enum_vs_formula_err": max_piercing_match_err,
    }


if __name__ == "__main__":
    result = run_probe_ym333()
    out_path = Path("probes/probe_ym333_explicit_fin3_729_partition_and_pontryagin_derivation.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
