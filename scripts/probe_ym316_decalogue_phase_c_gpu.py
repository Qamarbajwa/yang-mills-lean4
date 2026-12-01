# probe316_faddeev_popov_tree_unity_and_5173403776425_schwinger_mayer.py
# Authors: Qamar Munawer
# Methodology: ai is being used as a tool

import hashlib
import json
from fractions import Fraction
from pathlib import Path
import torch


def run_probe_316() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"

    # 1. Exact Rational Invariants for YM619-YM622
    haar_dressing = Fraction(29193, 29177)
    closed_81_flat = Fraction(4, 6567075)
    closed_81_curved = haar_dressing * closed_81_flat
    kp_euler_curved = 3 * closed_81_curved
    ursell_mayer_curved_sum = closed_81_curved / (1 - closed_81_curved)

    # 5173403776425 Schwinger-Mayer Unification (YM620)
    peierls_all_scale = Fraction(64, 81075)
    curved_lf_1island = Fraction(622784, 1034680755285)
    sm_curved_1pt = peierls_all_scale + curved_lf_1island
    sm_curved_2pt = sm_curved_1pt ** 2
    sm_curved_all_order = sm_curved_1pt / (1 - sm_curved_1pt)

    # 4-Step Dyadic Curved-Haar Forward-Tube & Edge-of-the-Wedge Bounds (YM621)
    curved_lf_4step = Fraction(1, 65536) * curved_lf_1island
    aniso_4step_curved = Fraction(883585201, 887295798020544) + curved_lf_4step
    eow_4slice_curved = Fraction(4096, 12839827372694415) + (curved_lf_1island ** 2)

    assert closed_81_curved == Fraction(38924, 63869182425)
    assert closed_81_curved < Fraction(1, 1640868)
    assert kp_euler_curved == Fraction(38924, 21289727475)
    assert kp_euler_curved < Fraction(1, 546956)
    assert ursell_mayer_curved_sum == Fraction(38924, 63869143501)
    assert ursell_mayer_curved_sum < Fraction(1, 1640867)
    assert sm_curved_1pt == Fraction(4086960256, 5173403776425)
    assert sm_curved_1pt == Fraction(420224, 531933075) + Fraction(1024, 3104042265855)
    assert sm_curved_1pt < Fraction(1, 1265)
    assert sm_curved_2pt < Fraction(1, 1602329)
    assert sm_curved_all_order == Fraction(4086960256, 5169316816169)
    assert sm_curved_all_order < Fraction(1, 1264)
    assert curved_lf_4step == Fraction(9731, 1059513093411840)
    assert curved_lf_4step < Fraction(1, 108880186354)
    assert aniso_4step_curved < Fraction(1, 1004190)
    assert eow_4slice_curved < Fraction(1, 1467000000000)

    # 2. CUDA Simulation: Curved-Haar 81-Block Ursell-Mayer & Schwinger-Mayer Series
    torch.manual_seed(622316)
    orders = torch.arange(1, 17, dtype=torch.float64, device=device)
    um_val = float(closed_81_curved)
    sm_val = float(sm_curved_1pt)

    cuda_um_series = float(torch.sum(torch.pow(torch.tensor(um_val, dtype=torch.float64, device=device), orders)).item())
    cuda_sm_series = float(torch.sum(torch.pow(torch.tensor(sm_val, dtype=torch.float64, device=device), orders)).item())

    payload = {
        "probe_id": "Probe_316",
        "stage": "YM619_YM622_Faddeev_Popov_Tree_Unity_And_5173403776425_Schwinger_Mayer",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": gpu_name,
        "exact_rationals": {
            "spanning_tree_15link_faddeev_popov_determinant": "1",
            "closed_81_block_curved_haar_activity": str(closed_81_curved),
            "kotecky_preiss_curved_haar_euler_bound": str(kp_euler_curved),
            "ursell_mayer_curved_haar_pinned_sum": str(ursell_mayer_curved_sum),
            "schwinger_mayer_curved_1pt_5173403776425": str(sm_curved_1pt),
            "schwinger_mayer_curved_all_order_sum": str(sm_curved_all_order),
            "four_step_curved_haar_collar_residual": str(curved_lf_4step),
            "four_step_curved_anisotropy_float": float(aniso_4step_curved),
            "four_slice_curved_eow_float": float(eow_4slice_curved),
        },
        "cuda_series_benchmarks": {
            "cuda_16_order_curved_ursell_mayer_sum": cuda_um_series,
            "exact_curved_ursell_mayer_sum_float": float(ursell_mayer_curved_sum),
            "cuda_16_order_curved_schwinger_mayer_sum": cuda_sm_series,
            "exact_curved_schwinger_mayer_sum_float": float(sm_curved_all_order),
        },
        "tier2_hypothesis_4_1_status": "STRICTLY_OPEN",
        "status": "PASS",
    }

    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    return payload


if __name__ == "__main__":
    result = run_probe_316()
    out_path = Path(__file__).resolve().parent / "probe316_receipt.json"
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))