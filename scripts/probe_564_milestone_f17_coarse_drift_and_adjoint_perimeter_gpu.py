#!/usr/bin/env python3
"""
Probe 564 (Milestone F17 Live GPU Benchmark — <600 MB VRAM):
1. Verifies corrected S^3 ~= SU(2) chordal Darboux Haar sampling (no 1/2 factor: 50/50 V1/V2 + Weyl moments).
2. Calibrates monotonic P1(beta) curves for 4D SU(3) vs 4D U(1) and inverts 2^4-blocked coarse
   plaquettes to extract Delta_beta_eff = beta_eff(P_coarse) - beta_fine.
3. Measures fundamental W3(R, T) vs adjoint W8(R, T) Casimir scaling & decay on 8^4.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false.
"""
from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import run_probe_564_milestone_f17_coarse_drift_and_adjoint_perimeter_4d  # noqa: E402


def main() -> None:
    t0 = time.perf_counter()
    dev = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_564_milestone_f17_coarse_drift_and_adjoint_perimeter_4d(
        L=8,
        device=dev,
    )
    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "probe_564_milestone_f17_coarse_drift_and_adjoint_perimeter_gpu",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "date": "2026-12-10",
        "elapsed_seconds": round(elapsed, 2),
        **res,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256_payload"] = hashlib.sha256(raw).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_564_milestone_f17_coarse_drift_and_adjoint_perimeter_gpu.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_564_DONE | device={dev} | elapsed={elapsed:.2f}s | PeakAlloc={res['peak_vram_allocated_mb']:.2f} MB | ALL_PASS={res['all_checks_pass']}")
    print(f"SHA256={payload['sha256_payload'][:16]}... | file={out_path}")
    cd = res["chordal_darboux_su2"]
    print(f"Chordal S^3 Haar: V1_frac={cd['v1_fraction']} (0.50), E[cos^2]={cd['E_cos2_psi']} (0.25), E[cos^4]={cd['E_cos4_psi']} (0.125), max_err={cd['max_s3_norm_err']:.2e}")
    print("\n--- 4D SU(3) vs 4D U(1) Calibrated Coarse Drift (8^4) ---")
    print(f"{'beta':>6} | {'SU3 P1':>8} {'SU3 P2':>8} {'SU3 Beff':>9} {'SU3 dB':>8} | {'U1 P1':>8} {'U1 P2':>8} {'U1 Beff':>9} {'U1 dB':>8}")
    for r in res["coarse_drift_rows"]:
        print(
            f"{r['beta_fine']:6.2f} | {r['su3_P1']:8.4f} {r['su3_P2_blocked']:8.4f} {r['su3_beta_eff']:9.4f} {r['su3_delta_beta_eff']:+8.4f} | "
            f"{r['u1_P1']:8.4f} {r['u1_P2_blocked']:8.4f} {r['u1_beta_eff']:9.4f} {r['u1_delta_beta_eff']:+8.4f}"
        )
    print("\n--- Rectangular W3 vs W8 (8^4 @ beta=5.50, APE-2) ---")
    for r in res["rect_w3_vs_w8_rows"]:
        print(f"({r['R']},{r['T']}) | A={r['area']:2d} P={r['perimeter']:2d} | W3={r['W3']:.6f} | W8={r['W8_norm']:.6f} | Casimir_ratio={r['log_W8_over_log_W3_casimir']:.4f}")


if __name__ == "__main__":
    main()
