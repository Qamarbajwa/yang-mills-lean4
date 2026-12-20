"""0-RNG Verifier for the 600-cell ({3,3,5}) binary icosahedral group 2I subset SU(2).

Verifies exact combinatorial & metric invariants of the 600-cell on S^3:
  - 120 unit quaternion vertices (8 axis + 16 half-integer + 96 even golden permutations)
  - 720 edges of exact length 1/phi (inner product cos(36 deg) = phi/2)
  - 1200 equilateral triangular faces
  - 600 regular tetrahedra (20 Boerdijk-Coxeter rings x 30 tetrahedra)
  - Exact Coxeter 4x4 Gram pivot S_4 = 1/4 at c = cos(72 deg) = (sqrt(5) - 1)/4
"""
import itertools
import math
import numpy as np


def build_600_cell_vertices() -> np.ndarray:
    phi = (1.0 + math.sqrt(5.0)) / 2.0
    inv_phi = 1.0 / phi
    verts = set()

    def add(v):
        verts.add(tuple(round(x, 12) for x in v))

    # 8 axis vertices: (+-1, 0, 0, 0) permutations
    for i in range(4):
        for s in (-1.0, 1.0):
            v = [0.0, 0.0, 0.0, 0.0]
            v[i] = s
            add(v)

    # 16 half-integer vertices: (+-1/2, +-1/2, +-1/2, +-1/2)
    for signs in itertools.product((-0.5, 0.5), repeat=4):
        add(signs)

    # 96 even permutations of (+-phi/2, +-1/2, +-1/(2*phi), 0)
    even_perms = []
    for p in itertools.permutations(range(4)):
        inv = sum(1 for i in range(4) for j in range(i + 1, 4) if p[i] > p[j])
        if inv % 2 == 0:
            even_perms.append(p)
    base_vals = (phi / 2.0, 0.5, inv_phi / 2.0, 0.0)
    for p in even_perms:
        for s0, s1, s2 in itertools.product((-1.0, 1.0), repeat=3):
            vals = [s0 * base_vals[0], s1 * base_vals[1], s2 * base_vals[2], 0.0]
            add([vals[p[i]] for i in range(4)])

    arr = np.array(sorted(verts), dtype=np.float64)
    return arr


def main() -> None:
    phi = (1.0 + math.sqrt(5.0)) / 2.0
    inv_phi = 1.0 / phi
    verts = build_600_cell_vertices()
    n_v = verts.shape[0]
    norm_err = float(np.max(np.abs(np.linalg.norm(verts, axis=1) - 1.0)))

    # Pairwise dot products
    dots = verts @ verts.T
    target_dot = phi / 2.0  # cos(pi/5) = cos(36 deg)
    adj = np.abs(dots - target_dot) < 1e-9
    n_e = int(np.sum(adj)) // 2

    # Compute exact edge length from adjacency
    ei, ej = np.where(np.triu(adj, 1))
    edge_lens = np.linalg.norm(verts[ei] - verts[ej], axis=1)
    edge_err = float(np.max(np.abs(edge_lens - inv_phi)))

    # Count equilateral triangles (3-cliques) and regular tetrahedra (4-cliques)
    nbrs = [set(np.where(adj[i])[0].tolist()) for i in range(n_v)]
    n_f = 0
    n_c = 0
    for i in range(n_v):
        ni = [j for j in nbrs[i] if j > i]
        for j in ni:
            common_ij = sorted(k for k in (nbrs[i] & nbrs[j]) if k > j)
            n_f += len(common_ij)
            for k in common_ij:
                common_ijk = [l for l in (nbrs[i] & nbrs[j] & nbrs[k]) if l > k]
                n_c += len(common_ijk)

    # Check Coxeter 4x4 Gram pivot S_4 at c = cos(72 deg) = (sqrt(5)-1)/4
    c = (math.sqrt(5.0) - 1.0) / 4.0
    g4 = np.full((4, 4), -c, dtype=np.float64)
    np.fill_diagonal(g4, 1.0)
    g3 = g4[:3, :3]
    s4 = float(np.linalg.det(g4) / np.linalg.det(g3))
    euler_chi = n_v - n_e + n_f - n_c

    assert n_v == 120, f"Expected 120 vertices, got {n_v}"
    assert n_e == 720, f"Expected 720 edges, got {n_e}"
    assert n_f == 1200, f"Expected 1200 faces, got {n_f}"
    assert n_c == 600, f"Expected 600 cells, got {n_c}"
    assert euler_chi == 0, f"Expected S^3 Euler char 0, got {euler_chi}"
    assert norm_err < 1e-11 and edge_err < 1e-11
    assert abs(s4 - 0.25) < 1e-14

    print(
        f"600_CELL_PASS V={n_v} E={n_e} F={n_f} C={n_c} (V-E+F-C={euler_chi}) "
        f"edge_len={inv_phi:.6f} (err={edge_err:.2e}) S4={s4:.12f}"
    )


if __name__ == "__main__":
    main()
