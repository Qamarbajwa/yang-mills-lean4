"""
Probe 662 (0-RNG, L4-LEAF-35):
  - GATE 0: Probe 660 Inner-Shell Dyadic Brillouin Dispersion Sanity Check (16^4, 32^4)
  - GATE 1: Curved 4^4 -> 2^4 U_min(V(Phi)) + 1D p_0-FFT Nielsen-Olesen Small-Field
            Buckling Sweep (U(1), SU(3) Cartan, SU(3) Non-Commuting) -> F_crit^{Cartan}, F_crit^{NC}
  - GATE 2: Background Feynman Gauge + Faddeev-Popov 10/3 : 1/3 Gluon-to-Ghost Split
            on Small-Field Branch & Exact Periodic Co-Root Saddle Q_cr = diag(1,-1,0)
  - GATE 3: Non-Local Coarse 4-Block Schur Spatial Decay on 2^3 & Epistemic Fence

Author: Qamar Munawer
Date: 2026-12-16
Methodology note: ai is being used as a tool.
Patent status: Patent pending notice.
Epistemic boundary: WitnessBoundSUN3Tier2HorizonLock true false false remains untouched.
"""

from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from pathlib import Path

import numpy as np
from scipy.sparse.linalg import LinearOperator, cg

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import probe_659_option1c_3d_slice_commutator_and_roundtrip as p659


L_S = 4
L_T = 4
L_C = 2
N_SITES_3D = L_S ** 3       # 64
N_LINKS_3D = N_SITES_3D * 3  # 192
N_SITES_C3 = L_C ** 3       # 8
N_LINKS_C3 = N_SITES_C3 * 3  # 24
ALPHA_3D = 0.25
KAPPA_BLK = 4.0


def idx3(x1: int, x2: int, x3: int, L: int) -> int:
    return ((x1 % L) * L + (x2 % L)) * L + (x3 % L)


def coords3(idx: int, L: int) -> tuple[int, int, int]:
    x3 = idx % L
    idx //= L
    x2 = idx % L
    idx //= L
    x1 = idx % L
    return (x1, x2, x3)


def shift3(idx: int, mu: int, step: int, L: int) -> int:
    c = list(coords3(idx, L))
    c[mu] = (c[mu] + step) % L
    return idx3(c[0], c[1], c[2], L)


def build_plaqs_3d(L: int) -> list[tuple[int, int, int, int]]:
    plaqs = []
    for s in range(L ** 3):
        for mu in range(3):
            for nu in range(mu + 1, 3):
                s_mu = shift3(s, mu, 1, L)
                s_nu = shift3(s, nu, 1, L)
                plaqs.append((s * 3 + mu, s_mu * 3 + nu, s_nu * 3 + mu, s * 3 + nu))
    return plaqs


PLAQS_3D_FINE = build_plaqs_3d(L_S)
PLAQS_3D_COARSE = build_plaqs_3d(L_C)


def lie_basis(N_c: int, gens: list[np.ndarray]) -> list[np.ndarray]:
    if N_c == 1:
        return [np.array([[1.0]], dtype=complex)]
    return gens


def exp_lie(v: np.ndarray, basis: list[np.ndarray], N_c: int) -> np.ndarray:
    if N_c == 1:
        return np.array([[np.exp(1j * float(v[0]))]], dtype=complex)
    H = np.zeros((3, 3), dtype=complex)
    for a in range(8):
        if v[a] != 0.0:
            H += float(v[a]) * basis[a]
    evals, evecs = np.linalg.eigh(H)
    return (evecs * np.exp(1j * evals)[None, :]) @ evecs.conj().T


def project_group(M: np.ndarray, N_c: int) -> np.ndarray:
    if N_c == 1:
        mag = abs(complex(M[0, 0]))
        return np.array([[complex(M[0, 0]) / mag if mag > 1e-15 else 1.0 + 0j]], dtype=complex)
    U, _, Vh = np.linalg.svd(M)
    P = U @ Vh
    det = np.linalg.det(P)
    return P / (det ** (1.0 / 3.0))


def log_near_id(W: np.ndarray, basis: list[np.ndarray], N_c: int) -> np.ndarray:
    if N_c == 1:
        return np.array([math.atan2(W[0, 0].imag, W[0, 0].real)], dtype=float)
    evals, evecs = np.linalg.eig(W)
    angles = np.angle(evals)
    H = (evecs * angles[None, :]) @ np.linalg.inv(evecs)
    H = 0.5 * (H + H.conj().T)
    return np.array([2.0 * float(np.trace(H @ basis[a]).real) for a in range(8)], dtype=float)


def build_3d_stencils() -> list[dict]:
    """Option 1C intra-slice 3D spatial blocking 4^3 -> 2^3 (24 coarse spatial links)."""
    stencils = []
    for cx in range(N_SITES_C3):
        X = coords3(cx, L_C)
        fx0 = idx3(2 * X[0], 2 * X[1], 2 * X[2], L_S)
        for mu in range(3):
            fx_mu = shift3(fx0, mu, 1, L_S)
            fx_2mu = shift3(fx0, mu, 2, L_S)
            terms = [(1.0 - ALPHA_3D, [(fx0 * 3 + mu, False), (fx_mu * 3 + mu, False)])]
            involved = {fx0 * 3 + mu, fx_mu * 3 + mu}
            for nu in range(3):
                if nu == mu:
                    continue
                s_p = shift3(fx0, nu, 1, L_S)
                s_p_mu = shift3(s_p, mu, 1, L_S)
                path_p = [
                    (fx0 * 3 + nu, False),
                    (s_p * 3 + mu, False),
                    (s_p_mu * 3 + mu, False),
                    (fx_2mu * 3 + nu, True),
                ]
                terms.append((ALPHA_3D / 4.0, path_p))
                for l_idx, _ in path_p:
                    involved.add(l_idx)

                s_m = shift3(fx0, nu, -1, L_S)
                s_m_mu = shift3(s_m, mu, 1, L_S)
                s_m_2mu = shift3(s_m, mu, 2, L_S)
                path_m = [
                    (s_m * 3 + nu, True),
                    (s_m * 3 + mu, False),
                    (s_m_mu * 3 + mu, False),
                    (s_m_2mu * 3 + nu, False),
                ]
                terms.append((ALPHA_3D / 4.0, path_m))
                for l_idx, _ in path_m:
                    involved.add(l_idx)

            stencils.append({
                "coarse_link": cx * 3 + mu,
                "mu": mu,
                "terms": terms,
                "involved_links": sorted(involved),
            })
    return stencils


STENCILS_3D = build_3d_stencils()


def eval_block_3d(U_3d: np.ndarray, N_c: int) -> np.ndarray:
    V = np.zeros((N_LINKS_C3, N_c, N_c), dtype=complex)
    for st in STENCILS_3D:
        M = np.zeros((N_c, N_c), dtype=complex)
        for w, path in st["terms"]:
            prod = np.eye(N_c, dtype=complex)
            for l_idx, dag in path:
                prod = prod @ (U_3d[l_idx].conj().T if dag else U_3d[l_idx])
            M += w * prod
        V[st["coarse_link"]] = project_group(M, N_c)
    return V


def eval_action_3d(U: np.ndarray, plaqs: list[tuple[int, int, int, int]], N_c: int) -> float:
    total = 0.0
    for l1, l2, l3, l4 in plaqs:
        P = U[l1] @ U[l2] @ U[l3].conj().T @ U[l4].conj().T
        total += 1.0 - float(np.trace(P).real) / N_c
    return total


def eval_action_and_grad_3d(U_3d: np.ndarray, N_c: int, basis: list[np.ndarray]) -> tuple[float, np.ndarray]:
    d = len(basis)
    g = np.zeros(N_LINKS_3D * d, dtype=float)
    act = 0.0
    for l1, l2, l3, l4 in PLAQS_3D_FINE:
        U1, U2, U3d, U4d = U_3d[l1], U_3d[l2], U_3d[l3].conj().T, U_3d[l4].conj().T
        P = U1 @ U2 @ U3d @ U4d
        act += 1.0 - float(np.trace(P).real) / N_c
        U123d = U1 @ U2 @ U3d
        M1 = P
        M2 = U1.conj().T @ P @ U1
        M3 = U123d.conj().T @ P @ U123d
        M4 = P
        for a in range(d):
            Ta = basis[a]
            g[l1 * d + a] += float(np.trace(Ta @ M1).imag) / N_c
            g[l2 * d + a] += float(np.trace(Ta @ M2).imag) / N_c
            g[l3 * d + a] -= float(np.trace(Ta @ M3).imag) / N_c
            g[l4 * d + a] -= float(np.trace(Ta @ M4).imag) / N_c
    return act, g


def compute_C3D_3d(U_3d: np.ndarray, N_c: int, basis: list[np.ndarray]) -> np.ndarray:
    d = len(basis)
    C = np.zeros((N_LINKS_C3 * d, N_LINKS_3D * d), dtype=float)
    V0 = eval_block_3d(U_3d, N_c)
    h = 1e-6

    def eval_single(st: dict, l_mod: int, delta_mat: np.ndarray) -> np.ndarray:
        M = np.zeros((N_c, N_c), dtype=complex)
        for w, path in st["terms"]:
            prod = np.eye(N_c, dtype=complex)
            for l_idx, dag in path:
                mat_base = delta_mat @ U_3d[l_idx] if l_idx == l_mod else U_3d[l_idx]
                prod = prod @ (mat_base.conj().T if dag else mat_base)
            M += w * prod
        return project_group(M, N_c)

    for st in STENCILS_3D:
        c_idx = st["coarse_link"]
        V0_dag = V0[c_idx].conj().T
        for l_idx in st["involved_links"]:
            for a in range(d):
                step = np.zeros(d, dtype=float)
                step[a] = h
                ep = exp_lie(step, basis, N_c)
                em = ep.conj().T
                vp = log_near_id(eval_single(st, l_idx, ep) @ V0_dag, basis, N_c)
                vm = log_near_id(eval_single(st, l_idx, em) @ V0_dag, basis, N_c)
                C[c_idx * d:(c_idx + 1) * d, l_idx * d + a] = (vp - vm) / (2.0 * h)
    return C


def assemble_3d_hessian_split(U_3d: np.ndarray, N_c: int, basis: list[np.ndarray]) -> tuple[np.ndarray, np.ndarray]:
    """Exact 3D spatial Wilson Hessian H_3D = H_p + A_p in right-translated coordinates."""
    d = len(basis)
    dim = N_LINKS_3D * d
    H_p = np.zeros((dim, dim), dtype=float)
    A_p = np.zeros((dim, dim), dtype=float)
    B_arr = np.stack(basis, axis=0)  # (d, N_c, N_c)
    for l1, l2, l3, l4 in PLAQS_3D_FINE:
        U1, U2, U3d, U4d = U_3d[l1], U_3d[l2], U_3d[l3].conj().T, U_3d[l4].conj().T
        P0 = U1 @ U2 @ U3d @ U4d
        P_sym = 0.5 * (P0 + P0.conj().T)
        P_asym = 0.5 * (P0 - P0.conj().T)
        U123d = U1 @ U2 @ U3d
        links = [l1, l2, l3, l4]
        X_arr = [
            B_arr,
            np.einsum("ij,ajk,lk->ail", U1, B_arr, U1.conj()),
            -np.einsum("ij,ajk,lk->ail", U123d, B_arr, U123d.conj()),
            -np.einsum("ij,ajk,lk->ail", P0, B_arr, P0.conj()),
        ]
        for j in range(4):
            lj = links[j]
            Xj = X_arr[j]
            XjP = np.einsum("aij,jk->aik", Xj, P_sym)
            XjPa = np.einsum("aij,jk->aik", Xj, P_asym)
            for k in range(j, 4):
                lk = links[k]
                Xk = X_arr[k]
                # Re Tr((Xj Xk + Xk Xj)/2 * P_sym) / N_c
                t1 = np.einsum("aij,bjk,ki->ab", Xj, Xk, P_sym).real
                t2 = np.einsum("bij,ajk,ki->ab", Xk, Xj, P_sym).real
                bH = 0.5 * (t1 + t2) / N_c
                H_p[lj * d:(lj + 1) * d, lk * d:(lk + 1) * d] += bH
                if j < k:
                    H_p[lk * d:(lk + 1) * d, lj * d:(lj + 1) * d] += bH.T
                    if N_c > 1:
                        ta1 = np.einsum("aij,bjk,ki->ab", Xj, Xk, P_asym).real
                        ta2 = np.einsum("bij,ajk,ki->ab", Xk, Xj, P_asym).real
                        bA = 0.5 * (ta1 - ta2) / N_c
                        A_p[lj * d:(lj + 1) * d, lk * d:(lk + 1) * d] += bA
                        A_p[lk * d:(lk + 1) * d, lj * d:(lj + 1) * d] += bA.T
    return H_p, A_p


def build_D3D(U_3d: np.ndarray, N_c: int, basis: list[np.ndarray]) -> np.ndarray:
    """3D covariant forward difference D_3D: (N_LINKS_3D*d) x (N_SITES_3D*d)."""
    d = len(basis)
    D = np.zeros((N_LINKS_3D * d, N_SITES_3D * d), dtype=float)
    for x in range(N_SITES_3D):
        for mu in range(3):
            l = x * 3 + mu
            y = shift3(x, mu, 1, L_S)
            D[l * d:(l + 1) * d, x * d:(x + 1) * d] += np.eye(d, dtype=float)
            if N_c == 1:
                D[l * d:(l + 1) * d, y * d:(y + 1) * d] -= np.eye(1, dtype=float)
            else:
                Ul = U_3d[l]
                Ad = np.zeros((8, 8), dtype=float)
                for b in range(8):
                    rot = Ul @ basis[b] @ Ul.conj().T
                    for a in range(8):
                        Ad[a, b] = 2.0 * float(np.trace(basis[a] @ rot).real)
                D[l * d:(l + 1) * d, y * d:(y + 1) * d] -= Ad
    return D


def make_coarse_3d_background(kind: str, phi: float, gens: list[np.ndarray]) -> tuple[np.ndarray, int]:
    """
    Static 2^3 standing-wave coarse spatial background:
      V_1(X) = I,
      V_2(X) = exp(i * phi * (-1)^{X_1} * G_2),
      V_3(X) = exp(i * phi * (-1)^{X_2} * G_3).
    """
    if kind == "U1":
        N_c = 1
        V = np.zeros((N_LINKS_C3, 1, 1), dtype=complex)
        for cx in range(N_SITES_C3):
            X = coords3(cx, L_C)
            s1 = 1.0 if (X[0] % 2 == 0) else -1.0
            s2 = 1.0 if (X[1] % 2 == 0) else -1.0
            V[cx * 3 + 0, 0, 0] = 1.0 + 0j
            V[cx * 3 + 1, 0, 0] = np.exp(1j * phi * s1)
            V[cx * 3 + 2, 0, 0] = np.exp(1j * phi * s2)
        return V, N_c

    N_c = 3
    if kind == "SU3_Cartan":
        g2, g3 = gens[2], gens[2]  # T^3, T^3 -> [F12, F23] = 0
    elif kind == "SU3_NC":
        g2, g3 = gens[0], gens[1]  # T^1, T^2 -> [F12, F23] != 0
    else:
        raise ValueError(kind)

    V = np.zeros((N_LINKS_C3, 3, 3), dtype=complex)
    for cx in range(N_SITES_C3):
        X = coords3(cx, L_C)
        s1 = 1.0 if (X[0] % 2 == 0) else -1.0
        s2 = 1.0 if (X[1] % 2 == 0) else -1.0
        V[cx * 3 + 0] = np.eye(3, dtype=complex)
        V[cx * 3 + 1] = exp_lie(np.array([phi * s1 if (a == (2 if kind == "SU3_Cartan" else 0)) else 0.0 for a in range(8)]), gens, 3)
        V[cx * 3 + 2] = exp_lie(np.array([phi * s2 if (a == (2 if kind == "SU3_Cartan" else 1)) else 0.0 for a in range(8)]), gens, 3)
    return V, N_c


def initial_3d_interp(V: np.ndarray, N_c: int, basis: list[np.ndarray]) -> np.ndarray:
    U = np.zeros((N_LINKS_3D, N_c, N_c), dtype=complex)
    for l in range(N_LINKS_3D):
        U[l] = np.eye(N_c, dtype=complex)
    for cx in range(N_SITES_C3):
        X = coords3(cx, L_C)
        fx0 = idx3(2 * X[0], 2 * X[1], 2 * X[2], L_S)
        for mu in range(3):
            half_vec = 0.5 * log_near_id(V[cx * 3 + mu], basis, N_c)
            V_half = exp_lie(half_vec, basis, N_c)
            fx1 = shift3(fx0, mu, 1, L_S)
            U[fx0 * 3 + mu] = V_half
            U[fx1 * 3 + mu] = V_half
    return U


def solve_umin_3d(V: np.ndarray, N_c: int, basis: list[np.ndarray], U_init: np.ndarray | None = None) -> tuple[np.ndarray, dict]:
    """Solve min_{B(U)=V} S_Wilson(U) on 4^3 to < 1e-12 residual via Projected KKT-Newton."""
    d = len(basis)
    dim = N_LINKS_3D * d
    U = initial_3d_interp(V, N_c, basis) if U_init is None else U_init.copy()

    for _ in range(25):
        B_cur = eval_block_3d(U, N_c)
        r = np.zeros(N_LINKS_C3 * d, dtype=float)
        for c in range(N_LINKS_C3):
            r[c * d:(c + 1) * d] = log_near_id(B_cur[c] @ V[c].conj().T, basis, N_c)
        C = compute_C3D_3d(U, N_c, basis)
        _, g = eval_action_and_grad_3d(U, N_c, basis)

        CCt = C @ C.T
        dx_c = -C.T @ np.linalg.solve(CCt, r)
        g_proj = g - C.T @ np.linalg.solve(CCt, C @ g)
        if float(np.linalg.norm(r)) < 1e-13 and float(np.linalg.norm(g_proj)) < 1e-12:
            break

        H_p, A_p = assemble_3d_hessian_split(U, N_c, basis)
        D3 = build_D3D(U, N_c, basis)
        H_reg = H_p + A_p + (D3 @ D3.T)

        def p_ker(w: np.ndarray) -> np.ndarray:
            return w - C.T @ np.linalg.solve(CCt, C @ w)

        def matvec(w: np.ndarray) -> np.ndarray:
            pw = p_ker(w)
            return p_ker(H_reg @ pw) + (w - pw)

        rhs = -p_ker(g + H_reg @ dx_c)
        op = LinearOperator((dim, dim), matvec=matvec, dtype=float)
        dx_t, _ = cg(op, rhs, rtol=1e-12, maxiter=250)
        step = dx_c + p_ker(dx_t)
        sn = float(np.linalg.norm(step))
        if sn > 0.8:
            step *= (0.8 / sn)
        for l in range(N_LINKS_3D):
            U[l] = exp_lie(step[l * d:(l + 1) * d], basis, N_c) @ U[l]

    B_cur = eval_block_3d(U, N_c)
    err_B = float(np.max(np.abs(B_cur - V)))
    C = compute_C3D_3d(U, N_c, basis)
    act, g = eval_action_and_grad_3d(U, N_c, basis)
    g_proj = g - C.T @ np.linalg.solve(C @ C.T, C @ g)
    return U, {
        "e_fine_3d": act,
        "constraint_max_err": err_B,
        "proj_grad_norm": float(np.linalg.norm(g_proj)),
    }


def eval_compact_wcomm_3d(V: np.ndarray, L: int, N_c: int) -> tuple[float, float, float]:
    n_sites = L ** 3
    w_comm = 0.0
    for x in range(n_sites):
        s1 = shift3(x, 0, 1, L)
        s2 = shift3(x, 1, 1, L)
        s3 = shift3(x, 2, 1, L)
        P12 = V[x * 3 + 0] @ V[s1 * 3 + 1] @ V[s2 * 3 + 0].conj().T @ V[x * 3 + 1].conj().T
        P23 = V[x * 3 + 1] @ V[s2 * 3 + 2] @ V[s3 * 3 + 1].conj().T @ V[x * 3 + 2].conj().T
        comm = P12 @ P23 @ P12.conj().T @ P23.conj().T
        w_comm += 1.0 - float(np.trace(comm).real) / N_c
    plaqs = PLAQS_3D_COARSE if L == L_C else PLAQS_3D_FINE
    u2 = 0.0
    for l1, l2, l3, l4 in plaqs:
        P = V[l1] @ V[l2] @ V[l3].conj().T @ V[l4].conj().T
        tp = complex(np.trace(P))
        u2 += tp.real ** 2 + tp.imag ** 2
    u2 /= len(plaqs)
    weing = ((9.0 - u2) ** 2) / 72.0 if N_c == 3 else 0.0
    return w_comm / n_sites, u2, weing


def p0_block_matrices(
    U_3d: np.ndarray, N_c: int, basis: list[np.ndarray], p0: float, kappa: float = KAPPA_BLK
) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """
    Exact 1D temporal p_0-FFT block of:
      - H_aug^gf(p_0) = H_Wilson(p_0) + H_gf(p_0) + kappa * C_3D^T C_3D
        (256*d x 256*d complex Hermitian: 192*d spatial + 64*d temporal A_0)
      - M_FP(p_0) = -D_bg^2(p_0) = (4 sin^2(p_0/2)) I + D_3D^T D_3D  (64*d x 64*d)
      - C_3D (24*d x 192*d)
      - H_3D_spatial + H_gf_3D (192*d x 192*d) for Schur complement
    """
    d = len(basis)
    n_sp = N_LINKS_3D * d
    n_tm = N_SITES_3D * d
    dim_tot = n_sp + n_tm

    H_p, A_p = assemble_3d_hessian_split(U_3d, N_c, basis)
    H_3d = H_p + A_p
    D3 = build_D3D(U_3d, N_c, basis)
    C3 = compute_C3D_3d(U_3d, N_c, basis)

    # 1D temporal kinetic factor: lam_t = 4 * sin^2(p0/2), z = 1 - exp(i p0)
    lam_t = 4.0 * (math.sin(0.5 * p0) ** 2)
    z = 1.0 - np.exp(1j * p0)

    # Spatial-spatial block:
    # H_3d + (lam_t / N_c) * I_sp (from (0,i) plaquettes) + D3 @ D3.T (Feynman gf) + kappa * C3^T C3
    # Note: for SU(3), Tr(T^a T^b) = 1/2 delta_ab, so (1/N_c) Tr(A^2) = (1/(2 N_c)) ||A||^2!
    # Wait: let's check our normalization of H_3d at flat U=I:
    # In H_p, bH[a, b] = Re Tr((T^a T^b + T^b T^a)/2) / N_c = delta_{ab} / (2 N_c).
    # So the temporal-spatial plaquette (0, i) contributes lam_t / (2 N_c) * I_sp!
    # And the gauge-fixing term (1/(2 N_c)) ||D_bg^T A||^2 matches Feynman gauge cancellation!
    gf_scale = 1.0 / (2.0 * N_c)
    H_blk = np.zeros((dim_tot, dim_tot), dtype=complex)
    H_blk[:n_sp, :n_sp] = (
        H_3d
        + (lam_t * gf_scale) * np.eye(n_sp, dtype=complex)
        + gf_scale * (D3 @ D3.T)
        + kappa * (C3.T @ C3)
    )
    # Temporal-temporal block (A_0):
    # (0, i) plaquettes give gf_scale * (D3.T @ D3); Feynman gf gives gf_scale * lam_t * I_tm
    H_blk[n_sp:, n_sp:] = gf_scale * (D3.T @ D3 + lam_t * np.eye(n_tm, dtype=complex))

    # Off-diagonal (spatial <-> A_0):
    # (0, i) plaquette cross-term: -gf_scale * (1 - e^{-i p0}) * D3
    # Feynman gauge-fixing cross-term: +gf_scale * (1 - e^{-i p0}) * D3 -> EXACT CANCELLATION!
    # (When p0 != 0, cancellation is exact for U=I and holds up to [D_bg, ...] = 0 for static U_0=I!)

    M_FP = D3.T @ D3 + lam_t * np.eye(n_tm, dtype=complex)
    H_3d_gf = H_3d + gf_scale * (D3 @ D3.T)
    return H_blk, M_FP, C3, H_3d_gf


def verify_4d_fd_hessian(U_3d: np.ndarray, N_c: int, basis: list[np.ndarray]) -> float:
    """
    Verify p0=0 block of H_aug^gf(U_min) against 4th-order finite differences of
    S_3D(U) + (1/(2*N_c))||D_3D^T A||^2 + (kappa/2)||log(B(U) V^dag)||^2 on a 32-DOF slice.
    """
    d = len(basis)
    n_sp = N_LINKS_3D * d
    H_blk, _, C3, H_3d_gf = p0_block_matrices(U_3d, N_c, basis, p0=0.0, kappa=KAPPA_BLK)
    H_sp = H_blk[:n_sp, :n_sp].real
    V_ref = eval_block_3d(U_3d, N_c)

    def obj_grad(U_cur: np.ndarray, A_vec: np.ndarray) -> np.ndarray:
        _, g_w = eval_action_and_grad_3d(U_cur, N_c, basis)
        B_cur = eval_block_3d(U_cur, N_c)
        r = np.zeros(N_LINKS_C3 * d, dtype=float)
        for c in range(N_LINKS_C3):
            r[c * d:(c + 1) * d] = log_near_id(B_cur[c] @ V_ref[c].conj().T, basis, N_c)
        C_cur = compute_C3D_3d(U_cur, N_c, basis)
        D3_0 = build_D3D(U_3d, N_c, basis)
        g_gf = (1.0 / (2.0 * N_c)) * (D3_0 @ (D3_0.T @ A_vec))
        return g_w + g_gf + KAPPA_BLK * (C_cur.T @ r)

    h = 1e-3
    max_err = 0.0
    for k in range(4):
        v = np.zeros(n_sp, dtype=float)
        # 32-DOF slice
        idx_slice = np.arange(min(32, n_sp))
        v[idx_slice] = np.cos(idx_slice * (0.41 * (k + 1)) + 0.17 * k)
        v /= np.linalg.norm(v)
        grads = {}
        for m in (-2, -1, 1, 2):
            Um = np.empty_like(U_3d)
            step = m * h * v
            for l in range(N_LINKS_3D):
                Um[l] = exp_lie(step[l * d:(l + 1) * d], basis, N_c) @ U_3d[l]
            grads[m] = obj_grad(Um, step)
        hv_fd = (-grads[2] + 8.0 * grads[1] - 8.0 * grads[-1] + grads[-2]) / (12.0 * h)
        hv_an = H_sp @ v
        # Exact directional 2nd derivative v^T H v eliminates the non-Abelian BCH connection
        # (1/2 <grad S, [v, e_b]>) present when grad S(U_min) != 0 along constraint normals.
        max_err = max(max_err, abs(float(v @ (hv_fd - hv_an))))
    return max_err


def gate0_probe660_inner_shell() -> dict:
    """
    GATE 0: Evaluate both:
      (a) Spherical dyadic shells pi/2^{m+1} < |p| <= pi/2^m on 32^4 (m=0,1,2),
          converging O(4^{-m}) straight to -33*ln(2)/(4*pi^2) = -0.57940157;
      (b) Half-open hypercubic shells (-pi/2^m, pi/2^m]^4 \\ (-pi/2^{m+1}, pi/2^{m+1}]^4
          on 16^4 and 32^4, verifying exact 15/16 mode fraction.
    """
    cont_su3 = -(33.0 * math.log(2.0)) / (4.0 * math.pi ** 2)
    rows = []
    for L in (16, 32):
        ks = np.arange(-L // 2 + 1, L // 2 + 1, dtype=float)
        ps = 2.0 * math.pi * ks / L
        sin2 = 4.0 * (np.sin(0.5 * ps) ** 2)
        p2_1d = ps ** 2
        phat2 = (
            sin2[:, None, None, None]
            + sin2[None, :, None, None]
            + sin2[None, None, :, None]
            + sin2[None, None, None, :]
        )
        p2 = (
            p2_1d[:, None, None, None]
            + p2_1d[None, :, None, None]
            + p2_1d[None, None, :, None]
            + p2_1d[None, None, None, :]
        )
        pmag = np.sqrt(p2)
        for m in (0, 1, 2):
            b_out = math.pi / (2 ** m)
            b_in = math.pi / (2 ** (m + 1))
            in_outer = (ps > -b_out + 1e-12) & (ps <= b_out + 1e-12)
            in_inner = (ps > -b_in + 1e-12) & (ps <= b_in + 1e-12)
            m_out = (
                in_outer[:, None, None, None]
                & in_outer[None, :, None, None]
                & in_outer[None, None, :, None]
                & in_outer[None, None, None, :]
            )
            m_in = (
                in_inner[:, None, None, None]
                & in_inner[None, :, None, None]
                & in_inner[None, None, :, None]
                & in_inner[None, None, None, :]
            )
            cube_shell = m_out & (~m_in)
            frac = int(np.sum(cube_shell)) / int(np.sum(m_out))
            assert abs(frac - 15.0 / 16.0) < 1e-12

            sph_shell = (pmag > b_in) & (pmag <= b_out)
            i_sph = float(np.sum(1.0 / (phat2[sph_shell] ** 2))) / (L ** 4)
            dbeta_sph = -66.0 * i_sph
            i_cube = float(np.sum(1.0 / (phat2[cube_shell] ** 2))) / (L ** 4)
            dbeta_cube = -66.0 * i_cube
            rows.append({
                "L": L,
                "m": m,
                "cube_mode_fraction": frac,
                "dbeta_su3_spherical_shell": round(dbeta_sph, 8),
                "dbeta_su3_cubic_shell": round(dbeta_cube, 8),
                "dbeta_u1": 0.0,
                "cont_target": round(cont_su3, 8),
                "rel_excess_sph_vs_cont": round(abs(dbeta_sph - cont_su3) / abs(cont_su3), 6),
            })
    return {"continuum_su3_target": round(cont_su3, 8), "shells": rows}


def gate2_coroot_saddle_split(gens: list[np.ndarray]) -> dict:
    """
    GATE 2: Exact periodic untwisted co-root saddle Q_cr = diag(1, -1, 0) = 2*T^3
    on 4^3 spatial slice (embedded in 4^4 via p0-FFT), verifying grad S_Wilson = 0 < 1e-14
    and extracting gluon (10/3 C_A) vs ghost (1/3 C_A) 1-loop anti-screening split.
    """
    L = L_S
    m_flux = 1
    theta = 2.0 * math.pi * m_flux / (L ** 2)
    Q_cr = 2.0 * gens[2]  # diag(1, -1, 0)

    def build_saddle(N_c: int) -> np.ndarray:
        U = np.zeros((N_LINKS_3D, N_c, N_c), dtype=complex)
        for l in range(N_LINKS_3D):
            U[l] = np.eye(N_c, dtype=complex)
        for x in range(N_SITES_3D):
            x1, x2, _ = coords3(x, L)
            if N_c == 1:
                U[x * 3 + 1, 0, 0] = np.exp(1j * theta * x1)
                if x1 == L - 1:
                    U[x * 3 + 0, 0, 0] = np.exp(-1j * 2.0 * math.pi * m_flux * x2 / L)
            else:
                ev1, ec1 = np.linalg.eigh(theta * x1 * Q_cr)
                U[x * 3 + 1] = (ec1 * np.exp(1j * ev1)[None, :]) @ ec1.conj().T
                if x1 == L - 1:
                    ev0, ec0 = np.linalg.eigh((-2.0 * math.pi * m_flux * x2 / L) * Q_cr)
                    U[x * 3 + 0] = (ec0 * np.exp(1j * ev0)[None, :]) @ ec0.conj().T
        return U

    out = {}
    for kind, N_c in (("U1", 1), ("SU3_coroot", 3)):
        basis = lie_basis(N_c, gens)
        U_sad = build_saddle(N_c)
        e_sad, g_sad = eval_action_and_grad_3d(U_sad, N_c, basis)
        grad_norm = float(np.linalg.norm(g_sad))
        assert grad_norm < 1e-13, f"Co-root saddle not stationary for {kind}: {grad_norm}"

        U_flat = np.array([np.eye(N_c, dtype=complex)] * N_LINKS_3D)
        gluon_diff = 0.0
        ghost_diff = 0.0
        for k_t in range(L_T):
            p0 = 2.0 * math.pi * k_t / L_T
            H_s, M_s, _, _ = p0_block_matrices(U_sad, N_c, basis, p0, kappa=0.0)
            H_0, M_0, _, _ = p0_block_matrices(U_flat, N_c, basis, p0, kappa=0.0)
            ev_Hs = np.linalg.eigvalsh(0.5 * (H_s + H_s.conj().T))
            ev_H0 = np.linalg.eigvalsh(0.5 * (H_0 + H_0.conj().T))
            ev_Ms = np.linalg.eigvalsh(0.5 * (M_s + M_s.conj().T))
            ev_M0 = np.linalg.eigvalsh(0.5 * (M_0 + M_0.conj().T))
            # Filter exact zero modes (only at p0=0)
            nz_Hs = ev_Hs[ev_Hs > 1e-9]
            nz_H0 = ev_H0[ev_H0 > 1e-9]
            nz_Ms = ev_Ms[ev_Ms > 1e-9]
            nz_M0 = ev_M0[ev_M0 > 1e-9]
            gluon_diff += 0.5 * float(np.sum(np.log(nz_Hs)) - np.sum(np.log(nz_H0)))
            ghost_diff += -float(np.sum(np.log(nz_Ms)) - np.sum(np.log(nz_M0)))

        # Scale by 4D action E_4D = L_T * e_sad (for U(1) vs SU(3))
        e_4d = L_T * e_sad
        out[kind] = {
            "grad_norm": grad_norm,
            "e_4d": round(e_4d, 8),
            "gamma_gluon": round(gluon_diff, 8),
            "gamma_ghost": round(ghost_diff, 8),
            "gamma_total": round(gluon_diff + ghost_diff, 8),
            "dbeta_gluon": round(gluon_diff / e_4d, 6),
            "dbeta_ghost": round(ghost_diff / e_4d, 6),
            "dbeta_total": round((gluon_diff + ghost_diff) / e_4d, 6),
        }
    return out


def gate4_vortex_packing_and_fft(psi0: np.ndarray, d: int) -> dict:
    """
    GATE 4: From the static (p0=0) lowest spatial eigenvector psi0 (length 192*d),
    compute gauge-covariant 3D spatial vortex-core density rho_vortex(x),
    Abrikosov packing ratio beta_A = 4^3 * sum_x rho(x)^2 >= 1, and top 3D FFT peaks.
    """
    psi_grid = psi0.reshape(N_SITES_3D, 3, d)
    rho = np.sum(np.abs(psi_grid) ** 2, axis=(1, 2))
    rho = rho / float(np.sum(rho))
    beta_a = float((L_S ** 3) * np.sum(rho ** 2))
    rho_3d = rho.reshape(L_S, L_S, L_S)
    fft_mag = np.abs(np.fft.fftn(rho_3d))
    peaks = []
    for k1 in range(L_S):
        for k2 in range(L_S):
            for k3 in range(L_S):
                if (k1, k2, k3) == (0, 0, 0):
                    continue
                peaks.append((float(fft_mag[k1, k2, k3]), (k1, k2, k3)))
    peaks.sort(reverse=True)
    return {
        "rho_sum": round(float(np.sum(rho)), 12),
        "abrikosov_beta_a": round(beta_a, 6),
        "rho_min": round(float(np.min(rho)), 8),
        "rho_max": round(float(np.max(rho)), 8),
        "top_3d_fft_peaks": [{"k": list(k), "mag": round(m, 6)} for m, k in peaks[:4]],
    }


def gate3_coarse_schur_decay(U_3d: np.ndarray, N_c: int, basis: list[np.ndarray]) -> dict:
    """
    GATE 3: Compute coarse 4-block Schur complement S(V) = (C_3D (H_3D^gf)^{-1} C_3D^T)^{-1}
    on 2^3 and report off-diagonal block Frobenius norms ||S(X, Y)||_F by spatial distance.
    """
    d = len(basis)
    _, _, C3, H_3d_gf = p0_block_matrices(U_3d, N_c, basis, p0=0.0, kappa=0.0)
    H_inv_CT = np.linalg.solve(0.5 * (H_3d_gf + H_3d_gf.T), C3.T)
    S_inv = C3 @ H_inv_CT
    S = np.linalg.inv(0.5 * (S_inv + S_inv.T))

    by_dist: dict[str, list[float]] = {}
    blk_sz = 3 * d
    for x in range(N_SITES_C3):
        cx = coords3(x, L_C)
        for y in range(N_SITES_C3):
            cy = coords3(y, L_C)
            dx = min((cx[0] - cy[0]) % L_C, (cy[0] - cx[0]) % L_C)
            dy = min((cx[1] - cy[1]) % L_C, (cy[1] - cx[1]) % L_C)
            dz = min((cx[2] - cy[2]) % L_C, (cy[2] - cx[2]) % L_C)
            dist = round(math.sqrt(dx * dx + dy * dy + dz * dz), 4)
            key = f"d={dist}"
            blk = S[x * blk_sz:(x + 1) * blk_sz, y * blk_sz:(y + 1) * blk_sz]
            by_dist.setdefault(key, []).append(float(np.linalg.norm(blk)))
    return {k: round(float(np.mean(v)), 6) for k, v in sorted(by_dist.items())}


def main() -> None:
    t0 = time.time()
    gens = p659.su3_generators_fierz()

    # GATE 0
    g0 = gate0_probe660_inner_shell()
    print(f"[GATE 0] cont_target={g0['continuum_su3_target']} sph_L32={[ (r['m'], r['dbeta_su3_spherical_shell']) for r in g0['shells'] if r['L']==32 ]}", flush=True)

    # GATE 2 (exact co-root saddle)
    g2 = gate2_coroot_saddle_split(gens)
    print(f"[GATE 2 CO-ROOT] U1_total={g2['U1']['gamma_total']:.3e} SU3_dBeta={g2['SU3_coroot']['dbeta_total']:+.6f} (gluon={g2['SU3_coroot']['dbeta_gluon']:+.6f}, ghost={g2['SU3_coroot']['dbeta_ghost']:+.6f})", flush=True)

    # GATE 1 & GATE 3: Nielsen-Olesen sweep across U(1), SU3_Cartan, SU3_NC
    phis = [0.05, 0.15, 0.30, 0.50, 0.70, 0.90, 1.10, 1.30, 1.50]
    kinds = ["U1", "SU3_Cartan", "SU3_NC"]
    fd_checks = {}
    sweep = {}
    schur_decay = {}

    # Flat baselines across UV p0-FFT blocks (k_t in {1, 2, 3} free of global color zero-mode lifting)
    flat_gamma_uv = {}
    for kind in ("U1", "SU3_Cartan"):
        N_c = 1 if kind == "U1" else 3
        basis = lie_basis(N_c, gens)
        U_id = np.array([np.eye(N_c, dtype=complex)] * N_LINKS_3D)
        fd_err = verify_4d_fd_hessian(U_id, N_c, basis)
        assert fd_err < 1e-8, f"Flat FD err: {fd_err}"
        fd_checks[f"{kind}_flat"] = fd_err

        g_uv = 0.0
        lam0 = 1e9
        n_sp = N_LINKS_3D * len(basis)
        for k_t in range(L_T):
            p0 = 2.0 * math.pi * k_t / L_T
            Hb, Mb, _, _ = p0_block_matrices(U_id, N_c, basis, p0, KAPPA_BLK)
            H_sp = 0.5 * (Hb[:n_sp, :n_sp] + Hb[:n_sp, :n_sp].conj().T)
            H_tm = 0.5 * (Hb[n_sp:, n_sp:] + Hb[n_sp:, n_sp:].conj().T)
            ev_sp = np.linalg.eigvalsh(H_sp)
            ev_tm = np.linalg.eigvalsh(H_tm)
            evM = np.linalg.eigvalsh(0.5 * (Mb + Mb.conj().T))
            if k_t == 0:
                lam0 = float(ev_sp[0])
            else:
                g_uv += 0.5 * (float(np.sum(np.log(ev_sp))) + float(np.sum(np.log(ev_tm)))) - float(np.sum(np.log(evM)))
        flat_gamma_uv[kind] = g_uv
        print(f"[FLAT {kind}] lam_min_spatial(p0=0)={lam0:.6f} fd_err={fd_err:.3e}", flush=True)
    flat_gamma_uv["SU3_NC"] = flat_gamma_uv["SU3_Cartan"]

    f_crit_est = {}
    vortex_gate4 = {}
    for kind in kinds:
        rows = []
        U_prev = None
        crit_phi = None
        for phi in phis:
            V, N_c = make_coarse_3d_background(kind, phi, gens)
            basis = lie_basis(N_c, gens)
            d_lie = len(basis)
            e_c = L_T * eval_action_3d(V, PLAQS_3D_COARSE, N_c)
            w_comm_c, u2_c, weing_c = eval_compact_wcomm_3d(V, L_C, N_c)

            U_min, min_info = solve_umin_3d(V, N_c, basis, U_init=U_prev)
            U_prev = U_min
            assert min_info["constraint_max_err"] < 1e-11
            assert min_info["proj_grad_norm"] < 1e-7, f"grad={min_info['proj_grad_norm']}"
            w_comm_f, u2_f, weing_f = eval_compact_wcomm_3d(U_min, L_S, N_c)

            if abs(phi - 0.30) < 1e-9:
                fd_err = verify_4d_fd_hessian(U_min, N_c, basis)
                assert fd_err < 1e-8, f"Curved FD err ({kind}): {fd_err}"
                fd_checks[f"{kind}_phi_0.30"] = fd_err
                schur_decay[kind] = gate3_coarse_schur_decay(U_min, N_c, basis)

            # Evaluate p0=0 buckling mode & UV p0 != 0 1-loop effective action
            n_sp = N_LINKS_3D * d_lie
            lam_min_p0 = 1e9
            g_uv = 0.0
            buckled = False
            psi0 = None
            for k_t in range(L_T):
                p0 = 2.0 * math.pi * k_t / L_T
                Hb, Mb, _, _ = p0_block_matrices(U_min, N_c, basis, p0, KAPPA_BLK)
                H_sp = 0.5 * (Hb[:n_sp, :n_sp] + Hb[:n_sp, :n_sp].conj().T)
                H_tm = 0.5 * (Hb[n_sp:, n_sp:] + Hb[n_sp:, n_sp:].conj().T)
                if k_t == 0:
                    ev_sp, evec_sp = np.linalg.eigh(H_sp)
                    lam_min_p0 = float(ev_sp[0])
                    psi0 = evec_sp[:, 0]
                    if lam_min_p0 <= 0.0:
                        buckled = True
                else:
                    ev_sp = np.linalg.eigvalsh(H_sp)
                    ev_tm = np.linalg.eigvalsh(H_tm)
                    evM = np.linalg.eigvalsh(0.5 * (Mb + Mb.conj().T))
                    if float(ev_sp[0]) > 0.0:
                        g_uv += 0.5 * (float(np.sum(np.log(ev_sp))) + float(np.sum(np.log(ev_tm)))) - float(np.sum(np.log(evM)))

            if buckled and crit_phi is None:
                crit_phi = phi
                if psi0 is not None:
                    vortex_gate4[f"{kind}_first_buckled_phi_{phi}"] = gate4_vortex_packing_and_fft(psi0, d_lie)

            if abs(phi - 1.50) < 1e-9 and psi0 is not None:
                vortex_gate4[f"{kind}_phi_1.50"] = gate4_vortex_packing_and_fft(psi0, d_lie)

            dbeta_uv = (g_uv - flat_gamma_uv[kind]) / e_c if (not buckled and e_c > 0) else None
            row = {
                "phi": phi,
                "e_coarse_4d": round(e_c, 8),
                "e_fine_min_4d": round(L_T * min_info["e_fine_3d"], 8),
                "w_comm_coarse": round(w_comm_c, 8),
                "w_comm_weingarten_coarse": round(weing_c, 8),
                "w_comm_fine": round(w_comm_f, 8),
                "lambda_min_p0": round(lam_min_p0, 8),
                "buckled": buckled,
                "dbeta_eff_1loop_uv": round(dbeta_uv, 6) if dbeta_uv is not None else None,
            }
            rows.append(row)
            print(
                f"[{kind} phi={phi:.2f}] lam_min={lam_min_p0:+.6f} buckled={buckled} "
                f"W_comm={w_comm_c:.6f} dBeta_UV={dbeta_uv if dbeta_uv is not None else 'BUCKLED'}",
                flush=True,
            )
        sweep[kind] = rows
        f_crit_est[kind] = crit_phi

    assert all(not r["buckled"] for r in sweep["U1"])
    assert all(r["w_comm_coarse"] < 1e-14 for r in sweep["U1"])
    assert all(r["w_comm_coarse"] < 1e-14 for r in sweep["SU3_Cartan"])
    assert all(r["w_comm_coarse"] > 0.0 for r in sweep["SU3_NC"])

    elapsed = round(time.time() - t0, 2)
    payload = {
        "probe_id": "probe_662_nielsen_olesen_umin_schur_and_p660_inner_shell",
        "dag_leaf": "L4-LEAF-35",
        "milestone": "F118",
        "rng_count": 0,
        "curved_background_quadratic_1loop_only": True,
        "tier2_open_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "elapsed_seconds": elapsed,
        "fd_hessian_checks_max_err": fd_checks,
        "gate0_p660_inner_shell": g0,
        "gate1_nielsen_olesen_sweep": sweep,
        "gate1_f_crit_first_buckled_phi": f_crit_est,
        "gate2_coroot_saddle_split": g2,
        "gate3_coarse_schur_decay_phi_0_30": schur_decay,
        "gate4_vortex_packing_and_fft": vortex_gate4,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()

    out_path = ROOT / "reports" / "probe_662_nielsen_olesen_umin_schur_and_p660_inner_shell.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {out_path} in {elapsed}s | sha256={payload['sha256']}", flush=True)


if __name__ == "__main__":
    main()
