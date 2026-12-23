"""Stage 5: SU(2) Plaquette / Kogut-Susskind Quantum Simulator & IBM Quantum Runner.

CLI modes:
  --stage0-local        Local exact diag + same-g Qiskit + decomposed LieTrotter + 24-pt KAK sweep
                        & simulated depolarizing mirror-mitigation check (0.0 s QPU).
  --dry-run             Transpile all 48 Stage-1 PUBs (24 physics + 24 barrier-locked mirror circuits)
                        for the least-busy operational IBM Heron backend (0.0 s QPU).
  --submit-stage1       Submit the 48-PUB SamplerV2 batch capped by --max-qpu-sec (default 180s),
                        extract raw & mirror-mitigated Fourier mass gap, and save SHA-256 JSON.
  --fetch-job <JOB_ID>  Download and analyze an already-submitted Stage-1 job.

Credential guard:
  Never hardcode, log, print, or SHA-256 hash QISKIT_IBM_TOKEN or QISKIT_IBM_INSTANCE.

Author: Qamar Munawer
Date: 2026-12-23
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A local / Stage 1 finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from qiskit import QuantumCircuit, transpile
from qiskit.circuit.library import PauliEvolutionGate, UnitaryGate
from qiskit.quantum_info import Operator, SparsePauliOp, Statevector
from qiskit.synthesis import LieTrotter
from scipy.linalg import expm

REPORTS_DIR = Path(__file__).resolve().parents[1] / "reports"
REPORT_STAGE0 = REPORTS_DIR / "d4_su2_ibm_qpu_stage0.json"
REPORT_DRYRUN = REPORTS_DIR / "d4_su2_ibm_qpu_dryrun.json"
REPORT_STAGE1 = REPORTS_DIR / "d4_su2_ibm_qpu_stage1_result.json"
REPORT_STAGE2 = REPORTS_DIR / "d4_su2_ibm_qpu_stage2_crossover.json"


def su2_plaquette_matrix(g_coupling: float, j_max_double: int = 3) -> np.ndarray:
    """Single-plaquette SU(2) Kogut-Susskind Hamiltonian in spin basis j = 0, 1/2, ..., j_max_double/2.

    H(g) = 2 g^2 diag(j(j+1)) - (1/g^2) * tridiag_offdiag(1)
    With j_max_double = 3, dim = 4 (exact 2-qubit KAK-optimal encoding!).
    With j_max_double = 4, dim = 5 (j up to 2).
    """
    if not (math.isfinite(g_coupling) and g_coupling > 0.0):
        raise ValueError(f"g_coupling must be positive and finite, got {g_coupling}")
    dim = j_max_double + 1
    H = np.zeros((dim, dim), dtype=np.float64)
    for k in range(dim):
        j = 0.5 * k
        H[k, k] = 2.0 * (g_coupling ** 2) * j * (j + 1.0)
        if k + 1 < dim:
            H[k, k + 1] = -1.0 / (g_coupling ** 2)
            H[k + 1, k] = -1.0 / (g_coupling ** 2)
    return H


def su2_truncated_plaquette_gap(g_coupling: float, j_max_double: int = 4) -> Dict[str, float]:
    H = su2_plaquette_matrix(g_coupling, j_max_double=j_max_double)
    evals = np.linalg.eigvalsh(H)
    gap = float(evals[1] - evals[0])
    assert math.isfinite(gap) and gap > 0.0
    return {"g": g_coupling, "E0": float(evals[0]), "E1": float(evals[1]), "gap": gap}


def qiskit_same_g_su2_check(g_coupling: float, dt: float = 0.05, trotter_reps: int = 4) -> Dict[str, Any]:
    """Exact same-g comparison: numpy H_su2(g) (dim=4) vs Qiskit SparsePauliOp + DECOMPOSED LieTrotter."""
    H = su2_plaquette_matrix(g_coupling, j_max_double=3)
    gap_exact = float(np.diff(np.linalg.eigvalsh(H))[0])

    pauli_op = SparsePauliOp.from_operator(Operator(H))
    gap_qiskit = float(np.diff(np.linalg.eigvalsh(pauli_op.to_matrix()))[0])
    gap_abs_err = abs(gap_exact - gap_qiskit)
    assert gap_abs_err < 1e-12, f"Same-g SU(2) mismatch at g={g_coupling}: {gap_exact} vs {gap_qiskit}"

    evo_gate = PauliEvolutionGate(pauli_op, time=dt, synthesis=LieTrotter(reps=trotter_reps))
    qc = QuantumCircuit(2)
    qc.append(evo_gate, [0, 1])
    qc_dec = qc.decompose()  # mandatory: without .decompose(), Operator() returns exact expm!
    u_trotter = Operator(qc_dec).data
    u_exact = expm(-1j * H * dt)
    overlap = np.trace(u_exact.conj().T @ u_trotter)
    phase = overlap / max(abs(overlap), 1e-15)
    trotter_op_err = float(np.linalg.norm(u_trotter - phase * u_exact))
    unitary_err = float(np.max(np.abs(u_trotter.conj().T @ u_trotter - np.eye(4))))
    assert math.isfinite(trotter_op_err) and unitary_err < 1e-12 and trotter_op_err < 0.05

    return {
        "g": g_coupling,
        "dim": 4,
        "basis": "SU(2) spin j in {0, 1/2, 1, 3/2}",
        "dt": dt,
        "trotter_reps": trotter_reps,
        "n_pauli_terms": len(pauli_op),
        "decomposed_ops": {k: int(v) for k, v in qc_dec.count_ops().items()},
        "gap_exact_np": gap_exact,
        "gap_qiskit_op": gap_qiskit,
        "gap_abs_err": gap_abs_err,
        "trotter_vs_expm_frob_err": trotter_op_err,
        "unitary_err": unitary_err,
    }


def qiskit_z2_toy_separate_hamiltonian_check() -> Dict[str, Any]:
    """Separate 2-qubit Z2/Ising plaquette toy model (H = -0.7(X0+X1) - 1.1 Z0Z1)."""
    h, J = 0.7, 1.1
    op = SparsePauliOp.from_list([("XI", -h), ("IX", -h), ("ZZ", -J)])
    evals = np.linalg.eigvalsh(op.to_matrix())
    qc = QuantumCircuit(2)
    qc.h(0)
    qc.cx(0, 1)
    qc.ry(0.35, 0)
    exp_val = float(np.real(Statevector.from_instruction(qc).expectation_value(op)))
    unitary_err = float(np.max(np.abs(Operator(qc).data.conj().T @ Operator(qc).data - np.eye(4))))
    assert math.isfinite(exp_val) and unitary_err < 1e-13
    return {
        "model": "Z2 toy Ising H=-0.7(X0+X1)-1.1 Z0Z1 (distinct from SU(2) g-sweep)",
        "n_qubits": 2,
        "gap_exact": float(evals[1] - evals[0]),
        "trial_circuit_energy": exp_val,
        "unitary_err": unitary_err,
    }


def build_stage1_sweep_circuits(
    g_coupling: float,
    n_points: int = 24,
    t_max: float = 11.5,
) -> Tuple[np.ndarray, List[QuantumCircuit], List[QuantumCircuit], np.ndarray, float]:
    """Build Cartan/KAK-optimal exact U(t_k) physics circuits and barrier-locked U(t_k) U(t_k)^dagger
    mirror calibration circuits (Rahman-Lewis style self-mitigation).
    """
    H = su2_plaquette_matrix(g_coupling, j_max_double=3)
    evals = np.linalg.eigvalsh(H)
    exact_gap = float(evals[1] - evals[0])
    t_grid = np.linspace(0.0, float(t_max), int(n_points))

    phys_circs: List[QuantumCircuit] = []
    mirr_circs: List[QuantumCircuit] = []
    p_ideal = np.zeros(len(t_grid), dtype=np.float64)

    for k, t_val in enumerate(t_grid):
        u_t = expm(-1j * H * float(t_val))
        p_ideal[k] = float(np.abs(u_t[0, 0]) ** 2)

        qcp = QuantumCircuit(2, name=f"su2_phys_{k:02d}")
        qcp.append(UnitaryGate(u_t, label=f"U({t_val:.2f})"), [0, 1])
        qcp.measure_all()
        phys_circs.append(qcp)

        # Barrier prevents optimization_level=3 from canceling U U^dagger -> I
        # so the mirror circuit ACTUALLY executes 2x the CZ gates and measures real noise!
        qcm = QuantumCircuit(2, name=f"su2_mirr_{k:02d}")
        qcm.append(UnitaryGate(u_t, label=f"U({t_val:.2f})"), [0, 1])
        qcm.barrier()
        qcm.append(UnitaryGate(u_t.conj().T, label=f"Udag({t_val:.2f})"), [0, 1])
        qcm.measure_all()
        mirr_circs.append(qcm)

    return t_grid, phys_circs, mirr_circs, p_ideal, exact_gap


def apply_mirror_mitigation(p_raw: np.ndarray, m_raw: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
    """Invert 2-qubit depolarizing noise (d=4) using paired barrier-locked U·U^dagger mirror survival.

    P_raw = F * P_ideal + (1 - F) / 4
    M_raw = F^2 + (1 - F^2) / 4   ==>   F = sqrt(max(0, (4*M_raw - 1)/3))
    """
    f_sq = np.clip((4.0 * m_raw - 1.0) / 3.0, 0.0, 1.0)
    fidelity = np.sqrt(f_sq)
    safe_f = np.maximum(fidelity, 0.10)
    p_mit = np.clip((p_raw - 0.25) / safe_f + 0.25, 0.0, 1.0)
    return p_mit, fidelity


def extract_fourier_gap(
    t_grid: np.ndarray,
    signal: np.ndarray,
    f_min: float = 0.5,
    f_max: float = 10.0,
    n_fft: int = 4096,
) -> float:
    """Hann-windowed zero-padded FFT extracting dominant angular frequency omega = E1 - E0."""
    dt = float(t_grid[1] - t_grid[0])
    y = (signal - np.mean(signal)) * np.hanning(len(signal))
    spec = np.abs(np.fft.rfft(y, n=n_fft))
    omega = 2.0 * np.pi * np.fft.rfftfreq(n_fft, d=dt)
    mask = (omega >= f_min) & (omega <= f_max)
    idx = int(np.argmax(spec[mask]))
    return float(omega[mask][idx])


def _load_ibm_service() -> Tuple[Any, str]:
    """Load QiskitRuntimeService strictly from env or ~/.qiskit/qiskit-ibm.json. Never logs secrets."""
    from qiskit_ibm_runtime import QiskitRuntimeService

    token = os.environ.get("QISKIT_IBM_TOKEN")
    instance = os.environ.get("QISKIT_IBM_INSTANCE")
    if token:
        kwargs: Dict[str, Any] = {"channel": "ibm_quantum_platform", "token": token}
        if instance:
            kwargs["instance"] = instance
        return QiskitRuntimeService(**kwargs), "env:QISKIT_IBM_TOKEN"

    saved_path = Path.home() / ".qiskit" / "qiskit-ibm.json"
    if saved_path.exists():
        try:
            return QiskitRuntimeService(), "file:~/.qiskit/qiskit-ibm.json"
        except Exception as exc:
            raise RuntimeError(
                f"Saved ~/.qiskit/qiskit-ibm.json could not load an account ({type(exc).__name__})."
            ) from None

    raise RuntimeError("No IBM Quantum credentials found in env or ~/.qiskit/qiskit-ibm.json.")


def _pick_backend(svc: Any, preferred: Optional[str] = None) -> Any:
    if preferred:
        return svc.backend(preferred)
    return svc.least_busy(operational=True, simulator=False, min_num_qubits=2)


def _save_signed_json(path: Path, data: Dict[str, Any]) -> Dict[str, Any]:
    raw = json.dumps(data, sort_keys=True).encode("utf-8")
    data["sha256"] = hashlib.sha256(raw).hexdigest()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2), encoding="utf-8")
    return data


def run_stage0_local(g_sweep_target: float = 1.0, dt: float = 0.05, n_points: int = 24, t_max: float = 11.5) -> None:
    su2_sweep_dim5 = [su2_truncated_plaquette_gap(g, j_max_double=4) for g in (0.8, 1.0, 1.5, 2.0, 3.0)]
    same_g_checks = [qiskit_same_g_su2_check(g, dt=dt, trotter_reps=4) for g in (0.8, 1.0, 1.5, 2.0, 3.0)]
    z2_toy = qiskit_z2_toy_separate_hamiltonian_check()

    g_strong = su2_sweep_dim5[-1]
    strong_asymp = 1.5 * (g_strong["g"] ** 2)
    strong_rel_err = abs(g_strong["gap"] - strong_asymp) / strong_asymp
    assert strong_rel_err < 0.02

    # Verify full 24-pt KAK survival sweep + exact depolarizing mirror mitigation recovery
    t_grid, _, _, p_ideal, exact_gap = build_stage1_sweep_circuits(g_sweep_target, n_points=n_points, t_max=t_max)
    gap_fft_ideal = extract_fourier_gap(t_grid, p_ideal)
    fft_rel_err = abs(gap_fft_ideal - exact_gap) / exact_gap
    assert fft_rel_err < 0.03, f"FFT gap err too large: {gap_fft_ideal} vs {exact_gap}"

    # Simulated 2Q depolarizing noise test (F = 0.92 per U(t), F^2 = 0.8464 per mirror)
    f_true = 0.92
    p_noisy = f_true * p_ideal + (1.0 - f_true) * 0.25
    m_noisy = (f_true ** 2) * 1.0 + (1.0 - f_true ** 2) * 0.25
    p_mit, f_est = apply_mirror_mitigation(p_noisy, np.full_like(p_noisy, m_noisy))
    mit_err = float(np.max(np.abs(p_mit - p_ideal)))
    assert mit_err < 1e-12, f"Mirror mitigation identity broken: {mit_err}"

    max_same_g_err = max(r["gap_abs_err"] for r in same_g_checks)
    max_trotter_err = max(r["trotter_vs_expm_frob_err"] for r in same_g_checks)

    report = _save_signed_json(REPORT_STAGE0, {
        "probe_id": "d4_su2_ibm_qpu_stage0",
        "author": "Qamar Munawer",
        "date": "2026-12-23",
        "epistemic_tier": "Tier 1A (Stage 0 local exact simulator ONLY; 0.0 s QPU spend; Tier 2 Clay OPEN)",
        "rng_calls": 0,
        "qpu_seconds_spent": 0.0,
        "su2_1plaquette_ks_sweep_dim5": su2_sweep_dim5,
        "strong_coupling_rel_err_g3": strong_rel_err,
        "qiskit_same_g_su2_dim4_checks": same_g_checks,
        "max_same_g_gap_err": max_same_g_err,
        "max_trotter_vs_expm_err": max_trotter_err,
        "stage1_sweep_plan_check": {
            "g": g_sweep_target,
            "n_points": n_points,
            "t_max": t_max,
            "exact_gap": exact_gap,
            "fft_gap_ideal": gap_fft_ideal,
            "fft_rel_err": fft_rel_err,
            "mirror_mitigation_max_err_sim": mit_err,
            "f_est_vs_true": [float(f_est[0]), f_true],
        },
        "z2_2qubit_toy_check_separate_hamiltonian": z2_toy,
        "status": "PASS",
    })
    g3_dim4 = same_g_checks[-1]
    print(
        f"PASS: d4_su2_ibm_qpu --stage0-local (0.0 s QPU) | "
        f"dim4 SAME-g(g=3.0) err={max_same_g_err:.2e} trotter_err={max_trotter_err:.2e} | "
        f"24-pt sweep g={g_sweep_target:.1f}: exact_gap={exact_gap:.4f} fft_gap={gap_fft_ideal:.4f} (rel={fft_rel_err:.2e}) "
        f"mirror_sim_err={mit_err:.2e} | Z2_toy={z2_toy['gap_exact']:.4f} | sha256={report['sha256'][:16]}..."
    )


def run_dry_run(g_coupling: float, n_points: int, t_max: float, shots: int, preferred_backend: Optional[str]) -> None:
    svc, auth_source = _load_ibm_service()
    backend = _pick_backend(svc, preferred_backend)
    t_grid, phys_circs, mirr_circs, _, exact_gap = build_stage1_sweep_circuits(g_coupling, n_points=n_points, t_max=t_max)

    t_phys = transpile(phys_circs, backend=backend, optimization_level=3)
    t_mirr = transpile(mirr_circs, backend=backend, optimization_level=3)

    phys_cz = [int(c.count_ops().get("cz", 0)) for c in t_phys]
    mirr_cz = [int(c.count_ops().get("cz", 0)) for c in t_mirr]
    phys_2q_depth = [int(c.depth(filter_function=lambda inst: inst.operation.num_qubits >= 2)) for c in t_phys]
    mirr_2q_depth = [int(c.depth(filter_function=lambda inst: inst.operation.num_qubits >= 2)) for c in t_mirr]
    assert max(mirr_cz[1:]) >= 4, f"Barrier failed — mirror circuits collapsed! mirr_cz={mirr_cz}"

    total_pubs = len(t_phys) + len(t_mirr)
    est_qpu_sec = round(total_pubs * shots * 0.00025 + 6.0, 1)  # conservative Heron estimate
    summary = _save_signed_json(REPORT_DRYRUN, {
        "mode": "dry-run",
        "auth_source": auth_source,
        "backend_name": str(backend.name),
        "pending_jobs": int(backend.status().pending_jobs),
        "g": g_coupling,
        "exact_gap": exact_gap,
        "n_points": int(n_points),
        "t_max": float(t_max),
        "shots_per_pub": int(shots),
        "total_pubs": total_pubs,
        "total_shots": total_pubs * int(shots),
        "max_phys_cz": max(phys_cz),
        "max_mirr_cz": max(mirr_cz),
        "max_phys_2q_depth": max(phys_2q_depth),
        "max_mirr_2q_depth": max(mirr_2q_depth),
        "sample_phys_cz": phys_cz[:6],
        "sample_mirr_cz": mirr_cz[:6],
        "estimated_qpu_sec": est_qpu_sec,
        "qpu_seconds_spent": 0.0,
    })
    print(json.dumps(summary, indent=2))


def _analyze_curve(
    job_id: str,
    backend_name: str,
    g_coupling: float,
    t_grid: np.ndarray,
    p_ideal: np.ndarray,
    exact_gap: float,
    shots: int,
    result: Any,
    twirling_enabled: bool = False,
) -> Dict[str, Any]:
    n = len(t_grid)
    p_raw = np.zeros(n, dtype=np.float64)
    m_raw = np.zeros(n, dtype=np.float64)
    for k in range(n):
        c_p = result[k].data.meas.get_counts()
        c_m = result[n + k].data.meas.get_counts()
        p_raw[k] = float(c_p.get("00", 0)) / float(sum(c_p.values()))
        m_raw[k] = float(c_m.get("00", 0)) / float(sum(c_m.values()))

    p_mit, fidelity = apply_mirror_mitigation(p_raw, m_raw)
    gap_raw = extract_fourier_gap(t_grid, p_raw)
    gap_mit = extract_fourier_gap(t_grid, p_mit)
    gap_ideal_fft = extract_fourier_gap(t_grid, p_ideal)
    raw_rmse = float(np.sqrt(np.mean((p_raw - p_ideal) ** 2)))
    mit_rmse = float(np.sqrt(np.mean((p_mit - p_ideal) ** 2)))

    return {
        "job_id": job_id,
        "backend_name": backend_name,
        "twirling_enabled": twirling_enabled,
        "g": g_coupling,
        "n_points": int(n),
        "shots_per_pub": int(shots),
        "exact_gap": exact_gap,
        "fft_gap_ideal": gap_ideal_fft,
        "fft_gap_raw": gap_raw,
        "fft_gap_mitigated": gap_mit,
        "raw_gap_rel_err": abs(gap_raw - exact_gap) / exact_gap,
        "mitigated_gap_rel_err": abs(gap_mit - exact_gap) / exact_gap,
        "raw_rmse_vs_ideal": raw_rmse,
        "mitigated_rmse_vs_ideal": mit_rmse,
        "mean_mirror_survival": float(np.mean(m_raw)),
        "mean_estimated_fidelity": float(np.mean(fidelity)),
        "t_grid": [round(float(x), 6) for x in t_grid],
        "p_ideal": [round(float(x), 6) for x in p_ideal],
        "p_raw": [round(float(x), 6) for x in p_raw],
        "m_raw": [round(float(x), 6) for x in m_raw],
        "p_mitigated": [round(float(x), 6) for x in p_mit],
        "fidelity_est": [round(float(x), 6) for x in fidelity],
    }


def _enable_safe_twirling(sampler: Any) -> bool:
    """Enable SamplerV2 gate + measurement Pauli twirling to symmetrize asymmetric T1/readout bias."""
    if hasattr(sampler.options, "twirling"):
        try:
            sampler.options.twirling.enable_gates = True
            sampler.options.twirling.enable_measure = True
            return True
        except Exception:
            return False
    return False


def _analyze_and_save_result(
    job_id: str,
    backend_name: str,
    g_coupling: float,
    t_grid: np.ndarray,
    p_ideal: np.ndarray,
    exact_gap: float,
    shots: int,
    result: Any,
    twirling_enabled: bool = False,
) -> None:
    curve = _analyze_curve(job_id, backend_name, g_coupling, t_grid, p_ideal, exact_gap, shots, result, twirling_enabled=twirling_enabled)
    report = _save_signed_json(REPORT_STAGE1, {
        "probe_id": "d4_su2_ibm_qpu_stage1_result",
        "author": "Qamar Munawer",
        "date": "2026-12-23",
        "epistemic_tier": "Tier 1A (IBM Heron finite 2-qubit SU(2) 1-plaquette; Tier 2 Clay OPEN)",
        **curve,
    })
    print(json.dumps({
        "status": "STAGE1_DONE",
        "job_id": job_id,
        "backend_name": backend_name,
        "twirling_enabled": twirling_enabled,
        "exact_gap": round(curve["exact_gap"], 4),
        "fft_gap_ideal": round(curve["fft_gap_ideal"], 4),
        "fft_gap_raw": round(curve["fft_gap_raw"], 4),
        "fft_gap_mitigated": round(curve["fft_gap_mitigated"], 4),
        "raw_rmse": round(curve["raw_rmse_vs_ideal"], 4),
        "mitigated_rmse": round(curve["mitigated_rmse_vs_ideal"], 4),
        "mean_mirror_survival": round(curve["mean_mirror_survival"], 4),
        "mean_fidelity": round(curve["mean_estimated_fidelity"], 4),
        "report_path": str(REPORT_STAGE1),
        "sha256": report["sha256"][:16],
    }, indent=2))


def run_submit_stage1(
    g_coupling: float,
    n_points: int,
    t_max: float,
    shots: int,
    max_qpu_sec: int,
    preferred_backend: Optional[str],
) -> None:
    if max_qpu_sec <= 0 or max_qpu_sec > 300:
        raise ValueError(f"--max-qpu-sec must be in (0, 300], got {max_qpu_sec}")
    from qiskit_ibm_runtime import SamplerV2

    svc, auth_source = _load_ibm_service()
    backend = _pick_backend(svc, preferred_backend)
    t_grid, phys_circs, mirr_circs, p_ideal, exact_gap = build_stage1_sweep_circuits(g_coupling, n_points=n_points, t_max=t_max)
    all_pubs = transpile(phys_circs + mirr_circs, backend=backend, optimization_level=3)

    sampler = SamplerV2(mode=backend)
    sampler.options.max_execution_time = int(max_qpu_sec)
    twirl = _enable_safe_twirling(sampler)
    job = sampler.run(all_pubs, shots=int(shots))
    job_id = str(job.job_id())
    print(f"SUBMITTED job_id={job_id} backend={backend.name} auth={auth_source} pubs={len(all_pubs)} shots={shots} twirling={twirl} max_qpu_sec={max_qpu_sec}", flush=True)
    result = job.result()
    _analyze_and_save_result(job_id, str(backend.name), g_coupling, t_grid, p_ideal, exact_gap, shots, result, twirling_enabled=twirl)


def run_submit_stage2_crossover(
    n_points: int,
    shots: int,
    max_qpu_sec_total: int,
    preferred_backend: Optional[str],
) -> None:
    """Run g = 0.8 (t_max=11.0) and g = 1.2 (t_max=10.5) on ibm_kingston with safe Pauli twirling,
    and merge with Stage 1 (g = 1.0) into the 3-point finite-truncation electric-magnetic crossover JSON.
    """
    if max_qpu_sec_total <= 0 or max_qpu_sec_total > 300:
        raise ValueError(f"--max-qpu-sec must be in (0, 300], got {max_qpu_sec_total}")
    from qiskit_ibm_runtime import SamplerV2

    svc, auth_source = _load_ibm_service()
    backend = _pick_backend(svc, preferred_backend)
    per_job_cap = max(30, int(max_qpu_sec_total // 2))
    targets = [(0.8, 11.0), (1.2, 10.5)]
    curves: Dict[str, Dict[str, Any]] = {}

    # Reuse existing Stage 1 (g=1.0) hardware receipt if present
    if REPORT_STAGE1.exists():
        s1 = json.loads(REPORT_STAGE1.read_text(encoding="utf-8"))
        curves["1.0"] = {k: v for k, v in s1.items() if k not in ("probe_id", "author", "date", "epistemic_tier", "sha256")}
        curves["1.0"].setdefault("twirling_enabled", False)

    # Submit both jobs back-to-back so they overlap queue time cleanly
    pending = []
    for g_val, tmax_val in targets:
        t_grid, phys_circs, mirr_circs, p_ideal, exact_gap = build_stage1_sweep_circuits(g_val, n_points=n_points, t_max=tmax_val)
        all_pubs = transpile(phys_circs + mirr_circs, backend=backend, optimization_level=3)
        sampler = SamplerV2(mode=backend)
        sampler.options.max_execution_time = per_job_cap
        twirl = _enable_safe_twirling(sampler)
        job = sampler.run(all_pubs, shots=int(shots))
        jid = str(job.job_id())
        print(f"SUBMITTED_STAGE2 g={g_val} job_id={jid} backend={backend.name} auth={auth_source} pubs={len(all_pubs)} shots={shots} twirling={twirl} cap={per_job_cap}s", flush=True)
        pending.append((g_val, t_grid, p_ideal, exact_gap, jid, job, twirl))

    for g_val, t_grid, p_ideal, exact_gap, jid, job, twirl in pending:
        result = job.result()
        curves[f"{g_val:.1f}"] = _analyze_curve(jid, str(backend.name), g_val, t_grid, p_ideal, exact_gap, shots, result, twirling_enabled=twirl)
        c = curves[f"{g_val:.1f}"]
        print(
            f"DONE_STAGE2 g={g_val:.1f} job={jid} exact={c['exact_gap']:.4f} raw_fft={c['fft_gap_raw']:.4f} "
            f"mit_fft={c['fft_gap_mitigated']:.4f} rmse={c['raw_rmse_vs_ideal']:.4f}->{c['mitigated_rmse_vs_ideal']:.4f} "
            f"fid={c['mean_estimated_fidelity']:.4f}",
            flush=True,
        )

    ordered = [curves[k] for k in ("0.8", "1.0", "1.2") if k in curves]
    report = _save_signed_json(REPORT_STAGE2, {
        "probe_id": "d4_su2_ibm_qpu_stage2_crossover",
        "author": "Qamar Munawer",
        "date": "2026-12-23",
        "epistemic_tier": (
            "Tier 1A: Exact finite-truncation electric-magnetic crossover of a single 2-qubit SU(2) plaquette "
            "(dim=4, j in {0, 1/2, 1, 3/2}) on IBM Heron (ibm_kingston); "
            "Tier 2 Clay continuum mass gap remains strictly OPEN."
        ),
        "backend_name": str(backend.name),
        "max_qpu_sec_total_cap": int(max_qpu_sec_total),
        "points_summary": [
            {
                "g": p["g"],
                "job_id": p["job_id"],
                "twirling_enabled": p.get("twirling_enabled", False),
                "exact_gap": round(p["exact_gap"], 6),
                "fft_gap_raw": round(p["fft_gap_raw"], 6),
                "fft_gap_mitigated": round(p["fft_gap_mitigated"], 6),
                "mitigated_gap_rel_err": round(p["mitigated_gap_rel_err"], 6),
                "raw_rmse": round(p["raw_rmse_vs_ideal"], 6),
                "mitigated_rmse": round(p["mitigated_rmse_vs_ideal"], 6),
                "mean_mirror_survival": round(p["mean_mirror_survival"], 6),
                "mean_fidelity": round(p["mean_estimated_fidelity"], 6),
            }
            for p in ordered
        ],
        "curves": curves,
    })
    print(f"STAGE2_SAVED path={REPORT_STAGE2} sha256={report['sha256'][:16]}...", flush=True)


def run_fetch_job(job_id: str, g_coupling: float, n_points: int, t_max: float, shots: int) -> None:
    svc, _ = _load_ibm_service()
    job = svc.job(job_id)
    backend_name = str(job.backend().name)
    t_grid, _, _, p_ideal, exact_gap = build_stage1_sweep_circuits(g_coupling, n_points=n_points, t_max=t_max)
    result = job.result()
    _analyze_and_save_result(job_id, backend_name, g_coupling, t_grid, p_ideal, exact_gap, shots, result)


def main() -> None:
    p = argparse.ArgumentParser(description="SU(2) 1-plaquette Kogut-Susskind Stage 0 / Dry-Run / Stage 1 runner.")
    mode = p.add_mutually_exclusive_group()
    mode.add_argument("--stage0-local", action="store_true", help="Local exact + same-g Qiskit + 24-pt sweep check (0.0 s QPU).")
    mode.add_argument("--dry-run", action="store_true", help="Transpile all 48 Stage-1 PUBs for Heron backend (0.0 s QPU).")
    mode.add_argument("--submit-stage1", action="store_true", help="Submit 48-PUB Stage-1 sweep + mirror mitigation batch.")
    mode.add_argument("--submit-stage2", action="store_true", help="Submit Stage-2 g={0.8, 1.2} twirled crossover sweep on ibm_kingston.")
    mode.add_argument("--fetch-job", type=str, default=None, help="Fetch & analyze a previously submitted job ID.")
    p.add_argument("--g", type=float, default=1.0, help="SU(2) coupling g (default 1.0: max single-mode contrast).")
    p.add_argument("--n-points", type=int, default=24, help="Number of time points in the survival sweep.")
    p.add_argument("--t-max", type=float, default=11.5, help="Max evolution time (~4 cycles at g=1.0).")
    p.add_argument("--shots", type=int, default=2048, help="Shots per PUB (24 phys + 24 mirror).")
    p.add_argument("--dt", type=float, default=0.05, help="Trotter step for Stage-0 decomposed check.")
    p.add_argument("--backend", type=str, default=None, help="Optional IBM backend name (e.g. ibm_kingston).")
    p.add_argument("--max-qpu-sec", type=int, default=180, help="Hard cap on IBM QPU seconds (<=300).")
    args = p.parse_args()

    if args.dry_run:
        run_dry_run(args.g, args.n_points, args.t_max, args.shots, args.backend)
    elif args.submit_stage1:
        run_submit_stage1(args.g, args.n_points, args.t_max, args.shots, args.max_qpu_sec, args.backend)
    elif args.submit_stage2:
        run_submit_stage2_crossover(args.n_points, args.shots, args.max_qpu_sec, args.backend)
    elif args.fetch_job:
        run_fetch_job(args.fetch_job, args.g, args.n_points, args.t_max, args.shots)
    else:
        run_stage0_local(g_sweep_target=args.g, dt=args.dt, n_points=args.n_points, t_max=args.t_max)


if __name__ == "__main__":
    main()
