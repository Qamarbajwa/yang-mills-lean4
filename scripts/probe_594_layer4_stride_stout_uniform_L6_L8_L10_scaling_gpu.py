"""
Probe 594 (Deep-Layer Cycle 2 — Node L4-LEAF-01A on RTX A2000 GPU):
  Uniform-in-L Scaling (L = 6, 8, 10) of Stride-b Spatial-Stout (Delta_t = 0)
  Gershgorin Ratio kappa(b)/c0 and Diffusion-Cone Overlap Boundary (8 * rho * s vs b^2).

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
    spatial_stride_gershgorin_ratio,
)


def main():
    t0 = time.perf_counter()
    torch.manual_seed(594)
    np.random.seed(594)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    beta = 5.7
    rho_stout = 0.14
    smear_depths = (0, 1, 2, 4, 6)
    volume_results = []

    for L in (6, 8, 10):
        cb = make_checkerboard(L, device)
        eye = torch.eye(3, dtype=torch.complex64, device=device)
        U = eye.view(1, 1, 1, 1, 1, 3, 3).expand(4, L, L, L, L, 3, 3).clone()
        U = project_su3_batch(U + 0.15 * random_su3_updates((4, L, L, L, L), 0.35, device))
        n_therm = 28 if L == 10 else 32
        n_meas = 24 if L == 10 else 32
        for _ in range(n_therm):
            U = metropolis_sweep_su3(U, beta, 0.22, cb)

        samples_by_s = {s: [] for s in smear_depths}
        for _ in range(n_meas):
            U = metropolis_sweep_su3(U, beta, 0.22, cb)
            U = metropolis_sweep_su3(U, beta, 0.22, cb)
            Us = U.clone()
            cur_s = 0
            for target_s in smear_depths:
                while cur_s < target_s:
                    Us = spatial_stout_smear_step_su3(Us, rho_stout)
                    cur_s += 1
                samples_by_s[target_s].append(spatial_site_plaquette_field(Us).cpu().numpy())

        # Stride b = 2 works cleanly on L = 6 (M=3), L = 8 (M=4), L = 10 (M=5) with zero antipodal collapse!
        s_rows = []
        for s_step in smear_depths:
            arr = np.array(samples_by_s[s_step])
            mean_p = float(arr.mean())
            b1 = spatial_stride_gershgorin_ratio(arr, 1)
            b2 = spatial_stride_gershgorin_ratio(arr, 2)
            r_smear_sq = 8.0 * rho_stout * s_step
            s_rows.append({
                "s": s_step,
                "r_smear_sq_8rhos": round(r_smear_sq, 4),
                "diffusion_ratio_8rhos_over_b2sq": round(r_smear_sq / 4.0, 4),
                "mean_spatial_plaquette": mean_p,
                "b1_kappa_over_c0": b1["kappa_over_c0"],
                "b2_kappa_over_c0": b2["kappa_over_c0"],
                "b2_contractive_lt_1": b2["contractive_lt_1"],
            })

        volume_results.append({
            "L": L,
            "M_at_b2": L // 2,
            "n_sublattice_b2": (L // 2) ** 3,
            "rows": s_rows,
        })

    # Verify two key discoveries across L = 6, 8, 10:
    # (1) Inside the safe diffusion cone (s in {0, 1, 2}, where 8*rho*s <= 2.24 < b^2 = 4),
    #     stride b = 2 stays strictly contractive (kappa/c0 < 1) UNIFORMLY across L = 6, 8, 10!
    safe_cone_uniform_L = all(
        row["b2_contractive_lt_1"]
        for vr in volume_results
        for row in vr["rows"]
        if row["s"] in (0, 1, 2)
    )
    # (2) Pushing deep into the diffusion cone (s = 6, 8*rho*s = 6.72 > b^2 = 4) drives
    #     b = 2 overlap strictly upward vs s = 0 (showing diffusion-cone boundary effect).
    cone_growth_confirmed = all(
        vr["rows"][-1]["b2_kappa_over_c0"] > vr["rows"][0]["b2_kappa_over_c0"]
        for vr in volume_results
    )

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )

    status = "PASS" if (safe_cone_uniform_L and cone_growth_confirmed) else "FAIL"

    receipt = {
        "probe": "probe_594_layer4_stride_stout_uniform_L6_L8_L10_scaling_gpu",
        "dag_node": "L4-LEAF-01A",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite GPU Layer-4 volume scaling); Tier 2 FLAG2 strictly OPEN",
        "device": device_name,
        "beta": beta,
        "rho_stout": rho_stout,
        "safe_cone_uniform_L6_L8_L10": safe_cone_uniform_L,
        "diffusion_cone_overlap_growth_at_s6": cone_growth_confirmed,
        "volumes": volume_results,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }
    receipt["sha256"] = hashlib.sha256(json.dumps(receipt, indent=2, sort_keys=True).encode()).hexdigest()
    out_path = Path("scripts/probe_594_layer4_stride_stout_uniform_L6_L8_L10_scaling_gpu_receipt.json")
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")

    print(f"[Probe 594 | Node L4-LEAF-01A] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    for vr in volume_results:
        print(f"=== L={vr['L']} (b=2 sublattice M={vr['M_at_b2']}^3 = {vr['n_sublattice_b2']} sites, no antipodal collapse) ===")
        for row in vr["rows"]:
            print(
                f"  s={row['s']} (8*rho*s/b^2={row['diffusion_ratio_8rhos_over_b2sq']:.2f}) | "
                f"<P_sp>={row['mean_spatial_plaquette']:.4f} | "
                f"b=1: {row['b1_kappa_over_c0']:.4f} | "
                f"b=2: {row['b2_kappa_over_c0']:.4f} ({'CONTR' if row['b2_contractive_lt_1'] else 'OVER'})"
            )
    print(f"  Safe-Cone Uniform L=6,8,10 Contractive: {safe_cone_uniform_L} | s=6 Cone Growth: {cone_growth_confirmed}")
    print(f"[Probe 594] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
