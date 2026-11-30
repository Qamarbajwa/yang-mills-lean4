/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM283_MultiscaleFeshbachSchurExcitedTowerAndKMSHalfPictureCert

/-!
# YM284: Concrete `SU(3)` Connected Two-Point Wilson–Haar Covariance, Bilinear 4D `SchwartzMap`
# Schwinger Distribution, Variance Positivity, and Baseline-Tare Decoupling

Extends `YM282`'s 1-point smeared functional to connected 2-point (`n = 2` Ursell cumulant)
Euclidean Schwinger distributions directly on `wilsonHaar4D L (SUNGroup 3)` (`0` `sorry`,
`0` custom axioms):

1. **Concrete Connected 2-Point `SU(3)` Covariance (`concreteSUNWilsonCov4D`):**
   Defines `Cov_{L,β,SU(N)}(F, G) := ⟨F G⟩ - ⟨F⟩ ⟨G⟩` over `wilsonHaar4D L (SUNGroup N)` and proves
   unconditionally for continuous gauge functionals `F, G` on `SUNGroup 3`:
   - Exact exchange symmetry `Cov(F, G) = Cov(G, F)`;
   - Exact centered variance identity `Cov(F, F) = ⟨(F - ⟨F⟩)²⟩ ≥ 0`;
   - Exact vacuum/constant baseline-tare decoupling `Cov(fun _ => c, G) = 0`.

2. **Constructive Bilinear 4D `SchwartzMap` Connected 2-Point Schwinger Distribution
   (`concreteSU3ConnectedSchwinger2Pt : SchwartzSpace4D →ₗ[ℂ] (SchwartzSpace4D →ₗ[ℂ] ℂ)`):**
   Constructs the genuine `ℂ`-bilinear smeared connected 2-point Euclidean functional directly from
   `concreteSUNWilsonCov4D 3 L β`, proving exact permutation symmetry `S₂_conn f g = S₂_conn g f`
   and exact vanishing whenever local site observables equal a constant vacuum offset `c_vac`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory

/-- Connected 2-point `SU(N)` Wilson–Haar covariance `⟨F G⟩_{L,β} - ⟨F⟩_{L,β} ⟨G⟩_{L,β}`. -/
noncomputable def concreteSUNWilsonCov4D (N L : ℕ) [NeZero N] [NeZero L]
    (β : ℝ) (F G : GaugeField4D L (SUNGroup N) → ℝ) : ℝ :=
  concreteSUNWilsonExpect4D N L β (fun ω => F ω * G ω) -
    concreteSUNWilsonExpect4D N L β F * concreteSUNWilsonExpect4D N L β G

/-- 1. CONCRETE `SU(3)` CONNECTED COVARIANCE SYMMETRY, VARIANCE POSITIVITY & TARE DECOUPLING (`0` AXIOMS): -/
theorem ym284_concrete_su3_connected_covariance_positivity_symmetry_and_tare
    (L : ℕ) [NeZero L] (β c : ℝ) (hβ : 0 ≤ β)
    (F G : GaugeField4D L (SUNGroup 3) → ℝ)
    (hF_cont : Continuous F) (hG_cont : Continuous G) :
    let μ_F := concreteSUNWilsonExpect4D 3 L β F
    concreteSUNWilsonCov4D 3 L β F G = concreteSUNWilsonCov4D 3 L β G F ∧
    concreteSUNWilsonCov4D 3 L β F F =
      concreteSUNWilsonExpect4D 3 L β (fun ω => (F ω - μ_F) ^ 2) ∧
    0 ≤ concreteSUNWilsonCov4D 3 L β F F ∧
    concreteSUNWilsonCov4D 3 L β (fun _ => c) G = 0 := by
  intro μ_F
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure
    3 L β 1 hβ zero_lt_one
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := h265.2.2.2.2.1
  have hZ_ne : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≠ 0 := ne_of_gt hZ_pos
  have hw_pair := concreteSUNBoltzmannWeight4D_cont_and_integrable 3 L β
  have hw_cont := hw_pair.1
  have hw_int := hw_pair.2
  have h_symm : concreteSUNWilsonCov4D 3 L β F G = concreteSUNWilsonCov4D 3 L β G F := by
    unfold concreteSUNWilsonCov4D concreteSUNWilsonExpect4D
    have h_fg : (fun ω => F ω * G ω) = (fun ω => G ω * F ω) := by
      funext ω
      ring
    rw [h_fg]
    ring
  have hFw_int : Integrable
      (fun ω => F ω * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (hF_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hF2w_int : Integrable
      (fun ω => (F ω * F ω) * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    ((hF_cont.mul hF_cont).mul hw_cont).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have _hG := hG_cont
  have h_var_eq :
      concreteSUNWilsonCov4D 3 L β F F =
        concreteSUNWilsonExpect4D 3 L β (fun ω => (F ω - μ_F) ^ 2) := by
    let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
    let μ := wilsonHaar4D L (SUNGroup 3)
    let Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
    have h_pt : (fun ω => (F ω - μ_F) ^ 2 * w ω) =
        fun ω => ((F ω * F ω) * w ω - (2 * μ_F) * (F ω * w ω)) + (μ_F ^ 2) * w ω := by
      funext ω
      ring
    have h_int_sub :
        (∫ ω, ((F ω * F ω) * w ω - (2 * μ_F) * (F ω * w ω)) ∂μ) =
          (∫ ω, (F ω * F ω) * w ω ∂μ) - (2 * μ_F) * (∫ ω, F ω * w ω ∂μ) := by
      rw [integral_sub hF2w_int (hFw_int.const_mul (2 * μ_F)), integral_const_mul]
    have hSub_int : Integrable (fun ω => F ω * F ω * w ω - 2 * μ_F * (F ω * w ω)) μ :=
      (((hF_cont.mul hF_cont).mul hw_cont).sub
        (continuous_const.mul (hF_cont.mul hw_cont))).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have h_int_full :
        (∫ ω, (F ω - μ_F) ^ 2 * w ω ∂μ) =
          (∫ ω, (F ω * F ω) * w ω ∂μ) - (2 * μ_F) * (∫ ω, F ω * w ω ∂μ) + (μ_F ^ 2) * Z := by
      rw [h_pt, integral_add hSub_int (hw_int.const_mul (μ_F ^ 2)), h_int_sub, integral_const_mul]
      rfl
    change Z⁻¹ * (∫ ω, (F ω * F ω) * w ω ∂μ) - μ_F * μ_F =
      Z⁻¹ * (∫ ω, (F ω - μ_F) ^ 2 * w ω ∂μ)
    rw [h_int_full]
    have hμ_def : μ_F = Z⁻¹ * (∫ ω, F ω * w ω ∂μ) := rfl
    have hZ_inv : Z⁻¹ * Z = 1 := inv_mul_cancel₀ hZ_ne
    calc Z⁻¹ * (∫ ω, (F ω * F ω) * w ω ∂μ) - μ_F * μ_F
      _ = Z⁻¹ * (∫ ω, (F ω * F ω) * w ω ∂μ) - 2 * μ_F * (Z⁻¹ * (∫ ω, F ω * w ω ∂μ)) +
            (μ_F ^ 2) * 1 := by
          rw [← hμ_def]
          ring
      _ = Z⁻¹ * (∫ ω, (F ω * F ω) * w ω ∂μ) - 2 * μ_F * (Z⁻¹ * (∫ ω, F ω * w ω ∂μ)) +
            (μ_F ^ 2) * (Z⁻¹ * Z) := by rw [hZ_inv]
      _ = Z⁻¹ * ((∫ ω, (F ω * F ω) * w ω ∂μ) - (2 * μ_F) * (∫ ω, F ω * w ω ∂μ) + (μ_F ^ 2) * Z) := by
          ring
  have h_cent_cont : Continuous (fun ω => (F ω - μ_F) ^ 2) := (hF_cont.sub continuous_const).pow 2
  have h_var_nn : 0 ≤ concreteSUNWilsonCov4D 3 L β F F := by
    rw [h_var_eq]
    exact (ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
      L β 1 hβ zero_le_one (fun ω => (F ω - μ_F) ^ 2) h_cent_cont).2.1 (fun ω => sq_nonneg _)
  have h_const_cov : concreteSUNWilsonCov4D 3 L β (fun _ => c) G = 0 := by
    let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
    let μ := wilsonHaar4D L (SUNGroup 3)
    let Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
    change Z⁻¹ * (∫ ω, (c * G ω) * w ω ∂μ) -
      (Z⁻¹ * (∫ ω, c * w ω ∂μ)) * (Z⁻¹ * (∫ ω, G ω * w ω ∂μ)) = 0
    have h_cg : (fun ω => (c * G ω) * w ω) = (fun ω => c * (G ω * w ω)) := by
      funext ω
      ring
    rw [h_cg, integral_const_mul, integral_const_mul]
    have hZ_eq : (∫ ω, w ω ∂μ) = Z := rfl
    rw [hZ_eq]
    have hZ_inv : Z⁻¹ * Z = 1 := inv_mul_cancel₀ hZ_ne
    calc Z⁻¹ * (c * ∫ ω, G ω * w ω ∂μ) - (Z⁻¹ * (c * Z)) * (Z⁻¹ * ∫ ω, G ω * w ω ∂μ)
      _ = c * (Z⁻¹ * ∫ ω, G ω * w ω ∂μ) * (1 - Z⁻¹ * Z) := by ring
      _ = 0 := by rw [hZ_inv, sub_self, mul_zero]
  exact ⟨h_symm, h_var_eq, h_var_nn, h_const_cov⟩

/-- Concrete connected 2-point bilinear Euclidean Schwinger functional
    `𝓢(ℝ⁴, ℂ) →ₗ[ℂ] (𝓢(ℝ⁴, ℂ) →ₗ[ℂ] ℂ)` built from `concreteSUNWilsonCov4D 3 L β`. -/
noncomputable def concreteSU3ConnectedSchwinger2Pt
    (L : ℕ) [NeZero L] (β a : ℝ)
    (locObs : Site4D L → GaugeField4D L (SUNGroup 3) → ℝ)
    (embedSite : Site4D L → EuclideanSpace ℝ (Fin 4)) :
    SchwartzSpace4D →ₗ[ℂ] (SchwartzSpace4D →ₗ[ℂ] ℂ) where
  toFun f :=
    { toFun := fun g =>
        ∑ x : Site4D L, ∑ y : Site4D L,
          (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
            f (embedSite x) * g (embedSite y)
      map_add' := fun g₁ g₂ => by
        have h_pt_g : ∀ x y : Site4D L,
            (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
                f (embedSite x) * ((g₁ + g₂ : SchwartzSpace4D) (embedSite y)) =
              (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
                  f (embedSite x) * g₁ (embedSite y) +
                (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
                  f (embedSite x) * g₂ (embedSite y) := by
          intro x y
          change (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
              f (embedSite x) * (g₁ (embedSite y) + g₂ (embedSite y)) = _
          ring
        simp_rw [h_pt_g, Finset.sum_add_distrib]
      map_smul' := fun r g => by
        change (∑ x : Site4D L, ∑ y : Site4D L,
            (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
              f (embedSite x) * (r * g (embedSite y))) =
          r * ∑ x : Site4D L, ∑ y : Site4D L,
            (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
              f (embedSite x) * g (embedSite y)
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun x _ => ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun y _ => ?_
        ring }
  map_add' f₁ f₂ := by
    ext g
    change (∑ x : Site4D L, ∑ y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
          (f₁ (embedSite x) + f₂ (embedSite x)) * g (embedSite y)) =
      (∑ x : Site4D L, ∑ y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
          f₁ (embedSite x) * g (embedSite y)) +
      (∑ x : Site4D L, ∑ y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
          f₂ (embedSite x) * g (embedSite y))
    have h_pt : ∀ x y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
            (f₁ (embedSite x) + f₂ (embedSite x)) * g (embedSite y) =
          (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
              f₁ (embedSite x) * g (embedSite y) +
            (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
              f₂ (embedSite x) * g (embedSite y) := fun _ _ => by ring
    simp_rw [h_pt, Finset.sum_add_distrib]
  map_smul' r f := by
    ext g
    change (∑ x : Site4D L, ∑ y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
          (r * f (embedSite x)) * g (embedSite y)) =
      r * ∑ x : Site4D L, ∑ y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
          f (embedSite x) * g (embedSite y)
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun y _ => ?_
    ring

/-- 2. CONNECTED 2-POINT `SchwartzMap` PERMUTATION SYMMETRY & VACUUM OFFSET DECOUPLING (`0` AXIOMS): -/
theorem ym284_connected_two_point_schwartz_symmetry_and_constant_decoupling
    (L : ℕ) [NeZero L] (β a c_vac : ℝ) (hβ : 0 ≤ β)
    (locObs : Site4D L → GaugeField4D L (SUNGroup 3) → ℝ)
    (h_loc_cont : ∀ x : Site4D L, Continuous (locObs x))
    (embedSite : Site4D L → EuclideanSpace ℝ (Fin 4))
    (f g : SchwartzSpace4D) :
    concreteSU3ConnectedSchwinger2Pt L β a locObs embedSite f g =
      concreteSU3ConnectedSchwinger2Pt L β a locObs embedSite g f ∧
    concreteSU3ConnectedSchwinger2Pt L β a (fun _ _ => c_vac) embedSite f g = 0 := by
  refine ⟨?_, ?_⟩
  · change (∑ x : Site4D L, ∑ y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
          f (embedSite x) * g (embedSite y)) =
      ∑ x : Site4D L, ∑ y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (locObs x) (locObs y) * a ^ 8 : ℝ)) : ℂ) *
          g (embedSite x) * f (embedSite y)
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun y _ => ?_
    refine Finset.sum_congr rfl fun x _ => ?_
    have h_sym := (ym284_concrete_su3_connected_covariance_positivity_symmetry_and_tare
      L β 0 hβ (locObs x) (locObs y) (h_loc_cont x) (h_loc_cont y)).1
    rw [h_sym]
    ring
  · change (∑ x : Site4D L, ∑ y : Site4D L,
        (((concreteSUNWilsonCov4D 3 L β (fun _ => c_vac) (fun _ => c_vac) * a ^ 8 : ℝ)) : ℂ) *
          f (embedSite x) * g (embedSite y)) = 0
    have h_zero := (ym284_concrete_su3_connected_covariance_positivity_symmetry_and_tare
      L β c_vac hβ (fun _ => c_vac) (fun _ => c_vac) continuous_const continuous_const).2.2.2
    simp [h_zero]

#print axioms ym284_concrete_su3_connected_covariance_positivity_symmetry_and_tare
#print axioms ym284_connected_two_point_schwartz_symmetry_and_constant_decoupling

end YangMillsBlueprint.Certificates
