#!/usr/bin/env python3
"""
Probe 93 (YM343): Explicit Fin K_primes Prime-Phase Quantum Euler Register
(2^K_primes Composite State Compression in Depth 1), Additive Log-Prime Phase
Linearity, and Hadamard-Test Zeta Interference Envelope at the First Three
Riemann Zeta Zeros (gamma_1 = 14.134725, gamma_2 = 21.022040, gamma_3 = 25.010858).
"""

from __future__ import annotations

import json
import math
from pathlib import Path


FIRST_25_PRIMES = [
    2, 3, 5, 7, 11, 13, 17, 19, 23, 29,
    31, 37, 41, 43, 47, 53, 59, 61, 67, 71,
    73, 79, 83, 89, 97,
]


def prime_qubit_mod_sq(w_p: float, theta_p: float) -> float:
    c_p = math.cos(theta_p)
    s_p = math.sin(theta_p)
    re_part = (1.0 + w_p * c_p) / (1.0 + w_p)
    im_part = -(w_p * s_p) / (1.0 + w_p)
    return re_part * re_part + im_part * im_part


def register_mod_sq(primes: list[int], sigma: float, t: float) -> float:
    prod_val = 1.0
    for p in primes:
        w_p = p ** (-sigma)
        theta_p = t * math.log(float(p))
        prod_val *= prime_qubit_mod_sq(w_p, theta_p)
    return prod_val


def run_probe_ym343() -> dict:
    sigma = 0.50
    k_primes = len(FIRST_25_PRIMES)
    composite_states_spanned = 2 ** k_primes  # 33,554,432 states from 25 qubits in depth 1

    # Verify single-qubit identity and envelope across all 25 primes and sample t
    max_cosine_dip_identity_err = 0.0
    envelope_pass = True

    for p in FIRST_25_PRIMES:
        w_p = p ** (-sigma)
        low_env = ((1.0 - w_p) / (1.0 + w_p)) ** 2
        for t in [0.0, 1.5, 14.13472514, 21.02203964, 25.01085758]:
            theta_p = t * math.log(float(p))
            mod_sq = prime_qubit_mod_sq(w_p, theta_p)
            dip_formula = 1.0 - (2.0 * w_p * (1.0 - math.cos(theta_p))) / ((1.0 + w_p) ** 2)
            max_cosine_dip_identity_err = max(max_cosine_dip_identity_err, abs(mod_sq - dip_formula))
            if not (low_env - 1e-15 <= mod_sq <= 1.0 + 1e-15):
                envelope_pass = False

    # Compare register Hadamard interference at t = 0 vs first 3 Riemann zeta zero frequencies
    mod_sq_at_t0 = register_mod_sq(FIRST_25_PRIMES, sigma, 0.0)
    zeta_zeros = [14.1347251417, 21.0220396388, 25.0108575801]
    zeta_zero_interferences = {
        f"gamma_{i+1}_{g:.4f}": register_mod_sq(FIRST_25_PRIMES, sigma, g)
        for i, g in enumerate(zeta_zeros)
    }

    # Verify exact brute-force 2^8 = 256 state expansion matches depth-1 tensor product for K = 8
    k_small = 8
    primes_8 = FIRST_25_PRIMES[:k_small]
    t_test = 14.1347251417
    z_norm_8 = math.prod(1.0 + (p ** (-sigma)) for p in primes_8)
    brute_re = 0.0
    brute_im = 0.0
    for mask in range(1 << k_small):
        n_comp = 1
        for bit_idx in range(k_small):
            if (mask >> bit_idx) & 1:
                n_comp *= primes_8[bit_idx]
        weight = (n_comp ** (-sigma)) / z_norm_8
        phase = -t_test * math.log(float(n_comp))
        brute_re += weight * math.cos(phase)
        brute_im += weight * math.sin(phase)

    brute_mod_sq_8 = brute_re ** 2 + brute_im ** 2
    tensor_mod_sq_8 = register_mod_sq(primes_8, sigma, t_test)
    euler_tensor_vs_256_sum_err = abs(brute_mod_sq_8 - tensor_mod_sq_8)

    all_checks_pass = (
        envelope_pass
        and max_cosine_dip_identity_err < 1e-15
        and abs(mod_sq_at_t0 - 1.0) < 1e-15
        and all(val < 0.02 for val in zeta_zero_interferences.values())
        and euler_tensor_vs_256_sum_err < 1e-14
    )

    return {
        "certificate": "YM343_ExplicitFinKPrimesQuantumEulerRegisterAndHadamardZetaInterferenceCert",
        "probe": "Probe 93",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "k_prime_qubits": k_primes,
        "depth_1_composite_states_spanned": composite_states_spanned,
        "max_cosine_dip_identity_err": max_cosine_dip_identity_err,
        "euler_depth1_tensor_vs_256_composite_sum_err": euler_tensor_vs_256_sum_err,
        "hadamard_mod_sq_at_t0": mod_sq_at_t0,
        "hadamard_mod_sq_at_first_3_zeta_zeros": zeta_zero_interferences,
    }


if __name__ == "__main__":
    result = run_probe_ym343()
    out_path = Path("probes/probe_ym343_fin_k_primes_quantum_euler_register_and_zeta_interference.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)