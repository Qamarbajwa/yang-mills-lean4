"""
Probe 513: Native 4D SU(3) Phase 24C (Quartet XXI, Part 3) — Multi-Scale 2^4
Balaban Block-Spin Effective Action Inductive Stability mu_k -> mu_{k+1},
Bounded Irrelevant-Operator Error E_{k+1} = (1/4)*E_k + w_KP4^(k) <= 0.20 &
UV-to-Strong-Coupling Flow Audit.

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
    measure_phase24c_balaban_inductive_block_spin_effective_action_and_error_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5131),
        (8, 6.0, 5132),
        (12, 6.0, 5133),
        (16, 5.6, 5134),
        (16, 6.0, 5135),
        (16, 6.4, 5136),
    ]
    results: List[Dict[str, Any]] = []
    for L0, beta, seed in configs:
        print(f"[Probe 513] Running L0={L0}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase24c_balaban_inductive_block_spin_effective_action_and_error_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        e_chain = " -> ".join(f"{r['balaban_error_e_k']:.5f}" for r in res["scale_rows"])
        b_chain = " -> ".join(f"{r['beta_eff_k']:.2f}" for r in res["scale_rows"])
        print(
            f"  -> ok={res['phase24c_verified']} E=[{e_chain}] beta_eff=[{b_chain}] "
            f"H_coarse_min={min(r['h_coarse_k'] for r in res['scale_rows'])}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase24c_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_513",
        "phase": "Phase 24C (Quartet XXI, Part 3)",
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
    out_path = out_dir / "probe_513_native_su3_4d_phase24c_balaban_inductive_block_spin_effective_action_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 513] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
