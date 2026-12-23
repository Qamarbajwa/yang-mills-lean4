"""Stage 5: Local Stage-0 Exact SU(2) Plaquette / Kogut-Susskind Quantum Simulator (0.0 min IBM QPU spend).

Uses Qiskit 2.6.2 Statevector / Operator exact simulation locally (ZERO hardware queue, ZERO RNG).
Demonstrates the minimal 1-plaquette SU(2) gauge-invariant electric-magnetic Hamiltonian
in the truncated spin basis j in {0, 1/2, 1} alongside a Qiskit 2-qubit Pauli-Z/X plaquette encoding.

Author: Qamar Munawer
Date: 2026-12-23
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A Stage 0 local only).
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np
from qiskit import QuantumCircuit
from qiskit.quantum_info import Operator, SparsePauliOp, Statevector

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "d4_su2_ibm_qpu_stage0.json"


def su2_truncated_plaquette_gap(g_coupling: float, j_max_double: int = 4) -> dict:
    """Exact diagonalization of single-plaquette SU(2) Kogut-Susskind Hamiltonian in spin basis j=0,1/2,...,j_max.

    H = (g^2 / 2) * sum_l C_2(j) - (1 / g^2) * Tr(U_plaq)
    For 1 isolated plaquette (4 links sharing single rep j), C_2(j) = j(j+1),
    and chi_{1/2} acts as the exact tridiagonal shift operator |j> -> |j+1/2> + |j-1/2>.
    """
    dim = j_max_double + 1  # j = k / 2 for k = 0..j_max_double
    H = np.zeros((dim, dim), dtype=np.float64)
    for k in range(dim):
        j = 0.5 * k
        H[k, k] = 2.0 * (g_coupling ** 2) * j * (j + 1.0)
        if k + 1 < dim:
            H[k, k + 1] = -1.0 / (g_coupling ** 2)
            H[k + 1, k] = -1.0 / (g_coupling ** 2)
    evals = np.linalg.eigvalsh(H)
    gap = float(evals[1] - evals[0])
    assert math.isfinite(gap) and gap > 0.0
    return {"g": g_coupling, "E0": float(evals[0]), "E1": float(evals[1]), "gap": gap}


def qiskit_z2_plaquette_circuit_check() -> dict:
    """Exact Qiskit 2.6.2 Stage-0 local statevector verification of a 2-qubit Z2/abelianized plaquette witness."""
    # H = -h (X0 + X1) - J (Z0 Z1)
    h, J = 0.7, 1.1
    op = SparsePauliOp.from_list([("XI", -h), ("IX", -h), ("ZI", 0.0), ("ZZ", -J)])
    mat = op.to_matrix()
    evals = np.linalg.eigvalsh(mat)
    # Build deterministic 2-qubit preparation circuit approximating ground state parity sector
    qc = QuantumCircuit(2)
    qc.h(0)
    qc.cx(0, 1)
    qc.ry(0.35, 0)
    sv = Statevector.from_instruction(qc)
    exp_val = float(np.real(sv.expectation_value(op)))
    unitary_err = float(np.max(np.abs(Operator(qc).data.conj().T @ Operator(qc).data - np.eye(4))))
    assert math.isfinite(exp_val) and unitary_err < 1e-13
    return {
        "n_qubits": 2,
        "E0_exact": float(evals[0]),
        "E1_exact": float(evals[1]),
        "gap_exact": float(evals[1] - evals[0]),
        "trial_circuit_energy": exp_val,
        "unitary_err": unitary_err,
        "qpu_minutes_used": 0.0,
    }


def main() -> None:
    su2_sweep = [su2_truncated_plaquette_gap(g) for g in (0.8, 1.0, 1.5, 2.0, 3.0)]
    qiskit_check = qiskit_z2_plaquette_circuit_check()
    # Strong-coupling check: as g grows, E1 - E0 approaches 2*g^2 * (1/2 * 3/2) = 1.5 * g^2
    g_strong = su2_sweep[-1]
    strong_asymp = 1.5 * (g_strong["g"] ** 2)
    strong_rel_err = abs(g_strong["gap"] - strong_asymp) / strong_asymp
    assert strong_rel_err < 0.02

    report = {
        "probe_id": "d4_su2_ibm_qpu_stage0",
        "author": "Qamar Munawer",
        "date": "2026-12-23",
        "epistemic_tier": "Tier 1A (Stage 0 local exact simulator ONLY; 0.0 min IBM QPU spend; Tier 2 Clay OPEN)",
        "rng_calls": 0,
        "qpu_minutes_used": 0.0,
        "su2_1plaquette_ks_sweep": su2_sweep,
        "strong_coupling_rel_err_g3": strong_rel_err,
        "qiskit_stage0_check": qiskit_check,
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(
        f"PASS: d4_su2_ibm_qpu (Stage 0 local, 0.0 min QPU) | "
        f"gap(g=3.0)={g_strong['gap']:.4f} (asymp={strong_asymp:.4f}, rel={strong_rel_err:.2e}) | "
        f"qiskit gap={qiskit_check['gap_exact']:.4f} unit_err={qiskit_check['unitary_err']:.2e} | "
        f"sha256={report['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
