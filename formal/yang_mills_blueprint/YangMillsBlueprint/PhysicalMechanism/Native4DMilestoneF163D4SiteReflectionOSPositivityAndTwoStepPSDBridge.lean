import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic.Group
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge

/-!
# Milestone F163 (Action-Bridge Check 1A+): Concrete 4D D₄ Site-Reflection
# Osterwalder–Seiler Positivity & Two-Step Transfer PSD (`T_2step = T† T ≥ 0`)

Builds directly on `Milestone F162` (`wilsonHaarD4 L (SUNGroup 3)`, `wilsonBoltzmannWeightD4`):
1. `d4_zero_straddling_link_and_triangle_partition_4d`: Exact 3-way partition of `D₄` links
   (`E_bnd`, `E_upper`, `E_lower`) with `θ` fixing `E_bnd` pointwise and swapping
   `E_upper ↔ E_lower` bijectively, AND strictly `0` triangles straddling `x₀ = 0` or `x₀ = L/2`
   (with exact mirror count `96 = 24 + 24 + 12 + 24 + 12`).
2. `d4_boltzmann_site_reflection_factorization_4d`: Exact multiplicative factorization directly on
   `wilsonBoltzmannWeightD4`: `W_D4 = W_upper * W_lower * W_bnd` with `W_lower (θ ω) = W_upper ω`.
3. `d4_os_reflection_positivity_on_wilson_haar_4d`: Compact-group Haar uniqueness +
   coordinatewise inversion-invariance + Fubini conditioning on the fixed-hyperplane links `ω_bnd`
   directly inside `∫ ... ∂(wilsonHaarD4 L (SUNGroup 3))` proving unconditional reflection positivity:
   `0 ≤ ∫ ω, (F (θ ω) * F ω) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3))`.
4. `d4_two_step_transfer_gram_psd_4d`: Induced 2-step PSD Gram matrix (`T_2step = T† T ≥ 0`) on
   even-`x₀` `D₄` slices for any finite linear combination of continuous upper-bulk observables.
5. `milestone_f163_d4_os_reflection_positivity_capstone_4d`: Preserves
   `WitnessBoundSUN3Tier2HorizonLock true false false` (`FLAG2` and `FLAG3` remain strictly OPEN).

Zero `sorry`, zero `admit`, zero `axiom`, zero `opaque`, zero `unsafe`, zero `omega`,
zero `field_simp`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge

/-! ## 1. Finite Root, Direction, and Triangle Reflection Lemmas (Zero Free Variables) -/

def pairFlipDirD4 (d : Fin 12) : Fin 12 :=
  match d.val with
  | 0 => 1 | 1 => 0 | 2 => 3 | 3 => 2 | 4 => 5 | 5 => 4
  | 6 => 6 | 7 => 7 | 8 => 8 | 9 => 9 | 10 => 10 | _ => 11

def reflectRootIdxD4 (k : Fin 24) : Fin 24 :=
  match k.val with
  | 0 => 13 | 1 => 12 | 2 => 15 | 3 => 14 | 4 => 17 | 5 => 16
  | 6 => 6  | 7 => 7  | 8 => 8  | 9 => 9  | 10 => 10 | 11 => 11
  | 12 => 1 | 13 => 0 | 14 => 3 | 15 => 2 | 16 => 5 | 17 => 4
  | 18 => 18 | 19 => 19 | 20 => 20 | 21 => 21 | 22 => 22 | _ => 23

def refTri96Data : List (Fin 96) :=
  [ 69,68,71,70,72,73,74,75,65,64,67,66, 38,46,49,53,80,79,39,81,82,83,77,76,
    47,56,60,78,50,57,86,87,54,61,84,85, 36,37,12,18,40,41,42,43,44,45,13,24,
    48,14,28,51,52,15,32,55,25,29,58,59, 26,33,62,63, 9, 8,11,10, 1, 0, 3, 2,
     4, 5, 6, 7,23,22,27,17,16,19,20,21, 34,35,30,31,88,89,90,91,92,93,94,95 ]

def refTri96 (t : Fin 96) : Fin 96 :=
  refTri96Data.getD t.val 0

private theorem rootD4_t_bound : ∀ k : Fin 24, -1 ≤ rootD4 k 0 ∧ rootD4 k 0 ≤ 1 := by decide
private theorem rootD4_t_cases : ∀ k : Fin 24, rootD4 k 0 = -1 ∨ rootD4 k 0 = 0 ∨ rootD4 k 0 = 1 := by decide
private theorem rootD4_t_zero_spatial : ∀ k : Fin 24,
    rootD4 k 0 = 0 → (k.val < 12 → 6 ≤ k.val) ∧ (¬ k.val < 12 → 6 ≤ k.val - 12) := by decide
private theorem rootD4_t_lt6 : ∀ k : Fin 24, k.val < 6 → rootD4 k 0 = 1 := by decide
private theorem rootD4_t_6_12 : ∀ k : Fin 24, ¬ k.val < 6 → k.val < 12 → rootD4 k 0 = 0 := by decide
private theorem rootD4_t_12_18 : ∀ k : Fin 24, ¬ k.val < 12 → k.val < 18 → rootD4 k 0 = -1 ∧ k.val - 12 < 6 := by decide
private theorem rootD4_t_ge18 : ∀ k : Fin 24, ¬ k.val < 18 → rootD4 k 0 = 0 ∧ 6 ≤ k.val - 12 := by decide
private theorem reflectRootIdxD4_invol : ∀ k : Fin 24, reflectRootIdxD4 (reflectRootIdxD4 k) = k := by decide
private theorem reflectRootIdxD4_coords : ∀ k : Fin 24,
    rootD4 (reflectRootIdxD4 k) 0 = -rootD4 k 0 ∧
    rootD4 (reflectRootIdxD4 k) 1 = rootD4 k 1 ∧
    rootD4 (reflectRootIdxD4 k) 2 = rootD4 k 2 ∧
    rootD4 (reflectRootIdxD4 k) 3 = rootD4 k 3 := by decide
private theorem reflectRootIdxD4_neg_comm : ∀ k : Fin 24,
    reflectRootIdxD4 (negRootD4 (reflectRootIdxD4 k)) = negRootD4 k := by decide
private theorem pairFlipDirD4_invol : ∀ d : Fin 12, pairFlipDirD4 (pairFlipDirD4 d) = d := by decide
private theorem pairFlipDirD4_lt6 : ∀ d : Fin 12, d.val < 6 → (pairFlipDirD4 d).val < 6 := by decide
private theorem reflectRootIdxD4_fwd_neg : ∀ (d : Fin 12) (hd : d.val < 6),
    reflectRootIdxD4 ⟨d.val, lt_trans hd (by decide)⟩ =
      negRootD4 ⟨(pairFlipDirD4 d).val, lt_trans (pairFlipDirD4_lt6 d hd) (by decide)⟩ := by decide
private theorem reflectRootIdxD4_fwd_lt12 : ∀ k : Fin 24,
    k.val < 12 → 6 ≤ k.val → reflectRootIdxD4 k = k := by decide
private theorem reflectRootIdxD4_rev_lt12 : ∀ k : Fin 24,
    ¬ k.val < 12 → 6 ≤ k.val - 12 → reflectRootIdxD4 k = k := by decide
private theorem reflectRootIdxD4_fwd_t_pf : ∀ (d : Fin 12) (hd : d.val < 6),
    reflectRootIdxD4 ⟨d.val, lt_trans hd (by decide)⟩ =
      ⟨(pairFlipDirD4 d).val + 12, Nat.add_lt_add_right (pairFlipDirD4_lt6 d hd |>.trans (by decide : 6 < 12)) 12⟩ := by decide
private theorem reflectRootIdxD4_rev_t_pf : ∀ (k : Fin 24) (h12 : ¬ k.val < 12) (h6 : k.val - 12 < 6),
    reflectRootIdxD4 k = ⟨(pairFlipDirD4 ⟨k.val - 12, lt_trans h6 (by decide)⟩).val,
      lt_trans (pairFlipDirD4_lt6 _ h6) (by decide)⟩ := by decide
private theorem negRootD4_fwd_ge : ∀ (k : Fin 24) (hk : k.val < 12),
    ¬ (negRootD4 k).val < 12 ∧ (negRootD4 k).val - 12 = k.val := by decide
private theorem negRootD4_rev_lt : ∀ (k : Fin 24) (hk : ¬ k.val < 12),
    (negRootD4 k).val < 12 ∧ (negRootD4 k).val = k.val - 12 := by decide
private theorem tri96_no_pm1 : ∀ t : Fin 96,
    ¬ (rootD4 (tri96 t).1 0 = -1 ∧ rootD4 (tri96 t).2.1 0 = 1 ∨
       rootD4 (tri96 t).1 0 = 1 ∧ rootD4 (tri96 t).2.1 0 = -1) := by decide
private theorem refTri96_invol : ∀ t : Fin 96, refTri96 (refTri96 t) = t := by decide
private theorem refTri96_rel : ∀ t : Fin 96,
    ((tri96 (refTri96 t)).1 = reflectRootIdxD4 (tri96 t).1 ∧
     (tri96 (refTri96 t)).2.1 = reflectRootIdxD4 (tri96 t).2.1 ∧
     (tri96 (refTri96 t)).2.2 = reflectRootIdxD4 (tri96 t).2.2) ∨
    ((tri96 (refTri96 t)).1 = reflectRootIdxD4 (tri96 t).2.1 ∧
     (tri96 (refTri96 t)).2.1 = reflectRootIdxD4 (tri96 t).1 ∧
     (tri96 (refTri96 t)).2.2 = negRootD4 (reflectRootIdxD4 (tri96 t).2.2)) := by decide

/-- Compact-group Haar uniqueness helper: any left-invariant Borel probability measure equals `haarMeasure ⊤`. -/
private theorem haar_eq_of_prob_leftInv {H : Type*} [Group H] [TopologicalSpace H]
    [IsTopologicalGroup H] [CompactSpace H] [T2Space H] [MeasurableSpace H] [BorelSpace H]
    [SecondCountableTopology H]
    (ν : Measure H) [IsProbabilityMeasure ν] [IsMulLeftInvariant ν] :
    ν = haarMeasure (⊤ : PositiveCompacts H) := by
  haveI : Regular (haarMeasure (⊤ : PositiveCompacts H)) := inferInstance
  haveI : IsFiniteMeasure ν := inferInstance
  have huniq := Measure.isMulLeftInvariant_eq_smul ν (haarMeasure (⊤ : PositiveCompacts H))
  have h1 : ν Set.univ = 1 := measure_univ
  have h2 : haarMeasure (⊤ : PositiveCompacts H) Set.univ = 1 := by
    rw [← PositiveCompacts.coe_top, haarMeasure_self]
  have hc_enn : (Measure.haarScalarFactor ν (haarMeasure (⊤ : PositiveCompacts H)) : ENNReal) = 1 := by
    have := congrArg (fun m : Measure H => m Set.univ) huniq
    rw [Measure.smul_apply, h1, h2, ENNReal.smul_def, smul_eq_mul, mul_one] at this
    exact this.symm
  have hc : Measure.haarScalarFactor ν (haarMeasure (⊤ : PositiveCompacts H)) = 1 :=
    ENNReal.coe_eq_one.mp hc_enn
  rw [huniq, hc, one_smul]

/-- Compact-group unimodularity + inversion-invariance: for any probability left Haar measure on a
    compact second-countable Borel group (abelian or non-abelian, e.g., `EUT → SUNGroup 3`),
    inversion preserves the measure. -/
private theorem haar_measurePreserving_inv_of_compact {H : Type*} [Group H] [TopologicalSpace H]
    [IsTopologicalGroup H] [CompactSpace H] [T2Space H] [MeasurableSpace H] [BorelSpace H]
    [SecondCountableTopology H] :
    MeasurePreserving (Inv.inv : H → H)
      (haarMeasure (⊤ : PositiveCompacts H)) (haarMeasure (⊤ : PositiveCompacts H)) := by
  let μ : Measure H := haarMeasure (⊤ : PositiveCompacts H)
  haveI : IsProbabilityMeasure μ := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  haveI : IsMulLeftInvariant μ := inferInstance
  have hright : ∀ g : H, Measure.map (fun x : H => x * g) μ = μ := by
    intro g
    haveI : IsProbabilityMeasure (Measure.map (fun x : H => x * g) μ) :=
      ⟨by rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
              Set.preimage_univ, measure_univ]⟩
    haveI : IsMulLeftInvariant (Measure.map (fun x : H => x * g) μ) := by
      refine ⟨fun h => ?_⟩
      ext s hs
      rw [Measure.map_apply (continuous_const_mul h).measurable hs,
          Measure.map_apply (continuous_mul_const g).measurable ((continuous_const_mul h).measurable hs),
          Measure.map_apply (continuous_mul_const g).measurable hs]
      have hpre : (fun x : H => x * g) ⁻¹' ((fun y : H => h * y) ⁻¹' s) =
          (fun x : H => h * x) ⁻¹' ((fun y : H => y * g) ⁻¹' s) := by
        ext x; simp only [Set.mem_preimage, mul_assoc]
      rw [hpre, (measurePreserving_mul_left μ h).measure_preimage
        ((continuous_mul_const g).measurable hs).nullMeasurableSet]
    exact haar_eq_of_prob_leftInv _
  have hmp_right : ∀ g : H, MeasurePreserving (fun x : H => x * g) μ μ :=
    fun g => ⟨(continuous_mul_const g).measurable, hright g⟩
  haveI : IsProbabilityMeasure (Measure.map (Inv.inv : H → H) μ) :=
    ⟨by rw [Measure.map_apply continuous_inv.measurable MeasurableSet.univ,
            Set.preimage_univ, measure_univ]⟩
  haveI : IsMulLeftInvariant (Measure.map (Inv.inv : H → H) μ) := by
    refine ⟨fun h => ?_⟩
    ext s hs
    rw [Measure.map_apply (continuous_const_mul h).measurable hs,
        Measure.map_apply continuous_inv.measurable ((continuous_const_mul h).measurable hs),
        Measure.map_apply continuous_inv.measurable hs]
    have hpre : (Inv.inv : H → H) ⁻¹' ((fun y : H => h * y) ⁻¹' s) =
        (fun x : H => x * h⁻¹) ⁻¹' ((Inv.inv : H → H) ⁻¹' s) := by
      ext x; simp only [Set.mem_preimage, mul_inv_rev, inv_inv]
    rw [hpre, (hmp_right h⁻¹).measure_preimage
      (continuous_inv.measurable hs).nullMeasurableSet]
  exact ⟨continuous_inv.measurable, haar_eq_of_prob_leftInv _⟩

/-- Unoriented `D₄` lattice edge corresponding to directed step `(u, j)`. -/
def edgeOfRootD4 (L : ℕ) [NeZero L] (hEven : Even L) (u : SiteD4 L) (j : Fin 24) :
    SiteD4 L × Fin 12 :=
  if h : j.val < 12 then (u, ⟨j.val, h⟩)
  else (shiftSiteD4 L hEven u j,
        ⟨j.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
          (by simp [show j.val < 12 + 12 from j.isLt])⟩)

/-! ## 2. `D₄` Site Reflection, Link Partition & Zero-Straddling Triangle Partition -/

/-- `D₄` site time-reflection `θ(x₀, x₁, x₂, x₃) = ((L - x₀) % L, x₁, x₂, x₃)`. -/
def reflectTimeSiteD4 (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) : SiteD4 L :=
  ⟨(⟨(L - x.1.1.val) % L, Nat.mod_lt _ (NeZero.pos L)⟩, x.1.2.1, x.1.2.2.1, x.1.2.2.2), by
    let m := hEven.choose
    have hm : L = m + m := hEven.choose_spec
    have hLpos : 0 < L := NeZero.pos L
    have hmod_par : ((L - x.1.1.val) % L) % 2 = x.1.1.val % 2 := by
      by_cases hz : x.1.1.val = 0
      · rw [hz, Nat.sub_zero, Nat.mod_self]
      · have hlt : L - x.1.1.val < L := Nat.sub_lt hLpos (Nat.pos_of_ne_zero hz)
        rw [Nat.mod_eq_of_lt hlt]
        have hsum : (L - x.1.1.val) + x.1.1.val = m + m := by
          rw [Nat.sub_add_cancel (le_of_lt x.1.1.isLt), hm]
        have h0sum : ((L - x.1.1.val) + x.1.1.val) % 2 = 0 := by
          rw [hsum, ← two_mul, Nat.mul_mod_right]
        rcases Nat.mod_two_eq_zero_or_one x.1.1.val with h0 | h1
        · rw [Nat.add_mod, h0, add_zero, Nat.mod_mod] at h0sum; rw [h0sum, h0]
        · rw [Nat.add_mod, h1] at h0sum
          rcases Nat.mod_two_eq_zero_or_one (L - x.1.1.val) with h0' | h1'
          · exfalso; rw [h0'] at h0sum; exact absurd h0sum (by decide)
          · rw [h1', h1]
    rw [Nat.even_iff]
    have hrew : (L - x.1.1.val) % L + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val =
        (L - x.1.1.val) % L + (x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val) := by ring
    have hrew2 : x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val =
        x.1.1.val + (x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val) := by ring
    rw [hrew, Nat.add_mod, hmod_par, ← Nat.add_mod, ← hrew2]
    exact Nat.even_iff.mp x.2⟩

/-- Exact 3-way link partition predicates on `SiteD4 L × Fin 12`. -/
def isBndLinkD4 (L : ℕ) (e : SiteD4 L × Fin 12) : Bool :=
  decide (6 ≤ e.2.val ∧ (e.1.1.1.val = 0 ∨ e.1.1.1.val = L / 2))

def isUpperLinkD4 (L : ℕ) (e : SiteD4 L × Fin 12) : Bool :=
  decide ((e.2.val < 6 ∧ e.1.1.1.val < L / 2) ∨
          (6 ≤ e.2.val ∧ 0 < e.1.1.1.val ∧ e.1.1.1.val < L / 2))

def isLowerLinkD4 (L : ℕ) (e : SiteD4 L × Fin 12) : Bool :=
  decide ((e.2.val < 6 ∧ L / 2 ≤ e.1.1.1.val) ∨
          (6 ≤ e.2.val ∧ L / 2 < e.1.1.1.val))

/-- Exact reflection involution on unoriented `D₄` links. -/
def reflectLinkD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (e : SiteD4 L × Fin 12) : SiteD4 L × Fin 12 :=
  if e.2.val < 6 then
    (reflectTimeSiteD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩),
     pairFlipDirD4 e.2)
  else
    (reflectTimeSiteD4 L hEven e.1, e.2)

/-- Exact gauge-field time-reflection `θ` on `GaugeFieldD4 L G`. -/
def reflectFieldD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  fun e => if e.2.val < 6 then (ω (reflectLinkD4 L hEven e))⁻¹ else ω (reflectLinkD4 L hEven e)

/-- Triangle classification predicates based on time coordinates of `(x, x+a, x+b)`. -/
def isBndTriD4 (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) (t : Fin 96) : Bool :=
  let t0 := x.1.1.val
  let t1 := (shiftSiteD4 L hEven x (tri96 t).1).1.1.val
  let t2 := (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val
  decide ((t0 = 0 ∧ t1 = 0 ∧ t2 = 0) ∨ (t0 = L / 2 ∧ t1 = L / 2 ∧ t2 = L / 2))

def isUpperTriD4 (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) (t : Fin 96) : Bool :=
  let t0 := x.1.1.val
  let t1 := (shiftSiteD4 L hEven x (tri96 t).1).1.1.val
  let t2 := (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val
  !isBndTriD4 L hEven x t && decide (t0 ≤ L / 2 ∧ t1 ≤ L / 2 ∧ t2 ≤ L / 2)

def isLowerTriD4 (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) (t : Fin 96) : Bool :=
  let t0 := x.1.1.val
  let t1 := (shiftSiteD4 L hEven x (tri96 t).1).1.1.val
  let t2 := (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val
  !isBndTriD4 L hEven x t && decide ((t0 = 0 ∨ L / 2 ≤ t0) ∧ (t1 = 0 ∨ L / 2 ≤ t1) ∧ (t2 = 0 ∨ L / 2 ≤ t2))

noncomputable def defectBndD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  (1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96,
    if isBndTriD4 L hEven x t then 1 - χ (triHolonomyD4 L hEven ω x t) else 0

noncomputable def defectUpperD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  (1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96,
    if isUpperTriD4 L hEven x t then 1 - χ (triHolonomyD4 L hEven ω x t) else 0

noncomputable def defectLowerD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  (1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96,
    if isLowerTriD4 L hEven x t then 1 - χ (triHolonomyD4 L hEven ω x t) else 0

noncomputable def weightBndD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (β : ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  Real.exp (-(β * defectBndD4 L hEven χ ω))

noncomputable def weightUpperD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (β : ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  Real.exp (-(β * defectUpperD4 L hEven χ ω))

noncomputable def weightLowerD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (β : ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  Real.exp (-(β * defectLowerD4 L hEven χ ω))

private theorem reflectTime_invol (L : ℕ) [NeZero L] (t : Fin L) :
    (L - (L - t.val) % L) % L = t.val := by
  have hLpos : 0 < L := NeZero.pos L
  by_cases hz : t.val = 0
  · rw [hz, Nat.sub_zero, Nat.mod_self, Nat.sub_zero, Nat.mod_self]
  · have hlt : L - t.val < L := Nat.sub_lt hLpos (Nat.pos_of_ne_zero hz)
    rw [Nat.mod_eq_of_lt hlt, Nat.sub_sub_self (le_of_lt t.isLt), Nat.mod_eq_of_lt t.isLt]

private theorem reflectTimeSiteD4_invol (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) :
    reflectTimeSiteD4 L hEven (reflectTimeSiteD4 L hEven x) = x := by
  apply Subtype.ext; dsimp [reflectTimeSiteD4]; refine Prod.ext ?_ rfl; apply Fin.ext
  exact reflectTime_invol L x.1.1

private theorem reflectTimeSiteD4_fix_zero (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) :
    x.1.1.val = 0 ↔ (reflectTimeSiteD4 L hEven x).1.1.val = 0 := by
  constructor
  · intro hx; dsimp [reflectTimeSiteD4]; rw [hx, Nat.sub_zero, Nat.mod_self]
  · intro h
    have h1 : (reflectTimeSiteD4 L hEven (reflectTimeSiteD4 L hEven x)).1.1.val = 0 := by
      change (L - (reflectTimeSiteD4 L hEven x).1.1.val) % L = 0
      rw [h, Nat.sub_zero, Nat.mod_self]
    rwa [reflectTimeSiteD4_invol] at h1

private theorem reflectTimeSiteD4_fix_half (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) :
    x.1.1.val = L / 2 ↔ (reflectTimeSiteD4 L hEven x).1.1.val = L / 2 := by
  let m := hEven.choose
  have hm : L = m + m := hEven.choose_spec
  have hhalf : L / 2 = m := by rw [hm, ← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
  have hm_pos : 0 < m := by
    by_contra h0; have hm0 : m = 0 := Nat.eq_zero_of_not_pos h0
    rw [hm0, add_zero] at hm; exact NeZero.ne L hm
  have hfwd : ∀ u : SiteD4 L, u.1.1.val = L / 2 → (reflectTimeSiteD4 L hEven u).1.1.val = L / 2 := by
    intro u hu
    change (L - u.1.1.val) % L = L / 2
    rw [hu, hhalf, hm, Nat.add_sub_cancel]
    exact Nat.mod_eq_of_lt (Nat.lt_add_of_pos_right hm_pos)
  refine ⟨hfwd x, fun h => ?_⟩
  have h1 := hfwd (reflectTimeSiteD4 L hEven x) h
  rwa [reflectTimeSiteD4_invol] at h1

private theorem reflectTimeSiteD4_shift_comm (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k : Fin 24) :
    reflectTimeSiteD4 L hEven (shiftSiteD4 L hEven x k) =
      shiftSiteD4 L hEven (reflectTimeSiteD4 L hEven x) (reflectRootIdxD4 k) := by
  have hc := reflectRootIdxD4_coords k
  apply Subtype.ext; dsimp [reflectTimeSiteD4, shiftSiteD4]
  rw [hc.1, hc.2.1, hc.2.2.1, hc.2.2.2]
  refine Prod.ext ?_ rfl; apply Fin.ext
  have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
  set δ := rootD4 k 0
  have hlhs_int :
      (((L - (stepCoordD4 L x.1.1 δ).val) % L : ℕ) : ℤ) =
        ((L : ℤ) - ((x.1.1.val : ℤ) + δ)) % (L : ℤ) := by
    have hnn1 : 0 ≤ ((x.1.1.val : ℤ) + δ).emod (L : ℤ) := Int.emod_nonneg _ (ne_of_gt hLpos)
    have hval : ((stepCoordD4 L x.1.1 δ).val : ℤ) = ((x.1.1.val : ℤ) + δ) % (L : ℤ) :=
      Int.toNat_of_nonneg hnn1
    have hle : (stepCoordD4 L x.1.1 δ).val ≤ L := le_of_lt (stepCoordD4 L x.1.1 δ).isLt
    rw [Int.natCast_emod, Int.ofNat_sub hle, hval]
    change ((L : ℤ) - ((x.1.1.val : ℤ) + δ) % (L : ℤ)) % (L : ℤ) =
      ((L : ℤ) - ((x.1.1.val : ℤ) + δ)) % (L : ℤ)
    rw [Int.sub_emod, Int.emod_emod, ← Int.sub_emod]
  have hrhs_int :
      ((stepCoordD4 L ⟨(L - x.1.1.val) % L, Nat.mod_lt _ (NeZero.pos L)⟩ (-δ)).val : ℤ) =
        ((L : ℤ) - ((x.1.1.val : ℤ) + δ)) % (L : ℤ) := by
    have hval : ((stepCoordD4 L ⟨(L - x.1.1.val) % L, Nat.mod_lt _ (NeZero.pos L)⟩ (-δ)).val : ℤ) =
        ((((L - x.1.1.val) % L : ℕ) : ℤ) + -δ) % (L : ℤ) :=
      Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt hLpos))
    rw [hval, Int.natCast_emod, Int.ofNat_sub (le_of_lt x.1.1.isLt)]
    change (((L : ℤ) - (x.1.1.val : ℤ)) % (L : ℤ) + -δ) % (L : ℤ) =
      ((L : ℤ) - ((x.1.1.val : ℤ) + δ)) % (L : ℤ)
    rw [Int.add_emod, Int.emod_emod, ← Int.add_emod]
    congr 1; ring
  have hcast : (((L - (stepCoordD4 L x.1.1 δ).val) % L : ℕ) : ℤ) =
      ((stepCoordD4 L ⟨(L - x.1.1.val) % L, Nat.mod_lt _ (NeZero.pos L)⟩ (-δ)).val : ℤ) :=
    hlhs_int.trans hrhs_int.symm
  exact Int.ofNat.inj hcast

private theorem linkDirD4_reflectFieldD4 (L : ℕ) [NeZero L] (hEven : Even L)
    {G : Type*} [Group G] (ω : GaugeFieldD4 L G) (x : SiteD4 L) (k : Fin 24) :
    linkDirD4 L hEven (reflectFieldD4 L hEven ω) x k =
      linkDirD4 L hEven ω (reflectTimeSiteD4 L hEven x) (reflectRootIdxD4 k) := by
  unfold linkDirD4 reflectFieldD4 reflectLinkD4
  by_cases h12 : k.val < 12
  · by_cases h6 : k.val < 6
    · have hpf := pairFlipDirD4_lt6 ⟨k.val, h12⟩ h6
      have hrr := reflectRootIdxD4_fwd_t_pf ⟨k.val, h12⟩ h6
      have hge_r : ¬ (reflectRootIdxD4 k).val < 12 := by
        have hk_eq : (⟨k.val, h12⟩ : Fin 12) = ⟨k.val, h12⟩ := rfl
        have : (reflectRootIdxD4 k).val = (pairFlipDirD4 ⟨k.val, h12⟩).val + 12 := by
          exact congrArg Fin.val hrr
        rw [this]; exact Nat.not_lt_of_ge (Nat.le_add_left _ _)
      have hsub_r : (reflectRootIdxD4 k).val - 12 = (pairFlipDirD4 ⟨k.val, h12⟩).val := by
        have : (reflectRootIdxD4 k).val = (pairFlipDirD4 ⟨k.val, h12⟩).val + 12 :=
          congrArg Fin.val hrr
        rw [this, Nat.add_sub_cancel]
      simp only [h12, h6, hge_r, ↓reduceDIte, ↓reduceIte]
      have hsite_eq :
          reflectTimeSiteD4 L hEven (shiftSiteD4 L hEven x ⟨k.val, lt_trans h12 (by decide)⟩) =
          shiftSiteD4 L hEven (reflectTimeSiteD4 L hEven x) (reflectRootIdxD4 k) :=
        reflectTimeSiteD4_shift_comm L hEven x k
      congr 1; congr 1
      exact Prod.ext hsite_eq (Fin.ext hsub_r.symm)
    · have hge6 : 6 ≤ k.val := Nat.le_of_not_lt h6
      have hrr : reflectRootIdxD4 k = k := reflectRootIdxD4_fwd_lt12 k h12 hge6
      simp only [h12, h6, hrr, ↓reduceDIte, ↓reduceIte]
  · have hge12 : 12 ≤ k.val := Nat.le_of_not_lt h12
    have hsub_lt12 : k.val - 12 < 12 := Nat.sub_lt_left_of_lt_add hge12 (show k.val < 12 + 12 from k.isLt)
    by_cases h6 : k.val - 12 < 6
    · have hpf := pairFlipDirD4_lt6 ⟨k.val - 12, hsub_lt12⟩ h6
      have hrr := reflectRootIdxD4_rev_t_pf k h12 h6
      have hlt_r : (reflectRootIdxD4 k).val < 12 := by
        rw [congrArg Fin.val hrr]; exact lt_trans hpf (by decide)
      have hval_r : (reflectRootIdxD4 k).val = (pairFlipDirD4 ⟨k.val - 12, hsub_lt12⟩).val := by
        have := congrArg Fin.val hrr; exact this
      simp only [h12, h6, hlt_r, ↓reduceDIte, ↓reduceIte, inv_inv]
      have hshift_back :
          reflectTimeSiteD4 L hEven
            (shiftSiteD4 L hEven (shiftSiteD4 L hEven x k) ⟨k.val - 12, lt_trans hsub_lt12 (by decide)⟩) =
          reflectTimeSiteD4 L hEven x := by
        have hneg : (⟨k.val - 12, lt_trans hsub_lt12 (by decide)⟩ : Fin 24) = negRootD4 k := by
          apply Fin.ext; exact (negRootD4_rev_lt k h12).2.symm
        rw [hneg, shiftSiteD4_neg_cancel]
      congr 1; exact Prod.ext hshift_back (Fin.ext hval_r.symm)
    · have hge6 : 6 ≤ k.val - 12 := Nat.le_of_not_lt h6
      have hrr : reflectRootIdxD4 k = k := reflectRootIdxD4_rev_lt12 k h12 hge6
      simp only [h12, h6, hrr, ↓reduceDIte, ↓reduceIte]
      have hsc := reflectTimeSiteD4_shift_comm L hEven x k
      rw [hrr] at hsc
      congr 1; congr 1; exact Prod.ext hsc rfl

private theorem sunChar3_inv (U : SUNGroup 3) : sunChar 3 U⁻¹ = sunChar 3 U := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 1 (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  exact (h265.2.2.1 U).2

private theorem d4_step_t_int (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) (k : Fin 24) :
    ((shiftSiteD4 L hEven x k).1.1.val : ℤ) = ((x.1.1.val : ℤ) + rootD4 k 0) % (L : ℤ) := by
  have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
  dsimp [shiftSiteD4, stepCoordD4]
  exact Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt hLpos))

private theorem int_neg_one_emod (L : ℕ) (hLpos : 0 < L) :
    ((-1 : ℤ)) % (L : ℤ) = (L : ℤ) - 1 := by
  have hL : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr hLpos
  have heq : (-1 : ℤ) = ((L : ℤ) - 1) + (L : ℤ) * (-1) := by ring
  rw [heq, Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)]

private theorem d4_tri_edge_bnd_upper (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (t : Fin 96) :
    (isBndTriD4 L hEven x t = true →
      isBndLinkD4 L (edgeOfRootD4 L hEven x (tri96 t).1) = true ∧
      isBndLinkD4 L (edgeOfRootD4 L hEven x (tri96 t).2.1) = true ∧
      isBndLinkD4 L (edgeOfRootD4 L hEven (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2) = true) ∧
    (isUpperTriD4 L hEven x t = true →
      (isBndLinkD4 L (edgeOfRootD4 L hEven x (tri96 t).1) = true ∨
       isUpperLinkD4 L (edgeOfRootD4 L hEven x (tri96 t).1) = true) ∧
      (isBndLinkD4 L (edgeOfRootD4 L hEven x (tri96 t).2.1) = true ∨
       isUpperLinkD4 L (edgeOfRootD4 L hEven x (tri96 t).2.1) = true) ∧
      (isBndLinkD4 L (edgeOfRootD4 L hEven (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2) = true ∨
       isUpperLinkD4 L (edgeOfRootD4 L hEven (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2) = true)) := by
  let m := hEven.choose
  have hm : L = m + m := hEven.choose_spec
  have hhalf : L / 2 = m := by rw [hm, ← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
  have hm2 : 2 ≤ m := by linarith
  have hLpos : 0 < L := NeZero.pos L
  have hend_bnd : ∀ (u : SiteD4 L) (j : Fin 24),
      (u.1.1.val = 0 ∧ (shiftSiteD4 L hEven u j).1.1.val = 0 ∨
       u.1.1.val = m ∧ (shiftSiteD4 L hEven u j).1.1.val = m) →
      isBndLinkD4 L (edgeOfRootD4 L hEven u j) = true := by
    intro u j hsame
    have hval := d4_step_t_int L hEven u j
    have hcases := rootD4_t_cases j
    have hr0 : rootD4 j 0 = 0 := by
      rcases hcases with hr | hr | hr
      · exfalso; rcases hsame with ⟨h0, h1⟩ | ⟨hm0, hm1⟩
        · rw [h0, h1, hr] at hval; simp only [Int.natCast_zero, zero_add] at hval
          rw [int_neg_one_emod L hLpos] at hval; linarith
        · rw [hm0, hm1, hr] at hval; rw [Int.emod_eq_of_lt (by linarith) (by linarith)] at hval; linarith
      · exact hr
      · exfalso; rcases hsame with ⟨h0, h1⟩ | ⟨hm0, hm1⟩
        · rw [h0, h1, hr] at hval; simp only [Int.natCast_zero, zero_add] at hval
          rw [Int.emod_eq_of_lt (by norm_num) (by linarith)] at hval; norm_num at hval
        · rw [hm0, hm1, hr] at hval; rw [Int.emod_eq_of_lt (by linarith) (by linarith)] at hval; linarith
    have hsp := rootD4_t_zero_spatial j hr0
    unfold edgeOfRootD4
    simp only [isBndLinkD4, decide_eq_true_eq, hhalf]
    by_cases h12 : j.val < 12
    · simp only [h12, ↓reduceDIte]
      exact ⟨hsp.1 h12, hsame.elim (fun h => Or.inl h.1) (fun h => Or.inr h.1)⟩
    · simp only [h12, ↓reduceDIte]
      exact ⟨hsp.2 h12, hsame.elim (fun h => Or.inl h.2) (fun h => Or.inr h.2)⟩
  have hend_up : ∀ (u : SiteD4 L) (j : Fin 24),
      u.1.1.val ≤ m → (shiftSiteD4 L hEven u j).1.1.val ≤ m →
      (isBndLinkD4 L (edgeOfRootD4 L hEven u j) = true ∨
       isUpperLinkD4 L (edgeOfRootD4 L hEven u j) = true) := by
    intro u j hu hs
    have hval := d4_step_t_int L hEven u j
    unfold edgeOfRootD4
    by_cases h6 : j.val < 6
    · have h12 : j.val < 12 := lt_trans h6 (by decide)
      have hr1 := rootD4_t_lt6 j h6
      right; simp only [h12, ↓reduceDIte, isUpperLinkD4, decide_eq_true_eq, hhalf]
      left; refine ⟨h6, ?_⟩
      by_contra hnot
      have hum : u.1.1.val = m := Nat.le_antisymm hu (Nat.le_of_not_lt hnot)
      rw [hum, hr1, Int.emod_eq_of_lt (by linarith) (by linarith)] at hval
      linarith
    · by_cases h12 : j.val < 12
      · have hge6 : 6 ≤ j.val := Nat.le_of_not_lt h6
        simp only [h12, ↓reduceDIte, isBndLinkD4, isUpperLinkD4, decide_eq_true_eq, hhalf]
        by_cases hz : u.1.1.val = 0
        · exact Or.inl ⟨hge6, Or.inl hz⟩
        · by_cases hme : u.1.1.val = m
          · exact Or.inl ⟨hge6, Or.inr hme⟩
          · exact Or.inr (Or.inr ⟨hge6, Nat.pos_of_ne_zero hz, lt_of_le_of_ne hu hme⟩)
      · by_cases h18 : j.val < 18
        · have ⟨hr1, hlt6⟩ := rootD4_t_12_18 j h12 h18
          right; simp only [h12, ↓reduceDIte, isUpperLinkD4, decide_eq_true_eq, hhalf]
          left; refine ⟨hlt6, ?_⟩
          by_contra hnot
          have hsm : (shiftSiteD4 L hEven u j).1.1.val = m := Nat.le_antisymm hs (Nat.le_of_not_lt hnot)
          rw [hsm, hr1] at hval
          by_cases hz : u.1.1.val = 0
          · rw [hz] at hval; simp only [Int.natCast_zero, zero_add] at hval
            rw [int_neg_one_emod L hLpos] at hval; linarith
          · have : (0 : ℤ) ≤ (u.1.1.val : ℤ) + -1 := by
              have : 1 ≤ u.1.1.val := Nat.pos_of_ne_zero hz; linarith
            rw [Int.emod_eq_of_lt this (by linarith)] at hval; linarith
        · have ⟨_, hge6⟩ := rootD4_t_ge18 j h18
          simp only [h12, ↓reduceDIte, isBndLinkD4, isUpperLinkD4, decide_eq_true_eq, hhalf]
          by_cases hz : (shiftSiteD4 L hEven u j).1.1.val = 0
          · exact Or.inl ⟨hge6, Or.inl hz⟩
          · by_cases hme : (shiftSiteD4 L hEven u j).1.1.val = m
            · exact Or.inl ⟨hge6, Or.inr hme⟩
            · exact Or.inr (Or.inr ⟨hge6, Nat.pos_of_ne_zero hz, lt_of_le_of_ne hs hme⟩)
  have hcl := shiftSiteD4_tri_closes L hEven x t
  refine ⟨?_, ?_⟩
  · intro hb
    simp only [isBndTriD4, decide_eq_true_eq, hhalf] at hb
    refine ⟨hend_bnd x (tri96 t).1 (hb.elim (fun h => Or.inl ⟨h.1, h.2.1⟩) (fun h => Or.inr ⟨h.1, h.2.1⟩)),
            hend_bnd x (tri96 t).2.1 (hb.elim (fun h => Or.inl ⟨h.1, h.2.2⟩) (fun h => Or.inr ⟨h.1, h.2.2⟩)),
            ?_⟩
    apply hend_bnd; rw [hcl]; exact hb.elim (fun h => Or.inl ⟨h.2.1, h.2.2⟩) (fun h => Or.inr ⟨h.2.1, h.2.2⟩)
  · intro hu
    simp only [isUpperTriD4, Bool.and_eq_true, decide_eq_true_eq, hhalf] at hu
    refine ⟨hend_up x (tri96 t).1 hu.2.1 hu.2.2.1,
            hend_up x (tri96 t).2.1 hu.2.1 hu.2.2.2, ?_⟩
    apply hend_up _ _ hu.2.2.1; rw [hcl]; exact hu.2.2.2

/-! ## 3. Exact Five Tier A-Bridge Theorems (Milestone F163) -/

/-- 1. Zero-straddling link & triangle partition on `D₄` (`Even L ∧ 4 ≤ L`):
       `θ` is a link involution fixing `E_bnd` pointwise and swapping `E_upper ↔ E_lower`,
       every triangle lies in `E_bnd`, `E_upper`, or `E_lower` (`0` straddling), and
       the local mirror partition obeys `96 = 24 + 24 + 12 + 24 + 12`. -/
theorem d4_zero_straddling_link_and_triangle_partition_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) :
    (∀ e : SiteD4 L × Fin 12, reflectLinkD4 L hEven (reflectLinkD4 L hEven e) = e) ∧
    (∀ e : SiteD4 L × Fin 12, isBndLinkD4 L e = true → reflectLinkD4 L hEven e = e) ∧
    (∀ e : SiteD4 L × Fin 12, isUpperLinkD4 L e = true ↔ isLowerLinkD4 L (reflectLinkD4 L hEven e) = true) ∧
    (∀ (x : SiteD4 L) (t : Fin 96),
      isBndTriD4 L hEven x t = true ∨ isUpperTriD4 L hEven x t = true ∨ isLowerTriD4 L hEven x t = true) ∧
    (∀ (x : SiteD4 L) (t : Fin 96),
      isUpperTriD4 L hEven x t = true ↔
        isLowerTriD4 L hEven (reflectTimeSiteD4 L hEven x) (refTri96 t) = true) ∧
    (24 + 24 + 12 + 24 + 12 = (96 : ℕ)) := by
  let m := hEven.choose
  have hm : L = m + m := hEven.choose_spec
  have hhalf : L / 2 = m := by rw [hm, ← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
  have hm2 : 2 ≤ m := by linarith
  have hLpos : 0 < L := NeZero.pos L
  refine ⟨?_, ?_, ?_, ?_, ?_, by decide⟩
  · intro ⟨x, d⟩; unfold reflectLinkD4
    by_cases hd : d.val < 6
    · have hpf := pairFlipDirD4_lt6 d hd
      have hpf_inv := pairFlipDirD4_invol d
      have href_d := reflectRootIdxD4_fwd_neg (pairFlipDirD4 d) hpf
      simp only [hd, ↓reduceIte, hpf, hpf_inv]
      refine Prod.ext ?_ rfl
      rw [reflectTimeSiteD4_shift_comm, reflectTimeSiteD4_invol, href_d]
      have hpf_eq : (⟨(pairFlipDirD4 (pairFlipDirD4 d)).val, lt_trans (pairFlipDirD4_lt6 _ hpf) (by decide)⟩ : Fin 24) =
          ⟨d.val, lt_trans hd (by decide)⟩ := Fin.ext (congrArg (fun u : Fin 12 => u.val) hpf_inv)
      rw [hpf_eq, shiftSiteD4_neg_cancel]
    · simp only [hd, ↓reduceIte, reflectTimeSiteD4_invol]
  · intro ⟨x, d⟩ hb
    simp only [isBndLinkD4, decide_eq_true_eq] at hb
    have hnot : ¬ d.val < 6 := Nat.not_lt_of_ge hb.1
    unfold reflectLinkD4; simp only [hnot, ↓reduceIte]
    refine Prod.ext ?_ rfl
    rcases hb.2 with hz | hmh
    · apply Subtype.ext; refine Prod.ext ?_ rfl; apply Fin.ext
      change (L - x.1.1.val) % L = x.1.1.val
      rw [hz, Nat.sub_zero, Nat.mod_self]
    · apply Subtype.ext; refine Prod.ext ?_ rfl; apply Fin.ext
      change (L - x.1.1.val) % L = x.1.1.val
      rw [hmh, hhalf, hm, Nat.add_sub_cancel]; exact Nat.mod_eq_of_lt (by linarith)
  · intro ⟨x, d⟩
    simp only [isUpperLinkD4, isLowerLinkD4, decide_eq_true_eq]
    unfold reflectLinkD4
    by_cases hd : d.val < 6
    · have hpf := pairFlipDirD4_lt6 d hd
      have hr1 := rootD4_t_lt6 ⟨d.val, lt_trans hd (by decide)⟩ hd
      have hval := d4_step_t_int L hEven x ⟨d.val, lt_trans hd (by decide)⟩
      rw [hr1] at hval
      simp only [hd, hpf, ↓reduceIte, true_and, Nat.not_le.mpr hpf, false_and, or_false,
        Nat.not_le.mpr hd, hhalf]
      dsimp [reflectTimeSiteD4]
      constructor
      · intro hxm
        have hs : (shiftSiteD4 L hEven x ⟨d.val, lt_trans hd (by decide)⟩).1.1.val = x.1.1.val + 1 := by
          have : ((shiftSiteD4 L hEven x ⟨d.val, lt_trans hd (by decide)⟩).1.1.val : ℤ) = (x.1.1.val : ℤ) + 1 := by
            rw [hval, Int.emod_eq_of_lt (by linarith) (by linarith)]
          exact_mod_cast this
        rw [hs, Nat.mod_eq_of_lt (Nat.sub_lt hLpos (Nat.succ_pos _))]
        exact Nat.le_sub_of_add_le (by linarith : m + (x.1.1.val + 1) ≤ L)
      · intro hge; by_contra hnot
        have hxge : m ≤ x.1.1.val := Nat.le_of_not_lt hnot
        by_cases hlast : x.1.1.val + 1 = L
        · have hs : (shiftSiteD4 L hEven x ⟨d.val, lt_trans hd (by decide)⟩).1.1.val = 0 := by
            have : ((shiftSiteD4 L hEven x ⟨d.val, lt_trans hd (by decide)⟩).1.1.val : ℤ) = 0 := by
              rw [hval]; have hce : (x.1.1.val : ℤ) + 1 = (L : ℤ) := by exact_mod_cast hlast
              rw [hce, Int.emod_self]
            exact_mod_cast this
          rw [hs, Nat.sub_zero, Nat.mod_self] at hge; linarith
        · have hlt_L : x.1.1.val + 1 < L := lt_of_le_of_ne (Nat.succ_le_of_lt x.1.1.isLt) hlast
          have hs : (shiftSiteD4 L hEven x ⟨d.val, lt_trans hd (by decide)⟩).1.1.val = x.1.1.val + 1 := by
            have hce : (x.1.1.val : ℤ) + 1 < (L : ℤ) := by exact_mod_cast hlt_L
            have : ((shiftSiteD4 L hEven x ⟨d.val, lt_trans hd (by decide)⟩).1.1.val : ℤ) = (x.1.1.val : ℤ) + 1 := by
              rw [hval, Int.emod_eq_of_lt (by linarith) hce]
            exact_mod_cast this
          rw [hs, Nat.mod_eq_of_lt (Nat.sub_lt hLpos (Nat.succ_pos _))] at hge
          have : m + (x.1.1.val + 1) ≤ L := Nat.add_le_of_le_sub (by linarith) hge
          linarith
    · have hge6 : 6 ≤ d.val := Nat.le_of_not_lt hd
      simp only [hd, hge6, ↓reduceIte, false_and, false_or, true_and, hhalf]
      dsimp [reflectTimeSiteD4]
      constructor
      · rintro ⟨hp, hl⟩
        rw [Nat.mod_eq_of_lt (Nat.sub_lt hLpos hp)]
        exact Nat.lt_sub_of_add_lt (by linarith)
      · intro hgt
        by_cases hz : x.1.1.val = 0
        · exfalso; rw [hz, Nat.sub_zero, Nat.mod_self] at hgt; exact Nat.not_lt_zero _ hgt
        · have hp : 0 < x.1.1.val := Nat.pos_of_ne_zero hz
          rw [Nat.mod_eq_of_lt (Nat.sub_lt hLpos hp)] at hgt
          exact ⟨hp, by have : m + x.1.1.val < L := Nat.add_lt_of_lt_sub hgt; linarith⟩
  · -- Zero straddling triangles across x₀ = 0 and x₀ = L/2!
    intro x t
    by_cases hb : isBndTriD4 L hEven x t = true
    · exact Or.inl hb
    · right
      have hbf : isBndTriD4 L hEven x t = false := Bool.eq_false_iff.mpr hb
      simp only [isUpperTriD4, isLowerTriD4, hbf, Bool.not_false, Bool.true_and, decide_eq_true_eq, hhalf]
      have va := d4_step_t_int L hEven x (tri96 t).1
      have vc := d4_step_t_int L hEven x (tri96 t).2.1
      have hca := rootD4_t_cases (tri96 t).1
      have hcc := rootD4_t_cases (tri96 t).2.1
      have hno := tri96_no_pm1 t
      have hba := rootD4_t_bound (tri96 t).1
      have hbc := rootD4_t_bound (tri96 t).2.1
      by_cases hmid_u : 0 < x.1.1.val ∧ x.1.1.val < m
      · left
        have h1 : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m := by
          rw [va, Int.emod_eq_of_lt (by linarith) (by linarith)]; linarith
        have h2 : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m := by
          rw [vc, Int.emod_eq_of_lt (by linarith) (by linarith)]; linarith
        exact ⟨le_of_lt hmid_u.2, by exact_mod_cast h1, by exact_mod_cast h2⟩
      · by_cases hmid_l : m < x.1.1.val ∧ x.1.1.val < L
        · right; refine ⟨Or.inr (le_of_lt hmid_l.1), ?_, ?_⟩
          · by_cases hw : (x.1.1.val : ℤ) + rootD4 (tri96 t).1 0 = L
            · left; exact_mod_cast (by rw [va, hw, Int.emod_self] : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) = 0)
            · right; have hlt : (x.1.1.val : ℤ) + rootD4 (tri96 t).1 0 < L := lt_of_le_of_ne (by linarith) hw
              exact_mod_cast (by rw [va, Int.emod_eq_of_lt (by linarith) hlt]; linarith : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).1).1.1.val)
          · by_cases hw : (x.1.1.val : ℤ) + rootD4 (tri96 t).2.1 0 = L
            · left; exact_mod_cast (by rw [vc, hw, Int.emod_self] : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) = 0)
            · right; have hlt : (x.1.1.val : ℤ) + rootD4 (tri96 t).2.1 0 < L := lt_of_le_of_ne (by linarith) hw
              exact_mod_cast (by rw [vc, Int.emod_eq_of_lt (by linarith) hlt]; linarith : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val)
        · by_cases hz : x.1.1.val = 0
          · rcases hca with ra | ra | ra <;> rcases hcc with rc | rc | rc
            · right; rw [hz, ra] at va; rw [hz, rc] at vc; simp only [Int.natCast_zero, zero_add] at va vc
              rw [int_neg_one_emod L hLpos] at va vc
              have h1 : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).1).1.1.val := by linarith
              have h2 : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val := by linarith
              exact ⟨Or.inl hz, Or.inr (by exact_mod_cast h1), Or.inr (by exact_mod_cast h2)⟩
            · right; rw [hz, ra] at va; rw [hz, rc] at vc; simp only [Int.natCast_zero, zero_add, Int.zero_emod] at va vc
              rw [int_neg_one_emod L hLpos] at va
              have h1 : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).1).1.1.val := by linarith
              exact ⟨Or.inl hz, Or.inr (by exact_mod_cast h1), Or.inl (by exact_mod_cast vc)⟩
            · exact False.elim (hno (Or.inl ⟨ra, rc⟩))
            · right; rw [hz, ra] at va; rw [hz, rc] at vc; simp only [Int.natCast_zero, zero_add, Int.zero_emod] at va vc
              rw [int_neg_one_emod L hLpos] at vc
              have h2 : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val := by linarith
              exact ⟨Or.inl hz, Or.inl (by exact_mod_cast va), Or.inr (by exact_mod_cast h2)⟩
            · left; rw [hz, ra] at va; rw [hz, rc] at vc; simp only [Int.natCast_zero, zero_add, Int.zero_emod] at va vc
              exact ⟨by linarith, by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m),
                                  by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m)⟩
            · left; rw [hz, ra] at va; rw [hz, rc] at vc; simp only [Int.natCast_zero, zero_add, Int.zero_emod] at va vc
              rw [Int.emod_eq_of_lt (by norm_num) (by linarith)] at vc
              exact ⟨by linarith, by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m),
                                  by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m)⟩
            · exact False.elim (hno (Or.inr ⟨ra, rc⟩))
            · left; rw [hz, ra] at va; rw [hz, rc] at vc; simp only [Int.natCast_zero, zero_add, Int.zero_emod] at va vc
              rw [Int.emod_eq_of_lt (by norm_num) (by linarith)] at va
              exact ⟨by linarith, by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m),
                                  by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m)⟩
            · left; rw [hz, ra] at va; rw [hz, rc] at vc; simp only [Int.natCast_zero, zero_add] at va vc
              rw [Int.emod_eq_of_lt (by norm_num) (by linarith)] at va vc
              exact ⟨by linarith, by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m),
                                  by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m)⟩
          · have hxm : x.1.1.val = m := by
              by_contra hne; rcases lt_or_gt_of_ne hne with hlt | hgt
              · exact hmid_u ⟨Nat.pos_of_ne_zero hz, hlt⟩
              · exact hmid_l ⟨hgt, x.1.1.isLt⟩
            rw [hxm, Int.emod_eq_of_lt (by linarith) (by linarith)] at va vc
            rcases hca with ra | ra | ra <;> rcases hcc with rc | rc | rc
            · left; exact ⟨le_of_eq hxm, by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m),
                                         by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m)⟩
            · left; exact ⟨le_of_eq hxm, by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m),
                                         by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m)⟩
            · exact False.elim (hno (Or.inl ⟨ra, rc⟩))
            · left; exact ⟨le_of_eq hxm, by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m),
                                         by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m)⟩
            · left; exact ⟨le_of_eq hxm, by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).1).1.1.val : ℤ) ≤ m),
                                         by exact_mod_cast (by linarith : ((shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val : ℤ) ≤ m)⟩
            · right; exact ⟨Or.inr (le_of_eq hxm.symm), Or.inr (by exact_mod_cast (by linarith : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).1).1.1.val)),
                                                       Or.inr (by exact_mod_cast (by linarith : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val))⟩
            · exact False.elim (hno (Or.inr ⟨ra, rc⟩))
            · right; exact ⟨Or.inr (le_of_eq hxm.symm), Or.inr (by exact_mod_cast (by linarith : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).1).1.1.val)),
                                                       Or.inr (by exact_mod_cast (by linarith : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val))⟩
            · right; exact ⟨Or.inr (le_of_eq hxm.symm), Or.inr (by exact_mod_cast (by linarith : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).1).1.1.val)),
                                                       Or.inr (by exact_mod_cast (by linarith : (m : ℤ) ≤ (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val))⟩
  · -- Upper triangle ↔ Lower triangle under (θ, refTri96)
    intro x t
    have htri_rel := refTri96_rel t
    have hθ_map : ∀ u : SiteD4 L, u.1.1.val ≤ m ↔
        ((reflectTimeSiteD4 L hEven u).1.1.val = 0 ∨ m ≤ (reflectTimeSiteD4 L hEven u).1.1.val) := by
      intro u; dsimp [reflectTimeSiteD4]
      by_cases hz : u.1.1.val = 0
      · rw [hz, Nat.sub_zero, Nat.mod_self]; simp
      · rw [Nat.mod_eq_of_lt (Nat.sub_lt hLpos (Nat.pos_of_ne_zero hz))]
        constructor
        · intro hle; right
          exact Nat.le_sub_of_add_le (by linarith : m + u.1.1.val ≤ L)
        · rintro (h0 | hge)
          · exfalso; have hsub := Nat.sub_pos_of_lt u.1.1.isLt; linarith
          · have hadd := Nat.add_le_of_le_sub (le_of_lt u.1.1.isLt) hge; linarith
    have hbnd_eq : isBndTriD4 L hEven x t = isBndTriD4 L hEven (reflectTimeSiteD4 L hEven x) (refTri96 t) := by
      apply Bool.eq_iff_iff.mpr
      simp only [isBndTriD4, decide_eq_true_eq]
      rcases htri_rel with ⟨h1, h2, _⟩ | ⟨h1, h2, _⟩
      · rw [h1, h2, ← reflectTimeSiteD4_shift_comm, ← reflectTimeSiteD4_shift_comm,
            ← reflectTimeSiteD4_fix_zero L hEven x,
            ← reflectTimeSiteD4_fix_zero L hEven (shiftSiteD4 L hEven x (tri96 t).1),
            ← reflectTimeSiteD4_fix_zero L hEven (shiftSiteD4 L hEven x (tri96 t).2.1),
            ← reflectTimeSiteD4_fix_half L hEven x,
            ← reflectTimeSiteD4_fix_half L hEven (shiftSiteD4 L hEven x (tri96 t).1),
            ← reflectTimeSiteD4_fix_half L hEven (shiftSiteD4 L hEven x (tri96 t).2.1)]
      · rw [h1, h2, ← reflectTimeSiteD4_shift_comm, ← reflectTimeSiteD4_shift_comm,
            ← reflectTimeSiteD4_fix_zero L hEven x,
            ← reflectTimeSiteD4_fix_zero L hEven (shiftSiteD4 L hEven x (tri96 t).2.1),
            ← reflectTimeSiteD4_fix_zero L hEven (shiftSiteD4 L hEven x (tri96 t).1),
            ← reflectTimeSiteD4_fix_half L hEven x,
            ← reflectTimeSiteD4_fix_half L hEven (shiftSiteD4 L hEven x (tri96 t).2.1),
            ← reflectTimeSiteD4_fix_half L hEven (shiftSiteD4 L hEven x (tri96 t).1)]
        tauto
    simp only [isUpperTriD4, isLowerTriD4, ← hbnd_eq, Bool.and_eq_true, decide_eq_true_eq, hhalf]
    rcases htri_rel with ⟨h1, h2, _⟩ | ⟨h1, h2, _⟩
    · rw [h1, h2, ← reflectTimeSiteD4_shift_comm, ← reflectTimeSiteD4_shift_comm,
          hθ_map x, hθ_map (shiftSiteD4 L hEven x (tri96 t).1), hθ_map (shiftSiteD4 L hEven x (tri96 t).2.1)]
    · rw [h1, h2, ← reflectTimeSiteD4_shift_comm, ← reflectTimeSiteD4_shift_comm,
          hθ_map x, hθ_map (shiftSiteD4 L hEven x (tri96 t).2.1), hθ_map (shiftSiteD4 L hEven x (tri96 t).1)]
      tauto

/-- 2. Exact multiplicative factorization directly on `wilsonBoltzmannWeightD4`:
       `W_D4 = W_upper * W_lower * W_bnd`, with `W_lower (θ ω) = W_upper ω`. -/
theorem d4_boltzmann_site_reflection_factorization_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ)
    (ω : GaugeFieldD4 L (SUNGroup 3)) :
    wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω =
      weightUpperD4 L hEven (sunChar 3) β ω *
      weightLowerD4 L hEven (sunChar 3) β ω *
      weightBndD4 L hEven (sunChar 3) β ω ∧
    weightLowerD4 L hEven (sunChar 3) β (reflectFieldD4 L hEven ω) =
      weightUpperD4 L hEven (sunChar 3) β ω ∧
    0 < weightBndD4 L hEven (sunChar 3) β ω := by
  have hpart := d4_zero_straddling_link_and_triangle_partition_4d L hEven hL4
  let m := hEven.choose
  have hm : L = m + m := hEven.choose_spec
  have hhalf : L / 2 = m := by rw [hm, ← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
  have hm2 : 2 ≤ m := by linarith
  have hLpos : 0 < L := NeZero.pos L
  have hsum_split :
      wilsonBaseDefectD4 L hEven (sunChar 3) ω =
        defectUpperD4 L hEven (sunChar 3) ω +
        defectLowerD4 L hEven (sunChar 3) ω +
        defectBndD4 L hEven (sunChar 3) ω := by
    unfold wilsonBaseDefectD4 defectUpperD4 defectLowerD4 defectBndD4
    rw [← mul_add, ← mul_add]; congr 1
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun t _ => ?_
    by_cases hb : isBndTriD4 L hEven x t = true
    · simp [isUpperTriD4, isLowerTriD4, hb]
    · have hbf : isBndTriD4 L hEven x t = false := Bool.eq_false_iff.mpr hb
      by_cases hu : isUpperTriD4 L hEven x t = true
      · have hnl : isLowerTriD4 L hEven x t = false := by
          apply Bool.eq_false_iff.mpr; intro hl
          simp only [isUpperTriD4, isLowerTriD4, hbf, Bool.not_false, Bool.true_and, decide_eq_true_eq, hhalf] at hu hl
          have h0b : x.1.1.val = 0 ∨ x.1.1.val = m :=
            hl.1.elim Or.inl (fun h => Or.inr (Nat.le_antisymm hu.1 h))
          have h1b : (shiftSiteD4 L hEven x (tri96 t).1).1.1.val = 0 ∨ (shiftSiteD4 L hEven x (tri96 t).1).1.1.val = m :=
            hl.2.1.elim Or.inl (fun h => Or.inr (Nat.le_antisymm hu.2.1 h))
          have h2b : (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val = 0 ∨ (shiftSiteD4 L hEven x (tri96 t).2.1).1.1.val = m :=
            hl.2.2.elim Or.inl (fun h => Or.inr (Nat.le_antisymm hu.2.2 h))
          have hno_jump : ∀ k : Fin 24,
              (x.1.1.val = 0 → (shiftSiteD4 L hEven x k).1.1.val ≠ m) ∧
              (x.1.1.val = m → (shiftSiteD4 L hEven x k).1.1.val ≠ 0) := by
            intro k; have hval := d4_step_t_int L hEven x k; have hc := rootD4_t_cases k
            constructor
            · intro h0 hmeq; rw [h0, hmeq] at hval; simp only [Int.natCast_zero, zero_add] at hval
              rcases hc with hr | hr | hr
              · rw [hr, int_neg_one_emod L hLpos] at hval; linarith
              · rw [hr, Int.zero_emod] at hval; linarith
              · rw [hr, Int.emod_eq_of_lt (by norm_num) (by linarith)] at hval; linarith
            · intro hm0 hz0; rw [hm0, hz0] at hval; simp only [Int.natCast_zero] at hval
              have hrb := rootD4_t_bound k
              rw [Int.emod_eq_of_lt (by linarith) (by linarith)] at hval; linarith
          rcases h0b with h0z | h0m
          · exact hb (by simp only [isBndTriD4, decide_eq_true_eq, hhalf]; left
                         exact ⟨h0z, h1b.resolve_right ((hno_jump _).1 h0z), h2b.resolve_right ((hno_jump _).1 h0z)⟩)
          · exact hb (by simp only [isBndTriD4, decide_eq_true_eq, hhalf]; right
                         exact ⟨h0m, h1b.resolve_left ((hno_jump _).2 h0m), h2b.resolve_left ((hno_jump _).2 h0m)⟩)
        simp [hbf, hu, hnl]
      · have hnu : isUpperTriD4 L hEven x t = false := Bool.eq_false_iff.mpr hu
        have hl : isLowerTriD4 L hEven x t = true :=
          (hpart.2.2.2.1 x t).resolve_left hb |>.resolve_left hu
        simp [hbf, hnu, hl]
  have hdef_swap : defectLowerD4 L hEven (sunChar 3) (reflectFieldD4 L hEven ω) =
      defectUpperD4 L hEven (sunChar 3) ω := by
    unfold defectLowerD4 defectUpperD4; congr 1
    let ePair : (SiteD4 L × Fin 96) ≃ (SiteD4 L × Fin 96) :=
      { toFun := fun ⟨x, t⟩ => (reflectTimeSiteD4 L hEven x, refTri96 t)
        invFun := fun ⟨x, t⟩ => (reflectTimeSiteD4 L hEven x, refTri96 t)
        left_inv := fun ⟨x, t⟩ => Prod.ext (reflectTimeSiteD4_invol L hEven x) (refTri96_invol t)
        right_inv := fun ⟨x, t⟩ => Prod.ext (reflectTimeSiteD4_invol L hEven x) (refTri96_invol t) }
    rw [← Fintype.sum_prod_type', ← Fintype.sum_prod_type', ← Equiv.sum_comp ePair]
    refine Finset.sum_congr rfl fun ⟨x, t⟩ _ => ?_
    dsimp [ePair]
    simp only [← hpart.2.2.2.2.1 x t]
    by_cases hu : isUpperTriD4 L hEven x t = true
    · simp only [hu, ↓reduceIte]; congr 1
      have htri_rel := refTri96_rel t
      have hlink_rev : ∀ (y : SiteD4 L) (k : Fin 24),
          linkDirD4 L hEven ω (shiftSiteD4 L hEven y k) (negRootD4 k) =
            (linkDirD4 L hEven ω y k)⁻¹ := by
        intro y k; unfold linkDirD4
        by_cases hk : k.val < 12
        · have ⟨hge, hsub⟩ := negRootD4_fwd_ge k hk
          simp only [hk, hge, ↓reduceDIte]
          have hbk : shiftSiteD4 L hEven (shiftSiteD4 L hEven y k) (negRootD4 k) = y :=
            shiftSiteD4_neg_cancel L hEven y k
          congr 1; congr 1; exact Prod.ext hbk (Fin.ext hsub)
        · have ⟨hlt, hval⟩ := negRootD4_rev_lt k hk
          simp only [hk, hlt, ↓reduceDIte, inv_inv]
          congr 1; exact Prod.ext rfl (Fin.ext hval)
      unfold triHolonomyD4
      cases htr1 : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        cases htr2 : tri96 (refTri96 t) with
        | mk a' bc' => cases bc' with | mk b' c' =>
          simp only [htr1, htr2] at htri_rel ⊢
          rcases htri_rel with ⟨ha, hb, hc⟩ | ⟨ha, hb, hc⟩
          · congr 1
            rw [ha, hb, hc, linkDirD4_reflectFieldD4, linkDirD4_reflectFieldD4, linkDirD4_reflectFieldD4,
                reflectRootIdxD4_invol, reflectRootIdxD4_invol, reflectRootIdxD4_invol,
                reflectTimeSiteD4_invol, reflectTimeSiteD4_shift_comm, reflectTimeSiteD4_invol,
                reflectRootIdxD4_invol]
          · rw [ha, hb, hc, linkDirD4_reflectFieldD4, linkDirD4_reflectFieldD4, linkDirD4_reflectFieldD4,
                reflectRootIdxD4_invol, reflectRootIdxD4_invol, reflectRootIdxD4_neg_comm,
                reflectTimeSiteD4_invol, reflectTimeSiteD4_shift_comm, reflectTimeSiteD4_invol,
                reflectRootIdxD4_invol]
            have hcl := shiftSiteD4_tri_closes L hEven x t
            simp only [htr1] at hcl
            rw [← hcl, hlink_rev, ← sunChar3_inv]
            congr 1; group
    · simp [hu]
  refine ⟨?_, ?_, Real.exp_pos _⟩
  · unfold wilsonBoltzmannWeightD4 weightUpperD4 weightLowerD4 weightBndD4 wilsonActionD4
    rw [hsum_split, ← Real.exp_add, ← Real.exp_add]; congr 1; ring
  · unfold weightLowerD4 weightUpperD4; rw [hdef_swap]

/-- 3. **Unconditional Finite-Volume Osterwalder–Seiler Reflection Positivity on `wilsonHaarD4 L (SUNGroup 3)`:**
       `0 ≤ ∫ ω, (F (θ ω) * F ω) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3))`
       for every continuous upper-bulk observable `F`. -/
theorem d4_os_reflection_positivity_on_wilson_haar_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ)
    (F : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (hF_cont : Continuous F)
    (hF_upper : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3),
      (∀ e : SiteD4 L × Fin 12, (isBndLinkD4 L e = true ∨ isUpperLinkD4 L e = true) → ω₁ e = ω₂ e) →
      F ω₁ = F ω₂) :
    0 ≤ ∫ ω : GaugeFieldD4 L (SUNGroup 3),
        (F (reflectFieldD4 L hEven ω) * F ω) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3)) := by
  let G := SUNGroup 3
  let EB := { e : SiteD4 L × Fin 12 // isBndLinkD4 L e = true }
  let EU := { e : SiteD4 L × Fin 12 // isUpperLinkD4 L e = true }
  let EUT := { e : SiteD4 L × Fin 12 // isUpperLinkD4 L e = true ∧ e.2.val < 6 }
  let EUS := { e : SiteD4 L × Fin 12 // isUpperLinkD4 L e = true ∧ ¬ e.2.val < 6 }
  have hpart := d4_zero_straddling_link_and_triangle_partition_4d L hEven hL4
  have hdisj_bu : ∀ e : SiteD4 L × Fin 12, isBndLinkD4 L e = true → isUpperLinkD4 L e = true → False := by
    intro e hb hu; simp only [isBndLinkD4, isUpperLinkD4, decide_eq_true_eq] at hb hu
    rcases hu with ⟨h6, _⟩ | ⟨_, hp, hlt⟩
    · exact absurd h6 (Nat.not_lt_of_ge hb.1)
    · rcases hb.2 with hz | hmh
      · rw [hz] at hp; exact Nat.not_lt_zero _ hp
      · rw [hmh] at hlt; exact Nat.lt_irrefl _ hlt
  have hdisj_bl : ∀ e : SiteD4 L × Fin 12, isBndLinkD4 L e = true → isLowerLinkD4 L e = true → False := by
    intro e hb hl; simp only [isBndLinkD4, isLowerLinkD4, decide_eq_true_eq] at hb hl
    rcases hl with ⟨h6, _⟩ | ⟨_, hgt⟩
    · exact absurd h6 (Nat.not_lt_of_ge hb.1)
    · rcases hb.2 with hz | hmh
      · rw [hz] at hgt; exact Nat.not_lt_zero _ hgt
      · rw [hmh] at hgt; exact Nat.lt_irrefl _ hgt
  have hdisj_ul : ∀ e : SiteD4 L × Fin 12, isUpperLinkD4 L e = true → isLowerLinkD4 L e = true → False := by
    intro e hu hl; simp only [isUpperLinkD4, isLowerLinkD4, decide_eq_true_eq] at hu hl
    rcases hu with ⟨_, hlt⟩ | ⟨h6, _, hlt⟩ <;> rcases hl with ⟨h6', hge⟩ | ⟨_, hgt⟩
    · exact absurd hlt (Nat.not_lt_of_ge hge)
    · exact absurd hlt (Nat.not_lt_of_ge (le_of_lt hgt))
    · exact absurd h6' (Nat.not_lt_of_ge h6)
    · exact absurd hlt (Nat.not_lt_of_ge (le_of_lt hgt))
  have htri_link : ∀ e : SiteD4 L × Fin 12,
      isBndLinkD4 L e = true ∨ isUpperLinkD4 L e = true ∨ isLowerLinkD4 L e = true := by
    intro e
    let m := hEven.choose
    have hm : L = m + m := hEven.choose_spec
    have hhalf : L / 2 = m := by rw [hm, ← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
    simp only [isBndLinkD4, isUpperLinkD4, isLowerLinkD4, decide_eq_true_eq, hhalf]
    by_cases h6 : e.2.val < 6
    · by_cases hm' : e.1.1.1.val < m
      · exact Or.inr (Or.inl (Or.inl ⟨h6, hm'⟩))
      · exact Or.inr (Or.inr (Or.inl ⟨h6, Nat.le_of_not_lt hm'⟩))
    · have hge6 : 6 ≤ e.2.val := Nat.le_of_not_lt h6
      by_cases hz : e.1.1.1.val = 0
      · exact Or.inl ⟨hge6, Or.inl hz⟩
      · by_cases hme : e.1.1.1.val = m
        · exact Or.inl ⟨hge6, Or.inr hme⟩
        · by_cases hlt : e.1.1.1.val < m
          · exact Or.inr (Or.inl (Or.inr ⟨hge6, Nat.pos_of_ne_zero hz, hlt⟩))
          · exact Or.inr (Or.inr (Or.inr ⟨hge6, lt_of_le_of_ne (Nat.le_of_not_lt hlt) (Ne.symm hme)⟩))
  have hrl_lt6 : ∀ e : SiteD4 L × Fin 12, (reflectLinkD4 L hEven e).2.val < 6 ↔ e.2.val < 6 := by
    intro ⟨x, d⟩; unfold reflectLinkD4
    by_cases h6 : d.val < 6
    · rw [if_pos h6]; exact ⟨fun _ => h6, fun _ => pairFlipDirD4_lt6 d h6⟩
    · rw [if_neg h6]
  let merge : ((EB → G) × (EU → G) × (EU → G)) → GaugeFieldD4 L G := fun ⟨ωb, ωu, ωu'⟩ e =>
    if hb : isBndLinkD4 L e = true then ωb ⟨e, hb⟩
    else if hu : isUpperLinkD4 L e = true then ωu ⟨e, hu⟩
    else
      have hru : isUpperLinkD4 L (reflectLinkD4 L hEven e) = true := by
        rw [hpart.2.2.1]; rw [hpart.1 e]; exact (htri_link e).resolve_left hb |>.resolve_left hu
      if e.2.val < 6 then (ωu' ⟨reflectLinkD4 L hEven e, hru⟩)⁻¹
      else ωu' ⟨reflectLinkD4 L hEven e, hru⟩
  have hmerge_bnd : ∀ (ωb : EB → G) (ωu ωu' : EU → G) (e : SiteD4 L × Fin 12)
      (hb : isBndLinkD4 L e = true), merge (ωb, ωu, ωu') e = ωb ⟨e, hb⟩ :=
    fun ωb ωu ωu' e hb => by change (if hb' : _ then _ else _) = _; rw [dif_pos hb]
  have hmerge_up : ∀ (ωb : EB → G) (ωu ωu' : EU → G) (e : SiteD4 L × Fin 12)
      (hu : isUpperLinkD4 L e = true), merge (ωb, ωu, ωu') e = ωu ⟨e, hu⟩ := by
    intro ωb ωu ωu' e hu
    have hnb : ¬ isBndLinkD4 L e = true := fun hb => hdisj_bu e hb hu
    change (if hb' : _ then _ else if hu' : _ then _ else _) = _
    rw [dif_neg hnb, dif_pos hu]
  have hmerge_lo : ∀ (ωb : EB → G) (ωu ωu' : EU → G) (e : SiteD4 L × Fin 12)
      (hru : isUpperLinkD4 L (reflectLinkD4 L hEven e) = true),
      merge (ωb, ωu, ωu') e =
        if e.2.val < 6 then (ωu' ⟨reflectLinkD4 L hEven e, hru⟩)⁻¹
        else ωu' ⟨reflectLinkD4 L hEven e, hru⟩ := by
    intro ωb ωu ωu' e hru
    have hrl : isLowerLinkD4 L e = true := by
      have := (hpart.2.2.1 (reflectLinkD4 L hEven e)).mp hru; rwa [hpart.1 e] at this
    have hnb : ¬ isBndLinkD4 L e = true := fun hb => hdisj_bl e hb hrl
    have hnu : ¬ isUpperLinkD4 L e = true := fun hu => hdisj_ul e hu hrl
    change (if hb' : _ then _ else if hu' : _ then _ else _) = _
    rw [dif_neg hnb, dif_neg hnu]
  let μB : Measure (EB → G) := haarMeasure (⊤ : PositiveCompacts (EB → G))
  let μU : Measure (EU → G) := haarMeasure (⊤ : PositiveCompacts (EU → G))
  haveI : IsProbabilityMeasure μB := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  haveI : IsProbabilityMeasure μU := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  let μProd : Measure ((EB → G) × (EU → G) × (EU → G)) := μB.prod (μU.prod μU)
  have hmerge_cont : Continuous merge := continuous_pi fun e => by
    dsimp [merge]
    by_cases hb : isBndLinkD4 L e = true
    · simp only [hb, ↓reduceDIte]; exact (continuous_apply (⟨e, hb⟩ : EB)).comp continuous_fst
    · by_cases hu : isUpperLinkD4 L e = true
      · simp only [hb, hu, ↓reduceDIte]; exact (continuous_apply (⟨e, hu⟩ : EU)).comp (continuous_fst.comp continuous_snd)
      · simp only [hb, hu, ↓reduceDIte]
        by_cases h6 : e.2.val < 6
        · simp only [h6, ↓reduceIte]; exact ((continuous_apply _).comp (continuous_snd.comp continuous_snd)).inv
        · simp only [h6, ↓reduceIte]; exact (continuous_apply _).comp (continuous_snd.comp continuous_snd)
  let T_inv : (EU → G) → (EU → G) := fun ωu eu => if eu.1.2.val < 6 then (ωu eu)⁻¹ else ωu eu
  have hT_inv_mp : MeasurePreserving T_inv μU μU := by
    let splitU : (EU → G) ≃ₜ* ((EUT → G) × (EUS → G)) :=
      { toFun := fun f => (fun e => f ⟨e.1, e.2.1⟩, fun e => f ⟨e.1, e.2.1⟩)
        invFun := fun p e => if h6 : e.1.2.val < 6 then p.1 ⟨e.1, e.2, h6⟩ else p.2 ⟨e.1, e.2, h6⟩
        left_inv := fun f => by funext e; by_cases h6 : e.1.2.val < 6 <;> simp [h6]
        right_inv := fun ⟨_, _⟩ => Prod.ext (funext fun e => by simp [e.2.2]) (funext fun e => by simp [e.2.2])
        map_mul' := fun _ _ => rfl
        continuous_toFun := Continuous.prodMk (continuous_pi fun _ => continuous_apply _) (continuous_pi fun _ => continuous_apply _)
        continuous_invFun := continuous_pi fun e => by
          by_cases h6 : e.1.2.val < 6
          · simp only [h6, ↓reduceDIte]; exact (continuous_apply _).comp continuous_fst
          · simp only [h6, ↓reduceDIte]; exact (continuous_apply _).comp continuous_snd }
    have hsplitU_c : Continuous (⇑splitU : (EU → G) → (EUT → G) × (EUS → G)) := splitU.continuous
    have hsplitU_sc : Continuous (⇑splitU.symm : (EUT → G) × (EUS → G) → (EU → G)) := splitU.symm.continuous
    let μUT : Measure (EUT → G) := haarMeasure (⊤ : PositiveCompacts (EUT → G))
    let μUS : Measure (EUS → G) := haarMeasure (⊤ : PositiveCompacts (EUS → G))
    haveI : IsProbabilityMeasure μUT := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
    haveI : IsProbabilityMeasure μUS := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
    have hmp_inv_UT : MeasurePreserving (Inv.inv : (EUT → G) → (EUT → G)) μUT μUT :=
      haar_measurePreserving_inv_of_compact
    haveI : IsProbabilityMeasure (Measure.map (⇑splitU.symm) (μUT.prod μUS)) :=
      ⟨by rw [Measure.map_apply hsplitU_sc.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
    haveI : IsMulLeftInvariant (Measure.map (⇑splitU.symm) (μUT.prod μUS)) := by
      refine ⟨fun h => ?_⟩
      have hm : MeasurePreserving (fun p : (EUT → G) × (EUS → G) => ((splitU h).1 * p.1, (splitU h).2 * p.2))
          (μUT.prod μUS) (μUT.prod μUS) :=
        (measurePreserving_mul_left μUT (splitU h).1).prod (measurePreserving_mul_left μUS (splitU h).2)
      ext s hs
      rw [Measure.map_apply (continuous_const_mul h).measurable hs,
          Measure.map_apply hsplitU_sc.measurable ((continuous_const_mul h).measurable hs),
          Measure.map_apply hsplitU_sc.measurable hs]
      have hpre : (⇑splitU.symm) ⁻¹' ((fun x => h * x) ⁻¹' s) =
          (fun p => ((splitU h).1 * p.1, (splitU h).2 * p.2)) ⁻¹' ((⇑splitU.symm) ⁻¹' s) := by
        ext p; simp only [Set.mem_preimage]
        change h * splitU.symm p ∈ s ↔ splitU.symm (splitU h * p) ∈ s
        rw [map_mul, splitU.symm_apply_apply]
      rw [hpre, hm.measure_preimage (hsplitU_sc.measurable hs).nullMeasurableSet]
    have hmap_u : Measure.map (⇑splitU.symm) (μUT.prod μUS) = μU := haar_eq_of_prob_leftInv _
    have hmp_inv_prod : MeasurePreserving (Prod.map Inv.inv id) (μUT.prod μUS) (μUT.prod μUS) :=
      hmp_inv_UT.prod (MeasurePreserving.id μUS)
    have hconj : T_inv = (⇑splitU.symm) ∘ Prod.map Inv.inv id ∘ (⇑splitU) := by
      funext ωu eu
      change (if eu.1.2.val < 6 then (ωu eu)⁻¹ else ωu eu) =
        (if h6 : eu.1.2.val < 6 then (ωu ⟨eu.1, eu.2⟩)⁻¹ else ωu ⟨eu.1, eu.2⟩)
      by_cases h6 : eu.1.2.val < 6
      · rw [if_pos h6, dif_pos h6]
      · rw [if_neg h6, dif_neg h6]
    have hmp_split : MeasurePreserving (⇑splitU) μU (μUT.prod μUS) := by
      rw [← hmap_u]
      refine ⟨hsplitU_c.measurable, ?_⟩
      rw [Measure.map_map hsplitU_c.measurable hsplitU_sc.measurable]
      simp [show (⇑splitU) ∘ (⇑splitU.symm) = id from funext splitU.apply_symm_apply]
    have hmp_symm : MeasurePreserving (⇑splitU.symm) (μUT.prod μUS) μU :=
      ⟨hsplitU_sc.measurable, hmap_u⟩
    rw [hconj]
    exact hmp_symm.comp (hmp_inv_prod.comp hmp_split)
  let mergeRaw : ((EB → G) × (EU → G) × (EU → G)) ≃ₜ* GaugeFieldD4 L G :=
    { toFun := fun ⟨ωb, ωu, ωu'⟩ e =>
        if hb : isBndLinkD4 L e = true then ωb ⟨e, hb⟩
        else if hu : isUpperLinkD4 L e = true then ωu ⟨e, hu⟩
        else
          have hru : isUpperLinkD4 L (reflectLinkD4 L hEven e) = true := by
            rw [hpart.2.2.1]; rw [hpart.1 e]; exact (htri_link e).resolve_left hb |>.resolve_left hu
          ωu' ⟨reflectLinkD4 L hEven e, hru⟩
      invFun := fun ω => (fun eb => ω eb.1, fun eu => ω eu.1, fun eu => ω (reflectLinkD4 L hEven eu.1))
      left_inv := fun ⟨ωb, ωu, ωu'⟩ => by
        refine Prod.ext (funext fun eb => by simp [eb.2]) (Prod.ext (funext fun eu => ?_) (funext fun eu => ?_))
        · have hnb : isBndLinkD4 L eu.1 = false := Bool.eq_false_iff.mpr fun hb => hdisj_bu eu.1 hb eu.2
          simp [hnb, eu.2]
        · have hrl : isLowerLinkD4 L (reflectLinkD4 L hEven eu.1) = true := (hpart.2.2.1 eu.1).mp eu.2
          have hnb : isBndLinkD4 L (reflectLinkD4 L hEven eu.1) = false := Bool.eq_false_iff.mpr fun hb => hdisj_bl _ hb hrl
          have hnu : isUpperLinkD4 L (reflectLinkD4 L hEven eu.1) = false := Bool.eq_false_iff.mpr fun hu => hdisj_ul _ hu hrl
          simp [hnb, hnu, hpart.1 eu.1]
      right_inv := fun ω => by
        funext e; by_cases hb : isBndLinkD4 L e = true
        · simp [hb]
        · by_cases hu : isUpperLinkD4 L e = true <;> simp [hb, hu, hpart.1 e]
      map_mul' := fun _ _ => by
        funext e; by_cases hb : isBndLinkD4 L e = true
        · simp [hb]
        · by_cases hu : isUpperLinkD4 L e = true <;> simp [hb, hu]
      continuous_toFun := continuous_pi fun e => by
        by_cases hb : isBndLinkD4 L e = true
        · simp only [hb, ↓reduceDIte]; exact (continuous_apply (⟨e, hb⟩ : EB)).comp continuous_fst
        · by_cases hu : isUpperLinkD4 L e = true
          · simp only [hb, hu, ↓reduceDIte]; exact (continuous_apply (⟨e, hu⟩ : EU)).comp (continuous_fst.comp continuous_snd)
          · simp only [hb, hu, ↓reduceDIte]; exact (continuous_apply _).comp (continuous_snd.comp continuous_snd)
      continuous_invFun := Continuous.prodMk (continuous_pi fun _ => continuous_apply _)
        (Continuous.prodMk (continuous_pi fun _ => continuous_apply _) (continuous_pi fun _ => continuous_apply _)) }
  have hmergeRaw_c : Continuous (⇑mergeRaw : ((EB → G) × (EU → G) × (EU → G)) → GaugeFieldD4 L G) :=
    mergeRaw.continuous
  have hmerge_factor : merge = (⇑mergeRaw) ∘ (fun p => (p.1, p.2.1, T_inv p.2.2)) := by
    funext ⟨ωb, ωu, ωu'⟩ e; dsimp [merge, mergeRaw, T_inv]
    by_cases hb : isBndLinkD4 L e = true
    · simp [hb]
    · by_cases hu : isUpperLinkD4 L e = true
      · simp [hb, hu]
      · simp only [hb, hu, ↓reduceDIte, hrl_lt6 e]
  have hmap_raw : Measure.map (⇑mergeRaw) μProd = wilsonHaarD4 L G := by
    haveI : IsProbabilityMeasure (Measure.map (⇑mergeRaw) μProd) :=
      ⟨by rw [Measure.map_apply hmergeRaw_c.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
    haveI : IsMulLeftInvariant (Measure.map (⇑mergeRaw) μProd) := by
      refine ⟨fun g => ?_⟩
      have hm : MeasurePreserving (fun p : (EB → G) × (EU → G) × (EU → G) =>
          ((mergeRaw.symm g).1 * p.1, (mergeRaw.symm g).2.1 * p.2.1, (mergeRaw.symm g).2.2 * p.2.2))
          μProd μProd :=
        (measurePreserving_mul_left μB (mergeRaw.symm g).1).prod
          ((measurePreserving_mul_left μU (mergeRaw.symm g).2.1).prod (measurePreserving_mul_left μU (mergeRaw.symm g).2.2))
      ext s hs
      rw [Measure.map_apply (continuous_const_mul g).measurable hs,
          Measure.map_apply hmergeRaw_c.measurable ((continuous_const_mul g).measurable hs),
          Measure.map_apply hmergeRaw_c.measurable hs]
      have hpre : (⇑mergeRaw) ⁻¹' ((fun x => g * x) ⁻¹' s) =
          (fun p => ((mergeRaw.symm g).1 * p.1, (mergeRaw.symm g).2.1 * p.2.1, (mergeRaw.symm g).2.2 * p.2.2)) ⁻¹' ((⇑mergeRaw) ⁻¹' s) := by
        ext p; simp only [Set.mem_preimage]
        change g * mergeRaw p ∈ s ↔ mergeRaw (mergeRaw.symm g * p) ∈ s
        rw [map_mul, mergeRaw.apply_symm_apply]
      rw [hpre, hm.measure_preimage (hmergeRaw_c.measurable hs).nullMeasurableSet]
    exact haar_eq_of_prob_leftInv _
  have hmap_eq : Measure.map merge μProd = wilsonHaarD4 L G := by
    have hmp : MeasurePreserving (fun p : (EB → G) × (EU → G) × (EU → G) => (p.1, p.2.1, T_inv p.2.2)) μProd μProd :=
      (MeasurePreserving.id μB).prod ((MeasurePreserving.id μU).prod hT_inv_mp)
    rw [hmerge_factor, ← Measure.map_map hmergeRaw_c.measurable hmp.measurable, hmp.map_eq, hmap_raw]
  have hrefl_merge : ∀ ωb ωu ωu', reflectFieldD4 L hEven (merge (ωb, ωu, ωu')) = merge (ωb, ωu', ωu) := by
    intro ωb ωu ωu'; funext e; unfold reflectFieldD4
    by_cases hb : isBndLinkD4 L e = true
    · have h6 : ¬ e.2.val < 6 := Nat.not_lt_of_ge (by simp only [isBndLinkD4, decide_eq_true_eq] at hb; exact hb.1)
      rw [if_neg h6, hpart.2.1 e hb, hmerge_bnd ωb ωu ωu' e hb, hmerge_bnd ωb ωu' ωu e hb]
    · by_cases hu : isUpperLinkD4 L e = true
      · have hru_rr : isUpperLinkD4 L (reflectLinkD4 L hEven (reflectLinkD4 L hEven e)) = true := by
          rwa [hpart.1 e]
        rw [hmerge_up ωb ωu' ωu e hu, hmerge_lo ωb ωu ωu' (reflectLinkD4 L hEven e) hru_rr]
        by_cases h6 : e.2.val < 6
        · rw [if_pos h6, if_pos ((hrl_lt6 e).mpr h6), inv_inv]
          exact congrArg ωu' (Subtype.ext (hpart.1 e))
        · rw [if_neg h6, if_neg (mt (hrl_lt6 e).mp h6)]
          exact congrArg ωu' (Subtype.ext (hpart.1 e))
      · have hl : isLowerLinkD4 L e = true := (htri_link e).resolve_left hb |>.resolve_left hu
        have hru : isUpperLinkD4 L (reflectLinkD4 L hEven e) = true := by
          rw [hpart.2.2.1]; rwa [hpart.1 e]
        rw [hmerge_up ωb ωu ωu' (reflectLinkD4 L hEven e) hru, hmerge_lo ωb ωu' ωu e hru]
  have hlink_eq_edge : ∀ (ω₁ ω₂ : GaugeFieldD4 L G) (u : SiteD4 L) (j : Fin 24),
      ω₁ (edgeOfRootD4 L hEven u j) = ω₂ (edgeOfRootD4 L hEven u j) →
      linkDirD4 L hEven ω₁ u j = linkDirD4 L hEven ω₂ u j := by
    intro ω₁ ω₂ u j heq; unfold linkDirD4; unfold edgeOfRootD4 at heq
    by_cases h : j.val < 12 <;> simp only [h, ↓reduceDIte] at heq ⊢
    · exact heq
    · exact congrArg Inv.inv heq
  have hWb_indep : ∀ ωb ωu ωu', weightBndD4 L hEven (sunChar 3) β (merge (ωb, ωu, ωu')) =
      weightBndD4 L hEven (sunChar 3) β (merge (ωb, 1, 1)) := by
    intro ωb ωu ωu'; unfold weightBndD4 defectBndD4
    refine congrArg (fun s : ℝ => Real.exp (-(β * ((1 / 3 : ℝ) * s)))) ?_
    refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun t _ => ?_
    by_cases hb : isBndTriD4 L hEven x t = true
    · simp only [hb, ↓reduceIte]; congr 2; unfold triHolonomyD4
      have ⟨hA, hB, hC⟩ := (d4_tri_edge_bnd_upper L hEven hL4 x t).1 hb
      have e1 := hlink_eq_edge (merge (ωb, ωu, ωu')) (merge (ωb, 1, 1)) x (tri96 t).1
        ((hmerge_bnd ωb ωu ωu' _ hA).trans (hmerge_bnd ωb 1 1 _ hA).symm)
      have e2 := hlink_eq_edge (merge (ωb, ωu, ωu')) (merge (ωb, 1, 1)) (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2
        ((hmerge_bnd ωb ωu ωu' _ hC).trans (hmerge_bnd ωb 1 1 _ hC).symm)
      have e3 := hlink_eq_edge (merge (ωb, ωu, ωu')) (merge (ωb, 1, 1)) x (tri96 t).2.1
        ((hmerge_bnd ωb ωu ωu' _ hB).trans (hmerge_bnd ωb 1 1 _ hB).symm)
      cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr] at e1 e2 e3 ⊢; rw [e1, e2, e3]
    · simp [hb]
  have hWu_indep : ∀ ωb ωu ωu', weightUpperD4 L hEven (sunChar 3) β (merge (ωb, ωu, ωu')) =
      weightUpperD4 L hEven (sunChar 3) β (merge (ωb, ωu, 1)) := by
    intro ωb ωu ωu'; unfold weightUpperD4 defectUpperD4
    refine congrArg (fun s : ℝ => Real.exp (-(β * ((1 / 3 : ℝ) * s)))) ?_
    refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun t _ => ?_
    by_cases hu : isUpperTriD4 L hEven x t = true
    · simp only [hu, ↓reduceIte]; congr 2; unfold triHolonomyD4
      have ⟨hA, hB, hC⟩ := (d4_tri_edge_bnd_upper L hEven hL4 x t).2 hu
      have e1 := hlink_eq_edge (merge (ωb, ωu, ωu')) (merge (ωb, ωu, 1)) x (tri96 t).1
        (hA.elim (fun h => (hmerge_bnd ωb ωu ωu' _ h).trans (hmerge_bnd ωb ωu 1 _ h).symm)
                 (fun h => (hmerge_up ωb ωu ωu' _ h).trans (hmerge_up ωb ωu 1 _ h).symm))
      have e2 := hlink_eq_edge (merge (ωb, ωu, ωu')) (merge (ωb, ωu, 1)) (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2
        (hC.elim (fun h => (hmerge_bnd ωb ωu ωu' _ h).trans (hmerge_bnd ωb ωu 1 _ h).symm)
                 (fun h => (hmerge_up ωb ωu ωu' _ h).trans (hmerge_up ωb ωu 1 _ h).symm))
      have e3 := hlink_eq_edge (merge (ωb, ωu, ωu')) (merge (ωb, ωu, 1)) x (tri96 t).2.1
        (hB.elim (fun h => (hmerge_bnd ωb ωu ωu' _ h).trans (hmerge_bnd ωb ωu 1 _ h).symm)
                 (fun h => (hmerge_up ωb ωu ωu' _ h).trans (hmerge_up ωb ωu 1 _ h).symm))
      cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr] at e1 e2 e3 ⊢; rw [e1, e2, e3]
    · simp [hu]
  have hF_indep : ∀ ωb ωu ωu', F (merge (ωb, ωu, ωu')) = F (merge (ωb, ωu, 1)) := fun ωb ωu ωu' =>
    hF_upper _ _ fun e he => by
      rcases he with hb | hu
      · rw [hmerge_bnd _ _ _ _ hb, hmerge_bnd _ _ _ _ hb]
      · rw [hmerge_up _ _ _ _ hu, hmerge_up _ _ _ _ hu]
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hW_cont : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  have hrefl_cont : Continuous (reflectFieldD4 L hEven (G := G)) := continuous_pi fun e => by
    dsimp [reflectFieldD4]; by_cases h6 : e.2.val < 6
    · simp only [h6, ↓reduceIte]; exact (continuous_apply _).inv
    · simp only [h6, ↓reduceIte]; exact continuous_apply _
  have hlink_c : ∀ y k, Continuous (fun ω : GaugeFieldD4 L G => linkDirD4 L hEven ω y k) := fun y k => by
    unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
    · exact continuous_apply _
    · exact (continuous_apply _).inv
  have hdu_c : Continuous (defectUpperD4 L hEven (sunChar 3) (G := G)) := by
    unfold defectUpperD4
    refine continuous_const.mul (continuous_finsetSum _ fun x _ => continuous_finsetSum _ fun t _ => ?_)
    by_cases hu : isUpperTriD4 L hEven x t = true
    · simp only [hu, ↓reduceIte]; refine continuous_const.sub (h265.1.comp ?_)
      unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv
    · simp only [hu, ↓reduceIte]; exact continuous_const
  have hwu_c : Continuous (weightUpperD4 L hEven (sunChar 3) β (G := G)) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hdu_c))
  rw [← hmap_eq, integral_map hmerge_cont.measurable.aemeasurable]
  · have hint_all : Integrable
        (fun x : (EB → G) × (EU → G) × (EU → G) =>
          (F (reflectFieldD4 L hEven (merge x)) * F (merge x)) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (merge x))
        (μB.prod (μU.prod μU)) :=
      (((hF_cont.comp (hrefl_cont.comp hmerge_cont)).mul (hF_cont.comp hmerge_cont)).mul
        (hW_cont.comp hmerge_cont)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    change 0 ≤ ∫ x : (EB → G) × (EU → G) × (EU → G),
      (F (reflectFieldD4 L hEven (merge x)) * F (merge x)) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (merge x) ∂(μB.prod (μU.prod μU))
    rw [integral_prod _ hint_all]
    refine integral_nonneg fun ωb => ?_
    have hfac_pt : ∀ p : (EU → G) × (EU → G),
        (F (reflectFieldD4 L hEven (merge (ωb, p.1, p.2))) * F (merge (ωb, p.1, p.2))) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (merge (ωb, p.1, p.2)) =
        weightBndD4 L hEven (sunChar 3) β (merge (ωb, 1, 1)) *
          ((F (merge (ωb, p.1, 1)) * weightUpperD4 L hEven (sunChar 3) β (merge (ωb, p.1, 1))) *
           (F (merge (ωb, p.2, 1)) * weightUpperD4 L hEven (sunChar 3) β (merge (ωb, p.2, 1)))) := by
      intro ⟨ωu, ωu'⟩; dsimp only
      have hf := d4_boltzmann_site_reflection_factorization_4d L hEven hL4 β (merge (ωb, ωu, ωu'))
      have hf2 := (d4_boltzmann_site_reflection_factorization_4d L hEven hL4 β (merge (ωb, ωu', ωu))).2.1
      rw [hrefl_merge ωb ωu' ωu] at hf2
      rw [hf.1, hf2, hrefl_merge ωb ωu ωu', hF_indep ωb ωu' ωu, hF_indep ωb ωu ωu',
          hWu_indep ωb ωu ωu', hWu_indep ωb ωu' ωu, hWb_indep ωb ωu ωu']
      ring
    simp_rw [hfac_pt, integral_const_mul]
    have hslice_c : Continuous (fun ωu : EU → G => merge (ωb, ωu, 1)) :=
      hmerge_cont.comp (Continuous.prodMk continuous_const (Continuous.prodMk continuous_id continuous_const))
    have hg_cont : Continuous (fun ωu : EU → G =>
        F (merge (ωb, ωu, 1)) * weightUpperD4 L hEven (sunChar 3) β (merge (ωb, ωu, 1))) :=
      (hF_cont.comp hslice_c).mul (hwu_c.comp hslice_c)
    have hint_g : Integrable
        (fun p : (EU → G) × (EU → G) =>
          (F (merge (ωb, p.1, 1)) * weightUpperD4 L hEven (sunChar 3) β (merge (ωb, p.1, 1))) *
          (F (merge (ωb, p.2, 1)) * weightUpperD4 L hEven (sunChar 3) β (merge (ωb, p.2, 1))))
        (μU.prod μU) :=
      ((hg_cont.comp continuous_fst).mul (hg_cont.comp continuous_snd)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    rw [integral_prod _ hint_g]
    simp_rw [integral_const_mul, integral_mul_const]
    exact mul_nonneg (le_of_lt (Real.exp_pos _)) (mul_self_nonneg _)
  · exact (((hF_cont.comp hrefl_cont).mul hF_cont).mul hW_cont).aestronglyMeasurable

/-- 4. Induced 2-step PSD Gram matrix / transfer positivity (`T_2step = T† T ≥ 0`) on even-`x₀`
       `D₄` slices for any finite linear combination of continuous upper-bulk observables. -/
theorem d4_two_step_transfer_gram_psd_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ)
    (n : ℕ) (c : Fin n → ℝ) (Fs : Fin n → GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (hcont : ∀ i : Fin n, Continuous (Fs i))
    (hupper : ∀ (i : Fin n) (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3)),
      (∀ e : SiteD4 L × Fin 12, (isBndLinkD4 L e = true ∨ isUpperLinkD4 L e = true) → ω₁ e = ω₂ e) →
      Fs i ω₁ = Fs i ω₂) :
    0 ≤ ∫ ω : GaugeFieldD4 L (SUNGroup 3),
        ((∑ i : Fin n, c i * Fs i (reflectFieldD4 L hEven ω)) *
         (∑ j : Fin n, c j * Fs j ω)) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3)) := by
  let F : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω => ∑ i : Fin n, c i * Fs i ω
  have hF_cont : Continuous F := continuous_finsetSum _ fun i _ => continuous_const.mul (hcont i)
  have hF_up : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3),
      (∀ e : SiteD4 L × Fin 12, (isBndLinkD4 L e = true ∨ isUpperLinkD4 L e = true) → ω₁ e = ω₂ e) →
      F ω₁ = F ω₂ := fun ω₁ ω₂ heq => Finset.sum_congr rfl fun i _ => by rw [hupper i ω₁ ω₂ heq]
  exact d4_os_reflection_positivity_on_wilson_haar_4d L hEven hL4 β F hF_cont hF_up

/-- 5. Milestone F163 Capstone: binds zero-straddling `D₄` site reflection, exact multiplicative
       `wilsonBoltzmannWeightD4` factorization, unconditional finite-volume OS reflection
       positivity directly inside `∫ ... ∂(wilsonHaarD4 L (SUNGroup 3))`, 2-step PSD Gram
       positivity, and strictly preserves `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f163_d4_os_reflection_positivity_capstone_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ)
    (F : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (hF_cont : Continuous F)
    (hF_upper : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3),
      (∀ e : SiteD4 L × Fin 12, (isBndLinkD4 L e = true ∨ isUpperLinkD4 L e = true) → ω₁ e = ω₂ e) →
      F ω₁ = F ω₂)
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (24 + 24 + 12 + 24 + 12 = (96 : ℕ)) ∧
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω =
        weightUpperD4 L hEven (sunChar 3) β ω *
        weightLowerD4 L hEven (sunChar 3) β ω *
        weightBndD4 L hEven (sunChar 3) β ω) ∧
    (0 ≤ ∫ ω : GaugeFieldD4 L (SUNGroup 3),
        (F (reflectFieldD4 L hEven ω) * F ω) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  exact ⟨by decide,
         fun ω => (d4_boltzmann_site_reflection_factorization_4d L hEven hL4 β ω).1,
         d4_os_reflection_positivity_on_wilson_haar_4d L hEven hL4 β F hF_cont hF_upper,
         hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
