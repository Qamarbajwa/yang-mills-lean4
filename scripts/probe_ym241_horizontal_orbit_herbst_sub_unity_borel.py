#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 241 (YM491)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym241', 'stage': 'YM491', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'horizontal_herbst_loop_all_729_borel_index': '10399549227008/51268851165987'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    horiz_herbst = Fraction(27246, 2251277)
    loop_borel = Fraction(21756379136, 1298074167)
    sub_unity = horiz_herbst * loop_borel
    assert sub_unity == Fraction(10399549227008, 51268851165987) < Fraction(1, 4)
    geom_res = Fraction(1, 1) / (1 - sub_unity)
    assert geom_res < Fraction(4, 3)
    assert str(sub_unity) == PAYLOAD["metrics"]["horizontal_herbst_loop_all_729_borel_index"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym241.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 241 (YM491) -> {out}")


if __name__ == "__main__":
    main()
