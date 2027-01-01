#!/usr/bin/env python3
"""
Probe 722 (0-RNG, deterministic, quarantined outside YangMillsBlueprint/):
Benchmark of 4 Closed-Loop D4 Coarse-Block Carriers across beta_D4 in [0.23, 5.0]:
  (a) thin single-triangle chi_3 = (1/3) Re Tr(U)
  (b) 7-staple smeared fat triangle (polar-projected back to SU(3))
  (c) K4 4-face Bianchi tetrahedron (average defect S_K4 + non-Abelian commutator C_K4)
  (d) Z3-blind adjoint chi_adj = (|Tr U|^2 - 1) / 8 (F184)

Part 1: Exact D4 root-lattice local cell combinatorics (8 tris/edge, 12 K4/edge,
        3 K4/tri, 32 unique tris/site, 24 unique K4/site) + exact non-Abelian K4
        Bianchi identity check.
Part 2: UV noise-suppression / SNR benchmark + Z3 center-vortex vs continuous PSU(3)
        non-Abelian curvature sensitivity split (L11 centerless-group check).
Part 3: Exact SU(3) Weyl-quadrature sweep (96 vs 144 drift check) across
        beta_D4 in {0.23, 0.5, 1.0, 1.5, 2.0, 2.5, 2.87, 3.5, 5.0}, measuring
        amplitudes and finite-difference response slopes d<carrier>/dbeta.

Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false stays untouched.
Strictly Tier 1A deterministic diagnostics (0 RNG calls).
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


def d4_roots() -> list[tuple[int, int, int, int]]:
    roots = []
    for i, j in itertools.combinations(range(4), 2):
        for si in (-1, 1):
            for sj in (-1, 1):
                v = [0, 0, 0, 0]
                v[i] = si
                v[j] = sj
                roots.append(tuple(v))
    return sorted(roots)


def dot4(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> int:
    return sum(x * y for x, y in zip(a, b))


def sub4(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(x - y for x, y in zip(a, b))  # type: ignore[return-value]


def add4(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return tuple(x + y for x, y in zip(a, b))  # type: ignore[return-value]


def part1_d4_combinatorics() -> dict:
    R = d4_roots()
    assert len(R) == 24
    all_norm_sq_2 = all(dot4(r, r) == 2 for r in R)

    # Fix an edge e = (0, r0)
    r0 = R[0]
    common = [r for r in R if r != r0 and dot4(r, r0) == 1]
    tris_per_edge = len(common)

    # K4 tetrahedra containing edge (0, r0): unordered pairs {r1, r2} in common with dot(r1, r2) = 1
    k4_on_edge = []
    for i in range(len(common)):
        for j in range(i + 1, len(common)):
            if dot4(common[i], common[j]) == 1:
                k4_on_edge.append((common[i], common[j]))
    k4_per_edge = len(k4_on_edge)

    # K4 tetrahedra containing fixed triangle (0, r0, r1)
    r1 = common[0]
    k4_per_tri = sum(1 for r2 in common if r2 != r1 and dot4(r1, r2) == 1)

    # Translation-unique triangles & K4 tetrahedra per site (using canonical sorted vertex tuples shifted so min vertex = 0)
    zero = (0, 0, 0, 0)
    # Vertex-touching triangles containing 0: unordered pairs {a, b} in R with a . b = 1
    touch_tris = set()
    touch_k4 = set()
    for i in range(len(R)):
        for j in range(i + 1, len(R)):
            if dot4(R[i], R[j]) == 1:
                touch_tris.add(frozenset((zero, R[i], R[j])))
                for k in range(j + 1, len(R)):
                    if dot4(R[i], R[k]) == 1 and dot4(R[j], R[k]) == 1:
                        touch_k4.add(frozenset((zero, R[i], R[j], R[k])))

    # Canonicalize up to D4 translation: shift by -v for each v in cell, take lexicographically smallest sorted tuple
    def canon(cell: frozenset[tuple[int, int, int, int]]) -> tuple[tuple[int, int, int, int], ...]:
        verts = list(cell)
        return min(tuple(sorted(sub4(u, v) for u in verts)) for v in verts)

    unique_tris = {canon(t) for t in touch_tris}
    unique_k4 = {canon(k) for k in touch_k4}

    # Verify exact non-Abelian K4 Bianchi identity on deterministic SU(3) links
    G = gell_mann()
    U01 = expm(1j * (0.25 * G[0] - 0.12 * G[2] + 0.08 * G[4]))
    U02 = expm(1j * (-0.18 * G[1] + 0.21 * G[3] + 0.11 * G[7]))
    U03 = expm(1j * (0.14 * G[5] - 0.27 * G[6] + 0.09 * G[2]))
    U12 = expm(1j * (0.31 * G[2] + 0.15 * G[4] - 0.07 * G[1]))
    U13 = expm(1j * (-0.22 * G[0] + 0.19 * G[5] + 0.13 * G[6]))
    U23 = expm(1j * (0.17 * G[3] - 0.24 * G[7] + 0.20 * G[0]))

    F3 = U01 @ U12 @ U02.conj().T
    F1 = U02 @ U23 @ U03.conj().T
    F2 = U03 @ U13.conj().T @ U01.conj().T
    F0 = U01 @ (U12 @ U23 @ U13.conj().T) @ U01.conj().T
    bianchi_err = float(np.linalg.norm(F3 @ F1 @ F2 @ F0.conj().T - np.eye(3), ord="fro"))

    # Verify exact gauge invariance of K4 invariants under random-free deterministic vertex rotations g0..g3
    g0 = expm(1j * (0.6 * G[0] - 0.3 * G[5]))
    g1 = expm(1j * (-0.5 * G[1] + 0.4 * G[7]))
    g2 = expm(1j * (0.4 * G[3] + 0.2 * G[6]))
    g3 = expm(1j * (-0.3 * G[2] - 0.5 * G[4]))

    def k4_invariants(u01, u02, u03, u12, u13, u23) -> tuple[float, float]:
        fa = u01 @ u12 @ u02.conj().T
        fb = u02 @ u23 @ u03.conj().T
        fc = u03 @ u13.conj().T @ u01.conj().T
        fd = u01 @ (u12 @ u23 @ u13.conj().T) @ u01.conj().T
        faces = [fa, fb, fc, fd]
        s_k4 = sum(1.0 - chi3(F) for F in faces) / 4.0
        c_sum = 0.0
        cnt = 0
        for i in range(4):
            for j in range(i + 1, 4):
                cm = faces[i] @ faces[j] - faces[j] @ faces[i]
                c_sum += float(np.real(np.trace(cm.conj().T @ cm)))
                cnt += 1
        return s_k4, c_sum / cnt

    s_a, c_a = k4_invariants(U01, U02, U03, U12, U13, U23)
    s_b, c_b = k4_invariants(
        g0 @ U01 @ g1.conj().T,
        g0 @ U02 @ g2.conj().T,
        g0 @ U03 @ g3.conj().T,
        g1 @ U12 @ g2.conj().T,
        g1 @ U13 @ g3.conj().T,
        g2 @ U23 @ g3.conj().T,
    )

    return {
        "n_roots": len(R),
        "all_norm_sq_2": all_norm_sq_2,
        "tris_per_edge": tris_per_edge,
        "staples_per_edge": tris_per_edge - 1,
        "k4_per_edge": k4_per_edge,
        "k4_per_tri": k4_per_tri,
        "tris_touching_site": len(touch_tris),
        "tris_unique_per_site": len(unique_tris),
        "k4_touching_site": len(touch_k4),
        "k4_unique_per_site": len(unique_k4),
        "counts_exact_match": bool(
            tris_per_edge == 8
            and k4_per_edge == 12
            and k4_per_tri == 3
            and len(unique_tris) == 32
            and len(unique_k4) == 24
        ),
        "k4_bianchi_fro_err": bianchi_err,
        "k4_S_gauge_err": abs(s_a - s_b),
        "k4_comm_gauge_err": abs(c_a - c_b),
    }


def gell_mann() -> list[np.ndarray]:
    l1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128)
    l4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128)
    l5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128)
    l6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128)
    l7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128)
    l8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128) / math.sqrt(3.0)
    return [l1, l2, l3, l4, l5, l6, l7, l8]


def chi3(U: np.ndarray) -> float:
    return float(np.real(np.trace(U)) / 3.0)


def chi_adj_norm(U: np.ndarray) -> float:
    """Normalized adjoint character (|Tr U|^2 - 1) / 8 in [-1/8, 1]; = 1 on Z3 center."""
    tr = np.trace(U)
    return float((abs(tr) ** 2 - 1.0) / 8.0)


def project_su3(M: np.ndarray) -> np.ndarray:
    """Deterministic polar projection onto SU(3) (SVD nearest unitary + unit-det phase)."""
    U, _, Vh = np.linalg.svd(M)
    W = U @ Vh
    det = np.linalg.det(W)
    phase = det ** (-1.0 / 3.0)
    return W * phase


def part2_noise_and_symmetry_split() -> dict:
    G = gell_mann()
    # Analytical 7-staple independent Gaussian variance factor: (1-alpha)^2 + 7*(alpha/7)^2 = (1-alpha)^2 + alpha^2/7
    var_factors = {}
    for alpha in (0.0, 0.5, 0.7, 0.875):
        vf = (1.0 - alpha) ** 2 + (alpha ** 2) / 7.0
        var_factors[f"alpha={alpha}"] = {"var_factor": vf, "eff_beta_gain": 1.0 / vf}

    # Deterministic UV noise suppression & SNR test on a single SU(3) link + 7 D4 staples
    # Smooth signal: uniform curvature A_bg across base link and all 7 staples
    # High-k UV noise: orthogonal zero-mean alternating pattern across base + 7 staples
    eps_bg = 0.15
    eps_uv = 0.45
    A_bg = eps_bg * (0.6 * G[0] + 0.5 * G[2] + 0.4 * G[4])
    U_bg = expm(1j * A_bg)
    # 8 deterministic zero-mean noise vectors (sum = 0 across {base, s1..s7}!)
    signs = [1.0, -1.0, 1.0, -1.0, 1.0, -1.0, 1.0, -1.0]
    uv_dirs = [G[1], G[3], G[5], G[6], G[1], G[3], G[5], G[6]]
    noise_As = [eps_uv * s * d for s, d in zip(signs, uv_dirs)]
    # Make strictly zero-mean on the 7 staples too (remove 1/7 offset check)
    # Actually test pure alternating non-zero-mean-by-1 vs strictly balanced 7-staple zero-mean:
    staple_As = [eps_uv * (math.cos(2.0 * math.pi * k / 7.0) * G[1] + math.sin(2.0 * math.pi * k / 7.0) * G[5]) for k in range(7)]
    base_noise_A = eps_uv * G[3]

    def smear_link(alpha: float, u_base: np.ndarray, u_staples: list[np.ndarray]) -> np.ndarray:
        M = (1.0 - alpha) * u_base + (alpha / 7.0) * sum(u_staples)
        return project_su3(M)

    # Triangle closure: W = U_e @ U_side (U_side fixed to identity for noise baseline, or smooth curve for signal)
    snr_rows = []
    for label, alpha in (("thin_chi3 (a=0.0)", 0.0), ("fat7_chi3 (a=0.5)", 0.5), ("fat7_chi3 (a=0.7)", 0.7), ("fat7_chi3 (a=0.875)", 0.875)):
        # Signal only
        u_sig = smear_link(alpha, U_bg, [U_bg] * 7)
        s_sig = 1.0 - chi3(u_sig)
        # Noise only
        u_noi = smear_link(alpha, expm(1j * base_noise_A), [expm(1j * A) for A in staple_As])
        s_noi = 1.0 - chi3(u_noi)
        # Signal + noise
        u_both = smear_link(alpha, expm(1j * (A_bg + base_noise_A)), [expm(1j * (A_bg + A)) for A in staple_As])
        s_both = 1.0 - chi3(u_both)
        # Adj equivalents
        s_adj_sig = 1.0 - chi_adj_norm(u_sig)
        s_adj_noi = 1.0 - chi_adj_norm(u_noi)
        snr_rows.append({
            "carrier": label,
            "alpha": alpha,
            "signal_defect": s_sig,
            "uv_noise_defect": s_noi,
            "both_defect": s_both,
            "signal_to_noise": s_sig / max(s_noi, 1e-18),
            "adj_signal_defect": s_adj_sig,
            "adj_uv_noise_defect": s_adj_noi,
            "adj_snr": s_adj_sig / max(s_adj_noi, 1e-18),
        })
    base_snr = snr_rows[0]["signal_to_noise"]
    base_noi = snr_rows[0]["uv_noise_defect"]
    for r in snr_rows:
        r["uv_noise_damping_vs_thin"] = r["uv_noise_defect"] / base_noi
        r["snr_gain_vs_thin"] = r["signal_to_noise"] / base_snr

    # Center-vortex (Z3) vs continuous PSU(3) curvature sensitivity split
    omega = np.exp(2j * math.pi / 3.0)
    Z3 = omega * np.eye(3, dtype=np.complex128)
    U_p1 = expm(1j * 0.35 * G[0] / 2.0)
    U_p2 = expm(1j * 0.35 * G[3] / 2.0)
    U_p3 = expm(1j * 0.25 * G[5] / 2.0)

    def eval_config(name: str, faces: list[np.ndarray]) -> dict:
        f0 = faces[0]
        # 7-staple coherent average (all faces in cell) vs single face
        u_fat = project_su3(sum(faces) / len(faces))
        s_k4 = sum(1.0 - chi3(F) for F in faces) / len(faces)
        c_sum = 0.0
        cnt = 0
        for i in range(len(faces)):
            for j in range(i + 1, len(faces)):
                cm = faces[i] @ faces[j] - faces[j] @ faces[i]
                c_sum += float(np.real(np.trace(cm.conj().T @ cm)))
                cnt += 1
        return {
            "config": name,
            "thin_1_minus_chi3": 1.0 - chi3(f0),
            "fat_1_minus_chi3": 1.0 - chi3(u_fat),
            "k4_avg_1_minus_chi3": s_k4,
            "k4_comm_norm_sq": c_sum / cnt,
            "adj_1_minus_chi_adj": 1.0 - chi_adj_norm(f0),
        }

    # Test 4 configs: Identity, Pure Z3 vortex, Commuting PSU(3) twist, Non-commuting SU(3) PSU(3) twist
    sym_table = [
        eval_config("identity_I", [np.eye(3)] * 4),
        eval_config("pure_Z3_center_vortex", [Z3, Z3, Z3, Z3]),
        eval_config("abelian_PSU3_single_axis", [U_p1, U_p1, U_p1, U_p1]),
        eval_config("nonabelian_PSU3_braided", [U_p1, U_p2, U_p3, U_p1 @ U_p2 @ U_p1.conj().T]),
    ]

    return {
        "analytical_7staple_variance": var_factors,
        "uv_snr_benchmark": snr_rows,
        "z3_vs_psu3_sensitivity": sym_table,
    }


def weyl_su3_expectations(beta: float, N: int = 96) -> tuple[float, float]:
    """
    Exact 2D SU(3) Weyl integration (midpoint rule on [-pi, pi]^2) for:
      u3(beta) = <chi_3(U)> / <1>,
      u8(beta) = <( |Tr U|^2 - 1 ) / 8> / <1>
    with Wilson Boltzmann weight exp(beta * chi_3(U)) where chi_3(U) = (1/3) Re Tr U.
    """
    d = 2.0 * math.pi / N
    pts = -math.pi + (np.arange(N) + 0.5) * d
    t1, t2 = np.meshgrid(pts, pts, indexing="ij")
    t3 = -(t1 + t2)
    # Vandermonde |Delta|^2 = prod_{a<b} 4 sin^2((t_a - t_b)/2)
    vdm = (
        (4.0 * np.sin(0.5 * (t1 - t2)) ** 2)
        * (4.0 * np.sin(0.5 * (t2 - t3)) ** 2)
        * (4.0 * np.sin(0.5 * (t3 - t1)) ** 2)
    )
    re_tr = np.cos(t1) + np.cos(t2) + np.cos(t3)
    im_tr = np.sin(t1) + np.sin(t2) + np.sin(t3)
    c3 = re_tr / 3.0
    c_adj = (re_tr ** 2 + im_tr ** 2 - 1.0) / 8.0
    w = vdm * np.exp(beta * (c3 - 1.0))  # shift by -1 for overflow safety
    Z = float(np.sum(w))
    return float(np.sum(w * c3) / Z), float(np.sum(w * c_adj) / Z)


def part3_beta_sweep() -> dict:
    betas = [0.23, 0.5, 1.0, 1.5, 2.0, 2.5, 2.87, 3.5, 5.0]
    # Cross-check N=96 vs N=144 quadrature drift
    max_drift_u3 = 0.0
    max_drift_u8 = 0.0
    for b in (0.23, 2.87, 5.0):
        u3_96, u8_96 = weyl_su3_expectations(b, 96)
        u3_144, u8_144 = weyl_su3_expectations(b, 144)
        max_drift_u3 = max(max_drift_u3, abs(u3_96 - u3_144))
        max_drift_u8 = max(max_drift_u8, abs(u8_96 - u8_144))

    # Effective 7-staple variance gain (analytical Gaussian proxy): alpha=0.5 -> 1/0.2857 = 3.5x; alpha=0.875 -> 8.0x
    g_fat_a05 = 1.0 / ((1.0 - 0.5) ** 2 + (0.5 ** 2) / 7.0)       # 3.5x
    g_fat_opt = 1.0 / ((1.0 - 0.875) ** 2 + (0.875 ** 2) / 7.0)   # 8.0x

    h = 1e-3
    rows = []
    for b in betas:
        u3, u8 = weyl_su3_expectations(b, 96)
        u3_p, u8_p = weyl_su3_expectations(b + h, 96)
        u3_m, u8_m = weyl_su3_expectations(b - h, 96)
        # Fat 7-staple proxies via analytical variance gain beta_eff = g * beta
        u3_f05, _ = weyl_su3_expectations(g_fat_a05 * b, 96)
        u3_f05_p, _ = weyl_su3_expectations(g_fat_a05 * (b + h), 96)
        u3_f05_m, _ = weyl_su3_expectations(g_fat_a05 * (b - h), 96)
        u3_fopt, _ = weyl_su3_expectations(g_fat_opt * b, 96)
        u3_fopt_p, _ = weyl_su3_expectations(g_fat_opt * (b + h), 96)
        u3_fopt_m, _ = weyl_su3_expectations(g_fat_opt * (b - h), 96)
        # K4 4-face closed-bubble proxies: u3^4 and u8^4
        k4_u3 = u3 ** 4
        k4_u3_p = u3_p ** 4
        k4_u3_m = u3_m ** 4
        k4_u8 = u8 ** 4
        k4_u8_p = u8_p ** 4
        k4_u8_m = u8_m ** 4
        rows.append({
            "beta_D4": b,
            "thin_u3": u3,
            "thin_u3_slope": (u3_p - u3_m) / (2.0 * h),
            "adj_u8": u8,
            "adj_u8_slope": (u8_p - u8_m) / (2.0 * h),
            "fat7_a05_proxy_u3": u3_f05,
            "fat7_a05_proxy_slope": (u3_f05_p - u3_f05_m) / (2.0 * h),
            "fat7_opt_proxy_u3": u3_fopt,
            "fat7_opt_proxy_slope": (u3_fopt_p - u3_fopt_m) / (2.0 * h),
            "k4_u3_pow4": k4_u3,
            "k4_u3_pow4_slope": (k4_u3_p - k4_u3_m) / (2.0 * h),
            "k4_u8_pow4": k4_u8,
            "k4_u8_pow4_slope": (k4_u8_p - k4_u8_m) / (2.0 * h),
        })

    # Also locate fine-grid slope peaks on beta in [0.23, 5.0] (96-point uniform grid)
    fine_b = np.linspace(0.23, 5.0, 96)
    vals = {k: [] for k in ("thin_u3", "adj_u8", "fat7_a05", "fat7_opt", "k4_u3_pow4")}
    for b in fine_b:
        u3, u8 = weyl_su3_expectations(float(b), 96)
        u3f5, _ = weyl_su3_expectations(g_fat_a05 * float(b), 96)
        u3fo, _ = weyl_su3_expectations(g_fat_opt * float(b), 96)
        vals["thin_u3"].append(u3)
        vals["adj_u8"].append(u8)
        vals["fat7_a05"].append(u3f5)
        vals["fat7_opt"].append(u3fo)
        vals["k4_u3_pow4"].append(u3 ** 4)
    peaks = {}
    for k, arr in vals.items():
        slopes = np.gradient(arr, fine_b)
        idx = int(np.argmax(slopes))
        peaks[k] = {"beta_peak_in_0p23_5p0": float(fine_b[idx]), "max_slope": float(slopes[idx])}

    return {
        "proxy_caveat": "fat7_a05/opt use analytical 7-staple Gaussian variance gain (3.5x / 8.0x) inside single-link Weyl quadrature; k4_u3^4/u8^4 are independent-face bubble proxies, NOT interacting 4D lattice MC.",
        "max_quad_drift_96_vs_144_u3": max_drift_u3,
        "max_quad_drift_96_vs_144_u8": max_drift_u8,
        "g_fat_a05": g_fat_a05,
        "g_fat_opt": g_fat_opt,
        "slope_peaks_on_0p23_to_5p0": peaks,
        "rows": rows,
    }


def main() -> None:
    p1 = part1_d4_combinatorics()
    p2 = part2_noise_and_symmetry_split()
    p3 = part3_beta_sweep()

    payload = {
        "probe": "probe_722_d4_block_carrier_benchmark",
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "rng_calls": RNG_CALLS,
        "horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "part1_d4_combinatorics": p1,
        "part2_noise_and_symmetry": p2,
        "part3_beta_sweep": p3,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    out = Path("reports/probe_722_d4_block_carrier_benchmark.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_722_OK rng_calls={RNG_CALLS} sha256={digest[:16]}")
    print(
        f"  [P1] roots={p1['n_roots']} tris/edge={p1['tris_per_edge']} (1+{p1['staples_per_edge']}) "
        f"k4/edge={p1['k4_per_edge']} k4/tri={p1['k4_per_tri']} "
        f"tris_uniq/site={p1['tris_unique_per_site']} (touch={p1['tris_touching_site']}) "
        f"k4_uniq/site={p1['k4_unique_per_site']} (touch={p1['k4_touching_site']}) "
        f"exact={p1['counts_exact_match']} bianchi_err={p1['k4_bianchi_fro_err']:.2e} "
        f"g_err=({p1['k4_S_gauge_err']:.2e}, {p1['k4_comm_gauge_err']:.2e})"
    )
    print("  [P2] UV SNR benchmark:")
    for r in p2["uv_snr_benchmark"]:
        print(
            f"       {r['carrier']:22s} damp={r['uv_noise_damping_vs_thin']:.4f} "
            f"SNR={r['signal_to_noise']:.4f} gain={r['snr_gain_vs_thin']:.2f}x "
            f"adj_SNR={r['adj_snr']:.4f}"
        )
    print("  [P2] Z3 vs PSU(3) sensitivity:")
    for r in p2["z3_vs_psu3_sensitivity"]:
        print(
            f"       {r['config']:28s} thin={r['thin_1_minus_chi3']:.4f} "
            f"fat={r['fat_1_minus_chi3']:.4f} k4_S={r['k4_avg_1_minus_chi3']:.4f} "
            f"k4_comm={r['k4_comm_norm_sq']:.4f} adj={r['adj_1_minus_chi_adj']:.4f}"
        )
    print(f"  [P3] Weyl drift u3={p3['max_quad_drift_96_vs_144_u3']:.2e} u8={p3['max_quad_drift_96_vs_144_u8']:.2e}")
    print("  [P3] Slope peaks on [0.23, 5.0]:")
    for k, v in p3["slope_peaks_on_0p23_to_5p0"].items():
        print(f"       {k:12s} beta_peak={v['beta_peak_in_0p23_5p0']:.3f} max_slope={v['max_slope']:.4f}")


if __name__ == "__main__":
    main()
