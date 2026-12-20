"""0-RNG Probe 688 (DAG L4-LEAF-64 -> Milestone F147, Tier A-Bridge):
Wigner Little Group 4x4 Null-Hinged Mirror Translation + 2D-vs-4D Link-Face Wall:
  1. k = (1, 0, 0, 1)^T (k^T eta k == 0), e_1 = (0, 1, 0, 0)^T (e_1^T eta k == 0).
  2. v = e_1 + (alpha/2) k satisfies v^T eta v == 1.0 identically (no horizon blowup!).
  3. T(alpha) = H_v H_{e_1} == I_4 + alpha N + (alpha^2/2) N^2 with N^3 == 0.
  4. Integer jump law T(alpha)^n == T(n*alpha) for n=0..10: pins k, shifts e_1 -> e_1 + n*alpha*k,
     and jumps k_bar -> k_bar + 2*n*alpha*e_1 + (n*alpha)^2*k.
  5. Exact 2D vs 4D link-face count 2*(D-1): 2 (exact Migdal-Witten closure) vs 6 (4D wall).

Author: Qamar Munawer
Date: 2026-12-20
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
    / "probe_688_null_hinged_mirror_and_2d_closure.json"
)


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    for node in ast.walk(tree):
        if isinstance(node, ast.Import) and any(a.name.split(".")[0] in {"random", "secrets"} for a in node.names):
            return False
    return True


def eta_mirror(v: np.ndarray, eta: np.ndarray) -> np.ndarray:
    denom = float(v @ eta @ v)
    return np.eye(4, dtype=np.float64) - (2.0 / denom) * np.outer(v, v @ eta)


def main() -> None:
    assert verify_flat_ast(Path(__file__).resolve()), "Flat-AST / 0-RNG failed"
    eta = np.diag([-1.0, 1.0, 1.0, 1.0])
    i4 = np.eye(4, dtype=np.float64)

    k = np.array([1.0, 0.0, 0.0, 1.0], dtype=np.float64)
    k_bar = np.array([1.0, 0.0, 0.0, -1.0], dtype=np.float64)
    e1 = np.array([0.0, 1.0, 0.0, 0.0], dtype=np.float64)
    assert abs(float(k @ eta @ k)) == 0.0
    assert abs(float(e1 @ eta @ k)) == 0.0

    # Nilpotent Wigner generator N = (k e1^T - e1 k^T) eta
    n_gen = (np.outer(k, e1) - np.outer(e1, k)) @ eta
    n3_err = float(np.linalg.norm(n_gen @ n_gen @ n_gen, "fro"))

    alpha = 0.35
    v = e1 + 0.5 * alpha * k
    v_norm_err = abs(float(v @ eta @ v) - 1.0)
    hv = eta_mirror(v, eta)
    he1 = eta_mirror(e1, eta)
    lorentz_err = float(np.linalg.norm(hv.T @ eta @ hv - eta, "fro"))
    invol_err = float(np.linalg.norm(hv @ hv - i4, "fro"))

    t_alpha = hv @ he1
    t_exp = i4 + alpha * n_gen + 0.5 * alpha * alpha * (n_gen @ n_gen)
    exp_err = float(np.linalg.norm(t_alpha - t_exp, "fro"))

    max_pow_err = 0.0
    max_k_err = 0.0
    max_e1_err = 0.0
    max_kbar_err = 0.0
    for n in range(11):
        na = n * alpha
        t_pow = np.linalg.matrix_power(t_alpha, n)
        t_lin = i4 + na * n_gen + 0.5 * na * na * (n_gen @ n_gen)
        max_pow_err = max(max_pow_err, float(np.linalg.norm(t_pow - t_lin, "fro")))
        max_k_err = max(max_k_err, float(np.linalg.norm(t_pow @ k - k)))
        max_e1_err = max(max_e1_err, float(np.linalg.norm(t_pow @ e1 - (e1 + na * k))))
        max_kbar_err = max(
            max_kbar_err,
            float(np.linalg.norm(t_pow @ k_bar - (k_bar + 2.0 * na * e1 + na * na * k))),
        )

    assert n3_err == 0.0 and v_norm_err < 1e-15 and lorentz_err < 1e-15
    assert invol_err < 1e-15 and exp_err < 1e-15
    assert max_pow_err < 1e-13 and max_k_err < 1e-14 and max_e1_err < 1e-14 and max_kbar_err < 1e-13

    # Exact 2D vs 4D link-face count & 2D semigroup closure
    g2, a0 = 1.2, 0.25
    c_half = math.exp(-0.5 * g2 * a0 * 0.75)
    c_closure_err = abs((c_half ** 4) - math.exp(-0.5 * g2 * (4.0 * a0) * 0.75))
    assert c_closure_err < 1e-15

    payload: Dict[str, Any] = {
        "probe_id": "probe_688",
        "dag_leaf": "L4-LEAF-64",
        "milestone": "F147",
        "tier": "Tier A-Bridge",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "alpha": alpha,
        "v_norm_err": v_norm_err,
        "lorentz_err": lorentz_err,
        "invol_err": invol_err,
        "n3_nilpotent_err": n3_err,
        "t_alpha_exp_err": exp_err,
        "max_power_ladder_err_n0_10": max_pow_err,
        "max_k_pinned_err": max_k_err,
        "max_e1_jump_err": max_e1_err,
        "max_kbar_jump_err": max_kbar_err,
        "faces_per_link_2d": 2 * (2 - 1),
        "faces_per_link_4d": 2 * (4 - 1),
        "migdal_witten_2d_closure_err": c_closure_err,
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        f"PROBE_688_PASS sha256={payload['sha256'][:16]} n3={n3_err:.1e} exp_err={exp_err:.2e} "
        f"pow_err={max_pow_err:.2e} kbar_err={max_kbar_err:.2e} mw2d_err={c_closure_err:.2e}"
    )


if __name__ == "__main__":
    main()
