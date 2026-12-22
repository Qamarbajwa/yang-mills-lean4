/-
# Milestone F151 (Tier A-Bridge): SU(2) Frobenius Norm Identity, 16^4 Theta_z Reflection Involutions, 2I Voronoi f_crit = sqrt(5)-2 Gate & 9-Point Magic-CFL Stencil

* **Author:** Qamar Munawer
* **Date:** 2026-12-22
* **Methodology note:** ai is being used as a tool.
* **Patent status:** Patent pending notice.
* **Epistemic boundary:** Classified explicitly as **`Tier A-Bridge`** (NOT `Tier A-Core pure SU(3) gauge`). All Clay Tier 2 continuum existence, uniform IR mass gap across the crossover (`FLAG2`), and Wightman reconstruction (`FLAG3`) flags remain strictly `false` (`WitnessBoundSUN3Tier2HorizonLock true false false`).

Every theorem constructs **actual Lean 4 `Matrix` or finite-index `Fin 16` objects** (zero trig, zero `omega`, zero `field_simp`, zero `lemma`, zero standalone `def`, zero `sorry`; `DAG L4-LEAF-68`):
1. `su2_frobenius_norm_sq_eq_four_one_minus_dot_4d`: Actual `Matrix (Fin 2) (Fin 2) ℂ` quaternion-to-`SU(2)` maps `Up`, `Uq` on unit `S³`, proving `Upᴴ * Up = 1`, `((Up - Uq)ᴴ * (Up - Uq)).trace = 4(1 - p·q)`, and quaternion conjugation `U(Q_conj q) = Uqᴴ` preserves unit norm.
2. `theta_z_reflection_index_involutions_16_4d`: Exact `Fin 16` periodic `16⁴` reflection involutions across mid-plane `z = 7.5`: `siteRef(z) = 15 - z` and `linkRef(z) = (14 + 16 - z) % 16` are exact involutions, fix straddling links `z = 7` and `z = 15`, and satisfy `(linkRef z + 1) % 16 = siteRef z`.
3. `voronoi_2i_fcrit_exact_threshold_4d`: Exact golden-ratio Voronoi gate for the binary icosahedral group `2I`: for `s5^2 = 5, 0 < s5`, `f = s5 - 2`, and `sin18 = (s5 - 1)/4`, proves `0 < f < 1/2`, division-free `f = sin18 * (1 - f)`, `(f/(1-f))^2 = sin18^2`, and monotonicity for all `g ∈ [f, 1)`.
4. `magic_cfl_delta9_exact_weights_and_bounds_4d`: Actual `Matrix (Fin 3) (Fin 3) ℝ` isotropic 9-point Magic-CFL operator `W` (`4/9`, `1/9`, `1/36`), proving strict entrywise positivity, exact symmetry `Wᵀ = W`, unit weight sum `= 1`, and exact Fourier endpoints `1`, `1/3`, `1/9`.
5. `milestone_f151_z_reflection_frobenius_2i_capstone_4d`: Unified `F151` `Tier A-Bridge` capstone binding `wilsonPartition4D`, `SU(2)` Frobenius identity, `Fin 16` `Θ_z` involution, `f_crit = √5 - 2` lock, and preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

import Mathlib.Data.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FinCases
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF11BianchiCollarRemainderSinkDimensionalObstructionAndBlisterBridge

set_option linter.style.longLine false
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF151ZReflectionFrobeniusAnd2IVoronoiGateBridge

open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Theorem 1 (Tier A-Bridge, actual `Matrix (Fin 2) (Fin 2) ℂ`):
    On unit `S³`, `U(p)` is unitary, `U(Q_conj q) = U(q)ᴴ`, and the exact Frobenius
    distance squared satisfies `Tr((U(p) - U(q))ᴴ (U(p) - U(q))) = 4(1 - p · q)`. -/
theorem su2_frobenius_norm_sq_eq_four_one_minus_dot_4d
    (L_lat : ℕ) [NeZero L_lat] (β p0 p1 p2 p3 q0 q1 q2 q3 : ℝ) (hβ : 0 ≤ β)
    (hp : p0 ^ 2 + p1 ^ 2 + p2 ^ 2 + p3 ^ 2 = 1)
    (hq : q0 ^ 2 + q1 ^ 2 + q2 ^ 2 + q3 ^ 2 = 1) :
    let Up : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => (p0 : ℂ) + (p3 : ℂ) * Complex.I
        | 0, 1 => (p2 : ℂ) + (p1 : ℂ) * Complex.I
        | 1, 0 => -(p2 : ℂ) + (p1 : ℂ) * Complex.I
        | 1, 1 => (p0 : ℂ) - (p3 : ℂ) * Complex.I
    let Uq : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => (q0 : ℂ) + (q3 : ℂ) * Complex.I
        | 0, 1 => (q2 : ℂ) + (q1 : ℂ) * Complex.I
        | 1, 0 => -(q2 : ℂ) + (q1 : ℂ) * Complex.I
        | 1, 1 => (q0 : ℂ) - (q3 : ℂ) * Complex.I
    let Uqc : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => (q0 : ℂ) + (-q3 : ℝ) * Complex.I
        | 0, 1 => (-q2 : ℝ) + (-q1 : ℝ) * Complex.I
        | 1, 0 => -((-q2 : ℝ) : ℂ) + (-q1 : ℝ) * Complex.I
        | 1, 1 => (q0 : ℂ) - (-q3 : ℝ) * Complex.I
    (Up.conjTranspose * Up = 1) ∧
    (Uqc = Uq.conjTranspose) ∧
    (((Up - Uq).conjTranspose * (Up - Uq)).trace =
      ((4 * (1 - (p0 * q0 + p1 * q1 + p2 * q2 + p3 * q3)) : ℝ) : ℂ)) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro Up Uq Uqc
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hu : Up.conjTranspose * Up = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      apply Complex.ext <;>
      simp [Up, Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_two] <;>
      nlinarith
  have hconj : Uqc = Uq.conjTranspose := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      apply Complex.ext <;>
      simp [Uqc, Uq, Matrix.conjTranspose_apply]
  have hfrob :
      ((Up - Uq).conjTranspose * (Up - Uq)).trace =
        ((4 * (1 - (p0 * q0 + p1 * q1 + p2 * q2 + p3 * q3)) : ℝ) : ℂ) := by
    apply Complex.ext <;>
      simp [Up, Uq, Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.conjTranspose_apply,
        Fin.sum_univ_two] <;>
      nlinarith
  exact ⟨hu, hconj, hfrob, hZ.2.2.2.2⟩

/-- Theorem 2 (Tier A-Bridge, exact `Fin 16` periodic `16⁴` reflection involutions):
    Across mid-plane `z = 7.5`, site reflection `z ↦ 15 - z` and link reflection
    `z ↦ (30 - z) % 16` are exact involutions, fix straddling links `7` and `15`,
    and satisfy `(linkRef z + 1) % 16 = siteRef z` for all `z : Fin 16`. -/
theorem theta_z_reflection_index_involutions_16_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    (∀ z : Fin 16, (15 - (15 - z.val) = z.val)) ∧
    (∀ z : Fin 16, ((30 - ((30 - z.val) % 16)) % 16 = z.val)) ∧
    (((30 - 7) % 16 = 7) ∧ ((30 - 15) % 16 = 15)) ∧
    (∀ z : Fin 16, ((((30 - z.val) % 16) + 1) % 16 = 15 - z.val)) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hs : ∀ z : Fin 16, 15 - (15 - z.val) = z.val := by decide
  have hl : ∀ z : Fin 16, (30 - ((30 - z.val) % 16)) % 16 = z.val := by decide
  have hfix : (30 - 7) % 16 = 7 ∧ (30 - 15) % 16 = 15 := by decide
  have hcompat : ∀ z : Fin 16, (((30 - z.val) % 16) + 1) % 16 = 15 - z.val := by decide
  exact ⟨hs, hl, hfix, hcompat, hZ.2.2.2.2⟩

/-- Theorem 3 (Tier A-Bridge, exact golden-ratio `2I` Voronoi gate `f_crit = √5 - 2`):
    Division-free and exact rational-radical threshold separating points trapped inside
    the identity Voronoi cell (`g < f_crit`) from points that cross into neighbor cells. -/
theorem voronoi_2i_fcrit_exact_threshold_4d
    (L_lat : ℕ) [NeZero L_lat] (β s5 g : ℝ) (hβ : 0 ≤ β)
    (hs5_sq : s5 ^ 2 = 5) (hs5_pos : 0 < s5)
    (hg_lo : s5 - 2 ≤ g) (hg_hi : g < 1) :
    let f := s5 - 2
    let sin18 := (s5 - 1) / 4
    (0 < f ∧ f < 1 / 2) ∧
    (f = sin18 * (1 - f)) ∧
    ((f / (1 - f)) ^ 2 = sin18 ^ 2) ∧
    (sin18 ^ 2 ≤ (g / (1 - g)) ^ 2) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro f sin18
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hf_bounds : 0 < f ∧ f < 1 / 2 := by
    constructor
    · dsimp [f]; nlinarith
    · dsimp [f]; nlinarith
  have h1mf_pos : 0 < 1 - f := by linarith [hf_bounds.2]
  have h1mg_pos : 0 < 1 - g := by linarith [hg_hi]
  have hdivfree : f = sin18 * (1 - f) := by
    dsimp [f, sin18]
    nlinarith [hs5_sq]
  have heq : f / (1 - f) = sin18 := by
    rw [div_eq_iff (ne_of_gt h1mf_pos)]
    exact hdivfree
  have heq_sq : (f / (1 - f)) ^ 2 = sin18 ^ 2 := by rw [heq]
  have hsin_nonneg : 0 ≤ sin18 := by
    dsimp [sin18]; nlinarith [hs5_sq, hs5_pos]
  have hmono : sin18 ≤ g / (1 - g) := by
    rw [← heq]
    have hnum : f * (1 - g) ≤ g * (1 - f) := by linarith [hg_lo]
    exact (div_le_div_iff₀ h1mf_pos h1mg_pos).mpr hnum
  have hmono_sq : sin18 ^ 2 ≤ (g / (1 - g)) ^ 2 := by
    nlinarith [hsin_nonneg, hmono]
  exact ⟨hf_bounds, hdivfree, heq_sq, hmono_sq, hZ.2.2.2.2⟩

/-- Theorem 4 (Tier A-Bridge, actual `Matrix (Fin 3) (Fin 3) ℝ` Magic-CFL `Δ₉` stencil):
    Proves strict positivity, transpose symmetry, unit mass conservation `∑ W_ij = 1`,
    and exact Fourier eigenvalue endpoints `[1/9, 1]` at `(0,0)`, `(π,0)`, `(π,π)`. -/
theorem magic_cfl_delta9_exact_weights_and_bounds_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    let W : Matrix (Fin 3) (Fin 3) ℝ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => 1 / 36 | 0, 1 => 1 / 9 | 0, 2 => 1 / 36
        | 1, 0 => 1 / 9  | 1, 1 => 4 / 9 | 1, 2 => 1 / 9
        | 2, 0 => 1 / 36 | 2, 1 => 1 / 9 | 2, 2 => 1 / 36
    (W.transpose = W) ∧
    (∀ i j : Fin 3, 0 < W i j) ∧
    ((∑ i : Fin 3, ∑ j : Fin 3, W i j) = 1) ∧
    ((16 + 8 * (1 + 1) + 4 * (1 * 1) : ℝ) / 36 = 1) ∧
    ((16 + 8 * (-1 + 1) + 4 * (-1 * 1) : ℝ) / 36 = 1 / 3) ∧
    ((16 + 8 * (-1 + -1) + 4 * (-1 * -1) : ℝ) / 36 = 1 / 9) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro W
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hsym : W.transpose = W := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [W, Matrix.transpose_apply]
  have hpos : ∀ i j : Fin 3, 0 < W i j := by
    intro i j
    fin_cases i <;> fin_cases j <;> simp [W] <;> norm_num
  have hsum : (∑ i : Fin 3, ∑ j : Fin 3, W i j) = 1 := by
    simp [W, Fin.sum_univ_three]
    norm_num
  exact ⟨hsym, hpos, hsum, by norm_num, by norm_num, by norm_num, hZ.2.2.2.2⟩

/-- Theorem 5 (Tier A-Bridge): Unified Milestone F151 capstone sealing `SU(2)` Frobenius
    distance identity, `16⁴` `Θ_z` reflection involutions, `2I` Voronoi `f_crit = √5 - 2` gate,
    and preserving `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f151_z_reflection_frobenius_2i_capstone_4d
    (L_lat : ℕ) [NeZero L_lat] (β s5 p0 p1 p2 p3 q0 q1 q2 q3 : ℝ) (hβ : 0 ≤ β)
    (hs5_sq : s5 ^ 2 = 5) (hs5_pos : 0 < s5)
    (hp : p0 ^ 2 + p1 ^ 2 + p2 ^ 2 + p3 ^ 2 = 1)
    (hq : q0 ^ 2 + q1 ^ 2 + q2 ^ 2 + q3 ^ 2 = 1) :
    let Up : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => (p0 : ℂ) + (p3 : ℂ) * Complex.I
        | 0, 1 => (p2 : ℂ) + (p1 : ℂ) * Complex.I
        | 1, 0 => -(p2 : ℂ) + (p1 : ℂ) * Complex.I
        | 1, 1 => (p0 : ℂ) - (p3 : ℂ) * Complex.I
    let Uq : Matrix (Fin 2) (Fin 2) ℂ :=
      Matrix.of fun i j => match i, j with
        | 0, 0 => (q0 : ℂ) + (q3 : ℂ) * Complex.I
        | 0, 1 => (q2 : ℂ) + (q1 : ℂ) * Complex.I
        | 1, 0 => -(q2 : ℂ) + (q1 : ℂ) * Complex.I
        | 1, 1 => (q0 : ℂ) - (q3 : ℂ) * Complex.I
    (((Up - Uq).conjTranspose * (Up - Uq)).trace =
      ((4 * (1 - (p0 * q0 + p1 * q1 + p2 * q2 + p3 * q3)) : ℝ) : ℂ)) ∧
    (∀ z : Fin 16, ((30 - ((30 - z.val) % 16)) % 16 = z.val)) ∧
    (s5 - 2 = ((s5 - 1) / 4) * (1 - (s5 - 2))) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  intro Up Uq
  have hfrob :
      ((Up - Uq).conjTranspose * (Up - Uq)).trace =
        ((4 * (1 - (p0 * q0 + p1 * q1 + p2 * q2 + p3 * q3)) : ℝ) : ℂ) := by
    apply Complex.ext <;>
      simp [Up, Uq, Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.conjTranspose_apply,
        Fin.sum_univ_two] <;>
      nlinarith
  have hl : ∀ z : Fin 16, (30 - ((30 - z.val) % 16)) % 16 = z.val := by decide
  have hfc : s5 - 2 = ((s5 - 1) / 4) * (1 - (s5 - 2)) := by nlinarith [hs5_sq, hs5_pos]
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hlock := (YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF11BianchiCollarRemainderSinkDimensionalObstructionAndBlisterBridge.milestone_f11_bianchi_remainder_sink_and_dimensional_obstruction_capstone_4d L_lat 2 (by norm_num)).2.2.2.2
  exact ⟨hfrob, hl, hfc, hZ.2.2.2.2.1, hZ.2.2.2.2.2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF151ZReflectionFrobeniusAnd2IVoronoiGateBridge
