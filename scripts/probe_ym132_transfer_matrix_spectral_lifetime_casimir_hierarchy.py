#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 132 (YM382): Transfer-Matrix Multi-Mode Spectral Lifetime & Casimir Damping Hierarchy
"""
from fractions import Fraction
import json
from pathlib import Path


def main() -> None:
  c3, c8, c10, c27 = (
      Fraction(4, 3),
      Fraction(3, 1),
      Fraction(6, 1),
      Fraction(8, 1),
  )
  ratios = {
      "rep_3": c3 / c3,
      "rep_8": c3 / c8,
      "rep_10": c3 / c10,
      "rep_27": c3 / c27,
  }
  assert ratios["rep_3"] == Fraction(1, 1)
  assert ratios["rep_8"] == Fraction(4, 9)
  assert ratios["rep_10"] == Fraction(2, 9)
  assert ratios["rep_27"] == Fraction(1, 6)
  assert (
      0
      < ratios["rep_27"]
      < ratios["rep_10"]
      < ratios["rep_8"]
      < ratios["rep_3"]
  )

  u0 = Fraction(625, 4096)
  u0_sq = u0**2
  assert u0_sq == Fraction(390625, 16777216) and u0_sq < Fraction(1, 42)

  payload = {
      "probe_id": "probe_ym132",
      "stage": "YM382",
      "authors": "Qamar Munawer",
      "methodology": "ai is being used as a tool",
      "epistemic_status": "status: verified-finite",
      "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
      "casimir_sustained_lifetime_ratios": {
          k: str(v) for k, v in ratios.items()
      },
      "two_step_transfer_damping_u0_sq": str(u0_sq),
      "two_step_damping_percentage_lost": round(
          float(1 - u0_sq) * 100.0, 6
      ),
      "all_assertions_passed": True,
  }
  out = Path("probes/probe_ym132.json")
  out.parent.mkdir(parents=True, exist_ok=True)
  out.write_text(json.dumps(payload, indent=2), encoding="utf-8")
  print(f"[PASS] Probe 132 (YM382) -> {out}")


if __name__ == "__main__":
  main()