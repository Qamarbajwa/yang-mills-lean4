"""Unified Numerical Verification Probe for Lean 4 Certificates YM209 through YM213.

Author: Qamar Munawer
Affiliation: Brandenburg University of Technology Cottbus-Senftenberg
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def main() -> None:
    rng = np.random.default_rng(20261127)

    # =========================================================================
    # YM209: 3-spoke dispersion, g^2-cancelled uncertainty, Cornell r_h, cells
    # =========================================================================
    thetas = rng.uniform(-math.pi, math.pi, size=(64, 3))
    chi = np.mean(np.cos(thetas), axis=1)
    disp_lhs = 1.0 - chi
    disp_rhs = (2.0 / 3.0) * np.sum(np.sin(0.5 * thetas) ** 2, axis=1)
    ym209_disp_err = float(np.max(np.abs(disp_lhs - disp_rhs)))
    assert ym209_disp_err < 1e-15
    assert bool(np.all((disp_lhs >= 0.0) & (disp_lhs <= 2.0)))

    # g^2-cancelled uncertainty floor across 5 orders of magnitude of g
    gs = np.logspace(-2, 2, 25)
    dE, dB, cEB = 1.7, 0.9, 2.4  # |cEB|/2 = 1.2 <= dE*dB = 1.53
    ym209_unc_min_excess = float(
        np.min((0.5 / (gs ** 2)) * (dE ** 2) + 0.5 * (gs ** 2) * (dB ** 2) - 0.5 * abs(cEB))
    )
    assert ym209_unc_min_excess > 0.3

    # Cornell horizon r_h = sqrt(alpha_s / sigma)
    alpha_s, sigma = 0.28, 0.18
    r_h = math.sqrt(alpha_s / sigma)
    v_rh = -alpha_s / r_h + sigma * r_h
    f_rh = alpha_s / (r_h ** 2) + sigma
    assert abs(v_rh) < 1e-15
    assert abs(f_rh - 2.0 * sigma) < 1e-15

    # Self-shielded micro-cell M-invariance vs monolith 1/M decay
    mu_ni, ell_cell, wall_w = 5000.0, 2.0e-4, 2.0e-5
    yields_tiled = [
        (M * ((1.0 - math.exp(-mu_ni * ell_cell)) / mu_ni)) / (M * (ell_cell + wall_w))
        for M in (1, 10, 100, 1000)
    ]
    ym209_cell_spread = max(yields_tiled) - min(yields_tiled)
    monolith_1000 = ((1.0 - math.exp(-mu_ni * 1000 * ell_cell)) / mu_ni) / (1000 * (ell_cell + wall_w))
    assert ym209_cell_spread < 1e-14
    assert yields_tiled[-1] / monolith_1000 > 500.0

    # =========================================================================
    # YM210: Mexican-hat condensate, Z^0 Weinberg-Cayley, Breit-Wigner & chain
    # =========================================================================
    mu_h, lam_h = 88.4, 0.129
    v_vev = math.sqrt((mu_h ** 2) / (2.0 * lam_h))
    v_min = -(mu_h ** 4) / (4.0 * lam_h)
    hs = np.linspace(-50.0, 50.0, 101)
    v_vals = -(mu_h ** 2) * ((v_vev + hs) ** 2) + lam_h * ((v_vev + hs) ** 4)
    v_exp = v_min + 2.0 * (mu_h ** 2) * (hs ** 2) + 4.0 * lam_h * v_vev * (hs ** 3) + lam_h * (hs ** 4)
    ym210_higgs_err = float(np.max(np.abs(v_vals - v_exp)))
    assert ym210_higgs_err < 1e-7
    assert v_min < 0.0

    g_su2, gp_u1 = 0.652, 0.357
    M_ew = (v_vev ** 2 / 4.0) * np.array(
        [[g_su2 ** 2, -g_su2 * gp_u1], [-g_su2 * gp_u1, gp_u1 ** 2]], dtype=float
    )
    eigs_ew = np.sort(np.linalg.eigvalsh(M_ew))
    mZ_sq = (v_vev ** 2) * (g_su2 ** 2 + gp_u1 ** 2) / 4.0
    mW_sq = (v_vev ** 2) * (g_su2 ** 2) / 4.0
    t_rat = gp_u1 / g_su2
    cayley_norm = ((1.0 - t_rat ** 2) / (1.0 + t_rat ** 2)) ** 2 + (2.0 * t_rat / (1.0 + t_rat ** 2)) ** 2
    n_neutrinos = (24952.0 - 19963.0) / 1663.0
    assert abs(eigs_ew[0]) < 1e-11
    assert abs(eigs_ew[1] - mZ_sq) < 1e-10
    assert mZ_sq > mW_sq > 0.0
    assert abs(cayley_norm - 1.0) < 1e-15
    assert abs(n_neutrinos - 3.0) < 1e-15

    # Breit-Wigner short-lifetime tare
    tau_life = 0.25
    gamma_w = 1.0 / tau_life
    A0, M_res = 3.0, 91.1876
    peak = A0 / ((0.0 ** 2) + (0.5 * gamma_w) ** 2)
    half_hi = A0 / (((0.5 * gamma_w) ** 2) + (0.5 * gamma_w) ** 2)
    assert abs(peak - 4.0 * A0 * (tau_life ** 2)) < 1e-15
    assert abs(half_hi - 0.5 * peak) < 1e-15

    # =========================================================================
    # YM211: Universal 3x3 trace-cubic, Gal3 octants, (p,q) torus & drift tare
    # =========================================================================
    max_cubic_err = 0.0
    for _ in range(32):
        M = rng.normal(size=(3, 3)) + 1j * rng.normal(size=(3, 3))
        lhs = 2.0 * (np.trace(M @ M @ M) - 3.0 * np.linalg.det(M))
        rhs = np.trace(M) * (3.0 * np.trace(M @ M) - (np.trace(M) ** 2))
        max_cubic_err = max(max_cubic_err, float(abs(lhs - rhs)))
    assert max_cubic_err < 1e-12

    # Traceless SU(3) Z_3 shift matrix: Tr(P) = 0, det(P) = 1 -> Tr(P^3) = 3
    P_cyc = np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=np.complex128)
    assert abs(np.trace(P_cyc)) < 1e-15
    assert abs(np.linalg.det(P_cyc) - 1.0) < 1e-15
    assert abs(np.trace(P_cyc @ P_cyc @ P_cyc) - 3.0) < 1e-15

    # 3D incompressible Navier-Stokes strain Tr(S) = 0 -> Tr(S^3) = 3 det(S)
    S_ns = np.array([[1.2, 0.4, -0.3], [0.4, -0.5, 0.2], [-0.3, 0.2, -0.7]], dtype=float)
    assert abs(np.trace(S_ns)) < 1e-15
    assert abs(np.trace(S_ns @ S_ns @ S_ns) - 3.0 * np.linalg.det(S_ns)) < 1e-14

    # (p, q) donut speed floor & (2, 1) Mobius double-loop + tokamak drift tare
    R_maj, r_min, p_w, q_w = 3.0, 0.8, 2.0, 5.0
    ts = np.linspace(0.0, 2.0 * math.pi, 1000, endpoint=False)
    v2_ts = (p_w ** 2) * ((R_maj + r_min * np.cos(q_w * ts)) ** 2) + (q_w ** 2) * (r_min ** 2)
    v2_floor = (p_w ** 2) * ((R_maj - r_min) ** 2) + (q_w ** 2) * (r_min ** 2)
    drift_avg = float(np.mean(np.cos(5.0 * ts)))
    assert float(np.min(v2_ts)) >= v2_floor - 1e-14
    assert v2_floor > 0.0
    assert abs(drift_avg) < 1e-15

    # =========================================================================
    # YM212: Star-birth 50/50 Virial + Gamow window + Orthogonal Torus Harvester
    # =========================================================================
    U_i, U_f = -1.0, -5.0
    K_i, K_f = -0.5 * U_i, -0.5 * U_f
    E_rad = -((K_f - K_i) + (U_f - U_i))
    assert abs((K_f - K_i) - 2.0) < 1e-15
    assert abs(E_rad - 2.0) < 1e-15

    T_core, b_coul = 1.5, 4.0
    x_star = (0.5 * b_coul * T_core) ** (1.0 / 3.0)
    xs = np.linspace(0.2, 4.0, 200)
    gamow_excess = (xs ** 2) / T_core + b_coul / xs - 3.0 * (x_star ** 2) / T_core
    assert float(np.min(gamow_excess)) >= -1e-14

    mu_ir, Ld_ir = 1000.0, 5.0e-6  # mu * Ld = 0.005
    ds = np.logspace(-8, -3, 400)
    eta_planar_all = (1.0 - np.exp(-mu_ir * ds)) * np.exp(-ds / Ld_ir)
    eta_torus_12 = (1.0 - math.exp(-mu_ir * 2.0 * math.pi * 50.0e-6 * 12.0)) * math.exp(-0.5e-6 / Ld_ir)
    assert float(np.max(eta_planar_all)) < mu_ir * Ld_ir
    assert mu_ir * Ld_ir < eta_torus_12 < 1.0

    # =========================================================================
    # YM213: Strang-Trotter Hermiticity, Page-Wootters Rim Clock, Feshbach-Schur
    # =========================================================================
    A_h = np.array([[1.0, 0.5 - 0.3j], [0.5 + 0.3j, -0.4]], dtype=np.complex128)
    B_h = np.array([[-0.2, 0.7j], [-0.7j, 0.8]], dtype=np.complex128)
    tau_s = 0.4
    I2 = np.eye(2, dtype=np.complex128)
    L_s = (I2 - tau_s * A_h) @ (I2 - tau_s * B_h)
    P_s = I2 - 0.5 * tau_s * A_h
    S_s = P_s @ (I2 - tau_s * B_h) @ P_s
    ym213_lie_skew_err = float(np.linalg.norm((L_s - L_s.conj().T) - (tau_s ** 2) * (A_h @ B_h - B_h @ A_h)))
    ym213_strang_herm_err = float(np.linalg.norm(S_s - S_s.conj().T))
    assert ym213_lie_skew_err < 1e-15
    assert ym213_strang_herm_err < 1e-15

    # Feshbach-Schur causal decay width & critical time-rate matching
    E0, E_bath, E_probe, b_cpl, eps = 2.0, 2.5, 2.1, 0.6, 0.15
    S_eff = E0 - (b_cpl ** 2) / ((E_bath - E_probe) - 1j * eps)
    expected_im = -(b_cpl ** 2) * eps / (((E_bath - E_probe) ** 2) + (eps ** 2))
    assert abs(S_eff.imag - expected_im) < 1e-15
    assert S_eff.imag < 0.0

    gamma_c = gamma_a = 4.0e11
    eta_crit = (4.0 * gamma_c * gamma_a) / ((gamma_c + gamma_a) ** 2)
    assert abs(eta_crit - 1.0) < 1e-15

    receipt = {
        "probe": "probe_ym209_to_ym213_unified_rosetta_time_and_harvester",
        "author": "Qamar Munawer",
        "affiliation": "Brandenburg University of Technology Cottbus-Senftenberg",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": "verified-finite",
        "open_horizon_lock": "STRICTLY OPEN",
        "status": "PASS",
        "metrics": {
            "ym209_three_spoke_disp_err": ym209_disp_err,
            "ym209_uncertainty_min_excess": ym209_unc_min_excess,
            "ym209_cornell_rh": r_h,
            "ym209_cornell_force_at_rh": f_rh,
            "ym209_tiled_cell_spread": ym209_cell_spread,
            "ym210_higgs_vev": v_vev,
            "ym210_cayley_unit_norm": cayley_norm,
            "ym210_lep_invisible_neutrinos": n_neutrinos,
            "ym211_max_3x3_trace_cubic_err": max_cubic_err,
            "ym211_torus_speed_floor": v2_floor,
            "ym211_tokamak_drift_mean": drift_avg,
            "ym212_planar_max_eff": float(np.max(eta_planar_all)),
            "ym212_planar_ceiling_mu_Ld": mu_ir * Ld_ir,
            "ym212_torus_12lap_eff": eta_torus_12,
            "ym213_lie_skew_identity_err": ym213_lie_skew_err,
            "ym213_strang_hermitian_err": ym213_strang_herm_err,
            "ym213_feshbach_schur_im": float(S_eff.imag),
            "ym213_critical_coupling_eff": eta_crit,
        },
    }
    out_path = Path(__file__).resolve().parent.parent / "probes" / "probe_ym209_to_ym213_unified_rosetta_time_and_harvester.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(f"[PASS] Wrote {out_path}")


if __name__ == "__main__":
    main()
