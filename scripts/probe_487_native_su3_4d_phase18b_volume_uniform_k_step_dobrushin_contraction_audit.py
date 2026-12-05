#!/usr/bin/env python3
"""
Probe 487 — Phase 18B (Quartet XV, Part 2):
Volume-Uniform K-Step Geometric Dobrushin-Peierls Contraction, Zero-Drift Logarithmic
Spectral Gap Stability & Core-Diluted Influence Bound across L in {8, 12, 16}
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
    measure_phase18b_volume_uniform_k_step_dobrushin_contraction_and_log_gap_4d,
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
        res = measure_phase18b_volume_uniform_k_step_dobrushin_contraction_and_log_gap_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            gamma_seam=0.25,
            r_core_phys=2.0,
            n_therm=8,
            seed=4870 + idx,
        )
        rows.append(res)
        print(
            f"[L={L:2d}, beta={beta:.1f}] eta={res['eta_cross']:.4f} "
            f"(eta^2={res['eta_k2']:.4f}, eta^3={res['eta_k3']:.4f}) "
            f"Delta_log={res['delta_log_unif']:.4f} nu_core={res['nu_core']:.6f} "
            f"tele_err={res['telescoping_err']:.2e} kmin={res['kappa_weyl_min']:.4f} "
            f"bianchi={res['bianchi_leakage']:.2e} ok={res['phase18b_verified']}"
        )

    by_key = {(r["L"], r["beta"]): r for r in rows}
    r8_60 = by_key[(8, 6.0)]
    r16_60 = by_key[(16, 6.0)]
    dilution_ratio = r8_60["nu_core"] / r16_60["nu_core"]
    dilution_err = abs(dilution_ratio - 8.0)
    log_gap_drift_abs = abs(r16_60["delta_log_unif"] - r8_60["delta_log_unif"])
    log_gap_non_degrading = bool(r16_60["delta_log_unif"] >= r8_60["delta_log_unif"] - 0.01)

    cross_volume_ok = bool(
        dilution_err <= 1e-12
        and log_gap_drift_abs < 0.05
        and log_gap_non_degrading
    )
    all_pass = all(r["phase18b_verified"] for r in rows) and cross_volume_ok

    payload = {
        "probe_id": "probe_487_phase18b_volume_uniform_k_step_dobrushin_contraction",
        "author": "Qamar Munawer",
        "epistemic_tier": "Tier 1A/1B Finite-Grid Witness (Tier 2 Clay Horizon STRICTLY OPEN)",
        "grid_points": len(rows),
        "all_verified": all_pass,
        "cross_volume_L8_to_L16_beta60": {
            "nu_core_L8": r8_60["nu_core"],
            "nu_core_L16": r16_60["nu_core"],
            "dilution_ratio": round(dilution_ratio, 6),
            "dilution_err_from_8x": dilution_err,
            "delta_log_L8": r8_60["delta_log_unif"],
            "delta_log_L16": r16_60["delta_log_unif"],
            "delta_log_abs_drift": round(log_gap_drift_abs, 6),
            "log_gap_non_degrading": log_gap_non_degrading,
            "cross_volume_ok": cross_volume_ok,
        },
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha

    out_path = ROOT / "data" / "probe_487_phase18b_volume_uniform_k_step_dobrushin_contraction.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(
        f"\nCross-volume L=8->16 (beta=6.0): dilution={dilution_ratio:.6f}x (err={dilution_err:.2e}), "
        f"Delta_log_drift={log_gap_drift_abs:.6f}, non_degrading={log_gap_non_degrading}"
    )
    print(f"Probe 487 ALL_PASS={all_pass} ({sum(r['phase18b_verified'] for r in rows)}/{len(rows)}) | SHA={sha}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
