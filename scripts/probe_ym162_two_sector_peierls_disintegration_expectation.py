#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 162 (YM412)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym162', 'stage': 'YM412', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4125, 'weight_small_field': '6560/6561', 'weight_large_field': '1/6561', 'small_field_bch_loaded_variance': '586/29241', 'convex_peierls_disintegrated_expectation': '3961124/191850201', 'additive_peierls_bch_envelope': '48910/2368521', 'net_margin_below_headroom': '5130413200499/578252197265625'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    w_sf, w_lf = Fraction(6560, 6561), Fraction(1, 6561)
    assert w_sf + w_lf == 1 and w_sf > 0 and w_lf > 0
    v_sf = Fraction(8, 513) + Fraction(2, 513) + Fraction(16, 29241)
    assert v_sf == Fraction(586, 29241) and str(v_sf) == PAYLOAD["metrics"]["small_field_bch_loaded_variance"]
    conv = w_sf * v_sf + w_lf * 4
    add = v_sf + 4 * w_lf
    headroom = Fraction(64868321, 2197265625)
    assert conv == Fraction(3961124, 191850201) and str(conv) == PAYLOAD["metrics"]["convex_peierls_disintegrated_expectation"]
    assert add == Fraction(48910, 2368521) and str(add) == PAYLOAD["metrics"]["additive_peierls_bch_envelope"]
    assert conv < add < headroom
    assert headroom - add == Fraction(5130413200499, 578252197265625)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym162.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 162 (YM412) -> {out}")


if __name__ == "__main__":
    main()
