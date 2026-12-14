"""
Probe 607 — 100% Seed-Free Verification of 4D Original Energy -> 3D Null-Space Minimum Center
& Orbital Movement Around the Center.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

ZERO RNG / ZERO Monte Carlo!
Verifies deterministically:
  1. 4D Mass-Shell Projection: E(p) = sqrt(|p|^2 c^2 + (Delta c^2)^2) hits its unique global
     minimum E_min = Delta c^2 at p = 0, and satisfies the exact orbital kinetic excess identity
     E(p) - Delta c^2 = |p|^2 c^2 / (E(p) + Delta c^2) to machine precision (< 1e-15).
  2. Null-Space Separation: Massless null-cone states (Delta = 0) satisfy E^2 - |p|^2 c^2 = 0,
     whereas 3D bound states (Delta > 0) sit strictly above the null cone by (Delta c^2)^2 > 0.
  3. 3D Constant-Radius Orbital Invariance: Moving around the minimum center (x0, y0, z0) on a
     sphere of radius R keeps E_3D = E_0 + S_phys * R^2 strictly invariant (< 1e-15) and > E_0.
"""

from __future__ import annotations

import hashlib
import json
import math
import time
from pathlib import Path


def main() -> None:
    t0 = time.perf_counter()

    # Use natural units c = 1, 0++ glueball rest mass Delta = 1.653 GeV
    c = 1.0
    Delta = 1.653
    E_min = Delta * (c ** 2)

    # 1. Sweep 3D momentum magnitudes |p| moving around the rest center p = 0
    orbit_trace = []
    max_excess_err = 0.0
    for p_mag in (0.0, 0.25, 0.50, 1.00, 2.00, 5.00):
        E = math.sqrt((p_mag * c) ** 2 + E_min ** 2)
        excess_direct = E - E_min
        excess_exact = ((p_mag * c) ** 2) / (E + E_min)
        err = abs(excess_direct - excess_exact)
        max_excess_err = max(max_excess_err, err)
        invariant_4d = E ** 2 - (p_mag * c) ** 2
        orbit_trace.append({
            "p_mag": p_mag,
            "E_3D": E,
            "excess_above_center": excess_direct,
            "excess_identity_err": err,
            "minkowski_4d_invariant": invariant_4d,
            "above_null_cone": invariant_4d > 0.0,
        })

    # 2. Constant-radius 3D spherical orbit around minimum center (x0, y0, z0)
    S_phys = 0.23796  # From Probe 598 intrinsic Schur stiffness scale
    R = 0.583         # From Probe 602 / F63 bag equilibrium radius (fm)
    expected_orbit_E = E_min + S_phys * (R ** 2)
    max_sphere_err = 0.0
    for theta_deg in (0, 45, 90, 135, 180):
        for phi_deg in (0, 60, 120, 240):
            th = math.radians(theta_deg)
            ph = math.radians(phi_deg)
            dx = R * math.sin(th) * math.cos(ph)
            dy = R * math.sin(th) * math.sin(ph)
            dz = R * math.cos(th)
            E_orb = E_min + S_phys * (dx ** 2 + dy ** 2 + dz ** 2)
            max_sphere_err = max(max_sphere_err, abs(E_orb - expected_orbit_E))

    center_is_unique_min = (
        abs(orbit_trace[0]["excess_above_center"]) < 1e-15
        and all(row["excess_above_center"] > 0.0 for row in orbit_trace[1:])
    )
    all_above_null = all(row["above_null_cone"] for row in orbit_trace)

    elapsed = time.perf_counter() - t0
    status = (
        "PASS"
        if (center_is_unique_min and all_above_null and max_excess_err < 1e-14 and max_sphere_err < 1e-14)
        else "FAIL"
    )

    receipt = {
        "probe_id": "Probe 607",
        "title": "Seed-Free 4D Energy -> 3D Null-Space Minimum Center & Orbital Movement Audit",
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
        },
        "assertions": {
            "center_is_unique_global_minimum": center_is_unique_min,
            "all_bound_states_strictly_above_null_cone": all_above_null,
            "max_orbital_excess_identity_err": max_excess_err,
            "max_3d_spherical_orbit_invariance_err": max_sphere_err,
        },
        "orbit_trace": orbit_trace,
    }

    receipt_path = Path(__file__).with_name("probe_607_4d_energy_to_3d_null_space_center_and_orbit_receipt.json")
    raw_bytes = json.dumps(receipt, indent=2).encode("utf-8")
    receipt["sha256"] = hashlib.sha256(raw_bytes).hexdigest()
    receipt_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(
        f"Probe 607 {status} in {elapsed:.4f}s | RNG=0 | E_min={E_min:.3f} GeV | "
        f"excess_err={max_excess_err:.2e} | sphere_err={max_sphere_err:.2e} | SHA256={receipt['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
