"""
Probe 516: Native 4D SU(3) Phase 25B (Quartet XXII, Part 2) — Continuum SO(4)
Euclidean Invariance Restoration [OS1] & Non-Gaussian Connected 4-Point /
String-Tension Non-Triviality N_int = sigma^2 + U_4^2 > 0 Audit.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: Tier 2 Clay Continuum Horizon remains STRICTLY OPEN (false / false / false).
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
    measure_phase25b_continuum_so4_os1_and_connected_four_point_nontriviality_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5161),
        (8, 6.0, 5162),
        (12, 5.6, 5163),
        (12, 6.0, 5164),
        (16, 6.0, 5165),
        (16, 6.4, 5166),
    ]
    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 516] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase25b_continuum_so4_os1_and_connected_four_point_nontriviality_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase25b_verified']} dSO4=[{res['delta_so4_0']}->{res['delta_so4_1']}] "
            f"F_SO4={res['f_so4_isotropy']} sigma={res['sigma_eff']} U4={res['ursell_u4']} "
            f"N_int={res['n_int_nontriviality']} bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase25b_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_516",
        "phase": "Phase 25B (Quartet XXII, Part 2)",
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
    out_path = out_dir / "probe_516_native_su3_4d_phase25b_continuum_so4_os1_and_nontriviality_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 516] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
