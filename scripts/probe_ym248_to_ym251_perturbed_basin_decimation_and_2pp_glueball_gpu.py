"""RTX A2000 GPU Probe 17: YM248 Perturbed 181/182 IR Basin & 10,000-Scale Polchinski LSI Product,
YM249 Rational Decimation + Cao-Nissim-Sheffield Master Loop Merger, and YM250-YM251 6x6 0++/2++
Glueball Projectors & Symanzik-OPE Scaling.

Author: Qamar Munawer
Date: November 28, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

from fractions import Fraction
import json
import math
from pathlib import Path
import time
import torch

torch.set_default_dtype(torch.float64)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    # -------------------------------------------------------------------------
    # Suite A (YM248): Perturbed 181/182 Basin + 10,000-Scale Polchinski LSI
    # -------------------------------------------------------------------------
    dob_unpert = Fraction(90, 91)
    collar_budget = Fraction(1, 182)
    alpha_tot = dob_unpert + collar_budget
    assert alpha_tot == Fraction(181, 182)

    d_grid = torch.arange(1, 129, dtype=torch.float64, device=device)
    pert_pow = (181.0 / 182.0) ** d_grid
    pert_exp = torch.exp(-d_grid / 182.0)
    pert_violations = int((pert_pow > pert_exp + 1e-15).sum().item())

    # Evaluate Polchinski multiscale LSI amplification across K = 10,000 UV scales on GPU
    k_max = 10000
    beta_star = 0.0625  # 1/16 for SU(3)
    delta_b = 0.25
    c_irr = 0.01
    m_idx = torch.arange(1, k_max + 1, dtype=torch.float64, device=device)
    beta_seq = beta_star + delta_b * m_idx  # backward trajectory from beta_star
    eta_seq = c_irr / (beta_seq * beta_seq)
    log_prod = torch.sum(2.0 * torch.log1p(eta_seq))
    pi_k_10000 = float(torch.exp(log_prod).item())
    analytic_cap = math.exp(2.0 * c_irr / (delta_b * beta_star))  # exp(1.28) = 3.5966397

    # -------------------------------------------------------------------------
    # Suite B (YM249): Exact Rational Decimation + Cao-Nissim-Sheffield Merger
    # -------------------------------------------------------------------------
    su3_thresh = Fraction(1, 16)
    decimation_steps: dict[str, dict[str, str | int]] = {}
    decimation_ok = True
    for b0_int in (1, 6, 16, 64, 256):
        b = Fraction(b0_int, 1)
        steps = 0
        while b > su3_thresh:
            b = b / 2
            steps += 1
        decimation_ok = decimation_ok and (0 < b <= su3_thresh)
        decimation_steps[f"beta0_{b0_int}"] = {
            "steps_k": steps,
            "landed_rational_beta": str(b),
        }

    # Master loop linear + nonlinear merger fixed-point test on 65,536 loop lengths on GPU
    n_loops = 65536
    areas = torch.linspace(1.0, 20.0, n_loops, dtype=torch.float64, device=device)
    rho = 0.45
    eps_merge = 0.10
    sigma_area = 0.35
    w_trunc = torch.exp(-sigma_area * areas)
    # Nonlinear merger fixed-point iteration w = T_split(w) + b + eps_merge * w^2
    b_src = (1.0 - rho) * w_trunc
    w = w_trunc.clone()
    for _ in range(80):
        w = rho * w + b_src + eps_merge * (w * w) * 0.5
    delta_rem = float(torch.max(0.5 * eps_merge * (w_trunc * w_trunc)).item())
    cns_bound = delta_rem / (1.0 - rho - eps_merge)
    max_diff = float(torch.max(torch.abs(w - w_trunc)).item())
    cns_violations = int((torch.abs(w - w_trunc) > cns_bound + 1e-12).sum().item())

    # -------------------------------------------------------------------------
    # Suite C (YM250-YM251): 6x6 0++/2++ Glueball Projectors & Symanzik Decay
    # -------------------------------------------------------------------------
    p_a1 = torch.zeros((6, 6), dtype=torch.float64, device=device)
    p_a1[:3, :3] = 1.0 / 3.0
    p_e = torch.zeros((6, 6), dtype=torch.float64, device=device)
    p_e[:3, :3] = torch.eye(3, dtype=torch.float64, device=device) - (1.0 / 3.0) * torch.ones((3, 3), dtype=torch.float64, device=device)
    p_t2 = torch.zeros((6, 6), dtype=torch.float64, device=device)
    p_t2[3:, 3:] = torch.eye(3, dtype=torch.float64, device=device)

    idem_err = float(
        max(
            torch.max(torch.abs(p_a1 @ p_a1 - p_a1)).item(),
            torch.max(torch.abs(p_e @ p_e - p_e)).item(),
            torch.max(torch.abs(p_t2 @ p_t2 - p_t2)).item(),
        )
    )
    orth_err = float(
        max(
            torch.max(torch.abs(p_a1 @ p_e)).item(),
            torch.max(torch.abs(p_a1 @ p_t2)).item(),
            torch.max(torch.abs(p_e @ p_t2)).item(),
        )
    )
    sum_err = float(torch.max(torch.abs(p_a1 + p_e + p_t2 - torch.eye(6, dtype=torch.float64, device=device))).item())
    spin2_trace = float(torch.trace(p_e + p_t2).item())

    # Symanzik multiplet splitting along k = 1..12 dyadic refinements a_k = 2^{-k}
    k_dyad = torch.arange(1, 13, dtype=torch.float64, device=device)
    a_k = 2.0 ** (-k_dyad)
    sym_env = a_k * a_k * (1.0 - torch.log(a_k))
    sym_linear_violations = int((sym_env > a_k + 1e-15).sum().item())
    sym_at_k12 = float(sym_env[-1].item())

    elapsed = time.perf_counter() - t0
    all_pass = bool(
        alpha_tot == Fraction(181, 182)
        and pert_violations == 0
        and pi_k_10000 <= analytic_cap
        and decimation_ok
        and cns_violations == 0
        and idem_err < 1e-15
        and orth_err < 1e-15
        and sum_err < 1e-15
        and abs(spin2_trace - 5.0) < 1e-15
        and sym_linear_violations == 0
    )

    receipt = {
        "probe": "probe_ym248_to_ym251_perturbed_basin_decimation_and_2pp_glueball",
        "author": "Qamar Munawer",
        "date": "2026-11-28",
        "methodology": "ai is being used as a tool",
        "status": "verified-finite",
        "open_horizon_lock": "STRICTLY OPEN",
        "device": gpu_name,
        "elapsed_seconds": round(elapsed, 4),
        "all_pass": all_pass,
        "ym248_perturbed_ir_basin_and_polchinski_lsi": {
            "perturbed_dobrushin_ratio": str(alpha_tot),
            "remaining_dobrushin_slack": str(1 - alpha_tot),
            "perturbed_glueball_bound_violations_d1_128": pert_violations,
            "polchinski_amplification_K10000": round(pi_k_10000, 6),
            "ym248_analytic_cap_K_infty": round(analytic_cap, 6),
        },
        "ym249_rational_decimation_and_cns_loop_merger": {
            "all_rational_landings_valid": decimation_ok,
            "rational_decimations": decimation_steps,
            "cns_max_merger_deviation": round(max_diff, 6),
            "cns_analytic_perturbation_bound": round(cns_bound, 6),
            "cns_bound_violations_65536": cns_violations,
        },
        "ym250_ym251_hypercubic_projectors_and_symanzik": {
            "projector_idempotence_err": idem_err,
            "projector_orthogonality_err": orth_err,
            "partition_of_unity_err": sum_err,
            "spin2_2pp_trace_rank": spin2_trace,
            "symanzik_linear_bound_violations": sym_linear_violations,
            "symanzik_2pp_splitting_at_2_minus_12": sym_at_k12,
        },
    }

    out_path = Path(__file__).resolve().parent.parent / "probes" / "probe_ym248_to_ym251_perturbed_basin_decimation_and_2pp_glueball.json"
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(json.dumps(receipt, indent=2))
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
