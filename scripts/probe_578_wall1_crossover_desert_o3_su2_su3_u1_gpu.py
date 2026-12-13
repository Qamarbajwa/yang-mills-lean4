#!/usr/bin/env python3
"""
CUDA Probe 578 (Direction 3 | Wall #1 Crossover Desert Multi-Scale Stress Test):
================================================================================
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Direct non-perturbative multi-scale stress test across the Wall #1 (TIER2-FLAG2)
crossover desert g_eff(l) ~ O(1), uniting Milestones F37 (SU(3) baryon cubic +1/108),
F38 (SU(2) Weyl pushforward plateau 3 & negative kurtosis -1/16), centerless 2D O(3)
Heisenberg (Patrascioiu-Seiler vs Polyakov benchmark, ZERO Z_N center symmetry), and
the 4D U(1) Abelian Coulomb massless-photon control (b_0 = 0):

1. 4D U(1) Abelian Control (8^4, beta = 1.15 > beta_c ~ 1.01, Coulomb phase):
   Spatially APE-smeared R x R loops (Delta_t = 0, OS3-preserving) stay FROZEN COLD
   (Theta_U1(R) << 0.5) as R grows from 1 to 4.
2. 2D O(3) Centerless Heisenberg Sigma Model (64 x 64, beta = 1.20 & 1.50):
   NO Z_N center symmetry at all! Nested R x R block-spin coarse-graining (R = 1, 2, 4, 8, 16)
   tracks disorder thermometer Theta_O3(R) = 1 - E[S_B . S_{B'}], effective block coupling
   beta_eff(R) (Langevin inversion), and negative S^2 Haar kurtosis kappa_4(R) -> -2/15.
3. 4D SU(2) Lattice Gauge Theory (8^4, beta = 0.0 Haar calibration & beta = 2.30 crossover):
   Directly tests Milestone F38 invariants: Weyl entropy thermometer
   Theta_SU2(R) = E[4 sin^2 theta(W_{R x R}^{sm})] / 3 (exact Haar plateau 3)
   and negative quartic cumulant flow kappa_4(R) -> -1/16 = -0.0625.
4. 4D SU(3) Lattice Gauge Theory (8^4, beta = 0.0 Haar calibration, beta = 5.70 IR & beta = 6.20 UV):
   Directly tests Milestone F37 & F6 invariants: Weyl entropy thermometer
   Theta_SU3(R) = E[|Delta(W_{R x R}^{sm})|^2] / 15 (exact Haar plateau 15)
   and positive baryon cubic cumulant flow kappa_3(R) -> +1/108 ~ +0.009259.

Epistemic lock (Rule 3):
  Tier 1A finite-lattice GPU empirical stress test. All Clay Millennium continuum
  horizons (TIER2-FLAG1B, FLAG2, FLAG3, E-GROUP-GEN, E-NONTRIV-WITNESS) remain
  strictly OPEN (Tier 2).

Outputs SHA-256 signed JSON telemetry to:
  reports/probe_578_wall1_crossover_desert_o3_su2_su3_u1_gpu.json
"""

from __future__ import annotations

import hashlib
import json
import math
import os
import time
from datetime import datetime, timezone

import numpy as np
import torch


def get_device() -> torch.device:
    return torch.device("cuda" if torch.cuda.is_available() else "cpu")


# =============================================================================
# 1. 4D U(1) Abelian Control (Coulomb phase beta = 1.15 > beta_c ~ 1.01)
# =============================================================================
def u1_staples_4d(theta: torch.Tensor, mu: int) -> torch.Tensor:
    """Sum of 6 complex staples exp(i * staple) for link mu on (L, L, L, L, 4)."""
    # theta shape: (L, L, L, L, 4)
    staple = torch.zeros(theta.shape[:4], dtype=torch.complex128, device=theta.device)
    for nu in range(4):
        if nu == mu:
            continue
        th_nu_xpmu = torch.roll(theta[..., nu], shifts=-1, dims=mu)
        th_mu_xpnu = torch.roll(theta[..., mu], shifts=-1, dims=nu)
        th_nu_x = theta[..., nu]
        # Forward staple: U_nu(x+mu) * U_mu(x+nu)^dagger * U_nu(x)^dagger
        ang_fwd = th_nu_xpmu - th_mu_xpnu - th_nu_x
        staple = staple + torch.exp(1j * ang_fwd)

        # Backward staple: U_nu(x+mu-nu)^dagger * U_mu(x-nu)^dagger * U_nu(x-nu)
        th_nu_xpmu_mnu = torch.roll(th_nu_xpmu, shifts=1, dims=nu)
        th_mu_xmnu = torch.roll(theta[..., mu], shifts=1, dims=nu)
        th_nu_xmnu = torch.roll(theta[..., nu], shifts=1, dims=nu)
        ang_bwd = -th_nu_xpmu_mnu - th_mu_xmnu + th_nu_xmnu
        staple = staple + torch.exp(1j * ang_bwd)
    return staple


def u1_spatial_ape_smear(theta: torch.Tensor, n_steps: int = 4, alpha: float = 0.5) -> torch.Tensor:
    """Strictly spatial (Delta_t = 0, mu in {1, 2, 3}) APE smearing preserving OS3."""
    out = theta.clone()
    for _ in range(n_steps):
        new_th = out.clone()
        for mu in (1, 2, 3):
            st = torch.zeros(out.shape[:4], dtype=torch.complex128, device=out.device)
            for nu in (1, 2, 3):
                if nu == mu:
                    continue
                th_nu_xpmu = torch.roll(out[..., nu], shifts=-1, dims=mu)
                th_mu_xpnu = torch.roll(out[..., mu], shifts=-1, dims=nu)
                th_nu_x = out[..., nu]
                st = st + torch.exp(1j * (th_nu_x + th_mu_xpnu - th_nu_xpmu))

                th_nu_xmnu = torch.roll(out[..., nu], shifts=1, dims=nu)
                th_mu_xmnu = torch.roll(out[..., mu], shifts=1, dims=nu)
                th_nu_xpmu_mnu = torch.roll(th_nu_xpmu, shifts=1, dims=nu)
                st = st + torch.exp(1j * (-th_nu_xmnu + th_mu_xmnu + th_nu_xpmu_mnu))
            comb = (1.0 - alpha) * torch.exp(1j * out[..., mu]) + (alpha / 4.0) * st
            new_th[..., mu] = torch.angle(comb)
        out = new_th
    return out


def u1_spatial_wilson_loops(theta: torch.Tensor, max_r: int = 4) -> dict[int, dict]:
    """Measure R x R spatial Wilson loops (mu, nu in {1, 2, 3}) on 4D U(1)."""
    res = {}
    for R in range(1, max_r + 1):
        vals = []
        for mu, nu in ((1, 2), (1, 3), (2, 3)):
            # Parallel transport angle sum around R x R rectangle
            ang = torch.zeros(theta.shape[:4], dtype=torch.float64, device=theta.device)
            # Bottom edge: +mu for k = 0..R-1
            for k in range(R):
                ang = ang + torch.roll(theta[..., mu], shifts=-k, dims=mu)
            # Right edge: +nu at x + R*mu
            base_right = torch.roll(theta[..., nu], shifts=-R, dims=mu)
            for k in range(R):
                ang = ang + torch.roll(base_right, shifts=-k, dims=nu)
            # Top edge: -mu at x + R*nu
            base_top = torch.roll(theta[..., mu], shifts=-R, dims=nu)
            for k in range(R):
                ang = ang - torch.roll(base_top, shifts=-k, dims=mu)
            # Left edge: -nu
            for k in range(R):
                ang = ang - torch.roll(theta[..., nu], shifts=-k, dims=nu)
            vals.append(torch.cos(ang).reshape(-1))
        x = torch.cat(vals)
        mu1 = x.mean().item()
        dx = x - mu1
        m2 = (dx ** 2).mean().item()
        m4 = (dx ** 4).mean().item()
        res[R] = {
            "mean_cos": mu1,
            "theta_u1_disorder": 1.0 - mu1,
            "var": m2,
            "kappa4": m4 - 3.0 * (m2 ** 2),
        }
    return res


def run_u1_control(device: torch.device, L: int = 8, beta: float = 1.15, n_therm: int = 40, n_meas: int = 20) -> dict:
    torch.manual_seed(57801)
    # Cold start for fast Coulomb thermalization
    theta = torch.zeros((L, L, L, L, 4), dtype=torch.float64, device=device)
    coords = torch.arange(L, device=device)
    parity = (coords[:, None, None, None] + coords[None, :, None, None] +
              coords[None, None, :, None] + coords[None, None, None, :]) % 2
    masks = [parity == 0, parity == 1]

    def sweep():
        for mu in range(4):
            for m in masks:
                st = u1_staples_4d(theta, mu)
                # Proposal
                cur = theta[..., mu]
                prop = cur + (torch.rand_like(cur) * 2.0 - 1.0) * 0.7
                s_old = torch.real(torch.exp(1j * cur) * st)
                s_new = torch.real(torch.exp(1j * prop) * st)
                dS = beta * (s_new - s_old)
                acc = (torch.rand_like(cur) < torch.exp(torch.clamp(dS, max=0.0))) & m
                theta[..., mu] = torch.where(acc, prop, cur)

    for _ in range(n_therm):
        sweep()

    agg = {R: {"theta": [], "kappa4": [], "mean_cos": []} for R in range(1, 5)}
    for _ in range(n_meas):
        for _ in range(3):
            sweep()
        sm = u1_spatial_ape_smear(theta, n_steps=4, alpha=0.5)
        meas = u1_spatial_wilson_loops(sm, max_r=4)
        for R in range(1, 5):
            agg[R]["theta"].append(meas[R]["theta_u1_disorder"])
            agg[R]["kappa4"].append(meas[R]["kappa4"])
            agg[R]["mean_cos"].append(meas[R]["mean_cos"])

    return {
        "model": "4D_U1_Abelian_Coulomb_Control",
        "L": L,
        "beta": beta,
        "b0": 0.0,
        "by_R": {
            str(R): {
                "mean_cos_smeared": float(np.mean(agg[R]["mean_cos"])),
                "theta_disorder": float(np.mean(agg[R]["theta"])),
                "kappa4": float(np.mean(agg[R]["kappa4"])),
            }
            for R in range(1, 5)
        },
    }


# =============================================================================
# 2. 2D O(3) Centerless Heisenberg Sigma Model (ZERO Z_N Center Symmetry!)
# =============================================================================
def invert_langevin(c: float) -> float:
    """Invert L(x) = coth(x) - 1/x = c for c in [0, 1) via bisection."""
    if c <= 1e-6:
        return 0.0
    if c >= 0.9999:
        return 10000.0
    lo, hi = 0.0, 100.0
    for _ in range(60):
        mid = 0.5 * (lo + hi)
        val = (1.0 / math.tanh(mid) - 1.0 / mid) if mid > 1e-4 else (mid / 3.0)
        if val < c:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)


def run_o3_2d_heisenberg(device: torch.device, L: int = 64, betas: tuple[float, ...] = (1.20, 1.50),
                         n_therm: int = 120, n_meas: int = 40) -> dict:
    torch.manual_seed(57802)
    coords = torch.arange(L, device=device)
    parity = (coords[:, None] + coords[None, :]) % 2
    masks = [parity == 0, parity == 1]

    results = {}
    for beta in betas:
        # Random unit vectors on S^2
        s = torch.randn((L, L, 3), dtype=torch.float64, device=device)
        s = s / torch.linalg.norm(s, dim=-1, keepdim=True)

        def sweep():
            for m in masks:
                nb = (torch.roll(s, 1, 0) + torch.roll(s, -1, 0) +
                      torch.roll(s, 1, 1) + torch.roll(s, -1, 1))
                # Overrelaxation reflection + heatbath-style Metropolis
                nb_norm2 = (nb * nb).sum(dim=-1, keepdim=True).clamp(min=1e-12)
                s_refl = 2.0 * (s * nb).sum(dim=-1, keepdim=True) / nb_norm2 * nb - s
                s_refl = s_refl / torch.linalg.norm(s_refl, dim=-1, keepdim=True).clamp(min=1e-12)
                s_cur = torch.where(m.unsqueeze(-1), s_refl, s)
                s.copy_(s_cur)

                # Metropolis update on unit sphere
                noise = torch.randn_like(s) * 0.65
                prop = s + noise
                prop = prop / torch.linalg.norm(prop, dim=-1, keepdim=True).clamp(min=1e-12)
                dE = beta * ((prop - s) * nb).sum(dim=-1)
                acc = (torch.rand((L, L), dtype=torch.float64, device=device) <
                       torch.exp(torch.clamp(dE, max=0.0))) & m
                s.copy_(torch.where(acc.unsqueeze(-1), prop, s))

        for _ in range(n_therm):
            sweep()

        R_list = [1, 2, 4, 8, 16]
        agg = {R: {"dot": [], "theta": [], "beta_eff": [], "kappa4_z": []} for R in R_list}
        for _ in range(n_meas):
            for _ in range(5):
                sweep()
            for R in R_list:
                nB = L // R
                # Block-spin coarse-graining: sum spins inside each R x R block and renormalize to S^2
                blk = s.view(nB, R, nB, R, 3).sum(dim=(1, 3))
                blk = blk / torch.linalg.norm(blk, dim=-1, keepdim=True).clamp(min=1e-12)
                dot_x = (blk * torch.roll(blk, -1, 0)).sum(dim=-1)
                dot_y = (blk * torch.roll(blk, -1, 1)).sum(dim=-1)
                mean_dot = 0.5 * (dot_x.mean().item() + dot_y.mean().item())
                # Normalized S^2 Haar kurtosis of z-component (Haar limit = -2/15 ~ -0.13333)
                z = blk[..., 2].reshape(-1)
                dz = z - z.mean()
                m2 = (dz ** 2).mean().item()
                m4 = (dz ** 4).mean().item()
                k4 = m4 - 3.0 * (m2 ** 2)
                agg[R]["dot"].append(mean_dot)
                agg[R]["theta"].append(1.0 - mean_dot)
                agg[R]["beta_eff"].append(invert_langevin(max(0.0, mean_dot)))
                agg[R]["kappa4_z"].append(k4)

        results[f"beta_{beta:.2f}"] = {
            "beta": beta,
            "by_R": {
                str(R): {
                    "mean_block_dot": float(np.mean(agg[R]["dot"])),
                    "theta_o3_disorder": float(np.mean(agg[R]["theta"])),
                    "beta_eff_langevin": float(np.mean(agg[R]["beta_eff"])),
                    "kappa4_z": float(np.mean(agg[R]["kappa4_z"])),
                }
                for R in R_list
            },
        }
    return {
        "model": "2D_O3_Centerless_Heisenberg_SigmaModel",
        "L": L,
        "center_symmetry": "NONE (centerless S^2)",
        "exact_haar_kappa4_z": -2.0 / 15.0,
        "runs": results,
    }


# =============================================================================
# 3. 4D SU(2) Lattice Gauge Theory (Quaternion S^3 — Direct Milestone F38 Test!)
# =============================================================================
def q_mul(a: torch.Tensor, b: torch.Tensor) -> torch.Tensor:
    """Quaternion product on (..., 4): (a0, a1, a2, a3) * (b0, b1, b2, b3)."""
    a0, a1, a2, a3 = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    b0, b1, b2, b3 = b[..., 0], b[..., 1], b[..., 2], b[..., 3]
    return torch.stack([
        a0 * b0 - a1 * b1 - a2 * b2 - a3 * b3,
        a0 * b1 + a1 * b0 + a2 * b3 - a3 * b2,
        a0 * b2 - a1 * b3 + a2 * b0 + a3 * b1,
        a0 * b3 + a1 * b2 - a2 * b1 + a3 * b0,
    ], dim=-1)


def q_conj(a: torch.Tensor) -> torch.Tensor:
    return torch.stack([a[..., 0], -a[..., 1], -a[..., 2], -a[..., 3]], dim=-1)


def su2_staples_4d(U: torch.Tensor, mu: int) -> torch.Tensor:
    """Sum of 6 quaternion staples for link mu on (L, L, L, L, 4, 4)."""
    st = torch.zeros(U.shape[:4] + (4,), dtype=torch.float64, device=U.device)
    for nu in range(4):
        if nu == mu:
            continue
        u_nu_xpmu = torch.roll(U[..., nu, :], shifts=-1, dims=mu)
        u_mu_xpnu = torch.roll(U[..., mu, :], shifts=-1, dims=nu)
        u_nu_x = U[..., nu, :]
        st = st + q_mul(q_mul(u_nu_xpmu, q_conj(u_mu_xpnu)), q_conj(u_nu_x))

        u_nu_xpmu_mnu = torch.roll(u_nu_xpmu, shifts=1, dims=nu)
        u_mu_xmnu = torch.roll(U[..., mu, :], shifts=1, dims=nu)
        u_nu_xmnu = torch.roll(U[..., nu, :], shifts=1, dims=nu)
        st = st + q_mul(q_mul(q_conj(u_nu_xpmu_mnu), q_conj(u_mu_xmnu)), u_nu_xmnu)
    return st


def su2_spatial_ape_smear(U: torch.Tensor, n_steps: int = 4, alpha: float = 0.5) -> torch.Tensor:
    out = U.clone()
    for _ in range(n_steps):
        new_U = out.clone()
        for mu in (1, 2, 3):
            st = torch.zeros(out.shape[:4] + (4,), dtype=torch.float64, device=out.device)
            for nu in (1, 2, 3):
                if nu == mu:
                    continue
                u_nu_xpmu = torch.roll(out[..., nu, :], shifts=-1, dims=mu)
                u_mu_xpnu = torch.roll(out[..., mu, :], shifts=-1, dims=nu)
                u_nu_x = out[..., nu, :]
                # Path parallel to U_mu(x): U_nu(x) * U_mu(x+nu) * U_nu(x+mu)^dagger
                st = st + q_mul(q_mul(u_nu_x, u_mu_xpnu), q_conj(u_nu_xpmu))

                u_nu_xmnu = torch.roll(out[..., nu, :], shifts=1, dims=nu)
                u_mu_xmnu = torch.roll(out[..., mu, :], shifts=1, dims=nu)
                u_nu_xpmu_mnu = torch.roll(u_nu_xpmu, shifts=1, dims=nu)
                st = st + q_mul(q_mul(q_conj(u_nu_xmnu), u_mu_xmnu), u_nu_xpmu_mnu)
            comb = (1.0 - alpha) * out[..., mu, :] + (alpha / 4.0) * st
            new_U[..., mu, :] = comb / torch.linalg.norm(comb, dim=-1, keepdim=True).clamp(min=1e-12)
        out = new_U
    return out


def su2_spatial_wilson_loops(U: torch.Tensor, max_r: int = 4) -> dict[int, dict]:
    """Measure R x R spatial loops on 4D SU(2): F38 Weyl thermometer & kappa_4."""
    res = {}
    for R in range(1, max_r + 1):
        a0_vals = []
        for mu, nu in ((1, 2), (1, 3), (2, 3)):
            # Bottom +mu
            W = torch.zeros(U.shape[:4] + (4,), dtype=torch.float64, device=U.device)
            W[..., 0] = 1.0
            for k in range(R):
                W = q_mul(W, torch.roll(U[..., mu, :], shifts=-k, dims=mu))
            # Right +nu
            base_right = torch.roll(U[..., nu, :], shifts=-R, dims=mu)
            for k in range(R):
                W = q_mul(W, torch.roll(base_right, shifts=-k, dims=nu))
            # Top -mu
            base_top = torch.roll(U[..., mu, :], shifts=-R, dims=nu)
            for k in range(R - 1, -1, -1):
                W = q_mul(W, q_conj(torch.roll(base_top, shifts=-k, dims=mu)))
            # Left -nu
            for k in range(R - 1, -1, -1):
                W = q_mul(W, q_conj(torch.roll(U[..., nu, :], shifts=-k, dims=nu)))
            a0_vals.append(W[..., 0].reshape(-1))
        x = torch.cat(a0_vals)  # sunChar 2 W = cos(theta) = W[..., 0]
        weyl_sq = 4.0 * (1.0 - x ** 2)  # |Delta_SU2(theta)|^2 = 4 sin^2(theta), Haar avg = 3.0
        mu1 = x.mean().item()
        dx = x - mu1
        m2 = (dx ** 2).mean().item()
        m4 = (dx ** 4).mean().item()
        res[R] = {
            "mean_chi2": mu1,
            "weyl_sq_mean": weyl_sq.mean().item(),
            "theta_su2_weyl": weyl_sq.mean().item() / 3.0,
            "var": m2,
            "kappa4": m4 - 3.0 * (m2 ** 2),
        }
    return res


def run_su2_4d(device: torch.device, L: int = 8, betas: tuple[float, ...] = (0.0, 2.30),
               n_therm: int = 40, n_meas: int = 20) -> dict:
    torch.manual_seed(57803)
    coords = torch.arange(L, device=device)
    parity = (coords[:, None, None, None] + coords[None, :, None, None] +
              coords[None, None, :, None] + coords[None, None, None, :]) % 2
    masks = [parity == 0, parity == 1]

    runs = {}
    for beta in betas:
        U = torch.randn((L, L, L, L, 4, 4), dtype=torch.float64, device=device)
        U = U / torch.linalg.norm(U, dim=-1, keepdim=True)

        def sweep():
            if beta == 0.0:
                G = torch.randn_like(U)
                U.copy_(G / torch.linalg.norm(G, dim=-1, keepdim=True))
                return
            for mu in range(4):
                for m in masks:
                    st = su2_staples_4d(U, mu)
                    # Overrelaxation reflection on S^3
                    st_n = torch.linalg.norm(st, dim=-1, keepdim=True).clamp(min=1e-12)
                    st_hat = st / st_n
                    cur = U[..., mu, :]
                    # Reflect: u' = 2 (u . st_hat^*) st_hat^* - u (since Re Tr(u * st) = 2 * dot(u, q_conj(st)))
                    st_c = q_conj(st_hat)
                    refl = 2.0 * (cur * st_c).sum(dim=-1, keepdim=True) * st_c - cur
                    refl = refl / torch.linalg.norm(refl, dim=-1, keepdim=True).clamp(min=1e-12)
                    U[..., mu, :] = torch.where(m.unsqueeze(-1), refl, cur)

                    # Metropolis step
                    cur = U[..., mu, :]
                    eps = 0.45
                    prop = cur + torch.randn_like(cur) * eps
                    prop = prop / torch.linalg.norm(prop, dim=-1, keepdim=True).clamp(min=1e-12)
                    # Action S = beta * (1/2) Re Tr(U * st) = beta * (U . q_conj(st))
                    s_old = (cur * q_conj(st)).sum(dim=-1)
                    s_new = (prop * q_conj(st)).sum(dim=-1)
                    dS = beta * (s_new - s_old)
                    acc = (torch.rand(U.shape[:4], dtype=torch.float64, device=device) <
                           torch.exp(torch.clamp(dS, max=0.0))) & m
                    U[..., mu, :] = torch.where(acc.unsqueeze(-1), prop, cur)

        for _ in range(n_therm if beta > 0 else 2):
            sweep()

        agg = {R: {"weyl": [], "theta": [], "kappa4": [], "chi2": []} for R in range(1, 5)}
        for _ in range(n_meas):
            for _ in range(3 if beta > 0 else 1):
                sweep()
            target_U = U if beta == 0.0 else su2_spatial_ape_smear(U, n_steps=4, alpha=0.5)
            meas = su2_spatial_wilson_loops(target_U, max_r=4)
            for R in range(1, 5):
                agg[R]["weyl"].append(meas[R]["weyl_sq_mean"])
                agg[R]["theta"].append(meas[R]["theta_su2_weyl"])
                agg[R]["kappa4"].append(meas[R]["kappa4"])
                agg[R]["chi2"].append(meas[R]["mean_chi2"])

        runs[f"beta_{beta:.2f}"] = {
            "beta": beta,
            "by_R": {
                str(R): {
                    "mean_chi2": float(np.mean(agg[R]["chi2"])),
                    "weyl_sq_mean": float(np.mean(agg[R]["weyl"])),
                    "theta_su2_weyl": float(np.mean(agg[R]["theta"])),
                    "kappa4": float(np.mean(agg[R]["kappa4"])),
                }
                for R in range(1, 5)
            },
        }
    return {
        "model": "4D_SU2_Lattice_Gauge_Theory_F38_Anchor",
        "L": L,
        "exact_haar_weyl_sq": 3.0,
        "exact_haar_kappa4": -1.0 / 16.0,
        "runs": runs,
    }


# =============================================================================
# 4. 4D SU(3) Lattice Gauge Theory (Direct Milestone F37 & F6 Anchor!)
# =============================================================================
def random_su3_haar(shape: tuple[int, ...], device: torch.device) -> torch.Tensor:
    """Generate Haar-distributed SU(3) matrices via complex Ginibre QR + det phase fix."""
    Z = torch.complex(
        torch.randn(shape + (3, 3), dtype=torch.float64, device=device),
        torch.randn(shape + (3, 3), dtype=torch.float64, device=device),
    )
    Q, R = torch.linalg.qr(Z)
    diag = torch.diagonal(R, dim1=-2, dim2=-1)
    ph = diag / diag.abs().clamp(min=1e-12)
    Q = Q * ph.unsqueeze(-2)
    det = torch.linalg.det(Q)
    ang = torch.angle(det) / 3.0
    Q = Q * torch.exp(-1j * ang)[..., None, None]
    return Q


def project_su3(M: torch.Tensor) -> torch.Tensor:
    """Fast exact Gram-Schmidt + conjugate cross-product projection onto SU(3) (zero SVD)."""
    r0 = M[..., 0, :]
    r0 = r0 / torch.linalg.norm(r0, dim=-1, keepdim=True).clamp(min=1e-12)
    r1 = M[..., 1, :]
    proj = (r0.conj() * r1).sum(dim=-1, keepdim=True)
    r1 = r1 - proj * r0
    r1 = r1 / torch.linalg.norm(r1, dim=-1, keepdim=True).clamp(min=1e-12)
    # r2 = conj(r0 x r1) guarantees unitarity AND det = +1 identically!
    r2 = torch.stack([
        (r0[..., 1] * r1[..., 2] - r0[..., 2] * r1[..., 1]).conj(),
        (r0[..., 2] * r1[..., 0] - r0[..., 0] * r1[..., 2]).conj(),
        (r0[..., 0] * r1[..., 1] - r0[..., 1] * r1[..., 0]).conj(),
    ], dim=-1)
    return torch.stack([r0, r1, r2], dim=-2)


def su3_staples_4d(U: torch.Tensor, mu: int) -> torch.Tensor:
    st = torch.zeros(U.shape[:4] + (3, 3), dtype=torch.complex128, device=U.device)
    for nu in range(4):
        if nu == mu:
            continue
        u_nu_xpmu = torch.roll(U[..., nu, :, :], shifts=-1, dims=mu)
        u_mu_xpnu = torch.roll(U[..., mu, :, :], shifts=-1, dims=nu)
        u_nu_x = U[..., nu, :, :]
        st = st + u_nu_xpmu @ u_mu_xpnu.conj().transpose(-2, -1) @ u_nu_x.conj().transpose(-2, -1)

        u_nu_xpmu_mnu = torch.roll(u_nu_xpmu, shifts=1, dims=nu)
        u_mu_xmnu = torch.roll(U[..., mu, :, :], shifts=1, dims=nu)
        u_nu_xmnu = torch.roll(U[..., nu, :, :], shifts=1, dims=nu)
        st = st + u_nu_xpmu_mnu.conj().transpose(-2, -1) @ u_mu_xmnu.conj().transpose(-2, -1) @ u_nu_xmnu
    return st


def su3_spatial_ape_smear(U: torch.Tensor, n_steps: int = 4, alpha: float = 0.5) -> torch.Tensor:
    out = U.clone()
    for _ in range(n_steps):
        new_U = out.clone()
        for mu in (1, 2, 3):
            st = torch.zeros(out.shape[:4] + (3, 3), dtype=torch.complex128, device=out.device)
            for nu in (1, 2, 3):
                if nu == mu:
                    continue
                u_nu_xpmu = torch.roll(out[..., nu, :, :], shifts=-1, dims=mu)
                u_mu_xpnu = torch.roll(out[..., mu, :, :], shifts=-1, dims=nu)
                u_nu_x = out[..., nu, :, :]
                st = st + u_nu_x @ u_mu_xpnu @ u_nu_xpmu.conj().transpose(-2, -1)

                u_nu_xmnu = torch.roll(out[..., nu, :, :], shifts=1, dims=nu)
                u_mu_xmnu = torch.roll(out[..., mu, :, :], shifts=1, dims=nu)
                u_nu_xpmu_mnu = torch.roll(u_nu_xpmu, shifts=1, dims=nu)
                st = st + u_nu_xmnu.conj().transpose(-2, -1) @ u_mu_xmnu @ u_nu_xpmu_mnu
            comb = (1.0 - alpha) * out[..., mu, :, :] + (alpha / 4.0) * st
            new_U[..., mu, :, :] = project_su3(comb)
        out = new_U
    return out


def su3_weyl_vandermonde_sq(W: torch.Tensor) -> torch.Tensor:
    """Exact |Delta_SU3(W)|^2 = 27 - 18|t|^2 - |t|^4 + 8 Re(t^3) for t = Tr(W) (zero eigvals!)."""
    t = torch.diagonal(W, dim1=-2, dim2=-1).sum(dim=-1)
    t2 = (t.real ** 2 + t.imag ** 2)
    re_t3 = (t ** 3).real
    return (27.0 - 18.0 * t2 - t2 ** 2 + 8.0 * re_t3).clamp(min=0.0)


def su3_spatial_wilson_loops(U: torch.Tensor, max_r: int = 4) -> dict[int, dict]:
    res = {}
    for R in range(1, max_r + 1):
        chi_list = []
        weyl_list = []
        for mu, nu in ((1, 2), (1, 3), (2, 3)):
            W = torch.eye(3, dtype=torch.complex128, device=U.device).expand(U.shape[:4] + (3, 3)).clone()
            for k in range(R):
                W = W @ torch.roll(U[..., mu, :, :], shifts=-k, dims=mu)
            base_right = torch.roll(U[..., nu, :, :], shifts=-R, dims=mu)
            for k in range(R):
                W = W @ torch.roll(base_right, shifts=-k, dims=nu)
            base_top = torch.roll(U[..., mu, :, :], shifts=-R, dims=nu)
            for k in range(R - 1, -1, -1):
                W = W @ torch.roll(base_top, shifts=-k, dims=mu).conj().transpose(-2, -1)
            for k in range(R - 1, -1, -1):
                W = W @ torch.roll(U[..., nu, :, :], shifts=-k, dims=nu).conj().transpose(-2, -1)
            tr = torch.diagonal(W, dim1=-2, dim2=-1).sum(dim=-1).real / 3.0
            chi_list.append(tr.reshape(-1))
            weyl_list.append(su3_weyl_vandermonde_sq(W).reshape(-1))
        x = torch.cat(chi_list)
        w = torch.cat(weyl_list)
        mu1 = x.mean().item()
        dx = x - mu1
        res[R] = {
            "mean_chi3": mu1,
            "weyl_sq_mean": w.mean().item(),
            "theta_su3_weyl": w.mean().item() / 15.0,
            "var": (dx ** 2).mean().item(),
            "kappa3": (dx ** 3).mean().item(),
        }
    return res


def run_su3_4d(device: torch.device, L: int = 8, betas: tuple[float, ...] = (0.0, 5.70, 6.20),
               n_therm: int = 35, n_meas: int = 16) -> dict:
    torch.manual_seed(57804)
    coords = torch.arange(L, device=device)
    parity = (coords[:, None, None, None] + coords[None, :, None, None] +
              coords[None, None, :, None] + coords[None, None, None, :]) % 2
    masks = [parity == 0, parity == 1]

    # Fast Cabibbo-Marinari SU(2) subgroup Metropolis step (zero matrix_exp, pure CUDA elementwise!)
    def cm_step(cur: torch.Tensor, st: torch.Tensor, mask: torch.Tensor, beta_val: float, eps: float) -> torch.Tensor:
        for i, j in ((0, 1), (1, 2), (0, 2)):
            # Random small SU(2) matrix R = a0 I + i (a1 sigma1 + a2 sigma2 + a3 sigma3)
            q = torch.randn(cur.shape[:-2] + (4,), dtype=torch.float64, device=device)
            q[..., 0] = 1.0
            q[..., 1:] = q[..., 1:] * eps
            q = q / torch.linalg.norm(q, dim=-1, keepdim=True)
            z1 = torch.complex(q[..., 0], q[..., 3])
            z2 = torch.complex(q[..., 2], q[..., 1])
            # Left-multiply rows i, j of cur by [[z1, z2], [-z2*, z1*]]
            ri = cur[..., i, :]
            rj = cur[..., j, :]
            new_ri = z1.unsqueeze(-1) * ri + z2.unsqueeze(-1) * rj
            new_rj = -z2.conj().unsqueeze(-1) * ri + z1.conj().unsqueeze(-1) * rj
            # Delta Re Tr((prop - cur) * st) only involves rows i, j of cur and cols i, j of st
            old_tr = (ri * st[..., :, i]).sum(dim=-1).real + (rj * st[..., :, j]).sum(dim=-1).real
            new_tr = (new_ri * st[..., :, i]).sum(dim=-1).real + (new_rj * st[..., :, j]).sum(dim=-1).real
            dS = (beta_val / 3.0) * (new_tr - old_tr)
            acc = (torch.rand(cur.shape[:-2], dtype=torch.float64, device=device) <
                   torch.exp(torch.clamp(dS, max=0.0))) & mask
            cur = cur.clone()
            cur[..., i, :] = torch.where(acc.unsqueeze(-1), new_ri, ri)
            cur[..., j, :] = torch.where(acc.unsqueeze(-1), new_rj, rj)
        return cur

    runs = {}
    for beta in betas:
        if beta == 0.0:
            U = random_su3_haar((L, L, L, L, 4), device)
        else:
            U = torch.eye(3, dtype=torch.complex128, device=device).expand((L, L, L, L, 4, 3, 3)).clone()

        def sweep():
            if beta == 0.0:
                U.copy_(random_su3_haar((L, L, L, L, 4), device))
                return
            for mu in range(4):
                for m in masks:
                    st = su3_staples_4d(U, mu)
                    cur = U[..., mu, :, :]
                    for _ in range(2):
                        cur = cm_step(cur, st, m, beta, 0.25)
                    U[..., mu, :, :] = cur

        for _ in range(n_therm if beta > 0 else 1):
            sweep()

        agg = {R: {"weyl": [], "theta": [], "kappa3": [], "chi3": []} for R in range(1, 5)}
        for _ in range(n_meas):
            for _ in range(2 if beta > 0 else 1):
                sweep()
            target_U = U if beta == 0.0 else su3_spatial_ape_smear(U, n_steps=4, alpha=0.5)
            meas = su3_spatial_wilson_loops(target_U, max_r=4)
            for R in range(1, 5):
                agg[R]["weyl"].append(meas[R]["weyl_sq_mean"])
                agg[R]["theta"].append(meas[R]["theta_su3_weyl"])
                agg[R]["kappa3"].append(meas[R]["kappa3"])
                agg[R]["chi3"].append(meas[R]["mean_chi3"])

        runs[f"beta_{beta:.2f}"] = {
            "beta": beta,
            "by_R": {
                str(R): {
                    "mean_chi3": float(np.mean(agg[R]["chi3"])),
                    "weyl_sq_mean": float(np.mean(agg[R]["weyl"])),
                    "theta_su3_weyl": float(np.mean(agg[R]["theta"])),
                    "kappa3": float(np.mean(agg[R]["kappa3"])),
                }
                for R in range(1, 5)
            },
        }
    return {
        "model": "4D_SU3_Lattice_Gauge_Theory_F37_F6_Anchor",
        "L": L,
        "exact_haar_weyl_sq": 15.0,
        "exact_haar_kappa3": 1.0 / 108.0,
        "runs": runs,
    }


def run_probe_578(quick: bool = False) -> dict:
    t0 = time.time()
    device = get_device()
    u1_res = run_u1_control(device, L=8, beta=1.15, n_therm=15 if quick else 40, n_meas=8 if quick else 20)
    o3_res = run_o3_2d_heisenberg(device, L=64, betas=(1.20, 1.50),
                                  n_therm=50 if quick else 120, n_meas=18 if quick else 40)
    su2_res = run_su2_4d(device, L=8, betas=(0.0, 2.30), n_therm=15 if quick else 45, n_meas=8 if quick else 20)
    su3_res = run_su3_4d(device, L=8, betas=(0.0, 5.70, 6.20), n_therm=12 if quick else 35, n_meas=6 if quick else 16)

    # Gate checks (strictly falsifiable scientific diagnostics!)
    u1_r4 = u1_res["by_R"]["4"]["theta_disorder"]
    su2_r4 = su2_res["runs"]["beta_2.30"]["by_R"]["4"]["theta_su2_weyl"]
    su3_ir_r4 = su3_res["runs"]["beta_5.70"]["by_R"]["4"]["theta_su3_weyl"]
    u1_frozen_coulomb = (
        u1_r4 < 0.35
        and u1_r4 < 0.5 * su2_r4
        and u1_r4 < 0.5 * su3_ir_r4
        and u1_res["by_R"]["4"]["kappa4"] > 0.0
    )
    o3_melts_without_center = (
        o3_res["runs"]["beta_1.20"]["by_R"]["16"]["theta_o3_disorder"] >
        o3_res["runs"]["beta_1.20"]["by_R"]["1"]["theta_o3_disorder"] + 0.30
        and o3_res["runs"]["beta_1.20"]["by_R"]["16"]["beta_eff_langevin"] < 0.50
    )
    su2_f38_haar_verified = (
        abs(su2_res["runs"]["beta_0.00"]["by_R"]["1"]["weyl_sq_mean"] - 3.0) < 0.10
        and abs(su2_res["runs"]["beta_0.00"]["by_R"]["1"]["kappa4"] - (-1.0 / 16.0)) < 0.01
    )
    su2_crossover_melts_and_turns_negative_k4 = (
        su2_r4 > su2_res["runs"]["beta_2.30"]["by_R"]["1"]["theta_su2_weyl"] + 0.25
        and su2_res["runs"]["beta_2.30"]["by_R"]["4"]["kappa4"] < -0.01
    )
    su3_f37_haar_verified = (
        abs(su3_res["runs"]["beta_0.00"]["by_R"]["1"]["weyl_sq_mean"] - 15.0) < 0.35
        and abs(su3_res["runs"]["beta_0.00"]["by_R"]["1"]["kappa3"] - (1.0 / 108.0)) < 0.003
    )
    su3_ir_melts_faster_than_uv = (
        su3_ir_r4 > su3_res["runs"]["beta_5.70"]["by_R"]["1"]["theta_su3_weyl"] + 0.25
        and su3_ir_r4 > su3_res["runs"]["beta_6.20"]["by_R"]["4"]["theta_su3_weyl"]
    )
    su3_ir_baryon_cubic_flips_positive_at_r4 = (
        su3_res["runs"]["beta_5.70"]["by_R"]["3"]["kappa3"] < 0.0
        and su3_res["runs"]["beta_5.70"]["by_R"]["4"]["kappa3"] > 0.0
    )

    gates = {
        "u1_coulomb_stays_frozen_cold_vs_nonabelian": bool(u1_frozen_coulomb),
        "o3_centerless_melts_across_desert": bool(o3_melts_without_center),
        "su2_f38_haar_weyl_3_and_kappa4_neg_1_16_verified": bool(su2_f38_haar_verified),
        "su2_crossover_melts_and_recovers_negative_kappa4": bool(su2_crossover_melts_and_turns_negative_k4),
        "su3_f37_haar_weyl_15_and_kappa3_pos_1_108_verified": bool(su3_f37_haar_verified),
        "su3_ir_melts_faster_than_uv_femtovolume": bool(su3_ir_melts_faster_than_uv),
        "su3_ir_baryon_cubic_flips_positive_at_r4": bool(su3_ir_baryon_cubic_flips_positive_at_r4),
    }

    payload = {
        "probe_id": "probe_578_wall1_crossover_desert_o3_su2_su3_u1_gpu",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.time() - t0, 3),
        "epistemic_tier": "Tier 1A (verified-finite GPU empirical stress test; Clay Tier 2 STRICTLY OPEN)",
        "models": {
            "u1_4d": u1_res,
            "o3_2d": o3_res,
            "su2_4d": su2_res,
            "su3_4d": su3_res,
        },
        "gates": gates,
        "all_gates_pass": bool(all(gates.values())),
    }
    raw = json.dumps(payload, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    return payload


if __name__ == "__main__":
    res = run_probe_578(quick=False)
    out_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "reports",
        "probe_578_wall1_crossover_desert_o3_su2_su3_u1_gpu.json",
    )
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(res, f, indent=2)
    print(json.dumps({
        "device": res["device"],
        "gpu_name": res["gpu_name"],
        "elapsed_seconds": res["elapsed_seconds"],
        "gates": res["gates"],
        "all_gates_pass": res["all_gates_pass"],
        "sha256": res["sha256"],
    }, indent=2))
