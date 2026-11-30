#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 133 (YM383): Clifford Torus Isoperimetric Willmore Energy Floor & 3D Slice Surface Tension
"""
from fractions import Fraction
import json
from pathlib import Path


def main() -> None:
  r_a_sq = Fraction(1, 2)
  r_b_sq = Fraction(1, 2)
  prod_max = r_a_sq * r_b_sq
  tension_min = Fraction(1, 1) / r_a_sq + Fraction(1, 1) / r_b_sq
  assert prod_max == Fraction(1, 4) and tension_min == Fraction(4, 1)

  # Off-balanced test point on S^3: (1/4, 3/4)
  r1, r2 = Fraction(1, 4), Fraction(3, 4)
  tension_off = Fraction(1, 1) / r1 + Fraction(1, 1) / r2
  willmore_deficit = ((r1 - r2) ** 2) / (r1 * r2)
  assert tension_off - 4 == willmore_deficit == Fraction(4, 3) > 0

  payload = {
      "probe_id": "probe_ym133",
      "stage": "YM383",
      "authors": "Qamar Munawer",
      "methodology": "ai is being used as a tool",
      "epistemic_status": "status: verified-finite",
      "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
      "clifford_max_radius_product_sq": str(prod_max),
      "clifford_min_curvature_tension": str(tension_min),
      "sample_off_balanced_radii_sq": [str(r1), str(r2)],
      "sample_off_balanced_willmore_deficit": str(willmore_deficit),
      "all_assertions_passed": True,
  }
  out = Path("probes/probe_ym133.json")
  out.parent.mkdir(parents=True, exist_ok=True)
  out.write_text(json.dumps(payload, indent=2), encoding="utf-8")
  print(f"[PASS] Probe 133 (YM383) -> {out}")


if __name__ == "__main__":
  main()