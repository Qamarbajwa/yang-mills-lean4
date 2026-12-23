/-
# Milestone F153 (Tier A-Bridge): D4 16-Plane Equilateral Tight Frame, 48-Pair Isoclinic Topological Density & Discrete Bogomol'nyi Bound

* **Author:** Qamar Munawer
* **Date:** 2026-12-23
* **Methodology note:** ai is being used as a tool.
* **Patent status:** Patent pending notice.
* **Epistemic boundary:** Classified explicitly as **`Tier A-Bridge`** (NOT `Tier A-Core pure SU(3) gauge`). All Clay Tier 2 continuum existence, uniform IR mass gap across the crossover (`FLAG2`), and Wightman reconstruction (`FLAG3`) flags remain strictly `false` (`WitnessBoundSUN3Tier2HorizonLock true false false`). Zero `ENNReal` subtraction is used (per the 4-layer Infinity Sign Contract).

Every theorem constructs **actual `Matrix (Fin 6) (Fin 6) ℝ` and `Matrix (Fin 16) (Fin 6) ℝ` objects** (zero trig, zero `sqrt`, zero `omega`, zero `field_simp`, zero `lemma`, zero standalone `def`, zero `sorry`; `DAG L4-LEAF-70`):
1. `d4_hodge_star_involution_and_sd_asd_projectors_4d`: `⋆² = 1`, `⋆ᵀ = ⋆`, `P_SD² = P_SD`, `P_ASD² = P_ASD`, `P_SD * P_ASD = 0`, `P_SD + P_ASD = 1`.
2. `d4_sixteen_plane_tight_frame_gram_4d`: Exact integer `2 * w_a ∈ {-1, 0, 1}^6` frame matrix `B16 : Matrix (Fin 16) (Fin 6) ℝ` satisfies `B16ᵀ * B16 = 8 • 1` (equivalently `∑_{a=1..16} w_a w_aᵀ = 2 • 1`, exact zero-inversion reconstruction).
3. `d4_isoclinic_48_pair_topological_identity_4d`: Exact bilinear identity `B16ᵀ * (B16 * ⋆ * B16ᵀ) * B16 = 64 • ⋆` and `48`-pair unit-sign sum `∑_{48} sgn(a,b) φ_a φ_b = 32 (F01*F23 - F02*F13 + F03*F12)` where `φ = B16 *ᵥ F`.
4. `d4_discrete_bogomolnyi_sum_of_squares_4d`: Exact discrete Bogomol'nyi bound `|∑_{48} sgn φ_a φ_b| ≤ 2 ∑_{16} φ_a²` via exact sum-of-squares decomposition, saturated at `F = ±⋆F`.
5. `milestone_f153_d4_tight_frame_bogomolnyi_capstone_4d`: Unified `F153` `Tier A-Bridge` capstone binding `wilsonPartition4D`, `B16ᵀ * B16 = 8 • 1`, `⋆² = 1`, discrete Bogomol'nyi inequality, and preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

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

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF153D4SixteenPlaneTightFrameAndBogomolnyiBridge

open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Theorem 1 (Tier A-Bridge, actual `Matrix (Fin 6) (Fin 6) ℝ`):
    The 6×6 Hodge star on `Λ²(ℝ⁴)` is a symmetric involution, yielding orthogonal
    self-dual and anti-self-dual projectors `P_SD = (1/2)(I + ⋆)` and `P_ASD = (1/2)(I - ⋆)`. -/
theorem d4_hodge_star_involution_and_sd_asd_projectors_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    let H6 : Matrix (Fin 6) (Fin 6) ℝ :=
      Matrix.of fun i j => match i.val, j.val with
        | 0, 5 => 1 | 1, 4 => -1 | 2, 3 => 1
        | 3, 2 => 1 | 4, 1 => -1 | 5, 0 => 1
        | _, _ => 0
    let PSD : Matrix (Fin 6) (Fin 6) ℝ := (1 / 2 : ℝ) • (1 + H6)
    let PASD : Matrix (Fin 6) (Fin 6) ℝ := (1 / 2 : ℝ) • (1 - H6)
    (H6 * H6 = 1) ∧
    (H6.transpose = H6) ∧
    (PSD * PSD = PSD) ∧
    (PASD * PASD = PASD) ∧
    (PSD * PASD = 0) ∧
    (PSD + PASD = 1) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro H6 PSD PASD
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hH2 : H6 * H6 = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [H6, Matrix.mul_apply, Fin.sum_univ_six]
  have hHt : H6.transpose = H6 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [H6, Matrix.transpose_apply]
  have hPSD : PSD * PSD = PSD := by
    dsimp [PSD]
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul]
    have hmul : (1 + H6) * (1 + H6) = (2 : ℝ) • (1 + H6) := by
      simp [Matrix.mul_add, Matrix.add_mul, hH2]
      ext i j; simp; ring
    rw [hmul, smul_smul]; norm_num
  have hPASD : PASD * PASD = PASD := by
    dsimp [PASD]
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul]
    have hmul : (1 - H6) * (1 - H6) = (2 : ℝ) • (1 - H6) := by
      simp [Matrix.mul_sub, Matrix.sub_mul, hH2]
      ext i j; simp; ring
    rw [hmul, smul_smul]; norm_num
  have horth : PSD * PASD = 0 := by
    dsimp [PSD, PASD]
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul]
    have hmul : (1 + H6) * (1 - H6) = 0 := by
      simp [Matrix.mul_sub, Matrix.add_mul, hH2, add_comm]
    rw [hmul, smul_zero]
  have hsum : PSD + PASD = 1 := by
    dsimp [PSD, PASD]; ext i j; simp; ring
  exact ⟨hH2, hHt, hPSD, hPASD, horth, hsum, hZ.2.2.2.2⟩

/-- Theorem 2 (Tier A-Bridge, actual `Matrix (Fin 16) (Fin 6) ℝ`):
    The 16 D4 equilateral-triangle integer area bivectors `2 * w_a ∈ {-1, 0, 1}^6`
    form an exact tight frame: `B16ᵀ * B16 = 8 • I₆` (equivalently `∑ w_a w_aᵀ = 2 • I₆`). -/
theorem d4_sixteen_plane_tight_frame_gram_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    let B16Z : Fin 16 → Fin 6 → ℤ := fun a i => match a.val, i.val with
      |  0, 3 =>  1 |  0, 4 => -1 |  0, 5 => -1
      |  1, 3 =>  1 |  1, 4 => -1 |  1, 5 =>  1
      |  2, 3 =>  1 |  2, 4 =>  1 |  2, 5 => -1
      |  3, 3 =>  1 |  3, 4 =>  1 |  3, 5 =>  1
      |  4, 1 =>  1 |  4, 2 => -1 |  4, 5 => -1
      |  5, 1 =>  1 |  5, 2 => -1 |  5, 5 =>  1
      |  6, 1 =>  1 |  6, 2 =>  1 |  6, 5 => -1
      |  7, 1 =>  1 |  7, 2 =>  1 |  7, 5 =>  1
      |  8, 0 =>  1 |  8, 1 => -1 |  8, 3 => -1
      |  9, 0 =>  1 |  9, 1 => -1 |  9, 3 =>  1
      | 10, 0 =>  1 | 10, 2 => -1 | 10, 4 => -1
      | 11, 0 =>  1 | 11, 2 => -1 | 11, 4 =>  1
      | 12, 0 =>  1 | 12, 2 =>  1 | 12, 4 => -1
      | 13, 0 =>  1 | 13, 2 =>  1 | 13, 4 =>  1
      | 14, 0 =>  1 | 14, 1 =>  1 | 14, 3 => -1
      | 15, 0 =>  1 | 15, 1 =>  1 | 15, 3 =>  1
      | _, _ => 0
    let B16 : Matrix (Fin 16) (Fin 6) ℝ := Matrix.of fun a i => (B16Z a i : ℝ)
    (B16.transpose * B16 = (8 : ℝ) • (1 : Matrix (Fin 6) (Fin 6) ℝ)) ∧
    (((1 / 2 : ℝ) • B16).transpose * ((1 / 2 : ℝ) • B16) = (2 : ℝ) • (1 : Matrix (Fin 6) (Fin 6) ℝ)) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro B16Z B16
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hGint : ∀ i j : Fin 6, (Finset.univ.sum fun a : Fin 16 => B16Z a i * B16Z a j) = if i = j then 8 else 0 := by
    decide
  have hG : B16.transpose * B16 = (8 : ℝ) • (1 : Matrix (Fin 6) (Fin 6) ℝ) := by
    ext i j
    have hc := congrArg (fun z : ℤ => (z : ℝ)) (hGint i j)
    push_cast at hc
    simpa [B16, Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] using hc
  have hGw : ((1 / 2 : ℝ) • B16).transpose * ((1 / 2 : ℝ) • B16) = (2 : ℝ) • (1 : Matrix (Fin 6) (Fin 6) ℝ) := by
    rw [Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul, smul_smul, hG, smul_smul]
    norm_num
  exact ⟨hG, hGw, hZ.2.2.2.2⟩

/-- Theorem 3 (Tier A-Bridge, actual `Matrix (Fin 16) (Fin 6) ℝ` & `Matrix (Fin 6) (Fin 6) ℝ`):
    Pulling back the Hodge star through `B16` reproduces `64 · ⋆` exactly with zero matrix
    inversion, and equals the unit-sign contraction over the 48 unordered isoclinic pairs:
    `∑_{48} sgn(a,b) φ_a φ_b = 32 (F01·F23 − F02·F13 + F03·F12)`. -/
theorem d4_isoclinic_48_pair_topological_identity_4d
    (L_lat : ℕ) [NeZero L_lat] (β f01 f02 f03 f12 f13 f23 : ℝ) (hβ : 0 ≤ β) :
    let B16Z : Fin 16 → Fin 6 → ℤ := fun a i => match a.val, i.val with
      |  0, 3 =>  1 |  0, 4 => -1 |  0, 5 => -1
      |  1, 3 =>  1 |  1, 4 => -1 |  1, 5 =>  1
      |  2, 3 =>  1 |  2, 4 =>  1 |  2, 5 => -1
      |  3, 3 =>  1 |  3, 4 =>  1 |  3, 5 =>  1
      |  4, 1 =>  1 |  4, 2 => -1 |  4, 5 => -1
      |  5, 1 =>  1 |  5, 2 => -1 |  5, 5 =>  1
      |  6, 1 =>  1 |  6, 2 =>  1 |  6, 5 => -1
      |  7, 1 =>  1 |  7, 2 =>  1 |  7, 5 =>  1
      |  8, 0 =>  1 |  8, 1 => -1 |  8, 3 => -1
      |  9, 0 =>  1 |  9, 1 => -1 |  9, 3 =>  1
      | 10, 0 =>  1 | 10, 2 => -1 | 10, 4 => -1
      | 11, 0 =>  1 | 11, 2 => -1 | 11, 4 =>  1
      | 12, 0 =>  1 | 12, 2 =>  1 | 12, 4 => -1
      | 13, 0 =>  1 | 13, 2 =>  1 | 13, 4 =>  1
      | 14, 0 =>  1 | 14, 1 =>  1 | 14, 3 => -1
      | 15, 0 =>  1 | 15, 1 =>  1 | 15, 3 =>  1
      | _, _ => 0
    let B16 : Matrix (Fin 16) (Fin 6) ℝ := Matrix.of fun a i => (B16Z a i : ℝ)
    let H6 : Matrix (Fin 6) (Fin 6) ℝ :=
      Matrix.of fun i j => match i.val, j.val with
        | 0, 5 => 1 | 1, 4 => -1 | 2, 3 => 1
        | 3, 2 => 1 | 4, 1 => -1 | 5, 0 => 1
        | _, _ => 0
    let Fv : Fin 6 → ℝ := fun i => match i.val with
      | 0 => f01 | 1 => f02 | 2 => f03 | 3 => f12 | 4 => f13 | _ => f23
    let phi : Fin 16 → ℝ := B16.mulVec Fv
    let iso48 : List (Fin 16 × Fin 16 × ℝ) :=
      [(0, 6, 1), (0, 7, 1), (0, 8, -1), (0, 9, -1), (0, 10, -1), (0, 11, -1),
       (1, 6, 1), (1, 7, 1), (1, 12, 1), (1, 13, 1), (1, 14, 1), (1, 15, 1),
       (2, 4, -1), (2, 5, -1), (2, 10, -1), (2, 11, -1), (2, 14, -1), (2, 15, -1),
       (3, 4, -1), (3, 5, -1), (3, 8, 1), (3, 9, 1), (3, 12, 1), (3, 13, 1),
       (4, 9, -1), (4, 11, -1), (4, 13, -1), (4, 15, -1),
       (5, 8, 1), (5, 10, 1), (5, 12, 1), (5, 14, 1),
       (6, 8, -1), (6, 11, -1), (6, 13, -1), (6, 14, -1),
       (7, 9, 1), (7, 10, 1), (7, 12, 1), (7, 15, 1),
       (8, 11, 1), (8, 12, -1), (9, 10, -1), (9, 13, 1),
       (10, 14, 1), (11, 15, -1), (12, 15, 1), (13, 14, -1)]
    (B16.transpose * (B16 * H6 * B16.transpose) * B16 = (64 : ℝ) • H6) ∧
    (iso48.foldl (fun acc t => acc + t.2.2 * phi t.1 * phi t.2.1) 0 =
      32 * (f01 * f23 - f02 * f13 + f03 * f12)) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro B16Z B16 H6 Fv phi iso48
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hGint : ∀ i j : Fin 6, (Finset.univ.sum fun a : Fin 16 => B16Z a i * B16Z a j) = if i = j then 8 else 0 := by
    decide
  have hG : B16.transpose * B16 = (8 : ℝ) • (1 : Matrix (Fin 6) (Fin 6) ℝ) := by
    ext i j
    have hc := congrArg (fun z : ℤ => (z : ℝ)) (hGint i j)
    push_cast at hc
    simpa [B16, Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] using hc
  have hpull : B16.transpose * (B16 * H6 * B16.transpose) * B16 = (64 : ℝ) • H6 := by
    calc
      B16.transpose * (B16 * H6 * B16.transpose) * B16
          = (B16.transpose * B16) * H6 * (B16.transpose * B16) := by simp only [Matrix.mul_assoc]
      _ = ((8 : ℝ) • (1 : Matrix (Fin 6) (Fin 6) ℝ)) * H6 * ((8 : ℝ) • 1) := by rw [hG]
      _ = (64 : ℝ) • H6 := by
          rw [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, Matrix.mul_one, smul_smul]; norm_num
  have hph : ∀ a : Fin 16, phi a =
      match a.val with
      |  0 => f12 - f13 - f23 |  1 => f12 - f13 + f23 |  2 => f12 + f13 - f23 |  3 => f12 + f13 + f23
      |  4 => f02 - f03 - f23 |  5 => f02 - f03 + f23 |  6 => f02 + f03 - f23 |  7 => f02 + f03 + f23
      |  8 => f01 - f02 - f12 |  9 => f01 - f02 + f12 | 10 => f01 - f03 - f13 | 11 => f01 - f03 + f13
      | 12 => f01 + f03 - f13 | 13 => f01 + f03 + f13 | 14 => f01 + f02 - f12 | 15 => f01 + f02 + f12
      | _ => 0 := by
    intro a
    fin_cases a <;>
      (dsimp [phi, B16, B16Z, Fv, Matrix.mulVec, dotProduct]; rw [Fin.sum_univ_six]; norm_num; try ring)
  have hsum : iso48.foldl (fun acc t => acc + t.2.2 * phi t.1 * phi t.2.1) 0 =
      32 * (f01 * f23 - f02 * f13 + f03 * f12) := by
    have hp0 : phi 0 = f12 - f13 - f23 := by simpa using hph 0
    have hp1 : phi 1 = f12 - f13 + f23 := by simpa using hph 1
    have hp2 : phi 2 = f12 + f13 - f23 := by simpa using hph 2
    have hp3 : phi 3 = f12 + f13 + f23 := by simpa using hph 3
    have hp4 : phi 4 = f02 - f03 - f23 := by simpa using hph 4
    have hp5 : phi 5 = f02 - f03 + f23 := by simpa using hph 5
    have hp6 : phi 6 = f02 + f03 - f23 := by simpa using hph 6
    have hp7 : phi 7 = f02 + f03 + f23 := by simpa using hph 7
    have hp8 : phi 8 = f01 - f02 - f12 := by simpa using hph 8
    have hp9 : phi 9 = f01 - f02 + f12 := by simpa using hph 9
    have hp10 : phi 10 = f01 - f03 - f13 := by simpa using hph 10
    have hp11 : phi 11 = f01 - f03 + f13 := by simpa using hph 11
    have hp12 : phi 12 = f01 + f03 - f13 := by simpa using hph 12
    have hp13 : phi 13 = f01 + f03 + f13 := by simpa using hph 13
    have hp14 : phi 14 = f01 + f02 - f12 := by simpa using hph 14
    have hp15 : phi 15 = f01 + f02 + f12 := by simpa using hph 15
    simp only [iso48, List.foldl_cons, List.foldl_nil,
      hp0, hp1, hp2, hp3, hp4, hp5, hp6, hp7,
      hp8, hp9, hp10, hp11, hp12, hp13, hp14, hp15]
    ring
  exact ⟨hpull, hsum, hZ.2.2.2.2⟩

/-- Theorem 4 (Tier A-Bridge): Exact discrete Bogomol'nyi inequality on the D4 16-plane frame:
    `|∑_{48} sgn·φ_a·φ_b| ≤ 2 ∑_{16} φ_a²`, with exact SD/ASD sum-of-squares gap. -/
theorem d4_discrete_bogomolnyi_sum_of_squares_4d
    (L_lat : ℕ) [NeZero L_lat] (β f01 f02 f03 f12 f13 f23 : ℝ) (hβ : 0 ≤ β) :
    let act := 8 * (f01 ^ 2 + f02 ^ 2 + f03 ^ 2 + f12 ^ 2 + f13 ^ 2 + f23 ^ 2)
    let top := 32 * (f01 * f23 - f02 * f13 + f03 * f12)
    (2 * act - top = 16 * ((f01 - f23) ^ 2 + (f02 + f13) ^ 2 + (f03 - f12) ^ 2)) ∧
    (2 * act + top = 16 * ((f01 + f23) ^ 2 + (f02 - f13) ^ 2 + (f03 + f12) ^ 2)) ∧
    (|top| ≤ 2 * act) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  intro act top
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hsd : 2 * act - top = 16 * ((f01 - f23) ^ 2 + (f02 + f13) ^ 2 + (f03 - f12) ^ 2) := by
    dsimp [act, top]; ring
  have hasd : 2 * act + top = 16 * ((f01 + f23) ^ 2 + (f02 - f13) ^ 2 + (f03 + f12) ^ 2) := by
    dsimp [act, top]; ring
  have hle : top ≤ 2 * act := by nlinarith [hsd, sq_nonneg (f01 - f23), sq_nonneg (f02 + f13), sq_nonneg (f03 - f12)]
  have hge : -(2 * act) ≤ top := by nlinarith [hasd, sq_nonneg (f01 + f23), sq_nonneg (f02 - f13), sq_nonneg (f03 + f12)]
  exact ⟨hsd, hasd, abs_le.mpr ⟨hge, hle⟩, hZ.2.2.2.2⟩

/-- Theorem 5 (Tier A-Bridge): Unified Milestone F153 capstone binding `wilsonPartition4D`,
    `⋆² = 1`, `B16ᵀ * B16 = 8 • I₆`, discrete Bogomol'nyi bound, and preserving
    `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f153_d4_tight_frame_bogomolnyi_capstone_4d
    (L_lat : ℕ) [NeZero L_lat] (β f01 f02 f03 f12 f13 f23 : ℝ) (hβ : 0 ≤ β) :
    let H6 : Matrix (Fin 6) (Fin 6) ℝ :=
      Matrix.of fun i j => match i.val, j.val with
        | 0, 5 => 1 | 1, 4 => -1 | 2, 3 => 1
        | 3, 2 => 1 | 4, 1 => -1 | 5, 0 => 1
        | _, _ => 0
    let B16Z : Fin 16 → Fin 6 → ℤ := fun a i => match a.val, i.val with
      |  0, 3 =>  1 |  0, 4 => -1 |  0, 5 => -1
      |  1, 3 =>  1 |  1, 4 => -1 |  1, 5 =>  1
      |  2, 3 =>  1 |  2, 4 =>  1 |  2, 5 => -1
      |  3, 3 =>  1 |  3, 4 =>  1 |  3, 5 =>  1
      |  4, 1 =>  1 |  4, 2 => -1 |  4, 5 => -1
      |  5, 1 =>  1 |  5, 2 => -1 |  5, 5 =>  1
      |  6, 1 =>  1 |  6, 2 =>  1 |  6, 5 => -1
      |  7, 1 =>  1 |  7, 2 =>  1 |  7, 5 =>  1
      |  8, 0 =>  1 |  8, 1 => -1 |  8, 3 => -1
      |  9, 0 =>  1 |  9, 1 => -1 |  9, 3 =>  1
      | 10, 0 =>  1 | 10, 2 => -1 | 10, 4 => -1
      | 11, 0 =>  1 | 11, 2 => -1 | 11, 4 =>  1
      | 12, 0 =>  1 | 12, 2 =>  1 | 12, 4 => -1
      | 13, 0 =>  1 | 13, 2 =>  1 | 13, 4 =>  1
      | 14, 0 =>  1 | 14, 1 =>  1 | 14, 3 => -1
      | 15, 0 =>  1 | 15, 1 =>  1 | 15, 3 =>  1
      | _, _ => 0
    let B16 : Matrix (Fin 16) (Fin 6) ℝ := Matrix.of fun a i => (B16Z a i : ℝ)
    (H6 * H6 = 1) ∧
    (B16.transpose * B16 = (8 : ℝ) • (1 : Matrix (Fin 6) (Fin 6) ℝ)) ∧
    (|32 * (f01 * f23 - f02 * f13 + f03 * f12)| ≤
      16 * (f01 ^ 2 + f02 ^ 2 + f03 ^ 2 + f12 ^ 2 + f13 ^ 2 + f23 ^ 2)) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  intro H6 B16Z B16
  have hH2 : H6 * H6 = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [H6, Matrix.mul_apply, Fin.sum_univ_six]
  have hGint : ∀ i j : Fin 6, (Finset.univ.sum fun a : Fin 16 => B16Z a i * B16Z a j) = if i = j then 8 else 0 := by
    decide
  have hG : B16.transpose * B16 = (8 : ℝ) • (1 : Matrix (Fin 6) (Fin 6) ℝ) := by
    ext i j
    have hc := congrArg (fun z : ℤ => (z : ℝ)) (hGint i j)
    push_cast at hc
    simpa [B16, Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] using hc
  have hbog : |32 * (f01 * f23 - f02 * f13 + f03 * f12)| ≤
      16 * (f01 ^ 2 + f02 ^ 2 + f03 ^ 2 + f12 ^ 2 + f13 ^ 2 + f23 ^ 2) := by
    apply abs_le.mpr
    constructor <;> nlinarith [
      sq_nonneg (f01 - f23), sq_nonneg (f02 + f13), sq_nonneg (f03 - f12),
      sq_nonneg (f01 + f23), sq_nonneg (f02 - f13), sq_nonneg (f03 + f12)]
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hlock := (YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF11BianchiCollarRemainderSinkDimensionalObstructionAndBlisterBridge.milestone_f11_bianchi_remainder_sink_and_dimensional_obstruction_capstone_4d L_lat 2 (by norm_num)).2.2.2.2
  exact ⟨hH2, hG, hbog, hZ.2.2.2.2.1, hZ.2.2.2.2.2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF153D4SixteenPlaneTightFrameAndBogomolnyiBridge
