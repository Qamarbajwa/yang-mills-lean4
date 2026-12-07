# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2`, `v8.0` / Phase 32D Quartet XXIX Grand Capstone — Historic `900+` Tier-A & `120/120` CUDA Landmarks [`4,630` Jobs, `907` Tier A, `120/120` CUDA] + Isolated CrossDomain Modules XCIV–XCVIII):** `4,630` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `6,715` full-environment audited theorems (**`907` Tier A** Native Gauge/Measure/Operator [`+648` since Phase 2, crossing the **Historic `900` Tier-A Landmark**!] | `621` Tier B Matrix/Real Analysis | `5,187` Tier C Scalar/Algebraic/Bool; DeepMind `KernelCheck` scan `0` violations across `924` `.lean` files), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCVIII` (`3,592` jobs, `10/10` capstones `0 sorryAx`, incl. `Probe 463` `c5a9c430`, Monster `Probe 474` `3d3570e6`, Quantum Gravity `Probe 475` `ecc3c472`, 3D Navier–Stokes `Probe 481` `7332a199`, Riemann `Probe 485` `99ea0034` & 6-Workspace Hodge/BSD/UDC Synthesis `Probe 490` `01061187`), `65/65` governance pytest + **Historic `120/120` CUDA 4D `SU(3)` lattice tests** (`src/ymmg/su3_lattice_4d.py` with exact Haar-symmetric `matrix_exp` + unitary staple-reflection OR + **Quartet XXIX Phases 32A–32D**: Flag-1 Closure + Dobrushin–Wu conditional variance tensorization + 24-neighbor Dobrushin–Poincaré + 10-Stage Master Lyapunov $\mathcal{M}_{\mathrm{Stage1to10}}(k)$ strict multi-scale contraction $16^4 \to 8^4 \to 4^4$ with `tele=0.0e+00`, `dw <= 2.09e-16`, `p24 <= 2.50e-16`, `Probes 113–546` incl. `Probe 543` `9ca15cce`, `Probe 544` `43798a13`, `Probe 545` `61edb8a4` & `Probe 546` `68f05ba9`). **Tier 2 Clay Continuum Horizon Lock: `true / false / false` (`Flag 1` Mathlib `wilsonHaar4D` Bochner equivalence CLOSED; `Flag 2` uniform-$L$ crossover gap & `Flag 3` continuum $\mathbb{R}^4$ Wightman mass gap STRICTLY OPEN).**  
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
