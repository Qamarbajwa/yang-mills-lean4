"""
scripts/probe_557_milestone_f7_cayley_hamilton_weyl_trace_and_matched_flow_collapse_audit.py

Milestone F7 (v1.53.0 | CUDA Test #130 Landmark): NVIDIA RTX A2000 GPU Audit of:
  1. Eigenvalue-Free Cayley-Hamilton SU(3) Weyl Trace Discriminant:
     |Delta(U)|^2 = 27 - 18 |t|^2 - |t|^4 + 8 Re(t^3) (t = Tr U), verified against
     torch.linalg.eigvals to machine precision (< 1e-12) across 100,000 Haar SU(3) matrices
     and live 4D Wilson loops, then used for all lattice measurements.
  2. Exact Delta_t = 0 Spatial RK3 Luscher Gradient Flow OS3 Theta-Commutation Audit.
  3. Upgraded Thermalization & Equilibrium Verification:
     160 total sweeps = 32 x (1 Cabibbo-Marinari heatbath + 4 exact microcanonical over-relaxation
     sweeps) in complex64 -> complex128, verifying hot-start vs. cold-start equilibrium convergence
     at beta = 6.00 (12^4) on both average plaquette <P> and matched-flow W_15.
  4. Matched-Ratio Quadratic Delta_t = 0 Spatial RK3 Flow in 3D Diffusion Convention:
     tau_lat(R) = (c0^2 / 6) * R^2 (sqrt(6*tau) = c0 * R, c0 = 0.35) vs. Fixed APE-6 (alpha = 0.50)
     and Bare spatial loops on R >= 2:
       - Clean physical-volume collapse set at comparable L_phys ~ 1.0-1.1 fm
         (12^4 @ beta = 6.00 [1.12 fm] vs. 16^4 @ beta = 6.28 [0.96 fm], alongside 12^4 @ beta = 5.70
         [2.05 fm]) to test continuum scaling collapse and extract R_phys^* where W_15 crosses 6.0.
       - Segregated femtovolume finite-size controls (12^4 @ beta = 6.50 [0.54 fm] and 12^4 @ beta = 6.80
         [0.38 fm]) kept strictly out of the infinite-volume collapse extraction.
  5. Unified Frobenius-Schur Exceptional-Group Variance & Zero-Pinsker Dobrushin Ladder:
     9 * sqrt(2 * (1 + |iota_rho|)) * beta * exp(3*beta) < d_rho across
     E_8 (1/61504) < F_4 (1/676) < G_2 (1/49) < SU(3) (1/18) < SU(2) (1/4).

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false
(Flag 1A = true witness-bound; Flag 1B / Flag 2 / Flag 3 / E-GROUP-GEN = false STRICTLY OPEN).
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
    measure_milestone_f7_cayley_hamilton_weyl_trace_and_matched_flow_collapse_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    res = measure_milestone_f7_cayley_hamilton_weyl_trace_and_matched_flow_collapse_4d(
        n_haar_benchmark=100000,
        run_specs=(
            {"beta": 5.70, "L": 12, "loop_sizes": (1, 2, 3, 4, 5, 6), "role": "physical_volume_collapse"},
            {"beta": 6.00, "L": 12, "loop_sizes": (1, 2, 3, 4, 5, 6), "role": "physical_volume_collapse"},
            {"beta": 6.28, "L": 16, "loop_sizes": (1, 2, 3, 4, 5, 6, 7, 8), "role": "physical_volume_collapse"},
            {"beta": 6.50, "L": 12, "loop_sizes": (1, 2, 3, 4, 5, 6), "role": "femtovolume_finite_size_control"},
            {"beta": 6.80, "L": 12, "loop_sizes": (1, 2, 3, 4, 5, 6), "role": "femtovolume_finite_size_control"},
        ),
        c0_flow_ratio=0.35,
        companion_c0_flow_ratio=0.65,
        diffusion_kappa_3d=6.0,
        rk3_max_dt=0.03,
        n_compound_steps=32,
        n_or_per_hb=4,
        n_ape_steps=6,
        alpha_ape=0.50,
        max_loops_per_r=24000,
        verify_hot_cold_beta=6.00,
        verify_hot_cold_L=12,
        seed=5572026,
        device=device,
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    payload = {
        "probe_id": "probe_557_milestone_f7_cayley_hamilton_weyl_trace_and_matched_flow_collapse_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "SUN3UntruncatedCrossoverBochnerTier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_transfer_gap": "STRICTLY OPEN (matched-ratio 3D Delta_t=0 spatial RK3 flow collapses W_15(R_phys; c0) across matched physical volumes L_phys~1.0-1.1 fm; uniform L->infty crossover transfer gap remains strictly open)",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
        "results": res,
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = (
        REPO_ROOT
        / "reports"
        / "probe_557_milestone_f7_cayley_hamilton_weyl_trace_and_matched_flow_collapse_audit.json"
    )
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    ch = res["cayley_hamilton_benchmark"]
    eq = res["hot_vs_cold_equilibrium_check"]
    print(
        f"[Probe 557] Device: {gpu_name} | Elapsed: {elapsed_s}s | "
        f"Therm: {res['total_therm_sweeps']} sweeps ({eq['protocol']}) | F7_ALL={res['milestone_f7_verified']}"
    )
    print(
        f"[Probe 557] Cayley-Hamilton Trace Discriminant ({ch['n_haar_samples']} Haar SU(3)): "
        f"max_err={ch['haar_max_abs_err_vs_eigvals']:.2e} | loop_err={ch['live_wilson_loop_max_abs_err_vs_eigvals']:.2e} | "
        f"mean={ch['haar_mean_weyl_j_poly']:.4f} | poly={ch['trace_poly_ms']:.3f}ms vs eigvals={ch['eigvals_ms']:.3f}ms "
        f"({ch['speedup_factor_x']:.1f}x speedup)"
    )
    print(
        f"[Probe 557] Delta_t=0 Spatial RK3 Flow OS3 Theta-Commutation err: "
        f"{res['os3_delta_t_zero_theta_commutation']['max_abs_err']:.2e}"
    )
    print(
        f"[Probe 557] Hot vs Cold Equilibrium Check (beta={eq['beta']:.2f}, L={eq['L']}, {eq['total_sweeps_each']} sweeps): "
        f"<P>_hot={eq['hot_mean_plaquette']:.6f} vs <P>_cold={eq['cold_mean_plaquette']:.6f} "
        f"(|diff|={eq['plaquette_abs_diff']:.6f}) | W15(R=2): {eq['hot_matched_R2_weyl_j']:.2f} vs {eq['cold_matched_R2_weyl_j']:.2f} | "
        f"W15(R=3): {eq['hot_matched_R3_weyl_j']:.2f} vs {eq['cold_matched_R3_weyl_j']:.2f} | OK={eq['verified']}"
    )
    print(f"[Probe 557] Physical-Volume Collapse Bands (R >= 2, tau=(c0^2/6)*R^2, c0={res['c0_flow_ratio']}):")
    for bname, binfo in res["physical_volume_collapse_bands_R_ge_2"].items():
        if binfo.get("count", 0) == 0:
            continue
        print(
            f"  [{bname}] n={binfo['count']} | Bare spread={binfo['bare_spread']:.2f} | "
            f"APE-6 spread={binfo['fixed_ape_spread']:.2f} | Matched RK3 spread={binfo['matched_flow_spread']:.2f} "
            f"({binfo['spread_reduction_vs_fixed_ape_x']:.2f}x tighter vs APE-6, mean={binfo['matched_flow_mean']:.2f})"
        )
        for p in binfo["points"]:
            print(
                f"    beta={p['beta']:5.2f} (L={p['L']:2d}, {p['L_phys_fm']:.2f}fm) R={p['R']} ({p['R_phys_fm']:.3f}fm, tau={p['tau_lat']:.4f}) | "
                f"Bare={p['bare_weyl_j']:5.2f} | APE-6={p['fixed_ape_weyl_j']:5.2f} | Matched RK3={p['matched_flow_weyl_j']:5.2f}"
            )
    print(
        f"[Probe 557] Extracted Physical Crossover Scale R_phys^* (W_15 = 6.0, R >= 2, c0={res['c0_flow_ratio']}): "
        f"{res['extracted_crossover_scale_R_phys_star_fm']} fm | per-ensemble={res['extracted_crossover_scale_by_ensemble_fm']}"
    )
    comp = res.get("companion_c0_collapse_summary")
    if comp is not None:
        print(
            f"[Probe 557] Companion UV-Resolved Flow Ratio c0={res['companion_c0_flow_ratio']} "
            f"(R >= 2, r_flow >= 1.3a): R_phys^* = {comp['extracted_crossover_scale_R_phys_star_fm']} fm | "
            f"per-ensemble={comp['extracted_crossover_scale_by_ensemble_fm']}"
        )
        for bname, binfo in comp["bands"].items():
            if binfo.get("count", 0) == 0:
                continue
            print(
                f"  [c0={res['companion_c0_flow_ratio']} {bname}] n={binfo['count']} | APE-6 spread={binfo['fixed_ape_spread']:.2f} | "
                f"Matched RK3 spread={binfo['matched_flow_spread']:.2f} "
                f"({binfo['spread_reduction_vs_fixed_ape_x']:.2f}x tighter vs APE-6, mean={binfo['matched_flow_mean']:.2f})"
            )
            for p in binfo["points"]:
                print(
                    f"    beta={p['beta']:5.2f} (L={p['L']:2d}, {p['L_phys_fm']:.2f}fm) R={p['R']} ({p['R_phys_fm']:.3f}fm, tau={p['tau_lat']:.4f}) | "
                    f"APE-6={p['fixed_ape_weyl_j']:5.2f} | Matched RK3(c0=0.65)={p['matched_flow_weyl_j']:5.2f}"
                )
    print("[Probe 557] Physical-Volume Collapse Ensembles (Matched RK3 Spatial Flow W_15, c0=0.35, 3D kappa=6):")
    for row in res["physical_volume_collapse_rows"]:
        vals = " | ".join(
            f"R={st['R']}({st['R_phys_fm']:.2f}fm):{st['mean_weyl_j']:5.2f}"
            for st in row["matched_rk3_flow_loops"].values()
            if st["R"] >= 2
        )
        print(f"  beta={row['beta']:5.2f} (L={row['L']:2d}, L_phys={row['L_phys_fm']:.2f}fm, <P>={row['mean_plaquette_chi3']:.4f}) | {vals}")
    print("[Probe 557] Segregated Femtovolume Finite-Size Controls (NOT mixed into collapse):")
    for row in res["femtovolume_finite_size_control_rows"]:
        vals = " | ".join(
            f"R={st['R']}({st['R_phys_fm']:.2f}fm):{st['mean_weyl_j']:5.2f}"
            for st in row["matched_rk3_flow_loops"].values()
            if st["R"] >= 2
        )
        print(f"  beta={row['beta']:5.2f} (L={row['L']:2d}, L_phys={row['L_phys_fm']:.2f}fm [FEMTO], <P>={row['mean_plaquette_chi3']:.4f}) | {vals}")
    print("[Probe 557] Unified Frobenius-Schur Exceptional-Group Ladder (9*sqrt(2*(1+|iota|))*beta*exp(3*beta) < d):")
    for row in res["frobenius_schur_exceptional_ladder"]:
        print(
            f"  {row['group']:6s} (d={row['dim_rep']:3d}, iota={row['frobenius_schur_iota']:+d}, {row['rep_class']:10s}) | "
            f"Var=1/{row['var_haar_exact_inv']:<5d} ({row['var_haar_exact']:.8f}) | "
            f"beta_Dobr={row['dobrushin_beta_threshold_exact']:.6f}"
        )
    print(f"[Probe 557] SHA-256: {payload['sha256_certificate']}")


if __name__ == "__main__":
    main()
