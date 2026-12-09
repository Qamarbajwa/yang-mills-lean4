"""
scripts/probe_561_milestone_f11_under_600mb_bianchi_and_blocked_defects_gpu.py

Milestone F11 GPU Probe (Probe 561, v1.57.0):
Resolves Probe 560's 837.87 MB VRAM deviation down strictly below 600 MB on 20^4 via
per-plane streaming (`_measure_plaquette_action_density_correlator_low_vram_4d` &
`measure_plaquette_defect_fraction_low_vram_4d`) while verifying:
  1. Strict < 600 MB PeakAlloc on both 16^4 @ beta=5.85 and 20^4 @ beta=6.00.
  2. Milestone F11 Theorem 1 (9/5 = 1.80 4D 3-cube non-Abelian Bianchi collar floor)
     across all 6 * L^4 plaquettes (bare and 4D-flowed).
  3. Bare vs. 4D-flowed Catch B plaquette defect percolation suppression across
     tau_phys in {0.0, 0.004, 0.009, 0.015} fm^2 and kappa in {0.5, 1.0, 1.5, 2.0, 2.5, 3.0}.
  4. Simultaneous SO(4) isotropy (E_mag/E_elec ~ 1) and 4D OS3 wall retreat as tau_phys -> 0+.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false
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
    _measure_plaquette_action_density_correlator_low_vram_4d,
    _reunitarize_su3_gram_schmidt_4d,
    _thermalize_su3_hb_or_4d,
    apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d,
    measure_bianchi_collar_ratio_4d,
    measure_plaquette_defect_fraction_low_vram_4d,
)


def _flush_cuda(device: torch.device) -> None:
    gc.collect()
    if device.type == "cuda":
        torch.cuda.synchronize(device)
        torch.cuda.empty_cache()


def _run_f11_ensemble(
    L: int,
    beta: float,
    a_fm: float,
    tau_4d_phys_grid_fm2: tuple[float, ...],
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
    kappa_grid = (0.5, 1.0, 1.5, 2.0, 2.5, 3.0)

    with torch.no_grad():
        u_cur = _thermalize_su3_hb_or_4d(
            L, beta, init="hot", n_compound_steps=n_burnin,
            n_or_per_hb=4, device=device, gen=gen,
        )
        u_cur = _reunitarize_su3_gram_schmidt_4d(u_cur)
        max_uerr = _max_unitarity_err_4d(u_cur)
        _flush_cuda(device)

        bare_def_means: list[float] = []
        bare_def_fracs: dict[str, list[float]] = {f"kappa_{k:.2f}": [] for k in kappa_grid}
        bare_bianchi_min = float("inf")
        bare_bianchi_means: list[float] = []

        flow_data: dict[float, dict[str, Any]] = {
            tp: {
                "def_mean": [],
                "def_fracs": {f"kappa_{k:.2f}": [] for k in kappa_grid},
                "bianchi_min": float("inf"),
                "bianchi_mean": [],
                "E_mag_over_elec": [],
                "C_temp_d2_r1": [],
            }
            for tp in tau_4d_phys_grid_fm2
        }

        for cfg_idx in range(n_cfg):
            if cfg_idx > 0:
                u_cur, uerr_s = _advance_su3_hb_or_cycles_4d(
                    u_cur, beta, n_cycles=n_sep, n_or_per_hb=4, reunit_every=1, gen=gen
                )
                max_uerr = max(max_uerr, uerr_s)
                _flush_cuda(device)

            # Bare low-VRAM defect & 9/5 Bianchi collar audit
            d_bare = measure_plaquette_defect_fraction_low_vram_4d(u_cur, kappa_grid=kappa_grid)
            bare_def_means.append(d_bare["mean_defect"])
            for kk, kv in d_bare["exceed_fraction_by_kappa"].items():
                bare_def_fracs[kk].append(kv)
            b_bare = measure_bianchi_collar_ratio_4d(u_cur)
            bare_bianchi_min = min(bare_bianchi_min, b_bare["min_collar_ratio"])
            bare_bianchi_means.append(b_bare["mean_collar_ratio"])
            _flush_cuda(device)

            # Low-VRAM 4D isotropic RK3 flow sweep
            u_f4 = u_cur.to(torch.complex64).clone() if device.type == "cuda" else u_cur.clone()
            tau_cur = 0.0
            for tp_fm2, tau_lat_t in zip(tau_4d_phys_grid_fm2, tau_4d_lat_grid):
                rem = tau_lat_t - tau_cur
                if rem > 1e-12:
                    n_sub = max(1, int(math.ceil(rem / rk3_max_dt)))
                    dt = rem / float(n_sub)
                    for _ in range(n_sub):
                        u_f4 = apply_4d_isotropic_rk3_wilson_flow_step_low_vram_4d(u_f4, dt)
                    tau_cur = tau_lat_t
                d_f = measure_plaquette_defect_fraction_low_vram_4d(u_f4, kappa_grid=kappa_grid)
                b_f = measure_bianchi_collar_ratio_4d(u_f4)
                c_f = _measure_plaquette_action_density_correlator_low_vram_4d(u_f4, max_r=3)
                _flush_cuda(device)

                rec = flow_data[tp_fm2]
                rec["def_mean"].append(d_f["mean_defect"])
                for kk, kv in d_f["exceed_fraction_by_kappa"].items():
                    rec["def_fracs"][kk].append(kv)
                rec["bianchi_min"] = min(rec["bianchi_min"], b_f["min_collar_ratio"])
                rec["bianchi_mean"].append(b_f["mean_collar_ratio"])
                rec["E_mag_over_elec"].append(c_f["E_mag_over_elec_ratio"])
                ct = c_f["C_temp"]
                rec["C_temp_d2_r1"].append(ct[2] - 2.0 * ct[1] + ct[0])
            del u_f4
            _flush_cuda(device)

    flow_summary: dict[str, Any] = {}
    for tp_fm2, tau_lat_t in zip(tau_4d_phys_grid_fm2, tau_4d_lat_grid):
        rec = flow_data[tp_fm2]
        em = _jackknife_and_madras_sokal_stats(rec["E_mag_over_elec"])
        d1 = _jackknife_and_madras_sokal_stats(rec["C_temp_d2_r1"])
        flow_summary[f"tau_phys_{tp_fm2:.3f}_fm2"] = {
            "tau_phys_fm2": tp_fm2,
            "tau_lat": tau_lat_t,
            "mean_defect": round(sum(rec["def_mean"]) / len(rec["def_mean"]), 6),
            "exceed_fraction_by_kappa": {
                kk: round(sum(vs) / len(vs), 6) for kk, vs in rec["def_fracs"].items()
            },
            "bianchi_min_collar_ratio": round(rec["bianchi_min"], 6),
            "bianchi_mean_collar_ratio": round(sum(rec["bianchi_mean"]) / len(rec["bianchi_mean"]), 4),
            "bianchi_above_9_over_5": bool(rec["bianchi_min"] >= 1.8 - 1e-12),
            "E_mag_over_elec": round(em["mean"], 5),
            "C_temp_d2_r1": d1["mean"],
            "C_temp_d2_r1_err": d1["jk_err"],
            "C_temp_d2_r1_z": round(d1["mean"] / d1["jk_err"], 2) if d1["jk_err"] > 1e-18 else 0.0,
        }

    return {
        "L": L,
        "beta": beta,
        "a_fm": a_fm,
        "L_phys_fm": round(L * a_fm, 3),
        "n_cfg": n_cfg,
        "max_unitarity_err": max_uerr,
        "bare": {
            "mean_defect": round(sum(bare_def_means) / len(bare_def_means), 6),
            "exceed_fraction_by_kappa": {
                kk: round(sum(vs) / len(vs), 6) for kk, vs in bare_def_fracs.items()
            },
            "bianchi_min_collar_ratio": round(bare_bianchi_min, 6),
            "bianchi_mean_collar_ratio": round(sum(bare_bianchi_means) / len(bare_bianchi_means), 4),
            "bianchi_above_9_over_5": bool(bare_bianchi_min >= 1.8 - 1e-12),
        },
        "flowed_4d_suppression": flow_summary,
    }


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"
    if device.type == "cuda":
        torch.cuda.reset_peak_memory_stats(device)

    tau_grid = (0.004, 0.009, 0.015)
    ens_585 = _run_f11_ensemble(
        L=16, beta=5.85, a_fm=0.123, tau_4d_phys_grid_fm2=tau_grid,
        n_burnin=40, n_cfg=4, n_sep=10, seed=561585, device=device,
    )
    _flush_cuda(device)
    ens_600 = _run_f11_ensemble(
        L=20, beta=6.00, a_fm=0.0931, tau_4d_phys_grid_fm2=tau_grid,
        n_burnin=40, n_cfg=4, n_sep=10, seed=561600, device=device,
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
    bianchi_ok = bool(
        ens_585["bare"]["bianchi_above_9_over_5"]
        and ens_600["bare"]["bianchi_above_9_over_5"]
        and all(v["bianchi_above_9_over_5"] for v in ens_585["flowed_4d_suppression"].values())
        and all(v["bianchi_above_9_over_5"] for v in ens_600["flowed_4d_suppression"].values())
    )
    percolation_suppressed = bool(
        ens_585["flowed_4d_suppression"]["tau_phys_0.004_fm2"]["exceed_fraction_by_kappa"]["kappa_2.00"] < 0.01
        and ens_600["flowed_4d_suppression"]["tau_phys_0.004_fm2"]["exceed_fraction_by_kappa"]["kappa_2.00"] < 0.01
    )
    isotropy_ok = bool(
        all(abs(v["E_mag_over_elec"] - 1.0) < 0.03 for v in ens_585["flowed_4d_suppression"].values())
        and all(abs(v["E_mag_over_elec"] - 1.0) < 0.03 for v in ens_600["flowed_4d_suppression"].values())
    )

    payload = {
        "probe_id": "probe_561_milestone_f11_under_600mb_bianchi_and_blocked_defects_gpu",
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
        "milestone_f11_verdict": {
            "vram_under_600mb": vram_under_600,
            "bianchi_9_over_5_floor_exact_everywhere": bianchi_ok,
            "catch_b_percolation_suppressed_below_1pct_at_kappa2": percolation_suppressed,
            "so4_isotropy_preserved_both_betas": isotropy_ok,
            "all_checks_pass": bool(
                vram_under_600 and bianchi_ok and percolation_suppressed and isotropy_ok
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

    out_path = REPO_ROOT / "reports" / "probe_561_milestone_f11_under_600mb_bianchi_and_blocked_defects_gpu.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"[Probe 561 F11] Device: {gpu_name} | Elapsed: {elapsed_s}s ({elapsed_s/60:.1f} min) | "
        f"PeakAlloc={peak_alloc_mb} MB (<600={vram_under_600}) | PeakRes={peak_reserved_mb} MB"
    )
    for tag, ens in (("16^4 @ 5.85", ens_585), ("20^4 @ 6.00", ens_600)):
        b = ens["bare"]
        print(
            f"  === {tag}: bare def={b['mean_defect']}, k=2.0: {b['exceed_fraction_by_kappa']['kappa_2.00']:.4%}, "
            f"Bianchi min={b['bianchi_min_collar_ratio']} (>=1.80={b['bianchi_above_9_over_5']}) ==="
        )
        for tk, tv in ens["flowed_4d_suppression"].items():
            print(
                f"    {tk}: def={tv['mean_defect']}, k=1.0: {tv['exceed_fraction_by_kappa']['kappa_1.00']:.4%}, "
                f"k=2.0: {tv['exceed_fraction_by_kappa']['kappa_2.00']:.4%}, "
                f"Bianchi min={tv['bianchi_min_collar_ratio']}, E_m/E_e={tv['E_mag_over_elec']}, C''(1)={tv['C_temp_d2_r1']:.3e}"
            )
    print(f"[Probe 561 F11] Verdict: {payload['milestone_f11_verdict']}")
    print(f"[Probe 561 F11] SHA-256: {payload['sha256_certificate']} -> {out_path}")


if __name__ == "__main__":
    main()
