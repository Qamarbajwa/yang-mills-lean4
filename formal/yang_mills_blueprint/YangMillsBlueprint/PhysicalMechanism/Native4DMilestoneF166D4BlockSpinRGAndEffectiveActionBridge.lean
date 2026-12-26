import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Group
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF158AsymptoticFreedomRGRecursionAndRemainderBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge

/-!
# Milestone F166 (Option A — 1-Step `D₄` Block-Spin RG on `wilsonHaarD4`)

Constructs the exact 1-step disjoint 2-link `D₄` block-spin renormalization-group map
`L → L/2` on `wilsonHaarD4 L (SUNGroup 3)` / `wilsonBoltzmannWeightD4`, with **all four**
geometric and epistemic guards enforced unconditionally:

1. **Divisibility Guard (`4 ∣ L`):** Every theorem requires `∃ k, 2 ≤ k ∧ L = 4 * k`,
   so both `L` and `L / 2` satisfy `Even ∧ 4 ≤ ·` and `SiteD4 (L / 2)` closes strictly under
   periodic wraparound without root collapse.
2. **Disjoint 2-Link Block-Spin Map (`d4_block_spin_disjoint_and_gauge_covariant_4d`):**
   Maps coarse site `y : SiteD4 (L / 2)` to fine site `2 * y : SiteD4 L` and coarse positive
   link `(y, r)` (`r : Fin 12`) to `V(y, r) = U(2 * y, r) * U(2 * y + r, r)`.
   Proves `100%` pairwise disjointness across all coarse edges (`leg 1` has all 4 coords even,
   `leg 2` has exactly 2 odd coords), exact `2`-step closure `2 * y + r + r = 2 * (y + r)`
   mod `L = 4 * k`, exact gauge covariance (`g_coarse y = g (2 * y)`), and exact Haar
   pushforward preservation (`d4_block_spin_haar_measure_preserving_4d`).
3. **Exact 1-Step Effective Weight (`d4_effective_weight_partition_pos_and_gauge_inv_4d`):**
   Defines the exact fiber-integrated 1-step effective Boltzmann weight `effWeightD4` over the
   independent fiber `(U₂, U_rem)` with `U₁ = V * U₂⁻¹`, proving:
   - Exact partition-function preservation: `∫ V, effWeightD4 V ∂μ_{L/2} = wilsonPartitionD4 L`
   - Strict positivity, upper bound `≤ 1`, and continuity: `0 < effWeightD4 V ≤ 1`
   - Exact coarse gauge invariance: `effWeightD4 (V^{g_c}) = effWeightD4 V` via fine gauge lift
     `extendGaugeD4` + compact-group left+right Haar invariance.
4. **Honest `F158` Coupling-Step Wiring (`d4_block_spin_f158_coupling_step_wiring_4d`):**
   Defines the exact additive log-ratio defect
   `effActionDefectD4 V = -log (effWeightD4 V) - wilsonActionD4 (L / 2) (β - Δ) V`
   (non-singular at `V = 1`) and proves
   `effWeightD4 V = wilsonBoltzmannWeightD4 (L / 2) (β - Δ) V * exp (-effActionDefectD4 V)`.
   When `S₁(V) > 0` and `rem(V) := effActionDefectD4 V / S₁(V)` satisfies `-δ ≤ rem(V) ≤ δ`
   with `δ < Δ < β - δ`, it feeds directly into `F158`'s `rg_inverse_coupling_step_4d`.
   **Uniform-in-`(L, V)` smallness of `rem(V)` remains strictly OPEN** under
   `WitnessBoundSUN3Tier2HorizonLock true false false` (`FLAG2` / `FLAG3` / Clay YM open).

Zero `sorry`, zero `admit`, zero `axiom`, zero `opaque`, zero `unsafe`, zero `omega`,
zero `field_simp`, zero `lemma`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF158AsymptoticFreedomRGRecursionAndRemainderBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge

/-! ## 1. Divisibility Helpers (`4 ∣ L`, `8 ≤ L`), Doubled Sites & `O(1)` Disjoint Edge Split -/

private theorem div4_facts (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) :
    Even L ∧ 4 ≤ L ∧ Even (L / 2) ∧ 4 ≤ L / 2 ∧ 2 * (L / 2) = L ∧ NeZero L ∧ NeZero (L / 2) := by
  rcases h4 with ⟨k, hk, hL⟩
  have hhalf : L / 2 = 2 * k := by
    rw [hL, show 4 * k = 2 * (2 * k) by ring, Nat.mul_div_right _ (by decide : 0 < 2)]
  exact ⟨⟨2 * k, by rw [hL]; ring⟩,
         by rw [hL]; linarith,
         ⟨k, by rw [hhalf]; ring⟩,
         by rw [hhalf]; linarith,
         by rw [hhalf, hL]; ring,
         ⟨by rw [hL]; linarith⟩,
         ⟨by rw [hhalf]; linarith⟩⟩

private theorem div2_lt_half (L a : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (ha : a < L) :
    a / 2 < L / 2 := by
  have h2L : 2 * (L / 2) = L := (div4_facts L h4).2.2.2.2.1
  exact Nat.div_lt_of_lt_mul (by rwa [h2L])

/-- Coarse-to-fine site doubling `y ↦ 2 * y` from `SiteD4 (L / 2)` into `SiteD4 L`. -/
def doubleSiteD4 (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (y : SiteD4 (L / 2)) : SiteD4 L :=
  have h2L : 2 * (L / 2) = L := (div4_facts L h4).2.2.2.2.1
  ⟨(⟨2 * y.1.1.val, by have := y.1.1.isLt; linarith⟩,
    ⟨2 * y.1.2.1.val, by have := y.1.2.1.isLt; linarith⟩,
    ⟨2 * y.1.2.2.1.val, by have := y.1.2.2.1.isLt; linarith⟩,
    ⟨2 * y.1.2.2.2.val, by have := y.1.2.2.2.isLt; linarith⟩),
   ⟨y.1.1.val + y.1.2.1.val + y.1.2.2.1.val + y.1.2.2.2.val, by ring⟩⟩

/-- Exact decidable predicate characterizing fine sites in the image of `doubleSiteD4 L h4`. -/
def isDoubleSiteD4 (L : ℕ) (x : SiteD4 L) : Bool :=
  decide (x.1.1.val % 2 = 0 ∧ x.1.2.1.val % 2 = 0 ∧ x.1.2.2.1.val % 2 = 0 ∧
          x.1.2.2.2.val % 2 = 0 ∧
          (x.1.1.val / 2 + x.1.2.1.val / 2 + x.1.2.2.1.val / 2 + x.1.2.2.2.val / 2) % 2 = 0)

/-- Exact `O(1)` inverse of `doubleSiteD4` on doubled sites. -/
def halfSiteD4 (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (x : SiteD4 L)
    (hx : isDoubleSiteD4 L x = true) : SiteD4 (L / 2) :=
  have hd := of_decide_eq_true hx
  ⟨(⟨x.1.1.val / 2, div2_lt_half L x.1.1.val h4 x.1.1.isLt⟩,
    ⟨x.1.2.1.val / 2, div2_lt_half L x.1.2.1.val h4 x.1.2.1.isLt⟩,
    ⟨x.1.2.2.1.val / 2, div2_lt_half L x.1.2.2.1.val h4 x.1.2.2.1.isLt⟩,
    ⟨x.1.2.2.2.val / 2, div2_lt_half L x.1.2.2.2.val h4 x.1.2.2.2.isLt⟩),
   Nat.even_iff.mpr hd.2.2.2.2⟩

/-- Lift any coarse gauge transformation `gc : SiteD4 (L / 2) → G` to fine `SiteD4 L → G`
    by setting `g (2 * y) = gc y` and `g z = 1` on all other fine sites. -/
def extendGaugeD4 (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) {G : Type*} [One G]
    (gc : SiteD4 (L / 2) → G) (x : SiteD4 L) : G :=
  if h : isDoubleSiteD4 L x = true then gc (halfSiteD4 L h4 x h) else 1

/-- Coarse-link leg 1 in fine lattice: `(2 * y, r)` (base site has all 4 coords even). -/
def fineEdge1D4 (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (ec : SiteD4 (L / 2) × Fin 12) : SiteD4 L × Fin 12 :=
  (doubleSiteD4 L h4 ec.1, ec.2)

/-- Coarse-link leg 2 in fine lattice: `(2 * y + r, r)` (base site has exactly 2 odd coords). -/
def fineEdge2D4 (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (ec : SiteD4 (L / 2) × Fin 12) : SiteD4 L × Fin 12 :=
  (shiftSiteD4 L hEven (doubleSiteD4 L h4 ec.1) ⟨ec.2.val, lt_trans ec.2.isLt (by decide)⟩, ec.2)

/-- `O(1)` computable boolean tag for leg-1 fine edges. -/
def isFineEdge1D4 (L : ℕ) (e : SiteD4 L × Fin 12) : Bool :=
  isDoubleSiteD4 L e.1

/-- `O(1)` computable boolean tag for leg-2 fine edges. -/
def isFineEdge2D4 (L : ℕ) [NeZero L] (hEven : Even L) (e : SiteD4 L × Fin 12) : Bool :=
  isDoubleSiteD4 L (shiftSiteD4 L hEven e.1 (negRootD4 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩))

/-- Remaining `7/8` of fine edges outside all 2-link block-spin paths. -/
abbrev RemEdgeD4 (L : ℕ) [NeZero L] (hEven : Even L) :=
  { e : SiteD4 L × Fin 12 // isFineEdge1D4 L e = false ∧ isFineEdge2D4 L hEven e = false }

/-- Disjoint 2-link `D₄` block-spin map `V(y, r) = U(2 * y, r) * U(2 * y + r, r)`. -/
def blockSpinD4 (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    {G : Type*} [Mul G] (ω : GaugeFieldD4 L G) : GaugeFieldD4 (L / 2) G :=
  fun ec => ω (fineEdge1D4 L h4 ec) * ω (fineEdge2D4 L hEven h4 ec)

/-! ## 2. Exact Geometric Facts: Injectivity, Disjointness, `2`-Step Closure & Gauge Lift -/

private theorem rootD4_pos_has_odd_coord : ∀ r : Fin 12,
    ∃ μ : Fin 4, rootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩ μ % 2 ≠ 0 := by decide

private theorem rootD4_negRoot_eq : ∀ (k : Fin 24) (μ : Fin 4),
    rootD4 (negRootD4 k) μ = -rootD4 k μ := by decide

private theorem negRootD4_invol : ∀ k : Fin 24, negRootD4 (negRootD4 k) = k := by decide

private theorem stepCoordD4_parity_int (L : ℕ) [NeZero L] (hEven : Even L)
    (i : Fin L) (δ : ℤ) :
    ((stepCoordD4 L i δ).val : ℤ) % 2 = ((i.val : ℤ) + δ) % 2 := by
  have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
  have hcast : ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) := by
    unfold stepCoordD4; dsimp
    exact Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt hLpos))
  rw [hcast]
  rcases hEven with ⟨m, hm⟩
  have hq : ((i.val : ℤ) + δ) = ((i.val : ℤ) + δ) % (L : ℤ) + (L : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ)) :=
    (Int.emod_add_mul_ediv ((i.val : ℤ) + δ) (L : ℤ)).symm
  have hL2 : (L : ℤ) = 2 * (m : ℤ) := by exact_mod_cast (by linarith : L = 2 * m)
  have h2 : (((i.val : ℤ) + δ) % (L : ℤ) + (L : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ))) % 2 =
      (((i.val : ℤ) + δ) % (L : ℤ)) % 2 := by
    have hmul : (L : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ)) =
        2 * ((m : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ))) := by
      calc (L : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ))
          = (2 * (m : ℤ)) * (((i.val : ℤ) + δ) / (L : ℤ)) := by rw [hL2]
        _ = 2 * ((m : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ))) := by ring
    rw [hmul]
    exact Int.add_mul_emod_self_left _ _ _
  rw [← hq] at h2; exact h2.symm

private theorem stepCoordD4_double_twice (L : ℕ) [NeZero L] (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (i : Fin (L / 2)) (δ : ℤ) :
    have : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
    stepCoordD4 L (stepCoordD4 L ⟨2 * i.val, by have := (div4_facts L h4).2.2.2.2.1; have := i.isLt; linarith⟩ δ) δ =
      ⟨2 * (stepCoordD4 (L / 2) i δ).val, by
        have := (div4_facts L h4).2.2.2.2.1; have := (stepCoordD4 (L / 2) i δ).isLt; linarith⟩ := by
  have hf := div4_facts L h4
  have : NeZero (L / 2) := hf.2.2.2.2.2.2
  have h2L : 2 * (L / 2) = L := hf.2.2.2.2.1
  have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
  have hLcpos : (0 : ℤ) < ((L / 2 : ℕ) : ℤ) := Int.natCast_pos.mpr (Nat.pos_of_ne_zero hf.2.2.2.2.2.2.out)
  apply Fin.ext
  unfold stepCoordD4; dsimp
  change Int.toNat (((((((2 * i.val : ℕ) : ℤ) + δ) % (L : ℤ)).toNat : ℤ) + δ) % (L : ℤ)) =
      2 * Int.toNat (((i.val : ℤ) + δ) % ((L / 2 : ℕ) : ℤ))
  have hnn1 : 0 ≤ (((2 * i.val : ℕ) : ℤ) + δ) % (L : ℤ) := Int.emod_nonneg _ (ne_of_gt hLpos)
  rw [Int.toNat_of_nonneg hnn1]
  have hstep12 : ((((2 * i.val : ℕ) : ℤ) + δ) % (L : ℤ) + δ) % (L : ℤ) =
      (2 * ((i.val : ℤ) + δ)) % (L : ℤ) := by
    rw [Int.add_emod, Int.emod_emod, ← Int.add_emod]
    congr 1; push_cast; ring
  have h2eq : (L : ℤ) = 2 * ((L / 2 : ℕ) : ℤ) := by exact_mod_cast h2L.symm
  have hmul : (2 * ((i.val : ℤ) + δ)) % (L : ℤ) = 2 * (((i.val : ℤ) + δ) % ((L / 2 : ℕ) : ℤ)) := by
    rw [h2eq]; exact Int.mul_emod_mul_of_pos ((i.val : ℤ) + δ) ((L / 2 : ℕ) : ℤ) (by norm_num)
  have hnn_c : 0 ≤ ((i.val : ℤ) + δ) % ((L / 2 : ℕ) : ℤ) := Int.emod_nonneg _ (ne_of_gt hLcpos)
  change ((((((2 * i.val : ℕ) : ℤ) + δ) % (L : ℤ)) + δ) % (L : ℤ)).toNat = _
  rw [hstep12, hmul, Int.toNat_mul (by norm_num : (0 : ℤ) ≤ 2) hnn_c]
  rfl

private theorem isDoubleSiteD4_double (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (y : SiteD4 (L / 2)) :
    isDoubleSiteD4 L (doubleSiteD4 L h4 y) = true := by
  apply decide_eq_true
  refine ⟨Nat.mul_mod_right 2 _, Nat.mul_mod_right 2 _, Nat.mul_mod_right 2 _,
          Nat.mul_mod_right 2 _, ?_⟩
  simp only [doubleSiteD4, Nat.mul_div_right _ (by decide : 0 < 2)]
  exact Nat.even_iff.mp y.2

private theorem halfSiteD4_double (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (y : SiteD4 (L / 2)) (h : isDoubleSiteD4 L (doubleSiteD4 L h4 y) = true) :
    halfSiteD4 L h4 (doubleSiteD4 L h4 y) h = y := by
  apply Subtype.ext
  exact Prod.ext (Fin.ext (Nat.mul_div_right y.1.1.val (by decide : 0 < 2)))
    (Prod.ext (Fin.ext (Nat.mul_div_right y.1.2.1.val (by decide : 0 < 2)))
      (Prod.ext (Fin.ext (Nat.mul_div_right y.1.2.2.1.val (by decide : 0 < 2)))
                (Fin.ext (Nat.mul_div_right y.1.2.2.2.val (by decide : 0 < 2)))))

private theorem doubleSiteD4_half (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (x : SiteD4 L) (hx : isDoubleSiteD4 L x = true) :
    doubleSiteD4 L h4 (halfSiteD4 L h4 x hx) = x := by
  have hd := of_decide_eq_true hx
  have hmul : ∀ n : ℕ, n % 2 = 0 → 2 * (n / 2) = n := fun n hn => by
    have := Nat.div_add_mod n 2; rw [hn, add_zero] at this; exact this
  apply Subtype.ext
  exact Prod.ext (Fin.ext (hmul x.1.1.val hd.1))
    (Prod.ext (Fin.ext (hmul x.1.2.1.val hd.2.1))
      (Prod.ext (Fin.ext (hmul x.1.2.2.1.val hd.2.2.1))
                (Fin.ext (hmul x.1.2.2.2.val hd.2.2.2.1))))

theorem doubleSiteD4_inj (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    {y₁ y₂ : SiteD4 (L / 2)} (h : doubleSiteD4 L h4 y₁ = doubleSiteD4 L h4 y₂) :
    y₁ = y₂ := by
  have hv := congrArg Subtype.val h
  have h0 : 2 * y₁.1.1.val = 2 * y₂.1.1.val := congrArg (fun p => p.1.val) hv
  have h1 : 2 * y₁.1.2.1.val = 2 * y₂.1.2.1.val := congrArg (fun p => p.2.1.val) hv
  have h2 : 2 * y₁.1.2.2.1.val = 2 * y₂.1.2.2.1.val := congrArg (fun p => p.2.2.1.val) hv
  have h3 : 2 * y₁.1.2.2.2.val = 2 * y₂.1.2.2.2.val := congrArg (fun p => p.2.2.2.val) hv
  apply Subtype.ext
  exact Prod.ext (Fin.ext (by linarith))
    (Prod.ext (Fin.ext (by linarith))
      (Prod.ext (Fin.ext (by linarith)) (Fin.ext (by linarith))))

theorem fineEdge1D4_inj (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    {e₁ e₂ : SiteD4 (L / 2) × Fin 12} (h : fineEdge1D4 L h4 e₁ = fineEdge1D4 L h4 e₂) :
    e₁ = e₂ :=
  Prod.ext (doubleSiteD4_inj L h4 (congrArg (fun p : SiteD4 L × Fin 12 => p.1) h))
           (congrArg (fun p : SiteD4 L × Fin 12 => p.2) h)

theorem fineEdge2D4_inj (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    {e₁ e₂ : SiteD4 (L / 2) × Fin 12} (h : fineEdge2D4 L hEven h4 e₁ = fineEdge2D4 L hEven h4 e₂) :
    e₁ = e₂ := by
  rcases e₁ with ⟨y₁, r₁⟩
  rcases e₂ with ⟨y₂, r₂⟩
  have hd : r₁ = r₂ := congrArg (fun p : SiteD4 L × Fin 12 => p.2) h
  subst hd
  have hf : shiftSiteD4 L hEven (doubleSiteD4 L h4 y₁) ⟨r₁.val, lt_trans r₁.isLt (by decide)⟩ =
      shiftSiteD4 L hEven (doubleSiteD4 L h4 y₂) ⟨r₁.val, lt_trans r₁.isLt (by decide)⟩ :=
    congrArg (fun p : SiteD4 L × Fin 12 => p.1) h
  have hback := congrArg (fun u => shiftSiteD4 L hEven u (negRootD4 ⟨r₁.val, lt_trans r₁.isLt (by decide)⟩)) hf
  rw [shiftSiteD4_neg_cancel, shiftSiteD4_neg_cancel] at hback
  exact Prod.ext (doubleSiteD4_inj L h4 hback) rfl

theorem shift_doubleSiteD4_ne_double (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (y : SiteD4 (L / 2)) (r : Fin 12) :
    isDoubleSiteD4 L (shiftSiteD4 L hEven (doubleSiteD4 L h4 y) ⟨r.val, lt_trans r.isLt (by decide)⟩) = false := by
  apply Bool.eq_false_iff.mpr
  intro ht
  have hd := of_decide_eq_true ht
  obtain ⟨μ, hodd⟩ := rootD4_pos_has_odd_coord r
  have h2L : 2 * (L / 2) = L := (div4_facts L h4).2.2.2.2.1
  have hpar : ∀ (i : Fin (L / 2)) (δ : ℤ),
      (stepCoordD4 L ⟨2 * i.val, by have := i.isLt; linarith⟩ δ).val % 2 = 0 →
      δ % 2 = 0 := by
    intro i δ hz
    have hlt : 2 * i.val < L := by have := i.isLt; linarith
    have h1 := stepCoordD4_parity_int L hEven ⟨2 * i.val, hlt⟩ δ
    have hz_i : ((stepCoordD4 L ⟨2 * i.val, hlt⟩ δ).val : ℤ) % 2 = 0 := by exact_mod_cast hz
    rw [hz_i] at h1
    have h2 : (((2 * i.val : ℕ) : ℤ) + δ) % 2 = δ % 2 := by
      have : ((2 * i.val : ℕ) : ℤ) + δ = δ + 2 * (i.val : ℤ) := by push_cast; ring
      rw [this]; exact Int.add_mul_emod_self_left _ _ _
    rw [h2] at h1; exact h1.symm
  fin_cases μ
  · exact hodd (hpar y.1.1 (rootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩ 0) hd.1)
  · exact hodd (hpar y.1.2.1 (rootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩ 1) hd.2.1)
  · exact hodd (hpar y.1.2.2.1 (rootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩ 2) hd.2.2.1)
  · exact hodd (hpar y.1.2.2.2 (rootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩ 3) hd.2.2.2.1)

theorem fineEdge1D4_ne_fineEdge2D4 (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (e₁ e₂ : SiteD4 (L / 2) × Fin 12) :
    fineEdge1D4 L h4 e₁ ≠ fineEdge2D4 L hEven h4 e₂ := by
  intro heq
  have hs : doubleSiteD4 L h4 e₁.1 =
      shiftSiteD4 L hEven (doubleSiteD4 L h4 e₂.1) ⟨e₂.2.val, lt_trans e₂.2.isLt (by decide)⟩ :=
    congrArg (fun p : SiteD4 L × Fin 12 => p.1) heq
  have htrue := isDoubleSiteD4_double L h4 e₁.1
  rw [hs, shift_doubleSiteD4_ne_double L hEven h4 e₂.1 e₂.2] at htrue
  exact Bool.false_ne_true htrue

private theorem isFineEdge1_not_isFineEdge2 (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (e : SiteD4 L × Fin 12)
    (h1 : isFineEdge1D4 L e = true) :
    isFineEdge2D4 L hEven e = false := by
  let y := halfSiteD4 L h4 e.1 h1
  have hy : e.1 = doubleSiteD4 L h4 y := (doubleSiteD4_half L h4 e.1 h1).symm
  unfold isFineEdge2D4; rw [hy]
  apply Bool.eq_false_iff.mpr; intro ht
  have hd := of_decide_eq_true ht
  obtain ⟨μ, hodd⟩ := rootD4_pos_has_odd_coord e.2
  have hneg : ∀ μ' : Fin 4,
      rootD4 (negRootD4 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) μ' =
        -rootD4 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩ μ' :=
    fun μ' => rootD4_negRoot_eq ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩ μ'
  have h2L : 2 * (L / 2) = L := (div4_facts L h4).2.2.2.2.1
  have hpar : ∀ (i : Fin (L / 2)) (δ : ℤ),
      (stepCoordD4 L ⟨2 * i.val, by have := i.isLt; linarith⟩ (-δ)).val % 2 = 0 →
      δ % 2 = 0 := by
    intro i δ hz
    have hlt : 2 * i.val < L := by have := i.isLt; linarith
    have h1' := stepCoordD4_parity_int L hEven ⟨2 * i.val, hlt⟩ (-δ)
    have hz_i : ((stepCoordD4 L ⟨2 * i.val, hlt⟩ (-δ)).val : ℤ) % 2 = 0 := by exact_mod_cast hz
    rw [hz_i] at h1'
    have h2 : (((2 * i.val : ℕ) : ℤ) + (-δ)) % 2 = (-δ) % 2 := by
      have : ((2 * i.val : ℕ) : ℤ) + (-δ) = (-δ) + 2 * (i.val : ℤ) := by push_cast; ring
      rw [this]; exact Int.add_mul_emod_self_left _ _ _
    rw [h2] at h1'
    have hq := (Int.emod_add_mul_ediv (-δ) 2).symm
    rw [← h1', zero_add] at hq
    exact Int.emod_eq_zero_of_dvd ⟨-((-δ) / 2), by linarith⟩
  fin_cases μ
  · have h := hd.1; simp only [shiftSiteD4, doubleSiteD4, hneg 0] at h; exact hodd (hpar y.1.1 _ h)
  · have h := hd.2.1; simp only [shiftSiteD4, doubleSiteD4, hneg 1] at h; exact hodd (hpar y.1.2.1 _ h)
  · have h := hd.2.2.1; simp only [shiftSiteD4, doubleSiteD4, hneg 2] at h; exact hodd (hpar y.1.2.2.1 _ h)
  · have h := hd.2.2.2.1; simp only [shiftSiteD4, doubleSiteD4, hneg 3] at h; exact hodd (hpar y.1.2.2.2 _ h)

theorem shift_twice_eq_double_shift (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (y : SiteD4 (L / 2)) (r : Fin 12) :
    have : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
    shiftSiteD4 L hEven
      (shiftSiteD4 L hEven (doubleSiteD4 L h4 y) ⟨r.val, lt_trans r.isLt (by decide)⟩)
      ⟨r.val, lt_trans r.isLt (by decide)⟩ =
      doubleSiteD4 L h4 (shiftSiteD4 (L / 2) (div4_facts L h4).2.2.1 y ⟨r.val, lt_trans r.isLt (by decide)⟩) := by
  have hf := div4_facts L h4
  have : NeZero (L / 2) := hf.2.2.2.2.2.2
  apply Subtype.ext
  exact Prod.ext (stepCoordD4_double_twice L h4 y.1.1 _)
    (Prod.ext (stepCoordD4_double_twice L h4 y.1.2.1 _)
      (Prod.ext (stepCoordD4_double_twice L h4 y.1.2.2.1 _)
                (stepCoordD4_double_twice L h4 y.1.2.2.2 _)))

private theorem extendGaugeD4_double (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    {G : Type*} [One G] (gc : SiteD4 (L / 2) → G) (y : SiteD4 (L / 2)) :
    extendGaugeD4 L h4 gc (doubleSiteD4 L h4 y) = gc y := by
  unfold extendGaugeD4
  rw [dif_pos (isDoubleSiteD4_double L h4 y), halfSiteD4_double]

private theorem extendGaugeD4_mid (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) {G : Type*} [One G]
    (gc : SiteD4 (L / 2) → G) (y : SiteD4 (L / 2)) (r : Fin 12) :
    extendGaugeD4 L h4 gc
      (shiftSiteD4 L hEven (doubleSiteD4 L h4 y) ⟨r.val, lt_trans r.isLt (by decide)⟩) = 1 := by
  unfold extendGaugeD4
  rw [dif_neg (by rw [shift_doubleSiteD4_ne_double]; exact Bool.false_ne_true)]

/-! ## 3. Theorem 1: Disjointness, `2`-Step Closure & Exact Gauge Covariance -/

/-- 1. **Disjoint 2-Link `D₄` Block-Spin Geometry & Gauge Covariance (`4 ∣ L`, `8 ≤ L`):** -/
theorem d4_block_spin_disjoint_and_gauge_covariant_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (g : SiteD4 L → SUNGroup 3) (ω : GaugeFieldD4 L (SUNGroup 3)) :
    let : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
    let hEc : Even (L / 2) := (div4_facts L h4).2.2.1
    (Even (L / 2) ∧ 4 ≤ L / 2 ∧ 2 * (L / 2) = L) ∧
    (∀ e₁ e₂ : SiteD4 (L / 2) × Fin 12, fineEdge1D4 L h4 e₁ = fineEdge1D4 L h4 e₂ → e₁ = e₂) ∧
    (∀ e₁ e₂ : SiteD4 (L / 2) × Fin 12, fineEdge2D4 L hEven h4 e₁ = fineEdge2D4 L hEven h4 e₂ → e₁ = e₂) ∧
    (∀ e₁ e₂ : SiteD4 (L / 2) × Fin 12, fineEdge1D4 L h4 e₁ ≠ fineEdge2D4 L hEven h4 e₂) ∧
    (blockSpinD4 L hEven h4 (gaugeTransformD4 L hEven g ω) =
      gaugeTransformD4 (L / 2) hEc (fun y => g (doubleSiteD4 L h4 y)) (blockSpinD4 L hEven h4 ω)) := by
  have hf := div4_facts L h4
  have : NeZero (L / 2) := hf.2.2.2.2.2.2
  refine ⟨⟨hf.2.2.1, hf.2.2.2.1, hf.2.2.2.2.1⟩,
          fun _ _ h => fineEdge1D4_inj L h4 h,
          fun _ _ h => fineEdge2D4_inj L hEven h4 h,
          fun e₁ e₂ => fineEdge1D4_ne_fineEdge2D4 L hEven h4 e₁ e₂, ?_⟩
  funext ⟨y, r⟩
  unfold blockSpinD4 gaugeTransformD4 fineEdge1D4 fineEdge2D4
  dsimp only
  rw [shift_twice_eq_double_shift L hEven h4 y r]
  group

/-! ## 4. Compact-Group Haar Splitting (`O(1)` Computable, Zero `classical`) & Pushforward Preservation -/

private theorem haar_eq_of_prob_leftInv {H : Type*} [Group H] [TopologicalSpace H]
    [IsTopologicalGroup H] [CompactSpace H] [T2Space H] [MeasurableSpace H] [BorelSpace H]
    [SecondCountableTopology H]
    (ν : Measure H) [IsProbabilityMeasure ν] [IsMulLeftInvariant ν] :
    ν = haarMeasure (⊤ : PositiveCompacts H) := by
  have : Regular (haarMeasure (⊤ : PositiveCompacts H)) := inferInstance
  have : IsFiniteMeasure ν := inferInstance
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

private theorem haar_measurePreserving_mul_right_of_compact {H : Type*} [Group H]
    [TopologicalSpace H] [IsTopologicalGroup H] [CompactSpace H] [T2Space H]
    [MeasurableSpace H] [BorelSpace H] [SecondCountableTopology H] (a : H) :
    MeasurePreserving (fun x : H => x * a)
      (haarMeasure (⊤ : PositiveCompacts H)) (haarMeasure (⊤ : PositiveCompacts H)) := by
  let μ : Measure H := haarMeasure (⊤ : PositiveCompacts H)
  haveI : IsProbabilityMeasure μ := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hcont : Continuous (fun x : H => x * a) := continuous_mul_const a
  haveI : IsProbabilityMeasure (Measure.map (fun x : H => x * a) μ) :=
    ⟨by rw [Measure.map_apply hcont.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  haveI : IsMulLeftInvariant (Measure.map (fun x : H => x * a) μ) := by
    refine ⟨fun g => ?_⟩
    ext s hs
    rw [Measure.map_apply (continuous_const_mul g).measurable hs,
        Measure.map_apply hcont.measurable ((continuous_const_mul g).measurable hs),
        Measure.map_apply hcont.measurable hs]
    have hpre : (fun x : H => x * a) ⁻¹' ((fun y => g * y) ⁻¹' s) =
        (fun x : H => g * x) ⁻¹' ((fun y => y * a) ⁻¹' s) := by
      ext x; simp only [Set.mem_preimage, mul_assoc]
    rw [hpre, (measurePreserving_mul_left μ g).measure_preimage (hcont.measurable hs).nullMeasurableSet]
  exact ⟨hcont.measurable, haar_eq_of_prob_leftInv _⟩

/-- Exact `O(1)` computable continuous multiplicative decomposition of `GaugeFieldD4 L G`
    into `(U₁, U₂, U_rem)` along the disjoint 2-link block-spin edges (zero `classical`). -/
def splitBlockD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) {G : Type*} [Group G] [TopologicalSpace G] :
    (GaugeFieldD4 (L / 2) G × GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) ≃ₜ*
      GaugeFieldD4 L G :=
  { toFun := fun ⟨u1, u2, ur⟩ e =>
      if h1 : isFineEdge1D4 L e = true then
        u1 (halfSiteD4 L h4 e.1 h1, e.2)
      else if h2 : isFineEdge2D4 L hEven e = true then
        u2 (halfSiteD4 L h4 (shiftSiteD4 L hEven e.1 (negRootD4 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩)) h2, e.2)
      else
        ur ⟨e, Bool.eq_false_iff.mpr h1, Bool.eq_false_iff.mpr h2⟩
    invFun := fun ω =>
      (fun ec => ω (fineEdge1D4 L h4 ec),
       fun ec => ω (fineEdge2D4 L hEven h4 ec),
       fun er => ω er.1)
    left_inv := fun ⟨u1, u2, ur⟩ => by
      refine Prod.ext (funext fun ⟨y, r⟩ => ?_) (Prod.ext (funext fun ⟨y, r⟩ => ?_) (funext fun er => ?_))
      · have h1 : isFineEdge1D4 L (fineEdge1D4 L h4 (y, r)) = true := isDoubleSiteD4_double L h4 y
        change (if h1' : _ then u1 _ else _) = u1 (y, r)
        rw [dif_pos h1]; exact congrArg (fun u => u1 (u, r)) (halfSiteD4_double L h4 y h1)
      · have hn1 : ¬ isFineEdge1D4 L (fineEdge2D4 L hEven h4 (y, r)) = true := by
          unfold isFineEdge1D4 fineEdge2D4; dsimp only
          rw [shift_doubleSiteD4_ne_double L hEven h4 y r]; exact Bool.false_ne_true
        have hback : shiftSiteD4 L hEven (fineEdge2D4 L hEven h4 (y, r)).1
            (negRootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩) = doubleSiteD4 L h4 y :=
          shiftSiteD4_neg_cancel L hEven (doubleSiteD4 L h4 y) ⟨r.val, lt_trans r.isLt (by decide)⟩
        have h2 : isFineEdge2D4 L hEven (fineEdge2D4 L hEven h4 (y, r)) = true := by
          unfold isFineEdge2D4 fineEdge2D4
          change isDoubleSiteD4 L (shiftSiteD4 L hEven
            (shiftSiteD4 L hEven (doubleSiteD4 L h4 y) ⟨r.val, lt_trans r.isLt (by decide)⟩)
            (negRootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩)) = true
          rw [shiftSiteD4_neg_cancel]
          exact isDoubleSiteD4_double L h4 y
        change (if h1' : _ then _ else if h2' : _ then u2 _ else _) = u2 (y, r)
        rw [dif_neg hn1, dif_pos h2]
        have hhy : halfSiteD4 L h4 _ h2 = y := by
          have : halfSiteD4 L h4 _ h2 = halfSiteD4 L h4 (doubleSiteD4 L h4 y) (isDoubleSiteD4_double L h4 y) := by
            congr 1
          rw [this, halfSiteD4_double]
        exact congrArg (fun u => u2 (u, r)) hhy
      · have hn1 : ¬ isFineEdge1D4 L er.1 = true := by rw [er.2.1]; exact Bool.false_ne_true
        have hn2 : ¬ isFineEdge2D4 L hEven er.1 = true := by rw [er.2.2]; exact Bool.false_ne_true
        change (if h1' : _ then _ else if h2' : _ then _ else ur _) = ur er
        rw [dif_neg hn1, dif_neg hn2]
    right_inv := fun ω => by
      funext ⟨x, r⟩
      by_cases h1 : isFineEdge1D4 L (x, r) = true
      · change (if h1' : _ then _ else _) = ω (x, r)
        rw [dif_pos h1]; exact congrArg (fun u => ω (u, r)) (doubleSiteD4_half L h4 x h1)
      · by_cases h2 : isFineEdge2D4 L hEven (x, r) = true
        · change (if h1' : _ then _ else if h2' : _ then _ else _) = ω (x, r)
          rw [dif_neg h1, dif_pos h2]
          dsimp only [fineEdge2D4]
          rw [doubleSiteD4_half L h4 _ h2]
          have hfwd : shiftSiteD4 L hEven
              (shiftSiteD4 L hEven x (negRootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩))
              ⟨r.val, lt_trans r.isLt (by decide)⟩ = x := by
            have := shiftSiteD4_neg_cancel L hEven x (negRootD4 ⟨r.val, lt_trans r.isLt (by decide)⟩)
            rwa [negRootD4_invol] at this
          rw [hfwd]
        · change (if h1' : _ then _ else if h2' : _ then _ else _) = ω (x, r)
          rw [dif_neg h1, dif_neg h2]
    map_mul' := fun ⟨a1, a2, ar⟩ ⟨b1, b2, br⟩ => by
      funext e
      by_cases h1 : isFineEdge1D4 L e = true
      · simp only [Pi.mul_apply, h1, ↓reduceDIte]
      · by_cases h2 : isFineEdge2D4 L hEven e = true
        · simp only [Pi.mul_apply, h1, h2, ↓reduceDIte]; rfl
        · simp only [Pi.mul_apply, h1, h2, ↓reduceDIte]; rfl
    continuous_toFun := continuous_pi fun e => by
      by_cases h1 : isFineEdge1D4 L e = true
      · simp only [h1, ↓reduceDIte]; exact (continuous_apply _).comp continuous_fst
      · by_cases h2 : isFineEdge2D4 L hEven e = true
        · simp only [h1, h2, ↓reduceDIte]; exact (continuous_apply _).comp (continuous_fst.comp continuous_snd)
        · simp only [h1, h2, ↓reduceDIte]; exact (continuous_apply _).comp (continuous_snd.comp continuous_snd)
    continuous_invFun := Continuous.prodMk (continuous_pi fun _ => continuous_apply _)
      (Continuous.prodMk (continuous_pi fun _ => continuous_apply _) (continuous_pi fun _ => continuous_apply _)) }

private theorem splitBlockD4_measurePreserving (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) :
    let : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
    let μc : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3)) := wilsonHaarD4 (L / 2) (SUNGroup 3)
    let μr : Measure (RemEdgeD4 L hEven → SUNGroup 3) :=
      haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3))
    MeasurePreserving (⇑(splitBlockD4 L hEven h4 (G := SUNGroup 3)))
      (μc.prod (μc.prod μr)) (wilsonHaarD4 L (SUNGroup 3)) := by
  have hf := div4_facts L h4
  have : NeZero (L / 2) := hf.2.2.2.2.2.2
  let G := SUNGroup 3
  let φ := splitBlockD4 L hEven h4 (G := G)
  let f : (GaugeFieldD4 (L / 2) G × GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) → GaugeFieldD4 L G := φ
  have hf_c : Continuous f := φ.continuous
  let μc : Measure (GaugeFieldD4 (L / 2) G) := wilsonHaarD4 (L / 2) G
  let μr : Measure (RemEdgeD4 L hEven → G) :=
    haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))
  haveI : IsProbabilityMeasure μc := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  haveI : IsProbabilityMeasure μr := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  let μP := μc.prod (μc.prod μr)
  haveI : IsProbabilityMeasure (Measure.map f μP) :=
    ⟨by rw [Measure.map_apply hf_c.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  haveI : IsMulLeftInvariant (Measure.map f μP) := by
    refine ⟨fun g => ?_⟩
    have hm : MeasurePreserving (fun p : GaugeFieldD4 (L / 2) G × GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) =>
        ((φ.symm g).1 * p.1, (φ.symm g).2.1 * p.2.1, (φ.symm g).2.2 * p.2.2)) μP μP :=
      (measurePreserving_mul_left μc (φ.symm g).1).prod
        ((measurePreserving_mul_left μc (φ.symm g).2.1).prod (measurePreserving_mul_left μr (φ.symm g).2.2))
    ext s hs
    rw [Measure.map_apply (continuous_const_mul g).measurable hs,
        Measure.map_apply hf_c.measurable ((continuous_const_mul g).measurable hs),
        Measure.map_apply hf_c.measurable hs]
    have hpre : f ⁻¹' ((fun x => g * x) ⁻¹' s) =
        (fun p => ((φ.symm g).1 * p.1, (φ.symm g).2.1 * p.2.1, (φ.symm g).2.2 * p.2.2)) ⁻¹' (f ⁻¹' s) := by
      ext p; simp only [Set.mem_preimage]
      change g * φ p ∈ s ↔ φ (φ.symm g * p) ∈ s
      rw [map_mul, φ.apply_symm_apply]
    rw [hpre, hm.measure_preimage (hf_c.measurable hs).nullMeasurableSet]
  exact ⟨hf_c.measurable, haar_eq_of_prob_leftInv _⟩

/-- Exact shear equivalence `(u1, u2, ur) ↦ (u1 * u2, u2, ur)` with inverse `(v, u2, ur) ↦ (v * u2⁻¹, u2, ur)`. -/
private def blockShearHomeo {A B : Type*} [Group A] [TopologicalSpace A] [IsTopologicalGroup A]
    [TopologicalSpace B] : (A × A × B) ≃ₜ (A × A × B) :=
  { toFun := fun ⟨u1, u2, ur⟩ => (u1 * u2, u2, ur)
    invFun := fun ⟨v, u2, ur⟩ => (v * u2⁻¹, u2, ur)
    left_inv := fun ⟨u1, u2, ur⟩ => by simp [mul_assoc]
    right_inv := fun ⟨v, u2, ur⟩ => by simp [mul_assoc]
    continuous_toFun := Continuous.prodMk (continuous_fst.mul (continuous_fst.comp continuous_snd)) continuous_snd
    continuous_invFun := Continuous.prodMk (continuous_fst.mul (continuous_fst.comp continuous_snd).inv) continuous_snd }

private theorem blockShear_measurePreserving {A B : Type*} [Group A] [TopologicalSpace A]
    [IsTopologicalGroup A] [CompactSpace A] [T2Space A] [MeasurableSpace A] [BorelSpace A]
    [SecondCountableTopology A] [TopologicalSpace B] [CompactSpace B] [T2Space B]
    [MeasurableSpace B] [BorelSpace B] [SecondCountableTopology B]
    (μA : Measure A) [IsProbabilityMeasure μA] [IsMulLeftInvariant μA]
    (μB : Measure B) [IsProbabilityMeasure μB] :
    MeasurePreserving (⇑(blockShearHomeo (A := A) (B := B)))
      (μA.prod (μA.prod μB)) (μA.prod (μA.prod μB)) := by
  let hS := blockShearHomeo (A := A) (B := B)
  let sF : A × A × B → A × A × B := hS
  have hsF_c : Continuous sF := hS.continuous
  refine ⟨hsF_c.measurable, ?_⟩
  ext s hs
  rw [Measure.map_apply hsF_c.measurable hs]
  have h1 : ∀ (t : Set (A × A × B)), MeasurableSet t →
      (μA.prod (μA.prod μB)) t = ∫⁻ p : A × B, μA ((fun u1 => (u1, p)) ⁻¹' t) ∂(μA.prod μB) := by
    intro t ht
    have hpre_eq : (μA.prod (μA.prod μB)) t = ((μA.prod μB).prod μA) (Prod.swap ⁻¹' t) := by
      have hs_eq : Measure.map Prod.swap ((μA.prod μB).prod μA) = μA.prod (μA.prod μB) :=
        Measure.prod_swap
      rw [← hs_eq, Measure.map_apply measurable_swap ht]
    rw [hpre_eq, Measure.prod_apply (measurable_swap ht)]
    rfl
  rw [h1 _ (hsF_c.measurable hs), h1 _ hs]
  refine lintegral_congr fun ⟨u2, ur⟩ => ?_
  have hpre : (fun u1 => (u1, u2, ur)) ⁻¹' (sF ⁻¹' s) =
      (fun u1 => u1 * u2) ⁻¹' ((fun v => (v, u2, ur)) ⁻¹' s) := by
    ext u1; rfl
  rw [hpre]
  have hmr : MeasurePreserving (fun u1 : A => u1 * u2) μA μA := by
    have heq : μA = haarMeasure (⊤ : PositiveCompacts A) := haar_eq_of_prob_leftInv μA
    rw [heq]; exact haar_measurePreserving_mul_right_of_compact u2
  have hmeas : MeasurableSet ((fun v : A => (v, u2, ur)) ⁻¹' s) :=
    (measurable_id.prodMk measurable_const) hs
  exact hmr.measure_preimage hmeas.nullMeasurableSet

/-- 2. **Exact Haar Pushforward Preservation Under `blockSpinD4` (`4 ∣ L`, `8 ≤ L`):** -/
theorem d4_block_spin_haar_measure_preserving_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) :
    let : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
    MeasurePreserving (blockSpinD4 L hEven h4 (G := SUNGroup 3))
      (wilsonHaarD4 L (SUNGroup 3)) (wilsonHaarD4 (L / 2) (SUNGroup 3)) := by
  have hf := div4_facts L h4
  have : NeZero (L / 2) := hf.2.2.2.2.2.2
  let G := SUNGroup 3
  let φ := splitBlockD4 L hEven h4 (G := G)
  let μc : Measure (GaugeFieldD4 (L / 2) G) := wilsonHaarD4 (L / 2) G
  let μr : Measure (RemEdgeD4 L hEven → G) :=
    haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))
  haveI : IsProbabilityMeasure μc := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  haveI : IsProbabilityMeasure μr := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hmp_split := splitBlockD4_measurePreserving L hEven h4
  have hmp_shear := blockShear_measurePreserving μc μr
  have hmp_fst : MeasurePreserving (Prod.fst : GaugeFieldD4 (L / 2) G × GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) → GaugeFieldD4 (L / 2) G)
      (μc.prod (μc.prod μr)) μc := MeasureTheory.measurePreserving_fst
  have hcomp : blockSpinD4 L hEven h4 (G := G) =
      Prod.fst ∘ (⇑(blockShearHomeo (A := GaugeFieldD4 (L / 2) G) (B := RemEdgeD4 L hEven → G))) ∘ (⇑φ.symm) := by
    funext ω; funext ec; rfl
  have hmp_symm : MeasurePreserving (⇑φ.symm) (wilsonHaarD4 L G) (μc.prod (μc.prod μr)) := by
    let f : _ → _ := φ
    let g : _ → _ := φ.symm
    have hf_c : Continuous f := φ.continuous
    have hg_c : Continuous g := φ.symm.continuous
    rw [← hmp_split.map_eq]
    refine ⟨hg_c.measurable, ?_⟩
    change Measure.map g (Measure.map f (μc.prod (μc.prod μr))) = μc.prod (μc.prod μr)
    rw [Measure.map_map hg_c.measurable hf_c.measurable]
    have hid : g ∘ f = id := funext φ.left_inv
    rw [hid, Measure.map_id]
  rw [hcomp]
  exact hmp_fst.comp (hmp_shear.comp hmp_symm)

/-! ## 5. Exact 1-Step Fiber-Integrated Effective Weight & Theorem 3 -/

/-- Exact 1-step fiber-integrated effective Boltzmann weight on `GaugeFieldD4 (L / 2) (SUNGroup 3)`:
    `W_eff(V) = ∫_{(U₂, U_rem)} W_{L,β}(split(V * U₂⁻¹, U₂, U_rem)) d(μ_{L/2} × μ_rem)`. -/
noncomputable def effWeightD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (β : ℝ)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3)) : ℝ :=
  let : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
  let μc : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3)) := wilsonHaarD4 (L / 2) (SUNGroup 3)
  let μr : Measure (RemEdgeD4 L hEven → SUNGroup 3) :=
    haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3))
  ∫ p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3),
    wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
      (splitBlockD4 L hEven h4 (V * p.1⁻¹, p.1, p.2))
    ∂(μc.prod μr)

/-- Exact non-singular 1-step effective action defect relative to coarse Wilson coupling `β - Δ`:
    `effActionDefectD4 V = -log (effWeightD4 V) - wilsonActionD4 (L/2) (β - Δ) V`. -/
noncomputable def effActionDefectD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (β Δ : ℝ)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3)) : ℝ :=
  letI : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2;
  -Real.log (effWeightD4 L hEven h4 β V) -
    wilsonActionD4 (L / 2) (div4_facts L h4).2.2.1 (sunChar 3) (β - Δ) V

/-- 3. **Exact 1-Step Effective Weight: Partition Preservation, Positivity, Continuity & Coarse Gauge Invariance:** -/
theorem d4_effective_weight_partition_pos_and_gauge_inv_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β : ℝ) (hβ : 0 ≤ β) :
    let : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
    let hEc : Even (L / 2) := (div4_facts L h4).2.2.1
    Continuous (effWeightD4 L hEven h4 β) ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      0 < effWeightD4 L hEven h4 β V ∧ effWeightD4 L hEven h4 β V ≤ 1) ∧
    (∫ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
        effWeightD4 L hEven h4 β V ∂(wilsonHaarD4 (L / 2) (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ (gc : SiteD4 (L / 2) → SUNGroup 3) (V : GaugeFieldD4 (L / 2) (SUNGroup 3)),
      effWeightD4 L hEven h4 β (gaugeTransformD4 (L / 2) hEc gc V) =
        effWeightD4 L hEven h4 β V) := by
  have hf := div4_facts L h4
  have : NeZero (L / 2) := hf.2.2.2.2.2.2
  let hEc := hf.2.2.1
  let G := SUNGroup 3
  let φ := splitBlockD4 L hEven h4 (G := G)
  let hS := blockShearHomeo (A := GaugeFieldD4 (L / 2) G) (B := RemEdgeD4 L hEven → G)
  let μc : Measure (GaugeFieldD4 (L / 2) G) := wilsonHaarD4 (L / 2) G
  let μr : Measure (RemEdgeD4 L hEven → G) :=
    haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))
  haveI : IsProbabilityMeasure μc := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  haveI : IsProbabilityMeasure μr := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  let K : GaugeFieldD4 (L / 2) G × (GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) → ℝ :=
    fun q => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (hS.symm q))
  have hK_c : Continuous K := hW_c.comp (φ.continuous.comp hS.symm.continuous)
  have hK_int : Integrable K (μc.prod (μc.prod μr)) :=
    hK_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  -- 3a. Continuity via dominated convergence on compact fiber
  have hcont : Continuous (effWeightD4 L hEven h4 β) := by
    refine MeasureTheory.continuous_of_dominated
      (F := fun (V : GaugeFieldD4 (L / 2) G)
                (p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) =>
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (V * p.1⁻¹, p.1, p.2)))
      (bound := fun _ => (1 : ℝ)) ?_ ?_ (integrable_const 1) ?_
    · intro V
      exact (hK_c.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable
    · intro V; refine Filter.Eventually.of_forall fun p => ?_
      change |wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (V * p.1⁻¹, p.1, p.2))| ≤ 1
      unfold wilsonBoltzmannWeightD4 wilsonActionD4
      rw [abs_of_pos (Real.exp_pos _)]
      exact (Real.exp_le_exp.mpr (by linarith [mul_nonneg hβ (hbase.2.2.1 (φ (V * p.1⁻¹, p.1, p.2)))])).trans_eq Real.exp_zero
    · refine Filter.Eventually.of_forall fun p => ?_
      exact hW_c.comp (φ.continuous.comp ((continuous_id.mul continuous_const).prodMk continuous_const))
  -- 3b. Strict positivity and ≤ 1
  have hpos_le : ∀ V : GaugeFieldD4 (L / 2) G,
      0 < effWeightD4 L hEven h4 β V ∧ effWeightD4 L hEven h4 β V ≤ 1 := by
    intro V
    have hf_c : Continuous (fun p => K (V, p)) := hK_c.comp (continuous_const.prodMk continuous_id)
    have hf_int : Integrable (fun p => K (V, p)) (μc.prod μr) :=
      hf_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    obtain ⟨pm, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hf_c.continuousOn
    have hlb := integral_mono (integrable_const (K (V, pm))) hf_int (fun p => hmin (Set.mem_univ p))
    have hub := integral_mono hf_int (integrable_const (1 : ℝ)) fun p => by
      dsimp [K, wilsonBoltzmannWeightD4, wilsonActionD4]
      exact (Real.exp_le_exp.mpr (by linarith [mul_nonneg hβ (hbase.2.2.1 (φ (hS.symm (V, p))))])).trans_eq Real.exp_zero
    simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hlb hub
    exact ⟨lt_of_lt_of_le (Real.exp_pos _) hlb, hub⟩
  -- 3c. Exact partition-function preservation via split + shear + Fubini
  have hZ_eq : (∫ V : GaugeFieldD4 (L / 2) G, effWeightD4 L hEven h4 β V ∂μc) =
      wilsonPartitionD4 L hEven G (sunChar 3) β := by
    have hmp_split := splitBlockD4_measurePreserving L hEven h4
    have hmp_shear := blockShear_measurePreserving μc μr
    have hsym_shear : MeasurePreserving (⇑hS.symm) (μc.prod (μc.prod μr)) (μc.prod (μc.prod μr)) := by
      refine ⟨hS.symm.continuous.measurable, ?_⟩
      calc Measure.map (⇑hS.symm) (μc.prod (μc.prod μr))
          = Measure.map (⇑hS.symm) (Measure.map (⇑hS) (μc.prod (μc.prod μr))) := by rw [hmp_shear.map_eq]
        _ = Measure.map ((⇑hS.symm) ∘ (⇑hS)) (μc.prod (μc.prod μr)) := by
              rw [Measure.map_map hS.symm.continuous.measurable hS.continuous.measurable]
        _ = μc.prod (μc.prod μr) := by
              rw [show (⇑hS.symm) ∘ (⇑hS) = id from funext hS.left_inv, Measure.map_id]
    have h1 := integral_prod K hK_int
    have h2 : (∫ q, K q ∂(μc.prod (μc.prod μr))) =
        ∫ p, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ p) ∂(μc.prod (μc.prod μr)) := by
      have hm := integral_map hS.symm.continuous.aemeasurable (hW_c.comp φ.continuous).aestronglyMeasurable
        (μ := μc.prod (μc.prod μr))
      rw [hsym_shear.map_eq] at hm; exact hm.symm
    have h3 : (∫ p, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ p) ∂(μc.prod (μc.prod μr))) =
        wilsonPartitionD4 L hEven G (sunChar 3) β := by
      let fφ : (GaugeFieldD4 (L / 2) G × GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) → GaugeFieldD4 L G := φ
      have hfφ_c : Continuous fφ := φ.continuous
      have hm := integral_map hfφ_c.aemeasurable hW_c.aestronglyMeasurable (μ := μc.prod (μc.prod μr))
      rw [hmp_split.map_eq] at hm; exact hm.symm
    exact h1.symm.trans (h2.trans h3)
  -- 3d. Exact coarse gauge invariance via extendGaugeD4 + left/right Haar invariance on fiber
  have hgi : ∀ (gc : SiteD4 (L / 2) → G) (V : GaugeFieldD4 (L / 2) G),
      effWeightD4 L hEven h4 β (gaugeTransformD4 (L / 2) hEc gc V) = effWeightD4 L hEven h4 β V := by
    intro gc V
    let g : SiteD4 L → G := extendGaugeD4 L h4 gc
    let shiftU2 : GaugeFieldD4 (L / 2) G → GaugeFieldD4 (L / 2) G :=
      fun u2 ec => u2 ec * gc (shiftSiteD4 (L / 2) hEc ec.1 ⟨ec.2.val, lt_trans ec.2.isLt (by decide)⟩)
    let shiftUr : (RemEdgeD4 L hEven → G) → (RemEdgeD4 L hEven → G) :=
      fun ur er => (g er.1.1)⁻¹ * ur er * g (shiftSiteD4 L hEven er.1.1 ⟨er.1.2.val, lt_trans er.1.2.isLt (by decide)⟩)
    let aR : GaugeFieldD4 (L / 2) G :=
      fun ec => gc (shiftSiteD4 (L / 2) hEc ec.1 ⟨ec.2.val, lt_trans ec.2.isLt (by decide)⟩)
    let gL : RemEdgeD4 L hEven → G := fun er => (g er.1.1)⁻¹
    let gR : RemEdgeD4 L hEven → G :=
      fun er => g (shiftSiteD4 L hEven er.1.1 ⟨er.1.2.val, lt_trans er.1.2.isLt (by decide)⟩)
    have hmp_U2 : MeasurePreserving shiftU2 μc μc := by
      have : shiftU2 = fun u2 => u2 * aR := rfl
      rw [this]; exact haar_measurePreserving_mul_right_of_compact aR
    have hmp_Ur : MeasurePreserving shiftUr μr μr := by
      have : shiftUr = (fun ur => ur * gR) ∘ (fun ur => gL * ur) := by
        funext ur er; dsimp [shiftUr, gL, gR]
      rw [this]
      exact (haar_measurePreserving_mul_right_of_compact gR).comp (measurePreserving_mul_left μr gL)
    have hmp_fib : MeasurePreserving (Prod.map shiftU2 shiftUr) (μc.prod μr) (μc.prod μr) :=
      hmp_U2.prod hmp_Ur
    have hgauge_eq : ∀ p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G),
        φ (gaugeTransformD4 (L / 2) hEc gc V * p.1⁻¹, p.1, p.2) =
          gaugeTransformD4 L hEven g (φ (V * (shiftU2 p.1)⁻¹, shiftU2 p.1, shiftUr p.2)) := by
      intro ⟨u2, ur⟩
      apply φ.symm.injective
      rw [φ.symm_apply_apply]
      refine Prod.ext (funext fun ⟨y, r⟩ => ?_) (Prod.ext (funext fun ⟨y, r⟩ => ?_) (funext fun er => ?_))
      · have h1 : φ (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur) (fineEdge1D4 L h4 (y, r)) =
            V (y, r) * (u2 (y, r) * gc (shiftSiteD4 (L / 2) hEc y ⟨r.val, lt_trans r.isLt (by decide)⟩))⁻¹ :=
          congrArg (fun t => t.1 (y, r)) (φ.left_inv (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur))
        change (gc y * V (y, r) * (gc (shiftSiteD4 (L / 2) hEc y ⟨r.val, lt_trans r.isLt (by decide)⟩))⁻¹) * (u2 (y, r))⁻¹ =
          extendGaugeD4 L h4 gc (doubleSiteD4 L h4 y) *
            φ (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur) (fineEdge1D4 L h4 (y, r)) *
            (extendGaugeD4 L h4 gc (shiftSiteD4 L hEven (doubleSiteD4 L h4 y) ⟨r.val, lt_trans r.isLt (by decide)⟩))⁻¹
        rw [extendGaugeD4_double L h4 gc y, extendGaugeD4_mid L hEven h4 gc y r, h1]
        have hm : ∀ a b c d : G, (a * b * c⁻¹) * d⁻¹ = a * (b * (c⁻¹ * d⁻¹)) * 1⁻¹ := fun a b c d => by
          rw [inv_one, mul_one, mul_assoc, mul_assoc]
        have hinv : (u2 (y, r) * gc (shiftSiteD4 (L / 2) hEc y ⟨r.val, lt_trans r.isLt (by decide)⟩))⁻¹ =
            (gc (shiftSiteD4 (L / 2) hEc y ⟨r.val, lt_trans r.isLt (by decide)⟩))⁻¹ * (u2 (y, r))⁻¹ :=
          mul_inv_rev _ _
        rw [hinv]; exact hm _ _ _ _
      · have h2 : φ (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur) (fineEdge2D4 L hEven h4 (y, r)) =
            u2 (y, r) * gc (shiftSiteD4 (L / 2) hEc y ⟨r.val, lt_trans r.isLt (by decide)⟩) :=
          congrArg (fun t => t.2.1 (y, r)) (φ.left_inv (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur))
        change u2 (y, r) =
          extendGaugeD4 L h4 gc (shiftSiteD4 L hEven (doubleSiteD4 L h4 y) ⟨r.val, lt_trans r.isLt (by decide)⟩) *
            φ (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur) (fineEdge2D4 L hEven h4 (y, r)) *
            (extendGaugeD4 L h4 gc (shiftSiteD4 L hEven (shiftSiteD4 L hEven (doubleSiteD4 L h4 y) ⟨r.val, lt_trans r.isLt (by decide)⟩) ⟨r.val, lt_trans r.isLt (by decide)⟩))⁻¹
        rw [extendGaugeD4_mid L hEven h4 gc y r,
            shift_twice_eq_double_shift L hEven h4 y r,
            extendGaugeD4_double L h4 gc (shiftSiteD4 (L / 2) hEc y ⟨r.val, lt_trans r.isLt (by decide)⟩),
            h2]
        have hm : ∀ a b : G, a = 1 * (a * b) * b⁻¹ := fun a b => by
          rw [one_mul, mul_inv_cancel_right]
        exact hm _ _
      · have hr : φ (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur) er.1 = shiftUr ur er :=
          congrArg (fun t => t.2.2 er) (φ.left_inv (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur))
        change ur er =
          g er.1.1 * φ (V * (shiftU2 u2)⁻¹, shiftU2 u2, shiftUr ur) er.1 *
            (g (shiftSiteD4 L hEven er.1.1 ⟨er.1.2.val, lt_trans er.1.2.isLt (by decide)⟩))⁻¹
        rw [hr]; dsimp [shiftUr]
        have hm : ∀ a b c : G, b = a * (a⁻¹ * b * c) * c⁻¹ := fun a b c => by
          rw [mul_assoc a, mul_inv_cancel_right, ← mul_assoc, mul_inv_cancel, one_mul]
        exact hm _ _ _
    have hF_c : Continuous (fun p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) =>
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (V * p.1⁻¹, p.1, p.2))) :=
      hW_c.comp (φ.continuous.comp ((continuous_const.mul continuous_fst.inv).prodMk
        (continuous_fst.prodMk continuous_snd)))
    calc effWeightD4 L hEven h4 β (gaugeTransformD4 (L / 2) hEc gc V)
        = ∫ p, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (V * (shiftU2 p.1)⁻¹, shiftU2 p.1, shiftUr p.2))
            ∂(μc.prod μr) := by
            refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
            dsimp only
            rw [hgauge_eq p, wilsonBoltzmannWeightD4, hbase.2.2.2.1 β g]
            rfl
      _ = ∫ p, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (V * p.1⁻¹, p.1, p.2))
            ∂(μc.prod μr) := by
            have hm := integral_map hmp_fib.measurable.aemeasurable hF_c.aestronglyMeasurable (μ := μc.prod μr)
            rw [hmp_fib.map_eq] at hm; exact hm.symm
  exact ⟨hcont, hpos_le, hZ_eq, hgi⟩

/-! ## 6. Theorem 4: Honest `F158` Coupling-Step Wiring (Tier 1A vs. Open Tier 2 Uniformity) -/

/-- 4. **Honest `F158` Coupling-Step Wiring on `effWeightD4`:** -/
theorem d4_block_spin_f158_coupling_step_wiring_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β Δ δ : ℝ) (hβ : 0 ≤ β)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3)) :
    let : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
    let hEc : Even (L / 2) := (div4_facts L h4).2.2.1
    let S1 := wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V
    let effD := effActionDefectD4 L hEven h4 β Δ V
    (effWeightD4 L hEven h4 β V =
      wilsonBoltzmannWeightD4 (L / 2) hEc (sunChar 3) (β - Δ) V * Real.exp (-effD)) ∧
    (0 < S1 → δ < Δ → Δ + δ < β →
      -δ ≤ effD / S1 ∧ effD / S1 ≤ δ →
      let inv_g_next := -Real.log (effWeightD4 L hEven h4 β V) / S1
      0 < inv_g_next ∧ inv_g_next < β ∧ β - (Δ + δ) ≤ inv_g_next ∧ inv_g_next ≤ β - (Δ - δ)) := by
  have hf := div4_facts L h4
  have : NeZero (L / 2) := hf.2.2.2.2.2.2
  let hEc := hf.2.2.1
  have hpos := ((d4_effective_weight_partition_pos_and_gauge_inv_4d L hEven h4 β hβ).2.1 V).1
  refine ⟨?_, ?_⟩
  · unfold effActionDefectD4 wilsonBoltzmannWeightD4
    rw [← Real.exp_add]
    have hsimp : -wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V +
        -(-Real.log (effWeightD4 L hEven h4 β V) - wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V) =
        Real.log (effWeightD4 L hEven h4 β V) := by ring
    rw [hsimp, Real.exp_log hpos]
  · intro hS1 hΔ habove hrem
    have hstep : -Real.log (effWeightD4 L hEven h4 β V) / wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V =
        β - Δ + effActionDefectD4 L hEven h4 β Δ V / wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V := by
      unfold effActionDefectD4 wilsonActionD4
      have hne : wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ≠ 0 := ne_of_gt hS1
      have : β - Δ = (β - Δ) * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V /
          wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V := (mul_div_cancel_right₀ _ hne).symm
      calc -Real.log (effWeightD4 L hEven h4 β V) / wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V
          = ((β - Δ) * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V +
              (-Real.log (effWeightD4 L hEven h4 β V) -
               (β - Δ) * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V)) /
              wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V := by congr 1; ring
        _ = (β - Δ) * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V / wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V +
            (-Real.log (effWeightD4 L hEven h4 β V) -
              (β - Δ) * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V) / wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V :=
            add_div _ _ _
        _ = _ := by rw [← this]
    have h158 := rg_inverse_coupling_step_4d (L / 2) β β
      (-Real.log (effWeightD4 L hEven h4 β V) / wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V)
      Δ (effActionDefectD4 L hEven h4 β Δ V / wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V) δ
      hβ hΔ hrem hstep habove
    exact ⟨h158.1, h158.2.1, h158.2.2.1, h158.2.2.2.1⟩

/-! ## 7. Theorem 5: Milestone F166 Capstone (Honest Tier 1A / Tier 2 Split) -/

/-- 5. **Milestone F166 Capstone (Option A: 1-Step `D₄` Block-Spin RG on `wilsonHaarD4`):**
       Preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched
       (uniform-in-`(L, V)` smallness of `rem(V)`, `[1/16, β_max]` crossover `FLAG2`,
       continuum `FLAG3`, and Clay YM remain strictly OPEN). -/
theorem milestone_f166_d4_block_spin_rg_capstone_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β Δ : ℝ) (hβ : 0 ≤ β)
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    let : NeZero (L / 2) := (div4_facts L h4).2.2.2.2.2.2
    let hEc : Even (L / 2) := (div4_facts L h4).2.2.1
    MeasurePreserving (blockSpinD4 L hEven h4 (G := SUNGroup 3))
      (wilsonHaarD4 L (SUNGroup 3)) (wilsonHaarD4 (L / 2) (SUNGroup 3)) ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      0 < effWeightD4 L hEven h4 β V ∧ effWeightD4 L hEven h4 β V ≤ 1) ∧
    (∫ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
        effWeightD4 L hEven h4 β V ∂(wilsonHaarD4 (L / 2) (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ (gc : SiteD4 (L / 2) → SUNGroup 3) (V : GaugeFieldD4 (L / 2) (SUNGroup 3)),
      effWeightD4 L hEven h4 β (gaugeTransformD4 (L / 2) hEc gc V) =
        effWeightD4 L hEven h4 β V) ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightD4 L hEven h4 β V =
        wilsonBoltzmannWeightD4 (L / 2) hEc (sunChar 3) (β - Δ) V *
          Real.exp (-effActionDefectD4 L hEven h4 β Δ V)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have heff := d4_effective_weight_partition_pos_and_gauge_inv_4d L hEven h4 β hβ
  exact ⟨d4_block_spin_haar_measure_preserving_4d L hEven h4,
         heff.2.1, heff.2.2.1, heff.2.2.2,
         fun V => (d4_block_spin_f158_coupling_step_wiring_4d L hEven h4 β Δ 0 hβ V).1,
         hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
