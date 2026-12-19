"""
0-RNG Deterministic Probe 678 (DAG L4-LEAF-53 -> Milestone F136):
Twisted N-Sphere Collar Holonomy Screening & Each-Point-Is-N Block-Operator Lift:
  1. Twisted 8-Sphere Collar (MAT-016): flat ring (0 rad) vs twisted ring (pi/2 rad)
     monotone Schur drain suppression and core stiffness lift (lam_min +0.03279, det 27.7665 -> 28.7453),
     plus exact 9-sphere local O(3) gauge covariance.
  2. Each-Point-Is-N Block Householder Reflection H_V = I_{3N} - 2 V V^dagger (V^dagger V = I_N):
     exact Operator-Valued Matrix Variance Law ||[H_V, W]||_F^2 = 8 Tr(Var_W(V)),
     local U(N)^3 block-gauge invariance, and exact N-channel Cayley scaling 32*N*eps^2/(1+eps^2)^2.
  3. Recursive Multi-Scale Quotient-Schur RG Associativity (3N^2 + outer -> 3N).
  4. 4N x 4N ADM Lorentzian Fiber Metric (exact (-N, +3N) signature, S_time = -N_lapse^2, null ray ds^2 = 0).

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

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "probe_678_twisted_nsphere_collar_and_block_n_fiber_lift.json"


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


def householder_3d(u: np.ndarray) -> np.ndarray:
    u = u / np.linalg.norm(u)
    return np.eye(3) - 2.0 * np.outer(u, u)


def rot_from_angle_axis(angle: float, axis: np.ndarray) -> np.ndarray:
    axis = axis / np.linalg.norm(axis)
    kx, ky, kz = axis
    k_mat = np.array([[0.0, -kz, ky], [kz, 0.0, -kx], [-ky, kx, 0.0]], dtype=np.float64)
    return np.eye(3) + math.sin(angle) * k_mat + (1.0 - math.cos(angle)) * (k_mat @ k_mat)


def build_n_sphere_bundle(
    n_spheres: int, twist_angle: float, local_gauges: List[np.ndarray] | None = None
) -> Dict[str, Any]:
    h_center = 3.2 * np.eye(3)
    b_coup = 0.55 / math.sqrt(float(n_spheres))
    c_ring = 0.42

    u_rad = [np.eye(3) for _ in range(n_spheres)]
    axes = [
        np.array([1.0, 0.0, 0.0]),
        np.array([0.0, 1.0, 0.0]),
        np.array([0.0, 0.0, 1.0]),
    ]
    u_ring = [rot_from_angle_axis(twist_angle, axes[s % 3]) for s in range(n_spheres)]

    if local_gauges is not None:
        g0 = local_gauges[0]
        h_center = g0 @ h_center @ g0.T
        u_rad = [local_gauges[s + 1] @ u_rad[s] @ g0.T for s in range(n_spheres)]
        u_ring = [
            local_gauges[((s + 1) % n_spheres) + 1] @ u_ring[s] @ local_gauges[s + 1].T
            for s in range(n_spheres)
        ]

    dim_env = 3 * n_spheres
    h_env = np.zeros((dim_env, dim_env), dtype=np.float64)
    b_mat = np.zeros((dim_env, 3), dtype=np.float64)
    for s in range(n_spheres):
        sl = slice(3 * s, 3 * s + 3)
        h_env[sl, sl] = 2.6 * np.eye(3)
        b_mat[sl, :] = b_coup * u_rad[s]
        nxt = (s + 1) % n_spheres
        sln = slice(3 * nxt, 3 * nxt + 3)
        h_env[sln, sl] -= c_ring * u_ring[s]
        h_env[sl, sln] -= c_ring * u_ring[s].T

    w_eff = h_center - b_mat.T @ np.linalg.solve(h_env, b_mat)
    w_eff = 0.5 * (w_eff + w_eff.T)
    eigs = np.linalg.eigvalsh(w_eff)
    return {
        "w_eff": w_eff,
        "lam_min": float(eigs[0]),
        "det": float(np.linalg.det(w_eff)),
    }


def make_deterministic_unitary(n: int, seed_offset: float) -> np.ndarray:
    idx = np.arange(n, dtype=np.float64)
    a = np.sin(0.37 * (idx[:, None] + 1.0) * (idx[None, :] + 1.0) + seed_offset)
    b = np.cos(0.53 * (idx[:, None] + 1.0) + 0.29 * (idx[None, :] + 1.0) + seed_offset)
    h = (a + a.T) + 1j * (b - b.T)
    vals, vecs = np.linalg.eigh(h)
    return vecs @ np.diag(np.exp(1j * vals * 0.4)) @ vecs.conj().T


def make_deterministic_spd_hermitian(n: int, shift: float, seed_offset: float) -> np.ndarray:
    idx = np.arange(n, dtype=np.float64)
    a = np.cos(0.41 * (idx[:, None] + 1.0) + 0.19 * (idx[None, :] + 1.0) + seed_offset)
    b = np.sin(0.23 * (idx[:, None] - idx[None, :]) + seed_offset)
    m = a + 1j * b
    return m @ m.conj().T / float(n) + shift * np.eye(n, dtype=np.complex128)


def main() -> None:
    script_path = Path(__file__).resolve()
    assert verify_flat_ast(script_path), "Flat-AST / 0-RNG check failed"

    # Pillar 1: Twisted 8-Sphere Collar & Local O(3)^9 Gauge Covariance
    flat_ring = build_n_sphere_bundle(8, 0.0)
    twisted_ring = build_n_sphere_bundle(8, math.pi / 2.0)

    gauges = [
        householder_3d(
            np.array([math.cos(0.7 * k + 0.2), math.sin(1.1 * k + 0.5), 0.4 + 0.1 * k])
        )
        for k in range(9)
    ]
    g0 = gauges[0]
    twisted_g = build_n_sphere_bundle(8, math.pi / 2.0, local_gauges=gauges)
    cov_err = float(np.linalg.norm(twisted_g["w_eff"] - g0 @ twisted_ring["w_eff"] @ g0.T, "fro"))

    lam_lift = twisted_ring["lam_min"] - flat_ring["lam_min"]
    det_lift = twisted_ring["det"] - flat_ring["det"]
    assert cov_err < 1e-13
    assert lam_lift > 0.03
    assert det_lift > 0.90

    # Pillar 2: Each-Point-Is-N Block Householder Variance & N-Channel Cayley Scaling
    max_var_err = 0.0
    max_un3_gauge_err = 0.0
    max_cayley_err = 0.0
    max_comm_err = 0.0
    eps = 0.125
    n_rows: List[Dict[str, Any]] = []

    for n in [1, 2, 3, 4, 8]:
        w_3n = make_deterministic_spd_hermitian(3 * n, shift=2.5, seed_offset=0.7 * n)
        u_basis = make_deterministic_unitary(3 * n, seed_offset=1.3 * n)
        v_frame = u_basis[:, :n]
        w_perp = u_basis[:, n : 2 * n]

        h_v = np.eye(3 * n, dtype=np.complex128) - 2.0 * (v_frame @ v_frame.conj().T)
        lhs = float(np.linalg.norm(h_v @ w_3n - w_3n @ h_v, "fro") ** 2)
        wv = w_3n @ v_frame
        vwv = v_frame.conj().T @ wv
        rhs = float(8.0 * np.real(np.trace((wv.conj().T @ wv) - (vwv @ vwv))))
        var_err = abs(lhs - rhs)
        max_var_err = max(max_var_err, var_err)

        g_tot = np.zeros((3 * n, 3 * n), dtype=np.complex128)
        for k in range(3):
            g_tot[k * n : (k + 1) * n, k * n : (k + 1) * n] = make_deterministic_unitary(
                n, seed_offset=2.1 * k + 0.3 * n
            )
        w_g = g_tot @ w_3n @ g_tot.conj().T
        v_g = g_tot @ v_frame
        h_vg = np.eye(3 * n, dtype=np.complex128) - 2.0 * (v_g @ v_g.conj().T)
        gauge_err = abs(lhs - float(np.linalg.norm(h_vg @ w_g - w_g @ h_vg, "fro") ** 2))
        max_un3_gauge_err = max(max_un3_gauge_err, gauge_err)

        v_prime = (v_frame + eps * w_perp) / math.sqrt(1.0 + eps * eps)
        h_vp = np.eye(3 * n, dtype=np.complex128) - 2.0 * (v_prime @ v_prime.conj().T)
        omega = w_perp @ v_frame.conj().T - v_frame @ w_perp.conj().T
        r_exact = (
            np.eye(3 * n, dtype=np.complex128)
            + (2.0 * eps / (1.0 + eps * eps)) * omega
            + (2.0 * eps * eps / (1.0 + eps * eps)) * (omega @ omega)
        )
        cayley_err = float(np.linalg.norm(h_vp @ h_v - r_exact, "fro"))
        max_cayley_err = max(max_cayley_err, cayley_err)

        comm_sq = float(np.linalg.norm(h_vp @ h_v - h_v @ h_vp, "fro") ** 2)
        expected_comm = 32.0 * n * (eps * eps) / ((1.0 + eps * eps) ** 2)
        comm_err = abs(comm_sq - expected_comm)
        max_comm_err = max(max_comm_err, comm_err)

        n_rows.append(
            {
                "N": n,
                "var_err": var_err,
                "un3_gauge_err": gauge_err,
                "cayley_err": cayley_err,
                "comm_sq": comm_sq,
                "comm_err": comm_err,
            }
        )

    assert max_var_err < 1e-11
    assert max_un3_gauge_err < 1e-11
    assert max_cayley_err < 1e-13
    assert max_comm_err < 1e-12

    # Pillar 3: Recursive Quotient-Schur RG Associativity (3N^2 + outer -> 3N)
    dim_core, dim_mid, dim_outer = 12, 48, 32
    h_full = make_deterministic_spd_hermitian(dim_core + dim_mid + dim_outer, shift=4.0, seed_offset=3.14)
    a = h_full[:dim_core, :dim_core]
    b_mid = h_full[:dim_core, dim_core : dim_core + dim_mid]
    b_out = h_full[:dim_core, dim_core + dim_mid :]
    c_mm = h_full[dim_core : dim_core + dim_mid, dim_core : dim_core + dim_mid]
    c_mo = h_full[dim_core : dim_core + dim_mid, dim_core + dim_mid :]
    d_oo = h_full[dim_core + dim_mid :, dim_core + dim_mid :]

    b_all = np.hstack([b_mid, b_out])
    w_direct = a - b_all @ np.linalg.solve(h_full[dim_core:, dim_core:], b_all.conj().T)
    d_inv_mo = np.linalg.solve(d_oo, c_mo.conj().T)
    d_inv_bo = np.linalg.solve(d_oo, b_out.conj().T)
    w_recursive = (a - b_out @ d_inv_bo) - (b_mid - b_out @ d_inv_mo) @ np.linalg.solve(
        c_mm - c_mo @ d_inv_mo, (b_mid - b_out @ d_inv_mo).conj().T
    )
    rg_assoc_err = float(np.linalg.norm(w_direct - w_recursive, "fro"))
    assert rg_assoc_err < 1e-13

    # Pillar 4: 4N x 4N ADM Lorentzian Fiber Metric (N=4)
    n_f = 4
    w_space = make_deterministic_spd_hermitian(3 * n_f, shift=2.0, seed_offset=9.1)
    n_lapse = make_deterministic_spd_hermitian(n_f, shift=1.0, seed_offset=9.7)
    beta = make_deterministic_unitary(3 * n_f, seed_offset=10.3)[:, :n_f] * 0.25
    g00 = -(n_lapse @ n_lapse) + beta.conj().T @ w_space @ beta
    g0i = beta.conj().T @ w_space
    gi0 = w_space @ beta
    g_4n = np.block([[g00, g0i], [gi0, w_space]])
    eigs_4n = np.linalg.eigvalsh(g_4n)
    n_neg = int(np.sum(eigs_4n < 0))
    n_pos = int(np.sum(eigs_4n > 0))
    s_time = g00 - g0i @ np.linalg.solve(w_space, gi0)
    adm_lapse_err = float(np.linalg.norm(s_time - (-(n_lapse @ n_lapse)), "fro"))
    assert n_neg == n_f and n_pos == 3 * n_f
    assert adm_lapse_err < 1e-13

    payload: Dict[str, Any] = {
        "probe_id": "probe_678",
        "dag_leaf": "L4-LEAF-53",
        "milestone": "F136",
        "rng_calls": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "twisted_8sphere_collar": {
            "flat_lam_min": flat_ring["lam_min"],
            "flat_det": flat_ring["det"],
            "twisted_lam_min": twisted_ring["lam_min"],
            "twisted_det": twisted_ring["det"],
            "lam_min_lift": lam_lift,
            "det_lift": det_lift,
            "local_o3_9sphere_cov_err": cov_err,
        },
        "each_point_is_n_block_lift": {
            "max_var_err": max_var_err,
            "max_un3_gauge_err": max_un3_gauge_err,
            "max_cayley_err": max_cayley_err,
            "max_comm_err": max_comm_err,
            "rows": n_rows,
        },
        "recursive_quotient_schur_rg_err": rg_assoc_err,
        "adm_4n_lorentzian_fiber": {
            "N_fiber": n_f,
            "timelike_eigs": n_neg,
            "spacelike_eigs": n_pos,
            "schur_lapse_err": adm_lapse_err,
        },
        "all_pass": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_678_PASS sha256={payload['sha256'][:16]} cov_err={cov_err:.2e} lam_lift={lam_lift:.5f} rg_err={rg_assoc_err:.2e}")


if __name__ == "__main__":
    main()
