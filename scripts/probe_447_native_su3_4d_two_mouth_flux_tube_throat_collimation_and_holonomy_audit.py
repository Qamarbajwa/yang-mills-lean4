#!/usr/bin/env python3
"""
Probe 447 (Phase 10A): Native 4D SU(3) Two-Mouth Chromoelectric Flux-Tube Throat Profile,
           Transverse Collimation (x_perp = 0 vs. x_perp = 1, sqrt(2)), Two-Mouth Source-to-Throat
           Schur Variance Partition & Arc-Throat Holonomy / Luscher String Term Audit
Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 10A:
  YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthFluxTubeThroatTransverseProfileAndHolonomyBridge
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
    measure_two_mouth_flux_tube_throat_profile_and_luescher_tension_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_447() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5, 2), (4, 5.6, 2), (6, 5.6, 2), (6, 5.6, 3), (8, 6.0, 3)]
    throat_runs: List[Dict[str, Any]] = []
    all_phase10a_verified = True

    for idx, (L, beta, r_sep) in enumerate(configs):
        n_therm = 8 if L == 4 else (6 if L == 6 else 4)
        n_meas = 10 if L == 4 else (8 if L == 6 else 6)
        res = measure_two_mouth_flux_tube_throat_profile_and_luescher_tension_4d(
            L=L,
            beta=beta,
            R_sep=r_sep,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4470 + idx,
        )
        all_phase10a_verified = (
            all_phase10a_verified and res["phase10a_two_mouth_throat_verified"]
        )
        throat_runs.append(res)
        prof = res["transverse_throat_variance_profile"]
        arc = res["arc_throat_holonomy_and_luescher_string"]
        print(
            f"[L={L}, beta={beta:.1f}, R={r_sep}] "
            f"collim_ratio={prof['throat_over_off_axis_collimation_ratio']:.3f}x | "
            f"w_perp^2={prof['transverse_width_sq_w_perp_sq']:.4f} | "
            f"chi22={arc['creutz_string_tension_chi22']:.4f} | "
            f"tree_err={res['max_temporal_tree_gauge_throat_err']:.2e} | "
            f"PASS={res['phase10a_two_mouth_throat_verified']}"
        )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase10a_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_447_native_su3_4d_two_mouth_flux_tube_throat_collimation_and_holonomy_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthFluxTubeThroatTransverseProfileAndHolonomyBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "two_mouth_flux_tube_throat_runs": throat_runs,
        "all_phase10a_verified": all_phase10a_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_447()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 447 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
