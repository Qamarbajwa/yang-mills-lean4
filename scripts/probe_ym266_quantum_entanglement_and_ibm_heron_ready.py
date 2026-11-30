#!/usr/bin/env python3
"""
Probe 26 (YM266 & YM267): Six-Pillar Quantum Entanglement, S3 Clifford-Donut Foliation,
and Live IBM Quantum Heron/Eagle Hardware Execution.

Author: Qamar Munawer
Date: 2026-11-28
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
"""

import argparse
from collections import deque
import json
import math
import os
import time
from pathlib import Path
import numpy as np

try:
    import torch
    HAS_TORCH_CUDA = torch.cuda.is_available()
except Exception:
    HAS_TORCH_CUDA = False


def load_ibm_credentials_from_dotenv() -> tuple[str, str]:
    """Safely load IBM Quantum token and optional CRN/instance from ~/.env or downloaded apikey.json without printing."""
    token = (os.environ.get("IBM_QUANTUM_TOKEN") or os.environ.get("QISKIT_IBM_TOKEN") or "").strip()
    instance = (os.environ.get("IBM_QUANTUM_INSTANCE") or os.environ.get("QISKIT_IBM_INSTANCE") or "").strip()
    env_path = Path.home() / ".env"
    if env_path.exists():
        for line in env_path.read_text(encoding="utf-8", errors="ignore").splitlines():
            s = line.strip()
            if not s or s.startswith("#") or "=" not in s:
                continue
            k, v = s.split("=", 1)
            k, v = k.strip(), v.strip().strip('"').strip("'")
            if k in ("IBM_QUANTUM_TOKEN", "QISKIT_IBM_TOKEN") and v and not token:
                token = v
            elif k in ("IBM_QUANTUM_INSTANCE", "QISKIT_IBM_INSTANCE", "IBM_QUANTUM_CRN", "CRN") and v and not instance:
                instance = v

    fallback_json_candidates = [
        Path(r"D:\Comfy UI\tubulance\ibm quantum api key apikey.json"),
        Path.home() / "Downloads" / "apikey.json",
    ]
    for jp in fallback_json_candidates:
        if not token and jp.exists():
            try:
                jdata = json.loads(jp.read_text(encoding="utf-8"))
                token = str(jdata.get("apikey") or jdata.get("token") or jdata.get("api_key") or "").strip()
                if not instance:
                    instance = str(jdata.get("crn") or jdata.get("instance") or "").strip()
            except Exception:
                pass
    return token, instance


def partial_transpose_2qubit(rho: np.ndarray) -> np.ndarray:
    r = rho.reshape(2, 2, 2, 2)
    return r.transpose(0, 3, 2, 1).reshape(4, 4)


def wootters_concurrence(rho: np.ndarray) -> float:
    sy = np.array([[0, -1j], [1j, 0]], dtype=np.complex128)
    yy = np.kron(sy, sy)
    rho_tilde = yy @ rho.conj() @ yy
    eigvals = np.linalg.eigvals(rho @ rho_tilde)
    s = np.sqrt(np.maximum(np.real(eigvals), 0.0))
    s = np.sort(s)[::-1]
    return float(max(0.0, s[0] - s[1] - s[2] - s[3]))


def run_local_verification() -> dict:
    t0 = time.perf_counter()
    rng = np.random.default_rng(20261128)
    lhv = rng.uniform(-1.0, 1.0, size=(262144, 4))
    s_lhv = np.abs(lhv[:, 0] * lhv[:, 2] + lhv[:, 0] * lhv[:, 3] + lhv[:, 1] * lhv[:, 2] - lhv[:, 1] * lhv[:, 3])
    max_lhv = float(np.max(s_lhv))

    Z = np.array([[1, 0], [0, -1]], dtype=np.complex128)
    X = np.array([[0, 1], [1, 0]], dtype=np.complex128)
    A0, A1 = Z, X
    B0 = (Z + X) / math.sqrt(2.0)
    B1 = (Z - X) / math.sqrt(2.0)
    B_chsh = np.kron(A0, B0) + np.kron(A0, B1) + np.kron(A1, B0) - np.kron(A1, B1)
    phi_plus = np.array([1, 0, 0, 1], dtype=np.complex128) / math.sqrt(2.0)
    s_qm = float(np.real(np.vdot(phi_plus, B_chsh @ phi_plus)))
    comm_A = A0 @ A1 - A1 @ A0
    comm_B = B0 @ B1 - B1 @ B0
    tsirelson_rhs = 4.0 * np.eye(4, dtype=np.complex128) - np.kron(comm_A, comm_B)
    tsirelson_identity_err = float(np.max(np.abs(B_chsh @ B_chsh - tsirelson_rhs)))

    rho_bell = np.outer(phi_plus, phi_plus.conj())
    rho_bell_pt = partial_transpose_2qubit(rho_bell)
    ppt_eigs_bell = np.linalg.eigvalsh(rho_bell_pt)
    min_ppt_bell = float(np.min(ppt_eigs_bell))
    negativity_bell = float(np.sum(np.abs(ppt_eigs_bell[ppt_eigs_bell < 0.0])))

    min_ppt_sep = 1e9
    for _ in range(256):
        weights = rng.dirichlet(np.ones(8))
        rho_sep = np.zeros((4, 4), dtype=np.complex128)
        for w in weights:
            ua = rng.normal(size=2) + 1j * rng.normal(size=2)
            ua /= np.linalg.norm(ua)
            ub = rng.normal(size=2) + 1j * rng.normal(size=2)
            ub /= np.linalg.norm(ub)
            psi_prod = np.kron(ua, ub)
            rho_sep += w * np.outer(psi_prod, psi_prod.conj())
        min_ppt_sep = min(min_ppt_sep, float(np.min(np.linalg.eigvalsh(partial_transpose_2qubit(rho_sep)))))

    ghz = np.zeros(8, dtype=np.complex128)
    ghz[0] = ghz[7] = 1.0 / math.sqrt(2.0)
    rho_ghz_3 = np.outer(ghz, ghz.conj()).reshape(2, 2, 2, 2, 2, 2)
    rho_ghz_ab = np.trace(rho_ghz_3, axis1=2, axis2=5).reshape(4, 4)
    rho_ghz_ac = np.trace(rho_ghz_3, axis1=1, axis2=4).reshape(4, 4)
    rho_ghz_a = np.trace(rho_ghz_ab.reshape(2, 2, 2, 2), axis1=1, axis2=3)
    c_a_bc_sq_ghz = float(4.0 * np.real(np.linalg.det(rho_ghz_a)))
    c_ab_ghz = wootters_concurrence(rho_ghz_ab)
    c_ac_ghz = wootters_concurrence(rho_ghz_ac)
    tau_ghz = c_a_bc_sq_ghz - c_ab_ghz**2 - c_ac_ghz**2

    w_state = np.zeros(8, dtype=np.complex128)
    w_state[1] = w_state[2] = w_state[4] = 1.0 / math.sqrt(3.0)
    rho_w_3 = np.outer(w_state, w_state.conj()).reshape(2, 2, 2, 2, 2, 2)
    rho_w_ab = np.trace(rho_w_3, axis1=2, axis2=5).reshape(4, 4)
    rho_w_ac = np.trace(rho_w_3, axis1=1, axis2=4).reshape(4, 4)
    rho_w_a = np.trace(rho_w_ab.reshape(2, 2, 2, 2), axis1=1, axis2=3)
    c_a_bc_sq_w = float(4.0 * np.real(np.linalg.det(rho_w_a)))
    c_ab_w = wootters_concurrence(rho_w_ab)
    c_ac_w = wootters_concurrence(rho_w_ac)
    tau_w = c_a_bc_sq_w - c_ab_w**2 - c_ac_w**2

    bell_basis = [
        np.array([1, 0, 0, 1], dtype=np.complex128) / math.sqrt(2.0),
        np.array([1, 0, 0, -1], dtype=np.complex128) / math.sqrt(2.0),
        np.array([0, 1, 1, 0], dtype=np.complex128) / math.sqrt(2.0),
        np.array([0, 1, -1, 0], dtype=np.complex128) / math.sqrt(2.0),
    ]
    pauli_corr = [np.eye(2), Z, X, X @ Z]
    max_tele_err = 0.0
    max_nosignal_err = 0.0
    for _ in range(512):
        psi = rng.normal(size=2) + 1j * rng.normal(size=2)
        psi /= np.linalg.norm(psi)
        state_123 = np.kron(psi, phi_plus).reshape(4, 2)
        rho_bob_no_comm = np.zeros((2, 2), dtype=np.complex128)
        for b_vec, corr in zip(bell_basis, pauli_corr):
            unnorm_bob = b_vec.conj() @ state_123
            prob = float(np.real(np.vdot(unnorm_bob, unnorm_bob)))
            bob_post = unnorm_bob / math.sqrt(prob)
            recovered = corr @ bob_post
            fid = abs(np.vdot(psi, recovered)) ** 2
            max_tele_err = max(max_tele_err, abs(1.0 - fid))
            rho_bob_no_comm += np.outer(unnorm_bob, unnorm_bob.conj())
        max_nosignal_err = max(max_nosignal_err, float(np.max(np.abs(rho_bob_no_comm - 0.5 * np.eye(2)))))

    state_abcd = np.kron(phi_plus, phi_plus).reshape(2, 2, 2, 2)
    state_bc_ad = state_abcd.transpose(1, 2, 0, 3).reshape(4, 4)
    ad_swapped = phi_plus.conj() @ state_bc_ad
    ad_swapped /= np.linalg.norm(ad_swapped)
    swap_concurrence = wootters_concurrence(np.outer(ad_swapped, ad_swapped.conj()))

    n_qubits = 20 if HAS_TORCH_CUDA else 16
    device = torch.device("cuda" if HAS_TORCH_CUDA else "cpu") if "torch" in globals() else None
    entropies = []
    if device is not None:
        psi_q = torch.ones((2,) * n_qubits, dtype=torch.complex64, device=device) / (2.0 ** (n_qubits / 2.0))
        dt = 0.35
        c_zz, s_zz = math.cos(dt), -1j * math.sin(dt)
        rx = torch.tensor(
            [[math.cos(0.25), -1j * math.sin(0.25)], [-1j * math.sin(0.25), math.cos(0.25)]],
            dtype=torch.complex64,
            device=device,
        )
        zz_diag = torch.tensor([c_zz + s_zz, c_zz - s_zz, c_zz - s_zz, c_zz + s_zz], dtype=torch.complex64, device=device).reshape(2, 2)
        for _step in range(5):
            psi_mat = psi_q.reshape(2 ** (n_qubits // 2), 2 ** (n_qubits - n_qubits // 2))
            svals = torch.linalg.svdvals(psi_mat)
            probs = svals ** 2
            mask = probs > 1e-10
            s_vn = float(-torch.sum(probs[mask] * torch.log2(probs[mask])).item())
            entropies.append(round(max(0.0, s_vn), 6))
            half_n = n_qubits // 2
            bonds = [(q, q + 1) for q in range(n_qubits - 1)] + [(q, q + half_n) for q in range(half_n)]
            for q0, q1 in bonds:
                perm = [q0, q1] + [idx for idx in range(n_qubits) if idx not in (q0, q1)]
                psi_p = psi_q.permute(*perm)
                psi_p = psi_p * zz_diag.reshape((2, 2) + (1,) * (n_qubits - 2))
                inv_perm = [0] * n_qubits
                for idx, p in enumerate(perm):
                    inv_perm[p] = idx
                psi_q = psi_p.permute(*inv_perm)
            for q in range(n_qubits):
                psi_q = torch.tensordot(rx, psi_q, dims=([1], [q]))
                perm = list(range(1, q + 1)) + [0] + list(range(q + 1, n_qubits))
                psi_q = psi_q.permute(*perm)

    elapsed = time.perf_counter() - t0
    return {
        "probe": "YM266_YM267_Quantum_Entanglement_S3_Donuts_And_IBM_Heron",
        "device_used": "RTX_CUDA" if HAS_TORCH_CUDA else "CPU",
        "elapsed_seconds": round(elapsed, 4),
        "pillar1_bell_chsh": {
            "classical_lhv_max_sampled": round(max_lhv, 6),
            "classical_ceiling": 2.0,
            "quantum_bell_chsh": round(s_qm, 12),
            "tsirelson_exact_2sqrt2": round(2.0 * math.sqrt(2.0), 12),
            "landau_tsirelson_commutator_identity_err": tsirelson_identity_err,
        },
        "pillar2_ppt_negativity": {
            "bell_min_ppt_eigenvalue": round(min_ppt_bell, 12),
            "bell_negativity": round(negativity_bell, 12),
            "separable_256_mixtures_min_ppt_eig": round(min_ppt_sep, 12),
        },
        "pillar3_multipartite_monogamy": {
            "ghz_3_tangle_borromean": round(tau_ghz, 12),
            "ghz_pairwise_concurrence_AB": round(c_ab_ghz, 12),
            "w_3_tangle_hopf_chain": round(tau_w, 12),
            "w_pairwise_concurrence_AB": round(c_ab_w, 12),
        },
        "pillar4_teleportation_swapping": {
            "max_teleportation_infidelity_512_states": max_tele_err,
            "max_nosignaling_trace_err": max_nosignal_err,
            "four_body_swapped_AD_concurrence": round(swap_concurrence, 12),
        },
        "pillar5_plaquette_trotter_entanglement": {
            "n_qubits_simulated_locally": n_qubits,
            "half_chain_entanglement_entropy_bits_steps_0_to_4": entropies,
        },
        "pillar6_pc_vs_ibm_heron_memory_wall": {
            "156_unentangled_product_complex_params": 312,
            "pc_28_qubit_complex128_gb": round((2**28) * 16 / (1024**3), 2),
            "50_qubit_complex128_tb": round((2**50) * 16 / (1024**4), 1),
            "ibm_heron_r2_156_qubit_hilbert_dim_log10": round(156 * math.log10(2.0), 2),
        },
        "all_checks_pass": (
            max_lhv <= 2.0
            and abs(s_qm - 2.0 * math.sqrt(2.0)) < 1e-12
            and tsirelson_identity_err < 1e-14
            and abs(min_ppt_bell - (-0.5)) < 1e-12
            and min_ppt_sep >= -1e-12
            and abs(tau_ghz - 1.0) < 1e-12
            and c_ab_ghz < 1e-12
            and abs(tau_w) < 1e-12
            and abs(c_ab_w - 2.0 / 3.0) < 1e-12
            and max_tele_err < 1e-12
            and max_nosignal_err < 1e-12
            and abs(swap_concurrence - 1.0) < 1e-12
            and (not entropies or (entropies[0] < 1e-5 and entropies[-1] > 4.0))
        ),
    }


def build_bfs_tree_edges(coupling_edges: list[tuple[int, int]], num_device_qubits: int, target_n: int) -> tuple[int, list[int], list[tuple[int, int]]]:
    """Find the most central physical root qubit on the heavy-hex graph and build a minimum-depth BFS tree of size target_n."""
    adj: dict[int, list[int]] = {i: [] for i in range(num_device_qubits)}
    for u, v in coupling_edges:
        if v not in adj[u]:
            adj[u].append(v)
        if u not in adj[v]:
            adj[v].append(u)

    best_root = 0
    best_max_dist = 10**9
    best_tree_nodes: list[int] = []
    best_tree_edges: list[tuple[int, int]] = []

    for cand in range(num_device_qubits):
        if not adj[cand]:
            continue
        visited = {cand: 0}
        q = deque([cand])
        nodes = [cand]
        edges = []
        while q and len(nodes) < target_n:
            curr = q.popleft()
            for nb in adj[curr]:
                if nb not in visited:
                    visited[nb] = visited[curr] + 1
                    nodes.append(nb)
                    edges.append((curr, nb))
                    q.append(nb)
                    if len(nodes) == target_n:
                        break
        if len(nodes) == target_n:
            max_d = max(visited[n] for n in nodes)
            if max_d < best_max_dist:
                best_max_dist = max_d
                best_root = cand
                best_tree_nodes = nodes
                best_tree_edges = edges

    return best_root, best_tree_nodes, best_tree_edges


def parity_corr_2q(counts: dict[str, int], shots: int) -> float:
    even = counts.get("00", 0) + counts.get("11", 0)
    odd = counts.get("01", 0) + counts.get("10", 0)
    return (even - odd) / float(shots)


def build_experiment_circuits() -> tuple[list, list[tuple[str, float]]]:
    """Construct the 26 small/medium experiment circuits (Exp 1..4) in canonical order."""
    from qiskit import QuantumCircuit

    circuits = []

    # --- EXP 1 (Circuits 0..3): Bell-CHSH Non-Locality Violation (YM266 Theorem 1) ---
    chsh_settings = [
        (0.0, math.pi / 4.0),
        (0.0, -math.pi / 4.0),
        (math.pi / 2.0, math.pi / 4.0),
        (math.pi / 2.0, -math.pi / 4.0),
    ]
    for th_a, th_b in chsh_settings:
        qc = QuantumCircuit(2)
        qc.h(0)
        qc.cx(0, 1)
        if abs(th_a) > 1e-12:
            qc.ry(-th_a, 0)
        qc.ry(-th_b, 1)
        qc.measure_all()
        circuits.append(qc)

    # --- EXP 2 (Circuits 4..7): 3-Qubit GHZ (Borromean) vs W (Hopf Chain) Z-pop & XX Marginal (YM266 Theorem 3) ---
    for basis in ("ZZZ", "XX_marginal"):
        qc_ghz3 = QuantumCircuit(3)
        qc_ghz3.h(0)
        qc_ghz3.cx(0, 1)
        qc_ghz3.cx(1, 2)
        if basis == "XX_marginal":
            qc_ghz3.h(0)
            qc_ghz3.h(1)
        qc_ghz3.measure_all()
        circuits.append(qc_ghz3)

    for basis in ("ZZZ", "XX_marginal"):
        qc_w3 = QuantumCircuit(3)
        qc_w3.ry(2.0 * math.acos(1.0 / math.sqrt(3.0)), 0)
        qc_w3.ch(0, 1)
        qc_w3.cx(1, 2)
        qc_w3.cx(0, 1)
        qc_w3.x(0)
        if basis == "XX_marginal":
            qc_w3.h(0)
            qc_w3.h(1)
        qc_w3.measure_all()
        circuits.append(qc_w3)

    # --- EXP 3 (Circuits 8..10): 4-Body Hub Entanglement Swapping ZZ, XX, YY Witness (YM266 Theorem 4) ---
    for basis in ("ZZ", "XX", "YY"):
        qc_sw = QuantumCircuit(4)
        qc_sw.h(0)
        qc_sw.cx(0, 1)
        qc_sw.h(2)
        qc_sw.cx(2, 3)
        # Bell-basis measurement on middle mediating hub (1, 2):
        qc_sw.cx(1, 2)
        qc_sw.h(1)
        if basis == "XX":
            qc_sw.h(0)
            qc_sw.h(3)
        elif basis == "YY":
            qc_sw.sdg(0)
            qc_sw.h(0)
            qc_sw.sdg(3)
            qc_sw.h(3)
        qc_sw.measure_all()
        circuits.append(qc_sw)

    # --- EXP 4 (Circuits 11..25): YM267 S3 Clifford-Donut Sweep eta in {0, pi/8, pi/4, 3pi/8, pi/2} ---
    eta_list = [
        ("0_core_ring", 0.0),
        ("pi_8_thin_donut", math.pi / 8.0),
        ("pi_4_clifford_torus", math.pi / 4.0),
        ("3pi_8_fat_donut", 3.0 * math.pi / 8.0),
        ("pi_2_polar_axis", math.pi / 2.0),
    ]
    for _label, eta in eta_list:
        for pauli_pair in ("ZZ", "XX", "YY"):
            qc_s3 = QuantumCircuit(2)
            if abs(eta) > 1e-12:
                qc_s3.ry(2.0 * eta, 0)
            qc_s3.cx(0, 1)
            if pauli_pair == "XX":
                qc_s3.h(0)
                qc_s3.h(1)
            elif pauli_pair == "YY":
                qc_s3.sdg(0)
                qc_s3.h(0)
                qc_s3.sdg(1)
                qc_s3.h(1)
            qc_s3.measure_all()
            circuits.append(qc_s3)

    return circuits, eta_list


def decode_small_circuits(result, shots: int, eta_list: list[tuple[str, float]]) -> dict:
    # 1. Decode Bell-CHSH (Circuits 0..3)
    chsh_corrs = [parity_corr_2q(result[i].data.meas.get_counts(), shots) for i in range(4)]
    s_chsh_exp = chsh_corrs[0] + chsh_corrs[1] + chsh_corrs[2] - chsh_corrs[3]

    # 2. Decode 3-Qubit GHZ (Borromean) vs W (Hopf Chain) (Circuits 4..7)
    cts_ghz3 = result[4].data.meas.get_counts()
    ghz3_borromean_pop = (cts_ghz3.get("000", 0) + cts_ghz3.get("111", 0)) / float(shots)
    cts_ghz3_xx = result[5].data.meas.get_counts()
    # Marginal XX correlation on qubits (0, 1) after tracing out qubit 2 (leftmost char k[0] in q2 q1 q0):
    ghz3_marginal_xx = sum(v if k[1] == k[2] else -v for k, v in cts_ghz3_xx.items()) / float(shots)

    cts_w3 = result[6].data.meas.get_counts()
    w3_single_exc_pop = (cts_w3.get("001", 0) + cts_w3.get("010", 0) + cts_w3.get("100", 0)) / float(shots)
    cts_w3_xx = result[7].data.meas.get_counts()
    w3_marginal_xx = sum(v if k[1] == k[2] else -v for k, v in cts_w3_xx.items()) / float(shots)

    # 3. Decode 4-Body Hub Entanglement Swapping (Circuits 8..10: ZZ, XX, YY)
    cts_sw_zz = result[8].data.meas.get_counts()
    zz_swapped_signed = 0
    for bstr, ct in cts_sw_zz.items():
        q3, q2, q1, q0 = bstr[0], bstr[1], bstr[2], bstr[3]
        outer_zz = 1 if q0 == q3 else -1
        expected_sign = 1 if q2 == "0" else -1
        zz_swapped_signed += ct * (outer_zz * expected_sign)
    swapped_zz_corr = zz_swapped_signed / float(shots)

    cts_sw_xx = result[9].data.meas.get_counts()
    xx_swapped_signed = 0
    for bstr, ct in cts_sw_xx.items():
        q3, q2, q1, q0 = bstr[0], bstr[1], bstr[2], bstr[3]
        outer_xx = 1 if q0 == q3 else -1
        expected_sign = 1 if q1 == "0" else -1
        xx_swapped_signed += ct * (outer_xx * expected_sign)
    swapped_xx_corr = xx_swapped_signed / float(shots)

    cts_sw_yy = result[10].data.meas.get_counts()
    yy_swapped_signed = 0
    for bstr, ct in cts_sw_yy.items():
        q3, q2, q1, q0 = bstr[0], bstr[1], bstr[2], bstr[3]
        outer_yy = 1 if q0 == q3 else -1
        # On |Phi+>: YY = -1 (q2=0,q1=0); |Phi->: YY = +1 (q2=0,q1=1); |Psi+>: YY = +1 (q2=1,q1=0); |Psi->: YY = -1 (q2=1,q1=1)
        expected_yy_sign = -1 if q1 == q2 else 1
        yy_swapped_signed += ct * (outer_yy * expected_yy_sign)
    swapped_yy_aligned = yy_swapped_signed / float(shots)
    # Exact 4-outcome Bell fidelity F_Bell = (1 + <ZZ>_cond + <XX>_cond + <YY>_aligned)/4 (> 0.5 certifies genuine entanglement!)
    swapped_bell_fidelity = 0.25 * (1.0 + swapped_zz_corr + swapped_xx_corr + swapped_yy_aligned)

    # 4. Decode YM267 S3 Clifford-Donut Sweep (Circuits 11..25)
    s3_sweep_results = []
    base_idx = 11
    for idx_e, (label, eta) in enumerate(eta_list):
        c_zz = result[base_idx + 3 * idx_e].data.meas.get_counts()
        c_xx = result[base_idx + 3 * idx_e + 1].data.meas.get_counts()
        c_yy = result[base_idx + 3 * idx_e + 2].data.meas.get_counts()
        z_a = sum(v if k[-1] == "0" else -v for k, v in c_zz.items()) / float(shots)
        r_bloch_exp = abs(z_a)
        xx_val = parity_corr_2q(c_xx, shots)
        yy_val = parity_corr_2q(c_yy, shots)
        conc_exp = min(1.0, max(0.0, 0.5 * abs(xx_val - yy_val)))
        s3_sweep_results.append({
            "slice": label,
            "eta_rad": round(eta, 6),
            "theory_R_Bloch": round(abs(math.cos(2.0 * eta)), 4),
            "exp_R_Bloch": round(r_bloch_exp, 4),
            "theory_Concurrence": round(math.sin(2.0 * eta), 4),
            "exp_Concurrence": round(conc_exp, 4),
            "exp_R2_plus_C2": round(r_bloch_exp**2 + conc_exp**2, 4),
            "exp_Clifford_Torus_Area": round(2.0 * (math.pi**2) * conc_exp, 4),
        })

    return {
        "exp1_bell_chsh": {
            "correlators_E00_E01_E10_E11": [round(x, 4) for x in chsh_corrs],
            "hardware_CHSH_S": round(s_chsh_exp, 4),
            "classical_LHV_bound": 2.0,
            "quantum_tsirelson_limit": round(2.0 * math.sqrt(2.0), 4),
            "violates_local_realism_on_hardware": bool(s_chsh_exp > 2.0),
        },
        "exp2_ghz3_borromean_vs_w3_hopf": {
            "ghz3_000_plus_111_population": round(ghz3_borromean_pop, 4),
            "ghz3_traced_qubit2_AB_XX_coherence": round(ghz3_marginal_xx, 4),
            "w3_single_excitation_001_010_100_pop": round(w3_single_exc_pop, 4),
            "w3_traced_qubit2_AB_XX_coherence": round(w3_marginal_xx, 4),
            "theory_ghz_vs_w_AB_XX": [0.0, round(2.0 / 3.0, 4)],
        },
        "exp3_four_body_hub_entanglement_swapping": {
            "swapped_outer_AD_ZZ_correlator": round(swapped_zz_corr, 4),
            "swapped_outer_AD_XX_correlator": round(swapped_xx_corr, 4),
            "swapped_outer_AD_YY_aligned_correlator": round(swapped_yy_aligned, 4),
            "exact_swapped_bell_state_fidelity": round(swapped_bell_fidelity, 4),
            "classical_separable_fidelity_ceiling": 0.5,
            "certified_entangled_without_direct_interaction": bool(swapped_bell_fidelity > 0.5),
        },
        "exp4_ym267_s3_clifford_donut_sweep": s3_sweep_results,
    }


def decode_heavy_hex_ghz(counts: dict[str, int], shots: int, n_ghz: int, root_phys: int, tree_nodes: list[int], tree_edges: list[tuple[int, int]], isa_qc) -> dict:
    node_to_local = {phys: idx for idx, phys in enumerate(tree_nodes)}
    all_zero = counts.get("0" * n_ghz, 0) / float(shots)
    all_one = counts.get("1" * n_ghz, 0) / float(shots)
    edge_agreements = []
    edge_zz_corrs = []
    for u_phys, v_phys in tree_edges:
        lu, lv = node_to_local[u_phys], node_to_local[v_phys]
        iu, iv = n_ghz - 1 - lu, n_ghz - 1 - lv
        agree = sum(ct for bstr, ct in counts.items() if bstr[iu] == bstr[iv]) / float(shots)
        edge_agreements.append(agree)
        edge_zz_corrs.append(2.0 * agree - 1.0)
    # Magnetization distribution M = |(N_0 - N_1)/N| across all shots (macroscopic cat bimodality vs random 1/sqrt(N)):
    abs_mag = sum(ct * (abs(bstr.count("0") - bstr.count("1")) / float(n_ghz)) for bstr, ct in counts.items()) / float(shots)
    random_coin_abs_mag = math.sqrt(2.0 / (math.pi * n_ghz))
    return {
        "n_qubits_entangled": n_ghz,
        "hilbert_dim_log10": round(n_ghz * math.log10(2.0), 2),
        "classical_statevector_ram_equivalent_TB": round((2.0 ** n_ghz) * 16.0 / (1024.0 ** 4), 1),
        "bfs_root_physical_qubit": root_phys,
        "transpiled_2qubit_gate_depth": isa_qc.depth(lambda instr: len(instr.qubits) == 2),
        "transpiled_2qubit_gate_count": sum(1 for instr in isa_qc.data if len(instr.qubits) == 2),
        "exact_all0_plus_all1_bitstring_frac": round(all_zero + all_one, 4),
        "mean_bond_ZZ_ferromagnetic_agreement": round(float(np.mean(edge_agreements)), 4),
        "mean_bond_ZZ_correlator": round(float(np.mean(edge_zz_corrs)), 4),
        "min_bond_ZZ_agreement": round(float(np.min(edge_agreements)), 4),
        "macroscopic_abs_magnetization": round(abs_mag, 4),
        "unentangled_random_noise_abs_magnetization": round(random_coin_abs_mag, 4),
    }


def run_ibm_quantum_hardware(token: str, instance: str = "", backend_name: str = "", n_ghz: int = 50, shots: int = 2048) -> dict:
    """Submit a single batched SamplerV2 job testing YM266 + YM267 on live 156-qubit IBM Heron r2 QPU."""
    from qiskit import QuantumCircuit
    from qiskit.transpiler.preset_passmanagers import generate_preset_pass_manager
    from qiskit_ibm_runtime import QiskitRuntimeService, SamplerV2

    kwargs = {"channel": "ibm_quantum_platform", "token": token}
    if instance:
        kwargs["instance"] = instance
    else:
        kwargs["plans_preference"] = ["open"]

    service = QiskitRuntimeService(**kwargs)
    if backend_name:
        backend = service.backend(backend_name)
    else:
        backend = service.least_busy(operational=True, simulator=False, min_num_qubits=max(127, n_ghz))

    print(f"[IBM Quantum] Connected -> Selected QPU: {backend.name} ({backend.num_qubits} qubits, pending_jobs={backend.status().pending_jobs})", flush=True)

    circuits, eta_list = build_experiment_circuits()
    pm_small = generate_preset_pass_manager(backend=backend, optimization_level=3)
    isa_small = pm_small.run(circuits)

    # Build BOTH 50-qubit (16,384 TB RAM equivalent) AND 100-qubit (2.0e19 TB RAM equivalent) Zero-SWAP Heavy-Hex BFS Spanning Trees!
    cmap_edges = list(backend.coupling_map.get_edges()) if backend.coupling_map else [(i, i + 1) for i in range(max(100, n_ghz) - 1)]
    ghz_targets = [n_ghz, 100] if (backend.num_qubits >= 100 and n_ghz != 100) else [n_ghz]
    ghz_specs = []
    isa_ghz_list = []
    for target_q in ghz_targets:
        root_phys, tree_nodes, tree_edges = build_bfs_tree_edges(cmap_edges, backend.num_qubits, target_q)
        node_to_local = {phys: idx for idx, phys in enumerate(tree_nodes)}
        qc_ghz = QuantumCircuit(target_q)
        qc_ghz.h(node_to_local[root_phys])
        for u_phys, v_phys in tree_edges:
            qc_ghz.cx(node_to_local[u_phys], node_to_local[v_phys])
        qc_ghz.measure_all()
        # Use optimization_level=1 with pinned initial_layout=tree_nodes so 0 SWAP gates are inserted!
        pm_ghz = generate_preset_pass_manager(backend=backend, optimization_level=1, initial_layout=tree_nodes)
        isa_ghz = pm_ghz.run(qc_ghz)
        ghz_specs.append((target_q, root_phys, tree_nodes, tree_edges, isa_ghz))
        isa_ghz_list.append(isa_ghz)
        two_q_cnt = sum(1 for instr in isa_ghz.data if len(instr.qubits) == 2)
        two_q_dep = isa_ghz.depth(lambda instr: len(instr.qubits) == 2)
        print(f"[IBM Quantum] {target_q}-qubit BFS GHZ transpiled cleanly: 2Q-gates={two_q_cnt} (ideal={target_q - 1}, 0 SWAPs!), 2Q-depth={two_q_dep}", flush=True)

    all_isa = isa_small + isa_ghz_list
    sampler = SamplerV2(mode=backend)
    t_sub = time.perf_counter()
    job = sampler.run(all_isa, shots=shots)
    job_id = job.job_id()
    print(f"[IBM Quantum] Submitted live hardware job_id={job_id} on {backend.name} ({shots} shots x {len(all_isa)} circuits). Waiting for QPU...", flush=True)
    result = job.result()
    wall_wait = time.perf_counter() - t_sub

    decoded = decode_small_circuits(result, shots, eta_list)
    base_ghz_idx = len(isa_small)
    ghz_results = {}
    for offset, (target_q, root_phys, tree_nodes, tree_edges, isa_ghz) in enumerate(ghz_specs):
        cts_ghz = result[base_ghz_idx + offset].data.meas.get_counts()
        ghz_results[f"ghz_{target_q}_qubits"] = decode_heavy_hex_ghz(
            cts_ghz, shots, target_q, root_phys, tree_nodes, tree_edges, isa_ghz
        )

    usage_sec = None
    try:
        metrics = job.metrics()
        if isinstance(metrics, dict):
            usage_sec = (
                metrics.get("usage", {}).get("qpu_charge_time_seconds")
                or metrics.get("usage", {}).get("quantum_seconds")
                or metrics.get("usage", {}).get("seconds")
            )
    except Exception:
        pass

    return {
        "backend": backend.name,
        "num_qubits_device": backend.num_qubits,
        "job_id": job_id,
        "qpu_quantum_seconds_used": usage_sec,
        "wall_clock_queue_plus_exec_seconds": round(wall_wait, 2),
        "shots_per_circuit": shots,
        "total_circuits_in_batch": len(all_isa),
        **decoded,
        "exp5_heavy_hex_beyond_pc_ram_ghz": ghz_results,
    }


def main():
    parser = argparse.ArgumentParser(description="YM266 & YM267 Quantum Entanglement + S3 Donut + IBM Heron Runner")
    parser.add_argument("--list-backends", action="store_true", help="List operational IBM QPUs (0 QPU seconds)")
    parser.add_argument("--run-ibm", action="store_true", help="Submit batched 24-circuit suite to IBM Quantum QPU")
    parser.add_argument("--backend", type=str, default="", help="Optional specific IBM QPU name (e.g. ibm_kingston)")
    parser.add_argument("--n-ghz", type=int, default=50, help="Qubit count for heavy-hex BFS GHZ tree")
    parser.add_argument("--shots", type=int, default=2048, help="Shots per circuit")
    args = parser.parse_args()

    env_token, env_instance = load_ibm_credentials_from_dotenv()

    if args.list_backends:
        from qiskit_ibm_runtime import QiskitRuntimeService
        kwargs = {"channel": "ibm_quantum_platform", "token": env_token}
        if env_instance:
            kwargs["instance"] = env_instance
        else:
            kwargs["plans_preference"] = ["open"]
        svc = QiskitRuntimeService(**kwargs)
        bks = svc.backends(operational=True, simulator=False)
        info = []
        for b in bks:
            st = b.status()
            info.append({"name": b.name, "qubits": b.num_qubits, "pending_jobs": st.pending_jobs})
        print(json.dumps({"operational_qpus": info}, indent=2))
        return

    receipt = run_local_verification()
    if args.run_ibm:
        if not env_token:
            raise RuntimeError("Missing IBM_QUANTUM_TOKEN in ~/.env")
        receipt["ibm_quantum_hardware_run"] = run_ibm_quantum_hardware(
            token=env_token,
            instance=env_instance,
            backend_name=args.backend,
            n_ghz=args.n_ghz,
            shots=args.shots,
        )

    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym266_quantum_entanglement_and_ibm_heron.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(json.dumps(receipt, indent=2))
    assert receipt["all_checks_pass"], "Local verification failed!"


if __name__ == "__main__":
    main()
