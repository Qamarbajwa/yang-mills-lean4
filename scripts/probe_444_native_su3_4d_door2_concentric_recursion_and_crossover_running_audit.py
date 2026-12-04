#!/usr/bin/env python3
"""
Probe 444 (Phase 9B / Door 2): Native 4D SU(3) Concentric r subset R Annulus Schur Ratio
           Conservation (R^2 + Schur = 1), Crossover Window Running Effective Coupling
           (beta in {5.4, 5.6, 5.8, 6.0}, L = 8 -> 4 -> 2) & Positive Gap Proxy Audit.

Author: Qamar Munawer
Paired Lean 4 Module:
  YangMillsBlueprint.PhysicalMechanism.Native4DConcentricAnnulusRecursionCrossoverRunningAndDoor2Bridge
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
    measure_door2_concentric_annulus_recursion_and_crossover_running_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_444() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    crossover_betas = [5.4, 5.6, 5.8, 6.0]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, beta in enumerate(crossover_betas):
        res = measure_door2_concentric_annulus_recursion_and_crossover_running_4d(
            L=8,
            beta=beta,
            alpha_block=0.50,
            n_therm=5,
            n_meas=6,
            eps=0.22,
            seed=4440 + idx,
        )
        all_verified = all_verified and res["phase9b_door2_verified"]
        runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status = "PASS" if (all_verified and not any(tier2_flags.values())) else "FAIL"
    payload: Dict[str, Any] = {
        "probe_id": "probe_444_native_su3_4d_door2_concentric_recursion_and_crossover_running_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DConcentricAnnulusRecursionCrossoverRunningAndDoor2Bridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "crossover_running_runs": runs,
        "all_phase9b_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": status,
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_444()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 444 Door 2 -> {out_path} ({receipt['elapsed_seconds']}s)")
    for r in receipt["crossover_running_runs"]:
        sf = r["block_spin_crossover_running"]
        betas = " -> ".join(f"L={s['L_scale']}:{s['beta_eff_mf']}" for s in sf)
        print(
            f"  beta={r['beta_bare']}: R2={r['r2_annulus_explained_fraction']}, "
            f"Schur={r['schur_residual_ratio_inner_r']} (err={r['r2_plus_schur_conservation_err']:.2e}), "
            f"beta_eff({betas}), gap_proxy={r['a_m_eff_crossover_gap_proxy']}, "
            f"polar_g_err={r['max_polar_block_spin_gauge_err']:.2e}"
        )
    print(f"  SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
