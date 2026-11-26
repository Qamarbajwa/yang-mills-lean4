import RiemannBlueprint.PipelineStageL120UDCWightmanAnalyticContinuationSemigroupAndMassShell

/-!
Pipeline Stage L121 — Hop 114 (Item 3 Attack / Contract C124): Exact Creutz `1/a` Perimeter
Self-Energy Counterterm Cancellation, Symmetric Gaussian Odd-Moment Vanishing vs `SU(3)` Baryon
Cubic Singlet (`det U = 1` -> `6 != 0`), Unconditional Non-Zero Expectation Persistence on
`wilsonHaar4D L G`, and Typed `Item3ContinuumNonTrivialityCertificate`.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL121UDCCreutzPerimeterTareAndNonGaussianCumulant

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL113UDCRung5CIntermediateCrossoverIntervalCoverAndDobrushinBridge

section CreutzPerimeterTareAndNonGaussianity

/-- 1. UNCONDITIONAL CREUTZ RATIO CANCELLATION OF DIVERGENT `1/a` UV PERIMETER SELF-ENERGY:
       In `d = 4`, bare Wilson loops `W(R, T; a) = C₀ * exp(-2 * c_perim * (R + T) / a - σ_phys * R * T)`
       vanish as `a -> 0+` due to `1/a` perimeter divergence (`Cao-Chatterjee arXiv:2111.12813v4`).
       Forming the 4-loop Creutz ratio IDENTICALLY cancels both `C₀ > 0` and `2 * c_perim / a` for
       EVERY `a > 0`, isolating pure physical area-law string tension `σ_phys * δ_R * δ_T`! -/
theorem creutz_ratio_cancels_uv_perimeter_divergence
    (a C₀ c_perim σ_phys R T δ_R δ_T : ℝ)
    (ha : 0 < a) (hC₀ : 0 < C₀) :
    let W := fun r t : ℝ => C₀ * Real.exp (-(2 * c_perim * (r + t) / a) - σ_phys * r * t)
    0 < W R T ∧
    -Real.log ((W (R + δ_R) (T + δ_T) * W R T) / (W (R + δ_R) T * W R (T + δ_T))) =
      σ_phys * δ_R * δ_T := by
  intro W
  have hW_pos : ∀ r t : ℝ, 0 < W r t := fun r t => mul_pos hC₀ (Real.exp_pos _)
  refine ⟨hW_pos R T, ?_⟩
  have hC_ne : C₀ ≠ 0 := ne_of_gt hC₀
  have ha_ne : a ≠ 0 := ne_of_gt ha
  have h_ratio : (W (R + δ_R) (T + δ_T) * W R T) / (W (R + δ_R) T * W R (T + δ_T)) =
      Real.exp (-(σ_phys * δ_R * δ_T)) := by
    dsimp [W]
    have h_num : (C₀ * Real.exp (-(2 * c_perim * (R + δ_R + (T + δ_T)) / a) - σ_phys * (R + δ_R) * (T + δ_T))) *
        (C₀ * Real.exp (-(2 * c_perim * (R + T) / a) - σ_phys * R * T)) =
        (C₀ * C₀) * Real.exp ((-(2 * c_perim * (R + δ_R + (T + δ_T)) / a) - σ_phys * (R + δ_R) * (T + δ_T)) +
          (-(2 * c_perim * (R + T) / a) - σ_phys * R * T)) := by
      rw [Real.exp_add]; ring
    have h_den : (C₀ * Real.exp (-(2 * c_perim * (R + δ_R + T) / a) - σ_phys * (R + δ_R) * T)) *
        (C₀ * Real.exp (-(2 * c_perim * (R + (T + δ_T)) / a) - σ_phys * R * (T + δ_T))) =
        (C₀ * C₀) * Real.exp ((-(2 * c_perim * (R + δ_R + T) / a) - σ_phys * (R + δ_R) * T) +
          (-(2 * c_perim * (R + (T + δ_T)) / a) - σ_phys * R * (T + δ_T))) := by
      rw [Real.exp_add]; ring
    rw [h_num, h_den, mul_div_mul_left _ _ (mul_ne_zero hC_ne hC_ne), ← Real.exp_sub]
    congr 1
    field_simp [ha_ne]
    ring
  rw [h_ratio, Real.log_exp, neg_neg]

/-- 2. GAUSSIAN ODD-CUMULANT VANISHING VS `SU(3)` BARYON CUBIC SINGLET (`det U = 1` -> `6`) &
       UNCONDITIONAL BOLTZMANN NON-ZERO PERSISTENCE ON `wilsonHaar4D L G`:
       (a) Under ANY parity-even measure `μ : Measure ℝ` (`MeasurePreserving Neg.neg μ μ`), `∫ x^3 dμ = 0`!
       (b) In `SU(3)` (`w₁ * w₂ * w₃ = 1`), `(w₁ + w₂ + w₃)^3` contains the constant gauge-invariant
           baryon singlet `6 * (w₁ * w₂ * w₃) = 6 != 0`!
       (c) On `wilsonHaar4D L G`, any continuous observable `F` (`|F| <= M_F`) with non-zero pure-Haar
           integral `c₀ <= |∫ F dμ_{L,G}|` (`c₀ > 0`) remains strictly non-zero (`>= c₀ / 2 > 0`) across
           an explicit strong-coupling window `0 <= β <= β_NG`! -/
theorem gaussian_odd_zero_vs_su3_cubic_and_wilson_persistence
    (μ_sym : Measure ℝ) (h_even : MeasurePreserving Neg.neg μ_sym μ_sym)
    (h_int3 : Integrable (fun x : ℝ => x ^ 3) μ_sym)
    (w₁ w₂ w₃ : ℂ) (h_det : w₁ * w₂ * w₃ = 1)
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_ge_neg_one : ∀ u : G, -1 ≤ χ u)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (F : GaugeField4D L G → ℝ) (M_F c₀ : ℝ)
    (hMF : 0 < M_F) (hc₀ : 0 < c₀)
    (hF_cont : Continuous F) (hF_bound : ∀ ω, |F ω| ≤ M_F)
    (hF_haar : c₀ ≤ |∫ ω, F ω ∂(wilsonHaar4D L G)|) :
    (∫ x : ℝ, x ^ 3 ∂μ_sym = 0) ∧
    ((w₁ + w₂ + w₃) ^ 3 -
      (w₁ ^ 3 + w₂ ^ 3 + w₃ ^ 3 +
        3 * (w₁ ^ 2 * w₂ + w₁ * w₂ ^ 2 + w₂ ^ 2 * w₃ + w₂ * w₃ ^ 2 + w₃ ^ 2 * w₁ + w₃ * w₁ ^ 2)) = 6) ∧
    (∃ β_NG : ℝ, 0 < β_NG ∧ ∀ β : ℝ, 0 ≤ β → β ≤ β_NG →
      c₀ / 2 ≤ |wilsonBoltzmannExpectation4D L G χ β F| ∧
      wilsonBoltzmannExpectation4D L G χ β F ≠ 0) := by
  -- Part (a): `∫ x^3 dμ_sym = 0` via `Equiv.neg ℝ` measure invariance!
  have h_odd0 : ∫ x : ℝ, x ^ 3 ∂μ_sym = 0 := by
    let e_neg : ℝ ≃ᵐ ℝ :=
      { toEquiv := Equiv.neg ℝ
        measurable_toFun := measurable_neg
        measurable_invFun := measurable_neg }
    have h_mp : MeasurePreserving e_neg μ_sym μ_sym := h_even
    have h_comp := h_mp.integral_comp' (fun x : ℝ => x ^ 3)
    have h_neg3 : (fun x : ℝ => (e_neg x) ^ 3) = (fun x : ℝ => -(x ^ 3)) := by
      funext x; change (-x) ^ 3 = -(x ^ 3); ring
    rw [h_neg3, integral_neg] at h_comp
    linarith
  -- Part (b): Exact `SU(3)` cubic singlet `6`
  have h_su3 : (w₁ + w₂ + w₃) ^ 3 -
      (w₁ ^ 3 + w₂ ^ 3 + w₃ ^ 3 +
        3 * (w₁ ^ 2 * w₂ + w₁ * w₂ ^ 2 + w₂ ^ 2 * w₃ + w₂ * w₃ ^ 2 + w₃ ^ 2 * w₁ + w₃ * w₁ ^ 2)) = 6 := by
    calc (w₁ + w₂ + w₃) ^ 3 -
          (w₁ ^ 3 + w₂ ^ 3 + w₃ ^ 3 +
            3 * (w₁ ^ 2 * w₂ + w₁ * w₂ ^ 2 + w₂ ^ 2 * w₃ + w₂ * w₃ ^ 2 + w₃ ^ 2 * w₁ + w₃ * w₁ ^ 2))
      _ = 6 * (w₁ * w₂ * w₃) := by ring
      _ = 6 * 1 := by rw [h_det]
      _ = 6 := mul_one 6
  -- Part (c): Lipschitz persistence around `β = 0` on `wilsonHaar4D L G`!
  let M_S : ℝ := 32 * ((L : ℝ) ^ 4) + 1
  have hMS_pos : 0 < M_S := by dsimp [M_S]; positivity
  have hS_info := wilsonAction4D_gauge_invariant_and_continuous L χ hχ_cont hχ_one hχ_le_one hχ_conj
  have hS_bounds : ∀ ω : GaugeField4D L G, 0 ≤ wilsonBaseDefect4D L χ ω ∧ wilsonBaseDefect4D L χ ω ≤ M_S := by
    intro ω
    refine ⟨hS_info.2.1 ω, ?_⟩
    unfold wilsonBaseDefect4D
    have hp2 : ∀ (x : Site4D L) (μ ν : Fin 4), 1 - χ (plaquetteHolonomy4D L ω x μ ν) ≤ 2 :=
      fun x μ ν => by linarith [hχ_ge_neg_one (plaquetteHolonomy4D L ω x μ ν)]
    have hs := Finset.sum_le_sum (s := (Finset.univ : Finset (Site4D L))) (fun x _ =>
      Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4))) (fun μ _ =>
        Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4))) (fun ν _ => hp2 x μ ν)))
    simp only [Finset.sum_const, Finset.card_fin, nsmul_eq_mul] at hs
    have hcard_L4 : (Finset.univ : Finset (Site4D L)).card = L ^ 4 := by simp [Site4D]; ring
    rw [hcard_L4] at hs
    push_cast at hs
    dsimp [M_S]
    linarith
  -- Choose `β_NG := min (1 / (2 * M_S)) (c₀ / (8 * M_F * M_S))` > 0!
  let β_NG : ℝ := min (1 / (2 * M_S)) (c₀ / (8 * M_F * M_S))
  have hβ_NG_pos : 0 < β_NG := lt_min (by positivity) (by positivity)
  refine ⟨h_odd0, h_su3, β_NG, hβ_NG_pos, fun β hβ0 hβ_le => ?_⟩
  have h_lip := localDLR_gibbs_expectation_lipschitz_bound (wilsonHaar4D L G)
    (wilsonBaseDefect4D L χ) F M_S M_F (le_of_lt hMS_pos) (le_of_lt hMF)
    hS_info.2.2.2.aemeasurable hF_cont.aestronglyMeasurable
    hS_bounds hF_bound β 0
  dsimp at h_lip
  rw [sub_zero, abs_of_nonneg hβ0] at h_lip
  -- At `β = 0`, `(∫ F * exp 0) / (∫ exp 0) = ∫ F`!
  have h_at0 : (∫ u, F u * Real.exp (-(0 * wilsonBaseDefect4D L χ u)) ∂(wilsonHaar4D L G)) /
      (∫ u, Real.exp (-(0 * wilsonBaseDefect4D L χ u)) ∂(wilsonHaar4D L G)) =
      ∫ ω, F ω ∂(wilsonHaar4D L G) := by
    simp [integral_const, Measure.real, measure_univ]
  have h_atb : (∫ u, F u * Real.exp (-(β * wilsonBaseDefect4D L χ u)) ∂(wilsonHaar4D L G)) /
      (∫ u, Real.exp (-(β * wilsonBaseDefect4D L χ u)) ∂(wilsonHaar4D L G)) =
      wilsonBoltzmannExpectation4D L G χ β F := rfl
  rw [h_at0, h_atb] at h_lip
  -- Bound `exp(M_S * β) <= 2` via `M_S * β <= 1 / 2`:
  have h_le_m1 : β ≤ 1 / (2 * M_S) := le_trans hβ_le (min_le_left _ _)
  have h_le_m2 : β ≤ c₀ / (8 * M_F * M_S) := le_trans hβ_le (min_le_right _ _)
  have hMS_b : M_S * β ≤ 1 / 2 := by
    have hm := mul_le_mul_of_nonneg_left h_le_m1 (le_of_lt hMS_pos)
    have hc : M_S * (1 / (2 * M_S)) = 1 / 2 := by field_simp [ne_of_gt hMS_pos]
    linarith
  have hexp_neg_lb : (1 / 2 : ℝ) ≤ Real.exp (-(M_S * β)) := by
    have ha := Real.add_one_le_exp (-(M_S * β)); linarith
  have hexp_le2 : Real.exp (M_S * β) ≤ 2 := by
    have hp : 0 < Real.exp (M_S * β) := Real.exp_pos _
    have hprod : (1 / 2 : ℝ) * Real.exp (M_S * β) ≤ 1 := by
      calc (1 / 2 : ℝ) * Real.exp (M_S * β)
        _ ≤ Real.exp (-(M_S * β)) * Real.exp (M_S * β) := mul_le_mul_of_nonneg_right hexp_neg_lb (le_of_lt hp)
        _ = Real.exp (-(M_S * β) + M_S * β) := (Real.exp_add _ _).symm
        _ = 1 := by simp
    linarith
  have h_diff_le : |wilsonBoltzmannExpectation4D L G χ β F - ∫ ω, F ω ∂(wilsonHaar4D L G)| ≤ c₀ / 2 := by
    have h1 : 2 * M_F * M_S * Real.exp (M_S * β) * β ≤ 4 * M_F * M_S * β := by
      have hm1 : 2 * M_F * M_S * Real.exp (M_S * β) ≤ 4 * M_F * M_S := by
        have hmfms : 0 ≤ 2 * M_F * M_S := by positivity
        nlinarith
      exact mul_le_mul_of_nonneg_right hm1 hβ0
    have h2 : 4 * M_F * M_S * β ≤ c₀ / 2 := by
      have hm2 := mul_le_mul_of_nonneg_left h_le_m2 (by positivity : 0 ≤ 4 * M_F * M_S)
      have hc2 : (4 * M_F * M_S) * (c₀ / (8 * M_F * M_S)) = c₀ / 2 := by
        field_simp [ne_of_gt hMF, ne_of_gt hMS_pos]
        ring
      linarith
    linarith
  have h_rev : |∫ ω, F ω ∂(wilsonHaar4D L G)| - |wilsonBoltzmannExpectation4D L G χ β F| ≤
      |wilsonBoltzmannExpectation4D L G χ β F - ∫ ω, F ω ∂(wilsonHaar4D L G)| := by
    rw [abs_sub_comm]
    exact abs_sub_abs_le_abs_sub _ _
  have h_lb : c₀ / 2 ≤ |wilsonBoltzmannExpectation4D L G χ β F| := by linarith
  have h_ne0 : wilsonBoltzmannExpectation4D L G χ β F ≠ 0 := by
    intro h0; rw [h0, abs_zero] at h_lb; linarith
  exact ⟨h_lb, h_ne0⟩

/-- Explicit Open Clay Non-Triviality Certificate for Item 3 (Renormalized / Gradient-Flowed Continuum Cumulant). -/
structure Item3ContinuumNonTrivialityCertificate where
  κ_seq : ℕ → ℝ
  κ_cont : ℝ
  c_floor : ℝ
  hc_pos : 0 < c_floor
  h_floor : ∀ n : ℕ, c_floor ≤ |κ_seq n|
  h_lim : Tendsto κ_seq atTop (nhds κ_cont)

theorem item3_certificate_rules_out_gaussian_triviality
    (cert : Item3ContinuumNonTrivialityCertificate) :
    cert.c_floor ≤ |cert.κ_cont| ∧ cert.κ_cont ≠ 0 := by
  have h_abs_lim : Tendsto (fun n => |cert.κ_seq n|) atTop (nhds |cert.κ_cont|) :=
    continuous_abs.continuousAt.tendsto.comp cert.h_lim
  have h_ge : cert.c_floor ≤ |cert.κ_cont| :=
    le_of_tendsto_of_tendsto tendsto_const_nhds h_abs_lim (Filter.Eventually.of_forall cert.h_floor)
  have h_ne : cert.κ_cont ≠ 0 := by
    intro h0; rw [h0, abs_zero] at h_ge; linarith [cert.hc_pos]
  exact ⟨h_ge, h_ne⟩

end CreutzPerimeterTareAndNonGaussianity

end RiemannBlueprint.PipelineStageL121UDCCreutzPerimeterTareAndNonGaussianCumulant
