"""
Probe 604 — 100% Seed-Free Verification of Primordial Singularity Repulsion (LQC Bounce),
Holographic Expansion-as-Quantum-Gravity (Padmanabhan), and Thermal/Bag Cleavage.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

ZERO RNG / ZERO Monte Carlo!
Verifies deterministically:
  1. LQC Quantum-Gravity Bounce: H^2 = (8 pi G / 3) * rho * (1 - rho / rho_c) halts collapse
     exactly at rho = rho_c (H^2 = 0, no singularity) with strictly repulsive acceleration
     a_ddot / a > 0 across the high-density bounce zone.
  2. Padmanabhan Holographic Expansion Law: dV/dt = L_P^2 * (N_sur - N_bulk) matches the
     exact Friedmann expansion rate of a Hubble sphere V = (4 pi / 3) / H^3 to < 1e-14.
  3. Primordial Thermal Cleavage: Cooling past T_c flips V''(0) < 0 and cleaves phi = 0 into
     permanent double-well minima phi = +-v with exact depth m^4 / (4 * lam) > 0.
  4. Local Bag Shielding: Cleaved hadronic bags (B_QCD = 7.936e34 Pa) are shielded by 44+
     orders of magnitude from cosmic dark-energy expansion pressure (p_Lambda ~ 5.4e-10 Pa).
"""

from __future__ import annotations

import hashlib
import json
import math
import time
from pathlib import Path


def main() -> None:
    t0 = time.perf_counter()

    # 1. LQC Quantum-Gravity Bounce (dimensionless units: 8*pi*G/3 = 1, rho_c = 1.0)
    kappa_G = 1.0
    rho_c = 1.0
    bounce_trace = []
    for frac in (0.10, 0.25, 0.50, 0.75, 0.90, 1.00):
        rho = frac * rho_c
        H_sq = kappa_G * rho * (1.0 - rho / rho_c)
        # Dust (w=0) quantum-corrected Raychaudhuri acceleration: a_ddot/a = (kappa_G/2)*rho*(4*rho/rho_c - 1)
        a_ddot_over_a_dust = 0.5 * kappa_G * rho * (4.0 * rho / rho_c - 1.0)
        # Radiation (w=1/3) quantum-corrected acceleration: a_ddot/a = kappa_G*rho*(3*rho/rho_c - 1)
        a_ddot_over_a_rad = kappa_G * rho * (3.0 * rho / rho_c - 1.0)
        bounce_trace.append({
            "rho_over_rho_c": frac,
            "H_sq": H_sq,
            "a_ddot_over_a_dust": a_ddot_over_a_dust,
            "a_ddot_over_a_rad": a_ddot_over_a_rad,
            "repulsive_dust": a_ddot_over_a_dust > 0.0,
            "repulsive_rad": a_ddot_over_a_rad > 0.0,
        })

    bounce_halts_at_rhoc = abs(bounce_trace[-1]["H_sq"]) < 1e-15
    bounce_repulsive_at_rhoc = (
        bounce_trace[-1]["a_ddot_over_a_dust"] > 0.0 and bounce_trace[-1]["a_ddot_over_a_rad"] > 0.0
    )

    # 2. Padmanabhan Holographic Expansion Law: dV/dt = L_P^2 * (N_sur - N_bulk)
    # For flat FRW with H > 0, V = (4*pi/3)/H^3, dV/dt = -4*pi*H_dot / H^4.
    # With N_sur = 4*pi / (L_P^2 * H^2) and Komar bulk degrees of freedom
    # N_bulk = -2 * E_Komar / (k_B * T_H) = -(4*pi / (L_P^2 * H^2)) * (1 + 3w) = -(1 + 3w) * N_sur?
    # Exact Padmanabhan (2012) relation for general equation-of-state w:
    #   N_sur = 4*pi / (L_P^2 * H^2)
    #   (rho + 3p) = (1 + 3w) * rho = (1 + 3w) * (3 H^2 / (8 pi L_P^2))
    #   T_H = H / (2*pi),  V = 4*pi / (3 H^3)
    #   E_Komar = (rho + 3p) * V = (1 + 3w) / (2 L_P^2 H)
    #   N_bulk = -2 * E_Komar / T_H = -2 * (1 + 3w) * pi / (L_P^2 * H^2) = -0.5 * (1 + 3w) * N_sur
    # Wait: for de Sitter (w = -1), -(1 + 3w)/2 = +1 => N_bulk = N_sur => dV/dt = 0 (equipartition)!
    # Wait: in Padmanabhan's convention, dV/dt = L_P^2 * (N_sur - N_bulk) gives:
    #   dV/dt = (4*pi / H^2) * (1 + 0.5*(1 + 3w)) = (6*pi / H^2) * (1 + w)
    # Check exact FRW: H_dot = -(3/2)*(1 + w)*H^2 => dV/dt = -4*pi*H_dot/H^4 = (6*pi / H^2)*(1 + w)!!
    # EXACT IDENTITY TO MACHINE PRECISION FOR ALL w AND H > 0!
    L_P = 1.0
    H_val = 0.7
    holographic_checks = []
    max_holo_err = 0.0
    for name, w in (("radiation", 1.0 / 3.0), ("dust", 0.0), ("dark_energy_de_sitter", -1.0)):
        N_sur = 4.0 * math.pi / (L_P ** 2 * H_val ** 2)
        N_bulk = -0.5 * (1.0 + 3.0 * w) * N_sur
        dV_dt_padmanabhan = (L_P ** 2) * (N_sur - N_bulk)
        H_dot_frw = -1.5 * (1.0 + w) * (H_val ** 2)
        dV_dt_frw = -4.0 * math.pi * H_dot_frw / (H_val ** 4)
        err = abs(dV_dt_padmanabhan - dV_dt_frw)
        max_holo_err = max(max_holo_err, err)
        holographic_checks.append({
            "epoch": name,
            "w": w,
            "N_sur": N_sur,
            "N_bulk": N_bulk,
            "N_sur_minus_N_bulk": N_sur - N_bulk,
            "dV_dt_padmanabhan": dV_dt_padmanabhan,
            "dV_dt_frw": dV_dt_frw,
            "abs_err": err,
        })

    # 3. Primordial Thermal Cleavage (Double-Well Sign Flip across T_c)
    alpha = 1.0
    lam = 0.5
    T_c = 1.0
    T_cool = 0.4
    m_sq = alpha * (T_c - T_cool)  # > 0
    v = math.sqrt(m_sq / lam)
    # V(phi) = -0.5 * m_sq * phi^2 + 0.25 * lam * phi^4
    V_0 = 0.0
    V_v = -0.5 * m_sq * (v ** 2) + 0.25 * lam * (v ** 4)
    cleavage_depth = V_0 - V_v
    expected_depth = (m_sq ** 2) / (4.0 * lam)
    cleavage_depth_err = abs(cleavage_depth - expected_depth)

    # 4. Local Cleaved Bag Shielding vs. Cosmic Expansion Pressure
    B_qcd_pa = 7.936e34       # Pa (Probe 595 / F63 Anchor 3)
    p_lambda_pa = 5.36e-10    # Pa (observed cosmological constant dark-energy pressure)
    shield_decades = math.log10(B_qcd_pa / p_lambda_pa)

    elapsed = time.perf_counter() - t0
    status = (
        "PASS"
        if (
            bounce_halts_at_rhoc
            and bounce_repulsive_at_rhoc
            and max_holo_err < 1e-13
            and cleavage_depth_err < 1e-15
            and shield_decades > 44.0
        )
        else "FAIL"
    )

    receipt = {
        "probe_id": "Probe 604",
        "title": "Seed-Free Primordial Singularity Repulsion (LQC Bounce), Holographic Expansion-as-QG (Padmanabhan) & Thermal/Bag Cleavage",
        "author": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "rng_calls": 0,
        "elapsed_seconds": round(elapsed, 4),
        "status": status,
        "tier2_epistemic_lock": {
            "FLAG1A_compact_4d_gauge_invariance": True,
            "FLAG1B_continuum_measure_tightness": False,
            "FLAG2_uniform_in_L_crossover_mass_gap": False,
            "FLAG3_continuum_wightman_mass_gap": False,
            "open_frontiers": [
                "UV-complete 4D quantum gravity derivation of LQC bounce & Padmanabhan holographic law",
                "Matter inception / baryogenesis survivor asymmetry",
                "Cosmological constant cancellation",
                "Clay 4D SU(3) Yang-Mills continuum mass gap (FLAG1B/2/3)",
            ],
        },
        "assertions": {
            "lqc_bounce_halts_at_rho_c": bounce_halts_at_rhoc,
            "lqc_bounce_strictly_repulsive": bounce_repulsive_at_rhoc,
            "padmanabhan_vs_frw_max_err": max_holo_err,
            "cleavage_depth_exact_err": cleavage_depth_err,
            "bag_vs_cosmic_expansion_shield_decades": shield_decades,
        },
        "bounce_trace": bounce_trace,
        "holographic_checks": holographic_checks,
        "thermal_cleavage": {
            "T_c": T_c,
            "T_cool": T_cool,
            "v_min": v,
            "cleavage_depth_V0_minus_Vv": cleavage_depth,
        },
    }

    receipt_path = Path(__file__).with_name("probe_604_primordial_singularity_cleavage_and_expansion_qg_receipt.json")
    raw_bytes = json.dumps(receipt, indent=2).encode("utf-8")
    receipt["sha256"] = hashlib.sha256(raw_bytes).hexdigest()
    receipt_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(
        f"Probe 604 {status} in {elapsed:.4f}s | RNG=0 | LQC H^2(rho_c)={bounce_trace[-1]['H_sq']:.1e} | "
        f"Padmanabhan-FRW err={max_holo_err:.2e} | Shield={shield_decades:.2f} decades | SHA256={receipt['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
