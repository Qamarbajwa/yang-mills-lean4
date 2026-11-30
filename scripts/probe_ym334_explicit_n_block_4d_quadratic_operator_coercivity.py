#!/usr/bin/env python3
"""
Probe 84 (YM334): Explicit N_blocks = 3^4 = 81 4D Hypercubic Quadratic Operator Coercivity,
Neighbor-Shift L2 Norm Invariance, Unit-Exchange (1/81)*rho_int Rayleigh Floor,
and Fibonacci-Damped (1/phi)*rho_int Rayleigh Floor across p_w in [5844/15625, 52/81].
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def build_4d_torus_neighbors(L: int) -> np.ndarray:
    """Return (N_blocks, 8) neighbor index array for an L^4 periodic 4D hypercubic lattice."""
    n_blocks = L ** 4
    nbr = np.zeros((n_blocks, 8), dtype=int)
    shifts = [
        (1, 0, 0, 0), (-1, 0, 0, 0),
        (0, 1, 0, 0), (0, -1, 0, 0),
        (0, 0, 1, 0), (0, 0, -1, 0),
        (0, 0, 0, 1), (0, 0, 0, -1),
    ]

    def encode(x0: int, x1: int, x2: int, x3: int) -> int:
        return (((x0 * L + x1) * L + x2) * L + x3)

    for x0 in range(L):
        for x1 in range(L):
            for x2 in range(L):
                for x3 in range(L):
                    b = encode(x0, x1, x2, x3)
                    for d, (d0, d1, d2, d3) in enumerate(shifts):
                        nbr[b, d] = encode(
                            (x0 + d0) % L,
                            (x1 + d1) % L,
                            (x2 + d2) % L,
                            (x3 + d3) % L,
                        )
    return nbr


def su3_adj_char(mu: float) -> float:
    return (9.0 * (mu ** 2) - 1.0) / 8.0


def run_probe_ym334() -> dict:
    rng = np.random.default_rng(20260334)
    L = 3
    n_blocks = L ** 4  # 81 blocks in 4D periodic torus
    nbr = build_4d_torus_neighbors(L)
    rho_int = 2.5
    phi = (1.0 + math.sqrt(5.0)) / 2.0

    # Verify every direction d in Fin 8 is a bijection on Fin N_blocks
    all_bijective = all(len(set(nbr[:, d].tolist())) == n_blocks for d in range(8))

    # Build symmetric adversarial unit-exchange matrix H_unit at p_w = 52/81 (worst-case 80/81)
    # Use a bipartite alternating chessboard sign pattern on T^4 so off-diagonal interference is maximally negative
    p_w = 52.0 / 81.0
    mu_chi = 1.0 - 1.5 * p_w  # 1/27
    a_unit_max = abs(su3_adj_char(mu_chi)) * rho_int  # (10/81)*rho_int when |chi8|=10/81; test extremal 10/81
    a_unit_extremal = (10.0 / 81.0) * rho_int

    H_unit = np.diag(np.full(n_blocks, rho_int))
    A_unit = np.zeros((n_blocks, 8))
    for b in range(n_blocks):
        for d in range(8):
            # Symmetric coupling along undirected edges: A(b, d) = -a_unit_extremal
            A_unit[b, d] = -a_unit_extremal
            H_unit[b, nbr[b, d]] += A_unit[b, d]

    # Build symmetric Fibonacci-damped matrix H_fib with |A_fib(b,d)| = rho_int / (8 * phi^2)
    a_fib_max = rho_int / (8.0 * (phi ** 2))
    H_fib = np.diag(np.full(n_blocks, rho_int))
    A_fib = np.zeros((n_blocks, 8))
    for b in range(n_blocks):
        for d in range(8):
            A_fib[b, d] = -a_fib_max
            H_fib[b, nbr[b, d]] += A_fib[b, d]

    # Exact eigenvalues of H_unit and H_fib
    eigs_unit = np.linalg.eigvalsh(H_unit)
    eigs_fib = np.linalg.eigvalsh(H_fib)
    min_eig_unit = float(np.min(eigs_unit))
    min_eig_fib = float(np.min(eigs_fib))
    floor_unit = (1.0 / 81.0) * rho_int
    floor_fib = (1.0 / phi) * rho_int

    # Check 1,000 random vectors v in R^81 for neighbor-shift L2 invariance and Rayleigh floors
    max_shift_err = 0.0
    min_rayleigh_unit = float("inf")
    min_rayleigh_fib = float("inf")
    for _ in range(1000):
        v = rng.standard_normal(n_blocks)
        norm_sq = float(np.dot(v, v))
        for d in range(8):
            shifted_sq = float(np.sum(v[nbr[:, d]] ** 2))
            max_shift_err = max(max_shift_err, abs(shifted_sq - norm_sq))
        q_unit = float(v @ H_unit @ v)
        q_fib = float(v @ H_fib @ v)
        min_rayleigh_unit = min(min_rayleigh_unit, q_unit / norm_sq)
        min_rayleigh_fib = min(min_rayleigh_fib, q_fib / norm_sq)

    all_checks_pass = (
        all_bijective
        and max_shift_err < 1e-12
        and min_eig_unit >= floor_unit - 1e-12
        and min_eig_fib >= floor_fib - 1e-12
        and min_rayleigh_unit >= floor_unit - 1e-12
        and min_rayleigh_fib >= floor_fib - 1e-12
    )

    return {
        "certificate": "YM334_ExplicitNBlock4DHypercubicQuadraticOperatorCoercivityAndRayleighFloorCert",
        "probe": "Probe 84",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "n_blocks_4d": n_blocks,
        "all_8_shifts_bijective": all_bijective,
        "max_shift_norm_invariance_err": max_shift_err,
        "rho_int": rho_int,
        "unit_exchange_floor_1_81": floor_unit,
        "min_eig_H_unit": min_eig_unit,
        "min_rayleigh_unit_1000": min_rayleigh_unit,
        "fibonacci_floor_1_phi": floor_fib,
        "min_eig_H_fib": min_eig_fib,
        "min_rayleigh_fib_1000": min_rayleigh_fib,
        "p_w_ref": p_w,
        "a_unit_max_at_pw_ref": a_unit_max,
    }


if __name__ == "__main__":
    result = run_probe_ym334()
    out_path = Path("probes/probe_ym334_explicit_n_block_4d_quadratic_operator_coercivity.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
