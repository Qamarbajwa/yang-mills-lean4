"""
Probe 541 (Phase 31C — Quartet XXVIII, Part 3):
Intrinsic wilsonHaar4D Bochner-Integral & wilsonExpect4D Coercivity for Global
3-Plane Glueball Lagrange-Gram Orthogonality & Product-Gibbs Ginibre Replica Variance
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
    measure_phase31c_wilson_haar_bochner_expect_glueball_and_product_replica_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5411),
        (8, 6.0, 5412),
        (12, 5.6, 5413),
        (12, 6.0, 5414),
        (16, 6.0, 5415),
        (16, 6.4, 5416),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase31c_wilson_haar_bochner_expect_glueball_and_product_replica_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 541] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"E[O0++]={res['e_haar_o0pp_sq']:.1f} gram={res['bochner_glueball_gram_err']:.2e} "
            f"Vw={res['product_gibbs_v_rep_weighted']:.1f} gi={res['product_gibbs_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} | pass={res['phase31c_verified']}",
            flush=True,
        )

    all_pass = all(r["phase31c_verified"] for r in rows)
    payload = {
        "probe": "probe_541_native_su3_4d_phase31c_wilson_haar_bochner_glueball_product_replica_audit",
        "phase": "31C (Quartet XXVIII, Part 3)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase31c_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_541_native_su3_4d_phase31c_wilson_haar_bochner_glueball_product_replica_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_541_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
