"""
Probe 529 (Phase 28C — Quartet XXV, Part 3):
Parameter-Free Global Lattice-Summed 3-Plane Glueball Lagrange-Gram Orthogonality
& Global Two-Channel Cauchy-Schwarz Correlator Coercivity over all L^4 cells on
4D SU(3) Maximal-Tree Quotient U^{tree} across L in {8, 12, 16}.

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
    measure_phase28c_global_finset_sum_three_plane_glueball_gram_and_coercivity_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5291),
        (8, 6.0, 5292),
        (12, 5.6, 5293),
        (12, 6.0, 5294),
        (16, 6.0, 5295),
        (16, 6.4, 5296),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase28c_global_finset_sum_three_plane_glueball_gram_and_coercivity_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 529] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"O0pp2={res['o0pp_sq_global']:.1f} Q1_2={res['q1_sq_global']:.1f} Q2_2={res['q2_sq_global']:.1f} | "
            f"gram={res['global_lagrange_gram_err']:.2e} cs_m={res['global_cs_margin']:.1f} "
            f"gi={res['global_ops_gauge_inv_err']:.2e} kmin={res['kappa_weyl_min']:.4f} | pass={res['phase28c_verified']}",
            flush=True,
        )

    all_pass = all(r["phase28c_verified"] for r in rows)
    payload = {
        "probe": "probe_529_native_su3_4d_phase28c_global_finset_sum_glueball_gram_coercivity_audit",
        "phase": "28C (Quartet XXV, Part 3)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase28c_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_529_native_su3_4d_phase28c_global_finset_sum_glueball_gram_coercivity_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_529_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
