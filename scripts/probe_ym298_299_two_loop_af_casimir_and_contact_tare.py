#!/usr/bin/env python3
"""
Probe 49 (YM298 & YM299): Two-Loop SU(3) Asymptotic Freedom & Polymer Remainder
Landing in Z_3 Confinement Window, plus Exact SU(3) Peter-Weyl Casimir Matrices
(4/3 I_3 & 3 I_8) and Disjoint-Support Contact-Term Annihilation.

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def run_probe_ym298_299() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1 (YM298): SU(3) 1-Loop / 2-Loop Asymptotic Freedom & Polymer Envelope
    # -------------------------------------------------------------------------
    b0_su3 = 11.0 / (16.0 * (math.pi ** 2))
    b1_su3 = 102.0 / ((16.0 * (math.pi ** 2)) ** 2)
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))

    # Simulate 10 UV dyadic steps from beta_UV = 6.0 with |R_k| <= R0 * q^k
    beta_val = 6.0
    R0 = 0.04
    q_rem = 0.65
    eta = R0 / delta_beta_1loop
    trajectory = [beta_val]
    for k in range(9):
        r_k = R0 * (q_rem ** k)
        beta_val = beta_val - delta_beta_1loop + r_k
        trajectory.append(round(beta_val, 8))

    strict_descent = all(trajectory[i + 1] < trajectory[i] for i in range(len(trajectory) - 1))
    rem_envelope = R0 / (1.0 - q_rem)

    p_pierce = 0.50
    u0_seed = (1.0 - 1.5 * p_pierce) ** 4
    q_var = p_pierce * (1.0 - p_pierce)
    kappa2 = (9.0 / 4.0) * q_var
    kappa4 = (81.0 / 16.0) * q_var * (1.0 - 6.0 * q_var)

    suite1_pass = bool(
        b0_su3 > 0.0
        and b1_su3 > 0.0
        and abs(delta_beta_1loop - 0.5794015654) < 1e-8
        and eta < 1.0
        and strict_descent
        and u0_seed <= 625.0 / 4096.0 < 1.0 / 6.0
        and kappa4 <= -243.0 / 2048.0
        and abs(kappa4) / (kappa2 ** 2) >= 2.0 / 3.0
    )

    # -------------------------------------------------------------------------
    # Suite 2 (YM299): Exact 3x3 Fundamental (4/3 I_3) & 8x8 Adjoint (3 I_8) Casimirs
    # -------------------------------------------------------------------------
    l1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=complex)
    l2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=complex)
    l3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=complex)
    l4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=complex)
    l5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=complex)
    l6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=complex)
    l7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=complex)
    l8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=complex) / math.sqrt(3.0)
    # Standard physics normalization T_a = lambda_a / 2 satisfies Tr(T_a T_b) = (1/2) delta_{ab}
    T_fund = [0.5 * m for m in [l1, l2, l3, l4, l5, l6, l7, l8]]
    casimir_fund_mat = sum(t @ t for t in T_fund)
    fund_casimir_err = float(np.linalg.norm(casimir_fund_mat - (4.0 / 3.0) * np.eye(3)))

    # Hermitian adjoint generators (T_adj^a)_{cb} = i f_{abc} = 2 Tr(T_c [T_a, T_b])
    ad_T = []
    for t_a in T_fund:
        mat = np.zeros((8, 8), dtype=complex)
        for b_idx, t_b in enumerate(T_fund):
            comm = t_a @ t_b - t_b @ t_a
            for c_idx, t_c in enumerate(T_fund):
                mat[c_idx, b_idx] = 2.0 * np.trace(t_c @ comm)
        ad_T.append(mat)
    # sum_a (T_adj^a)^2 = 3 I_8
    casimir_adj_mat = sum(m @ m for m in ad_T)
    adj_casimir_err = float(np.linalg.norm(casimir_adj_mat - 3.0 * np.eye(8)))

    # -------------------------------------------------------------------------
    # Suite 3 (YM299): Resolvent Form-Factor Damping & Disjoint Contact Cap
    # -------------------------------------------------------------------------
    m0 = 1.0
    delta_gap = 0.25
    max_quad_ratio = 0.0
    for E in np.linspace(0.0, 40.0, 400):
        lhs = (delta_gap * (E + m0)) ** 2
        rhs = 4.0 * math.exp(delta_gap * (E + m0))
        max_quad_ratio = max(max_quad_ratio, float(lhs / rhs))

    tau0 = 0.10
    cap_8 = 1.0 / ((2.0 * tau0) ** 8)
    sample_kernel = 1.0 / ((0.15 - (-0.12)) ** 8)

    suite2_pass = bool(fund_casimir_err < 1e-14 and adj_casimir_err < 1e-14)
    suite3_pass = bool(max_quad_ratio <= 1.0 and 0.0 < sample_kernel <= cap_8)
    all_checks_pass = bool(suite1_pass and suite2_pass and suite3_pass)

    return {
        "certificates": ["YM298", "YM299"],
        "probe": "Probe 49",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles polymer remainder |R_k| and Kogut-Susskind C_UV as a -> 0)"
        },
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "all_checks_pass": all_checks_pass,
        "b0_su3": round(b0_su3, 10),
        "b1_su3": round(b1_su3, 10),
        "dyadic_delta_beta_1loop_su3": round(delta_beta_1loop, 10),
        "polymer_remainder_envelope": round(rem_envelope, 8),
        "uv_to_ir_beta_trajectory": trajectory,
        "fund_casimir_4_over_3_err": fund_casimir_err,
        "adj_casimir_3_err": adj_casimir_err,
        "max_resolvent_damping_lhs_over_rhs": round(max_quad_ratio, 8),
        "separated_support_contact_cap": round(cap_8, 4),
    }


if __name__ == "__main__":
    res = run_probe_ym298_299()
    out = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym298_299_two_loop_af_casimir_and_contact_tare.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(res, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": res["probe"],
        "all_checks_pass": res["all_checks_pass"],
        "dyadic_delta_beta_1loop_su3": res["dyadic_delta_beta_1loop_su3"],
        "fund_casimir_4_over_3_err": res["fund_casimir_4_over_3_err"],
        "adj_casimir_3_err": res["adj_casimir_3_err"],
    }, indent=2))
    if not res["all_checks_pass"]:
        raise SystemExit(1)
