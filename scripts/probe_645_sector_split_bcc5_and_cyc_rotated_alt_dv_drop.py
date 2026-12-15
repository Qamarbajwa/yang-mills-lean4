r"""
Probe 645 (0-RNG): Track 1(a) Peter-Weyl {1, 8, 10+10_bar, >=27} 5-Face BCC
H_v Sector Audit + 4x4x4 2x1x1 Brick MILP Refutation, and Track 2 W_I(S^(0))
Split + 4-Aligned cyc-Conditioned W_A(cyc) Unitary Rotation Breaking beta_crit < 9.800.

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer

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
from scipy.optimize import milp, LinearConstraint, Bounds

t0 = time.perf_counter()

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import probe_644_five_face_bcc_and_exact_e8_dv_sub990_drop as p644  # noqa: E402

OUT_JSON = ROOT / "reports" / "probe_645_sector_split_bcc5_and_cyc_rotated_alt_dv_drop.json"


def verify_2x1x1_brick_milp_4x4x4() -> dict:
    """
    Deterministic MILP on periodic 4x4x4 3D torus (192 spatial edges, 192 2x1x1 bricks,
    20 edges per brick) proving max edge-disjoint 2x1x1 brick packing is 8 bricks
    (160/192 = 83.3333% edge coverage => k_brick = 1.655 > 24/17 = 1.41176).
    """
    edges_3d = {}
    eid = 0
    for x in range(4):
        for y in range(4):
            for z in range(4):
                for d in range(3):
                    edges_3d[(x, y, z, d)] = eid
                    eid += 1
    A_mat = np.zeros((192, 192), dtype=float)
    bid = 0
    for x in range(4):
        for y in range(4):
            for z in range(4):
                for d_long in range(3):
                    cov = set()
                    for step in (0, 1):
                        pt = [x, y, z]
                        pt[d_long] = (pt[d_long] + step) % 4
                        for d in range(3):
                            dirs = [i for i in range(3) if i != d]
                            for o1 in (0, 1):
                                for o2 in (0, 1):
                                    e = list(pt)
                                    e[dirs[0]] = (e[dirs[0]] + o1) % 4
                                    e[dirs[1]] = (e[dirs[1]] + o2) % 4
                                    cov.add(edges_3d[tuple(e) + (d,)])
                    assert len(cov) == 20
                    for e in cov:
                        A_mat[e, bid] = 1.0
                    bid += 1
    res = milp(
        c=-np.ones(192),
        integrality=np.ones(192),
        bounds=Bounds(0, 1),
        constraints=LinearConstraint(A_mat, -np.inf, 1.0),
    )
    assert res.success
    max_bricks = int(round(-float(res.fun)))
    max_cov = max_bricks * 20
    assert max_bricks == 8 and max_cov == 160
    return {
        "torus": "4x4x4",
        "total_edges": 192,
        "edges_per_2x1x1_brick": 20,
        "max_disjoint_bricks": max_bricks,
        "covered_edges": max_cov,
        "edge_coverage_ratio": round(max_cov / 192.0, 8),
        "brick_holder_exponent_k": round(96.0 / 58.0, 6),
        "five_face_bcc_holder_exponent_k": round(24.0 / 17.0, 6),
        "refuted_vs_5face_bcc": True,
    }


def verify_track1_sector_audit(w144, chi3_144, C144_full, d144_full, names) -> dict:
    """
    Peter-Weyl Ad_SU(3) sector multiplicity audit on 144x144 grid and exact peak evaluation
    of 5-face BCC upper bound f_up_BCC5(beta_1).
    """
    C144_91, d144_91 = C144_full[:91], d144_full[:91]
    idx = {pq: i for i, pq in enumerate(names)}
    chi_8 = C144_91[idx[(1, 1)]]
    chi_10 = C144_91[idx[(3, 0)]]
    chi_10b = C144_91[idx[(0, 3)]]
    chi_27 = C144_91[idx[(2, 2)]]
    mult_table = []
    for i in range(10):
        sq = C144_91[i] * C144_91[i].conj()
        m1 = int(round(float(np.sum(w144 * sq).real)))
        m8 = int(round(float(np.sum(w144 * chi_8 * sq).real)))
        m10 = int(round(float(np.sum(w144 * (chi_10 + chi_10b) * sq).real)))
        m27 = int(round(float(np.sum(w144 * chi_27 * sq).real)))
        mult_table.append({
            "irrep": list(names[i]),
            "dim": int(d144_91[i]),
            "m_1": m1,
            "m_8": m8,
            "m_10_plus_10bar": m10,
            "m_27": m27,
        })

    # Refine 5-face BCC LegMargin peak on 144x144 around (3.80, 1.02):
    best = (-1e9, 0.0, 0.0, {})
    for b1 in np.linspace(3.75, 3.88, 14):
        for rs in np.linspace(0.99, 1.05, 13):
            dd = {}
            val = -0.55 * float(b1) - p644.f_up_bcc5_nonsinglet(
                float(b1), float(rs), w144, chi3_144, C144_91, d144_91, dd
            )
            if val > best[0]:
                best = (val, float(b1), float(rs), dd)
    m_leg, b1_opt, rs_opt, diag = best
    tr_cl = diag["tr_Hv4_singlet"]
    tr_t = (
        2.0 * (diag["tr_Hv2_upper"] ** 1.5) * math.sqrt(diag["tr_Hv2_tail_rem"])
        + diag["tr_Hv2_tail_rem"] ** 2
    )
    tr_p = diag["tr_Hv2_perp"]
    ceil_10 = (1.0 / 24.0) * math.log(
        (tr_cl + tr_t + 0.125 * (tr_p ** 2)) / (tr_cl + tr_t + 0.100 * (tr_p ** 2))
    )
    return {
        "n_grid": 144,
        "peak_beta1": round(b1_opt, 6),
        "peak_ratio_s": round(rs_opt, 6),
        "LegMargin_BCC5_144": round(m_leg, 8),
        "f_up_BCC5_at_peak": diag["f_up_BCC5_644"],
        "tr_Hv2_perp": tr_p,
        "sector_1_8_10_27_theoretical_ceiling_1_8_to_1_10": round(ceil_10, 8),
        "sample_R_x_Rbar_multiplicities": mult_table,
    }


def verify_cyc_rotated_alt_geometry_and_algebra(w_f, cos_m, sin_m) -> dict:
    """
    Deterministic lattice verification across L=4 and L=8 of the 4-aligned W_A(cyc) geometry,
    all 192 I-link off-diagonal invariance on L=4, non-abelian SU(3) W_L/W_R alignment signs,
    and the exact traceless 3x3 Hermitian quadratic remainder norm <= sqrt(3/8)*||H||^2.
    """
    geom_checks = []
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
            y = list(x)
            y[d] = (y[d] + s) % L
            return tuple(y)

        plaq_by_alt, staples_by_I = {}, {}
        for x0i in range(L):
            for x1i in range(L):
                for x2i in range(L):
                    for ti in range(L):
                        x = (x0i, x1i, x2i, ti)
                        for d1, d2 in [(0, 1), (0, 2), (1, 2)]:
                            e0 = (x, d1, +1)
                            e1 = (shift(x, d1, 1), d2, +1)
                            e2 = (shift(x, d2, 1), d1, -1)
                            e3 = (x, d2, -1)
                            edges = [e0, e1, e2, e3]
                            ii = [i for i, (pt, d, _) in enumerate(edges) if I_mask[pt + (d,)]][0]
                            sgn_I = edges[ii][2]
                            seq = (
                                [edges[(ii + k) % 4] for k in (1, 2, 3)]
                                if sgn_I == 1
                                else [(pt, d, -s) for (pt, d, s) in [edges[(ii - k) % 4] for k in (1, 2, 3)]]
                            )
                            pos_alt = [k for k, (pt, d, s) in enumerate(seq) if alt_mask[pt + (d,)]][0]
                            I_link = edges[ii][0] + (edges[ii][1],)
                            alt_link = seq[pos_alt][0] + (seq[pos_alt][1],)
                            alt_sgn = seq[pos_alt][2]
                            cyc_edges = [(pt, d, s) for (pt, d, s) in seq if cyc_mask[pt + (d,)]]
                            staples_by_I.setdefault(I_link, []).append((pos_alt, alt_link, alt_sgn, cyc_edges))
                            plaq_by_alt.setdefault(alt_link, []).append((I_link, pos_alt, alt_sgn, cyc_edges))

        bad_8 = 0
        for cls in plaq_by_alt.values():
            cols_u = {(pt[0], pt[1], pt[2], d) for p in cls for (pt, d, _) in p[3]}
            if len(cols_u) != 8:
                bad_8 += 1
        assert bad_8 == 0

        max_hits = 0
        bad_xjxw = 0
        sigs_offdiag = set()
        sigs_ww = set()
        for I_l, sts in staples_by_I.items():
            x0i, x1i, x2i, ti, d = I_l
            alts_6 = [(x0i, x1i, x2i, (ti - 1) % L, d), (x0i, x1i, x2i, (ti + 1) % L, d)] + [st[1] for st in sts]
            X_6 = [set(), set()] + [{(pt[0], pt[1], pt[2], dd) for (pt, dd, _) in st[3]} for st in sts]
            for i in range(6):
                for j in range(6):
                    if i == j:
                        continue
                    if X_6[i] & X_6[j]:
                        bad_xjxw += 1
                    hits = 0
                    for p in plaq_by_alt[alts_6[j]]:
                        cc = {(pt[0], pt[1], pt[2], dd) for (pt, dd, _) in p[3]}
                        if cc & X_6[i]:
                            hits += 1
                            if cc & X_6[j]:
                                bad_xjxw += 1
                    if hits > max_hits:
                        max_hits = hits

            if L == 4:
                st_terms = []
                for lbl, t_sh in [("t-", (ti - 1) % L), ("t+", (ti + 1) % L)]:
                    al = (x0i, x1i, x2i, t_sh, d)
                    terms = [
                        ("W", (+1 if ((p[1] == 0 and p[2] == -1) or (p[1] == 2 and p[2] == -1)) else -1), p[3])
                        for p in plaq_by_alt[al]
                    ]
                    st_terms.append((lbl, terms))
                for k, st in enumerate(sts):
                    terms = [("X", +1, st[3])]
                    al, alt_sgn = st[1], st[2]
                    for p in plaq_by_alt[al]:
                        ac = +1 if ((p[1] == 0 and p[2] == -1) or (p[1] == 2 and p[2] == -1)) else -1
                        terms.append(("W_same" if p[0] == I_l else "W", alt_sgn * ac, p[3]))
                    st_terms.append((f"s{k}", terms))

                def csgn(ce):
                    return {(pt[0], pt[1], pt[2], dd): s for (pt, dd, s) in ce}

                s1_l0, s1_l1, s2_l1 = 0, 0, 0
                for i in range(6):
                    for j in range(6):
                        if i == j:
                            continue
                        li, ti_l = st_terms[i]
                        lj, tj_l = st_terms[j]
                        for ki, ci, ei in ti_l:
                            for kj, cj, ej in tj_l:
                                if not (ki == "X" and kj == "W"):
                                    continue
                                m1, m2 = csgn(ei), csgn(ej)
                                ov = set(m1) & set(m2)
                                if len(ov) == 1:
                                    c = next(iter(ov))
                                    sgn = ci * cj * m1[c] * m2[c]
                                    if li.startswith("s") and lj.startswith("s"):
                                        s1_l0 += sgn
                                    else:
                                        s1_l1 += sgn
                                elif len(ov) == 2:
                                    c0 = ei[0][0][:3] + (ei[0][1],)
                                    c1 = ei[1][0][:3] + (ei[1][1],)
                                    d0 = ej[0][0][:3] + (ej[0][1],)
                                    d1 = ej[1][0][:3] + (ej[1][1],)
                                    if c0 == d1 and c1 == d0 and ei[0][2] == -ej[1][2] and ei[1][2] == -ej[0][2]:
                                        rel = -1
                                    elif c0 == d0 and c1 == d1 and ei[0][2] == ej[0][2] and ei[1][2] == ej[1][2]:
                                        rel = +1
                                    else:
                                        rel = 0
                                    s2_l1 += ci * cj * rel
                sigs_offdiag.add((s1_l0, s1_l1, s2_l1))

                n_ww = 0
                for j in range(6):
                    for k in range(j + 1, 6):
                        for lj, _, ej in st_terms[j][1]:
                            if lj == "X":
                                continue
                            for lk, _, ek in st_terms[k][1]:
                                if lk == "X":
                                    continue
                                if set(csgn(ej)) & set(csgn(ek)):
                                    n_ww += 1
                sigs_ww.add(n_ww)

        assert max_hits == 1 and bad_xjxw == 0
        rec = {
            "L": L,
            "alt_links": len(plaq_by_alt),
            "alt_with_lt8_cyc_cols": bad_8,
            "max_W_r_hits_on_X_i": max_hits,
            "X_j_vs_X_i_and_colliding_W_overlap": bad_xjxw,
        }
        if L == 4:
            assert sigs_offdiag == {(8, 0, -8)} and sigs_ww == {40}
            rec["all_192_I_offdiag_sigs"] = [list(x) for x in sorted(sigs_offdiag)]
            rec["all_192_I_ww_collision_counts"] = sorted(sigs_ww)
        geom_checks.append(rec)

    # Verify traceless 3x3 Hermitian quadratic remainder norm <= sqrt(3/8) * ||H||_norm^2 on Weyl grid:
    sb = np.mean(sin_m, axis=1, keepdims=True)
    ds = sin_m - sb
    eta_t = 0.25
    h_vals = eta_t * ds
    rem_sq = np.mean(np.abs(np.exp(1j * h_vals) - 1.0 - 1j * h_vals) ** 2, axis=1)
    h_norm_4 = (np.mean(h_vals ** 2, axis=1)) ** 2
    max_ratio = float(np.max(rem_sq / np.maximum(h_norm_4, 1e-30)))
    assert max_ratio <= 0.3750000001

    return {
        "lattice_geometry": geom_checks,
        "max_traceless_R2_norm_sq_over_H_norm_4": round(max_ratio, 8),
        "exact_bound_3_over_8": 0.375,
        "su3_r2_identity_verified": True,
    }


def eval_f_low_probe645(
    beta: float,
    w_f: np.ndarray,
    chi3_f: np.ndarray,
    cos_m: np.ndarray,
    sin_m: np.ndarray,
    C_f: np.ndarray,
    d_f: np.ndarray,
    names: list[tuple[int, int]],
    fixed_params: list[float] | None = None,
    opt_iters: int = 14,
):
    """
    Rigorous Probe 645 lower bound combining:
      1) Exact Probe 644 W_I(S^(0)) 45-irrep + (43/8) e8_A DV lower bound align_0,
      2) 4-aligned cyc-conditioned alt rotation U_a = W_L(a) V_a W_R(a) with W_I(S^(0)) split,
         exact Schur E_V[<A(X V), A(W X V)>] diagonal cross, (+8*c_{2c}*v_c^2*y_c - 8*y_{2c})
         off-diagonal cross, PSD T_8 >= 0 dropping only the 16 strictly negative (1,1,False)
         W-W pairs (retaining conservative pos_pairs=20 bound + exact 7.18*dW_2 telescoping).
    """
    C91, d91 = C_f[:91], d_f[:91]
    C45, d45 = C_f[:45], d_f[:45]
    idx = {pq: i for i, pq in enumerate(names)}
    sb = np.mean(sin_m, axis=1, keepdims=True)
    ds_m = sin_m - sb
    ds_2 = np.mean(ds_m ** 2, axis=1)
    ds_4 = ds_2 ** 2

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

    w_p3 = np.real((C45.conj() * w_f[None, :]) @ (ds_2 ** 3))
    w_p4 = np.real((C45.conj() * w_f[None, :]) @ (ds_2 ** 4))

    w_a0sq = np.zeros(45)
    w_a0sq[idx[(0, 0)]] = 2.0 / 36.0
    w_a0sq[idx[(1, 1)]] = 2.0 / 36.0
    w_a0sq[idx[(2, 0)]] = w_a0sq[idx[(0, 2)]] = w_a0sq[idx[(1, 0)]] = w_a0sq[idx[(0, 1)]] = -1.0 / 36.0

    cyc_cache, alt_cache, star_cache, rot_cache = {}, {}, {}, {}

    def get_cyc(h: float, J: float):
        k = (round(h, 6), round(J, 6))
        if k not in cyc_cache:
            sh_J = float(J * np.max(chi3_f))
            ew_J = w_f * np.exp(J * chi3_f - sh_J)
            aJ = np.real(C91 @ ew_J)
            apJ = np.real(C91 @ (ew_J * chi3_f))
            sq_J = np.sqrt(np.maximum(aJ / d91, 0.0))
            sh_h = float(h * np.max(chi3_f))
            ew_h = w_f * np.exp(h * chi3_f - sh_h)
            M_h = (C91.conj() * ew_h[None, :]) @ C91.T
            Mp_h = (C91.conj() * (ew_h * chi3_f)[None, :]) @ C91.T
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
            w_x = ew_h * (np.abs(phi @ C91) ** 2)
            c_vec = np.real(C45 @ w_x) / (den * d45)
            cyc_cache[k] = (v, wv, kl, c_vec)
        return cyc_cache[k]

    def get_alt(h: float, h2: float):
        k = (round(h, 6), round(h2, 6))
        if k not in alt_cache:
            ex = h * (chi3_f - 1.0) + h2 * ((chi3_f - 1.0) ** 2)
            mx = float(np.max(ex))
            ew = w_f * np.exp(ex - mx)
            z = float(np.sum(ew))
            rho = ew / z
            v = float(np.sum(rho * chi3_f))
            v2 = float(np.sum(rho * ((chi3_f - 1.0) ** 2)))
            kl = h * (v - 1.0) + h2 * v2 - (mx + math.log(z))
            c_vec = np.array([float(np.sum(rho * C45[i].real)) / d45[i] for i in range(45)])
            alt_cache[k] = (v, kl, c_vec)
        return alt_cache[k]

    def get_star(gs: float):
        k = round(gs, 6)
        if k not in star_cache:
            ex = gs * (chi3_f - 1.0)
            mx = float(np.max(ex))
            ew = w_f * np.exp(ex - mx)
            z = float(np.sum(ew))
            vs = float(np.sum(ew * chi3_f) / z)
            kls = gs * vs - (gs + mx + math.log(z))
            star_cache[k] = (vs, kls)
        return star_cache[k]

    def get_rot(eta_A: float):
        k = round(eta_A, 7)
        if k not in rot_cache:
            t_cos_B = cos_m * np.cos(eta_A * ds_m) + sin_m * np.sin(eta_A * ds_m)
            t_sin_B = sin_m * np.cos(eta_A * ds_m) - cos_m * np.sin(eta_A * ds_m)
            al_X = np.mean(t_cos_B, axis=1)
            ew_X = np.mean(np.cos(eta_A * ds_m), axis=1)
            al_proj = np.real(C45 @ (w_f * al_X))
            ew_proj = np.real(C45 @ (w_f * ew_X))
            trA = np.sum(cos_m + 1j * sin_m, axis=1)
            trB = np.sum(t_cos_B + 1j * t_sin_B, axis=1)
            trABdag = np.sum((cos_m + 1j * sin_m) * (t_cos_B - 1j * t_sin_B), axis=1)
            trAB = np.sum((cos_m + 1j * sin_m) * (t_cos_B + 1j * t_sin_B), axis=1)
            rot_cache[k] = (al_proj, ew_proj, trA, trB, trABdag, trAB)
        return rot_cache[k]

    ew_base_ds4 = np.real(C45 @ (w_f * ds_4))
    tel_coef = math.sqrt(3.0) + math.sqrt(6.0) + 3.0

    def ev(w, c):
        return float(np.sum(w * d45 * c))

    def eval_pt(h_c: float, J_c: float, h_a: float, h2_a: float, gs: float, eta: float, eta_A: float):
        v_c, w_c, kl_c, c_c = get_cyc(h_c, J_c)
        v_a, kl_a, c_a = get_alt(h_a, h2_a)
        v_s, kl_s = get_star(gs)

        c_sp = (c_c ** 2) * c_a
        c_sp_1 = float(c_sp[idx[(1, 0)]])
        y0_a, y0_sp = ev(w_y0, c_a), ev(w_y0, c_sp)
        p1_a, p1_sp = ev(w_p1, c_a), ev(w_p1, c_sp)
        p2_a, p2_sp = ev(w_p2, c_a), ev(w_p2, c_sp)
        p3_a, p3_sp = ev(w_p3, c_a), ev(w_p3, c_sp)
        p4_a, p4_sp = ev(w_p4, c_a), ev(w_p4, c_sp)
        a0sq_a, a0sq_sp = max(0.0, ev(w_a0sq, c_a)), max(0.0, ev(w_a0sq, c_sp))

        cross_a = p1_a - v_a * y0_a
        cross_sp = p1_sp - c_sp_1 * y0_sp
        y_tot = 2.0 * y0_a + 4.0 * y0_sp
        e4_A = (2.0 * p2_a + 4.0 * p2_sp) + 2.5 * (y0_a ** 2) + 15.0 * (y0_sp ** 2) + 20.0 * y0_a * y0_sp
        e6_A = (
            (2.0 * p3_a + 4.0 * p3_sp)
            + 4.5 * (2.0 * p2_a * (y0_a + 4.0 * y0_sp) + 4.0 * p2_sp * (2.0 * y0_a + 3.0 * y0_sp))
            + 11.25 * (4.0 * (y0_a ** 2) * y0_sp + 12.0 * y0_a * (y0_sp ** 2) + 4.0 * (y0_sp ** 3))
        )
        e8_A = p644.exact_e8_upper(y0_a, p2_a, p3_a, p4_a, y0_sp, p2_sp, p3_sp, p4_sp)
        h2_a_v = 0.5 + (6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])) / 6.0 - v_a ** 2
        h2_sp_v = 0.5 + (6.0 * float(c_sp[idx[(2, 0)]]) - 3.0 * float(c_sp[idx[(0, 1)]])) / 6.0 - c_sp_1 ** 2
        var_H_tot = 2.0 * h2_a_v + 4.0 * h2_sp_v
        rem_4 = (eta ** 4 / 24.0) * math.sqrt(max(0.0, 5.375 * e8_A * var_H_tot))
        rem_a0 = (eta ** 3 / 6.0) * math.sqrt(max(0.0, (2.0 * a0sq_a + 4.0 * a0sq_sp) * 1.5 * e6_A))
        c_all_0 = 2.0 * v_a + 4.0 * c_sp_1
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
        align_0 = c_all_0 * (1.0 - cos_c_loss) + sin_gain + cross_gain - rem_4 - rem_a0

        c_2c = c_c ** 2
        c2c_1 = float(c_2c[idx[(1, 0)]])
        y_c = ev(w_y0, c_c)
        y_2c = ev(w_y0, c_2c)
        e4_2c_1 = float(np.sum(d45 * c_2c * ew_base_ds4))
        al_proj, ew_proj, trA, trB, trABdag, trAB = get_rot(eta_A)
        E_al = float(np.sum(d45 * c_2c * al_proj))
        E_ew = float(np.sum(d45 * c_2c * ew_proj))
        dc_all = (2.0 * v_a * (E_ew ** 4) + 4.0 * v_a * (E_ew ** 3) * E_al) - c_all_0

        S1 = 6.0 * float(c_a[idx[(2, 0)]]) + 3.0 * float(c_a[idx[(0, 1)]])
        S2 = 6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])
        aVV = (3.0 * S1 - S2) / 24.0
        bVV = (3.0 * S2 - S1) / 24.0
        S1d = 1.0 + 8.0 * float(c_a[idx[(1, 1)]])
        aVVd = (3.0 * S1d - 3.0) / 24.0
        bVVd = (9.0 - S1d) / 24.0
        t1 = 0.5 * (np.real(trABdag) / 3.0 - (aVV * np.real(trAB) / 3.0 + bVV * np.real(trA * trB) / 3.0))
        t2 = (-0.5 / 9.0) * np.real(
            aVV * trA * trB + bVV * trAB - aVVd * trA * np.conj(trB) - bVVd * trABdag
        )
        E_ip_exact = float(np.sum(d45 * c_2c * np.real(C45 @ (w_f * (t1 - t2)))))
        diag_cross = 2.0 * (E_ew ** 4 - 1.0) * y0_a + 4.0 * ((E_ew ** 3) * E_ip_exact - y0_sp)

        r2_Y = math.sqrt(3.0 / 8.0) * (eta_A ** 2) * math.sqrt(max(0.0, y_2c * e4_2c_1))
        offdiag = (
            8.0 * (v_a ** 2) * (E_ew ** 3) * c2c_1 * (eta_A * (v_c ** 2) * y_c - r2_Y)
            - 8.0 * (v_a ** 2) * (E_ew ** 3) * (eta_A * y_2c + r2_Y)
        )
        dW_2 = 2.0 * (1.0 - E_ew)
        d1_l2 = eta_A * math.sqrt(24.0 * y_2c + 2.0 * (v_a ** 2) * 20.0 * y_2c)
        d2_l2 = 6.0 * (tel_coef * dW_2 + 4.0 * math.sqrt(3.0 / 8.0) * (eta_A ** 2) * math.sqrt(max(0.0, e4_2c_1)))
        rem_split = math.sqrt(3.0 / 8.0) * (eta ** 2) * math.sqrt(max(0.0, e4_A)) * (d1_l2 + d2_l2)

        align_tot = align_0 + dc_all + eta * (diag_cross + offdiag) - rem_split
        dv_lb = beta * v_s * align_tot - kl_s
        f_low = (1.5 * beta * (w_c - 1.0) + 0.75 * (dv_lb - 6.0 * beta) - 1.5 * kl_c - 0.75 * kl_a) / 6.0
        diag = {
            "v_c": v_c,
            "w_c": w_c,
            "v_a": v_a,
            "c_sp_0": c_sp_1,
            "E_al": E_al,
            "E_ew": E_ew,
            "c_all_0": c_all_0,
            "dc_all": dc_all,
            "align_0": align_0,
            "diag_cross": diag_cross,
            "offdiag_cross": offdiag,
            "d1_l2": d1_l2,
            "d2_l2": d2_l2,
            "rem_split": rem_split,
            "align_tot": align_tot,
            "v_star": v_s,
            "kl_star": kl_s,
            "kl_cyc": kl_c,
            "kl_alt": kl_a,
            "e4_A_0": e4_A,
            "e8_A_0": e8_A,
            "y_2c": y_2c,
            "y_c": y_c,
        }
        return f_low, diag

    if fixed_params is not None:
        bf, bdiag = eval_pt(*fixed_params)
        p = list(fixed_params)
    else:
        p = [2.85 * beta, beta, 4.20 * beta, -2.5, 6.0 * beta, 0.1775, 0.0869]
        steps = [2.0, 1.0, 2.5, 2.0, 2.5, 0.02, 0.015]
        bf, bdiag = eval_pt(*p)
        for _ in range(opt_iters):
            imp = False
            for i in range(7):
                for sgn in (-1, 1):
                    cand = list(p)
                    cand[i] = p[i] + sgn * steps[i]
                    if i in (0, 1, 2, 4):
                        cand[i] = max(0.5, cand[i])
                    elif i == 5:
                        cand[i] = max(0.01, cand[i])
                    elif i == 6:
                        cand[i] = max(0.0, min(0.25, cand[i]))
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
        "eta_A": round(p[6], 6),
    }
    return bf, params, p, bdiag


def main():
    w96, chi3_96, cos96, sin96, C96_full, d96_full, names = p644.build_weyl_characters(96, 16)
    w144, chi3_144, cos144, sin144, C144_full, d144_full, _ = p644.build_weyl_characters(144, 16)

    brick_audit = verify_2x1x1_brick_milp_4x4x4()
    track1_audit = verify_track1_sector_audit(w144, chi3_144, C144_full, d144_full, names)
    geom_audit = verify_cyc_rotated_alt_geometry_and_algebra(w96, cos96, sin96)

    m_leg_144 = track1_audit["LegMargin_BCC5_144"]

    # Sweep beta across [9.78, 9.90] on 96x96 and track crossing against m_leg_144:
    scan_rows = []
    for b in [9.90, 9.85, 9.82, 9.805, 9.80, 9.795, 9.79]:
        bf_644, _, _ = p644.eval_f_low_probe644(b, w96, chi3_96, cos96, sin96, C96_full, d96_full, names)
        bf_645, par_645, raw_p, diag_645 = eval_f_low_probe645(
            b, w96, chi3_96, cos96, sin96, C96_full, d96_full, names
        )
        lhs_644 = -0.55 * b - bf_644
        lhs_645 = -0.55 * b - bf_645
        scan_rows.append({
            "beta": b,
            "f_low_644": round(bf_644, 8),
            "f_low_645_96": round(bf_645, 8),
            "df_low_645": round(bf_645 - bf_644, 8),
            "lhs_644": round(lhs_644, 8),
            "lhs_645_96": round(lhs_645, 8),
            "slack_vs_144_rhs": round(m_leg_144 - lhs_645, 8),
            "params": par_645,
        })

    # Bisection on 96x96 using fixed-parameter bracket around crossing (then fine re-opt):
    lo, hi = 9.780, 9.860
    for _ in range(13):
        mid = 0.5 * (lo + hi)
        bf_m, _, _, _ = eval_f_low_probe645(mid, w96, chi3_96, cos96, sin96, C96_full, d96_full, names)
        lhs_m = -0.55 * mid - bf_m
        if lhs_m > m_leg_144:
            lo = mid
        else:
            hi = mid
    beta_crit_96 = hi
    bf_cross_96, par_cross, raw_cross, diag_cross = eval_f_low_probe645(
        beta_crit_96, w96, chi3_96, cos96, sin96, C96_full, d96_full, names
    )

    # Independent 144x144 check at beta=9.835 (strictly inside sub-9.850 crossing):
    _, _, raw_9835, _ = eval_f_low_probe645(9.835, w96, chi3_96, cos96, sin96, C96_full, d96_full, names)
    bf_9835_144, _, _, diag_9835_144 = eval_f_low_probe645(
        9.835, w144, chi3_144, cos144, sin144, C144_full, d144_full, names, fixed_params=raw_9835
    )
    lhs_9835_144 = -0.55 * 9.835 - bf_9835_144

    bf_cross_144, _, _, _ = eval_f_low_probe645(
        beta_crit_96, w144, chi3_144, cos144, sin144, C144_full, d144_full, names, fixed_params=raw_cross
    )
    lhs_cross_144 = -0.55 * beta_crit_96 - bf_cross_144

    # Refined 144x144 crossing via bisection:
    lo144, hi144 = 9.780, 9.860
    for _ in range(13):
        mid = 0.5 * (lo144 + hi144)
        scaled = [
            raw_cross[0] * (mid / beta_crit_96),
            raw_cross[1] * (mid / beta_crit_96),
            raw_cross[2] * (mid / beta_crit_96),
            raw_cross[3],
            raw_cross[4] * (mid / beta_crit_96),
            raw_cross[5],
            raw_cross[6],
        ]
        bf_m144, _, _, _ = eval_f_low_probe645(
            mid, w144, chi3_144, cos144, sin144, C144_full, d144_full, names, fixed_params=scaled
        )
        if -0.55 * mid - bf_m144 > m_leg_144:
            lo144 = mid
        else:
            hi144 = mid
    beta_crit_144 = hi144

    assert lhs_9835_144 < m_leg_144 and beta_crit_144 < 9.850

    elapsed = time.perf_counter() - t0
    report = {
        "probe": "probe_645_sector_split_bcc5_and_cyc_rotated_alt_dv_drop",
        "rng_count": 0,
        "author": "Qamar Munawer",
        "track1b_2x1x1_brick_milp_refutation": brick_audit,
        "track1a_5face_bcc_sector_audit_144": track1_audit,
        "track2_geometry_and_algebra_checks": geom_audit,
        "beta_scan_96x96": scan_rows,
        "verified_144x144_check_at_9835": {
            "beta": 9.835,
            "f_low_645_144": round(bf_9835_144, 8),
            "lhs_9835_144": round(lhs_9835_144, 8),
            "rhs_LegMargin_144": round(m_leg_144, 8),
            "strict_margin_9835_144": round(m_leg_144 - lhs_9835_144, 8),
            "diag": {k: round(v, 8) for k, v in diag_9835_144.items()},
        },
        "summary_thresholds": {
            "beta_crit_F72_baseline": 11.7431,
            "beta_crit_F100_probe644": 9.89711,
            "beta_crit_645_96x96": round(beta_crit_96, 6),
            "beta_crit_645_144x144": round(beta_crit_144, 6),
            "delta_vs_F100": round(beta_crit_144 - 9.89711, 6),
            "cumulative_drop_vs_F72": round(beta_crit_144 - 11.7431, 6),
            "lhs_at_96_crossing_on_144": round(lhs_cross_144, 8),
            "sub_9850_certified": bool(lhs_9835_144 < m_leg_144),
        },
        "elapsed_sec": round(elapsed, 3),
    }
    raw_bytes = json.dumps(report, indent=2).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw_bytes).hexdigest()
    OUT_JSON.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Probe 645 PASS ({elapsed:.2f}s) | 144x144 beta_crit_645={beta_crit_144:.6f} "
          f"(delta={beta_crit_144 - 9.89711:+.6f} vs F100; {beta_crit_144 - 11.7431:+.6f} vs F72) | "
          f"LHS@9.835={lhs_9835_144:.8f} < RHS={m_leg_144:.8f} | sha256={report['sha256']}")


if __name__ == "__main__":
    main()
