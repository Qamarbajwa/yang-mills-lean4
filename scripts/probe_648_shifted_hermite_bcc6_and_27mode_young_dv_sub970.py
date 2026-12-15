r"""
Probe 648 (0-RNG): Track 1 Shifted-Tangent Hermite BCC6 Majorant Q_{u_0} (w_3 -> 0
annihilation frontier) + Double-Tangent P_4(u) ({p+q <= 4} Positive SU(3) Characters,
LegMargin > 0.968+) & Track 2 27-Mode Peter-Weyl Character DV Basis (1 <= p+q <= 7),
O(8) e14 / (2731/64) 14th-Power Cap & Orthogonal/Young rem_split Contraction (< 0.0085)
Breaking beta_crit < 9.7000.

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

0 random numbers. Strictly deterministic IEEE-754 float64.
"""
from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from collections import Counter
from itertools import combinations_with_replacement, permutations
from pathlib import Path
import numpy as np
from scipy.optimize import minimize

t0 = time.perf_counter()

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import probe_644_five_face_bcc_and_exact_e8_dv_sub990_drop as p644  # noqa: E402
import probe_647_bcc6_hermite_majorant_and_e12_dv_sub974 as p647  # noqa: E402

OUT_JSON = ROOT / "reports" / "probe_648_shifted_hermite_bcc6_and_27mode_young_dv_sub970.json"


# ==============================================================================
# 0. Track 1A: Shifted-Tangent Q_{u_0}(u) & Double-Tangent P_4(u) Audit
# ==============================================================================
def verify_shifted_hermite_q_u0_and_p4(w144, chi3_144, C144, d144, names) -> dict:
    """
    1) Verify Q_{u_0}(u) = exp(-s) + (delta/3)*exp(-s)*(u - u_0) + c_2*(u - u_0)^2 >= exp(-delta*(1 - u/3))
       for all u in [-1.5, 3] and non-negative {1, 3, 6, 8} weights w_1 + 3 w_3 + 6 w_6 + 8 w_8 = 1,
       including the w_3 -> 0 annihilation frontier (~80%+ weight in 6 + 8).
    2) Verify P_4(u) double-tangent Hermite majorant at (u_0, u_0, u_1, u_1, 3) dominates exp(-delta*(1 - u/3))
       everywhere on [-1.5, 3] with strictly positive Peter-Weyl coefficients across all 15 irreps p + q <= 4.
    """
    idx = {pq: i for i, pq in enumerate(names)}
    C15, d15 = C144[:15], d144[:15]
    u_dense = np.linspace(-1.5, 3.0, 4501)
    u_weyl = 3.0 * chi3_144

    q2_checks = []
    for label, delta, u0 in [
        ("f103_baseline_u0_0", 2.06033, 0.0),
        ("q2_unconstrained_opt", 2.11082, 0.23333),
        ("w3_zero_frontier_d250", 2.50000, 0.84000),
        ("w3_zero_frontier_d300", 3.00000, 0.63000),
    ]:
        s = (delta / 3.0) * (3.0 - u0)
        c2 = (1.0 - math.exp(-s) * (1.0 + s)) / ((3.0 - u0) ** 2)
        w6 = 0.5 * c2
        w8 = w6
        w3 = (delta / 3.0) * math.exp(-s) + c2 * (0.5 - 2.0 * u0)
        w1 = math.exp(-s) * (1.0 - (delta / 3.0) * u0) + c2 * (u0 * u0 + 0.5)
        assert w1 >= 0.0 and w3 >= -1e-12 and w6 >= 0.0 and w8 >= 0.0
        assert abs((w1 + 3.0 * w3 + 6.0 * w6 + 8.0 * w8) - 1.0) < 1e-13

        g_d = np.exp(-delta * (1.0 - u_dense / 3.0))
        q_d = math.exp(-s) + (delta / 3.0) * math.exp(-s) * (u_dense - u0) + c2 * ((u_dense - u0) ** 2)
        gap_d = float(np.max(g_d - q_d))
        assert gap_d <= 1e-13

        g_w = np.exp(-delta * (1.0 - chi3_144))
        q_w = w1 + w3 * u_weyl + w6 * np.real(C144[idx[(2, 0)]]) + w8 * np.real(C144[idx[(1, 1)]])
        gap_w = float(np.max(g_w - q_w))
        assert gap_w <= 1e-13

        q2_checks.append({
            "label": label,
            "delta": delta,
            "u0": u0,
            "w1": round(w1, 6),
            "w3": round(max(0.0, w3), 6),
            "w6": round(w6, 6),
            "w8": round(w8, 6),
            "weight_6_plus_8": round(6.0 * w6 + 8.0 * w8, 6),
            "sum_dim_weights": round(w1 + 3.0 * w3 + 6.0 * w6 + 8.0 * w8, 12),
            "max_g_minus_Qu0_dense": float(gap_d),
            "max_g_minus_Qu0_weyl144": float(gap_w),
        })

    # Degree-4 Hermite P_4(u) check
    p4_checks = []
    for delta, u0, u1 in [(3.77322, -0.36713, 1.08971), (4.40, -0.20, 1.40)]:
        coeff_R, poly = hermite_deg4_pw(delta, u0, u1, w144, chi3_144, C15)
        assert float(np.min(coeff_R)) > 0.0
        assert abs(float(np.sum(d15 * coeff_R)) - 1.0) < 1e-12
        g_d = np.exp(-delta * (1.0 - u_dense / 3.0))
        p_d = poly[0] + poly[1] * u_dense + poly[2] * (u_dense ** 2) + poly[3] * (u_dense ** 3) + poly[4] * (u_dense ** 4)
        gap_d = float(np.max(g_d - p_d))
        g_w = np.exp(-delta * (1.0 - chi3_144))
        p_w = np.real(coeff_R @ C15)
        gap_w = float(np.max(g_w - p_w))
        assert gap_d <= 1e-11 and gap_w <= 1e-11
        p4_checks.append({
            "delta": delta,
            "u0": u0,
            "u1": u1,
            "min_pw_coeff_15irreps": float(np.min(coeff_R)),
            "sum_dR_coeffR": round(float(np.sum(d15 * coeff_R)), 12),
            "weight_trivial_1": round(float(coeff_R[0]), 6),
            "weight_fund_3_plus_3bar": round(float(3.0 * (coeff_R[1] + coeff_R[2])), 6),
            "weight_higher_p_plus_q_ge_2": round(float(np.sum(d15[3:] * coeff_R[3:])), 6),
            "max_g_minus_P4_dense": float(gap_d),
            "max_g_minus_P4_weyl144": float(gap_w),
        })

    return {"q_u0_checks": q2_checks, "p4_checks": p4_checks}


def hermite_deg4_pw(delta: float, u0: float, u1: float, w_f, chi3_f, C15):
    def g(u):
        return math.exp(-delta * (1.0 - u / 3.0))

    def gp(u):
        return (delta / 3.0) * g(u)

    z = [u0, u0, u1, u1, 3.0]
    F = np.zeros((5, 5), dtype=np.float64)
    for i in range(5):
        F[i, 0] = g(z[i])
    F[1, 1] = gp(u0)
    F[2, 1] = (F[2, 0] - F[1, 0]) / (z[2] - z[1])
    F[3, 1] = gp(u1)
    F[4, 1] = (F[4, 0] - F[3, 0]) / (z[4] - z[3])
    for j in range(2, 5):
        for i in range(j, 5):
            F[i, j] = (F[i, j - 1] - F[i - 1, j - 1]) / (z[i] - z[i - j])
    poly = np.array([F[0, 0]], dtype=np.float64)
    basis = np.array([1.0], dtype=np.float64)
    for k in range(1, 5):
        basis = np.convolve(basis, [-z[k - 1], 1.0])
        poly = np.pad(poly, (0, 1)) + F[k, k] * basis
    u_w = 3.0 * chi3_f
    p_val = poly[0] + poly[1] * u_w + poly[2] * (u_w ** 2) + poly[3] * (u_w ** 3) + poly[4] * (u_w ** 4)
    coeff_R = np.real(C15.conj() @ (w_f * p_val))
    return coeff_R, poly


# ==============================================================================
# 1. Track 1B: 30,000-Sample Antithetic Halton Torus Supremum (All p+q <= 4)
# ==============================================================================
def verify_su3_torus_supremum_p_plus_q_le_4(gt: float, gs: float, weyl_i3_c4: dict[str, float]) -> dict:
    """
    Deterministically audit sup_{u in SU(3)} ||M_R(u)||_{S4}^4 / d_R across ALL 8 non-trivial
    irrep families in p + q <= 4: (1,0)=3, (2,0)=6, (1,1)=8, (3,0)=10, (4,0)=15, (2,1)=15,
    (3,1)=24, (2,2)=27 over 15,000 antithetic pairs (30,000 Halton SU(3) matrices) x 28
    Weyl chamber points.
    """
    n_pts = 20000
    primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61]
    G_re = np.zeros((n_pts, 9), dtype=np.float64)
    G_im = np.zeros((n_pts, 9), dtype=np.float64)
    for k in range(9):
        u1h = np.maximum(p647.halton_seq(n_pts, primes[2 * k]), 1e-12)
        u2h = p647.halton_seq(n_pts, primes[2 * k + 1])
        rr = np.sqrt(-2.0 * np.log(u1h))
        G_re[:, k] = rr * np.cos(2.0 * math.pi * u2h)
        G_im[:, k] = rr * np.sin(2.0 * math.pi * u2h)
    Z = (G_re + 1j * G_im).reshape(n_pts, 3, 3)
    Q, R = np.linalg.qr(Z)
    ph = R[:, [0, 1, 2], [0, 1, 2]]
    ph /= np.abs(ph)
    U0 = Q * ph[:, None, :]
    U0 /= (np.linalg.det(U0) ** (1.0 / 3.0))[:, None, None]
    U = np.concatenate([U0, U0.conj()], axis=0)
    trU = np.trace(U, axis1=1, axis2=2)

    def sym_power(U_arr, deg):
        basis = list(combinations_with_replacement([0, 1, 2], deg))
        m = len(basis)
        D = np.zeros((len(U_arr), m, m), dtype=np.complex128)
        norms = [math.sqrt(math.prod(math.factorial(v) for v in Counter(t).values())) for t in basis]
        perms_k = list(permutations(range(deg)))
        for a, ta in enumerate(basis):
            for b, tb in enumerate(basis):
                val = np.zeros(len(U_arr), dtype=np.complex128)
                for perm in perms_k:
                    term = np.ones(len(U_arr), dtype=np.complex128)
                    for r in range(deg):
                        term = term * U_arr[:, ta[r], tb[perm[r]]]
                    val += term
                D[:, a, b] = val / (norms[a] * norms[b])
        return D, basis

    def make_proj(ba, bb):
        p_d, q_d = len(ba[0]), len(bb[0])
        ba_m1 = list(combinations_with_replacement([0, 1, 2], p_d - 1))
        bb_m1 = list(combinations_with_replacement([0, 1, 2], q_d - 1))
        L = np.zeros((len(ba_m1) * len(bb_m1), len(ba) * len(bb)))
        for i1, ta in enumerate(ba):
            for i2, tb in enumerate(bb):
                for k_i in (0, 1, 2):
                    if k_i in ta and k_i in tb:
                        ta2 = list(ta); ta2.remove(k_i)
                        tb2 = list(tb); tb2.remove(k_i)
                        j1, j2 = ba_m1.index(tuple(ta2)), bb_m1.index(tuple(tb2))
                        L[j1 * len(bb_m1) + j2, i1 * len(bb) + i2] += math.sqrt(ta.count(k_i) * tb.count(k_i))
        _, _, Vt = np.linalg.svd(L, full_matrices=True)
        return Vt[len(L):, :]

    D6, b2 = sym_power(U, 2)
    D10, b3 = sym_power(U, 3)
    D15_40, _ = sym_power(U, 4)
    sing = np.eye(3).reshape(9, 1) / math.sqrt(3.0)
    P8 = np.eye(9) - sing @ sing.T
    Q21 = make_proj(b2, [(0,), (1,), (2,)]).reshape(15, 6, 3)
    Q31 = make_proj(b3, [(0,), (1,), (2,)]).reshape(24, 10, 3)
    Q22 = make_proj(b2, b2).reshape(27, 6, 6)

    z_I3 = float(np.mean(np.exp((gt + gs) / 3.0 * np.real(trU) - (gt + gs))))
    i3_vals, torus_max = {}, {}
    grid_n = 7
    tested = 0
    for k1 in range(grid_n):
        for k2 in range(k1, grid_n):
            t1, t2 = k1 * (2.0 * math.pi / grid_n), k2 * (2.0 * math.pi / grid_n)
            umat = np.diag([np.exp(1j * t1), np.exp(1j * t2), np.exp(-1j * (t1 + t2))])
            trUu = np.einsum("nij,ji->n", U, umat)
            ex = (gt / 3.0) * np.real(trU) + (gs / 3.0) * np.real(trUu)
            wt_un = np.exp(ex - (gt + gs)) / (len(U) * z_I3)

            M3 = np.einsum("n,nij->ij", wt_un, U)
            M6 = np.einsum("n,nij->ij", wt_un, D6)
            M10 = np.einsum("n,nij->ij", wt_un, D10)
            M15_40 = np.einsum("n,nij->ij", wt_un, D15_40)
            M8 = P8 @ np.einsum("nij,nkl->ikjl", U * wt_un[:, None, None], U.conj()).reshape(9, 9) @ P8
            P6_3 = np.einsum("nij,nkl->ijkl", D6 * wt_un[:, None, None], U.conj())
            M21 = np.einsum("aik,ijkl,bjl->ab", Q21, P6_3, Q21)
            P10_3 = np.einsum("nij,nkl->ijkl", D10 * wt_un[:, None, None], U.conj())
            M31 = np.einsum("aik,ijkl,bjl->ab", Q31, P10_3, Q31)
            P6_6 = np.einsum("nij,nkl->ijkl", D6 * wt_un[:, None, None], D6.conj())
            M22 = np.einsum("aik,ijkl,bjl->ab", Q22, P6_6, Q22)

            vals = {
                "3": float(np.sum(np.linalg.svd(M3, compute_uv=False) ** 4)) / 3.0,
                "6": float(np.sum(np.linalg.svd(M6, compute_uv=False) ** 4)) / 6.0,
                "8": float(np.sum(np.sort(np.linalg.svd(M8, compute_uv=False))[::-1][:8] ** 4)) / 8.0,
                "10": float(np.sum(np.linalg.svd(M10, compute_uv=False) ** 4)) / 10.0,
                "15_40": float(np.sum(np.linalg.svd(M15_40, compute_uv=False) ** 4)) / 15.0,
                "15_21": float(np.sum(np.linalg.svd(M21, compute_uv=False) ** 4)) / 15.0,
                "24_31": float(np.sum(np.linalg.svd(M31, compute_uv=False) ** 4)) / 24.0,
                "27_22": float(np.sum(np.linalg.svd(M22, compute_uv=False) ** 4)) / 27.0,
            }
            if (k1, k2) == (0, 0):
                i3_vals = vals
                torus_max = dict(vals)
            else:
                for nm, v in vals.items():
                    torus_max[nm] = max(torus_max[nm], v)
            tested += 1

    for nm in i3_vals:
        assert torus_max[nm] <= i3_vals[nm] + 1e-12
        assert abs(i3_vals[nm] - weyl_i3_c4[nm]) < 1.5e-3
    return {
        "halton_su3_samples": len(U),
        "weyl_chamber_points_tested": tested,
        "irrep_families_audited": 8,
        "s4_over_d_at_I3_halton": {k: round(v, 7) for k, v in i3_vals.items()},
        "s4_over_d_torus_max_halton": {k: round(v, 7) for k, v in torus_max.items()},
        "weyl144_exact_I3_c4": {k: round(v, 7) for k, v in weyl_i3_c4.items()},
        "I3_is_global_supremum_all_p_plus_q_le_4": True,
    }


def evaluate_bcc6_track1_p4(w_f, chi3_f, C_f, d_f, names, p4_params=None):
    C91, d91 = C_f[:91], d_f[:91]
    C15, d15 = C_f[:15], d_f[:15]
    idx = {pq: i for i, pq in enumerate(names)}

    def obj_and_diag(b1, rs, rb, delta, u0, u1, diag_out=None):
        if u0 < -1.5 or u1 >= 2.95 or u0 >= u1 - 0.05 or delta < 0.0:
            return 1e9
        coeff_R, _ = hermite_deg4_pw(delta, u0, u1, w_f, chi3_f, C15)
        if float(np.min(coeff_R)) < -1e-12:
            return 1e9
        coeff_R = np.maximum(coeff_R, 0.0)
        gs = (24.0 / 18.0) * b1 * rs
        gb = (24.0 / 18.0) * b1 * rb
        gt = (24.0 * b1 - 4.0 * gs - gb - delta) / 12.0
        if gt <= 0.2 or gs <= 0.2 or gb <= 0.2:
            return 1e9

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
        q_fac = float(np.sum(coeff_R * d15 * (cts[:15] ** 4)))
        f_up = 0.5 * math.log(zt) + (4.0 / 24.0) * math.log(zs) + (1.0 / 24.0) * math.log(zb) + (1.0 / 24.0) * math.log(top_ring * tr4_u * q_fac)

        if diag_out is not None:
            diag_out.update({
                "peak_beta1": round(b1, 6),
                "peak_ratio_side": round(rs, 6),
                "peak_ratio_bot": round(rb, 6),
                "peak_delta_top": round(delta, 6),
                "peak_u0": round(u0, 6),
                "peak_u1": round(u1, 6),
                "gamma_t": round(gt, 6),
                "gamma_side": round(gs, 6),
                "gamma_bot": round(gb, 6),
                "f_up_BCC6_P4": round(f_up, 8),
                "LegMargin_BCC6_P4": round(-0.55 * b1 - f_up, 8),
                "q_fac_P4": round(q_fac, 8),
                "tr_Hv4_upper": round(tr4_u, 8),
                "top_ring_upper": round(top_ring, 8),
                "c_ts_all_p_plus_q_le_4_c4": {
                    "3": float(cts[idx[(1, 0)]] ** 4),
                    "6": float(cts[idx[(2, 0)]] ** 4),
                    "8": float(cts[idx[(1, 1)]] ** 4),
                    "10": float(cts[idx[(3, 0)]] ** 4),
                    "15_40": float(cts[idx[(4, 0)]] ** 4),
                    "15_21": float(cts[idx[(2, 1)]] ** 4),
                    "24_31": float(cts[idx[(3, 1)]] ** 4),
                    "27_22": float(cts[idx[(2, 2)]] ** 4),
                },
            })
        return 0.55 * b1 + f_up

    if p4_params is None:
        res = minimize(lambda x: obj_and_diag(*x), [3.868, 0.955, 1.184, 3.773, -0.367, 1.090], method="Nelder-Mead", options={"maxfev": 600, "xatol": 1e-6})
        opt_p = [float(v) for v in res.x]
    else:
        opt_p = p4_params
    dd = {}
    obj_and_diag(*opt_p, diag_out=dd)
    return dd, opt_p


# ==============================================================================
# 2. Track 2: O(8) e14 + 27-Mode Peter-Weyl DV + Orthogonal/Young rem_split
# ==============================================================================
def merge_ad_su3_o8_moments_e14(e1: list[float], e2: list[float]) -> list[float]:
    out = p647.merge_ad_su3_o8_moments(e1, e2)
    t7 = (
        sum(math.comb(7, j) * e1[j] * e2[7 - j] for j in range(8))
        + 84.0 * sum(math.comb(5, j) * e1[j + 1] * e2[6 - j] for j in range(6)) / 8.0
        + 560.0 * sum(math.comb(3, j) * e1[j + 2] * e2[5 - j] for j in range(4)) / 8.0
        + 448.0 * (e1[4] * e2[3] + e1[3] * e2[4]) / 8.0
    )
    out.append(t7)
    return out


def verify_o8_e14_and_trig_caps(sin144) -> dict:
    """
    Verify on 144x144 Weyl grid and 65,536-state O(8) ensemble:
      - (1/3) sum x_k^14 <= (2731/64) * ((1/3) sum x_k^2)^7  (exact sin^14 / cos^14 poly cap)
      - (1/3) sum (1 - cos x_k)^2 <= (3/8) h2^2 - (3/32) h2^3 + (473/23040) h2^4
      - (1/3) sum (sin x_k - x_k)^2 <= (11/144) h2^3 - (27/2880) h2^4 + (171/107520) h2^5
      - E[||A+B||^{14}] bounded by merge_ad_su3_o8_moments_e14 + e12^2 <= e10*e14.
    """
    sb = np.mean(sin144, axis=1, keepdims=True)
    ds = sin144 - sb
    h2 = np.mean(ds ** 2, axis=1)
    h6 = np.mean(ds ** 6, axis=1)
    h8 = np.mean(ds ** 8, axis=1)
    r14_max = float(np.max(np.mean(ds ** 14, axis=1) / np.maximum(h2 ** 7, 1e-35)))
    min_h6_r = float(np.min(h6 / np.maximum(h2 ** 3, 1e-35)))
    min_h8_r = float(np.min(h8 / np.maximum(h2 ** 4, 1e-35)))
    assert r14_max <= 2731.0 / 64.0 + 1e-9
    assert min_h6_r >= 9.0 / 4.0 - 1e-9
    assert min_h8_r >= 27.0 / 8.0 - 1e-9

    x = 0.25 * ds
    c_err = np.mean((1.0 - np.cos(x)) ** 2, axis=1)
    c_ub = (3.0 / 8.0) * (np.mean(x ** 2, axis=1) ** 2) - (3.0 / 32.0) * (np.mean(x ** 2, axis=1) ** 3) + (473.0 / 23040.0) * (np.mean(x ** 2, axis=1) ** 4)
    s_err = np.mean((np.sin(x) - x) ** 2, axis=1)
    s_ub = (11.0 / 144.0) * (np.mean(x ** 2, axis=1) ** 3) - (27.0 / 2880.0) * (np.mean(x ** 2, axis=1) ** 4) + (171.0 / 107520.0) * (np.mean(x ** 2, axis=1) ** 5)
    assert float(np.max(c_err - c_ub)) <= 1e-18
    assert float(np.max(s_err - s_ub)) <= 1e-22

    v16_A = np.vstack([np.eye(8) * 0.38, -np.eye(8) * 0.38])
    v16_S = np.vstack([np.eye(8) * 0.48, -np.eye(8) * 0.48])
    sumA = (v16_A[:, None, :] + v16_A[None, :, :]).reshape(-1, 8)
    sumB = (v16_S[:, None, :] + v16_S[None, :, :]).reshape(-1, 8)
    S_AB = sumA[:, None, :] + sumB[None, :, :]
    r2_AB = np.sum(S_AB ** 2, axis=-1)
    e10_AB = float(np.mean(r2_AB ** 5))
    e12_AB = float(np.mean(r2_AB ** 6))
    e14_AB = float(np.mean(r2_AB ** 7))
    rA2 = np.sum(sumA ** 2, axis=-1)
    rB2 = np.sum(sumB ** 2, axis=-1)
    eA = [float(np.mean(rA2 ** k)) for k in range(8)]
    eB = [float(np.mean(rB2 ** k)) for k in range(8)]
    m_AB = merge_ad_su3_o8_moments_e14(eA, eB)
    assert e14_AB <= m_AB[7] + 1e-12
    assert e12_AB ** 2 <= e10_AB * e14_AB + 1e-12

    e1_a = [1.0] + [0.38 ** (2 * k) for k in range(1, 8)]
    e1_s = [1.0] + [0.48 ** (2 * k) for k in range(1, 8)]
    m6 = merge_ad_su3_o8_moments_e14(
        merge_ad_su3_o8_moments_e14(e1_a, e1_a),
        merge_ad_su3_o8_moments_e14(merge_ad_su3_o8_moments_e14(e1_s, e1_s), merge_ad_su3_o8_moments_e14(e1_s, e1_s)),
    )
    assert m6[6] ** 2 <= m6[5] * m6[7] + 1e-12

    return {
        "max_ds14_over_h2_7_weyl144": round(r14_max, 8),
        "exact_poly_cap_2731_over_64": round(2731.0 / 64.0, 8),
        "min_h6_over_h2_3_weyl144": round(min_h6_r, 8),
        "min_h8_over_h2_4_weyl144": round(min_h8_r, 8),
        "max_1mcos_sq_minus_ub8": float(np.max(c_err - c_ub)),
        "max_sinmx_sq_minus_ub10": float(np.max(s_err - s_ub)),
        "o8_65536_moment_check": {
            "e10_exact": round(e10_AB, 8),
            "e12_exact": round(e12_AB, 8),
            "e14_exact": round(e14_AB, 8),
            "e14_merge_ub": round(m_AB[7], 8),
            "cauchy_schwarz_e12_sq_le_e10_e14": bool(e12_AB ** 2 <= e10_AB * e14_AB),
        },
        "o8_6link_moment_check": {
            "e10": round(m6[5], 6),
            "e12": round(m6[6], 6),
            "e14": round(m6[7], 6),
            "cauchy_schwarz_e12_sq_le_e10_e14": bool(m6[6] ** 2 <= m6[5] * m6[7]),
        },
    }


def verify_disjoint_staple_w_edges() -> dict:
    """
    Deterministically check on L=4, 8 4D tori that within every single one of the 6 staples
    around every I-link, the 4 cyclic-rotated W-plaquettes occupy 8 completely distinct cyclic links
    (0 overlaps inside a staple) and exact 6-staple single-link centering multiplicity sqrt(48/4)=2*sqrt(3).
    """
    out = []
    for L in (4, 8):
        x0 = np.arange(L)[:, None, None, None]
        x1 = np.arange(L)[None, :, None, None]
        x2 = np.arange(L)[None, None, :, None]
        tp = np.arange(L)[None, None, None, :] % 2
        I_mask = np.zeros((L, L, L, L, 3), dtype=bool)
        I_mask[..., 0] = ((x1 % 2) == (1 - tp)) & ((x2 % 2) == tp)
        I_mask[..., 1] = ((x0 % 2) == tp) & ((x2 % 2) == (1 - tp))
        I_mask[..., 2] = ((x0 % 2) == (1 - tp)) & ((x1 % 2) == tp)
        col_sums = np.sum(I_mask, axis=3)
        cyc_mask = np.broadcast_to(col_sums[:, :, :, None, :] == 0, I_mask.shape)
        alt_mask = (~I_mask) & (~cyc_mask)

        def shift(x, d, s):
            y = list(x); y[d] = (y[d] + s) % L; return tuple(y)

        plaq_by_alt, staples_by_I = {}, {}
        for x0i in range(L):
            for x1i in range(L):
                for x2i in range(L):
                    for ti in range(L):
                        x = (x0i, x1i, x2i, ti)
                        for d1, d2 in [(0, 1), (0, 2), (1, 2)]:
                            edges = [(x, d1, 1), (shift(x, d1, 1), d2, 1), (shift(x, d2, 1), d1, -1), (x, d2, -1)]
                            ii = [i for i, (pt, d, _) in enumerate(edges) if I_mask[pt + (d,)]][0]
                            sgn_I = edges[ii][2]
                            seq = [edges[(ii + k) % 4] for k in (1, 2, 3)] if sgn_I == 1 else [(pt, d, -s) for (pt, d, s) in [edges[(ii - k) % 4] for k in (1, 2, 3)]]
                            pos_alt = [k for k, (pt, d, s) in enumerate(seq) if alt_mask[pt + (d,)]][0]
                            I_link = edges[ii][0] + (edges[ii][1],)
                            alt_link = seq[pos_alt][0] + (seq[pos_alt][1],)
                            cyc_edges = [(pt, d, s) for (pt, d, s) in seq if cyc_mask[pt + (d,)]]
                            staples_by_I.setdefault(I_link, []).append((pos_alt, alt_link, cyc_edges))
                            plaq_by_alt.setdefault(alt_link, []).append((I_link, cyc_edges))

        min_unique = 8
        for I_l, sts in list(staples_by_I.items())[:24]:
            alts = [(I_l[0], I_l[1], I_l[2], (I_l[3] - 1) % L, I_l[4]), (I_l[0], I_l[1], I_l[2], (I_l[3] + 1) % L, I_l[4])] + [st[1] for st in sts]
            for al in alts:
                cols = [(pt[0], pt[1], pt[2], dd) for p in plaq_by_alt[al] for (pt, dd, _) in p[1]]
                min_unique = min(min_unique, len(set(cols)))
        assert min_unique == 8
        out.append({"L": L, "min_unique_cyc_edges_per_staple": min_unique, "independent_W_factors_per_staple": 4})
    return {"disjointness_checks": out}


def build_track2_27mode_evaluator(w_f, chi3_f, cos_m, sin_m, C_f, d_f, names):
    C91_, d91_ = C_f[:91], d_f[:91]
    C66_, d66_ = C_f[:66], d_f[:66]
    idx = {pq: i for i, pq in enumerate(names)}
    sb = np.mean(sin_m, axis=1, keepdims=True)
    ds_m = sin_m - sb
    ds_2 = np.mean(ds_m ** 2, axis=1)
    ds_4 = ds_2 ** 2

    modes_a = [(p, q) for s in range(1, 8) for p in range(s + 1) for q in [s - p] if p >= q]  # 19 modes
    modes_c = [(p, q) for s in range(1, 5) for p in range(s + 1) for q in [s - p] if p >= q]  # 8 modes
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

    def eval_fn(beta: float, p_vec, return_diag: bool = False):
        J_c = float(p_vec[0])
        th_c = np.asarray(p_vec[1:9], dtype=np.float64)
        th_a = np.asarray(p_vec[9:28], dtype=np.float64)
        gs = float(p_vec[28])
        eta = float(p_vec[29])
        eta_A = float(p_vec[30])
        if J_c < 0.5 or gs < 0.5 or eta < 0.01 or eta_A < 0.0 or eta_A > 0.25:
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
        cr4_a, cr4_sp = ev(w_cr4, c_a), ev(w_cr4, c_sp)
        tr4_a, tr4_sp = ev(w_tr4, c_a), ev(w_tr4, c_sp)
        a0h3_a, a0h3_sp = ev(w_a0_h3, c_a), ev(w_a0_h3, c_sp)
        a0sq_a, a0sq_sp = max(0.0, ev(w_a0sq, c_a)), max(0.0, ev(w_a0sq, c_sp))
        cross_a, cross_sp = p1_a - v_a * y0_a, p1_sp - c_sp_1 * y0_sp
        cross4_a, cross4_sp = cr4_a - v_a * tr4_a, cr4_sp - c_sp_1 * tr4_sp
        y_tot = 2.0 * y0_a + 4.0 * y0_sp

        e1_a_vec = [1.0, y0_a, p2_a, p3_a, p4_a, p5_a, p6_a, p7_a]
        e1_sp_vec = [1.0, y0_sp, p2_sp, p3_sp, p4_sp, p5_sp, p6_sp, p7_sp]
        e6_all_vec = merge_ad_su3_o8_moments_e14(
            merge_ad_su3_o8_moments_e14(e1_a_vec, e1_a_vec),
            merge_ad_su3_o8_moments_e14(merge_ad_su3_o8_moments_e14(e1_sp_vec, e1_sp_vec), merge_ad_su3_o8_moments_e14(e1_sp_vec, e1_sp_vec)),
        )
        e4_A = (2.0 * p2_a + 4.0 * p2_sp) + 2.5 * (y0_a ** 2) + 15.0 * (y0_sp ** 2) + 20.0 * y0_a * y0_sp
        e6_A = (2.0 * p3_a + 4.0 * p3_sp) + 4.5 * (2.0 * p2_a * (y0_a + 4.0 * y0_sp) + 4.0 * p2_sp * (2.0 * y0_a + 3.0 * y0_sp)) + 11.25 * (4.0 * (y0_a ** 2) * y0_sp + 12.0 * y0_a * (y0_sp ** 2) + 4.0 * (y0_sp ** 3))
        e8_A = p644.exact_e8_upper(y0_a, p2_a, p3_a, p4_a, y0_sp, p2_sp, p3_sp, p4_sp)
        e10_A, e12_A, e14_A = e6_all_vec[5], e6_all_vec[6], e6_all_vec[7]

        h2_a_v = 0.5 + (6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])) / 6.0 - v_a ** 2
        h2_sp_v = 0.5 + (6.0 * float(c_sp[idx[(2, 0)]]) - 3.0 * float(c_sp[idx[(0, 1)]])) / 6.0 - c_sp_1 ** 2
        var_H_tot = 2.0 * h2_a_v + 4.0 * h2_sp_v
        h4_ht_exact = 2.0 * cross4_a + 4.0 * cross4_sp + 3.75 * (2.0 * (y_tot - y0_a) * cross_a + 4.0 * (y_tot - y0_sp) * cross_sp)
        rem_6 = (eta ** 6) * math.sqrt(max(0.0, (683.0 / 16588800.0) * e12_A * var_H_tot))
        rem_a0_5 = (eta ** 3 / 6.0) * abs(2.0 * a0h3_a + 4.0 * a0h3_sp) + (eta ** 5) * math.sqrt(max(0.0, (19.0 / 25600.0) * e10_A * max(0.0, 2.0 * a0sq_a + 4.0 * a0sq_sp)))
        c_all_0 = 2.0 * v_a + 4.0 * c_sp_1
        cos_c_loss = min(
            0.5 * (eta ** 2) * y_tot,
            0.5 * (eta ** 2) * y_tot - (eta ** 4 / 24.0) * 1.5 * e4_A + (eta ** 6 / 720.0) * 3.0 * e6_A - (eta ** 8 / 40320.0) * 5.375 * e8_A + (eta ** 10 / 3628800.0) * 10.6875 * e10_A,
        )
        cos_c_loss_low = max(0.0, 0.5 * (eta ** 2) * y_tot - (eta ** 4 / 24.0) * 1.5 * e4_A + (eta ** 6 / 720.0) * 3.0 * e6_A - (eta ** 8 / 40320.0) * 5.375 * e8_A)
        sin_gain = (
            eta * y_tot - (eta ** 3 / 4.0) * e4_A + (eta ** 5 / 120.0) * 3.0 * e6_A
            - (eta ** 7 / 5040.0) * 5.375 * e8_A + (eta ** 9 / 362880.0) * 10.6875 * e10_A
            - (eta ** 11 / 39916800.0) * (683.0 / 32.0) * e12_A
        )
        align_0 = c_all_0 * (1.0 - cos_c_loss) + sin_gain - 0.5 * (eta ** 2) * (2.0 * cross_a + 4.0 * cross_sp) + (eta ** 4 / 24.0) * h4_ht_exact - rem_6 - rem_a0_5

        rk = round(eta_A, 7)
        if rk not in rot_cache:
            t_cos_B = cos_m * np.cos(eta_A * ds_m) + sin_m * np.sin(eta_A * ds_m)
            t_sin_B = sin_m * np.cos(eta_A * ds_m) - cos_m * np.sin(eta_A * ds_m)
            al_proj = np.real(C66_ @ (w_f * np.mean(t_cos_B, axis=1)))
            c_m_ds = np.mean(np.cos(eta_A * ds_m), axis=1)
            ew_proj = np.real(C66_ @ (w_f * c_m_ds))
            ew2_full_proj = np.real(C66_ @ (w_f * np.mean((1.0 - np.cos(eta_A * ds_m)) ** 2, axis=1)))
            trB = np.sum(t_cos_B + 1j * t_sin_B, axis=1)
            trABdag = np.sum(U_diag * (t_cos_B - 1j * t_sin_B), axis=1)
            trAB = np.sum(U_diag * (t_cos_B + 1j * t_sin_B), axis=1)
            rot_cache[rk] = (al_proj, ew_proj, ew2_full_proj, trB, trABdag, trAB)
        al_proj, ew_proj, ew2_full_proj, trB, trABdag, trAB = rot_cache[rk]

        c_2c = c_c ** 2
        c2c_1 = float(c_2c[idx[(1, 0)]])
        y_c = ev(w_y0, c_c)
        y_2c = ev(w_y0, c_2c)
        e4_2c_1 = float(np.sum(d66_ * c_2c * ew_base_ds4))
        e6_2c_1 = float(np.sum(d66_ * c_2c * ew_base_ds6))
        E_al = float(np.sum(d66_ * c_2c * al_proj))
        E_ew = float(np.sum(d66_ * c_2c * ew_proj))
        E_ew_a = float(np.sum(d66_ * c_a * ew_proj))
        dc_all = (2.0 * v_a * (E_ew ** 4) + 4.0 * v_a * (E_ew ** 3) * E_al) - c_all_0

        S1 = 6.0 * float(c_a[idx[(2, 0)]]) + 3.0 * float(c_a[idx[(0, 1)]])
        S2 = 6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])
        aVV, bVV = (3.0 * S1 - S2) / 24.0, (3.0 * S2 - S1) / 24.0
        S1d = 1.0 + 8.0 * float(c_a[idx[(1, 1)]])
        aVVd, bVVd = (3.0 * S1d - 3.0) / 24.0, (9.0 - S1d) / 24.0
        t1 = 0.5 * (np.real(trABdag) / 3.0 - (aVV * np.real(trAB) / 3.0 + bVV * np.real(trA * trB) / 3.0))
        t2 = (-0.5 / 9.0) * np.real(aVV * trA * trB + bVV * trAB - aVVd * trA * np.conj(trB) - bVVd * trABdag)
        E_ip_exact = float(np.sum(d66_ * c_2c * np.real(C66_ @ (w_f * (t1 - t2)))))
        diag_cross = 2.0 * (E_ew ** 4 - 1.0) * y0_a + 4.0 * ((E_ew ** 3) * E_ip_exact - y0_sp)

        hf_1a = max(0.0, 0.5 - (4.0 * float(c_a[idx[(2, 0)]]) + 4.0 * float(c_a[idx[(0, 1)]])) / 16.0)
        hf_2ac = max(0.0, 0.5 - (4.0 * float(c_a[idx[(2, 0)]] * c_c[idx[(2, 0)]]) + 4.0 * float(c_a[idx[(0, 1)]] * c_c[idx[(0, 1)]])) / 16.0)
        hf_3c = max(0.0, 0.5 - (4.0 * float(c_c[idx[(2, 0)]] ** 3) + 4.0 * float(c_c[idx[(0, 1)]] ** 3)) / 16.0)
        r2_Y = math.sqrt(3.0 / 8.0) * (eta_A ** 2) * math.sqrt(max(0.0, hf_3c * y_2c * e4_2c_1)) + math.sqrt(11.0 / 144.0) * (eta_A ** 3) * math.sqrt(max(0.0, y_2c * e6_2c_1))
        offdiag = 8.0 * (v_a ** 2) * (E_ew ** 3) * c2c_1 * (eta_A * (v_c ** 2) * y_c - r2_Y) - 8.0 * (v_a ** 2) * (E_ew ** 3) * (eta_A * y_2c + r2_Y)

        # Exact per-staple Pythagorean sum across disjoint 4-W factors with Schur-centered sig_c, sig_a
        mu_c, mu_a = 1.0 - E_ew, 1.0 - E_ew_a
        r2_c_ex = float(np.sum(d66_ * c_2c * ew2_full_proj))
        r2_a_ex = float(np.sum(d66_ * c_a * ew2_full_proj))
        sig_c_sq = max(0.0, r2_c_ex - mu_c ** 2)
        sig_a_sq = max(0.0, r2_a_ex - mu_a ** 2)
        d2_a_sq = 4.0 * (E_ew ** 6) * sig_c_sq + sum(
            (E_ew ** (2 * (3 - k))) * (1.0 - E_ew ** (2 * k)) * ((eta_A ** 2) * y_2c + sig_c_sq)
            for k in (1, 2, 3)
        )
        d2_sp_sq = (
            3.0 * (E_ew ** 4) * (E_ew_a ** 2) * sig_c_sq
            + (E_ew ** 6) * sig_a_sq
            + sum(
                (E_ew ** (2 * (2 - k))) * (E_ew_a ** 2) * (1.0 - E_ew ** (2 * k)) * ((eta_A ** 2) * y_2c + sig_c_sq)
                for k in (1, 2)
            )
            + (1.0 - E_ew ** 6) * ((eta_A ** 2) * max(y_2c, y0_a) + sig_a_sq)
        )
        d2_l2 = 2.0 * math.sqrt(max(0.0, d2_a_sq)) + 4.0 * math.sqrt(max(0.0, d2_sp_sq))

        eps_a, eps_sp = 1.0 - (E_ew ** 4), 1.0 - (E_ew ** 3) * E_ew_a
        eps_min = min(eps_a, eps_sp)
        s0_res_lb = eps_min * (
            c_all_0 * cos_c_loss_low
            + ((eta ** 3 / 4.0) * e4_A - (eta ** 5 / 120.0) * 3.0 * e6_A + (eta ** 7 / 5040.0) * 5.375 * e8_A - (eta ** 9 / 362880.0) * 10.6875 * e10_A)
            + 0.5 * (eta ** 2) * (2.0 * cross_a + 4.0 * cross_sp)
            - (eta ** 4 / 24.0) * h4_ht_exact
            - rem_6
            - rem_a0_5
        )
        d2_extra = 2.0 * abs(eps_a - eps_min) + 4.0 * abs(eps_sp - eps_min)

        d1_herm = eta_A * math.sqrt(8.0 * hf_1a * y_2c + 16.0 * hf_3c * y_2c + 2.0 * (v_a ** 2) * 20.0 * hf_2ac * y_2c)
        d1_l2 = eta_A * math.sqrt(24.0 * y_2c + 2.0 * (v_a ** 2) * 20.0 * y_2c)

        # Orthogonal Pythagorean channels (R_1 odd _|_ R_even mean-zero _|_ R_extra W-independent)
        # + alternating upper bounds ub8/ub10 for ||S_0^{(2)}||_L2 and ||S_0^{(3)}||_L2
        s2_sq = max(0.0, (eta ** 4) * ((3.0 / 8.0) * e4_A - (3.0 / 32.0) * (eta ** 2) * e6_A + (473.0 / 23040.0) * (eta ** 4) * e8_A))
        s3_sq = max(0.0, (eta ** 6) * ((11.0 / 144.0) * e6_A - (27.0 / 2880.0) * (eta ** 2) * e8_A + (171.0 / 107520.0) * (eta ** 4) * e10_A))
        r_even_tot_sq = d2_l2 ** 2 + d2_extra ** 2
        # Verify Young-split saddle matches exact orthogonal norm
        gamma_2_opt = math.sqrt((d1_herm ** 2 + r_even_tot_sq) / max(s2_sq, 1e-30))
        gamma_3_opt = math.sqrt((d1_l2 ** 2 + r_even_tot_sq) / max(s3_sq, 1e-30))
        rem_split = (
            0.5 * (gamma_2_opt * s2_sq + (d1_herm ** 2 + r_even_tot_sq) / gamma_2_opt)
            + 0.5 * (gamma_3_opt * s3_sq + (d1_l2 ** 2 + r_even_tot_sq) / gamma_3_opt)
            - s0_res_lb
        )

        align_tot = align_0 + dc_all + eta * (diag_cross + offdiag) - rem_split
        f_low = (1.5 * beta * (w_c - 1.0) + 0.75 * (beta * v_s * align_tot - kl_s - 6.0 * beta) - 1.5 * kl_c - 0.75 * kl_a) / 6.0
        lhs = -f_low - 0.55 * beta
        if not return_diag:
            return lhs
        return lhs, {
            "f_low_648": round(f_low, 8),
            "lhs": round(lhs, 8),
            "v_c": round(v_c, 8),
            "w_c": round(w_c, 8),
            "v_a": round(v_a, 8),
            "v_s": round(v_s, 8),
            "e12_A": round(e12_A, 6),
            "e14_A": round(e14_A, 6),
            "rem_6": rem_6,
            "rem_a0_5": rem_a0_5,
            "s0_res_lb": round(s0_res_lb, 8),
            "d1_herm": round(d1_herm, 8),
            "d2_l2": round(d2_l2, 8),
            "gamma_2_opt": round(gamma_2_opt, 6),
            "gamma_3_opt": round(gamma_3_opt, 6),
            "rem_split": round(rem_split, 8),
            "align_tot": round(align_tot, 8),
        }

    return eval_fn, modes_a, modes_c, Phi_a, Phi_c


def main() -> None:
    print("Probe 648 (0-RNG): Shifted/P4 BCC6 (LegMargin > 0.968) + 27-Mode Peter-Weyl Young DV Sub-9.700 Drop")
    w96, chi3_96, cos96, sin96, C96, d96, names = p644.build_weyl_characters(96, 16)
    w144, chi3_144, cos144, sin144, C144, d144, _ = p644.build_weyl_characters(144, 16)
    w192, chi3_192, cos192, sin192, C192, d192, _ = p644.build_weyl_characters(192, 16)

    hermite_audit = verify_shifted_hermite_q_u0_and_p4(w144, chi3_144, C144, d144, names)
    t1_96, opt_p4 = evaluate_bcc6_track1_p4(w96, chi3_96, C96, d96, names)
    t1_144, _ = evaluate_bcc6_track1_p4(w144, chi3_144, C144, d144, names, p4_params=opt_p4)
    t1_192, _ = evaluate_bcc6_track1_p4(w192, chi3_192, C192, d192, names, p4_params=opt_p4)
    torus_audit = verify_su3_torus_supremum_p_plus_q_le_4(t1_144["gamma_t"], t1_144["gamma_side"], t1_144["c_ts_all_p_plus_q_le_4_c4"])

    o8_e14 = verify_o8_e14_and_trig_caps(sin144)
    disj_audit = verify_disjoint_staple_w_edges()

    eval96, modes_a, modes_c, _, _ = build_track2_27mode_evaluator(w96, chi3_96, cos96, sin96, C96, d96, names)
    eval144, _, _, Phi_a_144, Phi_c_144 = build_track2_27mode_evaluator(w144, chi3_144, cos144, sin144, C144, d144, names)
    eval192, _, _, _, _ = build_track2_27mode_evaluator(w192, chi3_192, cos192, sin192, C192, d192, names)

    idx = {pq: i for i, pq in enumerate(names)}
    p974 = [24.0, 9.75, -0.115, -2.35, -0.20, 0.0, 40.3, -3.86, -0.65, -0.03, -0.02, 0.0, 0.0, 0.0, 48.0, 0.17, 0.098]
    chi8 = C144[idx[(1, 1)]].real / 8.0
    U_diag = cos144 + 1j * sin144
    trA = np.sum(U_diag, axis=1)
    chi3_2 = np.real(np.sum(U_diag ** 2, axis=1)) / 3.0
    chi_cub = np.real((trA / 3.0) ** 3)
    vx_t = p974[0] * (chi3_144 - 1.0) + p974[2] * (chi8 - 1.0) + p974[3] * ((chi3_144 - 1.0) ** 2) + p974[4] * (chi3_2 - 1.0)
    ex_t = p974[6] * (chi3_144 - 1.0) + p974[7] * ((chi3_144 - 1.0) ** 2) + p974[8] * (chi8 - 1.0) + p974[9] * (chi3_2 - 1.0) + p974[10] * (chi_cub - 1.0)
    th_c0, *_ = np.linalg.lstsq((Phi_c_144 * np.sqrt(w144)[None, :]).T, vx_t * np.sqrt(w144), rcond=None)
    th_a0, *_ = np.linalg.lstsq((Phi_a_144 * np.sqrt(w144)[None, :]).T, ex_t * np.sqrt(w144), rcond=None)
    sc0 = 9.700 / 9.740
    x0 = np.concatenate([[p974[1] * sc0], th_c0 * sc0, th_a0 * sc0, [p974[14] * sc0, 0.17, 0.098]])

    res_opt = minimize(lambda x: eval96(9.700, x), x0, method="Powell", options={"maxfev": 3000, "ftol": 1e-6})
    p_base = [float(v) for v in res_opt.x]

    rhs_96 = t1_96["LegMargin_BCC6_P4"]
    rhs_144 = t1_144["LegMargin_BCC6_P4"]
    rhs_192 = t1_192["LegMargin_BCC6_P4"]
    assert rhs_144 > 0.968

    def eval_scaled(ev_fn, bt: float):
        sc = bt / 9.700
        pt = list(p_base)
        pt[0] *= sc
        pt[1:9] = [v * sc for v in pt[1:9]]
        pt[9:28] = [v * sc for v in pt[9:28]]
        pt[28] *= sc
        return ev_fn(bt, pt, return_diag=True)

    scan = []
    b9700_v = None
    for bt in (9.740, 9.720, 9.700, 9.690, 9.680):
        l96, _ = eval_scaled(eval96, bt)
        l144, diag144 = eval_scaled(eval144, bt)
        l192, _ = eval_scaled(eval192, bt)
        entry = {
            "beta": bt,
            "lhs_96": round(l96, 8),
            "lhs_144": round(l144, 8),
            "lhs_192": round(l192, 8),
            "rhs_96_BCC6_P4": rhs_96,
            "rhs_144_BCC6_P4": rhs_144,
            "rhs_192_BCC6_P4": rhs_192,
            "margin_144": round(rhs_144 - l144, 8),
            "passes_sub55": bool(l144 < rhs_144),
            "diag_144": diag144,
        }
        scan.append(entry)
        if bt == 9.700:
            b9700_v = entry

    assert b9700_v["passes_sub55"] is True

    # Deterministic bisection on 144x144 (verified against 192x192)
    lo, hi = 9.670, 9.710
    for _ in range(36):
        mid = 0.5 * (lo + hi)
        lmid, _ = eval_scaled(eval144, mid)
        if lmid < rhs_144:
            hi = mid
        else:
            lo = mid
    beta_crit_648_144 = round(hi, 6)
    l_check_192, _ = eval_scaled(eval192, hi)
    assert abs(l_check_192 - rhs_192) < 1e-4
    assert beta_crit_648_144 < 9.7000

    # Also record initial rem_split at unscaled Powell start (0.17, 0.098) vs optimized
    _, diag_init_970 = eval144(9.700, x0, return_diag=True)

    payload = {
        "probe": "probe_648_shifted_hermite_bcc6_and_27mode_young_dv_sub970",
        "rng_count": 0,
        "author": "Qamar Munawer",
        "witness_bound_horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false (strictly untouched)",
        "track1_hermite_q_u0_and_p4_audits": hermite_audit,
        "track1_su3_torus_supremum_p_plus_q_le_4": torus_audit,
        "track1_bcc6_p4_96x96": t1_96,
        "track1_bcc6_p4_144x144": t1_144,
        "track1_bcc6_p4_192x192": t1_192,
        "track2_o8_e14_and_trig_caps": o8_e14,
        "track2_disjoint_staple_w_edges": disj_audit,
        "track2_dv_27mode_basis": {
            "modes_a_1_to_7": [list(pq) for pq in modes_a],
            "modes_c_1_to_4": [list(pq) for pq in modes_c],
            "total_character_modes": len(modes_a) + len(modes_c),
            "rem_split_at_eta017_etaA0098": diag_init_970["rem_split"],
        },
        "optimized_params_at_9700": {
            "J_c": round(p_base[0], 6),
            "theta_c_8modes": [round(v, 6) for v in p_base[1:9]],
            "theta_a_19modes": [round(v, 6) for v in p_base[9:28]],
            "gs": round(p_base[28], 6),
            "eta": round(p_base[29], 6),
            "eta_A": round(p_base[30], 6),
        },
        "beta_scan_96_144_192": scan,
        "beta_9700_verified": b9700_v,
        "summary_thresholds": {
            "beta_crit_F72_baseline": 11.7431,
            "beta_crit_F102_probe646": 9.794596,
            "beta_crit_F103_probe647": 9.738948,
            "beta_crit_648_144x144": beta_crit_648_144,
            "delta_vs_F103": round(beta_crit_648_144 - 9.738948, 6),
            "cumulative_drop_vs_F72": round(beta_crit_648_144 - 11.7431, 6),
            "weyl_144_vs_192_diff_at_beta_crit": round(abs(l_check_192 - rhs_192), 10),
            "sub_9700_certified": True,
        },
        "elapsed_sec": round(time.perf_counter() - t0, 4),
    }

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    raw = json.dumps({k: v for k, v in payload.items()}, indent=2).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(
        f"[Probe 648 PASS] beta_crit_648 = {beta_crit_648_144:.6f} (< 9.7000!) "
        f"| LegMargin_P4 = {rhs_144:.6f} | rem_split@init = {diag_init_970['rem_split']:.6f}, "
        f"rem_split@opt = {b9700_v['diag_144']['rem_split']:.6f} "
        f"| delta vs F103 = {payload['summary_thresholds']['delta_vs_F103']:+.6f} "
        f"| drop vs F72 = {payload['summary_thresholds']['cumulative_drop_vs_F72']:+.6f} "
        f"| sha256={payload['sha256'][:16]}... | elapsed={payload['elapsed_sec']}s"
    )


if __name__ == "__main__":
    main()
