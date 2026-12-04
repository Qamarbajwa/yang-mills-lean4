#!/usr/bin/env python3
"""
Probe 435: Grand Phase 7A-7D Native 4D SU(3) Temporal-Tree Gauge Fixing, Fubini Multi-Hit
           Conditional Variance Reduction & Multi-Slice Euclidean Transfer Contraction Quartet Audit
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 7D:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitFubiniTransferGrandQuartetCapstone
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
    measure_grand_phase7_tree_fubini_multi_slice_synthesis_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_435() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (4, 6.0), (6, 5.6)]
    quartet_runs: List[Dict[str, Any]] = []
    all_phase7d_verified = True

    for idx, (L, beta) in enumerate(configs):
        res = measure_grand_phase7_tree_fubini_multi_slice_synthesis_4d(
            L=L,
            beta=beta,
            n_hits=10,
            alpha_smear=0.18,
            n_smear=2,
            n_therm=8 if L == 4 else 6,
            n_meas=12 if L == 4 else 8,
            eps=0.22,
            seed=4350 + idx,
        )
        all_phase7d_verified = all_phase7d_verified and res["phase7d_quartet_verified"]
        quartet_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase7d_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_435_native_su3_4d_grand_phase7_gauge_orbit_fubini_transfer_quartet_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitFubiniTransferGrandQuartetCapstone",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "grand_phase7_quartet_runs": quartet_runs,
        "all_phase7d_verified": all_phase7d_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_435()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 435 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
