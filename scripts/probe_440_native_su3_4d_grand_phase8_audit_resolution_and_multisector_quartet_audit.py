"""
Probe 440: Grand Phase 8A-8D Audit-Resolution, Concrete Projector Shift-Invariance,
Multi-Slice Connected Cauchy-Schwarz & Multi-Sector Schur-Complement Quartet Audit
across L in {4, 6, 8} on NVIDIA RTX A2000 CUDA.

Author: Qamar Munawer
Paired Lean 4 Module:
  YangMillsBlueprint.PhysicalMechanism.Native4DAuditResolutionQuantumStateAndMultiSectorGrandQuartetCapstone
"""

from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

import torch

REPO_ROOT = Path(__file__).resolve().parent.parent
if str(REPO_ROOT / "src") not in sys.path:
    sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (
    measure_grand_phase8_audit_resolution_and_schur_complement_synthesis_4d,
)


def main() -> None:
    t0 = time.time()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"

    configs = [
        (4, 2.5, 6, 12, 4401),
        (4, 5.6, 6, 12, 4402),
        (6, 5.6, 4, 8, 4403),
        (8, 5.6, 3, 6, 4404),
    ]
    runs: List[Dict[str, Any]] = []
    for L, beta, n_therm, n_meas, seed in configs:
        runs.append(
            measure_grand_phase8_audit_resolution_and_schur_complement_synthesis_4d(
                L=L,
                beta=beta,
                shift_c=1.75,
                alpha_smear=0.18,
                n_smear=2,
                n_therm=n_therm,
                n_meas=n_meas,
                n_sep=2,
                seed=seed,
            )
        )

    all_verified = all(r["phase8d_quartet_verified"] for r in runs)
    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status = "PASS" if (all_verified and not any(tier2_flags.values())) else "FAIL"

    payload: Dict[str, Any] = {
        "probe_id": "probe_440_native_su3_4d_grand_phase8_audit_resolution_and_multisector_quartet_audit",
        "author": "Qamar Munawer",
        "paired_lean_module": "YangMillsBlueprint.PhysicalMechanism.Native4DAuditResolutionQuantumStateAndMultiSectorGrandQuartetCapstone",
        "device": gpu_name,
        "elapsed_sec": round(time.time() - t0, 3),
        "runs": runs,
        "all_runs_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": status,
    }

    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_receipt"] = hashlib.sha256(canonical).hexdigest()

    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(f"[Probe 440] Status: {status} | Device: {gpu_name} | Elapsed: {payload['elapsed_sec']}s")
    for r in runs:
        print(
            f"  L={r['L']}, beta={r['beta']}: inv_err={r['link_involution_err']:.2e}, "
            f"C_err={r['charge_conj_action_err']:.2e}, "
            f"shift_err={r['projector_shift_invariance_err']:.2e}, "
            f"det2={r['gram_det_2x2']:.3e}, schur={r['schur_cond_var_f1_given_f2']:.3e} <= {r['var_f1']:.3e}, "
            f"R2<R3<R5={r['rank_traces_2_3_5']}"
        )
    print(f"  SHA-256: {payload['sha256_receipt']}")

    if status != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
