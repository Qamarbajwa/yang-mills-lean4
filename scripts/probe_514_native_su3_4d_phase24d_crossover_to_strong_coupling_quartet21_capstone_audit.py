"""
Probe 514: Native 4D SU(3) Phase 24D (Quartet XXI Grand Capstone) — Multi-Scale
16^4 -> 8^4 -> 4^4 Crossover-to-Strong-Coupling Transfer-Matrix Gap Synthesis,
Stage-2 Flag-2 Lyapunov M_21(k) Telescoping & Obstruction Ledger Audit.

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
    measure_phase24d_crossover_to_strong_coupling_transfer_gap_quartet21_capstone_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5141),
        (8, 6.0, 5142),
        (16, 5.6, 5143),
        (16, 6.0, 5144),
        (16, 6.4, 5145),
    ]
    results: List[Dict[str, Any]] = []
    for L0, beta, seed in configs:
        print(f"[Probe 514] Running L0={L0}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase24d_crossover_to_strong_coupling_transfer_gap_quartet21_capstone_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            n_meas=6,
            seed=seed,
        )
        gap_chain = " -> ".join(f"{r['delta_cross_unif_k']:.4f}" for r in res["scale_rows"])
        m21_chain = " -> ".join(f"{r['master_lyapunov_m21']:.4f}" for r in res["scale_rows"])
        print(
            f"  -> ok={res['phase24d_verified']} Delta_cross=[{gap_chain}] "
            f"M21=[{m21_chain}] tele={res['master_lyapunov_m21_telescoping_err']:.1e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase24d_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_514",
        "phase": "Phase 24D (Quartet XXI Grand Capstone)",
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
    out_path = out_dir / "probe_514_native_su3_4d_phase24d_crossover_to_strong_coupling_quartet21_capstone_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 514] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
