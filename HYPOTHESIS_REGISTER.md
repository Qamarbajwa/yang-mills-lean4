# HYPOTHESIS REGISTER

| ID | Statement | Status | Source / Formal Binding | Notes |
|---|---|---|---|---|
| `HYP-4.1` | Untruncated $(a \to 0, L \to \infty)$ 4D `SU(3)` Wilson Gibbs measure satisfies uniform Peierls entropy, renormalized cocycle floor $\mathbb{E}[\delta] \ge c/\beta_k$, and Banach RG contraction $\Gamma_{\mathrm{blk}} < 1$ with full OS0–OS4 $\to$ Wightman reconstruction | **OPEN (`Tier 2 = false^3`)** | `UniformLCrossoverAnalyticTransferGapBochner.lean`, `YM709`, `docs/PROJECT_MATRIX_AND_CONNECTIONS.md` | Isolates the Clay Millennium continuum gap from finite-dimensional `Tier 1A/1B` certificates |
| `HYP-UV-FLOWED` | Cutoff-uniform convergence of flowed gauge observables (`E-UV-FLOWED`) and half-space OS0–OS3 (`E-UV-LOCAL-OS`) as $a \to 0$ | **OPEN (Finite model only)** | `paper/COVER_LETTER_AND_SUBMISSION_METADATA.md`, `tests/test_source_jet_finite_certificates.py` | Only exact finite-cutoff rational countermodels are tested; continuum limit remains open |
| `HYP-STRONG-COUP` | Direct strong-coupling ($\beta \ll 1$) polymer cluster expansion on native `wilsonExpect4D L N β` yields $L$-uniform exponential clustering | **CANDIDATE (Phase 3 target)** | `MathlibStaging/AbstractPolymerCluster.lean`, `Certificates/YM234` | Planned Milestone B wiring without scalar proxies |
| `HYP-SU3-WEYL` | Mathlib `Matrix.specialUnitaryGroup (Fin 3) ℂ` Haar integral of class functions equals Cartan torus Vandermonde integral | **CANDIDATE (Phase 3 target)** | `Certificates/YM265`, `PhysicalMechanism/SU3WeylVandermondeHaarJacobian...` | Planned Milestone A bridge |
