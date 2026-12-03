#!/usr/bin/env python3
"""
Probe 422: Multi-Volume (L=4, 6) 4D SU(3) Planar Wilson Loops W(R,T), Empirical Creutz Ratio
           chi(1,1) & Kotecky-Preiss Polymer Damping Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 3C:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonKoteckyPreissPolymerAndOSReflectionBridge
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
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    jackknife_mean_and_err,
    measure_planar_wilson_loops_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_422() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # 1. Multi-volume (L=4 and L=6) 4D SU(3) planar Wilson loop W(R,T) & Creutz ratio chi(1,1) at beta = 5.6
    beta_crossover = 5.6
    volume_runs: List[Dict[str, Any]] = []
    all_area_ordering_holds = True

    for L in (4, 6):
        torch.manual_seed(4220 + L)
        u = cold_start_su3_4d(L, device)
        n_therm = 12 if L == 4 else 10
        n_meas = 12 if L == 4 else 8
        for _ in range(n_therm):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta_crossover, eps=0.22)

        w11_list, w12_list, w22_list = [], [], []
        for _ in range(n_meas):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta_crossover, eps=0.22)
            loops = measure_planar_wilson_loops_4d(u, max_r=2, max_t=2)
            w11_list.append(loops[(1, 1)])
            w12_list.append(0.5 * (loops[(1, 2)] + loops[(2, 1)]))
            w22_list.append(loops[(2, 2)])

        w11_m, w11_e = jackknife_mean_and_err(torch.tensor(w11_list, dtype=torch.float64))
        w12_m, w12_e = jackknife_mean_and_err(torch.tensor(w12_list, dtype=torch.float64))
        w22_m, w22_e = jackknife_mean_and_err(torch.tensor(w22_list, dtype=torch.float64))

        w11_val = float(w11_m.item())
        w12_val = float(w12_m.item())
        w22_val = float(w22_m.item())

        ordering_ok = 0.0 < w22_val < w12_val < w11_val < 1.0
        all_area_ordering_holds = all_area_ordering_holds and ordering_ok
        creutz_11 = -math.log((w22_val * w11_val) / (w12_val * w12_val))

        volume_runs.append(
            {
                "L": L,
                "sites_4d": L**4,
                "links_4d": 4 * (L**4),
                "beta": beta_crossover,
                "W_1x1_mean": round(w11_val, 6),
                "W_1x1_jackknife_err": round(float(w11_e.item()), 6),
                "W_1x2_mean": round(w12_val, 6),
                "W_1x2_jackknife_err": round(float(w12_e.item()), 6),
                "W_2x2_mean": round(w22_val, 6),
                "W_2x2_jackknife_err": round(float(w22_e.item()), 6),
                "creutz_chi_11": round(creutz_11, 6),
                "area_ordering_holds": ordering_ok,
            }
        )

    # 2. Strong-coupling Kotecky-Preiss polymer damping check on L=4 Monte Carlo at beta = 0.25, alpha = 0.50
    beta_kp = 0.25
    alpha_kp = 0.50
    torch.manual_seed(4229)
    u_kp = cold_start_su3_4d(4, device)
    for _ in range(10):
        u_kp = checkerboard_metropolis_overrelaxation_sweep(u_kp, beta=beta_kp, eps=0.30)
    loops_kp = measure_planar_wilson_loops_4d(u_kp, max_r=1, max_t=1)
    p_kp = loops_kp[(1, 1)]
    s_plaq_kp = beta_kp * (1.0 - p_kp)
    mayer_abs_kp = abs(math.exp(-s_plaq_kp) - 1.0)
    kp_weight = mayer_abs_kp * math.exp(alpha_kp)
    kp_action_bound = s_plaq_kp * math.exp(alpha_kp)
    kp_damping_holds = (kp_weight <= kp_action_bound + 1e-15) and (kp_action_bound <= alpha_kp)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        all_area_ordering_holds
        and kp_damping_holds
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_422_native_su3_4d_wilson_loops_creutz_and_multi_volume_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonKoteckyPreissPolymerAndOSReflectionBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "multi_volume_wilson_loops_and_creutz": volume_runs,
        "all_area_ordering_holds": all_area_ordering_holds,
        "kotecky_preiss_strong_coupling_check": {
            "beta_kp": beta_kp,
            "alpha_kp": alpha_kp,
            "mean_plaquette": round(p_kp, 6),
            "s_plaq_mean": round(s_plaq_kp, 6),
            "kp_weight_mayer_exp_alpha": round(kp_weight, 6),
            "kp_action_upper_bound": round(kp_action_bound, 6),
            "kp_damping_holds": kp_damping_holds,
        },
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_422()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 422 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
