#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 236 (YM486)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym236', 'stage': 'YM486', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'combined_scale0_gribov_brst_defect': '440/252339'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    combined_s0 = Fraction(20, 29241) + Fraction(20, 18873)
    assert combined_s0 == Fraction(440, 252339)
    combined_inf = combined_s0 * Fraction(4096, 3471)
    assert combined_inf < Fraction(1, 480)
    assert str(combined_s0) == PAYLOAD["metrics"]["combined_scale0_gribov_brst_defect"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym236.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 236 (YM486) -> {out}")


if __name__ == "__main__":
    main()
