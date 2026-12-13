# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1/v2.2`, `v1.82.0+` — Milestones F1–F44 Complete Native `wilsonHaar4D` Campaign [`4,731` Jobs, `7,101` Audited, `1,162` Tier A = `1,142` Core + `20` Bridge, `639` Tier B, `5,300` Tier C, `978` `.lean` files, `151/151` CUDA, `70/70` Gov]):** `4,731` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement` & `F39`–`F42` explicit `auditedTheorems`), `7,101` full-environment audited theorems (**`1,162` Tier A** Native Gauge/Measure/Operator [**`1,142` Pure-Gauge Core** + `20` Reality-Bridge Observables] | `639` Tier B Matrix/Real Analysis | `5,300` Tier C Scalar/Algebraic/Bool; `978` `.lean` files under `YangMillsBlueprint/`, `0` `sorryAx`/custom axioms in `VerifyNoTraps v2.1`), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCIX` (`4,027` jobs, `11/11` capstones `0 sorryAx`), **`70/70` governance pytest PASS**, **`151/151` CUDA 4D `SU(3)`/`SU(2)`/`U(1)`/`O(3)` lattice tests** (`Probes 113–581`, incl. `test_150` / `Probe 578` `7/7` PASS & `test_151` / `Probe 579` Milestone `F41` `8/8` RTX A2000 GPU gates PASS). **Highlights (`F37`–`F44`):** `F37`–`F38` prove unconditional interacting 4D `SU(3)`/`SU(2)` non-Gaussianity and the `SU(2) ≅ S³` Weyl integration pushforward directly on Mathlib's `haarMeasure ⊤`; `F39`–`F41` port Continuity-Resolution Engines E4–E6 (dense character globalization Cauchy–Schwarz, patched compact unique-cluster full `Tendsto`, Chebyshev-weighted spatial multi-scale stability, & log-Weyl repulsion); `F42` certifies exact `SO(3)`/`SO(3,1)`/`SO(4)` quadratic & donut orthonormal frames + the `SU(3)` $120^\circ \to 90^\circ$ Cartan–Killing bridge; `F43`–`F44` extend Gram–Schur/Krein positivity and Stages 1–4 crossover handoff. **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` CLOSED; `TIER2-FLAG1B`, `Flag 2` ($\beta > 0.1656$), `Flag 3`, `E-GROUP-GEN`, `E-NONTRIV-WITNESS`, `YM-015F-JET-002`, `YM-059F/060F`, & `NEG-YM-103` STRICTLY OPEN.**  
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
