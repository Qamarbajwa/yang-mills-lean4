"""
Probe 544 (Phase 32B — Quartet XXIX, Part 2):
Dobrushin-Wu Conditional Variance Tensorization & Local Specification Coercivity
on Untruncated wilsonHaar4D / wilsonExpect4D across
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
    measure_phase32b_dobrushin_wu_conditional_variance_tensorization_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5441),
        (8, 6.0, 5442),
        (12, 5.6, 5443),
        (12, 6.0, 5444),
        (16, 6.0, 5445),
        (16, 6.4, 5446),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase32b_dobrushin_wu_conditional_variance_tensorization_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 544] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"Var={res['var_mu_global']:.4f}<=RHS={res['dobrushin_wu_rhs']:.4f} "
            f"k_dob={res['kappa_dob_emp']:.4f} decomp={res['product_boltzmann_decomp_err']:.2e} "
            f"sec={res['dobrushin_wu_section_err']:.2e} | pass={res['phase32b_verified']}",
            flush=True,
        )

    all_pass = all(r["phase32b_verified"] for r in rows)
    payload = {
        "probe": "probe_544_native_su3_4d_phase32b_dobrushin_wu_conditional_variance_tensorization_audit",
        "phase": "32B (Quartet XXIX, Part 2 — Dobrushin-Wu Variance Tensorization)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "flag1_intrinsic_mathlib_haar_bochner_equivalence_without_truncation": True,
            "flag2_uniform_L_crossover_analytic_transfer_gap_proved": False,
            "flag3_continuum_R4_wightman_mass_gap_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase32b_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_544_native_su3_4d_phase32b_dobrushin_wu_conditional_variance_tensorization_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_544_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
