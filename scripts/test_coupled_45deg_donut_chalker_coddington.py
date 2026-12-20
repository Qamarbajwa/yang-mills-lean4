"""0-RNG Probe: Coupled 45-Degree Donut Network (Chalker-Coddington Saddle-Point Model).

Couples a 2x2 ring of 4 chiral 45-degree donut loops (each 4 edges around a plaquette ->
16 total directed channels) across 4 saddle-point corner portals with tunable scattering
angle alpha in [0, pi/2]:
  S(alpha) = [[cos(alpha), -sin(alpha)], [sin(alpha), cos(alpha)]]
    - alpha = 0      : disconnected 4x isolated donut loops (localized / insulating)
    - alpha = pi/4   : exact 50/50 Chalker-Coddington critical balance (delocalized!)
    - alpha = pi/2   : pure inter-donut transfer (all energy hops off its starting donut)

Also adds an inter-donut gauge phase / SO(3) twist to measure unitarity conservation
and inter-donut participation ratio (IPR^-1 in [1, 4]).

Author: Qamar Munawer
Date: 2026-12-20
Methodology note: ai is being used as a tool.
Epistemic lock: WitnessBoundSUN3Tier2HorizonLock true false false (Tier 1A verified-finite; Tier 2 Clay OPEN).
"""

from __future__ import annotations

import math
import numpy as np


def build_network_step(alpha: float, flux_phi: float) -> np.ndarray:
    """Build exact 16x16 unitary evolution matrix U = P_link @ S_portal(alpha)."""
    # 4 donuts (d=0,1,2,3), 4 edges per donut (e=0:N, 1:E, 2:S, 3:W) -> 16 channels
    def idx(d: int, e: int) -> int:
        return d * 4 + e

    # Portal scattering at the 4 shared saddle corners between adjacent donuts
    # Each portal mixes 2 incoming channels into 2 outgoing channels with angle alpha
    c, s = math.cos(alpha), math.sin(alpha)
    s_mat = np.eye(16, dtype=np.complex128)
    portals = [
        (idx(0, 1), idx(1, 3)),  # donut 0 East  <-> donut 1 West
        (idx(1, 2), idx(2, 0)),  # donut 1 South <-> donut 2 North
        (idx(2, 3), idx(3, 1)),  # donut 2 West  <-> donut 3 East
        (idx(3, 0), idx(0, 2)),  # donut 3 North <-> donut 0 South
    ]
    for a, b in portals:
        s_mat[a, a] = c
        s_mat[a, b] = -s
        s_mat[b, a] = s
        s_mat[b, b] = c

    # Intra-donut cyclic propagation (0->1->2->3->0) with Peierls phase on edge 0
    p_mat = np.zeros((16, 16), dtype=np.complex128)
    for d in range(4):
        for e in range(4):
            phase = np.exp(1j * flux_phi * (1.0 if (d == 0 and e == 0) else 0.0))
            p_mat[idx(d, (e + 1) % 4), idx(d, e)] = phase

    return p_mat @ s_mat


def main() -> None:
    i16 = np.eye(16, dtype=np.complex128)
    max_unit_err = 0.0
    print("=== COUPLED 45-DEGREE DONUT NETWORK (2x2 CHALKER-CODDINGTON, phi=0.7 rad) ===")
    print("  alpha (deg) |  T=sin^2(a)  |  donut0_energy  |  other3_energy  |  eff_donuts (1/IPR) |  unit_err")
    print("  ------------+--------------+-----------------+-----------------+---------------------+----------")

    psi0 = np.zeros(16, dtype=np.complex128)
    psi0[0] = 1.0  # start 100% on donut 0, edge 0

    for deg in [0.0, 15.0, 30.0, 45.0, 60.0, 75.0, 90.0]:
        alpha = math.radians(deg)
        u_step = build_network_step(alpha, flux_phi=0.7)
        u_err = float(np.linalg.norm(u_step.conj().T @ u_step - i16, "fro"))
        max_unit_err = max(max_unit_err, u_err)

        # Average donut probability distribution over 32 ticks
        psi = psi0.copy()
        p_donut_avg = np.zeros(4, dtype=np.float64)
        for _ in range(32):
            psi = u_step @ psi
            for d in range(4):
                p_donut_avg[d] += float(np.sum(np.abs(psi[d * 4 : (d + 1) * 4]) ** 2))
        p_donut_avg /= 32.0
        eff_donuts = 1.0 / float(np.sum(p_donut_avg ** 2))
        trans = math.sin(alpha) ** 2
        print(
            f"   {deg:7.1f}    |    {trans:6.4f}    |     {p_donut_avg[0]:8.5f}    |     {1.0 - p_donut_avg[0]:8.5f}    |       {eff_donuts:8.4f}      |  {u_err:.2e}"
        )

    assert max_unit_err < 1e-14
    print(f"\nPASS: COUPLED_45DEG_DONUT_NETWORK (max_unitarity_err={max_unit_err:.2e})")


if __name__ == "__main__":
    main()
