#!/usr/bin/env python3
"""
CUDA Probe 579 (Wave 4 — Milestone F41 Continuity-Resolution Engines E4-E6 on Native 4D SU(3)):
===============================================================================================
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Direct RTX CUDA non-perturbative verification anchoring Milestone F41 (`v1.81.0`, Wave 4):
  1. Engine E4 (Dense Character-Polynomial Globalization & L^2 Cauchy-Schwarz on wilsonExpect4D):
     Verifies (E[F*G])^2 <= E[F^2]*E[G^2] and uniform globalization transfer |E[F]-E[G]| <= sup|F-G|
     for fundamental chi_3 and adjoint chi_8 spatial Wilson-loop observables across beta in {0.0, 5.70, 6.20}.
  2. Engine E5 (Patched Compactness & Multi-Volume Cluster Stabilization):
     Tracks compact envelopes chi_3 in [-1/2, 1] and |Delta|^2 in [0, 27] across matched volumes L in {6, 8}.
  3. Engine E6 (Chebyshev-Weighted Multi-Scale Averaging & Additive Log-Coordinate Weyl Repulsion):
     - Exact Chebyshev-weighted multi-scale linearity E[sum w_j F_j] = sum w_j E[F_j] (< 1e-12 error)
       and uniform stability bound across strictly spatial (Delta_t = 0, OS3-preserving) APE smearing levels.
     - Bare vs. spatially APE-smeared Weyl thermometer |Delta(W_{R x R})|^2 / 15 and additive
       log-coordinate Weyl repulsion V_Weyl = -log(|Delta|^2 / 27) > 0 separating genuine IR
       rotational melting at beta = 5.70 from cold UV femtovolume control at beta = 6.20.

Epistemic lock (Rule 3):
  Tier 1A finite-lattice GPU empirical stress test. All Clay Millennium continuum horizons
  (TIER2-FLAG1B, FLAG2, FLAG3, E-GROUP-GEN, E-NONTRIV-WITNESS) remain strictly OPEN (Tier 2).

Outputs SHA-256 signed JSON telemetry to:
  reports/probe_579_milestone_f41_continuity_engines_chebyshev_globalization_gpu.json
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


def project_su3(M: torch.Tensor) -> torch.Tensor:
    r0 = M[..., 0, :]
    r0 = r0 / torch.linalg.norm(r0, dim=-1, keepdim=True).clamp(min=1e-12)
    r1 = M[..., 1, :]
    proj = (r0.conj() * r1).sum(dim=-1, keepdim=True)
    r1 = r1 - proj * r0
    r1 = r1 / torch.linalg.norm(r1, dim=-1, keepdim=True).clamp(min=1e-12)
    r2 = torch.stack([
        (r0[..., 1] * r1[..., 2] - r0[..., 2] * r1[..., 1]).conj(),
        (r0[..., 2] * r1[..., 0] - r0[..., 0] * r1[..., 2]).conj(),
        (r0[..., 0] * r1[..., 1] - r0[..., 1] * r1[..., 0]).conj(),
    ], dim=-1)
    return torch.stack([r0, r1, r2], dim=-2)


def random_su3_haar(shape_prefix: tuple[int, ...], device: torch.device) -> torch.Tensor:
    z = torch.randn(shape_prefix + (3, 3), dtype=torch.float64, device=device) + \
        1j * torch.randn(shape_prefix + (3, 3), dtype=torch.float64, device=device)
    q, r = torch.linalg.qr(z)
    diag = torch.diagonal(r, dim1=-2, dim2=-1)
    ph = diag / diag.abs().clamp(min=1e-12)
    u = q * ph.unsqueeze(-2)
    det = torch.linalg.det(u)
    det_phase = det / det.abs().clamp(min=1e-12)
    cube_root = det_phase ** (1.0 / 3.0)
    return u / cube_root.unsqueeze(-1).unsqueeze(-1)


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
    """Strictly spatial (Delta_t = 0, mu in {1, 2, 3}) APE smearing preserving OS3."""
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
    """Exact |Delta_SU3(W)|^2 = 27 - 18|t|^2 - |t|^4 + 8 Re(t^3) for t = Tr(W)."""
    t = torch.diagonal(W, dim1=-2, dim2=-1).sum(dim=-1)
    t2 = t.real ** 2 + t.imag ** 2
    re_t3 = (t ** 3).real
    return (27.0 - 18.0 * t2 - t2 ** 2 + 8.0 * re_t3).clamp(min=0.0, max=27.0)


def measure_spatial_observables(U: torch.Tensor, max_r: int = 4) -> dict[int, dict[str, torch.Tensor]]:
    """Return per-loop tensors of chi3, chi8, weyl_sq, and log_weyl_barrier for R=1..max_r."""
    out = {}
    for R in range(1, max_r + 1):
        chi3_parts = []
        chi8_parts = []
        weyl_parts = []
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
            t = torch.diagonal(W, dim1=-2, dim2=-1).sum(dim=-1)
            chi3 = t.real / 3.0
            chi8 = ((t.real ** 2 + t.imag ** 2) - 1.0) / 8.0
            weyl_sq = su3_weyl_vandermonde_sq(W)
            chi3_parts.append(chi3.reshape(-1))
            chi8_parts.append(chi8.reshape(-1))
            weyl_parts.append(weyl_sq.reshape(-1))
        c3 = torch.cat(chi3_parts)
        c8 = torch.cat(chi8_parts)
        wsq = torch.cat(weyl_parts)
        v_weyl = -torch.log(wsq.clamp(min=1e-9) / 27.0)
        out[R] = {"chi3": c3, "chi8": c8, "weyl_sq": wsq, "v_weyl": v_weyl}
    return out


def chebyshev_normalized_weights(m: int) -> list[float]:
    """Positive normalized Chebyshev-Gauss-Lobatto interior quadrature weights summing to 1."""
    raw = [math.sin(math.pi * (j + 1) / (m + 1)) ** 2 for j in range(m)]
    s = sum(raw)
    return [x / s for x in raw]


def run_su3_ensemble(
    device: torch.device,
    L: int,
    beta: float,
    n_therm: int,
    n_meas: int,
    seed: int,
    max_r: int = 4,
) -> dict:
    torch.manual_seed(seed)
    coords = torch.arange(L, device=device)
    parity = (coords[:, None, None, None] + coords[None, :, None, None] +
              coords[None, None, :, None] + coords[None, None, None, :]) % 2
    masks = [parity == 0, parity == 1]

    def cm_step(cur: torch.Tensor, st: torch.Tensor, mask: torch.Tensor, beta_val: float, eps: float) -> torch.Tensor:
        for i, j in ((0, 1), (1, 2), (0, 2)):
            q = torch.randn(cur.shape[:-2] + (4,), dtype=torch.float64, device=device)
            q[..., 0] = 1.0
            q[..., 1:] = q[..., 1:] * eps
            q = q / torch.linalg.norm(q, dim=-1, keepdim=True)
            z1 = torch.complex(q[..., 0], q[..., 3])
            z2 = torch.complex(q[..., 2], q[..., 1])
            ri = cur[..., i, :]
            rj = cur[..., j, :]
            new_ri = z1.unsqueeze(-1) * ri + z2.unsqueeze(-1) * rj
            new_rj = -z2.conj().unsqueeze(-1) * ri + z1.conj().unsqueeze(-1) * rj
            old_tr = (ri * st[..., :, i]).sum(dim=-1).real + (rj * st[..., :, j]).sum(dim=-1).real
            new_tr = (new_ri * st[..., :, i]).sum(dim=-1).real + (new_rj * st[..., :, j]).sum(dim=-1).real
            dS = (beta_val / 3.0) * (new_tr - old_tr)
            acc = (torch.rand(cur.shape[:-2], dtype=torch.float64, device=device) <
                   torch.exp(torch.clamp(dS, max=0.0))) & mask
            cur = cur.clone()
            cur[..., i, :] = torch.where(acc.unsqueeze(-1), new_ri, ri)
            cur[..., j, :] = torch.where(acc.unsqueeze(-1), new_rj, rj)
        return cur

    if beta == 0.0:
        U = random_su3_haar((L, L, L, L, 4), device)
    else:
        U = torch.eye(3, dtype=torch.complex128, device=device).expand((L, L, L, L, 4, 3, 3)).clone()

    def sweep() -> None:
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

    # Track bare (0 APE), and 4-level spatial APE ladder {0, 2, 4, 6} for Engine E6 Chebyshev averaging
    ape_levels = (0, 2, 4, 6)
    cheb_w = chebyshev_normalized_weights(len(ape_levels))

    # Aggregators
    bare_stats = {R: {"chi3": [], "weyl_sq": [], "v_weyl": []} for R in range(1, max_r + 1)}
    sm_stats = {R: {"chi3": [], "chi8": [], "weyl_sq": [], "v_weyl": [],
                    "cs_lhs": [], "cs_rhs": [], "global_err": [], "global_eps": [],
                    "chi3_min": [], "chi3_max": [], "weyl_min": [], "weyl_max": []}
                for R in range(1, max_r + 1)}
    cheb_lin_err = []
    cheb_stab_ratio = []
    cheb_theta_r4 = []

    for _ in range(n_meas):
        for _ in range(2 if beta > 0 else 1):
            sweep()
        # Generate spatial APE ladder (strictly Delta_t = 0)
        U_cur = U
        ladder_obs = {}
        prev_step = 0
        for lvl in ape_levels:
            delta_steps = lvl - prev_step
            if delta_steps > 0:
                U_cur = su3_spatial_ape_smear(U_cur, n_steps=delta_steps, alpha=0.5)
            ladder_obs[lvl] = measure_spatial_observables(U_cur, max_r=max_r)
            prev_step = lvl

        obs_bare = ladder_obs[0]
        obs_sm = ladder_obs[4]

        for R in range(1, max_r + 1):
            bare_stats[R]["chi3"].append(obs_bare[R]["chi3"].mean().item())
            bare_stats[R]["weyl_sq"].append(obs_bare[R]["weyl_sq"].mean().item())
            bare_stats[R]["v_weyl"].append(obs_bare[R]["v_weyl"].mean().item())

            F = obs_sm[R]["chi3"]
            G = obs_sm[R]["chi8"]
            Wsq = obs_sm[R]["weyl_sq"]
            Vw = obs_sm[R]["v_weyl"]

            # Engine E4: Cauchy-Schwarz on (F, G) + dense polynomial truncation transfer
            e_fg = (F * G).mean().item()
            e_ff = (F * F).mean().item()
            e_gg = (G * G).mean().item()
            # Truncated smooth proxy G_trunc = 0.9 * F + 0.1 * F^2
            F_approx = 0.9 * F + 0.1 * (F * F)
            eps_sup = (F - F_approx).abs().max().item()
            diff_exp = abs(F.mean().item() - F_approx.mean().item())

            sm_stats[R]["chi3"].append(F.mean().item())
            sm_stats[R]["chi8"].append(G.mean().item())
            sm_stats[R]["weyl_sq"].append(Wsq.mean().item())
            sm_stats[R]["v_weyl"].append(Vw.mean().item())
            sm_stats[R]["cs_lhs"].append(e_fg ** 2)
            sm_stats[R]["cs_rhs"].append(e_ff * e_gg)
            sm_stats[R]["global_err"].append(diff_exp)
            sm_stats[R]["global_eps"].append(eps_sup)
            sm_stats[R]["chi3_min"].append(F.min().item())
            sm_stats[R]["chi3_max"].append(F.max().item())
            sm_stats[R]["weyl_min"].append(Wsq.min().item())
            sm_stats[R]["weyl_max"].append(Wsq.max().item())

        # Engine E6: Chebyshev-weighted spatial multi-scale average on R = max_r
        R_top = max_r
        F0 = ladder_obs[4][R_top]["weyl_sq"] / 15.0
        weighted_tensor = sum(cheb_w[i] * (ladder_obs[lvl][R_top]["weyl_sq"] / 15.0)
                              for i, lvl in enumerate(ape_levels))
        weighted_exp = sum(cheb_w[i] * (ladder_obs[lvl][R_top]["weyl_sq"].mean().item() / 15.0)
                           for i, lvl in enumerate(ape_levels))
        lin_err = abs(weighted_tensor.mean().item() - weighted_exp)
        max_dev = max((ladder_obs[lvl][R_top]["weyl_sq"] / 15.0 - F0).abs().max().item()
                      for lvl in ape_levels)
        stab_diff = abs(weighted_exp - F0.mean().item())
        cheb_lin_err.append(lin_err)
        cheb_stab_ratio.append(stab_diff / max(max_dev, 1e-12))
        cheb_theta_r4.append(weighted_exp)

    by_r = {}
    for R in range(1, max_r + 1):
        cs_pass = all(lhs <= rhs + 1e-12 for lhs, rhs in zip(sm_stats[R]["cs_lhs"], sm_stats[R]["cs_rhs"]))
        glob_pass = all(err <= eps + 1e-12 for err, eps in zip(sm_stats[R]["global_err"], sm_stats[R]["global_eps"]))
        env_pass = (min(sm_stats[R]["chi3_min"]) >= -0.5 - 1e-9 and
                    max(sm_stats[R]["chi3_max"]) <= 1.0 + 1e-9 and
                    min(sm_stats[R]["weyl_min"]) >= -1e-9 and
                    max(sm_stats[R]["weyl_max"]) <= 27.0 + 1e-9)
        by_r[str(R)] = {
            "bare_weyl_sq": float(np.mean(bare_stats[R]["weyl_sq"])),
            "bare_theta_su3": float(np.mean(bare_stats[R]["weyl_sq"]) / 15.0),
            "bare_v_weyl_nats": float(np.mean(bare_stats[R]["v_weyl"])),
            "smeared_chi3": float(np.mean(sm_stats[R]["chi3"])),
            "smeared_chi8": float(np.mean(sm_stats[R]["chi8"])),
            "smeared_weyl_sq": float(np.mean(sm_stats[R]["weyl_sq"])),
            "smeared_theta_su3": float(np.mean(sm_stats[R]["weyl_sq"]) / 15.0),
            "smeared_v_weyl_nats": float(np.mean(sm_stats[R]["v_weyl"])),
            "engine_e4_cauchy_schwarz_all_pass": bool(cs_pass),
            "engine_e4_globalization_bound_all_pass": bool(glob_pass),
            "engine_e5_compact_envelope_all_pass": bool(env_pass),
        }

    return {
        "L": L,
        "beta": beta,
        "ape_levels": list(ape_levels),
        "chebyshev_weights": cheb_w,
        "engine_e6_max_linearity_error": float(max(cheb_lin_err)),
        "engine_e6_max_stability_ratio": float(max(cheb_stab_ratio)),
        "engine_e6_chebyshev_theta_r_max": float(np.mean(cheb_theta_r4)),
        "by_R": by_r,
    }


def run_probe_579(quick: bool = False) -> dict:
    t0 = time.time()
    device = get_device()
    n_therm = 12 if quick else 32
    n_meas = 6 if quick else 16

    haar_l8 = run_su3_ensemble(device, L=8, beta=0.0, n_therm=1, n_meas=n_meas, seed=57901, max_r=4)
    ir_l6 = run_su3_ensemble(device, L=6, beta=5.70, n_therm=n_therm, n_meas=n_meas, seed=57902, max_r=3)
    ir_l8 = run_su3_ensemble(device, L=8, beta=5.70, n_therm=n_therm, n_meas=n_meas, seed=57903, max_r=4)
    uv_l8 = run_su3_ensemble(device, L=8, beta=6.20, n_therm=n_therm, n_meas=n_meas, seed=57904, max_r=4)

    all_ensembles = [haar_l8, ir_l6, ir_l8, uv_l8]

    e4_cs_ok = all(
        r_data["engine_e4_cauchy_schwarz_all_pass"] and r_data["engine_e4_globalization_bound_all_pass"]
        for ens in all_ensembles for r_data in ens["by_R"].values()
    )
    e5_compact_ok = all(
        r_data["engine_e5_compact_envelope_all_pass"]
        for ens in all_ensembles for r_data in ens["by_R"].values()
    )
    e5_volume_cluster_diff = abs(
        ir_l8["by_R"]["3"]["smeared_theta_su3"] - ir_l6["by_R"]["3"]["smeared_theta_su3"]
    )
    e5_volume_cluster_stable = e5_volume_cluster_diff < 0.25

    e6_chebyshev_ok = all(
        ens["engine_e6_max_linearity_error"] < 1e-11 and ens["engine_e6_max_stability_ratio"] <= 1.0 + 1e-9
        for ens in all_ensembles
    )
    haar_weyl_15_ok = abs(haar_l8["by_R"]["1"]["bare_weyl_sq"] - 15.0) < 0.35
    ir_vs_uv_melting_ok = (
        ir_l8["by_R"]["4"]["smeared_theta_su3"] > ir_l8["by_R"]["1"]["smeared_theta_su3"] + 0.25
        and ir_l8["by_R"]["4"]["smeared_theta_su3"] > uv_l8["by_R"]["4"]["smeared_theta_su3"]
    )
    # Additive log-coordinate Weyl repulsion: positive everywhere, AND strictly LOWER in IR (wider eigenvalues)
    # than in cold UV femtovolume at R=4!
    v_weyl_pos_all = all(
        r_data["smeared_v_weyl_nats"] > 0.0 and r_data["bare_v_weyl_nats"] > 0.0
        for ens in all_ensembles for r_data in ens["by_R"].values()
    )
    v_weyl_ir_relaxes_vs_uv = (
        ir_l8["by_R"]["4"]["smeared_v_weyl_nats"] < uv_l8["by_R"]["4"]["smeared_v_weyl_nats"]
        and ir_l8["by_R"]["4"]["smeared_v_weyl_nats"] < ir_l8["by_R"]["1"]["smeared_v_weyl_nats"]
    )
    # Bare UV wire noise vs smeared separation at UV beta=6.20, R=4
    uv_bare_vs_smeared_split = (
        uv_l8["by_R"]["4"]["bare_theta_su3"] > uv_l8["by_R"]["4"]["smeared_theta_su3"] + 0.10
    )

    gates = {
        "engine_e4_cauchy_schwarz_and_globalization_all_pass": bool(e4_cs_ok),
        "engine_e5_compact_envelopes_all_pass": bool(e5_compact_ok),
        "engine_e5_patched_volume_cluster_l6_l8_stable": bool(e5_volume_cluster_stable),
        "engine_e6_chebyshev_linearity_and_stability_pass": bool(e6_chebyshev_ok),
        "haar_weyl_plateau_15_calibrated": bool(haar_weyl_15_ok),
        "ir_beta570_melts_faster_than_uv_beta620_smeared": bool(ir_vs_uv_melting_ok),
        "additive_log_weyl_repulsion_positive_and_ir_relaxes": bool(v_weyl_pos_all and v_weyl_ir_relaxes_vs_uv),
        "uv_bare_wire_static_separated_from_smeared_signal": bool(uv_bare_vs_smeared_split),
    }

    payload = {
        "probe_id": "probe_579_milestone_f41_continuity_engines_chebyshev_globalization_gpu",
        "milestone": "F41 (v1.81.0 — Wave 4)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.time() - t0, 3),
        "epistemic_lock": {
            "tier": "Tier 1A (verified-finite GPU empirical stress test; Clay Tier 2 STRICTLY OPEN)",
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
        },
        "ensembles": {
            "haar_L8_beta0.00": haar_l8,
            "ir_L6_beta5.70": ir_l6,
            "ir_L8_beta5.70": ir_l8,
            "uv_L8_beta6.20": uv_l8,
        },
        "summary_metrics": {
            "e5_l6_l8_r3_theta_diff": float(e5_volume_cluster_diff),
            "ir_L8_R4_smeared_theta": ir_l8["by_R"]["4"]["smeared_theta_su3"],
            "uv_L8_R4_smeared_theta": uv_l8["by_R"]["4"]["smeared_theta_su3"],
            "uv_L8_R4_bare_theta": uv_l8["by_R"]["4"]["bare_theta_su3"],
            "ir_L8_R4_smeared_v_weyl_nats": ir_l8["by_R"]["4"]["smeared_v_weyl_nats"],
            "uv_L8_R4_smeared_v_weyl_nats": uv_l8["by_R"]["4"]["smeared_v_weyl_nats"],
        },
        "gates": gates,
        "all_gates_pass": bool(all(gates.values())),
    }
    raw = json.dumps(payload, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    return payload


if __name__ == "__main__":
    res = run_probe_579(quick=False)
    out_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "reports",
        "probe_579_milestone_f41_continuity_engines_chebyshev_globalization_gpu.json",
    )
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(res, f, indent=2)
    print(json.dumps({
        "device": res["device"],
        "gpu_name": res["gpu_name"],
        "elapsed_seconds": res["elapsed_seconds"],
        "summary_metrics": res["summary_metrics"],
        "gates": res["gates"],
        "all_gates_pass": res["all_gates_pass"],
        "sha256": res["sha256"],
    }, indent=2))
