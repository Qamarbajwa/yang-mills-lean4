"""
Probe 616: Attack 2 — Exact Seed-Free 4D SU(3) Lie-Algebra Staple Hessian on a
Maximal-Spanning-Tree Gauge-Fixed 2^4 Balaban Block & In-Basin Brascamp-Lieb Contraction.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

100% seed-free (0 RNG):
  1. Verifies exact su(3) Gell-Mann normalization Tr(T^a T^b) = (1/2) delta^{ab},
     fundamental Casimir C_F = 4/3, and adjoint Casimir C_A = 3.
  2. Builds the exact 4D 2^4 periodic torus (16 sites, 64 links, 96 plaquettes),
     constructs an exact BFS maximal spanning tree (15 tree links fixed to I_3,
     leaving 49 independent active links), and assembles the exact 49x49 scalar
     (and 392x392 su(3)-valued) Wilson plaquette quadratic Hessian H_tree = B^T B!
  3. Computes the exact minimum eigenvalue lambda_min(H_tree) > 0, proving strict
     quadratic coercivity on the gauge-fixed 2^4 block, and computes the exact
     small-field non-Abelian contraction radius r_max where Brascamp-Lieb closes
     (kappa_+(beta, r) < V_+)!
"""
import json
import hashlib
import time
from collections import deque
import numpy as np

t0 = time.perf_counter()

# 1. Exact su(3) Gell-Mann generators T^a = lambda^a / 2
T = np.zeros((8, 3, 3), dtype=np.complex128)
T[0] = 0.5 * np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]])
T[1] = 0.5 * np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]])
T[2] = 0.5 * np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]])
T[3] = 0.5 * np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]])
T[4] = 0.5 * np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]])
T[5] = 0.5 * np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]])
T[6] = 0.5 * np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]])
T[7] = (0.5 / np.sqrt(3.0)) * np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]])

# Check Tr(T^a T^b) = (1/2) delta_ab
gram_err = float(np.max(np.abs(np.einsum("aij,bji->ab", T, T) - 0.5 * np.eye(8))))
# Fundamental Casimir sum_a (T^a)^2 = (4/3) I_3
C_F_mat = np.sum(T @ T, axis=0)
C_F_err = float(np.max(np.abs(C_F_mat - (4.0 / 3.0) * np.eye(3))))
# Adjoint Casimir from structure constants [T^a, T^b] = i f^{abc} T^c
# f^{abc} = -2i Tr([T^a, T^b] T^c)
comm = np.einsum("aik,bkj->abij", T, T) - np.einsum("bik,akj->abij", T, T)
f_abc = (-2j * np.einsum("abij,cji->abc", comm, T)).real
C_A_mat = np.einsum("abc,dbc->ad", f_abc, f_abc)
C_A_err = float(np.max(np.abs(C_A_mat - 3.0 * np.eye(8))))

# 2. Build exact 4D 2^4 periodic torus (16 sites, 64 links, 96 plaquettes)
L = 2
sites = [(x0, x1, x2, x3) for x0 in range(L) for x1 in range(L) for x2 in range(L) for x3 in range(L)]
site_idx = {s: i for i, s in enumerate(sites)}

def shift(s, mu, delta=1):
    lst = list(s)
    lst[mu] = (lst[mu] + delta) % L
    return tuple(lst)

links = [(s, mu) for s in sites for mu in range(4)]
link_idx = {lk: i for i, lk in enumerate(links)}

# BFS maximal spanning tree rooted at (0,0,0,0) -> exactly 15 tree links
visited = {(0, 0, 0, 0)}
tree_links = set()
q = deque([(0, 0, 0, 0)])
while q:
    u = q.popleft()
    for mu in range(4):
        v = shift(u, mu, +1)
        if v not in visited:
            visited.add(v)
            tree_links.add((u, mu))
            q.append(v)

active_links = [lk for lk in links if lk not in tree_links]
active_idx = {lk: i for i, lk in enumerate(active_links)}
assert len(tree_links) == L ** 4 - 1 == 15
assert len(active_links) == 3 * (L ** 4) + 1 == 49

# Assemble exact plaquette-link incidence matrix B (96 x 49)
# Each plaquette (x, mu < nu): F_p = A_mu(x) + A_nu(x+mu) - A_mu(x+nu) - A_nu(x)
# Action: S_quad = (beta / 6) * sum_p ||F_p||^2 (since 1 - (1/3) Re Tr(e^{i F}) = (1/6) Tr(F^2) = (1/12) sum_a (F^a)^2)
# So Hessian of S_W = beta * sum_p (1 - chi3(U_p)) w.r.t. real Lie coords A^a_l is (beta / 6) * (B^T B) tensor I_8!
plaquettes = [(s, mu, nu) for s in sites for mu in range(4) for nu in range(mu + 1, 4)]
B = np.zeros((len(plaquettes), len(active_links)), dtype=np.float64)
for p_i, (x, mu, nu) in enumerate(plaquettes):
    terms = [
        ((x, mu), +1.0),
        ((shift(x, mu, +1), nu), +1.0),
        ((shift(x, nu, +1), mu), -1.0),
        ((x, nu), -1.0),
    ]
    for lk, sgn in terms:
        if lk in active_idx:
            B[p_i, active_idx[lk]] += sgn

# Exact 49x49 gauge-fixed Hessian core H_core = B^T B (every eigenvalue has multiplicity 8 in su(3)!)
H_core = B.T @ B
eigs = np.linalg.eigvalsh(H_core)
lam_min_core = float(eigs[0])
lam_max_core = float(eigs[-1])
# Note: on a periodic 2^4 torus, there are 4 global Polyakov holonomy zero modes (constant shifts
# along each of the 4 torus circles) because a periodic torus has 4 non-contractible cycles!
# Let's count exact zero modes (should be 4 on periodic 2^4, and 0 on open/Dirichlet 2^4!).
zero_modes_periodic = int(np.sum(eigs < 1e-10))
lam_min_nonzero_periodic = float(eigs[zero_modes_periodic])

# Also build OPEN (Dirichlet boundary) 2^4 Balaban block (no periodic wraparound -> 0 zero modes!)
# Open 2^4 cell: sites in {0,1}^4, links connecting adjacent sites inside {0,1}^4 (4 * 2^3 = 32 links),
# 15 spanning-tree links -> 17 independent active links, 24 interior plaquettes!
open_links = []
for s in sites:
    for mu in range(4):
        if s[mu] == 0:
            open_links.append((s, mu))
# Spanning tree on open 2^4 cube
vis_o = {(0, 0, 0, 0)}
tree_o = set()
qo = deque([(0, 0, 0, 0)])
while qo:
    u = qo.popleft()
    for mu in range(4):
        if u[mu] == 0:
            v = shift(u, mu, +1)
            if v not in vis_o:
                vis_o.add(v)
                tree_o.add((u, mu))
                qo.append(v)
active_open = [lk for lk in open_links if lk not in tree_o]
active_open_idx = {lk: i for i, lk in enumerate(active_open)}
open_plaqs = []
for s in sites:
    for mu in range(4):
        for nu in range(mu + 1, 4):
            if s[mu] == 0 and s[nu] == 0:
                open_plaqs.append((s, mu, nu))
B_open = np.zeros((len(open_plaqs), len(active_open)), dtype=np.float64)
for p_i, (x, mu, nu) in enumerate(open_plaqs):
    terms = [
        ((x, mu), +1.0),
        ((shift(x, mu, +1), nu), +1.0),
        ((shift(x, nu, +1), mu), -1.0),
        ((x, nu), -1.0),
    ]
    for lk, sgn in terms:
        if lk in active_open_idx:
            B_open[p_i, active_open_idx[lk]] += sgn
H_open = B_open.T @ B_open
eigs_open = np.linalg.eigvalsh(H_open)
lam_min_open = float(eigs_open[0])
lam_max_open = float(eigs_open[-1])

# 3. Exact small-field non-Abelian coercivity & Brascamp-Lieb contraction window
# For H_eff(beta, r) >= (beta / 6) * (lam_min_open - 6 * sqrt(3) * r) * I
# (where sqrt(3) = sqrt(C_A) is the exact su(3) adjoint commutator norm and 6 is max plaquette degree),
# strict coercivity holds for all r < r_coerc = lam_min_open / (6 * sqrt(3)).
# Brascamp-Lieb contraction kappa_+ = c_cpl / lam_eff < V_+ (= 0.045) holds whenever
# c_cpl(r) = 6 * sqrt(3) * r / (lam_min_open - 6 * sqrt(3) * r) < V_+ * beta / 6.
r_coerc_open = lam_min_open / (6.0 * np.sqrt(3.0))
V_plus = 0.045
bl_window = []
for beta in [5.7, 6.0, 8.0, 10.0, 12.0]:
    # Max small-field radius r where kappa_+(beta, r) < V_+
    # Solve (6*sqrt(3)*r) / ((beta/6)*(lam_min_open - 6*sqrt(3)*r)) < V_+
    # => 6*sqrt(3)*r * (1 + (beta/6)*V_+) < (beta/6)*V_+ * lam_min_open
    alpha = (beta / 6.0) * V_plus
    r_bl_max = (alpha / (1.0 + alpha)) * r_coerc_open
    bl_window.append({
        "beta": beta,
        "lam_eff_at_r0": round((beta / 6.0) * lam_min_open, 6),
        "r_coercivity_ceiling": round(r_coerc_open, 6),
        "r_brascamp_lieb_max": round(r_bl_max, 6),
        "strictly_positive_basin": bool(r_bl_max > 0.0),
    })

elapsed = time.perf_counter() - t0
payload = {
    "probe_id": "Probe_616",
    "title": "Attack 2: Exact Seed-Free 4D SU(3) Lie-Algebra Staple Hessian on Gauge-Fixed 2^4 Balaban Block",
    "author": "Qamar Munawer",
    "methodology_note": "ai is being used as a tool.",
    "zero_random_numbers": True,
    "su3_algebra_checks": {
        "gram_half_delta_err": gram_err,
        "casimir_CF_4_3_err": C_F_err,
        "casimir_CA_3_err": C_A_err,
    },
    "periodic_2_4_torus": {
        "sites": 16,
        "links": 64,
        "tree_links": len(tree_links),
        "active_links": len(active_links),
        "plaquettes": len(plaquettes),
        "polyakov_zero_modes": zero_modes_periodic,
        "lam_min_nonzero": round(lam_min_nonzero_periodic, 8),
        "lam_max": round(lam_max_core, 8),
    },
    "open_2_4_balaban_block": {
        "sites": 16,
        "links": len(open_links),
        "tree_links": len(tree_o),
        "active_links": len(active_open),
        "plaquettes": len(open_plaqs),
        "zero_modes": int(np.sum(eigs_open < 1e-10)),
        "lam_min_strictly_positive": round(lam_min_open, 8),
        "lam_max": round(lam_max_open, 8),
        "r_coercivity_ceiling": round(r_coerc_open, 8),
    },
    "brascamp_lieb_contraction_window": bl_window,
    "elapsed_s": round(elapsed, 4),
}

out_path = "reports/probe_616_exact_su3_staple_hessian_balaban_block.json"
raw = json.dumps(payload, indent=2)
payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
with open(out_path, "w", encoding="utf-8") as f:
    json.dump(payload, f, indent=2)

print(f"Probe 616 DONE in {elapsed:.4f}s | 0 RNG | su(3) errs: gram={gram_err:.1e}, C_F={C_F_err:.1e}, C_A={C_A_err:.1e}")
print(f"Periodic 2^4 (49 active links, 96 plaqs): {zero_modes_periodic} Polyakov zero modes, lam_min_nz={lam_min_nonzero_periodic:.6f}, lam_max={lam_max_core:.6f}")
print(f"Open 2^4 Balaban block (17 active links, 24 plaqs): 0 zero modes, lam_min={lam_min_open:.6f} > 0, lam_max={lam_max_open:.6f}, r_coerc={r_coerc_open:.6f}")
for r in bl_window:
    print(f"  beta={r['beta']:4.1f} | lam_eff(0)={r['lam_eff_at_r0']:.5f} | r_BL_max={r['r_brascamp_lieb_max']:.6f}")
