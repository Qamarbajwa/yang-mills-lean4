#!/usr/bin/env python3
"""
Probe 489 — Phase 18D (Quartet XV Grand Capstone):
Multi-Scale 2^4 Block-Spin Synthesis of Volume-Uniform Dobrushin-Peierls Contraction,
SO(4) Rotational Isotropy Restoration, Joint Continuum-Proximity Lyapunov Contraction &
5-Pillar Glueball Triad Continuum Scaling Window across L0 in {8, 16} on 4D SU(3)
(RTX A2000 CUDA, float64 reductions).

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
    measure_phase18d_multiscale_dobrushin_so4_isotropy_rg_and_quartet15_capstone_4d,
)

GRID = [
    (8, 5.6),
    (8, 6.0),
    (16, 5.6),
    (16, 6.0),
    (16, 6.4),
]


def main() -> int:
    rows = []
    for idx, (L0, beta) in enumerate(GRID):
        res = measure_phase18d_multiscale_dobrushin_so4_isotropy_rg_and_quartet15_capstone_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            gamma_seam=0.25,
            alpha_block=0.35,
            n_therm=8,
            n_meas=10 if L0 == 8 else 5,
            seed=4890 + idx,
        )
        rows.append(res)
        s_rows = res["rg_scale_rows"]
        eta_path = "->".join(f"{r['eta_cross']:.4f}" for r in s_rows)
        dlog_path = "->".join(f"{r['delta_log_unif']:.4f}" for r in s_rows)
        dso4_path = "->".join(f"{r['delta_so4']:.4f}" for r in s_rows)
        dj_path = "->".join(f"{r['d_joint']:.4f}" for r in s_rows)
        r2_path = "/".join(f"{r['ratio_2pp_over_0pp']:.3f}" for r in s_rows)
        r0m_path = "/".join(f"{r['ratio_0mp_over_0pp']:.3f}" for r in s_rows)
        print(
            f"[L0={L0:2d}, beta={beta:.1f}] eta:{eta_path} dLog:{dlog_path} "
            f"dSO4:{dso4_path} Djoint:{dj_path} R2/0:{r2_path} R0-/0:{r0m_path} "
            f"tele={res['lyapunov_telescoping_err']:.2e} ok={res['phase18d_verified']}"
        )

    all_pass = all(r["phase18d_verified"] for r in rows)

    payload = {
        "probe_id": "probe_489_phase18d_multiscale_dobrushin_so4_quartet15_capstone",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "all_verified": all_pass,
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_489_phase18d_multiscale_dobrushin_so4_quartet15_capstone.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(
        f"\nProbe 489 ALL_PASS={all_pass} ({sum(r['phase18d_verified'] for r in rows)}/{len(rows)}) | SHA={sha}"
    )
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
