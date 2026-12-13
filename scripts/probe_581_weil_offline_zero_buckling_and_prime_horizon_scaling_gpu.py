"""
Probe 581:
  Experiment A: Synthetic Off-Line Zero Buckling Stress Test
                (exact 4*(a a^T - b b^T) Krein-space negative eigenvalue onset vs delta and c_max)
  Experiment B: Prime-Horizon & TARE Cancellation Scaling Law
                (sweeping c_max from 0.8 to 3.6, primes up to ~27,000 on RTX A2000 GPU)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Epistemic Status (Rule 3):
  - Tier 1A (Verified Finite): Exact numerical measurement of off-line Krein buckling
    and exponential TARE cancellation scaling on finite N x N Weil matrices.
  - Tier 2 (Strictly OPEN): Global RH and uniform-in-L 4D SU(3) Yang-Mills crossover (FLAG2)
    remain strictly OPEN.
"""

import hashlib
import json
import math
import time
from pathlib import Path

import numpy as np
import torch

from probe_580_weil_difference_of_grams_schur_spectrum_gpu import (
    build_weil_matrices_gpu,
    sieve_primes,
)


def quadruplet_contribution_np(centers: np.ndarray, sigma: float, delta: float, gamma: float) -> np.ndarray:
    """
    Exact real symmetric contribution of a zero quadruplet {1/2 +- delta +- i*gamma}
    to the Weil matrix in the real-even log-Gaussian basis:
      w_j = M[psi_j](1/2 + delta + i*gamma)
          = sqrt(2 pi) * sigma * exp(0.5 * sigma^2 * (delta + i*gamma)^2) * cosh(c_j * (delta + i*gamma))
      Delta W = 2 * (w w^T + conj(w) conj(w)^T) = 4 * (a a^T - b b^T)
    When delta = 0 (on critical line), w_j is purely real (b = 0), and the double pair
    {1/2 +- i*gamma} has weight 2 * a a^T (half of a distinct quadruplet).
    """
    z = complex(delta, gamma)
    pref = math.sqrt(2.0 * math.pi) * sigma * np.exp(0.5 * (sigma ** 2) * (z ** 2))
    w = pref * np.cosh(centers * z)  # complex128 shape (N,)
    a = w.real
    b = w.imag
    return 4.0 * (np.outer(a, a) - np.outer(b, b)), float(np.linalg.norm(a)), float(np.linalg.norm(b))


def main():
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"

    riemann_zeros_30 = np.array([
        14.134725141734693, 21.022039638771555, 25.010857580145688,
        30.424876125859513, 32.935061587739189, 37.586178158825671,
        40.918719012147495, 43.327073280914999, 48.005150881167159,
        49.773832477672302, 52.970321477714460, 56.446247697063394,
        59.347044002602353, 60.831778524609809, 65.112544048081606,
        67.079810529494173, 69.546401711173979, 72.067157674481907,
        75.704690699083933, 77.144840068874805, 79.337375020249367,
        82.910380854086030, 84.735492980517050, 87.425274613125229,
        88.809111207634465, 92.491899270558484, 94.651344040519886,
        95.870634228245309, 98.831194218193692, 101.31785100573139,
    ], dtype=np.float64)

    primes = sieve_primes(60000)

    # =========================================================================
    # EXPERIMENT A: Synthetic Off-Line Zero Buckling Stress Test
    # Replace the first Riemann zero gamma_1 = 14.1347... by a synthetic
    # off-line quadruplet {1/2 +- delta +- i*gamma_1} (half-weight so total zero
    # count matches: replace 2 on-line zeros with 1/2 * 4 = 2 effective zeros,
    # i.e. W_perturbed = W_true - 2*(a0 a0^T) + 2*(a a^T - b b^T)).
    # Measure exact min eigenvalue lambda_min(W_perturbed) across delta and c_max.
    # =========================================================================
    sigma_A = 0.25
    N_A = 24
    gamma_1 = float(riemann_zeros_30[0])
    exp_a_results = []
    buckling_detected_all_nonzero = True

    for c_max_A in (0.8, 1.6, 2.4):
        W_base, _, _, _, centers_t, _ = build_weil_matrices_gpu(N_A, sigma_A, c_max_A, primes, device)
        W_base_np = W_base.cpu().numpy()
        c_np = centers_t.cpu().numpy()
        # Baseline on-line contribution of +- gamma_1
        dW0, norm_a0, _ = quadruplet_contribution_np(c_np, sigma_A, 0.0, gamma_1)
        W_online_pair = 0.5 * dW0  # 2 * a0 a0^T

        row_deltas = []
        for delta in (0.0, 0.02, 0.05, 0.10, 0.20):
            dW_quad, norm_a, norm_b = quadruplet_contribution_np(c_np, sigma_A, delta, gamma_1)
            # Half-weight quadruplet preserves total zero count = 2 (or full quadruplet = 4)
            W_pert = W_base_np - W_online_pair + 0.5 * dW_quad
            W_pert = 0.5 * (W_pert + W_pert.T)
            evals = np.linalg.eigvalsh(W_pert)
            lam_min = float(evals[0])
            lam_max = float(evals[-1])
            buckled = bool(lam_min < -1e-10)
            if delta > 0.0 and not buckled:
                buckling_detected_all_nonzero = False
            row_deltas.append({
                "delta": delta,
                "norm_a": norm_a,
                "norm_b_krein_imag": norm_b,
                "min_eig": lam_min,
                "max_eig": lam_max,
                "buckling_detected": buckled,
            })

        exp_a_results.append({
            "c_max": c_max_A,
            "N": N_A,
            "sigma": sigma_A,
            "gamma_test": gamma_1,
            "deltas": row_deltas,
        })

    # =========================================================================
    # EXPERIMENT B: Prime-Horizon & TARE Cancellation Scaling Law
    # Sweep c_max from 0.8 to 3.6 (primes up to ~27,000) at fixed N = 24, sigma = 0.25
    # =========================================================================
    sigma_B = 0.25
    N_B = 24
    exp_b_results = []
    all_b_psd = True
    all_b_exact = True

    for c_max_B in (0.8, 1.2, 1.6, 2.0, 2.4, 2.8, 3.2, 3.6):
        W, Gp, Gm, Winf, centers_t, n_pp = build_weil_matrices_gpu(N_B, sigma_B, c_max_B, primes, device)
        c_np = centers_t.cpu().numpy()
        W_np = W.cpu().numpy()

        # Cross-check against 30 Riemann zeros
        hat_z = (
            math.sqrt(2.0 * math.pi)
            * sigma_B
            * np.exp(-0.5 * (sigma_B ** 2) * (riemann_zeros_30[None, :] ** 2))
            * np.cos(np.outer(c_np, riemann_zeros_30))
        )
        W_spec = 2.0 * (hat_z @ hat_z.T)
        max_err = float(np.max(np.abs(W_np - W_spec)))

        evals_W = np.linalg.eigvalsh(W_np)
        lam_min_W = float(evals_W[0])
        lam_max_W = float(evals_W[-1])
        lam_max_Gp = float(torch.linalg.eigvalsh(Gp)[-1].item())
        lam_max_Gm = float(torch.linalg.eigvalsh(Gm)[-1].item())
        cancel_ratio = lam_max_Gp / max(lam_max_W, 1e-30)
        eff_rank_1e10 = int(np.sum(evals_W > 1e-10))
        u_cut = 2.0 * c_max_B + 12.0 * sigma_B
        max_prime_reach = math.exp(u_cut)

        # Tolerance scales with machine epsilon * lam_max_Gp (~2e-16 * lam_max_Gp)
        tol = max(1e-12, 1e-13 * lam_max_Gp)
        is_psd = lam_min_W >= -tol
        is_exact = max_err <= tol
        all_b_psd = all_b_psd and is_psd
        all_b_exact = all_b_exact and is_exact

        exp_b_results.append({
            "c_max": c_max_B,
            "u_cut": round(u_cut, 3),
            "max_prime_reach": round(max_prime_reach, 1),
            "prime_powers_used": n_pp,
            "max_eig_G_plus": lam_max_Gp,
            "max_eig_G_minus": lam_max_Gm,
            "max_eig_W": lam_max_W,
            "min_eig_W": lam_min_W,
            "tare_cancellation_ratio_Gp_over_W": cancel_ratio,
            "effective_rank_gt_1e10": eff_rank_1e10,
            "max_abs_diff_arith_vs_spec": max_err,
            "is_psd": is_psd,
            "is_exact_within_tol": is_exact,
        })

    # Fit exponential slope of log(tare_cancellation_ratio) vs c_max
    c_vals = np.array([r["c_max"] for r in exp_b_results], dtype=np.float64)
    log_ratios = np.log(np.array([r["tare_cancellation_ratio_Gp_over_W"] for r in exp_b_results], dtype=np.float64))
    slope, intercept = np.polyfit(c_vals, log_ratios, 1)

    elapsed = time.perf_counter() - t0
    peak_mem_mb = (
        float(torch.cuda.max_memory_allocated() / (1024 * 1024))
        if device.type == "cuda"
        else 0.0
    )

    status = "PASS" if (buckling_detected_all_nonzero and all_b_psd and all_b_exact) else "FAIL"

    receipt = {
        "probe": "probe_581_weil_offline_zero_buckling_and_prime_horizon_scaling_gpu",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "epistemic_tier": "Tier 1A (verified-finite); Tier 2 RH and FLAG2 strictly OPEN",
        "device": device_name,
        "experiment_a_offline_buckling": exp_a_results,
        "experiment_b_prime_horizon_scaling": exp_b_results,
        "experiment_b_exp_growth_fit": {
            "log_cancel_ratio_slope_per_c_max": float(slope),
            "expected_theoretical_pole_growth_slope": 1.0,
            "intercept": float(intercept),
        },
        "buckling_detected_all_nonzero_deltas": buckling_detected_all_nonzero,
        "all_b_psd": all_b_psd,
        "all_b_exact": all_b_exact,
        "peak_gpu_alloc_mb": round(peak_mem_mb, 4),
        "elapsed_sec": round(elapsed, 4),
        "status": status,
    }

    receipt_bytes = json.dumps(receipt, indent=2, sort_keys=True).encode("utf-8")
    receipt["sha256"] = hashlib.sha256(receipt_bytes).hexdigest()

    out_path = Path("scripts/probe_581_weil_offline_zero_buckling_and_prime_horizon_scaling_receipt.json")
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")

    print(f"[Probe 581] Device: {device_name} | PeakGPU: {peak_mem_mb:.2f} MB | Time: {elapsed:.2f}s")
    print("=== EXPERIMENT A: Off-Line Zero Buckling (gamma_1 = 14.1347) ===")
    for block in exp_a_results:
        print(f"  c_max = {block['c_max']:.1f}:")
        for d in block["deltas"]:
            print(
                f"    delta={d['delta']:.2f} | ||b||_Krein={d['norm_b_krein_imag']:.3e} | "
                f"min_eig={d['min_eig']:+.3e} | buckled={d['buckling_detected']}"
            )
    print("=== EXPERIMENT B: Prime-Horizon & TARE Cancellation Scaling (N=24) ===")
    for r in exp_b_results:
        print(
            f"  c_max={r['c_max']:.1f} (primes<={r['max_prime_reach']:7.0f}, n_pp={r['prime_powers_used']:4d}) | "
            f"G_+={r['max_eig_G_plus']:.3e} | W_max={r['max_eig_W']:.3e} | "
            f"CancelRatio={r['tare_cancellation_ratio_Gp_over_W']:.3e} | "
            f"rank={r['effective_rank_gt_1e10']:2d} | err={r['max_abs_diff_arith_vs_spec']:.2e}"
        )
    print(f"  Exponential fit: log(CancelRatio) ~ {slope:.4f} * c_max + {intercept:.3f}")
    print(f"[Probe 581] STATUS = {status} | SHA-256 = {receipt['sha256']}")


if __name__ == "__main__":
    main()
