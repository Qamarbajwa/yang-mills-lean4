"""
0-RNG Verification: SU(2) & 600-Cell (2I) Non-Abelian Spin-Donut Network (4x4, 128 spinor states).

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic tier: Tier 1A (finite-group & finite-matrix 0-RNG verification; Tier 2 STRICTLY OPEN).

Generates the exact 120 unit-quaternion elements of the 600-cell binary icosahedral group
2I ⊂ SU(2), verifies closure and minimum action gap 1 - phi/2 = 0.190983..., and lifts the
4x4 coupled 45-deg donut network from U(1) phases to 2x2 SU(2) link matrices (128 spinor-link
states = 64 links x 2 spin components). Compares deterministic continuous SU(2) links vs.
deterministic 2I (600-cell) links across alpha in {0, 15, 30, 45, 60, 75, 90} deg.
"""

from __future__ import annotations

import hashlib
import itertools
import json
import math
from pathlib import Path
import numpy as np


PHI = (1.0 + math.sqrt(5.0)) / 2.0


def qmul(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    w1, x1, y1, z1 = a
    w2, x2, y2, z2 = b
    return np.array([
        w1*w2 - x1*x2 - y1*y2 - z1*z2,
        w1*x2 + x1*w2 + y1*z2 - z1*y2,
        w1*y2 - x1*z2 + y1*w2 + z1*x2,
        w1*z2 + x1*y2 - y1*x2 + z1*w2,
    ], dtype=np.float64)


def q_to_su2(q: np.ndarray) -> np.ndarray:
    w, x, y, z = q
    return np.array([
        [w + 1j*z,  y + 1j*x],
        [-y + 1j*x, w - 1j*z],
    ], dtype=np.complex128)


def generate_2i_600cell() -> list[np.ndarray]:
    """Generate the exact 120 unit quaternions of the binary icosahedral group 2I ⊂ SU(2)."""
    verts = []
    # 8 axis vertices: (±1, 0, 0, 0) permutations
    for i in range(4):
        for s in (-1.0, 1.0):
            v = np.zeros(4, dtype=np.float64); v[i] = s
            verts.append(v)
    # 16 half-integer vertices: (±1/2, ±1/2, ±1/2, ±1/2)
    for signs in itertools.product((-0.5, 0.5), repeat=4):
        verts.append(np.array(signs, dtype=np.float64))
    # 96 even permutations of (±phi/2, ±1/2, ±1/(2*phi), 0)
    even_perms = [
        (0,1,2,3),(0,2,3,1),(0,3,1,2),
        (1,0,3,2),(1,2,0,3),(1,3,2,0),
        (2,0,1,3),(2,1,3,0),(2,3,0,1),
        (3,0,2,1),(3,1,0,2),(3,2,1,0),
    ]
    base = (PHI / 2.0, 0.5, 1.0 / (2.0 * PHI), 0.0)
    seen = set()
    for p in even_perms:
        for s0, s1, s2 in itertools.product((-1.0, 1.0), repeat=3):
            vals = [s0 * base[0], s1 * base[1], s2 * base[2], 0.0]
            v = np.array([vals[p[i]] for i in range(4)], dtype=np.float64)
            key = tuple(round(float(c), 9) for c in v)
            if key not in seen:
                seen.add(key)
                verts.append(v)
    assert len(verts) == 120, f"Expected 120 vertices, got {len(verts)}"
    # Verify unit norm and group closure
    vset = {tuple(round(float(c), 8) for c in v) for v in verts}
    for v in verts:
        assert abs(float(np.dot(v, v)) - 1.0) < 1e-12
    # Check closure on full 120x120 table
    for a in verts:
        for b in verts:
            c = qmul(a, b)
            ck = tuple(round(float(x), 8) for x in c)
            assert ck in vset, f"2I closure failed: {c}"
    return verts


def continuous_su2_link(link_id: int) -> np.ndarray:
    """Deterministic non-abelian continuous SU(2) link matrix (0-RNG)."""
    ax = np.array([
        math.sin(1.7320508 * link_id),
        math.cos(2.2360679 * link_id),
        math.sin(3.1415926 * link_id / 5.0),
    ], dtype=np.float64)
    ax /= np.linalg.norm(ax)
    ang = 0.85 * link_id + 0.41 * math.sin(1.6180339 * link_id)
    w = math.cos(ang / 2.0)
    s = math.sin(ang / 2.0)
    q = np.array([w, s * ax[0], s * ax[1], s * ax[2]], dtype=np.float64)
    return q_to_su2(q)


def build_spin_donut_unitary(alpha_deg: float, links_2x2: list[np.ndarray], L: int = 4) -> np.ndarray:
    """128x128 unitary SU(2) spin-donut Chalker-Coddington operator (64 links x 2 spins)."""
    N_links = 4 * L * L
    N_dim = 2 * N_links

    def sidx(y: int, x: int, k: int) -> int:
        return 2 * (4 * ((y % L) * L + (x % L)) + k)

    P = np.zeros((N_dim, N_dim), dtype=np.complex128)
    for y in range(L):
        for x in range(L):
            for k in range(4):
                lid = (y * L + x) * 4 + k
                dst = sidx(y, x, (k + 1) % 4)
                src = sidx(y, x, k)
                P[dst:dst+2, src:src+2] = links_2x2[lid]

    a = math.radians(alpha_deg)
    ca, sa = math.cos(a), 1j * math.sin(a)
    I2 = np.eye(2, dtype=np.complex128)
    B = np.zeros((N_dim, N_dim), dtype=np.complex128)
    for y in range(L):
        for x in range(L):
            i1 = sidx(y, x, 1)
            i2 = sidx(y + 1, x, 3)
            B[i1:i1+2, i1:i1+2] = ca * I2; B[i1:i1+2, i2:i2+2] = sa * I2
            B[i2:i2+2, i1:i1+2] = sa * I2; B[i2:i2+2, i2:i2+2] = ca * I2
    for y in range(L):
        for x in range(L):
            i1 = sidx(y, x, 0)
            i2 = sidx(y, x + 1, 2)
            B[i1:i1+2, i1:i1+2] = ca * I2; B[i1:i1+2, i2:i2+2] = sa * I2
            B[i2:i2+2, i1:i1+2] = sa * I2; B[i2:i2+2, i2:i2+2] = ca * I2
    return B @ P


def holonomy_spread(links_2x2: list[np.ndarray], L: int = 4) -> dict:
    """Exact non-abelian SU(2) 4-link cell holonomy Tr(W_plaq)/2 = cos(theta_plaq/2)."""
    half_traces = []
    for y in range(L):
        for x in range(L):
            base = 4 * (y * L + x)
            W = links_2x2[base + 3] @ links_2x2[base + 2] @ links_2x2[base + 1] @ links_2x2[base + 0]
            half_traces.append(float(0.5 * np.trace(W).real))
    return {
        "min_half_tr": round(float(min(half_traces)), 6),
        "max_half_tr": round(float(max(half_traces)), 6),
        "mean_half_tr": round(float(np.mean(half_traces)), 6),
        "unique_values": len({round(v, 5) for v in half_traces}),
    }


def spinor_link_eff(U: np.ndarray) -> tuple[float, float, float]:
    N = U.shape[0]
    u_err = float(np.linalg.norm(U.conj().T @ U - np.eye(N), ord="fro"))
    _, V = np.linalg.eig(U)
    V = V / np.linalg.norm(V, axis=0, keepdims=True)
    p_spin = np.abs(V) ** 2
    spinor_eff = float(np.mean(1.0 / np.sum(p_spin ** 2, axis=0)))
    # Also compute link-aggregated (summing 2 spin components per link -> in [1, 64])
    p_link = p_spin.reshape(N // 2, 2, N).sum(axis=1)
    link_eff = float(np.mean(1.0 / np.sum(p_link ** 2, axis=0)))
    return spinor_eff, link_eff, u_err


def main():
    L = 4
    N_links = 4 * L * L
    verts_2i = generate_2i_600cell()
    non_id_ws = [float(v[0]) for v in verts_2i if v[0] < 1.0 - 1e-9]
    min_action_gap = 1.0 - max(non_id_ws)
    assert abs(min_action_gap - (1.0 - PHI / 2.0)) < 1e-12

    links_cont = [continuous_su2_link(i + 1) for i in range(N_links)]
    # Deterministic selection from 2I (avoiding identity so links are strongly non-abelian)
    non_id_2i = [v for v in verts_2i if abs(v[0] - 1.0) > 1e-9]
    links_2i = [q_to_su2(non_id_2i[(i * 7 + 13) % len(non_id_2i)]) for i in range(N_links)]

    angles = [0.0, 15.0, 30.0, 45.0, 60.0, 75.0, 90.0]
    results = []
    max_u_err = 0.0
    for a in angles:
        Uc = build_spin_donut_unitary(a, links_cont, L=L)
        U2 = build_spin_donut_unitary(a, links_2i, L=L)
        sc, lc, ec = spinor_link_eff(Uc)
        s2, l2, e2 = spinor_link_eff(U2)
        max_u_err = max(max_u_err, ec, e2)
        results.append({
            "alpha_deg": a,
            "su2_spinor_eff": round(sc, 4),
            "su2_link_eff": round(lc, 4),
            "su2_u_err": float(f"{ec:.2e}"),
            "2i_spinor_eff": round(s2, 4),
            "2i_link_eff": round(l2, 4),
            "2i_u_err": float(f"{e2:.2e}"),
        })

    assert max_u_err < 1e-13
    by_a = {r["alpha_deg"]: r for r in results}
    assert by_a[45.0]["su2_link_eff"] > by_a[0.0]["su2_link_eff"]
    assert by_a[45.0]["su2_link_eff"] > by_a[90.0]["su2_link_eff"]

    hol_cont = holonomy_spread(links_cont, L=L)
    hol_2i = holonomy_spread(links_2i, L=L)

    report = {
        "probe_id": "test_su2_600cell_spin_donut_network",
        "author": "Qamar Munawer",
        "date": "2026-12-20",
        "epistemic_tier": "Tier 1A (finite 128-state SU(2) vs 2I unitary operator; Tier 2 STRICTLY OPEN)",
        "rng_calls": 0,
        "group_2i_order": len(verts_2i),
        "group_2i_min_action_gap": round(min_action_gap, 10),
        "max_unitarity_err": float(f"{max_u_err:.2e}"),
        "holonomy_continuous_su2": hol_cont,
        "holonomy_discrete_2i": hol_2i,
        "angle_sweep": results,
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()

    out_path = Path("reports/test_su2_600cell_spin_donut_network.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(f"PASS: test_su2_600cell_spin_donut_network | |2I|={len(verts_2i)} | gap={min_action_gap:.6f} | max_u_err={max_u_err:.2e} | sha256={report['sha256'][:16]}...")
    print(f"Holonomy SU(2): {hol_cont}")
    print(f"Holonomy 2I:    {hol_2i}")
    print(f"{'alpha':>6}  {'SU2_link':>9}  {'SU2_spin':>9}  {'2I_link':>9}  {'2I_spin':>9}")
    for r in results:
        print(f"{r['alpha_deg']:>5.1f}°  {r['su2_link_eff']:>9.4f}  {r['su2_spinor_eff']:>9.4f}  {r['2i_link_eff']:>9.4f}  {r['2i_spinor_eff']:>9.4f}")


if __name__ == "__main__":
    main()
