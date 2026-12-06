"""
Probe 499: Native 4D SU(3) Phase 21A (Quartet XVIII Kickoff) — Higher-Order Cubic/Quartic
Cramer-Gibbs Boltzmann Damping Hierarchy r_4 < r_3 < r_2 < 1, Golden-Ratio OS4 Exponential
Separation Peak & Tightened Tier-2 Flag-2 Gap Floor across L in {8, 12, 16}.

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
    measure_phase21a_quartic_cramer_gibbs_boltzmann_hierarchy_and_golden_ratio_os4_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 4991),
        (8, 6.0, 4992),
        (12, 5.6, 4993),
        (12, 6.0, 4994),
        (16, 6.0, 4995),
        (16, 6.4, 4996),
    ]

    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 499] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase21a_quartic_cramer_gibbs_boltzmann_hierarchy_and_golden_ratio_os4_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase21a_verified']} viol={res['quartic_boltzmann_violation_count']} "
            f"r4={res['r_gibbs_4']}<r3={res['r_gibbs_3']}<r2={res['r_gibbs_2']} "
            f"D4={res['delta_gibbs_4']}>D2={res['delta_gibbs_2']} "
            f"phi_eff={res['golden_ratio_os4_efficiency']} kmin={res['kappa_weyl_min']} "
            f"bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase21a_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_499",
        "phase": "Phase 21A (Quartet XVIII Kickoff)",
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
        "all_pass": all_pass,
        "results": results,
    }

    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    receipt_sha256 = hashlib.sha256(canonical).hexdigest()
    payload["receipt_sha256"] = receipt_sha256

    out_dir = ROOT / "reports"
    os.makedirs(out_dir, exist_ok=True)
    out_path = out_dir / "probe_499_native_su3_4d_phase21a_quartic_cramer_gibbs_and_golden_ratio_os4_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 499] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
