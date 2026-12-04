"""
Probe 446: Native 4D SU(3) Grand Phase 9 Three-Door Concentric Gate Audit Synthesis (v5.5)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Synthesizes Door 1 (Weyl T^2 vs. SU(3)/T^2 flag spin + concentric annulus Schur),
Door 2 (concentric r subset R recursion + pure 2^4 area-decimation beta_eff running),
and Door 3 (spatial-only geodesic flow Theta-commutation + OS3 preservation + SO(3) erasure)
across (L, beta) in {(4, 5.6), (6, 5.6), (6, 6.0), (8, 6.0)} on GPU/CPU with SHA-256 receipt.
"""

from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

import torch
from ymmg.su3_lattice_4d import measure_grand_phase9_three_door_concentric_gate_audit_4d


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"

    configs = [
        (4, 5.6, 6, 8, 4461),
        (6, 5.6, 6, 8, 4462),
        (6, 6.0, 6, 8, 4463),
        (8, 6.0, 6, 8, 4464),
    ]

    results = []
    for L, beta, n_therm, n_meas, seed in configs:
        res = measure_grand_phase9_three_door_concentric_gate_audit_4d(
            L=L,
            beta=beta,
            alpha_smear=0.22,
            n_flow_steps=4,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=seed,
        )
        results.append(res)
        print(
            f"[L={L}, beta={beta:.1f}] "
            f"D1_flag={res['door1_flag_neighbor_spin_energy_fraction']*100:.2f}% | "
            f"D2_beta_eff={res['door2_pure_decimation_beta_eff_fine']:.2f}->{res['door2_pure_decimation_beta_eff_coarse']:.2f} | "
            f"D3_theta_err={res['door3_max_spatial_flow_theta_commutation_err']:.2e} | "
            f"D3_OS3_err={res['door3_max_os3_reflection_duality_err']:.2e} | "
            f"D3_SO3_erased={res['door3_so3_anisotropy_erased_fraction']*100:.2f}% | "
            f"ALL3={res['all_three_doors_verified_tier1a']}"
        )

    elapsed = round(time.perf_counter() - t0, 3)
    payload = {
        "probe": "probe_446_native_su3_4d_grand_phase9_three_door_concentric_gate_audit",
        "author": "Qamar Munawer",
        "device": str(device),
        "device_name": device_name,
        "elapsed_seconds": elapsed,
        "all_configs_three_doors_verified_tier1a": all(
            r["all_three_doors_verified_tier1a"] for r in results
        ),
        "tier2_clay_horizon_open": True,
        "results": results,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256_receipt"] = sha

    out_path = ROOT / "artifacts" / "probe_446_native_su3_4d_grand_phase9_three_door_concentric_gate_audit.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"PROBE 446 DONE in {elapsed}s on {device_name} | ALL_VERIFIED={payload['all_configs_three_doors_verified_tier1a']}")
    print(f"RECEIPT_SHA256={sha}")


if __name__ == "__main__":
    main()
