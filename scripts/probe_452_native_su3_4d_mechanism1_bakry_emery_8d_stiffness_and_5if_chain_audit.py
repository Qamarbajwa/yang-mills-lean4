#!/usr/bin/env python3
"""
Probe 452 (Phase 11C): Mechanism 1 (Euclidean Langevin / Bakry-Emery Dissipative Semigroup on
           8D SU(3) = t^2 + m^6), Cartan-Given-Flag Schur Stiffness, Free-Lapse Schwinger
           Resolvent & 5-Link IF-Chain (IF 1 - IF 5) Tier-1A Audit
Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 11C:
  YangMillsBlueprint.PhysicalMechanism.Native4DEuclideanLangevinBakryEmeryAndFiveIFChainBridge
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
    measure_mechanism1_bakry_emery_8d_cartan_flag_stiffness_and_5if_chain_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_452() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0)]
    runs: List[Dict[str, Any]] = []
    all_phase11c_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 6 if L <= 6 else 4
        n_meas = 6 if L <= 6 else 4
        res = measure_mechanism1_bakry_emery_8d_cartan_flag_stiffness_and_5if_chain_4d(
            L=L,
            beta=beta,
            m0_resolvent=0.35,
            tau_dissipative=0.30,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4520 + idx,
        )
        all_phase11c_verified = (
            all_phase11c_verified and res["phase11c_mechanism1_and_5if_verified"]
        )
        runs.append(res)
        if1 = res["if1_8d_bakry_emery_cartan_flag_stiffness"]
        if3 = res["if3_euclidean_dissipative_and_free_lapse_resolvent"]
        if5 = res["if5_non_triviality_and_casimir_9_4"]
        print(
            f"[L={L}, beta={beta:.1f}] BE_gamma2={if1['bakry_emery_gamma2_flag_per_dir']:.4f} | "
            f"alg6D/2D={if1['exact_algebraic_casimir_ratio']:.4f}x | "
            f"emp6D/2D={if1['empirical_mc_flag_to_cartan_ratio']:.4f}x | "
            f"R2={if1['r2_cartan_given_flag']:.4f} | Schur={if1['schur_blocking_ratio_cartan_given_flag']:.4f} | "
            f"frob_err={if1['frobenius_orthogonality_err']:.2e} | "
            f"PASS={res['phase11c_mechanism1_and_5if_verified']}"
        )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase11c_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_452_native_su3_4d_mechanism1_bakry_emery_8d_stiffness_and_5if_chain_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DEuclideanLangevinBakryEmeryAndFiveIFChainBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "mechanism1_bakry_emery_and_5if_runs": runs,
        "all_phase11c_verified": all_phase11c_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_452()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 452 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
