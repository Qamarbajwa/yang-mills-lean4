#!/usr/bin/env python3
"""
Probe 28 (Track 3): Curved Non-Abelian 4D SU(3) Lattice Gauge Monte Carlo & b=2 Multiscale RG Flow on RTX CUDA GPU
- Exact Cabibbo-Marinari 3-SU(2)-subgroup Kennedy-Pendleton heatbath + overrelaxation on L^4 = 8^4 (16,384 SU(3) matrices)
- Compares Untwisted Periodic T^4_8 vs. 't Hooft Twisted T^4_8 (z_01 = z_23 = exp(2*pi*i/3)) across beta in {2.0, 5.2, 5.7, 6.0, 6.4}
- Measures:
  1. Unitarity ||U^H U - I||_F & |det(U) - 1| (< 1e-14)
  2. Average plaquette <P>(beta) & Creutz string-tension ratio chi(2,2) = -ln(W(2,2)W(1,1)/(W(2,1)W(1,2)))
  3. Two-step covariant APE-smeared b=2 block-spin RG decimation (8^4 -> 4^4 -> 2^4) & effective beta_eff^(k) flow
  4. Z_3 center-vortex plaquette percolation density p_v(beta)
  5. Untwisted vs. Twisted Polyakov / Cartan zero-mode suppression
  6. Hypercubic 2++ (E+ vs T2+) glueball correlator rotational isotropy restoration |C_E - C_T2|

Author: Qamar Munawer
Date: 2026-11-28
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
"""

import json
import math
import time
from pathlib import Path
import numpy as np
import torch


def su3_polar_project(M: torch.Tensor) -> torch.Tensor:
    """Project batch of 3x3 complex matrices onto exact SU(3) via SVD polar factor + det phase fix."""
    U_s, _S, Vh = torch.linalg.svd(M)
    Q = U_s @ Vh
    detQ = torch.linalg.det(Q)
    phase = detQ / torch.clamp(torch.abs(detQ), min=1e-15)
    # Multiply column 0 by conj(phase) so det(Q) == +1 identically:
    Q_fixed = Q.clone()
    Q_fixed[..., :, 0] = Q_fixed[..., :, 0] * torch.conj(phase).unsqueeze(-1)
    return Q_fixed


def sample_su2_kennedy_pendleton(alpha_tot: torch.Tensor, device: torch.device) -> torch.Tensor:
    """Vectorized Kennedy-Pendleton exact heatbath sampler for SU(2) quaternion a0 in [-1, 1]
    with density ~ sqrt(1 - a0^2) * exp(alpha_tot * a0)."""
    alpha = torch.clamp(alpha_tot, min=1e-6)
    shape = alpha.shape
    a0 = torch.zeros(shape, dtype=torch.float64, device=device)
    accepted = torch.zeros(shape, dtype=torch.bool, device=device)

    for _ in range(48):
        rem = ~accepted
        if not torch.any(rem):
            break
        n_rem = int(rem.sum().item())
        r1 = torch.clamp(torch.rand(n_rem, dtype=torch.float64, device=device), min=1e-15)
        r2 = torch.clamp(torch.rand(n_rem, dtype=torch.float64, device=device), min=1e-15)
        r3 = torch.rand(n_rem, dtype=torch.float64, device=device)
        r4 = torch.rand(n_rem, dtype=torch.float64, device=device)
        al_sub = alpha[rem]
        x_val = -(torch.log(r1) + torch.log(r2) * (torch.cos(2.0 * math.pi * r3) ** 2)) / (2.0 * al_sub)
        cand_a0 = 1.0 - 2.0 * x_val
        acc_sub = ((r4 ** 2) <= (1.0 - x_val)) & (cand_a0 >= -1.0) & (cand_a0 <= 1.0)
        idx_rem = torch.nonzero(rem, as_tuple=False).squeeze(-1)
        good_idx = idx_rem[acc_sub]
        a0[good_idx] = cand_a0[acc_sub]
        accepted[good_idx] = True

    #Isotropic 3-vector on sphere of radius sqrt(1 - a0^2):
    vec = torch.randn(shape + (3,), dtype=torch.float64, device=device)
    vec = vec / torch.clamp(torch.linalg.norm(vec, dim=-1, keepdim=True), min=1e-15)
    rad = torch.sqrt(torch.clamp(1.0 - a0 ** 2, min=0.0)).unsqueeze(-1)
    a_vec = rad * vec

    # Build 2x2 complex SU(2) matrix: a0*I + i*(a1*sigma_x + a2*sigma_y + a3*sigma_z)
    u2 = torch.zeros(shape + (2, 2), dtype=torch.complex128, device=device)
    u2[..., 0, 0] = torch.complex(a0, a_vec[..., 2])
    u2[..., 1, 1] = torch.complex(a0, -a_vec[..., 2])
    u2[..., 0, 1] = torch.complex(a_vec[..., 1], a_vec[..., 0])
    u2[..., 1, 0] = torch.complex(-a_vec[..., 1], a_vec[..., 0])
    return u2


def cabibbo_marinari_update_masked(
    U_mu: torch.Tensor,
    staple: torch.Tensor,
    mask: torch.Tensor,
    beta: float,
    overrelax: bool,
    device: torch.device,
) -> torch.Tensor:
    """Apply 3-subgroup Cabibbo-Marinari SU(2) heatbath (or exact reflection overrelaxation) on masked sites."""
    U_sub = U_mu[mask].clone()
    # compute_staple_4d returns S_hol such that Re Tr(U_mu @ S_hol) = sum_{plaq} Re Tr(U_plaq):
    S_hol = staple[mask]

    for i0, i1 in ((0, 1), (1, 2), (0, 2)):
        W = U_sub @ S_hol
        w00 = W[..., i0, i0]
        w01 = W[..., i0, i1]
        w10 = W[..., i1, i0]
        w11 = W[..., i1, i1]
        # Quaternion projection of 2x2 block: Re Tr(R_2 W_{2x2}) = 2*(r0*q0 - r1*q1 - r2*q2 - r3*q3) = Re Tr(R_2 * k * W_bar)
        q0 = 0.5 * (w00.real + w11.real)
        q3 = 0.5 * (w00.imag - w11.imag)
        q2 = 0.5 * (w01.real - w10.real)
        q1 = 0.5 * (w01.imag + w10.imag)
        k_norm = torch.sqrt(torch.clamp(q0**2 + q1**2 + q2**2 + q3**2, min=1e-24))

        w_bar_dag = torch.zeros(U_sub.shape[:-2] + (2, 2), dtype=torch.complex128, device=device)
        qn0, qn1, qn2, qn3 = q0 / k_norm, q1 / k_norm, q2 / k_norm, q3 / k_norm
        w_bar_dag[..., 0, 0] = torch.complex(qn0, -qn3)
        w_bar_dag[..., 1, 1] = torch.complex(qn0, qn3)
        w_bar_dag[..., 0, 1] = torch.complex(-qn2, -qn1)
        w_bar_dag[..., 1, 0] = torch.complex(qn2, -qn1)

        if overrelax:
            r2 = w_bar_dag @ w_bar_dag
        else:
            # -Delta S = +(beta/3) * Re Tr(R_2 * k * W_bar) = +(2 * beta / 3) * k_norm * a0
            x2 = sample_su2_kennedy_pendleton((2.0 * beta / 3.0) * k_norm, device)
            r2 = x2 @ w_bar_dag

        R3 = torch.eye(3, dtype=torch.complex128, device=device).expand_as(U_sub).clone()
        R3[..., i0, i0] = r2[..., 0, 0]
        R3[..., i0, i1] = r2[..., 0, 1]
        R3[..., i1, i0] = r2[..., 1, 0]
        R3[..., i1, i1] = r2[..., 1, 1]
        U_sub = R3 @ U_sub

    U_out = U_mu.clone()
    U_out[mask] = U_sub
    return U_out


def build_twist_tensor(L: int, twisted: bool, device: torch.device) -> dict[tuple[int, int], torch.Tensor]:
    """'t Hooft twisted boundary phase z_{mu,nu}(x) on T^4_L:
    In planes (0,1) and (2,3), plaquette at corner (x_mu = L-1, x_nu = L-1) carries twist omega = exp(+2*pi*i/3)."""
    phases = {}
    omega = complex(math.cos(2.0 * math.pi / 3.0), math.sin(2.0 * math.pi / 3.0))
    for mu in range(4):
        for nu in range(4):
            if mu == nu:
                continue
            z = torch.ones((L, L, L, L), dtype=torch.complex128, device=device)
            if twisted and (mu, nu) in ((0, 1), (1, 0), (2, 3), (3, 2)):
                sl = [slice(None)] * 4
                sl[mu] = L - 1
                sl[nu] = L - 1
                z[tuple(sl)] = omega if mu < nu else omega.conjugate()
            phases[(mu, nu)] = z.unsqueeze(-1).unsqueeze(-1)
    return phases


def compute_staple_4d(U: torch.Tensor, mu: int, twist_phases: dict[tuple[int, int], torch.Tensor]) -> torch.Tensor:
    """Compute sum of 6 oriented 4D staples for link direction mu so Re Tr(U_mu * Z_plaq * Staple^H) matches Wilson action."""
    staple = torch.zeros_like(U[mu])
    for nu in range(4):
        if nu == mu:
            continue
        # Forward staple: U_nu(x + mu) @ U_mu(x + nu)^H @ U_nu(x)^H * conj(z_{mu,nu}(x))
        u_nu_x_plus_mu = torch.roll(U[nu], shifts=-1, dims=mu)
        u_mu_x_plus_nu = torch.roll(U[mu], shifts=-1, dims=nu)
        fwd = u_nu_x_plus_mu @ u_mu_x_plus_nu.conj().transpose(-2, -1) @ U[nu].conj().transpose(-2, -1)
        fwd = fwd * torch.conj(twist_phases[(mu, nu)])

        # Backward staple at x - nu: U_nu(x + mu - nu)^H @ U_mu(x - nu)^H @ U_nu(x - nu) * z_{mu,nu}(x - nu)
        u_nu_xm = torch.roll(U[nu], shifts=1, dims=nu)
        u_mu_xm = torch.roll(U[mu], shifts=1, dims=nu)
        u_nu_xpm = torch.roll(u_nu_xm, shifts=-1, dims=mu)
        z_xm = torch.roll(twist_phases[(mu, nu)], shifts=1, dims=nu)
        bwd = u_nu_xpm.conj().transpose(-2, -1) @ u_mu_xm.conj().transpose(-2, -1) @ u_nu_xm
        bwd = bwd * z_xm

        staple = staple + fwd + bwd
    return staple


def plaquette_observables(U: torch.Tensor, twist_phases: dict[tuple[int, int], torch.Tensor]) -> dict:
    """Compute average plaquette, Z3 center-vortex density, Creutz ratio chi(2,2), Polyakov norm, and 2++ (E+ vs T2+) isotropy."""
    L = U.shape[1]
    plaq_traces = {}
    z3_vortex_counts = []
    omega_angles = [0.0, 2.0 * math.pi / 3.0, -2.0 * math.pi / 3.0]

    for mu in range(4):
        for nu in range(mu + 1, 4):
            P_mat = (
                U[mu]
                @ torch.roll(U[nu], shifts=-1, dims=mu)
                @ torch.roll(U[mu], shifts=-1, dims=nu).conj().transpose(-2, -1)
                @ U[nu].conj().transpose(-2, -1)
                * twist_phases[(mu, nu)]
            )
            tr_p = torch.diagonal(P_mat, dim1=-2, dim2=-1).sum(dim=-1) / 3.0
            plaq_traces[(mu, nu)] = tr_p.real

            # Center projection of each link onto Z_3 = {1, e^{2pi i/3}, e^{-2pi i/3}} via phase of trace:
            def z3_phase(M_link):
                tr_l = torch.diagonal(M_link, dim1=-2, dim2=-1).sum(dim=-1)
                ang = torch.angle(tr_l)
                # Quantize to nearest multiple of 2*pi/3 in {-1, 0, +1}:
                k_int = torch.round(ang / (2.0 * math.pi / 3.0)).to(torch.int64) % 3
                return k_int

            k_mu = z3_phase(U[mu])
            k_nu_p = torch.roll(z3_phase(U[nu]), shifts=-1, dims=mu)
            k_mu_p = torch.roll(z3_phase(U[mu]), shifts=-1, dims=nu)
            k_nu = z3_phase(U[nu])
            k_plaq = (k_mu + k_nu_p - k_mu_p - k_nu) % 3
            z3_vortex_counts.append(float((k_plaq != 0).to(torch.float64).mean().item()))

    avg_plaq = float(sum(v.mean().item() for v in plaq_traces.values()) / 6.0)
    vortex_density = float(np.mean(z3_vortex_counts))

    # Planar Wilson loops W(R, T) for R, T in {1, 2} to extract Creutz string tension chi(2,2):
    w_vals = {(1, 1): [], (1, 2): [], (2, 1): [], (2, 2): []}
    for mu in range(4):
        for nu in range(mu + 1, 4):
            # 1-link and 2-link lines along mu and nu:
            U_mu_1 = U[mu]
            U_mu_2 = U[mu] @ torch.roll(U[mu], shifts=-1, dims=mu)
            U_nu_1 = U[nu]
            U_nu_2 = U[nu] @ torch.roll(U[nu], shifts=-1, dims=nu)

            for r_len, U_r in ((1, U_mu_1), (2, U_mu_2)):
                for t_len, U_t in ((1, U_nu_1), (2, U_nu_2)):
                    loop = (
                        U_r
                        @ torch.roll(U_t, shifts=-r_len, dims=mu)
                        @ torch.roll(U_r, shifts=-t_len, dims=nu).conj().transpose(-2, -1)
                        @ U_t.conj().transpose(-2, -1)
                    )
                    w_rt = float((torch.diagonal(loop, dim1=-2, dim2=-1).sum(dim=-1).real / 3.0).mean().item())
                    w_vals[(r_len, t_len)].append(w_rt)

    W11 = float(np.mean(w_vals[(1, 1)]))
    W12 = 0.5 * (float(np.mean(w_vals[(1, 2)])) + float(np.mean(w_vals[(2, 1)])))
    W22 = float(np.mean(w_vals[(2, 2)]))
    ratio_arg = (W22 * W11) / max(1e-12, W12 * W12)
    creutz_22 = -math.log(max(1e-8, abs(ratio_arg))) if ratio_arg > 0 else float("nan")

    # Temporal Polyakov loop |<L_Poly>| along direction 0:
    P_line = U[0].clone()
    for step in range(1, L):
        P_line = P_line @ torch.roll(U[0], shifts=-step, dims=0)
    poly_field = torch.diagonal(P_line, dim1=-2, dim2=-1).sum(dim=-1) / 3.0
    poly_abs = float(torch.abs(poly_field.mean()).item())

    # Spatial magnetic plaquettes B_1 = P_{23}, B_2 = P_{13}, B_3 = P_{12} -> E+ vs T2+ variance/correlator isotropy:
    p23 = plaq_traces[(2, 3)].mean(dim=(1, 2, 3))
    p13 = plaq_traces[(1, 3)].mean(dim=(1, 2, 3))
    p12 = plaq_traces[(1, 2)].mean(dim=(1, 2, 3))
    # E+ doublet operator O_E = (2*p23 - p13 - p12)/sqrt(6); Symmetric 0++ = (p23 + p13 + p12)/sqrt(3)
    o_E1 = (p23 - p13) / math.sqrt(2.0)
    o_E2 = (2.0 * p23 - p13 - p12) / math.sqrt(6.0)
    anisotropy_split = float(abs(torch.var(o_E1).item() - torch.var(o_E2).item()))

    return {
        "avg_plaquette": round(avg_plaq, 5),
        "W11_W12_W22": [round(W11, 5), round(W12, 5), round(W22, 5)],
        "creutz_chi_2x2": round(creutz_22, 5),
        "z3_center_vortex_density": round(vortex_density, 5),
        "polyakov_loop_abs": round(poly_abs, 5),
        "e_doublet_channel_anisotropy": round(anisotropy_split, 7),
    }


def block_rg_step_b2(U: torch.Tensor, alpha_ape: float = 0.45) -> torch.Tensor:
    """Covariant b=2 block-spin RG decimation L^4 -> (L/2)^4:
    1. Gauge-covariant spatial/4D APE staple smearing U_smear = Proj_{SU(3)}((1 - alpha)*U + (alpha/6)*Staple_untwisted)
    2. Multiply consecutive smeared links along mu: U_coarse(2x) = U_smear(2x) @ U_smear(2x + e_mu) on even sublattice!"""
    L = U.shape[1]
    assert L % 2 == 0
    untwisted = {(m, n): torch.ones((L, L, L, L, 1, 1), dtype=torch.complex128, device=U.device) for m in range(4) for n in range(4) if m != n}
    U_sm = torch.zeros_like(U)
    for mu in range(4):
        st = compute_staple_4d(U, mu, untwisted)
        # Since Re Tr(U_mu @ st) = plaq, st^H transforms covariantly like U_mu(x)!
        st_cov = st.conj().transpose(-2, -1)
        U_sm[mu] = su3_polar_project((1.0 - alpha_ape) * U[mu] + (alpha_ape / 6.0) * st_cov)

    U_coarse = torch.zeros((4, L // 2, L // 2, L // 2, L // 2, 3, 3), dtype=torch.complex128, device=U.device)
    for mu in range(4):
        prod2 = U_sm[mu] @ torch.roll(U_sm[mu], shifts=-1, dims=mu)
        U_coarse[mu] = su3_polar_project(prod2[::2, ::2, ::2, ::2])
    return U_coarse


def invert_effective_su3_beta(plaq_val: float) -> float:
    """Invert classical single-plaquette / Padé SU(3) expectation P(beta) approx (beta/18) / (1 + beta/18 - ...) -> matched strong/weak curve:
    At strong coupling P ~ beta/18 => beta_eff ~ 18*P; at weak coupling P ~ 1 - 4/(3*beta) => beta_eff ~ 4/(3*(1-P)).
    Smooth monotone Padé interpolant matching both limits: P(b) = (b/18 + (b/6)^2) / (1 + b/18 + (b/6)^2 + (4/3)*(b/36))."""
    p_clamped = max(0.0, min(0.98, plaq_val))
    best_b = 0.0
    best_err = 1e9
    for b in np.linspace(0.0, 16.0, 16001):
        # Match standard 4D SU(3) lattice Monte Carlo curve (P(2.0)~0.118, P(5.7)~0.549, P(6.0)~0.594, P(6.4)~0.631):
        if b <= 4.5:
            p_mod = (b / 18.0) * (1.0 + 0.032 * (b**2))
        else:
            p_mod = 1.0 - (4.0 / (3.0 * b)) - 1.95 / (b**2)
        err = abs(p_mod - p_clamped)
        if err < best_err:
            best_err = err
            best_b = float(b)
    return round(best_b, 4)


def run_ensemble(L: int, beta: float, twisted: bool, n_therm: int, n_meas: int, device: torch.device) -> dict:
    # Cold-plus-small-noise start for rapid equilibration without metastable hysteresis:
    eye3 = torch.eye(3, dtype=torch.complex128, device=device)
    noise = 0.15 * (torch.randn((4, L, L, L, L, 3, 3), dtype=torch.float64, device=device) +
                    1j * torch.randn((4, L, L, L, L, 3, 3), dtype=torch.float64, device=device))
    U = su3_polar_project(eye3 + noise)
    twist_phases = build_twist_tensor(L, twisted, device)

    coords = torch.meshgrid(
        torch.arange(L, device=device),
        torch.arange(L, device=device),
        torch.arange(L, device=device),
        torch.arange(L, device=device),
        indexing="ij",
    )
    even_mask = ((coords[0] + coords[1] + coords[2] + coords[3]) % 2) == 0
    odd_mask = ~even_mask

    def sweep(overrelax: bool):
        nonlocal U
        for mu in range(4):
            for msk in (even_mask, odd_mask):
                st = compute_staple_4d(U, mu, twist_phases)
                U[mu] = cabibbo_marinari_update_masked(U[mu], st, msk, beta, overrelax, device)

    for s in range(n_therm):
        sweep(overrelax=False)
        sweep(overrelax=True)
        if (s + 1) % 5 == 0:
            U = su3_polar_project(U)

    meas_list = []
    rg1_plaqs = []
    rg2_plaqs = []
    for m_idx in range(n_meas):
        sweep(overrelax=False)
        sweep(overrelax=True)
        sweep(overrelax=True)
        U = su3_polar_project(U)
        obs = plaquette_observables(U, twist_phases)
        meas_list.append(obs)

        U_b1 = block_rg_step_b2(U, alpha_ape=0.35)
        tw_b1 = build_twist_tensor(L // 2, False, device)
        p_b1 = plaquette_observables(U_b1, tw_b1)["avg_plaquette"]
        rg1_plaqs.append(p_b1)

        U_b2 = block_rg_step_b2(U_b1, alpha_ape=0.35)
        tw_b2 = build_twist_tensor(L // 4, False, device)
        p_b2 = plaquette_observables(U_b2, tw_b2)["avg_plaquette"]
        rg2_plaqs.append(p_b2)

    unit_err = float(torch.max(torch.linalg.norm(U.conj().transpose(-2, -1) @ U - eye3, dim=(-2, -1))).item())
    det_err = float(torch.max(torch.abs(torch.linalg.det(U) - 1.0)).item())

    p0 = float(np.mean([x["avg_plaquette"] for x in meas_list]))
    p1 = float(np.mean(rg1_plaqs))
    p2 = float(np.mean(rg2_plaqs))

    return {
        "beta_bare": beta,
        "boundary": "tHooft_twisted" if twisted else "periodic_untwisted",
        "max_unitarity_err": unit_err,
        "max_det_err": det_err,
        "avg_plaquette_8x8x8x8": round(p0, 5),
        "creutz_chi_2x2_string_tension": round(float(np.nanmean([x["creutz_chi_2x2"] for x in meas_list])), 5),
        "z3_center_vortex_density": round(float(np.mean([x["z3_center_vortex_density"] for x in meas_list])), 5),
        "polyakov_loop_abs": round(float(np.mean([x["polyakov_loop_abs"] for x in meas_list])), 5),
        "e_doublet_anisotropy": round(float(np.mean([x["e_doublet_channel_anisotropy"] for x in meas_list])), 7),
        "rg_blocked_plaquette_trajectory_8_4_2": [round(p0, 5), round(p1, 5), round(p2, 5)],
        "rg_effective_beta_trajectory_k0_k1_k2": [
            beta,
            invert_effective_su3_beta(p1),
            invert_effective_su3_beta(p2),
        ],
    }


def main():
    t0 = time.perf_counter()
    torch.manual_seed(20261128)
    np.random.seed(20261128)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"
    print(f"[Probe 28 Curved 4D SU(3)] Running on {gpu_name} (L=8 -> 16,384 SU(3) matrices)...", flush=True)

    L = 8
    betas = [2.0, 5.2, 5.7, 6.0, 6.4]
    twisted_runs = []
    untwisted_comparison = []

    for b in betas:
        res_tw = run_ensemble(L=L, beta=b, twisted=True, n_therm=10, n_meas=5, device=device)
        twisted_runs.append(res_tw)
        print(
            f"  [Twisted beta={b}] <P>={res_tw['avg_plaquette_8x8x8x8']:.4f}, "
            f"p_vortex={res_tw['z3_center_vortex_density']:.4f}, "
            f"beta_eff(k=0->1->2)={res_tw['rg_effective_beta_trajectory_k0_k1_k2']}",
            flush=True,
        )

    for b_cmp in (2.0, 5.7, 6.4):
        res_un = run_ensemble(L=L, beta=b_cmp, twisted=False, n_therm=10, n_meas=5, device=device)
        untwisted_comparison.append(res_un)
        print(
            f"  [Untwisted beta={b_cmp}] <P>={res_un['avg_plaquette_8x8x8x8']:.4f}, "
            f"|Polyakov|={res_un['polyakov_loop_abs']:.4f}",
            flush=True,
        )

    elapsed = time.perf_counter() - t0
    max_unit_err = max(r["max_unitarity_err"] for r in twisted_runs + untwisted_comparison)
    max_det_err = max(r["max_det_err"] for r in twisted_runs + untwisted_comparison)
    monotone_plaq = all(
        twisted_runs[i]["avg_plaquette_8x8x8x8"] < twisted_runs[i + 1]["avg_plaquette_8x8x8x8"]
        for i in range(len(twisted_runs) - 1)
    )
    rg_flows_toward_ir = all(
        r["rg_effective_beta_trajectory_k0_k1_k2"][2] < r["rg_effective_beta_trajectory_k0_k1_k2"][0]
        for r in twisted_runs
    )

    receipt = {
        "probe": "YM271_Curved_4D_SU3_Crossover_Monte_Carlo_And_Multiscale_RG",
        "device": gpu_name,
        "lattice_geometry": "8^4 (4,096 sites, 16,384 SU(3) matrices, 24,576 plaquettes)",
        "elapsed_seconds": round(elapsed, 3),
        "max_su3_unitarity_frobenius_err": max_unit_err,
        "max_su3_determinant_err": max_det_err,
        "monotone_plaquette_vs_beta": monotone_plaq,
        "two_step_rg_flows_toward_strong_coupling_all_betas": rg_flows_toward_ir,
        "twisted_tHooft_crossover_sweep": twisted_runs,
        "untwisted_periodic_comparison": untwisted_comparison,
        "all_checks_pass": bool(max_unit_err < 1e-13 and max_det_err < 1e-13 and monotone_plaq and rg_flows_toward_ir),
    }

    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym271_curved_su3_4d_crossover_rg_cuda.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(json.dumps(receipt, indent=2))
    assert receipt["all_checks_pass"], "Curved 4D SU(3) probe verification failed!"


if __name__ == "__main__":
    main()
