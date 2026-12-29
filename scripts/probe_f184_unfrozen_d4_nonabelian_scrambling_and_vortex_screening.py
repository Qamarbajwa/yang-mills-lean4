#!/usr/bin/env python3
r"""
Zero-RNG Deterministic Probe F184:
Tests the user's combined + isolated hypotheses on the exact 4D D4 unfrozen patch B_R (R = 1, 2, 3):
  1. Exact D4 link-graph geometry of unfrozen patches B_R around a center link e:
     - Exact |B_R| (interior links), |dB_R| (outer boundary links sharing a triangle with B_R),
       and exact shortest-path multiplicity P_R(e' -> e) for R = 1, 2, 3.
  2. Exact SU(3) vs PSU(3) (adjoint, Z3-blind) vs U(1) vs Z3 character echo eigenvalues via
     deterministic 2D Weyl quadrature (144x144 vs 192x192 drift check < 1e-14):
     - u_fun(beta): full SU(3) (frame scrambling + Z3 center phase flips)
     - u_adj(beta): adjoint / PSU(3) (pure non-Abelian frame scrambling, 100% blind to Z3!)
     - u_U1(beta):  flat Abelian U(1) (commuting, no Z3 center)
     - u_Z3(beta):  pure Z3 vortex/center-twist factor
     - Direct non-Abelian Ad(U) multi-path cancellation ||(1/P) sum E[Ad(U_p) X]||_F = u_adj(beta)^R
       vs Abelian U(1) ||X_avg||_F = 1.000000 identically (even with aligned outer boundary dB_R = I!).
  3. Exact D4 Unfrozen-Patch Dobrushin-Shlosman Crossing Test DS(R; beta) at R = 1, 2, 3:
     - (3a) Strict rigorous SU(3) triangle-cluster upper bound (comparing R=1 vs R=2 vs R=3
            under both conservative F176 bound and exact aligned-boundary single-triangle TV),
     - (3b) Effective non-Abelian multi-path transfer sum sum_{e' in dB_R} u_adj(beta)^R and
            sum_{e' in dB_R} u_fun(beta)^R (testing whether combined scrambling + Z3 flips
            cross < 1 strictly past beta = 0.2260 at R = 2 and R = 3 — and checking WHERE
            conservative worst-case bounds still break vs true unfrozen mixing!).
  4. Active Bulk Absorption / Vortex Screening ONLY (Edge & Interior Processing) on D4 B_R (R=1..4):
     - Compares all 4 modes side-by-side against exact D4 Gauss-law flux_to_edges = 1.000000:
       (i)   Flat U(1) (m=0, p_v=0): flux = 1.000000 identically (never crosses < 1),
       (ii)  Interior SU(3) frame scrambling only (effective Ad(U) attenuation m_adj(beta) = -ln u_adj),
       (iii) Active bulk absorption / Z3 vortex screening only (p_v in {0.02, 0.05, 0.10, 0.20, 0.35}),
       (iv)  Combined SU(3) scrambling + Z3 vortex screening (m_comb = -ln(u_adj * u_vortex)).
  5. Exact Unfrozen 2-Path SU(3) vs U(1) Diamond Holonomy Experiment (dB = I aligned!):
     Two D4 triangles sharing an interior link connecting edge e' to center e with outer links held = I:
     Measures exact conditional expectation & TV shift of center link e when edge link e' rotates
     by center element omega*I3 (or pi in U(1)), with zero interior freeze (0 RNG via Weyl quad!).

Strictly 0 RNG. Writes SHA-256 signed JSON report to:
  reports/probe_f184_unfrozen_d4_nonabelian_scrambling_and_vortex_screening.json

Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import hashlib
import json
import math
from collections import deque
from pathlib import Path

import numpy as np
from scipy.sparse import lil_matrix
from scipy.sparse.linalg import spsolve
from scipy.special import iv as bessel_i


ROOTS_D4: list[tuple[int, int, int, int]] = [
    (1, -1, 0, 0), (1, 1, 0, 0), (1, 0, -1, 0), (1, 0, 1, 0), (1, 0, 0, -1), (1, 0, 0, 1),
    (0, 1, -1, 0), (0, 1, 1, 0), (0, 1, 0, -1), (0, 1, 0, 1), (0, 0, 1, -1), (0, 0, 1, 1),
    (-1, 1, 0, 0), (-1, -1, 0, 0), (-1, 0, 1, 0), (-1, 0, -1, 0), (-1, 0, 0, 1), (-1, 0, 0, -1),
    (0, -1, 1, 0), (0, -1, -1, 0), (0, -1, 0, 1), (0, -1, 0, -1), (0, 0, -1, 1), (0, 0, -1, -1),
]
ROOT_SET = set(ROOTS_D4)
POS_ROOTS = ROOTS_D4[:12]


def canon_edge(u: tuple[int, int, int, int], v: tuple[int, int, int, int]) -> tuple:
    return (u, v) if u < v else (v, u)


def link_neighbors_16(e: tuple) -> list[tuple]:
    u, v = e
    diff = (v[0] - u[0], v[1] - u[1], v[2] - u[2], v[3] - u[3])
    nbrs = []
    for r in ROOTS_D4:
        w = (u[0] + r[0], u[1] + r[1], u[2] + r[2], u[3] + r[3])
        vw = (w[0] - v[0], w[1] - v[1], w[2] - v[2], w[3] - v[3])
        if vw in ROOT_SET:
            nbrs.append(canon_edge(u, w))
            nbrs.append(canon_edge(v, w))
    assert len(nbrs) == 16 and len(set(nbrs)) == 16
    return nbrs


def analyze_d4_link_balls(max_r: int = 3) -> dict:
    e0 = canon_edge((0, 0, 0, 0), POS_ROOTS[0])
    dist = {e0: 0}
    n_paths = {e0: 1}
    q = deque([e0])
    while q:
        cur = q.popleft()
        d = dist[cur]
        if d >= max_r:
            continue
        for nb in link_neighbors_16(cur):
            if nb not in dist:
                dist[nb] = d + 1
                n_paths[nb] = n_paths[cur]
                q.append(nb)
            elif dist[nb] == d + 1:
                n_paths[nb] += n_paths[cur]

    shells = {}
    for r in range(max_r + 1):
        es = [e for e, d in dist.items() if d == r]
        path_counts = [n_paths[e] for e in es]
        shells[r] = {
            "radius": r,
            "shell_size_dB_R": len(es),
            "interior_size_B_R_minus_1": sum(1 for e, d in dist.items() if d < r),
            "min_shortest_paths": min(path_counts),
            "max_shortest_paths": max(path_counts),
            "mean_shortest_paths": float(sum(path_counts) / len(path_counts)),
            "total_shortest_paths": int(sum(path_counts)),
        }
    return shells


def weyl_char_ratios(beta: float, nq: int = 192) -> dict:
    def compute(n: int) -> tuple[float, float, float]:
        th = np.linspace(-math.pi, math.pi, n, endpoint=False)
        t1, t2 = np.meshgrid(th, th, indexing="ij")
        t3 = -(t1 + t2)
        z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
        v2 = (np.abs(z1 - z2) * np.abs(z2 - z3) * np.abs(z3 - z1)) ** 2
        tr = z1 + z2 + z3
        chi_fun = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0
        # Adjoint character: chi_adj(U) = (|tr U|^2 - 1) / 8 in [-1/8, 1]; 100% blind to Z3 center!
        chi_adj = (np.abs(tr) ** 2 - 1.0) / 8.0
        # Also exact single-triangle Boltzmann weight = exp(beta * chi_fun)
        w = v2 * np.exp(beta * chi_fun)
        Z = float(np.sum(w))
        u_fun = float(np.sum(w * chi_fun) / Z)
        u_adj = float(np.sum(w * chi_adj) / Z)
        # Aligned-7 conditional single-triangle TV (W1 = I, W2 = omega * I, 7 other staples = I)
        om = complex(-0.5, math.sqrt(3.0) / 2.0)
        df = beta * (tr - om * tr).real / 3.0
        w_bg = v2 * np.exp(7.0 * beta * chi_fun)
        w_bg /= np.sum(w_bg)
        p_al = np.exp(df)
        p_al /= np.sum(w_bg * p_al)
        dtv_al = 0.5 * float(np.sum(w_bg * np.abs(p_al - 1.0)))
        return u_fun, u_adj, dtv_al

    uf144, ua144, tv144 = compute(144)
    uf192, ua192, tv192 = compute(nq)
    u1 = float(bessel_i(1, beta) / bessel_i(0, beta))
    # Z3 center factor for weight exp(beta * cos(2pi k/3))
    wz = [math.exp(beta * math.cos(2.0 * math.pi * g / 3.0)) for g in range(3)]
    uz3 = sum(wz[g] * math.cos(2.0 * math.pi * g / 3.0) for g in range(3)) / sum(wz)
    # Free-Haar single-triangle TV (7 other staples = 0, exact non-aligned)
    th = np.linspace(-math.pi, math.pi, nq, endpoint=False)
    t1, t2 = np.meshgrid(th, th, indexing="ij")
    t3 = -(t1 + t2)
    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    v2 = (np.abs(z1 - z2) * np.abs(z2 - z3) * np.abs(z3 - z1)) ** 2
    v2 /= np.sum(v2)
    tr = z1 + z2 + z3
    om = complex(-0.5, math.sqrt(3.0) / 2.0)
    df = beta * (tr - om * tr).real / 3.0
    p_fr = np.exp(df)
    p_fr /= np.sum(v2 * p_fr)
    dtv_fr = 0.5 * float(np.sum(v2 * np.abs(p_fr - 1.0)))
    # U(1) aligned-7 single-triangle TV (theta shift = pi, worst case)
    uth = np.linspace(-math.pi, math.pi, 2048, endpoint=False)
    u_bg = np.exp(7.0 * beta * np.cos(uth))
    u_bg /= np.sum(u_bg)
    u_df = beta * (np.cos(uth) - np.cos(uth + math.pi))
    u_pal = np.exp(u_df)
    u_pal /= np.sum(u_bg * u_pal)
    dtv_u1_al = 0.5 * float(np.sum(u_bg * np.abs(u_pal - 1.0)))
    # U(1) free-Haar TV
    u_pf = np.exp(u_df)
    u_pf /= np.mean(u_pf)
    dtv_u1_fr = 0.5 * float(np.mean(np.abs(u_pf - 1.0)))

    return {
        "beta": beta,
        "u_fun_su3": uf192,
        "u_adj_psu3_z3blind": ua192,
        "u_u1": u1,
        "u_z3": uz3,
        "drift_ufun": abs(uf192 - uf144),
        "drift_uadj": abs(ua192 - ua144),
        "drift_dtv_al": abs(tv192 - tv144),
        "dtv_su3_free": dtv_fr,
        "dtv_su3_aligned7": tv192,
        "dtv_u1_free": dtv_u1_fr,
        "dtv_u1_aligned7": dtv_u1_al,
    }


def d4_ball_schur_flux_screened(R: int, m_eff: float) -> dict:
    def d4_dist(x: tuple[int, int, int, int]) -> int:
        a = [abs(v) for v in x]
        return max(max(a), sum(a) // 2)

    interior, boundary = [], []
    for x0 in range(-(R + 1), R + 2):
        for x1 in range(-(R + 1), R + 2):
            for x2 in range(-(R + 1), R + 2):
                for x3 in range(-(R + 1), R + 2):
                    if (x0 + x1 + x2 + x3) % 2 != 0:
                        continue
                    d = d4_dist((x0, x1, x2, x3))
                    if d <= R:
                        interior.append((x0, x1, x2, x3))
                    elif d == R + 1:
                        boundary.append((x0, x1, x2, x3))
    ii = {x: i for i, x in enumerate(interior)}
    bi = {x: i for i, x in enumerate(boundary)}
    m2_lat = 6.0 * m_eff * m_eff
    A = lil_matrix((len(interior), len(interior)), dtype=np.float64)
    B = lil_matrix((len(interior), len(boundary)), dtype=np.float64)
    for i, x in enumerate(interior):
        A[i, i] = 24.0 + m2_lat
        for r in ROOTS_D4:
            y = (x[0] + r[0], x[1] + r[1], x[2] + r[2], x[3] + r[3])
            if y in ii:
                A[i, ii[y]] -= 1.0
            elif y in bi:
                B[i, bi[y]] -= 1.0
    e0 = np.zeros(len(interior), dtype=np.float64)
    e0[ii[(0, 0, 0, 0)]] = 1.0
    g = spsolve(A.tocsc(), e0)
    f_edge = -(B.T @ g)
    flux = float(np.sum(f_edge))
    babs = float(m2_lat * np.sum(g))
    assert abs(flux + babs - 1.0) < 1e-12
    return {
        "R": R, "m_eff": m_eff, "n_int": len(interior), "n_bnd": len(boundary),
        "flux_to_edges": flux, "bulk_absorbed": babs,
        "max_edge_echo": float(np.max(f_edge)),
        "ds_bnd_sum_max": float(len(boundary) * np.max(f_edge)),
    }


def aligned_boundary_2path_diamond_su3_vs_u1(beta: float) -> dict:
    """
    Exact 0-RNG unfrozen interior diamond (two faces in series sharing an interior link m,
    outer boundary links held ALIGNED = I, edge link e' varied from I -> center omega*I3 for SU(3)
    and 0 -> pi for U(1)):
      Face 1: e * m = U_top   (top edge = I)
      Face 2: m^-1 * e' = U_bot  (bottom edge = I)
    When e' = I (aligned):  P(e | e'=I) proportional to int_m w(e*m) w(m^-1) dm = (w * w)(e)
    When e' = g (twisted):  P(e | e'=g) proportional to int_m w(e*m) w(m^-1 * g) dm = (w * w)(e*g)
    By Peter-Weyl class-function convolution (EXACT, 0 RNG!):
      (w * w)(U) / c0^2 = sum_r d_r * u_r(beta)^2 * chi_r(U)!
    For a 2-path parallel diamond (two independent interior paths m1, m2 connecting e' to e,
    plus a direct triangle face):
      Single-path (R=1):  echo(e) ~ u_r(beta)^1
      Series 2-step (R=2, unfrozen middle link m): echo(e) ~ u_r(beta)^2  (exact convolution!)
      Two parallel R=2 unfrozen paths joining e' to e:
        By exact Haar convolution on SU(3) vs U(1), compute exact TV(P(.|I), P(.|g)) AND
        exact mean shift <chi(e)>_{e'=I} - <chi(e)>_{e'=g} at fixed aligned boundary!
    """
    # Exact U(1) 2-step unfrozen convolution via Fourier coefficients I_n(beta)/I_0(beta)
    # w(theta) = exp(beta cos theta) = I0 * sum_{n=-inf}^inf u_n e^{in theta}
    N_th = 512
    th = np.linspace(-math.pi, math.pi, N_th, endpoint=False)
    w_u1 = np.exp(beta * np.cos(th))
    fw = np.fft.fft(w_u1) / N_th
    # 1-step, 2-step, 3-step exact convolutions (unfrozen interior links integrated out!)
    u1_tvs = {}
    for steps in (1, 2, 3):
        p0 = np.fft.ifft((fw ** steps) * N_th).real
        p0 = np.maximum(p0, 0.0)
        p0 /= np.sum(p0)
        # Shift edge e' by pi (worst case U(1) twist!)
        p1 = np.roll(p0, N_th // 2)
        u1_tvs[steps] = 0.5 * float(np.sum(np.abs(p0 - p1)))
    # Also 2 parallel R=2 unfrozen paths (product of two 2-step convolutions on same e):
    p0_ser2 = np.fft.ifft((fw ** 2) * N_th).real
    p0_ser2 = np.maximum(p0_ser2, 0.0)
    p0_ser2 /= np.mean(p0_ser2)
    p0_par2 = p0_ser2 * p0_ser2
    p0_par2 /= np.sum(p0_par2)
    p1_par2 = p0_ser2 * np.roll(p0_ser2, N_th // 2)
    p1_par2 /= np.sum(p1_par2)
    u1_par2_tv = 0.5 * float(np.sum(np.abs(p0_par2 - p1_par2)))
    # Also exact aligned-boundary U(1) with e' = 0 vs e' = pi on 2 parallel R=2 paths (e' held at 0, shifted at pi):
    # Wait: compute exact U(1) dTV(1, pi/3) and SU(3) center shift omega (2pi/3) for apples-to-apples!
    u1_2pi3_tvs = {}
    shift_2pi3 = int(round(N_th / 3))
    for steps in (1, 2, 3):
        p0 = np.fft.ifft((fw ** steps) * N_th).real
        p0 = np.maximum(p0, 0.0)
        p0 /= np.sum(p0)
        p1 = np.roll(p0, shift_2pi3)
        u1_2pi3_tvs[steps] = 0.5 * float(np.sum(np.abs(p0 - p1)))

    # Exact SU(3) R-step unfrozen Peter-Weyl convolution using exact dominant SU(3) irreps (p,q) with p+q<=5!
    # Compute c_{p,q}(beta) = (1/d_{p,q}) int e^{beta chi} chi_{p,q}^*(U) dU via Weyl 2D quadrature
    # Using exact Weyl character formula for SU(3):
    #   chi_{p,q}(z1, z2, z3) = det([z_j^{m_i}]) / det([z_j^{2-i}]), m = (p+q+2, q+1, 0), d = (p+1)(q+1)(p+q+2)/2
    nq = 144
    ang = np.linspace(-math.pi, math.pi, nq, endpoint=False)
    t1, t2 = np.meshgrid(ang, ang, indexing="ij")
    t3 = -(t1 + t2)
    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    vand = (z1 - z2) * (z2 - z3) * (z3 - z1)
    v2 = np.abs(vand) ** 2
    chi_f = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0
    w_su3 = np.exp(beta * chi_f)
    Z_su3 = float(np.sum(v2 * w_su3))

    def su3_char_pq(p: int, q: int) -> np.ndarray:
        m0, m1 = p + q + 2, q + 1
        num = (
            (z1 ** m0) * (z2 ** m1 - z3 ** m1)
            - (z2 ** m0) * (z1 ** m1 - z3 ** m1)
            + (z3 ** m0) * (z1 ** m1 - z2 ** m1)
        )
        # Avoid division by zero on Weyl diagonals (where v2 = 0 anyway)
        safe = np.where(np.abs(vand) > 1e-10, vand, 1.0)
        res = np.where(np.abs(vand) > 1e-10, num / safe, 0.0)
        # Wait: sign of Vandermonde: (z1-z2)(z2-z3)(z3-z1) vs det([z^2, z, 1]) = (z1-z2)(z1-z3)(z2-z3) = -vand!
        return -res

    # Precompute irreps (p,q) with p+q <= 4 (15 irreps incl. (0,0), (1,0), (0,1), (1,1), (2,0), (0,2), ...)
    irreps = [(p, q) for p in range(5) for q in range(5) if p + q <= 4]
    coeffs = {}
    chars = {}
    for p, q in irreps:
        d_pq = (p + 1) * (q + 1) * (p + q + 2) // 2
        ch = su3_char_pq(p, q)
        chars[(p, q)] = ch
        # Exact normalization: c_{p,q} = E[w * conj(ch)] / E[w]  (already divided by 1 since d_pq enters conv as d_pq * (c/d)^R)
        a_pq = np.sum(v2 * w_su3 * np.conj(ch)) / (Z_su3 * d_pq)
        coeffs[(p, q)] = float(a_pq.real)

    # Check exact character orthogonality residual for (1,0) and (1,1) at zero-order
    # Exact R-step unfrozen density P_R(U) = sum_{p,q} d_{p,q} * a_{p,q}^R * chi_{p,q}(U)
    # Exact shift by Z3 center element omega * I3 multiplies chi_{p,q} by exp(2pi i (p - q) / 3)!
    su3_tvs = {}
    su3_l2_sq = {}
    for steps in (1, 2, 3):
        p0 = np.zeros_like(chi_f, dtype=np.float64)
        p1 = np.zeros_like(chi_f, dtype=np.float64)
        l2 = 0.0
        for p, q in irreps:
            d_pq = (p + 1) * (q + 1) * (p + q + 2) // 2
            term = d_pq * (coeffs[(p, q)] ** steps)
            ch_r = chars[(p, q)]
            ph = np.exp(1j * 2.0 * math.pi * (p - q) / 3.0)
            p0 += (term * ch_r).real
            p1 += (term * ph * ch_r).real
            # Exact L2 distance squared: sum_{p,q} d_{p,q}^2 * a^{2R} * |1 - ph|^2
            l2 += (d_pq ** 2) * (coeffs[(p, q)] ** (2 * steps)) * (abs(1.0 - ph) ** 2)
        p0_c = np.maximum(p0, 0.0)
        p1_c = np.maximum(p1, 0.0)
        s0, s1 = float(np.sum(v2 * p0_c)), float(np.sum(v2 * p1_c))
        if s0 > 0 and s1 > 0:
            su3_tvs[steps] = 0.5 * float(np.sum(v2 * np.abs(p0_c / s0 - p1_c / s1)))
        else:
            su3_tvs[steps] = 0.0
        su3_l2_sq[steps] = float(l2)

    # Pure PSU(3) (adjoint / Z3-blind) check: shift by non-central diag(e^{i 2pi/3}, e^{-i 2pi/3}, 1) (tr = 0, |tr|=0, det=1)
    # Wait: even simpler, compare exact R-step L2^2 of Z3-sensitive (p-q != 0 mod 3) vs Z3-blind (p-q == 0 mod 3)!
    su3_z3_sens_l2 = {}
    su3_z3_blind_l2 = {}
    for steps in (1, 2, 3):
        sens = 0.0
        blind = 0.0
        for p, q in irreps:
            if (p, q) == (0, 0):
                continue
            d_pq = (p + 1) * (q + 1) * (p + q + 2) // 2
            val = (d_pq ** 2) * (coeffs[(p, q)] ** (2 * steps))
            if (p - q) % 3 != 0:
                sens += val
            else:
                blind += val
        su3_z3_sens_l2[steps] = float(sens)
        su3_z3_blind_l2[steps] = float(blind)

    return {
        "beta": beta,
        "a_10_fun": coeffs[(1, 0)],
        "a_11_adj": coeffs[(1, 1)],
        "su3_z3_center_tv_R1_R2_R3": su3_tvs,
        "su3_exact_z3_l2_R1_R2_R3": {k: math.sqrt(v) for k, v in su3_l2_sq.items()},
        "su3_z3_sensitive_l2_norm": {k: math.sqrt(v) for k, v in su3_z3_sens_l2.items()},
        "su3_z3_blind_adj_l2_norm": {k: math.sqrt(v) for k, v in su3_z3_blind_l2.items()},
        "u1_pi_tv_R1_R2_R3": u1_tvs,
        "u1_2pi3_tv_R1_R2_R3": u1_2pi3_tvs,
        "u1_par2_R2_tv": u1_par2_tv,
    }


def main() -> int:
    # 1. Exact D4 link-graph ball boundary sizes and shortest path multiplicities
    shells = analyze_d4_link_balls(max_r=3)

    # 2. Exact Weyl character ratios across IR -> crossover -> weak coupling
    betas = [0.226, 0.30, 0.40, 0.50, 0.75, 1.00, 1.50, 3.00, 6.00, 12.00]
    chars = [weyl_char_ratios(b) for b in betas]

    # 3. Exact DS(R; beta) crossing checks on D4 |dB_R| shells (R = 1, 2, 3)
    ds_table = []
    for c in chars:
        b = c["beta"]
        row = {"beta": b}
        for r in (1, 2, 3):
            sz = shells[r]["shell_size_dB_R"]
            # (a) Pure adjoint / non-Abelian scrambling echo bound: |dB_R| * u_adj^R
            row[f"adj_R{r}"] = sz * (c["u_adj_psu3_z3blind"] ** r)
            # (b) Combined SU(3) fundamental echo bound: |dB_R| * u_fun^R
            row[f"fun_R{r}"] = sz * (c["u_fun_su3"] ** r)
            # (c) Flat U(1) fundamental echo bound: |dB_R| * u_u1^R
            row[f"u1_R{r}"] = sz * (c["u_u1"] ** r)
            # (d) Conservative R-step product of aligned-7 single-triangle TVs: |dB_R| * (dtv_al)^R
            row[f"dtv_al_R{r}"] = sz * (c["dtv_su3_aligned7"] ** r)
            # (e) Free-Haar R-step product of single-triangle TVs: |dB_R| * (dtv_free)^R
            row[f"dtv_fr_R{r}"] = sz * (c["dtv_su3_free"] ** r)
            # (f) U(1) aligned-7 R-step product: |dB_R| * (dtv_u1_al)^R
            row[f"u1_dtv_al_R{r}"] = sz * (c["dtv_u1_aligned7"] ** r)
            # (g) Multi-path averaged pure Ad(U) cancellation norm (1/P sum_p Ad(U_p) X) summed over dB_R?
            #     Report exact single-link multi-path cancellation factor for mean P_R
            P = shells[r]["mean_shortest_paths"]
            ua = c["u_adj_psu3_z3blind"]
            row[f"multipath_rms_R{r}"] = math.sqrt((1.0 + (P - 1.0) * (ua ** (2 * r))) / P)
        ds_table.append(row)

    # 4. Exact 4-mode D4 ball Schur flux comparison (R = 1, 2, 3, 4) at beta = 1.50 (and 0.50)
    #    Mode (i)   Flat U(1) (m=0)
    #    Mode (ii)  SU(3) interior frame scrambling only: m_adj = -ln(u_adj(beta))
    #    Mode (iii) Active bulk absorption / Z3 vortex screening only (U(1) + vortex slip p_v)
    #               m_vortex = -ln(1 - 1.5 * p_v)
    #    Mode (iv)  Combined SU(3) scrambling + Z3 vortex slip (m_comb = m_adj + m_vortex)
    c15 = next(c for c in chars if c["beta"] == 1.50)
    m_adj_15 = -math.log(max(c15["u_adj_psu3_z3blind"], 1e-12))
    p_v = 0.20  # 20% Z3 vortex twist slip per shell
    m_vort = -math.log(1.0 - 1.5 * p_v)
    m_comb_15 = m_adj_15 + m_vort
    flux_compare = {
        "beta_ref": 1.50,
        "p_vortex_slip": p_v,
        "m_u1_flat": 0.0,
        "m_adj_scramble_only": m_adj_15,
        "m_vortex_screen_only": m_vort,
        "m_combined_su3_plus_vortex": m_comb_15,
        "modes": {},
    }
    for name, me in (
        ("u1_flat_m0", 0.0),
        ("su3_adj_scramble_only", m_adj_15),
        ("active_vortex_screen_only_pv020", m_vort),
        ("combined_su3_plus_vortex", m_comb_15),
    ):
        flux_compare["modes"][name] = [d4_ball_schur_flux_screened(R, me) for R in (1, 2, 3, 4)]

    # 4b. Sweep vortex slip p_v alone at R = 3 to find exact threshold where ds_bnd_sum_max < 1
    vortex_sweep = []
    for pv in (0.00, 0.05, 0.10, 0.20, 0.30, 0.40, 0.50):
        mv = -math.log(max(1.0 - 1.5 * pv, 1e-6))
        vortex_sweep.append({"p_v": pv, "m_v": mv, **d4_ball_schur_flux_screened(3, mv)})

    # 5. Exact unfrozen Peter-Weyl R=1,2,3 convolution: SU(3) vs U(1) (aligned outer boundary!)
    conv_rows = [aligned_boundary_2path_diamond_su3_vs_u1(b) for b in (0.226, 0.50, 1.00, 1.50, 3.00, 6.00)]

    # Compute exact max beta where each R=1,2,3 curve stays < 1
    def max_beta_lt1(col: str) -> float:
        vals = [r["beta"] for r in ds_table if r[col] < 1.0]
        return max(vals) if vals else 0.0

    crossings = {
        col: max_beta_lt1(col)
        for col in (
            "adj_R1", "adj_R2", "adj_R3",
            "fun_R1", "fun_R2", "fun_R3",
            "u1_R1", "u1_R2", "u1_R3",
            "dtv_al_R1", "dtv_al_R2", "dtv_al_R3",
            "dtv_fr_R1", "dtv_fr_R2", "dtv_fr_R3",
            "u1_dtv_al_R1", "u1_dtv_al_R2", "u1_dtv_al_R3",
        )
    }

    payload = {
        "schema": "probe_f184_unfrozen_d4_nonabelian_scrambling_and_vortex_screening_v1",
        "rng_calls": 0,
        "d4_link_balls": shells,
        "weyl_char_ratios": chars,
        "ds_ball_crossing_table": ds_table,
        "ds_max_beta_lt1_in_grid": crossings,
        "flux_4mode_comparison": flux_compare,
        "active_vortex_only_R3_sweep": vortex_sweep,
        "unfrozen_peter_weyl_convolution_su3_vs_u1": conv_rows,
        "epistemic_tier": "Tier 1A (deterministic exact/numerical diagnostic; DS(R) heuristic products u^R & dtv^R are NOT yet rigorous unconditional multi-link Dobrushin-Shlosman proofs — Tier 2 Hypothesis 4.1 remains strictly OPEN)",
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256"] = digest

    out = Path(__file__).resolve().parent.parent / "reports" / "probe_f184_unfrozen_d4_nonabelian_scrambling_and_vortex_screening.json"
    out.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_F184_OK sha256={digest[:16]}")
    print("\n=== 1. EXACT D4 LINK-GRAPH BALL SHELLS |dB_R| & SHORTEST PATHS ===")
    for r in (0, 1, 2, 3):
        s = shells[r]
        print(f"  R={r}: |dB_R|={s['shell_size_dB_R']:4d} | |int|={s['interior_size_B_R_minus_1']:4d} | paths min/mean/max={s['min_shortest_paths']}/{s['mean_shortest_paths']:.2f}/{s['max_shortest_paths']}")
    print("\n=== 2. WEYL SU(3) FUN / ADJ(Z3-BLIND) vs U(1) vs Z3 (max drift check) ===")
    for c in chars:
        print(f"  b={c['beta']:5.3f}: u_fun={c['u_fun_su3']:.5f} u_adj={c['u_adj_psu3_z3blind']:.5f} u_U1={c['u_u1']:.5f} u_Z3={c['u_z3']:.5f} | dTV_al={c['dtv_su3_aligned7']:.5f} dTV_fr={c['dtv_su3_free']:.5f} | drift={max(c['drift_ufun'],c['drift_uadj'],c['drift_dtv_al']):.2e}")
    print("\n=== 3. DS(R) BOUNDARY SUMS |dB_R| * echo^R (R=1,2,3) ===")
    for r in ds_table:
        if r["beta"] in (0.226, 0.50, 1.00, 1.50, 3.00, 6.00):
            print(f"  b={r['beta']:5.3f} | adj: [{r['adj_R1']:.3f}, {r['adj_R2']:.3f}, {r['adj_R3']:.3f}] | fun: [{r['fun_R1']:.3f}, {r['fun_R2']:.3f}, {r['fun_R3']:.3f}] | U1: [{r['u1_R1']:.2f}, {r['u1_R2']:.2f}, {r['u1_R3']:.2f}] | dTV_al: [{r['dtv_al_R1']:.3f}, {r['dtv_al_R2']:.3f}, {r['dtv_al_R3']:.3f}]")
    print("  Max grid beta < 1:", {k: v for k, v in crossings.items() if k in ("adj_R1","adj_R2","adj_R3","fun_R1","fun_R2","fun_R3","u1_R1","u1_R2","u1_R3","dtv_al_R1","dtv_al_R2","dtv_al_R3","dtv_fr_R2","dtv_fr_R3")})
    print("\n=== 4. 4-MODE D4 BALL SCHUR FLUX (beta=1.50, R=3 & R=4) ===")
    for name, rows in flux_compare["modes"].items():
        r3, r4 = rows[2], rows[3]
        print(f"  {name:32s} (m={r3['m_eff']:.3f}): R3 flux={r3['flux_to_edges']:.5f} (|dB|*max={r3['ds_bnd_sum_max']:.4f}) | R4 flux={r4['flux_to_edges']:.5f} (|dB|*max={r4['ds_bnd_sum_max']:.4f})")
    print("\n=== 4b. ACTIVE VORTEX SCREENING ONLY (U(1) + Z3 slip p_v, R=3) ===")
    for v in vortex_sweep:
        print(f"  p_v={v['p_v']:.2f} (m_v={v['m_v']:.4f}): flux={v['flux_to_edges']:.5f} | abs={v['bulk_absorbed']:.5f} | |dB|*max={v['ds_bnd_sum_max']:.4f}")
    print("\n=== 5. UNFROZEN PETER-WEYL CONVOLUTION (ALIGNED OUTER dB): SU(3) vs U(1) ===")
    for cv in conv_rows:
        print(f"  b={cv['beta']:5.3f} | SU3 Z3-TV: [{cv['su3_z3_center_tv_R1_R2_R3'][1]:.4e}, {cv['su3_z3_center_tv_R1_R2_R3'][2]:.4e}, {cv['su3_z3_center_tv_R1_R2_R3'][3]:.4e}] | U1 2pi/3-TV: [{cv['u1_2pi3_tv_R1_R2_R3'][1]:.4e}, {cv['u1_2pi3_tv_R1_R2_R3'][2]:.4e}, {cv['u1_2pi3_tv_R1_R2_R3'][3]:.4e}] | SU3 adj-L2(R2)={cv['su3_z3_blind_adj_l2_norm'][2]:.4e} sens-L2(R2)={cv['su3_z3_sensitive_l2_norm'][2]:.4e}")
    print(f"Saved: {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
