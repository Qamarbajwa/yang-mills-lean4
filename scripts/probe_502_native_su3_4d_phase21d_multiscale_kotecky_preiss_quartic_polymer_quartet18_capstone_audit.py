"""
Probe 502: Native 4D SU(3) Phase 21D (Quartet XVIII Grand Capstone) — Multi-Scale
16^4 -> 8^4 -> 4^4 Synthesis of 24-Neighbor Quartic Kotecky-Preiss Polymer Contraction,
Arbitrary-Horizon Projective Cauchy Headroom, Master 5-Pillar + 3-Flag Concordance &
4-Component Master Lyapunov Functional M18(k) across {(8, 5.6), (8, 6.0), (16, 5.6), (16, 6.0), (16, 6.4)}.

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
    measure_phase21d_multiscale_kotecky_preiss_quartic_polymer_rg_and_quartet18_capstone_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5021),
        (8, 6.0, 5022),
        (16, 5.6, 5023),
        (16, 6.0, 5024),
        (16, 6.4, 5025),
    ]

    results: List[Dict[str, Any]] = []
    for L0, beta, seed in configs:
        print(f"[Probe 502] Running L0={L0}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase21d_multiscale_kotecky_preiss_quartic_polymer_rg_and_quartet18_capstone_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            alpha_block=0.35,
            n_therm=8,
            n_meas=6,
            seed=seed,
        )
        rows = res["scale_rows"]
        w_seq = " -> ".join(f"{r['w_kp_4']:.6f}" for r in rows)
        m_seq = " -> ".join(f"{r['master_lyapunov_m18']:.5f}" for r in rows)
        print(
            f"  -> ok={res['phase21d_verified']} w_KP4=[{w_seq}] "
            f"M18=[{m_seq}] hdr={res['projective_cauchy_headroom']:.5f} "
            f"tele={res['master_lyapunov_m18_telescoping_err']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase21d_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_502",
        "phase": "Phase 21D (Quartet XVIII Grand Capstone)",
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
    out_path = out_dir / "probe_502_native_su3_4d_phase21d_multiscale_kotecky_preiss_quartic_polymer_quartet18_capstone_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 502] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
