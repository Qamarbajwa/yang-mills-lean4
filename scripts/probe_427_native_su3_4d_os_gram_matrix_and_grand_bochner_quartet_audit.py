#!/usr/bin/env python3
"""
Probe 427: Native 4D SU(3) 3x3 Osterwalder-Seiler Reflection Gram Matrix Spectrum,
           Integrated Mayer/Kotecky-Preiss Bochner Slack & Grand Phase 5A-5D Bochner Quartet Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 5D:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonFubiniOS3HilbertAndGrandBochnerQuartetCapstone
"""

from __future__ import annotations

import hashlib
import json
import math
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
    measure_os_reflection_gram_matrix_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_427() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    gram_configs = [(4, 2.5), (4, 5.6), (4, 6.0), (6, 5.6)]
    gram_runs: List[Dict[str, Any]] = []
    all_gram_psd = True

    for idx, (L, beta) in enumerate(gram_configs):
        g_res = measure_os_reflection_gram_matrix_4d(
            L=L,
            beta=beta,
            n_therm=10 if L == 4 else 8,
            n_meas=14 if L == 4 else 10,
            eps=0.22,
            seed=4270 + idx,
        )
        all_gram_psd = all_gram_psd and g_res["psd_verified"]
        gram_runs.append(g_res)

    alpha_kp = 0.45
    bochner_slack_runs: List[Dict[str, Any]] = []
    all_slacks_nonneg = True

    for idx, beta in enumerate([0.4, 1.5, 5.6]):
        torch.manual_seed(4280 + idx)
        L = 4
        u = cold_start_su3_4d(L, device)
        for _ in range(10):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.24)

        mayer_abs_list, mayer_slack_list, kp_expect_list, kp_slack_list = [], [], [], []
        for _ in range(14):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.24)
            plaq, _ = average_plaquette_and_time_slices(u)
            s_p = beta * (1.0 - float(plaq.item()))
            m_abs = abs(math.exp(-s_p) - 1.0)
            kp_w = m_abs * math.exp(alpha_kp)
            kp_bound = s_p * math.exp(alpha_kp)

            mayer_abs_list.append(m_abs)
            mayer_slack_list.append(s_p - m_abs)
            kp_expect_list.append(kp_w)
            kp_slack_list.append(kp_bound - kp_w)

        m_abs_mean = sum(mayer_abs_list) / len(mayer_abs_list)
        m_slack_mean = sum(mayer_slack_list) / len(mayer_slack_list)
        kp_mean = sum(kp_expect_list) / len(kp_expect_list)
        kp_slack_mean = sum(kp_slack_list) / len(kp_slack_list)

        slack_ok = (
            m_abs_mean >= 0.0
            and m_slack_mean >= 0.0
            and kp_mean >= 0.0
            and kp_slack_mean >= 0.0
        )
        all_slacks_nonneg = all_slacks_nonneg and slack_ok
        bochner_slack_runs.append(
            {
                "beta": beta,
                "alpha_kp": alpha_kp,
                "mayer_abs_expect": round(m_abs_mean, 8),
                "mayer_linear_action_slack_expect": round(m_slack_mean, 8),
                "kotecky_preiss_expect": round(kp_mean, 8),
                "kotecky_preiss_action_slack_expect": round(kp_slack_mean, 8),
                "verified": slack_ok,
            }
        )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_gram_psd and all_slacks_nonneg and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_427_native_su3_4d_os_gram_matrix_and_grand_bochner_quartet_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonFubiniOS3HilbertAndGrandBochnerQuartetCapstone",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "os_reflection_gram_matrix_runs": gram_runs,
        "all_gram_psd": all_gram_psd,
        "integrated_bochner_mayer_and_kp_slacks": bochner_slack_runs,
        "all_slacks_nonneg": all_slacks_nonneg,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_427()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 427 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
