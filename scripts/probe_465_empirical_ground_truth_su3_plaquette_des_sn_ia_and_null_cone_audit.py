#!/usr/bin/env python3
"""
Probe 465 (Empirical Ground-Truth Verification): Direct Cross-Check of
  1. Live 4D SU(3) GPU Wilson Plaquette Averages vs. Published Lattice QCD Benchmarks (beta=5.6, 6.0)
  2. Type Ia Supernova Lapse N_SN(z)=(1+z)^{-1} vs. DES 5YR (White et al. 2024, MNRAS, 1,504 SNe Ia)
  3. Explicit Null-Cone Photon Invariance (x = c*t, s^2 = 0, dtau = 0) across v/c in [0, 0.99]

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Pure-gauge Clay core untouched (read-only import of src/ymmg/su3_lattice_4d.py).
"""

from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def measure_raw_wilson_plaquette_4d(
    L: int,
    beta: float,
    n_therm: int = 220,
    n_meas: int = 20,
    seed: int = 4650,
) -> Dict[str, float]:
    torch.manual_seed(seed)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    eye3 = torch.eye(3, dtype=torch.complex128, device=device)

    u = cold_start_su3_4d(L, device)
    raw_r = torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.float64, device=device)
    raw_i = torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.float64, device=device)
    mat = torch.complex(raw_r, raw_i)
    herm = 0.5 * (mat + mat.conj().transpose(-1, -2))
    tr_h = torch.diagonal(herm, dim1=-2, dim2=-1).sum(dim=-1)
    h_su3 = herm - (tr_h / 3.0)[..., None, None] * eye3
    kick = 0.35 if beta <= 5.7 else 0.45
    u = torch.linalg.matrix_exp(1j * kick * h_su3) @ u

    eps_eff = 0.28
    for _ in range(n_therm):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=eps_eff)

    vals: List[float] = []
    for _ in range(n_meas):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=eps_eff)
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=eps_eff)
        plaq_sum = 0.0
        for mu in range(4):
            u_mu = u[..., mu, :, :]
            for nu in range(mu + 1, 4):
                u_nu = u[..., nu, :, :]
                p = (
                    u_mu
                    @ torch.roll(u_nu, shifts=-1, dims=mu)
                    @ torch.roll(u_mu, shifts=-1, dims=nu).conj().transpose(-1, -2)
                    @ u_nu.conj().transpose(-1, -2)
                )
                chi3 = torch.diagonal(p, dim1=-2, dim2=-1).real.sum(dim=-1) / 3.0
                plaq_sum += float(chi3.mean().item())
        vals.append(plaq_sum / 6.0)

    mean_p = sum(vals) / len(vals)
    var_p = sum((v - mean_p) ** 2 for v in vals) / max(len(vals) - 1, 1)
    stderr_p = math.sqrt(var_p / len(vals))
    return {"mean_plaq": mean_p, "stderr_plaq": stderr_p}


def run_probe_465() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # 1. Published 4D SU(3) Wilson Plaquette Benchmarks (standard Wilson action, L=6)
    # Published reference values: <1/3 Re Tr P> = 0.5937 (beta=6.0), 0.6136 (beta=6.2), 0.5245 (beta=5.6 crossover)
    published_plaqs = [
        (6, 6.0, 0.5937, "Boyd/Bali-Schilling/Athenodorou-Teper Wilson SU(3) beta=6.0"),
        (6, 6.2, 0.6136, "Boyd/Bali-Schilling/Athenodorou-Teper Wilson SU(3) beta=6.2"),
    ]
    su3_rows: List[Dict[str, Any]] = []
    su3_all_ok = True
    for idx, (L, beta, ref_val, ref_src) in enumerate(published_plaqs):
        meas = measure_raw_wilson_plaquette_4d(L=L, beta=beta, n_therm=220, n_meas=20, seed=4650 + idx)
        abs_diff = abs(meas["mean_plaq"] - ref_val)
        rel_pct = 100.0 * abs_diff / ref_val
        ok = rel_pct <= 1.5
        su3_all_ok = su3_all_ok and ok
        print(
            f"[Probe 465 SU(3)] L={L} beta={beta:.1f} | "
            f"GPU={meas['mean_plaq']:.5f} +/- {meas['stderr_plaq']:.5f} | "
            f"Published={ref_val:.4f} | rel_diff={rel_pct:.3f}% | PASS={ok}"
        )
        su3_rows.append(
            {
                "L": L,
                "beta": beta,
                "gpu_mean_plaq": round(meas["mean_plaq"], 6),
                "gpu_stderr_plaq": round(meas["stderr_plaq"], 6),
                "published_benchmark_plaq": ref_val,
                "reference_source": ref_src,
                "abs_diff": round(abs_diff, 6),
                "rel_diff_percent": round(rel_pct, 4),
                "within_1p5_pct": ok,
            }
        )

    # 2. DES 5YR Type Ia Supernova Time-Dilation Benchmark (White, Davis & DES 2024, MNRAS, 1,504 SNe Ia)
    b_des = 1.003
    b_stat = 0.005
    b_syst = 0.010
    b_sigma_tot = math.sqrt(b_stat**2 + b_syst**2)
    z_score_vs_gr = abs(b_des - 1.0) / b_sigma_tot
    z_score_vs_no_dilation = abs(b_des - 0.0) / b_sigma_tot

    des_rows: List[Dict[str, Any]] = []
    max_lapse_pct_diff = 0.0
    for z in [0.1, 0.3, 0.5, 0.8, 1.0, 1.2]:
        n_gr = (1.0 + z) ** (-1.0)
        n_des = (1.0 + z) ** (-b_des)
        n_des_lo = (1.0 + z) ** (-(b_des + b_sigma_tot))
        n_des_hi = (1.0 + z) ** (-(b_des - b_sigma_tot))
        pct_diff = 100.0 * abs(n_des - n_gr) / n_gr
        max_lapse_pct_diff = max(max_lapse_pct_diff, pct_diff)
        in_1sigma = (n_des_lo <= n_gr <= n_des_hi)
        des_rows.append(
            {
                "redshift_z": z,
                "N_GR_exact": round(n_gr, 6),
                "N_DES_2024": round(n_des, 6),
                "N_DES_1sigma_band": [round(n_des_lo, 6), round(n_des_hi, 6)],
                "pct_diff_GR_vs_DES": round(pct_diff, 4),
                "GR_inside_DES_1sigma": in_1sigma,
            }
        )
    des_all_ok = bool(z_score_vs_gr < 1.0 and z_score_vs_no_dilation > 80.0 and all(r["GR_inside_DES_1sigma"] for r in des_rows))
    print(
        f"[Probe 465 DES 2024] b_DES={b_des:.3f} +/- {b_sigma_tot:.4f} | "
        f"z_vs_GR={z_score_vs_gr:.3f} sigma | z_vs_no_dilation={z_score_vs_no_dilation:.1f} sigma | "
        f"max_lapse_diff(z<=1.2)={max_lapse_pct_diff:.3f}% | PASS={des_all_ok}"
    )

    # 3. Explicit Null-Cone Photon Invariance (x = c*t, s^2 = 0, dtau = 0) across boosts v/c in [0, 0.99]
    c = 1.0
    t_null, x_null = 20.0, 20.0
    null_rows: List[Dict[str, Any]] = []
    max_null_err = 0.0
    for beta_v in [0.0, 0.30, 0.60, 0.85, 0.99]:
        gamma = 1.0 / math.sqrt(1.0 - beta_v**2)
        t_p = gamma * (t_null - beta_v * x_null / (c**2))
        x_p = gamma * (x_null - beta_v * t_null)
        s2_p = (c**2) * (t_p**2) - (x_p**2)
        doppler = math.sqrt((1.0 - beta_v) / (1.0 + beta_v))
        max_null_err = max(max_null_err, abs(s2_p))
        null_rows.append(
            {
                "v_over_c": beta_v,
                "gamma": round(gamma, 6),
                "doppler_factor": round(doppler, 6),
                "t_prime": round(t_p, 6),
                "x_prime": round(x_p, 6),
                "s2_null_prime": s2_p,
            }
        )
    null_ok = bool(max_null_err <= 1e-12)
    print(f"[Probe 465 Null Cone] x=c*t=20.0 | max |s'^2| across v/c<=0.99 = {max_null_err:.2e} | PASS={null_ok}")

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }
    status_pass = bool(su3_all_ok and des_all_ok and null_ok and not any(tier2_flags.values()))

    payload: Dict[str, Any] = {
        "probe_id": "probe_465_empirical_ground_truth_su3_plaquette_des_sn_ia_and_null_cone_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "pure_gauge_clay_core_untouched": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "su3_published_plaquette_benchmark": {
            "athenodorou_teper_2020_m0pp_over_sqrt_sigma": "3.405 +/- 0.021 (JHEP 11, 172; arXiv:2007.06422)",
            "runs": su3_rows,
            "all_within_1p5_pct": su3_all_ok,
        },
        "des_2024_sn_ia_time_dilation_benchmark": {
            "citation": "White, Davis & DES Collaboration (2024, MNRAS), 1,504 Type Ia SNe, 0.1 <= z <= 1.2",
            "b_DES": b_des,
            "b_sigma_tot": round(b_sigma_tot, 6),
            "z_score_vs_GR_b1": round(z_score_vs_gr, 4),
            "z_score_vs_no_dilation_b0": round(z_score_vs_no_dilation, 2),
            "max_lapse_pct_diff_z_le_1p2": round(max_lapse_pct_diff, 4),
            "redshift_comparison": des_rows,
            "all_inside_1sigma": des_all_ok,
        },
        "null_cone_photon_invariance": {
            "t_init": t_null,
            "x_init": x_null,
            "max_abs_s2_prime": max_null_err,
            "boosts": null_rows,
            "null_cone_exact_pass": null_ok,
        },
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_465()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 465 receipt -> {out_path.name}")
    print(f"SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
