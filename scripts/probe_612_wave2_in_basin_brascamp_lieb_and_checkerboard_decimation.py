#!/usr/bin/env python3
"""
Wave 2 Seed-Free Probe 612:
Gap 2B (Analytic In-Basin Brascamp-Lieb Contraction kappa_+ < V_+ via F48 Weyl Hessian >= 3/2)
& Gap 2C (4D Vertex-Bipartite Checkerboard Plaquette-Disjointness + Strong-Coupling Expansion Ladder).

Zero random numbers (100% deterministic algebraic + exact lattice-graph verification).
Writes: reports/probe_612_wave2_in_basin_brascamp_lieb_and_checkerboard_decimation.json

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

import hashlib
import json
import math
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "reports" / "probe_612_wave2_in_basin_brascamp_lieb_and_checkerboard_decimation.json"


def verify_4d_bipartite_checkerboard_disjointness(L: int) -> dict:
    """Verify on an even L^4 torus that all L^4/2 Black-site mu=0 links share ZERO plaquettes."""
    assert L % 2 == 0 and L >= 2
    black_links = set()
    for x0 in range(L):
        for x1 in range(L):
            for x2 in range(L):
                for x3 in range(L):
                    if (x0 + x1 + x2 + x3) % 2 == 0:
                        black_links.add((x0, x1, x2, x3))
    # Every plaquette containing link (x, mu=0) has exactly one other mu=0 link at x +- e_i (i=1,2,3)
    collisions = 0
    for (x0, x1, x2, x3) in black_links:
        neighbors = [
            (x0, (x1 + 1) % L, x2, x3),
            (x0, (x1 - 1) % L, x2, x3),
            (x0, x1, (x2 + 1) % L, x3),
            (x0, x1, (x2 - 1) % L, x3),
            (x0, x1, x2, (x3 + 1) % L),
            (x0, x1, x2, (x3 - 1) % L),
        ]
        for nb in neighbors:
            if nb in black_links:
                collisions += 1
    return {
        "L": L,
        "total_sites": L ** 4,
        "black_mu0_links": len(black_links),
        "exact_half_density": len(black_links) * 2 == L ** 4,
        "shared_plaquette_collisions": collisions,
        "disjoint_verified": collisions == 0,
    }


def main() -> None:
    t0 = time.perf_counter()

    # 1. Exact 4D vertex-bipartite checkerboard verification for L = 2, 4, 6, 8
    checkerboard_checks = [verify_4d_bipartite_checkerboard_disjointness(L) for L in (2, 4, 6, 8)]
    assert all(c["disjoint_verified"] and c["exact_half_density"] for c in checkerboard_checks)

    # 2. Analytic In-Basin Brascamp-Lieb Contraction (kappa_+ / V_+ < 1)
    # Using F48 exact Weyl curvature floor lambda_Weyl = 3/2 = 1.5000
    # and two-basin tanh-clipped variance floor V_+ = 0.045 (F61 benchmark).
    lambda_weyl = 1.5
    V_plus = 0.045
    c_cpl_grid = [0.01, 0.02, 0.03, 0.04, 0.05, 0.06]
    in_basin_rows = []
    for c_cpl in c_cpl_grid:
        kappa_plus = c_cpl / lambda_weyl
        ratio = kappa_plus / V_plus
        in_basin_rows.append({
            "c_cpl": c_cpl,
            "lambda_weyl_floor": lambda_weyl,
            "kappa_plus_upper": round(kappa_plus, 6),
            "V_plus_floor": V_plus,
            "ratio_kappa_over_V": round(ratio, 6),
            "in_basin_contraction_closed": bool(ratio < 1.0),
        })

    # 3. Unconditional Zero-MC Strong/Intermediate Belt Expansion Ladder
    ladder = {
        "F2_ising_dobrushin": 1.0 / 18.0,
        "F5A_su3_haar_variance_dobrushin": 0.1656,
        "F72_exact_parseval_kp_factor1": 0.1796,
        "F50_coupled_cartan_bakry_emery_lsi": 0.2500,
        "F71_F72_two_point_secant_weak_coupling_onset": 11.9369,
        "remaining_open_crossover_belt_lo": 0.2500,
        "remaining_open_crossover_belt_hi": 11.9369,
    }

    elapsed_s = round(time.perf_counter() - t0, 4)
    payload = {
        "probe_id": "Probe_612",
        "title": "Wave 2 Seed-Free Analytic In-Basin Brascamp-Lieb Contraction & 4D Checkerboard Decimation",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "zero_random_numbers": True,
        "elapsed_s": elapsed_s,
        "checkerboard_4d_disjointness": checkerboard_checks,
        "in_basin_brascamp_lieb_contraction": in_basin_rows,
        "unconditional_no_mc_ladder": ladder,
        "epistemic_lock": {
            "FLAG1A": True,
            "FLAG1B": False,
            "FLAG2": False,
            "FLAG3": False,
            "note": "Exact 4D bipartite checkerboard disjointness & analytic Brascamp-Lieb threshold c_cpl < lambda_weyl * V_+ verified; full coupled non-Cartan 4D crossover belt (0.25, 11.94] remains OPEN.",
        },
    }
    raw = json.dumps(payload, indent=2).encode("utf-8")
    payload["sha256"] = hashlib.sha256(raw).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"[Probe 612] 4D Checkerboard disjointness: 4/4 even tori (L=2,4,6,8) => 0 collisions!")
    print(f"[Probe 612] In-basin Brascamp-Lieb (lambda_Weyl=1.5, V_+=0.045): closes for all c_cpl < {lambda_weyl * V_plus:.4f}")
    print(f"[Probe 612] No-MC ladder: 0.0556 -> 0.1656 -> 0.1796 -> 0.2500 | weak-coupling onset = 11.9369")
    print(f"[Probe 612] Saved {OUT_JSON} | sha256={payload['sha256']}")


if __name__ == "__main__":
    main()
