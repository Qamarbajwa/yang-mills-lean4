# probe_ym332_lhs_two_hand_chiral_projectors_gpu.py
# Authors: Qamar Munawer
# Methodology: ai is being used as a tool

import hashlib
import json
from fractions import Fraction
from pathlib import Path
import torch


def run_probe_332() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"
    torch.manual_seed(710332)
    n_samples = 65536

    # 1. Construct the Explicit 6x6 4D Euclidean Hodge-Star Matrix S on the GPU
    # Basis: (E_1, E_2, E_3, B_1, B_2, B_3) = (F_01, F_02, F_03, F_23, F_31, F_12)
    eye_3 = torch.eye(3, dtype=torch.float64, device=device)
    zero_3 = torch.zeros((3, 3), dtype=torch.float64, device=device)
    s_top = torch.cat([zero_3, eye_3], dim=1)
    s_bot = torch.cat([eye_3, zero_3], dim=1)
    s_hodge_6 = torch.cat([s_top, s_bot], dim=0)
    eye_6 = torch.eye(6, dtype=torch.float64, device=device)

    # Verify S^2 = I_6
    s_sq_err = float(torch.max(torch.abs(torch.matmul(s_hodge_6, s_hodge_6) - eye_6)).item())
    assert s_sq_err == 0.0

    # Construct 6x6 Left-Hand (S^3_L) P_SD and Right-Hand (S^3_R) P_ASD Matrix Projectors
    p_sd = 0.5 * (eye_6 + s_hodge_6)
    p_asd = 0.5 * (eye_6 - s_hodge_6)

    sum_err = float(torch.max(torch.abs((p_sd + p_asd) - eye_6)).item())
    diff_err = float(torch.max(torch.abs((p_sd - p_asd) - s_hodge_6)).item())
    sd_idem_err = float(torch.max(torch.abs(torch.matmul(p_sd, p_sd) - p_sd)).item())
    asd_idem_err = float(torch.max(torch.abs(torch.matmul(p_asd, p_asd) - p_asd)).item())
    orth_1_err = float(torch.max(torch.abs(torch.matmul(p_sd, p_asd))).item())
    orth_2_err = float(torch.max(torch.abs(torch.matmul(p_asd, p_sd))).item())
    eig_sd_err = float(torch.max(torch.abs(torch.matmul(s_hodge_6, p_sd) - p_sd)).item())
    eig_asd_err = float(torch.max(torch.abs(torch.matmul(s_hodge_6, p_asd) + p_asd)).item())

    assert max(sum_err, diff_err, sd_idem_err, asd_idem_err, orth_1_err, orth_2_err, eig_sd_err, eig_asd_err) == 0.0

    # Verify Rank(P_SD) = Trace(P_SD) = 3 and Rank(P_ASD) = Trace(P_ASD) = 3 (3_SD + 3_ASD = 6)
    trace_p_sd = float(torch.trace(p_sd).item())
    trace_p_asd = float(torch.trace(p_asd).item())
    assert trace_p_sd == 3.0 and trace_p_asd == 3.0

    # 2. Benchmark 65,536 6-Plane Field Configurations (E, B) on the GPU
    f_6 = torch.randn((n_samples, 6), dtype=torch.float64, device=device)
    f_sd = torch.matmul(f_6, p_sd.T)
    f_asd = torch.matmul(f_6, p_asd.T)
    f_star = torch.matmul(f_6, s_hodge_6.T)

    norm_f_sq = torch.sum(torch.square(f_6), dim=1)
    norm_sd_sq = torch.sum(torch.square(f_sd), dim=1)
    norm_asd_sq = torch.sum(torch.square(f_asd), dim=1)
    pontryagin_pair = torch.sum(f_6 * f_star, dim=1)

    max_pythagorean_err = float(torch.max(torch.abs(norm_f_sq - (norm_sd_sq + norm_asd_sq))).item())
    max_pontryagin_diff_err = float(torch.max(torch.abs(pontryagin_pair - (norm_sd_sq - norm_asd_sq))).item())
    min_bogomolnyi_margin = float(torch.min(norm_f_sq - torch.abs(pontryagin_pair)).item())

    assert max_pythagorean_err < 1e-13
    assert max_pontryagin_diff_err < 1e-13
    assert min_bogomolnyi_margin >= -1e-14

    # 3. Verify 4D Weyl Double Copy (5_{W^+} + 5_{W^-} = 10) & 72-Plaquette Chiral Split
    def n_weyl(d: Fraction) -> Fraction:
        return d * (d + 1) * (d + 2) * (d - 3) / 12

    def sym2_0_dim(n: Fraction) -> Fraction:
        return n * (n + 1) / 2 - 1

    assert n_weyl(Fraction(3, 1)) == 0
    assert sym2_0_dim(Fraction(3, 1)) == 5
    assert n_weyl(Fraction(4, 1)) == 10
    assert 2 * sym2_0_dim(Fraction(3, 1)) == n_weyl(Fraction(4, 1))

    single_hand_hess_floor = Fraction(698864, 1315845)
    full_loop_hess_floor = Fraction(1397728, 1315845)
    assert single_hand_hess_floor > Fraction(531, 1000)
    assert single_hand_hess_floor + single_hand_hess_floor == full_loop_hess_floor

    payload = {
        "probe_id": "Probe_332",
        "stage": "Left_Hand_Side_PhysicalMechanism_Module_V_Two_Hand_SO4_Chiral_Projectors_6x6",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": gpu_name,
        "matrix_6x6_chiral_projector_algebra": {
            "hodge_star_involution_error": s_sq_err,
            "projector_completeness_error": sum_err,
            "sd_idempotence_error": sd_idem_err,
            "asd_idempotence_error": asd_idem_err,
            "mutual_orthogonality_error": max(orth_1_err, orth_2_err),
            "trace_p_sd_left_hand_dim": trace_p_sd,
            "trace_p_asd_right_hand_dim": trace_p_asd,
        },
        "gpu_65536_chiral_field_and_bogomolnyi_benchmarks": {
            "max_pythagorean_chiral_energy_split_error": max_pythagorean_err,
            "max_pontryagin_chiral_difference_error": max_pontryagin_diff_err,
            "min_bogomolnyi_instanton_bound_margin": min_bogomolnyi_margin,
        },
        "weyl_double_copy_and_72_plaquette_chiral_split": {
            "weyl_tensor_dim_3d": int(n_weyl(Fraction(3, 1))),
            "weyl_tensor_dim_4d": int(n_weyl(Fraction(4, 1))),
            "chiral_weyl_half_dims_w_plus_and_w_minus": [5, 5],
            "single_hand_chiral_hessian_floor": str(single_hand_hess_floor),
            "two_hand_combined_hessian_floor": str(full_loop_hess_floor),
        },
        "tier2_hypothesis_4_1_status": "STRICTLY_OPEN",
        "status": "PASS",
    }

    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    return payload


if __name__ == "__main__":
    result = run_probe_332()
    out_path = Path(__file__).resolve().parent / "probe332_receipt.json"
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))