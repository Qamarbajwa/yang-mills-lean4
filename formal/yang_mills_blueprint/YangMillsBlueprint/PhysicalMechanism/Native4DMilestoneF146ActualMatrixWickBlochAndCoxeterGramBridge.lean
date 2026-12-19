/-
# Milestone F146 (Tier A-Bridge): Actual Matrix Proofs for Wick Rotation, Bloch Purity & Coxeter 3x3 / 4x4 Gram Pivots

* **Author:** Qamar Munawer
* **Date:** 2026-12-20
* **Methodology note:** ai is being used as a tool.
* **Patent status:** Patent pending notice.
* **Epistemic boundary:** Classified explicitly as **`Tier A-Bridge`** (NOT `Tier A-Core pure SU(3) gauge`). All Clay Tier 2 continuum existence, uniform IR mass gap across the crossover (`FLAG2`), and Wightman reconstruction (`FLAG3`) flags remain strictly `false` (`WitnessBoundSUN3Tier2HorizonLock true false false`).

Every theorem constructs **actual Lean 4 `Matrix` objects** (zero scalar-only `ring` proxies):
1. `su2_wick_rotation_actual_matrix_4d`: Constructs `U(i*t, x, y, z) : Matrix (Fin 2) (Fin 2) ℂ` and `X₂(t, x, y, z) : Matrix (Fin 2) (Fin 2) ℂ`, proves exact matrix equality `U = Complex.I • X₂` and exact determinant sign flip `(Complex.I • X₂).det = -X₂.det` (so `det U = 1` maps to `det X₂ = -1`, NOT `0`).
2. `bloch_density_actual_matrix_purity_eq_one_minus_two_det_4d`: Constructs `ρ = (1/2) • (I₂ + bx σ_x + by σ_y + bz σ_z) : Matrix (Fin 2) (Fin 2) ℂ`, proves `Matrix.trace ρ = 1` and `Matrix.trace (ρ * ρ) = 1 - 2 * ρ.det`.
3. `coxeter_3x3_gram_actual_matrix_det_and_schur_4d`: Constructs `G(c) : Matrix (Fin 3) (Fin 3) ℝ` (`1` on diagonal, `-c` off-diagonal), proves `G.det = (1 + c)^2 * (1 - 2*c)`, exact Schur pivot `(1 - c) * (1 - 2*c^2/(1 - c)) = (1 - 2*c) * (1 + c)` for `c ≠ 1`, and exact zero crossing at `c = 1/2`.
4. `coxeter_4x4_gram_actual_matrix_det_and_600_cell_4d`: Constructs `G₄(c) : Matrix (Fin 4) (Fin 4) ℝ`, proves `G₄.det = (1 + c)^3 * (1 - 3*c)` and the exact 600-cell Schur-pivot lock `4 * G₄.det = G₃.det` whenever `4*c^2 + 2*c - 1 = 0`.
5. `milestone_f146_actual_matrix_bridge_capstone_4d`: Unified `F146` `Tier A-Bridge` capstone preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Basic.Complex.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FinCases
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF11BianchiCollarRemainderSinkDimensionalObstructionAndBlisterBridge

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF146ActualMatrixWickBlochAndCoxeterGramBridge

open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Theorem 1 (Tier A-Bridge, actual `Matrix (Fin 2) (Fin 2) ℂ`):
    Wick rotation `w = i*t` gives exact matrix equality `U(i*t, x, y, z) = i • X₂(t, x, y, z)`
    and exact determinant sign flip `det(i • X₂) = -det(X₂)`, so `det U = 1 ↔ det X₂ = -1`. -/
theorem su2_wick_rotation_actual_matrix_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (t x y z : ℂ) (hβ : 0 ≤ β) :
    let U : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => Complex.I * t + Complex.I * z
        | 0, 1 => y + Complex.I * x
        | 1, 0 => -y + Complex.I * x
        | 1, 1 => Complex.I * t - Complex.I * z
    let X2 : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => t + z
        | 0, 1 => x - Complex.I * y
        | 1, 0 => x + Complex.I * y
        | 1, 1 => t - z
    (U = Complex.I • X2) ∧
    (U.det = -X2.det) ∧
    (X2.det = t ^ 2 - x ^ 2 - y ^ 2 - z ^ 2) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro U X2
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hmat : U = Complex.I • X2 := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [U, X2] <;> ring_nf <;> simp [Complex.I_sq]
  have hdet_x2 : X2.det = t ^ 2 - x ^ 2 - y ^ 2 - z ^ 2 := by
    simp [Matrix.det_fin_two, X2]
    ring_nf
    simp [Complex.I_sq]
    ring
  have hdet_u : U.det = -X2.det := by
    rw [hmat, Matrix.det_fin_two, Matrix.det_fin_two]
    simp [X2]
    ring_nf
    simp [Complex.I_sq]
    ring
  exact ⟨hmat, hdet_u, hdet_x2, hZ.2.2.2.2⟩

/-- Theorem 2 (Tier A-Bridge, actual `Matrix (Fin 2) (Fin 2) ℂ`):
    For the normalized qubit density matrix `ρ = (1/2) • (I₂ + bx σ_x + by σ_y + bz σ_z)`,
    `trace ρ = 1` and `trace (ρ * ρ) = 1 - 2 * det ρ`. -/
theorem bloch_density_actual_matrix_purity_eq_one_minus_two_det_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (bx by_ bz : ℂ) (hβ : 0 ≤ β) :
    let rho : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => (1 + bz) / 2
        | 0, 1 => (bx - Complex.I * by_) / 2
        | 1, 0 => (bx + Complex.I * by_) / 2
        | 1, 1 => (1 - bz) / 2
    (Matrix.trace rho = 1) ∧
    (Matrix.trace (rho * rho) = 1 - 2 * rho.det) ∧
    (rho.det = (1 - (bx ^ 2 + by_ ^ 2 + bz ^ 2)) / 4) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro rho
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have htr : Matrix.trace rho = 1 := by
    simp [Matrix.trace, Fin.sum_univ_two, rho]
    ring
  have hdet : rho.det = (1 - (bx ^ 2 + by_ ^ 2 + bz ^ 2)) / 4 := by
    simp [Matrix.det_fin_two, rho]
    ring_nf
    simp [Complex.I_sq]
    ring
  have hpurity : Matrix.trace (rho * rho) = 1 - 2 * rho.det := by
    rw [hdet]
    simp [Matrix.trace, Matrix.mul_apply, Fin.sum_univ_two, rho]
    ring_nf
    simp [Complex.I_sq]
    ring
  exact ⟨htr, hpurity, hdet, hZ.2.2.2.2⟩

/-- Theorem 3 (Tier A-Bridge, actual `Matrix (Fin 3) (Fin 3) ℝ`):
    Coxeter 3-mirror Gram matrix `G(c)` (`1` on diagonal, `-c` off-diagonal) satisfies
    `G.det = (1 + c)^2 * (1 - 2*c)`, exact Schur pivot `(1 - c) * S₃ = (1 - 2*c) * (1 + c)`
    for `c ≠ 1`, and exact zero crossing at `c = 1/2` (`60°` flat `SU(3)` `A₂` alcove). -/
theorem coxeter_3x3_gram_actual_matrix_det_and_schur_4d
    (L_lat : ℕ) [NeZero L_lat] (β c : ℝ) (hβ : 0 ≤ β) (hc : c ≠ 1) :
    let G3 : Matrix (Fin 3) (Fin 3) ℝ :=
      Matrix.of fun i j => if i = j then 1 else -c
    (G3.det = (1 + c) ^ 2 * (1 - 2 * c)) ∧
    ((1 - c) * (1 - 2 * c ^ 2 / (1 - c)) = (1 - 2 * c) * (1 + c)) ∧
    (c = 1 / 2 → G3.det = 0) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro G3
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hdet : G3.det = (1 + c) ^ 2 * (1 - 2 * c) := by
    simp [Matrix.det_fin_three, G3]
    ring
  have hschur : (1 - c) * (1 - 2 * c ^ 2 / (1 - c)) = (1 - 2 * c) * (1 + c) := by
    have hne : 1 - c ≠ 0 := sub_ne_zero.mpr hc.symm
    have hdiv : (1 - c) * (2 * c ^ 2 / (1 - c)) = 2 * c ^ 2 := mul_div_cancel₀ (2 * c ^ 2) hne
    linarith
  have hzero : c = 1 / 2 → G3.det = 0 := by
    intro hhalf
    rw [hdet, hhalf]
    norm_num
  exact ⟨hdet, hschur, hzero, hZ.2.2.2.2⟩

/-- Theorem 4 (Tier A-Bridge, actual `Matrix (Fin 4) (Fin 4) ℝ`):
    Coxeter 4-mirror Gram matrix `G₄(c)` satisfies `G₄.det = (1 + c)^3 * (1 - 3*c)` and
    the exact 600-cell Schur-pivot lock `4 * G₄.det = G₃.det` whenever `4*c^2 + 2*c - 1 = 0`. -/
theorem coxeter_4x4_gram_actual_matrix_det_and_600_cell_4d
    (L_lat : ℕ) [NeZero L_lat] (β c : ℝ) (hβ : 0 ≤ β) :
    let G4 : Matrix (Fin 4) (Fin 4) ℝ :=
      Matrix.of fun i j => if i = j then 1 else -c
    let G3 : Matrix (Fin 3) (Fin 3) ℝ :=
      Matrix.of fun i j => if i = j then 1 else -c
    (G4.det = (1 + c) ^ 3 * (1 - 3 * c)) ∧
    (4 * c ^ 2 + 2 * c - 1 = 0 → 4 * G4.det = G3.det) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro G4 G3
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hdet4 : G4.det = (1 + c) ^ 3 * (1 - 3 * c) := by
    rw [Matrix.det_succ_row_zero, Fin.sum_univ_four]
    simp [Matrix.det_fin_three, Matrix.submatrix_apply, G4, Fin.succAbove]
    ring
  have hdet3 : G3.det = (1 + c) ^ 2 * (1 - 2 * c) := by
    simp [Matrix.det_fin_three, G3]
    ring
  have h600 : 4 * c ^ 2 + 2 * c - 1 = 0 → 4 * G4.det = G3.det := by
    intro hgold
    rw [hdet4, hdet3]
    nlinarith
  exact ⟨hdet4, h600, hZ.2.2.2.2⟩

/-- Theorem 5 (Tier A-Bridge): Unified Milestone F146 capstone sealing actual `Matrix`
    proofs for Wick rotation, Bloch purity, and Coxeter 3x3 / 4x4 Gram determinants while
    preserving `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f146_actual_matrix_bridge_capstone_4d
    (L_lat : ℕ) [NeZero L_lat] (β c : ℝ) (t x y z bx by_ bz : ℂ)
    (hβ : 0 ≤ β) (hc : c ≠ 1) :
    let U : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => Complex.I * t + Complex.I * z
        | 0, 1 => y + Complex.I * x
        | 1, 0 => -y + Complex.I * x
        | 1, 1 => Complex.I * t - Complex.I * z
    let X2 : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => t + z
        | 0, 1 => x - Complex.I * y
        | 1, 0 => x + Complex.I * y
        | 1, 1 => t - z
    let rho : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => (1 + bz) / 2
        | 0, 1 => (bx - Complex.I * by_) / 2
        | 1, 0 => (bx + Complex.I * by_) / 2
        | 1, 1 => (1 - bz) / 2
    let G3 : Matrix (Fin 3) (Fin 3) ℝ :=
      Matrix.of fun i j => if i = j then 1 else -c
    let G4 : Matrix (Fin 4) (Fin 4) ℝ :=
      Matrix.of fun i j => if i = j then 1 else -c
    (U = Complex.I • X2 ∧ U.det = -X2.det) ∧
    (Matrix.trace (rho * rho) = 1 - 2 * rho.det) ∧
    (G3.det = (1 + c) ^ 2 * (1 - 2 * c)) ∧
    (G4.det = (1 + c) ^ 3 * (1 - 3 * c)) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  intro U X2 rho G3 G4
  have h1 := su2_wick_rotation_actual_matrix_4d L_lat β t x y z hβ
  have h2 := bloch_density_actual_matrix_purity_eq_one_minus_two_det_4d L_lat β bx by_ bz hβ
  have h3 := coxeter_3x3_gram_actual_matrix_det_and_schur_4d L_lat β c hβ hc
  have h4 := coxeter_4x4_gram_actual_matrix_det_and_600_cell_4d L_lat β c hβ
  have hlock := (YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF11BianchiCollarRemainderSinkDimensionalObstructionAndBlisterBridge.milestone_f11_bianchi_remainder_sink_and_dimensional_obstruction_capstone_4d L_lat 2 (by norm_num)).2.2.2.2
  exact ⟨⟨h1.1, h1.2.1⟩, h2.2.1, h3.1, h4.1, h1.2.2.2.1, h1.2.2.2.2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF146ActualMatrixWickBlochAndCoxeterGramBridge
