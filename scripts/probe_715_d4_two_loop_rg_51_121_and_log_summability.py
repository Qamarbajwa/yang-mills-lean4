#!/usr/bin/env python3
"""
Probe 715 (0-RNG Deterministic Unshifted 2-Loop Invariant Phi, K=91 Descent & k=1..50000 Log-Power Sums):
Companion to Probe 714 (4bd2f1d), checking:
  1. Unshifted Phi(beta) = beta/Delta0 - (Delta1/Delta0^2)*ln(beta) and
     2^{-Phi(beta)} = beta^{51/121} * exp(-beta / (6*b0)) across D4 (c=3) and Z4 (c=6, Delta1=4xD4).
  2. Exact integration of beta_{k+1} = beta_k - Delta0 - Delta1/beta_k from beta0=30.0 for K=91 steps
     (-> ~3.26), verifying 0 violations of the sharp 1/2-factor bound
     |Phi(b_k) - Phi(b_{k+1}) - 1| <= (Delta1/Delta0^2)*(Delta1/b_k^2 + d_k^2/(2*b_k*b_{k+1})),
     and comparing total 2-loop drift vs. naive 1-loop drift.
  3. Partial sums of (ln k)^{6p}/k^2 (p=1, 2) and tight (12p/e)^{6p} * k^{-3/2} bound on k=1..50000.

Quarantined strictly under scripts/ and reports/. Zero RNG.
Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import math
from pathlib import Path


def main() -> None:
    pi2_16 = 16.0 * math.pi * math.pi
    b0 = 11.0 / pi2_16
    b1 = 102.0 / (pi2_16 ** 2)
    ln2 = math.log(2.0)

    d0_d4 = 6.0 * b0 * ln2
    d1_d4 = 18.0 * b1 * ln2
    d0_z4 = 12.0 * b0 * ln2
    d1_z4 = 72.0 * b1 * ln2
    assert abs(d0_z4 - 2.0 * d0_d4) < 1e-15
    assert abs(d1_z4 - 4.0 * d1_d4) < 1e-15
    assert abs(ln2 * d1_d4 / (d0_d4 ** 2) - 51.0 / 121.0) < 1e-15
    assert abs(ln2 * d1_z4 / (d0_z4 ** 2) - 51.0 / 121.0) < 1e-15

    def phi_d4(beta: float) -> float:
        return beta / d0_d4 - (d1_d4 / (d0_d4 ** 2)) * math.log(beta)

    # 1. Integrate beta0 = 30.0 for K = 91 steps (exact 2-loop step, rem = 0)
    b = 30.0
    b_naive = 30.0
    K = 91
    violations = 0
    max_ratio = 0.0
    cum_bound = 0.0
    for _ in range(K):
        dk = d0_d4 + d1_d4 / b
        b_next = b - dk
        err = abs(phi_d4(b) - phi_d4(b_next) - 1.0)
        bd = (d1_d4 / (d0_d4 ** 2)) * (d1_d4 / (b * b) + (dk * dk) / (2.0 * b * b_next))
        if err > bd + 1e-15:
            violations += 1
        max_ratio = max(max_ratio, err / bd)
        cum_bound += bd
        b = b_next
        b_naive -= d0_d4

    # Note: phi(30.0) - phi(b_end) - K is the exact cumulative 2-loop invariant drift
    drift_2loop = (phi_d4(30.0) - phi_d4(b)) - float(K)
    drift_1loop_naive = (phi_d4(30.0) - phi_d4(b_naive)) - float(K)
    # Also check exact 2^{-Phi(beta)} = beta^{51/121} * exp(-beta / (6*b0))
    max_2phi_rel = 0.0
    for bv in (30.0, 15.0, 10.0, 5.0, b, 2.87):
        lhs = 2.0 ** (-phi_d4(bv))
        rhs = (bv ** (51.0 / 121.0)) * math.exp(-bv / (6.0 * b0))
        max_2phi_rel = max(max_2phi_rel, abs(lhs - rhs) / rhs)

    # 2. Check (ln k)^{6p}/k^2 <= (12p/e)^{6p} * k^{-3/2} for p in (1, 2), k = 1..50000
    log_series = {}
    for p in (1, 2):
        q = 6 * p
        c_tight = (12.0 * p / math.e) ** q
        c_f191 = (12.0 * p) ** q
        s_val = 0.0
        s_k32 = 0.0
        max_pt_ratio = 0.0
        for k in range(1, 50001):
            lk = math.log(k)
            term = (lk ** q) / (k * k)
            s_val += term
            k32 = k ** (-1.5)
            s_k32 += k32
            bd = c_tight * k32
            assert term <= bd + 1e-12
            if bd > 0:
                max_pt_ratio = max(max_pt_ratio, term / bd)
        log_series[f"p={p}"] = {
            "q": q,
            "partial_sum_1_to_50000": round(s_val, 8),
            "sum_k_minus_3_2_1_to_50000": round(s_k32, 8),
            "max_term_over_tight_bound": max_pt_ratio,
            "tight_prefactor_12p_over_e_pow_6p": c_tight,
            "f191_prefactor_12p_pow_6p": c_f191,
            "tightening_factor_e_pow_6p": round(c_f191 / c_tight, 4),
        }

    assert violations == 0
    assert max_2phi_rel < 1e-14

    payload = {
        "probe": "probe_715_d4_two_loop_rg_51_121_and_log_summability",
        "tier": "Tier 1A deterministic 0-RNG numerical diagnostic (quarantined outside YangMillsBlueprint/)",
        "rng_calls": 0,
        "generated_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "constants": {
            "b0": b0,
            "b1": b1,
            "Delta_0_D4": d0_d4,
            "Delta_1_D4": d1_d4,
            "Delta_0_Z4": d0_z4,
            "Delta_1_Z4": d1_z4,
            "ratio_Delta1_Z4_over_D4": d1_z4 / d1_d4,
            "ln2_Delta1_over_Delta0_sq": ln2 * d1_d4 / (d0_d4 ** 2),
        },
        "descent_beta0_30_K91": {
            "beta_0": 30.0,
            "K": K,
            "beta_K_2loop": round(b, 8),
            "beta_K_naive_1loop": round(b_naive, 8),
            "drift_2loop": drift_2loop,
            "drift_1loop_naive": drift_1loop_naive,
            "cum_sharp_step_bound": cum_bound,
            "step_bound_violations": violations,
            "max_err_over_sharp_bound": max_ratio,
            "max_2_pow_minus_phi_rel_err": max_2phi_rel,
        },
        "log_power_series_1_to_50000": log_series,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256_payload"] = digest

    out_path = Path("reports/probe_715_d4_two_loop_rg_51_121_and_log_summability.json")
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"PROBE_715_OK sha256={digest[:16]} rng_calls=0")
    print(f"  K={K}: beta_0=30.0 -> beta_K(2L)={b:.6f} beta_K(1L)={b_naive:.6f}")
    print(f"  drift_2loop={drift_2loop:.6f} |drift|<={cum_bound:.6f} | drift_1loop_naive={drift_1loop_naive:.6f} | viol={violations} max_ratio={max_ratio:.6f}")
    print(f"  max_2^-Phi_rel_err={max_2phi_rel:.3e}")
    for k, v in log_series.items():
        print(f"  {k}: sum_50k={v['partial_sum_1_to_50000']:.6f} max_ratio={v['max_term_over_tight_bound']:.6f} e^6p_gain={v['tightening_factor_e_pow_6p']}x")


if __name__ == "__main__":
    main()
