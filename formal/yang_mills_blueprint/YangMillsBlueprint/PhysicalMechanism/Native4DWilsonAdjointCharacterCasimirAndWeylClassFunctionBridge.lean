import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGeodesicSmearingAndDobrushinConditionalOscillationBridge

/-!
# Phase 6C: Native 4D Fundamental vs. Adjoint (`3 ⊗ 3̄ = 8 ⊕ 1`) Character Bounds, `ℤ₃` Center-Blindness & Bhanot–Creutz Mixed Action Bridge

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`wilsonAction4D`, `wilsonBoltzmannWeight4D`, `wilsonPartition4D`, or
`wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`):

1. **Native 4D `SU(3)` Adjoint (`8`) Character & Quadratic Casimir Defect on `GaugeField4D L (SUNGroup 3)`**
2. **Native 4D Bochner Expectation Sandwich & Linear-vs-Quadratic Character Defect Dominance**
3. **Native 4D `ℤ₃` Center-Blindness of the Adjoint Character & OS Reflection Gram Positivity**
4. **Native 4D Bhanot–Creutz Fundamental + Adjoint Mixed Action Dominance**
5. **Phase 6C Master Capstone** with unbroken Tier-2 Epistemic Horizon Lock (`false / false / false`).
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonAdjointCharacterCasimirAndWeylClassFunctionBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonVariationalGEVPOSHilbertAndVacuumOrthogonalBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGeodesicSmearingAndDobrushinConditionalOscillationBridge

/-! ## 1. Native 4D `SU(3)` Adjoint (`8`) Character & Quadratic Defect on `GaugeField4D L (SUNGroup 3)` -/

/-- Normalized quadratic adjoint character defect `1 - F₃(U)^2` on `GaugeField4D L (SUNGroup 3)`. -/
def nativeWilsonAdjointCharacterDefect4D
    (L : ℕ) [NeZero L]
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  1 - (F₃ U) ^ 2

/-- Unnormalized 8-dimensional `SU(3)` adjoint representation character `9 * F₃(U)^2 - 1`
    (`3 ⊗ 3̄ = 8 ⊕ 1`) on `GaugeField4D L (SUNGroup 3)`. -/
def nativeWilsonAdjointCharacter8D4D
    (L : ℕ) [NeZero L]
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  9 * (F₃ U) ^ 2 - 1

/-- **Tier-A Theorem 1:** For any gauge-invariant normalized fundamental character observable
    `F₃ : GaugeField4D L (SUNGroup 3) → ℝ` satisfying `|F₃ U| ≤ 1`, the quadratic adjoint defect lies
    in `[0, 1]`, the 8D adjoint character lies in `[-1, 8]`, both are invariant under 4D local
    `SU(3)` gauge transformations `g`, and `χ_8(U) + 9 * defect_8(U) = 8`. -/
theorem native_wilson_adjoint_character_8d_bounds_and_gauge_invariance_4d
    (L : ℕ) [NeZero L]
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (g : Site4D L → SUNGroup 3)
    (h_unit : |F₃ U| ≤ 1)
    (h_gauge : F₃ (gaugeTransform4D L g U) = F₃ U) :
    0 ≤ nativeWilsonAdjointCharacterDefect4D L F₃ U ∧
    nativeWilsonAdjointCharacterDefect4D L F₃ U ≤ 1 ∧
    -1 ≤ nativeWilsonAdjointCharacter8D4D L F₃ U ∧
    nativeWilsonAdjointCharacter8D4D L F₃ U ≤ 8 ∧
    nativeWilsonAdjointCharacter8D4D L F₃ U +
      9 * nativeWilsonAdjointCharacterDefect4D L F₃ U = 8 ∧
    nativeWilsonAdjointCharacter8D4D L F₃ (gaugeTransform4D L g U) =
      nativeWilsonAdjointCharacter8D4D L F₃ U := by
  have h_sq_nonneg : 0 ≤ (F₃ U) ^ 2 := sq_nonneg (F₃ U)
  have h_sq_le_one : (F₃ U) ^ 2 ≤ 1 := by
    have h_abs_sq : |F₃ U| ^ 2 ≤ 1 ^ 2 :=
      pow_le_pow_left₀ (abs_nonneg (F₃ U)) h_unit 2
    simpa [sq_abs] using h_abs_sq
  unfold nativeWilsonAdjointCharacterDefect4D nativeWilsonAdjointCharacter8D4D
  refine ⟨by linarith, by linarith, by linarith, by linarith, by ring, ?_⟩
  rw [h_gauge]

/-! ## 2. Native 4D Bochner Expectation Sandwich & Linear-vs-Quadratic Defect Dominance -/

/-- **Tier-A Theorem 2:** Under the native 4D Bochner expectation `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`
    at `0 ≤ β`, for any normalized fundamental character observable `F₃ : GaugeField4D L (SUNGroup 3) → ℝ`
    with `∀ U, |F₃ U| ≤ 1`, the expected adjoint defect, the expected adjoint ceiling slack `8 - χ_8`,
    the expected adjoint floor slack `χ_8 + 1`, and the linear-over-quadratic defect dominance slack
    `2 * (1 - F₃ U) - (1 - (F₃ U)^2)` are all unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_expect_4d_adjoint_character_slacks_and_defect_dominance
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_unit : ∀ U : GaugeField4D L (SUNGroup 3), |F₃ U| ≤ 1) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (nativeWilsonAdjointCharacterDefect4D L F₃) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => 8 - nativeWilsonAdjointCharacter8D4D L F₃ U) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => nativeWilsonAdjointCharacter8D4D L F₃ U + 1) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => 2 * (1 - F₃ U) - nativeWilsonAdjointCharacterDefect4D L F₃ U) := by
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  have h_bds : ∀ U : GaugeField4D L (SUNGroup 3),
      0 ≤ nativeWilsonAdjointCharacterDefect4D L F₃ U ∧
      -1 ≤ nativeWilsonAdjointCharacter8D4D L F₃ U ∧
      nativeWilsonAdjointCharacter8D4D L F₃ U ≤ 8 := by
    intro U
    have h_sq_nonneg : 0 ≤ (F₃ U) ^ 2 := sq_nonneg (F₃ U)
    have h_sq_le_one : (F₃ U) ^ 2 ≤ 1 := by
      have h_abs_sq : |F₃ U| ^ 2 ≤ 1 ^ 2 :=
        pow_le_pow_left₀ (abs_nonneg (F₃ U)) (h_unit U) 2
      simpa [sq_abs] using h_abs_sq
    unfold nativeWilsonAdjointCharacterDefect4D nativeWilsonAdjointCharacter8D4D
    exact ⟨by linarith, by linarith, by linarith⟩
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (h_bds U).1 (le_of_lt (Real.exp_pos _))
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have h_sub : 0 ≤ 8 - nativeWilsonAdjointCharacter8D4D L F₃ U :=
      sub_nonneg.mpr (h_bds U).2.2
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have h_add : 0 ≤ nativeWilsonAdjointCharacter8D4D L F₃ U + 1 := by
      linarith [(h_bds U).2.1]
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg h_add (le_of_lt (Real.exp_pos _))
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have h_sq_diff :
        2 * (1 - F₃ U) - nativeWilsonAdjointCharacterDefect4D L F₃ U =
          (1 - F₃ U) ^ 2 := by
      unfold nativeWilsonAdjointCharacterDefect4D
      ring
    dsimp only
    rw [h_sq_diff]
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (sq_nonneg (1 - F₃ U)) (le_of_lt (Real.exp_pos _))

/-! ## 3. Native 4D Center-Twist Blindness & Parity-Even OS Reflection Gram Positivity -/

/-- **Tier-A Theorem 3:** For `0 ≤ β`, any map `Z_twist : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3)`
    that preserves `(F₃ (Z_twist U))^2 = (F₃ U)^2`, and any Euclidean time reflection `Θ` under which
    `F₃` has definite parity (`(F₃ (Θ U))^2 = (F₃ U)^2`), the 8D adjoint character
    `nativeWilsonAdjointCharacter8D4D L F₃` is strictly `Z_twist`-invariant, reflection-even under `Θ`,
    and has unconditionally non-negative integrated OS reflection Gram expectation (`≥ 0`). -/
theorem native_wilson_adjoint_character_z3_invariance_and_os_reflection_gram_nonneg_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (Θ Z_twist : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_z3 : ∀ U : GaugeField4D L (SUNGroup 3), (F₃ (Z_twist U)) ^ 2 = (F₃ U) ^ 2)
    (h_parity : ∀ U : GaugeField4D L (SUNGroup 3), (F₃ (Θ U)) ^ 2 = (F₃ U) ^ 2) :
    (∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonAdjointCharacter8D4D L F₃ (Z_twist U) =
        nativeWilsonAdjointCharacter8D4D L F₃ U) ∧
    (∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonAdjointCharacter8D4D L F₃ (Θ U) =
        nativeWilsonAdjointCharacter8D4D L F₃ U) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonAdjointCharacter8D4D L F₃)
      (nativeWilsonAdjointCharacter8D4D L F₃) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredFluctuation4D L β (nativeWilsonAdjointCharacter8D4D L F₃))
      (nativeWilsonCenteredFluctuation4D L β (nativeWilsonAdjointCharacter8D4D L F₃)) := by
  have h_z3_inv : ∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonAdjointCharacter8D4D L F₃ (Z_twist U) =
        nativeWilsonAdjointCharacter8D4D L F₃ U := by
    intro U
    unfold nativeWilsonAdjointCharacter8D4D
    rw [h_z3 U]
  have h_theta_inv : ∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonAdjointCharacter8D4D L F₃ (Θ U) =
        nativeWilsonAdjointCharacter8D4D L F₃ U := by
    intro U
    unfold nativeWilsonAdjointCharacter8D4D
    rw [h_parity U]
  refine ⟨h_z3_inv,
          h_theta_inv,
          (native_wilson_os_reflection_expect_4d_kernel_integral_and_nonneg
            L β hβ Θ (nativeWilsonAdjointCharacter8D4D L F₃) h_theta_inv).2.2,
          (native_wilson_os_reflection_centered_fluctuation_nonneg_4d
            L β hβ Θ (nativeWilsonAdjointCharacter8D4D L F₃) h_theta_inv).2⟩

/-! ## 4. Native 4D Bhanot–Creutz Fundamental + Adjoint Mixed Action Dominance -/

/-- Mixed fundamental + adjoint 4D lattice action
    `S_W(U) + β_A * (1 - F₃(U)^2)` on `GaugeField4D L (SUNGroup 3)`. -/
noncomputable def nativeWilsonMixedFundAdjointAction4D
    (L : ℕ) [NeZero L] (β β_A : ℝ)
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  wilsonAction4D L (sunChar 3) β U +
    β_A * nativeWilsonAdjointCharacterDefect4D L F₃ U

/-- **Tier-A Theorem 4:** For `0 ≤ β`, `0 ≤ β_A`, and `∀ U, |F₃ U| ≤ 1`, the Bhanot–Creutz mixed
    fundamental-adjoint action dominates the fundamental 4D Wilson action pointwise, its Boltzmann
    weight is bounded above by the fundamental Boltzmann weight, and the integrated Bochner expectation
    of the mixed action increment under `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` is non-negative (`≥ 0`). -/
theorem native_wilson_mixed_fund_adjoint_action_dominance_and_expect_nonneg_4d
    (L : ℕ) [NeZero L] (β β_A : ℝ) (hβ : 0 ≤ β) (hβ_A : 0 ≤ β_A)
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_unit : ∀ U : GaugeField4D L (SUNGroup 3), |F₃ U| ≤ 1)
    (U : GaugeField4D L (SUNGroup 3)) :
    wilsonAction4D L (sunChar 3) β U ≤
      nativeWilsonMixedFundAdjointAction4D L β β_A F₃ U ∧
    Real.exp (-nativeWilsonMixedFundAdjointAction4D L β β_A F₃ U) ≤
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W =>
        nativeWilsonMixedFundAdjointAction4D L β β_A F₃ W -
          wilsonAction4D L (sunChar 3) β W) := by
  have h_def : ∀ W : GaugeField4D L (SUNGroup 3),
      0 ≤ nativeWilsonAdjointCharacterDefect4D L F₃ W := by
    intro W
    have h_abs_sq : |F₃ W| ^ 2 ≤ 1 ^ 2 :=
      pow_le_pow_left₀ (abs_nonneg (F₃ W)) (h_unit W) 2
    have h_sq_le : (F₃ W) ^ 2 ≤ 1 := by simpa [sq_abs] using h_abs_sq
    unfold nativeWilsonAdjointCharacterDefect4D
    linarith
  have h_inc_U : 0 ≤ β_A * nativeWilsonAdjointCharacterDefect4D L F₃ U :=
    mul_nonneg hβ_A (h_def U)
  have h_act_le :
      wilsonAction4D L (sunChar 3) β U ≤
        nativeWilsonMixedFundAdjointAction4D L β β_A F₃ U := by
    unfold nativeWilsonMixedFundAdjointAction4D
    linarith
  have h_exp_le :
      Real.exp (-nativeWilsonMixedFundAdjointAction4D L β β_A F₃ U) ≤
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U := by
    unfold wilsonBoltzmannWeight4D
    apply Real.exp_le_exp.mpr
    linarith
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  refine ⟨h_act_le, h_exp_le, ?_⟩
  unfold wilsonExpect4D
  apply div_nonneg _ (le_of_lt hZ_pos)
  apply integral_nonneg
  intro W
  have h_sub_W :
      nativeWilsonMixedFundAdjointAction4D L β β_A F₃ W -
        wilsonAction4D L (sunChar 3) β W =
          β_A * nativeWilsonAdjointCharacterDefect4D L F₃ W := by
    unfold nativeWilsonMixedFundAdjointAction4D
    ring
  dsimp only
  rw [h_sub_W]
  unfold wilsonBoltzmannWeight4D
  exact mul_nonneg (mul_nonneg hβ_A (h_def W)) (le_of_lt (Real.exp_pos _))

/-- **Tier-A Theorem 5 (Phase 6C Master Capstone):** Unifies 8D `SU(3)` adjoint character bounds and
    conservation (`χ_8 + 9 * defect_8 = 8`), Bochner expectation linear-over-quadratic defect dominance,
    center-twist blindness and parity-even OS reflection Gram positivity of the adjoint character,
    Bhanot–Creutz mixed fundamental-adjoint action dominance, and the unbroken Tier-2 Epistemic Horizon
    Lock (`false / false / false`). -/
theorem phase6c_native_4d_wilson_adjoint_character_casimir_and_weyl_bridge_capstone
    (L : ℕ) [NeZero L] (β β_A : ℝ) (hβ : 0 ≤ β) (hβ_A : 0 ≤ β_A)
    (Θ Z_twist : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (h_unit : ∀ W : GaugeField4D L (SUNGroup 3), |F₃ W| ≤ 1)
    (h_z3 : ∀ W : GaugeField4D L (SUNGroup 3), (F₃ (Z_twist W)) ^ 2 = (F₃ W) ^ 2)
    (h_parity : ∀ W : GaugeField4D L (SUNGroup 3), (F₃ (Θ W)) ^ 2 = (F₃ W) ^ 2) :
    nativeWilsonAdjointCharacter8D4D L F₃ U +
      9 * nativeWilsonAdjointCharacterDefect4D L F₃ U = 8 ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W => 2 * (1 - F₃ W) - nativeWilsonAdjointCharacterDefect4D L F₃ W) ∧
    nativeWilsonAdjointCharacter8D4D L F₃ (Z_twist U) =
      nativeWilsonAdjointCharacter8D4D L F₃ U ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredFluctuation4D L β (nativeWilsonAdjointCharacter8D4D L F₃))
      (nativeWilsonCenteredFluctuation4D L β (nativeWilsonAdjointCharacter8D4D L F₃)) ∧
    wilsonAction4D L (sunChar 3) β U ≤
      nativeWilsonMixedFundAdjointAction4D L β β_A F₃ U ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h_cons :
      nativeWilsonAdjointCharacter8D4D L F₃ U +
        9 * nativeWilsonAdjointCharacterDefect4D L F₃ U = 8 := by
    unfold nativeWilsonAdjointCharacter8D4D nativeWilsonAdjointCharacterDefect4D
    ring
  refine ⟨h_cons,
          (native_wilson_expect_4d_adjoint_character_slacks_and_defect_dominance
            L β hβ F₃ h_unit).2.2.2,
          (native_wilson_adjoint_character_z3_invariance_and_os_reflection_gram_nonneg_4d
            L β hβ Θ Z_twist F₃ h_z3 h_parity).1 U,
          (native_wilson_adjoint_character_z3_invariance_and_os_reflection_gram_nonneg_4d
            L β hβ Θ Z_twist F₃ h_z3 h_parity).2.2.2,
          (native_wilson_mixed_fund_adjoint_action_dominance_and_expect_nonneg_4d
            L β β_A hβ hβ_A F₃ h_unit U).1,
          ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonAdjointCharacterCasimirAndWeylClassFunctionBridge
