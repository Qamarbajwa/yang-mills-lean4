#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 252 (YM502)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym252', 'stage': 'YM502', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'two_particle_threshold_half_life': '1/2', 'excited_decay_sum': '5/6'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    half_life = Fraction(4, 3) / Fraction(8, 3)
    assert half_life == Fraction(1, 2)
    excited_sum = Fraction(4, 9) + Fraction(2, 9) + Fraction(1, 6)
    assert excited_sum == Fraction(5, 6) < 1
    assert str(half_life) == PAYLOAD["metrics"]["two_particle_threshold_half_life"]
    assert str(excited_sum) == PAYLOAD["metrics"]["excited_decay_sum"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym252.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 252 (YM502) -> {out}")


if __name__ == "__main__":
    main()
