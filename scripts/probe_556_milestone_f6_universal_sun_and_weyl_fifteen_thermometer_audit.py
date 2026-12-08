"""
scripts/probe_556_milestone_f6_universal_sun_and_weyl_fifteen_thermometer_audit.py

Milestone F6 (F6A + F6B): NVIDIA RTX A2000 GPU Audit of:
  1. Universal SU(N) Frobenius-Schur Haar variance crowding law: 1/(2 N^2) for N in {3,4,5,6} vs.
     pseudoreal SU(2) 1/4 exception and G_2 real 7-dim 1/49 benchmark, plus large-N zero-Pinsker
     18-neighbor Dobrushin threshold growth `9 * sqrt(2) * beta * exp(3*beta) < N`.
  2. Exact Z_t = 1 Z_3-balanced 6-staple sharpness witness `(I_3, w I_3, w^2 I_3, I_3, w I_3, w^2 I_3)`
     showing A_t(U) == 0 and Z_t == 1.000000 identically (proving Jensen Z_t >= 1 is globally sharp).
  3. The 4D SU(3) Weyl 15-Thermometer with Anti-UV-Artifact Control on L = 12 (20,736 sites, 82,944 links)
     across beta in {0.0, 0.165, 5.70, 6.00, 6.28, 6.50, 6.80} and R x R Wilson loops R in {1..6}:
     measuring BOTH bare W_{R x R} AND spatially APE-smeared (strictly Delta_t = 0, OS3-preserving,
     6 steps at alpha = 0.50) loops with physical scale R_phys = R * a(beta) and L_phys = 12 * a(beta) in fm,
     explicitly tagging beta = 6.50 (L_phys ~ 0.54 fm) and beta = 6.80 (L_phys ~ 0.38 fm) as UV femtovolume
     controls to separate bare UV perimeter noise from genuine physical IR melting toward the 15 Haar plateau,
     plus adversarial flat-Cartan cold-start (U = I_3, |Delta|^2 = 0) escape audits at beta in {5.70, 6.00}.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false
(Flag 1A = true witness-bound; Flag 1B / Flag 2 / Flag 3 = false STRICTLY OPEN).
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
import sys
import time

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    measure_milestone_f6_universal_sun_and_weyl_fifteen_thermometer_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    res = measure_milestone_f6_universal_sun_and_weyl_fifteen_thermometer_4d(
        n_colors=(2, 3, 4, 5, 6),
        n_haar_sun=100000,
        L_thermometer=12,
        betas_thermometer=(0.0, 0.165, 5.70, 6.00, 6.28, 6.50, 6.80),
        betas_cold_check=(5.70, 6.00),
        loop_sizes=(1, 2, 3, 4, 5, 6),
        n_therm_sweeps=40,
        n_ape_steps=6,
        alpha_ape=0.50,
        max_loops_per_r=24000,
        seed=5562026,
        device=device,
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    payload = {
        "probe_id": "probe_556_milestone_f6_universal_sun_and_weyl_fifteen_thermometer_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "SUN3UntruncatedCrossoverBochnerTier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_transfer_gap": "STRICTLY OPEN (Weyl 15-thermometer bare vs APE-smeared anti-UV-artifact control separates UV perimeter noise from physical IR melting; uniform L->infty crossover transfer gap remains strictly open)",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
        "results": res,
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = (
        REPO_ROOT
        / "reports"
        / "probe_556_milestone_f6_universal_sun_and_weyl_fifteen_thermometer_audit.json"
    )
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"[Probe 556] Device: {gpu_name} | Elapsed: {elapsed_s}s | "
        f"F6A={res['milestone_f6a_verified']} | F6B={res['milestone_f6b_verified']} | "
        f"F6_ALL={res['milestone_f6_verified']}"
    )
    print(f"[Probe 556] Universal SU(N) Frobenius-Schur Variance Crowding (N_samples={res['n_haar_sun']}, G_2 exact=1/49=0.020408):")
    for row in res["universal_sun_rows"]:
        print(
            f"  SU({row['N']}) [{row['rep_type']:24s}] | Var_real={row['var_real_empirical']:.6f} "
            f"(exact={row['var_real_exact']:.6f}) | Var_cplx={row['var_complex_empirical']:.6f} | "
            f"ratio={row['real_to_complex_ratio']:.4f} | beta_Dobr_T2={row['dobrushin_beta_threshold_theorem2']:.4f} | "
            f"<1/49: {row['below_g2_1_over_49']}"
        )
    z3w = res["z3_balanced_sharpness_witness"]
    print(
        f"[Probe 556] Exact Z_3-Balanced Sharpness Witness: max|A(0.165)|={z3w['max_abs_A_beta0165']:.2e}, "
        f"max|A(6.0)|={z3w['max_abs_A_beta600']:.2e}, Z_t(0.165)={z3w['Z_t_beta0165']}, Z_t(6.0)={z3w['Z_t_beta600']}"
    )
    print(f"[Probe 556] 4D SU(3) Weyl 15-Thermometer on L={res['L_thermometer']} (Target Haar=15.0, Flat=6.0, Max=27.0):")
    def _fmt_r(v: dict) -> str:
        rp = f"{v['R_phys_fm']:.2f}fm" if v["R_phys_fm"] is not None else "lat"
        return f"R={v['R']}({rp}):{v['mean_weyl_j']:5.2f} [p05={v['frac_below_0_05']:.4f}]"

    print("  [A] BARE R x R loops E[|Delta(W_{R x R})|^2] (contains UV perimeter self-energy noise):")
    for row in res["weyl_15_thermometer_hot_start_rows"]:
        l_str = f"L={row['L_phys_fm']:.2f}fm" if row["L_phys_fm"] is not None else "strong-c"
        vals = " | ".join(_fmt_r(v) for v in row["bare_loops"].values())
        print(f"    beta={row['beta']:5.3f} ({l_str:8s} | {row['physical_regime']:27s}) | {vals}")
    print(f"  [B] SPATIALLY APE-SMEARED (Delta_t=0 OS3-safe, {res['n_ape_steps']}x alpha={res['alpha_ape']}) R x R loops E[|Delta|^2]:")
    for row in res["weyl_15_thermometer_hot_start_rows"]:
        l_str = f"L={row['L_phys_fm']:.2f}fm" if row["L_phys_fm"] is not None else "strong-c"
        vals = " | ".join(_fmt_r(v) for v in row["ape_smeared_spatial_loops"].values())
        print(
            f"    beta={row['beta']:5.3f} ({l_str:8s} | UV-split {row['midR_label']}: {row['uv_perimeter_noise_split_midR']:+6.2f}) | {vals}"
        )
    print("  [C] Adversarial Flat-Cartan Cold-Start (U=I_3, initial |Delta|^2=0.0) escape:")
    for row in res["weyl_15_thermometer_cold_flat_cartan_rows"]:
        bvals = " | ".join(f"R={v['R']}:{v['mean_weyl_j']:5.2f}" for v in row["bare_loops"].values())
        svals = " | ".join(f"R={v['R']}:{v['mean_weyl_j']:5.2f}" for v in row["ape_smeared_spatial_loops"].values())
        print(f"    beta={row['beta']:5.3f} [COLD I3 -> {row['n_therm_sweeps']} sw] BARE   | {bvals}")
        print(f"    beta={row['beta']:5.3f} [COLD I3 -> {row['n_therm_sweeps']} sw] SMEARED| {svals}")
    print(f"[Probe 556] SHA-256: {payload['sha256_certificate']}")


if __name__ == "__main__":
    main()
