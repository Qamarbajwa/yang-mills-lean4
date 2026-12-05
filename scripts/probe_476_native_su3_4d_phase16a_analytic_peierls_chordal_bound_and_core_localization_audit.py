"""
Probe 476 — Phase 16A (Quartet XIII Kickoff):
Analytic Peierls-Markov Large-Field Chordal Capacity Bound, Quantum-Core Spatial Localization
Volume Dilution (L in {8, 12, 16}) & Volume-Uniform Two-Chart Crossover Neck Lower Bound
across beta in {5.6, 5.8, 6.0, 6.4} on 4D SU(3) (CUDA).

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
    measure_phase16a_analytic_peierls_chordal_bound_and_core_localization_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "cpu"
    L_list = [8, 12, 16]
    beta_list = [5.6, 5.8, 6.0, 6.4]
    runs = []
    idx = 0
    for L in L_list:
        for beta in beta_list:
            res = measure_phase16a_analytic_peierls_chordal_bound_and_core_localization_4d(
                L=L,
                beta=beta,
                squeeze_anisotropy=1.35,
                r_core_phys=2.0,
                theta_core=0.85,
                theta_z3=1.25,
                n_therm=9,
                eps=0.20,
                seed=4760 + idx,
            )
            idx += 1
            runs.append(res)
            pm = res["analytic_peierls_markov_bound"]
            ql = res["quantum_core_localization"]
            cn = res["crossover_neck_analytic_floor"]
            print(
                f"[Probe 476] L={L:2d} beta={beta:.1f} | f_emp={pm['f_large_empirical']:.4f} "
                f"<= f_an={pm['f_large_analytic_markov']:.4f} | nu_c={ql['nu_core_volume_fraction']:.4f} "
                f"f_core={ql['f_core_defect_density']:.4f}>f_disk={ql['f_outer_disk_defect_density']:.4f} "
                f"({ql['core_to_disk_localization_ratio']:.2f}x) | rho_an={cn['rho_atlas_analytic']:.4f} | "
                f"PASS={res['phase16a_verified']}"
            )

    # Verify strict core volume dilution nu_core(16) < nu_core(12) < nu_core(8)
    nu_by_L = {L: next(r["quantum_core_localization"]["nu_core_volume_fraction"] for r in runs if r["L"] == L) for L in L_list}
    nu_diluted = nu_by_L[16] < nu_by_L[12] < nu_by_L[8]
    all_pass = all(r["phase16a_verified"] for r in runs) and nu_diluted

    payload = {
        "probe_id": "probe_476_native_su3_4d_phase16a_analytic_peierls_chordal_bound_and_core_localization_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DAnalyticPeierlsChordalLargeFieldBoundAndQuantumCoreLocalizationBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "gpu_name": device_name,
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "nu_core_by_L": nu_by_L,
        "nu_core_strictly_diluted_8_12_16": nu_diluted,
        "phase16a_runs": runs,
        "all_phase16a_verified": all_pass,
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
        / "probe_476_native_su3_4d_phase16a_analytic_peierls_chordal_bound_and_core_localization_audit.json"
    )
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[{payload['status']}] Probe 476 receipt -> {out_path.name} | nu_core(8->12->16): {nu_by_L}")
    print(f"SHA-256: {sha256}")
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
