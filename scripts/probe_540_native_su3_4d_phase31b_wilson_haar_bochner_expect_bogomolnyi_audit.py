"""
Probe 540 (Phase 31B — Quartet XXVIII, Part 2):
Intrinsic wilsonHaar4D Bochner-Integral & wilsonExpect4D Coercivity for Global
4D Bogomol'nyi Self-Dual Topological Action Bounds on GaugeField4D L (SUNGroup 3)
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
    measure_phase31b_wilson_haar_bochner_expect_bogomolnyi_coercivity_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5401),
        (8, 6.0, 5402),
        (12, 5.6, 5403),
        (12, 6.0, 5404),
        (16, 6.0, 5405),
        (16, 6.4, 5406),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase31b_wilson_haar_bochner_expect_bogomolnyi_coercivity_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 540] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"E[SD]={res['e_haar_s_sd']:.1f} E[ASD]={res['e_haar_s_asd']:.1f} "
            f"dsum={res['bogomolnyi_duality_sum_err']:.2e} ddiff={res['bogomolnyi_duality_diff_err']:.2e} "
            f"gi={res['bogomolnyi_integrand_gauge_inv_err']:.2e} kmin={res['kappa_weyl_min']:.4f} | pass={res['phase31b_verified']}",
            flush=True,
        )

    all_pass = all(r["phase31b_verified"] for r in rows)
    payload = {
        "probe": "probe_540_native_su3_4d_phase31b_wilson_haar_bochner_expect_bogomolnyi_audit",
        "phase": "31B (Quartet XXVIII, Part 2)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase31b_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_540_native_su3_4d_phase31b_wilson_haar_bochner_expect_bogomolnyi_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_540_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
