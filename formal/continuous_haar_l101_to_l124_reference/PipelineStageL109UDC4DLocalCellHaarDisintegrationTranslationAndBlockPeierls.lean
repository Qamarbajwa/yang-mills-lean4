import RiemannBlueprint.PipelineStageL108UDCOsterwalderSchraderHilbertQuotientAndTransferGap

/-!
Pipeline Stage L109 — Hop 102 (Contract C112): 4D Periodic Torus Translation Invariance,
Exact `L^4 / L^4 = 1` Local $2^4$-Block Defect Identity (`<S_B>_{L, beta} = 16 |B| <d_bar_L>_{L, beta}`),
Unconditional L-Uniform Local-Block Peierls Tail & Balaban Indicator Positivity on `wilsonHaar4D L G`,
and Exact 4D Spatial DLR Markov Disintegration (`e^{-beta S_rest(omega_ext)}` Cancellation).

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

namespace RiemannBlueprint.PipelineStageL109UDC4DLocalCellHaarDisintegrationTranslationAndBlockPeierls

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL103UDCProductHaarFactorizationAndUniformFreeEnergy
open RiemannBlueprint.PipelineStageL104UDCUniformInfiniteVolumeHaarConcentrationAndContinuumUV
open RiemannBlueprint.PipelineStageL107UDCContinuousHaarReflectionPositivityOS2

section TorusTranslationAndLocalBlockPeierls

/-- Modular cyclic addition on `Fin L` (`(i + a) mod L`) matching `shiftSite4D`. -/
def addFinMod (L : ℕ) [NeZero L] (i a : Fin L) : Fin L :=
  ⟨(i.val + a.val) % L, Nat.mod_lt _ (NeZero.pos L)⟩

/-- Modular cyclic negation on `Fin L` (`(L - a) mod L`). -/
def negFinMod (L : ℕ) [NeZero L] (a : Fin L) : Fin L :=
  ⟨(L - a.val) % L, Nat.mod_lt _ (NeZero.pos L)⟩

theorem addFinMod_neg_right (L : ℕ) [NeZero L] (i a : Fin L) :
    addFinMod L (addFinMod L i a) (negFinMod L a) = i := by
  ext
  dsimp [addFinMod, negFinMod]
  have hi := i.isLt
  have ha := a.isLt
  rw [Nat.mod_add_mod, Nat.add_mod_mod]
  have h_eq : i.val + a.val + (L - a.val) = i.val + L := by omega
  rw [h_eq, Nat.add_mod_right, Nat.mod_eq_of_lt hi]

theorem addFinMod_neg_left (L : ℕ) [NeZero L] (i a : Fin L) :
    addFinMod L (addFinMod L i (negFinMod L a)) a = i := by
  ext
  dsimp [addFinMod, negFinMod]
  have hi := i.isLt
  have ha := a.isLt
  rw [Nat.mod_add_mod, Nat.add_assoc]
  by_cases ha0 : a.val = 0
  · simp [ha0, Nat.mod_eq_of_lt hi]
  · have hlt : L - a.val < L := by omega
    rw [Nat.mod_eq_of_lt hlt]
    have hsum : i.val + (L - a.val + a.val) = i.val + L := by omega
    rw [hsum, Nat.add_mod_right, Nat.mod_eq_of_lt hi]

theorem step_addFinMod_comm (L : ℕ) [NeZero L] (i a : Fin L) :
    (⟨((addFinMod L i a).val + 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩ : Fin L) =
      addFinMod L ⟨(i.val + 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩ a := by
  ext
  dsimp [addFinMod]
  rw [Nat.mod_add_mod, Nat.mod_add_mod]
  have h : i.val + a.val + 1 = i.val + 1 + a.val := by omega
  rw [h]

/-- 4D periodic torus site translation `x |-> x + a` on `Site4D L`. -/
def addSite4D (L : ℕ) [NeZero L] (a x : Site4D L) : Site4D L :=
  (addFinMod L x.1 a.1, addFinMod L x.2.1 a.2.1, addFinMod L x.2.2.1 a.2.2.1, addFinMod L x.2.2.2 a.2.2.2)

def negSite4D (L : ℕ) [NeZero L] (a : Site4D L) : Site4D L :=
  (negFinMod L a.1, negFinMod L a.2.1, negFinMod L a.2.2.1, negFinMod L a.2.2.2)

def addSite4DEquiv (L : ℕ) [NeZero L] (a : Site4D L) : Site4D L ≃ Site4D L where
  toFun := addSite4D L a
  invFun := addSite4D L (negSite4D L a)
  left_inv x := by
    rcases x with ⟨x0, x1, x2, x3⟩
    rcases a with ⟨a0, a1, a2, a3⟩
    dsimp [addSite4D, negSite4D]
    rw [addFinMod_neg_right, addFinMod_neg_right, addFinMod_neg_right, addFinMod_neg_right]
  right_inv x := by
    rcases x with ⟨x0, x1, x2, x3⟩
    rcases a with ⟨a0, a1, a2, a3⟩
    dsimp [addSite4D, negSite4D]
    rw [addFinMod_neg_left, addFinMod_neg_left, addFinMod_neg_left, addFinMod_neg_left]

theorem shiftSite4D_addSite4D_comm (L : ℕ) [NeZero L] (a x : Site4D L) (μ : Fin 4) :
    shiftSite4D L (addSite4D L a x) μ = addSite4D L a (shiftSite4D L x μ) := by
  fin_cases μ <;>
    simp [shiftSite4D, addSite4D, step_addFinMod_comm]

/-- 4D gauge-field translation `(tau_a omega)(x, mu) = omega(x + a, mu)`. -/
def wilsonTranslate4D (L : ℕ) [NeZero L] (G : Type*) (a : Site4D L)
    (ω : GaugeField4D L G) : GaugeField4D L G :=
  fun ℓ => ω (addSite4D L a ℓ.1, ℓ.2)

def translateLinkEquiv (L : ℕ) [NeZero L] (a : Site4D L) :
    (Site4D L × Fin 4) ≃ (Site4D L × Fin 4) :=
  (addSite4DEquiv L a).prodCongr (Equiv.refl (Fin 4))

theorem plaquetteHolonomy4D_translate (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (a : Site4D L) (ω : GaugeField4D L G) (x : Site4D L) (μ ν : Fin 4) :
    plaquetteHolonomy4D L (wilsonTranslate4D L G a ω) x μ ν =
      plaquetteHolonomy4D L ω (addSite4D L a x) μ ν := by
  dsimp [plaquetteHolonomy4D, wilsonTranslate4D]
  rw [shiftSite4D_addSite4D_comm L a x μ, shiftSite4D_addSite4D_comm L a x ν]

/-- 1. UNCONDITIONAL 4D TORUS TRANSLATION INVARIANCE OF `wilsonHaar4D` AND `wilsonBaseDefect4D`:
       Every 4D lattice shift `a : Site4D L` preserves `wilsonHaar4D L G` and `wilsonBaseDefect4D L chi`! -/
theorem measurePreserving_wilsonTranslate4D
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (a : Site4D L) :
    MeasurePreserving (wilsonTranslate4D L G a) (wilsonHaar4D L G) (wilsonHaar4D L G) := by
  have h_eq : wilsonTranslate4D L G a =
      (fun (ω : GaugeField4D L G) (ℓ : Site4D L × Fin 4) =>
        if (false : Bool) = true then (ω (translateLinkEquiv L a ℓ))⁻¹ else ω (translateLinkEquiv L a ℓ)) := by
    funext ω ℓ
    rfl
  rw [wilsonHaar4D_eq_pi_singleLink G L, h_eq]
  exact measurePreserving_pi_perm_inv G (translateLinkEquiv L a) (fun _ => false)

theorem wilsonBaseDefect4D_translate_invariant
    (L : ℕ) [NeZero L] {G : Type*} [Group G] (χ : G → ℝ)
    (a : Site4D L) (ω : GaugeField4D L G) :
    wilsonBaseDefect4D L χ (wilsonTranslate4D L G a ω) = wilsonBaseDefect4D L χ ω := by
  unfold wilsonBaseDefect4D
  have h_congr :
      (∑ x : Site4D L, ∑ μ : Fin 4, ∑ ν : Fin 4,
        (1 - χ (plaquetteHolonomy4D L (wilsonTranslate4D L G a ω) x μ ν))) =
      ∑ x : Site4D L, ∑ μ : Fin 4, ∑ ν : Fin 4,
        (1 - χ (plaquetteHolonomy4D L ω (addSite4DEquiv L a x) μ ν)) := by
    refine Finset.sum_congr rfl (fun x _ => Finset.sum_congr rfl (fun μ _ =>
      Finset.sum_congr rfl (fun ν _ => ?_)))
    rw [plaquetteHolonomy4D_translate]
    rfl
  rw [h_congr]
  exact Equiv.sum_comp (addSite4DEquiv L a)
    (fun y => ∑ μ : Fin 4, ∑ ν : Fin 4, (1 - χ (plaquetteHolonomy4D L ω y μ ν)))

/-- Local site plaquette defect `s_site(omega, x) = sum_{mu, nu} (1 - chi(U_{x, mu, nu})) >= 0`. -/
def wilsonSiteDefect4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (x : Site4D L) (ω : GaugeField4D L G) : ℝ :=
  ∑ μ : Fin 4, ∑ ν : Fin 4, (1 - χ (plaquetteHolonomy4D L ω x μ ν))

/-- Local finite-block plaquette defect `S_B(omega) = sum_{x in B} s_site(omega, x) >= 0`
    (for instance, a $2^4 = 16$-site Balaban cell `B : Finset (Site4D L)`). -/
def wilsonBlockDefect4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (B : Finset (Site4D L)) (ω : GaugeField4D L G) : ℝ :=
  ∑ x ∈ B, wilsonSiteDefect4D L χ x ω

theorem continuous_wilsonSiteDefect4D (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] (χ : G → ℝ) (hχ_cont : Continuous χ)
    (x : Site4D L) :
    Continuous (wilsonSiteDefect4D L (G := G) χ x) := by
  unfold wilsonSiteDefect4D
  exact continuous_finset_sum _ (fun μ _ => continuous_finset_sum _ (fun ν _ =>
    continuous_const.sub (hχ_cont.comp (continuous_plaquetteHolonomy4D G L x μ ν))))

theorem continuous_wilsonBlockDefect4D (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] (χ : G → ℝ) (hχ_cont : Continuous χ)
    (B : Finset (Site4D L)) :
    Continuous (wilsonBlockDefect4D L (G := G) χ B) := by
  unfold wilsonBlockDefect4D
  exact continuous_finset_sum _ (fun x _ => continuous_wilsonSiteDefect4D L G χ hχ_cont x)

theorem wilsonBlockDefect4D_nonneg (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (hχ_le_one : ∀ u : G, χ u ≤ 1)
    (B : Finset (Site4D L)) (ω : GaugeField4D L G) :
    0 ≤ wilsonBlockDefect4D L χ B ω := by
  unfold wilsonBlockDefect4D wilsonSiteDefect4D
  exact Finset.sum_nonneg (fun x _ => Finset.sum_nonneg (fun μ _ =>
    Finset.sum_nonneg (fun ν _ => sub_nonneg.mpr (hχ_le_one _))))

/-- 2. EXACT `L^4 / L^4 = 1` LOCAL-SITE & LOCAL-$2^4$-BLOCK EXPECTATION IDENTITY:
       By 4D torus translation symmetry on `wilsonHaar4D L G`:
       (a) Every individual site `x : Site4D L` has `<s_site(x)>_{L, beta} = 16 * <d_bar_L>_{L, beta}`!
       (b) Every finite block `B : Finset (Site4D L)` (such as a $2^4 = 16$-site Balaban cell) has
           `<S_B>_{L, beta} = (16 * B.card) * <d_bar_L>_{L, beta}`, completely independent of `L`! -/
theorem wilsonLocalBlockDefect4D_expectation_eq
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (β : ℝ) (x₀ : Site4D L) (B : Finset (Site4D L)) :
    wilsonBoltzmannExpectation4D L G χ β (wilsonSiteDefect4D L χ x₀) =
      16 * wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) ∧
    wilsonBoltzmannExpectation4D L G χ β (wilsonBlockDefect4D L χ B) =
      (16 * (B.card : ℝ)) * wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) := by
  let μ := wilsonHaar4D L G
  let zeroSite : Site4D L := (⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩)
  have hw_cont := (wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β).1
  -- Translation identity: `<s_site(y)>_{L, beta} = <s_site(zeroSite)>_{L, beta}` for every `y : Site4D L`!
  have h_site_eq_zero : ∀ y : Site4D L,
      wilsonBoltzmannExpectation4D L G χ β (wilsonSiteDefect4D L χ y) =
        wilsonBoltzmannExpectation4D L G χ β (wilsonSiteDefect4D L χ zeroSite) := by
    intro y
    unfold wilsonBoltzmannExpectation4D
    congr 1
    let h_mp := measurePreserving_wilsonTranslate4D L G y
    let h_meq : GaugeField4D L G ≃ᵐ GaugeField4D L G :=
      { toEquiv :=
          { toFun := wilsonTranslate4D L G y
            invFun := wilsonTranslate4D L G (negSite4D L y)
            left_inv := fun ω => by
              funext ⟨z, d⟩
              dsimp [wilsonTranslate4D]
              have hz := (addSite4DEquiv L y).right_inv z
              dsimp [addSite4DEquiv] at hz
              rw [hz]
            right_inv := fun ω => by
              funext ⟨z, d⟩
              dsimp [wilsonTranslate4D]
              have hz := (addSite4DEquiv L y).left_inv z
              dsimp [addSite4DEquiv] at hz
              rw [hz] }
        measurable_toFun := h_mp.measurable
        measurable_invFun := (measurePreserving_wilsonTranslate4D L G (negSite4D L y)).measurable }
    have h_mp_eq : MeasurePreserving h_meq μ μ := h_mp
    let g_zero (ω : GaugeField4D L G) : ℝ :=
      wilsonSiteDefect4D L χ zeroSite ω * wilsonBoltzmannWeight4D L G χ β ω
    rw [← h_mp_eq.integral_comp' g_zero]
    refine integral_congr_ae (Filter.Eventually.of_forall (fun ω => ?_))
    dsimp [g_zero, h_meq]
    have h_add0 : addSite4D L y zeroSite = y := by
      rcases y with ⟨y0, y1, y2, y3⟩
      ext <;> simp [addSite4D, zeroSite, addFinMod, Nat.mod_eq_of_lt y0.isLt,
        Nat.mod_eq_of_lt y1.isLt, Nat.mod_eq_of_lt y2.isLt, Nat.mod_eq_of_lt y3.isLt]
    have h_site_tr : wilsonSiteDefect4D L χ zeroSite (wilsonTranslate4D L G y ω) =
        wilsonSiteDefect4D L χ y ω := by
      unfold wilsonSiteDefect4D
      refine Finset.sum_congr rfl (fun d1 _ => Finset.sum_congr rfl (fun d2 _ => ?_))
      rw [plaquetteHolonomy4D_translate, h_add0]
    have h_w_tr : wilsonBoltzmannWeight4D L G χ β (wilsonTranslate4D L G y ω) =
        wilsonBoltzmannWeight4D L G χ β ω := by
      unfold wilsonBoltzmannWeight4D wilsonAction4D
      rw [wilsonBaseDefect4D_translate_invariant L χ y ω]
    rw [h_site_tr, h_w_tr]
  -- Sum expectations over ANY Finset `S : Finset (Site4D L)`!
  have h_finset_sum : ∀ S : Finset (Site4D L),
      wilsonBoltzmannExpectation4D L G χ β (wilsonBlockDefect4D L χ S) =
        (S.card : ℝ) * wilsonBoltzmannExpectation4D L G χ β (wilsonSiteDefect4D L χ zeroSite) := by
    intro S
    unfold wilsonBoltzmannExpectation4D
    have h_fn :
        (fun ω : GaugeField4D L G => wilsonBlockDefect4D L χ S ω * wilsonBoltzmannWeight4D L G χ β ω) =
          (fun ω : GaugeField4D L G => ∑ y ∈ S, wilsonSiteDefect4D L χ y ω * wilsonBoltzmannWeight4D L G χ β ω) := by
      funext ω
      unfold wilsonBlockDefect4D
      rw [Finset.sum_mul]
    have h_int_each : ∀ y ∈ S,
        Integrable (fun ω : GaugeField4D L G => wilsonSiteDefect4D L χ y ω * wilsonBoltzmannWeight4D L G χ β ω) μ := by
      intro y _
      exact ((continuous_wilsonSiteDefect4D L G χ hχ_cont y).mul hw_cont).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    rw [h_fn, integral_finset_sum S h_int_each, Finset.sum_div]
    have h_each : ∀ y ∈ S,
        (∫ ω, wilsonSiteDefect4D L χ y ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ) / wilsonPartition4D L G χ β =
          wilsonBoltzmannExpectation4D L G χ β (wilsonSiteDefect4D L χ zeroSite) := by
      intro y _
      exact h_site_eq_zero y
    rw [Finset.sum_congr rfl h_each, Finset.sum_const, nsmul_eq_mul]
    rfl
  -- Apply `h_finset_sum` to `Finset.univ` (`card = L^4`, `wilsonBlockDefect4D = wilsonBaseDefect4D`)!
  have h_univ := h_finset_sum Finset.univ
  have h_card_univ : (Finset.univ : Finset (Site4D L)).card = L ^ 4 := by
    simp [Site4D]
    ring
  have h_blk_univ : wilsonBlockDefect4D L (G := G) χ Finset.univ = wilsonBaseDefect4D L χ := by
    funext ω
    rfl
  rw [h_card_univ, h_blk_univ] at h_univ
  have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast (NeZero.pos L)
  have hL4_pos : (0 : ℝ) < ((L : ℝ) ^ 4) := by positivity
  have h16_pos : (0 : ℝ) < 16 * ((L : ℝ) ^ 4) := by positivity
  have h_dbar_scale :
      wilsonBoltzmannExpectation4D L G χ β (wilsonBaseDefect4D L χ) =
        (16 * ((L : ℝ) ^ 4)) * wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) := by
    unfold wilsonBoltzmannExpectation4D wilsonAvgPlaquetteDefect4D
    have h_fn :
        (fun ω : GaugeField4D L G => (wilsonBaseDefect4D L χ ω / (16 * ((L : ℝ) ^ 4))) *
          wilsonBoltzmannWeight4D L G χ β ω) =
        (fun ω : GaugeField4D L G => (16 * ((L : ℝ) ^ 4))⁻¹ *
          (wilsonBaseDefect4D L χ ω * wilsonBoltzmannWeight4D L G χ β ω)) := by
      funext ω
      ring
    rw [h_fn, integral_const_mul]
    field_simp [ne_of_gt h16_pos]
  push_cast at h_univ
  have h_zero_eq :
      wilsonBoltzmannExpectation4D L G χ β (wilsonSiteDefect4D L χ zeroSite) =
        16 * wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) := by
    have h1 : ((L : ℝ) ^ 4) * wilsonBoltzmannExpectation4D L G χ β (wilsonSiteDefect4D L χ zeroSite) =
        ((L : ℝ) ^ 4) * (16 * wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ)) := by
      linarith [h_univ, h_dbar_scale]
    exact mul_left_cancel₀ (ne_of_gt hL4_pos) h1
  refine ⟨?_, ?_⟩
  · rw [h_site_eq_zero x₀, h_zero_eq]
  · rw [h_finset_sum B, h_zero_eq]
    ring

/-- Continuous 4D Wilson Boltzmann probability of a LOCAL-BLOCK large-field event `{eps_loc <= S_B(omega)}`. -/
noncomputable def wilsonLocalBlockLargeFieldProb4D
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (β : ℝ) (B : Finset (Site4D L)) (ε_loc : ℝ) : ℝ :=
  (∫ ω in {ω : GaugeField4D L G | ε_loc ≤ wilsonBlockDefect4D L χ B ω},
      wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G)) /
    wilsonPartition4D L G χ β

/-- 3. UNCONDITIONAL L-UNIFORM LOCAL-$2^4$-BLOCK PEIERLS MARKOV BOUND & UV EXTINCTION:
       (a) For every `L >= 1`, `beta >= 0`, `eps_loc > 0`, and finite block `B : Finset (Site4D L)`:
           `0 <= P_{L, beta}(eps_loc <= S_B) <= 1` AND
           `P_{L, beta}(eps_loc <= S_B) <= ((16 * B.card) / eps_loc) * <d_bar_L>_{L, beta}`!
       (b) For every block size cap `M_blk : N` (e.g., `M_blk = 16` for $2^4$ Balaban cells),
           every `eps_loc > 0`, and every target Peierls tolerance `eta_target > 0`, there exists a
           SINGLE L-INDEPENDENT threshold `beta_UV_star >= 0` such that SIMULTANEOUSLY FOR ALL
           `beta >= beta_UV_star`, ALL `L >= 1` (`L -> infty`), AND ALL blocks `B` with `B.card <= M_blk`:
             `P_{L, beta}(eps_loc <= S_B) < eta_target`! -/
theorem wilsonLocalBlockLargeFieldProb4D_markov_and_uniform_tendsto_zero
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_ge_neg_one : ∀ u : G, -1 ≤ χ u)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (M_blk : ℕ) (ε_loc η_target : ℝ) (hε : 0 < ε_loc) (hη : 0 < η_target) :
    (∀ (L : ℕ) [NeZero L] (β : ℝ), 0 ≤ β → ∀ (B : Finset (Site4D L)),
      0 ≤ wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ∧
      wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ≤ 1 ∧
      wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ≤
        ((16 * (B.card : ℝ)) / ε_loc) *
          wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ)) ∧
    (∃ β_UV_star : ℝ, 0 ≤ β_UV_star ∧ ∀ (β : ℝ), β_UV_star ≤ β →
      ∀ (L : ℕ) [NeZero L] (B : Finset (Site4D L)), B.card ≤ M_blk →
        wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc < η_target) := by
  have h_markov_all :
      ∀ (L : ℕ) [NeZero L] (β : ℝ), 0 ≤ β → ∀ (B : Finset (Site4D L)),
        0 ≤ wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ∧
        wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ≤ 1 ∧
        wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ≤
          ((16 * (B.card : ℝ)) / ε_loc) *
            wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) := by
    intro L _ β hβ B
    let μ := wilsonHaar4D L G
    let E_B : Set (GaugeField4D L G) := {ω | ε_loc ≤ wilsonBlockDefect4D L χ B ω}
    have hB_cont := continuous_wilsonBlockDefect4D L G χ hχ_cont B
    have hE_closed : IsClosed E_B := isClosed_Ici.preimage hB_cont
    have hw_pair := wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β
    have hZ_pos := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
      L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ zero_lt_one).2.2.2
    have h_num_nonneg : 0 ≤ ∫ ω in E_B, wilsonBoltzmannWeight4D L G χ β ω ∂μ :=
      setIntegral_nonneg hE_closed.measurableSet (fun _ _ => le_of_lt (Real.exp_pos _))
    have h_prob_nonneg : 0 ≤ wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc :=
      div_nonneg h_num_nonneg (le_of_lt hZ_pos)
    have h_num_le_Z :
        (∫ ω in E_B, wilsonBoltzmannWeight4D L G χ β ω ∂μ) ≤ wilsonPartition4D L G χ β := by
      have hm := setIntegral_le_integral (s := E_B) hw_pair.2
        (Filter.Eventually.of_forall (fun _ => le_of_lt (Real.exp_pos _)))
      exact hm
    have h_prob_le_one : wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ≤ 1 := by
      unfold wilsonLocalBlockLargeFieldProb4D
      exact (div_le_one hZ_pos).mpr h_num_le_Z
    -- Markov inequality on `E_B`: `ε_loc * w(ω) <= S_B(ω) * w(ω)` on `E_B`, and `0 <= S_B(ω) * w(ω)` globally!
    have hBw_int : Integrable (fun ω => wilsonBlockDefect4D L χ B ω * wilsonBoltzmannWeight4D L G χ β ω) μ :=
      (hB_cont.mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have h_on_EB : ∀ ω ∈ E_B,
        ε_loc * wilsonBoltzmannWeight4D L G χ β ω ≤
          wilsonBlockDefect4D L χ B ω * wilsonBoltzmannWeight4D L G χ β ω :=
      fun ω hω => mul_le_mul_of_nonneg_right hω (le_of_lt (Real.exp_pos _))
    have h_set_le := setIntegral_mono_on (hw_pair.2.const_mul ε_loc).integrableOn hBw_int.integrableOn
      hE_closed.measurableSet h_on_EB
    rw [integral_const_mul] at h_set_le
    have h_set_le_full :
        (∫ ω in E_B, wilsonBlockDefect4D L χ B ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ) ≤
          ∫ ω, wilsonBlockDefect4D L χ B ω * wilsonBoltzmannWeight4D L G χ β ω ∂μ :=
      setIntegral_le_integral hBw_int (Filter.Eventually.of_forall (fun ω =>
        mul_nonneg (wilsonBlockDefect4D_nonneg L χ hχ_le_one B ω) (le_of_lt (Real.exp_pos _))))
    have h_comb := le_trans h_set_le h_set_le_full
    have h_div_Z := div_le_div_of_nonneg_right h_comb (le_of_lt hZ_pos)
    rw [mul_div_assoc] at h_div_Z
    change ε_loc * wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ≤
      wilsonBoltzmannExpectation4D L G χ β (wilsonBlockDefect4D L χ B) at h_div_Z
    have h_prob_le_exp :
        wilsonLocalBlockLargeFieldProb4D L G χ β B ε_loc ≤
          wilsonBoltzmannExpectation4D L G χ β (wilsonBlockDefect4D L χ B) / ε_loc := by
      exact (le_div_iff₀' hε).mpr h_div_Z
    let zeroSite : Site4D L := (⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩)
    have h_blk_eq := (wilsonLocalBlockDefect4D_expectation_eq L G χ hχ_cont hχ_one hχ_le_one hχ_conj β zeroSite B).2
    rw [h_blk_eq] at h_prob_le_exp
    have h_alg :
        ((16 * (B.card : ℝ)) * wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ)) / ε_loc =
          ((16 * (B.card : ℝ)) / ε_loc) *
            wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) := by
      ring
    exact ⟨h_prob_nonneg, h_prob_le_one, le_trans h_prob_le_exp (le_of_eq h_alg)⟩
  -- Part (b): Choose `δ_target := (ε_loc * η_target) / (16 * (M_blk + 1))` > 0 and apply `L104`!
  let denom : ℝ := 16 * ((M_blk : ℝ) + 1)
  have hdenom_pos : 0 < denom := by dsimp [denom]; positivity
  let δ_target : ℝ := (ε_loc * η_target) / denom
  have hδ_pos : 0 < δ_target := div_pos (mul_pos hε hη) hdenom_pos
  obtain ⟨β_UV_star, hβ_nonneg, h_tend⟩ :=
    wilsonAvgDefectExpectation4D_uniform_tendsto_zero
      G χ hχ_cont hχ_one hχ_ge_neg_one hχ_le_one hχ_conj δ_target hδ_pos
  refine ⟨h_markov_all, β_UV_star, hβ_nonneg, ?_⟩
  intro β hβ L _ B hB_card
  have hβ0 : 0 ≤ β := le_trans hβ_nonneg hβ
  have hm := (h_markov_all L β hβ0 B).2.2
  have hd_pair := h_tend β hβ L
  have hB_cast : (B.card : ℝ) ≤ (M_blk : ℝ) := by exact_mod_cast hB_card
  have h_coeff_le : (16 * (B.card : ℝ)) / ε_loc ≤ denom / ε_loc := by
    apply div_le_div_of_nonneg_right _ (le_of_lt hε)
    dsimp [denom]
    linarith
  have h1 :
      ((16 * (B.card : ℝ)) / ε_loc) *
          wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) ≤
        (denom / ε_loc) *
          wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) :=
    mul_le_mul_of_nonneg_right h_coeff_le hd_pair.1
  have h2 :
      (denom / ε_loc) *
          wilsonBoltzmannExpectation4D L G χ β (wilsonAvgPlaquetteDefect4D G L χ) <
        (denom / ε_loc) * δ_target :=
    mul_lt_mul_of_pos_left hd_pair.2 (div_pos hdenom_pos hε)
  have h_cancel : (denom / ε_loc) * δ_target = η_target := by
    dsimp [δ_target]
    field_simp [ne_of_gt hε, ne_of_gt hdenom_pos]
  linarith

/-- 4. EXACT 4D SPATIAL DLR MARKOV DISINTEGRATION ON `wilsonHaar4D L G`:
       For ANY local link predicate `P_loc : Site4D L × Fin 4 → Prop` (with `[DecidablePred P_loc]`)
       and any decomposition `wilsonBaseDefect4D L χ ω = S_touch ω + S_rest ω` where `S_rest`
       depends ONLY on exterior links (`¬ P_loc ℓ`), disintegrating `wilsonHaar4D L G` via
       `MeasurableEquiv.piEquivPiSubtypeProd` cancels `exp(-beta * S_rest(omega_ext)) > 0`
       identically on every exterior boundary configuration `omega_ext`! -/
theorem wilsonLocalCell_conditional_spatial_markov_cancel
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (P_loc : Site4D L × Fin 4 → Prop) [DecidablePred P_loc]
    (χ : G → ℝ) (S_touch S_rest : GaugeField4D L G → ℝ)
    (h_split : ∀ ω : GaugeField4D L G, wilsonBaseDefect4D L χ ω = S_touch ω + S_rest ω)
    (h_rest_ext : ∀ ω₁ ω₂ : GaugeField4D L G,
      (∀ ℓ : Site4D L × Fin 4, ¬ P_loc ℓ → ω₁ ℓ = ω₂ ℓ) → S_rest ω₁ = S_rest ω₂)
    (β : ℝ) (F : GaugeField4D L G → ℝ)
    (hF_cont : Continuous F) (hSt_cont : Continuous S_touch)
    (ω_ext : {ℓ : Site4D L × Fin 4 // ¬ P_loc ℓ} → G)
    (ω_loc_ref : {ℓ : Site4D L × Fin 4 // P_loc ℓ} → G) :
    let e_dlr := MeasurableEquiv.piEquivPiSubtypeProd (fun _ : Site4D L × Fin 4 => G) P_loc
    let μ_loc := Measure.pi (fun _ : {ℓ : Site4D L × Fin 4 // P_loc ℓ} => haarSingleLink G)
    let μ_ext := Measure.pi (fun _ : {ℓ : Site4D L × Fin 4 // ¬ P_loc ℓ} => haarSingleLink G)
    let mkCfg := fun (u : {ℓ : Site4D L × Fin 4 // P_loc ℓ} → G) => e_dlr.symm (u, ω_ext)
    MeasurePreserving e_dlr (wilsonHaar4D L G) (μ_loc.prod μ_ext) ∧
    ((∫ u, F (mkCfg u) * wilsonBoltzmannWeight4D L G χ β (mkCfg u) ∂μ_loc) /
      (∫ u, wilsonBoltzmannWeight4D L G χ β (mkCfg u) ∂μ_loc) =
     (∫ u, F (mkCfg u) * Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc) /
      (∫ u, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc)) := by
  intro e_dlr μ_loc μ_ext mkCfg
  have h_mp : MeasurePreserving e_dlr (wilsonHaar4D L G) (μ_loc.prod μ_ext) := by
    rw [wilsonHaar4D_eq_pi_singleLink G L]
    exact measurePreserving_piEquivPiSubtypeProd (fun _ : Site4D L × Fin 4 => haarSingleLink G) P_loc
  refine ⟨h_mp, ?_⟩
  let W_ext : ℝ := Real.exp (-(β * S_rest (mkCfg ω_loc_ref)))
  have hW_ne : W_ext ≠ 0 := ne_of_gt (Real.exp_pos _)
  have h_rest_const : ∀ u : {ℓ : Site4D L × Fin 4 // P_loc ℓ} → G,
      S_rest (mkCfg u) = S_rest (mkCfg ω_loc_ref) := by
    intro u
    apply h_rest_ext
    intro ℓ hnot
    dsimp [mkCfg, e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
    simp [Equiv.piEquivPiSubtypeProd, hnot]
  have h_w_fact : ∀ u : {ℓ : Site4D L × Fin 4 // P_loc ℓ} → G,
      wilsonBoltzmannWeight4D L G χ β (mkCfg u) =
        Real.exp (-(β * S_touch (mkCfg u))) * W_ext := by
    intro u
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    rw [h_split (mkCfg u), h_rest_const u]
    dsimp [W_ext]
    rw [← Real.exp_add]
    congr 1
    ring
  have h_num_fn :
      (fun u => F (mkCfg u) * wilsonBoltzmannWeight4D L G χ β (mkCfg u)) =
        (fun u => (F (mkCfg u) * Real.exp (-(β * S_touch (mkCfg u)))) * W_ext) := by
    funext u
    rw [h_w_fact u]
    ring
  have h_den_fn :
      (fun u => wilsonBoltzmannWeight4D L G χ β (mkCfg u)) =
        (fun u => Real.exp (-(β * S_touch (mkCfg u))) * W_ext) := by
    funext u
    exact h_w_fact u
  rw [h_num_fn, h_den_fn, integral_mul_const, integral_mul_const]
  exact mul_div_mul_right _ _ hW_ne

end TorusTranslationAndLocalBlockPeierls

end RiemannBlueprint.PipelineStageL109UDC4DLocalCellHaarDisintegrationTranslationAndBlockPeierls
