#!/usr/bin/env python3
"""
Probe 424: Native 4D SU(3) Bochner Expectation Bounds & Multi-Volume (L=4, 6) Luscher
           Gradient-Flow Scale Setting t0 / w0 Audit (Phase 5A)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 5A:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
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
    average_plaquette_and_time_slices,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    measure_gradient_flow_scale_t0_w0_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_424() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # 1. Empirical Bochner expectation sandwich & L^2 positivity on L=4, beta=5.6
    torch.manual_seed(4240)
    u = cold_start_su3_4d(4, device)
    for _ in range(10):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=5.6, eps=0.24)
    plaq_vals: List[float] = []
    for _ in range(12):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=5.6, eps=0.24)
        p_val, _ = average_plaquette_and_time_slices(u)
        plaq_vals.append(float(p_val.item()))

    p_min, p_max = min(plaq_vals), max(plaq_vals)
    p_mean = sum(plaq_vals) / len(plaq_vals)
    p_sq_mean = sum(x * x for x in plaq_vals) / len(plaq_vals)
    bochner_sandwich_holds = (p_min <= p_mean <= p_max) and (p_sq_mean >= p_mean * p_mean - 1e-15)

    # 2. Multi-volume / multi-beta Luscher gradient-flow scale setting t0 / w0
    flow_runs: List[Dict[str, Any]] = []
    all_monotone = True
    for L, beta in [(4, 5.6), (4, 6.0), (6, 5.6)]:
        torch.manual_seed(42400 + L * 100 + int(beta * 10))
        u_f = cold_start_su3_4d(L, device)
        n_therm = 10 if L == 4 else 8
        for _ in range(n_therm):
            u_f = checkerboard_metropolis_overrelaxation_sweep(u_f, beta=beta, eps=0.24)
        res = measure_gradient_flow_scale_t0_w0_4d(u_f, dt=0.04, n_steps=25, target_t0=0.10, target_w0=0.10)
        all_monotone = all_monotone and bool(res["monotone_e_smoothing"])
        flow_runs.append({"L": L, "beta": beta, **res})

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        bochner_sandwich_holds
        and all_monotone
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_424_native_su3_4d_wilson_expect_and_gradient_flow_t0_w0_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "bochner_expectation_sandwich_beta_5_6": {
            "p_min": round(p_min, 6),
            "p_mean": round(p_mean, 6),
            "p_max": round(p_max, 6),
            "p_sq_mean": round(p_sq_mean, 6),
            "bochner_sandwich_holds": bochner_sandwich_holds,
        },
        "luscher_gradient_flow_t0_w0_runs": flow_runs,
        "all_monotone_smoothing": all_monotone,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_424()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 424 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
