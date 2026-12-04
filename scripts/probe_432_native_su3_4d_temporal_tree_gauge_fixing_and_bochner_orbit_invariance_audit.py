#!/usr/bin/env python3
"""
Probe 432: Native 4D SU(3) Temporal-Axial Spanning-Tree Gauge Fixing (U_0(t<L-1) -> I_3),
           Closing Slice Polyakov Holonomy Concentration & Gauge-Orbit Invariance of
           Bochner Expectations, Connected Covariances, Topological Density & Variational GEVP Audit
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 7A:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitBochnerInvarianceAndTemporalTreeFixingBridge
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
    measure_fundamental_and_adjoint_characters_4d,
    measure_planar_wilson_loops_4d,
    measure_plaquette_dual_topological_density_4d,
    measure_spatial_3loop_basis_time_slices_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_432() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (4, 6.0), (6, 5.6)]
    tree_runs: List[Dict[str, Any]] = []
    all_tree_gauge_checks_pass = True

    for idx, (L, beta) in enumerate(configs):
        torch.manual_seed(4320 + idx)
        u = cold_start_su3_4d(L, device)
        n_therm = 10 if L == 4 else 8
        n_meas = 12 if L == 4 else 8
        for _ in range(n_therm):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

        max_tree_id_err = 0.0
        max_closing_err = 0.0
        max_w22_drift = 0.0
        max_top_qsq_drift = 0.0
        max_adj_p8_drift = 0.0
        slices_unfixed_list, slices_fixed_list = [], []

        for _ in range(n_meas):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)
            u_fixed, _, diag = apply_temporal_axial_tree_gauge_fixing_4d(u)

            max_tree_id_err = max(max_tree_id_err, diag["max_tree_link_identity_err"])
            max_closing_err = max(max_closing_err, diag["max_closing_holonomy_err"])

            w_un = measure_planar_wilson_loops_4d(u, max_r=2, max_t=2)
            w_fx = measure_planar_wilson_loops_4d(u_fixed, max_r=2, max_t=2)
            max_w22_drift = max(max_w22_drift, abs(w_un[(2, 2)] - w_fx[(2, 2)]))

            _, qsq_un = measure_plaquette_dual_topological_density_4d(u)
            _, qsq_fx = measure_plaquette_dual_topological_density_4d(u_fixed)
            max_top_qsq_drift = max(max_top_qsq_drift, abs(qsq_un - qsq_fx))

            c_un = measure_fundamental_and_adjoint_characters_4d(u)
            c_fx = measure_fundamental_and_adjoint_characters_4d(u_fixed)
            max_adj_p8_drift = max(
                max_adj_p8_drift, abs(c_un["p8_adjoint_exact_mean"] - c_fx["p8_adjoint_exact_mean"])
            )

            slices_unfixed_list.append(measure_spatial_3loop_basis_time_slices_4d(u))
            slices_fixed_list.append(measure_spatial_3loop_basis_time_slices_4d(u_fixed))

        # Compare connected 3x3 covariance matrices C0 before and after temporal-tree gauge fixing
        s_un = torch.stack(slices_unfixed_list, dim=0)
        s_fx = torch.stack(slices_fixed_list, dim=0)
        d_un = s_un - s_un.mean(dim=(0, 1), keepdim=True)
        d_fx = s_fx - s_fx.mean(dim=(0, 1), keepdim=True)
        c0_un = torch.einsum("mti,mtj->ij", d_un, d_un) / (n_meas * L)
        c0_fx = torch.einsum("mti,mtj->ij", d_fx, d_fx) / (n_meas * L)
        max_cov_c0_drift = float(torch.max(torch.abs(c0_un - c0_fx)).item())

        run_ok = (
            max_tree_id_err < 1e-13
            and max_closing_err < 1e-13
            and max_w22_drift < 1e-13
            and max_top_qsq_drift < 1e-13
            and max_adj_p8_drift < 1e-13
            and max_cov_c0_drift < 1e-15
        )
        all_tree_gauge_checks_pass = all_tree_gauge_checks_pass and run_ok

        tree_runs.append(
            {
                "L": L,
                "beta": beta,
                "tree_temporal_links_fixed": (L - 1) * (L**3),
                "closing_holonomy_links": L**3,
                "max_tree_link_identity_err": max_tree_id_err,
                "max_closing_holonomy_err": max_closing_err,
                "max_w22_wilson_loop_drift": max_w22_drift,
                "max_topological_qsq_drift": max_top_qsq_drift,
                "max_adjoint_p8_drift": max_adj_p8_drift,
                "max_connected_cov_c0_drift": max_cov_c0_drift,
                "verified": run_ok,
            }
        )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_tree_gauge_checks_pass and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_432_native_su3_4d_temporal_tree_gauge_fixing_and_bochner_orbit_invariance_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitBochnerInvarianceAndTemporalTreeFixingBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "temporal_tree_gauge_fixing_runs": tree_runs,
        "all_tree_gauge_checks_pass": all_tree_gauge_checks_pass,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_432()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 432 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
