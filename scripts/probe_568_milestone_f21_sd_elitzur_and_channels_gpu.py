"""
Probe 568 — Milestone F21: Spectral-Free Frobenius Trace Identity, 4D L >= 2 Coupled
Schwinger-Dyson Floor, Elitzur Single-Gluon Erasure, U(1) 1/|x|^4 vs 1/|x|^8 Channel Split,
& Exact Milnor SU(3) Ricci Curvature vs Flat Cartan Section.

Verifies on RTX A2000 (< 600 MB VRAM):
1. Exact Frobenius matrix-ring identity ||U - U*||_F^2 + ||2I - U - U*||_F^2 = 24 e(U)
   and traceless domination ||X_0(U)||_F^2 <= ||U - U*||_F^2 <= 24 e(U).
2. Unconditional coupled 4D L >= 2 Schwinger-Dyson floor <e(P)> >= 2 / (2 + 3*beta) > 0,
   contrasted against the L = 1 U(1) plaquette self-overlap degeneracy (e === 0 at L = 1).
3. Elitzur single-gluon erasure: non-gauge-invariant psi_a(P) = i Tr(T_a(U_P - U_P*)) averages
   to zero under vertex Haar gauge transformations and has zero separated covariance in 4D SU(3),
   while gauge-invariant sin(theta_P) propagates cleanly in 4D Coulomb U(1).
4. Channel-corrected 4D Coulomb U(1) magnetic-plane 1/|x|^4 (Delta=2 sin(theta_P)) vs
   1/|x|^8 (Delta=4 e(P) = 1 - cos(theta_P)) scaling split.
5. Exact Milnor Ricci tensor Ric_SU(3) = (3/4) I_8 > 0 vs flat Cartan K(e_3, e_8) = 0 and Ric_U(1) = 0.
6. CUDA Test #142 PASS (< 600 MB VRAM).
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

from test_su3_lattice_4d import test_142_milestone_f21_sd_elitzur_and_channels_4d  # noqa: E402
from ymmg.su3_lattice_4d import run_probe_568_milestone_f21_sd_elitzur_and_u1_vs_su3_channels_4d  # noqa: E402


def main() -> None:
    test_142_milestone_f21_sd_elitzur_and_channels_4d()
    print("CUDA_TEST_142_PASS")

    t0 = time.perf_counter()
    res = run_probe_568_milestone_f21_sd_elitzur_and_u1_vs_su3_channels_4d(
        L_sd=8,
        L_corr_su3=12,
        L_corr_u1=16,
    )
    elapsed = time.perf_counter() - t0
    payload = {
        "probe": "Probe 568 — Milestone F21 Coupled 4D SD Floor, Elitzur Erasure, U(1) Channels & Milnor Ricci",
        "elapsed_sec": round(elapsed, 2),
        **res,
    }
    raw_bytes = json.dumps(payload, indent=2).encode("utf-8")
    sha = hashlib.sha256(raw_bytes).hexdigest()
    payload["sha256"] = sha

    out_path = ROOT / "reports" / "probe_568_milestone_f21_sd_elitzur_and_channels_gpu.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(
        f"PROBE_568_DONE | device={payload['device']} | elapsed={payload['elapsed_sec']}s "
        f"| PeakAlloc={payload['peak_vram_allocated_mb']} MB "
        f"| ALL_PASS={payload['all_checks_pass']} | SHA256={sha[:16]}..."
    )
    print(
        f"  Milnor Ric_err={payload['milnor_curvature']['ricci_max_err']:.2e} "
        f"| Cartan K38={payload['milnor_curvature']['cartan_sectional_k38']:.2e} "
        f"| L=1 U(1) e={payload['l1_u1_plaquette_defect']}"
    )
    for r in payload["sd_floor_rows"]:
        print(f"  SD b={r['beta']:.2f} | <e_4D>={r['mean_e_4d']} >= floor={r['sd_floor_4d']} (margin=+{r['margin_above_floor']})")
    cs = payload["channel_split"]
    print(
        f"  U(1) slopes (t=1->2): sin(Delta=2)={cs['u1_sin_eff_exponent_1_to_2']} "
        f"| e(Delta=4)={cs['u1_e_eff_exponent_1_to_2']}"
    )
    print(
        f"  Elitzur |psi_after|={payload['elitzur_gauge_erasure']['psi_norm_after_1024_haar']} "
        f"(before={payload['elitzur_gauge_erasure']['psi_norm_before']}) "
        f"| SU(3) psi_corr={payload['elitzur_gauge_erasure']['su3_psi_corr_t0_t3']}"
    )


if __name__ == "__main__":
    main()
