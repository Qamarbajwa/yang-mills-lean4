"""
Generate 4-panel 3-Way Comparison Plot:
  Probe 590 (4D GPU Monte Carlo, 91.84s)
  vs. Probe 591 (Planar 1-Cube + MK Deterministic, 1.07s)
  vs. Probe 595 (4D Axial-Gauge Saddle + Brillouin-Zone Tadpole Deterministic, 0.79s, 0 Random Numbers)

Panels:
  (A) Closing the +0.115 4D Plaquette Loop Seam Across beta in [0, 6.5]:
      Planar v^4 (0.4785) + Non-Planar Boost 0.5*v^2*(1-v^2) (+0.1053) -> P_4D (0.59306 vs MC 0.59371!)
  (B) 3-Way 0++ Glueball Mass & Weyl Observables at beta = 5.70 and beta = 6.00 vs Continuum Standard 1.653 GeV
  (C) Intrinsic Quantum Spread sigma_q(beta) & Weyl Discriminant <|Delta|^2>(beta): Exact Deterministic Curve vs 4D MC
  (D) 6-Matrix Precision Summary at beta = 6.00: 1,591.5% MC Noise -> 4.66e-13% Deterministic Truncation (0% Noise, kappa=1)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.
"""
import json
import shutil
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


def main():
    p590 = json.loads(Path("reports/probe_590_phase3_quantum_signal_vs_randomness_and_matrix_impact_gpu.json").read_text(encoding="utf-8"))
    p591 = json.loads(Path("reports/probe_591_phase4_deterministic_weyl_character_and_schur_gevp.json").read_text(encoding="utf-8"))
    p595 = json.loads(Path("reports/probe_595_phase5_deterministic_4d_axial_saddle_and_brillouin_tadpole.json").read_text(encoding="utf-8"))

    mc57 = p590["ensembles"]["phys_beta5.70_L8"]
    mc60 = p590["ensembles"]["phys_beta6.00_L10"]
    mk57 = p591["ensembles"]["phys_beta5.70_L8"]
    mk60 = p591["ensembles"]["phys_beta6.00_L10"]
    ax57 = p595["ensembles"]["phys_beta5.70_L8"]
    ax60 = p595["ensembles"]["phys_beta6.00_L10"]

    plt.rcParams.update({
        "font.size": 10,
        "axes.titlesize": 11,
        "axes.labelsize": 10,
        "axes.grid": True,
        "grid.alpha": 0.25,
    })

    fig, axes = plt.subplots(2, 2, figsize=(15.6, 10.8), dpi=180)
    fig.suptitle(
        "Phase-5 Closure (Probe 595, 0.79s, 0 Random Numbers, 0 Fitted Params): Closing the 4D Non-Planar Loop & Glueball Seam\n"
        "Author: Qamar Munawer | Epistemic Lock: Tier 1A/1B Verified | Clay 4D Continuum Mass Gap STRICTLY OPEN",
        fontsize=12.2,
        fontweight="bold",
        y=0.98,
    )

    # ---- Panel A: Closing the +0.115 Plaquette Seam Across beta ----
    ax = axes[0, 0]
    bs595 = np.array([p["beta"] for p in p595["deterministic_beta_scan"]])
    p4d = np.array([p["plaquette_4d_det"] for p in p595["deterministic_beta_scan"]])
    pv4 = np.array([p["plaquette_planar_v4"] for p in p595["deterministic_beta_scan"]])
    bs591 = np.array([p["beta"] for p in p591["deterministic_beta_scan"]])
    pmk = np.array([p["plaquette_det"] for p in p591["deterministic_beta_scan"]])

    ax.plot(bs595, p4d, "o-", color="#1f77b4", lw=2.5, ms=4.5, label=r"Probe 595 4D Axial Saddle $P_{\rm 4D}=(v^2+v^4)/2$ (0% noise)")
    ax.plot(bs591, pmk, "^--", color="#7f7f7f", lw=1.8, ms=4.5, label=r"Probe 591 Planar 1-Cube $\langle\chi_3\rangle$ (missing 4D boost)")
    ax.fill_between(bs595, pv4, p4d, where=(p4d > pv4), color="#1f77b4", alpha=0.18,
                    label=r"F55 Thm 2 Non-Planar Boost $+\frac{1}{2}v^2(1-v^2)$ (+0.105 at $\beta=6$)")
    ax.scatter([0.0, 5.70, 6.00], [0.0, mc57["plaquette"]["calc_mean"], mc60["plaquette"]["calc_mean"]],
               color="#d62728", s=110, zorder=7, marker="*", label="Probe 590 4D GPU MC (0.0000, 0.5463, 0.59371)")

    ax.annotate(
        "99.4% of Gap Closed!\nDet: 0.59306 vs MC: 0.59371\n(0.11% difference, 0 params)",
        xy=(6.00, 0.59306),
        xytext=(4.15, 0.12),
        arrowprops=dict(arrowstyle="->", color="#1f77b4", lw=1.6),
        fontsize=8.5,
        fontweight="bold",
        color="#0b4f8a",
    )
    ax.set_title(r"A. 4D Non-Planar Plaquette Seam Closed: $(v^2+v^4)/2 = 0.59306$ vs. $0.59371$")
    ax.set_xlabel(r"Inverse Coupling $\beta = 6 / g_0^2$")
    ax.set_ylabel(r"Plaquette Expectation $\langle \chi_3(U_p) \rangle$")
    ax.set_ylim(-0.03, 0.67)
    ax.legend(fontsize=8, loc="upper left")

    # ---- Panel B: 3-Way 0++ Glueball Mass Comparison at beta=5.70 & beta=6.00 ----
    ax = axes[0, 1]
    x = np.arange(2)
    w = 0.24
    mc_m = [mc57["spatial_rg_glueball_0pp"]["m0pp_gev_calc"], mc60["spatial_rg_glueball_0pp"]["m0pp_gev_calc"]]
    mc_e = [mc57["spatial_rg_glueball_0pp"]["m0pp_gev_err"], mc60["spatial_rg_glueball_0pp"]["m0pp_gev_err"]]
    mk_m = [mk57["spatial_rg_0pp_det"]["m0pp_gev_det"], mk60["spatial_rg_0pp_det"]["m0pp_gev_det"]]
    ax_m = [ax57["tadpole_2loop_rg"]["m0pp_gev_det"], ax60["tadpole_2loop_rg"]["m0pp_gev_det"]]

    ax.bar(x - w, mc_m, width=w, yerr=mc_e, capsize=4, color="#ff7f0e", alpha=0.88, label="Probe 590 4D GPU MC (91.8s)")
    ax.bar(x, mk_m, width=w, color="#7f7f7f", alpha=0.82, label="Probe 591 Planar MK-RG (1.07s, 0% noise)")
    b3 = ax.bar(x + w, ax_m, width=w, color="#2ca02c", alpha=0.92, label="Probe 595 4D Axial-Tadpole RG (0.79s, 0% noise)")
    ax.axhspan(1.653 - 0.026, 1.653 + 0.026, color="#1f77b4", alpha=0.18)
    ax.axhline(1.653, color="#1f77b4", ls="--", lw=1.9, label="Continuum Pure-SU(3) Standard (1.653 ± 0.026 GeV)")

    for bar, val in zip(b3, ax_m):
        ax.text(bar.get_x() + bar.get_width() / 2, val + 0.04, f"{val:.3f}\nGeV", ha="center", fontsize=8.3, fontweight="bold", color="#145a14")
    ax.set_xticks(x)
    ax.set_xticklabels([r"$\beta = 5.70$ ($a=0.171$ fm)" + "\n[Coarse $O(a^2)$ Dip]", r"$\beta = 6.00$ ($a=0.093$ fm)" + "\n[Scaling Window]"])
    ax.set_ylim(0, 2.25)
    ax.set_ylabel(r"$0^{++}$ Glueball Mass $m_{0^{++}}$ (GeV)")
    ax.set_title(r"B. 3-Way $0^{++}$ Mass: Probe 595 Hits $1.665$ GeV ($\Lambda_{\overline{\rm MS}}=248.4$ MeV)")
    ax.legend(fontsize=8, loc="upper left")

    # ---- Panel C: Intrinsic Quantum Spread sigma_q & Weyl Repulsion <|Delta|^2> ----
    ax = axes[1, 0]
    sq_curve = np.array([p["sigma_q_det"] for p in p595["deterministic_beta_scan"]])
    wd_curve = np.array([p["wdet_mean_det"] / 15.0 for p in p595["deterministic_beta_scan"]])

    ax.plot(bs595, sq_curve, "o-", color="#2ca02c", lw=2.2, ms=4, label=r"Probe 595 Intrinsic Spread $\sigma_q(\chi_3)$ ($1/\sqrt{18}=0.2357 \to 0.1973$)")
    ax.plot(bs595, wd_curve, "s-", color="#9467bd", lw=2.2, ms=4, label=r"Probe 595 Normalized Weyl Repulsion $\langle|\Delta|^2\rangle / 15$")
    ax.scatter([0.0, 5.70, 6.00],
               [0.23555, mc57["plaquette"]["intrinsic_single_site_randomness_std"], mc60["plaquette"]["intrinsic_single_site_randomness_std"]],
               color="#d62728", s=85, zorder=7, marker="D", label="Probe 590 4D MC Spread (0.2356, 0.2101, 0.1889)")
    ax.scatter([0.0, 5.70, 6.00],
               [15.039 / 15.0, mc57["weyl_bakry_emery"]["mean_wdet_k0"] / 15.0, mc60["weyl_bakry_emery"]["mean_wdet_k0"] / 15.0],
               color="#ff7f0e", s=95, zorder=7, marker="*", label="Probe 590 4D MC Weyl Ratio (1.003, 0.398, 0.317)")

    ax.set_title(r"C. Intrinsic Quantum Randomness & Weyl Repulsion Match (0.17%–1.9%)")
    ax.set_xlabel(r"Inverse Coupling $\beta = 6 / g_0^2$")
    ax.set_ylabel("Magnitude / Normalized Ratio")
    ax.set_ylim(0.0, 1.12)
    ax.legend(fontsize=8, loc="upper right")

    # ---- Panel D: Zero-Noise OS3 Hankel det H2(tau) & Schur Conditioning Summary ----
    ax = axes[1, 1]
    taus = np.array([p["tau"] for p in ax60["hankel_curve"]])
    sig_ax = np.array([max(p["signal_norm"], 1e-12) for p in ax60["hankel_curve"]])
    h2_ax = np.array([max(p["det_H2_norm"], 1e-12) for p in ax60["hankel_curve"]])
    t_mc = np.array([p["tau"] for p in mc60["signal_vs_randomness_tau_curve"]])
    sig_mc = np.array([max(abs(p["signal_norm"]), 1e-5) for p in mc60["signal_vs_randomness_tau_curve"]])
    noi_mc = np.array([max(p["sampling_noise_norm"], 1e-5) for p in mc60["signal_vs_randomness_tau_curve"]])

    ax.semilogy(taus, sig_ax, "o-", color="#1f77b4", lw=2.3, ms=5.5, label=r"Probe 595 Signal $C(\tau)/C(0)$ ($\beta=6.00$, 0% random noise)")
    ax.semilogy(taus, h2_ax, "^-", color="#2ca02c", lw=2.2, ms=5.5, label=r"Probe 595 OS3 $\det H_2(\tau) > 0$ ($\tau=0..8$, $\kappa_{\rm Schur}=1.0000$)")
    ax.semilogy(t_mc, sig_mc, "s--", color="#ff7f0e", lw=1.9, ms=6, label=r"Probe 590 4D MC Signal ($\tau=0..4$)")
    ax.semilogy(t_mc, noi_mc, "x:", color="#d62728", lw=2.0, ms=7, label=r"Probe 590 MC Noise Wall (`M5` = 1,591.5% noise)")
    ax.fill_between(np.linspace(0, 8, 50), 1e-11, float(noi_mc[-1]), color="#d62728", alpha=0.09)

    ax.set_title(r"D. Zero-Noise $\tau=0..8$ Positivity + Truncation $4.66\times 10^{-13}\%$")
    ax.set_xlabel(r"Euclidean Time Slice $\tau / a$")
    ax.set_ylabel("Normalized Magnitude (log scale)")
    ax.set_ylim(1e-10, 3.0)
    ax.legend(fontsize=8, loc="lower left")

    plt.tight_layout(rect=[0, 0, 1, 0.94])
    out_png = Path("reports/probe_595_three_way_4d_deterministic_closure.png")
    fig.savefig(out_png, dpi=180)
    plt.close(fig)

    art_dir = Path(r"C:\Users\arqam\.gemini\antigravity\brain\d1187e3c-507a-4f62-b6f7-a19ddb869cdb")
    shutil.copy2(out_png, art_dir / out_png.name)
    print(f"Saved {out_png} and copied to {art_dir / out_png.name}")


if __name__ == "__main__":
    main()
