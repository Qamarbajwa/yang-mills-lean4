"""
Probe 507: Native 4D SU(3) Phase 23A (Quartet XX Kickoff) — Rooted Maximal-Tree Axial Gauge
Gribov-Free Quotient Equivalence 4*L^4 = (L^4 - 1) + (3*L^4 + 1), Machine-Precision Plaquette /
Weierstrass / Glueball Invariance & Weyl-Zwanziger Fundamental Modular Domain Coercivity across
L in {8, 12, 16}.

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
    measure_phase23a_maximal_tree_axial_gauge_gribov_free_quotient_and_zwanziger_coercivity_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5071),
        (8, 6.0, 5072),
        (12, 5.6, 5073),
        (12, 6.0, 5074),
        (16, 6.0, 5075),
        (16, 6.4, 5076),
    ]

    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 507] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase23a_maximal_tree_axial_gauge_gribov_free_quotient_and_zwanziger_coercivity_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase23a_verified']} tree={res['n_tree_links']} phys={res['n_phys_links']} "
            f"id_err={res['tree_link_identity_err']:.2e} inv_err={res['maximal_tree_gauge_invariance_err']:.2e} "
            f"H_Zw_min={res['h_zwanziger_min']}>=kmin={res['kappa_weyl_min']} bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase23a_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_507",
        "phase": "Phase 23A (Quartet XX Kickoff)",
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
    out_path = out_dir / "probe_507_native_su3_4d_phase23a_maximal_tree_gribov_free_zwanziger_coercivity_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 507] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
