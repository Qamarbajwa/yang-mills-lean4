#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 127 (YM377): Haar Small-Field Conditional Hessian Defect & Peierls Crossover Isolation
"""
from fractions import Fraction
import json
from pathlib import Path


def main() -> None:
  c_mr = Fraction(3, 2)
  c_sf = Fraction(2, 3)
  p_lf = Fraction(1, 6561)
  p_lf_target = Fraction(1, 1600)
  var_cmr_6 = Fraction(8, 513)
  rem_np = Fraction(2, 513)
  headroom = Fraction(64868321, 2197265625)

  baseline_peierls_var = var_cmr_6 + rem_np + 4 * p_lf
  allowable_defect = headroom - baseline_peierls_var

  assert p_lf < p_lf_target
  assert baseline_peierls_var == Fraction(2506, 124659)
  assert allowable_defect == Fraction(286674707921, 30434326171875)
  assert allowable_defect > 0

  denom_low = c_mr + c_sf * Fraction(1, 5)
  denom_high = c_mr + c_sf * Fraction(6, 1)
  assert denom_low == Fraction(49, 30)
  assert denom_high == Fraction(11, 2)

  payload = {
      "probe_id": "probe_ym127",
      "stage": "YM377",
      "authors": "Qamar Munawer",
      "methodology": "ai is being used as a tool",
      "epistemic_status": "status: verified-finite",
      "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1 - Barrier 1 Rung 5C)",
      "peierls_p_lf": str(p_lf),
      "baseline_peierls_total_variance": str(baseline_peierls_var),
      "quantum_variance_headroom": str(headroom),
      "max_allowable_small_field_defect": str(allowable_defect),
      "max_allowable_small_field_defect_float": round(
          float(allowable_defect), 8
      ),
      "crossover_hessian_denom_range": [str(denom_low), str(denom_high)],
      "all_assertions_passed": True,
  }

  out_dir = Path("probes")
  out_dir.mkdir(parents=True, exist_ok=True)
  out_path = out_dir / "probe_ym127.json"
  out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
  print(f"[PASS] Probe 127 (YM377) -> {out_path}")


if __name__ == "__main__":
  main()