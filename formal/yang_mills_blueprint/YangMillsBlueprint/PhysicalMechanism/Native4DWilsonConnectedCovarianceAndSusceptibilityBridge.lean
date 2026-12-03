import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge

/-!
# Phase 5B: Native 4D Bochner Connected Schwinger Covariance, Centered Fluctuation Variance & Action Susceptibility

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`wilsonAction4D`, `wilsonPartition4D`, or `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`
in its type signature (**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge

/-! ## 1. Native 4D Bochner Connected Two-Point Schwinger Covariance -/

/-- Integrated connected two-point Schwinger covariance `⟨F₁ F₂⟩_{L,β} - ⟨F₁⟩_{L,β} ⟨F₂⟩_{L,β}`
    defined directly on `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`. -/
noncomputable def nativeWilsonConnectedCov4D
    (L : ℕ) [NeZero L] (β : ℝ)
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => F₁ U * F₂ U) -
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F₁ *
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F₂

/-- **Tier-A Theorem 1:** For `0 ≤ β`, the native 4D Bochner connected covariance is symmetric
    under observable exchange, vanishes identically when the first observable is `fun _ => 0`, and
    satisfies the second-moment diagonal identity on `GaugeField4D L (SUNGroup 3)`. -/
theorem native_wilson_connected_cov_4d_symm_zero_and_diag
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ) :
    nativeWilsonConnectedCov4D L β F₁ F₂ =
      nativeWilsonConnectedCov4D L β F₂ F₁ ∧
    nativeWilsonConnectedCov4D L β (fun _ => 0) F₂ = 0 ∧
    nativeWilsonConnectedCov4D L β F₁ F₁ +
      (wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F₁) ^ 2 =
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => F₁ U * F₁ U) := by
  refine ⟨?_, ?_, ?_⟩
  · unfold nativeWilsonConnectedCov4D
    have h_prod : (fun U : GaugeField4D L (SUNGroup 3) => F₁ U * F₂ U) =
        (fun U : GaugeField4D L (SUNGroup 3) => F₂ U * F₁ U) := by
      funext U
      ring
    rw [h_prod, mul_comm (wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F₁)]
  · unfold nativeWilsonConnectedCov4D
    have h_zero_prod : (fun U : GaugeField4D L (SUNGroup 3) => (0 : ℝ) * F₂ U) =
        (fun _ : GaugeField4D L (SUNGroup 3) => (0 : ℝ)) := by
      funext U
      ring
    rw [h_zero_prod]
    have h0 : wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun _ => (0 : ℝ)) = 0 :=
      (native_wilson_expect_4d_const_eq L β 0 hβ).1
    rw [h0, zero_mul, sub_self]
  · unfold nativeWilsonConnectedCov4D
    ring

/-! ## 2. Native 4D Centered Fluctuation Variance Non-Negativity -/

/-- Centered observable fluctuation `F(U) - ⟨F⟩_{L,β}` on `GaugeField4D L (SUNGroup 3)`. -/
noncomputable def nativeWilsonCenteredFluctuation4D
    (L : ℕ) [NeZero L] (β : ℝ)
    (F : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  F U - wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F

/-- **Tier-A Theorem 2:** For `0 ≤ β` and every observable `F : GaugeField4D L (SUNGroup 3) → ℝ`,
    the integrated Bochner expectation of the squared centered fluctuation `(F(U) - ⟨F⟩_{L,β})^2`
    under `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` is unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_centered_fluctuation_sq_expect_nonneg_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F : GaugeField4D L (SUNGroup 3) → ℝ) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => (nativeWilsonCenteredFluctuation4D L β F U) ^ 2) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => nativeWilsonCenteredFluctuation4D L β F U *
        nativeWilsonCenteredFluctuation4D L β F U) := by
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  have h_int_sq :
      0 ≤ ∫ U : GaugeField4D L (SUNGroup 3),
        (nativeWilsonCenteredFluctuation4D L β F U) ^ 2 *
          wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U ∂(wilsonHaar4D L (SUNGroup 3)) := by
    apply integral_nonneg
    intro U
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _))
  have h_eq :
      (fun U : GaugeField4D L (SUNGroup 3) =>
        nativeWilsonCenteredFluctuation4D L β F U *
          nativeWilsonCenteredFluctuation4D L β F U) =
      (fun U : GaugeField4D L (SUNGroup 3) =>
        (nativeWilsonCenteredFluctuation4D L β F U) ^ 2) := by
    funext U
    ring
  have h_exp_nonneg :
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
        (fun U => (nativeWilsonCenteredFluctuation4D L β F U) ^ 2) := by
    unfold wilsonExpect4D
    exact div_nonneg h_int_sq (le_of_lt hZ_pos)
  refine ⟨h_exp_nonneg, ?_⟩
  rw [h_eq]
  exact h_exp_nonneg

/-! ## 3. Native 4D Bochner Integral Polarization / Young Inequality on `wilsonExpect4D` -/

/-- **Tier-A Theorem 3:** For `0 ≤ β` and any two 4D gauge observables
    `F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ`, both the difference-square and sum-square Bochner
    expectations under `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` are unconditionally non-negative. -/
theorem native_wilson_expect_4d_difference_and_sum_sq_nonneg
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => (F₁ U - F₂ U) ^ 2) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => (F₁ U + F₂ U) ^ 2) := by
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  constructor
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _))
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _))

/-! ## 4. Native 4D Wilson Action Susceptibility Non-Negativity -/

/-- Native 4D Wilson action fluctuation susceptibility (specific-heat variance)
    `⟨(S_W(U) - ⟨S_W⟩_{L,β})^2⟩_{L,β}` on `GaugeField4D L (SUNGroup 3)`. -/
noncomputable def nativeWilsonActionSusceptibility4D
    (L : ℕ) [NeZero L] (β : ℝ) : ℝ :=
  wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
    (fun U =>
      (nativeWilsonCenteredFluctuation4D L β
        (wilsonAction4D L (sunChar 3) β) U) ^ 2)

/-- **Tier-A Theorem 4:** For `0 ≤ β`, the native 4D `SU(3)` Wilson action susceptibility
    `nativeWilsonActionSusceptibility4D L β` is non-negative, and the second moment of the 4D
    Wilson action is non-negative. -/
theorem native_wilson_action_susceptibility_and_second_moment_nonneg_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    0 ≤ nativeWilsonActionSusceptibility4D L β ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => (wilsonAction4D L (sunChar 3) β U) ^ 2) := by
  refine ⟨?_, ?_⟩
  · unfold nativeWilsonActionSusceptibility4D
    exact (native_wilson_centered_fluctuation_sq_expect_nonneg_4d
      L β hβ (wilsonAction4D L (sunChar 3) β)).1
  · have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
      (native_wilson_free_energy_4d_nonneg L β hβ).2.1
    unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _))

/-- **Tier-A Theorem 5 (Phase 5B Master Capstone):** Unifies native 4D Bochner connected covariance
    symmetry, zero-observable annihilation, centered fluctuation variance non-negativity,
    polarization square non-negativity, 4D Wilson action susceptibility non-negativity, and the
    unbroken Tier-2 Epistemic Horizon Lock (`false / false / false`). -/
theorem phase5b_native_4d_wilson_connected_covariance_and_susceptibility_capstone
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ) :
    nativeWilsonConnectedCov4D L β F₁ F₂ =
      nativeWilsonConnectedCov4D L β F₂ F₁ ∧
    nativeWilsonConnectedCov4D L β (fun _ => 0) F₂ = 0 ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => (nativeWilsonCenteredFluctuation4D L β F₁ U) ^ 2) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => (F₁ U - F₂ U) ^ 2) ∧
    0 ≤ nativeWilsonActionSusceptibility4D L β ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  refine ⟨(native_wilson_connected_cov_4d_symm_zero_and_diag L β hβ F₁ F₂).1,
          (native_wilson_connected_cov_4d_symm_zero_and_diag L β hβ F₁ F₂).2.1,
          (native_wilson_centered_fluctuation_sq_expect_nonneg_4d L β hβ F₁).1,
          (native_wilson_expect_4d_difference_and_sum_sq_nonneg L β hβ F₁ F₂).1,
          (native_wilson_action_susceptibility_and_second_moment_nonneg_4d L β hβ).1,
          ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
