"""
Probe 524 (Phase 27B — Quartet XXIV, Part 2):
Parameter-Free Intrinsic 4D Bogomol'nyi Topological Action Inequality
S_B(U) + S_E(U) >= 2 |Q_Bog(U)| & Self-Dual / Anti-Self-Dual Decomposition
on 4D SU(3) Maximal-Tree Quotient U^{tree} across L in {8, 12, 16}.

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
    measure_phase27b_intrinsic_bogomolnyi_self_dual_topological_action_bound_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5241),
        (8, 6.0, 5242),
        (12, 5.6, 5243),
        (12, 6.0, 5244),
        (16, 6.0, 5245),
        (16, 6.4, 5246),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase27b_intrinsic_bogomolnyi_self_dual_topological_action_bound_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 524] L={L:2d} beta={beta:.1f} | "
            f"S_B={res['s_b_mean']:.4f} S_E={res['s_e_mean']:.4f} Q_Bog={res['q_bog_mean']:.4f} | "
            f"viol={res['bogomolnyi_violation_count']} sum_err={res['sd_asd_sum_err']:.2e} "
            f"diff_err={res['sd_asd_diff_err']:.2e} gi={res['q_bog_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} bianchi={res['bianchi_leakage']:.2e} | pass={res['phase27b_verified']}",
            flush=True,
        )

    all_pass = all(r["phase27b_verified"] for r in rows)
    payload = {
        "probe": "probe_524_native_su3_4d_phase27b_intrinsic_bogomolnyi_self_dual_topological_bound_audit",
        "phase": "27B (Quartet XXIV, Part 2)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase27b_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_524_native_su3_4d_phase27b_intrinsic_bogomolnyi_self_dual_topological_bound_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_524_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
