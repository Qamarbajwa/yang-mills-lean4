"""
0-RNG Deterministic Probe 687 (DAG L4-LEAF-62 -> Milestone F145):
4D Sphere Boundary S^3 ~= SU(2), Wick Rotation w <-> i*t to Minkowski Null Cone X_2,
and Nested S^2 Latitude Slices + Qubit Bloch Purity:
  1. S^3 = SU(2) determinant identity: U = [[w+iz, y+ix], [-y+ix, w-iz]] satisfies
     U^dagger U == I_2 and det(U) == w^2 + x^2 + y^2 + z^2 == 1.
  2. Wick rotation w = i*t maps Euclidean metric w^2 + x^2 + y^2 + z^2 to
     -(t^2 - x^2 - y^2 - z^2), bridging S^3 to det(X_2) = t^2 - x^2 - y^2 - z^2.
  3. Nested S^2 latitude slices of S^3: w in {-1, -0.5, 0, 0.5, 1} give S^2 radius
     r_S2 = sqrt(1 - w^2), collapsing to single points at poles w = +-1 and max radius 1 at w = 0.
  4. Qubit Bloch density matrix rho = (1/2)*(I_2 + x*sigma_x + y*sigma_y + z*sigma_z):
     Tr(rho) == 1, Tr(rho^2) == (1 + r^2)/2, pure (1.0) on outer bark r=1, maximally mixed (0.5) at pith r=0.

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
    / "probe_687_s3_su2_boundary_and_wick_null_cone.json"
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


def make_su2(w: float, x: float, y: float, z: float) -> np.ndarray:
    return np.array([[w + 1j * z, y + 1j * x], [-y + 1j * x, w - 1j * z]], dtype=np.complex128)


def make_bloch_rho(x: float, y: float, z: float) -> np.ndarray:
    return 0.5 * np.array([[1.0 + z, x - 1j * y], [x + 1j * y, 1.0 - z]], dtype=np.complex128)


def main() -> None:
    script_path = Path(__file__).resolve()
    assert verify_flat_ast(script_path), "Flat-AST / 0-RNG check failed"

    i2 = np.eye(2, dtype=np.complex128)
    s3_rows: List[Dict[str, Any]] = []
    max_unitarity_err = 0.0
    max_det_err = 0.0
    max_wick_err = 0.0
    max_purity_err = 0.0

    # 1 & 3. S^3 = SU(2) nested S^2 slices from South pole w=-1 to North pole w=+1
    for w_val in [-1.0, -0.5, 0.0, 0.5, 1.0]:
        r_s2 = math.sqrt(max(0.0, 1.0 - w_val * w_val))
        # Deterministic point on that S^2 slice
        x_val = r_s2 * 0.6
        y_val = r_s2 * 0.8
        z_val = 0.0
        u_mat = make_su2(w_val, x_val, y_val, z_val)
        unit_err = float(np.linalg.norm(u_mat.conj().T @ u_mat - i2, "fro"))
        det_err = abs(complex(np.linalg.det(u_mat)) - 1.0)
        max_unitarity_err = max(max_unitarity_err, unit_err)
        max_det_err = max(max_det_err, det_err)
        s3_rows.append(
            {
                "w": w_val,
                "r_s2": r_s2,
                "unitarity_err": unit_err,
                "det_err": det_err,
            }
        )

    # 2. Wick rotation w = i*t check
    for t_val, x_val, y_val, z_val in [(1.0, 0.6, 0.8, 0.0), (2.0, 1.0, 1.0, math.sqrt(2.0)), (1.5, 0.5, 0.5, 0.5)]:
        w_c = 1j * t_val
        euclid_wick = w_c * w_c + x_val * x_val + y_val * y_val + z_val * z_val
        neg_mink = -(t_val * t_val - x_val * x_val - y_val * y_val - z_val * z_val)
        max_wick_err = max(max_wick_err, abs(euclid_wick - neg_mink))

    # 4. Bloch purity from pith (r=0) to outer bark (r=1)
    bloch_rows: List[Dict[str, Any]] = []
    for r_val in [0.0, 0.25, 0.5, 0.75, 1.0]:
        rho = make_bloch_rho(r_val * 0.6, r_val * 0.8, 0.0)
        tr_rho = float(np.trace(rho).real)
        purity = float(np.trace(rho @ rho).real)
        expected = 0.5 * (1.0 + r_val * r_val)
        p_err = abs(purity - expected) + abs(tr_rho - 1.0)
        max_purity_err = max(max_purity_err, p_err)
        bloch_rows.append(
            {
                "r": r_val,
                "tr_rho": tr_rho,
                "purity": purity,
                "expected_purity": expected,
            }
        )

    assert max_unitarity_err < 1e-15
    assert max_det_err < 1e-15
    assert max_wick_err < 1e-15
    assert max_purity_err < 1e-15
    assert s3_rows[0]["r_s2"] == 0.0 and s3_rows[2]["r_s2"] == 1.0 and s3_rows[4]["r_s2"] == 0.0
    assert abs(bloch_rows[0]["purity"] - 0.5) < 1e-15 and abs(bloch_rows[-1]["purity"] - 1.0) < 1e-15

    payload: Dict[str, Any] = {
        "probe_id": "probe_687",
        "dag_leaf": "L4-LEAF-62",
        "milestone": "F145",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "max_su2_unitarity_err": max_unitarity_err,
        "max_su2_det_err": max_det_err,
        "max_wick_rotation_err": max_wick_err,
        "max_bloch_purity_err": max_purity_err,
        "pith_purity": bloch_rows[0]["purity"],
        "bark_purity": bloch_rows[-1]["purity"],
        "s3_rows": s3_rows,
        "bloch_rows": bloch_rows,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"PROBE_687_PASS sha256={payload['sha256'][:16]} "
        f"su2_err={max_unitarity_err:.2e} wick_err={max_wick_err:.2e} "
        f"purity_err={max_purity_err:.2e} bark_purity={bloch_rows[-1]['purity']:.4f}"
    )


if __name__ == "__main__":
    main()
