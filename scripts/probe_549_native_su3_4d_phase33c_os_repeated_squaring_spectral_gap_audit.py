"""
Probe 549 (Phase 33C — Stage 11B, Quartet XXX, Part 3):
Pure-Mathlib Quantitative OS2 + OS4 Reflection Repeated-Squaring Spectral-Gap Extraction
on wilsonExpect4D across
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
    measure_phase33c_os_reflection_repeated_squaring_spectral_gap_extraction_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5491),
        (8, 6.0, 5492),
        (12, 5.6, 5493),
        (12, 6.0, 5494),
        (16, 6.0, 5495),
        (16, 6.4, 5496),
    ]
    rows = []
    for L, beta, seed in grid:
        res = measure_phase33c_os_reflection_repeated_squaring_spectral_gap_extraction_4d(
            L=L, beta=beta, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=seed
        )
        rows.append(res)
        print(
            f"[Probe 549] L={L:2d} ({res['n_cells']:5d} cells) beta={beta:.1f} | "
            f"BC={res['e_iter_binet_cauchy_step']:.4f} RSQ={res['e_iter_repeated_squaring_energy']:.4f} "
            f"bc_err={res['binet_cauchy_step_err']:.2e} sq_err={res['repeated_squaring_identity_err']:.2e} "
            f"sec={res['repeated_squaring_section_err']:.2e} | pass={res['phase33c_verified']}",
            flush=True,
        )

    all_pass = all(r["phase33c_verified"] for r in rows)
    payload = {
        "probe": "probe_549_native_su3_4d_phase33c_os_repeated_squaring_spectral_gap_audit",
        "phase": "33C (Stage 11B — Quartet XXX, Part 3: Pure-Mathlib OS Reflection Repeated-Squaring Extraction)",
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
        "n_pass": sum(1 for r in rows if r["phase33c_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_549_native_su3_4d_phase33c_os_repeated_squaring_spectral_gap_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_549_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
