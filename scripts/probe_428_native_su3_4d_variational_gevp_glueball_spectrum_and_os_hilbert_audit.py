#!/usr/bin/env python3
"""
Probe 428: Native 4D SU(3) 3-Loop Variational GEVP Correlator Matrix C_{ij}(0), C_{ij}(1),
           Vacuum-Orthogonal (Omega^perp) Centered Gram Positivity & Rayleigh Transfer Contraction Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 6A:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonVariationalGEVPOSHilbertAndVacuumOrthogonalBridge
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
    measure_variational_gevp_correlator_matrix_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_428() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (4, 6.0), (6, 5.6)]
    gevp_runs: List[Dict[str, Any]] = []
    all_gevp_verified = True

    for idx, (L, beta) in enumerate(configs):
        res = measure_variational_gevp_correlator_matrix_4d(
            L=L,
            beta=beta,
            n_therm=10 if L == 4 else 8,
            n_meas=14 if L == 4 else 10,
            eps=0.22,
            seed=4280 + idx,
        )
        all_gevp_verified = all_gevp_verified and res["c0_psd_and_contraction_verified"]
        gevp_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_gevp_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_428_native_su3_4d_variational_gevp_glueball_spectrum_and_os_hilbert_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonVariationalGEVPOSHilbertAndVacuumOrthogonalBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "variational_gevp_runs": gevp_runs,
        "all_gevp_verified": all_gevp_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_428()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 428 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
