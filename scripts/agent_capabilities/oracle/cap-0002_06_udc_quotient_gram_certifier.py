#!/usr/bin/env python3
"""Capability CAP-0002: 06_UDC Cross-Workspace Quotient-Gram & Feshbach-Schur Certifier.

Deterministic (0-RNG) IEEE-754 linear-algebra oracle unifying nullspace quotienting
and positive-definite Gram/Schur certification across 02_Yang_Mills_4D,
01_Hodge_Conjecture, and 05_Birch_Swinnerton_Dyer with strict Tier 2 horizon locks.
"""

from __future__ import annotations

import hashlib
import json
import sys
from typing import Any, Dict, List, Optional, Tuple

import numpy as np

WORKSPACE_TIER2_LOCKS: Dict[str, Dict[str, str]] = {
    "02_Yang_Mills_4D": {
        "lock_token": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "tier2_open_canyon": "Uniform-in-L multi-scale non-Gaussian polymer control ||R_k||_{alpha_k} across g_k ~ O(1)",
    },
    "01_Hodge_Conjecture": {
        "lock_token": "HodgeConstructiveAlgebraicityTier2Lock_OPEN",
        "tier2_open_canyon": "Constructive existence of algebraic subvarieties Z_i spanning rational (p,p) classes in dim_C X >= 4",
    },
    "05_Birch_Swinnerton_Dyer": {
        "lock_token": "BSDRankGe2AndShaFinitenessTier2Lock_OPEN",
        "tier2_open_canyon": "Constructing r >= 2 independent rational points from ord_{s=1} L(E,s) = r and proving #Sha(E/Q) < inf",
    },
}


def _sha256_canonical(payload: Dict[str, Any]) -> str:
    encoded = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def prepare_hodge_primitive_inputs(
    cup_pairing: np.ndarray,
    lefschetz_annihilator: np.ndarray,
    n_dim: int,
    p_deg: int,
    hard_lefschetz_pullback: Optional[np.ndarray] = None,
) -> Tuple[np.ndarray, np.ndarray, int]:
    """
    Applies the Catch-A degree fence for (p,p) classes on a complex n-fold:
    - For 0 <= 2p <= n: uses primitive degree p_eff = p and Weil sign (-1)^p.
    - For 2p > n: requires Hard Lefschetz inverse pullback (L^{2p-n})^{-1} into
      H^{n-p, n-p}(X) (where cup_pairing and lefschetz_annihilator are defined on
      H^{p_eff, p_eff}(X)) and applies primitive degree p_eff = n - p with sign (-1)^{n-p}.
    """
    if p_deg < 0 or p_deg > n_dim:
        raise ValueError(f"Invalid Hodge degree p={p_deg} for complex dimension n={n_dim}.")
    if 2 * p_deg <= n_dim:
        p_eff = p_deg
        sign = -1.0 if (p_eff % 2 == 1) else 1.0
        return sign * cup_pairing, lefschetz_annihilator, p_eff

    if hard_lefschetz_pullback is None:
        raise ValueError("2p > n requires hard_lefschetz_pullback = (L^{2p-n})^{-1}.")
    p_eff = n_dim - p_deg
    sign = -1.0 if (p_eff % 2 == 1) else 1.0
    h_pulled = sign * (hard_lefschetz_pullback.conj().T @ cup_pairing @ hard_lefschetz_pullback)
    c_pulled = lefschetz_annihilator @ hard_lefschetz_pullback
    return h_pulled, c_pulled, p_eff


def kodaira_dipole_arakelov_from_mp(
    mp_pinv: np.ndarray,
    multiplicities: np.ndarray,
    id_index: int = 0,
    prime: Optional[int] = None,
) -> np.ndarray:
    """
    Maps the m-orthogonal Moore-Penrose pseudoinverse (-M_v)^+ onto the exact
    C_0-deleted Dirichlet Arakelov matrix -(M_v^{red})^{-1} via multiplicity dipoles:
      (-(M_v^{red})^{-1})_{ij} = m_i m_j (e_i/m_i - e_0/m_0)^T (-M_v)^+ (e_j/m_j - e_0/m_0).
    """
    if prime is not None and int(prime) < 2:
        raise ValueError(f"Bad-reduction prime p={prime} must satisfy p >= 2.")
    m = np.asarray(multiplicities, dtype=np.float64).reshape(-1)
    if m.size == 0 or np.any(m <= 0.0):
        raise ValueError("Kodaira fiber multiplicities must be non-empty and strictly positive.")
    n_comp = m.shape[0]
    if id_index < 0 or id_index >= n_comp:
        raise ValueError(f"id_index={id_index} out of range [0, {n_comp}).")
    m0 = m[id_index]
    non_id = [idx for idx in range(n_comp) if idx != id_index]
    if len(non_id) == 0:
        return np.zeros((0, 0), dtype=np.float64)

    b_dipole = np.zeros((n_comp, len(non_id)), dtype=np.float64)
    for col, comp_idx in enumerate(non_id):
        b_dipole[comp_idx, col] = 1.0 / m[comp_idx]
        b_dipole[id_index, col] = -1.0 / m0

    m_diag = np.diag(m[non_id])
    return m_diag @ (b_dipole.T @ mp_pinv @ b_dipole) @ m_diag


def certify_quotient_gram(
    H: np.ndarray,
    workspace: str,
    D_in: Optional[np.ndarray] = None,
    C_out: Optional[np.ndarray] = None,
    W_kept: Optional[np.ndarray] = None,
    W_soft: Optional[np.ndarray] = None,
    coords: Optional[np.ndarray] = None,
    allow_rank_drop: bool = False,
    svd_tol: float = 1e-11,
    spd_tol: float = 1e-11,
    leak_tol: float = 1e-12,
) -> Dict[str, Any]:
    """
    Deterministic 0-RNG Quotient-Gram & Feshbach-Schur Positivity Certifier.

    - Removes im(D_in) and ker(C_out)^perp to form V_phys = ker(D_in^H) cap ker(C_out).
    - Logs exact dim(ker D_in) and rank(C_out) so nullity shifts cannot hide.
    - When W_kept is provided, eliminates V_fast = V_phys cap (W_kept + W_soft)^perp
      (requiring A_perp > 0) and certifies S_perp = D_kept - B^H A_perp^{-1} B > 0
      (with W_soft held frozen, not integrated out).
    - Fails closed (raises ValueError on partial rank drop rk < k unless allow_rank_drop=True,
      and sets certified_spd = False if positivity or null-leak thresholds fail).
    """
    if workspace not in WORKSPACE_TIER2_LOCKS:
        raise KeyError(f"Unknown workspace `{workspace}`. Must be one of {sorted(WORKSPACE_TIER2_LOCKS)}.")

    H_mat = np.asarray(H, dtype=np.complex128 if np.iscomplexobj(H) else np.float64)
    if H_mat.ndim != 2 or H_mat.shape[0] != H_mat.shape[1]:
        raise ValueError("H must be a square 2D array.")
    n_dim = H_mat.shape[0]

    herm_err = float(np.linalg.norm(H_mat - H_mat.conj().T, ord="fro"))
    h_scale = max(1.0, float(np.linalg.norm(H_mat, ord="fro")))
    if herm_err > leak_tol * h_scale:
        raise ValueError(f"H failed Hermitian check: ||H - H^H||_F = {herm_err:.3e}")
    H_mat = 0.5 * (H_mat + H_mat.conj().T)

    forbid_blocks: List[np.ndarray] = []
    rank_d_in = 0
    dim_ker_d_in = 0
    if D_in is not None:
        D_mat = np.asarray(D_in, dtype=H_mat.dtype)
        if D_mat.ndim == 1:
            D_mat = D_mat.reshape(-1, 1)
        u_in, s_in, _ = np.linalg.svd(D_mat, full_matrices=True)
        in_scale = max(1.0, float(s_in[0])) if s_in.size > 0 else 1.0
        rank_d_in = int(np.sum(s_in > svd_tol * in_scale))
        dim_ker_d_in = int(D_mat.shape[1] - rank_d_in)
        if rank_d_in > 0:
            forbid_blocks.append(u_in[:, :rank_d_in])
    else:
        D_mat = None

    rank_c_out = 0
    if C_out is not None:
        C_mat = np.asarray(C_out, dtype=H_mat.dtype)
        if C_mat.ndim == 1:
            C_mat = C_mat.reshape(1, -1)
        _, s_out, vh_out = np.linalg.svd(C_mat, full_matrices=True)
        out_scale = max(1.0, float(s_out[0])) if s_out.size > 0 else 1.0
        rank_c_out = int(np.sum(s_out > svd_tol * out_scale))
        if rank_c_out > 0:
            forbid_blocks.append(vh_out[:rank_c_out, :].conj().T)
    else:
        C_mat = None

    if forbid_blocks:
        b_forbid = np.hstack(forbid_blocks)
        u_f, s_f, _ = np.linalg.svd(b_forbid, full_matrices=True)
        f_scale = max(1.0, float(s_f[0])) if s_f.size > 0 else 1.0
        rank_removed = int(np.sum(s_f > svd_tol * f_scale))
        Q_phys = u_f[:, rank_removed:]
    else:
        rank_removed = 0
        Q_phys = np.eye(n_dim, dtype=H_mat.dtype)

    d_phys = int(Q_phys.shape[1])
    if d_phys == 0:
        raise ValueError("Quotient subspace V_phys has dimension 0.")

    d_scale = max(1.0, float(np.linalg.norm(D_mat, ord="fro"))) if D_mat is not None else 1.0
    c_scale = max(1.0, float(np.linalg.norm(C_mat, ord="fro"))) if C_mat is not None else 1.0
    leak_in = float(np.linalg.norm(Q_phys.conj().T @ D_mat, ord="fro")) / d_scale if D_mat is not None else 0.0
    leak_out = float(np.linalg.norm(C_mat @ Q_phys, ord="fro")) / c_scale if C_mat is not None else 0.0
    residual_null_leak = leak_in + leak_out

    G_quot = Q_phys.conj().T @ H_mat @ Q_phys
    G_quot = 0.5 * (G_quot + G_quot.conj().T)

    ambient_quotient_inverse: Optional[np.ndarray] = None
    feshbach_fast_min_eig: Optional[float] = None
    d_soft_count = 0
    rank_w_kept_input: Optional[int] = None
    rank_w_kept_phys: Optional[int] = None
    rk = 0

    if W_kept is None:
        target_op = G_quot
        target_ambient_basis = Q_phys
        fast_uv_ok = True
        Wk = None
    else:
        Wk = np.asarray(W_kept, dtype=H_mat.dtype)
        if Wk.ndim == 1:
            Wk = Wk.reshape(-1, 1)
        rank_w_kept_input = int(Wk.shape[1])
        vk_proj = Q_phys.conj().T @ Wk
        uk, sk, vhk = np.linalg.svd(vk_proj, full_matrices=False)
        wk_scale = max(1.0, float(sk[0])) if sk.size > 0 else 1.0
        rk = int(np.sum(sk > svd_tol * wk_scale))
        rank_w_kept_phys = rk
        if rk == 0:
            raise ValueError("W_kept has zero projection onto V_phys (fully inside nullspace).")
        if rk < rank_w_kept_input and not allow_rank_drop:
            raise ValueError(
                f"W_kept suffered partial nullspace rank drop (rk={rk} < k={rank_w_kept_input}), "
                "which breaks isometric U_kept^H U_kept = I_k."
            )
        # Polar factor preserves column alignment with W_kept when full column rank;
        # isometric uk[:, :rk] avoids spurious zero eigenvalues if allow_rank_drop=True.
        U_kept = (uk[:, :rk] @ vhk[:rk, :]) if rk == rank_w_kept_input else uk[:, :rk]

        if W_soft is not None:
            Ws = np.asarray(W_soft, dtype=H_mat.dtype)
            if Ws.ndim == 1:
                Ws = Ws.reshape(-1, 1)
            ws_proj = Q_phys.conj().T @ Ws
            ws_proj = ws_proj - U_kept @ (U_kept.conj().T @ ws_proj)
            us, ss, _ = np.linalg.svd(ws_proj, full_matrices=False)
            ws_scale = max(1.0, float(ss[0])) if ss.size > 0 else 1.0
            d_soft_count = int(np.sum(ss > svd_tol * ws_scale))
            U_excl = np.hstack([U_kept, us[:, :d_soft_count]]) if d_soft_count > 0 else U_kept
        else:
            U_excl = U_kept

        u_ex, s_ex, _ = np.linalg.svd(U_excl, full_matrices=True)
        ex_scale = max(1.0, float(s_ex[0])) if s_ex.size > 0 else 1.0
        r_ex = int(np.sum(s_ex > svd_tol * ex_scale))
        U_fast = u_ex[:, r_ex:]

        D_kept = 0.5 * (U_kept.conj().T @ G_quot @ U_kept + (U_kept.conj().T @ G_quot @ U_kept).conj().T)
        if U_fast.shape[1] > 0:
            A_perp = U_fast.conj().T @ G_quot @ U_fast
            A_perp = 0.5 * (A_perp + A_perp.conj().T)
            fast_evals = np.linalg.eigvalsh(A_perp)
            feshbach_fast_min_eig = float(fast_evals[0])
            fast_uv_ok = feshbach_fast_min_eig > spd_tol
            if fast_uv_ok:
                B_cpl = U_fast.conj().T @ G_quot @ U_kept
                S_perp = D_kept - B_cpl.conj().T @ np.linalg.solve(A_perp, B_cpl)
                target_op = 0.5 * (S_perp + S_perp.conj().T)
            else:
                target_op = D_kept
        else:
            feshbach_fast_min_eig = None
            fast_uv_ok = True
            target_op = D_kept
        target_ambient_basis = Q_phys @ U_kept

    evals = np.linalg.eigvalsh(target_op)
    lambda_min = float(evals[0])
    lambda_max = float(evals[-1])
    certified_spd = bool(fast_uv_ok and (lambda_min > spd_tol) and (residual_null_leak <= leak_tol))

    if certified_spd:
        log_det: Optional[float] = float(np.sum(np.log(evals)))
        cond_num: Optional[float] = float(lambda_max / lambda_min)
        if W_kept is None:
            ambient_quotient_inverse = Q_phys @ np.linalg.solve(G_quot, Q_phys.conj().T)
    else:
        log_det = None
        cond_num = None

    off_diag_decay: Dict[str, float] = {}
    if coords is not None:
        if Wk is None or rk != Wk.shape[1] or target_op.shape[0] != len(coords):
            raise ValueError("coords requires full-column-rank W_kept matching len(coords) for basis alignment.")
        pts = np.asarray(coords, dtype=np.float64)
        buckets: Dict[str, List[float]] = {}
        for i in range(len(pts)):
            for j in range(len(pts)):
                dist_key = f"{np.linalg.norm(pts[i] - pts[j]):.4f}"
                buckets.setdefault(dist_key, []).append(float(abs(target_op[i, j])))
        off_diag_decay = {k: float(np.mean(v)) for k, v in sorted(buckets.items())}

    lock_meta = WORKSPACE_TIER2_LOCKS[workspace]
    cert: Dict[str, Any] = {
        "cap_id": "CAP-0002",
        "workspace": workspace,
        "tier2_lock_token": lock_meta["lock_token"],
        "tier2_open_canyon": lock_meta["tier2_open_canyon"],
        "epistemic_tier": "Tier 1A finite-dimensional quotient positivity certificate",
        "rng_count": 0,
        "ambient_dim": n_dim,
        "rank_D_in": rank_d_in,
        "dim_ker_D_in": dim_ker_d_in,
        "rank_C_out": rank_c_out,
        "rank_removed": rank_removed,
        "quotient_dim": d_phys,
        "rank_W_kept_input": rank_w_kept_input,
        "rank_W_kept_phys": rank_w_kept_phys,
        "target_dim": int(target_op.shape[0]),
        "feshbach_soft_dim": d_soft_count,
        "feshbach_fast_min_eig": feshbach_fast_min_eig,
        "certified_spd": certified_spd,
        "lambda_min": lambda_min,
        "lambda_max": lambda_max,
        "log_det": log_det,
        "cond_num": cond_num,
        "residual_null_leak": residual_null_leak,
        "off_diag_decay": off_diag_decay,
    }
    cert["certificate_sha256"] = _sha256_canonical(cert)

    return {
        "certificate": cert,
        "target_operator": target_op,
        "target_ambient_basis": target_ambient_basis,
        "ambient_quotient_inverse": ambient_quotient_inverse,
    }


def run_capability(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Entry point compatible with Aegis-Blueprint capability registry."""
    if "H" not in payload:
        return {"cap_id": "CAP-0002", "status": "ok", "supported_workspaces": sorted(WORKSPACE_TIER2_LOCKS)}
    H_raw = np.asarray(payload["H"])
    H_arr = H_raw.astype(np.complex128 if np.iscomplexobj(H_raw) else np.float64)
    out = certify_quotient_gram(
        H=H_arr,
        workspace=payload["workspace"],
        D_in=payload.get("D_in"),
        C_out=payload.get("C_out"),
        W_kept=payload.get("W_kept"),
        W_soft=payload.get("W_soft"),
        coords=payload.get("coords"),
        allow_rank_drop=bool(payload.get("allow_rank_drop", False)),
        svd_tol=float(payload.get("svd_tol", 1e-11)),
        spd_tol=float(payload.get("spd_tol", 1e-11)),
        leak_tol=float(payload.get("leak_tol", 1e-12)),
    )
    return {"cap_id": "CAP-0002", "status": "ok", "certificate": out["certificate"]}


def self_test() -> bool:
    # -----------------------------------------------------------------------
    # TEST 1: 02_Yang_Mills_4D (Gauge Quotient + Feshbach-Schur Buckling Split)
    # -----------------------------------------------------------------------
    D_bg = np.zeros((10, 3), dtype=np.float64)
    D_bg[0, 0], D_bg[1, 0] = 1.0, -1.0
    D_bg[2, 1], D_bg[3, 1] = 1.0, -1.0
    D_bg[:, 2] = D_bg[:, 0] + D_bg[:, 1]  # rank = 2, dim ker(D_bg) = 1 (stabilizer)

    q0 = np.zeros(10); q0[0] = q0[1] = 1.0 / np.sqrt(2.0)  # buckled horizontal mode
    q1 = np.zeros(10); q1[2] = q1[3] = 1.0 / np.sqrt(2.0)
    horiz_fast = [q1] + [np.eye(10)[k] for k in range(4, 8)]
    fast_eigs = [1.2, 1.8, 2.4, 3.1, 4.0]

    H_ym = -0.15 * np.outer(q0, q0)
    for vec, eig in zip(horiz_fast, fast_eigs):
        H_ym += eig * np.outer(vec, vec)
    H_ym[8, 8] = H_ym[9, 9] = 2.0
    H_ym[8, 9] = H_ym[9, 8] = -0.25
    H_ym += 0.20 * (np.outer(q1, np.eye(10)[8]) + np.outer(np.eye(10)[8], q1))
    H_ym += 0.15 * (np.outer(np.eye(10)[4], np.eye(10)[9]) + np.outer(np.eye(10)[9], np.eye(10)[4]))

    W_coarse = np.eye(10)[:, 8:10]
    ym_unsplit = certify_quotient_gram(H_ym, "02_Yang_Mills_4D", D_in=D_bg, W_kept=W_coarse)
    assert ym_unsplit["certificate"]["dim_ker_D_in"] == 1
    assert ym_unsplit["certificate"]["certified_spd"] is False  # Fails closed when mu0 < 0 sits in A_fast

    ym_feshbach = certify_quotient_gram(
        H_ym,
        "02_Yang_Mills_4D",
        D_in=D_bg,
        W_kept=W_coarse,
        W_soft=q0.reshape(-1, 1),
        coords=np.array([[0.0], [1.0]]),
    )
    c_ym = ym_feshbach["certificate"]
    assert c_ym["certified_spd"] is True
    assert abs(c_ym["feshbach_fast_min_eig"] - 1.2) < 1e-12
    assert c_ym["residual_null_leak"] < 1e-14
    assert abs(c_ym["off_diag_decay"]["1.0000"] - 0.25) < 1e-12
    assert c_ym["tier2_lock_token"] == "WitnessBoundSUN3Tier2HorizonLock true false false"

    # -----------------------------------------------------------------------
    # TEST 2: 01_Hodge_Conjecture (Surface P^{1,1} & Odd-3-Fold 2p > n Fence)
    # -----------------------------------------------------------------------
    I_1_3 = np.diag([1.0, -1.0, -1.0, -1.0])
    omega = np.array([2.0, 1.0, 0.0, 0.0])  # omega^T I_{1,3} omega = 3 > 0
    L_surf = (omega @ I_1_3).reshape(1, 4)

    H_hr_2, C_hr_2, p_eff_2 = prepare_hodge_primitive_inputs(I_1_3, L_surf, n_dim=2, p_deg=1)
    assert p_eff_2 == 1
    hodge_surf = certify_quotient_gram(H_hr_2, "01_Hodge_Conjecture", C_out=C_hr_2)
    assert hodge_surf["certificate"]["certified_spd"] is True
    assert hodge_surf["certificate"]["quotient_dim"] == 3

    # Complex 3-fold (n=3), degree p=2 (2p=4 > 3): Hard Lefschetz L^1 : H^{1,1} -> H^{2,2}
    L1_iso = np.diag([2.0, 1.5, 1.5, 1.0])
    L1_inv = np.linalg.inv(L1_iso)
    H_hr_3, C_hr_3, p_eff_3 = prepare_hodge_primitive_inputs(
        I_1_3, L_surf, n_dim=3, p_deg=2, hard_lefschetz_pullback=L1_inv
    )
    assert p_eff_3 == 1  # (-1)^{3-2} = -1, NOT (-1)^2 = +1
    hodge_3fold = certify_quotient_gram(H_hr_3, "01_Hodge_Conjecture", C_out=C_hr_3)
    assert hodge_3fold["certificate"]["certified_spd"] is True
    wrong_sign = certify_quotient_gram(-H_hr_3, "01_Hodge_Conjecture", C_out=C_hr_3)
    assert wrong_sign["certificate"]["certified_spd"] is False

    # -----------------------------------------------------------------------
    # TEST 3: 05_Birch_Swinnerton_Dyer (Kodaira I_1* m_i > 1 & Neron-Tate Reg)
    # -----------------------------------------------------------------------
    m_vec = np.array([1.0, 1.0, 2.0, 2.0, 1.0, 1.0])
    M_v = np.array(
        [
            [-2.0, 0.0, 1.0, 0.0, 0.0, 0.0],
            [0.0, -2.0, 1.0, 0.0, 0.0, 0.0],
            [1.0, 1.0, -2.0, 1.0, 0.0, 0.0],
            [0.0, 0.0, 1.0, -2.0, 1.0, 1.0],
            [0.0, 0.0, 0.0, 1.0, -2.0, 0.0],
            [0.0, 0.0, 0.0, 1.0, 0.0, -2.0],
        ],
        dtype=np.float64,
    )
    assert np.linalg.norm(M_v @ m_vec) < 1e-15

    e0_pin = np.array([[1.0, 0.0, 0.0, 0.0, 0.0, 0.0]])
    bsd_dir = certify_quotient_gram(-M_v, "05_Birch_Swinnerton_Dyer", C_out=e0_pin)
    assert bsd_dir["certificate"]["certified_spd"] is True
    K_dir = bsd_dir["ambient_quotient_inverse"][1:, 1:]
    assert abs(K_dir[0, 0] - 1.0) < 1e-13    # Near leaf C_1 local height factor = 1
    assert abs(K_dir[3, 3] - 1.25) < 1e-13   # Far leaf C_4 local height factor = 1 + 1/4 = 5/4

    bsd_mp = certify_quotient_gram(-M_v, "05_Birch_Swinnerton_Dyer", D_in=m_vec)
    assert bsd_mp["certificate"]["certified_spd"] is True
    K_from_mp = kodaira_dipole_arakelov_from_mp(bsd_mp["ambient_quotient_inverse"], m_vec, id_index=0, prime=3)
    assert np.linalg.norm(K_from_mp - K_dir, ord="fro") < 1e-13

    # Degree-2 x-coordinate Neron-Tate pairing with 1 torsion generator quotiented out
    G_nt_ambient = np.array(
        [
            [0.051111408, 0.012000000, 0.0],
            [0.012000000, 0.082000000, 0.0],
            [0.0, 0.0, 0.0],
        ],
        dtype=np.float64,
    )
    tors_basis = np.array([[0.0], [0.0], [1.0]])
    bsd_reg = certify_quotient_gram(G_nt_ambient, "05_Birch_Swinnerton_Dyer", D_in=tors_basis)
    expected_reg = 0.051111408 * 0.082 - 0.012 ** 2
    assert bsd_reg["certificate"]["certified_spd"] is True
    assert abs(np.exp(bsd_reg["certificate"]["log_det"]) - expected_reg) < 1e-14

    return True


if __name__ == "__main__":
    if "--self-test" in sys.argv:
        ok = self_test()
        print("SELF_TEST_PASS" if ok else "SELF_TEST_FAIL")
        sys.exit(0 if ok else 1)
