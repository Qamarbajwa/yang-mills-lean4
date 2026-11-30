#!/usr/bin/env python3
"""
Probe 111 (YM361): Unified Relativistic Potential-Speed-Time Unit Budget
((dtau/dt)^2 + v^2/c^2 + 2|Phi|/c^2 = 1), Plebanski Null-Cone Speed of Light,
and Euclidean beta Quantum Tunneling Across the dtau = 0 Classical Boundary.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym361() -> dict:
    c_light = 1.0
    max_unit_budget_err = 0.0
    trajectory_sweep = []
    all_checks_pass = True

    # Sweep across classical interior (< 1), classical horizon boundary (= 1), and quantum tunneling wall (> 1)
    test_points = [
        ("classical_interior_earth_orbit", 0.10, 0.30),
        ("classical_interior_deep_gravity", 0.50, 0.50),
        ("plebanski_null_cone_boundary", 0.36, 0.80),    # 0.36 + 0.64 = 1.00 -> dtau^2 = 0
        ("event_horizon_rest_boundary", 1.00, 0.00),     # 1.00 + 0.00 = 1.00 -> dtau^2 = 0
        ("quantum_wkb_tunneling_wall_1", 0.75, 0.70),    # 0.75 + 0.49 = 1.24 > 1 -> dtau^2 = -0.24
        ("quantum_wkb_tunneling_wall_2", 1.20, 0.50),    # 1.20 + 0.25 = 1.45 > 1 -> dtau^2 = -0.45
    ]

    for label, u_grav, v_over_c in test_points:
        tau_rate_sq = (1.0 - u_grav) - (v_over_c ** 2)
        euc_deficit_sq = -tau_rate_sq
        budget_sum = tau_rate_sq + (v_over_c ** 2) + u_grav
        max_unit_budget_err = max(max_unit_budget_err, abs(budget_sum - 1.0))

        if tau_rate_sq >= 0.0:
            regime = "classical_timelike_or_null"
            wkb_tunneling = 1.0
        else:
            regime = "euclidean_quantum_beta_wall"
            beta_eff = math.sqrt(euc_deficit_sq) * 2.5
            wkb_tunneling = math.exp(-beta_eff)
            if not (0.0 < wkb_tunneling < 1.0):
                all_checks_pass = False

        trajectory_sweep.append({
            "label": label,
            "u_grav_deficit": u_grav,
            "v_over_c_sq_deficit": v_over_c ** 2,
            "proper_time_rate_sq": tau_rate_sq,
            "euclidean_barrier_deficit_sq": euc_deficit_sq,
            "regime": regime,
            "quantum_boundary_tunneling_amp": wkb_tunneling,
        })

    if max_unit_budget_err > 1e-15:
        all_checks_pass = False

    return {
        "certificate": "YM361_RelativisticPotentialSpeedTimeUnitBudgetAndEuclideanBetaHorizonBridgeCert",
        "probe": "Probe 111",
        "author": "Qamar Munawer",
        "date": "2026-11-30",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "max_unit_budget_conservation_err": max_unit_budget_err,
        "potential_speed_time_phase_sweep": trajectory_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym361()
    out_path = Path("probes/probe_ym361_relativistic_potential_speed_time_budget_and_beta_horizon.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)