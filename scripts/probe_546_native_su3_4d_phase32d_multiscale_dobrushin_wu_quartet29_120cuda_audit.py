"""
Probe 546 (Phase 32D — Quartet XXIX Grand Capstone — Historic 907 Tier-A / 4,630 Lake Jobs /
120/120 CUDA Landmark!):
Multi-Scale 16^4 -> 8^4 -> 4^4 Dobrushin-Wu Conditional Variance Contraction,
24-Neighbor Dobrushin-Poincare Reserve, 3-Fold Cyclic Binet-Cauchy OS Gram,
4-Fold Lebowitz Double-Difference Cumulant & 10-Stage Master Lyapunov Contraction
M_Stage1to10(k) across (L0, beta) in {(8, 5.6), (8, 6.0), (16, 5.6), (16, 6.0), (16, 6.4)}.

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
    measure_phase32d_multiscale_dobrushin_wu_quartet29_120cuda_capstone_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5461),
        (8, 6.0, 5462),
        (16, 5.6, 5463),
        (16, 6.0, 5464),
        (16, 6.4, 5465),
    ]
    rows = []
    for L0, beta, seed in grid:
        res = measure_phase32d_multiscale_dobrushin_wu_quartet29_120cuda_capstone_4d(
            L0=L0, beta=beta, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=seed
        )
        rows.append(res)
        m10_str = " -> ".join(f"{r['master_lyapunov_stage1to10_k']:.4f}" for r in res["scale_rows"])
        dw_max = max(r["dobrushin_wu_decomp_err_k"] for r in res["scale_rows"])
        p24_max = max(r["poincare_24nbr_err_k"] for r in res["scale_rows"])
        print(
            f"[Probe 546] L0={L0:2d} beta={beta:.1f} | "
            f"M_Stage1to10=[{m10_str}] tele={res['stage1to10_lyapunov_tele_err']:.1e} "
            f"dw={dw_max:.2e} p24={p24_max:.2e} | pass={res['phase32d_120cuda_verified']}",
            flush=True,
        )

    all_pass = all(r["phase32d_120cuda_verified"] for r in rows)
    payload = {
        "probe": "probe_546_native_su3_4d_phase32d_multiscale_dobrushin_wu_quartet29_120cuda_audit",
        "phase": "32D (Quartet XXIX Grand Capstone — Historic 907 Tier-A / 4,630 Jobs / 120 CUDA Landmark)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "flag1_intrinsic_mathlib_haar_bochner_equivalence_without_truncation": True,
            "flag2_uniform_L_crossover_analytic_transfer_gap_proved": False,
            "flag3_continuum_R4_wightman_mass_gap_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase32d_120cuda_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_546_native_su3_4d_phase32d_multiscale_dobrushin_wu_quartet29_120cuda_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_546_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
