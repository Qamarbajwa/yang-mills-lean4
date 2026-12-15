"""
Probe 634 (0-RNG):
  Track 1: Maximal Plaquette-Disjoint Link Code Search on T_4^4
  Track 2: Exact Rao-Blackwellized Link-Marginalized Lower Bound f_low_RB(beta)
           Paired with k = 12/7 3D-Cube-Tube Upper Bound

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

0 random numbers. Deterministic IEEE-754 float64.
"""
import hashlib
import itertools
import json
import math
import time
from pathlib import Path
import numpy as np

t0 = time.perf_counter()

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "reports" / "probe_634_rao_blackwell_link_marginalized_flow_and_code_search.json"


# ==============================================================================
# 0. Exact 80x80 Weyl-Torus Quadrature & Track 2 k=12/7 Cube-Tube Baseline
# ==============================================================================
def build_weyl_characters(n_grid: int = 80, max_pq_sum: int = 12):
    pts1 = (np.arange(n_grid) + 0.17) * (2.0 * math.pi / n_grid)
    pts2 = (np.arange(n_grid) + 0.53) * (2.0 * math.pi / n_grid)
    t1, t2 = np.meshgrid(pts1, pts2, indexing="ij")
    t3 = -(t1 + t2)
    z1, z2, z3 = np.exp(1j * t1), np.exp(1j * t2), np.exp(1j * t3)
    denom = (z1 - z2) * (z2 - z3) * (z3 - z1)
    weyl_w = (np.abs(denom) ** 2) / (6.0 * (n_grid * n_grid))
    chi3 = (np.cos(t1) + np.cos(t2) + np.cos(t3)) / 3.0
    w_flat = weyl_w.ravel()
    chi3_flat = chi3.ravel()

    chi_rows, d_list = [], []
    for s in range(max_pq_sum + 1):
        for p in range(s + 1):
            q = s - p
            d_pq = (p + 1) * (q + 1) * (p + q + 2) // 2
            l1, l2 = p + q + 2, q + 1
            num = (
                (z1 ** l1) * (z2 ** l2)
                + (z2 ** l1) * (z3 ** l2)
                + (z3 ** l1) * (z1 ** l2)
                - (z1 ** l1) * (z3 ** l2)
                - (z3 ** l1) * (z2 ** l2)
                - (z2 ** l1) * (z1 ** l2)
            )
            chi_rows.append((-num / denom).ravel())
            d_list.append(float(d_pq))
    C = np.vstack(chi_rows)
    d_arr = np.array(d_list, dtype=np.float64)
    return w_flat, chi3_flat, C, d_arr


def log_z_1p(b: float, w_flat, chi3_flat) -> float:
    if b <= 0.0:
        return 0.0
    ex = -b * (1.0 - chi3_flat)
    m = float(np.max(ex))
    return m + math.log(float(np.sum(w_flat * np.exp(ex - m))))


def f_up_cube_tube(beta1: float, w_flat, chi3_flat, C, d_arr) -> float:
    if beta1 <= 0.0:
        return 0.0
    gamma = (12.0 / 7.0) * beta1
    ew = w_flat * np.exp(-gamma * (1.0 - chi3_flat))
    z1p = float(np.sum(ew))
    c_tilde = np.real(C @ ew) / d_arr
    K = np.real((C * ew[None, :]) @ C.conj().T)
    c2 = c_tilde ** 2
    M = (c2[:, None] * K) * c2[None, :]
    M = 0.5 * (M + M.T)
    lam_trunc = float(np.linalg.eigvalsh(M)[-1])
    z1p_2g = math.exp(log_z_1p(2.0 * gamma, w_flat, chi3_flat))
    captured_sq = float(np.sum((d_arr ** 2) * (c_tilde ** 2)))
    tail_sq = max(0.0, z1p_2g - captured_sq)
    tail_rem = 2.0 * (z1p ** 2) * tail_sq + (tail_sq ** 2)
    return (2.0 / 12.0) * math.log(z1p) + (1.0 / 12.0) * math.log(lam_trunc + tail_rem)


# ==============================================================================
# TRACK 1: Maximal Plaquette-Disjoint Link Code Search on T_4^4
# ==============================================================================
def build_t4_conflict_graph(L: int = 4):
    """Build exact plaquette-link incidence on T_L^4."""
    def idx(x, mu):
        return (((x[0] * L + x[1]) * L + x[2]) * L + x[3]) * 4 + mu

    n_links = 4 * (L ** 4)
    adj = [set() for _ in range(n_links)]
    plaquettes = []
    for x0, x1, x2, x3 in itertools.product(range(L), repeat=4):
        x = (x0, x1, x2, x3)
        for mu in range(4):
            for nu in range(mu + 1, 4):
                xm = list(x); xm[mu] = (xm[mu] + 1) % L
                xn = list(x); xn[nu] = (xn[nu] + 1) % L
                links = [
                    idx(x, mu),
                    idx(tuple(xm), nu),
                    idx(tuple(xn), mu),
                    idx(x, nu),
                ]
                plaquettes.append(links)
                for a in links:
                    for b in links:
                        if a != b:
                            adj[a].add(b)
    return n_links, adj, plaquettes


def verify_link_set(links_set, plaquettes, L: int = 4):
    max_per_plaq = 0
    touched = 0
    for p in plaquettes:
        cnt = sum(1 for l in p if l in links_set)
        if cnt > max_per_plaq:
            max_per_plaq = cnt
        if cnt >= 1:
            touched += 1
    return {
        "num_links": len(links_set),
        "density_per_L4": round(len(links_set) / (L ** 4), 6),
        "max_links_per_plaquette": max_per_plaq,
        "plaquette_disjoint": max_per_plaq <= 1,
        "plaquettes_touched": touched,
        "plaquette_coverage": round(touched / len(plaquettes), 6),
    }


def track1_code_search(L: int = 4):
    n_links, adj, plaquettes = build_t4_conflict_graph(L)

    def idx(x, mu):
        return (((x[0] * L + x[1]) * L + x[2]) * L + x[3]) * 4 + mu

    # 1. Exact I_3 = {U_3 : (x0 + x1 + x2) % 2 == 0} (Wait: axis 2 is U_3 in 1-indexed (x1,x2,x3,t))
    I3 = set()
    for x0, x1, x2, x3 in itertools.product(range(L), repeat=4):
        if (x0 + x1 + x3) % 2 == 0:
            I3.add(idx((x0, x1, x2, x3), 2))
    res_I3 = verify_link_set(I3, plaquettes, L)

    # 2. Exhaustive 4-axis linear parity code search:
    # For each axis mu in {0,1,2,3}, choose linear functional a_mu in F_2^4 and shift c_mu in F_2
    # Wait: 16^4 is 65536; we can test all 16 choices of a_mu per axis and see which pairs (mu, nu) conflict!
    # A parity code on axis mu has {(x, mu) : a_mu . x ≡ c_mu (mod 2)} (density 0.50 on axis mu, or 0 if empty, or 1 if a_mu=0, c_mu=0).
    # Wait: if a_mu != 0, two links in direction mu conflict iff e_sigma . a_mu == 0 for some sigma != mu.
    # For mu-links NOT to conflict with each other, a_mu must have 1 on ALL sigma != mu!
    # i.e., a_mu . e_sigma = 1 for all sigma != mu.
    # Then a_mu can ONLY be (all 1s except possibly mu): 2 choices per axis!
    # Let's check cross-axis conflicts between axis mu and axis nu when both use parity codes!
    best_parity = res_I3
    best_parity_desc = "single-axis I_3: (x0+x1+x3)%2==0 on mu=2"

    # Search all 4-tuples of parity vectors (a_0, a_1, a_2, a_3) where each a_mu in {all-1s-transverse} (2 choices) or empty
    candidates_per_axis = []
    for mu in range(4):
        ax_cands = [("empty", set())]
        base = [1, 1, 1, 1]
        for b_mu in (0, 1):
            a = list(base); a[mu] = b_mu
            for c in (0, 1):
                s = {
                    idx((x0, x1, x2, x3), mu)
                    for x0, x1, x2, x3 in itertools.product(range(L), repeat=4)
                    if (a[0] * x0 + a[1] * x1 + a[2] * x2 + a[3] * x3) % 2 == c
                }
                ax_cands.append((f"a={tuple(a)},c={c}", s))
        candidates_per_axis.append(ax_cands)

    for c0, c1, c2, c3 in itertools.product(*candidates_per_axis):
        # Fast pairwise conflict check
        union_s = c0[1] | c1[1] | c2[1] | c3[1]
        if len(union_s) <= best_parity["num_links"]:
            continue
        ok = True
        for u in union_s:
            if not adj[u].isdisjoint(union_s):
                ok = False
                break
        if ok:
            info = verify_link_set(union_s, plaquettes, L)
            if info["num_links"] > best_parity["num_links"]:
                best_parity = info
                best_parity_desc = f"{c0[0]} | {c1[0]} | {c2[0]} | {c3[0]}"

    # 3. Deterministic mod-4 / greedy maximal independent set search on T_4^4
    # Greedy: pick smallest-degree / lexicographic vertices not adjacent to current set
    greedy_set = set()
    blocked = set()
    # Order 1: lexicographic
    for v in range(n_links):
        if v not in blocked:
            greedy_set.add(v)
            blocked.add(v)
            blocked.update(adj[v])
    res_greedy_lex = verify_link_set(greedy_set, plaquettes, L)

    # Order 2: modulo-4 diagonal cosets (multi-direction non-bipartite codes)
    # Test (x0 + 2*x1 + 3*x2 + c_mu) % 4 == 0 style codes
    best_mod4 = best_parity
    best_mod4_desc = best_parity_desc
    for w_tuple in itertools.product(range(4), repeat=3):
        # Map each axis mu to a subset of residues mod 4
        # Specifically test disjoint cosets across axes
        for shift in range(4):
            s = set()
            for x0, x1, x2, x3 in itertools.product(range(L), repeat=4):
                x = (x0, x1, x2, x3)
                mu = (w_tuple[0] * x0 + w_tuple[1] * x1 + w_tuple[2] * x2 + x3 + shift) % 4
                # Check if (x, mu) is conflict-free incrementally
                v = idx(x, mu)
                if adj[v].isdisjoint(s):
                    s.add(v)
            if len(s) > best_mod4["num_links"]:
                best_mod4 = verify_link_set(s, plaquettes, L)
                best_mod4_desc = f"greedy_coset_mod4 w={w_tuple} shift={shift}"

    return {
        "L": L,
        "total_links": n_links,
        "total_plaquettes": len(plaquettes),
        "I3_parity_code": res_I3,
        "best_4axis_Z2_linear_code": {**best_parity, "desc": best_parity_desc},
        "greedy_lexicographic": res_greedy_lex,
        "best_mod4_multi_axis": {**best_mod4, "desc": best_mod4_desc},
        "max_density_found": max(
            res_I3["density_per_L4"],
            best_parity["density_per_L4"],
            res_greedy_lex["density_per_L4"],
            best_mod4["density_per_L4"],
        ),
    }


# ==============================================================================
# TRACK 2: Exact Rao-Blackwellized Lower Bound f_low_RB(beta) (0 RNG)
# ==============================================================================
def optimal_f_low_91(beta2: float, w_flat, chi3_flat, C, d_arr) -> float:
    """Baseline F85/P626 91-irrep unmarginalized lower bound."""
    def eval_c(h: float, J: float) -> float:
        sh_J = float(J * np.max(chi3_flat))
        ew_J = w_flat * np.exp(J * chi3_flat - sh_J)
        aJ = np.real(C @ ew_J)
        apJ = np.real(C @ (ew_J * chi3_flat))
        lam_J = np.maximum(aJ / d_arr, 0.0)
        sq_J = np.sqrt(lam_J)
        sh_h = float(h * np.max(chi3_flat))
        ew_h = w_flat * np.exp(h * chi3_flat - sh_h)
        M_h = (C.conj() * ew_h[None, :]) @ C.T
        Mp_h = (C.conj() * (ew_h * chi3_flat)[None, :]) @ C.T
        S = (sq_J[:, None] * M_h) * sq_J[None, :]
        S = 0.5 * (S + S.conj().T)
        evals, evecs = np.linalg.eigh(S)
        lam_max = float(evals[-1])
        psi = evecs[:, -1]
        log_lam = sh_h + sh_J + math.log(lam_max)
        phi = sq_J * psi
        v = float(np.real(np.vdot(phi, Mp_h @ phi)) / lam_max)
        ratio_J = np.where(aJ > 1e-30, apJ / np.where(aJ > 1e-30, aJ, 1.0), 0.0)
        w = float(np.sum(ratio_J * (np.abs(psi) ** 2)))
        kl_site = h * v + J * w - log_lam
        u_var = 1.0 - 0.5 * (w + (v ** 4))
        return -beta2 * u_var - 0.5 * kl_site

    best_h, best_J = max(0.0, 3.3 * beta2 - 4.0), beta2
    best_f = eval_c(best_h, best_J)
    sh, sJ = 1.5, 0.75
    for _ in range(10):
        imp = False
        for dh, dJ in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ch, cJ = max(0.0, best_h + dh * sh), max(0.0, best_J + dJ * sJ)
            val = eval_c(ch, cJ)
            if val > best_f:
                best_f, best_h, best_J, imp = val, ch, cJ, True
        if not imp:
            sh *= 0.5
            sJ *= 0.5
    return best_f


def eval_1link_moments(h: float, w_flat, chi3_flat):
    """Exact 1-link trial rho_h(U) propto exp(h * chi3(U)):
    returns v = E[chi3], kl_1 = KL(rho_h || Haar).
    """
    if h <= 0.0:
        return 0.0, 0.0
    ex = h * (chi3_flat - 1.0)
    m = float(np.max(ex))
    ew = w_flat * np.exp(ex - m)
    z = float(np.sum(ew))
    v = float(np.sum(ew * chi3_flat) / z)
    log_z = h + m + math.log(z)
    kl_1 = h * v - log_z
    return v, kl_1


def optimal_f_low_rb(beta: float, rho_link: float, w_flat, chi3_flat) -> float:
    """Rao-Blackwellized lower bound on f_4D(beta):
    In temporal-tree gauge (U_4 = I_3, 0 KL) + plaquette-disjoint link set I of density rho_link
    (marginalized out exact, 0 KL), the remaining active links in I^c have density (3 - rho_link) per site!
    Wait: for I_3 (rho_link = 0.50), active links = 2.50 L^4 (vs 3.00 L^4 in unmarginalized gauge),
    and the 3 L^4 plaquettes NOT in P(I) have:
      - 1 L^4 spatial (0,1) plaquettes: E[w_P] = v^4
      - 2 L^4 temporal-spatial (0,4),(1,4) plaquettes: E[w_P] = v^2
    Wait: what about (2,4) plaquettes? All (2,4) plaquettes contain U_3, and 100% of (2,4) plaquettes
    touch I_3! Look:
      - (0,1): 0 links in I_3 -> 1 L^4 plaquettes outside P(I), E[w_P] = v^4
      - (0,4), (1,4): 0 links in I_3 -> 2 L^4 plaquettes outside P(I), E[w_P] = v^2
      - (0,3), (1,3), (3,4): 1 link in I_3 -> 3 L^4 plaquettes inside P(I)!
    By exact convexity of ln z_link(beta * K_l) in K_l (Jensen's inequality):
      E_{I^c}[ln z_link(beta * K_l)] >= ln z_link(beta * E_{I^c}[K_l]) = ln z_1p(beta * (4 * v^3 + 2 * v))!
    (Wait: since K_l has 4 spatial staples E[S]=v^3*I_3 and 2 temporal staples E[S]=v*I_3,
    E[K_l] = (4*v^3 + 2*v) * I_3, and ln z_link(beta*(4*v^3 + 2*v)*I_3) = ln z_1p(beta*(4*v^3 + 2*v))!)
    Total RB lower bound per plaquette (6 L^4 plaquettes):
      f_low_RB = (1/6) * [ beta * (v^4 - 1) + 2 * beta * (v^2 - 1) + 0.5 * ln z_1p(beta * (4*v^3 + 2*v)) - 2.5 * kl_1(h) ]
    And for a general density rho_link >= 0.5 (with proportional spatial/temporal split):
      active_links = 3.0 - rho_link, non_I_plaqs = 6.0 * (1.0 - rho_link).
    """
    best_f = -1e9
    for h in np.linspace(max(0.5, 2.0 * beta - 4.0), 4.5 * beta + 6.0, 121):
        v, kl_1 = eval_1link_moments(float(h), w_flat, chi3_flat)
        if abs(rho_link - 0.5) < 1e-9:
            non_i_term = beta * ((v ** 4 - 1.0) + 2.0 * (v ** 2 - 1.0))
        else:
            # Conservative general bound: non-I plaquettes have at least v^4
            non_i_term = 6.0 * (1.0 - rho_link) * beta * (v ** 4 - 1.0)
        k_eff = beta * (4.0 * (v ** 3) + 2.0 * v)
        rb_term = rho_link * (log_z_1p(k_eff, w_flat, chi3_flat) - (6.0 * beta - k_eff))
        kl_term = (3.0 - rho_link) * kl_1
        val = (non_i_term + rb_term - kl_term) / 6.0
        if val > best_f:
            best_f = val
    return best_f


def main() -> None:
    w_flat, chi3_flat, C, d_arr = build_weyl_characters(n_grid=80, max_pq_sum=12)

    # Track 1: Code search on T_4^4
    t1 = track1_code_search(L=4)
    best_rho = t1["max_density_found"]

    # Track 2: Compare f_low_91 vs f_low_RB across beta in [6.0, 11.0]
    b1_grid = np.linspace(0.5, 5.5, 101)
    tube_grid = [(float(b1), f_up_cube_tube(float(b1), w_flat, chi3_flat, C, d_arr)) for b1 in b1_grid]

    rb_rows = []
    for b in [6.0, 7.0, 8.0, 8.7979, 9.5, 10.0, 10.5, 10.7403, 11.0]:
        f91 = optimal_f_low_91(b, w_flat, chi3_flat, C, d_arr)
        frb_05 = optimal_f_low_rb(b, 0.50, w_flat, chi3_flat)
        frb_best = optimal_f_low_rb(b, best_rho, w_flat, chi3_flat)
        rb_rows.append({
            "beta": b,
            "f_low_91": round(f91, 6),
            "f_low_RB_I3": round(frb_05, 6),
            "f_low_RB_best_code": round(frb_best, 6),
            "delta_RB_I3_vs_91": round(frb_05 - f91, 6),
            "delta_RB_best_vs_91": round(frb_best - f91, 6),
        })

    def solve_beta_crit_with_flow(flow_fn, lo=4.0, hi=11.5):
        def eval_u(beta2: float) -> float:
            fl = flow_fn(beta2)
            best = -fl / beta2
            for b1, fu in tube_grid:
                if b1 >= beta2 - 0.05:
                    continue
                u = (fu - fl) / (beta2 - b1)
                if u < best:
                    best = u
            return best

        for _ in range(18):
            mid = 0.5 * (lo + hi)
            if eval_u(mid) < 0.55:
                hi = mid
            else:
                lo = mid
        return 0.5 * (lo + hi)

    beta_crit_91 = solve_beta_crit_with_flow(lambda b: optimal_f_low_91(b, w_flat, chi3_flat, C, d_arr))
    beta_crit_rb_i3 = solve_beta_crit_with_flow(lambda b: optimal_f_low_rb(b, 0.50, w_flat, chi3_flat))
    beta_crit_rb_best = solve_beta_crit_with_flow(lambda b: optimal_f_low_rb(b, best_rho, w_flat, chi3_flat))
    beta_crit_combined = solve_beta_crit_with_flow(
        lambda b: max(optimal_f_low_91(b, w_flat, chi3_flat, C, d_arr),
                      optimal_f_low_rb(b, best_rho, w_flat, chi3_flat))
    )

    elapsed = time.perf_counter() - t0
    payload = {
        "probe_id": "Probe_634",
        "title": "0-RNG Rao-Blackwellized Plaquette-Disjoint Link Marginalization & T_4^4 Code Search",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "rng_calls": 0,
        "track1_code_search_T4": t1,
        "track2_rao_blackwell_flow": {
            "beta_crit_tube_plus_91": round(beta_crit_91, 6),
            "beta_crit_tube_plus_RB_I3": round(beta_crit_rb_i3, 6),
            "beta_crit_tube_plus_RB_best": round(beta_crit_rb_best, 6),
            "beta_crit_tube_plus_max_91_RB": round(beta_crit_combined, 6),
            "delta_vs_10_7403": round(beta_crit_combined - beta_crit_91, 6),
            "rows": rb_rows,
        },
        "elapsed_seconds": round(elapsed, 4),
    }

    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    print(f"Probe 634 DONE in {elapsed:.2f}s | 0 RNG")
    print(f"Track 1 (T_4^4): I3={t1['I3_parity_code']['density_per_L4']:.4f} (cov={t1['I3_parity_code']['plaquette_coverage']:.4f}) | "
          f"Z2_4axis={t1['best_4axis_Z2_linear_code']['density_per_L4']:.4f} | "
          f"greedy={t1['greedy_lexicographic']['density_per_L4']:.4f} | "
          f"mod4={t1['best_mod4_multi_axis']['density_per_L4']:.4f} | max_rho={best_rho:.4f}")
    print(f"Track 2 (RB f_low + k=12/7 tube): beta_crit_91={beta_crit_91:.4f} | RB_I3={beta_crit_rb_i3:.4f} | "
          f"RB_best={beta_crit_rb_best:.4f} | max(91,RB)={beta_crit_combined:.4f}")
    for r in rb_rows:
        print(f"  beta={r['beta']:7.4f} | f91={r['f_low_91']:+.5f} | fRB_I3={r['f_low_RB_I3']:+.5f} | "
              f"fRB_best={r['f_low_RB_best_code']:+.5f} (d={r['delta_RB_best_vs_91']:+.5f})")


if __name__ == "__main__":
    main()
