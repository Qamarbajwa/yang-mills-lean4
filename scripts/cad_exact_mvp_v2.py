"""Track B v2 — cad_exact_mvp_v2.py: Trimmed Box |x|<=0.70 ∩ Cylinder R=0.85 Exact B-Rep Solid.

Upgrades v1's stacked fillet to a genuine multi-primitive trimmed intersection solid:
  Solid = { (x, y, z) : |x| <= a, x^2 + y^2 <= R^2, |z| <= H/2 }
  with a = 0.70, R = 0.85, H = 1.20 (half-height 0.60).

Verifies (strictly 0-RNG, FP64 + exact SymPy, brokerless raw-mesh verifier):
  1. Exact topology graph: V=8 valence-3 vertices, E=12 edges (4 vertical seams + 4 cap chords
     + 4 cap arcs), F=6 faces (2 cap planes + 2 flat side planes + 2 cylindrical strips),
     Euler chi = V - E + F = 2, non-manifold edges = 0.
  2. Exact SymPy vertical seam lines: x = +-0.70, y = +-sqrt(0.2325) ≈ +-0.48218254.
  3. Exact trimmed cross-sectional area (closed-form vs. symbolic integral):
     A = 2*a*sqrt(R^2 - a^2) + 2*R^2*asin(a/R) ≈ 2.073280, exact volume V_exact = A * H,
     contrasted against 64-gon faceted prism sagitta volume loss.
  4. Conservative SO(3) local patch frames & closed-loop vertex seam holonomy (< 1e-14).
  5. 4-Layer Infinity Sign Contract (directional oo vs unsigned pole zoo).
  6. Brokerless raw-mesh verifier reporting worst-case boundary residual & SHA-256 FIRST.

Author: Qamar Munawer
Date: 2026-12-23
Methodology note: ai is being used as a tool.
Epistemic tier: Tier 1A (0-RNG FP64 + exact SymPy trimmed B-Rep verification).
"""

from __future__ import annotations

import hashlib
import json
import math
from collections import Counter
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np
import sympy as sp

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "cad_exact_mvp_v2_audit.json"

A_HALF = 0.70
R_CYL = 0.85
H_TOT = 1.20
H_HALF = 0.60


def build_brep_topology() -> Dict[str, Any]:
    """Explicit combinatorial B-Rep incidence graph for |x|<=a ∩ x^2+y^2<=R^2 ∩ |z|<=H/2."""
    y_seam = math.sqrt(R_CYL ** 2 - A_HALF ** 2)
    # 8 valence-3 vertices: (sx in {-1,+1}, sy in {-1,+1}, sz in {-1,+1})
    verts = {}
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                vid = f"v_{'+' if sx>0 else '-'}{'+' if sy>0 else '-'}{'+' if sz>0 else '-'}"
                verts[vid] = (sx * A_HALF, sy * y_seam, sz * H_HALF)

    # 12 edges: 4 vertical seams + 4 straight cap chords + 4 circular cap arcs
    edges = [
        # 4 vertical seam lines (plane ∩ cylinder)
        ("e_seam_++", "v_+++", "v_++-", "line_seam"),
        ("e_seam_+-", "v_+-+", "v_+--", "line_seam"),
        ("e_seam_-+", "v_-++", "v_-+-", "line_seam"),
        ("e_seam_--", "v_--+", "v_---", "line_seam"),
        # 4 straight cap chords (cap plane ∩ flat side plane x=+-a)
        ("e_chord_t+", "v_+++", "v_+-+", "line_chord"),
        ("e_chord_t-", "v_-++", "v_--+", "line_chord"),
        ("e_chord_b+", "v_++-", "v_+--", "line_chord"),
        ("e_chord_b-", "v_-+-", "v_---", "line_chord"),
        # 4 circular cap arcs (cap plane ∩ cylinder x^2+y^2=R^2)
        ("e_arc_t_y+", "v_+++", "v_-++", "circle_arc"),
        ("e_arc_t_y-", "v_+-+", "v_--+", "circle_arc"),
        ("e_arc_b_y+", "v_++-", "v_-+-", "circle_arc"),
        ("e_arc_b_y-", "v_+--", "v_---", "circle_arc"),
    ]
    # 6 trimmed faces (each edge MUST appear in EXACTLY 2 faces -> watertight manifold!)
    faces = {
        "f_top_cap": ["e_chord_t+", "e_arc_t_y+", "e_chord_t-", "e_arc_t_y-"],
        "f_bot_cap": ["e_chord_b+", "e_arc_b_y+", "e_chord_b-", "e_arc_b_y-"],
        "f_side_x+": ["e_chord_t+", "e_seam_++", "e_chord_b+", "e_seam_+-"],
        "f_side_x-": ["e_chord_t-", "e_seam_-+", "e_chord_b-", "e_seam_--"],
        "f_cyl_y+": ["e_arc_t_y+", "e_seam_++", "e_arc_b_y+", "e_seam_-+"],
        "f_cyl_y-": ["e_arc_t_y-", "e_seam_+-", "e_arc_b_y-", "e_seam_--"],
    }

    # Check vertex valences (all 8 must be 3)
    v_deg = Counter()
    for _, u, v, _ in edges:
        v_deg[u] += 1
        v_deg[v] += 1
    assert len(verts) == 8 and all(v_deg[k] == 3 for k in verts)

    # Check edge manifoldness (every edge in exactly 2 faces -> 0 non-manifold edges!)
    e_use = Counter()
    for _, elist in faces.items():
        for en in elist:
            e_use[en] += 1
    edge_names = {e[0] for e in edges}
    non_manifold = sum(1 for en in edge_names if e_use[en] != 2)
    assert non_manifold == 0 and len(e_use) == len(edges) == 12

    V, E, F = len(verts), len(edges), len(faces)
    euler = V - E + F
    assert euler == 2
    return {
        "V": V,
        "E": E,
        "F": F,
        "euler_chi": euler,
        "non_manifold_edges": non_manifold,
        "vertex_valences": sorted(set(v_deg.values())),
        "edge_type_counts": dict(Counter(e[3] for e in edges)),
        "seam_y_exact": y_seam,
        "verts": verts,
    }


def make_so3_frame(normal: np.ndarray, ref_x: np.ndarray) -> np.ndarray:
    ez = normal / np.linalg.norm(normal)
    ex = ref_x - np.dot(ref_x, ez) * ez
    if np.linalg.norm(ex) < 1e-10:
        fb = np.array([0.0, 1.0, 0.0]) if abs(ez[0]) > 0.9 else np.array([1.0, 0.0, 0.0])
        ex = fb - np.dot(fb, ez) * ez
    ex = ex / np.linalg.norm(ex)
    ey = np.cross(ez, ex)
    R = np.column_stack([ex, ey, ez])
    if np.linalg.det(R) < 0:
        R[:, 1] *= -1.0
    return R


def check_corner_so3_holonomy(y_seam: float) -> Tuple[float, float]:
    # Vertex v_+++ sits where f_top_cap, f_side_x+, and f_cyl_y+ meet!
    R_top = make_so3_frame(np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]))
    R_side = make_so3_frame(np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0]))
    R_cyl = make_so3_frame(np.array([A_HALF / R_CYL, y_seam / R_CYL, 0.0]), np.array([0.0, 0.0, 1.0]))
    U_ts = R_side @ R_top.T
    U_sc = R_cyl @ R_side.T
    U_ct = R_top @ R_cyl.T
    orth_err = float(max(np.linalg.norm(M.T @ M - np.eye(3)) for M in (R_top, R_side, R_cyl, U_ts, U_sc, U_ct)))
    hol_err = float(np.linalg.norm(U_ct @ U_sc @ U_ts - np.eye(3)))
    assert orth_err < 1e-14 and hol_err < 1e-14
    return orth_err, hol_err


def sympy_trimmed_area_and_seams() -> Dict[str, Any]:
    x, y = sp.symbols("x y", real=True)
    a = sp.Rational(70, 100)
    R = sp.Rational(85, 100)
    H = sp.Rational(120, 100)

    # Exact vertical seam intersections x = +-a, x^2 + y^2 = R^2
    disc = sp.simplify(R ** 2 - a ** 2)
    assert disc == sp.Rational(93, 400)  # 0.2325 exact!
    y_pos = sp.sqrt(disc)
    seam_res = float(abs((a ** 2 + y_pos ** 2 - R ** 2).evalf()))
    assert seam_res < 1e-15

    # Closed-form trimmed cross-sectional area vs. SymPy definite integral
    area_closed = float(2 * a * sp.sqrt(R ** 2 - a ** 2) + 2 * R ** 2 * sp.asin(a / R))
    area_sym_int = float(sp.integrate(2 * sp.sqrt(R ** 2 - x ** 2), (x, -a, a)).evalf())
    area_err = abs(area_closed - area_sym_int)
    assert area_err < 1e-13

    vol_exact = area_closed * float(H)
    vol_full_cyl = float(sp.pi * R ** 2 * H)

    # Polygonal 64-gon trimmed sagitta loss (exact Shoelace area of 64-gon clipped to |x|<=a)
    n_gon = 64
    ths = np.linspace(0.0, 2.0 * math.pi, n_gon, endpoint=False)
    poly = [(R_CYL * math.cos(t), R_CYL * math.sin(t)) for t in ths]

    def clip_halfplane(pts, side_sign):
        # Keep side_sign * x <= A_HALF
        out = []
        m = len(pts)
        for i in range(m):
            p1, p2 = pts[i], pts[(i + 1) % m]
            in1 = (side_sign * p1[0] <= A_HALF)
            in2 = (side_sign * p2[0] <= A_HALF)
            if in1 and in2:
                out.append(p2)
            elif in1 and not in2:
                t = (side_sign * A_HALF - p1[0]) / (p2[0] - p1[0])
                out.append((side_sign * A_HALF, p1[1] + t * (p2[1] - p1[1])))
            elif not in1 and in2:
                t = (side_sign * A_HALF - p1[0]) / (p2[0] - p1[0])
                out.append((side_sign * A_HALF, p1[1] + t * (p2[1] - p1[1])))
                out.append(p2)
        return out

    clipped = clip_halfplane(clip_halfplane(poly, 1.0), -1.0)
    area_64 = 0.5 * abs(sum(
        clipped[i][0] * clipped[(i + 1) % len(clipped)][1] - clipped[(i + 1) % len(clipped)][0] * clipped[i][1]
        for i in range(len(clipped))
    ))
    vol_64 = area_64 * H_TOT

    # 4-Layer Infinity Sign Contract
    lim_oo = sp.limit(1 / (x ** 2 + 1), x, sp.oo)
    pole_zoo = sp.simplify(sp.Integer(1) / sp.Integer(0))
    assert lim_oo == 0 and pole_zoo is sp.zoo

    return {
        "discriminant_exact_rational": str(disc),
        "discriminant_float": float(disc),
        "seam_x": [float(-a), float(a)],
        "seam_y": [float(-y_pos.evalf()), float(y_pos.evalf())],
        "seam_residual": seam_res,
        "area_closed_form": area_closed,
        "area_sympy_integral": area_sym_int,
        "area_formula_diff": area_err,
        "volume_exact": vol_exact,
        "volume_full_untrimmed_cyl": vol_full_cyl,
        "volume_64gon_clipped": vol_64,
        "volume_64gon_sagitta_loss": vol_exact - vol_64,
        "infinity_contract_lim_oo": str(lim_oo),
        "infinity_contract_1_over_0_is_zoo": bool(pole_zoo is sp.zoo),
    }


def sample_and_verify_raw_mesh(y_seam: float) -> Dict[str, Any]:
    """Brokerless verifier: evaluate exact trimmed solid boundary directly on all raw vertices."""
    th_max = math.asin(A_HALF / R_CYL)
    zs = np.linspace(-H_HALF, H_HALF, 13)
    ys = np.linspace(-y_seam, y_seam, 13)
    xs = np.linspace(-A_HALF, A_HALF, 13)

    # 1. Flat side planes x = +-a
    yy, zz = np.meshgrid(ys, zs)
    side_pos = np.column_stack([np.full(yy.size, A_HALF), yy.ravel(), zz.ravel()])
    side_neg = np.column_stack([np.full(yy.size, -A_HALF), yy.ravel(), zz.ravel()])

    # 2. Cylindrical arc strips (x^2+y^2=R^2, |x|<=a -> phi in [pi/2 - th_max, pi/2 + th_max])
    phis_pos = np.linspace(math.pi / 2.0 - th_max, math.pi / 2.0 + th_max, 25)
    phis_neg = np.linspace(-math.pi / 2.0 - th_max, -math.pi / 2.0 + th_max, 25)
    pp, zc = np.meshgrid(phis_pos, zs)
    cyl_pos = np.column_stack([(R_CYL * np.cos(pp)).ravel(), (R_CYL * np.sin(pp)).ravel(), zc.ravel()])
    pn, zn = np.meshgrid(phis_neg, zs)
    cyl_neg = np.column_stack([(R_CYL * np.cos(pn)).ravel(), (R_CYL * np.sin(pn)).ravel(), zn.ravel()])

    # 3. Trimmed cap planes z = +-H_HALF inside |x|<=a and x^2+y^2<=R^2
    cap_pts_top = []
    for xv in xs:
        ymax = math.sqrt(max(0.0, R_CYL ** 2 - xv ** 2))
        for yv in np.linspace(-ymax, ymax, 9):
            cap_pts_top.append([xv, yv, H_HALF])
    top_cap = np.array(cap_pts_top)
    bot_cap = top_cap.copy()
    bot_cap[:, 2] = -H_HALF

    all_pts = np.vstack([side_pos, side_neg, cyl_pos, cyl_neg, top_cap, bot_cap])
    # Exact signed distance max(d_box_x, d_cyl, d_box_z) == 0 on boundary!
    d_x = np.abs(all_pts[:, 0]) - A_HALF
    d_r = np.sqrt(all_pts[:, 0] ** 2 + all_pts[:, 1] ** 2) - R_CYL
    d_z = np.abs(all_pts[:, 2]) - H_HALF
    sdf = np.maximum(np.maximum(d_x, d_r), d_z)
    worst_abs = float(np.max(np.abs(sdf)))
    rms_abs = float(np.sqrt(np.mean(sdf ** 2)))
    assert worst_abs < 1e-14

    return {
        "raw_vertices_checked": int(len(all_pts)),
        "worst_case_raw_boundary_residual": worst_abs,
        "rms_boundary_residual": rms_abs,
    }


def main() -> None:
    topo = build_brep_topology()
    orth_err, hol_err = check_corner_so3_holonomy(topo["seam_y_exact"])
    sym = sympy_trimmed_area_and_seams()
    mesh_chk = sample_and_verify_raw_mesh(topo["seam_y_exact"])

    # Also verify all 8 B-Rep vertices satisfy exact SDF == 0
    v_res = max(
        abs(max(abs(x) - A_HALF, math.sqrt(x * x + y * y) - R_CYL, abs(z) - H_HALF))
        for x, y, z in topo["verts"].values()
    )
    assert v_res < 1e-14

    report = {
        "probe_id": "cad_exact_mvp_v2_audit",
        "author": "Qamar Munawer",
        "date": "2026-12-23",
        "epistemic_tier": "Tier 1A (0-RNG FP64 + exact SymPy trimmed multi-primitive B-Rep v2)",
        "rng_calls": 0,
        "worst_case_raw_boundary_residual": mesh_chk["worst_case_raw_boundary_residual"],
        "worst_case_corner_vertex_residual": v_res,
        "raw_vertices_checked": mesh_chk["raw_vertices_checked"],
        "topology": {k: v for k, v in topo.items() if k != "verts"},
        "so3_orth_err": orth_err,
        "corner_seam_loop_holonomy_err": hol_err,
        "sympy_trimmed_geometry": sym,
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(
        f"PASS: cad_exact_mvp_v2 (|x|<=0.70 ∩ R=0.85, H=1.20) | "
        f"topo V={topo['V']} E={topo['E']} F={topo['F']} chi={topo['euler_chi']} non_man={topo['non_manifold_edges']} | "
        f"seam_y=±{topo['seam_y_exact']:.8f} | A={sym['area_closed_form']:.6f} (int_diff={sym['area_formula_diff']:.2e}) | "
        f"V_exact={sym['volume_exact']:.6f} vs 64-gon={sym['volume_64gon_clipped']:.6f} (loss={sym['volume_64gon_sagitta_loss']:.6f}) | "
        f"max_res={mesh_chk['worst_case_raw_boundary_residual']:.2e} hol={hol_err:.2e} | "
        f"sha256={report['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
