#!/usr/bin/env python3
"""
Probe 456 (Phase 12B — IF YM-1 -> IF YM-2): Holley-Stroock Log-Sobolev Transmission across
           2^4 = 16 Hypercube Block-Spin Decimation, Exact 15:1 UV-to-Coarse ANOVA Partition &
           Herbst Sub-Gaussian Concentration Audit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 12B:
  YangMillsBlueprint.PhysicalMechanism.Native4DHolleyStroockBlockSpinLSIAndHerbstSubGaussianIF2Bridge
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
    measure_if2_holley_stroock_block_spin_lsi_and_herbst_subgaussian_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def run_probe_456() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 6.0)]
    runs: List[Dict[str, Any]] = []
    all_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 8 if L <= 6 else 6
        n_meas = 6 if L <= 6 else 4
        res = measure_if2_holley_stroock_block_spin_lsi_and_herbst_subgaussian_4d(
            L=L,
            beta=beta,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4560 + idx,
        )
        all_verified = all_verified and res["phase12b_if2_holley_stroock_herbst_verified"]
        an = res["block_spin_2pow4_anova_partition"]
        hs = res["holley_stroock_lsi_transmission"]
        hb = res["herbst_subgaussian_concentration"]
        c1 = hb["checks"]["lambda_1.00"]
        print(
            f"[Probe 456] L={L} beta={beta:.1f} | "
            f"UV/Coarse={an['empirical_uv_to_coarse_energy_ratio']:.3f}x (alg 15x) | "
            f"anova_err={an['anova_orthogonality_err']:.2e} | "
            f"rho_IF2={hs['rho_if2_holley_stroock']:.4f} (p50={hs['kappa_weyl_p50']:.2f}, osc={hs['osc_eff_dv_p90_minus_p10']:.4f}) | "
            f"Herbst(1.0) psi={c1['empirical_log_mgf_psi']:.3e}<={c1['herbst_quadratic_bound']:.3e} | "
            f"PASS={res['phase12b_if2_holley_stroock_herbst_verified']}"
        )
        runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(all_verified and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_456_native_su3_4d_if2_holley_stroock_block_spin_lsi_and_herbst_subgaussian_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DHolleyStroockBlockSpinLSIAndHerbstSubGaussianIF2Bridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase12b_if2_runs": runs,
        "all_phase12b_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_456()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 456 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
