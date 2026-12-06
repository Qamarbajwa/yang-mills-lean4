"""
Probe 511: Native 4D SU(3) Phase 24A (Quartet XXI Kickoff) — Unconditional
Strong-Coupling Kotecky-Preiss Cluster Expansion w_sc(beta) = (2/3)*beta^2 <= 1/6,
Polymer Transfer-Matrix Gap Floor Delta_sc >= 4/5 & Strong-to-Crossover Continuity Audit.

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
    measure_phase24a_unconditional_strong_coupling_kotecky_preiss_cluster_expansion_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 0.4, 5111),
        (8, 5.6, 5112),
        (12, 0.4, 5113),
        (12, 6.0, 5114),
        (16, 6.0, 5115),
        (16, 6.4, 5116),
    ]
    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 511] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase24a_unconditional_strong_coupling_kotecky_preiss_cluster_expansion_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase24a_verified']} w_sc={res['w_sc']} Delta_sc={res['delta_sc_gap_floor']} "
            f"w_unif={res['w_unif_two_chart']} w_emp24={res['w_emp_24']} "
            f"kmin={res['kappa_weyl_min']} bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase24a_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_511",
        "phase": "Phase 24A (Quartet XXI Kickoff)",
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
    out_path = out_dir / "probe_511_native_su3_4d_phase24a_unconditional_strong_coupling_kotecky_preiss_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 511] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
