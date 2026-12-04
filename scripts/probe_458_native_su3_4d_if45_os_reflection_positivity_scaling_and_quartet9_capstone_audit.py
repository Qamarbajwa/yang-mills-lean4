#!/usr/bin/env python3
"""
Probe 458 (Phase 12D — Quartet IX Master Capstone, IF YM-4 & IF YM-5):
           Live-Coupled 5-Link IF YM-1..5 Chain, Osterwalder-Schrader Reflection Positivity
           (M_ts^OS PSD), Dimensionless Mass-to-String-Tension Ratio R_IF5 & Exact 2-Loop
           Asymptotic Scaling Cancellation Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 12D:
  YangMillsBlueprint.PhysicalMechanism.Native4DOSReflectionPositivityContinuumScalingAndQuartetIXCapstoneIF45Bridge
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
    measure_if45_os_reflection_positivity_scaling_ratio_and_quartet9_capstone_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_458() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 8 if L <= 6 else 6
        n_meas = 6 if L <= 6 else 4
        res = measure_if45_os_reflection_positivity_scaling_ratio_and_quartet9_capstone_4d(
            L=L,
            beta=beta,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4580 + idx,
        )
        all_verified = all_verified and res["phase12d_quartet9_capstone_verified"]
        ch = res["coupled_if1_to_if3_chain"]
        if4 = res["if4_os_reflection_positivity"]
        if5 = res["if5_dimensionless_scaling_and_2loop_cancellation"]
        print(
            f"[Probe 458] L={L} beta={beta:.1f} | "
            f"rho2={ch['if2_rho_holley_stroock']:.3f} dm3={ch['if3_delta_m_envelope']:.3f} | "
            f"OS_lmin={if4['os_gram_lambda_min']:.2e} | "
            f"sigma={if5['sigma_lat_eff']:.4f} R_IF5={if5['dimensionless_ratio_r_if5']:.3f} | "
            f"scale_err={if5['scale_invariance_cancellation_err']:.2e} | "
            f"PASS={res['phase12d_quartet9_capstone_verified']}"
        )
        runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(all_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_458_native_su3_4d_if45_os_reflection_positivity_scaling_and_quartet9_capstone_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DOSReflectionPositivityContinuumScalingAndQuartetIXCapstoneIF45Bridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase12d_quartet9_runs": runs,
        "all_phase12d_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_458()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 458 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
