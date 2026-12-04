#!/usr/bin/env python3
"""
Probe 436: Native 4D SU(3) Osterwalder-Schrader Quantum-State Density Matrix rho_OS,
           Quantum Purity Tr(rho_OS^2), von Neumann Entropy S_vN, State Overlap Amplitudes Z_i^{(n)},
           Derived Bochner Jensen/Cauchy-Schwarz Slacks & Multi-Volume L in {4, 6, 8} (Up to 16,384 Links) Audit
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 8A:
  YangMillsBlueprint.PhysicalMechanism.Native4DCompactGroupPolymorphicBochnerJensenAndCauchySchwarzBridge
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
    measure_os_quantum_state_density_matrix_purity_entropy_and_l8_scaling_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_436() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # Includes L=8 (4,096 4D sites, 16,384 SU(3) link matrices = 147,456 complex128 entries)
    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 5.6)]
    quantum_state_runs: List[Dict[str, Any]] = []
    all_phase8a_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 10 if L == 4 else (8 if L == 6 else 5)
        n_meas = 12 if L == 4 else (10 if L == 6 else 6)
        res = measure_os_quantum_state_density_matrix_purity_entropy_and_l8_scaling_4d(
            L=L,
            beta=beta,
            alpha_smear=0.18,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4360 + idx,
        )
        all_phase8a_verified = all_phase8a_verified and res["quantum_state_verified"]
        quantum_state_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase8a_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_436_native_su3_4d_os_quantum_state_density_matrix_l8_scaling_and_psu3_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DCompactGroupPolymorphicBochnerJensenAndCauchySchwarzBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "os_quantum_state_l4_l6_l8_runs": quantum_state_runs,
        "all_phase8a_verified": all_phase8a_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_436()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 436 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
