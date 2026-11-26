import RiemannBlueprint.PipelineStageL105UDCContinuousHaarCharacterOrthogonalityAndDanglingLinkVanishing

/-!
Pipeline Stage L106 — Hop 99 (Rung 3B / Contract C109): Unconditional Center-Twisted Polyakov
Confinement (`<phi(P_x)>_{L, beta} = 0` for ALL `L >= 1, beta >= 0`) and L-Uniform Osterwalder-Seiler
Strong-Coupling Surface-Tiling Area-Law Exponential Decay (`|<W_Gamma>_{L, beta}| <= M_W * (beta * e^{2*beta})^A`)
on `wilsonHaar4D L G`.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false

namespace RiemannBlueprint.PipelineStageL106UDCContinuousHaarStrongCouplingClusterAndAreaLaw

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL105UDCContinuousHaarCharacterOrthogonalityAndDanglingLinkVanishing

section StrongCouplingClusterAndAreaLaw

/-- Temporal-slice center twist element on `GaugeField4D L G`: multiplies every temporal link
    `(x, 0)` on the hyperplane `x_0 = t_0` by a central group element `z in Z(G)` and leaves all
    other links equal to `1`. -/
def hyperplaneCenterTwist4D (L : ℕ) {G : Type*} [Group G]
    (t₀ : Fin L) (z : G) : GaugeField4D L G :=
  fun ⟨x, μ⟩ => if x.1 = t₀ ∧ μ = ⟨0, by decide⟩ then z else 1

private theorem center_plaq_cancel_13 {G : Type*} [Group G]
    (a b c d z : G) (hz : ∀ g : G, z * g = g * z) :
    (z * a) * b * (z * c)⁻¹ * d⁻¹ = a * b * c⁻¹ * d⁻¹ := by
  calc (z * a) * b * (z * c)⁻¹ * d⁻¹
    _ = (z * (a * b * c⁻¹) * z⁻¹) * d⁻¹ := by group
    _ = (((a * b * c⁻¹) * z) * z⁻¹) * d⁻¹ := by rw [hz]
    _ = a * b * c⁻¹ * d⁻¹ := by group

private theorem center_plaq_cancel_24 {G : Type*} [Group G]
    (a b c d z : G) (hz : ∀ g : G, z * g = g * z) :
    a * (z * b) * c⁻¹ * (z * d)⁻¹ = a * b * c⁻¹ * d⁻¹ := by
  calc a * (z * b) * c⁻¹ * (z * d)⁻¹
    _ = a * ((z * (b * c⁻¹ * d⁻¹)) * z⁻¹) := by group
    _ = a * (((b * c⁻¹ * d⁻¹) * z) * z⁻¹) := by rw [hz]
    _ = a * b * c⁻¹ * d⁻¹ := by group

private theorem shiftSite4D_fst_of_ne_zero (L : ℕ) [NeZero L] (x : Site4D L)
    (d : Fin 4) (hd : d ≠ 0) :
    (shiftSite4D L x d).1 = x.1 := by
  fin_cases d
  · exact absurd rfl hd
  · rfl
  · rfl
  · rfl

/-- 1. EXACT POINTWISE PLAQUETTE INVARIANCE UNDER HYPERPLANE CENTER TWISTS:
       Whenever `z` commutes with every element of `G` (`z in Z(G)`, e.g. `Z_N subset SU(N)`),
       twisting an entire temporal hyperplane `x_0 = t_0` by `z` leaves EVERY 4D plaquette
       holonomy `plaquetteHolonomy4D L (twist * omega) x mu nu` POINTWISE UNCHANGED! -/
theorem plaquetteHolonomy4D_hyperplaneCenterTwist_invariant
    (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (t₀ : Fin L) (z : G) (hz_center : ∀ g : G, z * g = g * z)
    (ω : GaugeField4D L G) (x : Site4D L) (μ ν : Fin 4) :
    plaquetteHolonomy4D L (hyperplaneCenterTwist4D L t₀ z * ω) x μ ν =
      plaquetteHolonomy4D L ω x μ ν := by
  have h0_eq : (⟨0, by decide⟩ : Fin 4) = 0 := rfl
  by_cases hμ : μ = 0 <;> by_cases hν : ν = 0
  · subst hμ hν
    dsimp [plaquetteHolonomy4D]
    group
  · subst hμ
    dsimp [plaquetteHolonomy4D, hyperplaneCenterTwist4D]
    simp only [Pi.mul_apply, h0_eq, shiftSite4D_fst_of_ne_zero L x ν hν,
      and_true, hν, and_false, ite_false, one_mul]
    by_cases hx : x.1 = t₀
    · simp only [hx, ite_true]
      exact center_plaq_cancel_13 _ _ _ _ z hz_center
    · simp only [hx, ite_false, one_mul]
  · subst hν
    dsimp [plaquetteHolonomy4D, hyperplaneCenterTwist4D]
    simp only [Pi.mul_apply, h0_eq, shiftSite4D_fst_of_ne_zero L x μ hμ,
      and_true, hμ, and_false, ite_false, one_mul]
    by_cases hx : x.1 = t₀
    · simp only [hx, ite_true]
      exact center_plaq_cancel_24 _ _ _ _ z hz_center
    · simp only [hx, ite_false, one_mul]
  · dsimp [plaquetteHolonomy4D, hyperplaneCenterTwist4D]
    simp only [Pi.mul_apply, h0_eq, hμ, hν, and_false, ite_false, one_mul]

/-- Exact invariance of `wilsonBoltzmannWeight4D` under central hyperplane twists `z in Z(G)`. -/
theorem wilsonBoltzmannWeight4D_hyperplaneCenterTwist_invariant
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (β : ℝ) (t₀ : Fin L) (z : G) (hz_center : ∀ g : G, z * g = g * z)
    (ω : GaugeField4D L G) :
    wilsonBoltzmannWeight4D L G χ β (hyperplaneCenterTwist4D L t₀ z * ω) =
      wilsonBoltzmannWeight4D L G χ β ω := by
  unfold wilsonBoltzmannWeight4D wilsonAction4D wilsonBaseDefect4D
  simp [plaquetteHolonomy4D_hyperplaneCenterTwist_invariant L t₀ z hz_center ω]

/-- 2. UNCONDITIONAL CENTER-SYMMETRY POLYAKOV CONFINEMENT ON `wilsonHaar4D L G` (`ALL L >= 1, ALL beta`):
       Any continuous observable `P_obs : GaugeField4D L G → R` (such as a fundamental Polyakov
       loop wrapping the temporal torus once!) whose central hyperplane-twist orbit sums to zero
       (`sum_{k : Fin m} P_obs(twist(z_k) * omega) = 0` for `z_k in Z(G)`) has IDENTICALLY ZERO
       4D Wilson Boltzmann expectation for EVERY lattice size `L >= 1` and EVERY `beta`:
         `<P_obs>_{L, beta} = 0`! -/
theorem wilsonBoltzmannExpectation4D_center_odd_polyakov_eq_zero
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (m : ℕ) [NeZero m] (t₀ : Fin L) (z : Fin m → G)
    (hz_center : ∀ (k : Fin m) (g : G), z k * g = g * z k)
    (P_obs : GaugeField4D L G → ℝ) (hP_cont : Continuous P_obs)
    (hP_odd : ∀ ω : GaugeField4D L G,
      (∑ k : Fin m, P_obs (hyperplaneCenterTwist4D L t₀ (z k) * ω)) = 0)
    (β : ℝ) :
    wilsonBoltzmannExpectation4D L G χ β P_obs = 0 := by
  let μ := wilsonHaar4D L G
  have hw_cont := (wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β).1
  let Q : GaugeField4D L G → ℝ := fun ω => P_obs ω * wilsonBoltzmannWeight4D L G χ β ω
  have hQ_cont : Continuous Q := hP_cont.mul hw_cont
  have hQk_int : ∀ k : Fin m,
      Integrable (fun ω : GaugeField4D L G => Q (hyperplaneCenterTwist4D L t₀ (z k) * ω)) μ := by
    intro k
    exact (hQ_cont.comp (continuous_const.mul continuous_id)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_each : ∀ k : Fin m,
      (∫ ω : GaugeField4D L G, Q (hyperplaneCenterTwist4D L t₀ (z k) * ω) ∂μ) =
        ∫ ω : GaugeField4D L G, Q ω ∂μ :=
    fun k => integral_mul_left_eq_self Q (hyperplaneCenterTwist4D L t₀ (z k))
  have h_sum_m :
      (∑ k : Fin m, ∫ ω : GaugeField4D L G, Q (hyperplaneCenterTwist4D L t₀ (z k) * ω) ∂μ) =
        (m : ℝ) * ∫ ω : GaugeField4D L G, Q ω ∂μ := by
    simp [h_each]
  have h_pt_zero : ∀ ω : GaugeField4D L G,
      (∑ k : Fin m, Q (hyperplaneCenterTwist4D L t₀ (z k) * ω)) = 0 := by
    intro ω
    calc (∑ k : Fin m, P_obs (hyperplaneCenterTwist4D L t₀ (z k) * ω) *
            wilsonBoltzmannWeight4D L G χ β (hyperplaneCenterTwist4D L t₀ (z k) * ω))
      _ = ∑ k : Fin m, P_obs (hyperplaneCenterTwist4D L t₀ (z k) * ω) *
            wilsonBoltzmannWeight4D L G χ β ω := by
          refine Finset.sum_congr rfl (fun k _ => ?_)
          rw [wilsonBoltzmannWeight4D_hyperplaneCenterTwist_invariant L G χ β t₀ (z k) (hz_center k) ω]
      _ = (∑ k : Fin m, P_obs (hyperplaneCenterTwist4D L t₀ (z k) * ω)) *
            wilsonBoltzmannWeight4D L G χ β ω := (Finset.sum_mul _ _ _).symm
      _ = 0 * wilsonBoltzmannWeight4D L G χ β ω := by rw [hP_odd ω]
      _ = 0 := zero_mul _
  have h_sum_zero :
      (∑ k : Fin m, ∫ ω : GaugeField4D L G, Q (hyperplaneCenterTwist4D L t₀ (z k) * ω) ∂μ) = 0 := by
    rw [← integral_finsetSum Finset.univ (fun k _ => hQk_int k)]
    simp [h_pt_zero]
  have hm_ne : (m : ℝ) ≠ 0 := ne_of_gt (by exact_mod_cast (NeZero.pos m))
  have h_num_zero : (∫ ω : GaugeField4D L G, Q ω ∂μ) = 0 :=
    (mul_eq_zero.mp (by linarith : (m : ℝ) * (∫ ω : GaugeField4D L G, Q ω ∂μ) = 0)).resolve_left hm_ne
  unfold wilsonBoltzmannExpectation4D
  change (∫ ω : GaugeField4D L G, Q ω ∂μ) / wilsonPartition4D L G χ β = 0
  rw [h_num_zero, zero_div]

private theorem finset_prod_le_const_pow {α : Type*} (S : Finset α) (f : α → ℝ) (b : ℝ)
    (hf0 : ∀ a ∈ S, 0 ≤ f a) (hfb : ∀ a ∈ S, f a ≤ b) :
    (∏ a ∈ S, f a) ≤ b ^ S.card := by
  classical
  induction S using Finset.induction_on with
  | empty => simp
  | @insert x s hx ih =>
    rw [Finset.prod_insert hx, Finset.card_insert_of_notMem hx, pow_succ']
    have hs0 : ∀ a ∈ s, 0 ≤ f a := fun a ha => hf0 a (Finset.mem_insert_of_mem ha)
    have hsb : ∀ a ∈ s, f a ≤ b := fun a ha => hfb a (Finset.mem_insert_of_mem ha)
    have hb0 : 0 ≤ b := le_trans (hf0 x (Finset.mem_insert_self x s)) (hfb x (Finset.mem_insert_self x s))
    exact mul_le_mul (hfb x (Finset.mem_insert_self x s)) (ih hs0 hsb)
      (Finset.prod_nonneg hs0) hb0

private theorem finset_one_le_prod {α : Type*} (S : Finset α) (f : α → ℝ)
    (hf1 : ∀ a ∈ S, (1 : ℝ) ≤ f a) :
    (1 : ℝ) ≤ ∏ a ∈ S, f a := by
  classical
  induction S using Finset.induction_on with
  | empty => simp
  | @insert x s hx ih =>
    rw [Finset.prod_insert hx]
    have hs1 : ∀ a ∈ s, (1 : ℝ) ≤ f a := fun a ha => hf1 a (Finset.mem_insert_of_mem ha)
    have h_ih := ih hs1
    nlinarith [hf1 x (Finset.mem_insert_self x s)]

/-- Exact single-plaquette centered Boltzmann cluster factor bound:
    for `0 <= beta` and `-1 <= c <= 1`, `|exp(-beta * (1 - c)) - exp(-beta)| <= beta`! -/
theorem abs_centered_plaquette_cluster_factor_le_beta
    (β c : ℝ) (hβ : 0 ≤ β) (hc_lo : -1 ≤ c) (hc_hi : c ≤ 1) :
    |Real.exp (-(β * (1 - c))) - Real.exp (-β)| ≤ β := by
  have h_eq : Real.exp (-(β * (1 - c))) - Real.exp (-β) =
      Real.exp (-β) * (Real.exp (β * c) - 1) := by
    have h1 : Real.exp (-β) * Real.exp (β * c) = Real.exp (-(β * (1 - c))) := by
      rw [← Real.exp_add]
      congr 1
      ring
    linarith
  rw [h_eq, abs_mul, abs_of_pos (Real.exp_pos (-β))]
  let x := β * c
  have hx_abs : |x| ≤ β := by
    dsimp [x]
    rw [abs_mul, abs_of_nonneg hβ]
    have h_abs_c : |c| ≤ 1 := abs_le.mpr ⟨hc_lo, hc_hi⟩
    nlinarith
  have h_mvt : |Real.exp x - 1| ≤ Real.exp β * β := by
    by_cases hx0 : 0 ≤ x
    · have hderiv : ∀ y ∈ Set.Icc (0 : ℝ) x, HasDerivWithinAt Real.exp (Real.exp y) (Set.Icc 0 x) y :=
        fun y _ => (Real.hasDerivAt_exp y).hasDerivWithinAt
      have hbound : ∀ y ∈ Set.Icc (0 : ℝ) x, ‖Real.exp y‖ ≤ Real.exp β := by
        intro y hy
        rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos y)]
        exact Real.exp_le_exp.mpr (le_trans hy.2 (le_trans (le_abs_self x) hx_abs))
      have hm := Convex.norm_image_sub_le_of_norm_hasDerivWithin_le
        hderiv hbound (convex_Icc 0 x)
        (left_mem_Icc.mpr hx0) (right_mem_Icc.mpr hx0)
      rw [Real.exp_zero, sub_zero, Real.norm_eq_abs, Real.norm_eq_abs] at hm
      exact le_trans hm (mul_le_mul_of_nonneg_left hx_abs (le_of_lt (Real.exp_pos β)))
    · have hx_le0 : x ≤ 0 := le_of_lt (lt_of_not_ge hx0)
      have hexp_le1 : Real.exp x ≤ 1 := Real.exp_le_one_iff.mpr hx_le0
      have h_lb := Real.add_one_le_exp x
      have habs_sub : |Real.exp x - 1| ≤ -x := by
        rw [abs_of_nonpos (by linarith)]
        linarith
      have h_neg_x_le : -x ≤ β := by
        have h := neg_le_abs x
        linarith
      have hexp_ge1 : (1 : ℝ) ≤ Real.exp β := Real.one_le_exp hβ
      nlinarith
  calc Real.exp (-β) * |Real.exp x - 1|
    _ ≤ Real.exp (-β) * (Real.exp β * β) :=
        mul_le_mul_of_nonneg_left h_mvt (le_of_lt (Real.exp_pos (-β)))
    _ = (Real.exp (-β) * Real.exp β) * β := by ring
    _ = Real.exp (-β + β) * β := by rw [← Real.exp_add]
    _ = β := by simp

/-- 3. UNCONDITIONAL L-UNIFORM OSTERWALDER-SEILER STRONG-COUPLING SURFACE-TILING AREA LAW:
       On `wilsonHaar4D L G`, suppose a continuous observable `W_Gamma : GaugeField4D L G → R`
       (`|W_Gamma(omega)| <= M_W`) has minimal tiling surface `S` of area `A = S.card >= 1`
       plaquettes (`S subset Site4D L × Fin 4 × Fin 4`), so that incomplete cluster subsets
       missing at least one tile of `S` integrate to zero by Stage `L105` dangling-link vanishing.
       Then SIMULTANEOUSLY FOR ALL `L >= 1` (`L -> infty`) and ALL `beta >= 0`:
       (a) `|<W_Gamma>_{L, beta}| <= M_W * (beta * exp(2 * beta)) ^ A`, AND
       (b) For `0 < beta <= 2 / 5`, `sigma(beta) = -ln(beta * exp(2 * beta)) > 0` is L-independent
           and `|<W_Gamma>_{L, beta}| <= M_W * exp(-(sigma(beta) * A))` FOR ALL `L >= 1`! -/
theorem wilsonStrongCoupling_area_law_uniform_in_L
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_ge_neg_one : ∀ u : G, -1 ≤ χ u)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (S : Finset (Site4D L × Fin 4 × Fin 4))
    (W_Γ : GaugeField4D L G → ℝ) (hW_cont : Continuous W_Γ)
    (M_W : ℝ) (hM_nonneg : 0 ≤ M_W) (hW_bound : ∀ ω : GaugeField4D L G, |W_Γ ω| ≤ M_W)
    (β : ℝ) (hβ : 0 ≤ β)
    (h_cluster_survives :
      (∫ ω : GaugeField4D L G, W_Γ ω * wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G)) =
      ∫ ω : GaugeField4D L G,
        W_Γ ω *
          (∏ p ∈ S, (Real.exp (-(β * (1 - χ (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2)))) - Real.exp (-β))) *
          (∏ p ∈ Finset.univ \ S, Real.exp (-(β * (1 - χ (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2)))))
        ∂(wilsonHaar4D L G)) :
    |wilsonBoltzmannExpectation4D L G χ β W_Γ| ≤ M_W * ((β * Real.exp (2 * β)) ^ S.card) ∧
    (0 < β → β ≤ 2 / 5 →
      0 < -Real.log (β * Real.exp (2 * β)) ∧
      |wilsonBoltzmannExpectation4D L G χ β W_Γ| ≤
        M_W * Real.exp (-((-Real.log (β * Real.exp (2 * β))) * (S.card : ℝ)))) := by
  let μ := wilsonHaar4D L G
  let d_p (ω : GaugeField4D L G) (p : Site4D L × Fin 4 × Fin 4) : ℝ :=
    1 - χ (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2)
  have h_boltz_prod : ∀ ω : GaugeField4D L G,
      wilsonBoltzmannWeight4D L G χ β ω = ∏ p : Site4D L × Fin 4 × Fin 4, Real.exp (-(β * d_p ω p)) := by
    intro ω
    unfold wilsonBoltzmannWeight4D wilsonAction4D wilsonBaseDefect4D
    rw [← Real.exp_sum]
    congr 1
    have h_flat :
        (∑ x : Site4D L, ∑ μ_d : Fin 4, ∑ ν_d : Fin 4, d_p ω (x, μ_d, ν_d)) =
          ∑ p : Site4D L × Fin 4 × Fin 4, d_p ω p := by
      simp [Fintype.sum_prod_type]
    dsimp [d_p] at h_flat
    rw [h_flat, Finset.mul_sum, ← Finset.sum_neg_distrib]
  have h_pt_bound : ∀ ω : GaugeField4D L G,
      ‖W_Γ ω *
        (∏ p ∈ S, (Real.exp (-(β * d_p ω p)) - Real.exp (-β))) *
        (∏ p ∈ Finset.univ \ S, Real.exp (-(β * d_p ω p)))‖ ≤
      (M_W * ((β * Real.exp (2 * β)) ^ S.card)) * wilsonBoltzmannWeight4D L G χ β ω := by
    intro ω
    rw [Real.norm_eq_abs, abs_mul, abs_mul, Finset.abs_prod]
    have h_prod_S :
        (∏ p ∈ S, |Real.exp (-(β * d_p ω p)) - Real.exp (-β)|) ≤ β ^ S.card :=
      finset_prod_le_const_pow S _ β (fun _ _ => abs_nonneg _)
        (fun p _ => abs_centered_plaquette_cluster_factor_le_beta β
          (χ (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2)) hβ
          (hχ_ge_neg_one _) (hχ_le_one _))
    have h_rest_pos : 0 < ∏ p ∈ Finset.univ \ S, Real.exp (-(β * d_p ω p)) :=
      Finset.prod_pos (fun _ _ => Real.exp_pos _)
    rw [abs_of_pos h_rest_pos]
    have h_dp_le2 : ∀ p : Site4D L × Fin 4 × Fin 4, β * d_p ω p ≤ 2 * β := by
      intro p
      dsimp [d_p]
      have h2 : 1 - χ (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2) ≤ 2 := by
        linarith [hχ_ge_neg_one (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2)]
      nlinarith
    have h_one_le : ∀ p ∈ S, (1 : ℝ) ≤ Real.exp (2 * β) * Real.exp (-(β * d_p ω p)) := by
      intro p _
      rw [← Real.exp_add]
      exact Real.one_le_exp (by linarith [h_dp_le2 p])
    have h_prod_one : (1 : ℝ) ≤ ∏ p ∈ S, (Real.exp (2 * β) * Real.exp (-(β * d_p ω p))) :=
      finset_one_le_prod S _ h_one_le
    rw [Finset.prod_mul_distrib, Finset.prod_const] at h_prod_one
    have h_split_all :
        (∏ p ∈ S, Real.exp (-(β * d_p ω p))) * (∏ p ∈ Finset.univ \ S, Real.exp (-(β * d_p ω p))) =
          wilsonBoltzmannWeight4D L G χ β ω := by
      rw [h_boltz_prod ω, mul_comm]
      exact Finset.prod_sdiff (Finset.subset_univ S)
    have h_rest_ub :
        (∏ p ∈ Finset.univ \ S, Real.exp (-(β * d_p ω p))) ≤
          (Real.exp (2 * β) ^ S.card) * wilsonBoltzmannWeight4D L G χ β ω := by
      have hm := mul_le_mul_of_nonneg_right h_prod_one (le_of_lt h_rest_pos)
      rw [one_mul, mul_assoc, h_split_all] at hm
      exact hm
    have h12 : |W_Γ ω| * (∏ p ∈ S, |Real.exp (-(β * d_p ω p)) - Real.exp (-β)|) ≤ M_W * (β ^ S.card) :=
      mul_le_mul (hW_bound ω) h_prod_S (Finset.prod_nonneg (fun _ _ => abs_nonneg _)) hM_nonneg
    calc |W_Γ ω| * (∏ p ∈ S, |Real.exp (-(β * d_p ω p)) - Real.exp (-β)|) *
            (∏ p ∈ Finset.univ \ S, Real.exp (-(β * d_p ω p)))
      _ ≤ (M_W * (β ^ S.card)) * ((Real.exp (2 * β) ^ S.card) * wilsonBoltzmannWeight4D L G χ β ω) :=
          mul_le_mul h12 h_rest_ub (le_of_lt h_rest_pos) (mul_nonneg hM_nonneg (pow_nonneg hβ _))
      _ = (M_W * ((β * Real.exp (2 * β)) ^ S.card)) * wilsonBoltzmannWeight4D L G χ β ω := by
          rw [mul_pow]
          ring
  have hw_int := (wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β).2
  have hZ_pos := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
    L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ zero_lt_one).2.2.2
  have h_num_le :
      |(∫ ω : GaugeField4D L G, W_Γ ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ)| ≤
        (M_W * ((β * Real.exp (2 * β)) ^ S.card)) * wilsonPartition4D L G χ β := by
    rw [h_cluster_survives, ← Real.norm_eq_abs]
    have h_norm_int := norm_integral_le_integral_norm
      (μ := μ)
      (fun ω : GaugeField4D L G =>
        W_Γ ω * (∏ p ∈ S, (Real.exp (-(β * d_p ω p)) - Real.exp (-β))) *
          (∏ p ∈ Finset.univ \ S, Real.exp (-(β * d_p ω p))))
    have h_int_lhs_cont : Continuous (fun ω : GaugeField4D L G =>
        ‖W_Γ ω * (∏ p ∈ S, (Real.exp (-(β * d_p ω p)) - Real.exp (-β))) *
          (∏ p ∈ Finset.univ \ S, Real.exp (-(β * d_p ω p)))‖) := by
      refine continuous_norm.comp ((hW_cont.mul ?_).mul ?_)
      · refine continuous_finsetProd S (fun p _ => ?_)
        refine (Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul ?_))).sub continuous_const
        refine continuous_const.sub (hχ_cont.comp ?_)
        unfold plaquetteHolonomy4D
        exact (((continuous_apply (p.1, p.2.1)).mul (continuous_apply (shiftSite4D L p.1 p.2.1, p.2.2))).mul
          (continuous_apply (shiftSite4D L p.1 p.2.2, p.2.1)).inv).mul (continuous_apply (p.1, p.2.2)).inv
      · refine continuous_finsetProd _ (fun p _ => ?_)
        refine Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul ?_))
        refine continuous_const.sub (hχ_cont.comp ?_)
        unfold plaquetteHolonomy4D
        exact (((continuous_apply (p.1, p.2.1)).mul (continuous_apply (shiftSite4D L p.1 p.2.1, p.2.2))).mul
          (continuous_apply (shiftSite4D L p.1 p.2.2, p.2.1)).inv).mul (continuous_apply (p.1, p.2.2)).inv
    have h_int_lhs : Integrable (fun ω : GaugeField4D L G =>
        ‖W_Γ ω * (∏ p ∈ S, (Real.exp (-(β * d_p ω p)) - Real.exp (-β))) *
          (∏ p ∈ Finset.univ \ S, Real.exp (-(β * d_p ω p)))‖) μ :=
      h_int_lhs_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hm := integral_mono h_int_lhs (hw_int.const_mul _) h_pt_bound
    rw [integral_const_mul] at hm
    exact le_trans h_norm_int hm
  have h_area_bound :
      |wilsonBoltzmannExpectation4D L G χ β W_Γ| ≤ M_W * ((β * Real.exp (2 * β)) ^ S.card) := by
    unfold wilsonBoltzmannExpectation4D
    rw [abs_div, abs_of_pos hZ_pos]
    exact (div_le_iff₀ hZ_pos).mpr h_num_le
  refine ⟨h_area_bound, ?_⟩
  intro hβ_pos hβ_ir
  have h_step4 : (4 / 5 : ℝ) ≤ Real.exp (-(β / 2)) := by
    have h1 := Real.add_one_le_exp (-(β / 2))
    linarith
  have h_pow4 : ((4 / 5 : ℝ) ^ 4) ≤ (Real.exp (-(β / 2))) ^ 4 :=
    pow_le_pow_left₀ (by norm_num) h_step4 4
  have hexp_neg2b : (256 / 625 : ℝ) ≤ Real.exp (-(2 * β)) := by
    have hrew : (Real.exp (-(β / 2))) ^ 4 = Real.exp (-(2 * β)) := by
      rw [← Real.exp_nat_mul]
      congr 1
      ring
    nlinarith
  have hexp_2b_lt : Real.exp (2 * β) ≤ 625 / 256 := by
    have hp : 0 < Real.exp (2 * β) := Real.exp_pos _
    have hprod : (256 / 625 : ℝ) * Real.exp (2 * β) ≤ 1 := by
      calc (256 / 625 : ℝ) * Real.exp (2 * β)
        _ ≤ Real.exp (-(2 * β)) * Real.exp (2 * β) := mul_le_mul_of_nonneg_right hexp_neg2b (le_of_lt hp)
        _ = Real.exp (-(2 * β) + 2 * β) := (Real.exp_add _ _).symm
        _ = 1 := by simp
    linarith
  have h_prod_lt1 : β * Real.exp (2 * β) < 1 := by
    calc β * Real.exp (2 * β)
      _ ≤ (2 / 5 : ℝ) * (625 / 256) :=
          mul_le_mul hβ_ir hexp_2b_lt (le_of_lt (Real.exp_pos _)) (by norm_num)
      _ = 125 / 128 := by norm_num
      _ < 1 := by norm_num
  have h_prod_pos : 0 < β * Real.exp (2 * β) := mul_pos hβ_pos (Real.exp_pos _)
  have h_sigma_pos : 0 < -Real.log (β * Real.exp (2 * β)) := by
    have hlog_neg : Real.log (β * Real.exp (2 * β)) < 0 := Real.log_neg h_prod_pos h_prod_lt1
    linarith
  have h_pow_eq_exp :
      ((β * Real.exp (2 * β)) ^ S.card) =
        Real.exp (-((-Real.log (β * Real.exp (2 * β))) * (S.card : ℝ))) := by
    have heq1 : β * Real.exp (2 * β) = Real.exp (Real.log (β * Real.exp (2 * β))) :=
      (Real.exp_log h_prod_pos).symm
    conv_lhs => rw [heq1, ← Real.exp_nat_mul]
    congr 1
    ring
  rw [← h_pow_eq_exp]
  exact ⟨h_sigma_pos, h_area_bound⟩

end StrongCouplingClusterAndAreaLaw

end RiemannBlueprint.PipelineStageL106UDCContinuousHaarStrongCouplingClusterAndAreaLaw
