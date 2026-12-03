#!/usr/bin/env python3
"""
Probe 426: Native 4D SU(3) Osterwalder-Seiler Euclidean Time-Reflection Involution Theta(U),
           Action Invariance, Reflection-Symmetric Bochner Expectation & Connected Reflection Covariance Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 5C:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge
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
    apply_euclidean_time_reflection_4d,
    average_plaquette_and_time_slices,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    measure_0pp_and_2pp_glueball_time_slices_4d,
    measure_planar_wilson_loops_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_426() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6)]
    run_summaries: List[Dict[str, Any]] = []
    all_reflection_checks_pass = True

    for idx, (L, beta) in enumerate(configs):
        torch.manual_seed(4260 + idx)
        u = cold_start_su3_4d(L, device)
        n_therm = 10 if L == 4 else 8
        n_meas = 14 if L == 4 else 10
        for _ in range(n_therm):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

        max_involution_err = 0.0
        max_action_refl_err = 0.0
        max_w22_refl_err = 0.0
        f1_theta_f1_list, f1_sq_list = [], []
        f1_vals, f2_vals, f1_theta_vals, f2_theta_vals = [], [], [], []

        for _ in range(n_meas):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)
            u_theta = apply_euclidean_time_reflection_4d(u)
            u_theta2 = apply_euclidean_time_reflection_4d(u_theta)

            inv_err = float(torch.max(torch.abs(u_theta2 - u)).item())
            max_involution_err = max(max_involution_err, inv_err)

            p_u, _ = average_plaquette_and_time_slices(u)
            p_th, _ = average_plaquette_and_time_slices(u_theta)
            act_err = abs(float(p_u.item()) - float(p_th.item()))
            max_action_refl_err = max(max_action_refl_err, act_err)

            w_u = measure_planar_wilson_loops_4d(u, max_r=2, max_t=2)
            w_th = measure_planar_wilson_loops_4d(u_theta, max_r=2, max_t=2)
            max_w22_refl_err = max(max_w22_refl_err, abs(w_u[(2, 2)] - w_th[(2, 2)]))

            op0_u, op2_u = measure_0pp_and_2pp_glueball_time_slices_4d(u)
            op0_th, op2_th = measure_0pp_and_2pp_glueball_time_slices_4d(u_theta)

            f1_u = 0.5 * float((op0_u[1] + op0_u[L - 1]).item())
            f1_th = 0.5 * float((op0_th[1] + op0_th[L - 1]).item())
            f2_u = 0.5 * float((op2_u[1] + op2_u[L - 1]).item())
            f2_th = 0.5 * float((op2_th[1] + op2_th[L - 1]).item())

            f1_theta_f1_list.append(f1_th * f1_u)
            f1_sq_list.append(f1_u * f1_u)
            f1_vals.append(f1_u)
            f2_vals.append(f2_u)
            f1_theta_vals.append(f1_th)
            f2_theta_vals.append(f2_th)

        f1_t = torch.tensor(f1_vals, dtype=torch.float64)
        f2_t = torch.tensor(f2_vals, dtype=torch.float64)
        f1_th_t = torch.tensor(f1_theta_vals, dtype=torch.float64)
        f2_th_t = torch.tensor(f2_theta_vals, dtype=torch.float64)

        refl_expect_f1 = float(torch.tensor(f1_theta_f1_list, dtype=torch.float64).mean().item())
        sq_expect_f1 = float(torch.tensor(f1_sq_list, dtype=torch.float64).mean().item())
        refl_vs_sq_err = abs(refl_expect_f1 - sq_expect_f1)

        f1_mean = float(f1_t.mean().item())
        cent_refl_expect = float(((f1_th_t - f1_mean) * (f1_t - f1_mean)).mean().item())

        diff_refl_expect = float(((f1_th_t - f2_th_t) * (f1_t - f2_t)).mean().item())
        sum_refl_expect = float(((f1_th_t + f2_th_t) * (f1_t + f2_t)).mean().item())

        os_cov_12 = float((f1_th_t * f2_t).mean().item() - f1_th_t.mean().item() * f2_t.mean().item())
        os_cov_21 = float((f2_th_t * f1_t).mean().item() - f2_th_t.mean().item() * f1_t.mean().item())
        os_cov_symm_err = abs(os_cov_12 - os_cov_21)

        cfg_ok = (
            max_involution_err < 1e-14
            and max_action_refl_err < 1e-13
            and max_w22_refl_err < 1e-13
            and refl_vs_sq_err < 1e-13
            and refl_expect_f1 >= 0.0
            and cent_refl_expect >= 0.0
            and diff_refl_expect >= 0.0
            and sum_refl_expect >= 0.0
            and os_cov_symm_err < 1e-14
        )
        all_reflection_checks_pass = all_reflection_checks_pass and cfg_ok

        run_summaries.append(
            {
                "L": L,
                "beta": beta,
                "max_involution_err": max_involution_err,
                "max_action_refl_err": max_action_refl_err,
                "max_w22_refl_err": max_w22_refl_err,
                "os_reflection_expect_f1": round(refl_expect_f1, 8),
                "centered_os_reflection_var_f1": round(cent_refl_expect, 10),
                "diff_os_reflection_expect": round(diff_refl_expect, 8),
                "sum_os_reflection_expect": round(sum_refl_expect, 8),
                "os_connected_cov_12": round(os_cov_12, 10),
                "os_connected_cov_symm_err": os_cov_symm_err,
                "verified": cfg_ok,
            }
        )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_reflection_checks_pass and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_426_native_su3_4d_os_time_reflection_and_fubini_slice_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "os_time_reflection_runs": run_summaries,
        "all_reflection_checks_pass": all_reflection_checks_pass,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_426()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 426 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
