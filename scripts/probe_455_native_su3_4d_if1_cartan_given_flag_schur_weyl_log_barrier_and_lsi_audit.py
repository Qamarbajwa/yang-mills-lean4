#!/usr/bin/env python3
"""
Probe 455 (Phase 12A — IF YM-1 Deep Dive): Cartan-Given-Flag Normalized Schur Stiffness,
           Weyl Vandermonde Log-Barrier Repulsion (-d^2/dtheta^2 ln |Delta(theta)|^2 >= 3/4),
           3:1 Casimir-Weighted Flag-to-Cartan Stiffness & Bakry-Emery Log-Sobolev Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 12A:
  YangMillsBlueprint.PhysicalMechanism.Native4DCartanGivenFlagSchurWeylLogBarrierAndBakryEmeryIF1Bridge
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
    measure_if1_cartan_given_flag_schur_weyl_log_barrier_and_lsi_stiffness_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_455() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 5 if L <= 6 else 4
        n_meas = 5 if L <= 6 else 4
        res = measure_if1_cartan_given_flag_schur_weyl_log_barrier_and_lsi_stiffness_4d(
            L=L,
            beta=beta,
            tau_lsi=0.25,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4550 + idx,
        )
        all_verified = all_verified and res["phase12a_if1_lsi_verified"]
        wb = res["weyl_vandermonde_log_barrier_repulsion"]
        sc = res["normalized_cartan_given_flag_schur_split"]
        lsi = res["casimir_3to1_and_log_sobolev_stiffness"]
        print(
            f"[Probe 455] L={L} beta={beta:.1f} | "
            f"min_kW={wb['min_kappa_weyl']:.4f} p50={wb['median_p50_kappa_weyl']:.2f} mean={wb['mean_kappa_weyl']:.2f} | "
            f"emp6D/2D={lsi['empirical_mc_flag_to_cartan_ratio']:.4f}x | "
            f"R2={sc['admittance_ratio_t2_given_m6']:.4f} Schur={sc['schur_blocking_ratio_t2_given_m6']:.4f} | "
            f"frob_err={sc['frobenius_orthogonality_err']:.2e} | "
            f"PASS={res['phase12a_if1_lsi_verified']}"
        )
        runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(all_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_455_native_su3_4d_if1_cartan_given_flag_schur_weyl_log_barrier_and_lsi_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DCartanGivenFlagSchurWeylLogBarrierAndBakryEmeryIF1Bridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase12a_if1_runs": runs,
        "all_phase12a_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_455()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 455 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
