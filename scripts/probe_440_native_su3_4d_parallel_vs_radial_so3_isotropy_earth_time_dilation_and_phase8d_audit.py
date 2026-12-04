#!/usr/bin/env python3
"""
Probe 440-B: Native 4D SU(3) Parallel-vs-Radial SO(3) Rotational Isotropy Restoration,
             Radially Warped Temporal Lapse N(r) Gauge Invariance, Earth Radial Time-Dilation
             Benchmark (1 mm JILA -> 33 cm NIST -> 450 m Tokyo Skytree -> 20,184 km GPS) &
             Milky Way / Solar System CMB Dipole Audit.

Author: Qamar Munawer
Paired Lean 4 Module:
  YangMillsBlueprint.PhysicalMechanism.Native4DParallelVsRadialSO3IsotropyAndWarpedLapseGaugeBridge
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
    measure_parallel_vs_radial_so3_isotropy_and_warped_lapse_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def evaluate_earth_radial_time_dilation_and_cmb_dipole_benchmarks() -> Dict[str, Any]:
    gm_earth = 3.986004418e14
    r_earth = 6.3710088e6
    c_light = 299792458.0
    sec_per_day = 86400.0

    def radial_potential_phi_over_c2(r_m: float) -> float:
        return -gm_earth / (r_m * (c_light**2))

    phi_surface = radial_potential_phi_over_c2(r_earth)

    df_f_jila_gr = radial_potential_phi_over_c2(r_earth + 1.0e-3) - phi_surface
    df_f_jila_obs = 1.09e-19

    df_f_nist_gr = radial_potential_phi_over_c2(r_earth + 0.33) - phi_surface
    df_f_nist_obs = 3.60e-17

    df_f_skytree_gr = radial_potential_phi_over_c2(r_earth + 450.0) - phi_surface
    skytree_ns_per_day_gr = df_f_skytree_gr * sec_per_day * 1.0e9
    skytree_ns_per_day_obs = 4.26

    r_gps_m = r_earth + 20.184e6
    df_f_gps_gr_radial = radial_potential_phi_over_c2(r_gps_m) - phi_surface
    v_gps_m_s = math.sqrt(gm_earth / r_gps_m)
    df_f_gps_sr_velocity = -0.5 * ((v_gps_m_s / c_light) ** 2)
    gps_gr_us_per_day = df_f_gps_gr_radial * sec_per_day * 1.0e6
    gps_sr_us_per_day = df_f_gps_sr_velocity * sec_per_day * 1.0e6
    gps_net_us_per_day = gps_gr_us_per_day + gps_sr_us_per_day
    gps_uncorrected_drift_km_per_day = (gps_net_us_per_day * 1.0e-6) * c_light / 1000.0

    t_cmb_k = 2.72548
    v_sun_cmb_km_s = 369.82
    v_local_group_cmb_km_s = 627.0
    dipole_sun_mk = t_cmb_k * (v_sun_cmb_km_s * 1000.0 / c_light) * 1000.0
    dipole_planck_obs_mk = 3.36208

    benchmarks_ok = bool(
        abs(df_f_jila_gr - df_f_jila_obs) < 0.05e-19
        and abs(df_f_nist_gr - df_f_nist_obs) < 0.15e-17
        and 3.8 <= skytree_ns_per_day_gr <= 4.5
        and 45.0 <= gps_gr_us_per_day <= 46.5
        and -7.5 <= gps_sr_us_per_day <= -6.9
        and 38.0 <= gps_net_us_per_day <= 39.2
        and abs(dipole_sun_mk - dipole_planck_obs_mk) < 0.01
    )

    return {
        "jila_1mm_sr87_df_over_f_gr": float(f"{df_f_jila_gr:.4e}"),
        "nist_33cm_al_plus_df_over_f_gr": float(f"{df_f_nist_gr:.4e}"),
        "tokyo_skytree_450m_ns_per_day_gr": round(skytree_ns_per_day_gr, 4),
        "tokyo_skytree_450m_ns_per_day_obs": skytree_ns_per_day_obs,
        "gps_20184km_gr_radial_us_per_day": round(gps_gr_us_per_day, 4),
        "gps_20184km_sr_orbital_us_per_day": round(gps_sr_us_per_day, 4),
        "gps_20184km_net_us_per_day": round(gps_net_us_per_day, 4),
        "gps_uncorrected_nav_drift_km_per_day": round(gps_uncorrected_drift_km_per_day, 3),
        "solar_system_cmb_dipole_pred_mK": round(dipole_sun_mk, 5),
        "solar_system_cmb_dipole_planck_obs_mK": dipole_planck_obs_mk,
        "local_group_cmb_velocity_km_s": v_local_group_cmb_km_s,
        "earth_radial_and_cmb_benchmarks_verified": benchmarks_ok,
    }


def run_probe() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    earth_radial_benchmarks = evaluate_earth_radial_time_dilation_and_cmb_dipole_benchmarks()

    configs = [(4, 2.5), (4, 5.6), (6, 5.6), (8, 5.6)]
    su3_radial_runs: List[Dict[str, Any]] = []
    all_su3_radial_verified = True

    for idx, (L, beta) in enumerate(configs):
        n_therm = 8 if L == 4 else (6 if L == 6 else 4)
        n_meas = 10 if L == 4 else (8 if L == 6 else 6)
        res = measure_parallel_vs_radial_so3_isotropy_and_warped_lapse_4d(
            L=L,
            beta=beta,
            r_schwarzschild_lattice=0.15,
            alpha_smear=0.22,
            n_smear=3,
            n_therm=n_therm,
            n_meas=n_meas,
            eps=0.22,
            seed=4400 + idx,
        )
        all_su3_radial_verified = all_su3_radial_verified and res["parallel_radial_and_lapse_verified"]
        su3_radial_runs.append(res)

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        earth_radial_benchmarks["earth_radial_and_cmb_benchmarks_verified"]
        and all_su3_radial_verified
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_440_native_su3_4d_parallel_vs_radial_so3_isotropy_earth_time_dilation_and_phase8d_audit",
        "author": "Qamar Munawer",
        "module": "YangMillsBlueprint.PhysicalMechanism.Native4DParallelVsRadialSO3IsotropyAndWarpedLapseGaugeBridge",
        "imports_src_ymmg_su3_lattice_4d": True,
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "part_1_earth_radial_time_dilation_and_cmb_dipole": earth_radial_benchmarks,
        "part_2_su3_4d_parallel_vs_radial_so3_isotropy_and_warped_lapse_runs": su3_radial_runs,
        "all_su3_radial_verified": all_su3_radial_verified,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    e = receipt["part_1_earth_radial_time_dilation_and_cmb_dipole"]
    print(f"[{receipt['status']}] Probe 440-B Radial/Lapse -> {out_path} ({receipt['elapsed_seconds']}s)")
    print(
        f"  Earth GR: JILA(1mm)={e['jila_1mm_sr87_df_over_f_gr']:.3e}, "
        f"Skytree(450m)={e['tokyo_skytree_450m_ns_per_day_gr']} ns/d, "
        f"GPS={e['gps_20184km_gr_radial_us_per_day']}+{e['gps_20184km_sr_orbital_us_per_day']}="
        f"{e['gps_20184km_net_us_per_day']} us/d ({e['gps_uncorrected_nav_drift_km_per_day']} km/d), "
        f"CMB dipole={e['solar_system_cmb_dipole_pred_mK']} mK"
    )
    for r in receipt["part_2_su3_4d_parallel_vs_radial_so3_isotropy_and_warped_lapse_runs"]:
        print(
            f"  SU(3) L={r['L']}, beta={r['beta']}: lapse=[{r['lapse_min_at_origin']},{r['lapse_max_at_outer_shell']}], "
            f"rand_g_err={r['max_warped_lapse_random_gauge_err']:.2e}, "
            f"tree_g_err={r['max_warped_lapse_temporal_tree_gauge_err']:.2e}, "
            f"SO3 aniso={r['so3_anisotropy_defect_var_unsmeared']}->{r['so3_anisotropy_defect_var_smeared']} "
            f"(ratio={r['so3_isotropy_restoration_ratio']})"
        )
    print(f"  SHA-256: {receipt['sha256_receipt']}")
    if receipt["status"] != "PASS":
        sys.exit(1)


if __name__ == "__main__":
    main()
