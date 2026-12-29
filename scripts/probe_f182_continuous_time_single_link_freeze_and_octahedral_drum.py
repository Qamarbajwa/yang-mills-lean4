#!/usr/bin/env python3
r"""
Zero-RNG Deterministic Probe for Milestone F182:
Formalizes the user's two physical/game-engine insights directly on the 4D D4 SU(3) Wilson lattice:
  - Insight 1 (Per-Instant, Per-Unit Interactive Rendering):
      Unvisited 4D space acts as unrendered information (Z_away/Z_away = 1, <U> = 0);
      minimal 1-tick propagating causal worldtube T0(t=0) -> T1(t=1) is a 6-hinge octahedral drum
      (3-hinge pinches collapse into dead 4-face tetrahedra with empty boundary).
  - Insight 2 (Continuous Internal Time t + Freeze-All-Other-Units Per Instant):
      Holding all other links e' != e frozen while updating only active link e in continuous time:
        (a) Eliminates simultaneous >=2-unit sideways splash as O(dt^2) -> 0 (total splash O(T*dt) -> 0),
        (b) Gives exact Lie-Trotter freeze-others error O(dt^2) per instant on a 3^4 = 81-state coupled system,
        (c) Gives strictly positive single-link frozen-environment Holley-Stroock variance floor
            Var_{gamma_e}(h) >= exp(-12*beta) * Var_Haar(h) for ALL finite beta in [0, inf)
            (using -1/2 <= sunChar 3 U <= 1, osc = 3/2, 8 geometric triangles/link => max delta S = 12*beta).

Strictly 0 RNG. Writes SHA-256 signed JSON report to:
  reports/probe_f182_continuous_time_single_link_freeze_and_octahedral_drum.json

Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import hashlib
import json
import math
from collections import Counter
from itertools import product
from pathlib import Path

import numpy as np
from scipy.linalg import expm


# Canonical 24 D4 root vectors (0..11 positive, 12..23 negative) matching F162 rootD4
ROOTS_D4: list[tuple[int, int, int, int]] = [
    (1, -1, 0, 0), (1, 1, 0, 0), (1, 0, -1, 0), (1, 0, 1, 0), (1, 0, 0, -1), (1, 0, 0, 1),
    (0, 1, -1, 0), (0, 1, 1, 0), (0, 1, 0, -1), (0, 1, 0, 1), (0, 0, 1, -1), (0, 0, 1, 1),
    (-1, 1, 0, 0), (-1, -1, 0, 0), (-1, 0, 1, 0), (-1, 0, -1, 0), (-1, 0, 0, 1), (-1, 0, 0, -1),
    (0, -1, 1, 0), (0, -1, -1, 0), (0, -1, 0, 1), (0, -1, 0, -1), (0, 0, -1, 1), (0, 0, -1, -1),
]
ROOT_SET = set(ROOTS_D4)
ROOT_IDX = {r: i for i, r in enumerate(ROOTS_D4)}


def vadd(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2], a[3] + b[3])


def vsub(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2], a[3] - b[3])


def is_d4_edge(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> bool:
    return vsub(b, a) in ROOT_SET


def analyze_d4_worldtubes() -> dict:
    origin = (0, 0, 0, 0)
    # 1. Exact 96 geometric triangles touching the origin (96 / 3 = 32 unique triangles per site!)
    geom_tris_origin: set[frozenset[tuple[int, int, int, int]]] = set()
    for i in range(24):
        for j in range(i + 1, 24):
            if vsub(ROOTS_D4[j], ROOTS_D4[i]) in ROOT_SET:
                geom_tris_origin.add(frozenset((origin, ROOTS_D4[i], ROOTS_D4[j])))
    assert len(geom_tris_origin) == 96

    spatial_tris = [t for t in geom_tris_origin if len({v[0] for v in t}) == 1]
    temporal_tris = [t for t in geom_tris_origin if len({v[0] for v in t}) > 1]
    assert len(spatial_tris) == 24 and len(temporal_tris) == 72

    # Single-link incidence check: 8 geometric triangles = 24 raw (x, t) hits
    e0 = ROOTS_D4[0]
    link_tris = [t for t in geom_tris_origin if e0 in t]
    assert len(link_tris) == 8

    # 2. Pick a canonical spatial triangle T0 in t = 0: origin, (0,1,-1,0), (0,1,0,-1)
    T0 = (origin, (0, 1, -1, 0), (0, 1, 0, -1))
    assert is_d4_edge(T0[0], T0[1]) and is_d4_edge(T0[1], T0[2]) and is_d4_edge(T0[2], T0[0])

    # Common neighbors at t = 1 of pairs / triples of T0
    # 2a. Closed tetrahedra sharing T0 with a single apex v at t = 1
    apices_t1 = [
        vadd(origin, r) for r in ROOTS_D4 if r[0] == 1
        and is_d4_edge(vadd(origin, r), T0[1]) and is_d4_edge(vadd(origin, r), T0[2])
    ]
    # 2b. Propagating 1-tick octahedral drums between T0 (at t=0) and a spatial triangle T1 (at t=1)
    #     where each vertex of T1 connects to exactly 2 vertices of T0 (forming 6 side faces, 6 hinges)
    t1_neighbors: set[tuple[int, int, int, int]] = set()
    for base in T0:
        for r in ROOTS_D4:
            if r[0] == 1:
                t1_neighbors.add(vadd(base, r))
    # Collect pairs of edges (u, v) in t=1 whose common neighbors in T0 form a side face
    edge_common_T0 = {}
    for w in t1_neighbors:
        nbrs = tuple(sorted(b for b in T0 if is_d4_edge(b, w)))
        if nbrs:
            edge_common_T0[w] = nbrs

    drums_from_T0: set[frozenset[tuple[int, int, int, int]]] = set()
    t1_list = sorted(w for w, nb in edge_common_T0.items() if len(nb) == 2)
    for i in range(len(t1_list)):
        for j in range(i + 1, len(t1_list)):
            for k in range(j + 1, len(t1_list)):
                w0, w1, w2 = t1_list[i], t1_list[j], t1_list[k]
                if not (is_d4_edge(w0, w1) and is_d4_edge(w1, w2) and is_d4_edge(w2, w0)):
                    continue
                # Each of the 3 edges of T0 must appear as the base of exactly one downward triangle (w_a -> edge)
                covered = {edge_common_T0[w0], edge_common_T0[w1], edge_common_T0[w2]}
                if len(covered) != 3:
                    continue
                # Check upward triangles: each edge (w_a, w_b) must share a common vertex in T0
                up_ok = True
                for wa, wb in ((w0, w1), (w1, w2), (w2, w0)):
                    if len(set(edge_common_T0[wa]) & set(edge_common_T0[wb])) != 1:
                        up_ok = False
                        break
                if up_ok:
                    drums_from_T0.add(frozenset((w0, w1, w2)))

    # Also enumerate all minimal closed 3-to-8-face local shapes containing T0 in the 2-slice slab t in {0,1}
    # A closed surface with all faces D4 triangles and every vertex at t=1 having degree>=3
    # Let's check both: (i) tetrahedra (1 apex, 3 side faces), (ii) square pyramids? (no squares in D4),
    # (iii) bipyramids/octahedra (T1 with 3 vertices, 6 side faces, 8 total faces, chi=6-12+8=2)
    # Count ALL 2-slice closed surfaces with T0 as bottom and vertices at t=1 connected to T0:
    # For each edge e of T0, pick a vertex w_e at t=1 connected to both endpoints of e;
    # closing the 3 gaps between w_e1, w_e2, w_e3 (each either merged w_a==w_b or connected by a t=1 edge):
    e_pairs = [
        tuple(sorted((T0[0], T0[1]))),
        tuple(sorted((T0[1], T0[2]))),
        tuple(sorted((T0[0], T0[2]))),
    ]
    cands = [
        sorted(w for w in t1_neighbors if is_d4_edge(w, ep[0]) and is_d4_edge(w, ep[1]))
        for ep in e_pairs
    ]
    local_closed_shapes = []
    seen_shapes = set()
    for w0 in cands[0]:
        for w1 in cands[1]:
            for w2 in cands[2]:
                # Pairs (w0,w1), (w1,w2), (w2,w0) must either coincide or be a D4 edge at t=1
                ok = True
                top_edges = set()
                for wa, wb in ((w0, w1), (w1, w2), (w2, w0)):
                    if wa != wb:
                        if not is_d4_edge(wa, wb):
                            ok = False
                            break
                        top_edges.add(frozenset((wa, wb)))
                if not ok:
                    continue
                uniq_w = {w0, w1, w2}
                key = frozenset(uniq_w)
                # Count side faces + top faces (excluding T0 itself)
                if len(uniq_w) == 1:
                    # Tetrahedron: 3 side faces, 0 top faces (dead pinch, bnd_t1 = empty)
                    n_hinges = 3
                    n_top = 0
                elif len(uniq_w) == 2:
                    # Wait: if w0 == w1 != w2, two edges of T0 meet w0, one meets w2; side faces = 3 + 2 vertical = 5!
                    # Verify Euler characteristic: V = 5, E = 3 (T0) + 1 (w0-w2) + 5 (hinges) = 9, F = 1 (T0) + 5 = 6 => 5-9+6=2
                    hinges = {(b, w) for w in uniq_w for b in T0 if is_d4_edge(b, w)}
                    n_hinges = len(hinges)
                    n_top = 0
                else:
                    # 3 distinct vertices at t=1 forming triangle T1: 6 side faces + 1 top face = 7 (+T0 = 8)
                    hinges = {(b, w) for w in uniq_w for b in T0 if is_d4_edge(b, w)}
                    n_hinges = len(hinges)
                    n_top = 1
                if key not in seen_shapes:
                    seen_shapes.add(key)
                    # Total faces excluding T0: 3 downward + len(top_edges) upward (+ 1 top if distinct 3)
                    n_side_only = 3 + len(top_edges)
                    if len(uniq_w) == 2 and n_hinges == 5:
                        n_side_only = 5
                    local_closed_shapes.append({
                        "n_t1_verts": len(uniq_w),
                        "n_hinges": n_hinges,
                        "n_side_faces_excl_T0": n_side_only,
                        "n_top_faces": n_top,
                    })

    # Also count all spatial triangles T1 in t=+1 with exactly 6 hinges to T0
    # (1 pure antipodal deg2 octahedral drum + 6 apex-sharing [deg2,deg1,deg3] triangles)
    t1_all_sorted = sorted(t1_neighbors)
    all_nh6_t1_tris = 0
    for i in range(len(t1_all_sorted)):
        for j in range(i + 1, len(t1_all_sorted)):
            if not is_d4_edge(t1_all_sorted[i], t1_all_sorted[j]):
                continue
            for k in range(j + 1, len(t1_all_sorted)):
                if is_d4_edge(t1_all_sorted[i], t1_all_sorted[k]) and is_d4_edge(t1_all_sorted[j], t1_all_sorted[k]):
                    nh = sum(is_d4_edge(b, w) for w in (t1_all_sorted[i], t1_all_sorted[j], t1_all_sorted[k]) for b in T0)
                    if nh == 6:
                        all_nh6_t1_tris += 1

    side_face_hist = dict(sorted(Counter(s["n_side_faces_excl_T0"] for s in local_closed_shapes).items()))
    t1_vert_hist = dict(sorted(Counter(s["n_t1_verts"] for s in local_closed_shapes).items()))
    return {
        "geom_tris_touching_origin": len(geom_tris_origin),
        "geom_tris_per_site": len(geom_tris_origin) // 3,
        "spatial_tris_touching_origin": len(spatial_tris),
        "spatial_tris_per_site": len(spatial_tris) // 3,
        "temporal_hinge_tris_touching_origin": len(temporal_tris),
        "temporal_hinge_tris_per_site": len(temporal_tris) // 3,
        "geom_tris_per_link": len(link_tris),
        "raw_tri96_hits_per_link": 3 * len(link_tris),
        "dead_tetra_apices_t1": len(apices_t1),
        "propagating_octahedral_drums_from_T0": len(drums_from_T0),
        "all_nh6_t1_triangles_from_T0": all_nh6_t1_tris,
        "total_2slice_closed_shapes_from_T0": len(local_closed_shapes),
        "side_face_histogram": side_face_hist,
        "t1_vertex_histogram": t1_vert_hist,
        "octahedron_euler_char": 6 - 12 + 8,
        "drum_t0_cands_per_edge": [len(c) for c in cands],
    }


def su3_u3_weyl(beta: float, n_quad: int) -> float:
    """
    Exact deterministic 2D Weyl quadrature on the SU(3) maximal torus
      U = diag(e^{i theta1}, e^{i theta2}, e^{-i(theta1+theta2)}),
      sunChar 3 U = (1/3) Re tr U = (cos(theta1) + cos(theta2) + cos(theta1+theta2)) / 3,
      S_tri(U) = beta * (1 - sunChar 3 U) => weight proportional to exp(beta * sunChar 3 U).
    Haar measure density on [-pi, pi)^2: proportional to |Vandermonde|^2.
    Returns exact fundamental character expansion ratio:
      u3(beta) = E_Haar[exp(beta * sunChar 3 U) * sunChar 3 U] / E_Haar[exp(beta * sunChar 3 U)].
    """
    th = np.linspace(-math.pi, math.pi, n_quad, endpoint=False)
    t1, t2 = np.meshgrid(th, th, indexing="ij")
    t3 = -(t1 + t2)
    z1 = np.exp(1j * t1)
    z2 = np.exp(1j * t2)
    z3 = np.exp(1j * t3)
    vand2 = (np.abs(z1 - z2) * np.abs(z2 - z3) * np.abs(z3 - z1)) ** 2
    chi = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0
    w = vand2 * np.exp(beta * chi)
    return float(np.sum(w * chi) / np.sum(w))


def verify_z3_exact_drum_correlator() -> dict:
    """Exact discrete check that the 6-side-face octahedral drum normalized correlator equals u^6."""
    checks = []
    for b in (0.226, 1.50):
        wb = np.array([math.exp(b * math.cos(2.0 * math.pi * g / 3.0)) for g in range(3)], dtype=np.float64)
        c0 = float(wb.mean())
        u_z3 = float((wb * np.cos(2.0 * math.pi * np.arange(3) / 3.0)).mean() / c0)
        tot_corr = 0.0
        for g0 in range(3):
            for g1 in range(3):
                s_val = 0.0
                for e0a in range(3):
                    for e1a in range(3):
                        for e1b in range(3):
                            for e2b in range(3):
                                for e2c in range(3):
                                    for e0c in range(3):
                                        s_val += (
                                            wb[(e1a - e0a) % 3] * wb[(e2b - e1b) % 3] * wb[(g0 + e0c - e2c) % 3]
                                            * wb[(e1b - e1a) % 3] * wb[(e2c - e2b) % 3] * wb[(-g1 + e0a - e0c) % 3]
                                        )
                d_val = s_val / ((3.0 ** 6) * (c0 ** 6))
                tot_corr += math.cos(2.0 * math.pi * g0 / 3.0) * math.cos(2.0 * math.pi * g1 / 3.0) * d_val
        norm_corr = (tot_corr / 9.0) / 0.5
        err = abs(norm_corr - (u_z3 ** 6))
        assert err < 1e-14
        checks.append({"beta": b, "norm_drum_corr": norm_corr, "u_z3_pow6": u_z3 ** 6, "abs_err": err})
    return {"exact_z3_checks": checks}


def analyze_drum_amplitude(n_drums: int, n_nh6: int) -> dict:
    # Verify 144x144 vs 192x192 Weyl quadrature convergence
    betas = [0.0, 0.226, 0.50, 1.00, 1.50, 3.00, 6.00, 9.00, 9.46, 9.50, 12.00, 14.00, 15.00]
    rows = []
    max_drift = 0.0
    for b in betas:
        u144 = su3_u3_weyl(b, 144)
        u192 = su3_u3_weyl(b, 192)
        drift = abs(u192 - u144)
        max_drift = max(max_drift, drift)
        amp_pure = n_drums * (u192 ** 6)
        amp_nh6 = n_nh6 * (u192 ** 6)
        rows.append({
            "beta": b,
            "u3_beta": u192,
            "weyl_drift_144_192": drift,
            "pure_drum_u3_pow6": amp_pure,
            "all_nh6_bound_7_u3_pow6": amp_nh6,
            "nh6_lt_one": bool(amp_nh6 < 1.0),
        })
    # Deterministic bisection for exact root n_nh6 * u3(beta)^6 = 1
    target_u = (1.0 / n_nh6) ** (1.0 / 6.0)
    lo, hi = 0.0, 20.0
    for _ in range(60):
        mid = 0.5 * (lo + hi)
        if su3_u3_weyl(mid, 144) < target_u:
            lo = mid
        else:
            hi = mid
    beta_star = 0.5 * (lo + hi)
    return {
        "n_pure_octahedral_drums": n_drums,
        "n_all_nh6_t1_tris": n_nh6,
        "target_u3_threshold_nh6": target_u,
        "beta_nh6_cross_1": beta_star,
        "max_weyl_drift_144_192": max_drift,
        "table": rows,
        "z3_exact_character_check": verify_z3_exact_drum_correlator(),
        "caveat": "1-tick octahedral drum amplitude u3(beta)^6 < 1 (and 7*u3(beta)^6 < 1 for beta < "
                  f"{beta_star:.2f}) is a single-tick worldtube bound; summing arbitrary self-avoiding "
                  "surfaces/sheets across multiple ticks still requires controlling sequential relay / "
                  "echo memory (Tier 2 remains strictly OPEN).",
    }


def analyze_continuous_time_single_unit_freeze(beta: float = 1.50) -> dict:
    """
    Exact 3^4 = 81-state coupled 4-unit Z3 tetrahedral clock model (representing the 3 center phases
    {1, omega, omega^2} of SU(3) on a 4-link tetrahedral cell, all 6 pairs sharing a triangle face)
    at beta = 1.50.
    Exact continuous-time Glauber heat-bath generator L = sum_{i=0}^3 (P_i - I) where each P_i
    freezes all other 3 units and resamples unit i from its exact conditional Boltzmann distribution.
    """
    M = 4
    states = list(product(range(3), repeat=M))
    n_states = len(states)
    assert n_states == 81
    idx_of = {s: k for k, s in enumerate(states)}

    def energy(s: tuple[int, ...]) -> float:
        # 6 pairwise triangle-phase couplings matching D4 SU(3) center character cos(2*pi*(a-b)/3)
        # (each sunChar difference is in [-1/2, 1], with beta/3 weighting per pair)
        tot = 0.0
        for i in range(M):
            for j in range(i + 1, M):
                tot += 1.0 - math.cos(2.0 * math.pi * (s[i] - s[j]) / 3.0)
        return tot

    energies = np.array([energy(s) for s in states], dtype=np.float64)
    boltz = np.exp(-beta * energies)
    pi_eq = boltz / np.sum(boltz)

    # Build individual freeze-others conditional projectors P_i
    P_list = []
    for i in range(M):
        P_i = np.zeros((n_states, n_states), dtype=np.float64)
        for k, s in enumerate(states):
            ws = []
            dsts = []
            for val in range(3):
                s_new = list(s)
                s_new[i] = val
                j = idx_of[tuple(s_new)]
                ws.append(boltz[j])
                dsts.append(j)
            wsum = sum(ws)
            for j, wv in zip(dsts, ws):
                P_i[k, j] = wv / wsum
        # Verify projector & detailed balance against pi_eq
        assert np.max(np.abs(P_i @ P_i - P_i)) < 1e-14
        db_err = np.max(np.abs(pi_eq[:, None] * P_i - (pi_eq[:, None] * P_i).T))
        assert db_err < 1e-14
        P_list.append(P_i)

    L_list = [P_i - np.eye(n_states) for P_i in P_list]
    L_tot = sum(L_list)

    # Exact spectral gap of -L_tot (reversible w.r.t. pi_eq)
    sqrt_pi = np.sqrt(pi_eq)
    L_sym = (sqrt_pi[:, None] * L_tot) / sqrt_pi[None, :]
    evals = np.linalg.eigvalsh(-L_sym)
    evals.sort()
    assert abs(evals[0]) < 1e-13
    spectral_gap_L = float(evals[1])

    # Pairwise commutator bound governing Lie-Trotter error
    comm_sum = 0.0
    for i in range(M):
        for j in range(i + 1, M):
            comm_sum += float(np.linalg.norm(L_list[i] @ L_list[j] - L_list[j] @ L_list[i], ord=2))

    # Sweep dt -> 0: measure exact simultaneous >=2-unit splash and Lie-Trotter error
    dts = [1e-1, 1e-2, 1e-3, 1e-4]
    sweep = []
    for dt in dts:
        E_exact = expm(dt * L_tot)
        E_trotter = np.eye(n_states)
        for L_i in L_list:
            E_trotter = E_trotter @ expm(dt * L_i)
        trotter_err = float(np.linalg.norm(E_exact - E_trotter, ord=2))
        # Exact Poissonian simultaneous >=2-unit firing probability in interval dt at rate M=4
        p_splash = 1.0 - math.exp(-M * dt) - M * dt * math.exp(-M * dt)
        # Also measure exact Hamming-distance >= 2 transition probability from uniform initial state
        ham2_prob = 0.0
        for k, s in enumerate(states):
            for j, t in enumerate(states):
                if sum(1 for a, b in zip(s, t) if a != b) >= 2:
                    ham2_prob += E_exact[k, j]
        ham2_prob /= n_states
        sweep.append({
            "dt": dt,
            "p_poisson_splash_ge2": p_splash,
            "p_splash_over_dt2": p_splash / (dt * dt),
            "avg_hamming_ge2_prob": ham2_prob,
            "hamming_ge2_over_dt2": ham2_prob / (dt * dt),
            "lie_trotter_err_op2": trotter_err,
            "lie_trotter_err_over_dt2": trotter_err / (dt * dt),
            "total_splash_T1": (1.0 / dt) * p_splash,
            "total_trotter_err_T1": (1.0 / dt) * trotter_err,
        })

    # Holley-Stroock single-link frozen-environment variance floor for ALL finite beta
    # D4 link touches 8 geometric triangles (24 raw triples * 1/3 = 8); sunChar in [-1/2, 1] (osc = 3/2)
    # => max single-link action swing = 8 * (3/2) * beta = 12 * beta
    # => Var_{gamma_e}(h) >= exp(-12 * beta) * Var_Haar(h) for ALL beta >= 0!
    hs_floors = [
        {"beta": b, "max_action_swing_12b": 12.0 * b, "hs_var_floor_exp_neg12b": math.exp(-12.0 * b), "strictly_pos": True}
        for b in [0.226, 0.50, 1.00, 1.50, 3.00, 6.00]
    ]

    return {
        "n_units": M,
        "n_states": n_states,
        "beta": beta,
        "spectral_gap_neg_L": spectral_gap_L,
        "pairwise_commutator_norm_sum": comm_sum,
        "dt_sweep": sweep,
        "single_link_holley_stroock_all_beta": hs_floors,
        "expected_poisson_splash_coeff": 0.5 * M * M,
    }


def main() -> int:
    wt = analyze_d4_worldtubes()
    drum = analyze_drum_amplitude(
        wt["propagating_octahedral_drums_from_T0"],
        wt["all_nh6_t1_triangles_from_T0"],
    )
    ct = analyze_continuous_time_single_unit_freeze(beta=1.50)

    payload = {
        "schema": "probe_f182_continuous_time_single_link_freeze_and_octahedral_drum_v1",
        "rng_calls": 0,
        "d4_worldtubes": wt,
        "octahedral_drum_amplitude": drum,
        "continuous_time_single_unit_freeze": ct,
        "epistemic_tier": "Tier 1A (deterministic finite/numerical check; Tier 2 Hypothesis 4.1 & [0.226, beta_max] remain strictly OPEN)",
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256"] = digest

    out = Path(__file__).resolve().parent.parent / "reports" / "probe_f182_continuous_time_single_link_freeze_and_octahedral_drum.json"
    out.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_F182_OK sha256={digest[:16]}")
    print(f"  D4 tris/site: {wt['geom_tris_per_site']} = {wt['spatial_tris_per_site']} spatial + {wt['temporal_hinge_tris_per_site']} temporal-hinge")
    print(f"  D4 tris/link: {wt['geom_tris_per_link']} geom = {wt['raw_tri96_hits_per_link']} raw (x,t) hits")
    print(f"  1-tick closed shapes from T0: {wt['total_2slice_closed_shapes_from_T0']} | side_faces={wt['side_face_histogram']} | t1_verts={wt['t1_vertex_histogram']}")
    print(f"  Dead tetra apices={wt['dead_tetra_apices_t1']} | Pure octahedral drums={wt['propagating_octahedral_drums_from_T0']} | All nh=6 T1 tris={wt['all_nh6_t1_triangles_from_T0']}")
    print(f"  Drum amplitude: beta_nh6_cross_1={drum['beta_nh6_cross_1']:.4f} | max_weyl_drift_144_192={drum['max_weyl_drift_144_192']:.3e}")
    for zc in drum["z3_exact_character_check"]["exact_z3_checks"]:
        print(f"    Z3 exact drum beta={zc['beta']:.3f}: err={zc['abs_err']:.3e}")
    for r in drum["table"]:
        if r["beta"] in (0.226, 1.50, 6.00, 12.00, 14.00, 15.00):
            print(f"    beta={r['beta']:6.3f}: u3={r['u3_beta']:.6f}, u3^6={r['pure_drum_u3_pow6']:.4e}, 7*u3^6={r['all_nh6_bound_7_u3_pow6']:.4e}, lt_1={r['nh6_lt_one']}")
    print(f"  81-state CT freeze (beta=1.50): gap={ct['spectral_gap_neg_L']:.6f}, comm_sum={ct['pairwise_commutator_norm_sum']:.4f}")
    for r in ct["dt_sweep"]:
        print(f"    dt={r['dt']:.0e}: p_splash/dt2={r['p_splash_over_dt2']:.4f}, ham2/dt2={r['hamming_ge2_over_dt2']:.4f}, trotter_err={r['lie_trotter_err_op2']:.3e} (err/dt2={r['lie_trotter_err_over_dt2']:.4f})")
    print(f"  Saved: {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
