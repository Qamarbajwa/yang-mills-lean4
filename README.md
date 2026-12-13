# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1/v2.2`, `v8.33` / `v1.78.0` — Milestones F1–F38 Complete Native `wilsonHaar4D` Campaign [`4,727` Jobs, `7,044` Audited, `1,146` Tier A = `1,126` Core + `20` Bridge, `150/150` CUDA, `70/70` Gov]):** `4,727` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `7,044` full-environment audited theorems (**`1,146` Tier A** Native Gauge/Measure/Operator [**`1,126` Pure-Gauge Core (`+50` across F29–F38)** + `20` Reality-Bridge Observables] | `631` Tier B Matrix/Real Analysis [`+0` drift] | `5,267` Tier C Scalar/Algebraic/Bool; `972` `.lean` files under `YangMillsBlueprint/`, `0` `sorryAx`/custom axioms in `VerifyNoTraps v2.1`), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCIX` (`4,027` jobs, `11/11` capstones `0 sorryAx`), **`70/70` governance pytest PASS** (`0.94s`), **`150/150` CUDA 4D `SU(3)`/`SU(2)`/`U(1)`/`O(3)` lattice tests** (`Probes 113–578`, incl. `test_149` Milestone F29 Real Quantum Time & `test_150` / `Probe 578` Wall #1 Crossover Desert stress test `7/7` GPU gates PASS). **Unconditional Non-Circular Landmarks (`F37`–`F38`, `+10` Tier A-Core, `0` free hypotheses, `0 sorryAx`):** `F37` proves **unconditional interacting non-Gaussianity** directly on Mathlib's untruncated 4D `SU(3)` Gibbs measure `wilsonExpect4D L (SUNGroup 3)` (exact `SU(3)` Haar baryon cubic moment `1/108` via `det U = 1`, 4D plaquette Fubini marginalization for `L ≥ 2`, `96 L⁴ β` Lipschitz bound, & `κ₃(β) > 1/216 > 0` for `0 ≤ β < 1 / (124416 L⁴)`); `F38` closes a genuine Mathlib Lie-group integration seam by proving the **unconditional `SU(2) ≅ S³` Weyl integration pushforward** `∫ U, f(sunChar 2 U) ∂μ_SU2 = (2/π) ∫₀^π f(cos θ) sin² θ dθ` for every continuous `f : ℝ → ℝ` (via 4D Gaussian pushforward + `|det T_V| = 1` + Haar uniqueness + 3× `polarCoord`), exact moments `0, 1/4, 0, 1/8` (`κ₄(0) = -1/16`), and **unconditional interacting 4-point negative kurtosis `κ₄(β) < -1/32 < 0`** directly on `wilsonExpect4D L (SUNGroup 2)` for `0 ≤ β < 1 / (16384 L⁴)`. **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` CLOSED; `TIER2-FLAG1B`, `Flag 2` ($\beta > 0.1656$), `Flag 3`, `E-GROUP-GEN`, `E-NONTRIV-WITNESS`, `YM-015F-JET-002`, `YM-059F/060F`, & `NEG-YM-103` STRICTLY OPEN.**  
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
