#!/usr/bin/env python3
"""
Probe 27 (YM268): Real-Time Kogut-Susskind Lattice Gauge Theory on 156-Qubit IBM Heron r2 (ibm_fez)
- Exp A: Exact Gauss's Law Superselection Sector Conservation ([H_KS, G_v] = 0) in Vacuum & Q-Qbar Sectors
- Exp B: Confining Electric Flux Tube (Strong Coupling g^2=2.0) vs. String Delocalization (Weak Coupling g^2=0.45)
- Exp C: 0++ Glueball Plaquette Quench Oscillation & Spectral Mass Gap Extraction
- Exp D: Zero-SWAP 60-Qubit Heavy-Hex Dual-Plaquette Kogut-Susskind Minkowski Trotter Evolution (16.8 EB RAM eq.)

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


def load_ibm_credentials() -> tuple[str, str]:
    """Safely load IBM Quantum token and optional CRN/instance from ~/.env without printing."""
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
    return token, instance


def append_xxxx_evolution(qc, qubits: list[int], theta: float):
    """Exact unitary exp(+i * theta * X_q0 X_q1 X_q2 X_q3):
    Rotate X -> Z via H, CNOT ladder to q3, RZ(-2 * theta) on q3, uncompute ladder & H."""
    q0, q1, q2, q3 = qubits
    for q in qubits:
        qc.h(q)
    qc.cx(q0, q1)
    qc.cx(q1, q2)
    qc.cx(q2, q3)
    qc.rz(-2.0 * theta, q3)
    qc.cx(q2, q3)
    qc.cx(q1, q2)
    qc.cx(q0, q1)
    for q in qubits:
        qc.h(q)


def append_ks_plaquette_trotter_steps(qc, link_qubits: list[int], g2: float, dt: float, n_steps: int):
    """Symmetric Suzuki-Trotter evolution under H_KS = -(g^2/2) sum_{e in sq} Z_e - (1/g^2) X_0 X_1 X_2 X_3.
    Unitary per step: exp(-i H_KS dt) approx exp(+i (g^2 dt/4) sum Z) exp(+i (dt/g^2) XXXX) exp(+i (g^2 dt/4) sum Z).
    Note: RZ(phi) = exp(-i (phi/2) Z), so exp(+i alpha Z) = RZ(-2 * alpha)."""
    if n_steps == 0:
        return
    half_elec_angle = 0.25 * g2 * dt
    mag_angle = dt / g2
    for step in range(n_steps):
        elec = half_elec_angle if step == 0 else (2.0 * half_elec_angle)
        for q in link_qubits:
            qc.rz(-2.0 * elec, q)
        append_xxxx_evolution(qc, link_qubits, mag_angle)
    for q in link_qubits:
        qc.rz(-2.0 * half_elec_angle, q)


def build_small_gauge_circuits() -> tuple[list, dict]:
    """Construct Exp A (Gauss law), Exp B (Strong vs Weak flux tube), and Exp C (0++ glueball gap) circuits."""
    from qiskit import QuantumCircuit

    circuits = []
    meta = {
        "expA_steps": [0, 1, 2, 3],
        "expB_times": [0.0, 0.35, 0.70, 1.05],
        "expB_g2_strong": 2.0,
        "expB_g2_weak": 0.45,
        "expC_times": [0.0, 0.20, 0.40, 0.60, 0.80, 1.00],
        "expC_g2": 0.85,
    }

    # --- EXP A (8 circuits: 0..7): 6-Link Plaquette + External Tails Gauss's Law Superselection ---
    # Links 0,1,2,3 form square plaquette; link 4 touches v_L=(4,0,3), link 5 touches v_R=(1,2,5).
    # Sector 1 (Vacuum |000000>): G_vL = +1, G_vR = +1, G_vT = Z0 Z1 = +1, G_vB = Z2 Z3 = +1.
    # Sector 2 (Q-Qbar string |1,1,0,0,1,1> -> q4=1, q0=1, q1=1, q5=1): G_vL=+1, G_vT=+1, G_vR=+1, G_vB=+1, Z4=-1, Z5=-1!
    for sector in ("vacuum", "qqbar_string"):
        for k_steps in meta["expA_steps"]:
            qc = QuantumCircuit(6)
            if sector == "qqbar_string":
                for q in (4, 0, 1, 5):
                    qc.x(q)
            append_ks_plaquette_trotter_steps(qc, [0, 1, 2, 3], g2=1.0, dt=0.30, n_steps=k_steps)
            qc.measure_all()
            circuits.append(qc)

    # --- EXP B (8 circuits: 8..15): Confining Electric Flux String (Strong g^2=2.0 vs Weak g^2=0.45) ---
    # Static Q at v_L and Qbar at v_T: initial shortest string |0001> (q0=1, length 1) vs bowed detour |1110> (length 3).
    # Gauss charges: G_vL = Z0 Z3 = -1, G_vT = Z0 Z1 = -1, G_vR = Z1 Z2 = +1, G_vB = Z2 Z3 = +1!
    for g2_val in (meta["expB_g2_strong"], meta["expB_g2_weak"]):
        for t_val in meta["expB_times"]:
            qc = QuantumCircuit(4)
            qc.x(0)  # Shortest 1-link electric flux tube connecting Q and Qbar
            if t_val > 1e-12:
                append_ks_plaquette_trotter_steps(qc, [0, 1, 2, 3], g2=g2_val, dt=t_val / 2.0, n_steps=2)
            qc.measure_all()
            circuits.append(qc)

    # --- EXP C (6 circuits: 16..21): 0++ Glueball Plaquette Quench & Exact Spectral Gap Extraction ---
    # Stroboscopic evolution U(dt)^k at fixed dt = 0.20 for k = 0, 1, 2, 3, 4, 5 (times 0.0..1.0):
    g2_c = meta["expC_g2"]
    dt_c = 0.20
    for k_step in range(len(meta["expC_times"])):
        qc = QuantumCircuit(4)
        if k_step > 0:
            append_ks_plaquette_trotter_steps(qc, [0, 1, 2, 3], g2=g2_c, dt=dt_c, n_steps=k_step)
        qc.measure_all()
        circuits.append(qc)

    return circuits, meta


def greedy_bipartite_edge_coloring(edges: list[tuple[int, int]]) -> list[list[tuple[int, int]]]:
    """Partition heavy-hex patch edges into disjoint matchings so all RZZ gates in each layer run in parallel!"""
    layers: list[list[tuple[int, int]]] = []
    used_nodes_per_layer: list[set[int]] = []
    for u, v in edges:
        placed = False
        for idx, used in enumerate(used_nodes_per_layer):
            if u not in used and v not in used:
                layers[idx].append((u, v))
                used.add(u)
                used.add(v)
                placed = True
                break
        if not placed:
            layers.append([(u, v)])
            used_nodes_per_layer.append({u, v})
    return layers


def build_connected_patch(coupling_edges: list[tuple[int, int]], num_device_qubits: int, target_n: int) -> tuple[list[int], list[tuple[int, int]]]:
    """Select the most compact connected target_n-qubit patch and its induced heavy-hex subgraph edges."""
    adj: dict[int, set[int]] = {i: set() for i in range(num_device_qubits)}
    for u, v in coupling_edges:
        adj[u].add(v)
        adj[v].add(u)

    best_nodes: list[int] = []
    best_max_d = 10**9
    for root in range(num_device_qubits):
        if not adj[root]:
            continue
        vis = {root: 0}
        q = deque([root])
        nodes = [root]
        while q and len(nodes) < target_n:
            curr = q.popleft()
            for nb in sorted(adj[curr]):
                if nb not in vis:
                    vis[nb] = vis[curr] + 1
                    nodes.append(nb)
                    q.append(nb)
                    if len(nodes) == target_n:
                        break
        if len(nodes) == target_n:
            md = max(vis[n] for n in nodes)
            if md < best_max_d:
                best_max_d = md
                best_nodes = nodes

    node_set = set(best_nodes)
    induced_edges = []
    seen = set()
    for u in best_nodes:
        for v in sorted(adj[u]):
            if v in node_set:
                key = (min(u, v), max(u, v))
                if key not in seen:
                    seen.add(key)
                    induced_edges.append(key)
    return best_nodes, induced_edges


def build_dual_plaquette_ks_circuit(n_plaq: int, local_edges: list[tuple[int, int]], g2: float, dt: float, n_steps: int):
    """(2+1)D Wegner-Kogut-Susskind gauge theory in Gauss-law-exact dual plaquette variables on heavy-hex:
    H_dual = -(g^2 / 2) sum_{<p,q>} Z_p Z_q - (g^2 / 2) sum_{p in bdy} Z_p - (1 / g^2) sum_p X_p.
    Initial state |0...0> = zero-electric-flux confining ground state at g^2 -> infty."""
    from qiskit import QuantumCircuit

    deg = {i: 0 for i in range(n_plaq)}
    for u, v in local_edges:
        deg[u] += 1
        deg[v] += 1
    layers = greedy_bipartite_edge_coloring(local_edges)

    qc = QuantumCircuit(n_plaq)
    for _ in range(n_steps):
        # Electric link evolution: exp(+i (g^2 dt / 2) Z_u Z_v) = RZZ(-g^2 * dt)
        for layer in layers:
            for u, v in layer:
                qc.rzz(-g2 * dt, u, v)
        # Boundary link electric energy for plaquettes with degree < 3:
        for p in range(n_plaq):
            bdy_links = max(0, 3 - deg[p])
            if bdy_links > 0:
                qc.rz(-g2 * dt * bdy_links, p)
        # Magnetic plaquette flip evolution: exp(+i (dt / g^2) X_p) = RX(-2 * dt / g^2)
        for p in range(n_plaq):
            qc.rx(-2.0 * dt / g2, p)
    qc.measure_all()
    return qc, len(layers)


def decode_small_gauge_results(result, shots: int, meta: dict) -> dict:
    # --- Decode Exp A (Circuits 0..7, 6 qubits: bstr = q5 q4 q3 q2 q1 q0) ---
    def z_bit(bstr: str, q: int, n_tot: int) -> int:
        return 1 if bstr[n_tot - 1 - q] == "0" else -1

    expA_out = {"vacuum_sector": [], "qqbar_string_sector": []}
    idx = 0
    for sector_key in ("vacuum_sector", "qqbar_string_sector"):
        for k_steps in meta["expA_steps"]:
            cts = result[idx].data.meas.get_counts()
            idx += 1
            g_vL = sum(ct * (z_bit(b, 4, 6) * z_bit(b, 0, 6) * z_bit(b, 3, 6)) for b, ct in cts.items()) / float(shots)
            g_vR = sum(ct * (z_bit(b, 1, 6) * z_bit(b, 2, 6) * z_bit(b, 5, 6)) for b, ct in cts.items()) / float(shots)
            g_vT = sum(ct * (z_bit(b, 0, 6) * z_bit(b, 1, 6)) for b, ct in cts.items()) / float(shots)
            g_vB = sum(ct * (z_bit(b, 2, 6) * z_bit(b, 3, 6)) for b, ct in cts.items()) / float(shots)
            z_end_L = sum(ct * z_bit(b, 4, 6) for b, ct in cts.items()) / float(shots)
            z_end_R = sum(ct * z_bit(b, 5, 6) for b, ct in cts.items()) / float(shots)
            expA_out[sector_key].append({
                "trotter_steps": k_steps,
                "G_vL_star": round(g_vL, 4),
                "G_vR_star": round(g_vR, 4),
                "G_vT_star": round(g_vT, 4),
                "G_vB_star": round(g_vB, 4),
                "endpoint_Z4_Z5": [round(z_end_L, 4), round(z_end_R, 4)],
            })

    # --- Decode Exp B (Circuits 8..15, 4 qubits: bstr = q3 q2 q1 q0) ---
    expB_out = {"strong_confining_g2_2.0": [], "weak_deconfined_g2_0.45": []}
    for key_b, g2_val in (("strong_confining_g2_2.0", meta["expB_g2_strong"]), ("weak_deconfined_g2_0.45", meta["expB_g2_weak"])):
        omega_eff = math.sqrt((g2_val**2) + 1.0 / (g2_val**2))
        for t_val in meta["expB_times"]:
            cts = result[idx].data.meas.get_counts()
            idx += 1
            shortest_string_pop = cts.get("0001", 0) / float(shots)
            detour_bowed_pop = cts.get("1110", 0) / float(shots)
            gauss_valid_frac = (cts.get("0001", 0) + cts.get("1110", 0)) / float(shots)
            # Exact continuum 2-level formula on span{|0001>, |1110>}: H = [[-g^2, -1/g^2], [-1/g^2, +g^2]]
            theory_shortest = 1.0 - ((1.0 / (g2_val**2)) / ((g2_val**2) + 1.0 / (g2_val**2))) * (math.sin(omega_eff * t_val) ** 2)
            expB_out[key_b].append({
                "time": t_val,
                "theory_shortest_flux_tube_prob": round(theory_shortest, 4),
                "exp_shortest_flux_tube_prob": round(shortest_string_pop, 4),
                "exp_bowed_3link_detour_prob": round(detour_bowed_pop, 4),
                "gauss_sector_retention_frac": round(gauss_valid_frac, 4),
            })

    # --- Decode Exp C (Circuits 16..21, 4 qubits: 0++ Glueball Quench & Gap) ---
    g2_c = meta["expC_g2"]
    exact_gap_0pp = 2.0 * math.sqrt(4.0 * (g2_c**2) + 1.0 / (g2_c**2))
    half_gap = 0.5 * exact_gap_0pp
    amp_osc = (1.0 / (g2_c**2)) / (4.0 * (g2_c**2) + 1.0 / (g2_c**2))
    expC_series = []
    for t_val in meta["expC_times"]:
        cts = result[idx].data.meas.get_counts()
        idx += 1
        p0000 = cts.get("0000", 0) / float(shots)
        p1111 = cts.get("1111", 0) / float(shots)
        # Normalized population within the gauge-invariant 0++ subspace {|0000>, |1111>}:
        tot_0pp = max(1e-9, p0000 + p1111)
        p0000_post = p0000 / tot_0pp
        theory_p0000 = 1.0 - amp_osc * (math.sin(half_gap * t_val) ** 2)
        expC_series.append({
            "time": t_val,
            "theory_vac_survival": round(theory_p0000, 4),
            "raw_0000_prob": round(p0000, 4),
            "gauss_projected_0000_prob": round(p0000_post, 4),
            "closed_loop_1111_prob": round(p1111, 4),
            "subspace_0000_plus_1111_frac": round(p0000 + p1111, 4),
        })

    # Exact Suzuki-Trotter Floquet gap at fixed stroboscopic step dt_ref = 0.20:
    dt_ref = 0.20
    cos_half = max(-1.0, min(1.0, math.cos(2.0 * g2_c * dt_ref) * math.cos(dt_ref / g2_c)))
    trotter_floquet_gap = 2.0 * math.acos(cos_half) / dt_ref

    # Fit experimental 0++ oscillation frequency (jointly fitting amplitude & frequency so finite-dt amplitude shift doesn't bias omega):
    best_gap = 0.0
    best_amp = 0.0
    best_mse = 1e9
    t_arr = np.array([row["time"] for row in expC_series], dtype=np.float64)
    y_arr = np.array([row["gauss_projected_0000_prob"] for row in expC_series], dtype=np.float64)
    for cand_gap in np.linspace(1.5, 6.5, 5001):
        s2 = np.sin(0.5 * cand_gap * t_arr) ** 2
        denom = float(np.dot(s2, s2))
        cand_amp = float(np.clip(np.dot(1.0 - y_arr, s2) / max(1e-12, denom), 0.05, 1.0))
        mse = float(np.mean((y_arr - (1.0 - cand_amp * s2)) ** 2))
        if mse < best_mse:
            best_mse = mse
            best_gap = float(cand_gap)
            best_amp = cand_amp

    return {
        "expA_gauss_law_superselection": expA_out,
        "expB_confining_vs_deconfined_flux_string": expB_out,
        "expC_0pp_glueball_quench_and_mass_gap": {
            "coupling_g2": g2_c,
            "exact_continuum_0pp_mass_gap": round(exact_gap_0pp, 4),
            "exact_trotter_floquet_0pp_gap": round(trotter_floquet_gap, 4),
            "hardware_fitted_0pp_mass_gap": round(best_gap, 4),
            "hardware_fitted_osc_amplitude": round(best_amp, 4),
            "relative_error_vs_trotter_pct": round(100.0 * abs(best_gap - trotter_floquet_gap) / trotter_floquet_gap, 2),
            "relative_error_vs_continuum_pct": round(100.0 * abs(best_gap - exact_gap_0pp) / exact_gap_0pp, 2),
            "time_series": expC_series,
        },
    }


def decode_60q_dual_ks(counts: dict[str, int], shots: int, n_plaq: int, local_edges: list[tuple[int, int]], g2: float, isa_qc) -> dict:
    link_satisfied = []
    for u, v in local_edges:
        iu, iv = n_plaq - 1 - u, n_plaq - 1 - v
        # Electric link operator E_uv = (1 - Z_u Z_v)/2 -> zero electric flux iff Z_u == Z_v!
        zero_flux_prob = sum(ct for b, ct in counts.items() if b[iu] == b[iv]) / float(shots)
        link_satisfied.append(zero_flux_prob)
    mean_zero_elec_flux = float(np.mean(link_satisfied))
    mean_elec_link_zz = 2.0 * mean_zero_elec_flux - 1.0
    plaq_flip_density = sum(ct * (b.count("1") / float(n_plaq)) for b, ct in counts.items()) / float(shots)
    return {
        "n_plaquettes_qubits": n_plaq,
        "n_heavy_hex_gauge_links": len(local_edges),
        "hilbert_dim_log10": round(n_plaq * math.log10(2.0), 2),
        "classical_statevector_ram_equivalent_EB": round((2.0**n_plaq) * 16.0 / (1024.0**6), 2),
        "coupling_g2": g2,
        "transpiled_2qubit_gate_count": sum(1 for instr in isa_qc.data if len(instr.qubits) == 2),
        "transpiled_2qubit_gate_depth": isa_qc.depth(lambda instr: len(instr.qubits) == 2),
        "mean_zero_electric_flux_link_frac": round(mean_zero_elec_flux, 4),
        "mean_shared_link_ZZ_correlator": round(mean_elec_link_zz, 4),
        "dual_vortex_excitation_density": round(plaq_flip_density, 4),
    }


def run_ibm_hardware(token: str, instance: str = "", backend_name: str = "ibm_fez", n_plaq: int = 60, shots: int = 2048) -> dict:
    from qiskit.transpiler.preset_passmanagers import generate_preset_pass_manager
    from qiskit_ibm_runtime import QiskitRuntimeService, SamplerV2

    kwargs = {"channel": "ibm_quantum_platform", "token": token}
    if instance:
        kwargs["instance"] = instance
    else:
        kwargs["plans_preference"] = ["open"]
    service = QiskitRuntimeService(**kwargs)
    backend = service.backend(backend_name) if backend_name else service.least_busy(operational=True, simulator=False, min_num_qubits=127)
    print(f"[IBM Quantum YM268] Connected -> {backend.name} ({backend.num_qubits} qubits, pending_jobs={backend.status().pending_jobs})", flush=True)

    small_circuits, meta = build_small_gauge_circuits()
    pm_small = generate_preset_pass_manager(backend=backend, optimization_level=3)
    isa_small = pm_small.run(small_circuits)

    # Build Zero-SWAP 60-Qubit Heavy-Hex Dual-Plaquette Kogut-Susskind Circuits (Strong g^2=2.2 vs Weak g^2=0.40)!
    cmap_edges = list(backend.coupling_map.get_edges())
    patch_nodes, induced_phys_edges = build_connected_patch(cmap_edges, backend.num_qubits, n_plaq)
    phys_to_local = {phys: idx for idx, phys in enumerate(patch_nodes)}
    local_edges = [(phys_to_local[u], phys_to_local[v]) for u, v in induced_phys_edges]

    dual_specs = [("confining_strong_g2_2.2", 2.2), ("deconfined_weak_g2_0.40", 0.40)]
    isa_dual = []
    for label, g2_val in dual_specs:
        qc_d, n_edge_colors = build_dual_plaquette_ks_circuit(n_plaq, local_edges, g2=g2_val, dt=0.25, n_steps=3)
        pm_d = generate_preset_pass_manager(backend=backend, optimization_level=1, initial_layout=patch_nodes)
        isa_d = pm_d.run(qc_d)
        isa_dual.append((label, g2_val, isa_d, n_edge_colors))
        print(
            f"[IBM Quantum YM268] {n_plaq}q Heavy-Hex KS ({label}): links={len(local_edges)}, edge-colors={n_edge_colors}, "
            f"2Q-gates={sum(1 for instr in isa_d.data if len(instr.qubits) == 2)}, 2Q-depth={isa_d.depth(lambda instr: len(instr.qubits) == 2)}",
            flush=True,
        )

    all_isa = isa_small + [item[2] for item in isa_dual]
    sampler = SamplerV2(mode=backend)
    t0 = time.perf_counter()
    job = sampler.run(all_isa, shots=shots)
    job_id = job.job_id()
    print(f"[IBM Quantum YM268] Submitted live hardware job_id={job_id} on {backend.name} ({len(all_isa)} circuits x {shots} shots). Waiting...", flush=True)
    result = job.result()
    wall_s = time.perf_counter() - t0

    decoded_small = decode_small_gauge_results(result, shots, meta)
    base_d = len(isa_small)
    expD = {}
    for offset, (label, g2_val, isa_d, n_edge_colors) in enumerate(isa_dual):
        cts_d = result[base_d + offset].data.meas.get_counts()
        expD[label] = decode_60q_dual_ks(cts_d, shots, n_plaq, local_edges, g2_val, isa_d)
        expD[label]["konig_heavy_hex_edge_colors"] = n_edge_colors

    time.sleep(1.5)
    qpu_sec = None
    try:
        m = service.job(job_id).metrics()
        if isinstance(m, dict):
            qpu_sec = m.get("usage", {}).get("qpu_charge_time_seconds") or m.get("usage", {}).get("quantum_seconds")
    except Exception:
        pass

    return {
        "probe": "YM268_Kogut_Susskind_Lattice_Gauge_Heavy_Hex_IBM_Heron",
        "backend": backend.name,
        "num_qubits_device": backend.num_qubits,
        "job_id": job_id,
        "qpu_charge_time_seconds": qpu_sec,
        "wall_clock_seconds": round(wall_s, 2),
        "total_circuits": len(all_isa),
        "shots_per_circuit": shots,
        **decoded_small,
        "expD_60qubit_heavy_hex_dual_kogut_susskind": expD,
    }


def main():
    parser = argparse.ArgumentParser(description="YM268 Kogut-Susskind Lattice Gauge Hardware Runner")
    parser.add_argument("--preflight", action="store_true", help="Run exact local StatevectorSampler preflight")
    parser.add_argument("--run-ibm", action="store_true", help="Submit 24-circuit KS lattice gauge batch to IBM QPU")
    parser.add_argument("--backend", type=str, default="ibm_fez", help="IBM Quantum backend name")
    parser.add_argument("--n-plaq", type=int, default=60, help="Number of heavy-hex dual plaquette qubits")
    parser.add_argument("--shots", type=int, default=2048, help="Shots per circuit")
    args = parser.parse_args()

    if args.preflight or not args.run_ibm:
        from qiskit.primitives import StatevectorSampler
        circuits, meta = build_small_gauge_circuits()
        sv = StatevectorSampler(seed=2026)
        res = sv.run(circuits, shots=16384).result()
        dec = decode_small_gauge_results(res, 16384, meta)
        print(json.dumps(dec, indent=2))
        assert all(abs(r["G_vL_star"] - 1.0) < 1e-12 for r in dec["expA_gauss_law_superselection"]["vacuum_sector"])
        assert all(abs(r["endpoint_Z4_Z5"][0] - (-1.0)) < 1e-12 for r in dec["expA_gauss_law_superselection"]["qqbar_string_sector"])
        assert dec["expC_0pp_glueball_quench_and_mass_gap"]["relative_error_vs_trotter_pct"] < 3.0
        print("PREFLIGHT_YM268_EXACT_PASS")
        if not args.run_ibm:
            return

    tok, inst = load_ibm_credentials()
    if not tok:
        raise RuntimeError("Missing IBM_QUANTUM_TOKEN in ~/.env")
    receipt = run_ibm_hardware(tok, inst, backend_name=args.backend, n_plaq=args.n_plaq, shots=args.shots)
    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym268_kogut_susskind_heavy_hex_ibm_fez.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(json.dumps(receipt, indent=2))


if __name__ == "__main__":
    main()
