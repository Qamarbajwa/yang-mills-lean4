"""
0-RNG Deterministic Probe 679 (DAG L4-LEAF-54 -> Milestone F137):
3-Gauge-Sphere Mixed-Boundary -> Exact Flat 4x4 Minkowski Matrix & Updated O(3, 1) Reflection Matrix:
  1. 3D Sphere Obstruction: 3 coupled gauge spheres with twisted mixed boundaries (U_tri != I_3)
     have strictly positive 3D sphere obstruction (> 0 for phi > 0).
  2. Exact Euler-Axis Rank-1 Collapse: lam_2 == lam_3 == c_flat (gap <= 2.22e-15), yielding
     Q_3D = c_flat * I_3 - b_4 b_4^T.
  3. Exact Flat 4x4 Schur Matrix M_4 = [[c_flat I_3, b_4], [b_4^T, 1]] and Linear 4D Flat
     Minkowski Embedding J_4^T eta_4 J_4 == Q_3D (eta_4 = diag(+1, +1, +1, -1)).
  4. Updated 4D Minkowski Reflection H_v^(eta) = I_4 - (2 / (v^T eta_4 v)) v v^T eta_4 in O(3, 1):
     H_{e_4}^(eta) == Theta_OS3, Hyperbolic Cayley-Rodrigues Lorentz boost (1 - eps^2 causal pole),
     exact readout ||[H_{e_4}^(eta), M_4]||_F^2 == 8 ||b_4||_2^2 == 8(c_flat - lam_1),
     and exact O(3, 1) invariance of Q_3D.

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

REPORT_PATH = (
    Path(__file__).resolve().parents[1]
    / "reports"
    / "probe_679_three_sphere_flat_4d_minkowski_and_o31_reflection.json"
)
ETA4 = np.diag([1.0, 1.0, 1.0, -1.0])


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


def rot_axis(angle: float, axis: np.ndarray) -> np.ndarray:
    axis = axis / np.linalg.norm(axis)
    kx, ky, kz = axis
    k = np.array([[0.0, -kz, ky], [kz, 0.0, -kx], [-ky, kx, 0.0]], dtype=np.float64)
    return np.eye(3) + math.sin(angle) * k + (1.0 - math.cos(angle)) * (k @ k)


def minkowski_reflection(v: np.ndarray) -> np.ndarray:
    denom = float(v @ ETA4 @ v)
    return np.eye(4, dtype=np.float64) - (2.0 / denom) * np.outer(v, ETA4 @ v)


def build_3_sphere_m4(phi: float) -> Dict[str, Any]:
    h0 = 3.5 * np.eye(3)
    k_mix = 0.55
    u12 = rot_axis(0.40 * phi, np.array([1.0, 0.0, 0.0]))
    u23 = rot_axis(0.65 * phi, np.array([0.0, 1.0, 0.0]))
    u31 = rot_axis(0.85 * phi, np.array([0.0, 0.0, 1.0]))

    h9 = np.zeros((9, 9), dtype=np.float64)
    h9[0:3, 0:3] = h0
    h9[3:6, 3:6] = h0
    h9[6:9, 6:9] = h0
    h9[0:3, 3:6] = -k_mix * u12
    h9[3:6, 0:3] = -k_mix * u12.T
    h9[3:6, 6:9] = -k_mix * u23
    h9[6:9, 3:6] = -k_mix * u23.T
    h9[6:9, 0:3] = -k_mix * u31
    h9[0:3, 6:9] = -k_mix * u31.T

    b1_23 = h9[0:3, 3:9]
    h23 = h9[3:9, 3:9]
    q_raw = h0 - b1_23 @ np.linalg.solve(h23, b1_23.T)
    q_3d = 0.5 * (q_raw + q_raw.T)

    q_vals, q_vecs = np.linalg.eigh(q_3d)
    c_flat = float(q_vals[2])
    c_mean = float(np.trace(q_3d) / 3.0)
    obstruction = float(np.linalg.norm(q_3d - c_mean * np.eye(3), "fro"))
    gap_32 = float(q_vals[2] - q_vals[1])

    b4 = math.sqrt(max(c_flat - float(q_vals[0]), 0.0)) * q_vecs[:, 0]
    m4 = np.block([[c_flat * np.eye(3), b4[:, None]], [b4[None, :], np.array([[1.0]])]])
    j4 = np.vstack([math.sqrt(c_flat) * np.eye(3), b4[None, :]])

    m4_schur_err = float(np.linalg.norm(q_3d - (m4[:3, :3] - np.outer(b4, b4)), "fro"))
    mink_lin_err = float(np.linalg.norm(j4.T @ ETA4 @ j4 - q_3d, "fro"))
    return {
        "phi": phi,
        "q_3d": q_3d,
        "c_flat": c_flat,
        "lam_1": float(q_vals[0]),
        "gap_32": gap_32,
        "obstruction": obstruction,
        "b4": b4,
        "m4": m4,
        "j4": j4,
        "m4_schur_err": m4_schur_err,
        "mink_lin_err": mink_lin_err,
    }


def main() -> None:
    script_path = Path(__file__).resolve()
    assert verify_flat_ast(script_path), "Flat-AST / 0-RNG check failed"

    v_time = np.array([0.0, 0.0, 0.0, 1.0], dtype=np.float64)
    v_tilted = np.array([0.3, 0.0, 0.0, 1.0], dtype=np.float64)
    h_e4 = minkowski_reflection(v_time)
    h_tilt = minkowski_reflection(v_tilted)

    os3_err = float(np.linalg.norm(h_e4 - ETA4, "fro"))
    o31_tilt_err = float(np.linalg.norm(h_tilt.T @ ETA4 @ h_tilt - ETA4, "fro"))
    assert os3_err < 1e-15 and o31_tilt_err < 1e-14

    n_hat = np.array([1.0, 0.0, 0.0, 0.0], dtype=np.float64)
    k_gen = np.outer(n_hat, v_time) + np.outer(v_time, n_hat)
    max_boost_err = 0.0
    for eps in [0.1, 0.3, 0.6, 0.9]:
        b_pair = minkowski_reflection(v_time + eps * n_hat) @ h_e4
        b_exact = (
            np.eye(4)
            + (2.0 * eps / (1.0 - eps * eps)) * k_gen
            + (2.0 * eps * eps / (1.0 - eps * eps)) * (k_gen @ k_gen)
        )
        max_boost_err = max(max_boost_err, float(np.linalg.norm(b_pair - b_exact, "fro")))
    assert max_boost_err < 1e-13

    rows: List[Dict[str, Any]] = []
    max_gap_32 = 0.0
    max_m4_err = 0.0
    max_mink_err = 0.0
    max_readout_err = 0.0
    max_o31_inv_err = 0.0

    for phi in [0.0, 0.6, 1.2, math.pi / 2.0, 2.2, math.pi]:
        d = build_3_sphere_m4(phi)
        lhs = float(np.linalg.norm(h_e4 @ d["m4"] - d["m4"] @ h_e4, "fro") ** 2)
        rhs = 8.0 * (d["c_flat"] - d["lam_1"])
        r_err = abs(lhs - rhs)
        j4_ref = h_tilt @ d["j4"]
        inv_err = float(np.linalg.norm(j4_ref.T @ ETA4 @ j4_ref - d["q_3d"], "fro"))

        max_gap_32 = max(max_gap_32, d["gap_32"])
        max_m4_err = max(max_m4_err, d["m4_schur_err"])
        max_mink_err = max(max_mink_err, d["mink_lin_err"])
        max_readout_err = max(max_readout_err, r_err)
        max_o31_inv_err = max(max_o31_inv_err, inv_err)

        rows.append(
            {
                "phi": phi,
                "obstruction": d["obstruction"],
                "gap_32": d["gap_32"],
                "m4_schur_err": d["m4_schur_err"],
                "mink_lin_err": d["mink_lin_err"],
                "comm_m4_sq": lhs,
                "readout_err": r_err,
                "o31_inv_err": inv_err,
            }
        )

    assert max_gap_32 < 1e-14
    assert max_m4_err < 1e-13
    assert max_mink_err < 1e-13
    assert max_readout_err < 1e-13
    assert max_o31_inv_err < 1e-13

    payload: Dict[str, Any] = {
        "probe_id": "probe_679",
        "dag_leaf": "L4-LEAF-54",
        "milestone": "F137",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "os3_timelike_mirror_err": os3_err,
        "o31_tilted_mirror_err": o31_tilt_err,
        "max_hyperbolic_cayley_boost_err": max_boost_err,
        "max_euler_gap_32": max_gap_32,
        "max_m4_schur_err": max_m4_err,
        "max_mink_lin_err": max_mink_err,
        "max_readout_err": max_readout_err,
        "max_o31_inv_err": max_o31_inv_err,
        "rows": rows,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"PROBE_679_PASS sha256={payload['sha256'][:16]} gap32={max_gap_32:.2e} "
        f"m4_err={max_m4_err:.2e} boost_err={max_boost_err:.2e} readout_err={max_readout_err:.2e}"
    )


if __name__ == "__main__":
    main()
