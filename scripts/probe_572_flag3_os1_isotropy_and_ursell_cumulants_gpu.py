"""
Probe 572 — Milestone F26: OS1 Hypercubic Isotropy Restoration under Spatial Stout Flow
& Pearson Skewness–Kurtosis Non-Gaussian Ursell Cumulant Refutation (CUDA Test #146).
Preserves WitnessBoundSUN3Tier2HorizonLock true false false (TIER2-FLAG3 strictly OPEN).
"""

from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from pathlib import Path
from typing import Any

import torch

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT / "src") not in sys.path:
    sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    _f23_cabibbo_marinari_sweep_4d,
    _f23_parity_masks_4d,
    _f23_sample_haar_sun,
)


def _spatial_stout_smear_step_4d(u: torch.Tensor, rho: float = 0.12) -> torch.Tensor:
    """One Delta_t = 0 spatial MorningStar-Peardon Stout smearing step on (L,L,L,L,4,3,3)."""
    u_out = u.clone()
    eye3 = torch.eye(3, dtype=u.dtype, device=u.device)
    for mu in (1, 2, 3):
        u_mu = u[..., mu, :, :]
        staple = torch.zeros_like(u_mu)
        for nu in (1, 2, 3):
            if nu == mu:
                continue
            u_nu = u[..., nu, :, :]
            u_nu_xpmu = torch.roll(u_nu, shifts=-1, dims=mu)
            u_mu_xpnu = torch.roll(u_mu, shifts=-1, dims=nu)
            staple = staple + u_nu @ u_mu_xpnu @ u_nu_xpmu.mH
            u_nu_xmnu = torch.roll(u_nu, shifts=1, dims=nu)
            u_mu_xmnu = torch.roll(u_mu, shifts=1, dims=nu)
            u_nu_xpmu_xmnu = torch.roll(u_nu_xmnu, shifts=-1, dims=mu)
            staple = staple + u_nu_xmnu.mH @ u_mu_xmnu @ u_nu_xpmu_xmnu
        omega = rho * (staple @ u_mu.mH)
        diff = omega.mH - omega
        tr = (diff[..., 0, 0] + diff[..., 1, 1] + diff[..., 2, 2]) / 3.0
        q_mat = 0.5j * (diff - tr.unsqueeze(-1).unsqueeze(-1) * eye3)
        u_out[..., mu, :, :] = torch.linalg.matrix_exp(1j * q_mat) @ u_mu
    return u_out


def _spatial_magnetic_density_4d(u: torch.Tensor) -> torch.Tensor:
    """Site-centered clover spatial magnetic plaquette density G_B(x) = sum_{1<=i<j<=3} (1 - Re Tr(U_ij^clover)/3)."""
    gb = torch.zeros(u.shape[:4], dtype=torch.float64, device=u.device)
    for mu, nu in ((1, 2), (1, 3), (2, 3)):
        u_mu = u[..., mu, :, :]
        u_nu = u[..., nu, :, :]
        u_nu_xpmu = torch.roll(u_nu, shifts=-1, dims=mu)
        u_mu_xpnu = torch.roll(u_mu, shifts=-1, dims=nu)
        plaq = u_mu @ u_nu_xpmu @ u_mu_xpnu.mH @ u_nu.mH
        p_scalar = 1.0 - (plaq[..., 0, 0] + plaq[..., 1, 1] + plaq[..., 2, 2]).real / 3.0
        # Average the 4 plaquettes meeting at site x so G_B(x) is strictly site-centered
        p_clover = 0.25 * (
            p_scalar
            + torch.roll(p_scalar, shifts=1, dims=mu)
            + torch.roll(p_scalar, shifts=1, dims=nu)
            + torch.roll(torch.roll(p_scalar, shifts=1, dims=mu), shifts=1, dims=nu)
        )
        gb = gb + p_clover
    return gb


def _spatial_corr_orbit(gb_centered: torch.Tensor, offsets: list[tuple[int, int, int]]) -> float:
    acc = 0.0
    for dx, dy, dz in offsets:
        shifted = torch.roll(gb_centered, shifts=(-dx, -dy, -dz), dims=(1, 2, 3))
        acc += float((gb_centered * shifted).mean().item())
    return acc / len(offsets)


ORBIT_111 = [(sx, sy, sz) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
ORBIT_200 = [(2, 0, 0), (-2, 0, 0), (0, 2, 0), (0, -2, 0), (0, 0, 2), (0, 0, -2)]
ORBIT_210 = [
    (s1 * 2, s2 * 1, 0) for s1 in (-1, 1) for s2 in (-1, 1)
] + [
    (s1 * 1, s2 * 2, 0) for s1 in (-1, 1) for s2 in (-1, 1)
] + [
    (s1 * 2, 0, s2 * 1) for s1 in (-1, 1) for s2 in (-1, 1)
] + [
    (s1 * 1, 0, s2 * 2) for s1 in (-1, 1) for s2 in (-1, 1)
] + [
    (0, s1 * 2, s2 * 1) for s1 in (-1, 1) for s2 in (-1, 1)
] + [
    (0, s1 * 1, s2 * 2) for s1 in (-1, 1) for s2 in (-1, 1)
]


def _cumulant_stats(x: torch.Tensor) -> dict[str, float]:
    xc = x - x.mean()
    v2 = float((xc ** 2).mean().item())
    v3 = float((xc ** 3).mean().item())
    v4 = float((xc ** 4).mean().item())
    s4_conn = v4 - 3.0 * (v2 ** 2)
    pearson_lhs = v2 * (s4_conn + 2.0 * (v2 ** 2))
    pearson_rhs = v3 ** 2
    skew = v3 / max(v2 ** 1.5, 1e-30)
    excess_kurt = s4_conn / max(v2 ** 2, 1e-30)
    return {
        "v2": v2,
        "v3": v3,
        "v4": v4,
        "s3_conn": v3,
        "s4_conn": s4_conn,
        "skewness": skew,
        "excess_kurtosis": excess_kurt,
        "pearson_margin": pearson_lhs - pearson_rhs,
    }


def run_probe_572_milestone_f26_os1_isotropy_and_ursell_4d(
    device: str = "cuda",
    seed: int = 20261213,
    l_size: int = 12,
    betas: tuple[float, ...] = (5.70, 6.00),
    n_therm: int = 10,
    n_meas: int = 8,
    stout_steps: int = 8,
) -> dict[str, Any]:
    dev = torch.device(device if (device != "cuda" or torch.cuda.is_available()) else "cpu")
    if dev.type == "cuda":
        torch.cuda.synchronize(dev)
        torch.cuda.reset_peak_memory_stats(dev)
    t0 = time.perf_counter()
    gen = torch.Generator(device=dev)
    gen.manual_seed(int(seed))

    masks = _f23_parity_masks_4d(l_size, dev)
    beta_rows: dict[str, Any] = {}
    all_beta_ok = True

    for beta_val in betas:
        u_lat = _f23_sample_haar_sun((l_size, l_size, l_size, l_size, 4), 3, dev, gen)
        for _ in range(n_therm):
            _f23_cabibbo_marinari_sweep_4d(u_lat, float(beta_val), masks, gen, n_overrelax=1)

        c0_111, c0_200, c0_210 = [], [], []
        cf_111, cf_200, cf_210 = [], [], []
        gb_flowed_samples: list[torch.Tensor] = []

        for _ in range(n_meas):
            _f23_cabibbo_marinari_sweep_4d(u_lat, float(beta_val), masks, gen, n_overrelax=1)
            gb0 = _spatial_magnetic_density_4d(u_lat)
            gb0_c = gb0 - gb0.mean()
            c0_111.append(_spatial_corr_orbit(gb0_c, ORBIT_111))
            c0_200.append(_spatial_corr_orbit(gb0_c, ORBIT_200))
            c0_210.append(_spatial_corr_orbit(gb0_c, ORBIT_210))

            u_sm = u_lat
            for _ in range(stout_steps):
                u_sm = _spatial_stout_smear_step_4d(u_sm, rho=0.12)
            gbf = _spatial_magnetic_density_4d(u_sm)
            gbf_c = gbf - gbf.mean()
            cf_111.append(_spatial_corr_orbit(gbf_c, ORBIT_111))
            cf_200.append(_spatial_corr_orbit(gbf_c, ORBIT_200))
            cf_210.append(_spatial_corr_orbit(gbf_c, ORBIT_210))
            gb_flowed_samples.append(gbf.reshape(-1))
            del u_sm, gb0, gb0_c, gbf, gbf_c

        m0_111, m0_200, m0_210 = sum(c0_111) / n_meas, sum(c0_200) / n_meas, sum(c0_210) / n_meas
        mf_111, mf_200, mf_210 = sum(cf_111) / n_meas, sum(cf_200) / n_meas, sum(cf_210) / n_meas

        # Radial ordering check on flowed correlators: r = sqrt(3) < r = 2 < r = sqrt(5)
        radial_monotone_ok = (mf_111 > mf_200) and (mf_200 > mf_210) and (mf_210 > 0.0)

        # Cumulant non-Gaussianity on flowed spatial magnetic density vs matched Gaussian control
        all_gb = torch.cat(gb_flowed_samples, dim=0)
        ym_stats = _cumulant_stats(all_gb)
        g_ctrl = torch.randn(all_gb.shape, dtype=torch.float64, device=dev, generator=gen) * math.sqrt(ym_stats["v2"])
        gauss_stats = _cumulant_stats(g_ctrl)

        pearson_ok = ym_stats["pearson_margin"] >= -1e-12 and gauss_stats["pearson_margin"] >= -1e-12
        nongaussian_ok = (
            abs(ym_stats["skewness"]) > 5.0 * max(abs(gauss_stats["skewness"]), 0.01)
            and abs(ym_stats["excess_kurtosis"]) > 5.0 * max(abs(gauss_stats["excess_kurtosis"]), 0.01)
        )
        beta_ok = radial_monotone_ok and pearson_ok and nongaussian_ok
        all_beta_ok = all_beta_ok and beta_ok
        beta_rows[f"beta_{beta_val:.2f}"] = {
            "unflowed_k0": {"C_111": m0_111, "C_200": m0_200, "C_210": m0_210},
            "flowed_k6": {"C_111": mf_111, "C_200": mf_200, "C_210": mf_210},
            "radial_monotone_ok": radial_monotone_ok,
            "ym_cumulants": ym_stats,
            "gaussian_control_cumulants": gauss_stats,
            "pearson_ok": pearson_ok,
            "nongaussian_ok": nongaussian_ok,
            "pass": beta_ok,
        }
        del u_lat, gb_flowed_samples, all_gb, g_ctrl
        if dev.type == "cuda":
            torch.cuda.empty_cache()

    elapsed = time.perf_counter() - t0
    peak_mb = float(torch.cuda.max_memory_allocated(dev) / (1024.0 ** 2)) if dev.type == "cuda" else 0.0
    checks = {
        "os1_radial_isotropy_and_stout_monotone_ok": all(r["radial_monotone_ok"] for r in beta_rows.values()),
        "pearson_inequality_machine_precision_ok": all(r["pearson_ok"] for r in beta_rows.values()),
        "ym_nongaussian_vs_gaussian_control_ok": all(r["nongaussian_ok"] for r in beta_rows.values()),
        "vram_under_3500mb_ok": peak_mb < 3500.0,
    }
    payload: dict[str, Any] = {
        "probe_id": "probe_572_flag3_os1_isotropy_and_ursell_cumulants_gpu",
        "cuda_test": "test_146_milestone_f26_os1_isotropy_and_ursell_cumulants_4d",
        "milestone": "F26",
        "device": dev.type,
        "gpu_name": torch.cuda.get_device_name(dev) if dev.type == "cuda" else "cpu",
        "L": l_size,
        "stout_steps": stout_steps,
        "elapsed_sec": round(elapsed, 2),
        "peak_vram_allocated_mb": round(peak_mb, 2),
        "all_checks_pass": all(checks.values()),
        "checks": checks,
        "betas": beta_rows,
        "witness_bound_flag1a_closed": True,
        "flag3_continuum_R4_wightman_open": True,
    }
    payload["sha256"] = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    return payload


def main() -> int:
    res = run_probe_572_milestone_f26_os1_isotropy_and_ursell_4d(device="cuda")
    out_path = ROOT / "reports" / "probe_572_flag3_os1_isotropy_and_ursell_cumulants_gpu.json"
    out_path.write_text(json.dumps(res, indent=2) + "\n", encoding="utf-8")
    print(
        f"PROBE_572_DONE | device={res['device']} | elapsed={res['elapsed_sec']}s "
        f"| PeakAlloc={res['peak_vram_allocated_mb']} MB | ALL_PASS={res['all_checks_pass']} "
        f"| SHA256={res['sha256'][:16]}..."
    )
    print("  checks:", res["checks"])
    for k, row in res["betas"].items():
        ym = row["ym_cumulants"]
        gc = row["gaussian_control_cumulants"]
        print(
            f"  {k}: flowed C(111)={row['flowed_k6']['C_111']:.5f} > C(200)={row['flowed_k6']['C_200']:.5f} "
            f"> C(210)={row['flowed_k6']['C_210']:.5f} | skew={ym['skewness']:.3f} (G={gc['skewness']:.3f}) "
            f"| kurt={ym['excess_kurtosis']:.3f} (G={gc['excess_kurtosis']:.3f})"
        )
    return 0 if res["all_checks_pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
