#!/usr/bin/env python3
"""
Probe 466 (Phase 14B — Quartet XI, Part 2): Analytic Chart I ∩ Chart II Overlap Window &
           Fine Crossover-Neck Volume Scan across L in {4, 6, 8, 12} and beta in [5.2, 6.4]
           using the repaired exact Haar-symmetric matrix_exp Metropolis updater on 4D SU(3)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 14B:
  YangMillsBlueprint.PhysicalMechanism.Native4DChartOverlapCriterionAndCrossoverNeckVolumeStabilityBridge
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
    measure_phase14b_chart_overlap_and_crossover_neck_volume_scan_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_466() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    beta_grid = (5.2, 5.4, 5.6, 5.7, 5.8, 6.0, 6.4)
    volumes = [4, 6, 8, 12]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, L in enumerate(volumes):
        n_therm = 16 if L <= 6 else (12 if L == 8 else 8)
        n_meas = 4 if L <= 8 else 2
        res = measure_phase14b_chart_overlap_and_crossover_neck_volume_scan_4d(
            L=L,
            beta_grid=beta_grid,
            delta_cut=1.15,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.24,
            seed=4660 + idx,
        )
        all_verified = all_verified and res["phase14b_verified"]
        print(
            f"[Probe 466] L={L:2d} | "
            f"beta_Bal_min={res['beta_balaban_min']:.1f} beta_Dob_max={res['beta_dobrushin_max']:.1f} | "
            f"overlap={res['delta_beta_overlap']:.2f} (mid={res['beta_overlap_midpoint']}) | "
            f"rho_neck={res['rho_neck']:.4f} @ beta={res['beta_neck']:.1f} | PASS={res['phase14b_verified']}"
        )
        runs.append(res)

    rho_necks = [r["rho_neck"] for r in runs]
    overlaps = [r["delta_beta_overlap"] for r in runs]
    max_neck_drift_L6_to_L12 = max(abs(rho_necks[i] - rho_necks[1]) for i in range(1, len(rho_necks)))
    volume_stability_pass = bool(
        all(rn > 0.0 for rn in rho_necks)
        and all(ov > 0.0 for ov in overlaps)
        and max_neck_drift_L6_to_L12 < rho_necks[1]
    )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(
        all_verified and volume_stability_pass and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_466_native_su3_4d_phase14b_chart_overlap_and_crossover_neck_volume_scan_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DChartOverlapCriterionAndCrossoverNeckVolumeStabilityBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "uses_exact_haar_matrix_exp_metropolis": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "volumes": volumes,
        "beta_grid": list(beta_grid),
        "phase14b_volume_runs": runs,
        "rho_neck_by_volume": rho_necks,
        "delta_beta_overlap_by_volume": overlaps,
        "max_neck_drift_L6_to_L12": round(max_neck_drift_L6_to_L12, 6),
        "volume_stability_pass": volume_stability_pass,
        "all_phase14b_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_466()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 466 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
