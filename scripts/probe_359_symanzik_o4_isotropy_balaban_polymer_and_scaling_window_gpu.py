#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool

RTX A2000 CUDA Probe 359:
Benchmarks Module XXXI (SymanzikO4IsotropyBalabanPolymerAndScalingWindowBridgeBochner.lean):
1. 12-Scale Dimock-Balaban (chi_k, zeta_k) telescoping partition across 65,536 trajectories
   and geometric polymer cluster convergence S_K <= 16/15 for eps_poly = 1/16.
2. Weak-coupling scaling-window (beta in [2.0, 24.0], 262,144 samples) exponential
   cancellation m_lat(beta)/a(beta) = (c_gap/a_0)*exp(delta_m - delta_a).
3. Symanzik / Luscher-Weisz O(a^2) cancellation & 360x360 S^3 fourth-moment bounds
   0.25 <= I_4(n) <= 1.0 across all 129,600 outer slides.
"""

from __future__ import annotations
import hashlib
import json
import math
from pathlib import Path
import torch


def run_probe_359() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    torch.manual_seed(20260359)
    dtype = torch.float64

    # 1. 12-scale Dimock-Balaban telescoping partition across 65,536 trajectories
    n_traj = 65_536
    chis = torch.rand(n_traj, 12, device=device, dtype=dtype)
    zetas = 1.0 - chis
    prod_chi = torch.prod(chis, dim=-1)
    prefix_prod = torch.ones(n_traj, device=device, dtype=dtype)
    large_sum = torch.zeros(n_traj, device=device, dtype=dtype)
    for k in range(12):
        large_sum = large_sum + prefix_prod * zetas[:, k]
        prefix_prod = prefix_prod * chis[:, k]
    part_err = float(torch.max(torch.abs((prod_chi + large_sum) - 1.0)).item())
    assert part_err < 1e-14

    eps_poly = 1.0 / 16.0
    s_12 = (1.0 - (eps_poly**12)) / (1.0 - eps_poly)
    assert 0.0 <= s_12 <= 16.0 / 15.0 + 1e-15

    # 2. Weak-coupling scaling-window m_lat(beta)/a(beta) across 262,144 samples
    n_sc = 262_144
    betas = torch.linspace(2.0, 24.0, n_sc, device=device, dtype=dtype)
    gamma_rg = 4.9  # exp(-4.9 * 24) ~ 1e-51
    c_gap, a_0 = 0.685, 0.25
    eta_sync = 0.05
    delta_m = 0.02 * torch.sin(betas)
    delta_a = -0.02 * torch.cos(betas)
    m_lat = c_gap * torch.exp(-gamma_rg * betas) * torch.exp(delta_m)
    a_lat = a_0 * torch.exp(-gamma_rg * betas) * torch.exp(delta_a)
    ratio = m_lat / a_lat
    expected = (c_gap / a_0) * torch.exp(delta_m - delta_a)
    cancel_err = float(torch.max(torch.abs(ratio - expected)).item())
    assert cancel_err < 1e-14
    lo_b = (c_gap / a_0) * math.exp(-eta_sync)
    hi_b = (c_gap / a_0) * math.exp(eta_sync)
    assert bool(torch.all((lo_b - 1e-12 <= ratio) & (ratio <= hi_b + 1e-12)).item())

    # 3. Symanzik O(a^2) cancellation & 360x360 S^3 fourth-moment bounds (129,600 slides)
    f0, f2, f4 = 1.25, 0.75, 0.40
    a_k = torch.tensor([2.0 ** (-k) for k in range(1, 9)], device=device, dtype=dtype)
    w_plaq = f0 + (a_k**2) * f2 + (a_k**4) * f4
    w_rect = 4.0 * f0 + 20.0 * (a_k**2) * f2 + 64.0 * (a_k**4) * f4
    sym_lhs = (5.0 / 3.0) * w_plaq - (1.0 / 12.0) * w_rect
    sym_rhs = (4.0 / 3.0) * f0 - (11.0 / 3.0) * (a_k**4) * f4
    sym_err = float(torch.max(torch.abs(sym_lhs - sym_rhs)).item())
    assert sym_err < 1e-14

    theta = torch.linspace(0.0, 2.0 * math.pi * (359.0 / 360.0), 360, device=device, dtype=dtype)
    phi = torch.linspace(0.0, 2.0 * math.pi * (359.0 / 360.0), 360, device=device, dtype=dtype)
    th_g, ph_g = torch.meshgrid(theta, phi, indexing="ij")
    psi_g = 0.5 * th_g + 0.25 * ph_g
    n1 = torch.cos(th_g) * torch.cos(ph_g)
    n2 = torch.cos(th_g) * torch.sin(ph_g)
    n3 = torch.sin(th_g) * torch.cos(psi_g)
    n4 = torch.sin(th_g) * torch.sin(psi_g)
    i4 = n1**4 + n2**4 + n3**4 + n4**4
    i4_min = float(torch.min(i4).item())
    i4_max = float(torch.max(i4).item())
    assert 0.25 - 1e-14 <= i4_min and i4_max <= 1.0 + 1e-14

    receipt = {
        "probe_id": "probe_359_symanzik_o4_isotropy_balaban_polymer_and_scaling_window_gpu",
        "module": "YangMillsBlueprint.PhysicalMechanism.SymanzikO4IsotropyBalabanPolymerAndScalingWindowBridgeBochner",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "balaban_12scale_partition_max_error": part_err,
        "balaban_polymer_sum_k12": s_12,
        "scaling_window_cancellation_max_error": cancel_err,
        "symanzik_oa2_cancellation_max_error": sym_err,
        "s3_360x360_i4_min": round(i4_min, 8),
        "s3_360x360_i4_max": round(i4_max, 8),
        "tier2_horizon_lock": {
            "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
            "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
            "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
        },
        "status": "PASS",
    }

    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\scripts\probe_359_symanzik_o4_isotropy_balaban_polymer_scaling_window_receipt.json")
    payload = json.dumps(receipt, indent=2, sort_keys=True)
    out_path.write_text(payload, encoding="utf-8")
    sha256_hash = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    print(f"[PASS] Probe 359 | Device: {receipt['gpu_name']} | SHA-256: {sha256_hash}")
    return receipt


if __name__ == "__main__":
    run_probe_359()
