"""
Probe 545 (Phase 32C — Quartet XXIX, Part 3 — Historic 900 Tier-A Landmark at 902 Tier A!):
24-Neighbor 4D Hypercubic Dobrushin-Poincare 3-Plane Variance Tensorization &
3-Fold Iterated Fubini-Haar Cyclic Binet-Cauchy OS Gram Positivity on Untruncated
wilsonHaar4D / wilsonExpect4D across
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
    measure_phase32c_dobrushin_poincare_24_neighbor_900tiera_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5451),
        (8, 6.0, 5452),
        (12, 5.6, 5453),
        (12, 6.0, 5454),
        (16, 6.0, 5455),
        (16, 6.4, 5456),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase32c_dobrushin_poincare_24_neighbor_900tiera_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 545] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"res24={res['e_iter_24nbr_poincare_reserve']:.2f} cyc3={res['e_iter3_cyclic_binet_cauchy']:.4f} "
            f"id_err={res['poincare_24nbr_identity_err']:.2e} sec={res['poincare_24nbr_section_err']:.2e} "
            f"| pass={res['phase32c_900tiera_verified']}",
            flush=True,
        )

    all_pass = all(r["phase32c_900tiera_verified"] for r in rows)
    payload = {
        "probe": "probe_545_native_su3_4d_phase32c_dobrushin_poincare_24_neighbor_900tiera_audit",
        "phase": "32C (Quartet XXIX, Part 3 — Historic 900 Tier-A Landmark at 902 Tier A)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "flag1_intrinsic_mathlib_haar_bochner_equivalence_without_truncation": True,
            "flag2_uniform_L_crossover_analytic_transfer_gap_proved": False,
            "flag3_continuum_R4_wightman_mass_gap_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase32c_900tiera_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_545_native_su3_4d_phase32c_dobrushin_poincare_24_neighbor_900tiera_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_545_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
