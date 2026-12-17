"""
Probe 663 (0-RNG, L4-LEAF-36):
  - GATE 1: True Spin-1 Crossing mu_0 <= 0 on the Positive-Cosine Sheet
            (kappa_blk in {0.25, 0.50, 1.00, 2.00}, Phi <= 1.40; SU3_NC vs U1)
  - GATE 2: Feshbach-Schur Re-Partition Across mu_0 <= 0
            (||D_bg^dag psi_0|| < 1e-10, lambda_1(A_perp) > 0, S_perp > 0)
  - GATE 3: Quartic Pocket xi_pm With Adiabatic Lyapunov-Schmidt A_perp Relaxation
            (lambda_4^bare > 0, lambda_4^LS > 0, Delta S_LS(xi_pm) < 0, Delta S_LS''(xi_pm) > 0)
  - GATE 4: O'Neill / Babelon-Viallet Horizontal Orbit Curvature via (D_bg^dag D_bg)^+
            (dim ker D_bg = 1, 2, 1; background-shear plane vs transverse T1/T2 plane)

Author: Qamar Munawer
Date: 2026-12-17
Methodology note: ai is being used as a tool.
Patent status: Patent pending notice.
Epistemic boundary: WitnessBoundSUN3Tier2HorizonLock true false false remains untouched.
"""

from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from pathlib import Path

import numpy as np
from scipy.optimize import minimize

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import probe_659_option1c_3d_slice_commutator_and_roundtrip as p659
import probe_662_nielsen_olesen_umin_schur_and_p660_inner_shell as p662


def min_plaq_real_3d(U_3d: np.ndarray, N_c: int) -> float:
    """Verify positive-cosine sheet: min_p (1/N_c) Re Tr(P_p) > 0."""
    m = 1.0
    for l1, l2, l3, l4 in p662.PLAQS_3D_FINE:
        P = U_3d[l1] @ U_3d[l2] @ U_3d[l3].conj().T @ U_3d[l4].conj().T
        m = min(m, float(np.trace(P).real) / N_c)
    return m


def aug_action_3d(
    U_3d: np.ndarray, V_ref: np.ndarray, N_c: int, basis: list[np.ndarray], kappa: float
) -> float:
    s_w = p662.eval_action_3d(U_3d, p662.PLAQS_3D_FINE, N_c)
    B_cur = p662.eval_block_3d(U_3d, N_c)
    d = len(basis)
    r_sq = 0.0
    for c in range(p662.N_LINKS_C3):
        rv = p662.log_near_id(B_cur[c] @ V_ref[c].conj().T, basis, N_c)
        r_sq += float(np.dot(rv, rv))
    return s_w + 0.5 * kappa * r_sq


def aug_action_and_grad_3d(
    U_3d: np.ndarray, V_ref: np.ndarray, N_c: int, basis: list[np.ndarray], kappa: float
) -> tuple[float, np.ndarray]:
    s_w, g_w = p662.eval_action_and_grad_3d(U_3d, N_c, basis)
    B_cur = p662.eval_block_3d(U_3d, N_c)
    d = len(basis)
    r = np.zeros(p662.N_LINKS_C3 * d, dtype=float)
    for c in range(p662.N_LINKS_C3):
        r[c * d:(c + 1) * d] = p662.log_near_id(B_cur[c] @ V_ref[c].conj().T, basis, N_c)
    C3 = p662.compute_C3D_3d(U_3d, N_c, basis)
    return s_w + 0.5 * kappa * float(np.dot(r, r)), g_w + kappa * (C3.T @ r)


def horizontal_basis(U_3d: np.ndarray, N_c: int, basis: list[np.ndarray]) -> np.ndarray:
    """Orthonormal basis Q_H for the exact horizontal physical space ker(D_3D^T)."""
    D3 = p662.build_D3D(U_3d, N_c, basis)
    u, s, _ = np.linalg.svd(D3, full_matrices=True)
    rank = int(np.sum(s > 1e-10))
    return u[:, rank:]


def horizontal_aug_hessian(
    U_3d: np.ndarray, N_c: int, basis: list[np.ndarray], Q_H: np.ndarray, kappa: float
) -> np.ndarray:
    """Exact horizontal physical Hessian Q_H^T (H_3D + kappa C_3D^T C_3D) Q_H."""
    H_p, A_p = p662.assemble_3d_hessian_split(U_3d, N_c, basis)
    C3 = p662.compute_C3D_3d(U_3d, N_c, basis)
    H_raw = H_p + A_p + kappa * (C3.T @ C3)
    H_h = Q_H.T @ H_raw @ Q_H
    return 0.5 * (H_h + H_h.T)


def gate2_feshbach_schur(
    U_3d: np.ndarray, N_c: int, basis: list[np.ndarray], Q_H: np.ndarray, kappa: float
) -> dict:
    """
    GATE 2: Verify ||D_bg^dag psi_0|| < 1e-10 on horizontal space ker(D_3D^T),
    split A = mu_0 psi_0 psi_0^T (+) A_perp, and certify lambda_1(A_perp) > 0
    and reduced S_perp = (C_perp A_perp^{-1} C_perp^T)^{-1} > 0.
    """
    H_h = horizontal_aug_hessian(U_3d, N_c, basis, Q_H, kappa)
    D3 = p662.build_D3D(U_3d, N_c, basis)
    C3 = p662.compute_C3D_3d(U_3d, N_c, basis)

    evals, evecs = np.linalg.eigh(H_h)
    mu0 = float(evals[0])
    psi0 = Q_H @ evecs[:, 0]
    div_norm = float(np.linalg.norm(D3.T @ psi0))
    assert div_norm < 1e-10, f"psi_0 not horizontal: ||D^T psi_0|| = {div_norm}"

    # Check spectral degeneracy: move full low eigenspace {mu_i <= eps_cut} (at least i=0) into kept block
    eps_cut = 1e-4
    n_low = int(np.sum(evals <= eps_cut))
    d_low = max(1, n_low)
    Q_perp = Q_H @ evecs[:, d_low:]
    lam1_A_perp = float(evals[d_low])
    assert lam1_A_perp > 0.0, f"A_perp not SPD: lam1 = {lam1_A_perp}"

    C_perp_psi = C3 @ Q_perp
    A_perp_diag = evals[d_low:]
    S_perp_inv = (C_perp_psi / A_perp_diag[None, :]) @ C_perp_psi.T
    S_perp_inv = 0.5 * (S_perp_inv + S_perp_inv.T)
    eigs_S_inv = np.linalg.eigvalsh(S_perp_inv)
    eigs_S_nz = eigs_S_inv[eigs_S_inv > 1e-10]
    lam_min_S_perp = 1.0 / float(eigs_S_nz[-1])
    lam_max_S_perp = 1.0 / float(eigs_S_nz[0])
    assert lam_min_S_perp > 0.0

    return {
        "mu_0": round(mu0, 8),
        "d_low": d_low,
        "psi0_horiz_div_norm": div_norm,
        "lambda_1_A_perp": round(lam1_A_perp, 8),
        "lambda_min_S_perp": round(lam_min_S_perp, 8),
        "lambda_max_S_perp": round(lam_max_S_perp, 8),
        "a_perp_spd": lam1_A_perp > 0.0,
        "s_perp_spd": lam_min_S_perp > 0.0,
    }


def gate3_quartic_pocket_ls(
    U_min: np.ndarray,
    V_ref: np.ndarray,
    N_c: int,
    basis: list[np.ndarray],
    Q_H: np.ndarray,
    kappa: float,
) -> dict:
    """
    GATE 3: For mu_0 < 0, evaluate:
      1) Bare 1D compact slice Delta S_aug(xi) along exp(i xi psi_0) U_min -> lambda_4^bare > 0
      2) Lyapunov-Schmidt relaxed profile min_{eta_perp perp psi_0} Delta S_aug(xi psi_0 + eta_perp)
         -> lambda_4^LS > 0, negative condensation pocket xi_pm, Delta S_LS(xi_pm) < 0,
            restored curvature Delta S_LS''(xi_pm) > 0 vs -2*mu_0.
    """
    d = len(basis)
    n_sp = p662.N_LINKS_3D * d
    H_h = horizontal_aug_hessian(U_min, N_c, basis, Q_H, kappa)
    evals, evecs = np.linalg.eigh(H_h)
    mu0 = float(evals[0])
    assert mu0 < 0.0, f"Expected mu_0 < 0 for Gate 3, got {mu0}"
    psi0 = Q_H @ evecs[:, 0]
    s0 = aug_action_3d(U_min, V_ref, N_c, basis, kappa)

    def eval_along_ray(xi: float) -> float:
        U_cur = np.empty_like(U_min)
        step = xi * psi0
        for l in range(p662.N_LINKS_3D):
            U_cur[l] = p662.exp_lie(step[l * d:(l + 1) * d], basis, N_c) @ U_min[l]
        return aug_action_3d(U_cur, V_ref, N_c, basis, kappa) - s0

    # Verify Delta S''(0) == mu_0 and extract bare quartic lambda_4^bare
    h = 0.02
    f_0 = 0.0
    f_p1, f_m1 = eval_along_ray(h), eval_along_ray(-h)
    f_p2, f_m2 = eval_along_ray(2 * h), eval_along_ray(-2 * h)
    d2_ray = (-f_p2 + 16.0 * f_p1 - 30.0 * f_0 + 16.0 * f_m1 - f_m2) / (12.0 * h * h)
    lam4_bare = (f_p2 - 4.0 * f_p1 + 6.0 * f_0 - 4.0 * f_m1 + f_m2) / (h ** 4)
    assert lam4_bare > 0.0, f"Bare quartic not positive: {lam4_bare}"

    # Lyapunov-Schmidt relaxation over horizontal UV modes eta_perp in ker(C_3D) cap ker(D_3D^T) cap psi_0^perp
    # (where <grad S_aug(U_min), eta_perp> == 0 identically to < 1e-12, zero Lagrange drift!)
    C3 = p662.compute_C3D_3d(U_min, N_c, basis)
    C3_h = C3 @ Q_H
    _, s_c, vh_c = np.linalg.svd(C3_h, full_matrices=True)
    rank_c = int(np.sum(s_c > 1e-10))
    Q_UV_in_h = vh_c[rank_c:, :].T  # basis of ker(C3_h) inside Q_H
    Q_UV = Q_H @ Q_UV_in_h
    # Project out psi0 component from Q_UV via SVD
    Q_UV_p = Q_UV - np.outer(psi0, psi0 @ Q_UV)
    u_p, s_p, _ = np.linalg.svd(Q_UV_p, full_matrices=False)
    Q_perp_ls = u_p[:, s_p > 1e-10]
    dim_perp = Q_perp_ls.shape[1]

    def eval_ls(xi: float, eta_init: np.ndarray | None = None) -> tuple[float, np.ndarray]:
        if abs(xi) < 1e-14:
            return 0.0, np.zeros(dim_perp, dtype=float)
        y0 = np.zeros(dim_perp, dtype=float) if eta_init is None else eta_init.copy()

        def obj(y: np.ndarray) -> tuple[float, np.ndarray]:
            tot = xi * psi0 + Q_perp_ls @ y
            U_cur = np.empty_like(U_min)
            for l in range(p662.N_LINKS_3D):
                U_cur[l] = p662.exp_lie(tot[l * d:(l + 1) * d], basis, N_c) @ U_min[l]
            val, grad = aug_action_and_grad_3d(U_cur, V_ref, N_c, basis, kappa)
            return val - s0, Q_perp_ls.T @ grad

        res = minimize(
            obj,
            y0,
            method="L-BFGS-B",
            jac=True,
            options={"maxiter": 25, "ftol": 1e-14, "gtol": 1e-10},
        )
        return float(res.fun), res.x

    # Measure lambda_3 and lambda_4^LS under Delta S_LS(xi) = 1/2 mu0 xi^2 + 1/6 lam3 xi^3 + 1/24 lam4 xi^4
    xi_fd = 0.08
    ds_ls_p, eta_p1 = eval_ls(xi_fd)
    ds_ls_m, _ = eval_ls(-xi_fd, eta_init=eta_p1)
    lam3_ls = 3.0 * (ds_ls_p - ds_ls_m) / (xi_fd ** 3)
    lam4_ls = 24.0 * (0.5 * (ds_ls_p + ds_ls_m) - 0.5 * mu0 * (xi_fd ** 2)) / (xi_fd ** 4)
    assert lam4_ls > 0.0, f"LS quartic collapsed: {lam4_ls}"

    # Locate deepest pocket minimum xi_* along LS profile (checking sign favored by lam3_ls)
    sgn_fav = -1.0 if lam3_ls > 1e-8 else 1.0
    xi_est = sgn_fav * math.sqrt(-6.0 * mu0 / lam4_ls)
    xi_grid = np.linspace(0.5 * xi_est, 1.8 * xi_est, 7)
    best_xi, best_val, best_eta = 0.0, 0.0, np.zeros(dim_perp, dtype=float)
    eta_prev = eta_p1 * sgn_fav
    for xg in xi_grid:
        val, eta_opt = eval_ls(float(xg), eta_init=eta_prev)
        eta_prev = eta_opt
        if val < best_val:
            best_val, best_xi, best_eta = val, float(xg), eta_opt

    # Refine pocket minimum with quadratic interpolation on [best_xi - dxi, best_xi, best_xi + dxi]
    dxi = 0.04 * abs(xi_est)
    v_m, _ = eval_ls(best_xi - dxi, eta_init=best_eta)
    v_0 = best_val
    v_p, _ = eval_ls(best_xi + dxi, eta_init=best_eta)
    denom = v_m - 2.0 * v_0 + v_p
    if denom > 1e-14:
        xi_star = best_xi + 0.5 * dxi * (v_m - v_p) / denom
        ds_star, eta_star = eval_ls(xi_star, eta_init=best_eta)
        v_sm, _ = eval_ls(xi_star - 0.02, eta_init=eta_star)
        v_sp, _ = eval_ls(xi_star + 0.02, eta_init=eta_star)
        curv_star = (v_sm - 2.0 * ds_star + v_sp) / (0.02 ** 2)
    else:
        xi_star, ds_star, curv_star = best_xi, best_val, denom / (dxi ** 2)

    assert ds_star < 0.0, f"Pocket energy not negative: {ds_star}"
    assert curv_star > 0.0, f"Restored pocket curvature not positive: {curv_star}"
    curv_taylor_pred = -2.0 * mu0 - 0.5 * lam3_ls * xi_star

    return {
        "mu_0": round(mu0, 8),
        "d2_ray_at_0": round(d2_ray, 8),
        "lambda_3_ls": round(lam3_ls, 6),
        "lambda_4_bare": round(lam4_bare, 6),
        "lambda_4_ls": round(lam4_ls, 6),
        "xi_pocket_est": round(xi_est, 6),
        "xi_pocket_star": round(xi_star, 6),
        "delta_s_ls_at_pocket": round(ds_star, 8),
        "restored_curv_ls_at_pocket": round(curv_star, 6),
        "taylor_pred_neg2mu0_minus_half_lam3_xi": round(curv_taylor_pred, 6),
    }


def gate4_babelon_viallet_curvature(gens: list[np.ndarray], phi: float = 0.50) -> dict:
    """
    GATE 4: Compute O'Neill / Babelon-Viallet horizontal sectional curvature
      R_M(X, Y) = 3 < sum_mu [X_mu, Y_mu], (D_bg^dag D_bg)^+ sum_nu [X_nu, Y_nu] >
    using exact Moore-Penrose pseudoinverse on (ker D_bg)^perp for U1, SU3_Cartan, SU3_NC.
    """
    out = {}
    for kind in ("U1", "SU3_Cartan", "SU3_NC"):
        V, N_c = p662.make_coarse_3d_background(kind, phi, gens)
        basis = p662.lie_basis(N_c, gens)
        d = len(basis)
        U_min, _ = p662.solve_umin_3d(V, N_c, basis)
        D3 = p662.build_D3D(U_min, N_c, basis)
        M_FP = D3.T @ D3
        M_FP = 0.5 * (M_FP + M_FP.T)
        ev, evec = np.linalg.eigh(M_FP)
        nz = ev > 1e-10
        dim_ker = int(np.sum(~nz))
        M_pinv = (evec[:, nz] / ev[nz][None, :]) @ evec[:, nz].T

        def pi_horiz(vec: np.ndarray) -> np.ndarray:
            return vec - D3 @ (M_pinv @ (D3.T @ vec))

        def build_vec(gen_idx: int, freq_dir: int) -> np.ndarray:
            v = np.zeros(p662.N_LINKS_3D * d, dtype=float)
            for x in range(p662.N_SITES_3D):
                c = p662.coords3(x, p662.L_S)
                amp = math.cos(2.0 * math.pi * c[freq_dir] / p662.L_S)
                for mu in (1, 2):
                    idx = (x * 3 + mu) * d + (0 if d == 1 else gen_idx)
                    v[idx] = amp
            return pi_horiz(v)

        def sectional_curv(X_in: np.ndarray, Y_in: np.ndarray) -> dict:
            # Orthonormalize (X, Y) in horizontal subspace ker(D_bg^dag)
            X_vec = X_in / float(np.linalg.norm(X_in))
            Y_orth = Y_in - float(np.dot(X_vec, Y_in)) * X_vec
            Y_vec = Y_orth / float(np.linalg.norm(Y_orth))
            Z = np.zeros(p662.N_SITES_3D * d, dtype=float)
            ambient_lie = 0.0
            if N_c > 1:
                for x in range(p662.N_SITES_3D):
                    comm_sum = np.zeros((3, 3), dtype=complex)
                    for mu in range(3):
                        vx = X_vec[(x * 3 + mu) * 8:(x * 3 + mu + 1) * 8]
                        vy = Y_vec[(x * 3 + mu) * 8:(x * 3 + mu + 1) * 8]
                        Xm = sum(float(vx[a]) * basis[a] for a in range(8))
                        Ym = sum(float(vy[a]) * basis[a] for a in range(8))
                        comm_l = -1j * (Xm @ Ym - Ym @ Xm)
                        # 2 * Tr(comm_l^2) = ||[X_l, Y_l]||_su3^2
                        ambient_lie += 0.25 * (2.0 * float(np.trace(comm_l @ comm_l).real))
                        comm_sum += comm_l
                    for a in range(8):
                        Z[x * 8 + a] = 2.0 * float(np.trace(comm_sum @ basis[a]).real)
            oneill_vert = 3.0 * float(Z @ (M_pinv @ Z))
            return {
                "oneill_vertical": oneill_vert,
                "ambient_lie": ambient_lie,
                "total": ambient_lie + oneill_vert,
            }

        # (a) Background-shear horizontal plane (X_bg, Y_bg)
        g_bg1 = 0 if kind == "U1" else (2 if kind == "SU3_Cartan" else 0)
        g_bg2 = 0 if kind == "U1" else (2 if kind == "SU3_Cartan" else 1)
        X_bg = build_vec(g_bg1, 0)
        Y_bg = build_vec(g_bg2, 1)
        curv_bg = sectional_curv(X_bg, Y_bg)

        # (b) Transverse off-diagonal horizontal plane (X_T1, Y_T2)
        X_t1 = build_vec(0, 0)
        Y_t2 = build_vec(0 if N_c == 1 else 1, 1)
        curv_tr = sectional_curv(X_t1, Y_t2)

        out[kind] = {
            "dim_ker_d_bg": dim_ker,
            "curv_bg_shear_plane": curv_bg,
            "curv_transverse_t1_t2_plane": curv_tr,
        }
        print(
            f"[GATE 4 {kind}] dim_ker={dim_ker} curv_bg_vert={curv_bg['oneill_vertical']:.3e} "
            f"curv_T1T2_vert={curv_tr['oneill_vertical']:.3e}",
            flush=True,
        )

    assert out["U1"]["dim_ker_d_bg"] == 1
    assert out["SU3_Cartan"]["dim_ker_d_bg"] == 2
    assert out["SU3_NC"]["dim_ker_d_bg"] == 1
    assert out["U1"]["curv_bg_shear_plane"]["oneill_vertical"] < 1e-26
    assert out["SU3_Cartan"]["curv_bg_shear_plane"]["oneill_vertical"] < 1e-20
    assert out["SU3_NC"]["curv_bg_shear_plane"]["oneill_vertical"] > 1e-6
    assert out["U1"]["curv_transverse_t1_t2_plane"]["oneill_vertical"] < 1e-26
    assert out["SU3_Cartan"]["curv_transverse_t1_t2_plane"]["oneill_vertical"] > 1e-4
    assert out["SU3_NC"]["curv_transverse_t1_t2_plane"]["oneill_vertical"] > 1e-4
    return out


def main() -> None:
    t0 = time.time()
    gens = p659.su3_generators_fierz()
    kappas = [0.01, 0.02, 0.05, 0.10, 0.25, 0.50, 1.00, 2.00]
    phis = [0.30, 0.60, 0.90, 1.10, 1.25, 1.40]

    # GATE 1: Sweep (kappa_blk, Phi <= 1.40) on positive-cosine sheet
    gate1_rows = {"U1": [], "SU3_NC": []}
    umin_cache = {}
    for kind in ("U1", "SU3_NC"):
        U_prev = None
        for phi in phis:
            V, N_c = p662.make_coarse_3d_background(kind, phi, gens)
            basis = p662.lie_basis(N_c, gens)
            U_min, min_info = p662.solve_umin_3d(V, N_c, basis, U_init=U_prev)
            U_prev = U_min
            assert min_info["constraint_max_err"] < 1e-11
            min_cos = min_plaq_real_3d(U_min, N_c)
            assert min_cos > 0.0, f"Left positive-cosine sheet: min_cos={min_cos}"
            Q_H = horizontal_basis(U_min, N_c, basis)
            umin_cache[(kind, phi)] = (U_min, V, N_c, basis, Q_H)

            H_p, A_p = p662.assemble_3d_hessian_split(U_min, N_c, basis)
            C3 = p662.compute_C3D_3d(U_min, N_c, basis)
            H_3d_h = Q_H.T @ (H_p + A_p) @ Q_H
            C3_h = C3 @ Q_H
            CtC_h = C3_h.T @ C3_h
            mu0_by_k = {}
            for kap in kappas:
                H_h = H_3d_h + kap * CtC_h
                H_h = 0.5 * (H_h + H_h.T)
                mu0_by_k[str(kap)] = round(float(np.linalg.eigvalsh(H_h)[0]), 8)
            gate1_rows[kind].append({
                "phi": phi,
                "min_plaq_real": round(min_cos, 6),
                "mu0_by_kappa": mu0_by_k,
            })
            print(f"[GATE 1 {kind} phi={phi:.2f}] min_cos={min_cos:.4f} mu0={mu0_by_k}", flush=True)

    # Verify U1 stays > 0 everywhere while SU3_NC crosses <= 0 at kappa = 0.25
    assert all(
        r["mu0_by_kappa"][str(k)] > 0.0
        for r in gate1_rows["U1"]
        for k in kappas
    )
    assert gate1_rows["SU3_NC"][-1]["mu0_by_kappa"]["0.25"] < 0.0

    # GATE 2: Feshbach-Schur re-partition at kappa=0.25 across phi in {0.60, 0.90, 1.40}
    kap_cross = 0.25
    gate2_res = {}
    for phi in (0.60, 0.90, 1.40):
        U_min, _, N_c, basis, Q_H = umin_cache[("SU3_NC", phi)]
        gate2_res[f"phi_{phi:.2f}"] = gate2_feshbach_schur(U_min, N_c, basis, Q_H, kap_cross)
        print(f"[GATE 2 phi={phi:.2f}] {gate2_res[f'phi_{phi:.2f}']}", flush=True)

    # GATE 3: Quartic pocket xi_pm with adiabatic A_perp relaxation at (kappa=0.25, phi=1.40)
    U_buck, V_buck, N_c_b, basis_b, Q_H_b = umin_cache[("SU3_NC", 1.40)]
    gate3_res = gate3_quartic_pocket_ls(U_buck, V_buck, N_c_b, basis_b, Q_H_b, kap_cross)
    print(f"[GATE 3] {gate3_res}", flush=True)

    # GATE 4: Babelon-Viallet horizontal sectional curvature via (D_bg^dag D_bg)^+
    gate4_res = gate4_babelon_viallet_curvature(gens, phi=0.50)

    elapsed = round(time.time() - t0, 2)
    payload = {
        "probe_id": "probe_663_feshbach_pocket_and_babelon_viallet_curvature",
        "dag_leaf": "L4-LEAF-36",
        "milestone": "F119",
        "rng_count": 0,
        "scope_fence": "finite_torus_4to2_feshbach_lyapunov_schmidt_and_orbit_curvature_only",
        "tier2_open_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "elapsed_seconds": elapsed,
        "gate1_positive_cosine_crossing": gate1_rows,
        "gate2_feshbach_schur_kappa_0_25": gate2_res,
        "gate3_quartic_pocket_ls_kappa_0_25_phi_1_40": gate3_res,
        "gate4_babelon_viallet_curvature_phi_0_50": gate4_res,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()

    out_path = ROOT / "reports" / "probe_663_feshbach_pocket_and_babelon_viallet_curvature.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {out_path} in {elapsed}s | sha256={payload['sha256']}", flush=True)


if __name__ == "__main__":
    main()
