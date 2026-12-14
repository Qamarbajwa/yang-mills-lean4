"""
Generate 4-panel Side-by-Side Dynamical Isomorphism Plot:
  PSR J0435+3233 (Hierarchical Triple Millisecond Pulsar: 3.2 ms + 8.0 d + 73.5 yr at 85 deg)
  vs.
  4D SU(3) Plaquette Dynamics (Weyl Curvature Shield + Axial-Gauge Orthogonal Plane)

Panels:
  (A) PSR J0435+3233 Eccentricity e_1(t): Classical 85-deg Kozai-Lidov Collapse (e_1 -> 0.994!)
      vs. GR-Precession Shielded Lock (e_1 <= 0.000161!)
  (B) 4D SU(3) Plaquette Weyl Discriminant |Delta(t)|^2: Flat Abelian Wall Collapse (4.6e-11!)
      vs. SU(3) Weyl-Curvature Shielded Lock (min 0.283 -> equilibrium 1.167 > 0!)
  (C) PSR J0435+3233 73.5-Year Outer-Plane Doppler Taring: 100x Apparent Pdot_obs Spike (4.88e-17 s/s)
      -> Exact Recovery of Flat Intrinsic Pdot_int (4.88e-19 s/s, residual 7.7e-34!)
  (D) 2D Cartan Torus Phase Portrait (theta_1, theta_2): Flat Abelian Collapsing into Commuting Origin (0,0)
      vs. SU(3) Weyl-Shielded Orbit Bouncing Off Weyl Walls into the Gapped Non-Abelian Basin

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
    d = json.loads(Path("reports/probe_599_phase6_psr_j0435_three_clock_and_4d_plaquette_dynamics.json").read_text(encoding="utf-8"))
    kl_un = d["psr_j0435_kozai_unshielded"]
    kl_gr = d["psr_j0435_gr_shielded"]
    dop = d["psr_j0435_doppler_taring"]
    ab = d["plaquette_flat_abelian"]
    su3 = d["plaquette_su3_weyl_shielded"]

    plt.rcParams.update({
        "font.size": 10,
        "axes.titlesize": 11,
        "axes.labelsize": 10,
        "axes.grid": True,
        "grid.alpha": 0.25,
    })

    fig, axes = plt.subplots(2, 2, figsize=(15.5, 10.6), dpi=180)
    fig.suptitle(
        "Probe 599 (0.41s, 0 Random Numbers): Dynamical Isomorphism — PSR J0435+3233 vs. 4D SU(3) Plaquette\n"
        "Author: Qamar Munawer | Epistemic Lock: Tier 1A/1B Verified | Clay 4D Continuum Mass Gap STRICTLY OPEN",
        fontsize=12.2,
        fontweight="bold",
        y=0.98,
    )

    # ---- Panel A: PSR J0435+3233 Kozai-Lidov Collapse vs GR Precession Shield ----
    ax = axes[0, 0]
    ax.plot(kl_un["t_kl"], kl_un["e1"], color="#d62728", lw=2.3, label=rf"Unshielded Classical KL ($\epsilon_{{\rm GR}}=0$): COLLAPSE $e_1 \to {kl_un['e1_max']:.4f}$!")
    ax.plot(kl_gr["t_kl"], kl_gr["e1"], color="#1f77b4", lw=2.5, label=rf"GR-Precession Shielded ($\epsilon_{{\rm GR}}=200$): LOCKED $e_1 \leq {kl_gr['e1_max']:.6f}$")
    ax.axhline(0.00016, color="#2ca02c", ls="--", lw=1.4, label="PSR J0435+3233 Observed Inner Orbit ($e_1 = 0.00016$)")
    ax.set_title(r"A. PSR J0435+3233 ($85^\circ$ Outer Torque): GR Precession Quenches Collapse")
    ax.set_xlabel(r"Secular Kozai–Lidov Time $\tau_{\rm KL}$")
    ax.set_ylabel(r"Inner Binary Eccentricity $e_1(\tau)$")
    ax.set_ylim(-0.04, 1.08)
    ax.legend(fontsize=8.3, loc="center right")

    # ---- Panel B: 4D SU(3) Plaquette Weyl Discriminant |Delta(t)|^2 ----
    ax = axes[0, 1]
    ax.semilogy(ab["t"], np.maximum(ab["wdet"], 1e-11), color="#d62728", lw=2.2, ls="--",
                label=rf"Unshielded Flat Abelian $U(1)$ ($H_{{\rm Weyl}}=0$): WALL COLLAPSE $|\Delta|^2 \to {ab['wdet_min']:.1e}$!")
    ax.semilogy(su3["t"], np.maximum(su3["wdet"], 1e-11), color="#1f77b4", lw=2.5,
                label=rf"Weyl-Shielded $SU(3)$ ($H_{{\rm Weyl}} \geq 3/2$): LOCKED $|\Delta|^2 \geq {su3['wdet_min']:.3f} \to {su3['wdet_final']:.3f}$")
    ax.axhline(1.167, color="#2ca02c", ls=":", lw=1.5, label=r"Non-Abelian Gapped Attractor ($|\Delta|^2 > 0$, No Cartan Collision)")
    ax.set_title(r"B. 4D $SU(3)$ Plaquette ($\beta=6.00$): Weyl Curvature Quenches Cartan Collapse")
    ax.set_xlabel(r"Cartan Evolution Time $t$")
    ax.set_ylabel(r"Weyl Discriminant $|\Delta(\theta(t))|^2$ (log scale)")
    ax.set_ylim(1e-11, 40.0)
    ax.legend(fontsize=8.2, loc="lower left")

    # ---- Panel C: PSR J0435+3233 73.5-Year Outer-Plane Doppler Taring ----
    ax = axes[1, 0]
    yrs = np.array(dop["years"])
    pobs = np.array(dop["pdot_obs"]) * 1e17
    ptar = np.array(dop["pdot_tared"]) * 1e17
    ax.plot(yrs, pobs, color="#ff7f0e", lw=2.4, label=r"Untared Apparent $\dot{P}_{\rm obs}(t)$ (100× Spike = $4.88\times 10^{-17}$ s/s!)")
    ax.plot(yrs, ptar, color="#2ca02c", lw=2.6, label=r"Doppler-Tared Intrinsic $\dot{P}_{\rm int} = 4.88\times 10^{-19}$ s/s (residual $7.7\times 10^{-34}$)")
    ax.axhline(0.0, color="#666666", lw=0.8)
    ax.fill_between(yrs, ptar, pobs, color="#ff7f0e", alpha=0.14, label=r"Orthogonal Outer-Plane Acceleration Drift $\frac{\mathbf{a}_{\rm outer}\cdot\hat{\mathbf{n}}}{c}P$")
    ax.set_title(r"C. PSR J0435+3233 Outer-Plane Taring ($P_2=73.5$ yr, $e_2=0.598$) $\leftrightarrow$ Schur Tare")
    ax.set_xlabel("Outer Orbit Phase (Years)")
    ax.set_ylabel(r"Spin-Down Rate $\dot{P}$ ($10^{-17}$ s/s)")
    ax.legend(fontsize=8.2, loc="upper center")

    # ---- Panel D: 2D Cartan Torus Phase Portrait (theta_1, theta_2) ----
    ax = axes[1, 1]
    # Plot the three Weyl collision lines: th1 = th2, th1 + 2*th2 = 0, 2*th1 + th2 = 0
    xs = np.linspace(-1.4, 1.4, 200)
    ax.plot(xs, xs, color="#999999", ls=":", lw=1.2, label=r"Commuting Weyl Walls ($|\Delta(\theta)|^2 = 0$)")
    ax.plot(xs, -0.5 * xs, color="#999999", ls=":", lw=1.2)
    ax.plot(xs, -2.0 * xs, color="#999999", ls=":", lw=1.2)
    ax.plot(ab["th1"], ab["th2"], color="#d62728", lw=2.0, ls="--", label="Flat Abelian Trajectory (Crashes into Origin (0,0)!)")
    ax.plot(su3["th1"], su3["th2"], color="#1f77b4", lw=2.4, label="Weyl-Shielded SU(3) Trajectory (Bounces off Walls into Open Alcove)")
    ax.scatter([ab["th1"][0]], [ab["th2"][0]], color="#333333", s=65, zorder=6, label="Common Initial State")
    ax.scatter([0.0], [0.0], color="#d62728", s=95, marker="X", zorder=7, label="Abelian Commuting Wall (0,0)")
    ax.scatter([su3["th1"][-1]], [su3["th2"][-1]], color="#2ca02c", s=95, marker="*", zorder=7, label="Gapped SU(3) Non-Abelian Equilibrium")
    ax.set_xlim(-1.3, 1.35)
    ax.set_ylim(-1.2, 1.1)
    ax.set_title(r"D. 2D Cartan Phase Portrait: Wall Crash ($U(1)$) vs. Curvature Bounce ($SU(3)$)")
    ax.set_xlabel(r"Cartan Eigenphase $\theta_1$ (rad)")
    ax.set_ylabel(r"Cartan Eigenphase $\theta_2$ (rad)")
    ax.legend(fontsize=7.7, loc="upper left")

    plt.tight_layout(rect=[0, 0, 1, 0.94])
    out_png = Path("reports/probe_599_psr_j0435_vs_4d_plaquette_dynamics.png")
    fig.savefig(out_png, dpi=180)
    plt.close(fig)

    art_dir = Path(r"C:\Users\arqam\.gemini\antigravity\brain\d1187e3c-507a-4f62-b6f7-a19ddb869cdb")
    shutil.copy2(out_png, art_dir / out_png.name)
    print(f"Saved {out_png} and copied to {art_dir / out_png.name}")


if __name__ == "__main__":
    main()
