# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1/v2.2`, `v8.18` / `v1.63.0` — Milestones F1–F17 Complete Native `wilsonHaar4D` Campaign + Stage 12A–12B [`4,705` Jobs, `1,055` Tier A = **`1,035` Core** + `20` Bridge, `138/138` CUDA] + Compiled Mesh-to-Boolean & Quantum Computation Monographs):** `4,705` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `6,873` full-environment audited theorems (**`1,055` Tier A** Native Gauge/Measure/Operator [**`1,035` Pure-Gauge Core (`+5` in F17)** + `20` Reality-Bridge Observables, `+796` since Phase 2] | `621` Tier B Matrix/Real Analysis [`+0` drift] | `5,197` Tier C Scalar/Algebraic/Bool [`+0` drift, `0` `omega`]; `KernelCheck` scan `0` violations across `950` `YangMillsBlueprint` `.lean` files), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCIX` (`4,027` jobs, `11/11` capstones `0 sorryAx`), `65/65` governance pytest + `1/1` `Probe 551` pytest + **`138/138` CUDA 4D `SU(3)`/`U(1)` lattice tests** (`Probes 113–564`, **`Probe 564`** [`70232b46`, `PeakAlloc = 25.91 MB < 600 MB`, `ALL_PASS = True`: chordal `S³` Haar `50/50` + Weyl `(0.25, 0.125)`, `SU(3)` calibrated `Δβ_eff < 0` vs. `U(1)` Coulomb stall, and `W_8/W_3` Casimir ratios `2.1465..2.1056`]), compiled pipeline monographs `paper/MESH_TO_BOOLEAN_UNIFIED_PIPELINE_MONOGRAPH.pdf` & `paper/QUANTUM_COMPUTATION_UNIFIED_PIPELINE_MONOGRAPH.pdf`, plus 7-tab `docs/SUN_OPTICS_PLASMA_YANG_MILLS_ATLAS_PRESENTATION.html` (with EXPEED 6 Z30 Tab 6 + Tab 7 chordal Haar / dimension squeeze). **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` CLOSED; `TIER2-FLAG1B`, `Flag 2` ($\beta > 0.1656$), & `Flag 3` STRICTLY OPEN.**  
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
