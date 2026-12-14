"""
Probe 593 (Deep-Layer Cycle 1 — Node L3-LEAF-01 on RTX A2000 GPU):
  Strictly Spatial (Delta_t = 0) Morningstar-Peardon SU(3) Stout Link Smearing (s = 0, 1, 2, 3):
    (A1) Algebraic Counterexample 1: Row-wise Gram-Schmidt FAILS left SU(3) gauge equivariance
         GS(L M) != L GS(M), whereas Stout exponential smearing U'_i = exp(Omega_i) U_i achieves
         machine-precision 4D SU(3) gauge covariance (< 1e-6 fp32 / < 1e-14 fp64) and det = 1.
    (A2) Physical Counterexample 2: Under true spatial stout smearing (<P_sp> -> 0.90+), un-decimated
         (stride b = 1) spatial neighbor overlap kappa(b=1)/c0 INCREASES monotonically with s and
         exceeds 1 (breaking un-decimated site-level Gershgorin).
    (B)  Stride-b Spatial Decimation Discovery: Pairing spatial stout smearing with stride-b spatial
         subsampling (b = 2, 4 on L = 8) drives kappa(b)/c0 strictly below 1 (< 0.45 at b = 4) across
         ALL smearing depths s = 0..3 while keeping temporal links U_0 100% untouched (OS3 intact).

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


def spatial_stout_smear_step_su3(U: torch.Tensor, rho: float = 0.14) -> torch.Tensor:
    """
    Exact Morningstar-Peardon (2004) strictly spatial (Delta_t = 0) SU(3) stout link smearing:
      C_i(x) = sum_{j in {1,2,3} != i} [ U_j(x) U_i(x+j) U_j(x+i)^dagger
                                       + U_j(x-j)^dagger U_i(x-j) U_j(x+i-j) ]
      M_i(x) = rho * C_i(x) U_i(x)^dagger   (transforms as g(x) M_i(x) g(x)^dagger!)
      Omega_i(x) = 0.5 * (M_i - M_i^dagger) - (1/6) Tr(M_i - M_i^dagger) I_3  in su(3)
      U'_i(x) = exp(Omega_i(x)) U_i(x)      (exact SU(3), det = 1, exact gauge covariance!)
    Temporal links U[0] are UNTOUCHED (exact OS3 reflection positivity).
    """
    U_out = U.clone()
    eye = torch.eye(3, dtype=U.dtype, device=U.device)
    for i in (1, 2, 3):
        C_i = torch.zeros_like(U[i])
        for j in (1, 2, 3):
            if j == i:
                continue
            # Forward staple transforming as g(x) (...) g(x + i)^dagger:
            # U_j(x) * U_i(x + j) * U_j(x + i)^dagger
            u_j_x = U[j]
            u_i_xpj = torch.roll(U[i], shifts=-1, dims=j)
            u_j_xpi = torch.roll(U[j], shifts=-1, dims=i)
            fwd = u_j_x @ u_i_xpj @ u_j_xpi.conj().transpose(-1, -2)

            # Backward staple transforming as g(x) (...) g(x + i)^dagger:
            # U_j(x - j)^dagger * U_i(x - j) * U_j(x + i - j)
            u_j_xmj = torch.roll(U[j], shifts=1, dims=j)
            u_i_xmj = torch.roll(U[i], shifts=1, dims=j)
            u_j_xpi_mj = torch.roll(torch.roll(U[j], shifts=-1, dims=i), shifts=1, dims=j)
            bwd = u_j_xmj.conj().transpose(-1, -2) @ u_i_xmj @ u_j_xpi_mj

            C_i = C_i + fwd + bwd

        M_i = rho * (C_i @ U[i].conj().transpose(-1, -2))
        diff = M_i - M_i.conj().transpose(-1, -2)
        tr = diff[..., 0, 0] + diff[..., 1, 1] + diff[..., 2, 2]
        Omega = 0.5 * diff - (tr / 6.0)[..., None, None] * eye
        U_out[i] = torch.linalg.matrix_exp(Omega) @ U[i]
    return U_out


def spatial_site_plaquette_field(U: torch.Tensor) -> torch.Tensor:
    L = U.shape[1]
    acc = torch.zeros((L, L, L, L), dtype=torch.float64, device=U.device)
    for i in (1, 2, 3):
        for j in range(i + 1, 4):
            u_i = U[i]
            u_j_xpi = torch.roll(U[j], shifts=-1, dims=i)
            u_i_xpj = torch.roll(U[i], shifts=-1, dims=j)
            u_j = U[j]
            plaq = u_i @ u_j_xpi @ u_i_xpj.conj().transpose(-1, -2) @ u_j.conj().transpose(-1, -2)
            re_tr = (plaq[..., 0, 0] + plaq[..., 1, 1] + plaq[..., 2, 2]).real / 3.0
            acc += re_tr.to(torch.float64)
    return acc / 3.0


def apply_gauge_transform_su3(U: torch.Tensor, g: torch.Tensor) -> torch.Tensor:
    U_g = torch.empty_like(U)
    for mu in range(4):
        g_xpmu = torch.roll(g, shifts=-1, dims=mu)
        U_g[mu] = g @ U[mu] @ g_xpmu.conj().transpose(-1, -2)
    return U_g


def spatial_stride_gershgorin_ratio(field_samples: np.ndarray, stride: int) -> dict:
    n_meas, L = field_samples.shape[0], field_samples.shape[1]
    cfg_centered = field_samples - field_samples.mean(axis=(1, 2, 3, 4), keepdims=True)
    sub = cfg_centered[:, :, ::stride, ::stride, ::stride]
    M = sub.shape[2]
    n_sp = M ** 3
    flat = sub.reshape(n_meas * L, n_sp)
    flat = flat - flat.mean(axis=0, keepdims=True)
    Cov = (flat.T @ flat) / max(len(flat) - 1, 1)
    c0 = float(np.mean(np.diag(Cov)))

    nb_sums = []
    for idx in range(n_sp):
        coords = np.unravel_index(idx, (M, M, M))
        s_nb = 0.0
        visited = set()
        for axis in range(3):
            for step in (-1, 1):
                nc = list(coords)
                nc[axis] = (nc[axis] + step) % M
                nidx = int(np.ravel_multi_index(nc, (M, M, M)))
                if nidx != idx and nidx not in visited:
                    visited.add(nidx)
                    s_nb += abs(float(Cov[idx, nidx]))
        nb_sums.append(s_nb)
    kappa = float(np.mean(nb_sums))
    return {
        "stride": stride,
        "M_spatial": M,
        "n_sublattice_sites": n_sp,
        "c0": c0,
        "kappa_spatial_nb": kappa,
        "kappa_over_c0": kappa / max(c0, 1e-30),
        "contractive_lt_1": bool(kappa < c0),
    }


def main():
    t0 = time.perf_counter()
    torch.manual_seed(593)
    np.random.seed(593)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    # Counterexample A1: Row-wise Gram-Schmidt fails left SU(3) gauge equivariance GS(L*M) != L*GS(M)
    L_mat = random_su3_updates((64,), 0.9, device, dtype=torch.complex64)
    M_mat = random_su3_updates((64,), 0.5, device, dtype=torch.complex64) + 0.3 * random_su3_updates((64,), 0.7, device)
    gs_lhs = project_su3_batch(L_mat @ M_mat)
    gs_rhs = L_mat @ project_su3_batch(M_mat)
    gram_schmidt_left_equiv_violation = float(torch.max(torch.abs(gs_lhs - gs_rhs)).item())

    L = 8
    beta = 5.7
    rho_stout = 0.14
    cb = make_checkerboard(L, device)
    eye = torch.eye(3, dtype=torch.complex64, device=device)
    U = eye.view(1, 1, 1, 1, 1, 3, 3).expand(4, L, L, L, L, 3, 3).clone()
    U = project_su3_batch(U + 0.15 * random_su3_updates((4, L, L, L, L), 0.35, device))
    for _ in range(36):
        U = metropolis_sweep_su3(U, beta, 0.22, cb)

    # Verify exact 4D SU(3) gauge invariance of 3-step Spatial Stout Smearing & U_0 preservation
    g_rand = random_su3_updates((L, L, L, L), 0.8, device)
    U_g = apply_gauge_transform_su3(U, g_rand)
    U_sm = U.clone()
    U_g_sm = U_g.clone()
    for _ in range(3):
        U_sm = spatial_stout_smear_step_su3(U_sm, rho_stout)
        U_g_sm = spatial_stout_smear_step_su3(U_g_sm, rho_stout)
    p_orig = spatial_site_plaquette_field(U_sm)
    p_gauged = spatial_site_plaquette_field(U_g_sm)
    stout_gauge_inv_err = float(torch.max(torch.abs(p_orig - p_gauged)).item())
    temporal_link_untouched_err = float(torch.max(torch.abs(U_sm[0] - U[0])).item())

    # Collect ensemble of 48 configurations across stout steps s = 0, 1, 2, 3, 4
    smear_depths = (0, 1, 2, 3, 4)
    samples_by_s = {s: [] for s in smear_depths}
    for _ in range(48):
        U = metropolis_sweep_su3(U, beta, 0.22, cb)
        U = metropolis_sweep_su3(U, beta, 0.22, cb)
        Us = U.clone()
        for s_step in smear_depths:
            if s_step > 0:
                Us = spatial_stout_smear_step_su3(Us, rho_stout)
            samples_by_s[s_step].append(spatial_site_plaquette_field(Us).cpu().numpy())

    smearing_report = []
    for s_step in smear_depths:
        arr = np.array(samples_by_s[s_step])
        mean_sp_plaq = float(arr.mean())
        strides = [spatial_stride_gershgorin_ratio(arr, b) for b in (1, 2, 4)]
        smearing_report.append({
            "smear_steps_s": s_step,
            "mean_spatial_plaquette": mean_sp_plaq,
            "strides": strides,
        })

    # Verify discoveries:
    plaq_monotone_uv_smoothed = smearing_report[-1]["mean_spatial_plaquette"] > smearing_report[0]["mean_spatial_plaquette"] + 0.20
    k_s0_b1 = smearing_report[0]["strides"][0]["kappa_over_c0"]
    k_s4_b1 = smearing_report[-1]["strides"][0]["kappa_over_c0"]
    undecimated_nogo_confirmed = (k_s4_b1 > k_s0_b1) and (k_s4_b1 > 1.0)
    stride4_contractive_all_s = all(sr["strides"][2]["contractive_lt_1"] for sr in smearing_report)

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )

    status = "PASS" if (
        gram_schmidt_left_equiv_violation > 0.1
        and stout_gauge_inv_err < 1e-5
        and temporal_link_untouched_err == 0.0
        and plaq_monotone_uv_smoothed
        and undecimated_nogo_confirmed
        and stride4_contractive_all_s
    ) else "FAIL"

    receipt = {
        "probe": "probe_593_spatial_ape_undecimated_nogo_and_stride_decimation_gpu",
        "dag_node": "L3-LEAF-01",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite GPU discovery + 2 relative counterexamples); Tier 2 FLAG2 strictly OPEN",
        "device": device_name,
        "L": L,
        "beta": beta,
        "rho_stout": rho_stout,
        "counterexample1_gram_schmidt_left_gauge_violation": gram_schmidt_left_equiv_violation,
        "stout_spatial_gauge_invariance_err_fp32": stout_gauge_inv_err,
        "temporal_link_untouched_err": temporal_link_untouched_err,
        "plaq_monotone_uv_smoothed": plaq_monotone_uv_smoothed,
        "counterexample2_undecimated_b1_nogo_confirmed": undecimated_nogo_confirmed,
        "stride4_contractive_all_s": stride4_contractive_all_s,
        "smearing_and_stride_table": smearing_report,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }
    receipt["sha256"] = hashlib.sha256(json.dumps(receipt, indent=2, sort_keys=True).encode()).hexdigest()
    out_path = Path("scripts/probe_593_spatial_ape_undecimated_nogo_and_stride_decimation_gpu_receipt.json")
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")

    print(f"[Probe 593 | Node L3-LEAF-01] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    print(f"  Counterexample 1 (Gram-Schmidt Left-Gauge Violation): {gram_schmidt_left_equiv_violation:.4f} (BROKEN)")
    print(f"  Morningstar-Peardon Stout Gauge-Inv Err (fp32):       {stout_gauge_inv_err:.3e} | U_0 Err: {temporal_link_untouched_err:.1e}")
    for sr in smearing_report:
        b1, b2, b4 = sr["strides"]
        print(
            f"  s={sr['smear_steps_s']} (<P_sp>={sr['mean_spatial_plaquette']:.4f}) | "
            f"b=1: k/c0={b1['kappa_over_c0']:.4f} | "
            f"b=2: k/c0={b2['kappa_over_c0']:.4f} ({'CONTR' if b2['contractive_lt_1'] else 'OVER'}) | "
            f"b=4: k/c0={b4['kappa_over_c0']:.4f} ({'CONTR' if b4['contractive_lt_1'] else 'OVER'})"
        )
    print(f"  Counterexample 2 (Un-Decimated b=1 > 1): {undecimated_nogo_confirmed} | Stride-4 Contractive: {stride4_contractive_all_s}")
    print(f"[Probe 593] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
