#!/usr/bin/env python3
"""
Probe 460 (Phase 13B — Quartet X, Part 2): Balaban Small-Field / Large-Field Peierls Indicator
           Split & Schur-Optimal Adaptive Quadratic Crossover Tare Audit on 4D SU(3)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 13B:
  YangMillsBlueprint.PhysicalMechanism.Native4DBalabanSmallLargeFieldPeierlsSplitAndSchurOptimalCrossoverTareBridge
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
    measure_phase13b_balaban_small_large_field_peierls_and_schur_crossover_tare_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_460() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0), (8, 8.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 14 if L <= 6 else 12
        n_meas = 6 if L <= 6 else 4
        res = measure_phase13b_balaban_small_large_field_peierls_and_schur_crossover_tare_4d(
            L=L,
            beta=beta,
            delta_cut=1.15,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4600 + idx,
        )
        all_verified = all_verified and res["phase13b_verified"]
        sc = res["schur_optimal_adaptive_crossover_tare"]
        bp = res["balaban_small_large_field_peierls_split"]
        print(
            f"[Probe 460] L={L} beta={beta:.1f} | "
            f"w*={sc['w_star_projection_weight']:.4f} | "
            f"Schur_var={sc['schur_var_ratio']:.4f} (R2={sc['r2_s_w_given_s_quad']:.4f}) | "
            f"f_small={bp['f_small_field']:.4f} f_large={bp['f_large_field_peierls']:.4f} | "
            f"PASS={res['phase13b_verified']}"
        )
        runs.append(res)

    w_seq = [r["schur_optimal_adaptive_crossover_tare"]["w_star_projection_weight"] for r in runs]
    sv_seq = [r["schur_optimal_adaptive_crossover_tare"]["schur_var_ratio"] for r in runs]
    fl_seq = [r["balaban_small_large_field_peierls_split"]["f_large_field_peierls"] for r in runs]
    # Exact SU(3) geometry: (1 - cos theta) / (0.5 sin^2 theta) = 2/(1 + cos theta) -> 1+ from above as beta -> infty
    w_converges_to_1 = bool(
        abs(w_seq[4] - 1.0) < abs(w_seq[3] - 1.0) < abs(w_seq[1] - 1.0)
        and w_seq[4] > 1.0
    )
    schur_monotone_collapse = bool(
        sv_seq[0] > sv_seq[1] > sv_seq[2] > sv_seq[3] > sv_seq[4] and all(v < 1.0 for v in sv_seq)
    )
    f_large_monotone_decay = bool(fl_seq[0] > fl_seq[1] > fl_seq[4] and fl_seq[3] >= fl_seq[4])

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(
        all_verified
        and w_converges_to_1
        and schur_monotone_collapse
        and f_large_monotone_decay
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_460_native_su3_4d_phase13b_balaban_peierls_and_schur_crossover_tare_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DBalabanSmallLargeFieldPeierlsSplitAndSchurOptimalCrossoverTareBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase13b_runs": runs,
        "w_star_progression": w_seq,
        "schur_var_ratio_progression": sv_seq,
        "f_large_progression": fl_seq,
        "w_converges_to_1": w_converges_to_1,
        "schur_monotone_collapse": schur_monotone_collapse,
        "f_large_monotone_decay": f_large_monotone_decay,
        "all_phase13b_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_460()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 460 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
