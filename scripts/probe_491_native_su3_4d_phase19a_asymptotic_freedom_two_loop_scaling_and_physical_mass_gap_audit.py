#!/usr/bin/env python3
"""
Probe 491 — Phase 19A (Quartet XVI Kickoff):
2-Loop SU(3) Asymptotic Freedom Scaling Window, Physical Continuum Mass-Gap Ratio
M(0++)/sqrt(sigma_eff) & Glueball Triad Plateau across L in {8, 12, 16}, beta in {5.6, 6.0, 6.4}
on 4D SU(3) (RTX A2000 CUDA, float64 reductions).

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
    measure_phase19a_asymptotic_freedom_two_loop_scaling_and_physical_mass_gap_plateau_4d,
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
        res = measure_phase19a_asymptotic_freedom_two_loop_scaling_and_physical_mass_gap_plateau_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            n_meas=12 if L <= 12 else 8,
            seed=4910 + idx,
        )
        rows.append(res)
        print(
            f"[L={L:2d}, beta={beta:.1f}] a2L={res['a_2loop_bare_lambda']:.3e} "
            f"aTad={res['a_2loop_tad_lambda']:.3e} Rphys={res['r_phys_0pp_over_sqrt_sigma']:.4f} "
            f"R2/0={res['ratio_2pp_over_0pp']:.4f} R0-/0={res['ratio_0mp_over_0pp']:.4f} "
            f"eta={res['eta_cross']:.4f} dLog={res['delta_log_unif']:.4f} "
            f"F_SO4={res['f_so4']:.4f} kmin={res['kappa_weyl_min']:.4f} ok={res['phase19a_verified']}"
        )

    by_key = {(r["L"], r["beta"]): r for r in rows}
    a_56 = by_key[(8, 5.6)]["a_2loop_bare_lambda"]
    a_60 = by_key[(16, 6.0)]["a_2loop_bare_lambda"]
    a_64 = by_key[(16, 6.4)]["a_2loop_bare_lambda"]
    at_56 = by_key[(8, 5.6)]["a_2loop_tad_lambda"]
    at_60 = by_key[(16, 6.0)]["a_2loop_tad_lambda"]
    at_64 = by_key[(16, 6.4)]["a_2loop_tad_lambda"]
    af_monotone = bool(0.0 < a_64 < a_60 < a_56 and 0.0 < at_64 < at_60 < at_56)
    all_pass = all(r["phase19a_verified"] for r in rows) and af_monotone

    payload = {
        "probe_id": "probe_491_phase19a_asymptotic_freedom_two_loop_scaling_plateau",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "asymptotic_freedom_monotone_refinement": af_monotone,
        "a_2loop_bare_56_60_64": [a_56, a_60, a_64],
        "a_2loop_tad_56_60_64": [at_56, at_60, at_64],
        "all_verified": all_pass,
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_491_phase19a_asymptotic_freedom_two_loop_scaling_plateau.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"\nAsymptotic Freedom Refinement (6.4 < 6.0 < 5.6): {af_monotone}")
    print(f"Probe 491 ALL_PASS={all_pass} ({sum(r['phase19a_verified'] for r in rows)}/{len(rows)}) | SHA={sha}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
