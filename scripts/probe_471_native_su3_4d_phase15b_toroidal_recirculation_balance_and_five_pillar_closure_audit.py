"""
Probe 471 — Phase 15B (Quartet XII, Part 2):
Pillar 5 Balance — Radial Spiral-Wave vs. Space-Pressure Equilibrium Radius Ratio
(R_balance / R_core > 1), Closed 4D Toroidal Poloidal Recirculation Loop (Zero Bianchi
Leakage) & Upper/Lower Lobe Counter-Helicity Return Balance Audit on 4D SU(3) (CUDA).

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT / "src") not in sys.path:
    sys.path.insert(0, str(ROOT / "src"))

import torch
from ymmg.su3_lattice_4d import (
    measure_phase15b_toroidal_recirculation_balance_and_five_pillar_closure_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "cpu"
    grid_points = [(6, 2.5), (6, 5.6), (8, 5.6), (8, 6.0), (8, 8.0)]
    runs = []
    for idx, (L, beta) in enumerate(grid_points):
        res = measure_phase15b_toroidal_recirculation_balance_and_five_pillar_closure_4d(
            L=L,
            beta=beta,
            squeeze_anisotropy=1.35,
            theta_core=0.85,
            theta_lobe=0.45,
            n_therm=16,
            eps=0.24,
            seed=4710 + idx,
        )
        runs.append(res)
        rb = res["radial_equilibrium_balance"]
        tr = res["toroidal_poloidal_recirculation"]
        lc = res["lobe_counter_helicity_and_gap"]
        print(
            f"[Probe 471] L={L} beta={beta:.1f} | R_bal/R_core={rb['r_balance_over_r_core']:.3f} "
            f"(E_core={rb['e2d_core']:.3f}>E_rim={rb['e2d_rim']:.3f}) | "
            f"leak={tr['bianchi_toroidal_leakage_err']:.2e} | "
            f"J_lobe={lc['j_lobe_upper']:+.3f}/{lc['j_lobe_lower']:+.3f} | "
            f"Delta2D={lc['delta_space_2d']:.3f} | rho={lc['rho_atlas']:.3f} | "
            f"PASS={res['phase15b_verified']}"
        )

    all_pass = all(r["phase15b_verified"] for r in runs)
    payload = {
        "probe_id": "probe_471_native_su3_4d_phase15b_toroidal_recirculation_balance_and_five_pillar_closure_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DToroidalRecirculationBalanceEquilibriumRadiusAndFivePillarClosureBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "gpu_name": device_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "phase15b_runs": runs,
        "all_phase15b_verified": all_pass,
        "tier2_flags": {
            "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
            "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
            "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
        },
        "status": "PASS" if all_pass else "FAIL",
    }
    raw_bytes = json.dumps(payload, indent=2, sort_keys=False).encode("utf-8")
    sha256 = hashlib.sha256(raw_bytes).hexdigest()
    payload["sha256_receipt"] = sha256

    out_path = (
        Path(__file__).resolve().parent
        / "probe_471_native_su3_4d_phase15b_toroidal_recirculation_balance_and_five_pillar_closure_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[{payload['status']}] Probe 471 receipt -> {out_path.name}")
    print(f"SHA-256: {sha256}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
