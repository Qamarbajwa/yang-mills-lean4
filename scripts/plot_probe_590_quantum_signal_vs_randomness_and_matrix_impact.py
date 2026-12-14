"""
Generate 4-panel high-resolution diagnostic chart for Probe 590:
  (A) Standard Quantum Value Calculated vs. Sampling Noise Floor & Intrinsic Quantum Randomness
  (B) Spatial-RG 0++ Glueball Mass & Standard Value Comparison vs. Continuum Benchmark
  (C) 6-Matrix Vulnerability Ranking (Which Matrix Is Affected Most by Randomness Noise)
  (D) Real-Time Quantum Clock Amplitude Re W(t) & Growing Phase-Noise Cone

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
    json_path = Path("reports/probe_590_phase3_quantum_signal_vs_randomness_and_matrix_impact_gpu.json")
    data = json.loads(json_path.read_text(encoding="utf-8"))
    e57 = data["ensembles"]["phys_beta5.70_L8"]
    e60 = data["ensembles"]["phys_beta6.00_L10"]
    e00 = data["ensembles"]["haar_beta0.00_L8"]

    plt.rcParams.update({
        "font.size": 10,
        "axes.titlesize": 11,
        "axes.labelsize": 10,
        "axes.grid": True,
        "grid.alpha": 0.25,
    })

    fig, axes = plt.subplots(2, 2, figsize=(15, 10.5), dpi=180)
    fig.suptitle(
        "Probe 590 (4D SU(3) RTX A2000 GPU): Quantum Calculation — Standard Value vs. Randomness Noise & Matrix Impact\n"
        "Author: Qamar Munawer | Epistemic Lock: Tier 1A/1B Verified Finite | Clay Continuum Mass Gap STRICTLY OPEN",
        fontsize=12.5,
        fontweight="bold",
        y=0.98,
    )

    # ---- Panel A: Standard Quantum Value vs Sampling Noise & Intrinsic Quantum Randomness ----
    ax = axes[0, 0]
    taus = np.array([p["tau"] for p in e57["signal_vs_randomness_tau_curve"]])
    sig57 = np.array([max(abs(p["signal_norm"]), 1e-5) for p in e57["signal_vs_randomness_tau_curve"]])
    noi57 = np.array([max(p["sampling_noise_norm"], 1e-5) for p in e57["signal_vs_randomness_tau_curve"]])
    int57 = np.array([max(p["intrinsic_quantum_randomness_norm"], 1e-5) for p in e57["signal_vs_randomness_tau_curve"]])

    sig60 = np.array([max(abs(p["signal_norm"]), 1e-5) for p in e60["signal_vs_randomness_tau_curve"]])
    noi60 = np.array([max(p["sampling_noise_norm"], 1e-5) for p in e60["signal_vs_randomness_tau_curve"]])

    ax.semilogy(taus, sig57, "o-", color="#1f77b4", lw=2.3, ms=7, label=r"Calc. Quantum Signal $|C(\tau)/C(0)|$ ($\beta=5.70, 8^4$)")
    ax.semilogy(taus, noi57, "s--", color="#d62728", lw=2.0, ms=6, label=r"Sampling Noise Floor $\sigma_{\rm noise}(\tau)$ ($\beta=5.70$)")
    ax.semilogy(taus, int57, "^:", color="#ff7f0e", lw=1.8, ms=6, label=r"Intrinsic Quantum Randomness $\sigma_q$ (single-cfg)")
    ax.semilogy(taus, sig60, "o-", color="#2ca02c", lw=1.8, ms=5.5, alpha=0.85, label=r"Calc. Quantum Signal ($\beta=6.00, 10^4$)")
    ax.semilogy(taus, noi60, "s--", color="#9467bd", lw=1.6, ms=5, alpha=0.85, label=r"Sampling Noise Floor ($\beta=6.00$)")

    ax.fill_between(taus, 1e-4, noi57, color="#d62728", alpha=0.10, label="Parisi–Lepage Noise-Dominated Region")
    ax.set_title("A. Standard Value Calculated vs. Randomness Noise (Parisi–Lepage Wall)")
    ax.set_xlabel(r"Euclidean Time Separation $\tau / a$")
    ax.set_ylabel("Normalized Magnitude (log scale)")
    ax.set_xticks(taus)
    ax.set_ylim(5e-3, 10.0)
    ax.legend(fontsize=8, loc="lower left")

    # ---- Panel B: Spatial-RG 0++ Mass Descent & Standard Benchmark Comparison ----
    ax = axes[0, 1]
    depths = e57["spatial_rg_glueball_0pp"]["depths"]
    m57_lat = np.array(e57["spatial_rg_glueball_0pp"]["m_diag_01_by_depth"])
    m57_err = np.array(e57["spatial_rg_glueball_0pp"]["m_diag_01_err_by_depth"])
    m60_lat = np.array(e60["spatial_rg_glueball_0pp"]["m_diag_01_by_depth"])
    m60_err = np.array(e60["spatial_rg_glueball_0pp"]["m_diag_01_err_by_depth"])

    # Convert to GeV using a(beta)
    HBAR_C = 0.1973269804
    m57_gev = m57_lat * (HBAR_C / e57["a_fm"])
    m57_gev_err = m57_err * (HBAR_C / e57["a_fm"])
    m60_gev = m60_lat * (HBAR_C / e60["a_fm"])
    m60_gev_err = m60_err * (HBAR_C / e60["a_fm"])

    ax.errorbar(depths, m57_gev, yerr=m57_gev_err, fmt="o-", color="#1f77b4", lw=2.2, capsize=4,
                label=rf"$\beta=5.70$ ($8^4, L={e57['L_phys_fm']:.2f}$ fm) Spatial-RG")
    ax.errorbar(depths, m60_gev, yerr=m60_gev_err, fmt="s-", color="#2ca02c", lw=2.2, capsize=4,
                label=rf"$\beta=6.00$ ($10^4, L={e60['L_phys_fm']:.2f}$ fm) Spatial-RG")
    ax.axhspan(1.653 - 0.026, 1.653 + 0.026, color="#7f7f7f", alpha=0.25)
    ax.axhline(1.653, color="#333333", ls="--", lw=1.8, label="Continuum Pure-SU(3) Standard ($1.653 \\pm 0.026$ GeV)")

    # Annotate GEVP points
    ax.scatter([12.4], [e57["spatial_rg_glueball_0pp"]["m0pp_gev_calc"]], color="#d62728", s=85, zorder=6, marker="D",
               label=rf"GEVP $0^{{++}}$ $\beta=5.70$: {e57['spatial_rg_glueball_0pp']['m0pp_gev_calc']:.2f} $\pm$ {e57['spatial_rg_glueball_0pp']['m0pp_gev_err']:.2f} GeV")
    ax.scatter([12.4], [e60["spatial_rg_glueball_0pp"]["m0pp_gev_calc"]], color="#9467bd", s=85, zorder=6, marker="P",
               label=rf"GEVP $0^{{++}}$ $\beta=6.00$: {e60['spatial_rg_glueball_0pp']['m0pp_gev_calc']:.2f} $\pm$ {e60['spatial_rg_glueball_0pp']['m0pp_gev_err']:.2f} GeV")

    ax.set_title(r"B. Spatial-RG ($\Delta t=0$) $0^{++}$ Glueball Mass vs. Standard Benchmark")
    ax.set_xlabel("Strictly Spatial APE Blocking Depth $k$")
    ax.set_ylabel(r"Effective Mass $m_{0^{++}}$ (GeV)")
    ax.set_xticks(depths)
    ax.set_xlim(-0.8, 13.5)
    ax.legend(fontsize=8, loc="upper right")

    # ---- Panel C: 6-Matrix Vulnerability Ranking (Which Matrix Is Affected Most) ----
    ax = axes[1, 0]
    m57_map = {m["id"]: m for m in e57["matrix_vulnerability_ranking"]}
    m60_map = {m["id"]: m for m in e60["matrix_vulnerability_ranking"]}
    order = [m["id"] for m in e57["matrix_vulnerability_ranking"]]
    labels = [
        m57_map[k]["id"].replace("_", " ")
        for k in order
    ]
    v57 = [max(m57_map[k]["vulnerability_metric"], 1e-4) for k in order]
    v60 = [max(m60_map[k]["vulnerability_metric"], 1e-4) for k in order]

    y = np.arange(len(order))
    h = 0.36
    bars1 = ax.barh(y - h / 2, v57, height=h, color="#d62728", alpha=0.88, label=r"$\beta=5.70$ ($8^4$) Relative Noise (%)")
    bars2 = ax.barh(y + h / 2, v60, height=h, color="#ff7f0e", alpha=0.85, label=r"$\beta=6.00$ ($10^4$) Relative Noise (%)")
    ax.set_xscale("log")
    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=9)
    ax.invert_yaxis()
    ax.set_xlabel("Relative Randomness / Sampling Noise Distortion (%) [log scale]")
    ax.set_title("C. Which Matrix Is Affected Most? (6-Matrix Vulnerability Tracker)")
    for b, val in zip(bars1, v57):
        ax.text(val * 1.15, b.get_y() + b.get_height() / 2, f"{val:.2f}%", va="center", fontsize=8, color="#8b0000")
    ax.set_xlim(1e-4, max(max(v57), max(v60)) * 8.0)
    ax.legend(fontsize=8.5, loc="lower right")

    # ---- Panel D: Real-Time Quantum Amplitude W(t) & Growing Phase-Noise Cone ----
    ax = axes[1, 1]
    t57 = np.array([p["t_lat"] for p in e57["real_time_quantum_W_t"]])
    w57 = np.array([p["re_W"] for p in e57["real_time_quantum_W_t"]])
    we57 = np.array([p["err_re_W"] for p in e57["real_time_quantum_W_t"]])
    t60 = np.array([p["t_lat"] for p in e60["real_time_quantum_W_t"]])
    w60 = np.array([p["re_W"] for p in e60["real_time_quantum_W_t"]])
    we60 = np.array([p["err_re_W"] for p in e60["real_time_quantum_W_t"]])

    ax.plot(t57, w57, color="#1f77b4", lw=2.2, label=r"$\mathrm{Re}\,W(t)$ ($\beta=5.70$, finite-pole GEVP)")
    ax.fill_between(t57, w57 - we57, w57 + we57, color="#1f77b4", alpha=0.22, label=r"$\pm 1\sigma$ Phase-Noise Cone ($\beta=5.70$)")
    ax.plot(t60, w60, color="#2ca02c", lw=2.0, ls="--", label=r"$\mathrm{Re}\,W(t)$ ($\beta=6.00$, finite-pole GEVP)")
    ax.fill_between(t60, w60 - we60, w60 + we60, color="#2ca02c", alpha=0.15, label=r"$\pm 1\sigma$ Phase-Noise Cone ($\beta=6.00$)")
    ax.axhline(0.0, color="#555555", lw=0.8)
    ax.set_title(r"D. Real-Time Quantum Survival $\mathrm{Re}\,W(t)$ & Growing Noise Uncertainty")
    ax.set_xlabel(r"Minkowski Time $t / a$ (Variational Finite-Pole Projection)")
    ax.set_ylabel(r"$\mathrm{Re}\,W(t) = \mathrm{Re}\langle \psi, e^{-i H t} \psi \rangle$")
    ax.set_ylim(-1.25, 1.25)
    ax.legend(fontsize=8, loc="lower left")

    plt.tight_layout(rect=[0, 0, 1, 0.94])
    out_png = Path("reports/probe_590_quantum_signal_vs_randomness_and_matrix_impact.png")
    fig.savefig(out_png, dpi=180)
    plt.close(fig)

    art_dir = Path(r"C:\Users\arqam\.gemini\antigravity\brain\d1187e3c-507a-4f62-b6f7-a19ddb869cdb")
    shutil.copy2(out_png, art_dir / out_png.name)
    print(f"Saved plot to {out_png} and copied to {art_dir / out_png.name}")


if __name__ == "__main__":
    main()
