#!/usr/bin/env python3
"""
Probe 702 (0-RNG deterministic) — Prism-WDM Photonic Computational Unit v2 Verification.

Head-to-head comparison against Probe 701 (v1):
  1. Fused-silica C-band (1530-1565 nm) vs N-BK7 visible (450-650 nm) two-prism WDM banks.
  2. v2 Minimum-Residual / Momentum-Accelerated Prism-WDM Solver (`solve_prism_photonic_cheb`)
     vs v1 plain fixed-point (`solve_prism_photonic`) on 4D D4 Yang-Mills resolvents
     (L=6, N=648, beta = 0.04, 0.06, 0.075, 0.080, 0.0825 -> chi up to 100.0!).
  3. Block-Floating-Point (BFP) Dual-Rail Dot Product vs global-scale Dual-Rail on
     SU(3) Weyl moments (E[chi^2], E[chi^4], E[chi^6], E[d_om^2]) at B = 6, 8, 10 bits.
  4. Physical analog noise-floor stress test (noise_eps = 0, 1e-4, 1e-3, 1e-2, 5e-2)
     on beta = 0.075 verifying exact FP64 residual convergence ceiling.

Epistemic Lock (Rule 3): Tier 1A deterministic emulation & verification.
Author: Qamar Munawer (ai is being used as a tool.)
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np

from prism_photonic_unit import (
    block_floating_point_dual_rail_dot,
    build_nbk7_prism_bank,
    dual_rail_dot_product,
    solve_prism_photonic,
    solve_prism_photonic_cheb,
)
from probe_701_prism_photonic_unit_conversion_benchmark import (
    build_d4_site_adjacency,
    su3_weyl_grid,
)


def main() -> None:
    # 1. Visible N-BK7 vs Telecom C-band Fused-Silica two-prism banks
    bank_vis = build_nbk7_prism_bank(n_channels=16, lam_min_nm=450.0, lam_max_nm=650.0, material="nbk7")
    bank_tel = build_nbk7_prism_bank(n_channels=16, lam_min_nm=1530.0, lam_max_nm=1565.0, material="fused_silica")
    assert bank_vis.roundtrip_collimation_err_rad < 1e-14
    assert bank_tel.roundtrip_collimation_err_rad < 1e-14

    # 2. v1 vs v2 solver head-to-head on 4D D4 resolvent (L=6, N=648, up to chi=100!)
    adj = build_d4_site_adjacency(6)
    n = adj.shape[0]
    b_src = np.zeros(n, dtype=np.float64)
    b_src[0] = 1.0

    h2h = []
    for beta in (0.04, 0.06, 0.075, 0.080, 0.0825):
        M = np.eye(n) - (12.0 * beta) * adj
        ref = np.linalg.solve(M, b_src)
        chi_ex = 1.0 / (1.0 - 12.0 * beta)
        _, r1 = solve_prism_photonic(
            M, b_src, bits=6, precond_order=2, tol=1e-12, max_iters=600, adaptive_bits=True, ref_x=ref
        )
        _, r2 = solve_prism_photonic_cheb(
            M, b_src, bits=6, precond_order=2, tol=1e-12, max_iters=200, adaptive_bits=True, ref_x=ref
        )
        speedup = r1.iterations / max(r2.iterations, 1)
        h2h.append({
            "beta": beta,
            "chi_exact": round(chi_ex, 2),
            "v1_ok": r1.converged,
            "v1_iters": r1.iterations,
            "v1_err": r1.rel_err_vs_fp64,
            "v2_ok": r2.converged,
            "v2_iters": r2.iterations,
            "v2_bits": r2.bits_final,
            "v2_err": r2.rel_err_vs_fp64,
            "speedup_v2_over_v1": round(speedup, 2),
        })

    # 3. BFP vs Global-Scale Dual-Rail Dot Product on SU(3) Weyl moments
    w, chi, im_chi = su3_weyl_grid(96)
    d_om = chi - (-0.5 * chi - (math.sqrt(3.0) / 2.0) * im_chi)
    targets = {
        "E_chi2": chi**2,
        "E_chi4": chi**4,
        "E_chi6": chi**6,
        "E_d_omega_sq": d_om**2,
    }
    bfp_cmp = []
    for name, vec in targets.items():
        for B in (6, 8, 10):
            _, err_glob = dual_rail_dot_product(w, vec, bits=B)
            _, err_bfp = block_floating_point_dual_rail_dot(w, vec, bits=B, block_size=64)
            imp = err_glob / max(err_bfp, 1e-16)
            bfp_cmp.append({
                "moment": name,
                "bits": B,
                "err_global": err_glob,
                "err_bfp_64": err_bfp,
                "gain_x": round(imp, 2),
            })

    # 4. Physical analog noise-floor stress test (beta = 0.075, v2 solver)
    M_075 = np.eye(n) - (12.0 * 0.075) * adj
    ref_075 = np.linalg.solve(M_075, b_src)
    noise_sweep = []
    for eps in (0.0, 1e-4, 1e-3, 1e-2, 5e-2):
        _, r = solve_prism_photonic_cheb(
            M_075, b_src, bits=6, precond_order=2, tol=1e-12, max_iters=200, noise_eps=eps, adaptive_bits=True, ref_x=ref_075
        )
        noise_sweep.append({
            "noise_eps": eps,
            "converged": r.converged,
            "iters": r.iterations,
            "rel_err_vs_fp64": r.rel_err_vs_fp64,
            "enob_est": round(r.enob_est, 2),
        })

    all_pass = (
        all(row["v2_ok"] and row["v2_err"] < 1e-10 for row in h2h)
        and all(row["converged"] for row in noise_sweep[:4])  # eps up to 1e-2!
    )

    report = {
        "probe": "probe_702_prism_photonic_unit_v2_upgrade_verify",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_used": 0,
        "epistemic_tier": "Tier 1A deterministic emulation & verification",
        "prism_banks": {
            "nbk7_vis_16ch": {
                "spread_deg": round(bank_vis.angular_spread_deg, 5),
                "collim_err_rad": bank_vis.roundtrip_collimation_err_rad,
            },
            "fused_silica_cband_16ch": {
                "spread_deg": round(bank_tel.angular_spread_deg, 5),
                "collim_err_rad": bank_tel.roundtrip_collimation_err_rad,
            },
        },
        "v1_vs_v2_d4_resolvent": h2h,
        "bfp_vs_global_weyl_moments": bfp_cmp,
        "noise_floor_stress_beta_075": noise_sweep,
        "ALL_PASS": bool(all_pass),
    }

    out = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\probe_702_prism_photonic_unit_v2_upgrade_verify.json")
    raw = json.dumps(report, indent=2) + "\n"
    out.write_text(raw, encoding="utf-8")
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    print(f"WROTE {out.name} | SHA256={sha} | ALL_PASS={all_pass}")
    print("\n=== TWO-PRISM WDM BANKS ===")
    print(f"  N-BK7 Visible (450-650nm):        spread={bank_vis.angular_spread_deg:.4f} deg | collim_err={bank_vis.roundtrip_collimation_err_rad:.2e}")
    print(f"  Fused Silica C-Band (1530-1565):  spread={bank_tel.angular_spread_deg:.4f} deg | collim_err={bank_tel.roundtrip_collimation_err_rad:.2e}")
    print("\n=== v1 (PLAIN) vs v2 (ACCELERATED) ON 4D D4 RESOLVENT (L=6, N=648, 6-bit) ===")
    for r in h2h:
        print(
            f"  beta={r['beta']:.4f} (chi={r['chi_exact']:5.1f}) | v1={r['v1_iters']:3d} it (ok={str(r['v1_ok']):5s}) "
            f"| v2={r['v2_iters']:2d} it (ok={str(r['v2_ok']):5s}, err={r['v2_err']:.2e}) | SPEEDUP={r['speedup_v2_over_v1']:5.2f}x"
        )
    print("\n=== BFP-64 vs GLOBAL-SCALE DUAL-RAIL ON SU(3) WEYL MOMENTS (B=6) ===")
    for r in bfp_cmp:
        if r["bits"] == 6:
            print(f"  {r['moment']:12s} | global={r['err_global']:.2e} | bfp64={r['err_bfp_64']:.2e} | gain={r['gain_x']:5.2f}x")
    print("\n=== NOISE-FLOOR STRESS TEST (beta=0.075, v2, 6-bit) ===")
    for r in noise_sweep:
        print(f"  eps={r['noise_eps']:.0e} | ok={str(r['converged']):5s} | iters={r['iters']:2d} | err={r['rel_err_vs_fp64']:.2e} | ENOB={r['enob_est']:.2f}")


if __name__ == "__main__":
    main()
