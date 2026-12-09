"""
scripts/probe_560_milestone_f10_multi_beta_flow_limit_and_haar_ball_gpu.py

Milestone F10 Multi-Beta Continuum Flow-Limit & Haar-Ball Defect GPU Probe (Probe 560, v1.56.0):
Runs on NVIDIA RTX A2000 under a strict < 600 MB peak allocated VRAM guardrail via
`apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d` across two matched physical volumes:
  - 16^4 at beta = 5.85 (a ~ 0.123 fm, L_phys ~ 1.97 fm)
  - 20^4 at beta = 6.00 (a ~ 0.0931 fm, L_phys ~ 1.86 fm)
Measures:
  1. Audit #0 / TIER2-FLAG3 Fixed-tau_phys -> 0+ Escape:
     4D isotropic RK3 flow across matched physical flow times tau_phys in {0.004, 0.009, 0.015} fm^2,
     checking SO(4) isotropy (E_mag/E_elec ~ 1) and tracking the retreat of the OS3 negative-curvature
     wall inside r <= sqrt(8 tau_phys) as tau_phys -> 0+.
  2. Matched Physical-Flow 3D Homothetic Shear Across Two Lattice Spacings (tau_3d_phys ~ 0.0039 fm^2):
     Compares three-scale wrap-free Delta_Gamma_shear and Delta(-ln W_3) at beta = 5.85 (tau_lat = 0.26)
     vs beta = 6.00 (tau_lat = 0.45), testing physical string-tension scaling sigma_lat / a(beta)^2.
  3. Catch B Empirical Haar-Ball Plaquette Defect Distribution P(1 - chi_3(U_p) > kappa^2 / 12)
     across kappa in {0.5, 1.0, 1.5, 2.0, 2.5, 3.0} at both bare beta values.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false
(Flag 1A = true witness-bound; Flag 1B / Flag 2 / Flag 3 / E-GROUP-GEN = false STRICTLY OPEN).
"""

from __future__ import annotations

import gc
import hashlib
import json
import math
from pathlib import Path
import sys
import time
from typing import Any

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    _advance_su3_hb_or_cycles_4d,
    _jackknife_and_madras_sokal_stats,
    _max_unitarity_err_4d,
    _mean_plaquette_chi3_4d,
    _measure_plaquette_action_density_correlator_4d,
    _measure_rectangular_loop_four_locks_4d,
    _reunitarize_su3_gram_schmidt_4d,
    _thermalize_su3_hb_or_4d,
    apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d,
    apply_spatial_rk3_wilson_flow_step_4d,
    measure_plaquette_defect_fraction_4d,
    measure_polyakov_loop_4d,
    su3_heat_kernel_weyl_invert,
)


def _flush_cuda(device: torch.device) -> None:
    gc.collect()
    if device.type == "cuda":
        torch.cuda.synchronize(device)
        torch.cuda.empty_cache()


def _run_beta_ensemble(
    L: int,
    beta: float,
    a_fm: float,
    tau_4d_phys_grid_fm2: tuple[float, ...],
    tau_3d_phys_fm2: float,
    n_burnin: int,
    n_cfg: int,
    n_sep: int,
    seed: int,
    device: torch.device,
) -> dict[str, Any]:
    gen = torch.Generator(device=device)
    gen.manual_seed(seed)
    rk3_max_dt = 0.03
    tau_4d_lat_grid = tuple(round(tp / (a_fm ** 2), 6) for tp in tau_4d_phys_grid_fm2)
    tau_3d_lat = tau_3d_phys_fm2 / (a_fm ** 2)
    kappa_grid = (0.5, 1.0, 1.5, 2.0, 2.5, 3.0)
    candidate_pairs = [(3, 3), (2, 4), (4, 4), (2, 6), (6, 6), (3, 9)]
    shear_pairs = [(rl, tl) for (rl, tl) in candidate_pairs if max(rl, tl) < L // 2]

    with torch.no_grad():
        u_cur = _thermalize_su3_hb_or_4d(
            L, beta, init="hot", n_compound_steps=n_burnin,
            n_or_per_hb=4, device=device, gen=gen,
        )
        u_cur = _reunitarize_su3_gram_schmidt_4d(u_cur)
        max_uerr = _max_unitarity_err_4d(u_cur)
        _flush_cuda(device)

        plaq_series: list[float] = []
        poly_series: list[float] = []
        defect_mean_series: list[float] = []
        defect_max_series: list[float] = []
        defect_frac_series: dict[str, list[float]] = {f"kappa_{k:.2f}": [] for k in kappa_grid}

        os3_series: dict[float, dict[str, list[float]]] = {
            tp: {"E_mag_over_elec": [], "C_temp_d2_r0": [], "C_temp_d2_r1": [], "C_temp_d2_r2": []}
            for tp in tau_4d_phys_grid_fm2
        }
        shear_series: dict[tuple[int, int], dict[str, list[float]]] = {
            pair: {"D_mean": [], "D_var": [], "W_3": [], "W_8": []}
            for pair in shear_pairs
        }

        for cfg_idx in range(n_cfg):
            if cfg_idx > 0:
                u_cur, uerr_s = _advance_su3_hb_or_cycles_4d(
                    u_cur, beta, n_cycles=n_sep, n_or_per_hb=4, reunit_every=1, gen=gen
                )
                max_uerr = max(max_uerr, uerr_s)
                _flush_cuda(device)

            u64_base = _reunitarize_su3_gram_schmidt_4d(u_cur.to(torch.complex128))
            plaq_series.append(float(_mean_plaquette_chi3_4d(u64_base)))
            poly_series.append(abs(measure_polyakov_loop_4d(u64_base)))
            dstat = measure_plaquette_defect_fraction_4d(u64_base, kappa_grid=kappa_grid)
            defect_mean_series.append(dstat["mean_defect"])
            defect_max_series.append(dstat["max_defect"])
            for kk, kv in dstat["exceed_fraction_by_kappa"].items():
                defect_frac_series[kk].append(kv)
            del u64_base
            _flush_cuda(device)

            # 3D matched physical flow shear
            u_f3 = u_cur.to(torch.complex64).clone() if device.type == "cuda" else u_cur.clone()
            n_sub3 = max(1, int(math.ceil(tau_3d_lat / rk3_max_dt)))
            dt3 = tau_3d_lat / float(n_sub3)
            for _ in range(n_sub3):
                u_f3 = apply_spatial_rk3_wilson_flow_step_4d(u_f3, dt3)
            u_chk3 = _reunitarize_su3_gram_schmidt_4d(u_f3.to(torch.complex128))
            del u_f3
            _flush_cuda(device)
            for (rl, tl) in shear_pairs:
                st = _measure_rectangular_loop_four_locks_4d(u_chk3, rl, tl, spatial_only=True)
                for k_name in ("D_mean", "D_var", "W_3", "W_8"):
                    shear_series[(rl, tl)][k_name].append(st[k_name])
            del u_chk3
            _flush_cuda(device)

            # 4D low-VRAM monotonic isotropic flow across tau_4d_phys_grid_fm2
            u_f4 = u_cur.to(torch.complex64).clone() if device.type == "cuda" else u_cur.clone()
            tau_cur = 0.0
            for tp_fm2, tau_lat_t in zip(tau_4d_phys_grid_fm2, tau_4d_lat_grid):
                rem = tau_lat_t - tau_cur
                if rem > 1e-12:
                    n_sub4 = max(1, int(math.ceil(rem / rk3_max_dt)))
                    dt4 = rem / float(n_sub4)
                    for _ in range(n_sub4):
                        u_f4 = apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d(u_f4, dt4)
                    tau_cur = tau_lat_t
                u_chk4 = _reunitarize_su3_gram_schmidt_4d(u_f4.to(torch.complex128))
                c4 = _measure_plaquette_action_density_correlator_4d(u_chk4, max_r=4)
                del u_chk4
                _flush_cuda(device)
                ct = c4["C_temp"]
                os3_series[tp_fm2]["E_mag_over_elec"].append(c4["E_mag_over_elec_ratio"])
                os3_series[tp_fm2]["C_temp_d2_r0"].append(2.0 * (ct[1] - ct[0]))
                os3_series[tp_fm2]["C_temp_d2_r1"].append(ct[2] - 2.0 * ct[1] + ct[0])
                os3_series[tp_fm2]["C_temp_d2_r2"].append(ct[3] - 2.0 * ct[2] + ct[1])
            del u_f4
            _flush_cuda(device)

    os3_summary: dict[str, Any] = {}
    for tp_fm2, tau_lat_t in zip(tau_4d_phys_grid_fm2, tau_4d_lat_grid):
        buf = os3_series[tp_fm2]
        em = _jackknife_and_madras_sokal_stats(buf["E_mag_over_elec"])
        d0 = _jackknife_and_madras_sokal_stats(buf["C_temp_d2_r0"])
        d1 = _jackknife_and_madras_sokal_stats(buf["C_temp_d2_r1"])
        d2 = _jackknife_and_madras_sokal_stats(buf["C_temp_d2_r2"])
        os3_summary[f"tau_phys_{tp_fm2:.3f}_fm2"] = {
            "tau_phys_fm2": tp_fm2,
            "tau_lat": tau_lat_t,
            "sqrt8tau_phys_fm": round(math.sqrt(8.0 * tp_fm2), 4),
            "E_mag_over_elec": round(em["mean"], 5),
            "E_mag_over_elec_err": round(em["jk_err"], 5),
            "C_temp_d2_r0": d0["mean"],
            "C_temp_d2_r1": d1["mean"],
            "C_temp_d2_r1_err": d1["jk_err"],
            "C_temp_d2_r1_z": round(d1["mean"] / d1["jk_err"], 2) if d1["jk_err"] > 1e-18 else 0.0,
            "C_temp_d2_r2": d2["mean"],
            "C_temp_d2_r2_err": d2["jk_err"],
            "C_temp_d2_r2_z": round(d2["mean"] / d2["jk_err"], 2) if d2["jk_err"] > 1e-18 else 0.0,
        }

    shear_comparisons: dict[str, Any] = {}
    for name, p_sq, p_rect in [
        ("scale_0_3x3_vs_2x4", (3, 3), (2, 4)),
        ("scale_1_4x4_vs_2x6", (4, 4), (2, 6)),
        ("scale_1p5_6x6_vs_3x9", (6, 6), (3, 9)),
    ]:
        if p_sq in shear_series and p_rect in shear_series:
            sq_d, re_d = shear_series[p_sq]["D_mean"], shear_series[p_rect]["D_mean"]
            sq_w3, re_w3 = shear_series[p_sq]["W_3"], shear_series[p_rect]["W_3"]
            n_s = len(sq_d)
            tot_sq, tot_re = sum(sq_d), sum(re_d)
            dg_full = su3_heat_kernel_weyl_invert(tot_sq / n_s) - su3_heat_kernel_weyl_invert(tot_re / n_s)
            dg_jks = [
                su3_heat_kernel_weyl_invert((tot_sq - sq_d[k]) / (n_s - 1))
                - su3_heat_kernel_weyl_invert((tot_re - re_d[k]) / (n_s - 1))
                for k in range(n_s)
            ]
            dg_bar = sum(dg_jks) / n_s
            dg_err = math.sqrt(max(0.0, ((n_s - 1.0) / n_s) * sum((v - dg_bar) ** 2 for v in dg_jks)))
            dA = (p_sq[0] * p_sq[1]) - (p_rect[0] * p_rect[1])
            tot_w3_sq, tot_w3_re = sum(sq_w3), sum(re_w3)
            dlw3 = (
                (-math.log(tot_w3_sq / n_s)) - (-math.log(tot_w3_re / n_s))
                if (tot_w3_sq > 0 and tot_w3_re > 0) else None
            )
            sigma_phys_inv_fm2 = None if dlw3 is None else round((dlw3 / float(dA)) / (a_fm ** 2), 3)
            shear_comparisons[name] = {
                "delta_area_lat": dA,
                "delta_area_phys_fm2": round(dA * (a_fm ** 2), 5),
                "delta_Gamma": round(dg_full, 5),
                "delta_Gamma_jk_err": round(dg_err, 5),
                "z_score_delta_Gamma": round(dg_full / dg_err, 2) if dg_err > 1e-12 else 0.0,
                "delta_neg_ln_W3": None if dlw3 is None else round(dlw3, 5),
                "est_sigma_phys_inv_fm2": sigma_phys_inv_fm2,
            }

    return {
        "L": L,
        "beta": beta,
        "a_fm": a_fm,
        "L_phys_fm": round(L * a_fm, 3),
        "n_cfg": n_cfg,
        "max_unitarity_err": max_uerr,
        "plaquette": _jackknife_and_madras_sokal_stats(plaq_series),
        "polyakov_abs": _jackknife_and_madras_sokal_stats(poly_series),
        "catch_b_bare_plaquette_defect_stats": {
            "mean_defect": round(sum(defect_mean_series) / len(defect_mean_series), 6),
            "max_defect_mean": round(sum(defect_max_series) / len(defect_max_series), 6),
            "exceed_fraction_by_kappa": {
                kk: round(sum(vals) / len(vals), 6) for kk, vals in defect_frac_series.items()
            },
        },
        "tau_4d_phys_sweep": os3_summary,
        "tau_3d_phys_matched_shear": {
            "tau_3d_phys_fm2": tau_3d_phys_fm2,
            "tau_3d_lat": round(tau_3d_lat, 5),
            "homothetic_comparisons": shear_comparisons,
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"
    if device.type == "cuda":
        torch.cuda.reset_peak_memory_stats(device)

    tau_4d_phys_grid = (0.004, 0.009, 0.015)
    tau_3d_phys = 0.0039

    ens_585 = _run_beta_ensemble(
        L=16, beta=5.85, a_fm=0.123,
        tau_4d_phys_grid_fm2=tau_4d_phys_grid, tau_3d_phys_fm2=tau_3d_phys,
        n_burnin=60, n_cfg=8, n_sep=12, seed=560585, device=device,
    )
    _flush_cuda(device)
    ens_600 = _run_beta_ensemble(
        L=20, beta=6.00, a_fm=0.0931,
        tau_4d_phys_grid_fm2=tau_4d_phys_grid, tau_3d_phys_fm2=tau_3d_phys,
        n_burnin=60, n_cfg=8, n_sep=12, seed=560600, device=device,
    )
    _flush_cuda(device)

    peak_alloc_mb = (
        round(torch.cuda.max_memory_allocated(device) / (1024.0 ** 2), 2)
        if device.type == "cuda" else 0.0
    )
    peak_reserved_mb = (
        round(torch.cuda.max_memory_reserved(device) / (1024.0 ** 2), 2)
        if device.type == "cuda" else 0.0
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    vram_under_600 = bool(peak_alloc_mb < 600.0)
    isotropy_ok = bool(
        all(abs(v["E_mag_over_elec"] - 1.0) < 0.03 for v in ens_585["tau_4d_phys_sweep"].values())
        and all(abs(v["E_mag_over_elec"] - 1.0) < 0.03 for v in ens_600["tau_4d_phys_sweep"].values())
    )
    os3_retreat_ok = bool(
        ens_600["tau_4d_phys_sweep"]["tau_phys_0.004_fm2"]["C_temp_d2_r1"] > 0.0
        and ens_600["tau_4d_phys_sweep"]["tau_phys_0.015_fm2"]["C_temp_d2_r1"] < 0.0
    )

    payload = {
        "probe_id": "probe_560_milestone_f10_multi_beta_flow_limit_and_haar_ball_gpu",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "vram_guardrail": {
            "peak_allocated_mb": peak_alloc_mb,
            "peak_reserved_mb": peak_reserved_mb,
            "peak_allocated_under_600mb": vram_under_600,
        },
        "ensembles": {
            "beta_5p85_16_4": ens_585,
            "beta_6p00_20_4": ens_600,
        },
        "milestone_f10_verdict": {
            "vram_under_600mb": vram_under_600,
            "so4_isotropy_preserved_both_betas": isotropy_ok,
            "os3_wall_retreats_as_tau_phys_shrinks": os3_retreat_ok,
            "all_checks_pass": bool(
                vram_under_600 and isotropy_ok and os3_retreat_ok
                and ens_585["max_unitarity_err"] < 1e-5
                and ens_600["max_unitarity_err"] < 1e-5
            ),
        },
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_gap": "STRICTLY OPEN",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_560_milestone_f10_multi_beta_flow_limit_and_haar_ball_gpu.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"[Probe 560 F10] Device: {gpu_name} | Elapsed: {elapsed_s}s ({elapsed_s/60:.1f} min) | "
        f"PeakAlloc={peak_alloc_mb} MB (<600={vram_under_600}) | PeakRes={peak_reserved_mb} MB"
    )
    for tag, ens in (("16^4 @ 5.85", ens_585), ("20^4 @ 6.00", ens_600)):
        print(f"  === {tag} (L_phys={ens['L_phys_fm']} fm, uerr={ens['max_unitarity_err']:.2e}) ===")
        for tk, tv in ens["tau_4d_phys_sweep"].items():
            print(
                f"    4D {tk} (tau_lat={tv['tau_lat']:.2f}): E_mag/E_elec={tv['E_mag_over_elec']} | "
                f"C''(1)={tv['C_temp_d2_r1']:.3e} (Z={tv['C_temp_d2_r1_z']})"
            )
        for nk, nv in ens["tau_3d_phys_matched_shear"]["homothetic_comparisons"].items():
            print(
                f"    3D {nk}: dGamma={nv['delta_Gamma']} +/- {nv['delta_Gamma_jk_err']} (Z={nv['z_score_delta_Gamma']}) | "
                f"est_sigma_phys={nv['est_sigma_phys_inv_fm2']} fm^-2"
            )
    print(f"[Probe 560 F10] Verdict: {payload['milestone_f10_verdict']}")
    print(f"[Probe 560 F10] SHA-256: {payload['sha256_certificate']} -> {out_path}")


if __name__ == "__main__":
    main()
