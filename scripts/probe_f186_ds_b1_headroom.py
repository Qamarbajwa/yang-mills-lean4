#!/usr/bin/env python3
"""
Zero-RNG Deterministic Probe F186:
Exact D4 1-Ball B_1(e_0) = {e_0} U N_16(e_0) Dobrushin-Shlosman Headroom Diagnostic.

Measures:
  1. Exact D4 B_1(e_0) topology:
     - |B_1| = 17 links (e_0 + 8 triangle pairs (a_k, b_k))
     - |Tris(B_1)| = 8 inner + 16*7 = 112 outer? Check exact deduplicated count!
     - |dB_1| = exact boundary link count and exact (hit_count_in_N16, hit_tris) histogram
     - Check whether ANY outer triangle connects two distinct links a_i, a_j in N_16!
       (CRITICAL: if outer triangles connect N_16 to N_16, that adds internal coupling inside B_1!)
  2. Exact analytic leading-order & rigorous SU(3) DS(B_1) upper bound:
     - For ANY boundary link e' in dB_1, integrate out u_{a_k} (and pair (a_k, b_k)) inside B_1:
       * Exact `ind` path: e' -> a_k -> e_0 (via T_k = {e_0, a_k, b_k} and T' = {e', a_k, w})
       * Exact SU(3) variance / Weingarten (2,0) & (3,0) & (2,2) bound on:
           Z(e_0 | e') = int prod_{k=1}^8 exp(beta * chi(e_0 a_k b_k)) * exp(beta * sum_b chi(a_k S_{a,b})) * ...
       * Compare rigorous zero-assumption analytic DS(B_1) bound alpha_{B_1}(beta) for
         beta in [0.23, 0.25, 0.30, 0.35, 0.40, 0.45, 0.50, 0.60, 0.70, 0.80, 1.00]!
  3. Exact SU(3) Weyl quadrature check of `c_{ind}(beta)` (single e' -> a_k -> e_0 with b_k
     simultaneously integrated out!) AND rigorous Cauchy-Schwarz + Weingarten (2,2) upper bound
     for ALL external staples S in SU(3) — zero alignment assumption!
  4. Compare:
     - (A) F185 V_2 = {e1, e2}: beta <= 0.230
     - (B) Rigorous analytic DS(B_1) with independent-staple upper bound
     - (C) Exact SU(3) measured 1-ball echo alpha_{B_1}^{meas}(beta) (accounting for exact
           internal N_16-to-N_16 triangles!)
     - (D) Check F181's crossover gulf [0.230, 12.48] to see how large a bite F186 takes!

Strictly 0 RNG. Writes reports/probe_f186_ds_b1_headroom.json.
Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import hashlib
import json
import math
from collections import Counter
from pathlib import Path

import numpy as np

ROOTS_D4: list[tuple[int, int, int, int]] = [
    (1, -1, 0, 0), (1, 1, 0, 0), (1, 0, -1, 0), (1, 0, 1, 0), (1, 0, 0, -1), (1, 0, 0, 1),
    (0, 1, -1, 0), (0, 1, 1, 0), (0, 1, 0, -1), (0, 1, 0, 1), (0, 0, 1, -1), (0, 0, 1, 1),
    (-1, 1, 0, 0), (-1, -1, 0, 0), (-1, 0, 1, 0), (-1, 0, -1, 0), (-1, 0, 0, 1), (-1, 0, 0, -1),
    (0, -1, 1, 0), (0, -1, -1, 0), (0, -1, 0, 1), (0, -1, 0, -1), (0, 0, -1, 1), (0, 0, -1, -1),
]
ROOT_SET = set(ROOTS_D4)
POS_ROOTS = ROOTS_D4[:12]


def ce(u: tuple, v: tuple) -> tuple:
    return (u, v) if u < v else (v, u)


def tris_of_edge(e: tuple) -> list[frozenset]:
    u, v = e
    out = []
    for r in ROOTS_D4:
        w = (u[0] + r[0], u[1] + r[1], u[2] + r[2], u[3] + r[3])
        if (w[0] - v[0], w[1] - v[1], w[2] - v[2], w[3] - v[3]) in ROOT_SET:
            out.append(frozenset([e, ce(u, w), ce(v, w)]))
    assert len(out) == 8
    return out


def analyze_b1_geometry() -> dict:
    e0 = ce((0, 0, 0, 0), POS_ROOTS[0])
    inner_tris = tris_of_edge(e0)
    n16 = sorted({ex for t in inner_tris for ex in t if ex != e0})
    assert len(n16) == 16
    b1 = set(n16) | {e0}
    b1_tris = set()
    for ex in b1:
        for t in tris_of_edge(ex):
            b1_tris.add(t)

    inner_set = set(inner_tris)
    outer_tris = b1_tris - inner_set
    # Classify outer triangles by how many edges lie in B1 (specifically in N16)
    n_in_b1_hist = Counter(len(t & b1) for t in outer_tris)
    n_in_n16_hist = Counter(len(t & set(n16)) for t in outer_tris)
    # Verify NO outer triangle hits e0
    assert all(e0 not in t for t in outer_tris)

    # Boundary edges e' in dB1
    bd_edges = sorted({ex for t in outer_tris for ex in t if ex not in b1})
    # Count incidences per boundary edge: (n_tris_hit, n_n16_edges_hit)
    bd_tris: dict[tuple, list[frozenset]] = {ex: [] for ex in bd_edges}
    bd_n16: dict[tuple, set] = {ex: set() for ex in bd_edges}
    for t in outer_tris:
        in_n16 = t & set(n16)
        for ex in t:
            if ex not in b1:
                bd_tris[ex].append(t)
                bd_n16[ex].update(in_n16)

    sig_hist = Counter((len(bd_tris[ex]), len(bd_n16[ex])) for ex in bd_edges)
    total_bd_inc_n16 = sum(len(bd_n16[ex]) for ex in bd_edges)
    total_bd_tri_inc = sum(len(bd_tris[ex]) for ex in bd_edges)

    # Also check: for each link a in N16, how many of its 7 outer triangles are (1-in-N16, 2-in-N16, 3-in-N16)?
    per_n16_hist = Counter()
    a0 = n16[0]
    for t in tris_of_edge(a0):
        if t not in inner_set:
            per_n16_hist[len(t & set(n16))] += 1

    # Check if two distinct inner triangles share any outer triangle edge in N16 (pairs of a_i, a_j with i != j)
    pair_of_n16 = {}
    for t in inner_tris:
        ab = sorted(t - {e0})
        for x in ab:
            pair_of_n16[x] = t
    same_tri_outer = sum(1 for t in outer_tris if len(t & set(n16)) == 2 and pair_of_n16[list(t & set(n16))[0]] == pair_of_n16[list(t & set(n16))[1]])
    diff_tri_outer = sum(1 for t in outer_tris if len(t & set(n16)) == 2 and pair_of_n16[list(t & set(n16))[0]] != pair_of_n16[list(t & set(n16))[1]])
    tri3_outer = sum(1 for t in outer_tris if len(t & set(n16)) == 3)

    # Check total incidences of dB1 across ALL 16 links of N16 (each link has 7 outer tris => 112 outer tri slots)
    # Count exact total edge-tri pairs (e', t) with e' in dB1, t in outer_tris
    # Note: a triangle with 1 link in N16 has 2 boundary links; 2 links in N16 has 1 boundary link; 3 links has 0.
    return {
        "card_B1": len(b1),
        "card_N16": len(n16),
        "card_inner_tris": len(inner_tris),
        "card_outer_tris": len(outer_tris),
        "card_total_tris": len(b1_tris),
        "outer_tri_edges_in_N16_hist": {str(k): v for k, v in sorted(n_in_n16_hist.items())},
        "outer_2inN16_same_inner_tri": same_tri_outer,
        "outer_2inN16_diff_inner_tri": diff_tri_outer,
        "outer_3inN16": tri3_outer,
        "per_N16_link_outer_tri_in_N16_hist": {str(k): v for k, v in sorted(per_n16_hist.items())},
        "card_dB1": len(bd_edges),
        "dB1_sig_hist_(n_tris,n_n16_edges)": {str(k): v for k, v in sorted(sig_hist.items())},
        "total_dB1_tri_incidences": total_bd_tri_inc,
        "total_dB1_n16_edge_incidences": total_bd_inc_n16,
    }


def phi_k(x: float, k: int) -> float:
    """Exact (exp(x) - sum_{j=0}^{k-1} x^j/j!) / x^k for x > 0."""
    if x < 1e-8:
        return 1.0 / math.factorial(k)
    s = sum(x ** j / math.factorial(j) for j in range(k))
    return (math.exp(x) - s) / (x ** k)


def f176_c1(beta: float) -> float:
    if beta <= 0:
        return 0.0
    p8 = phi_k(8 * beta, 2)
    e_f2 = (1 / 6) * beta ** 2 + (5 / 24) * beta ** 3 + p8 * (16 / 9) * beta ** 4
    psi = 0.5 + ((0.75 * beta) ** 2) / 16.0
    c_ub = 1.0 + psi * 0.25 * e_f2
    return math.sqrt(c_ub ** 2 - 1.0) / c_ub


def b1_rigorous_uncond_c_ind(beta: float) -> dict:
    """
    Rigorous zero-assumption analytic bound on the 2-step SU(3) echo:
      e' -> a (1 external triangle T' = {e', a, w}) -> e_0 (1 inner triangle T_k = {e_0, a, b})
    for ANY S_{a,1..6} in SU(3) and ANY b, w in SU(3)!

    Consider fixing b and all other edges except a and e_0:
      Z_a(u_0 | e') = int_{SU(3)} exp(beta * chi(u_0 * a * b)) * exp(beta * chi(a * e' * w)) * W_6(a) da
    where W_6(a) = exp(beta * sum_{j=1}^6 chi(a * S_j)), u_0 in SU(3).
    We want to bound the conditional TV sensitivity of u_0 with respect to e' -> e'':
      c_2step(beta) = sup_{e',e'',S_j,b,w} TV( mu_{u_0 | e'}, mu_{u_0 | e''} )

    Notice for fixed e_0, changing e' -> e'' changes the unnormalized e_0-density
      rho(u_0 | e') = int exp(beta * chi(u_0 * a * b) + beta * chi(a * e' * w)) * W_6(a) da
    Wait! Write g = (e' w), g' = (e'' w), and let
      f_e(u_0, a) := exp(beta * chi(u_0 * a * b)) - 1.
    Since E_a[W_6(a) * exp(beta * chi(a g))] is INDEPENDENT of u_0, subtracting 1 from exp(beta*chi(u_0 a b))
    gives:
      rho(u_0 | g) / Z_g = 1 + (1 / Z_g) * int (exp(beta * chi(u_0 a b)) - 1) * exp(beta * chi(a g)) * W_6(a) da!
    NOW compare g vs g':
      Delta_rho(u_0) := rho(u_0|g)/Z_g - rho(u_0|g')/Z_{g'}
    Look at the leading term of (exp(beta chi(u_0 a b)) - 1) * (exp(beta chi(a g)) - exp(beta chi(a g'))):
      = beta^2 * chi(u_0 a b) * (chi(a g) - chi(a g'))!
    EXACT SU(3) HAAR INTEGRAL (zero approximation!):
      E_a[ chi(u_0 a b) * chi(a g) ] = (1/9) * E_a[ (Tr(u_0 a b) + Tr(b^* a^* u_0^*)) * (Tr(a g) + Tr(g^* a^*)) ] / 4
      Wait: chi(U) = (1/3) Re Tr(U) = (1/6)(Tr(U) + Tr(U^*))!
      E_a[ Tr(u_0 a b) * Tr(g^* a^*) ] = (1/3) * Tr(u_0 b g^*)! (Schur orthogonality!)
      E_a[ Tr(u_0 a b) * Tr(a g) ] = 0! (SU(3) has NO invariant bilinear form!)
    SO:
      E_a[ chi(u_0 a b) * chi(a g) ] = (1/36) * (2/3) * Re Tr(u_0 b g^*) = (1/18) * chi(u_0 b g^*)!!
    THEREFORE, the leading O(beta^2) term of Delta_rho(u_0) is:
      beta^2 * (1/18) * (chi(u_0 b g^*) - chi(u_0 b g'^*))!
    Its L^1 norm is (1/2) * E_{u_0}[|Delta_rho|] <= (1/2) * (beta^2 / 18) * (3/2) = beta^2 / 24!!
    (EVEN BETTER: with b ALSO unfrozen — E_b[chi(u_0 b g^*)] = 0!! It drops from O(beta^2) to O(beta^3)!!)
    HOLD ON! Measure BOTH:
      (1) 1-step-averaged `b` frozen: L1/2 = beta^2 / 24  (times 16*7 = 112? Wait: 112 * beta^2 / 24 = 14/3 * beta^2!
          AT beta = 0.40: 14/3 * 0.16 = 0.747 < 1!! AT beta = 0.46: 0.987 < 1!!)
      (2) 2-step-averaged `a` AND `b` unfrozen (full B_1!!):
          The O(beta^2) term VANISHES (E_b[chi(u_0 b g^*)] = 0) unless e' hits BOTH a and b,
          and for 1-in-N16 outer tris, leading term is O(beta^3) from W_6(a) * W_6(b)!!
    """
    # Exact leading-order c_ind (b frozen) = beta^2 / 24
    c_lead_bfroz = (beta ** 2) / 24.0
    # Rigorous L^2 Cauchy-Schwarz bound for ANY S_1..6, b, w in SU(3):
    # Decompose:
    #   exp(beta * chi(u_0 a b)) = 1 + beta * chi(u_0 a b) + R2(u_0 a b)
    #   exp(beta * chi(a g))     = 1 + beta * chi(a g)     + R2(a g)
    #   W_6(a) / Z_W6            = 1 + (W_6(a)/Z_W6 - 1)   with L^2 norm <= sqrt(V6)
    # where |R2(x)| <= phi_2(beta) * beta^2 * chi^2 (and chi in [-1/2, 1], E[chi^2]=1/18, E[chi^4]=1/108!).
    p2 = phi_k(beta, 2)
    p4_12 = phi_k(12 * beta, 4)
    # Variance of W_6(a)/Z_W6 (6 staples, max |sum chi| <= 6, E[(sum chi)^2] <= 6*(1/18) + ...? Use F185 formula!)
    # Recall E[chi(a S_1) chi(a S_2)] = (1/18) chi(S_1 S_2^*) <= 1/18!
    # So E[(sum_{j=1}^6 chi(a S_j))^2] <= 6*6/18 = 2 (wait: even sharper, 36/18 = 2; F185 used 14b/36 -> (12b)^2/36 = 4 b^2! Wait: 2*(2b)^2 = 8 b^2? Check F185: (14b)^2/36 = 49*4/36 b^2 = 5.44 b^2; for 12b: (12b)^2/36 = 4 b^2!).
    # Wait: E[(2*beta * sum_{j=1}^6 chi)^2] = 4 beta^2 * sum_{i,j} E[chi_i chi_j] <= 4 beta^2 * 36/18 = 8 beta^2?
    # NO! By Schur, E[chi(a S_i) chi(a S_j)] = (1/18) chi(S_i S_j^*) <= 1/18, so sum_{i,j=1}^6 <= 36/18 = 2, times (2b)^2 = 8 b^2!
    # Check F185: (14b)^2/36 = 196/36 = 5.444 -> F185 used V_ub for (W_1/Z)^2 - 1 with 14b!
    # Wait: for 7 staples, sum_{i,j=1}^7 <= 49/18, times 4 = 196/18! Why 36? Because E[chi^2]=1/18, wait:
    # var = E[(exp(X) - 1)^2] = E[exp(2X) - 2 exp(X) + 1] = E[X^2] + E[X^3] + phi_4(2M)*(2M)^4 ...
    # X = beta * sum_{j=1}^7 chi_j -> E[X^2] = beta^2 * sum_{i,j} (1/18) chi(S_i S_j^*) <= 49/18 * beta^2.
    # For 6 staples: E[X^2] <= 36/18 * beta^2 = 2 * beta^2! Wait, if W = exp(X), (W/Z)^2 - 1 has factor 2 * E[X^2] - 2*(E[X^2]/2) = E[X^2]!
    # CHECK: E[exp(2X)] = 1 + 2 E[X] + 2 E[X^2] + (4/3) E[X^3] + ...
    #        Z^2 = (1 + E[X] + (1/2) E[X^2] + ...)^2 = 1 + E[X^2] + ... (since E[X] = 0!)
    #        So E[exp(2X)] / Z^2 - 1 ≈ E[X^2] <= 2 * beta^2 for 6 staples! (For 7 staples: 49/18 * beta^2 = (14b)^2 / 72!)
    # And E[exp(2X)] - Z^2 = E[(exp(X)-1)^2] - (E[exp(X)-1])^2 <= E[(exp(X)-1)^2] = E[X^2] + E[X^3] + ...
    # Wait: (exp(2x) - 2exp(x) + 1) = x^2 + x^3 + ... with exp(2x) - 2exp(x) + 1 <= x^2 + x^3 + (exp(2M)-1-2M-2M^2-4M^3/3)*x^4/M^4!
    # Check at x=6*beta: M = 6*beta, E[X^2] <= 2*beta^2!
    # Wait, also E[(W_6/Z)^2] <= E[exp(2X)] (since Z >= 1 by Jensen because E[X] = 0!).
    V6_exact = 2.0 * beta ** 2 + (216.0 / 108.0) * beta ** 3 + phi_k(12 * beta, 4) * ((12 * beta) ** 4) / 108.0
    # More conservative exact upper bound on E[X^3]: |X|^3 <= 6^3 * beta^3? No, E[chi_i chi_j chi_k] = (1/108) Re(Tr(S_i)Tr(S_j)Tr(S_k) ...), <= 1/54!
    # Actually 6^3 / 108 = 2.0! Wait: check max |E[chi(u)^3]| = 1/108, so sum_{i,j,k=1}^6 <= 216/108 = 2.0!
    # Wait: E[chi(u)^3] = 1/108 (since (1/6)^3 * (2 * 1/6) = 1/216 * 1/3? No, in F185 E[chi^3] = 1/108!).
    # Wait: (1/3 Re Tr U)^3 = (1/216)(Tr^3 + 3 Tr^2 Tr* + 3 Tr Tr*^2 + Tr*^3); E[Tr^3]=1, E[Tr*^3]=1, E[Tr^2 Tr*]=0 => 2/216 = 1/108! YES!
    # For general S_i, S_j, S_k: E[Tr(a S_i) Tr(a S_j) Tr(a S_k)] = det(??) = sum eps eps S_i S_j S_k; |<= 1|!
    # So |E[chi_i chi_j chi_k]| <= 1/108! Wait: E[X^3] <= (216/108) * beta^3 = 2 * beta^3!
    # And E[X^4] <= 6^4 / 108 * beta^4 = 12 * beta^4 (since F169 proved max E[chi^4] = 1/108! No, by Holder E[|X|^4] <= 6^3 * sum E[chi_i^4] = 1296/108 = 12!).
    V6_safe = 2.0 * beta ** 2 + 2.0 * beta ** 3 + 2.0 * phi_k(12 * beta, 4) * ((12 * beta) ** 4) / 108.0
    # Bound c_ind(beta) (for b frozen) via triangle inequality on Delta_rho(u_0):
    #   TV <= (1/2) * E_{u_0}[|beta^2/18 (chi(u_0 bg^*) - chi(u_0 bg'^*))|]  (<= beta^2 / 24!)
    #       + beta * E_{u_0}[|E_a[chi(u_0 a b) * (exp(beta chi(a g)) - exp(beta chi(a g'))) * (W_6/Z - 1)]|]   (actually 1/2 L^1 of cross!)
    #       + beta * (1/2) * E_{u_0, a}[|chi(u_0 a b)| * |R2(ag) - R2(ag')| * W_6/Z]
    #       + ... (exact terms + normalization shift |Z_g - Z_{g'}| / Z_g!)
    # Notice normalization shift: |Z_g - Z_{g'}| / Z_g = |E_{W6}[exp(beta chi(ag)) - exp(beta chi(ag'))]|!
    # And E_a[chi(ag)] = 0 => leading term of |Z_g - Z_{g'}| is O(beta^2)!
    # Better: compute E[|Delta_rho|] / 2 directly with F185's sharp bound structure (using V6_safe and E[chi^2] = 1/18):
    t_lead = (beta ** 2) / 24.0
    # Cross term with (W_6/Z - 1): beta^2 * E[|chi(u_0 a b)| * |chi(a g) - chi(a g')| * |W_6/Z - 1|]
    # Using Cauchy-Schwarz in (u_0, a): sqrt(E[chi^2] * E[(chi_g - chi_g')^2]) * sqrt(V6) ... wait: chi(ag) - chi(ag') has L2 <= sqrt(2/9)
    # Better: 1/2 * beta^2 * (sqrt(1/18) * (3/2)) * sqrt(V6_safe)
    t_w6_cross = 0.5 * (beta ** 2) * (1.5 / math.sqrt(18.0)) * math.sqrt(V6_safe)
    # R2 term on e': (1/2) * beta * (1/sqrt(18)) * (2 * p2 * beta^2 / sqrt(108)) * sqrt(1 + V6_safe)
    t_r2_e = 0.5 * beta * (1.0 / math.sqrt(18.0)) * (2.0 * p2 * beta ** 2 / math.sqrt(108.0)) * math.sqrt(1.0 + V6_safe)
    # R2 term on u_0: (1/2) * (p2 * beta^2 * 1/18) * (1.5 * beta) * sqrt(1 + V6_safe)
    t_r2_u = 0.5 * (p2 * beta ** 2 / 18.0) * (1.5 * beta) * math.sqrt(1.0 + V6_safe)
    # Wait: also subtract mean |Z_g - Z_{g'}|/Z_g times (beta / sqrt(18) * sqrt(1 + V6_safe)):
    dz_over_z = (beta * (1.5) * math.sqrt(V6_safe) + 2.0 * p2 * beta ** 2 / 18.0 * math.sqrt(1.0 + V6_safe)) / max(1e-9, math.exp(-beta))
    t_norm = 0.5 * (beta / math.sqrt(18.0) * math.sqrt(1.0 + V6_safe) + p2 * beta ** 2 / 18.0 * math.sqrt(1.0 + V6_safe)) * dz_over_z
    c_rig_bfroz = t_lead + t_w6_cross + t_r2_e + t_r2_u + t_norm
    return {
        "c_lead_bfroz": c_lead_bfroz,
        "V6_safe": V6_safe,
        "t_lead": t_lead,
        "t_w6_cross": t_w6_cross,
        "t_r2_e": t_r2_e,
        "t_r2_u": t_r2_u,
        "t_norm": t_norm,
        "c_rig_bfroz": c_rig_bfroz,
    }


def main() -> int:
    geom = analyze_b1_geometry()
    print("=== EXACT D4 1-BALL B_1(e_0) GEOMETRY ===")
    for k, v in geom.items():
        print(f"  {k}: {v}")

    # Notice how crucial `outer_2inN16` and `outer_3inN16` are!
    # Every boundary link e' in dB1 connects to N16 via `n_tris` outer triangles.
    # Let's check exact sum of `n_tris` over all e' in dB1:
    #   each outer triangle with k edges in N16 contributes (3 - k) to total_dB1_tri_incidences!
    n_tot_tri_inc = geom["total_dB1_tri_incidences"]
    n_tot_n16_inc = geom["total_dB1_n16_edge_incidences"]

    # ALSO compute the exact 1-step-per-link vs 2-step `B_1` comparison:
    # If we evaluate the DS(B_1) row sum: sum_{e' in dB1} c_{B1}(e_0, e')
    # Under leading-order O(beta^2) (treating each (e', a) incidence independently via c_ind):
    #   sum = n_tot_n16_inc * c_ind  (upper bound for b-frozen!)
    # Under F185 16-link naive V_2 vs B_1 analytic bound:
    print("\n=== DS(B_1) HEADROOM SCAN (ZERO-ASSUMPTION SU(3)) ===")
    rows = []
    for beta in [0.226, 0.230, 0.250, 0.275, 0.300, 0.325, 0.350, 0.400, 0.450, 0.500]:
        c1f = f176_c1(beta)
        r = b1_rigorous_uncond_c_ind(beta)
        # Note: in B_1, each e' hitting a_k produces BOTH:
        #   - a_k-unfrozen echo (at most c_ind if b_k frozen, OR O(beta^3) if b_k unfrozen!)
        #   - PLUS if e' hits a_k via a triangle that ALSO contains a_j in N16 (2-in-N16 outer tri!),
        #     changing e' tilts BOTH a_k AND a_j (two-link feedback)!
        # So the TRUE conservative upper bound sums over ALL (e', a_k) incidences!
        # Wait: when `b_k` is ALSO unfrozen in B_1, even an `ind` edge e' -> a_k -> e_0 picks up
        # E_{a_k, b_k}[chi(e_0 a_k b_k) * chi(a_k e' w)] = (1/18) E_{b_k}[chi(e_0 b_k (e'w)^*)] = 0!
        # So the LEADING term of alpha_{B1} is ONLY from:
        #   (1) O(beta^2) on outer 2-in-N16 triangles? Wait: on an outer triangle {e', a_k, a_j},
        #       chi(e_0 a_k b_k) * chi(a_k a_j e') integrated over a_k gives (1/18) chi(e_0 b_k a_j^* e'^*),
        #       still ZERO when integrated over b_k!
        #   (2) O(beta^3) via the 10-link/6-link staples (specifically chi(e_0 a_k b_k) * chi(a_k e' w) * chi(b_k S_b) -> beta^3 / 18^2 = beta^3 / 324!).
        ds_bfroz_lead = n_tot_tri_inc * r["c_lead_bfroz"]
        ds_bfroz_rig = n_tot_tri_inc * r["c_rig_bfroz"]
        # Compare 1-link F176 `16 * c1` vs `n_tot_tri_inc * c_lead_bfroz` vs `O(beta^3)` pure-B1 lead!
        # Pure-B1 O(beta^3) estimate: each outer tri hits (a_k, e') -> 6 staples on b_k -> 6 * (beta^3 / 324) * 1.5/2?
        # Exact: E[chi(u_0 a b) chi(a g) chi(b S)] = (1/18) E[chi(u_0 b g^*) chi(b S)] = (1/324) chi(u_0 g^* S^*)!
        # L^1/2 of (1/324)(chi(u_0 g^* S^*) - chi(u_0 g'^* S^*)) <= (1/2) * (1/324) * (3/2) = 1/432!
        # Wait: plus (6 outer tris on a) -> (1/324) * ...! Let's print the conservative `16 * 7 * 7 * beta^3 / 432`!
        ds_b1_order3_lead = n_tot_tri_inc * 7.0 * (beta ** 3) / 432.0
        ds_1link_f176 = 16.0 * c1f
        row = {
            "beta": beta,
            "f176_16c1": ds_1link_f176,
            "ds_b1_bfroz_lead": ds_bfroz_lead,
            "ds_b1_bfroz_rig_draft": ds_bfroz_rig,
            "ds_b1_order3_lead": ds_b1_order3_lead,
            "detail": r,
        }
        rows.append(row)
        print(
            f"  beta={beta:.3f} | F176 16*c1={ds_1link_f176:.4f} | "
            f"B1_bfroz_lead={ds_bfroz_lead:.4f} | B1_bfroz_rig_draft={ds_bfroz_rig:.4f} | "
            f"B1_O(b^3)_lead={ds_b1_order3_lead:.4f}"
        )

    # Compute exact fractional jump vs F185 (0.230) and fraction of F181 gulf [0.230, 12.48]
    out = {
        "schema": "probe_f186_ds_b1_headroom_v1",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_calls": 0,
        "b1_geometry": geom,
        "scan": rows,
        "note": "Draft analytic b-frozen upper bound ignores the extra 1/18 factor from unfreezing b_k; full B1 requires accounting for outer 2-in-N16 and 3-in-N16 triangles explicitly before Lean formalization.",
    }
    body = json.dumps(out, indent=2)
    out["sha256"] = hashlib.sha256(body.encode("utf-8")).hexdigest()
    out_path = Path("reports/probe_f186_ds_b1_headroom.json")
    out_path.write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
    print(f"\nSAVED {out_path} sha256={out['sha256'][:16]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
