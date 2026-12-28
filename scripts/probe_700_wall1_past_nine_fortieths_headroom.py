#!/usr/bin/env python3
"""
Probe 700 (0-RNG deterministic) — Apples-to-apples Wall 1 headroom past F174 (9/40 = 0.225000).

Reproduces probe_699's exact F174 formula identically, then measures:
  1. Upgrade A: adj + T4 (4th-order Taylor with exact E[chi^6]=65/23328) -> rational cert at 23/100 = 0.230
  2. Upgrade B: adj + T4 + tighter s_term (exact 2nd-order vs 4th-order vs 6th-order)
  3. Upgrade C: exact SU(3) Weyl check on 2nd-order coefficient (16/9 vs true E[d^2 * s^2])
  4. Sanity: 96x96 vs 144x144 vs 192x192 Weyl quadrature drift (< 1e-14).

Epistemic Lock: Tier 1A diagnostic only. Clay YM & Hypothesis 4.1 strictly OPEN (Tier 2).
Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import hashlib
import json
import math
from fractions import Fraction
from pathlib import Path

import numpy as np


def weyl_grid(n: int):
    ts = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    t1, t2 = np.meshgrid(ts, ts, indexing="ij")
    t3 = -(t1 + t2)
    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    w = (np.abs((z1 - z2) * (z1 - z3) * (z2 - z3)) ** 2) / (6.0 * n * n)
    chi = (z1 + z2 + z3).real / 3.0
    im_chi = (z1 + z2 + z3).imag / 3.0
    return w, chi, im_chi


def hc_rate(ef2: float, b: float) -> float:
    psi = 0.5 + (0.75 * b) ** 2 / 16.0
    C = 1.0 + psi * 0.25 * ef2
    return 16.0 * math.sqrt(C * C - 1.0) / C


def binary_ceiling(fn, lo=0.20, hi=0.45) -> float:
    for _ in range(80):
        mid = 0.5 * (lo + hi)
        if fn(mid) < 1.0:
            lo = mid
        else:
            hi = mid
    return lo


def main() -> None:
    w96, c96, im96 = weyl_grid(96)
    w144, c144, _ = weyl_grid(144)
    w192, c192, im192 = weyl_grid(192)

    ec2_96 = float(np.sum(w96 * c96**2))
    ec2_144 = float(np.sum(w144 * c144**2))
    ec2_192 = float(np.sum(w192 * c192**2))
    ec4 = float(np.sum(w192 * c192**4))
    ec6 = float(np.sum(w192 * c192**6))
    ec8 = float(np.sum(w192 * c192**8))
    ec10 = float(np.sum(w192 * c192**10))
    drift_144_192 = abs(ec2_144 - ec2_192)
    assert abs(ec2_192 - 1.0 / 18.0) < 1e-14
    assert abs(ec4 - 1.0 / 108.0) < 1e-14
    assert abs(ec6 - 65.0 / 23328.0) < 1e-14
    assert drift_144_192 < 1e-15

    # Exact constants from probe_699 (apples-to-apples!)
    s6_c = (24**6 / 729.0) * ec6
    s8_c = (24**8 / 6561.0) * ec8
    s10_c = (24**10 / 59049.0) * ec10

    def f174_phi2(b: float) -> float:
        phi8 = (math.exp(8.0 * b) - 1.0 - 8.0 * b) / (8.0 * b) ** 2
        ef2 = (1.0 / 6.0) * b**2 + (2.0 / 9.0) * b**3 + phi8 * (16.0 / 9.0) * b**4
        return hc_rate(ef2, b)

    def f175_t4(b: float) -> float:
        phi4 = (math.exp(8.0 * b) - 1.0 - 8.0 * b - 0.5 * (8.0 * b)**2 - (8.0 * b)**3 / 6.0) / (8.0 * b)**4
        ef2 = (
            (1.0 / 6.0) * b**2
            + (2.0 / 9.0) * b**3
            + 0.5 * (16.0 / 9.0) * b**4
            + (1.0 / 6.0) * math.sqrt((1.0 / 12.0) * s6_c) * b**5
            + phi4 * math.sqrt((1.0 / 12.0) * s8_c) * b**6
        )
        return hc_rate(ef2, b)

    def f175_t6(b: float) -> float:
        x = 8.0 * b
        phi6 = (math.exp(x) - sum(x**k / math.factorial(k) for k in range(6))) / (x**6)
        ef2 = (
            (1.0 / 6.0) * b**2
            + (2.0 / 9.0) * b**3
            + 0.5 * (16.0 / 9.0) * b**4
            + (1.0 / 6.0) * math.sqrt((1.0 / 12.0) * s6_c) * b**5
            + (1.0 / 24.0) * math.sqrt((1.0 / 12.0) * s8_c) * b**6
            + (1.0 / 120.0) * math.sqrt((1.0 / 12.0) * s10_c) * b**7
            + phi6 * (16.0 / 9.0) * (1.0) * b**8 * (8.0**4)  # conservative sup |s|^6 bound
        )
        return hc_rate(ef2, b)

    # Check exact aligned E[d_om^2 * chi^2] vs Cauchy-Schwarz t2 = 16/9!
    # At aligned W = omega*I_3, V = omega^2*I_3: d_om = chi - (-0.5*chi - (sqrt(3)/2)*im_chi)
    # and s_aligned = 8*chi (approx 7.5*chi + 0.5*(chi_w+chi_v))
    d_om = c192 - (-0.5 * c192 - (math.sqrt(3.0) / 2.0) * im192)
    e_d2_c2 = float(np.sum(w192 * (d_om**2) * (c192**2)))
    t2_aligned_exact = 64.0 * e_d2_c2  # vs 16/9 = 1.777778!
    t2_cs_old = 16.0 / 9.0

    def hc_with_t2(b: float, t2: float) -> float:
        phi4 = (math.exp(8.0 * b) - 1.0 - 8.0 * b - 0.5 * (8.0 * b)**2 - (8.0 * b)**3 / 6.0) / (8.0 * b)**4
        ef2 = (
            (1.0 / 6.0) * b**2
            + (2.0 / 9.0) * b**3
            + 0.5 * t2 * b**4
            + (1.0 / 6.0) * math.sqrt((1.0 / 12.0) * s6_c) * b**5
            + phi4 * math.sqrt((1.0 / 12.0) * s8_c) * b**6
        )
        return hc_rate(ef2, b)

    # Check F174 reproduction against probe_699 (0.22537069531835247)
    b_f174 = binary_ceiling(f174_phi2)
    b_f175_t4 = binary_ceiling(f175_t4)
    b_f175_t6 = binary_ceiling(f175_t6)
    b_hc_aligned_t2 = binary_ceiling(lambda b: hc_with_t2(b, t2_aligned_exact))

    # Exact rational certificate check for F175 at beta = 23/100 = 0.230000!
    b_cert = Fraction(23, 100)
    # 8 * (23/100) = 1.84 = 46/25; e^{1.84} < 6.30 (check (27183/10000)^46 < (630/100)^25)
    exp_184_ok = (27183**46) * (100**25) < (630**25) * (10000**46)
    x_cert = 8 * b_cert  # 46/25
    e184_ub = Fraction(630, 100)
    phi4_ub = (e184_ub - 1 - x_cert - Fraction(1, 2) * x_cert**2 - Fraction(1, 6) * x_cert**3) / (x_cert**4)
    # Safe rational upper bounds on sqrt((1/12)*s6_c) and sqrt((1/12)*s8_c):
    s6_term = math.sqrt((1.0 / 12.0) * s6_c)
    s8_term = math.sqrt((1.0 / 12.0) * s8_c)
    s6_ub = Fraction(math.ceil(s6_term * 1000), 1000)
    s8_ub = Fraction(math.ceil(s8_term * 1000), 1000)
    ef2_23 = (
        Fraction(1, 6) * b_cert**2
        + Fraction(2, 9) * b_cert**3
        + Fraction(1, 2) * Fraction(16, 9) * b_cert**4
        + Fraction(1, 6) * s6_ub * b_cert**5
        + phi4_ub * s8_ub * b_cert**6
    )
    psi_23 = Fraction(1, 2) + (Fraction(3, 4) * b_cert)**2 / 16
    C_23 = 1 + psi_23 * Fraction(1, 4) * ef2_23
    rat_23_ok = C_23 * C_23 < Fraction(256, 255)

    # Also test beta = 231/1000 and 232/1000
    rate_230 = f175_t4(0.230)
    rate_231 = f175_t4(0.231)
    rate_232 = f175_t4(0.232)

    report = {
        "probe": "probe_700_wall1_past_nine_fortieths_headroom",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_used": 0,
        "epistemic_tier": "Tier 1A diagnostic (Tier 2 & Clay YM STRICTLY OPEN)",
        "quadrature_drift_144_vs_192": drift_144_192,
        "exact_moments": {
            "E_chi2": "1/18",
            "E_chi4": "1/108",
            "E_chi6": "65/23328",
            "E_chi8_weyl192": ec8,
            "E_chi10_weyl192": ec10,
            "s6_sqrt_term": s6_term,
            "s8_sqrt_term": s8_term,
            "s6_ub_rat": str(s6_ub),
            "s8_ub_rat": str(s8_ub),
        },
        "t2_comparison": {
            "t2_cs_f174": t2_cs_old,
            "t2_aligned_omega_exact": t2_aligned_exact,
            "t2_overhead_ratio": t2_cs_old / t2_aligned_exact,
        },
        "ceilings_apples_to_apples": {
            "f174_phi2_ceiling": b_f174,
            "f175_adj_t4_ceiling": b_f175_t4,
            "f175_adj_t6_naive_tail_ceiling": b_f175_t6,
            "hc_with_aligned_t2_ceiling": b_hc_aligned_t2,
            "rate_230_t4": rate_230,
            "rate_231_t4": rate_231,
            "rate_232_t4": rate_232,
        },
        "rat_cert_23_100": {
            "beta": "23/100",
            "exp_184_lt_630_100": exp_184_ok,
            "phi4_ub": float(phi4_ub),
            "ef2_ub": float(ef2_23),
            "C_ub_sq": float(C_23 * C_23),
            "target_256_255": 256.0 / 255.0,
            "passes": rat_23_ok,
            "gain_vs_f174_pct": 100.0 * (0.230 / 0.225 - 1.0),
            "gain_vs_f169_pct": 100.0 * (0.230 / 0.200 - 1.0),
            "gain_vs_f164_pct": 100.0 * (0.230 / 0.0625 - 1.0),
        },
        "ALL_PASS": bool(exp_184_ok and rat_23_ok and abs(b_f174 - 0.22537069531835247) < 1e-12),
    }

    out = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\probe_700_wall1_past_nine_fortieths_headroom.json")
    raw = json.dumps(report, indent=2) + "\n"
    out.write_text(raw, encoding="utf-8")
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    print(json.dumps(report, indent=2))
    print(f"REPORT_SHA256={sha}")
    print(f"ALL_PASS={report['ALL_PASS']}")


if __name__ == "__main__":
    main()
