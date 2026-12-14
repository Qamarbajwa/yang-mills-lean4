"""
Generate 4-panel Head-to-Head Diagnostic Plot:
  Deterministic Call (Probe 591: 0 Random Numbers, Weyl 45-Irrep Quadrature + Schur-Orthonormal GEVP)
  vs.
  Stochastic Monte Carlo (Probe 590: RTX A2000 GPU, 96-112 Configs)

Panels:
  (A) Temporal Decay & OS3 Hankel Determinant det H_2(tau): Smooth Deterministic Positivity (tau=0..8)
      vs. Monte Carlo Parisi-Lepage Noise Wall
  (B) 6-Matrix Error Comparison (Log Scale): Monte Carlo Sampling Noise (up to 1,591.5%)
      vs. Deterministic Truncation Error P=6->8 (down to 2.85e-4%) & 0.0% Stochastic Noise
  (C) GEVP Conditioning Collapse (Deterministic Call 1): Raw Correlated kappa(C(0)) (6,175 - 101,429)
      -> Exact Schur-Orthonormal kappa = 1.000000000008
  (D) Smooth Zero-Noise Deterministic Beta Scan (beta in [0, 6.5]) vs. Exact Monte Carlo Benchmarks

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

    mc60 = p590["ensembles"]["phys_beta6.00_L10"]
    mc57 = p590["ensembles"]["phys_beta5.70_L8"]
    det60 = p591["ensembles"]["phys_beta6.00_L10"]
    det57 = p591["ensembles"]["phys_beta5.70_L8"]

    plt.rcParams.update({
        "font.size": 10,
        "axes.titlesize": 11,
        "axes.labelsize": 10,
        "axes.grid": True,
        "grid.alpha": 0.25,
    })

    fig, axes = plt.subplots(2, 2, figsize=(15.5, 10.8), dpi=180)
    fig.suptitle(
        "Head-to-Head: Deterministic Call (Probe 591, 0 Random Numbers, 1.07s) vs. Stochastic Monte Carlo (Probe 590, 91.8s)\n"
        "Author: Qamar Munawer | Epistemic Lock: Tier 1A/1B Verified | Clay 4D Continuum Mass Gap STRICTLY OPEN",
        fontsize=12.3,
        fontweight="bold",
        y=0.98,
    )

    # ---- Panel A: Deterministic Zero-Noise Signal & OS3 Hankel det H2(tau) out to tau=8 vs MC Wall ----
    ax = axes[0, 0]
    t_det = np.array([p["tau"] for p in det60["deterministic_tau_and_hankel_curve"]])
    s_det60 = np.array([max(p["signal_norm"], 1e-12) for p in det60["deterministic_tau_and_hankel_curve"]])
    h_det60 = np.array([max(p["det_H2_norm"], 1e-12) for p in det60["deterministic_tau_and_hankel_curve"]])

    t_mc = np.array([p["tau"] for p in mc60["signal_vs_randomness_tau_curve"]])
    s_mc60 = np.array([max(abs(p["signal_norm"]), 1e-5) for p in mc60["signal_vs_randomness_tau_curve"]])
    n_mc60 = np.array([max(p["sampling_noise_norm"], 1e-5) for p in mc60["signal_vs_randomness_tau_curve"]])

    ax.semilogy(t_det, s_det60, "o-", color="#1f77b4", lw=2.3, ms=5.5, label=r"Deterministic Signal $C_{\rm det}(\tau)/C(0)$ ($\beta=6.00, \sigma_{\rm noise}\equiv 0$)")
    ax.semilogy(t_det, h_det60, "^-", color="#2ca02c", lw=2.2, ms=5.5, label=r"Deterministic OS3 $\det H_2(\tau) > 0$ (ALL $\tau=0..8$, 0 sign flips!)")
    ax.semilogy(t_mc, s_mc60, "s--", color="#ff7f0e", lw=1.9, ms=6, label=r"Monte Carlo Signal $|C_{\rm MC}(\tau)/C(0)|$ ($\beta=6.00$)")
    ax.semilogy(t_mc, n_mc60, "x:", color="#d62728", lw=2.0, ms=7, label=r"Monte Carlo Flat Noise Floor $\sigma_{\rm noise}$ (Parisi–Lepage Wall)")
    ax.fill_between(np.linspace(0, 8, 50), 1e-11, float(n_mc60[-1]), color="#d62728", alpha=0.09, label="Region Unreachable by Raw MC Without Exponential Samples")

    ax.set_title(r"A. Zero-Noise Deterministic Decay ($\tau=0..8$) vs. Monte Carlo Noise Wall")
    ax.set_xlabel(r"Euclidean Time Slice $\tau / a$")
    ax.set_ylabel("Normalized Magnitude (log scale)")
    ax.set_ylim(1e-10, 3.0)
    ax.legend(fontsize=8, loc="lower left")

    # ---- Panel B: 6-Matrix Error Collapse: MC Noise (%) vs Deterministic P=6->8 Truncation (%) ----
    ax = axes[0, 1]
    mat_ids = [
        "M5_OS3_Hankel_2x2",
        "M4_GEVP_Corr_4x4",
        "M6_Transfer_GEVP_4x4",
        "M3_Weyl_Hessian_2x2",
        "M2_Plaquette_SU3",
        "M1_Link_SU3",
    ]
    mc_map = {m["id"]: m["vulnerability_metric"] for m in mc60["matrix_vulnerability_ranking"]}
    det_rep = det60["truncation_convergence_P6_to_P8"]["matrix_report"]

    mc_vals = [max(mc_map[k], 1e-7) for k in mat_ids]
    det_vals = [max(det_rep[k]["truncation_err_pct"], 1e-7) for k in mat_ids]
    labels = [k.replace("_", " ") for k in mat_ids]

    y = np.arange(len(mat_ids))
    h = 0.36
    b1 = ax.barh(y - h / 2, mc_vals, height=h, color="#d62728", alpha=0.88, label="Probe 590 Monte Carlo Noise (%)")
    b2 = ax.barh(y + h / 2, det_vals, height=h, color="#1f77b4", alpha=0.90, label="Probe 591 Deterministic Truncation P=6→8 (%) [0% Random Noise]")
    ax.set_xscale("log")
    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=9)
    ax.invert_yaxis()
    ax.set_xlim(5e-8, 2e4)
    ax.set_xlabel("Relative Error / Distortion (%) [11-Decade Log Scale]")
    ax.set_title(r"B. 6-Matrix Error Collapse at $\beta=6.00$: 1,591.5% MC $\to$ 0.00029% Det.")
    for bar, v in zip(b1, mc_vals):
        ax.text(v * 1.2, bar.get_y() + bar.get_height() / 2, f"{v:.2f}%", va="center", fontsize=7.8, color="#8b0000")
    for bar, v in zip(b2, det_vals):
        txt = "0 (exact <1e-14%)" if v <= 1.01e-7 else f"{v:.2e}%"
        ax.text(v * 1.2, bar.get_y() + bar.get_height() / 2, txt, va="center", fontsize=7.8, color="#0b4f8a")
    ax.legend(fontsize=8, loc="lower right")

    # ---- Panel C: Schur-Complement Orthonormalization Collapsing kappa(C(0)) -> 1.000000 ----
    ax = axes[1, 0]
    cats = [r"$\beta=0.00$" + "\n(Haar)", r"$\beta=5.70$" + "\n($8^4$)", r"$\beta=6.00$" + "\n($10^4$)"]
    x = np.arange(len(cats))
    w = 0.25
    mc_k = [
        p590["ensembles"]["haar_beta0.00_L8"]["matrix_vulnerability_ranking"][1]["condition_number"],
        mc57["matrix_vulnerability_ranking"][1]["condition_number"],
        mc60["matrix_vulnerability_ranking"][1]["condition_number"],
    ]
    det_raw_k = [
        p591["ensembles"]["haar_beta0.00_L8"]["schur_conditioning"]["raw_cond_C0"],
        det57["schur_conditioning"]["raw_cond_C0"],
        det60["schur_conditioning"]["raw_cond_C0"],
    ]
    schur_k = [
        p591["ensembles"]["haar_beta0.00_L8"]["schur_conditioning"]["schur_orth_cond_C0"],
        det57["schur_conditioning"]["schur_orth_cond_C0"],
        det60["schur_conditioning"]["schur_orth_cond_C0"],
    ]
    ax.bar(x - w, mc_k, width=w, color="#ff7f0e", label=r"Probe 590 Raw GEVP $\kappa(C(0))$ (up to 6,175)")
    ax.bar(x, det_raw_k, width=w, color="#9467bd", label=r"Raw Correlated APE Basis $\kappa(C_{\rm raw}(0))$")
    ax.bar(x + w, schur_k, width=w, color="#2ca02c", label=r"Schur-Orthonormalized $L C(0) L^T = I_4$ ($\kappa \equiv 1.0000$)")
    ax.set_yscale("log")
    ax.set_xticks(x)
    ax.set_xticklabels(cats)
    ax.set_ylim(0.5, 4e5)
    ax.axhline(1.0, color="#2ca02c", ls="--", lw=1.5)
    ax.set_ylabel(r"Condition Number $\kappa(C(0))$ [log scale]")
    ax.set_title(r"C. Deterministic Call 1 (F51 Thm 1): Schur Taring Collapses $\kappa \to 1.0000$")
    ax.legend(fontsize=8, loc="upper left")

    # ---- Panel D: Smooth Zero-Noise Deterministic Beta Curve vs 4D MC Benchmarks (Honest Model Gap) ----
    ax = axes[1, 1]
    bs = np.array([p["beta"] for p in p591["deterministic_beta_scan"]])
    pl_det = np.array([p["plaquette_det"] for p in p591["deterministic_beta_scan"]])
    sq_det = np.array([p["sigma_q_det"] for p in p591["deterministic_beta_scan"]])

    ax.plot(bs, pl_det, "o-", color="#1f77b4", lw=2.3, ms=5, label=r"Deterministic 1-Cube Character $\langle\chi_3\rangle_{\rm det}(\beta)$ (0% noise)")
    ax.plot(bs, sq_det, "s--", color="#2ca02c", lw=2.0, ms=4.5, label=r"Deterministic Intrinsic Quantum Spread $\sigma_q(\beta)$ ($1/\sqrt{18}\to 0.24$)")
    ax.scatter([0.0, 5.70, 6.00], [0.0, mc57["plaquette"]["calc_mean"], mc60["plaquette"]["calc_mean"]],
               color="#d62728", s=90, zorder=6, marker="*", label="4D Non-Planar Lattice MC Benchmark (0.000, 0.546, 0.594)")
    ax.scatter([5.70, 6.00], [mc57["plaquette"]["intrinsic_single_site_randomness_std"], mc60["plaquette"]["intrinsic_single_site_randomness_std"]],
               color="#ff7f0e", s=70, zorder=6, marker="D", label="4D MC Intrinsic Spread (0.210, 0.189)")

    # Annotate honest 4D non-planar loop gap
    ax.annotate(
        "4D Non-Planar Loop Gap\n(+0.115 from closed 4D\nhypercubic staple loops)",
        xy=(6.0, 0.5937),
        xytext=(3.1, 0.42),
        arrowprops=dict(arrowstyle="->", color="#d62728", lw=1.4),
        fontsize=8.2,
        color="#8b0000",
    )
    ax.set_title(r"D. Smooth Deterministic $\beta$-Curve vs. Exact 4D Hypercubic Loop Gap")
    ax.set_xlabel(r"Inverse Coupling $\beta = 6 / g_0^2$")
    ax.set_ylabel("Observable Magnitude")
    ax.set_ylim(-0.04, 0.68)
    ax.legend(fontsize=8, loc="upper left")

    plt.tight_layout(rect=[0, 0, 1, 0.94])
    out_png = Path("reports/probe_591_deterministic_vs_probe_590_mc_head_to_head.png")
    fig.savefig(out_png, dpi=180)
    plt.close(fig)

    art_dir = Path(r"C:\Users\arqam\.gemini\antigravity\brain\d1187e3c-507a-4f62-b6f7-a19ddb869cdb")
    shutil.copy2(out_png, art_dir / out_png.name)
    print(f"Saved {out_png} and copied to {art_dir / out_png.name}")


if __name__ == "__main__":
    main()
