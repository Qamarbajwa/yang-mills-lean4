#!/usr/bin/env python3
"""
Probe 494 — Phase 19D (Quartet XVI Grand Capstone):
Multi-Scale 2^4 Block-Spin Synthesis of 2-Loop Asymptotic Freedom, Matched Physical
Volume Step-Scaling, Osterwalder-Schrader Reflection Log-Convexity & Symanzik-Richardson
O(a^2) Continuum Extrapolation across L0 in {8, 16} on 4D SU(3) (RTX A2000 CUDA, float64).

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
    measure_phase19d_multiscale_asymptotic_freedom_symanzik_os_rg_and_quartet16_capstone_4d,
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
        res = measure_phase19d_multiscale_asymptotic_freedom_symanzik_os_rg_and_quartet16_capstone_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            alpha_block=0.35,
            n_therm=8,
            n_meas=10 if L0 == 8 else 6,
            seed=4940 + idx,
        )
        rows.append(res)
        s_rows = res["rg_scale_rows"]
        u_path = "->".join(f"{r['u_ren']:.3f}" for r in s_rows)
        eta_path = "->".join(f"{r['eta_cross']:.4f}" for r in s_rows)
        dso4_path = "->".join(f"{r['delta_so4']:.4f}" for r in s_rows)
        r2_path = "/".join(f"{r['r_2pp_over_0pp_rich']:.3f}" for r in s_rows)
        r0m_path = "/".join(f"{r['r_0mp_over_0pp_rich']:.3f}" for r in s_rows)
        print(
            f"[L0={L0:2d}, beta={beta:.1f}] Lphys={res['l_phys_lambda']:.5f} u:{u_path} "
            f"eta:{eta_path} dSO4:{dso4_path} R2/0:{r2_path} R0-/0:{r0m_path} "
            f"ok={res['phase19d_verified']}"
        )

    by_key = {(r["L0"], r["beta"]): r for r in rows}
    r8_60 = by_key[(8, 6.0)]
    r16_64 = by_key[(16, 6.4)]
    box_ratio = r16_64["l_phys_lambda"] / r8_60["l_phys_lambda"]
    matched_ok = bool(0.92 <= box_ratio <= 1.08)
    all_pass = all(r["phase19d_verified"] for r in rows) and matched_ok

    payload = {
        "probe_id": "probe_494_phase19d_multiscale_asymptotic_freedom_symanzik_os_quartet16_capstone",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "matched_pair_L8_b60_vs_L16_b64": {
            "l_phys_8_60": r8_60["l_phys_lambda"],
            "l_phys_16_64": r16_64["l_phys_lambda"],
            "box_ratio_16_64_over_8_60": round(box_ratio, 6),
            "matched_volume_ok": matched_ok,
        },
        "all_verified": all_pass,
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_494_phase19d_multiscale_asymptotic_freedom_symanzik_os_quartet16_capstone.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(
        f"\nMatched Pair (8, 6.0) vs (16, 6.4): Lphys_ratio={box_ratio:.4f}, matched_ok={matched_ok}"
    )
    print(
        f"Probe 494 ALL_PASS={all_pass} ({sum(r['phase19d_verified'] for r in rows)}/{len(rows)}) | SHA={sha}"
    )
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
