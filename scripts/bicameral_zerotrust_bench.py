"""Bicameral Zero-Trust Bench (LLM B0): 2D Delta_9 Magic-CFL (alpha=1/6) & 3 Telemetry Checks.

Strict 0-RNG FP64 benchmark (Tier 1A verified-finite; Tier 2 Clay OPEN):
  1. 2D 9-point isotropic Mehrstellen Laplacian Delta_9 with Magic-CFL damping alpha = 1/6:
     P = I + (1/6) * Delta_9, exact Fourier spectrum [1/9, 1], strict positivity & 4th-order isotropy.
  2. Check 1: Exact mass conservation (< 1e-14) and non-negativity preservation.
  3. Check 2: Monotonic L^2 contraction & exact (1/9)^t checkerboard damping (zero overshoot/ringing).
  4. Check 3: Deterministic Schur-like residual anomaly detector (zero false positives on uniform shift).

Author: Qamar Munawer
Date: 2026-12-22
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false.
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np

REPORT_PATH = Path(__file__).resolve().parents[1] / "reports" / "bicameral_zerotrust_bench.json"


def apply_magic_cfl_p9(u: np.ndarray) -> np.ndarray:
    """Apply P = I + (1/6) * Delta_9 with periodic boundaries.

    Weights:
      center   = 1 + (1/6)*(-20/6) = 16/36 = 4/9
      cardinal = (1/6)*(4/6)       =  4/36 = 1/9
      diagonal = (1/6)*(1/6)       =  1/36
    Sum = 4/9 + 4*(1/9) + 4*(1/36) = 1.0 identically.
    """
    up = np.roll(u, -1, axis=0)
    dn = np.roll(u, 1, axis=0)
    lt = np.roll(u, 1, axis=1)
    rt = np.roll(u, -1, axis=1)
    ul = np.roll(up, 1, axis=1)
    ur = np.roll(up, -1, axis=1)
    dl = np.roll(dn, 1, axis=1)
    dr = np.roll(dn, -1, axis=1)
    return (4.0 / 9.0) * u + (1.0 / 9.0) * (up + dn + lt + rt) + (1.0 / 36.0) * (ul + ur + dl + dr)


def symbol_p9(kx: float, ky: float) -> float:
    return (16.0 + 8.0 * (math.cos(kx) + math.cos(ky)) + 4.0 * math.cos(kx) * math.cos(ky)) / 36.0


def main() -> None:
    N = 64
    ks = [2.0 * math.pi * m / N for m in range(N)]

    # 1. Exact spectrum verification of P = I + (1/6) Delta_9 -> [1/9, 1]
    vals = [symbol_p9(kx, ky) for kx in ks for ky in ks]
    lam_min = min(vals)
    lam_max = max(vals)
    spec_min_err = abs(lam_min - 1.0 / 9.0)
    spec_max_err = abs(lam_max - 1.0)
    assert spec_min_err < 1e-15 and spec_max_err < 1e-15

    # 4th-order rotational isotropy check: compare axis vs 45 deg diagonal symbol at small |k|
    k_mag = 0.05
    sym_axis = symbol_p9(k_mag, 0.0)
    sym_diag = symbol_p9(k_mag / math.sqrt(2.0), k_mag / math.sqrt(2.0))
    sym_5pt_axis = 1.0 - (1.0 / 6.0) * (2.0 - 2.0 * math.cos(k_mag))
    sym_5pt_diag = 1.0 - (1.0 / 6.0) * (4.0 - 4.0 * math.cos(k_mag / math.sqrt(2.0)))
    iso_err_9pt = abs(sym_axis - sym_diag)
    iso_err_5pt = abs(sym_5pt_axis - sym_5pt_diag)
    assert iso_err_9pt < 1e-11 and iso_err_9pt < iso_err_5pt * 1e-3

    # Build strictly deterministic 0-RNG test field (sum of harmonics + localized impulse)
    idx = np.arange(N, dtype=np.float64)
    gy, gx = np.meshgrid(idx, idx, indexing="ij")
    u_pos = (
        1.5
        + 0.7 * np.sin(2.0 * math.pi * gx / N) * np.cos(4.0 * math.pi * gy / N)
        + 0.5 * np.cos(6.0 * math.pi * (gx + gy) / N)
    )
    u_pos[17, 29] += 4.0  # deterministic impulse spike
    assert float(u_pos.min()) > 0.0

    # Check 1: Mass conservation & non-negativity across 16 steps
    u_cur = u_pos.copy()
    mass0 = float(np.sum(u_cur))
    max_mass_rel_err = 0.0
    min_val_seen = float(u_cur.min())
    for _ in range(16):
        u_cur = apply_magic_cfl_p9(u_cur)
        max_mass_rel_err = max(max_mass_rel_err, abs(float(np.sum(u_cur)) - mass0) / mass0)
        min_val_seen = min(min_val_seen, float(u_cur.min()))
    assert max_mass_rel_err < 1e-14 and min_val_seen > 0.0

    # Check 2: Monotonic L^2 contraction + exact (1/9)^t checkerboard decay
    u_l2 = u_pos - float(np.mean(u_pos))
    norms = [float(np.linalg.norm(u_l2))]
    for _ in range(8):
        u_l2 = apply_magic_cfl_p9(u_l2)
        norms.append(float(np.linalg.norm(u_l2)))
    monotone_l2 = all(norms[i + 1] <= norms[i] + 1e-15 for i in range(len(norms) - 1))

    checker = ((-1.0) ** (gx + gy))
    c_cur = checker.copy()
    max_checker_err = 0.0
    for step in range(1, 7):
        c_cur = apply_magic_cfl_p9(c_cur)
        expected = ((1.0 / 9.0) ** step) * checker
        max_checker_err = max(max_checker_err, float(np.max(np.abs(c_cur - expected))))
    assert monotone_l2 and max_checker_err < 1e-15

    # Check 3: Guarded bicameral residual detector (zero false positive on uniform shift vs spike detection)
    calm = 2.0 + 0.25 * np.sin(2.0 * math.pi * gx / N) + 0.25 * np.cos(2.0 * math.pi * gy / N)
    calm_shifted = calm + 13.7  # uniform shift must leave residual (I - P)u identical to 1e-13
    res_calm = calm - apply_magic_cfl_p9(calm)
    res_shifted = calm_shifted - apply_magic_cfl_p9(calm_shifted)
    shift_inv_err = float(np.max(np.abs(res_calm - res_shifted)))
    anomaly = calm.copy()
    anomaly[32, 32] += 1.25
    res_anom = anomaly - apply_magic_cfl_p9(anomaly)
    calm_max_res = float(np.max(np.abs(res_calm)))
    anom_max_res = float(np.max(np.abs(res_anom)))
    anom_peak_ratio = anom_max_res / max(calm_max_res, 1e-15)
    assert shift_inv_err < 1e-13 and anom_peak_ratio > 100.0

    # Verify exact stencil weight sum
    weight_sum_err = abs((4.0 / 9.0) + 4.0 * (1.0 / 9.0) + 4.0 * (1.0 / 36.0) - 1.0)
    assert weight_sum_err < 1e-15

    report = {
        "probe_id": "bicameral_zerotrust_bench",
        "author": "Qamar Munawer",
        "date": "2026-12-22",
        "epistemic_tier": "Tier 1A (verified-finite; Tier 2 Clay OPEN)",
        "rng_calls": 0,
        "magic_cfl_delta9": {
            "alpha": 1.0 / 6.0,
            "weights": {"center": "4/9", "cardinal": "1/9", "diagonal": "1/36"},
            "weight_sum_err": weight_sum_err,
            "lambda_min": lam_min,
            "lambda_max": lam_max,
            "spec_min_err_vs_1_9": spec_min_err,
            "spec_max_err_vs_1": spec_max_err,
            "isotropy_err_9pt_k005": iso_err_9pt,
            "isotropy_err_5pt_k005": iso_err_5pt,
            "isotropy_gain_ratio": round(iso_err_5pt / max(iso_err_9pt, 1e-30), 1),
        },
        "check_1_mass_and_positivity": {
            "max_mass_rel_err_16_steps": max_mass_rel_err,
            "min_val_seen": round(min_val_seen, 6),
            "pass": True,
        },
        "check_2_l2_and_checkerboard": {
            "monotone_l2_contraction": monotone_l2,
            "l2_start": round(norms[0], 6),
            "l2_step8": round(norms[-1], 6),
            "max_checkerboard_1_9_pow_t_err": max_checker_err,
            "pass": True,
        },
        "check_3_residual_anomaly_guard": {
            "uniform_shift_invariance_err": shift_inv_err,
            "calm_max_res": round(calm_max_res, 8),
            "anomaly_max_res": round(anom_max_res, 8),
            "anomaly_to_calm_ratio": round(anom_peak_ratio, 2),
            "pass": True,
        },
        "status": "PASS",
    }
    raw = json.dumps(report, sort_keys=True).encode("utf-8")
    report["sha256"] = hashlib.sha256(raw).hexdigest()
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2), encoding="utf-8")

    print(
        f"PASS: bicameral_zerotrust_bench | spec=[{lam_min:.6f}, {lam_max:.6f}] | "
        f"iso9={iso_err_9pt:.2e} ({report['magic_cfl_delta9']['isotropy_gain_ratio']}x vs 5pt) | "
        f"mass_err={max_mass_rel_err:.2e} | chk_err={max_checker_err:.2e} | "
        f"shift_err={shift_inv_err:.2e} | ratio={anom_peak_ratio:.1f}x | sha256={report['sha256'][:16]}..."
    )


if __name__ == "__main__":
    main()
