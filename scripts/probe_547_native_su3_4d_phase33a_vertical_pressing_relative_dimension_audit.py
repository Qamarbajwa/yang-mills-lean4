"""
Probe 547 (Phase 33A — Quartet XXX Kickoff — RB_013 + WitnessBoundSUN3Tier2HorizonLock):
Vertical-Pressing (gamma_perp = 27/20 = 1.35) Anisotropic 6-Plane Action Coercivity
S_pressed - S_6 = (329/400) * S_vert >= 0, Relative-Dimension Partition 4*6=24 / 2+24=26 /
4+(8+6+6+2)=26, Critical Nozzle Photon Masslessness 1 - (20/27)*(27/20) = 0, and
Untruncated wilsonExpect4D Gauge-Section Equivalence across
(L, beta) in {(8, 5.6), (8, 6.0), (12, 5.6), (12, 6.0), (16, 6.0), (16, 6.4)}.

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
    measure_phase33a_vertical_pressing_relative_dimension_string_quantum_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5471),
        (8, 6.0, 5472),
        (12, 5.6, 5473),
        (12, 6.0, 5474),
        (16, 6.0, 5475),
        (16, 6.4, 5476),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase33a_vertical_pressing_relative_dimension_string_quantum_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 547] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"E_pr={res['e_s_pressed_bochner']:.2f} exc={res['e_pressing_excess_329_400']:.2f} "
            f"id_err={res['pressing_excess_identity_err']:.2e} sec={res['pressed_bochner_section_err']:.2e} "
            f"| pass={res['phase33a_verified']}",
            flush=True,
        )

    all_pass = all(r["phase33a_verified"] for r in rows)
    payload = {
        "probe": "probe_547_native_su3_4d_phase33a_vertical_pressing_relative_dimension_audit",
        "phase": "33A (Quartet XXX Kickoff — RB_013 + WitnessBoundSUN3Tier2HorizonLock)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "flag1a_finite_L_mathlib_haar_bochner_equivalence_witness_bound": True,
            "flag1b_continuum_frechet_minlos_measure_hypothesis41_proved": False,
            "flag2_uniform_L_crossover_analytic_transfer_gap_proved": False,
            "flag3_continuum_R4_wightman_mass_gap_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase33a_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_547_native_su3_4d_phase33a_vertical_pressing_relative_dimension_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_547_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
