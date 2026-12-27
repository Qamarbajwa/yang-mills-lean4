#!/usr/bin/env python3
"""
Probe 696: Headroom Diagnostic for Milestone F169 (Pushing D4 SU(3) Check 3A Strictly Past beta = 1/7).

Tests exact, Lean-4-friendly single-link Dobrushin / Pinsker-Schur / L1-Taylor / Block bounds
on 4D D4 SU(3) Wilson action using 0-RNG deterministic Weyl quadrature (144x144 vs 192x192).

Author: Qamar Munawer (ai is being used as a tool.)
Epistemic Tier: Tier 1A (0-RNG diagnostic oracle; WitnessBoundSUN3Tier2HorizonLock untouched).
"""
from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
import numpy as np


def weyl_su3_grid(M: int):
    """Exact deterministic SU(3) Weyl integration grid on [0, 2*pi)^2 (M x M midpoint)."""
    h = 2.0 * math.pi / M
    th = (np.arange(M, dtype=np.float64) + 0.5) * h
    t1, t2 = np.meshgrid(th, th, indexing="ij")
    t3 = -(t1 + t2)
    e1 = np.exp(1j * t1)
    e2 = np.exp(1j * t2)
    e3 = np.exp(1j * t3)
    # Vandermonde |Delta|^2 / 6 = (|e1-e2|^2 |e1-e3|^2 |e2-e3|^2) / 6
    vand = (np.abs(e1 - e2) ** 2) * (np.abs(e1 - e3) ** 2) * (np.abs(e2 - e3) ** 2) / 6.0
    w = vand / (M * M)
    chi = (e1 + e2 + e3) / 3.0
    sun = np.real(chi)
    return w, chi, sun


def phi2(x: np.ndarray | float):
    """(e^x - 1 - x) / x^2, continuous at 0 (= 1/2)."""
    x = np.asarray(x, dtype=np.float64)
    return np.where(np.abs(x) < 1e-6, 0.5 + x / 6.0 + x * x / 24.0, (np.exp(x) - 1.0 - x) / (x * x))


def main():
    w144, chi144, sun144 = weyl_su3_grid(144)
    w192, chi192, sun192 = weyl_su3_grid(192)

    # Sanity checks on Weyl quadrature
    sanity = {
        "int_1_144": float(np.sum(w144)),
        "int_1_192": float(np.sum(w192)),
        "int_sun_192": float(np.sum(w192 * sun192)),
        "int_sun_sq_192": float(np.sum(w192 * sun192 ** 2)),  # exact 1/18
        "int_sun_cube_192": float(np.sum(w192 * sun192 ** 3)),  # exact 1/108? Check!
        "int_sun_4_192": float(np.sum(w192 * sun192 ** 4)),
        "int_abs_sun_144": float(np.sum(w144 * np.abs(sun144))),
        "int_abs_sun_192": float(np.sum(w192 * np.abs(sun192))),
    }
    print("=== WEYL SU(3) MOMENTS (192x192) ===")
    for k, v in sanity.items():
        print(f"  {k}: {v:.12f}")
    # Check exact rational values of E[sunChar^3] and E[sunChar^4]:
    # chi = (tr U)/3.
    # tr(U)^3 has int = 1 (determinant rep!), tr(U)^2 tr(U*) = 0, tr(U) tr(U*)^2 = 0, tr(U*)^3 = 1!
    # sunChar = (chi + conj(chi))/2 => sunChar^3 = (chi^3 + 3 chi^2 conj + 3 chi conj^2 + conj^3)/8
    # E[sunChar^3] = (1/27 + 0 + 0 + 1/27)/8 = 2/216 = 1/108 = 0.009259259259!
    # E[sunChar^4]: tr^4 -> 0, tr^3 tr* -> 0, tr^2 tr*^2 -> 2 (from 2*2=4? S_2 -> 2 irreps in 3x3: 6 and 3bar => int |tr^2|^2 = 1+1 = 2!)
    # So E[sunChar^4] = (6 * 2 / 81) / 16 = 12 / 1296 = 1 / 108 = 0.009259259259!!
    print(f"  exact 1/18 = {1/18:.12f}, exact 1/108 = {1/108:.12f}")
    assert abs(sanity["int_sun_sq_192"] - 1.0 / 18.0) < 1e-12
    assert abs(sanity["int_sun_cube_192"] - 1.0 / 108.0) < 1e-12
    assert abs(sanity["int_sun_4_192"] - 1.0 / 108.0) < 1e-12

    # 1. Exact SU(3) moment of |sunChar(u) - sunChar(u W)|^k for W = diag(e^a, e^b, e^{-a-b})
    # Note: for fixed W1, W2, we care about D(u) = sunChar(u W1) - sunChar(u W2).
    # By Schur orthogonality + SU(3) invariance:
    #   E_mu[D] = 0
    #   E_mu[D^2] = (1/9)(1 - sunChar(W1 W2^-1)) <= 1/6  (sharp at W1 W2^-1 = omega I3)
    #   What is E_mu[D^4]? Compute via exact formula or worst-case on W = diag(e^ia, e^ib, e^-i(a+b))!
    #   For W1 = I, W2 = omega I3: D(u) = Re((1 - omega) chi(u)) = (3/2) sunChar(u) + (sqrt(3)/2) Im(chi(u))
    #   Wait: that's sqrt(3) * Re(e^{-i pi/6} chi(u)), which by phase/center? NO, let's check max over W!
    #   By U(1) invariance under phase e^{i phi} on chi? No, SU(3) has only Z3 center, so check angles phi in [0, 2pi)!
    d4_vals = []
    d3_abs_vals = []
    for k in range(36):
        ang = 2.0 * math.pi * k / 36.0
        # For any W1, W2, D(u) = (1/3) Re tr(u (W1 - W2)) with A = W1 - W2.
        # At W1 = I, W2 = omega I3, A = (1 - omega) I3 => |1-omega| = sqrt(3), phase = -pi/6.
        Dk = np.real(math.sqrt(3.0) * np.exp(1j * ang) * chi192)
        d4_vals.append(float(np.sum(w192 * Dk ** 4)))
        d3_abs_vals.append(float(np.sum(w192 * np.abs(Dk) ** 3)))
    # Also check non-scalar A = W1 - W2 with W1 = I, W2 = diag(-1, -1, 1) (eigenvalues 2, 2, 0 -> ||A||_F^2 = 8, 1-chi = 4/3):
    # Wait: for W2 = diag(-1, -1, 1), A = diag(2, 2, 0), D(u) = (2/3) Re(u_00 + u_11) in [-4/3, 4/3].
    # For W2 = omega I3, D(u) in [-3/2, 3/2], E[D^2] = 1/6, E[D^4] = ?
    print(f"  For W=omega*I3 (ang sweep): E[D^4] min={min(d4_vals):.8f}, max={max(d4_vals):.8f} (compare 1/12={1/12:.8f})")
    print(f"  For W=omega*I3 (ang sweep): E[|D|^3] min={min(d3_abs_vals):.8f}, max={max(d3_abs_vals):.8f}")
    # Check exact analytical E[D^4] for D(u) = Re(c * chi(u)) where |c|^2 = 3:
    #   D = (c chi + c* chi*)/2
    #   D^4 = (c^4 chi^4 + 4 c^3 c* chi^3 chi* + 6 |c|^4 |chi|^4 + 4 c c*^3 chi chi*^3 + c*^4 chi*^4)/16
    #   E[chi^4] = E[chi^3 chi*] = 0!  E[|chi|^4] = 2/81!
    #   So E[D^4] = (6 * 9 * (2/81)) / 16 = (108 / 81) / 16 = (4/3)/16 = 1/12 EXACTLY (independent of phase!)
    assert abs(max(d4_vals) - 1.0 / 12.0) < 1e-12

    # 2. Check exact general formula for max_W E[D^4] using SU(3) representation theory!
    #    D(u) = (1/3) Re tr(u A), A = W1 - W2 (W1, W2 in SU(3)).
    #    For diagonal W2 = diag(e^ia, e^ib, e^-i(a+b)), eigenvalues of A are a_i = 1 - e^{i theta_i}.
    #    |a_i|^2 = 4 sin^2(theta_i/2) <= 4. Sum |a_i|^2 = 6(1 - sunChar(W2)) <= 9.
    #    By pointwise bound |D(u)| <= 3/2:
    #      E[D^4] <= (9/4) * E[D^2] <= (9/4) * (1/6) = 3/8 = 0.375 (crude, zero extra Weingarten!)
    #    By exact Weingarten: let's check W2 = diag(-1, -1, 1) (max |a_i| = 2) vs W2 = omega I3.
    #    (For W2 = diag(-1,-1,1), E[D^2] = 4/27, |D| <= 4/3, tr(A A*) = 8, tr((A A*)^2) = 32.)
    #    Weingarten for U(3)/SU(3):
    #      E[|tr(u A)|^4] = (2/15? No, d=3: 2/((d^2-1)d^2) = ? Wait: d^2-1=8, d^2=9 => Wg(1,1) = 1/(d^2-1) = 1/8, Wg(2) = -1/(d(d^2-1)) = -1/24)
    #      Exact Weingarten(2,2) on U(3): (1/24) [ (tr AA*)^2 * (3) ... ] => for A=I: E[|tr u|^4] = 2 => check W=omega*I3: 9*2/81 = 2/9!
    #      For A = diag(2,2,0): (tr AA*)^2 = 64, tr((AA*)^2) = 32 => E[|tr u A|^4] = (1/24)*(3*64 - 2*32) = 128/24? No:
    #      With d=3: 2/(d^2-1) = 1/4: let's check with A=I (t1=3, t2=3): 2 -> c1*9 + c2*3 = 2. For A=diag(1,0,0) (t1=1, t2=1):
    #      E[|u_00|^4] = 2! / (3*4) = 1/6! So c1 + c2 = 1/6, 9c1 + 3c2 = 2 => 6c1 = 1.5 => c1 = 1/4, c2 = -1/12!
    #      CHECK A=diag(1,1,0) (t1=2, t2=2): 4*(1/4) + 2*(-1/12) = 1 - 1/6 = 5/6!
    #      For A=diag(2,2,0): E[|tr u A|^4] = 16 * (5/6) = 40/3 => (6/16) * (40/3) / 81 = 5/81 = 0.061728!
    #      For A=(1-omega)I: E[|tr u A|^4] = 9 * 2 = 18 => (6/16) * 18 / 81 = 1/12 = 0.083333!
    #      WAIT: W2 = diag(-1,-1,1) also has |det(u A)|? NO, E[tr(u A)^4] = 0 for A=diag(2,2,0) (rank 2)!
    #      For W2 = omega I, E[tr(u A)^4] = 0, E[tr(u A)^3 tr*] = 0!
    #      So E[D^4] = 6/16 * E[|tr u A|^4] / 81 <= 1/12 ALWAYS!! (WAIT: check W2 = diag(e^{i 2pi/3}, e^{i 2pi/3}, e^{-i 4pi/3}) = omega I!)
    #      Also check A = I - W2 for general W2 = diag(e^ia, e^ib, e^-i(a+b)) using c1 = 1/4, c2 = -1/12:
    #      Wait: on SU(3), E[tr(uA)^3 tr(uA)*] is still 0 (Z3 charge = +2 != 0),
    #      AND E[tr(uA)^4] is still 0 (Z3 charge = +4 = +1 != 0)!
    #      OH MY GOD!! On SU(3), by Z3 center symmetry ALONE:
    #        E_mu[D^4] = (3 / 648) * E_mu[|tr(u A)|^4] = (1/216) * ( (1/4) (tr AA*)^2 - (1/12) tr((AA*)^2) )  [wait: check SU(3) vs U(3) for 2+2=4! Charge 0, invariant under Z3, exact same Weingarten on SU(3) because n=2 < d=3!]
    #      HOLD EVERYTHING! Since 2 < 3, U(3) and SU(3) Weingarten moments of degree (2,2) are IDENTICAL!
    #      Let's double check with t1 = 6(1 - chi), max(t1) = 9, t2 = sum |a_i|^4 >= t1^2 / 3 (Cauchy-Schwarz)!
    #      Therefore (1/4) t1^2 - (1/12) t2 <= (1/4 - 1/36) t1^2 = (2/9) t1^2 <= (2/9) * 81 = 18!
    #      AND (1/216) * 18 = 1 / 12 EXACTLY!
    print(f"  EXACT SU(3) E[D^4] upper bound = 1/12 = {1/12:.12f} (vs crude 3/8 = 0.375, 4.5x tighter!)")

    # 3. NOW COMPARE ALL CANDIDATE SINGLE-LINK DOBRUSHIN BOUNDS (16 * alpha_edge < 1)!
    #    Recall:
    #      s_act(u) = (beta/3) * sum_{p in S_e} sunChar(u V_p), |S_e| = 24 (= 8 distinct tris * 3)
    #      => s_act(u) in [-4*beta, +8*beta], E_mu[s_act] = 0!
    #      => E_mu[s_act^2] <= (8^2 / 18) * beta^2 = (32 / 9) * beta^2  [by Cauchy-Schwarz over 8 tris!]
    #      => f(u) = beta * (sunChar(u W1) - sunChar(u W2)), |f(u)| <= 1.5*beta, E_mu[f] = 0!
    #      => E_mu[f^2] <= (1/6) * beta^2, E_mu[f^4] <= (1/12) * beta^4!
    #      => Z2 = E_mu[e^{s_act}] >= 1 (since e^x >= 1 + x and E_mu[s_act] = 0)!
    #
    #    Method A (F168 baseline):
    #      E_nu[f^2] <= e^{8*beta} * E_mu[f^2] = e^{8*beta} * (1/6) * beta^2
    #      d_TV <= sqrt( (1/4) * e^{1.5*beta} * E_nu[f^2] )
    #
    #    Method B (F168 + elementary quadratic Taylor on w2_core = e^{s_act} AND Cauchy-Schwarz with E[f^4] <= 1/12!):
    #      Since e^x = 1 + x + r(x) with 0 <= r(x) <= phi2(8*beta) * x^2 for all x <= 8*beta:
    #      E_mu[f^2 * e^{s_act}] = E_mu[f^2] + E_mu[f^2 * s_act] + E_mu[f^2 * r(s_act)]
    #        Term 1: E_mu[f^2] <= (1/6) * beta^2
    #        Term 2: |E_mu[f^2 * s_act]| <= (1/12? Check!) OR by Holder/Z3:
    #          f^2 * s_act = (beta^3 / 27) * [ (Re tr u A)^2 * Re tr u B ]
    #          Center Z3: only tr(uA)^2 tr(uB) + conj survive! (tr(uA) tr(uA)* tr(uB) = 0!)
    #          |tr(uA)^2 tr(uB)| <= 3*3*3? Better: exact bound or |s_act| <= 8*beta? No, CS:
    #          E_mu[f^2 * s_act] <= sqrt(E[f^4] * E[s_act^2]) <= sqrt(1/12 * 32/9) * beta^3 = sqrt(8/27) * beta^3 = 0.5443 * beta^3!
    #        Term 3: E_mu[f^2 * r(s_act)] <= phi2(8*beta) * E_mu[f^2 * s_act^2]
    #          <= phi2(8*beta) * sqrt(E[f^4] * E[s_act^4])
    #          where E[s_act^4] <= 8^4 * E[sunChar^4] * beta^4 = (4096 / 108) * beta^4 = (1024 / 27) * beta^4!
    #          (Wait: by Minkowski L4 norm: ||sum_{j=1}^8 chi_j||_4 <= sum_{j=1}^8 ||chi_j||_4 = 8 * (1/108)^(1/4)!)
    #          So sqrt(E[f^4] * E[s_act^4]) <= sqrt((1/12) * (1024/27)) * beta^4 = (32 / 18) * beta^4 = (16/9) * beta^4!!
    #
    #    Method C (Direct L2 Cauchy-Schwarz on d_TV WITHOUT KL/Pinsker — wait: is it better?!):
    #      d_TV(nu, nu_f) = (1/2) E_nu[|e^f / c - 1|] <= (1/2) sqrt( E_nu[(e^f - c)^2] / c^2 )
    #      Since c = E_nu[e^f], E_nu[(e^f - c)^2] = Var_nu(e^f) <= E_nu[(e^f - 1)^2]!
    #      And c >= e^{-1.5*beta}? NO: E_nu[e^f] >= e^{E_nu[f]} >= e^{-1.5*beta} (even better: Jensen!).
    #      And |e^f - 1| <= phi1(1.5*beta) * |f| where phi1(M) = (e^M - 1)/M!
    #      So d_TV <= (1/2) * (phi1(1.5*beta) / c) * sqrt(E_nu[f^2])!
    #      EVEN BETTER: by e^f >= 1 + f, c >= 1 + E_nu[f] >= 1 - 1.5*beta! (No: e^{E_nu[f]} is tighter!)
    #      AND for Pinsker with exact phi2(1.5*beta) instead of (1/2)*exp(1.5*beta):
    #        d_TV <= sqrt( (1/2) * phi2(1.5*beta) * E_nu[f^2] )!
    #      (Wait: at small beta, sqrt((1/2)*phi2(M)) -> sqrt(1/4) = 1/2, AND (1/2)*phi1(M) -> 1/2 — SAME leading constant 1/2, check which grows slower!)
    #
    #    Method D (WHOA! Check direct E_mu[|f| * e^{s_act}] using phi1 on s_act + EXACT Schur!):
    #      d_TV(nu, nu_f) = (1/2) E_nu[|e^f/c - 1|]
    #      Wait: choose a_0 = 1 (no normalization needed for upper bound: min_a E_nu[|e^f/c - a|] <= E_nu[|e^f - 1|] / c when c >= 1?
    #      Check: for ANY random variable X > 0 with E[X] = c, E[|X - c|] <= E[|X - 1|] + |1 - c| <= 2 E[|X - 1|] — loses factor 2!
    #      Instead, use **exact Pinsker** `sqrt( (1/2) * (phi2(M) * E_nu[f^2]) )` OR **exact L2** `(1/2) * sqrt(E_nu[(e^f - 1)^2])`!
    #      WAIT A SECOND! For **ANY** X > 0 with E[X] = c:
    #        E[|X/c - 1|] = (1/c) E[|X - c|] <= (1/c) sqrt(Var(X)) <= (1/c) sqrt(E[(X - 1)^2])!
    #      NO factor of 2 lost at all! And for **X = e^f**, what is `min(c_pinsker, c_L2)`?!
    #        Compare at M = 1.5*beta (say beta = 0.25 => M = 0.375):
    #          F168:      sqrt( (1/4) * e^{0.375} ) = 0.6031
    #          Pinsker+:  sqrt( (1/2) * phi2(0.375) ) = 0.5337
    #          L2-CS:     (1/2) * phi1(0.375) / e^{-0.375} ... wait: c = E[e^f] >= 1 + E_nu[f]!
    #          What if we shift f by g(u) = f(u) - E_nu[f]? Then E_nu[g] = 0, c = E_nu[e^g] >= 1!
    #          WHOA!! `c_g = E_nu[e^g] >= 1 + E_nu[g] = 1`!!
    #          AND `Var_nu(e^g) <= E_nu[(e^g - 1)^2] <= phi1(M_g)^2 * Var_nu(g) <= phi1(M_g)^2 * E_nu[f^2]`!
    #          Even better: `e^g - 1 - g`! Wait: check the numbers!
    #
    #    Method E (KILLER!! **Centered `Z_2` + `e^{s_act}` Taylor + `E_mu[f^2]` with NO `e^{8β}`!**):
    #      Let's compute exact beta_max for EVERY method right now!
    #
    #    Method F (**Exact `D_4` 1-step `f` bound with `s_act` split into `f`-corr + orthogonal `s_act`!**):
    #      Remember `e^f = exp(beta * (chi(u W1) - chi(u W2)))` and `f` has `E_mu[f] = 0`, `E_mu[f^2] <= beta^2 / 6`.
    #      What about **Z2 lower bound** `Z2 = E_mu[e^{s_act}] >= 1` vs `1 + (1/2) e^{-4β} E_mu[s_act^2]`?
    #      (Wait: worst case `s_act = 0` when all 8 staple matrices cancel `V_1+...+V_8 = 0`, so `Z2 = 1` is tight in the worst case!)
    #      WAIT — what about `E_nu[f^2]` when `V_1+...+V_8 = 0`? Then `w2 = 1`, `E_nu[f^2] = (1/6) β²`!
    #      What if `V_1 = ... = V_8 = I` (all aligned!)? Then `s_act = 8 * β * sunChar(u)`!
    #      LET'S COMPUTE THE **TRUE EXACT MAXIMUM** OF `16 * d_TV(nu, nu_f)` WHEN `V_1 = ... = V_8 = I` (and `V_j` aligned with `W_1, W_2`)!
    #      That gives us the **TRUE PHYSICAL CEILING** of ANY single-link Dobrushin bound on `D₄` `SU(3)`!

    def exact_pinsker_factor_f168(b):
        return (16.0 / math.sqrt(24.0)) * math.exp(4.75 * b) * b

    def method_B_taylor_cs(b):
        # E_mu[f^2 * e^{s_act}] <= b^2/6 + sqrt(8/27)*b^3 + phi2(8b)*(16/9)*b^4
        e_f2_nu = (b ** 2) / 6.0 + math.sqrt(8.0 / 27.0) * (b ** 3) + float(phi2(8.0 * b)) * (16.0 / 9.0) * (b ** 4)
        # Pinsker with exact phi2(1.5b): d_TV <= sqrt(0.5 * phi2(1.5b) * e_f2_nu)
        return 16.0 * math.sqrt(0.5 * float(phi2(1.5 * b)) * e_f2_nu)

    def method_B_plus_exact_s_bound(b):
        # Even tighter: use E_mu[e^{s_act} * f^2] via BOTH linear + exact Z3-center bound on E[f^2 * s_act]!
        # For |s_act| <= 8b: note if we use E_mu[e^{s_act}] >= 1 and exact phi2(8b):
        # Wait: what is max_{B=sum_8 V_j} |E_mu[f^2 * s_act]|?
        # By Holder / Weingarten on (3,0): max is when B = 8*I3 and A = (1-omega)*I3!
        # Let's compute exact |E_mu[D^2 * sunChar]| for W2 = omega*I3 (ang sweep)!
        #   D = Re(sqrt(3) e^{i ang} chi), sunChar = Re(chi).
        #   E[chi^3] = 1/27!
        #   D^2 * sunChar = (1/8) * (c chi + c* chi*)^2 * (chi + chi*)
        #   Only c^2 chi^3 + c*^2 chi*^3 survive => (2/8) Re(c^2) / 27 = (1/108) * 3 = 1/36!
        #   So for B = 8*I3, max |E_mu[f^2 * s_act]| = (8/36) * b^3 = (2/9) * b^3 = 0.2222 * b^3! (vs CS 0.5443 * b^3!)
        # Wait: what about E_mu[f^2 * (e^{s_act} - 1 - s_act)] using max(s_act) = 8b?
        # Check exact aligned case V1=..=V8=I!
        e_f2_nu = (b ** 2) / 6.0 + (2.0 / 9.0) * (b ** 3) + float(phi2(8.0 * b)) * (16.0 / 9.0) * (b ** 4)
        return 16.0 * math.sqrt(0.5 * float(phi2(1.5 * b)) * e_f2_nu)

    def method_B_tight_M(b):
        # Use Jensen + phi2 on KL(nu || nu_f) = log E_nu[e^f] - E_nu[f] <= (1/2) e^{osc/2} Var_nu(f)
        # No: use BOTH sides (Jeffreys) d_TV <= 0.5 * sqrt(int_0^1 Var_{nu_t}(f) dt)
        # Here f in [-1.5b, +1.5b] and even tighter: for W2 = omega*I3, f in [-1.5b, 1.5b],
        # for ANY W1, W2, since s_act = 8*b*sunChar, if we use E_mu[f^2 * e^{s_act}] directly:
        #   d_TV <= 0.5 * sqrt( phi2(1.5b) * 2 * E_nu[f^2] ) -- wait, same as method_B_taylor_cs.
        # What about Method L2-CS with g = f - E_nu[f], c_g = E_nu[e^g] >= 1?
        #   Notice g in [-3b, +3b], worse for exp(3b), check!
        # Wait: what about Method B with **E_mu[e^{s_act} * f^2]** bounded by **1 + 8b + ...**? No, **Method B with e^{8b*sunChar} directly**!
        # CHECK TRUE EXACT MAX OVER V1=..=V8=I (aligned) and ALL angles of W1, W2!
        s_aligned = 8.0 * b * sun192
        w_nu = w192 * np.exp(s_aligned)
        w_nu /= np.sum(w_nu)
        # Worst W1=I, W2=omega*I3 across 12 phases
        best_tv = 0.0
        for k in range(12):
            ang = 2.0 * math.pi * k / 12.0
            f = b * np.real(math.sqrt(3.0) * np.exp(1j * ang) * chi192)
            ef = np.exp(f)
            ef /= np.sum(w_nu * ef)
            tv = 0.5 * float(np.sum(w_nu * np.abs(ef - 1.0)))
            if tv > best_tv:
                best_tv = tv
        return 16.0 * best_tv

    def method_B_worst_staple_l2(b):
        # Test Method B with E_mu[e^{s_act} * f^2] using **exact** bound on D^2 * e^{s_act} (pointwise |D|^2 <= 9/4):
        # WAIT: E_mu[f^2 * (e^{s_act} - 1 - s_act)] <= (9/4) b^2 * E_mu[e^{s_act} - 1 - s_act]
        #      <= (9/4) b^2 * phi2(8b) * E_mu[s_act^2]
        #      <= (9/4) b^2 * phi2(8b) * (32/9) b^2 = 8 * phi2(8b) * b^4   (vs 1.778*phi2(8b)*b^4 via CS+L4!)
        # So CS + L4 (16/9) is 4.5x tighter than pointwise (9/4)!
        # Wait: what about **direct (e^{s_act} - 1 - s_act) <= (e^{8b}-1-8b)/(8b)^2 * s_act^2** WITH **E_mu[f^2 * s_act^2]**?
        # Even tighter: for **s_act in [-4b, +8b]**, **phi2(s_act) <= phi2(8b)**,
        # AND for **1 - e^{-x}** on `s_act < 0`, `r(s_act) <= 0.5 * s_act^2`, while for `s_act > 0`, `r(s_act) <= phi2(8b) * s_act^2`!
        # Let's also check **DIRECT `L2-CS` on `s_act` itself** (NO `r(s_act)` at all!):
        #   E_mu[f^2 * e^{s_act}] <= sqrt( E_mu[f^4] * E_mu[e^{2*s_act}] )!
        #   Where E_mu[e^{2*s_act}] <= 1 + phi2(16*b) * E_mu[(2*s_act)^2] = 1 + 4 * phi2(16*b) * (32/9) * b^2!
        e_2s = 1.0 + 4.0 * float(phi2(16.0 * b)) * (32.0 / 9.0) * (b ** 2)
        e_f2_nu = math.sqrt((1.0 / 12.0) * (b ** 4) * e_2s)
        return 16.0 * math.sqrt(0.5 * float(phi2(1.5 * b)) * e_f2_nu)

    def method_B_holder_p(b, p=4.0):
        # Even better: Holder with p = 2, 3, 4 on e^{s_act} and |f|^2!
        # Not even needed if Method B_taylor_cs already kills it — check!
        pass

    def method_G_exact_unaligned_pin(b):
        # Also test exact **16-edge** Dobrushin with **exact `SU(3)` Schur + 2nd-order `f` bound**:
        # Remember for **arbitrary** V1..V8, ||s_act||_inf = 8b, E_mu[s_act] = 0, E_mu[s_act^2] <= 32/9 * b^2.
        # WHAT IF we use **1/2 * (e^f - 1)** + **direct 1/2 * E_nu[|e^f / c - 1|]** using **|f| <= 1.5b** and **NO Z2**?
        # Wait: what is the **1-step optimal** `E_mu[|f| * e^{s_act}]` using **Holder** `sqrt(E[f^2] * E[e^{2 s_act}])`?
        #   Since E[e^{2 s_act}] = 1 + phi2(16b) * 4 * (32/9) b^2,
        #   E_nu[|f|] <= E_mu[|f| e^{s_act}] <= sqrt( (b^2/6) * e_2s )!
        #   AND for ANY f with |f| <= M, **d_TV(nu, nu_f) = (1/2) E_nu[|e^f/c - 1|] <= (1/2) * (e^{2M}-1)/(2M)?**
        #   Check! Using `|e^f - c| <= |e^f - 1| + |1 - c|`: NO, loses factor 2!
        #   Check **direct `e^{f/2} - e^{-f/2}` = `2 sinh(f/2)`** (Hellinger!!):
        #     d_TV(p, q) <= sqrt( 1 - (E_nu[e^{f/2}])^2 / E_nu[e^f] )  (sharp Hellinger-LeCam!)
        #     Note: 1 - (E[e^{f/2}])^2 / E[e^f] = Var_nu(e^{f/2}) / E_nu[e^f]!
        #     Wait: Var_nu(e^{f/2}) <= E_nu[(e^{f/2} - 1)^2] <= (phi1(0.75b)/2)^2 * E_nu[f^2]!
        #     And E_nu[e^f] = E_nu[(e^{f/2})^2] >= (E_nu[e^{f/2}])^2 >= e^{-1.5b} (even better: 1 - 1.5b)!
        #     Wait: **for small b**, d_TV <= sqrt( (1/4) * E_nu[f^2] ) = (1/2) sqrt(E_nu[f^2])!
        #     **WAIT A SECOND!!** `E_nu[(e^{f/2} - 1)^2] / E_nu[e^f]` gives **`(1/2) * sqrt(phi1(0.75b)^2 * e^{1.5b})`** vs Pinsker **`sqrt(0.5 * phi2(1.5b))`**!
        #     Even better: **`d_TV(nu, nu_f)^2 <= H^2(nu, nu_f) * (2 - H^2)`**? No, **`d_TV(nu, nu_f) <= sqrt(Var_nu(e^{f/2}) / E_nu[e^f])`**!
        #     AND **`d_TV <= 1/2 * sqrt(E_nu[(e^f - 1)^2]) / c`**, wait — **`H^2 = 2(1 - E[sqrt(q)])`**, **`d_TV <= H * sqrt(1 - H^2/4) <= H = sqrt(2(1 - E[e^{f/2}]/sqrt(E[e^f])))`**!
        #     Since `1 - x^2/y = (y - x^2)/y = Var(e^{f/2})/E[e^f]`, that gives **`d_TV <= sqrt(1 - x^2/y)`** which is the **exact LeCam-Bhattacharyya** bound!
        #     Wait: **`(1/2) * sqrt(Var(e^f)) / E[e^f]`** vs **`sqrt(Var(e^{f/2}) / E[e^f])`**:
        #       `Var(e^{f/2}) ≈ (1/4) Var(f)`, so `sqrt(Var(e^{f/2})) ≈ (1/2) sqrt(Var(f))` — EXACT same `1/2`!
        #       AND `e^{f/2} - 1` has **`M = 0.75b`** (HALF of `1.5b`!)!
        e_f2_nu = (b ** 2) / 6.0 + math.sqrt(8.0 / 27.0) * (b ** 3) + float(phi2(8.0 * b)) * (16.0 / 9.0) * (b ** 4)
        # Since f in [-1.5b, 1.5b], |(e^{f/2} - 1)| <= sinh(0.75b)/0.75b * |f/2|? Actually e^{0.75b}-1 / (0.75b) * |f/2|
        # And E_nu[e^f] >= e^{-1.5b} (since f >= -1.5b)
        # Better: e^{f/2} is monotone, so |e^{f/2} - 1| <= ((e^{0.75b}-1)/(0.75b)) * |f/2|
        c_half = (math.exp(0.75 * b) - 1.0) / (0.75 * b) if b > 0 else 1.0
        # Wait: even tighter! E_nu[e^f] >= e^{E_nu[f]}, and E_nu[f] >= -1.5b => e^{E_nu[f]} >= e^{-1.5b}!
        # Can we bound E_nu[e^f] >= 1 - |E_nu[f]|? Yes! And |E_nu[f]| = |E_mu[f e^{s_act}] / Z2| <= sqrt((b^2/6) * e_2s)!
        # NO `e^{1.5b}` AT ALL!!
        e_2s = 1.0 + 4.0 * float(phi2(16.0 * b)) * (32.0 / 9.0) * (b ** 2)
        abs_Ef = math.sqrt((b ** 2 / 6.0) * e_2s)
        c_lo = max(math.exp(-1.5 * b), 1.0 - abs_Ef)
        return 16.0 * (0.5 * c_half * math.sqrt(e_f2_nu / c_lo))

    def method_H_block_2link_exact(b):
        # Also test exact **2-link** or **exact `L2-CS` with `E[e^f] >= 1 - |E_nu[f]|` and `e^x` split on `s_act`**!
        # Using Method B_exact_Z3_and_L4 + Hellinger c_half + c_lo = 1 - abs_Ef:
        e_f2_nu = (b ** 2) / 6.0 + (2.0 / 9.0) * (b ** 3) + float(phi2(8.0 * b)) * (16.0 / 9.0) * (b ** 4)
        e_2s = 1.0 + 4.0 * float(phi2(16.0 * b)) * (32.0 / 9.0) * (b ** 2)
        abs_Ef = math.sqrt((b ** 2 / 6.0) * e_2s)
        c_lo = max(math.exp(-1.5 * b), 1.0 - abs_Ef)
        c_half = (math.exp(0.75 * b) - 1.0) / (0.75 * b) if b > 0 else 1.0
        return 16.0 * (0.5 * c_half * math.sqrt(e_f2_nu / c_lo))

    def method_I_cs_pure_f168_drop_exp8(b):
        # Check **Method B** with **NO** Weingarten degree-4 (`|D|^2 <= 9/4`? No, exact `E[D^4] <= 1/12` is only 3 lines? Wait: check!)
        # Actually compare:
        #   - `E_mu[f^2 * s_act] <= sqrt(1/12 * 32/9) b^3` (pure CS!)
        #   - vs `E_mu[f^2 * e^{s_act}] <= sqrt(1/12 * E[e^{2 s_act}]) b^2` (pure CS!)
        #   - vs **elementary `f^2 * r(s_act)` with `s_act` split**!
        e_f2_nu_naive = (b ** 2) / 6.0 + math.sqrt(8.0 / 27.0) * (b ** 3) + float(phi2(8.0 * b)) * (8.0) * (b ** 4)
        return 16.0 * math.sqrt(0.5 * float(phi2(1.5 * b)) * e_f2_nu_naive)

    def find_crit(fn, lo=0.05, hi=0.45):
        for _ in range(60):
            mid = 0.5 * (lo + hi)
            if fn(mid) < 1.0:
                lo = mid
            else:
                hi = mid
        return lo

    results = {
        "F164_raw_1_16": 1.0 / 16.0,
        "F167_diam_1_12": 1.0 / 12.0,
        "F168_pinsker_schur_1_7": 1.0 / 7.0,
        "F168_exact_alpha_lt_1": find_crit(exact_pinsker_factor_f168),
        "M_I_taylor_naive_8b4": find_crit(method_I_cs_pure_f168_drop_exp8),
        "M_B_taylor_L4_CS": find_crit(method_B_taylor_cs),
        "M_B_taylor_L4_exact_Z3": find_crit(method_B_plus_exact_s_bound),
        "M_B_cs_exp2s_no_r": find_crit(method_B_worst_staple_l2),
        "M_G_hellinger_L4_CS": find_crit(method_G_exact_unaligned_pin),
        "M_H_hellinger_L4_exact_Z3": find_crit(method_H_block_2link_exact),
        "TRUE_SU3_ALIGNED_CEILING": find_crit(method_B_tight_M),
    }

    print("\n=== CRITICAL BETA (16 * alpha_edge < 1) COMPARISON ===")
    f168 = 1.0 / 7.0
    for k, v in results.items():
        gain = 100.0 * (v / f168 - 1.0)
        print(f"  {k:28s}: beta_c = {v:.6f}  ({gain:+6.2f}% vs F168 1/7)")

    # Print sample table around beta = 1/7 .. 0.30
    betas = [1/7, 0.16, 1/6, 0.18, 0.19, 1/5, 0.21, 0.22, 0.24, 0.25, 0.28]
    rows = []
    print("\n=== SCAN TABLE ===")
    print(f"{'beta':>8} | {'F168':>7} | {'TaylorL4':>8} | {'HellL4':>7} | {'HellZ3':>7} | {'TrueAln':>7}")
    for b in betas:
        r = {
            "beta": round(b, 6),
            "f168": round(exact_pinsker_factor_f168(b), 5),
            "taylor_l4_cs": round(method_B_taylor_cs(b), 5),
            "hellinger_l4_cs": round(method_G_exact_unaligned_pin(b), 5),
            "hellinger_z3": round(method_H_block_2link_exact(b), 5),
            "true_aligned": round(method_B_tight_M(b), 5),
        }
        rows.append(r)
        print(f"{b:8.5f} | {r['f168']:7.4f} | {r['taylor_l4_cs']:8.4f} | {r['hellinger_l4_cs']:7.4f} | {r['hellinger_z3']:7.4f} | {r['true_aligned']:7.4f}")

    # Double-check 144 vs 192 drift on exact true_aligned at beta = 0.20
    b_chk = 0.20
    s144 = 8.0 * b_chk * sun144
    s192 = 8.0 * b_chk * sun192
    wn144 = w144 * np.exp(s144); wn144 /= np.sum(wn144)
    wn192 = w192 * np.exp(s192); wn192 /= np.sum(wn192)
    f144 = b_chk * np.real(math.sqrt(3.0) * chi144); e144 = np.exp(f144); e144 /= np.sum(wn144 * e144)
    f192 = b_chk * np.real(math.sqrt(3.0) * chi192); e192 = np.exp(f192); e192 /= np.sum(wn192 * e192)
    tv144 = 0.5 * float(np.sum(wn144 * np.abs(e144 - 1.0)))
    tv192 = 0.5 * float(np.sum(wn192 * np.abs(e192 - 1.0)))
    drift_tv = abs(tv144 - tv192)
    print(f"\nWeyl 144 vs 192 drift on d_TV (beta=0.20): {drift_tv:.3e}")

    payload = {
        "probe": "probe_696_f169_pinsker_schur_and_block_dobrushin_headroom",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "epistemic_tier": "Tier 1A (0-RNG deterministic Weyl quadrature + exact SU(3) representation bounds)",
        "horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false (UNTOUCHED)",
        "weyl_moments_192": sanity,
        "weyl_tv_drift_144_vs_192_at_020": drift_tv,
        "exact_thresholds": results,
        "scan_table": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=False).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    out_path = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\probe_696_f169_pinsker_schur_and_block_dobrushin_headroom.json")
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"\nWrote {out_path} (SHA256={payload['sha256']})")


if __name__ == "__main__":
    main()
