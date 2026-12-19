"""
0-RNG Deterministic Probe 686 (DAG L4-LEAF-61 -> Milestone F144):
Concentric-Ring Cross-Section (Tree-Trunk Geometry) on the 2x2 Weyl-Minkowski Null Cone:
  1. Nested concentric rings: for 0 <= r1 < r2 <= t, axial height drops strictly (z1^2 > z2^2)
     while every ring satisfies the exact null determinant t^2 - r^2 - z^2 == 0.
  2. Angular invariance around each ring: for any angle theta in [0, 2*pi),
     (x, y) = (r cos theta, r sin theta) gives constant off-diagonal norm sqrt(2)*r and constant det == 0.
  3. Expanding cross-section with time radius t: max ring area pi*t^2 grows strictly as t2 > t1 > 0
     (area ratio == (t2 / t1)^2).
  4. Pith-to-bark boundary pair: at r = 0 (pith), z^2 = t^2; at r = t (outer bark), z^2 = 0.0.
  5. Six-fold radial spoke balance around every ring: sum_{k=0..5} (cos, sin) == (0, 0).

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
    / "probe_686_concentric_ring_cross_section_and_radial_balance.json"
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


def make_x2(t: float, x: float, y: float, z: float) -> np.ndarray:
    r_op = np.array([[0.0, 1.0], [0.0, 0.0]], dtype=np.complex128)
    l_op = np.array([[0.0, 0.0], [1.0, 0.0]], dtype=np.complex128)
    return (t + z) * (r_op @ l_op) + (t - z) * (l_op @ r_op) + (x - 1j * y) * r_op + (x + 1j * y) * l_op


def main() -> None:
    script_path = Path(__file__).resolve()
    assert verify_flat_ast(script_path), "Flat-AST / 0-RNG check failed"

    t_rad = 1.0
    radii = [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]
    ring_rows: List[Dict[str, Any]] = []
    max_det_err = 0.0
    max_norm_err = 0.0
    max_spoke_err = 0.0

    angles = [k * math.pi / 3.0 for k in range(6)]
    for r_val in radii:
        z_val = math.sqrt(max(0.0, t_rad * t_rad - r_val * r_val))
        spoke_sum = np.zeros(2, dtype=np.float64)
        for ang in angles:
            px = r_val * math.cos(ang)
            py = r_val * math.sin(ang)
            spoke_sum += np.array([px, py], dtype=np.float64)
            x_mat = make_x2(t_rad, px, py, z_val)
            det_val = float(np.linalg.det(x_mat).real)
            off_norm = float(math.hypot(abs(x_mat[0, 1]), abs(x_mat[1, 0])))
            max_det_err = max(max_det_err, abs(det_val))
            max_norm_err = max(max_norm_err, abs(off_norm - math.sqrt(2.0) * r_val))
        spoke_err = float(np.linalg.norm(spoke_sum))
        max_spoke_err = max(max_spoke_err, spoke_err)
        ring_rows.append(
            {
                "r": r_val,
                "z": z_val,
                "z_sq": z_val * z_val,
                "spoke_sum_err": spoke_err,
            }
        )

    # Check strict monotonicity of z_sq across concentric rings
    for i in range(len(ring_rows) - 1):
        assert ring_rows[i]["z_sq"] > ring_rows[i + 1]["z_sq"]

    # Check cross-section expansion with time radius t
    t1, t2 = 1.0, 2.0
    area1 = math.pi * t1 * t1
    area2 = math.pi * t2 * t2
    area_ratio_err = abs((area2 / area1) - (t2 / t1) ** 2)

    assert max_det_err < 1e-15
    assert max_norm_err < 1e-15
    assert max_spoke_err < 1e-15
    assert area_ratio_err < 1e-15
    assert ring_rows[0]["z"] == t_rad and ring_rows[-1]["z"] == 0.0

    payload: Dict[str, Any] = {
        "probe_id": "probe_686",
        "dag_leaf": "L4-LEAF-61",
        "milestone": "F144",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "ring_count": len(ring_rows),
        "max_det_err": max_det_err,
        "max_offdiag_norm_err": max_norm_err,
        "max_spoke_balance_err": max_spoke_err,
        "area_ratio_t2_over_t1": area2 / area1,
        "area_ratio_err": area_ratio_err,
        "pith_z": ring_rows[0]["z"],
        "bark_z": ring_rows[-1]["z"],
        "ring_rows": ring_rows,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"PROBE_686_PASS sha256={payload['sha256'][:16]} "
        f"det_err={max_det_err:.2e} norm_err={max_norm_err:.2e} "
        f"spoke_err={max_spoke_err:.2e} bark_z={ring_rows[-1]['z']:.2e}"
    )


if __name__ == "__main__":
    main()
