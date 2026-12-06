"""
Probe 533 (Phase 29C — Quartet XXVI, Part 3):
Parameter-Free Two-Configuration Replica Bogomol'nyi Relative Topological Action Bound
& Global Replica 3-Plane Glueball Distance Lagrange-Gram over all L^4 cells on
4D SU(3) across L in {8, 12, 16}.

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
    measure_phase29c_two_config_replica_bogomolnyi_and_glueball_distance_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5331),
        (8, 6.0, 5332),
        (12, 5.6, 5333),
        (12, 6.0, 5334),
        (16, 6.0, 5335),
        (16, 6.4, 5336),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase29c_two_config_replica_bogomolnyi_and_glueball_distance_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 533] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"dS_B={res['delta_s_b_global']:.1f} dS_E={res['delta_s_e_global']:.1f} "
            f"margin={res['rel_bogomolnyi_margin']:.1f} gram={res['rel_lagrange_gram_err']:.2e} "
            f"gi={res['rel_gauge_inv_err']:.2e} kmin={res['kappa_weyl_min']:.4f} | pass={res['phase29c_verified']}",
            flush=True,
        )

    all_pass = all(r["phase29c_verified"] for r in rows)
    payload = {
        "probe": "probe_533_native_su3_4d_phase29c_two_config_replica_bogomolnyi_glueball_distance_audit",
        "phase": "29C (Quartet XXVI, Part 3)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase29c_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_533_native_su3_4d_phase29c_two_config_replica_bogomolnyi_glueball_distance_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_533_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
