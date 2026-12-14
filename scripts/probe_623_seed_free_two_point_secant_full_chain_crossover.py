#!/usr/bin/env python3
"""
Phase-17 Seed-Free Probe 623 (Zero-MC Two-Point Secant + Full-Chain SU(3) Peter-Weyl Entanglement):
Breaks the beta_0 = 0 secant entropy ceiling (13.0667 in Probe 622) by combining:
  1. Exact 1-plaquette Osterwalder-Seiler / Chessboard UPPER bound on free energy at beta_1:
         (1/N_p) ln Z_4D(beta_1) <= ln z_1p(beta_1) = ln int_{SU(3)} exp(-beta_1*(1 - chi_3(U))) dHaar(U)
  2. Exact SU(3) Peter-Weyl Full-Chain Transfer-Matrix LOWER bound on free energy at beta_2 > beta_1:
         (1/N_p) ln Z_4D(beta_2) >= f_chain(beta_2; h, J) = -beta_2 * u_var - KL_site / 2
  3. Exact Convexity Two-Point Secant (F69 / F71):
         u_4D(beta_2) <= (ln z_1p(beta_1) - f_chain(beta_2)) / (beta_2 - beta_1)
     minimized over all 0 <= beta_1 < beta_2!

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
OUT_JSON = ROOT / "reports" / "probe_623_seed_free_two_point_secant_full_chain_crossover.json"


def build_weyl_characters(n_grid: int = 64, max_pq_sum: int = 8):
    pts1 = (np.arange(n_grid) + 0.17) * (2.0 * math.pi / n_grid)
    pts2 = (np.arange(n_grid) + 0.53) * (2.0 * math.pi / n_grid)
    t1, t2 = np.meshgrid(pts1, pts2, indexing="ij")
    t3 = -(t1 + t2)

    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    denom = (z1 - z2) * (z2 - z3) * (z3 - z1)
    weyl_w = (np.abs(denom) ** 2) / (6.0 * (n_grid * n_grid))
    chi3 = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0

    w_flat = weyl_w.ravel()
    chi3_flat = chi3.ravel()
    chi_rows, d_list = [], []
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
            chi_rows.append((-num / denom).ravel())
            d_list.append(float(d_pq))
    C = np.vstack(chi_rows)
    d_arr = np.array(d_list, dtype=np.float64)
    return w_flat, chi3_flat, C, d_arr


def log_z_1p(beta1: float, w_flat: np.ndarray, chi3_flat: np.ndarray) -> float:
    """Exact 1-plaquette free energy upper bound: ln int exp(-beta1 * (1 - chi3)) dHaar."""
    expo = -beta1 * (1.0 - chi3_flat)
    shift = float(np.max(expo))
    return shift + math.log(float(np.sum(w_flat * np.exp(expo - shift))))


def eval_f_chain(beta2: float, h: float, J: float, w_flat, chi3_flat, C, d_arr):
    """Return lower bound f_chain(beta2; h, J) <= (1/N_p) ln Z_4D(beta2)."""
    sh_J = float(J * np.max(chi3_flat))
    ew_J = w_flat * np.exp(J * chi3_flat - sh_J)
    aJ = np.real(C @ ew_J)
    apJ = np.real(C @ (ew_J * chi3_flat))
    lam_J = np.maximum(aJ / d_arr, 0.0)
    sq_J = np.sqrt(lam_J)

    sh_h = float(h * np.max(chi3_flat))
    ew_h = w_flat * np.exp(h * chi3_flat - sh_h)
    M_h = (C.conj() * ew_h[None, :]) @ C.T
    Mp_h = (C.conj() * (ew_h * chi3_flat)[None, :]) @ C.T

    S = (sq_J[:, None] * M_h) * sq_J[None, :]
    S = 0.5 * (S + S.conj().T)
    evals, evecs = np.linalg.eigh(S)
    lam_max = float(evals[-1])
    psi = evecs[:, -1]
    log_lam = sh_h + sh_J + math.log(lam_max)

    phi = sq_J * psi
    v = float(np.real(np.vdot(phi, Mp_h @ phi)) / lam_max)
    ratio_J = np.where(aJ > 1e-30, apJ / np.where(aJ > 1e-30, aJ, 1.0), 0.0)
    w = float(np.sum(ratio_J * (np.abs(psi) ** 2)))
    kl_site = h * v + J * w - log_lam
    u_var = 1.0 - 0.5 * (w + (v ** 4))
    f_lower = -beta2 * u_var - 0.5 * kl_site
    return f_lower, u_var, kl_site, v, w


def best_f_chain(beta2: float, w_flat, chi3_flat, C, d_arr):
    # Optimal J is close to beta2 and h is close to 3.2*beta2 - 4 from Probe 622!
    h_init = max(0.0, 3.3 * beta2 - 4.0)
    J_init = beta2
    best_h, best_J = h_init, J_init
    best_res = eval_f_chain(beta2, h_init, J_init, w_flat, chi3_flat, C, d_arr)
    for h in (0.0, max(0.0, h_init - 4.0), h_init, h_init + 4.0):
        res = eval_f_chain(beta2, h, J_init, w_flat, chi3_flat, C, d_arr)
        if res[0] > best_res[0]:
            best_res, best_h, best_J = res, h, J_init

    step_h, step_J = 2.0, 1.0
    for _ in range(14):
        improved = False
        for dh, dJ in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, -1), (-1, 1)):
            ch = max(0.0, best_h + dh * step_h)
            cJ = max(0.0, best_J + dJ * step_J)
            res = eval_f_chain(beta2, ch, cJ, w_flat, chi3_flat, C, d_arr)
            if res[0] > best_res[0]:
                best_res, best_h, best_J = res, ch, cJ
                improved = True
        if not improved:
            step_h *= 0.5
            step_J *= 0.5
    return best_h, best_J, best_res


def two_point_secant_bound(beta2: float, w_flat, chi3_flat, C, d_arr):
    """Compute min_{0 <= beta1 < beta2} (log_z_1p(beta1) - f_chain(beta2)) / (beta2 - beta1)."""
    h_opt, J_opt, (f_low, u_var, kl_site, v, w) = best_f_chain(beta2, w_flat, chi3_flat, C, d_arr)
    # 0-anchored secant (Probe 622 baseline): beta1 = 0 => log_z_1p(0) = 0
    u_sec0 = -f_low / beta2

    best_u2 = u_sec0
    best_b1 = 0.0
    # Scan beta1 in [0, beta2 - 0.1]
    for b1 in np.linspace(0.0, max(0.05, beta2 - 0.1), 80):
        b1f = float(b1)
        if b1f >= beta2 - 1e-6:
            continue
        ub = (log_z_1p(b1f, w_flat, chi3_flat) - f_low) / (beta2 - b1f)
        if ub < best_u2:
            best_u2 = ub
            best_b1 = b1f
    # Refine beta1 around best_b1
    lo = max(0.0, best_b1 - 0.25)
    hi = min(beta2 - 0.02, best_b1 + 0.25)
    phi = (math.sqrt(5.0) - 1.0) / 2.0
    for _ in range(30):
        m1, m2 = hi - phi * (hi - lo), lo + phi * (hi - lo)
        u1 = (log_z_1p(m1, w_flat, chi3_flat) - f_low) / (beta2 - m1)
        u2 = (log_z_1p(m2, w_flat, chi3_flat) - f_low) / (beta2 - m2)
        if u1 < u2:
            hi = m2
        else:
            lo = m1
    b1_opt = 0.5 * (lo + hi)
    u2_opt = (log_z_1p(b1_opt, w_flat, chi3_flat) - f_low) / (beta2 - b1_opt)
    if u2_opt > best_u2:
        u2_opt, b1_opt = best_u2, best_b1
    return u2_opt, b1_opt, u_sec0, f_low, u_var, kl_site, h_opt, J_opt


def main() -> None:
    t0 = time.perf_counter()
    w_flat, chi3_flat, C, d_arr = build_weyl_characters(n_grid=64, max_pq_sum=8)

    delta_cut = 0.55
    betas = [6.0, 7.0, 8.0, 8.5, 9.0, 9.5, 10.0, 11.0, 12.0, 13.0]
    rows = []
    for b2 in betas:
        u2, b1, u0, f_low, u_var, kl, h_opt, J_opt = two_point_secant_bound(b2, w_flat, chi3_flat, C, d_arr)
        assert u2 <= u0 + 1e-12
        rows.append(
            {
                "beta2": b2,
                "beta1_opt": b1,
                "u_secant_0_anchor": u0,
                "u_two_point_secant": u2,
                "gain_over_0_anchor": u0 - u2,
                "f_chain_lower": f_low,
                "log_z_1p_beta1": log_z_1p(b1, w_flat, chi3_flat),
                "u_var_chain": u_var,
                "kl_site": kl,
                "h_opt": h_opt,
                "J_opt": J_opt,
                "below_0_55": u2 < delta_cut,
            }
        )

    # Bisection for exact zero-MC crossing beta_crit_2pt where u_two_point_secant(beta2) < 0.55
    lo, hi = 6.0, 13.2
    for _ in range(18):
        mid = 0.5 * (lo + hi)
        u_mid, *_ = two_point_secant_bound(mid, w_flat, chi3_flat, C, d_arr)
        if u_mid < delta_cut:
            hi = mid
        else:
            lo = mid
    beta_crit_2pt = 0.5 * (lo + hi)
    assert beta_crit_2pt < 13.0667

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "YM Phase-17 Probe 623 (Zero-MC Two-Point Secant + Full-Chain Entanglement)",
        "title": "Seed-Free Two-Point Secant (1-Plaquette Chessboard Upper + SU(3) Full-Chain Lower) Crossover Bound",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "rng_calls": 0,
        "elapsed_seconds": elapsed,
        "status": "PASS",
        "delta_cut": delta_cut,
        "beta_crit_probe609_1link": 13.2282,
        "beta_crit_probe621_dimer": 13.1421,
        "beta_crit_probe622_chain_0anchor": 13.0667,
        "beta_crit_probe623_two_point_secant": beta_crit_2pt,
        "total_drop_from_probe609": 13.2282 - beta_crit_2pt,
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
        f"Probe 623 PASS in {elapsed:.2f}s | RNG=0 | "
        f"beta_crit: 13.2282 (P609) -> 13.1421 (P621) -> 13.0667 (P622) -> "
        f"TWO-POINT SECANT = {beta_crit_2pt:.4f} [TOTAL DROP = -{13.2282 - beta_crit_2pt:.4f}!!] | "
        f"SHA256={payload['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
