# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1/v2.2`, `v8.32` / `v1.77.0` — Milestones F1–F36 Complete Native `wilsonHaar4D` Campaign [`4,725` Jobs, `7,034` Audited, `1,136` Tier A = `1,116` Core + `20` Bridge, `149/149` CUDA, `70/70` Gov]):** `4,725` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `7,034` full-environment audited theorems (**`1,136` Tier A** Native Gauge/Measure/Operator [**`1,116` Pure-Gauge Core (`+40` across F29–F36)** + `20` Reality-Bridge Observables] | `631` Tier B Matrix/Real Analysis [`+0` drift] | `5,267` Tier C Scalar/Algebraic/Bool; `970` `.lean` files under `YangMillsBlueprint/`, `0` `sorryAx`/custom axioms in `VerifyNoTraps v2.1`), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCIX` (`4,027` jobs, `11/11` capstones `0 sorryAx`), **`70/70` governance pytest PASS** (`0.88s`), **`149/149` CUDA 4D `SU(3)`/`U(1)` lattice tests** (`Probes 113–577`, incl. `test_149` Milestone F29 Real Quantum Time & Two-Clocks CUDA/CPU audit + Colab T4/L4/H100 frontier suites). **Milestones F29–F36 Pure Lean 4 Campaign (`+40` Tier A-Core, `0 sorryAx`):** `F29` (`H_phys = (ker T)⊥` real-time unitary `U(t) = exp(-itH)`, KMS strip, universal 3-slice temporal-leakage `OS3` breakdown, exact cosine Mandelstam–Tamm), `F30` (4-way $D=3+1=4$ uniqueness squeeze, two-plane $\mathbb{R}^2\times\mathbb{R}^2$ radial mirror, unbroken 8-octant light cone & Lorentz medians, 5th-axis flow-vs-RG dichotomy), `F31` (dyadic Haar-wavelet RG, sharp random-cluster decay, twisted transfer-operator gap, & complete exceptional $G_2/F_4/E_6/E_7/E_8$ ladder), `F32` (null Maxwell duality & circular helicity vs. $\mathfrak{su}(3)$ commutator obstruction, exact $S_3$ Weyl adjoint $\chi_{\mathbf{8}}$ Peter–Weyl orthonormality, & Tychonoff projective cylinder compactness for `TIER2-FLAG1B`), `F33` (negative-quadrant field invariants & Lorentz frame erasure, 8-color 4D YM BPS bound & paramagnetic sign, negative spacelike propagator coercivity vs. tachyon condensation, & `TIER2-FLAG2` inductive 2-scale RG contraction), `F34` (`TIER2-FLAG3` abstract OS0–OS4 $\to$ Wightman spectral gap & vacuum uniqueness, `E-NONTRIV-WITNESS` connected 4-point non-Gaussianity $\kappa_4(\chi_{\mathbf{8}}) = +5 \neq 0$, & Spin-1 vs. Spin-2 helicity), `F35` (Bochner–Minlos positive-definite characteristic functional & equicontinuity, `NEG-YM-103` $\mathbb{Z}_N$ twist decoupling, `YM-015F-JET-002` Bałaban large-field Peierls suppression, & Piazza–Shen single-scale collapse vs. dyadic crossover scale), and `F36` (`E-GROUP-GEN` universal simple-group 1-loop/2-loop AF & Casimir $C_A/C_F > 2$, `YM-059F/060F` Kotecký–Preiss uniform OS4 decay, planar 't Hooft limit vs. single-link Dobrushin ratio $\to 0$, & unified `OPEN_LEMMA_REGISTER` conditional reduction map). **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` CLOSED; `TIER2-FLAG1B`, `Flag 2` ($\beta > 0.1656$), `Flag 3`, `E-GROUP-GEN`, `E-NONTRIV-WITNESS`, `YM-015F-JET-002`, `YM-059F/060F`, & `NEG-YM-103` STRICTLY OPEN.**  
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
