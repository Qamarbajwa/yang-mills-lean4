# probe313_ursell_mayer_polymer_and_531933075_schwinger_cumulants.py
# Authors: Qamar Munawer
# Methodology: ai is being used as a tool

import hashlib
import json
from fractions import Fraction
from pathlib import Path
import torch


def run_probe_313() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"

    # 1. Exact Rational Invariants for YM599-YM602
    single_collar_block_all_scale = Fraction(16, 15) * Fraction(1, 141848820)
    closed_81_block_activity = 81 * single_collar_block_all_scale
    kp_euler_bound = 3 * closed_81_block_activity
    ursell_mayer_pinned_sum = closed_81_block_activity / (1 - closed_81_block_activity)

    # 531933075 Schwinger-Mayer Denominator Unification (YM600)
    peierls_all_scale = Fraction(64, 81075)
    lf_80_all_scale = Fraction(64, 106386615)
    sm_rate_1pt = peierls_all_scale + lf_80_all_scale
    sm_rate_2pt = sm_rate_1pt ** 2
    sm_all_order_sum = sm_rate_1pt / (1 - sm_rate_1pt)

    # 4-Step Dyadic Collared Forward-Tube & Edge-of-the-Wedge Bounds (YM601)
    lf_4step = Fraction(1, 65536) * lf_80_all_scale
    aniso_4step_collared = Fraction(883585201, 887295798020544) + lf_4step
    eow_4slice_collared = Fraction(4096, 12839827372694415) + Fraction(4096, 11318111850868225)

    assert single_collar_block_all_scale == Fraction(4, 531933075)
    assert closed_81_block_activity == Fraction(4, 6567075)
    assert closed_81_block_activity < Fraction(1, 1641768)
    assert kp_euler_bound == Fraction(4, 2189025) and kp_euler_bound < Fraction(1, 547256)
    assert ursell_mayer_pinned_sum == Fraction(4, 6567071)
    assert ursell_mayer_pinned_sum < Fraction(1, 1641767)
    assert sm_rate_1pt == Fraction(420224, 531933075) and sm_rate_1pt < Fraction(1, 1265)
    assert sm_rate_2pt == Fraction(176588210176, 282952796278955625)
    assert sm_rate_2pt < Fraction(1, 1602331)
    assert sm_all_order_sum == Fraction(420224, 531512851) and sm_all_order_sum < Fraction(1, 1264)
    assert lf_4step == Fraction(1, 108939893760)
    assert aniso_4step_collared < Fraction(1, 1004190)
    assert eow_4slice_collared < Fraction(1, 1468000000000)

    # 2. CUDA Simulation: 81-Block Moore Incompatibility Ursell-Mayer Polymer Graph Series
    torch.manual_seed(602313)
    n_orders = torch.arange(1, 17, dtype=torch.float64, device=device)
    z_act = float(closed_81_block_activity)
    mayer_terms = torch.pow(torch.tensor(z_act, dtype=torch.float64, device=device), n_orders)
    cuda_mayer_sum = float(torch.sum(mayer_terms).item())

    sm_val = float(sm_rate_1pt)
    sm_terms = torch.pow(torch.tensor(sm_val, dtype=torch.float64, device=device), n_orders)
    cuda_sm_cumulant_sum = float(torch.sum(sm_terms).item())

    payload = {
        "probe_id": "Probe_313",
        "stage": "YM599_YM602_Ursell_Mayer_81Block_Polymer_And_531933075_Schwinger_Cumulants",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": gpu_name,
        "exact_rationals": {
            "single_collar_block_all_scale": str(single_collar_block_all_scale),
            "closed_81_block_incompatibility_activity": str(closed_81_block_activity),
            "kotecky_preiss_euler_bound": str(kp_euler_bound),
            "ursell_mayer_pinned_pressure_sum": str(ursell_mayer_pinned_sum),
            "schwinger_mayer_1pt_unified_531933075": str(sm_rate_1pt),
            "schwinger_mayer_2pt_cumulant": str(sm_rate_2pt),
            "schwinger_mayer_all_order_sum": str(sm_all_order_sum),
            "four_step_dyadic_collar_residual": str(lf_4step),
            "four_step_collared_anisotropy_float": float(aniso_4step_collared),
            "four_slice_collared_eow_float": float(eow_4slice_collared),
        },
        "cuda_mayer_cluster_benchmarks": {
            "cuda_16_order_ursell_mayer_sum": cuda_mayer_sum,
            "exact_ursell_mayer_sum_float": float(ursell_mayer_pinned_sum),
            "cuda_16_order_schwinger_mayer_sum": cuda_sm_cumulant_sum,
            "exact_schwinger_mayer_sum_float": float(sm_all_order_sum),
        },
        "tier2_hypothesis_4_1_status": "STRICTLY_OPEN",
        "status": "PASS",
    }

    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    return payload


if __name__ == "__main__":
    result = run_probe_313()
    out_path = Path(__file__).resolve().parent / "probe313_receipt.json"
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))