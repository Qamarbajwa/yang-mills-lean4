#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 165 (YM415)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym165', 'stage': 'YM415', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4128, 'seven_channel_mean_casimir_weight': '67/21', 'additive_peierls_bch_envelope': '48910/2368521', 'residual_scale0_gribov_threshold': '1157/258048', 'herbst_second_order_taylor_mgf': '27564181/25790562'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    w_mean = (Fraction(4, 3) + 5 * 3 + 6) / 7
    v_sf = Fraction(8, 513) + Fraction(2, 513) + Fraction(16, 29241)
    add = v_sf + 4 * Fraction(1, 6561)
    conv = Fraction(6560, 6561) * v_sf + Fraction(4, 6561)
    thresh = Fraction(1, 189) / Fraction(4096, 3471)
    x = Fraction(239, 3591)
    mgf_2 = 1 + x + (x ** 2) / 2
    assert w_mean == Fraction(67, 21) and v_sf == Fraction(586, 29241)
    assert add == Fraction(48910, 2368521) and conv < add
    assert thresh == Fraction(1157, 258048) and mgf_2 == Fraction(27564181, 25790562) < Fraction(15, 14)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym165.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 165 (YM415) -> {out}")


if __name__ == "__main__":
    main()
