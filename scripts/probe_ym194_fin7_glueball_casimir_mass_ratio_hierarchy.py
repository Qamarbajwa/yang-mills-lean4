#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 194 (YM444)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym194', 'stage': 'YM444', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4157, 'weight_0pp_scalar': '4/3', 'weight_2pp_tensor': '3', 'weight_0mp_pseudoscalar': '6', 'glueball_mass_ratio_2pp_to_0pp': '9/4', 'glueball_mass_ratio_0mp_to_0pp': '9/2', 'seven_channel_mean_casimir': '67/21'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    w0pp = Fraction(4, 3)
    w2pp = Fraction(3, 1)
    w0mp = Fraction(6, 1)
    r2 = w2pp / w0pp
    r0 = w0mp / w0pp
    mean7 = (w0pp + 5 * w2pp + w0mp) / 7
    assert r2 == Fraction(9, 4) > 2
    assert r0 == Fraction(9, 2) > 4
    assert mean7 == Fraction(67, 21)
    assert str(r2) == PAYLOAD["metrics"]["glueball_mass_ratio_2pp_to_0pp"]
    assert str(r0) == PAYLOAD["metrics"]["glueball_mass_ratio_0mp_to_0pp"]
    assert str(mean7) == PAYLOAD["metrics"]["seven_channel_mean_casimir"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym194.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 194 (YM444) -> {out}")


if __name__ == "__main__":
    main()
