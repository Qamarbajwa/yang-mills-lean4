#!/usr/bin/env python3
"""
Probe 433: Native 4D SU(3) Fubini Single-Link Conditional Haar Expectation,
           Parisi-Petronzio-Rapuano Multi-Hit Variance Reduction & Temporal-Tree Gauge Invariance Audit
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 7B:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonFubiniSingleLinkConditionalVarianceReductionBridge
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
    apply_temporal_axial_tree_gauge_fixing_4d,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    compute_staple_for_direction,
    measure_parisi_multi_hit_link_conditional_variance_reduction_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_433() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (4, 6.0), (6, 5.6)]
    multi_hit_runs: List[Dict[str, Any]] = []
    all_parisi_checks_pass = True

    for idx, (L, beta) in enumerate(configs):
        torch.manual_seed(4330 + idx)
        u = cold_start_su3_4d(L, device)
        n_therm = 10 if L == 4 else 8
        for _ in range(n_therm):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

        res = measure_parisi_multi_hit_link_conditional_variance_reduction_4d(
            u, beta=beta, n_hits=10, eps=0.22, seed=4340 + idx
        )

        # Verify exact temporal-tree gauge invariance of single-link staple trace Re Tr(U_0 V_0)
        u_fixed, _, _ = apply_temporal_axial_tree_gauge_fixing_4d(u)
        v0_un = compute_staple_for_direction(u, 0)
        v0_fx = compute_staple_for_direction(u_fixed, 0)
        tr_un = torch.diagonal(u[..., 0, :, :] @ v0_un, dim1=-2, dim2=-1).real.sum(dim=-1) / 18.0
        tr_fx = torch.diagonal(u_fixed[..., 0, :, :] @ v0_fx, dim1=-2, dim2=-1).real.sum(dim=-1) / 18.0
        max_tree_staple_trace_err = float(torch.max(torch.abs(tr_un - tr_fx)).item())

        res["max_temporal_tree_staple_trace_err"] = max_tree_staple_trace_err
        run_ok = res["parisi_reduction_verified"] and (max_tree_staple_trace_err < 1e-13)
        res["verified"] = run_ok
        all_parisi_checks_pass = all_parisi_checks_pass and run_ok
        multi_hit_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_parisi_checks_pass and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_433_native_su3_4d_fubini_single_link_multi_hit_variance_reduction_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonFubiniSingleLinkConditionalVarianceReductionBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "parisi_multi_hit_fubini_runs": multi_hit_runs,
        "all_parisi_checks_pass": all_parisi_checks_pass,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_433()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 433 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
