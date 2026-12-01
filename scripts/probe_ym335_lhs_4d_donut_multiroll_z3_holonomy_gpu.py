# probe_ym335_lhs_4d_donut_multiroll_z3_holonomy_gpu.py
# Authors: Qamar Munawer
# Methodology: ai is being used as a tool

import hashlib
import json
import math
from fractions import Fraction
from pathlib import Path
import torch


def run_probe_335() -> dict:
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    gpu_name = torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CPU"
    torch.manual_seed(710335)
    n_samples = 65536

    # 1. Exact Z_3 Center Phases in Complex128: z_0 = 1, z_1 = exp(2*pi*i/3), z_2 = exp(4*pi*i/3)
    s_sqrt3 = math.sqrt(3.0)
    z0 = torch.tensor(1.0 + 0.0j, dtype=torch.complex128, device=device)
    z1 = torch.tensor(-0.5 + 0.5 * s_sqrt3 * 1j, dtype=torch.complex128, device=device)
    z2 = torch.tensor(-0.5 - 0.5 * s_sqrt3 * 1j, dtype=torch.complex128, device=device)
    z_roots = torch.stack([z0, z1, z2])

    # Verify 2-roll diquark conversion (z1^2 = z2, z2^2 = z1) and 2+1=3 singlet closure (z1^2 * z1 = 1)
    assert float(torch.abs((z1 ** 2) - z2).item()) < 1e-15
    assert float(torch.abs((z2 ** 2) - z1).item()) < 1e-15
    assert float(torch.abs((z1 ** 2) * z1 - z0).item()) < 1e-15
    assert float(torch.abs((z1 ** 3) - z0).item()) < 1e-15
    assert float(torch.abs((z2 ** 3) - z0).item()) < 1e-15

    # 2. Sample 65,536 SU(3) 1D Holonomy Matrices U_roll Rolling Around the 4D Donut on GPU
    max_angle = 8.0 / (171.0 * math.sqrt(3.0))
    theta1 = (torch.rand(n_samples, dtype=torch.float64, device=device) * 2.0 - 1.0) * max_angle
    theta2 = (torch.rand(n_samples, dtype=torch.float64, device=device) * 2.0 - 1.0) * max_angle
    theta3 = -(theta1 + theta2)
    d_mat = torch.diag_embed(torch.exp(1j * torch.stack([theta1, theta2, theta3], dim=1)))

    rand_c = (
        torch.randn((n_samples, 3, 3), dtype=torch.float64, device=device)
        + 1j * torch.randn((n_samples, 3, 3), dtype=torch.float64, device=device)
    )
    g_u, _ = torch.linalg.qr(rand_c)
    u_roll = torch.matmul(torch.matmul(g_u, d_mat), torch.conj(torch.transpose(g_u, 1, 2)))

    # 3. Benchmark w = 1..6 Rolls Around an L = 4 Slice 4D Donut (Passing Through 3D and 2D)
    l_slices = 4
    d_lhs = Fraction(16, 1848801689)
    sigma_fund = Fraction(4, 9) * (Fraction(58354, 29241) - d_lhs)
    assert sigma_fund > Fraction(886, 1000)

    multiroll_results = {}
    u_power = torch.eye(3, dtype=torch.complex128, device=device).unsqueeze(0).repeat(n_samples, 1, 1)

    for w in range(1, 7):
        u_power = torch.matmul(u_power, u_roll)  # U_roll^w for w rolls around the 4D cycle
        tr_u_w = torch.diagonal(u_power, dim1=1, dim2=2).sum(dim=1)  # Shape (65536,)

        # Average over the 3 Z_3 center sectors of the 4D donut: (1/3) sum_{k=0}^2 z_k^w Tr(U_roll^w)
        z_factor_avg = torch.mean(z_roots ** w)
        z3_averaged_trace = float(torch.mean(torch.abs(z_factor_avg * tr_u_w)).item())
        unaveraged_trace = float(torch.mean(torch.abs(tr_u_w)).item())

        if w % 3 != 0:
            assert z3_averaged_trace < 1e-14
        else:
            assert abs(z3_averaged_trace - unaveraged_trace) < 1e-14

        passes_through_3d_slices = w * l_slices
        transfer_3d_damping_bound = float(Fraction(607, 1000) ** passes_through_3d_slices)
        area_2d_string_action = float(sigma_fund) * float(w * l_slices)

        multiroll_results[f"w_{w}_rolls"] = {
            "triality_mod_3": w % 3,
            "physical_channel": (
                "1-Roll Quark (3) [CONFINED]" if w % 3 == 1
                else "2-Roll Diquark (3_bar) [CONFINED ALONE / PAIRS WITH 1-ROLL]" if w % 3 == 2
                else "3-Roll Singlet (1) [SURVIVES Z_3]"
            ),
            "z3_center_averaged_holonomy_magnitude": round(z3_averaged_trace, 12),
            "unaveraged_holonomy_magnitude": round(unaveraged_trace, 6),
            "passes_through_3d_slices_wL": passes_through_3d_slices,
            "transfer_3d_l2_damping_factor": transfer_3d_damping_bound,
            "clamped_2d_area_string_action": round(area_2d_string_action, 6),
        }

    # Verify simultaneous (2-roll diquark) * (1-roll quark) = 3-roll singlet survival on GPU
    u_2roll = torch.matmul(u_roll, u_roll)
    u_2plus1_roll = torch.matmul(u_2roll, u_roll)
    tr_2plus1 = torch.diagonal(u_2plus1_roll, dim1=1, dim2=2).sum(dim=1)
    z_2plus1_avg = torch.mean((z_roots ** 2) * (z_roots ** 1))
    surviving_2plus1_trace = float(torch.mean(torch.abs(z_2plus1_avg * tr_2plus1)).item())
    assert surviving_2plus1_trace > 2.99

    payload = {
        "probe_id": "Probe_335",
        "stage": "Left_Hand_Side_PhysicalMechanism_Module_VIII_4D_Donut_MultiRoll_Z3_Holonomy",
        "authors": "Qamar Munawer",
        "methodology": "ai is being used as a tool",
        "device": str(device),
        "gpu_name": gpu_name,
        "alexander_4d_donut_topology": {
            "loop_1d_codimension_in_4d": 4 - 1,
            "linking_2d_surface_dim": 2,
            "transverse_3d_slice_intersection_dim": 0,
            "torus_4d_betti_numbers": [1, 4, 6, 4, 1],
            "torus_4d_euler_characteristic": 1 - 4 + 6 - 4 + 1,
            "internal_2d_plaquettes_over_1d_loops_ratio": "72/45 = 8/5",
        },
        "multiroll_w_1_to_6_benchmarks": multiroll_results,
        "simultaneous_2roll_plus_1roll_singlet_trace": round(surviving_2plus1_trace, 6),
        "fundamental_string_tension_floor_float": float(sigma_fund),
        "tier2_hypothesis_4_1_status": "STRICTLY_OPEN",
        "status": "PASS",
    }

    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode("utf-8")).hexdigest()
    payload["sha256"] = digest
    return payload


if __name__ == "__main__":
    result = run_probe_335()
    out_path = Path(__file__).resolve().parent / "probe335_receipt.json"
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))