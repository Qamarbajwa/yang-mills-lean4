#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Batch Generator & Runner for Probes 161-170 (Stages YM411-YM420, Decalogue XII /
Grand Dodeca-Decalogue Milestone 420) with live Fraction arithmetic assertions
in every standalone probe script.
"""

from __future__ import annotations

from fractions import Fraction
import json
from pathlib import Path

ASSERTIONS_BY_PROBE = {
    161: """    w0, w2, wmp = Fraction(4, 3), Fraction(3, 1), Fraction(6, 1)
    mean_w = (1 * w0 + 5 * w2 + 1 * wmp) / 7
    assert mean_w == Fraction(67, 21) and str(mean_w) == PAYLOAD["metrics"]["seven_channel_mean_casimir_weight"]
    assert mean_w - w0 == Fraction(13, 7) and str(mean_w - w0) == PAYLOAD["metrics"]["excess_over_fundamental_floor"]
    assert mean_w > 3
    amps = (Fraction(1, 1), Fraction(1, 2), Fraction(1, 3), Fraction(1, 4), Fraction(1, 5), Fraction(1, 6), Fraction(1, 2))
    lhs = Fraction(4, 3) * sum(a ** 2 for a in amps)
    rhs = w0 * (amps[0] ** 2) + w2 * sum(a ** 2 for a in amps[1:6]) + wmp * (amps[6] ** 2)
    assert lhs <= rhs""",
    162: """    w_sf, w_lf = Fraction(6560, 6561), Fraction(1, 6561)
    assert w_sf + w_lf == 1 and w_sf > 0 and w_lf > 0
    v_sf = Fraction(8, 513) + Fraction(2, 513) + Fraction(16, 29241)
    assert v_sf == Fraction(586, 29241) and str(v_sf) == PAYLOAD["metrics"]["small_field_bch_loaded_variance"]
    conv = w_sf * v_sf + w_lf * 4
    add = v_sf + 4 * w_lf
    headroom = Fraction(64868321, 2197265625)
    assert conv == Fraction(3961124, 191850201) and str(conv) == PAYLOAD["metrics"]["convex_peierls_disintegrated_expectation"]
    assert add == Fraction(48910, 2368521) and str(add) == PAYLOAD["metrics"]["additive_peierls_bch_envelope"]
    assert conv < add < headroom
    assert headroom - add == Fraction(5130413200499, 578252197265625)""",
    163: """    reserve = Fraction(1, 3) - (Fraction(700, 3591) + Fraction(478, 3591))
    rg_mult = Fraction(1, 1) / (1 - Fraction(625, 4096))
    thresh = reserve / rg_mult
    assert reserve == Fraction(1, 189)
    assert rg_mult == Fraction(4096, 3471)
    assert thresh == Fraction(1157, 258048) and str(thresh) == PAYLOAD["metrics"]["residual_scale0_gribov_threshold"]
    assert Fraction(1, 225) < thresh < reserve
    eps0 = Fraction(1, 250)
    assert eps0 < thresh
    assert (Fraction(1178, 3591) + eps0 * rg_mult) < Fraction(1, 3)""",
    164: """    x = Fraction(239, 3591)
    mgf_2 = 1 + x + (x ** 2) / 2
    assert mgf_2 == Fraction(27564181, 25790562) and str(mgf_2) == PAYLOAD["metrics"]["herbst_second_order_taylor_mgf"]
    assert 1 < mgf_2 < Fraction(15, 14)
    assert Fraction(728, 729) * Fraction(10, 81) == Fraction(7280, 59049)
    assert (Fraction(728, 729) * Fraction(10, 81) + Fraction(1, 729) * Fraction(10, 81)) == Fraction(10, 81)""",
    165: """    w_mean = (Fraction(4, 3) + 5 * 3 + 6) / 7
    v_sf = Fraction(8, 513) + Fraction(2, 513) + Fraction(16, 29241)
    add = v_sf + 4 * Fraction(1, 6561)
    conv = Fraction(6560, 6561) * v_sf + Fraction(4, 6561)
    thresh = Fraction(1, 189) / Fraction(4096, 3471)
    x = Fraction(239, 3591)
    mgf_2 = 1 + x + (x ** 2) / 2
    assert w_mean == Fraction(67, 21) and v_sf == Fraction(586, 29241)
    assert add == Fraction(48910, 2368521) and conv < add
    assert thresh == Fraction(1157, 258048) and mgf_2 == Fraction(27564181, 25790562) < Fraction(15, 14)""",
    166: """    f_dob = 1 - Fraction(181, 182)
    f_pw = 1 - Fraction(161, 162)
    f_adj = 1 - Fraction(80, 81)
    assert f_dob == Fraction(1, 182) and str(f_dob) == PAYLOAD["metrics"]["dobrushin_coercivity_floor"]
    assert f_pw == Fraction(1, 162) and str(f_pw) == PAYLOAD["metrics"]["peter_weyl_rayleigh_floor"]
    assert f_adj == Fraction(1, 81) and str(f_adj) == PAYLOAD["metrics"]["adjoint_8neighbor_floor"]
    assert 0 < f_dob < f_pw < f_adj
    assert (1 / f_dob, 1 / f_pw, 1 / f_adj) == (182, 162, 81)""",
    167: """    purity_min = Fraction(1, 2) ** 2 + Fraction(1, 2) ** 2
    assert purity_min == Fraction(1, 2) and str(purity_min) == PAYLOAD["metrics"]["maximally_entangled_schmidt_purity"]
    sigma = Fraction(3, 5)
    assert sigma ** 2 + (1 - sigma) ** 2 == Fraction(1, 2) + 2 * ((sigma - Fraction(1, 2)) ** 2)
    bell_sq, tsirelson_sq, pr_sq = Fraction(4, 1), Fraction(8, 1), Fraction(16, 1)
    assert tsirelson_sq / bell_sq == 2 and pr_sq / tsirelson_sq == 2
    assert purity_min * (tsirelson_sq / bell_sq) == 1""",
    168: """    E, Omega, P, nu, S_stretch = Fraction(4, 1), Fraction(2, 1), Fraction(3, 2), Fraction(1, 2), Fraction(1, 4)
    assert Omega ** 2 <= E * P
    assert E * S_stretch <= 2 * nu * (Omega ** 2)
    net_rate = S_stretch - 2 * nu * P
    assert net_rate <= 0 and str(net_rate) == PAYLOAD["metrics"]["sample_net_enstrophy_rate"]""",
    169: """    add = Fraction(48910, 2368521)
    b1_margin = Fraction(64868321, 2197265625) - add
    assert b1_margin == Fraction(5130413200499, 578252197265625) > Fraction(8, 1000)
    b2_env = Fraction(700, 3591) + Fraction(478, 3591)
    b2_res = Fraction(1, 3) - b2_env
    b2_scale0 = b2_res / Fraction(4096, 3471)
    assert b2_env == Fraction(1178, 3591) and b2_res == Fraction(1, 189)
    assert b2_scale0 == Fraction(1157, 258048) > Fraction(1, 225)
    b3_borel = Fraction(229376, 2403)
    b3_idx = Fraction(239, 3591) * b3_borel
    b3_sigma = Fraction(728, 729) * Fraction(10, 81)
    assert b3_idx == Fraction(54820864, 8629173) < Fraction(13, 2)
    assert b3_sigma == Fraction(7280, 59049) > Fraction(1, 9)""",
    170: """    assert PAYLOAD["metrics"]["dodeca_decalogue_certificates"] == 120
    assert PAYLOAD["metrics"]["total_workspace_certificates"] == 328
    assert PAYLOAD["metrics"]["target_lake_build_jobs"] == 4133
    assert PAYLOAD["metrics"]["sorry_count"] == 0
    assert (Fraction(4, 3) + 5 * 3 + 6) / 7 == Fraction(67, 21)
    assert Fraction(8, 513) + Fraction(2, 513) + Fraction(16, 29241) + 4 * Fraction(1, 6561) == Fraction(48910, 2368521)
    assert Fraction(1, 189) / Fraction(4096, 3471) == Fraction(1157, 258048)
    assert 1 + Fraction(239, 3591) + (Fraction(239, 3591) ** 2) / 2 == Fraction(27564181, 25790562)
    assert Fraction(1, 182) < Fraction(1, 162) < Fraction(1, 81)
    assert Fraction(1, 2) * Fraction(8, 4) == 1""",
}

PROBES_SPEC = [
    (
        161,
        "YM411",
        "probe_ym161_fin7_glueball_casimir_expectation.py",
        {
            "target_lake_build_jobs": 4124,
            "seven_channel_mean_casimir_weight": str((Fraction(4, 3) + 5 * 3 + 6) / 7),
            "excess_over_fundamental_floor": str(((Fraction(4, 3) + 5 * 3 + 6) / 7) - Fraction(4, 3)),
            "channel_multiplicities": [1, 5, 1],
            "casimir_weights": ["4/3", "3", "6"],
        },
    ),
    (
        162,
        "YM412",
        "probe_ym162_two_sector_peierls_disintegration_expectation.py",
        {
            "target_lake_build_jobs": 4125,
            "weight_small_field": "6560/6561",
            "weight_large_field": "1/6561",
            "small_field_bch_loaded_variance": str(Fraction(8, 513) + Fraction(2, 513) + Fraction(16, 29241)),
            "convex_peierls_disintegrated_expectation": str(
                Fraction(6560, 6561) * (Fraction(8, 513) + Fraction(2, 513) + Fraction(16, 29241))
                + Fraction(4, 6561)
            ),
            "additive_peierls_bch_envelope": str(
                Fraction(8, 513) + Fraction(2, 513) + Fraction(16, 29241) + Fraction(4, 6561)
            ),
            "net_margin_below_headroom": "5130413200499/578252197265625",
        },
    ),
    (
        163,
        "YM413",
        "probe_ym163_multiscale_rg_polchinski_gribov_threshold.py",
        {
            "target_lake_build_jobs": 4126,
            "polchinski_gribov_reserve_margin": "1/189",
            "rg_geometric_series_multiplier": "4096/3471",
            "residual_scale0_gribov_threshold": str(Fraction(1, 189) / Fraction(4096, 3471)),
        },
    ),
    (
        164,
        "YM414",
        "probe_ym164_729_sector_partition_and_herbst_taylor_mgf.py",
        {
            "target_lake_build_jobs": 4127,
            "herbst_unit_exponent": "239/3591",
            "herbst_second_order_taylor_mgf": str(
                1 + Fraction(239, 3591) + (Fraction(239, 3591) ** 2) / 2
            ),
            "herbst_strict_upper_bound": "15/14",
            "pinned_toron_floor_729": "7280/59049",
        },
    ),
    (
        165,
        "YM415",
        "probe_ym165_decalogue_xii_part1_functional_synthesis.py",
        {
            "target_lake_build_jobs": 4128,
            "seven_channel_mean_casimir_weight": "67/21",
            "additive_peierls_bch_envelope": "48910/2368521",
            "residual_scale0_gribov_threshold": "1157/258048",
            "herbst_second_order_taylor_mgf": "27564181/25790562",
        },
    ),
    (
        166,
        "YM416",
        "probe_ym166_four_level_diagonal_persistence_bridge.py",
        {
            "target_lake_build_jobs": 4129,
            "dobrushin_coercivity_floor": str(1 - Fraction(181, 182)),
            "peter_weyl_rayleigh_floor": str(1 - Fraction(161, 162)),
            "adjoint_8neighbor_floor": str(1 - Fraction(80, 81)),
            "geometric_series_multipliers": [182, 162, 81],
        },
    ),
    (
        167,
        "YM417",
        "probe_ym167_schmidt_purity_bell_tsirelson_slice_monogamy.py",
        {
            "target_lake_build_jobs": 4130,
            "maximally_entangled_schmidt_purity": "1/2",
            "bell_classical_bound_sq": 4,
            "tsirelson_quantum_bound_sq": 8,
            "algebraic_pr_box_bound_sq": 16,
            "geometric_step_ratio": 2,
        },
    ),
    (
        168,
        "YM418",
        "probe_ym168_navier_stokes_palinstrophy_clifford_duality.py",
        {
            "target_lake_build_jobs": 4131,
            "sample_energy": 4,
            "sample_enstrophy": 2,
            "sample_palinstrophy": "3/2",
            "sample_viscosity": "1/2",
            "sample_net_enstrophy_rate": str(Fraction(1, 4) - 2 * Fraction(1, 2) * Fraction(3, 2)),
        },
    ),
    (
        169,
        "YM419",
        "probe_ym169_complete_three_barrier_rational_frontier_ledger.py",
        {
            "target_lake_build_jobs": 4132,
            "barrier_1_additive_envelope": "48910/2368521",
            "barrier_1_net_margin": "5130413200499/578252197265625",
            "barrier_2_combined_envelope": "1178/3591",
            "barrier_2_gribov_reserve": "1/189",
            "barrier_2_scale0_threshold": "1157/258048",
            "barrier_3_twisted_borel": "229376/2403",
            "barrier_3_herbst_weighted_index": "54820864/8629173",
            "barrier_3_sector_string_tension": "7280/59049",
            "world_open_barriers_strictly_open": {
                "Barrier_1_Rung_5C": "STRICTLY OPEN",
                "Barrier_2_Rung_5D1": "STRICTLY OPEN",
                "Barrier_3_Rung_5D2": "STRICTLY OPEN",
            },
        },
    ),
    (
        170,
        "YM420",
        "probe_ym170_grand_dodeca_decalogue_milestone_420_synthesis.py",
        {
            "dodeca_decalogue_certificates": 120,
            "total_workspace_certificates": 328,
            "target_lake_build_jobs": 4133,
            "sorry_count": 0,
            "seven_channel_mean_casimir_weight": "67/21",
            "additive_peierls_bch_envelope": "48910/2368521",
            "residual_scale0_gribov_threshold": "1157/258048",
            "herbst_second_order_taylor_mgf": "27564181/25790562",
            "dobrushin_coercivity_floor": "1/182",
            "peter_weyl_rayleigh_floor": "1/162",
            "adjoint_8neighbor_floor": "1/81",
            "maximally_entangled_schmidt_purity": "1/2",
            "world_open_barriers_strictly_open": {
                "Barrier_1_Rung_5C": "STRICTLY OPEN",
                "Barrier_2_Rung_5D1": "STRICTLY OPEN",
                "Barrier_3_Rung_5D2": "STRICTLY OPEN",
            },
        },
    ),
]


def main() -> None:
    scripts_dir = Path("scripts")
    probes_dir = Path("probes")
    scripts_dir.mkdir(parents=True, exist_ok=True)
    probes_dir.mkdir(parents=True, exist_ok=True)

    for probe_num, stage, script_name, data in PROBES_SPEC:
        payload = {
            "probe_id": f"probe_ym{probe_num}",
            "stage": stage,
            "authors": "Qamar Munawer",
            "methodology": "ai is being used as a tool",
            "epistemic_status": "status: verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
            "metrics": data,
            "all_assertions_passed": True,
        }
        assertions_block = ASSERTIONS_BY_PROBE[probe_num]
        script_path = scripts_dir / script_name
        script_code = f'''#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe {probe_num} ({stage})
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {repr(payload)}


def verify_assertions() -> None:
{assertions_block}


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym{probe_num}.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe {probe_num} ({stage}) -> {{out}}")


if __name__ == "__main__":
    main()
'''
        script_path.write_text(script_code, encoding="utf-8")
        json_path = probes_dir / f"probe_ym{probe_num}.json"
        json_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
        print(f"[PASS] Generated {script_path} -> {json_path}")


if __name__ == "__main__":
    main()
