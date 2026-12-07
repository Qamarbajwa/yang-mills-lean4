"""
Probe 548 (Phase 33B — Stage 11A, Quartet XXX, Part 2):
Concrete wilsonHaar4D Strong-Coupling Slice Transfer Kernel & Discharging YM270's
Abstract (T, h_gap) Premise across (L, beta) in
{(8, 5.6), (8, 6.0), (12, 5.6), (12, 6.0), (16, 6.0), (16, 6.4)}
plus strong-coupling verification at beta_sc in {0.20, 0.40, 0.50}.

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
    measure_phase33b_concrete_strong_coupling_slice_transfer_ym270_discharge_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 0.20, 5481),
        (8, 6.0, 0.40, 5482),
        (12, 5.6, 0.50, 5483),
        (12, 6.0, 0.50, 5484),
        (16, 6.0, 0.40, 5485),
        (16, 6.4, 0.50, 5486),
    ]
    rows = []
    for L, beta, beta_sc, seed in grid:
        res = measure_phase33b_concrete_strong_coupling_slice_transfer_ym270_discharge_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, beta_sc=beta_sc, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 548] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} beta_sc={beta_sc:.2f} | "
            f"Delta_sc={res['delta_sc_gap_floor']:.4f} res56={res['e_iter_five_sixths_reserve']:.2f} "
            f"decomp={res['sc_transfer_decomp_err']:.2e} sec={res['sc_transfer_section_err']:.2e} "
            f"| pass={res['phase33b_verified']}",
            flush=True,
        )

    all_pass = all(r["phase33b_verified"] for r in rows)
    payload = {
        "probe": "probe_548_native_su3_4d_phase33b_concrete_strong_coupling_transfer_ym270_audit",
        "phase": "33B (Stage 11A — Quartet XXX, Part 2: Strong-Coupling Slice Transfer Kernel & YM270 Discharge)",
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
        "n_pass": sum(1 for r in rows if r["phase33b_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_548_native_su3_4d_phase33b_concrete_strong_coupling_transfer_ym270_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_548_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
