import Mathlib.Tactic
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Integral.Prod
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF37UnconditionalSU3HaarBaryonCubicAndInteractingNonGaussianityBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF38UnconditionalSU2WeylPushforwardAndInteractingKurtosisBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-!
# Milestone F45 (Sprint 1A — Gate `H3.1`: Unconditional Volume-Uniform Interacting 4D Non-Gaussianity):
# Eliminating the `O(L⁻⁴)` Volume Shrinkage of `F37` & `F38` via 6-Staple Single-Link Conditioning

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Upgrades `F37` (`SU(3)` `κ₃(β) > 1/216`) and `F38` (`SU(2)` `κ₄(β) < -1/32`) from their
volume-shrinking windows `β = O(L⁻⁴)` to **TRUE VOLUME-UNIFORM WINDOWS INDEPENDENT OF `L`**
valid for **EVERY `2 ≤ L`** directly on Mathlib's untruncated 4D Wilson–Gibbs measure
`wilsonExpect4D L G χ β` (`+5` pure Tier A-Core theorems, `0 sorryAx`, `0` custom axioms,
`0` helper `def`s, `0 omega`, `0 field_simp`, `0 abel`, `0 group`, strictly preserving
`WitnessBoundSUN3Tier2HorizonLock true false false`):
1. **Theorem 1 (`polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d`):**
   For ANY compact Hausdorff topological group `G`, continuous class/character `χ` (`χ 1 = 1`,
   `1 - M_χ ≤ χ u ≤ 1`), ANY `2 ≤ L`, ANY plaquette `(x, μ, ν)` (`μ ≠ ν`), ANY `β ≥ 0` with
   `12 * M_χ * β ≤ 1/2`, and ANY continuous `f : G → ℝ` with `|f u| ≤ 1`:
   `|wilsonExpect4D L G χ β (fun ω => f (plaquetteHolonomy4D L ω x μ ν)) - ∫ U, f U ∂μ_G| ≤ 48 * M_χ * β`
   (**COMPLETELY INDEPENDENT OF `L`!** Proved by decomposing `wilsonBaseDefect4D` into at most
   `12` ordered plaquettes touching edge `(x, μ)` plus an edge-invariant complement `D_rest`
   whose global integral `∫ exp(-β D_rest)` cancels identically between numerator and denominator!).
2. **Theorem 2 (`su3_volume_uniform_unconditional_interacting_nongaussianity_all_L_4d`):**
   For EVERY `2 ≤ L` and EVERY `0 ≤ β < 1 / 30000` (ZERO `L`-dependence!):
   `κ₃(L, β) = wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) > 1 / 216 > 0`.
3. **Theorem 3 (`su2_volume_uniform_unconditional_interacting_negative_kurtosis_all_L_4d`):**
   For EVERY `2 ≤ L` and EVERY `0 ≤ β < 1 / 20000` (ZERO `L`-dependence!):
   `κ₄(L, β) = E[(X_p - μ_β)⁴] - 3 (E[(X_p - μ_β)²])² < -1 / 32 < 0`.
4. **Theorem 4 (`volume_uniform_thermodynamic_limit_nongaussian_survival_4d`):**
   Any infinite-volume limit point `κ₃_∞` (`κ₄_∞`) as `L → ∞` in the uniform windows satisfies
   `κ₃_∞ ≥ 1 / 216 > 0` (`κ₄_∞ ≤ -1 / 32 < 0`), surviving `L → ∞` unconditionally!
5. **Theorem 5 (`milestone_f45_volume_uniform_nongaussianity_six_staple_capstone_4d`):**
   Unites Theorems 1–4 while strictly preserving `WitnessBoundSUN3Tier2HorizonLock true false false`
   (continuum `a → 0` `E-NONTRIV-WITNESS` and `FLAG2`/`FLAG3` remain strictly `OPEN`).
-/

set_option linter.style.longLine false
set_option maxHeartbeats 1200000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF45VolumeUniformNonGaussianitySixStapleBridge

open scoped BigOperators Matrix
open MeasureTheory Measure TopologicalSpace Filter Topology
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF37UnconditionalSU3HaarBaryonCubicAndInteractingNonGaussianityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF38UnconditionalSU2WeylPushforwardAndInteractingKurtosisBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-! ## Theorem 1 — Polymorphic Volume-Uniform 6-Staple Plaquette Perturbation Bound (`≤ 48 M_χ β`, Zero `L⁴`!) -/

theorem polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L)
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [SecondCountableTopology G]
    [MeasurableSpace G] [BorelSpace G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (M_χ : ℝ) (hM_nn : 0 ≤ M_χ) (hχ_range : ∀ u : G, 1 - M_χ ≤ χ u ∧ χ u ≤ 1)
    (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (β : ℝ) (hβ : 0 ≤ β) (hβ_small : 12 * M_χ * β ≤ 1 / 2)
    (f : G → ℝ) (hf_cont : Continuous f) (hf_bd : ∀ u : G, |f u| ≤ 1) :
    let μ_G : Measure G := haarMeasure (⊤ : PositiveCompacts G)
    0 < wilsonPartition4D L G χ β ∧
    |wilsonExpect4D L G χ β (fun ω => f (plaquetteHolonomy4D L ω x μ ν)) -
      ∫ U : G, f U ∂μ_G| ≤ 48 * M_χ * β := by
  intro μ_G
  have : IsHaarMeasure μ_G := isHaarMeasure_haarMeasure (⊤ : PositiveCompacts G)
  have : IsProbabilityMeasure μ_G :=
    ⟨by dsimp only [μ_G]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hRightInv : Measure.IsMulRightInvariant μ_G := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μ_G) μ_G
    have hMap : Measure.map (· * g) μ_G = cg • μ_G :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μ_G) μ_G
    have hUniv : (Measure.map (· * g) μ_G) Set.univ = (cg • μ_G) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  let μ_L : Measure (GaugeField4D L G) := wilsonHaar4D L G
  let W : GaugeField4D L G → ℝ := wilsonBoltzmannWeight4D L G χ β
  have hχ_conj_unused : Continuous (wilsonBaseDefect4D L χ) := by
    unfold wilsonBaseDefect4D
    refine continuous_finsetSum Finset.univ fun y _ =>
      continuous_finsetSum Finset.univ fun α _ =>
        continuous_finsetSum Finset.univ fun γ _ =>
          continuous_const.sub (hχ_cont.comp ?_)
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (y, α)).mul (continuous_apply (shiftSite4D L y α, γ))).mul
      (continuous_apply (shiftSite4D L y γ, α)).inv).mul (continuous_apply (y, γ)).inv
  have hW_cont : Continuous W := by
    unfold W wilsonBoltzmannWeight4D wilsonAction4D
    exact Real.continuous_exp.comp (continuous_const.mul hχ_conj_unused).neg
  have hW_int : Integrable W μ_L :=
    hW_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hPlaqCont : ∀ (y : Site4D L) (α γ : Fin 4),
      Continuous (fun ω : GaugeField4D L G => plaquetteHolonomy4D L ω y α γ) := fun y α γ => by
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (y, α)).mul (continuous_apply (shiftSite4D L y α, γ))).mul
      (continuous_apply (shiftSite4D L y γ, α)).inv).mul (continuous_apply (y, γ)).inv
  -- Step 1: Elementary prevSite4D & L >= 2 non-self-shift without omega
  have hLpos : 0 < L := NeZero.pos L
  let stepBack (i : Fin L) : Fin L := ⟨(i.val + (L - 1)) % L, Nat.mod_lt _ hLpos⟩
  have hStepNe : ∀ i : Fin L, (⟨(i.val + 1) % L, Nat.mod_lt _ hLpos⟩ : Fin L) ≠ i := by
    intro i hEq
    have hval : (i.val + 1) % L = i.val := congrArg Fin.val hEq
    by_cases hlt : i.val + 1 < L
    · rw [Nat.mod_eq_of_lt hlt] at hval
      exact Nat.succ_ne_self i.val hval
    · have heqL : i.val + 1 = L := le_antisymm i.isLt (Nat.not_lt.mp hlt)
      rw [heqL, Nat.mod_self] at hval
      have h0 : i.val = 0 := hval.symm
      rw [h0] at heqL
      linarith
  have hBackFwd : ∀ i : Fin L, stepBack ⟨(i.val + 1) % L, Nat.mod_lt _ hLpos⟩ = i := by
    intro i
    apply Fin.ext
    dsimp only [stepBack]
    rw [Nat.mod_add_mod, add_assoc, Nat.add_sub_of_le (le_trans (by norm_num : 1 ≤ 2) hL2),
      Nat.add_mod_right, Nat.mod_eq_of_lt i.isLt]
  let prevSite (s : Site4D L) (α : Fin 4) : Site4D L :=
    match α with
    | ⟨0, _⟩ => (stepBack s.1, s.2.1, s.2.2.1, s.2.2.2)
    | ⟨1, _⟩ => (s.1, stepBack s.2.1, s.2.2.1, s.2.2.2)
    | ⟨2, _⟩ => (s.1, s.2.1, stepBack s.2.2.1, s.2.2.2)
    | ⟨3, _⟩ => (s.1, s.2.1, s.2.2.1, stepBack s.2.2.2)
  have hPrevShift : ∀ (y : Site4D L) (α : Fin 4), prevSite (shiftSite4D L y α) α = y := by
    intro y α
    fin_cases α
    · exact Prod.ext (hBackFwd y.1) rfl
    · exact Prod.ext rfl (Prod.ext (hBackFwd y.2.1) rfl)
    · exact Prod.ext rfl (Prod.ext rfl (Prod.ext (hBackFwd y.2.2.1) rfl))
    · exact Prod.ext rfl (Prod.ext rfl (Prod.ext rfl (hBackFwd y.2.2.2)))
  have hShiftNe : ∀ (s : Site4D L) (α : Fin 4), shiftSite4D L s α ≠ s := by
    intro s α hEq
    fin_cases α
    · exact hStepNe s.1 (congrArg Prod.fst hEq)
    · exact hStepNe s.2.1 (congrArg (fun z => z.2.1) hEq)
    · exact hStepNe s.2.2.1 (congrArg (fun z => z.2.2.1) hEq)
    · exact hStepNe s.2.2.2 (congrArg (fun z => z.2.2.2) hEq)
  -- Step 2: Explicit <= 12-element Finset of ordered plaquettes touching edge (x, μ)
  let otherDirs : Finset (Fin 4) := Finset.univ.filter (· ≠ μ)
  have hOtherCard : otherDirs.card ≤ 3 := by
    have hmem : μ ∈ (Finset.univ : Finset (Fin 4)) := Finset.mem_univ μ
    have hsub : otherDirs = Finset.univ.erase μ := by
      ext d
      rw [Finset.mem_filter, Finset.mem_erase]
      exact ⟨fun h => ⟨h.2, h.1⟩, fun h => ⟨h.2, h.1⟩⟩
    rw [hsub, Finset.card_erase_of_mem hmem, Finset.card_fin]
  let A₁ : Finset (Site4D L × Fin 4 × Fin 4) := otherDirs.image (fun γ => (x, μ, γ))
  let A₂ : Finset (Site4D L × Fin 4 × Fin 4) := otherDirs.image (fun α => (prevSite x α, α, μ))
  let A₃ : Finset (Site4D L × Fin 4 × Fin 4) := otherDirs.image (fun γ => (prevSite x γ, μ, γ))
  let A₄ : Finset (Site4D L × Fin 4 × Fin 4) := otherDirs.image (fun α => (x, α, μ))
  let S_touch : Finset (Site4D L × Fin 4 × Fin 4) := ((A₁ ∪ A₂) ∪ A₃) ∪ A₄
  have hScard : S_touch.card ≤ 12 := by
    have h1 : A₁.card ≤ 3 := le_trans Finset.card_image_le hOtherCard
    have h2 : A₂.card ≤ 3 := le_trans Finset.card_image_le hOtherCard
    have h3 : A₃.card ≤ 3 := le_trans Finset.card_image_le hOtherCard
    have h4 : A₄.card ≤ 3 := le_trans Finset.card_image_le hOtherCard
    have hu1 : (A₁ ∪ A₂).card ≤ A₁.card + A₂.card := Finset.card_union_le A₁ A₂
    have hu2 : ((A₁ ∪ A₂) ∪ A₃).card ≤ (A₁ ∪ A₂).card + A₃.card := Finset.card_union_le _ A₃
    have hu3 : S_touch.card ≤ ((A₁ ∪ A₂) ∪ A₃).card + A₄.card := Finset.card_union_le _ A₄
    linarith
  let term : (Site4D L × Fin 4 × Fin 4) → GaugeField4D L G → ℝ :=
    fun t ω => 1 - χ (plaquetteHolonomy4D L ω t.1 t.2.1 t.2.2)
  let D_loc : GaugeField4D L G → ℝ := fun ω => ∑ t ∈ S_touch, term t ω
  let D_rest : GaugeField4D L G → ℝ := fun ω => ∑ t ∈ Finset.univ.filter (· ∉ S_touch), term t ω
  have hSplit : ∀ ω : GaugeField4D L G, wilsonBaseDefect4D L χ ω = D_loc ω + D_rest ω := by
    intro ω
    have hFlat : wilsonBaseDefect4D L χ ω = ∑ t : Site4D L × Fin 4 × Fin 4, term t ω := by
      unfold wilsonBaseDefect4D
      symm
      rw [Fintype.sum_prod_type]
      refine Finset.sum_congr rfl fun y _ => ?_
      exact Fintype.sum_prod_type _
    rw [hFlat]
    have hPart := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Site4D L × Fin 4 × Fin 4))
      (fun t => t ∈ S_touch) (fun t => term t ω)).symm
    have hF1 : Finset.univ.filter (fun t : Site4D L × Fin 4 × Fin 4 => t ∈ S_touch) = S_touch := by
      ext t
      rw [Finset.mem_filter]
      exact ⟨fun h => h.2, fun h => ⟨Finset.mem_univ t, h⟩⟩
    rw [hF1] at hPart
    exact hPart
  have hDloc_bounds : ∀ ω : GaugeField4D L G, 0 ≤ D_loc ω ∧ D_loc ω ≤ 12 * M_χ := by
    intro ω
    constructor
    · exact Finset.sum_nonneg fun t _ => sub_nonneg.mpr (hχ_range _).2
    · calc D_loc ω
          ≤ ∑ _t ∈ S_touch, M_χ := Finset.sum_le_sum fun t _ => by linarith [(hχ_range (plaquetteHolonomy4D L ω t.1 t.2.1 t.2.2)).1]
        _ = (S_touch.card : ℝ) * M_χ := by rw [Finset.sum_const, nsmul_eq_mul]
        _ ≤ 12 * M_χ := mul_le_mul_of_nonneg_right (by exact_mod_cast hScard) hM_nn
  -- Step 3: Single-edge left-translation δ g preserves D_rest and left-shifts plaquette (x, μ, ν)
  let δ : G → GaugeField4D L G := fun g => Function.update 1 (x, μ) g
  have hDrest_inv : ∀ (g : G) (ω : GaugeField4D L G), D_rest (δ g * ω) = D_rest ω := by
    intro g ω
    refine Finset.sum_congr rfl fun t ht => ?_
    have hnot : t ∉ S_touch := (Finset.mem_filter.mp ht).2
    rcases t with ⟨y, α, γ⟩
    dsimp only [term]
    by_cases hαγ : α = γ
    · subst hαγ
      have hId : ∀ ω' : GaugeField4D L G, plaquetteHolonomy4D L ω' y α α = 1 := fun ω' => by
        unfold plaquetteHolonomy4D
        rw [mul_inv_cancel_right, mul_inv_cancel]
      rw [hId (δ g * ω), hId ω]
    · have hne1 : (y, α) ≠ (x, μ) := by
        intro hEq
        have hy : y = x := congrArg Prod.fst hEq
        have hα : α = μ := congrArg Prod.snd hEq
        have hγ_ne : γ ≠ μ := fun h => hαγ (hα.trans h.symm)
        have hmemA1 : (y, α, γ) ∈ A₁ :=
          Finset.mem_image.mpr ⟨γ, Finset.mem_filter.mpr ⟨Finset.mem_univ γ, hγ_ne⟩, by rw [hy, hα]⟩
        exact hnot (Finset.mem_union_left _ (Finset.mem_union_left _ (Finset.mem_union_left _ hmemA1)))
      have hne2 : (shiftSite4D L y α, γ) ≠ (x, μ) := by
        intro hEq
        have hsh : shiftSite4D L y α = x := congrArg Prod.fst hEq
        have hγ : γ = μ := congrArg Prod.snd hEq
        have hα_ne : α ≠ μ := fun h => hαγ (h.trans hγ.symm)
        have hy : y = prevSite x α := by rw [← hsh, hPrevShift y α]
        have hmemA2 : (y, α, γ) ∈ A₂ :=
          Finset.mem_image.mpr ⟨α, Finset.mem_filter.mpr ⟨Finset.mem_univ α, hα_ne⟩, by rw [hy, hγ]⟩
        exact hnot (Finset.mem_union_left _ (Finset.mem_union_left _ (Finset.mem_union_right _ hmemA2)))
      have hne3 : (shiftSite4D L y γ, α) ≠ (x, μ) := by
        intro hEq
        have hsh : shiftSite4D L y γ = x := congrArg Prod.fst hEq
        have hα : α = μ := congrArg Prod.snd hEq
        have hγ_ne : γ ≠ μ := fun h => hαγ (hα.trans h.symm)
        have hy : y = prevSite x γ := by rw [← hsh, hPrevShift y γ]
        have hmemA3 : (y, α, γ) ∈ A₃ :=
          Finset.mem_image.mpr ⟨γ, Finset.mem_filter.mpr ⟨Finset.mem_univ γ, hγ_ne⟩, by rw [hy, hα]⟩
        exact hnot (Finset.mem_union_left _ (Finset.mem_union_right _ hmemA3))
      have hne4 : (y, γ) ≠ (x, μ) := by
        intro hEq
        have hy : y = x := congrArg Prod.fst hEq
        have hγ : γ = μ := congrArg Prod.snd hEq
        have hα_ne : α ≠ μ := fun h => hαγ (h.trans hγ.symm)
        have hmemA4 : (y, α, γ) ∈ A₄ :=
          Finset.mem_image.mpr ⟨α, Finset.mem_filter.mpr ⟨Finset.mem_univ α, hα_ne⟩, by rw [hy, hγ]⟩
        exact hnot (Finset.mem_union_right _ hmemA4)
      have hEqPlaq : plaquetteHolonomy4D L (δ g * ω) y α γ = plaquetteHolonomy4D L ω y α γ := by
        unfold plaquetteHolonomy4D
        have e1 : (δ g * ω) (y, α) = ω (y, α) := by
          change Function.update (1 : GaugeField4D L G) (x, μ) g (y, α) * ω (y, α) = _
          rw [Function.update_of_ne hne1, Pi.one_apply, one_mul]
        have e2 : (δ g * ω) (shiftSite4D L y α, γ) = ω (shiftSite4D L y α, γ) := by
          change Function.update (1 : GaugeField4D L G) (x, μ) g (shiftSite4D L y α, γ) * ω (shiftSite4D L y α, γ) = _
          rw [Function.update_of_ne hne2, Pi.one_apply, one_mul]
        have e3 : (δ g * ω) (shiftSite4D L y γ, α) = ω (shiftSite4D L y γ, α) := by
          change Function.update (1 : GaugeField4D L G) (x, μ) g (shiftSite4D L y γ, α) * ω (shiftSite4D L y γ, α) = _
          rw [Function.update_of_ne hne3, Pi.one_apply, one_mul]
        have e4 : (δ g * ω) (y, γ) = ω (y, γ) := by
          change Function.update (1 : GaugeField4D L G) (x, μ) g (y, γ) * ω (y, γ) = _
          rw [Function.update_of_ne hne4, Pi.one_apply, one_mul]
        rw [e1, e2, e3, e4]
      rw [hEqPlaq]
  have hPlaq_δ : ∀ (g : G) (ω : GaugeField4D L G),
      plaquetteHolonomy4D L (δ g * ω) x μ ν = g * plaquetteHolonomy4D L ω x μ ν := by
    intro g ω
    unfold plaquetteHolonomy4D
    have e1 : (δ g * ω) (x, μ) = g * ω (x, μ) := by
      change Function.update (1 : GaugeField4D L G) (x, μ) g (x, μ) * ω (x, μ) = _
      rw [Function.update_self]
    have e2 : (δ g * ω) (shiftSite4D L x μ, ν) = ω (shiftSite4D L x μ, ν) := by
      have hne : (shiftSite4D L x μ, ν) ≠ (x, μ) := fun h => hμν (congrArg Prod.snd h).symm
      change Function.update (1 : GaugeField4D L G) (x, μ) g (shiftSite4D L x μ, ν) * ω (shiftSite4D L x μ, ν) = _
      rw [Function.update_of_ne hne, Pi.one_apply, one_mul]
    have e3 : (δ g * ω) (shiftSite4D L x ν, μ) = ω (shiftSite4D L x ν, μ) := by
      have hne : (shiftSite4D L x ν, μ) ≠ (x, μ) := fun h => hShiftNe x ν (congrArg Prod.fst h)
      change Function.update (1 : GaugeField4D L G) (x, μ) g (shiftSite4D L x ν, μ) * ω (shiftSite4D L x ν, μ) = _
      rw [Function.update_of_ne hne, Pi.one_apply, one_mul]
    have e4 : (δ g * ω) (x, ν) = ω (x, ν) := by
      have hne : (x, ν) ≠ (x, μ) := fun h => hμν (congrArg Prod.snd h).symm
      change Function.update (1 : GaugeField4D L G) (x, μ) g (x, ν) * ω (x, ν) = _
      rw [Function.update_of_ne hne, Pi.one_apply, one_mul]
    rw [e1, e2, e3, e4]
    simp only [mul_assoc]
  -- Step 4: Continuity of D_loc, D_rest, exp(-β D_rest) and denominator lower bound Z_L >= (1/2) * I_rest
  have hDloc_cont : Continuous D_loc :=
    continuous_finsetSum S_touch fun t _ => continuous_const.sub (hχ_cont.comp (hPlaqCont t.1 t.2.1 t.2.2))
  have hDrest_cont : Continuous D_rest :=
    continuous_finsetSum (Finset.univ.filter (· ∉ S_touch)) fun t _ =>
      continuous_const.sub (hχ_cont.comp (hPlaqCont t.1 t.2.1 t.2.2))
  let W_rest : GaugeField4D L G → ℝ := fun ω => Real.exp (-(β * D_rest ω))
  have hWrest_cont : Continuous W_rest := Real.continuous_exp.comp (continuous_const.mul hDrest_cont).neg
  have hWrest_int : Integrable W_rest μ_L :=
    hWrest_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hW_factor : ∀ ω : GaugeField4D L G, W ω = W_rest ω * Real.exp (-(β * D_loc ω)) := by
    intro ω
    unfold W W_rest wilsonBoltzmannWeight4D wilsonAction4D
    rw [hSplit ω, mul_add, neg_add, Real.exp_add, mul_comm]
  have hExpLoc_lb : ∀ ω : GaugeField4D L G, (1 / 2 : ℝ) ≤ Real.exp (-(β * D_loc ω)) := by
    intro ω
    have h1 := Real.add_one_le_exp (-(β * D_loc ω))
    have h2 : β * D_loc ω ≤ 12 * M_χ * β := by
      have hd := (hDloc_bounds ω).2
      nlinarith
    linarith
  have hIrest_pos : 0 < ∫ ω : GaugeField4D L G, W_rest ω ∂μ_L := by
    have hWrest_pos : ∀ ω, 0 < W_rest ω := fun ω => Real.exp_pos _
    have hMin : ∃ ω₀ ∈ (Set.univ : Set (GaugeField4D L G)), IsMinOn W_rest Set.univ ω₀ :=
      IsCompact.exists_isMinOn isCompact_univ Set.univ_nonempty hWrest_cont.continuousOn
    obtain ⟨ω₀, _, hω₀⟩ := hMin
    have hω₀_le : ∀ ω, W_rest ω₀ ≤ W_rest ω := fun ω => hω₀ (Set.mem_univ ω)
    have hle : W_rest ω₀ ≤ ∫ ω : GaugeField4D L G, W_rest ω ∂μ_L := by
      calc W_rest ω₀ = ∫ _ : GaugeField4D L G, W_rest ω₀ ∂μ_L := by
              rw [MeasureTheory.integral_const, smul_eq_mul]
              have hprob : (μ_L Set.univ).toReal = 1 := by
                change (wilsonHaar4D L G Set.univ).toReal = 1
                rw [measure_univ]; norm_num
              change W_rest ω₀ = (μ_L Set.univ).toReal * W_rest ω₀
              rw [hprob, one_mul]
        _ ≤ ∫ ω : GaugeField4D L G, W_rest ω ∂μ_L :=
              MeasureTheory.integral_mono (integrable_const _) hWrest_int hω₀_le
    exact lt_of_lt_of_le (hWrest_pos ω₀) hle
  have hZ_lb : (1 / 2 : ℝ) * (∫ ω : GaugeField4D L G, W_rest ω ∂μ_L) ≤ wilsonPartition4D L G χ β := by
    unfold wilsonPartition4D
    rw [← MeasureTheory.integral_const_mul]
    refine MeasureTheory.integral_mono (hWrest_int.const_mul (1 / 2)) hW_int fun ω => ?_
    change (1 / 2 : ℝ) * W_rest ω ≤ W ω
    rw [hW_factor ω]
    have hpos : 0 ≤ W_rest ω := le_of_lt (Real.exp_pos _)
    have hlb := hExpLoc_lb ω
    nlinarith
  have hZ_pos : 0 < wilsonPartition4D L G χ β := lt_of_lt_of_le (by linarith) hZ_lb
  -- Step 5: Fubini single-link centering & cancellation of I_rest!
  let fbar : ℝ := ∫ U : G, f U ∂μ_G
  have hfbar_bd : |fbar| ≤ 1 := by
    calc |∫ U : G, f U ∂μ_G|
        ≤ ∫ U : G, |f U| ∂μ_G := MeasureTheory.abs_integral_le_integral_abs
      _ ≤ ∫ _ : G, (1 : ℝ) ∂μ_G :=
            MeasureTheory.integral_mono
              (hf_cont.abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              (integrable_const 1) hf_bd
      _ = 1 := by
            rw [MeasureTheory.integral_const, smul_eq_mul, mul_one]
            change (μ_G Set.univ).toReal = 1
            rw [measure_univ]; norm_num
  let num : ℝ := ∫ ω : GaugeField4D L G, (f (plaquetteHolonomy4D L ω x μ ν) - fbar) * W ω ∂μ_L
  have hDiff_eq : wilsonExpect4D L G χ β (fun ω => f (plaquetteHolonomy4D L ω x μ ν)) - fbar =
      num / wilsonPartition4D L G χ β := by
    unfold wilsonExpect4D num
    have hfW_int : Integrable (fun ω : GaugeField4D L G => f (plaquetteHolonomy4D L ω x μ ν) * W ω) μ_L :=
      ((hf_cont.comp (hPlaqCont x μ ν)).mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hpt : (fun ω : GaugeField4D L G => (f (plaquetteHolonomy4D L ω x μ ν) - fbar) * W ω) =
        (fun ω => f (plaquetteHolonomy4D L ω x μ ν) * W ω - fbar * W ω) := by
      funext ω; ring
    have hZdef : ∫ ω : GaugeField4D L G, W ω ∂μ_L = wilsonPartition4D L G χ β := rfl
    rw [hpt, MeasureTheory.integral_sub hfW_int (hW_int.const_mul fbar),
      MeasureTheory.integral_const_mul, sub_div, mul_div_assoc,
      hZdef, div_self (ne_of_gt hZ_pos), mul_one]
  -- Fubini on `num` via left translation ω ↦ δ g * ω
  have hδ_cont : Continuous (fun p : G × GaugeField4D L G => δ p.1 * p.2) := by
    refine continuous_pi fun e => ?_
    by_cases he : e = (x, μ)
    · subst he
      have hfn : (fun p : G × GaugeField4D L G => (δ p.1 * p.2) (x, μ)) =
          (fun p => p.1 * p.2 (x, μ)) := by
        funext p
        change Function.update (1 : GaugeField4D L G) (x, μ) p.1 (x, μ) * p.2 (x, μ) = _
        rw [Function.update_self]
      rw [hfn]
      exact continuous_fst.mul ((continuous_apply (x, μ)).comp continuous_snd)
    · have hfn : (fun p : G × GaugeField4D L G => (δ p.1 * p.2) e) =
          (fun p => p.2 e) := by
        funext p
        change Function.update (1 : GaugeField4D L G) (x, μ) p.1 e * p.2 e = _
        rw [Function.update_of_ne he, Pi.one_apply, one_mul]
      rw [hfn]
      exact (continuous_apply e).comp continuous_snd
  have hProdCont : Continuous (fun p : G × GaugeField4D L G =>
      (f (p.1 * plaquetteHolonomy4D L p.2 x μ ν) - fbar) * W (δ p.1 * p.2)) :=
    ((hf_cont.comp (continuous_fst.mul ((hPlaqCont x μ ν).comp continuous_snd))).sub continuous_const).mul
      (hW_cont.comp hδ_cont)
  have hProdInt : Integrable (fun p : G × GaugeField4D L G =>
      (f (p.1 * plaquetteHolonomy4D L p.2 x μ ν) - fbar) * W (δ p.1 * p.2)) (μ_G.prod μ_L) :=
    hProdCont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hInnerEq : ∀ ω : GaugeField4D L G,
      (∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * W (δ g * ω) ∂μ_G) =
      W_rest ω * (∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
        (Real.exp (-(β * D_loc (δ g * ω))) - 1) ∂μ_G) := by
    intro ω
    have hZeroMean : (∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) ∂μ_G) = 0 := by
      have hfi : Integrable (fun g : G => f (g * plaquetteHolonomy4D L ω x μ ν)) μ_G :=
        (hf_cont.comp (continuous_id.mul continuous_const)).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
      rw [MeasureTheory.integral_sub hfi (integrable_const fbar),
        MeasureTheory.integral_mul_right_eq_self (μ := μ_G) f (plaquetteHolonomy4D L ω x μ ν),
        MeasureTheory.integral_const, smul_eq_mul]
      have hm : (μ_G Set.univ).toReal = 1 := by rw [measure_univ]; norm_num
      change fbar - (μ_G Set.univ).toReal * fbar = 0
      rw [hm, one_mul, sub_self]
    have hInnerInt1 : Integrable (fun g : G =>
        (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * Real.exp (-(β * D_loc (δ g * ω)))) μ_G := by
      have hδ1 : Continuous (fun g : G => δ g * ω) := hδ_cont.comp (Continuous.prodMk_left ω)
      exact (((hf_cont.comp (continuous_id.mul continuous_const)).sub continuous_const).mul
        (Real.continuous_exp.comp ((continuous_const.mul (hDloc_cont.comp hδ1)).neg))).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
    have hInnerInt2 : Integrable (fun g : G => f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) μ_G :=
      ((hf_cont.comp (continuous_id.mul continuous_const)).sub continuous_const).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hpt1 : (fun g : G => (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * W (δ g * ω)) =
        (fun g => W_rest ω * ((f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * Real.exp (-(β * D_loc (δ g * ω))))) := by
      funext g
      rw [hW_factor (δ g * ω)]
      have hr : W_rest (δ g * ω) = W_rest ω := by
        unfold W_rest; rw [hDrest_inv g ω]
      rw [hr]; ring
    have hpt2 : (fun g : G => (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
        (Real.exp (-(β * D_loc (δ g * ω))) - 1)) =
        (fun g => (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * Real.exp (-(β * D_loc (δ g * ω))) -
          (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar)) := by
      funext g; ring
    rw [hpt1, MeasureTheory.integral_const_mul, hpt2,
      MeasureTheory.integral_sub hInnerInt1 hInnerInt2, hZeroMean, sub_zero]
  have hNum_fubini : num = ∫ ω : GaugeField4D L G,
      W_rest ω * (∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
        (Real.exp (-(β * D_loc (δ g * ω))) - 1) ∂μ_G) ∂μ_L := by
    have hLeft : ∀ g : G, num = ∫ ω : GaugeField4D L G,
        (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * W (δ g * ω) ∂μ_L := by
      intro g
      have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_L)
        (fun ω : GaugeField4D L G => (f (plaquetteHolonomy4D L ω x μ ν) - fbar) * W ω) (δ g)
      have hfn : (fun ω : GaugeField4D L G =>
          (f (plaquetteHolonomy4D L (δ g * ω) x μ ν) - fbar) * W (δ g * ω)) =
          (fun ω => (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * W (δ g * ω)) := by
        funext ω; rw [hPlaq_δ g ω]
      rw [hfn] at hInv
      exact hInv.symm
    have h1 : num = ∫ g : G, (∫ ω : GaugeField4D L G,
        (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * W (δ g * ω) ∂μ_L) ∂μ_G := by
      calc num = ∫ _ : G, num ∂μ_G := by
              rw [MeasureTheory.integral_const, smul_eq_mul]
              change num = (μ_G Set.univ).toReal * num
              rw [measure_univ]; norm_num
        _ = ∫ g : G, (∫ ω : GaugeField4D L G,
              (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * W (δ g * ω) ∂μ_L) ∂μ_G :=
            MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall hLeft)
    rw [h1, MeasureTheory.integral_integral_swap hProdInt]
    exact MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall hInnerEq)
  have hInner_bd : ∀ ω : GaugeField4D L G,
      |∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
        (Real.exp (-(β * D_loc (δ g * ω))) - 1) ∂μ_G| ≤ 24 * M_χ * β := by
    intro ω
    have hδ1 : Continuous (fun g : G => δ g * ω) := hδ_cont.comp (Continuous.prodMk_left ω)
    have hIntAbs : Integrable (fun g : G => |(f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
        (Real.exp (-(β * D_loc (δ g * ω))) - 1)|) μ_G :=
      ((((hf_cont.comp (continuous_id.mul continuous_const)).sub continuous_const).mul
        ((Real.continuous_exp.comp ((continuous_const.mul (hDloc_cont.comp hδ1)).neg)).sub continuous_const)).abs).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
    calc |∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
            (Real.exp (-(β * D_loc (δ g * ω))) - 1) ∂μ_G|
        ≤ ∫ g : G, |(f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
            (Real.exp (-(β * D_loc (δ g * ω))) - 1)| ∂μ_G :=
            MeasureTheory.abs_integral_le_integral_abs
      _ ≤ ∫ _ : G, (24 * M_χ * β : ℝ) ∂μ_G := by
            refine MeasureTheory.integral_mono hIntAbs (integrable_const _) fun g => ?_
            rw [abs_mul]
            have h1 : |f (g * plaquetteHolonomy4D L ω x μ ν) - fbar| ≤ 2 := by
              have ha := hf_bd (g * plaquetteHolonomy4D L ω x μ ν)
              have htri := abs_sub (f (g * plaquetteHolonomy4D L ω x μ ν)) fbar
              linarith
            have h2 : |Real.exp (-(β * D_loc (δ g * ω))) - 1| ≤ 12 * M_χ * β := by
              have hd_nn : 0 ≤ β * D_loc (δ g * ω) := mul_nonneg hβ (hDloc_bounds _).1
              have hd_le : β * D_loc (δ g * ω) ≤ 12 * M_χ * β := by
                have := (hDloc_bounds (δ g * ω)).2; nlinarith
              have hexp_le1 : Real.exp (-(β * D_loc (δ g * ω))) ≤ 1 :=
                Real.exp_le_one_iff.mpr (by linarith)
              have hexp_ge : 1 - β * D_loc (δ g * ω) ≤ Real.exp (-(β * D_loc (δ g * ω))) := by
                linarith [Real.add_one_le_exp (-(β * D_loc (δ g * ω)))]
              rw [abs_le]
              constructor <;> linarith
            have h2_nn : 0 ≤ |Real.exp (-(β * D_loc (δ g * ω))) - 1| := abs_nonneg _
            have h1_nn : 0 ≤ |f (g * plaquetteHolonomy4D L ω x μ ν) - fbar| := abs_nonneg _
            have hC_nn : 0 ≤ 12 * M_χ * β := by nlinarith
            nlinarith
      _ = 24 * M_χ * β := by
            rw [MeasureTheory.integral_const, smul_eq_mul]
            change (μ_G Set.univ).toReal * (24 * M_χ * β) = 24 * M_χ * β
            rw [measure_univ]; norm_num
  have hNum_bd : |num| ≤ (24 * M_χ * β) * (∫ ω : GaugeField4D L G, W_rest ω ∂μ_L) := by
    rw [hNum_fubini]
    have hOuterInt : Integrable (fun ω : GaugeField4D L G =>
        |W_rest ω * (∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
          (Real.exp (-(β * D_loc (δ g * ω))) - 1) ∂μ_G)|) μ_L := by
      have hFubInt : Integrable (fun ω : GaugeField4D L G =>
          ∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * W (δ g * ω) ∂μ_G) μ_L :=
        hProdInt.integral_prod_right
      have hEqFn : (fun ω : GaugeField4D L G =>
          ∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) * W (δ g * ω) ∂μ_G) =
          (fun ω : GaugeField4D L G => W_rest ω * (∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
            (Real.exp (-(β * D_loc (δ g * ω))) - 1) ∂μ_G)) := funext hInnerEq
      rw [hEqFn] at hFubInt
      exact hFubInt.norm
    calc |∫ ω : GaugeField4D L G, W_rest ω *
            (∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
              (Real.exp (-(β * D_loc (δ g * ω))) - 1) ∂μ_G) ∂μ_L|
        ≤ ∫ ω : GaugeField4D L G, |W_rest ω *
            (∫ g : G, (f (g * plaquetteHolonomy4D L ω x μ ν) - fbar) *
              (Real.exp (-(β * D_loc (δ g * ω))) - 1) ∂μ_G)| ∂μ_L :=
            MeasureTheory.abs_integral_le_integral_abs
      _ ≤ ∫ ω : GaugeField4D L G, (24 * M_χ * β) * W_rest ω ∂μ_L := by
            refine MeasureTheory.integral_mono hOuterInt (hWrest_int.const_mul _) fun ω => ?_
            rw [abs_mul, abs_of_pos (Real.exp_pos _)]
            have hb := hInner_bd ω
            have hpos := le_of_lt (Real.exp_pos (-(β * D_rest ω)))
            nlinarith
      _ = (24 * M_χ * β) * (∫ ω : GaugeField4D L G, W_rest ω ∂μ_L) :=
            MeasureTheory.integral_const_mul _ _
  refine ⟨hZ_pos, ?_⟩
  rw [hDiff_eq, abs_div, abs_of_pos hZ_pos, div_le_iff₀ hZ_pos]
  have hC_nn : 0 ≤ 24 * M_χ * β := by nlinarith
  nlinarith

/-! ## Theorem 2 — Unconditional VOLUME-UNIFORM 4D `SU(3)` Interacting Non-Gaussianity (`∀ L ≥ 2`, ZERO `L⁴`!) -/

theorem su3_volume_uniform_unconditional_interacting_nongaussianity_all_L_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (β : ℝ) (hβ : 0 ≤ β) (hβ_unif : β < 1 / 30000) :
    let X_p : GaugeField4D L (SUNGroup 3) → ℝ := fun ω => sunChar 3 (plaquetteHolonomy4D L ω x μ ν)
    let μ_β : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β X_p
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) > (1 / 216 : ℝ) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) ≠ 0 := by
  intro X_p μ_β
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_cont : Continuous (sunChar 3) := h265.1
  have hχ_one : sunChar 3 1 = 1 := h265.2.1
  have hF5A_1 := su3_character_sharp_lower_bound_neg_half_and_tanh_three_quarters_dobrushin_4d
    L β 1 hβ one_pos x μ 1 1 (fun _ => 1) continuous_const (fun _ => le_rfl)
  have hχ_range : ∀ u : SUNGroup 3, 1 - (3 / 2 : ℝ) ≤ sunChar 3 u ∧ sunChar 3 u ≤ 1 := fun u =>
    ⟨by linarith [(hF5A_1.1 u).1], (hF5A_1.1 u).2⟩
  have hχ_abs : ∀ u : SUNGroup 3, |sunChar 3 u| ≤ 1 := fun u => (h265.2.2.1 u).1
  have hSmall : 12 * (3 / 2 : ℝ) * β ≤ 1 / 2 := by linarith
  have hT1_1 := polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d
    L hL2 (SUNGroup 3) (sunChar 3) hχ_cont hχ_one (3 / 2) (by norm_num) hχ_range
    x μ ν hμν β hβ hSmall (sunChar 3) hχ_cont hχ_abs
  have hT1_2 := polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d
    L hL2 (SUNGroup 3) (sunChar 3) hχ_cont hχ_one (3 / 2) (by norm_num) hχ_range
    x μ ν hμν β hβ hSmall (fun u => (sunChar 3 u) ^ 2) (hχ_cont.pow 2) (fun u => by
      rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) (hχ_abs u))
  have hT1_3 := polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d
    L hL2 (SUNGroup 3) (sunChar 3) hχ_cont hχ_one (3 / 2) (by norm_num) hχ_range
    x μ ν hμν β hβ hSmall (fun u => (sunChar 3 u) ^ 3) (hχ_cont.pow 3) (fun u => by
      rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) (hχ_abs u))
  have hF5A_var := su3_exact_haar_character_mean_zero_variance_one_eighteenth_and_cross_cov_4d L 0 le_rfl
  have hF37_cub := su3_haar_exact_baryon_cubic_moment_one_over_108_4d L 0 le_rfl
  have hMean0 : (∫ U : SUNGroup 3, sunChar 3 U ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) = 0 := by
    have h := hF5A_var.1 1
    simpa using h
  have hVar0 : (∫ U : SUNGroup 3, (sunChar 3 U) ^ 2 ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) = 1 / 18 :=
    hF5A_var.2.1
  have hCub0 : (∫ U : SUNGroup 3, (sunChar 3 U) ^ 3 ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) = 1 / 108 :=
    hF37_cub.2.2.2
  have hb1 : |μ_β| ≤ 72 * β := by
    have h := hT1_1.2; rw [hMean0, sub_zero] at h; linarith
  have hb2 : |wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω) ^ 2) - 1 / 18| ≤ 72 * β := by
    have h := hT1_2.2; rw [hVar0] at h; linarith
  have hb3 : |wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω) ^ 3) - 1 / 108| ≤ 72 * β := by
    have h := hT1_3.2; rw [hCub0] at h; linarith
  -- Expand centered 3rd cumulant via linearity of wilsonExpect4D
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := hT1_1.1
  have hw_pair := wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1 β
  have hX_cont : Continuous X_p := by
    refine hχ_cont.comp ?_
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv
  let W := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
  let μ_L := wilsonHaar4D L (SUNGroup 3)
  have hI0 : Integrable W μ_L := hw_pair.2
  have hI1 : Integrable (fun ω => X_p ω * W ω) μ_L :=
    (hX_cont.mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI2 : Integrable (fun ω => (X_p ω) ^ 2 * W ω) μ_L :=
    ((hX_cont.pow 2).mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI3 : Integrable (fun ω => (X_p ω) ^ 3 * W ω) μ_L :=
    ((hX_cont.pow 3).mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hExpand :
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) =
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω) ^ 3) -
      3 * μ_β * wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω) ^ 2) +
      2 * μ_β ^ 3 := by
    have hpt : (fun ω : GaugeField4D L (SUNGroup 3) => (X_p ω - μ_β) ^ 3 * W ω) =
        (fun ω => ((X_p ω) ^ 3 * W ω - (3 * μ_β) * ((X_p ω) ^ 2 * W ω)) +
          ((3 * μ_β ^ 2) * (X_p ω * W ω) - (μ_β ^ 3) * W ω)) := by
      funext ω; ring
    unfold wilsonExpect4D
    have hA : Integrable (fun ω => (X_p ω) ^ 3 * W ω - (3 * μ_β) * ((X_p ω) ^ 2 * W ω)) μ_L :=
      hI3.sub (hI2.const_mul _)
    have hB : Integrable (fun ω => (3 * μ_β ^ 2) * (X_p ω * W ω) - (μ_β ^ 3) * W ω) μ_L :=
      (hI1.const_mul _).sub (hI0.const_mul _)
    have hZdef : ∫ ω, W ω ∂μ_L = wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := rfl
    change (∫ ω, (X_p ω - μ_β) ^ 3 * W ω ∂μ_L) / wilsonPartition4D L (SUNGroup 3) (sunChar 3) β = _
    rw [hpt, MeasureTheory.integral_add hA hB,
      MeasureTheory.integral_sub hI3 (hI2.const_mul _),
      MeasureTheory.integral_sub (hI1.const_mul _) (hI0.const_mul _),
      MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
      add_div, sub_div, sub_div, mul_div_assoc, mul_div_assoc, mul_div_assoc,
      hZdef, div_self (ne_of_gt hZ_pos), mul_one]
    change _ = _ - 3 * μ_β * ((∫ ω, X_p ω ^ 2 * W ω ∂μ_L) / wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) + 2 * μ_β ^ 3
    have hμdef : (∫ ω, X_p ω * W ω ∂μ_L) / wilsonPartition4D L (SUNGroup 3) (sunChar 3) β = μ_β := rfl
    rw [hμdef]
    ring
  have hε : 72 * β < 1 / 400 := by linarith
  have hm1_l := (abs_le.mp hb1).1; have hm1_u := (abs_le.mp hb1).2
  have hm2_l := (abs_le.mp hb2).1; have hm2_u := (abs_le.mp hb2).2
  have hm3_l := (abs_le.mp hb3).1
  have hgt : wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) > (1 / 216 : ℝ) := by
    rw [hExpand]
    have hμ_sq : μ_β ^ 2 ≤ (1 / 400 : ℝ) ^ 2 := by nlinarith
    have hμ_cb : -(1 / 400 : ℝ) ^ 3 ≤ μ_β ^ 3 := by nlinarith
    have hcross : -3 * μ_β * wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω) ^ 2) ≥
        -3 * (1 / 400 : ℝ) * (1 / 18 + 1 / 400) := by nlinarith
    linarith
  exact ⟨hZ_pos, hgt, ne_of_gt (lt_trans (by norm_num) hgt)⟩

/-! ## Theorem 3 — Unconditional VOLUME-UNIFORM 4D `SU(2)` Interacting Negative Kurtosis (`∀ L ≥ 2`, ZERO `L⁴`!) -/

theorem su2_volume_uniform_unconditional_interacting_negative_kurtosis_all_L_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (β : ℝ) (hβ : 0 ≤ β) (hβ_unif : β < 1 / 20000) :
    let X_p : GaugeField4D L (SUNGroup 2) → ℝ := fun ω => sunChar 2 (plaquetteHolonomy4D L ω x μ ν)
    let μ_β : ℝ := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β X_p
    let κ4_β : ℝ :=
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 4) -
      3 * (wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 2)) ^ 2
    0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β ∧
    κ4_β < -(1 / 32 : ℝ) ∧
    κ4_β ≠ 0 := by
  intro X_p μ_β κ4_β
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 2 L β 1 hβ one_pos
  have hχ_cont : Continuous (sunChar 2) := h265.1
  have hχ_one : sunChar 2 1 = 1 := h265.2.1
  have hχ_abs : ∀ u : SUNGroup 2, |sunChar 2 u| ≤ 1 := fun u => (h265.2.2.1 u).1
  have hχ_range : ∀ u : SUNGroup 2, 1 - (2 : ℝ) ≤ sunChar 2 u ∧ sunChar 2 u ≤ 1 := fun u =>
    ⟨by linarith [(abs_le.mp (hχ_abs u)).1], (abs_le.mp (hχ_abs u)).2⟩
  have hSmall : 12 * (2 : ℝ) * β ≤ 1 / 2 := by linarith
  have hT1_1 := polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d
    L hL2 (SUNGroup 2) (sunChar 2) hχ_cont hχ_one 2 (by norm_num) hχ_range
    x μ ν hμν β hβ hSmall (sunChar 2) hχ_cont hχ_abs
  have hT1_2 := polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d
    L hL2 (SUNGroup 2) (sunChar 2) hχ_cont hχ_one 2 (by norm_num) hχ_range
    x μ ν hμν β hβ hSmall (fun u => (sunChar 2 u) ^ 2) (hχ_cont.pow 2) (fun u => by
      rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) (hχ_abs u))
  have hT1_3 := polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d
    L hL2 (SUNGroup 2) (sunChar 2) hχ_cont hχ_one 2 (by norm_num) hχ_range
    x μ ν hμν β hβ hSmall (fun u => (sunChar 2 u) ^ 3) (hχ_cont.pow 3) (fun u => by
      rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) (hχ_abs u))
  have hT1_4 := polymorphic_volume_uniform_six_staple_plaquette_perturbation_4d
    L hL2 (SUNGroup 2) (sunChar 2) hχ_cont hχ_one 2 (by norm_num) hχ_range
    x μ ν hμν β hβ hSmall (fun u => (sunChar 2 u) ^ 4) (hχ_cont.pow 4) (fun u => by
      rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) (hχ_abs u))
  have hM := su2_haar_exact_moments_and_negative_fourth_cumulant_4d L 0 le_rfl
  have hb1 : |μ_β| ≤ 96 * β := by
    have h := hT1_1.2; rw [hM.2.1, sub_zero] at h; linarith
  have hb2 : |wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 2) - 1 / 4| ≤ 96 * β := by
    have h := hT1_2.2; rw [hM.2.2.1] at h; linarith
  have hb3 : |wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 3)| ≤ 96 * β := by
    have h := hT1_3.2; rw [hM.2.2.2.1, sub_zero] at h; linarith
  have hb4 : |wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 4) - 1 / 8| ≤ 96 * β := by
    have h := hT1_4.2; rw [hM.2.2.2.2.1] at h; linarith
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β := hT1_1.1
  have hw_pair := wilsonBoltzmannWeight4D_integrable L (SUNGroup 2) (sunChar 2)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1 β
  have hX_cont : Continuous X_p := by
    refine hχ_cont.comp ?_
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv
  let W := wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β
  let μ_L := wilsonHaar4D L (SUNGroup 2)
  have hI0 : Integrable W μ_L := hw_pair.2
  have hI1 : Integrable (fun ω => X_p ω * W ω) μ_L :=
    (hX_cont.mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI2 : Integrable (fun ω => (X_p ω) ^ 2 * W ω) μ_L :=
    ((hX_cont.pow 2).mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI3 : Integrable (fun ω => (X_p ω) ^ 3 * W ω) μ_L :=
    ((hX_cont.pow 3).mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI4 : Integrable (fun ω => (X_p ω) ^ 4 * W ω) μ_L :=
    ((hX_cont.pow 4).mul hw_pair.1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hExp2 :
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 2) =
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 2) - μ_β ^ 2 := by
    have hpt : (fun ω : GaugeField4D L (SUNGroup 2) => (X_p ω - μ_β) ^ 2 * W ω) =
        (fun ω => ((X_p ω) ^ 2 * W ω - (2 * μ_β) * (X_p ω * W ω)) + (μ_β ^ 2) * W ω) := by
      funext ω; ring
    unfold wilsonExpect4D
    have hI21 : Integrable (fun ω => (X_p ω) ^ 2 * W ω - (2 * μ_β) * (X_p ω * W ω)) μ_L :=
      hI2.sub (hI1.const_mul _)
    have hZdef : ∫ ω, W ω ∂μ_L = wilsonPartition4D L (SUNGroup 2) (sunChar 2) β := rfl
    change (∫ ω, (X_p ω - μ_β) ^ 2 * W ω ∂μ_L) / wilsonPartition4D L (SUNGroup 2) (sunChar 2) β = _
    rw [hpt, MeasureTheory.integral_add hI21 (hI0.const_mul _),
      MeasureTheory.integral_sub hI2 (hI1.const_mul _),
      MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
      add_div, sub_div, mul_div_assoc, mul_div_assoc, hZdef, div_self (ne_of_gt hZ_pos), mul_one]
    have hμdef : (∫ ω, X_p ω * W ω ∂μ_L) / wilsonPartition4D L (SUNGroup 2) (sunChar 2) β = μ_β := rfl
    rw [hμdef]; ring
  have hExp4 :
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 4) =
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 4) -
      4 * μ_β * wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 3) +
      6 * μ_β ^ 2 * wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 2) -
      3 * μ_β ^ 4 := by
    have hpt : (fun ω : GaugeField4D L (SUNGroup 2) => (X_p ω - μ_β) ^ 4 * W ω) =
        (fun ω => (((X_p ω) ^ 4 * W ω - (4 * μ_β) * ((X_p ω) ^ 3 * W ω)) +
          (6 * μ_β ^ 2) * ((X_p ω) ^ 2 * W ω)) +
          (-(4 * μ_β ^ 3) * (X_p ω * W ω) + (μ_β ^ 4) * W ω)) := by
      funext ω; ring
    unfold wilsonExpect4D
    have hI43 : Integrable (fun ω => (X_p ω) ^ 4 * W ω - (4 * μ_β) * ((X_p ω) ^ 3 * W ω)) μ_L :=
      hI4.sub (hI3.const_mul _)
    have hA : Integrable (fun ω => ((X_p ω) ^ 4 * W ω - (4 * μ_β) * ((X_p ω) ^ 3 * W ω)) +
        (6 * μ_β ^ 2) * ((X_p ω) ^ 2 * W ω)) μ_L := hI43.add (hI2.const_mul _)
    have hB : Integrable (fun ω => -(4 * μ_β ^ 3) * (X_p ω * W ω) + (μ_β ^ 4) * W ω) μ_L :=
      (hI1.const_mul _).add (hI0.const_mul _)
    have hZdef : ∫ ω, W ω ∂μ_L = wilsonPartition4D L (SUNGroup 2) (sunChar 2) β := rfl
    change (∫ ω, (X_p ω - μ_β) ^ 4 * W ω ∂μ_L) / wilsonPartition4D L (SUNGroup 2) (sunChar 2) β = _
    rw [hpt, MeasureTheory.integral_add hA hB,
      MeasureTheory.integral_add hI43 (hI2.const_mul _),
      MeasureTheory.integral_sub hI4 (hI3.const_mul _),
      MeasureTheory.integral_add (hI1.const_mul _) (hI0.const_mul _),
      MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
      MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
      add_div, add_div, sub_div, add_div,
      mul_div_assoc, mul_div_assoc, mul_div_assoc, mul_div_assoc,
      hZdef, div_self (ne_of_gt hZ_pos), mul_one]
    have hμdef : (∫ ω, X_p ω * W ω ∂μ_L) / wilsonPartition4D L (SUNGroup 2) (sunChar 2) β = μ_β := rfl
    rw [hμdef]; ring
  have hε : 96 * β < 1 / 200 := by linarith
  have hμ1_l := (abs_le.mp hb1).1; have hμ1_u := (abs_le.mp hb1).2
  have hm2_l := (abs_le.mp hb2).1; have hm2_u := (abs_le.mp hb2).2
  have hm3_l := (abs_le.mp hb3).1; have hm3_u := (abs_le.mp hb3).2
  have hm4_u := (abs_le.mp hb4).2
  have hlt : κ4_β < -(1 / 32 : ℝ) := by
    dsimp only [κ4_β]
    rw [hExp4, hExp2]
    let m2 := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 2)
    let m3 := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 3)
    let m4 := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω) ^ 4)
    have hμsq : μ_β ^ 2 ≤ (1 / 200 : ℝ) ^ 2 := by nlinarith
    have hm2_lb : 1 / 4 - 1 / 200 - (1 / 200 : ℝ) ^ 2 ≤ m2 - μ_β ^ 2 := by linarith
    have hm2_ub : m2 ≤ 1 / 4 + 1 / 200 := by linarith
    have hsq_lb : (1 / 4 - 1 / 200 - (1 / 200 : ℝ) ^ 2) ^ 2 ≤ (m2 - μ_β ^ 2) ^ 2 := by nlinarith
    have h43 : -4 * μ_β * m3 ≤ 4 * (1 / 200 : ℝ) * (1 / 200) := by nlinarith
    have h62 : 6 * μ_β ^ 2 * m2 ≤ 6 * (1 / 200 : ℝ) ^ 2 * (1 / 4 + 1 / 200) := by nlinarith
    have h34 : 0 ≤ 3 * μ_β ^ 4 := by positivity
    nlinarith
  exact ⟨hZ_pos, hlt, ne_of_lt (lt_trans hlt (by norm_num))⟩

/-! ## Theorem 4 — Infinite-Volume (`L → ∞`) Thermodynamic-Limit Non-Gaussian Survival -/

theorem volume_uniform_thermodynamic_limit_nongaussian_survival_4d
    (β₃ β₂ κ₃_lim κ₄_lim : ℝ)
    (hβ₃ : 0 ≤ β₃) (hβ₃_u : β₃ < 1 / 30000)
    (hβ₂ : 0 ≤ β₂) (hβ₂_u : β₂ < 1 / 20000)
    (hTend₃ : Filter.Tendsto (fun n : ℕ =>
      let L := n + 2
      haveI : NeZero L := ⟨Nat.succ_ne_zero _⟩
      let x0 : Site4D L := (⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩)
      let X_p : GaugeField4D L (SUNGroup 3) → ℝ := fun ω => sunChar 3 (plaquetteHolonomy4D L ω x0 0 1)
      let μ_β := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β₃ X_p
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β₃ (fun ω => (X_p ω - μ_β) ^ 3))
      Filter.atTop (nhds κ₃_lim))
    (hTend₄ : Filter.Tendsto (fun n : ℕ =>
      let L := n + 2
      haveI : NeZero L := ⟨Nat.succ_ne_zero _⟩
      let x0 : Site4D L := (⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩)
      let X_p : GaugeField4D L (SUNGroup 2) → ℝ := fun ω => sunChar 2 (plaquetteHolonomy4D L ω x0 0 1)
      let μ_β := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β₂ X_p
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β₂ (fun ω => (X_p ω - μ_β) ^ 4) -
      3 * (wilsonExpect4D L (SUNGroup 2) (sunChar 2) β₂ (fun ω => (X_p ω - μ_β) ^ 2)) ^ 2)
      Filter.atTop (nhds κ₄_lim)) :
    (1 / 216 : ℝ) ≤ κ₃_lim ∧ κ₃_lim ≠ 0 ∧ κ₄_lim ≤ -(1 / 32 : ℝ) ∧ κ₄_lim ≠ 0 := by
  have hge₃ : (1 / 216 : ℝ) ≤ κ₃_lim :=
    ge_of_tendsto hTend₃ (Filter.Eventually.of_forall fun n => by
      have : NeZero (n + 2) := ⟨Nat.succ_ne_zero _⟩
      have h := (su3_volume_uniform_unconditional_interacting_nongaussianity_all_L_4d
        (n + 2) (Nat.le_add_left 2 n)
        (⟨0, NeZero.pos (n + 2)⟩, ⟨0, NeZero.pos (n + 2)⟩, ⟨0, NeZero.pos (n + 2)⟩, ⟨0, NeZero.pos (n + 2)⟩)
        0 1 (by decide) β₃ hβ₃ hβ₃_u).2.1
      exact le_of_lt h)
  have hle₄ : κ₄_lim ≤ -(1 / 32 : ℝ) :=
    le_of_tendsto hTend₄ (Filter.Eventually.of_forall fun n => by
      have : NeZero (n + 2) := ⟨Nat.succ_ne_zero _⟩
      have h := (su2_volume_uniform_unconditional_interacting_negative_kurtosis_all_L_4d
        (n + 2) (Nat.le_add_left 2 n)
        (⟨0, NeZero.pos (n + 2)⟩, ⟨0, NeZero.pos (n + 2)⟩, ⟨0, NeZero.pos (n + 2)⟩, ⟨0, NeZero.pos (n + 2)⟩)
        0 1 (by decide) β₂ hβ₂ hβ₂_u).2.1
      exact le_of_lt h)
  exact ⟨hge₃, ne_of_gt (lt_of_lt_of_le (by norm_num) hge₃), hle₄, ne_of_lt (lt_of_le_of_lt hle₄ (by norm_num))⟩

/-! ## Theorem 5 — Milestone F45 Capstone (Volume-Uniform `E-NONTRIV-WITNESS` & Strict Tier-2 Lock) -/

theorem milestone_f45_volume_uniform_nongaussianity_six_staple_capstone_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (β M_F : ℝ) (hβ : 0 ≤ β) (hβ_unif : β < 1 / 30000)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F) :
    let X3 : GaugeField4D L (SUNGroup 3) → ℝ := fun ω => sunChar 3 (plaquetteHolonomy4D L ω x μ ν)
    let μ3 : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β X3
    let X2 : GaugeField4D L (SUNGroup 2) → ℝ := fun ω => sunChar 2 (plaquetteHolonomy4D L ω x μ ν)
    let μ2 : ℝ := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β X2
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X3 ω - μ3) ^ 3) > (1 / 216 : ℝ) ∧
    wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X2 ω - μ2) ^ 4) -
      3 * (wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X2 ω - μ2) ^ 2)) ^ 2 < -(1 / 32 : ℝ) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h3 := su3_volume_uniform_unconditional_interacting_nongaussianity_all_L_4d L hL2 x μ ν hμν β hβ hβ_unif
  have h2 := su2_volume_uniform_unconditional_interacting_negative_kurtosis_all_L_4d L hL2 x μ ν hμν β hβ (by linarith)
  have hF40 := milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
    L hL2 β M_F hβ g U F hF_cont hF_bound 1
  exact ⟨h3.2.1, h2.2.1, hF40.2.2.1, hF40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF45VolumeUniformNonGaussianitySixStapleBridge
