#!/usr/bin/env python3
"""
Probe 430: Native 4D SU(3) Fundamental (3) vs. Adjoint (8) Representation Characters,
           Z_3 Center-Blindness of Adjoint Polyakov Loops & Casimir Scaling Ratio (C_A/C_F -> 9/4) Audit
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 6C:
  YangMillsBlueprint.PhysicalMechanism.Native4DWilsonAdjointCharacterCasimirAndWeylClassFunctionBridge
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
    apply_euclidean_time_reflection_4d,
    apply_z3_center_slice_twist_4d,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    luscher_gradient_flow_step_4d,
    measure_fundamental_and_adjoint_characters_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_430() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # 1. Multi-beta & Multi-volume Fundamental (3) vs. Adjoint (8) Character Audit
    configs = [(4, 1.5), (4, 4.0), (4, 5.6), (4, 6.0), (6, 5.6)]
    character_runs: List[Dict[str, Any]] = []
    all_character_checks_pass = True

    for idx, (L, beta) in enumerate(configs):
        torch.manual_seed(4300 + idx)
        u = cold_start_su3_4d(L, device)
        n_therm = 10 if L == 4 else 8
        for _ in range(n_therm):
            u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

        c_res = measure_fundamental_and_adjoint_characters_4d(u)

        # Check Z_3 center-twist invariance of adjoint Polyakov character (Phase 6C Theorem 3)
        u_z1 = apply_z3_center_slice_twist_4d(u, k_sector=1, t_slice=0)
        u_z2 = apply_z3_center_slice_twist_4d(u, k_sector=2, t_slice=0)
        c_z1 = measure_fundamental_and_adjoint_characters_4d(u_z1)
        c_z2 = measure_fundamental_and_adjoint_characters_4d(u_z2)
        max_z3_adj_poly_drift = max(
            abs(c_res["polyakov_chi8_exact_mean"] - c_z1["polyakov_chi8_exact_mean"]),
            abs(c_res["polyakov_chi8_exact_mean"] - c_z2["polyakov_chi8_exact_mean"]),
        )

        # Check Euclidean time-reflection invariance of adjoint character
        u_th = apply_euclidean_time_reflection_4d(u)
        c_th = measure_fundamental_and_adjoint_characters_4d(u_th)
        theta_chi8_err = abs(c_res["chi8_real_mean"] - c_th["chi8_real_mean"])

        run_ok = (
            c_res["chi8_bounds_hold"]
            and c_res["conservation_identity_err"] < 1e-14
            and c_res["linear_over_quadratic_dominance_slack"] >= 0.0
            and max_z3_adj_poly_drift < 1e-13
            and theta_chi8_err < 1e-13
        )
        all_character_checks_pass = all_character_checks_pass and run_ok

        character_runs.append(
            {
                "L": L,
                "beta": beta,
                "p3_fundamental_mean": round(c_res["p3_fundamental_mean"], 6),
                "p8_adjoint_exact_mean": round(c_res["p8_adjoint_exact_mean"], 6),
                "chi8_real_mean": round(c_res["chi8_real_mean"], 6),
                "defect8_real_mean": round(c_res["defect8_real_mean"], 6),
                "conservation_identity_err": c_res["conservation_identity_err"],
                "dominance_slack": round(c_res["linear_over_quadratic_dominance_slack"], 6),
                "casimir_defect_ratio": round(c_res["casimir_defect_ratio_1mP8_over_1mP3"], 6),
                "polyakov_chi8_exact_mean": round(c_res["polyakov_chi8_exact_mean"], 6),
                "max_z3_adj_polyakov_drift": max_z3_adj_poly_drift,
                "theta_chi8_reflection_err": theta_chi8_err,
                "verified": run_ok,
            }
        )

    # 2. Casimir Ratio (1 - P_8) / (1 - P_3) -> C_A / C_F = 9/4 = 2.25 convergence along Luscher flow
    torch.manual_seed(4309)
    u_flow = cold_start_su3_4d(4, device)
    for _ in range(10):
        u_flow = checkerboard_metropolis_overrelaxation_sweep(u_flow, beta=5.6, eps=0.22)

    c_init = measure_fundamental_and_adjoint_characters_4d(u_flow)
    ratio_init = c_init["casimir_defect_ratio_1mP8_over_1mP3"]
    for _ in range(12):
        u_flow, _ = luscher_gradient_flow_step_4d(u_flow, dt=0.03)
    c_final = measure_fundamental_and_adjoint_characters_4d(u_flow)
    ratio_final = c_final["casimir_defect_ratio_1mP8_over_1mP3"]

    # As gradient flow smooths U_p toward I_3, (1 - P_8)/(1 - P_3) moves strictly closer to C_A/C_F = 2.25
    target_casimir_9_4 = 2.25
    casimir_flow_convergence_holds = abs(ratio_final - target_casimir_9_4) < abs(
        ratio_init - target_casimir_9_4
    )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        all_character_checks_pass
        and casimir_flow_convergence_holds
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_430_native_su3_4d_fundamental_vs_adjoint_casimir_scaling_and_weyl_character_audit",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWilsonAdjointCharacterCasimirAndWeylClassFunctionBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "fundamental_vs_adjoint_character_runs": character_runs,
        "all_character_checks_pass": all_character_checks_pass,
        "casimir_ratio_gradient_flow_convergence": {
            "target_ca_over_cf_9_4": target_casimir_9_4,
            "ratio_before_flow": round(ratio_init, 6),
            "ratio_after_12_flow_steps": round(ratio_final, 6),
            "casimir_flow_convergence_holds": casimir_flow_convergence_holds,
        },
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_430()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 430 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
