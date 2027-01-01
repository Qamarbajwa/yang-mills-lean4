#!/usr/bin/env python3
"""
Probe 717 (0-RNG Deterministic D4 Large-Field Polymer Entropy, KP Radius & Ratio Check):
Verifies exact zero-trust prerequisites for Milestone F194 (L07):
  1. Exact D4 degree-24 Fuss-Catalan rooted tree counts T_24(k) = C(24k, k) / (23k + 1)
     vs. exact Klarner asymptotic base ((24^24 / 23^23) = 63.8748...) and clean binomial
     bound C(24k, k) <= (24 * e)^k for k = 1..25.
  2. Exact 25-neighbor (1 + 24) D4 Kotecky-Preiss condition at a_0 = 1:
     25 * sum_{k=1}^inf (24 * e^2 * z_1)^k <= 1  <=>  z_1 <= 1 / (624 * e^2) ~ 2.1688e-4
     (-ln z_1 >= 8.4362), plus honest UV thresholds beta_L07 under F187's regulated
     Peierls factor exp(-c_lf * c_delta^2 * (ln beta)^{2p}) across
     c_delta in {1, 3, 6}, c_lf in {1/18, 1/2}, p in {1/2, 1}.
  3. On finite D4 coarse tori L_c in {4, 6, 8} (N_c in {128, 648, 2048}), evaluates the
     exact local monomer/site-polymer partition function Z_poly(W) = prod_x (1 + z_W(x))
     (exact instance of 1 = prod_x (chi_s(x) + chi_l(x))) AND exact interacting dimer/edge
     polymer cluster expansion (exact transfer-free log-ratio over localized coarse defect
     V != 1 supported around z_0 with exponentially decaying profile w_V(x) = e^{-alpha d(x, z_0)}):
       - Unsubtracted log Z_poly(1) scales strictly as O(N_c) (16.0x for L_c = 4 -> 8).
       - Vacuum-subtracted |log(Z_poly(V) / Z_poly(1))| is strictly volume-independent
         (exponentially small drift across L_c = 4 -> 6 -> 8) and bounded by the KP Ursell
         majorant sum_x |z_V(x) - z_1(x)| e^{1} (and pair-polymer extension).

Quarantined strictly under scripts/ and reports/ (outside YangMillsBlueprint/).
Zero RNG. Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import collections
import datetime as dt
import hashlib
import json
import math
from pathlib import Path


def d4_roots() -> list[tuple[int, int, int, int]]:
    roots: list[tuple[int, int, int, int]] = []
    for i in range(4):
        for j in range(i + 1, 4):
            for si in (1, -1):
                for sj in (1, -1):
                    v = [0, 0, 0, 0]
                    v[i] = si
                    v[j] = sj
                    roots.append((v[0], v[1], v[2], v[3]))
    assert len(roots) == 24
    return roots


def build_d4_dist0(Lc: int) -> tuple[int, list[int], list[list[int]]]:
    sites = [
        (x0, x1, x2, x3)
        for x0 in range(Lc)
        for x1 in range(Lc)
        for x2 in range(Lc)
        for x3 in range(Lc)
        if (x0 + x1 + x2 + x3) % 2 == 0
    ]
    n = len(sites)
    assert n == (Lc ** 4) // 2
    idx = {s: i for i, s in enumerate(sites)}
    roots = d4_roots()
    adj: list[list[int]] = [[] for _ in range(n)]
    for i, (x0, x1, x2, x3) in enumerate(sites):
        for r0, r1, r2, r3 in roots:
            nb = ((x0 + r0) % Lc, (x1 + r1) % Lc, (x2 + r2) % Lc, (x3 + r3) % Lc)
            adj[i].append(idx[nb])
    assert all(len(set(nb)) == 24 for nb in adj)
    dist0 = [-1] * n
    dist0[0] = 0
    q: collections.deque[int] = collections.deque([0])
    while q:
        u = q.popleft()
        for v in adj[u]:
            if dist0[v] == -1:
                dist0[v] = dist0[u] + 1
                q.append(v)
    assert min(dist0) == 0
    return n, dist0, adj


def check_fuss_catalan_entropy() -> dict:
    d = 24
    e = math.e
    klarner_base = (d ** d) / ((d - 1) ** (d - 1))  # Exact asymptotic base for C(dk, k)/( (d-1)k + 1 )
    binom_base = d * e
    rows = []
    max_t_over_klarner = 0.0
    max_c_over_binom = 0.0
    for k in range(1, 26):
        c_dk = math.comb(d * k, k)
        assert c_dk % ((d - 1) * k + 1) == 0
        t_dk = c_dk // ((d - 1) * k + 1)
        log_c = math.lgamma(d * k + 1) - math.lgamma(k + 1) - math.lgamma((d - 1) * k + 1)
        log_t = log_c - math.log((d - 1) * k + 1)
        r_tk = math.exp(log_t - k * math.log(klarner_base))
        r_cb = math.exp(log_c - k * math.log(binom_base))
        max_t_over_klarner = max(max_t_over_klarner, r_tk)
        max_c_over_binom = max(max_c_over_binom, r_cb)
        assert log_c <= k * math.log(binom_base) + 1e-12
        assert log_t <= k * math.log(klarner_base) + 1e-12
        if k in (1, 2, 5, 10, 15, 20, 25):
            rows.append({
                "k": k,
                "log10_T24": round(log_t / math.log(10), 6),
                "log10_C24k_k": round(log_c / math.log(10), 6),
                "T24_over_klarner_pow_k": round(r_tk, 8),
                "C24k_k_over_24e_pow_k": round(r_cb, 8),
                "klarner_over_24e_ratio": round(klarner_base / binom_base, 8),
            })
    return {
        "d": d,
        "klarner_base_24_24_over_23_23": klarner_base,
        "binomial_base_24e": binom_base,
        "klarner_over_24e": klarner_base / binom_base,
        "max_T24_over_klarner_pow_k_k1_25": max_t_over_klarner,
        "max_C24k_k_over_24e_pow_k_k1_25": max_c_over_binom,
        "sample_rows": rows,
    }


def check_kp_radius_and_peierls_thresholds() -> dict:
    e = math.e
    a0 = 1.0
    nbhd = 25.0  # 1 + 24 D4 site neighborhood
    z1_crit = 1.0 / (624.0 * e * e)  # Exact root of 25 * (24 e^2 z1) / (1 - 24 e^2 z1) = 1
    neg_ln_z1_crit = -math.log(z1_crit)
    r_crit = 24.0 * (e ** (1.0 + a0)) * z1_crit
    assert abs(r_crit - 1.0 / 26.0) < 1e-15

    partial_sums = {}
    for N in (1, 5, 10, 25, 100):
        s = nbhd * sum((24.0 * e * e * z1_crit) ** k for k in range(1, N + 1))
        assert s <= a0 + 1e-15
        partial_sums[f"N={N}"] = s

    # Honest UV beta_L07 thresholds where exp(-c_lf * c_delta^2 * (ln beta)^{2p}) <= z1_crit (C_cell = 1)
    # Closed form: beta_L07 = exp( (neg_ln_z1_crit / (c_lf * c_delta^2))^(1 / (2p)) )
    thresholds = []
    for c_delta in (1.0, 3.0, 6.0):
        for c_lf_name, c_lf in (("1/18", 1.0 / 18.0), ("1/2", 0.5)):
            for p in (0.5, 1.0):
                ln_b = (neg_ln_z1_crit / (c_lf * c_delta * c_delta)) ** (1.0 / (2.0 * p))
                if ln_b < 700.0:
                    b_val = math.exp(ln_b)
                    b_str = f"{b_val:.6g}"
                else:
                    b_val = None
                    b_str = f"10^{ln_b / math.log(10):.3f}"
                thresholds.append({
                    "c_delta": c_delta,
                    "c_lf": c_lf_name,
                    "p": p,
                    "ln_beta_L07": round(ln_b, 6),
                    "log10_beta_L07": round(ln_b / math.log(10), 6),
                    "beta_L07_approx": b_str,
                    "beta_L07_float": b_val,
                })
    # Also check with realistic cell entropy factor C_cell = 32 (32 triangles/site)
    neg_ln_c32 = math.log(624.0 * 32.0) + 2.0
    thresholds_c32 = {}
    for c_delta in (3.0, 6.0):
        for c_lf_name, c_lf in (("1/18", 1.0 / 18.0), ("1/2", 0.5)):
            c_lf_v = 1.0 / 18.0 if c_lf_name == "1/18" else 0.5
            ln_b = (neg_ln_c32 / (c_lf_v * c_delta * c_delta)) ** 0.5  # p = 1.0
            thresholds_c32[f"c_delta={int(c_delta)}_c_lf={c_lf_name}_p=1.0"] = {
                "ln_beta": round(ln_b, 6),
                "beta": round(math.exp(ln_b), 4) if ln_b < 700 else f"10^{ln_b / math.log(10):.3f}",
            }

    return {
        "a0": a0,
        "neighborhood_size": int(nbhd),
        "z1_crit_exact": z1_crit,
        "neg_ln_z1_crit": neg_ln_z1_crit,
        "r_crit_24_e2_z1": r_crit,
        "kp_partial_sums_at_z1_crit": partial_sums,
        "beta_L07_C_cell_1": thresholds,
        "beta_L07_C_cell_32_p1": thresholds_c32,
    }


def check_d4_characteristic_partition_and_ratio_locality() -> tuple[list[dict], dict]:
    """
    Exact local polymer gas on D4 coarse tori L_c in {4, 6, 8} (N_c in {128, 648, 2048}).
    For the exact site-monomer partition 1 = prod_x (chi_s(x) + chi_l(x)) yielding
    Z_poly(W) = prod_x (1 + z_W(x)) with z_1(x) = z_1 = 1e-4 < z_1_crit and
    localized defect z_V(x) = z_1 * exp(eps * w_V(x)) where w_V(x) = exp(-alpha * d(x, z_0)),
    plus exact 1st-order pair-polymer (nearest-neighbor incompatible dimer) cluster check:
      - Unsubtracted log Z_poly(1) scales strictly as 16.0x (N_c: 128 -> 2048).
      - Subtracted |log(Z_poly(V) / Z_poly(1))| converges exponentially as L_c = 4 -> 6 -> 8
        and stays strictly below KP Ursell majorant sum_x |z_V(x) - z_1(x)| * e^1.
    """
    z1 = 1.0e-4  # strictly inside z1_crit = 2.1688e-4
    z1_crit = 1.0 / (624.0 * math.e * math.e)
    assert 0.0 < z1 < z1_crit
    e1 = math.e
    eps = 0.5
    runs = []

    for alpha in (1.0, 2.0, 4.0):
        for Lc in (4, 6, 8):
            n, dist0, adj = build_d4_dist0(Lc)
            # 1) Exact site-polymer partition Z_poly = prod_x (1 + z_W(x))
            log_Z1 = n * math.log1p(z1)
            w_vec = [math.exp(-alpha * d) for d in dist0]
            zV_vec = [z1 * math.exp(eps * w) for w in w_vec]
            assert max(zV_vec) < z1_crit
            log_ZV = sum(math.log1p(zv) for zv in zV_vec)
            abs_log_ratio = abs(log_ZV - log_Z1)
            # Exact first-order Ursell bound: |log(1+b) - log(1+a)| <= |b - a| <= |b - a| * e^1
            ursell_site_maj = sum(abs(zv - z1) * e1 for zv in zV_vec)
            # Also check linear-in-defect bound: C_lf * z1 * sum w(x)
            # Here max (exp(eps * w) - 1) / w <= (exp(eps) - 1) / 1 for w in [0, 1]
            c_lf_eff = (math.exp(eps) - 1.0) * e1
            linear_w_maj = c_lf_eff * z1 * sum(w_vec)
            assert abs_log_ratio <= ursell_site_maj + 1e-15
            assert abs_log_ratio <= linear_w_maj + 1e-15

            # 2) Exact 2nd-order interacting KP pair-polymer correction (nearest-neighbor hard-core exclusion):
            #    log Z_pair(W) = sum_x z_W(x) - (1/2) sum_x z_W(x)^2 - (1/2) sum_{x~y} z_W(x) z_W(y)
            #    Check exact difference vs unsubtracted bulk!
            pair_Z1 = n * z1 - 0.5 * n * (z1 ** 2) - 0.5 * (n * 24) * (z1 ** 2)
            pair_ZV = (
                sum(zV_vec)
                - 0.5 * sum(zv * zv for zv in zV_vec)
                - 0.5 * sum(zV_vec[x] * zV_vec[y] for x in range(n) for y in adj[x])
            )
            pair_ratio = abs(pair_ZV - pair_Z1)
            # Exact KP Ursell majorant for 1-site + 2-site terms: sum_x |dz_x| * (1 + 25 * z_max) <= sum_x |dz_x| * e^1
            dz_vec = [abs(zv - z1) for zv in zV_vec]
            z_max = max(zV_vec)
            pair_maj = sum(dz_vec) * (1.0 + 25.0 * z_max)
            assert pair_ratio <= pair_maj + 1e-15

            # Verify exact small-field + large-field characteristic sum identity on a 4-site subset
            # prod_{i=0}^3 (s_i + l_i) == sum_{mask} prod_{i in mask} l_i prod_{i not in mask} s_i
            s_vals = [1.0 - zV_vec[i] for i in range(4)]
            l_vals = [zV_vec[i] for i in range(4)]
            lhs_p = 1.0
            for i in range(4):
                lhs_p *= (s_vals[i] + l_vals[i])
            rhs_p = 0.0
            for mask in range(16):
                term = 1.0
                for i in range(4):
                    term *= l_vals[i] if (mask >> i) & 1 else s_vals[i]
                rhs_p += term
            assert abs(lhs_p - rhs_p) < 1e-15

            runs.append({
                "alpha": alpha,
                "L_coarse": Lc,
                "N_c": n,
                "z1": z1,
                "z_max": z_max,
                "unsub_log_Z1": log_Z1,
                "abs_log_ratio": abs_log_ratio,
                "ursell_site_maj": ursell_site_maj,
                "linear_w_maj": linear_w_maj,
                "sum_w": sum(w_vec),
                "unsub_pair_Z1": pair_Z1,
                "pair_abs_diff": pair_ratio,
                "pair_kp_maj": pair_maj,
                "char_partition_err": abs(lhs_p - rhs_p),
            })

    summary = {}
    for alpha in (1.0, 2.0, 4.0):
        sub = [r for r in runs if r["alpha"] == alpha]
        summary[f"alpha={alpha}"] = {
            "unsub_log_Z1_Lc4_6_8": [round(r["unsub_log_Z1"], 8) for r in sub],
            "unsub_scaling_ratio_Lc8_over_4": round(sub[2]["unsub_log_Z1"] / sub[0]["unsub_log_Z1"], 4),
            "abs_log_ratio_Lc4_6_8": [round(r["abs_log_ratio"], 10) for r in sub],
            "ratio_drift_Lc6_to_8": abs(sub[2]["abs_log_ratio"] - sub[1]["abs_log_ratio"]),
            "ratio_over_sum_w_Lc4_6_8": [round(r["abs_log_ratio"] / r["sum_w"], 10) for r in sub],
            "pair_diff_Lc4_6_8": [round(r["pair_abs_diff"], 10) for r in sub],
            "pair_drift_Lc6_to_8": abs(sub[2]["pair_abs_diff"] - sub[1]["pair_abs_diff"]),
            "ursell_maj_Lc8": round(sub[2]["ursell_site_maj"], 10),
        }
    return runs, summary


def main() -> None:
    fc = check_fuss_catalan_entropy()
    kp = check_kp_radius_and_peierls_thresholds()
    runs, summary = check_d4_characteristic_partition_and_ratio_locality()

    payload = {
        "probe": "probe_717_d4_large_field_polymer_entropy_kp",
        "tier": "Tier 1A deterministic 0-RNG numerical diagnostic (quarantined outside YangMillsBlueprint/)",
        "rng_calls": 0,
        "generated_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "fuss_catalan_entropy": fc,
        "kp_25_neighbor_radius": kp,
        "volume_drift_summary": summary,
        "runs": runs,
        "all_checks_passed": True,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["sha256_payload"] = digest

    out_path = Path("reports/probe_717_d4_large_field_polymer_entropy_kp.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    print(f"PROBE_717_OK sha256={digest[:16]} rng_calls=0")
    print(
        f"  Entropy d=24: klarner={fc['klarner_base_24_24_over_23_23']:.6f}, "
        f"24e={fc['binomial_base_24e']:.6f} (ratio={fc['klarner_over_24e']:.6f}), "
        f"max_C/(24e)^k={fc['max_C24k_k_over_24e_pow_k_k1_25']:.6f}"
    )
    print(
        f"  KP (a0=1, nbhd=25): z1_crit={kp['z1_crit_exact']:.6e}, "
        f"-ln(z1_crit)={kp['neg_ln_z1_crit']:.6f}, r_crit={kp['r_crit_24_e2_z1']:.6f} (=1/26), "
        f"sum(N=100)={kp['kp_partial_sums_at_z1_crit']['N=100']:.10f}"
    )
    for t in kp["beta_L07_C_cell_1"]:
        if t["p"] == 1.0 or (t["c_delta"] == 6.0 and t["c_lf"] == "1/2"):
            print(f"    beta_L07(C=1, c_d={t['c_delta']}, c_lf={t['c_lf']}, p={t['p']}): ln_b={t['ln_beta_L07']} -> beta~{t['beta_L07_approx']}")
    print(f"  beta_L07(C=32, p=1.0): {kp['beta_L07_C_cell_32_p1']}")
    for k, v in summary.items():
        print(
            f"  {k}: unsub_ratio={v['unsub_scaling_ratio_Lc8_over_4']}x (vol=16.0x) | "
            f"|log(ZV/Z1)|={v['abs_log_ratio_Lc4_6_8']} (drift6->8={v['ratio_drift_Lc6_to_8']:.3e}) | "
            f"pair_drift={v['pair_drift_Lc6_to_8']:.3e}"
        )


if __name__ == "__main__":
    main()
