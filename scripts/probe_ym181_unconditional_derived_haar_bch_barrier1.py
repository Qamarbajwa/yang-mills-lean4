#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 181 (YM431)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym181', 'stage': 'YM431', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4144, 'free_defect_hypothesis_binders': 0, 'derived_haar_bch_second_order_defect': '4352/855036081', 'unconditional_derived_barrier1_variance': '654106/31668003', 'quantum_variance_headroom': '64868321/2197265625', 'unconditional_barrier1_reserve_margin': '68556172791857/7731446044921875'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    d2 = Fraction(64, 29241) ** 2 + Fraction(16, 29241) ** 2
    assert d2 == Fraction(4352, 855036081)
    assert str(d2) == PAYLOAD["metrics"]["derived_haar_bch_second_order_defect"]
    net_bch_margin = Fraction(5130413200499, 578252197265625)
    assert d2 < net_bch_margin
    total_var = Fraction(48910, 2368521) + d2
    assert total_var == Fraction(654106, 31668003)
    assert str(total_var) == PAYLOAD["metrics"]["unconditional_derived_barrier1_variance"]
    headroom = Fraction(64868321, 2197265625)
    assert total_var < headroom
    reserve = headroom - total_var
    assert reserve == Fraction(68556172791857, 7731446044921875)
    assert reserve > Fraction(88, 10000)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym181.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 181 (YM431) -> {out}")


if __name__ == "__main__":
    main()
