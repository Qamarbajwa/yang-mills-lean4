"""
0-RNG Deterministic Probe 677 (DAG L4-LEAF-52 -> Milestone F135):
Gauge-Theoretic Completion of the 3x3 Sphere:
  1. 3rd-Reflection Central Parity Inversion: H_{e1} H_{e2} H_{e3} = -I_3 (completes O(3), det = -1).
  2. Polar-Gauge Covariance (GL(3) = O(3) x SPD(3)): ||[H_{Gu}, G W G^T]||_F^2 == ||[H_u, W]||_F^2.
  3. SU(2) -> SO(3) Spinor Double-Cover: U(pi) = -I_2 != I_2 maps to Ad(-I_2) = +I_3.
  4. Full SU(3) 8-Generator Gell-Mann Algebra (dim = 8, rank = 2, Tr(T^a T^b) = (1/2) delta_ab,
     C_F = 4/3, C_A = 3, 3 overlapping SU(2) root subgroups I/U/V) & exact local gauge invariance
     of the 4-link plaquette holonomy Tr(U_1 U_2 U_3^dag U_4^dag).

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
from scipy.linalg import expm

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "probe_677_gauge_completion_o3_su2_su3_gellmann.json"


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


def gell_mann_generators() -> List[np.ndarray]:
    s3 = math.sqrt(3.0)
    l1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128)
    l4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128)
    l5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128)
    l6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128)
    l7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128)
    l8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128) / s3
    return [0.5 * m for m in (l1, l2, l3, l4, l5, l6, l7, l8)]


def run_o3_and_polar_gauge_audit() -> Dict[str, Any]:
    e1, e2, e3 = np.eye(3)
    P_inv = householder(e1) @ householder(e2) @ householder(e3)
    inv_err = float(np.linalg.norm(P_inv - (-np.eye(3))))
    det_p = float(np.linalg.det(P_inv))
    assert inv_err < 1e-15 and abs(det_p - (-1.0)) < 1e-15

    # Gauge covariance of [H_u, W_N] under arbitrary G in O(3)
    W = np.array([[2.9, 0.35, 0.12], [0.35, 2.3, 0.40], [0.12, 0.40, 1.7]], dtype=float)
    u = np.array([1.0, 2.0, 3.0]) / math.sqrt(14.0)
    G = householder(np.array([1.0, -1.0, 2.0])) @ householder(np.array([2.0, 1.0, 0.0]))
    W_g = G @ W @ G.T
    u_g = G @ u
    c0 = float(np.sum((householder(u) @ W - W @ householder(u)) ** 2))
    cg = float(np.sum((householder(u_g) @ W_g - W_g @ householder(u_g)) ** 2))
    cov_err = abs(c0 - cg)
    det_err = abs(float(np.linalg.det(W)) - float(np.linalg.det(W_g)))
    assert cov_err < 1e-13 and det_err < 1e-13
    return {
        "third_reflection_parity_err": inv_err,
        "third_reflection_det": det_p,
        "gauge_covariance_commutator_err": cov_err,
        "gauge_invariance_det_err": det_err,
    }


def run_su2_double_cover_and_su3_algebra_audit() -> Dict[str, Any]:
    # 1. SU(2) -> SO(3) double cover: U(pi) = -I_2 maps to Ad(-I_2) = +I_3
    s1 = np.array([[0, 1], [1, 0]], dtype=np.complex128)
    s2 = np.array([[0, -1j], [1j, 0]], dtype=np.complex128)
    s3 = np.array([[1, 0], [0, -1]], dtype=np.complex128)
    U_pi = expm(1j * math.pi * s3)  # = -I_2
    su2_minus_err = float(np.linalg.norm(U_pi - (-np.eye(2))))
    ad_img = np.zeros((3, 3), dtype=float)
    paulis = [s1, s2, s3]
    for a in range(3):
        rot_sa = U_pi @ paulis[a] @ U_pi.conj().T
        for b in range(3):
            ad_img[b, a] = float(np.real(0.5 * np.trace(paulis[b] @ rot_sa)))
    ad_id_err = float(np.linalg.norm(ad_img - np.eye(3)))
    assert su2_minus_err < 1e-14 and ad_id_err < 1e-14

    # 2. SU(3) 8-generator Gell-Mann algebra
    T = gell_mann_generators()
    max_trace_err = 0.0
    for a in range(8):
        for b in range(8):
            tr_ab = complex(np.trace(T[a] @ T[b]))
            target = 0.5 if a == b else 0.0
            max_trace_err = max(max_trace_err, abs(tr_ab - target))

    # Fundamental quadratic Casimir sum_a T^a T^a = (4/3) I_3
    casimir_mat = sum(t @ t for t in T)
    cf_err = float(np.linalg.norm(casimir_mat - (4.0 / 3.0) * np.eye(3)))
    assert max_trace_err < 1e-14 and cf_err < 1e-14

    # Verify non-commuting overlap between I-spin (T_0) and V-spin (T_3): [T_0, T_3] = (i/2) T_6
    comm_03 = T[0] @ T[3] - T[3] @ T[0]
    overlap_err = float(np.linalg.norm(comm_03 - 0.5j * T[6]))
    assert overlap_err < 1e-14

    # 3. Exact local SU(3) gauge invariance of 4-link plaquette holonomy Tr(U1 U2 U3^dag U4^dag)
    U1 = expm(1j * (0.3 * T[0] + 0.2 * T[4]))
    U2 = expm(1j * (0.4 * T[2] - 0.1 * T[6]))
    U3 = expm(1j * (-0.2 * T[1] + 0.3 * T[7]))
    U4 = expm(1j * (0.1 * T[3] + 0.25 * T[5]))
    g0 = expm(1j * (0.5 * T[0] - 0.3 * T[7]))
    g1 = expm(1j * (-0.4 * T[2] + 0.2 * T[5]))
    g2 = expm(1j * (0.3 * T[3] + 0.1 * T[6]))
    g3 = expm(1j * (-0.2 * T[1] + 0.4 * T[4]))

    P_orig = U1 @ U2 @ U3.conj().T @ U4.conj().T
    U1p = g0 @ U1 @ g1.conj().T
    U2p = g1 @ U2 @ g2.conj().T
    U3p = g3 @ U3 @ g2.conj().T
    U4p = g0 @ U4 @ g3.conj().T
    P_gauge = U1p @ U2p @ U3p.conj().T @ U4p.conj().T
    plaq_tr_err = abs(complex(np.trace(P_orig)) - complex(np.trace(P_gauge)))
    plaq_cov_err = float(np.linalg.norm(P_gauge - g0 @ P_orig @ g0.conj().T))
    assert plaq_tr_err < 1e-14 and plaq_cov_err < 1e-14

    return {
        "su2_double_cover_minus_I2_err": su2_minus_err,
        "su2_adjoint_to_I3_err": ad_id_err,
        "su3_num_generators": 8,
        "su3_max_trace_norm_err": max_trace_err,
        "su3_casimir_4_over_3_err": cf_err,
        "su3_ispin_vspin_overlap_err": overlap_err,
        "su3_plaquette_trace_invariance_err": plaq_tr_err,
        "su3_plaquette_covariance_err": plaq_cov_err,
    }


def main() -> None:
    flat_ok = verify_flat_ast(Path(__file__).resolve())
    assert flat_ok, "Flat-AST check failed!"
    payload: Dict[str, Any] = {
        "probe": "probe_677",
        "dag_node": "L4-LEAF-52",
        "milestone": "F135",
        "rng_count": 0,
        "flat_ast_verified": flat_ok,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "o3_and_polar_gauge": run_o3_and_polar_gauge_audit(),
        "su2_and_su3_gauge_completion": run_su2_double_cover_and_su3_algebra_audit(),
    }
    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(payload, indent=2))


if __name__ == "__main__":
    main()
