#!/usr/bin/env python3
"""
Probe 713 (0-RNG Deterministic D4 Locality & Volume-Free Resolvent Difference Diagnostic):
Tests exact 1st- and 2nd-order resolvent identities, Combes-Thomas exponential decay matching
F175's rho = 24 / (mu^2 + 24), volume-independence of sum_y |G_V(y,y) - G_1(y,y)| / w_{z0},
linear odd-trace cancellation, and cubic Wick covariance collapse
sum_{y,y'} |G_V(y,y')^3 - G_1(y,y')^3| / w_{z0} on D4 coarse tori L_c = L/2 in {4, 6, 8}
(L in {8, 12, 16}, N_c in {128, 648, 2048}).

Quarantined strictly under scripts/ and reports/ (outside YangMillsBlueprint/).
Zero RNG. Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import collections
import datetime as dt
import hashlib
import json
import math
from pathlib import Path

import numpy as np


def d4_roots() -> list[tuple[int, int, int, int]]:
    """Exact 24 D4 root vectors matching F162 rootD4."""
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


def build_d4_graph(Lc: int) -> tuple[list[tuple[int, int, int, int]], dict[tuple[int, int, int, int], int], np.ndarray, np.ndarray]:
    """Build exact D4 torus SiteD4(Lc), 24-neighbor Laplacian L_D4, and BFS hop distances from site 0."""
    assert Lc % 2 == 0 and Lc >= 4
    sites: list[tuple[int, int, int, int]] = []
    for x0 in range(Lc):
        for x1 in range(Lc):
            for x2 in range(Lc):
                for x3 in range(Lc):
                    if (x0 + x1 + x2 + x3) % 2 == 0:
                        sites.append((x0, x1, x2, x3))
    n = len(sites)
    assert n == (Lc ** 4) // 2
    idx = {s: i for i, s in enumerate(sites)}
    roots = d4_roots()
    lap = np.zeros((n, n), dtype=np.float64)
    adj: list[list[int]] = [[] for _ in range(n)]
    for i, (x0, x1, x2, x3) in enumerate(sites):
        lap[i, i] = 24.0
        for r0, r1, r2, r3 in roots:
            nb = ((x0 + r0) % Lc, (x1 + r1) % Lc, (x2 + r2) % Lc, (x3 + r3) % Lc)
            j = idx[nb]
            lap[i, j] -= 1.0
            adj[i].append(j)
    # Check exact row-sum = 0, symmetry, and degree = 24
    assert np.max(np.abs(lap.sum(axis=1))) == 0.0
    assert np.max(np.abs(lap - lap.T)) == 0.0
    assert all(len(set(nb)) == 24 for nb in adj)

    # Exact BFS hop distance from site z0 = 0
    dist0 = np.full(n, -1, dtype=np.int64)
    dist0[0] = 0
    q: collections.deque[int] = collections.deque([0])
    while q:
        u = q.popleft()
        for v in adj[u]:
            if dist0[v] == -1:
                dist0[v] = dist0[u] + 1
                q.append(v)
    assert int(dist0.min()) == 0
    return sites, idx, lap, dist0


def main() -> None:
    mu_list = [1.0, 2.0, 4.0]
    l_fine_list = [8, 12, 16]
    results: list[dict] = []

    max_id1_err = 0.0
    max_id2_err = 0.0
    max_ct_violation = 0.0
    max_l1_norm_err = 0.0
    max_linear_trace_err = 0.0
    max_odd_even_quadratic_ratio = 0.0

    # Pre-verify 24-root D4 graph & exact identities
    for L in l_fine_list:
        Lc = L // 2
        sites, idx, lap, dist0 = build_d4_graph(Lc)
        n = len(sites)
        z0 = 0
        # First neighbor z1 along (1, 1, 0, 0)
        z1 = idx[(1 % Lc, 1 % Lc, 0, 0)]
        # Second neighbor z2 along (1, -1, 0, 0)
        z2 = idx[(1 % Lc, (Lc - 1) % Lc, 0, 0)]
        max_d = int(dist0.max())

        for mu in mu_list:
            mu2 = mu * mu
            rho = 24.0 / (mu2 + 24.0)
            # Translation-invariant flat Hessian A_1 = mu^2 I + L_D4
            A1 = mu2 * np.eye(n, dtype=np.float64) + lap
            G1 = np.linalg.inv(A1)
            I_n = np.eye(n, dtype=np.float64)

            # Verify G1 >= 0, exact row-sum = 1/mu^2, and F175 Combes-Thomas bound G1(0, y) <= rho^{d(0,y)} / mu^2
            g1_min = float(G1.min())
            row_sum_err = float(np.max(np.abs(G1.sum(axis=1) - 1.0 / mu2)))
            ct_bound_y = (rho ** dist0) / mu2
            ct_ratio_max = float(np.max(G1[z0, :] / ct_bound_y))
            max_ct_violation = max(max_ct_violation, ct_ratio_max - 1.0)
            max_l1_norm_err = max(max_l1_norm_err, row_sum_err)

            # Check weighted Combes-Thomas sum using alpha where 24(e^alpha - 1) = mu^2 / 2
            alpha = math.log(1.0 + mu2 / 48.0)
            ct_weighted_sum = float(np.sum(np.exp(alpha * dist0) * np.abs(G1[z0, :])))
            ct_weighted_theory = 2.0 / mu2  # 1 / (mu^2 - 24(e^alpha - 1)) = 2 / mu^2

            # Case A: Gauge-invariant local positive diagonal density w_{z0} = 0.25
            w0 = 0.25
            dA_diag = np.zeros((n, n), dtype=np.float64)
            dA_diag[z0, z0] = w0
            AV_diag = A1 + dA_diag
            GV_diag = np.linalg.inv(AV_diag)

            diff_diag = GV_diag - G1
            rhs1_diag = -GV_diag @ dA_diag @ G1
            rhs2_diag = -G1 @ dA_diag @ G1 + G1 @ dA_diag @ GV_diag @ dA_diag @ G1
            id1_err = float(np.max(np.abs(diff_diag - rhs1_diag)))
            id2_err = float(np.max(np.abs(diff_diag - rhs2_diag)))
            max_id1_err = max(max_id1_err, id1_err)
            max_id2_err = max(max_id2_err, id2_err)

            diag_l1_per_w = float(np.sum(np.abs(np.diag(diff_diag)))) / w0
            full_l1_per_w = float(np.sum(np.abs(diff_diag))) / w0
            wick_cube_per_w = float(np.sum(np.abs(GV_diag ** 3 - G1 ** 3))) / w0
            # Compare against naive unsubtracted volume sums
            unsub_diag_sum = float(np.sum(np.abs(np.diag(G1))))
            unsub_wick_sum = float(np.sum(np.abs(G1 ** 3)))
            unsub_wick_naive_nc2 = float(n * n * (G1[z0, z0] ** 3))

            # Theoretical L-independent upper bounds proved via F175 + 1st-order resolvent:
            # sum_y |GV(y,y) - G1(y,y)| <= (1/mu^4) * sum_{z,z'} |dA(z,z')|
            # sum_{y,y'} |GV^3 - G1^3| <= (3/mu^8) * sum_{z,z'} |dA(z,z')|
            l1_dA_diag = float(np.sum(np.abs(dA_diag)))
            bound_diag_l1_per_w = (1.0 / (mu2 ** 2)) * (l1_dA_diag / w0)
            bound_wick_per_w = (3.0 / (mu2 ** 4)) * (l1_dA_diag / w0)
            # Sharper bound using M = G1(0,0) (since AV >= A1 > 0, 0 <= GV(y,y') <= G1(y,y') here)
            M_exact = float(np.max(np.abs(G1)))
            bound_wick_sharp_per_w = 3.0 * (M_exact ** 2) * (1.0 / mu2) * (1.0 / mu2) * (l1_dA_diag / w0)

            # Case B: Plaquette-like rank-1 positive semidefinite coupling dA_plq = w0 (e_{z0}-e_{z1})(e_{z0}-e_{z1})^T
            v_plq = np.zeros(n, dtype=np.float64)
            v_plq[z0] = 1.0
            v_plq[z1] = -1.0
            dA_plq = w0 * np.outer(v_plq, v_plq)
            GV_plq = np.linalg.inv(A1 + dA_plq)
            diff_plq = GV_plq - G1
            plq_id1_err = float(np.max(np.abs(diff_plq - (-GV_plq @ dA_plq @ G1))))
            plq_id2_err = float(np.max(np.abs(diff_plq - (-G1 @ dA_plq @ G1 + G1 @ dA_plq @ GV_plq @ dA_plq @ G1))))
            max_id1_err = max(max_id1_err, plq_id1_err)
            max_id2_err = max(max_id2_err, plq_id2_err)
            plq_diag_l1_per_w = float(np.sum(np.abs(np.diag(diff_plq)))) / w0
            plq_wick_per_w = float(np.sum(np.abs(GV_plq ** 3 - G1 ** 3))) / w0

            # Case C: Odd + Even perturbation dA = eps * dA1 + eps^2 * dA2 (2nd-order resolvent & trace cancellation)
            # Local symmetric zero-mean sign-flipping pair (like SU(3) gauge field odd linear link insertion):
            # dA1 = (e_{z0} e_{z1}^T + e_{z1} e_{z0}^T) - (e_{z0} e_{z2}^T + e_{z2} e_{z0}^T)
            # By D4 symmetry between z1=(1,1,0,0) and z2=(1,-1,0,0), G1^2(z1,z0) == G1^2(z2,z0)
            # => Tr(G1 * dA1 * G1) == 0 EXACTLY! Even though dA1 is symmetric and O(1)!
            dA1 = np.zeros((n, n), dtype=np.float64)
            dA1[z0, z1] = dA1[z1, z0] = 1.0
            dA1[z0, z2] = dA1[z2, z0] = -1.0
            dA2 = np.zeros((n, n), dtype=np.float64)
            dA2[z0, z0] = 1.0
            lin_trace = float(np.trace(G1 @ dA1 @ G1))
            max_linear_trace_err = max(max_linear_trace_err, abs(lin_trace))

            # Sweep eps to verify Tr(G_V - G_1) / eps^2 converges cleanly (NO O(eps) term!)
            oe_ratios: dict[str, float] = {}
            for eps in (0.1, 0.05, 0.025):
                dA_oe = eps * dA1 + (eps * eps) * dA2
                GV_oe = np.linalg.inv(A1 + dA_oe)
                # Ensure SPD
                eigs_min = float(np.min(np.linalg.eigvalsh(A1 + dA_oe)))
                assert eigs_min > 0.0
                diff_oe = GV_oe - G1
                rhs2_oe = -G1 @ dA_oe @ G1 + G1 @ dA_oe @ GV_oe @ dA_oe @ G1
                max_id2_err = max(max_id2_err, float(np.max(np.abs(diff_oe - rhs2_oe))))
                tr_diff_per_eps2 = abs(float(np.trace(diff_oe))) / (eps * eps)
                oe_ratios[f"eps={eps}"] = round(tr_diff_per_eps2, 10)
                max_odd_even_quadratic_ratio = max(max_odd_even_quadratic_ratio, tr_diff_per_eps2)

            # Check linear-trace ratio difference between eps=0.05 and eps=0.025 (O(eps^2) drift only)
            oe_quad_drift = abs(oe_ratios["eps=0.05"] - oe_ratios["eps=0.025"])

            # Verify exact distance-resolved max |G1(0, y)| profile (sanity for Combes-Thomas)
            dist_profile = {}
            for d in range(min(max_d + 1, 5)):
                mask = dist0 == d
                dist_profile[str(d)] = {
                    "count": int(np.sum(mask)),
                    "max_G1": float(np.max(G1[z0, mask])),
                    "ct_bound": float((rho ** d) / mu2),
                }

            results.append({
                "L_fine": L,
                "L_coarse": Lc,
                "N_c": n,
                "max_d4_dist": max_d,
                "mu": mu,
                "mu2": mu2,
                "f175_rho": round(rho, 12),
                "g1_min": g1_min,
                "row_sum_err": row_sum_err,
                "ct_max_ratio_G1_over_bound": ct_ratio_max,
                "ct_alpha": round(alpha, 12),
                "ct_weighted_sum": ct_weighted_sum,
                "ct_weighted_theory": ct_weighted_theory,
                "diag_l1_per_w": diag_l1_per_w,
                "full_l1_per_w": full_l1_per_w,
                "wick_cube_per_w": wick_cube_per_w,
                "bound_diag_l1_per_w": bound_diag_l1_per_w,
                "bound_wick_per_w": bound_wick_per_w,
                "bound_wick_sharp_per_w": bound_wick_sharp_per_w,
                "unsub_diag_sum": unsub_diag_sum,
                "unsub_wick_sum": unsub_wick_sum,
                "unsub_wick_naive_nc2": unsub_wick_naive_nc2,
                "plq_diag_l1_per_w": plq_diag_l1_per_w,
                "plq_wick_per_w": plq_wick_per_w,
                "odd_linear_trace_G1_dA1_G1": lin_trace,
                "odd_even_trace_over_eps2": oe_ratios,
                "odd_even_quad_drift_05_025": oe_quad_drift,
                "id1_err": id1_err,
                "id2_err": id2_err,
                "dist_profile": dist_profile,
            })

    # Compute exact finite-volume drift across Lc = 4 -> 6 -> 8 (Nc = 128 -> 648 -> 2048)
    volume_drift_summary = {}
    for mu in mu_list:
        sub = [r for r in results if r["mu"] == mu]
        d_vals = [r["diag_l1_per_w"] for r in sub]
        w_vals = [r["wick_cube_per_w"] for r in sub]
        p_vals = [r["plq_diag_l1_per_w"] for r in sub]
        pw_vals = [r["plq_wick_per_w"] for r in sub]
        u_diag = [r["unsub_diag_sum"] for r in sub]
        u_wick = [r["unsub_wick_sum"] for r in sub]
        volume_drift_summary[f"mu={mu}"] = {
            "diag_l1_per_w_L8_12_16": [round(x, 10) for x in d_vals],
            "diag_l1_drift_L12_to_L16": abs(d_vals[2] - d_vals[1]),
            "wick_cube_per_w_L8_12_16": [round(x, 10) for x in w_vals],
            "wick_cube_drift_L12_to_L16": abs(w_vals[2] - w_vals[1]),
            "plq_diag_l1_per_w_L8_12_16": [round(x, 10) for x in p_vals],
            "plq_wick_per_w_L8_12_16": [round(x, 10) for x in pw_vals],
            "unsub_diag_sum_L8_12_16": [round(x, 6) for x in u_diag],
            "unsub_wick_sum_L8_12_16": [round(x, 8) for x in u_wick],
            "unsub_scaling_ratio_L16_over_L8": round(u_diag[2] / u_diag[0], 4),
            "expected_volume_ratio_2048_over_128": 16.0,
        }

    # Exact fail-closed assertions
    assert max_id1_err < 1e-13, f"id1 err too high: {max_id1_err}"
    assert max_id2_err < 1e-13, f"id2 err too high: {max_id2_err}"
    assert max_ct_violation <= 1e-14, f"Combes-Thomas bound violated: {max_ct_violation}"
    assert max_l1_norm_err < 1e-13, f"row-sum err too high: {max_l1_norm_err}"
    assert max_linear_trace_err < 1e-14, f"linear odd trace nonzero: {max_linear_trace_err}"
    for r in results:
        assert r["diag_l1_per_w"] <= r["bound_diag_l1_per_w"] + 1e-15
        assert r["wick_cube_per_w"] <= r["bound_wick_per_w"] + 1e-15
        assert r["wick_cube_per_w"] <= r["bound_wick_sharp_per_w"] + 1e-15
        assert r["ct_weighted_sum"] <= r["ct_weighted_theory"] + 1e-13

    payload = {
        "probe": "probe_713_d4_resolvent_diff_locality",
        "tier": "Tier 1A deterministic 0-RNG numerical diagnostic (quarantined outside YangMillsBlueprint/)",
        "rng_calls": 0,
        "generated_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "f175_contraction_formula": "rho = 24 / (mu^2 + 24)",
        "global_checks": {
            "max_id1_err": max_id1_err,
            "max_id2_err": max_id2_err,
            "max_ct_violation": max_ct_violation,
            "max_row_sum_err": max_l1_norm_err,
            "max_linear_trace_err": max_linear_trace_err,
            "all_bounds_passed": True,
        },
        "volume_drift_summary": volume_drift_summary,
        "runs": results,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256_payload"] = digest

    out_path = Path("reports/probe_713_d4_resolvent_diff_locality.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"PROBE_713_OK sha256={digest[:16]} rng_calls=0")
    print(f"  max_id1_err={max_id1_err:.3e} max_id2_err={max_id2_err:.3e} max_ct_viol={max_ct_violation:.3e} max_lin_tr={max_linear_trace_err:.3e}")
    for k, v in volume_drift_summary.items():
        print(
            f"  {k}: diag_l1/w={v['diag_l1_per_w_L8_12_16']} (drift12->16={v['diag_l1_drift_L12_to_L16']:.3e}) | "
            f"wick3/w={v['wick_cube_per_w_L8_12_16']} (drift={v['wick_cube_drift_L12_to_L16']:.3e}) | "
            f"unsub_ratio={v['unsub_scaling_ratio_L16_over_L8']}x (vol=16.0x)"
        )
    for r in results:
        if r["L_fine"] == 16:
            print(
                f"  L=16 mu={r['mu']}: diag_l1/w={r['diag_l1_per_w']:.6f} <= {r['bound_diag_l1_per_w']:.6f} | "
                f"wick3/w={r['wick_cube_per_w']:.6e} <= {r['bound_wick_sharp_per_w']:.6e} | "
                f"ct_wsum={r['ct_weighted_sum']:.6f} <= {r['ct_weighted_theory']:.6f} | "
                f"oe_tr/eps2={r['odd_even_trace_over_eps2']}"
            )


if __name__ == "__main__":
    main()
