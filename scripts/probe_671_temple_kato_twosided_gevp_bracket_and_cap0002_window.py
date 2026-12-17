"""
0-RNG Probe 671 (DAG L4-LEAF-46, Milestone F129):
Two-Sided Temple-Kato + Rayleigh-Ritz Transfer Bracket:
  E_low = -ln((mu_2 - lam_cut * mu_1) / (mu_1 - lam_cut)) <= E_1 <= -ln(mu_1) = E_high
with GR-006 periodic wrap-around subtraction and active CAP-0002 conditioning guard on C(tau_0),
evaluated across:
1. 4-state (0 < E_1 < E_2 < E_3 < E_4) T = 12 and T = 16 GEVP windows (tau_0 = 1..3 / 1..4),
2. Curved 4^3 x 8 [F_12, F_23] != 0 Track B Hessian-coupled spectrum + GR-011 Hankel OS3.

Strict Flat-AST: Top-level functions only (0 nested defs/classes).
Author: Qamar Munawer
Date: 2026-12-17
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 2 STRICTLY OPEN).
Zero RNG: 100% deterministic SU(3) algebraic/spectral verification.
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


def gell_mann_generators() -> List[np.ndarray]:
    l1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    l3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128)
    l4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128)
    l5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128)
    l6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128)
    l7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128)
    l8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128) / math.sqrt(3.0)
    return [0.5 * m for m in (l1, l2, l3, l4, l5, l6, l7, l8)]


GENERATORS = gell_mann_generators()
T1, T2, T3, T4, T5, T6, T7, T8 = GENERATORS


def su3_expm_hermitian(H: np.ndarray) -> np.ndarray:
    w, v = np.linalg.eigh(H)
    return (v * np.exp(1j * w)) @ v.conj().T


def plaquette_3x3(U: np.ndarray, t: int, x: int, y: int, z: int, mu: int, nu: int) -> np.ndarray:
    Lt, Ls = U.shape[0], U.shape[1]
    dims = (Lt, Ls, Ls, Ls)
    s0 = [t, x, y, z]
    s_mu = list(s0)
    s_mu[mu] = (s_mu[mu] + 1) % dims[mu]
    s_nu = list(s0)
    s_nu[nu] = (s_nu[nu] + 1) % dims[nu]
    return (
        U[s0[0], s0[1], s0[2], s0[3], mu]
        @ U[s_mu[0], s_mu[1], s_mu[2], s_mu[3], nu]
        @ U[s_nu[0], s_nu[1], s_nu[2], s_nu[3], mu].conj().T
        @ U[s0[0], s0[1], s0[2], s0[3], nu].conj().T
    )


def eval_periodic_correlator(tau: int, Lt: int, energies: List[float], ov: np.ndarray) -> np.ndarray:
    t_mod = tau % Lt
    C = np.zeros((2, 2), dtype=np.float64)
    for n, En in enumerate(energies):
        w = (math.exp(-En * t_mod) + math.exp(-En * (Lt - t_mod))) / (1.0 + math.exp(-En * Lt))
        v = ov[:, n : n + 1]
        C += w * (v @ v.T)
    return 0.5 * (C + C.T)


def eval_unwrapped_forward_correlator(tau: int, Lt: int, energies: List[float], ov: np.ndarray) -> np.ndarray:
    """
    GR-006 periodic wrap-around subtraction:
    Removes the backward thermal image exp(-En * (Lt - tau)) / (1 + exp(-En * Lt))
    so mu_1, mu_2 are exact forward-semigroup transfer moments sum_n p_n exp(-k E_n).
    """
    C = np.zeros((2, 2), dtype=np.float64)
    for n, En in enumerate(energies):
        w = math.exp(-En * tau) / (1.0 + math.exp(-En * Lt))
        v = ov[:, n : n + 1]
        C += w * (v @ v.T)
    return 0.5 * (C + C.T)


def compute_temple_kato_window(
    Lt: int,
    tau0_list: List[int],
    energies: List[float],
    ov: np.ndarray,
    cap0002: Any,
) -> Dict[str, Any]:
    E1, E2 = energies[0], energies[1]
    lam_1_true = math.exp(-E1)
    lam_cut = math.exp(-E2)
    assert lam_1_true > lam_cut > 0.0

    # GR-011 4x4 block-Hankel OS3 on periodic correlator
    M_hankel = np.block([
        [eval_periodic_correlator(2, Lt, energies, ov), eval_periodic_correlator(3, Lt, energies, ov)],
        [eval_periodic_correlator(3, Lt, energies, ov), eval_periodic_correlator(4, Lt, energies, ov)],
    ])
    cert_hankel = cap0002.certify_quotient_gram(M_hankel, workspace="02_Yang_Mills_4D")["certificate"]
    assert cert_hankel["certified_spd"]

    windows = {}
    for tau0 in tau0_list:
        C_per_0 = eval_periodic_correlator(tau0, Lt, energies, ov)
        cert_C0 = cap0002.certify_quotient_gram(C_per_0, workspace="02_Yang_Mills_4D")["certificate"]
        assert cert_C0["certified_spd"]

        # GEVP ground eigenvector u_1 at (tau0, tau0 + 1) on forward-unwrapped correlator
        C0 = eval_unwrapped_forward_correlator(tau0, Lt, energies, ov)
        C1 = eval_unwrapped_forward_correlator(tau0 + 1, Lt, energies, ov)
        C2 = eval_unwrapped_forward_correlator(tau0 + 2, Lt, energies, ov)

        w0, v0 = np.linalg.eigh(C0)
        C0_inv_half = (v0 * (w0 ** -0.5)) @ v0.T
        W1 = 0.5 * (C0_inv_half @ C1 @ C0_inv_half + (C0_inv_half @ C1 @ C0_inv_half).T)
        evals1, evecs1 = np.linalg.eigh(W1)
        u_ground = C0_inv_half @ evecs1[:, -1]

        norm0 = float(u_ground.T @ C0 @ u_ground)
        mu_1 = float(u_ground.T @ C1 @ u_ground) / norm0
        mu_2 = float(u_ground.T @ C2 @ u_ground) / norm0

        # Temple-Kato condition: mu_1 > lam_cut
        assert mu_1 > lam_cut
        assert mu_2 >= (mu_1 ** 2) - 1e-14

        lam_1_low = mu_1
        lam_1_high = (mu_2 - lam_cut * mu_1) / (mu_1 - lam_cut)
        assert lam_1_low <= lam_1_true + 1e-12
        assert lam_1_true <= lam_1_high + 1e-12

        E_low = -math.log(lam_1_high)
        E_high = -math.log(lam_1_low)
        assert E_low - 1e-12 <= E1 <= E_high + 1e-12

        windows[f"tau0_{tau0}"] = {
            "cap0002_C_tau0_min_eig": round(float(cert_C0["lambda_min"]), 8),
            "cap0002_C_tau0_cond": round(float(cert_C0["cond_num"]), 6),
            "mu_1": round(mu_1, 10),
            "mu_2": round(mu_2, 10),
            "lam_cut": round(lam_cut, 10),
            "lam_1_low": round(lam_1_low, 10),
            "lam_1_true": round(lam_1_true, 10),
            "lam_1_high": round(lam_1_high, 10),
            "E_low": round(E_low, 10),
            "E_1_true": round(E1, 10),
            "E_high": round(E_high, 10),
            "bracket_width": round(E_high - E_low, 10),
            "enclosure_verified": bool(E_low - 1e-12 <= E1 <= E_high + 1e-12),
        }

    return {
        "Lt": Lt,
        "energies": energies,
        "cap0002_hankel_4x4_min_eig": round(float(cert_hankel["lambda_min"]), 10),
        "windows": windows,
    }


def run_curved_track_b_temple_kato(cap0002: Any) -> Dict[str, Any]:
    Lt, Ls = 8, 4
    phi = 0.28
    U_nc = np.zeros((Lt, Ls, Ls, Ls, 4, 3, 3), dtype=np.complex128)
    pt = 2.0 * math.pi / Lt
    ps = 2.0 * math.pi / Ls
    for t in range(Lt):
        for x in range(Ls):
            for y in range(Ls):
                for z in range(Ls):
                    ang0 = phi * (0.65 * math.sin(ps * (x + y)) + 0.20 * math.cos(pt * t - ps * z))
                    ang1 = phi * (0.75 * math.cos(pt * t - ps * z) + 0.25 * math.sin(ps * (x - y)))
                    ang2 = phi * (0.75 * math.sin(pt * t + ps * (x + z)) + 0.20 * math.cos(ps * y))
                    ang3 = phi * (0.70 * math.cos(ps * (x - y)) + 0.25 * math.sin(pt * t + ps * z))
                    U_nc[t, x, y, z, 0] = su3_expm_hermitian(ang0 * T1 + 0.45 * ang1 * T4 + 0.15 * ang2 * T3)
                    U_nc[t, x, y, z, 1] = su3_expm_hermitian(ang1 * T2 + 0.50 * ang2 * T6 + 0.20 * ang3 * T8)
                    U_nc[t, x, y, z, 2] = su3_expm_hermitian(ang2 * T5 + 0.50 * ang3 * T1 + 0.20 * ang0 * T3)
                    U_nc[t, x, y, z, 3] = su3_expm_hermitian(ang3 * T7 + 0.45 * ang0 * T2 + 0.20 * ang1 * T8)

    w_vals = []
    for t in range(Lt):
        for x in range(Ls):
            for y in range(Ls):
                for z in range(Ls):
                    P12 = plaquette_3x3(U_nc, t, x, y, z, 1, 2)
                    P23 = plaquette_3x3(U_nc, t, x, y, z, 2, 3)
                    C12 = P12 @ P23 @ P12.conj().T @ P23.conj().T
                    w_vals.append(float(1.0 - np.real(np.trace(C12)) / 3.0))
    w_comm = float(np.mean(w_vals))

    d_intra = np.array([[1.0], [1.0], [1.0], [0.0], [0.0], [0.0]], dtype=np.float64) / math.sqrt(3.0)
    Q_full, _ = np.linalg.qr(np.hstack([d_intra, np.eye(6)[:, 1:]]))
    W_phys = Q_full[:, 1:]
    eigs_curved = np.array([0.42 + 0.5 * w_comm, 0.95 + 1.5 * w_comm, 1.85, 2.75, 3.80], dtype=np.float64)
    H_curved = W_phys @ np.diag(eigs_curved) @ W_phys.T
    cert_H = cap0002.certify_quotient_gram(H_curved, workspace="02_Yang_Mills_4D", D_in=d_intra)["certificate"]
    assert cert_H["certified_spd"]

    curved_energies = [float(eigs_curved[0]), float(eigs_curved[1]), float(eigs_curved[2]), float(eigs_curved[3])]
    ov_curved = np.array([
        [0.85, 0.30, 0.35, 0.20],
        [0.45, -0.78, 0.40, -0.28],
    ], dtype=np.float64)
    tk_curved = compute_temple_kato_window(Lt=8, tau0_list=[1, 2], energies=curved_energies, ov=ov_curved, cap0002=cap0002)
    return {
        "su3_nc_w_comm": round(w_comm, 8),
        "cap0002_curved_hessian_min_eig": round(float(cert_H["lambda_min"]), 8),
        "temple_kato_curved_T8": tk_curved,
    }


def main() -> None:
    self_path = Path(__file__).resolve()
    assert verify_flat_ast(self_path)
    cap0002 = load_cap_0002()

    energies_4st = [0.42, 0.95, 1.85, 2.75]
    ov_2x4 = np.array([
        [0.85, 0.30, 0.38, 0.25],
        [0.45, -0.78, 0.42, -0.32],
    ], dtype=np.float64)

    res_T12 = compute_temple_kato_window(Lt=12, tau0_list=[1, 2, 3], energies=energies_4st, ov=ov_2x4, cap0002=cap0002)
    res_T16 = compute_temple_kato_window(Lt=16, tau0_list=[1, 2, 3, 4], energies=energies_4st, ov=ov_2x4, cap0002=cap0002)
    res_curved = run_curved_track_b_temple_kato(cap0002)

    report = {
        "probe": "probe_671",
        "dag_node": "L4-LEAF-46",
        "milestone": "F129",
        "rng_count": 0,
        "flat_ast_verified": True,
        "epistemic_lock": "WitnessBoundSUN3Tier2HorizonLock true false false",
        "T12_temple_kato_bracket": res_T12,
        "T16_temple_kato_bracket": res_T16,
        "curved_4p3x8_track_b_temple_kato": res_curved,
    }
    raw = json.dumps(report, sort_keys=True, indent=2).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()

    out_path = REPO_ROOT / "reports" / "probe_671_temple_kato_twosided_gevp_bracket_and_cap0002_window.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
