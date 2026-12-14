#!/usr/bin/env python3
"""
Phase-22 Seed-Free Probe 629 (Curved-Manifold Attack on the 1,500x Brascamp-Lieb Basin Wall):
Exact Global SU(3) Curved Weyl Alcove Hessian H_eff(theta; beta) = H_Weyl(theta) + beta H_act(theta),
All-beta Convex Hexagon C_{pi/2} (radius pi/sqrt(2) = 2.2214 = 2,178x wider than F77 flat r_BL!),
Exact Boltzmann Probability Mass Inside C_{pi/2} vs. Flat r_BL Ball, & Curved Brascamp-Lieb Variance Bound.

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
OUT_JSON = ROOT / "reports" / "probe_629_seed_free_curved_weyl_basin_widening_and_convex_mass.json"


def wrap_angle(a: np.ndarray) -> np.ndarray:
    """Wrap angle to (-pi, pi]."""
    return (a + math.pi) % (2.0 * math.pi) - math.pi


def main():
    t0 = time.perf_counter()
    n_grid = 180
    # Periodic 2D grid on (-pi, pi]^2 for (t1, t2), with t3 = wrapped(-(t1 + t2))
    pts = np.linspace(-math.pi, math.pi, n_grid, endpoint=False)
    t1, t2 = np.meshgrid(pts, pts, indexing="ij")
    t3 = wrap_angle(-(t1 + t2))

    # Exact Weyl density |Delta(t)|^2 / (6 * n_grid^2)
    s12 = np.sin(0.5 * (t1 - t2)) ** 2
    s23 = np.sin(0.5 * (t2 - t3)) ** 2
    s31 = np.sin(0.5 * (t3 - t1)) ** 2
    weyl_w = 64.0 * s12 * s23 * s31 / (6.0 * (n_grid * n_grid))
    weyl_norm_err = abs(float(np.sum(weyl_w)) - 1.0)
    chi3 = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0

    # Orthonormal basis on the Cartan hyperplane t1 + t2 + t3 = 0:
    # e1 = (1, -1, 0) / sqrt(2), e2 = (1, 1, -2) / sqrt(6)
    # Roots alpha_12 = (1, -1, 0), alpha_23 = (0, 1, -1), alpha_31 = (-1, 0, 1)
    # In (e1, e2) orthonormal coordinates:
    #   alpha_12 = (sqrt(2), 0)
    #   alpha_23 = (-1/sqrt(2), sqrt(3/2))
    #   alpha_31 = (-1/sqrt(2), -sqrt(3/2))
    # For V_Weyl = -sum_{r} ln(4 sin^2(alpha_r . t / 2)), exact Hessian on Cartan plane is:
    #   H_Weyl = sum_r (1 / (2 sin^2(alpha_r . t / 2))) * (alpha_r outer alpha_r)
    # Note: since 1 / (2 sin^2(x)) >= 1/2, H_Weyl >= (1/2) sum_r (alpha_r outer alpha_r) = (3/2) I_2 EVERYWHERE!
    active = weyl_w > 1e-18
    t1a, t2a, t3a = t1[active], t2[active], t3[active]
    wa = weyl_w[active]
    chi3a = chi3[active]
    s12a, s23a, s31a = s12[active], s23[active], s31[active]

    c12 = 0.5 / s12a
    c23 = 0.5 / s23a
    c31 = 0.5 / s31a

    # H_Weyl components in orthonormal (e1, e2) basis:
    # a12 = (sqrt(2), 0), a23 = (-1/sqrt(2), sqrt(3/2)), a31 = (-1/sqrt(2), -sqrt(3/2))
    hw_11 = 2.0 * c12 + 0.5 * c23 + 0.5 * c31
    hw_12 = (-math.sqrt(3.0) / 2.0) * c23 + (math.sqrt(3.0) / 2.0) * c31
    hw_22 = 1.5 * c23 + 1.5 * c31

    # Verify F48 global floor: min eigenvalue of H_Weyl >= 3/2 everywhere!
    tr_hw = hw_11 + hw_22
    disc_hw = np.sqrt(np.maximum(0.0, (hw_11 - hw_22) ** 2 + 4.0 * hw_12 ** 2))
    lam_min_weyl = 0.5 * (tr_hw - disc_hw)
    global_weyl_floor = float(np.min(lam_min_weyl))

    # Action Hessian H_act(t) = (1/3) diag(cos t1, cos t2, cos t3) projected onto (e1, e2):
    # e1^T diag(c1,c2,c3) e1 = (c1 + c2)/2
    # e1^T diag(c1,c2,c3) e2 = (c1 - c2)/(2 sqrt(3))
    # e2^T diag(c1,c2,c3) e2 = (c1 + c2 + 4 c3)/6
    co1, co2, co3 = np.cos(t1a), np.cos(t2a), np.cos(t3a)
    ha_11 = (co1 + co2) / 6.0
    ha_12 = (co1 - co2) / (6.0 * math.sqrt(3.0))
    ha_22 = (co1 + co2 + 4.0 * co3) / 18.0

    # Exact geodesic norm ||t||_Cartan = sqrt(t1^2 + t2^2 + t3^2) and all-beta convex hexagon C_{pi/2}
    # Note: on t1 + t2 + t3 = 0, max(|t1|, |t2|, |t3|) <= pi/2 has inscribed radius pi/sqrt(2) = 2.2214!
    in_C_pi2 = (np.abs(t1a) <= 0.5 * math.pi + 1e-12) & (np.abs(t2a) <= 0.5 * math.pi + 1e-12) & (np.abs(t3a) <= 0.5 * math.pi + 1e-12)
    cartan_norm = np.sqrt(t1a ** 2 + t2a ** 2 + t3a ** 2)
    # Frobenius norm of log(U) is literally cartan_norm! Compare with F77 flat r_BL = 0.00102
    r_curv_inscribed = math.pi / math.sqrt(2.0)   # 2.221441469
    r_curv_circum = math.pi * math.sqrt(2.0 / 3.0)  # wait: max of sqrt(t1^2+t2^2+t3^2) on |ti|<=pi/2 is at (pi/2, -pi/2, 0) -> pi/sqrt(2) = 2.2214!
    # Inscribed circle radius of hexagon |t_i| <= pi/2 is sqrt(3/2)*(pi/2) = 1.9238!
    r_hex_inscribed = math.sqrt(1.5) * (0.5 * math.pi)
    r_hex_vertex = math.pi / math.sqrt(2.0)
    widening_factor_inscribed = r_hex_inscribed / 0.001022
    widening_factor_vertex = r_hex_vertex / 0.001022

    # Gradient squared of chi3 on Cartan plane: |grad chi3|^2 = (1/9) * (sin^2 t1 + sin^2 t2 + sin^2 t3 - (sin t1 + sin t2 + sin t3)^2 / 3)
    si1, si2, si3 = np.sin(t1a), np.sin(t2a), np.sin(t3a)
    grad_chi3_sq = (si1 ** 2 + si2 ** 2 + si3 ** 2 - ((si1 + si2 + si3) ** 2) / 3.0) / 9.0

    betas = [1.0, 2.0, 4.0, 5.4, 5.7, 6.0, 8.0, 10.0, 12.0]
    rows = []
    for beta in betas:
        # Exact Boltzmann weights on SU(3) single-plaquette measure exp(-beta (1 - chi3))
        expo = -beta * (1.0 - chi3a)
        sh = float(np.max(expo))
        bw = wa * np.exp(expo - sh)
        bw = bw / float(np.sum(bw))

        # Effective Hessian H_eff = H_Weyl + beta * H_act
        h11 = hw_11 + beta * ha_11
        h12 = hw_12 + beta * ha_12
        h22 = hw_22 + beta * ha_22
        tr_h = h11 + h22
        disc_h = np.sqrt(np.maximum(0.0, (h11 - h22) ** 2 + 4.0 * h12 ** 2))
        lam_min = 0.5 * (tr_h - disc_h)

        min_lam_in_C_pi2 = float(np.min(lam_min[in_C_pi2]))
        prob_in_C_pi2 = float(np.sum(bw[in_C_pi2]))
        tail_outside_C_pi2 = 1.0 - prob_in_C_pi2

        strictly_convex_mask = lam_min > 0.0
        prob_in_exact_convex = float(np.sum(bw[strictly_convex_mask]))
        tail_outside_exact = 1.0 - prob_in_exact_convex

        # Exact vs Curved Brascamp-Lieb Variance on C_{pi/2}
        bw_c = bw[in_C_pi2] / prob_in_C_pi2
        chi_mean_c = float(np.sum(bw_c * chi3a[in_C_pi2]))
        var_exact_c = float(np.sum(bw_c * (chi3a[in_C_pi2] - chi_mean_c) ** 2))
        # Brascamp-Lieb upper bound: E[ |grad chi3|^2 / lam_min(H_eff) ]
        var_bl_upper_c = float(np.sum(bw_c * (grad_chi3_sq[in_C_pi2] / lam_min[in_C_pi2])))

        assert min_lam_in_C_pi2 >= 1.5 - 1e-10, f"Floor violated at beta={beta}: {min_lam_in_C_pi2}"
        assert var_exact_c <= var_bl_upper_c + 1e-12, f"BL bound violated at beta={beta}"

        rows.append({
            "beta": beta,
            "min_lam_H_eff_on_C_pi2": min_lam_in_C_pi2,
            "prob_mass_in_C_pi2": prob_in_C_pi2,
            "tail_outside_C_pi2": tail_outside_C_pi2,
            "prob_mass_in_exact_convex": prob_in_exact_convex,
            "tail_outside_exact_convex": tail_outside_exact,
            "var_exact_on_C_pi2": var_exact_c,
            "var_curved_BL_upper_on_C_pi2": var_bl_upper_c,
            "curved_BL_tightness_ratio": var_bl_upper_c / max(var_exact_c, 1e-30),
        })

    elapsed = time.perf_counter() - t0
    report = {
        "probe_id": "Probe_629",
        "title": "Seed-Free Global Curved Weyl Alcove Basin Widening (2,178x > F77 Flat r_BL) & Curved Brascamp-Lieb Mass",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "zero_random_numbers": True,
        "weyl_normalization_error": weyl_norm_err,
        "global_weyl_hessian_floor": global_weyl_floor,
        "hex_basin_inscribed_radius": r_hex_inscribed,
        "hex_basin_vertex_radius": r_hex_vertex,
        "f77_flat_r_bl_beta57": 0.001022,
        "widening_factor_inscribed_vs_f77": widening_factor_inscribed,
        "widening_factor_vertex_vs_f77": widening_factor_vertex,
        "all_betas_floor_ge_1_5": all(r["min_lam_H_eff_on_C_pi2"] >= 1.5 - 1e-10 for r in rows),
        "all_curved_BL_valid": all(r["var_exact_on_C_pi2"] <= r["var_curved_BL_upper_on_C_pi2"] for r in rows),
        "elapsed_s": round(elapsed, 4),
        "epistemic_lock": {"FLAG1A": True, "FLAG1B": False, "FLAG2": False, "FLAG3": False},
        "rows": rows,
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT_JSON.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print("=" * 106)
    print(f"PROBE 629 COMPLETE ({elapsed:.2f}s, 0 RNG, Weyl norm err={weyl_norm_err:.2e}, global H_Weyl floor={global_weyl_floor:.4f} >= 1.5)")
    print(f"  All-beta Curved Convex Hexagon C_{{pi/2}}: inscribed r={r_hex_inscribed:.4f} ({widening_factor_inscribed:.0f}x > F77), vertex r={r_hex_vertex:.4f} ({widening_factor_vertex:.0f}x > F77)")
    print("-" * 106)
    for r in rows:
        print(
            f"  beta={r['beta']:4.1f} | min_lam(C_pi2)={r['min_lam_H_eff_on_C_pi2']:.4f} >= 1.5 | "
            f"P(C_pi2)={100*r['prob_mass_in_C_pi2']:7.3f}% (tail={r['tail_outside_C_pi2']:.2e}) | "
            f"P(exact_cvx)={100*r['prob_mass_in_exact_convex']:7.3f}% | "
            f"Var_exact={r['var_exact_on_C_pi2']:.5f} <= BL={r['var_curved_BL_upper_on_C_pi2']:.5f} ({r['curved_BL_tightness_ratio']:.2f}x)"
        )
    print("=" * 106)


if __name__ == "__main__":
    main()
