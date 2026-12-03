"""
Probe 377: Untruncated Weyl-Haar Maximal-Torus Quadrature vs. 8D SU(3) QR Haar Monte Carlo
           and Peter-Weyl Character Truncation Tail Decay Audit (Module XLIX)

Authors: Qamar Munawer
Methodology: ai is being used as a tool
Hardware Target: NVIDIA RTX A2000 8GB Laptop GPU (cuda, float64)
"""

import hashlib
import json
import math
import time
from pathlib import Path
import torch


def generate_su3_haar_qr_batch(batch_size: int, device: torch.device) -> torch.Tensor:
    """Generates Haar-uniform SU(3) matrices via Mezzadri QR decomposition in complex128."""
    z = (
        torch.randn(batch_size, 3, 3, dtype=torch.float64, device=device)
        + 1j * torch.randn(batch_size, 3, 3, dtype=torch.float64, device=device)
    ) / math.sqrt(2.0)
    q, r = torch.linalg.qr(z)
    diag_r = torch.diagonal(r, dim1=-2, dim2=-1)
    ph = diag_r / torch.abs(diag_r)
    q = q * ph.unsqueeze(-2)
    det_q = torch.linalg.det(q)
    phase_det = torch.angle(det_q) / 3.0
    su3 = q * torch.exp(-1j * phase_det).unsqueeze(-1).unsqueeze(-1)
    return su3


def su3_weyl_vandermonde_sq(theta1: torch.Tensor, theta2: torch.Tensor) -> torch.Tensor:
    """Computes |Delta(theta_1, theta_2)|^2 = 64 * sin^2((t1-t2)/2) * sin^2((2t1+t2)/2) * sin^2((t1+2t2)/2)."""
    s1 = torch.sin(0.5 * (theta1 - theta2)) ** 2
    s2 = torch.sin(0.5 * (2.0 * theta1 + theta2)) ** 2
    s3 = torch.sin(0.5 * (theta1 + 2.0 * theta2)) ** 2
    return 64.0 * s1 * s2 * s3


def run_probe_377() -> dict:
    t0 = time.time()
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    device_name = torch.cuda.get_device_name(0) if device.type == "cuda" else "CPU"
    torch.manual_seed(20260377)

    # 1. 2D Maximal-Torus Weyl Quadrature Grid (2048 x 2048 on [-pi, pi]^2)
    grid_n = 2048
    dtheta = (2.0 * math.pi) / grid_n
    pts = torch.linspace(
        -math.pi + 0.5 * dtheta,
        math.pi - 0.5 * dtheta,
        grid_n,
        dtype=torch.float64,
        device=device,
    )
    t1, t2 = torch.meshgrid(pts, pts, indexing="ij")

    vand_sq = su3_weyl_vandermonde_sq(t1, t2)
    weyl_norm_const = 1.0 / (24.0 * (math.pi ** 2))
    weyl_weights = weyl_norm_const * vand_sq * (dtheta ** 2)

    total_measure = float(torch.sum(weyl_weights).item())
    max_vand_sq = float(torch.max(vand_sq).item())

    # Chamber-wall check: theta1 = theta2 = pts
    wall_vand_max = float(torch.max(su3_weyl_vandermonde_sq(pts, pts)).item())

    # Deficiencies: 3 - (cos(t1) + cos(t2) + cos(t1 + t2))
    re_tr = torch.cos(t1) + torch.cos(t2) + torch.cos(t1 + t2)
    deficiency = 3.0 - re_tr
    min_deficiency = float(torch.min(deficiency).item())
    max_deficiency = float(torch.max(deficiency).item())

    # 2. Cross-verify Untruncated Weyl Torus Expectation vs. 8D SU(3) Haar QR Monte Carlo
    betas = [0.5, 1.5, 3.0, 6.0]
    mc_samples = 400_000
    su3_batch = generate_su3_haar_qr_batch(mc_samples, device)
    re_tr_mc = torch.real(torch.diagonal(su3_batch, dim1=-2, dim2=-1).sum(dim=-1))
    def_mc = 3.0 - re_tr_mc

    beta_comparisons = []
    max_weyl_vs_mc_diff = 0.0
    for b in betas:
        boltz_weyl = torch.exp(-b * deficiency)
        exp_weyl = float(torch.sum(weyl_weights * boltz_weyl).item())
        exp_mc = float(torch.mean(torch.exp(-b * def_mc)).item())
        diff = abs(exp_weyl - exp_mc)
        max_weyl_vs_mc_diff = max(max_weyl_vs_mc_diff, diff)
        beta_comparisons.append({
            "beta": b,
            "weyl_torus_bochner_expectation": round(exp_weyl, 8),
            "su3_8d_qr_haar_mc_expectation": round(exp_mc, 8),
            "abs_discrepancy": round(diff, 8),
            "exp_minus_6beta_floor": round(math.exp(-6.0 * b), 10),
        })

    # 3. Peter-Weyl Character / Taylor-Fourier Truncation Tail Decay on [-pi, pi]^2
    # Compare exact exp(-beta * deficiency) at beta = 1.0 against N-order expansion
    beta_test = 1.0
    exact_kernel = torch.exp(-beta_test * deficiency)
    partial_sum = torch.zeros_like(exact_kernel)
    fact = 1.0
    tail_errors = []
    for n_mode in range(0, 17):
        if n_mode > 0:
            fact *= float(n_mode)
        term = ((-beta_test * deficiency) ** n_mode) / fact
        partial_sum = partial_sum + term
        l1_weyl_err = float(torch.sum(weyl_weights * torch.abs(exact_kernel - partial_sum)).item())
        tail_errors.append({
            "N_cutoff": n_mode,
            "weyl_weighted_L1_tail_error": l1_weyl_err,
        })

    monotone_tail_from_n4 = all(
        tail_errors[k + 1]["weyl_weighted_L1_tail_error"] <= tail_errors[k]["weyl_weighted_L1_tail_error"]
        for k in range(4, len(tail_errors) - 1)
    )
    final_n16_tail_error = tail_errors[-1]["weyl_weighted_L1_tail_error"]

    passed = (
        abs(total_measure - 1.0) < 1e-6
        and max_vand_sq <= 64.0 + 1e-9
        and wall_vand_max < 1e-28
        and min_deficiency >= -1e-12
        and max_deficiency <= 6.0 + 1e-12
        and max_weyl_vs_mc_diff < 5e-3
        and monotone_tail_from_n4
        and final_n16_tail_error < 1e-4
    )

    payload = {
        "probe_id": "probe_377_untruncated_weyl_haar_peter_weyl_tail_audit",
        "module": "Module XLIX (UntruncatedWeylHaarEquivalence.lean)",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": device_name,
        "dtype": "float64 / complex128",
        "status": "PASS" if passed else "FAIL",
        "metrics": {
            "weyl_normalized_measure_integral": round(total_measure, 10),
            "max_weyl_vandermonde_sq": round(max_vand_sq, 8),
            "chamber_wall_vandermonde_max": wall_vand_max,
            "plaquette_deficiency_range": [round(min_deficiency, 10), round(max_deficiency, 10)],
            "max_weyl_2d_vs_su3_8d_mc_discrepancy": round(max_weyl_vs_mc_diff, 8),
            "monotone_tail_decay_from_N4": monotone_tail_from_n4,
            "final_N16_weyl_L1_tail_error": final_n16_tail_error,
            "beta_comparisons": beta_comparisons,
            "tail_decay_profile": tail_errors,
            "elapsed_seconds": round(time.time() - t0, 3),
        },
        "tier2_flags": {
            "intrinsicMathlibHaarBochnerIntegralEquivalenceWithoutTruncation": False,
            "phaseBUniformLCrossoverAnalyticTransferGapOnUntruncatedWilsonGibbsProved": False,
            "phaseCContinuumR4WightmanMassGapReconstructionProved": False,
        },
    }

    canonical_bytes = json.dumps(payload, sort_keys=True).encode("utf-8")
    payload["sha256"] = hashlib.sha256(canonical_bytes).hexdigest()

    out_path = Path(__file__).resolve().parent / "probe_377_untruncated_weyl_haar_peter_weyl_tail_audit.json"
    out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    print(f"[{payload['status']}] Probe 377 | Device: {device_name} | SHA-256: {payload['sha256']}")
    return payload


if __name__ == "__main__":
    run_probe_377()
