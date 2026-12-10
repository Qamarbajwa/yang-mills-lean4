#!/usr/bin/env python3
"""
Probe 563 (Milestone F15 / Firewall #5 Live GPU Falsification Benchmark — <600 MB VRAM):
Measures 2^4-block conditioned fine-fiber Wasserstein contraction gamma_fine(V) and
1-step Swendsen-blocked coarse beta_eff(2) drift side-by-side for 4D SU(3) vs. 4D U(1)
across beta in [0.20, 6.00] on NVIDIA RTX A2000.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false (TIER2-FLAG2 strictly OPEN).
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

from ymmg.su3_lattice_4d import run_probe_563_firewall5_su3_vs_u1_benchmark_4d  # noqa: E402


def main() -> None:
    t0 = time.perf_counter()
    dev = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    res = run_probe_563_firewall5_su3_vs_u1_benchmark_4d(
        L=8,
        beta_grid=(0.20, 0.50, 0.85, 1.05, 1.50, 2.50, 4.00, 6.00),
        n_therm_su3=28,
        n_therm_u1=60,
        n_relax=10,
        device=dev,
    )
    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "probe_563_milestone_f15_firewall5_su3_vs_u1_fine_fiber_and_coarse_drift_gpu",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "date": "2026-12-10",
        "elapsed_seconds": round(elapsed, 2),
        **res,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True).encode("utf-8")
    payload["sha256_payload"] = hashlib.sha256(raw).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_563_milestone_f15_firewall5_su3_vs_u1_gpu.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"PROBE_563_DONE | device={dev} | elapsed={elapsed:.2f}s | PeakAlloc={res['peak_vram_allocated_mb']:.2f} MB | ALL_PASS={res['all_checks_pass']}")
    print(f"SHA256={payload['sha256_payload'][:16]}... | file={out_path}")
    print("\n--- 4D SU(3) vs 4D U(1) Side-by-Side (8^4) ---")
    print(f"{'beta':>6} | {'SU3 P1':>8} {'SU3 P2':>8} {'SU3 gam':>8} {'SU3 dB':>7} | {'U1 P1':>8} {'U1 P2':>8} {'U1 gam':>8} {'U1 dB':>7}")
    for rs, ru in zip(res["su3_rows"], res["u1_rows"]):
        print(
            f"{rs['beta']:6.2f} | {rs['P1_bare']:8.4f} {rs['P2_blocked']:8.4f} {rs['gamma_fine_V']:8.4f} {rs['delta_beta_drift']:+7.3f} | "
            f"{ru['P1_bare']:8.4f} {ru['P2_blocked']:8.4f} {ru['gamma_fine_V']:8.4f} {ru['delta_beta_drift']:+7.3f}"
        )


if __name__ == "__main__":
    main()
