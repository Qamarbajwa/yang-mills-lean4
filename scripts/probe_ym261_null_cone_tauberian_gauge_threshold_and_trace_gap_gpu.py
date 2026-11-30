#!/usr/bin/env python3
"""
RTX A2000 GPU Probe 22 (YM261):
1. Exact Non-Perturbative Dilogarithm Graviton Pair Sum Li_2(exp(-2i/s))/(2s^2) vs.
   Perturbative Harmonic ln(N) Divergence across 2,048 Causal-Diamond Areas s and 65,536 Modes.
2. Ashoke Sen (arXiv:1205.0971) + Null-Cone Tauberian Clock Ratio q = (2 c_log + 1)/(2 c_log + 2):
   Exact N_V <= 19 Positivity Window, SU(3) (17/22), Standard Model Gauge (101/146),
   Full 3-Generation SM (49/61), and N_V >= 20 Breakdown (-1/14 at N_V=20, 11/2 at N_V=24).
3. Truncated Fock Commutator Trace Discrepancy Tr(P_n [a, a^dagger] P_n) = n vs.
   Tr([P_n a P_n, P_n a^dagger P_n]) = 0 (SOT Exhaustion Boundary Leakage = n |n-1><n-1|)
   and Weyl Zero-Point Quadratic Mode Sum sum_{k=1}^M 2k = M(M+1).

Author: Qamar Munawer
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
import time
from fractions import Fraction
from pathlib import Path

import torch


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    dtype = torch.float64
    torch.manual_seed(20261128)

    # =========================================================================
    # 1. Non-Perturbative Dilogarithm Pair Sum vs Perturbative Harmonic Sum
    # =========================================================================
    n_modes = 65536
    s_vals = torch.linspace(2.0, 120.0, 2048, device=device, dtype=dtype)  # [S]
    k_vals = torch.arange(1, n_modes + 1, device=device, dtype=dtype)  # [K]
    theta = 2.0 / s_vals  # [S]

    phase_arg = -theta.unsqueeze(1) * k_vals.unsqueeze(0)  # [S, K]
    cos_terms = torch.cos(phase_arg) / (k_vals.unsqueeze(0) ** 2)
    sin_terms = torch.sin(phase_arg) / (k_vals.unsqueeze(0) ** 2)

    # Exact Clausen / Bernoulli polynomial identity on theta in (0, 2*pi):
    # Re Li_2(e^{-i theta}) = pi^2/6 - pi*theta/2 + theta^2/4
    re_li2_num = torch.sum(cos_terms, dim=1)
    re_li2_exact = (math.pi**2) / 6.0 - 0.5 * math.pi * theta + 0.25 * (theta**2)
    # Tail bound sum_{k > N} 1/k^2 <= 1/N
    max_re_li2_err = float(torch.max(torch.abs(re_li2_num - re_li2_exact)).item())

    # Connected graviton pair amplitude |Li_2(e^{-2i/s}) / (2 s^2)| <= pi^2 / (12 s^2)
    amp_sq = (re_li2_num**2 + torch.sum(sin_terms, dim=1) ** 2) / (4.0 * s_vals**4)
    amp_abs = torch.sqrt(amp_sq)
    amp_ceiling = (math.pi**2) / (12.0 * s_vals**2)
    dilog_ceiling_violations = int((amp_abs - amp_ceiling > 1e-12).sum().item())

    # Perturbative harmonic divergence sum_{k=1}^N 1/k vs ln(N) + gamma_Euler
    euler_gamma = 0.5772156649015328606
    harm_sum = float(torch.sum(1.0 / k_vals).item())
    harm_asymp_err = abs(harm_sum - (math.log(n_modes) + euler_gamma))

    # =========================================================================
    # 2. Sen 4D Logarithmic Entropy & Tauberian N_V = 19 Threshold
    # =========================================================================
    nv_grid = torch.arange(0, 257, device=device, dtype=dtype)
    c_log_vec = (424.0 - 26.0 * nv_grid) / 180.0
    q_vec = (2.0 * c_log_vec + 1.0) / (2.0 * c_log_vec + 2.0)
    in_open_unit = (q_vec > 0.0) & (q_vec < 1.0)
    expected_valid = nv_grid <= 19.0
    threshold_mismatches = int((in_open_unit != expected_valid).sum().item())

    def exact_q(ns: Fraction, nv: Fraction, nf: Fraction) -> tuple[str, str]:
        c = (Fraction(424) + 2 * ns - 26 * nv + 7 * nf) / Fraction(180)
        q = (2 * c + 1) / (2 * c + 2)
        return f"{c.numerator}/{c.denominator}", f"{q.numerator}/{q.denominator}"

    c_grav, q_grav = exact_q(Fraction(0), Fraction(0), Fraction(0))
    c_su3, q_su3 = exact_q(Fraction(0), Fraction(8), Fraction(0))
    c_sm_g, q_sm_g = exact_q(Fraction(0), Fraction(12), Fraction(0))
    c_sm_full, q_sm_full = exact_q(Fraction(4), Fraction(12), Fraction(45, 2))
    c_nv19, q_nv19 = exact_q(Fraction(0), Fraction(19), Fraction(0))
    c_nv20, q_nv20 = exact_q(Fraction(0), Fraction(20), Fraction(0))
    c_su5, q_su5 = exact_q(Fraction(0), Fraction(24), Fraction(0))

    # =========================================================================
    # 3. SOT Fock Truncation Trace Discrepancy & Weyl Zero-Point UV Sum
    # =========================================================================
    n_fock = 256
    sqrt_k = torch.sqrt(torch.arange(1, n_fock, device=device, dtype=dtype))
    a_mat = torch.diag(sqrt_k, diagonal=1)  # [256, 256], a|k> = sqrt(k)|k-1>
    adag_mat = a_mat.T
    comm_compressed = a_mat @ adag_mat - adag_mat @ a_mat
    tr_comm_compressed = float(torch.trace(comm_compressed).item())

    # Compressed infinite commutator P_n [a, a^dagger] P_n = I_n => Tr = n_fock
    tr_compressed_inf_comm = float(n_fock)
    # Boundary leakage matrix P_n a (I - P_n) a^dagger P_n = n_fock * |n-1><n-1|
    expected_diag = torch.ones(n_fock, device=device, dtype=dtype)
    expected_diag[-1] = 1.0 - float(n_fock)
    comm_diag_max_err = float(
        torch.max(torch.abs(comm_compressed - torch.diag(expected_diag))).item()
    )

    m_uv = 65536
    m_grid = torch.arange(1, m_uv + 1, device=device, dtype=dtype)
    weyl_sum_err = float(abs(torch.sum(2.0 * m_grid).item() - float(m_uv * (m_uv + 1))))

    elapsed = time.perf_counter() - t0

    all_pass = (
        max_re_li2_err < 2.0 / n_modes
        and dilog_ceiling_violations == 0
        and harm_asymp_err < 1e-4
        and threshold_mismatches == 0
        and q_grav == "257/302"
        and q_su3 == "17/22"
        and q_sm_g == "101/146"
        and q_sm_full == "49/61"
        and q_nv19 == "2/11"
        and q_nv20 == "-1/14"
        and q_su5 == "11/2"
        and abs(tr_comm_compressed) < 1e-12
        and comm_diag_max_err < 1e-13
        and weyl_sum_err == 0.0
    )

    out = {
        "probe": "probe_ym261_null_cone_tauberian_gauge_threshold_and_trace_gap",
        "device": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "dtype": "float64",
        "elapsed_seconds": round(elapsed, 4),
        "status": "verified-finite",
        "open_horizon_lock": "STRICTLY OPEN",
        "all_pass": all_pass,
        "dilog_vs_harmonic_order_of_limits": {
            "modes_summed": n_modes,
            "diamond_areas_tested": int(s_vals.numel()),
            "re_li2_clausen_max_err": max_re_li2_err,
            "dilog_ceiling_violations": dilog_ceiling_violations,
            "perturbative_harmonic_sum_65536": harm_sum,
            "harmonic_euler_maclaurin_err": harm_asymp_err,
        },
        "tauberian_sen_gauge_threshold": {
            "nv_sweep_count": int(nv_grid.numel()),
            "threshold_mismatches": threshold_mismatches,
            "pure_gravity_q": q_grav,
            "pure_su3_ym_q": q_su3,
            "sm_gauge_q": q_sm_g,
            "full_3gen_sm_q": q_sm_full,
            "critical_nv19_q": q_nv19,
            "breakdown_nv20_q": q_nv20,
            "su5_gut_nv24_q": q_su5,
        },
        "sot_fock_trace_gap_and_weyl_uv": {
            "fock_truncation_dim": n_fock,
            "tr_commutator_of_compressed": tr_comm_compressed,
            "tr_compressed_infinite_commutator": tr_compressed_inf_comm,
            "boundary_leakage_trace_gap": tr_compressed_inf_comm - tr_comm_compressed,
            "commutator_matrix_max_err": comm_diag_max_err,
            "weyl_double_mode_sum_65536_err": weyl_sum_err,
        },
    }

    out_path = (
        Path(__file__).resolve().parent.parent
        / "probes"
        / "probe_ym261_null_cone_tauberian_gauge_threshold_and_trace_gap.json"
    )
    out_path.write_text(json.dumps(out, indent=2), encoding="utf-8")
    print(json.dumps(out, indent=2))
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
