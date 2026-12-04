#!/usr/bin/env python3
"""
Probe 441: 4D SU(3) 2^4-Cell Block-Spin Coarse-Graining (L=8 -> L=4 -> L=2),
           Exact Gauge Covariance, Cubic-to-Radial SO(3) Isotropy Emergence &
           Localized Z_3 Twisted Core -> Emergent Radial Potential & Proper-Time Lapse N_eff(r).

Author: Qamar Munawer
Epistemic Status:
  - Tier 1A (verified-finite): Exact PyTorch CUDA 4D SU(3) block-spin coarse-graining and
    discrete 3D Poisson emergent radial potential / lapse analog on finite periodic tori.
  - Tier 2 (STRICTLY OPEN): 4D continuum Yang-Mills mass gap and dynamical 4D quantum gravity
    remain strictly OPEN.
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
if str(REPO_ROOT / "src") not in sys.path:
    sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (
    measure_block_spin_twisted_parallel_to_radial_emergence_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"

    configs = [
        (8, 2.5, 0.50, 6, 4411),
        (8, 5.6, 0.50, 6, 4412),
        (8, 6.0, 0.50, 6, 4413),
    ]
    runs: List[Dict[str, Any]] = []
    for L, beta, alpha_b, n_therm, seed in configs:
        runs.append(
            measure_block_spin_twisted_parallel_to_radial_emergence_4d(
                L=L, beta=beta, alpha_block=alpha_b, n_therm=n_therm, eps=0.22, seed=seed
            )
        )

    all_verified = all(r["block_spin_radial_emergence_verified"] for r in runs)
    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status = "PASS" if (all_verified and not any(tier2_flags.values())) else "FAIL"

    payload: Dict[str, Any] = {
        "probe_id": "probe_441_block_spin_coarse_graining_twisted_parallel_to_radial_emergence_audit",
        "author": "Qamar Munawer",
        "device": gpu_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "runs": runs,
        "all_runs_verified": all_verified,
        "tier2_flags": tier2_flags,
        "status": status,
    }

    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_receipt"] = hashlib.sha256(canonical).hexdigest()

    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(f"[{status}] Probe 441 Block-Spin Radial Emergence | {gpu_name} | {payload['elapsed_seconds']}s")
    for r in runs:
        s0, s1, s2 = r["scale_cascade_L8_L4_L2"]
        sh_core = r["emergent_radial_shells_from_twisted_core"][0]
        sh_out = r["emergent_radial_shells_from_twisted_core"][-1]
        print(
            f"  L=8->4->2, beta={r['beta']}: cov_err={r['block_spin_gauge_covariance_err']:.2e} | "
            f"SO3 aniso: {s0['so3_cubic_anisotropy_var']:.5f} -> {s1['so3_cubic_anisotropy_var']:.5f} -> {s2['so3_cubic_anisotropy_var']:.5f} | "
            f"Twisted core rho_E={sh_core['mean_twist_density_rho_e']} vs outer={sh_out['mean_twist_density_rho_e']} | "
            f"Emergent Lapse N_eff: core={sh_core['mean_emergent_lapse_n_eff']} < outer={sh_out['mean_emergent_lapse_n_eff']} "
            f"(Delta N={r['emergent_time_dilation_delta_n']})"
        )
    print(f"  SHA-256: {payload['sha256_receipt']}")

    if status != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
