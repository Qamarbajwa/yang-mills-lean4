#!/usr/bin/env python3
"""
Probe 457 (Phase 12C — IF YM-2 -> IF YM-3): Live-Coupled Holley-Stroock LSI -> Rothaus-Simon
           Transfer Semigroup Contraction, SO(4)-Averaged Connected Correlator Decay &
           Kotecky-Preiss Polymer Cluster Expansion Convergence Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 12C:
  YangMillsBlueprint.PhysicalMechanism.Native4DExponentialCorrelatorDecayTransferGapAndClusterExpansionIF3Bridge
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
    measure_if3_exponential_correlator_decay_transfer_gap_and_cluster_expansion_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_457() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 8 if L <= 6 else 6
        n_meas = 6 if L <= 6 else 4
        res = measure_if3_exponential_correlator_decay_transfer_gap_and_cluster_expansion_4d(
            L=L,
            beta=beta,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4570 + idx,
        )
        all_verified = all_verified and res["phase12c_if3_correlator_transfer_cluster_verified"]
        rs = res["rothaus_simon_transfer_gap"]
        kp = res["kotecky_preiss_cluster_expansion"]
        print(
            f"[Probe 457] L={L} beta={beta:.1f} | "
            f"rho_IF2={res['coupled_if2_rho_holley_stroock']:.4f} | "
            f"q_tr={rs['q_transfer_total_lag1']:.4f} m_eff(1)={rs['m_eff_total_lag1']:.4f} | "
            f"dm_IF3={rs['delta_m_if3_envelope']:.4f} | "
            f"eta_KP={kp['polymer_activity_eta_kp']:.4f} S8={kp['truncated_sum_s8']:.5f}<Sinf={kp['analytical_infinite_envelope_s_inf']:.5f} | "
            f"PASS={res['phase12c_if3_correlator_transfer_cluster_verified']}"
        )
        runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(all_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_457_native_su3_4d_if3_exponential_correlator_decay_transfer_gap_and_cluster_expansion_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DExponentialCorrelatorDecayTransferGapAndClusterExpansionIF3Bridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase12c_if3_runs": runs,
        "all_phase12c_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_457()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 457 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
