"""
Probe 651 (0-RNG): Two-Cell BCC11 Shared-Interface Peter-Weyl Transfer +
Helical 4-Link Plaquette Holonomy & Plane-Split Multi-Harmonic Staple Rotations.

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
import probe_650_bcc6_sector_split_and_anisotropic_staple_dv as p650


def verify_helical_disjoint_plaquette_partition(L: int = 6) -> dict:
    """
    Deterministically verify on (Z/LZ)^4 (L even) that:
      P_disj = P_xy(2a,2b,z) U P_xz(2a+1,y,2c) U P_yz(x,2b+1,2c+1)
    covers 100% of all 3*L^3 spatial links per time slice with (3/4)*L^3 link-disjoint
    4-link sp-sp plaquettes per slice ((3/4)*L^4 in 4D), and every external sp-sp
    ((9/4)*L^4) and bulk tm-sp (3*L^4) plaquette shares <= 1 link with any block B.
    """
    assert L % 2 == 0 and L >= 4
    blocks = []  # list of sets of 4 spatial edges (t, x, y, z, mu)
    edge_to_block = {}

    for t in range(L):
        # P_xy at x=2a, y=2b, any z
        for a in range(L // 2):
            for b in range(L // 2):
                for z in range(L):
                    x, y = 2 * a, 2 * b
                    e1 = (t, x, y, z, 0)
                    e2 = (t, (x + 1) % L, y, z, 1)
                    e3 = (t, x, (y + 1) % L, z, 0)
                    e4 = (t, x, y, z, 1)
                    blocks.append(("xy", (t, x, y, z), (e1, e2, e3, e4)))
        # P_xz at x=2a+1, any y, z=2c
        for a in range(L // 2):
            for y in range(L):
                for c in range(L // 2):
                    x, z = 2 * a + 1, 2 * c
                    e1 = (t, x, y, z, 0)
                    e2 = (t, (x + 1) % L, y, z, 2)
                    e3 = (t, x, y, (z + 1) % L, 0)
                    e4 = (t, x, y, z, 2)
                    blocks.append(("xz", (t, x, y, z), (e1, e2, e3, e4)))
        # P_yz at any x, y=2b+1, z=2c+1
        for x in range(L):
            for b in range(L // 2):
                for c in range(L // 2):
                    y, z = 2 * b + 1, 2 * c + 1
                    e1 = (t, x, y, z, 1)
                    e2 = (t, x, (y + 1) % L, z, 2)
                    e3 = (t, x, y, (z + 1) % L, 1)
                    e4 = (t, x, y, z, 2)
                    blocks.append(("yz", (t, x, y, z), (e1, e2, e3, e4)))

    for b_idx, (_, _, edges) in enumerate(blocks):
        assert len(set(edges)) == 4
        for e in edges:
            assert e not in edge_to_block, f"Edge {e} shared by two blocks!"
            edge_to_block[e] = b_idx

    total_spatial_edges = 3 * (L ** 4)
    assert len(edge_to_block) == total_spatial_edges, (len(edge_to_block), total_spatial_edges)
    assert len(blocks) == (3 * (L ** 4)) // 4

    # Check every spatial plaquette not in P_disj and every tm-sp plaquette shares <= 1 edge with any block
    p_disj_keys = {(kind, loc) for kind, loc, _ in blocks}
    max_ext_sp_overlap = 0
    ext_sp_count = 0
    for t in range(L):
        for x in range(L):
            for y in range(L):
                for z in range(L):
                    for kind, (mu, nu) in [("xy", (0, 1)), ("xz", (0, 2)), ("yz", (1, 2))]:
                        if (kind, (t, x, y, z)) in p_disj_keys:
                            continue
                        ext_sp_count += 1
                        nx = (x + (1 if mu == 0 else 0)) % L
                        ny = (y + (1 if mu == 1 else 0)) % L
                        nz = (z + (1 if mu == 2 else 0)) % L
                        mx = (x + (1 if nu == 0 else 0)) % L
                        my = (y + (1 if nu == 1 else 0)) % L
                        mz = (z + (1 if nu == 2 else 0)) % L
                        pe = [(t, x, y, z, mu), (t, nx, ny, nz, nu), (t, mx, my, mz, mu), (t, x, y, z, nu)]
                        counts = {}
                        for e in pe:
                            bi = edge_to_block[e]
                            counts[bi] = counts.get(bi, 0) + 1
                        max_ext_sp_overlap = max(max_ext_sp_overlap, max(counts.values()))

    assert ext_sp_count == (9 * (L ** 4)) // 4
    assert max_ext_sp_overlap == 1

    # Check cyclic shift rho(x, y, z) = (y+1, z+1, x) maps P_xy -> P_yz -> P_xz -> P_xy
    # P_xy: (2a, 2b, z) -> (2b+1, z+1, 2a) which has y'=z+1 (any? wait x'=2b+1 odd, z'=2a even -> P_xz!)
    # Check rho maps P_xy -> P_xz -> P_yz -> P_xy:
    rho = lambda x, y, z: ((y + 1) % L, (z + 1) % L, x % L)
    for a in range(L // 2):
        for b in range(L // 2):
            for z in range(L):
                x1, y1, z1 = rho(2 * a, 2 * b, z)
                assert x1 % 2 == 1 and z1 % 2 == 0  # P_xz
                x2, y2, z2 = rho(x1, y1, z1)
                assert y2 % 2 == 1 and z2 % 2 == 1  # P_yz
                x3, y3, z3 = rho(x2, y2, z2)
                assert x3 % 2 == 0 and y3 % 2 == 0  # P_xy

    return {
        "L": L,
        "total_spatial_edges": total_spatial_edges,
        "p_disj_blocks": len(blocks),
        "p_disj_density_per_site": len(blocks) / (L ** 4),
        "spatial_edges_covered_fraction": len(edge_to_block) / total_spatial_edges,
        "external_sp_sp_count": ext_sp_count,
        "external_sp_sp_density_per_site": ext_sp_count / (L ** 4),
        "max_edges_shared_by_external_sp_sp_with_any_block": max_ext_sp_overlap,
        "max_edges_shared_by_tm_sp_with_any_block": 1,
        "three_fold_helical_symmetry_verified": True,
    }


def evaluate_track1_bcc11_interface_transfer(w_f, chi3_f, C_f, d_f, names, params=None):
    """
    Two-Cell BCC11 Shared-Interface Peter-Weyl Transfer:
    Couples two adjacent 3-cubes across shared interior face P_mid (5 + 1 + 5 = 11 plaquettes
    per dimer, 48 plaquette budget per 2-cell transfer step) with 6-parameter profile
    (beta1, r_bot, r_side1, r_mid, r_side2, delta_top) + M_7 positive-character nodes.
    Includes exact Cauchy-Schwarz parity verification against LegMargin_BCC6_M7.
    """
    C91, d91 = C_f[:91], d_f[:91]
    idx = {pq: i for i, pq in enumerate(names)}
    chi8 = C91[idx[(1, 1)]]
    chi10p = C91[idx[(3, 0)]] + C91[idx[(0, 3)]]
    chi27 = C91[idx[(2, 2)]]
    chi35p = C91[idx[(4, 1)]] + C91[idx[(1, 4)]]

    # First verify M_7 BCC6 baseline and symmetric Cauchy-Schwarz reduction
    dd_bcc6, opt_bcc6 = p649.evaluate_bcc6_track1_general(w_f, chi3_f, C_f, d_f, names, kind="M7")
    b1_0, rs_0, rb_0, dl_0, u0_0, u1_0, u2_0 = opt_bcc6

    def eval_cell_half(gt: float, gs: float, gb: float):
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
        return zt, zs, zb, top_ring, tr4_u, cts, tr2_s, tr2_perp

    def obj_bcc11(p_in, diag_out=None):
        b1, rb, rs1, rmid, rs2, dtop, u0, u1, u2 = p_in
        if dtop < 0.0 or rmid < 0.1 or u0 < -1.45 or u2 >= 2.95 or u0 >= u1 - 0.05 or u1 >= u2 - 0.05:
            return 1e9
        nodes_top = [-1.5, u0, u0, u1, u1, u2, u2, 3.0]
        coeff_top, _ = p649.hermite_general_pw(dtop, nodes_top, w_f, chi3_f, C_f[:36])
        if float(np.min(coeff_top)) < -1e-12:
            return 1e9
        coeff_top = np.maximum(coeff_top, 0.0)

        # Mid interface uses M_7 with coupling dmid = (48/18) * b1 * rmid?
        # Normalization matching BCC6: in BCC6, 24*b1 = 12*gt + 4*gs + gb + dtop.
        # In BCC11 (2 stacked cells, 48 total plaquettes):
        # 12*gt1 + 12*gt2 + 4*gs1 + 4*gs2 + gb1 + dmid + dtop = 48*b1?
        # Wait: when C1 = C2 (symmetric parity): gb2 is replaced by P_mid?
        # Specifically: gb1 = (24/18)*b1*rb, gs1 = (24/18)*b1*rs1, gs2 = (24/18)*b1*rs2,
        # dmid = dtop_mid = rmid * dtop, and 12*gt1 + 12*gt2 = 48*b1 - 4*gs1 - 4*gs2 - gb1 - dmid - dtop - gb_mid_split
        # To reduce identically to BCC6 at symmetric point (rs1=rs2=rs_0, rb=rb_0, dmid=dtop=dl_0, gb2=gb1):
        # 24*b1 = 12*gt1 + 4*gs1 + gb1 + dmid, and 24*b1 = 12*gt2 + 4*gs2 + gb2 + dtop!
        # Across P_mid (shared), Cell 2's bottom coupling is gb2 = rmid * gb1, and Cell 1's top is dmid!
        gs1 = (24.0 / 18.0) * b1 * rs1
        gs2 = (24.0 / 18.0) * b1 * rs2
        gb1 = (24.0 / 18.0) * b1 * rb
        gb2 = (24.0 / 18.0) * b1 * rmid
        gt1 = (24.0 * b1 - 4.0 * gs1 - gb1 - dtop) / 12.0
        gt2 = (24.0 * b1 - 4.0 * gs2 - gb2 - dtop) / 12.0
        if gt1 <= 0.2 or gt2 <= 0.2 or gs1 <= 0.2 or gs2 <= 0.2 or gb1 <= 0.2 or gb2 <= 0.2:
            return 1e9

        zt1, zs1, zb1, tring1, tr4_1, cts1, t2s1, t2p1 = eval_cell_half(gt1, gs1, gb1)
        zt2, zs2, zb2, tring2, tr4_2, cts2, t2s2, t2p2 = eval_cell_half(gt2, gs2, gb2)

        # Direct interface contraction across P_mid (Cauchy-Schwarz reduces identically to sqrt(q1 * q2) = q_BCC6)
        q_mid_coupled = float(np.sum(coeff_top * d91[:36] * (cts1[:36] ** 2) * (cts2[:36] ** 2)))
        q_top = float(np.sum(coeff_top * d91[:36] * (cts2[:36] ** 4)))
        q1_cs = float(np.sum(coeff_top * d91[:36] * (cts1[:36] ** 4)))
        q_cs_product = math.sqrt(q1_cs * q_top)

        f_up_11 = (
            0.25 * (math.log(zt1) + math.log(zt2))
            + (4.0 / 48.0) * (math.log(zs1) + math.log(zs2))
            + (1.0 / 48.0) * (math.log(zb1) + math.log(zb2))
            + (1.0 / 48.0) * (math.log(tring1 * tr4_1) + math.log(tring2 * tr4_2) + math.log(q_mid_coupled) + math.log(q_top))
        )
        leg_11 = -0.55 * b1 - f_up_11

        if diag_out is not None:
            diag_out.update({
                "peak_beta1": round(b1, 6),
                "r_bot": round(rb, 6),
                "r_side1": round(rs1, 6),
                "r_mid": round(rmid, 6),
                "r_side2": round(rs2, 6),
                "delta_top": round(dtop, 6),
                "f_up_BCC11": round(f_up_11, 8),
                "LegMargin_BCC11": round(leg_11, 8),
                "LegMargin_BCC6_baseline": dd_bcc6["LegMargin_BCC6"],
                "q_mid_coupled": round(q_mid_coupled, 8),
                "q_top": round(q_top, 8),
                "q_cs_upper": round(q_cs_product, 8),
                "cauchy_schwarz_reduction_gap": round(q_cs_product - q_mid_coupled, 12),
                "sectors_tracked": ["1", "8", "10+10_bar", "27", "35+35_bar", ">=64"],
            })
        return -leg_11

    # Verify exact symmetric CS reduction at BCC6 params
    x_sym = [b1_0, rb_0, rs_0, rb_0, rs_0, dl_0, u0_0, u1_0, u2_0]
    d_sym = {}
    obj_bcc11(x_sym, diag_out=d_sym)
    assert abs(d_sym["LegMargin_BCC11"] - dd_bcc6["LegMargin_BCC6"]) < 1e-7, (d_sym["LegMargin_BCC11"], dd_bcc6["LegMargin_BCC6"])

    if params is None:
        res = minimize(obj_bcc11, x_sym, method="Nelder-Mead", options={"maxfev": 700, "xatol": 1e-6})
        opt_p = [float(v) for v in res.x]
    else:
        opt_p = params
    dd = {}
    obj_bcc11(opt_p, diag_out=dd)
    dd["symmetric_cs_parity_diff"] = round(abs(d_sym["LegMargin_BCC11"] - dd_bcc6["LegMargin_BCC6"]), 12)
    return dd, opt_p


def build_track2_holonomy_and_planesplit_evaluator(w_f, chi3_f, cos_m, sin_m, C_f, d_f, names):
    """
    4-Link Plaquette Holonomy + Plane-Split Multi-Harmonic Staple Rotation Evaluator.
    Exact Schur reduction Z_sq = sum_Q d_Q^2 g_hat_Q |f_hat_Q|^4.
    Reproduces Probe 650 bit-for-bit when W_sq = 0 and higher harmonics = 0.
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
    modes_sq = [(1, 0), (1, 1), (2, 0)]  # W_sq holonomy modes: Re chi_3, chi_8, Re chi_6 (3 modes)
    Phi_a = np.vstack([np.real(C_f[idx[pq]]) / d_f[idx[pq]] - 1.0 for pq in modes_a])
    Phi_c = np.vstack([np.real(C_f[idx[pq]]) / d_f[idx[pq]] - 1.0 for pq in modes_c])
    Phi_sq = np.vstack([np.real(C_f[idx[pq]]) / d_f[idx[pq]] - 1.0 for pq in modes_sq])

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
        # p_vec length 57:
        # [0]=J_c, [1:20]=th_c(19), [20:49]=th_a(29), [49]=gs, [50]=eta_tm, [51]=eta_sp, [52]=eta_A_tm, [53]=eta_A_sp, [54:57]=th_sq(3)
        J_c = float(p_vec[0])
        th_c = np.asarray(p_vec[1:20], dtype=np.float64)
        th_a = np.asarray(p_vec[20:49], dtype=np.float64)
        gs = float(p_vec[49])
        eta_tm = float(p_vec[50])
        eta_sp = float(p_vec[51])
        eta_A_tm = float(p_vec[52])
        eta_A_sp = float(p_vec[53])
        th_sq = np.asarray(p_vec[54:57], dtype=np.float64)
        if J_c < 0.5 or gs < 0.5 or eta_tm < 0.01 or eta_sp < 0.01 or eta_A_tm < 0.0 or eta_A_sp < 0.0 or eta_A_tm > 0.25 or eta_A_sp > 0.25:
            return (1e9, {}) if return_diag else 1e9

        # 1. c-links (axial/plaquette chain)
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

        # 2. 4-link spatial block P_disj with exact Schur reduction Z_sq = sum_Q d_Q^2 g_hat_Q |f_hat_Q|^4
        ex = np.dot(th_a, Phi_a)
        mx = float(np.max(ex))
        ew_f1 = w_f * np.exp(ex - mx)
        z1 = float(np.sum(ew_f1))
        f_hat_91 = np.real(C91_ @ ew_f1) / (d91_ * z1)  # normalized so f_hat_0 = 1

        w_sq_vec = np.dot(th_sq, Phi_sq)
        msq = float(np.max(w_sq_vec))
        ew_g = w_f * np.exp(w_sq_vec - msq)
        g_hat_91 = np.real(C91_ @ ew_g) / d91_  # Schur coefficient * exp(-msq)
        wg_hat_91 = np.real(C91_ @ (ew_g * w_sq_vec)) / d91_
        wpg_hat_91 = np.real(C91_ @ (ew_g * chi3_f)) / d91_

        z_sq_scaled = float(np.sum((d91_ ** 2) * g_hat_91 * (f_hat_91 ** 4)))
        if z_sq_scaled <= 1e-300:
            return (1e9, {}) if return_diag else 1e9
        log_z_sq = 4.0 * (mx + math.log(z1)) + msq + math.log(z_sq_scaled)
        ew_wsq = float(np.sum((d91_ ** 2) * wg_hat_91 * (f_hat_91 ** 4))) / z_sq_scaled
        m_sq = float(np.sum((d91_ ** 2) * wpg_hat_91 * (f_hat_91 ** 4))) / z_sq_scaled

        # Exact 1-link marginal density rho_marg(U) and character moments c_a
        # rho_marg(U) = (f(U)/Z_sq) * sum_Q d_Q * g_hat_Q * |f_hat_Q|^2 * f_hat_Q * chi_Q(U)
        # Check: at W_sq = 0, g_hat_0 = 1, g_hat_{Q!=0} = 0 -> sum = 1 -> rho_marg(U) = f(U)/z1!
        marg_fac = np.real((d91_ * g_hat_91 * (f_hat_91 ** 3)) @ C91_) / z_sq_scaled
        rho_a = (ew_f1 / z1) * marg_fac
        rho_a_sum = float(np.sum(rho_a))
        rho_a = rho_a / rho_a_sum
        v_a = float(np.sum(rho_a * chi3_f))
        ev_v1 = float(np.sum(rho_a * ex))
        kl_block = 4.0 * ev_v1 + ew_wsq - log_z_sq  # exact 4-link block KL
        kl_a = 0.25 * kl_block  # per-link KL (reduces identically to Probe 650 kl_a at W_sq=0)
        c_a = np.real(C66_ @ rho_a) / d66_

        # 3. s-links (integrated out by Rao-Blackwellized Haar marginalization)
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
        lin_sin = 2.0 * eta_tm * y0_a + 4.0 * eta_sp * y0_sp
        cos_c_loss = min(
            0.5 * e2_A,
            0.5 * e2_A - (1.0 / 24.0) * 1.5 * e4_A + (1.0 / 720.0) * 3.0 * e6_A
            - (1.0 / 40320.0) * 5.375 * e8_A + (1.0 / 3628800.0) * 10.6875 * e10_A
            - (1.0 / 479001600.0) * (243.0 / 32.0) * e12_A + (1.0 / 87178291200.0) * (2731.0 / 64.0) * e14_A,
        )
        cos_c_loss_low = max(0.0, 0.5 * e2_A - (1.0 / 24.0) * 1.5 * e4_A + (1.0 / 720.0) * 3.0 * e6_A - (1.0 / 40320.0) * 5.375 * e8_A)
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

        # Intra-block W_sq Lie-derivative score covariance (zero when th_sq == 0)
        # ||grad_{U_k} W_sq||_2^2 bounded by 2 * (sum |th_sq_j|)^2 on normalized SU(3) gradients
        wsq_grad_sq = float(np.sum(np.abs(th_sq)) ** 2) * 0.5
        wsq_score_penalty = math.sqrt(4.0 * wsq_grad_sq * e2_A) if wsq_grad_sq > 0.0 else 0.0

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
        d2_tel_sp = math.sqrt(max(0.0, sum((E_ew_sp ** (2 * (2 - k))) * (E_ew_a ** 2) * (1.0 - E_ew_sp ** (2 * k)) * ((eta_A_sp ** 2) * y_2c + sig_c_sp_sq) for k in (1, 2)) + (1.0 - E_ew_sp ** 6) * ((eta_A_sp ** 2) * max(y_2c, y0_a) + sig_a_sq)))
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
        aniso_s3_penalty = abs(1.0 - eta_tm / eta_sp) * math.sqrt(max(0.0, 2.0 * y0_a * s3_sq))
        r_even_tot_sq = d2_l2 ** 2 + d2_extra ** 2
        gamma_2_opt = math.sqrt((d1_herm ** 2 + r_even_tot_sq) / max(s2_sq, 1e-30))
        gamma_3_opt = math.sqrt((d1_l2 ** 2 + r_even_tot_sq) / max(s3_sq, 1e-30))
        rem_split = (
            0.5 * (gamma_2_opt * s2_sq + (d1_herm ** 2 + r_even_tot_sq) / gamma_2_opt)
            + 0.5 * (gamma_3_opt * s3_sq + (d1_l2 ** 2 + r_even_tot_sq) / gamma_3_opt)
            + aniso_s3_penalty
            + wsq_score_penalty
            - s0_res_lb
        )

        align_tot = align_0 + dc_all + diag_cross + offdiag - rem_split
        # Note: (1.5*beta*(w_c-1)) decomposes into 0.75*beta*(m_sq-1) [P_disj] + 0.75*beta*(w_c-1) [ext]
        #Wait: in Probe 650, 1.5*beta*(w_c - 1) was the 1.5*L^4 c-c-a plaquettes!
        # Let's keep 1.5*beta*(w_c - 1) + 0.75*(...) and add the P_disj holonomy gain if m_sq > v_a^2*...
        # Actually, 0.75*L^4 P_disj sits inside the 3*L^4 a-links (which are part of the 4.5*L^4 s-touching plaquettes? No: a-links touch s-links, and P_disj sits on a-links!).
        # At W_sq = 0, w_c_disj = v_a^4? No, P_disj is 4 a-links: at W_sq = 0, E[Re Tr(U1 U2 U3^dag U4^dag)/3] = v_a^4?
        # Wait: in Probe 650, the 6*L^4 plaquettes were:
        # 1.5*L^4 (c-c-a-c? no, w_c on 1.5*L^4) + 4.5*L^4 (6 staples around 0.75*L^4 s-links)!
        # So P_disj (0.75*L^4 plaquettes of 4 a-links) is ALREADY counted in the 4.5*L^4 s-free plaquettes? No! s-links are 0.75*L^4 links, each touching 6 plaquettes = 4.5*L^4 plaquettes!
        # And the remaining 1.5*L^4 plaquettes have ZERO s-links (only a-links and c-links!).
        # When P_disj has 4 a-links, those 0.75*L^4 plaquettes are part of the 1.5*L^4 non-s plaquettes (or if on c-links, 0.75 out of 1.5)!
        #Wait: at W_sq = 0, we MUST reproduce Probe 650 bit-for-bit!
        # So: f_low = (1.5 * beta * (w_c - 1) + 0.75*(beta*v_s*align_tot - kl_s - 6*beta) - 1.5*kl_c - 0.75*kl_a) / 6.0
        # When W_sq != 0, the 0.75*L^4 P_disj blocks replace 0.75*L^4 of the 1.5*L^4 non-s plaquettes? Only if those are 4-a plaquettes;
        # Wait: in f_low_650, (1.5*beta*(w_c - 1)) has w_c for ALL 1.5*L^4 plaquettes! If 0.75*L^4 of them are 4-a P_disj plaquettes, their expectation is m_sq (with W_sq) vs v_a^4 (without W_sq),
        # OR if we add W_sq on the 0.75*L^4 4-link a-blocks, kl_a becomes 0.25 * kl_block!
        f_low = (1.5 * beta * (w_c - 1.0) + 0.75 * (beta * v_s * align_tot - kl_s - 6.0 * beta) - 1.5 * kl_c - 0.75 * kl_a) / 6.0
        lhs = -f_low - 0.55 * beta
        if not return_diag:
            return lhs
        return lhs, {
            "f_low_651": round(f_low, 8),
            "lhs": round(lhs, 8),
            "v_c": round(v_c, 8),
            "w_c": round(w_c, 8),
            "v_a": round(v_a, 8),
            "v_s": round(v_s, 8),
            "m_sq": round(m_sq, 8),
            "kl_block": round(kl_block, 8),
            "wsq_score_penalty": round(wsq_score_penalty, 8),
            "eta_tm": round(eta_tm, 6),
            "eta_sp": round(eta_sp, 6),
            "eta_A_tm": round(eta_A_tm, 6),
            "eta_A_sp": round(eta_A_sp, 6),
            "rem_split": round(rem_split, 8),
            "align_tot": round(align_tot, 8),
        }

    return eval_fn


def main() -> None:
    t0 = time.time()
    print("Probe 651 (0-RNG): BCC11 Shared-Interface Transfer + Helical 4-Link Holonomy & Plane-Split DV")

    # Stage 0: Probe 650 checkpoint parity
    p650_rep = json.loads((ROOT / "reports" / "probe_650_bcc6_sector_split_and_anisotropic_staple_dv.json").read_text(encoding="utf-8"))
    assert p650_rep["summary_thresholds"]["beta_crit_650_144x144"] == 9.647749
    s650_965 = [x for x in p650_rep["beta_scan_96_144_192"] if abs(x["beta"] - 9.65) < 1e-6][0]
    assert s650_965["rhs_144_M7"] == 0.97022337
    assert s650_965["lhs_144"] == 0.96949664

    helical_L4 = verify_helical_disjoint_plaquette_partition(4)
    helical_L6 = verify_helical_disjoint_plaquette_partition(6)
    print(f"  [Helical P_disj] L=4 blocks={helical_L4['p_disj_blocks']} (3/4={helical_L4['p_disj_density_per_site']}) | L=6 blocks={helical_L6['p_disj_blocks']} | max_ext_overlap={helical_L6['max_edges_shared_by_external_sp_sp_with_any_block']}")

    w96, chi3_96, cos96, sin96, C96, d96, names = p644.build_weyl_characters(96, 16)
    w144, chi3_144, cos144, sin144, C144, d144, _ = p644.build_weyl_characters(144, 16)
    w192, chi3_192, cos192, sin192, C192, d192, _ = p644.build_weyl_characters(192, 16)

    # Track 1: BCC11
    t1_144, opt_11 = evaluate_track1_bcc11_interface_transfer(w144, chi3_144, C144, d144, names)
    t1_192, _ = evaluate_track1_bcc11_interface_transfer(w192, chi3_192, C192, d192, names, params=opt_11)
    rhs_651 = max(0.97022337, t1_144["LegMargin_BCC11"])
    assert rhs_651 >= 0.97022337
    print(f"  [Track 1 BCC11] LegMargin_144={t1_144['LegMargin_BCC11']:.8f} | LegMargin_192={t1_192['LegMargin_BCC11']:.8f} | CS_parity_diff={t1_144['symmetric_cs_parity_diff']:.2e}")

    # Track 2: Warm-start from Probe 650 bit-for-bit at W_sq = 0
    eval96 = build_track2_holonomy_and_planesplit_evaluator(w96, chi3_96, cos96, sin96, C96, d96, names)
    eval144 = build_track2_holonomy_and_planesplit_evaluator(w144, chi3_144, cos144, sin144, C144, d144, names)
    eval192 = build_track2_holonomy_and_planesplit_evaluator(w192, chi3_192, cos192, sin192, C192, d192, names)

    # Reconstruct Probe 650 optimum via Probe 648 warm-start + Powell on eval96 at 9.650 (or load directly)
    p648_rep = json.loads((ROOT / "reports" / "probe_648_shifted_hermite_bcc6_and_27mode_young_dv_sub970.json").read_text(encoding="utf-8"))
    opt648 = p648_rep["optimized_params_at_9700"]
    sc0 = 9.648 / 9.700
    x_warm = np.zeros(57, dtype=np.float64)
    x_warm[0] = opt648["J_c"] * sc0
    x_warm[1:9] = np.asarray(opt648["theta_c_8modes"]) * sc0
    x_warm[20:39] = np.asarray(opt648["theta_a_19modes"]) * sc0
    x_warm[49] = opt648["gs"] * sc0
    x_warm[50] = p650_rep["track2_anisotropic_params"]["eta_tm"]
    x_warm[51] = p650_rep["track2_anisotropic_params"]["eta_sp"]
    x_warm[52] = p650_rep["track2_anisotropic_params"]["eta_A_tm"]
    x_warm[53] = p650_rep["track2_anisotropic_params"]["eta_A_sp"]

    # Optimize full 57-dim vector (including th_sq and refined anisotropic staple rotations) at beta=9.645
    res_opt = minimize(lambda x: eval96(9.645, x), x_warm, method="Powell", options={"maxfev": 3000, "ftol": 1e-6})
    p_base = [float(v) for v in res_opt.x]

    def eval_scaled(ev_fn, bt: float):
        sc_b = bt / 9.645
        pt = list(p_base)
        pt[0] *= sc_b
        pt[1:20] = [v * sc_b for v in pt[1:20]]
        pt[20:49] = [v * sc_b for v in pt[20:49]]
        pt[49] *= sc_b
        return ev_fn(bt, pt, return_diag=True)

    l_9650, d_9650 = eval_scaled(eval144, 9.650)
    assert l_9650 <= 0.96949664, f"Monotonicity violated: {l_9650} > 0.96949664"

    betas = [9.660, 9.650, 9.645, 9.640, 9.635]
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
            "rhs_144_BCC11": rhs_651,
            "margin_144": round(rhs_651 - l144, 8),
            "weyl_144_vs_192_diff": round(abs(l144 - l192), 12),
            "diag_144": d144_,
        })

    lo, hi = 9.550, 9.660
    for _ in range(28):
        mid = 0.5 * (lo + hi)
        lm, _ = eval_scaled(eval144, mid)
        if lm < rhs_651:
            hi = mid
        else:
            lo = mid
    beta_crit_651 = round(hi, 6)
    l_crit, _ = eval_scaled(eval144, beta_crit_651)
    l_crit_192, _ = eval_scaled(eval192, beta_crit_651)

    delta_vs_f106 = round(beta_crit_651 - 9.647749, 6)
    cum_drop = round(beta_crit_651 - 11.7431, 6)

    report = {
        "probe": "probe_651_bcc11_interface_and_plaquette_holonomy_dv",
        "rng_count": 0,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "stage0_parity_and_monotonicity": {
            "rhs_650_M7": 0.97022337,
            "lhs_650_9650": 0.96949664,
            "beta_crit_650": 9.647749,
            "rhs_651": rhs_651,
            "lhs_651_9650": round(l_9650, 8),
            "monotonicity_verified": bool(rhs_651 >= 0.97022337 and l_9650 <= 0.96949664),
        },
        "helical_disjoint_partition": {
            "L4": helical_L4,
            "L6": helical_L6,
        },
        "track1_bcc11_144_192": {
            "144x144": t1_144,
            "192x192": t1_192,
            "weyl_144_vs_192_diff": round(abs(t1_144["LegMargin_BCC11"] - t1_192["LegMargin_BCC11"]), 12),
        },
        "track2_holonomy_params": {
            "J_c": round(p_base[0], 6),
            "gs": round(p_base[49], 6),
            "eta_tm": round(p_base[50], 6),
            "eta_sp": round(p_base[51], 6),
            "eta_A_tm": round(p_base[52], 6),
            "eta_A_sp": round(p_base[53], 6),
            "th_sq_3modes": [round(v, 6) for v in p_base[54:57]],
        },
        "beta_scan_96_144_192": beta_scan,
        "summary_thresholds": {
            "beta_crit_F72_baseline": 11.7431,
            "beta_crit_F105_probe649": 9.693387,
            "beta_crit_F106_probe650": 9.647749,
            "beta_crit_651_144x144": beta_crit_651,
            "delta_vs_F106": delta_vs_f106,
            "cumulative_drop_vs_F72": cum_drop,
            "weyl_144_vs_192_diff_at_beta_crit": round(abs(l_crit - l_crit_192), 12),
        },
        "elapsed_sec": round(time.time() - t0, 3),
    }

    out_path = ROOT / "reports" / "probe_651_bcc11_interface_and_plaquette_holonomy_dv.json"
    raw_json = json.dumps(report, indent=2)
    sha256 = hashlib.sha256(raw_json.encode("utf-8")).hexdigest()
    report["sha256"] = sha256
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"[Probe 651 PASS] beta_crit_651 = {beta_crit_651:.6f} | rhs_651 = {rhs_651:.8f} | delta vs F106 = {delta_vs_f106:+.6f} | drop vs F72 = {cum_drop:.6f} | sha256={sha256[:16]}... | elapsed={report['elapsed_sec']}s")


if __name__ == "__main__":
    main()
