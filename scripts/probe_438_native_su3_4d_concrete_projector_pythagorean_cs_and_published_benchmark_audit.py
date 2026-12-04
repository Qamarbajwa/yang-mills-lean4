#!/usr/bin/env python3
"""
Probe 438: Native 4D SU(3) Concrete Vacuum-Orthogonal Quantum-State Projector P_{Omega^perp}
           Idempotence, Exact Pythagorean State Decomposition, Derived Connected Cauchy-Schwarz
           Inequality & Track 2 Published SU(3) Lattice Benchmark Audit (L in {4, 6, 8})
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 8B:
  YangMillsBlueprint.PhysicalMechanism.Native4DConcreteVacuumProjectorPythagoreanAndConnectedCauchySchwarzBridge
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
    measure_projector_pythagorean_connected_cs_and_published_su3_benchmark_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_438() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 5.6), (6, 5.6), (6, 5.8), (6, 6.0), (8, 5.6)]
    benchmark_runs: List[Dict[str, Any]] = []
    all_phase8b_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 10 if L == 4 else (8 if L == 6 else 5)
        n_meas = 12 if L == 4 else (10 if L == 6 else 6)
        res = measure_projector_pythagorean_connected_cs_and_published_su3_benchmark_4d(
            L=L,
            beta=beta,
            alpha_smear=0.18,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4380 + idx,
        )
        all_phase8b_verified = all_phase8b_verified and res["phase8b_verified"]
        benchmark_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase8b_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_438_native_su3_4d_concrete_projector_pythagorean_cs_and_published_benchmark_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DConcreteVacuumProjectorPythagoreanAndConnectedCauchySchwarzBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "projector_and_published_benchmark_runs": benchmark_runs,
        "all_phase8b_verified": all_phase8b_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_438()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 438 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
