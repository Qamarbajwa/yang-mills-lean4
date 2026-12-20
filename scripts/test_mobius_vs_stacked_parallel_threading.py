import hashlib
import json
import math
from pathlib import Path
import numpy as np


def quat_mul(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    """Exact integer Hamilton product for Hurwitz quaternions."""
    w1, x1, y1, z1 = a
    w2, x2, y2, z2 = b
    return (
        w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2,
        w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
        w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
        w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
    )


def canonical_proj_quat(q: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    """Canonical SO(3) key for integer quaternion q: remove GCD and fix leading sign."""
    g = math.gcd(math.gcd(abs(q[0]), abs(q[1])), math.gcd(abs(q[2]), abs(q[3])))
    q = (q[0] // g, q[1] // g, q[2] // g, q[3] // g)
    for c in q:
        if c != 0:
            return q if c > 0 else (-q[0], -q[1], -q[2], -q[3])
    return q


def quat_to_so3(q: tuple[float, float, float, float]) -> np.ndarray:
    w, x, y, z = q
    n2 = w * w + x * x + y * y + z * z
    return np.array([
        [w * w + x * x - y * y - z * z, 2.0 * (x * y - w * z), 2.0 * (x * z + w * y)],
        [2.0 * (x * y + w * z), w * w - x * x + y * y - z * z, 2.0 * (y * z - w * x)],
        [2.0 * (x * z - w * y), 2.0 * (y * z + w * x), w * w - x * x - y * y + z * z],
    ], dtype=np.float64) / n2


def quat_mul_float(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    w1, x1, y1, z1 = a
    w2, x2, y2, z2 = b
    return np.array([
        w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2,
        w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
        w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
        w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
    ], dtype=np.float64)


def quantize_key(arr: np.ndarray, scale: float = 1e7, projective: bool = False) -> tuple[int, ...]:
    v = arr.copy()
    if projective:
        for c in v:
            if abs(c) > 1e-9:
                if c < 0:
                    v = -v
                break
    return tuple(int(round(float(c) * scale)) for c in v)


def run_mobius_model(max_depth: int) -> dict:
    """Model 1: 4D Mobius / Z_2 half-twist strip (period 2, capped at 2 threads)."""
    u_mob = np.array([
        [0.0, 1.0, 0.0, 0.0],
        [1.0, 0.0, 0.0, 0.0],
        [0.0, 0.0, -1.0, 0.0],
        [0.0, 0.0, 0.0, 1.0],
    ], dtype=np.float64)
    state = np.array([1.0, 0.0, 1.0, 0.0], dtype=np.float64)
    seen = {quantize_key(state)}
    counts = [len(seen)]
    return_err_2 = float(np.linalg.norm((u_mob @ u_mob) @ state - state))
    for _ in range(1, max_depth + 1):
        state = u_mob @ state
        seen.add(quantize_key(state))
        counts.append(len(seen))
    return {
        "counts_by_depth": counts,
        "period_2_return_err": return_err_2,
        "saturates_at": max(counts),
    }


def run_stacked_parallel_euclidean_model(max_depth: int, n_quantum_cycles: int = 24) -> dict:
    """Model 2: Staggered parallel flat Euclidean sheets (K = 0, Z-screw dislocation)."""
    j_sheet = np.array([
        [1.0, 0.0],
        [0.0, 1.0],
        [0.0, 0.0],
        [0.0, 0.0],
    ], dtype=np.float64)
    flat_metric_err = float(np.linalg.norm(j_sheet.T @ j_sheet - np.eye(2)))

    seen_sheets = {0}
    counts = [1]
    sheet = 0
    returned_to_zero = False
    for _ in range(1, max_depth + 1):
        sheet += 1
        if sheet == 0:
            returned_to_zero = True
        seen_sheets.add(sheet)
        counts.append(len(seen_sheets))

    n_sheets = 65
    center = n_sheets // 2
    psi = np.zeros((n_sheets, 2), dtype=np.complex128)
    psi[center, 0] = 1.0 / math.sqrt(2.0)
    psi[center, 1] = 1.0j / math.sqrt(2.0)

    c45 = 1.0 / math.sqrt(2.0)
    coin = np.array([[c45, c45], [c45, -c45]], dtype=np.complex128)
    quantum_trace = []
    max_unitarity_err = 0.0

    for step in range(1, n_quantum_cycles + 1):
        psi = psi @ coin.T
        psi_next = np.zeros_like(psi)
        psi_next[1:, 0] = psi[:-1, 0]
        psi_next[:-1, 1] = psi[1:, 1]
        psi = psi_next

        probs = np.sum(np.abs(psi) ** 2, axis=1)
        total_p = float(np.sum(probs))
        max_unitarity_err = max(max_unitarity_err, abs(total_p - 1.0))
        eff_sheets = float(1.0 / np.sum(probs ** 2))
        nonzero = probs[probs > 1e-15]
        entropy = float(-np.sum(nonzero * np.log(nonzero)))
        if step in (1, 2, 4, 8, 16, 24):
            quantum_trace.append({
                "cycle": step,
                "active_parallel_sheets_ipr": eff_sheets,
                "thread_entropy_nats": entropy,
                "sheet_0_prob": float(probs[center]),
            })

    return {
        "flat_metric_err": flat_metric_err,
        "classical_counts_by_depth": counts,
        "ever_returns_to_sheet_0": returned_to_zero,
        "quantum_max_unitarity_err": max_unitarity_err,
        "quantum_parallel_spread": quantum_trace,
    }


def run_600cell_crystal_model(max_depth: int) -> dict:
    """Model 3: Finite 600-cell crystal subgroup 2I (SU(2) order 120, SO(3) order 60)."""
    phi = 0.5 * (1.0 + math.sqrt(5.0))
    g1 = np.array([0.5 * phi, 0.5, 0.5 / phi, 0.0], dtype=np.float64)
    g1_inv = np.array([0.5 * phi, -0.5, -0.5 / phi, 0.0], dtype=np.float64)
    g2 = np.array([0.5 * phi, 0.0, 0.5, 0.5 / phi], dtype=np.float64)
    g2_inv = np.array([0.5 * phi, 0.0, -0.5, -0.5 / phi], dtype=np.float64)
    gens = [g1, g1_inv, g2, g2_inv]

    su2_seen = {quantize_key(np.array([1.0, 0.0, 0.0, 0.0])): np.array([1.0, 0.0, 0.0, 0.0])}
    so3_seen = {quantize_key(np.array([1.0, 0.0, 0.0, 0.0]), projective=True)}
    frontier = [np.array([1.0, 0.0, 0.0, 0.0])]

    su2_counts = [1]
    so3_counts = [1]

    run_depth = max(max_depth, 10)
    for d in range(1, run_depth + 1):
        next_frontier = []
        for q in frontier:
            for g in gens:
                q_new = quat_mul_float(q, g)
                k_su2 = quantize_key(q_new)
                if k_su2 not in su2_seen:
                    su2_seen[k_su2] = q_new
                    next_frontier.append(q_new)
                so3_seen.add(quantize_key(q_new, projective=True))
        frontier = next_frontier
        if d <= max_depth:
            su2_counts.append(len(su2_seen))
            so3_counts.append(len(so3_seen))

    return {
        "su2_counts_by_depth": su2_counts,
        "so3_counts_by_depth": so3_counts,
        "saturated_su2_order": len(su2_seen),
        "saturated_so3_order": len(so3_seen),
    }


def run_free_345_threading_model(max_depth: int) -> dict:
    """Model 4: Self-threading non-abelian LPS 3-4-5 Hurwitz generators (1 +/- 2i, 1 +/- 2j).
    Provably generates free group F_2 in SO(3): 2 * 3^n - 1 distinct threads, zero collisions."""
    gens = [
        ("X+", (1, 2, 0, 0)),
        ("X-", (1, -2, 0, 0)),
        ("Y+", (1, 0, 2, 0)),
        ("Y-", (1, 0, -2, 0)),
    ]
    inverses = {"X+": "X-", "X-": "X+", "Y+": "Y-", "Y-": "Y+"}

    rx = quat_to_so3((1.0, 2.0, 0.0, 0.0))
    ry = quat_to_so3((1.0, 0.0, 2.0, 0.0))
    so3_ortho_err = float(np.linalg.norm(rx.T @ rx - np.eye(3)) + np.linalg.norm(ry.T @ ry - np.eye(3)))

    seen_exact = {canonical_proj_quat((1, 0, 0, 0))}
    frontier = [("", (1, 0, 0, 0))]
    counts = [1]
    exact_expected = [1]
    collisions = 0
    divisible_by_5_leaks = 0

    for d in range(1, max_depth + 1):
        next_frontier = []
        for last_name, q in frontier:
            for g_name, g_q in gens:
                if last_name and inverses[last_name] == g_name:
                    continue
                q_new = quat_mul(q, g_q)
                if all(c % 5 == 0 for c in q_new):
                    divisible_by_5_leaks += 1
                key = canonical_proj_quat(q_new)
                if key in seen_exact:
                    collisions += 1
                else:
                    seen_exact.add(key)
                next_frontier.append((g_name, q_new))
        frontier = next_frontier
        counts.append(len(seen_exact))
        exact_expected.append(2 * (3 ** d) - 1)

    return {
        "so3_345_ortho_err": so3_ortho_err,
        "counts_by_depth": counts,
        "exact_free_f2_formula": exact_expected,
        "collisions": collisions,
        "divisible_by_5_leaks": divisible_by_5_leaks,
    }


def run_suite() -> dict:
    max_depth = 6
    m1 = run_mobius_model(max_depth)
    m2 = run_stacked_parallel_euclidean_model(max_depth)
    m3 = run_600cell_crystal_model(max_depth)
    m4 = run_free_345_threading_model(max_depth)

    all_pass = (
        m1["period_2_return_err"] < 1e-15
        and m1["saturates_at"] == 2
        and m2["flat_metric_err"] < 1e-15
        and (not m2["ever_returns_to_sheet_0"])
        and m2["quantum_max_unitarity_err"] < 1e-13
        and m2["quantum_parallel_spread"][-1]["active_parallel_sheets_ipr"] > 10.0
        and m3["saturated_su2_order"] == 120
        and m3["saturated_so3_order"] == 60
        and m4["so3_345_ortho_err"] < 1e-15
        and m4["collisions"] == 0
        and m4["divisible_by_5_leaks"] == 0
        and m4["counts_by_depth"] == m4["exact_free_f2_formula"]
    )

    return {
        "tier": "Tier 1A (verified-finite threading complexity; Tier 2 continuum lock untouched)",
        "max_depth": max_depth,
        "all_pass": all_pass,
        "model_1_mobius_z2": m1,
        "model_2_stacked_parallel_euclidean": m2,
        "model_3_600cell_2i_crystal": m3,
        "model_4_free_345_nonabelian_braid": m4,
    }


if __name__ == "__main__":
    report = run_suite()
    payload = json.dumps(report, indent=2, sort_keys=True)
    digest = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    out_obj = dict(report)
    out_obj["sha256"] = digest
    out_path = Path("reports/test_mobius_vs_stacked_parallel_threading.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(out_obj, indent=2, sort_keys=True), encoding="utf-8")

    c1 = report["model_1_mobius_z2"]["counts_by_depth"]
    c2 = report["model_2_stacked_parallel_euclidean"]["classical_counts_by_depth"]
    c3_so3 = report["model_3_600cell_2i_crystal"]["so3_counts_by_depth"]
    c3_su2 = report["model_3_600cell_2i_crystal"]["su2_counts_by_depth"]
    c4 = report["model_4_free_345_nonabelian_braid"]["counts_by_depth"]

    print(f"{'Depth n':>7} | {'Mobius (Z2)':>11} | {'Stacked Flat (Z)':>16} | {'600-Cell (SO3/SU2)':>18} | {'Free 3-4-5 Braid (F2)':>21}")
    print("-" * 86)
    for d in range(report["max_depth"] + 1):
        print(f"{d:>7} | {c1[d]:>11} | {c2[d]:>16} | {f'{c3_so3[d]}/{c3_su2[d]}':>18} | {c4[d]:>21}")

    print("-" * 86)
    print(f"Mobius period-2 return err = {report['model_1_mobius_z2']['period_2_return_err']:.2e} (capped at 2)")
    print(f"Stacked Euclidean flat err = {report['model_2_stacked_parallel_euclidean']['flat_metric_err']:.2e} | quantum unitarity err = {report['model_2_stacked_parallel_euclidean']['quantum_max_unitarity_err']:.2e}")
    print("Quantum staggered-sheet spread:")
    for row in report["model_2_stacked_parallel_euclidean"]["quantum_parallel_spread"]:
        print(f"  cycle {row['cycle']:>2} | active_sheets (1/IPR) = {row['active_parallel_sheets_ipr']:6.3f} | entropy = {row['thread_entropy_nats']:.4f} nats | sheet_0 = {row['sheet_0_prob']:.4f}")
    print(f"600-cell final saturation  = {report['model_3_600cell_2i_crystal']['saturated_so3_order']} (SO3) / {report['model_3_600cell_2i_crystal']['saturated_su2_order']} (SU2)")
    print(f"Free 3-4-5 F2 collisions   = {report['model_4_free_345_nonabelian_braid']['collisions']} | mod-5 leaks = {report['model_4_free_345_nonabelian_braid']['divisible_by_5_leaks']}")
    print(f"SHA-256: {digest}")
    assert report["all_pass"], "FAIL: MOBIUS_VS_STACKED_PARALLEL_THREADING"
    print("PASS: MOBIUS_VS_STACKED_PARALLEL_THREADING")
