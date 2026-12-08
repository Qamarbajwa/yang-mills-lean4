"""
scripts/probe_558_milestone_f8_os3_exclusion_periodic_echo_and_quarter_box_collapse_audit.py

Milestone F8 (v1.54.0 | 1,000 Total Tier A Landmark | CUDA Test #131): NVIDIA RTX A2000 GPU Audit of:
  1. Classical hard-core gas & 1D Ising antiferromagnet OS3 transfer negativity (det(T) < 0,
     lambda_- < 0) contrasted against positive Hermitian SU(3) Wilson transfer kernel K_6 > 0.
  2. Same-beta finite-volume periodic back-wall echo isolation at beta = 6.00:
     12^4 (1.12 fm) vs. 16^4 (1.49 fm) after 160 sweeps (32 x [1 HB + 4 Brown-Woch OR]),
     contrasting echo-free quarter-box loops (R/L <= 1/4, analytical echo < 1e-12) against
     wrap-around R = L/2 loops (analytical echo == 1.0).
  3. Strict quarter-box (R/L <= 1/4) continuum collapse at two apertures (c1 = 0.50, c2 = 0.65)
     across 12^4 @ 5.70 (R <= 3), 16^4 @ 6.00 (R <= 4), and 16^4 @ 6.28 (R <= 4).
  4. Complete 7-group Frobenius-Schur Dobrushin ladder (SU(2), SU(3), G_2, F_4, E_6, E_7, E_8),
     Kostant-Coxeter heat-bath ratios, and large-N logarithmic ceiling vs. 't Hooft O(N^2) scaling.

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
    measure_milestone_f8_os3_exclusion_periodic_echo_and_quarter_box_collapse_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    res = measure_milestone_f8_os3_exclusion_periodic_echo_and_quarter_box_collapse_4d(
        c1_aperture=0.50,
        c2_aperture=0.65,
        diffusion_kappa_3d=6.0,
        rk3_max_dt=0.03,
        n_compound_steps=32,
        n_or_per_hb=4,
        max_loops_per_r=24000,
        L_echo_small=12,
        L_echo_large=16,
        L_ir_570=12,
        L_uv_628=16,
        seed=5582026,
        device=device,
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    payload = {
        "probe_id": "probe_558_milestone_f8_os3_exclusion_periodic_echo_and_quarter_box_collapse_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "SUN3UntruncatedCrossoverBochnerTier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_transfer_gap": "STRICTLY OPEN (quarter-box R/L <= 1/4 dual-aperture continuum collapse & same-beta echo isolation verified; uniform L->infty crossover transfer gap remains strictly open)",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
        "results": res,
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = (
        REPO_ROOT
        / "reports"
        / "probe_558_milestone_f8_os3_exclusion_periodic_echo_and_quarter_box_collapse_audit.json"
    )
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    os3 = res["os3_transfer_exclusion_audit"]
    echo = res["same_beta_600_finite_volume_echo_isolation"]
    print(
        f"[Probe 558] Device: {gpu_name} | Elapsed: {elapsed_s}s | "
        f"Therm: {res['total_therm_sweeps']} sweeps ({res['protocol']}) | F8_ALL={res['milestone_f8_verified']}"
    )
    print(
        f"[Probe 558] OS3 Exclusion Audit: Hard-Core z=1 lambda_-={os3['hard_core_gas_rows'][1]['lambda_minus']:.6f} (<0) | "
        f"AF J=1 lambda_-={os3['ising_antiferromagnet_rows'][2]['lambda_minus']:.6f} (<0) | "
        f"SU(3) Wilson K_6 in [{os3['wilson_su3_kernel_min_entry']:.4f}, {os3['wilson_su3_kernel_max_entry']:.4f}], "
        f"min_eig={os3['wilson_su3_kernel_min_eig']:.6f}"
    )
    print(
        f"[Probe 558] Same-beta=6.00 Echo Isolation: 12^4 ({echo['L_small_phys_fm']}fm, <P>={echo['plaq_small']:.5f}) vs "
        f"16^4 ({echo['L_large_phys_fm']}fm, <P>={echo['plaq_large']:.5f}):"
    )
    for r in echo["rows"]:
        tag = "QUARTER-BOX (<1e-12)" if r["quarter_box_both"] else ("HALF-BOX ECHO=1.0" if r["is_half_box_wraparound_small"] else "INTERMEDIATE")
        print(
            f"  R={r['R']} ({r['R_phys_fm']:.3f}fm | {tag:20s}) | "
            f"c1=0.50: 12^4={r['c1_small_W15']:5.2f} vs 16^4={r['c1_large_W15']:5.2f} (|d|={r['c1_abs_diff']:.2f}) | "
            f"c2=0.65: 12^4={r['c2_small_W15']:5.2f} vs 16^4={r['c2_large_W15']:5.2f} (|d|={r['c2_abs_diff']:.2f}, echo12={r['c2_echo_ratio_small']:.2e})"
        )
    for label, qb in (("c1=0.50", res["quarter_box_continuum_collapse_c1"]), ("c2=0.65", res["quarter_box_continuum_collapse_c2"])):
        print(
            f"[Probe 558] Strict Quarter-Box (R/L <= 1/4) Collapse [{label}]: "
            f"max_echo={qb['max_analytic_echo']:.2e} | R_phys^*={qb['extracted_R_phys_star_fm']} fm"
        )
        for bn in ("band_018_fm", "band_036_fm"):
            b = qb[bn]
            if b.get("count", 0) > 0:
                pts_s = ", ".join(f"b={p['beta']:.2f}(L={p['L']},R={p['R']},{p['R_phys_fm']:.3f}fm):{p['W15']:.2f}" for p in b["points"])
                print(f"  [{bn}] spread={b['spread']:.2f}, mean={b['mean']:.2f} | {pts_s}")
    print("[Probe 558] Complete 7-Group Frobenius-Schur & Kostant-Coxeter Ladder (9*sqrt(2*(1+|iota|))*beta*exp(3*beta) < d):")
    for row in res["complete_seven_group_frobenius_schur_ladder"]:
        print(
            f"  {row['group']:6s} (d={row['dim_rep']:3d}, iota={row['frobenius_schur_iota']:+d}, h={row['coxeter_h']:2d}, h^v={row['dual_coxeter_h_vee']:2d}) | "
            f"Var=1/{row['var_haar_exact_inv']:<5d} | wit={row['lean_certified_beta_witness']:.2f} < root={row['dobrushin_beta_root_exact']:.6f}"
        )
    print("[Probe 558] Large-N Single-Link Dobrushin Ceiling vs 't Hooft O(N^2):")
    for row in res["large_n_logarithmic_vs_thooft_scaling"]:
        print(
            f"  N={row['N']:4d} | beta_Dobr={row['beta_dobr_exact']:.6f} < (1/3)lnN={row['one_third_ln_N_ceiling']:.6f} | "
            f"((1/3)lnN)/N^2={row['ratio_to_thooft_N2']:.8f}"
        )
    print(f"[Probe 558] SHA-256: {payload['sha256_certificate']}")


if __name__ == "__main__":
    main()
