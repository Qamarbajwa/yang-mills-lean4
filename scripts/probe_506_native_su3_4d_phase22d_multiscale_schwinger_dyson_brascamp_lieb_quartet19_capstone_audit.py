"""
Probe 506: Native 4D SU(3) Phase 22D (Quartet XIX Grand Capstone) — Multi-Scale
16^4 -> 8^4 -> 4^4 Synthesis of Schwinger-Dyson SU(3) Casimir Loop Coercivity, Brascamp-Lieb
Log-Concave Covariance Contraction, Volume-Uniform Polymer Free-Energy Convergence & 4-Channel
Master Lyapunov M19(k) across {(8, 5.6), (8, 6.0), (16, 5.6), (16, 6.0), (16, 6.4)}.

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
    measure_phase22d_multiscale_schwinger_dyson_brascamp_lieb_free_energy_quartet19_capstone_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5061),
        (8, 6.0, 5062),
        (16, 5.6, 5063),
        (16, 6.0, 5064),
        (16, 6.4, 5065),
    ]

    results: List[Dict[str, Any]] = []
    for L0, beta, seed in configs:
        print(f"[Probe 506] Running L0={L0}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase22d_multiscale_schwinger_dyson_brascamp_lieb_free_energy_quartet19_capstone_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            alpha_block=0.35,
            n_therm=8,
            n_meas=6,
            seed=seed,
        )
        rows = res["scale_rows"]
        p_seq = " -> ".join(f"{r['p_mixed_polymer_k']:.5f}" for r in rows)
        m_seq = " -> ".join(f"{r['master_lyapunov_m19']:.5f}" for r in rows)
        print(
            f"  -> ok={res['phase22d_verified']} p=[{p_seq}] M19=[{m_seq}] "
            f"tele={res['master_lyapunov_m19_telescoping_err']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase22d_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_506",
        "phase": "Phase 22D (Quartet XIX Grand Capstone)",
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
    out_path = out_dir / "probe_506_native_su3_4d_phase22d_multiscale_schwinger_dyson_brascamp_lieb_quartet19_capstone_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 506] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
