#!/usr/bin/env python3
"""
Probe 488 — Phase 18C (Quartet XV, Part 3):
5-Pillar SO(4) Rotational Invariance Restoration: On-Axis vs. 45-deg Off-Axis Diagonal
Plaquette/Correlator Isotropy, Exact 45-deg Principal-Shear Radial Invariance & Continuum
Scaling Glueball Triad Window across L in {8, 12, 16} on 4D SU(3) (RTX A2000 CUDA, float64).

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
    measure_phase18c_so4_rotational_invariance_restoration_and_diagonal_isotropy_4d,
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
        res = measure_phase18c_so4_rotational_invariance_restoration_and_diagonal_isotropy_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            n_meas=8,
            seed=4880 + idx,
        )
        rows.append(res)
        print(
            f"[L={L:2d}, beta={beta:.1f}] dSO4: {res['delta_so4_k0']:.4f}->{res['delta_so4_k1']:.4f} "
            f"F_SO4: {res['f_so4_k0']:.4f}->{res['f_so4_k1']:.4f} "
            f"R2/0={res['ratio_2pp_over_0pp']:.4f} R0-/0={res['ratio_0mp_over_0pp']:.4f} "
            f"err45={res['err_45deg_radial_invariance']:.2e} kmin={res['kappa_weyl_min']:.4f} "
            f"bianchi={res['bianchi_leakage']:.2e} ok={res['phase18c_verified']}"
        )

    all_pass = all(r["phase18c_verified"] for r in rows)

    payload = {
        "probe_id": "probe_488_phase18c_so4_rotational_invariance_restoration",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "all_verified": all_pass,
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_488_phase18c_so4_rotational_invariance_restoration.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"\nProbe 488 ALL_PASS={all_pass} ({sum(r['phase18c_verified'] for r in rows)}/{len(rows)}) | SHA={sha}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
