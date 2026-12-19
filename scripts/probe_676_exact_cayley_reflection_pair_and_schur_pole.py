"""
0-RNG Deterministic Probe 676 (DAG L4-LEAF-51 -> Milestone F134):
Exact Rational Cayley-Rodrigues Reflection Pair, Non-Commutativity Parity Witness,
Principal-Axis Degeneracy Unification, and General Non-Diagonal (b != 0) Schur Pole & Fredholm Cancellation.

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
from typing import Any, Dict, List

import numpy as np

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "probe_676_exact_cayley_reflection_pair_and_schur_pole.json"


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


def householder(u: np.ndarray) -> np.ndarray:
    u = u / np.linalg.norm(u)
    return np.eye(3) - 2.0 * np.outer(u, u)


def run_exact_cayley_and_commutator_audit() -> Dict[str, Any]:
    u = np.array([1.0, 0.0, 0.0])
    v = np.array([0.0, 1.0, 0.0])
    w = np.cross(u, v)
    Omega = np.outer(v, u) - np.outer(u, v)
    Omega2 = Omega @ Omega
    Hu = householder(u)

    W_aniso = np.diag([3.0, 2.0, 1.0])
    W_degen = np.diag([2.5, 2.5, 1.0])  # lam_v == lam_u degeneracy boundary!

    rows: List[Dict[str, Any]] = []
    max_cayley_err = 0.0
    max_lin_def_err = 0.0
    max_comm_err = 0.0
    max_axis_err = 0.0

    for eps in [0.0, 1e-4, 1e-2, 0.25, 1.0, 4.0]:
        u_p = (u + eps * v) / math.sqrt(1.0 + eps * eps)
        Hup = householder(u_p)
        R = Hup @ Hu
        denom = 1.0 + eps * eps

        # 1. Exact rational Cayley-Rodrigues formula
        R_exact = np.eye(3) + (2.0 * eps / denom) * Omega + (2.0 * eps * eps / denom) * Omega2
        c_err = float(np.linalg.norm(R - R_exact))
        max_cayley_err = max(max_cayley_err, c_err)

        # 2. Exact linear-generator defect ||R - (I + 2*eps*Omega)||_F^2 = 8*eps^4 / (1 + eps^2)
        lin_sq = float(np.sum((R - (np.eye(3) + 2.0 * eps * Omega)) ** 2))
        lin_exact = 8.0 * (eps ** 4) / denom
        l_err = abs(lin_sq - lin_exact)
        max_lin_def_err = max(max_lin_def_err, l_err)

        # 3. Exact commutator / double-reflection witness ||[H_u', H_u]||_F^2 = ||R^2 - I||_F^2 = 32*eps^2 / (1+eps^2)^2
        comm_hh_sq = float(np.sum((Hup @ Hu - Hu @ Hup) ** 2))
        r2_sq = float(np.sum((R @ R - np.eye(3)) ** 2))
        w_exact = 32.0 * (eps ** 2) / (denom ** 2)
        cm_err = max(abs(comm_hh_sq - w_exact), abs(r2_sq - w_exact))
        max_comm_err = max(max_comm_err, cm_err)

        # 4. Exact principal-axis commutator lift ||[H_u', W]||_F^2 = 8*eps^2 / (1+eps^2)^2 * (lam_v - lam_u)^2
        axis_sq = float(np.sum((Hup @ W_aniso - W_aniso @ Hup) ** 2))
        axis_exact = 8.0 * (eps ** 2) / (denom ** 2) * ((2.0 - 3.0) ** 2)
        degen_sq = float(np.sum((Hup @ W_degen - W_degen @ Hup) ** 2))
        ax_err = max(abs(axis_sq - axis_exact), degen_sq)
        max_axis_err = max(max_axis_err, ax_err)

        assert c_err < 1e-13 and l_err < 1e-13 and cm_err < 1e-13 and ax_err < 1e-13
        rows.append({
            "eps": eps,
            "cayley_err": c_err,
            "lin_defect_sq": round(lin_sq, 12),
            "comm_witness_sq": round(comm_hh_sq, 12),
            "axis_lift_sq": round(axis_sq, 12),
            "degen_lift_sq": degen_sq,
        })

    # Verify second zero at orthogonal u' = v (theta = pi/2)
    Hv = householder(v)
    orth_comm_sq = float(np.sum((Hv @ Hu - Hu @ Hv) ** 2))
    assert orth_comm_sq < 1e-15

    return {
        "rows": rows,
        "orthogonal_second_zero_sq": orth_comm_sq,
        "omega_null_axis_err": float(np.linalg.norm(Omega @ w)),
        "max_cayley_err": max_cayley_err,
        "max_lin_def_err": max_lin_def_err,
        "max_comm_err": max_comm_err,
        "max_axis_err": max_axis_err,
    }


def run_nondiagonal_schur_pole_and_fredholm_audit() -> Dict[str, Any]:
    """
    Tests Catch #1 (General non-diagonal b != 0 Schur pole decomposition):
      W_N = [[W_12, b], [b^T, w_33]] with S_3 = w_33 - b^T W_12^{-1} b > 0.
      Exact identity: S_3 * X W^{-1} X^T = S_3 * X_12 W_12^{-1} X_12^T + x_tilde_3 x_tilde_3^T,
      where x_tilde_3 = x_3 - X_12 W_12^{-1} b.
    Verifies BOTH:
      Case A (x_tilde_3 != 0): S_3 * ||X W^{-1} X^T||_F -> ||x_tilde_3||_2^2 != ||x_3||_2^2!
      Case B (x_tilde_3 == 0, Fredholm compatible): 1/S_3 pole cancels identically -> finite limit ||X_12 W_12^{-1} X_12^T||_F!
    """
    W_12 = np.array([[2.6, 0.35], [0.35, 2.1]], dtype=float)
    b = np.array([0.55, -0.40], dtype=float)  # NON-ZERO off-diagonal coupling!
    b_shift = float(b @ np.linalg.solve(W_12, b))
    X_12 = np.array([[0.3, 0.1], [0.1, 0.4], [0.2, 0.2], [0.1, 0.1]], dtype=float)
    x3_raw = np.array([0.2, 0.3, 0.5, 0.4], dtype=float)
    x_shift = X_12 @ np.linalg.solve(W_12, b)
    x_tilde_generic = x3_raw - x_shift

    # Case A: Generic non-diagonal (x_tilde_3 != 0)
    X_gen = np.column_stack([X_12, x3_raw])
    norm_x3_sq = float(np.dot(x3_raw, x3_raw))
    norm_xtilde_sq = float(np.dot(x_tilde_generic, x_tilde_generic))

    # Case B: Fredholm-compatible (x_3 = X_12 W_12^{-1} b => x_tilde_3 == 0!)
    X_fred = np.column_stack([X_12, x_shift])
    base_12 = X_12 @ np.linalg.solve(W_12, X_12.T)
    base_12_norm = float(np.linalg.norm(base_12))

    max_block_err = 0.0
    case_a_rows: List[Dict[str, Any]] = []
    case_b_rows: List[Dict[str, Any]] = []

    for s3 in [1e-1, 1e-2, 1e-3, 1e-4]:
        w33 = b_shift + s3
        W = np.block([[W_12, b[:, None]], [b[None, :], np.array([[w33]])]])
        G_gen = X_gen @ np.linalg.solve(W, X_gen.T)
        rhs_gen = s3 * base_12 + np.outer(x_tilde_generic, x_tilde_generic)
        b_err = float(np.linalg.norm(s3 * G_gen - rhs_gen))
        max_block_err = max(max_block_err, b_err)
        assert b_err < 1e-12

        G_fred = X_fred @ np.linalg.solve(W, X_fred.T)
        fred_err = float(np.linalg.norm(G_fred - base_12))
        assert fred_err < 1e-11

        case_a_rows.append({
            "S_3": s3,
            "S3_times_grad_norm": round(s3 * float(np.linalg.norm(G_gen)), 8),
            "exact_xtilde_norm_sq": round(norm_xtilde_sq, 8),
            "naive_x3_norm_sq": round(norm_x3_sq, 8),
            "block_id_err": b_err,
        })
        case_b_rows.append({
            "S_3": s3,
            "fredholm_grad_norm": round(float(np.linalg.norm(G_fred)), 8),
            "exact_base12_norm": round(base_12_norm, 8),
            "pole_cancellation_err": fred_err,
        })

    return {
        "b_nondiagonal": b.tolist(),
        "exact_xtilde_norm_sq": round(norm_xtilde_sq, 8),
        "naive_x3_norm_sq": round(norm_x3_sq, 8),
        "max_block_identity_err": max_block_err,
        "case_a_generic_blowup": case_a_rows,
        "case_b_fredholm_cancellation": case_b_rows,
    }


def main() -> None:
    flat_ok = verify_flat_ast(Path(__file__).resolve())
    assert flat_ok, "Flat-AST check failed!"
    payload: Dict[str, Any] = {
        "probe": "probe_676",
        "dag_node": "L4-LEAF-51",
        "milestone": "F134",
        "rng_count": 0,
        "flat_ast_verified": flat_ok,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "cayley_and_commutator": run_exact_cayley_and_commutator_audit(),
        "nondiagonal_schur_pole": run_nondiagonal_schur_pole_and_fredholm_audit(),
    }
    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(payload, indent=2))


if __name__ == "__main__":
    main()
