"""
Historic Probe 500: Native 4D SU(3) Phase 21B (Quartet XVIII, Part 2) — Master 5-Pillar +
3-Flag Analytical Tier-2 Concordance Audit (Quartic Upgrade) across
{(8, 5.6), (8, 6.0), (12, 6.0), (16, 5.6), (16, 6.0), (16, 6.4)}.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import os
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import (  # noqa: E402
    measure_phase21b_probe500_five_pillar_and_three_flag_master_concordance_4d,
)


def main() -> None:
    configs: List[Tuple[int, float, int]] = [
        (8, 5.6, 5001),
        (8, 6.0, 5002),
        (12, 6.0, 5003),
        (16, 5.6, 5004),
        (16, 6.0, 5005),
        (16, 6.4, 5006),
    ]

    results: List[Dict[str, Any]] = []
    for L0, beta, seed in configs:
        print(f"[Probe 500] Running L0={L0}, beta={beta}, seed={seed}...", flush=True)
        res = measure_phase21b_probe500_five_pillar_and_three_flag_master_concordance_4d(
            L0=L0,
            beta=beta,
            squeeze_anisotropy=1.35,
            alpha_block=0.35,
            n_therm=8,
            n_meas=6,
            seed=seed,
        )
        rows = res["scale_rows"]
        fp = res["five_pillars"]
        l4_seq = " -> ".join(f"{r['lyapunov_3flag_quartic']:.5f}" for r in rows)
        print(
            f"  -> ok={res['probe500_concordance_verified']} noz={fp['vertical_nozzle_ratio']:.3f}x "
            f"tilt={fp['oblique_tilt_angle_deg']:.2f}deg hdr={res['projective_cauchy_headroom']:.5f} "
            f"L4=[{l4_seq}] tele={res['lyapunov_quartic_telescoping_err']:.2e}",
            flush=True,
        )
        results.append(res)

    n_pass = sum(1 for r in results if r["probe500_concordance_verified"])
    all_pass = bool(n_pass == len(results))

    payload: Dict[str, Any] = {
        "probe_id": "probe_500",
        "milestone": "HISTORIC PROBE 500 MASTER CONCORDANCE",
        "phase": "Phase 21B (Quartet XVIII, Part 2)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "epistemic_tier2_horizon_lock": {
            "infinite_volume_continuum_measure_constructed": False,
            "untruncated_crossover_mass_gap_closed": False,
            "wightman_clay_millennium_problem_solved": False,
            "status": "OPEN_AND_UNSOLVED",
        },
        "n_configs": len(results),
        "n_pass": n_pass,
        "all_pass": all_pass,
        "results": results,
    }

    canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    receipt_sha256 = hashlib.sha256(canonical).hexdigest()
    payload["receipt_sha256"] = receipt_sha256

    out_dir = ROOT / "reports"
    os.makedirs(out_dir, exist_ok=True)
    out_path = out_dir / "probe_500_native_su3_4d_phase21b_five_pillar_and_three_flag_master_concordance_audit.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")

    print(
        f"[Probe 500] COMPLETE: {n_pass}/{len(results)} PASS | "
        f"all_pass={all_pass} | sha256={receipt_sha256[:8]}",
        flush=True,
    )
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
