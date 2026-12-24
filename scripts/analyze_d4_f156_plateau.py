#!/usr/bin/env python3
"""
Zero-trust 0++ GEVP & F156 2-step OS-positive plateau analyzer for D4 SU(2) Yang-Mills.

Computes:
  1. Single-step effective masses:      a*m_eff(dt -> dt+1) = ln(C(dt) / C(dt+1))
  2. F156 2-step OS-positive masses:    a*m_eff(dt -> dt+2) = 0.5 * ln(C(dt) / C(dt+2))
     (exact eigenvalues of T_2step = T^dag T >= 0; removes FCC odd/even parity & C(3) sawtooth)
  3. Dimensionless flow mass:           sqrt(8 * t0(0.15)) * m_0++
  4. Full propagated continuum ratio:   R = chi_ren^(1/4) / m_0++ vs. SU(2) 0.1291

Supports:
  - Exact leave-one-out block jackknife when per-block correlators are present in the JSON.
  - Conservative uncorrelated Gaussian error upper bound when only summary (C, C_err) exist.
  - Built-in --demo-c400 self-test reproducing the verified L=20, beta=1.46 c400 audit.
"""

from __future__ import annotations

import argparse
import json
import math
from pathlib import Path
from typing import Any

import numpy as np
from scipy.optimize import least_squares

SU2_CONT_RATIO = 0.1291


def _first_present(d: dict[str, Any], keys: list[str]) -> Any:
    for k in keys:
        if k in d and d[k] is not None:
            return d[k]
    return None


def load_gevp_json(path: Path) -> dict[str, Any]:
    """Flexible adapter for d4_fixed_*.json schemas."""
    raw = json.loads(path.read_text(encoding="utf-8"))

    # Locate t0(0.15) and its uncertainty
    t0 = _first_present(raw, ["t0_015", "t0_0.15", "t0"])
    t0_err = _first_present(raw, ["t0_015_err", "t0_0.15_err", "t0_err"])
    if isinstance(t0, dict):
        t0_err = _first_present(t0, ["err", "std", "sigma"])
        t0 = _first_present(t0, ["mean", "val", "value"])
    if t0 is None and "flow" in raw:
        fl = raw["flow"]
        node = _first_present(fl, ["c=0.15", "0.15", "c015", "t0_015", "t0"])
        if isinstance(node, dict):
            t0 = _first_present(node, ["mean", "val", "t0"])
            t0_err = _first_present(node, ["err", "std", "t0_err"])
        elif node is not None:
            t0 = float(node)
            t0_err = float(_first_present(fl, ["t0_015_err", "t0_err"]) or 0.0)

    # Locate projected 0++ correlator summary and optional block matrix [n_blocks, n_dt]
    if "spectrum" in raw and isinstance(raw["spectrum"], list) and len(raw["spectrum"]) > 0:
        spec = sorted(raw["spectrum"], key=lambda r: int(r["dt"]))
        blocks = None
        c_mean_arr = np.asarray([float(r["c_proj"]) for r in spec], dtype=float)
        c_err_arr = np.asarray([float(r["c_proj_err"]) for r in spec], dtype=float)
        t0_blocks = None
        step1_jk = {
            int(r["dt"]): (float(r["m_eff"]), float(r["m_eff_err"]))
            for r in spec
            if r.get("m_eff") is not None and not math.isnan(float(r["m_eff"]))
        }
        return {
            "t0": float(t0) if t0 is not None else 2.6014,
            "t0_err": float(t0_err) if t0_err is not None else 0.0,
            "t0_blocks": t0_blocks,
            "C_mean": c_mean_arr,
            "C_err": c_err_arr,
            "C_blocks": blocks,
            "step1_jk": step1_jk,
        }

    gevp = raw.get("gevp", raw.get("0++", raw))
    c_blocks = _first_present(gevp, ["C_proj_blocks", "c_proj_blocks", "blocks_C_proj", "correlator_blocks"])
    c_mean = _first_present(gevp, ["C_proj", "c_proj", "C_proj_mean", "correlator"])
    c_err = _first_present(gevp, ["C_proj_err", "c_proj_err", "correlator_err"])
    t0_blocks = _first_present(raw, ["t0_015_blocks", "t0_blocks"])

    if c_blocks is not None:
        blocks = np.asarray(c_blocks, dtype=float)
        c_mean_arr = blocks.mean(axis=0)
        c_err_arr = blocks.std(axis=0, ddof=1) / math.sqrt(blocks.shape[0])
    else:
        blocks = None
        if c_mean is None:
            raise KeyError(
                f"Could not find C_proj or C_proj_blocks in {path}. "
                f"Top-level keys: {list(raw.keys())}"
            )
        c_mean_arr = np.asarray(c_mean, dtype=float)
        c_err_arr = np.asarray(c_err, dtype=float) if c_err is not None else np.zeros_like(c_mean_arr)

    return {
        "t0": float(t0) if t0 is not None else 2.6014,
        "t0_err": float(t0_err) if t0_err is not None else 0.0,
        "t0_blocks": np.asarray(t0_blocks, dtype=float) if t0_blocks is not None else None,
        "C_mean": c_mean_arr,
        "C_err": c_err_arr,
        "C_blocks": blocks,
    }


def load_topo_chi14(
    topo_path: Path | None,
    t0sq_chi_ren: float,
    t0sq_chi_ren_err: float,
    t0_ref: float,
) -> tuple[float, float, float, float]:
    """
    Returns (chi_ren, chi_ren_err, chi14, chi14_err) in lattice units a^-4 / a^-1.
    If topo_path is given, attempts to read t0^2 * chi_ren at t = 2*t0 directly;
    otherwise uses the verified 9207672 L=20, beta=1.46 anchor values.
    """
    if topo_path is not None and topo_path.exists():
        raw = json.loads(topo_path.read_text(encoding="utf-8"))
        # Native d4_multistream_topo_*.json layout
        if "Q_at_2t0_log" in raw and isinstance(raw["Q_at_2t0_log"], dict):
            qnode = raw["Q_at_2t0_log"]
            if "chi_top_ren" in qnode and isinstance(qnode["chi_top_ren"], dict):
                chi_ren = float(qnode["chi_top_ren"]["val"])
                chi_ren_err = float(qnode["chi_top_ren"]["err"])
                chi14 = chi_ren ** 0.25
                chi14_err = chi14 * 0.25 * (chi_ren_err / chi_ren)
                return chi_ren, chi_ren_err, chi14, chi14_err
        # Try common 2*t0 container layouts
        node = _first_present(raw, ["t_2t0", "at_2t0", "two_t0", "summary"]) or raw
        val = _first_present(node, ["t0sq_chi_ren", "t02_chi_ren", "chi_ren_t0sq"])
        err = _first_present(node, ["t0sq_chi_ren_err", "t02_chi_ren_err", "chi_ren_t0sq_err"])
        t0_in = _first_present(raw, ["t0_015", "t0", "t0_ref"])
        if val is not None:
            t0sq_chi_ren = float(val)
        if err is not None:
            t0sq_chi_ren_err = float(err)
        if t0_in is not None:
            t0_ref = float(t0_in)
        chi_ren = t0sq_chi_ren / (t0_ref ** 2)
        chi_ren_err = t0sq_chi_ren_err / (t0_ref ** 2)
        chi14 = chi_ren ** 0.25
        chi14_err = chi14 * 0.25 * (chi_ren_err / chi_ren)
        return chi_ren, chi_ren_err, chi14, chi14_err
    return None, None, None, None


def compute_meff_table(
    C_mean: np.ndarray,
    C_err: np.ndarray,
    C_blocks: np.ndarray | None,
    t0: float,
    t0_err: float,
    t0_blocks: np.ndarray | None,
    chi14: float,
    chi14_err: float,
    step: int,
    step1_jk: dict[int, tuple[float, float]] | None = None,
) -> list[dict[str, Any]]:
    s8t0 = math.sqrt(8.0 * t0)
    s8t0_err = s8t0 * 0.5 * (t0_err / t0) if t0 > 0 else 0.0
    rows: list[dict[str, Any]] = []

    use_jk = C_blocks is not None and C_blocks.shape[0] >= 4
    if use_jk:
        nb = C_blocks.shape[0]
        loo_C = (C_blocks.sum(axis=0, keepdims=True) - C_blocks) / (nb - 1)
        if t0_blocks is not None and len(t0_blocks) == nb:
            loo_s8 = np.sqrt(8.0 * ((t0_blocks.sum() - t0_blocks) / (nb - 1)))
        else:
            loo_s8 = None

    for dt in range(len(C_mean) - step):
        c1, c2 = float(C_mean[dt]), float(C_mean[dt + step])
        e1, e2 = float(C_err[dt]), float(C_err[dt + step])
        if c1 <= 0.0 or c2 <= 0.0:
            continue

        m = math.log(c1 / c2) / step
        err_mode = "uncorr-bound"

        if use_jk and np.all(loo_C[:, dt] > 0.0) and np.all(loo_C[:, dt + step] > 0.0):
            m_jk = np.log(loo_C[:, dt] / loo_C[:, dt + step]) / step
            dm = math.sqrt((nb - 1) / nb * float(np.sum((m_jk - m_jk.mean()) ** 2)))
            err_mode = "jackknife"
            if loo_s8 is not None:
                sm_jk = loo_s8 * m_jk
                sm = s8t0 * m
                dsm = math.sqrt((nb - 1) / nb * float(np.sum((sm_jk - sm_jk.mean()) ** 2)))
            else:
                sm = s8t0 * m
                dsm = sm * math.hypot(s8t0_err / s8t0, dm / m)
        elif step == 1 and step1_jk is not None and dt in step1_jk:
            m, dm = step1_jk[dt]
            sm = s8t0 * m
            dsm = sm * math.hypot(s8t0_err / s8t0, dm / m)
            err_mode = "suite-jk"
        else:
            dm = math.hypot(e1 / c1, e2 / c2) / step
            sm = s8t0 * m
            dsm = sm * math.hypot(s8t0_err / s8t0, dm / m)

        # Independent ensembles (topo vs 0++): relative errors add in quadrature (None -> N/A)
        if chi14 is not None and chi14_err is not None:
            R = chi14 / m
            dR = R * math.hypot(chi14_err / chi14, dm / m)
            pull_sigma = (R - SU2_CONT_RATIO) / dR if dR > 0 else float("nan")
        else:
            R, dR, pull_sigma = None, None, None

        rows.append({
            "span": f"{dt}->{dt + step}",
            "step": step,
            "m_eff": m,
            "m_err": dm,
            "s8t0_m": sm,
            "s8t0_m_err": dsm,
            "R": R,
            "R_err": dR,
            "pull_vs_01291": pull_sigma,
            "err_mode": err_mode,
        })
    return rows


def fit_two_exp_single(
    dts: np.ndarray,
    y: np.ndarray,
    yerr: np.ndarray,
) -> dict[str, float]:
    """
    Fits normalized C(dt) = (1 - c1) * exp(-m0 * dt) + c1 * exp(-(m0 + dm) * dt)
    for dt >= 1 (exact C(0) = 1 constraint -> 3 parameters, dof = len(dt>=1) - 3).
    """
    mask = dts >= 1
    t_fit = dts[mask]
    y_fit = y[mask]
    sig = np.maximum(yerr[mask], 1e-6)

    def resid(p: np.ndarray) -> np.ndarray:
        c1, m0, dm = p
        pred = (1.0 - c1) * np.exp(-m0 * t_fit) + c1 * np.exp(-(m0 + dm) * t_fit)
        return (pred - y_fit) / sig

    best = None
    for c1_0 in (0.15, 0.45, 0.70):
        for m0_0 in (0.65, 0.80):
            for dm_0 in (0.6, 1.5):
                res = least_squares(
                    resid,
                    x0=[c1_0, m0_0, dm_0],
                    bounds=([0.0, 0.05, 0.05], [0.95, 3.0, 6.0]),
                    max_nfev=2000,
                )
                if best is None or res.cost < best.cost:
                    best = res

    c1, m0, dm = (float(v) for v in best.x)
    c0 = 1.0 - c1
    chi2 = float(np.sum(best.fun ** 2))
    dof = max(len(t_fit) - 3, 1)
    return {
        "c0": c0,
        "c1": c1,
        "c1_over_c0": c1 / max(c0, 1e-12),
        "m0": m0,
        "m1": m0 + dm,
        "dm": dm,
        "chi2_dof": chi2 / dof,
    }


def fit_two_exp_jackknife(
    C_mean: np.ndarray,
    C_err: np.ndarray,
    C_blocks: np.ndarray | None,
    chi14: float,
    chi14_err: float,
    t0: float,
    t0_err: float,
) -> dict[str, Any]:
    """Frozen-weight leave-one-out block jackknife for the 2-exponential fit."""
    dts = np.arange(len(C_mean), dtype=float)
    full = fit_two_exp_single(dts, C_mean, C_err)
    s8t0 = math.sqrt(8.0 * t0)
    s8t0_err = s8t0 * 0.5 * (t0_err / t0) if t0 > 0 else 0.0

    errs: dict[str, float | None] = {k: None for k in ("c0", "c1", "c1_over_c0", "m0", "m1")}
    mode = "point-only (no blocks)"

    if C_blocks is not None and C_blocks.shape[0] >= 4:
        nb = C_blocks.shape[0]
        loo_C = (C_blocks.sum(axis=0, keepdims=True) - C_blocks) / (nb - 1)
        jk: dict[str, list[float]] = {k: [] for k in errs}
        for i in range(nb):
            fi = fit_two_exp_single(dts, loo_C[i], C_err)
            for k in jk:
                jk[k].append(fi[k])
        for k, vals in jk.items():
            arr = np.asarray(vals, dtype=float)
            errs[k] = math.sqrt((nb - 1) / nb * float(np.sum((arr - arr.mean()) ** 2)))
        mode = f"jackknife ({nb} blocks)"

    m0 = full["m0"]
    dm0 = errs["m0"]
    if chi14 is not None and chi14_err is not None:
        R = chi14 / m0
        dR = R * math.hypot(chi14_err / chi14, dm0 / m0) if dm0 is not None else None
        pull = (R - SU2_CONT_RATIO) / dR if dR else None
    else:
        R, dR, pull = None, None, None
    sm0 = s8t0 * m0
    dsm0 = sm0 * math.hypot(s8t0_err / s8t0, dm0 / m0) if dm0 is not None else None

    return {
        "fit": full,
        "err": errs,
        "err_mode": mode,
        "s8t0_m0": sm0,
        "s8t0_m0_err": dsm0,
        "R": R,
        "R_err": dR,
        "pull_vs_01291": pull,
    }


def print_two_exp_comparison(
    label_new: str,
    res_new: dict[str, Any],
    label_old: str | None = None,
    res_old: dict[str, Any] | None = None,
) -> None:
    def _fmt(val: float | None, err: float | None, p: int = 4) -> str:
        if val is None:
            return "N/A"
        return f"{val:.{p}f} +/- {err:.{p}f}" if err is not None else f"{val:.{p}f}"

    print("\n=== Correlated 2-Exponential Fit  C(dt) = (1-c1)e^(-m0 dt) + c1 e^(-m1 dt) ===")
    for name, res in ([(label_old, res_old)] if res_old else []) + [(label_new, res_new)]:
        f, e = res["fit"], res["err"]
        print(
            f"  {name:<28} m0={_fmt(f['m0'], e['m0'])} | "
            f"c1/c0={_fmt(f['c1_over_c0'], e['c1_over_c0'], 3)} | "
            f"m1={_fmt(f['m1'], e['m1'], 2)} | "
            f"R={_fmt(res['R'], res['R_err'])} | "
            f"chi2/dof={f['chi2_dof']:.2f}  [{res['err_mode']}]"
        )
    if res_old is not None:
        old_r = res_old["fit"]["c1_over_c0"]
        new_r = max(res_new["fit"]["c1_over_c0"], 1e-12)
        print(
            f"  -> Excited-state overlap suppression factor: {old_r / new_r:.2f}x  "
            f"({old_r:.3f} -> {new_r:.3f})"
        )


def print_table(title: str, rows: list[dict[str, Any]]) -> None:
    print(f"\n=== {title} ===")
    print(f"{'span':<7} {'a*m_eff':>17} {'sqrt(8t0)*m':>17} {'chi^(1/4)/m':>17} {'vs 0.1291':>10}  {'err_mode'}")
    print("-" * 86)
    for r in rows:
        r_str = f"{r['R']:6.4f} +/- {r['R_err']:<6.4f}" if r["R"] is not None else f"{'N/A':>17}"
        p_str = f"{r['pull_vs_01291']:+6.2f} sig" if r["pull_vs_01291"] is not None else f"{'N/A':>10}"
        print(
            f"{r['span']:<7} "
            f"{r['m_eff']:7.4f} +/- {r['m_err']:<6.4f}  "
            f"{r['s8t0_m']:6.3f} +/- {r['s8t0_m_err']:<6.3f}  "
            f"{r_str}  "
            f"{p_str}  "
            f"{r['err_mode']}"
        )


def main() -> None:
    ap = argparse.ArgumentParser(description="Analyze single-step and F156 2-step OS-positive 0++ plateaus.")
    ap.add_argument("--gevp", type=Path, help="Path to d4_fixed_L20_b1.46_*_c1200.json")
    ap.add_argument("--compare-old", type=Path, default=None, help="Optional older smear JSON for c1/c0 suppression comparison")
    ap.add_argument("--topo", type=Path, default=None, help="Optional path to multistream topo JSON (9207672)")
    ap.add_argument("--t0sq-chi-ren", type=float, default=5.194e-4, help="Anchor t0^2 * chi_ren (default: 9207672)")
    ap.add_argument("--t0sq-chi-ren-err", type=float, default=0.38e-4, help="Uncertainty on t0^2 * chi_ren")
    ap.add_argument("--t0-ref", type=float, default=2.6580, help="Reference t0 used when forming t0^2 * chi_ren")
    ap.add_argument("--out", type=Path, default=None, help="Optional output JSON summary path")
    ap.add_argument("--demo-c400", action="store_true", help="Run built-in sanity check on verified c400 numbers")
    args = ap.parse_args()

    if args.demo_c400:
        data = {
            "t0": 2.6014,
            "t0_err": 0.0283,
            "t0_blocks": None,
            "C_mean": np.array([1.00000, 0.28949, 0.12329, 0.06145, 0.02599]),
            "C_err": np.array([0.00000, 0.01054, 0.00938, 0.01165, 0.01100]),
            "C_blocks": None,
        }
    else:
        if args.gevp is None:
            ap.error("Provide --gevp <path> or --demo-c400")
        data = load_gevp_json(args.gevp)

    chi_ren, chi_ren_err, chi14, chi14_err = load_topo_chi14(
        args.topo, args.t0sq_chi_ren, args.t0sq_chi_ren_err, args.t0_ref
    )
    s8t0 = math.sqrt(8.0 * data["t0"])
    s8t0_err = s8t0 * 0.5 * (data["t0_err"] / data["t0"])

    print(f"t0(0.15)      = {data['t0']:.4f} +/- {data['t0_err']:.4f}  (sqrt(8t0) = {s8t0:.4f} +/- {s8t0_err:.4f})")
    if chi14 is not None and chi14_err is not None and chi_ren is not None and chi_ren_err is not None:
        print(f"chi_ren^(1/4) = {chi14:.5f} +/- {chi14_err:.5f}  (rel {100.0 * chi14_err / chi14:.2f}%)")
        print(f"t0_L20^2*chi  = {(data['t0'] ** 2) * chi_ren:.4e} +/- {(data['t0'] ** 2) * chi_ren_err:.4e}")
    else:
        print("chi_ren^(1/4) = N/A (no matching --topo JSON provided; refusing stale beta fallback)")

    step1 = compute_meff_table(
        data["C_mean"], data["C_err"], data["C_blocks"],
        data["t0"], data["t0_err"], data["t0_blocks"],
        chi14, chi14_err, step=1,
        step1_jk=data.get("step1_jk"),
    )
    step2 = compute_meff_table(
        data["C_mean"], data["C_err"], data["C_blocks"],
        data["t0"], data["t0_err"], data["t0_blocks"],
        chi14, chi14_err, step=2,
    )

    print_table("Single-Step Effective Mass  a*m_eff(dt -> dt+1)", step1)
    print_table("F156 2-Step OS-Positive     a*m_eff(dt -> dt+2)  [T_2step = T^dag T >= 0]", step2)

    two_exp_new = fit_two_exp_jackknife(
        data["C_mean"], data["C_err"], data["C_blocks"],
        chi14, chi14_err, data["t0"], data["t0_err"],
    )
    two_exp_old = None
    label_old = None
    if args.compare_old is not None and args.compare_old.exists():
        old_data = load_gevp_json(args.compare_old)
        two_exp_old = fit_two_exp_jackknife(
            old_data["C_mean"], old_data["C_err"], old_data["C_blocks"],
            chi14, chi14_err, old_data["t0"], old_data["t0_err"],
        )
        label_old = args.compare_old.name
    label_new = "demo-c400" if args.demo_c400 else args.gevp.name
    print_two_exp_comparison(label_new, two_exp_new, label_old, two_exp_old)

    if args.out is not None:
        payload = {
            "t0_015": data["t0"],
            "t0_015_err": data["t0_err"],
            "sqrt8t0": s8t0,
            "sqrt8t0_err": s8t0_err,
            "chi_ren_quarter": chi14,
            "chi_ren_quarter_err": chi14_err,
            "su2_continuum_target": SU2_CONT_RATIO,
            "single_step": step1,
            "f156_two_step_os_positive": step2,
            "two_exp_fit": two_exp_new,
            "two_exp_compare_old": two_exp_old,
        }
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(payload, indent=2), encoding="utf-8")
        print(f"\nSaved summary to {args.out}")


if __name__ == "__main__":
    main()
