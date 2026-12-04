#!/usr/bin/env python3
"""
Probe 467 (Phase 14C — Quartet XI, Part 3): Exact Haar-Involution Unitary Staple-Reflection
           Overrelaxation, Crossover Hysteresis Collapse & Hot/Cold Neck Convergence Audit on 4D SU(3)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 14C:
  YangMillsBlueprint.PhysicalMechanism.Native4DHaarInvolutionOverrelaxationAndCrossoverHysteresisCollapseBridge
"""

from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path
from typing import Any, Dict

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    measure_phase14c_haar_involution_overrelaxation_hysteresis_collapse_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_467() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    res = measure_phase14c_haar_involution_overrelaxation_hysteresis_collapse_4d(
        L=6,
        beta_list=(5.6, 5.8, 6.0),
        n_therm=90,
        n_meas=10,
        eps=0.32,
        n_or=2,
        alpha_smear=0.20,
        n_smear=2,
        delta_cut=1.15,
        seed=4670,
    )
    aud = res["involution_audit"]
    print(
        f"[Probe 467 Audit] involution_err={aud['involution_err']:.2e} | "
        f"su3_unitarity_err={aud['su3_unitarity_err']:.2e}"
    )
    for r in res["crossover_hysteresis_rows"]:
        print(
            f"[Probe 467] beta={r['beta']:.1f} | "
            f"PureHyst={r['pure_metro_hysteresis_gap']:.5f} -> HybridOR_Hyst={r['hybrid_or_hysteresis_gap']:.5f} "
            f"({r['hysteresis_reduction_factor']:.2f}x) | "
            f"MidPlaq={r['hybrid_or_midpoint_plaq']:.5f} | "
            f"rho_neck={r['rho_atlas_midpoint']:.4f} (spread={r['rho_atlas_branch_spread']:.4f})"
        )

    # Verify published beta=5.6 midpoint benchmark (0.5245 within 1.5%) and beta=6.0 (0.5937 within 1.0%)
    r56 = res["crossover_hysteresis_rows"][0]
    r60 = res["crossover_hysteresis_rows"][2]
    b56_rel_pct = 100.0 * abs(r56["hybrid_or_midpoint_plaq"] - 0.5245) / 0.5245
    b60_rel_pct = 100.0 * abs(r60["hybrid_or_midpoint_plaq"] - 0.5937) / 0.5937
    published_match_pass = bool(b56_rel_pct <= 1.5 and b60_rel_pct <= 1.0)
    print(
        f"[Probe 467 Published Match] beta=5.6 rel_diff={b56_rel_pct:.3f}% (vs 0.5245) | "
        f"beta=6.0 rel_diff={b60_rel_pct:.3f}% (vs 0.5937) | PASS={published_match_pass}"
    )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(
        res["phase14c_verified"] and published_match_pass and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_467_native_su3_4d_phase14c_overrelaxation_hysteresis_collapse_and_neck_convergence_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DHaarInvolutionOverrelaxationAndCrossoverHysteresisCollapseBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase14c_result": res,
        "published_benchmark_match": {
            "beta_5p6_published": 0.5245,
            "beta_5p6_midpoint": r56["hybrid_or_midpoint_plaq"],
            "beta_5p6_rel_diff_pct": round(b56_rel_pct, 4),
            "beta_6p0_published": 0.5937,
            "beta_6p0_midpoint": r60["hybrid_or_midpoint_plaq"],
            "beta_6p0_rel_diff_pct": round(b60_rel_pct, 4),
            "published_match_pass": published_match_pass,
        },
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_467()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 467 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
