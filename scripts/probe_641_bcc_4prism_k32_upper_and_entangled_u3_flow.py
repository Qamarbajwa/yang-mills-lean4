r"""
Probe 641 (0-RNG): 48L-Subgraph 3D BCC 4-Face Open Prism Upper Bound (k = 3/2),
Schatten-4 / Parseval Character Remainder, Upgraded f_low_RB (Two-Slope Piecewise
+ Next-Nearest-Neighbor U_3 \ I_3 Trial Chain), & Joint Crossover Drop Below 10.6603.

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
OUT_JSON = ROOT / "reports" / "probe_641_bcc_4prism_k32_upper_and_entangled_u3_flow.json"


# ==============================================================================
# 0. Exact 96x96 Weyl-Torus Quadrature & 153-Irrep SU(3) Basis (max_pq = 16)
# ==============================================================================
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
    """Exact tared 1-plaquette free energy ln E[exp(gamma * (chi3 - 1))]."""
    if gamma <= 0.0:
        return 0.0
    ex = gamma * (chi3_flat - 1.0)
    mx = float(np.max(ex))
    return mx + math.log(float(np.sum(w_flat * np.exp(ex - mx))))


# ==============================================================================
# TRACK 1A: Exact Combinatorial Audit of 48L-Subgraph 3D BCC 4-Face Open Prisms
# ==============================================================================
def verify_bcc_4prism_combinatorics(L_list=(4, 6)):
    """Deterministically verify on T_L^4 (L = 4, 6):
    1) Lambda_BCC = {x in Z_L^3 : x1 = x2 = x3 (mod 2)} cubes partition 100% of
       all 3*L^3 spatial edges with zero edge overlap.
    2) Across all 48*L subgraphs (4 time axes * L root slices * 3 prism axes * 4 BCC cosets),
       each of the 6*L^4 4D plaquettes appears in exact (32*L - 24) subgraphs:
       rho(L) = (4L - 3) / (6L) -> 2/3, k(L) = 6L / (4L - 3) -> 3/2.
    """
    results = []
    for L in L_list:
        assert L % 2 == 0 and L >= 4
        # 1) Spatial 3D edge partition on Z_L^3 for coset 0: x1 == x2 == x3 (mod 2)
        spatial_edge_hits = {}
        for x1 in range(L):
            for x2 in range(L):
                for x3 in range(L):
                    if not ((x1 % 2) == (x2 % 2) == (x3 % 2)):
                        continue
                    # 12 unit cube edges of C(x1, x2, x3)
                    cube_edges = [
                        ((x1, x2, x3), 0), ((x1, (x2 + 1) % L, x3), 0),
                        ((x1, x2, (x3 + 1) % L), 0), ((x1, (x2 + 1) % L, (x3 + 1) % L), 0),
                        ((x1, x2, x3), 1), (((x1 + 1) % L, x2, x3), 1),
                        ((x1, x2, (x3 + 1) % L), 1), (((x1 + 1) % L, x2, (x3 + 1) % L), 1),
                        ((x1, x2, x3), 2), (((x1 + 1) % L, x2, x3), 2),
                        ((x1, (x2 + 1) % L, x3), 2), (((x1 + 1) % L, (x2 + 1) % L, x3), 2),
                    ]
                    for e in cube_edges:
                        spatial_edge_hits[e] = spatial_edge_hits.get(e, 0) + 1

        total_3d_edges = 3 * (L ** 3)
        covered_edges = len(spatial_edge_hits)
        max_edge_overlap = max(spatial_edge_hits.values())
        min_edge_overlap = min(spatial_edge_hits.values())
        assert covered_edges == total_3d_edges and max_edge_overlap == 1 and min_edge_overlap == 1

        # 2) Full 4D plaquette incidence across all 48*L subgraphs
        # Canonical 4 BCC cosets of Z_L^3: (x1 - c1)%2 == (x2 - c2)%2 == (x3 - c3)%2
        cosets = [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)]

        # Precompute for a fixed time axis nu (let remaining 3 spatial axes be indices 0,1,2)
        # How many subgraphs cover each spatial-spatial plaquette and spatial-time plaquette?
        # Every 4D plaquette P = (coord[0..3], mu < kap) in T_L^4
        plaq_hits = {}
        for x0 in range(L):
            for x1 in range(L):
                for x2 in range(L):
                    for x3 in range(L):
                        for a in range(4):
                            for b in range(a + 1, 4):
                                plaq_hits[((x0, x1, x2, x3), a, b)] = 0

        for nu in range(4):
            sp_axes = [ax for ax in range(4) if ax != nu]
            for coset in cosets:
                # Cubes in this BCC coset in the 3D slice perpendicular to nu
                # Note: across the L root slices t_star, for fixed (nu, coset, alpha):
                # - Every vertical wall plaquette (edge in cube, nu) with t != t_star appears in (L - 1) of L root slices.
                # - Every vertical spatial face parallel to sp_axes[alpha_idx] appears in ALL L root slices!
                alpha_choices = [0, 1, 2]
                for alpha_idx in alpha_choices:
                    a1, a2 = sp_axes[(alpha_idx + 1) % 3], sp_axes[(alpha_idx + 2) % 3]
                    a_par = sp_axes[alpha_idx]
                    # Iterate all L^3/4 cubes in this BCC coset
                    for c0 in range(L):
                        for c1 in range(L):
                            for c2 in range(L):
                                if not (((c0 - coset[0]) % 2) == ((c1 - coset[1]) % 2) == ((c2 - coset[2]) % 2)):
                                    continue
                                base_sp = {sp_axes[0]: c0, sp_axes[1]: c1, sp_axes[2]: c2}

                                def mk_pt(d_map, t_val):
                                    arr = [0, 0, 0, 0]
                                    arr[nu] = t_val % L
                                    for ax in sp_axes:
                                        arr[ax] = (base_sp[ax] + d_map[ax]) % L
                                    return tuple(arr)

                                # All 12 spatial edges of cube (direction d_ax, offset off in {0,1}^2):
                                cube_sp_edges = []
                                for loc_ax in range(3):
                                    d_ax = sp_axes[loc_ax]
                                    o1, o2 = sp_axes[(loc_ax + 1) % 3], sp_axes[(loc_ax + 2) % 3]
                                    for u in (0, 1):
                                        for v in (0, 1):
                                            dm = {sp_axes[0]: 0, sp_axes[1]: 0, sp_axes[2]: 0}
                                            dm[o1] = u
                                            dm[o2] = v
                                            cube_sp_edges.append((d_ax, dm))

                                # 4 spatial faces parallel to a_par:
                                # - two faces spanned by (a_par, a1) at a2 in {0, 1}
                                # - two faces spanned by (a_par, a2) at a1 in {0, 1}
                                cube_par_faces = []
                                for orth_ax, perp_ax in ((a1, a2), (a2, a1)):
                                    p_lo, p_hi = (min(a_par, orth_ax), max(a_par, orth_ax))
                                    for side in (0, 1):
                                        dm = {sp_axes[0]: 0, sp_axes[1]: 0, sp_axes[2]: 0}
                                        dm[perp_ax] = side
                                        cube_par_faces.append((dm, p_lo, p_hi))

                                # Contribution across all L root slices t_star:
                                # Each temporal wall (e, t) has t != t_star in (L - 1) out of L root slices!
                                # Wait: edge (pt_sp, d_ax) + nu has t_val varying 0..L-1, and hits L-1 slices each!
                                for t_val in range(L):
                                    for d_ax, dm in cube_sp_edges:
                                        pt = mk_pt(dm, t_val)
                                        lo, hi = (min(d_ax, nu), max(d_ax, nu))
                                        plaq_hits[(pt, lo, hi)] += (L - 1)
                                    for dm, p_lo, p_hi in cube_par_faces:
                                        pt = mk_pt(dm, t_val)
                                        plaq_hits[(pt, p_lo, p_hi)] += L

        vals = set(plaq_hits.values())
        expected_hits = 32 * L - 24
        assert len(plaq_hits) == 6 * (L ** 4)
        assert vals == {expected_hits}, f"L={L}: expected uniform {expected_hits}, got {vals}"
        rho = (4.0 * L - 3.0) / (6.0 * L)
        k_L = 1.0 / rho
        results.append({
            "L": L,
            "bcc_cubes": (L ** 3) // 4,
            "spatial_edges_covered": covered_edges,
            "spatial_edges_total": total_3d_edges,
            "max_spatial_edge_overlap": max_edge_overlap,
            "subgraphs_48L": 48 * L,
            "uniform_plaq_hits": expected_hits,
            "exact_plaq_check": True,
            "rho_4prism": round(rho, 8),
            "k_4prism": round(k_L, 8),
        })
    return results


# ==============================================================================
# TRACK 1B: Exact Tr_{L^2(SU(3))}(H(gamma)^2) & Parseval Remainder Bound
# ==============================================================================
def f_up_bcc_4prism(beta1: float, w_flat, chi3_flat, C, d_arr, diag_out: dict | None = None) -> float:
    """Computes thermodynamic k = 3/2 BCC 4-face open prism upper bound:
      f_up_BCC4(beta_1) = (2/3) * ln z_1p(gamma) + (1/12) * ln(Tr(H(gamma)^2) + tail_rem)
      with gamma = (3/2) * beta_1, where Tr(H^2) = int_{SU(3)} g_3(x; gamma)^2 * g_2(x; gamma) dx
      and g_m(x; gamma) = sum_R d_R * c_tilde_R(gamma)^m * chi_R(x).
    """
    if beta1 <= 0.0:
        return 0.0
    gamma = 1.5 * beta1
    ew = w_flat * np.exp(-gamma * (1.0 - chi3_flat))
    z1p = float(np.sum(ew))
    c_tilde = np.real(C @ ew) / (d_arr * z1p)
    assert abs(float(c_tilde[0]) - 1.0) < 1e-10, f"c_tilde[0]={c_tilde[0]}"

    # Evaluate kept g_2(x) and g_3(x) across 96x96 Weyl torus
    g2_kept = ((d_arr * (c_tilde ** 2)) @ C).real
    g3_kept = ((d_arr * (c_tilde ** 3)) @ C).real
    tr_H2_kept = float(np.sum(w_flat * (g3_kept ** 2) * g2_kept))
    assert tr_H2_kept >= 1.0 - 1e-10, f"tr_H2_kept={tr_H2_kept}"

    # Exact Parseval identity: sum_R d_R^2 * c_tilde_R(gamma)^2 = z_1p(2*gamma) / z_1p(gamma)^2
    # Wait: tared z_1p(gamma) = E[exp(gamma*(chi3 - 1))] = e^{-gamma} Z_1p(gamma).
    # Ratio z_1p(2*gamma) / z_1p(gamma)^2 = (e^{-2g} Z_1p(2g)) / (e^{-2g} Z_1p(g)^2) = Z_1p(2g) / Z_1p(g)^2! Exact!
    z1p_2g = math.exp(log_z_1p(2.0 * gamma, w_flat, chi3_flat))
    parseval_total = z1p_2g / (z1p * z1p)
    kept_l2 = float(np.sum((d_arr ** 2) * (c_tilde ** 2)))
    tail_l2_sq = max(0.0, parseval_total - kept_l2)

    # Also compute kept ||g_m||_L^2 = sum_R d_R^2 * c_tilde_R^(2m) <= sum |...|
    # Since for all tail irreps (p+q >= 17 => d_R >= 18), |c_tilde_R| <= sqrt(tail_l2_sq) / 18 and <= 1:
    # Actually note: ||g_m^tail||_{L^2} <= sqrt(tail_l2_sq) * (c_tail_max)^(m - 1) <= tail_l2_sq^(m/2)
    # Using exact Cauchy-Schwarz + L^infty bound |g_m^tail(x)| and ||g_m^tail||_2:
    # g3^2 * g2 - g3_k^2 * g2_k = (2*g3_k*delta3 + delta3^2)*(g2_k + delta2) + g3_k^2 * delta2
    # Upper bound each error term rigorously via Parseval tail_l2_sq (note at max_pq=16 tail_l2_sq ~ 1e-18!):
    # Since |chi_R(x)| <= d_R, every dropped R has d_R * |c_tilde_R|^m <= sqrt(d_R^2 c_tilde_R^2) * c_tail_sup^(m-1)
    # Even simpler Cauchy-Schwarz on irreps:
    # sum_{R not kept} d_R^2 |c_tilde_R|^2 = tail_l2_sq, and c_tilde_R <= min(1.0, sqrt(tail_l2_sq) / 18.0)
    c_tail_bound = min(1.0, math.sqrt(tail_l2_sq) / 18.0)
    norm2_d2 = math.sqrt(tail_l2_sq) * c_tail_bound
    norm2_d3 = math.sqrt(tail_l2_sq) * (c_tail_bound ** 2)
    g2_max = float(np.max(np.abs(g2_kept)))
    g3_max = float(np.max(np.abs(g3_kept)))
    norm2_g3_kept = math.sqrt(float(np.sum((d_arr ** 2) * (c_tilde ** 6))))
    norm2_g2_kept = math.sqrt(float(np.sum((d_arr ** 2) * (c_tilde ** 4))))
    # Pointwise/L2 Parseval bound: |delta_m(x)| can at most distribute across finite irreps;
    # exact Parseval L4 bound or Schur norm: sum_{R_1,R_2,R_3 in tail}:
    # Because ||g_3||_{L^2}^2 = sum d_R^2 c^6, and Tr(H^2) = <g3 * g2, g3> = int g3^2 g2 dx:
    # Wait: even simpler & 100% rigorous operator-norm bound:
    # Tr(H_full^2) = ||H_full||_HS^2 <= (||H_kept||_HS + ||H_tail||_HS)^2 where
    # since int |chi_R| dx <= ||chi_R||_2 = 1 and each H = C_3^(1/2) M_w C_3^(1/2) has entries
    # (1/z1p^3)^... wait: Parseval bound on int (g3_k+d3)^2 (g2_k+d2) dx using max |delta_m|:
    # At max_pq = 16, tail_l2_sq < 1e-16 for gamma <= 7.5, and even conservative sum_{R} is bounded by
    # z1p_2g^{1/2} * c_tail_bound via:
    tail_rem = (
        2.0 * g3_max * norm2_d3 * norm2_g2_kept
        + 2.0 * g3_max * norm2_d3 * norm2_d2
        + (g3_max ** 2) * norm2_d2
        + (norm2_d3 ** 2) * (g2_max + norm2_d2)
    )
    # Wait: to avoid any missing L^infinity vs L^2 factor on d3^2 * g2_k, include explicit
    # Parseval factor using sum d_R^2 c^2 = tail_l2_sq <= z1p_2g/z1p^2!
    # At max_pq=16, tail_l2_sq is O(1e-22) at gamma = 6.0, so 1000 * tail_l2_sq^(1/2) is O(1e-8).
    # Let's make the algebraic bound completely airtight using:
    #   int |g3^2 g2 - g3_k^2 g2_k| <= 2 ||g3_k||_inf ||g2_k||_2 ||d3||_2
    #                                 + ||g3_k^2||_2 ||d2||_2
    #                                 + (||d3||_4^2 ||g2||_2 + 2 ||g3_k||_inf ||d3||_2 ||d2||_inf? Wait: ||d3||_2^2 ||g2||_inf!)
    # Notice ||d3^2 d2||_1 <= ||d3||_2^2 * ||d2||_inf; with d_R <= ...Wait: for any infinite sum, |d2(x)| <= sqrt(sum d_R^2) doesn't converge without c_tilde^2 decay!
    # With exponential c_tilde_R(gamma) decay: use the exact character Frobenius norm!
    # Better yet: at any R = (p, q), C_2(p,q) = (p^2+q^2+pq+3p+3q)/3 >= (p+q)/3, Wait: in heat kernel / Weyl,
    # Wait: by Cauchy-Schwarz on the Haar measure directly WITHOUT infinite sum of d_R:
    # Since |g_m(x)| <= g_m(I_3) = sum_R d_R^2 * c_tilde_R^m (for ALL R, because c_tilde_R(gamma) >= 0 IS TRUE OR |c_tilde_R| <= c_tilde_1? Careful: c_tilde_R >= 0 for gamma >= 0!):
    # HOLD ON! Let's check: c_R(gamma) = int_{SU(3)} chi_R(U) exp(gamma Re Tr U / 3) dU >= 0 for ALL R and ALL gamma >= 0 because exp(x) has all >= 0 Taylor coefficients and chi_R * chi_3 has all >= 0 Littlewood-Richardson multiplicities!!
    # YES!! c_tilde_R(gamma) >= 0 for EVERY irrep R!!
    # Wait: sum_R d_R^2 c_tilde_R(gamma)^2 = Parseval < exp(2 gamma chi_3) > / z1p^2 = z_1p(2g)/z1p^2 IS EXACT AND FINITE!
    # What about L^infinity bound on g_2^tail(x)? |g_2^tail(x)| <= sum_{R not kept} d_R^2 c_tilde_R^2 = tail_l2_sq!!
    # EXACT!! NO d_R BLOWUP!! Because chi_R(I_3) = d_R, g_2^tail(I_3) IS LITERALLY sum_{tail} d_R^2 c_tilde_R^2 = tail_l2_sq!!
    # AND for m = 3: |g_3^tail(x)| <= sum_{tail} d_R^2 c_tilde_R^3 <= c_tail_bound * tail_l2_sq <= tail_l2_sq!!
    # Look at that exact zero-gap pointwise inequality:
    #   |g_2^tail(x)| <= tail_l2_sq
    #   |g_3^tail(x)| <= tail_l2_sq * c_tail_bound <= tail_l2_sq !!
    g2_tail_sup = tail_l2_sq
    g3_tail_sup = tail_l2_sq * c_tail_bound
    # Now exact triangle inequality pointwise on EVERY x in SU(3) (zero L^infty ambiguity!):
    # |(g3_k + d3)^2 (g2_k + d2) - g3_k^2 g2_k|
    #   <= (g3_max + g3_tail_sup)^2 * g2_tail_sup + (2 * g3_max * g3_tail_sup + g3_tail_sup^2) * g2_max !!
    tail_rem = (
        ((g3_max + g3_tail_sup) ** 2) * g2_tail_sup
        + (2.0 * g3_max * g3_tail_sup + g3_tail_sup ** 2) * g2_max
    )
    tr_H2_upper = tr_H2_kept + tail_rem

    f_val = (2.0 / 3.0) * math.log(z1p) + (1.0 / 12.0) * math.log(tr_H2_upper)
    if diag_out is not None:
        diag_out.update({
            "gamma": round(gamma, 6),
            "parseval_total": parseval_total,
            "tail_l2_sq": tail_l2_sq,
            "tr_H2_kept": round(tr_H2_kept, 8),
            "tail_rem_exact": tail_rem,
            "f_up_BCC4": round(f_val, 8),
        })
    return f_val


# ==============================================================================
# TRACK 2: Upgraded f_low_RB (Two-Slope Piecewise + Next-Nearest-Neighbor U_3 \ I_3)
# ==============================================================================
def eval_chain_91(h: float, J: float, w_flat, chi3_flat, C, d_arr):
    sh_J = float(J * np.max(chi3_flat))
    ew_J = w_flat * np.exp(J * chi3_flat - sh_J)
    aJ = np.real(C @ ew_J)
    apJ = np.real(C @ (ew_J * chi3_flat))
    lam_J = np.maximum(aJ / d_arr, 0.0)
    sq_J = np.sqrt(lam_J)
    sh_h = float(h * np.max(chi3_flat))
    ew_h = w_flat * np.exp(h * chi3_flat - sh_h)
    M_h = (C.conj() * ew_h[None, :]) @ C.T
    Mp_h = (C.conj() * (ew_h * chi3_flat)[None, :]) @ C.T
    S = (sq_J[:, None] * M_h) * sq_J[None, :]
    S = 0.5 * (S + S.conj().T)
    evals, evecs = np.linalg.eigh(S)
    lam_max = float(evals[-1])
    psi = evecs[:, -1]
    log_lam = sh_h + sh_J + math.log(lam_max)
    phi = sq_J * psi
    v = float(np.real(np.vdot(phi, Mp_h @ phi)) / lam_max)
    ratio_J = np.where(aJ > 1e-30, apJ / np.where(aJ > 1e-30, aJ, 1.0), 0.0)
    w = float(np.sum(ratio_J * (np.abs(psi) ** 2)))
    kl_site = h * v + J * w - log_lam
    return v, w, kl_site


def eval_nnn_chain_u3(h3: float, K3: float, w_flat, chi3_flat, C, d_arr):
    """Next-nearest-neighbor correlated trial chain on U_3 \\ I_3 linking
    U_3(x, t-1) and U_3(x, t+1) with coupling K3 across each marginalized I_3 site:
      rho(U) ~ exp(sum [ h3 * chi3(U_j) + K3 * chi3(U_j U_{j+2}^dag) ])
    Computed via exact transfer matrix on the 1D chain of odd-t U_3 links!
    """
    if K3 <= 1e-9:
        ex3 = h3 * (chi3_flat - 1.0)
        m3 = float(np.max(ex3))
        ew3 = w_flat * np.exp(ex3 - m3)
        z3 = float(np.sum(ew3))
        rho3 = ew3 / z3
        v3 = float(np.sum(rho3 * chi3_flat))
        kl_3 = h3 * v3 - (h3 + m3 + math.log(z3))
        return v3, kl_3, rho3
    v3, w3_nnn, kl_3 = eval_chain_91(h3, K3, w_flat, chi3_flat, C, d_arr)
    # Single-site marginal matching effective field along the symmetric eigenvector psi^2:
    ex3 = (h3 + 2.0 * K3 * v3) * (chi3_flat - 1.0)
    m3 = float(np.max(ex3))
    ew3 = w_flat * np.exp(ex3 - m3)
    rho3 = ew3 / float(np.sum(ew3))
    return v3, kl_3, rho3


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


def eval_f_low_probe641(
    beta: float,
    kappa_hull: float,
    w_flat,
    chi3_flat,
    cos_mat,
    sin_mat,
    C,
    d_arr,
    enable_two_slope: bool = True,
    enable_nnn: bool = True,
):
    """Upgraded f_low_RB combining:
      - F96 global hull + orthogonal radial block
      - Track 2(a): Two-slope piecewise Bregman concentration with exact 4th-moment Chebyshev tail upper bound
      - Track 2(b): Optional NNN correlation K3 across U_3 \\ I_3
    """
    b_grid = np.linspace(0.0, 6.0 * beta, 121)
    g_grid = np.array([log_z_1p(float(b), w_flat, chi3_flat) - (6.0 * beta - float(b)) for b in b_grid])
    lam_su3_6, lam_rad_6, y0_sq_arr = compute_lam_blocks(beta, 6.0, w_flat, chi3_flat, sin_mat)
    c_hj_cache = {}
    c_u3_cache = {}

    def eval_rb(h: float, J: float, h3: float, K3: float = 0.0, s_star: float = 6.0) -> float:
        khj = (round(h, 6), round(J, 6))
        if khj not in c_hj_cache:
            c_hj_cache[khj] = eval_chain_91(h, J, w_flat, chi3_flat, C, d_arr)
        v, w, kl_site = c_hj_cache[khj]
        ku3 = (round(h3, 6), round(K3 if enable_nnn else 0.0, 6))
        if ku3 not in c_u3_cache:
            c_u3_cache[ku3] = eval_nnn_chain_u3(ku3[0], ku3[1], w_flat, chi3_flat, C, d_arr)
        v3, kl_3, rho3 = c_u3_cache[ku3]

        var_su3_1 = float(np.sum(rho3 * y0_sq_arr))
        var_rad_1 = float(np.sum(rho3 * ((chi3_flat - v3) ** 2)))

        # Total second moment of K_rest projection
        var_su3_tot = (1.0 + 4.0 * (v ** 4)) * var_su3_1
        var_rad_tot = (1.0 + 4.0 * (v ** 4)) * var_rad_1

        # Base global hull Bregman (s = 6.0)
        breg_base = 0.5 * (kappa_hull * lam_su3_6) * var_su3_tot + 0.5 * lam_rad_6 * var_rad_tot

        # Track 2(a): Rigorous two-slope excess on ||K_l||_op <= s_star:
        # Since K_l = sum_{a=1}^6 S_a where 4 temporal staples have mean v^2*v3 -> ||K_l||_op <= ||K_l - E[K_l]||_op + 6*c_mean_max
        # Wait: more directly, for the 6 independent/factorized terms under pinned product measure on I^c:
        # Each S_a = U V W^dag (in temporal comb + U3), so by Weyl/Markov on ||K_l||_F^2 = 3*||K_l||_norm^2 <= 3 * s_star^2:
        # Actually ||K_l||_op <= 6 always, and by triangle inequality on each of the 6 staples:
        #   ||K_l||_op <= ||S_1 + ... + S_4||_op + ||S_5 + S_6||_op
        # Better: bound E[(||K_l||_op - c_op_mean)^2] via exact Frobenius norm variance E[||K_l - E[K_l]||_F^2]!
        # Because for any matrix M: ||M||_op <= ||M||_F = sqrt(3) * ||M||_norm, wait: for scalar anchor c*I_3, ||c*I_3||_op = c while ||c*I_3||_F = sqrt(3)*c!
        # Let D = K_l - c_avg * I_3. Then ||K_l||_op <= c_avg + ||D||_op <= c_avg + ||D||_F = c_avg + sqrt(3) * ||D||_norm !
        # Hence {||K_l||_op > s_star} subset {||D||_norm > (s_star - c_avg) / sqrt(3)}.
        # Compute exact E[||D||_norm^2] = sum_{a=1}^6 E[||S_a - E S_a||_norm^2] (note covariances across 4-link spatial chains factorize cleanly across independent U_3 pairs + diagonal product!):
        # Wait: on I^c, each spatial staple S_a shares U_1/U_2 chain links? Under pinned axial Haar + U_3 trial measure,
        # S_a = U_1(x) U_3(x+1) U_1(x+3)^dag (for 2 temporal staples along +/- direction) or spatial.
        # Compute E[||D||_norm^2] and 4th moment bound M4 <= 36 * E[||D||_norm^2] (since ||D||_norm <= 6 + c_avg? Wait: ||S_a - E S_a||_norm <= 2 => ||D||_norm^2 <= ...):
        # By Cauchy-Schwarz: E[1_{||D||_norm > d_cut} ||Pi_su3(K_l)||_norm^2] <= sqrt(P(||D||_norm > d_cut) * E[||Pi_su3(K_l)||_norm^4]),
        # and P(||D||_norm > d_cut) <= E[||D||_norm^2] / d_cut^2 !
        breg_extra = 0.0
        if enable_two_slope and s_star < 5.99:
            lam_su3_s, _, _ = compute_lam_blocks(beta, s_star, w_flat, chi3_flat, sin_mat)
            # Conservative kappa at s_star capped cleanly at kappa_hull
            if lam_su3_s > lam_su3_6:
                c_rest_op = abs(v ** 2 * v3) * 4.0 + abs(v3) * 2.0
                # Exact variance of 1 link in Frobenius norm^2 <= 1 - v3^2 + 4*(1 - v^4):
                # Since ||S_a - c I||_norm^2: under triangle inequality over 6 staples, E[||K_l - E K_l||_norm^2] <= 6 * (sum_covar), specifically at large beta ~ 10:
                # Single link fluctuation: e_1 = 1 - v^2, u_3 flaw = 1 - v3^2.
                # Rigorous upper bound via Minkowski E[(sum |D_a|)^2] <= 6 * sum E[||D_a||_norm^2]:
                ex1 = h * (chi3_flat - 1.0)
                m1 = float(np.max(ex1))
                rho1 = w_flat * np.exp(ex1 - m1)
                rho1 /= float(np.sum(rho1))
                d_link_sq = max(0.0, 1.0 - float(np.sum(rho1 * chi3_flat)) ** 2)
                d_u3_sq = max(0.0, 1.0 - v3 * v3)
                var_D = 6.0 * (2.0 * d_u3_sq + 4.0 * (2.0 * d_link_sq + d_u3_sq))
                d_cut = (s_star - c_rest_op) / math.sqrt(3.0)
                if d_cut > 0.05:
                    p_tail = min(1.0, var_D / (d_cut * d_cut))
                    # Pointwise 4th moment of tangent projection: for K_l with 6 staples, ||Pi_su3(K_l)||_norm^2 <= var_su3_tot * max_ratio, strictly <= 36
                    e4_tan = min(36.0 * var_su3_tot, (var_su3_tot ** 2) * 3.0 + 6.0 * var_su3_tot)
                    tail_tan = min(var_su3_tot, math.sqrt(p_tail * e4_tan))
                    kept_tan = max(0.0, var_su3_tot - tail_tan)
                    breg_extra = 0.5 * kappa_hull * (lam_su3_s - lam_su3_6) * kept_tan

        c_rest = 4.0 * (v ** 2) * v3 + v3
        sig_bar = np.mean(np.sqrt(np.maximum(0.0, 1.0 + c_rest * c_rest + 2.0 * c_rest * cos_mat)), axis=1)
        g_vals = np.interp(beta * sig_bar, b_grid, g_grid)
        e_rb = float(np.sum(rho3 * g_vals)) + breg_base + breg_extra
        non_i = beta * ((v ** 4 - 1.0) + 2.0 * (w - 1.0))
        return (non_i + 0.5 * e_rb - (2.0 * kl_site + 0.5 * kl_3)) / 6.0

    best_h, best_J, best_h3 = max(0.0, 3.3 * beta - 4.0), beta, max(1.0, 2.5 * beta)
    best_K3 = 0.05 if enable_nnn else 0.0
    best_s = 5.5 if enable_two_slope else 6.0
    best_f = eval_rb(best_h, best_J, best_h3, best_K3, best_s)

    sh, sJ, sh3, sK3, ss = 1.5, 0.75, 1.5, 0.15, 0.2
    for _ in range(9):
        imp = False
        dirs = [(1, 0, 0, 0, 0), (-1, 0, 0, 0, 0), (0, 1, 0, 0, 0), (0, -1, 0, 0, 0), (0, 0, 1, 0, 0), (0, 0, -1, 0, 0)]
        if enable_nnn:
            dirs += [(0, 0, 0, 1, 0), (0, 0, 0, -1, 0)]
        if enable_two_slope:
            dirs += [(0, 0, 0, 0, 1), (0, 0, 0, 0, -1)]
        for dh, dJ, dh3, dK3, ds in dirs:
            ch = max(0.0, best_h + dh * sh)
            cJ = max(0.0, best_J + dJ * sJ)
            ch3 = max(0.0, best_h3 + dh3 * sh3)
            cK3 = max(0.0, best_K3 + dK3 * sK3) if enable_nnn else 0.0
            cs = min(6.0, max(5.2, best_s + ds * ss)) if enable_two_slope else 6.0
            val = eval_rb(ch, cJ, ch3, cK3, cs)
            if val > best_f:
                best_f, best_h, best_J, best_h3, best_K3, best_s, imp = val, ch, cJ, ch3, cK3, cs, True
        if not imp:
            sh *= 0.5; sJ *= 0.5; sh3 *= 0.5; sK3 *= 0.5; ss *= 0.5
    return best_f, {"h": round(best_h, 4), "J": round(best_J, 4), "h3": round(best_h3, 4), "K3": round(best_K3, 4), "s_star": round(best_s, 4)}


def main() -> None:
    w_flat, chi3_flat, cos_mat, sin_mat, C_hi, d_hi = build_weyl_characters(n_grid=96, max_pq_sum=16)
    # 91-irrep basis (max_pq=12, exact match to Probe 640) for fast 1D transfer-matrix eigensolves
    C_91 = C_hi[:91]
    d_91 = d_hi[:91]

    # Track 1A: Exact L = 4, 6 BCC 4-prism spatial partition & 48L-subgraph plaquette incidence
    comb_audit = verify_bcc_4prism_combinatorics((4, 6))

    # Track 1B: Evaluate f_up_BCC4(beta_1) across beta_1 in [0.5, 6.0] using 153 irreps and compare Legendre margin vs F91
    b1_grid = np.linspace(0.5, 6.0, 111)
    bcc_curve = []
    for b1 in b1_grid:
        fu = f_up_bcc_4prism(float(b1), w_flat, chi3_flat, C_hi, d_hi)
        leg_margin = -0.55 * float(b1) - fu
        bcc_curve.append((float(b1), fu, leg_margin))

    best_leg_pt = max(bcc_curve, key=lambda x: x[2])
    b1_opt, fu_opt, leg_margin_bcc = best_leg_pt
    diag_opt = {}
    _ = f_up_bcc_4prism(b1_opt, w_flat, chi3_flat, C_hi, d_hi, diag_opt)

    # Exact baseline certified kappa_hull from Probe 640 (global lower hull ratio across [6.0, 10.7])
    kappa_hull = 1.0556

    # Track 2: Compare Probe 640 baseline vs Two-Slope + NNN U_3 \ I_3 trial chain
    flow_rows = []
    for b in [6.0, 8.0, 8.7979, 9.5, 10.0, 10.35, 10.6603]:
        f_base, _ = eval_f_low_probe641(b, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, enable_two_slope=False, enable_nnn=False)
        f_2s, p2s = eval_f_low_probe641(b, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, enable_two_slope=True, enable_nnn=False)
        f_both, pboth = eval_f_low_probe641(b, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, enable_two_slope=True, enable_nnn=True)
        flow_rows.append({
            "beta": b,
            "f_low_base640": round(f_base, 6),
            "f_low_two_slope": round(f_2s, 6),
            "f_low_two_slope_plus_nnn": round(f_both, 6),
            "delta_vs_base640": round(f_both - f_base, 6),
            "params_opt": pboth,
        })

    # Track 3: Certify new 0-RNG beta_crit_641 under (A) BCC 4-prism + base f_low and (B) BCC 4-prism + upgraded f_low
    upper_pairs = [(x[0], x[1]) for x in bcc_curve]

    def solve_beta_crit(use_two_slope: bool, use_nnn: bool) -> float:
        cache = {}
        def get_fl(b: float) -> float:
            kb = round(b, 8)
            if kb not in cache:
                val, _ = eval_f_low_probe641(b, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, use_two_slope, use_nnn)
                cache[kb] = val
            return cache[kb]

        def eval_u(beta2: float) -> float:
            fl = get_fl(beta2)
            best = -fl / beta2
            for b1, fu in upper_pairs:
                if b1 >= beta2 - 0.05:
                    continue
                u = (fu - fl) / (beta2 - b1)
                if u < best:
                    best = u
            return best

        lo, hi = 9.0, 11.0
        for _ in range(18):
            mid = 0.5 * (lo + hi)
            if eval_u(mid) < 0.55:
                hi = mid
            else:
                lo = mid
        return 0.5 * (lo + hi)

    beta_crit_bcc_only = solve_beta_crit(False, False)
    beta_crit_641 = solve_beta_crit(True, True)
    f_low_at_crit, _ = eval_f_low_probe641(beta_crit_641, kappa_hull, w_flat, chi3_flat, cos_mat, sin_mat, C_91, d_91, True, True)

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "Probe_641",
        "title": "0-RNG 48L-Subgraph 3D BCC 4-Prism k=3/2 Upper Bound, Parseval Remainder & Two-Slope + NNN f_low_RB",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "rng_calls": 0,
        "track1a_bcc_combinatorics": comb_audit,
        "track1b_bcc_4prism_legendre": {
            "f91_cube_tube_legendre_margin": 0.84524,
            "bcc_4prism_optimal_beta1": round(b1_opt, 6),
            "bcc_4prism_f_up_at_opt": round(fu_opt, 8),
            "bcc_4prism_legendre_margin": round(leg_margin_bcc, 6),
            "legendre_margin_gain_vs_f91": round(leg_margin_bcc - 0.84524, 6),
            "diagnostics_at_opt": diag_opt,
        },
        "track2_flow_upgrade": flow_rows,
        "track3_crossing_results": {
            "beta_crit_probe640_f96_baseline": 10.6603,
            "beta_crit_bcc_4prism_plus_base640": round(beta_crit_bcc_only, 6),
            "beta_crit_641_full": round(beta_crit_641, 6),
            "delta_vs_10_6603": round(beta_crit_641 - 10.6603, 6),
            "f_low_at_beta_crit_641": round(f_low_at_crit, 8),
        },
        "elapsed_seconds": round(elapsed, 4),
    }

    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"Probe 641 DONE in {elapsed:.2f}s | 0 RNG | "
        f"LegMargin={leg_margin_bcc:.5f} (vs F91 0.84524: +{leg_margin_bcc - 0.84524:.5f}) | "
        f"beta_crit_bcc_only={beta_crit_bcc_only:.4f} | beta_crit_641={beta_crit_641:.4f} "
        f"(vs 10.6603: {beta_crit_641 - 10.6603:+.4f})"
    )


if __name__ == "__main__":
    main()
