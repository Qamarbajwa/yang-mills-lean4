#!/usr/bin/env python3
"""
Probe 720 (0-RNG, deterministic, quarantined outside YangMillsBlueprint/):
Raw SU(3) Duhamel Factorial-Free Unitary Derivative Bound, V_anh Taylor Unification,
BKF Tree-Hub Geometric Factor (9^{n-1}), and Diamagnetic/Paramagnetic/Quartic Balance.

Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false stays untouched.
All results are Tier 1A deterministic numerical checks (0 RNG calls).
"""
from __future__ import annotations

import datetime as dt
import hashlib
import itertools
import json
import math
from pathlib import Path

import numpy as np
from scipy.linalg import expm


RNG_CALLS = 0


def op_norm(M: np.ndarray) -> float:
    return float(np.linalg.svd(M, compute_uv=False)[0])


def gell_mann_unit_op() -> list[np.ndarray]:
    """Return the 8 Hermitian traceless su(3) Gell-Mann generators normalized to ||H||_op = 1."""
    l1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128)
    l4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128)
    l5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128)
    l6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128)
    l7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128)
    l8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128) / math.sqrt(3.0)
    out = []
    for L in (l1, l2, l3, l4, l5, l6, l7, l8):
        out.append(L / op_norm(L))
    return out


def ordered_duhamel_integral(A: np.ndarray, Hs: list[np.ndarray]) -> np.ndarray:
    """
    Exact ordered Duhamel simplex integral:
      i^m int_{Delta_m} exp(i s_0 A) H_1 exp(i s_1 A) ... H_m exp(i s_m A) ds
    via the exact (m+1)x(m+1) block upper-triangular matrix exponential (zero quadrature error).
    """
    m = len(Hs)
    d = A.shape[0]
    B = np.zeros(((m + 1) * d, (m + 1) * d), dtype=np.complex128)
    iA = 1j * A
    for k in range(m + 1):
        B[k * d : (k + 1) * d, k * d : (k + 1) * d] = iA
    for k in range(m):
        B[k * d : (k + 1) * d, (k + 1) * d : (k + 2) * d] = 1j * Hs[k]
    E = expm(B)
    return E[0:d, m * d : (m + 1) * d]


def duhamel_dm_exp(A: np.ndarray, Hs: list[np.ndarray]) -> np.ndarray:
    """Exact m-th Frechet derivative D^m(exp(i A))[H_1, ..., H_m] = sum_{sigma in S_m} ordered integral."""
    total = np.zeros_like(A, dtype=np.complex128)
    for perm in itertools.permutations(Hs):
        total += ordered_duhamel_integral(A, list(perm))
    return total


def fd_mixed_deriv_exp(A: np.ndarray, Hs: list[np.ndarray], eps: float = 1e-3) -> np.ndarray:
    """Deterministic central finite-difference cross-check of D^m(exp(iA))[H_1..H_m]."""
    m = len(Hs)
    out = np.zeros_like(A, dtype=np.complex128)
    for signs in itertools.product((-1.0, 1.0), repeat=m):
        M = A.copy()
        w = 1.0
        for s, H in zip(signs, Hs):
            M = M + (s * eps) * H
            w *= s
        out += w * expm(1j * M)
    return out / ((2.0 * eps) ** m)


def wilson_triangle_action(A1: np.ndarray, A2: np.ndarray, A3: np.ndarray) -> float:
    U = expm(1j * A1) @ expm(1j * A2) @ expm(1j * A3)
    return float(1.0 - np.real(np.trace(U)) / 3.0)


def s2_quad_action(A1: np.ndarray, A2: np.ndarray, A3: np.ndarray) -> float:
    X = A1 + A2 + A3
    return float(np.real(np.trace(X @ X)) / 6.0)


def s_triangle_dm_exact(As: list[np.ndarray], link_idxs: list[int], Hs: list[np.ndarray]) -> float:
    """Exact m-th mixed partial derivative of S_tri(U1 U2 U3) with respect to (link_idxs[j], Hs[j])."""
    m = len(link_idxs)
    by_link: list[list[np.ndarray]] = [[], [], []]
    for li, H in zip(link_idxs, Hs):
        by_link[li].append(H)
    # Sum over assignments is already factored by grouping derivatives on each link!
    factors = []
    for li in range(3):
        if not by_link[li]:
            factors.append(expm(1j * As[li]))
        else:
            factors.append(duhamel_dm_exp(As[li], by_link[li]))
    prod = factors[0] @ factors[1] @ factors[2]
    return float(-np.real(np.trace(prod)) / 3.0)


def part1_duhamel_verification() -> dict:
    G = gell_mann_unit_op()
    # Verify unit operator norms and Hermiticity/tracelessness
    gen_checks = {
        "max_norm_err": max(abs(op_norm(H) - 1.0) for H in G),
        "max_herm_err": max(op_norm(H - H.conj().T) for H in G),
        "max_trace_err": max(abs(np.trace(H)) for H in G),
    }
    # Deterministic non-commuting Hermitian base matrix A_dir with unit op norm
    A_raw = 0.7 * G[0] - 0.5 * G[2] + 0.4 * G[4] + 0.3 * G[6] + 0.25 * G[7]
    A_dir = A_raw / op_norm(A_raw)
    Hs_all = [G[1], G[3], G[5], G[7]]
    # Verify normalized
    H_norms = [op_norm(H) for H in Hs_all]

    results = []
    eps_map = {1: 1e-5, 2: 1e-3, 3: 5e-3, 4: 1.5e-2}
    for norm_A in (0.2, 1.0, 5.0):
        A = norm_A * A_dir
        for m in (1, 2, 3, 4):
            Hs = Hs_all[:m]
            D = duhamel_dm_exp(A, Hs)
            d_norm = op_norm(D)
            FD = fd_mixed_deriv_exp(A, Hs, eps=eps_map[m])
            fd_err = op_norm(D - FD)
            results.append({
                "norm_A": norm_A,
                "m": m,
                "duhamel_op_norm": d_norm,
                "le_1_ok": bool(d_norm <= 1.0 + 1e-13),
                "fd_cross_check_err": fd_err,
            })

    # Sharp commuting limit check (diagonal A, H = G[2] normalized)
    comm_checks = []
    A_comm = 1.7 * G[2]
    H_comm = G[2]
    for m in (1, 2, 3, 4):
        D_c = duhamel_dm_exp(A_comm, [H_comm] * m)
        c_norm = op_norm(D_c)
        comm_checks.append({
            "m": m,
            "op_norm": c_norm,
            "err_from_1": abs(c_norm - 1.0),
        })

    # 3-link triangle mixed derivative |d_{t1} d_{t2} d_{t3} S_tri| <= 1.0
    A1 = 0.8 * G[0] + 0.3 * G[2] - 0.2 * G[5]
    A2 = -0.5 * G[1] + 0.7 * G[3] + 0.4 * G[7]
    A3 = 0.6 * G[4] - 0.4 * G[6] + 0.5 * G[2]
    mixed_cases = [
        ([0, 1, 2], [G[0], G[3], G[5]]),
        ([0, 1, 2], [G[2], G[2], G[2]]),
        ([0, 1, 2], [G[1], G[4], G[7]]),
    ]
    tri_mixed = []
    for li, hs in mixed_cases:
        val = s_triangle_dm_exact([A1, A2, A3], li, hs)
        # FD check
        eps = 4e-3
        fd = 0.0
        for s1, s2, s3 in itertools.product((-1.0, 1.0), repeat=3):
            As_p = [A1 + s1 * eps * hs[0], A2 + s2 * eps * hs[1], A3 + s3 * eps * hs[2]]
            fd += (s1 * s2 * s3) * wilson_triangle_action(*As_p)
        fd /= (2.0 * eps) ** 3
        tri_mixed.append({
            "exact_val": val,
            "abs_val": abs(val),
            "le_1_ok": bool(abs(val) <= 1.0 + 1e-13),
            "fd_err": abs(val - fd),
        })

    return {
        "gen_checks": gen_checks,
        "H_norms": H_norms,
        "noncommuting_duhamel": results,
        "max_duhamel_op_norm": max(r["duhamel_op_norm"] for r in results),
        "all_le_1": all(r["le_1_ok"] for r in results),
        "commuting_sharp_checks": comm_checks,
        "max_comm_err_from_1": max(r["err_from_1"] for r in comm_checks),
        "triangle_mixed_3link": tri_mixed,
        "max_tri_mixed_abs": max(r["abs_val"] for r in tri_mixed),
        "all_tri_mixed_le_1": all(r["le_1_ok"] for r in tri_mixed),
    }


def v_anh_action(A1: np.ndarray, A2: np.ndarray, A3: np.ndarray) -> float:
    return wilson_triangle_action(A1, A2, A3) - s2_quad_action(A1, A2, A3)


def part2_vanh_and_bkf_hub() -> dict:
    G = gell_mann_unit_op()
    # Unit-norm deterministic non-commuting directions on the 3 triangle links
    B1 = (0.7 * G[0] + 0.5 * G[2] - 0.3 * G[4])
    B1 /= op_norm(B1)
    B2 = (-0.4 * G[1] + 0.8 * G[3] + 0.2 * G[5])
    B2 /= op_norm(B2)
    B3 = (0.5 * G[6] - 0.6 * G[7] + 0.4 * G[2])
    B3 /= op_norm(B3)

    # Also test exact aligned commuting case (worst-case S_tri = 1 - cos(3 delta) vs 9/2 delta^2)
    C_list = [(B1, B2, B3, "noncomm"), (G[2], G[2], G[2], "comm_diag"), (G[0], G[1], G[2], "su2_triple")]

    vanh_checks = []
    for delta in (0.02, 0.05, 0.10, 0.20, 0.35):
        for U1, U2, U3, label in C_list:
            A1, A2, A3 = delta * U1, delta * U2, delta * U3
            val0 = abs(v_anh_action(A1, A2, A3))
            bound0 = 4.5 * (delta ** 3)
            # D^1 V_anh over unit-norm basis directions on link 0,1,2
            max_d1 = 0.0
            max_d2 = 0.0
            max_d3 = 0.0
            max_d4 = 0.0
            for j, H in enumerate(G[:4]):
                for li in range(3):
                    d1_s = s_triangle_dm_exact([A1, A2, A3], [li], [H])
                    # D^1 S_2[li, H] = (1/3) Re Tr((A1+A2+A3) H)
                    d1_q = float(np.real(np.trace((A1 + A2 + A3) @ H)) / 3.0)
                    max_d1 = max(max_d1, abs(d1_s - d1_q))
            # D^2 V_anh on deterministic pairs (li, H_a), (lj, H_b)
            # D^2 S_2[(li, Ha), (lj, Hb)] = (1/3) Re Tr(Ha Hb)
            for li in range(3):
                for lj in range(3):
                    for Ha in (G[0], G[1], G[2]):
                        for Hb in (G[0], G[2], G[3]):
                            d2_s = s_triangle_dm_exact([A1, A2, A3], [li, lj], [Ha, Hb])
                            d2_q = float(np.real(np.trace(Ha @ Hb)) / 3.0)
                            max_d2 = max(max_d2, abs(d2_s - d2_q))
            # For m=3,4: D^m S_2 = 0 identically! Sum over all 3^m link assignments of max |d|
            # Also check worst single directional derivative sum (v = (H, H, H) has ||v_l||_op = 1)
            # Exact bound: |D^m V_anh(v1..vm)| <= 3^m when each link component of vj has op_norm <= 1
            dir_v = (G[0], G[1], G[2])
            d3_all = 0.0
            d4_all = 0.0
            for idxs in itertools.product((0, 1, 2), repeat=3):
                hs = [dir_v[k] for k in idxs]
                d3_all += abs(s_triangle_dm_exact([A1, A2, A3], list(idxs), hs))
            for idxs in itertools.product((0, 1, 2), repeat=4):
                hs = [dir_v[k] for k in idxs]
                d4_all += abs(s_triangle_dm_exact([A1, A2, A3], list(idxs), hs))
            max_d3 = max(max_d3, d3_all)
            max_d4 = max(max_d4, d4_all)
            vanh_checks.append({
                "delta": delta,
                "case": label,
                "abs_v_anh": val0,
                "bound_4p5_d3": bound0,
                "ratio_0": val0 / bound0,
                "max_d1_abs": max_d1,
                "bound_4p5_d2": 4.5 * (delta ** 2),
                "ratio_1": max_d1 / (4.5 * (delta ** 2)),
                "max_d2_abs": max_d2,
                "bound_3_d": 3.0 * delta,
                "ratio_2": max_d2 / (3.0 * delta),
                "d3_sum_abs": max_d3,
                "bound_3_pow_3": 27.0,
                "d4_sum_abs": max_d4,
                "bound_3_pow_4": 81.0,
                "all_ok": bool(
                    val0 <= bound0 + 1e-13
                    and max_d1 <= 4.5 * (delta ** 2) + 1e-13
                    and max_d2 <= 3.0 * delta + 1e-13
                    and max_d3 <= 27.0 + 1e-12
                    and max_d4 <= 81.0 + 1e-12
                ),
            })

    # Verify sum_v d_v = 2(n-1) => prod_v 3^{d_v} = 9^{n-1} across diverse trees
    tree_tests = []
    # Path trees, star trees, binary trees
    specs = [
        ("path_2", [1, 1]),
        ("path_5", [1, 2, 2, 2, 1]),
        ("star_6", [5, 1, 1, 1, 1, 1]),
        ("star_12", [11] + [1] * 11),
        ("binary_7", [2, 3, 3, 1, 1, 1, 1]),
        ("mixed_10", [4, 3, 2, 2, 1, 1, 1, 1, 1, 2]),
    ]
    for name, degs in specs:
        n = len(degs)
        s = sum(degs)
        prod_3 = 1
        for d in degs:
            prod_3 *= 3 ** d
        target = 9 ** (n - 1)
        tree_tests.append({
            "tree": name,
            "n": n,
            "sum_deg": s,
            "eq_2nm2": bool(s == 2 * (n - 1)),
            "prod_3_deg": prod_3,
            "target_9_nm1": target,
            "exact_match": bool(prod_3 == target),
        })

    # Honest beta_F197 thresholds where 9 * e * c_SU3 * (ln beta)^{4p} / (beta * mu^2) < 1
    def find_beta_crit(c_su3: float, mu: float, p: float) -> float:
        const = 9.0 * math.e * c_su3 / (mu ** 2)
        # Check from beta = 2 upwards on log grid then bisect
        def lhs(b: float) -> float:
            return const * (math.log(b) ** (4.0 * p)) / b
        b = 10.0
        # Ensure we are past the peak b = exp(4p)
        b_peak = math.exp(4.0 * p)
        if b < b_peak:
            b = b_peak * 1.01
        if lhs(b) < 1.0:
            return b
        hi = b
        while lhs(hi) >= 1.0 and hi < 1e20:
            hi *= 2.0
        lo = hi / 2.0
        if lo < b_peak:
            lo = b_peak
        for _ in range(100):
            mid = 0.5 * (lo + hi)
            if lhs(mid) < 1.0:
                hi = mid
            else:
                lo = mid
        return hi

    beta_thresholds = []
    for c_su3 in (1.0, 32.0):
        for p in (0.5, 1.0):
            for mu in (1.0, 2.0, 4.0):
                bc = find_beta_crit(c_su3, mu, p)
                val_at_bc = 9.0 * math.e * c_su3 * (math.log(bc) ** (4.0 * p)) / (bc * (mu ** 2))
                beta_thresholds.append({
                    "c_su3": c_su3,
                    "p": p,
                    "mu": mu,
                    "beta_F197": bc,
                    "radius_at_beta": val_at_bc,
                })

    return {
        "vanh_checks_count": len(vanh_checks),
        "all_vanh_ok": all(r["all_ok"] for r in vanh_checks),
        "max_ratio_0": max(r["ratio_0"] for r in vanh_checks),
        "max_ratio_1": max(r["ratio_1"] for r in vanh_checks),
        "max_ratio_2": max(r["ratio_2"] for r in vanh_checks),
        "max_d3_sum": max(r["d3_sum_abs"] for r in vanh_checks),
        "max_d4_sum": max(r["d4_sum_abs"] for r in vanh_checks),
        "sample_vanh_delta_0p10": [r for r in vanh_checks if r["delta"] == 0.10],
        "tree_hub_tests": tree_tests,
        "all_trees_exact": all(t["exact_match"] and t["eq_2nm2"] for t in tree_tests),
        "beta_F197_thresholds": beta_thresholds,
    }


def part3_paramagnetic_quartic_balance() -> dict:
    """
    Diamagnetic (+D*D) vs. Paramagnetic (-2 ad(F)) + Quartic (S4) balance on SU(3).
    """
    # Exact su(3) adjoint action check: T3 = diag(1/2, -1/2, 0), T+ = E_{12}
    T3 = np.array([[0.5, 0, 0], [0, -0.5, 0], [0, 0, 0]], dtype=np.complex128)
    Tp = np.array([[0, 1, 0], [0, 0, 0], [0, 0, 0]], dtype=np.complex128)
    comm_eig_err = op_norm((T3 @ Tp - Tp @ T3) - Tp)

    # Exact SU(3) 2-mode commutator quartic positivity: S_4(phi) = -(1/4) g^2 Tr([A1, A2]^2) >= 0
    # With A1 = phi * T1, A2 = phi * T2 (T1 = l1/2, T2 = l2/2): [T1, T2] = i T3, Tr((i T3)^2) = -1/2
    T1 = np.array([[0, 0.5, 0], [0.5, 0, 0], [0, 0, 0]], dtype=np.complex128)
    T2 = np.array([[0, -0.5j, 0], [0.5j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    comm12 = T1 @ T2 - T2 @ T1
    quartic_coeff_su3 = float(-np.real(np.trace(comm12 @ comm12)))  # = +1/2 > 0

    c0 = 2.0
    g = 1.0
    rows = []
    delta_grid = [0.04, 0.25, 0.50, 1.00, 1.50, 1.99, 2.00, 2.10, 2.50, 3.00]
    for dV in delta_grid:
        def V(phi: float) -> float:
            return 0.5 * (c0 - dV) * (phi ** 2) + 0.25 * (g ** 2) * (phi ** 4)
        def Vpp(phi: float) -> float:
            return (c0 - dV) + 3.0 * (g ** 2) * (phi ** 2)
        vpp0 = Vpp(0.0)
        if dV <= c0:
            phi_star = 0.0
            v_min = 0.0
            vpp_star = vpp0
            regime = "F195_stable" if dV < c0 else "marginal_bifurcation"
        else:
            phi_star = math.sqrt((dV - c0) / (g ** 2))
            v_min = -((dV - c0) ** 2) / (4.0 * (g ** 2))
            vpp_star = 2.0 * (dV - c0)
            regime = "paramagnetic_quartic_restabilized"
        # Verify exact algebraic global minimum residual on fine deterministic grid
        err_min = abs(V(phi_star) - v_min)
        err_vpp = abs(Vpp(phi_star) - vpp_star)
        grid_ok = all(V(phi_star + 0.05 * k) >= v_min - 1e-13 for k in range(-100, 101))
        rows.append({
            "delta_V": dV,
            "regime": regime,
            "Vpp_0": vpp0,
            "phi_star": phi_star,
            "V_min": v_min,
            "Vpp_star": vpp_star,
            "min_err": err_min,
            "vpp_err": err_vpp,
            "grid_lb_ok": grid_ok,
        })

    return {
        "su3_ad_T3_Tp_err": comm_eig_err,
        "su3_quartic_comm_pos_coeff": quartic_coeff_su3,
        "c0": c0,
        "g": g,
        "rows": rows,
        "all_grid_lb_ok": all(r["grid_lb_ok"] for r in rows),
        "max_min_err": max(r["min_err"] for r in rows),
        "max_vpp_err": max(r["vpp_err"] for r in rows),
    }


def main() -> None:
    p1 = part1_duhamel_verification()
    p2 = part2_vanh_and_bkf_hub()
    p3 = part3_paramagnetic_quartic_balance()

    payload = {
        "probe": "probe_720_d4_su3_duhamel_bkf_and_paramag_balance",
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "rng_calls": RNG_CALLS,
        "horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "part1_duhamel": p1,
        "part2_vanh_and_bkf_hub": p2,
        "part3_paramag_quartic": p3,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    out_path = Path("reports/probe_720_d4_su3_duhamel_bkf_and_paramag_balance.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_720_OK rng_calls={RNG_CALLS} sha256={digest[:16]}")
    print(f"  [P1] gen_err: norm={p1['gen_checks']['max_norm_err']:.2e} herm={p1['gen_checks']['max_herm_err']:.2e} tr={p1['gen_checks']['max_trace_err']:.2e}")
    print(f"  [P1] noncomm Duhamel m=1..4 max_op_norm={p1['max_duhamel_op_norm']:.6f} all_le_1={p1['all_le_1']}")
    print(f"  [P1] comm sharp max_err_from_1={p1['max_comm_err_from_1']:.2e}")
    print(f"  [P1] 3-link triangle mixed max_abs={p1['max_tri_mixed_abs']:.6f} all_le_1={p1['all_tri_mixed_le_1']}")
    print(f"  [P2] V_anh ({p2['vanh_checks_count']} cases): all_ok={p2['all_vanh_ok']} r0_max={p2['max_ratio_0']:.4f} r1_max={p2['max_ratio_1']:.4f} r2_max={p2['max_ratio_2']:.4f} d3_max={p2['max_d3_sum']:.4f}/27 d4_max={p2['max_d4_sum']:.4f}/81")
    print(f"  [P2] tree hub 9^(n-1) exact={p2['all_trees_exact']}")
    for bt in p2["beta_F197_thresholds"]:
        print(f"       beta_F197(c_SU3={int(bt['c_su3'])}, p={bt['p']}, mu={int(bt['mu'])}) = {bt['beta_F197']:.4f}")
    print(f"  [P3] ad_T3_Tp_err={p3['su3_ad_T3_Tp_err']:.2e} su3_quartic_coeff={p3['su3_quartic_comm_pos_coeff']:.4f} all_grid_ok={p3['all_grid_lb_ok']} max_min_err={p3['max_min_err']:.2e}")
    for r in p3["rows"]:
        if r["delta_V"] in (0.04, 1.50, 1.99, 2.00, 2.10, 3.00):
            print(f"       dV={r['delta_V']:.2f} {r['regime']}: V''(0)={r['Vpp_0']:+.2f} phi*={r['phi_star']:.4f} V_min={r['V_min']:+.4f} V''(phi*)={r['Vpp_star']:+.2f}")


if __name__ == "__main__":
    main()
