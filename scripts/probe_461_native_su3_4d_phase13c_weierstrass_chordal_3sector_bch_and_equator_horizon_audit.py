#!/usr/bin/env python3
"""
Probe 461 (Phase 13C — Quartet X, Part 3): Exact 3-Sector Weierstrass-Chordal Decomposition,
           Pointwise Non-Negative BCH Remainder & Equator Horizon Turning-Point Audit on 4D SU(3)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 13C:
  YangMillsBlueprint.PhysicalMechanism.Native4DWeierstrassChordalDecompositionNonNegativeBCHRemainderAndEquatorHorizonBridge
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
    measure_phase13c_weierstrass_chordal_3sector_bch_and_equator_horizon_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_461() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0), (8, 8.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 14 if L <= 6 else 12
        n_meas = 6 if L <= 6 else 4
        res = measure_phase13c_weierstrass_chordal_3sector_bch_and_equator_horizon_4d(
            L_or_U=L,
            beta=beta,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4610 + idx,
        )
        all_verified = all_verified and res["phase13c_verified"]
        w3 = res["weierstrass_3sector_decomposition"]
        eq = res["equator_horizon_and_schur_shift"]
        print(
            f"[Probe 461] L={L} beta={beta:.1f} | "
            f"3sec_err={w3['weierstrass_3sector_identity_err']:.2e} | "
            f"f_Q={w3['frac_quad']:.4f} f_det={w3['frac_det']:.4f} f_ch={w3['frac_chord']:.4f} | "
            f"f_eq={eq['f_equator_cos_lt_0']:.4f} | "
            f"w*={eq['w_star_direct']:.4f} (shift_err={eq['w_star_shift_identity_err']:.2e}) | "
            f"PASS={res['phase13c_verified']}"
        )
        runs.append(res)

    feq_seq = [r["equator_horizon_and_schur_shift"]["f_equator_cos_lt_0"] for r in runs]
    w_seq = [r["equator_horizon_and_schur_shift"]["w_star_direct"] for r in runs]
    # Equator folding decays monotonically across distinct betas (2.5 -> 5.6 -> 6.0 -> 8.0)
    f_equator_monotone_decay = bool(
        feq_seq[0] > feq_seq[1] > feq_seq[3] > feq_seq[4]
        and feq_seq[0] > feq_seq[2] > feq_seq[3] > feq_seq[4]
    )
    # w* < 0 in post-equator strong coupling (beta=2.5), w* > 1 and approaching 1+ in weak coupling (L>=6)
    w_equator_sign_flip_and_convergence = bool(
        w_seq[0] < 0.0
        and w_seq[1] > 1.0
        and w_seq[2] > 1.0
        and w_seq[3] > 1.0
        and w_seq[4] > 1.0
        and abs(w_seq[4] - 1.0) < abs(w_seq[3] - 1.0) < abs(w_seq[2] - 1.0)
    )

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(
        all_verified
        and f_equator_monotone_decay
        and w_equator_sign_flip_and_convergence
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_461_native_su3_4d_phase13c_weierstrass_chordal_3sector_bch_and_equator_horizon_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DWeierstrassChordalDecompositionNonNegativeBCHRemainderAndEquatorHorizonBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase13c_runs": runs,
        "f_equator_progression": feq_seq,
        "w_star_progression": w_seq,
        "f_equator_monotone_decay": f_equator_monotone_decay,
        "w_equator_sign_flip_and_convergence": w_equator_sign_flip_and_convergence,
        "all_phase13c_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_461()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 461 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
