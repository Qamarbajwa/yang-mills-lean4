"""
Probe 536 (Phase 30B — Quartet XXVII, Part 2):
Parameter-Free Three-Replica Cyclic Binet-Cauchy Osterwalder-Schrader Gram Positivity &
Wedge Sub-Dominance over Finset (Site4D L) across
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
    measure_phase30b_three_config_replica_cyclic_binet_cauchy_os_gram_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5361),
        (8, 6.0, 5362),
        (12, 5.6, 5363),
        (12, 6.0, 5364),
        (16, 6.0, 5365),
        (16, 6.4, 5366),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase30b_three_config_replica_cyclic_binet_cauchy_os_gram_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 536] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"G3={res['g3_gram_sum']:.1f} bc_err={res['cyclic_binet_cauchy_err']:.2e} "
            f"viol={res['n_gram_violations']} gi={res['cyclic_bc_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} | pass={res['phase30b_verified']}",
            flush=True,
        )

    all_pass = all(r["phase30b_verified"] for r in rows)
    payload = {
        "probe": "probe_536_native_su3_4d_phase30b_three_config_replica_cyclic_binet_cauchy_audit",
        "phase": "30B (Quartet XXVII, Part 2)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase30b_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_536_native_su3_4d_phase30b_three_config_replica_cyclic_binet_cauchy_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_536_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
