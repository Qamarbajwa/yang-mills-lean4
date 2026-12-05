"""
Probe 470 — Phase 15A (Quartet XII Kickoff):
Confining Space-Pressure Buckling Capacity, 2:1 Vertical-to-Equatorial Space-Pressure Nozzle,
Self-Folded Core to Outward 2D Spiral Wave (m=2) + Vertical Wobble (m=1) & 2D Space-Pressure
Mass Gap Audit on 4D SU(3) (CUDA).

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
    measure_phase15a_space_pressure_self_fold_and_outward_2d_spiral_wave_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "cpu"
    grid_points = [(6, 2.5), (6, 5.6), (8, 5.6), (8, 6.0), (8, 8.0)]
    runs = []
    for idx, (L, beta) in enumerate(grid_points):
        res = measure_phase15a_space_pressure_self_fold_and_outward_2d_spiral_wave_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            theta_core=0.85,
            n_therm=16,
            eps=0.24,
            seed=4700 + idx,
        )
        runs.append(res)
        sp = res["space_pressure_nozzle_and_buckling"]
        sw = res["outward_2d_spiral_and_wobble"]
        mg = res["space_pressure_2d_mass_gap_and_atlas"]
        print(
            f"[Probe 470] L={L} beta={beta:.1f} | nozzle={sp['space_pressure_nozzle_excess']:.3f} "
            f"({sp['vertical_to_equatorial_pressure_ratio']:.2f}x) | E_fold={sp['e_fold_reserve']:.3f} | "
            f"|C1|={sw['c1_wobble_amp']:.4f} |C2|={sw['c2_spiral_amp']:.4f} "
            f"dPhi2={sw['delta_phi_spiral_m2_rad']:.3f} | Delta2D={mg['delta_2d_space']:.3f} | "
            f"rho={mg['rho_atlas']:.3f} | PASS={res['phase15a_verified']}"
        )

    all_pass = all(r["phase15a_verified"] for r in runs)
    payload = {
        "probe_id": "probe_470_native_su3_4d_phase15a_space_pressure_self_fold_and_outward_2d_spiral_wave_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DSpacePressureSelfFoldBucklingAndOutward2DSpiralWaveBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "gpu_name": device_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase15a_runs": runs,
        "all_phase15a_verified": all_pass,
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
        / "probe_470_native_su3_4d_phase15a_space_pressure_self_fold_and_outward_2d_spiral_wave_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[{payload['status']}] Probe 470 receipt -> {out_path.name}")
    print(f"SHA-256: {sha256}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
