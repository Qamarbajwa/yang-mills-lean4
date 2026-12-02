#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool

RTX A2000 CUDA Probe 361:
Benchmarks SU3WeylVandermondeHaarJacobianAndEigenvalueRepulsionBochner.lean on GPU:
1. Evaluates |Delta(theta_1, theta_2)|^2 across a 512 x 512 Cartan torus grid,
   verifying 0 <= |Delta|^2 <= 64 and exact vanishing on the Weyl wall theta_1 == theta_2.
2. Verifies exact Peter-Weyl moment recovery:
   - With |Delta|^2 / 6: E[|Tr U|^2] == 1.0, E[|Tr U|^4] == 2.0
   - Without |Delta|^2 (flat torus): E_flat[|Tr U|^2] == 3.0, E_flat[|Tr U|^4] == 15.0
"""

from __future__ import annotations
import hashlib
import json
import math
from pathlib import Path
import torch


def run_probe_361_weyl() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    dtype = torch.float64

    n_grid = 512
    th = torch.linspace(0.0, 2.0 * math.pi * (n_grid - 1) / n_grid, n_grid, device=device, dtype=dtype)
    t1, t2 = torch.meshgrid(th, th, indexing="ij")

    delta_sq = (
        64.0
        * (torch.sin((t1 - t2) / 2.0) ** 2)
        * (torch.sin((2.0 * t1 + t2) / 2.0) ** 2)
        * (torch.sin((t1 + 2.0 * t2) / 2.0) ** 2)
    )
    assert float(torch.min(delta_sq).item()) >= 0.0
    assert float(torch.max(delta_sq).item()) <= 64.0 + 1e-12

    wall_max = float(torch.max(torch.abs(torch.diagonal(delta_sq))).item())
    assert wall_max < 1e-14

    tr_u = torch.exp(1j * t1) + torch.exp(1j * t2) + torch.exp(-1j * (t1 + t2))
    abs_tr2 = (torch.abs(tr_u) ** 2).to(dtype)
    abs_tr4 = (torch.abs(tr_u) ** 4).to(dtype)

    # Peter-Weyl moments WITH |Delta|^2 / 6
    haar_norm = float(torch.mean(delta_sq).item())  # == 6.0
    m2_haar = float(torch.mean((delta_sq / 6.0) * abs_tr2).item())
    m4_haar = float(torch.mean((delta_sq / 6.0) * abs_tr4).item())

    # Flat torus moments WITHOUT |Delta|^2
    m2_flat = float(torch.mean(abs_tr2).item())
    m4_flat = float(torch.mean(abs_tr4).item())

    assert abs(haar_norm - 6.0) < 1e-12
    assert abs(m2_haar - 1.0) < 1e-12 and abs(m4_haar - 2.0) < 1e-12
    assert abs(m2_flat - 3.0) < 1e-12 and abs(m4_flat - 15.0) < 1e-12

    receipt = {
        "probe_id": "probe_361_su3_weyl_vandermonde_haar_jacobian_and_eigenvalue_repulsion_gpu",
        "module": "YangMillsBlueprint.PhysicalMechanism.SU3WeylVandermondeHaarJacobianAndEigenvalueRepulsionBochner",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "weyl_wall_max_value": wall_max,
        "haar_delta_sq_mean": haar_norm,
        "peter_weyl_moments_with_delta": [round(m2_haar, 8), round(m4_haar, 8)],
        "flat_torus_moments_without_delta": [round(m2_flat, 8), round(m4_flat, 8)],
        "tier2_horizon_lock": {
            "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
            "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
            "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
        },
        "status": "PASS",
    }

    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\scripts\probe_361_su3_weyl_vandermonde_haar_jacobian_repulsion_receipt.json")
    payload = json.dumps(receipt, indent=2, sort_keys=True)
    out_path.write_text(payload, encoding="utf-8")
    sha256_hash = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    print(f"[PASS] Probe 361 (Weyl) | Device: {receipt['gpu_name']} | SHA-256: {sha256_hash}")
    return receipt


if __name__ == "__main__":
    run_probe_361_weyl()
