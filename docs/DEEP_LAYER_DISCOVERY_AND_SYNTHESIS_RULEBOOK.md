# Deep-Layer Recursive Discovery, Falsification & Synthesis Protocol

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

> **Purpose:** No single monolithic technique closes 4D $\mathrm{SU}(3)$ Yang–Mills (`FLAG1B`, `FLAG2`, `FLAG3`). This protocol governs an iterative, multi-layer mathematical drill-down and recombination engine executable by **any model tier (including fast/medium models such as Neon and high-reasoning models such as Carbon)** until every targeted branch reaches **verified bedrock mathematics** or an **explicit, machine-checked relative counterexample**.

---

## 1. Epistemic Constitution & Non-Negotiable Regulations (Rules R1–R12)

1. **R1 — Strict Three-Tier Epistemic Firewall (Global Rule 3):**
   - **Tier 1A (`verified-finite`):** Unconditional finite-dimensional matrix/Lie/Bochner identities, finite-$L$ lattice theorems (`0 sorryAx`), and SHA-256 GPU probe receipts.
   - **Tier 1B (`verified-projective-limit`):** Projective/dyadic envelope bounds with `0` free defect binders.
   - **No-Go (`verified-counterexample`):** Explicit proof (`∃ ..., ¬ ...` in Lean 4 + GPU numerical witness) that a proposed inequality, RG map, or positivity hypothesis **fails**.
   - **Tier 2 (`STRICTLY OPEN`):** All Clay Millennium Horizons (`FLAG1B`, `FLAG2`, `FLAG3`) remain **strictly OPEN** (`WitnessBoundSUN3Tier2HorizonLock true false false`). **Never** flip any `false` flag in `WitnessBoundSUN3Tier2HorizonLock` unless every conditional hypothesis has been discharged unconditionally and verified by `VerifyNoTraps.lean`.
2. **R2 — Zero Context Bloat (Global Rules 1 & 2):**
   - Never read raw `.jsonl` transcripts or `99_Raw_Discussions/`.
   - Query the deterministic CLI (`python scripts/deep_layer_discovery_engine.py --next`) instead of loading massive histories.
3. **R3 — Attribution & Terminology Lock (Global Rule 4):**
   - Every Python script, JSON receipt, and Lean 4 module header MUST carry:
     `Author: Qamar Munawer` and `Methodology note: ai is being used as a tool.`
   - Never include any institution, city, email, or legacy `Rosetta` terminology.
4. **R4 — Falsify on GPU First, Formalize in Lean 4 Second:**
   - Before spending tokens proving a Layer-$k$ sub-claim in Lean 4, run a `< 45s` RTX A2000 CUDA falsification probe (`C:\Users\arqam\AppData\Local\Programs\Python\Python313\python.exe`).
   - Let reality decide whether the sub-claim **holds globally**, **holds on a restricted regime (`PARTIAL`)**, or **breaks (`COUNTEREXAMPLE`)**.
5. **R5 — Every Broken Idea Becomes a Permanent Lean 4 No-Go Theorem:**
   - When a candidate inequality breaks on GPU, do **not** discard it silently. Formalize the exact algebraic/analytic counterexample (`∃ ..., ¬ ...`) in Lean 4 and record the node as `BROKEN_COUNTEREXAMPLE` in `deep_layer_discovery_dag.json` so no future model ever retries that dead end.
6. **R6 — Every Partial Discovery Spawns Its Exact Remainder Child Nodes (`depth + 1`):**
   - Whenever a theorem holds only under an extra hypothesis $H_{\mathrm{rem}}$ (e.g., $\kappa < c_0$, $\beta < 3/2$, stride $b \ge b_*$), record the theorem as `PARTIAL_DISCOVERY` and immediately spawn at least one child leaf at `depth + 1` targeting $H_{\mathrm{rem}}$ (either proving $H_{\mathrm{rem}}$ on a concrete sub-mechanism or finding where $H_{\mathrm{rem}}$ breaks).
7. **R7 — Lean 4.35.0 Compiler & Windows `MAX_PATH` Safety Rules (Critical for Neon):**
   - **Filename length:** Every `.lean` filename inside `YangMillsBlueprint/PhysicalMechanism/` MUST be **`≤ 68` characters** (e.g., `Native4DMilestoneF53SpatialSmearingNoGoAndStrideRGBridge.lean`) so `.olean` paths never hit Windows Error `4058` (`MAX_PATH`).
   - **Forbidden tactics/constructs:** Zero `sorry`, zero `axiom`, zero `opaque`, zero standalone `def`s in milestone files (inline via `let` inside theorem statements), zero `omega`, zero `field_simp`, zero `abel`, zero `group`.
   - **Deprecated tactics to avoid:** Use `lt_of_not_ge` instead of `push_neg`; use `simp only [↓reduceIte]` instead of `if_pos`/`if_neg`; use `Matrix.conjTranspose` (`Mᴴ`) instead of `star M` on concrete `Matrix (Fin n) (Fin n) ℂ` to avoid `isDefEq` 200k-heartbeat timeouts; never name a variable `λ_...` (`λ` is a Lean keyword — use `lam_...`).
8. **R8 — Mandatory Registration & 3-Target Build Gate:**
   - Register every new Lean module in both `YangMillsBlueprint.lean` (`import`) and `YangMillsBlueprint/VerifyNoTraps.lean` (`import` + 5 `#print axioms` lines).
   - Run `lake build <NewModule> YangMillsBlueprint YangMillsBlueprint.VerifyNoTraps` (max 4 targets per command) and verify exit code `0` and axioms strictly `[propext, Classical.choice, Quot.sound]`.
9. **R9 — Mandatory Governance `pytest` Gate:**
   - Run `.\.venv\Scripts\python.exe -m pytest tests\test_source_jet_finite_certificates.py -q` after every Lean build and confirm `100%` pass (`0` Tier B/C drift).
10. **R10 — Hardware-Gated DAG Recording:**
    - Record node completion ONLY through `python scripts/deep_layer_discovery_engine.py --record ...`, which programmatically verifies that the `.olean` artifact, GPU receipt JSON (`"status": "PASS"`), and SHA-256 hash exist on disk.
11. **R11 — Selective Git Staging & Deferred Monograph Lock:**
    - Stage ONLY the exact verified files of the current cycle (`git add <file1> <file2> ...`; **never** `git add .` or `git add -A`). Never modify `.tex` or `.pdf` files in `paper/`.
12. **R12 — Mandatory Obsidian Central Brain Sync (Global Rule 6):**
    - End every completed cycle by running:
      `C:\Users\arqam\AppData\Local\Programs\Python\Python313\python.exe "D:\Comfy UI\idea memory\obsidian brains\big picture\scripts\sort_and_sync_obsidian_central_brain.py"`.

---

## 2. Deterministic 6-Step Execution Loop (For Neon / Any Autonomous Model)

Execute one atomic node per cycle using this exact loop:

```powershell
# STEP 1: Fetch the next atomic leaf (or synthesis bridge) & collision-free filenames
C:\Users\arqam\AppData\Local\Programs\Python\Python313\python.exe scripts\deep_layer_discovery_engine.py --next

# STEP 2: Write & run the RTX A2000 GPU falsification/discovery probe (< 45s)
C:\Users\arqam\AppData\Local\Programs\Python\Python313\python.exe scripts\<assigned_probe>.py

# STEP 3: Write the Lean 4 Milestone module (<= 68 char filename, 5 theorems:
#         formalizing FULL bedrock, PARTIAL discovery + remainder seam, and/or BROKEN no-go counterexample),
#         register in YangMillsBlueprint.lean & VerifyNoTraps.lean, and build:
Set-Location "formal\yang_mills_blueprint"
lake build YangMillsBlueprint.PhysicalMechanism.<AssignedModule> YangMillsBlueprint YangMillsBlueprint.VerifyNoTraps
Set-Location "..\.."

# STEP 4: Run governance pytest
.\.venv\Scripts\python.exe -m pytest tests\test_source_jet_finite_certificates.py -q

# STEP 5: Record verified outcome in the DAG (using flat PowerShell-5.1-safe --spawn-child-* flags if PARTIAL) & check synthesis plan
C:\Users\arqam\AppData\Local\Programs\Python\Python313\python.exe scripts\deep_layer_discovery_engine.py --record --node-id <ID> --outcome <FULL_BEDROCK|PARTIAL_DISCOVERY|BROKEN_COUNTEREXAMPLE> --lean-module <AssignedModule> --probe-receipt scripts/<assigned_receipt>.json --refutes-seam "<dead_end_tag_if_any>" --summary "<concise finding>" --spawn-child-id "<L4-ID>" --spawn-child-title "<Remainder Title>" --spawn-child-hypothesis "<Exact remainder to test>" --spawn-child-slug "<ShortLeanSlug>" --spawn-child-probe-slug "<probe_slug_gpu>" --spawn-child-provides "<seam_tag>"
C:\Users\arqam\AppData\Local\Programs\Python\Python313\python.exe scripts\deep_layer_discovery_engine.py --plan-synthesis

# STEP 6: Selective git commit + Obsidian Central Brain sync
git add <exact_files_only>
git commit -m "<Milestone + Probe summary>"
C:\Users\arqam\AppData\Local\Programs\Python\Python313\python.exe "D:\Comfy UI\idea memory\obsidian brains\big picture\scripts\sort_and_sync_obsidian_central_brain.py"
```

---

## 3. Recombination & Synthesis Phase (How Partial + Full + Broken Pieces Combine)

Every node in `scripts/deep_layer_discovery_dag.json` carries typed **input hypotheses (`requires_seams`)**, **output guarantees (`provides_seams`)**, and **pruning walls (`refutes_seams`)**:
1. **Pruning:** Any synthesis candidate relying on a `refutes_seams` tag from a `BROKEN_COUNTEREXAMPLE` node (e.g., `griffiths_ferromagnetic_monotonicity`, `temporal_3slice_os3`, `global_volume_subtraction`, `undecimated_bare_gershgorin`) is **automatically eliminated**.
2. **Chaining:** Two `PARTIAL_DISCOVERY` / `FULL_BEDROCK` nodes chain when Node A's `provides_seams` discharges Node B's `requires_seams` (for example: `spatial_delta_t_zero_smearing` [`L2-F1`] + `stride_b_decimation_contraction` [`L3-N1`] $\to$ feeds `block_gershgorin_uniform_coercivity` [`L2-F3`]).
3. **Termination Condition:** Along every root-to-leaf path, drill down until either:
   - All `requires_seams` of a Synthesis Bridge are discharged by `FULL_BEDROCK` theorems (yielding an unconditional formal proof of that target theorem), **OR**
   - Every admissible repair of a required seam hits a `BROKEN_COUNTEREXAMPLE` no-go theorem (yielding a machine-checked **relative counterexample** proving that specific class of mechanisms cannot close the horizon).
