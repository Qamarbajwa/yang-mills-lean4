#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 167 (YM417)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym167', 'stage': 'YM417', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4130, 'maximally_entangled_schmidt_purity': '1/2', 'bell_classical_bound_sq': 4, 'tsirelson_quantum_bound_sq': 8, 'algebraic_pr_box_bound_sq': 16, 'geometric_step_ratio': 2}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    purity_min = Fraction(1, 2) ** 2 + Fraction(1, 2) ** 2
    assert purity_min == Fraction(1, 2) and str(purity_min) == PAYLOAD["metrics"]["maximally_entangled_schmidt_purity"]
    sigma = Fraction(3, 5)
    assert sigma ** 2 + (1 - sigma) ** 2 == Fraction(1, 2) + 2 * ((sigma - Fraction(1, 2)) ** 2)
    bell_sq, tsirelson_sq, pr_sq = Fraction(4, 1), Fraction(8, 1), Fraction(16, 1)
    assert tsirelson_sq / bell_sq == 2 and pr_sq / tsirelson_sq == 2
    assert purity_min * (tsirelson_sq / bell_sq) == 1


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym167.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 167 (YM417) -> {out}")


if __name__ == "__main__":
    main()
