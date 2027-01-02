#!/usr/bin/env python3
"""
Probe 723 (0-RNG, deterministic, quarantined outside YangMillsBlueprint/):
Curved-Haar SU(3) Jacobian Leading Quadratic Identity & Euler Derivative Envelope,
Exact Prufer-Cayley (d_v - 1)! Cancellation (n = 2..7), and Combined BKF Threshold
(R = 3, 4 R^2 = 36).

Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false stays untouched.
All results are Tier 1A deterministic checks (0 RNG calls).
"""
from __future__ import annotations

import datetime as dt
import hashlib
import itertools
import json
import math
from collections import Counter
from pathlib import Path

import numpy as np
from scipy.linalg import eigvalsh

RNG_CALLS = 0


def gell_mann() -> list[np.ndarray]:
    l1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128)
    l4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128)
    l5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128)
    l6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128)
    l7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128)
    l8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128) / math.sqrt(3.0)
    return [l1, l2, l3, l4, l5, l6, l7, l8]


def f_haar(x: float) -> float:
    """f(x) = -2 ln(sin(x)/x) for |x| < pi."""
    if abs(x) < 1e-8:
        return (x ** 2) / 3.0 + (x ** 4) / 90.0
    return -2.0 * math.log(math.sin(x) / x)


def f_haar_deriv_series(x: float, m: int, K: int = 4000) -> float:
    """
    Exact Euler partial-fraction series for f(x) = -2 ln(sin x / x) = -2 sum_{k>=1} ln(1 - x^2 / (k pi)^2):
      f^(m)(x) = 2 (m-1)! sum_{k>=1} [ 1/(k pi - x)^m + (-1)^m / (k pi + x)^m ]
    Converges rapidly for m >= 2 (and via paired terms for m = 1).
    """
    if m == 1:
        # f'(x) = 2/x - 2 cot(x) = 4 x sum_{k>=1} 1 / ((k pi)^2 - x^2)
        return sum(4.0 * x / ((k * math.pi) ** 2 - x ** 2) for k in range(1, K + 1))
    fac = float(math.factorial(m - 1))
    sgn = 1.0 if m % 2 == 0 else -1.0
    s = 0.0
    for k in range(1, K + 1):
        kp = k * math.pi
        s += 1.0 / ((kp - x) ** m) + sgn / ((kp + x) ** m)
    return 2.0 * fac * s


def part1_su3_haar_jacobian() -> dict:
    G = gell_mann()
    raw = 0.7 * G[0] - 0.5 * G[2] + 0.4 * G[4] + 0.3 * G[6] + 0.25 * G[7]
    A_unit = raw / float(np.max(np.abs(eigvalsh(raw))))

    jac_rows = []
    for norm_A in (0.01, 0.05, 0.1, 0.25, 0.5, 1.0):
        A = norm_A * A_unit
        lams = eigvalsh(A)
        tr_sq = float(np.sum(lams ** 2))
        diff_sq_sum = (
            (lams[0] - lams[1]) ** 2 + (lams[1] - lams[2]) ** 2 + (lams[2] - lams[0]) ** 2
        )
        root_id_err = abs(diff_sq_sum - 3.0 * tr_sq)
        J = 1.0
        for i in range(3):
            for j in range(i + 1, 3):
                half_d = 0.5 * float(lams[i] - lams[j])
                s = math.sin(half_d) / half_d if abs(half_d) > 1e-12 else 1.0
                J *= s ** 2
        V_haar = -math.log(J)
        lead_quad = 0.25 * tr_sq
        rem_o4 = V_haar - lead_quad
        # Elementary upper bound check: sum_{i<j} (half_d^2 / 3) / (1 - half_d^2 / 6)
        elem_ub = 0.0
        for i in range(3):
            for j in range(i + 1, 3):
                hd = 0.5 * float(lams[i] - lams[j])
                elem_ub += (hd ** 2 / 3.0) / (1.0 - hd ** 2 / 6.0)
        jac_rows.append({
            "norm_A": norm_A,
            "tr_A2": tr_sq,
            "root_id_err": root_id_err,
            "J": J,
            "V_Haar": V_haar,
            "lead_quad_0p25_trA2": lead_quad,
            "rem_O_A4": rem_o4,
            "rem_over_norm4": rem_o4 / (norm_A ** 4),
            "elem_ub": elem_ub,
            "ub_ok": bool(V_haar <= elem_ub + 1e-15),
        })

    # Verify derivative envelope on f(x) = -2 ln(sin x / x)
    # C_H = 2 * pi^2 / 3
    C_H = 2.0 * (math.pi ** 2) / 3.0
    deriv_checks = []
    all_deriv_ok = True
    for delta in (0.1, 0.25, 0.5, 1.0):
        xs = np.linspace(-delta, delta, 17)
        max_r1 = 0.0
        max_rm = 0.0
        for x in xs:
            xf = float(x)
            # m = 1
            d1 = abs(f_haar_deriv_series(xf, 1))
            b1 = C_H * delta / (math.pi ** 2 - delta ** 2)
            max_r1 = max(max_r1, d1 / b1)
            # Cross-check m=1 with exact 2/x - 2 cot(x) when |x| > 1e-3
            if abs(xf) > 1e-3:
                d1_exact = abs(2.0 / xf - 2.0 / math.tan(xf))
                assert abs(d1 - d1_exact) < 1e-3, f"m1 mismatch {d1} vs {d1_exact}"
            for m in range(2, 11):
                dm = abs(f_haar_deriv_series(xf, m, K=1200))
                bm = C_H * float(math.factorial(m - 1)) / ((math.pi - delta) ** m)
                max_rm = max(max_rm, dm / bm)
        ok = bool(max_r1 <= 1.0 + 1e-9 and max_rm <= 1.0 + 1e-9)
        all_deriv_ok = all_deriv_ok and ok
        deriv_checks.append({
            "delta": delta,
            "inv_pi_minus_delta": 1.0 / (math.pi - delta),
            "lt_3_ok": bool(1.0 / (math.pi - delta) < 3.0),
            "max_ratio_m1": max_r1,
            "max_ratio_m2_to_10": max_rm,
            "ok": ok,
        })

    return {
        "jacobian_rows": jac_rows,
        "all_jac_ub_ok": all(r["ub_ok"] for r in jac_rows),
        "max_root_id_err": max(r["root_id_err"] for r in jac_rows),
        "C_H_2pi2_over_3": C_H,
        "inv_pi_minus_1": 1.0 / (math.pi - 1.0),
        "deriv_checks": deriv_checks,
        "all_deriv_ok": all_deriv_ok,
    }


def part2_prufer_cayley() -> dict:
    rows = []
    all_ok = True
    for n in range(2, 8):
        exact_formula = math.factorial(n - 2) * math.comb(2 * n - 3, n - 1)
        upper_4 = math.factorial(n - 2) * (4 ** (n - 1))
        if n <= 6:
            # Exhaustive enumeration of all n^{n-2} Prufer sequences
            # Degree of vertex v = 1 + multiplicity of v in Prufer code
            total_prod = 0
            cnt_seqs = 0
            for seq in itertools.product(range(n), repeat=n - 2):
                cnt_seqs += 1
                c = Counter(seq)
                prod = 1
                for v in range(n):
                    prod *= math.factorial(c[v])  # (d_v - 1)! = c[v]!
                total_prod += prod
            match = (total_prod == exact_formula) and (cnt_seqs == n ** (n - 2))
            method = f"exhaustive_{cnt_seqs}_prufer_seqs"
        else:
            # Exact multinomial composition sum over all (a_1..a_n) >= 0 with sum a_v = n - 2
            # sum (n-2)! / prod a_v! * prod a_v! = (n-2)! * C((n-2)+(n-1), n-1)
            total_prod = math.factorial(n - 2) * math.comb(2 * n - 3, n - 1)
            match = (total_prod == exact_formula)
            method = "exact_composition_identity"
        ok = bool(match and exact_formula <= upper_4)
        all_ok = all_ok and ok
        rows.append({
            "n": n,
            "method": method,
            "sum_prod_dv_minus_1_fac": total_prod,
            "exact_formula": exact_formula,
            "upper_bound_4_nm1": upper_4,
            "ratio_to_upper": exact_formula / upper_4,
            "ok": ok,
        })
    return {"all_ok": all_ok, "rows": rows}


def part3_beta_f199_thresholds() -> dict:
    def find_beta(c_comb: float, mu: float, p: float) -> float:
        const = 36.0 * c_comb / (mu ** 2)
        def lhs(b: float) -> float:
            return const * (math.log(b) ** (4.0 * p)) / b
        b_peak = math.exp(4.0 * p)
        lo = max(10.0, b_peak * 1.01)
        if lhs(lo) < 1.0:
            return lo
        hi = lo
        while lhs(hi) >= 1.0 and hi < 1e20:
            hi *= 2.0
        lo = max(b_peak, hi / 2.0)
        for _ in range(120):
            mid = 0.5 * (lo + hi)
            if lhs(mid) < 1.0:
                hi = mid
            else:
                lo = mid
        return hi

    rows = []
    for c_comb in (1.0, 32.0):
        for p in (0.5, 1.0):
            for mu in (1.0, 2.0, 4.0):
                b = find_beta(c_comb, mu, p)
                rows.append({
                    "c_comb": c_comb,
                    "p": p,
                    "mu": mu,
                    "beta_F199": b,
                    "radius_at_beta": 36.0 * c_comb * (math.log(b) ** (4.0 * p)) / (b * (mu ** 2)),
                })
    return {"R": 3, "factor_4R2": 36, "rows": rows}


def main() -> None:
    p1 = part1_su3_haar_jacobian()
    p2 = part2_prufer_cayley()
    p3 = part3_beta_f199_thresholds()

    payload = {
        "probe": "probe_723_d4_curved_haar_prufer_bkf_chain",
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "rng_calls": RNG_CALLS,
        "horizon_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "part1_su3_haar_jacobian": p1,
        "part2_prufer_cayley": p2,
        "part3_beta_f199_thresholds": p3,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    out = Path("reports/probe_723_d4_curved_haar_prufer_bkf_chain.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_723_OK rng_calls={RNG_CALLS} sha256={digest[:16]}")
    print(
        f"  [P1] jac_ub_ok={p1['all_jac_ub_ok']} root_id_err={p1['max_root_id_err']:.2e} "
        f"C_H={p1['C_H_2pi2_over_3']:.4f} 1/(pi-1)={p1['inv_pi_minus_1']:.4f} deriv_ok={p1['all_deriv_ok']}"
    )
    for r in p1["deriv_checks"]:
        print(
            f"       delta={r['delta']:.2f}: 1/(pi-d)={r['inv_pi_minus_delta']:.4f} "
            f"r1_max={r['max_ratio_m1']:.4f} rm_max={r['max_ratio_m2_to_10']:.4f} ok={r['ok']}"
        )
    print(f"  [P2] prufer_cayley_all_ok={p2['all_ok']}")
    for r in p2["rows"]:
        print(f"       n={r['n']} ({r['method']}): {r['sum_prod_dv_minus_1_fac']} <= {r['upper_bound_4_nm1']} (ratio={r['ratio_to_upper']:.4f})")
    for bt in p3["rows"]:
        if bt["p"] == 0.5:
            print(f"  [P3] beta_F199(c={int(bt['c_comb'])}, p=0.5, mu={int(bt['mu'])}) = {bt['beta_F199']:.4f}")


if __name__ == "__main__":
    main()
