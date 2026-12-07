"""
scripts/probe_553_milestone_f3_tree_gauge_debiased_zegarlinski_contraction_audit.py

Milestone F3 (Front C.2 + Front E.1b): RTX A2000 GPU Audit of Vectorized 12-Shell BFS
Spanning-Tree Interior Gauge Fixing, Macro-Block U-Statistic De-Biased CRN Core Contraction
on Branch 2 ("6plus2_diag", eta = +0.15, dt = 0) across 10 Couplings and 2R in {4, 6, 8}
(N_meas = 64, n_skip = 4), and E-GROUP-GEN Representation-Indexed Dual-Coxeter Scaling.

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
    measure_milestone_f3_tree_gauge_debiased_zegarlinski_contraction_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    res = measure_milestone_f3_tree_gauge_debiased_zegarlinski_contraction_4d(
        box_sizes=(4, 6, 8),
        betas=(0.05, 0.20, 0.50, 1.00, 2.30, 4.00, 5.00, 5.70, 6.00, 6.50),
        branch="6plus2_diag",
        n_therm=24,
        n_meas=64,
        n_skip=4,
        n_blocks=16,
        seed=5532026,
        device=device,
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    payload = {
        "probe_id": "probe_553_milestone_f3_tree_gauge_debiased_zegarlinski_contraction_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "SUN3UntruncatedCrossoverBochnerTier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_transfer_gap": "STRICTLY OPEN",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
        "results": res,
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = (
        REPO_ROOT
        / "reports"
        / "probe_553_milestone_f3_tree_gauge_debiased_zegarlinski_contraction_audit.json"
    )
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"[Probe 553] Device: {gpu_name} | Elapsed: {elapsed_s}s | "
        f"milestone_f3_verified={res['milestone_f3_verified']}"
    )
    print(
        f"[Probe 553] Gauge & Freeze Residuals: "
        f"max_tree_edge_frob_err={res['max_tree_edge_frob_err']:.2e}, "
        f"max_bdry_vertex_g_err={res['max_bdry_vertex_g_err']:.2e}, "
        f"max_bdry_link_freeze_err={res['max_bdry_link_freeze_err']:.2e}, "
        f"max_plaq_gauge_inv_err={res['max_plaq_gauge_inv_err']:.2e}"
    )
    print("[Probe 553] Minimal tested 2R_*(beta) where 16 * gamma_core_plaq_debiased_rms < 1:")
    print(f"  {res['minimal_2R_star_below_1_over_16']}")
    for box_key, rows in res["rows_by_box"].items():
        print(f"[Probe 553] {box_key}:")
        for r in rows:
            print(
                f"  beta={r['beta']:4.2f} | "
                f"gamma_plaq_rms={r['gamma_core_plaq_debiased_rms']:.6f} "
                f"(+-{r['gamma_core_plaq_debiased_rms_jk_se']:.6f}, "
                f"raw_biased={r['gamma_core_plaq_raw_biased_rms']:.6f}, "
                f"sup={r['gamma_core_plaq_debiased_sup']:.6f}) | "
                f"gamma_chord_rms={r['gamma_core_tree_chord_debiased_rms']:.6f} "
                f"(unfixed={r['gamma_core_unfixed_raw_link_rms']:.6f}) | "
                f"16*gamma={r['zegarlinski_16_gamma_rms']:.6f} "
                f"pass={r['zegarlinski_rms_passes_1_over_16']}"
            )
    print("[Probe 553] E-GROUP-GEN 1-step dyadic block-spin drift table:")
    for gr in res["e_group_gen_dyadic_beta_drift_table"]:
        print(
            f"  {gr['group']:5s} (h^v={gr['dual_coxeter_h_vee']:2d}, {gr['rep']:14s}): "
            f"d(1/g^2)={gr['delta_inv_g2_dyadic_1loop']:+.6f}, "
            f"d(beta_rho)={gr['delta_beta_rep_dyadic_1loop']:+.6f}"
        )
    print(f"[Probe 553] SHA-256: {payload['sha256_certificate']}")
    print(f"[Probe 553] Saved report -> {out_path}")
    if not res["milestone_f3_verified"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
