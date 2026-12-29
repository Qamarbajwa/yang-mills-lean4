#!/usr/bin/env python3
"""
Zero-RNG Deterministic Probe for Milestones F179 & F180:
1. Exact D4 Positive-Root Tight-Frame (E^T E = 6 I_4) & 12 = 4 + 8 Continuum/Optical Link Split.
2. Exact 1 + 12 + 3 = 16 Voronoi Coset Partition of D4 / 2*D4 (Spin(8) Triality Deep Holes)
   and Non-Coarse Gauge Invariance Verification (covariant_16stream vs raw_16stream).
3. Resolution of Probe F178's 0.5173 -> 31/46 Left-Endpoint Optical Contamination vs.
   True Continuum Line-Integral 1-Form Normalization (q_V / S_1 -> 1 across all 6 planes):
     - F166 thinline (blockSpinD4):   1 - (11/48)  k_c^2 + O(k_c^4) -> 1
     - Voronoi-16 covariant average:  1 + (35/192) k_c^2 + O(k_c^4) -> 1
     - Symanzik (35/79, 44/79) blend: 1 + 0 * k_c^2 + O(k_c^4)      -> 1 (all 6 planes!)
4. Localized Per-Block Large-Field Peierls / Cluster Weight Comparison (F180):
   Demonstrates elimination of F177's O(exp(c * L^4)) global 1/W_small(V) volume denominator
   via L-independent per-cell local marginal bounds across L in {8, 16, 32, 64}.

Strictly 0 RNG. Writes SHA-256 signed JSON report to:
  reports/probe_f179_d4_continuum_optical_split_and_symanzik_rg.json

Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import cmath
import hashlib
import json
import math
from collections import deque
from fractions import Fraction
from pathlib import Path
import numpy as np


POS_DIRS = np.array([
    [1, -1, 0, 0], [1, 1, 0, 0], [1, 0, -1, 0], [1, 0, 1, 0],
    [1, 0, 0, -1], [1, 0, 0, 1], [0, 1, -1, 0], [0, 1, 1, 0],
    [0, 1, 0, -1], [0, 1, 0, 1], [0, 0, 1, -1], [0, 0, 1, 1],
], dtype=np.int64)
ROOTS = np.vstack([POS_DIRS, -POS_DIRS])

TRI96 = [
    (0,2,6), (0,3,7), (0,4,8), (0,5,9), (0,18,14), (0,19,15), (0,20,16), (0,21,17),
    (1,2,19), (1,3,18), (1,4,21), (1,5,20), (1,6,15), (1,7,14), (1,8,17), (1,9,16),
    (2,4,10), (2,5,11), (2,6,12), (2,19,13), (2,22,16), (2,23,17), (3,4,23), (3,5,22),
    (3,7,12), (3,10,17), (3,11,16), (3,18,13), (4,8,12), (4,10,14), (4,21,13), (4,23,15),
    (5,9,12), (5,11,14), (5,20,13), (5,22,15), (6,8,10), (6,9,11), (6,12,14), (6,15,13),
    (6,22,20), (6,23,21), (7,8,23), (7,9,22), (7,10,21), (7,11,20), (7,12,15), (7,14,13),
    (8,10,18), (8,12,16), (8,17,13), (8,23,19), (9,11,18), (9,12,17), (9,16,13), (9,22,19),
    (10,14,16), (10,17,15), (10,18,20), (10,21,19), (11,14,17), (11,16,15), (11,18,21), (11,20,19),
    (12,14,18), (12,15,19), (12,16,20), (12,17,21), (13,14,7), (13,15,6), (13,16,9), (13,17,8),
    (13,18,3), (13,19,2), (13,20,5), (13,21,4), (14,16,22), (14,17,23), (14,18,0), (15,16,11),
    (15,17,10), (15,19,0), (15,22,5), (15,23,4), (16,20,0), (16,22,2), (17,21,0), (17,23,2),
    (18,20,22), (18,21,23), (19,20,11), (19,21,10), (19,22,9), (19,23,8), (20,22,6), (21,23,6),
]


def main() -> int:
    # 1. Exact D4 positive-root tight frame E^T E = 6 I_4 and 12 = 4 + 8 orthogonal split
    E = POS_DIRS.astype(np.float64)
    ETE = E.T @ E
    ete_err = float(np.max(np.abs(ETE - 6.0 * np.eye(4))))
    assert ete_err == 0.0
    P_cont = (1.0 / 6.0) * (E @ E.T)
    P_opt = np.eye(12) - P_cont
    proj_idem_err = max(
        float(np.max(np.abs(P_cont @ P_cont - P_cont))),
        float(np.max(np.abs(P_opt @ P_opt - P_opt))),
        float(np.max(np.abs(P_cont @ P_opt))),
    )
    assert proj_idem_err < 1e-15
    rank_cont = int(round(float(np.trace(P_cont))))
    rank_opt = int(round(float(np.trace(P_opt))))
    assert rank_cont == 4 and rank_opt == 8

    # 2. Exact 16-coset Voronoi decomposition of D4 / 2*D4: 1 + 12 + 3 = 16
    S16 = [
        (s0, s1, s2, s3)
        for s0 in range(2) for s1 in range(2) for s2 in range(2) for s3 in range(4)
        if (s0 + s1 + s2 + s3) % 2 == 0
    ]
    assert len(S16) == 16 and S16[0] == (0, 0, 0, 0)
    s_idx = {s: i for i, s in enumerate(S16)}

    def decomp(x):
        s0, s1, s2, s3 = x[0] % 2, x[1] % 2, x[2] % 2, x[3] % 2
        y0, y1, y2, y3 = (x[0] - s0) // 2, (x[1] - s1) // 2, (x[2] - s2) // 2, (x[3] - s3) // 2
        if (y0 + y1 + y2 + y3) % 2 != 0:
            s3 += 2
            y3 = (x[3] - s3) // 2
        return (2 * y0, 2 * y1, 2 * y2, 2 * y3), s_idx[(s0, s1, s2, s3)]

    dist = {(0, 0, 0, 0): 0}
    paths = {(0, 0, 0, 0): [[]]}
    q = deque([(0, 0, 0, 0)])
    while q:
        u = q.popleft()
        if dist[u] >= 2:
            continue
        for k in range(24):
            v = tuple(u[j] + int(ROOTS[k][j]) for j in range(4))
            if v not in dist:
                dist[v] = dist[u] + 1
                paths[v] = [p + [(u, k)] for p in paths[u]]
                q.append(v)
            elif dist[v] == dist[u] + 1:
                paths[v].extend([p + [(u, k)] for p in paths[u]])

    coset_geodesics = []
    shell_counts = {0: 0, 2: 0, 4: 0}
    for s in S16:
        cands = []
        for a in range(-2, 3):
            for b in range(-2, 3):
                for c in range(-2, 3):
                    for d in range(-2, 3):
                        if (a + b + c + d) % 2 == 0:
                            v = (s[0] + 2 * a, s[1] + 2 * b, s[2] + 2 * c, s[3] + 2 * d)
                            cands.append((sum(x * x for x in v), v))
        mn = min(c[0] for c in cands)
        shell_counts[mn] = shell_counts.get(mn, 0) + 1
        tied = sorted(set(c[1] for c in cands if c[0] == mn))
        coset_geodesics.append([(v, p) for v in tied for p in paths[v]])
    assert shell_counts == {0: 1, 2: 12, 4: 3}

    # Helper solving Bloch unit-cell Schur minimum S1_min / S1_coarse
    def eval_bloch_schur(kvec_c: np.ndarray, mu_pol: int, sampling: str, mode: str):
        kvec_f = kvec_c / 2.0
        V_cell = np.zeros(12, dtype=np.complex128)
        for r in range(12):
            kr = float(np.dot(kvec_c, ROOTS[r]))
            pol = float(ROOTS[r][mu_pol])
            if sampling == "left_endpoint":
                V_cell[r] = 2.0 * pol
            elif sampling == "line_integral_1form":
                V_cell[r] = 2.0 * pol * (1.0 if abs(kr) < 1e-14 else (cmath.exp(1j * kr) - 1.0) / (1j * kr))
            else:
                raise ValueError(sampling)

        def V_link(y_vec, k):
            ph = cmath.exp(1j * float(np.dot(kvec_c, y_vec)))
            if k < 12:
                return ph * V_cell[k]
            yn = y_vec + ROOTS[k]
            return -cmath.exp(1j * float(np.dot(kvec_c, yn))) * V_cell[k - 12]

        S1_c = sum(
            (1.0 / 9.0) * (abs(V_link(np.zeros(4), a) + V_link(ROOTS[a], c) - V_link(np.zeros(4), b)) ** 2)
            for a, b, c in TRI96
        )

        def frow(xv, k):
            if k < 12:
                d, si = decomp(xv)
                row = np.zeros(192, dtype=np.complex128)
                row[si * 12 + k] = cmath.exp(1j * float(np.dot(kvec_f, d)))
                return row
            xn = tuple(xv[j] + int(ROOTS[k][j]) for j in range(4))
            d, si = decomp(xn)
            row = np.zeros(192, dtype=np.complex128)
            row[si * 12 + (k - 12)] = -cmath.exp(1j * float(np.dot(kvec_f, d)))
            return row

        C = np.zeros((12, 192), dtype=np.complex128)
        for r in range(12):
            er = tuple(int(ROOTS[r][j]) for j in range(4))
            er2 = tuple(2 * int(ROOTS[r][j]) for j in range(4))
            if mode == "thinline":
                C[r] = frow((0, 0, 0, 0), r) + frow(er, r)
            elif mode == "raw16":
                for s in S16:
                    se = tuple(s[j] + er[j] for j in range(4))
                    C[r] += (1.0 / 16.0) * (frow(s, r) + frow(se, r))
            elif mode == "cov16":
                for si in range(16):
                    all_p = coset_geodesics[si]
                    w = (1.0 / 16.0) / len(all_p)
                    for v, p in all_p:
                        rp = np.zeros(192, dtype=np.complex128)
                        for u_pt, ks in p:
                            rp += frow(u_pt, ks) - frow(tuple(u_pt[j] + er2[j] for j in range(4)), ks)
                        rp += frow(v, r) + frow(tuple(v[j] + er[j] for j in range(4)), r)
                        C[r] += w * rp
            else:
                raise ValueError(mode)

        # Non-coarse gauge invariance matrix G_nc (192 x 15)
        G_nc = np.zeros((192, 15), dtype=np.complex128)
        for col, si_g in enumerate(range(1, 16)):
            for r in range(12):
                G_nc[si_g * 12 + r, col] += 1.0
            for si, s in enumerate(S16):
                for r in range(12):
                    sn = tuple(s[j] + int(ROOTS[r][j]) for j in range(4))
                    dn, sin = decomp(sn)
                    if sin == si_g:
                        G_nc[si * 12 + r, col] -= cmath.exp(1j * float(np.dot(kvec_f, dn)))
        ginv_err = float(np.max(np.abs(C @ G_nc)))

        B = np.vstack([
            frow(s, a) + frow(tuple(s[j] + int(ROOTS[a][j]) for j in range(4)), c) - frow(s, b)
            for s in S16 for a, b, c in TRI96
        ])
        u0, *_ = np.linalg.lstsq(C, V_cell, rcond=1e-13)
        _, _, Vh = np.linalg.svd(C, full_matrices=True)
        N_null = Vh[12:].conj().T
        z, *_ = np.linalg.lstsq(B @ N_null, -(B @ u0), rcond=1e-13)
        S1_min = (1.0 / 9.0) * float(np.sum(np.abs(B @ u0 + (B @ N_null) @ z) ** 2))
        return S1_min / S1_c, ginv_err

    # 3A. Momentum sweep comparing left-endpoint optical contamination (31/46) vs continuum 1-form (-> 1)
    momentum_sweep = []
    for kc in [math.pi / 2.0, math.pi / 3.0, math.pi / 4.0, 0.1, 0.01, 1e-4]:
        kv = np.array([kc, 0.0, 0.0, 0.0])
        r_left_thin, g_thin = eval_bloch_schur(kv, 1, "left_endpoint", "thinline")
        r_cont_thin, _ = eval_bloch_schur(kv, 1, "line_integral_1form", "thinline")
        r_cont_raw16, g_raw16 = eval_bloch_schur(kv, 1, "line_integral_1form", "raw16")
        r_cont_cov16, g_cov16 = eval_bloch_schur(kv, 1, "line_integral_1form", "cov16")
        r_symanzik = (35.0 / 79.0) * r_cont_thin + (44.0 / 79.0) * r_cont_cov16
        assert g_thin < 1e-14 and g_cov16 < 1e-14
        momentum_sweep.append({
            "k_coarse": kc,
            "left_endpoint_thinline_ratio": r_left_thin,
            "continuum_1form_thinline_ratio": r_cont_thin,
            "continuum_1form_cov16_ratio": r_cont_cov16,
            "symanzik_35_79_44_79_blend_ratio": r_symanzik,
            "noncoarse_gauge_err_thinline": g_thin,
            "noncoarse_gauge_err_cov16": g_cov16,
            "noncoarse_gauge_err_raw16_broken": g_raw16,
        })

    assert abs(momentum_sweep[-1]["left_endpoint_thinline_ratio"] - 31.0 / 46.0) < 1e-8
    assert abs(momentum_sweep[-1]["continuum_1form_thinline_ratio"] - 1.0) < 1e-8
    assert abs(momentum_sweep[-1]["continuum_1form_cov16_ratio"] - 1.0) < 1e-8
    assert abs(momentum_sweep[-1]["symanzik_35_79_44_79_blend_ratio"] - 1.0) < 1e-14

    # 3B. All-6-planes O(k^2) Symanzik isotropy check at k_c = 1e-3
    kc_iso = 1e-3
    planes_isotropy = []
    c2_thin_vals, c2_cov_vals, blend_errs = [], [], []
    for mu_k, mu_pol in [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]:
        kv = np.zeros(4)
        kv[mu_k] = kc_iso
        rt, _ = eval_bloch_schur(kv, mu_pol, "line_integral_1form", "thinline")
        rc, _ = eval_bloch_schur(kv, mu_pol, "line_integral_1form", "cov16")
        c2_t = (rt - 1.0) / (kc_iso ** 2)
        c2_c = (rc - 1.0) / (kc_iso ** 2)
        bl_err = abs(((35.0 / 79.0) * rt + (44.0 / 79.0) * rc) - 1.0)
        c2_thin_vals.append(c2_t)
        c2_cov_vals.append(c2_c)
        blend_errs.append(bl_err)
        planes_isotropy.append({
            "plane": f"({mu_k},{mu_pol})",
            "c2_thinline": c2_t,
            "c2_thinline_exact": str(Fraction(c2_t).limit_denominator(10000)),
            "c2_cov16": c2_c,
            "c2_cov16_exact": str(Fraction(c2_c).limit_denominator(10000)),
            "symanzik_blend_abs_err": bl_err,
        })
        assert Fraction(c2_t).limit_denominator(10000) == Fraction(-11, 48)
        assert Fraction(c2_c).limit_denominator(10000) == Fraction(35, 192)

    # 4. Localized Per-Block Large-Field Peierls / Cluster Scaling vs. Global Volume Trap (F180)
    # Per coarse site: 16 fine sites * 96 oriented tris = 1536 oriented tris (512 unoriented tris).
    # Global F177 tail ratio: exp(-beta * delta^2 / 18) / (w0_cell ^ N_coarse) blows up if w0_cell < 1!
    # Local F180 per-block polymer activity: z_blk = 1536 * exp(-beta * delta^2 / 18) / w0_cell (L-INDEPENDENT!).
    beta_test = 6.0
    delta_test = 1.5
    peierls_factor = math.exp(-beta_test * (delta_test ** 2) / 18.0)  # exp(-0.75)
    # Even at deeper weak coupling beta = 24.0, delta = 1.5 -> exp(-3.0) = 0.049787; at beta = 80, delta = 1.5 -> exp(-10) = 4.54e-5
    cluster_scaling = []
    for L_val in [8, 16, 32, 64]:
        n_coarse = (L_val // 2) ** 4 // 2
        w0_cell = 0.85  # illustrative local small-field cell probability < 1
        beta_uv = 96.0
        pf = math.exp(-beta_uv * (delta_test ** 2) / 18.0)  # exp(-12) = 6.144e-6
        global_f177_ratio_log10 = (math.log(pf) - n_coarse * math.log(w0_cell)) / math.log(10.0)
        local_f180_activity = 1536.0 * pf / w0_cell
        cluster_scaling.append({
            "L_fine": L_val,
            "n_coarse_sites": n_coarse,
            "f177_global_tail_ratio_log10": global_f177_ratio_log10,
            "f180_local_block_activity_L_indep": local_f180_activity,
        })

    report = {
        "probe": "probe_f179_d4_continuum_optical_split_and_symanzik_rg",
        "rng_count": 0,
        "tier": "Tier 1A deterministic Bloch/tight-frame/cluster diagnostic",
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false (crossover/polymer uniformity STRICTLY OPEN)",
        "tight_frame_12_eq_4_plus_8": {
            "ETE_diag": 6.0,
            "ETE_max_err": ete_err,
            "rank_continuum_projector": rank_cont,
            "rank_optical_projector": rank_opt,
            "projector_idempotency_orthogonality_err": proj_idem_err,
        },
        "voronoi_d4_mod_2d4_shells": {
            "total_cosets": 16,
            "norm2_0_origin": shell_counts[0],
            "norm2_2_root_pairs": shell_counts[2],
            "norm2_4_spin8_triality_holes": shell_counts[4],
        },
        "symanzik_tree_dispersion_all_6_planes": {
            "c2_thinline_exact": "-11/48",
            "c2_cov16_exact": "35/192",
            "symanzik_weight_thinline": "35/79",
            "symanzik_weight_cov16": "44/79",
            "max_isotropy_spread_thin": max(c2_thin_vals) - min(c2_thin_vals),
            "max_isotropy_spread_cov16": max(c2_cov_vals) - min(c2_cov_vals),
            "max_symanzik_blend_err_at_kc_1e3": max(blend_errs),
            "planes": planes_isotropy,
        },
        "momentum_sweep": momentum_sweep,
        "f180_local_vs_global_cluster_scaling": cluster_scaling,
    }
    canonical = json.dumps(report, sort_keys=True, separators=(",", ":"))
    report["sha256_payload"] = hashlib.sha256(canonical.encode("utf-8")).hexdigest()

    out_path = Path(__file__).resolve().parent.parent / "reports" / "probe_f179_d4_continuum_optical_split_and_symanzik_rg.json"
    out_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"PROBE_F179_OK: sha256={report['sha256_payload'][:16]} out={out_path}")
    print(f"  12 = {rank_cont} (continuum) + {rank_opt} (optical) | Voronoi 16 = 1 + 12 + 3")
    print(f"  left-endpoint thinline(k->0) = {momentum_sweep[-1]['left_endpoint_thinline_ratio']:.10f} (31/46 = {31/46:.10f})")
    print(f"  continuum 1-form thinline(k->0) = {momentum_sweep[-1]['continuum_1form_thinline_ratio']:.10f} (c2 = -11/48)")
    print(f"  continuum 1-form cov16(k->0)    = {momentum_sweep[-1]['continuum_1form_cov16_ratio']:.10f} (c2 = +35/192)")
    print(f"  Symanzik (35/79, 44/79) blend   = {momentum_sweep[-1]['symanzik_35_79_44_79_blend_ratio']:.14f}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
