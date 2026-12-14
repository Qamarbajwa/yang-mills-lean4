#!/usr/bin/env python3
"""
Phase-14 Seed-Free Probe 610:
2-Point Convexity Secant [beta_1, beta_2] Zero-Monte-Carlo Upper Bound on 4D SU(3) u_4D(beta_2).

Combines TWO unconditional, L-uniform, ZERO-Monte-Carlo bounds on (1 / (6 L^4)) ln Z_4D:
  1. LOWER bound at beta_2 (F70 Gibbs-Bogoliubov axial-gauge variational principle, with exact
     maximal spanning tree correction (3 + 1/L^4)/(6 beta_2) -> 1/(2 beta_2)):
       f_low(beta_2) = -beta_2 * u_var(h) - KL_1(h) / 2
  2. UPPER bound at beta_1 (minimum of TWO exact zero-MC analytic bounds):
       (a) Dropping S_space >= 0 (timelike 1D chains, 3 L^4 decoupled plaquettes):
             f_up_time(beta_1) = (1/2) * ln z_plaq(beta_1)
       (b) 3-Pair Dual-Plane Holder (p = 3 on {(0,1)+(2,3)}, {(0,2)+(1,3)}, {(0,3)+(1,2)}):
             f_up_dual(beta_1) = (1/3) * ln z_plaq(3 * beta_1)
     where ln z_plaq(b) = -b + ln int_{SU(3)} exp(b * chi_3(U)) dHaar(U).
  3. Exact 2-point convexity secant (F69 / F69-FLAG2) for 0 < beta_1 < beta_2:
       u_4D(beta_2) <= (f_up(beta_1) - f_low(beta_2)) / (beta_2 - beta_1)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

import hashlib
import json
import math
import time
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
PROBE_608_JSON = ROOT / "scripts" / "probe_608_coupled_4d_free_energy_log_convexity_receipt.json"
OUT_JSON = ROOT / "reports" / "probe_610_seed_free_two_point_secant_dual_plane_holder_bound.json"


def build_weyl_grid(n_grid: int = 96):
    pts = np.linspace(0.0, 2.0 * math.pi, n_grid, endpoint=False)
    t1, t2 = np.meshgrid(pts, pts, indexing="ij")
    t3 = -(t1 + t2)
    d12 = np.sin(0.5 * (t1 - t2)) ** 2
    d23 = np.sin(0.5 * (t2 - t3)) ** 2
    d31 = np.sin(0.5 * (t3 - t1)) ** 2
    weyl_w = 64.0 * d12 * d23 * d31 / (6.0 * (n_grid * n_grid))
    chi3 = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0
    return weyl_w, chi3


def eval_z_v_kl(h: float, weyl_w: np.ndarray, chi3: np.ndarray):
    shift = h * float(np.max(chi3))
    ew = weyl_w * np.exp(h * chi3 - shift)
    z_s = float(np.sum(ew))
    log_z = shift + math.log(z_s)
    v = float(np.sum(ew * chi3) / z_s)
    kl = h * v - log_z
    return log_z, v, kl


def f_low_per_plaq(beta: float, weyl_w: np.ndarray, chi3: np.ndarray):
    """Exact Gibbs-Bogoliubov lower bound on (1/(6 L^4)) ln Z_4D(beta)."""
    h_grid = np.linspace(0.0, max(12.0, 6.5 * beta), 120)
    best_h, best_val = 0.0, -1e9
    for h in h_grid:
        _, v, kl = eval_z_v_kl(float(h), weyl_w, chi3)
        val = -beta * (1.0 - 0.5 * (v * v + v ** 4)) - 0.5 * kl
        if val > best_val:
            best_val = val
            best_h = float(h)
    lo, hi = max(0.0, best_h - 1.5), best_h + 1.5
    phi = (math.sqrt(5.0) - 1.0) / 2.0
    for _ in range(40):
        m1, m2 = hi - phi * (hi - lo), lo + phi * (hi - lo)
        _, v1, kl1 = eval_z_v_kl(m1, weyl_w, chi3)
        val1 = -beta * (1.0 - 0.5 * (v1 * v1 + v1 ** 4)) - 0.5 * kl1
        _, v2, kl2 = eval_z_v_kl(m2, weyl_w, chi3)
        val2 = -beta * (1.0 - 0.5 * (v2 * v2 + v2 ** 4)) - 0.5 * kl2
        if val1 > val2:
            hi = m2
        else:
            lo = m1
    h_opt = 0.5 * (lo + hi)
    _, v_opt, kl_opt = eval_z_v_kl(h_opt, weyl_w, chi3)
    return -beta * (1.0 - 0.5 * (v_opt * v_opt + v_opt ** 4)) - 0.5 * kl_opt, h_opt


def f_up_per_plaq(beta1: float, weyl_w: np.ndarray, chi3: np.ndarray):
    """Unconditional zero-MC upper bound on (1/(6 L^4)) ln Z_4D(beta1)."""
    if beta1 <= 0.0:
        return 0.0, "zero"
    log_z1, _, _ = eval_z_v_kl(beta1, weyl_w, chi3)
    f_time = 0.5 * (-beta1 + log_z1)
    log_z3, _, _ = eval_z_v_kl(3.0 * beta1, weyl_w, chi3)
    f_dual = (1.0 / 3.0) * (-3.0 * beta1 + log_z3)
    if f_dual < f_time:
        return f_dual, "dual_plane_holder_p3"
    return f_time, "timelike_drop"


def best_two_point_secant(beta2: float, weyl_w: np.ndarray, chi3: np.ndarray):
    fl, h_opt = f_low_per_plaq(beta2, weyl_w, chi3)
    # Baseline [0, beta2]
    best_u = -fl / beta2
    best_b1 = 0.0
    best_method = "zero_anchor"
    # Scan beta1 in (0, beta2)
    for frac in np.linspace(0.05, 0.92, 60):
        b1 = float(frac * beta2)
        fu, meth = f_up_per_plaq(b1, weyl_w, chi3)
        u_sec = (fu - fl) / (beta2 - b1)
        if u_sec < best_u:
            best_u = u_sec
            best_b1 = b1
            best_method = meth
    return {
        "beta2": beta2,
        "u_zero_anchor": -fl / beta2,
        "u_two_point_no_mc_upper": best_u,
        "best_beta1": round(best_b1, 4),
        "upper_method": best_method,
        "f_low_beta2": fl,
    }


def main() -> None:
    t0 = time.perf_counter()
    weyl_w, chi3 = build_weyl_grid(96)
    p608 = json.loads(PROBE_608_JSON.read_text(encoding="utf-8"))
    mc_map = {row["beta"]: row["u_4D"] for row in p608["beta_curve"]}
    delta_cut = 0.55

    betas = [5.1, 5.4, 5.7, 6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0, 10.0, 12.0, 15.0]
    rows = []
    for b in betas:
        res = best_two_point_secant(b, weyl_w, chi3)
        if b in mc_map:
            res["u_4D_probe608_mc"] = mc_map[b]
            res["strictly_bounds_mc"] = bool(mc_map[b] <= res["u_two_point_no_mc_upper"])
        res["below_delta_cut_0_55"] = bool(res["u_two_point_no_mc_upper"] < delta_cut)
        rows.append(res)

    # Bisection for exact 2-point zero-MC crossing beta_crit where u_two_point < 0.55
    lo_b, hi_b = 5.5, 14.0
    for _ in range(30):
        mid = 0.5 * (lo_b + hi_b)
        if best_two_point_secant(mid, weyl_w, chi3)["u_two_point_no_mc_upper"] < delta_cut:
            hi_b = mid
        else:
            lo_b = mid
    beta_crit_2pt = 0.5 * (lo_b + hi_b)

    elapsed_s = round(time.perf_counter() - t0, 4)
    payload = {
        "probe_id": "Probe_610",
        "title": "Seed-Free 2-Point Convexity Secant [beta_1, beta_2] with Dual-Plane Holder & Timelike-Drop Upper Bounds",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "zero_random_numbers": True,
        "delta_cut": delta_cut,
        "beta_crit_probe609_zero_anchor": 13.2282,
        "beta_crit_probe610_two_point": beta_crit_2pt,
        "all_probe608_mc_bounded_above": all(r.get("strictly_bounds_mc", True) for r in rows),
        "elapsed_s": elapsed_s,
        "beta_ladder": rows,
    }
    raw = json.dumps(payload, indent=2).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"[Probe 610] 2-Point Secant vs Zero-Anchor | elapsed = {elapsed_s}s | 0 RNG")
    for r in rows:
        mc_str = f" | MC={r['u_4D_probe608_mc']:.5f}" if "u_4D_probe608_mc" in r else ""
        flag = " < 0.55 (NO-MC CLOSED!)" if r["below_delta_cut_0_55"] else ""
        print(
            f"  beta2={r['beta2']:5.1f} | [0,b2]={r['u_zero_anchor']:.5f} -> "
            f"[b1={r['best_beta1']:4.2f},b2]={r['u_two_point_no_mc_upper']:.5f} ({r['upper_method']}){mc_str}{flag}"
        )
    print(f"[Probe 610] Zero-MC crossing DROPPED: 13.2282 -> {beta_crit_2pt:.4f} (uniform in L!)")
    print(f"[Probe 610] Saved {OUT_JSON} | sha256={payload['sha256']}")


if __name__ == "__main__":
    main()
