"""Zero-trust unit tests for CAP-0002 (06_UDC Quotient-Gram & Feshbach-Schur Certifier)."""

from __future__ import annotations

import importlib.util
from pathlib import Path
import sys

import numpy as np
import pytest

MODULE_PATH = (
    Path(__file__).resolve().parents[2]
    / "scripts"
    / "agent_capabilities"
    / "oracle"
    / "cap-0002_06_udc_quotient_gram_certifier.py"
)

_SPEC = importlib.util.spec_from_file_location("cap_0002_certifier", MODULE_PATH)
assert _SPEC is not None and _SPEC.loader is not None
_MOD = importlib.util.module_from_spec(_SPEC)
sys.modules["cap_0002_certifier"] = _MOD
_SPEC.loader.exec_module(_MOD)


def test_cap_0002_self_test() -> None:
    assert _MOD.self_test() is True


def test_rejects_non_hermitian_h() -> None:
    H_bad = np.array([[1.0, 0.5], [0.0, 2.0]], dtype=np.float64)
    with pytest.raises(ValueError, match="Hermitian"):
        _MOD.certify_quotient_gram(H_bad, "02_Yang_Mills_4D")


def test_rejects_w_kept_fully_inside_nullspace() -> None:
    H = np.eye(4, dtype=np.float64)
    D_in = np.array([[1.0, 0.0], [0.0, 1.0], [0.0, 0.0], [0.0, 0.0]], dtype=np.float64)
    W_null = np.array([[1.0], [1.0], [0.0], [0.0]], dtype=np.float64)
    with pytest.raises(ValueError, match="zero projection"):
        _MOD.certify_quotient_gram(H, "02_Yang_Mills_4D", D_in=D_in, W_kept=W_null)


def test_rejects_partial_nullspace_rank_drop_by_default() -> None:
    H = 2.0 * np.eye(6, dtype=np.float64)
    D_in = np.array([[1.0], [0.0], [0.0], [0.0], [0.0], [0.0]], dtype=np.float64)
    # Column 2 lies in span{D_in, col 0} -> after projecting out D_in, rk = 2 < k = 3
    W_partial = np.array(
        [
            [0.0, 0.0, 1.0],
            [1.0, 0.0, 1.0],
            [0.0, 1.0, 0.0],
            [0.0, 0.0, 0.0],
            [0.0, 0.0, 0.0],
            [0.0, 0.0, 0.0],
        ],
        dtype=np.float64,
    )
    with pytest.raises(ValueError, match="partial nullspace rank drop"):
        _MOD.certify_quotient_gram(H, "02_Yang_Mills_4D", D_in=D_in, W_kept=W_partial)

    # Explicit opt-in returns strictly isometric (N x rk) basis without spurious 0 eigenvalues
    res = _MOD.certify_quotient_gram(
        H, "02_Yang_Mills_4D", D_in=D_in, W_kept=W_partial, allow_rank_drop=True
    )
    assert res["certificate"]["rank_W_kept_input"] == 3
    assert res["certificate"]["rank_W_kept_phys"] == 2
    assert res["certificate"]["target_dim"] == 2
    assert res["certificate"]["certified_spd"] is True
    assert abs(res["certificate"]["lambda_min"] - 2.0) < 1e-12


def test_complex_hermitian_p0_nonzero_block_via_run_capability() -> None:
    H_c = np.array(
        [
            [3.0 + 0.0j, 0.4 - 0.6j, 0.0 + 0.0j],
            [0.4 + 0.6j, 2.5 + 0.0j, 0.2 + 0.1j],
            [0.0 + 0.0j, 0.2 - 0.1j, 1.8 + 0.0j],
        ],
        dtype=np.complex128,
    )
    D_c = np.array([[0.0], [0.0], [1.0]], dtype=np.complex128)
    out = _MOD.run_capability(
        {
            "H": H_c,
            "workspace": "02_Yang_Mills_4D",
            "D_in": D_c,
        }
    )
    cert = out["certificate"]
    assert out["status"] == "ok"
    assert cert["certified_spd"] is True
    assert cert["quotient_dim"] == 2
    assert cert["residual_null_leak"] < 1e-14


def test_polar_alignment_preserves_exact_off_diag_decay() -> None:
    H = np.diag([1.0, 1.0, 2.0, 2.0])
    H[2, 3] = H[3, 2] = -0.375
    W_kept = np.eye(4)[:, 2:4]
    coords = np.array([[0.0], [1.0]], dtype=np.float64)
    res = _MOD.certify_quotient_gram(H, "02_Yang_Mills_4D", W_kept=W_kept, coords=coords)
    assert abs(res["certificate"]["off_diag_decay"]["1.0000"] - 0.375) < 1e-12


def test_kodaira_dipole_parameter_validation() -> None:
    mp = np.eye(2, dtype=np.float64)
    with pytest.raises(ValueError, match="prime p"):
        _MOD.kodaira_dipole_arakelov_from_mp(mp, np.array([1.0, 1.0]), prime=1)
    with pytest.raises(ValueError, match="strictly positive"):
        _MOD.kodaira_dipole_arakelov_from_mp(mp, np.array([1.0, 0.0]), prime=2)
    empty_i1 = _MOD.kodaira_dipole_arakelov_from_mp(np.zeros((1, 1)), np.array([1.0]), prime=5)
    assert empty_i1.shape == (0, 0)
