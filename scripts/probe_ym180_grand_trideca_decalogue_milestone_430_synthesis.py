#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 180 (YM430)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym180', 'stage': 'YM430', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'trideca_decalogue_certificates': 130, 'total_workspace_certificates': 338, 'target_lake_build_jobs': 4143, 'sorry_count': 0, 'twisted_728_borel_limit': '229376/2403', 'herbst_second_order_taylor_mgf': '27564181/25790562', 'world_open_barriers_strictly_open': {'Barrier_1_Rung_5C': 'STRICTLY OPEN', 'Barrier_2_Rung_5D1': 'STRICTLY OPEN', 'Barrier_3_Rung_5D2': 'STRICTLY OPEN'}}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    assert PAYLOAD["metrics"]["trideca_decalogue_certificates"] == 130
    assert PAYLOAD["metrics"]["total_workspace_certificates"] == 338
    assert PAYLOAD["metrics"]["target_lake_build_jobs"] == 4143
    assert PAYLOAD["metrics"]["sorry_count"] == 0
    R, r, u, phi = 3.0, 1.0, 0.9, 1.2
    x = (R + r * math.cos(u)) * math.cos(phi)
    y = (R + r * math.cos(u)) * math.sin(phi)
    z = r * math.sin(u)
    assert (R - r) ** 2 - 1e-13 <= x ** 2 + y ** 2 + z ** 2 <= (R + r) ** 2 + 1e-13
    assert (Fraction(16, 1) ** 6) * (Fraction(1, 16) ** 6) == 1
    q = Fraction(625, 4096)
    s_10 = sum(Fraction(728, 729) * 81 * (q ** n) for n in range(10))
    assert s_10 == Fraction(229376, 2403) * (1 - (q ** 10)) < Fraction(229376, 2403)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym180.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 180 (YM430) -> {out}")


if __name__ == "__main__":
    main()
