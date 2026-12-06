"""
Probe 537 (Phase 30C — Quartet XXVII, Part 3):
Parameter-Free Four-Configuration Lebowitz-Percus Double-Difference Cumulant Identity,
4-Replica Parallelogram Conservation & Cross-Pairing Polarization over Finset (Site4D L)
across (L, beta) in {(8, 5.6), (8, 6.0), (12, 5.6), (12, 6.0), (16, 6.0), (16, 6.4)}.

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
    measure_phase30c_four_config_lebowitz_percus_double_difference_cumulant_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5371),
        (8, 6.0, 5372),
        (12, 5.6, 5373),
        (12, 6.0, 5374),
        (16, 6.0, 5375),
        (16, 6.4, 5376),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase30c_four_config_lebowitz_percus_double_difference_cumulant_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 537] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"Q-={res['q_minus_global']:.1f} Q+={res['q_plus_global']:.1f} "
            f"par={res['lebowitz_parallelogram_err']:.2e} pol={res['lebowitz_polarization_err']:.2e} "
            f"gi={res['four_replica_gauge_inv_err']:.2e} kmin={res['kappa_weyl_min']:.4f} | pass={res['phase30c_verified']}",
            flush=True,
        )

    all_pass = all(r["phase30c_verified"] for r in rows)
    payload = {
        "probe": "probe_537_native_su3_4d_phase30c_four_config_lebowitz_percus_cumulant_audit",
        "phase": "30C (Quartet XXVII, Part 3)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase30c_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_537_native_su3_4d_phase30c_four_config_lebowitz_percus_cumulant_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_537_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
