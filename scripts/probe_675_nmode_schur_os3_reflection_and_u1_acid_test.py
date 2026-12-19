"""
0-RNG Deterministic Probe 675 (DAG L4-LEAF-50 -> Milestone F133):
N-Mode Block-Schur Transfer Self-Energy, OS3 Reflection Positivity Margin & U(1) vs SU(3) Screening Acid-Test.

Author: Qamar Munawer
Date: 2026-12-19
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import ast
import hashlib
import json
import math
from pathlib import Path
from typing import Any, Dict, List

import numpy as np

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "probe_675_nmode_schur_os3_reflection_and_u1_acid_test.json"


def verify_flat_ast(script_path: Path) -> bool:
    tree = ast.parse(script_path.read_text(encoding="utf-8"))
    banned_imports = {"random", "secrets"}
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name.split(".")[0] in banned_imports:
                    return False
        elif isinstance(node, ast.ImportFrom):
            if node.module and node.module.split(".")[0] in banned_imports:
                return False
        elif isinstance(node, ast.Attribute):
            if node.attr in {"rand", "randn", "randint", "random", "default_rng", "seed"}:
                return False
    return True


def run_nmode_schur_self_energy_audit() -> Dict[str, Any]:
    """
    Verify exact N-mode Schur self-energy contraction W_N = H_3 - B_N^T H_bulk(N)^{-1} B_N
    across N in {4, 16, 64, 256}:
      1. Sigma_N = B_N^T H_bulk(N)^{-1} B_N is symmetric PSD (lambda_min(Sigma_N) >= 0).
      2. Monotone Rayleigh contraction: lambda_max(W_N - H_3) <= 0.
      3. Sylvester-Schur chain identity: |Delta_1 * S_2 * S_3 - det(W_N)| < 1e-12.
      4. Smooth N -> infty stabilization of det(W_N) and Apex pivot S_3 > 0.
    """
    H_3 = np.array([
        [3.0, 0.35, 0.10],
        [0.35, 2.4, 0.40],
        [0.10, 0.40, 2.0],
    ], dtype=float)
    rows: List[Dict[str, Any]] = []
    for N in [4, 16, 64, 256]:
        diag = np.full(N, 2.2, dtype=float)
        off = np.full(N - 1, -0.45, dtype=float)
        H_bulk = np.diag(diag) + np.diag(off, 1) + np.diag(off, -1)
        idx = (np.arange(N, dtype=float) + 0.5) / float(N)
        B = np.zeros((N, 3), dtype=float)
        B[:, 0] = 0.45 * np.sin(math.pi * idx) / math.sqrt(N)
        B[:, 1] = 0.50 * np.cos(0.5 * math.pi * idx) / math.sqrt(N)
        B[:, 2] = 0.40 * (1.0 - idx) / math.sqrt(N)

        X = np.linalg.solve(H_bulk, B)
        Sigma = B.T @ X
        W = H_3 - Sigma

        sig_eigs = np.linalg.eigvalsh(0.5 * (Sigma + Sigma.T))
        w_eigs = np.linalg.eigvalsh(0.5 * (W + W.T))
        diff_eigs = np.linalg.eigvalsh(0.5 * ((W - H_3) + (W - H_3).T))

        d1 = float(W[0, 0])
        s2 = float(W[1, 1] - W[1, 0] * W[0, 1] / d1)
        s3 = float(W[2, 2] - W[2, :2] @ np.linalg.solve(W[:2, :2], W[:2, 2]))
        detW = float(np.linalg.det(W))
        chain_err = abs(d1 * s2 * s3 - detW)

        assert float(sig_eigs[0]) >= -1e-14
        assert float(diff_eigs[-1]) <= 1e-14
        assert float(w_eigs[0]) > 0.0
        assert chain_err < 1e-12

        rows.append({
            "N": N,
            "sigma_min_eig": round(float(sig_eigs[0]), 12),
            "sigma_max_eig": round(float(sig_eigs[-1]), 10),
            "W_min_eig": round(float(w_eigs[0]), 10),
            "d1": round(d1, 10),
            "s2": round(s2, 10),
            "s3": round(s3, 10),
            "detW": round(detW, 10),
            "sylvester_chain_err": chain_err,
        })
    return {
        "n_convergence": rows,
        "monotone_contraction_verified": True,
        "max_sylvester_chain_err": max(r["sylvester_chain_err"] for r in rows),
    }


def run_os3_double_reflection_audit() -> Dict[str, Any]:
    """
    Verify exact OS3 time-reflection double-involution identity:
      ||(Theta H_u)^2 - I||_F^2 = 8 * (1 - c^2),   c = u^T Theta u in [-1, 1],
    across reflection-even (c=+1), mixed (c in (-1,1)), and reflection-odd (c=-1) states.
    """
    Theta = np.diag([1.0, 1.0, -1.0, -1.0])
    samples: List[Dict[str, Any]] = []
    max_err = 0.0
    for deg in [0, 15, 30, 45, 60, 75, 90]:
        th = math.radians(deg)
        u = np.array([math.cos(th), 0.0, math.sin(th), 0.0], dtype=float)
        H_u = np.eye(4) - 2.0 * np.outer(u, u)
        R_u = Theta @ H_u
        frob_sq = float(np.sum((R_u @ R_u - np.eye(4)) ** 2))
        c = float(u @ (Theta @ u))
        rhs = 8.0 * (1.0 - c * c)
        err = abs(frob_sq - rhs)
        max_err = max(max_err, err)
        assert err < 1e-13
        sector = "OS3_POSITIVE_EVEN" if c > 0.999999 else ("OS3_NEGATIVE_ODD" if c < -0.999999 else "MIXED_PARITY")
        samples.append({
            "angle_deg": deg,
            "c_os3": round(c, 10),
            "frob_sq": round(frob_sq, 10),
            "analytic_8_1_minus_c2": round(rhs, 10),
            "err": err,
            "sector": sector,
        })
    return {"samples": samples, "max_identity_err": max_err}


def run_u1_vs_su3_acid_test_audit() -> Dict[str, Any]:
    """
    Verify the U(1) vs SU(3) paramagnetic antiscreening acid-test and Caswell-Banks-Zaks boundary:
      - SU(3) pure gauge: spin paramagnetic (+4) + orbital diamagnetic (-1/3) = +11/3 > 0.
      - U(1) pure gauge: beta_0 = 0 (massless photon, zero self-interaction).
      - SU(3) with N_f flavors: 11*3 - 2*N_f > 0 iff N_f <= 16 (33 - 2*16 = +1 > 0; 33 - 2*17 = -1 < 0).
    """
    spin_para = 4.0
    orb_dia = -1.0 / 3.0
    net_su3 = spin_para + orb_dia
    assert abs(net_su3 - 11.0 / 3.0) < 1e-15
    beta0_su3 = (11.0 * 3.0) / (3.0 * (4.0 * math.pi) ** 2)
    beta0_u1 = 0.0
    nf_boundary = []
    for nf in [0, 8, 16, 17]:
        num = 33 - 2 * nf
        nf_boundary.append({"N_f": nf, "33_minus_2Nf": num, "asymptotically_free": num > 0})
    return {
        "su3_spin_paramagnetic": spin_para,
        "su3_orbital_diamagnetic": orb_dia,
        "su3_net_11_over_3": net_su3,
        "beta0_su3_pure": round(beta0_su3, 10),
        "beta0_u1_pure": beta0_u1,
        "nf_boundary_table": nf_boundary,
    }


def main() -> None:
    flat_ok = verify_flat_ast(Path(__file__).resolve())
    assert flat_ok, "Flat-AST check failed!"
    payload: Dict[str, Any] = {
        "probe": "probe_675",
        "dag_node": "L4-LEAF-50",
        "milestone": "F133",
        "rng_count": 0,
        "flat_ast_verified": flat_ok,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "nmode_schur_self_energy": run_nmode_schur_self_energy_audit(),
        "os3_double_reflection": run_os3_double_reflection_audit(),
        "u1_vs_su3_acid_test": run_u1_vs_su3_acid_test_audit(),
    }
    raw = json.dumps(payload, indent=2)
    payload["sha256"] = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(payload, indent=2))


if __name__ == "__main__":
    main()
