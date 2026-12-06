"""
Probe 510: Native 4D SU(3) Phase 23D (Quartet XX Grand Capstone) — Kolmogorov
Projective Limit on Maximal-Tree Quotients SU(3)^(3*L^4 + 1), Multi-Scale
16^4 -> 8^4 -> 4^4 Untruncated Haar-Bochner Synthesis & Stage-1 Flag-1 Audit Ledger.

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
    measure_phase23d_kolmogorov_projective_maximal_tree_quotient_quartet20_capstone_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5101),
        (8, 6.0, 5102),
        (16, 5.6, 5103),
        (16, 6.0, 5104),
        (16, 6.4, 5105),
    ]
    results: List[Dict[str, Any]] = []
    for L0, beta, seed in configs:
        print(f"[Probe 510] Running L0={L0}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase23d_kolmogorov_projective_maximal_tree_quotient_quartet20_capstone_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            n_meas=6,
            n_fibers=2,
            seed=seed,
        )
        m20_chain = " -> ".join(f"{r['master_lyapunov_m20']:.4f}" for r in res["scale_rows"])
        tpw_chain = " -> ".join(f"{r['peter_weyl_tail_fraction_k']:.5f}" for r in res["scale_rows"])
        print(
            f"  -> ok={res['phase23d_verified']} fiber_err={res['projective_dof_fiber_err']} "
            f"tau_PW=[{tpw_chain}] M20=[{m20_chain}] tele={res['master_lyapunov_m20_telescoping_err']:.1e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase23d_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_510",
        "phase": "Phase 23D (Quartet XX Grand Capstone)",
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
    out_path = out_dir / "probe_510_native_su3_4d_phase23d_kolmogorov_projective_maximal_tree_quartet20_capstone_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 510] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
