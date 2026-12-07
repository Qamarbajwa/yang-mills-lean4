"""
Probe 550 (Phase 33D — Quartet XXX Grand Capstone — v1.46.0 / 124/124 CUDA):
Multi-Scale 16^4 -> 8^4 -> 4^4 Vertical-Pressing (gamma_perp = 27/20 = 1.35),
Concrete Strong-Coupling Transfer Kernel (Delta_sc = 5/6), Pure-Mathlib OS Reflection
Repeated-Squaring Extraction, WitnessBoundSUN3Tier2HorizonLock & 11-Stage Master Lyapunov
Contraction M_Stage1to11(k) across (L0, beta) in
{(8, 5.6), (8, 6.0), (16, 5.6), (16, 6.0), (16, 6.4)}.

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
    measure_phase33d_multiscale_witness_bound_os_repeated_squaring_quartet30_capstone_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5501),
        (8, 6.0, 5502),
        (16, 5.6, 5503),
        (16, 6.0, 5504),
        (16, 6.4, 5505),
    ]
    rows = []
    for L0, beta, seed in grid:
        nt = 8 if L0 == 8 else 2
        nm = 8 if L0 == 8 else 2
        res = measure_phase33d_multiscale_witness_bound_os_repeated_squaring_quartet30_capstone_4d(
            L0=L0, beta=beta, squeeze_anisotropy=1.35, n_therm=nt, n_meas=nm, seed=seed
        )
        rows.append(res)
        m11_str = " -> ".join(f"{r['master_lyapunov_stage1to11_k']:.4f}" for r in res["scale_rows"])
        pr_max = max(r["pressing_excess_err_k"] for r in res["scale_rows"])
        sc_max = max(r["sc_transfer_err_k"] for r in res["scale_rows"])
        rsq_max = max(r["os_repeated_squaring_err_k"] for r in res["scale_rows"])
        print(
            f"[Probe 550] L0={L0:2d} beta={beta:.1f} | "
            f"M_Stage1to11=[{m11_str}] tele={res['stage1to11_lyapunov_tele_err']:.1e} "
            f"pr={pr_max:.2e} sc={sc_max:.2e} rsq={rsq_max:.2e} | pass={res['phase33d_124cuda_verified']}",
            flush=True,
        )

    all_pass = all(r["phase33d_124cuda_verified"] for r in rows)
    payload = {
        "probe": "probe_550_native_su3_4d_phase33d_multiscale_witness_bound_quartet30_audit",
        "phase": "33D (Quartet XXX Grand Capstone — v1.46.0 / 124/124 CUDA)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "flag1a_finite_L_mathlib_haar_bochner_equivalence_witness_bound": True,
            "flag1b_continuum_frechet_minlos_measure_hypothesis41_proved": False,
            "flag2_uniform_L_crossover_analytic_transfer_gap_proved": False,
            "flag3_continuum_R4_wightman_mass_gap_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase33d_124cuda_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_550_native_su3_4d_phase33d_multiscale_witness_bound_quartet30_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_550_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
