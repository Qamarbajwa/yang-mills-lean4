"""
Probe 521 (Phase 26C — Quartet XXIII, Part 3):
Parameter-Free Intrinsic Three-Plane Spatial Lagrange-Gram Orthogonal Decomposition
(0++ breathing trace vs. 2++ quadrupole shear) & 4th-Moment Variance-Excess Coercivity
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
    measure_phase26c_intrinsic_three_plane_glueball_orthogonality_and_quartic_moment_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5211),
        (8, 6.0, 5212),
        (12, 5.6, 5213),
        (12, 6.0, 5214),
        (16, 6.0, 5215),
        (16, 6.4, 5216),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase26c_intrinsic_three_plane_glueball_orthogonality_and_quartic_moment_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 521] L={L:2d} beta={beta:.1f} | "
            f"O0pp2={res['o0pp_sq_mean']:.4f} Q1_2={res['q1_sq_mean']:.4f} Q2_2={res['q2_sq_mean']:.4f} | "
            f"gram_err={res['lagrange_gram_3plane_err']:.2e} m4_viol={res['n_fourth_moment_violations']} "
            f"gi={res['ops_gauge_inv_err']:.2e} kmin={res['kappa_weyl_min']:.4f} "
            f"bianchi={res['bianchi_leakage']:.2e} | pass={res['phase26c_verified']}",
            flush=True,
        )

    all_pass = all(r["phase26c_verified"] for r in rows)
    payload = {
        "probe": "probe_521_native_su3_4d_phase26c_intrinsic_three_plane_glueball_orthogonality_audit",
        "phase": "26C (Quartet XXIII, Part 3)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase26c_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_521_native_su3_4d_phase26c_intrinsic_three_plane_glueball_orthogonality_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_521_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
