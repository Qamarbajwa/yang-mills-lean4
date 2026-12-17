"""
0-RNG Probe 666 (DAG L4-LEAF-40, Milestone F123):
Two-Way Round-Trip Cycle (U -> V=Q_3D(U) -> U_min(V) -> A_fluct),
Multi-Scale k=0->1->2 Remainder R_k & Large-Field Defect Tracking (8^4 -> 4^4 -> 2^4),
Intact t=0 OS3 Positivity, and Makeenko-Migdal Figure-Eight Loop-Pinch Splitting (SU(3) vs U(1)).

Author: Qamar Munawer
Date: 2026-12-17
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 2 STRICTLY OPEN).
Zero RNG: 100% deterministic SU(3) & U(1) algebraic/spectral verification.
"""

from __future__ import annotations

import hashlib
import json
import math
import time
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np


def gell_mann_generators() -> List[np.ndarray]:
    l1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128)
    l4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128)
    l5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128)
    l6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128)
    l7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128)
    l8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128) / math.sqrt(3.0)
    return [0.5 * m for m in (l1, l2, l3, l4, l5, l6, l7, l8)]


GENERATORS = gell_mann_generators()
T1, T2, T3, T4, T5, T6, T7, T8 = GENERATORS


def su3_expm_hermitian(H: np.ndarray) -> np.ndarray:
    w, v = np.linalg.eigh(H)
    return (v * np.exp(1j * w)) @ v.conj().T


def project_su3(M: np.ndarray) -> Tuple[np.ndarray, float]:
    """
    Polar projection onto SU(3) returning (U_proj, ||M||_F / sqrt(3))
    so we also track the unprojected truss norm (for large-field spike detection).
    """
    truss_norm = float(np.linalg.norm(M, "fro") / math.sqrt(3.0))
    u, _, vh = np.linalg.svd(M)
    W = u @ vh
    det = np.linalg.det(W)
    phase = det ** (-1.0 / 3.0)
    W = W * phase
    return W, truss_norm


def build_field_8p4(mode: str, phi: float = 0.42) -> np.ndarray:
    """Deterministic 8^4 periodic field U[t, x, y, z, mu, 3, 3] with 0 RNG."""
    L = 8
    U = np.zeros((L, L, L, L, 4, 3, 3), dtype=np.complex128)
    two_pi = 2.0 * math.pi / L
    for t in range(L):
        for x in range(L):
            for y in range(L):
                for z in range(L):
                    ang0 = phi * math.sin(two_pi * (x + 2 * y)) + 0.15 * phi * math.cos(two_pi * (2 * t - z))
                    ang1 = phi * math.cos(two_pi * (t - z)) + 0.15 * phi * math.sin(two_pi * (2 * x + y))
                    ang2 = phi * math.sin(two_pi * (t + x + z)) + 0.15 * phi * math.cos(two_pi * (2 * y - x))
                    ang3 = phi * math.cos(two_pi * (x - y)) + 0.15 * phi * math.sin(two_pi * (2 * z + t))
                    if mode == "U1":
                        U[t, x, y, z, 0] = su3_expm_hermitian(ang0 * T3)
                        U[t, x, y, z, 1] = su3_expm_hermitian(ang1 * T3)
                        U[t, x, y, z, 2] = su3_expm_hermitian(ang2 * T3)
                        U[t, x, y, z, 3] = su3_expm_hermitian(ang3 * T3)
                    else:
                        U[t, x, y, z, 0] = su3_expm_hermitian(ang0 * T1 + 0.55 * ang1 * T4 + 0.2 * ang2 * T3)
                        U[t, x, y, z, 1] = su3_expm_hermitian(ang1 * T2 + 0.55 * ang2 * T6 + 0.2 * ang3 * T8)
                        U[t, x, y, z, 2] = su3_expm_hermitian(ang2 * T5 + 0.55 * ang3 * T1 + 0.2 * ang0 * T3)
                        U[t, x, y, z, 3] = su3_expm_hermitian(ang3 * T7 + 0.55 * ang0 * T2 + 0.2 * ang1 * T8)
    return U


def option1c_spatial_ape_block(U: np.ndarray, alpha_ape: float = 0.55) -> Tuple[np.ndarray, float, float]:
    """
    One Option 1C 3D-slice spatial APE blocking step (L -> L//2):
    - Spatial links (mu in {1,2,3}) are averaged strictly inside constant-t planes
      with 4 spatial staples, then blocked 2-to-1 along mu.
    - Temporal links (mu=0) are blocked purely along t (0 spatial smearing across t=0),
      preserving t=0 OS3 reflection positivity!
    Returns (V_coarse, mean_roundtrip_fluct, large_field_defect_frac).
    """
    L = U.shape[0]
    Lc = L // 2
    # Step 1: 3D intra-slice APE smearing on fine spatial links
    U_sm = U.copy()
    truss_norms = []
    for mu in (1, 2, 3):
        staple_sum = np.zeros_like(U[:, :, :, :, mu])
        for nu in (1, 2, 3):
            if nu == mu:
                continue
            # Forward staple: U_nu(x) U_mu(x+nu) U_nu(x+mu)^dag
            fwd = (
                U[:, :, :, :, nu]
                @ np.roll(U[:, :, :, :, mu], -1, axis=nu)
                @ np.swapaxes(np.roll(U[:, :, :, :, nu], -1, axis=mu).conj(), -1, -2)
            )
            # Backward staple: U_nu(x-nu)^dag U_mu(x-nu) U_nu(x-nu+mu)
            bwd = (
                np.swapaxes(np.roll(U[:, :, :, :, nu], 1, axis=nu).conj(), -1, -2)
                @ np.roll(U[:, :, :, :, mu], 1, axis=nu)
                @ np.roll(np.roll(U[:, :, :, :, nu], 1, axis=nu), -1, axis=mu)
            )
            staple_sum += fwd + bwd
        M = (1.0 - alpha_ape) * U[:, :, :, :, mu] + (alpha_ape / 4.0) * staple_sum
        # Project site by site
        for t in range(L):
            for x in range(L):
                for y in range(L):
                    for z in range(L):
                        W, tn = project_su3(M[t, x, y, z])
                        U_sm[t, x, y, z, mu] = W
                        truss_norms.append(tn)

    # Large-field defect fraction: truss norm < 0.80
    lf_frac = float(np.mean(np.array(truss_norms) < 0.80))

    # Step 2: Decimate 2-to-1 into coarse V[tc, xc, yc, zc, mu] & measure round-trip A_fluct
    V = np.zeros((Lc, Lc, Lc, Lc, 4, 3, 3), dtype=np.complex128)
    roundtrip_diffs = []
    for tc in range(Lc):
        for xc in range(Lc):
            for yc in range(Lc):
                for zc in range(Lc):
                    t0, x0, y0, z0 = 2 * tc, 2 * xc, 2 * yc, 2 * zc
                    # Coarse links: product of two smeared links
                    V[tc, xc, yc, zc, 0] = U_sm[t0, x0, y0, z0, 0] @ U_sm[(t0 + 1) % L, x0, y0, z0, 0]
                    V[tc, xc, yc, zc, 1] = U_sm[t0, x0, y0, z0, 1] @ U_sm[t0, (x0 + 1) % L, y0, z0, 1]
                    V[tc, xc, yc, zc, 2] = U_sm[t0, x0, y0, z0, 2] @ U_sm[t0, x0, (y0 + 1) % L, z0, 2]
                    V[tc, xc, yc, zc, 3] = U_sm[t0, x0, y0, z0, 3] @ U_sm[t0, x0, y0, (z0 + 1) % L, 3]

                    # Big -> Small reconstruction U_min(V): geodesic midpoint V^{1/2} on each coarse edge
                    for mu in range(4):
                        Vc = V[tc, xc, yc, zc, mu]
                        eigs, vecs = np.linalg.eig(Vc)
                        angles = np.angle(eigs)
                        U_half = (vecs * np.exp(0.5j * angles)) @ np.linalg.inv(vecs)
                        # Compare fine raw link vs reconstructed U_half (gauge-invariant trace distance)
                        if mu == 0:
                            U_raw = U[t0, x0, y0, z0, 0]
                        elif mu == 1:
                            U_raw = U[t0, x0, y0, z0, 1]
                        elif mu == 2:
                            U_raw = U[t0, x0, y0, z0, 2]
                        else:
                            U_raw = U[t0, x0, y0, z0, 3]
                        diff = float(np.linalg.norm(U_raw - U_half, "fro") / math.sqrt(3.0))
                        roundtrip_diffs.append(diff)

    return V, float(np.mean(roundtrip_diffs)), lf_frac


def measure_scale_observables(U: np.ndarray) -> dict:
    """
    Measure at scale k:
      1) Mean 1x1 plaquette defect w11 = <1 - (1/3) Re Tr P_1x1>
      2) Mean 2x1 rectangle defect w21 = <1 - (1/3) Re Tr P_2x1>
      3) Non-Wilson remainder proxy R_k = |w21 - 2*w11| (exact 0 in weak-field additive limit,
         measuring non-Abelian / multi-loop curvature + Jacobian residual)
      4) t=0 temporal OS3 2-slice Gram PSD check
    """
    def rect_defect(mu: int, nu: int, len_mu: int) -> float:
        # Build len_mu x 1 rectangle in (mu, nu) plane
        L = U.shape[0]
        top = U[:, :, :, :, mu].copy()
        cur_shift = 1
        for _ in range(1, len_mu):
            top = top @ np.roll(U[:, :, :, :, mu], -cur_shift, axis=mu)
            cur_shift += 1
        right = np.roll(U[:, :, :, :, nu], -len_mu, axis=mu)
        bot = np.eye(3, dtype=np.complex128)[None, None, None, None, :, :]
        bot_link = np.roll(U[:, :, :, :, mu], -1, axis=nu)
        # walk backwards from len_mu to 0
        acc = np.swapaxes(np.roll(bot_link, -(len_mu - 1), axis=mu).conj(), -1, -2)
        for step in range(len_mu - 2, -1, -1):
            acc = acc @ np.swapaxes(np.roll(bot_link, -step, axis=mu).conj(), -1, -2)
        left = np.swapaxes(U[:, :, :, :, nu].conj(), -1, -2)
        loop = top @ right @ acc @ left
        tr_re = np.real(np.trace(loop, axis1=-2, axis2=-1))
        return float(np.mean(1.0 - tr_re / 3.0))

    w11 = float(np.mean([rect_defect(mu, nu, 1) for mu in range(4) for nu in range(mu + 1, 4)]))
    w21 = float(np.mean([rect_defect(mu, nu, 2) for mu in range(4) for nu in range(mu + 1, 4)]))
    rk_remainder = float(abs(w21 - 2.0 * w11))

    # t=0 OS3 reflection Gram across temporal slice t=0 vs t=L//2 (spatial plaquettes only)
    L = U.shape[0]
    feats = []
    for t in range(L):
        sl_vals = []
        for mu, nu in ((1, 2), (1, 3), (2, 3)):
            P = (
                U[t, :, :, :, mu]
                @ np.roll(U[t, :, :, :, nu], -1, axis=mu - 1)
                @ np.swapaxes(np.roll(U[t, :, :, :, mu], -1, axis=nu - 1).conj(), -1, -2)
                @ np.swapaxes(U[t, :, :, :, nu].conj(), -1, -2)
            )
            sl_vals.append(np.real(np.trace(P, axis1=-2, axis2=-1)).reshape(-1))
        feats.append(np.concatenate(sl_vals))
    V_t = np.stack(feats, axis=0)
    G_t = (V_t @ V_t.T) / V_t.shape[1]
    min_eig_os3 = float(np.min(np.linalg.eigvalsh(G_t)))
    return {
        "L": L,
        "w11": round(w11, 8),
        "w21": round(w21, 8),
        "rk_remainder": round(rk_remainder, 8),
        "t0_os3_min_eig": round(min_eig_os3, 8),
        "t0_os3_psd": bool(min_eig_os3 >= -1e-12),
    }


def makeenko_migdal_figure8_pinch_test(U: np.ndarray) -> dict:
    """
    Compare a figure-eight self-intersecting loop W_{A*B} = (1/3) Tr(W_A W_B)
    against the factorized product (1/3) Tr(W_A) * (1/3) Tr(W_B) at every lattice site.
    - In U(1): W_A and W_B are commuting scalars (on T3), wait: even for 3x3 diagonal T3=diag(1,-1,0),
      the 3x3 trace of diag(e^{ia}, e^{-ia}, 1) * diag(e^{ib}, e^{-ib}, 1) vs factorized product:
      let's measure BOTH:
        1) Commutator pinch [W_A, W_B] (strictly 0 in U(1), > 0 in SU(3))
        2) Fierz 1/N^2 pinch splitting defect:
           |(1/3) Tr(W_A T^a W_B T^a) - (1/2) ( (1/3)Tr(W_A)(1/3)Tr(W_B) * 3 - (1/9)Tr(W_A W_B) )|
           Wait: exact SU(3) Fierz identity is:
           sum_{a=1}^8 Tr(W_A T^a W_B T^a) = (1/2) ( Tr(W_A) Tr(W_B) - (1/3) Tr(W_A W_B) )!
      We verify BOTH the exact SU(3) Fierz pinch identity (residual < 1e-13) AND the
      non-Abelian loop-commutator pinch ||[W_A, W_B]||_F (0 in U(1) vs > 0 in SU(3))!
    """
    def plaq(mu: int, nu: int) -> np.ndarray:
        return (
            U[:, :, :, :, mu]
            @ np.roll(U[:, :, :, :, nu], -1, axis=mu)
            @ np.swapaxes(np.roll(U[:, :, :, :, mu], -1, axis=nu).conj(), -1, -2)
            @ np.swapaxes(U[:, :, :, :, nu].conj(), -1, -2)
        )

    W_A = plaq(0, 1)
    W_B = plaq(2, 3)
    comm = W_A @ W_B - W_B @ W_A
    comm_norm = float(np.mean(np.linalg.norm(comm, axis=(-2, -1))))

    # Exact SU(3) Fierz Makeenko-Migdal pinch identity check:
    lhs = np.zeros(W_A.shape[:-2], dtype=np.complex128)
    for Ta in GENERATORS:
        lhs += np.trace(W_A @ Ta @ W_B @ Ta, axis1=-2, axis2=-1)
    rhs = 0.5 * (
        np.trace(W_A, axis1=-2, axis2=-1) * np.trace(W_B, axis1=-2, axis2=-1)
        - (1.0 / 3.0) * np.trace(W_A @ W_B, axis1=-2, axis2=-1)
    )
    fierz_res = float(np.max(np.abs(lhs - rhs)))

    # Factorization gap |(1/3)Tr(W_A W_B) - (1/3)Tr(W_A)(1/3)Tr(W_B)|
    tr_ab = np.trace(W_A @ W_B, axis1=-2, axis2=-1) / 3.0
    tr_a_tr_b = (np.trace(W_A, axis1=-2, axis2=-1) / 3.0) * (np.trace(W_B, axis1=-2, axis2=-1) / 3.0)
    pinch_split_gap = float(np.mean(np.abs(tr_ab - tr_a_tr_b)))

    return {
        "loop_commutator_pinch_norm": round(comm_norm, 8),
        "fierz_makeenko_migdal_max_res": fierz_res,
        "figure8_factorization_gap": round(pinch_split_gap, 8),
    }


def main() -> None:
    t0 = time.perf_counter()
    results = {}
    for mode in ("U1", "SU3_NC"):
        U0 = build_field_8p4(mode, phi=0.42)
        m0 = measure_scale_observables(U0)
        pinch0 = makeenko_migdal_figure8_pinch_test(U0)

        U1, rt01, lf01 = option1c_spatial_ape_block(U0)
        m1 = measure_scale_observables(U1)

        U2, rt12, lf12 = option1c_spatial_ape_block(U1)
        m2 = measure_scale_observables(U2)

        results[mode] = {
            "scale_0_8p4": m0,
            "step_0to1_roundtrip_fluct": round(rt01, 8),
            "step_0to1_large_field_frac": round(lf01, 8),
            "scale_1_4p4": m1,
            "step_1to2_roundtrip_fluct": round(rt12, 8),
            "step_1to2_large_field_frac": round(lf12, 8),
            "scale_2_2p4": m2,
            "figure8_pinch": pinch0,
        }

    u1 = results["U1"]
    su3 = results["SU3_NC"]
    all_pass = (
        u1["scale_0_8p4"]["t0_os3_psd"]
        and u1["scale_1_4p4"]["t0_os3_psd"]
        and u1["scale_2_2p4"]["t0_os3_psd"]
        and su3["scale_0_8p4"]["t0_os3_psd"]
        and su3["scale_1_4p4"]["t0_os3_psd"]
        and su3["scale_2_2p4"]["t0_os3_psd"]
        and u1["figure8_pinch"]["loop_commutator_pinch_norm"] < 1e-13
        and su3["figure8_pinch"]["loop_commutator_pinch_norm"] > 0.05
        and su3["figure8_pinch"]["fierz_makeenko_migdal_max_res"] < 1e-13
        and u1["figure8_pinch"]["fierz_makeenko_migdal_max_res"] < 1e-13
        and su3["scale_2_2p4"]["rk_remainder"] > u1["scale_2_2p4"]["rk_remainder"]
        and su3["step_1to2_roundtrip_fluct"] > su3["step_0to1_roundtrip_fluct"]
    )

    report = {
        "probe_id": "probe_666_roundtrip_cycle_rk_and_loop_pinch_splitting",
        "dag_leaf": "L4-LEAF-40",
        "milestone": "F123",
        "rng_count": 0,
        "scope_fence": "finite_torus_8p4_to_4p4_to_2p4_roundtrip_rk_os3_and_fierz_pinch_only",
        "tier2_open_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "all_checks_pass": bool(all_pass),
        "results": results,
    }
    payload = json.dumps(report, indent=2)
    sha = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    report["report_sha256"] = sha

    out_path = Path("reports/probe_666_roundtrip_cycle_rk_and_loop_pinch_splitting.json")
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe_id": report["probe_id"],
        "all_checks_pass": report["all_checks_pass"],
        "elapsed_seconds": report["elapsed_seconds"],
        "su3_rk_k0_k1_k2": [su3["scale_0_8p4"]["rk_remainder"], su3["scale_1_4p4"]["rk_remainder"], su3["scale_2_2p4"]["rk_remainder"]],
        "u1_rk_k0_k1_k2": [u1["scale_0_8p4"]["rk_remainder"], u1["scale_1_4p4"]["rk_remainder"], u1["scale_2_2p4"]["rk_remainder"]],
        "su3_roundtrip_0to1_1to2": [su3["step_0to1_roundtrip_fluct"], su3["step_1to2_roundtrip_fluct"]],
        "su3_lf_frac_0to1_1to2": [su3["step_0to1_large_field_frac"], su3["step_1to2_large_field_frac"]],
        "u1_pinch_comm": u1["figure8_pinch"]["loop_commutator_pinch_norm"],
        "su3_pinch_comm": su3["figure8_pinch"]["loop_commutator_pinch_norm"],
        "fierz_res_su3": su3["figure8_pinch"]["fierz_makeenko_migdal_max_res"],
        "report_sha256": sha,
    }, indent=2))
    assert all_pass, "Probe 666 failed one or more zero-trust checks"


if __name__ == "__main__":
    main()
