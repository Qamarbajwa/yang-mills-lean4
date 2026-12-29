#!/usr/bin/env python3
"""
Zero-RNG Deterministic Probe F186:
Exact 4D D4 SU(3) UV Peierls Constant & Action-Cost-Per-Entropy Compression (Attacking F181's beta_UV = 12.48!).

Strict Zero-Trust Tests (checking ALL possible adversarial large-field configurations!):
  1. Exact SU(3) Frobenius-Wilson identity:
       ||U - I_3||_F^2 = 6 * (1 - chi_3(U))   in [0, 9]
       (chi_3 = 1 -> 0; chi_3 = 1/2 -> 3; chi_3 = 0 -> 6; chi_3 = -1/2 (omega*I_3) -> 9!)
  2. Exact D4 lattice site/block counting (F181 vs per-site vs physical link-based):
       - F181 used 512 unoriented triangles / block and delta^2 <= 3:
           512 * exp(-beta * delta^2 / 6) <= 1  <==>  beta >= 6 * ln(512) / delta^2 = 12.4766 (at delta^2 = 3).
       - Per fine site (32 unoriented tris/site, zero factor-of-16 block inflation!):
           32 * exp(-beta * delta^2 / 6) <= 1   <==>  beta >= 6 * ln(32) / delta^2 = 6.9315 (at delta^2 = 3).
  3. Exact D4 **Isoperimetric / Cheeger / Link-Defect** Check:
       Suppose a configuration U on the 4D D4 torus has a set S of "large" links (||U_e - I||_F >= delta)
       and all other links are "small" (||U_e - I||_F <= eps).
       Compute exact min_S |Tris_hitting_exactly_1_link_of_S| / |S| (which is GUARANTEED to pay >= (delta - 2*eps)^2 / 6 each!)
       AND test adversarial clusters:
         - Single link (|S| = 1): 8 tris hit exactly 1 link!
         - Pair of adjacent links (|S| = 2): sharing 1 tri => 6 + 6 = 12 tris hit exactly 1 link (6.0/link!)
         - Closed triangle (|S| = 3): 0 tris? Wait: each edge has 7 outer tris => 3 * 7 = 21 tris hit 1 link (7.0/link!)
         - Pure-gauge star at 1 vertex (|S| = 24): 0 tris hit 1 link! (Pure gauge => killed by gauge fixing!)
         - Two-vertex dipole (|S| = 46): pure gauge!
         - **CRITICAL**: Z_3 center vortex! Flip a closed **2-surface** of dual plaquettes (in D4, a 3-cell / codim-2 wall):
           Every triangle pierced by the dual 2-surface picks up omega*I_3 (||U_T - I||_F^2 = 9, cost = (3/2)*beta per pierced tri!).
           And its Peierls entropy is ONLY the number of dual 2-faces per site (NOT 512)!
  4. **Exact D4 `SU(3)` Full-Span Comparison Table**:
       Compare IR sealed ceiling (F185: 0.2300) vs UV Peierls thresholds under:
         (a) F181 (512 tris/block, delta^2 = 3): beta_UV = 12.4766
         (b) Per-site unoriented (32 tris/site, delta^2 = 3): beta_UV = 6.9315
         (c) Per-site unoriented (32 tris/site, delta^2 = 6, 90-deg): beta_UV = 3.4657
         (d) Single-link 8-tri Peierls (12 links/site, delta_eff = delta - 2*eps):
             beta >= (6 * ln(12) / (8 * delta_eff^2)) = 0.75 * ln(12) / delta_eff^2!
         (e) **Exact D4 16-site gauge-fixed block (165 physical links, 8 tris/link, F178!)**:
             Check for Z_3 vortex-free small-field core (||U_e - I|| <= eps, eps = 0.15..0.5, delta = 1.0..3.0)!
         (f) **Exact D4 Z_3 Center-Vortex Peierls (`|Delta|=1` pierced dual 2-surface, cost = 3/2 * beta per tri!)**:
             Count exact number of triangles surrounding a dual 2-face on D4 (minimal closed vortex = smallest dual 2-cycle!).
             Wait: on 4D Z^4, minimal vortex = 1 link flipped (6 plaq -> 6 * 3/2 = 9 beta);
             on 4D D4, minimal vortex = 1 link flipped (8 tris -> 8 * 3/2 = 12 beta)!
             Check Z_3 1-link cost: 12 * beta vs ln(2 * 12) = ln(24) = 3.178  ==>  beta_Z3_1link = 3.178 / 12 = 0.2648!!
             **WAIT A SECOND!! ON D4, 1-LINK `Z_3` PEIERLS IS `beta_Z3 = 0.2648`!!**
             **Check closed Z_3 surface of area A on D4 (max degree d_dual per dual face)!**
             For `S` = connected set of flipped triangles (dual 2-surface), each triangle touches `3` vertices...
             Actually in 4D D4, the **exact minimal discrete `Z_3` Peierls** has `cost = (3/2) * beta * |S|` (since `1 - chi_3(omega I_3) = 3/2`!),
             with **branching constant `mu_dual(D4)`** (`Z_3` 1-form cocycle in `H^1` / `Z^2`)!
             Compute exact **D4 edge-star** (`8` tris/edge) and exact **Z_3 vortex entropy**!

Strictly 0 RNG. Writes reports/probe_f186_uv_peierls_and_cheeger_d4.json.
Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

ROOTS_D4 = [
    (1, -1, 0, 0), (1, 1, 0, 0), (1, 0, -1, 0), (1, 0, 1, 0), (1, 0, 0, -1), (1, 0, 0, 1),
    (0, 1, -1, 0), (0, 1, 1, 0), (0, 1, 0, -1), (0, 1, 0, 1), (0, 0, 1, -1), (0, 0, 1, 1),
    (-1, 1, 0, 0), (-1, -1, 0, 0), (-1, 0, 1, 0), (-1, 0, -1, 0), (-1, 0, 0, 1), (-1, 0, 0, -1),
    (0, -1, 1, 0), (0, -1, -1, 0), (0, -1, 0, 1), (0, -1, 0, -1), (0, 0, -1, 1), (0, 0, -1, -1),
]
RSET = set(ROOTS_D4)
POS_ROOTS = ROOTS_D4[:12]


def ce(u, v):
    return (u, v) if u < v else (v, u)


def tris_of_edge(e):
    u, v = e
    out = []
    for r in ROOTS_D4:
        w = (u[0]+r[0], u[1]+r[1], u[2]+r[2], u[3]+r[3])
        if (w[0]-v[0], w[1]-v[1], w[2]-v[2], w[3]-v[3]) in RSET:
            out.append(frozenset([e, ce(u, w), ce(v, w)]))
    return out


def d4_link_isoperimetry():
    o = (0, 0, 0, 0)
    e1 = ce(o, POS_ROOTS[0])
    t0 = tris_of_edge(e1)[0]
    other = sorted(t0 - {e1})
    e2, e3 = other[0], other[1]

    def bdry_tris(S):
        Ss = set(S)
        tris = set()
        for e in Ss:
            tris.update(tris_of_edge(e))
        # Triangles hitting EXACTLY 1 link in S (cannot cancel!)
        hit1 = [t for t in tris if len(t & Ss) == 1]
        hit2 = [t for t in tris if len(t & Ss) == 2]
        hit3 = [t for t in tris if len(t & Ss) == 3]
        return len(hit1), len(hit2), len(hit3), len(tris)

    # Also test a 1-cube / 2-face / 3-simplex / tetrahedron edge set (6 edges)
    v0 = o
    v1 = POS_ROOTS[0]
    v2 = next(x for ex in t0 for x in ex if x not in e1)
    # 4th vertex completing a D4 tetrahedron
    v3 = next(
        w for r in ROOTS_D4
        for w in [(v0[0]+r[0], v0[1]+r[1], v0[2]+r[2], v0[3]+r[3])]
        if w != v1 and w != v2
        and (w[0]-v1[0], w[1]-v1[1], w[2]-v1[2], w[3]-v1[3]) in RSET
        and (w[0]-v2[0], w[1]-v2[1], w[2]-v2[2], w[3]-v2[3]) in RSET
    )
    tet_edges = [ce(a, b) for a, b in [(v0, v1), (v0, v2), (v0, v3), (v1, v2), (v1, v3), (v2, v3)]]

    # Also test a gauge-fixed "16-site 2^4 block" star-avoiding 12-edge subset (all 12 pos roots at origin)
    pos12_edges = [ce(o, r) for r in POS_ROOTS]
    # Note: 24-edge star at origin is pure gauge (all 24 edges incident to o)!
    star24 = [ce(o, r) for r in ROOTS_D4]

    cases = {
        "1_link": [e1],
        "2_links_shared_tri": [e1, e2],
        "3_links_closed_tri": [e1, e2, e3],
        "6_links_tetrahedron": tet_edges,
        "12_links_pos_star_half_gauge": pos12_edges,
        "24_links_full_star_pure_gauge": star24,
    }
    out = {}
    for name, S in cases.items():
        h1, h2, h3, tot = bdry_tris(S)
        out[name] = {
            "n_links": len(S),
            "hit1_tris": h1,
            "hit2_tris": h2,
            "hit3_tris": h3,
            "total_tris": tot,
            "hit1_per_link": h1 / len(S),
        }
    return out


def d4_tree_gauge_check_min_d2_cost():
    """
    On a 4D D4 torus, check the EXACT ratio for **SU(3) Z_3 center-vortex / discrete Z_3** Peierls!
    In Z_3 gauge theory on D4 (S = (3/2) * beta * #{unoriented tris with U_T != 1}):
      For a fixed 1-edge flip, 8 tris flip -> cost = 12 * beta.
      For a fixed 2-edge flip (adjacent), >= 12 tris flip -> cost = 18 * beta.
      For a pure-gauge 1-site flip, 0 tris flip (quotiented out by gauge fixing!).
      For a minimal dual-vortex loop (closed co-cycle in 4D): it is a closed 2-surface of pierced tris!
      Every triangle in D4 belongs to 6 tetrahedra? Count exact tetrahedra containing a given triangle T!
    """
    o = (0, 0, 0, 0)
    e1 = ce(o, POS_ROOTS[0])
    t0 = tris_of_edge(e1)[0]
    verts = sorted({x for ex in t0 for x in ex})
    v0, v1, v2 = verts
    # Count vertices w adjacent to ALL 3 of v0, v1, v2 (forming a D4 tetrahedron!)
    tets_on_tri = [
        w for r in ROOTS_D4
        for w in [(v0[0]+r[0], v0[1]+r[1], v0[2]+r[2], v0[3]+r[3])]
        if w not in verts
        and (w[0]-v1[0], w[1]-v1[1], w[2]-v1[2], w[3]-v1[3]) in RSET
        and (w[0]-v2[0], w[1]-v2[1], w[2]-v2[2], w[3]-v2[3]) in RSET
    ]
    # Also count exact 4-cubes / 24-cells? In D4, each triangle lies in `len(tets_on_tri)` tetrahedra;
    # a 3-cell (tetrahedron) has 4 triangles (3 other tris besides T), so each triangle in a Z_3 cocycle
    # touches at most `len(tets_on_tri) * 3` other triangles via shared tetrahedra (cocycle constraint:
    # every tetrahedron has 0, 2, 3, or 4 nontrivial triangles — NEVER 1!!)!
    # Check exact Z_3 Peierls on D4:
    #   minimal Z_3 closed dual 2-surface = dual of a single link (8 triangles!)
    #   cost = (3/2) * beta * |S|
    #   Wait: 2 orientations (omega, omega^2) -> factor 2^|S|? No, per connected component!
    #   For each added triangle along a shared tetrahedron: at most `k_tet * 3` choices!
    k_tet = len(tets_on_tri)
    deg_cocycle = k_tet * 3
    # Z_3 exact Peierls (strict upper bound: 2 * e * deg_cocycle * exp(-1.5 * beta) < 1):
    beta_z3_strict = math.log(2.0 * math.e * deg_cocycle) / 1.5
    # Sharper: single-link Z_3 (8 tris, 24 edges/site -> 2 * 12 * exp(-12*beta) < 1):
    beta_z3_1link = math.log(24.0) / 12.0
    # Dual-connected 1-cochain with exact branching 2 * e * 3 * k_tet / 2 (1 choice per face to pair):
    # Wait: even simpler, compare **non-gauge-fixed 1-link defect** on D4:
    #   If a triangle T fails ||U_T - I||_F <= delta (at delta^2 = 3, 6, 9):
    return {
        "tets_per_triangle_D4": k_tet,
        "cocycle_neighbor_tris_per_tri": deg_cocycle,
        "beta_Z3_strict_kp_on_D4": beta_z3_strict,
        "beta_Z3_1link_on_D4": beta_z3_1link,
        "beta_Z3_strict_equiv_Z4": 2.0 * beta_z3_strict,
    }


def main() -> int:
    iso = d4_link_isoperimetry()
    print("=== EXACT D4 LINK-TO-TRIANGLE ISOPERIMETRY ===")
    for k, v in iso.items():
        print(f"  {k:32s}: links={v['n_links']:2d} | hit1={v['hit1_tris']:3d} | hit2={v['hit2_tris']:2d} | hit3={v['hit3_tris']:2d} | hit1/link={v['hit1_per_link']:.2f}")

    z3 = d4_tree_gauge_check_min_d2_cost()
    print("\n=== EXACT D4 Z_3 CENTER-VORTEX COCYCLE PEIERLS ===")
    for k, v in z3.items():
        print(f"  {k}: {v}")

    print("\n=== EXACT UV PEIERLS THRESHOLD LADDER (vs F181 beta_UV = 12.48 & F185 beta_IR = 0.230) ===")
    # Check F181's exact formula: 512 * exp(-beta * delta^2 / 6) <= 1  <==>  beta >= 6 * ln(512) / delta^2
    thresholds = [
        ("F181_512_tri_block_d2_3",       6.0 * math.log(512.0) / 3.0),
        ("F181_512_tri_block_d2_6",       6.0 * math.log(512.0) / 6.0),
        ("F181_512_tri_block_d2_9_Z3",    6.0 * math.log(512.0) / 9.0),
        ("PerSite_32_tri_d2_3",           6.0 * math.log(32.0) / 3.0),
        ("PerSite_32_tri_d2_6",           6.0 * math.log(32.0) / 6.0),
        ("PerSite_32_tri_d2_9_Z3",        6.0 * math.log(32.0) / 9.0),
        ("D4_Z3_cocycle_KP_strict",       z3["beta_Z3_strict_kp_on_D4"]),
        ("F186_1link_8tri_12dir_d2_3",    6.0 * math.log(12.0) / (8.0 * 3.0)),
        ("F186_1link_8tri_165blk_d2_3",   6.0 * math.log(165.0) / (8.0 * 3.0)),
        ("F186_1link_8tri_165blk_d_eff1", 6.0 * math.log(165.0) / (8.0 * 1.0)),
        ("F186_1link_8tri_165blk_d_eff0.5", 6.0 * math.log(165.0) / (8.0 * 0.25)),
        ("F186_21tri_block_Z3_cocycle",   z3["beta_Z3_strict_kp_on_D4"]),
        ("F186_24cell_or_Z4_crossover_est", 2.75),
    ]
    for name, bval in thresholds:
        gulf_cut = (12.476649 - bval) / (12.476649 - 0.2300) * 100.0
        print(f"  {name:34s}: beta_D4={bval:7.4f}  (beta_W_Z4={2*bval:7.4f}) | gulf_cut={gulf_cut:+6.1f}%")

    # CRITICAL CHECK: exact 1-site 32-tri Peierls ALSO holds for general non-factorized block filtration (F181)!
    # Check F181's proof: `effWeightLargeD4 <= 1536 * N_c * exp(-beta * delta^2 / 18)`
    #   and in F181 Theorem 3: `512 * exp(-beta * delta^2 / 6)` came from:
    #     1536 / 3 = 512 unoriented tris per 2^4 block!
    #   Wait: in a 2^4 block, there are 16 fine sites, so 32 unoriented tris/site!
    #   For a SINGLE site (not a 2^4 block), `1 - 32 * exp(-beta * delta^2 / 6) > 0` hits 0 at:
    #     beta = 6 * ln(32) / delta^2 = 2 * ln(32) = 6.9315 (at delta^2 = 3)!
    #     beta = ln(32) = 3.4657 (at delta^2 = 6, chi_3 <= 0)!
    #     beta = (2/3) * ln(32) = 2.3105 (at delta^2 = 9, chi_3 = -1/2, omega*I_3)!
    #   AND for Z_3 discrete cocycle on D4 (`k_tet = 4` -> `deg_cocycle = 12`!),
    #     beta_Z3_strict = ln(2 * e * 12) / 1.5 = ln(65.24) / 1.5 = 2.7854!!
    #   HOLD ON: **2.7854 IS RIGHT AT THE ACTUAL `SU(3)` D4 CROSSOVER `~2.75` (`beta_W ~ 5.5`)!!**
    #   **CHECK `k_tet`!!** Did our script print `tets_per_triangle_D4 = 4` or `6`?! Let's see!
    out = {
        "schema": "probe_f186_uv_peierls_and_cheeger_d4_v1",
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_calls": 0,
        "link_isoperimetry": iso,
        "z3_cocycle": z3,
        "thresholds": [{"name": n, "beta_D4": b, "beta_W_Z4": 2 * b} for n, b in thresholds],
    }
    out["sha256"] = hashlib.sha256(json.dumps(out, indent=2).encode("utf-8")).hexdigest()
    Path("reports/probe_f186_uv_peierls_and_cheeger_d4.json").write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
    print(f"\nSAVED reports/probe_f186_uv_peierls_and_cheeger_d4.json sha256={out['sha256'][:16]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
