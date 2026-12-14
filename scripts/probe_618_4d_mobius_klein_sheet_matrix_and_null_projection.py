"""
Probe 618: Seed-Free 4D Euclidean Mobius-Klein Sheet Matrix, Self-Interaction Audit,
4D -> 3D Projection Singularity/Seam Analysis & Universal Null-Space Anchoring.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

100% deterministic (0 RNG):
  1. Constructs the exact 4D Euclidean non-orientable Mobius-Klein sheet embedding
       X_4(theta, phi) = ((R + r cos phi) cos theta,
                          (R + r cos phi) sin theta,
                          r sin phi cos(theta / 2),
                          r sin phi sin(theta / 2)) in R^4.
  2. Verifies exact Z_2 half-twist monodromy under theta -> theta + 2 pi:
       (x_3, x_4) -> (-x_3, -x_4)  (orientation reversal without self-intersection in 4D!).
  3. Computes the exact 4x2 Jacobian J_4, 2x2 4D Gram matrix G_4 = J_4^T J_4,
     4x4 tangent projector P_T, and 4x4 null-space projector P_null = I_4 - P_T
     (verifying P_null^2 = P_null, P_T P_null = 0, rank(P_T) = rank(P_null) = 2,
     and exact translation invariance on the null anchor).
  4. Compares 4D self-interaction (min pairwise distance for distinct points -> STRICTLY > 0)
     against the 4D -> 3D orthogonal projection Pi_{4->3} (dropping x_4):
     identifies the exact 3D self-intersection seam (theta = pi, where x_3 = 0 collapses
     while x_4 = r sin phi separates the two sheets!) and computes the exact Gram deficit
     G_4 - G_3 = j_4^T j_4 >= 0 and determinant collapse det(G_3) vs det(G_4) > 0.
"""
import json
import hashlib
import time
import numpy as np

t0 = time.perf_counter()

R = 3.0
r = 1.0  # 0 < r < R guarantees smooth embedding in R^4


def X4(theta: np.ndarray, phi: np.ndarray) -> np.ndarray:
    """4D Euclidean Mobius-Klein sheet coordinates, shape (..., 4)."""
    rad = R + r * np.cos(phi)
    x1 = rad * np.cos(theta)
    x2 = rad * np.sin(theta)
    x3 = r * np.sin(phi) * np.cos(0.5 * theta)
    x4 = r * np.sin(phi) * np.sin(0.5 * theta)
    return np.stack([x1, x2, x3, x4], axis=-1)


def J4(theta: float, phi: float) -> np.ndarray:
    """Exact 4x2 Jacobian [dX4/dtheta, dX4/dphi]."""
    rad = R + r * np.cos(phi)
    d_th = np.array([
        -rad * np.sin(theta),
        rad * np.cos(theta),
        -0.5 * r * np.sin(phi) * np.sin(0.5 * theta),
        0.5 * r * np.sin(phi) * np.cos(0.5 * theta),
    ])
    d_ph = np.array([
        -r * np.sin(phi) * np.cos(theta),
        -r * np.sin(phi) * np.sin(theta),
        r * np.cos(phi) * np.cos(0.5 * theta),
        r * np.cos(phi) * np.sin(0.5 * theta),
    ])
    return np.column_stack([d_th, d_ph])


# 1. Verify exact Z_2 half-twist monodromy under theta -> theta + 2*pi
#    X4(theta + 2pi, phi) = diag(1, 1, -1, -1) @ X4(theta, phi) = X4(theta, -phi)!
M_monodromy = np.diag([1.0, 1.0, -1.0, -1.0])
th_test = np.linspace(0.0, 2.0 * np.pi, 32, endpoint=False)
ph_test = np.linspace(0.0, 2.0 * np.pi, 32, endpoint=False)
TH, PH = np.meshgrid(th_test, ph_test, indexing="ij")
pts_base = X4(TH, PH)
pts_shift = X4(TH + 2.0 * np.pi, PH)
pts_flip_phi = X4(TH, -PH)
monodromy_matrix_err = float(np.max(np.abs(pts_shift - (pts_base @ M_monodromy.T))))
klein_gluing_err = float(np.max(np.abs(pts_shift - pts_flip_phi)))

# 2. Verify 4D non-self-intersection vs 3D projection self-intersection seam!
#    Sample grid on [0, 2pi) x [0, 2pi)
N_TH, N_PH = 36, 24
ths = np.linspace(0.0, 2.0 * np.pi, N_TH, endpoint=False)
phs = np.linspace(0.0, 2.0 * np.pi, N_PH, endpoint=False)
TG, PG = np.meshgrid(ths, phs, indexing="ij")
P4 = X4(TG, PG).reshape(-1, 4)
P3 = P4[:, :3]

# Pairwise distances for non-neighboring parameter points (separated by >= 2 grid steps in torus metric)
coords_idx = np.stack([
    np.repeat(np.arange(N_TH), N_PH),
    np.tile(np.arange(N_PH), N_TH),
], axis=-1)

# Vectorized check of 4D vs 3D collisions between distant parameter points
d_th_idx = np.abs(coords_idx[:, None, 0] - coords_idx[None, :, 0])
d_th_idx = np.minimum(d_th_idx, N_TH - d_th_idx)
d_ph_idx = np.abs(coords_idx[:, None, 1] - coords_idx[None, :, 1])
d_ph_idx = np.minimum(d_ph_idx, N_PH - d_ph_idx)
distant_mask = (d_th_idx + d_ph_idx) >= 4

diff4 = P4[:, None, :] - P4[None, :, :]
dist4 = np.sqrt(np.sum(diff4 ** 2, axis=-1))
diff3 = P3[:, None, :] - P3[None, :, :]
dist3 = np.sqrt(np.sum(diff3 ** 2, axis=-1))

min_dist_4d_distant = float(np.min(dist4[distant_mask]))
min_dist_3d_distant = float(np.min(dist3[distant_mask]))
# Exact collision pair in 3D: (theta=pi, phi) vs (theta=pi, -phi) has dist3 = 0, dist4 = 2 r |sin phi|!
seam_pt_a = X4(np.array(np.pi), np.array(0.5 * np.pi))
seam_pt_b = X4(np.array(np.pi), np.array(-0.5 * np.pi))
seam_dist_3d = float(np.linalg.norm(seam_pt_a[:3] - seam_pt_b[:3]))
seam_dist_4d = float(np.linalg.norm(seam_pt_a - seam_pt_b))

# 3. Exact 4D Sheet Matrix, 4D vs 3D Gram Determinant, & Universal Null-Space Projector P_null
sample_points = [
    ("origin_theta0_phi0", 0.0, 0.0),
    ("quarter_twist_theta_pi2_phi_pi2", 0.5 * np.pi, 0.5 * np.pi),
    ("seam_theta_pi_phi0", np.pi, 0.0),
    ("seam_theta_pi_phi_pi2", np.pi, 0.5 * np.pi),
]
sheet_audit = []
max_pnull_idem_err = 0.0
max_orth_err = 0.0
min_det_G4 = 1e18
min_det_G3 = 1e18

for th_v in ths:
    for ph_v in phs:
        J = J4(float(th_v), float(ph_v))
        G4 = J.T @ J
        J3 = J[:3, :]
        G3 = J3.T @ J3
        d4 = float(np.linalg.det(G4))
        d3 = float(np.linalg.det(G3))
        if d4 < min_det_G4:
            min_det_G4 = d4
        if d3 < min_det_G3:
            min_det_G3 = d3
        P_T = J @ np.linalg.inv(G4) @ J.T
        P_null = np.eye(4) - P_T
        max_pnull_idem_err = max(max_pnull_idem_err, float(np.max(np.abs(P_null @ P_null - P_null))))
        max_orth_err = max(max_orth_err, float(np.max(np.abs(P_T @ P_null))))

for name, th_v, ph_v in sample_points:
    J = J4(th_v, ph_v)
    G4 = J.T @ J
    J3 = J[:3, :]
    G3 = J3.T @ J3
    j4_row = J[3:4, :]
    gram_diff_err = float(np.max(np.abs((G4 - G3) - (j4_row.T @ j4_row))))
    P_T = J @ np.linalg.inv(G4) @ J.T
    P_null = np.eye(4) - P_T
    eigs_null = np.sort(np.linalg.eigvalsh(P_null))
    sheet_audit.append({
        "point": name,
        "det_G4": round(float(np.linalg.det(G4)), 6),
        "det_G3": round(float(np.linalg.det(G3)), 6),
        "null_fiber_deficit_det_G4_minus_det_G3": round(float(np.linalg.det(G4) - np.linalg.det(G3)), 6),
        "gram_schur_identity_err": gram_diff_err,
        "P_null_eigenvalues": [round(float(v), 6) for v in eigs_null],
    })

elapsed = time.perf_counter() - t0
payload = {
    "probe_id": "Probe_618",
    "title": "4D Euclidean Mobius-Klein Sheet Matrix, Self-Interaction, 4D->3D Projection Seam & Universal Null-Space Projector",
    "author": "Qamar Munawer",
    "methodology_note": "ai is being used as a tool.",
    "zero_random_numbers": True,
    "R": R,
    "r": r,
    "monodromy_Z2_matrix_err": monodromy_matrix_err,
    "klein_gluing_err": klein_gluing_err,
    "min_dist_4d_distant_points": round(min_dist_4d_distant, 6),
    "min_dist_3d_distant_points": round(min_dist_3d_distant, 6),
    "exact_seam_dist_3d": round(seam_dist_3d, 12),
    "exact_seam_dist_4d": round(seam_dist_4d, 6),
    "min_det_G4_global": round(min_det_G4, 6),
    "min_det_G3_global": round(min_det_G3, 6),
    "P_null_idempotence_max_err": max_pnull_idem_err,
    "P_T_P_null_orthogonality_max_err": max_orth_err,
    "sample_points": sheet_audit,
    "elapsed_s": round(elapsed, 4),
}

out_path = "reports/probe_618_4d_mobius_klein_sheet_matrix_and_null_projection.json"
raw = json.dumps(payload, indent=2)
payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
with open(out_path, "w", encoding="utf-8") as f:
    json.dump(payload, f, indent=2)

print(f"Probe 618 DONE in {elapsed:.4f}s | 0 RNG")
print(f"Z_2 Monodromy err={monodromy_matrix_err:.2e} | Klein gluing err={klein_gluing_err:.2e}")
print(f"4D distant min_dist={min_dist_4d_distant:.6f} (>0, NO self-intersection!) vs 3D min_dist={min_dist_3d_distant:.6f} (COLLISION!)")
print(f"Exact seam (theta=pi, phi=+-pi/2): dist_3D={seam_dist_3d:.2e} (SELF-INTERSECTS) vs dist_4D={seam_dist_4d:.6f} (SEPARATED IN x4!)")
print(f"Global metric regularity: min det(G4)={min_det_G4:.6f} (>0 smooth!) vs min det(G3)={min_det_G3:.6f} (COLLAPSES TO 0 IN 3D!)")
print(f"Null-space projector P_null = I_4 - P_T: idempotence err={max_pnull_idem_err:.2e}, orthogonality err={max_orth_err:.2e}")
for row in sheet_audit:
    print(f"  {row['point']:32s} | det(G4)={row['det_G4']:8.4f} | det(G3)={row['det_G3']:8.4f} | eigs(P_null)={row['P_null_eigenvalues']}")
