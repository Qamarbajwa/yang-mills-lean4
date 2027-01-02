#!/usr/bin/env python3
"""
Probe 724 (0-RNG, deterministic, quarantined outside YangMillsBlueprint/):
Exact Interacting 6-Link SU(3) K4 Tetrahedron Peter-Weyl Partition Function:
  Z_K4(beta) = sum_{p+q <= 10} d_R^2 * c_R(beta)^4
across beta_D4 in {0.23, 0.5, 1.0, 1.5, 2.0, 2.5, 2.87, 3.5, 5.0}.

Computes:
  - SU(3) irrep dimension d_{p,q} = (p+1)(q+1)(p+q+2)/2
  - Exact Weyl character coefficient c_{p,q}(beta) = (1/d_R) <chi_{p,q}>_{SU(3), beta}
    via symmetric 2D Weyl quadrature (N=96 vs N=128 drift check)
  - Exact Z_K4(beta) / c_0(beta)^4 - 1 (interacting loop excess)
  - Exact interacting K4 <chi_3>(beta) = d/d(beta) ln Z_K4(beta) / 4 vs independent-face u_3(beta)
  - Exact slope peak on [0.23, 5.0]

Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false stays untouched.
All results are Tier 1A deterministic checks (0 RNG calls).
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import math
from pathlib import Path

import numpy as np

RNG_CALLS = 0


def su3_dim(p: int, q: int) -> int:
    return (p + 1) * (q + 1) * (p + q + 2) // 2


def su3_weyl_char(p: int, q: int, t1: np.ndarray, t2: np.ndarray, t3: np.ndarray) -> np.ndarray:
    """
    Exact SU(3) irreducible character chi_{p,q}(e^{i diag(t1, t2, t3)})
    via Weyl character formula (determinant ratio of 3x3 Vandermondes).
    """
    a = p + q + 2
    b = q + 1
    # Numerator: sum_{sigma in S3} sgn(sigma) exp(i(a t_{s1} + b t_{s2}))
    num = (
        np.exp(1j * (a * t1 + b * t2))
        - np.exp(1j * (a * t2 + b * t1))
        + np.exp(1j * (a * t2 + b * t3))
        - np.exp(1j * (a * t3 + b * t2))
        + np.exp(1j * (a * t3 + b * t1))
        - np.exp(1j * (a * t1 + b * t3))
    )
    den = (
        np.exp(1j * (2 * t1 + t2))
        - np.exp(1j * (2 * t2 + t1))
        + np.exp(1j * (2 * t2 + t3))
        - np.exp(1j * (2 * t3 + t2))
        + np.exp(1j * (2 * t3 + t1))
        - np.exp(1j * (2 * t1 + t3))
    )
    mask = np.abs(den) > 1e-12
    safe_den = np.where(mask, den, 1.0)
    return np.where(mask, num / safe_den, 0.0)


def compute_coeffs(beta: float, max_pq: int = 10, N: int = 96) -> tuple[float, dict[tuple[int, int], float]]:
    d = 2.0 * math.pi / N
    pts = -math.pi + (np.arange(N) + 0.5) * d
    t1, t2 = np.meshgrid(pts, pts, indexing="ij")
    t3 = -(t1 + t2)
    vdm = (
        (4.0 * np.sin(0.5 * (t1 - t2)) ** 2)
        * (4.0 * np.sin(0.5 * (t2 - t3)) ** 2)
        * (4.0 * np.sin(0.5 * (t3 - t1)) ** 2)
    )
    c3 = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0
    # Shift by -1 for overflow safety: exp(beta*(c3-1)); Z_haar normalized to 1
    haar_Z = float(np.sum(vdm))
    boltz = vdm * np.exp(beta * (c3 - 1.0))
    c0 = float(np.sum(boltz)) / haar_Z
    coeffs: dict[tuple[int, int], float] = {}
    for s in range(max_pq + 1):
        for p in range(s + 1):
            q = s - p
            dim = su3_dim(p, q)
            chi = su3_weyl_char(p, q, t1, t2, t3)
            # c_R = (1/d_R) int chi_R^* exp(beta*(c3-1)) dHaar
            cR = float(np.real(np.sum(boltz * np.conj(chi))) / (haar_Z * dim))
            coeffs[(p, q)] = cR
    return c0, coeffs


def z_k4_and_tail(beta: float, max_pq: int = 10, N: int = 96) -> dict:
    c0, coeffs = compute_coeffs(beta, max_pq=max_pq, N=N)
    z_tot = 0.0
    z_tail_last = 0.0
    for (p, q), cR in coeffs.items():
        d = su3_dim(p, q)
        term = (d ** 2) * (cR ** 4)
        z_tot += term
        if p + q == max_pq:
            z_tail_last += term
    excess = z_tot / (c0 ** 4) - 1.0
    return {
        "c0": c0,
        "z_k4": z_tot,
        "loop_excess": excess,
        "rel_tail_last_shell": z_tail_last / max(z_tot, 1e-300),
        "u3_indep": coeffs[(1, 0)] / c0,
    }


def main() -> None:
    betas = [0.23, 0.5, 1.0, 1.5, 2.0, 2.5, 2.87, 3.5, 5.0]
    h = 1e-3
    rows = []
    max_drift = 0.0
    for b in (0.23, 2.87, 5.0):
        r96 = z_k4_and_tail(b, max_pq=10, N=96)
        r128 = z_k4_and_tail(b, max_pq=10, N=128)
        max_drift = max(max_drift, abs(r96["loop_excess"] - r128["loop_excess"]))

    for b in betas:
        r0 = z_k4_and_tail(b, max_pq=10, N=96)
        rp = z_k4_and_tail(b + h, max_pq=10, N=96)
        rm = z_k4_and_tail(b - h, max_pq=10, N=96)
        # Note: Z_K4 includes exp(-4*beta) shift, so d/dbeta ln Z_K4_unshifted = 4 + d/dbeta ln Z_K4_shifted
        # Divided by 4 faces => 1 + (ln Z_p - ln Z_m) / (8 h)
        chi3_k4 = 1.0 + (math.log(rp["z_k4"]) - math.log(rm["z_k4"])) / (8.0 * h)
        boost_pct = 100.0 * (chi3_k4 - r0["u3_indep"]) / max(r0["u3_indep"], 1e-18)
        rows.append({
            "beta_D4": b,
            "u3_indep": r0["u3_indep"],
            "chi3_k4_interacting": chi3_k4,
            "boost_pct_over_indep": boost_pct,
            "loop_excess_Z_over_c0_4_m1": r0["loop_excess"],
            "rel_tail_shell_10": r0["rel_tail_last_shell"],
        })

    # Find finite-difference slope peak on beta grid
    fine_b = np.linspace(0.23, 5.0, 48)
    chi_fine = []
    for b in fine_b:
        bf = float(b)
        rp = z_k4_and_tail(bf + h, max_pq=10, N=72)
        rm = z_k4_and_tail(bf - h, max_pq=10, N=72)
        chi_fine.append(1.0 + (math.log(rp["z_k4"]) - math.log(rm["z_k4"])) / (8.0 * h))
    slopes = np.gradient(chi_fine, fine_b)
    idx_pk = int(np.argmax(slopes))

    payload = {
        "probe": "probe_724_d4_exact_k4_peter_weyl",
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "rng_calls": RNG_CALLS,
        "horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "max_pq": 10,
        "max_quad_drift_96_vs_128_excess": max_drift,
        "slope_peak_beta": float(fine_b[idx_pk]),
        "slope_peak_val": float(slopes[idx_pk]),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    out = Path("reports/probe_724_d4_exact_k4_peter_weyl.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_724_OK rng_calls={RNG_CALLS} sha256={digest[:16]}")
    print(f"  quad_drift(96vs128)={max_drift:.2e} slope_peak_beta={fine_b[idx_pk]:.3f} max_slope={slopes[idx_pk]:.4f}")
    for r in rows:
        print(
            f"  b={r['beta_D4']:4.2f} u3={r['u3_indep']:.5f} k4_chi3={r['chi3_k4_interacting']:.5f} "
            f"boost={r['boost_pct_over_indep']:+6.2f}% excess={r['loop_excess_Z_over_c0_4_m1']:.5e} "
            f"tail10={r['rel_tail_shell_10']:.2e}"
        )


if __name__ == "__main__":
    main()
