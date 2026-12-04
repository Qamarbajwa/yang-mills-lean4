#!/usr/bin/env python3
"""
Probe 451 (Phase 11B): Atomic-to-Galactic Four-Switch Bridge —
           (0) 1D->2D->3D->4D->8D Atom/Hourglass Geometry (2p_z, 3d_{z^2}, C^4 = SU(3) = T*M_4 = 8D),
           (1) Horizon Lapse N(r)->0 & Kerr Superradiance,
           (2) Cornell Outer Halo Confinement V(R) = -alpha/R + sigma*R,
           (3) Open GKSL/Lindblad Irreversible Outflow Cascade (3d -> 2p -> 1s),
           (4) Many-Body QGP KSS Viscosity & r subset R Core-to-Shell Schur Conservation Audit
Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 11B:
  YangMillsBlueprint.PhysicalMechanism.Native4DAtomicCornellConfinementAndLindbladModularDissipationBridge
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
    measure_atomic_to_galactic_four_switches_and_cornell_lindblad_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_451() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0)]
    runs: List[Dict[str, Any]] = []
    all_phase11b_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 6 if L <= 6 else 4
        n_meas = 8 if L <= 6 else 6
        res = measure_atomic_to_galactic_four_switches_and_cornell_lindblad_4d(
            L=L,
            beta=beta,
            gamma_lindblad=0.25,
            alpha_smear=0.18,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4510 + idx,
        )
        all_phase11b_verified = (
            all_phase11b_verified and res["phase11b_four_switches_verified"]
        )
        runs.append(res)
        s2 = res["switch_2_cornell_halo_confinement"]
        s3 = res["switch_3_open_lindblad_outflow"]
        s4 = res["switch_4_many_body_qgp_and_r_to_R_schur"]
        print(
            f"[L={L}, beta={beta:.1f}] sigma={s2['creutz_confining_string_tension_sigma']:.4f} | "
            f"1s_final={s3['pop_1s_ground_final']:.4f} | "
            f"Lind_tr_err={s3['max_lindblad_trace_conservation_err']:.2e} | "
            f"r->R_R2={s4['core_to_shell_admittance_r_sq']:.4f} | "
            f"PASS={res['phase11b_four_switches_verified']}"
        )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase11b_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_451_native_su3_4d_atomic_to_galactic_four_switches_cornell_and_lindblad_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DAtomicCornellConfinementAndLindbladModularDissipationBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "atomic_to_galactic_four_switch_runs": runs,
        "all_phase11b_verified": all_phase11b_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_451()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 451 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
