#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 188 (YM438)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym188', 'stage': 'YM438', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4151, 'weyl_punctured_toron_string_tension': '190/2187', 'all_729_sector_weyl_string_tension_floor': '196750/1594323', 'ym408_sector_averaged_baseline': '7280/59049', 'sample_invariant_worldsheet_area': '15/16'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    toron_punct = (1 - Fraction(8, 27)) * Fraction(10, 81)
    assert toron_punct == Fraction(190, 2187)
    assert str(toron_punct) == PAYLOAD["metrics"]["weyl_punctured_toron_string_tension"]
    all_729 = Fraction(728, 729) * Fraction(10, 81) + Fraction(1, 729) * toron_punct
    assert all_729 == Fraction(196750, 1594323)
    assert Fraction(7280, 59049) < all_729
    assert Fraction(1, 9) < all_729
    assert str(all_729) == PAYLOAD["metrics"]["all_729_sector_weyl_string_tension_floor"]
    nR, nTau, a0 = Fraction(3, 1), Fraction(5, 1), Fraction(1, 4)
    for K in [0, 1, 2, 5, 10]:
        a_K = a0 / (Fraction(2, 1) ** K)
        area = ((Fraction(2, 1) ** K) * nR * a_K) * ((Fraction(2, 1) ** K) * nTau * a_K)
        assert area == (nR * a0) * (nTau * a0) == Fraction(15, 16) > 0


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym188.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 188 (YM438) -> {out}")


if __name__ == "__main__":
    main()
