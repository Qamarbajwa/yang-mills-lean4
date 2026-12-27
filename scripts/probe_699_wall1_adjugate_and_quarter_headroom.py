#!/usr/bin/env python3
"""
Probe 699 (0-RNG deterministic):
Exact SU(3) (3,0) Weingarten adjugate identity for Wall 1 beyond F173's 5/24 = 0.208333.

Key identity (verified to < 1e-15):
  E_{u in SU(3)}[Tr(u A)^2 * Tr(u V)] = (1/3) * Tr(adj(A) * V)
  |(1/3) * Tr(adj(I - W) * V)| <= (1/3) * ||I - W||_F^2 = 2 * (1 - chi(W)) <= 3
  => |E_u[(chi(u W1) - chi(u W2))^2 * chi(u W3)]| <= 1/36  (SHARP at W = omega*I, V = omega^2*I!)

This slashes the F173 linear cross-term t1 from sqrt(8/27) * beta^3 = 0.544331 * beta^3
to (2/9) * beta^3 = 0.222222 * beta^3 (2.45x tighter, zero square root, pure algebra).
"""
from __future__ import annotations

import hashlib
import json
import math
from fractions import Fraction
from pathlib import Path

import numpy as np


def adj3(A: np.ndarray) -> np.ndarray:
    C = np.zeros((3, 3), dtype=np.complex128)
    for i in range(3):
        for j in range(3):
            rows = [r for r in range(3) if r != i]
            cols = [c for c in range(3) if c != j]
            minor = A[rows[0], cols[0]] * A[rows[1], cols[1]] - A[rows[0], cols[1]] * A[rows[1], cols[0]]
            C[i, j] = ((-1) ** (i + j)) * minor
    return C.T


def weingarten_30(A: np.ndarray, B: np.ndarray, V: np.ndarray) -> complex:
    perms = [
        ((0, 1, 2), 1), ((1, 2, 0), 1), ((2, 0, 1), 1),
        ((0, 2, 1), -1), ((2, 1, 0), -1), ((1, 0, 2), -1),
    ]
    s = 0j
    for pi, si in perms:
        for pj, sj in perms:
            s += (si * sj) * A[pj[0], pi[0]] * B[pj[1], pi[1]] * V[pj[2], pi[2]]
    return s / 6.0


def det_su3_from_angles(a: float, b: float, c: float) -> np.ndarray:
    """Deterministic SU(3) test matrix using Euler-like unitary product (0 RNG)."""
    def r2(i: int, j: int, th: float, ph: float) -> np.ndarray:
        M = np.eye(3, dtype=np.complex128)
        co, si = math.cos(th), math.sin(th)
        ep = complex(math.cos(ph), math.sin(ph))
        em = np.conj(ep)
        M[i, i] = co * ep
        M[i, j] = si
        M[j, i] = -si
        M[j, j] = co * em
        return M
    return r2(0, 1, a, b) @ r2(1, 2, b, c) @ r2(0, 2, c, a)


def main() -> None:
    # 1. Verify exact adjugate identity and row-CS bound on 64 deterministic SU(3) pairs
    max_adj_err = 0.0
    max_bound_violation = 0.0
    max_cross_val = 0.0
    max_shared_val = 0.0
    for k in range(64):
        W = det_su3_from_angles(0.37 * k + 0.1, 0.71 * k + 0.2, 1.13 * k + 0.3)
        V = det_su3_from_angles(0.53 * k + 0.4, 0.29 * k + 0.5, 0.89 * k + 0.6)
        A = np.eye(3, dtype=np.complex128) - W
        lhs = weingarten_30(A, A, V)
        adj = adj3(A)
        rhs = (1.0 / 3.0) * np.trace(adj @ V)
        max_adj_err = max(max_adj_err, float(abs(lhs - rhs)))
        # Verify row-CS chain:
        row_norms = [float(np.sum(np.abs(A[i, :]) ** 2)) for i in range(3)]
        adj_col_norms = [float(np.sqrt(np.sum(np.abs(adj[:, j]) ** 2))) for j in range(3)]
        frob_sq = sum(row_norms)
        chi_W = float(np.real(np.trace(W))) / 3.0
        assert abs(frob_sq - 6.0 * (1.0 - chi_W)) < 1e-12
        # |Tr(adj V)| <= sum_j ||col_j(adj)||_2 <= frob_sq <= 9
        tr_abs = float(abs(np.trace(adj @ V)))
        max_bound_violation = max(max_bound_violation, tr_abs - frob_sq, frob_sq - 9.0)
        max_cross_val = max(max_cross_val, float(abs(lhs)) / 108.0)
        # Shared triangle term: E[(chi(u) - chi(uW))^2 * (chi(u) + chi(uW))/2]
        sh = 0.5 * float(np.real(weingarten_30(A, A, np.eye(3) + W))) / 108.0
        max_shared_val = max(max_shared_val, abs(sh))

    # 2. Check sharpness at Z_3 center omega*I
    om = complex(-0.5, math.sqrt(3.0) / 2.0)
    A_om = (1.0 - om) * np.eye(3, dtype=np.complex128)
    sharp_val = float(np.real(weingarten_30(A_om, A_om, (om * om) * np.eye(3)))) / 108.0
    assert abs(sharp_val - (-1.0 / 36.0)) < 1e-15

    # 3. Also check shared triangle term max for W = omega*I:
    shared_om = 0.5 * float(np.real(weingarten_30(A_om, A_om, np.eye(3) + om * np.eye(3)))) / 108.0
    # Verify universal bound on |(1/3) Tr(adj(I-W) * (I+W)/2)|:
    # Since I + W has eigenvalues 1+z_k, |(1+z_k)| <= 2, wait for omega*I: |1+omega| = 1!
    # Check deterministic sweep over diagonal SU(3) W = diag(e^{ia}, e^{ib}, e^{-i(a+b)})
    max_shared_diag = 0.0
    for i in range(48):
        for j in range(48):
            a = 2 * math.pi * i / 48
            b = 2 * math.pi * j / 48
            W = np.diag([np.exp(1j * a), np.exp(1j * b), np.exp(-1j * (a + b))])
            A = np.eye(3) - W
            sh = 0.5 * abs(float(np.real(weingarten_30(A, A, np.eye(3) + W)))) / 108.0
            max_shared_diag = max(max_shared_diag, sh)

    # 4. Exact F174 ceiling using t1 = (2/9) * b^3 (and t1_sh = (7/36 + max_shared/3) * b^3)
    def hc16_f174(b: float, t1_coeff: float, use_t2_factor: float = 1.0) -> float:
        phi8 = (math.exp(8.0 * b) - 1.0 - 8.0 * b) / (8.0 * b) ** 2
        ef2 = (1.0 / 6.0) * b ** 2 + t1_coeff * b ** 3 + phi8 * (16.0 / 9.0) * use_t2_factor * b ** 4
        psi = 0.5 + (0.75 * b) ** 2 / 16.0
        C = 1.0 + psi * 0.25 * ef2
        return 16.0 * math.sqrt(C * C - 1.0) / C

    # Binary search exact ceiling for t1 = 2/9
    lo, hi = 0.208, 0.240
    for _ in range(80):
        mid = 0.5 * (lo + hi)
        if hc16_f174(mid, 2.0 / 9.0) < 1.0:
            lo = mid
        else:
            hi = mid
    b_f174_exact = lo

    # Verify rational certificate at beta = 9/40 = 0.225000!
    b_cert = Fraction(9, 40)
    b_f = float(b_cert)
    rate_9_40 = hc16_f174(b_f, 2.0 / 9.0)
    # Check exact rational e^{9/5} bound: e < 2718282/1000000, check (27183/10000)^9 < (605/100)^5
    e_hi_lhs = 27183 ** 9 * 100 ** 5
    e_hi_rhs = 605 ** 5 * 10000 ** 9
    exp_9_5_ok = e_hi_lhs < e_hi_rhs
    e95_ub = Fraction(605, 100)  # 6.05
    phi8_ub = (e95_ub - 1 - Fraction(9, 5)) / (Fraction(9, 5) ** 2)
    ef2_ub = Fraction(1, 6) * b_cert ** 2 + Fraction(2, 9) * b_cert ** 3 + phi8_ub * Fraction(16, 9) * b_cert ** 4
    psi_ub = Fraction(1, 2) + (Fraction(3, 4) * b_cert) ** 2 / 16
    C_ub = 1 + psi_ub * Fraction(1, 4) * ef2_ub
    C_ub_sq = C_ub * C_ub
    rat_cert_ok = C_ub_sq < Fraction(256, 255)

    # 5. Also check the exact Weyl b_max comparison with T4 (even Taylor-4 using ec6=65/23328, ec8)
    # Using pure deterministic 2D Weyl quadrature (N=96)
    N = 96
    ts = np.linspace(0, 2 * math.pi, N, endpoint=False)
    t1g, t2g = np.meshgrid(ts, ts, indexing="ij")
    t3g = -(t1g + t2g)
    z1, z2, z3 = np.exp(1j * t1g), np.exp(1j * t2g), np.exp(1j * t3g)
    w = (np.abs((z1 - z2) * (z1 - z3) * (z2 - z3)) ** 2) / (6.0 * N * N)
    chi = (z1 + z2 + z3).real / 3.0
    ec6 = float(np.sum(w * chi ** 6))
    ec8 = float(np.sum(w * chi ** 8))
    assert abs(ec6 - 65.0 / 23328.0) < 1e-12
    s6_c = (24 ** 6 / 729.0) * ec6
    s8_c = (24 ** 8 / 6561.0) * ec8

    def hc16_t4(b: float) -> float:
        phi4 = (math.exp(8.0 * b) - 1.0 - 8.0 * b - 0.5 * (8.0 * b) ** 2 - (8.0 * b) ** 3 / 6.0) / (8.0 * b) ** 4
        ef2 = (
            (1.0 / 6.0) * b ** 2
            + (2.0 / 9.0) * b ** 3
            + 0.5 * (16.0 / 9.0) * b ** 4
            + (1.0 / 6.0) * math.sqrt((1.0 / 12.0) * s6_c) * b ** 5
            + phi4 * math.sqrt((1.0 / 12.0) * s8_c) * b ** 6
        )
        psi = 0.5 + (0.75 * b) ** 2 / 16.0
        C = 1.0 + psi * 0.25 * ef2
        return 16.0 * math.sqrt(C * C - 1.0) / C

    lo4, hi4 = 0.220, 0.250
    for _ in range(80):
        mid = 0.5 * (lo4 + hi4)
        if hc16_t4(mid) < 1.0:
            lo4 = mid
        else:
            hi4 = mid

    # 6. Check rational cert at b = 23/100 = 0.230 for adj+T4
    rate_23_100_t4 = hc16_t4(0.23)

    # 7. Also check exact aligned benchmark ceiling (omega*I, true dTV)
    im_chi = (z1 + z2 + z3).imag / 3.0
    d_om = chi - (-0.5 * chi - (math.sqrt(3.0) / 2.0) * im_chi)
    lo_ex, hi_ex = 0.25, 0.40
    for _ in range(60):
        mid = 0.5 * (lo_ex + hi_ex)
        f = mid * d_om
        sm = 8.0 * mid * chi - 0.5 * f
        wm = np.exp(sm)
        Zm = float(np.sum(w * wm))
        a = 0.5 * f
        Zp = float(np.sum(w * wm * np.exp(a))) / Zm
        Zq = float(np.sum(w * wm * np.exp(-a))) / Zm
        dTV = 0.5 * float(np.sum(w * wm * np.abs(np.exp(a) / Zp - np.exp(-a) / Zq))) / Zm
        if 16.0 * dTV < 1.0:
            lo_ex = mid
        else:
            hi_ex = mid

    report = {
        "probe": "probe_699_wall1_adjugate_and_quarter_headroom",
        "rng_used": 0,
        "adj_identity_max_err": max_adj_err,
        "row_cs_max_violation": max_bound_violation,
        "max_cross_val_64": max_cross_val,
        "sharp_center_val": sharp_val,
        "exact_bound": 1.0 / 36.0,
        "max_shared_val_64": max_shared_val,
        "shared_omega_val": shared_om,
        "max_shared_diag_48x48": max_shared_diag,
        "t1_f173": math.sqrt(8.0 / 27.0),
        "t1_f174_adj": 2.0 / 9.0,
        "t1_improvement_ratio": math.sqrt(8.0 / 27.0) / (2.0 / 9.0),
        "f174_adj_phi2_exact_ceiling": b_f174_exact,
        "f174_cert_beta": "9/40",
        "f174_cert_beta_float": b_f,
        "f174_cert_16_dTV_float": rate_9_40,
        "exp_9_5_lt_605_100": exp_9_5_ok,
        "phi8_ub_float": float(phi8_ub),
        "ef2_ub_float": float(ef2_ub),
        "C_ub_sq_float": float(C_ub_sq),
        "target_256_255_float": 256.0 / 255.0,
        "rat_cert_9_40_passes": rat_cert_ok,
        "f174_gain_vs_f173_pct": 100.0 * (b_f / (5.0 / 24.0) - 1.0),
        "f174_gain_vs_f169_pct": 100.0 * (b_f / (1.0 / 5.0) - 1.0),
        "f174_gain_vs_f164_pct": 100.0 * (b_f / (1.0 / 16.0) - 1.0),
        "ec6_exact": "65/23328",
        "ec8_weyl": ec8,
        "f174_adj_t4_exact_ceiling": lo4,
        "f174_adj_t4_at_023": rate_23_100_t4,
        "aligned_omega_exact_dTV_ceiling": lo_ex,
        "ALL_PASS": (
            max_adj_err < 1e-14
            and max_bound_violation < 1e-12
            and exp_9_5_ok
            and rat_cert_ok
        ),
    }

    out_path = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\probe_699_wall1_adjugate_and_quarter_headroom.json")
    raw = json.dumps(report, indent=2) + "\n"
    out_path.write_text(raw, encoding="utf-8")
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    print(json.dumps(report, indent=2))
    print(f"REPORT_SHA256={sha}")
    print(f"ALL_PASS={report['ALL_PASS']}")


if __name__ == "__main__":
    main()
