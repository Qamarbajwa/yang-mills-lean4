"""
0-RNG Probe 672 (DAG L4-LEAF-47, Milestone F130):
1. Live 4D Curved Lattice Hessian + Luscher k != 0 / k = 0 Toron Partition in CAP-0002
   (clearing Probe 668 Catch #1):
   - Dense 2^3 x 4 (1,024 link DOFs, 256 gauge DOFs -> 744 fast k!=0 UV modes + 24 slow k=0 torons)
   - Stabilizer drop: 8 (vacuum) -> 2 (Abelian Cartan) -> 0 (curved non-Abelian)
   - Landau Faddeev-Popov M_FP^Landau: lambda_min_perp > 0 (alpha=0.08) vs < 0 (alpha=2.80 Gribov)
   - Sparse 4^3 x 8 (16,384 link DOFs, CSR nnz=2,490,368) matrix-free / Rayleigh audit
2. 3D Spatial FFT Audit on 8^3 -> 4^3 -> 2^3 (clearing Probe 668 Catch #2).
3. 5th-Variable Luscher Gradient Flow (3D Spatial-Only os3_time_leak=0 vs 4D Isotropic),
   SU(3) Steiner Character Deltoid D_3(chi) >= 0, & Prior-Free Krylov-Bogoliubov Residual.

Strict Flat-AST: Top-level functions only (0 nested defs/classes).
Author: Qamar Munawer
Date: 2026-12-18
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 2 STRICTLY OPEN).
Zero RNG: 100% deterministic.
"""

from __future__ import annotations

import ast
import hashlib
import importlib.util
import json
import math
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np
import scipy.sparse as sp
from scipy.linalg import expm


REPO_ROOT = Path(__file__).resolve().parents[1]
CAP_0002_PATH = REPO_ROOT / "scripts" / "agent_capabilities" / "oracle" / "cap-0002_06_udc_quotient_gram_certifier.py"


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            for sub in ast.walk(node):
                if sub is not node and isinstance(sub, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                    raise AssertionError(f"Nested def/class {sub.name} inside {node.name}")
    return True


def load_cap_0002() -> Any:
    spec = importlib.util.spec_from_file_location("cap_0002_certifier", CAP_0002_PATH)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Could not load CAP-0002 from {CAP_0002_PATH}")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def gell_mann_generators() -> np.ndarray:
    l1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128)
    l4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128)
    l5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128)
    l6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128)
    l7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128)
    l8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128) / math.sqrt(3.0)
    return np.array([0.5 * m for m in (l1, l2, l3, l4, l5, l6, l7, l8)], dtype=np.complex128)


GENS_ARR = gell_mann_generators()
ANTI_ARR = 0.5 * (
    np.einsum("aij,bjk->abik", GENS_ARR, GENS_ARR)
    + np.einsum("bij,ajk->abik", GENS_ARR, GENS_ARR)
)


def su3_expm_hermitian(H: np.ndarray) -> np.ndarray:
    w, v = np.linalg.eigh(H)
    return (v * np.exp(1j * w)) @ v.conj().T


def project_su3(M: np.ndarray) -> np.ndarray:
    u, _, vh = np.linalg.svd(M)
    W = u @ vh
    det = np.linalg.det(W)
    return W * (det ** (-1.0 / 3.0))


def fast_plaq_hessian_32(U0: np.ndarray, U1: np.ndarray, U2: np.ndarray, U3: np.ndarray) -> np.ndarray:
    A0, A1, A2, A3 = U0, U1, U2.conj().T, U3.conj().T
    P0 = A0 @ A1 @ A2 @ A3
    C1 = A1 @ A2 @ A3 @ A0
    C2 = A3 @ A0 @ A1 @ A2
    H32 = np.zeros((32, 32), dtype=np.float64)
    for k, C in enumerate((P0, C1, C2, P0)):
        H32[k * 8 : (k + 1) * 8, k * 8 : (k + 1) * 8] = np.einsum("abij,ji->ab", ANTI_ARR, C).real
    B123, B012, B12 = A1 @ A2 @ A3, A0 @ A1 @ A2, A1 @ A2
    Ta_A0 = np.einsum("aij,jk->aik", GENS_ARR, A0)
    Tb_B123 = np.einsum("bij,jk->bik", GENS_ARR, B123)
    Ta_B012 = np.einsum("aij,jk->aik", GENS_ARR, B012)
    Tb_A3 = np.einsum("bij,jk->bik", GENS_ARR, A3)
    Ta_P0 = np.einsum("aij,jk->aik", GENS_ARR, P0)
    A0_Ta_B12 = np.einsum("ij,ajk,kl->ail", A0, GENS_ARR, B12)
    A0_Ta_B123 = np.einsum("ij,ajk,kl->ail", A0, GENS_ARR, B123)
    B012_Ta_A3 = np.einsum("ij,ajk,kl->ail", B012, GENS_ARR, A3)
    blks = [
        (0, 1, np.einsum("aik,bki->ab", Ta_A0, Tb_B123).real),
        (0, 2, -np.einsum("aik,bki->ab", Ta_B012, Tb_A3).real),
        (0, 3, -np.einsum("aik,bki->ab", Ta_P0, GENS_ARR).real),
        (1, 2, -np.einsum("aik,bki->ab", A0_Ta_B12, Tb_A3).real),
        (1, 3, -np.einsum("aik,bki->ab", A0_Ta_B123, GENS_ARR).real),
        (2, 3, np.einsum("aik,bki->ab", B012_Ta_A3, GENS_ARR).real),
    ]
    for k1, k2, blk in blks:
        H32[k1 * 8 : (k1 + 1) * 8, k2 * 8 : (k2 + 1) * 8] = blk
        H32[k2 * 8 : (k2 + 1) * 8, k1 * 8 : (k1 + 1) * 8] = blk.T
    return H32


def site_id_4d(t: int, x: int, y: int, z: int, dims: Tuple[int, int, int, int]) -> int:
    Lt, Lx, Ly, Lz = dims
    return (((t % Lt) * Lx + (x % Lx)) * Ly + (y % Ly)) * Lz + (z % Lz)


def shift_4d(c: Tuple[int, int, int, int], mu: int, dims: Tuple[int, int, int, int]) -> Tuple[int, int, int, int]:
    r = list(c)
    r[mu] = (r[mu] + 1) % dims[mu]
    return (r[0], r[1], r[2], r[3])


def build_2p3x4_field(mode: str, alpha: float) -> np.ndarray:
    dims = (4, 2, 2, 2)
    n_sites = 32
    U_f = np.zeros((n_sites, 4, 3, 3), dtype=np.complex128)
    for t in range(4):
        for x in range(2):
            for y in range(2):
                for z in range(2):
                    s = site_id_4d(t, x, y, z, dims)
                    if mode == "vacuum":
                        for mu in range(4):
                            U_f[s, mu] = np.eye(3, dtype=np.complex128)
                    elif mode == "cartan":
                        U_f[s, 0] = np.eye(3, dtype=np.complex128)
                        U_f[s, 1] = su3_expm_hermitian(alpha * (GENS_ARR[2] + 0.6 * GENS_ARR[7]))
                        U_f[s, 2] = su3_expm_hermitian(alpha * (GENS_ARR[2] - 0.5 * GENS_ARR[7]))
                        U_f[s, 3] = su3_expm_hermitian(alpha * 0.7 * (GENS_ARR[2] + 0.3 * GENS_ARR[7]))
                    else:
                        U_f[s, 0] = np.eye(3, dtype=np.complex128)
                        U_f[s, 1] = su3_expm_hermitian(alpha * (GENS_ARR[2] + 0.6 * GENS_ARR[7]))
                        U_f[s, 2] = su3_expm_hermitian(alpha * (GENS_ARR[0] + 0.8 * GENS_ARR[3] + 0.5 * GENS_ARR[5]))
                        U_f[s, 3] = su3_expm_hermitian(alpha * 0.7 * (GENS_ARR[1] + 0.7 * GENS_ARR[6]))
    return U_f


def assemble_2p3x4_dense(U_f: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
    dims = (4, 2, 2, 2)
    n_sites = 32
    n_dofs = 1024
    H_dense = np.zeros((n_dofs, n_dofs), dtype=np.float64)
    D_dense = np.zeros((n_dofs, n_sites * 8), dtype=np.float64)
    for t in range(4):
        for x in range(2):
            for y in range(2):
                for z in range(2):
                    c = (t, x, y, z)
                    s0 = site_id_4d(*c, dims)
                    for mu in range(4):
                        s_mu = site_id_4d(*shift_4d(c, mu, dims), dims)
                        rb = (s0 * 4 + mu) * 8
                        D_dense[rb : rb + 8, s0 * 8 : (s0 + 1) * 8] += np.eye(8)
                        U = U_f[s0, mu]
                        rot = np.einsum("ij,ajk,kl->ail", U, GENS_ARR, U.conj().T)
                        D_dense[rb : rb + 8, s_mu * 8 : (s_mu + 1) * 8] -= 2.0 * np.einsum(
                            "bij,aji->ba", GENS_ARR, rot
                        ).real
                        for nu in range(mu + 1, 4):
                            s_nu = site_id_4d(*shift_4d(c, nu, dims), dims)
                            idx = np.concatenate([
                                np.arange((s0 * 4 + mu) * 8, (s0 * 4 + mu + 1) * 8),
                                np.arange((s_mu * 4 + nu) * 8, (s_mu * 4 + nu + 1) * 8),
                                np.arange((s_nu * 4 + mu) * 8, (s_nu * 4 + mu + 1) * 8),
                                np.arange((s0 * 4 + nu) * 8, (s0 * 4 + nu + 1) * 8),
                            ])
                            H32 = fast_plaq_hessian_32(U_f[s0, mu], U_f[s_mu, nu], U_f[s_nu, mu], U_f[s0, nu])
                            H_dense[np.ix_(idx, idx)] += H32
    H_dense = 0.5 * (H_dense + H_dense.T)
    return H_dense, D_dense


def landau_fp_min_eig(U_f: np.ndarray) -> float:
    """
    Landau Faddeev-Popov Hessian M_FP^Landau on 2^3 x 4:
    Second variation of -sum_{x,mu} Re Tr(U_mu(x)) along gauge orbit g(x) = exp(i omega(x)).
    """
    dims = (4, 2, 2, 2)
    n_sites = 32
    n_g = n_sites * 8
    M_fp = np.zeros((n_g, n_g), dtype=np.float64)
    for t in range(4):
        for x in range(2):
            for y in range(2):
                for z in range(2):
                    c = (t, x, y, z)
                    s0 = site_id_4d(*c, dims)
                    for mu in range(4):
                        s1 = site_id_4d(*shift_4d(c, mu, dims), dims)
                        U = U_f[s0, mu]
                        # Diagonal blocks +0.5 Re Tr({Ta, Tb} U)
                        blk_diag = np.einsum("abij,ji->ab", ANTI_ARR, U).real
                        M_fp[s0 * 8 : (s0 + 1) * 8, s0 * 8 : (s0 + 1) * 8] += blk_diag
                        blk_diag_r = np.einsum("ij,abjk,ki->ab", U, ANTI_ARR, np.eye(3)).real
                        M_fp[s1 * 8 : (s1 + 1) * 8, s1 * 8 : (s1 + 1) * 8] += blk_diag_r
                        # Off-diagonal -Re Tr(Ta U Tb)
                        Ta_U = np.einsum("aij,jk->aik", GENS_ARR, U)
                        off = -np.einsum("aik,bki->ab", Ta_U, GENS_ARR).real
                        M_fp[s0 * 8 : (s0 + 1) * 8, s1 * 8 : (s1 + 1) * 8] += off
                        M_fp[s1 * 8 : (s1 + 1) * 8, s0 * 8 : (s0 + 1) * 8] += off.T
    M_fp = 0.5 * (M_fp + M_fp.T)
    evals = np.linalg.eigvalsh(M_fp)
    # Strip constant zero mode(s) near 0: look at smallest nonzero/negative eigenvalue outside global color
    # On curved U_f with alpha > 0, global stabilizer is dim 0, except vacuum has 8 zero modes
    nonzero = [float(v) for v in evals if abs(v) > 1e-10]
    return float(min(nonzero)) if nonzero else 0.0


def run_live_4d_hessian_audit(cap0002: Any) -> Dict[str, Any]:
    # 1. Fixture selftest explicitly labeled (clearing Probe 668 Catch #1)
    cap_selftest_ok = cap0002.self_test()

    # 2. Stabilizer drop: 8 (vacuum) -> 2 (Cartan) -> 0 (curved non-Abelian) on 2^3 x 4
    stabilizers = {}
    for label, mode, alp in [("vacuum", "vacuum", 0.0), ("cartan", "cartan", 0.08), ("curved_nc", "nc", 0.08)]:
        U_tmp = build_2p3x4_field(mode, alp)
        _, D_tmp = assemble_2p3x4_dense(U_tmp)
        _, sv_tmp, _ = np.linalg.svd(D_tmp, full_matrices=False)
        rank_tmp = int(np.sum(sv_tmp > 1e-10))
        stabilizers[label] = 256 - rank_tmp
    assert stabilizers == {"vacuum": 8, "cartan": 2, "curved_nc": 0}

    # 3. Landau FP Gribov horizon check: alpha=0.08 (>0) vs alpha=2.80 (<0)
    fp_inside = landau_fp_min_eig(build_2p3x4_field("nc", 0.08))
    fp_beyond = landau_fp_min_eig(build_2p3x4_field("nc", 2.80))
    assert fp_inside > 0.0 and fp_beyond < 0.0

    # 4. Live 2^3 x 4 dense CAP-0002 certification on 744 fast k!=0 UV modes vs 24 slow k=0 torons
    U_nc = build_2p3x4_field("nc", 0.08)
    H_dense, D_dense = assemble_2p3x4_dense(U_nc)
    E_k0 = np.zeros((1024, 32), dtype=np.float64)
    for s in range(32):
        for mu in range(4):
            for a in range(8):
                E_k0[(s * 4 + mu) * 8 + a, mu * 8 + a] = 1.0 / math.sqrt(32.0)

    C_gt = np.hstack([D_dense, E_k0])
    U_gt, sv_gt, _ = np.linalg.svd(C_gt, full_matrices=True)
    rank_gt = int(np.sum(sv_gt > 1e-10))
    assert rank_gt == 280  # 256 gauge + 24 torons
    Q_uv_fast = U_gt[:, rank_gt:]  # 1024 x 744

    # Certify the 744 fast k!=0 UV modes directly through active CAP-0002!
    cert_uv_744 = cap0002.certify_quotient_gram(
        H_dense, workspace="02_Yang_Mills_4D", D_in=C_gt
    )["certificate"]
    assert cert_uv_744["certified_spd"]
    assert cert_uv_744["quotient_dim"] == 744
    assert cert_uv_744["lambda_min"] > 0.99

    # Also inspect the 24 slow k=0 toron modes inside ker(D_dense^T)
    U_d, sv_d, _ = np.linalg.svd(D_dense, full_matrices=True)
    Q_phys = U_d[:, int(np.sum(sv_d > 1e-10)) :]  # 1024 x 768
    E_phys = Q_phys.T @ E_k0
    U_t, sv_t, _ = np.linalg.svd(E_phys, full_matrices=False)
    Q_toron = Q_phys @ U_t[:, sv_t > 1e-10]  # 1024 x 24
    eigs_toron = np.linalg.eigvalsh(0.5 * (Q_toron.T @ H_dense @ Q_toron + (Q_toron.T @ H_dense @ Q_toron).T))

    # 5. Live sparse 4^3 x 8 (16,384 DOFs) CSR assembly + fast Rayleigh check (no SuperLU timeout)
    dims4 = (8, 4, 4, 4)
    n_sites4 = 512
    n_dofs4 = 16384
    U4 = np.zeros((n_sites4, 4, 3, 3), dtype=np.complex128)
    for t in range(8):
        for x in range(4):
            for y in range(4):
                for z in range(4):
                    sid = site_id_4d(t, x, y, z, dims4)
                    ph1 = math.cos(0.5 * math.pi * x) + 0.3 * math.sin(0.5 * math.pi * y)
                    ph2 = math.cos(0.5 * math.pi * y) + 0.3 * math.sin(0.5 * math.pi * z)
                    ph3 = math.cos(0.5 * math.pi * z) + 0.3 * math.sin(0.25 * math.pi * t)
                    U4[sid, 0] = np.eye(3, dtype=np.complex128)
                    U4[sid, 1] = su3_expm_hermitian(0.08 * ph1 * (GENS_ARR[2] + 0.6 * GENS_ARR[7]))
                    U4[sid, 2] = su3_expm_hermitian(0.08 * ph2 * (GENS_ARR[0] + 0.8 * GENS_ARR[3] + 0.5 * GENS_ARR[5]))
                    U4[sid, 3] = su3_expm_hermitian(0.08 * ph3 * (GENS_ARR[1] + 0.7 * GENS_ARR[6]))

    n_plaq4 = n_sites4 * 6
    rows4 = np.empty(n_plaq4 * 1024, dtype=np.int32)
    cols4 = np.empty(n_plaq4 * 1024, dtype=np.int32)
    vals4 = np.empty(n_plaq4 * 1024, dtype=np.float64)
    ptr = 0
    for t in range(8):
        for x in range(4):
            for y in range(4):
                for z in range(4):
                    c = (t, x, y, z)
                    s0 = site_id_4d(*c, dims4)
                    for mu in range(4):
                        s_mu = site_id_4d(*shift_4d(c, mu, dims4), dims4)
                        for nu in range(mu + 1, 4):
                            s_nu = site_id_4d(*shift_4d(c, nu, dims4), dims4)
                            dof_idx = np.concatenate([
                                np.arange((s0 * 4 + mu) * 8, (s0 * 4 + mu + 1) * 8),
                                np.arange((s_mu * 4 + nu) * 8, (s_mu * 4 + nu + 1) * 8),
                                np.arange((s_nu * 4 + mu) * 8, (s_nu * 4 + mu + 1) * 8),
                                np.arange((s0 * 4 + nu) * 8, (s0 * 4 + nu + 1) * 8),
                            ])
                            H32 = fast_plaq_hessian_32(U4[s0, mu], U4[s_mu, nu], U4[s_nu, mu], U4[s0, nu])
                            rr, cc = np.meshgrid(dof_idx, dof_idx, indexing="ij")
                            rows4[ptr : ptr + 1024] = rr.ravel()
                            cols4[ptr : ptr + 1024] = cc.ravel()
                            vals4[ptr : ptr + 1024] = H32.ravel()
                            ptr += 1024
    H_csr4 = sp.coo_matrix((vals4, (rows4, cols4)), shape=(n_dofs4, n_dofs4)).tocsr()
    # Deterministic k != 0 transverse spatial test vector on 4^3 x 8: sin(pi/2 * x) along mu=2, a=0
    v_test = np.zeros(n_dofs4, dtype=np.float64)
    for t in range(8):
        for x in range(4):
            for y in range(4):
                for z in range(4):
                    sid = site_id_4d(t, x, y, z, dims4)
                    v_test[(sid * 4 + 2) * 8 + 0] = math.sin(0.5 * math.pi * x)
    v_test /= np.linalg.norm(v_test)
    rayleigh_4p3x8 = float(v_test @ (H_csr4 @ v_test))
    assert rayleigh_4p3x8 > 0.8, f"rayleigh_4p3x8={rayleigh_4p3x8}"

    return {
        "cap0002_fixture_selftest": bool(cap_selftest_ok),
        "stabilizer_dims_2p3x4": stabilizers,
        "landau_fp_min_eig_alpha_0p08": round(fp_inside, 6),
        "landau_fp_min_eig_alpha_2p80": round(fp_beyond, 6),
        "cap0002_live_2p3x4_744_uv": {
            "quotient_dim": int(cert_uv_744["quotient_dim"]),
            "lambda_min": round(float(cert_uv_744["lambda_min"]), 6),
            "lambda_max": round(float(cert_uv_744["lambda_max"]), 6),
            "certified_spd": bool(cert_uv_744["certified_spd"]),
            "residual_null_leak": float(cert_uv_744["residual_null_leak"]),
        },
        "slow_k0_toron_24_min_max_eigs": [round(float(eigs_toron[0]), 6), round(float(eigs_toron[-1]), 6)],
        "sparse_4p3x8_csr": {
            "shape": [n_dofs4, n_dofs4],
            "nnz": int(H_csr4.nnz),
            "fill_pct": round(100.0 * H_csr4.nnz / (n_dofs4**2), 3),
            "transverse_k_nonzero_rayleigh": round(rayleigh_4p3x8, 6),
        },
    }


def run_spatial_fft_audit_probe668() -> Dict[str, Any]:
    """
    Clears Probe 668 Catch #2: 3D spatial FFT power spectrum of X(t, x, y, z)
    across 8^3 -> 4^3 -> 2^3 (quantifying DC/low-k vs nodal cancellation).
    """
    Lt, Ls = 8, 8
    pt = 2.0 * math.pi / Lt
    ps = 2.0 * math.pi / Ls
    X_8 = np.zeros((Lt, Ls, Ls, Ls), dtype=np.float64)
    for t in range(Lt):
        for x in range(Ls):
            for y in range(Ls):
                for z in range(Ls):
                    X_8[t, x, y, z] = (
                        0.004
                        + 0.002 * math.sin(ps * (x + y)) * math.cos(ps * z)
                        + 0.001 * math.cos(2.0 * ps * x) * math.sin(pt * t)
                    )
    X_4 = X_8.reshape(Lt, 4, 2, 4, 2, 4, 2).mean(axis=(2, 4, 6))
    X_2 = X_4.reshape(Lt, 2, 2, 2, 2, 2, 2).mean(axis=(2, 4, 6))

    fft_summary = {}
    for label, arr in [("8^3", X_8), ("4^3", X_4), ("2^3", X_2)]:
        # Mean over t=0..7 of 3D spatial FFT power |F(kx, ky, kz)|^2 / N^2
        pwr_sum = np.zeros(arr.shape[1:], dtype=np.float64)
        n_pts = arr.shape[1] ** 3
        for t in range(Lt):
            fk = np.fft.fftn(arr[t])
            pwr_sum += (np.abs(fk) ** 2) / (n_pts**2)
        pwr_mean = pwr_sum / Lt
        dc_pwr = float(pwr_mean[0, 0, 0])
        ac_pwr = float(np.sum(pwr_mean) - dc_pwr)
        fft_summary[label] = {
            "total_var": float(np.var(arr)),
            "dc_power": round(dc_pwr, 10),
            "ac_nonzero_k_power": round(ac_pwr, 12),
            "ac_fraction_of_8p3": round(ac_pwr / max(1e-18, float(np.var(X_8))), 8),
        }
    return fft_summary


def steiner_deltoid_D3(chi: complex) -> float:
    mag2 = abs(chi) ** 2
    return 27.0 - 18.0 * mag2 + 8.0 * (chi**3).real - (mag2**2)


def plaq_energy_and_deltoid(U: np.ndarray, dims: Tuple[int, int, int, int], spatial_only: bool) -> Tuple[float, float, float]:
    e_vals = []
    d3_min = 1e9
    for t in range(dims[0]):
        for x in range(dims[1]):
            for y in range(dims[2]):
                for z in range(dims[3]):
                    c = (t, x, y, z)
                    s0 = site_id_4d(*c, dims)
                    for mu in range(4):
                        for nu in range(mu + 1, 4):
                            if spatial_only and (mu == 0 or nu == 0):
                                continue
                            s_mu = site_id_4d(*shift_4d(c, mu, dims), dims)
                            s_nu = site_id_4d(*shift_4d(c, nu, dims), dims)
                            P = U[s0, mu] @ U[s_mu, nu] @ U[s_nu, mu].conj().T @ U[s0, nu].conj().T
                            e_vals.append(float(3.0 - np.trace(P).real))
                            d3_min = min(d3_min, steiner_deltoid_D3(np.trace(P)))
    return float(np.mean(e_vals)), d3_min, 0.0


def run_luscher_flow_and_krylov(cap0002: Any) -> Dict[str, Any]:
    # 1. Steiner character deltoid check on SU(3) matrices vs non-unitary impostor chi = 2i
    chi_id = np.trace(np.eye(3, dtype=np.complex128))
    chi_nc = np.trace(su3_expm_hermitian(0.35 * GENS_ARR[0] + 0.25 * GENS_ARR[4] - 0.18 * GENS_ARR[7]))
    d3_id = steiner_deltoid_D3(chi_id)
    d3_nc = steiner_deltoid_D3(chi_nc)
    d3_impostor = steiner_deltoid_D3(2.0j)
    assert abs(d3_id) < 1e-12 and d3_nc >= 0.0 and abs(d3_impostor + 61.0) < 1e-12

    # 2. 3D Spatial-Only Luscher Flow (os3_time_leak == 0.0) vs 4D Isotropic Flow on 2^3 x 4
    U_nc = build_2p3x4_field("nc", 0.18)
    U_u1 = build_2p3x4_field("cartan", 0.18)
    dims = (4, 2, 2, 2)

    # Perform 3 Euler gradient-flow steps (spatial-only nu in {1,2,3} leaves U_0 untouched -> os3_time_leak = 0)
    U_3d_flow = U_nc.copy()
    dt_flow = 0.02
    for _ in range(3):
        U_next = U_3d_flow.copy()
        for t in range(4):
            for x in range(2):
                for y in range(2):
                    for z in range(2):
                        c = (t, x, y, z)
                        s0 = site_id_4d(*c, dims)
                        for mu in (1, 2, 3):
                            stap = np.zeros((3, 3), dtype=np.complex128)
                            for nu in (1, 2, 3):
                                if nu == mu:
                                    continue
                                s_mu = site_id_4d(*shift_4d(c, mu, dims), dims)
                                s_nu = site_id_4d(*shift_4d(c, nu, dims), dims)
                                stap += U_3d_flow[s0, nu] @ U_3d_flow[s_nu, mu] @ U_3d_flow[s_mu, nu].conj().T
                            M = U_3d_flow[s0, mu] + dt_flow * stap
                            U_next[s0, mu] = project_su3(M)
        U_3d_flow = U_next
    # Exact temporal isolation check: U_0 untouched
    os3_time_leak_3d_flow = float(np.max(np.abs(U_3d_flow[:, 0] - U_nc[:, 0])))
    assert os3_time_leak_3d_flow == 0.0

    e_nc_0, d3_nc_0, _ = plaq_energy_and_deltoid(U_nc, dims, spatial_only=True)
    e_nc_3, d3_nc_3, _ = plaq_energy_and_deltoid(U_3d_flow, dims, spatial_only=True)
    e_u1_0, _, _ = plaq_energy_and_deltoid(U_u1, dims, spatial_only=True)
    assert e_nc_3 <= e_nc_0 and d3_nc_3 >= 0.0

    # 4D isotropic flow energy density tau^2 <E_4D(tau)> at tau = 3 * 0.02 = 0.06
    U_4d_flow = U_nc.copy()
    for _ in range(3):
        U_next4 = U_4d_flow.copy()
        for t in range(4):
            for x in range(2):
                for y in range(2):
                    for z in range(2):
                        c = (t, x, y, z)
                        s0 = site_id_4d(*c, dims)
                        for mu in range(4):
                            stap = np.zeros((3, 3), dtype=np.complex128)
                            for nu in range(4):
                                if nu == mu:
                                    continue
                                s_mu = site_id_4d(*shift_4d(c, mu, dims), dims)
                                s_nu = site_id_4d(*shift_4d(c, nu, dims), dims)
                                stap += U_4d_flow[s0, nu] @ U_4d_flow[s_nu, mu] @ U_4d_flow[s_mu, nu].conj().T
                            U_next4[s0, mu] = project_su3(U_4d_flow[s0, mu] + dt_flow * stap)
        U_4d_flow = U_next4
    e_4d_0, d3_4d_0, _ = plaq_energy_and_deltoid(U_nc, dims, spatial_only=False)
    e_4d_3, d3_4d_3, _ = plaq_energy_and_deltoid(U_4d_flow, dims, spatial_only=False)
    tau_flow = 3 * dt_flow
    tau2_E_4d = (tau_flow**2) * e_4d_3

    # 3. Prior-free Krylov-Bogoliubov variance residual sigma = sqrt(mu_2 - mu_1^2) from Probe 671 T=12,16
    p671_path = REPO_ROOT / "reports" / "probe_671_temple_kato_twosided_gevp_bracket_and_cap0002_window.json"
    p671 = json.loads(p671_path.read_text(encoding="utf-8"))
    kb_summary = {}
    for key, label in [("T12_temple_kato_bracket", "T12_tau0_3"), ("T16_temple_kato_bracket", "T16_tau0_4")]:
        w_key = "tau0_3" if "T12" in key else "tau0_4"
        win = p671[key]["windows"][w_key]
        mu1, mu2 = float(win["mu_1"]), float(win["mu_2"])
        var_kb = max(0.0, mu2 - mu1**2)
        sigma_kb = math.sqrt(var_kb)
        lam_true = float(win["lam_1_true"])
        assert mu1 - sigma_kb <= lam_true <= mu1 + sigma_kb
        kb_summary[label] = {
            "mu_1": mu1,
            "mu_2": mu2,
            "sigma_kb": round(sigma_kb, 10),
            "kb_interval": [round(mu1 - sigma_kb, 10), round(mu1 + sigma_kb, 10)],
            "lam_1_true_in_kb": True,
        }

    # GR-011 4x4 Hankel check via CAP-0002
    M_h = np.array([[0.8, 0.5, 0.0, 0.0], [0.5, 0.35, 0.0, 0.0], [0.0, 0.0, 0.6, 0.3], [0.0, 0.0, 0.3, 0.2]])
    cert_h = cap0002.certify_quotient_gram(M_h, workspace="02_Yang_Mills_4D")["certificate"]
    assert cert_h["certified_spd"]

    return {
        "steiner_deltoid": {
            "D3_identity": round(d3_id, 12),
            "D3_su3_nc_sample": round(d3_nc, 6),
            "D3_impostor_2i": round(d3_impostor, 6),
        },
        "spatial_3d_flow": {
            "os3_time_leak": os3_time_leak_3d_flow,
            "E_3d_tau0": round(e_nc_0, 8),
            "E_3d_tau_0p06": round(e_nc_3, 8),
            "E_u1_tau0": round(e_u1_0, 8),
            "D3_min_tau_0p06": round(d3_nc_3, 6),
        },
        "isotropic_4d_flow": {
            "E_4d_tau0": round(e_4d_0, 8),
            "E_4d_tau_0p06": round(e_4d_3, 8),
            "tau2_E_4d": round(tau2_E_4d, 10),
            "D3_min_tau_0p06": round(d3_4d_3, 6),
        },
        "krylov_bogoliubov_prior_free": kb_summary,
    }


def main() -> None:
    self_path = Path(__file__).resolve()
    assert verify_flat_ast(self_path)
    cap0002 = load_cap_0002()

    hessian_audit = run_live_4d_hessian_audit(cap0002)
    fft_audit = run_spatial_fft_audit_probe668()
    flow_kb = run_luscher_flow_and_krylov(cap0002)

    report = {
        "probe": "probe_672",
        "dag_node": "L4-LEAF-47",
        "milestone": "F130",
        "rng_count": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "live_4d_hessian_and_toron_audit": hessian_audit,
        "probe668_spatial_fft_audit": fft_audit,
        "luscher_flow_deltoid_and_kb": flow_kb,
    }
    raw = json.dumps(report, sort_keys=True, indent=2).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_672_live_4d_hessian_toron_fft_and_luscher_flow.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
