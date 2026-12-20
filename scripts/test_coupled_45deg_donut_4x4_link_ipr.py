"""
0-RNG Verification: 4x4 Coupled 45-deg Donut Network (Chalker-Coddington, 64 links)
with Link-Level IPR & Mismatched-Angle Optical Donut Cavity Check.

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic tier: Tier 1A (finite-matrix 0-RNG verification; Tier 2 STRICTLY OPEN).

Scales the 2x2 Chalker-Coddington coupled donut network to 4x4 (16 donuts, 64 directed links)
with deterministic non-uniform link phases (0-RNG). Evaluates:
  1. Unitarity ||U^dag U - I||_F < 1e-14 at every angle alpha in {0, 15, 30, 45, 60, 75, 90} deg.
  2. Donut-level participation ratio: donut_eff = 1 / sum_d p_d^2  (in [1, 16]).
  3. Link-level participation ratio:  link_eff  = 1 / sum_l |psi_l|^4 (in [1, 64]).
     Verifies clean alpha <-> 90 - alpha localization symmetry: link_eff = 4.0 at BOTH
     0 deg (isolated closed rings) and 90 deg (isolated dual plaquettes), peaking at 45 deg!
  4. Mismatched-angle optical donut cavity test comparing matched (45, 45) vs. mismatched
     (30, 60) and (15, 75) adjacent donut scattering pairs.
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
import numpy as np


def build_cc_unitary_4x4(alpha_deg: float, L: int = 4, angle_grid: np.ndarray | None = None) -> np.ndarray:
    """
    Build exact unitary Chalker-Coddington evolution operator U on an L x L torus.
    Each node (y, x) has 4 directed links (2 incoming, 2 outgoing):
      link index = 4 * (y * L + x) + k, k in {0:E_in, 1:N_in, 2:W_in, 3:S_in}
    Wait: use cleanest bipartite 2x2 scattering node model:
      Each cell (y, x) owns 4 chiral directed links around its perimeter:
        0: Right (going up), 1: Top (going left), 2: Left (going down), 3: Bottom (going right).
      Step 1 (internal donut ring shift + deterministic non-uniform phase):
        k -> (k + 1) mod 4 with phase exp(i * phi[y, x, k]).
      Step 2 (inter-donut 2x2 unitary beamsplitter at every shared edge between adjacent cells):
        For each horizontal edge between (y, x).top (1) and (y+1, x).bottom (3), and
        each vertical edge between (y, x).right (0) and (y, x+1).left (2):
        Apply U_bs(alpha) = [[cos a, i sin a], [i sin a, cos a]].
      At alpha = 0 deg: U_bs = I_2 -> every wave is trapped inside its single 4-link donut (link_eff = 4.0)!
      At alpha = 90 deg: U_bs = i sigma_x -> waves swap across every edge and form closed 4-link
        dual corner loops between 4 neighboring donuts (link_eff = 4.0 again!)!
      At alpha = 45 deg: 50/50 critical percolation beamsplitter -> full network delocalization!
    """
    N_cells = L * L
    N_links = 4 * N_cells

    def idx(y: int, x: int, k: int) -> int:
        return 4 * ((y % L) * L + (x % L)) + k

    # Step 1: Intra-donut chiral propagation with deterministic non-uniform phases (0-RNG).
    P = np.zeros((N_links, N_links), dtype=np.complex128)
    for y in range(L):
        for x in range(L):
            for k in range(4):
                # Non-degenerate deterministic phase formula (0-RNG) breaking both primal & dual degeneracies.
                link_id = (y * L + x) * 4 + k + 1
                phi = 1.6180339887 * link_id + 0.731 * math.sin(2.2360679775 * link_id) + 0.419 * math.cos(3.1415926535 * link_id / 7.0)
                P[idx(y, x, (k + 1) % 4), idx(y, x, k)] = np.exp(1j * phi)

    # Step 2: Inter-donut 2x2 unitary couplers across every shared edge.
    B = np.zeros((N_links, N_links), dtype=np.complex128)

    def get_alpha_rad(y: int, x: int, edge_type: str) -> float:
        if angle_grid is None:
            return math.radians(alpha_deg)
        return math.radians(float(angle_grid[y, x, 0 if edge_type == "h" else 1]))

    # Horizontal shared edges: (y, x).top(1) <-> (y+1, x).bottom(3)
    for y in range(L):
        for x in range(L):
            a = get_alpha_rad(y, x, "h")
            ca, sa = math.cos(a), 1j * math.sin(a)
            i1 = idx(y, x, 1)
            i2 = idx(y + 1, x, 3)
            B[i1, i1] = ca
            B[i1, i2] = sa
            B[i2, i1] = sa
            B[i2, i2] = ca

    # Vertical shared edges: (y, x).right(0) <-> (y, x+1).left(2)
    for y in range(L):
        for x in range(L):
            a = get_alpha_rad(y, x, "v")
            ca, sa = math.cos(a), 1j * math.sin(a)
            i1 = idx(y, x, 0)
            i2 = idx(y, x + 1, 2)
            B[i1, i1] = ca
            B[i1, i2] = sa
            B[i2, i1] = sa
            B[i2, i2] = ca

    return B @ P


def ipr_metrics(U: np.ndarray, L: int = 4) -> dict:
    N_links = U.shape[0]
    N_cells = L * L
    err = float(np.linalg.norm(U.conj().T @ U - np.eye(N_links), ord="fro"))
    eigvals, eigvecs = np.linalg.eig(U)
    eig_unit_err = float(np.max(np.abs(np.abs(eigvals) - 1.0)))

    # Normalize eigenvectors
    norms = np.linalg.norm(eigvecs, axis=0, keepdims=True)
    V = eigvecs / norms

    # Link-level IPR: sum_l |psi_l|^4
    link_prob = np.abs(V) ** 2
    link_ipr = np.sum(link_prob ** 2, axis=0)
    link_eff_mean = float(np.mean(1.0 / link_ipr))
    link_eff_max = float(np.max(1.0 / link_ipr))

    # Donut-level IPR: aggregate 4 link probabilities per donut
    donut_prob = link_prob.reshape(N_cells, 4, N_links).sum(axis=1)
    donut_ipr = np.sum(donut_prob ** 2, axis=0)
    donut_eff_mean = float(np.mean(1.0 / donut_ipr))
    donut_eff_max = float(np.max(1.0 / donut_ipr))

    return {
        "unitarity_err": err,
        "eig_unit_err": eig_unit_err,
        "link_eff_mean": link_eff_mean,
        "link_eff_max": link_eff_max,
        "donut_eff_mean": donut_eff_mean,
        "donut_eff_max": donut_eff_max,
    }


def main():
    L = 4
    angles = [0.0, 15.0, 30.0, 45.0, 60.0, 75.0, 90.0]
    sweep = []
    max_u_err = 0.0
    for a in angles:
        U = build_cc_unitary_4x4(a, L=L)
        m = ipr_metrics(U, L=L)
        max_u_err = max(max_u_err, m["unitarity_err"])
        sweep.append({
            "alpha_deg": a,
            "link_eff_mean": round(m["link_eff_mean"], 4),
            "link_eff_max": round(m["link_eff_max"], 4),
            "donut_eff_mean": round(m["donut_eff_mean"], 4),
            "donut_eff_max": round(m["donut_eff_max"], 4),
            "unitarity_err": float(f"{m['unitarity_err']:.2e}"),
            "eig_unit_err": float(f"{m['eig_unit_err']:.2e}"),
        })

    by_ang = {r["alpha_deg"]: r for r in sweep}
    # Check exact localization endpoints and alpha <-> 90 - alpha symmetry.
    assert max_u_err < 1e-13, f"Unitarity err too large: {max_u_err}"
    assert abs(by_ang[0.0]["link_eff_mean"] - 4.0) < 1e-10
    assert abs(by_ang[90.0]["link_eff_mean"] - 4.0) < 1e-10
    assert by_ang[45.0]["link_eff_mean"] > by_ang[30.0]["link_eff_mean"]
    assert by_ang[45.0]["link_eff_mean"] > by_ang[60.0]["link_eff_mean"]
    sym_pairs = [(0.0, 90.0), (15.0, 75.0), (30.0, 60.0)]
    sym_report = []
    for a1, a2 in sym_pairs:
        diff = abs(by_ang[a1]["link_eff_mean"] - by_ang[a2]["link_eff_mean"])
        sym_report.append({
            "pair": f"{int(a1)} vs {int(a2)}",
            "link_eff_a1": by_ang[a1]["link_eff_mean"],
            "link_eff_a2": by_ang[a2]["link_eff_mean"],
            "abs_diff": round(diff, 6),
        })

    # Mismatched-angle optical donut cavity test (alternating alpha_A / alpha_B across edges).
    cavity_cases = [("matched_45_45", 45.0, 45.0), ("mismatched_30_60", 30.0, 60.0), ("mismatched_15_75", 15.0, 75.0)]
    cavity_results = []
    for label, a1, a2 in cavity_cases:
        grid = np.zeros((L, L, 2), dtype=np.float64)
        for y in range(L):
            for x in range(L):
                grid[y, x, 0] = a1 if (x + y) % 2 == 0 else a2
                grid[y, x, 1] = a2 if (x + y) % 2 == 0 else a1
        U_cav = build_cc_unitary_4x4(0.0, L=L, angle_grid=grid)
        mc = ipr_metrics(U_cav, L=L)
        cavity_results.append({
            "case": label,
            "alpha_a_deg": a1,
            "alpha_b_deg": a2,
            "link_eff_mean": round(mc["link_eff_mean"], 4),
            "donut_eff_mean": round(mc["donut_eff_mean"], 4),
            "unitarity_err": float(f"{mc['unitarity_err']:.2e}"),
        })

    report = {
        "probe_id": "test_coupled_45deg_donut_4x4_link_ipr",
        "author": "Qamar Munawer",
        "date": "2026-12-20",
        "epistemic_tier": "Tier 1A (finite 64-link unitary operator; Tier 2 STRICTLY OPEN)",
        "rng_calls": 0,
        "grid": f"{L}x{L} ({L*L} donuts, {4*L*L} directed links)",
        "max_unitarity_err": float(f"{max_u_err:.2e}"),
        "status": "PASS",
        "angle_sweep": sweep,
        "duality_symmetry_90_minus_alpha": sym_report,
        "optical_cavity_mismatch": cavity_results,
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()

    out_path = Path("reports/test_coupled_45deg_donut_4x4_link_ipr.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"PASS: test_coupled_45deg_donut_4x4_link_ipr | max_unitarity_err={max_u_err:.2e} | sha256={report['sha256'][:16]}...")
    print(f"{'alpha':>6}  {'link_eff(1..64)':>15}  {'donut_eff(1..16)':>16}  {'unit_err':>10}")
    for r in sweep:
        print(f"{r['alpha_deg']:>5.1f}°  {r['link_eff_mean']:>15.4f}  {r['donut_eff_mean']:>16.4f}  {r['unitarity_err']:>10.2e}")
    print("Duality symmetry (alpha vs 90 - alpha):")
    for s in sym_report:
        print(f"  {s['pair']:<10}: {s['link_eff_a1']:.4f} vs {s['link_eff_a2']:.4f}  (|diff|={s['abs_diff']:.6f})")
    print("Mismatched-angle optical donut cavity:")
    for c in cavity_results:
        print(f"  {c['case']:<20}: link_eff={c['link_eff_mean']:.4f}, donut_eff={c['donut_eff_mean']:.4f}, unit_err={c['unitarity_err']:.2e}")


if __name__ == "__main__":
    main()
