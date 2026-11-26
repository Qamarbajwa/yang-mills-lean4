import RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance

/-!
Pipeline Stage L102 — Hop 95 (Contract C105): Unconditional Continuous 4D Wilson Haar
Small-Ball Boltzmann Concentration (`lim_{beta -> +infty} P_{L, beta}(S_1 >= eps) = 0`) and
Unconditional Continuous-Haar Discharge of Perturbative Continuum (`a -> 0`) Effective-Action Positivity.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false

namespace RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance

section ContinuousHaarConcentration

variable (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]

/-- Continuous 4D Wilson Boltzmann probability of the large-field complement `{omega | eps <= S_1(omega)}`. -/
noncomputable def wilsonLargeFieldBoltzmannProb4D
    (χ : G → ℝ) (β ε : ℝ) : ℝ :=
  (∫ ω in {ω : GaugeField4D L G | ε ≤ wilsonBaseDefect4D L χ ω},
      wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G)) /
    wilsonPartition4D L G χ β

/-- Continuous 4D Wilson Boltzmann expectation `<F>_{L, beta}` on `GaugeField4D L G`. -/
noncomputable def wilsonBoltzmannExpectation4D
    (χ : G → ℝ) (β : ℝ) (F : GaugeField4D L G → ℝ) : ℝ :=
  (∫ ω : GaugeField4D L G, F ω * wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G)) /
    wilsonPartition4D L G χ β

/-- 1. UNCONDITIONAL CONTINUOUS-HAAR LARGE-FIELD EXPONENTIAL RATIO BOUND:
       For every `0 < eta < eps` and `beta >= 0`, the continuous 4D Wilson Boltzmann probability
       of `{S_1 >= eps}` is bounded unconditionally by:
         `0 <= P_{L, beta}(S_1 >= eps) <= (1 / mu_Haar(B_eta)) * exp(-beta * (eps - eta))`. -/
theorem wilsonLargeFieldBoltzmannProb4D_exp_bound
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (β η ε : ℝ) (hβ : 0 ≤ β) (hη : 0 < η) (hηε : η < ε) :
    let B_η : Set (GaugeField4D L G) := {ω | wilsonBaseDefect4D L χ ω < η}
    let μ := wilsonHaar4D L G
    0 ≤ wilsonLargeFieldBoltzmannProb4D L G χ β ε ∧
    wilsonLargeFieldBoltzmannProb4D L G χ β ε ≤
      (1 / μ.real B_η) * Real.exp (-(β * (ε - η))) := by
  intro B_η μ
  have hZ := wilsonPartition4D_haar_open_ball_positivity_and_upper_one
    L G χ hχ_cont hχ_one hχ_le_one hχ_conj β η hβ hη
  have hμB_pos : 0 < μ.real B_η := hZ.1
  have hZ_lb : μ.real B_η * Real.exp (-(β * η)) ≤ wilsonPartition4D L G χ β := hZ.2.1
  have hZ_pos : 0 < wilsonPartition4D L G χ β := hZ.2.2.2
  have hS1_cont := (wilsonAction4D_gauge_invariant_and_continuous L χ hχ_cont hχ_one hχ_le_one hχ_conj).2.2.2
  have hw_int := (wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β).2
  let L_ε : Set (GaugeField4D L G) := {ω | ε ≤ wilsonBaseDefect4D L χ ω}
  have hL_closed : IsClosed L_ε := isClosed_Ici.preimage hS1_cont
  have h_num_nonneg :
      0 ≤ ∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ :=
    setIntegral_nonneg hL_closed.measurableSet (fun ω _ => le_of_lt (Real.exp_pos _))
  have h_prob_nonneg : 0 ≤ wilsonLargeFieldBoltzmannProb4D L G χ β ε :=
    div_nonneg h_num_nonneg (le_of_lt hZ_pos)
  have h_on_L : ∀ ω ∈ L_ε, wilsonBoltzmannWeight4D L G χ β ω ≤ Real.exp (-(β * ε)) := by
    intro ω hω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    have hle : β * ε ≤ β * wilsonBaseDefect4D L χ ω := mul_le_mul_of_nonneg_left hω hβ
    exact Real.exp_le_exp.mpr (neg_le_neg hle)
  have h_num_ub :
      (∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) ≤ Real.exp (-(β * ε)) := by
    have hm := setIntegral_mono_on hw_int.integrableOn integrableOn_const hL_closed.measurableSet h_on_L
    rw [setIntegral_const, smul_eq_mul] at hm
    have hμL_le1 : μ.real L_ε ≤ 1 := by
      rw [Measure.real]
      have hsub : μ L_ε ≤ μ Set.univ := measure_mono (Set.subset_univ L_ε)
      rw [measure_univ] at hsub
      exact ENNReal.toReal_le_of_le_ofReal zero_le_one (by simpa using hsub)
    have hexp_pos : 0 ≤ Real.exp (-(β * ε)) := le_of_lt (Real.exp_pos _)
    exact le_trans hm (by nlinarith)
  have h_den_pos : 0 < μ.real B_η * Real.exp (-(β * η)) :=
    mul_pos hμB_pos (Real.exp_pos _)
  have h_div_ub :
      wilsonLargeFieldBoltzmannProb4D L G χ β ε ≤
        Real.exp (-(β * ε)) / (μ.real B_η * Real.exp (-(β * η))) := by
    unfold wilsonLargeFieldBoltzmannProb4D
    calc (∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) / wilsonPartition4D L G χ β
      _ ≤ Real.exp (-(β * ε)) / wilsonPartition4D L G χ β :=
          div_le_div_of_nonneg_right h_num_ub (le_of_lt hZ_pos)
      _ ≤ Real.exp (-(β * ε)) / (μ.real B_η * Real.exp (-(β * η))) :=
          div_le_div_of_nonneg_left (le_of_lt (Real.exp_pos _)) h_den_pos hZ_lb
  have h_alg :
      Real.exp (-(β * ε)) / (μ.real B_η * Real.exp (-(β * η))) =
        (1 / μ.real B_η) * Real.exp (-(β * (ε - η))) := by
    have h_diff : -(β * (ε - η)) = -(β * ε) - -(β * η) := by ring
    rw [h_diff, Real.exp_sub]
    field_simp [ne_of_gt hμB_pos, ne_of_gt (Real.exp_pos (-(β * η)))]
  exact ⟨h_prob_nonneg, le_trans h_div_ub (le_of_eq h_alg)⟩

/-- 2. UNCONDITIONAL CONTINUUM-LIMIT (`beta -> +infty`, `a -> 0`) VORTEX EXTINCTION:
       On the actual continuous 4D Wilson Haar measure, for EVERY lattice size `L >= 1`
       and EVERY small-field threshold `eps > 0`, the Boltzmann probability of `{S_1 >= eps}`
       converges unconditionally to `0` as `beta -> +infty`! -/
theorem wilsonLargeFieldBoltzmannProb4D_tendsto_zero_as_beta_atTop
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (ε : ℝ) (hε : 0 < ε) :
    Tendsto (fun β : ℝ => wilsonLargeFieldBoltzmannProb4D L G χ β ε) atTop (nhds 0) := by
  let η := ε / 2
  have hη : 0 < η := by dsimp [η]; linarith
  have hηε : η < ε := by dsimp [η]; linarith
  let B_η : Set (GaugeField4D L G) := {ω | wilsonBaseDefect4D L χ ω < η}
  let C := 1 / (wilsonHaar4D L G).real B_η
  have h_lin : Tendsto (fun β : ℝ => -(β * (ε - η))) atTop atBot := by
    have hpos : 0 < ε - η := by linarith
    have hm : Tendsto (fun β : ℝ => β * (ε - η)) atTop atTop :=
      Filter.Tendsto.atTop_mul_const hpos tendsto_id
    exact tendsto_neg_atTop_atBot.comp hm
  have h_exp0 : Tendsto (fun β : ℝ => C * Real.exp (-(β * (ε - η)))) atTop (nhds 0) := by
    simpa [mul_zero] using (Real.tendsto_exp_atBot.comp h_lin).const_mul C
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds h_exp0 ?_ ?_
  · filter_upwards [eventually_ge_atTop (0 : ℝ)] with β hβ
    exact (wilsonLargeFieldBoltzmannProb4D_exp_bound L G χ hχ_cont hχ_one hχ_le_one hχ_conj β η ε hβ hη hηε).1
  · filter_upwards [eventually_ge_atTop (0 : ℝ)] with β hβ
    exact (wilsonLargeFieldBoltzmannProb4D_exp_bound L G χ hχ_cont hχ_one hχ_le_one hχ_conj β η ε hβ hη hηε).2

/-- 3. UNCONDITIONAL CONTINUOUS-HAAR EFFECTIVE-STEP DISCHARGE IN THE `a -> 0` (`beta -> +infty`) REGIME:
       For ANY continuous block-RG observable `Delta : GaugeField4D L G → R` satisfying
       `Delta(omega) >= delta_small > 0` on `{S_1 < eps}` and `Delta(omega) >= -M_large` everywhere:
       (a) Exact continuous-Haar small/large field expectation inequality for all `beta >= 0`:
             `<Delta>_{L, beta} >= delta_small - (delta_small + M_large) * P_{L, beta}(S_1 >= eps)`.
       (b) Explicit unconditional UV threshold `beta_UV(L, eps)` above which `<Delta>_{L, beta} >= delta_small / 2 > 0`
           holds directly on the continuous 4D Wilson Haar path integral! -/
theorem wilsonBoltzmannExpectation4D_unconditional_uv_positivity
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (Δ : GaugeField4D L G → ℝ) (hΔ_cont : Continuous Δ)
    (ε δ_small M_large : ℝ) (hε : 0 < ε) (hδ : 0 < δ_small) (hM : 0 ≤ M_large)
    (h_small : ∀ ω : GaugeField4D L G, wilsonBaseDefect4D L χ ω < ε → δ_small ≤ Δ ω)
    (h_large : ∀ ω : GaugeField4D L G, -M_large ≤ Δ ω) :
    (∀ β : ℝ, 0 ≤ β →
      δ_small - (δ_small + M_large) * wilsonLargeFieldBoltzmannProb4D L G χ β ε ≤
        wilsonBoltzmannExpectation4D L G χ β Δ) ∧
    (∃ β_UV : ℝ, 0 ≤ β_UV ∧ ∀ β : ℝ, β_UV ≤ β →
      δ_small / 2 ≤ wilsonBoltzmannExpectation4D L G χ β Δ ∧
      0 < wilsonBoltzmannExpectation4D L G χ β Δ) := by
  let μ := wilsonHaar4D L G
  let S_ε : Set (GaugeField4D L G) := {ω | wilsonBaseDefect4D L χ ω < ε}
  let L_ε : Set (GaugeField4D L G) := {ω | ε ≤ wilsonBaseDefect4D L χ ω}
  have hS1_cont := (wilsonAction4D_gauge_invariant_and_continuous L χ hχ_cont hχ_one hχ_le_one hχ_conj).2.2.2
  have hS_open : IsOpen S_ε := isOpen_Iio.preimage hS1_cont
  have hL_closed : IsClosed L_ε := isClosed_Ici.preimage hS1_cont
  have h_disj : Disjoint S_ε L_ε :=
    Set.disjoint_left.mpr (fun ω (h1 : wilsonBaseDefect4D L χ ω < ε) (h2 : ε ≤ wilsonBaseDefect4D L χ ω) =>
      not_le_of_gt h1 h2)
  have h_univ : S_ε ∪ L_ε = Set.univ := by
    ext ω
    simp only [S_ε, L_ε, Set.mem_union, Set.mem_setOf_eq, Set.mem_univ, iff_true]
    by_cases hlt : wilsonBaseDefect4D L χ ω < ε
    · exact Or.inl hlt
    · exact Or.inr (le_of_not_gt hlt)
  have h_part1 : ∀ β : ℝ, 0 ≤ β →
      δ_small - (δ_small + M_large) * wilsonLargeFieldBoltzmannProb4D L G χ β ε ≤
        wilsonBoltzmannExpectation4D L G χ β Δ := by
    intro β hβ
    have hw_pair := wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β
    have hw_cont := hw_pair.1
    have hw_int := hw_pair.2
    have hZ_pos := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
      L G χ hχ_cont hχ_one hχ_le_one hχ_conj β ε hβ hε).2.2.2
    have hΔw_int : Integrable (fun ω => Δ ω * wilsonBoltzmannWeight4D L G χ β ω) μ :=
      (hΔ_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have h_split_num :
        (∫ ω, Δ ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ) =
          (∫ ω in S_ε, Δ ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ) +
          (∫ ω in L_ε, Δ ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ) := by
      rw [← setIntegral_univ, ← h_univ]
      exact setIntegral_union h_disj hL_closed.measurableSet hΔw_int.integrableOn hΔw_int.integrableOn
    have h_split_Z :
        wilsonPartition4D L G χ β =
          (∫ ω in S_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) +
          (∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) := by
      unfold wilsonPartition4D
      rw [← setIntegral_univ, ← h_univ]
      exact setIntegral_union h_disj hL_closed.measurableSet hw_int.integrableOn hw_int.integrableOn
    have h_S_lb :
        δ_small * (∫ ω in S_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) ≤
          ∫ ω in S_ε, Δ ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ := by
      rw [← integral_const_mul]
      exact setIntegral_mono_on (hw_int.const_mul δ_small).integrableOn hΔw_int.integrableOn
        hS_open.measurableSet (fun ω hω => mul_le_mul_of_nonneg_right (h_small ω hω) (le_of_lt (Real.exp_pos _)))
    have h_L_lb :
        (-M_large) * (∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) ≤
          ∫ ω in L_ε, Δ ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ := by
      rw [← integral_const_mul]
      exact setIntegral_mono_on (hw_int.const_mul (-M_large)).integrableOn hΔw_int.integrableOn
        hL_closed.measurableSet (fun ω _ => mul_le_mul_of_nonneg_right (h_large ω) (le_of_lt (Real.exp_pos _)))
    have h_alg_Z :
        δ_small * wilsonPartition4D L G χ β -
          (δ_small + M_large) * (∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) =
          δ_small * (∫ ω in S_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) +
          (-M_large) * (∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) := by
      rw [h_split_Z]
      ring
    have h_num_lb :
        δ_small * wilsonPartition4D L G χ β -
          (δ_small + M_large) * (∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ) ≤
          ∫ ω, Δ ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ := by
      linarith [h_split_num, h_alg_Z, h_S_lb, h_L_lb]
    have h_div := div_le_div_of_nonneg_right h_num_lb (le_of_lt hZ_pos)
    have h_lhs_eq :
        (δ_small * wilsonPartition4D L G χ β -
          (δ_small + M_large) * (∫ ω in L_ε, wilsonBoltzmannWeight4D L G χ β ω ∂μ)) /
          wilsonPartition4D L G χ β =
        δ_small - (δ_small + M_large) * wilsonLargeFieldBoltzmannProb4D L G χ β ε := by
      dsimp [L_ε, μ]
      unfold wilsonLargeFieldBoltzmannProb4D
      field_simp [ne_of_gt hZ_pos]
    rw [h_lhs_eq] at h_div
    exact h_div
  refine ⟨h_part1, ?_⟩
  -- Use Tendsto -> 0 from Theorem 2 to extract explicit threshold β_UV >= 0!
  have h_tend := wilsonLargeFieldBoltzmannProb4D_tendsto_zero_as_beta_atTop
    L G χ hχ_cont hχ_one hχ_le_one hχ_conj ε hε
  have hdm_pos : 0 < δ_small + M_large := by linarith
  let τ := δ_small / (2 * (δ_small + M_large))
  have hτ_pos : 0 < τ := by positivity
  have h_ev : ∀ᶠ β : ℝ in atTop, wilsonLargeFieldBoltzmannProb4D L G χ β ε < τ :=
    (tendsto_order.mp h_tend).2 τ hτ_pos
  rw [Filter.eventually_atTop] at h_ev
  obtain ⟨B₀, hB₀⟩ := h_ev
  refine ⟨max 0 B₀, le_max_left 0 B₀, fun β hβ => ?_⟩
  have hβ0 : 0 ≤ β := le_trans (le_max_left 0 B₀) hβ
  have hβB : B₀ ≤ β := le_trans (le_max_right 0 B₀) hβ
  have h_lt_τ : wilsonLargeFieldBoltzmannProb4D L G χ β ε ≤ τ := le_of_lt (hB₀ β hβB)
  have h_prod_le : (δ_small + M_large) * wilsonLargeFieldBoltzmannProb4D L G χ β ε ≤ δ_small / 2 := by
    have hm := mul_le_mul_of_nonneg_left h_lt_τ (le_of_lt hdm_pos)
    have h_eq : (δ_small + M_large) * τ = δ_small / 2 := by
      dsimp [τ]
      field_simp [ne_of_gt hdm_pos]
    linarith
  have h_exp_lb := h_part1 β hβ0
  exact ⟨by linarith, by linarith⟩

end ContinuousHaarConcentration

end RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
