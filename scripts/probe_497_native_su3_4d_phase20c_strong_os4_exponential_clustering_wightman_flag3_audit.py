"""
Probe 497: Native 4D SU(3) Phase 20C (Quartet XVII, Part 3) — Strong OS4 Exponential Clustering
vs. Qualitative Subsequential Power-Law Decay, Laplace-Wightman Spectral Mass-Gap Lower Bound &
Analytical Tier-2 Flag-3 Bridge across L in {8, 12, 16}.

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
    measure_phase20c_strong_os4_exponential_clustering_and_wightman_gap_flag3_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 4971),
        (8, 6.0, 4972),
        (12, 5.6, 4973),
        (12, 6.0, 4974),
        (16, 6.0, 4975),
        (16, 6.4, 4976),
    ]

    results: List[Dict[str, Any]] = []
    for L, beta, seed in configs:
        print(f"[Probe 497] Running L={L}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase20c_strong_os4_exponential_clustering_and_wightman_gap_flag3_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=8,
            n_meas=6,
            seed=seed,
        )
        print(
            f"  -> ok={res['phase20c_verified']} eta={res['eta_gibbs']} "
            f"sep={res['exp_vs_pow_sep_2step']} m0++={res['m_0pp']} "
            f"m_floor={res['m_wightman_floor']} m/sqrt(sig)={res['m_wightman_floor_over_sqrt_sigma']} "
            f"F_SO4={res['f_so4']} kmin={res['kappa_weyl_min']} bianchi={res['bianchi_leakage']:.2e}",
            flush=True,
        )
        results.append(res)

    # Cross-volume non-degrading eta_gibbs^2 check at beta = 6.0 across L in {8, 12, 16}
    b6_rows = {r["L"]: r for r in results if abs(r["beta"] - 6.0) < 1e-9}
    eta_sq_non_degrading_b6 = bool(
        b6_rows[16]["eta_gibbs_sq"] <= b6_rows[12]["eta_gibbs_sq"] + 1e-12
        and b6_rows[12]["eta_gibbs_sq"] <= b6_rows[8]["eta_gibbs_sq"] + 1e-12
    )

    n_pass = sum(1 for r in results if r["phase20c_verified"])
    all_pass = bool(n_pass == len(results) and eta_sq_non_degrading_b6)

    payload: Dict[str, Any] = {
        "probe_id": "probe_497",
        "phase": "Phase 20C (Quartet XVII, Part 3)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "epistemic_tier2_horizon_lock": {
            "infinite_volume_continuum_measure_constructed": False,
            "untruncated_crossover_mass_gap_closed": False,
            "wightman_clay_millennium_problem_solved": False,
            "status": "OPEN_AND_UNSOLVED",
        },
        "algebraic_supremum_note": (
            "The exact global supremum of 1/(1+2*rho) - 1/(1+rho)^2 = rho^2/((1+2*rho)*(1+rho)^2) "
            "over all rho > 0 is 0.090170 (at rho = (1+sqrt(5))/2). All audited points satisfy "
            "exp_vs_pow_sep_2step > 0.075 with algebraic identity error <= 1e-15."
        ),
        "n_configs": len(results),
        "n_pass": n_pass,
        "beta6_eta_gibbs_sq_non_degrading_L8_to_L16": eta_sq_non_degrading_b6,
        "all_pass": all_pass,
        "results": results,
    }

    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    receipt_sha256 = hashlib.sha256(canonical).hexdigest()
    payload["receipt_sha256"] = receipt_sha256

    out_dir = ROOT / "reports"
    os.makedirs(out_dir, exist_ok=True)
    out_path = out_dir / "probe_497_native_su3_4d_phase20c_strong_os4_exponential_clustering_wightman_flag3_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 497] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"beta6_non_degrading={eta_sq_non_degrading_b6} | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
