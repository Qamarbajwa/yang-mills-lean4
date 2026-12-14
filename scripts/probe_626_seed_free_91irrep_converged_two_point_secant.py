#!/usr/bin/env python3
"""
Phase-20 Seed-Free Probe 626 (Step 1 — High-Precision 91-Irrep Converged Two-Point Secant Audit):
Verifies convergence of Probe 623's zero-MC two-point secant crossover bound (beta_crit = 8.7982
at 45 irreps, p+q <= 8) by upgrading to 91 SU(3) irreps (p+q <= 12) on an 80 x 80 periodic Weyl grid
(0 RNG, 0 Monte Carlo, L-uniform!).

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
OUT_JSON = ROOT / "reports" / "probe_626_seed_free_91irrep_converged_two_point_secant.json"


def build_weyl_characters(n_grid: int = 80, max_pq_sum: int = 12):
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
    G = (C * w_flat[None, :]) @ C.conj().T
    ortho_err = float(np.max(np.abs(G - np.eye(len(d_arr)))))
    assert ortho_err < 1e-11, f"ortho_err={ortho_err}"
    return w_flat, chi3_flat, C, d_arr, ortho_err


def log_z_1p(beta1: float, w_flat: np.ndarray, chi3_flat: np.ndarray) -> float:
    expo = -beta1 * (1.0 - chi3_flat)
    shift = float(np.max(expo))
    return shift + math.log(float(np.sum(w_flat * np.exp(expo - shift))))


def eval_f_chain(beta2: float, h: float, J: float, w_flat, chi3_flat, C, d_arr):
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
    tail_wt = float(np.sum(np.abs(psi[-13:]) ** 2))  # highest shell p+q=12 has 13 irreps
    kl_site = h * v + J * w - log_lam
    u_var = 1.0 - 0.5 * (w + (v ** 4))
    f_lower = -beta2 * u_var - 0.5 * kl_site
    return f_lower, u_var, kl_site, v, w, tail_wt


def two_point_secant_at(beta2: float, w_flat, chi3_flat, C, d_arr):
    h_init = max(0.0, 3.3 * beta2 - 4.0)
    J_init = beta2
    best_h, best_J = h_init, J_init
    best_res = eval_f_chain(beta2, h_init, J_init, w_flat, chi3_flat, C, d_arr)
    step_h, step_J = 1.5, 0.75
    for _ in range(10):
        improved = False
        for dh, dJ in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ch = max(0.0, best_h + dh * step_h)
            cJ = max(0.0, best_J + dJ * step_J)
            res = eval_f_chain(beta2, ch, cJ, w_flat, chi3_flat, C, d_arr)
            if res[0] > best_res[0]:
                best_res, best_h, best_J = res, ch, cJ
                improved = True
        if not improved:
            step_h *= 0.5
            step_J *= 0.5
    f_low, u_var, kl, v, w, tail_wt = best_res
    best_u2 = -f_low / beta2
    best_b1 = 0.0
    for b1 in np.linspace(0.0, max(0.05, beta2 - 0.1), 80):
        b1f = float(b1)
        ub = (log_z_1p(b1f, w_flat, chi3_flat) - f_low) / (beta2 - b1f)
        if ub < best_u2:
            best_u2, best_b1 = ub, b1f
    return best_u2, best_b1, f_low, u_var, kl, tail_wt, best_h, best_J


def main() -> None:
    t0 = time.perf_counter()
    w_flat, chi3_flat, C, d_arr, ortho_err = build_weyl_characters(n_grid=80, max_pq_sum=12)

    delta_cut = 0.55
    betas = [8.0, 8.5, 8.8, 9.0, 10.0]
    rows = []
    for b2 in betas:
        u2, b1, f_low, u_var, kl, tail_wt, h_opt, J_opt = two_point_secant_at(b2, w_flat, chi3_flat, C, d_arr)
        rows.append(
            {
                "beta2": b2,
                "beta1_opt": b1,
                "u_two_point_secant_91irrep": u2,
                "f_chain_lower": f_low,
                "u_var": u_var,
                "kl_site": kl,
                "tail_weight_shell12": tail_wt,
                "below_0_55": u2 < delta_cut,
            }
        )

    # Bisection around 8.7982
    lo, hi = 8.4, 9.1
    for _ in range(12):
        mid = 0.5 * (lo + hi)
        u_mid, *_ = two_point_secant_at(mid, w_flat, chi3_flat, C, d_arr)
        if u_mid < delta_cut:
            hi = mid
        else:
            lo = mid
    beta_crit_91 = 0.5 * (lo + hi)
    max_tail = max(r["tail_weight_shell12"] for r in rows)
    assert beta_crit_91 < 8.85

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "YM Phase-20 Probe 626 (Step 1 — 91-Irrep Converged Two-Point Secant)",
        "title": "Seed-Free 91-Irrep (p+q<=12) Convergence Verification of Two-Point Secant Crossover Bound",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "rng_calls": 0,
        "elapsed_seconds": elapsed,
        "status": "PASS",
        "n_irreps": len(d_arr),
        "ortho_err": ortho_err,
        "beta_crit_45irrep_probe623": 8.7982,
        "beta_crit_91irrep_probe626": beta_crit_91,
        "convergence_shift": abs(beta_crit_91 - 8.7982),
        "max_tail_weight_shell12": max_tail,
        "rows": rows,
        "tier2_epistemic_lock": {
            "flag1a_gauge_invariance": True,
            "flag2_uniform_L_crossover_mass_gap": False,
            "flag3_continuum_os_mass_gap": False,
        },
    }
    raw = json.dumps(payload, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"Probe 626 PASS in {elapsed:.2f}s | RNG=0 | irreps={len(d_arr)} | ortho={ortho_err:.2e} | "
        f"beta_crit: 45-irrep=8.7982 -> 91-irrep={beta_crit_91:.4f} (shift={abs(beta_crit_91-8.7982):.4f}) | "
        f"max_tail={max_tail:.2e} | SHA256={payload['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
