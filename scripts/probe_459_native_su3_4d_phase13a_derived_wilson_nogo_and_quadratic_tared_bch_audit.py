#!/usr/bin/env python3
"""
Probe 459 (Phase 13A — Quartet X Kickoff): Parameter-Free Derived Wilson Oscillation No-Go vs.
           Quadratic Small-Field Gaussian Tare & Non-Gaussian BCH Remainder Scaling Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 13A:
  YangMillsBlueprint.PhysicalMechanism.Native4DDerivedWilsonOscillationNoGoAndQuadraticTaredBCHRemainderBridge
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
    measure_phase13a_derived_wilson_nogo_and_quadratic_tared_bch_remainder_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_459() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0), (8, 8.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 12 if L <= 6 else 10
        n_meas = 6 if L <= 6 else 4
        res = measure_phase13a_derived_wilson_nogo_and_quadratic_tared_bch_remainder_4d(
            L=L,
            beta=beta,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4590 + idx,
        )
        all_verified = all_verified and res["phase13a_verified"]
        q = res["quadratic_gaussian_tare_vs_bch_remainder"]
        print(
            f"[Probe 459] L={L} beta={beta:.1f} | "
            f"osc_raw={q['osc_raw_block_p90_minus_p10']:.4f} | "
            f"osc_BCH={q['osc_bch_block_p90_minus_p10']:.4f} | "
            f"BCH/raw={q['bch_over_raw_osc_ratio']:.4f} | "
            f"recon_err={q['tare_reconstruction_err']:.2e} | "
            f"PASS={res['phase13a_verified']}"
        )
        runs.append(res)

    # Check contraction of BCH/raw ratio from strong coupling (beta=2.5) to weak coupling (beta=8.0)
    r_25 = runs[0]["quadratic_gaussian_tare_vs_bch_remainder"]["bch_over_raw_osc_ratio"]
    r_56 = runs[1]["quadratic_gaussian_tare_vs_bch_remainder"]["bch_over_raw_osc_ratio"]
    r_60 = runs[3]["quadratic_gaussian_tare_vs_bch_remainder"]["bch_over_raw_osc_ratio"]
    r_80 = runs[4]["quadratic_gaussian_tare_vs_bch_remainder"]["bch_over_raw_osc_ratio"]
    monotone_weak_contraction = bool(r_25 > r_56 > r_80 and r_60 > r_80)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(all_verified and monotone_weak_contraction and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_459_native_su3_4d_phase13a_derived_wilson_nogo_and_quadratic_tared_bch_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DDerivedWilsonOscillationNoGoAndQuadraticTaredBCHRemainderBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase13a_runs": runs,
        "bch_over_raw_contraction_2p5_to_8p0": [r_25, r_56, r_60, r_80],
        "monotone_weak_contraction": monotone_weak_contraction,
        "all_phase13a_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_459()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 459 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
