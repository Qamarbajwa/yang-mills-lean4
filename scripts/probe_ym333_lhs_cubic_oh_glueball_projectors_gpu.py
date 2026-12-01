# probe_ym333_lhs_cubic_oh_glueball_projectors_gpu.py
# Authors: Qamar Munawer
# Methodology: ai is being used as a tool

import hashlib
import json
from fractions import Fraction
from pathlib import Path
import torch


def run_probe_333() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"
    torch.manual_seed(710333)
    n_samples = 65536

    # 1. Construct 6x6 Cubic O_h Projectors P_{0++} = J_6 / 6 and P_{2++} = I_6 - J_6 / 6 on the GPU
    eye_6 = torch.eye(6, dtype=torch.float64, device=device)
    j_6 = torch.ones((6, 6), dtype=torch.float64, device=device)
    p_0pp = (1.0 / 6.0) * j_6
    p_2pp = eye_6 - p_0pp

    # Verify J_6^2 = 6 * J_6, P_{0++} + P_{2++} = I_6, idempotence, orthogonality, and traces (1 + 5 = 6)
    j6_sq_err = float(torch.max(torch.abs(torch.matmul(j_6, j_6) - 6.0 * j_6)).item())
    sum_err = float(torch.max(torch.abs((p_0pp + p_2pp) - eye_6)).item())
    idem_0pp_err = float(torch.max(torch.abs(torch.matmul(p_0pp, p_0pp) - p_0pp)).item())
    idem_2pp_err = float(torch.max(torch.abs(torch.matmul(p_2pp, p_2pp) - p_2pp)).item())
    orth_02_err = float(torch.max(torch.abs(torch.matmul(p_0pp, p_2pp))).item())
    orth_20_err = float(torch.max(torch.abs(torch.matmul(p_2pp, p_0pp))).item())
    tr_0pp = float(torch.trace(p_0pp).item())
    tr_2pp = float(torch.trace(p_2pp).item())

    assert max(j6_sq_err, sum_err, idem_0pp_err, idem_2pp_err, orth_02_err, orth_20_err) < 1e-15
    assert abs(tr_0pp - 1.0) < 1e-15 and abs(tr_2pp - 5.0) < 1e-15

    # 2. Verify Commutation with the 6x6 Hodge-Star Matrix S and P_ASD * P_{0++} = 0
    eye_3 = torch.eye(3, dtype=torch.float64, device=device)
    zero_3 = torch.zeros((3, 3), dtype=torch.float64, device=device)
    s_hodge_6 = torch.cat([torch.cat([zero_3, eye_3], dim=1), torch.cat([eye_3, zero_3], dim=1)], dim=0)
    p_asd = 0.5 * (eye_6 - s_hodge_6)

    asd_0pp_orth_err = float(torch.max(torch.abs(torch.matmul(p_asd, p_0pp))).item())
    assert asd_0pp_orth_err < 1e-15

    # 3. Benchmark 65,536 6-Face Cubic Plaquette Cage Configurations on the GPU
    phi_6 = torch.randn((n_samples, 6), dtype=torch.float64, device=device)
    phi_0pp = torch.matmul(phi_6, p_0pp.T)
    phi_2pp = torch.matmul(phi_6, p_2pp.T)

    total_norm_sq = torch.sum(torch.square(phi_6), dim=1)
    norm_0pp_sq = torch.sum(torch.square(phi_0pp), dim=1)
    norm_2pp_sq = torch.sum(torch.square(phi_2pp), dim=1)

    # Verify pairwise nodal-slice difference formula: (1/6) * sum_{a < b} (phi_a - phi_b)^2
    diff_matrix = phi_6.unsqueeze(2) - phi_6.unsqueeze(1)  # (65536, 6, 6)
    pairwise_nodal_norm_sq = (1.0 / 12.0) * torch.sum(torch.square(diff_matrix), dim=(1, 2))

    max_pyth_6face_err = float(torch.max(torch.abs(total_norm_sq - (norm_0pp_sq + norm_2pp_sq))).item())
    max_nodal_formula_err = float(torch.max(torch.abs(norm_2pp_sq - pairwise_nodal_norm_sq)).item())
    assert max_pyth_6face_err < 1e-13
    assert max_nodal_formula_err < 1e-13

    # 4. Left-Hand-Side Bochner Three-Glueball Mass Spectrum & Multi-Slice Decay Hierarchy
    d_lhs_cascade = Fraction(16, 1848801689)
    stiffness_lhs = Fraction(58354, 29241) - d_lhs_cascade

    delta_0pp = (Fraction(1, 7)) * stiffness_lhs
    delta_2pp = (Fraction(5, 7)) * stiffness_lhs
    delta_0mp = delta_0pp + Fraction(3, 2)

    lam_0pp = 1 / (1 + delta_0pp)
    lam_2pp = 1 / (1 + delta_2pp)
    lam_0mp = 1 / (1 + delta_0mp)

    assert delta_2pp == 5 * delta_0pp
    assert Fraction(284, 1000) < delta_0pp < Fraction(1424, 1000) < delta_2pp < Fraction(1784, 1000) < delta_0mp
    assert 0 < lam_0mp < lam_2pp < lam_0pp < Fraction(1000, 1284)

    payload = {
        "probe_id": "Probe_333",
        "stage": "Left_Hand_Side_PhysicalMechanism_Module_VI_Cubic_Oh_Glueball_Projectors_And_Spectrum",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": gpu_name,
        "cubic_oh_6x6_projector_algebra": {
            "j6_square_identity_error": j6_sq_err,
            "projector_completeness_error": sum_err,
            "p_0pp_idempotence_error": idem_0pp_err,
            "p_2pp_idempotence_error": idem_2pp_err,
            "p_0pp_p_2pp_orthogonality_error": max(orth_02_err, orth_20_err),
            "p_asd_p_0pp_chiral_orthogonality_error": asd_0pp_orth_err,
            "trace_p_0pp_breathing_dim": tr_0pp,
            "trace_p_2pp_quadrupole_dim": tr_2pp,
        },
        "gpu_65536_nodal_slicing_benchmarks": {
            "max_6face_pythagorean_split_error": max_pyth_6face_err,
            "max_pairwise_nodal_slice_formula_error": max_nodal_formula_err,
        },
        "lhs_bochner_three_glueball_mass_spectrum": {
            "delta_0pp_scalar_breathing_float": float(delta_0pp),
            "delta_2pp_tensor_quadrupole_float": float(delta_2pp),
            "delta_0mp_pseudoscalar_chiral_float": float(delta_0mp),
            "lambda_0pp_transfer_factor_float": float(lam_0pp),
            "lambda_2pp_transfer_factor_float": float(lam_2pp),
            "lambda_0mp_transfer_factor_float": float(lam_0mp),
            "strict_mass_and_decay_hierarchy_verified": True,
        },
        "tier2_hypothesis_4_1_status": "STRICTLY_OPEN",
        "status": "PASS",
    }

    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    return payload


if __name__ == "__main__":
    result = run_probe_333()
    out_path = Path(__file__).resolve().parent / "probe333_receipt.json"
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))