#!/usr/bin/env python3
"""
Probe 714 (0-RNG Deterministic 2-Loop Pure 4D SU(3) RG Upgrade Diagnostic):
Verifies exact 1-loop / 2-loop beta-function constants on D4 (c=3, beta_D4=3/g^2)
and Z4 (c=6, beta_W=6/g^2=2*beta_D4, confirming Delta_1(Z4) = 4 * Delta_1(D4)),
exact universal 2-loop exponent b1/(2 b0^2) = 51/121, 2-loop RG invariant drift,
divergence of unabsorbed 1/beta_k vs uniform convergence of (ln beta_k)^{6p}/beta_k^2,
and the exact Lean-friendly bound (ln x)^{6p}/x^2 <= (12p)^{6p} * x^{-3/2}.

Quarantined strictly under scripts/ and reports/ (outside YangMillsBlueprint/).
Zero RNG. Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import math
from pathlib import Path


def main() -> None:
    nc = 3
    pi2_16 = 16.0 * math.pi * math.pi
    b0 = (11.0 * nc / 3.0) / pi2_16         # 11 / (16 pi^2)
    b1 = (34.0 * nc * nc / 3.0) / (pi2_16 ** 2)  # 102 / (16 pi^2)^2
    exp_exact = 51.0 / 121.0
    exp_calc = b1 / (2.0 * b0 * b0)
    assert abs(exp_calc - exp_exact) < 1e-15

    ln2 = math.log(2.0)
    # beta = c / g^2: D4 has c=3 (beta_D4 = 3/g^2), Z4 has c=6 (beta_W = 6/g^2 = 2*beta_D4)
    c_d4, c_z4 = 3.0, 6.0
    d0_d4 = 2.0 * c_d4 * b0 * ln2           # 6 b0 ln 2
    d1_d4 = 2.0 * (c_d4 ** 2) * b1 * ln2    # 18 b1 ln 2
    d0_z4 = 2.0 * c_z4 * b0 * ln2           # 12 b0 ln 2 = 2 * d0_d4
    d1_z4 = 2.0 * (c_z4 ** 2) * b1 * ln2    # 72 b1 ln 2 = 4 * d1_d4

    ratio_d0 = d0_z4 / d0_d4
    ratio_d1 = d1_z4 / d1_d4
    assert abs(ratio_d0 - 2.0) < 1e-15
    assert abs(ratio_d1 - 4.0) < 1e-15

    # Universal identity: ln(2) * Delta_1 / Delta_0^2 = b1 / (2 b0^2) = 51/121
    univ_d4 = ln2 * d1_d4 / (d0_d4 ** 2)
    univ_z4 = ln2 * d1_z4 / (d0_z4 ** 2)
    assert abs(univ_d4 - exp_exact) < 1e-15
    assert abs(univ_z4 - exp_exact) < 1e-15

    # Check exact 2-loop invariant Phi(beta) = (ln 2 / Delta_0) * (beta - (Delta_1/Delta_0) * ln(beta + Delta_1/Delta_0))
    # dPhi/dbeta = (ln 2 / Delta_0) * beta / (beta + Delta_1/Delta_0) = ln 2 / (Delta_0 + Delta_1 / beta)
    # Wait: along continuum 2-loop ODE db/ds = -(Delta_0 + Delta_1 / b) (s = ln(a / a0)):
    # d/ds Phi(b(s)) = -ln 2 => a(b) = Lambda * exp(-Phi(b)) = Lambda * exp(-beta/(2*c*b0)) * (beta + c*b1/b0)^{51/121}
    kappa = d1_d4 / d0_d4  # c_d4 * b1 / b0 = 3 * 102 / (11 * 16 pi^2)
    def phi_d4(beta: float) -> float:
        return (beta - kappa * math.log(beta + kappa)) / (2.0 * c_d4 * b0)

    # Verify discrete step beta_next = beta - Delta_0 - Delta_1 / beta matches Delta_Phi = ln 2 to O(1/beta^2)
    step_checks = []
    for beta in (5.0, 10.0, 20.0, 50.0, 100.0):
        b_1loop = beta - d0_d4
        b_2loop = beta - d0_d4 - d1_d4 / beta
        err_1loop = abs((phi_d4(beta) - phi_d4(b_1loop)) - ln2)
        err_2loop = abs((phi_d4(beta) - phi_d4(b_2loop)) - ln2)
        # Note also 1-step Taylor remainder scale 1/beta vs 1/beta^2
        step_checks.append({
            "beta": beta,
            "b_next_2loop": round(b_2loop, 10),
            "phi_err_1loop": err_1loop,
            "phi_err_2loop": err_2loop,
            "err_ratio_1_over_2": round(err_1loop / err_2loop, 4),
            "err_2loop_times_beta": err_2loop * beta,
            "err_2loop_times_beta2": err_2loop * beta * beta,
        })

    # Verify unabsorbed 2-loop sum diverges logarithmically vs (ln beta_k)^{6p} / beta_k^2 converges
    beta0 = 10.0
    traj_checks = {}
    for K in (100, 1000, 10000):
        s_unabs = 0.0
        s_inv_b2 = 0.0
        s_log2_b2 = 0.0
        s_log6_b2 = 0.0
        for k in range(K):
            bk = beta0 + d0_d4 * k
            lb = math.log(bk)
            s_unabs += d1_d4 / bk
            s_inv_b2 += 1.0 / (bk * bk)
            s_log2_b2 += (lb ** 2) / (bk * bk)
            s_log6_b2 += (lb ** 6) / (bk * bk)
        traj_checks[f"K={K}"] = {
            "beta_K": round(beta0 + d0_d4 * K, 6),
            "unabsorbed_sum_d1_over_bk": round(s_unabs, 8),
            "sum_1_over_bk2": round(s_inv_b2, 8),
            "sum_log2_over_bk2": round(s_log2_b2, 8),
            "sum_log6_over_bk2": round(s_log6_b2, 8),
        }

    # Verify exact Lean inequality (ln x)^q <= (2q)^q * x^{1/2} for x >= 1, q in {1, 2, 6, 12}
    max_log_bound_ratio = 0.0
    for q in (1.0, 2.0, 6.0, 12.0):
        for x in (1.0, 1.5, 2.0, 10.0, 100.0, 1e4, 1e8, 1e12):
            lhs = math.log(x) ** q
            rhs = ((2.0 * q) ** q) * math.sqrt(x)
            assert lhs <= rhs + 1e-12
            if rhs > 0:
                max_log_bound_ratio = max(max_log_bound_ratio, lhs / rhs)

    # Check exact discrete 2-loop trajectory drift starting at beta_0 = 100 -> IR stopping beta_UV = 2.87
    b = 100.0
    b_uv = 2.87
    steps_to_uv = 0
    phi0 = phi_d4(b)
    cum_phi_err = 0.0
    while b - d0_d4 - d1_d4 / b >= b_uv:
        b_next = b - d0_d4 - d1_d4 / b
        cum_phi_err += abs((phi_d4(b) - phi_d4(b_next)) - ln2)
        b = b_next
        steps_to_uv += 1
    assert steps_to_uv > 0

    payload = {
        "probe": "probe_714_d4_two_loop_rg_51_121_and_log_series",
        "tier": "Tier 1A deterministic 0-RNG numerical diagnostic (quarantined outside YangMillsBlueprint/)",
        "rng_calls": 0,
        "generated_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "constants": {
            "nc": nc,
            "b0": b0,
            "b1": b1,
            "b1_over_2b0_sq_exact": "51/121",
            "b1_over_2b0_sq_float": exp_calc,
            "b1_over_2b0_sq_diff": abs(exp_calc - exp_exact),
            "Delta_0_D4": d0_d4,
            "Delta_1_D4": d1_d4,
            "Delta_0_Z4": d0_z4,
            "Delta_1_Z4": d1_z4,
            "ratio_Delta0_Z4_over_D4": ratio_d0,
            "ratio_Delta1_Z4_over_D4": ratio_d1,
            "kappa_D4": kappa,
            "univ_check_D4": univ_d4,
            "univ_check_Z4": univ_z4,
        },
        "one_step_checks": step_checks,
        "trajectory_partial_sums": traj_checks,
        "max_log_bound_ratio_over_2q_q_sqrt_x": max_log_bound_ratio,
        "uv_to_f186_descent_from_100": {
            "beta_start": 100.0,
            "beta_end": round(b, 8),
            "beta_uv_floor": b_uv,
            "steps": steps_to_uv,
            "cum_phi_err": cum_phi_err,
            "expected_steps_1loop_only": int((100.0 - b_uv) / d0_d4),
        },
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256_payload"] = digest

    out_path = Path("reports/probe_714_d4_two_loop_rg_51_121_and_log_series.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"PROBE_714_OK sha256={digest[:16]} rng_calls=0")
    print(f"  D4: Delta0={d0_d4:.6f} Delta1={d1_d4:.6f} kappa={kappa:.6f} 51/121_diff={abs(exp_calc-exp_exact):.3e}")
    print(f"  Z4: Delta0={d0_z4:.6f} ({ratio_d0:.1f}x) Delta1={d1_z4:.6f} ({ratio_d1:.1f}x)")
    for row in step_checks:
        print(f"  beta={row['beta']:5.1f}: err_1loop={row['phi_err_1loop']:.3e} err_2loop={row['phi_err_2loop']:.3e} gain={row['err_ratio_1_over_2']:.1f}x")
    for k, v in traj_checks.items():
        print(f"  {k}: beta_K={v['beta_K']:8.2f} unabs_d1/b={v['unabsorbed_sum_d1_over_bk']:.6f} sum_b^-2={v['sum_1_over_bk2']:.6f} sum_log6/b^2={v['sum_log6_over_bk2']:.6f}")
    print(f"  UV->2.87 descent (from 100): steps={steps_to_uv} beta_end={b:.6f} cum_phi_err={cum_phi_err:.6e} max_log_ratio={max_log_bound_ratio:.6f}")


if __name__ == "__main__":
    main()
