#!/usr/bin/env python3
"""
Phase-8 4-Panel Publication Figure:
The Four Physical Anchors — Gravity-Free Hadron Center, Formed-Shape Clocks,
Local Bag Thermodynamic Permanence (E(R) + Existence vs. Decay), and Closed-Loop Bell Resonance.

Reads:  reports/probe_602_phase8_four_anchor_bag_equilibrium_and_closed_loop_resonance.json
Writes: reports/probe_602_four_anchor_bag_equilibrium_and_closed_loop_resonance.png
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
JSON_PATH = ROOT / "reports" / "probe_602_phase8_four_anchor_bag_equilibrium_and_closed_loop_resonance.json"
OUT_PNG = ROOT / "reports" / "probe_602_four_anchor_bag_equilibrium_and_closed_loop_resonance.png"
ARTIFACT_PNG = Path(
    r"C:\Users\arqam\.gemini\antigravity\brain\d1187e3c-507a-4f62-b6f7-a19ddb869cdb"
    r"\probe_602_four_anchor_bag_equilibrium_and_closed_loop_resonance.png"
)


def main() -> None:
    data = json.loads(JSON_PATH.read_text(encoding="utf-8"))
    a1 = data["anchor1_gravity_free_center"]
    a2 = data["anchor2_formed_shape_clocks"]
    a3 = data["anchor3_bag_thermodynamic_equilibrium"]
    a4 = data["anchor4_closed_loop_bell_resonance"]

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

    fig, axes = plt.subplots(2, 2, figsize=(16.0, 10.8), dpi=170)
    fig.subplots_adjust(left=0.08, right=0.97, top=0.89, bottom=0.08, wspace=0.26, hspace=0.34)

    fig.suptitle(
        "Probe 602 (Phase-8, Seed-Free): The Four Physical Anchors — Bag Equilibrium, Clocks & Closed-Loop Resonance",
        fontsize=14.2,
        fontweight="bold",
        color="#f0f6fc",
        y=0.96,
    )
    fig.text(
        0.5,
        0.922,
        "Lean 4 F63 (0 sorryAx) | B^(1/4) = 248.4 MeV -> R* = 0.583 fm, E(R*) = 1.646 GeV (0.44% vs cont.) | "
        "Tier 2, Cosmological Constant & Matter Inception Strictly OPEN",
        ha="center",
        fontsize=10.0,
        color="#8b949e",
    )

    # ------------------------------------------------------------------
    # Panel A: Anchor 3 — Local Bag Thermodynamic Equilibrium E(R)
    # ------------------------------------------------------------------
    ax = axes[0, 0]
    R_fm = np.array(a3["R_grid_fm"])
    E_GeV = np.array(a3["E_curve_GeV"])
    eq = a3["glueball_0pp_cavity"]
    R_star = eq["R_star_fm"]
    E_star = eq["E_star_GeV"]

    # Split kinetic C/R and bag volume (4pi/3) B R^3
    R_inv = R_fm / 0.1973269804
    E_kin = eq["C_eff"] / R_inv
    E_bag = (4.0 * math.pi / 3.0) * a3["B_probe595_GeV4"] * (R_inv ** 3)

    ax.plot(R_fm, E_GeV, color="#3fb950", linewidth=2.6, label=r"Total Cavity Energy $E(R) = C/R + \frac{4\pi}{3} B R^3$")
    ax.plot(R_fm, E_kin, color="#58a6ff", linestyle="--", linewidth=1.6, label=r"Outward Quantum Kinetic $C/R$")
    ax.plot(R_fm, E_bag, color="#f85149", linestyle=":", linewidth=1.8, label=r"Inward Bag Volume $\frac{4\pi}{3} B R^3$")
    ax.scatter([R_star], [E_star], color="#f0f6fc", s=75, zorder=6, edgecolor="#3fb950", linewidth=2.0)
    ax.axhline(1.653, color="#d29922", linestyle="-.", linewidth=1.2, alpha=0.85, label="Continuum Lattice QCD 0++ (1.653 GeV)")

    ax.annotate(
        f"Unique Stable Minimum (F63)\nR* = {R_star:.3f} fm\nE(R*) = {E_star:.3f} GeV (0.44% diff)\nVirial: 75% Kin / 25% Bag",
        xy=(R_star, E_star),
        xytext=(0.52, 2.25),
        fontsize=8.3,
        fontweight="bold",
        color="#e6edf3",
        bbox=dict(boxstyle="round,pad=0.38", facecolor="#0d1117", edgecolor="#3fb950"),
        arrowprops=dict(arrowstyle="->", color="#3fb950", lw=1.4),
    )

    ax.set_xlim(0.22, 1.15)
    ax.set_ylim(0.0, 4.7)
    ax.set_xlabel("Local Cavity Radius R (fm)")
    ax.set_ylabel("Energy E(R) (GeV)")
    ax.set_title("A. Anchor 3: Local Bag Thermodynamic Equilibrium", fontsize=11.5, fontweight="bold", color="#f0f6fc", pad=8)
    ax.legend(loc="upper right", fontsize=8.0, framealpha=0.85)
    ax.grid(True)

    # ------------------------------------------------------------------
    # Panel B: Anchor 3 — Existence (Gamma=0) vs. Decay (Gamma > 0)
    # ------------------------------------------------------------------
    ax = axes[0, 1]
    t_fm = np.array(a3["t_grid_fm"])
    ax.plot(t_fm, a3["survival_permanent"], color="#3fb950", linewidth=2.8, label=r"Permanent Existence ($\Gamma = 0$: 0++ / Proton)")
    ax.plot(t_fm, a3["survival_rho_150MeV"], color="#d29922", linewidth=2.2, linestyle="--", label=r"Unstable Resonance ($\Gamma = 150$ MeV, $\rho$-scale)")
    ax.plot(t_fm, a3["survival_broad_400MeV"], color="#f85149", linewidth=2.2, linestyle=":", label=r"Rapid Decay ($\Gamma = 400$ MeV, Broad Cavity)")

    ax.fill_between(t_fm, a3["survival_rho_150MeV"], a3["survival_permanent"], color="#3fb950", alpha=0.09)
    ax.text(
        3.1,
        0.72,
        "Existence vs. Decay Gap:\nStable minimum locks\nouter boundary into permanence",
        fontsize=8.6,
        color="#e6edf3",
        bbox=dict(boxstyle="round,pad=0.4", facecolor="#0d1117", edgecolor="#30363d"),
    )

    ax.set_xlim(0.0, 6.0)
    ax.set_ylim(-0.04, 1.12)
    ax.set_xlabel("Proper Time t (fm/c)")
    ax.set_ylabel(r"Survival Probability $|A(t)|^2 = e^{-\Gamma t}$")
    ax.set_title("B. Anchor 3: Permanence (Gamma = 0) vs. Decay (Gamma > 0)", fontsize=11.5, fontweight="bold", color="#f0f6fc", pad=8)
    ax.legend(loc="lower left", fontsize=8.3, framealpha=0.88)
    ax.grid(True)

    # ------------------------------------------------------------------
    # Panel C: Anchor 4 — Closed-Loop Bell Resonance vs. Open Z_3 Extinction
    # ------------------------------------------------------------------
    ax = axes[1, 0]
    cyc = np.array(a4["theta_over_2pi"])
    inten = np.array(a4["bell_intensity"])
    ax.plot(cyc, inten, color="#a371f7", linewidth=2.2, label=f"Closed-Loop Standing Wave (N = {a4['N_round_trips']} cycles)")
    ax.fill_between(cyc, 0.0, inten, color="#a371f7", alpha=0.18)
    ax.axhline(a4["open_z3_average_magnitude"], color="#f85149", linestyle="--", linewidth=1.8, label=r"Open-Endpoint $Z_3$ Average = 0.000 (Elitzur)")

    for n_peak in [1, 2, 3]:
        ax.scatter([n_peak], [1.0], color="#3fb950", s=55, zorder=6)
        ax.text(n_peak, 1.045, f"n={n_peak}", ha="center", va="bottom", fontsize=8.8, fontweight="bold", color="#3fb950")

    ax.set_xlim(0.0, 3.05)
    ax.set_ylim(-0.05, 1.34)
    ax.set_xlabel(r"Closed-Loop Winding Phase $\theta / (2\pi)$")
    ax.set_ylabel(r"Normalized Resonance Intensity $|A_{\mathrm{loop}}|^2$")
    ax.set_title("C. Anchor 4: Closed-Loop Bell Resonance vs. Open Extinction", fontsize=11.5, fontweight="bold", color="#f0f6fc", pad=8)
    ax.legend(loc="upper center", fontsize=8.2, framealpha=0.88)
    ax.grid(True)

    # ------------------------------------------------------------------
    # Panel D: Anchors 1 & 2 — Gravity-Free Scale & Formed-Shape Clocks
    # ------------------------------------------------------------------
    ax = axes[1, 1]
    labels_d = [
        "Photon (Delta = 0)\nProper-Time Rate",
        "Proton (0.938 GeV)\nlog10(omega_0 / s^-1)",
        "0++ Glueball (1.665 GeV)\nlog10(omega_0 / s^-1)",
        "Gravity-Free Center\nlog10(1 / alpha_G)",
    ]
    vals_d = [
        0.0,
        math.log10(a2["proton_omega0_rad_s"]),
        math.log10(a2["glueball_0pp_omega0_rad_s"]),
        a1["log10_inv_alpha_G"],
    ]
    colors_d = ["#8b949e", "#58a6ff", "#3fb950", "#d29922"]
    y_d = np.arange(len(labels_d))
    bars_d = ax.barh(y_d, vals_d, height=0.54, color=colors_d, edgecolor="#f0f6fc", linewidth=0.9, alpha=0.92)

    notes_d = [
        "d_tau / dt = 0  (No-Time Null Boundary)",
        f"1.43e+24 rad/s (log10 = {vals_d[1]:.2f})",
        f"2.53e+24 rad/s (log10 = {vals_d[2]:.2f})",
        f"1.69e+38x  (log10 = {vals_d[3]:.2f} decades)",
    ]
    for bar, val, txt in zip(bars_d, vals_d, notes_d):
        y_mid = bar.get_y() + bar.get_height() / 2.0
        if val < 10:
            ax.text(val + 1.0, y_mid, txt, va="center", ha="left", fontsize=8.6, color="#e6edf3", fontweight="bold")
        else:
            ax.text(val - 1.0, y_mid, txt, va="center", ha="right", fontsize=8.3, color="#0d1117", fontweight="bold")

    ax.set_yticks(y_d)
    ax.set_yticklabels(labels_d, fontsize=8.8)
    ax.set_xlim(0, 44)
    ax.set_xlabel("Logarithmic Scale / Dimensionless Dominance")
    ax.set_title("D. Anchors 1 & 2: Gravity-Free Center & Formed-Shape Clocks", fontsize=11.5, fontweight="bold", color="#f0f6fc", pad=8)
    ax.grid(axis="x")

    fig.savefig(OUT_PNG, dpi=170)
    ARTIFACT_PNG.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(OUT_PNG, ARTIFACT_PNG)
    print(f"[Plot 602] Saved {OUT_PNG}")
    print(f"[Plot 602] Copied to {ARTIFACT_PNG}")


if __name__ == "__main__":
    main()
