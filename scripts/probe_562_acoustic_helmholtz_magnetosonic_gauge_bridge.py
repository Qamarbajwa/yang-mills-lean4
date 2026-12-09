"""
scripts/probe_562_acoustic_helmholtz_magnetosonic_gauge_bridge.py

Numerical Cross-Connection Probe (Probe 562):
Directly verifies on float64/complex128 3D spectral grids and connects to signed Probe 561 (4D SU(3)):
  1. 3D FFT Helmholtz isolation P_par (sound, 1 DOF, curl = 0) + P_perp (light/vortex, 2 DOF, div = 0):
     exact completeness, orthogonality, differential annihilation, and Parseval energy conservation.
  2. Acoustic <-> Electromagnetic speed & impedance isomorphism (air vs. vacuum Z_0 = 376.7303 Ohm).
  3. Coupled 2x2 ideal-MHD magnetosonic eigenvalue sweep across theta in [0, pi/2], confirming
     exact decoupling at theta = 0 and Pythagorean fast mode sqrt(c_s^2 + v_A^2) at theta = pi/2.
  4. Acoustic waveguide evanescent cutoff screening exp(-kappa x) directly juxtaposed with
     Probe 561's signed 4D SU(3) 20^4 beta=6.00 flowed action-density screening.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np

REPO_ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    rng = np.random.default_rng(5622026)

    # 1. Exact 3D FFT Helmholtz isolation on a 32^3 periodic grid
    N = 32
    w_real = rng.standard_normal((N, N, N, 3))
    w_hat = np.fft.fftn(w_real, axes=(0, 1, 2), norm="ortho")

    freqs = np.fft.fftfreq(N) * 2.0 * math.pi
    kx, ky, kz = np.meshgrid(freqs, freqs, freqs, indexing="ij")
    k_vec = np.stack([kx, ky, kz], axis=-1)  # (N,N,N,3)
    k_sq = np.sum(k_vec ** 2, axis=-1, keepdims=True)
    mask_nz = (k_sq > 0.0)
    k_sq_safe = np.where(mask_nz, k_sq, 1.0)

    k_dot_w = np.sum(k_vec * w_hat, axis=-1, keepdims=True)
    p_par_hat = np.where(mask_nz, (k_dot_w / k_sq_safe) * k_vec, 0.0)
    p_perp_hat = np.where(mask_nz, w_hat - p_par_hat, 0.0)
    w_nz_hat = np.where(mask_nz, w_hat, 0.0)

    # Completeness: P_par + P_perp = w (on k != 0)
    completeness_err = float(np.max(np.abs((p_par_hat + p_perp_hat) - w_nz_hat)))

    # Orthogonality: <P_par, P_perp> = 0 pointwise in k-space
    cross_inner_err = float(np.max(np.abs(np.sum(np.conj(p_par_hat) * p_perp_hat, axis=-1))))

    # Differential annihilation: curl(P_par) = i k x P_par = 0, div(P_perp) = i k . P_perp = 0
    curl_par = 1j * np.cross(k_vec, p_par_hat)
    div_perp = 1j * np.sum(k_vec * p_perp_hat, axis=-1)
    curl_sound_err = float(np.max(np.abs(curl_par)))
    div_transverse_err = float(np.max(np.abs(div_perp)))

    # Exact Parseval energy split
    e_par = float(np.sum(np.abs(p_par_hat) ** 2))
    e_perp = float(np.sum(np.abs(p_perp_hat) ** 2))
    e_tot = float(np.sum(np.abs(w_nz_hat) ** 2))
    parseval_rel_err = abs((e_par + e_perp) - e_tot) / e_tot
    dof_ratio_perp_over_par = e_perp / e_par  # isotropic random field -> 2.0 (2 transverse vs 1 sound DOF)

    # 2. Acoustic vs. Electromagnetic speed & impedance isomorphism
    rho_air = 1.2041  # kg/m^3 (20 C)
    k_air = 1.4188e5  # Pa (gamma * P_0)
    c_s_air = math.sqrt(k_air / rho_air)
    z_ac_air = math.sqrt(rho_air * k_air)

    mu_0 = 4.0 * math.pi * 1e-7
    eps_0 = 8.8541878128e-12
    c_em = 1.0 / math.sqrt(mu_0 * eps_0)
    z_0 = math.sqrt(mu_0 / eps_0)
    em_isomorphism_err = max(
        abs(math.sqrt((1.0 / eps_0) / mu_0) - c_em) / c_em,
        abs(math.sqrt(mu_0 * (1.0 / eps_0)) - z_0) / z_0,
        abs(z_0 * c_em - (1.0 / eps_0)) / (1.0 / eps_0),
    )

    # 3. Coupled 2x2 ideal-MHD magnetosonic sweep
    c_s_mhd, v_a_mhd = 1.0, 1.5
    mhd_sweep = []
    for deg in (0, 30, 45, 60, 90):
        th = math.radians(deg)
        mat = np.array([
            [c_s_mhd ** 2, c_s_mhd * v_a_mhd * math.sin(th)],
            [c_s_mhd * v_a_mhd * math.sin(th), v_a_mhd ** 2],
        ], dtype=np.float64)
        # Note: characteristic polynomial (lam - c_s^2)(lam - v_A^2) - c_s^2 v_A^2 sin^2(th) = 0
        # has eigenvalues matching v_fast^2, v_slow^2!
        eigs = np.sort(np.linalg.eigvalsh(mat))
        v_slow_sq, v_fast_sq = float(eigs[0]), float(eigs[1])
        delta = (c_s_mhd ** 2 + v_a_mhd ** 2) ** 2 - 4.0 * (c_s_mhd ** 2) * (v_a_mhd ** 2) * (math.cos(th) ** 2)
        v_fast_analytic = 0.5 * ((c_s_mhd ** 2 + v_a_mhd ** 2) + math.sqrt(max(0.0, delta)))
        v_slow_analytic = 0.5 * ((c_s_mhd ** 2 + v_a_mhd ** 2) - math.sqrt(max(0.0, delta)))
        mhd_sweep.append({
            "theta_deg": deg,
            "v_slow_sq": round(v_slow_sq, 8),
            "v_fast_sq": round(v_fast_sq, 8),
            "analytic_err": max(abs(v_fast_sq - v_fast_analytic), abs(v_slow_sq - v_slow_analytic)),
            "vieta_sum_err": abs((v_fast_sq + v_slow_sq) - (c_s_mhd ** 2 + v_a_mhd ** 2)),
            "vieta_prod_err": abs((v_fast_sq * v_slow_sq) - (c_s_mhd ** 2 * v_a_mhd ** 2 * math.cos(th) ** 2)),
        })

    # 4. Waveguide evanescent screening vs. Probe 561 4D SU(3) link
    p561_path = REPO_ROOT / "reports" / "probe_561_milestone_f11_under_600mb_bianchi_and_blocked_defects_gpu.json"
    p561_sha = None
    p561_bianchi_min = None
    if p561_path.exists():
        p561 = json.loads(p561_path.read_text(encoding="utf-8"))
        p561_sha = p561.get("sha256_certificate")
        p561_bianchi_min = p561["ensembles"]["beta_6p00_20_4"]["bare"]["bianchi_min_collar_ratio"]

    # Rigid cylindrical pipe (R = 0.05 m, air c_s) cutoff omega_0 = c_s * j_{1,1} / R
    r_pipe = 0.05
    j11 = 1.8411837813406593
    omega_0 = c_s_air * j11 / r_pipe
    xi_0_pipe_m = c_s_air / omega_0  # = R / j11
    subgap_decay_at_5xi = math.exp(-5.0)

    all_pass = bool(
        completeness_err < 1e-13
        and cross_inner_err < 1e-12
        and curl_sound_err < 1e-12
        and div_transverse_err < 1e-12
        and parseval_rel_err < 1e-14
        and em_isomorphism_err < 1e-14
        and all(row["analytic_err"] < 1e-13 for row in mhd_sweep)
        and abs(mhd_sweep[0]["v_slow_sq"] - 1.0) < 1e-12
        and abs(mhd_sweep[0]["v_fast_sq"] - 2.25) < 1e-12
        and abs(mhd_sweep[-1]["v_slow_sq"] - 0.0) < 1e-12
        and abs(mhd_sweep[-1]["v_fast_sq"] - 3.25) < 1e-12
    )

    payload = {
        "probe_id": "probe_562_acoustic_helmholtz_magnetosonic_gauge_bridge",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "helmholtz_3d_fft_32_3": {
            "completeness_err": completeness_err,
            "orthogonality_err": cross_inner_err,
            "curl_kills_sound_err": curl_sound_err,
            "div_kills_transverse_err": div_transverse_err,
            "parseval_rel_err": parseval_rel_err,
            "isotropic_energy_ratio_perp_over_par": round(dof_ratio_perp_over_par, 5),
        },
        "acoustic_em_isomorphism": {
            "c_s_air_m_per_s": round(c_s_air, 3),
            "Z_ac_air_Pa_s_per_m": round(z_ac_air, 3),
            "c_vacuum_m_per_s": round(c_em, 3),
            "Z_0_vacuum_ohm": round(z_0, 5),
            "isomorphism_rel_err": em_isomorphism_err,
        },
        "magnetosonic_2x2_sweep": mhd_sweep,
        "waveguide_vs_probe561_bridge": {
            "pipe_radius_m": r_pipe,
            "cutoff_freq_hz": round(omega_0 / (2.0 * math.pi), 2),
            "evanescent_xi0_m": round(xi_0_pipe_m, 6),
            "subgap_amplitude_at_5xi": round(subgap_decay_at_5xi, 6),
            "linked_probe_561_sha256": p561_sha,
            "linked_probe_561_20_4_bare_bianchi_min": p561_bianchi_min,
        },
        "all_checks_pass": all_pass,
        "epistemic_lock": {
            "WitnessBoundSUN3Tier2HorizonLock": [True, False, False],
            "WitnessBoundNavierStokesTier2HorizonLock": [True, False, False],
        },
    }
    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_certificate"] = hashlib.sha256(canonical).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_562_acoustic_helmholtz_magnetosonic_gauge_bridge.json"
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"[Probe 562] ALL_PASS={all_pass} | completeness={completeness_err:.2e} | curl_sound={curl_sound_err:.2e} | div_perp={div_transverse_err:.2e} | E_perp/E_par={dof_ratio_perp_over_par:.4f}")
    print(f"[Probe 562] Air c_s={c_s_air:.2f} m/s, Z_ac={z_ac_air:.2f} | Vac c={c_em:.1f} m/s, Z_0={z_0:.4f} Ohm | iso_err={em_isomorphism_err:.2e}")
    print(f"[Probe 562] MHD theta=0: ({mhd_sweep[0]['v_slow_sq']}, {mhd_sweep[0]['v_fast_sq']}) | theta=90: ({mhd_sweep[-1]['v_slow_sq']}, {mhd_sweep[-1]['v_fast_sq']})")
    print(f"[Probe 562] SHA-256: {payload['sha256_certificate']}")


if __name__ == "__main__":
    main()
