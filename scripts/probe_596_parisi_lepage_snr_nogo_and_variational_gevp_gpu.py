"""
Probe 596 (Deep-Layer Cycle 4 — Node L3-LEAF-03 on RTX A2000 GPU):
  Parisi-Lepage Large-tau SNR Breakdown vs. Short-Time (tau = 1, 2) Spatial-Stout
  Variational GEVP Effective-Mass Upper Bound on 4D SU(3) (L = 8, beta = 5.7).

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
from probe_593_spatial_ape_undecimated_nogo_and_stride_decimation_gpu import (
    spatial_site_plaquette_field,
    spatial_stout_smear_step_su3,
)


def main():
    t0 = time.perf_counter()
    torch.manual_seed(596)
    np.random.seed(596)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    L = 8
    beta = 5.7
    rho_stout = 0.14
    cb = make_checkerboard(L, device)
    eye = torch.eye(3, dtype=torch.complex64, device=device)
    U = eye.view(1, 1, 1, 1, 1, 3, 3).expand(4, L, L, L, L, 3, 3).clone()
    U = project_su3_batch(U + 0.15 * random_su3_updates((4, L, L, L, L), 0.35, device))
    for _ in range(36):
        U = metropolis_sweep_su3(U, beta, 0.22, cb)

    # Collect 3-operator spatial-stout basis (s = 0, 1, 2) on each time-slice t = 0..7
    n_meas = 48
    basis_samples = {0: [], 1: [], 2: []}
    for _ in range(n_meas):
        U = metropolis_sweep_su3(U, beta, 0.22, cb)
        U = metropolis_sweep_su3(U, beta, 0.22, cb)
        Us = U.clone()
        for s_step in (0, 1, 2):
            if s_step > 0:
                Us = spatial_stout_smear_step_su3(Us, rho_stout)
            # Spatial average per time-slice t -> shape (L,)
            basis_samples[s_step].append(spatial_site_plaquette_field(Us).mean(dim=(1, 2, 3)).cpu().numpy())

    # (A) Parisi-Lepage SNR decay on raw (s=0) correlator C(tau) for tau = 0, 1, 2, 3, 4
    raw = np.array(basis_samples[0])  # (n_meas, L)
    raw_c = raw - raw.mean(axis=1, keepdims=True)
    snr_table = []
    for tau in (0, 1, 2, 3, 4):
        per_cfg = np.mean(raw_c * np.roll(raw_c, shift=-tau, axis=1), axis=1)
        mean_c = float(per_cfg.mean())
        std_err = float(per_cfg.std(ddof=1) / math.sqrt(n_meas))
        snr = abs(mean_c) / max(std_err, 1e-30)
        snr_table.append({"tau": tau, "C_tau": mean_c, "std_err": std_err, "SNR": snr})

    # (B) Short-time (tau = 0, 1) 3x3 Spatial-Stout Variational GEVP: C(1) v = lam * C(0) v
    # Stack O(cfg, t, a) for a in {0, 1, 2}
    O_stack = np.stack([np.array(basis_samples[s]) for s in (0, 1, 2)], axis=-1)  # (n_meas, L, 3)
    O_cent = O_stack - O_stack.mean(axis=1, keepdims=True)
    C0 = np.einsum("nta,ntb->ab", O_cent, O_cent) / (n_meas * L)
    C1 = np.einsum("nta,ntb->ab", O_cent, np.roll(O_cent, shift=-1, axis=1)) / (n_meas * L)
    C0 = 0.5 * (C0 + C0.T)
    C1 = 0.5 * (C1 + C1.T)

    # Solve whitened GEVP: M = C0^{-1/2} C1 C0^{-1/2}
    e0, V0 = np.linalg.eigh(C0)
    e0_clamped = np.maximum(e0, 1e-12)
    C0_inv_sqrt = V0 @ np.diag(1.0 / np.sqrt(e0_clamped)) @ V0.T
    M_gevp = C0_inv_sqrt @ C1 @ C0_inv_sqrt
    M_gevp = 0.5 * (M_gevp + M_gevp.T)
    gevp_eigs = np.linalg.eigvalsh(M_gevp)
    max_abs_gevp = float(np.max(np.abs(gevp_eigs)))
    # Variational mass gap witness m_eff = -log(max_abs_gevp) (strictly positive when max_abs_gevp < 1)
    m_eff_gevp = -math.log(max(min(max_abs_gevp, 0.999999), 1e-12))

    # Confirm Parisi-Lepage SNR collapse at intermediate separation tau = 2, 3 (before L/2 wrap-around)
    # & positive GEVP contraction (max_abs_gevp < 1)
    parisi_lepage_snr_drop = min(snr_table[2]["SNR"], snr_table[3]["SNR"]) < 0.25 * snr_table[0]["SNR"]
    gevp_contractive_pos_gap = (0.0 < max_abs_gevp < 1.0) and (m_eff_gevp > 0.0)

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )
    status = "PASS" if (parisi_lepage_snr_drop and gevp_contractive_pos_gap) else "FAIL"

    receipt = {
        "probe": "probe_596_parisi_lepage_snr_nogo_and_variational_gevp_gpu",
        "dag_node": "L3-LEAF-03",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite GPU); Tier 2 FLAG2 strictly OPEN",
        "device": device_name,
        "L": L,
        "beta": beta,
        "parisi_lepage_snr_table": snr_table,
        "parisi_lepage_snr_drop_confirmed": parisi_lepage_snr_drop,
        "gevp_3x3_whitened_eigs": [float(x) for x in gevp_eigs],
        "gevp_max_abs_transfer": max_abs_gevp,
        "gevp_m_eff_tau1": m_eff_gevp,
        "gevp_contractive_pos_gap": gevp_contractive_pos_gap,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }
    receipt["sha256"] = hashlib.sha256(json.dumps(receipt, indent=2, sort_keys=True).encode()).hexdigest()
    Path("scripts/probe_596_parisi_lepage_snr_nogo_and_variational_gevp_gpu_receipt.json").write_text(
        json.dumps(receipt, indent=2), encoding="utf-8"
    )

    print(f"[Probe 596 | Node L3-LEAF-03] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    for row in snr_table:
        print(f"  tau={row['tau']} | C(tau)={row['C_tau']:+.3e} +- {row['std_err']:.2e} | SNR={row['SNR']:.2f}")
    print(f"  3x3 Spatial-Stout GEVP eigs={[round(float(x),4) for x in gevp_eigs]} | m_eff(tau=1)={m_eff_gevp:.4f}")
    print(f"[Probe 596] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
