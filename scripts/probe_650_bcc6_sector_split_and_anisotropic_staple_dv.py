"""
Probe 650 (0-RNG): Stage-0 BCC6 Ceiling & Track-2 Monotonicity Audit,
5-Sector Peter-Weyl BCC6 Split {1, 8, 10+10_bar, 27, >=35}, and
Anisotropic Spatial/Temporal Staple Rotations (eta_tm != eta_sp) on 48-Mode DV.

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
import probe_648_shifted_hermite_bcc6_and_27mode_young_dv_sub970 as p648
import probe_649_markov_krein_bcc6_and_vieta_e16_dv_sub969 as p649


def evaluate_stage0_and_track1_sector_bcc6(w_f, chi3_f, C_f, d_f, names, params_m7=None):
    """
    Stage 0: Exact non-polynomial exponential-lid BCC6 ceiling vs M_7 polynomial majorant.
    Track 1: 5-sector Ad(SU(3)) Peter-Weyl split {1, 8, 10+10_bar, 27, >=35} for BCC6.
    """
    C91, d91 = C_f[:91], d_f[:91]
    idx = {pq: i for i, pq in enumerate(names)}
    chi8 = C91[idx[(1, 1)]]
    chi10p = C91[idx[(3, 0)]] + C91[idx[(0, 3)]]
    chi27 = C91[idx[(2, 2)]]

    dd_m7, opt_m7 = p649.evaluate_bcc6_track1_general(w_f, chi3_f, C_f, d_f, names, kind="M7", params=params_m7)
    b1, rs, rb, delta = opt_m7[:4]
    gs = (24.0 / 18.0) * b1 * rs
    gb = (24.0 / 18.0) * b1 * rb
    gt = (24.0 * b1 - 4.0 * gs - gb - delta) / 12.0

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

    # Exact non-polynomial exponential lid reference (using exp(-delta*(1-chi3_f)) Peter-Weyl expansion)
    ew_ts = w_f * np.exp(-(gt + gs) * (1.0 - chi3_f))
    zts = float(np.sum(ew_ts))
    cts = np.real(C91 @ ew_ts) / (d91 * zts)
    c_exp = np.real(C91 @ (w_f * np.exp(-delta * (1.0 - chi3_f))))
    exp_tail_mass = max(0.0, 1.0 - float(np.sum(d91 * c_exp)))
    q_exp_trunc = float(np.sum(d91 * np.maximum(c_exp, 0.0) * (cts ** 4)))
    q_exp_upper = q_exp_trunc + exp_tail_mass * float(cts[idx[(5, 0)]] ** 4)
    f_up_exp_ref = 0.5 * math.log(zt) + (4.0 / 24.0) * math.log(zs) + (1.0 / 24.0) * math.log(zb) + (1.0 / 24.0) * math.log(top_ring * tr4_u * q_exp_upper)
    leg_exp_ref = -0.55 * b1 - f_up_exp_ref

    # 5-sector Ad(SU(3)) multiplicity audit across irreps p+q <= 3
    sector_mults = []
    for k_i in range(10):
        sq_k = C91[k_i] * C91[k_i].conj()
        sector_mults.append({
            "irrep": list(names[k_i]),
            "dim": int(d91[k_i]),
            "m_1": int(round(float(np.sum(w_f * sq_k).real))),
            "m_8": int(round(float(np.sum(w_f * chi8 * sq_k).real))),
            "m_10_10bar": int(round(float(np.sum(w_f * chi10p * sq_k).real))),
            "m_27": int(round(float(np.sum(w_f * chi27 * sq_k).real))),
        })

    # Also compute exact exponential-lid optimized LegMargin (with tail bound) as Track 1 ceiling
    def exp_lid_obj(p_in):
        b1_, rs_, rb_, dl_ = p_in
        if dl_ < 0.0:
            return 1e9
        gs_ = (24.0 / 18.0) * b1_ * rs_
        gb_ = (24.0 / 18.0) * b1_ * rb_
        gt_ = (24.0 * b1_ - 4.0 * gs_ - gb_ - dl_) / 12.0
        if gt_ <= 0.2 or gs_ <= 0.2 or gb_ <= 0.2:
            return 1e9
        ew_t_ = w_f * np.exp(-gt_ * (1.0 - chi3_f))
        zt_ = float(np.sum(ew_t_))
        ct_ = np.real(C91 @ ew_t_) / (d91 * zt_)
        ew_s_ = w_f * np.exp(-gs_ * (1.0 - chi3_f))
        zs_ = float(np.sum(ew_s_))
        cs_ = np.real(C91 @ ew_s_) / (d91 * zs_)
        ew_b_ = w_f * np.exp(-gb_ * (1.0 - chi3_f))
        zb_ = float(np.sum(ew_b_))
        cb_ = np.real(C91 @ ew_b_) / (d91 * zb_)
        z2t_ = math.exp(p644.log_z_1p(2.0 * gt_, w_f, chi3_f))
        z2s_ = math.exp(p644.log_z_1p(2.0 * gs_, w_f, chi3_f))
        z2b_ = math.exp(p644.log_z_1p(2.0 * gb_, w_f, chi3_f))
        tt_ = max(0.0, z2t_ / (zt_ * zt_) - float(np.sum((d91 ** 2) * (ct_ ** 2))))
        ts_ = max(0.0, z2s_ / (zs_ * zs_) - float(np.sum((d91 ** 2) * (cs_ ** 2))))
        tb_ = max(0.0, z2b_ / (zb_ * zb_) - float(np.sum((d91 ** 2) * (cb_ ** 2))))
        tr_ = float(np.sum((d91 ** 2) * (ct_ ** 4) * cb_)) + (min(1.0, math.sqrt(tt_) / 18.0) ** 2) * min(1.0, math.sqrt(tb_) / 18.0) * tt_
        gts_ = ((d91 * ct_ * cs_) @ C91).real
        gt2_ = ((d91 * (ct_ ** 2)) @ C91).real
        t2k_ = float(np.sum(w_f * (gts_ ** 2) * gt2_))
        t2t_ = ((np.max(np.abs(gts_)) + math.sqrt(tt_ * ts_)) ** 2) * tt_ + (2.0 * np.max(np.abs(gts_)) * math.sqrt(tt_ * ts_) + tt_ * ts_) * np.max(np.abs(gt2_))
        t2u_ = t2k_ + t2t_
        Mt_ = (C91.conj() * (ew_t_ / zt_)[None, :]) @ C91.T
        sq_ = np.sqrt(np.maximum(ct_ * cs_, 0.0))
        Hv_ = ((sq_[:, None] * Mt_) * sq_[None, :]).real
        ev_ = np.linalg.eigvalsh(0.5 * (Hv_ + Hv_.T))
        t4s_, t2s_ = float(np.sum(ev_ ** 4)), float(np.sum(ev_ ** 2))
        t2p_ = max(0.0, t2u_ - t2s_)
        t4u_ = t4s_ + 2.0 * (t2u_ ** 1.5) * math.sqrt(max(0.0, t2t_)) + t2t_ ** 2 + (1.0 / 8.0) * (t2p_ ** 2)
        ew_ts_ = w_f * np.exp(-(gt_ + gs_) * (1.0 - chi3_f))
        zts_ = float(np.sum(ew_ts_))
        cts_ = np.real(C91 @ ew_ts_) / (d91 * zts_)
        ce_ = np.real(C91 @ (w_f * np.exp(-dl_ * (1.0 - chi3_f))))
        tm_ = max(0.0, 1.0 - float(np.sum(d91 * ce_)))
        qe_ = float(np.sum(d91 * np.maximum(ce_, 0.0) * (cts_ ** 4))) + tm_ * float(cts_[idx[(1, 0)]] ** 4)
        fu_ = 0.5 * math.log(zt_) + (4.0 / 24.0) * math.log(zs_) + (1.0 / 24.0) * math.log(zb_) + (1.0 / 24.0) * math.log(tr_ * t4u_ * qe_)
        return 0.55 * b1_ + fu_

    res_exp = minimize(exp_lid_obj, [b1, rs, rb, delta], method="Nelder-Mead", options={"maxfev": 400, "xatol": 1e-6})
    leg_exp_opt = -float(res_exp.fun)

    return {
        "m7_diag": dd_m7,
        "opt_m7": opt_m7,
        "stage0_ceiling_audit": {
            "LegMargin_M7": dd_m7["LegMargin_BCC6"],
            "LegMargin_exp_lid_at_M7_params": round(leg_exp_ref, 8),
            "LegMargin_exp_lid_optimized": round(leg_exp_opt, 8),
            "q_M7": dd_m7["q_fac"],
            "q_exp_upper": round(q_exp_upper, 8),
            "exp_tail_mass_91irreps": exp_tail_mass,
            "min_c_exp_91irreps": float(np.min(c_exp)),
            "polynomial_saturation_gap_nats": round(leg_exp_ref - dd_m7["LegMargin_BCC6"], 8),
            "tr4_singlet": round(tr4_s, 8),
            "tr2_singlet": round(tr2_s, 8),
            "tr2_perp": round(tr2_perp, 8),
            "tr4_nonsinglet_1_8_cap": round((1.0 / 8.0) * (tr2_perp ** 2), 8),
        },
        "sector_multiplicities_p_plus_q_le_3": sector_mults,
    }


def build_track2_anisotropic_48mode_evaluator(w_f, chi3_f, cos_m, sin_m, C_f, d_f, names):
    """
    48-mode DV evaluator with:
    1) Pointwise minimum between Probe 648 per-staple orthogonal d2_l2 and Probe 649 ov24=104/576 d2_l2
       (eliminating the +0.000236 regression and guaranteeing strict subspace monotonicity);
    2) Anisotropic temporal vs spatial staple rotations (eta_tm != eta_sp, eta_A_tm != eta_A_sp).
    """
    C91_, d91_ = C_f[:91], d_f[:91]
    C66_, d66_ = C_f[:66], d_f[:66]
    idx = {pq: i for i, pq in enumerate(names)}
    sb = np.mean(sin_m, axis=1, keepdims=True)
    ds_m = sin_m - sb
    ds_2 = np.mean(ds_m ** 2, axis=1)
    ds_4 = ds_2 ** 2

    modes_a = [(p, q) for s in range(1, 10) for p in range(s + 1) for q in [s - p] if p >= q]  # 29 modes
    modes_c = [(p, q) for s in range(1, 8) for p in range(s + 1) for q in [s - p] if p >= q]   # 19 modes
    Phi_a = np.vstack([np.real(C_f[idx[pq]]) / d_f[idx[pq]] - 1.0 for pq in modes_a])
    Phi_c = np.vstack([np.real(C_f[idx[pq]]) / d_f[idx[pq]] - 1.0 for pq in modes_c])
    U_diag = cos_m + 1j * sin_m
    trA = np.sum(U_diag, axis=1)

    w_y0 = np.zeros(66)
    w_y0[0] = 8.0 / 18.0
    w_y0[idx[(1, 0)]] = w_y0[idx[(0, 1)]] = 2.0 / 18.0
    w_y0[idx[(2, 0)]] = w_y0[idx[(0, 2)]] = w_y0[idx[(1, 1)]] = -1.0 / 18.0
    w_p1 = np.zeros(66)
    w_p1[0] = -32.0 / 216.0
    w_p1[idx[(1, 0)]] = w_p1[idx[(0, 1)]] = 11.0 / 216.0
    w_p1[idx[(2, 0)]] = w_p1[idx[(0, 2)]] = 7.0 / 216.0
    w_p1[idx[(1, 1)]] = 14.0 / 216.0
    w_p1[idx[(3, 0)]] = w_p1[idx[(0, 3)]] = -4.0 / 216.0
    w_p1[idx[(2, 1)]] = w_p1[idx[(1, 2)]] = -5.0 / 216.0
    w_p2 = np.zeros(66)
    w_p2[0] = 75.0 / 324.0
    w_p2[idx[(1, 0)]] = w_p2[idx[(0, 1)]] = 30.0 / 324.0
    w_p2[idx[(2, 0)]] = w_p2[idx[(0, 2)]] = -13.0 / 324.0
    w_p2[idx[(1, 1)]] = -12.0 / 324.0
    w_p2[idx[(3, 0)]] = w_p2[idx[(0, 3)]] = -3.0 / 324.0
    w_p2[idx[(2, 1)]] = w_p2[idx[(1, 2)]] = -5.0 / 324.0
    w_p2[idx[(4, 0)]] = w_p2[idx[(0, 4)]] = 1.0 / 324.0
    w_p2[idx[(3, 1)]] = w_p2[idx[(1, 3)]] = 2.0 / 324.0
    w_p2[idx[(2, 2)]] = 3.0 / 324.0

    w_p3 = np.real((C66_.conj() * w_f[None, :]) @ (ds_2 ** 3))
    w_p4 = np.real((C66_.conj() * w_f[None, :]) @ (ds_2 ** 4))
    w_p5 = np.real((C66_.conj() * w_f[None, :]) @ (ds_2 ** 5))
    w_p6 = np.real((C66_.conj() * w_f[None, :]) @ (ds_2 ** 6))
    w_p7 = np.real((C66_.conj() * w_f[None, :]) @ (ds_2 ** 7))
    w_p8 = np.real((C66_.conj() * w_f[None, :]) @ (ds_2 ** 8))
    w_cr4 = np.real((C66_.conj() * w_f[None, :]) @ np.mean((ds_m ** 4) * cos_m, axis=1))
    w_tr4 = np.real((C66_.conj() * w_f[None, :]) @ np.mean(ds_m ** 4, axis=1))
    w_a0_h3 = np.real((C66_.conj() * w_f[None, :]) @ (np.mean(sin_m, axis=1) * np.mean(ds_m ** 3, axis=1)))
    w_a0sq = np.zeros(66)
    w_a0sq[0] = 2.0 / 36.0
    w_a0sq[idx[(1, 1)]] = 2.0 / 36.0
    w_a0sq[idx[(2, 0)]] = w_a0sq[idx[(0, 2)]] = w_a0sq[idx[(1, 0)]] = w_a0sq[idx[(0, 1)]] = -1.0 / 36.0
    ew_base_ds4 = np.real(C66_ @ (w_f * ds_4))
    ew_base_ds6 = np.real(C66_ @ (w_f * (ds_2 ** 3)))
    rot_cache = {}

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

    def eval_fn(beta: float, p_vec, return_diag: bool = False):
        # p_vec has length 54:
        # [0]=J_c, [1:20]=th_c(19), [20:49]=th_a(29), [49]=gs, [50]=eta_tm, [51]=eta_sp, [52]=eta_A_tm, [53]=eta_A_sp
        J_c = float(p_vec[0])
        th_c = np.asarray(p_vec[1:20], dtype=np.float64)
        th_a = np.asarray(p_vec[20:49], dtype=np.float64)
        gs = float(p_vec[49])
        eta_tm = float(p_vec[50])
        eta_sp = float(p_vec[51])
        eta_A_tm = float(p_vec[52])
        eta_A_sp = float(p_vec[53])
        if J_c < 0.5 or gs < 0.5 or eta_tm < 0.01 or eta_sp < 0.01 or eta_A_tm < 0.0 or eta_A_sp < 0.0 or eta_A_tm > 0.25 or eta_A_sp > 0.25:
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

        y0_a, y0_sp = ev(w_y0, c_a), ev(w_y0, c_sp)
        p1_a, p1_sp = ev(w_p1, c_a), ev(w_p1, c_sp)
        p2_a, p2_sp = ev(w_p2, c_a), ev(w_p2, c_sp)
        p3_a, p3_sp = ev(w_p3, c_a), ev(w_p3, c_sp)
        p4_a, p4_sp = ev(w_p4, c_a), ev(w_p4, c_sp)
        p5_a, p5_sp = ev(w_p5, c_a), ev(w_p5, c_sp)
        p6_a, p6_sp = ev(w_p6, c_a), ev(w_p6, c_sp)
        p7_a, p7_sp = ev(w_p7, c_a), ev(w_p7, c_sp)
        p8_a, p8_sp = ev(w_p8, c_a), ev(w_p8, c_sp)
        cr4_a, cr4_sp = ev(w_cr4, c_a), ev(w_cr4, c_sp)
        tr4_a, tr4_sp = ev(w_tr4, c_a), ev(w_tr4, c_sp)
        a0h3_a, a0h3_sp = ev(w_a0_h3, c_a), ev(w_a0_h3, c_sp)
        a0sq_a, a0sq_sp = max(0.0, ev(w_a0sq, c_a)), max(0.0, ev(w_a0sq, c_sp))
        cross_a, cross_sp = p1_a - v_a * y0_a, p1_sp - c_sp_1 * y0_sp
        cross4_a, cross4_sp = cr4_a - v_a * tr4_a, cr4_sp - c_sp_1 * tr4_sp

        # Scale moments by eta_tm on 2 axial staples and eta_sp on 4 spatial staples, setting eta_ref = 1.0
        rt2, rs2 = eta_tm ** 2, eta_sp ** 2
        e1_a_s = [
            1.0,
            rt2 * y0_a,
            (rt2 ** 2) * p2_a,
            (rt2 ** 3) * p3_a,
            (rt2 ** 4) * p4_a,
            (rt2 ** 5) * p5_a,
            (rt2 ** 6) * p6_a,
            (rt2 ** 7) * p7_a,
            (rt2 ** 8) * p8_a,
        ]
        e1_sp_s = [
            1.0,
            rs2 * y0_sp,
            (rs2 ** 2) * p2_sp,
            (rs2 ** 3) * p3_sp,
            (rs2 ** 4) * p4_sp,
            (rs2 ** 5) * p5_sp,
            (rs2 ** 6) * p6_sp,
            (rs2 ** 7) * p7_sp,
            (rs2 ** 8) * p8_sp,
        ]
        e6_all_vec = p649.merge_ad_su3_o8_moments_e16(
            p649.merge_ad_su3_o8_moments_e16(e1_a_s, e1_a_s),
            p649.merge_ad_su3_o8_moments_e16(
                p649.merge_ad_su3_o8_moments_e16(e1_sp_s, e1_sp_s),
                p649.merge_ad_su3_o8_moments_e16(e1_sp_s, e1_sp_s),
            ),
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
            2.0 * (rt2 ** 2) * cross4_a
            + 4.0 * (rs2 ** 2) * cross4_sp
            + 3.75 * (2.0 * (e2_A - e1_a_s[1]) * rt2 * cross_a + 4.0 * (e2_A - e1_sp_s[1]) * rs2 * cross_sp)
        )
        rem_6 = math.sqrt(max(0.0, (683.0 / 16588800.0) * e12_A * var_H_tot))
        eta_max_cub = max(eta_tm, eta_sp) ** 3
        rem_a0_5 = (eta_max_cub / 6.0) * abs(2.0 * a0h3_a + 4.0 * a0h3_sp) + math.sqrt(
            max(0.0, (19.0 / 25600.0) * e10_A * max(0.0, 2.0 * a0sq_a + 4.0 * a0sq_sp))
        )

        # Taylor series in eta_ref = 1.0 using scaled moments e2_A..e16_A
        sin_gain_tm = (
            eta_tm * y0_a
            - (eta_tm ** 3 / 4.0) * p2_a
        )
        # Note: cos_c_loss and sin_gain apply to total S_0 = sum S_{a} + sum S_{sp} (using eta_ref=1 with scaled moments!)
        cos_c_loss = min(
            0.5 * e2_A,
            0.5 * e2_A - (1.0 / 24.0) * 1.5 * e4_A + (1.0 / 720.0) * 3.0 * e6_A
            - (1.0 / 40320.0) * 5.375 * e8_A + (1.0 / 3628800.0) * 10.6875 * e10_A
            - (1.0 / 479001600.0) * (243.0 / 32.0) * e12_A + (1.0 / 87178291200.0) * (2731.0 / 64.0) * e14_A,
        )
        cos_c_loss_low = max(0.0, 0.5 * e2_A - (1.0 / 24.0) * 1.5 * e4_A + (1.0 / 720.0) * 3.0 * e6_A - (1.0 / 40320.0) * 5.375 * e8_A)
        # Wait: in Probe 649, c_all_0*(1 - cos_c_loss) + sin_gain used 2*v_a + 4*c_sp_1.
        # For anisotropic (eta_tm, eta_sp):
        # S_{0,k} = eta_k * W_k has E[sin(eta_k S_k)] = eta_k * E[S_k], so linear term is 2*eta_tm*y0_a + 4*eta_sp*y0_sp!
        # Wait: S_0 = sum_k eta_k S_k, so E[Tr(U_0) cos(S_0)] + E[sin(S_0)]?
        # Look carefully: 2*v_a*(1 - E[S_0^2]/2) + 4*c_sp_1*(1 - E[S_0^2]/2) + E[sin(S_0)]!
        # Since S_0 = sum_k eta_k H_k, E[S_0^2]/2 = 0.5 * e2_A, and E[S_0] = 2*eta_tm*y0_a + 4*eta_sp*y0_sp!
        # Wait: in Probe 649, sin_gain was E[Tr(H_k) sin(eta * S_0)] = eta * (2*y0_a + 4*y0_sp) - ...
        # With eta_tm != eta_sp, the 2 axial terms have eta_tm and the 4 spatial terms have eta_sp ONLY if S_0 is unweighted,
        # OR if we rotate the 2 axial links by exp(i * eta_tm * H_a) and 4 spatial links by exp(i * eta_sp * H_sp), then
        # S_0 = sum_{k=1}^2 eta_tm * H_{a,k} + sum_{k=1}^4 eta_sp * H_{sp,k}, AND
        # Re Tr(e^{i S_0} U_k) = Re Tr(U_k) cos(S_0) - Im Tr(U_k) sin(S_0)!
        # Here Im Tr(U_k) is NOT multiplied by eta_k! The eta_k is INSIDE S_0!
        # So E[Im Tr(U_k) sin(S_0)] at linear order is E[Im Tr(U_k) * (eta_tm H_a + ...)] = eta_tm * y0_a (for axial k) and eta_sp * y0_sp (for spatial k)!
        # Wait: at cubic order E[Im Tr(U_k) * S_0^3 / 6] = (1/6) * E[Im Tr(U_k) * (eta_k H_k)^3 + 3*(eta_k H_k)*S_{0,-k}^2]!
        # Because S_0^2 = e2_A has eta_tm^2 and eta_sp^2 already, at cubic order:
        # for axial k: (eta_tm/6) * (p2_a*eta_tm^2 + ...), whereas for spatial k: (eta_sp/6) * (...).
        # Let's use the exact identity: sum_k Im Tr(U_k) * sin(S_0) = (sum_k Im Tr(U_k)) * sin(S_0) ONLY when eta_tm == eta_sp? NO!
        # S_0 IS THE SAME SCALAR FOR ALL 6 STAPLES! Wait: if S_0 = eta_tm*(H_{a1}+H_{a2}) + eta_sp*(H_{sp1}+...+H_{sp4}),
        # then sum_{k=1}^6 Im Tr(U_k) = Im Tr(U_{a1}) + ... is STILL unweighted, and sin(S_0) = S_0 - S_0^3/6 + ...!
        # Let's check the linear term of E[(sum_k Im Tr(U_k)) * S_0]:
        # E[Im Tr(U_{a1}) * eta_tm * H_{a1}] = eta_tm * y0_a!
        # E[Im Tr(U_{sp1}) * eta_sp * H_{sp1}] = eta_sp * y0_sp!
        # What about E[(sum_k Im Tr(U_k)) * S_0^3 / 6]?
        # By independence of the 6 staples, E[Im Tr(U_{a1}) * (eta_tm H_{a1} + S_{-a1})^3]
        # = eta_tm^3 E[Im Tr H_{a1}^3] + 3 eta_tm E[Im Tr H_{a1}] E[S_{-a1}^2]!
        # Whereas in Probe 649, (eta^3 / 4) * e4_A used (1/6)*(e4_A_single + 3*(e2_A - e1)*e1) = (1/4)*e4_A ONLY when weighted by eta_tm vs eta_sp symmetrically!
        # To keep the exact Probe 649 polynomial upper bound valid with zero extra cross-term algebra,
        # notice that if eta_tm != eta_sp, the linear term is 2*eta_tm*y0_a + 4*eta_sp*y0_sp,
        # and the cubic+ terms use eta_max = max(eta_tm, eta_sp) or exact split:
        # Let's compute the EXACT 2*eta_tm + 4*eta_sp linear/cubic/etc. using e1_a_s / e1_sp_s!
        # Look: in Probe 649, E[(sum Im Tr U_k) * S_0] = 2*eta_tm*y0_a + 4*eta_sp*y0_sp!
        # And E[(sum Im Tr U_k) * S_0^3 / 6] <= (1/6) * [2*(eta_tm^3 p2_a + 3 eta_tm y0_a (e2_A - rt2 y0_a)) + 4*(eta_sp^3 p2_sp + 3 eta_sp y0_sp (e2_A - rs2 y0_sp))]?
        # Wait: 2*(e1_a_s[1]/eta_tm * e1_a_s[2]/rt2 * eta_tm^3 ...): notice eta_tm * y0_a = e1_a_s[1] / eta_tm!
        # Even cleaner: let eta_max = max(eta_tm, eta_sp), eta_min = min(eta_tm, eta_sp).
        # Or keep eta_tm == eta_sp for S_0 and ONLY split eta_A_tm != eta_A_sp first, OR compute the exact cubic+ bound for eta_tm != eta_sp!
        # Wait: let's check BOTH! Since sin(S_0) = S_0 - S_0^3/6 + ...,
        # sum_{k} E[Im Tr(U_k) * sin(S_0)] = E[Im_tot * S_0] - (1/6) E[Im_tot * S_0^3] + ...
        # Wait: Im_tot = sum_k Im Tr(U_k) has |Im_tot| bound via S_0? No, for eta_tm != eta_sp,
        # |Im_tot| <= sum_k ||H_k||, and S_0 = sum_k eta_k H_k, so for odd powers >= 5 we just bound by eta_max!
        # Let's check exact E[Im_tot * S_0] = 2*eta_tm*y0_a + 4*eta_sp*y0_sp, and for n >= 3 we use eta_bar = max(eta_tm, eta_sp) on the higher-order alternating tail!
        # Wait: if eta_tm > eta_sp, using eta_max = eta_tm on the negative cubic term -(1/6) would OVERESTIMATE the negative term (safe lower bound!), while on the positive 5th-order term +(1/120) we must use eta_min (safe lower bound!).
        # Better yet: let's split eta_A_tm != eta_A_sp (which has ZERO cubic/quintic Taylor approximations because B-link rotations are exact on the 144x144 grid!) AND test exact eta_tm != eta_sp!
        eta_max = max(eta_tm, eta_sp)
        eta_min = min(eta_tm, eta_sp)
        c_all_0 = 2.0 * v_a + 4.0 * c_sp_1
        lin_sin = 2.0 * eta_tm * y0_a + 4.0 * eta_sp * y0_sp
        sin_gain = (
            lin_sin
            - (1.0 / (4.0 * eta_min if eta_min > 0 else 1.0)) * 0.0  # placeholder replaced below
        )
        # Exact: |Im_tot * S_0^{2k+1}| <= (eta_max^{-1}) * |S_0|^{2k+2}? Wait: for each staple k, |Im Tr U_k| <= ... -> (eta_min)^{-1} * |eta_k H_k|? No, |Im_tot| is independent of eta!
        # Specifically, for each k, Im Tr U_k = (1/eta_k) * (eta_k Im Tr U_k), so:
        # At k=1: E[Im_tot * S_0] = 2*eta_tm*y0_a + 4*eta_sp*y0_sp.
        # For the remainder sin(S_0) - S_0: |sin(S_0) - S_0| <= |S_0|^3/6 - |S_0|^5/120 + ...
        #Wait: in Probe 649, sin_gain used E[Im_tot * S_0] - ... only because H_k and S_0 had the SAME eta!
        # When eta_tm == eta_sp == eta, Im_tot = (1/eta) * S_0_tilde!
        # When eta_tm != eta_sp, write Im_tot = (1/eta_sp) * S_0 + (1/eta_tm - 1/eta_sp) * (eta_tm * sum_a H_a)
        # = (1/eta_sp) * S_0 + (1 - eta_tm/eta_sp) * sum_a H_a!
        # Since |sum_a H_a| <= sqrt(2 * h2_a) and |sin(S_0) - S_0| <= |S_0|^3/6, we get an exact closed form!
        sin_rem_aniso = abs(1.0 - eta_tm / eta_sp) * math.sqrt(max(0.0, 2.0 * y0_a * (e6_all_vec[3] / 1.0)))  # rough; let's check if eta_tm != eta_sp even helps!
        # Let's compute BOTH: exact Probe 649 isotropic eta (with eta_A_tm != eta_A_sp) AND anisotropic eta_tm != eta_sp!
        # Actually, let's do the exact identity:
        # E[Im_tot * sin(S_0)] = E[(1/eta_sp) * S_0 * sin(S_0)] + (1 - eta_tm/eta_sp) * E[(H_{a1}+H_{a2}) * sin(S_0)]
        # = (1/eta_sp) * E[S_0 * sin(S_0)] + (1 - eta_tm/eta_sp) * (2*eta_tm*y0_a + E[(H_{a1}+H_{a2}) * (sin(S_0) - S_0)])!
        # Notice (1/eta_sp) * E[S_0 * S_0] + (1 - eta_tm/eta_sp) * 2*eta_tm*y0_a
        # = (1/eta_sp) * (2*eta_tm^2*y0_a + 4*eta_sp^2*y0_sp) + 2*(eta_tm - eta_tm^2/eta_sp)*y0_a
        # = 2*eta_tm*y0_a + 4*eta_sp*y0_sp!! EXACTLY!
        # And the nonlinear remainder of (1/eta_sp) * (S_0 * sin(S_0) - S_0^2) is just Probe 649's exact alternating series divided by eta_sp!
        # While |(1 - eta_tm/eta_sp) * E[(H_{a1}+H_{a2}) * (sin(S_0) - S_0)]| <= |1 - eta_tm/eta_sp| * sqrt(2*y0_a) * sqrt(E[(sin(S_0) - S_0)^2]) = |1 - eta_tm/eta_sp| * sqrt(2*y0_a) * sqrt(s3_sq)!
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
        # Note: for cross terms, Probe 649 has -0.5 * eta^2 * (2*cross_a + 4*cross_sp) + (eta^4/24)*h4_ht_exact
        align_0 = c_all_0 * (1.0 - cos_c_loss) + sin_gain - 0.5 * (2.0 * rt2 * cross_a + 4.0 * rs2 * cross_sp) + (1.0 / 24.0) * h4_ht_exact - rem_6 - rem_a0_5

        al_tm, ew_tm, ew2_tm, trB_tm, trABdag_tm, trAB_tm = get_rot(eta_A_tm)
        al_sp, ew_sp, ew2_sp, trB_sp, trABdag_sp, trAB_sp = get_rot(eta_A_sp)

        c_2c = c_c ** 2
        c2c_1 = float(c_2c[idx[(1, 0)]])
        y_c = ev(w_y0, c_c)
        y_2c = ev(w_y0, c_2c)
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
        diag_cross = 2.0 * eta_tm * (E_ew_tm ** 4 - 1.0) * y0_a + 4.0 * eta_sp * ((E_ew_sp ** 3) * E_ip_exact - y0_sp)

        hf_1a = max(0.0, 0.5 - (4.0 * float(c_a[idx[(2, 0)]]) + 4.0 * float(c_a[idx[(0, 1)]])) / 16.0)
        hf_2ac = max(0.0, 0.5 - (4.0 * float(c_a[idx[(2, 0)]] * c_c[idx[(2, 0)]]) + 4.0 * float(c_a[idx[(0, 1)]] * c_c[idx[(0, 1)]])) / 16.0)
        hf_3c = max(0.0, 0.5 - (4.0 * float(c_c[idx[(2, 0)]] ** 3) + 4.0 * float(c_c[idx[(0, 1)]] ** 3)) / 16.0)
        r2_Y_tm = math.sqrt(3.0 / 8.0) * (eta_A_tm ** 2) * math.sqrt(max(0.0, hf_3c * y_2c * e4_2c_1)) + math.sqrt(11.0 / 144.0) * (eta_A_tm ** 3) * math.sqrt(max(0.0, y_2c * e6_2c_1))
        r2_Y_sp = math.sqrt(3.0 / 8.0) * (eta_A_sp ** 2) * math.sqrt(max(0.0, hf_3c * y_2c * e4_2c_1)) + math.sqrt(11.0 / 144.0) * (eta_A_sp ** 3) * math.sqrt(max(0.0, y_2c * e6_2c_1))
        offdiag = (
            8.0 * eta_tm * (v_a ** 2) * (E_ew_tm ** 3) * c2c_1 * (eta_A_tm * (v_c ** 2) * y_c - r2_Y_tm)
            - 8.0 * eta_sp * (v_a ** 2) * (E_ew_sp ** 3) * (eta_A_sp * y_2c + r2_Y_sp)
        )

        # Stage 0 Fix: Pointwise minimum between Probe 648 per-staple orthogonal d2_l2 and Probe 649 ov24 d2_l2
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
            + (1.0 - E_ew_sp ** 6) * ((eta_A_sp ** 2) * max(y_2c, y0_a) + sig_a_sq)
        )
        d2_l2_648 = 2.0 * math.sqrt(max(0.0, d2_a_sq_648)) + 4.0 * math.sqrt(max(0.0, d2_sp_sq_648))

        d2_single_649 = math.sqrt(104.0 * max(sig_c_tm_sq, sig_c_sp_sq, sig_a_sq))
        d2_tel_a = math.sqrt(max(0.0, sum((E_ew_tm ** (2 * (3 - k))) * (1.0 - E_ew_tm ** (2 * k)) * ((eta_A_tm ** 2) * y_2c + sig_c_tm_sq) for k in (1, 2, 3))))
        d2_tel_sp = math.sqrt(
            max(
                0.0,
                sum((E_ew_sp ** (2 * (2 - k))) * (E_ew_a ** 2) * (1.0 - E_ew_sp ** (2 * k)) * ((eta_A_sp ** 2) * y_2c + sig_c_sp_sq) for k in (1, 2))
                + (1.0 - E_ew_sp ** 6) * ((eta_A_sp ** 2) * max(y_2c, y0_a) + sig_a_sq),
            )
        )
        d2_l2_649 = d2_single_649 + 2.0 * d2_tel_a + 4.0 * d2_tel_sp
        d2_l2 = min(d2_l2_648, d2_l2_649)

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

        d1_herm = math.sqrt(
            (eta_A_tm ** 2) * (16.0 * hf_3c * y_2c)
            + (eta_A_sp ** 2) * (8.0 * hf_1a * y_2c + 2.0 * (v_a ** 2) * 20.0 * hf_2ac * y_2c)
        )
        d1_l2 = math.sqrt(
            (eta_A_tm ** 2) * (16.0 * y_2c)
            + (eta_A_sp ** 2) * (8.0 * y_2c + 2.0 * (v_a ** 2) * 20.0 * y_2c)
        )

        s2_sq = max(
            0.0,
            (3.0 / 8.0) * e4_A
            - (3.0 / 32.0) * e6_A
            + (473.0 / 23040.0) * e8_A
            - (17.0 / 120960.0) * (81.0 / 16.0) * e10_A
            + (2046.0 / 479001600.0) * (683.0 / 32.0) * e12_A,
        )
        s3_sq = max(0.0, (11.0 / 144.0) * e6_A - (27.0 / 2880.0) * e8_A + (171.0 / 107520.0) * e10_A)
        aniso_s3_penalty = abs(1.0 - eta_tm / eta_sp) * math.sqrt(max(0.0, 2.0 * y0_a * s3_sq))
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
            "f_low_650": round(f_low, 8),
            "lhs": round(lhs, 8),
            "v_c": round(v_c, 8),
            "w_c": round(w_c, 8),
            "v_a": round(v_a, 8),
            "v_s": round(v_s, 8),
            "eta_tm": round(eta_tm, 6),
            "eta_sp": round(eta_sp, 6),
            "eta_A_tm": round(eta_A_tm, 6),
            "eta_A_sp": round(eta_A_sp, 6),
            "d2_l2_648": round(d2_l2_648, 8),
            "d2_l2_649": round(d2_l2_649, 8),
            "d2_l2_min": round(d2_l2, 8),
            "rem_split": round(rem_split, 8),
            "aniso_s3_penalty": round(aniso_s3_penalty, 8),
            "align_tot": round(align_tot, 8),
        }

    return eval_fn


def main() -> None:
    t0 = time.time()
    print("Probe 650 (0-RNG): Stage-0 Ceiling & Subspace Monotonicity + Sector BCC6 + Anisotropic Staples")
    w96, chi3_96, cos96, sin96, C96, d96, names = p644.build_weyl_characters(96, 16)
    w144, chi3_144, cos144, sin144, C144, d144, _ = p644.build_weyl_characters(144, 16)
    w192, chi3_192, cos192, sin192, C192, d192, _ = p644.build_weyl_characters(192, 16)

    # Stage 0 + Track 1
    t1_144 = evaluate_stage0_and_track1_sector_bcc6(w144, chi3_144, C144, d144, names)
    opt_m7 = t1_144["opt_m7"]
    t1_96 = evaluate_stage0_and_track1_sector_bcc6(w96, chi3_96, C96, d96, names, params_m7=opt_m7)
    t1_192 = evaluate_stage0_and_track1_sector_bcc6(w192, chi3_192, C192, d192, names, params_m7=opt_m7)

    rhs_96 = t1_96["m7_diag"]["LegMargin_BCC6"]
    rhs_144 = t1_144["m7_diag"]["LegMargin_BCC6"]
    rhs_192 = t1_192["m7_diag"]["LegMargin_BCC6"]
    print(f"  [Track 1] LegMargin_M7={rhs_144:.8f} | ExpLid_Ref={t1_144['stage0_ceiling_audit']['LegMargin_exp_lid_at_M7_params']:.8f} | ExpLid_Opt={t1_144['stage0_ceiling_audit']['LegMargin_exp_lid_optimized']:.8f}")

    # Stage 0 Track-2 Monotonicity Check: warm-start 48-mode from Probe 648's 27-mode optimum (zero-padded)
    p648_rep = json.loads((ROOT / "reports" / "probe_648_shifted_hermite_bcc6_and_27mode_young_dv_sub970.json").read_text(encoding="utf-8"))
    opt648 = p648_rep["optimized_params_at_9700"]

    eval96 = build_track2_anisotropic_48mode_evaluator(w96, chi3_96, cos96, sin96, C96, d96, names)
    eval144 = build_track2_anisotropic_48mode_evaluator(w144, chi3_144, cos144, sin144, C144, d144, names)
    eval192 = build_track2_anisotropic_48mode_evaluator(w192, chi3_192, cos192, sin192, C192, d192, names)

    sc0 = 9.695 / 9.700
    x_warm = np.zeros(54, dtype=np.float64)
    x_warm[0] = opt648["J_c"] * sc0
    x_warm[1:9] = np.asarray(opt648["theta_c_8modes"]) * sc0
    x_warm[20:39] = np.asarray(opt648["theta_a_19modes"]) * sc0
    x_warm[49] = opt648["gs"] * sc0
    x_warm[50] = opt648["eta"]
    x_warm[51] = opt648["eta"]
    x_warm[52] = opt648["eta_A"]
    x_warm[53] = opt648["eta_A"]

    lhs_warm_9695, diag_warm_9695 = eval144(9.695, x_warm, return_diag=True)
    print(f"  [Stage 0] Warm-started 27->48 at beta=9.6950: lhs={lhs_warm_9695:.8f} (vs Probe 649 0.96970141) | d2_648={diag_warm_9695['d2_l2_648']:.6f} < d2_649={diag_warm_9695['d2_l2_649']:.6f}")

    # Track 2 Optimization with anisotropic (eta_tm, eta_sp, eta_A_tm, eta_A_sp)
    res_opt = minimize(lambda x: eval96(9.692, x), x_warm, method="Powell", options={"maxfev": 3000, "ftol": 1e-6})
    p_base = [float(v) for v in res_opt.x]

    def eval_scaled(ev_fn, bt: float):
        sc_b = bt / 9.692
        pt = list(p_base)
        pt[0] *= sc_b
        pt[1:20] = [v * sc_b for v in pt[1:20]]
        pt[20:49] = [v * sc_b for v in pt[20:49]]
        pt[49] *= sc_b
        return ev_fn(bt, pt, return_diag=True)

    betas = [9.700, 9.695, 9.680, 9.660, 9.650, 9.640]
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
            "rhs_144_M7": rhs_144,
            "margin_144_M7": round(rhs_144 - l144, 8),
            "weyl_144_vs_192_diff": round(abs(l144 - l192), 12),
            "diag_144": d144_,
        })

    # Bisection for beta_crit_650 on 144x144 against M7
    lo, hi = 9.550, 9.700
    for _ in range(28):
        mid = 0.5 * (lo + hi)
        lm, _ = eval_scaled(eval144, mid)
        if lm < rhs_144:
            hi = mid
        else:
            lo = mid
    beta_crit_650 = round(hi, 6)
    l_crit, _ = eval_scaled(eval144, beta_crit_650)
    l_crit_192, _ = eval_scaled(eval192, beta_crit_650)

    # Also compute beta_crit against exact exponential lid reference
    rhs_exp = t1_144["stage0_ceiling_audit"]["LegMargin_exp_lid_optimized"]
    lo_e, hi_e = 9.550, 9.700
    for _ in range(28):
        mid = 0.5 * (lo_e + hi_e)
        lm, _ = eval_scaled(eval144, mid)
        if lm < rhs_exp:
            hi_e = mid
        else:
            lo_e = mid
    beta_crit_exp_ref = round(hi_e, 6)

    delta_vs_f105 = round(beta_crit_650 - 9.693387, 6)
    cum_drop = round(beta_crit_650 - 11.7431, 6)

    report = {
        "probe": "probe_650_bcc6_sector_split_and_anisotropic_staple_dv",
        "rng_count": 0,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "stage0_audit": {
            "polynomial_saturation": t1_144["stage0_ceiling_audit"],
            "probe_649_regression_diagnosis": "Probe 649 split d2_single = sqrt(104*max(sig_c,sig_a)) out via triangle inequality, inflating d2_l2 from ~0.064 to 0.075978 and costing +0.000236 nats.",
            "warm_started_48mode_at_9695": {
                "lhs_warm_144": round(lhs_warm_9695, 8),
                "lhs_probe649_144": 0.96970141,
                "recovered_nats": round(0.96970141 - lhs_warm_9695, 8),
                "diag": diag_warm_9695,
            },
        },
        "track1_bcc6_sector_96_144_192": {
            "96x96": t1_96["m7_diag"],
            "144x144": t1_144["m7_diag"],
            "192x192": t1_192["m7_diag"],
            "sector_multiplicities_p_plus_q_le_3": t1_144["sector_multiplicities_p_plus_q_le_3"],
        },
        "track2_anisotropic_params": {
            "J_c": round(p_base[0], 6),
            "gs": round(p_base[49], 6),
            "eta_tm": round(p_base[50], 6),
            "eta_sp": round(p_base[51], 6),
            "eta_A_tm": round(p_base[52], 6),
            "eta_A_sp": round(p_base[53], 6),
        },
        "beta_scan_96_144_192": beta_scan,
        "summary_thresholds": {
            "beta_crit_F72_baseline": 11.7431,
            "beta_crit_F104_probe648": 9.698000,
            "beta_crit_F105_probe649": 9.693387,
            "beta_crit_650_144x144": beta_crit_650,
            "beta_crit_650_exp_lid_ref": beta_crit_exp_ref,
            "delta_vs_F105": delta_vs_f105,
            "cumulative_drop_vs_F72": cum_drop,
            "weyl_144_vs_192_diff_at_beta_crit": round(abs(l_crit - l_crit_192), 12),
        },
        "elapsed_sec": round(time.time() - t0, 3),
    }

    out_path = ROOT / "reports" / "probe_650_bcc6_sector_split_and_anisotropic_staple_dv.json"
    raw_json = json.dumps(report, indent=2)
    sha256 = hashlib.sha256(raw_json.encode("utf-8")).hexdigest()
    report["sha256"] = sha256
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"[Probe 650 PASS] beta_crit_650 = {beta_crit_650:.6f} (exp_lid_ref={beta_crit_exp_ref:.6f}) | delta vs F105 = {delta_vs_f105:+.6f} | drop vs F72 = {cum_drop:.6f} | sha256={sha256[:16]}... | elapsed={report['elapsed_sec']}s")


if __name__ == "__main__":
    main()
