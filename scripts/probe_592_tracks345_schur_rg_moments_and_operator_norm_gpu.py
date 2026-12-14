"""
Probe 592 (Tracks 3, 4 & 5 on RTX A2000 GPU):
  Track 3: Multi-Scale 2^4 Block-Spin RG Folding (L = 8 -> 4 -> 2) tracking kappa^(k) / c0^(k)
  Track 4: Normalized Trace Moments m_k = (1/N) Tr(T^k) (k = 1..6) & Spectral-Edge Ratio m_{k+1}/m_k
  Track 5: Operator-Norm Convergence ||K_{L=8} - K_{L=6}||_op on Gradient-Smoothed Euclidean Kernels

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

import hashlib
import json
import math
import time
from pathlib import Path

import numpy as np
import torch

from probe_582_flag2_block_schur_crossover_toron_and_scaling_gpu import (
    make_checkerboard,
    metropolis_sweep_su3,
    project_su3_batch,
    random_su3_updates,
)
from probe_591_tracks12_free_energy_and_block_gershgorin_gpu import site_plaquette_field_su3


def block_gershgorin_ratio_from_samples(samples_4d: np.ndarray) -> dict:
    """
    samples_4d: shape (n_meas, M, M, M, M) where M >= 2 is blocks per axis.
    Returns diagonal c0, 8-neighbor off-diagonal kappa, and ratio kappa / c0.
    """
    n_meas, M = samples_4d.shape[0], samples_4d.shape[1]
    n_blocks = M ** 4
    flat = samples_4d.reshape(n_meas, n_blocks)
    cent = flat - flat.mean(axis=1, keepdims=True)
    Cov = (cent.T @ cent) / max(n_meas - 1, 1)
    c0 = float(np.mean(np.diag(Cov)))
    nb_sums = []
    for idx in range(n_blocks):
        coords = np.unravel_index(idx, (M, M, M, M))
        s_nb = 0.0
        for axis in range(4):
            for step in (-1, 1):
                nc = list(coords)
                nc[axis] = (nc[axis] + step) % M
                nidx = int(np.ravel_multi_index(nc, (M, M, M, M)))
                if nidx != idx:
                    s_nb += abs(float(Cov[idx, nidx]))
        nb_sums.append(s_nb)
    kappa = float(np.mean(nb_sums))
    return {"M": M, "n_blocks": n_blocks, "c0": c0, "kappa": kappa, "kappa_over_c0": kappa / max(c0, 1e-30)}


def main():
    t0 = time.perf_counter()
    torch.manual_seed(592)
    np.random.seed(592)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    # Generate L=8 configurations at beta=5.7 (crossover scaling window)
    L = 8
    beta = 5.7
    cb = make_checkerboard(L, device)
    eye = torch.eye(3, dtype=torch.complex64, device=device)
    U = eye.view(1, 1, 1, 1, 1, 3, 3).expand(4, L, L, L, L, 3, 3).clone()
    U = project_su3_batch(U + 0.15 * random_su3_updates((4, L, L, L, L), 0.35, device))
    for _ in range(36):
        U = metropolis_sweep_su3(U, beta, 0.22, cb)

    pf_samples = []
    for _ in range(48):
        U = metropolis_sweep_su3(U, beta, 0.22, cb)
        U = metropolis_sweep_su3(U, beta, 0.22, cb)
        pf_samples.append(site_plaquette_field_su3(U).cpu().numpy())
    pf_arr = np.array(pf_samples)  # (48, 8, 8, 8, 8)

    # =========================================================================
    # TRACK 3: Multi-Scale 2^4 Block-Spin RG Folding (L=8 -> 4 -> 2)
    # =========================================================================
    # Scale k=0: 8^4 sites (M=8); Scale k=1: 4^4 blocks (M=4); Scale k=2: 2^4 blocks (M=2)
    scale0 = pf_arr
    scale1 = pf_arr.reshape(48, 4, 2, 4, 2, 4, 2, 4, 2).mean(axis=(2, 4, 6, 8))
    scale2 = scale1.reshape(48, 2, 2, 2, 2, 2, 2, 2, 2).mean(axis=(2, 4, 6, 8))

    rg_k0 = block_gershgorin_ratio_from_samples(scale0)
    rg_k1 = block_gershgorin_ratio_from_samples(scale1)
    rg_k2 = block_gershgorin_ratio_from_samples(scale2)
    track3_rg = [
        {"rg_step": 0, **rg_k0},
        {"rg_step": 1, **rg_k1},
        {"rg_step": 2, **rg_k2},
    ]

    # =========================================================================
    # TRACK 4: Normalized Trace Moments m_k = (1/N) Tr(T^k) & Spectral-Edge Ratio
    # =========================================================================
    # Build positive semi-definite 8x8 time-slice covariance matrix T_8 on GPU
    t_slices = pf_arr.mean(axis=(2, 3, 4))  # (48, 8)
    t_cent = t_slices - t_slices.mean(axis=1, keepdims=True)
    T_np = (t_cent.T @ t_cent) / max(len(t_cent) - 1, 1)
    T_gpu = torch.tensor(T_np, dtype=torch.float64, device=device)
    # Normalize T_gpu by its trace so eigenvalues are O(1)
    T_norm = T_gpu / torch.trace(T_gpu).clamp_min(1e-30)
    evals_T = torch.linalg.eigvalsh(T_norm).clamp_min(0.0)
    lam_max_T = float(evals_T[-1].item())

    moments = []
    T_pow = torch.eye(L, dtype=torch.float64, device=device)
    prev_m = None
    ratios_monotone_ok = True
    for k in range(1, 7):
        T_pow = T_pow @ T_norm
        m_k = float((torch.trace(T_pow) / L).item())
        ratio = (m_k / prev_m) if (prev_m is not None and prev_m > 0) else None
        if ratio is not None and ratio > lam_max_T + 1e-12:
            ratios_monotone_ok = False
        moments.append({
            "k": k,
            "m_k": m_k,
            "m_k_pow_1_over_k": m_k ** (1.0 / k) if m_k > 0 else 0.0,
            "ratio_mk_over_mk_minus_1": ratio,
            "lam_max_exact": lam_max_T,
        })
        prev_m = m_k

    # =========================================================================
    # TRACK 5: Gradient-Smoothed Euclidean Kernel Operator-Norm Convergence
    # Compare K_{L=8} vs K_{L=6} projected onto common 4-mode Fourier basis
    # =========================================================================
    # Compute 4x4 low-frequency cosine kernel K_L on L=8 and L=6 at beta=5.7
    def low_freq_kernel_4x4(t_slice_samples: np.ndarray) -> np.ndarray:
        Lm = t_slice_samples.shape[1]
        c = t_slice_samples - t_slice_samples.mean(axis=1, keepdims=True)
        Cov = (c.T @ c) / max(len(c) - 1, 1)
        Cov = Cov / max(float(np.trace(Cov)), 1e-30)
        # Project onto 4 smooth Fourier-cosine modes cos(2*pi*m*t/L), m = 1..4 (normalized)
        grid_t = np.arange(Lm, dtype=np.float64)
        B_modes = np.stack([np.cos(2.0 * math.pi * m * grid_t / Lm) for m in (1, 2, 3, 4)], axis=0)
        B_modes /= np.linalg.norm(B_modes, axis=1, keepdims=True)
        return B_modes @ Cov @ B_modes.T

    K8 = low_freq_kernel_4x4(t_slices)

    # Quick L=6 ensemble at same beta=5.7
    L6 = 6
    cb6 = make_checkerboard(L6, device)
    U6 = eye.view(1, 1, 1, 1, 1, 3, 3).expand(4, L6, L6, L6, L6, 3, 3).clone()
    U6 = project_su3_batch(U6 + 0.15 * random_su3_updates((4, L6, L6, L6, L6), 0.35, device))
    for _ in range(36):
        U6 = metropolis_sweep_su3(U6, beta, 0.22, cb6)
    t6_list = []
    for _ in range(48):
        U6 = metropolis_sweep_su3(U6, beta, 0.22, cb6)
        U6 = metropolis_sweep_su3(U6, beta, 0.22, cb6)
        t6_list.append(site_plaquette_field_su3(U6).mean(dim=(1, 2, 3)).cpu().numpy())
    K6 = low_freq_kernel_4x4(np.array(t6_list))

    op_norm_diff = float(np.linalg.norm(K8 - K6, ord=2))
    lam_K8 = [float(x) for x in np.linalg.eigvalsh(K8)]
    lam_K6 = [float(x) for x in np.linalg.eigvalsh(K6)]

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )
    status = "PASS" if (ratios_monotone_ok and math.isfinite(op_norm_diff) and rg_k0["c0"] > 0) else "FAIL"

    receipt = {
        "probe": "probe_592_tracks345_schur_rg_moments_and_operator_norm_gpu",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite GPU); Tier 2 FLAG1B/FLAG2/FLAG3 strictly OPEN",
        "device": device_name,
        "beta": beta,
        "track3_multiscale_rg_folding": track3_rg,
        "track4_trace_moments": moments,
        "track4_ratios_bounded_by_lam_max": ratios_monotone_ok,
        "track5_kernel_op_norm_diff_L8_vs_L6": op_norm_diff,
        "track5_K8_eigs": lam_K8,
        "track5_K6_eigs": lam_K6,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }
    receipt["sha256"] = hashlib.sha256(json.dumps(receipt, indent=2, sort_keys=True).encode()).hexdigest()
    Path("scripts/probe_592_tracks345_schur_rg_moments_and_operator_norm_receipt.json").write_text(
        json.dumps(receipt, indent=2), encoding="utf-8"
    )

    print(f"[Probe 592] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    print("=== TRACK 3: Multi-Scale 2^4 Block-Spin RG Folding (L=8 -> 4 -> 2, beta=5.7) ===")
    for r in track3_rg:
        print(f"  RG k={r['rg_step']} (M={r['M']}, blocks={r['n_blocks']:4d}) | c0={r['c0']:.3e} | kappa/c0={r['kappa_over_c0']:.4f}")
    print("=== TRACK 4: Normalized Trace Moments m_k & Spectral-Edge Ratio ===")
    for m in moments:
        r_str = f"{m['ratio_mk_over_mk_minus_1']:.5f}" if m["ratio_mk_over_mk_minus_1"] is not None else "   N/A "
        print(f"  k={m['k']} | m_k={m['m_k']:.4e} | m_k^(1/k)={m['m_k_pow_1_over_k']:.5f} | m_k/m_{{k-1}}={r_str} <= lam_max={m['lam_max_exact']:.5f}")
    print(f"=== TRACK 5: Operator-Norm Convergence ||K_8 - K_6||_op = {op_norm_diff:.4f} ===")
    print(f"[Probe 592] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
