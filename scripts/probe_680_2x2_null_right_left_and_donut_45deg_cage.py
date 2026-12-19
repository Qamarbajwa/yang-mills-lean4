"""
0-RNG Deterministic Probe 680 (DAG L4-LEAF-55 -> Milestone F138):
Minimal 2x2 Null-Pivot Right/Left Complete Basis (MAT-025) & Centered (0,0) Donut 45-Degree
Null-Space Reflection Cage (MAT-024):
  1. Pure Null Generators: R = [[0,1],[0,0]], L = [[0,0],[1,0]], R^2 = L^2 = 0.
  2. Complete 4-Basis Closure: {RL, LR, R, L} spans ALL of M_2(C) (rank = 4/4, Gram det = 1.0).
  3. Exact Pauli & 45-Degree Mirror Closure: R+L = H_+45 = sigma_x, -i(R-L) = sigma_y,
     [R,L] = sigma_z, {R,L} = I_2, H_+45 H_-45 = -I_2 (fixes only grid (0,0)).
  4. Exact Weyl-Minkowski 4D Interval: det(t*I_2 + x*sig_x + y*sig_y + z*sig_z) == t^2-x^2-y^2-z^2.
  5. Centered (0,0) Donut + 45-Degree Null-Portal Schur Closure & 32-Tick Exact Return.

Author: Qamar Munawer
Date: 2026-12-19
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import ast
import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict

import numpy as np

REPORT_PATH = (
    Path(__file__).resolve().parents[1]
    / "reports"
    / "probe_680_2x2_null_right_left_and_donut_45deg_cage.json"
)


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    banned_imports = {"random", "secrets"}
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name.split(".")[0] in banned_imports:
                    return False
        elif isinstance(node, ast.ImportFrom):
            if node.module and node.module.split(".")[0] in banned_imports:
                return False
        elif isinstance(node, ast.Attribute):
            if node.attr in {"rand", "randn", "randint", "random", "default_rng", "seed"}:
                return False
    return True


def step_donut_tick(state: np.ndarray, n_rad: int) -> np.ndarray:
    nxt = np.zeros_like(state)
    for d in range(4):
        for k in range(n_rad - 1):
            nxt[d, k + 1] = state[d, k]
        nxt[d, n_rad] = state[d, n_rad - 1]
        for k in range(n_rad - 1):
            nxt[d, n_rad + k + 1] = state[d, n_rad + k]
        nxt[(d + 1) % 4, 0] = state[d, 2 * n_rad - 1]
    return nxt


def main() -> None:
    script_path = Path(__file__).resolve()
    assert verify_flat_ast(script_path), "Flat-AST / 0-RNG check failed"

    r_op = np.array([[0.0, 1.0], [0.0, 0.0]], dtype=np.complex128)
    l_op = np.array([[0.0, 0.0], [1.0, 0.0]], dtype=np.complex128)
    r2_err = float(np.linalg.norm(r_op @ r_op, "fro"))
    l2_err = float(np.linalg.norm(l_op @ l_op, "fro"))

    basis = [r_op @ l_op, l_op @ r_op, r_op, l_op]
    b_mat = np.column_stack([m.reshape(-1) for m in basis])
    rank = int(np.linalg.matrix_rank(b_mat))
    gram_det = float(np.real(np.linalg.det(b_mat.conj().T @ b_mat)))

    sig_x = r_op + l_op
    sig_y = -1j * (r_op - l_op)
    sig_z = (r_op @ l_op) - (l_op @ r_op)
    id_2 = (r_op @ l_op) + (l_op @ r_op)
    h_p45 = np.array([[0.0, 1.0], [1.0, 0.0]], dtype=np.complex128)
    h_m45 = np.array([[0.0, -1.0], [-1.0, 0.0]], dtype=np.complex128)
    center_inv_err = float(np.linalg.norm(h_p45 @ h_m45 - (-id_2), "fro"))
    pauli_err = float(np.linalg.norm(sig_x @ sig_y - 1j * sig_z, "fro"))

    m_test = np.array([[1.7 - 0.3j, -2.1 + 0.8j], [0.4 + 1.2j, -0.9 + 0.5j]], dtype=np.complex128)
    m_rec = m_test[0, 0] * basis[0] + m_test[1, 1] * basis[1] + m_test[0, 1] * basis[2] + m_test[1, 0] * basis[3]
    rec_err = float(np.linalg.norm(m_test - m_rec, "fro"))

    # Weyl-Minkowski interval check
    max_weyl_err = 0.0
    for t, x, y, z in [(5.0, 1.0, 2.0, 2.0), (5.0, 3.0, 4.0, 0.0), (1.0, 2.0, 2.0, 2.0)]:
        x2 = t * id_2 + x * sig_x + y * sig_y + z * sig_z
        max_weyl_err = max(max_weyl_err, abs(float(np.real(np.linalg.det(x2))) - (t * t - x * x - y * y - z * z)))

    # Centered (0,0) Donut 45-degree 32-tick lossless return
    n_rad = 4
    packets = np.zeros((4, 2 * n_rad), dtype=np.float64)
    for d in range(4):
        packets[d, 0] = 0.5
    state = packets.copy()
    e0 = float(np.sum(packets ** 2))
    max_e_drift = 0.0
    for _ in range(32):
        state = step_donut_tick(state, n_rad)
        max_e_drift = max(max_e_drift, abs(float(np.sum(state ** 2)) - e0))
    return_err = float(np.linalg.norm(state - packets, "fro"))

    assert r2_err == 0.0 and l2_err == 0.0 and rank == 4 and abs(gram_det - 1.0) < 1e-14
    assert center_inv_err == 0.0 and pauli_err == 0.0 and rec_err == 0.0
    assert max_weyl_err < 1e-13 and max_e_drift < 1e-14 and return_err < 1e-15

    payload: Dict[str, Any] = {
        "probe_id": "probe_680",
        "dag_leaf": "L4-LEAF-55",
        "milestone": "F138",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "r2_err": r2_err,
        "l2_err": l2_err,
        "basis_rank": rank,
        "gram_det": gram_det,
        "reconstruction_err": rec_err,
        "pauli_closure_err": pauli_err,
        "center_inversion_err": center_inv_err,
        "max_weyl_minkowski_det_err": max_weyl_err,
        "donut_max_energy_drift": max_e_drift,
        "donut_32tick_return_err": return_err,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"PROBE_680_PASS sha256={payload['sha256'][:16]} rank={rank}/4 "
        f"weyl_err={max_weyl_err:.2e} return_err={return_err:.2e}"
    )


if __name__ == "__main__":
    main()
