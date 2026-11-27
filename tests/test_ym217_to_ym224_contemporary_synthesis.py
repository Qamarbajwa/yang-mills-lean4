"""Deterministic Regression Suite for YM217-YM224, Probes 8-9, and Unified Pipeline Monograph."""

from __future__ import annotations

import json
import pathlib
import re

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
BLUEPRINT_DIR = REPO_ROOT / "formal" / "yang_mills_blueprint"
CERTS_DIR = BLUEPRINT_DIR / "YangMillsBlueprint" / "Certificates"
MONOGRAPH_TEX = REPO_ROOT / "paper" / "YANG_MILLS_UNIFIED_PIPELINE_MONOGRAPH.tex"


EXPECTED_CERTS = {
    "YM217_Symmetric4PlaneTEKLargeNContractionAndPfaffianCert.lean": [
        "ym217_skew_flux_pfaffian_and_orthogonal_tori_interlock",
        "ym217_tek_quadratic_rank_gap_and_thooft_uniform_contraction",
    ],
    "YM218_BorelFriedmanMorganG2FanoNonToralTwistGapCert.lean": [
        "ym218_g2_fano_commuting_automorphism_triple_verified",
        "ym218_centerless_g2_zero_mode_elimination_and_gap_four",
    ],
    "YM219_TomboulisYaffeHopfCenterVortexAndTwistDecouplingCert.lean": [
        "ym219_hopf_linked_center_vortex_area_law_and_removal_extinction",
        "ym219_tomboulis_yaffe_twist_decoupling_bridge",
    ],
    "YM220_SteinerYJunctionCKSPionHorizonAndSchurSeesawCert.lean": [
        "ym220_steiner_120_degree_baryon_y_junction_and_equilateral_ratio",
        "ym220_cks_rindler_weinberg_splitter_and_schur_seesaw",
    ],
    "YM221_SurfaceologyScaffoldedGluonZerosAndBalabanChartOverlapCert.lean": [
        "ym221_surfaceology_gluon_hidden_zeros_and_u1_vs_bcj",
        "ym221_balaban_deterministic_small_field_chart_overlap_and_partition",
    ],
    "YM222_AllIntegerRankDiophantineFourLinkTwistCert.lean": [
        "ym222_balanced_residue_and_sqrt_step_enclosure",
        "ym222_all_integer_rank_two_scale_diophantine_gap_and_contraction",
    ],
    "YM223_BorelFriedmanMorganF4AndE8NonToralTwistCert.lean": [
        "ym223_f4_non_toral_z3_cubed_commuting_triple_and_gap_three",
        "ym223_e8_non_toral_z5_cubed_commuting_triple_and_pentagonal_gap",
    ],
    "YM224_BalabanCompactFiberWeightAndSpanningTreeCycleCert.lean": [
        "ym224_balaban_compact_fiber_weight_bounds_and_lipschitz_stability",
        "ym224_boundary_grounded_spanning_tree_cycle_rank_and_gaussian_schur",
    ],
    "YM225_BakryEmeryGamma2HessianAndOllivierRicciDiamondCert.lean": [
        "ym225_bakry_emery_gamma2_poincare_and_curved_brascamp_lieb",
        "ym225_ollivier_ricci_sachs_antifocusing_and_cocycle_gluing",
    ],
    "YM226_FourManifoldTraceFreeEinsteinGapAndHypersymplecticCert.lean": [
        "ym226_four_manifold_trace_free_einstein_gap_and_scale_invariance",
        "ym226_donaldson_hypersymplectic_gram_to_hyperkahler_triple",
    ],
    "YM227_ChargedSpacetimePenroseAndSyntheticTCDStabilityCert.lean": [
        "ym227_charged_spacetime_penrose_and_reissner_nordstrom_rigidity",
        "ym227_synthetic_tcd_c0_shockwave_limit_stability",
    ],
    "YM228_WholeTorusHolonomyCycleRankAndSmoothBandGluingCert.lean": [
        "ym228_closed_donut_betti_cycle_jump_and_nonabelian_closing_holonomy",
        "ym228_open_band_germ_continuity_and_deriv_gluing",
    ],
    "YM229_MuonG2ThreeWindowHVPAndLuscherTorusMassShiftCert.lean": [
        "ym229_muon_g2_three_window_partition_of_unity_and_bmt_magic_gamma",
        "ym229_luscher_around_the_donut_equilateral_mass_convergence",
    ],
}


def test_ym217_to_ym224_certificates_zero_placeholder_and_wired() -> None:
    root_lean = (BLUEPRINT_DIR / "YangMillsBlueprint.lean").read_text(encoding="utf-8")
    verify_no_traps = (BLUEPRINT_DIR / "YangMillsBlueprint" / "VerifyNoTraps.lean").read_text(encoding="utf-8")

    for filename, thm_names in EXPECTED_CERTS.items():
        path = CERTS_DIR / filename
        assert path.exists(), f"Missing certificate {filename}"
        src = path.read_text(encoding="utf-8")
        # Strip comments before scanning for forbidden tokens
        code_only = re.sub(r"/-.*?-/", "", src, flags=re.S)
        code_only = re.sub(r"--[^\n]*", "", code_only)
        assert not re.search(r"\b(?:sorry|admit|axiom)\b", code_only), f"Forbidden token in {filename}"

        mod_stem = filename[:-5]
        assert f"import YangMillsBlueprint.Certificates.{mod_stem}" in root_lean
        assert f"import YangMillsBlueprint.Certificates.{mod_stem}" in verify_no_traps
        for thm in thm_names:
            assert f"theorem {thm}" in src
            assert thm in verify_no_traps


def test_probes_8_and_9_verified_finite_and_open_horizon() -> None:
    p8_path = REPO_ROOT / "probes" / "probe_ym_v2_tek_g2_hopf_steiner_and_bootstrap.json"
    p9_path = REPO_ROOT / "probes" / "probe_ym222_to_ym224_all_n_f4_e8_and_balaban_fiber.json"
    p10_path = REPO_ROOT / "probes" / "probe_ym225_to_ym227_curved_bridge_ricci_and_vortex.json"
    p11_path = REPO_ROOT / "probes" / "probe_ym228_to_ym229_whole_donut_continuity_and_muon_g2.json"
    assert p8_path.exists() and p9_path.exists() and p10_path.exists() and p11_path.exists()

    p8 = json.loads(p8_path.read_text(encoding="utf-8"))
    p9 = json.loads(p9_path.read_text(encoding="utf-8"))
    p10 = json.loads(p10_path.read_text(encoding="utf-8"))
    p11 = json.loads(p11_path.read_text(encoding="utf-8"))
    assert p8["all_pass"] is True
    assert p9["all_pass"] is True
    assert p10["all_pass"] is True
    assert p11["all_pass"] is True
    assert p11["status"] == "verified-finite"
    assert p11["open_horizon_lock"] == "STRICTLY OPEN"
    assert p11["ym229_muon_g2_three_window_bridge"]["exp_minus_sm_tension_sigma"] < 1.0
    assert p10["status"] == "verified-finite"
    assert p10["open_horizon_lock"] == "STRICTLY OPEN"
    assert p10["track_a_gravity_and_vortex_light"]["caustic_without_sachs_twist"] is True
    assert p10["track_a_gravity_and_vortex_light"]["caustic_with_sachs_twist"] is False
    assert p10["track_b_ollivier_ricci_and_cocycle"]["lorentz_cocycle_err"] < 1e-14
    assert p10["track_b_4d_einstein_hypersymplectic_penrose_tcd"]["donaldson_hyperkahler_cholesky_err"] < 1e-14
    assert p9["status"] == "verified-finite"
    assert p9["open_horizon_lock"] == "STRICTLY OPEN"
    assert p9["ym222_all_integer_sun"]["min_n_times_lambda_min"] >= 8.0
    assert p9["ym223_centerless_f4_e8"]["f4_zero_modes"] == 0
    assert p9["ym223_centerless_f4_e8"]["f4_dim"] == 52
    assert p9["ym223_centerless_f4_e8"]["e8_zero_modes"] == 0
    assert p9["ym223_centerless_f4_e8"]["e8_dim"] == 248


def test_monograph_contemporary_terminology_and_author_only_rules() -> None:
    tex = MONOGRAPH_TEX.read_text(encoding="utf-8")
    assert re.findall(r"(?i)\b(?:rosetta|tare|taring|tared|bowl)\b", tex) == []
    header = tex.split(r"\begin{abstract}")[0]
    assert r"\author{Qamar Munawer}" in header
    assert re.findall(r"(?i)\b(?:university|institute|department|email|@)\b", header) == []
    assert "ai is being used as a tool" in tex
    assert (REPO_ROOT / "paper" / "YANG_MILLS_UNIFIED_PIPELINE_MONOGRAPH.pdf").exists()
