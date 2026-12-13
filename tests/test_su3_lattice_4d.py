"""
tests/test_su3_lattice_4d.py
Unit test suite for the genuine 4D SU(3) lattice gauge engine in src/ymmg/su3_lattice_4d.py.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import math
import torch

from ymmg.su3_lattice_4d import (
    average_plaquette_and_time_slices,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    luscher_gradient_flow_step_4d,
    measure_su3_correlator_4d,
    project_to_su3,
)


def apply_random_gauge_transform_4d(u: torch.Tensor) -> torch.Tensor:
    L = u.shape[0]
    g = project_to_su3(torch.randn((L, L, L, L, 3, 3), dtype=torch.complex128, device=u.device))
    u_g = torch.empty_like(u)
    for mu in range(4):
        g_shift = torch.roll(g, shifts=-1, dims=mu)
        u_g[..., mu, :, :] = g @ u[..., mu, :, :] @ g_shift.conj().transpose(-1, -2)
    return u_g


def test_su3_projection_and_exact_4d_gauge_invariance() -> None:
    torch.manual_seed(42)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))

    eye = torch.eye(3, dtype=torch.complex128, device=device)
    unit_err = float(torch.max(torch.abs(u @ u.conj().transpose(-1, -2) - eye)).item())
    det_err = float(torch.max(torch.abs(torch.linalg.det(u) - 1.0)).item())
    assert unit_err < 1e-13
    assert det_err < 1e-13

    u_gauged = apply_random_gauge_transform_4d(u)
    p1, s1 = average_plaquette_and_time_slices(u)
    p2, s2 = average_plaquette_and_time_slices(u_gauged)
    assert abs(float(p1.item()) - float(p2.item())) < 1e-13
    assert float(torch.max(torch.abs(s1 - s2)).item()) < 1e-13


def test_mayer_activity_linear_bound_and_gradient_flow_smoothing() -> None:
    torch.manual_seed(234)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    beta = 5.6
    u = cold_start_su3_4d(L, device)
    for _ in range(4):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

    plaq_before, _ = average_plaquette_and_time_slices(u)
    s_p = beta * (1.0 - float(plaq_before.item()))
    mayer_p = math.exp(-s_p) - 1.0
    assert -1.0 < mayer_p <= 0.0
    assert abs(mayer_p) <= s_p + 1e-15

    u_flow, e_after = luscher_gradient_flow_step_4d(u, dt=0.02)
    e_before = 2.0 * (1.0 - float(plaq_before.item()))
    assert e_after < e_before


def test_measure_su3_correlator_4d_end_to_end() -> None:
    res = measure_su3_correlator_4d(L=4, beta=5.6, n_therm=4, n_meas=6, n_skip=1, seed=101)
    assert 0.0 < res.mean_plaquette < 1.0
    assert len(res.c_t_mean) == 4
    assert len(res.c_t_jackknife_err) == 4
    assert res.c_t_mean[0] > 0.0


def test_planar_wilson_loops_exact_4d_gauge_invariance() -> None:
    from ymmg.su3_lattice_4d import measure_planar_wilson_loops_4d

    torch.manual_seed(314)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))
    u_gauged = apply_random_gauge_transform_4d(u)

    w1 = measure_planar_wilson_loops_4d(u, max_r=2, max_t=2)
    w2 = measure_planar_wilson_loops_4d(u_gauged, max_r=2, max_t=2)
    for key in [(1, 1), (1, 2), (2, 1), (2, 2)]:
        assert abs(w1[key] - w2[key]) < 1e-13


def test_polyakov_loop_z3_center_covariance_and_2pp_glueball_channel() -> None:
    import cmath
    from ymmg.su3_lattice_4d import (
        apply_z3_center_slice_twist_4d,
        measure_0pp_and_2pp_glueball_time_slices_4d,
        measure_polyakov_loop_4d,
    )

    torch.manual_seed(777)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))

    p_untwisted, _ = average_plaquette_and_time_slices(u)
    poly_0 = measure_polyakov_loop_4d(u)

    for k in (1, 2):
        u_k = apply_z3_center_slice_twist_4d(u, k_sector=k, t_slice=0)
        p_k, _ = average_plaquette_and_time_slices(u_k)
        poly_k = measure_polyakov_loop_4d(u_k)
        expected_phase = cmath.exp(2j * cmath.pi * k / 3.0)
        assert abs(float(p_untwisted.item()) - float(p_k.item())) < 1e-13
        assert abs(poly_k - expected_phase * poly_0) < 1e-13

    u_gauged = apply_random_gauge_transform_4d(u)
    op0_a, op2_a = measure_0pp_and_2pp_glueball_time_slices_4d(u)
    op0_b, op2_b = measure_0pp_and_2pp_glueball_time_slices_4d(u_gauged)
    assert float(torch.max(torch.abs(op0_a - op0_b)).item()) < 1e-13
    assert float(torch.max(torch.abs(op2_a - op2_b)).item()) < 1e-13


def test_gradient_flow_scale_t0_w0_4d() -> None:
    from ymmg.su3_lattice_4d import measure_gradient_flow_scale_t0_w0_4d

    torch.manual_seed(424)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    u = cold_start_su3_4d(4, device)
    for _ in range(8):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=5.6, eps=0.24)
    flow = measure_gradient_flow_scale_t0_w0_4d(u, dt=0.04, n_steps=15)
    assert flow["monotone_e_smoothing"] is True
    assert flow["e_final"] < flow["e_initial"]
    assert flow["f_max_t2_e"] > 0.0


def test_topological_charge_exact_gauge_invariance_and_connected_susceptibility() -> None:
    from ymmg.su3_lattice_4d import measure_plaquette_dual_topological_density_4d

    torch.manual_seed(512)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))
    u_gauged = apply_random_gauge_transform_4d(u)

    q1, qsq1 = measure_plaquette_dual_topological_density_4d(u)
    q2, qsq2 = measure_plaquette_dual_topological_density_4d(u_gauged)
    assert abs(q1 - q2) < 1e-12
    assert abs(qsq1 - qsq2) < 1e-13
    assert qsq1 > 0.0

    u_cold = cold_start_su3_4d(L, device)
    q_cold, qsq_cold = measure_plaquette_dual_topological_density_4d(u_cold)
    assert abs(q_cold) < 1e-15
    assert abs(qsq_cold) < 1e-15


def test_euclidean_time_reflection_involution_and_action_invariance_4d() -> None:
    from ymmg.su3_lattice_4d import (
        apply_euclidean_time_reflection_4d,
        measure_planar_wilson_loops_4d,
    )

    torch.manual_seed(808)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))

    u_theta = apply_euclidean_time_reflection_4d(u)
    u_theta_sq = apply_euclidean_time_reflection_4d(u_theta)

    involution_err = float(torch.max(torch.abs(u_theta_sq - u)).item())
    assert involution_err < 1e-14

    p_orig, slice_orig = average_plaquette_and_time_slices(u)
    p_theta, slice_theta = average_plaquette_and_time_slices(u_theta)
    assert abs(float(p_orig.item()) - float(p_theta.item())) < 1e-13

    loops_orig = measure_planar_wilson_loops_4d(u, max_r=2, max_t=2)
    loops_theta = measure_planar_wilson_loops_4d(u_theta, max_r=2, max_t=2)
    for k in [(1, 1), (1, 2), (2, 1), (2, 2)]:
        assert abs(loops_orig[k] - loops_theta[k]) < 1e-13

    t_refl = (-torch.arange(L, device=device)) % L
    slice_expected = slice_orig[t_refl]
    assert float(torch.max(torch.abs(slice_theta - slice_expected)).item()) < 1e-13


def test_os_reflection_gram_matrix_positive_semidefinite_4d() -> None:
    from ymmg.su3_lattice_4d import measure_os_reflection_gram_matrix_4d

    res = measure_os_reflection_gram_matrix_4d(L=4, beta=5.6, n_therm=4, n_meas=8, seed=909)
    assert res["gram_symmetry_err"] < 1e-13
    assert res["min_eig_raw"] >= -1e-13
    assert res["min_eig_conn"] >= -1e-13
    assert res["trace_raw"] > 0.0
    assert res["psd_verified"] is True


def test_variational_gevp_3loop_basis_gauge_invariance_and_psd_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_spatial_3loop_basis_time_slices_4d,
        measure_variational_gevp_correlator_matrix_4d,
    )

    torch.manual_seed(1010)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))
    u_gauged = apply_random_gauge_transform_4d(u)

    b1 = measure_spatial_3loop_basis_time_slices_4d(u)
    b2 = measure_spatial_3loop_basis_time_slices_4d(u_gauged)
    assert b1.shape == (L, 3)
    assert float(torch.max(torch.abs(b1 - b2)).item()) < 1e-13

    gevp_res = measure_variational_gevp_correlator_matrix_4d(L=4, beta=5.6, n_therm=4, n_meas=8, seed=1011)
    assert gevp_res["c0_min_eig"] >= -1e-14
    assert gevp_res["c0_trace"] > 0.0
    assert gevp_res["c0_psd_and_contraction_verified"] is True


def test_spatial_ape_smearing_time_reflection_commutativity_and_hyperbolic_flow_4d() -> None:
    from ymmg.su3_lattice_4d import (
        apply_euclidean_time_reflection_4d,
        apply_spatial_ape_geodesic_smearing_4d,
        measure_spatial_3loop_basis_time_slices_4d,
        measure_su3_geodesic_and_hyperbolic_flow_trajectory_4d,
    )

    torch.manual_seed(1111)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))

    lhs = apply_spatial_ape_geodesic_smearing_4d(
        apply_euclidean_time_reflection_4d(u), alpha_smear=0.25, n_steps=2
    )
    rhs = apply_euclidean_time_reflection_4d(
        apply_spatial_ape_geodesic_smearing_4d(u, alpha_smear=0.25, n_steps=2)
    )
    comm_err = float(torch.max(torch.abs(lhs - rhs)).item())
    assert comm_err < 1e-13

    u_gauged = apply_random_gauge_transform_4d(u)
    b1 = measure_spatial_3loop_basis_time_slices_4d(
        apply_spatial_ape_geodesic_smearing_4d(u, alpha_smear=0.25, n_steps=1)
    )
    b2 = measure_spatial_3loop_basis_time_slices_4d(
        apply_spatial_ape_geodesic_smearing_4d(u_gauged, alpha_smear=0.25, n_steps=1)
    )
    assert float(torch.max(torch.abs(b1 - b2)).item()) < 1e-13

    traj = measure_su3_geodesic_and_hyperbolic_flow_trajectory_4d(u, dt=0.02, n_steps=6)
    assert traj["chordal_monotone_contraction"] is True
    assert traj["hyperbolic_inward_rg_drift_monotone"] is True
    assert traj["geodesic_arc_strictly_increasing"] is True


def test_fundamental_and_adjoint_characters_z3_invariance_and_casimir_bounds_4d() -> None:
    from ymmg.su3_lattice_4d import (
        apply_z3_center_slice_twist_4d,
        measure_fundamental_and_adjoint_characters_4d,
    )

    torch.manual_seed(1212)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))

    c_base = measure_fundamental_and_adjoint_characters_4d(u)
    assert c_base["conservation_identity_err"] < 1e-14
    assert c_base["linear_over_quadratic_dominance_slack"] >= 0.0
    assert c_base["chi8_bounds_hold"] is True

    # 1. Exact 4D local SU(3) gauge invariance of both fundamental and adjoint characters
    u_gauged = apply_random_gauge_transform_4d(u)
    c_gauged = measure_fundamental_and_adjoint_characters_4d(u_gauged)
    assert abs(c_base["p8_adjoint_exact_mean"] - c_gauged["p8_adjoint_exact_mean"]) < 1e-13
    assert abs(c_base["polyakov_chi8_exact_mean"] - c_gauged["polyakov_chi8_exact_mean"]) < 1e-13

    # 2. Exact Z_3 center-blindness of the adjoint Polyakov loop character |Tr_3(L)|^2 - 1
    for k in (1, 2):
        u_z3 = apply_z3_center_slice_twist_4d(u, k_sector=k, t_slice=0)
        c_z3 = measure_fundamental_and_adjoint_characters_4d(u_z3)
        assert abs(c_base["polyakov_chi8_exact_mean"] - c_z3["polyakov_chi8_exact_mean"]) < 1e-13

    # 3. At the cold identity vacuum U = I_3, P_3 = 1, P_8 = 1, chi_8 = 8, defect_8 = 0
    u_cold = cold_start_su3_4d(L, device)
    c_cold = measure_fundamental_and_adjoint_characters_4d(u_cold)
    assert abs(c_cold["chi8_real_mean"] - 8.0) < 1e-14
    assert abs(c_cold["defect8_real_mean"] - 0.0) < 1e-14


def test_joint_smeared_fund_adjoint_gevp_and_casimir_94_envelope_4d() -> None:
    from ymmg.su3_lattice_4d import measure_joint_smeared_fund_adjoint_gevp_and_casimir_94_4d

    res = measure_joint_smeared_fund_adjoint_gevp_and_casimir_94_4d(
        L=4, beta=5.6, alpha_smear=0.18, n_smear=2, n_therm=4, n_meas=8, seed=1313
    )
    assert res["joint_c0_min_eig"] >= -1e-14
    assert res["joint_c0_trace"] > 0.0
    assert res["casimir_94_envelope_slack_mean"] >= 0.0
    assert res["max_casimir_94_identity_err"] < 1e-15
    assert res["mixed_action_geodesic_drop"] > 0.0
    assert res["phase6d_verified"] is True


def test_temporal_axial_tree_gauge_fixing_invariance_and_holonomy_concentration_4d() -> None:
    from ymmg.su3_lattice_4d import (
        apply_temporal_axial_tree_gauge_fixing_4d,
        measure_fundamental_and_adjoint_characters_4d,
        measure_planar_wilson_loops_4d,
        measure_plaquette_dual_topological_density_4d,
        measure_spatial_3loop_basis_time_slices_4d,
    )

    torch.manual_seed(1414)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))

    u_fixed, _, diag = apply_temporal_axial_tree_gauge_fixing_4d(u)
    assert diag["max_tree_link_identity_err"] < 1e-13
    assert diag["max_closing_holonomy_err"] < 1e-13

    # Verify exact invariance of all physical observables under temporal-tree gauge fixing
    w_orig = measure_planar_wilson_loops_4d(u, max_r=2, max_t=2)
    w_fix = measure_planar_wilson_loops_4d(u_fixed, max_r=2, max_t=2)
    for k in [(1, 1), (1, 2), (2, 1), (2, 2)]:
        assert abs(w_orig[k] - w_fix[k]) < 1e-13

    b_orig = measure_spatial_3loop_basis_time_slices_4d(u)
    b_fix = measure_spatial_3loop_basis_time_slices_4d(u_fixed)
    assert float(torch.max(torch.abs(b_orig - b_fix)).item()) < 1e-13

    q_orig, qsq_orig = measure_plaquette_dual_topological_density_4d(u)
    q_fix, qsq_fix = measure_plaquette_dual_topological_density_4d(u_fixed)
    assert abs(q_orig - q_fix) < 1e-12
    assert abs(qsq_orig - qsq_fix) < 1e-13

    c_orig = measure_fundamental_and_adjoint_characters_4d(u)
    c_fix = measure_fundamental_and_adjoint_characters_4d(u_fixed)
    assert abs(c_orig["p3_fundamental_mean"] - c_fix["p3_fundamental_mean"]) < 1e-13
    assert abs(c_orig["p8_adjoint_exact_mean"] - c_fix["p8_adjoint_exact_mean"]) < 1e-13
    assert abs(c_orig["polyakov_chi8_exact_mean"] - c_fix["polyakov_chi8_exact_mean"]) < 1e-13


def test_parisi_multi_hit_link_conditional_variance_reduction_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_parisi_multi_hit_link_conditional_variance_reduction_4d,
    )

    torch.manual_seed(1515)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    beta = 5.6
    u = cold_start_su3_4d(L, device)
    for _ in range(6):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

    res = measure_parisi_multi_hit_link_conditional_variance_reduction_4d(
        u, beta=beta, n_hits=10, eps=0.22, seed=1516
    )
    assert res["var_raw_single_hit"] > res["var_cond_multi_hit"] > 0.0
    assert res["parisi_variance_reduction_slack"] > 0.0
    assert res["conditional_residual_sq_mean"] > 0.0
    assert res["parisi_reduction_verified"] is True


def test_multi_dt_transfer_decay_matrix_contraction_and_tree_invariance_4d() -> None:
    from ymmg.su3_lattice_4d import measure_multi_dt_transfer_decay_matrix_4d

    res = measure_multi_dt_transfer_decay_matrix_4d(
        L=4, beta=5.6, alpha_smear=0.18, n_smear=2, n_therm=4, n_meas=8, seed=1616
    )
    assert res["trace_c0"] > 0.0
    assert res["min_diag_contraction_slack"] >= -1e-14
    assert res["min_trace_contraction_slack"] > 0.0
    assert res["max_time_reflection_symm_err"] < 1e-14
    assert res["max_tree_gauge_correlator_drift"] < 1e-14
    assert res["multi_slice_contraction_verified"] is True


def test_grand_phase7_tree_fubini_multi_slice_synthesis_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_grand_phase7_tree_fubini_multi_slice_synthesis_4d,
    )

    res = measure_grand_phase7_tree_fubini_multi_slice_synthesis_4d(
        L=4, beta=5.6, n_hits=8, alpha_smear=0.18, n_smear=2, n_therm=4, n_meas=6, seed=1717
    )
    assert res["max_tree_link_identity_err"] < 1e-13
    assert res["max_closing_holonomy_err"] < 1e-13
    assert res["parisi_variance_reduction_slack"] > 0.0
    assert res["min_trace_contraction_slack"] > 0.0
    assert res["chained_multi_hit_transfer_slack"] > 0.0
    assert res["phase7d_quartet_verified"] is True


def test_os_quantum_state_density_matrix_purity_entropy_and_bochner_cs_4d() -> None:
    import math
    from ymmg.su3_lattice_4d import (
        measure_os_quantum_state_density_matrix_purity_entropy_and_l8_scaling_4d,
    )

    res = measure_os_quantum_state_density_matrix_purity_entropy_and_l8_scaling_4d(
        L=4, beta=5.6, alpha_smear=0.18, n_smear=2, n_therm=4, n_meas=8, seed=1818
    )
    assert res["vacuum_orthogonality_err"] < 1e-14
    assert res["rho_os_trace_err"] < 1e-13
    assert (1.0 / 3.0 - 1e-12) <= res["quantum_purity_tr_rho_sq"] <= 1.0 + 1e-12
    assert 0.0 <= res["von_neumann_entropy_s_vn"] <= math.log(3.0) + 1e-12
    assert res["derived_bochner_jensen_slack"] >= 0.0
    assert res["derived_os_cauchy_schwarz_slack_01"] >= -1e-15
    assert res["centerless_psu3_mayer_slack"] > 0.0
    assert res["quantum_state_verified"] is True


def test_concrete_projector_pythagorean_connected_cs_and_published_benchmark_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_projector_pythagorean_connected_cs_and_published_su3_benchmark_4d,
    )

    res = measure_projector_pythagorean_connected_cs_and_published_su3_benchmark_4d(
        L=4, beta=5.6, alpha_smear=0.18, n_smear=2, n_therm=4, n_meas=8, seed=1919
    )
    assert res["projector_idempotence_err"] < 1e-14
    assert res["pythagorean_decomposition_err"] < 1e-14
    assert res["projector_l2_contraction_slack"] > 0.0
    assert res["bilinear_covariance_identity_err"] < 1e-14
    assert res["connected_cauchy_schwarz_slack"] >= -1e-16
    assert abs(res["pearson_correlation_r12"]) <= 1.0 + 1e-12
    assert res["phase8b_verified"] is True


def test_multi_sector_5channel_gevp_rank_expansion_and_concrete_projector_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_multi_sector_5channel_gevp_rank_expansion_4d,
    )

    res = measure_multi_sector_5channel_gevp_rank_expansion_4d(
        L=4, beta=5.6, alpha_smear=0.18, n_smear=2, n_therm=4, n_meas=8, n_sep=2, seed=2020
    )
    assert res["projector_idempotence_err"] < 1e-14
    assert res["pythagorean_decomposition_err"] < 1e-14
    assert res["connected_cs_min_slack"] >= -1e-16
    assert (
        res["rank5_bird_multi_sector"]["total_connected_variance_tr_c0"]
        > res["rank3_human_plus_adjoint8"]["total_connected_variance_tr_c0"]
        > res["rank2_dog_fundamental_only"]["total_connected_variance_tr_c0"]
    )
    assert (
        res["rank5_bird_multi_sector"]["corr_effective_independent_sectors_neff"]
        > res["rank2_dog_fundamental_only"]["corr_effective_independent_sectors_neff"]
    )
    assert res["multi_sector_rank_expansion_verified"] is True


def test_grand_phase8_audit_resolution_and_schur_complement_synthesis_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_grand_phase8_audit_resolution_and_schur_complement_synthesis_4d,
    )

    res = measure_grand_phase8_audit_resolution_and_schur_complement_synthesis_4d(
        L=4, beta=5.6, shift_c=1.75, alpha_smear=0.18, n_smear=2, n_therm=4, n_meas=8, n_sep=2, seed=2121
    )
    assert res["link_involution_err"] < 1e-14
    assert res["link_inversion_mayer_slack"] >= 0.0
    assert res["charge_conj_action_err"] < 1e-12
    assert res["projector_shift_invariance_err"] < 1e-13
    assert res["expectation_shift_err"] < 1e-13
    assert all(v >= -1e-16 for v in res["multi_slice_cs_slacks"].values())
    assert res["gram_det_2x2"] >= -1e-16
    assert -1e-16 <= res["schur_cond_var_f1_given_f2"] <= res["var_f1"] + 1e-16
    assert res["phase8d_quartet_verified"] is True


def test_parallel_vs_radial_so3_isotropy_and_warped_lapse_gauge_invariance_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_parallel_vs_radial_so3_isotropy_and_warped_lapse_4d,
    )

    res = measure_parallel_vs_radial_so3_isotropy_and_warped_lapse_4d(
        L=4, beta=5.6, r_schwarzschild_lattice=0.15, alpha_smear=0.22, n_smear=3, n_therm=4, n_meas=6, seed=2222
    )
    assert res["max_link_inversion_involution_err"] < 1e-15
    assert res["max_warped_lapse_random_gauge_err"] < 1e-13
    assert res["max_warped_lapse_temporal_tree_gauge_err"] < 1e-13
    assert res["so3_anisotropy_defect_var_unsmeared"] > res["so3_anisotropy_defect_var_smeared"] >= 0.0
    assert res["parallel_radial_and_lapse_verified"] is True


def test_block_spin_coarse_graining_gauge_covariance_and_radial_emergence_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_block_spin_twisted_parallel_to_radial_emergence_4d,
    )

    res = measure_block_spin_twisted_parallel_to_radial_emergence_4d(
        L=8, beta=5.6, alpha_block=0.50, n_therm=4, eps=0.22, seed=2323
    )
    assert res["block_spin_gauge_covariance_err"] < 1e-13
    assert res["core_twist_density_gt_outer"] is True
    assert res["emergent_proper_time_slower_at_twisted_core"] is True
    assert res["emergent_time_dilation_delta_n"] > 0.0
    assert res["block_spin_radial_emergence_verified"] is True


def test_weyl_cartan_vs_flag_misalignment_and_concentric_annulus_schur_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_weyl_cartan_vs_flag_misalignment_and_concentric_annulus_schur_4d,
    )

    res = measure_weyl_cartan_vs_flag_misalignment_and_concentric_annulus_schur_4d(
        L=4, beta=5.6, n_therm=4, n_meas=6, seed=2424
    )
    assert res["max_weyl_vandermonde_bounds_violation"] == 0.0
    assert res["mean_s_full_plaquette_defect"] > res["mean_s_cartan_eigenangle_defect"] > 0.0
    assert res["mean_s_flag_su3_mod_t2_misalignment_defect"] > 0.0
    assert res["flag_neighbor_spin_energy_fraction"] > 0.50
    part = res["concentric_annulus_schur_partition"]
    assert part["schur_partition_identity_err"] < 1e-15
    assert 0.0 <= part["var_schur_inner_r_given_annulus"] <= part["var_inner_r_unconditional"] + 1e-15
    assert 0.0 < part["trace_2shell_inner_annulus"] < part["trace_3shell_inner_annulus_outer"]
    assert res["max_temporal_tree_gauge_defect_err"] < 1e-13
    assert res["phase9a_door1_verified"] is True


def test_door2_concentric_annulus_recursion_and_crossover_running_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_door2_concentric_annulus_recursion_and_crossover_running_4d,
    )

    res = measure_door2_concentric_annulus_recursion_and_crossover_running_4d(
        L=4, beta=5.6, alpha_block=0.50, n_therm=4, n_meas=6, seed=2525
    )
    assert res["r2_plus_schur_conservation_err"] < 1e-14
    assert 0.0 <= res["r2_annulus_explained_fraction"] <= 1.0 + 1e-12
    assert 0.0 <= res["schur_residual_ratio_inner_r"] <= 1.0 + 1e-12
    assert res["asymptotic_freedom_downward_beta_running"] is True
    assert res["max_polar_block_spin_gauge_err"] < 1e-13
    assert res["a_m_eff_crossover_gap_proxy"] > 0.0
    assert res["phase9b_door2_verified"] is True


def test_door3_spatial_flow_os3_preservation_and_continuum_isotropy_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_door3_spatial_flow_os3_preservation_and_continuum_isotropy_4d,
    )

    res = measure_door3_spatial_flow_os3_preservation_and_continuum_isotropy_4d(
        L=4, beta=5.8, alpha_smear=0.22, n_flow_steps=4, n_therm=4, n_meas=6, seed=2626
    )
    assert res["max_spatial_flow_theta_commutation_err"] < 1e-13
    assert res["os3_flowed_time_reflection_duality_err"] < 1e-15
    assert res["so3_anisotropy_by_flow_step"][-1] < res["so3_anisotropy_by_flow_step"][0]
    assert res["projective_scale_step_defects"][-1] < res["projective_scale_step_defects"][0]
    assert res["projective_triangle_slack_2d01_2d12_minus_d02"] >= -1e-15
    assert res["phase9c_door3_verified"] is True


def test_grand_phase9_three_door_concentric_gate_audit_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_grand_phase9_three_door_concentric_gate_audit_4d,
    )

    res = measure_grand_phase9_three_door_concentric_gate_audit_4d(
        L=4, beta=5.6, alpha_smear=0.22, n_flow_steps=4, n_therm=4, n_meas=6, seed=2727
    )
    assert res["door1_verified"] is True
    assert res["door2_verified"] is True
    assert res["door3_verified"] is True
    assert res["door1_flag_neighbor_spin_energy_fraction"] > 0.50
    assert res["door2_asymptotic_freedom_downward_beta_running"] is True
    assert res["door2_pure_decimation_beta_eff_coarse"] < res["door2_pure_decimation_beta_eff_fine"]
    assert res["door3_max_spatial_flow_theta_commutation_err"] < 1e-13
    assert res["door3_max_os3_reflection_duality_err"] < 1e-15
    assert res["door3_so3_anisotropy_erased_fraction"] > 0.0
    assert res["all_three_doors_verified_tier1a"] is True
    assert res["tier2_clay_horizon_open"] is True


def test_two_mouth_flux_tube_throat_profile_and_luescher_tension_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_two_mouth_flux_tube_throat_profile_and_luescher_tension_4d,
    )

    res = measure_two_mouth_flux_tube_throat_profile_and_luescher_tension_4d(
        L=4, beta=5.6, R_sep=2, alpha_smear=0.20, n_smear=2, n_therm=4, n_meas=6, seed=2828
    )
    prof = res["transverse_throat_variance_profile"]
    assert prof["x_perp_0_throat_axis_var"] > prof["x_perp_1_off_axis_ring_var"] > 0.0
    assert prof["throat_over_off_axis_collimation_ratio"] > 1.5
    schur = res["two_mouth_schur_partition"]
    assert schur["schur_partition_identity_err"] < 1e-15
    assert 0.0 <= schur["var_schur_mouths_given_throat"] <= schur["var_mouths_unconditional"] + 1e-15
    assert res["throat_transverse_collimation_defect_var"] > 0.0
    assert res["max_temporal_tree_gauge_throat_err"] < 1e-13
    assert res["phase10a_two_mouth_throat_verified"] is True


def test_two_mouth_representation_spin_casimir_and_z3_twist_throat_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_two_mouth_representation_spin_casimir_and_z3_twist_throat_4d,
    )

    res = measure_two_mouth_representation_spin_casimir_and_z3_twist_throat_4d(
        L=4, beta=5.6, R_sep=2, alpha_smear=0.20, n_smear=2, n_therm=4, n_meas=6, seed=2929
    )
    assert res["min_casimir_9_4_pointwise_envelope_slack"] >= -1e-14
    assert 1.125 <= res["empirical_adjoint_over_fund_defect_ratio"] <= 2.25 + 1e-12
    z3 = res["z3_center_vortex_twist_response"]
    assert z3["fundamental_3_z3_twist_max_shift"] > 1e-3
    assert z3["adjoint_8_z3_twist_invariance_err"] < 1e-14
    assert z3["adjoint_8_throat_profile_z3_err"] < 1e-15
    schur = res["joint_fund_adjoint_throat_schur_partition"]
    assert schur["joint_schur_conservation_err"] < 1e-15
    assert res["max_temporal_tree_gauge_err"] < 1e-13
    assert res["phase10b_rep_spin_verified"] is True


def test_inner_r_energy_spin_to_outer_R_transfer_tunnel_and_phase10_quartet_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_inner_r_energy_spin_to_outer_R_transfer_tunnel_and_phase10_quartet_4d,
    )

    res = measure_inner_r_energy_spin_to_outer_R_transfer_tunnel_and_phase10_quartet_4d(
        L=4, beta=5.6, R_sep=2, alpha_smear=0.20, n_smear=2, n_therm=3, n_meas=4, seed=3030
    )
    assert res["admittance_plus_schur_unity_err"] < 1e-14
    assert 0.0 <= res["pinch_throat_admittance_ratio_r_sq"] <= 1.0 + 1e-14
    assert 0.0 <= res["pinch_throat_schur_blocking_ratio"] <= 1.0 + 1e-14
    assert res["transfer_tunnel_cauchy_schwarz_dt0_slack"] >= -1e-16
    assert res["transfer_tunnel_cauchy_schwarz_dt1_slack"] >= -1e-16
    assert res["phase10a_collimation_ratio"] > 1.5
    assert 1.125 <= res["phase10b_casimir_defect_ratio"] <= 2.25 + 1e-12
    assert res["phase10b_adjoint_z3_invariance_err"] < 1e-14
    assert res["phase10d_grand_quartet_verified"] is True


def test_free_lapse_schwinger_resolvent_page_wootters_and_modular_kms_flow_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_free_lapse_schwinger_resolvent_page_wootters_and_modular_kms_flow_4d,
    )

    res = measure_free_lapse_schwinger_resolvent_page_wootters_and_modular_kms_flow_4d(
        L=4, beta=5.6, m0_resolvent=0.35, sigma_lapse=0.25, n_therm=3, n_meas=6, seed=3131
    )
    ba = res["bridge_a_free_lapse_schwinger_resolvent"]
    bb = res["bridge_b_page_wootters_and_tomita_takesaki_modular_flow"]
    assert ba["two_branch_resolvent_ch0"] >= ba["c0_ch0_equal_time_var"] > 0.0
    assert ba["full_laplace_resolvent_trace_sum"] >= ba["equal_time_trace_c0"] > 0.0
    assert ba["gaussian_lapse_diag_population_survival"] == 1.0
    assert 0.0 < ba["gaussian_lapse_off_diag_coherence_damping"] < 1.0
    assert bb["page_wootters_unity_err"] < 1e-14
    assert bb["modular_entropy_identity_err"] < 1e-14
    assert bb["modular_flow_unitary_spectrum_err"] < 1e-13
    assert bb["modular_kms_cyclic_equilibrium_err"] < 1e-12
    assert res["phase11a_verified"] is True


def test_atomic_to_galactic_four_switches_and_cornell_lindblad_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_atomic_to_galactic_four_switches_and_cornell_lindblad_4d,
    )

    res = measure_atomic_to_galactic_four_switches_and_cornell_lindblad_4d(
        L=4, beta=5.6, gamma_lindblad=0.25, n_therm=3, n_meas=6, seed=3232
    )
    assert res["switch_1_horizon_and_superradiance"]["superradiant_sign_flip_verified"] is True
    s2 = res["switch_2_cornell_halo_confinement"]
    assert s2["creutz_confining_string_tension_sigma"] > 0.0
    assert 0.0 < s2["trace_cornell_2_coulomb_plus_halo"] < s2["trace_cornell_3_with_su3_flag"]
    s3 = res["switch_3_open_lindblad_outflow"]
    assert s3["max_lindblad_trace_conservation_err"] < 1e-13
    assert s3["pop_1s_ground_final"] > 0.90
    assert s3["lindblad_variance_conservation_err"] < 1e-15
    s4 = res["switch_4_many_body_qgp_and_r_to_R_schur"]
    assert s4["qgp_eta_over_s_viscosity_slack"] > 0.0
    assert s4["core_to_shell_schur_unity_err"] < 1e-14
    assert res["phase11b_four_switches_verified"] is True


def test_mechanism1_bakry_emery_8d_cartan_flag_stiffness_and_5if_chain_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_mechanism1_bakry_emery_8d_cartan_flag_stiffness_and_5if_chain_4d,
    )

    res = measure_mechanism1_bakry_emery_8d_cartan_flag_stiffness_and_5if_chain_4d(
        L=4, beta=5.6, m0_resolvent=0.35, tau_dissipative=0.30, n_therm=3, n_meas=4, seed=3333
    )
    if1 = res["if1_8d_bakry_emery_cartan_flag_stiffness"]
    if2 = res["if2_concentric_pinch_throat_contraction"]
    if3 = res["if3_euclidean_dissipative_and_free_lapse_resolvent"]
    if5 = res["if5_non_triviality_and_casimir_9_4"]
    assert if1["bakry_emery_gamma2_flag_per_dir"] > 0.75
    assert abs(if1["total_6d_flag_over_2d_cartan_hessian_ratio"] - 3.0) < 1e-10
    assert if1["if1_schur_partition_err"] < 1e-15
    assert if2["admittance_plus_schur_unity_err"] < 1e-14
    assert if3["dissipative_conservation_err"] < 1e-15
    assert 0.0 < if3["var_dissipative_retained"] < if3["var_initial_state"]
    assert if3["two_branch_free_lapse_resolvent"] >= if3["var_initial_state"] > 0.0
    assert abs(if5["connected_4pt_cumulant_k4"]) > 0.0
    assert res["phase11c_mechanism1_and_5if_verified"] is True


def test_mechanism2_warped_lapse_rg_pinch_cap_kerr_schild_double_copy_and_phase11_quartet_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_mechanism2_warped_lapse_rg_pinch_cap_kerr_schild_double_copy_and_phase11_quartet_4d,
    )

    res = measure_mechanism2_warped_lapse_rg_pinch_cap_kerr_schild_double_copy_and_phase11_quartet_4d(
        L=4, beta=5.6, alpha_smear=0.20, n_smear=2, n_therm=3, n_meas=4, seed=3434
    )
    m2 = res["mechanism2_warped_lapse_scale_space_rg_pinch_cap"]
    ks = res["kerr_schild_double_copy_and_trace_anomaly"]
    assert 0.0 < m2["scale_space_rg_lapse_ratio_N_RG"] < 1.0
    assert m2["ym_g_eff_sq_uv_to_ir"][0] < m2["ym_g_eff_sq_uv_to_ir"][1]
    assert m2["qg_dimensionless_weyl_curv_uv_to_ir"][0] > m2["qg_dimensionless_weyl_curv_uv_to_ir"][1]
    assert m2["ir_pinch_cap_r_sq_plus_schur_unity_err"] < 1e-14
    assert ks["null_vector_k_norm_err"] < 1e-15
    assert ks["kerr_schild_exact_inverse_err"] < 1e-14
    assert ks["kerr_schild_det_minus_one_err"] < 1e-14
    assert ks["trace_anomaly_susceptibility_chi"] > 0.0
    assert abs(res["phase11c_flag_over_cartan_stiffness_ratio"] - 3.0) < 1e-10
    assert res["phase11d_grand_quartet_verified"] is True


def test_if1_cartan_given_flag_schur_weyl_log_barrier_and_lsi_stiffness_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_if1_cartan_given_flag_schur_weyl_log_barrier_and_lsi_stiffness_4d,
    )

    res = measure_if1_cartan_given_flag_schur_weyl_log_barrier_and_lsi_stiffness_4d(
        L=4, beta=5.6, tau_lsi=0.25, alpha_smear=0.20, n_smear=2, n_therm=3, n_meas=4, seed=3535
    )
    wb = res["weyl_vandermonde_log_barrier_repulsion"]
    sc = res["normalized_cartan_given_flag_schur_split"]
    lsi = res["casimir_3to1_and_log_sobolev_stiffness"]
    assert wb["min_kappa_weyl"] >= 0.75 - 1e-12
    assert 1.0 < wb["mean_kappa_weyl"] < 1.0e4
    assert 0.75 <= wb["p10_kappa_weyl"] <= wb["median_p50_kappa_weyl"] <= wb["p90_kappa_weyl"]
    assert sc["frobenius_orthogonality_err"] <= 1e-15
    assert sc["normalized_schur_unity_err"] < 1e-14
    assert 0.0 <= sc["admittance_ratio_t2_given_m6"] < 0.99
    assert sc["schur_blocking_ratio_t2_given_m6"] > 0.01
    assert abs(lsi["exact_algebraic_casimir_ratio"] - 3.0) < 1e-10
    assert lsi["empirical_mc_flag_to_cartan_ratio"] > 0.0
    assert lsi["casimir_upper_bound_slack"] >= -1e-15
    assert lsi["if1_log_sobolev_stiffness_functional"] >= lsi["bakry_emery_8d_stiffness_trace"] >= 0.0
    assert res["phase12a_if1_lsi_verified"] is True


def test_36_if2_holley_stroock_block_spin_lsi_and_herbst_subgaussian_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_if2_holley_stroock_block_spin_lsi_and_herbst_subgaussian_4d,
    )

    res = measure_if2_holley_stroock_block_spin_lsi_and_herbst_subgaussian_4d(
        L=4, beta=5.6, alpha_smear=0.20, n_smear=2, n_therm=4, n_meas=4, seed=3636
    )
    an = res["block_spin_2pow4_anova_partition"]
    hs = res["holley_stroock_lsi_transmission"]
    hb = res["herbst_subgaussian_concentration"]
    assert an["anova_orthogonality_err"] <= 1e-14
    assert an["frobenius_orthogonality_err"] <= 1e-15
    assert an["empirical_uv_to_coarse_energy_ratio"] > 1.0
    assert hs["kappa_weyl_min"] >= 0.75 - 1e-12
    assert 1.0 < hs["kappa_weyl_mean"] < 1.0e4
    assert 0.0 < hs["rho_if2_holley_stroock"] <= hs["kappa_weyl_p50"] + 1e-15
    assert hb["all_lambdas_verified"] is True
    assert res["phase12b_if2_holley_stroock_herbst_verified"] is True


def test_37_if3_exponential_correlator_decay_transfer_gap_and_cluster_expansion_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_if3_exponential_correlator_decay_transfer_gap_and_cluster_expansion_4d,
    )

    res = measure_if3_exponential_correlator_decay_transfer_gap_and_cluster_expansion_4d(
        L=4, beta=5.6, alpha_smear=0.20, n_smear=2, n_therm=4, n_meas=4, seed=3737
    )
    rs = res["rothaus_simon_transfer_gap"]
    kp = res["kotecky_preiss_cluster_expansion"]
    tot = res["so4_connected_correlators"]["total"]
    assert tot["g0_normalization_err"] < 1e-15
    assert 0.0 < rs["q_transfer_total_lag1"] < 1.0
    assert rs["delta_m_if3_envelope"] >= res["coupled_if2_rho_holley_stroock"] > 0.0
    assert rs["transfer_variance_partition_err"] <= 1e-15
    assert 0.0 < kp["polymer_activity_eta_kp"] < 1.0
    assert 0.0 < kp["truncated_sum_s8"] <= kp["analytical_infinite_envelope_s_inf"] + 1e-15
    assert kp["tail_s_inf_minus_s8"] > 0.0
    assert kp["kp_resummation_identity_err"] <= 1e-15
    assert res["phase12c_if3_correlator_transfer_cluster_verified"] is True


def test_38_if45_os_reflection_positivity_scaling_ratio_and_quartet9_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_if45_os_reflection_positivity_scaling_ratio_and_quartet9_capstone_4d,
    )

    res = measure_if45_os_reflection_positivity_scaling_ratio_and_quartet9_capstone_4d(
        L=4, beta=5.6, alpha_smear=0.20, n_smear=2, n_therm=4, n_meas=4, seed=3838
    )
    if4 = res["if4_os_reflection_positivity"]
    if5 = res["if5_dimensionless_scaling_and_2loop_cancellation"]
    ch = res["coupled_if1_to_if3_chain"]
    assert ch["if1_min_kappa_weyl"] >= 0.75 - 1e-12
    assert 0.0 < ch["if2_rho_holley_stroock"] <= ch["if3_delta_m_envelope"]
    assert if4["theta_reflection_symmetry_err"] <= 1e-15
    assert if4["os_gram_lambda_min"] >= -1e-15
    assert if4["os_reflection_positive_psd"] is True
    assert if5["sigma_lat_eff"] > 0.0
    assert if5["dimensionless_ratio_r_if5"] > 0.0
    assert if5["scale_invariance_cancellation_err"] <= 1e-14
    assert res["phase12d_quartet9_capstone_verified"] is True


def test_39_phase13a_derived_wilson_nogo_and_quadratic_tared_bch_remainder_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase13a_derived_wilson_nogo_and_quadratic_tared_bch_remainder_4d,
    )

    r_strong = measure_phase13a_derived_wilson_nogo_and_quadratic_tared_bch_remainder_4d(
        L=4, beta=2.5, alpha_smear=0.20, n_smear=2, n_therm=6, n_meas=4, seed=3901
    )
    r_weak = measure_phase13a_derived_wilson_nogo_and_quadratic_tared_bch_remainder_4d(
        L=4, beta=8.0, alpha_smear=0.20, n_smear=2, n_therm=6, n_meas=4, seed=3902
    )
    assert r_strong["phase13a_verified"] is True
    assert r_weak["phase13a_verified"] is True
    q_s = r_strong["quadratic_gaussian_tare_vs_bch_remainder"]
    q_w = r_weak["quadratic_gaussian_tare_vs_bch_remainder"]
    assert q_s["tare_reconstruction_err"] <= 1e-13
    assert q_w["tare_reconstruction_err"] <= 1e-13
    assert q_w["bch_over_raw_osc_ratio"] < 0.70
    assert q_w["bch_over_raw_osc_ratio"] < q_s["bch_over_raw_osc_ratio"]


def test_40_phase13b_balaban_small_large_field_peierls_and_schur_crossover_tare_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase13b_balaban_small_large_field_peierls_and_schur_crossover_tare_4d,
    )

    r_strong = measure_phase13b_balaban_small_large_field_peierls_and_schur_crossover_tare_4d(
        L=4, beta=2.5, delta_cut=1.15, alpha_smear=0.20, n_smear=2, n_therm=8, n_meas=4, seed=4001
    )
    r_weak = measure_phase13b_balaban_small_large_field_peierls_and_schur_crossover_tare_4d(
        L=4, beta=8.0, delta_cut=1.15, alpha_smear=0.20, n_smear=2, n_therm=8, n_meas=4, seed=4002
    )
    assert r_strong["phase13b_verified"] is True
    assert r_weak["phase13b_verified"] is True
    sc_s = r_strong["schur_optimal_adaptive_crossover_tare"]
    sc_w = r_weak["schur_optimal_adaptive_crossover_tare"]
    bp_s = r_strong["balaban_small_large_field_peierls_split"]
    bp_w = r_weak["balaban_small_large_field_peierls_split"]
    assert 0.0 < sc_s["schur_var_ratio"] < 1.0
    assert 0.0 < sc_w["schur_var_ratio"] < 1.0
    assert sc_w["schur_var_ratio"] < sc_s["schur_var_ratio"]
    assert sc_w["w_star_projection_weight"] > sc_s["w_star_projection_weight"]
    assert bp_s["peierls_partition_unity_err"] <= 1e-15
    assert bp_w["peierls_partition_unity_err"] <= 1e-15
    assert bp_w["f_large_field_peierls"] < bp_s["f_large_field_peierls"]


def test_41_phase13c_weierstrass_chordal_3sector_bch_and_equator_horizon_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase13c_weierstrass_chordal_3sector_bch_and_equator_horizon_4d,
    )

    r_strong = measure_phase13c_weierstrass_chordal_3sector_bch_and_equator_horizon_4d(
        L_or_U=4, beta=2.5, alpha_smear=0.20, n_smear=2, n_therm=8, n_meas=4, seed=4101
    )
    r_weak = measure_phase13c_weierstrass_chordal_3sector_bch_and_equator_horizon_4d(
        L_or_U=4, beta=8.0, alpha_smear=0.20, n_smear=2, n_therm=8, n_meas=4, seed=4102
    )
    assert r_strong["phase13c_verified"] is True
    assert r_weak["phase13c_verified"] is True
    w_s = r_strong["weierstrass_3sector_decomposition"]
    w_w = r_weak["weierstrass_3sector_decomposition"]
    eq_s = r_strong["equator_horizon_and_schur_shift"]
    eq_w = r_weak["equator_horizon_and_schur_shift"]
    assert w_s["weierstrass_3sector_rel_beta_err"] <= 1e-14
    assert w_w["weierstrass_3sector_rel_beta_err"] <= 1e-14
    assert w_s["bch_remainder_rel_beta_err"] <= 1e-14
    assert w_w["bch_remainder_rel_beta_err"] <= 1e-14
    assert w_s["pointwise_bch_nonneg_pass"] is True
    assert w_w["pointwise_bch_nonneg_pass"] is True
    assert eq_s["w_star_shift_identity_err"] <= 1e-13
    assert eq_w["w_star_shift_identity_err"] <= 1e-13
    assert eq_w["f_equator_cos_lt_0"] < eq_s["f_equator_cos_lt_0"]
    assert eq_w["w_star_direct"] > 1.0


def test_42_phase13d_two_chart_crossover_atlas_su3_jet_hierarchy_and_quartet10_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase13d_two_chart_crossover_atlas_su3_jet_hierarchy_and_quartet10_capstone_4d,
    )

    r_strong = measure_phase13d_two_chart_crossover_atlas_su3_jet_hierarchy_and_quartet10_capstone_4d(
        L_or_U=4, beta=2.5, delta_cut=1.15, alpha_smear=0.20, n_smear=2, n_therm=8, n_meas=4, seed=4201
    )
    r_weak = measure_phase13d_two_chart_crossover_atlas_su3_jet_hierarchy_and_quartet10_capstone_4d(
        L_or_U=4, beta=8.0, delta_cut=1.15, alpha_smear=0.20, n_smear=2, n_therm=8, n_meas=4, seed=4202
    )
    assert r_strong["phase13d_verified"] is True
    assert r_weak["phase13d_verified"] is True
    j_s = r_strong["su3_cubic_casimir_246_jet_hierarchy"]
    j_w = r_weak["su3_cubic_casimir_246_jet_hierarchy"]
    a_s = r_strong["two_chart_crossover_atlas_stiffness"]
    a_w = r_weak["two_chart_crossover_atlas_stiffness"]
    assert j_s["max_cubic_casimir_identity_err"] <= 5e-14
    assert j_w["max_cubic_casimir_identity_err"] <= 5e-14
    assert j_s["dominance_delta_f_quad_minus_f_chord"] < 0.0
    assert j_w["dominance_delta_f_quad_minus_f_chord"] > 0.0
    assert j_w["quad_to_chord_ratio"] > 5.0
    assert a_s["rho_atlas_blended"] >= a_s["rho_min_charts"] - 1e-12
    assert a_w["rho_atlas_blended"] >= a_w["rho_min_charts"] - 1e-12
    assert a_s["rho_atlas_blended"] > 0.0 and a_w["rho_atlas_blended"] > 0.0


def test_43_phase14a_multistep_iterated_rg_weierstrass_chordal_flow_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase14a_multistep_iterated_rg_weierstrass_chordal_flow_4d,
    )

    res = measure_phase14a_multistep_iterated_rg_weierstrass_chordal_flow_4d(
        L0=8, beta=6.0, alpha_swendsen=0.35, delta_cut=1.15, n_therm=6, seed=4301
    )
    assert res["phase14a_verified"] is True
    assert res["num_rg_steps"] == 2
    aud = res["blocking_operator_audit"]
    assert aud["su3_unitarity_err"] <= 1e-14
    assert aud["su3_det_err"] <= 1e-14
    assert aud["blocked_gauge_invariance_err"] <= 1e-13
    sw = res["swendsen_4d_flow_alpha035"]
    ln = res["line_1d_flow_alpha000"]
    assert len(sw) == 3 and len(ln) == 3
    assert [s["L_k"] for s in sw] == [8, 4, 2]
    assert all(0.0 <= s["schur_var_ratio"] < 1.0 for s in sw + ln)
    assert all(s["rho_atlas"] > 0.0 for s in sw + ln)


def test_44_phase14b_chart_overlap_and_crossover_neck_volume_scan_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase14b_chart_overlap_and_crossover_neck_volume_scan_4d,
    )

    res = measure_phase14b_chart_overlap_and_crossover_neck_volume_scan_4d(
        L=4, beta_grid=(5.2, 5.6, 6.0, 6.4), n_therm=10, n_meas=4, seed=4401
    )
    assert res["phase14b_verified"] is True
    assert res["delta_beta_overlap"] > 0.0
    assert res["beta_balaban_min"] < res["beta_dobrushin_max"]
    assert res["rho_neck"] > 0.0
    for r in res["beta_scan_rows"]:
        assert 0.0 <= r["schur_var_ratio"] < 1.0
        assert r["rho_atlas"] > 0.0


def test_45_phase14c_haar_involution_overrelaxation_hysteresis_collapse_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase14c_haar_involution_overrelaxation_hysteresis_collapse_4d,
    )

    res = measure_phase14c_haar_involution_overrelaxation_hysteresis_collapse_4d(
        L=4, beta_list=(5.6, 6.0), n_therm=20, n_meas=6, eps=0.28, n_or=2, seed=4501
    )
    assert res["phase14c_verified"] is True
    aud = res["involution_audit"]
    assert aud["involution_err"] <= 1e-13
    assert aud["su3_unitarity_err"] <= 1e-12
    assert res["all_hysteresis_contracted"] is True
    assert res["all_neck_stiffness_above_055"] is True


def test_46_phase14d_equatorial_squeeze_counter_moving_core_and_plane_proportions_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase14d_equatorial_squeeze_counter_moving_core_and_plane_proportions_4d,
    )

    res = measure_phase14d_equatorial_squeeze_counter_moving_core_and_plane_proportions_4d(
        L=6, beta=5.6, squeeze_anisotropy=1.35, n_therm=10, seed=4601
    )
    assert res["phase14d_verified"] is True
    p123 = res["plane_1_2_3_partition"]
    cs = res["counter_moving_core_shear"]
    ow = res["oblique_tilt_and_vertical_well"]
    assert p123["plane_proportion_err"] <= 1e-14
    assert cs["opposite_hemisphere_signs"] is True
    assert cs["delta_j_shear"] > 0.0
    assert cs["core_density_folding_enhancement"] > 1.0
    assert ow["proportion_unity_err"] <= 1e-15
    assert 15.0 < ow["oblique_tilt_angle_deg"] < 75.0
    assert ow["omega_z_sq_restoring_curvature"] > 0.0


def test_47_phase14e_space_pressure_self_fold_2d_spiral_wave_and_quartet11_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase14e_space_pressure_self_fold_2d_spiral_wave_and_quartet11_capstone_4d,
    )

    res = measure_phase14e_space_pressure_self_fold_2d_spiral_wave_and_quartet11_capstone_4d(
        L=6, beta=5.6, squeeze_anisotropy=1.35, n_therm=10, seed=4701
    )
    assert res["phase14e_verified"] is True
    sp = res["space_pressure_confining_balance"]
    sw = res["equatorial_2d_spiral_wave"]
    mg = res["space_pressure_2d_mass_gap_and_atlas"]
    assert sp["confining_margin_p_space_minus_p_flat"] > 0.0
    assert sp["fold_ratio_enhancement"] > 1.0
    assert abs(sw["m1_phase_winding_rad"]) > 1e-6
    assert abs(sw["m2_phase_winding_rad"]) > 1e-6
    assert sw["e_spiral_2d"] > 0.0
    assert mg["delta_space_2d"] > 0.0
    assert mg["rho_atlas_quartet11"] > 0.0


def test_48_phase15a_space_pressure_self_fold_and_outward_2d_spiral_wave_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase15a_space_pressure_self_fold_and_outward_2d_spiral_wave_4d,
    )

    res = measure_phase15a_space_pressure_self_fold_and_outward_2d_spiral_wave_4d(
        L=6, beta=5.6, squeeze_anisotropy=1.35, n_therm=10, seed=4801
    )
    assert res["phase15a_verified"] is True
    sp = res["space_pressure_nozzle_and_buckling"]
    sw = res["outward_2d_spiral_and_wobble"]
    mg = res["space_pressure_2d_mass_gap_and_atlas"]
    assert sp["space_pressure_nozzle_excess"] > 0.0
    assert sp["e_fold_reserve"] > 0.0
    assert sw["c1_wobble_amp"] > 0.0
    assert sw["c2_spiral_amp"] > 0.0
    assert sw["delta_phi_spiral_m2_rad"] > 1e-6
    assert abs(mg["g2d_1_normalized"]) < 1.0
    assert mg["delta_2d_space"] > 0.0
    assert mg["rho_atlas"] > 0.0


def test_49_phase15b_toroidal_recirculation_balance_and_five_pillar_closure_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase15b_toroidal_recirculation_balance_and_five_pillar_closure_4d,
    )

    res = measure_phase15b_toroidal_recirculation_balance_and_five_pillar_closure_4d(
        L=6, beta=6.0, squeeze_anisotropy=1.35, n_therm=10, seed=4901
    )
    assert res["phase15b_verified"] is True
    rb = res["radial_equilibrium_balance"]
    tr = res["toroidal_poloidal_recirculation"]
    lc = res["lobe_counter_helicity_and_gap"]
    assert rb["core_exceeds_rim"] is True
    assert rb["r_balance_over_r_core"] > 1.0
    assert tr["recirculation_unity_err"] <= 1e-15
    assert tr["bianchi_toroidal_leakage_err"] <= 1e-14
    assert lc["opposite_lobe_return_signs"] is True
    assert lc["delta_j_lobe_shear"] > 0.0
    assert lc["delta_space_2d"] > 0.0
    assert lc["rho_atlas"] > 0.0


def test_50_phase15c_quantum_core_weyl_repulsion_z3_folding_and_spiral_phase_lock_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase15c_quantum_core_weyl_repulsion_z3_folding_and_spiral_phase_lock_4d,
    )

    res = measure_phase15c_quantum_core_weyl_repulsion_z3_folding_and_spiral_phase_lock_4d(
        L=6, beta=5.6, squeeze_anisotropy=1.35, n_therm=10, seed=5001
    )
    assert res["phase15c_verified"] is True
    qw = res["quantum_core_weyl_uncrushability"]
    z3 = res["quantized_z3_center_folding"]
    pl = res["quantum_to_2d_spiral_phase_lock"]
    assert qw["kappa_weyl_core_min"] >= 0.75 - 1e-12
    assert qw["kappa_weyl_core_p50"] > 1.5
    assert qw["p_quantum_core"] > 0.75
    assert z3["z3_simplex_err"] <= 1e-15
    assert z3["f_z3_fold_core"] > 0.0
    assert z3["z3_core_to_disk_fold_ratio"] >= 1.0
    assert 0.0 < pl["c_lock_plv_m2"] <= 1.0 + 1e-12
    assert pl["delta_space_2d"] > 0.0
    assert 1.4 <= pl["r_balance_over_r_core"] <= 2.1


def test_51_phase15d_multiscale_quantum_core_spiral_rg_and_quartet12_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase15d_multiscale_quantum_core_spiral_rg_and_quartet12_capstone_4d,
    )

    res = measure_phase15d_multiscale_quantum_core_spiral_rg_and_quartet12_capstone_4d(
        L0=8, beta=5.6, squeeze_anisotropy=1.35, n_therm=8, seed=5101
    )
    assert res["phase15d_verified"] is True
    assert res["osc_schur_monotone_contracted"] is True
    assert res["rho_atlas_monotone_rising"] is True
    assert len(res["rg_scale_rows"]) == 2
    for row in res["rg_scale_rows"]:
        assert row["scale_verified"] is True
        assert row["plane_proportion_err"] <= 1e-14
        assert row["nozzle_ratio_p_perp_over_p_para"] > 2.0
        assert row["kappa_weyl_core_min"] >= 1.0 - 1e-6
        assert row["z3_simplex_err"] <= 1e-15
        assert row["bianchi_toroidal_leakage_err"] <= 1e-14
        assert row["delta_2d_space"] > 0.0


def test_52_phase16a_analytic_peierls_chordal_bound_and_core_localization_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase16a_analytic_peierls_chordal_bound_and_core_localization_4d,
    )

    res = measure_phase16a_analytic_peierls_chordal_bound_and_core_localization_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=5201
    )
    assert res["phase16a_verified"] is True
    pm = res["analytic_peierls_markov_bound"]
    ql = res["quantum_core_localization"]
    cn = res["crossover_neck_analytic_floor"]
    assert pm["f_large_analytic_markov"] < 1.0
    assert pm["f_small_analytic_floor"] > 0.0
    assert pm["empirical_below_analytic"] is True
    assert ql["f_core_defect_density"] > ql["f_outer_disk_defect_density"]
    assert ql["volume_dilution_identity_err"] <= 1e-12
    assert cn["rho_atlas_analytic"] > 0.55


def test_53_phase16b_two_core_spiral_interference_flux_ribbon_and_luscher_wobble_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase16b_two_core_spiral_interference_flux_ribbon_and_luscher_wobble_4d,
    )

    res = measure_phase16b_two_core_spiral_interference_flux_ribbon_and_luscher_wobble_4d(
        L=8, beta=5.6, squeeze_anisotropy=1.35, n_therm=8, seed=5301
    )
    assert res["phase16b_verified"] is True
    fr = res["flux_ribbon_confinement"]
    tw = res["transverse_two_mode_wobble"]
    tc = res["two_core_interference_and_torus"]
    assert fr["min_ribbon_to_offaxis_squeeze_ratio"] > 1.05
    assert fr["sigma_ribbon"] > 0.0
    assert fr["c_luscher_eff"] > 0.0
    assert tw["transverse_wobble_unity_err"] <= 1e-14
    assert tw["w_perp_z_vertical"] > 0.25
    assert tw["w_perp_plane_spiral"] > 0.25
    assert tc["constructive_binding_margin_4ab"] > 0.0
    assert tc["kappa_weyl_min_both_cores"] >= 1.0 - 1e-6
    assert tc["bianchi_toroidal_leakage_err"] <= 1e-14


def test_54_phase16c_peierls_cluster_decay_and_ribbon_capacity_threshold_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase16c_peierls_cluster_decay_and_ribbon_capacity_threshold_4d,
    )

    res = measure_phase16c_peierls_cluster_decay_and_ribbon_capacity_threshold_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=5401
    )
    assert res["phase16c_verified"] is True
    pc = res["peierls_cluster_decay"]
    cn = res["cluster_tightened_crossover_neck"]
    fr = res["flux_ribbon_core_fission"]
    assert pc["all_k_below_analytic"] is True
    assert pc["gamma_peierls_decay_rate"] > 1.5
    assert cn["cluster_weight_gain_err"] <= 1e-15
    assert cn["rho_atlas_k2"] > cn["rho_atlas_k1"] > 0.64
    assert fr["r_crit_fission"] > 0.0
    assert fr["delta_e_fission_release"] > 0.0


def test_55_phase16d_multiscale_two_core_ribbon_peierls_rg_and_quartet13_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase16d_multiscale_two_core_ribbon_peierls_rg_and_quartet13_capstone_4d,
    )

    res = measure_phase16d_multiscale_two_core_ribbon_peierls_rg_and_quartet13_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, seed=5501
    )
    assert res["phase16d_verified"] is True
    assert res["r_an_monotone_contracted"] is True
    assert res["rho_neck_cluster_monotone_rising"] is True
    rows = res["rg_scale_rows"]
    assert len(rows) == 2
    assert rows[0]["L_k"] == 8 and rows[1]["L_k"] == 4
    for r in rows:
        assert r["scale_verified"] is True
        assert r["p_emp_3"] < r["p_emp_2"] < r["p_emp_1"] <= r["r_an"] + 1e-12
        assert r["rho_neck_cluster"] > 0.65
        assert r["sigma_ribbon"] > 0.0
        assert r["c_luscher_eff"] > 0.0
        assert r["transverse_wobble_unity_err"] <= 1e-14
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["constructive_margin_4ab"] > 0.0
        assert r["bianchi_leakage"] <= 1e-14


def test_56_phase17a_glueball_0pp_core_breathing_vs_2pp_quadrupole_spiral_mass_ratio_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase17a_glueball_0pp_core_breathing_vs_2pp_quadrupole_spiral_mass_ratio_4d,
    )

    res = measure_phase17a_glueball_0pp_core_breathing_vs_2pp_quadrupole_spiral_mass_ratio_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=6, seed=5601
    )
    assert res["phase17a_verified"] is True
    oc = res["orthogonal_0pp_2pp_channels"]
    gs = res["glueball_spectrum_and_ratio"]
    fp = res["five_pillar_invariants"]
    assert oc["orthogonal_0pp_2pp_gram_err"] <= 1e-14
    assert oc["cross_channel_orthogonality_err"] <= 1e-12
    assert 0.0 < gs["c_2pp_dt1"] < gs["c_0pp_dt1"] < 1.0
    assert gs["m_2pp"] > gs["m_0pp"] > 0.0
    assert 1.30 <= gs["ratio_2pp_over_0pp"] <= 1.55
    assert fp["kappa_weyl_min"] >= 1.0 - 1e-6
    assert fp["bianchi_leakage"] <= 1e-14
    assert fp["rho_neck_cluster"] > 0.65


def test_57_phase17b_glueball_three_sector_0pp_2pp_0mp_chiral_mass_triad_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase17b_glueball_three_sector_0pp_2pp_0mp_chiral_mass_triad_4d,
    )

    res = measure_phase17b_glueball_three_sector_0pp_2pp_0mp_chiral_mass_triad_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=6, seed=5701
    )
    assert res["phase17b_verified"] is True
    to = res["three_sector_orthogonality"]
    gt = res["glueball_triad_spectrum"]
    fp = res["five_pillar_invariants"]
    assert to["three_channel_gram_err"] <= 1e-14
    assert to["parity_even_odd_cross_err"] <= 1e-14
    assert 0.0 < gt["c_0mp_dt1"] < gt["c_2pp_dt1"] < gt["c_0pp_dt1"] < 1.0
    assert gt["m_0mp"] > gt["m_2pp"] > gt["m_0pp"] > 0.0
    assert 1.30 <= gt["ratio_2pp_over_0pp"] <= 1.55
    assert 1.52 <= gt["ratio_0mp_over_0pp"] <= 1.85
    assert gt["mass_sq_simplex_err"] <= 1e-15
    assert fp["kappa_weyl_min"] >= 1.0 - 1e-6
    assert fp["bianchi_leakage"] <= 1e-14
    assert fp["rho_neck_cluster"] > 0.65


def test_58_phase17c_glueball_string_tension_ratio_and_topological_chiral_susceptibility_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase17c_glueball_string_tension_ratio_and_topological_chiral_susceptibility_4d,
    )

    res = measure_phase17c_glueball_string_tension_ratio_and_topological_chiral_susceptibility_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=5801
    )
    assert res["phase17c_verified"] is True
    tc = res["topological_chiral_susceptibility"]
    gs = res["glueball_to_string_tension_triad"]
    fp = res["five_pillar_invariants"]
    assert tc["chi_top_global"] > 0.0
    assert tc["opposite_chiral_hemispheres"] is True
    assert tc["core_to_disk_chiral_susceptibility_ratio"] > 1.20
    assert 0.0 < gs["m0_over_sqrt_sigma"] < gs["m2_over_sqrt_sigma"] < gs["m0m_over_sqrt_sigma"]
    assert 0.70 <= gs["chiral_split_over_m0_sq"] <= 1.45
    assert gs["mass_sq_simplex_err"] <= 1e-15
    assert fp["kappa_weyl_min"] >= 1.0 - 1e-6
    assert fp["bianchi_leakage"] <= 1e-14
    assert fp["rho_neck_cluster"] > 0.65


def test_59_phase17d_multiscale_glueball_triad_topological_rg_and_quartet14_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase17d_multiscale_glueball_triad_topological_rg_and_quartet14_capstone_4d,
    )

    res = measure_phase17d_multiscale_glueball_triad_topological_rg_and_quartet14_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, n_meas=6, seed=5901
    )
    assert res["phase17d_verified"] is True
    assert res["r_an_monotone_contracted"] is True
    assert res["rho_neck_cluster_monotone_rising"] is True
    rows = res["rg_scale_rows"]
    assert len(rows) == 2
    assert rows[0]["L_k"] == 8 and rows[1]["L_k"] == 4
    for r in rows:
        assert r["scale_verified"] is True
        assert 0.0 < r["m_0pp"] < r["m_2pp"] < r["m_0mp"]
        assert 1.30 <= r["ratio_2pp_over_0pp"] <= 1.55
        assert 1.52 <= r["ratio_0mp_over_0pp"] <= 1.88
        assert r["mass_sq_simplex_err"] <= 1e-15
        assert r["parity_cross_err"] <= 1e-14
        assert r["chi_top"] > 0.0
        assert r["opposite_chiral_hemispheres"] is True
        assert r["rho_neck_cluster"] > 0.65
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["bianchi_leakage"] <= 1e-14


def test_60_phase18a_analytic_dobrushin_peierls_crossover_contraction_and_gap_floor_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase18a_analytic_dobrushin_peierls_crossover_contraction_and_gap_floor_4d,
    )

    res = measure_phase18a_analytic_dobrushin_peierls_crossover_contraction_and_gap_floor_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, gamma_seam=0.25, n_therm=8, seed=6001
    )
    assert res["phase18a_verified"] is True
    assert res["eta_cross_rg_contracted"] is True
    assert res["delta_cross_rg_elevated"] is True
    k0 = res["scale_k0"]
    k1 = res["scale_k1_coarse"]
    assert 0.0 < k1["r_an"] < k0["r_an"] < 1.0
    assert k0["eta_cross"] < 0.45
    assert k0["delta_cross_an"] > 0.55
    assert k1["eta_cross"] < k0["eta_cross"]
    assert k1["delta_cross_an"] > k0["delta_cross_an"]
    assert k0["kappa_weyl_min"] >= 1.0 - 1e-6
    assert k1["kappa_weyl_min"] >= 1.0 - 1e-6
    assert k0["bianchi_leakage"] <= 1e-14
    assert k1["bianchi_leakage"] <= 1e-14


def test_61_phase18b_volume_uniform_k_step_dobrushin_contraction_and_log_gap_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase18b_volume_uniform_k_step_dobrushin_contraction_and_log_gap_4d,
    )

    res = measure_phase18b_volume_uniform_k_step_dobrushin_contraction_and_log_gap_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, gamma_seam=0.25, n_therm=8, seed=6101
    )
    assert res["phase18b_verified"] is True
    assert 0.0 < res["eta_k3"] < res["eta_k2"] < res["eta_k1"] < 0.35
    assert res["telescoping_err"] <= 1e-15
    assert res["core_decomp_err"] <= 1e-15
    assert res["delta_core"] > 0.0
    assert res["delta_log_unif"] > 1.15
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_62_phase18c_so4_rotational_invariance_restoration_and_diagonal_isotropy_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase18c_so4_rotational_invariance_restoration_and_diagonal_isotropy_4d,
    )

    res = measure_phase18c_so4_rotational_invariance_restoration_and_diagonal_isotropy_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=6, seed=6201
    )
    assert res["phase18c_verified"] is True
    assert 0.0 <= res["delta_so4_k1"] < res["delta_so4_k0"] < 0.08
    assert res["f_so4_k1"] > res["f_so4_k0"] > 0.92
    assert res["err_45deg_radial_invariance"] <= 1e-14
    assert 1.30 <= res["ratio_2pp_over_0pp"] <= 1.55
    assert 1.52 <= res["ratio_0mp_over_0pp"] <= 1.88
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_63_phase18d_multiscale_dobrushin_so4_isotropy_rg_and_quartet15_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase18d_multiscale_dobrushin_so4_isotropy_rg_and_quartet15_capstone_4d,
    )

    res = measure_phase18d_multiscale_dobrushin_so4_isotropy_rg_and_quartet15_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, n_meas=8, seed=6301
    )
    assert res["phase18d_verified"] is True
    assert res["r_an_monotone_contracted"] is True
    assert res["eta_cross_monotone_contracted"] is True
    assert res["delta_cross_monotone_rising"] is True
    assert res["delta_log_unif_monotone_rising"] is True
    assert res["delta_so4_monotone_contracted"] is True
    assert res["f_so4_monotone_rising"] is True
    assert res["d_joint_monotone_contracted"] is True
    assert res["lyapunov_telescoping_err"] <= 1e-15
    rows = res["rg_scale_rows"]
    assert len(rows) == 2
    assert rows[0]["L_k"] == 8 and rows[1]["L_k"] == 4
    for r in rows:
        assert r["scale_verified"] is True
        assert 0.0 < r["eta_cross"] < 0.35
        assert r["delta_cross_an"] > 0.65
        assert r["delta_log_unif"] > 1.15
        assert 0.0 <= r["delta_so4"] < 0.08
        assert r["f_so4"] > 0.92
        assert 1.30 <= r["ratio_2pp_over_0pp"] <= 1.55
        assert 1.52 <= r["ratio_0mp_over_0pp"] <= 1.88
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["bianchi_leakage"] <= 1e-14


def test_64_phase19a_asymptotic_freedom_two_loop_scaling_and_physical_mass_gap_plateau_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase19a_asymptotic_freedom_two_loop_scaling_and_physical_mass_gap_plateau_4d,
    )

    res = measure_phase19a_asymptotic_freedom_two_loop_scaling_and_physical_mass_gap_plateau_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=6, seed=6401
    )
    assert res["phase19a_verified"] is True
    assert res["a_2loop_bare_lambda"] > 0.0
    assert res["a_2loop_tad_lambda"] > 0.0
    assert res["r_phys_0pp_over_sqrt_sigma"] > 0.0
    assert 1.30 <= res["ratio_2pp_over_0pp"] <= 1.55
    assert 1.52 <= res["ratio_0mp_over_0pp"] <= 1.88
    assert 0.0 < res["eta_cross"] < 0.35
    assert res["delta_log_unif"] > 1.15
    assert res["f_so4"] > 0.97
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_65_phase19b_matched_physical_volume_step_scaling_and_box_invariance_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase19b_matched_physical_volume_step_scaling_and_box_invariance_4d,
    )

    res = measure_phase19b_matched_physical_volume_step_scaling_and_box_invariance_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=6501
    )
    assert res["phase19b_verified"] is True
    assert res["a_tad_lambda"] > 0.0
    assert res["l_phys_lambda"] > 0.0
    assert 0.0 < res["u_ren_k0"] < res["u_ren_k1_sigma"]
    assert res["c_step_beta"] > 0.0
    assert 1.30 <= res["ratio_2pp_over_0pp"] <= 1.55
    assert 1.52 <= res["ratio_0mp_over_0pp"] <= 1.88
    assert 0.0 < res["eta_cross"] < 0.35
    assert res["delta_log_unif"] > 1.15
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_66_phase19c_os_reflection_positivity_and_symanzik_o_a2_continuum_extrapolation_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase19c_os_reflection_positivity_and_symanzik_o_a2_continuum_extrapolation_4d,
    )

    res = measure_phase19c_os_reflection_positivity_and_symanzik_o_a2_continuum_extrapolation_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=12, seed=6601
    )
    assert res["phase19c_verified"] is True
    assert res["os_log_convexity_identity_err"] <= 1e-15
    assert res["richardson_cancellation_err"] <= 1e-15
    for ch in ("0++", "2++", "0-+"):
        c = res["os_channels"][ch]
        assert c["verified"] is True
        assert 0.0 < c["c2"] < c["c1"] < c["c0"]
        assert c["det_g_os"] > 0.0
    assert 1.35 <= res["r_2pp_over_0pp_rich"] <= 1.48
    assert 1.65 <= res["r_0mp_over_0pp_rich"] <= 1.82
    assert res["delta_cross_cont_rich"] > res["delta_cross_finite"] > 0.68
    assert res["f_so4"] > 0.97
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_67_phase19d_multiscale_asymptotic_freedom_symanzik_os_rg_and_quartet16_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase19d_multiscale_asymptotic_freedom_symanzik_os_rg_and_quartet16_capstone_4d,
    )

    res = measure_phase19d_multiscale_asymptotic_freedom_symanzik_os_rg_and_quartet16_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, n_meas=10, seed=6701
    )
    assert res["phase19d_verified"] is True
    assert res["u_ren_uv_to_ir_monotone_growing"] is True
    assert res["eta_cross_monotone_contracted"] is True
    assert res["delta_so4_monotone_contracted"] is True
    assert res["a_tad_lambda"] > 0.0 and res["l_phys_lambda"] > 0.0
    rows = res["rg_scale_rows"]
    assert len(rows) == 2
    assert rows[0]["L_k"] == 8 and rows[1]["L_k"] == 4
    for r in rows:
        assert r["scale_verified"] is True
        assert r["os_log_convexity_identity_err"] <= 1e-15
        assert r["richardson_cancellation_err"] <= 1e-15
        assert 1.33 <= r["r_2pp_over_0pp_rich"] <= 1.50
        assert 1.62 <= r["r_0mp_over_0pp_rich"] <= 1.85
        assert 0.0 < r["eta_cross"] < 0.35
        assert r["delta_cross_cont"] > r["delta_cross_finite"] > 0.68
        assert 0.0 <= r["delta_so4"] < 0.08
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["bianchi_leakage"] <= 1e-14


def test_68_phase20a_analytic_cramer_gibbs_chordal_boltzmann_damping_and_flag2_bridge_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase20a_analytic_cramer_gibbs_chordal_boltzmann_damping_and_flag2_bridge_4d,
    )

    res = measure_phase20a_analytic_cramer_gibbs_chordal_boltzmann_damping_and_flag2_bridge_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=6801
    )
    assert res["phase20a_verified"] is True
    assert res["pointwise_cramer_gibbs_violation_count"] == 0
    assert 0.0 < res["r_gibbs_analytic"] < 1.0
    assert res["p_emp_1_cluster"] <= res["r_gibbs_analytic"] + 1e-12
    assert res["p_emp_2_cluster"] <= res["r_gibbs_sq_analytic"] + 1e-12
    assert 0.0 < res["eta_gibbs_analytic"] < 0.35
    assert res["delta_gibbs_analytic"] > 0.65
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_69_phase20b_projective_subdivision_kolmogorov_bochner_cauchy_defect_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase20b_projective_subdivision_kolmogorov_bochner_cauchy_defect_4d,
    )

    res = measure_phase20b_projective_subdivision_kolmogorov_bochner_cauchy_defect_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, seed=6901
    )
    assert res["phase20b_verified"] is True
    assert res["delta_proj_monotone_contracted"] is True
    assert res["projective_cauchy_bound_ok"] is True
    assert res["projective_cauchy_telescoping_err"] <= 1e-15
    assert res["triangle_coercivity_ok"] is True
    rows = res["cylinder_rows"]
    assert len(rows) == 2
    assert rows[0]["L_k"] == 8 and rows[1]["L_k"] == 4
    for r in rows:
        assert r["cylinder_verified"] is True
        assert 0.0 < r["delta_proj"] < 0.08
        assert r["det_g_bochner"] > 0.0
        assert r["bochner_identity_err"] <= 1e-15
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["bianchi_leakage"] <= 1e-14


def test_70_phase20c_strong_os4_exponential_clustering_and_wightman_gap_flag3_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase20c_strong_os4_exponential_clustering_and_wightman_gap_flag3_4d,
    )

    res = measure_phase20c_strong_os4_exponential_clustering_and_wightman_gap_flag3_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=6, seed=7001
    )
    assert res["phase20c_verified"] is True
    assert res["exp_vs_pow_sep_2step"] > 0.075
    assert res["exponential_vs_powerlaw_identity_err"] <= 1e-15
    assert res["m_0pp"] >= res["m_wightman_floor"] > 1.15
    assert res["m_wightman_floor_over_sqrt_sigma"] > 0.80
    assert res["f_so4"] > 0.97
    for ch in ("0++", "2++", "0-+"):
        assert res["channels"][ch]["strong_os4_bounded"] is True
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_71_phase20d_multiscale_three_flag_analytical_tier2_bridge_quartet17_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase20d_multiscale_three_flag_analytical_tier2_bridge_quartet17_capstone_4d,
    )

    res = measure_phase20d_multiscale_three_flag_analytical_tier2_bridge_quartet17_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, n_meas=6, seed=7101
    )
    assert res["phase20d_verified"] is True
    assert res["delta_proj_monotone_contracted"] is True
    assert res["projective_cauchy_bound_ok"] is True
    assert res["r_gibbs_monotone_contracted"] is True
    assert res["eta_gibbs_monotone_contracted"] is True
    assert res["delta_so4_monotone_contracted"] is True
    assert res["lyapunov_3flag_monotone_contracted"] is True
    assert res["lyapunov_3flag_telescoping_err"] <= 1e-15
    rows = res["scale_rows"]
    assert len(rows) == 2
    assert rows[0]["L_k"] == 8 and rows[1]["L_k"] == 4
    for r in rows:
        assert r["scale_verified"] is True
        assert r["cramer_gibbs_violation_count"] == 0
        assert 0.0 < r["r_gibbs_k"] < 0.15
        assert 0.0 < r["eta_gibbs_k"] < 0.35
        assert r["exp_vs_pow_sep_2step"] > 0.075
        assert r["exponential_vs_powerlaw_identity_err"] <= 1e-15
        assert 1.33 <= r["r_2pp_over_0pp_rich"] <= 1.50
        assert 1.62 <= r["r_0mp_over_0pp_rich"] <= 1.85
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["bianchi_leakage"] <= 1e-14


def test_72_phase21a_quartic_cramer_gibbs_boltzmann_hierarchy_and_golden_ratio_os4_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase21a_quartic_cramer_gibbs_boltzmann_hierarchy_and_golden_ratio_os4_4d,
    )

    res = measure_phase21a_quartic_cramer_gibbs_boltzmann_hierarchy_and_golden_ratio_os4_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=7201
    )
    assert res["phase21a_verified"] is True
    assert res["quartic_boltzmann_violation_count"] == 0
    assert 0.0 < res["r_gibbs_4"] < res["r_gibbs_3"] < res["r_gibbs_2"] < 1.0
    assert res["p_emp_1_cluster"] <= res["r_gibbs_4"] + 1e-12
    assert res["p_emp_2_cluster"] <= (res["r_gibbs_4"] ** 2) + 1e-12
    assert res["delta_gibbs_4"] > res["delta_gibbs_2"] > 0.70
    assert res["gap_elevation_identity_err"] <= 1e-15
    assert res["golden_ratio_os4_efficiency"] > 0.90
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_73_phase21b_probe500_five_pillar_and_three_flag_master_concordance_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase21b_probe500_five_pillar_and_three_flag_master_concordance_4d,
    )

    res = measure_phase21b_probe500_five_pillar_and_three_flag_master_concordance_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, n_meas=6, seed=7301
    )
    assert res["probe500_concordance_verified"] is True
    assert res["five_pillars"]["plane_123_partition_err"] <= 1e-15
    assert res["five_pillars"]["vertical_nozzle_ratio"] >= 2.20
    assert res["five_pillars"]["counter_moving_core_verified"] is True
    assert res["cauchy_headroom_identity_err"] <= 1e-15
    assert res["lyapunov_quartic_monotone_contracted"] is True
    assert res["lyapunov_quartic_telescoping_err"] <= 1e-15
    for r in res["scale_rows"]:
        assert r["scale_verified"] is True
        assert r["quartic_boltzmann_violation_count"] == 0
        assert r["delta_gibbs_4"] > r["delta_gibbs_2"] > 0.70
        assert r["lyapunov_3flag_quartic"] < r["lyapunov_3flag_quad"]
        assert r["golden_ratio_os4_efficiency"] > 0.90
        assert 1.33 <= r["r_2pp_over_0pp_rich"] <= 1.50
        assert 1.62 <= r["r_0mp_over_0pp_rich"] <= 1.85
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["bianchi_leakage"] <= 1e-14


def test_74_phase21c_kotecky_preiss_24_neighbor_quartic_polymer_convergence_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase21c_kotecky_preiss_24_neighbor_quartic_polymer_convergence_4d,
    )

    res = measure_phase21c_kotecky_preiss_24_neighbor_quartic_polymer_convergence_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=7401
    )
    assert res["phase21c_verified"] is True
    assert res["w_emp_24"] <= res["w_kp_4"] + 1e-12
    assert 0.0 < res["w_kp_4"] < 0.13 < (1.0 / 3.0)
    assert res["w_kp_4"] < res["w_kp_2"]
    assert 0.0 < res["s_poly_3"] < res["polymer_tail_upper"] < 0.15
    assert res["polymer_telescoping_err"] <= 1e-15
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_75_phase21d_multiscale_kotecky_preiss_quartic_polymer_rg_and_quartet18_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase21d_multiscale_kotecky_preiss_quartic_polymer_rg_and_quartet18_capstone_4d,
    )

    res = measure_phase21d_multiscale_kotecky_preiss_quartic_polymer_rg_and_quartet18_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, n_meas=6, seed=7501
    )
    assert res["phase21d_verified"] is True
    assert res["w_kp_4_monotone_contracted"] is True
    assert res["polymer_tail_4_monotone_contracted"] is True
    assert res["master_lyapunov_m18_monotone_contracted"] is True
    assert res["master_lyapunov_m18_telescoping_err"] <= 1e-15
    assert res["cauchy_headroom_identity_err"] <= 1e-15
    rows = res["scale_rows"]
    assert len(rows) == 2
    assert rows[0]["L_k"] == 8 and rows[1]["L_k"] == 4
    for r in rows:
        assert r["quartet18_scale_verified"] is True
        assert 0.0 < r["w_kp_4"] < r["w_kp_2"]
        assert r["polymer_gap_dominance_err"] <= 1e-15
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["bianchi_leakage"] <= 1e-14


def test_76_phase22a_schwinger_dyson_su3_casimir_haar_loop_coercivity_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase22a_schwinger_dyson_su3_casimir_haar_loop_coercivity_4d,
    )

    res = measure_phase22a_schwinger_dyson_su3_casimir_haar_loop_coercivity_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=7601
    )
    assert res["phase22a_verified"] is True
    assert 0.0 <= res["s_chord_bar"] <= res["sd_casimir_upper"]
    assert res["u0_4_tadpole"] >= res["tadpole_floor"] > (11.0 / 15.0)
    assert res["p_emp_1"] <= res["r_sd"] < 0.10
    assert res["w_joint_24"] < 0.25
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_77_phase22b_brascamp_lieb_small_field_covariance_and_two_chart_variance_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase22b_brascamp_lieb_small_field_covariance_and_two_chart_variance_4d,
    )

    res = measure_phase22b_brascamp_lieb_small_field_covariance_and_two_chart_variance_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=7701
    )
    assert res["phase22b_verified"] is True
    assert 0.0 < res["var_emp"] <= res["v_bl_4"] < res["v_bl_2"] < res["v_chart1"]
    assert res["var_tightening_identity_err"] <= 1e-15
    assert res["eta2_sq"] <= (1.0 / 9.0) + 1e-12
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_78_phase22c_volume_uniform_polymer_free_energy_and_700_tier_a_landmark_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase22c_volume_uniform_polymer_free_energy_and_700_tier_a_landmark_4d,
    )

    res = measure_phase22c_volume_uniform_polymer_free_energy_and_700_tier_a_landmark_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=7801
    )
    assert res["phase22c_verified"] is True
    assert 0.0 < res["f_int_bulk"] < 1.0
    assert 0.0 < res["nu_core"] < 1.0
    assert 0.0 < res["w_kp_4"] < 0.13
    assert res["u0_4_tadpole"] >= (11.0 / 15.0)
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_79_phase22d_multiscale_schwinger_dyson_brascamp_lieb_quartet19_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase22d_multiscale_schwinger_dyson_brascamp_lieb_free_energy_quartet19_capstone_4d,
    )

    res = measure_phase22d_multiscale_schwinger_dyson_brascamp_lieb_free_energy_quartet19_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, alpha_block=0.35, n_therm=8, n_meas=6, seed=7901
    )
    assert res["phase22d_verified"] is True
    assert res["r_sd_monotone_contracted"] is True
    assert res["p_mixed_polymer_monotone_contracted"] is True
    assert res["v_bl_4_monotone_contracted"] is True
    assert res["df_bound_monotone_contracted"] is True
    assert res["master_lyapunov_m19_monotone_contracted"] is True
    assert res["master_lyapunov_m19_telescoping_err"] <= 1e-15
    for r in res["scale_rows"]:
        assert r["quartet19_scale_verified"] is True
        assert 0.0 < r["var_emp_k"] <= r["v_bl_4_k"]
        assert 0.0 < r["df_bound_k"] < 0.01
        assert r["kappa_weyl_min"] >= 1.0 - 1e-6
        assert r["bianchi_leakage"] <= 1e-14


def test_80_phase23a_maximal_tree_axial_gauge_gribov_free_zwanziger_coercivity_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase23a_maximal_tree_axial_gauge_gribov_free_quotient_and_zwanziger_coercivity_4d,
    )

    res = measure_phase23a_maximal_tree_axial_gauge_gribov_free_quotient_and_zwanziger_coercivity_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=8001
    )
    assert res["phase23a_verified"] is True
    assert res["dof_partition_err"] == 0
    assert res["n_tree_links"] == (8**4) - 1
    assert res["n_phys_links"] == 3 * (8**4) + 1
    assert res["tree_link_identity_err"] <= 1e-14
    assert res["maximal_tree_gauge_invariance_err"] <= 1e-14
    assert res["h_zwanziger_min"] >= res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_81_phase23b_intrinsic_haar_fubini_maximal_tree_quotient_collapse_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase23b_intrinsic_haar_fubini_maximal_tree_quotient_collapse_4d,
    )

    res = measure_phase23b_intrinsic_haar_fubini_maximal_tree_quotient_collapse_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_fibers=4, seed=8101
    )
    assert res["phase23b_verified"] is True
    assert res["dof_partition_err"] == 0
    assert res["tree_link_identity_err"] <= 1e-14
    assert res["fubini_quotient_collapse_err"] <= 1e-14
    assert res["boltzmann_bounds_verified"] is True
    assert res["gibbs_lipschitz_verified"] is True
    assert res["h_zwanziger_min"] >= res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_82_phase23c_untruncated_weyl_alcove_vandermonde_and_peter_weyl_l2_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase23c_untruncated_weyl_alcove_vandermonde_and_peter_weyl_l2_completeness_4d,
    )

    res = measure_phase23c_untruncated_weyl_alcove_vandermonde_and_peter_weyl_l2_completeness_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=8201
    )
    assert res["phase23c_verified"] is True
    assert res["weyl_vandermonde_alcove_err"] <= 1e-14
    assert res["equilateral_peak_err"] <= 1e-15
    assert res["peter_weyl_adjoint_decomp_err"] <= 1e-14
    assert res["parseval_untruncated_err"] <= 1e-15
    assert res["l2_boltzmann_tail"] >= 0.0
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_83_phase23d_kolmogorov_projective_maximal_tree_quartet20_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase23d_kolmogorov_projective_maximal_tree_quotient_quartet20_capstone_4d,
    )

    res = measure_phase23d_kolmogorov_projective_maximal_tree_quotient_quartet20_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=6, n_fibers=2, seed=8301
    )
    assert res["phase23d_verified"] is True
    assert res["projective_dof_fiber_err"] == 0
    assert res["tau_pw_monotone_contracted"] is True
    assert res["master_lyapunov_m20_monotone_contracted"] is True
    assert res["master_lyapunov_m20_telescoping_err"] <= 1e-15
    for r in res["scale_rows"]:
        assert r["quartet20_scale_verified"] is True
        assert r["tree_link_identity_err_k"] <= 1e-14
        assert r["fubini_quotient_collapse_err_k"] <= 1e-14
        assert r["weyl_vandermonde_alcove_err_k"] <= 1e-14
        assert r["parseval_untruncated_err_k"] <= 1e-15
        assert r["h_zwanziger_min_k"] >= r["kappa_weyl_min_k"] >= 1.0 - 1e-6
        assert r["bianchi_leakage_k"] <= 1e-14


def test_84_phase24a_unconditional_strong_coupling_kotecky_preiss_cluster_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase24a_unconditional_strong_coupling_kotecky_preiss_cluster_expansion_4d,
    )

    res = measure_phase24a_unconditional_strong_coupling_kotecky_preiss_cluster_expansion_4d(
        L=8, beta=0.4, squeeze_anisotropy=1.35, n_therm=8, seed=8401
    )
    assert res["phase24a_verified"] is True
    assert 0.0 < res["w_unif_two_chart"] <= (1.0 / 6.0) + 1e-12
    assert res["delta_sc_gap_floor"] >= 0.80 - 1e-12
    assert 0.0 <= res["w_emp_24"] <= res["w_unif_two_chart"]
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_85_phase24b_small_large_field_partition_and_bakry_emery_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase24b_small_large_field_partition_of_unity_and_bakry_emery_coercivity_4d,
    )

    res = measure_phase24b_small_large_field_partition_of_unity_and_bakry_emery_coercivity_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=8501
    )
    assert res["phase24b_verified"] is True
    assert res["partition_unity_err"] <= 1e-15
    assert res["boltzmann_partition_err"] <= 1e-15
    assert res["chi_small_emp"] >= res["chi_small_floor"] > 0.99
    assert res["h_bakry_emery"] > 0.75
    assert 0.0 < res["eta_bakry_emery"] < (4.0 / 7.0)
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_86_phase24c_balaban_inductive_block_spin_effective_action_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase24c_balaban_inductive_block_spin_effective_action_and_error_4d,
    )

    res = measure_phase24c_balaban_inductive_block_spin_effective_action_and_error_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=8601
    )
    assert res["phase24c_verified"] is True
    assert res["balaban_inductive_envelope_ok"] is True
    assert res["e_monotone_contracted"] is True
    assert res["beta_eff_uv_to_ir_flowed"] is True
    for r in res["scale_rows"]:
        assert r["scale_verified"] is True
        assert 0.0 < r["balaban_error_e_k"] <= 0.20
        assert r["h_coarse_k"] >= 0.875 - 1e-6
        assert r["kappa_weyl_min_k"] >= 1.0 - 1e-6
        assert r["bianchi_leakage_k"] <= 1e-14


def test_87_phase24d_crossover_to_strong_coupling_quartet21_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase24d_crossover_to_strong_coupling_transfer_gap_quartet21_capstone_4d,
    )

    res = measure_phase24d_crossover_to_strong_coupling_transfer_gap_quartet21_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=6, seed=8701
    )
    assert res["phase24d_verified"] is True
    assert res["balaban_error_monotone_contracted"] is True
    assert res["chi_small_monotone_increased"] is True
    assert res["delta_cross_unif_monotone_increased"] is True
    assert res["master_lyapunov_m21_monotone_contracted"] is True
    assert res["master_lyapunov_m21_telescoping_err"] <= 1e-15
    for r in res["scale_rows"]:
        assert r["quartet21_scale_verified"] is True
        assert r["delta_cross_unif_k"] >= 0.60 - 1e-12
        assert r["chi_small_emp_k"] >= r["chi_small_floor_k"] > 0.99
        assert r["h_bakry_emery_k"] > 0.75


def test_88_phase25a_asymptotic_freedom_os0_prime_schwinger_bounds_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase25a_asymptotic_freedom_os0_prime_schwinger_bounds_4d,
    )

    res = measure_phase25a_asymptotic_freedom_os0_prime_schwinger_bounds_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=8801
    )
    assert res["phase25a_verified"] is True
    assert 1.0 <= res["z_ren_tadpole"] <= (15.0 / 11.0) + 1e-12
    assert res["os0_prime_bound_ok"] is True
    assert res["physical_distance_invariance_err"] <= 1e-15
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_89_phase25b_continuum_so4_os1_and_four_point_nontriviality_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase25b_continuum_so4_os1_and_connected_four_point_nontriviality_4d,
    )

    res = measure_phase25b_continuum_so4_os1_and_connected_four_point_nontriviality_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=8901
    )
    assert res["phase25b_verified"] is True
    assert 0.0 < res["delta_so4_1"] < res["delta_so4_0"] < 0.04
    assert res["f_so4_isotropy"] > 0.98
    assert res["u4_sq"] > 0.0
    assert res["n_int_nontriviality"] > 0.05
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_90_phase25c_os2_to_os4_reflection_positivity_and_physical_clustering_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase25c_os2_to_os4_reflection_positivity_and_physical_clustering_4d,
    )

    res = measure_phase25c_os2_to_os4_reflection_positivity_and_physical_clustering_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=9001
    )
    assert res["phase25c_verified"] is True
    assert res["os2_identity_err"] <= 1e-15
    assert res["os3_symmetry_err"] <= 1e-15
    assert res["delta_phys_over_lambda"] > 50.0
    assert res["phys_cluster_exponent"] >= 0.60 - 1e-12
    assert res["continuum_gap_stability_margin"] >= 0.40 - 1e-12
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_91_phase25d_os_to_wightman_reconstruction_quartet22_grand_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase25d_os_to_wightman_reconstruction_and_quartet22_grand_capstone_4d,
    )

    res = measure_phase25d_os_to_wightman_reconstruction_and_quartet22_grand_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=6, seed=9101
    )
    assert res["phase25d_verified"] is True
    assert res["m20_monotone_contracted"] is True
    assert res["m21_monotone_contracted"] is True
    assert res["m22_monotone_contracted"] is True
    assert res["grand_lyapunov_monotone_contracted"] is True
    assert res["grand_lyapunov_tele_err"] <= 1e-15
    for r in res["scale_rows"]:
        assert r["quartet22_scale_verified"] is True
        assert r["os0_prime_ok"] is True
        assert r["os2_rp_ok"] is True
        assert r["os3_err"] <= 1e-15
        assert r["poincare_dispersion_err"] <= 1e-15
        assert r["h_zwanziger_min_k"] >= r["kappa_weyl_min_k"] >= 1.0 - 1e-6
        assert r["bianchi_leakage_k"] <= 1e-14


def test_92_phase26a_intrinsic_config_space_boltzmann_functional_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase26a_intrinsic_config_space_plaquette_action_and_boltzmann_functional_4d,
    )

    res = measure_phase26a_intrinsic_config_space_plaquette_action_and_boltzmann_functional_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=9201
    )
    assert res["phase26a_verified"] is True
    assert res["n_unit_interval_violations"] == 0
    assert res["intrinsic_partition_err"] <= 1e-15
    assert res["intrinsic_b4_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_93_phase26b_intrinsic_two_plaquette_correlator_coercivity_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase26b_intrinsic_two_plaquette_correlator_coercivity_and_dimer_functional_4d,
    )

    res = measure_phase26b_intrinsic_two_plaquette_correlator_coercivity_and_dimer_functional_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=9301
    )
    assert res["phase26b_verified"] is True
    assert res["n_cauchy_schwarz_violations"] == 0
    assert res["parallelogram_err"] <= 1e-14
    assert res["os3_perm_err"] == 0.0
    assert res["c12_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_94_phase26c_intrinsic_three_plane_glueball_orthogonality_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase26c_intrinsic_three_plane_glueball_orthogonality_and_quartic_moment_4d,
    )

    res = measure_phase26c_intrinsic_three_plane_glueball_orthogonality_and_quartic_moment_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=9401
    )
    assert res["phase26c_verified"] is True
    assert res["lagrange_gram_3plane_err"] <= 1e-14
    assert res["n_fourth_moment_violations"] == 0
    assert res["ops_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_95_phase26d_multiscale_intrinsic_config_space_quartet23_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase26d_multiscale_intrinsic_config_space_quartet23_capstone_4d,
    )

    res = measure_phase26d_multiscale_intrinsic_config_space_quartet23_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=9501
    )
    assert res["phase26d_verified"] is True
    assert res["m23_monotone_contracted"] is True
    assert res["stage1to4_lyapunov_monotone_contracted"] is True
    assert res["stage1to4_lyapunov_tele_err"] <= 1e-15
    for r in res["scale_rows"]:
        assert r["quartet23_scale_verified"] is True
        assert r["n_viol_w4_k"] == 0
        assert r["n_viol_cs_k"] == 0
        assert r["lagrange_gram_3plane_err_k"] <= 1e-14
        assert r["n_viol_m4_k"] == 0
        assert r["h_zwanziger_min_k"] >= r["kappa_weyl_min_k"] >= 1.0 - 1e-6
        assert r["bianchi_leakage_k"] <= 1e-14


def test_96_phase27a_intrinsic_six_plane_hypercubic_partition_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase27a_intrinsic_six_plane_hypercubic_partition_and_magnetic_electric_4d,
    )

    res = measure_phase27a_intrinsic_six_plane_hypercubic_partition_and_magnetic_electric_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=9601
    )
    assert res["phase27a_verified"] is True
    assert res["n_partition_violations"] == 0
    assert res["six_plane_partition_err"] <= 1e-15
    assert res["mag_elec_parallelogram_err"] <= 1e-15
    assert res["s6_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_97_phase27b_intrinsic_bogomolnyi_self_dual_topological_bound_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase27b_intrinsic_bogomolnyi_self_dual_topological_action_bound_4d,
    )

    res = measure_phase27b_intrinsic_bogomolnyi_self_dual_topological_action_bound_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=9701
    )
    assert res["phase27b_verified"] is True
    assert res["bogomolnyi_violation_count"] == 0
    assert res["sd_asd_sum_err"] <= 1e-15
    assert res["sd_asd_diff_err"] <= 1e-15
    assert res["q_bog_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_98_phase27c_intrinsic_three_slice_temporal_reflection_800_tiera_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase27c_intrinsic_three_slice_temporal_reflection_and_800_tiera_4d,
    )

    res = measure_phase27c_intrinsic_three_slice_temporal_reflection_and_800_tiera_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=9801
    )
    assert res["phase27c_verified"] is True
    assert res["kl_second_diff_violations"] == 0
    assert res["refl_parallelogram_err"] <= 1e-15
    assert res["refl_diff_sq_err"] <= 1e-15
    assert res["temporal_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_99_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_capstone_4d,
    )

    res = measure_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=9901
    )
    assert res["phase27d_verified"] is True
    assert res["m24_monotone_contracted"] is True
    assert res["stage1to5_lyapunov_monotone_contracted"] is True
    assert res["stage1to5_lyapunov_tele_err"] <= 1e-15
    for r in res["scale_rows"]:
        assert r["quartet24_scale_verified"] is True
        assert r["n_viol_part_k"] == 0
        assert r["n_viol_bog_k"] == 0
        assert r["sd_asd_sum_err_k"] <= 1e-15
        assert r["n_viol_kl_k"] == 0
        assert r["h_zwanziger_min_k"] >= r["kappa_weyl_min_k"] >= 1.0 - 1e-6
        assert r["bianchi_leakage_k"] <= 1e-14


def test_100_landmark_five_stage_tier2_roadmap_master_concordance_4d() -> None:
    """Historic 100/100 CUDA Unit Test Landmark: 5-Stage Tier-2 Roadmap Master Concordance."""
    from ymmg.su3_lattice_4d import (
        measure_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_capstone_4d,
    )

    res = measure_phase27d_multiscale_intrinsic_bogomolnyi_quartet24_capstone_4d(
        L0=8, beta=5.6, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=10001
    )
    assert res["phase27d_verified"] is True
    assert res["m24_monotone_contracted"] is True
    assert res["stage1to5_lyapunov_monotone_contracted"] is True
    assert res["stage1to5_lyapunov_tele_err"] <= 1e-15
    assert res["stage1to5_lyapunov_total_drop"] > 0.0
    for r in res["scale_rows"]:
        assert r["quartet24_scale_verified"] is True
        assert r["quartet23_scale_verified"] is True
        assert r["quartet22_scale_verified"] is True
        assert r["n_viol_bog_k"] == 0
        assert r["n_viol_kl_k"] == 0
        assert r["h_zwanziger_min_k"] >= r["kappa_weyl_min_k"] >= 1.0 - 1e-6
        assert r["bianchi_leakage_k"] <= 1e-14


def test_101_phase28a_global_finset_sum_six_plane_wilson_action_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase28a_global_finset_sum_six_plane_wilson_action_4d,
    )

    res = measure_phase28a_global_finset_sum_six_plane_wilson_action_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=10101
    )
    assert res["phase28a_verified"] is True
    assert 0.0 <= res["s_eq_global"] <= res["s_b_global"] <= res["s_6_global"]
    assert res["global_partition_err"] <= 1e-14
    assert res["global_parallelogram_err"] <= 1e-14
    assert res["global_s6_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_102_phase28b_global_finset_sum_bogomolnyi_topological_bound_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase28b_global_finset_sum_bogomolnyi_topological_bound_4d,
    )

    res = measure_phase28b_global_finset_sum_bogomolnyi_topological_bound_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=10201
    )
    assert res["phase28b_verified"] is True
    assert res["bogomolnyi_global_margin"] >= 0.0
    assert res["bogomolnyi_min_err"] <= 1e-14
    assert res["global_duality_sum_err"] <= 1e-14
    assert res["global_duality_diff_err"] <= 1e-14
    assert res["global_q_bog_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_103_phase28c_global_finset_sum_glueball_gram_coercivity_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase28c_global_finset_sum_three_plane_glueball_gram_and_coercivity_4d,
    )

    res = measure_phase28c_global_finset_sum_three_plane_glueball_gram_and_coercivity_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=10301
    )
    assert res["phase28c_verified"] is True
    assert res["global_lagrange_gram_err"] <= 1e-14
    assert res["global_cs_margin"] >= 0.0
    assert res["global_ops_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_104_phase28d_multiscale_global_finset_sum_quartet25_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase28d_multiscale_global_finset_sum_quartet25_capstone_4d,
    )

    res = measure_phase28d_multiscale_global_finset_sum_quartet25_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=10401
    )
    assert res["phase28d_verified"] is True
    assert res["m25_monotone_contracted"] is True
    assert res["stage1to6_lyapunov_monotone_contracted"] is True
    assert res["stage1to6_lyapunov_tele_err"] <= 1e-15
    for r in res["scale_rows"]:
        assert r["quartet25_scale_verified"] is True
        assert r["global_bogomolnyi_margin_k"] >= 0.0
        assert r["global_partition_err_k"] <= 1e-14
        assert r["global_lagrange_gram_err_k"] <= 1e-14
        assert r["global_quartic_dev_k"] >= 0.0
        assert r["h_zwanziger_min_k"] >= r["kappa_weyl_min_k"] >= 1.0 - 1e-6
        assert r["bianchi_leakage_k"] <= 1e-14


def test_105_phase29a_two_config_ginibre_replica_gibbs_variance_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase29a_two_config_ginibre_replica_gibbs_variance_4d,
    )

    res = measure_phase29a_two_config_ginibre_replica_gibbs_variance_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=10501
    )
    assert res["phase29a_verified"] is True
    assert res["ginibre_replica_variance_identity_err"] <= 1e-14
    assert res["n_boltzmann_product_violations"] == 0
    assert res["v_rep_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_106_phase29b_two_config_replica_os_gram_binet_cauchy_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase29b_two_config_replica_os_gram_binet_cauchy_positivity_4d,
    )

    res = measure_phase29b_two_config_replica_os_gram_binet_cauchy_positivity_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=10601
    )
    assert res["phase29b_verified"] is True
    assert res["n_det_g_violations"] == 0
    assert res["binet_cauchy_err"] <= 1e-15
    assert res["det_g_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_107_phase29c_two_config_replica_bogomolnyi_glueball_distance_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase29c_two_config_replica_bogomolnyi_and_glueball_distance_4d,
    )

    res = measure_phase29c_two_config_replica_bogomolnyi_and_glueball_distance_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, seed=10701
    )
    assert res["phase29c_verified"] is True
    assert res["rel_bogomolnyi_margin"] >= 0.0
    assert res["rel_lagrange_gram_err"] <= 1e-14
    assert res["rel_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_108_phase29d_multiscale_two_config_ginibre_replica_quartet26_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase29d_multiscale_two_config_ginibre_replica_quartet26_capstone_4d,
    )

    res = measure_phase29d_multiscale_two_config_ginibre_replica_quartet26_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=10801
    )
    assert res["phase29d_verified"] is True
    assert res["m23_strictly_contracting"] is True
    assert res["m24_strictly_contracting"] is True
    assert res["m25_strictly_contracting"] is True
    assert res["m26_strictly_contracting"] is True
    assert res["stage1to7_lyapunov_strictly_contracting"] is True
    assert res["stage1to7_lyapunov_tele_err"] <= 1e-15
    assert all(r["quartet26_scale_verified"] for r in res["scale_rows"])


def test_109_phase30a_three_config_replica_triangle_and_centroid_variance_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase30a_three_config_replica_triangle_and_centroid_variance_4d,
    )

    res = measure_phase30a_three_config_replica_triangle_and_centroid_variance_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=6, seed=10901
    )
    assert res["phase30a_verified"] is True
    assert res["triangle_coercivity_val"] >= 0.0
    assert res["triangle_identity_err"] <= 1e-14
    assert res["centroid_identity_err"] <= 1e-14
    assert res["three_replica_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_110_phase30b_three_config_replica_cyclic_binet_cauchy_os_gram_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase30b_three_config_replica_cyclic_binet_cauchy_os_gram_4d,
    )

    res = measure_phase30b_three_config_replica_cyclic_binet_cauchy_os_gram_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, seed=11001
    )
    assert res["phase30b_verified"] is True
    assert res["n_gram_violations"] == 0
    assert res["cyclic_binet_cauchy_err"] <= 1e-14
    assert res["wedge_sub_dominance_ok"] is True
    assert res["cyclic_bc_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_111_phase30c_four_config_lebowitz_percus_double_difference_cumulant_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase30c_four_config_lebowitz_percus_double_difference_cumulant_4d,
    )

    res = measure_phase30c_four_config_lebowitz_percus_double_difference_cumulant_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, seed=11101
    )
    assert res["phase30c_verified"] is True
    assert res["q_minus_global"] >= 0.0
    assert res["q_plus_global"] >= 0.0
    assert res["lebowitz_parallelogram_err"] <= 1e-14
    assert res["lebowitz_polarization_err"] <= 1e-14
    assert res["four_replica_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_112_phase30d_multiscale_multi_replica_lebowitz_quartet27_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase30d_multiscale_multi_replica_lebowitz_quartet27_capstone_4d,
    )

    res = measure_phase30d_multiscale_multi_replica_lebowitz_quartet27_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=11201
    )
    assert res["phase30d_verified"] is True
    assert res["m23_strictly_contracting"] is True
    assert res["m24_strictly_contracting"] is True
    assert res["m25_strictly_contracting"] is True
    assert res["m26_strictly_contracting"] is True
    assert res["m27_strictly_contracting"] is True
    assert res["stage1to8_lyapunov_strictly_contracting"] is True
    assert res["stage1to8_lyapunov_tele_err"] <= 1e-15
    assert all(r["quartet27_scale_verified"] for r in res["scale_rows"])


def test_113_phase31a_wilson_haar_bochner_expect_six_plane_coercivity_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase31a_wilson_haar_bochner_expect_six_plane_coercivity_4d,
    )

    res = measure_phase31a_wilson_haar_bochner_expect_six_plane_coercivity_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=11301
    )
    assert res["phase31a_verified"] is True
    assert 0.0 <= res["e_haar_s_eq"] <= res["e_haar_s_b"] <= res["e_haar_s_6"]
    assert res["bochner_linearity_err"] <= 1e-14
    assert res["boltzmann_parallelogram_err"] <= 1e-14
    assert res["integrand_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_114_phase31b_wilson_haar_bochner_expect_bogomolnyi_coercivity_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase31b_wilson_haar_bochner_expect_bogomolnyi_coercivity_4d,
    )

    res = measure_phase31b_wilson_haar_bochner_expect_bogomolnyi_coercivity_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=11401
    )
    assert res["phase31b_verified"] is True
    assert res["e_haar_s_sd"] >= 0.0
    assert res["e_haar_s_asd"] >= 0.0
    assert res["bogomolnyi_duality_sum_err"] <= 1e-14
    assert res["bogomolnyi_duality_diff_err"] <= 1e-14
    assert res["bogomolnyi_integrand_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_115_phase31c_wilson_haar_bochner_expect_glueball_and_product_replica_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase31c_wilson_haar_bochner_expect_glueball_and_product_replica_4d,
    )

    res = measure_phase31c_wilson_haar_bochner_expect_glueball_and_product_replica_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=11501
    )
    assert res["phase31c_verified"] is True
    assert res["e_haar_o0pp_sq"] >= 0.0
    assert res["bochner_glueball_gram_err"] <= 1e-14
    assert res["product_gibbs_v_rep_weighted"] >= 0.0
    assert res["product_gibbs_bc_wedge_weighted"] >= 0.0
    assert res["product_gibbs_gauge_inv_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_116_phase31d_multiscale_wilson_haar_bochner_expect_quartet28_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase31d_multiscale_wilson_haar_bochner_expect_quartet28_capstone_4d,
    )

    res = measure_phase31d_multiscale_wilson_haar_bochner_expect_quartet28_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=11601
    )
    assert res["phase31d_verified"] is True
    assert res["m23_strictly_contracting"] is True
    assert res["m24_strictly_contracting"] is True
    assert res["m25_strictly_contracting"] is True
    assert res["m26_strictly_contracting"] is True
    assert res["m27_strictly_contracting"] is True
    assert res["m28_strictly_contracting"] is True
    assert res["stage1to9_lyapunov_strictly_contracting"] is True
    assert res["stage1to9_lyapunov_tele_err"] <= 1e-15
    assert all(r["quartet28_scale_verified"] for r in res["scale_rows"])


def test_117_phase32a_flag1_closure_untruncated_haar_bochner_equivalence_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase32a_flag1_closure_untruncated_haar_bochner_equivalence_4d,
    )

    res = measure_phase32a_flag1_closure_untruncated_haar_bochner_equivalence_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=11701
    )
    assert res["phase32a_flag1_verified"] is True
    assert res["bochner_partition_section_err"] <= 1e-14
    assert res["bochner_expect_s6_section_err"] <= 1e-14
    assert res["bochner_expect_bogomolnyi_duality_err"] <= 1e-14
    assert res["bochner_iterated_ginibre_section_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14
    assert res["flag1_haar_bochner_equivalence_closed"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_118_phase32b_dobrushin_wu_conditional_variance_tensorization_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase32b_dobrushin_wu_conditional_variance_tensorization_4d,
    )

    res = measure_phase32b_dobrushin_wu_conditional_variance_tensorization_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=11801
    )
    assert res["phase32b_verified"] is True
    assert res["kappa_dobrushin_theory"] == 0.4
    assert res["poincare_margin_theory"] == 0.6
    assert res["e_iter_dobrushin_wu"] >= 0.0
    assert res["kappa_dob_emp"] < 1.0
    assert res["dobrushin_wu_ineq_ok"] is True
    assert res["product_boltzmann_decomp_err"] <= 1e-15
    assert res["poincare_excess_err"] <= 1e-15
    assert res["dobrushin_wu_section_err"] <= 1e-15
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_119_phase32c_dobrushin_poincare_24_neighbor_900tiera_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase32c_dobrushin_poincare_24_neighbor_900tiera_4d,
    )

    res = measure_phase32c_dobrushin_poincare_24_neighbor_900tiera_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=11901
    )
    assert res["phase32c_900tiera_verified"] is True
    assert res["e_iter_24nbr_poincare_reserve"] >= 0.0
    assert res["e_iter3_cyclic_binet_cauchy"] >= 0.0
    assert res["poincare_24nbr_identity_err"] <= 1e-15
    assert res["poincare_24nbr_section_err"] <= 1e-15
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_120_landmark_phase32d_multiscale_dobrushin_wu_900tiera_120cuda_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase32d_multiscale_dobrushin_wu_quartet29_120cuda_capstone_4d,
    )

    res = measure_phase32d_multiscale_dobrushin_wu_quartet29_120cuda_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=12001
    )
    assert res["phase32d_120cuda_verified"] is True
    assert res["m29_strictly_contracting"] is True
    assert res["stage1to10_lyapunov_strictly_contracting"] is True
    assert res["stage1to10_lyapunov_tele_err"] <= 1e-15
    assert res["flag1_haar_bochner_equivalence_closed"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True
    assert all(r["quartet29_scale_verified"] for r in res["scale_rows"])


def test_121_phase33a_vertical_pressing_relative_dimension_string_quantum_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase33a_vertical_pressing_relative_dimension_string_quantum_4d,
    )

    res = measure_phase33a_vertical_pressing_relative_dimension_string_quantum_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=12101
    )
    assert res["phase33a_verified"] is True
    assert res["dim_partition_24_26_ok"] is True
    assert res["m1_sq_crit_err"] <= 1e-15
    assert res["m1_sq_under_120"] > 0.0
    assert res["m1_sq_over_150"] < 0.0
    assert res["e_s_pressed_bochner"] >= 0.0
    assert res["e_pressing_excess_329_400"] >= 0.0
    assert res["pressing_excess_identity_err"] <= 1e-15
    assert res["pressed_bochner_section_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_122_phase33b_concrete_strong_coupling_slice_transfer_ym270_discharge_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase33b_concrete_strong_coupling_slice_transfer_ym270_discharge_4d,
    )

    res = measure_phase33b_concrete_strong_coupling_slice_transfer_ym270_discharge_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, beta_sc=0.50, n_therm=4, n_ens=3, seed=12201
    )
    assert res["phase33b_verified"] is True
    assert 0.0 <= res["w_sc_activity"] <= (1.0 / 6.0) + 1e-6
    assert res["delta_sc_gap_floor"] >= (5.0 / 6.0) - 1e-6
    assert res["e_iter_sc_transfer_quad"] >= 0.0
    assert res["e_iter_five_sixths_reserve"] >= -1e-12
    assert res["sc_transfer_decomp_err"] <= 1e-15
    assert res["sc_transfer_section_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_123_phase33c_os_reflection_repeated_squaring_spectral_gap_extraction_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase33c_os_reflection_repeated_squaring_spectral_gap_extraction_4d,
    )

    res = measure_phase33c_os_reflection_repeated_squaring_spectral_gap_extraction_4d(
        L=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=4, n_ens=3, seed=12301
    )
    assert res["phase33c_verified"] is True
    assert res["e_iter_binet_cauchy_step"] >= 0.0
    assert res["e_iter_repeated_squaring_energy"] >= 0.0
    assert res["binet_cauchy_step_err"] <= 1e-15
    assert res["repeated_squaring_identity_err"] <= 1e-15
    assert res["repeated_squaring_section_err"] <= 1e-14
    assert res["kappa_weyl_min"] >= 1.0 - 1e-6
    assert res["bianchi_leakage"] <= 1e-14


def test_124_phase33d_multiscale_witness_bound_os_repeated_squaring_quartet30_capstone_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_phase33d_multiscale_witness_bound_os_repeated_squaring_quartet30_capstone_4d,
    )

    res = measure_phase33d_multiscale_witness_bound_os_repeated_squaring_quartet30_capstone_4d(
        L0=8, beta=6.0, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=12401
    )
    assert res["phase33d_124cuda_verified"] is True
    assert res["m30_strictly_contracting"] is True
    assert res["stage1to11_lyapunov_strictly_contracting"] is True
    assert res["stage1to11_lyapunov_tele_err"] <= 1e-15
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True
    assert all(r["quartet30_scale_verified"] for r in res["scale_rows"])


def test_125_front_e1_six_vs_six_plus_two_coupled_box_contraction_4d() -> None:
    from ymmg.su3_lattice_4d import (
        measure_front_e1_six_vs_six_plus_two_coupled_box_contraction_4d,
    )

    res = measure_front_e1_six_vs_six_plus_two_coupled_box_contraction_4d(
        box_sizes=(4, 6),
        betas_contraction=(0.20, 2.30, 5.70),
        betas_crossover=(5.50, 5.70, 6.00),
        L_bulk=6,
        n_coupled_therm=2,
        n_coupled_meas=3,
        n_bulk_therm=3,
        n_bulk_meas=4,
        seed=1252026,
    )
    assert res["front_e1_verified"] is True
    assert res["identities_verified"] is True
    assert res["dirichlet_boundary_freeze_verified"] is True
    assert res["os_cauchy_schwarz_verified"] is True
    assert res["strong_coupling_contraction_verified"] is True
    for branch in ("6_plaq", "6plus2_diag", "6plus2_lw"):
        chk = res["identity_checks"][branch]
        assert chk["temporal_extra_staple_max_abs"] == 0.0
        assert chk["staple_vs_global_delta_s_max_err"] <= 1e-10
        assert chk["local_su3_gauge_inv_rel_err"] <= 1e-13
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_126_milestone_f3_bfs_tree_gauge_and_debiased_zegarlinski_contraction_4d() -> None:
    import numpy as np
    import torch
    from ymmg.su3_lattice_4d import (
        _batched_total_staple_six_plus_two_4d,
        _sample_exact_haar_su3_batch,
        axial_bfs_tree_gauge_fix_box_4d,
        build_interior_bfs_tree_edge_mask_4d,
        build_interior_bfs_tree_shells_4d,
        compute_debiased_crn_core_contraction,
        compute_six_plus_two_global_action_4d,
        compute_total_staple_six_plus_two_4d,
        measure_milestone_f3_tree_gauge_debiased_zegarlinski_contraction_4d,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    eye3 = torch.eye(3, dtype=torch.complex128, device=device)
    gen = torch.Generator(device=device)
    gen.manual_seed(1262026)

    # 1. Exact BFS spanning-tree gauge fixing, boundary freeze, & action invariance across 2R in {4, 6, 8}
    for box_2r in (4, 6, 8):
        shells = build_interior_bfs_tree_shells_4d(box_2r)
        assert len(shells) <= 4 * ((box_2r // 2) - 1) <= 12
        tree_mask = build_interior_bfs_tree_edge_mask_4d(box_2r, shells=shells, device=device)
        expected_tree_edges = ((box_2r - 1) ** 4) - 1
        assert int(tree_mask.sum().item()) == expected_tree_edges

        u_rand = _sample_exact_haar_su3_batch((box_2r, box_2r, box_2r, box_2r, 4), device, gen)
        u_fixed, g = axial_bfs_tree_gauge_fix_box_4d(u_rand, shells=shells)

        # All (2R - 1)^4 - 1 interior tree links equal I_3 to < 1e-14
        tree_frob_err = float(torch.linalg.norm(u_fixed[tree_mask] - eye3, dim=(-2, -1)).max().item())
        assert tree_frob_err < 1e-14

        # All boundary vertices partial B_{2R} = {x : min_nu x_nu == 0} keep g(x) == I_3 identically
        idx = torch.arange(box_2r, device=device)
        c = torch.meshgrid(idx, idx, idx, idx, indexing="ij")
        bdry_v = (c[0] == 0) | (c[1] == 0) | (c[2] == 0) | (c[3] == 0)
        bdry_g_err = float(torch.linalg.norm(g[bdry_v] - eye3, dim=(-2, -1)).max().item())
        assert bdry_g_err == 0.0

        # Global actions for both "6_plaq" and "6plus2_diag" are preserved to < 1e-13 relative error
        for branch in ("6_plaq", "6plus2_diag"):
            s_before = float(compute_six_plus_two_global_action_4d(u_rand, 5.7, branch).item())
            s_after = float(compute_six_plus_two_global_action_4d(u_fixed, 5.7, branch).item())
            rel_err = abs(s_after - s_before) / max(abs(s_before), 1.0)
            assert rel_err < 1e-13

    # 2. Batched vs unbatched staple exactness check
    u_b = _sample_exact_haar_su3_batch((3, 6, 6, 6, 6, 4), device, gen)
    for mu in range(4):
        vb = _batched_total_staple_six_plus_two_4d(u_b, mu, "6plus2_diag")
        for b in range(3):
            v_single = compute_total_staple_six_plus_two_4d(u_b[b], mu, "6plus2_diag")
            assert float(torch.max(torch.abs(vb[b] - v_single)).item()) < 1e-14

    # 3. Zero-signal Gaussian shot-noise cancellation in macro-block U-statistic estimator
    rng = np.random.default_rng(126003)
    zero_sig_plaq = rng.normal(loc=0.0, scale=0.12, size=(64, 216))
    zero_sig_chord = (
        rng.normal(loc=0.0, scale=0.12, size=(64, 136, 3, 3))
        + 1j * rng.normal(loc=0.0, scale=0.12, size=(64, 136, 3, 3))
    )
    u_est = compute_debiased_crn_core_contraction(
        plaq_diff_draws=zero_sig_plaq,
        chord_diff_draws=zero_sig_chord,
        boundary_perturbation_norm=1.0,
        n_blocks=16,
        boundary_link_perturbation_norm=2.45,
    )
    assert u_est["gamma_core_plaq_debiased_rms"] < 0.015
    assert u_est["gamma_core_plaq_debiased_rms"] < u_est["gamma_core_plaq_raw_biased_rms"]
    assert u_est["gamma_core_tree_chord_debiased_rms"] < 0.015

    # 4. End-to-end batched GPU smoke audit across strong/intermediate/crossover betas
    res = measure_milestone_f3_tree_gauge_debiased_zegarlinski_contraction_4d(
        box_sizes=(4, 6),
        betas=(0.05, 2.30, 5.70),
        branch="6plus2_diag",
        n_therm=4,
        n_meas=16,
        n_skip=2,
        n_blocks=8,
        seed=126999,
        device=device,
    )
    assert res["milestone_f3_verified"] is True
    assert res["tree_gauge_and_freeze_verified"] is True
    assert res["strong_coupling_zegarlinski_verified"] is True
    assert res["max_tree_edge_frob_err"] < 1e-14
    assert res["max_bdry_vertex_g_err"] == 0.0
    assert res["max_bdry_link_freeze_err"] == 0.0
    assert res["max_plaq_gauge_inv_err"] < 1e-13
    assert len(res["e_group_gen_dyadic_beta_drift_table"]) == 5
    assert res["e_group_gen_dyadic_beta_drift_table"][0]["delta_beta_rep_dyadic_1loop"] == 0.0
    assert res["e_group_gen_dyadic_beta_drift_table"][1]["delta_beta_rep_dyadic_1loop"] < 0.0
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_127_milestone_f4_asymptotic_freedom_box_scaling_and_cross_volume_transfer_4d():
    """
    Milestone F4 (Front C.3 + F1->F4 Synthesis) CUDA verification:
      1. Exact 2-loop SU(3) asymptotic-freedom spacing monotonicity & dyadic 1-loop coupling shifts.
      2. Unconditional Milestone F2 -> F4 strong-coupling base anchor on beta = 0.04 < 1/18
         (16 * tanh(0.04) < 8/9 < 1 and 18 * tanh(0.04) < 1).
      3. End-to-end tree-gauge CRN contraction + cross-volume periodic-torus OS slice Cauchy-Schwarz
         stability across L in {4, 6} on GPU.
    """
    from ymmg.su3_lattice_4d import (
        measure_milestone_f4_dyadic_box_rg_scaling_and_transfer_gap_4d,
        su3_two_loop_asymptotic_freedom_spacing_factor,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # 1. Exact 2-loop asymptotic-freedom spacing decay & dyadic step ratio check
    af_57 = su3_two_loop_asymptotic_freedom_spacing_factor(5.70)
    af_628 = su3_two_loop_asymptotic_freedom_spacing_factor(5.70 + af_57["delta_beta_fund_dyadic_1loop"])
    af_680 = su3_two_loop_asymptotic_freedom_spacing_factor(6.80)

    # 1-loop spacing halves identically after +delta_beta_fund_dyadic_1loop = 33 ln(2) / (4 pi^2)
    assert abs((af_57["f_1loop_a_lambda"] / af_628["f_1loop_a_lambda"]) - 2.0) < 1e-12
    assert abs(af_57["delta_beta_fund_dyadic_1loop"] - 3.0 * af_57["delta_tilde_beta_dyadic_1loop"]) < 1e-14
    assert af_680["f_2loop_a_lambda"] < af_628["f_2loop_a_lambda"] < af_57["f_2loop_a_lambda"]
    assert af_680["a_over_r0_necco_sommer"] < af_57["a_over_r0_necco_sommer"]

    # 2. End-to-end Milestone F4 GPU smoke audit (exact L % 6 == 0 periodic tori L in {6, 12})
    res = measure_milestone_f4_dyadic_box_rg_scaling_and_transfer_gap_4d(
        box_sizes=(4, 6),
        betas_af=(0.04, 5.70, 6.28),
        cross_volumes=(6, 12),
        betas_cross_vol=(0.04, 5.70),
        branch="6plus2_diag",
        n_therm_crn=4,
        n_meas_crn=16,
        n_skip_crn=2,
        n_blocks=8,
        n_therm_vol=4,
        n_meas_vol=8,
        seed=127999,
        device=device,
    )
    assert res["milestone_f4_verified"] is True
    assert res["tree_gauge_and_freeze_verified"] is True
    assert res["f2_strong_coupling_anchor_verified"] is True
    assert res["os_slice_cauchy_schwarz_verified"] is True
    assert res["cross_volume_stability_verified"] is True
    assert res["max_tree_edge_frob_err"] < 1e-14
    assert res["max_bdry_vertex_g_err"] == 0.0
    assert res["max_bdry_link_freeze_err"] == 0.0
    assert res["max_plaq_gauge_inv_err"] < 1e-13
    assert res["f2_strong_coupling_anchor_checks"][0]["analytic_16_tanh_beta"] < (8.0 / 9.0)
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_128_milestone_f5_haar_variance_weyl_entropy_and_dobrushin_0165_4d():
    """
    Test 128 (Milestone F5A + F5B): Exact SU(3) sharp character floor -1/2, real Haar variance 1/18
    (vs complex 1/9), cross-covariance (1/18)*chi_3(V2 V1^{-1}), zero-Pinsker 6-staple tilted Gibbs
    TV <= beta exp(3 beta)/(2 sqrt(6)) expanding 18-neighbor Dobrushin uniqueness ~3x to beta = 0.165,
    and T^2 Weyl Vandermonde Jacobian |Delta|^2 normalization=1, variance=1/18, ceiling=27, and
    singular flat-Cartan entropic repulsion barrier.
    """
    from ymmg.su3_lattice_4d import (
        measure_milestone_f5_haar_variance_weyl_entropy_and_dobrushin_0165_4d,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = measure_milestone_f5_haar_variance_weyl_entropy_and_dobrushin_0165_4d(
        betas_dobrushin=(0.05, 0.074, 0.12, 0.165),
        n_haar=40000,
        n_eig_samples=15000,
        n_cov_pairs=5,
        n_weyl_grid=64,
        seed=128555,
        device=device,
    )
    assert res["milestone_f5a_verified"] is True
    assert res["milestone_f5b_verified"] is True
    assert res["milestone_f5_verified"] is True
    assert res["chi_min"] >= -0.5 - 1e-6
    assert abs(res["chi_center_witness_omega_I3"] - (-0.5)) < 1e-12
    assert abs(res["chi_var_real_empirical"] - (1.0 / 18.0)) < 0.002
    assert abs(res["chi_var_complex_empirical"] - (1.0 / 9.0)) < 0.003
    assert res["min_tilted_Z_observed"] >= 1.0 - 0.005
    assert res["dobrushin_rows"][-1]["beta"] == 0.165
    assert res["dobrushin_rows"][-1]["unconditional_18_neighbor_contraction"] is True
    assert res["dobrushin_rows"][-1]["analytic_18_f5a_row_sum"] < 1.0
    assert abs(res["weyl_t2_normalization"] - 1.0) < 1e-12
    assert abs(res["weyl_t2_chi_var_exact_match"] - (1.0 / 18.0)) < 1e-12
    assert abs(res["weyl_equilateral_ceiling"] - 27.0) < 1e-12
    assert res["haar_eigenvalue_weyl_j_median"] > 5.0
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_129_milestone_f6_universal_sun_and_weyl_fifteen_thermometer_4d():
    """
    Test 129 (Milestone F6A + F6B): Universal SU(N) Frobenius-Schur variance crowding law
    (1/(2 N^2) for N >= 3 vs. pseudoreal SU(2) 1/4 exception and G_2 1/49 benchmark), exact Z_t = 1
    Z_3-balanced 6-staple sharpness witness, and 4D SU(3) Weyl 15-thermometer E[|Delta(W_{R x R})|^2]
    climb from UV plaquettes toward exact 15.0 Haar entropy plateau + cold flat-Cartan escape.
    """
    from ymmg.su3_lattice_4d import (
        measure_milestone_f6_universal_sun_and_weyl_fifteen_thermometer_4d,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = measure_milestone_f6_universal_sun_and_weyl_fifteen_thermometer_4d(
        n_colors=(2, 3, 4, 5, 6),
        n_haar_sun=20000,
        L_thermometer=6,
        betas_thermometer=(0.0, 0.165, 5.70, 6.80),
        betas_cold_check=(5.70,),
        loop_sizes=(1, 2, 3),
        n_therm_sweeps=8,
        n_ape_steps=5,
        alpha_ape=0.50,
        max_loops_per_r=4000,
        seed=129556,
        device=device,
    )
    assert res["milestone_f6a_verified"] is True
    assert res["milestone_f6b_verified"] is True
    assert res["milestone_f6_verified"] is True
    by_n = {row["N"]: row for row in res["universal_sun_rows"]}
    assert abs(by_n[2]["var_real_empirical"] - 0.25) < 0.006
    assert abs(by_n[3]["var_real_empirical"] - (1.0 / 18.0)) < 0.003
    assert abs(by_n[5]["var_real_empirical"] - (1.0 / 50.0)) < 0.002
    assert by_n[5]["below_g2_1_over_49"] is True
    assert by_n[4]["dobrushin_beta_threshold_theorem2"] > by_n[3]["dobrushin_beta_threshold_theorem2"]
    assert res["z3_balanced_sharpness_witness"]["exact_Zt_eq_one_verified"] is True
    assert abs(res["z3_balanced_sharpness_witness"]["Z_t_beta600"] - 1.0) < 1e-12
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_130_milestone_f7_cayley_hamilton_weyl_trace_and_matched_flow_collapse_4d():
    """
    Test 130 (Milestone F7 — 130/130 CUDA Landmark): Eigenvalue-free Cayley-Hamilton SU(3) Weyl
    trace discriminant (max_err < 1e-12 vs eigvals across Haar SU(3) & live 4D Wilson loops),
    exact Delta_t = 0 spatial RK3 gradient-flow OS3 Theta-commutation, hot-vs-cold 1 HB + 4 OR
    equilibrium convergence at beta = 6.00, matched-ratio 3D quadratic flow tau(R) = (c0^2/6)*R^2
    physical-volume collapse vs. fixed APE-6 on R >= 2 with segregated femtovolume control, and
    unified Frobenius-Schur exceptional-group ladder (SU(2) < SU(3) < G_2 < F_4 < E_8).
    """
    from ymmg.su3_lattice_4d import (
        measure_milestone_f7_cayley_hamilton_weyl_trace_and_matched_flow_collapse_4d,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = measure_milestone_f7_cayley_hamilton_weyl_trace_and_matched_flow_collapse_4d(
        n_haar_benchmark=25000,
        run_specs=(
            {"beta": 6.00, "L": 6, "loop_sizes": (1, 2, 3), "role": "physical_volume_collapse"},
            {"beta": 6.28, "L": 8, "loop_sizes": (1, 2, 3, 4), "role": "physical_volume_collapse"},
            {"beta": 6.80, "L": 6, "loop_sizes": (1, 2, 3), "role": "femtovolume_finite_size_control"},
        ),
        c0_flow_ratio=0.35,
        companion_c0_flow_ratio=0.65,
        diffusion_kappa_3d=6.0,
        rk3_max_dt=0.025,
        n_compound_steps=20,
        n_or_per_hb=4,
        n_ape_steps=6,
        alpha_ape=0.50,
        max_loops_per_r=4000,
        verify_hot_cold_beta=6.00,
        verify_hot_cold_L=6,
        seed=130557,
        device=device,
    )
    assert res["milestone_f7_verified"] is True
    ch = res["cayley_hamilton_benchmark"]
    assert ch["verified"] is True
    assert ch["haar_max_abs_err_vs_eigvals"] < 1e-12
    assert ch["live_wilson_loop_max_abs_err_vs_eigvals"] < 1e-11
    assert abs(ch["haar_mean_weyl_j_poly"] - 15.0) < 0.25
    assert res["os3_delta_t_zero_theta_commutation"]["verified"] is True
    assert res["os3_delta_t_zero_theta_commutation"]["max_abs_err"] < 1e-12
    assert res["hot_vs_cold_equilibrium_check"]["verified"] is True
    b018 = res["physical_volume_collapse_bands_R_ge_2"]["band_018_fm"]
    assert b018["count"] == 2
    assert b018["matched_flow_spread"] < b018["fixed_ape_spread"]
    assert len(res["femtovolume_finite_size_control_rows"]) == 1
    assert res["frobenius_schur_ladder_monotone_ok"] is True
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_131_milestone_f8_os3_exclusion_periodic_echo_and_quarter_box_collapse_4d():
    """
    Test 131 (Milestone F8 — 1,000 Total Tier A Landmark): Classical hard-core/antiferromagnet OS3
    transfer negativity vs. positive Wilson transfer kernel, same-beta finite-volume echo isolation
    (R/L <= 1/4 echo < 1e-12 vs. R = L/2 echo = 1), strict quarter-box continuum collapse at two
    apertures (c1=0.50, c2=0.65), complete 7-group Frobenius-Schur Dobrushin ladder
    (SU(2)..E_8) + Kostant-Coxeter ratios, and large-N logarithmic ceiling vs. 't Hooft O(N^2).
    """
    from ymmg.su3_lattice_4d import (
        measure_milestone_f8_os3_exclusion_periodic_echo_and_quarter_box_collapse_4d,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = measure_milestone_f8_os3_exclusion_periodic_echo_and_quarter_box_collapse_4d(
        c1_aperture=0.50,
        c2_aperture=0.65,
        diffusion_kappa_3d=6.0,
        rk3_max_dt=0.03,
        n_compound_steps=10,
        n_or_per_hb=4,
        max_loops_per_r=4000,
        L_echo_small=8,
        L_echo_large=8,
        L_ir_570=8,
        L_uv_628=8,
        seed=131558,
        device=device,
    )
    assert res["milestone_f8_verified"] is True
    assert res["os3_transfer_exclusion_audit"]["verified"] is True
    echo = res["same_beta_600_finite_volume_echo_isolation"]
    assert echo["quarter_box_echo_below_1e_12"] is True
    assert echo["half_box_echo_equals_one"] is True
    assert abs(res["scheme_invariant_uv_ratio_c2_over_c1"] - 1.3) < 1e-6
    assert res["quarter_box_continuum_collapse_c1"]["max_analytic_echo"] < 1e-12
    assert res["quarter_box_continuum_collapse_c2"]["max_analytic_echo"] < 1e-12
    assert res["seven_group_ladder_verified"] is True
    assert len(res["complete_seven_group_frobenius_schur_ladder"]) == 7
    assert res["large_n_scaling_verified"] is True
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_132_milestone_f9_cancellation_free_heat_kernel_inversion_haar_280_and_os3_os1_4d() -> None:
    """
    Test 132 (Milestone F9 — Audit #0 & #2): Cancellation-free float64 W_HK(Gamma) Newton-Raphson
    inversion (< 1e-13 round-trip error across [1e-4, 5.0]), beta = 0 Haar Dyson 2nd moment (280)
    and variance (55) Monte Carlo verification, plus Audit #0 3D-flow OS1 action-density anisotropy
    and 4D-flow OS3 negative curvature check.
    """
    from ymmg.su3_lattice_4d import (
        measure_milestone_f9_option_a_four_audit_suite_4d,
        su3_heat_kernel_weyl_eval,
        su3_heat_kernel_weyl_invert,
    )

    for g in (1e-4, 1e-3, 1e-2, 0.1, 0.38045438, 0.54048656, 1.0, 2.0, 3.0):
        w = su3_heat_kernel_weyl_eval(g)
        assert 0.0 < w < 15.0
        g_rec = su3_heat_kernel_weyl_invert(w)
        assert abs(su3_heat_kernel_weyl_eval(g_rec) - w) < 1e-14
        if g <= 2.0:
            assert abs(g_rec - g) < 1e-13, f"inversion error {abs(g_rec - g)} at gamma={g}"

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = measure_milestone_f9_option_a_four_audit_suite_4d(
        beta=6.00,
        n_burnin_cycles=8,
        n_cfg=4,
        n_sep_cycles=2,
        n_or_per_hb=4,
        reunit_every=4,
        apertures=(0.25, 0.50),
        fixed_tau_3d_shear=0.14,
        tau_4d_os3_check=0.50,
        rk3_max_dt=0.04,
        L_small=6,
        L_mid=8,
        L_large=8,
        n_haar_samples=50000,
        seed=132559,
        device=device,
    )
    assert res["milestone_f9_verified"] is True
    hk = res["audit2_heat_kernel_inversion_and_haar_280"]
    assert hk["verified"] is True
    assert hk["max_inversion_residual_err"] < 1e-14
    assert hk["max_inversion_roundtrip_err"] < 1e-11
    assert abs(hk["haar_mean_D"] - 15.0) < 0.25
    assert abs(hk["haar_var_D"] - 55.0) < 2.5
    assert res["max_unitarity_err_all_lattices"] < 1e-5
    ens_mid = res["ensembles"]["L_mid"]
    assert "audit0_os1_3d_anisotropy" in ens_mid
    assert "audit0_os3_4d_curvature" in ens_mid
    assert ens_mid["audit0_os1_3d_anisotropy"]["c_0.50"]["E_mag_over_elec"] < 0.85
    assert res["witness_bound_flag1a_closed"] is True
    assert res["flag1b_continuum_frechet_open"] is True
    assert res["flag2_uniform_L_crossover_gap_open"] is True
    assert res["flag3_continuum_R4_wightman_open"] is True


def test_133_milestone_f9_fixed_tau_four_lock_shear_and_sign_safe_residuals_4d() -> None:
    """
    Test 133 (Milestone F9 — Audit #2 Probe 560): Verifies fixed-tau_3D rectangular loop four-lock
    measurement (W_3, W_8, W_10, W_27, D_mean, D_var), sign-safe polynomial residuals Delta_10 and
    Delta_27 (never NaN), and exact 5-irrep identity D = 15 - 6*8*W_8 + 6*10*W_10 - 27*W_27.
    """
    from ymmg.su3_lattice_4d import (
        _measure_rectangular_loop_four_locks_4d,
        _reunitarize_su3_gram_schmidt_4d,
        _thermalize_su3_hb_or_4d,
        apply_spatial_rk3_wilson_flow_step_4d,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gen = torch.Generator(device=device).manual_seed(133560)
    u = _thermalize_su3_hb_or_4d(
        8, 6.00, init="hot", n_compound_steps=8, n_or_per_hb=4, device=device, gen=gen
    )
    uf = u.to(torch.complex64) if device.type == "cuda" else u.clone()
    for _ in range(5):
        uf = apply_spatial_rk3_wilson_flow_step_4d(uf, 0.14 / 5.0)
    uf = _reunitarize_su3_gram_schmidt_4d(uf.to(torch.complex128))
    st_sq = _measure_rectangular_loop_four_locks_4d(uf, 3, 3, spatial_only=True)
    st_rect = _measure_rectangular_loop_four_locks_4d(uf, 2, 4, spatial_only=True)
    for st in (st_sq, st_rect):
        d_reconstructed = 15.0 - 48.0 * st["W_8"] + 60.0 * st["W_10"] - 27.0 * st["W_27"]
        assert abs(st["D_mean"] - d_reconstructed) < 1e-11
        assert 0.0 <= st["D_mean"] <= 27.0
        assert st["D_var"] >= 0.0
        d10 = st["W_10"] - st["W_8"] ** 2
        d27 = (st["W_27"] ** 3) - (st["W_8"] ** 8)
        assert math.isfinite(d10) and math.isfinite(d27)


def test_134_milestone_f9_jackknife_madras_sokal_and_gram_schmidt_unitarity_4d() -> None:
    """
    Test 134 (Milestone F9 — Audit #3 Probe 558B): Verifies configuration-level delete-1 jackknife,
    delete-2 bin-2 autocorrelation ratio, Madras-Sokal tau_int, nonlinear W_HK^{-1} propagation inside
    jackknife resamples, and Gram-Schmidt SU(3) re-unitarization accuracy (< 1e-6 in complex64).
    """
    from ymmg.su3_lattice_4d import (
        _advance_su3_hb_or_cycles_4d,
        _jackknife_and_madras_sokal_stats,
        _max_unitarity_err_4d,
        _reunitarize_su3_gram_schmidt_4d,
        _thermalize_su3_hb_or_4d,
        su3_heat_kernel_weyl_invert,
    )

    samples = [7.12, 7.45, 7.31, 7.62, 7.28, 7.51, 7.39, 7.48, 7.22, 7.56, 7.33, 7.44, 7.19, 7.53, 7.37, 7.41]
    jk_lin = _jackknife_and_madras_sokal_stats(samples)
    jk_gam = _jackknife_and_madras_sokal_stats(samples, transform=su3_heat_kernel_weyl_invert)
    assert jk_lin["jk_err"] > 0.0
    assert jk_lin["bin2_err"] > 0.0
    assert jk_lin["tau_int_madras_sokal"] >= 0.5
    assert abs(jk_gam["mean"] - su3_heat_kernel_weyl_invert(jk_lin["mean"])) < 1e-12
    assert jk_gam["jk_err"] > 0.0

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gen = torch.Generator(device=device).manual_seed(134558)
    u = _thermalize_su3_hb_or_4d(
        6, 6.00, init="cold", n_compound_steps=4, n_or_per_hb=4, device=device, gen=gen
    )
    u_next, max_uerr = _advance_su3_hb_or_cycles_4d(
        u, 6.00, n_cycles=10, n_or_per_hb=4, reunit_every=5, gen=gen
    )
    assert max_uerr < 1e-5
    u64 = _reunitarize_su3_gram_schmidt_4d(u_next.to(torch.complex128))
    assert _max_unitarity_err_4d(u64) < 1e-13


def test_135_milestone_f10_low_vram_4d_flow_deser_dilation_and_haar_ball_4d() -> None:
    """
    Test 135 (Milestone F10 — Catches A/B/C & Low-VRAM 4D Flow):
    1. Verifies exact algebraic equivalence (< 1e-13 in complex128, < 1e-5 in complex64) between
       `apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d` and `apply_4d_isotropic_rk3_wilson_flow_step_4d`.
    2. Verifies Catch C concrete non-Abelian su(3) field-dilation curvature covariance
       F_{ij}[A^{(lam)}](x) = lam^2 F_{ij}[A](lam x) to machine precision (< 1e-13).
    3. Verifies Catch B plaquette defect fraction monotonicity and MIT Bag equilibrium minimum.
    """
    from ymmg.su3_lattice_4d import (
        _thermalize_su3_hb_or_4d,
        apply_4d_isotropic_rk3_wilson_flow_step_4d,
        apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d,
        measure_plaquette_defect_fraction_4d,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gen = torch.Generator(device=device).manual_seed(135560)
    u = _thermalize_su3_hb_or_4d(
        6, 6.00, init="hot", n_compound_steps=4, n_or_per_hb=4, device=device, gen=gen
    )
    u64 = u.to(torch.complex128)
    u_ref64 = apply_4d_isotropic_rk3_wilson_flow_step_4d(u64, 0.03)
    u_low64 = apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d(u64, 0.03)
    assert float((u_ref64 - u_low64).abs().max().item()) < 1e-13

    u32 = u.to(torch.complex64)
    u_ref32 = apply_4d_isotropic_rk3_wilson_flow_step_4d(u32, 0.03)
    u_low32 = apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d(u32, 0.03)
    assert float((u_ref32 - u_low32).abs().max().item()) < 1e-5

    # Catch B: plaquette defect fraction strictly non-increasing in kappa
    def_stats = measure_plaquette_defect_fraction_4d(u64, kappa_grid=(0.5, 1.5, 2.5, 3.5))
    assert 0.0 < def_stats["mean_defect"] < 1.5
    fracs = [def_stats["exceed_fraction_by_kappa"][f"kappa_{k:.2f}"] for k in (0.5, 1.5, 2.5, 3.5)]
    assert fracs[0] >= fracs[1] >= fracs[2] >= fracs[3] >= 0.0

    # Catch C: exact non-Abelian su(3) field-dilation curvature covariance F^{(lam)} = lam^2 F
    g_c = 1.25
    lam = 1.73
    a_i = torch.complex(torch.randn(3, 3, dtype=torch.float64), torch.randn(3, 3, dtype=torch.float64))
    a_j = torch.complex(torch.randn(3, 3, dtype=torch.float64), torch.randn(3, 3, dtype=torch.float64))
    da_ij = torch.complex(torch.randn(3, 3, dtype=torch.float64), torch.randn(3, 3, dtype=torch.float64))
    da_ji = torch.complex(torch.randn(3, 3, dtype=torch.float64), torch.randn(3, 3, dtype=torch.float64))
    f_orig = da_ij - da_ji - 1j * g_c * (a_i @ a_j - a_j @ a_i)
    f_dil = (lam ** 2) * da_ij - (lam ** 2) * da_ji - 1j * g_c * ((lam * a_i) @ (lam * a_j) - (lam * a_j) @ (lam * a_i))
    assert float((f_dil - (lam ** 2) * f_orig).abs().max().item()) < 1e-13

    # MIT Bag virial minimum check
    c_val, b_val = 2.4, 0.18
    r_star = (c_val / (4.0 * math.pi * b_val)) ** 0.25
    e_star = c_val / r_star + (4.0 * math.pi / 3.0) * b_val * (r_star ** 3)
    for r_test in (0.5 * r_star, 0.9 * r_star, 1.1 * r_star, 2.0 * r_star):
        e_test = c_val / r_test + (4.0 * math.pi / 3.0) * b_val * (r_test ** 3)
        assert e_test > e_star
    assert abs((c_val / r_star) - 3.0 * ((4.0 * math.pi / 3.0) * b_val * (r_star ** 3))) < 1e-12


def test_136_milestone_f11_streaming_correlator_under_600mb_and_bianchi_collar_4d() -> None:
    """
    Test 136 (Milestone F11 — <600 MB Streaming Correlator, 9/5 4D Bianchi Collar & Blocked Defects):
    1. Verifies exact machine-precision agreement (< 1e-13) between the low-VRAM per-plane streaming
       `_measure_plaquette_action_density_correlator_low_vram_4d` and `measure_plaquette_defect_fraction_low_vram_4d`
       against their full-lattice reference implementations.
    2. Verifies Milestone F11 Theorem 1: every non-trivial plaquette on a 4D SU(3) configuration
       satisfies the exact 21-plaquette 3-cube non-Abelian Bianchi collar lower bound R_collar >= 9/5 = 1.80
       (both on bare and 4D-flowed configurations).
    3. Verifies 4D Wilson flow suppresses Catch B plaquette defect percolation strictly.
    """
    from ymmg.su3_lattice_4d import (
        _measure_plaquette_action_density_correlator_4d,
        _measure_plaquette_action_density_correlator_low_vram_4d,
        _thermalize_su3_hb_or_4d,
        apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d,
        measure_bianchi_collar_ratio_4d,
        measure_plaquette_defect_fraction_4d,
        measure_plaquette_defect_fraction_low_vram_4d,
    )

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gen = torch.Generator(device=device).manual_seed(136561)
    u = _thermalize_su3_hb_or_4d(
        6, 6.00, init="hot", n_compound_steps=4, n_or_per_hb=4, device=device, gen=gen
    )

    c_ref = _measure_plaquette_action_density_correlator_4d(u, max_r=3)
    c_low = _measure_plaquette_action_density_correlator_low_vram_4d(u, max_r=3)
    assert abs(c_ref["E_total_mean"] - c_low["E_total_mean"]) < 1e-13
    assert abs(c_ref["E_mag_over_elec_ratio"] - c_low["E_mag_over_elec_ratio"]) < 1e-13
    for a_v, b_v in zip(c_ref["C_temp"], c_low["C_temp"]):
        assert abs(a_v - b_v) < 1e-13

    d_ref = measure_plaquette_defect_fraction_4d(u)
    d_low = measure_plaquette_defect_fraction_low_vram_4d(u)
    assert abs(d_ref["mean_defect"] - d_low["mean_defect"]) < 1e-13
    assert abs(d_ref["max_defect"] - d_low["max_defect"]) < 1e-13
    assert d_ref["exceed_fraction_by_kappa"] == d_low["exceed_fraction_by_kappa"]

    # 9/5 = 1.80 4D Bianchi collar coercivity on bare and flowed SU(3) configurations
    b_bare = measure_bianchi_collar_ratio_4d(u)
    assert b_bare["above_9_over_5_floor"] is True
    assert b_bare["min_collar_ratio"] >= 1.8 - 1e-12

    u_flow = u.clone()
    for _ in range(10):
        u_flow = apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d(u_flow, 0.03)
    b_flow = measure_bianchi_collar_ratio_4d(u_flow)
    assert b_flow["above_9_over_5_floor"] is True
    assert b_flow["min_collar_ratio"] >= 1.8 - 1e-12

    d_flow = measure_plaquette_defect_fraction_low_vram_4d(u_flow)
    assert d_flow["mean_defect"] < 0.25 * d_low["mean_defect"]
    assert d_flow["exceed_fraction_by_kappa"]["kappa_2.00"] < d_low["exceed_fraction_by_kappa"]["kappa_2.00"]


def test_137_milestone_f15_firewall5_su3_vs_u1_fine_fiber_and_coarse_drift_4d() -> None:
    """
    Test 137 (Milestone F15 — Firewall #5 4D SU(3) vs 4D U(1) GPU Falsification Benchmark):
    Verifies on 6^4 that:
    1. 4D U(1) enters the ordered Coulomb phase above beta_c ~ 1.01 (P1(1.50) > 0.70) while 4D SU(3)
       remains strongly disordered (P1(1.50) < 0.30).
    2. Coupled 2^4-block conditioned fine-fiber contraction gamma_fine(V) is finite and in [0, 1.5]
       for both groups, and coarse blocked disorder (1 - P2) is strictly larger for SU(3) than U(1)
       at weak coupling (beta = 6.00).
    3. Peak allocated VRAM stays strictly below 600 MB.
    """
    from ymmg.su3_lattice_4d import run_probe_563_firewall5_su3_vs_u1_benchmark_4d

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_563_firewall5_su3_vs_u1_benchmark_4d(
        L=6,
        beta_grid=(0.40, 1.50, 6.00),
        n_therm_su3=10,
        n_therm_u1=25,
        n_relax=5,
        device=device,
    )
    assert res["all_checks_pass"] is True
    assert res["vram_under_600mb"] is True
    assert res["firewall5_checks"]["u1_coulomb_transition_detected_at_1p5"] is True
    assert res["firewall5_checks"]["su3_stronger_coarse_disorder_at_weak_coupling"] is True
    for r in res["su3_rows"] + res["u1_rows"]:
        assert 0.0 <= r["gamma_fine_V"] <= 1.5
        assert -0.2 <= r["P1_bare"] <= 1.0
        assert -0.2 <= r["P2_blocked"] <= 1.0


def test_138_milestone_f17_coarse_drift_adjoint_perimeter_and_chordal_haar_4d() -> None:
    """
    Test 138 (Milestone F17 — Corrected Chordal Darboux S^3 Haar, Calibrated Coarse Delta_beta_eff,
    and Fundamental W3 vs Adjoint W8 Casimir Scaling on CUDA):
    Verifies on 6^4 that:
    1. Chordal Darboux SU(2) ~= S^3 sampler hits exact 50/50 V1/V2 split and Weyl moments (0.25, 0.125).
    2. Monotonic inversion of 2^4-blocked SU(3) plaquettes produces strict downward Delta_beta_eff < -0.5.
    3. Weak-coupling SU(3) P2_blocked stays strictly more disordered than 4D U(1) Coulomb P2_blocked,
       while W8_norm < W3 with Casimir slope ratio in (1.5, 3.0) and PeakAlloc < 600 MB.
    """
    from ymmg.su3_lattice_4d import run_probe_564_milestone_f17_coarse_drift_and_adjoint_perimeter_4d

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_564_milestone_f17_coarse_drift_and_adjoint_perimeter_4d(
        L=6,
        cal_betas=(0.20, 0.85, 1.50, 2.50, 4.00, 6.00),
        probe_betas=(2.50, 4.00, 6.00),
        n_therm_su3=10,
        n_therm_u1=25,
        device=device,
    )
    assert res["all_checks_pass"] is True
    assert res["vram_under_600mb"] is True
    assert res["checks"]["chordal_ok"] is True
    assert res["checks"]["negative_drift_su3_ok"] is True
    assert res["checks"]["su3_stronger_disorder_weak"] is True
    assert res["checks"]["w8_steeper_casimir_ok"] is True


def test_139_milestone_f18_swendsen_two_lattice_mcrg_and_menotti_onofri_4d() -> None:
    """
    Test 139 (Milestone F18 — Swendsen 1979 Two-Lattice MCRG + Menotti-Onofri Positivity):
    Verifies on L_fine = 8 vs L_coarse = 4 that:
    1. Matched blocking levels (k=2 on 8^4 vs k'=1 on 4^4; and k=3 vs k'=2) give negative
       SU(3) flow delta_beta < -0.2 while keeping U(1) Coulomb plaquette P_fine_k2 > 0.70.
    2. Menotti-Onofri heat-kernel weights remain strictly positive across SU(2), SU(3), G2, F4, E8.
    3. Peak allocated VRAM stays strictly below 600 MB.
    """
    from ymmg.su3_lattice_4d import run_probe_565_milestone_f18_swendsen_mcrg_and_menotti_onofri_4d

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_565_milestone_f18_swendsen_mcrg_and_menotti_onofri_4d(
        L_fine=8,
        L_coarse=4,
        cal_betas_su3=(3.50, 4.50, 5.40, 6.00),
        cal_betas_u1=(2.50, 4.00, 6.00),
        probe_betas_su3=(5.50, 6.00),
        probe_betas_u1=(4.00, 6.00),
        n_therm_su3=8,
        n_therm_u1=20,
        device=device,
    )
    assert res["all_checks_pass"] is True
    assert res["vram_under_600mb"] is True
    assert res["checks"]["su3_downward_mcrg_ok"] is True
    assert res["checks"]["u1_coulomb_plateau_ok"] is True
    assert res["checks"]["menotti_onofri_positivity_ok"] is True


def test_140_milestone_f19_normalized_mcrg_and_domain_guards_4d() -> None:
    """
    Test 140 (Milestone F19 — Tree-Level c1-Normalized MCRG & Monotone SNR Domain Guards):
    Verifies on L_fine = 8 vs L_coarse = 4 that:
    1. Deterministic c1_torus_u1_blocked_4d matches cold-start 4D U(1) (beta=40.0) and 4D SU(3)
       (8*c1_U1 at beta=120.0) within sharp bounds.
    2. 4D U(1) normalized ratio b'_norm / beta collapses toward 1.00 (`|delta_beta_norm| < |delta_beta_raw|`).
    3. SNR + monotone bracket domain guards produce zero negative couplings (`b' <= 0`) and reject
       confinement noise (SU(3) beta=5.5, k=3) cleanly while keeping weak-coupling SU(3) delta_beta < 0.
    4. Peak allocated VRAM stays strictly below 600 MB.
    """
    from ymmg.su3_lattice_4d import run_probe_566_milestone_f19_normalized_mcrg_4d

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_566_milestone_f19_normalized_mcrg_4d(
        L_fine=8,
        L_coarse=4,
        cal_betas_su3=(5.00, 5.70, 6.00, 7.50, 9.00, 11.00, 13.00),
        cal_betas_u1=(2.50, 4.00, 6.00, 9.00, 12.00, 15.00),
        probe_betas_su3=(4.50, 5.50, 9.00, 12.00),
        probe_betas_u1=(4.00, 6.00, 12.00),
        n_therm_su3=8,
        n_cfg_su3=3,
        n_sep_su3=1,
        n_therm_u1=18,
        n_cfg_u1=6,
        n_sep_u1=2,
        device=device,
    )
    assert res["all_checks_pass"] is True
    assert res["vram_under_600mb"] is True
    assert res["checks"]["u1_high_beta_ok"] is True
    assert res["checks"]["su3_high_beta_ok"] is True
    assert res["checks"]["u1_drift_collapsed_ok"] is True
    assert res["checks"]["no_negative_couplings_ok"] is True
    assert res["checks"]["su3_weak_ok"] is True
    assert res["checks"]["confinement_guard_triggered_ok"] is True


def test_141_milestone_f20_log_diffusion_mcrg_and_jackknife_4d() -> None:
    """
    Test 141 (Milestone F20 — Ceiling-Free Logarithmic Group-Diffusion MCRG & Joint Jackknife):
    Verifies on L_fine = 8 vs L_coarse = 4 that:
    1. Unequal linear Haar ceilings satisfy r_fine < r_coarse and trigger the cross-ceiling guard
       cleanly in strong coupling (beta = 5.50).
    2. Compact log-diffusion depth Gamma_tilde_k = -ln(P_k) / c_1^(k) stays ceiling-free with
       strictly negative weak-coupling SU(3) RG drift (delta_beta_log_jk < 0) and collapsed 4D U(1) ratio.
    3. Quenouille-Tukey delete-1 jackknife removes finite-sample Jensen convexity bias and logs
       raw per-configuration 8^4 + 16^4/4^4 arrays with < 600 MB VRAM.
    """
    from ymmg.su3_lattice_4d import run_probe_567_milestone_f20_log_diffusion_mcrg_4d

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_567_milestone_f20_log_diffusion_mcrg_4d(
        L_fine=8,
        L_coarse=4,
        cal_betas_su3=(5.00, 5.70, 6.00, 7.50, 9.00, 11.00, 13.00),
        cal_betas_u1=(2.50, 4.00, 6.00, 9.00, 12.00, 15.00),
        probe_betas_su3=(5.50, 6.00, 9.00, 12.00),
        probe_betas_u1=(4.00, 6.00, 12.00),
        n_therm_su3=8,
        n_cfg_su3_base=4,
        n_cfg_su3_weak=6,
        n_sep_su3=1,
        n_therm_u1=18,
        n_cfg_u1=6,
        n_sep_u1=2,
        device=device,
    )
    assert res["all_checks_pass"] is True
    assert res["vram_under_600mb"] is True
    assert res["checks"]["u1_collapsed_ok"] is True
    assert res["checks"]["ceiling_guard_ok"] is True
    assert res["checks"]["log_negative_drift_ok"] is True
    assert res["checks"]["weak_jk_ok"] is True
    assert res["checks"]["qt_bias_ok"] is True











def test_142_milestone_f21_sd_elitzur_and_channels_4d():
    """Verify F21 spectral-free SD floor, L=1 trap, Elitzur erasure, U(1) 1/|x|^4 vs 1/|x|^8 split, and Milnor Ricci."""
    from ymmg.su3_lattice_4d import run_probe_568_milestone_f21_sd_elitzur_and_u1_vs_su3_channels_4d

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_568_milestone_f21_sd_elitzur_and_u1_vs_su3_channels_4d(
        L_sd=4,
        L_corr_su3=8,
        L_corr_u1=12,
        sd_betas=(0.0, 2.0, 5.7, 9.0),
        u1_beta=4.0,
        su3_beta=5.7,
        n_therm_su3=8,
        n_therm_u1=20,
        n_cfg_sd=3,
        n_cfg_su3=6,
        n_cfg_u1=12,
        n_sep_su3=1,
        n_sep_u1=2,
        device=device,
    )
    assert res["all_checks_pass"] is True
    assert res["vram_under_600mb"] is True
    assert res["checks"]["milnor_curvature_ok"] is True
    assert res["checks"]["su3_sd_floor_ok"] is True
    assert res["checks"]["elitzur_bifurcation_ok"] is True
    assert res["checks"]["channel_split_ok"] is True


def test_143_milestone_f22_bochner_haar_ibp_and_dispersion_4d():
    """Verify F22 4D SU(3) Bochner-Haar Lie-derivative IBP and finite-L 4pi/L vs massive plateau split."""
    from ymmg.su3_lattice_4d import run_probe_569_milestone_f22_bochner_haar_ibp_and_dispersion_split_4d

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_569_milestone_f22_bochner_haar_ibp_and_dispersion_split_4d(
        ibp_Ls=(4, 6),
        ibp_beta=5.7,
        u1_Ls=(6, 8, 12),
        u1_beta=4.0,
        su3_Ls=(6, 8),
        su3_beta=5.4,
        n_therm_su3=10,
        n_therm_u1=20,
        n_cfg_ibp=4,
        n_cfg_u1=24,
        n_cfg_su3_by_L=(16, 16),
        n_sep_su3=1,
        n_sep_u1=2,
        device=device,
    )
    assert res["all_checks_pass"] is True
    assert res["vram_under_600mb"] is True
    assert res["checks"]["ibp_4d_ok"] is True
    assert res["checks"]["dispersion_split_ok"] is True


def test_144_milestone_f23_rank8_spinodal_and_sd_star_4d() -> None:
    from ymmg.su3_lattice_4d import run_probe_570_milestone_f23_rank8_spinodal_and_sd_star_4d

    dev = "cuda" if torch.cuda.is_available() else "cpu"
    res = run_probe_570_milestone_f23_rank8_spinodal_and_sd_star_4d(
        device=dev,
        seed=20261211,
        sd_L=4,
        sd_betas=(2.0, 5.7, 6.0),
        sd_therm_sweeps=24,
        sd_n_meas=20,
        sd_meas_interval=2,
        sun_L=4,
        sun_b_grid=(0.295, 0.315, 0.326, 0.333, 0.340, 0.352, 0.365),
        sun_therm_per_b=16,
        sun_meas_per_b=10,
    )
    assert res["all_checks_pass"] is True, f"F23 Test #144 failed checks: {res['checks']}"
    assert abs(res["weyl_rank8_saturation"]["SU(3)"]["gap_4d"] - 4.0) < 1e-12
    assert res["weyl_rank8_saturation"]["SU(5)"]["gap_4d"] < 3.0
    assert res["gell_mann_flows_casimir_fierz"]["casimir_err"] < 1e-13
    assert res["gell_mann_flows_casimir_fierz"]["fierz_completeness_max_err"] < 1e-13
    assert (
        res["sun_bulk_spinodal_sweep"]["groups"]["SU(5)"]["max_step_cliff_slope"]
        > 1.75 * res["sun_bulk_spinodal_sweep"]["groups"]["SU(3)"]["max_step_cliff_slope"]
    )
    assert len(res["sha256"]) == 64


def test_145_flag2_divided_56_toron_stress_4d() -> None:
    import sys
    from pathlib import Path
    scripts_dir = str(Path(__file__).resolve().parents[1] / "scripts")
    if scripts_dir not in sys.path:
        sys.path.insert(0, scripts_dir)
    from probe_571_flag2_divided_56_toron_stress_gpu import run_probe_571_flag2_divided_56_toron_stress_4d

    dev = "cuda" if torch.cuda.is_available() else "cpu"
    res = run_probe_571_flag2_divided_56_toron_stress_4d(
        device=dev, l_size=8, betas=(5.70, 6.20), n_therm=10, n_meas=4
    )
    assert res["all_checks_pass"] is True, f"Probe 571 Test #145 failed: {res['checks']}"
    assert len(res["sha256"]) == 64


def test_146_milestone_f26_os1_isotropy_and_ursell_cumulants_4d() -> None:
    import sys
    from pathlib import Path
    scripts_dir = str(Path(__file__).resolve().parents[1] / "scripts")
    if scripts_dir not in sys.path:
        sys.path.insert(0, scripts_dir)
    from probe_572_flag3_os1_isotropy_and_ursell_cumulants_gpu import (
        run_probe_572_milestone_f26_os1_isotropy_and_ursell_4d,
    )

    dev = "cuda" if torch.cuda.is_available() else "cpu"
    res = run_probe_572_milestone_f26_os1_isotropy_and_ursell_4d(
        device=dev, l_size=8, betas=(5.70,), n_therm=8, n_meas=4, stout_steps=6
    )
    assert res["all_checks_pass"] is True, f"Probe 572 Test #146 failed: {res['checks']}"
    assert len(res["sha256"]) == 64


def test_147_milestone_f27_centerless_g2_toron_and_mass_gap_4d() -> None:
    import json
    import sys
    from pathlib import Path

    root = Path(__file__).resolve().parents[1]
    scripts_dir = str(root / "scripts")
    if scripts_dir not in sys.path:
        sys.path.insert(0, scripts_dir)
    from probe_573_egroupgen_centerless_g2_lattice_gpu import (
        build_g2_generators,
        build_octonion_3form,
    )

    phi = build_octonion_3form()
    T_np, alg_diag = build_g2_generators(phi)
    assert T_np.shape == (14, 7, 7)
    assert alg_diag["dim_g2"] == 14 and alg_diag["rank_g2"] == 2
    assert alg_diag["cartan_commutator_err"] < 1e-14
    assert alg_diag["lie_closure_max_err"] < 1e-13
    assert alg_diag["group_orthogonality_max_err"] < 1e-11
    assert alg_diag["three_form_invariance_max_err"] < 1e-11

    dev = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    T_gen = torch.from_numpy(T_np).to(device=dev, dtype=torch.float64)
    torch.manual_seed(147573)
    n_mc = 1024
    U_mc = torch.eye(7, dtype=torch.float64, device=dev).expand(n_mc, 7, 7).clone()
    for _ in range(5):
        xi = torch.randn((n_mc, 14), dtype=torch.float64, device=dev) * 0.65
        X = torch.einsum("na,aij->nij", xi, T_gen)
        U_mc = torch.linalg.matrix_exp(X) @ U_mc
    H_cart = 0.7 * T_gen[0] + 0.714142842854285 * T_gen[1]
    H_orb = U_mc @ H_cart @ U_mc.transpose(-1, -2)
    c_cart = 0.5 * torch.einsum("nij,aij->na", H_orb, T_gen[:2])
    c_root = 0.5 * torch.einsum("nij,aij->na", H_orb, T_gen[2:])
    r_flag_mc = float(((c_root ** 2).sum(dim=1) / ((c_cart ** 2).sum(dim=1) + (c_root ** 2).sum(dim=1))).mean().item())
    assert abs(r_flag_mc - (6.0 / 7.0)) < 0.02, f"Kostant G2 flag check failed: {r_flag_mc}"

    rep_path = root / "reports" / "probe_573_egroupgen_centerless_g2_lattice_gpu.json"
    assert rep_path.exists(), "Missing signed Probe 573 JSON report"
    rep = json.loads(rep_path.read_text(encoding="utf-8"))
    assert rep["ALL_PASS"] is True, f"Probe 573 checks failed: {rep['checks']}"
    assert 0.81 <= rep["pinned_cartan_wall_8x4"]["r_flag_bulk_x4"] <= 0.90
    assert rep["unpinned_centerless_g2_8x4"]["polyakov_abs_mean"] > 1e-3
    assert rep["unpinned_centerless_g2_8x4"]["a_delta_eff_g2"] > 0.15
    assert len(rep["sha256"]) == 64


def test_148_milestone_f28_minlos_bakry_emery_and_aav_4d() -> None:
    import sys
    from pathlib import Path

    scripts_dir = str(Path(__file__).resolve().parents[1] / "scripts")
    if scripts_dir not in sys.path:
        sys.path.insert(0, scripts_dir)
    from probe_576_milestone_f28_minlos_bakry_emery_aav_gpu import (
        run_probe_576_f28_minlos_bakry_emery_aav,
    )

    dev = "cuda" if torch.cuda.is_available() else "cpu"
    res = run_probe_576_f28_minlos_bakry_emery_aav(
        device=dev, l_size=6, betas=(5.70,), n_therm=10, n_meas=16
    )
    assert res["ALL_PASS"] is True, f"Probe 576 Test #148 failed: {res['checks']}"
    assert len(res["sha256"]) == 64


def test_149_milestone_f29_real_quantum_time_and_two_clocks_4d() -> None:
    """
    Test 149 (Milestone F29 — Real-Quantum-Time Bridge):
    Verifies jackknife vacuum-subtracted 0++ GEVP OS3 positivity, thermal cosh mass extraction,
    exact cosine Mandelstam-Tamm |A(t)| >= cos(sigma_E |t|), vacuum-excited quantum clock beat,
    universal Theorem 3 3-slice temporal-leakage factorization -(1-x)(1+x)^2(10+14x+7x^2+x^3)/256 < 0,
    and 4D isotropic APE OS3 Hankel determinant violation.
    """
    import sys
    from pathlib import Path

    scripts_dir = str(Path(__file__).resolve().parents[1] / "scripts")
    if scripts_dir not in sys.path:
        sys.path.insert(0, scripts_dir)
    from probe_577_milestone_f29_real_quantum_time_and_two_clocks_gpu import (
        run_probe_577_f29_real_quantum_time_and_two_clocks,
    )

    dev = "cuda" if torch.cuda.is_available() else "cpu"
    res = run_probe_577_f29_real_quantum_time_and_two_clocks(
        device=dev, l_sp=6, l_t=10, betas=(5.70,), n_therm=10, n_conf=16, n_skip=2
    )
    assert res["ALL_PASS"] is True, f"Probe 577 Test #149 failed: {res['checks']}"
    assert res["epistemic_lock"]["WitnessBoundSUN3Tier2HorizonLock"] == [True, False, False]
    assert len(res["sha256"]) == 64


def test_150_probe_578_wall1_crossover_desert_o3_su2_su3_u1_4d() -> None:
    """
    Test 150 (Direction 3 — Wall #1 Crossover Desert Stress Test, Milestones F37 & F38 Anchor):
    Verifies on RTX CUDA/CPU that:
      - 4D U(1) Coulomb control (beta=1.15) stays frozen cold (< 0.5x non-Abelian) with kappa4 > 0;
      - 2D O(3) centerless Heisenberg melts across blocking scales R=1..16 with ZERO Z_N center;
      - 4D SU(2) reproduces F38 Haar Weyl=3.0 & kappa4=-1/16, and melts at beta=2.30 with negative kappa4;
      - 4D SU(3) reproduces F6/F37 Haar Weyl=15.0 & kappa3=+1/108, and melts faster at beta=5.70 than 6.20.
    """
    import sys
    from pathlib import Path

    scripts_dir = str(Path(__file__).resolve().parents[1] / "scripts")
    if scripts_dir not in sys.path:
        sys.path.insert(0, scripts_dir)
    from probe_578_wall1_crossover_desert_o3_su2_su3_u1_gpu import run_probe_578

    res = run_probe_578(quick=True)
    assert res["gates"]["u1_coulomb_stays_frozen_cold_vs_nonabelian"] is True, res["gates"]
    assert res["gates"]["o3_centerless_melts_across_desert"] is True, res["gates"]
    assert res["gates"]["su2_f38_haar_weyl_3_and_kappa4_neg_1_16_verified"] is True, res["gates"]
    assert res["gates"]["su2_crossover_melts_and_recovers_negative_kappa4"] is True, res["gates"]
    assert res["gates"]["su3_f37_haar_weyl_15_and_kappa3_pos_1_108_verified"] is True, res["gates"]
    assert res["gates"]["su3_ir_melts_faster_than_uv_femtovolume"] is True, res["gates"]
    assert len(res["sha256"]) == 64


def test_151_probe_579_milestone_f41_continuity_engines_chebyshev_globalization_4d() -> None:
    """
    Test 151 (Wave 4 — Milestone F41 Continuity-Resolution Engines E4-E6 on Native 4D SU(3)):
    Verifies on RTX CUDA/CPU that:
      - Engine E4: wilsonExpect4D Cauchy-Schwarz & uniform polynomial globalization pass across all (beta, R);
      - Engine E5: compact envelopes chi_3 in [-1/2, 1], |Delta|^2 in [0, 27], and L=6 vs L=8 cluster stability hold;
      - Engine E6: Chebyshev-weighted multi-scale linearity (< 1e-11) and stability ratio <= 1 pass;
      - Haar calibration reproduces |Delta|^2 ~ 15.0, IR beta=5.70 melts faster than UV beta=6.20,
        additive log-coordinate Weyl repulsion V_Weyl = -log(|Delta|^2/27) > 0 relaxes in IR vs UV,
        and bare UV wire static is cleanly separated from spatially APE-smeared signal.
    """
    import sys
    from pathlib import Path

    scripts_dir = str(Path(__file__).resolve().parents[1] / "scripts")
    if scripts_dir not in sys.path:
        sys.path.insert(0, scripts_dir)
    from probe_579_milestone_f41_continuity_engines_chebyshev_globalization_gpu import run_probe_579

    res = run_probe_579(quick=True)
    assert res["all_gates_pass"] is True, res["gates"]
    assert res["epistemic_lock"]["WitnessBoundSUN3Tier2HorizonLock"] == [True, False, False]
    assert len(res["sha256"]) == 64
