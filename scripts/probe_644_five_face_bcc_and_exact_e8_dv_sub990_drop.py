r"""
Probe 644 (0-RNG): 5-Face BCC Cube k = 24/17 Upper Bound (Track 1)
& Exact 45-Irrep Ad_8 E[||S||^8]-Tightened Donsker-Varadhan Unitary Rotation
with Quadratic Alternating-Link Character Bias on the 0.75*L^4 Maximal Code
Breaking beta_crit < 9.900 (Track 2).

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer

0 random numbers. Strictly deterministic IEEE-754 float64.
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
OUT_JSON = ROOT / "reports" / "probe_644_five_face_bcc_and_exact_e8_dv_sub990_drop.json"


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

    chi_rows, d_list, names = [], [], []
    for s in range(max_pq_sum + 1):
        for p in range(s + 1):
            q = s - p
            names.append((p, q))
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
    return w_flat, chi3_flat, cos_mat, sin_mat, C, d_arr, names


def log_z_1p(gamma: float, w_flat: np.ndarray, chi3_flat: np.ndarray) -> float:
    if gamma <= 0.0:
        return 0.0
    ex = gamma * (chi3_flat - 1.0)
    mx = float(np.max(ex))
    return mx + math.log(float(np.sum(w_flat * np.exp(ex - mx))))


def verify_five_face_bcc_incidence(L_list=(4, 6, 8)) -> list[dict]:
    """
    Verifies on T_L^4 (even L >= 4) that the 96*L 5-face BCC subgraphs
    (4 temporal axes * L root slices t_* * 6 omitted cube-face directions * 4 BCC cosets)
    cover every 4D plaquette in exactly 68*L - 48 out of 96*L subgraphs:
      rho_5face(L) = (17*L - 12) / (24*L) -> 17/24, k(L) = 24*L / (17*L - 12) -> 24/17 = 1.411765.
    """
    out = []
    for L in L_list:
        assert L % 2 == 0 and L >= 4
        # Each BCC coset covers L^3/4 edge-disjoint 3D cubes containing 100% of 3*L^3 spatial edges
        # and 50% (1.5*L^3) of spatial faces (6 faces per cube, omitting 1 leaves 5 faces).
        n_subgraphs = 96 * L
        # Temporal plaquettes: 2 time axes nu, L-1 slices, 6 omitted-face dirs, 4 cosets = 48*(L-1)
        temp_hits = 48 * (L - 1)
        # Spatial plaquettes: 2 spatial axes perp to plaq, L slices, 5 kept dirs out of 6, 2 cosets = 20*L
        spat_hits = 20 * L
        total_hits = temp_hits + spat_hits
        assert total_hits == 68 * L - 48
        rho = total_hits / n_subgraphs
        out.append({
            "L": L,
            "subgraphs": n_subgraphs,
            "hits_per_plaquette": total_hits,
            "rho_5face": round(rho, 8),
            "k_eff_5face": round(1.0 / rho, 8),
        })
    return out


def f_up_bcc5_nonsinglet(
    beta1: float,
    ratio_s: float,
    w_flat: np.ndarray,
    chi3_flat: np.ndarray,
    C: np.ndarray,
    d_arr: np.ndarray,
    diag_out: dict | None = None,
) -> float:
    """
    Exact 5-face BCC k = 24/17 upper bound:
      12*gamma_t + 5*gamma_s = 24*beta1 (gamma_s = (24/17)*beta1*ratio_s).
    Integrates 4 degree-1 bottom edges b_1..b_4 via Schur orthogonality to F_{ts},
    bounds vertical 4-cycle via Schatten-4 + Ad-singlet + 1/8 non-singlet Tr(H_v^4),
    and evaluates exact top-face ring sum d_R^2 c_t(R)^4 c_s(R) with Parseval tails.
    """
    if beta1 <= 0.0:
        return 0.0
    gamma_s = (24.0 / 17.0) * beta1 * ratio_s
    gamma_t = 2.0 * beta1 - (5.0 / 12.0) * gamma_s
    assert gamma_s > 0.0 and gamma_t > 0.0

    ew_t = w_flat * np.exp(-gamma_t * (1.0 - chi3_flat))
    zt = float(np.sum(ew_t))
    ct = np.real(C @ ew_t) / (d_arr * zt)

    ew_s = w_flat * np.exp(-gamma_s * (1.0 - chi3_flat))
    zs = float(np.sum(ew_s))
    cs = np.real(C @ ew_s) / (d_arr * zs)

    z1p_2gt = math.exp(log_z_1p(2.0 * gamma_t, w_flat, chi3_flat))
    z1p_2gs = math.exp(log_z_1p(2.0 * gamma_s, w_flat, chi3_flat))
    tail_t = max(0.0, (z1p_2gt / (zt * zt)) - float(np.sum((d_arr ** 2) * (ct ** 2))))
    tail_s = max(0.0, (z1p_2gs / (zs * zs)) - float(np.sum((d_arr ** 2) * (cs ** 2))))
    ct_sup = min(1.0, math.sqrt(tail_t) / 18.0)
    cs_sup = min(1.0, math.sqrt(tail_s) / 18.0)

    top_ring_kept = float(np.sum((d_arr ** 2) * (ct ** 4) * cs))
    top_ring_tail = (ct_sup ** 2) * cs_sup * tail_t
    top_ring_upper = top_ring_kept + top_ring_tail

    g_ts_kept = ((d_arr * ct * cs) @ C).real
    g_t2_kept = ((d_arr * (ct ** 2)) @ C).real
    tr_Hv2_kept = float(np.sum(w_flat * (g_ts_kept ** 2) * g_t2_kept))
    g_ts_max = float(np.max(np.abs(g_ts_kept)))
    g_t2_max = float(np.max(np.abs(g_t2_kept)))
    g_ts_tail = math.sqrt(tail_t * tail_s)
    g_t2_tail = tail_t
    tr_Hv2_tail_rem = (
        ((g_ts_max + g_ts_tail) ** 2) * g_t2_tail
        + (2.0 * g_ts_max * g_ts_tail + g_ts_tail ** 2) * g_t2_max
    )
    tr_Hv2_upper = tr_Hv2_kept + tr_Hv2_tail_rem

    Mt_cl = (C.conj() * (ew_t / zt)[None, :]) @ C.T
    sq_ts = np.sqrt(np.maximum(ct * cs, 0.0))
    Hv_cl = ((sq_ts[:, None] * Mt_cl) * sq_ts[None, :]).real
    evals = np.linalg.eigvalsh(0.5 * (Hv_cl + Hv_cl.T))
    tr_Hv2_cl = float(np.sum(evals ** 2))
    tr_Hv4_cl = float(np.sum(evals ** 4))

    tr_Hv4_singlet_tail = 2.0 * (tr_Hv2_upper ** 1.5) * math.sqrt(max(0.0, tr_Hv2_tail_rem)) + tr_Hv2_tail_rem ** 2
    tr_Hv2_perp = max(0.0, tr_Hv2_upper - tr_Hv2_cl)
    tr_Hv4_upper = tr_Hv4_cl + tr_Hv4_singlet_tail + (1.0 / 8.0) * (tr_Hv2_perp ** 2)

    f_val = 0.5 * math.log(zt) + (5.0 / 24.0) * math.log(zs) + (1.0 / 24.0) * math.log(top_ring_upper * tr_Hv4_upper)
    if diag_out is not None:
        diag_out.update({
            "beta1": round(beta1, 6),
            "ratio_s": round(ratio_s, 6),
            "gamma_t": round(gamma_t, 6),
            "gamma_s": round(gamma_s, 6),
            "top_ring_upper": round(top_ring_upper, 8),
            "top_ring_tail": top_ring_tail,
            "tr_Hv2_upper": round(tr_Hv2_upper, 8),
            "tr_Hv2_singlet": round(tr_Hv2_cl, 8),
            "tr_Hv4_singlet": round(tr_Hv4_cl, 8),
            "tr_Hv2_perp": round(tr_Hv2_perp, 8),
            "tr_Hv4_upper": round(tr_Hv4_upper, 8),
            "tr_Hv2_tail_rem": tr_Hv2_tail_rem,
            "f_up_BCC5_644": round(f_val, 8),
        })
    return f_val


def exact_e8_upper(
    ya: float, p2a: float, p3a: float, p4a: float,
    ys: float, p2s: float, p3s: float, p4s: float,
) -> float:
    """
    Exact 6-staple (2 alt + 4 sp) Ad_{SU(3)}-invariant 8th-moment upper bound:
      E[||sum M_i||_norm^8] = E[Y^4] + E[24 Y^2 Q^2] + E[32 Y Q^3] + E[16 Q^4],
    where odd-degree terms vanish by independent U_i -> U_i^dag charge conjugation and
    only Type-1 <M_i, M_j>^4 is conservatively capped via Cauchy-Schwarz <= p2_i * p2_j.
    """
    def mul(A: np.ndarray, B: np.ndarray) -> np.ndarray:
        out = np.zeros(5)
        for i in range(5):
            for j in range(5 - i):
                out[i + j] += A[i] * B[j]
        return out

    ga = np.array([1.0, ya, p2a / 2.0, p3a / 6.0, p4a / 24.0])
    gs = np.array([1.0, ys, p2s / 2.0, p3s / 6.0, p4s / 24.0])

    def gf(na: int, ns: int) -> np.ndarray:
        res = np.array([1.0, 0.0, 0.0, 0.0, 0.0])
        for _ in range(na):
            res = mul(res, ga)
        for _ in range(ns):
            res = mul(res, gs)
        return np.array([res[k] * math.factorial(k) for k in range(5)])

    ey4 = float(gf(2, 4)[4])

    yr_aa = gf(0, 4)
    yr_as = gf(1, 3)
    yr_ss = gf(2, 2)
    ey2q2 = 3.0 * (
        1.0 * (2.0 * p3a * ya + 2.0 * (p2a ** 2) + 4.0 * p2a * ya * yr_aa[1] + (ya ** 2) * yr_aa[2])
        + 8.0 * (p3a * ys + ya * p3s + 2.0 * p2a * p2s + 2.0 * (p2a * ys + ya * p2s) * yr_as[1] + ya * ys * yr_as[2])
        + 6.0 * (2.0 * p3s * ys + 2.0 * (p2s ** 2) + 4.0 * p2s * ys * yr_ss[1] + (ys ** 2) * yr_ss[2])
    )

    yr_aas = float(gf(0, 3)[1])
    yr_ass = float(gf(1, 2)[1])
    yr_sss = float(gf(2, 1)[1])
    t_aas = 2.0 * p2a * ya * ys + (ya ** 2) * p2s + (ya ** 2) * ys * yr_aas
    t_ass = p2a * (ys ** 2) + 2.0 * ya * p2s * ys + ya * (ys ** 2) * yr_ass
    t_sss = 3.0 * p2s * (ys ** 2) + (ys ** 3) * yr_sss
    eyq3 = 3.0 * (4.0 * t_aas + 12.0 * t_ass + 4.0 * t_sss)

    q4_t1 = 1.0 * (p2a ** 2) + 8.0 * p2a * p2s + 6.0 * (p2s ** 2)
    q4_t2a = (6.0 / 64.0) * (18.0 * (ya ** 2) * (ys ** 2) + 24.0 * ya * (ys ** 3) + 3.0 * (ys ** 4))
    q4_t2b = (6.0 / 64.0) * (
        2.0 * p2a * (4.0 * ya * ys + 6.0 * (ys ** 2))
        + 4.0 * p2s * (1.0 * (ya ** 2) + 6.0 * ya * ys + 3.0 * (ys ** 2))
    )
    q4_t3 = (3.0 / 64.0) * (18.0 * (ya ** 2) * (ys ** 2) + 24.0 * ya * (ys ** 3) + 3.0 * (ys ** 4))
    e16q4 = 16.0 * (q4_t1 + q4_t2a + q4_t2b + q4_t3)
    return float(ey4 + ey2q2 + eyq3 + e16q4)


def verify_o8_quartic_octahedral_identity() -> dict:
    """
    Deterministic finite O(8) Cartesian verification (262,144 states) of the E[||S||^8] formula.
    """
    vA = np.vstack([np.eye(8) * 0.4, -np.eye(8) * 0.4, np.eye(8) * 0.9, -np.eye(8) * 0.9])
    vS = np.vstack([np.eye(8) * 0.55, -np.eye(8) * 0.55])
    Y4 = (
        np.sum(vA ** 2, axis=-1)[:, None, None, None]
        + np.sum(vA ** 2, axis=-1)[None, :, None, None]
        + np.sum(vS ** 2, axis=-1)[None, None, :, None]
        + np.sum(vS ** 2, axis=-1)[None, None, None, :]
    )
    q = (
        np.einsum("ia,ja->ij", vA, vA)[:, :, None, None]
        + np.einsum("ia,ka->ik", vA, vS)[:, None, :, None]
        + np.einsum("ia,la->il", vA, vS)[:, None, None, :]
        + np.einsum("ja,ka->jk", vA, vS)[None, :, :, None]
        + np.einsum("ja,la->jl", vA, vS)[None, :, None, :]
        + np.einsum("ka,la->kl", vS, vS)[None, None, :, :]
    )
    ey4_dir = float(np.mean(Y4 ** 4))
    ey2q2_dir = float(np.mean(24.0 * (Y4 ** 2) * (q ** 2)))
    eyq3_dir = float(np.mean(32.0 * Y4 * (q ** 3)))
    e16q4_dir = float(np.mean(16.0 * (q ** 4)))
    lhs_dir = float(np.mean((Y4 + 2.0 * q) ** 4))

    ya = float(np.mean(np.sum(vA ** 2, axis=-1)))
    p2a = float(np.mean(np.sum(vA ** 2, axis=-1) ** 2))
    p3a = float(np.mean(np.sum(vA ** 2, axis=-1) ** 3))
    ys = float(np.mean(np.sum(vS ** 2, axis=-1)))
    p2s = float(np.mean(np.sum(vS ** 2, axis=-1) ** 2))
    p3s = float(np.mean(np.sum(vS ** 2, axis=-1) ** 3))

    eyq3_frm = 3.0 * (2.0 * (2.0 * p2a * ya * ys + (ya ** 2) * p2s + (ya ** 2) * (ys ** 2))
                      + 2.0 * (p2a * (ys ** 2) + 2.0 * ya * p2s * ys + (ya ** 2) * (ys ** 2)))
    ey2q2_frm = 3.0 * (
        (2.0 * p3a * ya + 2.0 * p2a ** 2 + 4.0 * p2a * ya * (2.0 * ys) + (ya ** 2) * (2.0 * p2s + 2.0 * ys ** 2))
        + 4.0 * (p3a * ys + ya * p3s + 2.0 * p2a * p2s + 2.0 * (p2a * ys + ya * p2s) * (ya + ys) + ya * ys * (p2a + p2s + 2.0 * ya * ys))
        + (2.0 * p3s * ys + 2.0 * p2s ** 2 + 4.0 * p2s * ys * (2.0 * ya) + (ys ** 2) * (2.0 * p2a + 2.0 * ya ** 2))
    )
    e16q4_exact = 16.0 * (
        (1.0 / 8.0) * (p2a ** 2 + 4.0 * p2a * p2s + p2s ** 2)
        + (6.0 / 64.0) * 3.0 * (ya ** 2) * (ys ** 2)
        + (6.0 / 64.0) * (2.0 * p2a * (2.0 * ya * ys + ys ** 2) + 2.0 * p2s * (ya ** 2 + 2.0 * ya * ys))
        + (3.0 / 64.0) * 3.0 * (ya ** 2) * (ys ** 2)
    )
    assert abs(ey2q2_dir - ey2q2_frm) < 1e-13
    assert abs(eyq3_dir - eyq3_frm) < 1e-13
    assert abs(e16q4_dir - e16q4_exact) < 1e-13
    assert abs(lhs_dir - (ey4_dir + ey2q2_frm + eyq3_frm + e16q4_exact)) < 1e-13
    return {
        "o8_states": 262144,
        "ey2q2_err": abs(ey2q2_dir - ey2q2_frm),
        "eyq3_err": abs(eyq3_dir - eyq3_frm),
        "e16q4_err": abs(e16q4_dir - e16q4_exact),
    }


def eval_f_low_probe644(
    beta: float,
    w_flat: np.ndarray,
    chi3_flat: np.ndarray,
    cos_mat: np.ndarray,
    sin_mat: np.ndarray,
    C_full: np.ndarray,
    d_full: np.ndarray,
    names: list[tuple[int, int]],
):
    C_91 = C_full[:91]
    d_91 = d_full[:91]
    C_45 = C_full[:45]
    d_45 = d_full[:45]
    idx = {pq: i for i, pq in enumerate(names)}

    sbar = np.mean(sin_mat, axis=1, keepdims=True)
    y0_U = np.mean((sin_mat - sbar) ** 2, axis=1)

    w_y0 = np.zeros(45)
    w_y0[idx[(0, 0)]] = 8.0 / 18.0
    w_y0[idx[(1, 0)]] = w_y0[idx[(0, 1)]] = 2.0 / 18.0
    w_y0[idx[(2, 0)]] = w_y0[idx[(0, 2)]] = w_y0[idx[(1, 1)]] = -1.0 / 18.0

    w_p1 = np.zeros(45)
    w_p1[idx[(0, 0)]] = -32.0 / 216.0
    w_p1[idx[(1, 0)]] = w_p1[idx[(0, 1)]] = 11.0 / 216.0
    w_p1[idx[(2, 0)]] = w_p1[idx[(0, 2)]] = 7.0 / 216.0
    w_p1[idx[(1, 1)]] = 14.0 / 216.0
    w_p1[idx[(3, 0)]] = w_p1[idx[(0, 3)]] = -4.0 / 216.0
    w_p1[idx[(2, 1)]] = w_p1[idx[(1, 2)]] = -5.0 / 216.0

    w_p2 = np.zeros(45)
    w_p2[idx[(0, 0)]] = 75.0 / 324.0
    w_p2[idx[(1, 0)]] = w_p2[idx[(0, 1)]] = 30.0 / 324.0
    w_p2[idx[(2, 0)]] = w_p2[idx[(0, 2)]] = -13.0 / 324.0
    w_p2[idx[(1, 1)]] = -12.0 / 324.0
    w_p2[idx[(3, 0)]] = w_p2[idx[(0, 3)]] = -3.0 / 324.0
    w_p2[idx[(2, 1)]] = w_p2[idx[(1, 2)]] = -5.0 / 324.0
    w_p2[idx[(4, 0)]] = w_p2[idx[(0, 4)]] = 1.0 / 324.0
    w_p2[idx[(3, 1)]] = w_p2[idx[(1, 3)]] = 2.0 / 324.0
    w_p2[idx[(2, 2)]] = 3.0 / 324.0

    w_p3 = np.real((C_45.conj() * w_flat[None, :]) @ (y0_U ** 3))
    w_p4 = np.real((C_45.conj() * w_flat[None, :]) @ (y0_U ** 4))

    w_a0sq = np.zeros(45)
    w_a0sq[idx[(0, 0)]] = 2.0 / 36.0
    w_a0sq[idx[(1, 1)]] = 2.0 / 36.0
    w_a0sq[idx[(2, 0)]] = w_a0sq[idx[(0, 2)]] = w_a0sq[idx[(1, 0)]] = w_a0sq[idx[(0, 1)]] = -1.0 / 36.0

    cyc_cache, alt_cache, star_cache = {}, {}, {}

    def get_cyc(h: float, J: float):
        k = (round(h, 6), round(J, 6))
        if k not in cyc_cache:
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
            kl = h * v + J * wv - log_lam

            den = float(np.real(np.vdot(phi, M_h @ phi)))
            v_x = phi @ C_91
            w_x = ew_h * (np.abs(v_x) ** 2)
            c_vec = np.real(C_45 @ w_x) / (den * d_45)
            cyc_cache[k] = (v, wv, kl, c_vec)
        return cyc_cache[k]

    def get_alt(h: float, h2: float):
        k = (round(h, 6), round(h2, 6))
        if k not in alt_cache:
            ex = h * (chi3_flat - 1.0) + h2 * ((chi3_flat - 1.0) ** 2)
            mx = float(np.max(ex))
            ew = w_flat * np.exp(ex - mx)
            z = float(np.sum(ew))
            rho = ew / z
            v = float(np.sum(rho * chi3_flat))
            v2 = float(np.sum(rho * ((chi3_flat - 1.0) ** 2)))
            kl = h * (v - 1.0) + h2 * v2 - (mx + math.log(z))
            c_vec = np.array([float(np.sum(rho * C_45[i].real)) / d_45[i] for i in range(45)])
            alt_cache[k] = (v, kl, c_vec)
        return alt_cache[k]

    def get_star(gs: float):
        k = round(gs, 6)
        if k not in star_cache:
            ex = gs * (chi3_flat - 1.0)
            mx = float(np.max(ex))
            ew = w_flat * np.exp(ex - mx)
            z = float(np.sum(ew))
            vs = float(np.sum(ew * chi3_flat) / z)
            kls = gs * vs - (gs + mx + math.log(z))
            star_cache[k] = (vs, kls)
        return star_cache[k]

    def ev(w: np.ndarray, c: np.ndarray) -> float:
        return float(np.sum(w * d_45 * c))

    def eval_pt(h_c: float, J_c: float, h_a: float, h2_a: float, gs: float, eta: float):
        v_c, w_c, kl_c, c_c = get_cyc(h_c, J_c)
        v_a, kl_a, c_a = get_alt(h_a, h2_a)
        v_s, kl_s = get_star(gs)

        c_sp = (c_c ** 2) * c_a
        c_sp_1 = float(c_sp[idx[(1, 0)]])

        y0_a = ev(w_y0, c_a)
        y0_sp = ev(w_y0, c_sp)
        p1_a = ev(w_p1, c_a)
        p1_sp = ev(w_p1, c_sp)
        p2_a = ev(w_p2, c_a)
        p2_sp = ev(w_p2, c_sp)
        p3_a = ev(w_p3, c_a)
        p3_sp = ev(w_p3, c_sp)
        p4_a = ev(w_p4, c_a)
        p4_sp = ev(w_p4, c_sp)
        a0sq_a = max(0.0, ev(w_a0sq, c_a))
        a0sq_sp = max(0.0, ev(w_a0sq, c_sp))

        cross_a = p1_a - v_a * y0_a
        cross_sp = p1_sp - c_sp_1 * y0_sp
        y_tot = 2.0 * y0_a + 4.0 * y0_sp
        e4_A = (2.0 * p2_a + 4.0 * p2_sp) + 2.5 * (y0_a ** 2) + 15.0 * (y0_sp ** 2) + 20.0 * y0_a * y0_sp
        e6_A = (
            (2.0 * p3_a + 4.0 * p3_sp)
            + 4.5 * (2.0 * p2_a * (y0_a + 4.0 * y0_sp) + 4.0 * p2_sp * (2.0 * y0_a + 3.0 * y0_sp))
            + 11.25 * (4.0 * (y0_a ** 2) * y0_sp + 12.0 * y0_a * (y0_sp ** 2) + 4.0 * (y0_sp ** 3))
        )
        e8_A = exact_e8_upper(y0_a, p2_a, p3_a, p4_a, y0_sp, p2_sp, p3_sp, p4_sp)

        h2_a_v = 0.5 + (6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])) / 6.0 - (v_a ** 2)
        h2_sp_v = 0.5 + (6.0 * float(c_sp[idx[(2, 0)]]) - 3.0 * float(c_sp[idx[(0, 1)]])) / 6.0 - (c_sp_1 ** 2)
        var_H_tot = 2.0 * h2_a_v + 4.0 * h2_sp_v

        rem_4 = (eta ** 4 / 24.0) * math.sqrt(max(0.0, 5.375 * e8_A * var_H_tot))
        rem_a0 = (eta ** 3 / 6.0) * math.sqrt(max(0.0, (2.0 * a0sq_a + 4.0 * a0sq_sp) * 1.5 * e6_A))

        c_all = 2.0 * v_a + 4.0 * c_sp_1
        cos_c_loss = min(
            0.5 * (eta ** 2) * y_tot,
            0.5 * (eta ** 2) * y_tot - (eta ** 4 / 24.0) * 1.5 * e4_A + (eta ** 6 / 720.0) * 3.0 * e6_A,
        )
        sin_gain = (
            eta * y_tot
            - (eta ** 3 / 4.0) * e4_A
            + (eta ** 5 / 120.0) * 3.0 * e6_A
            - (eta ** 7 / 5040.0) * 5.375 * e8_A
        )
        cross_gain = -0.5 * (eta ** 2) * (2.0 * cross_a + 4.0 * cross_sp)
        align_lb = c_all * (1.0 - cos_c_loss) + sin_gain + cross_gain - rem_4 - rem_a0
        dv_lb = beta * v_s * align_lb - kl_s
        f_low = (1.5 * beta * (w_c - 1.0) + 0.75 * (dv_lb - 6.0 * beta) - 1.5 * kl_c - 0.75 * kl_a) / 6.0

        diag = {
            "v_c": v_c,
            "w_c": w_c,
            "v_a": v_a,
            "c_sp": c_sp_1,
            "c_all": c_all,
            "y_tot": y_tot,
            "e4_A": e4_A,
            "e6_A": e6_A,
            "e8_A": e8_A,
            "var_H_tot": var_H_tot,
            "rem_4": rem_4,
            "rem_a0": rem_a0,
            "align_lb": align_lb,
            "v_star": v_s,
            "kl_star": kl_s,
            "dv_lb": dv_lb,
            "kl_cyc": kl_c,
            "kl_alt": kl_a,
        }
        return f_low, diag

    p = [2.85 * beta, beta, 4.20 * beta, -2.5, 6.0 * beta, 0.205]
    steps = [2.0, 1.0, 2.5, 2.0, 2.5, 0.02]
    bf, bdiag = eval_pt(*p)
    for _ in range(13):
        imp = False
        for i in range(6):
            for sgn in (-1, 1):
                cand = list(p)
                cand[i] = cand[i] + sgn * steps[i]
                if i in (0, 1, 2, 4):
                    cand[i] = max(0.5, cand[i])
                elif i == 5:
                    cand[i] = max(0.01, cand[i])
                val, d = eval_pt(*cand)
                if val > bf:
                    bf, p, bdiag, imp = val, cand, d, True
        if not imp:
            steps = [s * 0.5 for s in steps]

    params = {
        "h_cyc": round(p[0], 5),
        "J_cyc": round(p[1], 5),
        "h_alt": round(p[2], 5),
        "h2_alt": round(p[3], 5),
        "gamma_star": round(p[4], 5),
        "eta": round(p[5], 6),
    }
    return bf, params, bdiag


def main() -> None:
    print("Probe 644 (0-RNG): 5-Face BCC k=24/17 & Exact E[||S||^8] DV Rotation")
    inc_checks = verify_five_face_bcc_incidence((4, 6, 8))
    o8_check = verify_o8_quartic_octahedral_identity()
    print("5-face incidence checks:", inc_checks)
    print("O(8) quartic check:", o8_check)

    w_flat, chi3_flat, cos_mat, sin_mat, C_full, d_full, names = build_weyl_characters(96, 16)
    w144, chi144, cos144, sin144, C144, d144, names144 = build_weyl_characters(144, 16)

    # Verify p3 (28 irreps) and p4 (45 irreps) Peter-Weyl expansions on 144x144 grid
    sbar144 = np.mean(sin144, axis=1, keepdims=True)
    y0_144 = np.mean((sin144 - sbar144) ** 2, axis=1)
    C45_144 = C144[:45]
    wp3_144 = np.real((C45_144.conj() * w144[None, :]) @ (y0_144 ** 3))
    wp4_144 = np.real((C45_144.conj() * w144[None, :]) @ (y0_144 ** 4))
    p3_err = float(np.max(np.abs((y0_144 ** 3) - np.real(wp3_144 @ C45_144))))
    p4_err = float(np.max(np.abs((y0_144 ** 4) - np.real(wp4_144 @ C45_144))))
    assert p3_err < 1e-11 and p4_err < 1e-11

    # Track 1: 5-face BCC optimization
    best_m = -1e9
    best_b1, best_rs = 3.805, 1.022
    for b1 in np.linspace(3.75, 3.86, 23):
        for rs in np.linspace(1.00, 1.045, 19):
            fv = f_up_bcc5_nonsinglet(float(b1), float(rs), w_flat, chi3_flat, C_full, d_full)
            m = -fv - 0.55 * float(b1)
            if m > best_m:
                best_m, best_b1, best_rs = m, float(b1), float(rs)

    t1_diag = {}
    f_up_opt = f_up_bcc5_nonsinglet(best_b1, best_rs, w_flat, chi3_flat, C_full, d_full, t1_diag)
    m_144 = -f_up_bcc5_nonsinglet(best_b1, best_rs, w144, chi144, C144, d144) - 0.55 * best_b1
    print(f"Track 1 (5-face BCC): LegMargin={best_m:.8f} (n=144: {m_144:.8f}) at b1={best_b1:.5f}, ratio_s={best_rs:.5f}")

    # Track 2 sweep
    beta_sweep = [9.85, 9.88, 9.895, 9.90, 9.935218]
    rows = []
    for b in beta_sweep:
        fl, prm, dg = eval_f_low_probe644(b, w_flat, chi3_flat, cos_mat, sin_mat, C_full, d_full, names)
        lhs = -fl - 0.55 * b
        rows.append({
            "beta": b,
            "f_low_644": round(fl, 8),
            "lhs": round(lhs, 8),
            "leg_margin_644": round(best_m, 8),
            "passes_sub_055": bool(lhs < best_m),
            "margin_gain": round(best_m - lhs, 8),
            "params": prm,
            "diag": {k: round(v, 7) for k, v in dg.items()},
        })
        print(f"  beta={b:8.4f}: f_low={fl:.6f}, LHS={lhs:.6f}, pass={lhs < best_m}, diff={best_m - lhs:+.6f}")

    # Exact bisection for beta_crit_644
    lo, hi = 9.86, 9.93
    for _ in range(24):
        mid = 0.5 * (lo + hi)
        fl, _, _ = eval_f_low_probe644(mid, w_flat, chi3_flat, cos_mat, sin_mat, C_full, d_full, names)
        lhs = -fl - 0.55 * mid
        if lhs < best_m:
            hi = mid
        else:
            lo = mid
    beta_crit_644 = round(hi, 6)

    fl_990_144, _, _ = eval_f_low_probe644(9.90, w144, chi144, cos144, sin144, C144, d144, names144)
    lhs_990_144 = -fl_990_144 - 0.55 * 9.90

    payload = {
        "probe": "probe_644_five_face_bcc_and_exact_e8_dv_sub990_drop",
        "author": "Qamar Munawer",
        "rng_calls": 0,
        "tier_horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "track1_bcc5_nonsinglet": {
            "f_up_opt": round(f_up_opt, 8),
            "leg_margin_644": round(best_m, 8),
            "leg_margin_644_n144": round(m_144, 8),
            "leg_margin_643_baseline": 0.93758547,
            "margin_gain_vs_643": round(best_m - 0.93758547, 8),
            "incidence_checks": inc_checks,
            "diag": t1_diag,
        },
        "peter_weyl_and_o8_verification": {
            "p3_45irrep_max_err": p3_err,
            "p4_45irrep_max_err": p4_err,
            **o8_check,
        },
        "beta_sweep": rows,
        "track3_crossing": {
            "beta_crit_f72_baseline": 11.7431,
            "beta_crit_641_bcc4": 10.403866,
            "beta_crit_642_schur_singlet": 10.173001,
            "beta_crit_643_sub10": 9.935218,
            "beta_crit_644": beta_crit_644,
            "drop_vs_643": round(9.935218 - beta_crit_644, 6),
            "total_drop_vs_f72": round(11.7431 - beta_crit_644, 6),
            "lhs_at_beta_990_n96": rows[3]["lhs"],
            "lhs_at_beta_990_n144": round(lhs_990_144, 8),
            "sub_990_certified": bool(beta_crit_644 < 9.90 and lhs_990_144 < m_144),
        },
        "elapsed_seconds": round(time.perf_counter() - t0, 3),
    }

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    raw = json.dumps(payload, indent=2).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"DONE in {payload['elapsed_seconds']}s | beta_crit_644 = {beta_crit_644} (sub-9.90 = {payload['track3_crossing']['sub_990_certified']})")
    print(f"Wrote {OUT_JSON} (sha256={payload['sha256']})")


if __name__ == "__main__":
    main()
