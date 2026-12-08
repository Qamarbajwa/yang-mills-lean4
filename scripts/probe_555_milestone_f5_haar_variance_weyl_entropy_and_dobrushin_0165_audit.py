"""
scripts/probe_555_milestone_f5_haar_variance_weyl_entropy_and_dobrushin_0165_audit.py

Milestone F5 (F5A + F5B): NVIDIA RTX A2000 GPU Audit of Exact SU(3) Character Lower Bound (-1/2),
Real Haar Variance (1/18 vs. Complex 1/9), Exact Cross-Covariance, Zero-Pinsker 6-Staple Tilted
Conditional Gibbs TV Bound (beta * exp(3*beta) / (2*sqrt(6))) Expanding Unconditional 18-Neighbor
Dobrushin Uniqueness ~3x to beta = 0.165, and Exact T^2 Weyl Alcove Vandermonde Entropy Jacobian
|Delta(theta_1, theta_2)|^2 Normalization (1), Variance (1/18), Ceiling (27), & Flat-Cartan Barrier.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false
(Flag 1A = true witness-bound; Flag 1B / Flag 2 / Flag 3 = false STRICTLY OPEN).
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
import sys
import time

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    measure_milestone_f5_haar_variance_weyl_entropy_and_dobrushin_0165_4d,
)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    res = measure_milestone_f5_haar_variance_weyl_entropy_and_dobrushin_0165_4d(
        betas_dobrushin=(0.05, 0.074, 0.12, 0.165),
        n_haar=250000,
        n_eig_samples=100000,
        n_cov_pairs=10,
        n_weyl_grid=128,
        seed=5552026,
        device=device,
    )
    elapsed_s = round(time.perf_counter() - t0, 3)

    payload = {
        "probe_id": "probe_555_milestone_f5_haar_variance_weyl_entropy_and_dobrushin_0165_audit",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "gpu_name": gpu_name,
        "elapsed_seconds": elapsed_s,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "SUN3UntruncatedCrossoverBochnerTier2HorizonLock": [True, False, False],
            "Flag1A_finite_L_wilson_haar_bochner": "CLOSED (witness-bound)",
            "Flag1B_continuum_frechet_measure": "STRICTLY OPEN",
            "Flag2_uniform_L_crossover_transfer_gap": "STRICTLY OPEN (unconditional 18-neighbor Dobrushin uniqueness expanded ~3x from 1/18 to 0.165; beta > 0.1656 strictly open)",
            "Flag3_continuum_R4_wightman_mass_gap": "STRICTLY OPEN",
        },
        "results": res,
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = (
        REPO_ROOT
        / "reports"
        / "probe_555_milestone_f5_haar_variance_weyl_entropy_and_dobrushin_0165_audit.json"
    )
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(
        f"[Probe 555] Device: {gpu_name} | Elapsed: {elapsed_s}s | "
        f"F5A={res['milestone_f5a_verified']} | F5B={res['milestone_f5b_verified']} | "
        f"F5_ALL={res['milestone_f5_verified']}"
    )
    print(
        f"[Probe 555] Haar SU(3) (N={res['n_haar']}): "
        f"chi_min={res['chi_min']} (center witness={res['chi_center_witness_omega_I3']}), "
        f"chi_max={res['chi_max']}, mean={res['chi_mean']}, "
        f"Var_real={res['chi_var_real_empirical']} (exact 1/18={res['chi_var_real_exact']}), "
        f"Var_complex={res['chi_var_complex_empirical']} (exact 1/9={res['chi_var_complex_exact']}), "
        f"max_cov_err={res['max_cov_abs_err']}, max_L2_diff={res['max_l2_diff_empirical']}"
    )
    print(f"[Probe 555] 6-Staple Zero-Pinsker Dobrushin Audit (min Z_t = {res['min_tilted_Z_observed']} >= 1):")
    for row in res["dobrushin_rows"]:
        b = row["beta"]
        bg_f = row["backgrounds"]["flat_cartan_I3"]
        bg_r = row["backgrounds"]["random_haar_5staples"]
        print(
            f"  beta={b:5.3f} | 18*TV_F5A={row['analytic_18_f5a_row_sum']:.6f} (<1: {row['unconditional_18_neighbor_contraction']}) | "
            f"18*tanh(3b/4)={row['analytic_18_tanh_3beta_over_4']:.6f} | "
            f"emp_18*TV(flat I3)={bg_f['empirical_18_tv']:.6f} (Z1={bg_f['Z_t1']:.4f}) | "
            f"emp_18*TV(rand5)={bg_r['empirical_18_tv']:.6f} (Z1={bg_r['Z_t1']:.4f})"
        )
    print(
        f"[Probe 555] Weyl T^2 Quadrature ({res['n_weyl_grid']}^2): "
        f"norm={res['weyl_t2_normalization']}, chi_mean={res['weyl_t2_chi_mean']}, "
        f"chi_var={res['weyl_t2_chi_var_exact_match']} (exact 1/18), "
        f"equilateral_max={res['weyl_equilateral_ceiling']}, wall_err={max(res['weyl_wall_residuals']):.2e}"
    )
    print(
        f"[Probe 555] Haar Eigenvalue Weyl Repulsion (N={res['n_eig_samples']}): "
        f"mean |Delta|^2={res['haar_eigenvalue_weyl_j_mean']}, median={res['haar_eigenvalue_weyl_j_median']}, "
        f"max={res['haar_eigenvalue_weyl_j_max']} (<=27), P(|Delta|^2<0.05)={res['haar_eigenvalue_frac_below_0_05']}, "
        f"min V_ent={res['haar_eigenvalue_vent_min']} (floor -log 27={res['haar_eigenvalue_vent_floor_neg_log_27']})"
    )
    print(f"[Probe 555] SHA-256: {payload['sha256_certificate']}")


if __name__ == "__main__":
    main()
