#!/usr/bin/env python3
"""
Probe 445 (Phase 9C / Door 3): Native 4D SU(3) Spatial-Only Flow Theta-Commutation
           (OS3 Reflection Positivity Preservation without Temporal Leakage),
           Continuum SO(3) Isotropy Collapse across beta in {5.6, 5.8, 6.0} &
           Projective Scale-Step Cauchy Shrinkage Audit.

Author: Qamar Munawer
Paired Lean 4 Module:
  YangMillsBlueprint.PhysicalMechanism.Native4DSpatialFlowOS3CommutationAndProjectiveDoor3Bridge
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
    measure_door3_spatial_flow_os3_preservation_and_continuum_isotropy_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_445() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(6, 5.6), (6, 5.8), (6, 6.0), (8, 6.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        res = measure_door3_spatial_flow_os3_preservation_and_continuum_isotropy_4d(
            L=L,
            beta=beta,
            alpha_smear=0.22,
            n_flow_steps=4,
            n_therm=5 if L == 6 else 4,
            n_meas=6 if L == 6 else 5,
            eps=0.22,
            seed=4450 + idx,
        )
        all_verified = all_verified and res["phase9c_door3_verified"]
        runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status = "PASS" if (all_verified and not any(tier2_flags.values())) else "FAIL"

    payload: Dict[str, Any] = {
        "probe_id": "probe_445_native_su3_4d_door3_spatial_flow_os3_and_continuum_isotropy_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DSpatialFlowOS3CommutationAndProjectiveDoor3Bridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "continuum_scaling_runs": runs,
        "all_phase9c_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": status,
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_445()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 445 Door 3 -> {out_path} ({receipt['elapsed_seconds']}s)")
    for r in receipt["continuum_scaling_runs"]:
        a0, af = r["so3_anisotropy_by_flow_step"][0], r["so3_anisotropy_by_flow_step"][-1]
        d0, df = r["projective_scale_step_defects"][0], r["projective_scale_step_defects"][-1]
        print(
            f"  L={r['L']}, beta={r['beta']}: Theta_comm_err={r['max_spatial_flow_theta_commutation_err']:.2e}, "
            f"OS3_refl_err={r['os3_flowed_time_reflection_duality_err']:.2e}, "
            f"SO3_aniso={a0:.5f}->{af:.5f} ({100.0*(1.0 - r['so3_anisotropy_reduction_ratio']):.1f}% erased), "
            f"Proj_step={d0:.5f}->{df:.5f}"
        )
    print(f"  SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
