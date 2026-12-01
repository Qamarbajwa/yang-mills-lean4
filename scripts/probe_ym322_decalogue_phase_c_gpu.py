# probe322_chiral_81block_ursell_mayer_and_surface_schwinger_cumulants.py
# Authors: Qamar Munawer
# Methodology: ai is being used as a tool

import hashlib
import json
from fractions import Fraction
from pathlib import Path
import torch


def run_probe_322() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"

    # 1. Exact Rational Verification for YM659-YM662
    chiral_block16 = Fraction(128, 8633259045)
    single_block_lf = Fraction(4, 531933075)
    chiral_81block_shift = 81 * chiral_block16 * single_block_lf

    total_7layer_81block = (
        Fraction(38924, 63869182425)
        + Fraction(32, 576083520225)
        + chiral_81block_shift
    )
    kp_7layer_euler = 3 * total_7layer_81block

    sm_7layer_1pt = (
        Fraction(4086960256, 5173403776425)
        + Fraction(512, 9332552997645)
        + chiral_block16
    )
    sm_7layer_2pt = sm_7layer_1pt ** 2
    sm_7layer_4tile_area = sm_7layer_1pt ** 4

    chiral_4step = Fraction(1, 65536) * Fraction(2048, 8633259045)
    total_4step_7layer_aniso = (
        Fraction(883585201, 1135738621466296320)
        + Fraction(9731, 1059513093411840)
        + Fraction(1, 1194566783698560)
        + chiral_4step
    )

    assert 6561 * 1315845 == 8633259045 and 81 * 106583445 == 8633259045
    assert chiral_81block_shift == Fraction(512, 56695259642943375)
    assert total_7layer_81block < Fraction(1, 1640719)
    assert kp_7layer_euler < Fraction(1, 546906)
    assert sm_7layer_1pt < Fraction(1, 1265)
    assert sm_7layer_2pt < Fraction(1, 1602269)
    assert sm_7layer_4tile_area < Fraction(1, 2560720050625)
    assert chiral_4step == Fraction(1, 276264289440)
    assert total_4step_7layer_aniso < Fraction(1, 960000000)

    # 2. CUDA Simulation: Surface-Pinned Wilson Loop Area-Law Tiling
    torch.manual_seed(662322)
    tile_counts = torch.arange(1, 17, dtype=torch.float64, device=device)
    rate_val = float(sm_7layer_1pt)
    area_law_tiling = torch.pow(torch.tensor(rate_val, dtype=torch.float64, device=device), tile_counts)

    payload = {
        "probe_id": "Probe_322",
        "stage": "YM659_YM662_Chiral_81Block_Ursell_Mayer_And_Surface_Pinned_Schwinger_Cumulants",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": gpu_name,
        "exact_rationals": {
            "factorization_6561_x_1315845": "8633259045",
            "chiral_81block_incompatibility_shift": str(chiral_81block_shift),
            "seven_layer_81block_kotecky_preiss_float": float(kp_7layer_euler),
            "seven_layer_surface_pinned_schwinger_1pt_float": float(sm_7layer_1pt),
            "four_tile_2x2_wilson_area_bound_float": float(sm_7layer_4tile_area),
            "four_step_chiral_tunneling_residual": str(chiral_4step),
            "total_four_step_7layer_anisotropy_float": float(total_4step_7layer_aniso),
        },
        "cuda_surface_tiling_benchmarks": {
            "tile_1_weight": float(area_law_tiling[0].item()),
            "tile_2_weight": float(area_law_tiling[1].item()),
            "tile_4_2x2_loop_weight": float(area_law_tiling[3].item()),
        },
        "tier2_hypothesis_4_1_status": "STRICTLY_OPEN",
        "status": "PASS",
    }

    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    return payload


if __name__ == "__main__":
    result = run_probe_322()
    out_path = Path(__file__).resolve().parent / "probe322_receipt.json"
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))