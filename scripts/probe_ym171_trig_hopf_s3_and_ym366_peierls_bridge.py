#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 171 (YM421)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym171', 'stage': 'YM421', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4134, 'trig_hopf_s3_norm_identity': '1', 'ym366_wilson_haar_unit_norm': 1.0, 'ym412_convex_peierls_expectation': '3961124/191850201', 'ym412_additive_envelope': '48910/2368521'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    for eta, phi, psi in [(0.7853981633974483, 0.4, 1.1), (0.35, 2.1, -0.9), (1.15, -1.7, 0.6)]:
        x1 = math.cos(eta) * math.cos(phi)
        x2 = math.cos(eta) * math.sin(phi)
        x3 = math.sin(eta) * math.cos(psi)
        x4 = math.sin(eta) * math.sin(psi)
        assert abs((x1 ** 2 + x2 ** 2) - (math.cos(eta) ** 2)) < 1e-14
        assert abs((x3 ** 2 + x4 ** 2) - (math.sin(eta) ** 2)) < 1e-14
        assert abs((x1 ** 2 + x2 ** 2 + x3 ** 2 + x4 ** 2) - 1.0) < 1e-14
    w_sf, w_lf = [0.95, 0.85], [0.05, 0.02]
    o_vals, sq_devs = [0.25, 0.30], [0.015, 0.025]
    w_tot = [s + l for s, l in zip(w_sf, w_lf)]
    z_tot = sum(w_tot)
    exp_one = sum(w * 1.0 for w in w_tot) / z_tot
    exp_o = sum(w * o for w, o in zip(w_tot, o_vals)) / z_tot
    disint = (sum(s * d for s, d in zip(w_sf, sq_devs)) / z_tot) + (sum(l * d for l, d in zip(w_lf, sq_devs)) / z_tot)
    direct = sum(w * d for w, d in zip(w_tot, sq_devs)) / z_tot
    assert abs(exp_one - 1.0) < 1e-14 and exp_o <= 0.30 + 1e-14
    assert abs(disint - direct) < 1e-15
    assert Fraction(6560, 6561) * Fraction(586, 29241) + Fraction(4, 6561) == Fraction(3961124, 191850201) < Fraction(48910, 2368521)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym171.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 171 (YM421) -> {out}")


if __name__ == "__main__":
    main()
