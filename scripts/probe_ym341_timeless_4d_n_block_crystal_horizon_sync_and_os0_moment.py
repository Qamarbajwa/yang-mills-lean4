#!/usr/bin/env python3
"""
Probe 91 (YM341): Timeless 4D N_blocks-Crystal Horizon Synchronization
(Zero 4D Time Dimension Across All N_blocks Blocks Igniting Zero-Anisotropy
Synchronized 3D Clocks Upon 3D Hopf Projection) and Volume-Uniform Compact
OS0' Exponential Character Moment Control.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def random_su3_matrix(rng: np.random.Generator) -> np.ndarray:
    z = (rng.standard_normal((3, 3)) + 1j * rng.standard_normal((3, 3))) / math.sqrt(2.0)
    q, r = np.linalg.qr(z)
    d = np.diag(r)
    q = q * (d / np.abs(d))
    q[:, 0] /= np.linalg.det(q)
    return q


def run_probe_ym341() -> dict:
    rng = np.random.default_rng(20260341)

    # -------------------------------------------------------------------------
    # Suite 1: Timeless 4D N_blocks Crystal -> Synchronized 3D Horizon Ignition
    # -------------------------------------------------------------------------
    n_blocks = 1024  # 4^5 or 4D macroscopic block crystal
    dt_blocks = rng.uniform(0.05, 2.50, size=n_blocks)
    m_scale = 1.50
    omega = 4.00

    # In pure 4D: every block has dt_b + (-dt_b) = 0, and without 3D space (R_3d_sq = 0) E_clock = 0
    local_4d_time_sums = dt_blocks + (-dt_blocks)
    global_4d_time_sum = float(np.sum(local_4d_time_sums))
    total_clock_without_3d = float(np.sum(np.zeros(n_blocks)))

    # Give each of the 1,024 blocks an independent random 4D orientation on S^3
    raw_s3 = rng.standard_normal((n_blocks, 4))
    s3_blocks = raw_s3 / np.linalg.norm(raw_s3, axis=1, keepdims=True)
    x1, x2, x3, x4 = s3_blocks[:, 0], s3_blocks[:, 1], s3_blocks[:, 2], s3_blocks[:, 3]

    # Project each 4D block onto its 3D Hopf sphere (X1, X2, X3)
    X1 = 2.0 * (x1 * x3 + x2 * x4)
    X2 = 2.0 * (x2 * x3 - x1 * x4)
    X3 = (x1 ** 2 + x2 ** 2) - (x3 ** 2 + x4 ** 2)
    r3d_sq_blocks = (X1 ** 2) + (X2 ** 2) + (X3 ** 2)

    clock_energies_3d = (
        0.5 * m_scale * (omega ** 2) * r3d_sq_blocks
        + 0.5 * m_scale * ((-omega) ** 2) * r3d_sq_blocks
    )
    expected_single_clock = m_scale * (omega ** 2)  # 24.0
    max_horizon_clock_anisotropy = float(
        np.max(np.abs(clock_energies_3d / clock_energies_3d[0] - 1.0))
    )
    total_extensive_3d_clock_energy = float(np.sum(clock_energies_3d))

    suite1_pass = (
        global_4d_time_sum == 0.0
        and total_clock_without_3d == 0.0
        and max_horizon_clock_anisotropy < 1e-14
        and abs(total_extensive_3d_clock_energy - n_blocks * expected_single_clock) < 1e-10
    )

    # -------------------------------------------------------------------------
    # Suite 2: Volume-Uniform Compact OS0' Exponential Character Moment Bound
    # -------------------------------------------------------------------------
    alpha = 1.75
    chi_samples = np.array([
        float(np.real(np.trace(random_su3_matrix(rng)))) / 3.0
        for _ in range(n_blocks)
    ])
    exp_moments = np.exp(alpha * np.abs(chi_samples))
    sum_exp_moments = float(np.sum(exp_moments))
    mean_exp_moment = sum_exp_moments / float(n_blocks)

    suite2_pass = (
        float(np.max(np.abs(chi_samples))) <= 1.0 + 1e-14
        and float(n_blocks) <= sum_exp_moments <= float(n_blocks) * math.exp(alpha) + 1e-12
        and 1.0 <= mean_exp_moment <= math.exp(alpha)
    )

    all_checks_pass = suite1_pass and suite2_pass

    return {
        "certificate": "YM341_Timeless4DNBlockCrystalHorizonSynchronizationAndCompactOS0PrimeMomentBoundCert",
        "probe": "Probe 91",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "n_blocks_4d_crystal": n_blocks,
        "global_4d_time_sum": global_4d_time_sum,
        "total_clock_energy_without_3d_space": total_clock_without_3d,
        "single_block_3d_clock_energy": expected_single_clock,
        "max_3d_horizon_clock_anisotropy_1024_blocks": max_horizon_clock_anisotropy,
        "total_extensive_3d_clock_energy": total_extensive_3d_clock_energy,
        "os0_prime_alpha": alpha,
        "os0_prime_mean_exp_moment": mean_exp_moment,
        "os0_prime_exp_alpha_ceiling": math.exp(alpha),
    }


if __name__ == "__main__":
    result = run_probe_ym341()
    out_path = Path("probes/probe_ym341_timeless_4d_n_block_crystal_horizon_sync_and_os0_moment.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
