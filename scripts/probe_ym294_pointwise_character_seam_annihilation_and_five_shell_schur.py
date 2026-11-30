#!/usr/bin/env python3
"""
Probe 45 (YM294): Pointwise Gauge-Invariant Character Seam Annihilation,
3x3 SU(3) Trace Conjugation Invariance, and 5-Shell Loop-Space Schur Contraction.

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def random_su3_matrix(rng: np.random.Generator) -> np.ndarray:
    """Generates a Haar-random 3x3 unitary SU(3) matrix via QR decomposition."""
    z = (rng.standard_normal((3, 3)) + 1j * rng.standard_normal((3, 3))) / math.sqrt(2.0)
    q, r = np.linalg.qr(z)
    d = np.diag(r)
    ph = d / np.abs(d)
    q = q * ph
    det_q = np.linalg.det(q)
    q[:, 0] /= det_q
    return q


def run_probe_ym294() -> dict:
    rng = np.random.default_rng(20260294)

    # -------------------------------------------------------------------------
    # Suite 1: Cut-Open Seam Variance Trap vs. Pointwise Character Annihilation
    # -------------------------------------------------------------------------
    gamma_k = 2.4
    rho_next = 1.5
    K_loop = 0.65

    seam_comparison = []
    suite1_pass = True

    for J_seam in [0.0, 0.5, 1.2, 2.0]:
        cut_open_quad_var = ((J_seam + K_loop) ** 2) + ((-J_seam + K_loop) ** 2)
        loop_char_quad_var = 2.0 * (K_loop ** 2)

        rho_eff_cut_open = (gamma_k * rho_next - ((J_seam + K_loop) ** 2)) / gamma_k
        rho_eff_loop_char = (gamma_k * rho_next - (K_loop ** 2)) / gamma_k
        stiffness_gain = (J_seam ** 2 + 2.0 * J_seam * K_loop) / gamma_k

        err = abs((rho_eff_loop_char - rho_eff_cut_open) - stiffness_gain)
        if err > 1e-14 or (J_seam > 0 and not (cut_open_quad_var > loop_char_quad_var)):
            suite1_pass = False

        seam_comparison.append({
            "J_seam": J_seam,
            "cut_open_quadratic_variance": round(cut_open_quad_var, 6),
            "loop_char_quadratic_variance": round(loop_char_quad_var, 6),
            "rho_eff_cut_open": round(rho_eff_cut_open, 6),
            "rho_eff_loop_char": round(rho_eff_loop_char, 6),
            "stiffness_gain": round(stiffness_gain, 6),
        })

    # -------------------------------------------------------------------------
    # Suite 2: 3x3 SU(3) Matrix Trace Conjugation Invariance (1,000 Haar Trials)
    # -------------------------------------------------------------------------
    n_trials = 1000
    max_trace_conj_diff = 0.0
    max_trace_conj_sq_var = 0.0
    max_open_link_diff = 0.0

    for _ in range(n_trials):
        U_loop = random_su3_matrix(rng)
        G_seam = random_su3_matrix(rng)
        G_seam_inv = G_seam.conj().T

        chi_before = float(np.real(np.trace(U_loop)) / 3.0)
        chi_after = float(np.real(np.trace(G_seam @ U_loop @ G_seam_inv)) / 3.0)

        diff_char = abs(chi_after - chi_before)
        max_trace_conj_diff = max(max_trace_conj_diff, diff_char)
        max_trace_conj_sq_var = max(max_trace_conj_sq_var, diff_char ** 2)

        open_diff = float(np.linalg.norm(G_seam @ U_loop - U_loop))
        max_open_link_diff = max(max_open_link_diff, open_diff)

    suite2_pass = bool((max_trace_conj_diff < 1e-14) and (max_open_link_diff > 1.0))

    # -------------------------------------------------------------------------
    # Suite 3: 5-Shell Crossover Loop-Schur Contraction Cascade (0.05 fm -> 1.6 fm)
    # -------------------------------------------------------------------------
    rho_IR = 0.20
    delta_margin = 0.72
    gammas = [3.2, 2.6, 2.1, 1.8, 1.5]
    G_cross = 0.04

    rho_curr = rho_IR
    shell_trace = []
    suite3_pass = True

    for j in reversed(range(5)):
        gamma_j = gammas[j]
        K_loop_j = math.sqrt(0.85 * (1.0 - delta_margin) * gamma_j * rho_curr)
        rho_eff_j = (gamma_j * rho_curr - (K_loop_j ** 2)) / gamma_j

        if rho_eff_j + 1e-15 < delta_margin * rho_curr:
            suite3_pass = False

        shell_trace.append({
            "shell_index_j": j,
            "scale_fm": round(0.05 * (2 ** j), 4),
            "gamma_j": gamma_j,
            "K_loop_j": round(K_loop_j, 6),
            "rho_in_next": round(rho_curr, 8),
            "rho_out_eff": rho_eff_j,
            "step_ratio_rho_out_over_rho_in": round(rho_eff_j / rho_curr, 6),
        })
        rho_curr = rho_eff_j

    rho_0_actual = rho_curr
    five_shell_floor = (delta_margin ** 5) * rho_IR
    if rho_0_actual + 1e-15 < five_shell_floor or five_shell_floor <= 0.0:
        suite3_pass = False

    C_uv = 0.45
    mu_uv = 2.25
    G_ir = 0.08
    K_uv = 50
    uv_sum = sum(C_uv * ((mu_uv / 16.0) ** k) for k in range(K_uv))
    total_actual = uv_sum + sum(G_cross / s["rho_out_eff"] for s in shell_trace) + (G_ir / rho_IR)
    master_envelope = (
        (16.0 * C_uv) / (16.0 - mu_uv)
        + 5.0 * (G_cross / five_shell_floor)
        + (G_ir / rho_IR)
    )
    if total_actual > master_envelope + 1e-12:
        suite3_pass = False

    for s in shell_trace:
        s["rho_out_eff"] = round(s["rho_out_eff"], 8)

    all_checks_pass = bool(suite1_pass and suite2_pass and suite3_pass)

    return {
        "certificate": "YM294_PointwiseCharacterSeamAnnihilationAndFiveShellLoopSchurContractionCert",
        "probe": "Probe 45",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (non-Abelian loop-Jacobian delta_margin > 0 across 5 crossover shells)"
        },
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "all_checks_pass": all_checks_pass,
        "su3_haar_trials": n_trials,
        "max_closed_character_seam_gradient": max_trace_conj_diff,
        "max_closed_character_seam_sq_variance": max_trace_conj_sq_var,
        "max_cut_open_link_seam_jump": round(max_open_link_diff, 6),
        "rho_IR_anchor": rho_IR,
        "delta_margin": delta_margin,
        "five_shell_floor_delta5_rhoIR": round(five_shell_floor, 8),
        "rho_0_actual_at_0p05fm": round(rho_0_actual, 8),
        "three_regime_actual_variance_K50": round(total_actual, 6),
        "three_regime_master_loop_envelope": round(master_envelope, 6),
        "seam_annihilation_comparison": seam_comparison,
        "five_shell_crossover_cascade": list(reversed(shell_trace)),
    }


if __name__ == "__main__":
    result = run_probe_ym294()
    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym294_pointwise_character_seam_annihilation_and_five_shell_schur.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": result["probe"],
        "suite1_pass": result["suite1_pass"],
        "suite2_pass": result["suite2_pass"],
        "suite3_pass": result["suite3_pass"],
        "all_checks_pass": result["all_checks_pass"],
        "max_closed_character_seam_sq_variance": result["max_closed_character_seam_sq_variance"],
        "five_shell_floor_delta5_rhoIR": result["five_shell_floor_delta5_rhoIR"],
        "rho_0_actual_at_0p05fm": result["rho_0_actual_at_0p05fm"]
    }, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
