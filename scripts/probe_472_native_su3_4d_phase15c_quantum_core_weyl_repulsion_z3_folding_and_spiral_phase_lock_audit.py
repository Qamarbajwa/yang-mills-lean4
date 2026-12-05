"""
Probe 472 — Phase 15C (Quartet XII, Part 3):
Quantum Core Weyl Zero-Point Repulsion Floor (>= 0.75), Quantized Z3 Center-Phase
Self-Folding & Quantum-to-2D Spiral Phase-Locking Audit on 4D SU(3) (CUDA).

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
    measure_phase15c_quantum_core_weyl_repulsion_z3_folding_and_spiral_phase_lock_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "cpu"
    grid_points = [(6, 2.5), (6, 5.6), (8, 5.6), (8, 6.0), (8, 8.0)]
    runs = []
    for idx, (L, beta) in enumerate(grid_points):
        res = measure_phase15c_quantum_core_weyl_repulsion_z3_folding_and_spiral_phase_lock_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            theta_core=0.85,
            theta_z3=1.25,
            n_therm=16,
            eps=0.24,
            seed=4720 + idx,
        )
        runs.append(res)
        qw = res["quantum_core_weyl_uncrushability"]
        z3 = res["quantized_z3_center_folding"]
        pl = res["quantum_to_2d_spiral_phase_lock"]
        print(
            f"[Probe 472] L={L} beta={beta:.1f} | k_min={qw['kappa_weyl_core_min']:.4f} "
            f"k_p50={qw['kappa_weyl_core_p50']:.3f} P_q={qw['p_quantum_core']:.3f} | "
            f"f_Z3={z3['f_z3_fold_core']:.3f} ({z3['z3_core_to_disk_fold_ratio']:.2f}x) | "
            f"C_lock={pl['c_lock_plv_m2']:.3f} | Delta2D={pl['delta_space_2d']:.3f} | "
            f"R_bal/R_c={pl['r_balance_over_r_core']:.3f} | PASS={res['phase15c_verified']}"
        )

    all_pass = all(r["phase15c_verified"] for r in runs)
    payload = {
        "probe_id": "probe_472_native_su3_4d_phase15c_quantum_core_weyl_repulsion_z3_folding_and_spiral_phase_lock_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DQuantumCoreWeylRepulsionZ3CenterFoldingAndSpiralPhaseLockBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "gpu_name": device_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase15c_runs": runs,
        "all_phase15c_verified": all_pass,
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
        / "probe_472_native_su3_4d_phase15c_quantum_core_weyl_repulsion_z3_folding_and_spiral_phase_lock_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[{payload['status']}] Probe 472 receipt -> {out_path.name}")
    print(f"SHA-256: {sha256}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
