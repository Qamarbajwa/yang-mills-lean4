"""
Probe 527 (Phase 28A — Quartet XXV Kickoff):
Parameter-Free Global Lattice-Summed Finset.sum 6-Plane Wilson Action & Global 1:2:3
Partition Conservation over all L^4 cells on 4D SU(3) Maximal-Tree Quotient U^{tree}
across L in {8, 12, 16}.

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
    measure_phase28a_global_finset_sum_six_plane_wilson_action_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5271),
        (8, 6.0, 5272),
        (12, 5.6, 5273),
        (12, 6.0, 5274),
        (16, 6.0, 5275),
        (16, 6.4, 5276),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase28a_global_finset_sum_six_plane_wilson_action_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 527] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"S_B={res['s_b_global']:.1f} S_E={res['s_e_global']:.1f} S_6={res['s_6_global']:.1f} | "
            f"part={res['global_partition_err']:.2e} para={res['global_parallelogram_err']:.2e} "
            f"gi={res['global_s6_gauge_inv_err']:.2e} kmin={res['kappa_weyl_min']:.4f} "
            f"bianchi={res['bianchi_leakage']:.2e} | pass={res['phase28a_verified']}",
            flush=True,
        )

    all_pass = all(r["phase28a_verified"] for r in rows)
    payload = {
        "probe": "probe_527_native_su3_4d_phase28a_global_finset_sum_six_plane_wilson_action_audit",
        "phase": "28A (Quartet XXV Kickoff)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase28a_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_527_native_su3_4d_phase28a_global_finset_sum_six_plane_wilson_action_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_527_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
