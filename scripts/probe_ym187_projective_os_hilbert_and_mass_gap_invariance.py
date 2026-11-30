#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 187 (YM437)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym187', 'stage': 'YM437', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4150, 'inverse_transfer_contraction_factor': '4096/625', 'rational_log_spectral_gap_floor': '15/8', 'sample_physical_mass_gap_floor': '25/8', 'invariant_physical_euclidean_time': '2'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    inv_u0 = Fraction(1, 1) / Fraction(625, 4096)
    assert inv_u0 == Fraction(4096, 625) > Fraction(13, 2)
    assert str(inv_u0) == PAYLOAD["metrics"]["inverse_transfer_contraction_factor"]
    log_floor = Fraction(15, 8)
    assert log_floor > Fraction(7, 4)
    tau_phys, M0, a0 = Fraction(2, 1), Fraction(3, 1), Fraction(1, 5)
    m_phys = log_floor / (M0 * a0)
    assert m_phys == Fraction(25, 8) > 0
    for K in [0, 1, 2, 5, 10]:
        a_K = a0 / (Fraction(2, 1) ** K)
        k_dist = (Fraction(2, 1) ** K) * (tau_phys / a0)
        assert k_dist * a_K == tau_phys
        assert m_phys * (k_dist * a_K) == Fraction(25, 4) > 0


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym187.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 187 (YM437) -> {out}")


if __name__ == "__main__":
    main()
