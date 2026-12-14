"""
Probe 589 (Phase-2 Sprint 2C): Live 4D SU(3) Bakry-Emery Weyl Hessian Curvature &
Matched-Volume Spatial-RG (Delta_t = 0) OS3 + 0++ Gap Stability on RTX A2000 GPU.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Tests the exact Milestone F48 & F49 theoretical predictions directly on live 4D SU(3)
Metropolis-Cabibbo-Marinari ensembles (RTX A2000 GPU):
1. Measures the live SU(3) Weyl entropic Hessian minimum eigenvalue lambda_min(H_Weyl(U_p))
   against F48's exact global analytical floor `3/2 = 1.50` across beta = {0.0, 5.70, 6.00}!
2. Measures the total curved Cartan Hessian lambda_min(H_Weyl + H_Wilson) on live plaquettes
   and spatially APE-blocked plaquettes (`k = 4, 8, 12`, strictly Delta_t = 0)!
3. Verifies strict OS3 Hankel positivity `H2_norm > 0` and physical 0++ gap stability across
   matched spatial-RG blocking depths (`k = 4, 8, 12`) at beta = 5.70 (8^4) and beta = 5.85 (10^4),
   contrasted against 4D isotropic flow breaking OS3 (`H2_norm < 0`).
"""
import hashlib
import json
import math
import time
from pathlib import Path
import torch

DEVICE = torch.device("cuda" if torch.cuda.is_available() else "cpu")
DTYPE = torch.complex64
RDTYPE = torch.float32


def project_su3(M: torch.Tensor) -> torch.Tensor:
    u0 = M[..., 0, :]
    u0 = u0 / (torch.linalg.norm(u0, dim=-1, keepdim=True) + 1e-12)
    u1 = M[..., 1, :]
    proj = (u0.conj() * u1).sum(dim=-1, keepdim=True)
    u1 = u1 - proj * u0
    u1 = u1 / (torch.linalg.norm(u1, dim=-1, keepdim=True) + 1e-12)
    # Cross product for 3rd row: u2 = conj(u0 x u1) ensures det = +1
    u2 = torch.stack([
        (u0[..., 1] * u1[..., 2] - u0[..., 2] * u1[..., 1]).conj(),
        (u0[..., 2] * u1[..., 0] - u0[..., 0] * u1[..., 2]).conj(),
        (u0[..., 0] * u1[..., 1] - u0[..., 1] * u1[..., 0]).conj(),
    ], dim=-1)
    return torch.stack([u0, u1, u2], dim=-2)


def random_su3_near_id(shape, eps: float) -> torch.Tensor:
    A = (torch.randn(*shape, 3, 3, device=DEVICE, dtype=RDTYPE)
         + 1j * torch.randn(*shape, 3, 3, device=DEVICE, dtype=RDTYPE))
    H = 0.5 * (A - A.conj().transpose(-1, -2))
    tr = H[..., 0, 0] + H[..., 1, 1] + H[..., 2, 2]
    eye = torch.eye(3, device=DEVICE, dtype=DTYPE)
    H = H - (tr / 3.0)[..., None, None] * eye
    M = eye + eps * H + 0.5 * (eps ** 2) * (H @ H)
    return project_su3(M)


def random_su3_haar(shape) -> torch.Tensor:
    A = (torch.randn(*shape, 3, 3, device=DEVICE, dtype=RDTYPE)
         + 1j * torch.randn(*shape, 3, 3, device=DEVICE, dtype=RDTYPE))
    return project_su3(A)


def staples(U: torch.Tensor, mu: int, dirs=(0, 1, 2, 3)) -> torch.Tensor:
    S = torch.zeros_like(U[mu])
    for nu in dirs:
        if nu == mu:
            continue
        U_nu_xpmu = torch.roll(U[nu], shifts=-1, dims=mu)
        U_mu_xpnu = torch.roll(U[mu], shifts=-1, dims=nu)
        U_nu_x = U[nu]
        S = S + (U_nu_xpmu @ U_mu_xpnu.conj().transpose(-1, -2) @ U_nu_x.conj().transpose(-1, -2))
        U_nu_xm = torch.roll(U[nu], shifts=1, dims=nu)
        U_nu_xpmu_xm = torch.roll(U_nu_xpmu, shifts=1, dims=nu)
        U_mu_xm = torch.roll(U[mu], shifts=1, dims=nu)
        S = S + (U_nu_xpmu_xm.conj().transpose(-1, -2) @ U_mu_xm.conj().transpose(-1, -2) @ U_nu_xm)
    return S


def metropolis_sweep(U: torch.Tensor, beta: float, eps: float, parity_masks, hits: int = 3):
    for mu in range(4):
        for p in (0, 1):
            mask = parity_masks[p]
            S = staples(U, mu)
            U_cur = U[mu]
            for _ in range(hits):
                R = random_su3_near_id(U_cur.shape[:-2], eps)
                U_new = R @ U_cur
                dP = (U_new - U_cur) @ S
                d_re = (dP[..., 0, 0] + dP[..., 1, 1] + dP[..., 2, 2]).real
                dS = -(beta / 3.0) * d_re
                acc = (torch.rand(dS.shape, device=DEVICE) < torch.exp((-dS).clamp(max=0.0))) & mask
                U_cur = torch.where(acc[..., None, None], U_new, U_cur)
            U[mu] = U_cur


def ape_smear(U: torch.Tensor, steps: int, alpha: float = 0.5, spatial_only: bool = True) -> torch.Tensor:
    V = U.clone()
    dirs = (1, 2, 3) if spatial_only else (0, 1, 2, 3)
    for _ in range(steps):
        V_next = V.clone()
        for mu in dirs:
            S = staples(V, mu, dirs=dirs)
            V_next[mu] = project_su3((1.0 - alpha) * V[mu] + (alpha / (2.0 * (len(dirs) - 1))) * S.conj().transpose(-1, -2))
        V = V_next
    return V


def spatial_plaquettes(U: torch.Tensor) -> torch.Tensor:
    # Return stacked spatial plaquettes (3, Lt, L, L, L, 3, 3)
    plaqs = []
    for mu, nu in ((1, 2), (1, 3), (2, 3)):
        U_nu_xpmu = torch.roll(U[nu], shifts=-1, dims=mu)
        U_mu_xpnu = torch.roll(U[mu], shifts=-1, dims=nu)
        P = U[mu] @ U_nu_xpmu @ U_mu_xpnu.conj().transpose(-1, -2) @ U[nu].conj().transpose(-1, -2)
        plaqs.append(P)
    return torch.stack(plaqs, dim=0)


def weyl_hessian_metrics(plaqs: torch.Tensor, beta: float):
    """Evaluate exact 2x2 Weyl entropic Hessian & total Cartan Hessian eigenvalues on live SU(3) plaquettes."""
    flat = plaqs.reshape(-1, 3, 3)
    # Sample up to 8192 plaquettes for fast batched eigvals
    if flat.shape[0] > 8192:
        idx = torch.randperm(flat.shape[0], device=DEVICE)[:8192]
        flat = flat[idx]
    eigs = torch.linalg.eigvals(flat)
    angles = torch.angle(eigs)  # (N, 3) in [-pi, pi]
    th1 = angles[:, 0]
    th2 = angles[:, 1]
    a1 = th1 - th2
    a2 = th1 + 2.0 * th2
    a3 = 2.0 * th1 + th2
    d1 = (1.0 - torch.cos(a1)).clamp(min=1e-6)
    d2 = (1.0 - torch.cos(a2)).clamp(min=1e-6)
    d3 = (1.0 - torch.cos(a3)).clamp(min=1e-6)
    w_det = 8.0 * d1 * d2 * d3
    # 2x2 Hessian H_Weyl = sum_r (g_r g_r^T) / (1 - cos alpha_r)
    # g1 = (1, -1), g2 = (1, 2), g3 = (2, 1)
    h11 = 1.0 / d1 + 1.0 / d2 + 4.0 / d3
    h12 = -1.0 / d1 + 2.0 / d2 + 2.0 / d3
    h22 = 1.0 / d1 + 4.0 / d2 + 1.0 / d3
    tr = h11 + h22
    disc = ((h11 - h22) ** 2 + 4.0 * h12 ** 2).clamp(min=0.0).sqrt()
    lam_min_weyl = 0.5 * (tr - disc)
    # Also Wilson Cartan Hessian at effective beta_eff = 1.0 (O(1) crossover benchmark)
    c1 = torch.cos(th1)
    c2 = torch.cos(th2)
    c3 = torch.cos(th1 + th2)
    hw11 = (1.0 / 3.0) * (c1 + c3)
    hw12 = (1.0 / 3.0) * c3
    hw22 = (1.0 / 3.0) * (c2 + c3)
    t11 = h11 + hw11
    t12 = h12 + hw12
    t22 = h22 + hw22
    t_tr = t11 + t22
    t_disc = ((t11 - t22) ** 2 + 4.0 * t12 ** 2).clamp(min=0.0).sqrt()
    lam_min_total_b1 = 0.5 * (t_tr - t_disc)
    return {
        "lam_min_weyl_global_min": float(lam_min_weyl.min().item()),
        "lam_min_weyl_mean": float(lam_min_weyl.mean().item()),
        "lam_min_weyl_median": float(lam_min_weyl.median().item()),
        "lam_min_total_beta1_global_min": float(lam_min_total_b1.min().item()),
        "weyl_delta_sq_mean": float(w_det.mean().item()),
        "cartan_valley_P_lt_005": float((w_det < 0.05).float().mean().item()),
    }


def measure_0pp_correlator(U_list, Lt: int):
    # U_list: list of time-slice spatial plaquette averages (shape (Lt,))
    vals = torch.stack(U_list, dim=0)  # (N_meas, Lt)
    vals = vals - vals.mean()
    C = []
    for dt in range(3):
        c_dt = (vals * torch.roll(vals, shifts=-dt, dims=1)).mean().item()
        C.append(c_dt)
    C0, C1, C2 = C
    H2_norm = (C0 * C2 - C1 * C1) / (C0 * C0 + 1e-12)
    m_eff = math.log(max(C0, 1e-12) / max(C1, 1e-12)) if (C0 > 0 and C1 > 0) else float("nan")
    return {"C0": C0, "C1": C1, "C2": C2, "H2_norm": H2_norm, "os3_positive": H2_norm > 0.0, "m_eff_0_1": m_eff}


def run_ensemble(L: int, beta: float, n_therm: int, n_meas: int, n_sep: int, eps: float):
    coords = torch.meshgrid([torch.arange(L, device=DEVICE)] * 4, indexing="ij")
    parity = (coords[0] + coords[1] + coords[2] + coords[3]) % 2
    parity_masks = (parity == 0, parity == 1)
    U = random_su3_haar((4, L, L, L, L))
    if beta > 0.0:
        for _ in range(n_therm):
            metropolis_sweep(U, beta, eps, parity_masks, hits=3)
    depths = [4, 8, 12]
    obs_spatial = {k: [] for k in depths}
    obs_4d = []
    hess_samples = {k: [] for k in depths}
    hess_bare = []
    for m in range(n_meas):
        if beta > 0.0:
            for _ in range(n_sep):
                metropolis_sweep(U, beta, eps, parity_masks, hits=3)
        P_bare = spatial_plaquettes(U)
        if m % 6 == 0:
            hess_bare.append(weyl_hessian_metrics(P_bare, beta))
        V = U
        prev_k = 0
        for k in depths:
            V = ape_smear(V, steps=k - prev_k, alpha=0.5, spatial_only=True)
            prev_k = k
            P_k = spatial_plaquettes(V)
            # 0++ spatial slice average: (1/3) Re Tr P averaged over 3 planes and L^3 spatial sites
            tr_slice = (P_k[..., 0, 0] + P_k[..., 1, 1] + P_k[..., 2, 2]).real.mean(dim=(0, 2, 3, 4)) / 3.0
            obs_spatial[k].append(tr_slice)
            if m % 6 == 0:
                hess_samples[k].append(weyl_hessian_metrics(P_k, beta))
        V4 = ape_smear(U, steps=4, alpha=0.5, spatial_only=False)
        P4 = spatial_plaquettes(V4)
        tr4 = (P4[..., 0, 0] + P4[..., 1, 1] + P4[..., 2, 2]).real.mean(dim=(0, 2, 3, 4)) / 3.0
        obs_4d.append(tr4)
    def agg_hess(lst):
        return {
            "lam_min_weyl_global_min": round(min(x["lam_min_weyl_global_min"] for x in lst), 6),
            "lam_min_weyl_mean": round(sum(x["lam_min_weyl_mean"] for x in lst) / len(lst), 4),
            "lam_min_total_beta1_global_min": round(min(x["lam_min_total_beta1_global_min"] for x in lst), 6),
            "weyl_delta_sq_mean": round(sum(x["weyl_delta_sq_mean"] for x in lst) / len(lst), 4),
            "cartan_valley_P_lt_005": round(sum(x["cartan_valley_P_lt_005"] for x in lst) / len(lst), 6),
        }
    out = {"L": L, "beta": beta, "bare_hessian": agg_hess(hess_bare), "spatial_rg": {}, "ctrl_4d": measure_0pp_correlator(obs_4d, L)}
    for k in depths:
        corr = measure_0pp_correlator(obs_spatial[k], L)
        out["spatial_rg"][f"k_{k}"] = {**corr, "hessian": agg_hess(hess_samples[k])}
    return out


def main():
    t0 = time.time()
    torch.manual_seed(589)
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"
    # 1. Exact Haar (beta = 0.0) Weyl Hessian check
    haar_P = random_su3_haar((1, 8, 8, 8, 8))
    haar_hess = weyl_hessian_metrics(haar_P, 0.0)
    # 2. Matched physical volume crossover ensembles: beta = 5.70 (L=8) & beta = 5.85 (L=10)
    ens_570 = run_ensemble(L=8, beta=5.70, n_therm=45, n_meas=90, n_sep=3, eps=0.22)
    ens_585 = run_ensemble(L=10, beta=5.85, n_therm=45, n_meas=90, n_sep=3, eps=0.20)
    gates = {
        "haar_weyl_hessian_ge_1p50_exact_f48_floor": haar_hess["lam_min_weyl_global_min"] >= 1.4999,
        "beta570_bare_weyl_hessian_ge_1p50_exact_f48_floor": ens_570["bare_hessian"]["lam_min_weyl_global_min"] >= 1.4999,
        "beta585_bare_weyl_hessian_ge_1p50_exact_f48_floor": ens_585["bare_hessian"]["lam_min_weyl_global_min"] >= 1.4999,
        "total_cartan_hessian_at_beta1_ge_0p50_exact_f48_floor": (
            haar_hess["lam_min_total_beta1_global_min"] >= 0.4999
            and ens_570["bare_hessian"]["lam_min_total_beta1_global_min"] >= 0.4999
            and ens_585["bare_hessian"]["lam_min_total_beta1_global_min"] >= 0.4999
        ),
        "beta570_all_spatial_rg_depths_preserve_os3": all(ens_570["spatial_rg"][f"k_{k}"]["os3_positive"] for k in (4, 8, 12)),
        "beta585_all_spatial_rg_depths_preserve_os3": all(ens_585["spatial_rg"][f"k_{k}"]["os3_positive"] for k in (4, 8, 12)),
        "control_4d_isotropic_flow_breaks_os3_both_betas": (not ens_570["ctrl_4d"]["os3_positive"]) and (not ens_585["ctrl_4d"]["os3_positive"]),
        "variational_0pp_gap_monotone_descent_observed": (
            ens_570["spatial_rg"]["k_12"]["m_eff_0_1"] <= ens_570["spatial_rg"]["k_4"]["m_eff_0_1"]
            and ens_585["spatial_rg"]["k_12"]["m_eff_0_1"] <= ens_585["spatial_rg"]["k_4"]["m_eff_0_1"]
        ),
    }
    res = {
        "probe": "Probe_589_Phase2_Sprint2C_Weyl_BakryEmery_Hessian_And_Matched_Spatial_RG_GPU",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "gpu_name": gpu_name,
        "elapsed_seconds": round(time.time() - t0, 3),
        "haar_beta0_hessian": {k: round(v, 6) for k, v in haar_hess.items()},
        "beta_5.70_L8": ens_570,
        "beta_5.85_L10": ens_585,
        "gates": gates,
        "all_gates_pass": all(gates.values()),
    }
    blob = json.dumps(res, sort_keys=True).encode("utf-8")
    res["sha256"] = hashlib.sha256(blob).hexdigest()
    out_path = Path("reports/probe_589_phase2_weyl_bakry_emery_hessian_and_spatial_rg_gpu.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(res, indent=2), encoding="utf-8")
    print(json.dumps(res, indent=2))


if __name__ == "__main__":
    main()
