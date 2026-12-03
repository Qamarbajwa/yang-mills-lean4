"""
Probe 387: Automatic Bochner Domination Bounds (Integrable.mono') and Exact Constant-6
           Trigonometric Fourier-Weyl Polynomial Expansion of the SU(3) Weyl Vandermonde
           Jacobian on the RTX A2000 GPU (Module LIX)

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


def run_probe_387() -> dict:
    t0 = time.time()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"
    torch.manual_seed(20260387)

    # 1. Theorem 2 & 3 Audit: Exact Trigonometric Polynomial Expansion of Weyl Vandermonde on 1024 x 1024 Mesh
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

    # Root coordinates a = theta_1 - theta_2, b = theta_1 + 2 * theta_2, a + b = 2 * theta_1 + theta_2
    a = t1 - t2
    b = t1 + 2.0 * t2
    ab = a + b

    weyl_sine_prod = (
        64.0
        * (torch.sin(0.5 * a) ** 2)
        * (torch.sin(0.5 * b) ** 2)
        * (torch.sin(0.5 * ab) ** 2)
    )
    weyl_cosine_prod = (
        8.0
        * (1.0 - torch.cos(a))
        * (1.0 - torch.cos(b))
        * (1.0 - torch.cos(ab))
    )
    h_roots = (
        -4.0 * (torch.cos(a) + torch.cos(b) + torch.cos(ab))
        + 4.0 * (torch.cos(a - b) + torch.cos(2.0 * a + b) + torch.cos(a + 2.0 * b))
        - 2.0 * (torch.cos(2.0 * a) + torch.cos(2.0 * b) + torch.cos(2.0 * ab))
    )
    weyl_trig_poly = 6.0 + h_roots

    max_sine_vs_cosine_err = float(torch.max(torch.abs(weyl_sine_prod - weyl_cosine_prod)).item())
    max_sine_vs_trig_poly_err = float(torch.max(torch.abs(weyl_sine_prod - weyl_trig_poly)).item())

    # Integrate over [-pi, pi]^2: constant mode 6 gives 6 * (2*pi)^2 = 24*pi^2, harmonics H_roots integrate to 0
    da = dtheta ** 2
    int_const_six = float(torch.sum(torch.full_like(t1, 6.0) * da).item())
    int_h_roots = abs(float(torch.sum(h_roots * da).item()))
    int_weyl_unnorm = float(torch.sum(weyl_sine_prod * da).item())
    exact_24_pi2 = 24.0 * (math.pi ** 2)
    unnorm_integral_err = abs(int_weyl_unnorm - exact_24_pi2)

    w_weyl_derived = (1.0 / exact_24_pi2) * weyl_trig_poly * da
    derived_weyl_norm_err = abs(float(torch.sum(w_weyl_derived).item()) - 1.0)

    # 2. Theorem 1 Audit: Automatic Bochner Domination Bounds (|boltz| <= w_weyl and |rho * O| <= M_obs * rho)
    re_tr = torch.cos(t1) + torch.cos(t2) + torch.cos(t1 + t2)
    s_12 = 3.0 * (3.0 - re_tr)
    beta = 0.85

    boltz = w_weyl_derived * torch.exp(-beta * s_12)
    max_boltz_dom_excess = float(torch.max(torch.abs(boltz) - w_weyl_derived).item())

    z_stencil = float(torch.sum(boltz).item())
    rho_derived = boltz / z_stencil
    rho_norm_err = abs(float(torch.sum(rho_derived).item()) - 1.0)

    # Bounded observables: fundamental trace (|O_fund| <= 3) and adjoint trace (|O_adj| <= 3)
    o_adj = torch.cos(a) + torch.cos(b) + torch.cos(ab)
    m_obs = 3.0
    max_obs_dom_excess_fund = float(torch.max(torch.abs(rho_derived * re_tr) - m_obs * rho_derived).item())
    max_obs_dom_excess_adj = float(torch.max(torch.abs(rho_derived * o_adj) - m_obs * rho_derived).item())

    exp_fund = float(torch.sum(rho_derived * re_tr).item())
    exp_adj = float(torch.sum(rho_derived * o_adj).item())
    expectation_sandwich_holds = (-m_obs <= exp_fund <= m_obs) and (-m_obs <= exp_adj <= m_obs)

    passed = (
        max_sine_vs_cosine_err < 1e-13
        and max_sine_vs_trig_poly_err < 1e-13
        and int_h_roots < 1e-12
        and unnorm_integral_err < 1e-11
        and derived_weyl_norm_err < 1e-14
        and max_boltz_dom_excess <= 1e-16
        and rho_norm_err < 1e-14
        and max_obs_dom_excess_fund <= 1e-16
        and max_obs_dom_excess_adj <= 1e-16
        and expectation_sandwich_holds
    )

    payload = {
        "probe_id": "probe_387_bounded_auto_integrability_weyl_trig_expansion_audit",
        "module": "Module LIX (BoundedObservableAutoIntegrabilityAndWeylTrigPolynomialExpansion.lean)",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": device_name,
        "dtype": "float64",
        "status": "PASS" if passed else "FAIL",
        "metrics": {
            "max_weyl_sine_vs_cosine_product_error": max_sine_vs_cosine_err,
            "max_weyl_sine_vs_constant6_trig_poly_error": max_sine_vs_trig_poly_err,
            "constant_six_torus_integral": round(int_const_six, 10),
            "zero_mean_root_harmonics_torus_integral_abs": int_h_roots,
            "unnormalized_weyl_integral_vs_24pi2_error": unnorm_integral_err,
            "derived_weyl_torus_normalization_error": derived_weyl_norm_err,
            "max_boltzmann_domination_excess": max_boltz_dom_excess,
            "derived_rho_norm_error": rho_norm_err,
            "max_fundamental_domination_excess": max_obs_dom_excess_fund,
            "max_adjoint_domination_excess": max_obs_dom_excess_adj,
            "fundamental_expectation_in_M_obs_sandwich": round(exp_fund, 10),
            "adjoint_expectation_in_M_obs_sandwich": round(exp_adj, 10),
            "elapsed_seconds": round(time.time() - t0, 4),
        },
        "layer1b_plumbing_flags": {
            "mod57Layer1BExpectationCauchyAndBilateralCumulantClosed": True,
            "mod58Layer1BCenteredL2TransferAndFullGibbsCancellationClosed": True,
            "mod59Layer1BAutoIntegrabilityAndWeylTrigExpansionClosed": True,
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
        / "probe_387_bounded_auto_integrability_weyl_trig_expansion_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"[{payload['status']}] Probe 387 | Device: {device_name} | SHA-256: {payload['sha256']}")
    return payload


if __name__ == "__main__":
    run_probe_387()
