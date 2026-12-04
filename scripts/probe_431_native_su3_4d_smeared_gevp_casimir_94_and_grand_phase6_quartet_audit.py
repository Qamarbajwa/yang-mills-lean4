#!/usr/bin/env python3
"""
Probe 431: Native 4D SU(3) Joint Smeared Fundamental+Adjoint 3-Channel Variational GEVP,
           Casimir 9/4 Defect Envelope Slack, Bhanot-Creutz Mixed-Action Geodesic Drop &
           Grand Phase 6A-6D Tier-A Quartet Capstone Audit
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 6D:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferHilbertGEVPAndWeylCharacterGrandQuartetCapstone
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
    measure_joint_smeared_fund_adjoint_gevp_and_casimir_94_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_431() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (4, 6.0), (6, 5.6)]
    quartet_runs: List[Dict[str, Any]] = []
    all_phase6d_verified = True

    for idx, (L, beta) in enumerate(configs):
        res = measure_joint_smeared_fund_adjoint_gevp_and_casimir_94_4d(
            L=L,
            beta=beta,
            alpha_smear=0.18,
            n_smear=2,
            n_therm=10 if L == 4 else 8,
            n_meas=14 if L == 4 else 10,
            eps=0.22,
            seed=4310 + idx,
        )
        all_phase6d_verified = all_phase6d_verified and res["phase6d_verified"]
        quartet_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase6d_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_431_native_su3_4d_smeared_gevp_casimir_94_and_grand_phase6_quartet_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferHilbertGEVPAndWeylCharacterGrandQuartetCapstone",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "joint_smeared_fund_adjoint_gevp_and_casimir_runs": quartet_runs,
        "all_phase6d_verified": all_phase6d_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_431()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 431 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
