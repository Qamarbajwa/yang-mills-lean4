#!/usr/bin/env python3
"""
4-Coupling (beta = 1.38, 1.42, 1.46, 1.50) Continuum Extrapolation for 4D D4 SU(2) Yang-Mills.

Extrapolates:
  1. sqrt(8 * t0(0.15)) * chi_ren^(1/4)   [pure gradient-flow topological scale]
  2. sqrt(8 * t0(0.15)) * m_0++           [0++ scalar glueball mass]
  3. R = chi_ren^(1/4) / m_0++            [direct ratio vs. continuum SU(2) = 0.1291]
  4. R_sep = [sqrt(8t0)*chi^(1/4)]_0 / [sqrt(8t0)*m_0++]_0  [independent ratio cross-check]

Zero-Trust Hygiene:
  - Never fabricates beta = 1.50 topology: requires --topo-150 <json> (or explicit --demo-forecast).
  - Audits tau_int(Q), Z_Q, and <Q> from beta = 1.50 topo JSON (warns if tau_int > 1.5).
  - Records SHA-256 hashes of all loaded JSON inputs in the output summary.
  - Epistemic Lock: continuum numerical fits are Tier 1B/numerical evidence only; Clay YM &
    Hypothesis 4.1 remain strictly OPEN under Tier 2.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
from dataclasses import dataclass, asdict
from pathlib import Path
from typing import Any

import numpy as np

SU2_CONT_RATIO = 0.1291
SU2_CONT_RATIO_ERR = 0.0025


@dataclass
class CouplingPoint:
    beta: float
    L: int
    t0: float
    t0_err: float
    chi_ren: float
    chi_ren_err: float
    m0: float
    m0_err: float
    m0_source: str
    topo_source: str
    Z_Q: float | None = None
    Z_Q_err: float | None = None
    tau_int: float | None = None
    tau_int_err: float | None = None
    Q_mean: float | None = None
    Q_mean_err: float | None = None

    @property
    def a2_over_t0(self) -> float:
        return 1.0 / self.t0

    @property
    def a4_over_t0sq(self) -> float:
        return 1.0 / (self.t0 * self.t0)

    @property
    def sqrt8t0(self) -> float:
        return math.sqrt(8.0 * self.t0)

    @property
    def sqrt8t0_err(self) -> float:
        return self.sqrt8t0 * 0.5 * (self.t0_err / self.t0) if self.t0 > 0 else 0.0

    @property
    def box_L_over_sqrt8t0(self) -> float:
        return self.L / self.sqrt8t0

    @property
    def chi14(self) -> float:
        return self.chi_ren ** 0.25

    @property
    def chi14_err(self) -> float:
        return self.chi14 * 0.25 * (self.chi_ren_err / self.chi_ren) if self.chi_ren > 0 else 0.0

    @property
    def s8_chi14(self) -> float:
        return self.sqrt8t0 * self.chi14

    @property
    def s8_chi14_err(self) -> float:
        return self.s8_chi14 * math.hypot(
            self.sqrt8t0_err / self.sqrt8t0,
            self.chi14_err / self.chi14,
        )

    @property
    def s8_m0(self) -> float:
        return self.sqrt8t0 * self.m0

    @property
    def s8_m0_err(self) -> float:
        return self.s8_m0 * math.hypot(
            self.sqrt8t0_err / self.sqrt8t0,
            self.m0_err / self.m0,
        )

    @property
    def R(self) -> float:
        return self.chi14 / self.m0

    @property
    def R_err(self) -> float:
        return self.R * math.hypot(self.chi14_err / self.chi14, self.m0_err / self.m0)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def _first(d: dict[str, Any], keys: list[str]) -> Any:
    for k in keys:
        if k in d and d[k] is not None:
            return d[k]
    return None


def _val_err(node: Any, err_fallback: Any = None) -> tuple[float | None, float | None]:
    if node is None:
        return None, None
    if isinstance(node, dict):
        v = _first(node, ["mean", "val", "value", "t0", "est"])
        e = _first(node, ["err", "std", "sigma", "t0_err", "se"])
        return (float(v) if v is not None else None), (float(e) if e is not None else 0.0)
    return float(node), (float(err_fallback) if err_fallback is not None else 0.0)


def read_gevp_json(path: Path, mass_mode: str = "1to2") -> dict[str, Any]:
    raw = json.loads(path.read_text(encoding="utf-8"))
    t0, t0_err = None, 0.0
    if "flow" in raw and isinstance(raw["flow"], dict):
        node = _first(raw["flow"], ["c=0.15", "0.15", "c015", "t0_015"])
        t0, t0_err = _val_err(node)
    if t0 is None:
        t0, t0_err = _val_err(
            _first(raw, ["t0_015", "t0_0.15", "t0"]),
            _first(raw, ["t0_015_err", "t0_0.15_err", "t0_err"]),
        )
    if t0 is None:
        raise KeyError(f"Missing t0(0.15) in {path}; keys={list(raw.keys())}")

    spec = raw.get("spectrum")
    m0, m0_err = None, None
    if isinstance(spec, list) and len(spec) > 0:
        by_dt: dict[int, dict[str, Any]] = {}
        for idx, row in enumerate(spec):
            if isinstance(row, dict):
                dt_val = int(_first(row, ["dt", "t"]) if _first(row, ["dt", "t"]) is not None else idx)
                by_dt[dt_val] = row

        if mass_mode == "1to2" and 1 in by_dt:
            m0 = _first(by_dt[1], ["m_eff", "meff", "a_m_eff"])
            m0_err = _first(by_dt[1], ["m_eff_err", "meff_err", "a_m_eff_err"])
        elif mass_mode == "2to3" and 2 in by_dt:
            m0 = _first(by_dt[2], ["m_eff", "meff", "a_m_eff"])
            m0_err = _first(by_dt[2], ["m_eff_err", "meff_err", "a_m_eff_err"])
        elif mass_mode == "f156_1to3" and 1 in by_dt and 3 in by_dt:
            c1 = float(_first(by_dt[1], ["c_proj", "C_proj", "correlator"]))
            e1 = float(_first(by_dt[1], ["c_proj_err", "C_proj_err", "correlator_err"]) or 0.0)
            c3 = float(_first(by_dt[3], ["c_proj", "C_proj", "correlator"]))
            e3 = float(_first(by_dt[3], ["c_proj_err", "C_proj_err", "correlator_err"]) or 0.0)
            m0 = 0.5 * math.log(c1 / c3)
            m0_err = 0.5 * math.hypot(e1 / c1, e3 / c3)

    if m0 is None:
        raise KeyError(f"Could not extract mass_mode={mass_mode!r} from {path}")

    return {
        "t0": float(t0),
        "t0_err": float(t0_err or 0.0),
        "m0": float(m0),
        "m0_err": float(m0_err or 0.0),
        "L": int(_first(raw, ["L", "lattice_L"]) or 0),
        "beta": float(_first(raw, ["beta"]) or 0.0),
        "sha256": sha256_file(path),
    }


def read_topo_json(path: Path, t0_fallback: float | None = None) -> dict[str, Any]:
    raw = json.loads(path.read_text(encoding="utf-8"))
    node = _first(raw, ["Q_at_2t0_log", "Q_at_2t0", "t_2t0", "at_2t0", "summary"]) or raw

    chi_ren, chi_ren_err = _val_err(
        _first(node, ["chi_top_ren", "chi_ren"]),
        _first(node, ["chi_top_ren_err", "chi_ren_err"]),
    )
    if chi_ren is None:
        t0sq_chi, t0sq_chi_err = _val_err(
            _first(node, ["t0sq_chi_ren", "t02_chi_ren", "chi_ren_t0sq"]),
            _first(node, ["t0sq_chi_ren_err", "t02_chi_ren_err", "chi_ren_t0sq_err"]),
        )
        t0_in, _ = _val_err(_first(raw, ["t0_015", "t0", "t0_ref"]))
        t0_use = t0_in if t0_in is not None else t0_fallback
        if t0sq_chi is not None and t0_use is not None:
            chi_ren = t0sq_chi / (t0_use ** 2)
            chi_ren_err = (t0sq_chi_err or 0.0) / (t0_use ** 2)

    if chi_ren is None:
        raise KeyError(f"Could not find chi_top_ren or t0sq_chi_ren in {path}")

    zq_node = _first(node, ["Z_Q", "z_q", "ZQ"])
    if isinstance(zq_node, dict) and "Z_Q" in zq_node:
        zq = float(zq_node["Z_Q"])
        zq_err = float(zq_node.get("err", 0.0))
    else:
        zq, zq_err = _val_err(zq_node, _first(node, ["Z_Q_err", "z_q_err", "ZQ_err"]))

    tau_node = _first(node, ["tau_int", "tau_int_Q", "tau"])
    if isinstance(tau_node, dict) and "tau_int" in tau_node:
        tau = float(tau_node["tau_int"])
        tau_err = float(tau_node.get("tau_int_err", tau_node.get("err", 0.0)))
    else:
        tau, tau_err = _val_err(tau_node, _first(node, ["tau_int_err", "tau_int_Q_err", "tau_err"]))

    q_mean, q_err = _val_err(
        _first(node, ["Q_mean", "mean_Q", "Q_avg"]),
        _first(node, ["Q_mean_err", "Q_err", "mean_Q_err"]),
    )

    return {
        "chi_ren": float(chi_ren),
        "chi_ren_err": float(chi_ren_err or 0.0),
        "Z_Q": zq,
        "Z_Q_err": zq_err,
        "tau_int": tau,
        "tau_int_err": tau_err,
        "Q_mean": q_mean,
        "Q_mean_err": q_err,
        "sha256": sha256_file(path),
    }


def wls_poly_fit(x: np.ndarray, y: np.ndarray, yerr: np.ndarray, degree: int) -> dict[str, Any]:
    x = np.asarray(x, dtype=float)
    y = np.asarray(y, dtype=float)
    e = np.asarray(yerr, dtype=float)
    if np.any(e <= 0):
        raise ValueError("All uncertainties must be strictly positive for WLS fit.")
    w = 1.0 / (e ** 2)
    X = np.vstack([x ** p for p in range(degree + 1)]).T
    XtWX = X.T @ (w[:, None] * X)
    cov = np.linalg.inv(XtWX)
    params = cov @ (X.T @ (w * y))
    errs = np.sqrt(np.diag(cov))
    resid = y - X @ params
    chi2 = float(np.sum(w * (resid ** 2)))
    dof = int(len(x) - (degree + 1))
    return {
        "c0": float(params[0]),
        "c0_err": float(errs[0]),
        "params": [float(v) for v in params],
        "errs": [float(v) for v in errs],
        "cov": cov.tolist(),
        "chi2": chi2,
        "dof": dof,
        "chi2_dof": (chi2 / dof) if dof > 0 else 0.0,
    }


def default_locked_anchors(mass_mode: str = "1to2") -> dict[float, CouplingPoint]:
    m146_map = {
        "1to2": (0.7643, 0.0327, "6d29c1b suite-jk 1->2"),
        "2to3": (0.7617, 0.0726, "6d29c1b suite-jk 2->3"),
        "f156_1to3": (0.7630, 0.0462, "6d29c1b F156 1->3"),
    }
    m150_map = {
        "1to2": (0.5902, 0.0284, "8413f93 suite-jk 1->2"),
        "2to3": (0.5850, 0.0446, "8413f93 suite-jk 2->3"),
        "f156_1to3": (0.5876, 0.0407, "8413f93 F156 1->3"),
    }
    m146, e146, s146 = m146_map[mass_mode]
    m150, e150, s150 = m150_map[mass_mode]

    chi138 = 1.780e-4 / (0.6940 ** 2)
    chi142 = 2.935e-4 / (1.3647 ** 2)
    chi146 = 5.194e-4 / (2.6580 ** 2)
    chi146_err = 0.38e-4 / (2.6580 ** 2)

    return {
        1.38: CouplingPoint(
            beta=1.38, L=16,
            t0=0.6940, t0_err=0.0080,
            chi_ren=chi138, chi_ren_err=0.10 * chi138,
            m0=3.1938 / math.sqrt(8.0 * 0.6940), m0_err=0.1200,
            m0_source="locked anchor (beta=1.38)",
            topo_source="locked anchor (t0^2*chi_ren=1.780e-4)",
        ),
        1.42: CouplingPoint(
            beta=1.42, L=16,
            t0=1.3647, t0_err=0.0150,
            chi_ren=chi142, chi_ren_err=0.10 * chi142,
            m0=1.0465, m0_err=0.0879,
            m0_source="d4_fixed_L16_b1.42 1->2",
            topo_source="locked anchor (t0^2*chi_ren=2.935e-4)",
        ),
        1.46: CouplingPoint(
            beta=1.46, L=20,
            t0=2.6225, t0_err=0.0438,
            chi_ren=chi146, chi_ren_err=chi146_err,
            m0=m146, m0_err=e146,
            m0_source=s146,
            topo_source="9207672 L=20 b=1.46 s4x50",
            Z_Q=0.8729, Z_Q_err=0.0058,
            tau_int=0.53, tau_int_err=0.14,
            Q_mean=0.28, Q_mean_err=0.21,
        ),
        1.50: CouplingPoint(
            beta=1.50, L=24,
            t0=4.7036, t0_err=0.0754,
            chi_ren=float("nan"), chi_ren_err=float("nan"),
            m0=m150, m0_err=e150,
            m0_source=s150,
            topo_source="MISSING (pass --topo-150)",
        ),
    }


def run_extrapolation_suite(pts: list[CouplingPoint]) -> dict[str, Any]:
    windows = [
        ("4-pt (1.38..1.50)", pts),
        ("3-pt (1.42..1.50)", pts[1:]),
        ("2-pt (1.46, 1.50)", pts[2:]),
    ]
    results: dict[str, Any] = {}

    chi_fits: dict[str, Any] = {}
    for wname, sub in windows:
        chi_fits[wname] = {
            "O(a^2/t0)": wls_poly_fit(
                [p.a2_over_t0 for p in sub],
                [p.s8_chi14 for p in sub],
                [p.s8_chi14_err for p in sub],
                degree=1,
            ),
            "O(a^4/t0^2)": wls_poly_fit(
                [p.a4_over_t0sq for p in sub],
                [p.s8_chi14 for p in sub],
                [p.s8_chi14_err for p in sub],
                degree=1,
            ),
        }
    chi_fits["4-pt (1.38..1.50)"]["O(a^2+a^4)"] = wls_poly_fit(
        [p.a2_over_t0 for p in pts],
        [p.s8_chi14 for p in pts],
        [p.s8_chi14_err for p in pts],
        degree=2,
    )
    results["sqrt8t0_chi14"] = chi_fits

    m_fits: dict[str, Any] = {}
    for wname, sub in windows:
        m_fits[wname] = {
            "const": wls_poly_fit(
                [p.a2_over_t0 for p in sub],
                [p.s8_m0 for p in sub],
                [p.s8_m0_err for p in sub],
                degree=0,
            ),
            "O(a^2/t0)": wls_poly_fit(
                [p.a2_over_t0 for p in sub],
                [p.s8_m0 for p in sub],
                [p.s8_m0_err for p in sub],
                degree=1,
            ),
            "O(a^4/t0^2)": wls_poly_fit(
                [p.a4_over_t0sq for p in sub],
                [p.s8_m0 for p in sub],
                [p.s8_m0_err for p in sub],
                degree=1,
            ),
        }
    results["sqrt8t0_m0"] = m_fits

    r_fits: dict[str, Any] = {}
    r_sep: dict[str, Any] = {}
    for wname, sub in windows:
        r_fits[wname] = {}
        r_sep[wname] = {}
        for mname, x_attr in [("O(a^2/t0)", "a2_over_t0"), ("O(a^4/t0^2)", "a4_over_t0sq")]:
            f = wls_poly_fit(
                [getattr(p, x_attr) for p in sub],
                [p.R for p in sub],
                [p.R_err for p in sub],
                degree=1,
            )
            f["pull_vs_01291"] = (f["c0"] - SU2_CONT_RATIO) / f["c0_err"]
            f["rel_offset_pct"] = 100.0 * (f["c0"] - SU2_CONT_RATIO) / SU2_CONT_RATIO
            r_fits[wname][mname] = f

            fc = chi_fits[wname][mname]
            fm = m_fits[wname][mname]
            val = fc["c0"] / fm["c0"]
            err = val * math.hypot(fc["c0_err"] / fc["c0"], fm["c0_err"] / fm["c0"])
            r_sep[wname][mname] = {
                "c0": val,
                "c0_err": err,
                "pull_vs_01291": (val - SU2_CONT_RATIO) / err,
                "rel_offset_pct": 100.0 * (val - SU2_CONT_RATIO) / SU2_CONT_RATIO,
            }

    f_quad = wls_poly_fit(
        [p.a2_over_t0 for p in pts],
        [p.R for p in pts],
        [p.R_err for p in pts],
        degree=2,
    )
    f_quad["pull_vs_01291"] = (f_quad["c0"] - SU2_CONT_RATIO) / f_quad["c0_err"]
    f_quad["rel_offset_pct"] = 100.0 * (f_quad["c0"] - SU2_CONT_RATIO) / SU2_CONT_RATIO
    r_fits["4-pt (1.38..1.50)"]["O(a^2+a^4)"] = f_quad

    results["R_direct"] = r_fits
    results["R_separate_cross_check"] = r_sep
    return results


def print_report(pts: list[CouplingPoint], res: dict[str, Any]) -> None:
    print("\n=== 1. FOUR-COUPLING D4 SU(2) INPUT TABLE ===")
    print(
        f"{'beta':>5} {'L':>3} {'L/s8t0':>7} {'a^2/t0':>7} "
        f"{'s8t0*chi^(1/4)':>17} {'s8t0*m_0++':>16} {'R = chi^(1/4)/m':>17} {'vs 0.1291':>9}"
    )
    print("-" * 92)
    for p in pts:
        pull = (p.R - SU2_CONT_RATIO) / p.R_err
        print(
            f"{p.beta:5.2f} {p.L:3d} {p.box_L_over_sqrt8t0:7.2f} {p.a2_over_t0:7.4f} "
            f"{p.s8_chi14:7.4f}+/-{p.s8_chi14_err:<7.4f} "
            f"{p.s8_m0:6.3f}+/-{p.s8_m0_err:<6.3f} "
            f"{p.R:7.4f}+/-{p.R_err:<7.4f} {pull:+7.2f}s"
        )

    p150 = pts[-1]
    print("\n=== 2. BETA = 1.50 TOPOLOGY DIAGNOSTIC AUDIT ===")
    print(f"  Source  : {p150.topo_source}")
    print(f"  Z_Q     : {p150.Z_Q:.4f} +/- {p150.Z_Q_err:.4f}" if p150.Z_Q is not None else "  Z_Q     : N/A")
    if p150.tau_int is not None:
        flag = "WARNING: > 1.5" if p150.tau_int > 1.5 else "OK (decorrelated)"
        print(f"  tau_int : {p150.tau_int:.2f} +/- {p150.tau_int_err:.2f}  [{flag}]")
    if p150.Q_mean is not None:
        q_pull = abs(p150.Q_mean) / p150.Q_mean_err if (p150.Q_mean_err and p150.Q_mean_err > 0) else 0.0
        print(f"  <Q>     : {p150.Q_mean:+.3f} +/- {p150.Q_mean_err:.3f}  (|<Q>|/err = {q_pull:.2f} sig)")

    print("\n=== 3. CONTINUUM EXTRAPOLATION: sqrt(8*t0) * chi_ren^(1/4) (a -> 0) ===")
    for wname, models in res["sqrt8t0_chi14"].items():
        for mname, f in models.items():
            print(
                f"  {wname:<18} {mname:<12} -> {f['c0']:.4f} +/- {f['c0_err']:.4f} "
                f"(chi2/dof = {f['chi2_dof']:.2f}, dof = {f['dof']})"
            )

    print("\n=== 4. CONTINUUM EXTRAPOLATION: sqrt(8*t0) * m_0++ (a -> 0) ===")
    for wname, models in res["sqrt8t0_m0"].items():
        for mname, f in models.items():
            print(
                f"  {wname:<18} {mname:<12} -> {f['c0']:.3f} +/- {f['c0_err']:.3f} "
                f"(chi2/dof = {f['chi2_dof']:.2f}, dof = {f['dof']})"
            )

    print(f"\n=== 5. CONTINUUM EXTRAPOLATION: R = chi_ren^(1/4) / m_0++ vs. SU(2) {SU2_CONT_RATIO} ===")
    for wname, models in res["R_direct"].items():
        for mname, f in models.items():
            sep = res["R_separate_cross_check"].get(wname, {}).get(mname)
            sep_str = f" | R_sep = {sep['c0']:.4f}+/-{sep['c0_err']:.4f}" if sep else ""
            print(
                f"  {wname:<18} {mname:<12} -> {f['c0']:.4f} +/- {f['c0_err']:.4f} "
                f"({f['pull_vs_01291']:+.2f}s, {f['rel_offset_pct']:+.1f}%, "
                f"chi2/dof={f['chi2_dof']:.2f}){sep_str}"
            )


def eval_fit_band(
    fit: dict[str, Any],
    x_grid: np.ndarray,
    power: int = 1,
) -> tuple[np.ndarray, np.ndarray]:
    u = x_grid ** power
    p = np.asarray(fit["params"], dtype=float)
    cov = np.asarray(fit["cov"], dtype=float)
    X = np.vstack([u ** k for k in range(len(p))]).T
    y_hat = X @ p
    var = np.einsum("ni,ij,nj->n", X, cov, X)
    return y_hat, np.sqrt(np.maximum(var, 0.0))


def plot_continuum_3panel(
    pts: list[CouplingPoint],
    res: dict[str, Any],
    out_path: Path,
    window: str = "4-pt (1.38..1.50)",
    theme: str = "light",
    demo_mode: bool = False,
) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    if theme == "dark":
        pal = {
            "fig_bg": "#0e1117", "ax_bg": "#151a23", "fg": "#e6edf3", "grid": "#2a3342",
            "c_a2": "#58a6ff", "c_a4": "#f2a65a", "c_data": "#f0f6fc",
            "c_excl": "#8b949e", "c_ref": "#3fb950",
        }
    else:
        pal = {
            "fig_bg": "#ffffff", "ax_bg": "#ffffff", "fg": "#111827", "grid": "#d1d5db",
            "c_a2": "#1d4ed8", "c_a4": "#c2410c", "c_data": "#111827",
            "c_excl": "#6b7280", "c_ref": "#15803d",
        }

    x_all = np.array([p.a2_over_t0 for p in pts], dtype=float)
    fit_start = 1 if window.startswith("3-pt") else 0
    x_fit_max = float(x_all[fit_start]) * 1.06
    x_grid = np.linspace(0.0, x_fit_max, 240)
    x_plot_max = float(np.max(x_all)) * 1.08

    fig, axes = plt.subplots(3, 1, figsize=(7.6, 9.8), sharex=True, gridspec_kw={"hspace": 0.10})
    fig.patch.set_facecolor(pal["fig_bg"])

    panels = [
        (axes[0], "sqrt8t0_chi14", np.array([p.s8_chi14 for p in pts]), np.array([p.s8_chi14_err for p in pts]),
         r"$\sqrt{8t_0}\,\chi_{\mathrm{ren}}^{1/4}$", False),
        (axes[1], "sqrt8t0_m0", np.array([p.s8_m0 for p in pts]), np.array([p.s8_m0_err for p in pts]),
         r"$\sqrt{8t_0}\,m_{0^{++}}$", False),
        (axes[2], "R_direct", np.array([p.R for p in pts]), np.array([p.R_err for p in pts]),
         r"$R = \chi_{\mathrm{ren}}^{1/4} / m_{0^{++}}$", True),
    ]

    for idx, (ax, key, y_all, e_all, ylabel, show_su2_band) in enumerate(panels):
        ax.set_facecolor(pal["ax_bg"])
        ax.tick_params(colors=pal["fg"], labelsize=9.5)
        for spine in ax.spines.values():
            spine.set_color(pal["grid"])
        ax.grid(True, linestyle=":", linewidth=0.7, color=pal["grid"], alpha=0.8)
        ax.axvline(0.0, color=pal["grid"], linewidth=1.0, linestyle="-", zorder=1)

        if show_su2_band:
            ax.axhspan(SU2_CONT_RATIO - SU2_CONT_RATIO_ERR, SU2_CONT_RATIO + SU2_CONT_RATIO_ERR,
                       color=pal["c_ref"], alpha=0.16, zorder=1)
            ax.axhline(SU2_CONT_RATIO, color=pal["c_ref"], linestyle="-.", linewidth=1.3,
                       label=rf"Continuum $SU(2)$: ${SU2_CONT_RATIO:.4f} \pm {SU2_CONT_RATIO_ERR:.4f}$", zorder=2)

        f_a2 = res[key][window]["O(a^2/t0)"]
        f_a4 = res[key][window]["O(a^4/t0^2)"]
        y2, s2 = eval_fit_band(f_a2, x_grid, power=1)
        y4, s4 = eval_fit_band(f_a4, x_grid, power=2)

        ax.plot(x_grid, y2, color=pal["c_a2"], linewidth=1.8, zorder=3,
                label=rf"$O(a^2/t_0)$: ${f_a2['c0']:.4f} \pm {f_a2['c0_err']:.4f}$ ($\chi^2$/dof={f_a2['chi2_dof']:.2f})")
        ax.fill_between(x_grid, y2 - s2, y2 + s2, color=pal["c_a2"], alpha=0.16, zorder=2)
        ax.plot(x_grid, y4, color=pal["c_a4"], linestyle="--", linewidth=1.8, zorder=3,
                label=rf"$O(a^4/t_0^2)$: ${f_a4['c0']:.4f} \pm {f_a4['c0_err']:.4f}$ ($\chi^2$/dof={f_a4['chi2_dof']:.2f})")
        ax.fill_between(x_grid, y4 - s4, y4 + s4, color=pal["c_a4"], alpha=0.13, zorder=2)

        ax.errorbar([-0.018], [f_a2["c0"]], yerr=[f_a2["c0_err"]],
                    fmt="D", markersize=5.2, color=pal["c_a2"], capsize=3.0, linewidth=1.3, zorder=5)
        ax.errorbar([+0.018], [f_a4["c0"]], yerr=[f_a4["c0_err"]],
                    fmt="s", markersize=5.0, color=pal["c_a4"], capsize=3.0, linewidth=1.3, zorder=5)

        if fit_start > 0:
            ax.errorbar(x_all[:fit_start], y_all[:fit_start], yerr=e_all[:fit_start],
                        fmt="o", markersize=5.8, color=pal["c_excl"], markerfacecolor=pal["ax_bg"],
                        markeredgewidth=1.4, capsize=3.0, linewidth=1.2, zorder=4,
                        label=f"Excluded from {window.split()[0]} fit" if idx == 0 else None)
        ax.errorbar(x_all[fit_start:], y_all[fit_start:], yerr=e_all[fit_start:],
                    fmt="o", markersize=6.0, color=pal["c_data"], capsize=3.2, linewidth=1.3, zorder=5,
                    label=r"4D $D_4$ $SU(2)$ lattice data" if idx == 0 else None)

        if idx == 0:
            y_span = float(np.max(y_all) - np.min(y_all)) or 0.1
            for p, xv, yv, ev in zip(pts, x_all, y_all, e_all):
                ax.text(xv, yv + ev + 0.055 * y_span, rf"$\beta={p.beta:.2f}$" + f"\n(L={p.L})",
                        ha="center", va="bottom", fontsize=7.8, color=pal["fg"], alpha=0.85)
            ax.set_ylim(top=float(np.max(y_all + e_all)) + 0.34 * y_span)

        ax.set_ylabel(ylabel, fontsize=11, color=pal["fg"])
        leg = ax.legend(loc="best", fontsize=8.3, frameon=True,
                        facecolor=pal["ax_bg"], edgecolor=pal["grid"], labelcolor=pal["fg"])
        leg.get_frame().set_alpha(0.90)

    axes[-1].set_xlim(-0.07, x_plot_max)
    axes[-1].set_xlabel(r"Lattice spacing parameter $a^2 / t_0(c=0.15)$", fontsize=11, color=pal["fg"])
    title = f"4D $D_4$ $SU(2)$ Continuum Extrapolation — Fit Window: {window}"
    if demo_mode:
        title += "  [SYNTHETIC DEMO FORECAST — NOT REAL β=1.50 DATA]"
    fig.suptitle(title, fontsize=11.5, fontweight="bold", color=pal["fg"], y=0.985)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(out_path, dpi=220, bbox_inches="tight", facecolor=fig.get_facecolor())
    plt.close(fig)
    print(f"Saved 3-panel continuum plot to {out_path}")


def main() -> None:
    ap = argparse.ArgumentParser(description="4-coupling D4 SU(2) continuum extrapolation (beta = 1.38..1.50).")
    ap.add_argument("--topo-150", type=Path, default=None)
    ap.add_argument("--gevp-150", type=Path, default=None)
    ap.add_argument("--topo-146", type=Path, default=None)
    ap.add_argument("--gevp-146", type=Path, default=None)
    ap.add_argument("--topo-142", type=Path, default=None)
    ap.add_argument("--gevp-142", type=Path, default=None)
    ap.add_argument("--topo-138", type=Path, default=None)
    ap.add_argument("--gevp-138", type=Path, default=None)
    ap.add_argument("--mass-mode", choices=["1to2", "2to3", "f156_1to3"], default="1to2")
    ap.add_argument("--out", type=Path, default=None)
    ap.add_argument("--demo-forecast", action="store_true")
    ap.add_argument("--plot-out", type=Path, default=None)
    ap.add_argument("--plot-window", choices=["3-pt (1.42..1.50)", "4-pt (1.38..1.50)"], default="4-pt (1.38..1.50)")
    ap.add_argument("--plot-theme", choices=["light", "dark"], default="light")
    args = ap.parse_args()

    anchors = default_locked_anchors(mass_mode=args.mass_mode)
    provenance: dict[str, str] = {}
    gevp_overrides = {1.38: args.gevp_138, 1.42: args.gevp_142, 1.46: args.gevp_146, 1.50: args.gevp_150}
    topo_overrides = {1.38: args.topo_138, 1.42: args.topo_142, 1.46: args.topo_146, 1.50: args.topo_150}

    for beta, gpath in gevp_overrides.items():
        if gpath is not None:
            g = read_gevp_json(gpath, mass_mode=args.mass_mode if beta >= 1.46 else "1to2")
            pt = anchors[beta]
            pt.t0, pt.t0_err = g["t0"], g["t0_err"]
            pt.m0, pt.m0_err = g["m0"], g["m0_err"]
            pt.m0_source = f"{gpath.name} ({args.mass_mode})"
            provenance[f"gevp_{beta:.2f}"] = f"{gpath.name}:{g['sha256']}"

    for beta, tpath in topo_overrides.items():
        if tpath is not None:
            pt = anchors[beta]
            t = read_topo_json(tpath, t0_fallback=pt.t0)
            pt.chi_ren, pt.chi_ren_err = t["chi_ren"], t["chi_ren_err"]
            pt.Z_Q, pt.Z_Q_err = t["Z_Q"], t["Z_Q_err"]
            pt.tau_int, pt.tau_int_err = t["tau_int"], t["tau_int_err"]
            pt.Q_mean, pt.Q_mean_err = t["Q_mean"], t["Q_mean_err"]
            pt.topo_source = tpath.name
            provenance[f"topo_{beta:.2f}"] = f"{tpath.name}:{t['sha256']}"

    if math.isnan(anchors[1.50].chi_ren):
        if args.demo_forecast:
            s8_150 = anchors[1.50].sqrt8t0
            chi14_demo = 0.445 / s8_150
            chi_demo = chi14_demo ** 4
            anchors[1.50].chi_ren = chi_demo
            anchors[1.50].chi_ren_err = 0.09 * chi_demo
            anchors[1.50].Z_Q, anchors[1.50].Z_Q_err = 0.9000, 0.0060
            anchors[1.50].tau_int, anchors[1.50].tau_int_err = 0.85, 0.20
            anchors[1.50].Q_mean, anchors[1.50].Q_mean_err = 0.05, 0.22
            anchors[1.50].topo_source = "SYNTHETIC --demo-forecast (NOT REAL DATA)"
            print("[DEMO MODE] Using synthetic beta=1.50 forecast. Pass --topo-150 for real data.")
        else:
            ap.error("Zero-trust guard: beta=1.50 topology is not loaded. Pass --topo-150 <json>.")

    pts = [anchors[1.38], anchors[1.42], anchors[1.46], anchors[1.50]]
    res = run_extrapolation_suite(pts)
    print_report(pts, res)

    if args.out is not None:
        payload = {
            "demo_mode": bool(args.demo_forecast and args.topo_150 is None),
            "mass_mode": args.mass_mode,
            "su2_continuum_target": SU2_CONT_RATIO,
            "input_provenance_sha256": provenance,
            "points": [
                {
                    **asdict(p),
                    "a2_over_t0": p.a2_over_t0,
                    "a4_over_t0sq": p.a4_over_t0sq,
                    "sqrt8t0": p.sqrt8t0,
                    "box_L_over_sqrt8t0": p.box_L_over_sqrt8t0,
                    "s8_chi14": p.s8_chi14,
                    "s8_chi14_err": p.s8_chi14_err,
                    "s8_m0": p.s8_m0,
                    "s8_m0_err": p.s8_m0_err,
                    "R": p.R,
                    "R_err": p.R_err,
                }
                for p in pts
            ],
            "extrapolations": res,
            "epistemic_lock": {
                "tier_2_ym_mass_gap_open": True,
                "hypothesis_4_1_open": True,
            },
        }
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(payload, indent=2), encoding="utf-8")
        print(f"\nSaved continuum extrapolation summary to {args.out}")

    if args.plot_out is not None:
        plot_continuum_3panel(
            pts=pts,
            res=res,
            out_path=args.plot_out,
            window=args.plot_window,
            theme=args.plot_theme,
            demo_mode=bool(args.demo_forecast and args.topo_150 is None),
        )


if __name__ == "__main__":
    main()
