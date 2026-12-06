"""
Probe 509: Native 4D SU(3) Phase 23C (Quartet XX, Part 3) — Untruncated SU(3)
Weyl Alcove Vandermonde Integration Formula, Equilateral Z_3 Jacobian Peak 27/16
& Peter-Weyl L^2(SU(3)) Parseval Completeness without Mode Truncation Audit.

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
    measure_phase23c_untruncated_weyl_alcove_vandermonde_and_peter_weyl_l2_completeness_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5091),
        (8, 6.0, 5092),
        (12, 5.6, 5093),
        (12, 6.0, 5094),
        (16, 6.0, 5095),
        (16, 6.4, 5096),
    ]
    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 509] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase23c_untruncated_weyl_alcove_vandermonde_and_peter_weyl_l2_completeness_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase23c_verified']} weyl_err={res['weyl_vandermonde_alcove_err']:.2e} "
            f"adj_err={res['peter_weyl_adjoint_decomp_err']:.2e} "
            f"parseval_err={res['parseval_untruncated_err']:.2e} "
            f"tau_PW={res['peter_weyl_tail_fraction']} kmin={res['kappa_weyl_min']} "
            f"bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase23c_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_509",
        "phase": "Phase 23C (Quartet XX, Part 3)",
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
    out_path = out_dir / "probe_509_native_su3_4d_phase23c_untruncated_weyl_alcove_and_peter_weyl_l2_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 509] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
