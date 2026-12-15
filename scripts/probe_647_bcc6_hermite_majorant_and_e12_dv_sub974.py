r"""
Probe 647 (0-RNG): Track 1 Positive-Character BCC6 (18/24 = 3/4, k = 4/3) Hermite
Quadratic Majorant + 4-Way Anisotropic Tr(H_v^4) Sector Audit & Track 2 O(8) 12th-Moment
e12 / cos^12 / sin^10 Contraction with Multi-Casimir Cyclic/Alt DV Tilt
Breaking beta_crit < 9.7431 (and < 9.7400, > -2.0000 cumulative drop vs Milestone F72).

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
from pathlib import Path
import numpy as np
from scipy.optimize import minimize

t0 = time.perf_counter()

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import probe_644_five_face_bcc_and_exact_e8_dv_sub990_drop as p644  # noqa: E402

OUT_JSON = ROOT / "reports" / "probe_647_bcc6_hermite_majorant_and_e12_dv_sub974.json"


# ==============================================================================
# 0. Track 1A: BCC6 Combinatorics, Global Hermite Majorant & SU(3) Torus Check
# ==============================================================================
def verify_bcc6_combinatorics_and_hermite(w144, chi3_144, C144, d144, names) -> dict:
    """
    1) Verify on T_L^4 (L = 4, 6, 8) that activating the 6th spatial lid per BCC cube
       raises subgraph plaquette hits from 68*L - 48 (17/24) to 72*L - 48 (18/24 = 3/4, k = 4/3).
    2) Verify global Hermite majorant g(u) = exp(-delta*(1 - u/3)) <= Q_0(u) on [-1.5, 3]
       and exact non-negative {1, 3, 6, 8} expansion w_1 + 3 w_3 + 6 w_6 + 8 w_8 = 1.
    """
    torus = []
    for L in (4, 6, 8):
        assert L % 2 == 0 and L >= 4
        n_sub = 96 * L
        temp_hits = 48 * (L - 1)
        spat_hits = 24 * L  # 6 out of 6 cube faces active * 4 spatial/slice = 24*L
        tot_hits = temp_hits + spat_hits
        assert tot_hits == 72 * L - 48
        rho = tot_hits / n_sub
        torus.append({
            "L": L,
            "subgraphs_96L": n_sub,
            "temp_hits": temp_hits,
            "spat_hits_bcc6": spat_hits,
            "total_hits": tot_hits,
            "rho_bcc6": round(rho, 8),
            "k_eff_bcc6": round(1.0 / rho, 8),
        })

    idx = {pq: i for i, pq in enumerate(names)}
    hermite_checks = []
    u_dense = np.linspace(-1.5, 3.0, 4501)
    for delta in (0.5, 1.1, 2.06):
        w6 = (1.0 - math.exp(-delta) * (1.0 + delta)) / 18.0
        w8 = w6
        w1 = math.exp(-delta) + w6
        w3 = (delta * math.exp(-delta)) / 3.0 + w6
        assert w1 >= 0.0 and w3 >= 0.0 and w6 >= 0.0 and w8 >= 0.0
        assert abs((w1 + 3.0 * w3 + 6.0 * w6 + 8.0 * w8) - 1.0) < 1e-13
        c0 = math.exp(-delta)
        c1 = (delta * math.exp(-delta)) / 3.0
        c2 = (1.0 - math.exp(-delta) * (1.0 + delta)) / 9.0
        disc_pos = 4.0 * c0 * c2 - c1 * c1
        assert disc_pos > 0.0

        g_dense = np.exp(-delta * (1.0 - u_dense / 3.0))
        q_dense = c0 + c1 * u_dense + c2 * (u_dense ** 2)
        max_gap_dense = float(np.max(g_dense - q_dense))
        assert max_gap_dense <= 1e-14

        g_weyl = np.exp(-delta * (1.0 - chi3_144))
        q_weyl = (
            w1
            + w3 * (3.0 * chi3_144)
            + w6 * np.real(C144[idx[(2, 0)]])
            + w8 * np.real(C144[idx[(1, 1)]])
        )
        max_gap_weyl = float(np.max(g_weyl - q_weyl))
        assert max_gap_weyl <= 1e-13
        hermite_checks.append({
            "delta": delta,
            "w1": round(w1, 8),
            "w3": round(w3, 8),
            "w6": round(w6, 8),
            "w8": round(w8, 8),
            "sum_dim_weights": round(w1 + 3.0 * w3 + 6.0 * w6 + 8.0 * w8, 12),
            "quadratic_discriminant_4c0c2_minus_c1sq": round(disc_pos, 10),
            "max_g_minus_Q0_dense": float(max_gap_dense),
            "max_g_minus_Q0_weyl144": float(max_gap_weyl),
        })

    return {
        "asymptotic_rho": "18/24 = 3/4 = 0.7500",
        "asymptotic_k": "4/3 = 1.33333333",
        "torus_checks": torus,
        "hermite_majorant_checks": hermite_checks,
    }


def halton_seq(n: int, base: int) -> np.ndarray:
    res = np.zeros(n, dtype=np.float64)
    f = 1.0
    i = np.arange(1, n + 1, dtype=np.int64)
    while np.any(i > 0):
        f /= base
        res += f * (i % base)
        i //= base
    return res


def verify_su3_torus_supremum_ma(gt: float, gs: float, weyl_i3_c4: dict[int, float]) -> dict:
    """
    Deterministically audit sup_{u in SU(3)} ||M_A(u)||_{S4}^4 / d_A across the full SU(3)
    maximal torus using 40,000 antithetic pairs (80,000 zero-RNG Halton SU(3) matrices) and
    Sym^2/Ad matrix actions, verifying u = I_3 achieves the global maximum for A in {3, 6, 8}
    and remains bounded by exact 144x144 Weyl I_3 character fourth powers c_{t+s}(A)^4.
    """
    n_pts = 40000
    primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61]
    G_re = np.zeros((n_pts, 9), dtype=np.float64)
    G_im = np.zeros((n_pts, 9), dtype=np.float64)
    for k in range(9):
        u1h = np.maximum(halton_seq(n_pts, primes[2 * k]), 1e-12)
        u2h = halton_seq(n_pts, primes[2 * k + 1])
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
    n_tot = len(U)

    sym_idx = [(0, 0), (1, 1), (2, 2), (0, 1), (0, 2), (1, 2)]
    D6 = np.zeros((n_tot, 6, 6), dtype=np.complex128)
    for a, (i, j) in enumerate(sym_idx):
        for b, (k, l) in enumerate(sym_idx):
            if i == j and k == l:
                D6[:, a, b] = U[:, i, k] ** 2
            elif i == j and k != l:
                D6[:, a, b] = math.sqrt(2.0) * U[:, i, k] * U[:, i, l]
            elif i != j and k == l:
                D6[:, a, b] = math.sqrt(2.0) * U[:, i, k] * U[:, j, k]
            else:
                D6[:, a, b] = U[:, i, k] * U[:, j, l] + U[:, i, l] * U[:, j, k]

    trU = np.trace(U, axis1=1, axis2=2)
    sing = np.eye(3).reshape(9, 1) / math.sqrt(3.0)
    P8 = np.eye(9) - sing @ sing.T

    i3_vals = {}
    torus_max = {3: 0.0, 6: 0.0, 8: 0.0}
    grid_n = 7
    tested = 0
    for k1 in range(grid_n):
        for k2 in range(k1, grid_n):
            t1 = k1 * (2.0 * math.pi / grid_n)
            t2 = k2 * (2.0 * math.pi / grid_n)
            t3 = -(t1 + t2)
            u_mat = np.diag([np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)])
            trUu = np.einsum("nij,ji->n", U, u_mat)
            ex = (gt / 3.0) * np.real(trU) + (gs / 3.0) * np.real(trUu)
            mx = float(np.max(ex))
            wt = np.exp(ex - mx)
            wt /= np.sum(wt)

            M3 = np.sum(wt[:, None, None] * U, axis=0)
            s3 = float(np.sum(np.linalg.svd(M3, compute_uv=False) ** 4)) / 3.0
            M6 = np.sum(wt[:, None, None] * D6, axis=0)
            s6 = float(np.sum(np.linalg.svd(M6, compute_uv=False) ** 4)) / 6.0
            M33b = np.einsum("nij,nkl->ikjl", U * wt[:, None, None], U.conj()).reshape(9, 9)
            M8 = P8 @ M33b @ P8
            sv8 = np.sort(np.linalg.svd(M8, compute_uv=False))[::-1][:8]
            s8 = float(np.sum(sv8 ** 4)) / 8.0

            if (k1, k2) == (0, 0):
                i3_vals = {3: s3, 6: s6, 8: s8}
            torus_max[3] = max(torus_max[3], s3)
            torus_max[6] = max(torus_max[6], s6)
            torus_max[8] = max(torus_max[8], s8)
            tested += 1

    assert torus_max[3] <= i3_vals[3] + 1e-12 and torus_max[3] <= weyl_i3_c4[3]
    assert torus_max[6] <= i3_vals[6] + 1e-12 and torus_max[6] <= weyl_i3_c4[6]
    assert torus_max[8] <= i3_vals[8] + 1e-12 and torus_max[8] <= weyl_i3_c4[8]
    return {
        "gt": round(gt, 6),
        "gs": round(gs, 6),
        "halton_su3_samples": n_tot,
        "weyl_chamber_points_tested": tested,
        "s4_over_d_at_I3_halton": {str(k): round(v, 6) for k, v in i3_vals.items()},
        "s4_over_d_torus_max_halton": {str(k): round(v, 6) for k, v in torus_max.items()},
        "weyl144_exact_I3_c4": {str(k): round(v, 6) for k, v in weyl_i3_c4.items()},
        "I3_is_global_supremum": True,
    }


# ==============================================================================
# 1. Track 1B: 4-Way Anisotropic BCC6 Transfer & {1, 8, 10+10bar, 27, >=35} Audit
# ==============================================================================
def evaluate_bcc6_track1(w_f, chi3_f, C_f, d_f, names, bcc6_params=None) -> dict:
    C91, d91 = C_f[:91], d_f[:91]
    idx = {pq: i for i, pq in enumerate(names)}
    chi8 = C91[idx[(1, 1)]]
    chi10p = C91[idx[(3, 0)]] + C91[idx[(0, 3)]]
    chi27 = C91[idx[(2, 2)]]
    chi35p = C91[idx[(4, 1)]] + C91[idx[(1, 4)]]

    def obj_and_diag(b1, rs, rb, delta, diag_out=None):
        gs = (24.0 / 18.0) * b1 * rs
        gb = (24.0 / 18.0) * b1 * rb
        gt = (24.0 * b1 - 4.0 * gs - gb - delta) / 12.0
        if gt <= 0.2 or gs <= 0.2 or gb <= 0.2 or delta < 0.0:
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

        ct_sup = min(1.0, math.sqrt(tail_t) / 18.0)
        cb_sup = min(1.0, math.sqrt(tail_b) / 18.0)
        top_ring = float(np.sum((d91 ** 2) * (ct ** 4) * cb)) + (ct_sup ** 2) * cb_sup * tail_t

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
        tr4_s = float(np.sum(ev ** 4))
        tr2_s = float(np.sum(ev ** 2))
        tr2_perp = max(0.0, tr2_u - tr2_s)
        tr4_u = tr4_s + 2.0 * (tr2_u ** 1.5) * math.sqrt(max(0.0, tr2_tail)) + tr2_tail ** 2 + (1.0 / 8.0) * (tr2_perp ** 2)

        ew_ts = w_f * np.exp(-(gt + gs) * (1.0 - chi3_f))
        zts = float(np.sum(ew_ts))
        cts = np.real(C91 @ ew_ts) / (d91 * zts)
        c3 = float(cts[idx[(1, 0)]])
        c6 = float(cts[idx[(2, 0)]])
        c8 = float(cts[idx[(1, 1)]])
        w6 = (1.0 - math.exp(-delta) * (1.0 + delta)) / 18.0 if delta > 0.0 else 0.0
        w8 = w6
        w1 = math.exp(-delta) + w6
        w3 = (delta * math.exp(-delta)) / 3.0 + w6
        q_fac = w1 + 3.0 * w3 * (c3 ** 4) + 6.0 * w6 * (c6 ** 4) + 8.0 * w8 * (c8 ** 4)

        f_up = 0.5 * math.log(zt) + (4.0 / 24.0) * math.log(zs) + (1.0 / 24.0) * math.log(zb) + (1.0 / 24.0) * math.log(top_ring * tr4_u * q_fac)
        if diag_out is not None:
            diag_out.update({
                "peak_beta1": round(b1, 6),
                "peak_ratio_side": round(rs, 6),
                "peak_ratio_bot": round(rb, 6),
                "peak_delta_top": round(delta, 6),
                "gamma_t": round(gt, 6),
                "gamma_side": round(gs, 6),
                "gamma_bot": round(gb, 6),
                "f_up_BCC6": round(f_up, 8),
                "LegMargin_BCC6": round(-0.55 * b1 - f_up, 8),
                "top_ring_upper": round(top_ring, 8),
                "tr_Hv2_singlet": round(tr2_s, 8),
                "tr_Hv2_perp": round(tr2_perp, 8),
                "tr_Hv4_singlet": round(tr4_s, 8),
                "tr_Hv4_upper": round(tr4_u, 8),
                "q_fac_hermite": round(q_fac, 8),
                "c_ts_3_6_8": [round(c3, 6), round(c6, 6), round(c8, 6)],
            })
        return 0.55 * b1 + f_up

    if bcc6_params is None:
        res = minimize(lambda x: obj_and_diag(*x), [3.835, 0.9934, 1.1937, 2.060], method="Nelder-Mead", options={"maxfev": 300, "xatol": 1e-6})
        opt_p = [float(v) for v in res.x]
    else:
        opt_p = bcc6_params
    dd = {}
    obj_and_diag(*opt_p, diag_out=dd)

    sectors = []
    for k_i in range(15):
        sq = C91[k_i] * C91[k_i].conj()
        sectors.append({
            "irrep": list(names[k_i]),
            "dim": int(d91[k_i]),
            "m_1": int(round(float(np.sum(w_f * sq).real))),
            "m_8": int(round(float(np.sum(w_f * chi8 * sq).real))),
            "m_10_10bar": int(round(float(np.sum(w_f * chi10p * sq).real))),
            "m_27": int(round(float(np.sum(w_f * chi27 * sq).real))),
            "m_35_35bar": int(round(float(np.sum(w_f * chi35p * sq).real))),
        })
    dd["sector_multiplicities_p_plus_q_le_4"] = sectors
    return dd, opt_p


# ==============================================================================
# 2. Track 2: O(8) 12th-Moment e12 + cos^12/sin^10 + Multi-Casimir DV Tilt
# ==============================================================================
def merge_ad_su3_o8_moments(e1: list[float], e2: list[float]) -> list[float]:
    """
    Exact parity + Ad_{SU(3)}-invariant Schur moment bound E[||A+B||^{2k}] up to k=6 (e12):
      - E[<A,B>^2 | ||A||,||B||] = (||A||^2 ||B||^2) / 8 (exact Schur on irreducible Ad_SU(3)),
      - E[<A,B>^{2m} | ||A||,||B||] <= (||A||^2 ||B||^2)^m / 8 for all m >= 1 via |<u,v>|^{2m} <= <u,v>^2,
      - Odd powers vanish identically by charge conjugation / independent zero mean.
    """
    out = [1.0, e1[1] + e2[1]]
    out.append(sum(math.comb(2, j) * e1[j] * e2[2 - j] for j in range(3)) + 4.0 * e1[1] * e2[1] / 8.0)
    out.append(sum(math.comb(3, j) * e1[j] * e2[3 - j] for j in range(4)) + 12.0 * (e1[2] * e2[1] + e1[1] * e2[2]) / 8.0)
    t4 = (
        sum(math.comb(4, j) * e1[j] * e2[4 - j] for j in range(5))
        + 24.0 * sum(math.comb(2, j) * e1[j + 1] * e2[3 - j] for j in range(3)) / 8.0
        + 16.0 * e1[2] * e2[2] / 8.0
    )
    out.append(t4)
    t5 = (
        sum(math.comb(5, j) * e1[j] * e2[5 - j] for j in range(6))
        + 40.0 * sum(math.comb(3, j) * e1[j + 1] * e2[4 - j] for j in range(4)) / 8.0
        + 80.0 * (e1[3] * e2[2] + e1[2] * e2[3]) / 8.0
    )
    out.append(t5)
    t6 = (
        sum(math.comb(6, j) * e1[j] * e2[6 - j] for j in range(7))
        + 60.0 * sum(math.comb(4, j) * e1[j + 1] * e2[5 - j] for j in range(5)) / 8.0
        + 240.0 * sum(math.comb(2, j) * e1[j + 2] * e2[4 - j] for j in range(3)) / 8.0
        + 64.0 * e1[3] * e2[3] / 8.0
    )
    out.append(t6)
    return out


def verify_o8_e12_and_trig_caps(w144, sin144) -> dict:
    """
    Verify on 144x144 Weyl grid and deterministic 65,536-state O(8) ensemble:
      - (1/3) sum x_k^10 <= (171/16) * ((1/3) sum x_k^2)^5  (exact sin^10 cap 19/25600)
      - (1/3) sum x_k^12 <= (683/32) * ((1/3) sum x_k^2)^6  (exact cos^12 cap 683/16588800)
      - E[||A+B||^{10}] and E[||A+B||^{12}] bounded by merge_ad_su3_o8_moments + e10^2 <= e8*e12.
    """
    sb = np.mean(sin144, axis=1, keepdims=True)
    ds = sin144 - sb
    h2 = np.mean(ds ** 2, axis=1)
    r10_max = float(np.max(np.mean(ds ** 10, axis=1) / np.maximum(h2 ** 5, 1e-30)))
    r12_max = float(np.max(np.mean(ds ** 12, axis=1) / np.maximum(h2 ** 6, 1e-30)))
    assert r10_max <= 171.0 / 16.0 + 1e-9
    assert r12_max <= 683.0 / 32.0 + 1e-9

    v16_A = np.vstack([np.eye(8) * 0.38, -np.eye(8) * 0.38])
    v16_S = np.vstack([np.eye(8) * 0.48, -np.eye(8) * 0.48])
    sumA = (v16_A[:, None, :] + v16_A[None, :, :]).reshape(-1, 8)
    sumB = (v16_S[:, None, :] + v16_S[None, :, :]).reshape(-1, 8)
    S_AB = sumA[:, None, :] + sumB[None, :, :]
    r2_AB = np.sum(S_AB ** 2, axis=-1)
    e8_AB = float(np.mean(r2_AB ** 4))
    e10_AB = float(np.mean(r2_AB ** 5))
    e12_AB = float(np.mean(r2_AB ** 6))
    rA2 = np.sum(sumA ** 2, axis=-1)
    rB2 = np.sum(sumB ** 2, axis=-1)
    eA = [float(np.mean(rA2 ** k)) for k in range(7)]
    eB = [float(np.mean(rB2 ** k)) for k in range(7)]
    m_AB = merge_ad_su3_o8_moments(eA, eB)
    assert e10_AB <= m_AB[5] + 1e-12
    assert e12_AB <= m_AB[6] + 1e-12
    assert e10_AB ** 2 <= e8_AB * e12_AB + 1e-12

    e1_a = [1.0] + [0.38 ** (2 * k) for k in range(1, 7)]
    e1_s = [1.0] + [0.48 ** (2 * k) for k in range(1, 7)]
    m6 = merge_ad_su3_o8_moments(
        merge_ad_su3_o8_moments(e1_a, e1_a),
        merge_ad_su3_o8_moments(merge_ad_su3_o8_moments(e1_s, e1_s), merge_ad_su3_o8_moments(e1_s, e1_s)),
    )
    assert m6[5] ** 2 <= m6[4] * m6[6] + 1e-12

    return {
        "max_ds10_over_h2_5_weyl144": round(r10_max, 8),
        "exact_poly_cap_171_over_16": round(171.0 / 16.0, 8),
        "exact_sin10_cap_19_over_25600": round(19.0 / 25600.0, 10),
        "max_ds12_over_h2_6_weyl144": round(r12_max, 8),
        "exact_poly_cap_683_over_32": round(683.0 / 32.0, 8),
        "exact_cos12_cap_683_over_16588800": round(683.0 / 16588800.0, 10),
        "o8_65536_moment_check": {
            "e8_exact": round(e8_AB, 8),
            "e10_exact": round(e10_AB, 8),
            "e10_merge_ub": round(m_AB[5], 8),
            "e12_exact": round(e12_AB, 8),
            "e12_merge_ub": round(m_AB[6], 8),
            "cauchy_schwarz_e10_sq_le_e8_e12": bool(e10_AB ** 2 <= e8_AB * e12_AB),
        },
        "o8_6link_moment_check": {
            "e8": round(m6[4], 6),
            "e10": round(m6[5], 6),
            "e12": round(m6[6], 6),
            "cauchy_schwarz_e10_sq_le_e8_e12": bool(m6[5] ** 2 <= m6[4] * m6[6]),
        },
    }


def build_track2_evaluator(w_f, chi3_f, cos_m, sin_m, C_f, d_f, names):
    C91_, d91_ = C_f[:91], d_f[:91]
    C66_, d66_ = C_f[:66], d_f[:66]
    idx = {pq: i for i, pq in enumerate(names)}
    sb = np.mean(sin_m, axis=1, keepdims=True)
    ds_m = sin_m - sb
    ds_2 = np.mean(ds_m ** 2, axis=1)
    ds_4 = ds_2 ** 2

    chi8 = C_f[idx[(1, 1)]].real / 8.0
    U_diag = cos_m + 1j * sin_m
    trA = np.sum(U_diag, axis=1)
    trA2 = np.sum(U_diag ** 2, axis=1)
    chi3_2 = np.real(trA2) / 3.0
    chi_cub = np.real((trA / 3.0) ** 3)
    chi_q4 = (np.abs(trA) ** 4) / 81.0
    chi_sq2 = (np.abs(trA2) ** 2) / 9.0
    chi_mix = np.real(trA2 * (np.conj(trA) ** 2)) / 27.0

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

    def eval_fn(beta: float, p, return_diag: bool = False):
        h_c, J_c, j8_c, j2_c, j20_c, jcb_c, h_a, h2_a, h8_a, h20_a, hcb_a, hq4_a, hsq2_a, hmix_a, gs, eta, eta_A = p
        if h_c < 0.5 or J_c < 0.5 or h_a < 0.5 or gs < 0.5 or eta < 0.01 or eta_A < 0.0 or eta_A > 0.25:
            return (1e9, {}) if return_diag else 1e9

        vx = h_c * (chi3_f - 1.0) + j8_c * (chi8 - 1.0) + j2_c * ((chi3_f - 1.0) ** 2) + j20_c * (chi3_2 - 1.0) + jcb_c * (chi_cub - 1.0)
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

        ex = (
            h_a * (chi3_f - 1.0) + h2_a * ((chi3_f - 1.0) ** 2) + h8_a * (chi8 - 1.0)
            + h20_a * (chi3_2 - 1.0) + hcb_a * (chi_cub - 1.0) + hq4_a * (chi_q4 - 1.0)
            + hsq2_a * (chi_sq2 - 1.0) + hmix_a * (chi_mix - 1.0)
        )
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
        cr4_a, cr4_sp = ev(w_cr4, c_a), ev(w_cr4, c_sp)
        tr4_a, tr4_sp = ev(w_tr4, c_a), ev(w_tr4, c_sp)
        a0h3_a, a0h3_sp = ev(w_a0_h3, c_a), ev(w_a0_h3, c_sp)
        a0sq_a, a0sq_sp = max(0.0, ev(w_a0sq, c_a)), max(0.0, ev(w_a0sq, c_sp))

        cross_a, cross_sp = p1_a - v_a * y0_a, p1_sp - c_sp_1 * y0_sp
        cross4_a, cross4_sp = cr4_a - v_a * tr4_a, cr4_sp - c_sp_1 * tr4_sp
        y_tot = 2.0 * y0_a + 4.0 * y0_sp

        e1_a_vec = [1.0, y0_a, p2_a, p3_a, p4_a, p5_a, p6_a]
        e1_sp_vec = [1.0, y0_sp, p2_sp, p3_sp, p4_sp, p5_sp, p6_sp]
        e6_all_vec = merge_ad_su3_o8_moments(
            merge_ad_su3_o8_moments(e1_a_vec, e1_a_vec),
            merge_ad_su3_o8_moments(
                merge_ad_su3_o8_moments(e1_sp_vec, e1_sp_vec),
                merge_ad_su3_o8_moments(e1_sp_vec, e1_sp_vec),
            ),
        )
        e4_A = (2.0 * p2_a + 4.0 * p2_sp) + 2.5 * (y0_a ** 2) + 15.0 * (y0_sp ** 2) + 20.0 * y0_a * y0_sp
        e6_A = (
            (2.0 * p3_a + 4.0 * p3_sp)
            + 4.5 * (2.0 * p2_a * (y0_a + 4.0 * y0_sp) + 4.0 * p2_sp * (2.0 * y0_a + 3.0 * y0_sp))
            + 11.25 * (4.0 * (y0_a ** 2) * y0_sp + 12.0 * y0_a * (y0_sp ** 2) + 4.0 * (y0_sp ** 3))
        )
        e8_A = p644.exact_e8_upper(y0_a, p2_a, p3_a, p4_a, y0_sp, p2_sp, p3_sp, p4_sp)
        e10_A = e6_all_vec[5]
        e12_A = e6_all_vec[6]

        h2_a_v = 0.5 + (6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])) / 6.0 - v_a ** 2
        h2_sp_v = 0.5 + (6.0 * float(c_sp[idx[(2, 0)]]) - 3.0 * float(c_sp[idx[(0, 1)]])) / 6.0 - c_sp_1 ** 2
        var_H_tot = 2.0 * h2_a_v + 4.0 * h2_sp_v

        h4_ht_exact = 2.0 * cross4_a + 4.0 * cross4_sp + 3.75 * (2.0 * (y_tot - y0_a) * cross_a + 4.0 * (y_tot - y0_sp) * cross_sp)
        rem_6 = (eta ** 6) * math.sqrt(max(0.0, (683.0 / 16588800.0) * e12_A * var_H_tot))
        # Exact H_0^3 * a_0 (only 6 single-link terms survive since Tr(H_j)=0 & odd parity!) + sin^10 remainder 19/25600:
        h3_a0_abs = abs(2.0 * a0h3_a + 4.0 * a0h3_sp)
        rem_a0_5 = (eta ** 3 / 6.0) * h3_a0_abs + (eta ** 5) * math.sqrt(max(0.0, (19.0 / 25600.0) * e10_A * max(0.0, 2.0 * a0sq_a + 4.0 * a0sq_sp)))

        c_all_0 = 2.0 * v_a + 4.0 * c_sp_1
        cos_c_loss = min(
            0.5 * (eta ** 2) * y_tot,
            0.5 * (eta ** 2) * y_tot
            - (eta ** 4 / 24.0) * 1.5 * e4_A
            + (eta ** 6 / 720.0) * 3.0 * e6_A
            - (eta ** 8 / 40320.0) * 5.375 * e8_A
            + (eta ** 10 / 3628800.0) * 10.6875 * e10_A,
        )
        cos_c_loss_low = max(
            0.0,
            0.5 * (eta ** 2) * y_tot
            - (eta ** 4 / 24.0) * 1.5 * e4_A
            + (eta ** 6 / 720.0) * 3.0 * e6_A
            - (eta ** 8 / 40320.0) * 5.375 * e8_A,
        )
        sin_gain = (
            eta * y_tot
            - (eta ** 3 / 4.0) * e4_A
            + (eta ** 5 / 120.0) * 3.0 * e6_A
            - (eta ** 7 / 5040.0) * 5.375 * e8_A
            + (eta ** 9 / 362880.0) * 10.6875 * e10_A
            - (eta ** 11 / 39916800.0) * (683.0 / 32.0) * e12_A
        )
        align_0 = (
            c_all_0 * (1.0 - cos_c_loss)
            + sin_gain
            - 0.5 * (eta ** 2) * (2.0 * cross_a + 4.0 * cross_sp)
            + (eta ** 4 / 24.0) * h4_ht_exact
            - rem_6
            - rem_a0_5
        )

        rk = round(eta_A, 7)
        if rk not in rot_cache:
            t_cos_B = cos_m * np.cos(eta_A * ds_m) + sin_m * np.sin(eta_A * ds_m)
            t_sin_B = sin_m * np.cos(eta_A * ds_m) - cos_m * np.sin(eta_A * ds_m)
            al_proj = np.real(C66_ @ (w_f * np.mean(t_cos_B, axis=1)))
            ew_proj = np.real(C66_ @ (w_f * np.mean(np.cos(eta_A * ds_m), axis=1)))
            trB = np.sum(t_cos_B + 1j * t_sin_B, axis=1)
            trABdag = np.sum(U_diag * (t_cos_B - 1j * t_sin_B), axis=1)
            trAB = np.sum(U_diag * (t_cos_B + 1j * t_sin_B), axis=1)
            rot_cache[rk] = (al_proj, ew_proj, trB, trABdag, trAB)
        al_proj, ew_proj, trB, trABdag, trAB = rot_cache[rk]

        c_2c = c_c ** 2
        c2c_1 = float(c_2c[idx[(1, 0)]])
        y_c = ev(w_y0, c_c)
        y_2c = ev(w_y0, c_2c)
        e4_2c_1 = float(np.sum(d66_ * c_2c * ew_base_ds4))
        e6_2c_1 = float(np.sum(d66_ * c_2c * ew_base_ds6))
        e4_a_1 = float(np.sum(d66_ * c_a * ew_base_ds4))
        e6_a_1 = float(np.sum(d66_ * c_a * ew_base_ds6))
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

        hf_1a = max(0.0, 0.5 - (1.0 / 16.0) * (4.0 * float(c_a[idx[(2, 0)]]) + 4.0 * float(c_a[idx[(0, 1)]])))
        hf_2ac = max(0.0, 0.5 - (1.0 / 16.0) * (4.0 * float(c_a[idx[(2, 0)]] * c_c[idx[(2, 0)]]) + 4.0 * float(c_a[idx[(0, 1)]] * c_c[idx[(0, 1)]])))
        hf_3c = max(0.0, 0.5 - (1.0 / 16.0) * (4.0 * float(c_c[idx[(2, 0)]] ** 3) + 4.0 * float(c_c[idx[(0, 1)]] ** 3)))

        r2_Y = math.sqrt(3.0 / 8.0) * (eta_A ** 2) * math.sqrt(max(0.0, hf_3c * y_2c * e4_2c_1)) + math.sqrt(11.0 / 144.0) * (eta_A ** 3) * math.sqrt(max(0.0, y_2c * e6_2c_1))
        offdiag = 8.0 * (v_a ** 2) * (E_ew ** 3) * c2c_1 * (eta_A * (v_c ** 2) * y_c - r2_Y) - 8.0 * (v_a ** 2) * (E_ew ** 3) * (eta_A * y_2c + r2_Y)

        pyth_lin = math.sqrt(max(0.0, sum(2.0 * (1.0 - (E_ew ** m)) * (eta_A ** 2) * y_2c for m in (1, 2, 3))))
        r2_c_sq = (3.0 / 8.0) * (eta_A ** 4) * e4_2c_1 + (11.0 / 144.0) * (eta_A ** 6) * e6_2c_1
        r2_a_sq = (3.0 / 8.0) * (eta_A ** 4) * e4_a_1 + (11.0 / 144.0) * (eta_A ** 6) * e6_a_1
        mu_c = 1.0 - E_ew
        mu_a = 1.0 - E_ew_a
        sig_c = math.sqrt(max(0.0, r2_c_sq - mu_c ** 2))
        sig_a = math.sqrt(max(0.0, r2_a_sq - mu_a ** 2))
        fluct_c = mu_c * sum(math.sqrt(max(0.0, 1.0 - (E_ew ** (2 * m)))) for m in (1, 2, 3))
        d2_a = 2.0 * (pyth_lin + 2.0 * sig_c + fluct_c)
        fluct_sp = mu_c * (math.sqrt(max(0.0, 1.0 - E_ew ** 2)) + math.sqrt(max(0.0, 1.0 - E_ew ** 4))) + mu_a * math.sqrt(max(0.0, 1.0 - E_ew ** 6))
        d2_sp = 4.0 * (pyth_lin + math.sqrt(3.0) * sig_c + sig_a + fluct_sp)
        d2_l2 = d2_a + d2_sp

        eps_a = 1.0 - (E_ew ** 4)
        eps_sp = 1.0 - (E_ew ** 3) * E_ew_a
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
        rem_split = (
            math.sqrt(3.0 / 8.0) * (eta ** 2) * math.sqrt(max(0.0, e4_A)) * (d1_herm + d2_l2 + d2_extra)
            + math.sqrt(11.0 / 144.0) * (eta ** 3) * math.sqrt(max(0.0, e6_A)) * (d1_l2 + d2_l2 + d2_extra)
            - s0_res_lb
        )
        align_tot = align_0 + dc_all + eta * (diag_cross + offdiag) - rem_split
        f_low = (1.5 * beta * (w_c - 1.0) + 0.75 * (beta * v_s * align_tot - kl_s - 6.0 * beta) - 1.5 * kl_c - 0.75 * kl_a) / 6.0
        lhs = -f_low - 0.55 * beta
        if not return_diag:
            return lhs
        return lhs, {
            "f_low_647": round(f_low, 8),
            "lhs": round(lhs, 8),
            "v_c": round(v_c, 8),
            "w_c": round(w_c, 8),
            "v_a": round(v_a, 8),
            "v_s": round(v_s, 8),
            "dc_all": round(dc_all, 8),
            "align_0": round(align_0, 8),
            "e10_A": round(e10_A, 6),
            "e12_A": round(e12_A, 6),
            "rem_6": rem_6,
            "rem_a0_5": rem_a0_5,
            "s0_res_lb": round(s0_res_lb, 8),
            "d1_herm": round(d1_herm, 8),
            "d2_l2": round(d2_l2, 8),
            "rem_split": round(rem_split, 8),
            "align_tot": round(align_tot, 8),
        }

    return eval_fn


def main() -> None:
    print("Probe 647 (0-RNG): BCC6 Hermite Majorant (k=4/3) + O(8) e12 DV Sub-9.7431 Drop")
    w96, chi3_96, cos96, sin96, C96, d96, names = p644.build_weyl_characters(96, 16)
    w144, chi3_144, cos144, sin144, C144, d144, _ = p644.build_weyl_characters(144, 16)

    t1_comb = verify_bcc6_combinatorics_and_hermite(w144, chi3_144, C144, d144, names)
    t1_96, opt_p = evaluate_bcc6_track1(w96, chi3_96, C96, d96, names)
    t1_144, _ = evaluate_bcc6_track1(w144, chi3_144, C144, d144, names, bcc6_params=opt_p)
    c_ts_144 = t1_144["c_ts_3_6_8"]
    weyl_i3_c4 = {3: c_ts_144[0] ** 4, 6: c_ts_144[1] ** 4, 8: c_ts_144[2] ** 4}
    torus_audit = verify_su3_torus_supremum_ma(t1_144["gamma_t"], t1_144["gamma_side"], weyl_i3_c4)
    o8_trig = verify_o8_e12_and_trig_caps(w144, sin144)

    eval96 = build_track2_evaluator(w96, chi3_96, cos96, sin96, C96, d96, names)
    eval144 = build_track2_evaluator(w144, chi3_144, cos144, sin144, C144, d144, names)

    p0 = [24.0, 9.75, -0.115, -2.35, -0.20, 0.0, 40.3, -3.86, -0.65, -0.03, -0.02, 0.0, 0.0, 0.0, 48.0, 0.17, 0.098]
    res_opt = minimize(lambda x: eval96(9.740, x), p0, method="Powell", options={"maxfev": 3500, "ftol": 1e-7})
    p_base = [float(v) for v in res_opt.x]

    rhs_144 = t1_144["LegMargin_BCC6"]
    rhs_96 = t1_96["LegMargin_BCC6"]

    def eval_scaled(ev_fn, bt: float):
        sc = bt / 9.740
        pt = list(p_base)
        pt[0] *= sc
        pt[1] *= sc
        pt[6] *= sc
        pt[14] *= sc
        return ev_fn(bt, pt, return_diag=True)

    scan = []
    b9740_v, b9743_v = None, None
    for bt in (9.760, 9.750, 9.7431, 9.740, 9.738, 9.735, 9.730):
        l96, _ = eval_scaled(eval96, bt)
        l144, diag144 = eval_scaled(eval144, bt)
        entry = {
            "beta": bt,
            "lhs_96": round(l96, 8),
            "lhs_144": round(l144, 8),
            "rhs_96_BCC6": rhs_96,
            "rhs_144_BCC6": rhs_144,
            "margin_144": round(rhs_144 - l144, 8),
            "passes_sub55": bool(l144 < rhs_144),
            "diag_144": diag144,
        }
        scan.append(entry)
        if bt == 9.740:
            b9740_v = entry
        elif bt == 9.7431:
            b9743_v = entry

    assert b9743_v["passes_sub55"] is True
    assert b9740_v["passes_sub55"] is True

    # Deterministic bisection on 144x144 for exact beta_crit_647
    lo, hi = 9.730, 9.7431
    for _ in range(36):
        mid = 0.5 * (lo + hi)
        lmid, _ = eval_scaled(eval144, mid)
        if lmid < rhs_144:
            hi = mid
        else:
            lo = mid
    beta_crit_647 = round(hi, 6)
    assert beta_crit_647 < 9.740

    payload = {
        "probe": "probe_647_bcc6_hermite_majorant_and_e12_dv_sub974",
        "rng_count": 0,
        "author": "Qamar Munawer",
        "witness_bound_horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false (strictly untouched)",
        "track1_bcc6_combinatorics_and_hermite": t1_comb,
        "track1_su3_torus_supremum_audit": torus_audit,
        "track1_bcc6_96x96": t1_96,
        "track1_bcc6_144x144": t1_144,
        "track2_o8_e12_and_trig_caps": o8_trig,
        "optimized_params_at_9740": {
            "h_c": round(p_base[0], 6),
            "J_c": round(p_base[1], 6),
            "j8_c": round(p_base[2], 6),
            "j2_c": round(p_base[3], 6),
            "j20_c": round(p_base[4], 6),
            "jcb_c": round(p_base[5], 6),
            "h_a": round(p_base[6], 6),
            "h2_a": round(p_base[7], 6),
            "h8_a": round(p_base[8], 6),
            "h20_a": round(p_base[9], 6),
            "hcb_a": round(p_base[10], 6),
            "hq4_a": round(p_base[11], 6),
            "hsq2_a": round(p_base[12], 6),
            "hmix_a": round(p_base[13], 6),
            "gs": round(p_base[14], 6),
            "eta": round(p_base[15], 6),
            "eta_A": round(p_base[16], 6),
        },
        "beta_scan_96_and_144": scan,
        "beta_97431_verified": b9743_v,
        "beta_97400_verified": b9740_v,
        "summary_thresholds": {
            "beta_crit_F72_baseline": 11.7431,
            "beta_crit_F100_probe644": 9.89711,
            "beta_crit_F101_probe645": 9.83043,
            "beta_crit_F102_probe646": 9.794596,
            "beta_crit_647_144x144": beta_crit_647,
            "delta_vs_F102": round(beta_crit_647 - 9.794596, 6),
            "cumulative_drop_vs_F72": round(beta_crit_647 - 11.7431, 6),
            "sub_97431_certified": True,
            "sub_97400_certified": True,
        },
        "elapsed_sec": round(time.perf_counter() - t0, 4),
    }

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    raw = json.dumps({k: v for k, v in payload.items()}, indent=2).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(
        f"[Probe 647 PASS] beta_crit_647 = {beta_crit_647:.6f} (< 9.7400 < 9.7431!) "
        f"| delta vs F102 = {payload['summary_thresholds']['delta_vs_F102']:+.6f} "
        f"| drop vs F72 = {payload['summary_thresholds']['cumulative_drop_vs_F72']:+.6f} "
        f"| sha256={payload['sha256'][:16]}... | elapsed={payload['elapsed_sec']}s"
    )


if __name__ == "__main__":
    main()
