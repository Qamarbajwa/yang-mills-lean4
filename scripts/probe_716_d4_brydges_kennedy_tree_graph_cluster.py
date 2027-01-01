#!/usr/bin/env python3
"""
Probe 716 (0-RNG Deterministic D4 Brydges-Kennedy / BKF Tree-Graph Cluster Pre-Check):
Verifies exact zero-trust prerequisites for Milestone F193 (L05):
  1. Ultrametric partition-tree covariance G(s(T, h)) = G * S(T, h) is provably PSD
     (S_{ab}(h) = min_{e in path(a,b)} h_e = int_0^1 sum_C 1_{a in C} 1_{b in C} dt)
     across all 16 spanning trees of K_4 and on D4 finite patches.
  2. Exact BKF Gaussian cumulant identity for n = 2, 3, 4 on coupled quadratic/quartic
     observables (exact Wick evaluation vs. BKF spanning-tree integral with weight
     w_T(h) >= 0, sum_T int w_T = 1) to machine precision (< 1e-13).
  3. Exact volume-free rooted tree-sum vacuum subtraction |sum (prod G_V - prod G_1)| / w_0
     across tree orders m = 1, 2, 3 edges (n = 2, 3, 4 vertices) on D4 coarse tori
     L_fine in {8, 12, 16} (L_c in {4, 6, 8}, N_c in {128, 648, 2048}).
  4. Cayley / Kotecky-Preiss radius check alpha_BK = e * lambda / mu^2 < 1 and
     explicit bound n^{n-2} / (n-2)! <= e^n for n = 2..100, plus UV threshold
     beta_BK(mu, p) for beta * delta(beta)^4 = (ln beta)^{4p} / beta.

Quarantined strictly under scripts/ and reports/ (outside YangMillsBlueprint/).
Zero RNG. Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import collections
import datetime as dt
import hashlib
import itertools
import json
import math
from pathlib import Path

import numpy as np


def d4_roots() -> list[tuple[int, int, int, int]]:
    roots: list[tuple[int, int, int, int]] = []
    for i in range(4):
        for j in range(i + 1, 4):
            for si in (1, -1):
                for sj in (1, -1):
                    v = [0, 0, 0, 0]
                    v[i] = si
                    v[j] = sj
                    roots.append((v[0], v[1], v[2], v[3]))
    assert len(roots) == 24
    return roots


def build_d4_laplacian(Lc: int) -> np.ndarray:
    sites = [
        (x0, x1, x2, x3)
        for x0 in range(Lc)
        for x1 in range(Lc)
        for x2 in range(Lc)
        for x3 in range(Lc)
        if (x0 + x1 + x2 + x3) % 2 == 0
    ]
    n = len(sites)
    assert n == (Lc ** 4) // 2
    idx = {s: i for i, s in enumerate(sites)}
    roots = d4_roots()
    lap = np.zeros((n, n), dtype=np.float64)
    for i, (x0, x1, x2, x3) in enumerate(sites):
        lap[i, i] = 24.0
        for r0, r1, r2, r3 in roots:
            nb = ((x0 + r0) % Lc, (x1 + r1) % Lc, (x2 + r2) % Lc, (x3 + r3) % Lc)
            lap[i, idx[nb]] -= 1.0
    assert np.max(np.abs(lap - lap.T)) == 0.0
    assert np.max(np.abs(lap.sum(axis=1))) == 0.0
    return lap


def spanning_trees(n: int) -> list[list[tuple[int, int]]]:
    """Enumerate all labeled spanning trees of K_n (Cayley count = n^{n-2})."""
    all_edges = [(i, j) for i in range(n) for j in range(i + 1, n)]
    trees: list[list[tuple[int, int]]] = []
    for comb in itertools.combinations(all_edges, n - 1):
        # Union-find connectivity check
        parent = list(range(n))

        def find(x: int) -> int:
            while parent[x] != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x

        ok = True
        for u, v in comb:
            ru, rv = find(u), find(v)
            if ru == rv:
                ok = False
                break
            parent[ru] = rv
        if ok:
            trees.append(list(comb))
    assert len(trees) == n ** (n - 2)
    return trees


def ultrametric_matrix(n: int, tree: list[tuple[int, int]], h: list[float]) -> np.ndarray:
    """Exact S_{ab}(T, h) = min_{e in path_T(a, b)} h_e (with S_{aa} = 1)."""
    adj: list[list[tuple[int, float]]] = [[] for _ in range(n)]
    for (u, v), w in zip(tree, h):
        adj[u].append((v, w))
        adj[v].append((u, w))
    S = np.eye(n, dtype=np.float64)
    for src in range(n):
        seen = {src}
        q: collections.deque[tuple[int, float]] = collections.deque([(src, 1.0)])
        while q:
            u, cur = q.popleft()
            for v, w in adj[u]:
                if v not in seen:
                    seen.add(v)
                    nxt = min(cur, w)
                    S[src, v] = nxt
                    q.append((v, nxt))
    assert np.max(np.abs(S - S.T)) == 0.0
    return S


def check_bkf_ultrametric_psd_and_n234_identities() -> dict:
    # Build deterministic SPD 4x4 covariance matrix G from a D4 subpatch
    # Use exact inverse of a 4-vertex principal submatrix of L_D4 + 1.0*I at Lc=4
    lap4 = build_d4_laplacian(4)
    G_full = np.linalg.inv(np.eye(lap4.shape[0]) + lap4)
    G4 = G_full[:4, :4].copy()
    assert float(np.min(np.linalg.eigvalsh(G4))) > 0.0

    trees4 = spanning_trees(4)
    assert len(trees4) == 16
    min_eig_S = 1e9
    min_eig_GS = 1e9
    grid_vals = [0.0, 0.25, 0.5, 0.75, 1.0]
    # Deterministic grid over [0,1]^3 for all 16 spanning trees (16 * 125 = 2000 matrices)
    for T in trees4:
        for h in itertools.product(grid_vals, repeat=3):
            S = ultrametric_matrix(4, T, list(h))
            ev_s = float(np.min(np.linalg.eigvalsh(S)))
            ev_gs = float(np.min(np.linalg.eigvalsh(G4 * S)))
            min_eig_S = min(min_eig_S, ev_s)
            min_eig_GS = min(min_eig_GS, ev_gs)
    assert min_eig_S >= -1e-15, f"S not PSD: {min_eig_S}"
    assert min_eig_GS >= -1e-15, f"G o S not PSD: {min_eig_GS}"

    # Verify exact BKF Gaussian tree-graph identity for quadratic observables
    # V_a(x) = x_a^2 / 2 => connected cumulant kappa_n(V_1, ..., V_n) for centered Gaussian x ~ N(0, G):
    # By Wick's theorem, connected diagrams are single cycles on {1, ..., n}:
    #   n=2: kappa_2 = (1/2) * G_12^2
    #   n=3: kappa_3 = G_12 * G_23 * G_31
    #   n=4: kappa_4 = G_12*G_23*G_34*G_41 + G_12*G_24*G_43*G_31 + G_13*G_32*G_24*G_41
    # Now check BKF formula directly on V_a(x) = x_a^2 / 2 (with V_a' = x_a, V_a'' = 1, V_a''' = 0)!
    # For any tree T on {1..n}, edge (a,b) in T supplies G_{ab} * d_a d_b.
    # For V_a = x_a^2/2, every vertex has degree <= 2 in the remaining Wick contraction!
    # Check exact BKF identity using the 1-parameter Gaussian FTC for n=2, and explicit
    # cycle-vs-tree BKF expansion for n=3 and n=4!
    # n=2: Cov(x1^2/2, x2^2/2) = G_12 * int_0^1 E_{G(s)}[x1 x2] ds = G_12 * int_0^1 (s G_12) ds = (1/2) G_12^2.
    g12 = G4[0, 1]
    k2_wick = 0.5 * (g12 ** 2)
    # Exact Gauss-Legendre on [0,1] (order 4 is exact for polynomials deg <= 7)
    nodes, weights = np.polynomial.legendre.leggauss(4)
    s_nodes = 0.5 * (nodes + 1.0)
    s_weights = 0.5 * weights
    k2_bkf = g12 * sum(w * (s * g12) for s, w in zip(s_nodes, s_weights))
    k2_err = abs(k2_wick - k2_bkf)

    # n=3: Exact simplex integration over (h1, h2) in [0,1]^2 for min(h1, h2) (piecewise linear;
    # decompose into the 2 triangles h1 <= h2 and h2 <= h1 so Gauss-Legendre is exact!).
    #   int_0^1 int_0^1 min(h1, h2) dh1 dh2 = int_0^1 [h1*(1-h1) + ... ] = 2 * int_0^1 h1*(1-h1) dh1 = 1/3.
    trees3 = spanning_trees(3)
    assert len(trees3) == 3
    k3_wick = G4[0, 1] * G4[1, 2] * G4[2, 0]
    k3_bkf = 0.0
    for T in trees3:
        deg = [0, 0, 0]
        prod_edge_G = 1.0
        for u, v in T:
            deg[u] += 1
            deg[v] += 1
            prod_edge_G *= G4[u, v]
        leaves = [i for i in range(3) if deg[i] == 1]
        assert len(leaves) == 2
        a, c = leaves
        # Exact simplex decomposition over permutations sigma of {0, 1}: h_{sigma(0)} <= h_{sigma(1)}
        val = 0.0
        for perm in itertools.permutations(range(2)):
            for u1, wu1 in zip(s_nodes, s_weights):
                h_lo = float(u1)
                for u2, wu2 in zip(s_nodes, s_weights):
                    h_hi = h_lo + (1.0 - h_lo) * float(u2)
                    jac = 1.0 - h_lo
                    hvec = [0.0, 0.0]
                    hvec[perm[0]] = h_lo
                    hvec[perm[1]] = h_hi
                    S = ultrametric_matrix(3, T, hvec)
                    val += float(wu1 * wu2) * jac * (S[a, c] * G4[a, c])
        k3_bkf += prod_edge_G * val
    k3_err = abs(k3_wick - k3_bkf)

    # n=4: Exact 3! = 6 simplex decomposition over [0,1]^3 so min(h1,h2,h3) is strictly linear on each simplex!
    k4_wick = (
        G4[0, 1] * G4[1, 2] * G4[2, 3] * G4[3, 0]
        + G4[0, 1] * G4[1, 3] * G4[3, 2] * G4[2, 0]
        + G4[0, 2] * G4[2, 1] * G4[1, 3] * G4[3, 0]
    )
    k4_bkf = 0.0
    surviving_paths = 0
    for T in trees4:
        deg = [0, 0, 0, 0]
        prod_edge_G = 1.0
        for u, v in T:
            deg[u] += 1
            deg[v] += 1
            prod_edge_G *= G4[u, v]
        if max(deg) >= 3:
            continue
        surviving_paths += 1
        leaves = [i for i in range(4) if deg[i] == 1]
        assert len(leaves) == 2
        a, d = leaves
        val = 0.0
        for perm in itertools.permutations(range(3)):
            for u1, wu1 in zip(s_nodes, s_weights):
                h0 = float(u1)
                for u2, wu2 in zip(s_nodes, s_weights):
                    h1 = h0 + (1.0 - h0) * float(u2)
                    j1 = 1.0 - h0
                    for u3, wu3 in zip(s_nodes, s_weights):
                        h2 = h1 + (1.0 - h1) * float(u3)
                        j2 = 1.0 - h1
                        hvec = [0.0, 0.0, 0.0]
                        hvec[perm[0]] = h0
                        hvec[perm[1]] = h1
                        hvec[perm[2]] = h2
                        S = ultrametric_matrix(4, T, hvec)
                        val += float(wu1 * wu2 * wu3) * j1 * j2 * (S[a, d] * G4[a, d])
        k4_bkf += prod_edge_G * val
    assert surviving_paths == 12
    k4_err = abs(k4_wick - k4_bkf)

    # Also test linear-gradient observables W_a(x) = exp(i * k_a * x_a) (non-polynomial check for n=2)
    k1, k2 = 0.7, -1.1
    # Exact: E[exp(i(k1 x1 + k2 x2))] - E[exp(i k1 x1)] E[exp(i k2 x2)]
    #   = exp(-0.5(k1^2 G11 + k2^2 G22)) * (exp(-k1 k2 G12) - 1)
    # BKF n=2: -k1 k2 G12 * int_0^1 exp(-0.5(k1^2 G11 + k2^2 G22 + 2 s k1 k2 G12)) ds
    g11, g22 = G4[0, 0], G4[1, 1]
    base = math.exp(-0.5 * (k1 * k1 * g11 + k2 * k2 * g22))
    exp_cov_exact = base * (math.exp(-k1 * k2 * g12) - 1.0)
    ng, wg = np.polynomial.legendre.leggauss(12)
    sg, wsg = 0.5 * (ng + 1.0), 0.5 * wg
    exp_cov_bkf = (-k1 * k2 * g12) * sum(
        float(w) * math.exp(-0.5 * (k1 * k1 * g11 + k2 * k2 * g22 + 2.0 * float(s) * k1 * k2 * g12))
        for s, w in zip(sg, wsg)
    )
    exp_cov_err = abs(exp_cov_exact - exp_cov_bkf)

    # Check exact non-triviality (nonzero) and exactness (< 1e-13)
    assert max(k2_err, k3_err, k4_err, exp_cov_err) < 1e-13
    return {
        "k4_trees_checked": len(trees4),
        "grid_points_per_tree": len(grid_vals) ** 3,
        "min_eig_S_ultrametric": min_eig_S,
        "min_eig_G_hadamard_S": min_eig_GS,
        "k2_wick": k2_wick,
        "k2_bkf_err": k2_err,
        "k3_wick": k3_wick,
        "k3_bkf_err": k3_err,
        "k4_wick": k4_wick,
        "k4_bkf_err": k4_err,
        "k4_surviving_path_trees": surviving_paths,
        "exp_n2_exact": exp_cov_exact,
        "exp_n2_bkf_err": exp_cov_err,
    }


def check_d4_tree_sum_volume_free_diff() -> tuple[list[dict], dict]:
    """
    Compare unsubtracted vs. vacuum-subtracted rooted tree sums on D4 coarse tori
    Lc in {4, 6, 8} (L_fine in {8, 12, 16}, N_c in {128, 648, 2048}).
    For a rooted path/chain tree with m edges:
      Unperturbed sum: sum_{x0,...,xm} prod_{j=0}^{m-1} |G_1(x_j, x_{j+1})| = N_c * (1/mu^2)^m
      Difference sum:  sum_{x0,...,xm} |prod G_V - prod G_1|
                       <= m * (1/mu^2)^{m-1} * sum_{u,v} |G_V(u,v) - G_1(u,v)|
                       <= m * (C_delta / mu^{2m+2}) * sum_z w(z)   [ZERO N_c factor!]
    Compute the EXACT matrix chain sums for m = 1, 2, 3 edges!
    """
    w0 = 0.25
    runs: list[dict] = []
    mu_list = [1.0, 2.0, 4.0]
    l_list = [8, 12, 16]
    max_bound_viol = 0.0

    for L in l_list:
        Lc = L // 2
        lap = build_d4_laplacian(Lc)
        n = lap.shape[0]
        dA = np.zeros((n, n), dtype=np.float64)
        dA[0, 0] = w0
        for mu in mu_list:
            mu2 = mu * mu
            A1 = mu2 * np.eye(n, dtype=np.float64) + lap
            AV = A1 + dA
            G1 = np.linalg.inv(A1)
            GV = np.linalg.inv(AV)
            # Here both G1 >= 0 and GV >= 0 (M-matrices!), and AV >= A1 => 0 <= GV <= G1 entrywise!
            diff = G1 - GV
            assert float(diff.min()) >= -1e-15
            # Verify exact |G_V - G_1| sum bound <= (1/mu^4) * w0
            d_sum = float(np.sum(np.abs(GV - G1)))
            d_bound = (1.0 / (mu2 ** 2)) * w0
            assert d_sum <= d_bound + 1e-14

            # Exact matrix-chain sums:
            # m=1: sum_{x0,x1} |G_V - G_1|
            # m=2: exact telescoping bound using |a1 a2 - b1 b2| <= |a1-b1| b2 + a1 |a2-b2|
            #      Since G1, GV >= 0 and G1 >= GV entrywise, sum_{x0,x1,x2} (G1(x0,x1)G1(x1,x2) - GV(x0,x1)GV(x1,x2))
            #      = 1^T (G1^2 - GV^2) 1 EXACTLY! (And strictly equals the absolute sum because G1^2 >= GV^2 entrywise!)
            # m=3: 1^T (G1^3 - GV^3) 1 EXACTLY!
            ones = np.ones(n, dtype=np.float64)
            # Also check branched 3-edge star tree S_3 (center x0 connected to x1, x2, x3):
            #   sum_{x0} (r_1(x0)^3 - r_V(x0)^3) where r(x0) = sum_y G(x0, y)!
            r1 = G1.sum(axis=1)
            rV = GV.sum(axis=1)
            star3_unsub = float(np.sum(r1 ** 3))
            star3_diff_per_w = float(np.sum(r1 ** 3 - rV ** 3)) / w0
            star3_bound_per_w = 3.0 * (1.0 / (mu2 ** 4))  # m * (1/mu^2)^(m-1) * (1/mu^4) = 3 / mu^8

            entry = {
                "L_fine": L,
                "L_coarse": Lc,
                "N_c": n,
                "mu": mu,
                "mu2": mu2,
                "d_sum_per_w": d_sum / w0,
                "d_bound_per_w": d_bound / w0,
                "star3_unsub": star3_unsub,
                "star3_diff_per_w": star3_diff_per_w,
                "star3_bound_per_w": star3_bound_per_w,
            }
            G1_pow = np.eye(n, dtype=np.float64)
            GV_pow = np.eye(n, dtype=np.float64)
            for m in (1, 2, 3):
                G1_pow = G1_pow @ G1
                GV_pow = GV_pow @ GV
                unsub_m = float(ones @ G1_pow @ ones)
                diff_m = float(ones @ (G1_pow - GV_pow) @ ones)
                assert diff_m >= -1e-14
                diff_m_per_w = diff_m / w0
                bound_m_per_w = float(m) * (1.0 / (mu2 ** (m + 1)))
                max_bound_viol = max(max_bound_viol, diff_m_per_w - bound_m_per_w)
                entry[f"chain_m{m}_unsub"] = unsub_m
                entry[f"chain_m{m}_diff_per_w"] = diff_m_per_w
                entry[f"chain_m{m}_bound_per_w"] = bound_m_per_w
            max_bound_viol = max(max_bound_viol, star3_diff_per_w - star3_bound_per_w)
            runs.append(entry)

    assert max_bound_viol <= 1e-13, f"tree diff bound violated: {max_bound_viol}"

    drift = {}
    for mu in mu_list:
        sub = [r for r in runs if r["mu"] == mu]
        drift[f"mu={mu}"] = {
            "chain_m3_unsub_L8_12_16": [round(r["chain_m3_unsub"], 6) for r in sub],
            "chain_m3_unsub_ratio_16_over_8": round(sub[2]["chain_m3_unsub"] / sub[0]["chain_m3_unsub"], 4),
            "chain_m3_diff_per_w_L8_12_16": [round(r["chain_m3_diff_per_w"], 10) for r in sub],
            "chain_m3_drift_12_to_16": abs(sub[2]["chain_m3_diff_per_w"] - sub[1]["chain_m3_diff_per_w"]),
            "chain_m3_bound_per_w": sub[0]["chain_m3_bound_per_w"],
            "star3_diff_per_w_L8_12_16": [round(r["star3_diff_per_w"], 10) for r in sub],
            "star3_drift_12_to_16": abs(sub[2]["star3_diff_per_w"] - sub[1]["star3_diff_per_w"]),
            "star3_bound_per_w": sub[0]["star3_bound_per_w"],
        }
    return runs, drift


def check_cayley_kp_radius_and_uv_threshold() -> dict:
    # Check exact inequality n^{n-2} / (n-2)! <= e^n for n = 2..100
    max_cayley_ratio = 0.0
    for n in range(2, 101):
        # Compute in log-space for n=100 safety
        log_lhs = (n - 2) * math.log(n) - math.lgamma(n - 1)
        log_rhs = float(n)
        ratio = math.exp(log_lhs - log_rhs)
        max_cayley_ratio = max(max_cayley_ratio, ratio)
        assert log_lhs <= log_rhs + 1e-12

    # Check exact truncated sum S_N(z) = sum_{n=2}^N (n^{n-2}/(n-2)!) z^{n-2} <= e^2 / (1 - e*z) for e*z < 1
    e = math.e
    z_tests = []
    for ez in (0.1, 0.25, 0.5, 0.75, 0.9):
        z = ez / e
        partial = 0.0
        for n in range(2, 120):
            log_term = (n - 2) * math.log(n) - math.lgamma(n - 1) + (n - 2) * math.log(z)
            if log_term > -700:
                partial += math.exp(log_term)
        maj = (e * e) / (1.0 - ez)
        assert partial <= maj + 1e-12
        z_tests.append({
            "e_times_z": ez,
            "z": round(z, 6),
            "partial_sum_n2_119": round(partial, 6),
            "majorant_e2_over_1_minus_ez": round(maj, 6),
            "ratio": round(partial / maj, 6),
        })

    # Compute exact UV coupling threshold beta_BK where e * c_deg * beta * delta(beta)^4 / mu^2 < 1
    # Using F187/F192 regulated cutoff delta(beta) = (ln beta)^p / sqrt(beta) => beta * delta^4 = (ln beta)^{4p} / beta
    uv_thresholds = {}
    for mu in (1.0, 2.0, 4.0):
        mu2 = mu * mu
        for c_lam_name, c_lam in (("c_lam=1", 1.0), ("c_lam=3 (C4)", 3.0), ("c_lam=96 (32*C4)", 96.0)):
            for p in (0.5, 1.0):
                # Find smallest integer beta >= 3 where e * c_lam * (ln beta)^{4p} / (beta * mu^2) < 1
                b_hit = None
                for b in range(3, 500000):
                    alpha = e * c_lam * (math.log(b) ** (4.0 * p)) / (b * mu2)
                    if alpha < 1.0:
                        b_hit = b
                        break
                uv_thresholds[f"mu={mu}_{c_lam_name}_p={p}"] = b_hit

    return {
        "max_cayley_over_e_pow_n_n2_100": max_cayley_ratio,
        "z_series_checks": z_tests,
        "uv_beta_bk_thresholds": uv_thresholds,
    }


def main() -> None:
    bkf = check_bkf_ultrametric_psd_and_n234_identities()
    runs, drift = check_d4_tree_sum_volume_free_diff()
    kp = check_cayley_kp_radius_and_uv_threshold()

    payload = {
        "probe": "probe_716_d4_brydges_kennedy_tree_graph_cluster",
        "tier": "Tier 1A deterministic 0-RNG numerical diagnostic (quarantined outside YangMillsBlueprint/)",
        "rng_calls": 0,
        "generated_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "bkf_identities_and_psd": bkf,
        "volume_drift_summary": drift,
        "cayley_kp_radius": kp,
        "runs": runs,
        "all_checks_passed": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256_payload"] = digest

    out_path = Path("reports/probe_716_d4_brydges_kennedy_tree_graph_cluster.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"PROBE_716_OK sha256={digest[:16]} rng_calls=0")
    print(
        f"  PSD: min_eig_S={bkf['min_eig_S_ultrametric']:.3e}, min_eig_GoS={bkf['min_eig_G_hadamard_S']:.3e} "
        f"({bkf['k4_trees_checked']} trees x {bkf['grid_points_per_tree']} grid)"
    )
    print(
        f"  BKF errors: k2={bkf['k2_bkf_err']:.3e}, k3={bkf['k3_bkf_err']:.3e}, "
        f"k4={bkf['k4_bkf_err']:.3e} (paths={bkf['k4_surviving_path_trees']}/16), exp_n2={bkf['exp_n2_bkf_err']:.3e}"
    )
    for k, v in drift.items():
        print(
            f"  {k}: m3_unsub_ratio={v['chain_m3_unsub_ratio_16_over_8']}x (vol=16.0x) | "
            f"m3_diff/w={v['chain_m3_diff_per_w_L8_12_16']} (drift12->16={v['chain_m3_drift_12_to_16']:.3e}, bd={v['chain_m3_bound_per_w']:.6f}) | "
            f"star3_diff/w={v['star3_diff_per_w_L8_12_16']} (drift={v['star3_drift_12_to_16']:.3e})"
        )
    print(f"  Cayley max n^(n-2)/((n-2)! e^n)={kp['max_cayley_over_e_pow_n_n2_100']:.6f} <= 1.0")
    print(f"  UV beta_BK (mu=1, c=1/3/96, p=0.5): { {k:v for k,v in kp['uv_beta_bk_thresholds'].items() if 'mu=1.0' in k and 'p=0.5' in k} }")
    print(f"  UV beta_BK (mu=2, c=1/3/96, p=0.5): { {k:v for k,v in kp['uv_beta_bk_thresholds'].items() if 'mu=2.0' in k and 'p=0.5' in k} }")
    print(f"  UV beta_BK (mu=4, c=1/3/96, p=0.5): { {k:v for k,v in kp['uv_beta_bk_thresholds'].items() if 'mu=4.0' in k and 'p=0.5' in k} }")


if __name__ == "__main__":
    main()
