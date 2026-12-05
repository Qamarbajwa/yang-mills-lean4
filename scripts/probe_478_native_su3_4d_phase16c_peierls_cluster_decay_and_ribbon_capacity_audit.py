"""
Probe 478 — Phase 16C (Quartet XIII, Part 3):
Multi-Plaquette Peierls Exponential Cluster Suppression (k=1,2,3), Cluster-Tightened
Two-Chart Crossover Neck Enhancement (rho_k2 > rho_k1 > 0.64) & Flux-Ribbon Core-Fission
Capacity Threshold across L in {8, 12, 16} on 4D SU(3) (CUDA).

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT / "src") not in sys.path:
    sys.path.insert(0, str(ROOT / "src"))

import torch
from ymmg.su3_lattice_4d import (
    measure_phase16c_peierls_cluster_decay_and_ribbon_capacity_threshold_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "cpu"
    grid_points = [(8, 5.6), (8, 6.0), (12, 5.6), (12, 6.0), (16, 6.0), (16, 6.4)]
    runs = []
    for idx, (L, beta) in enumerate(grid_points):
        res = measure_phase16c_peierls_cluster_decay_and_ribbon_capacity_threshold_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            r_core_phys=2.0,
            theta_core=0.85,
            theta_z3=1.25,
            n_therm=9,
            eps=0.20,
            seed=4780 + idx,
        )
        runs.append(res)
        pc = res["peierls_cluster_decay"]
        cn = res["cluster_tightened_crossover_neck"]
        fr = res["flux_ribbon_core_fission"]
        print(
            f"[Probe 478] L={L:2d} beta={beta:.1f} | r_an={pc['r_analytic']:.3f} "
            f"P(1,2,3)=({pc['p_emp_k1']:.4f},{pc['p_emp_k2']:.5f},{pc['p_emp_k3']:.6f}) "
            f"gamma={pc['gamma_peierls_decay_rate']:.2f} | "
            f"rho: {cn['rho_atlas_k1']:.4f}->{cn['rho_atlas_k2']:.4f} | "
            f"R_crit={fr['r_crit_fission']:.2f} dE_fis={fr['delta_e_fission_release']:.2f} | "
            f"PASS={res['phase16c_verified']}"
        )

    all_pass = all(r["phase16c_verified"] for r in runs)
    payload = {
        "probe_id": "probe_478_native_su3_4d_phase16c_peierls_cluster_decay_and_ribbon_capacity_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DPeierlsExponentialClusterDecayAndFluxRibbonCapacityThresholdBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "gpu_name": device_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase16c_runs": runs,
        "all_phase16c_verified": all_pass,
        "tier2_flags": {
            "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
            "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
            "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
        },
        "status": "PASS" if all_pass else "FAIL",
    }
    raw_bytes = json.dumps(payload, indent=2, sort_keys=False).encode("utf-8")
    sha256 = hashlib.sha256(raw_bytes).hexdigest()
    payload["sha256_receipt"] = sha256

    out_path = (
        Path(__file__).resolve().parent
        / "probe_478_native_su3_4d_phase16c_peierls_cluster_decay_and_ribbon_capacity_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[{payload['status']}] Probe 478 receipt -> {out_path.name}")
    print(f"SHA-256: {sha256}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
