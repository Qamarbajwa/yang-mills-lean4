"""
tests/test_su3_lattice_4d.py
Unit test suite for the genuine 4D SU(3) lattice gauge engine in src/ymmg/su3_lattice_4d.py.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

from __future__ import annotations

import math
import torch

from ymmg.su3_lattice_4d import (
    average_plaquette_and_time_slices,
    checkerboard_metropolis_overrelaxation_sweep,
    cold_start_su3_4d,
    luscher_gradient_flow_step_4d,
    measure_su3_correlator_4d,
    project_to_su3,
)


def apply_random_gauge_transform_4d(u: torch.Tensor) -> torch.Tensor:
    L = u.shape[0]
    g = project_to_su3(torch.randn((L, L, L, L, 3, 3), dtype=torch.complex128, device=u.device))
    u_g = torch.empty_like(u)
    for mu in range(4):
        g_shift = torch.roll(g, shifts=-1, dims=mu)
        u_g[..., mu, :, :] = g @ u[..., mu, :, :] @ g_shift.conj().transpose(-1, -2)
    return u_g


def test_su3_projection_and_exact_4d_gauge_invariance() -> None:
    torch.manual_seed(42)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    u = project_to_su3(torch.randn((L, L, L, L, 4, 3, 3), dtype=torch.complex128, device=device))

    eye = torch.eye(3, dtype=torch.complex128, device=device)
    unit_err = float(torch.max(torch.abs(u @ u.conj().transpose(-1, -2) - eye)).item())
    det_err = float(torch.max(torch.abs(torch.linalg.det(u) - 1.0)).item())
    assert unit_err < 1e-13
    assert det_err < 1e-13

    u_gauged = apply_random_gauge_transform_4d(u)
    p1, s1 = average_plaquette_and_time_slices(u)
    p2, s2 = average_plaquette_and_time_slices(u_gauged)
    assert abs(float(p1.item()) - float(p2.item())) < 1e-13
    assert float(torch.max(torch.abs(s1 - s2)).item()) < 1e-13


def test_mayer_activity_linear_bound_and_gradient_flow_smoothing() -> None:
    torch.manual_seed(234)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    L = 4
    beta = 5.6
    u = cold_start_su3_4d(L, device)
    for _ in range(4):
        u = checkerboard_metropolis_overrelaxation_sweep(u, beta=beta, eps=0.22)

    plaq_before, _ = average_plaquette_and_time_slices(u)
    s_p = beta * (1.0 - float(plaq_before.item()))
    mayer_p = math.exp(-s_p) - 1.0
    assert -1.0 < mayer_p <= 0.0
    assert abs(mayer_p) <= s_p + 1e-15

    u_flow, e_after = luscher_gradient_flow_step_4d(u, dt=0.02)
    e_before = 2.0 * (1.0 - float(plaq_before.item()))
    assert e_after < e_before


def test_measure_su3_correlator_4d_end_to_end() -> None:
    res = measure_su3_correlator_4d(L=4, beta=5.6, n_therm=4, n_meas=6, n_skip=1, seed=101)
    assert 0.0 < res.mean_plaquette < 1.0
    assert len(res.c_t_mean) == 4
    assert len(res.c_t_jackknife_err) == 4
    assert res.c_t_mean[0] > 0.0
