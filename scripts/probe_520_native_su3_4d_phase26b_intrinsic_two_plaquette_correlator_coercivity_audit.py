"""
Probe 520 (Phase 26B — Quartet XXIII, Part 2):
Parameter-Free Intrinsic Two-Plaquette Correlator Cauchy-Schwarz Coercivity,
Parallelogram Energy Conservation, OS3 Permutation Symmetry & Intrinsic Polymer Dimer
Activity on 4D SU(3) Maximal-Tree Quotient U^{tree} across L in {8, 12, 16}.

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
    measure_phase26b_intrinsic_two_plaquette_correlator_coercivity_and_dimer_functional_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5201),
        (8, 6.0, 5202),
        (12, 5.6, 5203),
        (12, 6.0, 5204),
        (16, 6.0, 5205),
        (16, 6.4, 5206),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase26b_intrinsic_two_plaquette_correlator_coercivity_and_dimer_functional_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=8, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 520] L={L:2d} beta={beta:.1f} | "
            f"C12={res['c12_time_mean']:.4f} E12={res['e12_time_mean']:.4f} dimerW4={res['dimer_w4_mean']:.4f} | "
            f"viol={res['n_cauchy_schwarz_violations']} para={res['parallelogram_err']:.2e} "
            f"os3={res['os3_perm_err']:.1e} gi={res['c12_gauge_inv_err']:.2e} "
            f"kmin={res['kappa_weyl_min']:.4f} bianchi={res['bianchi_leakage']:.2e} | pass={res['phase26b_verified']}",
            flush=True,
        )

    all_pass = all(r["phase26b_verified"] for r in rows)
    payload = {
        "probe": "probe_520_native_su3_4d_phase26b_intrinsic_two_plaquette_correlator_coercivity_audit",
        "phase": "26B (Quartet XXIII, Part 2)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase26b_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_520_native_su3_4d_phase26b_intrinsic_two_plaquette_correlator_coercivity_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_520_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
