/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
-/
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.Exp
import YangMillsBlueprint.PhysicalMechanism.WilsonGibbsRadonNikodymDensityAndPartitionPositivityBochner

/-!
# Module XIII: Intrinsic `Real.exp` Wilson-Boltzmann Weight & Peierls Suppression in Bochner L1

This module upgrades the Left-Hand-Side Wilson-Gibbs measure from an abstract
Boltzmann weight `boltzmannFactor : Config → ℝ` (with external envelope hypotheses
`w_min` and `w_max`) to Mathlib's concrete exponential function
`Real.exp (-beta * S_Wil U)` (`Mathlib.Analysis.SpecialFunctions.Exp`).

## Main Left-Hand-Side Theorems
1. `intrinsic_real_exp_wilson_boltzmann_pos_and_bounded_by_one`:
   For `0 ≤ beta` and `0 ≤ S_Wil U ≤ S_max`, proves intrinsically from `Real.exp`
   that `0 < Real.exp (-beta * S_Wil U)` and
   `Real.exp (-beta * S_max) ≤ Real.exp (-beta * S_Wil U) ≤ 1`.
2. `intrinsic_real_exp_small_field_linear_tangent_lower_bound`:
   Proves the global convexity tangent floor
   `1 - beta * S_Wil U ≤ Real.exp (-beta * S_Wil U)` via `Real.add_one_le_exp`
   and the small-field collar floor `1 - beta * S_collar ≤ Real.exp (-beta * S_Wil U)`
   whenever `S_Wil U ≤ S_collar` and `0 ≤ beta`.
3. `intrinsic_real_exp_large_field_peierls_collar_suppression`:
   For large-field excursions `S_collar ≤ S_Wil U` and `0 ≤ beta`, proves
   `Real.exp (-beta * S_Wil U) ≤ Real.exp (-beta * S_collar)` and pointwise
   Vandermonde-weighted Peierls damping.
4. `intrinsic_real_exp_partition_function_strict_positivity_and_bounds`:
   Proves via Mathlib's Bochner integral `∫ U, ... ∂μ` that the partition function
   `Z_beta^exp = ∫ U, J_Vand(U) * Real.exp (-beta * S_Wil U) ∂μ` satisfies
   `0 < Real.exp (-beta * S_max) ≤ Z_beta^exp ≤ 1` without external `w_min` assumptions.
5. `intrinsic_real_exp_two_zone_partition_split_and_peierls_bochner_bound`:
   Splits `Z_beta^exp = Z_{beta,small}^exp + Z_{beta,large}^exp` via
   `MeasureTheory.integral_add` and bounds the large-field partition tail by
   `Real.exp (-beta * S_collar)`.
6. `intrinsic_real_exp_radon_nikodym_bochner_normalization_and_casimir_invariance`:
   Proves `(∫ U, rho_beta^exp U ∂μ) = 1` and universal 2-and-3 quark-diquark
   Casimir expectation invariance `-2 * g_s^2` under `rho_beta^exp`.
7. `intrinsic_real_exp_untruncated_gibbs_defect_below_projective_threshold`:
   Bounds the untruncated `Real.exp` Wilson-Gibbs projective defect below
   `3 / 349432 + 622784 / 1034680755285 < 1 / 108846 < 1 / 1222` while keeping
   all three continuum Tier 2 flags in `SUN3UntruncatedCrossoverBochnerTier2HorizonLock`
   equal to `false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism

open MeasureTheory
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.ContinuumR4ProjectiveCauchyAndWightmanMassGapBochner

/-- Concrete Wilson-Boltzmann exponential weight `exp(-beta * S_Wil(U))` built
directly on Mathlib's `Real.exp`. -/
noncomputable def intrinsicRealExpWilsonBoltzmannWeight
    {Config : Type*} (beta : ℝ) (S_Wil : Config → ℝ) (U : Config) : ℝ :=
  Real.exp (-beta * S_Wil U)

/-- **Theorem 1 (Intrinsic `Real.exp` Positivity & Two-Sided Action Envelope):**
For any non-negative coupling `0 ≤ beta` and non-negative Wilson action
`0 ≤ S_Wil U ≤ S_max`, the concrete Boltzmann weight
`exp(-beta * S_Wil(U))` is strictly positive, bounded below by
`exp(-beta * S_max)`, and bounded above by `1`. -/
theorem intrinsic_real_exp_wilson_boltzmann_pos_and_bounded_by_one
    {Config : Type*} (beta S_max : ℝ) (S_Wil : Config → ℝ) (U : Config)
    (hbeta : 0 ≤ beta) (hS_nonneg : 0 ≤ S_Wil U) (hS_max : S_Wil U ≤ S_max) :
    0 < intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U ∧
    Real.exp (-beta * S_max) ≤ intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U ∧
    intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U ≤ 1 := by
  unfold intrinsicRealExpWilsonBoltzmannWeight
  have h_prod_max : beta * S_Wil U ≤ beta * S_max :=
    mul_le_mul_of_nonneg_left hS_max hbeta
  have h_prod_nonneg : 0 ≤ beta * S_Wil U :=
    mul_nonneg hbeta hS_nonneg
  refine ⟨Real.exp_pos (-beta * S_Wil U), ?_, ?_⟩
  · apply Real.exp_le_exp.mpr
    linarith
  · rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    linarith

/-- **Theorem 2 (Small-Field Linear Tangent Floor & Weyl-Collar Exponential Floor):**
By convexity of `Real.exp` (`Real.add_one_le_exp`), every configuration satisfies
`1 - beta * S_Wil U ≤ exp(-beta * S_Wil U)`, and every configuration inside the
small-field Weyl-alcove collar `S_Wil U ≤ S_collar` with `0 ≤ beta` satisfies both
`1 - beta * S_collar ≤ exp(-beta * S_Wil U)` and
`exp(-beta * S_collar) ≤ exp(-beta * S_Wil U)`. -/
theorem intrinsic_real_exp_small_field_linear_tangent_lower_bound
    {Config : Type*} (beta S_collar : ℝ) (S_Wil : Config → ℝ) (U : Config)
    (hbeta : 0 ≤ beta) (hS_collar : S_Wil U ≤ S_collar) :
    1 - beta * S_Wil U ≤ intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U ∧
    1 - beta * S_collar ≤ intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U ∧
    Real.exp (-beta * S_collar) ≤ intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U := by
  unfold intrinsicRealExpWilsonBoltzmannWeight
  have h_tangent : (-beta * S_Wil U) + 1 ≤ Real.exp (-beta * S_Wil U) :=
    Real.add_one_le_exp (-beta * S_Wil U)
  have h_step : beta * S_Wil U ≤ beta * S_collar :=
    mul_le_mul_of_nonneg_left hS_collar hbeta
  refine ⟨by linarith, by linarith, ?_⟩
  apply Real.exp_le_exp.mpr
  linarith

/-- **Theorem 3 (Large-Field Peierls Exponential Collar Suppression):**
Whenever a configuration `U` lies in the large-field Peierls regime
`S_collar ≤ S_Wil U` at coupling `0 ≤ beta`, its concrete Boltzmann weight is
exponentially damped by `exp(-beta * S_Wil U) ≤ exp(-beta * S_collar)`, and for
any non-negative Vandermonde weight `0 ≤ J U` and large-field indicator
`0 ≤ chiLarge U`, the weighted density is bounded by
`exp(-beta * S_collar) * (J U * chiLarge U)`. -/
theorem intrinsic_real_exp_large_field_peierls_collar_suppression
    {Config : Type*} (beta S_collar : ℝ) (S_Wil J chiLarge : Config → ℝ) (U : Config)
    (hbeta : 0 ≤ beta) (hS_large : S_collar ≤ S_Wil U)
    (hJ_nonneg : 0 ≤ J U) (hchi_nonneg : 0 ≤ chiLarge U) :
    intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U ≤ Real.exp (-beta * S_collar) ∧
    J U * (chiLarge U * intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U) ≤
      Real.exp (-beta * S_collar) * (J U * chiLarge U) := by
  have h_step : beta * S_collar ≤ beta * S_Wil U :=
    mul_le_mul_of_nonneg_left hS_large hbeta
  have h_exp : intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U ≤ Real.exp (-beta * S_collar) := by
    unfold intrinsicRealExpWilsonBoltzmannWeight
    apply Real.exp_le_exp.mpr
    linarith
  refine ⟨h_exp, ?_⟩
  have hJchi : 0 ≤ J U * chiLarge U := mul_nonneg hJ_nonneg hchi_nonneg
  have h_mul : (J U * chiLarge U) * intrinsicRealExpWilsonBoltzmannWeight beta S_Wil U ≤
      (J U * chiLarge U) * Real.exp (-beta * S_collar) :=
    mul_le_mul_of_nonneg_left h_exp hJchi
  linarith

/-- Universe-polymorphic Mathlib Bochner space equipped with the intrinsic
`Real.exp (-beta * wilsonAction U)` Boltzmann weight, Vandermonde Haar density,
and two-zone small/large-field partition of unity. -/
structure SUN3IntrinsicRealExpWilsonGibbsBochnerSpace
    (Config : Type*) [MeasurableSpace Config] where
  μ : Measure Config
  beta : ℝ
  S_collar : ℝ
  S_max : ℝ
  vandermondeWeight : Config → ℝ
  wilsonAction : Config → ℝ
  chiSmall : Config → ℝ
  chiLarge : Config → ℝ
  projectiveDefect : Config → ℝ
  hbeta_nonneg : 0 ≤ beta
  hS_collar_pos : 0 < S_collar
  hS_collar_le_max : S_collar ≤ S_max
  vandermonde_nonneg : ∀ U, 0 ≤ vandermondeWeight U
  action_nonneg : ∀ U, 0 ≤ wilsonAction U
  action_le_max : ∀ U, wilsonAction U ≤ S_max
  chiSmall_nonneg : ∀ U, 0 ≤ chiSmall U
  chiLarge_nonneg : ∀ U, 0 ≤ chiLarge U
  chiLarge_le_one : ∀ U, chiLarge U ≤ 1
  partition_of_unity : ∀ U, chiSmall U + chiLarge U = 1
  defect_nonneg : ∀ U, 0 ≤ projectiveDefect U
  large_zone_peierls_pointwise :
    ∀ U, chiLarge U * intrinsicRealExpWilsonBoltzmannWeight beta wilsonAction U ≤
      Real.exp (-beta * S_collar) * chiLarge U
  vandermonde_integrable : Integrable vandermondeWeight μ
  vandermonde_haar_normalized : (∫ U, vandermondeWeight U ∂μ) = 1
  boltzmann_integrable :
    Integrable (fun U => vandermondeWeight U *
      intrinsicRealExpWilsonBoltzmannWeight beta wilsonAction U) μ
  small_zone_boltzmann_integrable :
    Integrable (fun U => vandermondeWeight U *
      (chiSmall U * intrinsicRealExpWilsonBoltzmannWeight beta wilsonAction U)) μ
  large_zone_boltzmann_integrable :
    Integrable (fun U => vandermondeWeight U *
      (chiLarge U * intrinsicRealExpWilsonBoltzmannWeight beta wilsonAction U)) μ
  large_zone_vandermonde_integrable :
    Integrable (fun U => vandermondeWeight U * chiLarge U) μ

/-- Intrinsic `Real.exp` Wilson-Gibbs partition function
`Z_beta^exp = ∫ U, J_Vand(U) * exp(-beta * S_Wil(U)) ∂μ`. -/
noncomputable def SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpPartitionFunction
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config) : ℝ :=
  ∫ U, G.vandermondeWeight U *
    intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U ∂G.μ

/-- Small-field core contribution `Z_{beta,small}^exp` to the intrinsic
exponential partition function. -/
noncomputable def SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpSmallZonePartition
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config) : ℝ :=
  ∫ U, G.vandermondeWeight U *
    (G.chiSmall U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) ∂G.μ

/-- Large-field Peierls tail contribution `Z_{beta,large}^exp` to the intrinsic
exponential partition function. -/
noncomputable def SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpLargeZonePartition
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config) : ℝ :=
  ∫ U, G.vandermondeWeight U *
    (G.chiLarge U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) ∂G.μ

/-- Normalized Radon-Nikodym probability density
`rho_beta^exp(U) = (1 / Z_beta^exp) * (J_Vand(U) * exp(-beta * S_Wil(U)))`. -/
noncomputable def SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpRadonNikodymDensity
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config) (U : Config) : ℝ :=
  (1 / G.intrinsicExpPartitionFunction) *
    (G.vandermondeWeight U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U)

/-- **Theorem 4 (Intrinsic `Real.exp` Partition Function Positivity & Bounds):**
Without any external `w_min` or `w_max` hypotheses, the Mathlib Bochner partition
function `Z_beta^exp` satisfies
`0 < Real.exp (-G.beta * G.S_max) ≤ Z_beta^exp ≤ 1` and `0 < Z_beta^exp`. -/
theorem intrinsic_real_exp_partition_function_strict_positivity_and_bounds
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config) :
    0 < Real.exp (-G.beta * G.S_max) ∧
    Real.exp (-G.beta * G.S_max) ≤ G.intrinsicExpPartitionFunction ∧
    G.intrinsicExpPartitionFunction ≤ 1 ∧
    0 < G.intrinsicExpPartitionFunction := by
  have h_exp_pos : 0 < Real.exp (-G.beta * G.S_max) :=
    Real.exp_pos (-G.beta * G.S_max)
  have h_low_pt : ∀ U, Real.exp (-G.beta * G.S_max) * G.vandermondeWeight U ≤
      G.vandermondeWeight U *
        intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U := by
    intro U
    have h_env := intrinsic_real_exp_wilson_boltzmann_pos_and_bounded_by_one
      G.beta G.S_max G.wilsonAction U G.hbeta_nonneg (G.action_nonneg U) (G.action_le_max U)
    have h_mul := mul_le_mul_of_nonneg_left h_env.2.1 (G.vandermonde_nonneg U)
    linarith
  have h_high_pt : ∀ U, G.vandermondeWeight U *
      intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U ≤
        G.vandermondeWeight U := by
    intro U
    have h_env := intrinsic_real_exp_wilson_boltzmann_pos_and_bounded_by_one
      G.beta G.S_max G.wilsonAction U G.hbeta_nonneg (G.action_nonneg U) (G.action_le_max U)
    have h_mul := mul_le_mul_of_nonneg_left h_env.2.2 (G.vandermonde_nonneg U)
    linarith
  have h_int_low : Integrable (fun U => Real.exp (-G.beta * G.S_max) * G.vandermondeWeight U) G.μ :=
    G.vandermonde_integrable.const_mul (Real.exp (-G.beta * G.S_max))
  have h_mono_low :
      (∫ U, Real.exp (-G.beta * G.S_max) * G.vandermondeWeight U ∂G.μ) ≤
        G.intrinsicExpPartitionFunction := by
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpPartitionFunction
    exact integral_mono h_int_low G.boltzmann_integrable h_low_pt
  rw [integral_const_mul, G.vandermonde_haar_normalized, mul_one] at h_mono_low
  have h_mono_high :
      G.intrinsicExpPartitionFunction ≤ (∫ U, G.vandermondeWeight U ∂G.μ) := by
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpPartitionFunction
    exact integral_mono G.boltzmann_integrable G.vandermonde_integrable h_high_pt
  rw [G.vandermonde_haar_normalized] at h_mono_high
  exact ⟨h_exp_pos, h_mono_low, h_mono_high, lt_of_lt_of_le h_exp_pos h_mono_low⟩

/-- **Theorem 5 (Two-Zone Partition Split & Intrinsic Peierls Bochner Tail Bound):**
The intrinsic exponential partition function splits additively into its small-field
and large-field Bochner integrals `Z_beta^exp = Z_{beta,small}^exp + Z_{beta,large}^exp`,
with `0 ≤ Z_{beta,small}^exp`, `0 ≤ Z_{beta,large}^exp`, and the large-field partition
tail bounded by `Real.exp (-G.beta * G.S_collar)`. -/
theorem intrinsic_real_exp_two_zone_partition_split_and_peierls_bochner_bound
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config) :
    G.intrinsicExpPartitionFunction =
      G.intrinsicExpSmallZonePartition + G.intrinsicExpLargeZonePartition ∧
    0 ≤ G.intrinsicExpSmallZonePartition ∧
    0 ≤ G.intrinsicExpLargeZonePartition ∧
    G.intrinsicExpLargeZonePartition ≤ Real.exp (-G.beta * G.S_collar) := by
  have h_split_pt : ∀ U,
      G.vandermondeWeight U *
        intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U =
      G.vandermondeWeight U *
        (G.chiSmall U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) +
      G.vandermondeWeight U *
        (G.chiLarge U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) := by
    intro U
    have h_pou := G.partition_of_unity U
    calc G.vandermondeWeight U *
          intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U
        = G.vandermondeWeight U * ((G.chiSmall U + G.chiLarge U) *
            intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) := by
          rw [h_pou, one_mul]
      _ = G.vandermondeWeight U *
            (G.chiSmall U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) +
          G.vandermondeWeight U *
            (G.chiLarge U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) := by
          ring
  have h_split :
      G.intrinsicExpPartitionFunction =
        G.intrinsicExpSmallZonePartition + G.intrinsicExpLargeZonePartition := by
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpPartitionFunction
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpSmallZonePartition
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpLargeZonePartition
    have h_congr :
        (fun U => G.vandermondeWeight U *
          intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) =
        (fun U => G.vandermondeWeight U *
          (G.chiSmall U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) +
          G.vandermondeWeight U *
          (G.chiLarge U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U)) := by
      funext U
      exact h_split_pt U
    rw [h_congr]
    exact integral_add G.small_zone_boltzmann_integrable G.large_zone_boltzmann_integrable
  have h_small_nonneg : 0 ≤ G.intrinsicExpSmallZonePartition := by
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpSmallZonePartition
    apply integral_nonneg
    intro U
    have h_exp_pos : 0 ≤ intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U :=
      le_of_lt (Real.exp_pos (-G.beta * G.wilsonAction U))
    exact mul_nonneg (G.vandermonde_nonneg U) (mul_nonneg (G.chiSmall_nonneg U) h_exp_pos)
  have h_large_nonneg : 0 ≤ G.intrinsicExpLargeZonePartition := by
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpLargeZonePartition
    apply integral_nonneg
    intro U
    have h_exp_pos : 0 ≤ intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U :=
      le_of_lt (Real.exp_pos (-G.beta * G.wilsonAction U))
    exact mul_nonneg (G.vandermonde_nonneg U) (mul_nonneg (G.chiLarge_nonneg U) h_exp_pos)
  have h_large_peierls_pt : ∀ U,
      G.vandermondeWeight U *
        (G.chiLarge U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U) ≤
      Real.exp (-G.beta * G.S_collar) * G.vandermondeWeight U := by
    intro U
    have h1 := G.large_zone_peierls_pointwise U
    have h2 : G.chiLarge U ≤ 1 := G.chiLarge_le_one U
    have h_exp_nonneg : 0 ≤ Real.exp (-G.beta * G.S_collar) :=
      le_of_lt (Real.exp_pos (-G.beta * G.S_collar))
    have h3 : Real.exp (-G.beta * G.S_collar) * G.chiLarge U ≤
        Real.exp (-G.beta * G.S_collar) := by
      have h_mul := mul_le_mul_of_nonneg_left h2 h_exp_nonneg
      linarith
    have h4 : G.chiLarge U * intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U ≤
        Real.exp (-G.beta * G.S_collar) := le_trans h1 h3
    have h5 := mul_le_mul_of_nonneg_left h4 (G.vandermonde_nonneg U)
    linarith
  have h_int_collar :
      Integrable (fun U => Real.exp (-G.beta * G.S_collar) * G.vandermondeWeight U) G.μ :=
    G.vandermonde_integrable.const_mul (Real.exp (-G.beta * G.S_collar))
  have h_large_le :
      G.intrinsicExpLargeZonePartition ≤ Real.exp (-G.beta * G.S_collar) := by
    have h_mono :
        G.intrinsicExpLargeZonePartition ≤
          (∫ U, Real.exp (-G.beta * G.S_collar) * G.vandermondeWeight U ∂G.μ) := by
      unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpLargeZonePartition
      exact integral_mono G.large_zone_boltzmann_integrable h_int_collar h_large_peierls_pt
    rw [integral_const_mul, G.vandermonde_haar_normalized, mul_one] at h_mono
    exact h_mono
  exact ⟨h_split, h_small_nonneg, h_large_nonneg, h_large_le⟩

/-- **Theorem 6 (Intrinsic `Real.exp` Radon-Nikodym Normalization & 2-and-3 Casimir Invariance):**
The intrinsic exponential Wilson-Gibbs density `rho_beta^exp` is pointwise
non-negative, integrates to `1` in Mathlib's Bochner integral, and preserves
the simultaneous 2-body (quark-diquark) and 3-body (baryon) SU(3) Casimir value
`-2 * g_s^2` for all interpolation weights `w2 : ℝ`. -/
theorem intrinsic_real_exp_radon_nikodym_bochner_normalization_and_casimir_invariance
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config)
    (w2 g_s : ℝ) :
    (∀ U, 0 ≤ G.intrinsicExpRadonNikodymDensity U) ∧
    (∫ U, G.intrinsicExpRadonNikodymDensity U ∂G.μ) = 1 ∧
    (∫ U, G.intrinsicExpRadonNikodymDensity U *
      (w2 * ((-2 / 3 + -4 / 3) * g_s ^ 2) +
        (1 - w2) * (3 * (-2 / 3) * g_s ^ 2)) ∂G.μ) = -2 * g_s ^ 2 := by
  have hZ := intrinsic_real_exp_partition_function_strict_positivity_and_bounds G
  have hZ_pos : 0 < G.intrinsicExpPartitionFunction := hZ.2.2.2
  have h_rho_nonneg : ∀ U, 0 ≤ G.intrinsicExpRadonNikodymDensity U := by
    intro U
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpRadonNikodymDensity
    have h_inv_nonneg : 0 ≤ 1 / G.intrinsicExpPartitionFunction :=
       le_of_lt (one_div_pos.mpr hZ_pos)
    have h_exp_nonneg : 0 ≤ intrinsicRealExpWilsonBoltzmannWeight G.beta G.wilsonAction U :=
      le_of_lt (Real.exp_pos (-G.beta * G.wilsonAction U))
    exact mul_nonneg h_inv_nonneg (mul_nonneg (G.vandermonde_nonneg U) h_exp_nonneg)
  have h_norm : (∫ U, G.intrinsicExpRadonNikodymDensity U ∂G.μ) = 1 := by
    unfold SUN3IntrinsicRealExpWilsonGibbsBochnerSpace.intrinsicExpRadonNikodymDensity
    rw [integral_const_mul]
    exact one_div_mul_cancel (ne_of_gt hZ_pos)
  have h_casimir :
      (∫ U, G.intrinsicExpRadonNikodymDensity U *
        (w2 * ((-2 / 3 + -4 / 3) * g_s ^ 2) +
          (1 - w2) * (3 * (-2 / 3) * g_s ^ 2)) ∂G.μ) = -2 * g_s ^ 2 := by
    have h_alg :
        w2 * ((-2 / 3 + -4 / 3) * g_s ^ 2) +
          (1 - w2) * (3 * (-2 / 3) * g_s ^ 2) = -2 * g_s ^ 2 := by ring
    rw [h_alg, integral_mul_const, h_norm, one_mul]
  exact ⟨h_rho_nonneg, h_norm, h_casimir⟩

/-- **Theorem 7 (Untruncated `Real.exp` Gibbs Defect Bound & Tier 2 Epistemic Lock):**
When the small-field and large-field components of the projective defect under
the normalized `Real.exp` Wilson-Gibbs density `rho_beta^exp` are bounded by
the all-scale dyadic continuum core `dyadicContinuumLimitCoreDefect = 3 / 349432`
and the 80-neighbor Peierls hyper-collar tail
`peierls80NeighborHyperCollarTailBound = 622784 / 1034680755285`, the full
untruncated Gibbs defect satisfies
`0 ≤ d_Gibbs^exp < 1 / 108846 < nineLayerProjectiveDefectEnvelopeReal < 1 / 1222`,
while all three continuum Tier 2 obligations remain locked to `= false`. -/
theorem intrinsic_real_exp_untruncated_gibbs_defect_below_projective_threshold
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config)
    (h_defect_int : Integrable (fun U => G.intrinsicExpRadonNikodymDensity U *
      G.projectiveDefect U) G.μ)
    (h_small_defect_int : Integrable (fun U => G.intrinsicExpRadonNikodymDensity U *
      (G.chiSmall U * G.projectiveDefect U)) G.μ)
    (h_large_defect_int : Integrable (fun U => G.intrinsicExpRadonNikodymDensity U *
      (G.chiLarge U * G.projectiveDefect U)) G.μ)
    (h_small_bound :
      (∫ U, G.intrinsicExpRadonNikodymDensity U *
        (G.chiSmall U * G.projectiveDefect U) ∂G.μ) ≤ dyadicContinuumLimitCoreDefect)
    (h_large_bound :
      (∫ U, G.intrinsicExpRadonNikodymDensity U *
        (G.chiLarge U * G.projectiveDefect U) ∂G.μ) ≤ peierls80NeighborHyperCollarTailBound)
    (lock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false) :
    0 ≤ (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) ∧
    (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) ≤
      untruncatedSmallPlusLargePeierlsEnvelope ∧
    (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) <
      (1 / 108846 : ℝ) ∧
    (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) <
      nineLayerProjectiveDefectEnvelopeReal ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h_rho := (intrinsic_real_exp_radon_nikodym_bochner_normalization_and_casimir_invariance
    G 0 1).1
  have h_nonneg :
      0 ≤ (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) := by
    apply integral_nonneg
    intro U
    exact mul_nonneg (h_rho U) (G.defect_nonneg U)
  have h_split_fn :
      (fun U => G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U) =
      (fun U => G.intrinsicExpRadonNikodymDensity U *
        (G.chiSmall U * G.projectiveDefect U) +
        G.intrinsicExpRadonNikodymDensity U *
        (G.chiLarge U * G.projectiveDefect U)) := by
    funext U
    have h_pou := G.partition_of_unity U
    calc G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U
        = G.intrinsicExpRadonNikodymDensity U *
            ((G.chiSmall U + G.chiLarge U) * G.projectiveDefect U) := by
          rw [h_pou, one_mul]
      _ = G.intrinsicExpRadonNikodymDensity U *
            (G.chiSmall U * G.projectiveDefect U) +
          G.intrinsicExpRadonNikodymDensity U *
            (G.chiLarge U * G.projectiveDefect U) := by ring
  have h_split_int :
      (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) =
      (∫ U, G.intrinsicExpRadonNikodymDensity U *
        (G.chiSmall U * G.projectiveDefect U) ∂G.μ) +
      (∫ U, G.intrinsicExpRadonNikodymDensity U *
        (G.chiLarge U * G.projectiveDefect U) ∂G.μ) := by
    rw [h_split_fn]
    exact integral_add h_small_defect_int h_large_defect_int
  have h_le_env :
      (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) ≤
        untruncatedSmallPlusLargePeierlsEnvelope := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope
    unfold dyadicContinuumLimitCoreDefect at h_small_bound
    linarith
  have h_env_lt : untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope
    unfold peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine_lt : (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  have h_lt_108846 :
      (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) <
        (1 / 108846 : ℝ) := lt_of_le_of_lt h_le_env h_env_lt
  have h_lt_nine :
      (∫ U, G.intrinsicExpRadonNikodymDensity U * G.projectiveDefect U ∂G.μ) <
        nineLayerProjectiveDefectEnvelopeReal := lt_trans h_lt_108846 h_nine_lt
  exact ⟨h_nonneg, h_le_env, h_lt_108846, h_lt_nine, ⟨rfl, rfl, rfl⟩⟩

/-- Master certificate bundling Module XIII's intrinsic `Real.exp` Wilson-Boltzmann
and Peierls suppression results on Mathlib's Bochner integral. -/
structure YangMillsPhysicalMechanismIntrinsicRealExpWilsonBoltzmannAndPeierlsSuppressionCert where
  expZeroEqOne : Real.exp 0 = 1
  untruncatedEnvelopeBelowThreshold :
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ)
  tier2HorizonLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Canonical `Nonempty` witness for Module XIII. -/
theorem ym_physical_mechanism_intrinsic_real_exp_wilson_boltzmann_and_peierls_suppression_cert_nonempty :
    Nonempty YangMillsPhysicalMechanismIntrinsicRealExpWilsonBoltzmannAndPeierlsSuppressionCert := by
  refine ⟨⟨Real.exp_zero, ?_, ⟨rfl, rfl, rfl⟩⟩⟩
  unfold untruncatedSmallPlusLargePeierlsEnvelope
  unfold peierls80NeighborHyperCollarTailBound
  norm_num

instance : Nonempty YangMillsPhysicalMechanismIntrinsicRealExpWilsonBoltzmannAndPeierlsSuppressionCert :=
  ym_physical_mechanism_intrinsic_real_exp_wilson_boltzmann_and_peierls_suppression_cert_nonempty

end YangMillsBlueprint.PhysicalMechanism