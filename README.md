# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1`, `v8.6` / Milestones F1–F5 Complete Native `wilsonHaar4D` Campaign [Spatial-Slice `6+2` Congruence, Continuous 18-Neighbor Dobrushin–Poincaré, Finite-Box Tree-Gauge Zegarlinski Mixing, Asymptotic-Freedom $2^k$ Box-RG Physical Mass Cancellation, Exact `SU(3)` Haar Variance `1/18` + `~3×` Dobrushin Expansion to $\beta \le 0.165$, & Exact $\mathbb{T}^2$ Weyl Alcove Vandermonde Entropy Jacobian $|\Delta|^2$] + Stage 12A–12B [`4,681` Jobs, `981` Tier A = `961` Core + `20` Bridge, `128/128` CUDA] + Isolated CrossDomain Modules XCIV–XCVIII):** `4,681` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `6,789` full-environment audited theorems (**`981` Tier A** Native Gauge/Measure/Operator [`961` Pure-Gauge Core + `20` Reality-Bridge Observables, `+722` since Phase 2] | `621` Tier B Matrix/Real Analysis [`+0` drift] | `5,187` Tier C Scalar/Algebraic/Bool [`+0` drift]; `KernelCheck` scan `0` violations across `938` own `.lean` files), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCVIII` (`3,597` jobs, `10/10` capstones `0 sorryAx`), `65/65` governance pytest + `1/1` `Probe 551` pytest + **`128/128` CUDA 4D `SU(3)` lattice tests** (`src/ymmg/su3_lattice_4d.py` + **Milestones F1–F4** [`Probes 552–554`: `6+2` congruence OS positivity, `1/18` Dobrushin, tree-gauge Zegarlinski mixing, $2^k$ RG physical mass cancellation, `L = 6 -> 12` `82,944` links], plus **Milestone F5A** sharp `SU(3)` character floor $-\frac{1}{2} \le \chi_3(U) \le 1$ [attained at $\omega I_3$] tightening Georgii–Dobrushin to $\tanh(3\beta/4)$ [$\beta < 2/27$], exact real Haar variance $\int_{SU(3)} \chi_3(U)^2 dU = \frac{1}{18}$ & cross-covariance $\frac{1}{18}\chi_3(V_2 V_1^{-1})$, zero-Pinsker 6-staple tilted Gibbs TV bound $\le \frac{\beta e^{3\beta}}{2\sqrt{6}}$ via Jensen $Z_t \ge 1$ + FTC/AM-GM expanding unconditional 18-neighbor Dobrushin uniqueness **`~3×` to $\beta \le \frac{33}{200} = 0.165$**, and **Milestone F5B** exact $\mathbb{T}^2$ `SU(3)` Weyl alcove Vandermonde entropy Jacobian $|\Delta(\theta_1, \theta_2)|^2$ normalization `1`, exact Weyl-weighted variance `1/18` matching Haar, equilateral ceiling `27` at $(2\pi/3, -2\pi/3)$, & singular flat-Cartan entropic repulsion barrier $-\ln|\Delta|^2 \to +\infty$ + **`Probe 555`** [`ab01fb2c`] RTX A2000 GPU `250,000` Haar `SU(3)` & `100,000` eigenvalue audit [`Var_real = 0.055472` vs `1/18`, `18*TV_F5A(0.165) = 0.994550 < 1`, `P(|Delta|^2 < 0.05) = 0.00029`, `mean |Delta|^2 = 15.0086`]; `Probes 113–555`). **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` finite-$L$ Mathlib `wilsonHaar4D` Bochner equivalence witness-bound CLOSED; `TIER2-FLAG1B` continuum Fréchet/Minlos, `Flag 2` uniform-$L$ crossover gap ($\beta > 0.1656$) & `Flag 3` continuum $\mathbb{R}^4$ Wightman mass gap STRICTLY OPEN.**  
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
