"""Deterministic Verification Suite for Multi-Wavelength Torus Harvester & Time Engine.

Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Author: Qamar Munawer
Methodology Note: ai is being used as a tool
"""

from __future__ import annotations

import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
if str(HERE.parent) not in sys.path:
    sys.path.insert(0, str(HERE.parent))

from multi_wavelength_torus_harvester import (  # noqa: E402
    TorusHarvesterConfig,
    evaluate_planar_vs_torus_harvester,
    evaluate_strang_vs_lie_trotter_su3,
    evaluate_tandem_and_rectenna,
)


def main() -> None:
    # 1. Weak-absorption mid-IR benchmark: mu = 1000 m^-1 (10 cm^-1), L_d = 5 um -> mu*L_d = 0.005 (0.5%)
    matched_cfg = TorusHarvesterConfig(
        absorption_coeff_m_inv=1000.0,
        diffusion_length_m=5.0e-6,
        major_radius_m=50.0e-6,
        minor_radius_m=0.5e-6,
        toroidal_laps=12,
        ring_capture_lifetime_s=2.5e-12,
        carrier_extract_lifetime_s=2.5e-12,  # Critical time-rate match tau_c == tau_a
    )
    mismatched_cfg = TorusHarvesterConfig(
        absorption_coeff_m_inv=1000.0,
        diffusion_length_m=5.0e-6,
        major_radius_m=50.0e-6,
        minor_radius_m=0.5e-6,
        toroidal_laps=12,
        ring_capture_lifetime_s=2.5e-12,
        carrier_extract_lifetime_s=25.0e-12,  # 10x rate mismatch
    )

    res_matched = evaluate_planar_vs_torus_harvester(matched_cfg)
    res_mismatched = evaluate_planar_vs_torus_harvester(mismatched_cfg)

    assert res_matched["eta_planar_max"] < res_matched["planar_ceiling_mu_Ld"]
    assert abs(res_matched["eta_temporal_coupled"] - 1.0) < 1e-15
    assert res_mismatched["eta_temporal_coupled"] < 0.35
    assert res_matched["eta_torus_total"] > 0.85
    assert res_matched["eta_torus_total"] < 1.0  # Strict First-Law compliance
    assert res_matched["gain_over_planar_max"] > 170.0

    # 2. Symmetric Strang-Trotter vs. Lie-Trotter on non-commuting SU(3) generators
    res_trotter = evaluate_strang_vs_lie_trotter_su3(tau=0.35)
    assert res_trotter["lie_skew_identity_err"] < 1e-15
    assert res_trotter["lie_nonhermitian_norm"] > 0.2
    assert res_trotter["strang_nonhermitian_norm"] < 1e-15
    assert res_trotter["strang_max_imag_eig"] < 1e-15

    # 3. Selective 3-bandgap window cascade + Carnot ceiling + THz tunneling rectenna
    res_tandem = evaluate_tandem_and_rectenna(
        bands_flux_and_energies=[
            (1.0e18, 0.35, 0.45),  # Mid-IR bottom cell
            (1.0e18, 1.12, 1.30),  # Near-IR middle cell
            (0.8e18, 1.85, 2.10),  # Visible top window
        ],
        omega_rad_s=2.0e13,
        tau_rc_s=2.0e-14,  # omega * tau_RC = 0.4 < 1
        T_cold_K=300.0,
        T_hot_K=1200.0,
    )
    assert res_tandem["tandem_gain_ev_s"] > 0.0
    assert 0.0 < res_tandem["eta_tandem_spectrum"] < 1.0
    assert abs(res_tandem["carnot_thermal_ceiling"] - 0.75) < 1e-15
    assert res_tandem["rectenna_rc_transfer"] > 0.5

    receipt = {
        "module": "multi_wavelength_torus_harvester",
        "author": "Qamar Munawer",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": "verified-finite",
        "open_horizon_lock": "STRICTLY OPEN",
        "status": "PASS",
        "torus_matched": res_matched,
        "torus_mismatched": res_mismatched,
        "strang_vs_lie_trotter": res_trotter,
        "tandem_and_rectenna": res_tandem,
    }
    out_path = HERE / "torus_harvester_verification_receipt.json"
    out_path.write_text(json.dumps(receipt, indent=2), encoding="utf-8")
    print(f"[PASS] Wrote {out_path}")


if __name__ == "__main__":
    main()
