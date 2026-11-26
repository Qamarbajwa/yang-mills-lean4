import RiemannBlueprint.PipelineStageL103UDCProductHaarFactorizationAndUniformFreeEnergy

/-!
Pipeline Stage L104 — Hop 97 (Rung 2B / Contract C107): Unconditional L-Uniform (`L -> infty`)
Continuous-Haar Boltzmann Concentration (`P_{L, beta}(d_bar >= eps) <= exp(-beta * eps)`),
Joint `(L -> infty, beta -> +infty)` Effective-Action Positivity Discharge, and Uniform
Continuum Bulk Defect Extinction (`lim_{beta -> +infty} sup_{L >= 1} <d_bar_L>_{L, beta} = 0`).

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false

namespace RiemannBlueprint.PipelineStageL104UDCUniformInfiniteVolumeHaarConcentrationAndContinuumUV

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL103UDCProductHaarFactorizationAndUniformFreeEnergy

section UniformInfiniteVolumeHaar

variable (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]

/-- Volume-normalized intensive 4D plaquette defect `d_bar_L(omega) = S_1(omega) / (16 * L^4)`. -/
noncomputable def wilsonAvgPlaquetteDefect4D (L : ℕ) [NeZero L]
    (χ : G → ℝ) (ω : GaugeField4D L G) : ℝ :=
  wilsonBaseDefect4D L χ ω / (16 * ((L : ℝ) ^ 4))

/-- Continuous 4D Wilson Boltzmann probability of an intensive excursion `{d_bar_L >= eps}`
    (equivalently `{16 * L^4 * eps <= S_1}`). -/
noncomputable def wilsonAvgDefectLargeFieldProb4D (L : ℕ) [NeZero L]
    (χ : G → ℝ) (β ε : ℝ) : ℝ :=
  wilsonLargeFieldBoltzmannProb4D L G χ β (16 * ((L : ℝ) ^ 4) * ε)

/-- 1. UNCONDITIONAL L-UNIFORM (`L -> infty`) LARGE-DEVIATION EXPONENTIAL BOUND:
       For every `eps > 0`, there exists an L-INDEPENDENT threshold `beta_0 >= 0` (depending ONLY
       on `G, chi, eps` and NOT on `L`!) such that SIMULTANEOUSLY FOR ALL `beta >= beta_0` AND
       ALL 4D LATTICE SIZES `L >= 1` (`L -> infty`):
         `0 <= P_{L, beta}(16 * L^4 * eps <= S_1) <= exp(-(beta * eps))`! -/
theorem wilsonAvgDefectLargeFieldProb4D_uniform_in_L_exp_bound
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (ε : ℝ) (hε : 0 < ε) :
    ∃ β₀ : ℝ, 0 ≤ β₀ ∧ ∀ (β : ℝ), β₀ ≤ β → ∀ (L : ℕ) [NeZero L],
      0 ≤ wilsonAvgDefectLargeFieldProb4D G L χ β ε ∧
      wilsonAvgDefectLargeFieldProb4D G L χ β ε ≤ Real.exp (-(β * ε)) := by
  let η := ε / 2
  have hη : 0 < η := by dsimp [η]; linarith
  obtain ⟨p_V, C_η, hp_pos, _, hC_nonneg, hC_eq, hZ_bounds, _⟩ :=
    wilsonPartition4D_product_haar_and_uniform_free_energy_bound
      G χ hχ_cont hχ_one hχ_le_one hχ_conj η hη
  let β₀ := C_η / ε
  have hβ₀_nonneg : 0 ≤ β₀ := div_nonneg hC_nonneg (le_of_lt hε)
  refine ⟨β₀, hβ₀_nonneg, ?_⟩
  intro β hβ L _
  have hβ_nonneg : 0 ≤ β := le_trans hβ₀_nonneg hβ
  have hL_pos_nat : 0 < L := NeZero.pos L
  have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast hL_pos_nat
  have h16_pos : 0 < 16 * ((L : ℝ) ^ 4) := by positivity
  let E_L := 16 * ((L : ℝ) ^ 4) * ε
  let H_L := 16 * ((L : ℝ) ^ 4) * η
  have hHL_pos : 0 < H_L := by dsimp [H_L]; positivity
  have hHL_lt_EL : H_L < E_L := by
    dsimp [H_L, E_L, η]
    nlinarith
  have h_nonneg := (wilsonLargeFieldBoltzmannProb4D_exp_bound
    L G χ hχ_cont hχ_one hχ_le_one hχ_conj β H_L E_L hβ_nonneg hHL_pos hHL_lt_EL).1
  -- Direct numerator / product-Haar denominator ratio!
  let μ := wilsonHaar4D L G
  let L_set : Set (GaugeField4D L G) := {ω | E_L ≤ wilsonBaseDefect4D L χ ω}
  have hS1_cont := (wilsonAction4D_gauge_invariant_and_continuous L χ hχ_cont hχ_one hχ_le_one hχ_conj).2.2.2
  have hL_closed : IsClosed L_set := isClosed_Ici.preimage hS1_cont
  have hw_int := (wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β).2
  have h_on_L : ∀ ω ∈ L_set, wilsonBoltzmannWeight4D L G χ β ω ≤ Real.exp (-(β * E_L)) := by
    intro ω hω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    exact Real.exp_le_exp.mpr (neg_le_neg (mul_le_mul_of_nonneg_left hω hβ_nonneg))
  have h_num_ub :
      (∫ ω in L_set, wilsonBoltzmannWeight4D L G χ β ω ∂μ) ≤ Real.exp (-(β * E_L)) := by
    have hm := setIntegral_mono_on hw_int.integrableOn integrableOn_const hL_closed.measurableSet h_on_L
    rw [setIntegral_const, smul_eq_mul] at hm
    have hμ_le1 : μ.real L_set ≤ 1 := by
      rw [Measure.real]
      have hsub : μ L_set ≤ μ Set.univ := measure_mono (Set.subset_univ L_set)
      rw [measure_univ] at hsub
      exact ENNReal.toReal_le_of_le_ofReal zero_le_one (by simpa using hsub)
    have hexp_nonneg : 0 ≤ Real.exp (-(β * E_L)) := le_of_lt (Real.exp_pos _)
    nlinarith
  have hZ_lb := (hZ_bounds L β hβ_nonneg).1
  have h_den_pos : 0 < (p_V ^ (4 * (L ^ 4))) * Real.exp (-(β * H_L)) :=
    mul_pos (pow_pos hp_pos _) (Real.exp_pos _)
  have hZ_pos : 0 < wilsonPartition4D L G χ β := lt_of_lt_of_le h_den_pos hZ_lb
  have h_div_ub :
      wilsonAvgDefectLargeFieldProb4D G L χ β ε ≤
        Real.exp (-(β * E_L)) / ((p_V ^ (4 * (L ^ 4))) * Real.exp (-(β * H_L))) := by
    unfold wilsonAvgDefectLargeFieldProb4D wilsonLargeFieldBoltzmannProb4D
    calc (∫ ω in L_set, wilsonBoltzmannWeight4D L G χ β ω ∂μ) / wilsonPartition4D L G χ β
      _ ≤ Real.exp (-(β * E_L)) / wilsonPartition4D L G χ β :=
          div_le_div_of_nonneg_right h_num_ub (le_of_lt hZ_pos)
      _ ≤ Real.exp (-(β * E_L)) / ((p_V ^ (4 * (L ^ 4))) * Real.exp (-(β * H_L))) :=
          div_le_div_of_nonneg_left (le_of_lt (Real.exp_pos _)) h_den_pos hZ_lb
  -- Factor the RHS into (exp(-(2 * β * ε)) / p_V) ^ (4 * L^4)
  let N_links : ℕ := 4 * (L ^ 4)
  have hN_ne : N_links ≠ 0 := by
    dsimp [N_links]
    exact Nat.ne_of_gt (Nat.mul_pos (by decide) (Nat.pow_pos hL_pos_nat))
  have h_pow_eq :
      Real.exp (-(β * E_L)) / ((p_V ^ N_links) * Real.exp (-(β * H_L))) =
        (Real.exp (-(2 * β * ε)) / p_V) ^ N_links := by
    have h_diff : -(β * E_L) - -(β * H_L) = -(((N_links : ℝ)) * (2 * β * ε)) := by
      dsimp [E_L, H_L, η, N_links]
      push_cast
      ring
    have hexp_pow : Real.exp (-(((N_links : ℝ)) * (2 * β * ε))) = (Real.exp (-(2 * β * ε))) ^ N_links := by
      rw [← Real.exp_nat_mul]
      congr 1
      ring
    calc Real.exp (-(β * E_L)) / ((p_V ^ N_links) * Real.exp (-(β * H_L)))
      _ = (Real.exp (-(β * E_L)) / Real.exp (-(β * H_L))) / (p_V ^ N_links) := by
          field_simp [ne_of_gt (pow_pos hp_pos _), ne_of_gt (Real.exp_pos _)]
      _ = Real.exp (-(β * E_L) - -(β * H_L)) / (p_V ^ N_links) := by rw [← Real.exp_sub]
      _ = ((Real.exp (-(2 * β * ε))) ^ N_links) / (p_V ^ N_links) := by rw [h_diff, hexp_pow]
      _ = (Real.exp (-(2 * β * ε)) / p_V) ^ N_links := (div_pow _ _ _).symm
  -- Since β >= C_η / ε = (-ln p_V) / ε, exp(-(β * ε)) <= p_V, so base q <= exp(-(β * ε)) <= 1!
  have h_be_ge : C_η ≤ β * ε := by
    have hm := mul_le_mul_of_nonneg_right hβ (le_of_lt hε)
    have hc : β₀ * ε = C_η := by
      dsimp [β₀]
      field_simp [ne_of_gt hε]
    linarith
  have h_exp_le_pV : Real.exp (-(β * ε)) ≤ p_V := by
    have h1 : -(β * ε) ≤ Real.log p_V := by linarith [hC_eq, h_be_ge]
    have h2 := Real.exp_le_exp.mpr h1
    rwa [Real.exp_log hp_pos] at h2
  let q := Real.exp (-(2 * β * ε)) / p_V
  have hq_nonneg : 0 ≤ q := div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hp_pos)
  have hq_le_exp : q ≤ Real.exp (-(β * ε)) := by
    dsimp [q]
    have h_split_exp : Real.exp (-(2 * β * ε)) = Real.exp (-(β * ε)) * Real.exp (-(β * ε)) := by
      rw [← Real.exp_add]
      congr 1
      ring
    rw [h_split_exp]
    have h_div1 : Real.exp (-(β * ε)) / p_V ≤ 1 := (div_le_one hp_pos).mpr h_exp_le_pV
    calc (Real.exp (-(β * ε)) * Real.exp (-(β * ε))) / p_V
      _ = (Real.exp (-(β * ε)) / p_V) * Real.exp (-(β * ε)) := by ring
      _ ≤ 1 * Real.exp (-(β * ε)) :=
          mul_le_mul_of_nonneg_right h_div1 (le_of_lt (Real.exp_pos _))
      _ = Real.exp (-(β * ε)) := one_mul _
  have hexp_le_one : Real.exp (-(β * ε)) ≤ 1 := by
    have hprod : 0 ≤ β * ε := mul_nonneg hβ_nonneg (le_of_lt hε)
    calc Real.exp (-(β * ε))
      _ ≤ Real.exp 0 := Real.exp_le_exp.mpr (by linarith)
      _ = 1 := Real.exp_zero
  have hq_le_one : q ≤ 1 := le_trans hq_le_exp hexp_le_one
  have h_pow_le_q : q ^ N_links ≤ q := pow_le_of_le_one hq_nonneg hq_le_one hN_ne
  refine ⟨h_nonneg, ?_⟩
  rw [h_pow_eq] at h_div_ub
  exact le_trans h_div_ub (le_trans h_pow_le_q hq_le_exp)

/-- 2. UNCONDITIONAL JOINT `(L -> infty, beta -> +infty)` EFFECTIVE-STEP DISCHARGE:
       For ANY family of continuous 4D observables `Delta_L : GaugeField4D L G → R` satisfying
       `Delta_L >= delta_small > 0` on `{d_bar_L < eps}` and `Delta_L >= -M_large` everywhere
       (with `eps, delta_small, M_large` INDEPENDENT of `L`!), there exists a SINGLE L-INDEPENDENT
       threshold `beta_UV_star >= 0` such that SIMULTANEOUSLY FOR ALL `beta >= beta_UV_star` AND
       ALL 4D LATTICE VOLUMES `L >= 1` (`L -> infty`):
         `<Delta_L>_{L, beta} >= delta_small / 2 > 0`! -/
theorem wilsonBoltzmannExpectation4D_uniform_in_L_uv_positivity
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (Δ : ∀ (L : ℕ) [NeZero L], GaugeField4D L G → ℝ)
    (hΔ_cont : ∀ (L : ℕ) [NeZero L], Continuous (Δ L))
    (ε δ_small M_large : ℝ) (hε : 0 < ε) (hδ : 0 < δ_small) (hM : 0 ≤ M_large)
    (h_small : ∀ (L : ℕ) [NeZero L] (ω : GaugeField4D L G),
      wilsonAvgPlaquetteDefect4D G L χ ω < ε → δ_small ≤ Δ L ω)
    (h_large : ∀ (L : ℕ) [NeZero L] (ω : GaugeField4D L G), -M_large ≤ Δ L ω) :
    ∃ β_UV_star : ℝ, 0 ≤ β_UV_star ∧ ∀ (β : ℝ), β_UV_star ≤ β → ∀ (L : ℕ) [NeZero L],
      δ_small / 2 ≤ wilsonBoltzmannExpectation4D L G χ β (Δ L) ∧
      0 < wilsonBoltzmannExpectation4D L G χ β (Δ L) := by
  obtain ⟨β₀, hβ₀_nonneg, h_unif_prob⟩ :=
    wilsonAvgDefectLargeFieldProb4D_uniform_in_L_exp_bound
      G χ hχ_cont hχ_one hχ_le_one hχ_conj ε hε
  have hdm_pos : 0 < δ_small + M_large := by linarith
  have harg_pos : 0 < 2 * (δ_small + M_large) / δ_small := by positivity
  let β₁ := (1 / ε) * Real.log (2 * (δ_small + M_large) / δ_small)
  let β_UV_star := max β₀ β₁
  have hβ_star_nonneg : 0 ≤ β_UV_star := le_trans hβ₀_nonneg (le_max_left β₀ β₁)
  refine ⟨β_UV_star, hβ_star_nonneg, ?_⟩
  intro β hβ L _
  have hβ0 : 0 ≤ β := le_trans hβ_star_nonneg hβ
  have hβ_ge0 : β₀ ≤ β := le_trans (le_max_left β₀ β₁) hβ
  have hβ_ge1 : β₁ ≤ β := le_trans (le_max_right β₀ β₁) hβ
  have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast (NeZero.pos L)
  have h16_pos : 0 < 16 * ((L : ℝ) ^ 4) := by positivity
  let E_L := 16 * ((L : ℝ) ^ 4) * ε
  have hEL_pos : 0 < E_L := by dsimp [E_L]; positivity
  have h_small_scaled : ∀ ω : GaugeField4D L G, wilsonBaseDefect4D L χ ω < E_L → δ_small ≤ Δ L ω := by
    intro ω hω
    apply h_small L ω
    unfold wilsonAvgPlaquetteDefect4D
    exact (div_lt_iff₀ h16_pos).mpr (by dsimp [E_L] at hω; linarith)
  have h_exp_lb := (wilsonBoltzmannExpectation4D_unconditional_uv_positivity
    L G χ hχ_cont hχ_one hχ_le_one hχ_conj (Δ L) (hΔ_cont L) E_L δ_small M_large
    hEL_pos hδ hM h_small_scaled (h_large L)).1 β hβ0
  have h_prob_ub := (h_unif_prob β hβ_ge0 L).2
  -- Show (δ_small + M_large) * exp(-(β * ε)) <= δ_small / 2
  have h_log_le : Real.log (2 * (δ_small + M_large) / δ_small) ≤ β * ε := by
    have hm := mul_le_mul_of_nonneg_right hβ_ge1 (le_of_lt hε)
    have hc : β₁ * ε = Real.log (2 * (δ_small + M_large) / δ_small) := by
      dsimp [β₁]
      field_simp [ne_of_gt hε]
    linarith
  have h_exp_inv : Real.exp (-(β * ε)) ≤ (2 * (δ_small + M_large) / δ_small)⁻¹ := by
    have hexp := Real.exp_le_exp.mpr (neg_le_neg h_log_le)
    rw [Real.exp_neg (Real.log _), Real.exp_log harg_pos] at hexp
    exact hexp
  have h_pen_le :
      (δ_small + M_large) * wilsonAvgDefectLargeFieldProb4D G L χ β ε ≤ δ_small / 2 := by
    have hm1 := le_trans
      (mul_le_mul_of_nonneg_left h_prob_ub (le_of_lt hdm_pos))
      (mul_le_mul_of_nonneg_left h_exp_inv (le_of_lt hdm_pos))
    have hrhs : (δ_small + M_large) * (2 * (δ_small + M_large) / δ_small)⁻¹ = δ_small / 2 := by
      field_simp [ne_of_gt hdm_pos, ne_of_gt hδ]
    linarith
  unfold wilsonAvgDefectLargeFieldProb4D at h_pen_le
  exact ⟨by linarith, by linarith⟩

/-- 3. UNCONDITIONAL L-UNIFORM BULK DEFECT EXTINCTION (`lim_{beta -> +infty} sup_{L >= 1} <d_bar_L>_{L, beta} = 0`):
       For any bounded class function `-1 <= chi(u) <= 1` (`chi(1) = 1`), for EVERY tolerance `delta > 0`
       there exists an L-INDEPENDENT threshold `beta_UV_star >= 0` such that SIMULTANEOUSLY FOR ALL
       `beta >= beta_UV_star` AND ALL `L >= 1` (`L -> infty`):
         `0 <= <d_bar_L>_{L, beta} < delta`! -/
theorem wilsonAvgDefectExpectation4D_uniform_tendsto_zero
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_ge_neg_one : ∀ u : G, -1 ≤ χ u)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (δ : ℝ) (hδ : 0 < δ) :
    ∃ β_UV_star : ℝ, 0 ≤ β_UV_star ∧ ∀ (β : ℝ), β_UV_star ≤ β → ∀ (L : ℕ) [NeZero L],
      0 ≤ wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) ∧
      wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) < δ := by
  let Δ_test : ∀ (L : ℕ) [NeZero L], GaugeField4D L G → ℝ :=
    fun L _ ω => δ - wilsonAvgPlaquetteDefect4D G L χ ω
  have hΔ_cont : ∀ (L : ℕ) [NeZero L], Continuous (Δ_test L) := by
    intro L _
    have hS1_cont := (wilsonAction4D_gauge_invariant_and_continuous L χ hχ_cont hχ_one hχ_le_one hχ_conj).2.2.2
    exact continuous_const.sub (hS1_cont.div_const _)
  have h_dbar_le2 : ∀ (L : ℕ) [NeZero L] (ω : GaugeField4D L G),
      0 ≤ wilsonAvgPlaquetteDefect4D G L χ ω ∧ wilsonAvgPlaquetteDefect4D G L χ ω ≤ 2 := by
    intro L _ ω
    have hS1_nonneg := (wilsonAction4D_gauge_invariant_and_continuous L χ hχ_cont hχ_one hχ_le_one hχ_conj).2.1 ω
    have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast (NeZero.pos L)
    have h16_pos : 0 < 16 * ((L : ℝ) ^ 4) := by positivity
    unfold wilsonAvgPlaquetteDefect4D
    refine ⟨div_nonneg hS1_nonneg (le_of_lt h16_pos), ?_⟩
    have h_ub_sum : wilsonBaseDefect4D L χ ω ≤ 16 * ((L : ℝ) ^ 4) * 2 := by
      unfold wilsonBaseDefect4D
      have hs :
          (∑ x : Site4D L, ∑ μ_d : Fin 4, ∑ ν_d : Fin 4,
            (1 - χ (plaquetteHolonomy4D L ω x μ_d ν_d))) ≤
          ∑ _x : Site4D L, ∑ _μ_d : Fin 4, ∑ _ν_d : Fin 4, (2 : ℝ) :=
        Finset.sum_le_sum (fun x _ => Finset.sum_le_sum (fun μ_d _ =>
          Finset.sum_le_sum (fun ν_d _ => by linarith [hχ_ge_neg_one (plaquetteHolonomy4D L ω x μ_d ν_d)])))
      have hc : (∑ _x : Site4D L, ∑ _μ_d : Fin 4, ∑ _ν_d : Fin 4, (2 : ℝ)) = 16 * ((L : ℝ) ^ 4) * 2 := by
        simp [Site4D]
        ring
      linarith
    exact (div_le_iff₀ h16_pos).mpr (by linarith)
  obtain ⟨β_UV_star, hβ_nonneg, h_pos_test⟩ :=
    wilsonBoltzmannExpectation4D_uniform_in_L_uv_positivity
      G χ hχ_cont hχ_one hχ_le_one hχ_conj Δ_test hΔ_cont
      (δ / 2) (δ / 2) 2 (by linarith) (by linarith) (by norm_num)
      (fun L _ ω hlt => by dsimp [Δ_test]; linarith)
      (fun L _ ω => by dsimp [Δ_test]; linarith [(h_dbar_le2 L ω).2])
  refine ⟨β_UV_star, hβ_nonneg, ?_⟩
  intro β hβ L _
  have hβ0 : 0 ≤ β := le_trans hβ_nonneg hβ
  have h_gt0 := (h_pos_test β hβ L).2
  have hZ_pos := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
    L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ0 zero_lt_one).2.2.2
  have hw_pair := wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β
  have hd_cont : Continuous (wilsonAvgPlaquetteDefect4D G L χ) :=
    ((wilsonAction4D_gauge_invariant_and_continuous L χ hχ_cont hχ_one hχ_le_one hχ_conj).2.2.2).div_const _
  have hdw_int : Integrable (fun ω => wilsonAvgPlaquetteDefect4D G L χ ω * wilsonBoltzmannWeight4D L G χ β ω) (wilsonHaar4D L G) :=
    (hd_cont.mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_exp_nonneg : 0 ≤ wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) := by
    unfold wilsonBoltzmannExpectation4D
    refine div_nonneg (integral_nonneg (fun ω => ?_)) (le_of_lt hZ_pos)
    exact mul_nonneg (h_dbar_le2 L ω).1 (le_of_lt (Real.exp_pos _))
  have h_lin :
      wilsonBoltzmannExpectation4D L G χ β (Δ_test L) =
        δ - wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) := by
    unfold wilsonBoltzmannExpectation4D
    have h_fn :
        (fun ω => Δ_test L ω * wilsonBoltzmannWeight4D L G χ β ω) =
          (fun ω => δ * wilsonBoltzmannWeight4D L G χ β ω -
            wilsonAvgPlaquetteDefect4D G L χ ω * wilsonBoltzmannWeight4D L G χ β ω) := by
      ext ω
      dsimp [Δ_test]
      ring
    rw [h_fn, integral_sub (hw_pair.2.const_mul δ) hdw_int, integral_const_mul]
    have hZ_def : (∫ a, wilsonBoltzmannWeight4D L G χ β a ∂wilsonHaar4D L G) = wilsonPartition4D L G χ β := rfl
    rw [sub_div, hZ_def, mul_div_cancel_right₀ δ (ne_of_gt hZ_pos)]
  exact ⟨h_exp_nonneg, by linarith [h_gt0, h_lin]⟩

end UniformInfiniteVolumeHaar

end RiemannBlueprint.PipelineStageL104UDCUniformInfiniteVolumeHaarConcentrationAndContinuumUV
