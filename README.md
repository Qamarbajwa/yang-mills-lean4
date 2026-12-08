# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1`, `v8.5` / Milestones F1–F4 Complete Native `wilsonHaar4D` Campaign [Spatial-Slice `6+2` Congruence, Continuous 18-Neighbor Dobrushin–Poincaré, Finite-Box Tree-Gauge Zegarlinski Mixing & Asymptotic-Freedom $2^k$ Box-RG Physical Mass Cancellation] + Stage 12A–12B [`4,642` Jobs, `971` Tier A = `951` Core + `20` Bridge, `127/127` CUDA] + Isolated CrossDomain Modules XCIV–XCVIII):** `4,642` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `6,779` full-environment audited theorems (**`971` Tier A** Native Gauge/Measure/Operator [`951` Pure-Gauge Core + `20` Reality-Bridge Observables, `+712` since Phase 2] | `621` Tier B Matrix/Real Analysis [`+0` drift] | `5,187` Tier C Scalar/Algebraic/Bool [`+0` drift]; `KernelCheck` scan `0` violations across `936` own `.lean` files), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCVIII` (`3,597` jobs, `10/10` capstones `0 sorryAx`), `65/65` governance pytest + `1/1` `Probe 551` pytest + **`127/127` CUDA 4D `SU(3)` lattice tests** (`src/ymmg/su3_lattice_4d.py` + **Milestone F1 [Seam `S1`]** concrete non-Abelian temporal-link `wilsonHaar4D` slice transfer kernel symmetry via first-principles compact unimodular Haar inversion & $\mathbb{T}_{\beta, \eta, L}^{(6+2)} = D_\eta \, \mathbb{T}_{\beta, L}^{(6)} \, D_\eta$ ($\Delta t = 0$) congruence preserving 1-step OS positivity $\forall \eta \in \mathbb{R}$, **Milestone F2 [Seam `S2`]** continuous compact-group Georgii–Dobrushin conditional Gibbs TV $\le \tanh(\beta)$ & 18-neighbor link Dobrushin–Wasserstein–Poincaré tensorization $\sum_{e'\sim e} C_{e,e'}(\beta) \le 18\tanh(\beta) < 1$ on $\beta \in [0, 1/18)$, **Milestone F3 [Front C.2 + Front E.1b]** native 4D gauge-invariant finite-box 16-neighbor Zegarlinski block contraction `(16 * γ_core)^k` to uniform-$L$ covariance envelope & `E-GROUP-GEN` representation-indexed dual-Coxeter drift + **`Probe 553`** [`3b0e8cf3`] 12-shell vectorized BFS spanning-tree gauge fixing [`max_tree_err = 7.64e-15`] across 10 couplings $\beta \in [0.05, 6.50]$ [`2R_*(\beta) \le 8`], **Milestone F4 [Front C.3 + `F1–F4` Synthesis]** asymptotic-freedom growing box scale $2R_k(\beta_k) = 2R_0 \exp(\frac{4\pi^2}{33}(\beta_k - \beta_0))$, exact $2^k$ RG physical mass-gap cancellation $m_{\mathrm{lat}}(k)/a_k = -\ln(16\gamma_*)/(a_0 \cdot 2R_0) > 0$, unconditional `F2 -> F4` strong-coupling base anchor ($16\tanh\beta < 8/9 < 1$ on $[0, 1/18)$), and minimal single-inequality isolation of `TIER2-FLAG2` + **`Probe 554`** [`05ad7eab`] RTX A2000 GPU weak-coupling ladder $\beta \in [0.04, 6.80]$ [`5.55x` UV spacing refinement $a/r_0: 0.340 \to 0.061$, `16*gamma < 1` at `2R_* <= 6`, and `16x` 4D volume scaling `L = 6` to `L = 12` `82,944` links with `max_plaq_drift = 0.000728`], **Front E.1 `Probe 552`** [`f6f72b49`] side-by-side `6-Plaq` vs. `6+2` [`3.30x` lower bulk $\chi_P$ cliff], and **Stage 12A–12B** Hilbert prefactor elimination + Crossing Number / Szemerédi–Trotter / Erdős $O(n^{4/3})$ / Constantin–Fefferman depletion; `Probes 113–554`). **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` finite-$L$ Mathlib `wilsonHaar4D` Bochner equivalence witness-bound CLOSED; `TIER2-FLAG1B` continuum Fréchet/Minlos, `Flag 2` uniform-$L$ crossover gap & `Flag 3` continuum $\mathbb{R}^4$ Wightman mass gap STRICTLY OPEN.**  
> **Zenodo Bundle:** `10.5281/zenodo.24398407` (Concept DOI `10.5281/zenodo.24327876`) | **Dedicated Papers:** `10.5281/zenodo.24403296` (Paper 1), `10.5281/zenodo.24403299` (Paper 2), `10.5281/zenodo.24403303` (Paper 3), `10.5281/zenodo.24403305` (Paper 4).  
> **Scope & Methodology:** `SU(2) ~ S^3` quaternion commutators generate the Grade-2 holonomy twist that `U(1) ~ S^1` lacks; taring the `65.4505` cavity covolume locks the `13.47x` paramagnetic Schur pull, and `YM186`–`YM187` (`YM1`–`YM2`) certify positive RG drift and exclude UV stagnation and massless phases under parameterized cluster bounds (Hypothesis 4.1 isolates the continuum $(a \to 0, L \to \infty)$ limit). In this work, ai is being used as a tool by Qamar Munawer.

This repository is a local, evidence-first workspace for studying the Yang–Mills existence and mass-gap problem.

## Scientific rule

A plausible derivation is not a theorem.  
A numerical observation is not a proof.  
A worker/model report is not acceptance evidence.

Research claims progress only through explicit states:

`IDEA → HYPOTHESIS → DERIVATION → LEMMA_CANDIDATE → PROVED_LEMMA → INDEPENDENTLY_VERIFIED_LEMMA → THEOREM_CANDIDATE`

Any claim can instead become:

`REJECTED | CONTRADICTED | UNKNOWN | UNVERIFIED`

## First local setup on Windows

Open PowerShell in this folder and run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\SETUP_WINDOWS.ps1
```

Then run the verification suite:

```powershell
.\RUN_VERIFY.ps1
```

Every verification run is recorded under:

`evidence/test_runs/`

Dependencies are intentionally minimal: `pytest` and `PyYAML`. The project runs directly from `src/`; it does not require an editable package install.

## Create a research experiment record

```powershell
.\.venv\Scripts\python.exe scripts\new_experiment.py --title "Example RG bound test" --program "RG"
```

A timestamped Markdown record will be created in:

`experiments/records/`

## Seal a checkpoint

After committing accepted work:

```powershell
.\.venv\Scripts\python.exe scripts\seal_checkpoint.py
```

This captures the current Git SHA, working-tree state, latest test evidence, and timestamp.

## Initial scientific sequence

1. YM-000 — bootstrap and verify this repository.
2. YM-001 — reconstruct the exact Clay/Jaffe–Witten target.
3. YM-002 — build the theorem/literature ledger.
4. YM-003 — construct the missing-bridge dependency graph.
5. YM-004 — reconstruct rigorous RG/Bałaban results.
6. YM-005 — reconstruct rigorous lattice mass-gap results.
7. YM-006 — identify the exact estimate preventing the two programs from meeting.

Do not skip directly to a claimed proof.
