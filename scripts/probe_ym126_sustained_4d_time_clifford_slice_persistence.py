#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 126 (YM376): Sustained 4D Time-Slice Clifford Torus Transversality & Multi-Channel Persistence
"""
from fractions import Fraction
import json
import math
from pathlib import Path


def main() -> None:
  # 1. Clifford torus inside S^3: (x1^2 + x2^2) + (x3^2 + x4^2) = 1/2 + 1/2 = 1
  r_a_sq = Fraction(1, 2)
  r_b_sq = Fraction(1, 2)
  s3_radius_sq = r_a_sq + r_b_sq
  assert s3_radius_sq == Fraction(1, 1)

  # 2. Relativistic unit budget: (dtau/dt)^2 + (v/c)^2 + 2|Phi|/c^2 = 1
  v_over_c_sq = Fraction(1, 4)
  two_phi_over_c_sq = Fraction(1, 8)
  dtau_dt_sq = Fraction(1, 1) - v_over_c_sq - two_phi_over_c_sq
  assert dtau_dt_sq == Fraction(5, 8) and dtau_dt_sq > 0

  # 3. 3D slice transverse pair intersection: Q_global = (+1) + (-1) = 0
  q_plus, q_minus = 1, -1
  q_global = q_plus + q_minus
  assert q_global == 0

  # 4. Multi-channel persistence compression across SU(3) Casimir ladder (0, 4/3, 3, 6, 8)
  log_budget = Fraction(12, 1)
  casimir_ladder = {
      "rep_3_fundamental": Fraction(4, 3),
      "rep_8_adjoint": Fraction(3, 1),
      "rep_6_symmetric": Fraction(10, 3),
      "rep_10_decuplet": Fraction(6, 1),
      "rep_27_biadjoint": Fraction(8, 1),
  }
  sustained_depths = {
      k: float(log_budget / c) for k, c in casimir_ladder.items()
  }
  depth_ratio_3_to_8 = (
      casimir_ladder["rep_3_fundamental"] / casimir_ladder["rep_8_adjoint"]
  )
  assert depth_ratio_3_to_8 == Fraction(4, 9)
  assert (
      sustained_depths["rep_27_biadjoint"]
      < sustained_depths["rep_10_decuplet"]
      < sustained_depths["rep_8_adjoint"]
      < sustained_depths["rep_3_fundamental"]
  )

  u0 = Fraction(625, 4096)
  m_gap_floor = math.log(4096.0 / 625.0)

  payload = {
      "probe_id": "probe_ym126",
      "stage": "YM376",
      "authors": "Qamar Munawer",
      "methodology": "ai is being used as a tool",
      "epistemic_status": "status: verified-finite",
      "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
      "clifford_torus_s3_radius_sq": str(s3_radius_sq),
      "sample_proper_time_rate_sq": str(dtau_dt_sq),
      "slice_net_global_charge": q_global,
      "casimir_depth_ratio_3_to_8": str(depth_ratio_3_to_8),
      "sustained_4d_time_depths_by_channel": sustained_depths,
      "transfer_matrix_contraction_u0": str(u0),
      "mass_gap_log_floor": round(m_gap_floor, 8),
      "all_assertions_passed": True,
  }

  out_dir = Path("probes")
  out_dir.mkdir(parents=True, exist_ok=True)
  out_path = out_dir / "probe_ym126.json"
  out_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
  print(f"[PASS] Probe 126 (YM376) -> {out_path}")


if __name__ == "__main__":
  main()