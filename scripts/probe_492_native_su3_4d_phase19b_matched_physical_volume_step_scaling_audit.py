#!/usr/bin/env python3
"""
Probe 492 — Phase 19B (Quartet XVI, Part 2):
Matched Physical Volume Continuum Step-Scaling L_phys = L * a_tad(beta),
Luscher Step-Scaling Function Sigma(u_ren, 2) > u_ren > 0 & Matched-Volume
Glueball Triad + Dobrushin-Peierls Invariants across L in {8, 12, 16} on 4D SU(3)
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
    measure_phase19b_matched_physical_volume_step_scaling_and_box_invariance_4d,
)

GRID = [
    (8, 5.6),
    (8, 6.0),
    (12, 6.0),
    (12, 6.2),
    (16, 6.0),
    (16, 6.4),
]


def main() -> int:
    rows = []
    for idx, (L, beta) in enumerate(GRID):
        res = measure_phase19b_matched_physical_volume_step_scaling_and_box_invariance_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            n_meas=12 if L <= 12 else 10,
            seed=4920 + idx,
        )
        rows.append(res)
        print(
            f"[L={L:2d}, beta={beta:.1f}] aTad={res['a_tad_lambda']:.3e} Lphys={res['l_phys_lambda']:.5f} "
            f"u:{res['u_ren_k0']:.4f}->{res['u_ren_k1_sigma']:.4f} cStep={res['c_step_beta']:.4f} "
            f"R2/0={res['ratio_2pp_over_0pp']:.4f} R0-/0={res['ratio_0mp_over_0pp']:.4f} "
            f"eta={res['eta_cross']:.4f} dLog={res['delta_log_unif']:.4f} ok={res['phase19b_verified']}"
        )

    by_key = {(r["L"], r["beta"]): r for r in rows}
    r8_60 = by_key[(8, 6.0)]
    r16_64 = by_key[(16, 6.4)]
    spacing_ratio = r8_60["a_tad_lambda"] / r16_64["a_tad_lambda"]
    box_ratio = r16_64["l_phys_lambda"] / r8_60["l_phys_lambda"]
    box_ratio_err = abs(box_ratio - 1.0)
    matched_ok = bool(1.80 <= spacing_ratio <= 2.15 and 0.92 <= box_ratio <= 1.08 and box_ratio_err < 0.08)
    all_pass = all(r["phase19b_verified"] for r in rows) and matched_ok

    payload = {
        "probe_id": "probe_492_phase19b_matched_physical_volume_step_scaling",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "matched_pair_L8_b60_vs_L16_b64": {
            "a_tad_8_60": r8_60["a_tad_lambda"],
            "a_tad_16_64": r16_64["a_tad_lambda"],
            "spacing_ratio_60_over_64": round(spacing_ratio, 6),
            "l_phys_8_60": r8_60["l_phys_lambda"],
            "l_phys_16_64": r16_64["l_phys_lambda"],
            "box_ratio_16_64_over_8_60": round(box_ratio, 6),
            "matched_volume_ratio_err": round(box_ratio_err, 6),
            "matched_volume_ok": matched_ok,
        },
        "all_verified": all_pass,
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_492_phase19b_matched_physical_volume_step_scaling.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(
        f"\nMatched Pair (8, 6.0) vs (16, 6.4): a_ratio={spacing_ratio:.4f}, "
        f"Lphys_ratio={box_ratio:.4f} (err={box_ratio_err:.4f}), matched_ok={matched_ok}"
    )
    print(f"Probe 492 ALL_PASS={all_pass} ({sum(r['phase19b_verified'] for r in rows)}/{len(rows)}) | SHA={sha}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
