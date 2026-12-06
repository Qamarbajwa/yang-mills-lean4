"""
Probe 528 (Phase 28B — Quartet XXV, Part 2):
Parameter-Free Global Lattice-Summed 4D Bogomol'nyi Topological Action Bound
S_B(Lambda, U) + S_E(Lambda, U) >= 2 |Q_Bog(Lambda, U)| & Global SD/ASD Duality
over all L^4 cells on 4D SU(3) Maximal-Tree Quotient U^{tree} across L in {8, 12, 16}.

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
    measure_phase28b_global_finset_sum_bogomolnyi_topological_bound_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5281),
        (8, 6.0, 5282),
        (12, 5.6, 5283),
        (12, 6.0, 5284),
        (16, 6.0, 5285),
        (16, 6.4, 5286),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase28b_global_finset_sum_bogomolnyi_topological_bound_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 528] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"S_B+S_E={res['s_b_global']+res['s_e_global']:.1f} Q_Bog={res['q_bog_global']:.1f} "
            f"margin={res['bogomolnyi_global_margin']:.1f} | sum={res['global_duality_sum_err']:.2e} "
            f"diff={res['global_duality_diff_err']:.2e} gi={res['global_q_bog_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} | pass={res['phase28b_verified']}",
            flush=True,
        )

    all_pass = all(r["phase28b_verified"] for r in rows)
    payload = {
        "probe": "probe_528_native_su3_4d_phase28b_global_finset_sum_bogomolnyi_topological_bound_audit",
        "phase": "28B (Quartet XXV, Part 2)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase28b_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_528_native_su3_4d_phase28b_global_finset_sum_bogomolnyi_topological_bound_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_528_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
