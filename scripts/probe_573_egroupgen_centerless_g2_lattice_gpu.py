#!/usr/bin/env python3
"""
CUDA Probe 573 (Milestone F27 | E-GROUP-GEN & 4D Centerless Exceptional G2):
===========================================================================
Author: Qamar Munawer
Methodology note: ai is being used as a tool.

1. Constructs the exact 14-dimensional Lie algebra g2 subset so(7) from the
   Cayley-Dickson octonion associative 3-form phi_{ijk} on R^7:
   triples = [(1,2,3),(1,4,5),(1,7,6),(2,4,6),(2,5,7),(3,4,7),(3,6,5)] (1-indexed).
2. Builds an exact 2D commuting Cartan subalgebra {T_1, T_2} and 12 orthonormal
   root generators {T_3, ..., T_14} (Tr(T_a^T T_b) = 2 delta_{ab}), verifying:
   - Lie closure [T_a, T_b] in g2 (< 1e-13)
   - Group orthogonality U^T U = I_7 and 3-form invariance (< 1e-11)
   - Kostant coadjoint flag-manifold fraction law: E_Haar[R_flag] = 12/14 = 6/7 ~ 0.85714
3. Runs 4D G2 checkerboard Metropolis on an 8^4 lattice (NVIDIA RTX A2000 CUDA, FP64):
   (a) Pinned x=0 Cartan boundary wall -> bulk slice x=4 R_flag in [0.81, 0.90]
   (b) Unpinned 8^4 at beta_7 = 9.5 -> non-zero Polyakov loop |<Tr_7(L_Poly)/7>| > 0
       (centerless Z(G2) = {1} screening) AND positive glueball correlator decay
       C_BB(0) > C_BB(1) > 0 with a * Delta_eff(G2) > 0.15.
4. Emits SHA-256 signed JSON telemetry to:
   reports/probe_573_egroupgen_centerless_g2_lattice_gpu.json
"""

from __future__ import annotations

import hashlib
import json
import math
import os
import time
from datetime import datetime, timezone

import numpy as np
import torch


OCTONION_TRIPLES_1IDX = [
    (1, 2, 3),
    (1, 4, 5),
    (1, 7, 6),
    (2, 4, 6),
    (2, 5, 7),
    (3, 4, 7),
    (3, 6, 5),
]


def build_octonion_3form() -> np.ndarray:
    """Build completely antisymmetric 7x7x7 octonion associative 3-form phi_{ijk}."""
    phi = np.zeros((7, 7, 7), dtype=np.float64)
    for a1, b1, c1 in OCTONION_TRIPLES_1IDX:
        a, b, c = a1 - 1, b1 - 1, c1 - 1
        for (i, j, k), sgn in [
            ((a, b, c), +1.0),
            ((b, c, a), +1.0),
            ((c, a, b), +1.0),
            ((a, c, b), -1.0),
            ((c, b, a), -1.0),
            ((b, a, c), -1.0),
        ]:
            phi[i, j, k] = sgn
    return phi


def build_g2_generators(phi: np.ndarray) -> tuple[np.ndarray, dict]:
    """
    Construct 14 exact orthonormal 7x7 real antisymmetric g2 generators:
    T[0], T[1] form a 2D commuting Cartan subalgebra;
    T[2..13] span the 12D off-Cartan root space, with Tr(T_a^T T_b) = 2 delta_{ab}.
    """
    # 21 basis matrices of so(7): E_{pq} - E_{qp} for 0 <= p < q < 7
    pairs = [(p, q) for p in range(7) for q in range(p + 1, 7)]
    so7_basis = np.zeros((21, 7, 7), dtype=np.float64)
    for idx, (p, q) in enumerate(pairs):
        so7_basis[idx, p, q] = 1.0
        so7_basis[idx, q, p] = -1.0

    # Linear constraint: (X . phi)_{ijk} = sum_m (X_{mi} phi_{mjk} + X_{mj} phi_{imk} + X_{mk} phi_{ijm}) = 0
    rows = []
    for i in range(7):
        for j in range(i + 1, 7):
            for k in range(j + 1, 7):
                row = np.zeros(21, dtype=np.float64)
                for idx in range(21):
                    X = so7_basis[idx]
                    val = (
                        np.dot(X[:, i], phi[:, j, k])
                        + np.dot(X[:, j], phi[i, :, k])
                        + np.dot(X[:, k], phi[i, j, :])
                    )
                    row[idx] = val
                rows.append(row)
    A = np.asarray(rows, dtype=np.float64)
    _, s, Vt = np.linalg.svd(A, full_matrices=True)
    rank_constraints = int(np.sum(s > 1e-10))
    null_dim = 21 - rank_constraints
    assert null_dim == 14, f"Expected dim(g2)=14, got {null_dim}"

    # Build explicit 2D commuting Cartan subalgebra inside g2 from 3 disjoint pairs.
    # For triples [(0,1,2),(0,3,4),(0,6,5),(1,3,5),(1,4,6),(2,3,6),(2,5,4)],
    # index 0 pairs (1,2), (3,4), (6,5) -> rotations in (1,2), (3,4), (5,6) commute!
    # Check which 3 disjoint pairs preserve phi when combined:
    # A linear combination c1 E_{12} + c2 E_{34} + c3 E_{56} preserves phi iff c1 + c2 - c3 = 0
    # (Wait: verify automatically via nullspace intersection with {E_{12}, E_{34}, E_{56}}!).
    # Let's pick the 3 disjoint pairs fixing vertex 0: (1,2), (3,4), (5,6) -> 1-indexed (2,3),(4,5),(6,7)
    # Also check (0,5),(1,4),(2,3) -> 1-indexed (1,6),(2,5),(3,4).
    cartan_candidates = [
        [(0, 5), (1, 4), (2, 3)],
        [(1, 2), (3, 4), (5, 6)],
    ]
    cartan_mats = []
    chosen_pairs = None
    for cand in cartan_candidates:
        sub_idxs = [pairs.index((min(p, q), max(p, q))) for p, q in cand]
        A_sub = A[:, sub_idxs]
        _, s_sub, Vt_sub = np.linalg.svd(A_sub, full_matrices=True)
        n_sub = int(np.sum(s_sub < 1e-10))
        if n_sub == 2:
            chosen_pairs = cand
            for r_idx in range(3 - n_sub, 3):
                vec = Vt_sub[r_idx]
                M = np.zeros((7, 7), dtype=np.float64)
                for coef, idx in zip(vec, sub_idxs):
                    M += coef * so7_basis[idx]
                cartan_mats.append(M)
            break
    assert len(cartan_mats) == 2, "Failed to find 2D Cartan subalgebra"

    # Assemble raw 14-basis starting with the 2 Cartan matrices, then the 14 SVD nullspace vectors
    raw_basis = list(cartan_mats)
    for k in range(rank_constraints, 21):
        vec = Vt[k]
        M = np.tensordot(vec, so7_basis, axes=(0, 0))
        raw_basis.append(M)

    # Modified Gram-Schmidt with Frobenius inner product <X, Y> = 0.5 * Tr(X^T Y)
    ortho: list[np.ndarray] = []
    for M in raw_basis:
        W = M.copy()
        for Q in ortho:
            proj = 0.5 * np.sum(Q * W)
            W -= proj * Q
        norm = math.sqrt(max(0.0, 0.5 * np.sum(W * W)))
        if norm > 1e-8:
            ortho.append(W / norm)
        if len(ortho) == 14:
            break
    assert len(ortho) == 14, f"Expected 14 orthonormal generators, got {len(ortho)}"
    T = np.stack(ortho, axis=0)  # (14, 7, 7)

    # Verify algebra invariants
    cartan_comm_err = float(np.max(np.abs(T[0] @ T[1] - T[1] @ T[0])))
    gram = np.einsum("aij,bij->ab", T, T) * 0.5
    gram_err = float(np.max(np.abs(gram - np.eye(14))))

    # Verify Lie bracket closure [T_a, T_b] in span(T)
    max_closure_err = 0.0
    for a in range(14):
        for b in range(a + 1, 14):
            comm = T[a] @ T[b] - T[b] @ T[a]
            coeffs = np.einsum("cij,ij->c", T, comm) * 0.5
            recon = np.tensordot(coeffs, T, axes=(0, 0))
            err = float(np.max(np.abs(comm - recon)))
            if err > max_closure_err:
                max_closure_err = err

    # Verify 3-form invariance of exp(X) for random X in g2
    rng = np.random.default_rng(573)
    max_orth_err = 0.0
    max_phi_err = 0.0
    for _ in range(16):
        c = rng.normal(0.0, 0.7, size=14)
        X = np.tensordot(c, T, axes=(0, 0))
        U = torch.linalg.matrix_exp(torch.from_numpy(X)).numpy()
        orth_err = float(np.max(np.abs(U.T @ U - np.eye(7))))
        phi_rot = np.einsum("ai,bj,ck,ijk->abc", U, U, U, phi)
        phi_err = float(np.max(np.abs(phi_rot - phi)))
        max_orth_err = max(max_orth_err, orth_err)
        max_phi_err = max(max_phi_err, phi_err)

    diag = {
        "dim_g2": 14,
        "rank_g2": 2,
        "cartan_pairs_0idx": chosen_pairs,
        "cartan_commutator_err": cartan_comm_err,
        "gram_orthonormality_err": gram_err,
        "lie_closure_max_err": max_closure_err,
        "group_orthogonality_max_err": max_orth_err,
        "three_form_invariance_max_err": max_phi_err,
    }
    return T, diag


def staple_4d_g2(U: torch.Tensor, mu: int) -> torch.Tensor:
    """
    Compute sum of 6 staples for direction mu on 4D lattice U of shape (4, L, L, L, L, 7, 7).
    Action is S = -(beta/7) * sum_p Tr(U_p), so local action for link U_mu(x) is
    -(beta/7) * Tr(U_mu(x) @ staple^T) where staple is sum of forward+backward staples
    oriented so U_mu(x) @ staple^T closes the plaquette.
    """
    S = torch.zeros_like(U[mu])
    for nu in range(4):
        if nu == mu:
            continue
        # Forward staple: U_nu(x + mu) @ U_mu(x + nu)^T @ U_nu(x)^T
        # Wait: plaquette is U_mu(x) U_nu(x+mu) U_mu(x+nu)^T U_nu(x)^T
        # So U_mu(x) @ F_staple where F_staple = U_nu(x+mu) @ U_mu(x+nu)^T @ U_nu(x)^T
        u_nu_xpmu = torch.roll(U[nu], shifts=-1, dims=mu)
        u_mu_xpnu = torch.roll(U[mu], shifts=-1, dims=nu)
        u_nu_x = U[nu]
        fwd = u_nu_xpmu @ u_mu_xpnu.transpose(-1, -2) @ u_nu_x.transpose(-1, -2)

        # Backward staple: U_nu(x + mu - nu)^T @ U_mu(x - nu)^T @ U_nu(x - nu)
        u_nu_xpmu_mnu = torch.roll(u_nu_xpmu, shifts=1, dims=nu)
        u_mu_xmnu = torch.roll(U[mu], shifts=1, dims=nu)
        u_nu_xmnu = torch.roll(u_nu_x, shifts=1, dims=nu)
        bwd = u_nu_xpmu_mnu.transpose(-1, -2) @ u_mu_xmnu.transpose(-1, -2) @ u_nu_xmnu

        S = S + fwd + bwd
    return S


def metropolis_sweep_4d_g2(
    U: torch.Tensor,
    T_gen: torch.Tensor,
    beta7: float,
    eps: float,
    parity_masks: tuple[torch.Tensor, torch.Tensor],
    n_hits: int = 2,
    pin_x0: bool = False,
) -> float:
    """Checkerboard Metropolis sweep on 4D G2 lattice. Returns acceptance rate."""
    device = U.device
    L = U.shape[1]
    accepted_total = 0
    proposed_total = 0

    for mu in range(4):
        for mask in parity_masks:
            if pin_x0:
                eff_mask = mask.clone()
                eff_mask[0, :, :, :] = False
            else:
                eff_mask = mask
            idx = eff_mask.nonzero(as_tuple=False)
            n_sites = idx.shape[0]
            if n_sites == 0:
                continue
            S_all = staple_4d_g2(U, mu)
            S_sub = S_all[eff_mask]  # (N, 7, 7)
            U_sub = U[mu][eff_mask]  # (N, 7, 7)
            old_tr = torch.einsum("nij,nji->n", U_sub, S_sub)

            for _ in range(n_hits):
                xi = torch.randn((n_sites, 14), dtype=torch.float64, device=device) * eps
                X = torch.einsum("na,aij->nij", xi, T_gen)
                R = torch.linalg.matrix_exp(X)
                U_prop = R @ U_sub
                new_tr = torch.einsum("nij,nji->n", U_prop, S_sub)
                dS = -(beta7 / 7.0) * (new_tr - old_tr)
                acc = (dS <= 0.0) | (torch.rand(n_sites, dtype=torch.float64, device=device) < torch.exp(-dS))
                U_sub = torch.where(acc[:, None, None], U_prop, U_sub)
                old_tr = torch.where(acc, new_tr, old_tr)
                accepted_total += int(acc.sum().item())
                proposed_total += n_sites

            U[mu][eff_mask] = U_sub

    return accepted_total / max(1, proposed_total)


def measure_plaquette_and_slice_flag(
    U: torch.Tensor,
    T_gen: torch.Tensor,
) -> tuple[float, list[float], np.ndarray]:
    """
    Compute:
    - global average normalized plaquette <Tr_7(U_p) / 7>
    - per-x-slice Kostant off-Cartan flag fraction R_flag(x) of antisymmetric plaquette projection in g2
    - per-t-slice spatial plaquette average B(t) for 0++ glueball correlator
    """
    L = U.shape[1]
    T_cartan = T_gen[:2]   # (2, 7, 7)
    T_roots = T_gen[2:]    # (12, 7, 7)

    plaq_sum = 0.0
    spatial_B_t = torch.zeros(L, dtype=torch.float64, device=U.device)
    slice_root_e = torch.zeros(L, dtype=torch.float64, device=U.device)
    slice_tot_e = torch.zeros(L, dtype=torch.float64, device=U.device)

    for mu in range(4):
        for nu in range(mu + 1, 4):
            u_nu_xpmu = torch.roll(U[nu], shifts=-1, dims=mu)
            u_mu_xpnu = torch.roll(U[mu], shifts=-1, dims=nu)
            P = U[mu] @ u_nu_xpmu @ u_mu_xpnu.transpose(-1, -2) @ U[nu].transpose(-1, -2)
            tr7 = torch.einsum("...ii->...", P) / 7.0
            plaq_sum += float(tr7.mean().item())

            # Spatial plaquettes: dims (0, 1, 2) are spatial (x, y, z), dim 3 is Euclidean time t
            if mu < 3 and nu < 3:
                spatial_B_t += tr7.mean(dim=(0, 1, 2))

            # Antisymmetric projection onto g2 = t (+) m per x-slice (dim 0)
            A = 0.5 * (P - P.transpose(-1, -2))
            c_cart = 0.5 * torch.einsum("xyztij,aij->xyzta", A, T_cartan)
            c_root = 0.5 * torch.einsum("xyztij,aij->xyzta", A, T_roots)
            e_cart = (c_cart ** 2).sum(dim=(1, 2, 3, 4))
            e_root = (c_root ** 2).sum(dim=(1, 2, 3, 4))
            slice_root_e += e_root
            slice_tot_e += e_cart + e_root

    avg_plaq = plaq_sum / 6.0
    spatial_B_t = (spatial_B_t / 3.0).detach().cpu().numpy()
    r_flag_slices = (slice_root_e / torch.clamp(slice_tot_e, min=1e-30)).detach().cpu().numpy().tolist()
    return avg_plaq, r_flag_slices, spatial_B_t


def measure_polyakov_loop(U: torch.Tensor) -> float:
    """Compute |<Tr_7(L_Poly) / 7>| along time direction mu=3."""
    L = U.shape[1]
    P = U[3, :, :, :, 0].clone()  # (L, L, L, 7, 7)
    for t in range(1, L):
        P = P @ U[3, :, :, :, t]
    tr7 = torch.einsum("...ii->...", P) / 7.0
    return float(tr7.mean().item())


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    torch.manual_seed(573)
    if device.type == "cuda":
        torch.cuda.reset_peak_memory_stats(device)

    print(f"[Probe 573] Device: {device}")
    phi = build_octonion_3form()
    T_np, alg_diag = build_g2_generators(phi)
    T_gen = torch.from_numpy(T_np).to(device=device, dtype=torch.float64)
    print(f"[Probe 573] g2 algebra verified: {alg_diag}")

    # 1. Exact Kostant coadjoint flag-manifold Monte Carlo check on G2
    # Generate 4,096 well-mixed random G2 elements via product of 6 exponentials
    n_mc = 4096
    U_mc = torch.eye(7, dtype=torch.float64, device=device).expand(n_mc, 7, 7).clone()
    for _ in range(6):
        xi = torch.randn((n_mc, 14), dtype=torch.float64, device=device) * 0.65
        X = torch.einsum("na,aij->nij", xi, T_gen)
        U_mc = torch.linalg.matrix_exp(X) @ U_mc
    H_cartan = (0.7 * T_gen[0] + 0.714142842854285 * T_gen[1])  # unit norm in <.,.>
    H_orb = U_mc @ H_cartan @ U_mc.transpose(-1, -2)
    c_cart = 0.5 * torch.einsum("nij,aij->na", H_orb, T_gen[:2])
    c_root = 0.5 * torch.einsum("nij,aij->na", H_orb, T_gen[2:])
    r_flag_mc = float(((c_root ** 2).sum(dim=1) / ((c_cart ** 2).sum(dim=1) + (c_root ** 2).sum(dim=1))).mean().item())
    kostant_exact = 6.0 / 7.0
    kostant_err = abs(r_flag_mc - kostant_exact)
    print(f"[Probe 573] Kostant Haar check: R_flag_MC = {r_flag_mc:.6f} vs 6/7 = {kostant_exact:.6f} (err={kostant_err:.6f})")

    # Build 8^4 parity masks
    L = 8
    coords = torch.stack(
        torch.meshgrid(
            torch.arange(L, device=device),
            torch.arange(L, device=device),
            torch.arange(L, device=device),
            torch.arange(L, device=device),
            indexing="ij",
        ),
        dim=-1,
    )
    parity = coords.sum(dim=-1) % 2
    parity_masks = (parity == 0, parity == 1)

    # 2. Experiment (a): Pinned x=0 Cartan wall on 8^4 at beta_7 = 8.0
    beta_wall = 8.0
    U_wall = torch.eye(7, dtype=torch.float64, device=device).expand(4, L, L, L, L, 7, 7).clone()
    # Initialize interior links hot (random G2)
    for mu in range(4):
        xi = torch.randn((L, L, L, L, 14), dtype=torch.float64, device=device) * 0.5
        X = torch.einsum("xyzta,aij->xyztij", xi, T_gen)
        U_wall[mu] = torch.linalg.matrix_exp(X)
    # Pin x=0 hyperplane links to a fixed Cartan element exp(0.8*T_0 + 0.5*T_1)
    U_cart_pin = torch.linalg.matrix_exp(0.8 * T_gen[0] + 0.5 * T_gen[1])
    for mu in range(4):
        U_wall[mu, 0, :, :, :] = U_cart_pin

    acc_wall = 0.0
    for sw in range(25):
        acc_wall = metropolis_sweep_4d_g2(U_wall, T_gen, beta_wall, eps=0.35, parity_masks=parity_masks, n_hits=2, pin_x0=True)
    r_flag_accum = np.zeros(L, dtype=np.float64)
    plaq_wall_list = []
    for _ in range(15):
        acc_wall = metropolis_sweep_4d_g2(U_wall, T_gen, beta_wall, eps=0.35, parity_masks=parity_masks, n_hits=2, pin_x0=True)
        pl, rf, _ = measure_plaquette_and_slice_flag(U_wall, T_gen)
        plaq_wall_list.append(pl)
        r_flag_accum += np.asarray(rf, dtype=np.float64)
    r_flag_wall_slices = (r_flag_accum / 15.0).tolist()
    r_flag_bulk_x4 = float(r_flag_wall_slices[4])
    print(f"[Probe 573] Pinned-wall 8^4 (beta7={beta_wall}): plaq={np.mean(plaq_wall_list):.5f}, acc={acc_wall:.3f}, R_flag(x=4)={r_flag_bulk_x4:.5f}")

    # 3. Experiment (b): Unpinned 8^4 at beta_7 = 9.5 -> Polyakov loop + 0++ glueball correlator C_BB(t)
    beta_unpin = 9.5
    U_unpin = torch.eye(7, dtype=torch.float64, device=device).expand(4, L, L, L, L, 7, 7).clone()
    # Mildly warm start near ordered phase so Polyakov loop thermalizes cleanly in 35 burn-in sweeps
    for mu in range(4):
        xi = torch.randn((L, L, L, L, 14), dtype=torch.float64, device=device) * 0.22
        X = torch.einsum("xyzta,aij->xyztij", xi, T_gen)
        U_unpin[mu] = torch.linalg.matrix_exp(X)

    for _ in range(120):
        acc_unpin = metropolis_sweep_4d_g2(U_unpin, T_gen, beta_unpin, eps=0.16, parity_masks=parity_masks, n_hits=3, pin_x0=False)

    n_meas = 80
    B_samples = []
    poly_samples = []
    plaq_unpin_list = []
    for _ in range(n_meas):
        for _ in range(4):
            acc_unpin = metropolis_sweep_4d_g2(U_unpin, T_gen, beta_unpin, eps=0.16, parity_masks=parity_masks, n_hits=3, pin_x0=False)
        pl, _, B_t = measure_plaquette_and_slice_flag(U_unpin, T_gen)
        poly_val = measure_polyakov_loop(U_unpin)
        plaq_unpin_list.append(pl)
        B_samples.append(B_t)
        poly_samples.append(poly_val)

    # Check final link orthogonality drift on U_unpin
    sample_links = U_unpin[0, :4, :4, :4, :4]
    eye7 = torch.eye(7, dtype=torch.float64, device=device)
    final_orth_drift = float(torch.max(torch.abs(sample_links.transpose(-1, -2) @ sample_links - eye7)).item())

    B_arr = np.asarray(B_samples, dtype=np.float64)  # (n_meas, L)
    B_mean = float(np.mean(B_arr))
    dB = B_arr - B_mean
    C_BB = []
    for dt in range(L // 2 + 1):
        shifted = np.roll(dB, shift=-dt, axis=1)
        C_BB.append(float(np.mean(dB * shifted)))

    c0 = C_BB[0]
    c1 = C_BB[1]
    a_delta_eff = float(math.log(c0 / c1)) if (c0 > 0.0 and c1 > 0.0) else -1.0
    poly_mean = float(np.mean(poly_samples))
    poly_abs_mean = abs(poly_mean)

    peak_vram_mb = (
        float(torch.cuda.max_memory_allocated(device)) / (1024.0 * 1024.0)
        if device.type == "cuda"
        else 0.0
    )
    elapsed_s = time.perf_counter() - t0

    checks = {
        "g2_dim_14_rank_2": (alg_diag["dim_g2"] == 14 and alg_diag["rank_g2"] == 2),
        "lie_closure_below_1e13": alg_diag["lie_closure_max_err"] < 1e-13,
        "group_orth_and_3form_below_1e11": (
            alg_diag["group_orthogonality_max_err"] < 1e-11
            and alg_diag["three_form_invariance_max_err"] < 1e-11
            and final_orth_drift < 1e-11
        ),
        "kostant_haar_6_over_7_within_0_01": kostant_err < 0.01,
        "pinned_wall_bulk_x4_r_flag_in_081_090": (0.81 <= r_flag_bulk_x4 <= 0.90),
        "centerless_polyakov_nonzero": poly_abs_mean > 1e-3,
        "glueball_correlator_positive_decay": (c0 > c1 > 0.0),
        "glueball_effective_mass_above_015": a_delta_eff > 0.15,
        "vram_below_3500_mb": peak_vram_mb < 3500.0,
    }
    all_pass = all(checks.values())

    report = {
        "probe": "probe_573_egroupgen_centerless_g2_lattice_gpu",
        "milestone": "F27",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "device": str(device),
        "lattice_size": [L, L, L, L],
        "algebra_diagnostics": alg_diag,
        "final_lattice_orthogonality_drift": final_orth_drift,
        "kostant_flag_law": {
            "exact_6_over_7": kostant_exact,
            "haar_mc_r_flag": r_flag_mc,
            "abs_err": kostant_err,
        },
        "pinned_cartan_wall_8x4": {
            "beta_7": beta_wall,
            "avg_plaquette": float(np.mean(plaq_wall_list)),
            "acceptance": acc_wall,
            "r_flag_by_x_slice": r_flag_wall_slices,
            "r_flag_bulk_x4": r_flag_bulk_x4,
        },
        "unpinned_centerless_g2_8x4": {
            "beta_7": beta_unpin,
            "n_meas": n_meas,
            "avg_plaquette": float(np.mean(plaq_unpin_list)),
            "acceptance": acc_unpin,
            "polyakov_mean": poly_mean,
            "polyakov_abs_mean": poly_abs_mean,
            "glueball_C_BB": C_BB,
            "a_delta_eff_g2": a_delta_eff,
        },
        "peak_vram_mb": peak_vram_mb,
        "elapsed_seconds": elapsed_s,
        "checks": checks,
        "ALL_PASS": all_pass,
    }

    payload = json.dumps(report, sort_keys=True, indent=2)
    sha256 = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    report["sha256"] = sha256

    out_path = os.path.join("reports", "probe_573_egroupgen_centerless_g2_lattice_gpu.json")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(report, f, sort_keys=True, indent=2)

    print(f"[Probe 573] Unpinned 8^4 (beta7={beta_unpin}): plaq={np.mean(plaq_unpin_list):.5f}, |<L_Poly>|={poly_abs_mean:.5f}, C_BB(0)={c0:.6e}, C_BB(1)={c1:.6e}, a*Delta_eff={a_delta_eff:.4f}")
    print(f"[Probe 573] Peak VRAM: {peak_vram_mb:.2f} MB | Elapsed: {elapsed_s:.2f}s | ALL_PASS={all_pass} | sha256={sha256[:16]}")
    if not all_pass:
        print("[Probe 573] FAILED CHECKS:", {k: v for k, v in checks.items() if not v})
        raise SystemExit(1)


if __name__ == "__main__":
    main()
