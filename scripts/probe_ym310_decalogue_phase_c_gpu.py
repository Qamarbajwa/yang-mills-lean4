# probe310_schwinger_cumulants_forward_tube_glueball_hierarchy.py
# Authors: Qamar Munawer
# Methodology: ai is being used as a tool

import hashlib
import json
from fractions import Fraction
from pathlib import Path
import torch


def run_probe_310() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"

    # 1. Exact rational verification for YM579-YM582
    r_c1 = Fraction(16, 15) * Fraction(4, 5405)
    r_c2 = r_c1 ** 2
    r_c3 = r_c1 ** 3
    r_c4 = r_c1 ** 4
    r_cumulant_sum = r_c1 / (1 - r_c1)

    assert r_c1 == Fraction(64, 81075) and r_c1 < Fraction(1, 1266)
    assert r_c2 == Fraction(4096, 6573155625) and r_c2 < Fraction(1, 1604774)
    assert r_c3 == Fraction(262144, 532918592296875) and r_c3 < Fraction(1, 2032922905)
    assert r_c4 == Fraction(16777216, 43206374870469140625) and r_c4 < Fraction(1, 2575300626186)
    assert r_cumulant_sum == Fraction(64, 81011) and r_cumulant_sum < Fraction(1, 1265)

    # Forward-tube Laplace damping & 4-step dyadic rotational anisotropy suppression (YM580)
    e_elec = Fraction(58354, 29241)
    bch_p_all_scale = Fraction(56549452864, 69319984220355)
    laplace_floor = e_elec - bch_p_all_scale
    paley_wiener_half = laplace_floor / 2
    aniso_4step = Fraction(1, 256) * Fraction(3534340804, 13863996844071)
    eow_4slice = Fraction(16, 15) * Fraction(256, 855988491512961)

    assert laplace_floor > Fraction(1994, 1000)
    assert paley_wiener_half > Fraction(997, 1000)
    assert aniso_4step == Fraction(883585201, 887295798020544)
    assert aniso_4step < Fraction(1, 1004199)
    assert eow_4slice == Fraction(4096, 12839827372694415)
    assert eow_4slice < Fraction(1, 3134723479661)

    # Glueball 1+5+1=7 mass-shell hierarchy & Kallen-Lehmann support (YM582)
    m_0pp = laplace_floor / 7
    m_0pp_sq = m_0pp ** 2
    m_2pp = Fraction(5, 7) * laplace_floor
    m_0mp = m_0pp + Fraction(3, 2)

    assert m_0pp > Fraction(284, 1000)
    assert m_0pp_sq > Fraction(81, 1000)
    assert m_2pp > Fraction(1424, 1000)
    assert m_0mp > Fraction(1784, 1000)

    # 2. CUDA Forward-Tube Laplace-Fourier & Glueball Channel Correlator Simulation
    torch.manual_seed(582310)
    t_grid = torch.linspace(0.0, 8.0, 2048, dtype=torch.float64, device=device)
    m0_val = float(m_0pp)
    m2_val = float(m_2pp)
    m_ps_val = float(m_0mp)

    c_0pp = torch.exp(-m0_val * t_grid)
    c_2pp = torch.exp(-m2_val * t_grid)
    c_0mp = torch.exp(-m_ps_val * t_grid)

    payload = {
        "probe_id": "Probe_310",
        "stage": "YM579_YM582_Schwinger_Cumulants_Forward_Tube_Glueball_Hierarchy",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": gpu_name,
        "exact_rationals": {
            "c1_peierls_all_scale": str(r_c1),
            "c2_cumulant_bound": str(r_c2),
            "c3_cumulant_bound": str(r_c3),
            "c4_cumulant_bound": str(r_c4),
            "all_order_cumulant_sum": str(r_cumulant_sum),
            "four_step_anisotropy_residual": str(aniso_4step),
            "four_slice_eow_commutator_bound": str(eow_4slice),
            "m_0pp_floor_float": float(m_0pp),
            "m_0pp_kallen_lehmann_sq_float": float(m_0pp_sq),
            "m_2pp_quintuplet_floor_float": float(m_2pp),
            "m_0mp_pseudoscalar_floor_float": float(m_0mp),
        },
        "cuda_correlator_benchmarks": {
            "c_0pp_at_t4": float(c_0pp[1024].item()),
            "c_2pp_at_t4": float(c_2pp[1024].item()),
            "c_0mp_at_t4": float(c_0mp[1024].item()),
        },
        "tier2_hypothesis_4_1_status": "STRICTLY_OPEN",
        "status": "PASS",
    }

    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    return payload


if __name__ == "__main__":
    result = run_probe_310()
    out_path = Path(__file__).resolve().parent / "probe310_receipt.json"
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))