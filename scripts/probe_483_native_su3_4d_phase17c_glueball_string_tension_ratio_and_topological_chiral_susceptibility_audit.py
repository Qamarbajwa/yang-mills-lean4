"""
Probe 483: Phase 17C (Quartet XIV, Part 3) — Glueball-to-String-Tension Universal Confinement
Proportion M(J^{PC})/sqrt(sigma), Counter-Moving Core Topological Chiral Susceptibility
chi_top > 0 & Pseudoscalar Mass-Splitting Bridge across L in {8, 12} and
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
    measure_phase17c_glueball_string_tension_ratio_and_topological_chiral_susceptibility_4d,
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
        res = measure_phase17c_glueball_string_tension_ratio_and_topological_chiral_susceptibility_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=10,
            n_meas=10 if L == 8 else 6,
            seed=4830 + idx,
        )
        rows.append(res)
        tc = res["topological_chiral_susceptibility"]
        gs = res["glueball_to_string_tension_triad"]
        fp = res["five_pillar_invariants"]
        print(
            f"L={L:2d} beta={beta:.1f} | M/sqrt(sig)=({gs['m0_over_sqrt_sigma']:.3f},"
            f"{gs['m2_over_sqrt_sigma']:.3f},{gs['m0m_over_sqrt_sigma']:.3f}) | "
            f"dM2_ch/M0^2={gs['chiral_split_over_m0_sq']:.3f} | "
            f"chi_top={tc['chi_top_global']:.5f} core/disk={tc['core_to_disk_chiral_susceptibility_ratio']:.2f} "
            f"opp={tc['opposite_chiral_hemispheres']} | kmin={fp['kappa_weyl_min']:.4f} "
            f"rho={fp['rho_neck_cluster']:.4f} | PASS={res['phase17c_verified']}"
        )

    all_passed = all(r["phase17c_verified"] for r in rows)
    payload = {
        "probe_id": "Probe 483",
        "phase": "Phase 17C (Quartet XIV, Part 3)",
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
    assert all_passed, "Probe 483 failed one or more (L, beta) points!"


if __name__ == "__main__":
    main()
