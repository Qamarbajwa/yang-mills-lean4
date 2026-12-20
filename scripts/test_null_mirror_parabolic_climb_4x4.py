"""0-RNG Verification Script: 4x4 Null-Mirror Parabolic Climb, Stereographic Translation,
ADM Ergosphere Invariance & Thomas-Wigner Hidden Rotation (Bonus Check).

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np

REPORT_PATH = (
    Path(__file__).resolve().parents[1]
    / "reports"
    / "test_null_mirror_parabolic_climb_4x4.json"
)


def householder_g4(v: np.ndarray, g4: np.ndarray) -> np.ndarray:
    """Exact 4x4 quadratic mirror reflection H_v preserving G_4 (H_v^T G_4 H_v = G_4)."""
    denom = float(v @ g4 @ v)
    if abs(denom) < 1e-14:
        raise ZeroDivisionError("Null mirror vector (v^T G_4 v = 0): horizon blowup.")
    return np.eye(4) - 2.0 * np.outer(v, g4 @ v) / denom


def parabolic_null_ladder(alpha: float, k: np.ndarray, e1: np.ndarray, g4: np.ndarray):
    """Build T(alpha) = H_v H_{e1} with v = e1 + (alpha/2) k and nilpotent generator N."""
    v = e1 + 0.5 * alpha * k
    h_e1 = householder_g4(e1, g4)
    h_v = householder_g4(v, g4)
    t_mat = h_v @ h_e1
    n_gen = (np.outer(k, e1) - np.outer(e1, k)) @ g4
    t_exact = np.eye(4) + alpha * n_gen + 0.5 * (alpha ** 2) * (n_gen @ n_gen)
    return h_v, h_e1, t_mat, n_gen, t_exact


def ray_from_stereo(u: float, v: float) -> np.ndarray:
    r2 = u * u + v * v
    return np.array([1.0 + r2, 2.0 * u, 2.0 * v, r2 - 1.0], dtype=np.float64)


def stereo_from_ray(ray: np.ndarray) -> complex:
    t_val = float(ray[0])
    nx, ny, nz = float(ray[1] / t_val), float(ray[2] / t_val), float(ray[3] / t_val)
    return complex(nx / (1.0 - nz), ny / (1.0 - nz))


def boost_axis(axis: int, eta_val: float) -> np.ndarray:
    b = np.eye(4, dtype=np.float64)
    c, s = math.cosh(eta_val), math.sinh(eta_val)
    b[0, 0] = c
    b[axis, axis] = c
    b[0, axis] = s
    b[axis, 0] = s
    return b


def run_suite() -> dict:
    alpha = 1.0
    eta = np.diag([-1.0, 1.0, 1.0, 1.0])
    k = np.array([1.0, 0.0, 0.0, 1.0])
    k_bar = np.array([1.0, 0.0, 0.0, -1.0])
    e1 = np.array([0.0, 1.0, 0.0, 0.0])
    e2 = np.array([0.0, 0.0, 1.0, 0.0])
    u0 = np.array([1.0, 0.0, 0.0, 0.0])

    # 1. Exact mirror algebra & N^3 = 0
    h_v, h_e1, t_mat, n_gen, t_exact = parabolic_null_ladder(alpha, k, e1, eta)
    n3_err = float(np.linalg.norm(n_gen @ n_gen @ n_gen))
    mirror_iso_err = float(np.linalg.norm(h_v.T @ eta @ h_v - eta))
    t_iso_err = float(np.linalg.norm(t_mat.T @ eta @ t_mat - eta))
    exp_match_err = float(np.linalg.norm(t_mat - t_exact))
    k_pin_err = float(np.linalg.norm(t_mat @ k - k))

    # 2. Integer jump ladder T(alpha)^n = T(n*alpha) & quadratic climb toward c
    steps = [0, 1, 2, 5, 10, 50, 100, 1000]
    climb_rows = []
    max_power_rel_err = 0.0
    max_norm_rel_err = 0.0
    max_stereo_err = 0.0

    z0 = complex(0.3, -0.7)
    sky_ray_0 = ray_from_stereo(z0.real, z0.imag)

    for n in steps:
        t_pow = np.linalg.matrix_power(t_mat, n)
        _, _, _, _, t_n_exact = parabolic_null_ladder(n * alpha, k, e1, eta)
        pow_rel = float(np.linalg.norm(t_pow - t_n_exact) / np.linalg.norm(t_n_exact))
        max_power_rel_err = max(max_power_rel_err, pow_rel)

        u_n = t_pow @ u0
        gamma_exact = 1.0 + 0.5 * ((n * alpha) ** 2)
        norm_rel = abs(float(u_n @ eta @ u_n) + 1.0) / (gamma_exact ** 2)
        max_norm_rel_err = max(max_norm_rel_err, norm_rel)

        if n == 0:
            v_over_c = 0.0
            gap_to_c = 1.0
        else:
            root_term = math.sqrt(gamma_exact * gamma_exact - 1.0)
            v_over_c = root_term / gamma_exact
            gap_to_c = 1.0 / (gamma_exact * (gamma_exact + root_term))

        k_bar_n = t_pow @ k_bar
        cos_angle = float(k_bar_n[3] / k_bar_n[0])
        headlight_deg = math.degrees(math.acos(max(-1.0, min(1.0, cos_angle))))

        z_n = stereo_from_ray(t_pow @ sky_ray_0)
        stereo_err = abs(z_n - (z0 + n * alpha)) / max(1.0, abs(z0 + n * alpha))
        max_stereo_err = max(max_stereo_err, stereo_err)

        climb_rows.append(
            {
                "n": n,
                "gamma": gamma_exact,
                "v_over_c": v_over_c,
                "gap_to_c": gap_to_c,
                "headlight_deg_from_k": headlight_deg,
                "pow_rel_err": pow_rel,
                "stereo_rel_err": stereo_err,
            }
        )

    # 3. Local 90-degree sky polarization preservation under T(10*alpha)
    t_10 = np.linalg.matrix_power(t_mat, 10)
    p1_n, p2_n = t_10 @ e1, t_10 @ e2
    ortho_90_err = abs(float(p1_n @ eta @ p2_n))

    # 4. Curved ADM Ergosphere check (N = 1.0, W_0 = I_3, beta = (1.5, 0, 0) -> g_00 = +1.25 > 0)
    s_erg = np.eye(4)
    s_erg[1, 0] = 1.5
    s_inv = np.linalg.inv(s_erg)
    g4_erg = s_erg.T @ eta @ s_erg
    k_erg = s_inv @ k
    e1_erg = s_inv @ e1
    _, _, t_erg, n_erg, t_erg_exact = parabolic_null_ladder(alpha, k_erg, e1_erg, g4_erg)
    erg_g00 = float(g4_erg[0, 0])
    erg_iso_err = float(np.linalg.norm(t_erg.T @ g4_erg @ t_erg - g4_erg))
    erg_exp_err = float(np.linalg.norm(t_erg - t_erg_exact))
    erg_n3_err = float(np.linalg.norm(n_erg @ n_erg @ n_erg))

    # 5. Bonus: Thomas-Wigner hidden rotation K from two non-collinear pure boosts B_y(0.6) B_x(0.6)
    b_x = boost_axis(1, 0.6)
    b_y = boost_axis(2, 0.6)
    b_prod = b_y @ b_x
    # Polar decomposition into pure boost * spatial rotation R_wigner
    u_0 = b_prod[:, 0]
    gam_w = float(u_0[0])
    vec_b = u_0[1:]
    b_pure_inv = np.eye(4, dtype=np.float64)
    b_pure_inv[0, 0] = gam_w
    b_pure_inv[0, 1:] = -vec_b
    b_pure_inv[1:, 0] = -vec_b
    b_pure_inv[1:, 1:] = np.eye(3) + np.outer(vec_b, vec_b) / (gam_w + 1.0)
    r_wigner = (b_pure_inv @ b_prod)[1:, 1:]
    tr_r = float(np.trace(r_wigner))
    wigner_deg = math.degrees(math.acos(max(-1.0, min(1.0, 0.5 * (tr_r - 1.0)))))
    wigner_ortho_err = float(np.linalg.norm(r_wigner.T @ r_wigner - np.eye(3)))

    all_pass = (
        n3_err < 1e-14
        and mirror_iso_err < 1e-14
        and t_iso_err < 1e-14
        and exp_match_err < 1e-14
        and k_pin_err < 1e-14
        and max_power_rel_err < 1e-13
        and max_norm_rel_err < 1e-14
        and max_stereo_err < 1e-13
        and ortho_90_err < 1e-14
        and erg_g00 > 1.0
        and erg_iso_err < 1e-13
        and erg_exp_err < 1e-13
        and erg_n3_err < 1e-13
        and wigner_deg > 1.0
        and wigner_ortho_err < 1e-14
    )

    return {
        "tier": "Tier 1A (verified-finite 4x4 algebra; Tier 2 lock untouched)",
        "all_pass": all_pass,
        "flat_checks": {
            "n3_err": n3_err,
            "mirror_iso_err": mirror_iso_err,
            "t_iso_err": t_iso_err,
            "exp_match_err": exp_match_err,
            "k_pin_err": k_pin_err,
            "max_power_rel_err": max_power_rel_err,
            "max_norm_rel_err": max_norm_rel_err,
            "max_stereo_rel_err": max_stereo_err,
            "ortho_90_err": ortho_90_err,
        },
        "ergosphere_adm_checks": {
            "g00": erg_g00,
            "t_erg_iso_err": erg_iso_err,
            "t_erg_exp_err": erg_exp_err,
            "n_erg_3_err": erg_n3_err,
        },
        "thomas_wigner_check": {
            "boost_rapidity_x": 0.6,
            "boost_rapidity_y": 0.6,
            "wigner_rotation_deg": round(wigner_deg, 6),
            "r_ortho_err": wigner_ortho_err,
        },
        "climb_table": climb_rows,
    }


def main() -> None:
    report = run_suite()
    payload = json.dumps(report, indent=2, sort_keys=True)
    digest = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    report_with_sha = dict(report)
    report_with_sha["sha256"] = digest
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report_with_sha, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"{'n':>6} | {'gamma_n':>10} | {'v / c':>14} | {'(c - v) / c':>12} | {'k_bar -> k (deg)':>16} | {'stereo err':>10}")
    print("-" * 82)
    for row in report["climb_table"]:
        print(
            f"{row['n']:>6} | {row['gamma']:>10.1f} | {row['v_over_c']:>14.12f} | "
            f"{row['gap_to_c']:>12.4e} | {row['headlight_deg_from_k']:>16.6f} | {row['stereo_rel_err']:>10.2e}"
        )
    print("-" * 82)
    print(f"Flat N^3 err = {report['flat_checks']['n3_err']:.2e} | 90-deg sky err = {report['flat_checks']['ortho_90_err']:.2e}")
    print(
        f"Ergosphere g00 = +{report['ergosphere_adm_checks']['g00']:.2f} | "
        f"iso_err = {report['ergosphere_adm_checks']['t_erg_iso_err']:.2e} | N^3 err = {report['ergosphere_adm_checks']['n_erg_3_err']:.2e}"
    )
    print(
        f"Thomas-Wigner rotation (B_y(0.6) B_x(0.6)): {report['thomas_wigner_check']['wigner_rotation_deg']:.6f} deg "
        f"(ortho_err={report['thomas_wigner_check']['r_ortho_err']:.2e})"
    )
    print(f"SHA-256: {digest}")
    assert report["all_pass"], "FAIL: NULL_MIRROR_PARABOLIC_CLIMB_4X4"
    print("PASS: NULL_MIRROR_PARABOLIC_CLIMB_4X4")


if __name__ == "__main__":
    main()
