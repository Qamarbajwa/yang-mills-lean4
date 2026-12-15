"""
Probe 633 (0-RNG):
  Track 1: Exact k = 2 Four-Axis Temporal-Comb Bound & +50% Legendre Margin Jump
  Track 2: k = 12/7 Chessboard 3D-Cube-Tube Littlewood-Richardson Transfer Matrix
  Track 3: 1-Link Haar Variance Floor Inside Clebsch-Gordan + OS SDP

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
from scipy.optimize import linprog

t0 = time.perf_counter()

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "reports" / "probe_633_four_axis_temporal_comb_and_chessboard_cube_tube.json"


# ==============================================================================
# 0. Exact 80x80 Weyl-Torus Quadrature & 91-Irrep Full-Chain Lower Bound (F85/P626)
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


def log_z_1p(b: float, w_flat, chi3_flat) -> float:
    if b <= 0.0:
        return 0.0
    ex = -b * (1.0 - chi3_flat)
    m = float(np.max(ex))
    return m + math.log(float(np.sum(w_flat * np.exp(ex - m))))


def optimal_f_low_91(beta2: float, w_flat, chi3_flat, C, d_arr) -> float:
    def eval_c(h: float, J: float) -> float:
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


# ==============================================================================
# TRACK 1: Exact k = 2 Four-Axis Temporal-Comb Bound
# ==============================================================================
def f_up_k2_finite_L(beta1: float, L: int, w_flat, chi3_flat) -> float:
    return ((L - 1.0) / (2.0 * L)) * log_z_1p(2.0 * beta1, w_flat, chi3_flat)


def f_up_k2_limit(beta1: float, w_flat, chi3_flat) -> float:
    return 0.5 * log_z_1p(2.0 * beta1, w_flat, chi3_flat)


def f_up_k3_limit(beta1: float, w_flat, chi3_flat) -> float:
    return (1.0 / 3.0) * log_z_1p(3.0 * beta1, w_flat, chi3_flat)


def legendre_margin_for_k(k: float, u_target: float, w_flat, chi3_flat):
    # Maximize -b1 * u_target - (1/k) * ln z_1p(k * b1) over b1 >= 0
    best_b1 = 0.0
    best_val = 0.0
    for b1 in np.linspace(0.0, 6.0, 1201):
        val = -float(b1) * u_target - (1.0 / k) * log_z_1p(k * float(b1), w_flat, chi3_flat)
        if val > best_val:
            best_val = val
            best_b1 = float(b1)
    # Fine grid around best_b1
    lo = max(0.0, best_b1 - 0.02)
    hi = best_b1 + 0.02
    for b1 in np.linspace(lo, hi, 401):
        val = -float(b1) * u_target - (1.0 / k) * log_z_1p(k * float(b1), w_flat, chi3_flat)
        if val > best_val:
            best_val = val
            best_b1 = float(b1)
    return best_val, best_b1


# ==============================================================================
# TRACK 2: k = 12/7 Chessboard 3D-Cube-Tube Littlewood-Richardson Transfer Matrix
# ==============================================================================
def f_up_cube_tube(beta1: float, w_flat, chi3_flat, C, d_arr):
    if beta1 <= 0.0:
        return 0.0, 0.0, 0.0
    gamma = (12.0 / 7.0) * beta1
    ew = w_flat * np.exp(-gamma * (1.0 - chi3_flat))
    z1p = float(np.sum(ew))
    c_tilde = np.real(C @ ew) / d_arr

    # Exact sum_R N_{Q,R}^{Q'} d_R c_tilde_R = int chi_Q conj(chi_{Q'}) exp(gamma*(chi3 - 1)) dU
    K = np.real((C * ew[None, :]) @ C.conj().T)
    c2 = c_tilde ** 2
    M = (c2[:, None] * K) * c2[None, :]
    M = 0.5 * (M + M.T)
    evals = np.linalg.eigvalsh(M)
    lam_trunc = float(evals[-1])

    # Parseval tail bound: sum_{all Q} d_Q^2 |c_tilde_Q|^2 = z_1p(2*gamma)
    z1p_2g = math.exp(log_z_1p(2.0 * gamma, w_flat, chi3_flat))
    captured_sq = float(np.sum((d_arr ** 2) * (c_tilde ** 2)))
    tail_sq = max(0.0, z1p_2g - captured_sq)
    # Since |K_{Q,Q'}| <= 1 and d_Q >= 1, ||M - M_trunc||_op <= 2 * z1p^2 * tail_sq + tail_sq^2
    tail_rem = 2.0 * (z1p ** 2) * tail_sq + (tail_sq ** 2)
    lam_upper = lam_trunc + tail_rem

    # 2 independent plaquettes + 5 transfer-matrix plaquettes = 7 active out of 12 (total coupling (7/12)*(12/7)*beta1 = beta1)
    f_tube = (2.0 / 12.0) * math.log(z1p) + (1.0 / 12.0) * math.log(lam_upper)
    return f_tube, tail_rem, lam_upper


# ==============================================================================
# TRACK 3: 1-Link Haar Variance Floor Inside Clebsch-Gordan + OS SDP
# ==============================================================================
def solve_track3_sdp_with_haar_floor(s: float, f_low_val: float):
    if s <= 0.0:
        return 0.0, 1.0, True
    # Variables: [x1, x2, y2, w_12, w_ch, w_f8p, w_f8c, c_yy_p, c_yy_c, w_8_net, w_22]
    n_vars = 11
    A_eq = [
        [16.0 - 2.0 * s, 3.0 * s, -s, -s, -4.0 * s, s, 4.0 * s, (2.0 / 3.0) * s, (8.0 / 3.0) * s, 0.0, 0.0],
        [0.0, 0.0, 0.0, 16.0, 0.0, 0.0, 0.0, 0.0, 0.0, -s, 0.0],
    ]
    b_eq = [s, 0.0]

    A_ub, b_ub = [], []

    def add(row, rhs):
        A_ub.append(row)
        b_ub.append(rhs)

    # Clebsch-Gordan [1, chi3, chi6, chi8] bounds
    add([0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0], 1.0)
    add([-3.0, 9.0, -9.0, 0, 0, 0, 0, 0, 0, 0, 0], 6.0)
    add([3.0, -9.0, 9.0, 0, 0, 0, 0, 0, 0, 0, 0], 2.0)

    # Gram positivity x2 >= x1^2
    for t in np.linspace(0.0, 1.0, 41):
        add([2.0 * t, -1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0], t ** 2)
    # 3x3 Schur positivity: w_12, w_ch, w_f8p, w_f8c >= 2 x1^2 - 1
    for idx in [3, 4, 5, 6]:
        for t in np.linspace(0.0, 1.0, 31):
            row = [0.0] * n_vars
            row[0] = 4.0 * t
            row[idx] = -1.0
            add(row, 1.0 + 2.0 * (t ** 2))
    # |c_yy| <= y2
    for idx in [7, 8]:
        r1 = [0.0] * n_vars; r1[2] = -1.0; r1[idx] = 1.0; add(r1, 0.0)
        r2 = [0.0] * n_vars; r2[2] = -1.0; r2[idx] = -1.0; add(r2, 0.0)
    # HS triangle: w_12, w_ch, w_f8p, w_f8c >= 4 x1 - 3
    for idx in [3, 4, 5, 6]:
        row = [0.0] * n_vars
        row[0] = 4.0
        row[idx] = -1.0
        add(row, 3.0)
    # Level-2 w_8_net bounds
    add([1.0, 0, -4.0, 2.0, 0, 0, 0, 0, 0, 1.0, 0], 10.5)
    add([11.0, 0, -4.0, 12.0, 0, 0, 0, 0, 0, 1.0, 0], 23.0)
    add([11.0, 0, -4.0, 10.0, 0, 0, 0, 0, 0, -1.0, 0], 21.0)
    # OS Hankel positivity: w_12 >= x1^2, w_ch >= x1^2, w_22 >= w_12^2
    for t in np.linspace(0.0, 1.0, 31):
        add([2.0 * t, 0, 0, -1.0, 0, 0, 0, 0, 0, 0, 0], t ** 2)
        add([2.0 * t, 0, 0, 0, -1.0, 0, 0, 0, 0, 0, 0], t ** 2)
        add([0, 0, 0, 2.0 * t, 0, 0, 0, 0, 0, 0, -1.0], t ** 2)
    # Perimeter monotonicity
    add([-1.0, 0, 0, 1.0, 0, 0, 0, 0, 0, 0, 0], 0.0)
    add([-1.0, 0, 0, 0, 1.0, 0, 0, 0, 0, 0, 0], 0.0)
    add([0, 0, 0, -1.0, 0, 0, 0, 0, 0, 0, 1.0], 0.0)
    add([0, 0, 0, -1.0, 0, 1.0, 0, 0, 0, 0, 0], 0.0)
    add([0, 0, 0, 0, -1.0, 0, 1.0, 0, 0, 0, 0], 0.0)

    # NEW TRACK 3: Conditional 1-link Haar variance inequality:
    # 6 * w_1(s) >= c_haar * (6 + 6 * w_12(s) + 24 * w_ch(s))
    c_haar = (1.0 - math.exp(-12.0 * min(s, 0.25))) / 216.0
    add([-6.0, 0.0, 0.0, 6.0 * c_haar, 24.0 * c_haar, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], -6.0 * c_haar)

    # NEW TRACK 3: Rigorous f_low floor: w_1(s) >= max(0, 1 + f_low(s) / s)
    w1_floor = max(0.0, 1.0 + f_low_val / s)

    bounds = [
        (w1_floor, 1.0), (0.0, 1.0), (0.0, 0.75),
        (0.0, 1.0), (0.0, 1.0), (-0.5, 1.0), (-0.5, 1.0),
        (-0.75, 0.75), (-0.75, 0.75), (-12.0, 12.0), (0.0, 1.0),
    ]
    res_hi = linprog([-1.0] + [0.0] * (n_vars - 1), A_ub=A_ub, b_ub=b_ub, A_eq=A_eq, b_eq=b_eq, bounds=bounds, method="highs")
    res_lo = linprog([+1.0] + [0.0] * (n_vars - 1), A_ub=A_ub, b_ub=b_ub, A_eq=A_eq, b_eq=b_eq, bounds=bounds, method="highs")
    w_up = min(1.0, float(-res_hi.fun)) if res_hi.success else 1.0
    w_lo = max(w1_floor, float(res_lo.fun)) if res_lo.success else w1_floor
    # Check fake point (w_1=0, w_12=1/3, w_ch=0) violation
    fake_lhs = 6.0 * 0.0
    fake_rhs = c_haar * (6.0 + 6.0 * (1.0 / 3.0) + 0.0)
    fake_eliminated = (fake_lhs < fake_rhs) and (w_lo > 0.0)
    return w_up, w_lo, fake_eliminated


def solve_beta_crit(f_up_grid, w_flat, chi3_flat, C, d_arr, lo=9.5, hi=12.0):
    def eval_u(beta2: float) -> float:
        fl = optimal_f_low_91(beta2, w_flat, chi3_flat, C, d_arr)
        best = -fl / beta2
        for b1, fu in f_up_grid:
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


def main() -> None:
    w_flat, chi3_flat, C, d_arr = build_weyl_characters(n_grid=80, max_pq_sum=12)

    # Track 1: k = 2 vs k = 3 Legendre margin and finite-L peeling
    l3, b1_k3 = legendre_margin_for_k(3.0, 0.55, w_flat, chi3_flat)
    l2, b1_k2 = legendre_margin_for_k(2.0, 0.55, w_flat, chi3_flat)
    peeling_rows = []
    for b1 in [1.0, 2.15, 3.225, 4.0]:
        peeling_rows.append({
            "beta1": b1,
            "L2": round(f_up_k2_finite_L(b1, 2, w_flat, chi3_flat), 6),
            "L3": round(f_up_k2_finite_L(b1, 3, w_flat, chi3_flat), 6),
            "L4": round(f_up_k2_finite_L(b1, 4, w_flat, chi3_flat), 6),
            "k2_limit": round(f_up_k2_limit(b1, w_flat, chi3_flat), 6),
            "k3_F72": round(f_up_k3_limit(b1, w_flat, chi3_flat), 6),
        })

    b1_grid = np.linspace(0.5, 5.5, 101)
    k3_grid = [(float(b1), f_up_k3_limit(float(b1), w_flat, chi3_flat)) for b1 in b1_grid]
    k2_grid = [(float(b1), f_up_k2_limit(float(b1), w_flat, chi3_flat)) for b1 in b1_grid]
    beta_crit_k3 = solve_beta_crit(k3_grid, w_flat, chi3_flat, C, d_arr, lo=11.0, hi=12.1)
    beta_crit_k2 = solve_beta_crit(k2_grid, w_flat, chi3_flat, C, d_arr, lo=10.0, hi=11.5)

    # Track 2: k = 12/7 Chessboard 3D-Cube-Tube Littlewood-Richardson Transfer Matrix
    tube_rows = []
    tube_grid = []
    for b1 in np.linspace(0.5, 5.5, 101):
        fb1 = float(b1)
        ft, trem, lam_u = f_up_cube_tube(fb1, w_flat, chi3_flat, C, d_arr)
        fk2 = f_up_k2_limit(fb1, w_flat, chi3_flat)
        tube_grid.append((fb1, ft))
        if abs(fb1 - 1.0) < 1e-9 or abs(fb1 - 2.15) < 1e-9 or abs(fb1 - 3.2) < 1e-9 or abs(fb1 - 4.0) < 1e-9 or abs(fb1 - 5.0) < 1e-9:
            tube_rows.append({
                "beta1": round(fb1, 3),
                "f_up_tube_12_7": round(ft, 6),
                "f_up_k2_comb": round(fk2, 6),
                "tube_minus_k2": round(ft - fk2, 6),
                "tail_rem": float(f"{trem:.3e}"),
            })
    beta_crit_tube = solve_beta_crit(tube_grid, w_flat, chi3_flat, C, d_arr, lo=8.0, hi=11.5)
    combined_grid = [(b1, min(fk2, ft)) for (b1, fk2), (_, ft) in zip(k2_grid, tube_grid)]
    beta_crit_best = solve_beta_crit(combined_grid, w_flat, chi3_flat, C, d_arr, lo=8.0, hi=11.5)

    # Track 3: 1-Link Haar Variance Floor Inside Clebsch-Gordan + OS SDP
    track3_rows = []
    all_strictly_below_1 = True
    for s in [0.5, 1.0, 1.5, 2.0, 4.5, 5.7, 6.0, 8.0, 8.7979, 10.0, 10.85, 11.75]:
        fl_s = optimal_f_low_91(s, w_flat, chi3_flat, C, d_arr)
        w_up, w_lo, fake_elim = solve_track3_sdp_with_haar_floor(s, fl_s)
        u_max = 1.0 - w_lo
        if u_max >= 1.0 or not fake_elim:
            all_strictly_below_1 = False
        track3_rows.append({
            "beta": s,
            "w_lo_haar_sdp": round(w_lo, 6),
            "w_up_haar_sdp": round(w_up, 6),
            "u_min_haar_sdp": round(1.0 - w_up, 6),
            "u_max_haar_sdp": round(u_max, 6),
            "fake_point_eliminated": fake_elim,
        })

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "Probe_633",
        "title": "0-RNG Four-Axis Temporal-Comb (k=2), 3D-Cube-Tube (k=12/7), and Haar Variance Floor SDP",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "rng_calls": 0,
        "track1_k2_temporal_comb": {
            "legendre_margin_k3": round(l3, 6),
            "opt_beta1_k3": round(b1_k3, 4),
            "legendre_margin_k2": round(l2, 6),
            "opt_beta1_k2": round(b1_k2, 4),
            "legendre_ratio_k2_over_k3": round(l2 / l3, 6),
            "beta_crit_k3_baseline": round(beta_crit_k3, 6),
            "beta_crit_k2": round(beta_crit_k2, 6),
            "delta_k2_vs_k3": round(beta_crit_k2 - beta_crit_k3, 6),
            "peeling_rows": peeling_rows,
        },
        "track2_k12_7_cube_tube": {
            "beta_crit_tube_only": round(beta_crit_tube, 6),
            "beta_crit_combined_best": round(beta_crit_best, 6),
            "delta_best_vs_k2": round(beta_crit_best - beta_crit_k2, 6),
            "sample_rows": tube_rows,
        },
        "track3_haar_variance_floor_sdp": {
            "all_beta_strictly_below_1": all_strictly_below_1,
            "rows": track3_rows,
        },
        "elapsed_seconds": round(elapsed, 4),
    }

    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"Probe 633 DONE in {elapsed:.2f}s | 0 RNG")
    print(f"Track 1 (k=2): margin {l3:.5f} (b1={b1_k3:.3f}) -> {l2:.5f} (b1={b1_k2:.3f}) [+{100*(l2/l3 - 1):.1f}%] | beta_crit: {beta_crit_k3:.4f} -> {beta_crit_k2:.4f} (delta={beta_crit_k2 - beta_crit_k3:+.4f})")
    print(f"Track 2 (k=12/7 tube): beta_crit_tube={beta_crit_tube:.4f} | combined_best={beta_crit_best:.4f}")
    for r in tube_rows:
        print(f"  b1={r['beta1']:4.2f} | tube={r['f_up_tube_12_7']:+.5f} | k2={r['f_up_k2_comb']:+.5f} | diff={r['tube_minus_k2']:+.5f} | tail={r['tail_rem']:.2e}")
    print(f"Track 3 (Haar floor SDP): all_strictly_below_1={all_strictly_below_1}")
    for r in track3_rows:
        print(f"  beta={r['beta']:7.4f} | u=[{r['u_min_haar_sdp']:.4f}, {r['u_max_haar_sdp']:.4f}] (w_lo={r['w_lo_haar_sdp']:.5f}) | elim={r['fake_point_eliminated']}")


if __name__ == "__main__":
    main()
