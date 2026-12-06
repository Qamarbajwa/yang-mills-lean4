"""
Probe 534 (Phase 29D — Quartet XXVI Grand Capstone):
Multi-Scale 16^4 -> 8^4 -> 4^4 Two-Configuration Ginibre Replica Synthesis
(Ginibre Replica Variance, Replica 2x2 OS Gram Binet-Cauchy Positivity,
Relative Bogomol'nyi Topological Bound & Relative 3-Plane Lagrange-Gram) &
7-Stage Master Lyapunov Contraction M_Stage1to7(k) across
(L0, beta) in {(8, 5.6), (8, 6.0), (16, 5.6), (16, 6.0), (16, 6.4)}.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from ymmg.su3_lattice_4d import (
    measure_phase29d_multiscale_two_config_ginibre_replica_quartet26_capstone_4d,
)


def main() -> None:
    grid = [
        (8, 5.6, 5341),
        (8, 6.0, 5342),
        (16, 5.6, 5343),
        (16, 6.0, 5344),
        (16, 6.4, 5345),
    ]
    rows = []
    for L0, beta, seed in grid:
        res = measure_phase29d_multiscale_two_config_ginibre_replica_quartet26_capstone_4d(
            L0=L0, beta=beta, squeeze_anisotropy=1.35, n_therm=8, n_meas=8, seed=seed
        )
        rows.append(res)
        m17_str = " -> ".join(f"{r['master_lyapunov_stage1to7_k']:.4f}" for r in res["scale_rows"])
        bc_max = max(r["binet_cauchy_err_k"] for r in res["scale_rows"])
        g_max = max(r["rel_lagrange_gram_err_k"] for r in res["scale_rows"])
        print(
            f"[Probe 534] L0={L0:2d} beta={beta:.1f} | "
            f"M_Stage1to7=[{m17_str}] tele={res['stage1to7_lyapunov_tele_err']:.1e} "
            f"bc={bc_max:.2e} gram={g_max:.2e} | pass={res['phase29d_verified']}",
            flush=True,
        )

    all_pass = all(r["phase29d_verified"] for r in rows)
    payload = {
        "probe": "probe_534_native_su3_4d_phase29d_multiscale_two_config_ginibre_replica_quartet26_capstone_audit",
        "phase": "29D (Quartet XXVI Grand Capstone)",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool.",
        "tier2_clay_horizon_lock": {
            "infinite_volume_continuum_measure_exists": False,
            "uniform_mass_gap_continuum_limit_proved": False,
            "clay_millennium_problem_solved": False,
        },
        "all_pass": all_pass,
        "n_pass": sum(1 for r in rows if r["phase29d_verified"]),
        "n_total": len(rows),
        "rows": rows,
    }
    raw = json.dumps(payload, indent=2, sort_keys=True)
    sha8 = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:8]
    payload["sha256_prefix"] = sha8

    out = ROOT / "reports" / "probe_534_native_su3_4d_phase29d_multiscale_two_config_ginibre_replica_quartet26_capstone_audit.json"
    out.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"PROBE_534_SUMMARY: {payload['n_pass']}/{payload['n_total']} PASS | all_pass={all_pass} | sha256={sha8}", flush=True)
    if not all_pass:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
