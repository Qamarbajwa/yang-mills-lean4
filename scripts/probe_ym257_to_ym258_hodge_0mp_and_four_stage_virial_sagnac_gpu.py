"""RTX A2000 GPU Probe 20: YM257 4D Hodge 0-+ Projectors & YM258 4-Stage Virial Equivalence + c^-4 Kerr Sagnac.

Verifies YM257-YM258 in FP64 on CUDA (NVIDIA RTX A2000 8GB Laptop GPU):
  1. YM257: 262,144 random 6D chromoelectromagnetic (E, B) states testing 6 = 3_SD + 3_ASD projectors,
            parity-odd 0-+ Pontryagin flip (P v, *6 P v) = -(v, *6 v), and Bogomol'nyi |2 E.B| <= ||E||^2 + ||B||^2.
  2. YM258: 262,144 confined 3D radiation+bag pockets testing Poincare-Laue-Tolman virial cancellation
            (4/3 - 1/3 = 2 - 1 = 1), plus exact Earth c^-3 (28.60 nm) vs c^-4 (95.40 as) Kerr Sagnac telemetry.

Author: Qamar Munawer
Date: November 28, 2026
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
import pathlib
import time
import torch


REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT_JSON = REPO_ROOT / "probes" / "probe_ym257_to_ym258_hodge_0mp_and_four_stage_virial_sagnac.json"


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"
    dtype = torch.float64
    torch.manual_seed(20261128)

    # -------------------------------------------------------------------------
    # 1. YM257: 6x6 Hodge Star, SD/ASD Projectors & 0-+ Pseudoscalar Parity Flip
    # -------------------------------------------------------------------------
    I3 = torch.eye(3, device=device, dtype=dtype)
    Z3 = torch.zeros((3, 3), device=device, dtype=dtype)
    star6 = torch.cat([torch.cat([Z3, I3], dim=1), torch.cat([I3, Z3], dim=1)], dim=0)
    I6 = torch.eye(6, device=device, dtype=dtype)
    P_sd = 0.5 * (I6 + star6)
    P_asd = 0.5 * (I6 - star6)
    P_par = torch.diag(torch.tensor([-1.0, -1.0, -1.0, 1.0, 1.0, 1.0], device=device, dtype=dtype))

    star_inv_err = float(torch.max(torch.abs(star6 @ star6 - I6)).item())
    proj_idem_err = float(
        max(
            torch.max(torch.abs(P_sd @ P_sd - P_sd)).item(),
            torch.max(torch.abs(P_asd @ P_asd - P_asd)).item(),
            torch.max(torch.abs(P_sd @ P_asd)).item(),
        )
    )
    parity_swap_err = float(torch.max(torch.abs(P_par @ P_sd @ P_par - P_asd)).item())
    tr_sd = float(torch.trace(P_sd).item())
    tr_asd = float(torch.trace(P_asd).item())

    N = 262144
    V = torch.randn((N, 6), device=device, dtype=dtype)
    V_sd = V @ P_sd.T
    V_asd = V @ P_asd.T
    V_star = V @ star6.T
    V_par = V @ P_par.T
    V_par_star = V_par @ star6.T

    pontryagin = torch.sum(V * V_star, dim=-1)
    edotb_2 = 2.0 * torch.sum(V[:, :3] * V[:, 3:], dim=-1)
    pontryagin_ident_err = float(torch.max(torch.abs(pontryagin - edotb_2)).item())

    chiral_diff = torch.sum(V_sd * V_sd, dim=-1) - torch.sum(V_asd * V_asd, dim=-1)
    chiral_diff_err = float(torch.max(torch.abs(chiral_diff - pontryagin)).item())

    parity_0mp_flip_err = float(torch.max(torch.abs(torch.sum(V_par * V_par_star, dim=-1) + pontryagin)).item())
    parity_0pp_even_err = float(
        torch.max(torch.abs(torch.sum(V_par * V_par, dim=-1) - torch.sum(V * V, dim=-1))).item()
    )
    bogomolnyi_violations = int(torch.sum(torch.abs(pontryagin) > torch.sum(V * V, dim=-1) + 1e-13).item())

    # -------------------------------------------------------------------------
    # 2. YM258: Poincare-Laue-Tolman Virial Equivalence & Earth c^-4 Kerr Sagnac
    # -------------------------------------------------------------------------
    E_pocket = torch.exp(torch.randn(N, device=device, dtype=dtype))
    Vol_pocket = torch.exp(torch.randn(N, device=device, dtype=dtype))
    c_val = 299792458.0

    P_rad = E_pocket / (3.0 * Vol_pocket)
    P_conf = -E_pocket / (3.0 * Vol_pocket)

    m_inert_rad = (E_pocket + P_rad * Vol_pocket) / (c_val**2)
    m_grav_rad = (E_pocket + 3.0 * P_rad * Vol_pocket) / (c_val**2)
    m_exact = E_pocket / (c_val**2)

    rad_43_err = float(torch.max(torch.abs(m_inert_rad - (4.0 / 3.0) * m_exact) / m_exact).item())
    rad_2_err = float(torch.max(torch.abs(m_grav_rad - 2.0 * m_exact) / m_exact).item())

    m_inert_tot = (E_pocket + (P_rad + P_conf) * Vol_pocket) / (c_val**2)
    m_grav_tot = (E_pocket + 3.0 * (P_rad + P_conf) * Vol_pocket) / (c_val**2)
    virial_equiv_rel_err = float(
        max(
            torch.max(torch.abs(m_inert_tot - m_exact) / m_exact).item(),
            torch.max(torch.abs(m_grav_tot - m_exact) / m_exact).item(),
            torch.max(torch.abs(m_inert_tot - m_grav_tot) / m_exact).item(),
        )
    )

    # Earth Kerr Sagnac c^-3 meters vs c^-4 seconds check
    G_si = 6.67430e-11
    M_earth = 5.9722e24
    R_earth = 6378137.0
    Omega_earth = 7.2921159e-5
    I_earth = 0.3307 * M_earth * (R_earth**2)
    J_earth = I_earth * Omega_earth

    delta_L_kerr_m = 4.0 * math.pi * G_si * J_earth / ((c_val**3) * R_earth)
    delta_t_kerr_s = 4.0 * math.pi * G_si * J_earth / ((c_val**4) * R_earth)
    delta_t_kin_s = 2.0 * math.pi * Omega_earth * (R_earth**2) / (c_val**2)

    dim_bridge_rel_err = abs(delta_L_kerr_m - c_val * delta_t_kerr_s) / delta_L_kerr_m
    ratio_obs = delta_t_kerr_s / delta_t_kin_s
    ratio_formula = 2.0 * (G_si * M_earth / (R_earth * c_val**2)) * (I_earth / (M_earth * R_earth**2))
    ratio_rel_err = abs(ratio_obs - ratio_formula) / ratio_formula

    if device.type == "cuda":
        torch.cuda.synchronize()
    elapsed = time.perf_counter() - t0

    all_pass = bool(
        star_inv_err < 1e-15
        and proj_idem_err < 1e-15
        and parity_swap_err < 1e-15
        and tr_sd == 3.0
        and tr_asd == 3.0
        and pontryagin_ident_err < 1e-13
        and chiral_diff_err < 1e-13
        and parity_0mp_flip_err < 1e-13
        and parity_0pp_even_err < 1e-13
        and bogomolnyi_violations == 0
        and rad_43_err < 1e-14
        and rad_2_err < 1e-14
        and virial_equiv_rel_err < 1e-14
        and dim_bridge_rel_err < 1e-15
        and ratio_rel_err < 1e-15
        and 28.5e-9 < delta_L_kerr_m < 28.7e-9
        and 95.0e-18 < delta_t_kerr_s < 95.8e-18
        and 207.0e-9 < delta_t_kin_s < 207.8e-9
    )

    report = {
        "probe": "Probe 20 — YM257 4D Hodge 0-+ Projectors & YM258 4-Stage Virial Equivalence + c^-4 Kerr Sagnac",
        "author": "Qamar Munawer",
        "date": "2026-11-28",
        "methodology_note": "ai is being used as a tool",
        "status": "verified-finite",
        "open_horizon_lock": "STRICTLY OPEN",
        "device": gpu_name,
        "elapsed_seconds": round(elapsed, 4),
        "all_pass": all_pass,
        "ym257_hodge_self_dual_and_0mp_pseudoscalar": {
            "samples": N,
            "star_involution_err": star_inv_err,
            "projector_algebra_err": proj_idem_err,
            "parity_sd_asd_swap_err": parity_swap_err,
            "trace_sd": tr_sd,
            "trace_asd": tr_asd,
            "pontryagin_ident_err": pontryagin_ident_err,
            "chiral_diff_err": chiral_diff_err,
            "parity_0mp_flip_err": parity_0mp_flip_err,
            "parity_0pp_even_err": parity_0pp_even_err,
            "bogomolnyi_bound_violations": bogomolnyi_violations,
        },
        "ym258_virial_equivalence_and_kerr_sagnac_c4": {
            "pockets_tested": N,
            "unconfined_rad_43_rel_err": rad_43_err,
            "unconfined_rad_2x_rel_err": rad_2_err,
            "confined_virial_equivalence_rel_err": virial_equiv_rel_err,
            "earth_kerr_path_shift_nm": round(delta_L_kerr_m * 1e9, 4),
            "earth_kerr_time_shift_as": round(delta_t_kerr_s * 1e18, 4),
            "earth_kinematic_sagnac_ns": round(delta_t_kin_s * 1e9, 4),
            "kerr_to_kinematic_ratio": ratio_obs,
            "dim_bridge_rel_err": dim_bridge_rel_err,
            "ratio_formula_rel_err": ratio_rel_err,
        },
    }

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps(report, indent=2))
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
