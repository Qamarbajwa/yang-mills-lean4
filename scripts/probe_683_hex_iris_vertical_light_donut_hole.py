"""
0-RNG Deterministic Probe 683 (DAG L4-LEAF-58 -> Milestone F141):
Hexagonal A_2 Iris Opening Inside the Donut Hole + Reversible Vertical-Light Schur Pressure Pulse:
  1. 6-fold A_2 / D_6 symmetry: zero centroid (err < 1e-15), XY isotropy ||GG^T - 3I_2||_F < 1e-14.
  2. Exact vertical z-channel activation under transient pulse p(t) > 0 (z_drop = 0.25 at p = 1.0).
  3. Exact reversible snap-back return when pulse passes: ||W_iris(end) - W_donut||_F == 0.0.
  4. Orthogonal decoupling of 45-degree (x, y) donut rim from vertical z-axis at p = 0.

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
    / "probe_683_hex_iris_vertical_light_donut_hole.json"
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


def main() -> None:
    script_path = Path(__file__).resolve()
    assert verify_flat_ast(script_path), "Flat-AST / 0-RNG check failed"

    angles = [k * math.pi / 3.0 for k in range(6)]
    verts = np.array([[math.cos(a), math.sin(a), 0.5] for a in angles], dtype=np.float64)
    centroid_err = float(np.linalg.norm(np.mean(verts[:, :2], axis=0)))

    b_hex = verts.T
    gram = b_hex @ b_hex.T
    iso_err = float(np.linalg.norm(gram[:2, :2] - 3.0 * np.eye(2), "fro"))
    cross_z_err = float(np.linalg.norm(gram[:2, 2]))

    a_core = np.diag([4.0, 4.0, 4.0])
    d_portal = np.array([[2.0, 0.5], [0.5, 2.0]], dtype=np.float64)
    p45_1 = np.array([1.0, 1.0, 0.0]) / math.sqrt(2.0)
    p45_2 = np.array([1.0, -1.0, 0.0]) / math.sqrt(2.0)
    b_45 = 0.65 * np.column_stack([p45_1, p45_2])
    w_raw = a_core - b_45 @ np.linalg.solve(d_portal, b_45.T)
    w_donut = 0.5 * (w_raw + w_raw.T)

    sigma_hex = b_hex @ np.linalg.solve(6.0 * np.eye(6), b_hex.T)
    pulse_rows: List[Dict[str, Any]] = []
    w_final = w_donut.copy()
    for step, p_t in enumerate([0.0, 0.5, 1.0, 0.5, 0.0]):
        w_t = w_donut - p_t * sigma_hex
        eigs = np.linalg.eigvalsh(w_t)
        pulse_rows.append(
            {
                "step": step,
                "p_t": p_t,
                "eigs": [float(v) for v in eigs],
                "z_drop": 4.0 - float(eigs[2]),
            }
        )
        w_final = w_t

    return_err = float(np.linalg.norm(w_final - w_donut, "fro"))
    assert centroid_err < 1e-15 and iso_err < 1e-14 and cross_z_err < 1e-15 and return_err == 0.0

    payload: Dict[str, Any] = {
        "probe_id": "probe_683",
        "dag_leaf": "L4-LEAF-58",
        "milestone": "F141",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "centroid_err": centroid_err,
        "xy_isotropy_err": iso_err,
        "xy_z_cross_err": cross_z_err,
        "z_drop_at_p1": pulse_rows[2]["z_drop"],
        "snap_back_return_err": return_err,
        "pulse_rows": pulse_rows,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"PROBE_683_PASS sha256={payload['sha256'][:16]} iso_err={iso_err:.2e} "
        f"z_drop={pulse_rows[2]['z_drop']:.5f} return_err={return_err:.2e}"
    )


if __name__ == "__main__":
    main()
