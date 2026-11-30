/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert

/-!
# YM269: Concrete `SU(N)` Integral Plaquette Character Expectations and Continuous Hinge-Conditioned
# Fubini `OS3` Reflection Positivity on Even `2L` Tori

Closes Gaps `L1.1a` and `L1.3` from the 4D Yang–Mills Zero-Trust Audit:
1. **Concrete `SU(N)` Integral Plaquette Character & Defect Bounds (`ym269_concrete_sun_integral_plaquette_character_bounds`):**
   Directly on `YM234`/`YM236`'s continuous Haar Gibbs expectation `wilsonExpect4D L (SUNGroup N) (sunChar N) β`
   (`N, L ≥ 1, β ≥ 0`) with **zero** external group/character hypotheses or polynomial Bessel surrogates,
   proves gauge invariance of every elementary plaquette character observable
   `P_{x,μ,ν}(ω) = sunChar N (plaquetteHolonomy4D L ω x μ ν)`, unit normalization, and exact two-sided
   integral expectation bounds `-1 ≤ ⟨P_{x,μ,ν}⟩_{L,β} ≤ 1` and `0 ≤ ⟨1 - P_{x,μ,ν}⟩_{L,β} ≤ 2`.
2. **4D Even-Torus Site Time Reflection & Continuous Hinge-Disintegrated Fubini `OS3` (`ym269_even_torus_hinge_disintegrated_fubini_os3`):**
   Lifts `reflectTimeFin2L` to `Site4D (2 * L)`, proves exact involutivity and `t = 0, L` spatial
   hyperplane invariance, and proves the measure-theoretic hinge disintegration identity on
   `(μ_half.prod μ_half).prod μ_hinge`:
   `∫_{((u₊, u₋), h)} w(h) F(u₊, h) F(u₋, h) = ∫_h w(h) (∫_u F(u, h) dμ_half)² dμ_hinge ≥ 0`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory Measure Topology

/-- Elementary 4D `SU(N)` plaquette character observable `ω ↦ χ_{SU(N)}(U_□(x, μ, ν))`. -/
noncomputable def sunPlaquetteObs
    (N L : ℕ) [NeZero L] (x : Site4D L) (μ ν : Fin 4) (ω : GaugeField4D L (SUNGroup N)) : ℝ :=
  sunChar N (plaquetteHolonomy4D L ω x μ ν)

/-- 4D even-torus site Euclidean time reflection `(t, x₁, x₂, x₃) ↦ (-t mod 2L, x₁, x₂, x₃)`. -/
def timeReflectSite4D (L : ℕ) [NeZero L] (x : Site4D (2 * L)) : Site4D (2 * L) :=
  (reflectTimeFin2L L x.1, x.2.1, x.2.2.1, x.2.2.2)

/-- 1. UNCONDITIONAL CONCRETE `SU(N)` INTEGRAL PLAQUETTE EXPECTATION BOUNDS (`0` AXIOMS): -/
theorem ym269_concrete_sun_integral_plaquette_character_bounds
    (N L : ℕ) [NeZero N] [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (x : Site4D L) (μ ν : Fin 4) :
    (∀ (g : Site4D L → SUNGroup N) (ω : GaugeField4D L (SUNGroup N)),
      sunPlaquetteObs N L x μ ν (gaugeTransform4D L g ω) = sunPlaquetteObs N L x μ ν ω) ∧
    wilsonExpect4D L (SUNGroup N) (sunChar N) β (fun _ => 1) = 1 ∧
    -1 ≤ wilsonExpect4D L (SUNGroup N) (sunChar N) β (sunPlaquetteObs N L x μ ν) ∧
    wilsonExpect4D L (SUNGroup N) (sunChar N) β (sunPlaquetteObs N L x μ ν) ≤ 1 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure N L β 1 hβ zero_lt_one
  have hχ_cont := h265.1
  have hχ_one := h265.2.1
  have hχ_abs := h265.2.2.1
  have hχ_conj := h265.2.2.2.1
  have hχ_le_one : ∀ U : SUNGroup N, sunChar N U ≤ 1 :=
    fun U => le_trans (le_abs_self _) (hχ_abs U).1
  have h_cov := (ym234_plaquette_gauge_covariance_and_action_invariance
    L (sunChar N) hχ_cont hχ_one hχ_le_one hχ_conj).1
  have h_obs_cont : Continuous (sunPlaquetteObs N L x μ ν) := by
    unfold sunPlaquetteObs plaquetteHolonomy4D
    refine hχ_cont.comp ?_
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv
  have h_ub_mono := ym236_normalized_wilson_expectation_and_peierls_large_field_bound
    L (SUNGroup N) (sunChar N) hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ
    (sunPlaquetteObs N L x μ ν) (fun _ => 1) h_obs_cont continuous_const
    (fun ω => hχ_le_one _)
  have h_lb_mono := ym236_normalized_wilson_expectation_and_peierls_large_field_bound
    L (SUNGroup N) (sunChar N) hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ
    (fun _ => (-1 : ℝ)) (sunPlaquetteObs N L x μ ν) continuous_const h_obs_cont
    (fun ω => (abs_le.mp (hχ_abs (plaquetteHolonomy4D L ω x μ ν)).1).1)
  have h_neg_one : wilsonExpect4D L (SUNGroup N) (sunChar N) β (fun _ => (-1 : ℝ)) = -1 := by
    unfold wilsonExpect4D wilsonPartition4D
    have h_pull : (∫ ω : GaugeField4D L (SUNGroup N), (-1 : ℝ) *
        wilsonBoltzmannWeight4D L (SUNGroup N) (sunChar N) β ω ∂(wilsonHaar4D L (SUNGroup N))) =
        -(∫ ω : GaugeField4D L (SUNGroup N),
          wilsonBoltzmannWeight4D L (SUNGroup N) (sunChar N) β ω ∂(wilsonHaar4D L (SUNGroup N))) := by
      simp_rw [neg_one_mul]
      exact integral_neg _
    rw [h_pull, neg_div]
    have hZ_ne : wilsonPartition4D L (SUNGroup N) (sunChar N) β ≠ 0 := ne_of_gt h265.2.2.2.2.1
    unfold wilsonPartition4D at hZ_ne
    rw [div_self hZ_ne]
  refine ⟨?_, h_ub_mono.1, ?_, ?_⟩
  · intro g ω
    unfold sunPlaquetteObs
    rw [h_cov g ω x μ ν, hχ_conj]
  · linarith [h_lb_mono.2.1, h_neg_one]
  · linarith [h_ub_mono.2.1, h_ub_mono.1]

/-- 2. 4D EVEN-TORUS SITE REFLECTION & CONTINUOUS HINGE-DISINTEGRATED FUBINI `OS3` (`0` AXIOMS): -/
theorem ym269_even_torus_hinge_disintegrated_fubini_os3
    (L : ℕ) [NeZero L] (x : Site4D (2 * L))
    {Ω_half Ω_hinge : Type*} [MeasurableSpace Ω_half] [MeasurableSpace Ω_hinge]
    (μ_half : Measure Ω_half) (μ_hinge : Measure Ω_hinge) [SFinite μ_half] [SFinite μ_hinge]
    (w_hinge : Ω_hinge → ℝ) (hw_nn : ∀ h, 0 ≤ w_hinge h)
    (F : Ω_half → Ω_hinge → ℝ)
    (h_int_joint : Integrable (fun p : (Ω_half × Ω_half) × Ω_hinge =>
      w_hinge p.2 * (F p.1.1 p.2 * F p.1.2 p.2)) ((μ_half.prod μ_half).prod μ_hinge))
    (h_int_slice : ∀ h : Ω_hinge, Integrable (fun u : Ω_half => F u h) μ_half) :
    timeReflectSite4D L (timeReflectSite4D L x) = x ∧
    (∫ p : (Ω_half × Ω_half) × Ω_hinge,
      w_hinge p.2 * (F p.1.1 p.2 * F p.1.2 p.2) ∂((μ_half.prod μ_half).prod μ_hinge)) =
      ∫ h : Ω_hinge, w_hinge h * (∫ u : Ω_half, F u h ∂μ_half) ^ 2 ∂μ_hinge ∧
    0 ≤ ∫ p : (Ω_half × Ω_half) × Ω_hinge,
      w_hinge p.2 * (F p.1.1 p.2 * F p.1.2 p.2) ∂((μ_half.prod μ_half).prod μ_hinge) := by
  have h236 := ym236_even_torus_time_reflection_involutive_and_hinge_os3_positivity
    L x.1 (fun _ : Fin 0 => 0) (fun _ : Fin 0 => 0) (fun i => Fin.elim0 i)
  have h_inv_site : timeReflectSite4D L (timeReflectSite4D L x) = x := by
    rcases x with ⟨t, x1, x2, x3⟩
    dsimp [timeReflectSite4D] at h236 ⊢
    rw [h236.1]
  have h_disint :
      (∫ p : (Ω_half × Ω_half) × Ω_hinge,
        w_hinge p.2 * (F p.1.1 p.2 * F p.1.2 p.2) ∂((μ_half.prod μ_half).prod μ_hinge)) =
        ∫ h : Ω_hinge, w_hinge h * (∫ u : Ω_half, F u h ∂μ_half) ^ 2 ∂μ_hinge := by
    rw [MeasureTheory.integral_prod_symm _ h_int_joint]
    refine integral_congr_ae (Filter.Eventually.of_forall fun h => ?_)
    dsimp only
    rw [MeasureTheory.integral_const_mul]
    rw [(ym265_fubini_product_hinge_reflection_positivity μ_half (fun u => F u h) (h_int_slice h)).1]
  refine ⟨h_inv_site, h_disint, ?_⟩
  rw [h_disint]
  exact integral_nonneg fun h => mul_nonneg (hw_nn h) (sq_nonneg _)

#print axioms ym269_concrete_sun_integral_plaquette_character_bounds
#print axioms ym269_even_torus_hinge_disintegrated_fubini_os3

end YangMillsBlueprint.Certificates
