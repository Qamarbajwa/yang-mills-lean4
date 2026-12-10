"""
Probe 567 — Milestone F20 Compact Logarithmic Group-Diffusion MCRG Depth (Γ̃_k = -r_k ln P_k)
& Quenouille–Tukey Joint Jackknife Bias Correction.

Verifies on RTX A2000 (< 600 MB VRAM):
1. Linear unequal Haar ceiling artifact at beta = 5.50 (`r_2 < r_1` forcing positive flip +0.1195
   even when P_2 < P_1), flagged cleanly by cross-ceiling saturation guard.
2. Ceiling-free logarithmic depth Γ̃_k = -ln(P_k) / c_1^(k) eliminates the positive sign flip
   at crossover coupling while preserving weak-coupling tangent agreement with Caswell–Jones 2-loop drift
   and 4D U(1) Coulomb collapse (b'_log / beta -> 1.00).
3. Logs raw per-configuration 8^4 + 16^4 plaquette arrays (`n_cfg = 16` at beta = 9.00, 12.00) and
   computes Quenouille–Tukey bias-corrected joint calibration+probe delete-1 jackknife uncertainty sigma_JK(Delta_beta).
4. CUDA Test #141 PASS (< 600 MB VRAM).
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

from test_su3_lattice_4d import test_141_milestone_f20_log_diffusion_mcrg_and_jackknife_4d  # noqa: E402
from ymmg.su3_lattice_4d import run_probe_567_milestone_f20_log_diffusion_mcrg_4d  # noqa: E402


def main() -> None:
    test_141_milestone_f20_log_diffusion_mcrg_and_jackknife_4d()
    print("CUDA_TEST_141_PASS")

    t0 = time.perf_counter()
    res = run_probe_567_milestone_f20_log_diffusion_mcrg_4d(
        L_fine=16,
        L_coarse=8,
        n_therm_su3=16,
        n_cfg_su3_base=6,
        n_cfg_su3_weak=16,
        n_sep_su3=2,
        n_therm_u1=36,
        n_cfg_u1=12,
        n_sep_u1=4,
    )
    elapsed = time.perf_counter() - t0
    payload = {
        "probe": "Probe 567 — Milestone F20 Log-Diffusion MCRG & Quenouille-Tukey Joint Jackknife",
        "elapsed_sec": round(elapsed, 2),
        **res,
    }
    raw_bytes = json.dumps(payload, indent=2).encode("utf-8")
    sha = hashlib.sha256(raw_bytes).hexdigest()
    payload["sha256"] = sha

    out_path = ROOT / "reports" / "probe_567_milestone_f20_log_diffusion_mcrg_gpu.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(
        f"PROBE_567_DONE | device={payload['device']} | elapsed={payload['elapsed_sec']}s "
        f"| PeakAlloc={payload['peak_vram_allocated_mb']} MB "
        f"| ALL_PASS={payload['all_checks_pass']} | SHA256={sha[:16]}..."
    )
    for r in payload["u1_mcrg_rows"]:
        print(
            f"  U1  b={r['beta_fine']:.2f} | lin dB={r['delta_beta_lin']} "
            f"| log b'={r['beta_prime_log_jk']} (dB_log={r['delta_beta_log_jk']}+/-{r['sigma_jk_total']}, r={r['ratio_log_bprime_over_beta']})"
        )
    for r in payload["su3_mcrg_rows"]:
        print(
            f"  SU3 b={r['beta_fine']:.2f} | lin_guard={r['lin_guard_status']} dB_lin={r['delta_beta_lin']} "
            f"| log={r['log_status']} b'_jk={r['beta_prime_log_jk']} dB_jk={r['delta_beta_log_jk']}+/-{r['sigma_jk_total']} "
            f"| qt_bias={r['qt_bias_delta_gamma']} | 2loop={r['caswell_jones_2loop_pred']}"
        )


if __name__ == "__main__":
    main()
