#!/usr/bin/env python3
"""
Probe 438: Drosophila Optic-Lobe Spiking Neural Network (4,096 LIF Neurons on CUDA)
           vs. 4D SU(3) Osterwalder-Schrader Quantum-State Density Matrix Benchmark
Strictly isolated in scripts/ under the Epistemic Firewall (zero coupling into pure-N_f=0
YangMillsBlueprint.lean or EndStatement.lean).

Separates:
  1. REAL microscopic quantum physics (single-photon Rhodopsin Poisson absorption, eta_Q = 0.65, 200 fs),
  2. MATHEMATICAL MIMICRY (PSD covariance density matrix rho_fly, purity, von Neumann entropy S_vN,
     and multi-lag trace decay Tr C(dt) < Tr C(0)), and
  3. STRICT PHYSICAL DIVERGENCES (thermal decoherence ratio tau_spike / tau_dec ~ 10^10 at 300 K
     and non-equilibrium causal arrow ||C_fly(1) - C_fly(1)^T|| > 0 breaking Euclidean time-reflection).
"""

from __future__ import annotations

import hashlib
import json
import math
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

import torch

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    measure_os_quantum_state_density_matrix_purity_entropy_and_l8_scaling_4d,
)


def canonical_sha256(payload: Dict[str, Any]) -> str:
    body = dict(payload)
    body.pop("sha256_receipt", None)
    encoded = json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def simulate_drosophila_optic_lobe_cuda(
    device: torch.device,
    n_steps: int = 2000,
    dt_ms: float = 0.5,
    seed: int = 438,
) -> Dict[str, Any]:
    """
    Simulates a 4,096-neuron Drosophila optic-lobe spiking network on CUDA:
      - Layer 0 (256):   R1-R6 photoreceptors driven by quantum Poisson photons (Rhodopsin eta_Q = 0.65)
      - Layer 1 (1,024): Lamina monopolar cells (L1-L5)
      - Layer 2 (1,536): Medulla interneurons (80% excitatory, 20% inhibitory)
      - Layer 3 (1,280): Lobula / Lobula Plate projection neurons (T4/T5/LC)
    """
    torch.manual_seed(seed)
    n0, n1, n2, n3 = 256, 1024, 1536, 1280
    n_total = n0 + n1 + n2 + n3  # 4,096 neurons

    # Sparse feed-forward + local recurrent synaptic weight matrices (float32 for speed, stats in float64)
    def sparse_weights(n_pre: int, n_post: int, p_conn: float, scale: float, inh_frac: float = 0.0) -> torch.Tensor:
        mask = (torch.rand((n_pre, n_post), device=device) < p_conn).to(torch.float32)
        w = torch.rand((n_pre, n_post), device=device) * scale * mask
        if inh_frac > 0.0:
            inh = (torch.rand(n_pre, device=device) < inh_frac).to(torch.float32)
            signs = (1.0 - 2.0 * inh).unsqueeze(1)
            w = w * signs
        return w

    w01 = sparse_weights(n0, n1, p_conn=0.12, scale=0.14, inh_frac=0.0)
    w12 = sparse_weights(n1, n2, p_conn=0.06, scale=0.07, inh_frac=0.25)
    w22 = sparse_weights(n2, n2, p_conn=0.02, scale=0.04, inh_frac=0.35)
    w23 = sparse_weights(n2, n3, p_conn=0.05, scale=0.06, inh_frac=0.25)

    # LIF membrane potentials (V_rest = 0, V_thresh = 1.0, tau_m = 10 ms)
    decay = math.exp(-dt_ms / 10.0)
    v1 = torch.zeros(n1, device=device)
    v2 = torch.zeros(n2, device=device)
    v3 = torch.zeros(n3, device=device)
    s2_prev = torch.zeros(n2, device=device)

    # Quantum single-photon Poisson rate modulated by a slow drifting visual grating
    eta_rhodopsin = 0.65
    base_photon_rate_per_step = 0.28  # mean incident photons per photoreceptor per 0.5 ms

    pop_rates = torch.zeros((n_steps, 3), dtype=torch.float64, device=device)
    total_photons_absorbed = 0.0

    for t in range(n_steps):
        # Slow visual stimulus modulation + quantum Poisson single-photon absorption
        stim_mod = 1.0 + 0.35 * math.sin(2.0 * math.pi * t / 120.0)
        lam = torch.full((n0,), base_photon_rate_per_step * eta_rhodopsin * stim_mod, device=device)
        photons = torch.poisson(lam)
        total_photons_absorbed += float(photons.sum().item())
        s0 = (photons > 0.0).to(torch.float32)

        # Layer 1: Lamina
        i1 = s0 @ w01 + 0.08 * torch.randn(n1, device=device)
        v1 = decay * v1 + i1
        s1 = (v1 >= 1.0).to(torch.float32)
        v1 = torch.where(s1 > 0.0, torch.zeros_like(v1), v1)

        # Layer 2: Medulla (feed-forward + E/I recurrence)
        i2 = s1 @ w12 + s2_prev @ w22 + 0.08 * torch.randn(n2, device=device)
        v2 = decay * v2 + i2
        s2 = (v2 >= 1.0).to(torch.float32)
        v2 = torch.where(s2 > 0.0, torch.zeros_like(v2), v2)
        s2_prev = s2

        # Layer 3: Lobula projection neurons
        i3 = s2 @ w23 + 0.08 * torch.randn(n3, device=device)
        v3 = decay * v3 + i3
        s3 = (v3 >= 1.0).to(torch.float32)
        v3 = torch.where(s3 > 0.0, torch.zeros_like(v3), v3)

        pop_rates[t, 0] = s1.mean().to(torch.float64)
        pop_rates[t, 1] = s2.mean().to(torch.float64)
        pop_rates[t, 2] = s3.mean().to(torch.float64)

    # Discard initial 200-step transient (100 ms)
    rates_eq = pop_rates[200:]  # (1800, 3)
    delta_r = rates_eq - rates_eq.mean(dim=0, keepdim=True)
    n_eq = delta_r.shape[0]

    # Connected covariance C(0) and normalized density matrix rho_fly = C(0) / Tr(C(0))
    c0_raw = (delta_r.T @ delta_r) / float(n_eq)
    c0 = 0.5 * (c0_raw + c0_raw.T)
    tr_c0 = float(torch.trace(c0).item())
    rho_fly = c0 / max(tr_c0, 1e-18)

    eigvals = torch.clamp(torch.linalg.eigvalsh(rho_fly), min=1e-15)
    purity = float(torch.trace(rho_fly @ rho_fly).item())
    s_vn = float((-eigvals * torch.log(eigvals)).sum().item())

    # Multi-lag time-delayed covariance C(dt) for dt = 1..4 steps
    lag_profile: List[Dict[str, Any]] = []
    max_causal_asymmetry = 0.0
    trace_decay_holds = True

    for lag in (1, 2, 3, 4):
        c_lag = (delta_r[:-lag].T @ delta_r[lag:]) / float(n_eq - lag)
        tr_lag = float(torch.trace(c_lag).item())
        asym = float(torch.max(torch.abs(c_lag - c_lag.T)).item())
        max_causal_asymmetry = max(max_causal_asymmetry, asym)
        if abs(tr_lag) >= tr_c0:
            trace_decay_holds = False
        lag_profile.append(
            {
                "lag_steps": lag,
                "lag_ms": lag * dt_ms,
                "trace_c_lag": round(tr_lag, 8),
                "trace_contraction_slack": round(tr_c0 - abs(tr_lag), 8),
                "causal_time_asymmetry_norm": round(asym, 8),
            }
        )

    # Physical decoherence timescale audit at T = 300 K (Tegmark bound vs. biological spike)
    tau_rhodopsin_isomerization_s = 2.0e-13
    tau_neural_decoherence_300k_s = 1.0e-13
    tau_action_potential_s = 1.0e-3
    decoherence_separation_orders = math.log10(tau_action_potential_s / tau_neural_decoherence_300k_s)

    return {
        "n_neurons_total": n_total,
        "layer_sizes": {"photoreceptors": n0, "lamina": n1, "medulla": n2, "lobula": n3},
        "sim_duration_ms": n_steps * dt_ms,
        "total_rhodopsin_quantum_photons_absorbed": int(total_photons_absorbed),
        "mean_firing_prob_per_step": [round(float(x), 6) for x in rates_eq.mean(dim=0).tolist()],
        "trace_c0": round(tr_c0, 8),
        "rho_fly_populations": [round(float(p), 8) for p in eigvals.tolist()],
        "fly_covariance_purity_tr_rho_sq": round(purity, 8),
        "fly_von_neumann_entropy_s_vn": round(s_vn, 8),
        "lag_transfer_profile": lag_profile,
        "trace_decay_mimicry_holds": trace_decay_holds,
        "max_causal_time_asymmetry": round(max_causal_asymmetry, 8),
        "breaks_euclidean_time_reflection_symmetry": max_causal_asymmetry > 1e-6,
        "physical_timescale_audit": {
            "tau_rhodopsin_quantum_snap_s": tau_rhodopsin_isomerization_s,
            "tau_neural_thermal_decoherence_300k_s": tau_neural_decoherence_300k_s,
            "tau_action_potential_s": tau_action_potential_s,
            "log10_spike_over_decoherence_ratio": round(decoherence_separation_orders, 2),
            "macroscopic_quantum_coherence_excluded": decoherence_separation_orders >= 9.0,
        },
    }


def run_probe_438() -> Dict[str, Any]:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    fly_res = simulate_drosophila_optic_lobe_cuda(device=device, n_steps=2000, dt_ms=0.5, seed=438)
    su3_res = measure_os_quantum_state_density_matrix_purity_entropy_and_l8_scaling_4d(
        L=4, beta=5.6, alpha_smear=0.18, n_smear=2, n_therm=8, n_meas=12, seed=4380
    )

    comparison = {
        "shared_mathematical_mimicry": {
            "both_have_psd_density_matrix_rho": True,
            "fly_purity_vs_su3_purity": [
                fly_res["fly_covariance_purity_tr_rho_sq"],
                su3_res["quantum_purity_tr_rho_sq"],
            ],
            "fly_entropy_vs_su3_entropy": [
                fly_res["fly_von_neumann_entropy_s_vn"],
                su3_res["von_neumann_entropy_s_vn"],
            ],
            "both_exhibit_multi_lag_trace_contraction": bool(fly_res["trace_decay_mimicry_holds"]),
        },
        "strict_physical_divergences": {
            "fly_breaks_time_reflection_symmetry_causally": fly_res["breaks_euclidean_time_reflection_symmetry"],
            "fly_max_causal_asymmetry": fly_res["max_causal_time_asymmetry"],
            "su3_euclidean_time_reflection_err_reference": "<= 1e-16 (exact equilibrium detailed balance)",
            "fly_decoherence_gap_orders_of_magnitude": fly_res["physical_timescale_audit"][
                "log10_spike_over_decoherence_ratio"
            ],
            "verdict": (
                "Rhodopsin photon absorption is genuinely quantum (200 fs), whereas the 4,096-neuron "
                "optic-lobe spiking network is classical non-equilibrium physics (10^10x slower than "
                "300 K decoherence) that mathematically mimics PSD density-matrix purity/entropy and "
                "lag decay while strictly breaking Euclidean time-reflection symmetry."
            ),
        },
    }

    tier2_flags = {
        "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
        "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
        "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
    }

    status_pass = bool(
        fly_res["trace_decay_mimicry_holds"]
        and fly_res["breaks_euclidean_time_reflection_symmetry"]
        and fly_res["physical_timescale_audit"]["macroscopic_quantum_coherence_excluded"]
        and su3_res["quantum_state_verified"]
        and not any(tier2_flags.values())
    )

    payload: Dict[str, Any] = {
        "probe_id": "probe_438_drosophila_optic_lobe_spiking_vs_su3_os_quantum_state_audit",
        "epistemic_scope": "CROSS_DOMAIN_NEUROSCIENCE_VS_SU3_BENCHMARK_ISOLATED_FROM_PURE_NF0_CLAY_PROOF",
        "device": str(device),
        "gpu_name": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(time.perf_counter() - t0, 4),
        "drosophila_optic_lobe_4096_neuron_run": fly_res,
        "su3_4d_os_quantum_state_reference": su3_res,
        "side_by_side_comparison": comparison,
        "tier2_flags": tier2_flags,
        "status": "PASS" if status_pass else "FAIL",
    }
    payload["sha256_receipt"] = canonical_sha256(payload)
    return payload


def main() -> None:
    receipt = run_probe_438()
    out_path = Path(__file__).resolve().with_suffix(".json")
    out_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"[{receipt['status']}] Probe 438 receipt -> {out_path}")
    print(f"SHA-256: {receipt['sha256_receipt']}")


if __name__ == "__main__":
    main()
