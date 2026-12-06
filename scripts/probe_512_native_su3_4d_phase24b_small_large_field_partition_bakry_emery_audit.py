"""
Probe 512: Native 4D SU(3) Phase 24B (Quartet XXI, Part 2) — Exact Small-Field /
Large-Field Indicator Partition of Unity 1 = chi_small(U) + chi_large(U) on
Untruncated SU(3)^(3*L^4 + 1) & Curved Weyl-Alcove Bakry-Emery Coercivity Audit.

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
    measure_phase24b_small_large_field_partition_of_unity_and_bakry_emery_coercivity_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5121),
        (8, 6.0, 5122),
        (12, 5.6, 5123),
        (12, 6.0, 5124),
        (16, 6.0, 5125),
        (16, 6.4, 5126),
    ]
    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 512] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase24b_small_large_field_partition_of_unity_and_bakry_emery_coercivity_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase24b_verified']} chi_sm={res['chi_small_emp']}>={res['chi_small_floor']} "
            f"part_err={res['partition_unity_err']:.1e} H_BE={res['h_bakry_emery']} "
            f"eta_BE={res['eta_bakry_emery']} kmin={res['kappa_weyl_min']} "
            f"bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase24b_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_512",
        "phase": "Phase 24B (Quartet XXI, Part 2)",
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
    out_path = out_dir / "probe_512_native_su3_4d_phase24b_small_large_field_partition_bakry_emery_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 512] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
