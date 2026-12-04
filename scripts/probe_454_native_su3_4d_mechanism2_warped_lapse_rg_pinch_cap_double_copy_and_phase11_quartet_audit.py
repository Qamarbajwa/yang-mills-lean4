#!/usr/bin/env python3
"""
Probe 454 (Phase 11D / v5.7 Quartet Capstone): Mechanism 2 (Warped-Lapse Scale-Space RG
           Coordinate z_k = 2^k a_0 & IR Pinch Cap), Kerr-Schild Double Copy
           (g_munu = eta_munu + Phi k_mu k_nu), Quantum Trace-Anomaly Susceptibility &
           Grand Phase 11A-11D Quartet Synthesis Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 11D:
  YangMillsBlueprint.PhysicalMechanism.Native4DWarpedLapseScaleSpaceIRPinchCapAndDoubleCopyQuartetCapstone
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
    measure_mechanism2_warped_lapse_rg_pinch_cap_kerr_schild_double_copy_and_phase11_quartet_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_454() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 5.6), (6, 5.6), (6, 6.0), (8, 6.0)]
    quartet_runs: List[Dict[str, Any]] = []
    all_phase11d_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 5 if L <= 6 else 4
        n_meas = 5 if L <= 6 else 4
        res = measure_mechanism2_warped_lapse_rg_pinch_cap_kerr_schild_double_copy_and_phase11_quartet_4d(
            L=L,
            beta=beta,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4540 + idx,
        )
        all_phase11d_verified = (
            all_phase11d_verified and res["phase11d_grand_quartet_verified"]
        )
        m2 = res["mechanism2_warped_lapse_scale_space_rg_pinch_cap"]
        ks = res["kerr_schild_double_copy_and_trace_anomaly"]
        print(
            f"[Probe 454] L={L} beta={beta:.1f} | "
            f"N_RG={m2['scale_space_rg_lapse_ratio_N_RG']:.4f} | "
            f"g_sq={m2['ym_g_eff_sq_uv_to_ir'][0]:.3f}->{m2['ym_g_eff_sq_uv_to_ir'][1]:.3f} | "
            f"KS_inv_err={ks['kerr_schild_exact_inverse_err']:.2e} | "
            f"chi_anom={ks['trace_anomaly_susceptibility_chi']:.4f} | "
            f"6D/2D={res['phase11c_flag_over_cartan_stiffness_ratio']:.4f}x | "
            f"PASS={res['phase11d_grand_quartet_verified']}"
        )
        quartet_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(all_phase11d_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_454_native_su3_4d_mechanism2_warped_lapse_rg_pinch_cap_double_copy_and_phase11_quartet_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWarpedLapseScaleSpaceIRPinchCapAndDoubleCopyQuartetCapstone",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "grand_phase11_quartet_runs": quartet_runs,
        "all_phase11d_verified": all_phase11d_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_454()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 454 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
