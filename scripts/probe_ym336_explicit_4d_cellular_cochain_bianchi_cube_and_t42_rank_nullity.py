#!/usr/bin/env python3
"""
Probe 86 (YM336): Explicit 4D Cellular Cochain / Coboundary Matrices of T^4_2
(64x16 d_0, 96x64 d_1, 64x96 d_2, 16x64 d_3), Exact Cochain Identities d_1 d_0 = 0,
d_2 d_1 = 0, d_3 d_2 = 0, SVD Ranks (15, 45, 45, 15), Betti (1, 4, 6, 4, 1), and 3^6 = 729.
"""

from __future__ import annotations

import json
from pathlib import Path
import numpy as np


def build_s1_2_coboundary() -> np.ndarray:
    """1-circle S^1 with 2 vertices and 2 oriented edges: d_0 : C^0(2) -> C^1(2)."""
    # e0 : v0 -> v1 (diff alpha(v1) - alpha(v0))
    # e1 : v1 -> v0 (diff alpha(v0) - alpha(v1))
    return np.array([[-1.0, 1.0], [1.0, -1.0]], dtype=float)


def tensor_cochain_complex(d_a: list[np.ndarray], dims_a: list[int],
                           d_b: list[np.ndarray], dims_b: list[int]) -> tuple[list[np.ndarray], list[int]]:
    """Form tensor product (C_A tensor C_B, d = d_A kron I + (-1)^p I kron d_B)."""
    deg_max_a = len(dims_a) - 1
    deg_max_b = len(dims_b) - 1
    deg_max = deg_max_a + deg_max_b

    # Direct sum offsets for total degree k = p + q
    offsets: list[dict[tuple[int, int], int]] = []
    dims = []
    for k in range(deg_max + 1):
        off = {}
        cur = 0
        for p in range(deg_max_a + 1):
            q = k - p
            if 0 <= q <= deg_max_b:
                off[(p, q)] = cur
                cur += dims_a[p] * dims_b[q]
        offsets.append(off)
        dims.append(cur)

    d_prod = []
    for k in range(deg_max):
        mat = np.zeros((dims[k + 1], dims[k]), dtype=float)
        for (p, q), c_off in offsets[k].items():
            c_sz = dims_a[p] * dims_b[q]
            # d_A tensor I_B : (p, q) -> (p+1, q)
            if p < deg_max_a and (p + 1, q) in offsets[k + 1]:
                r_off = offsets[k + 1][(p + 1, q)]
                r_sz = dims_a[p + 1] * dims_b[q]
                mat[r_off:r_off + r_sz, c_off:c_off + c_sz] += np.kron(d_a[p], np.eye(dims_b[q]))
            # (-1)^p I_A tensor d_B : (p, q) -> (p, q+1)
            if q < deg_max_b and (p, q + 1) in offsets[k + 1]:
                r_off = offsets[k + 1][(p, q + 1)]
                r_sz = dims_a[p] * dims_b[q + 1]
                sign = 1.0 if (p % 2 == 0) else -1.0
                mat[r_off:r_off + r_sz, c_off:c_off + c_sz] += sign * np.kron(np.eye(dims_a[p]), d_b[q])
        d_prod.append(mat)
    return d_prod, dims


def run_probe_ym336() -> dict:
    d_s1 = [build_s1_2_coboundary()]
    dims_s1 = [2, 2]

    # Build T^4_2 = (S^1_2)^4 cellular cochain complex
    d_cur, dims_cur = d_s1, dims_s1
    for _ in range(3):
        d_cur, dims_cur = tensor_cochain_complex(d_cur, dims_cur, d_s1, dims_s1)

    d0, d1, d2, d3 = d_cur[0], d_cur[1], d_cur[2], d_cur[3]

    # Exact cochain identities d_{k+1} d_k = 0
    d1_d0_max = float(np.max(np.abs(d1 @ d0)))
    d2_d1_max = float(np.max(np.abs(d2 @ d1)))
    d3_d2_max = float(np.max(np.abs(d3 @ d2)))

    # SVD ranks
    r0 = int(np.linalg.matrix_rank(d0, tol=1e-9))
    r1 = int(np.linalg.matrix_rank(d1, tol=1e-9))
    r2 = int(np.linalg.matrix_rank(d2, tol=1e-9))
    r3 = int(np.linalg.matrix_rank(d3, tol=1e-9))

    ranks = [r0, r1, r2, r3, 0]
    incoming = [0, r0, r1, r2, r3]
    betti = [dims_cur[k] - ranks[k] - incoming[k] for k in range(5)]
    euler_cells = sum(((-1) ** k) * dims_cur[k] for k in range(5))
    euler_betti = sum(((-1) ** k) * betti[k] for k in range(5))
    sectors_729 = 3 ** betti[2]

    all_checks_pass = (
        dims_cur == [16, 64, 96, 64, 16]
        and d0.shape == (64, 16)
        and d1.shape == (96, 64)
        and d2.shape == (64, 96)
        and d3.shape == (16, 64)
        and d1_d0_max < 1e-12
        and d2_d1_max < 1e-12
        and d3_d2_max < 1e-12
        and [r0, r1, r2, r3] == [15, 45, 45, 15]
        and betti == [1, 4, 6, 4, 1]
        and euler_cells == 0
        and euler_betti == 0
        and sectors_729 == 729
    )

    return {
        "certificate": "YM336_Explicit4DCellularCochainBianchiCubeExactnessAndT42RankNullityCert",
        "probe": "Probe 86",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "cochain_dims": dims_cur,
        "d0_shape": list(d0.shape),
        "d1_shape": list(d1.shape),
        "d2_shape": list(d2.shape),
        "d3_shape": list(d3.shape),
        "max_abs_d1_d0": d1_d0_max,
        "max_abs_d2_d1": d2_d1_max,
        "max_abs_d3_d2": d3_d2_max,
        "svd_ranks": [r0, r1, r2, r3],
        "betti_numbers": betti,
        "euler_cells": euler_cells,
        "euler_betti": euler_betti,
        "z3_vortex_sectors_3_pow_b2": sectors_729,
    }


if __name__ == "__main__":
    result = run_probe_ym336()
    out_path = Path("probes/probe_ym336_explicit_4d_cellular_cochain_bianchi_cube_and_t42_rank_nullity.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
