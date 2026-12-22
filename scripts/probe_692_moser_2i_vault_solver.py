"""Probe 692 (Puzzle C): Moser Spindle & 2I 36/108 deg Decagon Vault Solver (strict 0-RNG).

Compares 3 deterministic constraint solvers on 16 harmonic/phase-perturbed initializations (0 RNG):
  1. Naive Euclidean gradient descent (unclipped, fixed step)
  2. Monotone-damped Magic-CFL (alpha = 1/6) + REM mirror-branch flip
  3. Manifold tangent update + exact analytic circle-intersection closure

Also verifies the 2I 36 deg / 108 deg decagon vault lock (golden ratio phi = (1+sqrt(5))/2).

Author: Qamar Munawer
Date: 2026-12-22
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false.
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import List, Tuple

import numpy as np

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "probe_692_moser_2i_vault_solver.json"
PHI = (1.0 + math.sqrt(5.0)) / 2.0

# Exact 7-vertex, 11-edge Moser spindle edges
# Two rhombi: (0-1-2-3) with diagonal (1-2) and (0-4-5-6) with diagonal (4-5), plus closing edge (3-6)
MOSER_EDGES: List[Tuple[int, int]] = [
    (0, 1), (0, 2), (1, 2), (1, 3), (2, 3),
    (0, 4), (0, 5), (4, 5), (4, 6), (5, 6),
    (3, 6),
]


def exact_moser_spindle() -> np.ndarray:
    """Exact unit-edge Moser spindle centered at vertex 0 = (0, 0)."""
    # Rhombus diagonal length from apex 0 to apex 3 is sqrt(3)
    # Outer edge |v3 - v6| = 1 => angle between wings satisfies 2*sqrt(3)*sin(theta/2) = 1
    # => sin(theta/2) = 1 / (2*sqrt(3)), cos(theta/2) = sqrt(11/12), cos(theta) = 5/6
    theta = math.acos(5.0 / 6.0)
    half = 0.5 * theta

    def rot(x: float, y: float, ang: float) -> List[float]:
        c, s = math.cos(ang), math.sin(ang)
        return [c * x - s * y, s * x + c * y]

    sq3_2 = math.sqrt(3.0) / 2.0
    pts = [
        [0.0, 0.0],
        rot(sq3_2, 0.5, -half),
        rot(sq3_2, -0.5, -half),
        rot(math.sqrt(3.0), 0.0, -half),
        rot(sq3_2, 0.5, half),
        rot(sq3_2, -0.5, half),
        rot(math.sqrt(3.0), 0.0, half),
    ]
    return np.array(pts, dtype=np.float64)


def edge_residuals(pts: np.ndarray) -> np.ndarray:
    return np.array([np.linalg.norm(pts[i] - pts[j]) - 1.0 for i, j in MOSER_EDGES], dtype=np.float64)


def edge_grad(pts: np.ndarray) -> Tuple[float, np.ndarray]:
    g = np.zeros_like(pts)
    energy = 0.0
    for i, j in MOSER_EDGES:
        d = pts[i] - pts[j]
        dist = float(np.linalg.norm(d))
        if dist < 1e-12:
            continue
        r = dist - 1.0
        energy += 0.5 * r * r
        u = d / dist
        g[i] += r * u
        g[j] -= r * u
    return energy, g


def solve_naive_gd(p0: np.ndarray, steps: int = 300, lr: float = 0.25) -> Tuple[np.ndarray, int, float]:
    p = p0.copy()
    for it in range(1, steps + 1):
        _, g = edge_grad(p)
        p = p - lr * g
        p -= p[0]
        mx = float(np.max(np.abs(edge_residuals(p))))
        if mx < 1e-12:
            return p, it, mx
    return p, steps, float(np.max(np.abs(edge_residuals(p))))


def mirror_flip_closing_pair(p: np.ndarray) -> np.ndarray:
    """Reflect wing (4,5,6) across the x-axis symmetry line to escape crossed/folded local minima."""
    q = p.copy()
    for idx in (4, 5, 6):
        q[idx, 1] = -q[idx, 1]
    return q


def solve_damped_magic_cfl_rem(p0: np.ndarray, steps: int = 300) -> Tuple[np.ndarray, int, float]:
    p = p0.copy()
    alpha = 1.0 / 6.0
    for it in range(1, steps + 1):
        e_cur, g = edge_grad(p)
        step = alpha
        accepted = False
        for _ in range(8):
            cand = p - step * g
            cand -= cand[0]
            e_new, _ = edge_grad(cand)
            if e_new <= e_cur:
                p = cand
                accepted = True
                break
            step *= 0.5
        if not accepted:
            p = p - 0.5 * step * g
            p -= p[0]
        # REM mirror-branch check every 20 steps if closing edge (3, 6) stays open
        if it % 20 == 0 and abs(float(np.linalg.norm(p[3] - p[6])) - 1.0) > 1e-3:
            pm = mirror_flip_closing_pair(p)
            em, _ = edge_grad(pm)
            if em < e_cur - 1e-9:
                p = pm
        mx = float(np.max(np.abs(edge_residuals(p))))
        if mx < 1e-12:
            return p, it, mx
    return p, steps, float(np.max(np.abs(edge_residuals(p))))


def circle_intersect_unit(a: np.ndarray, b: np.ndarray, hint: np.ndarray) -> np.ndarray:
    """Exact unit-circle intersection around a and b, choosing the branch closest to hint."""
    d_vec = b - a
    d = float(np.linalg.norm(d_vec))
    d = max(1e-12, min(2.0 - 1e-12, d))
    ex = d_vec / d
    ey = np.array([-ex[1], ex[0]], dtype=np.float64)
    h = math.sqrt(max(0.0, 1.0 - 0.25 * d * d))
    mid = 0.5 * (a + b)
    c1 = mid + h * ey
    c2 = mid - h * ey
    return c1 if np.linalg.norm(c1 - hint) <= np.linalg.norm(c2 - hint) else c2


def solve_analytic_closure(p0: np.ndarray) -> Tuple[np.ndarray, int, float]:
    """Exact Moser spindle analytic circle-intersection closure preserving wing orientation."""
    p = p0.copy()
    p -= p[0]
    # Keep wing-1 midpoint direction anchored from p0
    w1_dir = p[3] if np.linalg.norm(p[3]) > 1e-6 else np.array([math.sqrt(3.0), 0.0])
    ang0 = math.atan2(float(w1_dir[1]), float(w1_dir[0]))
    # Pick mirror sign matching p0's wing-2 orientation
    w2_rel = math.atan2(float(p[6, 1]), float(p[6, 0])) - ang0
    sgn = 1.0 if math.sin(w2_rel) >= 0.0 else -1.0
    theta = sgn * math.acos(5.0 / 6.0)

    def place_wing(ang: float) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
        tip = np.array([math.sqrt(3.0) * math.cos(ang), math.sqrt(3.0) * math.sin(ang)], dtype=np.float64)
        u1 = circle_intersect_unit(p[0], tip, np.array([math.cos(ang + 0.5), math.sin(ang + 0.5)]))
        u2 = circle_intersect_unit(p[0], tip, np.array([math.cos(ang - 0.5), math.sin(ang - 0.5)]))
        return u1, u2, tip

    v1, v2, v3 = place_wing(ang0)
    v4, v5, v6 = place_wing(ang0 + theta)
    out = np.vstack([p[0], v1, v2, v3, v4, v5, v6])
    mx = float(np.max(np.abs(edge_residuals(out))))
    return out, 1, mx


def solve_decagon_2i_vault() -> dict:
    """Exact 2I 36 deg / 108 deg decagon vault lock via tangent-space S^1 manifold updates."""
    ideal = np.array([
        [math.cos(2.0 * math.pi * k / 10.0), math.sin(2.0 * math.pi * k / 10.0)]
        for k in range(10)
    ], dtype=np.float64)
    # Deterministic harmonic perturbation off the unit circle + angles
    thetas = np.array([
        2.0 * math.pi * k / 10.0 + 0.14 * math.sin(1.37 * k + 0.4) - 0.07 * math.cos(2.11 * k)
        for k in range(10)
    ], dtype=np.float64)
    # Keep vertex 0 locked as gauge reference
    thetas[0] = 0.0
    target_step = math.pi / 5.0  # 36 deg

    # Manifold tangent update on angles (stays strictly on unit circle r=1, 0 radial drift)
    for _ in range(1500):
        grad = np.zeros(10, dtype=np.float64)
        for k in range(10):
            kn = (k + 1) % 10
            diff = thetas[kn] - thetas[k]
            if k == 9:
                diff += 2.0 * math.pi
            err = diff - target_step
            grad[k] -= err
            grad[kn] += err
        grad[0] = 0.0
        thetas -= (1.0 / 3.0) * grad
        if np.max(np.abs(grad)) < 1e-14:
            break

    pts = np.column_stack([np.cos(thetas), np.sin(thetas)])
    radii_err = float(np.max(np.abs(np.linalg.norm(pts, axis=1) - 1.0)))
    # Check 36 deg neighbor dot = cos(36) = phi/2 and 108 deg chord dot = cos(108) = -1/(2*phi)
    d36_err = max(abs(float(np.dot(pts[k], pts[(k + 1) % 10])) - PHI / 2.0) for k in range(10))
    d108_err = max(abs(float(np.dot(pts[k], pts[(k + 3) % 10])) + 1.0 / (2.0 * PHI)) for k in range(10))
    chord_ratio_err = max(
        abs(float(np.linalg.norm(pts[(k + 4) % 10] - pts[k]) / np.linalg.norm(pts[(k + 2) % 10] - pts[k])) - PHI)
        for k in range(10)
    )
    radius_to_side_err = max(
        abs(1.0 / float(np.linalg.norm(pts[(k + 1) % 10] - pts[k])) - PHI)
        for k in range(10)
    )
    return {
        "n_vertices": 10,
        "step_deg": 36.0,
        "interior_angle_deg": 108.0,
        "unit_radius_err": radii_err,
        "cos36_phi_over_2_err": d36_err,
        "cos108_neg_inv_2phi_err": d108_err,
        "diagonal_phi_ratio_err": chord_ratio_err,
        "radius_to_side_phi_err": radius_to_side_err,
        "closure_max_err_vs_ideal": float(np.max(np.abs(pts - ideal))),
    }


def main() -> None:
    base = exact_moser_spindle()
    base_err = float(np.max(np.abs(edge_residuals(base))))
    assert base_err < 1e-14

    n_trials = 16
    stats = {
        "naive_gd": {"solved": 0, "errs": [], "iters": []},
        "damped_magic_cfl_rem": {"solved": 0, "errs": [], "iters": []},
        "analytic_circle_closure": {"solved": 0, "errs": [], "iters": []},
    }

    for k in range(n_trials):
        # Strictly deterministic 0-RNG harmonic/phase perturbations (including folded wing mirror traps)
        amp = 0.08 + 0.02 * (k % 5)
        pert = np.zeros_like(base)
        for v in range(1, 7):
            pert[v, 0] = amp * math.sin(1.7320508 * (k + 1) + 0.91 * v)
            pert[v, 1] = amp * math.cos(2.2360679 * (k + 1) + 1.13 * v)
        p0 = base + pert
        if k % 4 == 3:
            # Inject intentional crossed-wing mirror trap
            p0 = mirror_flip_closing_pair(p0)

        for name, fn in (
            ("naive_gd", solve_naive_gd),
            ("damped_magic_cfl_rem", solve_damped_magic_cfl_rem),
            ("analytic_circle_closure", solve_analytic_closure),
        ):
            _, it, mx = fn(p0)
            if mx < 1e-12:
                stats[name]["solved"] += 1
            stats[name]["errs"].append(mx)
            stats[name]["iters"].append(it)

    vault = solve_decagon_2i_vault()
    assert stats["analytic_circle_closure"]["solved"] == n_trials
    assert max(stats["analytic_circle_closure"]["errs"]) < 1e-12
    assert vault["cos36_phi_over_2_err"] < 1e-12
    assert vault["cos108_neg_inv_2phi_err"] < 1e-12
    assert vault["diagonal_phi_ratio_err"] < 1e-12

    summary = {
        k: {
            "solved_lt_1e12": v["solved"],
            "trials": n_trials,
            "median_err": float(np.median(v["errs"])),
            "max_err": float(np.max(v["errs"])),
            "mean_iters": round(float(np.mean(v["iters"])), 2),
        }
        for k, v in stats.items()
    }

    report = {
        "probe_id": "probe_692_moser_2i_vault_solver",
        "author": "Qamar Munawer",
        "date": "2026-12-22",
        "epistemic_tier": "Tier 1A (verified-finite; Tier 2 Clay OPEN)",
        "rng_calls": 0,
        "exact_moser_base_err": base_err,
        "moser_solver_comparison": summary,
        "decagon_2i_vault": vault,
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"PASS: probe_692 | exact_base_err={base_err:.2e} | sha256={report['sha256'][:16]}...")
    for k, s in summary.items():
        print(
            f"  {k:<24}: solved={s['solved_lt_1e12']:>2}/{s['trials']} | "
            f"med_err={s['median_err']:.2e} | max_err={s['max_err']:.2e} | mean_it={s['mean_iters']}"
        )
    print(
        f"  decagon_2i_vault        : cos36_err={vault['cos36_phi_over_2_err']:.2e} | "
        f"cos108_err={vault['cos108_neg_inv_2phi_err']:.2e} | phi_err={vault['diagonal_phi_ratio_err']:.2e}"
    )


if __name__ == "__main__":
    main()
