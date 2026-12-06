#!/usr/bin/env python3
"""
Probe 493 — Phase 19C (Quartet XVI, Part 3):
Osterwalder-Schrader Euclidean Reflection Positivity, Positive Spectral Transfer
Representation & Symanzik-Richardson O(a_tad^2) Continuum Extrapolation across
L in {8, 12, 16}, beta in {5.6, 6.0, 6.4} on 4D SU(3) (RTX A2000 CUDA, float64).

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
    measure_phase19c_os_reflection_positivity_and_symanzik_o_a2_continuum_extrapolation_4d,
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
        res = measure_phase19c_os_reflection_positivity_and_symanzik_o_a2_continuum_extrapolation_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=10,
            n_meas=12,
            seed=49300 + idx,
        )
        rows.append(res)
        print(
            f"[L={L:2d}, beta={beta:.1f}] R2/0_Rich={res['r_2pp_over_0pp_rich']:.4f} "
            f"R0-/0_Rich={res['r_0mp_over_0pp_rich']:.4f} "
            f"dGap:{res['delta_cross_finite']:.4f}->{res['delta_cross_cont_rich']:.4f} "
            f"osErr={res['os_log_convexity_identity_err']:.2e} "
            f"richErr={res['richardson_cancellation_err']:.2e} "
            f"F_SO4={res['f_so4']:.4f} kmin={res['kappa_weyl_min']:.4f} ok={res['phase19c_verified']}"
        )

    all_pass = all(r["phase19c_verified"] for r in rows)

    payload = {
        "probe_id": "probe_493_phase19c_os_reflection_positivity_symanzik_continuum",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "all_verified": all_pass,
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_493_phase19c_os_reflection_positivity_symanzik_continuum.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"\nProbe 493 ALL_PASS={all_pass} ({sum(r['phase19c_verified'] for r in rows)}/{len(rows)}) | SHA={sha}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
