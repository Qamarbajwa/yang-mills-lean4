#!/usr/bin/env python3
"""
Probe 464 (Phase 14A — Quartet XI, Part 1): Multi-Step Iterated 2^4 Block-Spin RG Flow
           (k = 0 -> 1 -> 2 -> 3) Comparing 4D Transverse Swendsen Blocking (alpha=0.35)
           vs. Pure 1D Line Decimation (alpha=0.0) on 4D SU(3)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 14A:
  YangMillsBlueprint.PhysicalMechanism.Native4DMultiStepIteratedBlockSpinRGRecurrenceAndWeierstrassChordalFlowBridge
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
    measure_phase14a_multistep_iterated_rg_weierstrass_chordal_flow_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_464() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(8, 2.5), (8, 5.6), (8, 8.0), (16, 6.0), (16, 8.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L0, beta) in enumerate(configs):
        n_therm = 12 if L0 == 8 else 8
        res = measure_phase14a_multistep_iterated_rg_weierstrass_chordal_flow_4d(
            L0=L0,
            beta=beta,
            alpha_swendsen=0.35,
            delta_cut=1.15,
            n_therm=n_therm,
            eps=0.22,
            seed=4640 + idx,
        )
        all_verified = all_verified and res["phase14a_verified"]
        aud = res["blocking_operator_audit"]
        print(
            f"[Probe 464] L0={L0:2d} beta={beta:.1f} | "
            f"unit_err={aud['su3_unitarity_err']:.2e} cov_err={aud['blocked_gauge_invariance_err']:.2e} | "
            f"PASS={res['phase14a_verified']}"
        )
        for label, flow in [("4D-Swendsen(0.35)", res["swendsen_4d_flow_alpha035"]), ("1D-Line(0.00)", res["line_1d_flow_alpha000"])]:
            summary = " -> ".join(
                f"k={s['rg_step_k']}(L={s['L_k']}: osc={s['osc_schur']:.2f}, R2={1-s['schur_var_ratio']:.3f}, fQ={s['f_quad']:.3f}, fL={s['f_large']:.3f}, rho={s['rho_atlas']:.3f})"
                for s in flow
            )
            print(f"    {label:17s}: {summary}")
        runs.append(res)

    # Verify Swendsen 4D blocking maintains higher f_quad (less IR roughening) than 1D line decimation at coarse weak-coupling scales
    swendsen_beats_1d_at_weak = bool(
        runs[2]["swendsen_4d_flow_alpha035"][-1]["f_quad"] > runs[2]["line_1d_flow_alpha000"][-1]["f_quad"]
        and runs[4]["swendsen_4d_flow_alpha035"][-1]["f_quad"] > runs[4]["line_1d_flow_alpha000"][-1]["f_quad"]
    )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(
        all_verified and swendsen_beats_1d_at_weak and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_464_native_su3_4d_phase14a_multistep_iterated_rg_weierstrass_chordal_flow_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DMultiStepIteratedBlockSpinRGRecurrenceAndWeierstrassChordalFlowBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase14a_runs": runs,
        "swendsen_beats_1d_at_weak": swendsen_beats_1d_at_weak,
        "all_phase14a_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_464()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 464 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
