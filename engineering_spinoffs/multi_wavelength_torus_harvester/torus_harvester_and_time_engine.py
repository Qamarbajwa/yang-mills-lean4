"""Orthogonal Torus Multi-Wavelength Harvester, Critical Time-Rate Matching,
and Symmetric Strang-Trotter Time-Slicing Engine (Companion to YM211-YM213).

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

from dataclasses import dataclass
import math
from typing import Dict, List, Sequence, Tuple
import numpy as np


@dataclass(frozen=True)
class TorusHarvesterConfig:
    """Physical parameters for an orthogonal toroidal optical/IR waveguide P-N ring."""

    absorption_coeff_m_inv: float      # mu [1/m]
    diffusion_length_m: float          # L_d [m]
    major_radius_m: float              # R [m]
    minor_radius_m: float              # r [m] (must satisfy 0 < r < R)
    toroidal_laps: int                 # N_laps >= 1
    ring_capture_lifetime_s: float     # tau_c = 1 / gamma_c [s]
    carrier_extract_lifetime_s: float  # tau_a = 1 / gamma_a [s]


def temporal_coupled_mode_efficiency(tau_c_s: float, tau_a_s: float) -> float:
    """Computes eta_coupled = 4*gamma_c*gamma_a / (gamma_c + gamma_a)^2 in (0, 1].

    Reaches exact 1.0 (zero reflection) iff tau_c_s == tau_a_s (YM213 Theorem 3b).
    """
    if tau_c_s <= 0.0 or tau_a_s <= 0.0:
        raise ValueError("Lifetimes tau_c_s and tau_a_s must be strictly positive.")
    gamma_c = 1.0 / tau_c_s
    gamma_a = 1.0 / tau_a_s
    return (4.0 * gamma_c * gamma_a) / ((gamma_c + gamma_a) ** 2)


def evaluate_planar_vs_torus_harvester(cfg: TorusHarvesterConfig) -> Dict[str, float]:
    """Compares collinear planar wafer ceiling mu*L_d against an N-lap orthogonal torus."""
    mu = cfg.absorption_coeff_m_inv
    Ld = cfg.diffusion_length_m
    R = cfg.major_radius_m
    r = cfg.minor_radius_m
    N = cfg.toroidal_laps

    if not (mu > 0 and Ld > 0 and R > r > 0 and N >= 1):
        raise ValueError("Invalid physical geometry or material parameters.")

    # Exact maximum of (1 - exp(-mu*d)) * exp(-d/Ld) occurs at d* = ln(1 + mu*Ld) / mu
    d_opt = math.log(1.0 + mu * Ld) / mu
    eta_planar_opt = (1.0 - math.exp(-mu * d_opt)) * math.exp(-d_opt / Ld)
    planar_ceiling_mu_Ld = mu * Ld

    optical_path_m = 2.0 * math.pi * R * float(N)
    eta_torus_internal = (1.0 - math.exp(-mu * optical_path_m)) * math.exp(-r / Ld)
    eta_coupled = temporal_coupled_mode_efficiency(
        cfg.ring_capture_lifetime_s, cfg.carrier_extract_lifetime_s
    )
    eta_torus_total = eta_coupled * eta_torus_internal

    return {
        "planar_optimal_thickness_m": d_opt,
        "eta_planar_max": eta_planar_opt,
        "planar_ceiling_mu_Ld": planar_ceiling_mu_Ld,
        "torus_optical_path_m": optical_path_m,
        "eta_torus_internal": eta_torus_internal,
        "eta_temporal_coupled": eta_coupled,
        "eta_torus_total": eta_torus_total,
        "gain_over_planar_max": eta_torus_total / eta_planar_opt,
        "beats_planar_ceiling": float(eta_torus_total > planar_ceiling_mu_Ld),
    }


def evaluate_strang_vs_lie_trotter_su3(tau: float) -> Dict[str, float]:
    """Benchmarks non-commuting Hermitian SU(3) generators under Lie vs. Strang time steps."""
    if tau <= 0.0:
        raise ValueError("Time step tau must be positive.")

    # Gell-Mann lambda_1 + 0.5*lambda_8 (electric A) and lambda_2 + 0.7*lambda_5 (magnetic B)
    A = np.array(
        [
            [0.5, 1.0, 0.0],
            [1.0, 0.5, 0.0],
            [0.0, 0.0, -1.0],
        ],
        dtype=np.complex128,
    )
    B = np.array(
        [
            [0.0, -1.0j, -0.7j],
            [1.0j, 0.0, 0.0],
            [0.7j, 0.0, 0.0],
        ],
        dtype=np.complex128,
    )
    ident = np.eye(3, dtype=np.complex128)
    comm = A @ B - B @ A

    L_step = (ident - tau * A) @ (ident - tau * B)
    P_half = ident - 0.5 * tau * A
    Q_mid = ident - tau * B
    S_step = P_half @ Q_mid @ P_half

    lie_skew_err = float(np.linalg.norm((L_step - L_step.conj().T) - (tau ** 2) * comm))
    lie_nonherm_norm = float(np.linalg.norm(L_step - L_step.conj().T))
    strang_nonherm_norm = float(np.linalg.norm(S_step - S_step.conj().T))

    eig_L = np.linalg.eigvals(L_step)
    eig_S = np.linalg.eigvals(S_step)

    return {
        "tau": tau,
        "commutator_frobenius_norm": float(np.linalg.norm(comm)),
        "lie_skew_identity_err": lie_skew_err,
        "lie_nonhermitian_norm": lie_nonherm_norm,
        "strang_nonhermitian_norm": strang_nonherm_norm,
        "lie_max_imag_eig": float(np.max(np.abs(eig_L.imag))),
        "strang_max_imag_eig": float(np.max(np.abs(eig_S.imag))),
    }


def evaluate_tandem_and_rectenna(
    bands_flux_and_energies: Sequence[Tuple[float, float, float]],
    omega_rad_s: float,
    tau_rc_s: float,
    T_cold_K: float,
    T_hot_K: float,
) -> Dict[str, float]:
    """Evaluates selective multi-bandgap tandem cascade, Carnot limit, and RC rectenna cutoff.

    Each tuple in bands_flux_and_energies is (photon_flux, bandgap_eV, photon_energy_eV)
    ordered with strictly increasing bandgaps and bandgap_eV <= photon_energy_eV.
    """
    if not (0.0 < T_cold_K < T_hot_K):
        raise ValueError("Temperatures must satisfy 0 < T_cold_K < T_hot_K.")
    if len(bands_flux_and_energies) < 2:
        raise ValueError("Provide at least two spectral bands.")

    lowest_bg = bands_flux_and_energies[0][1]
    p_incident = 0.0
    p_single = 0.0
    p_tandem = 0.0
    for flux, bg_ev, ph_ev in bands_flux_and_energies:
        if not (flux > 0.0 and 0.0 < bg_ev <= ph_ev):
            raise ValueError("Each band requires flux > 0 and 0 < bandgap <= photon_energy.")
        p_incident += flux * ph_ev
        p_single += flux * lowest_bg
        p_tandem += flux * bg_ev

    carnot_limit = 1.0 - (T_cold_K / T_hot_K)
    u = omega_rad_s * tau_rc_s
    eta_rc = 1.0 / (1.0 + u * u)

    return {
        "p_incident_ev_s": p_incident,
        "p_single_junction_ev_s": p_single,
        "p_tandem_window_ev_s": p_tandem,
        "tandem_gain_ev_s": p_tandem - p_single,
        "eta_single_spectrum": p_single / p_incident,
        "eta_tandem_spectrum": p_tandem / p_incident,
        "carnot_thermal_ceiling": carnot_limit,
        "rectenna_omega_tau_rc": u,
        "rectenna_rc_transfer": eta_rc,
    }
