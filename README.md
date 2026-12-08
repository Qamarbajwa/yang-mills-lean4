# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1`, `v8.7` / Milestones F1–F6 Complete Native `wilsonHaar4D` Campaign [Spatial-Slice `6+2` Congruence, Continuous 18-Neighbor Dobrushin–Poincaré, Finite-Box Tree-Gauge Zegarlinski Mixing, Asymptotic-Freedom $2^k$ Box-RG Physical Mass Cancellation, Exact `SU(3)` Haar Variance `1/18` + `~3×` Dobrushin Expansion to $\beta \le 0.165$, Exact $\mathbb{T}^2$ Weyl Vandermonde Entropy Jacobian $|\Delta|^2$, Universal `SU(N)` `1/(2N^2)` vs. Pseudoreal `SU(2)` `1/4` vs. `G_2` `1/49` Crowding, Exact `Z_t = 1` $\mathbb{Z}_3$-Balanced Sharpness, & Exact Weyl 4th-Moment `E[|Δ|²] = 15` / `min(15, 27·TV)` Thermometer Bound] + Stage 12A–12B [`4,682` Jobs, `986` Tier A = `966` Core + `20` Bridge, `129/129` CUDA] + Isolated CrossDomain Modules XCIV–XCVIII):** `4,682` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `6,804` full-environment audited theorems (**`986` Tier A** Native Gauge/Measure/Operator [`966` Pure-Gauge Core + `20` Reality-Bridge Observables, `+727` since Phase 2] | `621` Tier B Matrix/Real Analysis [`+0` drift] | `5,197` Tier C Scalar/Algebraic/Bool [`0` handwritten drift]; `KernelCheck` scan `0` violations across `939` `YangMillsBlueprint` `.lean` files), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCVIII` (`3,597` jobs, `10/10` capstones `0 sorryAx`), `65/65` governance pytest + `1/1` `Probe 551` pytest + **`129/129` CUDA 4D `SU(3)` lattice tests** (`src/ymmg/su3_lattice_4d.py` + **Milestones F1–F5** [`Probes 552–555`: `6+2` congruence OS positivity, `1/18` → `0.165` Dobrushin expansion, tree-gauge Zegarlinski mixing, $2^k$ RG physical mass cancellation, exact `SU(3)` Haar variance `1/18`, & $\mathbb{T}^2$ Weyl Jacobian $|\Delta|^2$], plus **Milestone F6** universal `SUNGroup N` ($N \ge 3$) Haar variance $\frac{1}{2N^2}$ vs. pseudoreal `SU(2)` $\frac{1}{4}$ vs. `G_2` real 7-dim $\frac{1}{49}$ crowding ladder, large-$N$ zero-Pinsker Dobrushin threshold $9\sqrt{2}\beta e^{3\beta} < N$, exact `Z_t = 1` $\mathbb{Z}_3$-balanced 6-staple sharpness witness, exact Weyl 4th-moment Parseval identity $\int |\Delta|^4 = 90(2\pi)^2 \implies \mathbb{E}_{\mathrm{Weyl}}[|\Delta|^2] = 15$ (`0 < 6 < 15 < 27`) with sharp $|\mathbb{E}_\rho[|\Delta|^2] - 15| \le \min(15, 27\,\mathrm{TV})$, & **`Probe 556`** [`08f25f65`] RTX A2000 GPU `100k` `SU(2..6)` Haar + `12^4` (`82,944` links, `40` sweeps) bare vs. $\Delta t=0$ spatially APE-smeared ($6\times, \alpha=0.50$) Weyl `15`-thermometer anti-UV-artifact control [`R=3` bare `14.77` vs. smeared `2.62` at `β=6.80` (`+12.15` UV split in `0.38 fm` femtovolume) vs. smeared `10.27` at `β=5.70` (`2.05 fm` IR confining box), plus cold flat-Cartan `U=I_3` escape]; `Probes 113–556`). **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` finite-$L$ Mathlib `wilsonHaar4D` Bochner equivalence witness-bound CLOSED; `TIER2-FLAG1B` continuum Fréchet/Minlos, `Flag 2` uniform-$L$ crossover gap ($\beta > 0.1656$) & `Flag 3` continuum $\mathbb{R}^4$ Wightman mass gap STRICTLY OPEN.**  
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
