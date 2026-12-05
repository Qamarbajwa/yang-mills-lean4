"""
Probe 482: Phase 17B (Quartet XIV, Part 2) — Complete 3-Sector Glueball Spin-Parity Triad
(0++ Core-Breathing, 2++ Quadrupole-Spiral, 0-+ Chiral Core-Twist), 1:2:3 Squared-Mass
Additivity Sum Rule & Parity-Odd Chiral Orthogonality across L in {8, 12} and
beta in {2.5, 5.6, 6.0, 6.4} on NVIDIA RTX A2000 GPU (float64).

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
    measure_phase17b_glueball_three_sector_0pp_2pp_0mp_chiral_mass_triad_4d,
)


def main() -> None:
    t0 = time.time()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"
    grid = [
        (8, 2.5),
        (8, 5.6),
        (8, 6.0),
        (12, 5.6),
        (12, 6.0),
        (12, 6.4),
    ]
    rows = []
    for idx, (L, beta) in enumerate(grid):
        res = measure_phase17b_glueball_three_sector_0pp_2pp_0mp_chiral_mass_triad_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=10,
            n_meas=10 if L == 8 else 6,
            seed=4820 + idx,
        )
        rows.append(res)
        to = res["three_sector_orthogonality"]
        gt = res["glueball_triad_spectrum"]
        fp = res["five_pillar_invariants"]
        print(
            f"L={L:2d} beta={beta:.1f} | M(0++,2++,0-+)="
            f"({gt['m_0pp']:.4f},{gt['m_2pp']:.4f},{gt['m_0mp']:.4f}) | "
            f"R2={gt['ratio_2pp_over_0pp']:.4f} R0m={gt['ratio_0mp_over_0pp']:.4f} | "
            f"w=({gt['w_0pp_share']:.3f},{gt['w_2pp_share']:.3f},{gt['w_0mp_share']:.3f}) | "
            f"gram={to['three_channel_gram_err']:.1e} par={to['parity_even_odd_cross_err']:.1e} | "
            f"kmin={fp['kappa_weyl_min']:.4f} rho={fp['rho_neck_cluster']:.4f} | PASS={res['phase17b_verified']}"
        )

    all_passed = all(r["phase17b_verified"] for r in rows)
    payload = {
        "probe_id": "Probe 482",
        "phase": "Phase 17B (Quartet XIV, Part 2)",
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
    assert all_passed, "Probe 482 failed one or more (L, beta) points!"


if __name__ == "__main__":
    main()
