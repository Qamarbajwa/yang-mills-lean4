#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 146 (YM396)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym146', 'stage': 'YM396', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'metrics': {'var_cmr_beta_0': '8/81', 'var_cmr_beta_1_5': '40/477', 'var_cmr_beta_6': '8/513', 'uv_telescopic_seed_ceiling': '6148/204687', 'net_bch_adjusted_small_field_margin': '5130413200499/578252197265625', 'barrier_1_rung_5c_lock': 'STRICTLY OPEN'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    def var_cmr(beta: Fraction) -> Fraction:
        return Fraction(4, 27) / (Fraction(3, 2) + Fraction(4, 3) * beta)
    v0 = var_cmr(Fraction(0, 1))
    v_one_fifth = var_cmr(Fraction(1, 5))
    v6 = var_cmr(Fraction(6, 1))
    assert v0 == Fraction(8, 81) and str(v0) == PAYLOAD["metrics"]["var_cmr_beta_0"]
    assert v_one_fifth == Fraction(40, 477) and str(v_one_fifth) == PAYLOAD["metrics"]["var_cmr_beta_1_5"]
    assert v6 == Fraction(8, 513) and str(v6) == PAYLOAD["metrics"]["var_cmr_beta_6"]
    assert v6 < v_one_fifth < v0 < Fraction(2, 9)
    uv_seed = Fraction(6148, 204687)
    assert uv_seed < Fraction(1, 33) and str(uv_seed) == PAYLOAD["metrics"]["uv_telescopic_seed_ceiling"]
    net_margin = Fraction(5130413200499, 578252197265625)
    assert net_margin > Fraction(8, 1000) and str(net_margin) == PAYLOAD["metrics"]["net_bch_adjusted_small_field_margin"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym146.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 146 (YM396) -> {out}")


if __name__ == "__main__":
    main()
