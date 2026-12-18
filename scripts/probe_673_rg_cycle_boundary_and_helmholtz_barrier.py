#!/usr/bin/env python3
"""
Deterministic 0-RNG Probe 673 (DAG L4-LEAF-48 / Milestone F131):
1. Free transfer-matrix iteration T^k boundary damping (massless vs gapped SU(3)).
2. 2-loop RG doubling cycles (L_k -> 2 L_k) with 16-substep RK4 + exact closed-form
   integral cross-check across 4D U(1), Caswell-Banks-Zaks (SU(3), Nf=16 -> g_*^2=0.522893),
   and pure SU(3) (Nf=0) from g0^2 in {0.05, 0.01}.
3. Exact 4D Screened-Helmholtz barrier 4 / cosh(m*L0/2) vs harmonic Poisson = 1.0
   around the exact critical threshold m*L0 = 2*acosh(4) = 2*ln(4 + sqrt(15)).

Flat-AST Clean: Top-Level Functions Only, rng_count = 0.
"""

from __future__ import annotations

import ast
import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict, Optional

REPO_ROOT = Path(__file__).resolve().parents[1]


def verify_flat_ast(path: Path) -> bool:
    tree = ast.parse(path.read_text(encoding="utf-8"), filename=str(path))
    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            for sub in ast.walk(node):
                if sub is not node and isinstance(sub, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                    raise AssertionError(f"Nested def/class {sub.name} inside {node.name}")
    return True


def run_free_transfer_iteration_audit() -> Dict[str, Any]:
    cases = [
        ("massless_limit", 0.999),
        ("weak_gap_0p05", math.exp(-0.05)),
        ("gapped_su3_0p42", math.exp(-0.42)),
    ]
    out = {}
    for label, lam1 in cases:
        k_1pct = math.ceil(math.log(0.01) / math.log(lam1))
        out[label] = {
            "lambda_1": round(lam1, 8),
            "cycles_to_1pct": int(k_1pct),
            "residual_at_k": round(lam1**k_1pct, 8),
        }
    assert out["gapped_su3_0p42"]["cycles_to_1pct"] == 11
    assert out["weak_gap_0p05"]["cycles_to_1pct"] == 93
    assert out["massless_limit"]["cycles_to_1pct"] == 4603
    return out


def beta_coeffs_su_n(n_c: int, n_f: int) -> tuple[float, float]:
    if n_c == 1:
        return 0.0, 0.0
    c_a = float(n_c)
    c_f = float(n_c * n_c - 1) / (2.0 * n_c)
    four_pi_sq = (4.0 * math.pi) ** 2
    b0 = (11.0 * c_a - 2.0 * n_f) / (3.0 * four_pi_sq)
    b1 = ((34.0 / 3.0) * (c_a**2) - ((10.0 / 3.0) * c_a + 2.0 * c_f) * n_f) / (four_pi_sq**2)
    return b0, b1


def rg_rhs(g2: float, b0: float, b1: float) -> float:
    return 2.0 * (b0 * (g2**2) + b1 * (g2**3))


def rg_antideriv(x: float, b0: float, b1: float) -> float:
    return (-1.0 / (b0 * x)) + (b1 / (b0 * b0)) * math.log(abs((b0 + b1 * x) / x))


def exact_2loop_doublings(g0_sq: float, g1_sq: float, b0: float, b1: float) -> float:
    return (rg_antideriv(g1_sq, b0, b1) - rg_antideriv(g0_sq, b0, b1)) / (2.0 * math.log(2.0))


def rk4_doubling_step(g2: float, b0: float, b1: float, substeps: int = 16) -> float:
    dt = math.log(2.0) / float(substeps)
    cur = g2
    for _ in range(substeps):
        k1 = rg_rhs(cur, b0, b1)
        k2 = rg_rhs(cur + 0.5 * dt * k1, b0, b1)
        k3 = rg_rhs(cur + 0.5 * dt * k2, b0, b1)
        k4 = rg_rhs(cur + dt * k3, b0, b1)
        cur = cur + (dt / 6.0) * (k1 + 2.0 * k2 + 2.0 * k3 + k4)
    return cur


def run_2loop_rg_doubling(
    n_c: int,
    n_f: int,
    g0_sq: float,
    g_ir_sq: float = 1.0,
    max_cycles: int = 50000,
    fp_tol: float = 1e-6,
    substeps: int = 16,
) -> Dict[str, Any]:
    b0, b1 = beta_coeffs_su_n(n_c, n_f)
    exact_fp: Optional[float] = (-b0 / b1) if (b0 > 0.0 and b1 < 0.0) else None
    if b0 == 0.0 and b1 == 0.0:
        return {
            "n_c": n_c,
            "n_f": n_f,
            "g0_sq": g0_sq,
            "beta_0": 0.0,
            "beta_1": 0.0,
            "status": "STALLED_AT_FIXED_POINT",
            "rk4_cycles": 0,
            "exact_cycles": 0.0,
            "g_end_sq": g0_sq,
            "exact_fp": g0_sq,
        }
    g2 = g0_sq
    for cycle in range(1, max_cycles + 1):
        g2_next = rk4_doubling_step(g2, b0, b1, substeps=substeps)
        if g2_next >= g_ir_sq:
            return {
                "n_c": n_c,
                "n_f": n_f,
                "g0_sq": g0_sq,
                "beta_0": round(b0, 8),
                "beta_1": round(b1, 10),
                "status": "CROSSED_TO_IR",
                "rk4_cycles": cycle,
                "exact_cycles": round(exact_2loop_doublings(g0_sq, g_ir_sq, b0, b1), 6),
                "g_end_sq": round(g2_next, 8),
                "exact_fp": round(exact_fp, 8) if exact_fp is not None else None,
            }
        if exact_fp is not None and abs(exact_fp - g2_next) <= fp_tol:
            fp_target = (exact_fp - fp_tol) if g0_sq < exact_fp else (exact_fp + fp_tol)
            return {
                "n_c": n_c,
                "n_f": n_f,
                "g0_sq": g0_sq,
                "beta_0": round(b0, 8),
                "beta_1": round(b1, 10),
                "status": "CONVERGED_TO_BANKS_ZAKS_FP",
                "rk4_cycles": cycle,
                "exact_cycles": round(exact_2loop_doublings(g0_sq, fp_target, b0, b1), 6),
                "g_end_sq": round(g2_next, 8),
                "exact_fp": round(exact_fp, 8),
            }
        g2 = g2_next
    return {
        "n_c": n_c,
        "n_f": n_f,
        "g0_sq": g0_sq,
        "beta_0": round(b0, 8),
        "beta_1": round(b1, 10),
        "status": "HIT_MAX_CYCLES_UNCONVERGED",
        "rk4_cycles": max_cycles,
        "exact_cycles": None,
        "g_end_sq": round(g2, 8),
        "exact_fp": round(exact_fp, 8) if exact_fp is not None else None,
    }


def sweep_conformal_window(
    n_c: int = 3,
    nf_min: int = 8,
    nf_max: int = 16,
    g0_sq: float = 0.05,
    g_ir_sq: float = 1.0,
    fp_tol: float = 1e-6,
    max_cycles: int = 50000,
    substeps: int = 16,
) -> Dict[str, Any]:
    rows = {}
    for n_f in range(nf_min, nf_max + 1):
        b0, b1 = beta_coeffs_su_n(n_c, n_f)
        exact_fp: Optional[float] = (-b0 / b1) if (b0 > 0.0 and b1 < 0.0) else None
        alpha_fp: Optional[float] = (exact_fp / (4.0 * math.pi)) if exact_fp is not None else None
        cycles_to_ir: Optional[int] = None
        exact_to_ir: Optional[float] = None
        cycles_to_fp: Optional[int] = None
        exact_to_fp: Optional[float] = None
        status = "HIT_MAX_CYCLES"
        g2 = g0_sq
        for cycle in range(1, max_cycles + 1):
            g2_next = rk4_doubling_step(g2, b0, b1, substeps=substeps)
            if cycles_to_ir is None and g2_next >= g_ir_sq:
                cycles_to_ir = cycle
                exact_to_ir = round(exact_2loop_doublings(g0_sq, g_ir_sq, b0, b1), 6)
                if exact_fp is None:
                    status = "NO_BZ_FP_CROSSED_IR"
                    break
            if exact_fp is not None and abs(exact_fp - g2_next) <= fp_tol:
                cycles_to_fp = cycle
                fp_target = (exact_fp - fp_tol) if g0_sq < exact_fp else (exact_fp + fp_tol)
                exact_to_fp = round(exact_2loop_doublings(g0_sq, fp_target, b0, b1), 6)
                status = "FP_BELOW_1" if exact_fp < g_ir_sq else "CROSSED_1_THEN_FP"
                break
            g2 = g2_next
        rows[f"Nf_{n_f}"] = {
            "n_f": n_f,
            "beta_0": round(b0, 6),
            "beta_1": round(b1, 8),
            "exact_fp": round(exact_fp, 6) if exact_fp is not None else None,
            "alpha_fp": round(alpha_fp, 4) if alpha_fp is not None else None,
            "cycles_to_ir": cycles_to_ir,
            "exact_to_ir": exact_to_ir,
            "cycles_to_fp": cycles_to_fp,
            "exact_to_fp": exact_to_fp,
            "status": status,
        }
    return rows


def run_helmholtz_barrier_audit() -> Dict[str, Any]:
    thr = 2.0 * math.acosh(4.0)
    thr_exact_log = 2.0 * math.log(4.0 + math.sqrt(15.0))
    assert abs(thr - thr_exact_log) < 1e-14
    samples = {}
    for mL0 in [0.0, 2.0, 4.0, thr, 4.13, 6.0, 10.0]:
        val = 4.0 / math.cosh(mL0 / 2.0)
        samples[f"mL0_{mL0:.4f}"] = {
            "mL0": round(mL0, 8),
            "barrier_4_over_cosh": round(val, 8),
            "contracting_lt_1": bool(val < 1.0 - 1e-12),
        }
    assert abs(samples[f"mL0_{thr:.4f}"]["barrier_4_over_cosh"] - 1.0) < 1e-12
    assert samples["mL0_4.1300"]["contracting_lt_1"] is True
    assert samples["mL0_4.0000"]["contracting_lt_1"] is False
    return {
        "harmonic_poisson_u1_ceiling": 1.0,
        "exact_critical_mL0_2acosh4": round(thr, 10),
        "exact_exp_half_width": round(4.0 + math.sqrt(15.0), 10),
        "barrier_samples": samples,
    }


def main() -> None:
    self_path = Path(__file__).resolve()
    assert verify_flat_ast(self_path)
    rg_u1 = run_2loop_rg_doubling(1, 0, 0.05)
    rg_bz = run_2loop_rg_doubling(3, 16, 0.05)
    rg_su3_005 = run_2loop_rg_doubling(3, 0, 0.05)
    rg_su3_001 = run_2loop_rg_doubling(3, 0, 0.01)
    assert rg_u1["status"] == "STALLED_AT_FIXED_POINT"
    assert rg_bz["status"] == "CONVERGED_TO_BANKS_ZAKS_FP" and rg_bz["rk4_cycles"] == 16255
    assert rg_su3_005["rk4_cycles"] == 195
    assert rg_su3_001["rk4_cycles"] == 1023

    cbz_sweep = sweep_conformal_window(n_c=3, nf_min=8, nf_max=16, g0_sq=0.05)
    assert cbz_sweep["Nf_8"]["status"] == "NO_BZ_FP_CROSSED_IR" and cbz_sweep["Nf_8"]["cycles_to_ir"] == 382
    assert cbz_sweep["Nf_16"]["status"] == "FP_BELOW_1" and cbz_sweep["Nf_16"]["cycles_to_fp"] == 16255

    report: Dict[str, Any] = {
        "probe": "probe_673",
        "dag_node": "L4-LEAF-48",
        "milestone": "F131",
        "rng_count": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "free_transfer_iteration": run_free_transfer_iteration_audit(),
        "two_loop_rg_doubling_audit": {
            "u1_coulomb": rg_u1,
            "caswell_banks_zaks_nf16": rg_bz,
            "pure_su3_from_0p05": rg_su3_005,
            "pure_su3_from_0p01": rg_su3_001,
        },
        "conformal_window_nf8_to_16": cbz_sweep,
        "screened_helmholtz_barrier": run_helmholtz_barrier_audit(),
    }
    encoded = json.dumps(report, sort_keys=True, indent=2).encode("utf-8")
    report["sha256"] = hashlib.sha256(encoded).hexdigest()
    out_path = REPO_ROOT / "reports" / "probe_673_rg_cycle_boundary_and_helmholtz_barrier.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
