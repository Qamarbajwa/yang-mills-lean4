"""
Probe 523 (Phase 27A — Quartet XXIV Kickoff):
Parameter-Free Intrinsic 6-Plane Hypercubic Plaquette Action Partition (1:2:3
Equatorial / Vertical-Squeeze / Temporal-Electric Split) & Magnetic-Electric
Parallelogram Conservation on 4D SU(3) Maximal-Tree Quotient U^{tree} across L in {8, 12, 16}.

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
    measure_phase27a_intrinsic_six_plane_hypercubic_partition_and_magnetic_electric_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5231),
        (8, 6.0, 5232),
        (12, 5.6, 5233),
        (12, 6.0, 5234),
        (16, 6.0, 5235),
        (16, 6.4, 5236),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase27a_intrinsic_six_plane_hypercubic_partition_and_magnetic_electric_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 523] L={L:2d} beta={beta:.1f} | "
            f"S_eq={res['s_eq_mean']:.4f} S_vert={res['s_vert_mean']:.4f} S_E={res['s_e_mean']:.4f} S_6={res['s_6_mean']:.4f} | "
            f"viol={res['n_partition_violations']} part={res['six_plane_partition_err']:.2e} "
            f"para={res['mag_elec_parallelogram_err']:.2e} gi={res['s6_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} bianchi={res['bianchi_leakage']:.2e} | pass={res['phase27a_verified']}",
            flush=True,
        )

    all_pass = all(r["phase27a_verified"] for r in rows)
    payload = {
        "probe": "probe_523_native_su3_4d_phase27a_intrinsic_six_plane_hypercubic_partition_audit",
        "phase": "27A (Quartet XXIV Kickoff)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase27a_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_523_native_su3_4d_phase27a_intrinsic_six_plane_hypercubic_partition_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_523_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
