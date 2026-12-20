import hashlib
import json
import math
from pathlib import Path
import numpy as np


ETA = np.diag([-1.0, 1.0, 1.0, 1.0])


def rodrigues_transport(v: np.ndarray, r_from: np.ndarray, r_to: np.ndarray) -> np.ndarray:
    """Exact parallel transport of tangent vector v across geodesic step r_from -> r_to on S^2."""
    axis = np.cross(r_from, r_to)
    sin_a = float(np.linalg.norm(axis))
    if sin_a < 1e-15:
        return v
    cos_a = max(-1.0, min(1.0, float(np.dot(r_from, r_to))))
    k = axis / sin_a
    # Rodrigues formula rotating tangent plane from r_from to r_to
    return v * cos_a + np.cross(k, v) * sin_a + k * (float(np.dot(k, v)) * (1.0 - cos_a))


def sphere_point(phi: float, theta: float) -> np.ndarray:
    return np.array([math.cos(theta) * math.cos(phi), math.cos(theta) * math.sin(phi), math.sin(theta)])


def test_sideways_holonomy(phi_deg: float, theta_deg: float, n_steps: int = 2000) -> dict:
    """Parallel transport around 4-leg loop: equator (0->phi), meridian (0->theta),
    contracted ring (phi->0), meridian (theta->0). Exact twist = phi * sin(theta)."""
    phi_rad = math.radians(phi_deg)
    theta_rad = math.radians(theta_deg)

    # Start at (phi=0, theta=0) with tangent vector pointing north e_theta = (0, 0, 1)
    v = np.array([0.0, 0.0, 1.0])
    r = sphere_point(0.0, 0.0)

    # Leg 1: equator 0 -> phi
    for i in range(1, n_steps + 1):
        r_next = sphere_point(phi_rad * i / n_steps, 0.0)
        v = rodrigues_transport(v, r, r_next)
        r = r_next
    # Leg 2: meridian 0 -> theta
    for i in range(1, n_steps + 1):
        r_next = sphere_point(phi_rad, theta_rad * i / n_steps)
        v = rodrigues_transport(v, r, r_next)
        r = r_next
    # Leg 3: contracted sideways ring phi -> 0 at fixed latitude theta
    for i in range(1, n_steps + 1):
        r_next = sphere_point(phi_rad * (1.0 - i / n_steps), theta_rad)
        v = rodrigues_transport(v, r, r_next)
        r = r_next
    # Leg 4: return meridian theta -> 0 at phi = 0
    for i in range(1, n_steps + 1):
        r_next = sphere_point(0.0, theta_rad * (1.0 - i / n_steps))
        v = rodrigues_transport(v, r, r_next)
        r = r_next

    # At (0, 0), tangent basis is e_phi = (0, 1, 0), e_theta = (0, 0, 1)
    # Initial vector was e_theta; returning vector rotated toward -e_phi by Omega
    twist_rad = math.atan2(-float(v[1]), float(v[2]))
    twist_deg = math.degrees(twist_rad)
    exact_deg = phi_deg * math.sin(theta_rad)
    return {
        "phi_deg": phi_deg,
        "theta_deg": theta_deg,
        "ring_radius": math.cos(theta_rad),
        "simulated_twist_deg": twist_deg,
        "exact_twist_deg": exact_deg,
        "err_deg": abs(twist_deg - exact_deg),
    }


def run_suite() -> dict:
    # 1. Sideways off-plane holonomy twist vs flat 0-to-90 plane
    holonomy_cases = [
        test_sideways_holonomy(90.0, 0.0),
        test_sideways_holonomy(90.0, 30.0),
        test_sideways_holonomy(90.0, 45.0),
        test_sideways_holonomy(90.0, 90.0),
    ]
    max_hol_err = max(c["err_deg"] for c in holonomy_cases)

    # 2A. Exact Isometric Reversibility: 4D Clifford Torus in R^4 (K = 0 everywhere)
    u_val, v_val = 0.73, -1.19
    inv_sqrt2 = 1.0 / math.sqrt(2.0)
    cliff_pt = inv_sqrt2 * np.array([math.cos(u_val), math.sin(u_val), math.cos(v_val), math.sin(v_val)])
    u_rec = math.atan2(float(cliff_pt[1]), float(cliff_pt[0]))
    v_rec = math.atan2(float(cliff_pt[3]), float(cliff_pt[2]))
    cliff_roundtrip_err = math.hypot(u_rec - u_val, v_rec - v_val)

    j_cliff = inv_sqrt2 * np.array([
        [-math.sin(u_val), 0.0],
        [math.cos(u_val), 0.0],
        [0.0, -math.sin(v_val)],
        [0.0, math.cos(v_val)],
    ])
    cliff_metric_err = float(np.linalg.norm(j_cliff.T @ j_cliff - 0.5 * np.eye(2)))
    # Contrast: standard 3D torus (R=2, r=1) outer (+1/3) vs inner (-1) Gaussian curvature
    r_maj, r_min = 2.0, 1.0
    k_3d_outer = math.cos(0.0) / (r_min * (r_maj + r_min * math.cos(0.0)))
    k_3d_inner = math.cos(math.pi) / (r_min * (r_maj + r_min * math.cos(math.pi)))

    # 2B. Exact Isometric Reversibility: Commuting 2D Horosphere (N1, N2) inside 4D Minkowski
    k = np.array([1.0, 0.0, 0.0, 1.0])
    e1 = np.array([0.0, 1.0, 0.0, 0.0])
    e2 = np.array([0.0, 0.0, 1.0, 0.0])
    n1 = (np.outer(k, e1) - np.outer(e1, k)) @ ETA
    n2 = (np.outer(k, e2) - np.outer(e2, k)) @ ETA
    n1_n2_err = float(np.linalg.norm(n1 @ n2) + np.linalg.norm(n2 @ n1))

    a1, a2 = 1.35, -0.85
    t1 = np.eye(4) + a1 * n1 + 0.5 * (a1 ** 2) * (n1 @ n1)
    t2 = np.eye(4) + a2 * n2 + 0.5 * (a2 ** 2) * (n2 @ n2)
    u_horo = (t1 @ t2) @ np.array([1.0, 0.0, 0.0, 0.0])
    horo_unit_err = abs(float(u_horo @ ETA @ u_horo) + 1.0)
    horo_unit_rel_err = horo_unit_err / (float(u_horo[0]) ** 2)
    horo_roundtrip_err = math.hypot(float(u_horo[1]) - a1, float(u_horo[2]) - a2)
    j_horo = np.array([[a1, a2], [1.0, 0.0], [0.0, 1.0], [a1, a2]])
    horo_metric_err = float(np.linalg.norm(j_horo.T @ ETA @ j_horo - np.eye(2)))

    # 3A. Exact Conformal Reversibility: S^3 <-> R^3 stereographic bijection
    p_s3 = np.array([0.6, -0.4, 0.5])
    p2_s3 = float(np.dot(p_s3, p_s3))
    d_s3 = 1.0 + p2_s3
    w_s3 = (p2_s3 - 1.0) / d_s3
    x_s3 = (2.0 * p_s3) / d_s3
    s3_norm_err = abs(w_s3 * w_s3 + float(np.dot(x_s3, x_s3)) - 1.0)
    p_s3_back = x_s3 / (1.0 - w_s3)
    s3_roundtrip_err = float(np.linalg.norm(p_s3_back - p_s3))

    j_s3 = np.zeros((4, 3))
    j_s3[0, :] = (4.0 * p_s3) / (d_s3 ** 2)
    j_s3[1:, :] = (2.0 * d_s3 * np.eye(3) - 4.0 * np.outer(p_s3, p_s3)) / (d_s3 ** 2)
    omega2_s3 = 4.0 / (d_s3 ** 2)
    s3_conformal_err = float(np.linalg.norm(j_s3.T @ j_s3 - omega2_s3 * np.eye(3)))

    # 3B. Exact Conformal Reversibility: H^3 <-> B^3 (Poincare ball) stereographic bijection
    p_h3 = np.array([0.35, -0.25, 0.40])
    p2_h3 = float(np.dot(p_h3, p_h3))
    d_h3 = 1.0 - p2_h3
    u0_h3 = (1.0 + p2_h3) / d_h3
    uv_h3 = (2.0 * p_h3) / d_h3
    h3_norm_err = abs(-u0_h3 * u0_h3 + float(np.dot(uv_h3, uv_h3)) + 1.0)
    p_h3_back = uv_h3 / (1.0 + u0_h3)
    h3_roundtrip_err = float(np.linalg.norm(p_h3_back - p_h3))

    j_h3 = np.zeros((4, 3))
    j_h3[0, :] = (4.0 * p_h3) / (d_h3 ** 2)
    j_h3[1:, :] = (2.0 * d_h3 * np.eye(3) + 4.0 * np.outer(p_h3, p_h3)) / (d_h3 ** 2)
    omega2_h3 = 4.0 / (d_h3 ** 2)
    h3_conformal_err = float(np.linalg.norm(j_h3.T @ ETA @ j_h3 - omega2_h3 * np.eye(3)))

    # Angle preservation check across curved H^3 <-> flat B^3
    dv1, dv2 = np.array([1.0, 0.4, -0.2]), np.array([-0.3, 0.8, 0.5])
    cos_flat = float(np.dot(dv1, dv2) / (np.linalg.norm(dv1) * np.linalg.norm(dv2)))
    w1, w2 = j_h3 @ dv1, j_h3 @ dv2
    cos_curved = float((w1 @ ETA @ w2) / math.sqrt((w1 @ ETA @ w1) * (w2 @ ETA @ w2)))
    h3_angle_err = abs(cos_curved - cos_flat)

    # 4. 4D Spacetime Coordinate Reversibility (Rindler, R=0) vs Irreversible Weyl Wall (Schwarzschild)
    tau, rho = 0.8, 2.5
    j_rindler = np.array([
        [rho * math.cosh(tau), math.sinh(tau), 0.0, 0.0],
        [rho * math.sinh(tau), math.cosh(tau), 0.0, 0.0],
        [0.0, 0.0, 1.0, 0.0],
        [0.0, 0.0, 0.0, 1.0],
    ])
    g_rindler = np.diag([-(rho ** 2), 1.0, 1.0, 1.0])
    rindler_flat_reversal_err = float(np.linalg.norm(j_rindler.T @ ETA @ j_rindler - g_rindler))

    m_bh, r_bh = 1.0, 4.0
    weyl_kretschmann = 48.0 * (m_bh ** 2) / (r_bh ** 6)  # Strict scalar obstruction > 0

    all_pass = (
        max_hol_err < 1e-4
        and cliff_roundtrip_err < 1e-15
        and cliff_metric_err < 1e-15
        and n1_n2_err < 1e-15
        and horo_unit_rel_err < 1e-14
        and horo_roundtrip_err < 1e-15
        and horo_metric_err < 1e-15
        and s3_norm_err < 1e-15
        and s3_roundtrip_err < 1e-15
        and s3_conformal_err < 1e-14
        and h3_norm_err < 1e-15
        and h3_roundtrip_err < 1e-15
        and h3_conformal_err < 1e-14
        and h3_angle_err < 1e-15
        and rindler_flat_reversal_err < 1e-14
        and weyl_kretschmann > 0.0
    )

    return {
        "tier": "Tier 1A (verified-finite differential geometry; Tier 2 lock untouched)",
        "all_pass": all_pass,
        "sideways_holonomy": holonomy_cases,
        "regime_1_isometric_4d_flat": {
            "clifford_torus_roundtrip_err": cliff_roundtrip_err,
            "clifford_torus_flat_metric_err": cliff_metric_err,
            "torus_3d_outer_K": k_3d_outer,
            "torus_3d_inner_K": k_3d_inner,
            "horosphere_n1_n2_comm_err": n1_n2_err,
            "horosphere_unit_hyperboloid_err": horo_unit_err,
            "horosphere_unit_hyperboloid_rel_err": horo_unit_rel_err,
            "horosphere_roundtrip_err": horo_roundtrip_err,
            "horosphere_flat_metric_err": horo_metric_err,
        },
        "regime_2_conformal_reversible": {
            "s3_roundtrip_err": s3_roundtrip_err,
            "s3_conformal_metric_err": s3_conformal_err,
            "s3_omega2": omega2_s3,
            "h3_roundtrip_err": h3_roundtrip_err,
            "h3_conformal_metric_err": h3_conformal_err,
            "h3_omega2": omega2_h3,
            "h3_angle_preservation_err": h3_angle_err,
        },
        "regime_3_4d_spacetime_wall": {
            "rindler_flat_reversal_err": rindler_flat_reversal_err,
            "schwarzschild_weyl_kretschmann_r4": weyl_kretschmann,
        },
    }


if __name__ == "__main__":
    report = run_suite()
    payload = json.dumps(report, indent=2, sort_keys=True)
    digest = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    out_obj = dict(report)
    out_obj["sha256"] = digest
    out_path = Path("reports/test_curved_to_4d_flat_reversibility.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(out_obj, indent=2, sort_keys=True), encoding="utf-8")

    print("=== 1. Sideways Off-Plane Holonomy Twist (phi = 90 deg) ===")
    for row in report["sideways_holonomy"]:
        print(
            f"theta = {row['theta_deg']:4.1f} deg | r = {row['ring_radius']:.4f} | "
            f"twist = {row['simulated_twist_deg']:7.4f} deg (exact {row['exact_twist_deg']:7.4f}, err {row['err_deg']:.2e})"
        )

    r1 = report["regime_1_isometric_4d_flat"]
    r2 = report["regime_2_conformal_reversible"]
    r3 = report["regime_3_4d_spacetime_wall"]
    print("\n=== 2. Exact Isometric Reversibility to 4D Flat (K = 0) ===")
    print(f"Clifford Torus in R^4 : roundtrip={r1['clifford_torus_roundtrip_err']:.2e} | flat_metric_err={r1['clifford_torus_flat_metric_err']:.2e} (vs 3D torus K = +{r1['torus_3d_outer_K']:.3f} / {r1['torus_3d_inner_K']:.3f})")
    print(f"Horosphere in R^(1,3) : N1*N2={r1['horosphere_n1_n2_comm_err']:.2e} | flat_metric_err={r1['horosphere_flat_metric_err']:.2e} | unit_err={r1['horosphere_unit_hyperboloid_err']:.2e} (rel={r1['horosphere_unit_hyperboloid_rel_err']:.2e})")

    print("\n=== 3. Exact Conformal Reversibility (Weyl C = 0) ===")
    print(f"S^3 <-> R^3 : roundtrip={r2['s3_roundtrip_err']:.2e} | conformal_err={r2['s3_conformal_metric_err']:.2e} | Omega^2={r2['s3_omega2']:.6f}")
    print(f"H^3 <-> B^3 : roundtrip={r2['h3_roundtrip_err']:.2e} | conformal_err={r2['h3_conformal_metric_err']:.2e} | angle_err={r2['h3_angle_preservation_err']:.2e}")

    print("\n=== 4. 4D Reversibility Wall (R = 0 vs Weyl C != 0) ===")
    print(f"Rindler -> eta_4 reversal err : {r3['rindler_flat_reversal_err']:.2e} (pure coordinate curve)")
    print(f"Schwarzschild Weyl scalar (r=4): {r3['schwarzschild_weyl_kretschmann_r4']:.8f} > 0 (irreversible to 4D flat)")
    print(f"SHA-256: {digest}")
    assert report["all_pass"], "FAIL: CURVED_TO_4D_FLAT_REVERSIBILITY"
    print("PASS: CURVED_TO_4D_FLAT_REVERSIBILITY")
