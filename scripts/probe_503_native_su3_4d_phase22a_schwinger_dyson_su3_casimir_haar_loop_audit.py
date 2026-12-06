"""
Probe 503: Native 4D SU(3) Phase 22A (Quartet XIX Kickoff) — Schwinger-Dyson Makeenko-Migdal
SU(3) Casimir Haar Loop Coercivity C_2(SU(3)) = 4/3, Analytical First-Moment Plaquette Chordal
Bound & Tadpole Link Positivity Floor across L in {8, 12, 16}.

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
    measure_phase22a_schwinger_dyson_su3_casimir_haar_loop_coercivity_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5031),
        (8, 6.0, 5032),
        (12, 5.6, 5033),
        (12, 6.0, 5034),
        (16, 6.0, 5035),
        (16, 6.4, 5036),
    ]

    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 503] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase22a_schwinger_dyson_su3_casimir_haar_loop_coercivity_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase22a_verified']} s_bar={res['s_chord_bar']}<={res['sd_casimir_upper']} "
            f"u0^4={res['u0_4_tadpole']}>={res['tadpole_floor']} p1={res['p_emp_1']}<=r_SD={res['r_sd']} "
            f"w24={res['w_joint_24']} kmin={res['kappa_weyl_min']} bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["phase22a_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_503",
        "phase": "Phase 22A (Quartet XIX Kickoff)",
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
    out_path = out_dir / "probe_503_native_su3_4d_phase22a_schwinger_dyson_su3_casimir_haar_loop_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 503] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
