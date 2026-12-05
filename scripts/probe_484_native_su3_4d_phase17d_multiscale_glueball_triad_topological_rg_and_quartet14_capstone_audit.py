"""
Probe 484: Phase 17D (Quartet XIV Grand Capstone) — Multi-Scale 2^4 Block-Spin
Renormalization of the 3-Sector Glueball Triad (0++ : 2++ : 0-+), 1:2:3 Squared-Mass
Simplex & Topological Chiral Susceptibility across L0 in {8, 16} (8^4 -> 4^4 and
16^4 -> 8^4 -> 4^4) on NVIDIA RTX A2000 GPU (float64).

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
    measure_phase17d_multiscale_glueball_triad_topological_rg_and_quartet14_capstone_4d,
)


def main() -> None:
    t0 = time.time()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"
    grid = [
        (8, 5.6),
        (8, 6.0),
        (16, 5.6),
        (16, 6.0),
        (16, 6.4),
    ]
    rows = []
    for idx, (L0, beta) in enumerate(grid):
        res = measure_phase17d_multiscale_glueball_triad_topological_rg_and_quartet14_capstone_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            alpha_block=0.35,
            n_therm=8,
            n_meas=14 if L0 == 8 else 4,
            seed=4840 + idx,
        )
        rows.append(res)
        r_seq = "->".join(f"{r['r_an']:.3f}" for r in res["rg_scale_rows"])
        rho_seq = "->".join(f"{r['rho_neck_cluster']:.4f}" for r in res["rg_scale_rows"])
        r2_seq = "->".join(f"{r['ratio_2pp_over_0pp']:.3f}" for r in res["rg_scale_rows"])
        r0m_seq = "->".join(f"{r['ratio_0mp_over_0pp']:.3f}" for r in res["rg_scale_rows"])
        kmin = min(r["kappa_weyl_min"] for r in res["rg_scale_rows"])
        berr = max(r["bianchi_leakage"] for r in res["rg_scale_rows"])
        print(
            f"L0={L0:2d} beta={beta:.1f} | R2: {r2_seq} | R0m: {r0m_seq} | "
            f"r_an: {r_seq} | rho: {rho_seq} | kmin={kmin:.4f} b_err={berr:.1e} | "
            f"PASS={res['phase17d_verified']}"
        )

    all_passed = all(r["phase17d_verified"] for r in rows)
    payload = {
        "probe_id": "Probe 484",
        "phase": "Phase 17D (Quartet XIV Grand Capstone)",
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
    assert all_passed, "Probe 484 failed one or more (L0, beta) points!"


if __name__ == "__main__":
    main()
