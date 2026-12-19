"""
CAP-0003 (Aegis-Blueprint Oracle Capability):
Coupled 3x3 <-> NxN Adjoint-Lift Rank-3 Schur Gradient & Double-Reflection Witness Oracle.

Author: Qamar Munawer
Date: 2026-12-19
Methodology note: ai is being used as a tool.
Epistemic lock: Tier 1A verified-finite deterministic 0-RNG oracle; Tier 2 Clay Horizons remain strictly OPEN.
"""

from __future__ import annotations

import argparse
import json
import math
from typing import Any, Dict

import numpy as np


def schur_3x3_pivots(W: np.ndarray) -> tuple[float, float, float, float]:
    d1 = float(W[0, 0])
    s2 = float(W[1, 1] - W[1, 0] * W[0, 1] / d1)
    s3 = float(W[2, 2] - W[2, :2] @ np.linalg.solve(W[:2, :2], W[:2, 2]))
    detW = float(np.linalg.det(W))
    return d1, s2, s3, detW


def coupled_schur_gradients(
    H_3: np.ndarray, B_N: np.ndarray, H_bulk: np.ndarray
) -> Dict[str, Any]:
    """
    Exact closed-form rank-3 coupled gradients for L(W_N) = log det(W_N),
    where W_N = H_3 - B_N^T H_bulk(N)^{-1} B_N and X_N = H_bulk(N)^{-1} B_N:
      dL/dH_3    =  W_N^{-1}
      dL/dB_N    = -2 * X_N @ W_N^{-1}
      dL/dH_bulk = +X_N @ W_N^{-1} @ X_N^T  (exact rank <= 3).
    """
    X_N = np.linalg.solve(H_bulk, B_N)
    W_N = 0.5 * ((H_3 - B_N.T @ X_N) + (H_3 - B_N.T @ X_N).T)
    sign, logdet = np.linalg.slogdet(W_N)
    if sign <= 0:
        raise ValueError("W_N is not positive definite")
    G_3 = np.linalg.inv(W_N)
    d1, s2, s3, detW = schur_3x3_pivots(W_N)
    return {
        "W_N": W_N,
        "X_N": X_N,
        "logdet": float(logdet),
        "Delta_1": d1,
        "S_2": s2,
        "S_3": s3,
        "det_W": detW,
        "chain_err": abs(d1 * s2 * s3 - detW),
        "dL_dH3": G_3,
        "dL_dB": -2.0 * (X_N @ G_3),
        "dL_dHbulk": X_N @ G_3 @ X_N.T,
    }


def double_reflection_witness(v: np.ndarray, Theta: np.ndarray) -> Dict[str, float]:
    u = v / np.linalg.norm(v)
    n = len(u)
    H_u = np.eye(n) - 2.0 * np.outer(u, u)
    R_u = Theta @ H_u
    frob_sq = float(np.sum((R_u @ R_u - np.eye(n)) ** 2))
    p_sign = float(u @ (Theta @ u))
    analytic_sq = 8.0 * (1.0 - p_sign * p_sign)
    return {
        "p_sign": p_sign,
        "frob_sq": frob_sq,
        "analytic_sq": analytic_sq,
        "d_refl": math.sqrt(max(0.0, frob_sq)),
        "identity_err": abs(frob_sq - analytic_sq),
    }


def classify_quadric_geometry(W_N: np.ndarray) -> str:
    eigs = np.sort(np.linalg.eigvalsh(0.5 * (W_N + W_N.T)))[::-1]
    l1, l2, l3 = float(eigs[0]), float(eigs[1]), float(eigs[2])
    if l3 <= 0.02:
        return "OPEN_CONE"
    r1, r2, r3 = 1.0 / math.sqrt(l1), 1.0 / math.sqrt(l2), 1.0 / math.sqrt(l3)
    elong, flat = r3 / r2, r2 / r1
    if elong < 1.15 and flat < 1.15:
        return "SPHERE"
    if elong > 1.35 * flat:
        return "PROLATE_TUBE"
    if flat > 1.35 * elong:
        return "OBLATE_DISK"
    return "TRIAXIAL_ELLIPSOID"


def run_self_test() -> Dict[str, Any]:
    N = 32
    H_3 = np.array([[3.2, 0.35, 0.12], [0.35, 2.7, 0.28], [0.12, 0.28, 2.3]], dtype=float)
    H_bulk = np.diag(np.full(N, 2.4)) + np.diag(np.full(N - 1, -0.42), 1) + np.diag(np.full(N - 1, -0.42), -1)
    idx = (np.arange(N, dtype=float) + 0.5) / float(N)
    B_N = np.column_stack([
        0.45 * np.sin(math.pi * idx) / math.sqrt(N),
        0.50 * np.cos(0.5 * math.pi * idx) / math.sqrt(N),
        0.40 * (1.0 - idx) / math.sqrt(N),
    ])

    res = coupled_schur_gradients(H_3, B_N, H_bulk)
    eps = 1e-6
    err_Hbulk = 0.0
    for (i, j) in [(0, 0), (8, 8), (N - 1, N - 1), (3, 12)]:
        Hp = H_bulk.copy(); Hp[i, j] += eps; Hp[j, i] = Hp[i, j]
        Hm = H_bulk.copy(); Hm[i, j] -= eps; Hm[j, i] = Hm[i, j]
        fd = (coupled_schur_gradients(H_3, B_N, Hp)["logdet"] - coupled_schur_gradients(H_3, B_N, Hm)["logdet"]) / (2.0 * eps)
        ana = res["dL_dHbulk"][i, j] if i == j else 2.0 * res["dL_dHbulk"][i, j]
        err_Hbulk = max(err_Hbulk, abs(fd - ana))

    sv = np.linalg.svd(res["dL_dHbulk"], compute_uv=False)
    sv_ratio = float(sv[3] / sv[0])

    Theta = np.diag([1.0, 1.0, -1.0, -1.0])
    refl_mid = double_reflection_witness(np.array([math.cos(math.pi / 6), 0.0, math.sin(math.pi / 6), 0.0]), Theta)

    s_sphere = classify_quadric_geometry(np.diag([2.0, 2.0, 2.0]))
    s_tube = classify_quadric_geometry(np.diag([2.5, 2.5, 0.5]))
    s_disk = classify_quadric_geometry(np.diag([2.5, 0.6, 0.6]))
    s_cone = classify_quadric_geometry(np.diag([2.5, 2.5, -0.1]))

    assert res["chain_err"] < 1e-12
    assert err_Hbulk < 1e-8
    assert sv_ratio < 1e-14
    assert refl_mid["identity_err"] < 1e-13
    assert (s_sphere, s_tube, s_disk, s_cone) == ("SPHERE", "PROLATE_TUBE", "OBLATE_DISK", "OPEN_CONE")

    return {
        "cap_id": "CAP-0003",
        "rng_count": 0,
        "chain_err": res["chain_err"],
        "err_dHbulk_fd": err_Hbulk,
        "rank3_sv4_over_sv1": sv_ratio,
        "refl_identity_err": refl_mid["identity_err"],
        "shapes_verified": [s_sphere, s_tube, s_disk, s_cone],
        "pass": True,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description="CAP-0003 Coupled 3x3 <-> NxN Schur Gradient & Reflection Oracle")
    parser.add_argument("--self-test", action="store_true", help="Run deterministic 0-RNG self-test")
    args = parser.parse_args()
    if args.self_test:
        res = run_self_test()
        print(json.dumps(res, indent=2))
        print("SELF_TEST_PASS" if res["pass"] else "SELF_TEST_FAIL")
    else:
        print(json.dumps(run_self_test(), indent=2))


if __name__ == "__main__":
    main()
