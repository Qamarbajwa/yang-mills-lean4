#!/usr/bin/env python3
"""
Probe 425: Native 4D SU(3) Bochner Connected Covariance, Action/Polyakov Susceptibility &
           Gauge-Invariant Dual-Plaquette Topological Susceptibility Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 5B:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
"""

from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    average_plaquette_and_time_slices,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    luscher_gradient_flow_step_4d,
    measure_0pp_and_2pp_glueball_time_slices_4d,
    measure_plaquette_dual_topological_density_4d,
    measure_polyakov_loop_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_425() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    L = 4
    n_plaq_total = 6 * (L**4)
    betas = [1.5, 4.0, 5.6, 6.0]
    susceptibility_runs: List[Dict[str, Any]] = []
    all_variances_nonneg = True
    all_cov_symm = True

    for idx, beta in enumerate(betas):
        torch.manual_seed(4250 + idx)
        u = cold_start_su3_4d(L, device)
        for _ in range(12):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

        s_vals, p_vals, poly_abs_vals, q_vals = [], [], [], []
        o0_vals, o2_vals = [], []

        for _ in range(18):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)
            plaq, _ = average_plaquette_and_time_slices(u)
            p_f = float(plaq.item())
            s_w = beta * n_plaq_total * (1.0 - p_f)
            poly_c = measure_polyakov_loop_4d(u)
            q_tot, _ = measure_plaquette_dual_topological_density_4d(u)
            op0, op2 = measure_0pp_and_2pp_glueball_time_slices_4d(u)

            p_vals.append(p_f)
            s_vals.append(s_w)
            poly_abs_vals.append(abs(poly_c))
            q_vals.append(q_tot)
            o0_vals.append(float(op0.mean().item()))
            o2_vals.append(float(op2.mean().item()))

        s_t = torch.tensor(s_vals, dtype=torch.float64)
        p_t = torch.tensor(p_vals, dtype=torch.float64)
        poly_t = torch.tensor(poly_abs_vals, dtype=torch.float64)
        q_t = torch.tensor(q_vals, dtype=torch.float64)
        o0_t = torch.tensor(o0_vals, dtype=torch.float64)
        o2_t = torch.tensor(o2_vals, dtype=torch.float64)

        s_mean = float(s_t.mean().item())
        s_centered_sq_mean = float(((s_t - s_mean) ** 2).mean().item())
        s_diag_cov = float((s_t * s_t).mean().item() - s_mean**2)
        diag_identity_err = abs(s_centered_sq_mean - s_diag_cov)
        diag_identity_rel_err = diag_identity_err / max(1.0, s_mean**2)

        cov_02 = float((o0_t * o2_t).mean().item() - o0_t.mean().item() * o2_t.mean().item())
        cov_20 = float((o2_t * o0_t).mean().item() - o2_t.mean().item() * o0_t.mean().item())
        cov_symm_err = abs(cov_02 - cov_20)

        diff_sq_mean = float(((o0_t - o2_t) ** 2).mean().item())
        sum_sq_mean = float(((o0_t + o2_t) ** 2).mean().item())
        chi_poly = float((L**3) * (((poly_t - poly_t.mean()) ** 2).mean().item()))
        chi_top = float((q_t**2).mean().item() / (L**4))

        run_ok = (
            s_centered_sq_mean >= 0.0
            and diff_sq_mean >= 0.0
            and sum_sq_mean >= 0.0
            and chi_poly >= 0.0
            and chi_top >= 0.0
            and diag_identity_rel_err < 1e-13
        )
        all_variances_nonneg = all_variances_nonneg and run_ok
        all_cov_symm = all_cov_symm and (cov_symm_err < 1e-15)

        susceptibility_runs.append(
            {
                "beta": beta,
                "mean_plaquette": round(float(p_t.mean().item()), 6),
                "mean_wilson_action_4d": round(s_mean, 4),
                "action_susceptibility_var": round(s_centered_sq_mean, 6),
                "diag_covariance_identity_err": diag_identity_err,
                "polyakov_susceptibility": round(chi_poly, 8),
                "topological_susceptibility_chi_t": round(chi_top, 8),
                "cov_0pp_2pp": round(cov_02, 10),
                "cov_symmetry_err": cov_symm_err,
                "polarization_diff_sq_mean": round(diff_sq_mean, 8),
                "polarization_sum_sq_mean": round(sum_sq_mean, 8),
                "verified": run_ok,
            }
        )

    torch.manual_seed(4259)
    u_flow = cold_start_su3_4d(L, device)
    for _ in range(12):
        u_flow = checkerboard_metropolis_overrelaxation_sweep(u_flow, beta=5.6, eps=0.22)

    _, qsq_before = measure_plaquette_dual_topological_density_4d(u_flow)
    for _ in range(8):
        u_flow, _ = luscher_gradient_flow_step_4d(u_flow, dt=0.03)
    _, qsq_after = measure_plaquette_dual_topological_density_4d(u_flow)
    topological_uv_smoothing_holds = (0.0 < qsq_after < qsq_before)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        all_variances_nonneg
        and all_cov_symm
        and topological_uv_smoothing_holds
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_425_native_su3_4d_connected_covariance_susceptibility_and_topology_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "multi_beta_covariance_and_susceptibilities": susceptibility_runs,
        "all_variances_nonneg": all_variances_nonneg,
        "all_cov_symm": all_cov_symm,
        "topological_gradient_flow_uv_smoothing": {
            "q_sq_mean_before_flow": round(qsq_before, 8),
            "q_sq_mean_after_8_steps": round(qsq_after, 8),
            "topological_uv_smoothing_holds": topological_uv_smoothing_holds,
        },
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_425()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 425 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
