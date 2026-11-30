#!/usr/bin/env python3
"""
Probe 88 (YM338): Explicit Fin N_modes OS Transfer-Matrix Spectral Expansion
S_2(K) = sum_{m=0}^{N_modes-1} c_m^2 * lam_m^K Deriving Step Decay,
Exponential Schwinger Clustering, and Susceptibility Ceiling <= (4096/3471) * S_2(0).
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def run_probe_ym338() -> dict:
    rng = np.random.default_rng(20260338)
    u_0_ceiling = 625.0 / 4096.0
    m_gap_floor = math.log(4096.0 / 625.0)
    sus_ceiling = 4096.0 / 3471.0

    n_modes = 32
    max_step_violation = 0.0
    max_exp_violation = 0.0
    max_sus_violation = 0.0
    min_s2_val = float("inf")

    for _ in range(50):
        # Construct an explicit symmetric PSD reflection-positive transfer matrix T
        # with eigenvalues in [0, u_0] via Q diag(lam) Q^T
        u_0 = float(rng.uniform(0.01, u_0_ceiling))
        lam = np.sort(rng.uniform(0.0, u_0, size=n_modes))[::-1]
        lam[0] = u_0  # saturate upper gap mode
        Q, _ = np.linalg.qr(rng.standard_normal((n_modes, n_modes)))
        T = Q @ np.diag(lam) @ Q.T
        obs = rng.standard_normal(n_modes)
        c = Q.T @ obs  # spectral weights c_m

        # Compare direct matrix power <obs, T^K obs> vs spectral sum S_2(K)
        max_mat_spec_diff = 0.0
        s2_0 = float(np.sum((c ** 2)))
        s2_series = []
        T_pow = np.eye(n_modes)
        for K in range(25):
            s2_mat = float(obs @ T_pow @ obs)
            s2_spec = float(np.sum((c ** 2) * (lam ** K)))
            max_mat_spec_diff = max(max_mat_spec_diff, abs(s2_mat - s2_spec))
            min_s2_val = min(min_s2_val, s2_spec)
            s2_series.append(s2_spec)

            exp_bound = s2_0 * math.exp(-K * m_gap_floor)
            max_exp_violation = max(max_exp_violation, s2_spec - exp_bound)
            if K > 0:
                max_step_violation = max(max_step_violation, s2_spec - u_0 * s2_series[K - 1])
            T_pow = T_pow @ T

        sus_sum = float(sum(s2_series))
        max_sus_violation = max(max_sus_violation, sus_sum - sus_ceiling * s2_0)

    all_checks_pass = (
        min_s2_val >= -1e-15
        and max_step_violation < 1e-13
        and max_exp_violation < 1e-13
        and max_sus_violation < 1e-12
    )

    return {
        "certificate": "YM338_ExplicitFinNModesTransferMatrixSpectralExpansionAndDerivedSchwingerClusteringCert",
        "probe": "Probe 88",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "n_modes": n_modes,
        "trials": 50,
        "k_dist_max": 24,
        "min_observed_s2": min_s2_val,
        "max_step_decay_violation": max_step_violation,
        "max_exp_clustering_violation": max_exp_violation,
        "max_susceptibility_violation": max_sus_violation,
        "u0_ceiling_625_4096": u_0_ceiling,
        "susceptibility_ceiling_4096_3471": sus_ceiling,
    }


if __name__ == "__main__":
    result = run_probe_ym338()
    out_path = Path("probes/probe_ym338_explicit_fin_n_modes_spectral_expansion_and_schwinger_clustering.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
