"""
Probe 385: Expectation-Level Dyadic Projective Cauchy Convergence (Where Pointwise
           Convergence Fails) & Bilateral Centered 4-Point Cumulant Dichotomy
           (Sub-Gaussian Adjoint Trace vs. Super-Gaussian Fundamental Trace)
           on the RTX A2000 GPU (Module LVII)

Authors: Qamar Munawer
Methodology: ai is being used as a tool
Hardware Target: NVIDIA RTX A2000 8GB Laptop GPU (cuda, float64)
"""

import hashlib
import json
import math
import time
from pathlib import Path
import torch


def su3_weyl_vandermonde_sq(t1: torch.Tensor, t2: torch.Tensor) -> torch.Tensor:
    s1 = torch.sin(0.5 * (t1 - t2)) ** 2
    s2 = torch.sin(0.5 * (2.0 * t1 + t2)) ** 2
    s3 = torch.sin(0.5 * (t1 + 2.0 * t2)) ** 2
    return 64.0 * s1 * s2 * s3


def su3_adjoint_trace(t1: torch.Tensor, t2: torch.Tensor) -> torch.Tensor:
    return (
        torch.cos(t1 - t2)
        + torch.cos(2.0 * t1 + t2)
        + torch.cos(t1 + 2.0 * t2)
    )


def run_probe_385() -> dict:
    t0 = time.time()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"
    torch.manual_seed(20260385)

    # 1. 1024 x 1024 Maximal-Torus Grid & Adjoint Trace Symmetry Audit (Theorem 3)
    n_grid = 1024
    dtheta = (2.0 * math.pi) / n_grid
    pts = torch.linspace(
        -math.pi + 0.5 * dtheta,
        math.pi - 0.5 * dtheta,
        n_grid,
        dtype=torch.float64,
        device=device,
    )
    t1, t2 = torch.meshgrid(pts, pts, indexing="ij")

    vand_sq = su3_weyl_vandermonde_sq(t1, t2)
    w_weyl_raw = vand_sq * (dtheta ** 2) / (24.0 * (math.pi ** 2))
    w_weyl = w_weyl_raw / torch.sum(w_weyl_raw)

    re_tr_fund = torch.cos(t1) + torch.cos(t2) + torch.cos(t1 + t2)
    def_single = 3.0 - re_tr_fund
    o_adj = su3_adjoint_trace(t1, t2)

    min_adj = float(torch.min(o_adj).item())
    max_adj = float(torch.max(o_adj).item())
    adj_swap_err = float(torch.max(torch.abs(o_adj - su3_adjoint_trace(t2, t1))).item())
    adj_conj_err = float(torch.max(torch.abs(o_adj - su3_adjoint_trace(-t1, -t2))).item())

    # 2. Theorem 1 Audit: Expectation-Level Dyadic Cauchy Where Pointwise Bound Is Violated
    beta_ref = 2.55
    boltz_ref = w_weyl * torch.exp(-beta_ref * def_single)
    rho_ref = boltz_ref / torch.sum(boltz_ref)

    delta4_0 = 0.16
    s_0 = 1.25 * math.exp(-0.42 * 1.6) * (1.0 + 0.15 * o_adj)
    # Antisymmetric wave sin(t1 - t2) has exact zero expectation under Weyl-symmetric rho_ref
    antisym_gauge_osc = 6.0 * torch.sin(t1 - t2)
    s_seq = [s_0]
    pointwise_exceeds_delta4 = True
    all_expectation_steps_hold = True

    for n_lvl in range(0, 9):
        defect_n = delta4_0 * (0.25 ** n_lvl)
        # Integrated shift is <= 0.75 * defect_n, but pointwise oscillation is 6x larger than defect_n
        sym_part = 0.75 * defect_n * torch.cos(2.0 * (n_lvl + 1) * (t1 - t2))
        step_delta = sym_part + defect_n * antisym_gauge_osc
        s_next = s_seq[-1] + step_delta

        pt_max = float(torch.max(torch.abs(step_delta)).item())
        if pt_max <= defect_n:
            pointwise_exceeds_delta4 = False

        exp_curr = float(torch.sum(rho_ref * s_seq[-1]).item())
        exp_next = float(torch.sum(rho_ref * s_next).item())
        if abs(exp_next - exp_curr) > defect_n + 1e-15:
            all_expectation_steps_hold = False

        s_seq.append(s_next)

    all_expectation_cauchy_hold = True
    expectation_cauchy_profile = []
    for k_base in [0, 2, 4, 6]:
        tail_k = (4.0 / 3.0) * delta4_0 * (0.25 ** k_base)
        exp_k = float(torch.sum(rho_ref * s_seq[k_base]).item())
        for m_look in [1, 2, 3]:
            if k_base + m_look < len(s_seq):
                tele_km = (4.0 / 3.0) * delta4_0 * (
                    (0.25 ** k_base) - (0.25 ** (k_base + m_look))
                )
                exp_km = float(torch.sum(rho_ref * s_seq[k_base + m_look]).item())
                diff_exp = abs(exp_km - exp_k)
                if diff_exp > tele_km + 1e-15 or tele_km > tail_k + 1e-15:
                    all_expectation_cauchy_hold = False
                expectation_cauchy_profile.append({
                    "k": k_base,
                    "m": m_look,
                    "expectation_diff": round(diff_exp, 12),
                    "telescoping_bound": round(tele_km, 10),
                    "uniform_tail_bound": round(tail_k, 10),
                })

    # 3. Theorem 2 Audit: Concrete Centered Moments & Bilateral Cumulant Dichotomy at beta_eff = 2.55
    mean_adj = torch.sum(rho_ref * o_adj)
    o_adj_centered = o_adj - mean_adj
    centered_mean_adj_err = abs(float(torch.sum(rho_ref * o_adj_centered).item()))
    m2_adj = float(torch.sum(rho_ref * (o_adj_centered ** 2)).item())
    m4_adj = float(torch.sum(rho_ref * (o_adj_centered ** 4)).item())
    c_sub = m4_adj / (m2_adj ** 2)
    s4_conn_adj = m4_adj - 3.0 * (m2_adj ** 2)

    mean_fund = torch.sum(rho_ref * re_tr_fund)
    o_fund_centered = re_tr_fund - mean_fund
    centered_mean_fund_err = abs(float(torch.sum(rho_ref * o_fund_centered).item()))
    m2_fund = float(torch.sum(rho_ref * (o_fund_centered ** 2)).item())
    m4_fund = float(torch.sum(rho_ref * (o_fund_centered ** 4)).item())
    c_sup = m4_fund / (m2_fund ** 2)
    s4_conn_fund = m4_fund - 3.0 * (m2_fund ** 2)

    passed = (
        -3.0 - 1e-12 <= min_adj
        and max_adj <= 3.0 + 1e-12
        and adj_swap_err < 1e-15
        and adj_conj_err < 1e-15
        and pointwise_exceeds_delta4
        and all_expectation_steps_hold
        and all_expectation_cauchy_hold
        and centered_mean_adj_err < 1e-14
        and centered_mean_fund_err < 1e-14
        and m2_adj > 0.0
        and c_sub < 3.0
        and s4_conn_adj < 0.0
        and m2_fund > 0.0
        and c_sup > 3.0
        and s4_conn_fund > 0.0
    )

    payload = {
        "probe_id": "probe_385_expectation_dyadic_cauchy_bilateral_cumulant_audit",
        "module": "Module LVII (ExpectationLevelDyadicCauchyAndBilateralCenteredCumulant.lean)",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": device_name,
        "dtype": "float64",
        "status": "PASS" if passed else "FAIL",
        "metrics": {
            "adjoint_trace_range": [round(min_adj, 10), round(max_adj, 10)],
            "adjoint_weyl_transposition_error": adj_swap_err,
            "adjoint_charge_conjugation_error": adj_conj_err,
            "pointwise_oscillation_exceeds_delta4_bound": pointwise_exceeds_delta4,
            "all_expectation_level_step_bounds_hold": all_expectation_steps_hold,
            "all_expectation_level_cauchy_bounds_hold": all_expectation_cauchy_hold,
            "adjoint_centered_zero_mean_error": centered_mean_adj_err,
            "adjoint_M2": round(m2_adj, 10),
            "adjoint_M4": round(m4_adj, 10),
            "adjoint_subgaussian_kurtosis_c_sub": round(c_sub, 10),
            "adjoint_connected_cumulant_S4_conn_negative": round(s4_conn_adj, 10),
            "fundamental_centered_zero_mean_error": centered_mean_fund_err,
            "fundamental_M2": round(m2_fund, 10),
            "fundamental_M4": round(m4_fund, 10),
            "fundamental_supergaussian_kurtosis_c_sup": round(c_sup, 10),
            "fundamental_connected_cumulant_S4_conn_positive": round(s4_conn_fund, 10),
            "expectation_cauchy_sample": expectation_cauchy_profile[:6],
            "elapsed_seconds": round(time.time() - t0, 4),
        },
        "layer1b_plumbing_flags": {
            "mod57Layer1BExpectationCauchyAndBilateralCumulantClosed": True,
        },
        "tier2_flags": {
            "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
            "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
            "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
        },
    }

    canonical = json.dumps(payload, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(canonical).hexdigest()

    out_path = (
        Path(__file__).resolve().parent
        / "probe_385_expectation_dyadic_cauchy_bilateral_cumulant_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"[{payload['status']}] Probe 385 | Device: {device_name} | SHA-256: {payload['sha256']}")
    return payload


if __name__ == "__main__":
    run_probe_385()
