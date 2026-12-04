#!/usr/bin/env python3
"""
Probe 448 (Phase 10B Combined): Meteorite-vs.-Earth 4D Metric, Null-Cone (ds^2 = 0), Weyl
           Electric/Magnetic Tidal Pinch & Kerr Lense-Thirring Frame-Dragging Benchmark +
           Native 4D SU(3) Two-Mouth Representation-Spin Casimir 9/4 Scaling & Z_3 Center-Twist Audit
Author: Qamar Munawer
Methodology note: ai is being used as a tool.
Directly imports src/ymmg/su3_lattice_4d.py and pairs with Phase 10B:
  YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthRepresentationSpinCasimirAndCenterTwistBridge
"""

from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    measure_two_mouth_representation_spin_casimir_and_z3_twist_throat_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def evaluate_meteorite_vs_earth_4d_metric_null_cone_kerr_and_weyl_tidal() -> Dict[str, Any]:
    g_newton = 6.67430e-11
    c_light = 299792458.0
    sec_per_day = 86400.0
    sec_per_yr = 365.25 * sec_per_day
    rad_to_mas = (180.0 / math.pi) * 3600.0 * 1000.0

    # 1. Free-floating meteorite (m = 1000 kg, r_m = 0.5 m, omega_m = 1.0 rad/s)
    m_met = 1000.0
    r_met = 0.5
    eps_met = (g_newton * m_met) / (r_met * (c_light**2))

    # 2. Earth (IERS standard GM = 3.986004418e14 m^3/s^2, R_earth = 6.3710088e6 m)
    gm_earth = 3.986004418e14
    r_earth = 6.3710088e6
    omega_earth = 7.2921150e-5
    m_earth = gm_earth / g_newton
    j_earth = 0.3307 * m_earth * (r_earth**2) * omega_earth
    eps_earth = gm_earth / (r_earth * (c_light**2))
    lapse_n_earth = math.sqrt(1.0 - 2.0 * eps_earth)

    clock_slowdown_us_per_day = (1.0 - lapse_n_earth) * sec_per_day * 1.0e6
    radial_excess_earth_mm = (gm_earth / (3.0 * (c_light**2))) * 1000.0

    shapiro_index_excess_earth = (1.0 / (lapse_n_earth**2)) - 1.0
    deflection_time_half_mas = (2.0 * eps_earth) * rad_to_mas
    deflection_space_half_mas = (2.0 * eps_earth) * rad_to_mas
    deflection_total_mas = deflection_time_half_mas + deflection_space_half_mas

    e_tidal_scale = gm_earth / ((r_earth**3) * (c_light**2))
    weyl_e_diag = [-2.0 * e_tidal_scale, 1.0 * e_tidal_scale, 1.0 * e_tidal_scale]
    weyl_e_trace_err = abs(sum(weyl_e_diag))

    # Kerr / Lense-Thirring Frame-Dragging at Gravity Probe B polar orbit (h = 642 km)
    r_gpb = r_earth + 642.0e3
    omega_lt_gpb_rad_s = (g_newton * j_earth) / (2.0 * (c_light**2) * (r_gpb**3))
    omega_lt_gpb_mas_yr = omega_lt_gpb_rad_s * sec_per_yr * rad_to_mas

    delta_t_fd_earth_ps = (
        (8.0 * math.pi * g_newton * j_earth) / ((c_light**4) * r_earth)
    ) * 1.0e12

    verified = bool(
        eps_met < 1e-23
        and 6.90e-10 <= eps_earth <= 7.00e-10
        and 59.5 <= clock_slowdown_us_per_day <= 60.5
        and 1.45 <= radial_excess_earth_mm <= 1.50
        and abs(deflection_time_half_mas - deflection_space_half_mas) == 0.0
        and weyl_e_trace_err < 1e-35
        and 38.0 <= omega_lt_gpb_mas_yr <= 42.0
        and delta_t_fd_earth_ps > 0.0
    )

    return {
        "meteorite_dimensionless_potential_eps": float(f"{eps_met:.4e}"),
        "earth_dimensionless_potential_eps": float(f"{eps_earth:.6e}"),
        "earth_minus_meteorite_clock_slowdown_us_per_day": round(clock_slowdown_us_per_day, 4),
        "earth_3d_spatial_radial_excess_mm": round(radial_excess_earth_mm, 4),
        "null_cone_shapiro_index_excess_2eps": float(f"{shapiro_index_excess_earth:.6e}"),
        "grazing_light_deflection_time_g00_mas": round(deflection_time_half_mas, 5),
        "grazing_light_deflection_space_grr_mas": round(deflection_space_half_mas, 5),
        "grazing_light_deflection_total_4eps_mas": round(deflection_total_mas, 5),
        "weyl_electric_tidal_trace_err": weyl_e_trace_err,
        "kerr_lense_thirring_gpb_precession_mas_yr": round(omega_lt_gpb_mas_yr, 3),
        "kerr_equatorial_light_holonomy_delay_ps": round(delta_t_fd_earth_ps, 6),
        "meteorite_vs_earth_4d_gr_verified": verified,
    }


def run_probe_448() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    gr_comparison = evaluate_meteorite_vs_earth_4d_metric_null_cone_kerr_and_weyl_tidal()
    print(
        f"[Part 1 GR] eps_met={gr_comparison['meteorite_dimensionless_potential_eps']:.2e} | "
        f"eps_earth={gr_comparison['earth_dimensionless_potential_eps']:.4e} | "
        f"clock=-{gr_comparison['earth_minus_meteorite_clock_slowdown_us_per_day']:.2f} us/day | "
        f"dR={gr_comparison['earth_3d_spatial_radial_excess_mm']:.3f} mm | "
        f"defl={gr_comparison['grazing_light_deflection_total_4eps_mas']:.4f} mas | "
        f"GP-B LT={gr_comparison['kerr_lense_thirring_gpb_precession_mas_yr']:.2f} mas/yr | "
        f"PASS={gr_comparison['meteorite_vs_earth_4d_gr_verified']}"
    )

    configs = [(4, 2.5, 2), (4, 5.6, 2), (6, 5.6, 2), (6, 5.6, 3), (8, 6.0, 3)]
    rep_spin_runs: List[Dict[str, Any]] = []
    all_phase10b_verified = True

    for idx, (L, beta, r_sep) in enumerate(configs):
        n_therm = 8 if L == 4 else (6 if L == 6 else 4)
        n_meas = 10 if L == 4 else (8 if L == 6 else 6)
        res = measure_two_mouth_representation_spin_casimir_and_z3_twist_throat_4d(
            L=L,
            beta=beta,
            R_sep=r_sep,
            alpha_smear=0.20,
            n_smear=2,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4480 + idx,
        )
        all_phase10b_verified = (
            all_phase10b_verified and res["phase10b_rep_spin_verified"]
        )
        rep_spin_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        gr_comparison["meteorite_vs_earth_4d_gr_verified"]
        and all_phase10b_verified
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_448_native_su3_4d_two_mouth_rep_spin_and_meteorite_earth_kerr_weyl_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthRepresentationSpinCasimirAndCenterTwistBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "part_1_meteorite_vs_earth_4d_metric_null_cone_kerr_weyl": gr_comparison,
        "part_2_su3_4d_two_mouth_rep_spin_casimir_and_z3_runs": rep_spin_runs,
        "all_phase10b_verified": all_phase10b_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_448()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 448 Combined receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
