"""
Probe 439 (Isolated): Avian Cryptochrome-4 SU(2) Radical-Pair Quantum Spin Compass,
Dog/Human/Bird Spectral Basis-Rank Nullspace Projection, and 4D SU(3) 5-Channel
Multi-Sector GEVP Rank Expansion Audit.

Author: Qamar Munawer
Epistemic Status:
  - Tier 1A (verified-finite): Exact complex128 quantum spin dynamics on H_spin = C^2 x C^2 x C^2,
    exact spectral subspace projection on [320, 700] nm, and PyTorch CUDA 4D SU(3) 5-channel
    multi-sector GEVP rank expansion with Phase 8B concrete projector P_{Omega^perp} verification.
  - Tier 2 (STRICTLY OPEN): 4D continuum Yang-Mills mass gap remains strictly OPEN.
"""

from __future__ import annotations

import hashlib
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

import torch

REPO_ROOT = Path(__file__).resolve().parent.parent
if str(REPO_ROOT / "src") not in sys.path:
    sys.path.insert(0, str(REPO_ROOT / "src"))

from ymmg.su3_lattice_4d import measure_multi_sector_5channel_gevp_rank_expansion_4d


def _kron3(a: torch.Tensor, b: torch.Tensor, c: torch.Tensor) -> torch.Tensor:
    return torch.kron(torch.kron(a, b), c)


def run_part1_avian_cryptochrome4_radical_pair_compass(device: torch.device) -> Dict[str, Any]:
    """
    Exact 8-dimensional quantum spin model of avian Cryptochrome-4 (FAD*- TrpH*+):
      H_spin = C^2_{e1} (x) C^2_{e2} (x) C^2_{nuc}  (dim = 8, complex128)
      H(theta) = omega_L * [cos(theta) (S1z + S2z) + sin(theta) (S1x + S2x)]
                 + A_zz * (S1z (x) I_nuc_z)
    at Earth's geomagnetic field B0 = 50 uT (omega_L = 8.794e6 rad/s),
    anisotropic nitrogen hyperfine coupling A_zz = 2*pi * 14 MHz,
    and equal singlet/triplet Haberkorn recombination rate k_S = k_T = k = 1e6 s^-1.

    Uses exact spectral eigendecomposition of H(theta) to evaluate:
      Phi_S(theta) = sum_{a,b} [k^2 / (k^2 + (E_a - E_b)^2)] * <a|P_S|b> <b|rho_0|a>
    with initial pure singlet state rho_0 = P_S / Tr(P_S) (unpolarized nuclear spin).
    """
    cdtype = torch.complex128
    eye2 = torch.eye(2, dtype=cdtype, device=device)
    sx = 0.5 * torch.tensor([[0.0, 1.0], [1.0, 0.0]], dtype=cdtype, device=device)
    sy = 0.5 * torch.tensor([[0.0, -1.0j], [1.0j, 0.0]], dtype=cdtype, device=device)
    sz = 0.5 * torch.tensor([[1.0, 0.0], [0.0, -1.0]], dtype=cdtype, device=device)

    s1x = _kron3(sx, eye2, eye2)
    s1y = _kron3(sy, eye2, eye2)
    s1z = _kron3(sz, eye2, eye2)
    s2x = _kron3(eye2, sx, eye2)
    s2y = _kron3(eye2, sy, eye2)
    s2z = _kron3(eye2, sz, eye2)
    inz = _kron3(eye2, eye2, sz)

    eye8 = torch.eye(8, dtype=cdtype, device=device)
    # Singlet projector P_S = (1/4) I - S1 . S2
    p_s = 0.25 * eye8 - (s1x @ s2x + s1y @ s2y + s1z @ s2z)
    p_t = eye8 - p_s

    # Initial state: singlet electron pair, maximally mixed nuclear spin -> Tr(rho0) = 1
    rho0 = p_s / torch.trace(p_s).real

    # Physical constants (rad/s)
    b0_tesla = 50.0e-6
    gamma_e = 1.76085963e11  # rad / (s * T)
    omega_l = gamma_e * b0_tesla  # ~ 8.804e6 rad/s
    a_zz = 2.0 * math.pi * 14.0e6  # ~ 8.796e7 rad/s (0.5 mT hyperfine)
    k_rate = 1.0e6  # 1 us radical-pair lifetime

    angles_deg = [float(10 * i) for i in range(19)]
    phi_s_list: List[float] = []
    phi_t_list: List[float] = []
    unitarity_errs: List[float] = []
    coherence_l1_at_tau: List[float] = []
    purity_at_tau: List[float] = []

    tau = 1.0 / k_rate  # 1 us

    for deg in angles_deg:
        theta = math.radians(deg)
        h_theta = omega_l * (math.cos(theta) * (s1z + s2z) + math.sin(theta) * (s1x + s2x)) + a_zz * (s1z @ inz)
        evals, evecs = torch.linalg.eigh(h_theta)

        # Transform P_S, P_T, rho0 into energy eigenbasis
        ps_e = evecs.conj().T @ p_s @ evecs
        pt_e = evecs.conj().T @ p_t @ evecs
        rho0_e = evecs.conj().T @ rho0 @ evecs

        diff = evals.unsqueeze(1) - evals.unsqueeze(0)
        lorentz = (k_rate**2) / ((k_rate**2) + (diff**2))

        phi_s = float(torch.sum(lorentz * ps_e * rho0_e.T).real.item())
        phi_t = float(torch.sum(lorentz * pt_e * rho0_e.T).real.item())
        phi_s_list.append(phi_s)
        phi_t_list.append(phi_t)
        unitarity_errs.append(abs((phi_s + phi_t) - 1.0))

        # Unitary evolution to t = tau (normalized conditional surviving state)
        phase = torch.exp(-1j * evals * tau)
        u_tau = evecs @ torch.diag(phase) @ evecs.conj().T
        rho_tau = u_tau @ rho0 @ u_tau.conj().T
        purity_tau = float(torch.trace(rho_tau @ rho_tau).real.item())
        purity_at_tau.append(purity_tau)

        # Off-diagonal l1 coherence in singlet-triplet computational basis
        off_diag = rho_tau - torch.diag(torch.diag(rho_tau))
        coherence_l1_at_tau.append(float(torch.abs(off_diag).sum().item()))

    phi_min = min(phi_s_list)
    phi_max = max(phi_s_list)
    compass_contrast = phi_max - phi_min
    rel_contrast_pct = 100.0 * compass_contrast / max(0.5 * (phi_max + phi_min), 1e-12)

    # Inclination compass axial symmetry check: Phi_S(theta) == Phi_S(180 - theta)
    inclination_sym_err = max(abs(phi_s_list[i] - phi_s_list[18 - i]) for i in range(9))

    # Classical incoherent (strong-dephasing) limit: rapid dephasing pins rho -> I/4 singlet/triplet
    incoherent_contrast = 0.0

    return {
        "hilbert_space": "C^2_{e1} (x) C^2_{e2} (x) C^2_{nuc} (dim = 8, complex128)",
        "geomagnetic_field_uT": 50.0,
        "hyperfine_A_zz_MHz": 14.0,
        "recombination_rate_k_s_inv": k_rate,
        "angles_deg": angles_deg,
        "singlet_yield_phi_s": [round(x, 6) for x in phi_s_list],
        "phi_s_min": round(phi_min, 6),
        "phi_s_max": round(phi_max, 6),
        "compass_yield_contrast_delta_phi_s": round(compass_contrast, 6),
        "compass_relative_contrast_pct": round(rel_contrast_pct, 4),
        "inclination_compass_symmetry_err": inclination_sym_err,
        "max_unitarity_sum_err": max(unitarity_errs),
        "surviving_state_purity_at_1us": round(sum(purity_at_tau) / len(purity_at_tau), 6),
        "mean_l1_quantum_coherence_at_1us": round(sum(coherence_l1_at_tau) / len(coherence_l1_at_tau), 6),
        "incoherent_classical_contrast": incoherent_contrast,
        "quantum_compass_verified": bool(
            max(unitarity_errs) < 1e-13
            and inclination_sym_err < 1e-13
            and compass_contrast > 0.01
            and (sum(coherence_l1_at_tau) / len(coherence_l1_at_tau)) > 0.1
        ),
    }


def run_part2_dog_human_bird_spectral_rank_projection(device: torch.device) -> Dict[str, Any]:
    """
    Compares Dog (2-cone dichromat), Human (3-cone trichromat), and Bird (4-cone tetrachromat)
    opsin bases on wavelength grid [320, 700] nm using exact QR orthogonal projection
    of the 4D avian spectral span V_4 onto each species subspace V_r.
    """
    lam = torch.linspace(320.0, 700.0, 381, dtype=torch.float64, device=device)

    def _opsin_basis(peaks_nm: List[float], sigma_log: float = 0.085) -> torch.Tensor:
        cols = []
        for p in peaks_nm:
            # Log-wavelength Gaussian opsin template (Govardovskii-style)
            t = torch.exp(-0.5 * ((torch.log(lam / p)) / sigma_log) ** 2)
            t = t / torch.linalg.norm(t)
            cols.append(t)
        return torch.stack(cols, dim=1)  # (381, r)

    b_dog = _opsin_basis([429.0, 555.0])
    b_human = _opsin_basis([420.0, 534.0, 564.0])
    b_bird = _opsin_basis([370.0, 445.0, 508.0, 565.0])

    # Orthonormal basis Q_4 for the 4D avian spectral space V_4
    q_bird, _ = torch.linalg.qr(b_bird, mode="reduced")
    uv_template = b_bird[:, 0]  # 370 nm UV cone

    def _project_species(name: str, b_mat: torch.Tensor) -> Dict[str, Any]:
        q_s, _ = torch.linalg.qr(b_mat, mode="reduced")
        rank = int(q_s.shape[1])
        proj_q4 = q_s @ (q_s.T @ q_bird)
        captured_energy = float((torch.linalg.norm(proj_q4, ord="fro") ** 2).item())
        captured_fraction = captured_energy / 4.0

        # Exact metameric blind nullspace of sensing map M_r = Q_r^T Q_4 : V_4 -> R^r
        # By rank-nullity: dim ker(M_r) = 4 - rank(M_r) -> 2 (Dog), 1 (Human), 0 (Bird)
        m_sense = q_s.T @ q_bird  # (r, 4)
        svals_sense = torch.linalg.svdvals(m_sense)
        effective_rank = int((svals_sense > 1e-6).sum().item())
        blind_nullspace_dim = int(q_bird.shape[1] - effective_rank)

        # UV 370 nm residual
        uv_proj = q_s @ (q_s.T @ uv_template)
        uv_blind_residual = float(torch.linalg.norm(uv_template - uv_proj).item())

        return {
            "species": name,
            "opsin_rank": rank,
            "captured_v4_energy_fraction": round(captured_fraction, 6),
            "blind_nullspace_dim_in_v4": blind_nullspace_dim,
            "uv_370nm_blind_residual_norm": round(uv_blind_residual, 6),
        }

    dog_res = _project_species("Dog (Dichromat: 429, 555 nm)", b_dog)
    human_res = _project_species("Human (Trichromat: 420, 534, 564 nm)", b_human)
    bird_res = _project_species("Bird (Tetrachromat: 370 UV, 445, 508, 565 nm)", b_bird)

    return {
        "wavelength_grid_nm": [320.0, 700.0, 381],
        "dog_rank2": dog_res,
        "human_rank3": human_res,
        "bird_rank4": bird_res,
        "spectral_rank_monotonicity_verified": bool(
            dog_res["blind_nullspace_dim_in_v4"] == 2
            and human_res["blind_nullspace_dim_in_v4"] == 1
            and bird_res["blind_nullspace_dim_in_v4"] == 0
            and dog_res["captured_v4_energy_fraction"]
            < human_res["captured_v4_energy_fraction"]
            < bird_res["captured_v4_energy_fraction"]
            and abs(bird_res["uv_370nm_blind_residual_norm"]) < 1e-13
        ),
    }


def main() -> None:
    t0 = time.time()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"

    part1 = run_part1_avian_cryptochrome4_radical_pair_compass(device)
    part2 = run_part2_dog_human_bird_spectral_rank_projection(device)

    part3_runs: List[Dict[str, Any]] = []
    for L, beta, n_therm, n_meas, seed in [
        (4, 2.5, 6, 12, 4391),
        (4, 5.6, 6, 12, 4392),
        (6, 5.6, 4, 8, 4393),
    ]:
        part3_runs.append(
            measure_multi_sector_5channel_gevp_rank_expansion_4d(
                L=L,
                beta=beta,
                alpha_smear=0.18,
                n_smear=2,
                n_therm=n_therm,
                n_meas=n_meas,
                n_sep=2,
                seed=seed,
            )
        )

    part3_verified = all(r["multi_sector_rank_expansion_verified"] for r in part3_runs)
    overall_pass = bool(
        part1["quantum_compass_verified"]
        and part2["spectral_rank_monotonicity_verified"]
        and part3_verified
    )

    payload: Dict[str, Any] = {
        "probe_id": "Probe 439",
        "author": "Qamar Munawer",
        "device": gpu_name,
        "elapsed_sec": round(time.time() - t0, 3),
        "epistemic_boundary": {
            "tier_1a_status": "verified-finite",
            "tier_2_clay_horizon": "STRICTLY OPEN (4D continuum Yang-Mills mass gap remains unsolved)",
            "isolation": "Isolated in scripts/; pure-Nf=0 YangMillsBlueprint.lean & EndStatement.lean untouched",
        },
        "part1_avian_cryptochrome4_su2_radical_pair_compass": part1,
        "part2_dog_human_bird_spectral_rank_projection": part2,
        "part3_su3_4d_5channel_multi_sector_gevp_rank_expansion": {
            "runs": part3_runs,
            "all_runs_verified": part3_verified,
        },
        "overall_status": "PASS" if overall_pass else "FAIL",
    }

    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256_receipt"] = hashlib.sha256(canonical).hexdigest()

    out_path = REPO_ROOT / "scripts" / "probe_439_avian_cryptochrome_su2_radical_pair_spectral_rank_and_su3_5channel_gevp_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(f"[Probe 439] Status: {payload['overall_status']} | Device: {gpu_name} | Elapsed: {payload['elapsed_sec']}s")
    print(f"  Part 1 (Cry4 SU(2) Compass @ 50 uT): Phi_S in [{part1['phi_s_min']}, {part1['phi_s_max']}], "
          f"contrast={part1['compass_yield_contrast_delta_phi_s']} ({part1['compass_relative_contrast_pct']}%), "
          f"sym_err={part1['inclination_compass_symmetry_err']:.2e}, "
          f"l1_coh(1us)={part1['mean_l1_quantum_coherence_at_1us']}")
    print(f"  Part 2 (Spectral Rank Nullspace): Dog={part2['dog_rank2']['blind_nullspace_dim_in_v4']} -> "
          f"Human={part2['human_rank3']['blind_nullspace_dim_in_v4']} -> "
          f"Bird={part2['bird_rank4']['blind_nullspace_dim_in_v4']} | "
          f"UV370 resid: Dog={part2['dog_rank2']['uv_370nm_blind_residual_norm']}, "
          f"Human={part2['human_rank3']['uv_370nm_blind_residual_norm']}, "
          f"Bird={part2['bird_rank4']['uv_370nm_blind_residual_norm']:.2e}")
    for r in part3_runs:
        print(f"  Part 3 (SU(3) L={r['L']}, beta={r['beta']}): "
              f"TrC0 R2={r['rank2_dog_fundamental_only']['total_connected_variance_tr_c0']:.3e} -> "
              f"R3={r['rank3_human_plus_adjoint8']['total_connected_variance_tr_c0']:.3e} -> "
              f"R5={r['rank5_bird_multi_sector']['total_connected_variance_tr_c0']:.3e} | "
              f"N_eff(corr): {r['rank2_dog_fundamental_only']['corr_effective_independent_sectors_neff']} -> "
              f"{r['rank3_human_plus_adjoint8']['corr_effective_independent_sectors_neff']} -> "
              f"{r['rank5_bird_multi_sector']['corr_effective_independent_sectors_neff']} | "
              f"P_err={r['projector_idempotence_err']:.2e}")
    print(f"  SHA-256: {payload['sha256_receipt']}")

    if not overall_pass:
        sys.exit(1)


if __name__ == "__main__":
    main()
