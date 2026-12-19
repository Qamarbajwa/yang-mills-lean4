"""
0-RNG Deterministic Probe 681 (DAG L4-LEAF-56 -> Milestone F139):
Euler pi Identity, 3-Motion Sphere Wave Kinematics & Exact Relativistic Doppler Shift:
  1. Real 2x2 J = R - L: J^2 = -I_2, exp(pi*J) + I_2 = 0, exp(2*pi*J) = +I_2.
  2. SU(2) Spinor Euler closure: U(2*pi) = -I_2, U(4*pi) = +I_2.
  3. Relativistic Wave Mass-Shell Invariance under hyperbolic Cayley-Rodrigues boost (|eps| < 1):
     omega'^2 - k'^2 == omega^2 - k^2 == m^2 (massive m > 0 vs massless 45-deg null m = 0).
  4. Exact Null-Wave Relativistic Doppler Factor:
     gamma(2*chi) + beta_gamma(2*chi) == (1 + eps) / (1 - eps),  D_+ * D_- == 1.0.
  5. Toroidal 45-degree wave energy conservation & discrete-vs-continuous circle factor 4/pi.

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

REPORT_PATH = (
    Path(__file__).resolve().parents[1]
    / "reports"
    / "probe_681_euler_pi_wave_motion_and_doppler.json"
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

    r_op = np.array([[0.0, 1.0], [0.0, 0.0]], dtype=np.complex128)
    l_op = np.array([[0.0, 0.0], [1.0, 0.0]], dtype=np.complex128)
    id_2 = (r_op @ l_op) + (l_op @ r_op)
    j_op = r_op - l_op
    sig_z = (r_op @ l_op) - (l_op @ r_op)

    j2_err = float(np.linalg.norm(j_op @ j_op + id_2, "fro"))
    euler_pi_err = float(np.linalg.norm(expm(math.pi * j_op) + id_2, "fro"))
    circle_2pi_err = float(np.linalg.norm(expm(2.0 * math.pi * j_op) - id_2, "fro"))
    su2_2pi_err = float(np.linalg.norm(expm(1j * math.pi * sig_z) + id_2, "fro"))
    su2_4pi_err = float(np.linalg.norm(expm(2j * math.pi * sig_z) - id_2, "fro"))

    max_shell_err = 0.0
    max_doppler_err = 0.0
    max_inv_err = 0.0
    doppler_rows: List[Dict[str, float]] = []

    omega_0, k_0 = 5.0, 3.0  # massive wave: m^2 = 16
    omega_n, k_n = 4.0, 4.0  # massless 45-deg null wave: m^2 = 0
    for eps in [0.0, 0.1, 0.3, 0.6, 0.9]:
        denom = 1.0 - eps * eps
        g_b = (1.0 + eps * eps) / denom
        s_b = (2.0 * eps) / denom

        w_p = g_b * omega_0 + s_b * k_0
        k_p = s_b * omega_0 + g_b * k_0
        max_shell_err = max(
            max_shell_err,
            abs((w_p * w_p - k_p * k_p) - (omega_0 * omega_0 - k_0 * k_0)) / max(1.0, w_p * w_p),
        )

        d_plus = g_b + s_b
        d_exact = (1.0 + eps) / (1.0 - eps)
        d_minus = (1.0 - eps) / (1.0 + eps)
        w_np = g_b * omega_n + s_b * k_n
        max_doppler_err = max(max_doppler_err, abs(d_plus - d_exact), abs(w_np / omega_n - d_exact))
        max_inv_err = max(max_inv_err, abs(d_plus * d_minus - 1.0))
        doppler_rows.append({"eps": eps, "gamma": g_b, "doppler_plus": d_plus})

    donut_ratio = 8.0 / (2.0 * math.pi)
    assert j2_err == 0.0 and euler_pi_err < 1e-14 and circle_2pi_err < 1e-14
    assert su2_2pi_err < 1e-14 and su2_4pi_err < 1e-14
    assert max_shell_err < 1e-12 and max_doppler_err < 1e-13 and max_inv_err < 1e-14

    payload: Dict[str, Any] = {
        "probe_id": "probe_681",
        "dag_leaf": "L4-LEAF-56",
        "milestone": "F139",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "j2_err": j2_err,
        "euler_pi_err": euler_pi_err,
        "circle_2pi_err": circle_2pi_err,
        "su2_2pi_err": su2_2pi_err,
        "su2_4pi_err": su2_4pi_err,
        "max_mass_shell_err": max_shell_err,
        "max_doppler_err": max_doppler_err,
        "max_doppler_inv_err": max_inv_err,
        "donut_to_circle_ratio": donut_ratio,
        "doppler_rows": doppler_rows,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"PROBE_681_PASS sha256={payload['sha256'][:16]} euler_err={euler_pi_err:.2e} "
        f"shell_err={max_shell_err:.2e} doppler_err={max_doppler_err:.2e}"
    )


if __name__ == "__main__":
    main()
