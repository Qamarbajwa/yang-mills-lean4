#!/usr/bin/env python3
"""
Probe 429: Native 4D SU(3) Spatial APE/Stout Geodesic Link Smearing (Theta-Commuting),
           Smeared 3-Loop Variational GEVP Overlap & Hyperbolic Poincare Geodesic Flow Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 6B:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGeodesicSmearingAndDobrushinConditionalOscillationBridge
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
    apply_euclidean_time_reflection_4d,
    apply_spatial_ape_geodesic_smearing_4d,
    average_plaquette_and_time_slices,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    measure_spatial_3loop_basis_time_slices_4d,
    measure_su3_geodesic_and_hyperbolic_flow_trajectory_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_429() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6)]
    smearing_runs: List[Dict[str, Any]] = []
    all_smearing_verified = True

    for idx, (L, beta) in enumerate(configs):
        torch.manual_seed(4290 + idx)
        u = cold_start_su3_4d(L, device)
        n_therm = 10 if L == 4 else 8
        n_meas = 12 if L == 4 else 8
        for _ in range(n_therm):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

        max_theta_comm_err = 0.0
        unsm_p_list, sm_p_list = [], []
        mayer_unsm_list, mayer_sm_list = [], []
        sm_slices_list: List[torch.Tensor] = []

        for _ in range(n_meas):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)
            u_sm = apply_spatial_ape_geodesic_smearing_4d(u, alpha_smear=0.18, n_steps=2)

            u_th_sm = apply_spatial_ape_geodesic_smearing_4d(
                apply_euclidean_time_reflection_4d(u), alpha_smear=0.18, n_steps=2
            )
            u_sm_th = apply_euclidean_time_reflection_4d(u_sm)
            comm_err = float(torch.max(torch.abs(u_th_sm - u_sm_th)).item())
            max_theta_comm_err = max(max_theta_comm_err, comm_err)

            _, s_unsm = average_plaquette_and_time_slices(u)
            _, s_sm = average_plaquette_and_time_slices(u_sm)
            p_unsm = float(s_unsm.mean().item())
            p_sm = float(s_sm.mean().item())
            unsm_p_list.append(p_unsm)
            sm_p_list.append(p_sm)

            act_unsm = beta * (1.0 - p_unsm)
            act_sm = beta * (1.0 - p_sm)
            mayer_unsm_list.append(abs(math.exp(-act_unsm) - 1.0))
            mayer_sm_list.append(abs(math.exp(-act_sm) - 1.0))

            sm_slices_list.append(measure_spatial_3loop_basis_time_slices_4d(u_sm))

        all_sm = torch.stack(sm_slices_list, dim=0)
        delta_sm = all_sm - all_sm.mean(dim=(0, 1), keepdim=True)
        c0_sm = torch.einsum("mti,mtj->ij", delta_sm, delta_sm) / (n_meas * L)
        eigs_c0_sm = torch.linalg.eigvalsh(0.5 * (c0_sm + c0_sm.T))
        min_eig_c0_sm = float(torch.min(eigs_c0_sm).item())

        mean_p_unsm = sum(unsm_p_list) / len(unsm_p_list)
        mean_p_sm = sum(sm_p_list) / len(sm_p_list)
        mean_mayer_unsm = sum(mayer_unsm_list) / len(mayer_unsm_list)
        mean_mayer_sm = sum(mayer_sm_list) / len(mayer_sm_list)

        run_ok = (
            max_theta_comm_err < 1e-13
            and mean_p_sm > mean_p_unsm
            and mean_mayer_sm < mean_mayer_unsm
            and min_eig_c0_sm >= -1e-14
        )
        all_smearing_verified = all_smearing_verified and run_ok

        smearing_runs.append(
            {
                "L": L,
                "beta": beta,
                "max_theta_commutativity_err": max_theta_comm_err,
                "spatial_plaquette_unsmeared": round(mean_p_unsm, 6),
                "spatial_plaquette_smeared": round(mean_p_sm, 6),
                "mayer_abs_unsmeared": round(mean_mayer_unsm, 6),
                "mayer_abs_smeared": round(mean_mayer_sm, 6),
                "smeared_c0_min_eig": min_eig_c0_sm,
                "smeared_c0_trace": round(float(torch.trace(c0_sm).item()), 8),
                "verified": run_ok,
            }
        )

    torch.manual_seed(4299)
    u_geo = cold_start_su3_4d(6, device)
    for _ in range(8):
        u_geo = checkerboard_metropolis_overrelaxation_sweep(u_geo, beta=5.6, eps=0.22)
    geo_traj = measure_su3_geodesic_and_hyperbolic_flow_trajectory_4d(u_geo, dt=0.025, n_steps=12)
    geo_ok = (
        geo_traj["chordal_monotone_contraction"]
        and geo_traj["hyperbolic_inward_rg_drift_monotone"]
        and geo_traj["geodesic_arc_strictly_increasing"]
    )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_smearing_verified and geo_ok and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_429_native_su3_4d_spatial_smearing_gevp_and_hyperbolic_geodesic_flow_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGeodesicSmearingAndDobrushinConditionalOscillationBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "spatial_ape_smearing_and_gevp_runs": smearing_runs,
        "all_smearing_verified": all_smearing_verified,
        "su3_geodesic_and_hyperbolic_poincare_flow": geo_traj,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_429()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 429 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
