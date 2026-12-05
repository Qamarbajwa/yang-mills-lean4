"""
Probe 469 — Phase 14E (Quartet XI Grand Capstone):
Confining Space-Pressure Buckling Capacity, Self-Folded Core to 2D Spiral Wave Transformation,
2D Space-Pressure Mass Gap & Quartet XI Master Synthesis Audit on 4D SU(3) (CUDA).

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
    measure_phase14e_space_pressure_self_fold_2d_spiral_wave_and_quartet11_capstone_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "cpu"
    grid_points = [(6, 2.5), (6, 5.6), (8, 5.6), (8, 6.0), (8, 8.0)]
    runs = []
    for idx, (L, beta) in enumerate(grid_points):
        res = measure_phase14e_space_pressure_self_fold_2d_spiral_wave_and_quartet11_capstone_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            theta_core=0.85,
            n_therm=16,
            eps=0.24,
            seed=4690 + idx,
        )
        runs.append(res)
        sp = res["space_pressure_confining_balance"]
        sw = res["equatorial_2d_spiral_wave"]
        mg = res["space_pressure_2d_mass_gap_and_atlas"]
        print(
            f"[Probe 469] L={L} beta={beta:.1f} | P_space={sp['p_space_ambient']:.3f} "
            f"margin={sp['confining_margin_p_space_minus_p_flat']:.3f} | "
            f"fold_enh={sp['fold_ratio_enhancement']:.3f}x | "
            f"dPhi1={sw['m1_phase_winding_rad']:+.3f} dPhi2={sw['m2_phase_winding_rad']:+.3f} | "
            f"Delta2D={mg['delta_space_2d']:.3f} | rho={mg['rho_atlas_quartet11']:.3f} | "
            f"PASS={res['phase14e_verified']}"
        )

    all_pass = all(r["phase14e_verified"] for r in runs)
    payload = {
        "probe_id": "probe_469_native_su3_4d_phase14e_space_pressure_self_fold_2d_spiral_and_quartet11_capstone_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DSpacePressureSelfFoldBuckling2DSpiralWaveAndQuartetXICapstoneBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "gpu_name": device_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase14e_runs": runs,
        "all_phase14e_verified": all_pass,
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
        / "probe_469_native_su3_4d_phase14e_space_pressure_self_fold_2d_spiral_and_quartet11_capstone_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[{payload['status']}] Probe 469 receipt -> {out_path.name}")
    print(f"SHA-256: {sha256}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
