# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1`, `v8.9` / `1,000` TOTAL TIER A LANDMARK — Milestones F1–F8 Complete Native `wilsonHaar4D` Campaign + Stage 12A–12B [`4,684` Jobs, `1,000` Tier A = `980` Core + `20` Bridge, `131/131` CUDA] + Isolated CrossDomain Modules XCIV–XCVIII):** `4,684` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `6,818` full-environment audited theorems (**`1,000` Tier A** Native Gauge/Measure/Operator [`980` Pure-Gauge Core + `20` Reality-Bridge Observables, `+741` since Phase 2] | `621` Tier B Matrix/Real Analysis [`+0` drift] | `5,197` Tier C Scalar/Algebraic/Bool [`+0` drift, `0` `omega`]; `KernelCheck` scan `0` violations across `941` `YangMillsBlueprint` `.lean` files), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCVIII` (`3,597` jobs, `10/10` capstones `0 sorryAx`), `65/65` governance pytest + `1/1` `Probe 551` pytest + **`131/131` CUDA 4D `SU(3)` lattice tests** (`src/ymmg/su3_lattice_4d.py` + **Milestones F1–F7** [`Probes 552–557`], plus **Milestone F8** [`+9` Tier A-Core: classical hard-core/antiferromagnet `OS3` transfer negativity vs. Wilson positivity, Casimir femtovolume freezing margin, `< 10⁻¹²` quarter-box $R/L \le 1/4$ periodic back-wall echo suppression, scheme-invariant aperture ratio $c_2/c_1$, algebraic $0 \le D(t) \le 27$ & zero locus, Kostant–Coxeter heat-bath ratios across all classical & 5 exceptional groups, complete 7-group Frobenius–Schur Dobrushin ladder `E_8..SU(2)` incl. `E_6, E_7`, & large-$N$ logarithmic Dobrushin ceiling $\beta < \frac{1}{3}\ln N$ vs. 't Hooft $O(N^2)$] & **`Probe 558`** [`28ae348d`, `212.9s` on RTX A2000]: same-$\beta=6.00$ `160`-sweep HB+OR `12^4` vs `16^4` echo isolation [`R=2,3` quarter-box `|diff| = 0.04–0.17` vs `R=6` half-box `|diff| = 1.42`], strict quarter-box $R/L \le 1/4$ dual-aperture collapse [`c_1=0.50` `0.18 fm` spread `0.18`; `c_2=0.65` echo-free `R_phys^*(0.65) = 0.3056 fm`], & all 7 Frobenius–Schur roots `0.0859..0.9069`; `Probes 113–558`). **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` finite-$L$ Mathlib `wilsonHaar4D` Bochner equivalence witness-bound CLOSED; `TIER2-FLAG1B` continuum Fréchet/Minlos, `Flag 2` uniform-$L$ crossover gap ($\beta > 0.1656$) & `Flag 3` continuum $\mathbb{R}^4$ Wightman mass gap STRICTLY OPEN.**  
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
