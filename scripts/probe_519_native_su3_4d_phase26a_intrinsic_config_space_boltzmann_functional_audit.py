"""
Probe 519 (Phase 26A — Quartet XXIII Kickoff):
Parameter-Free Intrinsic Plaquette Fluctuation Action S_int(U) = (delta_P(U))^2
& Intrinsic Quartic Cramer-Gibbs Boltzmann Functional W_4(U) in (0, 1] directly on
4D SU(3) Maximal-Tree Quotient U^{tree} across L in {8, 12, 16}.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import (
    measure_phase26a_intrinsic_config_space_plaquette_action_and_boltzmann_functional_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5191),
        (8, 6.0, 5192),
        (12, 5.6, 5193),
        (12, 6.0, 5194),
        (16, 6.0, 5195),
        (16, 6.4, 5196),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase26a_intrinsic_config_space_plaquette_action_and_boltzmann_functional_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 519] L={L:2d} beta={beta:.1f} | "
            f"S_int={res['s_int_mean']:.4f} W4={res['w4_mean']:.4f} W2={res['w2_mean']:.4f} | "
            f"viol={res['n_unit_interval_violations']} part_err={res['intrinsic_partition_err']:.2e} "
            f"gi_err={res['intrinsic_b4_gauge_inv_err']:.2e} kmin={res['kappa_weyl_min']:.4f} "
            f"bianchi={res['bianchi_leakage']:.2e} | pass={res['phase26a_verified']}"
        )

    all_pass = all(r["phase26a_verified"] for r in rows)
    payload = {
        "probe": "probe_519_native_su3_4d_phase26a_intrinsic_config_space_boltzmann_functional_audit",
        "phase": "26A (Quartet XXIII Kickoff)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase26a_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_519_native_su3_4d_phase26a_intrinsic_config_space_boltzmann_functional_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_519_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
