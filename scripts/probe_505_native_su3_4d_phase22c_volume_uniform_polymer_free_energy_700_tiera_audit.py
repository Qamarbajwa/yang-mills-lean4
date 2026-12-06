"""
Probe 505: Native 4D SU(3) Phase 22C (Quartet XIX, Part 3 — Historic 700 Tier-A Landmark) —
Volume-Uniform Kotecky-Preiss Free-Energy Density Convergence, Zero-Drift Intensive Partition
Bound & Exact 8x Boundary Core Dilution across L in {8, 12, 16}.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import os
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    measure_phase22c_volume_uniform_polymer_free_energy_and_700_tier_a_landmark_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5051),
        (8, 6.0, 5052),
        (12, 5.6, 5053),
        (12, 6.0, 5054),
        (16, 6.0, 5055),
        (16, 6.4, 5056),
    ]

    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 505] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase22c_volume_uniform_polymer_free_energy_and_700_tier_a_landmark_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase22c_verified']} f_int={res['f_int_bulk']} "
            f"nu_core={res['nu_core']:.6f} w4={res['w_kp_4']} 7nu_tail={res['cauchy_bound_7nu']} "
            f"kmin={res['kappa_weyl_min']} bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    # Cross-volume intensive free-energy Cauchy stability & exact 8x boundary core dilution at beta = 6.0
    b6_rows = {r["L"]: r for r in results if abs(r["beta"] - 6.0) < 1e-9}
    df_16_8 = abs(b6_rows[16]["f_int_bulk"] - b6_rows[8]["f_int_bulk"])
    cauchy_bound_16 = b6_rows[16]["cauchy_bound_7nu"]
    free_energy_cauchy_ok = bool(df_16_8 <= cauchy_bound_16 < 0.01)
    dilution_ratio_8_16 = b6_rows[8]["nu_core"] / b6_rows[16]["nu_core"]
    exact_8x_dilution_ok = bool(abs(dilution_ratio_8_16 - 8.0) <= 1e-6)

    n_pass = sum(1 for r in results if r["phase22c_verified"])
    all_pass = bool(n_pass == len(results) and free_energy_cauchy_ok and exact_8x_dilution_ok)

    payload: Dict[str, Any] = {
        "probe_id": "probe_505",
        "milestone": "HISTORIC 700 TIER-A LANDMARK (702 TIER A)",
        "phase": "Phase 22C (Quartet XIX, Part 3)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "epistemic_tier2_horizon_lock": {
            "infinite_volume_continuum_measure_constructed": False,
            "untruncated_crossover_mass_gap_closed": False,
            "wightman_clay_millennium_problem_solved": False,
            "status": "OPEN_AND_UNSOLVED",
        },
        "n_configs": len(results),
        "n_pass": n_pass,
        "beta6_free_energy_diff_L16_vs_L8": round(df_16_8, 6),
        "beta6_cauchy_bound_7nu_L16": round(cauchy_bound_16, 6),
        "free_energy_cauchy_ok": free_energy_cauchy_ok,
        "core_dilution_ratio_L8_over_L16": round(dilution_ratio_8_16, 6),
        "exact_8x_dilution_ok": exact_8x_dilution_ok,
        "all_pass": all_pass,
        "results": results,
    }

    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    receipt_sha256 = hashlib.sha256(canonical).hexdigest()
    payload["receipt_sha256"] = receipt_sha256

    out_dir = ROOT / "reports"
    os.makedirs(out_dir, exist_ok=True)
    out_path = out_dir / "probe_505_native_su3_4d_phase22c_volume_uniform_polymer_free_energy_700_tiera_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 505] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"|f(16)-f(8)|={df_16_8:.6f}<={cauchy_bound_16:.6f}<0.01 | "
        f"nu(8)/nu(16)={dilution_ratio_8_16:.6f} | all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
