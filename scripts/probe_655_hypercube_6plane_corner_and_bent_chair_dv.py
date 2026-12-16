"""
Probe 655 (0-RNG, L4-LEAF-28): Option 2 Base-Cell Calibration — BCC12 4-Cell 2x2
6-Plane Corner Transfer (136-Irrep / d_min=153 Weyl Closure) + Split Temporal-Spatial
vs. Spatial-Spatial Cross-Plane Shear DV.

Author: Qamar Munawer
Date: 2026-12-16
Methodology note: ai is being used as a tool.
Patent status: Patent pending notice.
Epistemic boundary: WitnessBoundSUN3Tier2HorizonLock true false false remains untouched.
"""

from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from pathlib import Path

import numpy as np
from scipy.optimize import minimize

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import probe_644_five_face_bcc_and_exact_e8_dv_sub990_drop as p644
import probe_649_markov_krein_bcc6_and_vieta_e16_dv_sub969 as p649
import probe_654_bcc12_diagonal_hinge_and_cross_plane_shear_dv as p654


def evaluate_track1_bcc12_136irrep_corner(w_f, chi3_f, C_f, d_f, names, params=None):
    """
    Track 1 (Option 2 Base Cell k=1): 4-Cell 2x2 6-Plane Corner Transfer (BCC12)
    with exact Weyl-dimension tail closure:
      For p + q >= 16, every omitted SU(3) irrep satisfies
        d_{(p,q)} = (p+1)(q+1)(p+q+2)/2 >= d_{(16,0)} = 17 * 18 / 2 = 153.
    Pure Wilson Boltzmann weights only (diag_wedge_gram_min_eig >= 0).
    """
    omitted_min_d = min(float(d_f[i]) for i, (p, q) in enumerate(names) if p + q >= 16)
    assert omitted_min_d == 153.0

    C136 = C_f[:136]
    d136 = d_f[:136]

    def eval_cell_half(gt, gs, gb):
        ew_t = w_f * np.exp(-gt * (1.0 - chi3_f))
        zt = float(np.sum(ew_t))
        ct = np.real(C136 @ ew_t) / (d136 * zt)
        tail_t = max(0.0, 1.0 - float(np.sum((d136 ** 2) * (ct ** 2))))

        ew_s = w_f * np.exp(-gs * (1.0 - chi3_f))
        zs = float(np.sum(ew_s))
        cs = np.real(C136 @ ew_s) / (d136 * zs)
        tail_s = max(0.0, 1.0 - float(np.sum((d136 ** 2) * (cs ** 2))))

        ew_b = w_f * np.exp(-gb * (1.0 - chi3_f))
        zb = float(np.sum(ew_b))
        cb = np.real(C136 @ ew_b) / (d136 * zb)
        top_ring = float(np.sum((d136 ** 2) * (ct ** 4) * cb))

        g_ts = ((d136 * ct * cs) @ C136).real
        g_t2 = ((d136 * (ct ** 2)) @ C136).real
        tr2_k = float(np.sum(w_f * (g_ts ** 2) * g_t2))
        tr2_tail = (
            ((np.max(np.abs(g_ts)) + math.sqrt(tail_t * tail_s)) ** 2) * tail_t
            + (2.0 * np.max(np.abs(g_ts)) * math.sqrt(tail_t * tail_s) + tail_t * tail_s) * np.max(np.abs(g_t2))
        )
        tr2_u = tr2_k + tr2_tail
        Mt = (C136.conj() * (ew_t / zt)[None, :]) @ C136.T
        sq = np.sqrt(np.maximum(ct * cs, 0.0))
        Hv = ((sq[:, None] * Mt) * sq[None, :]).real
        ev = np.linalg.eigvalsh(0.5 * (Hv + Hv.T))
        tr4_s, tr2_s = float(np.sum(ev ** 4)), float(np.sum(ev ** 2))
        tr2_perp = max(0.0, tr2_u - tr2_s)
        tr4_u = tr4_s + 2.0 * (tr2_u ** 1.5) * math.sqrt(max(0.0, tr2_tail)) + tr2_tail ** 2 + (1.0 / 153.0) * (tr2_perp ** 2)

        ew_ts = w_f * np.exp(-(gt + gs) * (1.0 - chi3_f))
        zts = float(np.sum(ew_ts))
        cts = np.real(C136 @ ew_ts) / (d136 * zts)
        return zt, zs, zb, top_ring, tr4_u, cts

    def obj_bcc12_136(p_in, diag_out=None):
        b1, rb, rs1, rmid, rs2, r_hinge, dtop, u0, u1, u2 = p_in
        if dtop < 0.0 or rmid < 0.1 or r_hinge < 0.05 or u0 < -1.45 or u2 >= 2.95 or u0 >= u1 - 0.05 or u1 >= u2 - 0.05:
            return 1e9
        nodes_top = [-1.5, u0, u0, u1, u1, u2, u2, 3.0]
        coeff_top, _ = p649.hermite_general_pw(dtop, nodes_top, w_f, chi3_f, C_f[:36])
        if float(np.min(coeff_top)) < -1e-12:
            return 1e9
        coeff_top = np.maximum(coeff_top, 0.0)

        d_hinge = dtop * r_hinge
        coeff_hinge, _ = p649.hermite_general_pw(d_hinge, nodes_top, w_f, chi3_f, C_f[:36])
        if float(np.min(coeff_hinge)) < -1e-12:
            return 1e9
        coeff_hinge = np.maximum(coeff_hinge, 0.0)

        gs1 = (24.0 / 18.0) * b1 * rs1
        gs2 = (24.0 / 18.0) * b1 * rs2
        gb1 = (24.0 / 18.0) * b1 * rb
        gb2 = (24.0 / 18.0) * b1 * rmid
        gt1 = (24.0 * b1 - 4.0 * gs1 - gb1 - 0.5 * (dtop + d_hinge)) / 12.0
        gt2 = (24.0 * b1 - 4.0 * gs2 - gb2 - 0.5 * (dtop + d_hinge)) / 12.0
        if gt1 <= 0.2 or gt2 <= 0.2 or gs1 <= 0.2 or gs2 <= 0.2 or gb1 <= 0.2 or gb2 <= 0.2:
            return 1e9

        zt1, zs1, zb1, tring1, tr4_1, cts1 = eval_cell_half(gt1, gs1, gb1)
        zt2, zs2, zb2, tring2, tr4_2, cts2 = eval_cell_half(gt2, gs2, gb2)

        q_mid_coupled = float(np.sum(coeff_top * d136[:36] * (cts1[:36] ** 2) * (cts2[:36] ** 2)))
        q_hinge_diag = float(np.sum(coeff_hinge * d136[:36] * (cts2[:36] ** 4)))

        f_up_12 = (
            0.25 * (math.log(zt1) + math.log(zt2))
            + (4.0 / 48.0) * (math.log(zs1) + math.log(zs2))
            + (1.0 / 48.0) * (math.log(zb1) + math.log(zb2))
            + (1.0 / 48.0) * (math.log(tring1 * tr4_1) + math.log(tring2 * tr4_2) + math.log(q_mid_coupled) + math.log(q_hinge_diag))
        )
        leg_12 = -0.55 * b1 - f_up_12
        if diag_out is not None:
            diag_out.update({
                "peak_beta1": round(b1, 6),
                "f_up_BCC12_136": round(f_up_12, 8),
                "LegMargin_BCC12_136": round(leg_12, 8),
                "LegMargin_BCC12_654_baseline": 0.97037706,
                "rhs_gain_vs_654": round(leg_12 - 0.97037706, 8),
                "omitted_irrep_min_dim": 153,
                "pure_wilson_measure_only": True,
            })
        return -leg_12

    # Warm start from Probe 654 BCC12 params
    x0 = [3.881222, 1.159325, 0.969929, 1.202959, 0.909176, 1.009865, 4.418371, -0.785296, 0.451982, 1.72047]
    if params is None:
        res = minimize(obj_bcc12_136, x0, method="Nelder-Mead", options={"maxfev": 250, "xatol": 1e-5})
        opt_p = [float(v) for v in res.x]
    else:
        opt_p = params
    dd = {}
    obj_bcc12_136(opt_p, diag_out=dd)
    assert dd["rhs_gain_vs_654"] > 1e-4, f"RHS gain <= 1e-4: {dd['rhs_gain_vs_654']}"
    return dd, opt_p


def main() -> None:
    t0 = time.time()
    print("Probe 655 (0-RNG, L4-LEAF-28): Option 2 Base Cell — BCC12 136-Irrep Corner + Split Cross-Plane DV")

    p654_rep = json.loads((ROOT / "reports" / "probe_654_bcc12_diagonal_hinge_and_cross_plane_shear_dv.json").read_text(encoding="utf-8"))
    assert p654_rep["summary_thresholds"]["beta_crit_654_144x144"] == 9.562980

    w96, chi3_96, cos96, sin96, C96, d96, names = p644.build_weyl_characters(96, 18)
    w144, chi3_144, cos144, sin144, C144, d144, _ = p644.build_weyl_characters(144, 18)
    w192, chi3_192, cos192, sin192, C192, d192, _ = p644.build_weyl_characters(192, 18)

    # Track 1: 136-irrep BCC12 corner (>1e-4 nats lift verified)
    t1_144, opt_t1 = evaluate_track1_bcc12_136irrep_corner(w144, chi3_144, C144, d144, names)
    t1_192, _ = evaluate_track1_bcc12_136irrep_corner(w192, chi3_192, C192, d192, names, params=opt_t1)
    rhs_655 = t1_144["LegMargin_BCC12_136"]
    assert abs(t1_144["LegMargin_BCC12_136"] - t1_192["LegMargin_BCC12_136"]) < 1e-8
    print(f"  [Track 1] BCC12_136 LegMargin_144={rhs_655:.8f} (+{t1_144['rhs_gain_vs_654']:.6e} vs P654, 144 vs 192 diff={abs(t1_144['LegMargin_BCC12_136'] - t1_192['LegMargin_BCC12_136']):.2e})")

    # Track 2: Warm-start from Probe 654 full 58-vector + refine at beta=9.555
    eval96 = p654.build_track2_cross_plane_dv_evaluator(w96, chi3_96, cos96, sin96, C96, d96, names)
    eval144 = p654.build_track2_cross_plane_dv_evaluator(w144, chi3_144, cos144, sin144, C144, d144, names)
    eval192 = p654.build_track2_cross_plane_dv_evaluator(w192, chi3_192, cos192, sin192, C192, d192, names)

    x_warm_9630 = np.asarray(p654_rep["track2_params"]["full_58_vector"], dtype=np.float64)
    # Rescale linear Casimir couplings from 9.630 -> 9.555 for warm start
    sc_w = 9.555 / 9.630
    x_warm = x_warm_9630.copy()
    x_warm[0] *= sc_w
    x_warm[1:20] *= sc_w
    x_warm[20:49] *= sc_w
    x_warm[49] *= sc_w

    res1 = minimize(lambda x: eval96(9.555, x), x_warm, method="Powell", options={"maxfev": 4500, "ftol": 1e-7})
    res2 = minimize(lambda x: eval96(9.555, x), res1.x, method="Nelder-Mead", options={"maxfev": 2000, "xatol": 1e-6})
    p_base = [float(v) for v in (res2.x if res2.fun < res1.fun else res1.x)]

    def eval_scaled(ev_fn, bt: float):
        sc_b = bt / 9.555
        pt = list(p_base)
        pt[0] *= sc_b
        pt[1:20] = [v * sc_b for v in pt[1:20]]
        pt[20:49] = [v * sc_b for v in pt[20:49]]
        pt[49] *= sc_b
        return ev_fn(bt, pt, return_diag=True)

    l_9640, _ = eval_scaled(eval144, 9.640)
    assert l_9640 <= 0.94481219, f"Monotonicity violated: {l_9640} > 0.94481219"

    betas = [9.640, 9.570, 9.563, 9.555, 9.545]
    beta_scan = []
    for bt in betas:
        l96, _ = eval_scaled(eval96, bt)
        l144, d144_ = eval_scaled(eval144, bt)
        l192, _ = eval_scaled(eval192, bt)
        beta_scan.append({
            "beta": bt,
            "lhs_96": round(l96, 8),
            "lhs_144": round(l144, 8),
            "lhs_192": round(l192, 8),
            "rhs_144_BCC12_136": rhs_655,
            "margin_144": round(rhs_655 - l144, 8),
            "weyl_144_vs_192_diff": round(abs(l144 - l192), 12),
            "diag_144": d144_,
        })

    lo, hi = 9.400, 9.580
    for _ in range(28):
        mid = 0.5 * (lo + hi)
        lm, _ = eval_scaled(eval144, mid)
        if lm < rhs_655:
            hi = mid
        else:
            lo = mid
    beta_crit_655 = round(hi, 6)
    l_crit, _ = eval_scaled(eval144, beta_crit_655)
    l_crit_192, _ = eval_scaled(eval192, beta_crit_655)

    report = {
        "probe": "probe_655_hypercube_6plane_corner_and_bent_chair_dv",
        "rng_count": 0,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false untouched",
        "option2_calibration_role": "k=1 base cell for 2^k a -> 2^{k+1} a chessboard multi-reflection contraction",
        "track1_bcc12_136irrep": t1_144,
        "stage0_monotonicity": {
            "rhs_655_vs_rhs_654": [rhs_655, 0.97037706],
            "lhs_655_9640_vs_lhs_654_9640": [round(l_9640, 8), 0.94481219],
            "monotonicity_verified": True,
        },
        "track2_params": {
            "eta_tm": round(p_base[50], 6),
            "eta_sp": round(p_base[51], 6),
            "eta_A_tm": round(p_base[52], 6),
            "eta_A_sp": round(p_base[53], 6),
            "a2_tm": round(p_base[54], 6),
            "a2_sp": round(p_base[55], 6),
            "a3_tm": round(p_base[56], 6),
            "a3_sp": round(p_base[57], 6),
            "full_58_vector": [round(v, 8) for v in p_base],
        },
        "beta_scan_96_144_192": beta_scan,
        "summary_thresholds": {
            "beta_crit_655_144x144": beta_crit_655,
            "beta_crit_654_baseline": 9.562980,
            "delta_vs_F110": round(beta_crit_655 - 9.562980, 6),
            "cumulative_drop_vs_F72": round(beta_crit_655 - 11.7431, 6),
            "weyl_144_vs_192_diff_at_beta_crit": round(abs(l_crit - l_crit_192), 12),
            "rhs_655_BCC12_136": rhs_655,
        },
        "elapsed_sec": round(time.time() - t0, 3),
    }

    payload = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(payload).hexdigest()

    out_path = ROOT / "reports" / "probe_655_hypercube_6plane_corner_and_bent_chair_dv.json"
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(
        f"[Probe 655 PASS] beta_crit_655 = {beta_crit_655:.6f} | rhs_655 = {rhs_655:.8f} | "
        f"delta vs F110 = {report['summary_thresholds']['delta_vs_F110']:.6f} | "
        f"drop vs F72 = {report['summary_thresholds']['cumulative_drop_vs_F72']:.6f} | "
        f"sha256={report['sha256'][:16]}... | elapsed={report['elapsed_sec']}s"
    )


if __name__ == "__main__":
    main()
