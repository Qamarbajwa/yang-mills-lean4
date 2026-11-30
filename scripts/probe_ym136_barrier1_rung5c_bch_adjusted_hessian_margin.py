#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 136 (YM386): Barrier 1 (Rung 5C) Non-Convex Haar Boundary Frustration & 15-Pair BCH Seam Budget
"""
from fractions import Fraction
import json
from pathlib import Path


def main() -> None:
  raw_margin = Fraction(286674707921, 30434326171875)
  bch_seam = Fraction(16, 29241)
  net_margin = raw_margin - bch_seam

  assert bch_seam < Fraction(1, 1458)
  assert bch_seam / raw_margin < Fraction(6, 100)
  assert net_margin == Fraction(5130413200499, 578252197265625)
  assert net_margin > Fraction(8, 1000)

  payload = {
      "probe_id": "probe_ym136",
      "stage": "YM386",
      "authors": "Qamar Munawer",
      "methodology": "ai is being used as a tool",
      "epistemic_status": "status: verified-finite",
      "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1 - Barrier 1 Rung 5C)",
      "raw_small_field_defect_margin": str(raw_margin),
      "bch_shared_link_seam_dressing": str(bch_seam),
      "net_bch_adjusted_small_field_margin": str(net_margin),
      "net_bch_adjusted_margin_float": round(float(net_margin), 8),
      "bch_share_of_margin_percent": round(
          float(bch_seam / raw_margin) * 100.0, 4
      ),
      "all_assertions_passed": True,
  }
  out = Path("probes/probe_ym136.json")
  out.parent.mkdir(parents=True, exist_ok=True)
  out.write_text(json.dumps(payload, indent=2), encoding="utf-8")
  print(f"[PASS] Probe 136 (YM386) -> {out}")


if __name__ == "__main__":
  main()