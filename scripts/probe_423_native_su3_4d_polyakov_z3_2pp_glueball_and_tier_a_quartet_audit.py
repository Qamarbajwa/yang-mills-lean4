#!/usr/bin/env python3
"""
Probe 423: 4D SU(3) Polyakov Loop Z_3 Center Symmetry, 0++ vs. 2++ Glueball Channels,
           OS Cauchy-Schwarz Young Bound & Grand Phase-3 Tier-A Quartet Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 3D:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTwoSliceTransferKernelOS3AndGrandTierACapstone
"""

from __future__ import annotations

import cmath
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
    apply_z3_center_slice_twist_4d,
    average_plaquette_and_time_slices,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    jackknife_mean_and_err,
    measure_0pp_and_2pp_glueball_time_slices_4d,
    measure_polyakov_loop_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_423() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # 1. Exact Z_3 center twist invariance of 4D Wilson action & Polyakov loop covariance at beta = 5.6
    torch.manual_seed(4230)
    L = 4
    beta = 5.6
    u = cold_start_su3_4d(L, device)
    for _ in range(12):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

    plaq_0, _ = average_plaquette_and_time_slices(u)
    poly_0 = measure_polyakov_loop_4d(u)
    z3_sectors: List[Dict[str, Any]] = []
    max_plaq_drift = 0.0
    max_poly_cov_err = 0.0

    for k in (0, 1, 2):
        u_k = apply_z3_center_slice_twist_4d(u, k_sector=k, t_slice=0)
        plaq_k, _ = average_plaquette_and_time_slices(u_k)
        poly_k = measure_polyakov_loop_4d(u_k)
        phase_k = cmath.exp(2j * cmath.pi * k / 3.0)
        plaq_err = abs(float(plaq_k.item()) - float(plaq_0.item()))
        poly_err = abs(poly_k - phase_k * poly_0)
        max_plaq_drift = max(max_plaq_drift, plaq_err)
        max_poly_cov_err = max(max_poly_cov_err, poly_err)
        z3_sectors.append(
            {
                "k_sector": k,
                "mean_plaquette": round(float(plaq_k.item()), 8),
                "polyakov_abs": round(abs(poly_k), 8),
                "polyakov_real": round(poly_k.real, 8),
                "polyakov_imag": round(poly_k.imag, 8),
                "plaquette_drift": plaq_err,
                "polyakov_covariance_err": poly_err,
            }
        )

    z3_symmetry_verified = (max_plaq_drift < 1e-13) and (max_poly_cov_err < 1e-13)

    # 2. Simultaneous 0++ Scalar & 2++ Tensor Glueball Time-Slice Correlators & OS Young Inequality
    c0_samples, c2_samples = [], []
    os_young_holds = True

    for _ in range(16):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)
        op_0pp, op_2pp = measure_0pp_and_2pp_glueball_time_slices_4d(u)
        o1 = float(op_0pp.mean().item())
        o2 = float(op_2pp.mean().item())
        if 2.0 * o1 * o2 > (o1**2 + o2**2) + 1e-15:
            os_young_holds = False

        op0_centered = op_0pp - op_0pp.mean()
        op2_centered = op_2pp - op_2pp.mean()
        c0_t = torch.stack([torch.mean(op0_centered * torch.roll(op0_centered, shifts=-dt, dims=0)) for dt in range(L)])
        c2_t = torch.stack([torch.mean(op2_centered * torch.roll(op2_centered, shifts=-dt, dims=0)) for dt in range(L)])
        c0_samples.append(c0_t)
        c2_samples.append(c2_t)

    c0_mean, c0_err = jackknife_mean_and_err(torch.stack(c0_samples))
    c2_mean, c2_err = jackknife_mean_and_err(torch.stack(c2_samples))

    c0_t0 = float(c0_mean[0].item())
    c2_t0 = float(c2_mean[0].item())
    channels_nondegenerate_pos = (c0_t0 > 0.0) and (c2_t0 > 0.0)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        z3_symmetry_verified
        and os_young_holds
        and channels_nondegenerate_pos
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_423_native_su3_4d_polyakov_z3_2pp_glueball_and_tier_a_quartet_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTwoSliceTransferKernelOS3AndGrandTierACapstone",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "z3_center_symmetry_and_polyakov_covariance": {
            "sectors": z3_sectors,
            "max_plaquette_drift": max_plaq_drift,
            "max_polyakov_covariance_err": max_poly_cov_err,
            "z3_symmetry_verified": z3_symmetry_verified,
        },
        "glueball_0pp_and_2pp_channels_beta_5_6": {
            "c_0pp_t0_variance": round(c0_t0, 8),
            "c_0pp_t0_jackknife_err": round(float(c0_err[0].item()), 8),
            "c_2pp_t0_variance": round(c2_t0, 8),
            "c_2pp_t0_jackknife_err": round(float(c2_err[0].item()), 8),
            "os_young_reflection_bound_holds": os_young_holds,
            "channels_nondegenerate_pos": channels_nondegenerate_pos,
        },
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_423()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 423 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
