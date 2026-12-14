#!/usr/bin/env python3
"""
Phase-7 4-Panel Publication Figure:
4D SU(3) Yang-Mills Trace-Anomaly Bag Pressure vs. Cosmic Dark-Energy Expansion,
Earth Atmospheric Pressure, and PSR J0435+3233 Neutron-Star Core Pressure.

Reads:  reports/probe_601_phase7_qcd_trace_anomaly_bag_pressure_vs_cosmic_expansion.json
Writes: reports/probe_601_qcd_bag_pressure_vs_cosmic_expansion.png
        + artifact copy in conversation brain directory.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""

import json
import math
import shutil
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
JSON_PATH = ROOT / "reports" / "probe_601_phase7_qcd_trace_anomaly_bag_pressure_vs_cosmic_expansion.json"
OUT_PNG = ROOT / "reports" / "probe_601_qcd_bag_pressure_vs_cosmic_expansion.png"
ARTIFACT_PNG = Path(
    r"C:\Users\arqam\.gemini\antigravity\brain\d1187e3c-507a-4f62-b6f7-a19ddb869cdb"
    r"\probe_601_qcd_bag_pressure_vs_cosmic_expansion.png"
)


def main() -> None:
    data = json.loads(JSON_PATH.read_text(encoding="utf-8"))
    ladder = data["pressure_ladder"]
    ren = data["plaquette_renormalon_diagnostics_beta6"]
    tidal = data["earth_tidal_check"]
    ratios = data["ratios"]

    plt.rcParams.update({
        "figure.facecolor": "#0d1117",
        "axes.facecolor": "#161b22",
        "axes.edgecolor": "#30363d",
        "axes.labelcolor": "#e6edf3",
        "text.color": "#e6edf3",
        "xtick.color": "#9da7b3",
        "ytick.color": "#9da7b3",
        "grid.color": "#262c36",
        "grid.alpha": 0.65,
        "font.size": 10,
    })

    fig, axes = plt.subplots(2, 2, figsize=(16.0, 10.6), dpi=170)
    fig.subplots_adjust(left=0.14, right=0.97, top=0.89, bottom=0.08, wspace=0.30, hspace=0.34)

    fig.suptitle(
        "Probe 601 (Phase-7, Seed-Free): 4D SU(3) Yang-Mills Bag Pressure vs. Cosmic Expansion & Atmospheric Pressure",
        fontsize=14.5,
        fontweight="bold",
        color="#f0f6fc",
        y=0.96,
    )
    fig.text(
        0.5,
        0.922,
        "Exact Trace Anomaly B = (11/32) G_2 (F62, 0 sorryAx) | p = -eps Lorentz-Invariant Mirror | "
        "Tier 1A Verified / Cosmological Constant & Clay Tier 2 Strictly OPEN",
        ha="center",
        fontsize=10.2,
        color="#8b949e",
    )

    # ------------------------------------------------------------------
    # Panel A: 44-Decade Signed Physical Pressure Ladder
    # ------------------------------------------------------------------
    ax = axes[0, 0]
    labels_a = [
        "Cosmic Dark Energy\n(w = -1, OUTWARD)",
        "Earth Atmosphere\n(1 atm, Gravity)",
        "PSR J0435+3233\n(NS Core, w ~ 1/3)",
        "4D SU(3) YM Bag\n(w = -1, INWARD)",
    ]
    log10_abs_pa = [math.log10(item["abs_pressure_pa"]) for item in ladder]
    colors_a = ["#f85149", "#58a6ff", "#d29922", "#3fb950"]
    y_pos = np.arange(len(labels_a))

    # Plot shifted from -12 so all bars extend clearly rightward while x-axis shows true log10(|p|/Pa)
    base = -12.0
    widths = [v - base for v in log10_abs_pa]
    bars = ax.barh(y_pos, widths, left=base, height=0.56, color=colors_a, edgecolor="#f0f6fc", linewidth=0.9, alpha=0.92)
    ax.axvline(0.0, color="#8b949e", linestyle="--", linewidth=1.0, alpha=0.7)

    annotations_a = [
        r"$p_\Lambda = -5.36\times 10^{-10}$ Pa (outward)",
        r"$p_{\mathrm{atm}} = +1.013\times 10^{5}$ Pa (1 atm)",
        r"$p_{\mathrm{NS}} = +1.00\times 10^{34}$ Pa",
        r"$p_{\mathrm{YM}} = +7.94\times 10^{34}$ Pa ($B^{1/4}=248.4$ MeV)",
    ]
    for bar, val, txt in zip(bars, log10_abs_pa, annotations_a):
        y_mid = bar.get_y() + bar.get_height() / 2.0
        if val < 18:
            ax.text(val + 1.0, y_mid, txt, va="center", ha="left", fontsize=8.8, color="#e6edf3", fontweight="bold")
        else:
            ax.text(val - 1.2, y_mid, txt, va="center", ha="right", fontsize=8.5, color="#0d1117", fontweight="bold")

    ax.set_yticks(y_pos)
    ax.set_yticklabels(labels_a, fontsize=9.2)
    ax.set_xlim(-12, 41)
    ax.set_xlabel(r"$\log_{10}(|p|\,/\,\mathrm{Pa})$  [44.2 Decades: $p_{\mathrm{YM}} / |p_\Lambda| = 1.48\times 10^{44}$]")
    ax.set_title("A. 44-Decade Signed Physical Pressure Ladder", fontsize=11.5, fontweight="bold", color="#f0f6fc", pad=8)
    ax.grid(axis="x")

    # ------------------------------------------------------------------
    # Panel B: Friedmann Active Gravitational Source (eps + 3p) / |eps|
    # ------------------------------------------------------------------
    ax = axes[0, 1]
    regimes = [
        "Dust / Gas\n(w = 0, eps > 0)",
        "Radiation / Light\n(w = +1/3, eps > 0)",
        "Dark Energy\n(w = -1, eps > 0)",
        "4D YM Vacuum\n(w = -1, eps < 0)",
    ]
    # Active gravitational source (eps + 3p)/|eps| = sgn(eps)*(1 + 3w)
    active_src = [1.0, 2.0, -2.0, +2.0]
    colors_b = ["#58a6ff", "#d29922", "#f85149", "#3fb950"]
    x_pos = np.arange(len(regimes))
    bars_b = ax.bar(x_pos, active_src, width=0.55, color=colors_b, edgecolor="#f0f6fc", linewidth=0.9, alpha=0.92)
    ax.axhline(0.0, color="#f0f6fc", linewidth=1.1)

    notes_b = [
        "+1\n(Attracts)",
        "+2\n(Attracts)",
        "-2\n(Accelerates\nExpansion!)",
        "+2\n(Inward Bag\nConfinement)",
    ]
    for bar, val, txt in zip(bars_b, active_src, notes_b):
        if val > 0:
            ax.text(bar.get_x() + bar.get_width() / 2.0, val + 0.14, txt, ha="center", va="bottom", fontsize=8.4, color="#e6edf3", fontweight="bold")
        else:
            ax.text(bar.get_x() + bar.get_width() / 2.0, val - 0.14, txt, ha="center", va="top", fontsize=8.4, color="#ffa198", fontweight="bold")

    ax.set_xticks(x_pos)
    ax.set_xticklabels(regimes, fontsize=8.7)
    ax.set_ylim(-3.1, 3.1)
    ax.set_ylabel(r"Normalized Friedmann Source $(\varepsilon + 3p)/|\varepsilon|$")
    ax.set_title("B. Lorentz-Invariant Vacuum Mirror (p = -eps, F62)", fontsize=11.5, fontweight="bold", color="#f0f6fc", pad=8)
    ax.grid(axis="y")

    # ------------------------------------------------------------------
    # Panel C: beta = 6.00 Plaquette & UV Renormalon Diagnostics
    # ------------------------------------------------------------------
    ax = axes[1, 0]
    p_names = [
        "4-Loop Pert.\n(Truncated)",
        "Rakow All-Order\nPert. Series",
        "Probe 590\nGPU MC (b=6)",
        "Probe 595\n4D Det. Saddle",
    ]
    p_vals = [
        ren["P_pert_4loop"],
        ren["P_pert_all_order_rakow"],
        ren["P_MC_probe590"],
        ren["P_4D_probe595"],
    ]
    colors_c = ["#8b949e", "#a371f7", "#58a6ff", "#3fb950"]
    x_c = np.arange(len(p_names))
    bars_c = ax.bar(x_c, p_vals, width=0.54, color=colors_c, edgecolor="#f0f6fc", linewidth=0.9, alpha=0.92)
    for bar, val in zip(bars_c, p_vals):
        ax.text(bar.get_x() + bar.get_width() / 2.0, val + 0.0008, f"{val:.5f}", ha="center", va="bottom", fontsize=8.8, color="#e6edf3", fontweight="bold")

    ax.set_ylim(0.585, 0.618)
    ax.set_xticks(x_c)
    ax.set_xticklabels(p_names, fontsize=8.8)
    ax.set_ylabel(r"Plaquette Expectation $\langle P \rangle$ at $\beta = 6.00$")
    ax.set_title(r"C. $\beta = 6.00$ Plaquette & UV Renormalon Gap", fontsize=11.5, fontweight="bold", color="#f0f6fc", pad=8)
    ax.grid(axis="y")

    # Annotate B^(1/4) box inside Panel C
    box_txt = (
        f"Probe 595 Trace Anomaly:\n"
        f"  B^(1/4) = {ren['B_probe595_MeV']:.1f} MeV (G2 = {ren['G2_probe595_GeV4']:.4f} GeV^4)\n"
        f"SVZ Phenomenology:\n"
        f"  B^(1/4) = {ren['B_svz_MeV']:.1f} MeV (G2 = 0.0120 GeV^4)\n"
        f"Rakow MC Subtr. (renormalon):\n"
        f"  dP = {ren['delta_P_rakow_mc']:.5f} -> {ren['B_rakow_mc_MeV']:.1f} MeV"
    )
    ax.text(
        0.97,
        0.95,
        box_txt,
        transform=ax.transAxes,
        ha="right",
        va="top",
        fontsize=8.2,
        family="monospace",
        color="#e6edf3",
        bbox=dict(boxstyle="round,pad=0.45", facecolor="#0d1117", edgecolor="#3fb950", alpha=0.92),
    )

    # ------------------------------------------------------------------
    # Panel D: Shielding Ratios (Why Earth Air & Hadrons Ignore Expansion)
    # ------------------------------------------------------------------
    ax = axes[1, 1]
    shield_labels = [
        "1 atm Air /\n|Cosmic p_Lambda|",
        "Earth Gravity g /\nCosmic Tidal a_L",
        "PSR J0435 Core /\n|Cosmic p_Lambda|",
        "4D YM Bag p_YM /\n|Cosmic p_Lambda|",
    ]
    shield_decades = [
        math.log10(ratios["p_atm_over_abs_p_Lambda"]),
        math.log10(tidal["ratio_g_to_cosmic"]),
        math.log10(1.0e34 / 5.36e-10),
        ratios["log10_p_YM_over_abs_p_Lambda"],
    ]
    colors_d = ["#58a6ff", "#79c0ff", "#d29922", "#3fb950"]
    y_d = np.arange(len(shield_labels))
    bars_d = ax.barh(y_d, shield_decades, height=0.56, color=colors_d, edgecolor="#f0f6fc", linewidth=0.9, alpha=0.92)
    for bar, dec in zip(bars_d, shield_decades):
        ax.text(
            dec + 0.8,
            bar.get_y() + bar.get_height() / 2.0,
            f"10^{dec:.1f}x",
            va="center",
            ha="left",
            fontsize=9.2,
            color="#e6edf3",
            fontweight="bold",
        )

    ax.set_yticks(y_d)
    ax.set_yticklabels(shield_labels, fontsize=9.0)
    ax.set_xlim(0, 52)
    ax.set_xlabel(r"Local Dominance Ratio $\log_{10}(\mathrm{Local} / \mathrm{Cosmic})$  [Orders of Magnitude]")
    ax.set_title("D. Local Bound-System Shielding vs. Cosmic Expansion", fontsize=11.5, fontweight="bold", color="#f0f6fc", pad=8)
    ax.grid(axis="x")

    fig.savefig(OUT_PNG, dpi=170)
    ARTIFACT_PNG.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(OUT_PNG, ARTIFACT_PNG)
    print(f"[Plot 601] Saved {OUT_PNG}")
    print(f"[Plot 601] Copied to {ARTIFACT_PNG}")


if __name__ == "__main__":
    main()
