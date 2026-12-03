#!/usr/bin/env python3
"""
Probe 421: Native 4D SU(3) Lattice Monte Carlo Correlator, Strong-Coupling Mayer Bound &
           Luscher Gradient-Flow Audit (Directly Importing src/ymmg/su3_lattice_4d.py)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Paired with Phase 3B:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTruncatedCorrelatorAndStrongCouplingPlaquetteMayerBound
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
    luscher_gradient_flow_step_4d,
    measure_su3_correlator_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_421() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # 1. Multi-beta 4D SU(3) Monte Carlo sweep (L=4) across strong-to-crossover couplings
    betas = [1.0, 2.5, 5.6, 6.0]
    mc_results: List[Dict[str, Any]] = []
    plaquettes: List[float] = []
    all_mayer_bounds_hold = True

    for idx, beta in enumerate(betas):
        res = measure_su3_correlator_4d(
            L=4, beta=beta, n_therm=12, n_meas=16, n_skip=2, eps=0.22, seed=421 + idx
        )
        plaquettes.append(res.mean_plaquette)
        s_plaq = beta * (1.0 - res.mean_plaquette)
        mayer_val = math.exp(-s_plaq) - 1.0
        bound_ok = (-1.0 < mayer_val <= 0.0) and (abs(mayer_val) <= s_plaq + 1e-15)
        all_mayer_bounds_hold = all_mayer_bounds_hold and bound_ok
        mc_results.append(
            {
                "beta": beta,
                "mean_plaquette": round(res.mean_plaquette, 6),
                "plaquette_jackknife_err": round(res.plaquette_jackknife_err, 6),
                "s_plaq_mean": round(s_plaq, 6),
                "mayer_activity_mean": round(mayer_val, 6),
                "linear_mayer_bound_holds": bound_ok,
                "c_t0_variance": round(res.c_t_mean[0], 8),
                "c_t1_correlator": round(res.c_t_mean[1], 8),
                "m_eff_t0_t1": round(res.m_eff_t0_t1, 6),
            }
        )

    plaquette_monotone_with_beta = all(
        plaquettes[i] < plaquettes[i + 1] for i in range(len(plaquettes) - 1)
    )

    # 2. 4D SU(3) Luscher Gradient Flow smoothing trajectory at beta = 5.6
    torch.manual_seed(4210)
    u_flow = cold_start_su3_4d(4, device)
    for _ in range(12):
        u_flow = checkerboard_metropolis_overrelaxation_sweep(u_flow, beta=5.6, eps=0.22)

    p_init, _ = average_plaquette_and_time_slices(u_flow)
    e_trajectory = [2.0 * (1.0 - float(p_init.item()))]
    t2_e_trajectory = [0.0]
    dt = 0.02
    for step in range(1, 11):
        u_flow, e_val = luscher_gradient_flow_step_4d(u_flow, dt=dt)
        t_flow = step * dt
        e_trajectory.append(e_val)
        t2_e_trajectory.append((t_flow**2) * e_val)

    gradient_flow_monotone_smoothing = all(
        e_trajectory[i + 1] < e_trajectory[i] for i in range(len(e_trajectory) - 1)
    )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        all_mayer_bounds_hold
        and plaquette_monotone_with_beta
        and gradient_flow_monotone_smoothing
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_421_native_su3_4d_correlator_and_gradient_flow_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTruncatedCorrelatorAndStrongCouplingPlaquetteMayerBound",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "multi_beta_su3_4d_monte_carlo": mc_results,
        "plaquette_monotone_with_beta": plaquette_monotone_with_beta,
        "all_mayer_bounds_hold": all_mayer_bounds_hold,
        "luscher_gradient_flow_beta_5_6": {
            "dt": dt,
            "steps": 10,
            "e_initial": round(e_trajectory[0], 6),
            "e_final": round(e_trajectory[-1], 6),
            "t2_e_final": round(t2_e_trajectory[-1], 6),
            "gradient_flow_monotone_smoothing": gradient_flow_monotone_smoothing,
        },
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_421()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 421 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
