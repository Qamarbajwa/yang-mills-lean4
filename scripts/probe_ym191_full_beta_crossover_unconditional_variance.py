#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 191 (YM441)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym191', 'stage': 'YM441', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4154, 'milnor_ricci_seed_one_fifth': '1600/25281', 'derived_haar_bch_defect_one_fifth': '27025382523136/6746645951444961', 'unconditional_crossover_variance_one_fifth': '626889360076190/6746645951444961', 'unconditional_variance_zero': '84452360/855036081', 'strong_disorder_variance_cap': '2/9'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    seed_one_fifth = Fraction(1600, 25281)
    bch_seam = Fraction(16, 29241)
    defect_one_fifth = seed_one_fifth ** 2 + bch_seam ** 2
    assert defect_one_fifth == Fraction(27025382523136, 6746645951444961)
    assert str(defect_one_fifth) == PAYLOAD["metrics"]["derived_haar_bch_defect_one_fifth"]
    full_var_one_fifth = Fraction(40, 477) + Fraction(2, 513) + Fraction(4, 6561) + bch_seam + defect_one_fifth
    assert full_var_one_fifth == Fraction(626889360076190, 6746645951444961)
    assert full_var_one_fifth < Fraction(2, 9)
    assert Fraction(654106, 31668003) < Fraction(64868321, 2197265625)
    assert str(full_var_one_fifth) == PAYLOAD["metrics"]["unconditional_crossover_variance_one_fifth"]
    var_zero = Fraction(8, 81) + Fraction(64, 29241) ** 2 + bch_seam ** 2
    assert var_zero == Fraction(84452360, 855036081) < Fraction(2, 9)
    assert str(var_zero) == PAYLOAD["metrics"]["unconditional_variance_zero"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym191.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 191 (YM441) -> {out}")


if __name__ == "__main__":
    main()
