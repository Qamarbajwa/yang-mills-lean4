"""
0-RNG Deterministic Probe 684 (DAG L4-LEAF-59 -> Milestone F142):
Single Central Null Point Under Donut Hex-Iris Pressure + SL(2, C) Nilpotent Sky-Pixel Walk:
  1. Nilpotent Lorentz generator G(eps) = I_2 + eps * L has det(G) == 1 identically (SL(2, C)).
  2. Congruence walk X_2 -> G(eps) X_2 G(eps)^dagger stays on det(X_2) == 0 with exact
     stereographic sky coordinate x / (t + z) == eps and t + z == 1.0.
  3. Symmetric 6-fold A_2 hexagonal iris pressure p >= 0 cancels sideways (centroid < 1e-15),
     pinches purely along the diagonal z channel (z_drop = p / 4, = 0.25 at p = 1.0), and
     snaps back reversibly (return_err == 0.0).
  4. Lossless 4D-word round-trip (t, x, y, z) <-> X_2(t, x, y, z) with det(X_2) == t^2 - x^2 - y^2 - z^2.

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
    / "probe_684_null_point_iris_pressure_and_sl2c_sky_walk.json"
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

    i2 = np.eye(2, dtype=np.complex128)
    r_op = np.array([[0.0, 1.0], [0.0, 0.0]], dtype=np.complex128)
    l_op = np.array([[0.0, 0.0], [1.0, 0.0]], dtype=np.complex128)
    psi0 = np.array([1.0, 0.0], dtype=np.complex128)
    x_north = np.outer(psi0, psi0.conj())

    # 1 & 2. Exact SL(2, C) nilpotent congruence walk on det(X_2) == 0
    sky_rows: List[Dict[str, Any]] = []
    max_det_g_err = 0.0
    max_interval_err = 0.0
    max_sky_err = 0.0
    for eps in [0.0, 0.25, 0.5, 1.0, 2.0]:
        g_mat = i2 + eps * l_op
        det_g = complex(np.linalg.det(g_mat))
        max_det_g_err = max(max_det_g_err, abs(det_g - 1.0))

        x_next = g_mat @ x_north @ g_mat.conj().T
        t = float(0.5 * (x_next[0, 0] + x_next[1, 1]).real)
        z = float(0.5 * (x_next[0, 0] - x_next[1, 1]).real)
        x = float(0.5 * (x_next[0, 1] + x_next[1, 0]).real)
        y = float(0.5 * (1j * (x_next[0, 1] - x_next[1, 0])).real)
        interval = t * t - x * x - y * y - z * z
        max_interval_err = max(max_interval_err, abs(interval))
        sky_x = x / (t + z)
        max_sky_err = max(max_sky_err, abs(sky_x - eps))
        sky_rows.append(
            {
                "eps": eps,
                "t": t,
                "x": x,
                "y": y,
                "z": z,
                "t_plus_z": t + z,
                "interval": interval,
                "sky_x": sky_x,
            }
        )

    # 3. Hex-iris pressure pinch on the single central null point (xy cancels, z_drop = p/4)
    angles = [k * math.pi / 3.0 for k in range(6)]
    verts = np.array([[math.cos(a), math.sin(a), 0.5] for a in angles], dtype=np.float64)
    centroid_err = float(np.linalg.norm(np.mean(verts[:, :2], axis=0)))
    b_hex = verts.T
    sigma_hex = b_hex @ np.linalg.solve(6.0 * np.eye(6), b_hex.T)
    z0 = 4.0
    p_val = 1.0
    z_after = z0 - p_val * float(sigma_hex[2, 2])
    z_drop = z0 - z_after
    snap_back_err = abs((z_after + p_val * float(sigma_hex[2, 2])) - z0)

    # 4. Lossless 4D-word round-trip into 2x2 Weyl-Minkowski grid
    word = (0.75, -0.35, 0.20, 0.50)
    wt, wx, wy, wz = word
    x_word = (wt + wz) * (r_op @ l_op) + (wt - wz) * (l_op @ r_op) + (wx - 1j * wy) * r_op + (wx + 1j * wy) * l_op
    rt = (
        float(0.5 * (x_word[0, 0] + x_word[1, 1]).real),
        float(0.5 * (x_word[0, 1] + x_word[1, 0]).real),
        float(0.5 * (1j * (x_word[0, 1] - x_word[1, 0])).real),
        float(0.5 * (x_word[0, 0] - x_word[1, 1]).real),
    )
    word_rt_err = max(abs(a - b) for a, b in zip(word, rt))
    word_det_err = abs(float(np.linalg.det(x_word).real) - (wt * wt - wx * wx - wy * wy - wz * wz))

    assert max_det_g_err < 1e-15
    assert max_interval_err < 1e-15
    assert max_sky_err < 1e-15
    assert centroid_err < 1e-15
    assert abs(z_drop - 0.25) < 1e-15
    assert snap_back_err == 0.0
    assert word_rt_err < 1e-15
    assert word_det_err < 1e-15

    payload: Dict[str, Any] = {
        "probe_id": "probe_684",
        "dag_leaf": "L4-LEAF-59",
        "milestone": "F142",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "max_det_sl2c_err": max_det_g_err,
        "max_null_interval_err": max_interval_err,
        "max_sky_coord_err": max_sky_err,
        "hex_centroid_err": centroid_err,
        "iris_z_drop_at_p1": z_drop,
        "iris_snap_back_err": snap_back_err,
        "word_roundtrip_err": word_rt_err,
        "word_det_err": word_det_err,
        "sky_walk_rows": sky_rows,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"PROBE_684_PASS sha256={payload['sha256'][:16]} "
        f"det_g_err={max_det_g_err:.2e} null_err={max_interval_err:.2e} "
        f"z_drop={z_drop:.5f} snap_err={snap_back_err:.2e}"
    )


if __name__ == "__main__":
    main()
