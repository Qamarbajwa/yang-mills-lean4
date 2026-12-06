#!/usr/bin/env python3
"""
Probe 496 — Phase 20B (Quartet XVII, Part 2):
Projective 2^4-Subdivision Kolmogorov-Bochner Cauchy Defect Series, Geometric Pushforward
Cylinder Convergence 4^4 <- 8^4 <- 16^4 & Analytical Tier-2 Flag-1 Bridge across
L0 in {8, 16} on 4D SU(3) (RTX A2000 CUDA, float64 reductions).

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
    measure_phase20b_projective_subdivision_kolmogorov_bochner_cauchy_defect_4d,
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
        res = measure_phase20b_projective_subdivision_kolmogorov_bochner_cauchy_defect_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            alpha_block=0.35,
            n_therm=8,
            seed=4960 + idx,
        )
        rows.append(res)
        c_rows = res["cylinder_rows"]
        dp_path = "->".join(f"{r['delta_proj']:.5f}" for r in c_rows)
        print(
            f"[L0={L0:2d}, beta={beta:.1f}] dProj:{dp_path} "
            f"sum={res['projective_cauchy_sum']:.5f}<4/3*d0={res['projective_cauchy_upper_4_3_d0']:.5f} "
            f"tele={res['projective_cauchy_telescoping_err']:.2e} "
            f"tri={res['triangle_coercivity_ok']} ok={res['phase20b_verified']}"
        )

    # Matched physical cylinder concordance: native (8, 6.0) k=0 vs 2^4-pushed-forward (16, 6.4) k=1 (both 8^4)
    by_key = {(r["L0"], r["beta"]): r for r in rows}
    d_8_60 = by_key[(8, 6.0)]["cylinder_rows"][0]["delta_proj"]
    d_16_64_proj = by_key[(16, 6.4)]["cylinder_rows"][1]["delta_proj"]
    delta_cyl_matched = abs(d_16_64_proj - d_8_60)
    matched_ok = bool(delta_cyl_matched < 0.05)
    all_pass = all(r["phase20b_verified"] for r in rows) and matched_ok

    payload = {
        "probe_id": "probe_496_phase20b_projective_subdivision_kolmogorov_bochner_cauchy",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "matched_cylinder_8_b60_vs_proj_16_b64": {
            "delta_proj_native_8_60_k0": d_8_60,
            "delta_proj_projected_16_64_k1": d_16_64_proj,
            "delta_cyl_matched": round(delta_cyl_matched, 6),
            "matched_cylinder_ok": matched_ok,
        },
        "all_verified": all_pass,
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_496_phase20b_projective_subdivision_kolmogorov_bochner_cauchy.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(
        f"\nMatched 8^4 Cylinder (8, 6.0) k=0 vs (16, 6.4) k=1: "
        f"delta_cyl_matched={delta_cyl_matched:.5f} (< 0.05: {matched_ok})"
    )
    print(
        f"Probe 496 ALL_PASS={all_pass} ({sum(r['phase20b_verified'] for r in rows)}/{len(rows)}) | SHA={sha}"
    )
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
