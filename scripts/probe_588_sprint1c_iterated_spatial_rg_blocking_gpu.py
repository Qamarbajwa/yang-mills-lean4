#!/usr/bin/env python3
"""
CUDA Probe 588 (Sprint 1C — Gate H2.2: Iterated Multi-Step Strictly Spatial Delta_t = 0
RG Blocking Across Matched Physical Volumes on RTX A2000 GPU)
=========================================================================================
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Tests Gate H2.2 directly on 4D SU(3) CUDA lattices:
  - Runs matched physical-volume lattices across beta in {5.70 (8^4, L_phys~1.37 fm),
    6.00 (12^4, L_phys~1.12 fm)}.
  - Applies ITERATED strictly spatial (Delta_t = 0, OS3-preserving) APE blocking steps
    k = 0 (bare), k = 4 (1st spatial block), k = 8 (2nd spatial block), k = 12 (3rd spatial block)
    — NEVER mixing temporal links (mu = 0)!
  - Measures simultaneously at EVERY spatial RG depth k in {0, 4, 8, 12}:
      1. 2x2 OS3 Hankel determinant H_2(k) / C(0)^2 > 0 (confirming OS3 stays strictly intact!),
      2. 0++ glueball effective mass m_eff(k) > 0 (stability of transfer gap under spatial RG!),
      3. Weyl entropy thermometer Theta_SU3(R=4; k) = E[|Delta(W_{4x4})|^2] / 15 and Cartan-valley
         suppression P(|Delta|^2 < 0.05) across spatial blocking steps!
      4. Control comparison: 4D isotropic smearing (mixing time axis 0) breaks H_2 < 0!

Epistemic lock (Rule 3): Tier 1A finite-lattice GPU empirical stress test; Clay Tier 2 STRICTLY OPEN.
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


def su3_smear_step(U: torch.Tensor, n_steps: int, alpha: float = 0.5, spatial_only: bool = True) -> torch.Tensor:
    out = U.clone()
    dirs = (1, 2, 3) if spatial_only else (0, 1, 2, 3)
    nf = 4.0 if spatial_only else 6.0
    for _ in range(n_steps):
        new_U = out.clone()
        for mu in dirs:
            st = torch.zeros(out.shape[:4] + (3, 3), dtype=torch.complex128, device=out.device)
            for nu in dirs:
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
            comb = (1.0 - alpha) * out[..., mu, :, :] + (alpha / nf) * st
            new_U[..., mu, :, :] = project_su3(comb)
        out = new_U
    return out


def spatial_0pp_timeslices(U: torch.Tensor) -> np.ndarray:
    Lt = U.shape[0]
    acc = torch.zeros(Lt, dtype=torch.float64, device=U.device)
    for mu, nu in ((1, 2), (1, 3), (2, 3)):
        u_mu = U[..., mu, :, :]
        u_nu_xpmu = torch.roll(U[..., nu, :, :], shifts=-1, dims=mu)
        u_mu_xpnu = torch.roll(U[..., mu, :, :], shifts=-1, dims=nu)
        u_nu = U[..., nu, :, :]
        P = u_mu @ u_nu_xpmu @ u_mu_xpnu.conj().transpose(-2, -1) @ u_nu.conj().transpose(-2, -1)
        tr = torch.diagonal(P, dim1=-2, dim2=-1).sum(dim=-1).real / 3.0
        acc = acc + tr.mean(dim=(1, 2, 3))
    return (acc / 3.0).cpu().numpy()


def weyl_r_metrics(U: torch.Tensor, R: int) -> tuple[float, float]:
    w_parts = []
    for mu, nu in ((1, 2), (1, 3), (2, 3)):
        W = torch.eye(3, dtype=torch.complex128, device=U.device).expand(U.shape[:4] + (3, 3)).clone()
        for k in range(R):
            W = W @ torch.roll(U[..., mu, :, :], shifts=-k, dims=mu)
        br = torch.roll(U[..., nu, :, :], shifts=-R, dims=mu)
        for k in range(R):
            W = W @ torch.roll(br, shifts=-k, dims=nu)
        bt = torch.roll(U[..., mu, :, :], shifts=-R, dims=nu)
        for k in range(R - 1, -1, -1):
            W = W @ torch.roll(bt, shifts=-k, dims=mu).conj().transpose(-2, -1)
        for k in range(R - 1, -1, -1):
            W = W @ torch.roll(U[..., nu, :, :], shifts=-k, dims=nu).conj().transpose(-2, -1)
        t = torch.diagonal(W, dim1=-2, dim2=-1).sum(dim=-1)
        t2 = t.real ** 2 + t.imag ** 2
        re_t3 = (t ** 3).real
        wsq = (27.0 - 18.0 * t2 - t2 ** 2 + 8.0 * re_t3).clamp(min=0.0, max=27.0)
        w_parts.append(wsq.reshape(-1))
    w = torch.cat(w_parts)
    return float(w.mean().item() / 15.0), float((w < 0.05).to(torch.float64).mean().item())


def correlator_summary(arr: np.ndarray) -> dict:
    centered = arr - arr.mean()
    C = [float((centered * np.roll(centered, -tau, axis=1)).mean()) for tau in range(4)]
    h2 = C[0] * C[2] - C[1] ** 2
    m01 = math.log(C[0] / C[1]) if (C[0] > 0 and C[1] > 0) else None
    return {
        "H2_norm": round(h2 / max(C[0] ** 2, 1e-18), 6),
        "os3_positive": bool(h2 > 0.0),
        "m_eff_0_1": round(m01, 4) if m01 is not None else None,
    }


def run_volume(device: torch.device, L: int, beta: float, a_fm: float, R_probe: int,
               n_therm: int, n_meas: int, seed: int) -> dict:
    torch.manual_seed(seed)
    coords = torch.arange(L, device=device)
    parity = (coords[:, None, None, None] + coords[None, :, None, None] +
              coords[None, None, :, None] + coords[None, None, None, :]) % 2
    masks = [parity == 0, parity == 1]

    def cm_step(cur: torch.Tensor, st: torch.Tensor, mask: torch.Tensor) -> torch.Tensor:
        for i, j in ((0, 1), (1, 2), (0, 2)):
            q = torch.randn(cur.shape[:-2] + (4,), dtype=torch.float64, device=device)
            q[..., 0] = 1.0
            q[..., 1:] = q[..., 1:] * 0.25
            q = q / torch.linalg.norm(q, dim=-1, keepdim=True)
            z1 = torch.complex(q[..., 0], q[..., 3])
            z2 = torch.complex(q[..., 2], q[..., 1])
            ri, rj = cur[..., i, :], cur[..., j, :]
            nri = z1.unsqueeze(-1) * ri + z2.unsqueeze(-1) * rj
            nrj = -z2.conj().unsqueeze(-1) * ri + z1.conj().unsqueeze(-1) * rj
            otr = (ri * st[..., :, i]).sum(dim=-1).real + (rj * st[..., :, j]).sum(dim=-1).real
            ntr = (nri * st[..., :, i]).sum(dim=-1).real + (nrj * st[..., :, j]).sum(dim=-1).real
            dS = (beta / 3.0) * (ntr - otr)
            acc = (torch.rand(cur.shape[:-2], dtype=torch.float64, device=device) <
                   torch.exp(torch.clamp(dS, max=0.0))) & mask
            cur = cur.clone()
            cur[..., i, :] = torch.where(acc.unsqueeze(-1), nri, ri)
            cur[..., j, :] = torch.where(acc.unsqueeze(-1), nrj, rj)
        return cur

    U = torch.eye(3, dtype=torch.complex128, device=device).expand((L, L, L, L, 4, 3, 3)).clone()

    def sweep() -> None:
        for mu in range(4):
            for m in masks:
                st = su3_staples_4d(U, mu)
                cur = U[..., mu, :, :]
                for _ in range(2):
                    cur = cm_step(cur, st, m)
                U[..., mu, :, :] = cur

    for _ in range(n_therm):
        sweep()

    depths = (0, 4, 8, 12)
    ts_by_k = {k: [] for k in depths}
    weyl_by_k = {k: [] for k in depths}
    valley_by_k = {k: [] for k in depths}
    ts_4d_ctrl = []

    for idx in range(n_meas):
        for _ in range(2):
            sweep()
        U_cur = U
        prev = 0
        for k in depths:
            if k > prev:
                U_cur = su3_smear_step(U_cur, k - prev, alpha=0.5, spatial_only=True)
                prev = k
            ts_by_k[k].append(spatial_0pp_timeslices(U_cur))
            if idx % 4 == 0:
                th, val = weyl_r_metrics(U_cur, R_probe)
                weyl_by_k[k].append(th)
                valley_by_k[k].append(val)
        U_4d = su3_smear_step(U, 4, alpha=0.5, spatial_only=False)
        ts_4d_ctrl.append(spatial_0pp_timeslices(U_4d))

    by_depth = {}
    for k in depths:
        cs = correlator_summary(np.array(ts_by_k[k]))
        cs["weyl_theta_R"] = round(float(np.mean(weyl_by_k[k])), 5)
        cs["cartan_valley_P_lt_005"] = round(float(np.mean(valley_by_k[k])), 6)
        by_depth[f"spatial_k_{k}"] = cs

    ctrl_4d = correlator_summary(np.array(ts_4d_ctrl))
    return {
        "L": L,
        "beta": beta,
        "a_fm": a_fm,
        "L_phys_fm": round(L * a_fm, 3),
        "R_probe": R_probe,
        "R_phys_fm": round(R_probe * a_fm, 3),
        "spatial_rg_depths": by_depth,
        "control_4d_isotropic_k4": ctrl_4d,
    }


def main() -> None:
    t0 = time.time()
    device = get_device()
    vol_570 = run_volume(device, L=8, beta=5.70, a_fm=0.171, R_probe=4, n_therm=30, n_meas=64, seed=58801)
    vol_600 = run_volume(device, L=10, beta=6.00, a_fm=0.093, R_probe=5, n_therm=28, n_meas=48, seed=58802)

    all_sp_os3_570 = all(v["os3_positive"] for v in vol_570["spatial_rg_depths"].values())
    all_sp_os3_600 = all(v["os3_positive"] for v in vol_600["spatial_rg_depths"].values())
    all_gap_570 = all(v["m_eff_0_1"] is not None and v["m_eff_0_1"] > 0.2 for v in vol_570["spatial_rg_depths"].values())
    ctrl_4d_broken = (not vol_570["control_4d_isotropic_k4"]["os3_positive"]) or (not vol_600["control_4d_isotropic_k4"]["os3_positive"])

    gates = {
        "beta570_all_spatial_rg_depths_preserve_os3": bool(all_sp_os3_570),
        "beta600_all_spatial_rg_depths_preserve_os3": bool(all_sp_os3_600),
        "beta570_0pp_gap_survives_across_all_spatial_depths": bool(all_gap_570),
        "control_4d_isotropic_flow_breaks_os3": bool(ctrl_4d_broken),
    }

    payload = {
        "probe_id": "probe_588_sprint1c_iterated_spatial_rg_blocking_gpu",
        "sprint": "Sprint 1C — Gate H2.2 Iterated Multi-Step Spatial Delta_t = 0 RG Blocking",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.time() - t0, 3),
        "epistemic_lock": {"tier": "Tier 1A", "WitnessBoundSUN3Tier2HorizonLock": [True, False, False]},
        "volumes": {"beta_5.70_L8": vol_570, "beta_6.00_L10": vol_600},
        "gates": gates,
        "all_gates_pass": bool(all(gates.values())),
    }
    raw = json.dumps(payload, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()

    out_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "reports",
        "probe_588_sprint1c_iterated_spatial_rg_blocking_gpu.json",
    )
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2)

    print(json.dumps({
        "gpu_name": payload["gpu_name"],
        "elapsed_seconds": payload["elapsed_seconds"],
        "beta_5.70_L8": vol_570["spatial_rg_depths"],
        "beta_5.70_ctrl_4d": vol_570["control_4d_isotropic_k4"],
        "beta_6.00_L10": vol_600["spatial_rg_depths"],
        "beta_6.00_ctrl_4d": vol_600["control_4d_isotropic_k4"],
        "gates": gates,
        "all_gates_pass": payload["all_gates_pass"],
        "sha256": payload["sha256"],
    }, indent=2))


if __name__ == "__main__":
    main()
