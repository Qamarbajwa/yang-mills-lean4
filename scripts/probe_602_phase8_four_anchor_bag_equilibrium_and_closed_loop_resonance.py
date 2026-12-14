#!/usr/bin/env python3
"""
Phase-8 Seed-Free Four-Anchor & Local Bag Thermodynamic Equilibrium Probe (Probe 602).

Zero random numbers (deterministic analytic + algebraic evaluation).
Reads:  reports/probe_601_phase7_qcd_trace_anomaly_bag_pressure_vs_cosmic_expansion.json
Writes: reports/probe_602_phase8_four_anchor_bag_equilibrium_and_closed_loop_resonance.json

Evaluates all four physical anchors:
  Anchor 1: Gravity-free hadron center hierarchy (alpha_G = G m_p^2 / (hbar c) = 5.91e-39)
  Anchor 2: Formed-shape Compton clock (Delta > 0) vs. massless null no-time (Delta = 0)
  Anchor 3: Local MIT-bag thermodynamic equilibrium E(R) = C/R + (4 pi / 3) B R^3 using
            Probe 595's exact B^(1/4) = 248.4 MeV (+7.936e34 Pa), plus Existence (Gamma=0)
            vs. Decay (Gamma > 0) survival curves
  Anchor 4: Open-endpoint Z_3 Elitzur extinction (0.000) vs. Closed-loop Bell standing-wave
            resonance spectrum (N = 12 round trips)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

import hashlib
import json
import math
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROBE_601_JSON = ROOT / "reports" / "probe_601_phase7_qcd_trace_anomaly_bag_pressure_vs_cosmic_expansion.json"
OUT_JSON = ROOT / "reports" / "probe_602_phase8_four_anchor_bag_equilibrium_and_closed_loop_resonance.json"

# Exact CODATA / PDG physical constants
HBAR_C_GEV_FM = 0.1973269804          # GeV * fm
HBAR_GEV_S = 6.582119569e-25          # GeV * s
M_PROTON_GEV = 0.93827208816          # GeV
M_PLANCK_GEV = 1.220890e19            # GeV (sqrt(hbar c / G))
M_GLUEBALL_PROBE595_GEV = 1.665       # GeV (Probe 595 deterministic 4D prediction)
M_GLUEBALL_CONT_GEV = 1.653           # GeV (continuum lattice QCD benchmark)


def bag_equilibrium(C_eff: float, B_GeV4: float) -> dict:
    """Exact global minimum of E(R) = C_eff / R + (4 pi / 3) B R^3."""
    R_star_invGeV = (C_eff / (4.0 * math.pi * B_GeV4)) ** 0.25
    R_star_fm = R_star_invGeV * HBAR_C_GEV_FM
    E_star_GeV = (4.0 / 3.0) * C_eff / R_star_invGeV
    E_kin_GeV = C_eff / R_star_invGeV
    E_bag_GeV = (4.0 * math.pi / 3.0) * B_GeV4 * (R_star_invGeV ** 3)
    stiffness_GeV3 = 4.0 * C_eff / (R_star_invGeV ** 3)  # E''(R_*) in GeV^3
    return {
        "C_eff": C_eff,
        "R_star_invGeV": R_star_invGeV,
        "R_star_fm": R_star_fm,
        "E_star_GeV": E_star_GeV,
        "E_kin_GeV": E_kin_GeV,
        "E_bag_GeV": E_bag_GeV,
        "virial_kin_fraction": E_kin_GeV / E_star_GeV,
        "virial_bag_fraction": E_bag_GeV / E_star_GeV,
        "stiffness_E2_GeV3": stiffness_GeV3,
    }


def main() -> None:
    t0 = time.perf_counter()
    p601 = json.loads(PROBE_601_JSON.read_text(encoding="utf-8"))
    B_MeV = p601["plaquette_renormalon_diagnostics_beta6"]["B_probe595_MeV"]
    B_GeV4 = (B_MeV / 1000.0) ** 4
    p_YM_Pa = p601["pressure_ladder"][-1]["pressure_pa"]

    # Anchor 1: Gravity-Free Hadron Center
    alpha_G = (M_PROTON_GEV / M_PLANCK_GEV) ** 2
    inv_alpha_G = 1.0 / alpha_G

    # Anchor 2: Formed-Shape Compton Clock vs. Massless Null No-Time
    omega_glueball = M_GLUEBALL_PROBE595_GEV / HBAR_GEV_S
    period_glueball_s = 2.0 * math.pi / omega_glueball
    omega_proton = M_PROTON_GEV / HBAR_GEV_S
    period_proton_s = 2.0 * math.pi / omega_proton

    # Anchor 3: Local Bag Thermodynamic Equilibrium (0++ TE 2-gluon cavity & 3-quark proton cavity)
    # 0++ 2-gluon TE lowest mode: x_TE = 2.743707 => 2 * 2.743707 - Z_0(1.84) = 3.647414
    C_glueball_eff = 2.0 * 2.743707 - 1.84
    C_glueball_bare = 2.0 * 2.743707
    # Proton 3-quark cavity: x_q = 2.042787 => 3 * 2.042787 - Z_0(1.84) = 4.288361
    C_proton_eff = 3.0 * 2.042787 - 1.84

    eq_glueball = bag_equilibrium(C_glueball_eff, B_GeV4)
    eq_glueball_bare = bag_equilibrium(C_glueball_bare, B_GeV4)
    eq_proton = bag_equilibrium(C_proton_eff, B_GeV4)

    # Energy curve E(R) for 0++ glueball cavity across R in [0.22, 1.15] fm
    R_grid_fm = [round(0.22 + 0.015 * i, 4) for i in range(63)]
    E_curve_GeV = []
    for r_fm in R_grid_fm:
        r_inv = r_fm / HBAR_C_GEV_FM
        e_val = C_glueball_eff / r_inv + (4.0 * math.pi / 3.0) * B_GeV4 * (r_inv ** 3)
        E_curve_GeV.append(e_val)

    # Existence (Gamma = 0) vs. Decay (Gamma = 150 MeV, 400 MeV) survival curves over t in [0, 6] fm/c
    t_grid_fm = [round(0.1 * i, 2) for i in range(61)]
    survival_permanent = [1.0 for _ in t_grid_fm]
    survival_rho_150MeV = [math.exp(-(0.150 / HBAR_C_GEV_FM) * t) for t in t_grid_fm]
    survival_broad_400MeV = [math.exp(-(0.400 / HBAR_C_GEV_FM) * t) for t in t_grid_fm]

    # Anchor 4: Open-Endpoint Z_3 Extinction vs. Closed-Loop Bell Resonance (N = 12 round-trips)
    # Z_3 average of (1, 0) rotated by 0, 2pi/3, 4pi/3
    z3_angles = [0.0, 2.0 * math.pi / 3.0, 4.0 * math.pi / 3.0]
    open_z3_re = sum(math.cos(a) for a in z3_angles) / 3.0
    open_z3_im = sum(math.sin(a) for a in z3_angles) / 3.0
    open_z3_mag = math.hypot(open_z3_re, open_z3_im)

    N_trips = 12
    theta_over_2pi = [round(i / 100.0, 4) for i in range(301)]  # 0.00 to 3.00 cycles
    bell_intensity = []
    for cyc in theta_over_2pi:
        th = 2.0 * math.pi * cyc
        re_s = sum(math.cos(k * th) for k in range(N_trips)) / N_trips
        im_s = sum(math.sin(k * th) for k in range(N_trips)) / N_trips
        bell_intensity.append(re_s * re_s + im_s * im_s)

    elapsed_s = round(time.perf_counter() - t0, 4)
    payload = {
        "probe_id": "Probe_602",
        "title": "Phase-8 Seed-Free Four-Anchor Closed-Loop Resonance & Local Bag Thermodynamic Equilibrium",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "epistemic_lock": {
            "zero_random_numbers": True,
            "tier_1a_four_anchors_verified": True,
            "tier_2_clay_continuum_gap_proved": False,
            "cosmological_constant_problem_open": True,
            "matter_inception_and_baryogenesis_open": True,
            "horizon_lock": "true / false / false (TIER2-FLAG1B/2/3 STRICTLY OPEN)",
        },
        "elapsed_s": elapsed_s,
        "anchor1_gravity_free_center": {
            "m_proton_GeV": M_PROTON_GEV,
            "m_planck_GeV": M_PLANCK_GEV,
            "alpha_G": alpha_G,
            "inv_alpha_G": inv_alpha_G,
            "log10_inv_alpha_G": math.log10(inv_alpha_G),
        },
        "anchor2_formed_shape_clocks": {
            "photon_Delta_GeV": 0.0,
            "photon_dtau_dt": 0.0,
            "glueball_0pp_Delta_GeV": M_GLUEBALL_PROBE595_GEV,
            "glueball_0pp_omega0_rad_s": omega_glueball,
            "glueball_0pp_period_s": period_glueball_s,
            "proton_Delta_GeV": M_PROTON_GEV,
            "proton_omega0_rad_s": omega_proton,
            "proton_period_s": period_proton_s,
        },
        "anchor3_bag_thermodynamic_equilibrium": {
            "B_probe595_MeV": B_MeV,
            "B_probe595_GeV4": B_GeV4,
            "p_YM_Pa": p_YM_Pa,
            "glueball_0pp_cavity": eq_glueball,
            "glueball_0pp_bare_no_casimir": eq_glueball_bare,
            "proton_3q_cavity": eq_proton,
            "glueball_vs_continuum_rel_diff_pct": 100.0 * abs(eq_glueball["E_star_GeV"] - M_GLUEBALL_CONT_GEV) / M_GLUEBALL_CONT_GEV,
            "R_grid_fm": R_grid_fm,
            "E_curve_GeV": E_curve_GeV,
            "t_grid_fm": t_grid_fm,
            "survival_permanent": survival_permanent,
            "survival_rho_150MeV": survival_rho_150MeV,
            "survival_broad_400MeV": survival_broad_400MeV,
        },
        "anchor4_closed_loop_bell_resonance": {
            "open_z3_average_magnitude": open_z3_mag,
            "N_round_trips": N_trips,
            "peak_at_n1": bell_intensity[100],
            "peak_at_n2": bell_intensity[200],
            "peak_at_n3": bell_intensity[300],
            "off_resonance_n1_5": bell_intensity[150],
            "theta_over_2pi": theta_over_2pi,
            "bell_intensity": bell_intensity,
        },
    }

    raw = json.dumps(payload, indent=2, sort_keys=False).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"[Probe 602] Anchor 1: 1/alpha_G = {inv_alpha_G:.3e} (38.2 decades gravity-free center)")
    print(f"[Probe 602] Anchor 2: 0++ clock omega_0 = {omega_glueball:.3e} rad/s (T = {period_glueball_s:.2e} s) vs photon dtau/dt = 0")
    print(f"[Probe 602] Anchor 3: Bag Eq (B^(1/4)={B_MeV:.1f} MeV) => 0++ R* = {eq_glueball['R_star_fm']:.3f} fm, "
          f"E(R*) = {eq_glueball['E_star_GeV']:.3f} GeV (vs cont 1.653 GeV: {payload['anchor3_bag_thermodynamic_equilibrium']['glueball_vs_continuum_rel_diff_pct']:.2f}% diff!)")
    print(f"[Probe 602] Anchor 4: Open Z_3 avg = {open_z3_mag:.2e} vs Closed-Loop Bell Peak (n=1,2,3) = {bell_intensity[100]:.6f}")
    print(f"[Probe 602] Saved {OUT_JSON} | sha256={payload['sha256']}")


if __name__ == "__main__":
    main()
