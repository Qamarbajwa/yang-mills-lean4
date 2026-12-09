"""
scripts/probe_559b_milestone_f9_track_b_addendum_gpu.py

Milestone F9 Track B Supplemental GPU Addendum (Probe 559B on 20^4, beta = 6.00):
Resolves both Stop-Gate 3 disclosures from Option A Probe 559 under a strict < 600 MB VRAM guardrail
(streaming one configuration at a time with explicit tensor deletion and torch.cuda.empty_cache()):
  1. Audit #0 4D Isotropic RK3 Flow (tau_4d in {0.50, 1.50, 2.50}):
     Resolves the open-half-space discrete curvature flip C''(r = 1a) = C(2) - 2*C(1) + C(0) < 0
     on the dimension-4 plaquette action density E(x) while preserving SO(4) isotropy.
  2. Audit #2 Fixed-tau_3D = 0.45 Wrap-Free Three-Scale Homothetic Shear on 20^4:
     Keeps (6,6) vs. (3,9) (T = 9 < L/2 = 10) safely below the 15^- Weyl heat-kernel inversion
     ceiling to verify monotone three-scale Delta_Gamma_shear growth across (3,3)-(2,4),
     (4,4)-(2,6), and (6,6)-(3,9) alongside Var(|Delta|^2), kappa = ln(W_8)/ln(W_3), and Delta_10.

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
    apply_4d_isotropic_rk3_wilson_flow_step_4d,
    apply_spatial_rk3_wilson_flow_step_4d,
    measure_polyakov_loop_4d,
    su3_heat_kernel_weyl_invert,
)


def _flush_cuda(device: torch.device) -> None:
    gc.collect()
    if device.type == "cuda":
        torch.cuda.synchronize(device)
        torch.cuda.empty_cache()


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"
    if device.type == "cuda":
        torch.cuda.reset_peak_memory_stats(device)

    L = 20
    beta = 6.00
    n_burnin_cycles = 60
    n_cfg = 8
    n_sep_cycles = 12
    n_or_per_hb = 4
    reunit_every = 1
    rk3_max_dt = 0.03
    tau_4d_grid = (0.50, 1.50, 2.50)
    tau_3d_shear = 0.45
    shear_pairs = [(3, 3), (2, 4), (4, 4), (2, 6), (6, 6), (3, 9)]
    seed = 55902026

    gen = torch.Generator(device=device)
    gen.manual_seed(seed)

    with torch.no_grad():
        u_cur = _thermalize_su3_hb_or_4d(
            L, beta, init="hot", n_compound_steps=n_burnin_cycles,
            n_or_per_hb=n_or_per_hb, device=device, gen=gen,
        )
        u_cur = _reunitarize_su3_gram_schmidt_4d(u_cur)
        max_uerr = _max_unitarity_err_4d(u_cur)
        _flush_cuda(device)

        plaq_series: list[float] = []
        poly_series: list[float] = []

        os3_4d_series: dict[float, dict[str, list[float]]] = {
            tau: {
                "C_temp_r0": [], "C_temp_r1": [], "C_temp_r2": [], "C_temp_r3": [],
                "C_spat_r0": [], "C_spat_r1": [], "C_spat_r2": [], "C_spat_r3": [],
                "C_temp_d2_r0": [], "C_temp_d2_r1": [], "C_temp_d2_r2": [],
                "C_spat_d2_r0": [], "C_spat_d2_r1": [], "C_spat_d2_r2": [],
                "E_mag_over_elec": [],
            }
            for tau in tau_4d_grid
        }
        shear_series: dict[tuple[int, int], dict[str, list[float]]] = {
            pair: {"D_mean": [], "D_var": [], "W_3": [], "W_8": [], "W_10": [], "W_27": []}
            for pair in shear_pairs
        }

        for cfg_idx in range(n_cfg):
            if cfg_idx > 0:
                u_cur, uerr_step = _advance_su3_hb_or_cycles_4d(
                    u_cur, beta, n_cycles=n_sep_cycles,
                    n_or_per_hb=n_or_per_hb, reunit_every=reunit_every, gen=gen,
                )
                max_uerr = max(max_uerr, uerr_step)
                _flush_cuda(device)

            # Base snapshot observables
            u64_base = _reunitarize_su3_gram_schmidt_4d(u_cur.to(torch.complex128))
            plaq_series.append(float(_mean_plaquette_chi3_4d(u64_base)))
            poly_series.append(abs(measure_polyakov_loop_4d(u64_base)))
            del u64_base
            _flush_cuda(device)

            # --- Stream 1: 3D intra-slice RK3 flow to tau_3d_shear = 0.45 ---
            u_flow3 = u_cur.to(torch.complex64).clone() if device.type == "cuda" else u_cur.clone()
            n_sub3 = max(1, int(math.ceil(tau_3d_shear / rk3_max_dt)))
            dt3 = tau_3d_shear / float(n_sub3)
            for _ in range(n_sub3):
                u_flow3 = apply_spatial_rk3_wilson_flow_step_4d(u_flow3, dt3)
            u_chk3 = _reunitarize_su3_gram_schmidt_4d(u_flow3.to(torch.complex128))
            del u_flow3
            _flush_cuda(device)

            for (rl, tl) in shear_pairs:
                st = _measure_rectangular_loop_four_locks_4d(u_chk3, rl, tl, spatial_only=True)
                sbuf = shear_series[(rl, tl)]
                for k_name in ("D_mean", "D_var", "W_3", "W_8", "W_10", "W_27"):
                    sbuf[k_name].append(st[k_name])
            del u_chk3
            _flush_cuda(device)

            # --- Stream 2: Monotonic 4D isotropic RK3 flow across tau_4d in {0.50, 1.50, 2.50} ---
            u_flow4 = u_cur.to(torch.complex64).clone() if device.type == "cuda" else u_cur.clone()
            tau_cur = 0.0
            for tau_target in tau_4d_grid:
                rem = tau_target - tau_cur
                if rem > 1e-12:
                    n_sub4 = max(1, int(math.ceil(rem / rk3_max_dt)))
                    dt4 = rem / float(n_sub4)
                    for _ in range(n_sub4):
                        u_flow4 = apply_4d_isotropic_rk3_wilson_flow_step_4d(u_flow4, dt4)
                    tau_cur = tau_target
                u_chk4 = _reunitarize_su3_gram_schmidt_4d(u_flow4.to(torch.complex128))
                c4 = _measure_plaquette_action_density_correlator_4d(u_chk4, max_r=4)
                del u_chk4
                _flush_cuda(device)

                buf4 = os3_4d_series[tau_target]
                ct = c4["C_temp"]
                cs = c4["C_spat"]
                buf4["C_temp_r0"].append(ct[0])
                buf4["C_temp_r1"].append(ct[1])
                buf4["C_temp_r2"].append(ct[2])
                buf4["C_temp_r3"].append(ct[3])
                buf4["C_spat_r0"].append(cs[0])
                buf4["C_spat_r1"].append(cs[1])
                buf4["C_spat_r2"].append(cs[2])
                buf4["C_spat_r3"].append(cs[3])
                buf4["C_temp_d2_r0"].append(2.0 * (ct[1] - ct[0]))
                buf4["C_temp_d2_r1"].append(ct[2] - 2.0 * ct[1] + ct[0])
                buf4["C_temp_d2_r2"].append(ct[3] - 2.0 * ct[2] + ct[1])
                buf4["C_spat_d2_r0"].append(2.0 * (cs[1] - cs[0]))
                buf4["C_spat_d2_r1"].append(cs[2] - 2.0 * cs[1] + cs[0])
                buf4["C_spat_d2_r2"].append(cs[3] - 2.0 * cs[2] + cs[1])
                buf4["E_mag_over_elec"].append(c4["E_mag_over_elec_ratio"])
            del u_flow4
            _flush_cuda(device)

    peak_alloc_mb = (
        round(torch.cuda.max_memory_allocated(device) / (1024.0 ** 2), 2)
        if device.type == "cuda" else 0.0
    )
    peak_reserved_mb = (
        round(torch.cuda.max_memory_reserved(device) / (1024.0 ** 2), 2)
        if device.type == "cuda" else 0.0
    )

    # Summarize 4D isotropic OS3 negative-curvature sweep
    os3_4d_summary: dict[str, Any] = {}
    for tau_target in tau_4d_grid:
        buf4 = os3_4d_series[tau_target]
        row = {k: _jackknife_and_madras_sokal_stats(v) for k, v in buf4.items()}
        d2_r1 = row["C_temp_d2_r1"]
        z_flip_r1 = d2_r1["mean"] / d2_r1["jk_err"] if d2_r1["jk_err"] > 1e-18 else 0.0
        os3_4d_summary[f"tau_{tau_target:.2f}"] = {
            "tau_4d": tau_target,
            "smear_radius_sqrt8tau": round(math.sqrt(8.0 * tau_target), 4),
            "E_mag_over_elec": round(row["E_mag_over_elec"]["mean"], 5),
            "E_mag_over_elec_err": round(row["E_mag_over_elec"]["jk_err"], 5),
            "C_temp_r0": row["C_temp_r0"]["mean"],
            "C_temp_r1": row["C_temp_r1"]["mean"],
            "C_temp_r2": row["C_temp_r2"]["mean"],
            "C_temp_r3": row["C_temp_r3"]["mean"],
            "C_spat_r1": row["C_spat_r1"]["mean"],
            "C_spat_r2": row["C_spat_r2"]["mean"],
            "C_temp_d2_r0": row["C_temp_d2_r0"]["mean"],
            "C_temp_d2_r0_err": row["C_temp_d2_r0"]["jk_err"],
            "C_temp_d2_r1": d2_r1["mean"],
            "C_temp_d2_r1_err": d2_r1["jk_err"],
            "C_temp_d2_r1_z_score": round(z_flip_r1, 2),
            "C_temp_d2_r1_strictly_negative": bool(d2_r1["mean"] < 0.0),
            "C_spat_d2_r1": row["C_spat_d2_r1"]["mean"],
            "C_spat_d2_r1_err": row["C_spat_d2_r1"]["jk_err"],
            "C_temp_d2_r2": row["C_temp_d2_r2"]["mean"],
            "C_temp_d2_r2_err": row["C_temp_d2_r2"]["jk_err"],
        }

    # Summarize tau_3d = 0.45 three-scale homothetic shear
    shear_loops: dict[str, Any] = {}
    for (rl, tl) in shear_pairs:
        sbuf = shear_series[(rl, tl)]
        d_jk = _jackknife_and_madras_sokal_stats(sbuf["D_mean"])
        g_jk = _jackknife_and_madras_sokal_stats(sbuf["D_mean"], transform=su3_heat_kernel_weyl_invert)
        v_jk = _jackknife_and_madras_sokal_stats(sbuf["D_var"])
        w3_jk = _jackknife_and_madras_sokal_stats(sbuf["W_3"])
        w8_jk = _jackknife_and_madras_sokal_stats(sbuf["W_8"])
        w10_jk = _jackknife_and_madras_sokal_stats(sbuf["W_10"])
        w27_jk = _jackknife_and_madras_sokal_stats(sbuf["W_27"])
        n_s = len(sbuf["W_8"])
        tot_w3, tot_w8, tot_w10 = sum(sbuf["W_3"]), sum(sbuf["W_8"]), sum(sbuf["W_10"])
        d10_jks = []
        kappa_jks = []
        for k in range(n_s):
            m3 = (tot_w3 - sbuf["W_3"][k]) / float(n_s - 1)
            m8 = (tot_w8 - sbuf["W_8"][k]) / float(n_s - 1)
            m10 = (tot_w10 - sbuf["W_10"][k]) / float(n_s - 1)
            d10_jks.append(m10 - m8 * m8)
            if m3 > 1e-12 and m8 > 1e-12:
                kappa_jks.append(math.log(m8) / math.log(m3))
        d10_full = w10_jk["mean"] - w8_jk["mean"] ** 2
        d10_bar = sum(d10_jks) / float(n_s)
        d10_err = math.sqrt(max(0.0, ((n_s - 1.0) / float(n_s)) * sum((v - d10_bar) ** 2 for v in d10_jks)))
        if w3_jk["mean"] > 1e-12 and w8_jk["mean"] > 1e-12 and len(kappa_jks) == n_s:
            kappa_full = math.log(w8_jk["mean"]) / math.log(w3_jk["mean"])
            k_bar = sum(kappa_jks) / float(n_s)
            kappa_err = math.sqrt(max(0.0, ((n_s - 1.0) / float(n_s)) * sum((v - k_bar) ** 2 for v in kappa_jks)))
        else:
            kappa_full, kappa_err = None, None
        shear_loops[f"{rl}x{tl}"] = {
            "R": rl, "T": tl, "perimeter": 2 * (rl + tl), "area": rl * tl,
            "D_mean": round(d_jk["mean"], 4), "D_jk_err": round(d_jk["jk_err"], 4),
            "below_15_ceiling": bool(d_jk["mean"] < 14.95),
            "D_var": round(v_jk["mean"], 4), "D_var_jk_err": round(v_jk["jk_err"], 4),
            "Gamma_eff": round(g_jk["mean"], 5), "Gamma_jk_err": round(g_jk["jk_err"], 5),
            "W_3": round(w3_jk["mean"], 6), "W_3_err": round(w3_jk["jk_err"], 6),
            "W_8": round(w8_jk["mean"], 6), "W_8_err": round(w8_jk["jk_err"], 6),
            "W_10": round(w10_jk["mean"], 6), "W_27": round(w27_jk["mean"], 6),
            "Delta_10_residual": round(d10_full, 6), "Delta_10_jk_err": round(d10_err, 6),
            "kappa_W8_over_W3": None if kappa_full is None else round(kappa_full, 4),
            "kappa_jk_err": None if kappa_err is None else round(kappa_err, 4),
        }

    homothetic_comparisons: dict[str, Any] = {}
    for name, p_sq, p_rect in [
        ("scale_0_3x3_vs_2x4", (3, 3), (2, 4)),
        ("scale_1_4x4_vs_2x6", (4, 4), (2, 6)),
        ("scale_1p5_6x6_vs_3x9", (6, 6), (3, 9)),
    ]:
        sq_d, re_d = shear_series[p_sq]["D_mean"], shear_series[p_rect]["D_mean"]
        sq_w3, re_w3 = shear_series[p_sq]["W_3"], shear_series[p_rect]["W_3"]
        n_s = len(sq_d)
        tot_sq, tot_re = sum(sq_d), sum(re_d)
        dg_full = su3_heat_kernel_weyl_invert(tot_sq / n_s) - su3_heat_kernel_weyl_invert(tot_re / n_s)
        dd_full = (tot_sq - tot_re) / n_s
        dg_jks = [
            su3_heat_kernel_weyl_invert((tot_sq - sq_d[k]) / (n_s - 1))
            - su3_heat_kernel_weyl_invert((tot_re - re_d[k]) / (n_s - 1))
            for k in range(n_s)
        ]
        dg_bar = sum(dg_jks) / n_s
        dg_err = math.sqrt(max(0.0, ((n_s - 1.0) / n_s) * sum((v - dg_bar) ** 2 for v in dg_jks)))

        tot_w3_sq, tot_w3_re = sum(sq_w3), sum(re_w3)
        dlw3_full = (
            (-math.log(tot_w3_sq / n_s)) - (-math.log(tot_w3_re / n_s))
            if (tot_w3_sq > 0 and tot_w3_re > 0) else None
        )
        homothetic_comparisons[name] = {
            "delta_area": (p_sq[0] * p_sq[1]) - (p_rect[0] * p_rect[1]),
            "delta_D": round(dd_full, 4),
            "delta_Gamma": round(dg_full, 5),
            "delta_Gamma_jk_err": round(dg_err, 5),
            "z_score_delta_Gamma": round(dg_full / dg_err, 2) if dg_err > 1e-12 else 0.0,
            "delta_neg_ln_W3": None if dlw3_full is None else round(dlw3_full, 5),
        }

    elapsed_s = round(time.perf_counter() - t0, 3)
    os3_flip_verified = bool(
        os3_4d_summary["tau_1.50"]["C_temp_d2_r1_strictly_negative"]
        or os3_4d_summary["tau_2.50"]["C_temp_d2_r1_strictly_negative"]
    )
    three_scale_monotone_verified = bool(
        shear_loops["6x6"]["below_15_ceiling"]
        and shear_loops["3x9"]["below_15_ceiling"]
        and homothetic_comparisons["scale_0_3x3_vs_2x4"]["delta_Gamma"]
        < homothetic_comparisons["scale_1_4x4_vs_2x6"]["delta_Gamma"]
        < homothetic_comparisons["scale_1p5_6x6_vs_3x9"]["delta_Gamma"]
    )
    vram_under_600_mb = bool(peak_alloc_mb < 600.0)

    payload = {
        "probe_id": "probe_559b_milestone_f9_track_b_addendum_gpu",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "vram_guardrail": {
            "peak_allocated_mb": peak_alloc_mb,
            "peak_reserved_mb": peak_reserved_mb,
            "peak_allocated_under_600mb": vram_under_600_mb,
        },
        "protocol": {
            "L": L, "beta": beta, "n_burnin_cycles": n_burnin_cycles,
            "n_cfg": n_cfg, "n_sep_cycles": n_sep_cycles,
            "n_or_per_hb": n_or_per_hb, "reunit_every": reunit_every,
            "max_unitarity_err": max_uerr,
            "plaquette": _jackknife_and_madras_sokal_stats(plaq_series),
            "polyakov_abs": _jackknife_and_madras_sokal_stats(poly_series),
        },
        "audit0_os3_4d_curvature_sweep": os3_4d_summary,
        "audit2_tau_3d_0p45_three_scale_shear": {
            "fixed_tau_3d": tau_3d_shear,
            "loops": shear_loops,
            "homothetic_shear_comparisons": homothetic_comparisons,
        },
        "track_b_verdict": {
            "os3_open_half_space_d2_r1_flip_verified": os3_flip_verified,
            "three_scale_monotone_weyl_shear_below_15_verified": three_scale_monotone_verified,
            "vram_under_600mb": vram_under_600_mb,
            "all_track_b_checks_pass": bool(
                os3_flip_verified and three_scale_monotone_verified and max_uerr < 1e-5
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

    out_path = REPO_ROOT / "reports" / "probe_559b_milestone_f9_track_b_addendum_gpu.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"[Probe 559B Track B] Device: {gpu_name} | Elapsed: {elapsed_s}s ({elapsed_s/60:.1f} min) | "
        f"PeakAlloc={peak_alloc_mb} MB | PeakRes={peak_reserved_mb} MB | max_uerr={max_uerr:.2e}"
    )
    for tk, tv in os3_4d_summary.items():
        print(
            f"  4D {tk}: E_mag/E_elec={tv['E_mag_over_elec']} | "
            f"C''(1)={tv['C_temp_d2_r1']:.3e} +/- {tv['C_temp_d2_r1_err']:.2e} (Z={tv['C_temp_d2_r1_z_score']})"
        )
    for nk, nv in homothetic_comparisons.items():
        print(
            f"  3D tau=0.45 {nk}: dD={nv['delta_D']} | dGamma={nv['delta_Gamma']} +/- {nv['delta_Gamma_jk_err']} "
            f"(Z={nv['z_score_delta_Gamma']}) | d(-ln W3)={nv['delta_neg_ln_W3']}"
        )
    print(f"[Probe 559B] Verdict: {payload['track_b_verdict']}")
    print(f"[Probe 559B] SHA-256: {payload['sha256_certificate']} -> {out_path}")


if __name__ == "__main__":
    main()
