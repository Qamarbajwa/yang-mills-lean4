#!/usr/bin/env python3
"""
Probe 81 (YM331): Explicit 9-State Tensor Product Adjoint Trace (U kron U^dag)
and Fin 3 Cartan Clock Matrix vs. Scalar Center Matrix across 3,000 Haar SU(3) matrices.
"""

from __future__ import annotations

import cmath
import json
import math
from pathlib import Path
import numpy as np


def run_probe_ym331() -> dict:
    rng = np.random.default_rng(20260331)

    max_imag_tensor_trace_err = 0.0
    max_real_factorization_err = 0.0
    max_su3_adj_match_err = 0.0

    for _ in range(3000):
        Z = rng.standard_normal((3, 3)) + 1j * rng.standard_normal((3, 3))
        Q, R = np.linalg.qr(Z)
        Q = Q * np.diag(R) / np.abs(np.diag(R))
        U = Q / (np.linalg.det(Q) ** (1.0 / 3.0))

        tensor_9 = np.kron(U, U.conj())
        tr_tensor_9 = complex(np.trace(tensor_9))
        tr_U = complex(np.trace(U))
        re_sum = tr_U.real
        im_sum = tr_U.imag

        max_imag_tensor_trace_err = max(max_imag_tensor_trace_err, abs(tr_tensor_9.imag))
        max_real_factorization_err = max(
            max_real_factorization_err,
            abs(tr_tensor_9.real - (re_sum ** 2 + im_sum ** 2)),
        )

        # Also check Hermitian / real-trace U (or |chi_3|^2 generalization)
        chi8_tensor = (tr_tensor_9.real - 1.0) / 8.0
        chi8_abs_sq = (9.0 * ((abs(tr_U) / 3.0) ** 2) - 1.0) / 8.0
        max_su3_adj_match_err = max(max_su3_adj_match_err, abs(chi8_tensor - chi8_abs_sq))

    # Explicit Fin 3 Cartan clock matrix vs scalar center matrix
    omega = cmath.exp(2j * math.pi / 3.0)
    U_cartan = np.diag([1.0 + 0j, omega, omega ** 2])
    U_scalar = omega * np.eye(3, dtype=complex)

    unitarity_err = float(np.max(np.abs(U_cartan @ U_cartan.conj().T - np.eye(3))))
    cube_err = float(np.max(np.abs((U_cartan @ U_cartan @ U_cartan) - np.eye(3))))

    tr9_cartan = float(np.real(np.trace(np.kron(U_cartan, U_cartan.conj()))))
    chi8_cartan = (tr9_cartan - 1.0) / 8.0

    tr9_scalar = float(np.real(np.trace(np.kron(U_scalar, U_scalar.conj()))))
    chi8_scalar = (tr9_scalar - 1.0) / 8.0

    all_checks_pass = (
        max_imag_tensor_trace_err < 1e-13
        and max_real_factorization_err < 1e-13
        and max_su3_adj_match_err < 1e-13
        and unitarity_err < 1e-14
        and cube_err < 1e-14
        and abs(tr9_cartan) < 1e-14
        and abs(chi8_cartan - (-0.125)) < 1e-14
        and abs(tr9_scalar - 9.0) < 1e-14
        and abs(chi8_scalar - 1.0) < 1e-14
    )

    return {
        "certificate": "YM331_Explicit9StateTensorProductAdjointTraceAndFin3CartanClockMatrixCert",
        "probe": "Probe 81",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "su3_samples": 3000,
        "max_imag_tensor_trace_err": max_imag_tensor_trace_err,
        "max_real_factorization_err": max_real_factorization_err,
        "max_su3_adj_match_err": max_su3_adj_match_err,
        "cartan_matrix_unitarity_err": unitarity_err,
        "cartan_matrix_cube_identity_err": cube_err,
        "cartan_9state_trace": tr9_cartan,
        "cartan_adjoint_character": chi8_cartan,
        "scalar_9state_trace": tr9_scalar,
        "scalar_adjoint_character": chi8_scalar,
    }


if __name__ == "__main__":
    result = run_probe_ym331()
    out_path = Path("probes/probe_ym331_explicit_9state_tensor_adjoint_trace_and_fin3_cartan_matrix.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
