#!/usr/bin/env python3
"""
Probe 90 (YM340): Milestone 340 Master Synthesis across all 10 explicit finite-operator
certificates YM331-YM340 (Probes 81-89) covering Conditions 1-3 and the |Q| >= 1 vs. Q = 0
dichotomy, with explicit false-positive controls and Rule 3 epistemic demarcation.
"""

from __future__ import annotations

import json
from pathlib import Path

from probe_ym335_milestone_explicit_matrix_casimir_729_and_operator_synthesis import run_probe_ym335
from probe_ym336_explicit_4d_cellular_cochain_bianchi_cube_and_t42_rank_nullity import run_probe_ym336
from probe_ym337_explicit_fin3_weyl_vandermonde_27_peak_and_log27_entropy import run_probe_ym337
from probe_ym338_explicit_fin_n_modes_spectral_expansion_and_schwinger_clustering import run_probe_ym338
from probe_ym339_explicit_fin3_hodge_bogomolny_and_inflationary_graceful_exit import run_probe_ym339


def run_probe_ym340() -> dict:
    p85 = run_probe_ym335()  # Runs YM331-YM335 (Probes 81-84 + Milestone 85)
    p86 = run_probe_ym336()
    p87 = run_probe_ym337()
    p88 = run_probe_ym338()
    p89 = run_probe_ym339()

    # Adversarial false-positive controls:
    # 1. Scalar center omega * I_3 has chi_8 = 1.0 > 1/8 and J_Weyl = 0 < 27 -> must be rejected
    # 2. Unknotted Q = 0 branch has topological floor 0 (no instanton action protection) -> must be distinguished
    scalar_rejected = p85["scalar_center_rejected_as_expected"] and (p87["scalar_center_weyl_density"] == 0.0)
    unknotted_q0_distinguished = p89["unknotted_q_zero_max"] == 0.0 and p89["min_topological_action_ge1"] >= 2.0 - 1e-12
    false_positive_gate_triggered = p85["false_positive_gate_triggered"] or (not scalar_rejected) or (not unknotted_q0_distinguished)

    all_pillars_pass = (
        p85["all_checks_pass"]
        and p86["all_checks_pass"]
        and p87["all_checks_pass"]
        and p88["all_checks_pass"]
        and p89["all_checks_pass"]
    )
    all_checks_pass = all_pillars_pass and (not false_positive_gate_triggered)

    return {
        "certificate": "YM340_MilestoneCompleteExplicitOperatorMatrixCochainVandermondeSpectralSynthesisCert",
        "probe": "Probe 90",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "open_horizon_note": "Hypothesis 4.1 uniform (a -> 0, L -> infinity) Wilson-Haar continuum limit remains STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "false_positive_gate_triggered": false_positive_gate_triggered,
        "scalar_center_rejected": scalar_rejected,
        "unknotted_q0_distinguished": unknotted_q0_distinguished,
        "decade_pillars_pass": {
            "ym331_matrix_trace": p85["pillar_ym331_pass"],
            "ym332_gell_mann_casimir": p85["pillar_ym332_pass"],
            "ym333_729_partition": p85["pillar_ym333_pass"],
            "ym334_n_block_coercivity": p85["pillar_ym334_pass"],
            "ym335_milestone_synthesis": p85["all_checks_pass"],
            "ym336_cochain_bianchi_rank_nullity": p86["all_checks_pass"],
            "ym337_weyl_vandermonde_27_peak": p87["all_checks_pass"],
            "ym338_spectral_expansion_clustering": p88["all_checks_pass"],
            "ym339_bogomolny_and_3stage_exit": p89["all_checks_pass"],
        },
        "key_metrics": {
            "t42_svd_ranks": p86["svd_ranks"],
            "t42_betti": p86["betti_numbers"],
            "weyl_peak": p87["cartan_clock_weyl_peak"],
            "weyl_entropy_3ln3": p87["cartan_log27_entropy"],
            "spectral_max_exp_violation": p88["max_exp_clustering_violation"],
            "bogomolny_min_action_ge1": p89["min_topological_action_ge1"],
            "mass_gap_floor_ln_4096_625": p85["mass_gap_floor_ln_4096_625"],
        },
    }


if __name__ == "__main__":
    result = run_probe_ym340()
    out_path = Path("probes/probe_ym340_milestone_complete_explicit_operator_decalogue_synthesis.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
