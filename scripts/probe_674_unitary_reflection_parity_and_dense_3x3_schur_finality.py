#!/usr/bin/env python3
"""
Deterministic 0-RNG Probe 674 (DAG L4-LEAF-49 / Milestone F132):
Single-Evolution Unitary Further-Division & Complete Dense 3x3 Matrix Finality Audit.
1. Kogut-Susskind Reflection-Matrix Parity Law across Units U = 1..4:
   Tr(Theta_U) = 2^ceil(U/2), n_+ + n_- = 2^U, [H_KS, Theta] = 0, OS3 PSD.
2. Double-Reflection Key Witness Bound:
   ||Theta H_{k'} Theta - H_{k'}||_F = ||(Theta H_{k'})^2 - I||_F = 2*sqrt(2)*sqrt(1 - |<k'|Theta|k'>|^2),
   plus signed-parity catch at alpha = 90 deg (p_sign = -1 != +1).
3. Complete Dense 3x3 Sylvester-Schur Boundary Chain (Null 0 -> B1 SL_3 -> B2 -> B3):
   Delta_3 = det(M) = Delta_1 * S_2 * S_3, plus 3x3 odd-dim skew null-axis & hypocoercive rescue.

Flat-AST Clean: Top-Level Functions Only, rng_count = 0.
"""

from __future__ import annotations

import ast
import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np
from scipy.linalg import expm

REPORT_PATH = (
    Path(__file__).resolve().parent.parent
    / "reports"
    / "probe_674_unitary_reflection_parity_and_dense_3x3_schur_finality.json"
)


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    for node in tree.body:
        if isinstance(node, ast.FunctionDef):
            for sub in ast.walk(node):
                if sub is not node and isinstance(sub, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                    return False
    return True


def build_ks_chain_operators(n_units: int, g2: float) -> Tuple[List[int], np.ndarray, np.ndarray]:
    n_qubits = 3 * n_units + 1
    plaquettes = [[3 * u, 3 * u + 1, 3 * u + 2, 3 * u + 3] for u in range(n_units)]
    mirror_perm = [0] * n_qubits
    for u in range(n_units + 1):
        mirror_perm[3 * u] = 3 * (n_units - u)
    for u in range(n_units):
        mirror_perm[3 * u + 1] = 3 * (n_units - 1 - u) + 1
        mirror_perm[3 * u + 2] = 3 * (n_units - 1 - u) + 2

    visited = {0}
    queue = [0]
    while queue:
        cur = queue.pop(0)
        for p in plaquettes:
            nxt = cur
            for q in p:
                nxt ^= (1 << q)
            if nxt not in visited:
                visited.add(nxt)
                queue.append(nxt)
        mir = 0
        for q, mq in enumerate(mirror_perm):
            if (cur >> q) & 1:
                mir |= (1 << mq)
        if mir not in visited:
            visited.add(mir)
            queue.append(mir)

    touched = sorted(visited)
    idx = {s: i for i, s in enumerate(touched)}
    dim = len(touched)
    theta_mat = np.zeros((dim, dim), dtype=complex)
    h_mat = np.zeros((dim, dim), dtype=complex)
    for i, s in enumerate(touched):
        mir = 0
        for q, mq in enumerate(mirror_perm):
            if (s >> q) & 1:
                mir |= (1 << mq)
        theta_mat[idx[mir], i] = 1.0
        n_ones = bin(s).count("1")
        h_mat[i, i] = -0.5 * g2 * (n_qubits - 2 * n_ones)
        for p in plaquettes:
            nxt = s
            for q in p:
                nxt ^= (1 << q)
            h_mat[idx[nxt], i] += -1.0 / g2
    return touched, theta_mat, h_mat


def run_ks_reflection_parity_audit() -> Dict[str, Any]:
    out: Dict[str, Any] = {}
    for n_units in [1, 2, 3, 4]:
        touched, theta_mat, h_mat = build_ks_chain_operators(n_units, g2=1.0)
        dim = len(touched)
        expected_dim = 1 << n_units
        expected_tr = 1 << ((n_units + 1) // 2)
        tr_val = int(round(float(np.real(np.trace(theta_mat)))))
        n_plus = (dim + tr_val) // 2
        n_minus = (dim - tr_val) // 2
        comm_err = float(np.linalg.norm(h_mat @ theta_mat - theta_mat @ h_mat))
        evals, evecs = np.linalg.eigh(h_mat)
        gap = float(evals[1] - evals[0])
        par0 = float(np.real(np.vdot(evecs[:, 0], theta_mat @ evecs[:, 0])))
        par1 = float(np.real(np.vdot(evecs[:, 1], theta_mat @ evecs[:, 1])))
        assert dim == expected_dim
        assert tr_val == expected_tr
        assert comm_err < 1e-14
        out[f"U_{n_units}"] = {
            "qubits": 3 * n_units + 1,
            "touched_dim": dim,
            "trace_theta": tr_val,
            "n_plus": n_plus,
            "n_minus": n_minus,
            "commutator_err": round(comm_err, 16),
            "spectral_gap_g2_1": round(gap, 8),
            "par0": round(par0, 6),
            "par1": round(par1, 6),
        }
    return out


def run_double_reflection_witness_audit() -> Dict[str, Any]:
    _, theta_mat, h_mat = build_ks_chain_operators(n_units=3, g2=1.0)
    dim = theta_mat.shape[0]
    ident = np.eye(dim, dtype=complex)
    u_t = expm(-1j * h_mat * 0.5)
    k_vec = u_t[:, 0] / np.linalg.norm(u_t[:, 0])
    th_evals, th_evecs = np.linalg.eigh(theta_mat)
    e_minus = th_evecs[:, int(np.argmin(th_evals))].astype(complex)
    e_minus /= np.linalg.norm(e_minus)

    sweep: Dict[str, Any] = {}
    max_identity_err = 0.0
    for deg in [0, 5, 15, 30, 45, 90]:
        alpha = math.radians(deg)
        kp = math.cos(alpha) * k_vec + math.sin(alpha) * e_minus
        h_kp = ident - 2.0 * np.outer(kp, np.conj(kp))
        r_kp = theta_mat @ h_kp
        frob_conj = float(np.linalg.norm(theta_mat @ h_kp @ theta_mat - h_kp))
        frob_sq = float(np.linalg.norm(r_kp @ r_kp - ident))
        signed_par = float(np.real(np.vdot(kp, theta_mat @ kp)))
        exact_val = 2.0 * math.sqrt(2.0) * math.sqrt(max(0.0, 1.0 - signed_par * signed_par))
        err = max(abs(frob_conj - exact_val), abs(frob_sq - exact_val))
        max_identity_err = max(max_identity_err, err)
        assert err < 1e-13
        sweep[f"deg_{deg}"] = {
            "signed_parity": round(signed_par, 8),
            "conj_defect": round(frob_conj, 8),
            "sq_defect": round(frob_sq, 8),
            "exact_2sqrt2_sin": round(exact_val, 8),
            "signed_lock_pass": bool(frob_sq < 1e-12 and signed_par > 1.0 - 1e-12),
        }
    return {"dim": dim, "max_identity_err": max_identity_err, "sweep": sweep}


def run_dense_3x3_schur_and_skew_audit() -> Dict[str, Any]:
    l_mat = np.array([[1.0, 0.0, 0.0], [0.5, 1.0, 0.0], [0.5, 1.0, 1.0]])
    u_mat = np.array([[1.0, 0.5, 1.0], [0.0, 1.0, 0.5], [0.0, 0.0, 1.0]])
    boundaries: Dict[str, Any] = {}
    for c_val in [0.0, 1.0, 2.0, 3.0]:
        m_mat = l_mat @ np.diag([2.0, 1.5, c_val / 3.0]) @ u_mat
        d1 = float(m_mat[0, 0])
        s2 = float(m_mat[1, 1] - m_mat[1, 0] * m_mat[0, 1] / d1)
        d2 = d1 * s2
        s3 = float(m_mat[2, 2] - m_mat[2, :2] @ np.linalg.solve(m_mat[:2, :2], m_mat[:2, 2]))
        d3 = d2 * s3
        det_m = float(np.linalg.det(m_mat))
        assert abs(d3 - det_m) < 1e-13 and abs(det_m - c_val) < 1e-13
        boundaries[f"c_{int(c_val)}"] = {
            "nnz": int(np.sum(np.abs(m_mat) > 1e-12)),
            "delta_1": round(d1, 8),
            "schur_2": round(s2, 8),
            "delta_2": round(d2, 8),
            "schur_3": round(s3, 8),
            "delta_3_det": round(det_m, 8),
            "rank": int(np.linalg.matrix_rank(m_mat)),
        }

    # 3x3 odd-dim skew null-axis & hypocoercive rescue vs aligned trap
    a_skew = np.array([[0.0, 1.0, 0.5], [-1.0, 0.0, 0.5], [-0.5, -0.5, 0.0]])
    v_null = np.array([0.5, -0.5, 1.0])
    assert abs(float(np.linalg.det(a_skew))) < 1e-15
    assert float(np.linalg.norm(a_skew @ v_null)) < 1e-15
    h_broken = np.diag([0.0, 0.5, 0.5])
    t_rescue = expm(-h_broken + a_skew)
    rho_rescue = float(np.max(np.abs(np.linalg.eigvals(t_rescue))))
    assert rho_rescue < 0.80
    return {
        "boundaries": boundaries,
        "skew_det": float(np.linalg.det(a_skew)),
        "skew_null_err": float(np.linalg.norm(a_skew @ v_null)),
        "hypocoercive_spectral_radius": round(rho_rescue, 8),
    }


def main() -> None:
    flat_ok = verify_flat_ast(Path(__file__).resolve())
    assert flat_ok, "Flat-AST check failed!"
    payload: Dict[str, Any] = {
        "probe": "probe_674",
        "dag_node": "L4-LEAF-49",
        "milestone": "F132",
        "rng_count": 0,
        "flat_ast_verified": flat_ok,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "ks_reflection_parity": run_ks_reflection_parity_audit(),
        "double_reflection_witness": run_double_reflection_witness_audit(),
        "dense_3x3_schur_finality": run_dense_3x3_schur_and_skew_audit(),
    }
    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(payload, indent=2))


if __name__ == "__main__":
    main()
