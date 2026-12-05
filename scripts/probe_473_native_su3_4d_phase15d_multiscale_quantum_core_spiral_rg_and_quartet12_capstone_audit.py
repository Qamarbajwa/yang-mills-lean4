"""
Probe 473 — Phase 15D (Quartet XII Grand Capstone):
Multi-Scale 2^4 Covariant Block-Spin Renormalization of the 5-Pillar Quantum Core,
Equilateral SU(3) Weyl Unit Floor (kappa_Weyl >= 1), Space-Pressure Nozzle Proportion
Invariance & Outward 2D Spiral Wave Audit on 4D SU(3) (CUDA).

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
    measure_phase15d_multiscale_quantum_core_spiral_rg_and_quartet12_capstone_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "cpu"
    grid_points = [(8, 2.5), (8, 5.6), (8, 6.0), (16, 6.0), (16, 8.0)]
    runs = []
    for idx, (L0, beta) in enumerate(grid_points):
        res = measure_phase15d_multiscale_quantum_core_spiral_rg_and_quartet12_capstone_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            alpha_block=0.35,
            theta_core=0.85,
            theta_z3=1.25,
            n_therm=12,
            eps=0.24,
            seed=4730 + idx,
        )
        runs.append(res)
        rows = res["rg_scale_rows"]
        osc_str = "->".join(f"{r['osc_schur']:.2f}" for r in rows)
        rho_str = "->".join(f"{r['rho_atlas']:.2f}" for r in rows)
        kmin_min = min(r["kappa_weyl_core_min"] for r in rows)
        noz_min = min(r["nozzle_ratio_p_perp_over_p_para"] for r in rows)
        leak_max = max(r["bianchi_toroidal_leakage_err"] for r in rows)
        print(
            f"[Probe 473] L0={L0:2d} beta={beta:.1f} | k_min={kmin_min:.4f} | "
            f"nozzle>={noz_min:.2f}x | osc:{osc_str} | rho:{rho_str} | "
            f"leak={leak_max:.2e} | PASS={res['phase15d_verified']}"
        )

    all_pass = all(r["phase15d_verified"] for r in runs)
    payload = {
        "probe_id": "probe_473_native_su3_4d_phase15d_multiscale_quantum_core_spiral_rg_and_quartet12_capstone_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DMultiScaleQuantumCoreSpiralRGCascadeAndQuartetXIICapstoneBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "gpu_name": device_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase15d_runs": runs,
        "all_phase15d_verified": all_pass,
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
        / "probe_473_native_su3_4d_phase15d_multiscale_quantum_core_spiral_rg_and_quartet12_capstone_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[{payload['status']}] Probe 473 receipt -> {out_path.name}")
    print(f"SHA-256: {sha256}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
