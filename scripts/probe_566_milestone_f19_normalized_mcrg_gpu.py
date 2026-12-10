"""
Probe 566 — Milestone F19 Tree-Level Normalized MCRG Spin-Wave Cancellation & Domain-Guarded Inversion.

Verifies deterministic 4D torus spin-wave normalization, U(1) Coulomb b'_norm/beta -> 1.00 collapse,
zero negative couplings via SNR + monotone bracket guards, weak-coupling SU(3) scaling,
and CUDA Test #140 on RTX A2000 (< 600 MB VRAM).
"""

from __future__ import annotations

import hashlib
import json
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
sys.path.insert(0, str(ROOT / "tests"))

from test_su3_lattice_4d import test_140_milestone_f19_normalized_mcrg_and_domain_guards_4d  # noqa: E402
from ymmg.su3_lattice_4d import run_probe_566_milestone_f19_normalized_mcrg_4d  # noqa: E402


def main() -> None:
    test_140_milestone_f19_normalized_mcrg_and_domain_guards_4d()
    print("CUDA_TEST_140_PASS")

    t0 = time.perf_counter()
    res = run_probe_566_milestone_f19_normalized_mcrg_4d(
        L_fine=16,
        L_coarse=8,
        n_therm_su3=16,
        n_cfg_su3=4,
        n_sep_su3=2,
        n_therm_u1=36,
        n_cfg_u1=12,
        n_sep_u1=4,
    )
    elapsed = time.perf_counter() - t0
    payload = {
        "probe": "Probe 566 — Milestone F19 Normalized MCRG & Domain-Guarded Bracket Inversion",
        "elapsed_sec": round(elapsed, 2),
        **res,
    }
    raw_bytes = json.dumps(payload, indent=2).encode("utf-8")
    sha = hashlib.sha256(raw_bytes).hexdigest()
    payload["sha256"] = sha

    out_path = ROOT / "reports" / "probe_566_milestone_f19_normalized_mcrg_gpu.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(
        f"PROBE_566_DONE | device={payload['device']} | elapsed={payload['elapsed_sec']}s "
        f"| PeakAlloc={payload['peak_vram_allocated_mb']} MB "
        f"| ALL_PASS={payload['all_checks_pass']} | SHA256={sha[:16]}..."
    )
    for r in payload["high_beta_spinwave_checks"]:
        print(
            f"  HighBeta {r['group']} b={r['beta']} L={r['L']} k={r['k']}: "
            f"MC={r['c1_mc']:.6f}+/-{r['c1_se']:.6f} vs Exact={r['c1_exact']:.6f} ({r['rel_err_pct']}%)"
        )
    for r in payload["u1_mcrg_rows"]:
        print(
            f"  U1  b={r['beta_fine']:.2f} | raw b'={r['beta_prime_raw_k1_vs_k2']} "
            f"(dB={r['delta_beta_raw_k1_vs_k2']}, r={r['ratio_raw_bprime_over_beta']}) | "
            f"norm b'={r['beta_prime_norm_k1_vs_k2']} (dB={r['delta_beta_norm_k1_vs_k2']}, r={r['ratio_norm_bprime_over_beta']})"
        )
    for r in payload["su3_mcrg_rows"]:
        print(
            f"  SU3 b={r['beta_fine']:.2f} | norm(1,2)={r['norm_status_k1_vs_k2']} "
            f"b'={r['beta_prime_norm_k1_vs_k2']} dB={r['delta_beta_norm_k1_vs_k2']} "
            f"| norm(2,3)={r['norm_status_k2_vs_k3']} b'={r['beta_prime_norm_k2_vs_k3']} "
            f"| 2loop={r['caswell_jones_2loop_pred']}"
        )


if __name__ == "__main__":
    main()
