"""
Probe 486: Phase 18A (Quartet XV Kickoff) — Analytic Dobrushin-Peierls Two-Chart Crossover
Contraction Factor eta_cross(L, beta) < 0.45, 4^k-Area-Normalized Cluster Seam Bound &
Uniform Spectral Gap Floor Delta_cross = 1 - eta_cross > 0.55 across L in {8, 12, 16}
and beta in {5.6, 6.0, 6.4} on NVIDIA RTX A2000 GPU (float64).

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
import time

import torch

from ymmg.su3_lattice_4d import (
    measure_phase18a_analytic_dobrushin_peierls_crossover_contraction_and_gap_floor_4d,
)


def main() -> None:
    t0 = time.time()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"
    grid = [
        (8, 5.6),
        (8, 6.0),
        (12, 5.6),
        (12, 6.0),
        (16, 6.0),
        (16, 6.4),
    ]
    rows = []
    for idx, (L, beta) in enumerate(grid):
        res = measure_phase18a_analytic_dobrushin_peierls_crossover_contraction_and_gap_floor_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            gamma_seam=0.25,
            alpha_block=0.35,
            n_therm=8,
            seed=4860 + idx,
        )
        rows.append(res)
        k0, k1 = res["scale_k0"], res["scale_k1_coarse"]
        print(
            f"L={L:2d} beta={beta:.1f} | r_an: {k0['r_an']:.3f}->{k1['r_an']:.3f} | "
            f"eta_cross: {k0['eta_cross']:.4f}->{k1['eta_cross']:.4f} | "
            f"Delta_cross: {k0['delta_cross_an']:.4f}->{k1['delta_cross_an']:.4f} | "
            f"kmin={min(k0['kappa_weyl_min'], k1['kappa_weyl_min']):.4f} "
            f"b_err={max(k0['bianchi_leakage'], k1['bianchi_leakage']):.1e} | "
            f"PASS={res['phase18a_verified']}"
        )

    all_passed = all(r["phase18a_verified"] for r in rows)
    payload = {
        "probe_id": "Probe 486",
        "phase": "Phase 18A (Quartet XV Kickoff)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "device": device_name,
        "elapsed_seconds": round(time.time() - t0, 3),
        "all_passed": all_passed,
        "tier2_clay_horizon_lock": {
            "clay_continuum_mass_gap_proved": False,
            "hypothesis_4_1_frechet_haar_equivalence_proved": False,
            "open_horizon_status": "OPEN_AND_UNSOLVED",
        },
        "results": rows,
    }
    out_path = Path(__file__).with_suffix(".json")
    raw = json.dumps(payload, indent=2)
    out_path.write_text(raw + "\n", encoding="utf-8")
    sha = hashlib.sha256((raw + "\n").encode("utf-8")).hexdigest()
    print(f"ALL_PASSED={all_passed} | elapsed={payload['elapsed_seconds']}s | SHA256={sha}")
    assert all_passed, "Probe 486 failed one or more (L, beta) points!"


if __name__ == "__main__":
    main()
