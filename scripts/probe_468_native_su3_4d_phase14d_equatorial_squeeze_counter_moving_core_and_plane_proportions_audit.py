#!/usr/bin/env python3
"""
Probe 468 (Phase 14D — Quartet XI Master Capstone): 4D Equatorial Squeeze 1:2:3 Plane Proportions,
           Counter-Moving Upper/Lower Core Hemisphere Shear & Oblique Fold Tilt-Angle Audit on 4D SU(3)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 14D:
  YangMillsBlueprint.PhysicalMechanism.Native4DAnisotropicEquatorialSqueezeCounterMovingCoreAndPlaneProportionBridge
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
    measure_phase14d_equatorial_squeeze_counter_moving_core_and_plane_proportions_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_468() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(6, 2.5), (6, 5.6), (8, 5.6), (8, 6.0), (8, 8.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 16 if L == 6 else 12
        res = measure_phase14d_equatorial_squeeze_counter_moving_core_and_plane_proportions_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            theta_core=0.85,
            n_therm=n_therm,
            eps=0.24,
            seed=4680 + idx,
        )
        all_verified = all_verified and res["phase14d_verified"]
        p123 = res["plane_1_2_3_partition"]
        cs = res["counter_moving_core_shear"]
        ow = res["oblique_tilt_and_vertical_well"]
        print(
            f"[Probe 468] L={L} beta={beta:.1f} | "
            f"123_err={p123['plane_proportion_err']:.2e} | "
            f"J_up={cs['j_phi_upper_core']:+.3f} J_dn={cs['j_phi_lower_core']:+.3f} (dJ={cs['delta_j_shear']:.3f}) | "
            f"fold_enh={cs['core_density_folding_enhancement']:.3f}x | "
            f"tilt={ow['oblique_tilt_angle_deg']:.2f} deg | "
            f"wz2={ow['omega_z_sq_restoring_curvature']:.4f} | PASS={res['phase14d_verified']}"
        )
        runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(all_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_468_native_su3_4d_phase14d_equatorial_squeeze_counter_moving_core_and_plane_proportions_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DAnisotropicEquatorialSqueezeCounterMovingCoreAndPlaneProportionBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase14d_runs": runs,
        "all_phase14d_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_468()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 468 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
