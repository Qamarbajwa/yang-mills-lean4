#!/usr/bin/env python3
"""
Probe 495 — Phase 20A (Quartet XVII Kickoff):
Analytic Cramer-Gibbs Quadratic Boltzmann Damping of Large-Field Chordal Weight,
Parameter-Free Peierls Ratio Bound r_Gibbs(tau_cut) < 1 & Analytical Tier-2 Flag-2 Bridge
across L in {8, 12, 16}, beta in {5.6, 6.0, 6.4} on 4D SU(3) (RTX A2000 CUDA, float64).

Author: Qamar Munawer
ai is being used as a tool.
Epistemic Status: Tier 1A / 1B Finite-Grid Numerical Witness; Tier 2 Clay Millennium Horizon STRICTLY OPEN.
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import (
    measure_phase20a_analytic_cramer_gibbs_chordal_boltzmann_damping_and_flag2_bridge_4d,
)

GRID = [
    (8, 5.6),
    (8, 6.0),
    (12, 5.6),
    (12, 6.0),
    (16, 6.0),
    (16, 6.4),
]


def main() -> int:
    rows = []
    for idx, (L, beta) in enumerate(GRID):
        res = measure_phase20a_analytic_cramer_gibbs_chordal_boltzmann_damping_and_flag2_bridge_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=4950 + idx,
        )
        rows.append(res)
        print(
            f"[L={L:2d}, beta={beta:.1f}] viol={res['pointwise_cramer_gibbs_violation_count']} "
            f"p1={res['p_emp_1_cluster']:.5f}<=rG={res['r_gibbs_analytic']:.5f} "
            f"p2={res['p_emp_2_cluster']:.5f}<=rG2={res['r_gibbs_sq_analytic']:.5f} "
            f"etaG={res['eta_gibbs_analytic']:.4f} dGapG={res['delta_gibbs_analytic']:.4f} "
            f"kmin={res['kappa_weyl_min']:.4f} bianchi={res['bianchi_leakage']:.2e} ok={res['phase20a_verified']}"
        )

    all_pass = all(r["phase20a_verified"] for r in rows)

    payload = {
        "probe_id": "probe_495_phase20a_analytic_cramer_gibbs_chordal_boltzmann_damping",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "all_verified": all_pass,
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_495_phase20a_analytic_cramer_gibbs_chordal_boltzmann_damping.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"\nProbe 495 ALL_PASS={all_pass} ({sum(r['phase20a_verified'] for r in rows)}/{len(rows)}) | SHA={sha}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
