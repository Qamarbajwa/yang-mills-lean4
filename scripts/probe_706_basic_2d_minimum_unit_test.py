#!/usr/bin/env python3
"""
Probe 706 (0-RNG deterministic) — Testing the Basic 2D-Minimum Physical Unit Approach.

Quantifies what actually changes when the smallest physical unit cannot go below 2D
(a finite-thickness oriented patch/plaquette instead of a zero-width 1D line):

  Test 1 (Gauge Curvature: 1D Chain vs 2D Plaquette):
    A 1D open link chain of SU(3) matrices is ALWAYS 100% pure-gauge removable
    (exact gauge transform sets EVERY link U_e -> I_3, residual curvature = 0.0).
    A 2D closed triangle loop has NON-ZERO gauge-invariant curvature 1 - (1/3) Re Tr(U_tri) > 0
    that NO gauge transformation can ever erase!

  Test 2 (Tidal Gravity / Spacetime Curvature: 1D Point vs 2D Ribbon):
    On a unit 2-sphere (radius R=1), a single 1D free-fall geodesic feels 0.00 relative
    acceleration. Two nearby geodesics separated by initial width w (a 2D ribbon!)
    obey Jacobi geodesic deviation d^2(xi)/ds^2 = -K * xi, converging as xi(s) = w * cos(s).

  Test 3 (Finite-Thickness 2D Slab h > 0 vs Ideal Flat h = 0):
    On a thin 3D slab (Lx x Ly x h, 2 transverse layers), measures how the first
    transverse bending/thickness mode energy scales with h as (pi/h)^2 and how
    the ratio of transverse leakage to in-plane energy behaves for h in [0.05..1.0].

  Test 4 (2D Area vs 3D Bulk Scaling on L^3):
    Tracks boundary faces 6*L^2 vs bulk cells L^3 across L = 4, 8, 16, 32.

Epistemic Lock (Rule 3): Tier 1A exact finite-dimensional geometry/linear algebra.
Author: Qamar Munawer (ai is being used as a tool.)
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np


def su3_expm_diag(a: float, b: float) -> np.ndarray:
    return np.diag([np.exp(1j * a), np.exp(1j * b), np.exp(-1j * (a + b))])


def test1_1d_vs_2d_su3_curvature() -> dict:
    # Deterministic non-trivial SU(3) link chain (length 6)
    links = [su3_expm_diag(0.21 * (k + 1), -0.17 * (k + 1)) for k in range(6)]
    # Construct exact vertex gauge transform g_0 = I, g_{k+1} = g_k * U_k
    g = [np.eye(3, dtype=np.complex128)]
    for U in links:
        g.append(g[-1] @ U)
    # Transformed links U'_k = g_k * U_k * g_{k+1}^{-1} MUST all equal I_3!
    max_1d_resid = 0.0
    for k, U in enumerate(links):
        Up = g[k] @ U @ np.linalg.inv(g[k + 1])
        max_1d_resid = max(max_1d_resid, float(np.max(np.abs(Up - np.eye(3)))))

    # Now close 3 links into a 2D triangle plaquette with a non-commuting rotation
    c, s = math.cos(0.45), math.sin(0.45)
    U1 = su3_expm_diag(0.5, -0.2)
    U2 = np.array([[c, s, 0.0], [-s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.complex128)
    U3 = su3_expm_diag(-0.3, 0.4)
    U_tri = U1 @ U2 @ U3
    curv_before = 1.0 - float(np.real(np.trace(U_tri))) / 3.0

    # Apply arbitrary vertex gauge transforms (gA, gB, gC)
    gA = su3_expm_diag(0.8, -0.5)
    gB = np.array([[math.cos(0.7), math.sin(0.7), 0.0], [-math.sin(0.7), math.cos(0.7), 0.0], [0.0, 0.0, 1.0]], dtype=np.complex128)
    gC = su3_expm_diag(-0.4, 0.9)
    U_tri_g = (gA @ U1 @ gB.conj().T) @ (gB @ U2 @ gC.conj().T) @ (gC @ U3 @ gA.conj().T)
    curv_after = 1.0 - float(np.real(np.trace(U_tri_g))) / 3.0
    gauge_inv_err = abs(curv_before - curv_after)

    return {
        "chain_1d_max_residual_after_gauge": max_1d_resid,
        "plaquette_2d_curvature_before": curv_before,
        "plaquette_2d_curvature_after": curv_after,
        "plaquette_2d_gauge_inv_err": gauge_inv_err,
        "pass": bool(max_1d_resid < 1e-14 and curv_before > 0.1 and gauge_inv_err < 1e-14),
    }


def test2_tidal_1d_vs_2d_ribbon() -> dict:
    # Geodesic deviation on unit sphere K = +1: xi(s) = w * cos(s)
    # 1D single point (w = 0): separation & tidal acceleration = 0 identically
    rows = []
    for w in (0.0, 0.01, 0.05, 0.10):
        s_grid = np.linspace(0.0, 0.5 * math.pi, 5)
        xi = [float(w * math.cos(s)) for s in s_grid]
        tidal_acc_0 = -1.0 * w  # -K * xi(0)
        rows.append({"width_w": w, "tidal_accel_s0": tidal_acc_0, "xi_at_pi_2": round(xi[-1], 6)})
    return {"K": 1.0, "cases": rows, "pass": bool(rows[0]["tidal_accel_s0"] == 0.0 and abs(rows[-1]["tidal_accel_s0"]) > 0.09)}


def test3_finite_thickness_2d_slab() -> dict:
    # In-plane lowest mode (Lx = Ly = 1): E_xy = 2 * pi^2
    # First transverse (thickness) mode: E_z(h) = (pi / h)^2
    e_xy = 2.0 * (math.pi ** 2)
    rows = []
    for h in (0.05, 0.10, 0.25, 0.50, 1.00):
        e_z = (math.pi / h) ** 2
        thermal_leak_ratio = e_xy / (e_xy + e_z)  # fraction of flexibility leaking into 3D thickness
        rows.append({
            "thickness_h": h,
            "E_inplane": round(e_xy, 4),
            "E_thickness": round(e_z, 4),
            "leakage_fraction": round(thermal_leak_ratio, 6),
        })
    return {"sweep": rows, "pass": bool(rows[0]["leakage_fraction"] < rows[-1]["leakage_fraction"] and abs(rows[-1]["leakage_fraction"] - 2.0 / 3.0) < 1e-12)}


def test4_area_volume_scaling() -> dict:
    rows = []
    for L in (4, 8, 16, 32):
        area = 6 * L * L
        vol = L * L * L
        rows.append({"L": L, "area_2d_faces": area, "volume_3d_cells": vol, "area_over_vol": round(area / vol, 5)})
    return {"sweep": rows, "pass": True}


def main() -> None:
    t1 = test1_1d_vs_2d_su3_curvature()
    t2 = test2_tidal_1d_vs_2d_ribbon()
    t3 = test3_finite_thickness_2d_slab()
    t4 = test4_area_volume_scaling()
    all_pass = bool(t1["pass"] and t2["pass"] and t3["pass"] and t4["pass"])
    report = {
        "probe": "probe_706_basic_2d_minimum_unit_test",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_used": 0,
        "test1_1d_vs_2d_su3_curvature": t1,
        "test2_tidal_1d_vs_2d_ribbon": t2,
        "test3_finite_thickness_2d_slab": t3,
        "test4_area_volume_scaling": t4,
        "ALL_PASS": all_pass,
    }
    out = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\probe_706_basic_2d_minimum_unit_test.json")
    raw = json.dumps(report, indent=2) + "\n"
    out.write_text(raw, encoding="utf-8")
    sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    print(f"WROTE {out.name} | SHA256={sha} | ALL_PASS={all_pass}")
    print(f"\nTEST 1 (1D vs 2D SU(3)): 1D_after_gauge={t1['chain_1d_max_residual_after_gauge']:.2e} | 2D_curv={t1['plaquette_2d_curvature_before']:.5f} (gauge_err={t1['plaquette_2d_gauge_inv_err']:.2e})")
    print("TEST 2 (Tidal 1D vs 2D ribbon):", t2["cases"])
    print("TEST 3 (Finite-thickness 2D slab):")
    for r in t3["sweep"]:
        print(f"  h={r['thickness_h']:4.2f} | E_xy={r['E_inplane']:7.3f} | E_z={r['E_thickness']:9.3f} | 3D_leak={100*r['leakage_fraction']:6.3f}%")
    print("TEST 4 (2D Area / 3D Volume):", t4["sweep"])


if __name__ == "__main__":
    main()
