#!/usr/bin/env python3
"""
Probe 701 (0-RNG deterministic):
Convert core project calculations onto the Prism-WDM Photonic Computational Unit
(prism_photonic_unit.py) and measure accuracy, convergence, and improvement levers.

Benchmarks converted onto Prism-WDM Dual-Rail + FP64 Refinement:
  1. Two-Prism N-BK7 WDM Bank Check (8, 16, 32 channels across 450-650 nm).
  2. 4D D4 Yang-Mills Site Resolvent (L=6, N=648 sites, beta = 0.04..0.08, chi up to 25)
     — comparing preconditioner order k=1,2,3 and bit-depth B=4,6,8,10.
  3. 4f Optical Spectral Convolution (exact Parseval conservation check).
  4. SU(3) Weyl Quadrature Moments (Probe 700 conversion: E[chi^2], E[chi^4], E[chi^6], E[d_om^2])
     executed directly as passive dual-rail dot products across B = 4, 6, 8, 10, 12 bits.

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
    build_nbk7_prism_bank,
    dual_rail_dot_product,
    prism_4f_spectral_convolve,
    solve_prism_photonic,
)


def build_d4_site_adjacency(L: int) -> np.ndarray:
    """Build exact normalized D4 even-sublattice adjacency matrix (degree 24)."""
    assert L % 2 == 0 and L >= 4
    roots = []
    for i in range(4):
        for j in range(i + 1, 4):
            for si in (-1, 1):
                for sj in (-1, 1):
                    v = [0, 0, 0, 0]
                    v[i] = si
                    v[j] = sj
                    roots.append(tuple(v))
    assert len(roots) == 24

    sites = []
    idx = {}
    for x0 in range(L):
        for x1 in range(L):
            for x2 in range(L):
                for x3 in range(L):
                    if (x0 + x1 + x2 + x3) % 2 == 0:
                        s = (x0, x1, x2, x3)
                        idx[s] = len(sites)
                        sites.append(s)
    n = len(sites)
    A = np.zeros((n, n), dtype=np.float64)
    for u_i, s in enumerate(sites):
        for r in roots:
            t = ((s[0] + r[0]) % L, (s[1] + r[1]) % L, (s[2] + r[2]) % L, (s[3] + r[3]) % L)
            A[u_i, idx[t]] += 1.0 / 24.0
    return A


def su3_weyl_grid(n: int = 96):
    ts = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    t1, t2 = np.meshgrid(ts, ts, indexing="ij")
    t3 = -(t1 + t2)
    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    w = (np.abs((z1 - z2) * (z1 - z3) * (z2 - z3)) ** 2) / (6.0 * n * n)
    chi = (z1 + z2 + z3).real / 3.0
    im_chi = (z1 + z2 + z3).imag / 3.0
    return w.ravel(), chi.ravel(), im_chi.ravel()


def main() -> None:
    # 1. Two-prism N-BK7 WDM channel banks
    prism_checks = []
    for W in (8, 16, 32):
        bank = build_nbk7_prism_bank(n_channels=W, lam_min_nm=450.0, lam_max_nm=650.0)
        prism_checks.append({
            "W_channels": W,
            "angular_spread_deg": round(bank.angular_spread_deg, 6),
            "roundtrip_collimation_err_rad": bank.roundtrip_collimation_err_rad,
        })
        assert bank.roundtrip_collimation_err_rad < 1e-14

    # 2. Convert 4D D4 Yang-Mills resolvent (L=6, N=648 sites) to Prism-WDM unit
    L = 6
    adj = build_d4_site_adjacency(L)
    n_sites = adj.shape[0]
    assert n_sites == (L**4) // 2
    b_src = np.zeros(n_sites, dtype=np.float64)
    b_src[0] = 1.0  # unit delta impulse at origin

    ym_sweep = []
    for beta in (0.04, 0.06, 0.075, 0.08):
        M_sys = np.eye(n_sites) - (12.0 * beta) * adj
        ref_x = np.linalg.solve(M_sys, b_src)
        chi_exact = 1.0 / (1.0 - 12.0 * beta)
        for order in (1, 2, 3):
            x_hat, rec = solve_prism_photonic(
                M_sys,
                b_src,
                bits=6,
                precond_order=order,
                tol=1e-12,
                max_iters=300,
                insertion_loss_db=0.5,
                adaptive_bits=True,
                ref_x=ref_x,
            )
            chi_est = float(np.sum(x_hat))
            ym_sweep.append({
                "beta": beta,
                "chi_exact": round(chi_exact, 4),
                "precond_order": order,
                "bits_init": rec.bits_initial,
                "bits_final": rec.bits_final,
                "converged": rec.converged,
                "iterations": rec.iterations,
                "eta_holder": round(rec.eta_holder, 5),
                "rel_err_vs_fp64": rec.rel_err_vs_fp64,
                "chi_err": abs(chi_est - chi_exact),
                "enob_est": round(rec.enob_est, 2),
            })

    # Also run bit-depth improvement sweep at beta = 0.075, order = 2
    M_075 = np.eye(n_sites) - (12.0 * 0.075) * adj
    ref_075 = np.linalg.solve(M_075, b_src)
    bit_sweep = []
    for B in (4, 6, 8, 10):
        _, rec = solve_prism_photonic(
            M_075, b_src, bits=B, precond_order=2, tol=1e-12, max_iters=300, adaptive_bits=False, ref_x=ref_075
        )
        bit_sweep.append({
            "bits": B,
            "converged": rec.converged,
            "iterations": rec.iterations,
            "eta_holder": round(rec.eta_holder, 5),
            "rel_err_vs_fp64": rec.rel_err_vs_fp64,
            "enob_est": round(rec.enob_est, 2),
        })

    # 3. 4f Optical Spectral Convolution Check (256-sample Gaussian pulse * kernel)
    grid = np.linspace(-4.0, 4.0, 256, endpoint=False)
    sig = np.exp(-grid**2)
    ker = np.exp(-2.0 * grid**2)
    y_conv, parseval_err = prism_4f_spectral_convolve(sig, ker)
    ref_conv = np.fft.ifft(np.fft.fft(sig) * np.fft.fft(ker)).real
    conv_err = float(np.max(np.abs(y_conv - ref_conv)))
    assert parseval_err < 1e-14 and conv_err < 1e-14

    # 4. Convert SU(3) Weyl quadrature moments (Probe 700) to Dual-Rail Prism Dot Products
    w, chi, im_chi = su3_weyl_grid(96)
    d_om = chi - (-0.5 * chi - (math.sqrt(3.0) / 2.0) * im_chi)
    targets = {
        "E_chi2": (chi**2, 1.0 / 18.0),
        "E_chi4": (chi**4, 1.0 / 108.0),
        "E_chi6": (chi**6, 65.0 / 23328.0),
        "E_d_omega_sq": (d_om**2, 1.0 / 6.0),
    }
    weyl_dual_rail = []
    for name, (vec, exact_val) in targets.items():
        row = {"moment": name, "exact": exact_val, "by_bits": {}}
        for B in (4, 6, 8, 10, 12):
            est, err = dual_rail_dot_product(w, vec, bits=B)
            row["by_bits"][str(B)] = {"dual_rail": est, "abs_err": err}
        weyl_dual_rail.append(row)

    all_pass = (
        all(r["roundtrip_collimation_err_rad"] < 1e-14 for r in prism_checks)
        and all(r["converged"] for r in ym_sweep)
        and parseval_err < 1e-14
    )

    report = {
        "probe": "probe_701_prism_photonic_unit_conversion_benchmark",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_used": 0,
        "epistemic_tier": "Tier 1A deterministic emulation & verification (NOT physical optical hardware)",
        "prism_wdm_banks": prism_checks,
        "d4_ym_resolvent_L6_N648_order_sweep": ym_sweep,
        "d4_ym_beta_075_bit_sweep": bit_sweep,
        "optical_4f_convolution": {
            "N": 256,
            "parseval_rel_err": parseval_err,
            "max_abs_err": conv_err,
        },
        "su3_weyl_dual_rail_moments": weyl_dual_rail,
        "ALL_PASS": bool(all_pass),
    }

    out = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\probe_701_prism_photonic_unit_conversion_benchmark.json")
    raw = json.dumps(report, indent=2) + "\n"
    out.write_text(raw, encoding="utf-8")
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    print(f"WROTE {out.name} | SHA256={sha} | ALL_PASS={all_pass}")
    print("\n=== TWO-PRISM N-BK7 WDM BANKS ===")
    for p in prism_checks:
        print(f"  W={p['W_channels']:2d} | spread={p['angular_spread_deg']:.4f} deg | collim_err={p['roundtrip_collimation_err_rad']:.2e} rad")
    print("\n=== D4 YM RESOLVENT (L=6, N=648): PRECONDITIONER ORDER SWEEP (init 6-bit, adaptive) ===")
    for r in ym_sweep:
        print(
            f"  beta={r['beta']:.3f} (chi={r['chi_exact']:5.1f}) | ord={r['precond_order']} "
            f"| bits={r['bits_init']}->{r['bits_final']} | iters={r['iterations']:3d} "
            f"| eta={r['eta_holder']:.4f} | err={r['rel_err_vs_fp64']:.2e} | ok={r['converged']}"
        )
    print("\n=== BIT-DEPTH SWEEP AT beta=0.075, order=2 (fixed bits) ===")
    for r in bit_sweep:
        print(f"  B={r['bits']:2d} | ok={str(r['converged']):5s} | iters={r['iterations']:3d} | eta={r['eta_holder']:.4f} | err={r['rel_err_vs_fp64']:.2e} | ENOB={r['enob_est']:.2f}")
    print("\n=== SU(3) WEYL MOMENTS VIA DUAL-RAIL PRISM DOT PRODUCT ===")
    for m in weyl_dual_rail:
        errs = " | ".join(f"B{b}:{m['by_bits'][b]['abs_err']:.2e}" for b in ("4", "6", "8", "10", "12"))
        print(f"  {m['moment']:12s} | {errs}")


if __name__ == "__main__":
    main()
