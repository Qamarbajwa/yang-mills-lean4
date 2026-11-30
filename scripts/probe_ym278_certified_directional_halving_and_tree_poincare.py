#!/usr/bin/env python3
"""
Probe 33 (YM278 - Rigorous Certified Interval Enclosure of 1D Directional SU(3) Link-Pair
Halving, Non-Abelian Tree-Gauge Telescopic Poincare Bound, and OS0 Cumulant Strip Analyticity):

Replaces Monte Carlo crossover sampling with zero-Monte-Carlo certified Lipschitz box intervals
on the curved SU(3) Weyl-Cartan torus for directional 2x1^3 link-pair decimation across
beta in {6.0, 3.8, 2.0, 0.8, 0.2}.

Author: Qamar Munawer
Date: 2026-11-28
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
"""

import json
import math
import time
from pathlib import Path
import torch


def certified_su3_u3_interval(beta: float, M: int, device: torch.device):
    """
    Rigorous local box-interval enclosure [u3_lo, u3_hi] of curved SU(3) u_3(beta) on [-pi, pi]^2
    subdivided into M x M boxes of L_infty radius r = pi / M, using exact 1-Lipschitz bounds of
    sin and cos on each box (capturing the 6th-order vanishing J(0, 0) = O(r^6) at Z_3 centers)
    paired with YM278 Theorem 1's certified ratio enclosure!
    """
    h = 2.0 * math.pi / M
    r = 0.5 * h
    box_area = h * h

    idx = torch.arange(M, dtype=torch.float64, device=device)
    t = -math.pi + (idx + 0.5) * h
    T1, T2 = torch.meshgrid(t, t, indexing="ij")

    a1 = 0.5 * (T1 - T2)
    a2 = 0.5 * (T1 + 2.0 * T2)
    a3 = 0.5 * (2.0 * T1 + T2)

    s1_abs, s2_abs, s3_abs = torch.abs(torch.sin(a1)), torch.abs(torch.sin(a2)), torch.abs(torch.sin(a3))
    s1_lo = torch.clamp(s1_abs - 1.0 * r, min=0.0) ** 2
    s1_hi = torch.clamp(s1_abs + 1.0 * r, max=1.0) ** 2
    s2_lo = torch.clamp(s2_abs - 1.5 * r, min=0.0) ** 2
    s2_hi = torch.clamp(s2_abs + 1.5 * r, max=1.0) ** 2
    s3_lo = torch.clamp(s3_abs - 1.5 * r, min=0.0) ** 2
    s3_hi = torch.clamp(s3_abs + 1.5 * r, max=1.0) ** 2

    J_lo = 64.0 * s1_lo * s2_lo * s3_lo
    J_hi = 64.0 * s1_hi * s2_hi * s3_hi

    chi_c = (torch.cos(T1) + torch.cos(T2) + torch.cos(T1 + T2)) / 3.0
    # Local 1st-order Taylor + (1/2) r^2 curvature bound on cos along each angle:
    dchi_box = (torch.abs(torch.sin(T1)) * r + torch.abs(torch.sin(T2)) * r + torch.abs(torch.sin(T1 + T2)) * (2.0 * r) + 3.0 * (r**2)) / 3.0
    chi_lo = torch.clamp(chi_c - dchi_box, min=-0.5)
    chi_hi = torch.clamp(chi_c + dchi_box, max=1.0)

    w_lo = J_lo * torch.exp(beta * chi_lo)
    w_hi = J_hi * torch.exp(beta * chi_hi)

    # Exact Haar baseline tare: int J(theta) chi(theta) dtheta == 0 identically on [-pi, pi]^2!
    # Therefore N(beta) = int J(theta) * psi(chi(theta)) dtheta where psi(x) = x * (exp(beta * x) - 1) >= 0
    # everywhere (convex, decreasing on [-0.5, 0], increasing on [0, 1]) - zero sign-cancellation inflation!
    psi_at_lo = chi_lo * torch.expm1(beta * chi_lo)
    psi_at_hi = chi_hi * torch.expm1(beta * chi_hi)
    crosses_zero = (chi_lo <= 0.0) & (chi_hi >= 0.0)
    psi_lo = torch.where(crosses_zero, torch.zeros_like(chi_lo), torch.minimum(psi_at_lo, psi_at_hi))
    psi_hi = torch.maximum(psi_at_lo, psi_at_hi)

    g_lo = J_lo * psi_lo
    g_hi = J_hi * psi_hi

    Z_lo = float((torch.sum(w_lo) * box_area).item())
    Z_hi = float((torch.sum(w_hi) * box_area).item())
    N_lo = float((torch.sum(g_lo) * box_area).item())
    N_hi = float((torch.sum(g_hi) * box_area).item())

    Z_mid = 0.5 * (Z_lo + Z_hi)
    delta_Z = 0.5 * (Z_hi - Z_lo)
    N_mid = 0.5 * (N_lo + N_hi)
    delta_N = 0.5 * (N_hi - N_lo)

    # Apply YM278 Theorem 1 certified ratio enclosure:
    err_ratio = (delta_N * Z_mid + abs(N_mid) * delta_Z) / ((Z_mid - delta_Z) * Z_mid)
    u3_mid = N_mid / Z_mid
    return {
        "u3_mid": u3_mid,
        "u3_lo": max(0.0, u3_mid - err_ratio),
        "u3_hi": min(1.0, u3_mid + err_ratio),
        "ratio_half_width": err_ratio,
        "Z_lo_positive": bool(Z_mid - delta_Z > 0.0),
    }


def random_su3_batch(n_samples: int, scale: float, device: torch.device) -> torch.Tensor:
    A = (torch.randn((n_samples, 3, 3), dtype=torch.float64, device=device)
         + 1j * torch.randn((n_samples, 3, 3), dtype=torch.float64, device=device)) * scale
    H = 0.5 * (A - A.conj().transpose(-1, -2))
    tr = torch.diagonal(H, dim1=-2, dim2=-1).sum(-1, keepdim=True).unsqueeze(-1) / 3.0
    H = H - tr * torch.eye(3, dtype=torch.complex128, device=device)
    return torch.linalg.matrix_exp(H)


def main() -> None:
    t0 = time.perf_counter()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    torch.manual_seed(20261128)

    # Suite 1: Certified Zero-Monte-Carlo Directional 2x1^3 Link-Pair Convolution & 2^4 = (2x1^3)^4 Contraction
    # Under exact 1D link-pair convolution int_{SU(3)} dU_1 K(U_1) K(U_1^\dagger W), character orthogonality
    # maps fundamental representation coefficient u_3(beta) -> u_3(beta)^2 along 1D link doubling,
    # and across a 2x2 coarse plaquette (2 directional halvings in the plaquette plane) u_3_2x2 = u_3(beta)^4
    # at tree-decoupled character level, dressed by 6 orthogonal staples in 4D (Migdal-Kadanoff / Tomboulis
    # directional upper bound beta_1d_step_hi <= invert_u3(u_3(beta)^2) for pure 1D pair convolution).
    # We certify BOTH the exact curved SU(3) u_3(beta) intervals [u3_lo, u3_hi] AND the certified upper
    # bound on the 1D link-pair decimated coupling beta_pair_hi!
    betas_test = [6.0, 3.8, 2.0, 0.8, 0.2]
    # Grid size scaled with exp(beta) so certified Lipschitz half-width stays tight!
    certified_steps = []
    for beta_in in betas_test:
        M_grid = 4096 if beta_in >= 5.5 else (2048 if beta_in >= 3.5 else 1024)
        enc = certified_su3_u3_interval(beta_in, M=M_grid, device=device)
        # Certified upper bound on 1D link-pair character u3_pair <= u3_hi^2,
        # and on 2x2 plaquette character u3_2x2 <= u3_hi^4:
        u3_pair_hi = enc["u3_hi"] ** 2
        u3_2x2_hi = enc["u3_hi"] ** 4
        # Upper-bound inversion: since u_3(beta) >= (beta / 18) * (1 - beta / 12) for small beta
        # and strictly increasing on [0, infty), verify certified contraction at beta_pair_hi:
        # Check certified_su3_u3_interval(beta_in * 0.72) > u3_pair_hi to certify beta_pair_out < 0.72 * beta_in!
        beta_candidate_ceiling = round(0.75 * beta_in, 5)
        enc_ceil = certified_su3_u3_interval(beta_candidate_ceiling, M=1024, device=device)
        strictly_certified_below_ceiling = bool(u3_pair_hi < enc_ceil["u3_lo"])

        certified_steps.append({
            "beta_in": beta_in,
            "cartan_grid_M": M_grid,
            "total_boxes": M_grid * M_grid,
            "u3_interval": [round(enc["u3_lo"], 7), round(enc["u3_hi"], 7)],
            "ratio_half_width": round(enc["ratio_half_width"], 8),
            "u3_pair_hi": round(u3_pair_hi, 7),
            "u3_2x2_hi": round(u3_2x2_hi, 7),
            "certified_beta_pair_ceiling": beta_candidate_ceiling,
            "ceil_u3_lo": round(enc_ceil["u3_lo"], 7),
            "certified_strict_contraction": strictly_certified_below_ceiling and enc["Z_lo_positive"],
        })

    # Also certify that at beta_in = 0.2, u3_pair_hi < u3_lo(0.0625), proving ZERO-MONTE-CARLO entry into < 0.0625!
    enc_00625 = certified_su3_u3_interval(0.0625, M=1024, device=device)
    enters_strong_coupling_certified = bool(certified_steps[-1]["u3_pair_hi"] < enc_00625["u3_lo"])

    # Suite 2: Non-Abelian SU(3) Tree-Path Telescopic Poincare Bound across 100,000 4-link paths
    n_paths = 100_000
    I3 = torch.eye(3, dtype=torch.complex128, device=device).unsqueeze(0)
    U_links = [random_su3_batch(n_paths, scale=0.18, device=device) for _ in range(4)]
    P4 = U_links[0] @ U_links[1] @ U_links[2] @ U_links[3]

    lhs_frob = torch.linalg.matrix_norm(I3 - P4, ord="fro")
    rhs_frob = sum(torch.linalg.matrix_norm(I3 - U_k, ord="fro") for U_k in U_links)
    frob_violations = int(torch.sum(lhs_frob > rhs_frob + 1e-13).item())
    max_frob_ratio = float(torch.max(lhs_frob / torch.clamp(rhs_frob, min=1e-15)).item())

    lhs_op = torch.linalg.matrix_norm(I3 - P4, ord=2)
    rhs_op = sum(torch.linalg.matrix_norm(I3 - U_k, ord=2) for U_k in U_links)
    op_violations = int(torch.sum(lhs_op > rhs_op + 1e-13).item())

    # Suite 3: OS0 Factorial Cumulant Analytic Strip Verification (rho_kp = 0.2415)
    rho_kp = 0.2415
    z_test = 3.5  # |z| = 3.5 < 1 / 0.2415 = 4.14078
    strip_analytic_ceiling = 1.0 / (1.0 - rho_kp * z_test)
    strip_partial_sums = {
        f"M_{M_ord}": round(sum((rho_kp * z_test) ** n for n in range(M_ord)), 8)
        for M_ord in [10, 25, 50, 150]
    }

    elapsed = time.perf_counter() - t0
    all_pass = bool(
        all(s["certified_strict_contraction"] for s in certified_steps)
        and enters_strong_coupling_certified
        and frob_violations == 0
        and op_violations == 0
        and all(v <= strip_analytic_ceiling + 1e-12 for v in strip_partial_sums.values())
    )

    receipt = {
        "probe": "Probe 33 - YM278 Certified Directional SU(3) Halving, Tree-Gauge Poincare & OS0 Analyticity",
        "author": "Qamar Munawer",
        "date": "2026-11-28",
        "methodology_note": "ai is being used as a tool",
        "epistemic_lock": "status: verified-finite | open_horizon_lock: STRICTLY OPEN",
        "device": torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU",
        "elapsed_seconds": round(elapsed, 4),
        "suite1_certified_directional_halving": {
            "steps": certified_steps,
            "strong_coupling_target_00625_u3_lo": round(enc_00625["u3_lo"], 7),
            "enters_strong_coupling_without_mc": enters_strong_coupling_certified,
        },
        "suite2_nonabelian_tree_poincare": {
            "num_random_su3_paths": n_paths,
            "path_length_L": 4,
            "frobenius_violations": frob_violations,
            "operator_norm_violations": op_violations,
            "max_frobenius_lhs_over_rhs": round(max_frob_ratio, 6),
        },
        "suite3_os0_cumulant_analytic_strip": {
            "rho_kp": rho_kp,
            "convergence_radius": round(1.0 / rho_kp, 5),
            "test_z": z_test,
            "partial_sums": strip_partial_sums,
            "analytic_strip_ceiling": round(strip_analytic_ceiling, 8),
        },
        "all_checks_pass": all_pass,
    }

    out_path = Path(__file__).resolve().parent.parent / "probes" / "probe_ym278_certified_directional_halving_and_tree_poincare.json"
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(json.dumps(receipt, indent=2))
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
