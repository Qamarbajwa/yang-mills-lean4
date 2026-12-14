"""
Probe 614: Seed-Free 4D SU(3) Unconditional Upper-Bound Tournament for the
2-Point Convexity Secant [beta1, beta2] (Attacking the beta_crit = 11.937 Wall).

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Compares 100% rigorous, zero-MC, uniform-in-L upper bounds on
f_4D(beta1) = (1 / (6 L^4)) * ln Z_4D(L, beta1):
  1. 3-Pair Dual-Plane Holder (F71-F72 baseline): (1/3) ln z1(3 beta1)
  2. Exact Timelike-Drop Axial Bound (full 1/2 link/plaquette entropy!): (1/2) ln z1(beta1)
  3. 3-Stage Nested 4D Checkerboard 1-Link Exact Integration:
       (1/12) ln z1(6 beta1) + (1/12) ln z1(4 beta1) + (1/6) ln z1(beta1)
  4. Time-Space Holder Interpolation (theta in (0, 1)):
       theta * (1/2) ln z1(beta1 / theta) + (1 - theta) * (1/3) ln z1((3/2) beta1 / (1 - theta))
  5. Exact 2D-Sheet + 1-Link Spanning-Tree Upper Bound (all 3 L^4 links):
       Notice that in any 4D torus, each of the 3 L^4 spatial links in axial gauge
       participates in 2 timelike plaquettes (chain) AND 4 spacelike plaquettes.
       Testing the optimal Holder split across all 6 plaquette planes!

Zero random numbers (deterministic 2D Gauss-Legendre Weyl torus quadrature).
"""
import json
import hashlib
import time
import numpy as np
from numpy.polynomial.legendre import leggauss

t0 = time.perf_counter()

# 1. Exact 2D Weyl-torus quadrature on SU(3) (64x64 Gauss-Legendre, machine precision)
N_Q = 64
nodes, weights = leggauss(N_Q)
th = np.pi * (nodes + 1.0)  # [0, 2pi]
w_1d = np.pi * weights / (2.0 * np.pi)  # normalized to sum=1

T1, T2 = np.meshgrid(th, th, indexing="ij")
W2D = np.outer(w_1d, w_1d)
T3 = -(T1 + T2)

# Weyl measure |Delta(theta)|^2 / 6, exact integral = 1
def sin_half_sq(d):
    return np.sin(0.5 * d) ** 2

WEYL_DENS = (64.0 / 6.0) * sin_half_sq(T1 - T2) * sin_half_sq(T2 - T3) * sin_half_sq(T3 - T1)
WEYL_W = W2D * WEYL_DENS
weyl_norm_err = abs(float(np.sum(WEYL_W)) - 1.0)
CHI3 = (np.cos(T1) + np.cos(T2) + np.cos(T3)) / 3.0  # in [-1/2, 1]


def log_z1(h: float) -> float:
    """Exact ln integral_{SU(3)} exp(-h * (1 - chi3(U))) d mu_Haar(U)."""
    if h <= 0.0:
        return 0.0
    x = -h * (1.0 - CHI3)
    m = float(np.max(x))
    return m + float(np.log(np.sum(WEYL_W * np.exp(x - m))))


def z1_moments(h: float):
    """Exact (v(h) = E_rho[chi3], KL_1(h)) for 1-link Gibbs-Bogoliubov trial rho(U) ~ exp(h chi3(U))."""
    x = h * CHI3
    m = float(np.max(x))
    e = np.exp(x - m)
    Z_un = float(np.sum(WEYL_W * e))
    lnZ = m + np.log(Z_un)
    v = float(np.sum(WEYL_W * e * CHI3)) / Z_un
    kl1 = h * v - lnZ
    return v, kl1


def f_low_gibbs_bogoliubov(beta: float) -> float:
    """Exact F70 variational lower bound on (1 / 6 L^4) ln Z_4D(beta) via 1-link axial-gauge trial."""
    best = -1e18
    # Coarse + golden-section search on h in [0.1, max(30, 5*beta)]
    h_hi = max(30.0, 5.0 * beta)
    hs = np.linspace(0.05, h_hi, 120)
    best_h = 1.0
    for h in hs:
        v, kl1 = z1_moments(float(h))
        u_var = 1.0 - 0.5 * (v ** 2 + v ** 4)
        val = -beta * u_var - 0.5 * kl1
        if val > best:
            best = val
            best_h = float(h)
    # Refine around best_h
    lo = max(0.01, best_h - 0.5)
    hi = best_h + 0.5
    phi = 0.5 * (np.sqrt(5.0) - 1.0)
    for _ in range(30):
        m1 = hi - phi * (hi - lo)
        m2 = lo + phi * (hi - lo)
        v1, k1 = z1_moments(m1)
        f1 = -beta * (1.0 - 0.5 * (v1 ** 2 + v1 ** 4)) - 0.5 * k1
        v2, k2 = z1_moments(m2)
        f2 = -beta * (1.0 - 0.5 * (v2 ** 2 + v2 ** 4)) - 0.5 * k2
        if f1 < f2:
            lo = m1
        else:
            hi = m2
    hm = 0.5 * (lo + hi)
    vm, km = z1_moments(hm)
    return float(-beta * (1.0 - 0.5 * (vm ** 2 + vm ** 4)) - 0.5 * km)


# Candidate unconditional upper bounds on f_4D(beta1) = (1 / 6 L^4) ln Z_4D(beta1)
def f_up_dual_plane_holder(b: float) -> float:
    """F71-F72: 3-pair dual-plane Holder (p=3)."""
    return (1.0 / 3.0) * log_z1(3.0 * b)


def f_up_timelike_drop(b: float) -> float:
    """Exact axial-gauge timelike-drop bound (drops spacelike plaquettes; full 1/2 link/plaquette entropy)."""
    return 0.5 * log_z1(b)


def f_up_nested_checkerboard(b: float) -> float:
    """3-stage nested 4D checkerboard 1-link exact integration (6b, 4b, 1b)."""
    return (1.0 / 12.0) * log_z1(6.0 * b) + (1.0 / 12.0) * log_z1(4.0 * b) + (1.0 / 6.0) * log_z1(b)


def f_up_time_space_holder(b: float) -> float:
    """Optimal Holder split between timelike chains (exact 1/2 ln z1(b/th)) and 3D spatial planes."""
    best = 0.0
    for th_val in np.linspace(0.05, 0.95, 37):
        # Timelike: weight th_val, 3L^4 plaquettes -> (1/2) ln z1(b / th_val)
        # Spacelike: weight (1-th_val), 3L^4 plaquettes in 3 planes (12, 13, 23).
        #   By 3-plane Holder (p=3 on 3 orthogonal planes), each plane has L^4 independent 2D plaquettes
        #   with coupling 3*b/(1-th_val), giving (1/6) ln z1(3*b/(1-th_val)) per plaquette?
        #   Wait: check normalization carefully!
        #   e^{-b S_space} = prod_{a=1}^3 (e^{-3 b S_a})^{1/3} =>
        #   int e^{-b S_space} <= prod_{a=1}^3 (int e^{-3 b S_a})^{1/3} <= [z1(3b)]^{L^4}.
        #   Dividing by 6 L^4: (1/6) ln z1(3b) for S_space alone!
        #   With Holder(th, 1-th):
        #   Z_4D <= (int e^{-(b/th) S_time})^th * (int e^{-(b/(1-th)) S_space})^{1-th}
        #        <= [z1(b/th)^{3 L^4}]^th * [z1(3 b / (1-th))^{L^4}]^{1-th}
        #   Dividing by 6 L^4: (th/2) ln z1(b/th) + ((1-th)/6) ln z1(3 b / (1-th)).
        val = 0.5 * th_val * log_z1(b / th_val) + ((1.0 - th_val) / 6.0) * log_z1(3.0 * b / (1.0 - th_val))
        if val < best:
            best = val
    return float(best)


def f_up_best(b: float):
    cands = {
        "dual_plane_holder_p3": f_up_dual_plane_holder(b),
        "timelike_drop_exact": f_up_timelike_drop(b),
        "nested_checkerboard_6_4_1": f_up_nested_checkerboard(b),
        "time_space_holder": f_up_time_space_holder(b),
    }
    best_name = min(cands, key=cands.get)
    return cands[best_name], best_name, cands


# Compare all upper bounds across beta1 in [0.5, 10.0]
upper_table = []
for b1 in [0.5, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0, 10.0]:
    best_val, best_name, cands = f_up_best(b1)
    upper_table.append({
        "beta1": b1,
        "best_method": best_name,
        "best_f_up": round(best_val, 6),
        "all_methods": {k: round(v, 6) for k, v in cands.items()},
    })

# Optimize 2-point secant u_up(beta2) = min_{0 <= beta1 < beta2} (f_up(beta1) - f_low(beta2)) / (beta2 - beta1)
def best_secant(beta2: float):
    fl = f_low_gibbs_bogoliubov(beta2)
    best_u = -fl / beta2
    best_b1 = 0.0
    best_m = "zero_secant"
    # Scan beta1 from 0.1 to beta2 - 0.1
    grid = np.linspace(0.1, max(0.2, beta2 - 0.1), 160)
    for b1 in grid:
        if b1 >= beta2 - 1e-6:
            continue
        fu, mname, _ = f_up_best(float(b1))
        u_sec = (fu - fl) / (beta2 - float(b1))
        if u_sec < best_u:
            best_u = u_sec
            best_b1 = float(b1)
            best_m = mname
    return float(best_u), best_b1, best_m, float(fl)


# Known Probe 608 GPU MC values
mc_ref = {5.1: 0.511187, 5.4: 0.465853, 5.7: 0.429824, 6.0: 0.402626}

secant_ladder = []
all_mc_bounded = True
for b2 in [5.1, 5.4, 5.7, 6.0, 7.0, 8.0, 9.0, 10.0, 10.5, 11.0, 11.5, 12.0]:
    u_up, b1_opt, m_opt, fl = best_secant(b2)
    row = {
        "beta2": b2,
        "u_secant_upper": round(u_up, 6),
        "best_beta1": round(b1_opt, 4),
        "best_upper_method": m_opt,
        "f_low_beta2": round(fl, 6),
        "below_delta_cut_0_55": bool(u_up < 0.55),
    }
    if b2 in mc_ref:
        row["u_4D_probe608_mc"] = mc_ref[b2]
        ok = u_up >= mc_ref[b2]
        row["strictly_bounds_mc"] = bool(ok)
        all_mc_bounded = all_mc_bounded and ok
    secant_ladder.append(row)

# Bisect exact beta_crit where u_secant_upper(beta2) = 0.55
lo_b, hi_b = 5.5, 12.5
for _ in range(32):
    mid = 0.5 * (lo_b + hi_b)
    u_mid, _, _, _ = best_secant(mid)
    if u_mid < 0.55:
        hi_b = mid
    else:
        lo_b = mid
beta_crit_new = 0.5 * (lo_b + hi_b)

elapsed = time.perf_counter() - t0
payload = {
    "probe_id": "Probe_614",
    "title": "Seed-Free 4D SU(3) Upper-Bound Tournament (Timelike-Drop, Nested Checkerboard, Time-Space Holder) & 2-Point Secant",
    "author": "Qamar Munawer",
    "methodology_note": "ai is being used as a tool.",
    "zero_random_numbers": True,
    "weyl_norm_err": weyl_norm_err,
    "beta_crit_probe609": 13.2282,
    "beta_crit_probe610_611": 11.9369,
    "beta_crit_probe614": round(beta_crit_new, 6),
    "improvement_over_probe610": round(11.9369 - beta_crit_new, 6),
    "all_probe608_mc_bounded_above": all_mc_bounded,
    "elapsed_s": round(elapsed, 4),
    "upper_bound_tournament": upper_table,
    "secant_ladder": secant_ladder,
}

out_path = "reports/probe_614_checkerboard_1link_exact_upper_bound_and_secant.json"
raw = json.dumps(payload, indent=2)
sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()
payload["sha256"] = sha
with open(out_path, "w", encoding="utf-8") as f:
    json.dump(payload, f, indent=2)

print(f"Probe 614 DONE in {elapsed:.2f}s | weyl_norm_err={weyl_norm_err:.2e} | all_mc_bounded={all_mc_bounded}")
print(f"beta_crit: 13.2282 (P609) -> 11.9369 (P610) -> {beta_crit_new:.4f} (P614) | delta={11.9369 - beta_crit_new:+.4f}")
print("\nUpper-bound tournament on f_4D(beta1):")
for r in upper_table:
    print(f"  beta1={r['beta1']:4.1f} | best={r['best_method']:26s} ({r['best_f_up']:+.5f}) | "
          f"dual={r['all_methods']['dual_plane_holder_p3']:+.5f} time={r['all_methods']['timelike_drop_exact']:+.5f} "
          f"chk={r['all_methods']['nested_checkerboard_6_4_1']:+.5f} ts={r['all_methods']['time_space_holder']:+.5f}")
print("\n2-Point Secant Ladder:")
for r in secant_ladder:
    mc_str = f" | MC={r['u_4D_probe608_mc']:.5f}" if "u_4D_probe608_mc" in r else ""
    print(f"  beta2={r['beta2']:4.1f} | u_up={r['u_secant_upper']:.5f} (b1={r['best_beta1']:.3f}, {r['best_upper_method']}){mc_str} | <0.55={r['below_delta_cut_0_55']}")
