"""Test suite for Central Sphere Inversion, Critical Line Conformal Equator & Holonomy Bridge.

Verifies the mathematical counterparts of RiemannCentralSphereAndHolonomyBridgeCert.lean:
1. Cayley transform maps the critical line Re(s) = 1/2 (delta = 0) to unit circle |w| = 1.
2. Functional reflection s <-> 1 - s acts as exact geometric spherical inversion |w(delta)|^2 * |w(-delta)|^2 = 1.
3. Unitary eigenvalue confinement: unitary matrices U in SU(2) have eigenvalues on |z| = 1.
4. Gauge holonomy contraction ratio r = 4/11 < 1 and geometric series multiplier 11/7.
"""

import numpy as np
import pytest


def cayley_radius_sq(delta: float, t: float) -> float:
    return ((delta - 1.0) ** 2 + t ** 2) / ((delta + 1.0) ** 2 + t ** 2)


def test_critical_line_maps_to_sphere_surface():
    """Verify |w(0, t)|^2 == 1.0 identically across heights t in [-1000, 1000]."""
    t_vals = np.linspace(-1000.0, 1000.0, 500)
    for t in t_vals:
        r_sq = cayley_radius_sq(0.0, t)
        assert np.isclose(r_sq, 1.0, atol=1e-14), f"Failed at t={t}: r_sq={r_sq}"


def test_reflection_symmetry_is_spherical_inversion():
    """Verify |w(delta, t)|^2 * |w(-delta, t)|^2 == 1.0 across random off-line points."""
    np.random.seed(42)
    deltas = np.random.uniform(0.01, 10.0, 200)
    ts = np.random.uniform(-50.0, 50.0, 200)

    for delta, t in zip(deltas, ts):
        r_sq_plus = cayley_radius_sq(delta, t)
        r_sq_minus = cayley_radius_sq(-delta, t)
        prod = r_sq_plus * r_sq_minus
        assert np.isclose(prod, 1.0, atol=1e-13), f"Inversion failed at delta={delta}, t={t}: prod={prod}"


def test_unitary_eigenvalue_confinement_su2():
    """Verify that random SU(2) holonomy matrices have eigenvalues strictly on the unit circle."""
    np.random.seed(1337)
    for _ in range(100):
        # Random quaternion on S^3
        q = np.random.randn(4)
        q /= np.linalg.norm(q)
        q0, q1, q2, q3 = q

        # SU(2) matrix representation
        U = np.array([
            [q0 + 1j * q3, q2 + 1j * q1],
            [-q2 + 1j * q1, q0 - 1j * q3]
        ])

        # Verify unitarity U^dagger U = I
        identity = np.eye(2, dtype=complex)
        assert np.allclose(U.conj().T @ U, identity, atol=1e-14)

        # Eigenvalues must have |lambda| == 1
        eigenvalues = np.linalg.eigvals(U)
        for ev in eigenvalues:
            assert np.isclose(np.abs(ev), 1.0, atol=1e-14)


def test_gauge_holonomy_contraction_parameters():
    """Verify Symanzik and twist parameters evaluate to exact 4/11 and 11/7."""
    c_0 = 5.0 / 3.0
    c_1 = -1.0 / 12.0
    delta_twist = 2.0

    r_gauge = (c_0 + 4.0 * c_1) / (delta_twist + c_0)
    assert np.isclose(r_gauge, 4.0 / 11.0, atol=1e-15)
    assert 0.0 < r_gauge < 1.0

    geom_cap = 1.0 / (1.0 - r_gauge)
    assert np.isclose(geom_cap, 11.0 / 7.0, atol=1e-15)
