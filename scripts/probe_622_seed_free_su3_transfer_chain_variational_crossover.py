#!/usr/bin/env python3
"""
Phase-16 Seed-Free Probe 622 (Track 1 — Full-Chain 1D-Time SU(3) Peter-Weyl Transfer Matrix):
Upgrades Probe 621's disjoint 2-link dimers (25% plaquettes entangled, beta_crit = 13.1421)
to a FULL continuous periodic 1D time-chain along every spatial link direction:
    rho_chain(U_0,...,U_{L-1}) ~ exp(sum_t (h * chi_3(U_t) + J * chi_3(U_t U_{t+1}^dag)))
entangling ALL 3/6 (50%) timelike plaquettes per site!

By exact SU(3) Peter-Weyl Schur orthogonality, the transfer operator in the orthonormal irrep
basis {chi_{p,q}} is the exact Hermitian matrix:
    T_{R, R'}(h, J) = (a_R(J) / d_R) * int_{SU(3)} conj(chi_R(U)) * exp(h*chi_3(U)) * chi_{R'}(U) dHaar(U)
symmetrized as S_{R, R'} = sqrt(a_R(J)/d_R) * M_{R, R'}(h) * sqrt(a_{R'}(J)/d_{R'}) for a_R(J) >= 0.
Using Hellmann-Feynman on the top Perron-Frobenius eigenpair (lambda_max, psi_max):
    v = d/dh log(lambda_max),  w = d/dJ log(lambda_max),  KL_site = h*v + J*w - log(lambda_max)
    u_4D(beta) <= 1 - (w + v^4) / 2 + KL_site / (2 * beta)

0 RNG, 0 Monte Carlo, L-uniform!

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import math
import time
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "reports" / "probe_622_seed_free_su3_transfer_chain_variational_crossover.json"


def build_weyl_characters(n_grid: int = 64, max_pq_sum: int = 8):
    """Build 2D periodic Weyl grid and complex orthonormal SU(3) characters chi_{p,q}."""
    pts1 = (np.arange(n_grid) + 0.17) * (2.0 * math.pi / n_grid)
    pts2 = (np.arange(n_grid) + 0.53) * (2.0 * math.pi / n_grid)
    t1, t2 = np.meshgrid(pts1, pts2, indexing="ij")
    t3 = -(t1 + t2)

    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    denom = (z1 - z2) * (z2 - z3) * (z3 - z1)
    weyl_w = (np.abs(denom) ** 2) / (6.0 * (n_grid * n_grid))
    chi3 = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0

    # Flatten grid for fast BLAS matrix multiplies!
    w_flat = weyl_w.ravel()
    chi3_flat = chi3.ravel()
    irreps = []
    chi_rows = []
    d_list = []
    for s in range(max_pq_sum + 1):
        for p in range(s + 1):
            q = s - p
            d_pq = (p + 1) * (q + 1) * (p + q + 2) // 2
            l1, l2 = p + q + 2, q + 1
            num = (
                (z1 ** l1) * (z2 ** l2)
                + (z2 ** l1) * (z3 ** l2)
                + (z3 ** l1) * (z1 ** l2)
                - (z1 ** l1) * (z3 ** l2)
                - (z3 ** l1) * (z2 ** l2)
                - (z2 ** l1) * (z1 ** l2)
            )
            chi_pq = (-num / denom).ravel()
            irreps.append((p, q, float(d_pq)))
            chi_rows.append(chi_pq)
            d_list.append(float(d_pq))

    # C shape: (n_irreps, n_pts)
    C = np.vstack(chi_rows)
    d_arr = np.array(d_list, dtype=np.float64)
    # Verify exact orthonormality: (C * w_flat) @ C.conj().T == I
    G = (C * w_flat[None, :]) @ C.conj().T
    ortho_err = float(np.max(np.abs(G - np.eye(len(irreps)))))
    assert ortho_err < 1e-12, f"ortho_err={ortho_err}"
    return w_flat, chi3_flat, C, d_arr, ortho_err


def eval_chain_u_upper(beta: float, h: float, J: float, w_flat, chi3_flat, C, d_arr):
    """Exact Perron-Frobenius eigenpair + Hellmann-Feynman derivatives (v, w) for 1D SU(3) chain."""
    # Bond character coefficients a_R(J) / d_R
    sh_J = float(J * np.max(chi3_flat))
    ew_J = w_flat * np.exp(J * chi3_flat - sh_J)
    aJ = np.real(C @ ew_J)  # real because exp(J*chi3) is conjugation-invariant
    apJ = np.real(C @ (ew_J * chi3_flat))

    # Keep only non-negative a_R(J) (for J >= 0, all significant irreps have a_R(J) > 0)
    lam_J = np.maximum(aJ / d_arr, 0.0)
    sq_J = np.sqrt(lam_J)

    # Site matrix M_{R, R'}(h) = int conj(chi_R) exp(h*chi3) chi_{R'} dHaar
    sh_h = float(h * np.max(chi3_flat))
    ew_h = w_flat * np.exp(h * chi3_flat - sh_h)
    M_h = (C.conj() * ew_h[None, :]) @ C.T
    Mp_h = (C.conj() * (ew_h * chi3_flat)[None, :]) @ C.T

    # Symmetrized Hermitian transfer matrix S = diag(sq_J) @ M_h @ diag(sq_J)
    S = (sq_J[:, None] * M_h) * sq_J[None, :]
    S = 0.5 * (S + S.conj().T)

    evals, evecs = np.linalg.eigh(S)
    lam_max = float(evals[-1])
    psi = evecs[:, -1]
    assert lam_max > 0.0

    log_lam = sh_h + sh_J + math.log(lam_max)

    # Hellmann-Feynman:
    # d/dh log(lam_max) = (psi^H diag(sq_J) Mp_h diag(sq_J) psi) / lam_max
    phi = sq_J * psi
    v = float(np.real(np.vdot(phi, Mp_h @ phi)) / lam_max)

    # d/dJ log(lam_max) = sum_R (a'_R(J) / a_R(J)) * |psi_R|^2  (since d/dJ (sq_J M sq_J) gives 1/2 each side)
    # Using exact identity: d(lam_max)/dJ = psi^H (d(sq_J)/dJ M sq_J + sq_J M d(sq_J)/dJ) psi
    # = 2 Re( (d(sq_J)/dJ * psi)^H (M sq_J psi) ) = sum_R (a'_R / (d_R * lam_J_R)) * lam_max * |psi_R|^2
    # Wait: S psi = lam_max psi => M (sq_J psi) = lam_max * psi / sq_J, so:
    # d(lam_max)/dJ = sum_R (apJ[R] / aJ[R]) * lam_max * |psi_R|^2!
    # Check safe division where aJ > 1e-30:
    ratio_J = np.where(aJ > 1e-30, apJ / np.where(aJ > 1e-30, aJ, 1.0), 0.0)
    w = float(np.sum(ratio_J * (np.abs(psi) ** 2)))

    # Tail diagnostic: weight of top eigenvector in highest irrep shell (last 9 irreps for max_pq=8)
    tail_wt = float(np.sum(np.abs(psi[-9:]) ** 2))

    kl_site = h * v + J * w - log_lam
    u_var = 1.0 - 0.5 * (w + (v ** 4))
    u_upper = u_var + kl_site / (2.0 * beta)
    return u_upper, u_var, kl_site, v, w, tail_wt


def optimize_chain(beta: float, w_flat, chi3_flat, C, d_arr, allow_J: bool = True):
    best_h, best_J = 0.0, 0.0
    best_res = eval_chain_u_upper(beta, 0.0, 0.0, w_flat, chi3_flat, C, d_arr)

    h_vals = np.linspace(0.0, max(12.0, 3.2 * beta), 19)
    J_vals = np.linspace(0.0, max(6.0, 1.5 * beta), 11) if allow_J else [0.0]
    for h in h_vals:
        for J in J_vals:
            res = eval_chain_u_upper(beta, float(h), float(J), w_flat, chi3_flat, C, d_arr)
            if res[0] < best_res[0]:
                best_res, best_h, best_J = res, float(h), float(J)

    step_h = 2.0
    step_J = 2.0 if allow_J else 0.0
    dirs = [(1, 0), (-1, 0), (0, 1), (0, -1), (1, -1), (-1, 1), (1, 1), (-1, -1)] if allow_J else [(1, 0), (-1, 0)]
    for _ in range(18):
        improved = False
        for dh, dJ in dirs:
            ch = max(0.0, best_h + dh * step_h)
            cJ = max(0.0, best_J + dJ * step_J) if allow_J else 0.0
            res = eval_chain_u_upper(beta, ch, cJ, w_flat, chi3_flat, C, d_arr)
            if res[0] < best_res[0]:
                best_res, best_h, best_J = res, ch, cJ
                improved = True
        if not improved:
            step_h *= 0.5
            step_J *= 0.5
    return best_h, best_J, best_res


def find_beta_crit(delta_cut: float, w_flat, chi3_flat, C, d_arr, allow_J: bool) -> float:
    lo, hi = 6.0, 15.0
    for _ in range(20):
        mid = 0.5 * (lo + hi)
        _, _, res = optimize_chain(mid, w_flat, chi3_flat, C, d_arr, allow_J=allow_J)
        if res[0] < delta_cut:
            hi = mid
        else:
            lo = mid
    return 0.5 * (lo + hi)


def main() -> None:
    t0 = time.perf_counter()
    w_flat, chi3_flat, C, d_arr, ortho_err = build_weyl_characters(n_grid=64, max_pq_sum=8)

    # Verify Hellmann-Feynman derivatives (v, w) against central finite differences at (h=10, J=4)
    eps = 1e-5
    _, _, _, v_hf, w_hf, _ = eval_chain_u_upper(12.0, 10.0, 4.0, w_flat, chi3_flat, C, d_arr)
    # Recompute log_lam directly via kl_site = h*v + J*w - log_lam
    def get_log_lam(hh, jj):
        _, _, kl, vv, ww, _ = eval_chain_u_upper(12.0, hh, jj, w_flat, chi3_flat, C, d_arr)
        return hh * vv + jj * ww - kl
    v_fd = (get_log_lam(10.0 + eps, 4.0) - get_log_lam(10.0 - eps, 4.0)) / (2.0 * eps)
    w_fd = (get_log_lam(10.0, 4.0 + eps) - get_log_lam(10.0, 4.0 - eps)) / (2.0 * eps)
    hf_err = max(abs(v_hf - v_fd), abs(w_hf - w_fd))
    assert hf_err < 1e-8, f"hf_err={hf_err}"

    delta_cut = 0.55
    betas = [6.0, 8.0, 10.0, 11.0, 12.0, 12.5, 13.0, 13.5]
    rows = []
    max_tail = 0.0
    for beta in betas:
        h0, _, r0 = optimize_chain(beta, w_flat, chi3_flat, C, d_arr, allow_J=False)
        h1, J1, r1 = optimize_chain(beta, w_flat, chi3_flat, C, d_arr, allow_J=True)
        assert r1[0] <= r0[0] + 1e-12
        max_tail = max(max_tail, r1[5])
        rows.append(
            {
                "beta": beta,
                "u_factorized_J0": r0[0],
                "u_entangled_chain": r1[0],
                "h_opt": h1,
                "J_opt": J1,
                "v_1link": r1[3],
                "w_chain_plaq": r1[4],
                "entanglement_excess_w_minus_v2": r1[4] - r1[3] ** 2,
                "kl_site": r1[2],
                "gain_u": r0[0] - r1[0],
                "evec_tail_weight": r1[5],
            }
        )

    beta_crit_j0 = find_beta_crit(delta_cut, w_flat, chi3_flat, C, d_arr, allow_J=False)
    beta_crit_chain = find_beta_crit(delta_cut, w_flat, chi3_flat, C, d_arr, allow_J=True)
    assert beta_crit_chain < beta_crit_j0

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "YM Phase-16 Probe 622 (Track 1)",
        "title": "Seed-Free Exact SU(3) Peter-Weyl Full-Chain Transfer-Matrix Variational Crossover Bound",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "rng_calls": 0,
        "elapsed_seconds": elapsed,
        "status": "PASS",
        "n_irreps": len(d_arr),
        "ortho_err": ortho_err,
        "hellmann_feynman_err": hf_err,
        "delta_cut": delta_cut,
        "beta_crit_factorized_J0": beta_crit_j0,
        "beta_crit_dimer_probe621": 13.1421,
        "beta_crit_full_chain": beta_crit_chain,
        "beta_crit_total_drop_vs_J0": beta_crit_j0 - beta_crit_chain,
        "max_evec_tail_weight": max_tail,
        "tier2_epistemic_lock": {
            "flag1a_gauge_invariance": True,
            "flag2_uniform_L_crossover_mass_gap": False,
            "flag3_continuum_os_mass_gap": False,
        },
        "rows": rows,
    }
    raw = json.dumps(payload, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"Probe 622 PASS in {elapsed:.2f}s | RNG=0 | irreps={len(d_arr)} | HF_err={hf_err:.2e} | "
        f"beta_crit: J=0 ({beta_crit_j0:.4f}) -> dimer (13.1421) -> FULL-CHAIN ({beta_crit_chain:.4f}) "
        f"[TOTAL DROP = -{beta_crit_j0 - beta_crit_chain:.4f}!] | tail={max_tail:.2e} | SHA256={payload['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
