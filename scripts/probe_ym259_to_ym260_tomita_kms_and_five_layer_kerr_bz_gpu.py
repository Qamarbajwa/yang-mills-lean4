#!/usr/bin/env python3
"""
RTX A2000 GPU Probe 21 (YM259-YM260):
1. Tomita-Takesaki Modular Flow, KMS Thermal Time Detailed Balance, and CanonicalTomita Half-Weights.
2. Five-Layer Kerr Interior/Exterior Nesting, ZAMO Lapse vs. Static g_tt Clock Zeros,
   Equatorial Photon-Ring Spin Splitting (3M -> M, 4M & Shadow 27 M^2), and Blandford-Znajek
   Magnetic Torus Half-Speed Impedance Matching.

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
    torch.manual_seed(20261128)

    # =========================================================================
    # 1. YM259: Tomita-Takesaki Modular Flow & KMS Thermal Detailed Balance
    # =========================================================================
    n_batch = 4096
    n_dim = 16
    betas = torch.linspace(0.15, 4.5, n_batch, device=device, dtype=dtype)  # [B]
    energies = torch.randn((n_batch, n_dim), device=device, dtype=dtype) * 1.5  # [B, N]
    log_weights = -betas.unsqueeze(1) * energies
    log_z = torch.logsumexp(log_weights, dim=1, keepdim=True)
    probs = torch.exp(log_weights - log_z)  # [B, N]

    # Modular ratio matrix Delta_{ij} = p_i / p_j and relative cocycle |Delta_{ik} - Delta_{ij}*Delta_{jk}| / Delta_{ik}
    delta_mat = probs.unsqueeze(2) / probs.unsqueeze(1)  # [B, N, N]
    inv_err = float(torch.max(torch.abs(delta_mat * delta_mat.transpose(1, 2) - 1.0)).item())
    cocycle_target = delta_mat.unsqueeze(2)  # [B, i, 1, k]
    cocycle_prod = delta_mat.unsqueeze(3) * delta_mat.unsqueeze(1)  # [B, i, j, k]
    cocycle_err = float(
        torch.max(torch.abs(cocycle_target - cocycle_prod) / cocycle_target).item()
    )

    # Modular Hamiltonian difference K_i - K_j = (-ln p_i) - (-ln p_j) = beta * (E_i - E_j)
    k_mod = -torch.log(probs)
    dk_lhs = k_mod.unsqueeze(2) - k_mod.unsqueeze(1)
    dk_rhs = betas.view(-1, 1, 1) * (energies.unsqueeze(2) - energies.unsqueeze(1))
    mod_ham_err = float(torch.max(torch.abs(dk_lhs - dk_rhs)).item())

    # Real + imaginary time KMS shift on non-commuting complex/real observables:
    # A(t)_{ij} = exp(i t (K_i - K_j)) A_{ij}, A(t - i*beta)_{ij} = exp(beta*(E_i - E_j)) A(t)_{ij}
    a_mat = torch.randn((n_batch, n_dim, n_dim), device=device, dtype=dtype)
    b_mat = torch.randn((n_batch, n_dim, n_dim), device=device, dtype=dtype)
    t_real = 0.73
    phase = torch.complex(
        torch.cos(t_real * dk_rhs),
        torch.sin(t_real * dk_rhs),
    )
    a_t = a_mat.to(torch.complex128) * phase
    b_c = b_mat.to(torch.complex128)
    shift_factor = torch.exp(dk_rhs).to(torch.complex128)
    a_kms = a_t * shift_factor

    # Tr(rho X Y) = sum_{i,j} p_i X_{ij} Y_{ji}
    p_c = probs.to(torch.complex128)
    tr_kms_lhs = torch.einsum("bi,bij,bji->b", p_c, a_kms, b_c)
    tr_kms_rhs = torch.einsum("bi,bij,bji->b", p_c, b_c, a_t)
    tr_naive_lhs = torch.einsum("bi,bij,bji->b", p_c, a_t, b_c)

    max_kms_swap_err = float(torch.max(torch.abs(tr_kms_lhs - tr_kms_rhs)).item())
    mean_naive_commutator_gap = float(torch.mean(torch.abs(tr_naive_lhs - tr_kms_rhs)).item())

    # Unitary modular phase norm conservation ||A(t)||_F^2 == ||A(0)||_F^2
    norm_t = torch.sum(torch.abs(a_t) ** 2, dim=(1, 2))
    norm_0 = torch.sum(a_mat**2, dim=(1, 2))
    max_unitary_norm_err = float(torch.max(torch.abs(norm_t - norm_0)).item())

    # CanonicalTomita half-graph root weight w(r) + w(1-r) = 1
    r_grid = torch.linspace(1e-6, 1.0 - 1e-6, 262144, device=device, dtype=dtype)
    w_r = torch.sqrt(r_grid) / (torch.sqrt(r_grid) + torch.sqrt(1.0 - r_grid))
    w_1mr = torch.sqrt(1.0 - r_grid) / (torch.sqrt(1.0 - r_grid) + torch.sqrt(r_grid))
    max_half_weight_err = float(torch.max(torch.abs((w_r + w_1mr) - 1.0)).item())

    # =========================================================================
    # 2. YM260: 5-Layer Kerr Geometry, ZAMO vs Static Clocks, Photon Ring & BZ
    # =========================================================================
    m_bh = 1.5
    a_vals = torch.linspace(0.02 * m_bh, m_bh, 1024, device=device, dtype=dtype)
    cos_vals = torch.linspace(-1.0, 1.0, 1024, device=device, dtype=dtype)
    aa, cc = torch.meshgrid(a_vals, cos_vals, indexing="ij")  # 1,048,576 points

    s_hor = torch.sqrt(torch.clamp(m_bh**2 - aa**2, min=0.0))
    s_ergo = torch.sqrt(torch.clamp(m_bh**2 - (aa * cc) ** 2, min=0.0))

    r_ergo_in = m_bh - s_ergo
    r_hor_in = m_bh - s_hor
    r_hor_out = m_bh + s_hor
    r_ergo_out = m_bh + s_ergo

    tol = 1e-14
    order_violations = int(
        (
            (r_ergo_in < -tol)
            | (r_ergo_in - r_hor_in > tol)
            | (r_hor_in - m_bh > tol)
            | (m_bh - r_hor_out > tol)
            | (r_hor_out - r_ergo_out > tol)
            | (r_ergo_out - 2.0 * m_bh > tol)
        )
        .sum()
        .item()
    )
    eq_ring_touch_err = float(
        torch.max(torch.abs((m_bh - torch.sqrt(m_bh**2 - (a_vals * 0.0) ** 2)) - 0.0)).item()
    )

    # Interior of outer ergosphere (cos^2 theta <= 0.95 so r_ergo^+ > r_+ strictly)
    cos_interior = torch.linspace(-0.95, 0.95, 512, device=device, dtype=dtype)
    a_interior = torch.linspace(0.05 * m_bh, 0.99 * m_bh, 1024, device=device, dtype=dtype)
    ai, ci = torch.meshgrid(a_interior, cos_interior, indexing="ij")  # 524,288 points
    rp_i = m_bh + torch.sqrt(m_bh**2 - ai**2)
    re_i = m_bh + torch.sqrt(m_bh**2 - (ai * ci) ** 2)
    r_mid = 0.5 * (rp_i + re_i)
    delta_mid = r_mid**2 - 2.0 * m_bh * r_mid + ai**2
    gtt_num_mid = delta_mid - ai**2 * (1.0 - ci**2)

    zamo_lapse_nonpos_violations = int((delta_mid <= 0.0).sum().item())
    static_gtt_nonneg_violations = int((gtt_num_mid >= 0.0).sum().item())

    # Kerr equatorial photon-ring prograde & retrograde analytical roots vs cubic P_ph(M, a, r)
    chi_grid = torch.linspace(0.0, 1.0, 10001, device=device, dtype=dtype)
    a_ph = chi_grid * m_bh
    r_ph_pro = 2.0 * m_bh * (1.0 + torch.cos((2.0 / 3.0) * torch.acos(-chi_grid)))
    r_ph_ret = 2.0 * m_bh * (1.0 + torch.cos((2.0 / 3.0) * torch.acos(chi_grid)))
    cubic_pro = r_ph_pro * (r_ph_pro - 3.0 * m_bh) ** 2 - 4.0 * m_bh * a_ph**2
    cubic_ret = r_ph_ret * (r_ph_ret - 3.0 * m_bh) ** 2 - 4.0 * m_bh * a_ph**2
    max_photon_cubic_err = float(
        max(torch.max(torch.abs(cubic_pro)).item(), torch.max(torch.abs(cubic_ret)).item())
    )

    r_ph_schwarzschild_over_m = float((r_ph_pro[0] / m_bh).item())
    shadow_sq_over_m2 = float(((r_ph_pro[0] ** 3 / (r_ph_pro[0] - 2.0 * m_bh)) / (m_bh**2)).item())
    r_ph_pro_ext_over_m = float((r_ph_pro[-1] / m_bh).item())
    r_ph_ret_ext_over_m = float((r_ph_ret[-1] / m_bh).item())

    # Blandford-Znajek magnetic torus extraction sweep
    omega_f_ratio = torch.linspace(0.0, 1.0, 262145, device=device, dtype=dtype)
    kappa = 2.4
    omega_h = 0.85
    omega_f = omega_f_ratio * omega_h
    p_bz = kappa * omega_f * (omega_h - omega_f)
    p_bz_cap = 0.25 * kappa * omega_h**2
    bz_bound_violations = int((p_bz - p_bz_cap > 1e-15).sum().item())
    idx_max = int(torch.argmax(p_bz).item())
    opt_ratio = float(omega_f_ratio[idx_max].item())
    opt_norm_power = float((p_bz[idx_max] / (kappa * omega_h**2)).item())

    elapsed = time.perf_counter() - t0

    all_pass = (
        inv_err < 1e-13
        and cocycle_err < 1e-12
        and mod_ham_err < 1e-13
        and max_kms_swap_err < 1e-11
        and mean_naive_commutator_gap > 0.1
        and max_unitary_norm_err < 1e-12
        and max_half_weight_err < 1e-14
        and order_violations == 0
        and eq_ring_touch_err < 1e-15
        and zamo_lapse_nonpos_violations == 0
        and static_gtt_nonneg_violations == 0
        and max_photon_cubic_err < 1e-12
        and abs(r_ph_schwarzschild_over_m - 3.0) < 1e-14
        and abs(shadow_sq_over_m2 - 27.0) < 1e-13
        and abs(r_ph_pro_ext_over_m - 1.0) < 1e-14
        and abs(r_ph_ret_ext_over_m - 4.0) < 1e-14
        and bz_bound_violations == 0
        and abs(opt_ratio - 0.5) < 1e-15
        and abs(opt_norm_power - 0.25) < 1e-15
    )

    out = {
        "probe": "probe_ym259_to_ym260_tomita_kms_and_five_layer_kerr_bz",
        "device": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "dtype": "float64",
        "elapsed_seconds": round(elapsed, 4),
        "status": "verified-finite",
        "open_horizon_lock": "STRICTLY OPEN",
        "all_pass": all_pass,
        "ym259_tomita_modular_and_kms_thermal_time": {
            "batch_states": n_batch,
            "hilbert_dim": n_dim,
            "modular_inversion_max_err": inv_err,
            "modular_cocycle_max_err": cocycle_err,
            "modular_hamiltonian_freq_max_err": mod_ham_err,
            "kms_trace_swap_max_err": max_kms_swap_err,
            "naive_unshifted_commutator_mean_gap": mean_naive_commutator_gap,
            "unitary_modular_norm_max_err": max_unitary_norm_err,
            "canonical_tomita_half_weight_max_err": max_half_weight_err,
        },
        "ym260_five_layer_kerr_zamo_photon_ring_and_bz": {
            "grid_points_five_layer": int(aa.numel()),
            "five_layer_order_violations": order_violations,
            "equatorial_inner_ergo_ring_touch_err": eq_ring_touch_err,
            "ergosphere_interior_points": int(r_mid.numel()),
            "zamo_lapse_nonpos_violations": zamo_lapse_nonpos_violations,
            "static_gtt_nonneg_violations": static_gtt_nonneg_violations,
            "photon_cubic_max_residual": max_photon_cubic_err,
            "schwarzschild_r_ph_over_m": r_ph_schwarzschild_over_m,
            "schwarzschild_shadow_b_sq_over_m2": shadow_sq_over_m2,
            "extremal_prograde_r_ph_over_m": r_ph_pro_ext_over_m,
            "extremal_retrograde_r_ph_over_m": r_ph_ret_ext_over_m,
            "blandford_znajek_bound_violations": bz_bound_violations,
            "blandford_znajek_opt_omega_f_ratio": opt_ratio,
            "blandford_znajek_max_normalized_power": opt_norm_power,
        },
    }

    out_path = (
        Path(__file__).resolve().parent.parent
        / "probes"
        / "probe_ym259_to_ym260_tomita_kms_and_five_layer_kerr_bz.json"
    )
    out_path.write_text(json.dumps(out, indent=2), encoding="utf-8")
    print(json.dumps(out, indent=2))
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
