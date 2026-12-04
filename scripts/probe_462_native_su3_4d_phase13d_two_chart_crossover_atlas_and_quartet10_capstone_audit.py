#!/usr/bin/env python3
"""
Probe 462 (Phase 13D — Quartet X Master Capstone): SU(3) (2,4,6) Cubic-Casimir Jet Hierarchy,
           Two-Chart Dobrushin <-> Weierstrass-Balaban Crossover Atlas & Quartet X Synthesis on 4D SU(3)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 13D:
  YangMillsBlueprint.PhysicalMechanism.Native4DTwoChartDobrushinBalabanCrossoverAtlasAndQuartetXCapstoneBridge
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
    measure_phase13d_two_chart_crossover_atlas_su3_jet_hierarchy_and_quartet10_capstone_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_462() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0), (8, 8.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 14 if L <= 6 else 12
        n_meas = 6 if L <= 6 else 4
        res = measure_phase13d_two_chart_crossover_atlas_su3_jet_hierarchy_and_quartet10_capstone_4d(
            L_or_U=L,
            beta=beta,
            delta_cut=1.15,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4620 + idx,
        )
        all_verified = all_verified and res["phase13d_verified"]
        jet = res["su3_cubic_casimir_246_jet_hierarchy"]
        atl = res["two_chart_crossover_atlas_stiffness"]
        print(
            f"[Probe 462] L={L} beta={beta:.1f} | "
            f"cubic_err={jet['max_cubic_casimir_identity_err']:.2e} | "
            f"Q/Ch={jet['quad_to_chord_ratio']:.3f}x (delta={jet['dominance_delta_f_quad_minus_f_chord']:+.4f}) | "
            f"f_det={jet['f_det_order6']:.4f} | "
            f"rho1={atl['rho_chart1_dobrushin']:.4f} rho2={atl['rho_chart2_weierstrass_balaban']:.4f} "
            f"rho_atlas={atl['rho_atlas_blended']:.4f} | PASS={res['phase13d_verified']}"
        )
        runs.append(res)

    ratios = [r["su3_cubic_casimir_246_jet_hierarchy"]["quad_to_chord_ratio"] for r in runs]
    deltas = [r["su3_cubic_casimir_246_jet_hierarchy"]["dominance_delta_f_quad_minus_f_chord"] for r in runs]
    rho_atlas_seq = [r["two_chart_crossover_atlas_stiffness"]["rho_atlas_blended"] for r in runs]

    dominance_inversion_pass = bool(
        deltas[0] < 0.0
        and all(d > 0.0 for d in deltas[1:])
        and ratios[0] < ratios[1] < ratios[3] < ratios[4]
        and ratios[0] < ratios[2] < ratios[3] < ratios[4]
        and ratios[4] > 5.5
    )
    uniform_positive_atlas_pass = bool(all(v > 0.0 for v in rho_atlas_seq))

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(
        all_verified
        and dominance_inversion_pass
        and uniform_positive_atlas_pass
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_462_native_su3_4d_phase13d_two_chart_crossover_atlas_and_quartet10_capstone_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DTwoChartDobrushinBalabanCrossoverAtlasAndQuartetXCapstoneBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase13d_runs": runs,
        "quad_to_chord_ratio_progression": ratios,
        "dominance_delta_progression": deltas,
        "rho_atlas_progression": rho_atlas_seq,
        "dominance_inversion_pass": dominance_inversion_pass,
        "uniform_positive_atlas_pass": uniform_positive_atlas_pass,
        "all_phase13d_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_462()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 462 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
