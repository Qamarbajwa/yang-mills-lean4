"""
matrix_gimbal_solver_3d_4d.py
Complete 0-RNG 3D & 4D Matrix System Solver supporting:
  - 3D_LOCKED_EULER   (ZYX Euler with Jacobian rank monitor & DLS / auto-unlock)
  - 3D_UNLOCKED_S3    (Singularity-free S^3 unit quaternion Lie-group solver)
  - 4D_LOCKED_GIVENS  (6-plane sequential Givens with exact 6x6 Jacobian monitor)
  - 4D_LOCKED_HODGE   (Algebraic 3D-slice, left-isoclinic, or right-isoclinic locks)
  - 4D_UNLOCKED_SPIN4 (Singularity-free S^3_L x S^3_R Cayley-Klein solver + Hodge split)

Author: Qamar Munawer
Date: 2026-12-22
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Dict, Tuple

import numpy as np

REPORT_PATH = Path(__file__).resolve().parent / "reports" / "matrix_gimbal_solver_3d_4d_audit.json"


# ==============================================================================
# 1. EXACT QUATERNION & CAYLEY-KLEIN (SO(3) & SO(4)) PRIMITIVES
# ==============================================================================
def qnorm(q: np.ndarray) -> np.ndarray:
    n = float(np.linalg.norm(q))
    return q / n if n > 1e-15 else np.array([1.0, 0.0, 0.0, 0.0], dtype=np.float64)


def qmul(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    aw, ax, ay, az = a
    bw, bx, by, bz = b
    return np.array([
        aw*bw - ax*bx - ay*by - az*bz,
        aw*bx + ax*bw + ay*bz - az*by,
        aw*by - ax*bz + ay*bw + az*bx,
        aw*bz + ax*by - ay*bx + az*bw,
    ], dtype=np.float64)


def qexp_half(omega: np.ndarray) -> np.ndarray:
    """Exact Rodrigues exponential exp((1/2) * omega) on S^3."""
    half_ang = 0.5 * float(np.linalg.norm(omega))
    if half_ang < 1e-8:
        sinc = 0.5 - (half_ang * half_ang) / 12.0
    else:
        sinc = math.sin(half_ang) / (2.0 * half_ang)
    return qnorm(np.array([math.cos(half_ang), omega[0]*sinc, omega[1]*sinc, omega[2]*sinc], dtype=np.float64))


def quat_to_mat3(q: np.ndarray) -> np.ndarray:
    w, x, y, z = qnorm(q)
    return np.array([
        [1.0 - 2.0*(y*y + z*z), 2.0*(x*y - w*z),       2.0*(x*z + w*y)],
        [2.0*(x*y + w*z),       1.0 - 2.0*(x*x + z*z), 2.0*(y*z - w*x)],
        [2.0*(x*z - w*y),       2.0*(y*z + w*x),       1.0 - 2.0*(x*x + y*y)],
    ], dtype=np.float64)


def mat3_to_quat(R: np.ndarray) -> np.ndarray:
    """Exact nearest-SO(3) quaternion via Davenport symmetric K-matrix."""
    r00, r01, r02 = R[0]
    r10, r11, r12 = R[1]
    r20, r21, r22 = R[2]
    K = np.array([
        [r00 + r11 + r22, r21 - r12,        r02 - r20,        r10 - r01],
        [r21 - r12,       r00 - r11 - r22,  r01 + r10,        r02 + r20],
        [r02 - r20,       r01 + r10,        r11 - r00 - r22,  r12 + r21],
        [r10 - r01,       r02 + r20,        r12 + r21,        r22 - r00 - r11],
    ], dtype=np.float64) / 3.0
    _, vecs = np.linalg.eigh(K)
    return qnorm(vecs[:, -1])


def left_quat_mat4(q: np.ndarray) -> np.ndarray:
    w, x, y, z = q
    return np.array([
        [w, -x, -y, -z],
        [x,  w, -z,  y],
        [y,  z,  w, -x],
        [z, -y,  x,  w],
    ], dtype=np.float64)


def right_conj_quat_mat4(q: np.ndarray) -> np.ndarray:
    w, x, y, z = q
    return np.array([
        [ w,  x,  y,  z],
        [-x,  w, -z,  y],
        [-y,  z,  w, -x],
        [-z, -y,  x,  w],
    ], dtype=np.float64)


def quat_pair_to_mat4(qL: np.ndarray, qR: np.ndarray, parity: int = 1) -> np.ndarray:
    R = left_quat_mat4(qnorm(qL)) @ right_conj_quat_mat4(qnorm(qR))
    if parity < 0:
        R = R @ np.diag([1.0, -1.0, -1.0, -1.0])
    return R


# Precompute the 16 Frobenius-orthonormal Cayley-Klein basis matrices B_ab = L(e_a) Rbar(e_b)
_BASIS_E = np.eye(4, dtype=np.float64)
_CK_BASIS = np.empty((4, 4, 4, 4), dtype=np.float64)
for _a in range(4):
    for _b in range(4):
        _CK_BASIS[_a, _b] = left_quat_mat4(_BASIS_E[_a]) @ right_conj_quat_mat4(_BASIS_E[_b])


def mat4_to_quat_pair(W: np.ndarray) -> Tuple[np.ndarray, np.ndarray, float, int]:
    """Exact nearest-O(4) Cayley-Klein extraction via rank-1 SVD of M_ab = (1/4) Tr(B_ab^T W)."""
    parity = 1 if np.linalg.det(W) >= 0.0 else -1
    W_pos = W if parity > 0 else W @ np.diag([1.0, -1.0, -1.0, -1.0])
    M = 0.25 * np.einsum("abij,ij->ab", _CK_BASIS, W_pos)
    U, S, Vt = np.linalg.svd(M)
    return qnorm(U[:, 0]), qnorm(Vt[0, :]), float(S[0]), parity


# ==============================================================================
# 2. LOCKED GIMBAL PARAMETERIZATIONS & EXACT JACOBIANS (3D EULER & 4D GIVENS)
# ==============================================================================
def euler3_to_mat3(eta: np.ndarray) -> np.ndarray:
    psi, th, phi = eta
    cp, sp = math.cos(psi), math.sin(psi)
    ct, st = math.cos(th), math.sin(th)
    cf, sf = math.cos(phi), math.sin(phi)
    Rz = np.array([[cp, -sp, 0.0], [sp, cp, 0.0], [0.0, 0.0, 1.0]])
    Ry = np.array([[ct, 0.0, st], [0.0, 1.0, 0.0], [-st, 0.0, ct]])
    Rx = np.array([[1.0, 0.0, 0.0], [0.0, cf, -sf], [0.0, sf, cf]])
    return Rz @ Ry @ Rx


def euler3_jacobian(eta: np.ndarray) -> np.ndarray:
    psi, th, _ = eta
    cp, sp = math.cos(psi), math.sin(psi)
    ct, st = math.cos(th), math.sin(th)
    return np.array([
        [0.0, -sp, cp * ct],
        [0.0,  cp, sp * ct],
        [1.0, 0.0, -st],
    ], dtype=np.float64)


PLANES_4D = [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]


def givens4(i: int, j: int, theta: float) -> np.ndarray:
    G = np.eye(4, dtype=np.float64)
    c, s = math.cos(theta), math.sin(theta)
    G[i, i] = c
    G[i, j] = -s
    G[j, i] = s
    G[j, j] = c
    return G


def vee_so4(A: np.ndarray) -> np.ndarray:
    """Packs 4x4 skew matrix A into 6D vector [omega_E(3), omega_B(3)]."""
    return np.array([A[1, 0], A[2, 0], A[3, 0], A[3, 2], A[1, 3], A[2, 1]], dtype=np.float64)


def givens4_to_mat4_and_jacobian(thetas: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
    """Computes R = prod G_k(theta_k) and exact analytical 6x6 Jacobian J_6 via adjoint transport."""
    P = np.eye(4, dtype=np.float64)
    J = np.empty((6, 6), dtype=np.float64)
    for k, (i, j) in enumerate(PLANES_4D):
        E = np.zeros((4, 4), dtype=np.float64)
        E[j, i] = 1.0
        E[i, j] = -1.0
        J[:, k] = vee_so4(P @ E @ P.T)
        P = P @ givens4(i, j, float(thetas[k]))
    return P, J


# ==============================================================================
# 3. UNIFIED 3D & 4D MATRIX SYSTEM SOLVER (LOCKED / AUTO-UNLOCK / UNLOCKED)
# ==============================================================================
def solve_matrix_3d(
    W_target: np.ndarray,
    init_eta: np.ndarray,
    mode: str = "unlocked",
    alpha: float = 1.0 / 6.0,
    lock_tol: float = 0.05,
    damping: float = 0.15,
    max_iter: int = 300,
    tol: float = 1e-12,
) -> Dict:
    active = "unlocked" if mode == "unlocked" else "locked"
    eta = init_eta.astype(np.float64).copy()
    q = mat3_to_quat(euler3_to_mat3(eta))
    lock_events, handoff_iter, handoff_shock = 0, -1, 0.0

    for it in range(1, max_iter + 1):
        R = quat_to_mat3(q) if active == "unlocked" else euler3_to_mat3(eta)
        A = 0.5 * (W_target @ R.T - R @ W_target.T)
        omega = np.array([A[2, 1], A[0, 2], A[1, 0]], dtype=np.float64)
        frob_err = float(np.linalg.norm(R - W_target, "fro"))
        torque_norm = float(np.linalg.norm(omega))

        if frob_err < tol:
            return dict(
                R=R, iters=it - 1, frob_err=frob_err, lock_events=lock_events,
                handoff_iter=handoff_iter, handoff_shock=handoff_shock, final_mode=active,
            )

        # Antipodal 180-deg saddle escape (REM deterministic kick)
        if torque_norm < 1e-10 and frob_err > 1e-3:
            omega = np.array([1.0, 0.5, 0.25], dtype=np.float64)

        step_vec = (alpha / max(1.0, torque_norm)) * omega

        if active == "locked":
            J = euler3_jacobian(eta)
            smin = float(np.linalg.svd(J, compute_uv=False)[-1])
            if smin < lock_tol:
                lock_events += 1
                if mode == "auto_unlock":
                    q = mat3_to_quat(R)  # Zero-shock exact handoff
                    handoff_shock = float(np.linalg.norm(quat_to_mat3(q) - R, "fro"))
                    active = "unlocked"
                    handoff_iter = it
                    q = qnorm(qmul(qexp_half(step_vec), q))
                    continue
                d_eta = np.linalg.solve(J.T @ J + (damping * damping) * np.eye(3), J.T @ step_vec)
            else:
                d_eta = np.linalg.solve(J, step_vec)
            eta = eta + d_eta
        else:
            q = qnorm(qmul(qexp_half(step_vec), q))

    R = quat_to_mat3(q) if active == "unlocked" else euler3_to_mat3(eta)
    return dict(
        R=R, iters=max_iter, frob_err=float(np.linalg.norm(R - W_target, "fro")),
        lock_events=lock_events, handoff_iter=handoff_iter, handoff_shock=handoff_shock, final_mode=active,
    )


def solve_matrix_4d(
    W_target: np.ndarray,
    init_thetas: np.ndarray,
    mode: str = "unlocked",
    alpha: float = 1.0 / 6.0,
    lock_tol: float = 0.05,
    damping: float = 0.15,
    max_iter: int = 350,
    tol: float = 1e-12,
    init_R: np.ndarray | None = None,
) -> Dict:
    parity = 1 if np.linalg.det(W_target) >= 0.0 else -1
    W_pos = W_target if parity > 0 else W_target @ np.diag([1.0, -1.0, -1.0, -1.0])

    thetas = init_thetas.astype(np.float64).copy()
    R0 = init_R.astype(np.float64).copy() if init_R is not None else givens4_to_mat4_and_jacobian(thetas)[0]
    qL, qR, _, _ = mat4_to_quat_pair(R0)
    if mode == "lock_3d_slice":
        qR = qL.copy()
    elif mode == "lock_isoclinic_L":
        qR = np.array([1.0, 0.0, 0.0, 0.0], dtype=np.float64)
    elif mode == "lock_isoclinic_R":
        qL = np.array([1.0, 0.0, 0.0, 0.0], dtype=np.float64)

    active = "locked_givens" if mode in ("locked_givens", "auto_unlock") else mode
    lock_events, handoff_iter, handoff_shock = 0, -1, 0.0

    for it in range(1, max_iter + 1):
        if active == "locked_givens":
            R, J = givens4_to_mat4_and_jacobian(thetas)
        else:
            R = quat_pair_to_mat4(qL, qR, parity=1)

        A = 0.5 * (W_pos @ R.T - R @ W_pos.T)
        w6 = vee_so4(A)
        wE, wB = w6[:3], w6[3:]
        frob_err = float(np.linalg.norm(R - W_pos, "fro"))
        torque_norm = float(np.linalg.norm(w6))

        if frob_err < tol:
            R_out = R if parity > 0 else R @ np.diag([1.0, -1.0, -1.0, -1.0])
            return dict(
                R=R_out, qL=qL, qR=qR, iters=it - 1, frob_err=frob_err,
                lock_events=lock_events, handoff_iter=handoff_iter,
                handoff_shock=handoff_shock, final_mode=active,
            )

        if torque_norm < 1e-10 and frob_err > 1e-3:
            wE = np.array([0.8, 0.4, 0.2], dtype=np.float64)
            wB = np.array([0.3, 0.7, 0.5], dtype=np.float64)
            w6 = np.concatenate([wE, wB])
            torque_norm = float(np.linalg.norm(w6))

        scale = alpha / max(1.0, torque_norm)

        if active == "locked_givens":
            smin = float(np.linalg.svd(J, compute_uv=False)[-1])
            if smin < lock_tol:
                lock_events += 1
                if mode == "auto_unlock":
                    qL, qR, _, _ = mat4_to_quat_pair(R)  # Zero-shock Cayley-Klein handoff
                    handoff_shock = float(np.linalg.norm(quat_pair_to_mat4(qL, qR, parity=1) - R, "fro"))
                    active = "unlocked"
                    handoff_iter = it
                    wL, wR = scale * (wB + wE), scale * (wB - wE)
                    qL = qnorm(qmul(qexp_half(wL), qL))
                    qR = qnorm(qmul(qexp_half(wR), qR))
                    continue
                d_th = np.linalg.solve(J.T @ J + (damping * damping) * np.eye(6), J.T @ (scale * w6))
            else:
                d_th = np.linalg.solve(J, scale * w6)
            thetas = thetas + d_th
        else:
            if active == "lock_3d_slice":
                wL = wR = scale * wB
            elif active == "lock_isoclinic_L":
                wL, wR = scale * (wB + wE), np.zeros(3)
            elif active == "lock_isoclinic_R":
                wL, wR = np.zeros(3), scale * (wB - wE)
            else:
                wL, wR = scale * (wB + wE), scale * (wB - wE)
            qL = qnorm(qmul(qexp_half(wL), qL))
            qR = qnorm(qmul(qexp_half(wR), qR))

    R_fin = givens4_to_mat4_and_jacobian(thetas)[0] if active == "locked_givens" else quat_pair_to_mat4(qL, qR, parity=1)
    R_out = R_fin if parity > 0 else R_fin @ np.diag([1.0, -1.0, -1.0, -1.0])
    return dict(
        R=R_out, qL=qL, qR=qR, iters=max_iter,
        frob_err=float(np.linalg.norm(R_out - W_target, "fro")),
        lock_events=lock_events, handoff_iter=handoff_iter,
        handoff_shock=handoff_shock, final_mode=active,
    )


# ==============================================================================
# 4. ZERO-RNG 6-GATE VERIFICATION SUITE
# ==============================================================================
def run_audit() -> Dict:
    print("=== GATE 1: 3D GIMBAL LOCK RANK COLLAPSE vs. AUTO-UNLOCK & S^3 ===")
    eta_lock_3d = np.array([0.4, math.pi / 2.0, -0.3])
    sv3 = np.linalg.svd(euler3_jacobian(eta_lock_3d), compute_uv=False)
    W3 = quat_to_mat3(qnorm(np.array([0.65, -0.35, 0.55, 0.39])))
    r3_lck = solve_matrix_3d(W3, eta_lock_3d, mode="locked")
    r3_aut = solve_matrix_3d(W3, eta_lock_3d, mode="auto_unlock")
    r3_unl = solve_matrix_3d(W3, eta_lock_3d, mode="unlocked")
    print(f"  J_3 singular values at pitch=90 deg : {np.round(sv3, 4)} (rank drop 3->2)")
    print(f"  3D Locked (Euler DLS)  : iters={r3_lck['iters']:3d}, err={r3_lck['frob_err']:.2e}, locks={r3_lck['lock_events']}")
    print(f"  3D Auto-Unlock (E->S3) : iters={r3_aut['iters']:3d}, err={r3_aut['frob_err']:.2e}, handoff={r3_aut['handoff_iter']}, shock={r3_aut['handoff_shock']:.2e}")
    print(f"  3D Unlocked (Pure S^3) : iters={r3_unl['iters']:3d}, err={r3_unl['frob_err']:.2e}\n")

    print("=== GATE 2: 4D GIMBAL LOCK RANK COLLAPSE vs. AUTO-UNLOCK & SPIN(4) ===")
    th_lock_4d = np.array([0.2, math.pi / 2.0, math.pi / 2.0, 0.3, -0.4, 0.5])
    _, J6 = givens4_to_mat4_and_jacobian(th_lock_4d)
    sv6 = np.linalg.svd(J6, compute_uv=False)
    qL_tgt = qnorm(np.array([0.52, -0.41, 0.61, -0.43]))
    qR_tgt = qnorm(np.array([0.71,  0.33, -0.29, 0.55]))
    W4 = quat_pair_to_mat4(qL_tgt, qR_tgt, parity=1)
    r4_lck = solve_matrix_4d(W4, th_lock_4d, mode="locked_givens")
    r4_aut = solve_matrix_4d(W4, th_lock_4d, mode="auto_unlock")
    r4_unl = solve_matrix_4d(W4, th_lock_4d, mode="unlocked")
    print(f"  J_6 singular values at double 90 deg: {np.round(sv6, 4)} (rank drop 6->4)")
    print(f"  4D Locked (Givens DLS) : iters={r4_lck['iters']:3d}, err={r4_lck['frob_err']:.2e}, locks={r4_lck['lock_events']}")
    print(f"  4D Auto-Unlock (G->S4) : iters={r4_aut['iters']:3d}, err={r4_aut['frob_err']:.2e}, handoff={r4_aut['handoff_iter']}, shock={r4_aut['handoff_shock']:.2e}")
    print(f"  4D Unlocked (S3 x S3)  : iters={r4_unl['iters']:3d}, err={r4_unl['frob_err']:.2e}\n")

    print("=== GATE 3: EXACT CAYLEY-KLEIN RANK-1 SVD & O(4) REFLECTION (det=-1) ===")
    W4_ref = quat_pair_to_mat4(qL_tgt, qR_tgt, parity=-1)
    qL_ex, qR_ex, sig1, par = mat4_to_quat_pair(W4_ref)
    rec_err = float(np.linalg.norm(quat_pair_to_mat4(qL_ex, qR_ex, parity=par) - W4_ref, "fro"))
    det_wref = float(np.linalg.det(W4_ref))
    r4_ref_sol = solve_matrix_4d(W4_ref, th_lock_4d, mode="unlocked")
    print(f"  Extracted sigma_1={sig1:.12f}, parity={par:+d} (det={det_wref:+.6f}) | reconstruction err={rec_err:.2e}")
    print(f"  Improper O(4) solve err={r4_ref_sol['frob_err']:.2e} in {r4_ref_sol['iters']} iters\n")

    print("=== GATE 4: 4D ALGEBRAIC HODGE SECTOR LOCKS (ZERO SINGULARITY) ===")
    W_isoL = quat_pair_to_mat4(qL_tgt, np.array([1.0, 0.0, 0.0, 0.0]))
    r_isoL = solve_matrix_4d(W_isoL, np.zeros(6), mode="lock_isoclinic_L")
    W_isoR = quat_pair_to_mat4(np.array([1.0, 0.0, 0.0, 0.0]), qR_tgt)
    r_isoR = solve_matrix_4d(W_isoR, np.zeros(6), mode="lock_isoclinic_R")
    W_3d = quat_pair_to_mat4(qL_tgt, qL_tgt)
    r_3d = solve_matrix_4d(W_3d, np.zeros(6), mode="lock_3d_slice")
    print(f"  Left-Isoclinic Lock (qR=I)  : iters={r_isoL['iters']:3d}, err={r_isoL['frob_err']:.2e}, |qR-I|={np.linalg.norm(r_isoL['qR']-[1,0,0,0]):.2e}")
    print(f"  Right-Isoclinic Lock (qL=I) : iters={r_isoR['iters']:3d}, err={r_isoR['frob_err']:.2e}, |qL-I|={np.linalg.norm(r_isoR['qL']-[1,0,0,0]):.2e}")
    print(f"  3D Spatial Lock (qL==qR)    : iters={r_3d['iters']:3d}, err={r_3d['frob_err']:.2e}, |qL-qR|={np.linalg.norm(r_3d['qL']-r_3d['qR']):.2e}\n")

    print("=== GATE 5: COUPLED 8-NODE 4D RING SYSTEM (MAGIC-CFL alpha=1/6, 0-RNG) ===")
    N = 8
    qL_ring = [qnorm(np.array([math.cos(0.4*k), math.sin(0.4*k)*0.6, math.sin(0.4*k)*0.8, 0.0])) for k in range(N)]
    qR_ring = [qnorm(np.array([math.cos(0.3*k), 0.0, math.sin(0.3*k)*0.7, math.sin(0.3*k)*0.71414284])) for k in range(N)]
    qL_ring[0] = np.array([1.0, 0.0, 0.0, 0.0])
    qR_ring[0] = np.array([1.0, 0.0, 0.0, 0.0])
    step = 0
    max_t = 0.0
    torque_at_400 = None
    for step in range(3000):
        R_ring = [quat_pair_to_mat4(qL_ring[k], qR_ring[k]) for k in range(N)]
        max_t = 0.0
        new_L, new_R = [qL_ring[0]], [qR_ring[0]]
        for k in range(1, N):
            W_nbr = 0.5 * (R_ring[k - 1] + R_ring[(k + 1) % N])
            A = 0.5 * (W_nbr @ R_ring[k].T - R_ring[k] @ W_nbr.T)
            w6 = vee_so4(A)
            max_t = max(max_t, float(np.linalg.norm(w6)))
            wE, wB = w6[:3], w6[3:]
            new_L.append(qnorm(qmul(qexp_half((1.0 / 6.0) * (wB + wE)), qL_ring[k])))
            new_R.append(qnorm(qmul(qexp_half((1.0 / 6.0) * (wB - wE)), qR_ring[k])))
        qL_ring, qR_ring = new_L, new_R
        if step == 399:
            torque_at_400 = max_t
        if max_t < 1e-12:
            break
    max_orth = max(
        float(np.linalg.norm(quat_pair_to_mat4(qL_ring[k], qR_ring[k]).T @ quat_pair_to_mat4(qL_ring[k], qR_ring[k]) - np.eye(4), "fro"))
        for k in range(N)
    )
    print(f"  Coupled 8-node SO(4) ring: step400_torque={torque_at_400:.2e} | settled in {step + 1} steps | max_torque={max_t:.2e} | max_orth_err={max_orth:.2e}\n")

    print("=== GATE 6: 180-DEG ANTIPODAL SADDLE ESCAPE (REM KICK, 0-RNG) ===")
    R_anti = np.diag([1.0, -1.0, -1.0, 1.0])  # exact det=+1 antipodal saddle vs I_4 (A = 0, ||R-I|| = 2*sqrt(2))
    A_anti = 0.5 * (np.eye(4) @ R_anti.T - R_anti @ np.eye(4).T)
    init_torque = float(np.linalg.norm(A_anti, "fro"))
    r_anti = solve_matrix_4d(np.eye(4), np.zeros(6), mode="unlocked", init_R=R_anti)
    print(f"  Initial antipodal torque={init_torque:.2e}, init ||R-I||={np.linalg.norm(R_anti-np.eye(4),'fro'):.4f}")
    print(f"  Escaped & solved in {r_anti['iters']} iters | final err={r_anti['frob_err']:.2e}")

    assert float(sv3[-1]) < 1e-12
    assert float(sv6[-1]) < 1e-12 and float(sv6[-2]) < 1e-12
    assert r3_aut["frob_err"] < 1e-12 and r3_aut["handoff_shock"] < 1e-14
    assert r4_aut["frob_err"] < 1e-12 and r4_aut["handoff_shock"] < 1e-14
    assert r3_unl["frob_err"] < 1e-12 and r4_unl["frob_err"] < 1e-12
    assert rec_err < 1e-14 and abs(sig1 - 1.0) < 1e-14 and par == -1
    assert r4_ref_sol["frob_err"] < 1e-12
    assert r_isoL["frob_err"] < 1e-12 and r_isoR["frob_err"] < 1e-12 and r_3d["frob_err"] < 1e-12
    assert max_t < 1e-12 and max_orth < 1e-14
    assert init_torque < 1e-14 and r_anti["frob_err"] < 1e-12

    report = {
        "probe_id": "matrix_gimbal_solver_3d_4d_audit",
        "author": "Qamar Munawer",
        "date": "2026-12-22",
        "epistemic_tier": "Tier 1A (verified-finite; Tier 2 Clay OPEN)",
        "rng_calls": 0,
        "gate_1_3d": {
            "sv3": [round(float(x), 8) for x in sv3],
            "locked_dls": {"iters": r3_lck["iters"], "frob_err": r3_lck["frob_err"], "locks": r3_lck["lock_events"]},
            "auto_unlock": {"iters": r3_aut["iters"], "frob_err": r3_aut["frob_err"], "handoff_iter": r3_aut["handoff_iter"], "shock": r3_aut["handoff_shock"]},
            "unlocked_s3": {"iters": r3_unl["iters"], "frob_err": r3_unl["frob_err"]},
        },
        "gate_2_4d": {
            "sv6": [round(float(x), 8) for x in sv6],
            "locked_givens_dls": {"iters": r4_lck["iters"], "frob_err": r4_lck["frob_err"], "locks": r4_lck["lock_events"]},
            "auto_unlock": {"iters": r4_aut["iters"], "frob_err": r4_aut["frob_err"], "handoff_iter": r4_aut["handoff_iter"], "shock": r4_aut["handoff_shock"]},
            "unlocked_spin4": {"iters": r4_unl["iters"], "frob_err": r4_unl["frob_err"]},
        },
        "gate_3_cayley_klein_o4": {
            "sigma_1": sig1,
            "parity": par,
            "det_wref": det_wref,
            "reconstruction_err": rec_err,
            "improper_solve_err": r4_ref_sol["frob_err"],
            "improper_solve_iters": r4_ref_sol["iters"],
        },
        "gate_4_hodge_locks": {
            "left_isoclinic": {"iters": r_isoL["iters"], "frob_err": r_isoL["frob_err"], "qR_drift": float(np.linalg.norm(r_isoL["qR"] - [1, 0, 0, 0]))},
            "right_isoclinic": {"iters": r_isoR["iters"], "frob_err": r_isoR["frob_err"], "qL_drift": float(np.linalg.norm(r_isoR["qL"] - [1, 0, 0, 0]))},
            "spatial_3d_slice": {"iters": r_3d["iters"], "frob_err": r_3d["frob_err"], "qL_minus_qR": float(np.linalg.norm(r_3d["qL"] - r_3d["qR"]))},
        },
        "gate_5_coupled_8node_ring": {
            "torque_at_step_400": torque_at_400,
            "steps": step + 1,
            "max_torque": max_t,
            "max_orth_err": max_orth,
        },
        "gate_6_antipodal_saddle": {
            "init_torque": init_torque,
            "iters": r_anti["iters"],
            "frob_err": r_anti["frob_err"],
        },
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"\nALL 6 GATES PASS | sha256={report['sha256'][:16]}...")
    return report


if __name__ == "__main__":
    run_audit()
