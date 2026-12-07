"""
scripts/probe_552_front_e1_six_vs_six_plus_two_coupled_box_contraction_audit.py

Front E.1 (Milestone F1 Companion): Side-by-Side RTX A2000 CUDA Audit of
6-Plaquette vs. 6+2 Positive Spatial Diagonal (eta = +0.15, dt = 0) vs.
6+2 Spatial Symanzik / Luscher-Weisz (eta = -1/12, dt = 0) in 4D SU(3).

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
    measure_front_e1_six_vs_six_plus_two_coupled_box_contraction_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    res = measure_front_e1_six_vs_six_plus_two_coupled_box_contraction_4d(
        box_sizes=(4, 6, 8),
        betas_contraction=(0.20, 0.50, 2.30, 5.70, 6.00),
        betas_crossover=(5.00, 5.50, 5.70, 6.00, 6.50),
        L_bulk=6,
        n_coupled_therm=2,
        n_coupled_meas=3,
        n_bulk_therm=3,
        n_bulk_meas=5,
        seed=5522026,
        device=device,
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    payload = {
        "probe_id": "probe_552_front_e1_six_vs_six_plus_two_coupled_box_contraction_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_transfer_gap": "STRICTLY OPEN",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
        "results": res,
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_552_front_e1_six_vs_six_plus_two_coupled_box_contraction_audit.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"[Probe 552] Device: {gpu_name} | Elapsed: {elapsed_s}s | front_e1_verified={res['front_e1_verified']}")
    print("[Probe 552] Machine-precision dt=0 / Staple-DeltaS / SU(3)-Gauge checks:")
    for b, chk in res["identity_checks"].items():
        print(f"  - {b:12s}: dt0_max={chk['temporal_extra_staple_max_abs']:.2e}, "
              f"dS_err={chk['staple_vs_global_delta_s_max_err']:.2e}, "
              f"gauge_err={chk['local_su3_gauge_inv_rel_err']:.2e}")
    print("[Probe 552] Minimal tested 2R_*(beta) where gamma_core_gauge_inv < 1/16 = 0.0625:")
    for b, row_map in res["minimal_2R_star_below_1_over_16"].items():
        print(f"  - {b:12s}: {row_map}")
    print(f"[Probe 552] Peak bulk crossover plaquette susceptibility chi_P on L={res['L_bulk']}^4:")
    for b, pk in res["peak_chi_plaquette_susceptibility"].items():
        print(f"  - {b:12s}: peak_chi_P = {pk:.6f}")
    print(f"[Probe 552] Saved SHA-256 signed report -> {out_path}")
    if not res["front_e1_verified"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
