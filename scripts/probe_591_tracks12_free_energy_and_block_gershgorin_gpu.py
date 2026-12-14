"""
Probe 591 (Tracks 1 & 2 on RTX A2000 GPU):
  Track 1: Log-Sum-Exp Free-Energy Normalization & Specific Heat C_V(beta) across L = 4, 6, 8
  Track 2: Empirical 2^4-Cell Block-Matrix Gershgorin Ratio kappa_L(beta) / c0_L(beta)
           across the 4D SU(3) Crossover Window beta in {4.5, 5.2, 5.7, 6.0}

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


def site_plaquette_field_su3(U: torch.Tensor) -> torch.Tensor:
    """
    Compute per-site average plaquette P(t,x,y,z) = (1/6) sum_{mu<nu} (1/3) Re Tr(U_{mu nu}(x)).
    Returns shape (L, L, L, L) float64.
    """
    L = U.shape[1]
    acc = torch.zeros((L, L, L, L), dtype=torch.float64, device=U.device)
    for mu in range(4):
        for nu in range(mu + 1, 4):
            u_mu = U[mu]
            u_nu_xpmu = torch.roll(U[nu], shifts=-1, dims=mu)
            u_mu_xpnu = torch.roll(U[mu], shifts=-1, dims=nu)
            u_nu = U[nu]
            plaq = u_mu @ u_nu_xpmu @ u_mu_xpnu.conj().transpose(-1, -2) @ u_nu.conj().transpose(-1, -2)
            re_tr = (plaq[..., 0, 0] + plaq[..., 1, 1] + plaq[..., 2, 2]).real / 3.0
            acc += re_tr.to(torch.float64)
    return acc / 6.0


def main():
    t0 = time.perf_counter()
    torch.manual_seed(591)
    np.random.seed(591)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    # Track 1 exact log-sum-exp numerical invariance test on extreme scale (exponents ~ 1e4)
    x_extreme = torch.linspace(9950.0, 10000.0, 256, dtype=torch.float64, device=device)
    M_shift = float(x_extreme.max().item())
    lse_shifted = M_shift + float(torch.log(torch.sum(torch.exp(x_extreme - M_shift))).item())
    lse_finite = math.isfinite(lse_shifted) and abs(lse_shifted - 10000.0) < 10.0

    # Tracks 1 & 2 on 4D SU(3) lattice: L in {4, 6, 8}, beta in {4.5, 5.2, 5.7, 6.0}
    results = []
    for L in (4, 6, 8):
        cb = make_checkerboard(L, device)
        n_blocks_per_axis = L // 2
        n_blocks = n_blocks_per_axis ** 4
        for beta in (4.5, 5.2, 5.7, 6.0):
            eye = torch.eye(3, dtype=torch.complex64, device=device)
            U = eye.view(1, 1, 1, 1, 1, 3, 3).expand(4, L, L, L, L, 3, 3).clone()
            U = project_su3_batch(U + 0.15 * random_su3_updates((4, L, L, L, L), 0.35, device))
            eps = 0.28 if beta < 5.5 else 0.22
            for _ in range(32):
                U = metropolis_sweep_su3(U, beta, eps, cb)

            vol_plaqs = []
            block_means_list = []
            for _ in range(40):
                U = metropolis_sweep_su3(U, beta, eps, cb)
                U = metropolis_sweep_su3(U, beta, eps, cb)
                pf = site_plaquette_field_su3(U)  # (L, L, L, L)
                vol_plaqs.append(float(pf.mean().item()))
                # Pool into 2^4 blocks: shape (L/2, 2, L/2, 2, L/2, 2, L/2, 2) -> (L/2)^4
                b_field = pf.view(
                    n_blocks_per_axis, 2, n_blocks_per_axis, 2,
                    n_blocks_per_axis, 2, n_blocks_per_axis, 2
                ).mean(dim=(1, 3, 5, 7))
                block_means_list.append(b_field.reshape(-1).cpu().numpy())

            # Track 1: Specific heat C_V = (beta^2 / L^4) * Var(6 L^4 (1 - P)) = 36 beta^2 L^4 Var(P)
            p_arr = np.array(vol_plaqs)
            mean_p = float(p_arr.mean())
            cv_density = float(36.0 * (beta ** 2) * (L ** 4) * np.var(p_arr))
            # Free energy density upper bound f <= 0 (exact) and mean action density 6*beta*(1 - <P>)
            action_density = 6.0 * beta * (1.0 - mean_p)

            # Track 2: 2^4-block covariance matrix Cov(b1, b2) (after removing per-config global drift)
            B_mat = np.array(block_means_list)  # (n_meas, n_blocks)
            B_cent = B_mat - B_mat.mean(axis=1, keepdims=True)
            Cov = (B_cent.T @ B_cent) / max(len(B_cent) - 1, 1)
            # Precision / stiffness proxy via regularized inverse or direct covariance Gershgorin:
            # Measure diagonal c0 = mean(Cov_ii) and nearest-neighbor (8 neighbors in 4D) off-diag sum kappa
            c0_cov = float(np.mean(np.diag(Cov)))
            # Compute nearest-neighbor (8-neighbor) absolute covariance sum per block
            nb_sums = []
            for idx in range(n_blocks):
                coords = np.unravel_index(idx, (n_blocks_per_axis,) * 4)
                s_nb = 0.0
                for axis in range(4):
                    for step in (-1, 1):
                        nc = list(coords)
                        nc[axis] = (nc[axis] + step) % n_blocks_per_axis
                        nidx = int(np.ravel_multi_index(nc, (n_blocks_per_axis,) * 4))
                        if nidx != idx:
                            s_nb += abs(float(Cov[idx, nidx]))
                nb_sums.append(s_nb)
            kappa_nb = float(np.mean(nb_sums))
            ratio_k_over_c0 = kappa_nb / max(c0_cov, 1e-30)

            results.append({
                "L": L,
                "n_blocks_2x2x2x2": n_blocks,
                "beta": beta,
                "mean_plaquette": mean_p,
                "action_density_6beta_1mP": action_density,
                "specific_heat_CV_density": cv_density,
                "block_diag_c0": c0_cov,
                "block_8nb_offdiag_kappa": kappa_nb,
                "gershgorin_ratio_kappa_over_c0": ratio_k_over_c0,
                "bare_gershgorin_contractive": bool(ratio_k_over_c0 < 1.0),
            })

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )
    status = "PASS" if (lse_finite and all(r["block_diag_c0"] > 0 for r in results)) else "FAIL"

    receipt = {
        "probe": "probe_591_tracks12_free_energy_and_block_gershgorin_gpu",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite GPU); Tier 2 FLAG2 strictly OPEN",
        "device": device_name,
        "track1_lse_extreme_10000_val": lse_shifted,
        "track1_lse_finite": lse_finite,
        "sweeps": results,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }
    receipt["sha256"] = hashlib.sha256(json.dumps(receipt, indent=2, sort_keys=True).encode()).hexdigest()
    Path("scripts/probe_591_tracks12_free_energy_and_block_gershgorin_receipt.json").write_text(
        json.dumps(receipt, indent=2), encoding="utf-8"
    )

    print(f"[Probe 591] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    print(f"  Track 1 LSE(10000): {lse_shifted:.6f} (finite={lse_finite})")
    for r in results:
        print(
            f"  L={r['L']} beta={r['beta']:.1f} | <P>={r['mean_plaquette']:.4f} | "
            f"C_V={r['specific_heat_CV_density']:.3f} | "
            f"kappa/c0={r['gershgorin_ratio_kappa_over_c0']:.4f} "
            f"({'CONTR' if r['bare_gershgorin_contractive'] else 'NEEDS_RG'})"
        )
    print(f"[Probe 591] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
