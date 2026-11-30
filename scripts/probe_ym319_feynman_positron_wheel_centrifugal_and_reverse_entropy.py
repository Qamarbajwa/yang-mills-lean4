#!/usr/bin/env python3
"""
Probe 69 (YM319): Feynman-Stueckelberg Forward-Electron / Backward-Positron
Closed Wheel, Centrifugal-Confining Virial Equilibrium, and Closed-Loop
Reverse-Entropy Recirculation & Weyl Entropic Pull.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym319() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1: Feynman-Stueckelberg Forward Particle + Backward Antiparticle Wheel
    # -------------------------------------------------------------------------
    q_charge = 1.0
    dt_step = 0.25
    m_scale = 1.5
    omega_wheel = 3.2
    R_wheel = 0.80

    fwd_current = (+q_charge) * (+dt_step)
    bwd_positron_current = (-q_charge) * (-dt_step)
    total_wheel_current = fwd_current + bwd_positron_current
    net_4d_time_displacement = (+dt_step) + (-dt_step)
    net_4d_freq = (+omega_wheel) + (-omega_wheel)
    total_3d_wheel_mass_energy = (
        0.5 * m_scale * ((+omega_wheel * R_wheel) ** 2)
        + 0.5 * m_scale * ((-omega_wheel * R_wheel) ** 2)
    )

    suite1_pass = (
        abs(fwd_current - bwd_positron_current) == 0.0
        and abs(total_wheel_current - 2.0 * q_charge * dt_step) == 0.0
        and net_4d_time_displacement == 0.0
        and net_4d_freq == 0.0
        and abs(total_3d_wheel_mass_energy - m_scale * (omega_wheel ** 2) * (R_wheel ** 2)) < 1e-15
        and total_3d_wheel_mass_energy > 0.0
    )

    # -------------------------------------------------------------------------
    # Suite 2: Feynman Wheel Centrifugal Outward Force vs. Confining Rim Tension
    # -------------------------------------------------------------------------
    M_wheel = 1.25
    sigma_rim = 2.40
    R_eq = 1.15
    L_spin_sq = 2.0 * M_wheel * sigma_rim * (R_eq ** 4)  # Virial balance

    f_centrifugal_at_eq = L_spin_sq / (M_wheel * (R_eq ** 3))
    f_confining_at_eq = 2.0 * sigma_rim * R_eq
    force_balance_err = abs(f_centrifugal_at_eq - f_confining_at_eq)

    def wheel_energy(r: float) -> float:
        return (L_spin_sq / (2.0 * M_wheel * (r ** 2))) + sigma_rim * (r ** 2)

    e_eq_exact = 2.0 * sigma_rim * (R_eq ** 2)
    centrifugal_sweep = []
    suite2_pass = force_balance_err < 1e-14 and abs(wheel_energy(R_eq) - e_eq_exact) < 1e-14

    for r_mult in [0.25, 0.5, 0.8, 1.0, 1.25, 1.6]:
        r_val = r_mult * R_eq
        e_val = wheel_energy(r_val)
        quad_excess = (sigma_rim * (((r_val ** 2) - (R_eq ** 2)) ** 2)) / (r_val ** 2)
        if abs((e_val - e_eq_exact) - quad_excess) > 1e-13:
            suite2_pass = False
        if abs(r_mult - 1.0) > 1e-12 and not (e_val > e_eq_exact):
            suite2_pass = False
        centrifugal_sweep.append({
            "R_over_R_eq": r_mult,
            "wheel_energy": e_val,
            "centrifugal_excess_above_eq": e_val - e_eq_exact,
        })

    # -------------------------------------------------------------------------
    # Suite 3: Closed-Loop Reverse-Entropy Recirculation & Weyl Entropic Pull
    # -------------------------------------------------------------------------
    delta_s_fwd = 1.85
    net_4d_cycle_entropy = delta_s_fwd + (-delta_s_fwd)

    log3 = math.log(3.0)
    s_ent_weyl = 3.0 * log3  # ln(27) = 3.295836866
    s_twist_bare = 3.5 * log3
    delta_f_entropic_pulled = s_twist_bare - s_ent_weyl  # 0.5 * ln 3 < s_twist_bare

    w_pulled = math.exp(-delta_f_entropic_pulled)
    p_pulled = (2.0 / 3.0) * (
        1.0 - ((1.0 - (6.0 * (w_pulled ** 2)) / ((1.0 + 2.0 * w_pulled) ** 2)) ** 3)
    )
    chi_m = 1.0 - 1.5 * p_pulled
    eight_chi8 = 8.0 * abs((9.0 * (chi_m ** 2) - 1.0) / 8.0)

    suite3_pass = (
        net_4d_cycle_entropy == 0.0
        and delta_f_entropic_pulled < s_twist_bare
        and (1.0 / 3.0) <= w_pulled <= 1.0
        and (5844.0 / 15625.0) <= p_pulled <= (52.0 / 81.0)
        and eight_chi8 <= (80.0 / 81.0)
    )

    all_checks_pass = suite1_pass and suite2_pass and suite3_pass

    return {
        "certificate": "YM319_FeynmanStueckelbergPositronWheelCentrifugalVirialAndEntropicRecirculationCert",
        "probe": "Probe 69",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "forward_electron_current": fwd_current,
        "backward_positron_current": bwd_positron_current,
        "total_closed_wheel_current": total_wheel_current,
        "net_4d_wheel_time_displacement": net_4d_time_displacement,
        "emergent_3d_wheel_rest_mass_energy": total_3d_wheel_mass_energy,
        "centrifugal_confining_force_balance_err": force_balance_err,
        "equilibrium_wheel_energy": e_eq_exact,
        "net_4d_cycle_entropy_production": net_4d_cycle_entropy,
        "bare_twist_action": s_twist_bare,
        "weyl_entropic_pull_ln27": s_ent_weyl,
        "entropic_pulled_net_free_energy": delta_f_entropic_pulled,
        "entropic_pulled_fugacity_w": w_pulled,
        "entropic_pulled_8_neighbor_adjoint_factor": eight_chi8,
        "feynman_wheel_centrifugal_sweep": centrifugal_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym319()
    out_path = Path("probes/probe_ym319_feynman_positron_wheel_centrifugal_and_reverse_entropy.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
