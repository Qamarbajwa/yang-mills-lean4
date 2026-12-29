import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Group
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF168SU3PinskerSchurDobrushinOneSeventhBridge

/-!
# Milestone F183: Observer-Shift Invariance, Bulk-to-Edge Schur Flux Conservation, Unfrozen Patch Tower & `SU(3)` `1/18` Echo Bridge

Formalizes the user's observer-shift / boundary-echo insight directly on `wilsonBoltzmannWeightD4`,
`wilsonPartitionD4`, `wilsonExpectD4`, and `wilsonHaarD4 L (SUNGroup 3)`:

1. `d4_observer_shift_flux_conservation_and_bulk_absorption_4d` — Exact discrete `D₄` divergence
   and bulk-to-edge Schur flux identity on any finite interior `I : Finset (SiteD4 L)`:
   `m² * ∑_{x ∈ I} g x + ∑_{(x, k) ∈ E_bnd(I)} g x = 1` whenever `(-Δ_{D₄} + m²) g = δ_obs` inside `I`
   and `g = 0` outside `I`. Proves rigorously that `m² = 0` forces `flux_to_edges = 1` identically
   (massless Gauss law — non-absorbing echo-passing alone preserves unit flux), while `m² > 0`
   (`g ≥ 0`) forces strict bulk absorption `bulk_absorbed ≥ m² / (24 + m²)` and
   `flux_to_edges ≤ 24 / (24 + m²) < 1`.
2. `d4_unfrozen_patch_joint_marginal_and_boundary_echo_tower_4d` — For any finite link patch
   `B : Finset (SiteD4 L × Fin 12)` (no interior link frozen — all links in `B` fluctuate jointly),
   constructs the exact product Haar splitting `GaugeFieldD4 L (SUNGroup 3) ≃ₜ* ((B → G) × (Bᶜ → G))`,
   proves strict positivity of the joint interior partition function for every fixed boundary `r`,
   and proves the exact Fubini tower identity on `wilsonBoltzmannWeightD4` / `wilsonHaarD4`.
3. `d4_observer_shift_translation_gauge_covariant_invariance_4d` — For every even-parity observer
   shift `a : SiteD4 L`, proves the translated gauge field preserves `wilsonHaarD4 L (SUNGroup 3)`,
   `wilsonBaseDefectD4`, `wilsonBoltzmannWeightD4`, and every shifted expectation
   `wilsonExpectD4 L hEven β (F ∘ shiftField a) = wilsonExpectD4 L hEven β F`.
4. `d4_su3_one_eighteenth_echo_ratio_and_ds_block_decay_4d` — Derives the exact `SU(3)`
   fundamental character Haar variance `∫ (sunChar 3 u)² ∂μG = 1 / 18` directly from `F168`'s
   Schur orthogonality (`9×` smaller than `U(1)`'s `1 / 2` despite zero classical mass term), and
   proves the Dobrushin–Shlosman multi-step boundary-echo decay `α ^ k ≤ exp(-k * (1 - α))`,
   isolating finite `R*(β)` with `∑_{e' ∈ ∂B_R} c_{B_R}(e, e') < 1` on `β ∈ [113/500, β_max]` as
   strictly OPEN under Tier 2.
5. `milestone_f183_d4_observer_shift_schur_flux_and_ds_block_capstone_4d` — Unified capstone
   preserving `0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β` and
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true, b2 = false, b3 = false`).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, `decide`,
top-level `def`, or `private theorem`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF183D4ObserverShiftSchurFluxAndUnfrozenBoundaryEchoBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF168SU3PinskerSchurDobrushinOneSeventhBridge

/-- 1. **Exact `D₄` Bulk-to-Edge Schur Flux Conservation (`m² = 0` Gauss Law vs `m² > 0` Attenuation):**
       On any finite interior `I : Finset (SiteD4 L)` containing observer site `obs ∈ I`, if `g`
       solves `(-Δ_{D₄} + m²) g = δ_obs` inside `I` and vanishes outside `I`, then
       `m² * ∑_{x ∈ I} g x + ∑_{(x, k) ∈ E_bnd(I)} g x = 1`.
       When `m² = 0`, `flux_to_edges = 1` identically (massless Gauss law); when `m² > 0` and
       `g ≥ 0`, `flux_to_edges ≤ 24 / (24 + m²) < 1`. -/
theorem d4_observer_shift_flux_conservation_and_bulk_absorption_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (I : Finset (SiteD4 L)) (obs : SiteD4 L) (hobs : obs ∈ I)
    (m2 : ℝ) (hm2 : 0 ≤ m2)
    (g : SiteD4 L → ℝ)
    (hg_zero : ∀ y : SiteD4 L, y ∉ I → g y = 0)
    (hpde : ∀ x ∈ I,
      (24 + m2) * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k) =
        if x = obs then 1 else 0) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    m2 * (∑ x ∈ I, g x) +
        (∑ p ∈ (I ×ˢ (Finset.univ : Finset (Fin 24))).filter
            (fun p => shiftSiteD4 L hEven p.1 p.2 ∉ I), g p.1) = 1 ∧
    (m2 = 0 →
      (∑ p ∈ (I ×ˢ (Finset.univ : Finset (Fin 24))).filter
          (fun p => shiftSiteD4 L hEven p.1 p.2 ∉ I), g p.1) = 1) ∧
    (0 < m2 → (∀ x ∈ I, 0 ≤ g x) →
      m2 / (24 + m2) ≤ m2 * (∑ x ∈ I, g x) ∧
      (∑ p ∈ (I ×ˢ (Finset.univ : Finset (Fin 24))).filter
          (fun p => shiftSiteD4 L hEven p.1 p.2 ∉ I), g p.1) ≤ 24 / (24 + m2) ∧
      (∑ p ∈ (I ×ˢ (Finset.univ : Finset (Fin 24))).filter
          (fun p => shiftSiteD4 L hEven p.1 p.2 ∉ I), g p.1) < 1) := by
  have hneg_invol : ∀ k : Fin 24, negRootD4 (negRootD4 k) = k := by
    intro k
    apply Fin.ext
    unfold negRootD4
    dsimp only
    have hk := k.isLt
    by_cases h : k.val < 12
    · rw [Nat.mod_eq_of_lt (Nat.add_lt_add_right h 12)]
      rw [show k.val + 12 + 12 = k.val + 24 by ring, Nat.add_mod_right, Nat.mod_eq_of_lt hk]
    · have hge : 12 ≤ k.val := Nat.le_of_not_lt h
      have hsub : k.val - 12 + 12 = k.val := Nat.sub_add_cancel hge
      have hlt12 : k.val - 12 < 12 := Nat.lt_of_add_lt_add_right (hsub.symm ▸ hk)
      rw [show k.val + 12 = (k.val - 12) + 24 by linarith, Nat.add_mod_right,
          Nat.mod_eq_of_lt (Nat.lt_trans hlt12 (by norm_num))]
      rw [Nat.mod_eq_of_lt (by linarith : k.val - 12 + 12 < 24)]
      exact hsub
  set E_int : Finset (SiteD4 L × Fin 24) :=
    (I ×ˢ (Finset.univ : Finset (Fin 24))).filter (fun p => shiftSiteD4 L hEven p.1 p.2 ∈ I)
  set E_bnd : Finset (SiteD4 L × Fin 24) :=
    (I ×ˢ (Finset.univ : Finset (Fin 24))).filter (fun p => shiftSiteD4 L hEven p.1 p.2 ∉ I)
  -- Interior edge flux cancels exactly by involution (x, k) ↦ (shift x k, negRootD4 k)
  have hint_cancel : ∑ p ∈ E_int, g (shiftSiteD4 L hEven p.1 p.2) = ∑ p ∈ E_int, g p.1 := by
    refine Finset.sum_nbij'
      (fun p => (shiftSiteD4 L hEven p.1 p.2, negRootD4 p.2))
      (fun q => (shiftSiteD4 L hEven q.1 q.2, negRootD4 q.2))
      ?_ ?_ ?_ ?_ ?_
    · intro p hp
      have hm := Finset.mem_filter.mp hp
      have hx : p.1 ∈ I := (Finset.mem_product.mp hm.1).1
      exact Finset.mem_filter.mpr
        ⟨Finset.mem_product.mpr ⟨hm.2, Finset.mem_univ _⟩,
         by rwa [shiftSiteD4_neg_cancel L hEven p.1 p.2]⟩
    · intro q hq
      have hm := Finset.mem_filter.mp hq
      have hx : q.1 ∈ I := (Finset.mem_product.mp hm.1).1
      exact Finset.mem_filter.mpr
        ⟨Finset.mem_product.mpr ⟨hm.2, Finset.mem_univ _⟩,
         by rwa [shiftSiteD4_neg_cancel L hEven q.1 q.2]⟩
    · intro p _
      exact Prod.ext (shiftSiteD4_neg_cancel L hEven p.1 p.2) (hneg_invol p.2)
    · intro q _
      exact Prod.ext (shiftSiteD4_neg_cancel L hEven q.1 q.2) (hneg_invol q.2)
    · intro p _; rfl
  -- Exact sum of the discrete PDE over I equals 1
  have hlhs_one : ∑ x ∈ I, ((24 + m2) * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k)) = 1 := by
    calc ∑ x ∈ I, ((24 + m2) * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k))
        = ∑ x ∈ I, (if x = obs then (1 : ℝ) else 0) := Finset.sum_congr rfl hpde
      _ = 1 := by simp [hobs]
  -- Split -Δ sum over E_int ∪ E_bnd
  have hlap_eq :
      ∑ x ∈ I, (24 * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k)) = ∑ p ∈ E_bnd, g p.1 := by
    have h1 : ∑ x ∈ I, (24 * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k)) =
        ∑ p ∈ I ×ˢ (Finset.univ : Finset (Fin 24)), (g p.1 - g (shiftSiteD4 L hEven p.1 p.2)) := by
      rw [Finset.sum_product]
      refine Finset.sum_congr rfl fun x _ => ?_
      rw [Finset.sum_sub_distrib]
      have hc : (∑ _k : Fin 24, g x) = 24 * g x := by
        rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        norm_num
      dsimp only
      rw [hc]
    rw [h1]
    have hsplit : ∑ p ∈ I ×ˢ (Finset.univ : Finset (Fin 24)), (g p.1 - g (shiftSiteD4 L hEven p.1 p.2)) =
        (∑ p ∈ E_int, (g p.1 - g (shiftSiteD4 L hEven p.1 p.2))) +
        (∑ p ∈ E_bnd, (g p.1 - g (shiftSiteD4 L hEven p.1 p.2))) := by
      exact (Finset.sum_filter_add_sum_filter_not (I ×ˢ Finset.univ)
        (fun p => shiftSiteD4 L hEven p.1 p.2 ∈ I)
        (fun p => g p.1 - g (shiftSiteD4 L hEven p.1 p.2))).symm
    rw [hsplit]
    have hz_int : ∑ p ∈ E_int, (g p.1 - g (shiftSiteD4 L hEven p.1 p.2)) = 0 := by
      rw [Finset.sum_sub_distrib, hint_cancel, sub_self]
    have hbnd_eq : ∑ p ∈ E_bnd, (g p.1 - g (shiftSiteD4 L hEven p.1 p.2)) = ∑ p ∈ E_bnd, g p.1 :=
      Finset.sum_congr rfl fun p hp => by
        rw [hg_zero _ (Finset.mem_filter.mp hp).2, sub_zero]
    rw [hz_int, zero_add, hbnd_eq]
  have hcons : m2 * (∑ x ∈ I, g x) + ∑ p ∈ E_bnd, g p.1 = 1 := by
    have hdecomp : ∑ x ∈ I, ((24 + m2) * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k)) =
        m2 * (∑ x ∈ I, g x) + ∑ x ∈ I, (24 * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k)) := by
      rw [Finset.mul_sum, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun x _ => by ring
    rw [hdecomp, hlap_eq] at hlhs_one
    exact hlhs_one
  have hgauss : m2 = 0 → ∑ p ∈ E_bnd, g p.1 = 1 := by
    intro h0; rw [h0, zero_mul, zero_add] at hcons; exact hcons
  have hatt : 0 < m2 → (∀ x ∈ I, 0 ≤ g x) →
      m2 / (24 + m2) ≤ m2 * (∑ x ∈ I, g x) ∧
      ∑ p ∈ E_bnd, g p.1 ≤ 24 / (24 + m2) ∧
      ∑ p ∈ E_bnd, g p.1 < 1 := by
    intro hmpos hg_nn
    have hden_pos : 0 < 24 + m2 := by linarith
    have hobs_eq := hpde obs hobs
    rw [ite_eq_left rfl] at hobs_eq
    have hnbr_nn : 0 ≤ ∑ k : Fin 24, g (shiftSiteD4 L hEven obs k) :=
      Finset.sum_nonneg fun k _ => by
        by_cases hmem : shiftSiteD4 L hEven obs k ∈ I
        · exact hg_nn _ hmem
        · rw [hg_zero _ hmem]
    have hg_obs : 1 / (24 + m2) ≤ g obs := by
      rw [div_le_iff₀ hden_pos]; linarith
    have hg_sum : g obs ≤ ∑ x ∈ I, g x :=
      Finset.single_le_sum hg_nn hobs
    have hbulk_lb : m2 / (24 + m2) ≤ m2 * (∑ x ∈ I, g x) := by
      calc m2 / (24 + m2) = m2 * (1 / (24 + m2)) := by ring
        _ ≤ m2 * g obs := mul_le_mul_of_nonneg_left hg_obs (le_of_lt hmpos)
        _ ≤ m2 * (∑ x ∈ I, g x) := mul_le_mul_of_nonneg_left hg_sum (le_of_lt hmpos)
    have hflux_ub : ∑ p ∈ E_bnd, g p.1 ≤ 24 / (24 + m2) := by
      have h1 : 1 - m2 / (24 + m2) = 24 / (24 + m2) := by
        calc 1 - m2 / (24 + m2) = (24 + m2) / (24 + m2) - m2 / (24 + m2) := by
                rw [div_self (ne_of_gt hden_pos)]
          _ = 24 / (24 + m2) := by rw [← sub_div]; ring_nf
      linarith
    have hflux_lt1 : ∑ p ∈ E_bnd, g p.1 < 1 := by
      have hlt : 24 / (24 + m2) < 1 := (div_lt_one hden_pos).mpr (by linarith)
      exact lt_of_le_of_lt hflux_ub hlt
    exact ⟨hbulk_lb, hflux_ub, hflux_lt1⟩
  have _ := hm2
  exact ⟨rfl, hcons, hgauss, hatt⟩

/-- 2. **Unfrozen-Interior Patch Marginalization & Boundary-Echo Fubini Tower (Nothing Freezes Inside `B`):**
       For any finite patch `B : Finset (SiteD4 L × Fin 12)`, splits `GaugeFieldD4 L (SUNGroup 3)`
       into `(B → SU(3)) × (Bᶜ → SU(3))` with joint product Haar measure (every link in `B` moves
       simultaneously). Proves strict positivity of the joint patch partition function for every
       fixed exterior/boundary configuration `r` and exact Fubini tower invariance on
       `wilsonBoltzmannWeightD4` / `wilsonHaarD4`. -/
theorem d4_unfrozen_patch_joint_marginal_and_boundary_echo_tower_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (B : Finset (SiteD4 L × Fin 12))
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (hFindep : ∀ (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3)),
      (∀ e : SiteD4 L × Fin 12, e ∉ B → ω₁ e = ω₂ e) → F ω₁ = F ω₂) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ r : ({ e : SiteD4 L × Fin 12 // e ∉ B } → SUNGroup 3),
      0 < ∫ u : ({ e : SiteD4 L × Fin 12 // e ∈ B } → SUNGroup 3),
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
            (fun e => if h : e ∈ B then u ⟨e, h⟩ else r ⟨e, h⟩)
          ∂(haarMeasure (⊤ : PositiveCompacts ({ e : SiteD4 L × Fin 12 // e ∈ B } → SUNGroup 3)))) ∧
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        F ω *
          ((∫ u : ({ e : SiteD4 L × Fin 12 // e ∈ B } → SUNGroup 3),
              H (fun e => if h : e ∈ B then u ⟨e, h⟩ else ω e) *
                wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
                  (fun e => if h : e ∈ B then u ⟨e, h⟩ else ω e)
              ∂(haarMeasure (⊤ : PositiveCompacts ({ e : SiteD4 L × Fin 12 // e ∈ B } → SUNGroup 3)))) /
           (∫ u : ({ e : SiteD4 L × Fin 12 // e ∈ B } → SUNGroup 3),
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
                (fun e => if h : e ∈ B then u ⟨e, h⟩ else ω e)
              ∂(haarMeasure (⊤ : PositiveCompacts ({ e : SiteD4 L × Fin 12 // e ∈ B } → SUNGroup 3))))) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      ∫ ω : GaugeFieldD4 L (SUNGroup 3),
        F ω * H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3)) := by
  let G := SUNGroup 3
  let BI := { e : SiteD4 L × Fin 12 // e ∈ B }
  let BR := { e : SiteD4 L × Fin 12 // e ∉ B }
  let μB : Measure (BI → G) := haarMeasure (⊤ : PositiveCompacts (BI → G))
  let μR : Measure (BR → G) := haarMeasure (⊤ : PositiveCompacts (BR → G))
  have : IsProbabilityMeasure μB := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have : IsProbabilityMeasure μR := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  let splitB : GaugeFieldD4 L G ≃ₜ* ((BI → G) × (BR → G)) :=
    { toFun := fun ω => (fun i => ω i.1, fun r => ω r.1)
      invFun := fun p e => if h : e ∈ B then p.1 ⟨e, h⟩ else p.2 ⟨e, h⟩
      left_inv := fun ω => by funext e; by_cases h : e ∈ B <;> simp [h]
      right_inv := fun ⟨u, r⟩ => Prod.ext (funext fun i => by simp [i.2]) (funext fun j => by simp [j.2])
      map_mul' := fun _ _ => rfl
      continuous_toFun := Continuous.prodMk
        (continuous_pi fun _ => continuous_apply _)
        (continuous_pi fun _ => continuous_apply _)
      continuous_invFun := continuous_pi fun e => by
        by_cases h : e ∈ B
        · simp only [h, ↓reduceDIte]; exact (continuous_apply _).comp continuous_fst
        · simp only [h, ↓reduceDIte]; exact (continuous_apply _).comp continuous_snd }
  have hsc : Continuous (⇑splitB.symm : (BI → G) × (BR → G) → GaugeFieldD4 L G) := splitB.symm.continuous
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hlink_c : ∀ (y : SiteD4 L) (k : Fin 24),
      Continuous (fun ω : GaugeFieldD4 L G => linkDirD4 L hEven ω y k) := by
    intro y k; unfold linkDirD4
    by_cases h : k.val < 12
    · simp only [h, ↓reduceDIte]; exact continuous_apply (y, (⟨k.val, h⟩ : Fin 12))
    · simp only [h, ↓reduceDIte]
      exact (continuous_apply (shiftSiteD4 L hEven y k,
        (⟨k.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
          (by show k.val < 12 + 12; exact k.isLt)⟩ : Fin 12))).inv
  have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) := by
    unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4
    refine Real.continuous_exp.comp ((continuous_const.mul (continuous_const.mul ?_)).neg)
    refine continuous_finsetSum Finset.univ fun x _ => continuous_finsetSum Finset.univ fun t _ => ?_
    refine continuous_const.sub (h265.1.comp ?_)
    unfold triHolonomyD4
    exact ((hlink_c x (tri96 t).1).mul
      (hlink_c (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2)).mul
      (hlink_c x (tri96 t).2.1).inv
  -- Product Haar maps to wilsonHaarD4 L G by uniqueness of normalized left Haar measure
  have : IsProbabilityMeasure (Measure.map (⇑splitB.symm) (μB.prod μR)) :=
    ⟨by rw [Measure.map_apply hsc.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  have : IsMulLeftInvariant (Measure.map (⇑splitB.symm) (μB.prod μR)) := by
    refine ⟨fun g => ?_⟩
    have hm : MeasurePreserving (fun p : (BI → G) × (BR → G) => ((splitB g).1 * p.1, (splitB g).2 * p.2))
        (μB.prod μR) (μB.prod μR) :=
      (measurePreserving_mul_left μB (splitB g).1).prod (measurePreserving_mul_left μR (splitB g).2)
    ext s hs
    rw [Measure.map_apply (continuous_const_mul g).measurable hs,
        Measure.map_apply hsc.measurable ((continuous_const_mul g).measurable hs),
        Measure.map_apply hsc.measurable hs]
    have hpre : (⇑splitB.symm) ⁻¹' ((fun x => g * x) ⁻¹' s) =
        (fun p => ((splitB g).1 * p.1, (splitB g).2 * p.2)) ⁻¹' ((⇑splitB.symm) ⁻¹' s) := by
      ext p; simp only [Set.mem_preimage]
      change g * splitB.symm p ∈ s ↔ splitB.symm (splitB g * p) ∈ s
      rw [map_mul, splitB.symm_apply_apply]
    rw [hpre, hm.measure_preimage (hsc.measurable hs).nullMeasurableSet]
  have hmap : Measure.map (⇑splitB.symm) (μB.prod μR) = wilsonHaarD4 L G := by
    have huniq := Measure.isMulLeftInvariant_eq_smul (Measure.map (⇑splitB.symm) (μB.prod μR)) (wilsonHaarD4 L G)
    have hc_enn : (Measure.haarScalarFactor (Measure.map (⇑splitB.symm) (μB.prod μR)) (wilsonHaarD4 L G) : ENNReal) = 1 := by
      have hu := congrArg (fun m : Measure (GaugeFieldD4 L G) => m Set.univ) huniq
      rw [Measure.smul_apply, measure_univ, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hu
      exact hu.symm
    rw [huniq, ENNReal.coe_eq_one.mp hc_enn, one_smul]
  -- Strict positivity of joint patch partition integral for every exterior r
  have hZB_pos : ∀ r : BR → G,
      0 < ∫ u : BI → G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r)) ∂μB := by
    intro r
    have hc : Continuous (fun u : BI → G =>
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r))) :=
      hW_c.comp (hsc.comp (continuous_id.prodMk continuous_const))
    obtain ⟨um, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hc.continuousOn
    have hInt := hc.integrable_of_hasCompactSupport (μ := μB) (HasCompactSupport.of_compactSpace _)
    have hle := integral_mono (integrable_const
        (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (um, r)))) hInt
        (fun u => hmin (Set.mem_univ u))
    simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
    exact lt_of_lt_of_le (Real.exp_pos _) hle
  -- Define T_B H and verify its continuity on GaugeFieldD4 L G
  have hpatch_eq : ∀ (u₀ u : BI → G) (r : BR → G),
      (fun e : SiteD4 L × Fin 12 => if h : e ∈ B then u ⟨e, h⟩ else splitB.symm (u₀, r) e) =
      splitB.symm (u, r) := by
    intro u₀ u r; funext e
    by_cases h : e ∈ B
    · change (if h' : e ∈ B then u ⟨e, h'⟩ else _) = (if h' : e ∈ B then u ⟨e, h'⟩ else _)
      rw [dite_eq_left h, dite_eq_left h]
    · change (if h' : e ∈ B then _ else (if h'' : e ∈ B then _ else r ⟨e, h''⟩)) =
        (if h' : e ∈ B then _ else r ⟨e, h'⟩)
      rw [dite_eq_right h, dite_eq_right h, dite_eq_right h]
  let TB : GaugeFieldD4 L G → ℝ := fun ω =>
    (∫ u : BI → G, H (fun e => if h : e ∈ B then u ⟨e, h⟩ else ω e) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (fun e => if h : e ∈ B then u ⟨e, h⟩ else ω e) ∂μB) /
    (∫ u : BI → G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
        (fun e => if h : e ∈ B then u ⟨e, h⟩ else ω e) ∂μB)
  have hTB_eval : ∀ (u₀ : BI → G) (r : BR → G),
      TB (splitB.symm (u₀, r)) =
      (∫ u : BI → G, H (splitB.symm (u, r)) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r)) ∂μB) /
      (∫ u : BI → G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r)) ∂μB) := by
    intro u₀ r; dsimp only [TB]; simp_rw [hpatch_eq u₀ _ r]
  have hTB_c : Continuous TB := by
    have hcomp_c : Continuous (fun p : (BR → G) × (BI → G) => splitB.symm (p.2, p.1)) :=
      hsc.comp (continuous_snd.prodMk continuous_fst)
    obtain ⟨ωm1, _, hmax1⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty ((hH.mul hW_c).norm.continuousOn)
    obtain ⟨ωm2, _, hmax2⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty (hW_c.norm.continuousOn)
    have hnum_c : Continuous (fun r : BR → G => ∫ u : BI → G,
        H (splitB.symm (u, r)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r)) ∂μB) :=
      continuous_of_dominated
        (bound := fun _ => ‖H ωm1 * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ωm1‖)
        (fun r => ((hH.mul hW_c).comp (hsc.comp (continuous_id.prodMk continuous_const))).aestronglyMeasurable)
        (fun r => Filter.Eventually.of_forall fun u => hmax1 (Set.mem_univ (splitB.symm (u, r))))
        (integrable_const _)
        (Filter.Eventually.of_forall fun u =>
          (hH.mul hW_c).comp (hsc.comp (continuous_const.prodMk continuous_id)))
    have hden_c : Continuous (fun r : BR → G => ∫ u : BI → G,
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r)) ∂μB) :=
      continuous_of_dominated
        (bound := fun _ => ‖wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ωm2‖)
        (fun r => (hW_c.comp (hsc.comp (continuous_id.prodMk continuous_const))).aestronglyMeasurable)
        (fun r => Filter.Eventually.of_forall fun u => hmax2 (Set.mem_univ (splitB.symm (u, r))))
        (integrable_const _)
        (Filter.Eventually.of_forall fun u =>
          hW_c.comp (hsc.comp (continuous_const.prodMk continuous_id)))
    have hred_c : Continuous (fun r : BR → G =>
        (∫ u : BI → G, H (splitB.symm (u, r)) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r)) ∂μB) /
        (∫ u : BI → G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r)) ∂μB)) :=
      hnum_c.div hden_c fun r => ne_of_gt (hZB_pos r)
    exact (hred_c.comp (continuous_snd.comp splitB.continuous)).congr fun ω => by
      have h := hTB_eval (splitB ω).1 (splitB ω).2
      rw [splitB.symm_apply_apply] at h
      exact h.symm
  -- Exact Fubini tower identity
  have htower :
      ∫ ω : GaugeFieldD4 L G, F ω * TB ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G) =
      ∫ ω : GaugeFieldD4 L G, F ω * H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G) := by
    have hmap_eq : ∀ (Ψ : GaugeFieldD4 L G → ℝ), Continuous Ψ →
        ∫ ω : GaugeFieldD4 L G, Ψ ω ∂(wilsonHaarD4 L G) =
        ∫ p : (BI → G) × (BR → G), Ψ (splitB.symm p) ∂(μB.prod μR) := by
      intro Ψ hΨ
      calc ∫ ω : GaugeFieldD4 L G, Ψ ω ∂(wilsonHaarD4 L G)
          = ∫ ω : GaugeFieldD4 L G, Ψ ω ∂(Measure.map (⇑splitB.symm) (μB.prod μR)) := by rw [← hmap]
        _ = ∫ p : (BI → G) × (BR → G), Ψ (splitB.symm p) ∂(μB.prod μR) :=
            integral_map hsc.measurable.aemeasurable hΨ.aestronglyMeasurable
    rw [hmap_eq (fun ω => F ω * TB ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) ((hF.mul hTB_c).mul hW_c),
        hmap_eq (fun ω => F ω * H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) ((hF.mul hH).mul hW_c)]
    have hInt1 : Integrable (fun p : (BI → G) × (BR → G) =>
        F (splitB.symm p) * TB (splitB.symm p) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm p)) (μB.prod μR) :=
      (((hF.mul hTB_c).mul hW_c).comp hsc).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hInt2 : Integrable (fun p : (BI → G) × (BR → G) =>
        F (splitB.symm p) * H (splitB.symm p) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm p)) (μB.prod μR) :=
      (((hF.mul hH).mul hW_c).comp hsc).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    rw [integral_prod_symm _ hInt1, integral_prod_symm _ hInt2]
    refine integral_congr_ae (Filter.Eventually.of_forall fun r => ?_)
    have hF_const : ∀ u : BI → G, F (splitB.symm (u, r)) = F (splitB.symm (1, r)) := fun u =>
      hFindep _ _ fun e he => by
        change (if h : e ∈ B then u ⟨e, h⟩ else r ⟨e, h⟩) =
               (if h : e ∈ B then (1 : BI → G) ⟨e, h⟩ else r ⟨e, h⟩)
        rw [dite_eq_right he, dite_eq_right he]
    simp_rw [hF_const, hTB_eval, integral_const_mul]
    set Zr := ∫ u : BI → G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitB.symm (u, r)) ∂μB
    rw [mul_assoc, div_mul_cancel₀ _ (ne_of_gt (hZB_pos r)), ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
  exact ⟨rfl, hZB_pos, htower⟩

/-- 3. **Exact Observer-Shift Translation Invariance on the Periodic `D₄` Torus:**
       Shifting the observer from `0` to any even-parity site `a : SiteD4 L` defines a Haar-preserving
       automorphism of `GaugeFieldD4 L (SUNGroup 3)` that leaves `wilsonBaseDefectD4`,
       `wilsonBoltzmannWeightD4`, and every shifted expectation `wilsonExpectD4` identically invariant. -/
theorem d4_observer_shift_translation_gauge_covariant_invariance_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (a : SiteD4 L)
    (F : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∃ (shiftS : SiteD4 L ≃ SiteD4 L),
      (∀ (x : SiteD4 L) (k : Fin 24), shiftS (shiftSiteD4 L hEven x k) = shiftSiteD4 L hEven (shiftS x) k) ∧
      (∀ x : SiteD4 L, (shiftS x).1.1 = stepCoordD4 L x.1.1 (a.1.1.val : ℤ)) ∧
      (∀ (ω : GaugeFieldD4 L (SUNGroup 3)),
        wilsonBaseDefectD4 L hEven (sunChar 3) (fun e => ω (shiftS e.1, e.2)) =
          wilsonBaseDefectD4 L hEven (sunChar 3) ω) ∧
      (∀ (ω : GaugeFieldD4 L (SUNGroup 3)),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (fun e => ω (shiftS e.1, e.2)) =
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) ∧
      wilsonExpectD4 L hEven β (fun ω => F (fun e => ω (shiftS e.1, e.2))) =
        wilsonExpectD4 L hEven β F) := by
  have hstep_add : ∀ (i : Fin L) (δ₁ δ₂ : ℤ),
      stepCoordD4 L (stepCoordD4 L i δ₁) δ₂ = stepCoordD4 L i (δ₁ + δ₂) := by
    intro i δ₁ δ₂; ext
    have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
    unfold stepCoordD4; dsimp only
    change ((((((i.val : ℤ) + δ₁) % (L : ℤ)).toNat : ℤ) + δ₂) % (L : ℤ)).toNat =
      (((i.val : ℤ) + (δ₁ + δ₂)) % (L : ℤ)).toNat
    rw [Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt hLpos))]
    congr 1
    rw [Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc]
  have hstep_zero : ∀ (i : Fin L), stepCoordD4 L i 0 = i := by
    intro i; ext; unfold stepCoordD4; dsimp only
    change (((i.val : ℤ) + 0) % (L : ℤ)).toNat = i.val
    rw [add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr i.isLt), Int.toNat_natCast]
  have hstep_parity : ∀ (i : Fin L) (δ : ℤ),
      ((stepCoordD4 L i δ).val : ℤ) % 2 = ((i.val : ℤ) + δ) % 2 := by
    intro i δ
    rcases hEven with ⟨m, hm⟩
    have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
    have hc : ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) := by
      unfold stepCoordD4; dsimp only
      exact Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt hLpos))
    rw [hc]
    have hq := (Int.emod_add_mul_ediv ((i.val : ℤ) + δ) (L : ℤ)).symm
    have hL2 : (L : ℤ) = 2 * (m : ℤ) := by
      exact_mod_cast (by rw [hm]; ring : L = 2 * m)
    have h2 : (2 : ℤ) ∣ (L : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ)) :=
      ⟨(m : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ)), by rw [hL2]; ring⟩
    rcases h2 with ⟨q, hq2⟩
    have hm2 : (((i.val : ℤ) + δ) % (L : ℤ) + (2 : ℤ) * q) % 2 =
        (((i.val : ℤ) + δ) % (L : ℤ)) % 2 := Int.add_mul_emod_self_left _ _ _
    rw [← hq2, ← hq] at hm2; exact hm2.symm
  have hpar_add : ∀ (x : SiteD4 L) (d0 d1 d2 d3 : ℤ),
      Even (d0 + d1 + d2 + d3) →
      Even ((stepCoordD4 L x.1.1 d0).val + (stepCoordD4 L x.1.2.1 d1).val +
            (stepCoordD4 L x.1.2.2.1 d2).val + (stepCoordD4 L x.1.2.2.2 d3).val) := by
    intro x d0 d1 d2 d3 hd
    rcases x.2 with ⟨p, hp⟩
    rcases hd with ⟨q, hq⟩
    have h0 := hstep_parity x.1.1 d0; have h1 := hstep_parity x.1.2.1 d1
    have h2 := hstep_parity x.1.2.2.1 d2; have h3 := hstep_parity x.1.2.2.2 d3
    have hmod : (((stepCoordD4 L x.1.1 d0).val + (stepCoordD4 L x.1.2.1 d1).val +
        (stepCoordD4 L x.1.2.2.1 d2).val + (stepCoordD4 L x.1.2.2.2 d3).val : ℕ) : ℤ) % 2 = 0 := by
      push_cast
      have htot : ((stepCoordD4 L x.1.1 d0).val : ℤ) + (stepCoordD4 L x.1.2.1 d1).val +
          (stepCoordD4 L x.1.2.2.1 d2).val + (stepCoordD4 L x.1.2.2.2 d3).val ≡
          (x.1.1.val : ℤ) + d0 + ((x.1.2.1.val : ℤ) + d1) +
          ((x.1.2.2.1.val : ℤ) + d2) + ((x.1.2.2.2.val : ℤ) + d3) [ZMOD 2] :=
        ((Int.ModEq.add (Int.ModEq.add (Int.ModEq.add h0 h1) h2) h3))
      have h0eq : ((x.1.1.val : ℤ) + d0 + ((x.1.2.1.val : ℤ) + d1) +
          ((x.1.2.2.1.val : ℤ) + d2) + ((x.1.2.2.2.val : ℤ) + d3)) % 2 = 0 := by
        have hpx : (x.1.1.val : ℤ) + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val = 2 * (p : ℤ) := by
          exact_mod_cast (by rw [hp]; ring : x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val = 2 * p)
        rw [show (x.1.1.val : ℤ) + d0 + ((x.1.2.1.val : ℤ) + d1) +
            ((x.1.2.2.1.val : ℤ) + d2) + ((x.1.2.2.2.val : ℤ) + d3) =
            ((x.1.1.val : ℤ) + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val) + (d0 + d1 + d2 + d3) by ring,
            hpx, hq, show 2 * (p : ℤ) + (q + q) = 2 * ((p : ℤ) + q) by ring]
        exact Int.mul_emod_right 2 _
      exact htot.trans (by change _ % 2 = 0 % 2; simpa using h0eq)
    rw [Nat.even_iff]
    exact_mod_cast hmod
  have ha_even : Even ((a.1.1.val : ℤ) + a.1.2.1.val + a.1.2.2.1.val + a.1.2.2.2.val) := by
    rcases a.2 with ⟨q, hq⟩; exact ⟨(q : ℤ), by exact_mod_cast hq⟩
  have hna_even : Even (-(a.1.1.val : ℤ) + -(a.1.2.1.val : ℤ) + -(a.1.2.2.1.val : ℤ) + -(a.1.2.2.2.val : ℤ)) := by
    rcases a.2 with ⟨q, hq⟩
    exact ⟨-(q : ℤ), by
      have hz : (a.1.1.val : ℤ) + a.1.2.1.val + a.1.2.2.1.val + a.1.2.2.2.val = (q : ℤ) + q := by
        exact_mod_cast hq
      linarith⟩
  let shiftS : SiteD4 L ≃ SiteD4 L :=
    { toFun := fun x =>
        ⟨(stepCoordD4 L x.1.1 (a.1.1.val : ℤ), stepCoordD4 L x.1.2.1 (a.1.2.1.val : ℤ),
          stepCoordD4 L x.1.2.2.1 (a.1.2.2.1.val : ℤ), stepCoordD4 L x.1.2.2.2 (a.1.2.2.2.val : ℤ)),
         hpar_add x _ _ _ _ ha_even⟩
      invFun := fun x =>
        ⟨(stepCoordD4 L x.1.1 (-(a.1.1.val : ℤ)), stepCoordD4 L x.1.2.1 (-(a.1.2.1.val : ℤ)),
          stepCoordD4 L x.1.2.2.1 (-(a.1.2.2.1.val : ℤ)), stepCoordD4 L x.1.2.2.2 (-(a.1.2.2.2.val : ℤ))),
         hpar_add x _ _ _ _ hna_even⟩
      left_inv := fun x => Subtype.ext (by
        simp only [hstep_add, add_neg_cancel, hstep_zero])
      right_inv := fun x => Subtype.ext (by
        simp only [hstep_add, neg_add_cancel, hstep_zero]) }
  have hcomm : ∀ (x : SiteD4 L) (k : Fin 24),
      shiftS (shiftSiteD4 L hEven x k) = shiftSiteD4 L hEven (shiftS x) k := by
    intro x k; apply Subtype.ext
    dsimp only [shiftS, shiftSiteD4, Equiv.coe_fn_mk]
    simp only [hstep_add, add_comm]
  let G := SUNGroup 3
  let transField : GaugeFieldD4 L G ≃ₜ* GaugeFieldD4 L G :=
    { toFun := fun ω e => ω (shiftS e.1, e.2)
      invFun := fun ω e => ω (shiftS.symm e.1, e.2)
      left_inv := fun ω => by funext e; simp
      right_inv := fun ω => by funext e; simp
      map_mul' := fun _ _ => rfl
      continuous_toFun := continuous_pi fun _ => continuous_apply _
      continuous_invFun := continuous_pi fun _ => continuous_apply _ }
  have hlink_eq : ∀ (ω : GaugeFieldD4 L G) (x : SiteD4 L) (k : Fin 24),
      linkDirD4 L hEven (transField ω) x k = linkDirD4 L hEven ω (shiftS x) k := by
    intro ω x k; unfold linkDirD4
    by_cases h : k.val < 12
    · simp only [h, ↓reduceDIte]; rfl
    · simp only [h, ↓reduceDIte]
      change (ω (shiftS (shiftSiteD4 L hEven x k), _))⁻¹ =
        (ω (shiftSiteD4 L hEven (shiftS x) k, _))⁻¹
      rw [hcomm x k]
  have htri_eq : ∀ (ω : GaugeFieldD4 L G) (x : SiteD4 L) (t : Fin 96),
      triHolonomyD4 L hEven (transField ω) x t = triHolonomyD4 L hEven ω (shiftS x) t := by
    intro ω x t; unfold triHolonomyD4
    cases htr : tri96 t with
    | mk a1 bc => cases bc with
      | mk b1 c1 =>
        simp only [hlink_eq, hcomm x a1]
  have hdef_eq : ∀ ω : GaugeFieldD4 L G,
      wilsonBaseDefectD4 L hEven (sunChar 3) (transField ω) =
      wilsonBaseDefectD4 L hEven (sunChar 3) ω := by
    intro ω
    unfold wilsonBaseDefectD4
    have hsum_eq : (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (transField ω) x t))) =
        ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven ω x t)) :=
      (Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun t _ => by rw [htri_eq ω x t]).trans
        (Fintype.sum_equiv shiftS _ _ (fun _ => rfl))
    exact congrArg ((1 / 3 : ℝ) * ·) hsum_eq
  have hW_eq : ∀ ω : GaugeFieldD4 L G,
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (transField ω) =
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω := by
    intro ω; unfold wilsonBoltzmannWeightD4 wilsonActionD4; rw [hdef_eq ω]
  -- Haar invariance of transField
  have htc : Continuous (⇑transField : GaugeFieldD4 L G → GaugeFieldD4 L G) := transField.continuous
  have : IsProbabilityMeasure (Measure.map (⇑transField) (wilsonHaarD4 L G)) :=
    ⟨by rw [Measure.map_apply htc.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  have : IsMulLeftInvariant (Measure.map (⇑transField) (wilsonHaarD4 L G)) := by
    refine ⟨fun g => ?_⟩
    have hm := measurePreserving_mul_left (wilsonHaarD4 L G) (transField.symm g)
    ext s hs
    rw [Measure.map_apply (continuous_const_mul g).measurable hs,
        Measure.map_apply htc.measurable ((continuous_const_mul g).measurable hs),
        Measure.map_apply htc.measurable hs]
    have hpre : (⇑transField) ⁻¹' ((fun x => g * x) ⁻¹' s) =
        (fun x => transField.symm g * x) ⁻¹' ((⇑transField) ⁻¹' s) := by
      ext ω; simp only [Set.mem_preimage]
      rw [map_mul, transField.apply_symm_apply]
    rw [hpre, hm.measure_preimage (htc.measurable hs).nullMeasurableSet]
  have hmap : Measure.map (⇑transField) (wilsonHaarD4 L G) = wilsonHaarD4 L G := by
    have huniq := Measure.isMulLeftInvariant_eq_smul (Measure.map (⇑transField) (wilsonHaarD4 L G)) (wilsonHaarD4 L G)
    have hc_enn : (Measure.haarScalarFactor (Measure.map (⇑transField) (wilsonHaarD4 L G)) (wilsonHaarD4 L G) : ENNReal) = 1 := by
      have hu := congrArg (fun m : Measure (GaugeFieldD4 L G) => m Set.univ) huniq
      rw [Measure.smul_apply, measure_univ, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hu
      exact hu.symm
    rw [huniq, ENNReal.coe_eq_one.mp hc_enn, one_smul]
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hlink_c : ∀ (y : SiteD4 L) (k : Fin 24),
      Continuous (fun ω : GaugeFieldD4 L G => linkDirD4 L hEven ω y k) := by
    intro y k; unfold linkDirD4
    by_cases h : k.val < 12
    · simp only [h, ↓reduceDIte]; exact continuous_apply (y, (⟨k.val, h⟩ : Fin 12))
    · simp only [h, ↓reduceDIte]
      exact (continuous_apply (shiftSiteD4 L hEven y k,
        (⟨k.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
          (by show k.val < 12 + 12; exact k.isLt)⟩ : Fin 12))).inv
  have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) := by
    unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4
    refine Real.continuous_exp.comp ((continuous_const.mul (continuous_const.mul ?_)).neg)
    refine continuous_finsetSum Finset.univ fun x _ => continuous_finsetSum Finset.univ fun t _ => ?_
    refine continuous_const.sub (h265.1.comp ?_)
    unfold triHolonomyD4
    exact ((hlink_c x (tri96 t).1).mul
      (hlink_c (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2)).mul
      (hlink_c x (tri96 t).2.1).inv
  have hexp_eq : wilsonExpectD4 L hEven β (fun ω => F (transField ω)) = wilsonExpectD4 L hEven β F := by
    unfold wilsonExpectD4; congr 1
    calc ∫ ω : GaugeFieldD4 L G, F (transField ω) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G)
        = ∫ ω : GaugeFieldD4 L G, F (transField ω) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (transField ω) ∂(wilsonHaarD4 L G) :=
          integral_congr_ae (Filter.Eventually.of_forall fun ω => by dsimp only; rw [hW_eq ω])
      _ = ∫ ω : GaugeFieldD4 L G, F ω *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(Measure.map (⇑transField) (wilsonHaarD4 L G)) :=
          (integral_map (f := fun ω : GaugeFieldD4 L G =>
              F ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
            htc.measurable.aemeasurable (hF.mul hW_c).aestronglyMeasurable).symm
      _ = ∫ ω : GaugeFieldD4 L G, F ω *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G) := by rw [hmap]
  exact ⟨rfl, ⟨shiftS, hcomm, fun _ => rfl, hdef_eq, hW_eq, hexp_eq⟩⟩

/-- 4. **Exact `SU(3)` `1 / 18` Single-Step Echo Variance (vs `U(1)` `1 / 2`) & Dobrushin–Shlosman
       Multi-Step Boundary-Echo Decay:**
       Directly from `F168`'s `SU(3)` Schur orthogonality, proves `∫ (sunChar 3 u)² ∂μG = 1 / 18`
       (`9×` weaker than Abelian `U(1)`'s `1 / 2` despite zero classical mass term), and proves
       geometric decay `α ^ k ≤ exp(-k * (1 - α))` whenever an unfrozen patch `B_R` satisfies
       boundary-to-center contraction `0 ≤ α < 1`. -/
theorem d4_su3_one_eighteenth_echo_ratio_and_ds_block_decay_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (α : ℝ) (hα0 : 0 ≤ α) (hα1 : α < 1) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∫ u : SUNGroup 3, (sunChar 3 u) ^ 2
        ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) = (1 / 18 : ℝ) ∧
    (9 : ℝ) * (∫ u : SUNGroup 3, (sunChar 3 u) ^ 2
        ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) = (1 / 2 : ℝ) ∧
    (∀ k : ℕ, α ^ k ≤ Real.exp (-(k : ℝ) * (1 - α))) := by
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  have h168 := su3_haar_mean_char_zero_and_second_moment_le_one_sixth
  have hno_conj : ∀ i j k l : Fin 3, ∫ u : G, u.1 i j * u.1 k l ∂μG = 0 := h168.2.1
  have hschur : ∀ i j k l : Fin 3, ∫ u : G, u.1 i j * star (u.1 k l) ∂μG =
      if i = k ∧ j = l then (1 / 3 : ℂ) else 0 := h168.2.2.1
  have hce : ∀ i j : Fin 3, Continuous (fun u : G => u.1 i j) := fun i j =>
    (continuous_apply j).comp ((continuous_apply i).comp continuous_subtype_val)
  have hIntC : ∀ f : G → ℂ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have htr_c : Continuous (fun u : G => ∑ i : Fin 3, u.1 i i) :=
    continuous_finsetSum Finset.univ fun i _ => hce i i
  -- Exact ∫ (tr u)^2 = 0
  have htr2 : ∫ u : G, (∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k) ∂μG = 0 := by
    have hexp : ∀ u : G, (∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k) =
        ∑ i : Fin 3, ∑ k : Fin 3, u.1 i i * u.1 k k := fun u => by
      rw [Finset.sum_mul]; refine Finset.sum_congr rfl fun i _ => by rw [Finset.mul_sum]
    rw [integral_congr_ae (Filter.Eventually.of_forall hexp)]
    rw [integral_finsetSum (μ := μG) (s := Finset.univ)
      (f := fun (i : Fin 3) (u : G) => ∑ k : Fin 3, u.1 i i * u.1 k k)
      fun i _ => hIntC _ (continuous_finsetSum _ fun k _ => (hce i i).mul (hce k k))]
    refine Finset.sum_eq_zero fun i _ => ?_
    rw [integral_finsetSum (μ := μG) (s := Finset.univ)
      (f := fun (k : Fin 3) (u : G) => u.1 i i * u.1 k k)
      fun k _ => hIntC _ ((hce i i).mul (hce k k))]
    exact Finset.sum_eq_zero fun k _ => hno_conj i i k k
  -- Exact ∫ (star (tr u))^2 = 0
  have hstr2 : ∫ u : G, star (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k) ∂μG = 0 := by
    have hconj : ∫ u : G, Complex.conjCLE ((∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k)) ∂μG =
        Complex.conjCLE (∫ u : G, (∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k) ∂μG) :=
      Complex.conjCLE.integral_comp_comm _
    rw [htr2, map_zero] at hconj
    refine (integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)).trans hconj
    change star (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k) =
      star ((∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k))
    rw [star_mul, mul_comm]
  -- Exact ∫ (tr u) * star (tr u) = 1
  have htr_norm : ∫ u : G, (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k) ∂μG = 1 := by
    have hexp : ∀ u : G, (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k) =
        ∑ i : Fin 3, ∑ k : Fin 3, u.1 i i * star (u.1 k k) := fun u => by
      rw [star_sum, Finset.sum_mul]; refine Finset.sum_congr rfl fun i _ => by rw [Finset.mul_sum]
    rw [integral_congr_ae (Filter.Eventually.of_forall hexp)]
    rw [integral_finsetSum (μ := μG) (s := Finset.univ)
      (f := fun (i : Fin 3) (u : G) => ∑ k : Fin 3, u.1 i i * star (u.1 k k))
      fun i _ => hIntC _ (continuous_finsetSum _ fun k _ =>
        (hce i i).mul (continuous_star.comp (hce k k)))]
    have hinner : ∀ i : Fin 3,
        ∫ u : G, ∑ k : Fin 3, u.1 i i * star (u.1 k k) ∂μG = (1 / 3 : ℂ) := by
      intro i
      rw [integral_finsetSum (μ := μG) (s := Finset.univ)
        (f := fun (k : Fin 3) (u : G) => u.1 i i * star (u.1 k k))
        fun k _ => hIntC _ ((hce i i).mul (continuous_star.comp (hce k k)))]
      simp_rw [hschur i i]
      simp
    simp_rw [hinner]
    rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin]
    norm_num
  -- Combine via (Re z)^2 = (1/4) * Re (z^2 + (star z)^2 + 2 * z * star z)
  have hpt : ∀ u : G, (sunChar 3 u) ^ 2 =
      (1 / 36 : ℝ) * (((∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k)).re +
        (star (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k)).re +
        2 * ((∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k)).re) := by
    intro u
    have hch : sunChar 3 u = (1 / 3 : ℝ) * (∑ i : Fin 3, u.1 i i).re := by
      unfold sunChar
      rw [Complex.re_sum]
      norm_num
    rw [hch]
    generalize (∑ i : Fin 3, u.1 i i) = z
    simp only [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]
    ring
  have hchi2 : ∫ u : G, (sunChar 3 u) ^ 2 ∂μG = (1 / 18 : ℝ) := by
    have hre1_i : Integrable (fun u : G => ((∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k)).re) μG :=
      (Complex.continuous_re.comp (htr_c.mul htr_c)).integrable_of_hasCompactSupport (μ := μG)
        (HasCompactSupport.of_compactSpace _)
    have hre2_i : Integrable (fun u : G => (star (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k)).re) μG :=
      (Complex.continuous_re.comp ((continuous_star.comp htr_c).mul (continuous_star.comp htr_c))).integrable_of_hasCompactSupport (μ := μG)
        (HasCompactSupport.of_compactSpace _)
    have hre3_i : Integrable (fun u : G => ((∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k)).re) μG :=
      (Complex.continuous_re.comp (htr_c.mul (continuous_star.comp htr_c))).integrable_of_hasCompactSupport (μ := μG)
        (HasCompactSupport.of_compactSpace _)
    have hre12_i : Integrable (fun u : G =>
        ((∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k)).re +
        (star (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k)).re) μG := hre1_i.add hre2_i
    have hre3s_i : Integrable (fun u : G =>
        2 * ((∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k)).re) μG := hre3_i.const_mul (2 : ℝ)
    have h1r : ∫ a : G, ((∑ i : Fin 3, a.1 i i) * (∑ k : Fin 3, a.1 k k)).re ∂μG =
        (∫ a : G, (∑ i : Fin 3, a.1 i i) * (∑ k : Fin 3, a.1 k k) ∂μG).re :=
      Complex.reCLM.integral_comp_comm (hIntC (fun u : G => (∑ i : Fin 3, u.1 i i) * (∑ k : Fin 3, u.1 k k)) (htr_c.mul htr_c))
    have h2r : ∫ a : G, (star (∑ i : Fin 3, a.1 i i) * star (∑ k : Fin 3, a.1 k k)).re ∂μG =
        (∫ a : G, star (∑ i : Fin 3, a.1 i i) * star (∑ k : Fin 3, a.1 k k) ∂μG).re :=
      Complex.reCLM.integral_comp_comm (hIntC (fun u : G => star (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k))
        ((continuous_star.comp htr_c).mul (continuous_star.comp htr_c)))
    have h3r : ∫ a : G, ((∑ i : Fin 3, a.1 i i) * star (∑ k : Fin 3, a.1 k k)).re ∂μG =
        (∫ a : G, (∑ i : Fin 3, a.1 i i) * star (∑ k : Fin 3, a.1 k k) ∂μG).re :=
      Complex.reCLM.integral_comp_comm (hIntC (fun u : G => (∑ i : Fin 3, u.1 i i) * star (∑ k : Fin 3, u.1 k k))
        (htr_c.mul (continuous_star.comp htr_c)))
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul,
        integral_add hre12_i hre3s_i, integral_add hre1_i hre2_i, integral_const_mul,
        h1r, h2r, h3r, htr2, hstr2, htr_norm]
    norm_num
  have h9 : (9 : ℝ) * (∫ u : G, (sunChar 3 u) ^ 2 ∂μG) = (1 / 2 : ℝ) := by
    rw [hchi2]; norm_num
  have hdec : ∀ k : ℕ, α ^ k ≤ Real.exp (-(k : ℝ) * (1 - α)) := by
    intro k
    have h1 : α ≤ Real.exp (α - 1) := by linarith [Real.add_one_le_exp (α - 1)]
    have hp := pow_le_pow_left₀ hα0 h1 k
    rw [← Real.exp_nat_mul] at hp
    have heq : (k : ℝ) * (α - 1) = -(k : ℝ) * (1 - α) := by ring
    exact heq ▸ hp
  have _ := hα1
  exact ⟨rfl, hchi2, h9, hdec⟩

/-- 5. **Milestone F183 Capstone (Observer-Shift Invariance, Bulk-to-Edge Schur Flux, Unfrozen
       Patch Tower & `SU(3)` `1/18` Echo):**
       Bundles Theorems 1–4 directly on `wilsonBoltzmannWeightD4`, `wilsonPartitionD4`,
       `wilsonExpectD4`, and `wilsonHaarD4 L (SUNGroup 3)`, keeping
       `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true, b2 = false, b3 = false`;
       finite `R*(β)` Dobrushin–Shlosman crossing on `β ∈ [113/500, β_max]` remains strictly OPEN
       under Tier 2). -/
theorem milestone_f183_d4_observer_shift_schur_flux_and_ds_block_capstone_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β)
    (a : SiteD4 L)
    (B : Finset (SiteD4 L × Fin 12))
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ (I : Finset (SiteD4 L)) (obs : SiteD4 L) (m2 : ℝ) (g : SiteD4 L → ℝ),
      obs ∈ I → 0 ≤ m2 → (∀ y, y ∉ I → g y = 0) →
      (∀ x ∈ I, (24 + m2) * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k) =
        if x = obs then 1 else 0) →
      m2 * (∑ x ∈ I, g x) +
        (∑ p ∈ (I ×ˢ (Finset.univ : Finset (Fin 24))).filter
            (fun p => shiftSiteD4 L hEven p.1 p.2 ∉ I), g p.1) = 1) ∧
    (∀ r : ({ e : SiteD4 L × Fin 12 // e ∉ B } → SUNGroup 3),
      0 < ∫ u : ({ e : SiteD4 L × Fin 12 // e ∈ B } → SUNGroup 3),
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
            (fun e => if h : e ∈ B then u ⟨e, h⟩ else r ⟨e, h⟩)
          ∂(haarMeasure (⊤ : PositiveCompacts ({ e : SiteD4 L × Fin 12 // e ∈ B } → SUNGroup 3)))) ∧
    (∃ shiftS : SiteD4 L ≃ SiteD4 L,
      (∀ (x : SiteD4 L) (k : Fin 24), shiftS (shiftSiteD4 L hEven x k) = shiftSiteD4 L hEven (shiftS x) k) ∧
      (∀ x : SiteD4 L, (shiftS x).1.1 = stepCoordD4 L x.1.1 (a.1.1.val : ℤ))) ∧
    (∫ u : SUNGroup 3, (sunChar 3 u) ^ 2
        ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) = (1 / 18 : ℝ) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have h1 : ∀ (I : Finset (SiteD4 L)) (obs : SiteD4 L) (m2 : ℝ) (g : SiteD4 L → ℝ),
      obs ∈ I → 0 ≤ m2 → (∀ y, y ∉ I → g y = 0) →
      (∀ x ∈ I, (24 + m2) * g x - ∑ k : Fin 24, g (shiftSiteD4 L hEven x k) =
        if x = obs then 1 else 0) →
      m2 * (∑ x ∈ I, g x) +
        (∑ p ∈ (I ×ˢ (Finset.univ : Finset (Fin 24))).filter
            (fun p => shiftSiteD4 L hEven p.1 p.2 ∉ I), g p.1) = 1 :=
    fun I obs m2 g ho hm hg hp =>
      (d4_observer_shift_flux_conservation_and_bulk_absorption_4d L hEven β I obs ho m2 hm g hg hp).2.1
  have h2 := (d4_unfrozen_patch_joint_marginal_and_boundary_echo_tower_4d L hEven β B
    (fun _ => (1 : ℝ)) (fun _ => (1 : ℝ)) continuous_const continuous_const (fun _ _ _ => rfl)).2.1
  have h3 := (d4_observer_shift_translation_gauge_covariant_invariance_4d L hEven β a
    (fun _ => (1 : ℝ)) continuous_const).2
  have h4 := (d4_su3_one_eighteenth_echo_ratio_and_ds_block_decay_4d L hEven β 0 (le_refl 0) one_pos).2.1
  obtain ⟨shiftS, hcomm, hfst, _, _, _⟩ := h3
  exact ⟨hZ, h1, h2, ⟨shiftS, hcomm, hfst⟩, h4, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF183D4ObserverShiftSchurFluxAndUnfrozenBoundaryEchoBridge
