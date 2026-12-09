"""
scripts/probe_559_milestone_f9_option_a_four_audit_gpu_suite.py

Milestone F9 (v1.55.0 | CUDA Tests #132-#134 | Probe 559 Option A):
Unified NVIDIA RTX A2000 GPU Audit covering all four Zero-Trust Referee Audits (#0, #1, #2, #3):
  - Option A Sampling Budget: 200 burn-in + 16 delete-1 jackknife configurations spaced by 25
    compound [1 HB + 4 Brown-Woch OR] cycles (575/600 cycles = ~3,000 sweeps) across 12^4, 16^4,
    and 20^4 at beta = 6.00 with Gram-Schmidt SU(3) re-unitarization every 10 cycles and float64
    trace/jackknife reductions.
  - Audit #2 (CUDA #132): Cancellation-free float64 W_HK(Gamma) Newton-Raphson inversion (< 1e-14)
    and beta = 0 Haar Dyson 2nd moment (280) / variance (55) check across 100,000 samples.
  - Audit #3 (Probe 558B / CUDA #134): Paired Cold vs. Hot 200-cycle burn-in hysteresis check on
    12^4, first-half vs. second-half stationarity on 16^4 & 20^4, and finite-volume Z-score table
    across R <= L/4 (plus diagnostic 12^4 R = 4) and c_0 in {0.25, 0.35, 0.50, 0.65}.
  - Audit #0 (Probe 559 / CUDA #132): 3D intra-slice flow OS1 action-density anisotropy on 16^4
    plus 4D isotropic flow negative curvature C''(r) < 0 inside r <= sqrt(8 tau).
  - Audit #2 (Probe 560 / CUDA #133): Fixed-tau_3D two-scale homothetic shear on 20^4
    ((3,3) vs (2,4), (4,4) vs (2,6), and wrap-free (6,6) vs (3,9) with T = 9 < L/2 = 10)
    measuring Delta_Gamma_shear growth, sign-safe Delta_10/Delta_27 residuals, Var(|Delta|^2) -> 55,
    and triality-1 Casimir ratio kappa = ln(W_8) / ln(W_3).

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
    measure_milestone_f9_option_a_four_audit_suite_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    res = measure_milestone_f9_option_a_four_audit_suite_4d(
        beta=6.00,
        n_burnin_cycles=200,
        n_cfg=16,
        n_sep_cycles=25,
        n_or_per_hb=4,
        reunit_every=1,
        apertures=(0.25, 0.35, 0.50, 0.65),
        fixed_tau_3d_shear=0.14,
        tau_4d_os3_check=0.50,
        rk3_max_dt=0.03,
        L_small=12,
        L_mid=16,
        L_large=20,
        n_haar_samples=100000,
        seed=5592026,
        device=device,
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    payload = {
        "probe_id": "probe_559_milestone_f9_option_a_four_audit_gpu_suite",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "SUN3UntruncatedCrossoverBochnerTier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_gap": "STRICTLY OPEN (Option A 12^4/16^4/20^4 jackknife collapse & homothetic shear logged; uniform L->infty crossover transfer gap remains strictly open)",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
        "results": res,
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_559_milestone_f9_option_a_four_audit_gpu_suite.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    hk = res["audit2_heat_kernel_inversion_and_haar_280"]
    hyst = res["audit3_hysteresis_cold_vs_hot_small"]
    print(
        f"[Probe 559 Option A] Device: {gpu_name} | Elapsed: {elapsed_s}s ({elapsed_s/60:.1f} min) | "
        f"F9_ALL={res['milestone_f9_verified']} | max_uerr={res['max_unitarity_err_all_lattices']:.2e}"
    )
    print(
        f"[Probe 559] Audit #2 HK/Haar: max_inv_err={hk['max_inversion_roundtrip_err']:.2e} | "
        f"E[D]={hk['haar_mean_D']:.4f} (15) | E[D^2]={hk['haar_second_moment_D2']:.4f} (280) | "
        f"Var={hk['haar_var_D']:.4f} (55)"
    )
    print(
        f"[Probe 559] Audit #3 12^4 Hysteresis (200 cyc): cold_P={hyst['cold_plaquette']} vs hot_P={hyst['hot_plaquette']} | "
        f"cold_|Poly|={hyst['cold_polyakov_abs']} vs hot_|Poly|={hyst['hot_polyakov_abs']} | "
        f"D(R=4,c=0.35): cold={hyst['cold_flowed_D_c035']} vs hot={hyst['hot_flowed_D_c035']}"
    )
    print(f"[Probe 559] SHA-256: {payload['sha256_certificate']} -> {out_path}")


if __name__ == "__main__":
    main()
