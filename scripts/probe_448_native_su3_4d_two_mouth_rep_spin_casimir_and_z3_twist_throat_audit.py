#!/usr/bin/env python3
"""
Probe 448 (Phase 10B): Native 4D SU(3) Two-Mouth Representation-Spin Casimir 9/4 Scaling
           (Fundamental 3 vs. Adjoint 8), Z_3 Center-Vortex Twist Sensitivity vs. Adjoint
           Blindness & Joint Two-Representation Source-to-Throat Schur Conservation Audit
Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 10B:
  YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthRepresentationSpinCasimirAndCenterTwistBridge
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
    measure_two_mouth_representation_spin_casimir_and_z3_twist_throat_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_448() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5, 2), (4, 5.6, 2), (6, 5.6, 2), (6, 5.6, 3), (8, 6.0, 3)]
    rep_spin_runs: List[Dict[str, Any]] = []
    all_phase10b_verified = True

    for idx, (L, beta, r_sep) in enumerate(configs):
        n_therm = 8 if L == 4 else (6 if L == 6 else 4)
        n_meas = 10 if L == 4 else (8 if L == 6 else 6)
        res = measure_two_mouth_representation_spin_casimir_and_z3_twist_throat_4d(
            L=L,
            beta=beta,
            R_sep=r_sep,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4480 + idx,
        )
        all_phase10b_verified = (
            all_phase10b_verified and res["phase10b_rep_spin_verified"]
        )
        rep_spin_runs.append(res)
        z3 = res["z3_center_vortex_twist_response"]
        print(
            f"[L={L}, beta={beta:.1f}, R={r_sep}] "
            f"Casimir_ratio={res['empirical_adjoint_over_fund_defect_ratio']:.4f} (<=2.25) | "
            f"Z3_3_shift={z3['fundamental_3_z3_twist_max_shift']:.4f} | "
            f"Z3_8_err={z3['adjoint_8_z3_twist_invariance_err']:.2e} | "
            f"Z3_8_thr_err={z3['adjoint_8_throat_profile_z3_err']:.2e} | "
            f"PASS={res['phase10b_rep_spin_verified']}"
        )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase10b_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_448_native_su3_4d_two_mouth_rep_spin_casimir_and_z3_twist_throat_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthRepresentationSpinCasimirAndCenterTwistBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "two_mouth_rep_spin_casimir_and_z3_runs": rep_spin_runs,
        "all_phase10b_verified": all_phase10b_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_448()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 448 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
