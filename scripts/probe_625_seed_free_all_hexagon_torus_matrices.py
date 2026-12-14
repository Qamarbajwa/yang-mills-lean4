#!/usr/bin/env python3
"""
Phase-19 Seed-Free Probe 625:
Exact All-Hexagon Periodic Torus (T^2, chi = 0) Chain-Complex Matrices, Hodge 1-Form Laplacian
(Betti_1 = 2 Donut Loops), Hexagonal Face-Laplacian Schur TARE, and SU(3) A_2 Cartan Matrix.

Constructs deterministically (0 RNG) an exact periodic m x n hexagonal torus (m=4, n=4):
  - F = 16 hexagons, V = 32 vertices (degree 3), E = 48 edges (each shared by 2 hexagons)
  - Exact Euler characteristic: chi = V - E + F = 32 - 48 + 16 = 0
  - Exact boundary operators B1 (32 x 48) and B2 (48 x 16) obeying B1 @ B2 = 0
  - Exact Hodge 0-, 1-, 2-form Laplacians:
      Delta_0 = B1 @ B1^T (dim ker = beta_0 = 1)
      Delta_1 = B1^T @ B1 + B2 @ B2^T (dim ker = beta_1 = 2, the 2 donut cycles!)
      Delta_2 = B2^T @ B2 = L_hex (6-regular hexagonal dual Laplacian, dim ker = beta_2 = 1)
  - Exact Schur-complement TARE of L_hex (taring face 0) & SU(3) A_2 Cartan Gram matrix [[2,-1],[-1,2]].

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import time
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "reports" / "probe_625_seed_free_all_hexagon_torus_matrices.json"


def build_hexagonal_torus_complex(m: int = 4, n: int = 4):
    """
    Build an exact periodic m x n honeycomb (all-hexagon) cellular complex on T^2.
    Each unit cell (i, j) in Z_m x Z_n has:
      - 2 vertices: A(i, j) [sublattice 0] and B(i, j) [sublattice 1] -> V = 2*m*n
      - 3 oriented edges leaving A(i, j):
          e0(i, j): A(i, j) -> B(i, j)
          e1(i, j): A(i, j) -> B((i-1)%m, j)
          e2(i, j): A(i, j) -> B(i, (j-1)%n)
        -> E = 3*m*n
      - 1 hexagonal face H(i, j) bounded by the 6 oriented edges:
          +e0(i, j) - e1(i+1, j) + e2(i+1, j) - e0(i+1, j-1) + e1(i+1, j-1) - e2(i, j)
        Verify boundary of H(i, j):
          (B(i,j)-A(i,j)) - (B(i,j)-A(i+1,j)) + (B(i+1,j-1)-A(i+1,j))
          - (B(i+1,j-1)-A(i+1,j-1)) + (B(i,j-1)-A(i+1,j-1)) - (B(i,j-1)-A(i,j)) = 0!
        -> F = m*n
    """
    V = 2 * m * n
    E = 3 * m * n
    F = m * n

    def vid(i: int, j: int, sub: int) -> int:
        return ((i % m) * n + (j % n)) * 2 + sub

    def eid(i: int, j: int, kind: int) -> int:
        return ((i % m) * n + (j % n)) * 3 + kind

    def fid(i: int, j: int) -> int:
        return (i % m) * n + (j % n)

    B1 = np.zeros((V, E), dtype=np.int64)
    for i in range(m):
        for j in range(n):
            # e0: A(i,j) -> B(i,j)
            c0 = eid(i, j, 0)
            B1[vid(i, j, 1), c0] = 1
            B1[vid(i, j, 0), c0] = -1
            # e1: A(i,j) -> B(i-1,j)
            c1 = eid(i, j, 1)
            B1[vid(i - 1, j, 1), c1] = 1
            B1[vid(i, j, 0), c1] = -1
            # e2: A(i,j) -> B(i,j-1)
            c2 = eid(i, j, 2)
            B1[vid(i, j - 1, 1), c2] = 1
            B1[vid(i, j, 0), c2] = -1

    B2 = np.zeros((E, F), dtype=np.int64)
    for i in range(m):
        for j in range(n):
            f = fid(i, j)
            B2[eid(i, j, 0), f] += 1
            B2[eid(i + 1, j, 1), f] -= 1
            B2[eid(i + 1, j, 2), f] += 1
            B2[eid(i + 1, j - 1, 0), f] -= 1
            B2[eid(i + 1, j - 1, 1), f] += 1
            B2[eid(i, j, 2), f] -= 1

    return V, E, F, B1, B2


def main() -> None:
    t0 = time.perf_counter()

    m, n = 4, 4
    V, E, F, B1, B2 = build_hexagonal_torus_complex(m, n)
    chi = V - E + F
    assert V == 32 and E == 48 and F == 16 and chi == 0

    # 1. Exact Chain Complex Identity: B1 @ B2 == 0
    b1b2_max = int(np.max(np.abs(B1 @ B2)))
    assert b1b2_max == 0

    # Verify every vertex has degree 3, every edge has 2 faces, every face has 6 edges
    assert np.all(np.sum(np.abs(B1), axis=1) == 3)
    assert np.all(np.sum(np.abs(B2), axis=1) == 2)
    assert np.all(np.sum(np.abs(B2), axis=0) == 6)

    # 2. Exact Hodge Laplacians Delta_0, Delta_1, Delta_2 = L_hex
    Delta_0 = (B1 @ B1.T).astype(np.float64)
    Delta_1 = (B1.T @ B1 + B2 @ B2.T).astype(np.float64)
    L_hex = (B2.T @ B2).astype(np.float64)

    evals_0 = np.linalg.eigvalsh(Delta_0)
    evals_1 = np.linalg.eigvalsh(Delta_1)
    evals_2 = np.linalg.eigvalsh(L_hex)

    beta_0 = int(np.sum(evals_0 < 1e-10))
    beta_1 = int(np.sum(evals_1 < 1e-10))
    beta_2 = int(np.sum(evals_2 < 1e-10))
    assert (beta_0, beta_1, beta_2) == (1, 2, 1)
    assert beta_0 - beta_1 + beta_2 == 0

    # 3. Schur-Complement TARE of L_hex (grounding/taring face 0, leaving 15x15 reduced bulk-free matrix)
    # Partition L_hex = [[A, B], [B^T, D]] with A = L_hex[1:, 1:] (15x15), D = L_hex[0:1, 0:1] (1x1 = 6)
    L_reduced = L_hex[1:, 1:]
    red_evals = np.linalg.eigvalsh(L_reduced)
    lambda_min_reduced = float(red_evals[0])
    lambda_max_reduced = float(red_evals[-1])
    assert lambda_min_reduced > 0.0
    # Verify exact Schur complement S = D - B^T A^{-1} B = 0 (because ker(L_hex) = span(1_16)!)
    B_col = L_hex[1:, 0:1]
    schur_tare_residual = float((L_hex[0:1, 0:1] - B_col.T @ np.linalg.solve(L_reduced, B_col))[0, 0])
    assert abs(schur_tare_residual) < 1e-13

    # 4. Exact SU(3) A_2 Cartan / Hexagonal Gram Matrix
    G_A2 = np.array([[2.0, -1.0], [-1.0, 2.0]])
    a2_evals = np.linalg.eigvalsh(G_A2)
    a2_det = float(np.linalg.det(G_A2))
    assert abs(a2_det - 3.0) < 1e-14
    assert np.allclose(a2_evals, [1.0, 3.0], atol=1e-14)

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "YM Phase-19 Probe 625 (All-Hexagon Torus Matrices)",
        "title": "Seed-Free Periodic All-Hexagon Torus (T^2, chi=0) Chain Complex, Hodge Laplacians, Schur TARE & SU(3) A_2 Matrix",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "rng_calls": 0,
        "elapsed_seconds": elapsed,
        "status": "PASS",
        "torus_topology": {
            "grid": [m, n],
            "V": V,
            "E": E,
            "F": F,
            "euler_chi": chi,
            "vertex_degree": 3,
            "face_sides": 6,
            "B1_B2_max_abs": b1b2_max,
        },
        "betti_numbers": {
            "beta_0": beta_0,
            "beta_1_donut_cycles": beta_1,
            "beta_2": beta_2,
            "alt_sum_chi": beta_0 - beta_1 + beta_2,
        },
        "hex_face_laplacian_L_hex": {
            "shape": [F, F],
            "null_dim": beta_2,
            "first_nonzero_gap_lambda1": float(evals_2[1]),
            "max_eigenvalue": float(evals_2[-1]),
            "schur_tare_residual_face0": schur_tare_residual,
            "tared_reduced_min_eval": lambda_min_reduced,
            "tared_reduced_max_eval": lambda_max_reduced,
        },
        "su3_a2_cartan_matrix": {
            "matrix": [[2, -1], [-1, 2]],
            "det": a2_det,
            "eigenvalues": [float(x) for x in a2_evals],
        },
        "tier2_epistemic_lock": {
            "flag1a_gauge_invariance": True,
            "flag2_uniform_L_crossover_mass_gap": False,
            "flag3_continuum_os_mass_gap": False,
        },
    }
    raw = json.dumps(payload, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"Probe 625 PASS in {elapsed:.4f}s | RNG=0 | HexTorus(V={V},E={E},F={F},chi={chi}) | "
        f"B1*B2={b1b2_max} | Betti=({beta_0},{beta_1},{beta_2}) | "
        f"L_hex_gap={evals_2[1]:.4f} | SchurTare={schur_tare_residual:.2e} | A2_det={a2_det:.1f} | "
        f"SHA256={payload['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
