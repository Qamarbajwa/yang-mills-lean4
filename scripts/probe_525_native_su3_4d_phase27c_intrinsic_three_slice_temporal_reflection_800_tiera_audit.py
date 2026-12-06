"""
Probe 525 (Phase 27C — Quartet XXIV, Part 3 — Historic 800 Tier-A Landmark at 802 Tier A!):
Parameter-Free Intrinsic 3-Slice Temporal Reflection Operator, Discrete Kallen-Lehmann
Second-Difference Coercivity (Delta_t^2 P(U))^2 >= 0 & Even/Odd Parity Decomposition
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
    measure_phase27c_intrinsic_three_slice_temporal_reflection_and_800_tiera_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5251),
        (8, 6.0, 5252),
        (12, 5.6, 5253),
        (12, 6.0, 5254),
        (16, 6.0, 5255),
        (16, 6.4, 5256),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase27c_intrinsic_three_slice_temporal_reflection_and_800_tiera_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 525] L={L:2d} beta={beta:.1f} | "
            f"dt2_sq={res['dt2_sq_mean']:.4f} even2={res['p_even_sq_mean']:.4f} odd2={res['p_odd_sq_mean']:.4f} | "
            f"kl_viol={res['kl_second_diff_violations']} para={res['refl_parallelogram_err']:.2e} "
            f"diff={res['refl_diff_sq_err']:.2e} gi={res['temporal_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} bianchi={res['bianchi_leakage']:.2e} | pass={res['phase27c_verified']}",
            flush=True,
        )

    all_pass = all(r["phase27c_verified"] for r in rows)
    payload = {
        "probe": "probe_525_native_su3_4d_phase27c_intrinsic_three_slice_temporal_reflection_800_tiera_audit",
        "phase": "27C (Quartet XXIV, Part 3 — Historic 800 Tier-A Landmark at 802 Tier A)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase27c_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_525_native_su3_4d_phase27c_intrinsic_three_slice_temporal_reflection_800_tiera_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_525_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
