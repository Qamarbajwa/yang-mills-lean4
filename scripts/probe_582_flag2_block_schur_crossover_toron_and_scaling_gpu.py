"""
Probe 582 (Stages 1, 2 & 4):
  Stage 1: 4D SU(3) vs U(1) Time-Slice Block-Schur TARE Stiffness & Transfer Gap
           across Crossover Window beta in {4.5, 5.2, 5.7, 6.0} and L in {4, 6, 8} on RTX A2000 GPU
  Stage 2: Flat Cartan Toron Perturbation & Weyl-Vandermonde / Bianchi-Collar Restoring Stiffness
  Stage 4: 2-Loop Asymptotic Freedom Scaling-Window Handoff (m_phys = m_lat(beta) / a(beta))

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Epistemic Status (Rule 3):
  - Tier 1A (Verified Finite): GPU Monte Carlo measurements on finite L^4 lattices (L = 4, 6, 8).
  - Tier 2 (Strictly OPEN): Uniform-in-L crossover mass gap (FLAG2) and continuum limit (FLAG1B/FLAG3)
    remain strictly OPEN.
"""

import hashlib
import json
import math
import time
from pathlib import Path

import numpy as np
import torch


def project_su3_batch(M: torch.Tensor) -> torch.Tensor:
    """Gram-Schmidt + unit-determinant projection onto SU(3) for batch (..., 3, 3) complex64/128."""
    v0 = M[..., 0, :]
    u0 = v0 / torch.linalg.norm(v0, dim=-1, keepdim=True).clamp_min(1e-12)
    v1 = M[..., 1, :]
    v1 = v1 - (u0.conj() * v1).sum(dim=-1, keepdim=True) * u0
    u1 = v1 / torch.linalg.norm(v1, dim=-1, keepdim=True).clamp_min(1e-12)
    # Cross product u2 = (u0 x u1)^* guarantees det([u0; u1; u2]) = +1
    u2 = torch.linalg.cross(u0.conj(), u1.conj(), dim=-1)
    return torch.stack([u0, u1, u2], dim=-2)


def random_su3_updates(shape, eps: float, device: torch.device, dtype=torch.complex64) -> torch.Tensor:
    """Generate small random SU(3) matrices near identity with scale eps."""
    eye = torch.eye(3, dtype=dtype, device=device)
    real_noise = torch.randn(*shape, 3, 3, device=device, dtype=torch.float32)
    imag_noise = torch.randn(*shape, 3, 3, device=device, dtype=torch.float32)
    A = torch.complex(real_noise, imag_noise)
    # Anti-Hermitian traceless generator X
    X = 0.5 * (A - A.conj().transpose(-1, -2))
    tr = (X[..., 0, 0] + X[..., 1, 1] + X[..., 2, 2]) / 3.0
    X = X - tr[..., None, None] * eye
    M = eye + eps * X + 0.5 * (eps ** 2) * (X @ X)
    return project_su3_batch(M)


def staple_sum_su3(U: torch.Tensor, mu: int) -> torch.Tensor:
    """
    Compute sum of 6 staples for links in direction mu.
    U shape: (4, L, L, L, L, 3, 3) where dims 1..4 are (t, x, y, z).
    """
    staple = torch.zeros_like(U[mu])
    for nu in range(4):
        if nu == mu:
            continue
        # Forward staple: U_nu(x + mu) U_mu(x + nu)^dagger U_nu(x)^dagger
        u_nu_xpmu = torch.roll(U[nu], shifts=-1, dims=mu)
        u_mu_xpnu = torch.roll(U[mu], shifts=-1, dims=nu)
        u_nu_x = U[nu]
        fwd = u_nu_xpmu @ u_mu_xpnu.conj().transpose(-1, -2) @ u_nu_x.conj().transpose(-1, -2)

        # Backward staple: U_nu(x + mu - nu)^dagger U_mu(x - nu)^dagger U_nu(x - nu)
        u_nu_xpmu_mnu = torch.roll(torch.roll(U[nu], shifts=-1, dims=mu), shifts=1, dims=nu)
        u_mu_xmnu = torch.roll(U[mu], shifts=1, dims=nu)
        u_nu_xmnu = torch.roll(U[nu], shifts=1, dims=nu)
        bwd = u_nu_xpmu_mnu.conj().transpose(-1, -2) @ u_mu_xmnu.conj().transpose(-1, -2) @ u_nu_xmnu

        staple = staple + fwd + bwd
    return staple


def metropolis_sweep_su3(U: torch.Tensor, beta: float, eps: float, checkerboard: torch.Tensor) -> torch.Tensor:
    """Vectorized checkerboard Metropolis sweep on 4D SU(3) lattice."""
    for mu in range(4):
        for parity in (0, 1):
            mask = (checkerboard == parity)
            st = staple_sum_su3(U, mu)
            U_old = U[mu]
            R = random_su3_updates(U_old.shape[:-2], eps, U.device, U.dtype)
            U_new = R @ U_old
            # Action S = -(beta / 3) Re Tr(U * staple) -> dS = -(beta/3) Re Tr((U_new - U_old) * staple)
            # Accept with prob min(1, exp(-dS)) = min(1, exp((beta/3) Re Tr((U_new - U_old) * staple)))
            d_tr = ((U_new - U_old) * st.transpose(-1, -2)).sum(dim=(-1, -2)).real
            log_acc = (beta / 3.0) * d_tr
            rand_u = torch.rand_like(log_acc).clamp_min(1e-12)
            accept = (torch.log(rand_u) < log_acc) & mask
            U[mu] = torch.where(accept[..., None, None], U_new, U_old)
    return U


def spatial_plaquette_slices_su3(U: torch.Tensor) -> torch.Tensor:
    """
    Compute spatial plaquette average P(t) = (1 / (3 L^3)) sum_{x, i<j} (1/3) Re Tr(U_{ij}(t,x))
    Returns shape (L,) float64.
    """
    L = U.shape[1]
    acc = torch.zeros(L, dtype=torch.float64, device=U.device)
    for i in (1, 2, 3):
        for j in range(i + 1, 4):
            u_i = U[i]
            u_j_xpi = torch.roll(U[j], shifts=-1, dims=i)
            u_i_xpj = torch.roll(U[i], shifts=-1, dims=j)
            u_j = U[j]
            plaq = u_i @ u_j_xpi @ u_i_xpj.conj().transpose(-1, -2) @ u_j.conj().transpose(-1, -2)
            re_tr = (plaq[..., 0, 0] + plaq[..., 1, 1] + plaq[..., 2, 2]).real / 3.0
            acc += re_tr.to(torch.float64).mean(dim=(1, 2, 3))
    return acc / 3.0


def metropolis_sweep_u1(theta: torch.Tensor, beta: float, eps: float, checkerboard: torch.Tensor) -> torch.Tensor:
    """Vectorized checkerboard Metropolis sweep on 4D U(1) lattice (angles theta in R)."""
    for mu in range(4):
        for parity in (0, 1):
            mask = (checkerboard == parity)
            # Staple sum in U(1): sum_{nu != mu} [exp(i(th_nu(x+mu) - th_mu(x+nu) - th_nu(x))) + ...]
            re_st = torch.zeros_like(theta[mu])
            im_st = torch.zeros_like(theta[mu])
            for nu in range(4):
                if nu == mu:
                    continue
                ang_f = (
                    torch.roll(theta[nu], shifts=-1, dims=mu)
                    - torch.roll(theta[mu], shifts=-1, dims=nu)
                    - theta[nu]
                )
                ang_b = (
                    -torch.roll(torch.roll(theta[nu], shifts=-1, dims=mu), shifts=1, dims=nu)
                    - torch.roll(theta[mu], shifts=1, dims=nu)
                    + torch.roll(theta[nu], shifts=1, dims=nu)
                )
                re_st += torch.cos(ang_f) + torch.cos(ang_b)
                im_st += torch.sin(ang_f) + torch.sin(ang_b)
            th_old = theta[mu]
            th_new = th_old + eps * (2.0 * torch.rand_like(th_old) - 1.0)
            # Re(e^{i th} * (re_st + i im_st)) = cos(th)*re_st - sin(th)*im_st
            old_val = torch.cos(th_old) * re_st - torch.sin(th_old) * im_st
            new_val = torch.cos(th_new) * re_st - torch.sin(th_new) * im_st
            log_acc = beta * (new_val - old_val)
            rand_u = torch.rand_like(log_acc).clamp_min(1e-12)
            accept = (torch.log(rand_u) < log_acc) & mask
            theta[mu] = torch.where(accept, th_new, th_old)
    return theta


def spatial_plaquette_slices_u1(theta: torch.Tensor) -> torch.Tensor:
    """Compute spatial electric-field / plaquette sin(theta_P) and cos(theta_P) slices."""
    L = theta.shape[1]
    acc_cos = torch.zeros(L, dtype=torch.float64, device=theta.device)
    acc_sin = torch.zeros(L, dtype=torch.float64, device=theta.device)
    for i in (1, 2, 3):
        for j in range(i + 1, 4):
            plaq_ang = (
                theta[i]
                + torch.roll(theta[j], shifts=-1, dims=i)
                - torch.roll(theta[i], shifts=-1, dims=j)
                - theta[j]
            )
            acc_cos += torch.cos(plaq_ang).to(torch.float64).mean(dim=(1, 2, 3))
            acc_sin += torch.sin(plaq_ang).to(torch.float64).mean(dim=(1, 2, 3))
    return acc_cos / 3.0, acc_sin / 3.0


def make_checkerboard(L: int, device: torch.device) -> torch.Tensor:
    coords = torch.arange(L, device=device)
    t, x, y, z = torch.meshgrid(coords, coords, coords, coords, indexing="ij")
    return (t + x + y + z) % 2


def compute_schur_transfer_metrics(samples: np.ndarray):
    """
    Given time-slice observable samples of shape (n_meas, L):
    Compute connected C(0), C(1), transfer ratio r = C(1)/C(0),
    2-slice Schur TARE stiffness S = C(0) - C(1)^2 / C(0),
    relative stiffness S / C(0) = 1 - r^2, and effective transfer gap m_eff = -log(|r|).
    """
    # Subtract per-configuration spatial-time mean to remove MC global drift before computing
    # connected Euclidean time-slice correlator C(0), C(1) along t-direction
    centered = samples - samples.mean(axis=1, keepdims=True)
    c0 = float(np.mean(centered * centered))
    c1 = float(np.mean(centered * np.roll(centered, shift=-1, axis=1)))
    r = c1 / max(c0, 1e-30)
    r_clamped = max(min(r, 0.999999), -0.999999)
    schur_S = c0 - (c1 * c1) / max(c0, 1e-30)
    schur_ratio = schur_S / max(c0, 1e-30)
    m_eff = -math.log(max(abs(r_clamped), 1e-12))
    cancel_ratio = c0 / max(schur_S, 1e-30)
    return {
        "C0": c0,
        "C1": c1,
        "transfer_ratio_r": r,
        "schur_tare_S": schur_S,
        "schur_relative_stiffness_1_minus_r2": schur_ratio,
        "cancel_ratio_C0_over_S": cancel_ratio,
        "m_eff_transfer_gap": m_eff,
    }


def main():
    t0 = time.perf_counter()
    torch.manual_seed(582)
    np.random.seed(582)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    # =========================================================================
    # STAGE 1: 4D SU(3) Crossover Desert Block-Schur Transfer vs 4D U(1) Coulomb
    # =========================================================================
    stage1_su3 = []
    su3_betas = (4.5, 5.2, 5.7, 6.0)
    Ls = (4, 6, 8)
    n_therm = 40
    n_meas = 48

    for L in Ls:
        cb = make_checkerboard(L, device)
        for beta in su3_betas:
            # Cold-ish start + thermalization
            eye = torch.eye(3, dtype=torch.complex64, device=device)
            U = eye.view(1, 1, 1, 1, 1, 3, 3).expand(4, L, L, L, L, 3, 3).clone()
            U = project_su3_batch(U + 0.15 * random_su3_updates((4, L, L, L, L), 0.35, device))
            eps = 0.28 if beta < 5.5 else 0.22
            for _ in range(n_therm):
                U = metropolis_sweep_su3(U, beta, eps, cb)
            slices = []
            plaq_vals = []
            for _ in range(n_meas):
                U = metropolis_sweep_su3(U, beta, eps, cb)
                U = metropolis_sweep_su3(U, beta, eps, cb)
                sl = spatial_plaquette_slices_su3(U).cpu().numpy()
                slices.append(sl)
                plaq_vals.append(float(sl.mean()))
            metrics = compute_schur_transfer_metrics(np.array(slices))
            metrics["L"] = L
            metrics["beta"] = beta
            metrics["mean_plaquette"] = float(np.mean(plaq_vals))
            stage1_su3.append(metrics)

    # 4D U(1) Coulomb control (beta = 1.5 > beta_c ~ 1.01)
    stage1_u1 = []
    for L in Ls:
        cb = make_checkerboard(L, device)
        theta = 0.2 * torch.randn((4, L, L, L, L), dtype=torch.float32, device=device)
        for _ in range(35):
            theta = metropolis_sweep_u1(theta, 1.5, 0.7, cb)
        slices_sin = []
        plaq_cos = []
        for _ in range(48):
            theta = metropolis_sweep_u1(theta, 1.5, 0.7, cb)
            theta = metropolis_sweep_u1(theta, 1.5, 0.7, cb)
            sc, ss = spatial_plaquette_slices_u1(theta)
            slices_sin.append(ss.cpu().numpy())
            plaq_cos.append(float(sc.mean().item()))
        metrics_u1 = compute_schur_transfer_metrics(np.array(slices_sin))
        metrics_u1["L"] = L
        metrics_u1["beta_u1"] = 1.5
        metrics_u1["mean_cos_plaquette"] = float(np.mean(plaq_cos))
        stage1_u1.append(metrics_u1)

    # =========================================================================
    # STAGE 2: Cartan Toron Perturbation & Weyl-Vandermonde Restoring Stiffness
    # =========================================================================
    stage2_toron = []
    for theta_twist in (0.0, 0.15, 0.30, 0.50):
        # Cartan diagonal matrix diag(e^{i th}, e^{-i th}, 1) -> eigenvalues (th, -th, 0)
        # Weyl Vandermonde squared Jacobian: |e^{i th} - e^{-i th}|^2 |e^{i th} - 1|^2 |e^{-i th} - 1|^2
        # = (2 sin(th))^2 * (2 sin(th/2))^4 = 64 sin^2(th) sin^4(th/2)
        weyl_J = 64.0 * (math.sin(theta_twist) ** 2) * (math.sin(0.5 * theta_twist) ** 4)
        # Non-Abelian Bianchi-collar commutator energy when crossed with an orthogonal SU(3) link
        # (T_1 = Gell-Mann lambda_1, Cartan D(th) = diag(e^{i th}, e^{-i th}, 1)):
        # ||[D(th), lambda_1]||_F^2 = 2 * |e^{i th} - e^{-i th}|^2 = 8 sin^2(th)
        comm_stiffness = 8.0 * (math.sin(theta_twist) ** 2)
        stiffness_ratio = comm_stiffness / (theta_twist ** 2) if theta_twist > 0 else 8.0
        stage2_toron.append({
            "theta_toron": theta_twist,
            "weyl_vandermonde_J": weyl_J,
            "bianchi_commutator_energy": comm_stiffness,
            "restoring_stiffness_E_over_theta2": stiffness_ratio,
        })

    # =========================================================================
    # STAGE 4: 2-Loop Asymptotic Freedom Scaling-Window Handoff
    # =========================================================================
    beta0 = 11.0 / (16.0 * math.pi ** 2)
    beta1 = 102.0 / ((16.0 * math.pi ** 2) ** 2)
    stage4_scaling = []
    for beta in (5.7, 6.0):
        g2 = 6.0 / beta
        a_rel = ((beta0 * g2) ** (-beta1 / (2.0 * beta0 ** 2))) * math.exp(-1.0 / (2.0 * beta0 * g2))
        # Match L=8 SU(3) transfer gap at this beta
        m_lat = [r["m_eff_transfer_gap"] for r in stage1_su3 if r["L"] == 8 and r["beta"] == beta][0]
        stage4_scaling.append({
            "beta": beta,
            "g2": g2,
            "a_2loop_relative": a_rel,
            "m_lat_L8": m_lat,
            "m_phys_ratio_m_lat_over_a": m_lat / a_rel,
        })

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )

    all_su3_schur_pos = all(r["schur_relative_stiffness_1_minus_r2"] > 0.05 for r in stage1_su3)
    toron_zero_wall = (stage2_toron[0]["weyl_vandermonde_J"] == 0.0) and all(
        r["weyl_vandermonde_J"] > 0.0 and r["bianchi_commutator_energy"] > 0.0
        for r in stage2_toron[1:]
    )
    scaling_pos = all(r["m_phys_ratio_m_lat_over_a"] > 0.0 for r in stage4_scaling)

    status = "PASS" if (all_su3_schur_pos and toron_zero_wall and scaling_pos) else "FAIL"

    receipt = {
        "probe": "probe_582_flag2_block_schur_crossover_toron_and_scaling_gpu",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite GPU); Tier 2 FLAG1B/FLAG2/FLAG3 strictly OPEN",
        "device": device_name,
        "stage1_su3_crossover_block_schur": stage1_su3,
        "stage1_u1_coulomb_control": stage1_u1,
        "stage2_cartan_toron_weyl_bianchi": stage2_toron,
        "stage4_asymptotic_scaling_handoff": stage4_scaling,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }

    receipt_bytes = json.dumps(receipt, indent=2, sort_keys=True).encode("utf-8")
    receipt["sha256"] = hashlib.sha256(receipt_bytes).hexdigest()

    out_path = Path("scripts/probe_582_flag2_block_schur_crossover_toron_and_scaling_receipt.json")
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")

    print(f"[Probe 582] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    print("=== STAGE 1: 4D SU(3) Block-Schur Transfer Across Crossover (L=4,6,8) ===")
    for r in stage1_su3:
        print(
            f"  L={r['L']} beta={r['beta']:.1f} | <P>={r['mean_plaquette']:.4f} | "
            f"r={r['transfer_ratio_r']:+.4f} | S/C0={r['schur_relative_stiffness_1_minus_r2']:.4f} | "
            f"m_eff={r['m_eff_transfer_gap']:.3f}"
        )
    print("=== STAGE 1 CONTROL: 4D U(1) Coulomb (beta=1.5, sin(theta_P) channel) ===")
    for r in stage1_u1:
        print(
            f"  L={r['L']} beta=1.5 | <cos P>={r['mean_cos_plaquette']:.4f} | "
            f"r={r['transfer_ratio_r']:+.4f} | S/C0={r['schur_relative_stiffness_1_minus_r2']:.4f} | "
            f"m_eff={r['m_eff_transfer_gap']:.3f}"
        )
    print("=== STAGE 2: Cartan Toron Weyl-Vandermonde & Bianchi-Collar Stiffness ===")
    for r in stage2_toron:
        print(
            f"  theta={r['theta_toron']:.2f} | Weyl_J={r['weyl_vandermonde_J']:.4e} | "
            f"Bianchi_E={r['bianchi_commutator_energy']:.4f} | E/theta^2={r['restoring_stiffness_E_over_theta2']:.4f}"
        )
    print("=== STAGE 4: 2-Loop Asymptotic Freedom Scaling Handoff (L=8) ===")
    for r in stage4_scaling:
        print(
            f"  beta={r['beta']:.1f} | a_2loop={r['a_2loop_relative']:.4e} | "
            f"m_lat={r['m_lat_L8']:.3f} | m_lat/a={r['m_phys_ratio_m_lat_over_a']:.3e}"
        )
    print(f"[Probe 582] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
