import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Group.Measure
import RiemannBlueprint.PipelineStageL106UDCContinuousHaarStrongCouplingClusterAndAreaLaw

/-!
Pipeline Stage L107 — Hop 100 (Rung 4A / Contract C110): Bi-Invariance & Inversion Invariance
of Compact `haarSingleLink G`, Even-Torus Site Time Reflection `wilsonTimeReflect4D`, Exact
Action Reflection Symmetry, and Unconditional Continuous-Haar Reflection Positivity (`OS2`:
`0 <= <(Theta F) * F>_{2L, beta}`) on `wilsonHaar4D (2 * L) G` for ALL `L >= 1` and `beta >= 0`.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.style.haveILetI false
set_option linter.style.multiGoal false

namespace RiemannBlueprint.PipelineStageL107UDCContinuousHaarReflectionPositivityOS2

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL103UDCProductHaarFactorizationAndUniformFreeEnergy
open RiemannBlueprint.PipelineStageL106UDCContinuousHaarStrongCouplingClusterAndAreaLaw

section CompactHaarBiAndInvInvariance

variable (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]

instance haarSingleLink_regular : Regular (haarSingleLink G) := by
  unfold haarSingleLink
  infer_instance

instance haarSingleLink_isFiniteMeasureOnCompacts : IsFiniteMeasureOnCompacts (haarSingleLink G) := by
  unfold haarSingleLink
  infer_instance

/-- Every normalized Haar probability measure on a compact Hausdorff topological group is
    automatically RIGHT-invariant (`IsMulRightInvariant`) by `haarMeasure` uniqueness! -/
instance haarSingleLink_isMulRightInvariant : IsMulRightInvariant (haarSingleLink G) := by
  constructor
  intro h
  let μ := haarSingleLink G
  let ν := Measure.map (· * h) μ
  haveI : IsMulLeftInvariant ν := by
    constructor
    intro g
    dsimp [ν]
    rw [Measure.map_map (measurable_const_mul g) (measurable_mul_const h)]
    have h_assoc : ((g * ·) ∘ (· * h)) = ((· * h) ∘ (g * ·)) := by
      funext x
      simp [Function.comp, mul_assoc]
    rw [h_assoc, ← Measure.map_map (measurable_mul_const h) (measurable_const_mul g),
        map_mul_left_eq_self μ g]
  haveI : Regular ν := Regular.map (Homeomorph.mulRight h)
  haveI : IsFiniteMeasureOnCompacts ν := IsFiniteMeasureOnCompacts.map μ (Homeomorph.mulRight h)
  change ν = haarSingleLink G
  symm
  conv_lhs => unfold haarSingleLink
  rw [haarMeasure_eq_iff]
  rw [PositiveCompacts.coe_top, Measure.map_apply (measurable_mul_const h) MeasurableSet.univ,
      Set.preimage_univ, measure_univ]

/-- Every normalized Haar probability measure on a compact Hausdorff topological group is
    automatically INVERSION-invariant (`IsInvInvariant`: `mu.inv = mu`)! -/
instance haarSingleLink_isInvInvariant : IsInvInvariant (haarSingleLink G) := by
  constructor
  haveI : Regular (haarSingleLink G).inv := by
    rw [Measure.inv_def]
    exact Regular.map (Homeomorph.inv G)
  haveI : IsFiniteMeasureOnCompacts (haarSingleLink G).inv := by
    rw [Measure.inv_def]
    exact IsFiniteMeasureOnCompacts.map (haarSingleLink G) (Homeomorph.inv G)
  symm
  conv_lhs => unfold haarSingleLink
  rw [haarMeasure_eq_iff]
  rw [PositiveCompacts.coe_top, Measure.inv_def, Measure.map_apply measurable_inv MeasurableSet.univ,
      Set.preimage_univ, measure_univ]

theorem haarSingleLink_preimage_inv (s : Set G) (hs : MeasurableSet s) :
    haarSingleLink G (Inv.inv ⁻¹' s) = haarSingleLink G s := by
  rw [← Measure.map_apply measurable_inv hs, ← Measure.inv_def, Measure.inv_eq_self]

end CompactHaarBiAndInvInvariance

section EvenTorusTimeReflectionAndOS2

theorem continuous_plaquetteHolonomy4D (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (N : ℕ) [NeZero N] (x : Site4D N) (μ ν : Fin 4) :
    Continuous (fun ω : GaugeField4D N G => plaquetteHolonomy4D N ω x μ ν) := by
  unfold plaquetteHolonomy4D
  exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D N x μ, ν))).mul
    (continuous_apply (shiftSite4D N x ν, μ)).inv).mul (continuous_apply (x, ν)).inv

theorem shiftSite4D_time_of_ne_zero (N : ℕ) [NeZero N] (x : Site4D N) (μ : Fin 4) (hμ : μ ≠ 0) :
    (shiftSite4D N x μ).1 = x.1 := by
  fin_cases μ
  · exact absurd rfl hμ
  · rfl
  · rfl
  · rfl

instance instNeZeroTwoMul (L : ℕ) [NeZero L] : NeZero (2 * L) :=
  ⟨by have := NeZero.pos L; omega⟩

/-- Even-torus site time reflection `t |-> (2*L - t) mod 2*L`, fixing `t = 0` and `t = L`. -/
def reflectTimeFin2L (L : ℕ) [NeZero L] (t : Fin (2 * L)) : Fin (2 * L) :=
  ⟨(2 * L - t.val) % (2 * L), Nat.mod_lt _ (Nat.mul_pos (by decide) (NeZero.pos L))⟩

theorem reflectTimeFin2L_involutive (L : ℕ) [NeZero L] (t : Fin (2 * L)) :
    reflectTimeFin2L L (reflectTimeFin2L L t) = t := by
  ext
  dsimp [reflectTimeFin2L]
  have ht := t.isLt
  by_cases ht0 : t.val = 0
  · simp [ht0]
  · have hsub : 2 * L - t.val < 2 * L := by omega
    rw [Nat.mod_eq_of_lt hsub]
    have hback : 2 * L - (2 * L - t.val) = t.val := by omega
    rw [hback, Nat.mod_eq_of_lt ht]

theorem reflectTimeFin2L_eq_self_of_zero_or_L (L : ℕ) [NeZero L] (t : Fin (2 * L))
    (h : t.val = 0 ∨ t.val = L) :
    reflectTimeFin2L L t = t := by
  ext
  dsimp [reflectTimeFin2L]
  have hL := NeZero.pos L
  rcases h with h0 | hL_eq
  · rw [h0]; simp
  · rw [hL_eq]
    have h1 : 2 * L - L = L := by omega
    rw [h1, Nat.mod_eq_of_lt (by omega)]

theorem step_rev_eq_reflectTimeFin2L (L : ℕ) [NeZero L] (t : Fin (2 * L)) :
    (⟨((Fin.rev t).val + 1) % (2 * L), Nat.mod_lt _ (Nat.mul_pos (by decide) (NeZero.pos L))⟩ : Fin (2 * L)) =
      reflectTimeFin2L L t := by
  ext
  dsimp [reflectTimeFin2L, Fin.rev]
  have ht := t.isLt
  have h1 : 2 * L - (t.val + 1) + 1 = 2 * L - t.val := by omega
  rw [h1]

theorem reflectTimeFin2L_step_eq_rev (L : ℕ) [NeZero L] (t : Fin (2 * L)) :
    reflectTimeFin2L L ⟨(t.val + 1) % (2 * L), Nat.mod_lt _ (Nat.mul_pos (by decide) (NeZero.pos L))⟩ =
      Fin.rev t := by
  ext
  dsimp [reflectTimeFin2L, Fin.rev]
  have ht := t.isLt
  by_cases hlast : t.val + 1 = 2 * L
  · rw [hlast, Nat.mod_self]
    simp [hlast]
  · have hlt : t.val + 1 < 2 * L := by omega
    rw [Nat.mod_eq_of_lt hlt]
    have hsub : 2 * L - (t.val + 1) < 2 * L := by omega
    rw [Nat.mod_eq_of_lt hsub]

/-- Site reflection across the hyperplanes `x_0 = 0` and `x_0 = L` on `Site4D (2 * L)`. -/
def reflectSite4D (L : ℕ) [NeZero L] (x : Site4D (2 * L)) : Site4D (2 * L) :=
  (reflectTimeFin2L L x.1, x.2.1, x.2.2.1, x.2.2.2)

theorem reflectSite4D_involutive (L : ℕ) [NeZero L] (x : Site4D (2 * L)) :
    reflectSite4D L (reflectSite4D L x) = x := by
  ext <;> simp [reflectSite4D, reflectTimeFin2L_involutive]

/-- Site helper `(Fin.rev x_0, x_1, x_2, x_3)` for reflected temporal links. -/
def revTimeSite4D (L : ℕ) (x : Site4D (2 * L)) : Site4D (2 * L) :=
  (Fin.rev x.1, x.2.1, x.2.2.1, x.2.2.2)

theorem revTimeSite4D_involutive (L : ℕ) (x : Site4D (2 * L)) :
    revTimeSite4D L (revTimeSite4D L x) = x := by
  ext <;> simp [revTimeSite4D]

theorem revTimeSite4D_shift_of_ne_zero (L : ℕ) [NeZero L] (x : Site4D (2 * L))
    (μ : Fin 4) (hμ : μ ≠ 0) :
    revTimeSite4D L (shiftSite4D (2 * L) x μ) = shiftSite4D (2 * L) (revTimeSite4D L x) μ := by
  fin_cases μ
  · exact absurd rfl hμ
  · rfl
  · rfl
  · rfl

theorem reflectSite4D_shift_of_ne_zero (L : ℕ) [NeZero L] (x : Site4D (2 * L))
    (μ : Fin 4) (hμ : μ ≠ 0) :
    reflectSite4D L (shiftSite4D (2 * L) x μ) = shiftSite4D (2 * L) (reflectSite4D L x) μ := by
  fin_cases μ
  · exact absurd rfl hμ
  · rfl
  · rfl
  · rfl

theorem reflectSite4D_shift_zero (L : ℕ) [NeZero L] (x : Site4D (2 * L)) :
    reflectSite4D L (shiftSite4D (2 * L) x 0) = revTimeSite4D L x := by
  unfold reflectSite4D revTimeSite4D shiftSite4D
  dsimp only []
  rw [reflectTimeFin2L_step_eq_rev L x.1]

theorem shift_zero_revTimeSite4D (L : ℕ) [NeZero L] (x : Site4D (2 * L)) :
    shiftSite4D (2 * L) (revTimeSite4D L x) 0 = reflectSite4D L x := by
  unfold reflectSite4D revTimeSite4D shiftSite4D
  dsimp only []
  rw [step_rev_eq_reflectTimeFin2L L x.1]

/-- Link-index reflection permutation on `Site4D (2 * L) × Fin 4`. -/
def reflectLinkIdx (L : ℕ) [NeZero L] (ℓ : Site4D (2 * L) × Fin 4) : Site4D (2 * L) × Fin 4 :=
  if ℓ.2 = 0 then (revTimeSite4D L ℓ.1, 0) else (reflectSite4D L ℓ.1, ℓ.2)

theorem reflectLinkIdx_snd (L : ℕ) [NeZero L] (ℓ : Site4D (2 * L) × Fin 4) :
    (reflectLinkIdx L ℓ).2 = ℓ.2 := by
  unfold reflectLinkIdx
  split_ifs with h <;> simp [h]

theorem reflectLinkIdx_involutive (L : ℕ) [NeZero L] (ℓ : Site4D (2 * L) × Fin 4) :
    reflectLinkIdx L (reflectLinkIdx L ℓ) = ℓ := by
  rcases ℓ with ⟨x, μ⟩
  by_cases h : μ = 0
  · subst h
    simp [reflectLinkIdx, revTimeSite4D_involutive]
  · simp [reflectLinkIdx, h, reflectSite4D_involutive]

def reflectLinkEquiv (L : ℕ) [NeZero L] : (Site4D (2 * L) × Fin 4) ≃ (Site4D (2 * L) × Fin 4) where
  toFun := reflectLinkIdx L
  invFun := reflectLinkIdx L
  left_inv := reflectLinkIdx_involutive L
  right_inv := reflectLinkIdx_involutive L

/-- 1. EXACT 4D EUCLIDEAN TIME REFLECTION `Theta` ON `GaugeField4D (2 * L) G`:
       Reverses and inverts temporal links across `x_0 = 0, L` while reflecting spatial links. -/
def wilsonTimeReflect4D (L : ℕ) [NeZero L] (G : Type*) [Group G]
    (ω : GaugeField4D (2 * L) G) : GaugeField4D (2 * L) G :=
  fun ℓ => if ℓ.2 = 0 then (ω (reflectLinkIdx L ℓ))⁻¹ else ω (reflectLinkIdx L ℓ)

theorem wilsonTimeReflect4D_involutive (L : ℕ) [NeZero L] (G : Type*) [Group G]
    (ω : GaugeField4D (2 * L) G) :
    wilsonTimeReflect4D L G (wilsonTimeReflect4D L G ω) = ω := by
  funext ℓ
  dsimp [wilsonTimeReflect4D]
  rw [reflectLinkIdx_snd L ℓ, reflectLinkIdx_involutive L ℓ]
  split_ifs <;> simp

theorem wilsonTimeReflect4D_continuous (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] :
    Continuous (wilsonTimeReflect4D L G) := by
  refine continuous_pi (fun ℓ => ?_)
  dsimp [wilsonTimeReflect4D]
  split_ifs
  · exact (continuous_apply (reflectLinkIdx L ℓ)).inv
  · exact continuous_apply (reflectLinkIdx L ℓ)

/-- General `Measure.pi` invariance lemma for any coordinate permutation `sigma` combined with
    selective coordinatewise group inversion on `haarSingleLink G`! -/
theorem measurePreserving_pi_perm_inv
    {ι : Type*} [Fintype ι] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (σ : ι ≃ ι) (invPred : ι → Bool) :
    MeasurePreserving
      (fun (ω : ι → G) (i : ι) => if invPred i = true then (ω (σ i))⁻¹ else ω (σ i))
      (Measure.pi (fun _ : ι => haarSingleLink G))
      (Measure.pi (fun _ : ι => haarSingleLink G)) := by
  let f : (ι → G) → (ι → G) := fun ω i => if invPred i = true then (ω (σ i))⁻¹ else ω (σ i)
  have hf_meas : Measurable f := by
    refine Measurable.of_eval (fun i => ?_)
    dsimp [f]
    split_ifs
    · exact (measurable_pi_apply (σ i)).inv
    · exact measurable_pi_apply (σ i)
  refine ⟨hf_meas, ?_⟩
  symm
  refine Measure.pi_eq (fun s hs => ?_)
  rw [Measure.map_apply hf_meas (MeasurableSet.univ_pi hs)]
  have h_pre :
      f ⁻¹' Set.univ.pi s =
        Set.univ.pi (fun j : ι =>
          if invPred (σ.symm j) = true then Inv.inv ⁻¹' s (σ.symm j) else s (σ.symm j)) := by
    ext ω
    simp only [Set.mem_preimage, Set.mem_univ_pi]
    constructor
    · intro h j
      have hj := h (σ.symm j)
      dsimp [f] at hj
      rw [σ.apply_symm_apply] at hj
      split_ifs with hp <;> simp_all
    · intro h i
      have hi := h (σ i)
      rw [σ.symm_apply_apply] at hi
      dsimp [f]
      split_ifs with hp <;> simp_all
  rw [h_pre, Measure.pi_pi]
  have h_term : ∀ j : ι,
      haarSingleLink G (if invPred (σ.symm j) = true then Inv.inv ⁻¹' s (σ.symm j) else s (σ.symm j)) =
        haarSingleLink G (s (σ.symm j)) := by
    intro j
    split_ifs
    · exact haarSingleLink_preimage_inv G (s (σ.symm j)) (hs (σ.symm j))
    · rfl
  simp_rw [h_term]
  exact Equiv.prod_comp σ.symm (fun i => haarSingleLink G (s i))

/-- 2. EXACT CONTINUOUS-HAAR MEASURE PRESERVATION OF `wilsonTimeReflect4D`:
       Time reflection `Theta` preserves `wilsonHaar4D (2 * L) G` identically! -/
theorem measurePreserving_wilsonTimeReflect4D
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G] :
    MeasurePreserving (wilsonTimeReflect4D L G)
      (wilsonHaar4D (2 * L) G) (wilsonHaar4D (2 * L) G) := by
  have h_eq : wilsonTimeReflect4D L G =
      (fun (ω : GaugeField4D (2 * L) G) (ℓ : Site4D (2 * L) × Fin 4) =>
        if decide (ℓ.2 = 0) = true then (ω (reflectLinkEquiv L ℓ))⁻¹ else ω (reflectLinkEquiv L ℓ)) := by
    funext ω ℓ
    simp [wilsonTimeReflect4D, reflectLinkEquiv]
  rw [wilsonHaar4D_eq_pi_singleLink G (2 * L), h_eq]
  exact measurePreserving_pi_perm_inv G (reflectLinkEquiv L) (fun ℓ => decide (ℓ.2 = 0))

/-- Pointwise plaquette character identity under `wilsonTimeReflect4D`:
    space-time plaquettes map via `revTimeSite4D`, spatial plaquettes map via `reflectSite4D`! -/
theorem plaquette_char_timeReflect_eq
    (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (ω : GaugeField4D (2 * L) G) (μ ν : Fin 4) (x : Site4D (2 * L)) :
    χ (plaquetteHolonomy4D (2 * L) (wilsonTimeReflect4D L G ω) x μ ν) =
      if μ = 0 ∨ ν = 0 then
        χ (plaquetteHolonomy4D (2 * L) ω (revTimeSite4D L x) μ ν)
      else
        χ (plaquetteHolonomy4D (2 * L) ω (reflectSite4D L x) μ ν) := by
  have h_conj_inv1 : ∀ u a b c : G,
      χ (u⁻¹ * b * c * a⁻¹) = χ (u * a * c⁻¹ * b⁻¹) := by
    intro u a b c
    have hg : u⁻¹ * b * c * a⁻¹ = u⁻¹ * (u * a * c⁻¹ * b⁻¹)⁻¹ * (u⁻¹)⁻¹ := by group
    rw [hg, hχ_conj u⁻¹ _, hχ_inv]
  have h_conj_inv2 : ∀ u a b c : G,
      χ (c * a⁻¹ * b⁻¹ * u) = χ (b * a * c⁻¹ * u⁻¹) := by
    intro u a b c
    have hg : c * a⁻¹ * b⁻¹ * u = u⁻¹ * (b * a * c⁻¹ * u⁻¹)⁻¹ * (u⁻¹)⁻¹ := by group
    rw [hg, hχ_conj u⁻¹ _, hχ_inv]
  by_cases hμ : μ = 0 <;> by_cases hν : ν = 0
  · subst hμ; subst hν
    simp [plaquetteHolonomy4D]
  · subst hμ
    simp only [true_or, ite_true]
    dsimp [plaquetteHolonomy4D, wilsonTimeReflect4D, reflectLinkIdx]
    simp only [ite_true, if_neg hν, inv_inv, reflectSite4D_shift_zero,
      revTimeSite4D_shift_of_ne_zero L x ν hν, ← shift_zero_revTimeSite4D L x]
    exact h_conj_inv1 _ _ _ _
  · subst hν
    simp only [or_true, ite_true]
    dsimp [plaquetteHolonomy4D, wilsonTimeReflect4D, reflectLinkIdx]
    simp only [ite_true, if_neg hμ, inv_inv, reflectSite4D_shift_zero,
      revTimeSite4D_shift_of_ne_zero L x μ hμ, ← shift_zero_revTimeSite4D L x]
    exact h_conj_inv2 _ _ _ _
  · have h_not : ¬ (μ = 0 ∨ ν = 0) := not_or.mpr ⟨hμ, hν⟩
    simp only [if_neg h_not]
    dsimp [plaquetteHolonomy4D, wilsonTimeReflect4D, reflectLinkIdx]
    simp only [if_neg hμ, if_neg hν, reflectSite4D_shift_of_ne_zero L x μ hμ,
      reflectSite4D_shift_of_ne_zero L x ν hν]

/-- 3. EXACT WILSON ACTION REFLECTION INVARIANCE (`S_W(Theta omega) = S_W(omega)`):
       For any real class function `chi(h u h^{-1}) = chi(u)` with `chi(u^{-1}) = chi(u)`,
       every reflected plaquette maps bijectively onto an inverted/conjugated partner plaquette! -/
theorem wilsonBaseDefect4D_timeReflect_invariant
    (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (ω : GaugeField4D (2 * L) G) :
    wilsonBaseDefect4D (2 * L) χ (wilsonTimeReflect4D L G ω) =
      wilsonBaseDefect4D (2 * L) χ ω := by
  let e_rev : Site4D (2 * L) ≃ Site4D (2 * L) :=
    ⟨revTimeSite4D L, revTimeSite4D L, revTimeSite4D_involutive L, revTimeSite4D_involutive L⟩
  let e_refl : Site4D (2 * L) ≃ Site4D (2 * L) :=
    ⟨reflectSite4D L, reflectSite4D L, reflectSite4D_involutive L, reflectSite4D_involutive L⟩
  unfold wilsonBaseDefect4D
  rw [Finset.sum_comm]
  conv_rhs => rw [Finset.sum_comm]
  refine Finset.sum_congr rfl (fun μ _ => ?_)
  rw [Finset.sum_comm]
  conv_rhs => rw [Finset.sum_comm]
  refine Finset.sum_congr rfl (fun ν _ => ?_)
  simp_rw [plaquette_char_timeReflect_eq L χ hχ_conj hχ_inv ω μ ν]
  split_ifs
  · exact Equiv.sum_comp e_rev (fun x => 1 - χ (plaquetteHolonomy4D (2 * L) ω x μ ν))
  · exact Equiv.sum_comp e_refl (fun x => 1 - χ (plaquetteHolonomy4D (2 * L) ω x μ ν))

/-- Link classification into Hinge (`t = 0` or `t = L` spatial links) vs. Strict Upper/Lower Halves! -/
def isHingeLink4D (L : ℕ) (ℓ : Site4D (2 * L) × Fin 4) : Bool :=
  decide (ℓ.2 ≠ 0 ∧ (ℓ.1.1.val = 0 ∨ ℓ.1.1.val = L))

/-- Strict lower-half link predicate (`t >= L` for temporal links, `t > L` for spatial links). -/
def isLowerLink4D (L : ℕ) (ℓ : Site4D (2 * L) × Fin 4) : Bool :=
  !(isHingeLink4D L ℓ) && decide (L ≤ ℓ.1.1.val)

/-- Strict upper-half link predicate (`t < L` and not on the `t = 0` spatial hinge). -/
def isUpperLink4D (L : ℕ) (ℓ : Site4D (2 * L) × Fin 4) : Bool :=
  !(isHingeLink4D L ℓ) && decide (ℓ.1.1.val < L)

theorem reflectLinkIdx_hinge_fixed (L : ℕ) [NeZero L] (ℓ : Site4D (2 * L) × Fin 4)
    (h : isHingeLink4D L ℓ = true) :
    reflectLinkIdx L ℓ = ℓ := by
  rcases ℓ with ⟨x, μ⟩
  simp only [isHingeLink4D, decide_eq_true_eq] at h
  rcases h with ⟨hμ, hx0L⟩
  dsimp [reflectLinkIdx]
  rw [if_neg hμ]
  have ht_fix : reflectTimeFin2L L x.1 = x.1 := reflectTimeFin2L_eq_self_of_zero_or_L L x.1 hx0L
  have hx_fix : reflectSite4D L x = x := by
    ext <;> simp [reflectSite4D, ht_fix]
  rw [hx_fix]

theorem reflectLinkIdx_preserves_isHinge (L : ℕ) [NeZero L] (ℓ : Site4D (2 * L) × Fin 4) :
    isHingeLink4D L (reflectLinkIdx L ℓ) = isHingeLink4D L ℓ := by
  cases h : isHingeLink4D L ℓ
  · cases hc : isHingeLink4D L (reflectLinkIdx L ℓ)
    · rfl
    · have hfix := reflectLinkIdx_hinge_fixed L (reflectLinkIdx L ℓ) hc
      rw [reflectLinkIdx_involutive] at hfix
      rw [hfix, hc] at h
      cases h
  · rw [reflectLinkIdx_hinge_fixed L ℓ h, h]

theorem reflectLinkIdx_swaps_upper_lower (L : ℕ) [NeZero L] (ℓ : Site4D (2 * L) × Fin 4)
    (h_nh : isHingeLink4D L ℓ = false) :
    ((reflectLinkIdx L ℓ).1.1.val < L) ↔ ¬ (ℓ.1.1.val < L) := by
  rcases ℓ with ⟨x, μ⟩
  have ht := x.1.isLt
  simp only [isHingeLink4D, decide_eq_false_iff_not] at h_nh
  dsimp [reflectLinkIdx]
  by_cases hμ : μ = 0
  · rw [if_pos hμ]
    dsimp [revTimeSite4D, Fin.rev]
    omega
  · rw [if_neg hμ]
    have hnot0L : ¬ (x.1.val = 0 ∨ x.1.val = L) := fun h0L => h_nh ⟨hμ, h0L⟩
    dsimp [reflectSite4D, reflectTimeFin2L]
    have hsub : 2 * L - x.1.val < 2 * L := by omega
    rw [Nat.mod_eq_of_lt hsub]
    omega

/-- Half-torus Boltzmann action `S_half(omega)`: sums `1/2` of spatial hinge plaquettes (`t = 0, L`)
    plus `1` times all upper-half spatial (`1 <= t < L`) and space-time (`0 <= t < L`) plaquettes! -/
noncomputable def wilsonUpperHalfDefect4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (ω : GaugeField4D (2 * L) G) : ℝ :=
  ∑ x : Site4D (2 * L), ∑ μ : Fin 4, ∑ ν : Fin 4,
    (if μ = 0 ∨ ν = 0 then
      (if x.1.val < L then (1 : ℝ) else 0)
    else
      (if x.1.val = 0 ∨ x.1.val = L then (1 / 2 : ℝ) else if x.1.val < L then 1 else 0)) *
      (1 - χ (plaquetteHolonomy4D (2 * L) ω x μ ν))

theorem continuous_wilsonUpperHalfDefect4D (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] (χ : G → ℝ) (hχ_cont : Continuous χ) :
    Continuous (wilsonUpperHalfDefect4D L (G := G) χ) := by
  unfold wilsonUpperHalfDefect4D
  refine continuous_finset_sum _ (fun x _ => continuous_finset_sum _ (fun μ _ =>
    continuous_finset_sum _ (fun ν _ => continuous_const.mul (continuous_const.sub
      (hχ_cont.comp (continuous_plaquetteHolonomy4D G (2 * L) x μ ν))))))

/-- Exact locality of `wilsonUpperHalfDefect4D`: depends ONLY on non-lower links (`isLowerLink4D L ell = false`)! -/
theorem wilsonUpperHalfDefect4D_depends_only_on_nonLower
    (L : ℕ) [NeZero L] {G : Type*} [Group G] (χ : G → ℝ) (hχ_one : χ 1 = 1)
    (ω₁ ω₂ : GaugeField4D (2 * L) G)
    (h_agree : ∀ ℓ : Site4D (2 * L) × Fin 4, isLowerLink4D L ℓ = false → ω₁ ℓ = ω₂ ℓ) :
    wilsonUpperHalfDefect4D L χ ω₁ = wilsonUpperHalfDefect4D L χ ω₂ := by
  unfold wilsonUpperHalfDefect4D
  refine Finset.sum_congr rfl (fun x _ => Finset.sum_congr rfl (fun μ _ =>
    Finset.sum_congr rfl (fun ν _ => ?_)))
  have ht := x.1.isLt
  have h_nonLower_sp : ∀ (y : Site4D (2 * L)) (d : Fin 4),
      d ≠ 0 → y.1.val ≤ L → isLowerLink4D L (y, d) = false := by
    intro y d hd hy
    by_cases h0L : y.1.val = 0 ∨ y.1.val = L
    · have h_hg : isHingeLink4D L (y, d) = true :=
        decide_eq_true ⟨hd, h0L⟩
      simp [isLowerLink4D, h_hg]
    · have hlt : ¬ (L ≤ y.1.val) := by omega
      have hdec2 : decide (L ≤ y.1.val) = false := decide_eq_false hlt
      simp [isLowerLink4D, hdec2]
  have h_nonLower_tm : ∀ (y : Site4D (2 * L)),
      y.1.val < L → isLowerLink4D L (y, 0) = false := by
    intro y hy
    have hdec : decide (L ≤ y.1.val) = false := decide_eq_false (not_le.mpr hy)
    simp [isLowerLink4D, hdec]
  by_cases hμ : μ = 0 <;> by_cases hν : ν = 0
  · subst hμ; subst hν
    simp [plaquetteHolonomy4D, hχ_one]
  · subst hμ
    simp only [true_or, ite_true]
    by_cases hx : x.1.val < L
    · simp only [if_pos hx]
      have hstep_le : ((shiftSite4D (2 * L) x 0).1).val ≤ L := by
        dsimp [shiftSite4D]
        rw [Nat.mod_eq_of_lt (by omega)]; omega
      have hshift_lt : ((shiftSite4D (2 * L) x ν).1).val < L := by
        rw [shiftSite4D_time_of_ne_zero (2 * L) x ν hν]; exact hx
      dsimp [plaquetteHolonomy4D]
      rw [h_agree (x, 0) (h_nonLower_tm x hx),
          h_agree (shiftSite4D (2 * L) x 0, ν) (h_nonLower_sp _ ν hν hstep_le),
          h_agree (shiftSite4D (2 * L) x ν, 0) (h_nonLower_tm _ hshift_lt),
          h_agree (x, ν) (h_nonLower_sp x ν hν (le_of_lt hx))]
    · simp [if_neg hx]
  · subst hν
    simp only [or_true, ite_true]
    by_cases hx : x.1.val < L
    · simp only [if_pos hx]
      have hstep_le : ((shiftSite4D (2 * L) x 0).1).val ≤ L := by
        dsimp [shiftSite4D]
        rw [Nat.mod_eq_of_lt (by omega)]; omega
      have hshift_lt : ((shiftSite4D (2 * L) x μ).1).val < L := by
        rw [shiftSite4D_time_of_ne_zero (2 * L) x μ hμ]; exact hx
      dsimp [plaquetteHolonomy4D]
      rw [h_agree (x, μ) (h_nonLower_sp x μ hμ (le_of_lt hx)),
          h_agree (shiftSite4D (2 * L) x μ, 0) (h_nonLower_tm _ hshift_lt),
          h_agree (shiftSite4D (2 * L) x 0, μ) (h_nonLower_sp _ μ hμ hstep_le),
          h_agree (x, 0) (h_nonLower_tm x hx)]
    · simp [if_neg hx]
  · have h_not : ¬ (μ = 0 ∨ ν = 0) := not_or.mpr ⟨hμ, hν⟩
    simp only [if_neg h_not]
    by_cases hx : x.1.val ≤ L
    · have hshift_μ : ((shiftSite4D (2 * L) x μ).1).val ≤ L := by
        rw [shiftSite4D_time_of_ne_zero (2 * L) x μ hμ]; exact hx
      have hshift_ν : ((shiftSite4D (2 * L) x ν).1).val ≤ L := by
        rw [shiftSite4D_time_of_ne_zero (2 * L) x ν hν]; exact hx
      dsimp [plaquetteHolonomy4D]
      rw [h_agree (x, μ) (h_nonLower_sp x μ hμ hx),
          h_agree (shiftSite4D (2 * L) x μ, ν) (h_nonLower_sp _ ν hν hshift_μ),
          h_agree (shiftSite4D (2 * L) x ν, μ) (h_nonLower_sp _ μ hμ hshift_ν),
          h_agree (x, ν) (h_nonLower_sp x ν hν hx)]
    · have h1 : ¬ (x.1.val = 0 ∨ x.1.val = L) := by omega
      have h2 : ¬ (x.1.val < L) := by omega
      rw [if_neg h1, if_neg h2]
      simp

/-- Exact additive split `S_1(omega) = S_half(omega) + S_half(Theta omega)` across `x_0 = 0, L`! -/
theorem wilsonBaseDefect4D_eq_upperHalf_add_reflected
    (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (ω : GaugeField4D (2 * L) G) :
    wilsonBaseDefect4D (2 * L) χ ω =
      wilsonUpperHalfDefect4D L χ ω +
      wilsonUpperHalfDefect4D L χ (wilsonTimeReflect4D L G ω) := by
  let e_rev : Site4D (2 * L) ≃ Site4D (2 * L) :=
    ⟨revTimeSite4D L, revTimeSite4D L, revTimeSite4D_involutive L, revTimeSite4D_involutive L⟩
  let e_refl : Site4D (2 * L) ≃ Site4D (2 * L) :=
    ⟨reflectSite4D L, reflectSite4D L, reflectSite4D_involutive L, reflectSite4D_involutive L⟩
  have h_reord : ∀ f : Site4D (2 * L) → Fin 4 → Fin 4 → ℝ,
      (∑ x : Site4D (2 * L), ∑ μ : Fin 4, ∑ ν : Fin 4, f x μ ν) =
      ∑ μ : Fin 4, ∑ ν : Fin 4, ∑ x : Site4D (2 * L), f x μ ν := by
    intro f
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl (fun μ _ => ?_)
    rw [Finset.sum_comm]
  unfold wilsonBaseDefect4D wilsonUpperHalfDefect4D
  rw [h_reord, h_reord, h_reord, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl (fun μ _ => ?_)
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl (fun ν _ => ?_)
  simp_rw [plaquette_char_timeReflect_eq L χ hχ_conj hχ_inv ω μ ν]
  by_cases hμν : μ = 0 ∨ ν = 0
  · simp_rw [if_pos hμν]
    let g_rev (x : Site4D (2 * L)) : ℝ :=
      (if (e_rev x).1.val < L then (1 : ℝ) else 0) * (1 - χ (plaquetteHolonomy4D (2 * L) ω x μ ν))
    have h_sum_rev :
        (∑ x : Site4D (2 * L), (if x.1.val < L then (1 : ℝ) else 0) *
          (1 - χ (plaquetteHolonomy4D (2 * L) ω (revTimeSite4D L x) μ ν))) =
        ∑ x : Site4D (2 * L), g_rev x := by
      rw [← Equiv.sum_comp e_rev g_rev]
      refine Finset.sum_congr rfl (fun x _ => ?_)
      dsimp [g_rev, e_rev]
      simp only [revTimeSite4D_involutive]
    rw [h_sum_rev, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl (fun x _ => ?_)
    dsimp [g_rev]
    have ht := x.1.isLt
    have h_rev_lt : ((e_rev x).1.val < L) ↔ ¬ (x.1.val < L) := by
      dsimp [e_rev, revTimeSite4D, Fin.rev]
      omega
    by_cases hx : x.1.val < L
    · have hnot : ¬ ((e_rev x).1.val < L) := by rwa [h_rev_lt, not_not]
      simp [hx, hnot]
    · have hyes : (e_rev x).1.val < L := h_rev_lt.mpr hx
      simp [hx, hyes]
  · simp_rw [if_neg hμν]
    let g_refl (x : Site4D (2 * L)) : ℝ :=
      (if (e_refl x).1.val = 0 ∨ (e_refl x).1.val = L then (1 / 2 : ℝ) else if (e_refl x).1.val < L then 1 else 0) *
        (1 - χ (plaquetteHolonomy4D (2 * L) ω x μ ν))
    have h_sum_refl :
        (∑ x : Site4D (2 * L),
          (if x.1.val = 0 ∨ x.1.val = L then (1 / 2 : ℝ) else if x.1.val < L then 1 else 0) *
            (1 - χ (plaquetteHolonomy4D (2 * L) ω (reflectSite4D L x) μ ν))) =
        ∑ x : Site4D (2 * L), g_refl x := by
      rw [← Equiv.sum_comp e_refl g_refl]
      refine Finset.sum_congr rfl (fun x _ => ?_)
      dsimp [g_refl, e_refl]
      simp only [reflectSite4D_involutive]
    rw [h_sum_refl, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl (fun x _ => ?_)
    dsimp [g_refl]
    have ht := x.1.isLt
    have hL_pos := NeZero.pos L
    by_cases h0L : x.1.val = 0 ∨ x.1.val = L
    · have h_refl_0L : (e_refl x).1.val = 0 ∨ (e_refl x).1.val = L := by
        have hfix := reflectTimeFin2L_eq_self_of_zero_or_L L x.1 h0L
        dsimp [e_refl, reflectSite4D]
        rwa [hfix]
      rw [if_pos h0L, if_pos h_refl_0L]
      ring
    · have h_not_refl_0L : ¬ ((e_refl x).1.val = 0 ∨ (e_refl x).1.val = L) := by
        dsimp [e_refl, reflectSite4D, reflectTimeFin2L]
        have hsub : 2 * L - x.1.val < 2 * L := by omega
        rw [Nat.mod_eq_of_lt hsub]
        omega
      have h_refl_lt : ((e_refl x).1.val < L) ↔ ¬ (x.1.val < L) := by
        dsimp [e_refl, reflectSite4D, reflectTimeFin2L]
        have hsub : 2 * L - x.1.val < 2 * L := by omega
        rw [Nat.mod_eq_of_lt hsub]
        omega
      rw [if_neg h0L, if_neg h_not_refl_0L]
      by_cases hx : x.1.val < L
      · have hnot : ¬ ((e_refl x).1.val < L) := by rwa [h_refl_lt, not_not]
        simp [hx, hnot]
      · have hyes : (e_refl x).1.val < L := h_refl_lt.mpr hx
        simp [hx, hyes]

/-! ### Top-Level 3-Way Product Haar Disintegration `GaugeField4D (2*L) G ≃ᵐ HingeCfg × (UpperCfg × UpperCfg)` -/

abbrev HingePred4D (L : ℕ) (ℓ : Site4D (2 * L) × Fin 4) : Prop :=
  isHingeLink4D L ℓ = true

abbrev NonHingeIdx4D (L : ℕ) :=
  {ℓ : Site4D (2 * L) × Fin 4 // ¬ HingePred4D L ℓ}

abbrev UpperPred4D (L : ℕ) (ℓ : NonHingeIdx4D L) : Prop :=
  ℓ.1.1.1.val < L

abbrev HingeCfg4D (L : ℕ) (G : Type*) := {ℓ : Site4D (2 * L) × Fin 4 // HingePred4D L ℓ} → G
abbrev UpperCfg4D (L : ℕ) (G : Type*) := {ℓ : NonHingeIdx4D L // UpperPred4D L ℓ} → G
abbrev LowerCfg4D (L : ℕ) (G : Type*) := {ℓ : NonHingeIdx4D L // ¬ UpperPred4D L ℓ} → G

theorem nonHinge_reflect_closed (L : ℕ) [NeZero L] (ℓ : NonHingeIdx4D L) :
    ¬ HingePred4D L (reflectLinkIdx L ℓ.1) := by
  intro h
  unfold HingePred4D at h
  rw [reflectLinkIdx_preserves_isHinge L ℓ.1] at h
  exact ℓ.2 h

def upperToLowerEquiv4D (L : ℕ) [NeZero L] :
    {ℓ : NonHingeIdx4D L // UpperPred4D L ℓ} ≃ {ℓ : NonHingeIdx4D L // ¬ UpperPred4D L ℓ} where
  toFun u := ⟨⟨reflectLinkIdx L u.1.1, nonHinge_reflect_closed L u.1⟩, by
    unfold UpperPred4D
    have hnh : isHingeLink4D L u.1.1 = false := Bool.eq_false_iff.mpr u.1.2
    rw [reflectLinkIdx_swaps_upper_lower L u.1.1 hnh, not_not]
    exact u.2⟩
  invFun v := ⟨⟨reflectLinkIdx L v.1.1, nonHinge_reflect_closed L v.1⟩, by
    unfold UpperPred4D
    have hnh : isHingeLink4D L v.1.1 = false := Bool.eq_false_iff.mpr v.1.2
    exact (reflectLinkIdx_swaps_upper_lower L v.1.1 hnh).mpr v.2⟩
  left_inv u := by ext1; ext1; exact reflectLinkIdx_involutive L u.1.1
  right_inv v := by ext1; ext1; exact reflectLinkIdx_involutive L v.1.1

def lowerToUpperMeasEquiv4D (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] [MeasurableSpace G] [BorelSpace G] :
    LowerCfg4D L G ≃ᵐ UpperCfg4D L G where
  toFun ω_l u := if u.1.1.2 = 0 then (ω_l (upperToLowerEquiv4D L u))⁻¹ else ω_l (upperToLowerEquiv4D L u)
  invFun ω_u v := if ((upperToLowerEquiv4D L).symm v).1.1.2 = 0 then (ω_u ((upperToLowerEquiv4D L).symm v))⁻¹ else ω_u ((upperToLowerEquiv4D L).symm v)
  left_inv ω_l := by
    funext v
    simp only [Equiv.symm_apply_apply]
    split_ifs <;> simp
  right_inv ω_u := by
    funext u
    simp only [Equiv.symm_apply_apply]
    split_ifs <;> simp
  measurable_toFun := by
    refine Measurable.of_eval (fun u => ?_)
    change Measurable (fun ω_l : LowerCfg4D L G =>
      if u.1.1.2 = 0 then (ω_l (upperToLowerEquiv4D L u))⁻¹ else ω_l (upperToLowerEquiv4D L u))
    split_ifs
    · exact (measurable_pi_apply _).inv
    · exact measurable_pi_apply _
  measurable_invFun := by
    refine Measurable.of_eval (fun v => ?_)
    change Measurable (fun ω_u : UpperCfg4D L G =>
      if ((upperToLowerEquiv4D L).symm v).1.1.2 = 0 then (ω_u ((upperToLowerEquiv4D L).symm v))⁻¹ else ω_u ((upperToLowerEquiv4D L).symm v))
    split_ifs
    · exact (measurable_pi_apply _).inv
    · exact measurable_pi_apply _

theorem measurePreserving_lowerToUpper4D (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G] [T2Space G]
    [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G] :
    MeasurePreserving (lowerToUpperMeasEquiv4D L G)
      (Measure.pi (fun _ : {ℓ : NonHingeIdx4D L // ¬ UpperPred4D L ℓ} => haarSingleLink G))
      (Measure.pi (fun _ : {ℓ : NonHingeIdx4D L // UpperPred4D L ℓ} => haarSingleLink G)) := by
  let e_low := lowerToUpperMeasEquiv4D L G
  let uToL := upperToLowerEquiv4D L
  refine ⟨e_low.measurable, ?_⟩
  symm
  refine Measure.pi_eq (fun s hs => ?_)
  rw [Measure.map_apply e_low.measurable (MeasurableSet.univ_pi hs)]
  have h_pre :
      (⇑e_low) ⁻¹' Set.univ.pi s =
        Set.univ.pi (fun v =>
          if (uToL.symm v).1.1.2 = 0 then Inv.inv ⁻¹' s (uToL.symm v) else s (uToL.symm v)) := by
    ext ω_l
    simp only [Set.mem_preimage, Set.mem_univ_pi]
    constructor
    · intro h v
      have hv := h (uToL.symm v)
      change (if (uToL.symm v).1.1.2 = 0 then (ω_l (uToL (uToL.symm v)))⁻¹ else ω_l (uToL (uToL.symm v))) ∈ s (uToL.symm v) at hv
      rw [uToL.apply_symm_apply] at hv
      split_ifs with hp <;> simp_all
    · intro h u
      have hu := h (uToL u)
      change (if u.1.1.2 = 0 then (ω_l (uToL u))⁻¹ else ω_l (uToL u)) ∈ s u
      have hsym : uToL.symm (uToL u) = u := uToL.symm_apply_apply u
      rw [hsym] at hu
      split_ifs with hp <;> simp_all
  rw [h_pre, Measure.pi_pi]
  have h_term : ∀ v,
      haarSingleLink G (if (uToL.symm v).1.1.2 = 0 then Inv.inv ⁻¹' s (uToL.symm v) else s (uToL.symm v)) =
        haarSingleLink G (s (uToL.symm v)) := by
    intro v
    split_ifs
    · exact haarSingleLink_preimage_inv G (s (uToL.symm v)) (hs (uToL.symm v))
    · rfl
  simp_rw [h_term]
  exact Equiv.prod_comp uToL.symm (fun u => haarSingleLink G (s u))

/-- Explicit 3-way reconstruction map `(ω₀, (ωPos, ωNeg)) |-> ω : GaugeField4D (2*L) G`! -/
def wilsonRPMkField (L : ℕ) [NeZero L] (G : Type*) [Group G]
    (ω₀ : HingeCfg4D L G) (ωPos ωNeg : UpperCfg4D L G) : GaugeField4D (2 * L) G :=
  fun ℓ =>
    if hp0 : HingePred4D L ℓ then
      ω₀ ⟨ℓ, hp0⟩
    else if hp_up : UpperPred4D L ⟨ℓ, hp0⟩ then
      ωPos ⟨⟨ℓ, hp0⟩, hp_up⟩
    else
      let v : {ℓ' : NonHingeIdx4D L // ¬ UpperPred4D L ℓ'} := ⟨⟨ℓ, hp0⟩, hp_up⟩
      if ((upperToLowerEquiv4D L).symm v).1.1.2 = 0 then
        (ωNeg ((upperToLowerEquiv4D L).symm v))⁻¹
      else
        ωNeg ((upperToLowerEquiv4D L).symm v)

theorem continuous_wilsonRPMkField (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] :
    Continuous (fun z : HingeCfg4D L G × (UpperCfg4D L G × UpperCfg4D L G) =>
      wilsonRPMkField L G z.1 z.2.1 z.2.2) := by
  refine continuous_pi (fun ℓ => ?_)
  dsimp [wilsonRPMkField]
  by_cases hp0 : HingePred4D L ℓ
  · simp only [dif_pos hp0]
    exact (continuous_apply (⟨ℓ, hp0⟩ : {ℓ' : Site4D (2 * L) × Fin 4 // HingePred4D L ℓ'})).comp continuous_fst
  · simp only [dif_neg hp0]
    by_cases hp_up : UpperPred4D L ⟨ℓ, hp0⟩
    · simp only [dif_pos hp_up]
      exact (continuous_apply (⟨⟨ℓ, hp0⟩, hp_up⟩ : {ℓ' : NonHingeIdx4D L // UpperPred4D L ℓ'})).comp
        (continuous_fst.comp continuous_snd)
    · simp only [dif_neg hp_up]
      split_ifs
      · exact ((continuous_apply _).comp (continuous_snd.comp continuous_snd)).inv
      · exact (continuous_apply _).comp (continuous_snd.comp continuous_snd)

def wilsonRPDisintegrationEquiv (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] [MeasurableSpace G] [BorelSpace G] :
    GaugeField4D (2 * L) G ≃ᵐ HingeCfg4D L G × (UpperCfg4D L G × UpperCfg4D L G) :=
  (MeasurableEquiv.piEquivPiSubtypeProd (fun _ : Site4D (2 * L) × Fin 4 => G) (HingePred4D L)).trans
    ((MeasurableEquiv.refl (HingeCfg4D L G)).prodCongr
      ((MeasurableEquiv.piEquivPiSubtypeProd (fun _ : NonHingeIdx4D L => G) (UpperPred4D L)).trans
        ((MeasurableEquiv.refl (UpperCfg4D L G)).prodCongr (lowerToUpperMeasEquiv4D L G))))

theorem wilsonRPDisintegrationEquiv_symm_eq_mkField (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] [MeasurableSpace G] [BorelSpace G]
    (ω₀ : HingeCfg4D L G) (ωPos ωNeg : UpperCfg4D L G) :
    (wilsonRPDisintegrationEquiv L G).symm (ω₀, (ωPos, ωNeg)) = wilsonRPMkField L G ω₀ ωPos ωNeg := by
  funext ℓ
  change (if h : HingePred4D L ℓ then _ else _) =
    (if hp0 : HingePred4D L ℓ then _ else _)
  by_cases hp0 : HingePred4D L ℓ
  · rw [dif_pos hp0, dif_pos hp0]
    rfl
  · rw [dif_neg hp0, dif_neg hp0]
    by_cases hp_up : UpperPred4D L ⟨ℓ, hp0⟩
    · rw [dif_pos hp_up]
      change (if h1 : UpperPred4D L ⟨ℓ, hp0⟩ then _ else _) = _
      rw [dif_pos hp_up]
      rfl
    · rw [dif_neg hp_up]
      change (if h1 : UpperPred4D L ⟨ℓ, hp0⟩ then _ else _) = _
      rw [dif_neg hp_up]
      rfl

theorem measurePreserving_wilsonRPDisintegrationEquiv (L : ℕ) [NeZero L] (G : Type*) [Group G]
    [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G] [T2Space G]
    [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G] :
    MeasurePreserving (wilsonRPDisintegrationEquiv L G)
      (wilsonHaar4D (2 * L) G)
      ((Measure.pi (fun _ : {ℓ : Site4D (2 * L) × Fin 4 // HingePred4D L ℓ} => haarSingleLink G)).prod
        ((Measure.pi (fun _ : {ℓ : NonHingeIdx4D L // UpperPred4D L ℓ} => haarSingleLink G)).prod
          (Measure.pi (fun _ : {ℓ : NonHingeIdx4D L // UpperPred4D L ℓ} => haarSingleLink G)))) := by
  rw [wilsonHaar4D_eq_pi_singleLink G (2 * L)]
  have hm₀ := measurePreserving_piEquivPiSubtypeProd
    (fun _ : Site4D (2 * L) × Fin 4 => haarSingleLink G) (HingePred4D L)
  have hm₁ := measurePreserving_piEquivPiSubtypeProd
    (fun _ : NonHingeIdx4D L => haarSingleLink G) (UpperPred4D L)
  exact hm₀.trans ((MeasurePreserving.id _).prod
    (hm₁.trans ((MeasurePreserving.id _).prod (measurePreserving_lowerToUpper4D L G))))

theorem wilsonRPMkField_indep_of_third_on_nonLower (L : ℕ) [NeZero L] (G : Type*) [Group G]
    (ω₀ : HingeCfg4D L G) (ωPos ωNeg1 ωNeg2 : UpperCfg4D L G) (ℓ : Site4D (2 * L) × Fin 4)
    (h_nl : isLowerLink4D L ℓ = false) :
    wilsonRPMkField L G ω₀ ωPos ωNeg1 ℓ = wilsonRPMkField L G ω₀ ωPos ωNeg2 ℓ := by
  unfold wilsonRPMkField
  by_cases hp0 : HingePred4D L ℓ
  · rw [dif_pos hp0, dif_pos hp0]
  · rw [dif_neg hp0, dif_neg hp0]
    have hnh : isHingeLink4D L ℓ = false := Bool.eq_false_iff.mpr hp0
    have hlt : UpperPred4D L ⟨ℓ, hp0⟩ := by
      unfold UpperPred4D
      dsimp [isLowerLink4D] at h_nl
      rw [hnh] at h_nl
      simpa using h_nl
    rw [dif_pos hlt, dif_pos hlt]

theorem wilsonTimeReflect4D_mkField_eq_swap_on_nonLower (L : ℕ) [NeZero L] (G : Type*) [Group G]
    (ω₀ : HingeCfg4D L G) (ωPos ωNeg : UpperCfg4D L G) (ℓ : Site4D (2 * L) × Fin 4)
    (h_nl : isLowerLink4D L ℓ = false) :
    wilsonTimeReflect4D L G (wilsonRPMkField L G ω₀ ωPos ωNeg) ℓ =
      wilsonRPMkField L G ω₀ ωNeg ωPos ℓ := by
  dsimp [wilsonTimeReflect4D]
  by_cases hp0 : HingePred4D L ℓ
  · have hfix : reflectLinkIdx L ℓ = ℓ := reflectLinkIdx_hinge_fixed L ℓ hp0
    have h_not0 : ℓ.2 ≠ 0 := by
      unfold HingePred4D isHingeLink4D at hp0
      rw [decide_eq_true_eq] at hp0
      exact hp0.1
    rw [if_neg h_not0, hfix]
    unfold wilsonRPMkField
    rw [dif_pos hp0, dif_pos hp0]
  · have hnh : isHingeLink4D L ℓ = false := Bool.eq_false_iff.mpr hp0
    have hp_up : UpperPred4D L ⟨ℓ, hp0⟩ := by
      unfold UpperPred4D
      dsimp [isLowerLink4D] at h_nl
      rw [hnh] at h_nl
      simpa using h_nl
    have hp0_refl : ¬ HingePred4D L (reflectLinkIdx L ℓ) := nonHinge_reflect_closed L ⟨ℓ, hp0⟩
    have hp_low_refl : ¬ UpperPred4D L ⟨reflectLinkIdx L ℓ, hp0_refl⟩ := by
      unfold UpperPred4D
      rw [reflectLinkIdx_swaps_upper_lower L ℓ hnh, not_not]
      exact hp_up
    have h_symm_eq :
        (upperToLowerEquiv4D L).symm ⟨⟨reflectLinkIdx L ℓ, hp0_refl⟩, hp_low_refl⟩ =
          ⟨⟨ℓ, hp0⟩, hp_up⟩ := by
      ext1; ext1
      exact reflectLinkIdx_involutive L ℓ
    have hrhs : wilsonRPMkField L G ω₀ ωNeg ωPos ℓ = ωNeg ⟨⟨ℓ, hp0⟩, hp_up⟩ := by
      unfold wilsonRPMkField
      rw [dif_neg hp0, dif_pos hp_up]
    have hlhs_inner :
        wilsonRPMkField L G ω₀ ωPos ωNeg (reflectLinkIdx L ℓ) =
          if ℓ.2 = 0 then (ωNeg ⟨⟨ℓ, hp0⟩, hp_up⟩)⁻¹ else ωNeg ⟨⟨ℓ, hp0⟩, hp_up⟩ := by
      unfold wilsonRPMkField
      rw [dif_neg hp0_refl, dif_neg hp_low_refl]
      dsimp only []
      rw [h_symm_eq]
    rw [hrhs, hlhs_inner]
    by_cases hμ0 : ℓ.2 = 0
    · simp [hμ0]
    · simp [hμ0]

/-- 4. UNCONDITIONAL CONTINUOUS-HAAR OSTERWALDER-SCHRADER REFLECTION POSITIVITY (`OS2`):
       For EVERY `L >= 1`, EVERY compact Hausdorff group `G`, EVERY `beta >= 0`, and EVERY
       continuous observable `F : GaugeField4D (2 * L) G → R` supported on the closed upper half
       `0 <= x_0 <= L` (`isLowerLink4D L ell = false`), its reflected 4D Wilson Boltzmann inner
       square is unconditionally non-negative:
         `0 <= <(Theta F) * F>_{2*L, beta}`! -/
theorem wilsonReflectionPositivity_OS2_nonneg
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β)
    (F : GaugeField4D (2 * L) G → ℝ) (hF_cont : Continuous F)
    (hF_upper : ∀ ω₁ ω₂ : GaugeField4D (2 * L) G,
      (∀ ℓ : Site4D (2 * L) × Fin 4, isLowerLink4D L ℓ = false → ω₁ ℓ = ω₂ ℓ) → F ω₁ = F ω₂) :
    0 ≤ wilsonBoltzmannExpectation4D (2 * L) G χ β
      (fun ω => F (wilsonTimeReflect4D L G ω) * F ω) := by
  let μ_hinge := Measure.pi (fun _ : {ℓ : Site4D (2 * L) × Fin 4 // HingePred4D L ℓ} => haarSingleLink G)
  let μ_upper := Measure.pi (fun _ : {ℓ : NonHingeIdx4D L // UpperPred4D L ℓ} => haarSingleLink G)
  let E_RP := wilsonRPDisintegrationEquiv L G
  have hE_mp : MeasurePreserving E_RP (wilsonHaar4D (2 * L) G) (μ_hinge.prod (μ_upper.prod μ_upper)) :=
    measurePreserving_wilsonRPDisintegrationEquiv L G

  let diagMk : HingeCfg4D L G × UpperCfg4D L G → GaugeField4D (2 * L) G :=
    fun p => wilsonRPMkField L G p.1 p.2 p.2
  have h_diag_cont : Continuous diagMk :=
    (continuous_wilsonRPMkField L G).comp (continuous_fst.prodMk (continuous_snd.prodMk continuous_snd))

  let h_factor : HingeCfg4D L G × UpperCfg4D L G → ℝ :=
    fun p => F (diagMk p) * Real.exp (-(β * wilsonUpperHalfDefect4D L χ (diagMk p)))
  have hh_cont : Continuous h_factor :=
    (hF_cont.comp h_diag_cont).mul
      (Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul
        ((continuous_wilsonUpperHalfDefect4D L G χ hχ_cont).comp h_diag_cont))))

  let g_triple : HingeCfg4D L G × (UpperCfg4D L G × UpperCfg4D L G) → ℝ :=
    fun z => h_factor (z.1, z.2.2) * h_factor (z.1, z.2.1)
  have hg_cont : Continuous g_triple :=
    (hh_cont.comp (continuous_fst.prodMk (continuous_snd.comp continuous_snd))).mul
      (hh_cont.comp (continuous_fst.prodMk (continuous_fst.comp continuous_snd)))
  have hg_int : Integrable g_triple (μ_hinge.prod (μ_upper.prod μ_upper)) :=
    hg_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

  have hg_comp : ∀ ω : GaugeField4D (2 * L) G,
      g_triple (E_RP ω) =
        F (wilsonTimeReflect4D L G ω) * F ω * wilsonBoltzmannWeight4D (2 * L) G χ β ω := by
    intro ω
    let z0 := (E_RP ω).1
    let z1 := (E_RP ω).2.1
    let z2 := (E_RP ω).2.2
    have hmk_z : ω = wilsonRPMkField L G z0 z1 z2 := by
      have hs := E_RP.symm_apply_apply ω
      change (wilsonRPDisintegrationEquiv L G).symm (z0, (z1, z2)) = ω at hs
      rw [wilsonRPDisintegrationEquiv_symm_eq_mkField L G z0 z1 z2] at hs
      exact hs.symm
    have hF_orig : F ω = F (diagMk (z0, z1)) := by
      rw [hmk_z]
      exact hF_upper _ _ (wilsonRPMkField_indep_of_third_on_nonLower L G z0 z1 z2 z1)
    have hF_refl : F (wilsonTimeReflect4D L G ω) = F (diagMk (z0, z2)) := by
      rw [hmk_z]
      have h1 : F (wilsonTimeReflect4D L G (wilsonRPMkField L G z0 z1 z2)) =
          F (wilsonRPMkField L G z0 z2 z1) :=
        hF_upper _ _ (wilsonTimeReflect4D_mkField_eq_swap_on_nonLower L G z0 z1 z2)
      rw [h1]
      exact hF_upper _ _ (wilsonRPMkField_indep_of_third_on_nonLower L G z0 z2 z1 z2)
    have hS_orig : wilsonUpperHalfDefect4D L χ ω = wilsonUpperHalfDefect4D L χ (diagMk (z0, z1)) := by
      rw [hmk_z]
      exact wilsonUpperHalfDefect4D_depends_only_on_nonLower L χ hχ_one _ _
        (wilsonRPMkField_indep_of_third_on_nonLower L G z0 z1 z2 z1)
    have hS_refl : wilsonUpperHalfDefect4D L χ (wilsonTimeReflect4D L G ω) =
        wilsonUpperHalfDefect4D L χ (diagMk (z0, z2)) := by
      rw [hmk_z]
      have h1 := wilsonUpperHalfDefect4D_depends_only_on_nonLower L χ hχ_one _ _
        (wilsonTimeReflect4D_mkField_eq_swap_on_nonLower L G z0 z1 z2)
      rw [h1]
      exact wilsonUpperHalfDefect4D_depends_only_on_nonLower L χ hχ_one _ _
        (wilsonRPMkField_indep_of_third_on_nonLower L G z0 z2 z1 z2)
    have h_boltz : wilsonBoltzmannWeight4D (2 * L) G χ β ω =
        Real.exp (-(β * wilsonUpperHalfDefect4D L χ (diagMk (z0, z1)))) *
        Real.exp (-(β * wilsonUpperHalfDefect4D L χ (diagMk (z0, z2)))) := by
      unfold wilsonBoltzmannWeight4D wilsonAction4D
      rw [wilsonBaseDefect4D_eq_upperHalf_add_reflected L χ hχ_conj hχ_inv ω, hS_orig, hS_refl,
          ← Real.exp_add]
      congr 1
      ring
    change h_factor (z0, z2) * h_factor (z0, z1) = _
    dsimp [h_factor]
    rw [hF_orig, hF_refl, h_boltz]
    ring

  have h_num_eq :
      (∫ ω : GaugeField4D (2 * L) G,
        F (wilsonTimeReflect4D L G ω) * F ω * wilsonBoltzmannWeight4D (2 * L) G χ β ω
        ∂(wilsonHaar4D (2 * L) G)) =
      ∫ ω₀ : HingeCfg4D L G, (∫ ωPos : UpperCfg4D L G, h_factor (ω₀, ωPos) ∂μ_upper) ^ 2 ∂μ_hinge := by
    simp_rw [← hg_comp]
    rw [hE_mp.integral_comp' g_triple, integral_prod g_triple hg_int]
    refine integral_congr_ae (Filter.Eventually.of_forall (fun ω₀ => ?_))
    dsimp only []
    have h_slice_cont : Continuous (fun p : UpperCfg4D L G × UpperCfg4D L G => g_triple (ω₀, p)) :=
      hg_cont.comp (continuous_const.prodMk continuous_id)
    have h_slice_int : Integrable (fun p : UpperCfg4D L G × UpperCfg4D L G => g_triple (ω₀, p)) (μ_upper.prod μ_upper) :=
      h_slice_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    rw [integral_prod _ h_slice_int]
    change ∫ x : UpperCfg4D L G, (∫ y : UpperCfg4D L G, h_factor (ω₀, y) * h_factor (ω₀, x) ∂μ_upper) ∂μ_upper = _
    simp_rw [integral_mul_const, integral_const_mul]
    ring

  have h_num_nonneg :
      0 ≤ ∫ ω : GaugeField4D (2 * L) G,
        F (wilsonTimeReflect4D L G ω) * F ω * wilsonBoltzmannWeight4D (2 * L) G χ β ω
        ∂(wilsonHaar4D (2 * L) G) := by
    rw [h_num_eq]
    exact integral_nonneg (fun _ => sq_nonneg _)

  have hZ_pos := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
    (2 * L) G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ zero_lt_one).2.2.2
  unfold wilsonBoltzmannExpectation4D
  exact div_nonneg h_num_nonneg (le_of_lt hZ_pos)

end EvenTorusTimeReflectionAndOS2

end RiemannBlueprint.PipelineStageL107UDCContinuousHaarReflectionPositivityOS2
