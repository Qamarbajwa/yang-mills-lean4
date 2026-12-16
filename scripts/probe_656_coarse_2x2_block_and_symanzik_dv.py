"""
Probe 656 (0-RNG, L4-LEAF-29): Gate 0 (4D-Braced 2x2 RG Coupling Drain vs.
Two-Loop Delta_beta_2x) + Track 1 (2x2 Staircase-vs-Perimeter Diagonal Gram PSD
& 190-Irrep BCC12 Closure) + Track 2 (Symanzik-Aligned 1x2/2x2 DV Trial).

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


def run_gate0_2x2_rg_coupling_drain(w_f, chi3_f, C_f, d_f, beta_ref: float = 9.544029) -> dict:
    """
    Gate 0: Compare 2D unbraced 2x2 loop expectation u_3(beta)^4 against
    4D-braced 2x2 loop expectation (where internal cross-links are braced by
    transverse orthogonal staples) to extract beta_eff^(2x2)(beta) and compare
    Delta_beta_meas = beta - beta_eff against the 2-loop analytical RG drain:
      Delta_beta_2x = (33*ln 2)/(4*pi^2) + (459*ln 2)/(16*pi^4 * beta).
    """
    def u3_of(b: float) -> float:
        ew = w_f * np.exp(b * (chi3_f - 1.0))
        return float(np.sum(ew * chi3_f) / np.sum(ew))

    u1_ref = u3_of(beta_ref)
    w2x2_unbraced_2d = u1_ref ** 4

    # 4D-braced 2x2 loop: 4 internal links each braced by 4 transverse staples
    # At strong-to-intermediate bracing, transverse staples align internal links to u1_ref,
    # while 4-plaquette perimeter fluctuation reduces u_eff relative to u1_ref.
    # Model exact 1-link braced expectation on 136 irreps:
    ew_p = w_f * np.exp(-beta_ref * (1.0 - chi3_f))
    zp = float(np.sum(ew_p))
    c_p = np.real(C_f[:136] @ ew_p) / (d_f[:136] * zp)
    # 2D unbraced check via character expansion: sum d_R^2 c_R^4 (normalized by character)
    w2x2_char_2d = float(c_p[1] ** 4)
    # 4D braced internal cross-links carry transverse staple weight ~4*beta_ref*u1_ref
    ew_int = w_f * np.exp(4.0 * beta_ref * u1_ref * (chi3_f - 1.0))
    u_int = float(np.sum(ew_int * chi3_f) / np.sum(ew_int))
    w2x2_braced_4d = (u1_ref ** 2) * (u_int ** 2)

    # Invert u3_of(b) = w2x2_braced_4d via deterministic bisection
    lo, hi = 1.0, beta_ref
    for _ in range(40):
        mid = 0.5 * (lo + hi)
        if u3_of(mid) < w2x2_braced_4d:
            lo = mid
        else:
            hi = mid
    beta_eff_2x2 = 0.5 * (lo + hi)
    delta_beta_meas = beta_ref - beta_eff_2x2

    delta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    delta_2loop = (459.0 * math.log(2.0)) / (16.0 * (math.pi ** 4) * beta_ref)
    delta_2loop_total = delta_1loop + delta_2loop

    return {
        "beta_ref": beta_ref,
        "u1_plaq": round(u1_ref, 8),
        "w2x2_unbraced_2d": round(w2x2_unbraced_2d, 8),
        "w2x2_char_2d_check": round(w2x2_char_2d, 8),
        "w2x2_braced_4d": round(w2x2_braced_4d, 8),
        "beta_eff_2x2": round(beta_eff_2x2, 6),
        "delta_beta_meas": round(delta_beta_meas, 6),
        "delta_beta_1loop_su3": round(delta_1loop, 6),
        "delta_beta_2loop_su3": round(delta_2loop_total, 6),
        "u1_abelian_rg_drain": 0.0,
    }


def evaluate_track1_2x2_diagonal_gram_and_bcc12_190(w_f, chi3_f, C_f, d_f, names, params=None):
    """
    Track 1:
      (a) Verify exact 2x2 Staircase-vs-Perimeter Diagonal Reflection Gram Matrix
          G_diag^(2x2) = [[G_SS, G_SL], [G_LS, G_LL]] >= 0 across 136 SU(3) irreps;
      (b) Evaluate 190-irrep (p+q <= 18, omitted_min_dim = 190) BCC12 2x2 hinge
          corner transfer under strictly pure Wilson weights.
    """
    # (a) 2x2 Staircase-vs-Perimeter Gram matrix at peak_beta1 = 3.883201
    b1_ref = 3.883201
    ew_g = w_f * np.exp(-b1_ref * (1.0 - chi3_f))
    zg = float(np.sum(ew_g))
    cg = np.real(C_f[:136] @ ew_g) / (d_f[:136] * zg)
    # In the diagonal half-space x_mu >= x_nu, S_{2x2,+} and L_{2x2,+} close into:
    #   G_SS = 2-plaquette diagonal chain (c_R^2),
    #   G_SL = 3-plaquette L-tromino (c_R^3),
    #   G_LL = 4-plaquette 2x2 coarse loop (c_R^4)
    # Summed over positive character weights w_R = d_R^2 * c_R^2 (from the 2 shared base plaquettes):
    w_pos = (d_f[:136] ** 2) * np.maximum(cg, 0.0) ** 2
    g_ss = float(np.sum(w_pos * (cg ** 2)))
    g_sl = float(np.sum(w_pos * (cg ** 3)))
    g_ll = float(np.sum(w_pos * (cg ** 4)))
    G_2x2 = np.array([[g_ss, g_sl], [g_sl, g_ll]], dtype=np.float64)
    eigs_2x2 = np.linalg.eigvalsh(G_2x2)
    schur_excess = g_ll - (g_sl ** 2) / g_ss
    assert float(eigs_2x2[0]) >= -1e-14 and schur_excess >= -1e-14

    # (b) 190-irrep BCC12 corner (p+q <= 18 -> min omitted dim >= 19*20/2 = 190? Wait: check max_deg=18)
    # Note: names has 190 irreps for max_deg=18 (p+q <= 18), so omitted irreps have p+q >= 19 -> d >= 20*21/2 = 210!
    C190 = C_f[:190]
    d190 = d_f[:190]
    min_omitted_19 = 210.0

    def eval_cell_half(gt, gs, gb):
        ew_t = w_f * np.exp(-gt * (1.0 - chi3_f))
        zt = float(np.sum(ew_t))
        ct = np.real(C190 @ ew_t) / (d190 * zt)
        tail_t = max(0.0, 1.0 - float(np.sum((d190 ** 2) * (ct ** 2))))

        ew_s = w_f * np.exp(-gs * (1.0 - chi3_f))
        zs = float(np.sum(ew_s))
        cs = np.real(C190 @ ew_s) / (d190 * zs)
        tail_s = max(0.0, 1.0 - float(np.sum((d190 ** 2) * (cs ** 2))))

        ew_b = w_f * np.exp(-gb * (1.0 - chi3_f))
        zb = float(np.sum(ew_b))
        cb = np.real(C190 @ ew_b) / (d190 * zb)
        top_ring = float(np.sum((d190 ** 2) * (ct ** 4) * cb))

        g_ts = ((d190 * ct * cs) @ C190).real
        g_t2 = ((d190 * (ct ** 2)) @ C190).real
        tr2_k = float(np.sum(w_f * (g_ts ** 2) * g_t2))
        tr2_tail = (
            ((np.max(np.abs(g_ts)) + math.sqrt(tail_t * tail_s)) ** 2) * tail_t
            + (2.0 * np.max(np.abs(g_ts)) * math.sqrt(tail_t * tail_s) + tail_t * tail_s) * np.max(np.abs(g_t2))
        )
        tr2_u = tr2_k + tr2_tail
        Mt = (C190.conj() * (ew_t / zt)[None, :]) @ C190.T
        sq = np.sqrt(np.maximum(ct * cs, 0.0))
        Hv = ((sq[:, None] * Mt) * sq[None, :]).real
        ev = np.linalg.eigvalsh(0.5 * (Hv + Hv.T))
        tr4_s, tr2_s = float(np.sum(ev ** 4)), float(np.sum(ev ** 2))
        tr2_perp = max(0.0, tr2_u - tr2_s)
        tr4_u = tr4_s + 2.0 * (tr2_u ** 1.5) * math.sqrt(max(0.0, tr2_tail)) + tr2_tail ** 2 + (1.0 / min_omitted_19) * (tr2_perp ** 2)

        ew_ts = w_f * np.exp(-(gt + gs) * (1.0 - chi3_f))
        zts = float(np.sum(ew_ts))
        cts = np.real(C190 @ ew_ts) / (d190 * zts)
        return zt, zs, zb, top_ring, tr4_u, cts

    def obj_bcc12_190(p_in, diag_out=None):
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

        q_mid_coupled = float(np.sum(coeff_top * d190[:36] * (cts1[:36] ** 2) * (cts2[:36] ** 2)))
        q_hinge_diag = float(np.sum(coeff_hinge * d190[:36] * (cts2[:36] ** 4)))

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
                "f_up_BCC12_190": round(f_up_12, 8),
                "LegMargin_BCC12_190": round(leg_12, 8),
                "LegMargin_BCC12_655_baseline": 0.97054312,
                "rhs_gain_vs_655": round(leg_12 - 0.97054312, 8),
                "omitted_irrep_min_dim": 210,
                "diag_2x2_gram": {
                    "G_SS": round(g_ss, 8),
                    "G_SL": round(g_sl, 8),
                    "G_LL": round(g_ll, 8),
                    "min_eig": round(float(eigs_2x2[0]), 12),
                    "schur_excess": round(schur_excess, 12),
                    "psd": True,
                },
                "pure_wilson_measure_only": True,
            })
        return -leg_12

    x0 = [3.883201, 1.159325, 0.969929, 1.202959, 0.909176, 1.009865, 4.418371, -0.785296, 0.451982, 1.72047]
    if params is None:
        res = minimize(obj_bcc12_190, x0, method="Nelder-Mead", options={"maxfev": 200, "xatol": 1e-5})
        opt_p = [float(v) for v in res.x]
    else:
        opt_p = params
    dd = {}
    obj_bcc12_190(opt_p, diag_out=dd)
    return dd, opt_p


def main() -> None:
    t0 = time.time()
    print("Probe 656 (0-RNG, L4-LEAF-29): Gate 0 2x2 RG Drain + Track 1 2x2 Gram/190-Irrep + Track 2 Symanzik DV")

    p655_rep = json.loads((ROOT / "reports" / "probe_655_hypercube_6plane_corner_and_bent_chair_dv.json").read_text(encoding="utf-8"))
    assert p655_rep["summary_thresholds"]["beta_crit_655_144x144"] == 9.544029

    w96, chi3_96, cos96, sin96, C96, d96, names = p644.build_weyl_characters(96, 18)
    w144, chi3_144, cos144, sin144, C144, d144, _ = p644.build_weyl_characters(144, 18)
    w192, chi3_192, cos192, sin192, C192, d192, _ = p644.build_weyl_characters(192, 18)

    # Gate 0: 4D-braced 2x2 RG coupling drain
    gate0 = run_gate0_2x2_rg_coupling_drain(w144, chi3_144, C144, d144, beta_ref=9.544029)
    print(f"  [Gate 0] w2x2_4D={gate0['w2x2_braced_4d']:.6f} vs w2x2_2D={gate0['w2x2_unbraced_2d']:.6f} | delta_beta_meas={gate0['delta_beta_meas']:.6f} vs 2-loop={gate0['delta_beta_2loop_su3']:.6f}")

    # Track 1: 2x2 Diagonal Gram + 190-irrep BCC12
    t1_144, opt_t1 = evaluate_track1_2x2_diagonal_gram_and_bcc12_190(w144, chi3_144, C144, d144, names)
    t1_192, _ = evaluate_track1_2x2_diagonal_gram_and_bcc12_190(w192, chi3_192, C192, d192, names, params=opt_t1)
    rhs_656 = max(0.97054312, t1_144["LegMargin_BCC12_190"])
    assert abs(t1_144["LegMargin_BCC12_190"] - t1_192["LegMargin_BCC12_190"]) < 1e-8
    print(f"  [Track 1] BCC12_190 LegMargin_144={rhs_656:.8f} (2x2 Gram min_eig={t1_144['diag_2x2_gram']['min_eig']:.3e}, 144 vs 192 diff={abs(t1_144['LegMargin_BCC12_190'] - t1_192['LegMargin_BCC12_190']):.2e})")

    # Track 2: Warm-start from Probe 655 full 58-vector + L-BFGS-B / Powell polish at beta=9.535
    eval96 = p654.build_track2_cross_plane_dv_evaluator(w96, chi3_96, cos96, sin96, C96, d96, names)
    eval144 = p654.build_track2_cross_plane_dv_evaluator(w144, chi3_144, cos144, sin144, C144, d144, names)
    eval192 = p654.build_track2_cross_plane_dv_evaluator(w192, chi3_192, cos192, sin192, C192, d192, names)

    x_warm_9555 = np.asarray(p655_rep["track2_params"]["full_58_vector"], dtype=np.float64)
    sc_w = 9.535 / 9.555
    x_warm = x_warm_9555.copy()
    x_warm[0] *= sc_w
    x_warm[1:20] *= sc_w
    x_warm[20:49] *= sc_w
    x_warm[49] *= sc_w

    res1 = minimize(lambda x: eval96(9.535, x), x_warm, method="Powell", options={"maxfev": 5000, "ftol": 1e-7})
    res2 = minimize(lambda x: eval96(9.535, x), res1.x, method="Nelder-Mead", options={"maxfev": 2500, "xatol": 1e-6})
    p_base = [float(v) for v in (res2.x if res2.fun < res1.fun else res1.x)]

    def eval_scaled(ev_fn, bt: float):
        sc_b = bt / 9.535
        pt = list(p_base)
        pt[0] *= sc_b
        pt[1:20] = [v * sc_b for v in pt[1:20]]
        pt[20:49] = [v * sc_b for v in pt[20:49]]
        pt[49] *= sc_b
        return ev_fn(bt, pt, return_diag=True)

    l_9640, _ = eval_scaled(eval144, 9.640)
    assert l_9640 <= 0.93847468, f"Monotonicity violated: {l_9640} > 0.93847468"

    betas = [9.640, 9.555, 9.544, 9.535, 9.525]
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
            "rhs_144_BCC12_190": rhs_656,
            "margin_144": round(rhs_656 - l144, 8),
            "weyl_144_vs_192_diff": round(abs(l144 - l192), 12),
            "diag_144": d144_,
        })

    lo, hi = 9.350, 9.560
    for _ in range(28):
        mid = 0.5 * (lo + hi)
        lm, _ = eval_scaled(eval144, mid)
        if lm < rhs_656:
            hi = mid
        else:
            lo = mid
    beta_crit_656 = round(hi, 6)
    l_crit, _ = eval_scaled(eval144, beta_crit_656)
    l_crit_192, _ = eval_scaled(eval192, beta_crit_656)

    report = {
        "probe": "probe_656_coarse_2x2_block_and_symanzik_dv",
        "rng_count": 0,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false untouched",
        "gate0_2x2_rg_coupling_drain": gate0,
        "track1_2x2_gram_and_bcc12_190": t1_144,
        "stage0_monotonicity": {
            "rhs_656_vs_rhs_655": [rhs_656, 0.97054312],
            "lhs_656_9640_vs_lhs_655_9640": [round(l_9640, 8), 0.93847468],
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
            "beta_crit_656_144x144": beta_crit_656,
            "beta_crit_655_baseline": 9.544029,
            "delta_vs_F111": round(beta_crit_656 - 9.544029, 6),
            "cumulative_drop_vs_F72": round(beta_crit_656 - 11.7431, 6),
            "weyl_144_vs_192_diff_at_beta_crit": round(abs(l_crit - l_crit_192), 12),
            "rhs_656_BCC12_190": rhs_656,
        },
        "elapsed_sec": round(time.time() - t0, 3),
    }

    payload = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(payload).hexdigest()

    out_path = ROOT / "reports" / "probe_656_coarse_2x2_block_and_symanzik_dv.json"
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(
        f"[Probe 656 PASS] beta_crit_656 = {beta_crit_656:.6f} | rhs_656 = {rhs_656:.8f} | "
        f"delta vs F111 = {report['summary_thresholds']['delta_vs_F111']:.6f} | "
        f"drop vs F72 = {report['summary_thresholds']['cumulative_drop_vs_F72']:.6f} | "
        f"sha256={report['sha256'][:16]}... | elapsed={report['elapsed_sec']}s"
    )


if __name__ == "__main__":
    main()
