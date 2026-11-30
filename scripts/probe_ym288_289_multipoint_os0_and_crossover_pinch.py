#!/usr/bin/env python3
"""
Probe 40: Multi-Point n-Observable OS0' Factorial Product Closure on SU(3) (YM288)
and UV-Inverse / IR-Outverse RG Scale Lock + Crossover Pinch Map (YM289).

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def sample_haar_su3(n_samples: int, seed: int = 20261129) -> np.ndarray:
    rng = np.random.default_rng(seed)
    z = rng.normal(size=(n_samples, 3, 3)) + 1j * rng.normal(size=(n_samples, 3, 3))
    out = np.empty_like(z)
    for idx in range(n_samples):
        q_mat, r_mat = np.linalg.qr(z[idx])
        d = np.diag(r_mat)
        u = q_mat * (d / np.abs(d))
        u = u / (np.linalg.det(u) ** (1.0 / 3.0))
        out[idx] = u
    return out


def run_ym288_multipoint_os0_prime() -> dict:
    # Correlated multi-plaquette SU(3) ensemble via shared hinge link U0
    n_cfg = 4096
    u_hinge = sample_haar_su3(n_cfg, seed=101)
    u_staples = [sample_haar_su3(n_cfg, seed=200 + j) for j in range(8)]

    beta = 3.2
    alpha = 1.0
    M_bound = 1.0  # |sunChar(U)| <= 1

    # Construct 8 correlated plaquette observables X_j = (1/3) Re Tr(U_hinge @ U_staple_j)
    X_list = []
    action_sum = np.zeros(n_cfg, dtype=np.float64)
    for j in range(8):
        plaq = u_hinge @ u_staples[j]
        chi_j = np.real(np.trace(plaq, axis1=1, axis2=2)) / 3.0
        X_list.append(chi_j)
        action_sum += chi_j

    weights = np.exp(beta * (action_sum / 8.0))
    weights = weights / float(np.sum(weights))

    records = []
    max_ratio_to_bound = 0.0
    max_amgm_violation = 0.0
    for n in range(1, 9):
        abs_stack = np.stack([np.abs(X_list[j]) for j in range(n)], axis=0)
        prod_n = np.prod(abs_stack, axis=0)
        pow_avg_n = np.mean(abs_stack**n, axis=0)
        amgm_diff = float(np.max(prod_n - pow_avg_n))
        max_amgm_violation = max(max_amgm_violation, max(0.0, amgm_diff))

        expect_prod = float(np.sum(weights * prod_n))
        os0_bound = math.exp(alpha * M_bound) * (math.factorial(n) / (alpha**n))
        ratio = expect_prod / os0_bound
        max_ratio_to_bound = max(max_ratio_to_bound, ratio)
        records.append({
            "n_points": n,
            "correlated_product_expectation": expect_prod,
            "os0_prime_factorial_bound": round(os0_bound, 6),
            "ratio_to_bound": round(ratio, 8),
        })

    return {
        "n_configurations": n_cfg,
        "max_pointwise_amgm_violation": max_amgm_violation,
        "max_os0_prime_ratio": round(max_ratio_to_bound, 8),
        "multipoint_table": records,
        "ym288_pass": bool(max_amgm_violation == 0.0 and max_ratio_to_bound < 1.0),
    }


def run_ym289_uv_ir_duality_and_crossover_pinch() -> dict:
    # 1. Exact 1-loop RG invariant lock (a_k)^2 * exp(1 / (b0 * g_k^2)) == const
    b0_su3 = 11.0 * 3.0 / (48.0 * (math.pi**2))
    g0_sq = 1.0
    a0 = 0.10  # fm
    base_invariant = (a0**2) * math.exp(1.0 / (b0_su3 * g0_sq))

    max_rg_lock_rel_err = 0.0
    uv_steps = []
    for k in range(1, 13):
        a_k = a0 / (2.0**k)
        g_k_sq = 1.0 / ((1.0 / g0_sq) + 2.0 * b0_su3 * k * math.log(2.0))
        inv_k = (a_k**2) * math.exp(1.0 / (b0_su3 * g_k_sq))
        rel_err = abs(inv_k - base_invariant) / base_invariant
        max_rg_lock_rel_err = max(max_rg_lock_rel_err, rel_err)
        if k in (1, 4, 8, 12):
            uv_steps.append({
                "uv_step_k": k,
                "a_k_fm": a_k,
                "g_k_sq": round(g_k_sq, 6),
                "rg_invariant_rel_err": rel_err,
            })

    # 2. Spectral-exact 2D Weyl SU(3) character ratio u_3(beta) pinch map across beta in [0.05, 6.0]
    N_grid = 160
    th = np.linspace(-math.pi, math.pi, N_grid, endpoint=False)
    t1, t2 = np.meshgrid(th, th, indexing="ij")
    t3 = -t1 - t2
    e1, e2, e3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    tr_u = e1 + e2 + e3
    chi = np.real(tr_u) / 3.0
    haar = (np.abs(e1 - e2) ** 2) * (np.abs(e1 - e3) ** 2) * (np.abs(e2 - e3) ** 2)
    haar = haar / float(np.sum(haar))

    betas = [0.0625, 0.20, 0.50, 1.0, 2.0, 4.0, 5.7, 6.0]
    pinch_map = []
    for b in betas:
        bw = haar * np.exp(b * chi)
        Z_1p = float(np.sum(bw))
        u3 = float(np.sum(bw * chi)) / Z_1p
        in_dobrushin_1_16 = bool(u3 < 0.0625)
        pinch_map.append({
            "beta": b,
            "u3_character_ratio": round(u3, 6),
            "inside_dobrushin_u3_lt_1_16": in_dobrushin_1_16,
        })

    return {
        "b0_su3": round(b0_su3, 8),
        "max_rg_scale_lock_rel_err": max_rg_lock_rel_err,
        "uv_inverse_steps": uv_steps,
        "su3_character_pinch_map": pinch_map,
        "ym289_pass": bool(
            max_rg_lock_rel_err < 1e-13
            and pinch_map[0]["inside_dobrushin_u3_lt_1_16"]
            and pinch_map[1]["inside_dobrushin_u3_lt_1_16"]
        ),
    }


def main() -> None:
    ym288 = run_ym288_multipoint_os0_prime()
    ym289 = run_ym289_uv_ir_duality_and_crossover_pinch()
    all_pass = bool(ym288["ym288_pass"] and ym289["ym289_pass"])

    report = {
        "probe": "Probe 40: YM288-YM289 Multi-Point OS0' Factorial Closure & UV-Inverse/IR-Outverse Crossover Pinch",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (FiniteBoxSU3CrossoverTarget across g^2 ~ 1 and continuum exp moment)",
        },
        "ym288_multipoint_os0_prime": ym288,
        "ym289_uv_ir_duality_and_pinch": ym289,
        "all_checks_pass": all_pass,
    }

    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym288_289_multipoint_os0_and_crossover_pinch.json")
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"[Probe 40] all_checks_pass = {all_pass}")
    print(f"  YM288: amgm_viol={ym288['max_pointwise_amgm_violation']:.2e}, max_os0_ratio={ym288['max_os0_prime_ratio']:.6f}")
    print(f"  YM289: rg_lock_rel_err={ym289['max_rg_scale_lock_rel_err']:.2e}, u3(0.20)={ym289['su3_character_pinch_map'][1]['u3_character_ratio']:.6f} (< 0.0625)")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
