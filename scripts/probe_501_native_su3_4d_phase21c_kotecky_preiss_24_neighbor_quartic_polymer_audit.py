"""
Probe 501: Native 4D SU(3) Phase 21C (Quartet XVIII, Part 3) — 24-Neighbor 4D Kotecky-Preiss
Polymer Cluster Convergence w_KP4 = 24 * r_Gibbs4^2 < 0.13 < 1/3 < 1/e, Quartic-vs-Quadratic
Polymer Threshold Separation & Uniform Cluster Series Tail Bound across L in {8, 12, 16}.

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
    measure_phase21c_kotecky_preiss_24_neighbor_quartic_polymer_convergence_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5011),
        (8, 6.0, 5012),
        (12, 5.6, 5013),
        (12, 6.0, 5014),
        (16, 6.0, 5015),
        (16, 6.4, 5016),
    ]

    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 501] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase21c_kotecky_preiss_24_neighbor_quartic_polymer_convergence_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase21c_verified']} w_emp={res['w_emp_24']}<=w4={res['w_kp_4']}"
            f"<w2={res['w_kp_2']} S3={res['s_poly_3']}<tail={res['polymer_tail_upper']} "
            f"tele={res['polymer_telescoping_err']:.2e} kmin={res['kappa_weyl_min']} "
            f"bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase21c_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_501",
        "phase": "Phase 21C (Quartet XVIII, Part 3)",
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
    out_path = out_dir / "probe_501_native_su3_4d_phase21c_kotecky_preiss_24_neighbor_quartic_polymer_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 501] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
