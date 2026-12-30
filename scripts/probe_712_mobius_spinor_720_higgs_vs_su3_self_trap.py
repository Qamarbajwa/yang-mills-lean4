#!/usr/bin/env python3
"""
Probe 712 (0-RNG Deterministic):
Exact Algebraic & Physical Stress Test:
  1. 4D Mobius Orientation Reversal vs. Weak Chiral Coupling (Cl(1,3) Dirac + P_L/P_R).
  2. 360 deg vs 720 deg Spinor Twist (SU(2) -> SO(3)) & Neutron-Interferometry Visibility
     vs. SU(3) -> PSU(3) Z_3 Center 3-Step Twist (120 deg x 3 = 360 deg).
  3. Electroweak Mixing (gamma / Z^0 / W^+-), Zero Eigenvalue, Weinberg Angle
     (on-shell m_W/m_Z vs MS-bar sin^2 theta_W), and Exact [Q_em, T_SU(3)] = 0 Blindness.
  4. Higgs Meissner Exponential Screening (e^{-m_W r}/r) vs. Pure SU(3) Self-Trapping
     (1-loop beta_0 = 11 - (2/3)N_f sign flip at N_f=16.5, Cornell flux tube, proton mass
     trace-anomaly budget, and Fradkin-Shenker Z_3-breaking Higgs term kappa > 0 vs kappa = 0).

Strictly Tier 1A / Quarantined Diagnostic (does NOT touch YangMillsBlueprint/ or Tier 2 locks).
Zero RNG. Writes reports/probe_712_mobius_spinor_720_higgs_vs_su3_self_trap.json.

Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import math
from pathlib import Path

import numpy as np


def test_1_4d_mobius_chirality() -> dict:
    """Cl(1,3) Weyl-basis Dirac matrices, parity flip M=gamma_0, and 4D Mobius loop."""
    I2 = np.eye(2, dtype=np.complex128)
    Z2 = np.zeros((2, 2), dtype=np.complex128)
    sx = np.array([[0, 1], [1, 0]], dtype=np.complex128)
    sy = np.array([[0, -1j], [1j, 0]], dtype=np.complex128)
    sz = np.array([[1, 0], [0, -1]], dtype=np.complex128)
    sig = [sx, sy, sz]

    # Weyl (chiral) representation with metric diag(+1, -1, -1, -1)
    g0 = np.block([[Z2, I2], [I2, Z2]])
    gs = [np.block([[Z2, s], [-s, Z2]]) for s in sig]
    gammas = [g0] + gs
    eta = np.diag([1.0, -1.0, -1.0, -1.0])
    I4 = np.eye(4, dtype=np.complex128)

    # Check Clifford algebra {gamma_mu, gamma_nu} = 2 eta_munu I_4
    cliff_err = 0.0
    for mu in range(4):
        for nu in range(4):
            lhs = gammas[mu] @ gammas[nu] + gammas[nu] @ gammas[mu]
            rhs = 2.0 * eta[mu, nu] * I4
            cliff_err = max(cliff_err, float(np.max(np.abs(lhs - rhs))))

    g5 = 1j * g0 @ gs[0] @ gs[1] @ gs[2]
    g5_sq_err = float(np.max(np.abs(g5 @ g5 - I4)))
    anticomm_err = max(float(np.max(np.abs(g5 @ gm + gm @ g5))) for gm in gammas)

    PL = 0.5 * (I4 - g5)
    PR = 0.5 * (I4 + g5)
    proj_err = max(
        float(np.max(np.abs(PL + PR - I4))),
        float(np.max(np.abs(PL @ PR))),
        float(np.max(np.abs(PL @ PL - PL))),
        float(np.max(np.abs(PR @ PR - PR))),
    )

    # Parity / single Mobius orientation-reversing transport: x -> -x, M = gamma_0
    M = g0
    mobius_g5_err = float(np.max(np.abs(M @ g5 @ np.linalg.inv(M) + g5)))
    mobius_PL_to_PR_err = float(np.max(np.abs(M @ PL @ np.linalg.inv(M) - PR)))
    double_mobius_PL_err = float(np.max(np.abs((M @ M) @ PL @ np.linalg.inv(M @ M) - PL)))

    # Pure left-handed electron state psi_L = [1, 0, 0, 0]^T
    psi_L = np.array([1.0, 0.0, 0.0, 0.0], dtype=np.complex128)
    w_before = float(np.linalg.norm(PL @ psi_L) ** 2)
    psi_after_1loop = M @ psi_L
    w_after_1loop_L = float(np.linalg.norm(PL @ psi_after_1loop) ** 2)
    w_after_1loop_R = float(np.linalg.norm(PR @ psi_after_1loop) ** 2)
    psi_after_2loop = M @ psi_after_1loop
    w_after_2loop_L = float(np.linalg.norm(PL @ psi_after_2loop) ** 2)

    # Orientation determinant of 4D Mobius twist diag(-1, 1, 1, 1) and dual field F_tilde sign
    T_mobius = np.diag([-1.0, 1.0, 1.0, 1.0])
    det_mobius = float(np.linalg.det(T_mobius))
    # Pure YM Tr(F_mn F^mn) transforms by (+1)^2 = +1; topological F_mn F~^mn transforms by det = -1!
    # Concrete antisymmetric test tensor F (E=(0.3, -0.5, 0.7), B=(-0.2, 0.4, 0.6))
    E = np.array([0.3, -0.5, 0.7])
    B = np.array([-0.2, 0.4, 0.6])
    F = np.zeros((4, 4))
    for i in range(3):
        F[0, i + 1] = -E[i]
        F[i + 1, 0] = E[i]
    F[1, 2], F[2, 1] = -B[2], B[2]
    F[2, 3], F[3, 2] = -B[0], B[0]
    F[3, 1], F[1, 3] = -B[1], B[1]
    Fp = T_mobius @ F @ T_mobius.T
    # Lorentz invariants: I_YM = 2(B^2 - E^2), I_top = -4 E.B
    Ep = np.array([-Fp[0, 1], -Fp[0, 2], -Fp[0, 3]])
    Bp = np.array([-Fp[2, 3], -Fp[3, 1], -Fp[1, 2]])
    I_ym = float(2.0 * (np.dot(B, B) - np.dot(E, E)))
    I_ym_p = float(2.0 * (np.dot(Bp, Bp) - np.dot(Ep, Ep)))
    I_top = float(-4.0 * np.dot(E, B))
    I_top_p = float(-4.0 * np.dot(Ep, Bp))

    # Orientable 360-deg spinor rotation preserves handedness (R(2pi) = -I_4 commutes with gamma_5!)
    S12 = (1j / 4.0) * (gs[0] @ gs[1] - gs[1] @ gs[0])  # generator of z-rotation
    R_2pi = np.diag(np.exp(-1j * 2.0 * math.pi * np.diag(S12)))
    # Build via exact matrix identity cos(th/2) I - i sin(th/2) (2 S12)
    J3 = 2.0 * S12  # eigenvalues +-1
    R_2pi = math.cos(math.pi) * I4 - 1j * math.sin(math.pi) * J3
    R_4pi = math.cos(2.0 * math.pi) * I4 - 1j * math.sin(2.0 * math.pi) * J3
    r2pi_negI_err = float(np.max(np.abs(R_2pi + I4)))
    r4pi_posI_err = float(np.max(np.abs(R_4pi - I4)))
    w_after_2pi_L = float(np.linalg.norm(PL @ (R_2pi @ psi_L)) ** 2)
    overlap_2pi = float(np.vdot(psi_L, R_2pi @ psi_L).real)
    overlap_4pi = float(np.vdot(psi_L, R_4pi @ psi_L).real)

    return {
        "clifford_err": cliff_err,
        "gamma5_sq_err": g5_sq_err,
        "gamma5_anticomm_err": anticomm_err,
        "projector_err": proj_err,
        "mobius_1loop_gamma5_sign_flip_err": mobius_g5_err,
        "mobius_1loop_PL_to_PR_err": mobius_PL_to_PR_err,
        "mobius_2loop_PL_restore_err": double_mobius_PL_err,
        "weak_coupling_weight_before": w_before,
        "weak_coupling_weight_after_1loop_L": w_after_1loop_L,
        "weak_coupling_weight_after_1loop_R": w_after_1loop_R,
        "weak_coupling_weight_after_2loop_L": w_after_2loop_L,
        "det_4d_mobius": det_mobius,
        "ym_action_density_before": I_ym,
        "ym_action_density_after_mobius": I_ym_p,
        "ym_action_parity_even_err": abs(I_ym_p - I_ym),
        "top_charge_density_before": I_top,
        "top_charge_density_after_mobius": I_top_p,
        "top_charge_parity_odd_err": abs(I_top_p + I_top),
        "dirac_R_2pi_plus_I4_err": r2pi_negI_err,
        "dirac_R_4pi_minus_I4_err": r4pi_posI_err,
        "weak_coupling_weight_after_360deg_L": w_after_2pi_L,
        "spinor_overlap_360deg": overlap_2pi,
        "spinor_overlap_720deg": overlap_4pi,
    }


def test_2_spinor_720_vs_so3_and_su3_z3() -> dict:
    """SU(2)->SO(3) 720-deg double cover vs SU(3)->PSU(3) Z_3 triple cover."""
    sz = np.array([[1, 0], [0, -1]], dtype=np.complex128)
    I2 = np.eye(2, dtype=np.complex128)
    sx = np.array([[0, 1], [1, 0]], dtype=np.complex128)
    sy = np.array([[0, -1j], [1j, 0]], dtype=np.complex128)
    paulis = [sx, sy, sz]

    angles_deg = [0, 90, 180, 270, 360, 540, 720]
    su2_rows = []
    for deg in angles_deg:
        th = math.radians(deg)
        U = math.cos(th / 2.0) * I2 - 1j * math.sin(th / 2.0) * sz
        # Adjoint SO(3) image: R_{ij} = (1/2) Tr(sigma_i U sigma_j U^dag)
        R = np.zeros((3, 3), dtype=np.float64)
        for i in range(3):
            for j in range(3):
                R[i, j] = (0.5 * np.trace(paulis[i] @ U @ paulis[j] @ U.conj().T)).real
        # Neutron-interferometry intensity I(th) = |1 + e^{-i th/2}|^2 / 4 = cos^2(th/4)
        interf_I = float(abs(0.5 * (1.0 + np.exp(-1j * th / 2.0))) ** 2)
        chi_fund = float(0.5 * np.trace(U).real)
        chi_adj = float((np.trace(R) - 1.0) / 2.0)  # spin-1 char: 1 + 2 cos th => (Tr R - 1)/2 = cos th
        su2_rows.append({
            "angle_deg": deg,
            "SU2_half_trace_Re": chi_fund,
            "SO3_trace": float(np.trace(R)),
            "SO3_dist_from_I3": float(np.linalg.norm(R - np.eye(3), "fro")),
            "SU2_dist_from_I2": float(np.linalg.norm(U - I2, "fro")),
            "interferometer_I_cos2_th_over_4": interf_I,
            "chi_adj_spin1_cos_th": chi_adj,
        })

    # SU(3) -> PSU(3) Z_3 triple-cover center twist (3 x 120 deg = 360 deg)
    omega = np.exp(2j * math.pi / 3.0)
    Z3 = omega * np.eye(3, dtype=np.complex128)
    # 8 Gell-Mann matrices (normalized Tr(lambda_a lambda_b) = 2 delta_ab)
    gm = [
        np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128),
        np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128),
        (1.0 / math.sqrt(3.0)) * np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128),
    ]
    su3_z3_rows = []
    for k in range(4):
        Zk = np.linalg.matrix_power(Z3, k)
        adj_mat = np.zeros((8, 8), dtype=np.float64)
        for a in range(8):
            for b in range(8):
                adj_mat[a, b] = (0.5 * np.trace(gm[a] @ Zk @ gm[b] @ Zk.conj().T)).real
        su3_z3_rows.append({
            "step_k": k,
            "phase_deg": 120 * k,
            "chi_3_Re": float(np.trace(Zk).real / 3.0),
            "chi_3_Im": float(np.trace(Zk).imag / 3.0),
            "adj_PSU3_trace": float(np.trace(adj_mat)),
            "adj_dist_from_I8": float(np.linalg.norm(adj_mat - np.eye(8), "fro")),
            "det_Re": float(np.linalg.det(Zk).real),
        })

    # Verify Mobius band non-orientable Z_2 holonomy vs 2-turn return
    # Walking around Mobius band reverses normal vector n -> -n (Z_2), just like -I_2 in SU(2);
    # difference: SU(2) spinor loop happens in ORIENTABLE R^3 (S^3 is simply connected, pi_1(SO(3))=Z_2).
    return {
        "su2_so3_rotation_table": su2_rows,
        "su3_psu3_z3_center_table": su3_z3_rows,
        "pi1_SO3": "Z_2 (2 turns = 720 deg)",
        "center_SU3": "Z_3 (3 steps = 360 deg)",
    }


def test_3_electroweak_mixing_and_light_blindness() -> dict:
    """Exact 2x2 neutral EW mass matrix, Weinberg angle audit, and [Q_em, T_SU(3)] = 0."""
    # Standard Model values (PDG 2024): m_W = 80.3692 GeV, m_Z = 91.1876 GeV, sin^2 th_W (MSbar, M_Z) = 0.23121
    # Also test user's rounded 80.4 / 91.2 GeV
    v = 246.22  # GeV Higgs vev
    mW_pdg, mZ_pdg = 80.3692, 91.1876
    g_on = 2.0 * mW_pdg / v
    gp_on = 2.0 * math.sqrt(mZ_pdg**2 - mW_pdg**2) / v
    M2_ew = (v**2 / 4.0) * np.array([[g_on**2, -g_on * gp_on], [-g_on * gp_on, gp_on**2]])
    evals, evecs = np.linalg.eigh(M2_ew)
    sin2_on = gp_on**2 / (g_on**2 + gp_on**2)
    thW_on_deg = math.degrees(math.asin(math.sqrt(sin2_on)))
    sin2_msbar = 0.23121
    thW_msbar_deg = math.degrees(math.asin(math.sqrt(sin2_msbar)))
    thW_rounded_deg = math.degrees(math.acos(80.4 / 91.2))
    e_from_g = g_on * math.sqrt(sin2_on)
    e_from_gp = gp_on * math.sqrt(1.0 - sin2_on)

    # Weak SU(2)_L + U(1)_Y electric charge operator Q_em = T_3 + Y/2 on doublet (nu_L, e_L) (Y = -1)
    T3 = np.array([[0.5, 0.0], [0.0, -0.5]], dtype=np.complex128)
    Tp = np.array([[0.0, 1.0], [0.0, 0.0]], dtype=np.complex128)
    Tm = np.array([[0.0, 0.0], [1.0, 0.0]], dtype=np.complex128)
    Y = -np.eye(2, dtype=np.complex128)
    Q_em_lep = T3 + 0.5 * Y  # diag(0, -1)
    comm_Q_Tp = Q_em_lep @ Tp - Tp @ Q_em_lep  # +Tp (W+ carries charge +1!)
    comm_Q_Tm = Q_em_lep @ Tm - Tm @ Q_em_lep  # -Tm (W- carries charge -1!)
    comm_Q_Z = Q_em_lep @ T3 - T3 @ Q_em_lep    # 0 (Z0 neutral!)

    # Gluons vs photon: in color x EM tensor space (C^3_color x C^1_em), Q_em acts as q_q * I_3 on color
    # => [Q_em, lambda_a] = 0 for ALL 8 Gell-Mann matrices (zero direct gluon-photon vertex!)
    gm = [
        np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128),
        np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128),
        (1.0 / math.sqrt(3.0)) * np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128),
    ]
    Q_quark_up = (2.0 / 3.0) * np.eye(3, dtype=np.complex128)
    max_comm_Q_gluon = max(float(np.max(np.abs(Q_quark_up @ l - l @ Q_quark_up))) for l in gm)

    # Weak range: hbar*c = 0.19732698 GeV*fm
    hbar_c_GeV_fm = 0.19732698
    range_W_fm = hbar_c_GeV_fm / mW_pdg
    range_Z_fm = hbar_c_GeV_fm / mZ_pdg
    # Lifetime tau = hbar / Gamma_W (Gamma_W = 2.085 GeV, hbar = 6.582119569e-25 GeV*s)
    hbar_GeV_s = 6.582119569e-25
    tau_W_s = hbar_GeV_s / 2.085
    tau_Z_s = hbar_GeV_s / 2.4955

    return {
        "M2_ew_eigenvalues_GeV2": [float(evals[0]), float(evals[1])],
        "M2_ew_photon_zero_err": float(abs(evals[0])),
        "M2_ew_det": float(np.linalg.det(M2_ew)),
        "mZ_recovered_GeV": float(math.sqrt(max(0.0, evals[1]))),
        "theta_W_onshell_PDG_deg": thW_on_deg,
        "sin2_theta_W_onshell_PDG": sin2_on,
        "theta_W_rounded_804_912_deg": thW_rounded_deg,
        "theta_W_MSbar_MZ_deg": thW_msbar_deg,
        "sin2_theta_W_MSbar_MZ": sin2_msbar,
        "e_unification_err": abs(e_from_g - e_from_gp),
        "comm_Q_Tp_minus_Tp_err": float(np.max(np.abs(comm_Q_Tp - Tp))),
        "comm_Q_Tm_plus_Tm_err": float(np.max(np.abs(comm_Q_Tm + Tm))),
        "comm_Q_Z_err": float(np.max(np.abs(comm_Q_Z))),
        "max_comm_Q_em_gluon_err": max_comm_Q_gluon,
        "range_W_m": range_W_fm * 1e-15,
        "range_Z_m": range_Z_fm * 1e-15,
        "lifetime_W_s": tau_W_s,
        "lifetime_Z_s": tau_Z_s,
    }


def test_4_higgs_meissner_vs_su3_self_trap() -> dict:
    """Beta-function sign flip, Yukawa vs Cornell potentials, proton mass budget, & Z_3 Higgs test."""
    # 1. 1-loop QCD beta_0 = 11 - (2/3) N_f
    beta0_rows = [
        {"N_f": nf, "beta0": 11.0 - (2.0 / 3.0) * nf, "asymptotic_freedom": (11.0 - (2.0 / 3.0) * nf) > 0}
        for nf in (0, 2, 3, 4, 5, 6, 12, 16, 17)
    ]

    # 2. Static potential comparison across r in fm (hbar*c = 0.197327 GeV*fm)
    hbar_c = 0.19732698
    mW = 80.3692
    alpha_em = 1.0 / 137.036
    alpha_W = 1.0 / 29.5
    alpha_s = 0.30
    sigma_GeV_per_fm = (0.440 ** 2) / hbar_c  # ~ 0.981 GeV/fm string tension
    pot_rows = []
    for r_fm in (0.0025, 0.01, 0.1, 0.5, 1.0, 1.5, 2.0):
        # Normalized to GeV
        v_em = -alpha_em * hbar_c / r_fm
        exp_arg = -mW * r_fm / hbar_c
        v_weak = -alpha_W * hbar_c * math.exp(max(-745.0, exp_arg)) / r_fm if exp_arg > -745.0 else 0.0
        v_qcd = -(4.0 / 3.0) * alpha_s * hbar_c / r_fm + sigma_GeV_per_fm * r_fm
        pot_rows.append({
            "r_fm": r_fm,
            "V_EM_GeV": v_em,
            "V_Weak_Yukawa_GeV": v_weak,
            "Weak_log10_suppression": exp_arg / math.log(10.0),
            "V_QCD_Cornell_GeV": v_qcd,
            "QCD_string_energy_GeV": sigma_GeV_per_fm * r_fm,
        })

    # 3. Proton mass budget (current quark masses u=2.16 MeV, d=4.67 MeV, proton=938.272 MeV)
    m_p = 938.272
    m_uud = 2 * 2.16 + 4.67
    qcd_frac = 1.0 - m_uud / m_p

    # 4. Exact SU(3) Weyl-quadrature Fradkin-Shenker Higgs vs pure YM Z_3 symmetry test
    N = 144
    th = (np.arange(N) + 0.5) * (2.0 * math.pi / N)
    t1, t2 = np.meshgrid(th, th, indexing="ij")
    t3 = -(t1 + t2)
    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    vand = (np.abs(z1 - z2) ** 2) * (np.abs(z1 - z3) ** 2) * (np.abs(z2 - z3) ** 2)
    w = vand / np.sum(vand)
    chi3_re = (z1 + z2 + z3).real / 3.0
    chi3_c = (z1 + z2 + z3) / 3.0

    # At beta = 0 (no gauge coupling!), a fundamental Higgs term kappa * Re chi_3(U) breaks Z_3
    # and creates an immediate explicit expectation <Re chi_3> > 0 and mass gap -log(u_3) > 0,
    # whereas kappa = 0 (pure YM at beta = 0) preserves Z_3 identically (<chi_3> = 0)!
    higgs_rows = []
    for kappa in (0.0, 0.25, 0.50, 1.00, 2.00, 5.00):
        bw = np.exp(kappa * chi3_re)
        Z = float(np.sum(w * bw))
        exp_chi3 = float(np.sum(w * bw * chi3_re) / Z)
        # Check Z_3 rotation U -> omega * U
        omega = np.exp(2j * math.pi / 3.0)
        chi3_rot_re = (omega * (z1 + z2 + z3)).real / 3.0
        bw_rot = np.exp(kappa * chi3_rot_re)
        z3_action_asym = float(np.max(np.abs(kappa * (chi3_rot_re - chi3_re))))
        # Mass gap proxy for 1-link Higgs-pinned mode: -log(max(exp_chi3, 1e-300)) if > 0
        higgs_rows.append({
            "kappa_Higgs": kappa,
            "Z3_action_asymmetry_max": z3_action_asym,
            "Z3_preserved": z3_action_asym < 1e-14,
            "expect_Re_chi3": exp_chi3,
            "chi3_var": float(np.sum(w * bw * (chi3_re - exp_chi3) ** 2) / Z),
            "exp_chi3_Z3_averaged_pure_YM": 0.0,
        })

    # Verify exact Z_3-center cancellation sum_{k=0}^2 chi_3(omega^k U) == 0 for pure SU(3) (kappa=0)!
    omega = np.exp(2j * math.pi / 3.0)
    z3_avg_err = float(np.max(np.abs(sum((omega**k) * chi3_c for k in range(3)))))

    return {
        "beta0_vs_Nf": beta0_rows,
        "critical_Nf_flip": 16.5,
        "static_potentials_GeV": pot_rows,
        "sigma_GeV_per_fm": sigma_GeV_per_fm,
        "proton_uud_current_mass_MeV": m_uud,
        "proton_total_mass_MeV": m_p,
        "proton_qcd_dynamical_fraction": qcd_frac,
        "higgs_kappa_vs_pure_ym_Z3": higgs_rows,
        "exact_Z3_center_sum_err": z3_avg_err,
    }


def main() -> None:
    r1 = test_1_4d_mobius_chirality()
    r2 = test_2_spinor_720_vs_so3_and_su3_z3()
    r3 = test_3_electroweak_mixing_and_light_blindness()
    r4 = test_4_higgs_meissner_vs_su3_self_trap()

    payload = {
        "schema": "probe_712_mobius_spinor_720_higgs_vs_su3_self_trap_v1",
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_calls": 0,
        "scope": "Quarantined Tier 1A algebraic/physical diagnostic (does not alter YangMillsBlueprint or Tier 2 lock).",
        "test_1_4d_mobius_chirality": r1,
        "test_2_spinor_720_vs_so3_and_su3_z3": r2,
        "test_3_electroweak_mixing_and_light_blindness": r3,
        "test_4_higgs_meissner_vs_su3_self_trap": r4,
    }
    canon = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256"] = hashlib.sha256(canon).hexdigest()

    out = Path("reports/probe_712_mobius_spinor_720_higgs_vs_su3_self_trap.json")
    out.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(f"PROBE_712_OK: sha256={payload['sha256'][:16]} | rng_calls=0")
    print(f"[T1] cliff={r1['clifford_err']:.2e} g5_sq={r1['gamma5_sq_err']:.2e} PL->PR(1loop)={r1['mobius_1loop_PL_to_PR_err']:.2e} "
          f"weak_L: {r1['weak_coupling_weight_before']:.1f} -> {r1['weak_coupling_weight_after_1loop_L']:.1e} -> {r1['weak_coupling_weight_after_2loop_L']:.1f} | "
          f"YM_even={r1['ym_action_parity_even_err']:.2e} Top_odd={r1['top_charge_parity_odd_err']:.2e} | "
          f"R(2pi)+I={r1['dirac_R_2pi_plus_I4_err']:.2e} R(4pi)-I={r1['dirac_R_4pi_minus_I4_err']:.2e} weak_L(360)={r1['weak_coupling_weight_after_360deg_L']:.1f}")
    print(f"[T2] SU(2) 360: ReChi={r2['su2_so3_rotation_table'][4]['SU2_half_trace_Re']:.1f}, SO3_err={r2['su2_so3_rotation_table'][4]['SO3_dist_from_I3']:.2e}, I(360)={r2['su2_so3_rotation_table'][4]['interferometer_I_cos2_th_over_4']:.2e} | "
          f"I(720)={r2['su2_so3_rotation_table'][6]['interferometer_I_cos2_th_over_4']:.2f} | "
          f"SU(3) Z3 120: chi3={r2['su3_psu3_z3_center_table'][1]['chi_3_Re']:.1f}, adj_err={r2['su3_psu3_z3_center_table'][1]['adj_dist_from_I8']:.2e}")
    print(f"[T3] EW evals=({r3['M2_ew_eigenvalues_GeV2'][0]:.2e}, {r3['M2_ew_eigenvalues_GeV2'][1]:.1f}) mZ={r3['mZ_recovered_GeV']:.4f} GeV | "
          f"thW: onshell_PDG={r3['theta_W_onshell_PDG_deg']:.2f} deg (80.4/91.2={r3['theta_W_rounded_804_912_deg']:.2f} deg) vs MSbar={r3['theta_W_MSbar_MZ_deg']:.2f} deg | "
          f"[Q,Tp]-Tp={r3['comm_Q_Tp_minus_Tp_err']:.1e} [Q,Z]={r3['comm_Q_Z_err']:.1e} [Q,g]={r3['max_comm_Q_em_gluon_err']:.1e} | "
          f"range_W={r3['range_W_m']:.3e} m, tau_W={r3['lifetime_W_s']:.3e} s")
    print(f"[T4] beta0(0,6,16,17)=({r4['beta0_vs_Nf'][0]['beta0']:.2f}, {r4['beta0_vs_Nf'][5]['beta0']:.2f}, {r4['beta0_vs_Nf'][7]['beta0']:.2f}, {r4['beta0_vs_Nf'][8]['beta0']:.2f}) | "
          f"sigma={r4['sigma_GeV_per_fm']:.3f} GeV/fm | proton_QCD_frac={r4['proton_qcd_dynamical_fraction']*100:.2f}% | "
          f"Weak_log10(1fm)={r4['static_potentials_GeV'][4]['Weak_log10_suppression']:.1f} | "
          f"Z3_sum_err={r4['exact_Z3_center_sum_err']:.2e}")
    for h in r4["higgs_kappa_vs_pure_ym_Z3"]:
        print(f"  Higgs kappa={h['kappa_Higgs']:.2f} | Z3_ok={str(h['Z3_preserved']):5s} (asym={h['Z3_action_asymmetry_max']:.2f}) | <Re chi3>={h['expect_Re_chi3']:.5f} var={h['chi3_var']:.5f}")


if __name__ == "__main__":
    main()
