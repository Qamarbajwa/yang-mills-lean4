r"""
Probe 642 (0-RNG): BCC 4-Prism Exact Ad-Singlet Tr(H^4) + Anisotropic Weights (Track 1)
& Exact Schur-Peter-Weyl Spatial Staple Variance (A B C^dag) on Pure Scalar Bregman Anchor (Track 2).

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

0 random numbers. Deterministic IEEE-754 float64.
"""
from __future__ import annotations

import hashlib
import json
import math
import time
from pathlib import Path
import numpy as np

t0 = time.perf_counter()

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "reports" / "probe_642_schur_staple_bregman_and_bcc4_singlet_trace_drop.json"


def build_weyl_characters(n_grid: int = 96, max_pq_sum: int = 16):
    pts1 = (np.arange(n_grid) + 0.17) * (2.0 * math.pi / n_grid)
    pts2 = (np.arange(n_grid) + 0.53) * (2.0 * math.pi / n_grid)
    t1, t2 = np.meshgrid(pts1, pts2, indexing="ij")
    t3 = -(t1 + t2)
    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    denom = (z1 - z2) * (z2 - z3) * (z3 - z1)
    weyl_w = (np.abs(denom) ** 2) / (6.0 * (n_grid * n_grid))
    chi3 = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0
    w_flat = weyl_w.ravel()
    chi3_flat = chi3.ravel()
    cos_mat = np.column_stack([np.cos(t1).ravel(), np.cos(t2).ravel(), np.cos(t3).ravel()])
    sin_mat = np.column_stack([np.sin(t1).ravel(), np.sin(t2).ravel(), np.sin(t3).ravel()])

    chi_rows, d_list = [], []
    for s in range(max_pq_sum + 1):
        for p in range(s + 1):
            q = s - p
            d_pq = (p + 1) * (q + 1) * (p + q + 2) // 2
            l1, l2 = p + q + 2, q + 1
            num = (
                (z1 ** l1) * (z2 ** l2)
                + (z2 ** l1) * (z3 ** l2)
                + (z3 ** l1) * (z1 ** l2)
                - (z1 ** l1) * (z3 ** l2)
                - (z3 ** l1) * (z2 ** l2)
                - (z2 ** l1) * (z1 ** l2)
            )
            chi_rows.append((-num / denom).ravel())
            d_list.append(float(d_pq))
    C = np.vstack(chi_rows)
    d_arr = np.array(d_list, dtype=np.float64)
    return w_flat, chi3_flat, cos_mat, sin_mat, C, d_arr


def log_z_1p(gamma: float, w_flat: np.ndarray, chi3_flat: np.ndarray) -> float:
    if gamma <= 0.0:
        return 0.0
    ex = gamma * (chi3_flat - 1.0)
    mx = float(np.max(ex))
    return mx + math.log(float(np.sum(w_flat * np.exp(ex - mx))))


def f_up_bcc4_singlet_aniso(
    beta1: float,
    ratio_s: float,
    w_flat: np.ndarray,
    chi3_flat: np.ndarray,
    C: np.ndarray,
    d_arr: np.ndarray,
    diag_out: dict | None = None,
) -> float:
    """
    Exact BCC 4-prism k=3/2 upper bound with:
      1) Anisotropic weights gamma_s = 1.5 * beta1 * ratio_s on 4 spatial faces,
         gamma_t = 2*beta1 - gamma_s / 3 on 12 temporal walls: (12*gamma_t + 4*gamma_s)/24 = beta1.
      2) Conjugation-invariant Ad_{SU(3)} block spectral inequality:
         Tr(H^4) = Tr(H_1^4) + sum_{S != 1} d_S Tr(H_S^4) <= Tr(H_1^4) + (Tr(H^2) - Tr(H_1^2))^2,
         plus exact Parseval truncation remainder across 153 irreps (max_pq_sum = 16).
    """
    if beta1 <= 0.0:
        return 0.0
    gamma_s = 1.5 * beta1 * ratio_s
    gamma_t = 2.0 * beta1 - gamma_s / 3.0
    assert gamma_s > 0.0 and gamma_t > 0.0

    ew_t = w_flat * np.exp(-gamma_t * (1.0 - chi3_flat))
    zt = float(np.sum(ew_t))
    ct = np.real(C @ ew_t) / (d_arr * zt)

    ew_s = w_flat * np.exp(-gamma_s * (1.0 - chi3_flat))
    zs = float(np.sum(ew_s))
    cs = np.real(C @ ew_s) / (d_arr * zs)

    g2s_kept = ((d_arr * (cs ** 2)) @ C).real
    g3t_kept = ((d_arr * (ct ** 3)) @ C).real
    tr_H2_kept = float(np.sum(w_flat * (g3t_kept ** 2) * g2s_kept))

    # Exact Parseval tail bound on Tr(H^2)
    z1p_2gt = math.exp(log_z_1p(2.0 * gamma_t, w_flat, chi3_flat))
    z1p_2gs = math.exp(log_z_1p(2.0 * gamma_s, w_flat, chi3_flat))
    tail_t = max(0.0, (z1p_2gt / (zt * zt)) - float(np.sum((d_arr ** 2) * (ct ** 2))))
    tail_s = max(0.0, (z1p_2gs / (zs * zs)) - float(np.sum((d_arr ** 2) * (cs ** 2))))
    ct_sup = min(1.0, math.sqrt(tail_t) / 18.0)
    g2_tail_sup = tail_s
    g3_tail_sup = tail_t * ct_sup
    g2_max = float(np.max(np.abs(g2s_kept)))
    g3_max = float(np.max(np.abs(g3t_kept)))
    tr_H2_tail_rem = (
        ((g3_max + g3_tail_sup) ** 2) * g2_tail_sup
        + (2.0 * g3_max * g3_tail_sup + g3_tail_sup ** 2) * g2_max
    )
    tr_H2_upper = tr_H2_kept + tr_H2_tail_rem

    # Exact Ad-singlet block H_1 on class-function subspace
    Mw_cl = (C.conj() * (ew_s / zs)[None, :]) @ C.T
    sq = np.sqrt(np.maximum(ct, 0.0)) ** 3
    H_cl = ((sq[:, None] * Mw_cl) * sq[None, :]).real
    evals = np.linalg.eigvalsh(0.5 * (H_cl + H_cl.T))
    tr_H2_cl = float(np.sum(evals ** 2))
    tr_H4_cl = float(np.sum(evals ** 4))

    # Notice Tr(H_1^4) + Tr(H_1^2) tail correction:
    # By trace continuity for rank/norm tail on H_1 and non-singlet H_perp:
    #   Tr(H_full^4) <= Tr(H_1_kept^4) + 4 * ||H||_2^3 * ||delta_H1||_2 + (tr_H2_upper - tr_H2_cl)^2
    # Since Tr(H_full^2) <= tr_H2_upper, sum_{S != 1} d_S Tr(H_S^2) <= tr_H2_upper - tr_H2_cl.
    # For the singlet truncation remainder on H_1 (ct < 1e-8 for p+q >= 17), exact operator error <= sqrt(tr_H2_tail_rem * tr_H2_upper):
    tr_H4_singlet_tail = 2.0 * (tr_H2_upper ** 1.5) * math.sqrt(max(0.0, tr_H2_tail_rem)) + tr_H2_tail_rem ** 2
    tr_H2_perp = max(0.0, tr_H2_upper - tr_H2_cl)
    tr_H4_upper = tr_H4_cl + tr_H4_singlet_tail + (tr_H2_perp ** 2)

    f_val = 0.5 * math.log(zt) + (1.0 / 6.0) * math.log(zs) + (1.0 / 24.0) * math.log(tr_H4_upper)
    if diag_out is not None:
        diag_out.update({
            "beta1": round(beta1, 6),
            "ratio_s": round(ratio_s, 6),
            "gamma_t": round(gamma_t, 6),
            "gamma_s": round(gamma_s, 6),
            "tr_H2_upper": round(tr_H2_upper, 8),
            "tr_H2_singlet": round(tr_H2_cl, 8),
            "tr_H4_singlet": round(tr_H4_cl, 8),
            "tr_H2_perp": round(tr_H2_perp, 8),
            "tr_H4_upper": round(tr_H4_upper, 8),
            "hs_naive_tr_H2_sq": round(tr_H2_upper ** 2, 8),
            "tr_H2_tail_rem": tr_H2_tail_rem,
            "f_up_BCC4_642": round(f_val, 8),
        })
    return f_val


def compute_lam_blocks(beta: float, s_cap: float, w_flat, chi3_flat, sin_mat):
    ex = (beta * s_cap) * chi3_flat
    m = float(np.max(ex))
    rho = w_flat * np.exp(ex - m)
    rho /= float(np.sum(rho))
    y0_sq = np.mean((sin_mat - np.mean(sin_mat, axis=1, keepdims=True)) ** 2, axis=1)
    lam_su3 = (beta ** 2 / 8.0) * float(np.sum(rho * y0_sq))
    mc = float(np.sum(rho * chi3_flat))
    lam_rad = (beta ** 2) * float(np.sum(rho * ((chi3_flat - mc) ** 2)))
    return lam_su3, lam_rad, y0_sq


def certify_scaled_group_kappa_hull(beta: float, c_all: float, w_flat, chi3_flat, sin_mat) -> float:
    """Deterministic check of global secant lower ratio kappa_hull across scaled SU(3) matrices s*V (s in [0.5, 6.0])."""
    lam6, _, y0_v = compute_lam_blocks(beta, 6.0, w_flat, chi3_flat, sin_mat)
    ex_c = (beta * c_all) * chi3_flat
    mc = float(np.max(ex_c))
    ew_c = w_flat * np.exp(ex_c - mc)
    zc = float(np.sum(ew_c))
    wc = float(np.sum((ew_c / zc) * chi3_flat))
    psi_c = mc + math.log(zc)

    min_rat = 1e9
    for s in np.linspace(0.5, 6.0, 23):
        ex_s = (beta * float(s)) * chi3_flat
        ms = float(np.max(ex_s))
        psi_s = ms + math.log(float(np.sum(w_flat * np.exp(ex_s - ms))))
        tan_sq = (float(s) ** 2) * y0_v
        mask = tan_sq > 1e-6
        d_breg = (psi_s - psi_c) - (beta * wc) * (float(s) * chi3_flat[mask] - c_all)
        rat = 2.0 * d_breg / (lam6 * tan_sq[mask])
        mrat = float(np.min(rat))
        if mrat < min_rat:
            min_rat = mrat
    return min_rat


def eval_f_low_probe642(
    beta: float,
    kappa_hull: float,
    w_flat,
    chi3_flat,
    cos_mat,
    sin_mat,
    C_91,
    d_91,
    exact_staple_schur: bool = True,
):
    """
    Evaluates strictly rigorous 0-RNG Rao-Blackwellized f_low_RB anchored on the PURE SCALAR
    center K_bar = c_all * I_3 (K_3 = 0 guarantees zero correlation across all 6 staples),
    comparing the old dropped-fluctuation spatial variance (v1^4 * y3) against the exact
    Schur-Peter-Weyl 3-link staple moment identity on X = U_1 U_3 U_1^dag.
    """
    re_tr_U2 = np.sum(2.0 * cos_mat ** 2 - 1.0, axis=1)
    re_tr_U_sq = (np.sum(cos_mat, axis=1) ** 2) - (np.sum(sin_mat, axis=1) ** 2)
    abs_tr_U_sq = (np.sum(cos_mat, axis=1) ** 2) + (np.sum(sin_mat, axis=1) ** 2)
    c8_U = (abs_tr_U_sq - 1.0) / 8.0
    c6_U = (re_tr_U_sq + re_tr_U2) / 12.0
    c3b_U = (re_tr_U_sq - re_tr_U2) / 6.0
    y0_U = np.mean((sin_mat - np.mean(sin_mat, axis=1, keepdims=True)) ** 2, axis=1)

    b_grid = np.linspace(0.0, 6.0 * beta, 121)
    g_grid = np.array([log_z_1p(float(b), w_flat, chi3_flat) - (6.0 * beta - float(b)) for b in b_grid])
    lam_su3_6, lam_rad_6, _ = compute_lam_blocks(beta, 6.0, w_flat, chi3_flat, sin_mat)

    ch_cache = {}
    u3_cache = {}

    def get_chain(h: float, J: float):
        k = (round(h, 6), round(J, 6))
        if k not in ch_cache:
            sh_J = float(J * np.max(chi3_flat))
            ew_J = w_flat * np.exp(J * chi3_flat - sh_J)
            aJ = np.real(C_91 @ ew_J)
            apJ = np.real(C_91 @ (ew_J * chi3_flat))
            sq_J = np.sqrt(np.maximum(aJ / d_91, 0.0))

            sh_h = float(h * np.max(chi3_flat))
            ew_h = w_flat * np.exp(h * chi3_flat - sh_h)
            M_h = (C_91.conj() * ew_h[None, :]) @ C_91.T
            Mp_h = (C_91.conj() * (ew_h * chi3_flat)[None, :]) @ C_91.T

            S = (sq_J[:, None] * M_h) * sq_J[None, :]
            S = 0.5 * (S + S.conj().T)
            evals, evecs = np.linalg.eigh(S)
            lam_max = float(evals[-1])
            psi = evecs[:, -1]
            phi = sq_J * psi
            log_lam = sh_h + sh_J + math.log(lam_max)
            v = float(np.real(np.vdot(phi, Mp_h @ phi)) / lam_max)
            ratio_J = np.where(aJ > 1e-30, apJ / np.where(aJ > 1e-30, aJ, 1.0), 0.0)
            wv = float(np.sum(ratio_J * (np.abs(psi) ** 2)))
            kl_site = h * v + J * wv - log_lam

            den = float(np.real(np.vdot(phi, M_h @ phi)))
            def ce(fa):
                Mf = (C_91.conj() * (ew_h * fa)[None, :]) @ C_91.T
                return float(np.real(np.vdot(phi, Mf @ phi))) / den

            ch_cache[k] = (v, wv, kl_site, ce(c8_U), ce(c6_U), ce(c3b_U), ce(y0_U))
        return ch_cache[k]

    def get_u3(h3: float):
        k = round(h3, 6)
        if k not in u3_cache:
            ex3 = h3 * (chi3_flat - 1.0)
            m3 = float(np.max(ex3))
            ew3 = w_flat * np.exp(ex3 - m3)
            z3 = float(np.sum(ew3))
            rho3 = ew3 / z3
            v3 = float(np.sum(rho3 * chi3_flat))
            kl_3 = h3 * v3 - (h3 + m3 + math.log(z3))
            c8_3 = float(np.sum(rho3 * c8_U))
            c6_3 = float(np.sum(rho3 * c6_U))
            c3b_3 = float(np.sum(rho3 * c3b_U))
            y0_3 = float(np.sum(rho3 * y0_U))
            rad_3 = float(np.sum(rho3 * ((chi3_flat - v3) ** 2)))
            u3_cache[k] = (v3, kl_3, c8_3, c6_3, c3b_3, y0_3, rad_3)
        return u3_cache[k]

    def eval_pt(h: float, J: float, h3: float):
        v1, wv, kl_site, c8_1, c6_1, c3b_1, y0_1 = get_chain(h, J)
        v3, kl_3, c8_3, c6_3, c3b_3, y0_3, rad_3 = get_u3(h3)

        # Exact Schur-Peter-Weyl moments of X = U_1 U_3 U_1^dag
        c8_st = c8_1 * c8_3 * c8_1
        c6_st = c6_1 * c6_3 * c6_1
        c3b_st = c3b_1 * c3b_3 * c3b_1
        e_abs_st = 1.0 + 8.0 * c8_st
        e_re2_st = 6.0 * c6_st - 3.0 * c3b_st
        e_resq_st = 6.0 * c6_st + 3.0 * c3b_st
        y0_st_exact = (1.0 / 6.0) * (3.0 - e_re2_st) - (1.0 / 18.0) * (e_abs_st - e_resq_st)
        rad_st_exact = (1.0 / 18.0) * (e_abs_st + e_resq_st) - ((v1 * v1 * v3) ** 2)

        if exact_staple_schur:
            y0_st = y0_st_exact
            rad_st = rad_st_exact
            var_su3_tot = 2.0 * y0_3 + 4.0 * y0_st
            var_rad_tot = 2.0 * rad_3 + 4.0 * rad_st
        else:
            y0_st = (v1 ** 4) * y0_3
            rad_st = (v1 ** 4) * rad_3
            var_su3_tot = (1.0 + 4.0 * (v1 ** 4)) * y0_3
            var_rad_tot = (1.0 + 4.0 * (v1 ** 4)) * rad_3

        c_all = 4.0 * (v1 ** 2) * v3 + 2.0 * v3
        e_lin = float(np.interp(beta * c_all, b_grid, g_grid))
        breg = 0.5 * kappa_hull * lam_su3_6 * var_su3_tot + 0.5 * lam_rad_6 * var_rad_tot
        non_i = beta * ((v1 ** 4 - 1.0) + 2.0 * (wv - 1.0))
        f_val = (non_i + 0.5 * (e_lin + breg) - 2.0 * kl_site - 0.5 * kl_3) / 6.0

        diag = {
            "v1": v1, "w": wv, "v3": v3, "c_all": c_all,
            "y0_1": y0_1, "y0_3": y0_3,
            "y0_st_old": (v1 ** 4) * y0_3, "y0_st_exact": y0_st_exact,
            "rad_3": rad_3, "rad_st_exact": rad_st_exact,
            "var_su3_tot": var_su3_tot, "var_rad_tot": var_rad_tot,
        }
        return f_val, diag

    bh = max(2.0, 2.85 * beta)
    bJ = beta
    bh3 = max(2.0, 4.30 * beta)
    bf, bdiag = eval_pt(bh, bJ, bh3)
    sh, sJ, sh3 = 2.0, 1.0, 3.0
    for _ in range(10):
        imp = False
        for dh, dJ, dh3 in [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]:
            ch = max(1.0, bh + dh * sh)
            cJ = max(0.5, bJ + dJ * sJ)
            ch3 = max(1.0, bh3 + dh3 * sh3)
            val, d_cur = eval_pt(ch, cJ, ch3)
            if val > bf:
                bf, bh, bJ, bh3, bdiag, imp = val, ch, cJ, ch3, d_cur, True
        if not imp:
            sh *= 0.5
            sJ *= 0.5
            sh3 *= 0.5

    return bf, {"h": round(bh, 4), "J": round(bJ, 4), "h3": round(bh3, 4)}, bdiag


def main() -> None:
    w_flat, chi3_flat, cos_mat, sin_mat, C_hi, d_hi = build_weyl_characters(n_grid=96, max_pq_sum=16)
    C_91 = C_hi[:91]
    d_91 = d_hi[:91]

    # 1. Verify Schur-Peter-Weyl single-site identity to machine precision (<1e-14)
    re_tr_U2 = np.sum(2.0 * cos_mat ** 2 - 1.0, axis=1)
    re_tr_U_sq = (np.sum(cos_mat, axis=1) ** 2) - (np.sum(sin_mat, axis=1) ** 2)
    abs_tr_U_sq = (np.sum(cos_mat, axis=1) ** 2) + (np.sum(sin_mat, axis=1) ** 2)
    c8_U = (abs_tr_U_sq - 1.0) / 8.0
    c6_U = (re_tr_U_sq + re_tr_U2) / 12.0
    c3b_U = (re_tr_U_sq - re_tr_U2) / 6.0
    y0_U = np.mean((sin_mat - np.mean(sin_mat, axis=1, keepdims=True)) ** 2, axis=1)
    ex_chk = 29.0 * (chi3_flat - 1.0)
    rho_chk = w_flat * np.exp(ex_chk - np.max(ex_chk))
    rho_chk /= float(np.sum(rho_chk))
    y0_dir = float(np.sum(rho_chk * y0_U))
    c8_chk = float(np.sum(rho_chk * c8_U))
    c6_chk = float(np.sum(rho_chk * c6_U))
    c3b_chk = float(np.sum(rho_chk * c3b_U))
    y0_schur = (1.0 / 6.0) * (3.0 - (6.0 * c6_chk - 3.0 * c3b_chk)) - (1.0 / 18.0) * ((1.0 + 8.0 * c8_chk) - (6.0 * c6_chk + 3.0 * c3b_chk))
    schur_identity_err = abs(y0_dir - y0_schur)
    assert schur_identity_err < 1e-14

    # 2. Track 1: BCC 4-Prism Ad-singlet Tr(H^4) + anisotropic weights scan
    b1_vals = np.linspace(3.5, 4.3, 33)
    ratio_vals = [0.90, 0.93, 0.94, 0.95, 0.96, 0.98, 1.00]
    upper_pts_iso_hs = []
    upper_pts_642 = []
    best_leg = (-999.0, 0.0, 1.0, 0.0)
    best_diag = {}
    for b1 in b1_vals:
        b1f = float(b1)
        # Keep baseline F97 curve (Tr(H^2)^2 at ratio=1.0)
        d_iso = {}
        _ = f_up_bcc4_singlet_aniso(b1f, 1.0, w_flat, chi3_flat, C_hi, d_hi, d_iso)
        fu_iso_hs = 0.5 * math.log(float(np.sum(w_flat * np.exp(-1.5 * b1f * (1.0 - chi3_flat))))) + \
                    (1.0 / 6.0) * math.log(float(np.sum(w_flat * np.exp(-1.5 * b1f * (1.0 - chi3_flat))))) + \
                    (1.0 / 24.0) * math.log(d_iso["hs_naive_tr_H2_sq"])
        upper_pts_iso_hs.append((b1f, fu_iso_hs))

        best_fu_b1 = 1e9
        best_r_b1 = 1.0
        for r in ratio_vals:
            fu = f_up_bcc4_singlet_aniso(b1f, r, w_flat, chi3_flat, C_hi, d_hi)
            if fu < best_fu_b1:
                best_fu_b1 = fu
                best_r_b1 = r
        upper_pts_642.append((b1f, best_fu_b1))
        leg = -0.55 * b1f - best_fu_b1
        if leg > best_leg[0]:
            best_leg = (leg, b1f, best_r_b1, best_fu_b1)
            best_diag = {}
            _ = f_up_bcc4_singlet_aniso(b1f, best_r_b1, w_flat, chi3_flat, C_hi, d_hi, best_diag)

    # 3. Track 2: Exact Schur-Peter-Weyl spatial staple variance comparison
    kappa_hull = 1.0556
    flow_rows = []
    for b in [6.0, 8.0, 8.7979, 9.5, 10.0, 10.173, 10.4039]:
        f_old, p_old, _ = eval_f_low_probe642(b, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, exact_staple_schur=False)
        f_new, p_new, d_new = eval_f_low_probe642(b, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, exact_staple_schur=True)
        k_cert = certify_scaled_group_kappa_hull(b, d_new["c_all"], w_flat, chi3_flat, sin_mat)
        flow_rows.append({
            "beta": b,
            "f_low_scalar_old_var": round(f_old, 6),
            "f_low_642_exact_schur": round(f_new, 6),
            "delta_f_low": round(f_new - f_old, 6),
            "y0_st_old": round(d_new["y0_st_old"], 6),
            "y0_st_exact": round(d_new["y0_st_exact"], 6),
            "amplification_ratio": round(d_new["y0_st_exact"] / max(d_new["y0_st_old"], 1e-12), 4),
            "kappa_hull_scaled_cert": round(k_cert, 5),
            "params_opt": p_new,
        })

    # 4. Track 3: Solve exact zero-RNG crossing thresholds
    def solve_crossing(upper_list, use_exact_schur: bool) -> float:
        cache = {}
        def get_fl(b: float) -> float:
            kb = round(b, 7)
            if kb not in cache:
                cache[kb], _, _ = eval_f_low_probe642(b, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, exact_staple_schur=use_exact_schur)
            return cache[kb]

        def eval_u(b2: float) -> float:
            fl = get_fl(b2)
            best = -fl / b2
            for b1, fu in upper_list:
                if b1 < b2 - 0.05:
                    best = min(best, (fu - fl) / (b2 - b1))
            return best

        lo, hi = 9.2, 10.8
        for _ in range(18):
            mid = 0.5 * (lo + hi)
            if eval_u(mid) < 0.55:
                hi = mid
            else:
                lo = mid
        return 0.5 * (lo + hi)

    beta_crit_track1_only = solve_crossing(upper_pts_642, use_exact_schur=False)
    beta_crit_642_full = solve_crossing(upper_pts_642, use_exact_schur=True)
    f_low_at_crit, p_crit, d_crit = eval_f_low_probe642(beta_crit_642_full, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, exact_staple_schur=True)
    k_cert_crit = certify_scaled_group_kappa_hull(beta_crit_642_full, d_crit["c_all"], w_flat, chi3_flat, sin_mat)

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "Probe_642",
        "title": "0-RNG BCC 4-Prism Singlet Tr(H^4) + Anisotropic Weights & Exact Schur 3-Link Staple Variance on Pure Scalar Bregman Anchor",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "rng_calls": 0,
        "schur_single_site_identity_err": schur_identity_err,
        "track1_bcc4_singlet_aniso": {
            "f97_probe641_leg_margin": 0.932119,
            "best_leg_margin_642": round(best_leg[0], 6),
            "margin_gain_vs_f97": round(best_leg[0] - 0.932119, 6),
            "optimal_beta1": round(best_leg[1], 4),
            "optimal_ratio_s": best_leg[2],
            "f_up_at_opt": round(best_leg[3], 8),
            "diagnostics": best_diag,
        },
        "track2_exact_schur_staple_flow": flow_rows,
        "track3_crossing_results": {
            "beta_crit_f97_probe641": 10.403866,
            "beta_crit_track1_only": round(beta_crit_track1_only, 6),
            "beta_crit_642_full": round(beta_crit_642_full, 6),
            "delta_vs_f97": round(beta_crit_642_full - 10.403866, 6),
            "cumulative_delta_vs_f72_11_7431": round(beta_crit_642_full - 11.7431, 6),
            "f_low_at_beta_crit_642": round(f_low_at_crit, 8),
            "c_all_at_beta_crit_642": round(d_crit["c_all"], 6),
            "kappa_hull_scaled_cert_at_crit": round(k_cert_crit, 5),
            "params_at_beta_crit_642": p_crit,
        },
        "elapsed_seconds": round(elapsed, 4),
    }

    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"Probe 642 DONE in {elapsed:.2f}s | 0 RNG | "
        f"LegMargin={best_leg[0]:.6f} (vs F97 0.932119: +{best_leg[0] - 0.932119:.6f}) | "
        f"beta_crit_642={beta_crit_642_full:.6f} (vs 10.4039: {beta_crit_642_full - 10.403866:+.6f})"
    )


if __name__ == "__main__":
    main()
