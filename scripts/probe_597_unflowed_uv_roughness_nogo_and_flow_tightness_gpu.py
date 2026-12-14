"""
Probe 597 (Deep-Layer Cycle 5 — Node L3-LEAF-04 on RTX A2000 GPU):
  Un-Flowed UV Roughness No-Go (<1 - P> ~ O(1) preventing naive C^0 convergence)
  vs. Gradient-Flowed / Spatial-Stout Smoothness & Uniform Moment Tightness across L = 6, 8.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

import hashlib
import json
import math
import time
from pathlib import Path

import numpy as np
import torch

from probe_582_flag2_block_schur_crossover_toron_and_scaling_gpu import (
    make_checkerboard,
    metropolis_sweep_su3,
    project_su3_batch,
    random_su3_updates,
)
from probe_593_spatial_ape_undecimated_nogo_and_stride_decimation_gpu import (
    spatial_site_plaquette_field,
    spatial_stout_smear_step_su3,
)


def main():
    t0 = time.perf_counter()
    torch.manual_seed(597)
    np.random.seed(597)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    rho = 0.14
    rows = []
    for L in (6, 8):
        cb = make_checkerboard(L, device)
        for beta in (5.7, 6.0):
            eye = torch.eye(3, dtype=torch.complex64, device=device)
            U = eye.view(1, 1, 1, 1, 1, 3, 3).expand(4, L, L, L, L, 3, 3).clone()
            U = project_su3_batch(U + 0.15 * random_su3_updates((4, L, L, L, L), 0.35, device))
            for _ in range(32):
                U = metropolis_sweep_su3(U, beta, 0.22, cb)

            unflowed_defects = []
            flowed_defects = []
            for _ in range(28):
                U = metropolis_sweep_su3(U, beta, 0.22, cb)
                U = metropolis_sweep_su3(U, beta, 0.22, cb)
                p0 = spatial_site_plaquette_field(U)
                unflowed_defects.append(float((1.0 - p0).mean().item()))
                Us = U.clone()
                for _ in range(4):
                    Us = spatial_stout_smear_step_su3(Us, rho)
                p4 = spatial_site_plaquette_field(Us)
                flowed_defects.append(float((1.0 - p4).mean().item()))

            u_arr = np.array(unflowed_defects)
            f_arr = np.array(flowed_defects)
            # Unconditional Schwinger-Dyson floor from F21: <e(P)> >= 2 / (2 + 3*beta)
            sd_floor = 2.0 / (2.0 + 3.0 * beta)
            rows.append({
                "L": L,
                "beta": beta,
                "sd_theoretical_floor": sd_floor,
                "unflowed_mean_defect_1mP": float(u_arr.mean()),
                "unflowed_2nd_moment": float(np.mean(u_arr ** 2)),
                "flowed_s4_mean_defect_1mP": float(f_arr.mean()),
                "flowed_s4_2nd_moment": float(np.mean(f_arr ** 2)),
                "uv_suppression_factor": float(u_arr.mean() / max(f_arr.mean(), 1e-12)),
            })

    uv_nogo_confirmed = all(r["unflowed_mean_defect_1mP"] >= r["sd_theoretical_floor"] and r["unflowed_mean_defect_1mP"] > 0.35 for r in rows)
    flow_tightness_confirmed = all(r["flowed_s4_mean_defect_1mP"] < 0.03 and r["uv_suppression_factor"] > 15.0 for r in rows)

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )
    status = "PASS" if (uv_nogo_confirmed and flow_tightness_confirmed) else "FAIL"

    receipt = {
        "probe": "probe_597_unflowed_uv_roughness_nogo_and_flow_tightness_gpu",
        "dag_node": "L3-LEAF-04",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite GPU); Tier 2 FLAG1B strictly OPEN",
        "device": device_name,
        "uv_roughness_nogo_confirmed": uv_nogo_confirmed,
        "flow_tightness_confirmed": flow_tightness_confirmed,
        "sweeps": rows,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }
    receipt["sha256"] = hashlib.sha256(json.dumps(receipt, indent=2, sort_keys=True).encode()).hexdigest()
    Path("scripts/probe_597_unflowed_uv_roughness_nogo_and_flow_tightness_gpu_receipt.json").write_text(
        json.dumps(receipt, indent=2), encoding="utf-8"
    )

    print(f"[Probe 597 | Node L3-LEAF-04] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    for r in rows:
        print(
            f"  L={r['L']} beta={r['beta']:.1f} | SD_floor={r['sd_theoretical_floor']:.4f} | "
            f"unflowed <1-P>={r['unflowed_mean_defect_1mP']:.4f} | "
            f"flowed(s=4)={r['flowed_s4_mean_defect_1mP']:.4f} | "
            f"UV_suppress={r['uv_suppression_factor']:.1f}x"
        )
    print(f"[Probe 597] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
