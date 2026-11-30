#!/usr/bin/env python3
"""
Probe 87 (YM337): Explicit Fin 3 Weyl Vandermonde Measure |Delta(z)|^2 <= ((9 - |Tr U|^2)/3)^3 <= 27
across 5,000 Haar SU(3) matrices, Unique Cartan Clock Peak 27 -> S_ent = ln(27) = 3*ln(3),
and Scalar Center Vanishing J_Weyl = 0.
"""

from __future__ import annotations

import cmath
import json
import math
from pathlib import Path
import numpy as np


def weyl_density_from_eigs(eigs: np.ndarray) -> tuple[float, float]:
    z0, z1, z2 = eigs[0], eigs[1], eigs[2]
    d01_sq = float(abs(z0 - z1) ** 2)
    d12_sq = float(abs(z1 - z2) ** 2)
    d20_sq = float(abs(z2 - z0) ** 2)
    chord_sum = d01_sq + d12_sq + d20_sq
    return d01_sq * d12_sq * d20_sq, chord_sum


def run_probe_ym337() -> dict:
    rng = np.random.default_rng(20260337)

    max_chord_id_err = 0.0
    max_weyl_density = 0.0
    min_weyl_density = float("inf")
    max_env_violation = 0.0

    for _ in range(5000):
        Z = rng.standard_normal((3, 3)) + 1j * rng.standard_normal((3, 3))
        Q, R = np.linalg.qr(Z)
        Q = Q * np.diag(R) / np.abs(np.diag(R))
        U = Q / (np.linalg.det(Q) ** (1.0 / 3.0))

        eigs = np.linalg.eigvals(U)
        tr_sq = float(abs(np.sum(eigs)) ** 2)
        j_weyl, chord_sum = weyl_density_from_eigs(eigs)
        env = ((9.0 - tr_sq) / 3.0) ** 3

        max_chord_id_err = max(max_chord_id_err, abs(chord_sum - (9.0 - tr_sq)))
        max_weyl_density = max(max_weyl_density, j_weyl)
        min_weyl_density = min(min_weyl_density, j_weyl)
        max_env_violation = max(max_env_violation, j_weyl - env)

    # Cartan clock matrix peak = 27 and S_ent = ln(27) = 3 * ln(3)
    omega = cmath.exp(2j * math.pi / 3.0)
    cartan_eigs = np.array([1.0 + 0j, omega, omega ** 2])
    j_cartan, chord_cartan = weyl_density_from_eigs(cartan_eigs)
    s_ent_cartan = math.log(j_cartan)
    three_ln3 = 3.0 * math.log(3.0)

    # Scalar center matrix omega * I_3 has J_Weyl = 0
    scalar_eigs = np.array([omega, omega, omega])
    j_scalar, chord_scalar = weyl_density_from_eigs(scalar_eigs)

    all_checks_pass = (
        max_chord_id_err < 1e-13
        and max_env_violation < 1e-13
        and min_weyl_density >= 0.0
        and max_weyl_density <= 27.0 + 1e-12
        and abs(chord_cartan - 9.0) < 1e-14
        and abs(j_cartan - 27.0) < 1e-13
        and abs(s_ent_cartan - three_ln3) < 1e-14
        and abs(chord_scalar) < 1e-14
        and abs(j_scalar) < 1e-28
    )

    return {
        "certificate": "YM337_ExplicitFin3WeylVandermondeMeasure27PeakAndLog27EntropyDerivationCert",
        "probe": "Probe 87",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "haar_su3_samples": 5000,
        "max_chord_sum_identity_err": max_chord_id_err,
        "max_weyl_envelope_violation": max_env_violation,
        "min_observed_weyl_density": min_weyl_density,
        "max_observed_weyl_density": max_weyl_density,
        "cartan_clock_chord_sum": chord_cartan,
        "cartan_clock_weyl_peak": j_cartan,
        "cartan_log27_entropy": s_ent_cartan,
        "three_ln3": three_ln3,
        "scalar_center_weyl_density": j_scalar,
    }


if __name__ == "__main__":
    result = run_probe_ym337()
    out_path = Path("probes/probe_ym337_explicit_fin3_weyl_vandermonde_27_peak_and_log27_entropy.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
