"""
Probe 531 (Phase 29A — Quartet XXVI Kickoff):
Parameter-Free Two-Configuration Ginibre Replica Gibbs Variance Identity,
Intrinsic Replica Boltzmann Product Coercivity & Independent Two-Replica
Gauge Invariance on 4D SU(3) across L in {8, 12, 16}.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import (
    measure_phase29a_two_config_ginibre_replica_gibbs_variance_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5311),
        (8, 6.0, 5312),
        (12, 5.6, 5313),
        (12, 6.0, 5314),
        (16, 6.0, 5315),
        (16, 6.4, 5316),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase29a_two_config_ginibre_replica_gibbs_variance_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 531] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"V_rep={res['v_rep_global']:.1f} ginibre_err={res['ginibre_replica_variance_identity_err']:.2e} "
            f"b2_viol={res['n_boltzmann_product_violations']} gi={res['v_rep_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} | pass={res['phase29a_verified']}",
            flush=True,
        )

    all_pass = all(r["phase29a_verified"] for r in rows)
    payload = {
        "probe": "probe_531_native_su3_4d_phase29a_two_config_ginibre_replica_gibbs_variance_audit",
        "phase": "29A (Quartet XXVI Kickoff)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase29a_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_531_native_su3_4d_phase29a_two_config_ginibre_replica_gibbs_variance_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_531_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
