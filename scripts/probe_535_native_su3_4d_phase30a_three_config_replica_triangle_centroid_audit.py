"""
Probe 535 (Phase 30A — Quartet XXVII Kickoff):
Parameter-Free Three-Replica Quadratic Triangle Metric Coercivity & Cyclic 3-Replica
Centroid Variance Identity over Finset (Site4D L) across
(L, beta) in {(8, 5.6), (8, 6.0), (12, 5.6), (12, 6.0), (16, 6.0), (16, 6.4)}.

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
    measure_phase30a_three_config_replica_triangle_and_centroid_variance_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5351),
        (8, 6.0, 5352),
        (12, 5.6, 5353),
        (12, 6.0, 5354),
        (16, 6.0, 5355),
        (16, 6.4, 5356),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase30a_three_config_replica_triangle_and_centroid_variance_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=6, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 535] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"tri={res['triangle_coercivity_val']:.1f} tri_err={res['triangle_identity_err']:.2e} "
            f"cent_err={res['centroid_identity_err']:.2e} gi={res['three_replica_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} | pass={res['phase30a_verified']}",
            flush=True,
        )

    all_pass = all(r["phase30a_verified"] for r in rows)
    payload = {
        "probe": "probe_535_native_su3_4d_phase30a_three_config_replica_triangle_centroid_audit",
        "phase": "30A (Quartet XXVII Kickoff)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase30a_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_535_native_su3_4d_phase30a_three_config_replica_triangle_centroid_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_535_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
