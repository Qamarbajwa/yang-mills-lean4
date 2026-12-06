"""
Probe 526 (Phase 27D — Quartet XXIV Grand Capstone — Historic 807 Tier A & 100/100 CUDA Landmark!):
Multi-Scale 16^4 -> 8^4 -> 4^4 Intrinsic 6-Plane Bogomol'nyi Self-Dual Synthesis,
3-Slice Kallen-Lehmann Coercivity & 5-Stage Tier-2 Roadmap Master Lyapunov Contraction
M_Stage1to5(k) across (L0, beta) in {(8, 5.6), (8, 6.0), (16, 5.6), (16, 6.0), (16, 6.4)}.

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
    measure_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_capstone_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5261),
        (8, 6.0, 5262),
        (16, 5.6, 5263),
        (16, 6.0, 5264),
        (16, 6.4, 5265),
    ]
    rows = []
    for L0, beta, seed in grid:
        res = measure_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_capstone_4d(
            L0=L0, beta=beta, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=seed
        )
        rows.append(res)
        m15_str = " -> ".join(f"{r['master_lyapunov_stage1to5_k']:.4f}" for r in res["scale_rows"])
        sd_max = max(r["sd_asd_sum_err_k"] for r in res["scale_rows"])
        print(
            f"[Probe 526] L0={L0:2d} beta={beta:.1f} | "
            f"M_Stage1to5=[{m15_str}] tele={res['stage1to5_lyapunov_tele_err']:.1e} "
            f"max_sd_err={sd_max:.2e} | pass={res['phase27d_verified']}",
            flush=True,
        )

    all_pass = all(r["phase27d_verified"] for r in rows)
    payload = {
        "probe": "probe_526_native_su3_4d_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_100cuda_audit",
        "phase": "27D (Quartet XXIV Grand Capstone — Historic 807 Tier A & 100/100 CUDA Landmark)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase27d_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_526_native_su3_4d_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_100cuda_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_526_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
