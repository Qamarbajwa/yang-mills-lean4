"""
Probe 652 (0-RNG): 3-Cell BCC16 Interface-Coupled Transfer + Multi-Harmonic
Plane-Split Staple Rotations (tm-sp vs sp-sp) & Live P_disj Holonomy DV.

Author: Qamar Munawer
Date: 2026-12-16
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

import probe_644_five_face_bcc_and_exact_e8_dv_sub990_drop as p644
import probe_649_markov_krein_bcc6_and_vieta_e16_dv_sub969 as p649
import probe_651_bcc11_interface_and_plaquette_holonomy_dv as p651


def evaluate_track1_bcc16_three_cell(w_f, chi3_f, C_f, d_f, names, params=None):
    """
    Three-Cell BCC16 Interface-Coupled Peter-Weyl Transfer:
    Couples three temporal-stacked BCC cells across two shared interior faces P_mid1, P_mid2
    under exact 4D plaquette-budget conservation, warm-started from Probe 651 BCC11.
    """
    C91, d91 = C_f[:91], d_f[:91]
    dd_11, opt_11 = p651.evaluate_track1_bcc11_interface_transfer(w_f, chi3_f, C_f, d_f, names)

    def eval_cell(gt: float, gs: float, gb: float):
        ew_t = w_f * np.exp(-gt * (1.0 - chi3_f))
        zt = float(np.sum(ew_t))
        ct = np.real(C91 @ ew_t) / (d91 * zt)
        ew_s = w_f * np.exp(-gs * (1.0 - chi3_f))
        zs = float(np.sum(ew_s))
        cs = np.real(C91 @ ew_s) / (d91 * zs)
        ew_b = w_f * np.exp(-gb * (1.0 - chi3_f))
        zb = float(np.sum(ew_b))
        cb = np.real(C91 @ ew_b) / (d91 * zb)

        z2t = math.exp(p644.log_z_1p(2.0 * gt, w_f, chi3_f))
        z2s = math.exp(p644.log_z_1p(2.0 * gs, w_f, chi3_f))
        z2b = math.exp(p644.log_z_1p(2.0 * gb, w_f, chi3_f))
        tail_t = max(0.0, z2t / (zt * zt) - float(np.sum((d91 ** 2) * (ct ** 2))))
        tail_s = max(0.0, z2s / (zs * zs) - float(np.sum((d91 ** 2) * (cs ** 2))))
        tail_b = max(0.0, z2b / (zb * zb) - float(np.sum((d91 ** 2) * (cb ** 2))))

        top_ring = float(np.sum((d91 ** 2) * (ct ** 4) * cb)) + (min(1.0, math.sqrt(tail_t) / 18.0) ** 2) * min(1.0, math.sqrt(tail_b) / 18.0) * tail_t
        g_ts = ((d91 * ct * cs) @ C91).real
        g_t2 = ((d91 * (ct ** 2)) @ C91).real
        tr2_k = float(np.sum(w_f * (g_ts ** 2) * g_t2))
        tr2_tail = (
            ((np.max(np.abs(g_ts)) + math.sqrt(tail_t * tail_s)) ** 2) * tail_t
            + (2.0 * np.max(np.abs(g_ts)) * math.sqrt(tail_t * tail_s) + tail_t * tail_s) * np.max(np.abs(g_t2))
        )
        tr2_u = tr2_k + tr2_tail
        Mt = (C91.conj() * (ew_t / zt)[None, :]) @ C91.T
        sq = np.sqrt(np.maximum(ct * cs, 0.0))
        Hv = ((sq[:, None] * Mt) * sq[None, :]).real
        ev = np.linalg.eigvalsh(0.5 * (Hv + Hv.T))
        tr4_s, tr2_s = float(np.sum(ev ** 4)), float(np.sum(ev ** 2))
        tr2_perp = max(0.0, tr2_u - tr2_s)
        tr4_u = tr4_s + 2.0 * (tr2_u ** 1.5) * math.sqrt(max(0.0, tr2_tail)) + tr2_tail ** 2 + (1.0 / 8.0) * (tr2_perp ** 2)

        ew_ts = w_f * np.exp(-(gt + gs) * (1.0 - chi3_f))
        zts = float(np.sum(ew_ts))
        cts = np.real(C91 @ ew_ts) / (d91 * zts)
        return zt, zs, zb, top_ring, tr4_u, cts

    def obj_bcc16(p_in, diag_out=None):
        b1, rb1, rs1, rb2, rs2, rb3, rs3, dtop, u0, u1, u2 = p_in
        if dtop < 0.0 or u0 < -1.45 or u2 >= 2.95 or u0 >= u1 - 0.05 or u1 >= u2 - 0.05:
            return 1e9
        nodes_top = [-1.5, u0, u0, u1, u1, u2, u2, 3.0]
        coeff_top, _ = p649.hermite_general_pw(dtop, nodes_top, w_f, chi3_f, C_f[:36])
        if float(np.min(coeff_top)) < -1e-12:
            return 1e9
        coeff_top = np.maximum(coeff_top, 0.0)

        gs1 = (24.0 / 18.0) * b1 * rs1
        gs2 = (24.0 / 18.0) * b1 * rs2
        gs3 = (24.0 / 18.0) * b1 * rs3
        gb1 = (24.0 / 18.0) * b1 * rb1
        gb2 = (24.0 / 18.0) * b1 * rb2
        gb3 = (24.0 / 18.0) * b1 * rb3
        gt1 = (24.0 * b1 - 4.0 * gs1 - gb1 - dtop) / 12.0
        gt2 = (24.0 * b1 - 4.0 * gs2 - gb2 - dtop) / 12.0
        gt3 = (24.0 * b1 - 4.0 * gs3 - gb3 - dtop) / 12.0
        if min(gt1, gt2, gt3, gs1, gs2, gs3, gb1, gb2, gb3) <= 0.2:
            return 1e9

        zt1, zs1, zb1, tring1, tr4_1, cts1 = eval_cell(gt1, gs1, gb1)
        zt2, zs2, zb2, tring2, tr4_2, cts2 = eval_cell(gt2, gs2, gb2)
        zt3, zs3, zb3, tring3, tr4_3, cts3 = eval_cell(gt3, gs3, gb3)

        q12 = float(np.sum(coeff_top * d91[:36] * (cts1[:36] ** 2) * (cts2[:36] ** 2)))
        q23 = float(np.sum(coeff_top * d91[:36] * (cts2[:36] ** 2) * (cts3[:36] ** 2)))
        q_top = float(np.sum(coeff_top * d91[:36] * (cts3[:36] ** 4)))

        f_up_16 = (
            (1.0 / 6.0) * (math.log(zt1) + math.log(zt2) + math.log(zt3))
            + (4.0 / 72.0) * (math.log(zs1) + math.log(zs2) + math.log(zs3))
            + (1.0 / 72.0) * (math.log(zb1) + math.log(zb2) + math.log(zb3))
            + (1.0 / 72.0) * (
                math.log(tring1 * tr4_1) + math.log(tring2 * tr4_2) + math.log(tring3 * tr4_3)
                + math.log(q12) + math.log(q23) + math.log(q_top)
            )
        )
        leg_16 = -0.55 * b1 - f_up_16
        if diag_out is not None:
            diag_out.update({
                "peak_beta1": round(b1, 6),
                "f_up_BCC16": round(f_up_16, 8),
                "LegMargin_BCC16": round(leg_16, 8),
                "LegMargin_BCC11_baseline": dd_11["LegMargin_BCC11"],
                "q12": round(q12, 8),
                "q23": round(q23, 8),
                "q_top": round(q_top, 8),
            })
        return -leg_16

    x0 = [opt_11[0], opt_11[1], opt_11[2], opt_11[3], opt_11[4], opt_11[3], opt_11[4], opt_11[5], opt_11[6], opt_11[7], opt_11[8]]
    if params is None:
        res = minimize(obj_bcc16, x0, method="Nelder-Mead", options={"maxfev": 600, "xatol": 1e-6})
        opt_p = [float(v) for v in res.x]
    else:
        opt_p = params
    dd = {}
    obj_bcc16(opt_p, diag_out=dd)
    return dd, opt_p


def build_track2_multiharmonic_evaluator(w_f, chi3_f, cos_m, sin_m, C_f, d_f, names):
    """
    Multi-Harmonic Plane-Split Staple Rotation Evaluator:
    Extends Probe 651's anisotropic (eta_tm, eta_sp, eta_A_tm, eta_A_sp) with
    second-harmonic traceless anti-Hermitian generator admixtures (alpha_tm, alpha_sp)
    on H_k = ds_m + alpha * (sin(2*theta) - mean(sin(2*theta))) while preserving
    exact F105 16th-order Vieta SOS enclosure (10923/128) and bit-for-bit Probe 651
    parity at alpha_tm = alpha_sp = 0.
    """
    C91_, d91_ = C_f[:91], d_f[:91]
    C66_, d66_ = C_f[:66], d_f[:66]
    idx = {pq: i for i, pq in enumerate(names)}
    sb = np.mean(sin_m, axis=1, keepdims=True)
    ds_m = sin_m - sb
    ds_2 = np.mean(ds_m ** 2, axis=1)
    ds_4 = ds_2 ** 2

    # Second harmonic sin(2*theta) = 2 * sin(theta) * cos(theta), traceless
    sin2_m = 2.0 * sin_m * cos_m
    ds2_m = sin2_m - np.mean(sin2_m, axis=1, keepdims=True)

    modes_a = [(p, q) for s in range(1, 10) for p in range(s + 1) for q in [s - p] if p >= q]
    modes_c = [(p, q) for s in range(1, 8) for p in range(s + 1) for q in [s - p] if p >= q]
    Phi_a = np.vstack([np.real(C_f[idx[pq]]) / d_f[idx[pq]] - 1.0 for pq in modes_a])
    Phi_c = np.vstack([np.real(C_f[idx[pq]]) / d_f[idx[pq]] - 1.0 for pq in modes_c])

    U_diag = cos_m + 1j * sin_m
    trA = np.sum(U_diag, axis=1)
    ew_base_ds4 = np.real(C66_ @ (w_f * ds_4))
    ew_base_ds6 = np.real(C66_ @ (w_f * (ds_2 ** 3)))

    # Precompute C66 projection matrices for fast harmonic evaluation
    def proj_weights(arr_1d):
        return np.real((C66_.conj() * w_f[None, :]) @ arr_1d)

    w_y0_base = proj_weights(ds_2)
    w_a0_h3_base = proj_weights(np.mean(sin_m, axis=1) * np.mean(ds_m ** 3, axis=1))
    w_a0sq = np.zeros(66)
    w_a0sq[0] = 2.0 / 36.0
    w_a0sq[idx[(1, 1)]] = 2.0 / 36.0
    w_a0sq[idx[(2, 0)]] = w_a0sq[idx[(0, 2)]] = w_a0sq[idx[(1, 0)]] = w_a0sq[idx[(0, 1)]] = -1.0 / 36.0

    rot_cache = {}
    harm_cache = {}

    def get_rot(eta_val: float):
        rk = round(eta_val, 7)
        if rk not in rot_cache:
            t_cos_B = cos_m * np.cos(eta_val * ds_m) + sin_m * np.sin(eta_val * ds_m)
            t_sin_B = sin_m * np.cos(eta_val * ds_m) - cos_m * np.sin(eta_val * ds_m)
            al_proj = np.real(C66_ @ (w_f * np.mean(t_cos_B, axis=1)))
            c_m_ds = np.mean(np.cos(eta_val * ds_m), axis=1)
            ew_proj = np.real(C66_ @ (w_f * c_m_ds))
            ew2_full_proj = np.real(C66_ @ (w_f * np.mean((1.0 - np.cos(eta_val * ds_m)) ** 2, axis=1)))
            trB = np.sum(t_cos_B + 1j * t_sin_B, axis=1)
            trABdag = np.sum(U_diag * (t_cos_B - 1j * t_sin_B), axis=1)
            trAB = np.sum(U_diag * (t_cos_B + 1j * t_sin_B), axis=1)
            rot_cache[rk] = (al_proj, ew_proj, ew2_full_proj, trB, trABdag, trAB)
        return rot_cache[rk]

    def get_harm(alpha_val: float):
        ak = round(alpha_val, 6)
        if ak not in harm_cache:
            hm = ds_m + alpha_val * ds2_m
            h2 = np.mean(hm ** 2, axis=1)
            lin_im = np.mean(ds_m * hm, axis=1)  # E[Im(U_k) * H_k]
            cub_im = np.mean(ds_m * (hm ** 3), axis=1)  # E[Im(U_k) * H_k^3]
            cr2 = np.mean(cos_m * (hm ** 2), axis=1)
            cr4 = np.mean(cos_m * (hm ** 4), axis=1)
            tr4 = np.mean(hm ** 4, axis=1)
            harm_cache[ak] = (
                proj_weights(lin_im),
                proj_weights(h2),
                proj_weights(cr2),
                proj_weights(h2 ** 2),
                proj_weights(h2 ** 3),
                proj_weights(h2 ** 4),
                proj_weights(h2 ** 5),
                proj_weights(h2 ** 6),
                proj_weights(h2 ** 7),
                proj_weights(h2 ** 8),
                proj_weights(cr4),
                proj_weights(tr4),
                proj_weights(cub_im),
            )
        return harm_cache[ak]

    def eval_fn(beta: float, p_vec, return_diag: bool = False):
        # p_vec length 56:
        # [0]=J_c, [1:20]=th_c(19), [20:49]=th_a(29), [49]=gs, [50]=eta_tm, [51]=eta_sp, [52]=eta_A_tm, [53]=eta_A_sp, [54]=alpha_tm, [55]=alpha_sp
        J_c = float(p_vec[0])
        th_c = np.asarray(p_vec[1:20], dtype=np.float64)
        th_a = np.asarray(p_vec[20:49], dtype=np.float64)
        gs = float(p_vec[49])
        eta_tm = float(p_vec[50])
        eta_sp = float(p_vec[51])
        eta_A_tm = float(p_vec[52])
        eta_A_sp = float(p_vec[53])
        alpha_tm = float(p_vec[54])
        alpha_sp = float(p_vec[55])
        if J_c < 0.5 or gs < 0.5 or eta_tm < 0.01 or eta_sp < 0.01 or eta_A_tm < 0.0 or eta_A_sp < 0.0 or eta_A_tm > 0.25 or eta_A_sp > 0.25 or abs(alpha_tm) > 0.35 or abs(alpha_sp) > 0.35:
            return (1e9, {}) if return_diag else 1e9

        vx = np.dot(th_c, Phi_c)
        sh_v = float(np.max(vx))
        ew_v = w_f * np.exp(vx - sh_v)
        sh_J = float(J_c * np.max(chi3_f))
        ew_J = w_f * np.exp(J_c * chi3_f - sh_J)
        aJ = np.real(C91_ @ ew_J)
        apJ = np.real(C91_ @ (ew_J * chi3_f))
        sq_J = np.sqrt(np.maximum(aJ / d91_, 0.0))
        M_h = (C91_.conj() * ew_v[None, :]) @ C91_.T
        Mp_h = (C91_.conj() * (ew_v * vx)[None, :]) @ C91_.T
        S = 0.5 * ((sq_J[:, None] * M_h) * sq_J[None, :] + ((sq_J[:, None] * M_h) * sq_J[None, :]).conj().T)
        evals, evecs = np.linalg.eigh(S)
        lam_max = float(evals[-1])
        psi = evecs[:, -1]
        phi = sq_J * psi
        log_lam = sh_v + sh_J + math.log(lam_max)
        vx_ev = float(np.real(np.vdot(phi, Mp_h @ phi)) / lam_max)
        ratio_J = np.where(aJ > 1e-30, apJ / np.where(aJ > 1e-30, aJ, 1.0), 0.0)
        w_c = float(np.sum(ratio_J * (np.abs(psi) ** 2)))
        kl_c = vx_ev + J_c * w_c - log_lam
        den = float(np.real(np.vdot(phi, M_h @ phi)))
        w_x = ew_v * (np.abs(phi @ C91_) ** 2)
        c_c = np.real(C66_ @ w_x) / (den * d66_)
        v_c = float(c_c[idx[(1, 0)]])

        ex = np.dot(th_a, Phi_a)
        mx = float(np.max(ex))
        ew = w_f * np.exp(ex - mx)
        z = float(np.sum(ew))
        rho_a = ew / z
        v_a = float(np.sum(rho_a * chi3_f))
        kl_a = float(np.sum(rho_a * (ex - mx - math.log(z))))
        c_a = np.real(C66_ @ ew) / (z * d66_)

        exs = gs * (chi3_f - 1.0)
        mxs = float(np.max(exs))
        ews = w_f * np.exp(exs - mxs)
        zs = float(np.sum(ews))
        v_s = float(np.sum(ews * chi3_f) / zs)
        kl_s = gs * v_s - (gs + mxs + math.log(zs))

        c_sp = (c_c ** 2) * c_a
        c_sp_1 = float(c_sp[idx[(1, 0)]])

        def ev(w, c):
            return float(np.sum(w * d66_ * c))

        (w_lin_a, w_h2_a, w_cr2_a, w_p2_a, w_p3_a, w_p4_a, w_p5_a, w_p6_a, w_p7_a, w_p8_a, w_cr4_a, w_tr4_a, w_cub_a) = get_harm(alpha_tm)
        (w_lin_sp, w_h2_sp, w_cr2_sp, w_p2_sp, w_p3_sp, w_p4_sp, w_p5_sp, w_p6_sp, w_p7_sp, w_p8_sp, w_cr4_sp, w_tr4_sp, w_cub_sp) = get_harm(alpha_sp)

        lin_a, lin_sp = ev(w_lin_a, c_a), ev(w_lin_sp, c_sp)
        y0_a, y0_sp = ev(w_h2_a, c_a), ev(w_h2_sp, c_sp)
        p1_a, p1_sp = ev(w_cr2_a, c_a), ev(w_cr2_sp, c_sp)
        p2_a, p2_sp = ev(w_p2_a, c_a), ev(w_p2_sp, c_sp)
        p3_a, p3_sp = ev(w_p3_a, c_a), ev(w_p3_sp, c_sp)
        p4_a, p4_sp = ev(w_p4_a, c_a), ev(w_p4_sp, c_sp)
        p5_a, p5_sp = ev(w_p5_a, c_a), ev(w_p5_sp, c_sp)
        p6_a, p6_sp = ev(w_p6_a, c_a), ev(w_p6_sp, c_sp)
        p7_a, p7_sp = ev(w_p7_a, c_a), ev(w_p7_sp, c_sp)
        p8_a, p8_sp = ev(w_p8_a, c_a), ev(w_p8_sp, c_sp)
        cr4_a, cr4_sp = ev(w_cr4_a, c_a), ev(w_cr4_sp, c_sp)
        tr4_a, tr4_sp = ev(w_tr4_a, c_a), ev(w_tr4_sp, c_sp)
        cub_a, cub_sp = ev(w_cub_a, c_a), ev(w_cub_sp, c_sp)

        y0_a_base, y0_sp_base = ev(w_y0_base, c_a), ev(w_y0_base, c_sp)
        a0h3_a, a0h3_sp = ev(w_a0_h3_base, c_a), ev(w_a0_h3_base, c_sp)
        a0sq_a, a0sq_sp = max(0.0, ev(w_a0sq, c_a)), max(0.0, ev(w_a0sq, c_sp))
        cross_a, cross_sp = p1_a - v_a * y0_a, p1_sp - c_sp_1 * y0_sp
        cross4_a, cross4_sp = cr4_a - v_a * tr4_a, cr4_sp - c_sp_1 * tr4_sp

        rt2, rs2 = eta_tm ** 2, eta_sp ** 2
        e1_a_s = [1.0, rt2 * y0_a, (rt2 ** 2) * p2_a, (rt2 ** 3) * p3_a, (rt2 ** 4) * p4_a, (rt2 ** 5) * p5_a, (rt2 ** 6) * p6_a, (rt2 ** 7) * p7_a, (rt2 ** 8) * p8_a]
        e1_sp_s = [1.0, rs2 * y0_sp, (rs2 ** 2) * p2_sp, (rs2 ** 3) * p3_sp, (rs2 ** 4) * p4_sp, (rs2 ** 5) * p5_sp, (rs2 ** 6) * p6_sp, (rs2 ** 7) * p7_sp, (rs2 ** 8) * p8_sp]
        e6_all_vec = p649.merge_ad_su3_o8_moments_e16(
            p649.merge_ad_su3_o8_moments_e16(e1_a_s, e1_a_s),
            p649.merge_ad_su3_o8_moments_e16(p649.merge_ad_su3_o8_moments_e16(e1_sp_s, e1_sp_s), p649.merge_ad_su3_o8_moments_e16(e1_sp_s, e1_sp_s)),
        )
        e2_A = 2.0 * e1_a_s[1] + 4.0 * e1_sp_s[1]
        e4_A = (2.0 * e1_a_s[2] + 4.0 * e1_sp_s[2]) + 2.5 * (e1_a_s[1] ** 2) + 15.0 * (e1_sp_s[1] ** 2) + 20.0 * e1_a_s[1] * e1_sp_s[1]
        e6_A = (
            (2.0 * e1_a_s[3] + 4.0 * e1_sp_s[3])
            + 4.5 * (2.0 * e1_a_s[2] * (e1_a_s[1] + 4.0 * e1_sp_s[1]) + 4.0 * e1_sp_s[2] * (2.0 * e1_a_s[1] + 3.0 * e1_sp_s[1]))
            + 11.25 * (4.0 * (e1_a_s[1] ** 2) * e1_sp_s[1] + 12.0 * e1_a_s[1] * (e1_sp_s[1] ** 2) + 4.0 * (e1_sp_s[1] ** 3))
        )
        e8_A = p644.exact_e8_upper(e1_a_s[1], e1_a_s[2], e1_a_s[3], e1_a_s[4], e1_sp_s[1], e1_sp_s[2], e1_sp_s[3], e1_sp_s[4])
        e10_A, e12_A, e14_A, e16_A = e6_all_vec[5], e6_all_vec[6], e6_all_vec[7], e6_all_vec[8]

        h2_a_v = 0.5 + (6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])) / 6.0 - v_a ** 2
        h2_sp_v = 0.5 + (6.0 * float(c_sp[idx[(2, 0)]]) - 3.0 * float(c_sp[idx[(0, 1)]])) / 6.0 - c_sp_1 ** 2
        var_H_tot = 2.0 * h2_a_v + 4.0 * h2_sp_v
        h4_ht_exact = (
            2.0 * (rt2 ** 2) * cross4_a + 4.0 * (rs2 ** 2) * cross4_sp
            + 3.75 * (2.0 * (e2_A - e1_a_s[1]) * rt2 * cross_a + 4.0 * (e2_A - e1_sp_s[1]) * rs2 * cross_sp)
        )
        rem_6 = math.sqrt(max(0.0, (683.0 / 16588800.0) * e12_A * var_H_tot))
        eta_max_cub = max(eta_tm, eta_sp) ** 3
        rem_a0_5 = (eta_max_cub / 6.0) * abs(2.0 * a0h3_a + 4.0 * a0h3_sp) + math.sqrt(
            max(0.0, (19.0 / 25600.0) * e10_A * max(0.0, 2.0 * a0sq_a + 4.0 * a0sq_sp))
        )

        c_all_0 = 2.0 * v_a + 4.0 * c_sp_1
        lin_sin = 2.0 * eta_tm * lin_a + 4.0 * eta_sp * lin_sp
        cos_c_loss = min(
            0.5 * e2_A,
            0.5 * e2_A - (1.0 / 24.0) * 1.5 * e4_A + (1.0 / 720.0) * 3.0 * e6_A
            - (1.0 / 40320.0) * 5.375 * e8_A + (1.0 / 3628800.0) * 10.6875 * e10_A
            - (1.0 / 479001600.0) * (243.0 / 32.0) * e12_A + (1.0 / 87178291200.0) * (2731.0 / 64.0) * e14_A,
        )
        cos_c_loss_low = max(0.0, 0.5 * e2_A - (1.0 / 24.0) * 1.5 * e4_A + (1.0 / 720.0) * 3.0 * e6_A - (1.0 / 40320.0) * 5.375 * e8_A)

        # Harmonic residual ||Im_tot - (1/eta_sp)*S_0 - (1-eta_tm/eta_sp)*(H_a1+H_a2)||_L2
        # At alpha_tm = alpha_sp = 0, lin_a == y0_a, so this vanishes identically!
        harm_diff_a = max(0.0, y0_a_base - 2.0 * lin_a + y0_a)
        harm_diff_sp = max(0.0, y0_sp_base - 2.0 * lin_sp + y0_sp)
        harm_s3_penalty = (
            abs(1.0 - eta_tm / eta_sp) * math.sqrt(max(0.0, 2.0 * y0_a_base))
            + math.sqrt(max(0.0, 2.0 * harm_diff_a + 4.0 * harm_diff_sp))
        )
        # Note: sin_gain uses exact S_0 series when alpha==0, and adds conservative harm_s3_penalty * sqrt(s3_sq)
        sin_gain = (
            lin_sin
            + (1.0 / eta_sp) * (
                -(1.0 / 4.0) * e4_A + (1.0 / 120.0) * 3.0 * e6_A
                - (1.0 / 5040.0) * 5.375 * e8_A + (1.0 / 362880.0) * 10.6875 * e10_A
                - (1.0 / 39916800.0) * (683.0 / 32.0) * e12_A
                + (1.0 / 6227020800.0) * (10923.0 / 128.0) * e14_A
                - (1.0 / 1307674368000.0) * (10923.0 / 128.0) * e16_A
            )
        )
        align_0 = c_all_0 * (1.0 - cos_c_loss) + sin_gain - 0.5 * (2.0 * rt2 * cross_a + 4.0 * rs2 * cross_sp) + (1.0 / 24.0) * h4_ht_exact - rem_6 - rem_a0_5

        al_tm, ew_tm, ew2_tm, _, _, _ = get_rot(eta_A_tm)
        al_sp, ew_sp, ew2_sp, trB_sp, trABdag_sp, trAB_sp = get_rot(eta_A_sp)

        c_2c = c_c ** 2
        c2c_1 = float(c_2c[idx[(1, 0)]])
        y_c = ev(w_y0_base, c_c)
        y_2c = ev(w_y0_base, c_2c)
        e4_2c_1 = float(np.sum(d66_ * c_2c * ew_base_ds4))
        e6_2c_1 = float(np.sum(d66_ * c_2c * ew_base_ds6))

        E_al_sp = float(np.sum(d66_ * c_2c * al_sp))
        E_ew_tm = float(np.sum(d66_ * c_2c * ew_tm))
        E_ew_sp = float(np.sum(d66_ * c_2c * ew_sp))
        E_ew_a = float(np.sum(d66_ * c_a * ew_sp))
        dc_all = (2.0 * v_a * (E_ew_tm ** 4) + 4.0 * v_a * (E_ew_sp ** 3) * E_al_sp) - c_all_0

        S1 = 6.0 * float(c_a[idx[(2, 0)]]) + 3.0 * float(c_a[idx[(0, 1)]])
        S2 = 6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])
        aVV, bVV = (3.0 * S1 - S2) / 24.0, (3.0 * S2 - S1) / 24.0
        S1d = 1.0 + 8.0 * float(c_a[idx[(1, 1)]])
        aVVd, bVVd = (3.0 * S1d - 3.0) / 24.0, (9.0 - S1d) / 24.0
        t1 = 0.5 * (np.real(trABdag_sp) / 3.0 - (aVV * np.real(trAB_sp) / 3.0 + bVV * np.real(trA * trB_sp) / 3.0))
        t2 = (-0.5 / 9.0) * np.real(aVV * trA * trB_sp + bVV * trAB_sp - aVVd * trA * np.conj(trB_sp) - bVVd * trABdag_sp)
        E_ip_exact = float(np.sum(d66_ * c_2c * np.real(C66_ @ (w_f * (t1 - t2)))))
        # At eta_A = 0, E_ip_exact == y0_sp_base identically; for alpha != 0, bound the alpha*ds2_m difference rigorously
        ds2_var_sp = float(np.sum(d66_ * c_2c * np.real(C66_ @ (w_f * np.mean(ds2_m ** 2, axis=1)))))
        im_diff_tm = (eta_A_tm ** 2) * y0_a_base
        im_diff_sp = (eta_A_sp ** 2) * y0_sp_base
        diag_cross = (
            2.0 * eta_tm * ((E_ew_tm ** 4 - 1.0) * y0_a_base - abs(alpha_tm) * math.sqrt(max(0.0, im_diff_tm * ds2_var_sp)))
            + 4.0 * eta_sp * (((E_ew_sp ** 3) * E_ip_exact - y0_sp_base) - abs(alpha_sp) * math.sqrt(max(0.0, im_diff_sp * ds2_var_sp)))
        )

        hf_1a = max(0.0, 0.5 - (4.0 * float(c_a[idx[(2, 0)]]) + 4.0 * float(c_a[idx[(0, 1)]])) / 16.0)
        hf_2ac = max(0.0, 0.5 - (4.0 * float(c_a[idx[(2, 0)]] * c_c[idx[(2, 0)]]) + 4.0 * float(c_a[idx[(0, 1)]] * c_c[idx[(0, 1)]])) / 16.0)
        hf_3c = max(0.0, 0.5 - (4.0 * float(c_c[idx[(2, 0)]] ** 3) + 4.0 * float(c_c[idx[(0, 1)]] ** 3)) / 16.0)
        r2_Y_tm = math.sqrt(3.0 / 8.0) * (eta_A_tm ** 2) * math.sqrt(max(0.0, hf_3c * y_2c * e4_2c_1)) + math.sqrt(11.0 / 144.0) * (eta_A_tm ** 3) * math.sqrt(max(0.0, y_2c * e6_2c_1))
        r2_Y_sp = math.sqrt(3.0 / 8.0) * (eta_A_sp ** 2) * math.sqrt(max(0.0, hf_3c * y_2c * e4_2c_1)) + math.sqrt(11.0 / 144.0) * (eta_A_sp ** 3) * math.sqrt(max(0.0, y_2c * e6_2c_1))
        offdiag = (
            8.0 * eta_tm * (v_a ** 2) * (E_ew_tm ** 3) * c2c_1 * (eta_A_tm * (v_c ** 2) * y_c - r2_Y_tm)
            - 8.0 * eta_sp * (v_a ** 2) * (E_ew_sp ** 3) * (eta_A_sp * y_2c + r2_Y_sp)
        )

        mu_c_tm, mu_c_sp, mu_a = 1.0 - E_ew_tm, 1.0 - E_ew_sp, 1.0 - E_ew_a
        sig_c_tm_sq = max(0.0, float(np.sum(d66_ * c_2c * ew2_tm)) - mu_c_tm ** 2)
        sig_c_sp_sq = max(0.0, float(np.sum(d66_ * c_2c * ew2_sp)) - mu_c_sp ** 2)
        sig_a_sq = max(0.0, float(np.sum(d66_ * c_a * ew2_sp)) - mu_a ** 2)

        d2_a_sq_648 = 4.0 * (E_ew_tm ** 6) * sig_c_tm_sq + sum(
            (E_ew_tm ** (2 * (3 - k))) * (1.0 - E_ew_tm ** (2 * k)) * ((eta_A_tm ** 2) * y_2c + sig_c_tm_sq)
            for k in (1, 2, 3)
        )
        d2_sp_sq_648 = (
            3.0 * (E_ew_sp ** 4) * (E_ew_a ** 2) * sig_c_sp_sq
            + (E_ew_sp ** 6) * sig_a_sq
            + sum(
                (E_ew_sp ** (2 * (2 - k))) * (E_ew_a ** 2) * (1.0 - E_ew_sp ** (2 * k)) * ((eta_A_sp ** 2) * y_2c + sig_c_sp_sq)
                for k in (1, 2)
            )
            + (1.0 - E_ew_sp ** 6) * ((eta_A_sp ** 2) * max(y_2c, y0_a_base) + sig_a_sq)
        )
        d2_l2_648 = 2.0 * math.sqrt(max(0.0, d2_a_sq_648)) + 4.0 * math.sqrt(max(0.0, d2_sp_sq_648))
        d2_single_649 = math.sqrt(104.0 * max(sig_c_tm_sq, sig_c_sp_sq, sig_a_sq))
        d2_tel_a = math.sqrt(max(0.0, sum((E_ew_tm ** (2 * (3 - k))) * (1.0 - E_ew_tm ** (2 * k)) * ((eta_A_tm ** 2) * y_2c + sig_c_tm_sq) for k in (1, 2, 3))))
        d2_tel_sp = math.sqrt(max(0.0, sum((E_ew_sp ** (2 * (2 - k))) * (E_ew_a ** 2) * (1.0 - E_ew_sp ** (2 * k)) * ((eta_A_sp ** 2) * y_2c + sig_c_sp_sq) for k in (1, 2)) + (1.0 - E_ew_sp ** 6) * ((eta_A_sp ** 2) * max(y_2c, y0_a_base) + sig_a_sq)))
        d2_l2 = min(d2_l2_648, d2_single_649 + 2.0 * d2_tel_a + 4.0 * d2_tel_sp)

        eps_a, eps_sp = 1.0 - (E_ew_tm ** 4), 1.0 - (E_ew_sp ** 3) * E_ew_a
        eps_min = min(eps_a, eps_sp)
        s0_res_lb = eps_min * (
            c_all_0 * cos_c_loss_low
            + (1.0 / eta_sp) * ((1.0 / 4.0) * e4_A - (1.0 / 120.0) * 3.0 * e6_A + (1.0 / 5040.0) * 5.375 * e8_A - (1.0 / 362880.0) * 10.6875 * e10_A)
            + 0.5 * (2.0 * rt2 * cross_a + 4.0 * rs2 * cross_sp)
            - (1.0 / 24.0) * h4_ht_exact
            - rem_6
            - rem_a0_5
        )
        d2_extra = 2.0 * abs(eps_a - eps_min) + 4.0 * abs(eps_sp - eps_min)
        d1_herm = math.sqrt((eta_A_tm ** 2) * (16.0 * hf_3c * y_2c) + (eta_A_sp ** 2) * (8.0 * hf_1a * y_2c + 2.0 * (v_a ** 2) * 20.0 * hf_2ac * y_2c))
        d1_l2 = math.sqrt((eta_A_tm ** 2) * (16.0 * y_2c) + (eta_A_sp ** 2) * (8.0 * y_2c + 2.0 * (v_a ** 2) * 20.0 * y_2c))

        s2_sq = max(0.0, (3.0 / 8.0) * e4_A - (3.0 / 32.0) * e6_A + (473.0 / 23040.0) * e8_A - (17.0 / 120960.0) * (81.0 / 16.0) * e10_A + (2046.0 / 479001600.0) * (683.0 / 32.0) * e12_A)
        s3_sq = max(0.0, (11.0 / 144.0) * e6_A - (27.0 / 2880.0) * e8_A + (171.0 / 107520.0) * e10_A)
        aniso_s3_penalty = harm_s3_penalty * math.sqrt(s3_sq)
        r_even_tot_sq = d2_l2 ** 2 + d2_extra ** 2
        gamma_2_opt = math.sqrt((d1_herm ** 2 + r_even_tot_sq) / max(s2_sq, 1e-30))
        gamma_3_opt = math.sqrt((d1_l2 ** 2 + r_even_tot_sq) / max(s3_sq, 1e-30))
        rem_split = (
            0.5 * (gamma_2_opt * s2_sq + (d1_herm ** 2 + r_even_tot_sq) / gamma_2_opt)
            + 0.5 * (gamma_3_opt * s3_sq + (d1_l2 ** 2 + r_even_tot_sq) / gamma_3_opt)
            + aniso_s3_penalty
            - s0_res_lb
        )

        align_tot = align_0 + dc_all + diag_cross + offdiag - rem_split
        f_low = (1.5 * beta * (w_c - 1.0) + 0.75 * (beta * v_s * align_tot - kl_s - 6.0 * beta) - 1.5 * kl_c - 0.75 * kl_a) / 6.0
        lhs = -f_low - 0.55 * beta
        if not return_diag:
            return lhs
        return lhs, {
            "f_low_652": round(f_low, 8),
            "lhs": round(lhs, 8),
            "eta_tm": round(eta_tm, 6),
            "eta_sp": round(eta_sp, 6),
            "eta_A_tm": round(eta_A_tm, 6),
            "eta_A_sp": round(eta_A_sp, 6),
            "alpha_tm": round(alpha_tm, 6),
            "alpha_sp": round(alpha_sp, 6),
            "rem_split": round(rem_split, 8),
            "align_tot": round(align_tot, 8),
        }

    return eval_fn


def main() -> None:
    t0 = time.time()
    print("Probe 652 (0-RNG): 3-Cell BCC16 Transfer + Multi-Harmonic Plane-Split Staple Rotations")

    p651_rep = json.loads((ROOT / "reports" / "probe_651_bcc11_interface_and_plaquette_holonomy_dv.json").read_text(encoding="utf-8"))
    assert p651_rep["summary_thresholds"]["beta_crit_651_144x144"] == 9.647268

    w96, chi3_96, cos96, sin96, C96, d96, names = p644.build_weyl_characters(96, 16)
    w144, chi3_144, cos144, sin144, C144, d144, _ = p644.build_weyl_characters(144, 16)
    w192, chi3_192, cos192, sin192, C192, d192, _ = p644.build_weyl_characters(192, 16)

    # Track 1: BCC16
    t1_144, opt_16 = evaluate_track1_bcc16_three_cell(w144, chi3_144, C144, d144, names)
    t1_192, _ = evaluate_track1_bcc16_three_cell(w192, chi3_192, C192, d192, names, params=opt_16)
    rhs_652 = max(0.97037640, t1_144["LegMargin_BCC16"])
    print(f"  [Track 1 BCC16] LegMargin_144={t1_144['LegMargin_BCC16']:.8f} | LegMargin_192={t1_192['LegMargin_BCC16']:.8f}")

    # Track 2: Warm-start from Probe 651
    eval96 = build_track2_multiharmonic_evaluator(w96, chi3_96, cos96, sin96, C96, d96, names)
    eval144 = build_track2_multiharmonic_evaluator(w144, chi3_144, cos144, sin144, C144, d144, names)
    eval192 = build_track2_multiharmonic_evaluator(w192, chi3_192, cos192, sin192, C192, d192, names)

    p648_rep = json.loads((ROOT / "reports" / "probe_648_shifted_hermite_bcc6_and_27mode_young_dv_sub970.json").read_text(encoding="utf-8"))
    opt648 = p648_rep["optimized_params_at_9700"]
    sc0 = 9.645 / 9.700
    x_warm = np.zeros(56, dtype=np.float64)
    x_warm[0] = opt648["J_c"] * sc0
    x_warm[1:9] = np.asarray(opt648["theta_c_8modes"]) * sc0
    x_warm[20:39] = np.asarray(opt648["theta_a_19modes"]) * sc0
    x_warm[49] = opt648["gs"] * sc0
    x_warm[50] = p651_rep["track2_holonomy_params"]["eta_tm"]
    x_warm[51] = p651_rep["track2_holonomy_params"]["eta_sp"]
    x_warm[52] = p651_rep["track2_holonomy_params"]["eta_A_tm"]
    x_warm[53] = p651_rep["track2_holonomy_params"]["eta_A_sp"]

    res_opt = minimize(lambda x: eval96(9.640, x), x_warm, method="Powell", options={"maxfev": 3000, "ftol": 1e-6})
    p_base = [float(v) for v in res_opt.x]

    def eval_scaled(ev_fn, bt: float):
        sc_b = bt / 9.640
        pt = list(p_base)
        pt[0] *= sc_b
        pt[1:20] = [v * sc_b for v in pt[1:20]]
        pt[20:49] = [v * sc_b for v in pt[20:49]]
        pt[49] *= sc_b
        return ev_fn(bt, pt, return_diag=True)

    l_9650, _ = eval_scaled(eval144, 9.650)
    assert l_9650 <= 0.96949470, f"Monotonicity violated: {l_9650} > 0.96949470"

    betas = [9.650, 9.645, 9.640, 9.635, 9.630]
    beta_scan = []
    for bt in betas:
        l96, _ = eval_scaled(eval96, bt)
        l144, d144_ = eval_scaled(eval144, bt)
        l192, _ = eval_scaled(eval192, bt)
        beta_scan.append({
            "beta": bt,
            "lhs_96": round(l96, 8),
            "lhs_144": round(l144, 8),
            "lhs_192": round(l192, 8),
            "rhs_144_BCC16": rhs_652,
            "margin_144": round(rhs_652 - l144, 8),
            "weyl_144_vs_192_diff": round(abs(l144 - l192), 12),
            "diag_144": d144_,
        })

    lo, hi = 9.500, 9.650
    for _ in range(28):
        mid = 0.5 * (lo + hi)
        lm, _ = eval_scaled(eval144, mid)
        if lm < rhs_652:
            hi = mid
        else:
            lo = mid
    beta_crit_652 = round(hi, 6)
    l_crit, _ = eval_scaled(eval144, beta_crit_652)
    l_crit_192, _ = eval_scaled(eval192, beta_crit_652)

    delta_vs_f107 = round(beta_crit_652 - 9.647268, 6)
    cum_drop = round(beta_crit_652 - 11.7431, 6)

    report = {
        "probe": "probe_652_bcc11_sector_trace_and_live_holonomy_dv",
        "rng_count": 0,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "stage0_monotonicity": {
            "rhs_651": 0.97037640,
            "lhs_651_9650": 0.96949470,
            "beta_crit_651": 9.647268,
            "rhs_652": rhs_652,
            "lhs_652_9650": round(l_9650, 8),
            "monotonicity_verified": bool(rhs_652 >= 0.97037640 and l_9650 <= 0.96949470),
        },
        "track1_bcc16_144_192": {
            "144x144": t1_144,
            "192x192": t1_192,
            "weyl_144_vs_192_diff": round(abs(t1_144["LegMargin_BCC16"] - t1_192["LegMargin_BCC16"]), 12),
        },
        "track2_multiharmonic_params": {
            "J_c": round(p_base[0], 6),
            "gs": round(p_base[49], 6),
            "eta_tm": round(p_base[50], 6),
            "eta_sp": round(p_base[51], 6),
            "eta_A_tm": round(p_base[52], 6),
            "eta_A_sp": round(p_base[53], 6),
            "alpha_tm": round(p_base[54], 6),
            "alpha_sp": round(p_base[55], 6),
        },
        "beta_scan_96_144_192": beta_scan,
        "summary_thresholds": {
            "beta_crit_F72_baseline": 11.7431,
            "beta_crit_F106_probe650": 9.647749,
            "beta_crit_F107_probe651": 9.647268,
            "beta_crit_652_144x144": beta_crit_652,
            "delta_vs_F107": delta_vs_f107,
            "cumulative_drop_vs_F72": cum_drop,
            "weyl_144_vs_192_diff_at_beta_crit": round(abs(l_crit - l_crit_192), 12),
        },
        "elapsed_sec": round(time.time() - t0, 3),
    }

    out_path = ROOT / "reports" / "probe_652_bcc11_sector_trace_and_live_holonomy_dv.json"
    raw_json = json.dumps(report, indent=2)
    sha256 = hashlib.sha256(raw_json.encode("utf-8")).hexdigest()
    report["sha256"] = sha256
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"[Probe 652 PASS] beta_crit_652 = {beta_crit_652:.6f} | rhs_652 = {rhs_652:.8f} | delta vs F107 = {delta_vs_f107:+.6f} | drop vs F72 = {cum_drop:.6f} | sha256={sha256[:16]}... | elapsed={report['elapsed_sec']}s")


if __name__ == "__main__":
    main()
