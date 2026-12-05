"""
Probe 477 — Phase 16B (Quartet XIII, Part 2):
Two-Core 2D Equatorial Spiral Interference, Space-Pressure Flux-Ribbon Linear Confinement
(sigma_ribbon > 0), 4D Luscher Transverse Two-Mode Wobble Partition (D - 2 = 2) & Shared
Toroidal Loop Audit on 4D SU(3) (CUDA).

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
    measure_phase16b_two_core_spiral_interference_flux_ribbon_and_luscher_wobble_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "cpu"
    grid_points = [(8, 2.5), (8, 5.6), (8, 6.0), (12, 5.6), (12, 6.0)]
    runs = []
    for idx, (L, beta) in enumerate(grid_points):
        res = measure_phase16b_two_core_spiral_interference_flux_ribbon_and_luscher_wobble_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            theta_core=0.85,
            theta_z3=1.15,
            n_therm=12,
            eps=0.22,
            seed=4770 + idx,
        )
        runs.append(res)
        fr = res["flux_ribbon_confinement"]
        tw = res["transverse_two_mode_wobble"]
        tc = res["two_core_interference_and_torus"]
        print(
            f"[Probe 477] L={L:2d} beta={beta:.1f} | squeeze>={fr['min_ribbon_to_offaxis_squeeze_ratio']:.3f}x | "
            f"sigma={fr['sigma_ribbon']:.3f} c_L={fr['c_luscher_eff']:.3f} | "
            f"w_z={tw['w_perp_z_vertical']:.3f} w_pl={tw['w_perp_plane_spiral']:.3f} | "
            f"4ab={tc['constructive_binding_margin_4ab']:.4f} | k_min={tc['kappa_weyl_min_both_cores']:.4f} | "
            f"leak={tc['bianchi_toroidal_leakage_err']:.2e} | PASS={res['phase16b_verified']}"
        )

    all_pass = all(r["phase16b_verified"] for r in runs)
    payload = {
        "probe_id": "probe_477_native_su3_4d_phase16b_two_core_spiral_interference_flux_ribbon_and_luscher_wobble_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DTwoCoreSpiralInterferenceFluxRibbonAndLuscherWobbleBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "gpu_name": device_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase16b_runs": runs,
        "all_phase16b_verified": all_pass,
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
        / "probe_477_native_su3_4d_phase16b_two_core_spiral_interference_flux_ribbon_and_luscher_wobble_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[{payload['status']}] Probe 477 receipt -> {out_path.name}")
    print(f"SHA-256: {sha256}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
