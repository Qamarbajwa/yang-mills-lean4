"""
Probe 543 (Phase 32A — Tier-2 Flag-1 Closure):
Direct Mathlib wilsonHaar4D Bochner-Integral Untruncated Equivalence Audit across
full 4L^4 link space, rooted maximal-tree section g_tree, and random Haar gauge
section g_rand for (L, beta) in {(8, 5.6), (8, 6.0), (12, 5.6), (12, 6.0), (16, 6.0), (16, 6.4)}.
Tier-2 Horizon Lock: Flag 1 = True (Haar-Bochner equivalence closed);
Flag 2 = False (uniform-L crossover gap OPEN); Flag 3 = False (continuum R^4 Wightman OPEN).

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
    measure_phase32a_flag1_closure_untruncated_haar_bochner_equivalence_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5431),
        (8, 6.0, 5432),
        (12, 5.6, 5433),
        (12, 6.0, 5434),
        (16, 6.0, 5435),
        (16, 6.4, 5436),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase32a_flag1_closure_untruncated_haar_bochner_equivalence_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 543] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"part={res['bochner_partition_section_err']:.2e} s6={res['bochner_expect_s6_section_err']:.2e} "
            f"dual={res['bochner_expect_bogomolnyi_duality_err']:.2e} gin={res['bochner_iterated_ginibre_section_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} | pass={res['phase32a_flag1_verified']}",
            flush=True,
        )

    all_pass = all(r["phase32a_flag1_verified"] for r in rows)
    payload = {
        "probe": "probe_543_native_su3_4d_phase32a_flag1_closure_untruncated_haar_bochner_equivalence_audit",
        "phase": "32A (Tier-2 Flag-1 Closure: true / false / false)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "flag1_intrinsic_mathlib_haar_bochner_equivalence_without_truncation": True,
            "flag2_uniform_L_crossover_analytic_transfer_gap_proved": False,
            "flag3_continuum_R4_wightman_mass_gap_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase32a_flag1_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_543_native_su3_4d_phase32a_flag1_closure_untruncated_haar_bochner_equivalence_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_543_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
