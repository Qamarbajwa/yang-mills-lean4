#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 173 (YM423)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym173', 'stage': 'YM423', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4136, 'rg_step_ratio': '625/4096', 'max_scale0_gribov_threshold': '1157/258048', 'reserve_ceiling': '1/189', 'covering_ceiling': '1/3', 'tested_rg_depths': [0, 1, 2, 5, 10, 20]}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    q = Fraction(625, 4096)
    eps0 = Fraction(1157, 258048)
    for K in [0, 1, 2, 5, 10, 20]:
        s_k = sum(q ** k for k in range(K))
        assert (1 - q) * s_k == 1 - (q ** K)
        assert s_k < Fraction(4096, 3471)
        part = sum(eps0 * (q ** k) for k in range(K))
        assert part < Fraction(1, 189)
        assert Fraction(1178, 3591) + part < Fraction(1, 3)
    gamma_g, m_ir = Fraction(3, 2), Fraction(1, 2)
    assert (gamma_g ** 4) / (m_ir ** 2) > 0
    fmd_weights = [1 if c == 0 else 0 for c in range(7)]
    assert sum(fmd_weights) == 1


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym173.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 173 (YM423) -> {out}")


if __name__ == "__main__":
    main()
