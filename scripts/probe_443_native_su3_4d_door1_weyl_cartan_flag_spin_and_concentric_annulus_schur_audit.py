#!/usr/bin/env python3
"""
Probe 443 (Phase 9A / Door 1): Native 4D SU(3) Free-State Weyl Cartan Angles (T^2) vs.
           Coupled Neighbor Flag-Manifold Spin Misalignment (SU(3)/T^2), Untruncated Weyl
           Vandermonde Density |Delta(theta)|^2 & Concentric r subset R Annulus Schur Partition Audit
Author: Qamar Munawer
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 9A:
  YangMillsBlueprint.PhysicalMechanism.Native4DWeylCartanFlagAnnulusSchurAndUntruncatedDoor1Bridge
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
    measure_weyl_cartan_vs_flag_misalignment_and_concentric_annulus_schur_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_443() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 5.6), (8, 6.0)]
    door1_runs: List[Dict[str, Any]] = []
    all_phase9a_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 8 if L == 4 else (6 if L == 6 else 4)
        n_meas = 10 if L == 4 else (8 if L == 6 else 6)
        res = measure_weyl_cartan_vs_flag_misalignment_and_concentric_annulus_schur_4d(
            L=L,
            beta=beta,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4430 + idx,
        )
        all_phase9a_verified = all_phase9a_verified and res["phase9a_door1_verified"]
        door1_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase9a_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_443_native_su3_4d_door1_weyl_cartan_flag_spin_and_concentric_annulus_schur_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWeylCartanFlagAnnulusSchurAndUntruncatedDoor1Bridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "door1_weyl_cartan_flag_and_annulus_runs": door1_runs,
        "all_phase9a_verified": all_phase9a_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_443()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 443 Door 1 -> {out_path} ({receipt['elapsed_seconds']}s)")
    for r in receipt["door1_weyl_cartan_flag_and_annulus_runs"]:
        p = r["concentric_annulus_schur_partition"]
        print(
            f"  L={r['L']}, beta={r['beta']}: <|Delta|^2>={r['mean_weyl_vandermonde_sq']}, "
            f"Cartan={100.0*r['cartan_free_angle_energy_fraction']:.2f}% vs Flag(SU3/T2)={100.0*r['flag_neighbor_spin_energy_fraction']:.2f}%, "
            f"Schur_id_err={p['schur_partition_identity_err']:.2e}, tree_err={r['max_temporal_tree_gauge_defect_err']:.2e}"
        )
    print(f"  SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
