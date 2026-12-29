#!/usr/bin/env python3
r"""
Zero-RNG Deterministic Probe F183:
Quantitatively tests the user's insight:
  "First of all nothing freezes in game just the observational shift happen relative
   to the observer location. So all the relative frames not absorb rather sent minute
   echoes to the edges for processing."

Three exact zero-trust 0-RNG experiments on 4D D4:
  1. Bulk-to-Edge Schur Complement Flux Conservation (S_edge = H_bb - B^T A^-1 B):
     Tests m = 0 (pure non-absorbing frames sending minute echoes to edges dB_R) vs m > 0
     (bulk-attenuating frames) on D4 balls B_R for R = 1, 2, 3, 4.
     Verifies the exact identity flux_to_edges + bulk_absorbed == 1.0 to < 1e-13:
       - If NO frame absorbs anything (m = 0), Gauss's law forces flux_to_edges == 1.0
         and |dB_R| * max_edge_echo stays O(1) at EVERY radius R (massless photon law!).
       - Mass gap requires exponential attenuation of boundary-to-center echo:
         flux_to_edges -> 0 and |dB_R| * max_edge_echo < 1 past finite R*(m).
  2. Observer-Shift Periodic Torus Wraparound Echo (Exact D4 FFT on L = 8, 12, 16):
     Compares absorbing edge processing (open B_R) vs periodic torus (T^4, where echoes
     wrap around to hit the shifted observer again).
  3. Non-Abelian SU(3) vs Abelian U(1) Compact-Curvature Echo Attenuation +
     Unfrozen-Interior Block Dobrushin-Shlosman Check on a 4D D4 Z3 cell:
     - Exact Weyl quadrature (144x144 vs 192x192) comparing single-step character echo
       u_{SU(3)}(beta) vs u_{U(1)}(beta) across beta in {0.226, 0.5, 1.0, 1.5, 3.0, 6.0}.
     - Exact 2-unit unfrozen interior block vs 1-unit frozen Dobrushin-Shlosman boundary
       influence ratio on a coupled 4-unit Z3 tetrahedral patch (0 RNG).

Strictly 0 RNG. Writes SHA-256 signed JSON report to:
  reports/probe_f183_observer_shift_boundary_echo_schur_flux.json

Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import hashlib
import json
import math
from itertools import product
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


def d4_ball_schur_flux(R: int, m: float) -> dict:
    def d4_dist(x: tuple[int, int, int, int]) -> int:
        a = [abs(v) for v in x]
        return max(max(a), sum(a) // 2)

    interior = []
    boundary = []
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

    int_idx = {x: i for i, x in enumerate(interior)}
    bnd_idx = {x: i for i, x in enumerate(boundary)}
    n_int, n_bnd = len(interior), len(boundary)
    # Normalization: sum_{24 roots} r_mu r_nu = 12 delta_{mu,nu} => (1/2) sum (r.k)^2 = 6 |k|^2
    m2_lat = 6.0 * m * m
    A = lil_matrix((n_int, n_int), dtype=np.float64)
    B = lil_matrix((n_int, n_bnd), dtype=np.float64)
    for i, x in enumerate(interior):
        A[i, i] = 24.0 + m2_lat
        for r in ROOTS_D4:
            y = (x[0] + r[0], x[1] + r[1], x[2] + r[2], x[3] + r[3])
            if y in int_idx:
                A[i, int_idx[y]] -= 1.0
            elif y in bnd_idx:
                B[i, bnd_idx[y]] -= 1.0

    e0 = np.zeros(n_int, dtype=np.float64)
    e0[int_idx[(0, 0, 0, 0)]] = 1.0
    g = spsolve(A.tocsc(), e0)
    f_edge = -(B.T @ g)
    total_flux = float(np.sum(f_edge))
    bulk_abs = float(m2_lat * np.sum(g))
    max_echo = float(np.max(f_edge))
    err = abs(total_flux + bulk_abs - 1.0)
    assert err < 1e-12, f"Conservation failed: {err}"
    return {
        "R": R, "m": m, "n_int": n_int, "n_bnd": n_bnd,
        "flux_to_edges": total_flux,
        "bulk_absorbed": bulk_abs,
        "conservation_err": err,
        "max_single_edge_echo": max_echo,
        "n_bnd_times_max_echo": float(n_bnd * max_echo),
        "g_origin": float(g[int_idx[(0, 0, 0, 0)]]),
    }


def d4_torus_wraparound_echo(L: int, m: float) -> dict:
    """
    Exact FFT Green's function on periodic Z^4 sublattice restricted to even-parity D4
    (or equivalently via D4 dual-lattice Fourier modes on (Fin L)^4 with exact 24-root symbol).
    """
    k_1d = 2.0 * math.pi * np.arange(L, dtype=np.float64) / L
    k0, k1, k2, k3 = np.meshgrid(k_1d, k_1d, k_1d, k_1d, indexing="ij")
    # Exact symbol of -Delta_D4: sum_{12 pos roots} 2*(1 - cos(r . k))
    lam = np.zeros_like(k0)
    for r in ROOTS_D4[:12]:
        dot = r[0] * k0 + r[1] * k1 + r[2] * k2 + r[3] * k3
        lam += 2.0 * (1.0 - np.cos(dot))
    # D4 zero-modes on (Z/LZ)^4 are k=(0,0,0,0) AND k=(pi,pi,pi,pi) (since all D4 roots have even sum!)
    denom = lam + 6.0 * m * m
    inv_sym = np.zeros_like(denom)
    mask = denom > 1e-12
    inv_sym[mask] = 1.0 / denom[mask]
    # Factor 2 projects onto even-parity D4 sites inside (Z/LZ)^4
    G = 2.0 * np.fft.ifftn(inv_sym).real
    # Nearest neighbor (1,1,0,0) and antipodal (L/2, L/2, 0, 0)
    g_0 = float(G[0, 0, 0, 0])
    g_nn = float(G[1, 1, 0, 0])
    g_anti = float(G[L // 2, L // 2, 0, 0])
    # Wraparound excess relative to continuum m=0 1/(4 pi^2 r^2) scaling: report raw ratios
    return {
        "L": L, "m": m,
        "g_origin": g_0,
        "g_nn_1100": g_nn,
        "g_antipodal": g_anti,
        "ratio_anti_over_nn": float(g_anti / g_nn) if abs(g_nn) > 0 else 0.0,
    }


def su3_vs_u1_echo(beta: float) -> dict:
    # Exact SU(3) fundamental ratio u3(beta) = E[exp(beta * sunChar) * sunChar] / E[exp(beta * sunChar)]
    def weyl(nq: int) -> float:
        th = np.linspace(-math.pi, math.pi, nq, endpoint=False)
        t1, t2 = np.meshgrid(th, th, indexing="ij")
        t3 = -(t1 + t2)
        z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
        v2 = (np.abs(z1 - z2) * np.abs(z2 - z3) * np.abs(z3 - z1)) ** 2
        chi = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0
        w = v2 * np.exp(beta * chi)
        return float(np.sum(w * chi) / np.sum(w))

    u3_144 = weyl(144)
    u3_192 = weyl(192)
    # Exact U(1) fundamental ratio for S = beta*(1 - cos theta): u1(beta) = I_1(beta) / I_0(beta)
    u1 = float(bessel_i(1, beta) / bessel_i(0, beta))
    # Exact Z3 ratio for S = beta*(1 - cos(2pi k/3)):
    wb = [math.exp(beta * math.cos(2.0 * math.pi * g / 3.0)) for g in range(3)]
    uz3 = sum(wb[g] * math.cos(2.0 * math.pi * g / 3.0) for g in range(3)) / sum(wb)
    return {
        "beta": beta,
        "u3_su3": u3_192,
        "u3_weyl_drift": abs(u3_192 - u3_144),
        "u1_abelian": u1,
        "u_z3_center": uz3,
        "su3_to_u1_ratio": float(u3_192 / u1) if u1 > 0 else 0.0,
    }


def unfrozen_patch_vs_frozen_single_unit_tv(beta: float) -> dict:
    """
    Exact 0-RNG Dobrushin-Shlosman boundary-to-center TV influence comparison on a 5-spin Z3 patch:
      center node 0 coupled to 2 inner shell nodes (1, 2), which couple to 2 edge nodes (3, 4)
      (a triangle-like diamond with couplings (0,1),(0,2),(1,2),(1,3),(2,4),(1,4),(2,3)).
      Compares:
        - Frozen-interior (single-node R=0 Dobrushin): vary node 1 while freezing node 2, measure TV on node 0.
        - Unfrozen-interior (observer frame B_1 = {0,1,2} moves together, edges {3,4} fixed):
          vary edge node 3 while letting {0,1,2} equilibrate together (NOTHING FREEZES inside B_1!),
          measure TV on center node 0, and compute DS sum = 2 * sup d_TV(edge 3 -> center 0)!
    """
    def tv_dist(p: np.ndarray, q: np.ndarray) -> float:
        return 0.5 * float(np.sum(np.abs(p - q)))

    # 1. Frozen R=0 single-node influence c_{0<-1} (node 2 frozen to all possible vals, take sup over n2, n1, n1')
    sup_r0 = 0.0
    for n2 in range(3):
        dists = []
        for n1 in range(3):
            w = np.array([
                math.exp(beta * (math.cos(2 * math.pi * (n0 - n1) / 3.0) + math.cos(2 * math.pi * (n0 - n2) / 3.0)))
                for n0 in range(3)
            ])
            dists.append(w / w.sum())
        for a in range(3):
            for b in range(a + 1, 3):
                sup_r0 = max(sup_r0, tv_dist(dists[a], dists[b]))
    # Total R=0 Dobrushin row sum on 2 neighbors:
    ds_r0 = 2.0 * sup_r0

    # 2. Unfrozen B_1 = {0, 1, 2} boundary-to-center influence c_{0<-3} (edges = {3, 4})
    # Nothing inside B_1 freezes: marginalize (n1, n2) jointly!
    sup_r1 = 0.0
    for n4 in range(3):
        dists = []
        for n3 in range(3):
            p0 = np.zeros(3, dtype=np.float64)
            for n0, n1, n2 in product(range(3), repeat=3):
                e = (
                    math.cos(2 * math.pi * (n0 - n1) / 3.0)
                    + math.cos(2 * math.pi * (n0 - n2) / 3.0)
                    + math.cos(2 * math.pi * (n1 - n2) / 3.0)
                    + math.cos(2 * math.pi * (n1 - n3) / 3.0)
                    + math.cos(2 * math.pi * (n2 - n3) / 3.0)
                    + math.cos(2 * math.pi * (n1 - n4) / 3.0)
                    + math.cos(2 * math.pi * (n2 - n4) / 3.0)
                )
                p0[n0] += math.exp(beta * e)
            dists.append(p0 / p0.sum())
        for a in range(3):
            for b in range(a + 1, 3):
                sup_r1 = max(sup_r1, tv_dist(dists[a], dists[b]))
    # Total R=1 DS boundary sum on 2 edges {3, 4}:
    ds_r1 = 2.0 * sup_r1

    return {
        "beta": beta,
        "frozen_r0_single_tv": sup_r0,
        "frozen_r0_sum_2": ds_r0,
        "unfrozen_r1_edge_to_center_tv": sup_r1,
        "unfrozen_r1_sum_2": ds_r1,
        "ds_contraction_gain_ratio": float(ds_r1 / ds_r0) if ds_r0 > 0 else 0.0,
    }


def main() -> int:
    flux_rows = []
    for m in (0.0, 0.25, 0.50, 1.00):
        for R in (1, 2, 3, 4):
            flux_rows.append(d4_ball_schur_flux(R, m))

    torus_rows = []
    for m in (0.0, 0.50, 1.00):
        for L in (8, 12, 16):
            torus_rows.append(d4_torus_wraparound_echo(L, m))

    echo_rows = [su3_vs_u1_echo(b) for b in (0.226, 0.50, 1.00, 1.50, 3.00, 6.00)]
    ds_rows = [unfrozen_patch_vs_frozen_single_unit_tv(b) for b in (0.226, 0.35, 0.50, 0.75, 1.00, 1.50)]

    payload = {
        "schema": "probe_f183_observer_shift_boundary_echo_schur_flux_v1",
        "rng_calls": 0,
        "test1_d4_ball_schur_flux": flux_rows,
        "test2_d4_torus_wraparound_echo": torus_rows,
        "test3_su3_vs_u1_single_step_echo": echo_rows,
        "test4_unfrozen_patch_vs_frozen_single_unit_ds": ds_rows,
        "epistemic_tier": "Tier 1A (deterministic finite/exact diagnostic; Tier 2 Hypothesis 4.1 & [0.2260, beta_max] remain strictly OPEN)",
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256"] = digest

    out = Path(__file__).resolve().parent.parent / "reports" / "probe_f183_observer_shift_boundary_echo_schur_flux.json"
    out.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_F183_OK sha256={digest[:16]}")
    print("\n=== TEST 1: 4D D4 BULK-TO-EDGE SCHUR FLUX (flux_to_edges + bulk_absorbed = 1.0) ===")
    for r in flux_rows:
        if r["R"] in (1, 3, 4):
            print(f"  m={r['m']:.2f} R={r['R']}: |int|={r['n_int']:4d} |bnd|={r['n_bnd']:4d} | flux={r['flux_to_edges']:.6f} | abs={r['bulk_absorbed']:.6f} | |bnd|*max={r['n_bnd_times_max_echo']:.4f}")
    print("\n=== TEST 2: 4D D4 PERIODIC TORUS WRAPAROUND ECHO (g_anti / g_nn) ===")
    for r in torus_rows:
        print(f"  m={r['m']:.2f} L={r['L']:2d}: g0={r['g_origin']:.6f} g_nn={r['g_nn_1100']:.6e} g_anti={r['g_antipodal']:.6e} ratio={r['ratio_anti_over_nn']:.4e}")
    print("\n=== TEST 3: SU(3) vs U(1) vs Z3 SINGLE-STEP ECHO (Weyl drift <= max) ===")
    for r in echo_rows:
        print(f"  beta={r['beta']:5.3f}: SU(3)={r['u3_su3']:.6f} (drift={r['u3_weyl_drift']:.2e}) | U(1)={r['u1_abelian']:.6f} | Z3={r['u_z3_center']:.6f} | SU3/U1={r['su3_to_u1_ratio']:.4f}")
    print("\n=== TEST 4: UNFROZEN INTERIOR B_1 VS FROZEN SINGLE-UNIT R=0 DOBRUSHIN-SHLOSMAN (Z3 5-node) ===")
    for r in ds_rows:
        print(f"  beta={r['beta']:5.3f}: R0_sum={r['frozen_r0_sum_2']:.4f} | R1_unfrozen_sum={r['unfrozen_r1_sum_2']:.4f} | gain={r['ds_contraction_gain_ratio']:.4f}")
    print(f"Saved: {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
