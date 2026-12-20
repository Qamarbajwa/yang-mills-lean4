"""0-RNG Verification Script: Unified K * A * N Iwasawa Decomposition,
Exact Rational Thomas-Wigner (9, 40, 41), Parabolic Null-Mirror Climb,
Outcome 1 (Conformal Scale vs Unit-1 Clock) & Outcome 2 (Cayley-Klein Triad).

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

import hashlib
import json
import math
from pathlib import Path

import numpy as np

ETA = np.diag([-1.0, 1.0, 1.0, 1.0])
REPORT_PATH = (
    Path(__file__).resolve().parents[1]
    / "reports"
    / "test_unified_kan_unit_hyperboloid_4x4.json"
)


def householder_g4(v: np.ndarray, g4: np.ndarray) -> np.ndarray:
    """Exact 4x4 quadratic mirror reflection H_v preserving G_4 (H_v^T G_4 H_v = G_4)."""
    denom = float(v @ g4 @ v)
    if abs(denom) < 1e-14:
        raise ZeroDivisionError("Null mirror vector (v^T G_4 v = 0): horizon blowup.")
    return np.eye(4) - 2.0 * np.outer(v, g4 @ v) / denom


def null_generator(k: np.ndarray, e_perp: np.ndarray, g4: np.ndarray) -> np.ndarray:
    """Nilpotent parabolic generator N = (k e^T - e k^T) G_4 satisfying N^3 = 0."""
    return (np.outer(k, e_perp) - np.outer(e_perp, k)) @ g4


def parabolic_null_ladder(alpha: float, k: np.ndarray, e_perp: np.ndarray, g4: np.ndarray):
    """Build T(alpha) = H_v H_e with v = e + (alpha/2) k and exact quadratic exponential."""
    v = e_perp + 0.5 * alpha * k
    h_e = householder_g4(e_perp, g4)
    h_v = householder_g4(v, g4)
    t_mat = h_v @ h_e
    n_gen = null_generator(k, e_perp, g4)
    t_exact = np.eye(4) + alpha * n_gen + 0.5 * (alpha ** 2) * (n_gen @ n_gen)
    return h_v, h_e, t_mat, n_gen, t_exact


def boost_axis(axis: int, beta: float) -> np.ndarray:
    """Pure 4x4 Lorentz boost along spatial axis in {1, 2, 3}."""
    gamma = 1.0 / math.sqrt(1.0 - beta * beta)
    b = np.eye(4)
    b[0, 0] = gamma
    b[axis, axis] = gamma
    b[0, axis] = gamma * beta
    b[axis, 0] = gamma * beta
    return b


def pure_boost_vec(v_vec: np.ndarray) -> np.ndarray:
    """Pure symmetric 4x4 Lorentz boost for 3-velocity v_vec (|v| < 1)."""
    v2 = float(np.dot(v_vec, v_vec))
    if v2 < 1e-30:
        return np.eye(4)
    gamma = 1.0 / math.sqrt(1.0 - v2)
    b = np.eye(4)
    b[0, 0] = gamma
    b[0, 1:] = gamma * v_vec
    b[1:, 0] = gamma * v_vec
    b[1:, 1:] = np.eye(3) + (gamma * gamma / (gamma + 1.0)) * np.outer(v_vec, v_vec)
    return b


def rot3_to_4(r3: np.ndarray) -> np.ndarray:
    m = np.eye(4)
    m[1:, 1:] = r3
    return m


def rotation_z_to_unit(n_vec: np.ndarray) -> np.ndarray:
    """Exact deterministic SO(3) rotation mapping e_z = (0,0,1) -> unit vector n_vec."""
    ez = np.array([0.0, 0.0, 1.0])
    c = float(np.dot(ez, n_vec))
    if c > 1.0 - 1e-14:
        return np.eye(3)
    if c < -1.0 + 1e-14:
        return np.diag([1.0, -1.0, -1.0])
    axis = np.cross(ez, n_vec)
    s = float(np.linalg.norm(axis))
    u = axis / s
    ux = np.array([[0.0, -u[2], u[1]], [u[2], 0.0, -u[0]], [-u[1], u[0], 0.0]])
    return np.eye(3) + s * ux + (1.0 - c) * (ux @ ux)


def iwasawa_kan_decompose(m: np.ndarray):
    """Exact closed-form Iwasawa decomposition M = K * A * N in SO+(3,1)."""
    k = np.array([1.0, 0.0, 0.0, 1.0])
    e1 = np.array([0.0, 1.0, 0.0, 0.0])
    e2 = np.array([0.0, 0.0, 1.0, 0.0])

    mk = m @ k
    scale = float(mk[0])
    eta_rap = math.log(scale)
    n_dir = mk[1:] / scale

    k1_3 = rotation_z_to_unit(n_dir)
    k1 = rot3_to_4(k1_3)
    a_mat = boost_axis(3, math.tanh(eta_rap))
    a_inv = boost_axis(3, -math.tanh(eta_rap))

    r1 = a_inv @ k1.T @ m
    alpha1 = float((r1 @ e1)[0])
    alpha2 = float((r1 @ e2)[0])

    cos_psi = float(r1[1, 1])
    sin_psi = float(r1[2, 1])
    kz_3 = np.array([[cos_psi, -sin_psi, 0.0], [sin_psi, cos_psi, 0.0], [0.0, 0.0, 1.0]])
    k_mat = rot3_to_4(k1_3 @ kz_3)

    _, _, t1, _, _ = parabolic_null_ladder(alpha1, k, e1, ETA)
    _, _, t2, _, _ = parabolic_null_ladder(alpha2, k, e2, ETA)
    n_mat = t1 @ t2
    return k_mat, a_mat, n_mat, {"eta": eta_rap, "alpha1": alpha1, "alpha2": alpha2, "psi": math.atan2(sin_psi, cos_psi)}


def ray_from_stereo(u: float, v: float) -> np.ndarray:
    r2 = u * u + v * v
    return np.array([1.0 + r2, 2.0 * u, 2.0 * v, r2 - 1.0], dtype=np.float64)


def stereo_from_ray(ray: np.ndarray) -> complex:
    t_val = float(ray[0])
    nx, ny, nz = float(ray[1] / t_val), float(ray[2] / t_val), float(ray[3] / t_val)
    return complex(nx / (1.0 - nz), ny / (1.0 - nz))


def run_suite() -> dict:
    alpha = 1.0
    k = np.array([1.0, 0.0, 0.0, 1.0])
    k_bar = np.array([1.0, 0.0, 0.0, -1.0])
    e1 = np.array([0.0, 1.0, 0.0, 0.0])
    e2 = np.array([0.0, 0.0, 1.0, 0.0])
    u0 = np.array([1.0, 0.0, 0.0, 0.0])

    # 1. Parabolic null-mirror climb (N^3 = 0, T(alpha)^n = T(n*alpha), z -> z + n*alpha)
    _, _, t_mat, n_gen, t_exact = parabolic_null_ladder(alpha, k, e1, ETA)
    n3_err = float(np.linalg.norm(n_gen @ n_gen @ n_gen))
    t_iso_err = float(np.linalg.norm(t_mat.T @ ETA @ t_mat - ETA))
    exp_match_err = float(np.linalg.norm(t_mat - t_exact))
    k_pin_err = float(np.linalg.norm(t_mat @ k - k))

    z0 = complex(0.3, -0.7)
    sky_ray_0 = ray_from_stereo(z0.real, z0.imag)
    climb_rows = []
    max_pow_rel = 0.0
    max_unit_rel = 0.0
    max_stereo_rel = 0.0

    for n in [0, 1, 2, 5, 10, 50, 100, 1000]:
        t_pow = np.linalg.matrix_power(t_mat, n)
        _, _, _, _, t_n_exact = parabolic_null_ladder(n * alpha, k, e1, ETA)
        pow_rel = float(np.linalg.norm(t_pow - t_n_exact) / np.linalg.norm(t_n_exact))
        max_pow_rel = max(max_pow_rel, pow_rel)

        u_n = t_pow @ u0
        gamma_n = 1.0 + 0.5 * ((n * alpha) ** 2)
        unit_rel = abs(float(u_n @ ETA @ u_n) + 1.0) / (gamma_n ** 2)
        max_unit_rel = max(max_unit_rel, unit_rel)

        if n == 0:
            v_over_c, gap_to_c = 0.0, 1.0
        else:
            root_term = math.sqrt(gamma_n * gamma_n - 1.0)
            v_over_c = root_term / gamma_n
            gap_to_c = 1.0 / (gamma_n * (gamma_n + root_term))

        k_bar_n = t_pow @ k_bar
        headlight_deg = math.degrees(math.acos(max(-1.0, min(1.0, float(k_bar_n[3] / k_bar_n[0])))))
        z_n = stereo_from_ray(t_pow @ sky_ray_0)
        stereo_rel = abs(z_n - (z0 + n * alpha)) / max(1.0, abs(z0 + n * alpha))
        max_stereo_rel = max(max_stereo_rel, stereo_rel)

        climb_rows.append({
            "n": n,
            "gamma": gamma_n,
            "v_over_c": v_over_c,
            "gap_to_c": gap_to_c,
            "headlight_deg_from_k": headlight_deg,
            "stereo_rel_err": stereo_rel,
        })

    # 2. Curved ADM Ergosphere check (g_00 = +1.25 > 0)
    s_erg = np.eye(4)
    s_erg[1, 0] = 1.5
    s_inv = np.linalg.inv(s_erg)
    g4_erg = s_erg.T @ ETA @ s_erg
    _, _, t_erg, n_erg, t_erg_exact = parabolic_null_ladder(alpha, s_inv @ k, s_inv @ e1, g4_erg)
    erg_iso_err = float(np.linalg.norm(t_erg.T @ g4_erg @ t_erg - g4_erg))
    erg_exp_err = float(np.linalg.norm(t_erg - t_erg_exact))
    erg_n3_err = float(np.linalg.norm(n_erg @ n_erg @ n_erg))

    # 3. Exact rational Thomas-Wigner precession: B_y(0.6) * B_x(0.6) -> cos = 40/41, sin = 9/41
    m_tw = boost_axis(2, 0.6) @ boost_axis(1, 0.6)
    u_tw = m_tw @ u0
    v_eff = u_tw[1:] / u_tw[0]
    r_tw = pure_boost_vec(-v_eff) @ m_tw
    tw_cos = float(r_tw[1, 1])
    tw_sin = float(r_tw[2, 1])
    tw_deg = math.degrees(math.atan2(tw_sin, tw_cos))
    tw_cos_err = abs(tw_cos - 40.0 / 41.0)
    tw_sin_err = abs(tw_sin - 9.0 / 41.0)
    tw_so3_err = float(np.linalg.norm(r_tw[1:, 1:].T @ r_tw[1:, 1:] - np.eye(3)))
    tw_time_block_err = float(np.linalg.norm(r_tw[0, 1:]) + np.linalg.norm(r_tw[1:, 0]) + abs(r_tw[0, 0] - 1.0))

    # 4. Exact closed-form K * A * N Iwasawa factorization of a composite transform
    m_comp = m_tw @ t_mat @ boost_axis(3, -0.35)
    k_fac, a_fac, n_fac, kan_params = iwasawa_kan_decompose(m_comp)
    kan_recon_err = float(np.linalg.norm(k_fac @ a_fac @ n_fac - m_comp))
    kan_k_so3_err = float(np.linalg.norm(k_fac[1:, 1:].T @ k_fac[1:, 1:] - np.eye(3)))
    kan_u_unit_err = abs(float((m_comp @ u0) @ ETA @ (m_comp @ u0)) + 1.0)
    kan_k_null_err = abs(float((m_comp @ sky_ray_0) @ ETA @ (m_comp @ sky_ray_0)))

    # 5. Outcome 1 (conformal scale vs unit-1 clock) + Outcome 2 (Cayley-Klein triad)
    omega = 2.5
    g4_scaled = (omega ** 2) * ETA
    conformal_light_err = abs(float(sky_ray_0 @ g4_scaled @ sky_ray_0))
    clock_scale_value = float(u0 @ g4_scaled @ u0)
    ck_s3 = float(np.array([0.5, 0.5, 0.5, 0.5]) @ np.eye(4) @ np.array([0.5, 0.5, 0.5, 0.5]))
    ck_h3 = float(u0 @ ETA @ u0)
    ck_flat_s3_pivot = (1.0 - 2.0 * 0.5) * (1.0 + 0.5) / (1.0 - 0.5)

    all_pass = (
        n3_err < 1e-14
        and t_iso_err < 1e-14
        and exp_match_err < 1e-14
        and k_pin_err < 1e-14
        and max_pow_rel < 1e-13
        and max_unit_rel < 1e-14
        and max_stereo_rel < 1e-11
        and erg_iso_err < 1e-13
        and erg_exp_err < 1e-13
        and erg_n3_err < 1e-13
        and tw_cos_err < 1e-15
        and tw_sin_err < 1e-15
        and tw_so3_err < 1e-14
        and tw_time_block_err < 1e-14
        and kan_recon_err < 1e-13
        and kan_k_so3_err < 1e-14
        and kan_u_unit_err < 1e-13
        and kan_k_null_err < 1e-13
        and conformal_light_err < 1e-14
        and abs(clock_scale_value + omega ** 2) < 1e-14
        and abs(ck_s3 - 1.0) < 1e-15
        and abs(ck_h3 + 1.0) < 1e-15
        and abs(ck_flat_s3_pivot) < 1e-15
    )

    return {
        "tier": "Tier 1A (verified-finite 4x4 algebra; Tier 2 lock untouched)",
        "all_pass": all_pass,
        "parabolic_null_climb": {
            "n3_err": n3_err,
            "t_iso_err": t_iso_err,
            "exp_match_err": exp_match_err,
            "k_pin_err": k_pin_err,
            "max_pow_rel_err": max_pow_rel,
            "max_unit_rel_err": max_unit_rel,
            "max_stereo_rel_err": max_stereo_rel,
            "ergosphere_g00": float(g4_erg[0, 0]),
            "erg_iso_err": erg_iso_err,
            "erg_exp_err": erg_exp_err,
            "erg_n3_err": erg_n3_err,
            "climb_table": climb_rows,
        },
        "thomas_wigner_9_40_41": {
            "beta_x": 0.6,
            "beta_y": 0.6,
            "cos_theta_w": tw_cos,
            "sin_theta_w": tw_sin,
            "theta_w_deg": tw_deg,
            "exact_40_over_41_err": tw_cos_err,
            "exact_9_over_41_err": tw_sin_err,
            "so3_err": tw_so3_err,
            "time_block_err": tw_time_block_err,
        },
        "iwasawa_kan_closure": {
            "kan_recon_err": kan_recon_err,
            "k_so3_err": kan_k_so3_err,
            "unit_hyperboloid_err": kan_u_unit_err,
            "null_cone_err": kan_k_null_err,
            "params": kan_params,
        },
        "outcome_1_and_2_checks": {
            "omega": omega,
            "conformal_light_err": conformal_light_err,
            "clock_scaled_norm": clock_scale_value,
            "cayley_klein_s3": ck_s3,
            "cayley_klein_flat_60deg": ck_flat_s3_pivot,
            "cayley_klein_h3": ck_h3,
        },
    }


if __name__ == "__main__":
    report = run_suite()
    payload = json.dumps(report, indent=2, sort_keys=True)
    digest = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    report_saved = dict(report)
    report_saved["sha256"] = digest
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report_saved, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"{'n':>6} | {'gamma_n':>10} | {'v / c':>14} | {'(c - v) / c':>12} | {'k_bar -> k (deg)':>16} | {'stereo err':>10}")
    print("-" * 82)
    for row in report["parabolic_null_climb"]["climb_table"]:
        print(
            f"{row['n']:>6} | {row['gamma']:>10.1f} | {row['v_over_c']:>14.12f} | "
            f"{row['gap_to_c']:>12.4e} | {row['headlight_deg_from_k']:>16.6f} | {row['stereo_rel_err']:>10.2e}"
        )

    tw = report["thomas_wigner_9_40_41"]
    kan = report["iwasawa_kan_closure"]
    o12 = report["outcome_1_and_2_checks"]
    print("-" * 82)
    print(f"Thomas-Wigner (0.6c x 0.6c): theta_W = {tw['theta_w_deg']:.6f} deg | cos err (40/41) = {tw['exact_40_over_41_err']:.2e} | sin err (9/41) = {tw['exact_9_over_41_err']:.2e}")
    print(f"Iwasawa K*A*N Recon Err    : {kan['kan_recon_err']:.2e} | unit_err = {kan['unit_hyperboloid_err']:.2e} | null_err = {kan['null_cone_err']:.2e}")
    print(f"Conformal vs Clock (W=2.5) : light_err = {o12['conformal_light_err']:.2e} | scaled_clock = {o12['clock_scaled_norm']:.2f} (not -1)")
    print(f"SHA-256: {digest}")
    assert report["all_pass"], "FAIL: UNIFIED_KAN_UNIT_HYPERBOLOID_4X4"
    print("PASS: UNIFIED_KAN_UNIT_HYPERBOLOID_4X4")
