#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 169 (YM419)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym169', 'stage': 'YM419', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4132, 'barrier_1_additive_envelope': '48910/2368521', 'barrier_1_net_margin': '5130413200499/578252197265625', 'barrier_2_combined_envelope': '1178/3591', 'barrier_2_gribov_reserve': '1/189', 'barrier_2_scale0_threshold': '1157/258048', 'barrier_3_twisted_borel': '229376/2403', 'barrier_3_herbst_weighted_index': '54820864/8629173', 'barrier_3_sector_string_tension': '7280/59049', 'world_open_barriers_strictly_open': {'Barrier_1_Rung_5C': 'STRICTLY OPEN', 'Barrier_2_Rung_5D1': 'STRICTLY OPEN', 'Barrier_3_Rung_5D2': 'STRICTLY OPEN'}}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    add = Fraction(48910, 2368521)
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
    assert b3_sigma == Fraction(7280, 59049) > Fraction(1, 9)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym169.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 169 (YM419) -> {out}")


if __name__ == "__main__":
    main()
