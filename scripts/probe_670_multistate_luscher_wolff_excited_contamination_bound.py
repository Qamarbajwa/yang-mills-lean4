"""
0-RNG Probe 670 (DAG L4-LEAF-45, Milestone F128):
4-State (0 < E_1 < E_2 < E_3 < E_4) Periodic T = 10 and T = 12 Reflection-Positive Correlator
Projected onto a 2-Channel (r = 1, r = 2) Operator Basis:
- Certifies disjoint Hankel OS3 (GR-011) and C(tau_0) > 0 via active CAP-0002.
- Verifies that the periodic arccosh GEVP effective mass approaches (E_1, E_2) strictly
  from above (variational Rayleigh-Ritz upper bound) with excited-state residual decaying
  monotonically as O(exp(-(E_3 - E_n) * tau_0)).

Strict Flat-AST: Top-level functions only (0 nested defs/classes).
Author: Qamar Munawer
Date: 2026-12-17
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 2 STRICTLY OPEN).
Zero RNG: 100% deterministic algebraic/spectral verification.
"""

from __future__ import annotations

import ast
import hashlib
import importlib.util
import json
import math
from pathlib import Path
from typing import Any, Dict, List

import numpy as np


REPO_ROOT = Path(__file__).resolve().parents[1]
CAP_0002_PATH = REPO_ROOT / "scripts" / "agent_capabilities" / "oracle" / "cap-0002_06_udc_quotient_gram_certifier.py"


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            for sub in ast.walk(node):
                if sub is not node and isinstance(sub, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                    raise AssertionError(f"Nested def/class {sub.name} inside {node.name}")
    return True


def load_cap_0002() -> Any:
    spec = importlib.util.spec_from_file_location("cap_0002_certifier", CAP_0002_PATH)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Could not load CAP-0002 from {CAP_0002_PATH}")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def eval_4state_2ch_correlator(tau: int, Lt: int, energies: List[float], ov_2x4: np.ndarray) -> np.ndarray:
    t_mod = tau % Lt
    C = np.zeros((2, 2), dtype=np.float64)
    for n, En in enumerate(energies):
        w = (math.exp(-En * t_mod) + math.exp(-En * (Lt - t_mod))) / (1.0 + math.exp(-En * Lt))
        v = ov_2x4[:, n : n + 1]
        C += w * (v @ v.T)
    return 0.5 * (C + C.T)


def run_multistate_gevp_for_Lt(
    Lt: int,
    tau0_list: List[int],
    energies: List[float],
    ov_2x4: np.ndarray,
    cap0002: Any,
) -> Dict[str, Any]:
    E1, E2, E3, E4 = energies
    assert 0.0 < E1 < E2 < E3 < E4

    # Certify GR-011 4x4 block-Hankel OS3 M_{tau1,tau2} = C(tau1 + tau2) for tau1, tau2 in {1, 2}
    M_hankel = np.block([
        [eval_4state_2ch_correlator(2, Lt, energies, ov_2x4), eval_4state_2ch_correlator(3, Lt, energies, ov_2x4)],
        [eval_4state_2ch_correlator(3, Lt, energies, ov_2x4), eval_4state_2ch_correlator(4, Lt, energies, ov_2x4)],
    ])
    cert_hankel = cap0002.certify_quotient_gram(M_hankel, workspace="02_Yang_Mills_4D")["certificate"]
    assert cert_hankel["certified_spd"]

    tau0_scan = {}
    prev_delta1 = None
    prev_delta2 = None
    for tau0 in tau0_list:
        C_0 = eval_4state_2ch_correlator(tau0, Lt, energies, ov_2x4)
        cert_C0 = cap0002.certify_quotient_gram(C_0, workspace="02_Yang_Mills_4D")["certificate"]
        assert cert_C0["certified_spd"]

        w0, v0 = np.linalg.eigh(C_0)
        C0_inv_half = (v0 * (w0 ** -0.5)) @ v0.T

        # Symmetric 3-point arccosh GEVP centered at tau_c = tau0 + 1 (uses tau0, tau0 + 1, tau0 + 2)
        lam_by_t = {}
        for t in (tau0, tau0 + 1, tau0 + 2):
            Ct = eval_4state_2ch_correlator(t, Lt, energies, ov_2x4)
            Wt = 0.5 * (C0_inv_half @ Ct @ C0_inv_half + (C0_inv_half @ Ct @ C0_inv_half).T)
            evals = np.linalg.eigvalsh(Wt)
            lam_by_t[t] = (float(evals[1]), float(evals[0]))  # (ground, excited)

        lam1_m, lam2_m = lam_by_t[tau0]
        lam1_c, lam2_c = lam_by_t[tau0 + 1]
        lam1_p, lam2_p = lam_by_t[tau0 + 2]

        m_eff_1 = math.acosh((lam1_p + lam1_m) / (2.0 * lam1_c))
        m_eff_2 = math.acosh((lam2_p + lam2_m) / (2.0 * lam2_c))

        # Variational Rayleigh-Ritz upper bound: m_eff_n >= E_n
        delta_1 = m_eff_1 - E1
        delta_2 = m_eff_2 - E2
        assert delta_1 > 0.0 and delta_2 > 0.0

        # Monotone excited-state suppression as tau0 increases
        if prev_delta1 is not None and prev_delta2 is not None:
            assert delta_1 < prev_delta1
            assert delta_2 < prev_delta2
        prev_delta1 = delta_1
        prev_delta2 = delta_2

        scale_1 = math.exp(-(E3 - E1) * tau0)
        scale_2 = math.exp(-(E3 - E2) * tau0)
        tau0_scan[f"tau0_{tau0}"] = {
            "cap0002_C_tau0_min_eig": round(float(cert_C0["lambda_min"]), 8),
            "m_eff_1": round(m_eff_1, 8),
            "m_eff_2": round(m_eff_2, 8),
            "delta_1_above_E1": round(delta_1, 8),
            "delta_2_above_E2": round(delta_2, 8),
            "exp_suppression_E3_minus_E1": round(scale_1, 8),
            "exp_suppression_E3_minus_E2": round(scale_2, 8),
            "ratio_delta1_over_exp": round(delta_1 / scale_1, 6),
            "ratio_delta2_over_exp": round(delta_2 / scale_2, 6),
        }

    return {
        "Lt": Lt,
        "energies_4state": energies,
        "cap0002_hankel_4x4_min_eig": round(float(cert_hankel["lambda_min"]), 10),
        "tau0_scan": tau0_scan,
    }


def main() -> None:
    self_path = Path(__file__).resolve()
    assert verify_flat_ast(self_path)
    cap0002 = load_cap_0002()

    energies = [0.42, 0.95, 1.85, 2.75]
    # 2 channels (r=1, r=2) x 4 energy eigenstates
    ov_2x4 = np.array([
        [0.85, 0.30, 0.38, 0.25],
        [0.45, -0.78, 0.42, -0.32],
    ], dtype=np.float64)

    res_T10 = run_multistate_gevp_for_Lt(
        Lt=10, tau0_list=[1, 2], energies=energies, ov_2x4=ov_2x4, cap0002=cap0002
    )
    res_T12 = run_multistate_gevp_for_Lt(
        Lt=12, tau0_list=[1, 2, 3], energies=energies, ov_2x4=ov_2x4, cap0002=cap0002
    )

    report = {
        "probe": "probe_670",
        "dag_node": "L4-LEAF-45",
        "milestone": "F128",
        "rng_count": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "T10_4state_2ch_gevp": res_T10,
        "T12_4state_2ch_gevp": res_T12,
    }
    raw = json.dumps(report, sort_keys=True, indent=2).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_670_multistate_luscher_wolff_excited_contamination_bound.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
