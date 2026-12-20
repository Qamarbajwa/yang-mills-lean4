"""
Probe 689 (0-RNG): Balaban-Style Finite Crack-Mask & Schur Non-Local Leakage Audit.

Note on numbering: `probe_688_null_hinged_mirror_and_2d_closure.py` is already assigned
to Milestone F147 (commit 948a5ec). This probe is assigned to Probe 689.

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic tier: Tier 1A (deterministic finite-lattice diagnostic; Tier 2 continuum
Clay Millennium Horizon Lock remains STRICTLY OPEN: WitnessBoundSUN3Tier2HorizonLock true false false).

Measures across 8x8, 16x16, and 32x32 deterministic calm-to-stormy fields:
  1. Calm vs. S_3 <= 0 ruptured fraction (using exact c66bd70 1-bit sign flag in guard lane).
  2. Largest 4-connected stormy cluster size and whether it spans opposite grid boundaries.
  3. Pyramid root (1x1) envelopes: min(S_3), max(theta_plaq), and logical-OR ruptured_flag.
  4. Exact 2x2 block Schur complement off-diagonal non-local leakage norm when integrating
     out the stormy subspace vs. calm subspace on the coupled lattice Laplacian/Hessian.
"""

from __future__ import annotations

import hashlib
import json
import math
from collections import deque
from pathlib import Path
import numpy as np


def _rodrigues_so3(axis: np.ndarray, angle: float) -> np.ndarray:
    n = float(np.linalg.norm(axis))
    if n < 1e-15 or abs(angle) < 1e-15:
        return np.eye(3, dtype=np.float64)
    u = axis / n
    K = np.array([
        [0.0, -u[2], u[1]],
        [u[2], 0.0, -u[0]],
        [-u[1], u[0], 0.0],
    ], dtype=np.float64)
    return np.eye(3) + math.sin(angle) * K + (1.0 - math.cos(angle)) * (K @ K)


def build_deterministic_field(L: int, regime: str):
    """Build deterministic 0-RNG (d1, s2, s3_in, theta_base, coupling_b) on an LxL grid."""
    yy, xx = np.mgrid[0:L, 0:L].astype(np.float64)
    u = (xx + 0.5) / L
    v = (yy + 0.5) / L

    d1 = 1.4 + 0.2 * np.sin(2.0 * math.pi * u) * np.cos(2.0 * math.pi * v)
    s2 = 1.2 + 0.15 * np.cos(2.0 * math.pi * u) * np.sin(2.0 * math.pi * v)
    # Calm baseline stays safely above coupled Schur drain.
    s3_in = 1.05 + 0.12 * np.sin(2.0 * math.pi * (u + v))
    coupling_b = 0.22 + 0.05 * np.cos(4.0 * math.pi * u)
    theta_base = 0.08 + 0.04 * np.sin(2.0 * math.pi * (u - v))

    if regime == "calm":
        pass
    elif regime == "localized_storm":
        # Small localized storm pocket (~10-15% area) centered at (0.5, 0.5).
        r2 = (u - 0.5) ** 2 + (v - 0.5) ** 2
        mask = r2 < 0.045
        s3_in = np.where(mask, 0.02 + 0.01 * np.cos(6.0 * math.pi * u), s3_in)
        coupling_b = np.where(mask, 0.48, coupling_b)
        theta_base = np.where(mask, 0.85 + 0.15 * np.sin(8.0 * math.pi * v), theta_base)
    elif regime == "percolating_storm":
        # Diagonal + horizontal filament crossing opposite boundaries.
        band1 = np.abs(u - v) < 0.11
        band2 = np.abs(v - 0.5) < 0.09
        mask = band1 | band2
        s3_in = np.where(mask, 0.008 + 0.004 * np.sin(10.0 * math.pi * u), s3_in)
        coupling_b = np.where(mask, 0.55, coupling_b)
        theta_base = np.where(mask, 1.15 + 0.2 * np.cos(6.0 * math.pi * (u + v)), theta_base)
    else:
        raise ValueError(f"Unknown regime: {regime}")

    return d1, s2, s3_in, coupling_b, theta_base


def evaluate_crack_mask(L: int, regime: str) -> dict:
    d1, s2, s3_in, coupling_b, theta_base = build_deterministic_field(L, regime)

    # Exact coupled Schur drain mimicking c66bd70 18x18 halo kernel + c66bd70 1-bit sign flag.
    s3_raw = np.empty((L, L), dtype=np.float64)
    theta_plaq = np.empty((L, L), dtype=np.float64)
    norm_x3_mag = np.empty((L, L), dtype=np.float64)
    guard_lane = np.empty((L, L), dtype=np.float64)

    for y in range(L):
        yp = (y + 1) % L
        ym = (y - 1) % L
        for x in range(L):
            xp = (x + 1) % L
            xm = (x - 1) % L
            # 4-link SO(3) plaquette from deterministic axis-angle pixel connection.
            ax1 = np.array([1.0, 0.3 * math.sin(theta_base[y, x]), 0.1])
            ax2 = np.array([0.2, 1.0, 0.3 * math.cos(theta_base[y, xp])])
            U12 = _rodrigues_so3(ax1, theta_base[y, x])
            U23 = _rodrigues_so3(ax2, theta_base[y, xp])
            U34 = _rodrigues_so3(ax1, -theta_base[yp, x])
            U41 = _rodrigues_so3(ax2, -theta_base[y, x])
            U_plaq = U12 @ U23 @ U34 @ U41
            c_val = max(-1.0, min(1.0, 0.5 * (float(np.trace(U_plaq)) - 1.0)))
            th = math.acos(c_val)
            theta_plaq[y, x] = th

            # Coupled 4-neighbor Schur drain: b^2 * (1/d1 + 1/s2 + neighbor_avg(1/d1)).
            nb_inv = 0.25 * (
                1.0 / d1[y, xp] + 1.0 / d1[y, xm] + 1.0 / d1[yp, x] + 1.0 / d1[ym, x]
            )
            drain = (coupling_b[y, x] ** 2) * (1.0 / d1[y, x] + 1.0 / s2[y, x] + nb_inv)
            sr = float(s3_in[y, x] - drain)
            s3_raw[y, x] = sr

            # Guard lane: exact c66bd70 1-bit rupture sign bit in RGBA3.w.
            mag = float(min(1.0, 0.5 * th + abs(coupling_b[y, x])))
            norm_x3_mag[y, x] = mag
            if sr <= 0.0:
                guard_lane[y, x] = -max(mag, 1e-4)
            else:
                guard_lane[y, x] = max(mag, 0.0)

    ruptured = guard_lane < 0.0
    s3_clamped = np.maximum(s3_raw, 1e-7)

    # Pyramid reduction down to 1x1 using exact envelope rules:
    # min(S_3), max(theta_plaq), OR(ruptured).
    cur_s3 = s3_clamped.copy()
    cur_th = theta_plaq.copy()
    cur_rup = ruptured.copy()
    while cur_s3.shape[0] > 1:
        cur_s3 = np.minimum(
            np.minimum(cur_s3[0::2, 0::2], cur_s3[0::2, 1::2]),
            np.minimum(cur_s3[1::2, 0::2], cur_s3[1::2, 1::2]),
        )
        cur_th = np.maximum(
            np.maximum(cur_th[0::2, 0::2], cur_th[0::2, 1::2]),
            np.maximum(cur_th[1::2, 0::2], cur_th[1::2, 1::2]),
        )
        cur_rup = (
            cur_rup[0::2, 0::2] | cur_rup[0::2, 1::2]
            | cur_rup[1::2, 0::2] | cur_rup[1::2, 1::2]
        )

    # Largest 4-connected stormy cluster + opposite-boundary spanning check (non-periodic).
    visited = np.zeros((L, L), dtype=bool)
    max_cluster = 0
    spans_any = False
    for sy in range(L):
        for sx in range(L):
            if not ruptured[sy, sx] or visited[sy, sx]:
                continue
            q = deque([(sy, sx)])
            visited[sy, sx] = True
            size = 0
            min_x = max_x = sx
            min_y = max_y = sy
            while q:
                y, x = q.popleft()
                size += 1
                if x < min_x: min_x = x
                if x > max_x: max_x = x
                if y < min_y: min_y = y
                if y > max_y: max_y = y
                for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < L and 0 <= nx < L and ruptured[ny, nx] and not visited[ny, nx]:
                        visited[ny, nx] = True
                        q.append((ny, nx))
            if size > max_cluster:
                max_cluster = size
            if (min_x == 0 and max_x == L - 1) or (min_y == 0 and max_y == L - 1):
                spans_any = True

    # Exact 2x2 block Schur complement leakage norm:
    # Build SPD lattice operator H with diagonal m^2 + deg*J (larger stiffness on calm sites,
    # softened mass on stormy sites), then compute Schur complement onto calm block if mixed.
    N = L * L
    H = np.zeros((N, N), dtype=np.float64)
    J = 0.25
    for y in range(L):
        for x in range(L):
            i = y * L + x
            # Effective diagonal stiffness: strong on calm, weak-positive on storm (strictly SPD).
            mass_sq = 0.35 if ruptured[y, x] else 1.80
            H[i, i] = mass_sq + 4.0 * J
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ny = (y + dy) % L
                nx = (x + dx) % L
                j = ny * L + nx
                H[i, j] -= J

    storm_idx = np.flatnonzero(ruptured.ravel())
    calm_idx = np.flatnonzero(~ruptured.ravel())
    if len(storm_idx) == 0:
        schur_leak_rel = 0.0
        schur_offdiag_norm = 0.0
        schur_nonlocal_far_norm = 0.0
        max_block_schur_leak = 0.0
    elif len(calm_idx) == 0:
        schur_leak_rel = 1.0
        schur_offdiag_norm = 0.0
        schur_nonlocal_far_norm = 0.0
        max_block_schur_leak = 1.0
    else:
        H_cc = H[np.ix_(calm_idx, calm_idx)]
        H_cs = H[np.ix_(calm_idx, storm_idx)]
        H_ss = H[np.ix_(storm_idx, storm_idx)]
        # Exact Schur complement delta: Delta = -H_cs H_ss^{-1} H_sc
        X = np.linalg.solve(H_ss, H_cs.T)
        Delta = H_cs @ X
        # Split into bare nearest-neighbor vs. newly-induced non-local (beyond 1 hop) leakage.
        mask_far = np.abs(H_cc) < 1e-12
        np.fill_diagonal(mask_far, False)
        far_mat = Delta * mask_far
        far_norm = float(np.linalg.norm(far_mat, ord="fro"))
        full_norm = float(np.linalg.norm(Delta, ord="fro"))
        hcc_norm = float(np.linalg.norm(H_cc, ord="fro"))
        schur_offdiag_norm = full_norm
        schur_nonlocal_far_norm = far_norm
        schur_leak_rel = far_norm / hcc_norm if hcc_norm > 0 else 0.0

        # Worst single 2x2 block off-diagonal leak (local O(1) bound unaffected by 1/L RMS averaging).
        max_blk = 0.0
        calm_pos = {int(site): idx_c for idx_c, site in enumerate(calm_idx)}
        for by in range(0, L, 2):
            for bx in range(0, L, 2):
                b_sites = [
                    ((by + dy) % L) * L + ((bx + dx) % L)
                    for dy in (0, 1) for dx in (0, 1)
                ]
                local_c = [calm_pos[s] for s in b_sites if s in calm_pos]
                if len(local_c) >= 2:
                    sub = far_mat[np.ix_(local_c, local_c)]
                    sub_norm = float(np.linalg.norm(sub, ord="fro"))
                    if sub_norm > max_blk:
                        max_blk = sub_norm
                if len(local_c) >= 1:
                    row_norm = float(np.max(np.linalg.norm(far_mat[local_c, :], axis=1)))
                    if row_norm > max_blk:
                        max_blk = row_norm
        max_block_schur_leak = max_blk

    # Explicit nonzero O(g^2) calm (small-field) 2x2 Schur coupling norm so calm != zero-coupling in real Balaban RG.
    # For a single calm 2x2 block with diagonal stiffness m_c^2 + 4J and neighbor coupling J,
    # integrating out one adjacent calm 2x2 block induces a nonzero O(J^2 / m_c^2) next-nearest coupling.
    m_calm_sq = 1.80
    calm_H_blk = np.array([
        [m_calm_sq + 4.0 * J, -J],
        [-J, m_calm_sq + 4.0 * J],
    ], dtype=np.float64)
    calm_H_cpl = np.array([
        [-J, 0.0],
        [0.0, -J],
    ], dtype=np.float64)
    calm_delta = calm_H_cpl @ np.linalg.solve(calm_H_blk, calm_H_cpl.T)
    calm_g2_baseline_leak = float(np.linalg.norm(calm_delta, ord="fro"))

    # Verify pyramid root matches global reductions exactly.
    assert bool(cur_rup[0, 0]) == bool(np.any(ruptured))
    assert abs(float(cur_s3[0, 0]) - float(np.min(s3_clamped))) < 1e-15
    assert abs(float(cur_th[0, 0]) - float(np.max(theta_plaq))) < 1e-15

    return {
        "L": L,
        "sites": N,
        "regime": regime,
        "calm_count": int(len(calm_idx)),
        "ruptured_count": int(len(storm_idx)),
        "calm_fraction": round(float(len(calm_idx) / N), 6),
        "ruptured_fraction": round(float(len(storm_idx) / N), 6),
        "max_4connected_storm_cluster": int(max_cluster),
        "cluster_spans_opposite_edges": bool(spans_any),
        "root_1x1_min_s3": float(f"{float(cur_s3[0, 0]):.6e}"),
        "root_1x1_max_theta_plaq": round(float(cur_th[0, 0]), 6),
        "root_1x1_ruptured_flag": bool(cur_rup[0, 0]),
        "schur_delta_fro_norm": round(schur_offdiag_norm, 6),
        "schur_nonlocal_far_fro_norm": round(schur_nonlocal_far_norm, 6),
        "schur_nonlocal_far_rel_leak": round(schur_leak_rel, 6),
        "max_block_schur_leak": round(max_block_schur_leak, 6),
        "calm_g2_baseline_leak": round(calm_g2_baseline_leak, 6),
    }


def main():
    results = []
    for L in (8, 16, 32):
        for regime in ("calm", "localized_storm", "percolating_storm"):
            results.append(evaluate_crack_mask(L, regime))

    # Sanity assertions
    for r in results:
        if r["regime"] == "calm":
            assert r["ruptured_count"] == 0 and not r["root_1x1_ruptured_flag"]
            assert r["schur_nonlocal_far_rel_leak"] == 0.0
        elif r["regime"] == "localized_storm":
            assert r["ruptured_count"] > 0 and r["root_1x1_ruptured_flag"]
            assert not r["cluster_spans_opposite_edges"]
            assert r["schur_nonlocal_far_fro_norm"] > 0.0
        elif r["regime"] == "percolating_storm":
            assert r["ruptured_count"] > 0 and r["root_1x1_ruptured_flag"]
            assert r["cluster_spans_opposite_edges"]
            assert r["schur_nonlocal_far_fro_norm"] > 0.0

    report = {
        "probe_id": "probe_689_balaban_finite_crack_mask",
        "numbering_note": "probe_688 is already assigned to Milestone F147 (948a5ec); this is Probe 689.",
        "author": "Qamar Munawer",
        "date": "2026-12-20",
        "epistemic_tier": "Tier 1A (finite-lattice 0-RNG diagnostic; Tier 2 Clay horizon STRICTLY OPEN)",
        "rng_calls": 0,
        "rupture_encoding": "c66bd70 1-bit sign flag in RGBA3.w (guard_lane < 0 iff s3_raw <= 0)",
        "status": "PASS",
        "results": results,
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()

    out_path = Path("reports/probe_689_balaban_finite_crack_mask.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"PASS: probe_689_balaban_finite_crack_mask | sha256={report['sha256'][:16]}...")
    print(f"{'L':>3}  {'regime':<18}  {'calm%':>7}  {'rup%':>7}  {'maxClust':>8}  {'span':>5}  {'farLeakRel':>10}  {'maxBlkLeak':>10}  {'calmG2':>8}")
    for r in results:
        print(
            f"{r['L']:>3}  {r['regime']:<18}  {100*r['calm_fraction']:>6.2f}%  "
            f"{100*r['ruptured_fraction']:>6.2f}%  {r['max_4connected_storm_cluster']:>8}  "
            f"{str(r['cluster_spans_opposite_edges']):>5}  {r['schur_nonlocal_far_rel_leak']:>10.6f}  "
            f"{r['max_block_schur_leak']:>10.6f}  {r['calm_g2_baseline_leak']:>8.6f}"
        )


if __name__ == "__main__":
    main()
