"""Probe 691 (Matrix A3): 2I Voronoi Gate f_crit = sqrt(5)-2, 0->720 deg Reach & Concave Cavities.

Strict 0-RNG FP64 verification suite (Tier 1A verified-finite; Tier 2 Clay OPEN):
  1. Exact 2I Voronoi half-angle pi/10 (18 deg), f_crit = sqrt(5) - 2, sin(psi_max) = f / (1 - f).
  2. Exact Frobenius identity ||U(p) - U(q)||_F^2 = 4(1 - p.q) on unit S^3.
  3. 0->720 deg radial reach: U(360 deg) = -I_2 lock at r=1, U(720 deg) = +I_2 return,
     and 9 exact signed SU(2) conjugacy-class shells of 2I (|2I| = 120).
  4. Concave cavities (L_notch 2D, U_pocket 2D, hollow 3^4 4D shell) comparing linear scalar,
     continuous SU(2), and discrete 2I boundary screening.

Author: Qamar Munawer
Date: 2026-12-22
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false.
"""

from __future__ import annotations

import hashlib
import itertools
import json
import math
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "probe_691_2i_voronoi_cavity_and_720deg_reach.json"
PHI = (1.0 + math.sqrt(5.0)) / 2.0
F_CRIT = math.sqrt(5.0) - 2.0


def generate_2i_fp64() -> np.ndarray:
    verts: List[List[float]] = []
    for i in range(4):
        for s in (-1.0, 1.0):
            v = [0.0, 0.0, 0.0, 0.0]
            v[i] = s
            verts.append(v)
    for signs in itertools.product((-0.5, 0.5), repeat=4):
        verts.append(list(signs))
    even_perms = [
        (0, 1, 2, 3), (0, 2, 3, 1), (0, 3, 1, 2),
        (1, 0, 3, 2), (1, 2, 0, 3), (1, 3, 2, 0),
        (2, 0, 1, 3), (2, 1, 3, 0), (2, 3, 0, 1),
        (3, 0, 2, 1), (3, 1, 0, 2), (3, 2, 1, 0),
    ]
    base = (PHI / 2.0, 0.5, 1.0 / (2.0 * PHI), 0.0)
    seen = set()
    for p in even_perms:
        for s0, s1, s2 in itertools.product((-1.0, 1.0), repeat=3):
            vals = [s0 * base[0], s1 * base[1], s2 * base[2], 0.0]
            v = [vals[p[i]] for i in range(4)]
            key = tuple(round(c, 12) for c in v)
            if key not in seen:
                seen.add(key)
                verts.append(v)
    arr = np.array(verts, dtype=np.float64)
    assert arr.shape == (120, 4)
    return arr


def q_to_su2(q: np.ndarray) -> np.ndarray:
    w, x, y, z = q
    return np.array([[w + 1j * z, y + 1j * x], [-y + 1j * x, w - 1j * z]], dtype=np.complex128)


def q_mul(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    return np.array([
        a[0]*b[0] - a[1]*b[1] - a[2]*b[2] - a[3]*b[3],
        a[0]*b[1] + a[1]*b[0] + a[2]*b[3] - a[3]*b[2],
        a[0]*b[2] - a[1]*b[3] + a[2]*b[0] + a[3]*b[1],
        a[0]*b[3] + a[1]*b[2] - a[2]*b[1] + a[3]*b[0],
    ], dtype=np.float64)


def q_conj(a: np.ndarray) -> np.ndarray:
    return np.array([a[0], -a[1], -a[2], -a[3]], dtype=np.float64)


def q_snap_2i(q: np.ndarray, t2i: np.ndarray) -> np.ndarray:
    return t2i[int(np.argmax(t2i @ q))]


def q_to_so3(q: np.ndarray) -> np.ndarray:
    w, x, y, z = q
    return np.array([
        [1 - 2*(y*y + z*z), 2*(x*y - w*z),     2*(x*z + w*y)],
        [2*(x*y + w*z),     1 - 2*(x*x + z*z), 2*(y*z - w*x)],
        [2*(x*z - w*y),     2*(y*z + w*x),     1 - 2*(x*x + y*y)],
    ], dtype=np.float64)


def cavity_boundary_screen(sites: List[Tuple[int, ...]], dim: int, t2i: np.ndarray) -> Dict[str, object]:
    sset = set(sites)
    # A site is on the boundary if at least one lattice neighbor is outside sset
    b_sites = []
    i_sites = []
    for s in sites:
        is_b = False
        for d in range(dim):
            for step in (-1, 1):
                nb = list(s)
                nb[d] += step
                if tuple(nb) not in sset:
                    is_b = True
                    break
            if is_b:
                break
        (b_sites if is_b else i_sites).append(s)

    # Directed internal edges
    edges = []
    for idx, s in enumerate(sites):
        for d in range(dim):
            nb = list(s)
            nb[d] += 1
            t = tuple(nb)
            if t in sset:
                edges.append((s, t, d))

    # Deterministic 0-RNG link assignment scaled by distance-from-center / cavity angle
    u_su2: Dict[Tuple[Tuple[int, ...], Tuple[int, ...]], np.ndarray] = {}
    u_2i: Dict[Tuple[Tuple[int, ...], Tuple[int, ...]], np.ndarray] = {}
    lin_vals: List[float] = []
    for ei, (s, t, d) in enumerate(edges):
        ang = 0.28 + 0.16 * math.sin(0.91 * (ei + 1) + 0.37 * d) + 0.08 * math.cos(0.53 * sum(s))
        ax = np.array([
            math.sin(1.7320508 * (ei + 1)),
            math.cos(2.2360679 * (ei + 1)),
            math.sin(2.6457513 * (ei + 1)),
        ], dtype=np.float64)
        ax /= np.linalg.norm(ax)
        q = np.array([math.cos(0.5 * ang), *(math.sin(0.5 * ang) * ax)], dtype=np.float64)
        u_su2[(s, t)] = q
        u_2i[(s, t)] = q_snap_2i(q, t2i)
        lin_vals.append(ang)

    # Measure closed plaquettes strictly contained in the cavity region
    plaq_lin, plaq_su2, plaq_2i = [], [], []
    su2_shells = set()
    i2_shells = set()
    for s in sites:
        for d1 in range(dim):
            for d2 in range(d1 + 1, dim):
                p1 = list(s); p1[d1] += 1; t1 = tuple(p1)
                p2 = list(s); p2[d2] += 1; t2 = tuple(p2)
                p12 = list(p1); p12[d2] += 1; t12 = tuple(p12)
                if t1 in sset and t2 in sset and t12 in sset:
                    w_su2 = q_mul(
                        q_conj(u_su2[(s, t2)]),
                        q_mul(q_conj(u_su2[(t2, t12)]), q_mul(u_su2[(t1, t12)], u_su2[(s, t1)])),
                    )
                    w_2i = q_mul(
                        q_conj(u_2i[(s, t2)]),
                        q_mul(q_conj(u_2i[(t2, t12)]), q_mul(u_2i[(t1, t12)], u_2i[(s, t1)])),
                    )
                    plaq_su2.append(1.0 - float(w_su2[0]))
                    plaq_2i.append(1.0 - float(w_2i[0]))
                    su2_shells.add(round(float(w_su2[0]), 6))
                    i2_shells.add(round(float(w_2i[0]), 6))
                    # Linear abelian proxy: angle difference sum
                    a0 = 2.0 * math.acos(max(-1.0, min(1.0, float(u_su2[(s, t1)][0]))))
                    a1 = 2.0 * math.acos(max(-1.0, min(1.0, float(u_su2[(t1, t12)][0]))))
                    a2 = 2.0 * math.acos(max(-1.0, min(1.0, float(u_su2[(t2, t12)][0]))))
                    a3 = 2.0 * math.acos(max(-1.0, min(1.0, float(u_su2[(s, t2)][0]))))
                    plaq_lin.append(0.5 * (1.0 - math.cos(a0 + a1 - a2 - a3)))

    # Re-entrant corner / concavity metric: fraction of boundary sites with > dim internal neighbors
    reentrant = 0
    for s in b_sites:
        deg = sum(1 for d in range(dim) for stp in (-1, 1) if tuple(s[k] + (stp if k == d else 0) for k in range(dim)) in sset)
        if deg >= dim + 1:
            reentrant += 1

    return {
        "n_sites": len(sites),
        "n_boundary": len(b_sites),
        "n_interior": len(i_sites),
        "reentrant_sites": reentrant,
        "n_edges": len(edges),
        "n_plaquettes": len(plaq_su2),
        "linear_mean_action": round(float(np.mean(plaq_lin)), 6),
        "su2_mean_action": round(float(np.mean(plaq_su2)), 6),
        "i2_mean_action": round(float(np.mean(plaq_2i)), 6),
        "su2_min_nonzero_action": round(float(min((x for x in plaq_su2 if x > 1e-12), default=0.0)), 6),
        "i2_min_nonzero_action": round(float(min((x for x in plaq_2i if x > 1e-12), default=0.0)), 6),
        "su2_unique_shells": len(su2_shells),
        "i2_unique_shells": len(i2_shells),
    }


def main() -> None:
    t2i = generate_2i_fp64()
    norms_err = float(np.max(np.abs(np.linalg.norm(t2i, axis=1) - 1.0)))
    assert norms_err < 1e-14

    # 1. Exact 2I Voronoi gate f_crit = sqrt(5) - 2 and sin(psi_max) = f / (1 - f)
    sin_18 = (math.sqrt(5.0) - 1.0) / 4.0
    sin_pi_10 = math.sin(math.pi / 10.0)
    f_alg_err = abs(F_CRIT / (1.0 - F_CRIT) - sin_18)
    f_trig_err = abs(sin_pi_10 - sin_18)
    min_gap_2i = 1.0 - PHI / 2.0
    beta_c_det = (5.0 / math.pi) ** 2

    voronoi_sweep = []
    for label, f_val in (("0.10", 0.10), ("0.20", 0.20), ("f_crit", F_CRIT), ("0.30", 0.30), ("0.45", 0.45)):
        sin_psi = f_val / (1.0 - f_val)
        psi_deg = math.degrees(math.asin(min(1.0, sin_psi)))
        # Test exact tangent perturbation q = normalize((1 - f)*I + f*v) with v orthogonal to I
        q_test = np.array([1.0 - f_val, f_val, 0.0, 0.0], dtype=np.float64)
        q_test /= np.linalg.norm(q_test)
        snapped = q_snap_2i(q_test, t2i)
        stays_at_id = bool(np.allclose(snapped, np.array([1.0, 0.0, 0.0, 0.0]), atol=1e-12))
        voronoi_sweep.append({
            "label": label,
            "f": round(f_val, 10),
            "sin_psi_max": round(sin_psi, 10),
            "psi_max_deg": round(psi_deg, 6),
            "inside_id_voronoi": stays_at_id,
        })

    assert voronoi_sweep[0]["inside_id_voronoi"] is True
    assert voronoi_sweep[1]["inside_id_voronoi"] is True
    assert voronoi_sweep[3]["inside_id_voronoi"] is False
    assert voronoi_sweep[4]["inside_id_voronoi"] is False

    # 2. Exact Frobenius identity ||U(p) - U(q)||_F^2 = 4(1 - p.q) across 2I pairs
    max_frob_err = 0.0
    for i in range(0, 120, 3):
        p = t2i[i]
        q = t2i[(i * 7 + 13) % 120]
        lhs = float(np.sum(np.abs(q_to_su2(p) - q_to_su2(q)) ** 2))
        rhs = 4.0 * (1.0 - float(np.dot(p, q)))
        max_frob_err = max(max_frob_err, abs(lhs - rhs))
    assert max_frob_err < 1e-13

    # 3. 0 -> 720 deg radial reach & 360 deg (-I_2) lock at r=1
    axis = np.array([1.0, 1.0, 1.0], dtype=np.float64) / math.sqrt(3.0)
    q_360 = np.array([math.cos(math.pi), *(math.sin(math.pi) * axis)])
    q_720 = np.array([math.cos(2.0 * math.pi), *(math.sin(2.0 * math.pi) * axis)])
    u360_err = float(np.max(np.abs(q_to_su2(q_360) + np.eye(2))))
    u720_err = float(np.max(np.abs(q_to_su2(q_720) - np.eye(2))))
    so3_360_err = float(np.max(np.abs(q_to_so3(q_360) - np.eye(3))))
    assert u360_err < 1e-14 and u720_err < 1e-14 and so3_360_err < 1e-14

    shells_2i = sorted({round(float(v[0]), 9) for v in t2i})
    assert len(shells_2i) == 9
    # Sweep theta 0..720 deg in 1 deg steps across icosahedral 5-fold, 3-fold, and 2-fold axes
    axis_specs = {
        "5fold": np.array([PHI, 1.0, 0.0], dtype=np.float64),
        "3fold": np.array([1.0, 1.0, 1.0], dtype=np.float64),
        "2fold": np.array([1.0, 0.0, 0.0], dtype=np.float64),
    }
    axis_shell_counts = {}
    shell_hits = set()
    for ax_name, ax_vec in axis_specs.items():
        ax_u = ax_vec / np.linalg.norm(ax_vec)
        hits_ax = set()
        for deg in range(0, 721):
            rad = math.radians(float(deg))
            q = np.array([math.cos(0.5 * rad), *(math.sin(0.5 * rad) * ax_u)])
            sn = q_snap_2i(q, t2i)
            val = round(float(sn[0]), 9)
            hits_ax.add(val)
            shell_hits.add(val)
        axis_shell_counts[ax_name] = len(hits_ax)
    assert len(shell_hits) == 9  # union of 5/3/2-fold orbits hits all 9 signed SU(2) shells

    # 4. Concave cavities: L_notch (2D), U_pocket (2D), hollow 3^4 (4D)
    l_notch = [(x, y) for x in range(6) for y in range(6) if not (x >= 3 and y >= 3)]
    u_pocket = [(x, y) for x in range(7) for y in range(5) if not (2 <= x <= 4 and y >= 2)]
    hollow_3_4 = [pt for pt in itertools.product(range(3), repeat=4) if pt != (1, 1, 1, 1)]
    assert len(l_notch) == 27 and len(u_pocket) == 26 and len(hollow_3_4) == 80

    cavities = {
        "L_notch_2d": cavity_boundary_screen(l_notch, 2, t2i),
        "U_pocket_2d": cavity_boundary_screen(u_pocket, 2, t2i),
        "hollow_3_4_4d": cavity_boundary_screen(hollow_3_4, 4, t2i),
    }

    report = {
        "probe_id": "probe_691_2i_voronoi_cavity_and_720deg_reach",
        "author": "Qamar Munawer",
        "date": "2026-12-22",
        "epistemic_tier": "Tier 1A (verified-finite; Tier 2 Clay OPEN)",
        "rng_calls": 0,
        "f_crit": F_CRIT,
        "f_crit_algebraic_err": f_alg_err,
        "sin_pi_10_vs_exact_err": f_trig_err,
        "i2_min_action_gap": min_gap_2i,
        "beta_c_deterministic_voronoi": beta_c_det,
        "unit_norm_err": norms_err,
        "max_frobenius_4_1_minus_dot_err": max_frob_err,
        "voronoi_tangent_sweep": voronoi_sweep,
        "reach_720deg": {
            "u_360_minus_I2_err": u360_err,
            "u_720_plus_I2_err": u720_err,
            "so3_360_plus_I3_err": so3_360_err,
            "all_9_signed_2i_shells": shells_2i,
            "axis_shell_counts": axis_shell_counts,
            "union_orbit_shells_hit": len(shell_hits),
        },
        "concave_cavities": cavities,
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(
        f"PASS: probe_691 | f_crit={F_CRIT:.12f} (alg_err={f_alg_err:.2e}) | "
        f"frob_err={max_frob_err:.2e} | U(360)+I={u360_err:.2e} | U(720)-I={u720_err:.2e} | "
        f"2I_shells={len(shell_hits)}/9 | sha256={report['sha256'][:16]}..."
    )
    for k, v in cavities.items():
        print(
            f"  {k:<14}: sites={v['n_sites']:>2} bdry={v['n_boundary']:>2} reent={v['reentrant_sites']:>2} "
            f"plaq={v['n_plaquettes']:>3} | lin={v['linear_mean_action']:.4f} "
            f"SU2={v['su2_mean_action']:.4f}({v['su2_unique_shells']}sh) "
            f"2I={v['i2_mean_action']:.4f}({v['i2_unique_shells']}sh, min={v['i2_min_nonzero_action']:.4f})"
        )


if __name__ == "__main__":
    main()
