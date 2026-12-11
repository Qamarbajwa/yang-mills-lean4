"""
Probe 569 — Milestone F22: Exact Continuous Bochner-Haar Lie-Derivative IBP on 4D SU(3)
& Finite-L 4pi/L vs. Massive Glueball Plateau Dispersion Split.

Verifies on RTX A2000 (< 600 MB VRAM):
1. Analytical Lie-derivative matches finite-difference rotation U_l -> exp(i eps T_a) U_l to < 1e-6,
   and <d_a psi_a> = <psi_a d_a S_W> holds across L in {4, 6, 8} at beta = 5.7 alongside
   IBP -> Cauchy-Schwarz <d psi>^2 <= <psi^2> <dS^2>.
2. 4D Coulomb U(1) (beta = 4.0, L in {6, 8, 12, 16}): 1-photon E_1gamma(L) tracks 2*pi/L and
   2-photon 0++ E_2gamma(L) tracks 4*pi/L -> 0 (L * E_2gamma bounded ~ 4*pi).
3. 4D SU(3) (beta = 5.5, 2-step spatial APE, L in {6, 8, 12}): 0++ glueball mass m_0++(L) > 0.90
   stays on an L-independent plateau (L * m_0++ grows linearly) and E(p_1) > m_0++(0).
4. CUDA Test #143 PASS (< 600 MB VRAM).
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

from test_su3_lattice_4d import test_143_milestone_f22_bochner_haar_ibp_and_dispersion_4d  # noqa: E402
from ymmg.su3_lattice_4d import run_probe_569_milestone_f22_bochner_haar_ibp_and_dispersion_split_4d  # noqa: E402


def main() -> None:
    test_143_milestone_f22_bochner_haar_ibp_and_dispersion_4d()
    print("CUDA_TEST_143_PASS")

    t0 = time.perf_counter()
    res = run_probe_569_milestone_f22_bochner_haar_ibp_and_dispersion_split_4d(
        ibp_Ls=(4, 6, 8),
        u1_Ls=(6, 8, 12, 16),
        su3_Ls=(6, 8, 12),
    )
    elapsed = time.perf_counter() - t0
    payload = {
        "probe": "Probe 569 — Milestone F22 Bochner-Haar Lie IBP & Finite-L 4pi/L vs Plateau Split",
        "elapsed_sec": round(elapsed, 2),
        **res,
    }
    raw_bytes = json.dumps(payload, indent=2).encode("utf-8")
    sha = hashlib.sha256(raw_bytes).hexdigest()
    payload["sha256"] = sha

    out_path = ROOT / "reports" / "probe_569_milestone_f22_bochner_haar_ibp_and_dispersion_gpu.json"
    out_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(
        f"PROBE_569_DONE | device={payload['device']} | elapsed={payload['elapsed_sec']}s "
        f"| PeakAlloc={payload['peak_vram_allocated_mb']} MB "
        f"| ALL_PASS={payload['all_checks_pass']} | SHA256={sha[:16]}..."
    )
    print(f"  LieDeriv FD err={payload['lie_derivative_fd_err']:.2e}")
    for r in payload["ibp_rows"]:
        print(
            f"  IBP L={r['L']} | <dpsi>={r['lhs1_dpsi']} vs <psi dS>={r['rhs1_psi_dS']} (rel={r['rel_err_1']}) "
            f"| <dPsi6>={r['lhs6_dPsi']} vs <Psi6 dS>={r['rhs6_Psi_dS']} (rel={r['rel_err_6']}) "
            f"| CS_ok={r['cauchy_schwarz_ok']}"
        )
    for r in payload["u1_dispersion_rows"]:
        print(
            f"  U1  L={r['L']:2d} | E_1g={r['E_1gamma_measured']} (2pi/L={r['E_1gamma_2pi_over_L']}) "
            f"| E_2g={r['E_2gamma_0pp_measured']} (4pi/L={r['E_2gamma_4pi_over_L']}) | L*E2g={r['L_times_E2gamma']}"
        )
    for r in payload["su3_dispersion_rows"]:
        print(
            f"  SU3 L={r['L']:2d} | m_0++={r['m_0pp_plateau_t0_t1']} | E(p1)={r['E_p1_measured_t0_t1']} "
            f"(rel={r['E_p1_relativistic_pred']}) | L*m={r['L_times_m0pp']}"
        )


if __name__ == "__main__":
    main()
