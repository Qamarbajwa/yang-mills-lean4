# Yang–Mills and the Mass Gap — Local Research Repository

> **Zero-Axiom Pure-Gauge Lean 4 Blueprint (`YangMillsBlueprint` + `VerifyNoTraps v2.1`, `v8.8` / Milestones F1–F7 Complete Native `wilsonHaar4D` Campaign [Spatial-Slice `6+2` Congruence, Continuous 18-Neighbor Dobrushin–Poincaré, Finite-Box Tree-Gauge Zegarlinski Mixing, Asymptotic-Freedom $2^k$ Box-RG Physical Mass Cancellation, Exact `SU(3)` Haar Variance `1/18` + `~3×` Dobrushin Expansion to $\beta \le 0.165$, Exact $\mathbb{T}^2$ Weyl Vandermonde Entropy Jacobian $|\Delta|^2$, Universal `SU(N)` `1/(2N^2)` vs. `SU(2)` `1/4` vs. `G_2/F_4/E_8` Frobenius–Schur Crowding & Exact Dobrushin Ladder $9\sqrt{2(1+|\iota_\rho|)}\beta e^{3\beta} < d_\rho$, Exact `Z_t = 1` Sharpness, Weyl 4th-Moment `15`, Eigenvalue-Free Cayley–Hamilton Trace Discriminant $27-18|t|^2-|t|^4+8\operatorname{Re}(t^3)$, Intra-Slice $\Delta t = 0$ Spatial-Flow `OS3` Hinge Preservation vs. $\Delta t > 0$ Violation, & 3D/4D Matched Quadratic Flow Perimeter UV Cancellation] + Stage 12A–12B [`4,683` Jobs, `991` Tier A = `971` Core + `20` Bridge, `130/130` CUDA] + Isolated CrossDomain Modules XCIV–XCVIII):** `4,683` pure-$N_f=0$ Lake jobs PASS (`0 sorryAx`, incl. `EndStatement`), `6,809` full-environment audited theorems (**`991` Tier A** Native Gauge/Measure/Operator [`971` Pure-Gauge Core + `20` Reality-Bridge Observables, `+732` since Phase 2] | `621` Tier B Matrix/Real Analysis [`+0` drift] | `5,197` Tier C Scalar/Algebraic/Bool [`+0` drift, `0` `omega`]; `KernelCheck` scan `0` violations across `940` `YangMillsBlueprint` `.lean` files), `CrossDomainAnalogs.lean` partitioned cleanly for `Modules LXXVII–XCVIII` (`3,597` jobs, `10/10` capstones `0 sorryAx`), `65/65` governance pytest + `1/1` `Probe 551` pytest + **`130/130` CUDA 4D `SU(3)` lattice tests** (`src/ymmg/su3_lattice_4d.py` + **Milestones F1–F6** [`Probes 552–556`], plus **Milestone F7** & **`Probe 557`** [`8b60b6a4`, `377.1s` on RTX A2000]: `100k` Haar `SU(3)` Cayley–Hamilton trace discriminant `max_err = 6.60e-14` [`loop_err = 6.43e-14`, `197.5×` GPU speedup], `0.00e+00` $\Delta t = 0$ spatial RK3 `OS3` $\Theta$-commutation error, `160`-sweep `32 × (1 HB + 4 OR)` hot-vs-cold equilibrium check at `β=6.00` [`<P>`: `0.593955` vs `0.593042`, `|diff| = 0.000913`; `W_15(R=2): 11.33 vs 11.33`], matched-volume (`12^4 @ 6.00` `1.12 fm` vs `16^4 @ 6.28` `0.96 fm` + `12^4 @ 5.70` `2.05 fm`) 3D quadratic RK3 flow $\tau(R) = (c_0^2/6) R^2$ collapse on $R \ge 2$ beating fixed `APE-6` up to `36.0×` [`c_0 = 0.35`] and `19.7×` [`c_0 = 0.65`, `0.18 fm`: `3.98 vs 3.86`], extracting physical non-Abelian crossover scale **`R_phys^*(c_0 = 0.65) = 0.288 fm`**, plus segregated `12^4 @ 6.50, 6.80` femtovolume controls; `Probes 113–557`). **Tier 2 Clay Continuum Horizon Lock (`WitnessBoundSUN3Tier2HorizonLock true false false`): `TIER2-FLAG1A` finite-$L$ Mathlib `wilsonHaar4D` Bochner equivalence witness-bound CLOSED; `TIER2-FLAG1B` continuum Fréchet/Minlos, `Flag 2` uniform-$L$ crossover gap ($\beta > 0.1656$) & `Flag 3` continuum $\mathbb{R}^4$ Wightman mass gap STRICTLY OPEN.**  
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
