"""0-RNG Probe: Finite 600-cell (2I) Freezing Wall vs. Continuous SU(2) Single-Plaquette Action.

Computes exact zero-RNG analytical expectations for:
  - Continuous SU(2): <1 - (1/2) Tr(U)> = 1 - I_2(beta) / I_1(beta)  (smoothly -> 3 / (2*beta) as beta -> inf)
  - Discrete 2I (120 elements, 600-cell): exact finite sum over all 120 vertices of 2I
      Z_2I(beta) = sum_{g in 2I} exp(-beta * (1 - w_g))
      <Delta S>_2I(beta) = (1 / Z_2I) sum_{g in 2I} (1 - w_g) exp(-beta * (1 - w_g))
      (freezes exponentially as 12 * 0.19098 * exp(-0.19098 * beta) -> 0!)

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from test_600_cell_2i_clifford_torus import build_600_cell_vertices


def bessel_i_series(nu: int, x: float, terms: int = 80) -> float:
    """Exact convergent power series for modified Bessel I_nu(x) (0-RNG, no scipy needed)."""
    half_x = 0.5 * x
    total = 0.0
    term = (half_x ** nu) / math.factorial(nu)
    total += term
    for k in range(1, terms):
        term *= (half_x * half_x) / (k * (k + nu))
        total += term
        if term < 1e-16 * total:
            break
    return total


def main() -> None:
    verts = build_600_cell_vertices()
    assert verts.shape[0] == 120
    # Wilson action per plaquette: dS = 1 - w (where w = (1/2) Tr(U) = verts[:, 0])
    ds_vals = 1.0 - verts[:, 0]
    ds_nonzero = ds_vals[ds_vals > 1e-12]
    ds_min = float(np.min(ds_nonzero))
    mult_min = int(np.sum(np.abs(ds_vals - ds_min) < 1e-9))

    phi = (1.0 + math.sqrt(5.0)) / 2.0
    expected_min = 1.0 - phi / 2.0
    assert abs(ds_min - expected_min) < 1e-11
    assert mult_min == 12

    print(f"2I EXACT GAP: ds_min = {ds_min:.10f} (1 - phi/2 = {expected_min:.10f}), degeneracy = {mult_min}")
    print("\n  beta  |  <dS>_cont_SU2  |   <dS>_2I(120)  |  Ratio (2I / cont) |  P(U == I2) in 2I")
    print("  ------+-----------------+-----------------+--------------------+-------------------")
    for beta in [1.0, 2.0, 3.0, 4.0, 6.0, 10.0, 20.0, 40.0, 60.0]:
        # Continuous SU(2): exact single-plaquette expectation = 1 - I_2(beta) / I_1(beta)
        i1 = bessel_i_series(1, beta, terms=200)
        i2 = bessel_i_series(2, beta, terms=200)
        ds_cont = 1.0 - (i2 / i1)

        # Discrete 2I: exact shifted-exponent finite sum
        weights = np.exp(-beta * ds_vals)
        z_2i = float(np.sum(weights))
        ds_2i = float(np.sum(ds_vals * weights) / z_2i)
        p_id = float(1.0 / z_2i)
        ratio = ds_2i / ds_cont
        print(f"  {beta:5.1f} |    {ds_cont:11.6e} |    {ds_2i:11.6e} |       {ratio:10.4e}   |     {p_id:10.6f}")

    print("\nPASS: 2I_VS_CONTINUOUS_SU2_FREEZING_WALL")


if __name__ == "__main__":
    main()
