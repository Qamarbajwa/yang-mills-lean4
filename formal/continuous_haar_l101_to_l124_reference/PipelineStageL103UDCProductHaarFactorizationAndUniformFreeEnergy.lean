import Mathlib.MeasureTheory.Constructions.Pi
import RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit

/-!
Pipeline Stage L103 — Hop 96 (Rung 2A / Contract C106): Exact Product-Haar Factorization
`wilsonHaar4D L G = Measure.pi (fun _ => haarSingleLink G)` and Unconditional L-Uniform
(`L -> infty`) 4D Intensive Free-Energy Density Bound.

Eliminates the `L^4` volume-entropy growth of Rung 1 by factoring `wilsonHaar4D L G` into
`4 * L^4` copies of the single-link Haar measure `haarSingleLink G`, proving that `L^4`
cancels identically in the intensive free-energy density across ALL `L >= 1`!

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false

namespace RiemannBlueprint.PipelineStageL103UDCProductHaarFactorizationAndUniformFreeEnergy

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance

section ProductHaarFactorization

variable (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]

/-- Normalized continuous Haar probability measure on a SINGLE link copy of `G` (independent of `L`!). -/
noncomputable def haarSingleLink : Measure G :=
  haarMeasure (⊤ : PositiveCompacts G)

instance haarSingleLink_isHaarMeasure : IsHaarMeasure (haarSingleLink G) :=
  isHaarMeasure_haarMeasure (⊤ : PositiveCompacts G)

instance haarSingleLink_isProbabilityMeasure : IsProbabilityMeasure (haarSingleLink G) :=
  ⟨by unfold haarSingleLink; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩

/-- Exact link cardinality on the 4D torus `(Fin L)^4 × Fin 4`: `4 * L^4`. -/
theorem card_gaugeLinks4D (L : ℕ) : Fintype.card (Site4D L × Fin 4) = 4 * (L ^ 4) := by
  simp [Site4D]
  ring

/-- 1. EXACT PRODUCT-HAAR IDENTITY:
       The 4D group Haar measure `wilsonHaar4D L G` equals the product measure of `4 * L^4`
       independent copies of `haarSingleLink G`! -/
theorem wilsonHaar4D_eq_pi_singleLink (L : ℕ) :
    wilsonHaar4D L G = Measure.pi (fun _ : Site4D L × Fin 4 => haarSingleLink G) := by
  rw [wilsonHaar4D, haarMeasure_eq_iff]
  rw [PositiveCompacts.coe_top, measure_univ]

/-- Exact `4 * L^4`-power evaluation of `wilsonHaar4D L G` on any homogeneous single-link box `V^{4 L^4}`. -/
theorem wilsonHaar4D_box_measureReal_eq_pow (L : ℕ) (V : Set G) :
    (wilsonHaar4D L G).real (Set.univ.pi (fun _ : Site4D L × Fin 4 => V)) =
      ((haarSingleLink G).real V) ^ (4 * (L ^ 4)) := by
  rw [wilsonHaar4D_eq_pi_singleLink, Measure.real, Measure.pi_pi,
      Finset.prod_const, Finset.card_univ, card_gaugeLinks4D, ENNReal.toReal_pow]
  rfl

/-- 2. L-INDEPENDENT SINGLE-LINK IDENTITY NEIGHBORHOOD LEMMA:
       By topological group continuity at `1 in G` (with ZERO dependence on `L`!), for every `eta > 0`
       there exists an open neighborhood `V` of `1 in G` with `0 < mu_G(V) <= 1` such that whenever
       four links `u1, u2, u3, u4 in V`, their plaquette defect satisfies `1 - chi(u1 u2 u3^{-1} u4^{-1}) < eta`. -/
theorem exists_singleLink_open_ball_plaquette_defect_lt
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (η : ℝ) (hη : 0 < η) :
    ∃ V : Set G, IsOpen V ∧ (1 : G) ∈ V ∧
      0 < (haarSingleLink G).real V ∧ (haarSingleLink G).real V ≤ 1 ∧
      ∀ u₁ u₂ u₃ u₄ : G, u₁ ∈ V → u₂ ∈ V → u₃ ∈ V → u₄ ∈ V →
        1 - χ (u₁ * u₂ * u₃⁻¹ * u₄⁻¹) < η := by
  let P : (G × G) × (G × G) → ℝ :=
    fun p => 1 - χ (p.1.1 * p.1.2 * p.2.1⁻¹ * p.2.2⁻¹)
  have hP_cont : Continuous P := by
    refine continuous_const.sub (hχ_cont.comp ?_)
    exact (((continuous_fst.comp continuous_fst).mul (continuous_snd.comp continuous_fst)).mul
      (continuous_fst.comp continuous_snd).inv).mul (continuous_snd.comp continuous_snd).inv
  let W_top : Set ((G × G) × (G × G)) := P ⁻¹' Set.Iio η
  have hW_open : IsOpen W_top := isOpen_Iio.preimage hP_cont
  have h1_mem : ((1 : G × G), (1 : G × G)) ∈ W_top := by
    simp [W_top, P, hχ_one, hη]
  obtain ⟨A₁, A₂, hA₁_open, hA₂_open, h1A₁, h1A₂, hA_sub⟩ :=
    isOpen_prod_iff.mp hW_open (1, 1) (1, 1) h1_mem
  let W_mid : Set (G × G) := A₁ ∩ A₂
  have hW_mid_open : IsOpen W_mid := hA₁_open.inter hA₂_open
  have h1_mid : ((1 : G), (1 : G)) ∈ W_mid := ⟨h1A₁, h1A₂⟩
  obtain ⟨V₁, V₂, hV₁_open, hV₂_open, h1V₁, h1V₂, hV_sub⟩ :=
    isOpen_prod_iff.mp hW_mid_open 1 1 h1_mid
  let V : Set G := V₁ ∩ V₂
  have hV_open : IsOpen V := hV₁_open.inter hV₂_open
  have h1V : (1 : G) ∈ V := ⟨h1V₁, h1V₂⟩
  have hμV_enn : 0 < haarSingleLink G V := hV_open.measure_pos (haarSingleLink G) ⟨1, h1V⟩
  have hμV_pos : 0 < (haarSingleLink G).real V := by
    rw [Measure.real]
    exact ENNReal.toReal_pos hμV_enn.ne' (measure_ne_top _ V)
  have hμV_le1 : (haarSingleLink G).real V ≤ 1 := by
    rw [Measure.real]
    have hsub : haarSingleLink G V ≤ haarSingleLink G Set.univ := measure_mono (Set.subset_univ V)
    rw [measure_univ] at hsub
    exact ENNReal.toReal_le_of_le_ofReal zero_le_one (by simpa using hsub)
  refine ⟨V, hV_open, h1V, hμV_pos, hμV_le1, ?_⟩
  intro u₁ u₂ u₃ u₄ hu₁ hu₂ hu₃ hu₄
  have hp1 : (u₁, u₂) ∈ W_mid := hV_sub ⟨hu₁.1, hu₂.2⟩
  have hp2 : (u₃, u₄) ∈ W_mid := hV_sub ⟨hu₃.1, hu₄.2⟩
  have hp_all : ((u₁, u₂), (u₃, u₄)) ∈ W_top := hA_sub ⟨hp1.1, hp2.2⟩
  exact hp_all

/-- Intensive 4D Wilson free-energy density per link: `f_{L, beta} = - ln(Z_{L, beta}) / (4 * L^4 * beta)`. -/
noncomputable def wilsonFreeEnergyDensity4D (L : ℕ) [NeZero L]
    (χ : G → ℝ) (β : ℝ) : ℝ :=
  -Real.log (wilsonPartition4D L G χ β) / (4 * ((L : ℝ) ^ 4) * β)

/-- 3. UNCONDITIONAL PRODUCT-HAAR PARTITION LOWER BOUND & L-UNIFORM FREE-ENERGY DENSITY BOUND:
       For every `eta > 0`:
       (a) Using the L-independent single-link neighborhood `V` (`p_V = mu_G(V) > 0`), for EVERY
           4D lattice size `L >= 1` and `beta >= 0`:
             `p_V ^ (4 * L^4) * exp(-16 * L^4 * beta * eta) <= Z_{L, beta} <= 1`.
       (b) There exists an L-INDEPENDENT constant `C_eta >= 0` (`C_eta = -ln p_V`) such that
           SIMULTANEOUSLY FOR ALL `L >= 1` (`L -> infty`) and ALL `beta > 0`:
             `0 <= wilsonFreeEnergyDensity4D L G chi beta <= 4 * eta + C_eta / beta`! -/
theorem wilsonPartition4D_product_haar_and_uniform_free_energy_bound
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (η : ℝ) (hη : 0 < η) :
    ∃ (p_V C_η : ℝ), 0 < p_V ∧ p_V ≤ 1 ∧ 0 ≤ C_η ∧ C_η = -Real.log p_V ∧
      (∀ (L : ℕ) [NeZero L] (β : ℝ), 0 ≤ β →
        (p_V ^ (4 * (L ^ 4))) * Real.exp (-(β * (16 * ((L : ℝ) ^ 4) * η))) ≤
          wilsonPartition4D L G χ β ∧
        wilsonPartition4D L G χ β ≤ 1) ∧
      (∀ (L : ℕ) [NeZero L] (β : ℝ), 0 < β →
        0 ≤ wilsonFreeEnergyDensity4D G L χ β ∧
        wilsonFreeEnergyDensity4D G L χ β ≤ 4 * η + C_η / β) := by
  obtain ⟨V, hV_open, _, hp_pos, hp_le1, hV_plaq⟩ :=
    exists_singleLink_open_ball_plaquette_defect_lt G χ hχ_cont hχ_one η hη
  let p_V := (haarSingleLink G).real V
  let C_η := -Real.log p_V
  have hC_nonneg : 0 ≤ C_η := by
    dsimp [C_η]
    have hlog_le : Real.log p_V ≤ 0 := Real.log_nonpos (le_of_lt hp_pos) hp_le1
    linarith
  have h_part_Z : ∀ (L : ℕ) [NeZero L] (β : ℝ), 0 ≤ β →
      (p_V ^ (4 * (L ^ 4))) * Real.exp (-(β * (16 * ((L : ℝ) ^ 4) * η))) ≤
        wilsonPartition4D L G χ β ∧
      wilsonPartition4D L G χ β ≤ 1 := by
    intro L _ β hβ
    let μ := wilsonHaar4D L G
    let Box_L : Set (GaugeField4D L G) := Set.univ.pi (fun _ : Site4D L × Fin 4 => V)
    have hBox_meas : MeasurableSet Box_L :=
      MeasurableSet.univ_pi (fun _ => hV_open.measurableSet)
    have hw_int := (wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β).2
    have h_ub := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
      L G χ hχ_cont hχ_one hχ_le_one hχ_conj β η hβ hη).2.2.1
    have h_S1_on_Box : ∀ ω ∈ Box_L, wilsonBaseDefect4D L χ ω ≤ 16 * ((L : ℝ) ^ 4) * η := by
      intro ω hω
      have h_pt : ∀ (x : Site4D L) (μ_d ν_d : Fin 4),
          1 - χ (plaquetteHolonomy4D L ω x μ_d ν_d) ≤ η := by
        intro x μ_d ν_d
        exact le_of_lt (hV_plaq
          (ω (x, μ_d)) (ω (shiftSite4D L x μ_d, ν_d))
          (ω (shiftSite4D L x ν_d, μ_d)) (ω (x, ν_d))
          (hω (x, μ_d) (Set.mem_univ _))
          (hω (shiftSite4D L x μ_d, ν_d) (Set.mem_univ _))
          (hω (shiftSite4D L x ν_d, μ_d) (Set.mem_univ _))
          (hω (x, ν_d) (Set.mem_univ _)))
      unfold wilsonBaseDefect4D
      have hsum_le :
          (∑ x : Site4D L, ∑ μ_d : Fin 4, ∑ ν_d : Fin 4,
            (1 - χ (plaquetteHolonomy4D L ω x μ_d ν_d))) ≤
          ∑ _x : Site4D L, ∑ _μ_d : Fin 4, ∑ _ν_d : Fin 4, η :=
        Finset.sum_le_sum (fun x _ => Finset.sum_le_sum (fun μ_d _ =>
          Finset.sum_le_sum (fun ν_d _ => h_pt x μ_d ν_d)))
      have h_const_sum :
          (∑ _x : Site4D L, ∑ _μ_d : Fin 4, ∑ _ν_d : Fin 4, η) = 16 * ((L : ℝ) ^ 4) * η := by
        simp [Site4D]
        ring
      linarith
    have h_w_on_Box : ∀ ω ∈ Box_L,
        Real.exp (-(β * (16 * ((L : ℝ) ^ 4) * η))) ≤ wilsonBoltzmannWeight4D L G χ β ω := by
      intro ω hω
      unfold wilsonBoltzmannWeight4D wilsonAction4D
      exact Real.exp_le_exp.mpr (neg_le_neg (mul_le_mul_of_nonneg_left (h_S1_on_Box ω hω) hβ))
    have hm := setIntegral_mono_on integrableOn_const hw_int.integrableOn hBox_meas h_w_on_Box
    rw [setIntegral_const, smul_eq_mul, wilsonHaar4D_box_measureReal_eq_pow] at hm
    have hw_nonneg : 0 ≤ᵐ[μ] wilsonBoltzmannWeight4D L G χ β :=
      Filter.Eventually.of_forall (fun ω => le_of_lt (Real.exp_pos _))
    have h_le_Z := le_trans hm (setIntegral_le_integral hw_int hw_nonneg)
    exact ⟨h_le_Z, h_ub⟩
  refine ⟨p_V, C_η, hp_pos, hp_le1, hC_nonneg, rfl, h_part_Z, ?_⟩
  intro L _ β hβ_pos
  have hβ0 : 0 ≤ β := le_of_lt hβ_pos
  have hZ_pair := h_part_Z L β hβ0
  have hL_pos_nat : 0 < L := NeZero.pos L
  have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast hL_pos_nat
  have h_denom_pos : 0 < 4 * ((L : ℝ) ^ 4) * β := by positivity
  have h_lhs_pos : 0 < (p_V ^ (4 * (L ^ 4))) * Real.exp (-(β * (16 * ((L : ℝ) ^ 4) * η))) :=
    mul_pos (pow_pos hp_pos _) (Real.exp_pos _)
  have hZ_pos : 0 < wilsonPartition4D L G χ β := lt_of_lt_of_le h_lhs_pos hZ_pair.1
  have hlog_Z_nonpos : Real.log (wilsonPartition4D L G χ β) ≤ 0 :=
    Real.log_nonpos (le_of_lt hZ_pos) hZ_pair.2
  have h_fe_nonneg : 0 ≤ wilsonFreeEnergyDensity4D G L χ β := by
    unfold wilsonFreeEnergyDensity4D
    exact div_nonneg (by linarith) (le_of_lt h_denom_pos)
  have hlog_lb :
      Real.log ((p_V ^ (4 * (L ^ 4))) * Real.exp (-(β * (16 * ((L : ℝ) ^ 4) * η)))) ≤
        Real.log (wilsonPartition4D L G χ β) :=
    Real.log_le_log h_lhs_pos hZ_pair.1
  rw [Real.log_mul (ne_of_gt (pow_pos hp_pos _)) (ne_of_gt (Real.exp_pos _)),
      Real.log_pow, Real.log_exp] at hlog_lb
  have hcast : ((4 * (L ^ 4) : ℕ) : ℝ) = 4 * ((L : ℝ) ^ 4) := by push_cast; ring
  rw [hcast] at hlog_lb
  have h_neg_log_ub :
      -Real.log (wilsonPartition4D L G χ β) ≤
        4 * ((L : ℝ) ^ 4) * C_η + β * (16 * ((L : ℝ) ^ 4) * η) := by
    dsimp [C_η]
    linarith
  have h_fe_ub : wilsonFreeEnergyDensity4D G L χ β ≤ 4 * η + C_η / β := by
    unfold wilsonFreeEnergyDensity4D
    have hdiv := div_le_div_of_nonneg_right h_neg_log_ub (le_of_lt h_denom_pos)
    have h_rhs_eq :
        (4 * ((L : ℝ) ^ 4) * C_η + β * (16 * ((L : ℝ) ^ 4) * η)) / (4 * ((L : ℝ) ^ 4) * β) =
          4 * η + C_η / β := by
      field_simp [ne_of_gt hL_pos, ne_of_gt hβ_pos]
      ring
    linarith
  exact ⟨h_fe_nonneg, h_fe_ub⟩

end ProductHaarFactorization

end RiemannBlueprint.PipelineStageL103UDCProductHaarFactorizationAndUniformFreeEnergy
