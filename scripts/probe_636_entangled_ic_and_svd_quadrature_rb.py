"""
Probe 636 (0-RNG): Entangled 91-Irrep I^c + 1-Staple SVD Quadrature Rao-Blackwellized
                   f_low_RB(beta) Paired with k = 12/7 Cube-Tube Upper Bound

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

0 random numbers. Deterministic IEEE-754 float64.
"""
import hashlib
import json
import math
import time
from pathlib import Path
import numpy as np

t0 = time.perf_counter()

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "reports" / "probe_636_entangled_ic_and_svd_quadrature_rb.json"


# ==============================================================================
# 0. Exact 80x80 Weyl-Torus Quadrature & k=12/7 Cube-Tube Upper Bound
# ==============================================================================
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
    cos_mat = np.column_stack([np.cos(t1).ravel(), np.cos(t2).ravel(), np.cos(t3).ravel()])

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
    return w_flat, chi3_flat, cos_mat, C, d_arr


def log_z_1p(b: float, w_flat, chi3_flat) -> float:
    if b <= 0.0:
        return 0.0
    ex = -b * (1.0 - chi3_flat)
    m = float(np.max(ex))
    return m + math.log(float(np.sum(w_flat * np.exp(ex - m))))


def f_up_cube_tube(beta1: float, w_flat, chi3_flat, C, d_arr) -> float:
    if beta1 <= 0.0:
        return 0.0
    gamma = (12.0 / 7.0) * beta1
    ew = w_flat * np.exp(-gamma * (1.0 - chi3_flat))
    z1p = float(np.sum(ew))
    c_tilde = np.real(C @ ew) / d_arr
    K = np.real((C * ew[None, :]) @ C.conj().T)
    c2 = c_tilde ** 2
    M = (c2[:, None] * K) * c2[None, :]
    M = 0.5 * (M + M.T)
    lam_trunc = float(np.linalg.eigvalsh(M)[-1])
    z1p_2g = math.exp(log_z_1p(2.0 * gamma, w_flat, chi3_flat))
    captured_sq = float(np.sum((d_arr ** 2) * (c_tilde ** 2)))
    tail_sq = max(0.0, z1p_2g - captured_sq)
    tail_rem = 2.0 * (z1p ** 2) * tail_sq + (tail_sq ** 2)
    return (2.0 / 12.0) * math.log(z1p) + (1.0 / 12.0) * math.log(lam_trunc + tail_rem)


# ==============================================================================
# 1. Baseline 91-irrep f_low & Entangled I^c + 1-Staple SVD Quadrature f_low_RB
# ==============================================================================
def eval_chain_91(h: float, J: float, w_flat, chi3_flat, C, d_arr):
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
    return v, w, kl_site


def optimal_f_low_91(beta2: float, w_flat, chi3_flat, C, d_arr) -> float:
    def eval_c(h: float, J: float) -> float:
        v, w, kl_site = eval_chain_91(h, J, w_flat, chi3_flat, C, d_arr)
        u_var = 1.0 - 0.5 * (w + (v ** 4))
        return -beta2 * u_var - 0.5 * kl_site

    best_h, best_J = max(0.0, 3.3 * beta2 - 4.0), beta2
    best_f = eval_c(best_h, best_J)
    sh, sJ = 1.5, 0.75
    for _ in range(10):
        imp = False
        for dh, dJ in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ch, cJ = max(0.0, best_h + dh * sh), max(0.0, best_J + dJ * sJ)
            val = eval_c(ch, cJ)
            if val > best_f:
                best_f, best_h, best_J, imp = val, ch, cJ, True
        if not imp:
            sh *= 0.5
            sJ *= 0.5
    return best_f


def eval_1link_moments(h: float, w_flat, chi3_flat):
    if h <= 0.0:
        return 0.0, 0.0, w_flat
    ex = h * (chi3_flat - 1.0)
    m = float(np.max(ex))
    ew = w_flat * np.exp(ex - m)
    z = float(np.sum(ew))
    rho = ew / z
    v = float(np.sum(rho * chi3_flat))
    log_z = h + m + math.log(z)
    kl_1 = h * v - log_z
    return v, kl_1, rho


def optimal_f_low_rb_entangled_svd(beta: float, w_flat, chi3_flat, cos_mat, C, d_arr) -> float:
    """Entangled 91-irrep chain on (U_0, U_1) temporal columns + 1-link rho_h3 on U_3\\I_3
    + exact 1-staple SVD quadrature for I_3:
      - (0, 4) and (1, 4): 2 L^4 plaquettes -> E[w] = w_chain(h, J)
      - (0, 1):             1 L^4 plaquettes -> E[w] = v_chain(h, J)^4
      - I_3 (0.5 L^4 links): 3 L^4 plaquettes -> 0.5 * E_{S_1 ~ rho_h3}[ ln z_1p(beta * sigma_bar) - beta*(6 - sigma_bar) ]
      - KL penalty: 2 * kl_site(h, J) + 0.5 * kl_1(h3)
    """
    # Precompute 1D lookup table for g_1p(b) = ln z_1p(b) - (6*beta - b) on b in [0, 6*beta]
    b_grid = np.linspace(0.0, 6.0 * beta, 121)
    g_grid = np.array([log_z_1p(float(b), w_flat, chi3_flat) - (6.0 * beta - float(b)) for b in b_grid])

    def eval_rb(h: float, J: float, h3: float) -> float:
        v, w, kl_site = eval_chain_91(h, J, w_flat, chi3_flat, C, d_arr)
        v3, kl_3, rho3 = eval_1link_moments(h3, w_flat, chi3_flat)
        c_rest = 4.0 * (v ** 2) * v3 + v3
        # sigma_bar(t) = (1/3) sum_{a=1}^3 sqrt(1 + c_rest^2 + 2*c_rest*cos(t_a))
        sig_bar = np.mean(np.sqrt(np.maximum(0.0, 1.0 + c_rest * c_rest + 2.0 * c_rest * cos_mat)), axis=1)
        g_vals = np.interp(beta * sig_bar, b_grid, g_grid)
        e_rb = float(np.sum(rho3 * g_vals))
        non_i_term = beta * ((v ** 4 - 1.0) + 2.0 * (w - 1.0))
        return (non_i_term + 0.5 * e_rb - (2.0 * kl_site + 0.5 * kl_3)) / 6.0

    best_h, best_J, best_h3 = max(0.0, 3.3 * beta - 4.0), beta, max(1.0, 2.5 * beta)
    best_f = eval_rb(best_h, best_J, best_h3)
    sh, sJ, sh3 = 1.5, 0.75, 1.5
    for _ in range(9):
        imp = False
        for dh, dJ, dh3 in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)):
            ch = max(0.0, best_h + dh * sh)
            cJ = max(0.0, best_J + dJ * sJ)
            ch3 = max(0.0, best_h3 + dh3 * sh3)
            val = eval_rb(ch, cJ, ch3)
            if val > best_f:
                best_f, best_h, best_J, best_h3, imp = val, ch, cJ, ch3, True
        if not imp:
            sh *= 0.5
            sJ *= 0.5
            sh3 *= 0.5
    return best_f


def main() -> None:
    w_flat, chi3_flat, cos_mat, C, d_arr = build_weyl_characters(n_grid=80, max_pq_sum=12)

    b1_grid = np.linspace(0.5, 5.5, 101)
    tube_grid = [(float(b1), f_up_cube_tube(float(b1), w_flat, chi3_flat, C, d_arr)) for b1 in b1_grid]

    rows = []
    for b in [6.0, 7.0, 8.0, 8.7979, 9.5, 10.0, 10.5, 10.7404]:
        f91 = optimal_f_low_91(b, w_flat, chi3_flat, C, d_arr)
        frb_ent = optimal_f_low_rb_entangled_svd(b, w_flat, chi3_flat, cos_mat, C, d_arr)
        rows.append({
            "beta": b,
            "f_low_91": round(f91, 6),
            "f_low_RB_entangled_SVD": round(frb_ent, 6),
            "delta_RB_ent_vs_91": round(frb_ent - f91, 6),
        })

    def solve_beta_crit(flow_fn, lo=8.0, hi=11.5):
        def eval_u(beta2: float) -> float:
            fl = flow_fn(beta2)
            best = -fl / beta2
            for b1, fu in tube_grid:
                if b1 >= beta2 - 0.05:
                    continue
                u = (fu - fl) / (beta2 - b1)
                if u < best:
                    best = u
            return best

        for _ in range(18):
            mid = 0.5 * (lo + hi)
            if eval_u(mid) < 0.55:
                hi = mid
            else:
                lo = mid
        return 0.5 * (lo + hi)

    beta_crit_91 = solve_beta_crit(lambda b: optimal_f_low_91(b, w_flat, chi3_flat, C, d_arr))
    beta_crit_rb_ent = solve_beta_crit(lambda b: optimal_f_low_rb_entangled_svd(b, w_flat, chi3_flat, cos_mat, C, d_arr))

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "Probe_636",
        "title": "0-RNG Entangled 91-Irrep I^c + 1-Staple SVD Quadrature Rao-Blackwellized f_low",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "rng_calls": 0,
        "beta_crit_91_baseline": round(beta_crit_91, 6),
        "beta_crit_RB_entangled_SVD": round(beta_crit_rb_ent, 6),
        "delta_vs_10_7404": round(beta_crit_rb_ent - beta_crit_91, 6),
        "rows": rows,
        "elapsed_seconds": round(elapsed, 4),
    }

    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"Probe 636 DONE in {elapsed:.2f}s | 0 RNG")
    print(f"beta_crit_91={beta_crit_91:.4f} -> beta_crit_RB_entangled_SVD={beta_crit_rb_ent:.4f} (delta={beta_crit_rb_ent - beta_crit_91:+.4f})")
    for r in rows:
        print(f"  beta={r['beta']:7.4f} | f91={r['f_low_91']:+.5f} | fRB_ent={r['f_low_RB_entangled_SVD']:+.5f} | d={r['delta_RB_ent_vs_91']:+.5f}")


if __name__ == "__main__":
    main()
