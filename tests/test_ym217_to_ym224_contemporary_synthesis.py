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
    "YM230_HopfFibrationRanadaHopfionAndBerrySpinOrbitCert.lean": [
        "ym230_hopf_fibration_norm_sq_u1_phase_invariance_and_disjoint_fibers",
        "ym230_null_hopfion_poynting_and_abelian_vs_nonabelian_boundary",
    ],
    "YM231_IntermediateWindowFiniteCoverAndJointContinuumLuscherCert.lean": [
        "ym231_intermediate_window_lipschitz_cover_and_flow_uv_bound",
        "ym231_joint_symanzik_luscher_continuum_torus_envelope_and_pinning",
    ],
    "YM232_ExactClayWightmanAndOSAxiomaticInterfacesCert.lean": [
        "ym232_smearing_radius_vanishes_unconditional",
        "ym232_euclidean_time_reflection_isometry_and_minkowski_mass_shell",
    ],
    "YM233_GNSHilbertQuotientSemigroupAndMassGapTransferCert.lean": [
        "ym233_gns_null_orthogonal_and_strict_quotient_positivity",
        "ym233_os4_exponential_clustering_transfers_to_spectral_gap",
    ],
    "YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert.lean": [
        "ym234_plaquette_gauge_covariance_and_action_invariance",
        "ym234_wilson_partition_haar_open_ball_positivity_and_upper_one",
    ],
    "YM235_StrongCouplingClusterAndShenZhuLangevinRicciGapCert.lean": [
        "ym235_center_twist_invariance_and_polyakov_zero_expectation",
        "ym235_shen_zhu_zhu_langevin_bakry_emery_ricci_mass_gap",
    ],
    "YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert.lean": [
        "ym236_normalized_wilson_expectation_and_peierls_large_field_bound",
        "ym236_even_torus_time_reflection_involutive_and_hinge_os3_positivity",
    ],
    "YM237_ClassicalSONAndSpNStiefelWhitneyTwistGapCert.lean": [
        "ym237_son_walsh_sign_quadruple_gap_and_witten_n17_obstruction",
        "ym237_spn_quaternionic_pauli_center_twist_symmetric_gap",
    ],
    "YM238_ExceptionalE6AndE7TrinificationAndOctonionicTwistCert.lean": [
        "ym238_e6_trinification_commuting_triple_78d_and_gap_three",
        "ym238_e7_su3_su6_center_twisted_triple_133d_and_gap_one",
    ],
    "YM239_MakeenkoMigdalPosSemidefLoopBootstrapCert.lean": [
        "ym239_identity_posdef_interior_and_convex_cone_closure",
        "ym239_three_loop_moment_determinant_and_plaquette_bootstrap",
    ],
    "YM240_RationalBesselCharacterAnd2x2BlockIntervalEnclosureCert.lean": [
        "ym240_rational_bessel_character_ratio_and_4d_dobrushin_strong_window",
        "ym240_rational_pade_flowed_crossover_contraction_ceiling",
    ],
    "YM241_MinimalClayContinuumReductionAndOpenFrontierCert.lean": [
        "ym241_minimal_clay_continuum_core_implies_wightman_mass_gap",
    ],
    "YM242_AllSONSignedCoxeterCliffordTwistGapCert.lean": [
        "ym242_universal_commuting_son_n17_obstruction",
        "ym242_signed_coxeter_clifford_eliminates_all_son_zero_modes",
        "ym242_coxeter_path_friedrichs_spectral_floor",
    ],
    "YM243_SchwingerDysonCoupledLoopBootstrapCert.lean": [
        "ym243_schwinger_dyson_coupled_quadratic_pinch_and_ribbon_width",
        "ym243_plaquette_variance_minor_and_two_sided_bootstrap_sandwich",
    ],
    "YM244_StrongCouplingRicciAndDobrushinJointIntervalCert.lean": [
        "ym244_joint_szz_ricci_and_dobrushin_strong_coupling_bridge",
        "ym244_cartan_killing_concrete_rational_strong_windows",
    ],
    "YM245_GiantStepSONOneOverNSpectralFloorCert.lean": [
        "ym245_div_mod_giant_baby_pointwise_poincare",
        "ym245_disjoint_giant_step_lanes_global_one_over_n_floor",
    ],
    "YM246_CenterlessConnectedGlueballDecayCert.lean": [
        "ym246_centerless_dobrushin_exponential_glueball_mass_floor",
        "ym246_centerless_g2_f4_e8_so17_glueball_decay_rates",
    ],
    "YM247_ThreeStageRGLandingInIRBasinReductionCert.lean": [
        "ym247_three_stage_rg_landing_in_ym244_basin_implies_wightman_mass_gap",
    ],
    "YM248_PerturbedIRBasinAndPolchinskiMultiscaleLSICert.lean": [
        "ym248_perturbed_ir_basin_dobrushin_181_182_and_glueball_stability",
        "ym248_multiscale_polchinski_lsi_amplification_and_entropy_chain",
    ],
    "YM249_MultistepRationalDecimationAndTruncatedLoopMergerCert.lean": [
        "ym249_multistep_rational_decimation_finite_landing_and_collar_sum",
        "ym249_cao_nissim_sheffield_truncated_master_loop_merger_bound",
    ],
    "YM250_HypercubicGlueballProjectorsAndContinuumOSBridgeCert.lean": [
        "ym250_hypercubic_six_component_glueball_orthogonal_projectors",
        "ym250_symanzik_2pp_multiplet_degeneracy_and_localized_ope_ursell",
    ],
    "YM251_AirtightPerturbedBasinThreeStageClayReductionCert.lean": [
        "ym251_perturbed_basin_multiplet_and_ope_implies_wightman_mass_gap",
    ],
    "YM252_TwoSidedLoopSandwichSemisimplePhotonExclusionAndOSBundleCert.lean": [
        "ym252_cns_two_sided_area_law_sandwich_and_otto_villani_polchinski_lsi",
        "ym252_semisimple_commutator_kills_maxwell_characters_and_os0_os3_os4_limits",
    ],
    "YM253_SinglePremiseMultiscaleGaugeKernelClayReductionCert.lean": [
        "ym253_single_multiscale_gauge_kernel_premise_implies_clay_wightman_mass_gap",
    ],
    "YM254_KerrRingSingularityAndToroidalErgoregionGeometryCert.lean": [
        "ym254_kerr_schild_ring_singularity_vs_schwarzschild_point",
        "ym254_pinched_toroidal_ergoregion_and_frame_dragging_swirl",
    ],
    "YM255_PenroseRobinsonNullCongruenceAndNestedTorusFoliationCert.lean": [
        "ym255_robinson_skew_null_congruence_throat_and_angular_momentum",
        "ym255_nested_clifford_torus_foliation_hole_clearance_and_sachs_barrier",
    ],
    "YM256_Spin2GravitationalHopfionWeylTendexVortexDoubleCopyCert.lean": [
        "ym256_weyl_tendex_vortex_symmetric_tracefree_and_petrov_null_invariants",
        "ym256_spin2_hopf_phase_doubling_and_helicity_quadrupling",
    ],
    "YM257_HodgeSelfDualAndPseudoscalar0mpProjectorsCert.lean": [
        "ym257_hodge_star_self_dual_and_anti_self_dual_six_projectors",
        "ym257_pseudoscalar_0mp_parity_odd_pontryagin_and_bogomolnyi_bound",
    ],
    "YM258_FourStageEnergyToGravityVirialEquivalenceCert.lean": [
        "ym258_poincare_laue_tolman_virial_equivalence_principle",
        "ym258_kerr_sagnac_c4_dimensional_bridge_and_four_stage_pipeline",
    ],
    "YM259_TomitaModularFlowAndKMSThermalTimeCert.lean": [
        "ym259_tomita_modular_operator_inversion_and_modular_hamiltonian",
        "ym259_kms_thermal_time_trace_swap_and_half_resolvent_bridge",
    ],
    "YM260_FiveLayerKerrZAMOLapsePhotonRingAndBlandfordZnajekCert.lean": [
        "ym260_five_layer_kerr_nesting_and_zamo_vs_static_clock_zeros",
        "ym260_kerr_photon_ring_spin_splitting_and_blandford_znajek_impedance",
    ],
    "YM261_NullConeTauberianClockRatioGaugeThresholdAndTraceExhaustionCert.lean": [
        "ym261_tauberian_clock_inversion_and_sen_gauge_threshold",
        "ym261_weyl_zero_point_quadratic_uv_and_sot_trace_cycling_gap",
    ],
    "YM262_KerrRingAntiverseCTCTorusKMSHalfShiftAndAlgebraicEREPRCert.lean": [
        "ym262_kerr_ring_disk_antiverse_repulsion_and_carter_ctc_torus",
        "ym262_kms_half_strip_tfd_mirror_squares_to_full_kms_swap",
        "ym262_sachs_vorticity_vs_surface_orthogonal_and_algebraic_erepr_null_states",
    ],
    "YM263_ClayObligationReductionToUVPolymerAndCrossoverCoreCert.lean": [
        "ym263_asymptotic_freedom_uv_polymer_discharges_nontriviality",
        "ym263_short_distance_two_point_discharges_excited_state_witness",
        "ym263_symanzik_dim6_hypercubic_anisotropy_forces_rotational_restoration",
        "ym263_minimal_uv_polymer_and_crossover_core_implies_ym253_and_clay_target",
    ],
    "YM264_DiagonalPersistenceGershgorinSchmidtAndProjectorCommutantCert.lean": [
        "ym264_virial_stress_and_flux_diagonalization",
        "ym264_strict_diagonal_dominance_coercivity_and_dobrushin_margin",
        "ym264_partial_trace_schmidt_diagonalization",
        "ym264_wb4_commutant_block_diagonalization_and_joint_continuum_diagonal",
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
    p12_path = REPO_ROOT / "probes" / "probe_ym230_to_ym231_hopfion_two_donuts_and_window_cover.json"
    p13_path = REPO_ROOT / "probes" / "probe_ym237_to_ym238_cartan_killing_son_spn_e6_e7.json"
    p14_path = REPO_ROOT / "probes" / "probe_ym239_to_ym241_rational_enclosures_and_loop_bootstrap.json"
    p15_path = REPO_ROOT / "probes" / "probe_ym242_to_ym244_son_coxeter_sd_bootstrap_and_joint_ir.json"
    p16_path = REPO_ROOT / "probes" / "probe_ym245_to_ym247_giant_step_son_centerless_glueball_and_rg_basin.json"
    p17_path = REPO_ROOT / "probes" / "probe_ym248_to_ym251_perturbed_basin_decimation_and_2pp_glueball.json"
    p18_path = REPO_ROOT / "probes" / "probe_ym252_to_ym253_two_sided_loop_photon_exclusion_and_single_kernel.json"
    p19_path = REPO_ROOT / "probes" / "probe_ym254_to_ym256_toroidal_gravity_kerr_robinson_and_spin2_hopfion.json"
    p20_path = REPO_ROOT / "probes" / "probe_ym257_to_ym258_hodge_0mp_and_four_stage_virial_sagnac.json"
    p21_path = REPO_ROOT / "probes" / "probe_ym259_to_ym260_tomita_kms_and_five_layer_kerr_bz.json"
    p22_path = REPO_ROOT / "probes" / "probe_ym261_null_cone_tauberian_gauge_threshold_and_trace_gap.json"
    p23_path = REPO_ROOT / "probes" / "probe_ym262_kerr_antiverse_ctc_kms_half_shift_and_erepr.json"
    p24_path = REPO_ROOT / "probes" / "probe_ym263_hierarchical_b2x2_schur_collar_and_obligation_reduction.json"
    p25_path = REPO_ROOT / "probes" / "probe_ym264_diagonal_persistence_gershgorin_schmidt_and_wb4.json"
    assert p8_path.exists() and p9_path.exists() and p10_path.exists() and p11_path.exists() and p12_path.exists() and p13_path.exists() and p14_path.exists() and p15_path.exists() and p16_path.exists() and p17_path.exists() and p18_path.exists() and p19_path.exists() and p20_path.exists() and p21_path.exists() and p22_path.exists() and p23_path.exists() and p24_path.exists() and p25_path.exists()

    p8 = json.loads(p8_path.read_text(encoding="utf-8"))
    p9 = json.loads(p9_path.read_text(encoding="utf-8"))
    p10 = json.loads(p10_path.read_text(encoding="utf-8"))
    p11 = json.loads(p11_path.read_text(encoding="utf-8"))
    p12 = json.loads(p12_path.read_text(encoding="utf-8"))
    p13 = json.loads(p13_path.read_text(encoding="utf-8"))
    p14 = json.loads(p14_path.read_text(encoding="utf-8"))
    p15 = json.loads(p15_path.read_text(encoding="utf-8"))
    p16 = json.loads(p16_path.read_text(encoding="utf-8"))
    p17 = json.loads(p17_path.read_text(encoding="utf-8"))
    p18 = json.loads(p18_path.read_text(encoding="utf-8"))
    p19 = json.loads(p19_path.read_text(encoding="utf-8"))
    p20 = json.loads(p20_path.read_text(encoding="utf-8"))
    p21 = json.loads(p21_path.read_text(encoding="utf-8"))
    p22 = json.loads(p22_path.read_text(encoding="utf-8"))
    p23 = json.loads(p23_path.read_text(encoding="utf-8"))
    p24 = json.loads(p24_path.read_text(encoding="utf-8"))
    p25 = json.loads(p25_path.read_text(encoding="utf-8"))
    assert p8["all_pass"] is True
    assert p9["all_pass"] is True
    assert p10["all_pass"] is True
    assert p11["all_pass"] is True
    assert p12["all_pass"] is True
    assert p13["all_pass"] is True
    assert p14["all_pass"] is True
    assert p15["all_pass"] is True
    assert p16["all_pass"] is True
    assert p17["all_pass"] is True
    assert p18["all_pass"] is True
    assert p19["all_pass"] is True
    assert p20["all_pass"] is True
    assert p21["all_pass"] is True
    assert p22["all_pass"] is True
    assert p23["all_pass"] is True
    assert p24["all_pass"] is True
    assert p25["all_pass"] is True
    assert p25["level_b_gershgorin_dobrushin_coercivity"]["dobrushin_net_diagonal_gap"] == "1/182"
    assert p25["level_b_gershgorin_dobrushin_coercivity"]["gershgorin_floor_violations"] == 0
    assert p25["level_c_partial_trace_schmidt_clock"]["max_partial_trace_offdiag"] < 1e-15
    assert p25["level_d_wb4_commutant_and_joint_diagonal"]["cross_channel_block_max_err"] < 1e-15
    assert p24["hierarchical_b2x2_l12_schur_collar"]["max_inter_superblock_collar_ratio"] < (1.0 / 182.0)
    assert p24["hierarchical_b2x2_l12_schur_collar"]["baniewicz_b2x2_vs_b4_max_err"] < 1e-12
    assert p24["ym263_obligation_reductions"]["s4_nontriviality_violations"] == 0
    assert p24["ym263_obligation_reductions"]["two_point_positivity_violations"] == 0
    assert p23["kerr_ring_disk_antiverse_and_carter_ctc"]["antiverse_horizon_violations"] == 0
    assert p23["kerr_ring_disk_antiverse_and_carter_ctc"]["ctc_inside_sign_violations"] == 0
    assert p23["kms_half_strip_tfd_mirror_to_full_kms"]["double_throat_kms_rel_err"] < 1e-12
    assert p23["sachs_anti_pinch_and_algebraic_erepr"]["wormhole_null_states_count"] == 56
    assert p22["tauberian_sen_gauge_threshold"]["pure_su3_ym_q"] == "17/22"
    assert p22["tauberian_sen_gauge_threshold"]["full_3gen_sm_q"] == "49/61"
    assert p22["tauberian_sen_gauge_threshold"]["threshold_mismatches"] == 0
    assert abs(p22["sot_fock_trace_gap_and_weyl_uv"]["boundary_leakage_trace_gap"] - 256.0) < 1e-12
    assert p21["ym259_tomita_modular_and_kms_thermal_time"]["kms_trace_swap_max_err"] < 1e-11
    assert p21["ym260_five_layer_kerr_zamo_photon_ring_and_bz"]["five_layer_order_violations"] == 0
    assert p21["ym260_five_layer_kerr_zamo_photon_ring_and_bz"]["zamo_lapse_nonpos_violations"] == 0
    assert abs(p21["ym260_five_layer_kerr_zamo_photon_ring_and_bz"]["blandford_znajek_opt_omega_f_ratio"] - 0.5) < 1e-14
    assert p20["ym257_hodge_self_dual_and_0mp_pseudoscalar"]["bogomolnyi_bound_violations"] == 0
    assert p20["ym258_virial_equivalence_and_kerr_sagnac_c4"]["confined_virial_equivalence_rel_err"] < 1e-14
    assert 95.0 < p20["ym258_virial_equivalence_and_kerr_sagnac_c4"]["earth_kerr_time_shift_as"] < 95.8
    assert p19["ym254_kerr_ring_and_ergotorus"]["polar_north_pinch_err"] < 1e-14
    assert abs(p19["ym255_robinson_congruence_and_clifford_tori"]["min_impact_radius"] - 1.2) < 1e-14
    assert abs(p19["ym256_spin2_weyl_hopfion_double_copy"]["spin2_weyl_phase_winding"] - 2.0) < 1e-12
    assert abs(p19["ym256_spin2_weyl_hopfion_double_copy"]["quadratic_helicity_ratio"] - 4.0) < 1e-11
    assert p18["ym252_two_sided_cns_loop_sandwich"]["lower_half_violations"] == 0
    assert p18["ym252_semisimple_maxwell_photon_exclusion"]["max_abs_commutator_trace"] < 1e-13
    assert p17["ym248_perturbed_ir_basin_and_polchinski_lsi"]["perturbed_dobrushin_ratio"] == "181/182"
    assert p17["ym249_rational_decimation_and_cns_loop_merger"]["cns_bound_violations_65536"] == 0
    assert p17["ym250_ym251_hypercubic_projectors_and_symanzik"]["spin2_2pp_trace_rank"] == 5.0
    assert p16["ym245_congestion_free_one_over_n_son"]["total_zero_modes"] == 0
    assert p16["ym246_centerless_glueball_exponential_decay"]["exponential_bound_violations"] == 0
    assert p16["ym247_three_stage_rg_basin_landing"]["all_trajectories_land_in_basin"] is True
    assert p15["ym242_all_son_signed_coxeter_clifford"]["total_zero_modes_pair_and_quad"] == 0
    assert p15["ym243_schwinger_dyson_coupled_loop_bootstrap"]["analytic_ceiling_violations"] == 0
    assert p15["ym244_joint_szz_ricci_and_dobrushin_windows"]["all_cartan_killing_windows_valid"] is True
    assert p13["ym238_exceptional_e6_78d"]["zero_modes"] == 0
    assert p13["ym238_exceptional_e7_133d"]["zero_modes"] == 0
    assert p14["ym239_makeenko_migdal_3x3_sdp_cone"]["bootstrap_bound_violations"] == 0
    assert abs(p12["ym230_hopf_fibration_and_optical_hopfion"]["gauss_linking_number_two_donuts"] - 1.0) < 1e-4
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
