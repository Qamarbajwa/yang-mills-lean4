"""
Probe 480: Phase 17A (Quartet XIV Kickoff) — 0++ Scalar Core-Breathing vs 2++ Tensor
Quadrupole-Spiral Glueball Spin-Parity Spectrum, sqrt(2) Two-Mode Mass-Proportion Window
& 5-Pillar Orthogonal Correlator Bridge across L in {8, 12} and beta in {2.5, 5.6, 6.0, 6.4}.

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
    measure_phase17a_glueball_0pp_core_breathing_vs_2pp_quadrupole_spiral_mass_ratio_4d,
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
        res = measure_phase17a_glueball_0pp_core_breathing_vs_2pp_quadrupole_spiral_mass_ratio_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            n_therm=10,
            n_meas=6,
            seed=4800 + idx,
        )
        rows.append(res)
        oc = res["orthogonal_0pp_2pp_channels"]
        gs = res["glueball_spectrum_and_ratio"]
        fp = res["five_pillar_invariants"]
        print(
            f"L={L:2d} beta={beta:.1f} | M(0++)={gs['m_0pp']:.4f} M(2++)={gs['m_2pp']:.4f} "
            f"R={gs['ratio_2pp_over_0pp']:.4f} | gram={oc['orthogonal_0pp_2pp_gram_err']:.1e} "
            f"cross={oc['cross_channel_orthogonality_err']:.1e} | kmin={fp['kappa_weyl_min']:.4f} "
            f"rho={fp['rho_neck_cluster']:.4f} | PASS={res['phase17a_verified']}"
        )

    all_passed = all(r["phase17a_verified"] for r in rows)
    payload = {
        "probe_id": "Probe 480",
        "phase": "Phase 17A (Quartet XIV Kickoff)",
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
    assert all_passed, "Probe 480 failed one or more (L, beta) points!"


if __name__ == "__main__":
    main()
