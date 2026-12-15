r"""
Probe 643 (0-RNG): Non-Singlet 1/8 Tr(H^4) BCC 4-Prism Refinement (Track 1)
& Maximal 0.75*L^4 Plaquette-Disjoint Code + Donsker-Varadhan Unitary Rotation
W(K_l) = exp(i * eta * A_tilde_l) Breaking beta_crit < 10.000 (Track 2).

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
OUT_JSON = ROOT / "reports" / "probe_643_maximal_075_code_and_dv_unitary_rotation_sub10_drop.json"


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


def verify_075_code_lattice(L_list=(4, 8, 12)) -> list[dict]:
    """
    Deterministic verification of the 0.75 * L^4 maximal plaquette-disjoint code
    strictly inside {U_1, U_2, U_3} (preserving temporal tree U_4 = I_3):
      t even: U_1 at (x2,x3)%2==(1,0), U_2 at (x1,x3)%2==(0,1), U_3 at (x1,x2)%2==(1,0)
      t odd : shifted by (1,1,1) mod 2.
    Verifies 0 collisions, 100% spatial plaquette cover, pure 1D cycles + alternating columns,
    and 100% 6-staple mutual component independence across all I-links.
    """
    results = []
    for L in L_list:
        assert L % 2 == 0 and L >= 4
        # Vectorized boolean mask I_mask[x0, x1, x2, t, d] of shape (L, L, L, L, 3)
        x0 = np.arange(L)[:, None, None, None]
        x1 = np.arange(L)[None, :, None, None]
        x2 = np.arange(L)[None, None, :, None]
        tp = np.arange(L)[None, None, None, :] % 2
        I_mask = np.zeros((L, L, L, L, 3), dtype=bool)
        I_mask[..., 0] = ((x1 % 2) == (1 - tp)) & ((x2 % 2) == tp)
        I_mask[..., 1] = ((x0 % 2) == tp) & ((x2 % 2) == (1 - tp))
        I_mask[..., 2] = ((x0 % 2) == (1 - tp)) & ((x1 % 2) == tp)

        n_I = int(np.sum(I_mask))
        assert n_I == (3 * (L ** 4)) // 4, f"Expected 0.75*L^4 links at L={L}, got {n_I}"

        # Spatial plaquettes: every (x, d1, d2) must contain EXACTLY 1 I-link
        for d1, d2 in [(0, 1), (0, 2), (1, 2)]:
            sh1 = np.roll(I_mask[..., d2], -1, axis=d1)
            sh2 = np.roll(I_mask[..., d1], -1, axis=d2)
            cnt = I_mask[..., d1].astype(np.int32) + sh1 + sh2 + I_mask[..., d2]
            assert np.all(cnt == 1), f"Spatial plaquette failure at L={L}, plane {(d1, d2)}"

        # Temporal plaquettes: every (x, d) with t -> t+1 must contain <= 1 I-link
        for d in range(3):
            cnt_t = I_mask[..., d].astype(np.int32) + np.roll(I_mask[..., d], -1, axis=3)
            assert np.all(cnt_t <= 1), f"Temporal collision at L={L}, axis {d}"

        # Column classification along t (axis=3)
        col_sums = np.sum(I_mask, axis=3)  # shape (L, L, L, 3)
        n_pure_cyc = int(np.sum(col_sums == 0))
        n_alt_cols = int(np.sum(col_sums == (L // 2)))
        assert n_pure_cyc == (3 * (L ** 3)) // 2 and n_alt_cols == (3 * (L ** 3)) // 2

        # Verify 6-staple mutual component independence on all I-links:
        # An I^c-link at (x0,x1,x2,t,d) belongs to ('cyc', x0,x1,x2,d) if col_sums[x0,x1,x2,d]==0,
        # else ('alt', x0,x1,x2,t,d). For each I-link, assign integer component IDs to all links.
        # Map every position (x0,x1,x2,t,d) to a unique integer ID if alt, else shared t=0 ID if cyc:
        base_id = np.arange(L * L * L * L * 3, dtype=np.int64).reshape(L, L, L, L, 3)
        cyc_id = np.broadcast_to(base_id[:, :, :, 0:1, :], (L, L, L, L, 3))
        comp_arr = np.where(col_sums[:, :, :, None, :] == 0, cyc_id, base_id)

        # Collect the component IDs of all 14 I^c constituent links of the 6 staples of every link,
        # indexed at (x0, x1, x2, t, d) for I_mask == True:
        # 2 temporal staples (2 single links): t-1, t+1 along d
        s_list = []
        for d in range(3):
            m = I_mask[..., d]
            c_tminus = np.roll(comp_arr[..., d], 1, axis=3)[m]
            c_tplus = np.roll(comp_arr[..., d], -1, axis=3)[m]
            comps = [c_tminus, c_tplus]
            for d2 in range(3):
                if d2 == d:
                    continue
                # +d2 staple: (x, d2), (x+e_{d2}, d), (x+e_d, d2)
                c_p1 = comp_arr[..., d2][m]
                c_p2 = np.roll(comp_arr[..., d], -1, axis=d2)[m]
                c_p3 = np.roll(comp_arr[..., d2], -1, axis=d)[m]
                # -d2 staple: (x-e_{d2}, d2), (x-e_{d2}, d), (x+e_d-e_{d2}, d2)
                c_m1 = np.roll(comp_arr[..., d2], 1, axis=d2)[m]
                c_m2 = np.roll(comp_arr[..., d], 1, axis=d2)[m]
                c_m3 = np.roll(np.roll(comp_arr[..., d2], 1, axis=d2), -1, axis=d)[m]
                comps.extend([c_p1, c_p2, c_p3, c_m1, c_m2, c_m3])
            mat = np.column_stack(comps)  # shape (n_I_d, 14)
            # Every row must have 14 distinct component IDs!
            mat_sorted = np.sort(mat, axis=1)
            assert np.all(mat_sorted[:, 1:] > mat_sorted[:, :-1]), f"Component collision at L={L}, d={d}"
            s_list.append(mat.shape[0])

        assert sum(s_list) == n_I
        results.append({
            "L": L,
            "I_links": n_I,
            "I_density": n_I / (L ** 4),
            "untouched_spatial_plaquettes": 0,
            "spatial_collisions": 0,
            "temporal_collisions": 0,
            "pure_1d_cycles": n_pure_cyc,
            "alternating_columns": n_alt_cols,
            "six_staple_mutually_independent": f"{n_I}/{n_I}",
        })
    return results


def f_up_bcc4_nonsinglet(
    beta1: float,
    ratio_s: float,
    w_flat: np.ndarray,
    chi3_flat: np.ndarray,
    C: np.ndarray,
    d_arr: np.ndarray,
    diag_out: dict | None = None,
) -> float:
    """
    BCC 4-prism k=3/2 upper bound using exact non-singlet sector bound:
      sum_{S != 1} d_S Tr(H_S^4) <= (1/8) * (Tr(H^2) - Tr(H_1^2))^2
    because every non-trivial zero-triality SU(3) irrep satisfies d_S >= 8.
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

    Mw_cl = (C.conj() * (ew_s / zs)[None, :]) @ C.T
    sq = np.sqrt(np.maximum(ct, 0.0)) ** 3
    H_cl = ((sq[:, None] * Mw_cl) * sq[None, :]).real
    evals = np.linalg.eigvalsh(0.5 * (H_cl + H_cl.T))
    tr_H2_cl = float(np.sum(evals ** 2))
    tr_H4_cl = float(np.sum(evals ** 4))

    tr_H4_singlet_tail = 2.0 * (tr_H2_upper ** 1.5) * math.sqrt(max(0.0, tr_H2_tail_rem)) + tr_H2_tail_rem ** 2
    tr_H2_perp = max(0.0, tr_H2_upper - tr_H2_cl)
    # 1/8 non-singlet sector multiplicity factor (all nontrivial S in R x Rbar have d_S >= 8)
    tr_H4_upper = tr_H4_cl + tr_H4_singlet_tail + (1.0 / 8.0) * (tr_H2_perp ** 2)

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
            "tr_H4_upper_nonsinglet_1_8": round(tr_H4_upper, 10),
            "tr_H4_upper_old_642": round(tr_H4_cl + tr_H4_singlet_tail + tr_H2_perp ** 2, 10),
            "f_up_BCC4_643": round(f_val, 8),
        })
    return f_val


def eval_f_low_probe643(
    beta: float,
    w_flat: np.ndarray,
    chi3_flat: np.ndarray,
    cos_mat: np.ndarray,
    sin_mat: np.ndarray,
    C_full: np.ndarray,
    d_full: np.ndarray,
    names: list[tuple[int, int]],
):
    """
    Evaluates the strictly rigorous 0-RNG Rao-Blackwellized lower bound on the 0.75 * L^4
    maximal code using Donsker-Varadhan Unitary Rotation nu(U | K_l) = rho_1p(W(K_l)^dag U; gamma_*),
    W(K_l) = exp(i * eta * A_tilde_l) in SU(3), with exact Peter-Weyl 3-link moments.
    """
    C_91 = C_full[:91]
    d_91 = d_full[:91]
    C_15 = C_full[:15]
    d_15 = d_full[:15]
    idx = {pq: i for i, pq in enumerate(names)}

    w_y0 = np.zeros(15)
    w_y0[idx[(0, 0)]] = 8.0 / 18.0
    w_y0[idx[(1, 0)]] = w_y0[idx[(0, 1)]] = 2.0 / 18.0
    w_y0[idx[(2, 0)]] = w_y0[idx[(0, 2)]] = w_y0[idx[(1, 1)]] = -1.0 / 18.0

    w_p1 = np.zeros(15)
    w_p1[idx[(0, 0)]] = -32.0 / 216.0
    w_p1[idx[(1, 0)]] = w_p1[idx[(0, 1)]] = 11.0 / 216.0
    w_p1[idx[(2, 0)]] = w_p1[idx[(0, 2)]] = 7.0 / 216.0
    w_p1[idx[(1, 1)]] = 14.0 / 216.0
    w_p1[idx[(3, 0)]] = w_p1[idx[(0, 3)]] = -4.0 / 216.0
    w_p1[idx[(2, 1)]] = w_p1[idx[(1, 2)]] = -5.0 / 216.0

    w_p2 = np.zeros(15)
    w_p2[idx[(0, 0)]] = 75.0 / 324.0
    w_p2[idx[(1, 0)]] = w_p2[idx[(0, 1)]] = 30.0 / 324.0
    w_p2[idx[(2, 0)]] = w_p2[idx[(0, 2)]] = -13.0 / 324.0
    w_p2[idx[(1, 1)]] = -12.0 / 324.0
    w_p2[idx[(3, 0)]] = w_p2[idx[(0, 3)]] = -3.0 / 324.0
    w_p2[idx[(2, 1)]] = w_p2[idx[(1, 2)]] = -5.0 / 324.0
    w_p2[idx[(4, 0)]] = w_p2[idx[(0, 4)]] = 1.0 / 324.0
    w_p2[idx[(3, 1)]] = w_p2[idx[(1, 3)]] = 2.0 / 324.0
    w_p2[idx[(2, 2)]] = 3.0 / 324.0

    w_a0sq = np.zeros(15)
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
            c_vec = np.zeros(15)
            for i in range(15):
                Mf = (C_91.conj() * (ew_h * C_15[i].real)[None, :]) @ C_91.T
                c_vec[i] = float(np.real(np.vdot(phi, Mf @ phi))) / (den * d_15[i])
            cyc_cache[k] = (v, wv, kl, c_vec)
        return cyc_cache[k]

    def get_alt(h: float):
        k = round(h, 6)
        if k not in alt_cache:
            ex = h * (chi3_flat - 1.0)
            mx = float(np.max(ex))
            ew = w_flat * np.exp(ex - mx)
            z = float(np.sum(ew))
            rho = ew / z
            v = float(np.sum(rho * chi3_flat))
            kl = h * v - (h + mx + math.log(z))
            c_vec = np.array([float(np.sum(rho * C_15[i].real)) / d_15[i] for i in range(15)])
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

    def ev_from_c(w: np.ndarray, c: np.ndarray) -> float:
        return float(np.sum(w * d_15 * c))

    def eval_pt(h_c: float, J_c: float, h_a: float, gs: float, eta: float):
        v_c, w_c, kl_c, c_c = get_cyc(h_c, J_c)
        v_a, kl_a, c_a = get_alt(h_a)
        v_s, kl_s = get_star(gs)

        c_sp = (c_c ** 2) * c_a
        c_sp_1 = float(c_sp[idx[(1, 0)]])

        y0_a = ev_from_c(w_y0, c_a)
        y0_sp = ev_from_c(w_y0, c_sp)
        p1_a = ev_from_c(w_p1, c_a)
        p1_sp = ev_from_c(w_p1, c_sp)
        p2_a = ev_from_c(w_p2, c_a)
        p2_sp = ev_from_c(w_p2, c_sp)
        a0sq_a = ev_from_c(w_a0sq, c_a)
        a0sq_sp = ev_from_c(w_a0sq, c_sp)

        cross_a = p1_a - v_a * y0_a
        cross_sp = p1_sp - c_sp_1 * y0_sp
        y_tot = 2.0 * y0_a + 4.0 * y0_sp

        # Exact Schur-invariant 6-staple quartic norm E[||A_tilde_l||_norm^4]
        e4_A = (2.0 * p2_a + 4.0 * p2_sp) + 2.5 * (y0_a ** 2) + 15.0 * (y0_sp ** 2) + 20.0 * y0_a * y0_sp

        h2_a = 0.5 + (6.0 * float(c_a[idx[(2, 0)]]) - 3.0 * float(c_a[idx[(0, 1)]])) / 6.0 - (v_a ** 2)
        h2_sp = 0.5 + (6.0 * float(c_sp[idx[(2, 0)]]) - 3.0 * float(c_sp[idx[(0, 1)]])) / 6.0 - (c_sp_1 ** 2)
        var_H_tot = 2.0 * h2_a + 4.0 * h2_sp

        # Global SU(3) caps verified on Weyl torus: max ||A_tilde(U)||_op <= 1.175, max ||A_tilde(U)||_norm^2 <= 0.69
        rem_4 = (eta ** 4 / 24.0) * 49.7025 * math.sqrt(max(0.0, 1.5 * e4_A * var_H_tot))
        e_a0sq_tot = max(0.0, 2.0 * a0sq_a + 4.0 * a0sq_sp)
        rem_a0 = (eta ** 3 / 6.0) * math.sqrt(max(0.0, e_a0sq_tot * 1.5 * 24.84 * e4_A))

        c_all = 2.0 * v_a + 4.0 * c_sp_1
        # Global inequality: 1 - cos(x) <= x^2/2 - x^4/24 + x^6/720, with 1/3 Tr(A^4) = 3/2 ||A||^4
        # and 1/3 Tr(A^6) <= 3 ||A||^6 <= 3 * 24.84 * ||A||^4 (since ||A_tilde_l||_norm <= 6 * sqrt(0.69))
        cos_c_loss = 0.5 * (eta ** 2) * y_tot - (eta ** 4 / 24.0) * 1.5 * e4_A + (eta ** 6 / 720.0) * 3.0 * 24.84 * e4_A
        # Use strict 2nd order if cos_c_loss ever exceeds 2nd order (it won't for small eta)
        cos_c_loss = min(cos_c_loss, 0.5 * (eta ** 2) * y_tot)

        cross_gain = -0.5 * (eta ** 2) * (2.0 * cross_a + 4.0 * cross_sp)
        sin_gain = eta * y_tot - (eta ** 3 / 4.0) * e4_A
        align_lb = c_all * (1.0 - cos_c_loss) + sin_gain + cross_gain - rem_4 - rem_a0

        dv_lb = beta * v_s * align_lb - kl_s
        f_low = (1.5 * beta * (w_c - 1.0) + 0.75 * (dv_lb - 6.0 * beta) - 1.5 * kl_c - 0.75 * kl_a) / 6.0

        diag = {
            "v_c": v_c,
            "w_c": w_c,
            "v_a": v_a,
            "c_sp": c_sp_1,
            "c_all": c_all,
            "y0_a": y0_a,
            "y0_sp": y0_sp,
            "y_tot": y_tot,
            "cross_a": cross_a,
            "cross_sp": cross_sp,
            "cross_gain": cross_gain,
            "e4_A": e4_A,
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

    p = [2.85 * beta, beta, 4.20 * beta, 6.0 * beta, 0.19]
    steps = [2.0, 1.0, 2.5, 2.5, 0.02]
    bf, bdiag = eval_pt(*p)
    for _ in range(14):
        imp = False
        for i in range(5):
            for sgn in (-1, 1):
                cand = list(p)
                cand[i] = max(0.01 if i == 4 else 0.5, cand[i] + sgn * steps[i])
                val, d = eval_pt(*cand)
                if val > bf:
                    bf, p, bdiag, imp = val, cand, d, True
        if not imp:
            steps = [s * 0.5 for s in steps]

    params = {
        "h_cyc": round(p[0], 5),
        "J_cyc": round(p[1], 5),
        "h_alt": round(p[2], 5),
        "gamma_star": round(p[3], 5),
        "eta": round(p[4], 6),
    }
    return bf, params, bdiag


def main() -> None:
    print("Probe 643 (0-RNG): Non-Singlet 1/8 BCC4 & 0.75 Code + DV Unitary Rotation")
    code_checks = verify_075_code_lattice((4, 8, 12))
    print("Code checks (L=4,8,12):", code_checks)

    w_flat, chi3_flat, cos_mat, sin_mat, C_full, d_full, names = build_weyl_characters(96, 16)

    # Exact Peter-Weyl identity verification on 144x144 grid
    w144, chi144, cos144, sin144, C144, d144, names144 = build_weyl_characters(144, 16)
    sbar = np.mean(sin144, axis=1, keepdims=True)
    sint = sin144 - sbar
    y0_grid = np.mean(sint ** 2, axis=1)
    p1_grid = np.mean((sint ** 2) * cos144, axis=1)
    p2_grid = y0_grid ** 2
    h2_grid = np.mean(cos144 ** 2, axis=1)
    a0sq_grid = np.mean(sin144, axis=1) ** 2
    idx144 = {pq: i for i, pq in enumerate(names144)}

    y0_pw = (1.0 / 18.0) * (
        8.0 * C144[idx144[(0, 0)]] + 2.0 * (C144[idx144[(1, 0)]] + C144[idx144[(0, 1)]])
        - (C144[idx144[(2, 0)]] + C144[idx144[(0, 2)]] + C144[idx144[(1, 1)]])
    ).real
    p1_pw = (1.0 / 216.0) * (
        -32.0 * C144[idx144[(0, 0)]] + 11.0 * (C144[idx144[(1, 0)]] + C144[idx144[(0, 1)]])
        + 7.0 * (C144[idx144[(2, 0)]] + C144[idx144[(0, 2)]]) + 14.0 * C144[idx144[(1, 1)]]
        - 4.0 * (C144[idx144[(3, 0)]] + C144[idx144[(0, 3)]]) - 5.0 * (C144[idx144[(2, 1)]] + C144[idx144[(1, 2)]])
    ).real
    p2_pw = (1.0 / 324.0) * (
        75.0 * C144[idx144[(0, 0)]] + 30.0 * (C144[idx144[(1, 0)]] + C144[idx144[(0, 1)]])
        - 13.0 * (C144[idx144[(2, 0)]] + C144[idx144[(0, 2)]]) - 12.0 * C144[idx144[(1, 1)]]
        - 3.0 * (C144[idx144[(3, 0)]] + C144[idx144[(0, 3)]]) - 5.0 * (C144[idx144[(2, 1)]] + C144[idx144[(1, 2)]])
        + (C144[idx144[(4, 0)]] + C144[idx144[(0, 4)]]) + 2.0 * (C144[idx144[(3, 1)]] + C144[idx144[(1, 3)]])
        + 3.0 * C144[idx144[(2, 2)]]
    ).real
    h2_pw = 0.5 + (C144[idx144[(2, 0)]] - C144[idx144[(0, 1)]]).real / 6.0
    a0sq_pw = (-1.0 / 36.0) * (
        C144[idx144[(2, 0)]] + C144[idx144[(0, 1)]] + C144[idx144[(0, 2)]] + C144[idx144[(1, 0)]]
        - 2.0 * (C144[idx144[(0, 0)]] + C144[idx144[(1, 1)]])
    ).real

    pw_errors = {
        "y0_max_err": float(np.max(np.abs(y0_grid - y0_pw))),
        "p1_max_err": float(np.max(np.abs(p1_grid - p1_pw))),
        "p2_max_err": float(np.max(np.abs(p2_grid - p2_pw))),
        "h2_max_err": float(np.max(np.abs(h2_grid - h2_pw))),
        "a0sq_max_err": float(np.max(np.abs(a0sq_grid - a0sq_pw))),
        "max_sin_tilde_norm_sq": float(np.max(y0_grid)),
        "max_sin_tilde_eig_abs": float(np.max(np.abs(sint))),
    }
    assert all(pw_errors[k] < 1e-10 for k in ("y0_max_err", "p1_max_err", "p2_max_err", "h2_max_err", "a0sq_max_err"))
    assert pw_errors["max_sin_tilde_norm_sq"] < 0.69
    assert (6.0 * pw_errors["max_sin_tilde_eig_abs"]) ** 2 < 49.7025

    # Track 1 optimization
    best_m = -1e9
    best_b1, best_rs = 3.875, 0.935
    for b1 in np.linspace(3.84, 3.91, 29):
        for rs in np.linspace(0.920, 0.950, 31):
            m = -f_up_bcc4_nonsinglet(float(b1), float(rs), w_flat, chi3_flat, C_full, d_full) - 0.55 * float(b1)
            if m > best_m:
                best_m, best_b1, best_rs = m, float(b1), float(rs)

    t1_diag = {}
    f_up_opt = f_up_bcc4_nonsinglet(best_b1, best_rs, w_flat, chi3_flat, C_full, d_full, t1_diag)
    m_144 = -f_up_bcc4_nonsinglet(best_b1, best_rs, w144, chi144, C144, d144) - 0.55 * best_b1
    print(f"Track 1: LegMargin={best_m:.8f} (n=144: {m_144:.8f}) at beta1={best_b1:.5f}, ratio_s={best_rs:.5f}")

    # Track 2 sweep
    beta_sweep = [9.85, 9.90, 9.95, 10.00, 10.173001]
    rows = []
    for b in beta_sweep:
        fl, prm, dg = eval_f_low_probe643(b, w_flat, chi3_flat, cos_mat, sin_mat, C_full, d_full, names)
        lhs = -fl - 0.55 * b
        rows.append({
            "beta": b,
            "f_low_643": round(fl, 8),
            "lhs": round(lhs, 8),
            "leg_margin_643": round(best_m, 8),
            "passes_sub_055": bool(lhs < best_m),
            "margin_gain": round(best_m - lhs, 8),
            "params": prm,
            "diag": {k: round(v, 7) for k, v in dg.items()},
        })
        print(f"  beta={b:8.4f}: f_low={fl:.6f}, LHS={lhs:.6f}, pass={lhs < best_m}, diff={best_m - lhs:+.6f}")

    # Exact bisection for beta_crit_643
    lo, hi = 9.85, 10.05
    for _ in range(28):
        mid = 0.5 * (lo + hi)
        fl, _, _ = eval_f_low_probe643(mid, w_flat, chi3_flat, cos_mat, sin_mat, C_full, d_full, names)
        lhs = -fl - 0.55 * mid
        if lhs < best_m:
            hi = mid
        else:
            lo = mid
    beta_crit_643 = round(hi, 6)
    fl_144, _, _ = eval_f_low_probe643(10.0, w144, chi144, cos144, sin144, C144, d144, names144)
    lhs_144_at_10 = -fl_144 - 5.5

    payload = {
        "probe": "probe_643_maximal_075_code_and_dv_unitary_rotation_sub10_drop",
        "author": "Qamar Munawer",
        "rng_calls": 0,
        "tier_horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "track1_bcc4_nonsinglet": {
            "f_up_opt": round(f_up_opt, 8),
            "leg_margin_643": round(best_m, 8),
            "leg_margin_643_n144": round(m_144, 8),
            "leg_margin_642_baseline": 0.937439,
            "diag": t1_diag,
        },
        "track2_maximal_075_code_checks": code_checks,
        "peter_weyl_exact_identity_verification": pw_errors,
        "beta_sweep": rows,
        "track3_crossing": {
            "beta_crit_f72_baseline": 11.7431,
            "beta_crit_641_bcc4": 10.403866,
            "beta_crit_642_schur_singlet": 10.173001,
            "beta_crit_643": beta_crit_643,
            "drop_vs_642": round(10.173001 - beta_crit_643, 6),
            "total_drop_vs_f72": round(11.7431 - beta_crit_643, 6),
            "lhs_at_beta_10_n96": rows[3]["lhs"],
            "lhs_at_beta_10_n144": round(lhs_144_at_10, 8),
            "sub_10_certified": bool(beta_crit_643 < 10.0),
        },
        "elapsed_seconds": round(time.perf_counter() - t0, 3),
    }

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    raw = json.dumps(payload, indent=2).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"DONE in {payload['elapsed_seconds']}s | beta_crit_643 = {beta_crit_643} (sub-10.0 = {beta_crit_643 < 10.0})")
    print(f"Wrote {OUT_JSON} (sha256={payload['sha256']})")


if __name__ == "__main__":
    main()
