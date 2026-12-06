"""
Probe 539 (Phase 31A — Quartet XXVIII Kickoff):
Intrinsic wilsonHaar4D Bochner-Integral & wilsonExpect4D Coercivity for Global
Finset.sum 6-Plane Wilson Action on GaugeField4D L (SUNGroup 3) across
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
    measure_phase31a_wilson_haar_bochner_expect_six_plane_coercivity_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5391),
        (8, 6.0, 5392),
        (12, 5.6, 5393),
        (12, 6.0, 5394),
        (16, 6.0, 5395),
        (16, 6.4, 5396),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase31a_wilson_haar_bochner_expect_six_plane_coercivity_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 539] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"E[S6]={res['e_haar_s_6']:.1f} lin={res['bochner_linearity_err']:.2e} "
            f"par={res['boltzmann_parallelogram_err']:.2e} gi={res['integrand_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} | pass={res['phase31a_verified']}",
            flush=True,
        )

    all_pass = all(r["phase31a_verified"] for r in rows)
    payload = {
        "probe": "probe_539_native_su3_4d_phase31a_wilson_haar_bochner_expect_six_plane_audit",
        "phase": "31A (Quartet XXVIII Kickoff)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase31a_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_539_native_su3_4d_phase31a_wilson_haar_bochner_expect_six_plane_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_539_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
