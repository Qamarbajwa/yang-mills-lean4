# probe_ym331_lhs_sun3_matrix_trace_coercivity_gpu.py
# Authors: Qamar Munawer
# Methodology: ai is being used as a tool

import hashlib
import json
from fractions import Fraction
from pathlib import Path
import torch


def run_probe_331() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"
    torch.manual_seed(710331)
    n_samples = 65536

    # 1. Sample 65,536 Neutral SU(3) Cartan Angle Triples Inside the Weyl-Alcove Collar
    # Root sum (theta1 - theta2)^2 + (theta2 - theta3)^2 + (theta3 - theta1)^2 <= 6 * (8/171)^2
    max_angle = 8.0 / (171.0 * (3.0 ** 0.5))
    theta1 = (torch.rand(n_samples, dtype=torch.float64, device=device) * 2.0 - 1.0) * max_angle
    theta2 = (torch.rand(n_samples, dtype=torch.float64, device=device) * 2.0 - 1.0) * max_angle
    theta3 = -(theta1 + theta2)

    angle_sq_sum = theta1 ** 2 + theta2 ** 2 + theta3 ** 2
    root_diff_sq_sum = (theta1 - theta2) ** 2 + (theta2 - theta3) ** 2 + (theta3 - theta1) ** 2
    quad_2d_form = 2.0 * (theta1 ** 2 + theta1 * theta2 + theta2 ** 2)
    sos_2d_form = 1.5 * (theta1 ** 2) + 0.5 * ((theta1 + 2.0 * theta2) ** 2)

    max_root_to_angle_err = float(torch.max(torch.abs(angle_sq_sum - (1.0 / 3.0) * root_diff_sq_sum)).item())
    max_sos_2d_err = float(torch.max(torch.abs(quad_2d_form - sos_2d_form)).item())
    assert max_root_to_angle_err < 1e-15
    assert max_sos_2d_err < 1e-15

    # 2. Construct 65,536 3x3 Complex Diagonal Cartan Matrices D and Random Unitary Conjugations g D g^H
    diag_entries = torch.exp(1j * torch.stack([theta1, theta2, theta3], dim=1))
    d_mat = torch.diag_embed(diag_entries)  # Shape: (65536, 3, 3) complex128

    # Generate random 3x3 unitary gauge matrices g via QR decomposition on the GPU
    rand_complex = (
        torch.randn((n_samples, 3, 3), dtype=torch.float64, device=device)
        + 1j * torch.randn((n_samples, 3, 3), dtype=torch.float64, device=device)
    )
    g_unitary, _ = torch.linalg.qr(rand_complex)
    g_dagger = torch.conj(torch.transpose(g_unitary, 1, 2))

    # Conjugate U_p = g * D * g^dagger
    u_plaq = torch.matmul(torch.matmul(g_unitary, d_mat), g_dagger)
    eye_3 = torch.eye(3, dtype=torch.complex128, device=device).unsqueeze(0)

    # Evaluate Wilson plaquette matrix deficit Re Tr(I_3 - U_p) before and after conjugation
    deficit_diag = torch.real(torch.diagonal(eye_3 - d_mat, dim1=1, dim2=2).sum(dim=1))
    deficit_conj = torch.real(torch.diagonal(eye_3 - u_plaq, dim1=1, dim2=2).sum(dim=1))
    max_conjugation_invariance_err = float(torch.max(torch.abs(deficit_conj - deficit_diag)).item())
    assert max_conjugation_invariance_err < 1e-13

    # 3. Verify Two-Sided Weyl-Alcove Quadratic Coercivity on the GPU
    kappa_collar = float(Fraction(29177, 29241))
    lower_root_bound = (kappa_collar / 6.0) * root_diff_sq_sum
    upper_root_bound = (1.0 / 6.0) * root_diff_sq_sum
    weyl_collar_ceiling = float(Fraction(64, 29241))

    min_lower_margin = float(torch.min(deficit_conj - lower_root_bound).item())
    min_upper_margin = float(torch.min(upper_root_bound - deficit_conj).item())
    max_deficit_val = float(torch.max(deficit_conj).item())

    assert min_lower_margin >= -1e-15
    assert min_upper_margin >= -1e-15
    assert max_deficit_val <= weyl_collar_ceiling + 1e-15

    payload = {
        "probe_id": "Probe_331",
        "stage": "Left_Hand_Side_PhysicalMechanism_Module_IV_SUN3_Matrix_Trace_And_Weyl_Coercivity",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": gpu_name,
        "sun3_matrix_trace_benchmarks_65536_samples": {
            "max_cartan_root_to_angle_identity_error": max_root_to_angle_err,
            "max_2d_sum_of_squares_identity_error": max_sos_2d_err,
            "max_su3_gauge_conjugation_trace_error": max_conjugation_invariance_err,
            "min_lower_weyl_quadratic_coercivity_margin": min_lower_margin,
            "min_upper_weyl_quadratic_smoothness_margin": min_upper_margin,
            "max_observed_matrix_plaquette_deficit": max_deficit_val,
            "weyl_collar_ceiling_64_over_29241_float": weyl_collar_ceiling,
        },
        "tier2_hypothesis_4_1_status": "STRICTLY_OPEN",
        "status": "PASS",
    }

    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    return payload


if __name__ == "__main__":
    result = run_probe_331()
    out_path = Path(__file__).resolve().parent / "probe331_receipt.json"
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))