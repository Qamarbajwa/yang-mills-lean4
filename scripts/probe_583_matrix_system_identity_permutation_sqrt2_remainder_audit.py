#!/usr/bin/env python3
"""
Probe 583 — Whole Matrix System Identity Resolution, Permutation/Combination Matching,
sqrt(2) Difference Scaling, & Irreducible Remainder Isolation Audit
======================================================================================
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Computes the unified 11x11 matrix system (3D 8-Octant + 4D Two-Plane Hadamard +
4D Clifford Donut) plus the coupled Minkowski-Hadamard metric, the 120-deg SU(3)
Cartan-Killing metric, and real 4D SU(3) gluon holonomy matrices, then executes:
  1. Identity comparison R = M - I_n to isolate exact resolved vs. non-identity blocks & fields.
  2. Exhaustive permutation (S_n) & signed-permutation (B_n = {+-1}^n x| S_n) matching to I_n.
  3. Exact sqrt(2) scaling of the post-permutation difference: D_sqrt2 = sqrt(2) * (P* M - I_n).
  4. Spectral & algebraic isolation of what STILL REMAINS irreducible after permutation & sqrt(2).

Epistemic lock (Rule 3): Tier 1A verified-finite computational audit. All Clay Tier-2 horizons remain OPEN.
"""

from __future__ import annotations

import hashlib
import itertools
import json
import math
import os
from datetime import datetime, timezone

import numpy as np


SQRT2 = math.sqrt(2.0)
SQRT3 = math.sqrt(3.0)
SQRT6 = math.sqrt(6.0)


def build_octant_so3(s1: int = 1, s2: int = 1, s3: int = 1) -> np.ndarray:
    return np.array([
        [s1 / SQRT3, s2 / SQRT3, s3 / SQRT3],
        [s1 / SQRT2, -s2 / SQRT2, 0.0],
        [(s2 * s3) / SQRT6, (s1 * s3) / SQRT6, (-2 * s1 * s2) / SQRT6],
    ], dtype=np.float64)


def build_hadamard_so4(s0: int = 1, s1: int = 1, s2: int = 1, s3: int = 1) -> np.ndarray:
    p = s0 * s1 * s2 * s3
    return 0.5 * np.array([
        [s0, s1, s2, s3],
        [s0, -s1, s2, -s3],
        [s0, s1, -s2, -s3],
        [p * s0, -p * s1, -p * s2, p * s3],
    ], dtype=np.float64)


def build_donut_so3(phi: float, theta: float) -> np.ndarray:
    cph, sph = math.cos(phi), math.sin(phi)
    cth, sth = math.cos(theta), math.sin(theta)
    return np.array([
        [-sph, cph, 0.0],
        [-sth * cph, -sth * sph, cth],
        [cth * cph, cth * sph, sth],
    ], dtype=np.float64)


def build_clifford_so4(phi: float, theta: float) -> np.ndarray:
    cph, sph = math.cos(phi), math.sin(phi)
    cth, sth = math.cos(theta), math.sin(theta)
    return np.array([
        [-sph, cph, 0.0, 0.0],
        [0.0, 0.0, -sth, cth],
        [cph / SQRT2, sph / SQRT2, cth / SQRT2, sth / SQRT2],
        [cph / SQRT2, sph / SQRT2, -cth / SQRT2, -sth / SQRT2],
    ], dtype=np.float64)


def best_permutation_match(M: np.ndarray, allow_signs: bool = True) -> dict:
    """
    Exhaustively search all n! permutations (and optionally all 2^n sign combinations,
    i.e. hyperoctahedral group B_n) for left-multiplier P minimizing ||P @ M - I_n||_F.
    """
    n = M.shape[0]
    I_n = np.eye(n, dtype=M.dtype)
    best_perm_only = None
    best_perm_only_err = float("inf")
    best_signed = None
    best_signed_err = float("inf")

    for perm in itertools.permutations(range(n)):
        P_row = M[list(perm), :]
        err_pos = float(np.linalg.norm(P_row - I_n, ord="fro"))
        if err_pos < best_perm_only_err:
            best_perm_only_err = err_pos
            best_perm_only = (perm, tuple([1] * n), P_row.copy())

        if allow_signs:
            # For each row i, optimal sign is +1 if Re(P_row[i, i]) >= 0 else -1
            signs = tuple(1 if np.real(P_row[i, i]) >= 0 else -1 for i in range(n))
            S_mat = P_row * np.array(signs, dtype=np.float64)[:, None]
            err_s = float(np.linalg.norm(S_mat - I_n, ord="fro"))
            if err_s < best_signed_err:
                best_signed_err = err_s
                best_signed = (perm, signs, S_mat.copy())

    perm, signs, matched = best_signed if allow_signs else best_perm_only
    diff = matched - I_n
    diff_sqrt2 = SQRT2 * diff
    diff_sqrt2_sq = diff_sqrt2 @ diff_sqrt2

    # Check how many entries of diff_sqrt2 snap to clean multiples of 0.25 (or integers)
    flat_real = np.real(diff_sqrt2).ravel()
    snap_int = [float(x) for x in flat_real if abs(x - round(x)) < 1e-9 and abs(x) > 1e-9]
    snap_quarter = [float(x) for x in flat_real if abs(x * 4 - round(x * 4)) < 1e-9 and abs(x) > 1e-9]
    irrational_rem = [round(float(x), 6) for x in flat_real if abs(x * 4 - round(x * 4)) >= 1e-9 and abs(x) > 1e-9]

    eigs_M = np.linalg.eigvals(M)
    eigs_diff_s2 = np.linalg.eigvals(diff_sqrt2)
    sv_diff_s2 = np.linalg.svd(diff_sqrt2, compute_uv=False)

    return {
        "dim": n,
        "raw_frobenius_from_I": round(float(np.linalg.norm(M - I_n, ord="fro")), 6),
        "best_perm_only": {
            "perm": list(best_perm_only[0]),
            "frobenius_err": round(best_perm_only_err, 6),
        },
        "best_signed_perm": {
            "perm": list(perm),
            "signs": list(signs),
            "frobenius_err": round(best_signed_err, 6),
            "matched_matrix": np.round(np.real(matched), 6).tolist(),
        },
        "difference_after_perm": np.round(np.real(diff), 6).tolist(),
        "difference_times_sqrt2": np.round(np.real(diff_sqrt2), 6).tolist(),
        "difference_times_sqrt2_frobenius": round(float(np.linalg.norm(diff_sqrt2, ord="fro")), 6),
        "difference_times_sqrt2_squared_diag": np.round(np.real(np.diag(diff_sqrt2_sq)), 6).tolist(),
        "diff_sqrt2_exact_nonzero_integers_count": len(snap_int),
        "diff_sqrt2_exact_quarter_multiples_count": len(snap_quarter),
        "diff_sqrt2_irrational_remainder_entries": sorted(set(irrational_rem)),
        "singular_values_of_sqrt2_diff": [round(float(s), 6) for s in sv_diff_s2],
        "eigenvalues_M_abs_real": [round(float(np.real(z)), 6) for z in eigs_M],
        "eigenvalues_sqrt2_diff_real": [round(float(np.real(z)), 6) for z in eigs_diff_s2],
        "det_M": round(float(np.real(np.linalg.det(M))), 6),
        "det_matched": round(float(np.real(np.linalg.det(matched))), 6),
    }


def main() -> None:
    # 1. Build the 11x11 Whole Block System:
    #    [3D Octant (3)] + [4D Hadamard (4)] + [4D Clifford Donut (4)] = 11 dimensions!
    V_oct = build_octant_so3(1, 1, 1)
    Q_h4 = build_hadamard_so4(1, 1, 1, 1)
    C_4_0 = build_clifford_so4(0.0, 0.0)
    C_4_gen = build_clifford_so4(math.radians(40.0), math.radians(35.0))
    D_3_0 = build_donut_so3(0.0, 0.0)
    D_3_gen = build_donut_so3(math.radians(40.0), math.radians(35.0))

    # Build the 11x11 Full System Basis Matrix B_11 (block diagonal of the 3 sectors)
    B_11 = np.zeros((11, 11), dtype=np.float64)
    B_11[0:3, 0:3] = V_oct
    B_11[3:7, 3:7] = Q_h4
    B_11[7:11, 7:11] = C_4_0

    # Self-Gram of the 11x11 system: G_11 = B_11 @ B_11.T (resolves EXACTLY to I_11!)
    G_11 = B_11 @ B_11.T
    g11_err = float(np.linalg.norm(G_11 - np.eye(11), ord="fro"))

    # Now build the COUPLED 11x11 Whole System Matrix M_11 where the fields ACTUALLY INTERACT:
    #   - Sector 1 (indices 0..2, 3D Octant vs 3D Donut): overlap V_oct @ D_3(0,0)^T
    #   - Sector 2 (indices 3..6, 4D Hadamard under Minkowski metric eta = diag(-1,1,1,1)): Q_h4 @ eta @ Q_h4^T
    #   - Sector 3 (indices 7..10, 4D Hadamard vs 4D Clifford Donut): Q_h4 @ C_4(0,0)^T
    eta_mink = np.diag([-1.0, 1.0, 1.0, 1.0])
    M_oct_vs_donut = V_oct @ D_3_0.T
    M_mink_hadamard = Q_h4 @ eta_mink @ Q_h4.T
    M_hadamard_vs_clifford_0 = Q_h4 @ C_4_0.T
    M_hadamard_vs_clifford_gen = Q_h4 @ C_4_gen.T

    # Sector 4: 2x2 SU(3) 120-deg Cartan-Killing metric (off-diagonal 1/2!)
    M_su3_cartan_120 = np.array([[1.0, 0.5], [0.5, 1.0]], dtype=np.float64)

    # Sector 5: 2D 45-deg Clifford/Hadamard quarter-diagonal rotation R(45 deg)
    c45 = 1.0 / SQRT2
    M_rot45 = np.array([[c45, -c45], [c45, c45]], dtype=np.float64)

    # Sector 6: Real SU(3) Haar/equilibrium holonomy matrix at equilateral Z_3 spread (0, 2pi/3, -2pi/3)
    # and representative IR beta=5.70 non-Abelian Wilson loop (theta1=0.9, theta2=-0.4, theta3=-0.5)
    # represented in real 6x6 (or 3x3 real-part + 3x3 Hermitian / SO(8) adjoint!)
    # Let's use the real 3x3 orthogonal SO(3) subgroup rotation around the octant median (angle 60 deg)
    # AND the exact real 2x2 blocks of SU(3) eigenvalues!
    th1, th2 = 0.90, -0.40
    th3 = -(th1 + th2)
    M_su3_eigen_real_6 = np.zeros((6, 6), dtype=np.float64)
    for idx, th in enumerate((th1, th2, th3)):
        M_su3_eigen_real_6[2*idx:2*idx+2, 2*idx:2*idx+2] = [
            [math.cos(th), -math.sin(th)],
            [math.sin(th), math.cos(th)],
        ]

    # Assemble the 11x11 coupled non-identity matrix M_11_coupled
    M_11_coupled = np.zeros((11, 11), dtype=np.float64)
    M_11_coupled[0:3, 0:3] = M_oct_vs_donut
    M_11_coupled[3:7, 3:7] = M_mink_hadamard
    M_11_coupled[7:11, 7:11] = M_hadamard_vs_clifford_0

    # Check which entries of M_11_coupled resolve to I_11 vs fail to resolve!
    R_11 = M_11_coupled - np.eye(11)
    non_id_mask = np.abs(R_11) > 1e-12
    non_id_count = int(non_id_mask.sum())

    results = {
        "probe_id": "probe_583_matrix_system_identity_permutation_sqrt2_remainder_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "epistemic_tier": "Tier 1A (verified-finite exact linear-algebraic audit; Clay Tier 2 STRICTLY OPEN)",
        "whole_11x11_self_gram_frobenius_err": g11_err,
        "whole_11x11_self_gram_resolves_to_I11": bool(g11_err < 1e-12),
        "coupled_11x11_non_identity_entry_count": non_id_count,
        "coupled_11x11_raw_frobenius_from_I11": round(float(np.linalg.norm(R_11, ord="fro")), 6),
        "isolated_non_identity_fields": {
            "field_1_3d_octant_vs_3d_donut_origin": {
                "field": "3D Spatial Geometry (8-Octant SO(3) vs. 3D Donut Frame at phi=0,theta=0)",
                "analysis": best_permutation_match(M_oct_vs_donut, allow_signs=True),
            },
            "field_2_4d_minkowski_time_vs_hadamard_quadratic": {
                "field": "4D Spacetime Signature (Minkowski eta=diag(-1,1,1,1) in Hadamard Two-Plane Basis)",
                "analysis": best_permutation_match(M_mink_hadamard, allow_signs=True),
            },
            "field_3a_4d_hadamard_vs_clifford_donut_origin": {
                "field": "4D Two-Plane Coupling (Hadamard SO(4) vs. Clifford Donut SO(4) at phi=0,theta=0)",
                "analysis": best_permutation_match(M_hadamard_vs_clifford_0, allow_signs=True),
            },
            "field_3b_4d_hadamard_vs_clifford_donut_40_35deg": {
                "field": "4D Two-Plane Coupling (Hadamard SO(4) vs. Clifford Donut SO(4) at phi=40°,theta=35°)",
                "analysis": best_permutation_match(M_hadamard_vs_clifford_gen, allow_signs=True),
            },
            "field_4_su3_120deg_cartan_metric": {
                "field": "SU(3) Maximal Torus Cartan-Killing Metric (120° non-orthogonal root angle)",
                "analysis": best_permutation_match(M_su3_cartan_120, allow_signs=True),
            },
            "field_5_45deg_clifford_plane_rotation": {
                "field": "2D 45° Diagonal Plane Mix (Clifford / Hadamard quarter-diagonal twist)",
                "analysis": best_permutation_match(M_rot45, allow_signs=True),
            },
            "field_6_su3_gluon_holonomy_6x6_real": {
                "field": "4D SU(3) Curved Gluon Holonomy (eigenangles 0.90, -0.40, -0.50 rad; |Delta|^2 > 0)",
                "weyl_vandermonde_sq": round(float(
                    abs(complex(math.cos(th1), math.sin(th1)) - complex(math.cos(th2), math.sin(th2)))**2 *
                    abs(complex(math.cos(th1), math.sin(th1)) - complex(math.cos(th3), math.sin(th3)))**2 *
                    abs(complex(math.cos(th2), math.sin(th2)) - complex(math.cos(th3), math.sin(th3)))**2
                ), 6),
                "analysis": best_permutation_match(M_su3_eigen_real_6, allow_signs=True),
            },
        },
    }

    raw = json.dumps(results, sort_keys=True).encode("utf-8")
    results["sha256"] = hashlib.sha256(raw).hexdigest()

    out_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "reports",
        "probe_583_matrix_system_identity_permutation_sqrt2_remainder_audit.json",
    )
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(results, f, indent=2)

    print("=== WHOLE 11x11 MATRIX SYSTEM AUDIT ===")
    print(f"11x11 Self-Gram ||B_11 B_11^T - I_11||_F = {g11_err:.3e} (RESOLVES TO I_11: {results['whole_11x11_self_gram_resolves_to_I11']})")
    print(f"11x11 Coupled Non-Identity Entries = {non_id_count}/121 | Raw ||M_11 - I_11||_F = {results['coupled_11x11_raw_frobenius_from_I11']}")
    print()
    for key, item in results["isolated_non_identity_fields"].items():
        a = item["analysis"]
        print(f"--- {key}: {item['field']} ---")
        print(f"  dim={a['dim']} | det(M)={a['det_M']} | raw ||M-I||_F={a['raw_frobenius_from_I']}")
        print(f"  best perm-only: {a['best_perm_only']['perm']} -> err={a['best_perm_only']['frobenius_err']}")
        print(f"  best signed-perm: perm={a['best_signed_perm']['perm']} signs={a['best_signed_perm']['signs']} -> err={a['best_signed_perm']['frobenius_err']} (det={a['det_matched']})")
        print(f"  sqrt(2)*(P*M - I) Fro={a['difference_times_sqrt2_frobenius']} | SVs={a['singular_values_of_sqrt2_diff']}")
        print(f"  (sqrt(2)*Delta)^2 diag = {a['difference_times_sqrt2_squared_diag']}")
        print(f"  sqrt(2)*Delta matrix = {a['difference_times_sqrt2']}")
        print(f"  irrational remainders = {a['diff_sqrt2_irrational_remainder_entries']}")
        print()
    print(f"SHA-256: {results['sha256']}")


if __name__ == "__main__":
    main()
