"""
scripts/probe_554_milestone_f4_asymptotic_freedom_box_rg_and_cross_volume_audit.py

Milestone F4 (Front C.3 + End-to-End F1->F2->F3->F4 Synthesis): RTX A2000 GPU Audit of
2-Loop Asymptotic-Freedom Growing Box Scale 2R_*(beta), Unconditional F2 Strong-Coupling Base
Anchor (beta = 0.04 < 1/18), and Cross-Volume Periodic-Torus Spatial-Slice OS Transfer Stability
across L in {6, 12} (16x 4D volume scaling up to 12^4 = 20,736 sites = 82,944 SU(3) links) on Branch 2 ("6plus2_diag").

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
    measure_milestone_f4_dyadic_box_rg_scaling_and_transfer_gap_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    res = measure_milestone_f4_dyadic_box_rg_scaling_and_transfer_gap_4d(
        box_sizes=(4, 6, 8),
        betas_af=(0.04, 5.70, 6.00, 6.28, 6.50, 6.80),
        cross_volumes=(6, 12),
        betas_cross_vol=(0.04, 5.70, 6.28),
        branch="6plus2_diag",
        n_therm_crn=24,
        n_meas_crn=64,
        n_skip_crn=4,
        n_blocks=16,
        n_therm_vol=12,
        n_meas_vol=24,
        seed=5542026,
        device=device,
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    payload = {
        "probe_id": "probe_554_milestone_f4_asymptotic_freedom_box_rg_and_cross_volume_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "SUN3UntruncatedCrossoverBochnerTier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_transfer_gap": "STRICTLY OPEN (isolated to single uniform box-2^k*2R_0 Zegarlinski supremum < 1/16)",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
        "results": res,
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = (
        REPO_ROOT
        / "reports"
        / "probe_554_milestone_f4_asymptotic_freedom_box_rg_and_cross_volume_audit.json"
    )
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"[Probe 554] Device: {gpu_name} | Elapsed: {elapsed_s}s | "
        f"milestone_f4_verified={res['milestone_f4_verified']}"
    )
    print(
        f"[Probe 554] Gauge & Freeze Residuals: "
        f"max_tree_edge_frob_err={res['max_tree_edge_frob_err']:.2e}, "
        f"max_bdry_vertex_g_err={res['max_bdry_vertex_g_err']:.2e}, "
        f"max_bdry_link_freeze_err={res['max_bdry_link_freeze_err']:.2e}, "
        f"max_plaq_gauge_inv_err={res['max_plaq_gauge_inv_err']:.2e}"
    )
    print("[Probe 554] Milestone F2 -> F4 Strong-Coupling Base Anchor (beta < 1/18):")
    for anc in res["f2_strong_coupling_anchor_checks"]:
        print(
            f"  beta={anc['beta_sc']:.2f}: 16*tanh(beta)={anc['analytic_16_tanh_beta']:.6f} < 8/9={anc['ceiling_8_over_9']:.6f} | "
            f"empirical 16*gamma_rms={anc['empirical_16_gamma_rms']:.6f} | ok={anc['analytic_f2_anchor_holds']}"
        )
    print("[Probe 554] Asymptotic-Freedom Scaling Ladder & Zegarlinski Mass Floor:")
    for r in res["af_scaling_rows"]:
        print(
            f"  beta={r['beta']:4.2f} | 2R_*={r['minimal_2R_star']} (eval 2R={r['evaluated_box_2R']}) | "
            f"16*gamma={r['zegarlinski_16_gamma_rms']:.6f} (pass={r['passes_1_over_16']}) | "
            f"m_zeg_lat={r['m_zeg_lat_floor']:.6f} | m/Lambda_2L={r['m_zeg_over_lambda_2loop']:.2f} | "
            f"a/r0={r['a_over_r0_necco_sommer']} | r0*m_zeg={r['r0_times_m_zeg_floor']}"
        )
    print(
        f"[Probe 554] Cross-Volume Periodic-Torus Stability (L in {res['cross_volumes']}): "
        f"max_plaq_drift={res['max_cross_volume_plaquette_drift']:.6f}, "
        f"os_cs_ok={res['os_slice_cauchy_schwarz_verified']}"
    )
    for b_key, v_rows in res["cross_volume_rows"].items():
        for vr in v_rows:
            print(
                f"  beta={b_key} L={vr['L']:2d} ({vr['n_links']:5d} links): "
                f"<P>={vr['mean_plaquette']:.6f}+-{vr['mean_plaquette_se']:.6f} | "
                f"C(0)={vr['c0_slice_var']:.3e}, C(1)={vr['c1_slice_cov']:.3e}, C(2)={vr['c2_slice_cov']:.3e} "
                f"(CS_ok={vr['os_cauchy_schwarz_ok']})"
            )
    print(f"[Probe 554] SHA-256: {payload['sha256_certificate']}")
    print(f"[Probe 554] Saved report -> {out_path}")
    if not res["milestone_f4_verified"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
