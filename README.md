# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2`, `v7.5` / Phase 29D Quartet XXVI Grand Capstone [`4,618` Jobs, `847` Tier A, `108/108` CUDA] + Isolated CrossDomain Modules XCIV–XCVIII):** `4,618` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`), `6,655` full-environment audited theorems (**`847` Tier A** Native Gauge/Measure/Operator [`+588` since Phase 2] | `621` Tier B Matrix/Real Analysis | `5,187` Tier C Scalar/Algebraic/Bool), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCVIII` (`3,592` jobs, `10/10` capstones `0 sorryAx`, incl. `Probe 463` `c5a9c430`, Monster `Probe 474` `3d3570e6`, Quantum Gravity `Probe 475` `ecc3c472`, 3D Navier–Stokes `Probe 481` `7332a199`, Riemann `Probe 485` `99ea0034` & 6-Workspace Hodge/BSD/UDC Synthesis `Probe 490` `01061187`), `65/65` governance pytest + **`108/108` CUDA 4D `SU(3)` lattice tests** (`src/ymmg/su3_lattice_4d.py` with exact Haar-symmetric `matrix_exp` + unitary staple-reflection OR + Phase 29A–29D Quartet XXVI Grand Capstone: parameter-free two-configuration Ginibre replica Gibbs variance identity, replica $2\times 2$ Osterwalder–Schrader Gram Binet–Cauchy positivity `bc <= 3.91e-16`, relative Bogomol'nyi topological bound & 3-plane Lagrange–Gram `gram <= 1.89e-16` & 7-Stage Master Lyapunov $\mathcal{M}_{\mathrm{Stage1to7}}: 0.9190\text{–}1.4303 \to 0.1658\text{–}0.3137 \to 0.0192\text{–}0.0336$ [`tele <= 2.2e-16`], `Probes 113–534` incl. Historic `Probe 500` `05231a6f`, `Probe 526` `7a2dedbc`, `Probe 530` `ada976d2` & `Probe 534` `fa21d146`). **Tier 2 Clay Continuum Horizon Lock: `false / false / false` (STRICTLY OPEN).**  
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
