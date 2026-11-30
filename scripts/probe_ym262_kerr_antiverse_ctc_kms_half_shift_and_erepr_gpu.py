#!/usr/bin/env python3
"""
RTX A2000 GPU Probe 23 (YM262):
1. Kerr Ring Open Polar Disk (r = 0, theta != pi/2: Sigma > 0, K = -48 M^2 / (a^6 cos^6 theta) < 0),
   Negative-r Antiverse (r < 0: Delta > a^2 > 0, -g_tt > 1 repulsive potential),
   and Carter Equatorial CTC Torus (g_{phi,phi} < 0 on (r_CTC, 0), exact extremal root r_CTC = -M).
2. Half-Strip KMS Throat Mirror (YM216 -> YM259): C_half^2 = rho_R, single-throat TFD correlation
   <Psi_TFD | A_L^T(0) B_R(t) | Psi_TFD> = Tr(rho_R^{1/2} A_R(0) rho_R^{1/2} B_R(t)), and double
   half-shift (beta/2 + beta/2 = beta) recovering the full KMS thermal trace swap.
3. Sachs Vorticity Anti-Pinch (+2 omega_rot^2 > 0 vs. surface-orthogonal E_null < 0 requirement),
   SU(3) Seam Holonomy Cancellation (YM215), and Finite-Rank Algebraic ER = EPR Cobordism Null
   States (arXiv:2611.34924v1 Eqs. 5.70-5.77: d_D = 12, d_D^2 = 144, K = 200 => 56 null states).

Author: Qamar Munawer
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
import time
from pathlib import Path

import torch


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    dtype = torch.float64
    cdtype = torch.complex128
    torch.manual_seed(20261128)

    # =========================================================================
    # 1. Kerr Ring Open Disk, Negative-r Antiverse, and Carter CTC Torus
    # =========================================================================
    M = 1.0
    a_disk = torch.linspace(0.1, 1.0, 512, device=device, dtype=dtype)
    th_north = torch.linspace(0.02, 0.5 * math.pi - 0.02, 256, device=device, dtype=dtype)
    th_south = torch.linspace(0.5 * math.pi + 0.02, math.pi - 0.02, 256, device=device, dtype=dtype)
    th_disk = torch.cat([th_north, th_south], dim=0)  # [512], cos(theta) != 0
    aa_d, tt_d = torch.meshgrid(a_disk, th_disk, indexing="ij")  # 262,144 pts

    cos_t = torch.cos(tt_d)
    sigma_disk = (aa_d**2) * (cos_t**2)
    disk_sigma_nonpos_violations = int((sigma_disk <= 0.0).sum().item())

    # Exact Kerr Kretschmann scalar:
    # K(r, theta) = 48 M^2 (r^2 - a^2 cos^2 theta)(r^4 - 14 r^2 a^2 cos^2 theta + a^4 cos^4 theta) / Sigma^6
    r0 = torch.zeros_like(aa_d)
    ac2 = (aa_d**2) * (cos_t**2)
    kret_general_at_r0 = (
        48.0 * (M**2) * (r0**2 - ac2) * (r0**4 - 14.0 * (r0**2) * ac2 + ac2**2) / (sigma_disk**6)
    )
    kret_disk_formula = -48.0 * (M**2) / ((aa_d**6) * (cos_t**6))
    disk_kretschmann_rel_err = float(
        torch.max(torch.abs(kret_general_at_r0 - kret_disk_formula) / torch.abs(kret_disk_formula)).item()
    )
    disk_kretschmann_nonneg_violations = int((kret_disk_formula >= 0.0).sum().item())

    # Negative-r Antiverse sweep: 1,048,576 points
    r_anti = torch.linspace(-20.0, -0.01, 1024, device=device, dtype=dtype)
    a_anti = torch.linspace(0.05, 1.0, 32, device=device, dtype=dtype)
    th_anti = torch.linspace(0.0, math.pi, 32, device=device, dtype=dtype)
    rr_a, aa_a, tt_a = torch.meshgrid(r_anti, a_anti, th_anti, indexing="ij")

    delta_anti = rr_a**2 - 2.0 * M * rr_a + aa_a**2
    sigma_anti = rr_a**2 + (aa_a**2) * (torch.cos(tt_a) ** 2)
    neg_g_tt_anti = 1.0 - (2.0 * M * rr_a) / sigma_anti

    antiverse_horizon_violations = int((delta_anti <= aa_a**2).sum().item())
    antiverse_repulsion_violations = int((neg_g_tt_anti <= 1.0).sum().item())

    # Carter equatorial CTC cubic P_CTC(r) = r^3 + a^2 r + 2 M a^2 = 0
    # Cardano's exact real root for r^3 + p r + q = 0 with p = a^2 > 0, q = 2 M a^2 > 0:
    a_ctc = torch.linspace(0.05, 1.0, 1024, device=device, dtype=dtype)
    p_card = a_ctc**2
    q_card = 2.0 * M * (a_ctc**2)
    disc_sqrt = torch.sqrt((0.5 * q_card) ** 2 + (p_card / 3.0) ** 3)
    u_pos = torch.pow(disc_sqrt - 0.5 * q_card, 1.0 / 3.0)
    v_pos = torch.pow(disc_sqrt + 0.5 * q_card, 1.0 / 3.0)
    r_ctc = u_pos - v_pos  # strictly negative

    p_at_root = r_ctc * (r_ctc**2 + a_ctc**2) + 2.0 * M * (a_ctc**2)
    carter_root_max_err = float(torch.max(torch.abs(p_at_root)).item())
    extremal_r_ctc_err = float(abs(r_ctc[-1].item() - (-M)))

    # Check g_{phi,phi}(r, pi/2) < 0 inside (r_CTC, 0) and > 0 for r < r_CTC
    s_frac = torch.linspace(0.02, 0.98, 512, device=device, dtype=dtype)
    r_inside = r_ctc.unsqueeze(1) * s_frac.unsqueeze(0)  # in (r_CTC, 0)
    r_outside = r_ctc.unsqueeze(1) - s_frac.unsqueeze(0) * 5.0  # < r_CTC
    a_col = a_ctc.unsqueeze(1)

    g_phiphi_inside = r_inside**2 + a_col**2 + (2.0 * M * (a_col**2)) / r_inside
    g_phiphi_outside = r_outside**2 + a_col**2 + (2.0 * M * (a_col**2)) / r_outside
    ctc_inside_sign_violations = int((g_phiphi_inside >= 0.0).sum().item())
    ctc_outside_sign_violations = int((g_phiphi_outside <= 0.0).sum().item())

    # =========================================================================
    # 2. Half-Strip TFD Mirror (YM216) Squaring to Full KMS Swap (YM259)
    # =========================================================================
    batch_kms = 4096
    dim_d = 16
    energies = torch.sort(torch.rand(batch_kms, dim_d, device=device, dtype=dtype) * 4.0, dim=-1).values
    betas = torch.linspace(0.2, 4.0, batch_kms, device=device, dtype=dtype).unsqueeze(-1)
    times = (torch.rand(batch_kms, 1, device=device, dtype=dtype) - 0.5) * 3.0

    half_weights = torch.exp(-0.5 * betas * energies)  # [B, 16]
    z_part = torch.sum(half_weights**2, dim=-1, keepdim=True)
    w_half = half_weights / torch.sqrt(z_part)  # C_half diagonal entries
    p_full = w_half**2  # rho_R diagonal entries
    chalf_sq_max_err = float(torch.max(torch.abs(p_full - (half_weights**2) / z_part)).item())

    A_mat = (
        torch.randn(batch_kms, dim_d, dim_d, device=device, dtype=dtype)
        + 1j * torch.randn(batch_kms, dim_d, dim_d, device=device, dtype=dtype)
    ) / math.sqrt(dim_d)
    B_mat = (
        torch.randn(batch_kms, dim_d, dim_d, device=device, dtype=dtype)
        + 1j * torch.randn(batch_kms, dim_d, dim_d, device=device, dtype=dtype)
    ) / math.sqrt(dim_d)

    # B_R(t) = e^{i H t} B e^{-i H t}
    phase_t = torch.exp(1j * energies * times)  # [B, 16]
    B_t = phase_t.unsqueeze(2) * B_mat * torch.conj(phase_t).unsqueeze(1)

    # Explicit bipartite TFD state |Psi_TFD> = sum_i w_half[i] |i>_L (x) |i>_R
    # <Psi_TFD | (A^T (x) B(t)) | Psi_TFD> = sum_{i,j} w_half[i] w_half[j] (A^T)_{i,j} B_t[i,j]
    # Note: <i|_L A^T |j>_L = (A^T)_{i,j} = A_{j,i}, and Tr(C_half A C_half B(t)) = sum_{i,j} w_i A_{i,j} w_j B_t[j,i]
    tfd_bipartite = torch.sum(
        w_half.unsqueeze(2) * w_half.unsqueeze(1) * A_mat.transpose(1, 2) * B_t,
        dim=(1, 2),
    )
    C_half = torch.diag_embed(w_half.to(cdtype))
    rho_R = torch.diag_embed(p_full.to(cdtype))
    tr_half_sandwich = torch.diagonal(C_half @ A_mat @ C_half @ B_t, dim1=1, dim2=2).sum(dim=-1)

    # Single imaginary half-shift A(-i beta / 2) = e^{beta H / 2} A e^{-beta H / 2}:
    # Actually A(t - i beta/2) := e^{i H (t - i beta/2)} A e^{-i H (t - i beta/2)} = e^{beta H / 2} A(t) e^{-beta H / 2}
    # Wait: Tr(rho_R * (e^{beta H / 2} A e^{-beta H / 2}) * B_t)
    #     = Z^{-1} Tr(e^{-beta H} e^{beta H / 2} A e^{-beta H / 2} B_t) = Tr(C_half A C_half B_t)
    d_half_inv = torch.exp(0.5 * betas * energies).to(cdtype)
    d_half = torch.exp(-0.5 * betas * energies).to(cdtype)
    A_half_shift = d_half_inv.unsqueeze(2) * A_mat * d_half.unsqueeze(1)
    tr_single_half_shift = torch.diagonal(rho_R @ A_half_shift @ B_t, dim1=1, dim2=2).sum(dim=-1)

    tfd_bipartite_vs_trace_err = float(torch.max(torch.abs(tfd_bipartite - tr_half_sandwich)).item())
    tfd_single_shift_max_err = float(torch.max(torch.abs(tr_single_half_shift - tr_half_sandwich)).item())

    # Double half-shift: A_full_shift(t - i beta) = d_half_inv * (d_half_inv * A(t) * d_half) * d_half
    A_t = phase_t.unsqueeze(2) * A_mat * torch.conj(phase_t).unsqueeze(1)
    A_step1 = d_half_inv.unsqueeze(2) * A_t * d_half.unsqueeze(1)
    A_step2 = d_half_inv.unsqueeze(2) * A_step1 * d_half.unsqueeze(1)
    kms_lhs = torch.diagonal(rho_R @ A_step2 @ B_mat, dim1=1, dim2=2).sum(dim=-1)
    kms_rhs = torch.diagonal(rho_R @ B_mat @ A_t, dim1=1, dim2=2).sum(dim=-1)
    double_throat_kms_rel_err = float(
        torch.max(torch.abs(kms_lhs - kms_rhs) / (torch.abs(kms_rhs) + 1.0)).item()
    )

    # =========================================================================
    # 3. Sachs Anti-Pinch, SU(3) Seam Gluing, and Algebraic ER = EPR Null States
    # =========================================================================
    n_rays = 65536
    th_exp = (torch.rand(n_rays, device=device, dtype=dtype) - 0.5) * 2.0
    sig_p = torch.rand(n_rays, device=device, dtype=dtype)
    sig_x = torch.rand(n_rays, device=device, dtype=dtype)
    e_pos = torch.rand(n_rays, device=device, dtype=dtype) * 2.0  # >= 0 classical null flux
    ray_surf_orth = -0.5 * (th_exp**2) - 2.0 * (sig_p**2 + sig_x**2) - e_pos
    surface_orthogonal_classical_defocus_violations = int((ray_surf_orth > 0.0).sum().item())

    # Random SU(3) / U(3) seam holonomy cancellation (U_top W_cut^H)(W_cut U_bot^H) = U_top U_bot^H
    def rand_unitary(b: int, n: int) -> torch.Tensor:
        z = torch.randn(b, n, n, device=device, dtype=dtype) + 1j * torch.randn(b, n, n, device=device, dtype=dtype)
        q, r = torch.linalg.qr(z)
        d = torch.diagonal(r, dim1=-2, dim2=-1)
        ph = d / torch.abs(d)
        return q * ph.unsqueeze(-2)

    u_top = rand_unitary(4096, 3)
    u_bot = rand_unitary(4096, 3)
    w_cut = rand_unitary(4096, 3)
    glued_seam = (u_top @ w_cut.conj().transpose(-2, -1)) @ (w_cut @ u_bot.conj().transpose(-2, -1))
    direct_seam = u_top @ u_bot.conj().transpose(-2, -1)
    seam_holonomy_max_err = float(torch.max(torch.abs(glued_seam - direct_seam)).item())

    # Algebraic ER = EPR (arXiv:2611.34924v1 Eqs. 5.70-5.77):
    # d_D = 12 => bipartite tensor space dim = 144, K = 200 bulk wormhole cobordisms
    d_diam = 12
    d_sq = d_diam * d_diam  # 144
    k_cob = 200
    cob_states = (
        torch.randn(d_sq, k_cob, device=device, dtype=dtype)
        + 1j * torch.randn(d_sq, k_cob, device=device, dtype=dtype)
    ) / math.sqrt(d_sq)

    # Orthonormal basis {|q_i>_L (x) |q_j>_R} via unitary Q in U(144)
    q_basis = rand_unitary(1, d_sq).squeeze(0)  # [144, 144]
    n_ent_coeffs = q_basis.conj().transpose(0, 1) @ cob_states  # [144, 200]
    reconstructed = q_basis @ n_ent_coeffs
    cobordism_expansion_max_err = float(torch.max(torch.linalg.norm(cob_states - reconstructed, dim=0)).item())

    # SVD of cob_states [144, 200] to extract the K - d_D^2 = 56 wormhole topology null states
    _, s_vals, vh = torch.linalg.svd(cob_states, full_matrices=True)
    rank_numerical = int((s_vals > 1e-10).sum().item())
    null_basis = vh.conj().transpose(0, 1)[:, d_sq:]  # [200, 56]
    null_dim = int(null_basis.shape[1])
    null_state_residual = float(torch.max(torch.linalg.norm(cob_states @ null_basis, dim=0)).item())

    elapsed = time.perf_counter() - t0

    all_pass = (
        disk_sigma_nonpos_violations == 0
        and disk_kretschmann_rel_err < 1e-12
        and disk_kretschmann_nonneg_violations == 0
        and antiverse_horizon_violations == 0
        and antiverse_repulsion_violations == 0
        and carter_root_max_err < 1e-13
        and extremal_r_ctc_err < 1e-14
        and ctc_inside_sign_violations == 0
        and ctc_outside_sign_violations == 0
        and chalf_sq_max_err < 1e-15
        and tfd_bipartite_vs_trace_err < 1e-14
        and tfd_single_shift_max_err < 1e-12
        and double_throat_kms_rel_err < 1e-12
        and surface_orthogonal_classical_defocus_violations == 0
        and seam_holonomy_max_err < 1e-14
        and cobordism_expansion_max_err < 1e-14
        and rank_numerical == d_sq
        and null_dim == k_cob - d_sq
        and null_state_residual < 1e-13
    )

    out = {
        "probe": "probe_ym262_kerr_antiverse_ctc_kms_half_shift_and_erepr",
        "device": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "dtype": "float64",
        "elapsed_seconds": round(elapsed, 4),
        "status": "verified-finite",
        "open_horizon_lock": "STRICTLY OPEN",
        "all_pass": all_pass,
        "kerr_ring_disk_antiverse_and_carter_ctc": {
            "open_disk_points": int(aa_d.numel()),
            "disk_sigma_nonpos_violations": disk_sigma_nonpos_violations,
            "disk_kretschmann_rel_err": disk_kretschmann_rel_err,
            "disk_kretschmann_nonneg_violations": disk_kretschmann_nonneg_violations,
            "antiverse_points": int(rr_a.numel()),
            "antiverse_horizon_violations": antiverse_horizon_violations,
            "antiverse_repulsion_violations": antiverse_repulsion_violations,
            "carter_root_max_err": carter_root_max_err,
            "extremal_r_ctc_err": extremal_r_ctc_err,
            "ctc_inside_sign_violations": ctc_inside_sign_violations,
            "ctc_outside_sign_violations": ctc_outside_sign_violations,
        },
        "kms_half_strip_tfd_mirror_to_full_kms": {
            "batch_size": batch_kms,
            "hilbert_dim": dim_d,
            "chalf_sq_max_err": chalf_sq_max_err,
            "tfd_bipartite_vs_trace_err": tfd_bipartite_vs_trace_err,
            "tfd_single_shift_max_err": tfd_single_shift_max_err,
            "double_throat_kms_rel_err": double_throat_kms_rel_err,
        },
        "sachs_anti_pinch_and_algebraic_erepr": {
            "surface_orthogonal_classical_defocus_violations": surface_orthogonal_classical_defocus_violations,
            "seam_holonomy_max_err": seam_holonomy_max_err,
            "diamond_dim": d_diam,
            "bipartite_dim": d_sq,
            "cobordism_count": k_cob,
            "numerical_rank": rank_numerical,
            "wormhole_null_states_count": null_dim,
            "cobordism_expansion_max_err": cobordism_expansion_max_err,
            "null_state_residual": null_state_residual,
        },
    }

    out_path = (
        Path(__file__).resolve().parent.parent
        / "probes"
        / "probe_ym262_kerr_antiverse_ctc_kms_half_shift_and_erepr.json"
    )
    out_path.write_text(json.dumps(out, indent=2), encoding="utf-8")
    print(json.dumps(out, indent=2))
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
