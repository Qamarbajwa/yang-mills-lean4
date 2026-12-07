#!/usr/bin/env python3
"""Unit tests verifying Probe 551's 3 quantum circuit predictions and 4 NASA/NIST benchmarks."""

import json
from pathlib import Path
from scripts.probe_551_qiskit_driven_dissipative_flame_qpu_and_nasa_nist_audit import (
    run_probe_551,
)

REPORT_PATH = Path(
    r"D:\Comfy UI\yang mills and the mass gap\reports\probe_551_qiskit_driven_dissipative_flame_qpu_and_nasa_nist_audit.json"
)


def test_probe_551_all_seven_checks_pass():
    report = run_probe_551()
    assert REPORT_PATH.exists()
    disk_report = json.loads(REPORT_PATH.read_text(encoding="utf-8"))
    assert disk_report["status"] == "PASS"

    # 3 Quantum Circuit Predictions
    p1 = disk_report["prediction_1_shock_recovery"]
    assert p1["pass"] is True
    assert p1["f_cold_step5"] <= 0.25
    assert p1["f_flame_step5"] <= 0.25
    assert p1["f_flame_step15"] >= 0.90
    assert p1["f_cold_step15"] <= 0.25

    p2 = disk_report["prediction_2_bonding_vs_antibonding"]
    assert p2["pass"] is True
    assert abs(p2["bonding_delta_0"]["c_xy_flame_step15"]) >= 0.85
    assert abs(p2["bonding_delta_0"]["c_xy_cold_step15"]) <= 0.35
    assert abs(p2["antibonding_delta_pi"]["c_xy_flame_step15"]) >= 0.85
    assert abs(p2["antibonding_delta_pi"]["c_xy_cold_step15"]) <= 0.35

    p3 = disk_report["prediction_3_spinor_ramsey_360_720"]
    assert p3["pass"] is True
    rx = p3["ramsey_x_expectations"]
    assert rx["deg_0"] > 0.90
    assert rx["deg_360"] < -0.90
    assert rx["deg_720"] > 0.90

    # 4 Empirical NASA / NIST / Kitahata Benchmarks
    emp = disk_report["empirical_benchmarks"]
    assert emp["nasa_psi23_sofball_acme"]["pass"] is True
    assert emp["nasa_psi22_acme_efield"]["pass"] is True
    assert emp["nist_asd_lifbase"]["pass"] is True
    assert emp["kitahata_forrester_coupled_flames"]["pass"] is True
