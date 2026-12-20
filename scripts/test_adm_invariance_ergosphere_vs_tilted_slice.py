"""0-RNG Invariance / Clock Test: Ergosphere Shift vs. Tilted Time-Slicing (#4).

Verifies the exact two-level invariance hierarchy inside ADM G_4:
  1. Ergosphere superluminal shift (fixed foliation): N = 1.0, W_0 = I_3, beta = (1.5, 0, 0)
       -> g_00 = +1.25 > 0 (static observer impossible),
       -> S_time = -N^2 = -1.000000 < 0 and det(G_4) = -1.000000 stay strictly SHIFT-invariant.
  2. Tilted time-slice (t' = t + alpha*x, alpha = 0.6) & Lorentz boost (v = 0.6c):
       -> N' = 1 / sqrt(1 - alpha^2) = 1.25 and S'_time = -1.5625 DO CHANGE (not general-slicing invariant!),
       -> Proper time dtau = sqrt(-v^T G_4 v), null ray k^T G_4 k = 0, and Lorentzian signature (-,+,+,+)
          stay strictly invariant to ~1e-16 across ALL transformations.

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import ast
import math
from pathlib import Path

import numpy as np


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    for node in ast.walk(tree):
        if isinstance(node, ast.Import) and any(a.name.split(".")[0] in {"random", "secrets"} for a in node.names):
            return False
    return True


def build_adm_g4(n_lapse: float, w0: np.ndarray, beta: np.ndarray) -> np.ndarray:
    wb = w0 @ beta
    g4 = np.zeros((4, 4), dtype=np.float64)
    g4[0, 0] = -n_lapse * n_lapse + float(beta @ wb)
    g4[0, 1:] = wb
    g4[1:, 0] = wb
    g4[1:, 1:] = w0
    return g4


def schur_time_and_sig(g4: np.ndarray) -> tuple[float, tuple[int, int]]:
    w0 = g4[1:, 1:]
    wb = g4[0, 1:]
    s_time = float(g4[0, 0] - wb @ np.linalg.solve(w0, wb))
    eigs = np.linalg.eigvalsh(g4)
    n_neg = int(np.sum(eigs < -1e-12))
    n_pos = int(np.sum(eigs > 1e-12))
    return s_time, (n_neg, n_pos)


def main() -> None:
    assert verify_flat_ast(Path(__file__).resolve()), "Flat-AST / 0-RNG failed"

    # 1. Ergosphere superluminal shift test (fixed foliation)
    n0 = 1.0
    w0 = np.eye(3, dtype=np.float64)
    beta_ergo = np.array([1.5, 0.0, 0.0], dtype=np.float64)
    g_ergo = build_adm_g4(n0, w0, beta_ergo)
    s_ergo, sig_ergo = schur_time_and_sig(g_ergo)
    det_ergo = float(np.linalg.det(g_ergo))
    assert abs(g_ergo[0, 0] - 1.25) < 1e-15
    assert abs(s_ergo - (-1.0)) < 1e-15
    assert abs(det_ergo - (-1.0)) < 1e-15
    assert sig_ergo == (1, 3)

    # Flat Minkowski baseline
    eta = np.diag([-1.0, 1.0, 1.0, 1.0])
    v_timelike = np.array([1.0, 0.3, 0.2, 0.1], dtype=np.float64)
    k_null = np.array([1.0, 1.0, 0.0, 0.0], dtype=np.float64)
    tau_base = math.sqrt(-float(v_timelike @ eta @ v_timelike))
    null_base = float(k_null @ eta @ k_null)

    # 2A. Tilted time-slice: t' = t + alpha*x, x' = x, y' = y, z' = z (alpha = 0.6)
    alpha = 0.6
    # Transformation matrix J: x' = J x -> J_inv maps x' -> x, so G' = J_inv^T eta J_inv
    j_tilt = np.array(
        [
            [1.0, alpha, 0.0, 0.0],
            [0.0, 1.0, 0.0, 0.0],
            [0.0, 0.0, 1.0, 0.0],
            [0.0, 0.0, 0.0, 1.0],
        ],
        dtype=np.float64,
    )
    j_tilt_inv = np.linalg.inv(j_tilt)
    g_tilt = j_tilt_inv.T @ eta @ j_tilt_inv
    s_tilt, sig_tilt = schur_time_and_sig(g_tilt)
    n_tilt = math.sqrt(-s_tilt)
    n_expected = 1.0 / math.sqrt(1.0 - alpha * alpha)
    s_expected = -(n_expected * n_expected)
    v_tilt = j_tilt @ v_timelike
    k_tilt = j_tilt @ k_null
    tau_tilt = math.sqrt(-float(v_tilt @ g_tilt @ v_tilt))
    null_tilt = float(k_tilt @ g_tilt @ k_tilt)

    assert abs(n_tilt - n_expected) < 1e-15
    assert abs(s_tilt - s_expected) < 1e-15
    assert sig_tilt == (1, 3)

    # 2B. Lorentz boost (v = 0.6c along x)
    bv = 0.6
    gam = 1.0 / math.sqrt(1.0 - bv * bv)
    l_boost = np.array(
        [
            [gam, -gam * bv, 0.0, 0.0],
            [-gam * bv, gam, 0.0, 0.0],
            [0.0, 0.0, 1.0, 0.0],
            [0.0, 0.0, 0.0, 1.0],
        ],
        dtype=np.float64,
    )
    l_inv = np.linalg.inv(l_boost)
    g_boost = l_inv.T @ eta @ l_inv
    s_boost, sig_boost = schur_time_and_sig(g_boost)
    v_boost = l_boost @ v_timelike
    k_boost = l_boost @ k_null
    tau_boost = math.sqrt(-float(v_boost @ g_boost @ v_boost))
    null_boost = float(k_boost @ g_boost @ k_boost)

    tau_err_tilt = abs(tau_tilt - tau_base)
    tau_err_boost = abs(tau_boost - tau_base)
    assert max(tau_err_tilt, tau_err_boost) < 1e-15
    assert max(abs(null_base), abs(null_tilt), abs(null_boost)) < 1e-15
    assert sig_boost == (1, 3)

    print("=== 1. ERGOSPHERE SUPERLUMINAL SHIFT (FIXED FOLIATION, beta=(1.5,0,0)) ===")
    print(f"  g_00={g_ergo[0,0]:+.6f} (>0 static impossible) | S_time={s_ergo:+.6f} | det(G4)={det_ergo:+.6f} | sig={sig_ergo}")
    print("=== 2. TILTED TIME-SLICE (alpha=0.6, CHANGING FOLIATION) ===")
    print(f"  N'={n_tilt:.6f} (expected {n_expected:.6f}) | S'_time={s_tilt:+.6f} (expected {s_expected:+.6f}) | sig={sig_tilt}")
    print(f"  dtau={tau_tilt:.12f} (err={tau_err_tilt:.2e}) | null={null_tilt:+.2e}")
    print("=== 3. LORENTZ BOOST (v=0.6c) ===")
    print(f"  S_time={s_boost:+.6f} | sig={sig_boost} | dtau={tau_boost:.12f} (err={tau_err_boost:.2e}) | null={null_boost:+.2e}")
    print("PASS: ADM_INVARIANCE_ERGOSPHERE_VS_TILTED_SLICE")


if __name__ == "__main__":
    main()
