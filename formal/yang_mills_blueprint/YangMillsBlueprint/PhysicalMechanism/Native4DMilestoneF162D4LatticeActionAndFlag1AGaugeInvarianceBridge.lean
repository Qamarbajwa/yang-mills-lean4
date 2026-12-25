import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Tactic.Group
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-!
# Milestone F162 (Action-Bridge Check 1A+): Concrete 4D D₄ Lattice Gauge Action
# & Exact SU(3) Wilson–Haar Gauge Invariance (`FLAG1A` on D₄)

Closes the `ℤ_L⁴` vs. `D₄` lattice-action seam discovered by the 3-check Action-Bridge audit:
- Requires **`Even L ∧ 4 ≤ L`** (excluding odd `L` where parity fails to close mod `L` and
  excluding `L = 2` where the 24 D₄ roots collapse to 6 distinct vectors mod 2).
- Defines `SiteD4 L` (cardinality `L⁴ / 2`), the `12` positive D₄ link directions `posDirD4`,
  all `24` distinct D₄ roots `rootD4`, `GaugeFieldD4 L G`, product Haar probability measure
  `wilsonHaarD4 L G`, the `96` incident equilateral triangles per vertex (`96 / 3 = 32`
  unoriented triangles per site), `wilsonBaseDefectD4`, `wilsonActionD4`,
  `wilsonBoltzmannWeightD4`, and `wilsonPartitionD4`.

**Exact CUDA `β_D4` Normalization Convention (matching `d4_ym_suite.py`):**
- `d4_ym_suite.py` (line 344) measures `E_density = 32 * (1 - plaq_acc / 12)`, corresponding to
  the exact Wilson action `S_D4 = β_D4 * ∑_{△ ∈ T_D4} (1 - sunChar N U_△)` where
  `sunChar N U = (1/N) Re Tr(U)` and `|T_D4| = 32 * |SiteD4 L| = 16 * L⁴`.
- Because the 32 equilateral triangles per site carry squared area bivector
  `∑_{△/site} B_{ab}² = 4 a₀⁴ = 2 V_cell` in each of the 6 planes `(a < b)` with exact `0`
  off-diagonal mixing, the classical continuum limit lands at `β_D4 = N / g²` (half the
  hypercubic `ℤ⁴` factor `β_sq = 2N / g²`).

Zero `sorry`, zero `admit`, zero `axiom`, zero `opaque`, zero `unsafe`, zero `omega`,
zero `field_simp`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Even-sum 4D `D₄` lattice site inside periodic `(Fin L)⁴`. -/
abbrev SiteD4 (L : ℕ) :=
  { x : Site4D L // Even (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val) }

/-- Continuous 4D `D₄` gauge field assigning one link variable per unoriented nearest-neighbor bond
    (`12` positive link directions per `SiteD4 L` site). -/
abbrev GaugeFieldD4 (L : ℕ) (G : Type*) := (SiteD4 L × Fin 12) → G

/-- Canonical `12` positive `D₄` root vectors (first nonzero coordinate `+1`):
    indices `0..5` have `r₀ = +1` (temporal), indices `6..11` have `r₀ = 0` (spatial). -/
def posDirD4 (d : Fin 12) (μ : Fin 4) : ℤ :=
  match d.val, μ.val with
  | 0, 0 => 1  | 0, 1 => -1 | 1, 0 => 1  | 1, 1 => 1
  | 2, 0 => 1  | 2, 2 => -1 | 3, 0 => 1  | 3, 2 => 1
  | 4, 0 => 1  | 4, 3 => -1 | 5, 0 => 1  | 5, 3 => 1
  | 6, 1 => 1  | 6, 2 => -1 | 7, 1 => 1  | 7, 2 => 1
  | 8, 1 => 1  | 8, 3 => -1 | 9, 1 => 1  | 9, 3 => 1
  | 10, 2 => 1 | 10, 3 => -1 | 11, 2 => 1 | 11, 3 => 1
  | _, _ => 0

/-- Full set of `24` `D₄` root vectors: `0..11` are `posDirD4`, `12..23` are their negatives. -/
def rootD4 (k : Fin 24) (μ : Fin 4) : ℤ :=
  match k.val, μ.val with
  | 0, 0 => 1   | 0, 1 => -1  | 1, 0 => 1   | 1, 1 => 1
  | 2, 0 => 1   | 2, 2 => -1  | 3, 0 => 1   | 3, 2 => 1
  | 4, 0 => 1   | 4, 3 => -1  | 5, 0 => 1   | 5, 3 => 1
  | 6, 1 => 1   | 6, 2 => -1  | 7, 1 => 1   | 7, 2 => 1
  | 8, 1 => 1   | 8, 3 => -1  | 9, 1 => 1   | 9, 3 => 1
  | 10, 2 => 1  | 10, 3 => -1 | 11, 2 => 1  | 11, 3 => 1
  | 12, 0 => -1 | 12, 1 => 1  | 13, 0 => -1 | 13, 1 => -1
  | 14, 0 => -1 | 14, 2 => 1  | 15, 0 => -1 | 15, 2 => -1
  | 16, 0 => -1 | 16, 3 => 1  | 17, 0 => -1 | 17, 3 => -1
  | 18, 1 => -1 | 18, 2 => 1  | 19, 1 => -1 | 19, 2 => -1
  | 20, 1 => -1 | 20, 3 => 1  | 21, 1 => -1 | 21, 3 => -1
  | 22, 2 => -1 | 22, 3 => 1  | 23, 2 => -1 | 23, 3 => -1
  | _, _ => 0

/-- Opposite root index `k ↦ k + 12 (mod 24)`. -/
def negRootD4 (k : Fin 24) : Fin 24 :=
  ⟨(k.val + 12) % 24, Nat.mod_lt _ (by decide)⟩

/-- Exact dot product on `ℤ⁴`. -/
def dot4D4 (u v : Fin 4 → ℤ) : ℤ :=
  u 0 * v 0 + u 1 * v 1 + u 2 * v 2 + u 3 * v 3

/-- Exact `96` incident equilateral triangles `(a, b, c)` at the origin (`a < b`, `a · b = 1`,
    and `rootD4 c = rootD4 b - rootD4 a`). Dividing by 3 vertices gives `32` triangles/site. -/
def tri96Data : List (Fin 24 × Fin 24 × Fin 24) :=
  [ (0,2,6), (0,3,7), (0,4,8), (0,5,9), (0,18,14), (0,19,15), (0,20,16), (0,21,17),
    (1,2,19), (1,3,18), (1,4,21), (1,5,20), (1,6,15), (1,7,14), (1,8,17), (1,9,16),
    (2,4,10), (2,5,11), (2,6,12), (2,19,13), (2,22,16), (2,23,17), (3,4,23), (3,5,22),
    (3,7,12), (3,10,17), (3,11,16), (3,18,13), (4,8,12), (4,10,14), (4,21,13), (4,23,15),
    (5,9,12), (5,11,14), (5,20,13), (5,22,15), (6,8,10), (6,9,11), (6,12,14), (6,15,13),
    (6,22,20), (6,23,21), (7,8,23), (7,9,22), (7,10,21), (7,11,20), (7,12,15), (7,14,13),
    (8,10,18), (8,12,16), (8,17,13), (8,23,19), (9,11,18), (9,12,17), (9,16,13), (9,22,19),
    (10,14,16), (10,17,15), (10,18,20), (10,21,19), (11,14,17), (11,16,15), (11,18,21), (11,20,19),
    (12,14,18), (12,15,19), (12,16,20), (12,17,21), (13,14,7), (13,15,6), (13,16,9), (13,17,8),
    (13,18,3), (13,19,2), (13,20,5), (13,21,4), (14,16,22), (14,17,23), (14,18,0), (15,16,11),
    (15,17,10), (15,19,0), (15,22,5), (15,23,4), (16,20,0), (16,22,2), (17,21,0), (17,23,2),
    (18,20,22), (18,21,23), (19,20,11), (19,21,10), (19,22,9), (19,23,8), (20,22,6), (21,23,6) ]

/-- Indexed lookup for the `96` incident `D₄` triangles at a vertex. -/
def tri96 (t : Fin 96) : Fin 24 × Fin 24 × Fin 24 :=
  tri96Data.getD t.val (0, 2, 6)

/-- Modular integer step `(i + δ) mod L` inside `Fin L` for `δ ∈ {-1, 0, +1}`. -/
def stepCoordD4 (L : ℕ) [NeZero L] (i : Fin L) (δ : ℤ) : Fin L :=
  ⟨((i.val : ℤ) + δ).emod (L : ℤ) |>.toNat, by
    have hL : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
    have hnn : 0 ≤ ((i.val : ℤ) + δ).emod (L : ℤ) := Int.emod_nonneg _ (ne_of_gt hL)
    have hlt : ((i.val : ℤ) + δ).emod (L : ℤ) < (L : ℤ) := Int.emod_lt_of_pos _ hL
    have : (((i.val : ℤ) + δ).emod (L : ℤ)).toNat < ((L : ℤ)).toNat :=
      (Int.toNat_lt hnn).mpr hlt
    simpa using this⟩

/-- Parity preservation lemma: adding any `D₄` root vector preserves `Even (∑ x_μ)` mod even `L`. -/
theorem stepSum_even_rootD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k : Fin 24) :
    Even ((stepCoordD4 L x.1.1 (rootD4 k 0)).val +
          (stepCoordD4 L x.1.2.1 (rootD4 k 1)).val +
          (stepCoordD4 L x.1.2.2.1 (rootD4 k 2)).val +
          (stepCoordD4 L x.1.2.2.2 (rootD4 k 3)).val) := by
  have hroot_even : Even (rootD4 k 0 + rootD4 k 1 + rootD4 k 2 + rootD4 k 3) := by
    fin_cases k <;> decide
  have hL_even : Even (L : ℤ) := by
    rcases hEven with ⟨m, hm⟩
    exact ⟨(m : ℤ), by rw [hm]; push_cast; ring⟩
  have hcoord : ∀ (i : Fin L) (δ : ℤ),
      ((stepCoordD4 L i δ).val : ℤ) % 2 = ((i.val : ℤ) + δ) % 2 := by
    intro i δ
    have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
    have hnn : 0 ≤ ((i.val : ℤ) + δ).emod (L : ℤ) := Int.emod_nonneg _ (ne_of_gt hLpos)
    have hcast : ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) := by
      unfold stepCoordD4
      dsimp
      exact Int.toNat_of_nonneg hnn
    rw [hcast]
    rcases hL_even with ⟨m, hm⟩
    have hq : ((i.val : ℤ) + δ) = ((i.val : ℤ) + δ) % (L : ℤ) + (L : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ)) :=
      (Int.emod_add_mul_ediv ((i.val : ℤ) + δ) (L : ℤ)).symm
    have h2 : (2 : ℤ) ∣ (L : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ)) := by
      refine ⟨m * (((i.val : ℤ) + δ) / (L : ℤ)), ?_⟩
      rw [hm]; ring
    have : (((i.val : ℤ) + δ) % (L : ℤ) + (L : ℤ) * (((i.val : ℤ) + δ) / (L : ℤ))) % 2 =
        (((i.val : ℤ) + δ) % (L : ℤ)) % 2 := by
      rcases h2 with ⟨q, hq2⟩
      rw [hq2, Int.add_mul_emod_self_left]
    rw [← hq] at this
    exact this.symm
  have hsum_even_int :
      ((stepCoordD4 L x.1.1 (rootD4 k 0)).val +
       (stepCoordD4 L x.1.2.1 (rootD4 k 1)).val +
       (stepCoordD4 L x.1.2.2.1 (rootD4 k 2)).val +
       (stepCoordD4 L x.1.2.2.2 (rootD4 k 3)).val : ℤ) % 2 = 0 := by
    have hx_even : ((x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val : ℤ)) % 2 = 0 := by
      rcases x.2 with ⟨m, hm⟩
      have : ((x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val : ℤ)) = 2 * (m : ℤ) := by
        exact_mod_cast (by linarith : x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val = 2 * m)
      rw [this]
      exact Int.mul_emod_right 2 (m : ℤ)
    have hr_even : (rootD4 k 0 + rootD4 k 1 + rootD4 k 2 + rootD4 k 3) % 2 = 0 := by
      rcases hroot_even with ⟨m, hm⟩
      have : rootD4 k 0 + rootD4 k 1 + rootD4 k 2 + rootD4 k 3 = 2 * m := by linarith
      rw [this]
      exact Int.mul_emod_right 2 m
    have hc0 := hcoord x.1.1 (rootD4 k 0)
    have hc1 := hcoord x.1.2.1 (rootD4 k 1)
    have hc2 := hcoord x.1.2.2.1 (rootD4 k 2)
    have hc3 := hcoord x.1.2.2.2 (rootD4 k 3)
    calc
      ((stepCoordD4 L x.1.1 (rootD4 k 0)).val +
       (stepCoordD4 L x.1.2.1 (rootD4 k 1)).val +
       (stepCoordD4 L x.1.2.2.1 (rootD4 k 2)).val +
       (stepCoordD4 L x.1.2.2.2 (rootD4 k 3)).val : ℤ) % 2
        = ((stepCoordD4 L x.1.1 (rootD4 k 0)).val % 2 +
           (stepCoordD4 L x.1.2.1 (rootD4 k 1)).val % 2 +
           (stepCoordD4 L x.1.2.2.1 (rootD4 k 2)).val % 2 +
           (stepCoordD4 L x.1.2.2.2 (rootD4 k 3)).val % 2) % 2 := by
            simp [Int.add_emod]
      _ = (((x.1.1.val : ℤ) + rootD4 k 0) % 2 +
           ((x.1.2.1.val : ℤ) + rootD4 k 1) % 2 +
           ((x.1.2.2.1.val : ℤ) + rootD4 k 2) % 2 +
           ((x.1.2.2.2.val : ℤ) + rootD4 k 3) % 2) % 2 := by
            rw [hc0, hc1, hc2, hc3]
      _ = ((x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val : ℤ) +
           (rootD4 k 0 + rootD4 k 1 + rootD4 k 2 + rootD4 k 3)) % 2 := by
            have h4 : ∀ a b c d : ℤ, (a % 2 + b % 2 + c % 2 + d % 2) % 2 = (a + b + c + d) % 2 := by
              intro a b c d
              have hstep : ∀ u v : ℤ, (u % 2 + v % 2) % 2 = (u + v) % 2 :=
                fun u v => (Int.add_emod u v 2).symm
              have hstepL : ∀ u v : ℤ, (u % 2 + v) % 2 = (u + v) % 2 := by
                intro u v; rw [Int.add_emod (u % 2), Int.emod_emod, ← Int.add_emod]
              calc (a % 2 + b % 2 + c % 2 + d % 2) % 2
                  = ((a % 2 + b % 2) % 2 + (c % 2 + d % 2) % 2) % 2 := by
                      have hass : a % 2 + b % 2 + c % 2 + d % 2 = (a % 2 + b % 2) + (c % 2 + d % 2) := by ring
                      rw [hass, Int.add_emod]
                _ = ((a + b) % 2 + (c + d) % 2) % 2 := by rw [hstep a b, hstep c d]
                _ = ((a + b) + (c + d)) % 2 := hstep (a + b) (c + d)
                _ = (a + b + c + d) % 2 := by congr 1; ring
            rw [h4]
            congr 1; ring
      _ = ((x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val : ℤ) % 2 +
           (rootD4 k 0 + rootD4 k 1 + rootD4 k 2 + rootD4 k 3) % 2) % 2 := by
            rw [Int.add_emod]
      _ = 0 := by rw [hx_even, hr_even]; norm_num
  have hmod_nat : ((stepCoordD4 L x.1.1 (rootD4 k 0)).val +
                   (stepCoordD4 L x.1.2.1 (rootD4 k 1)).val +
                   (stepCoordD4 L x.1.2.2.1 (rootD4 k 2)).val +
                   (stepCoordD4 L x.1.2.2.2 (rootD4 k 3)).val) % 2 = 0 := by
    exact_mod_cast hsum_even_int
  exact Nat.even_iff.mpr hmod_nat

/-- Periodic shift along any of the `24` `D₄` root directions, preserving `SiteD4 L`. -/
def shiftSiteD4 (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) (k : Fin 24) : SiteD4 L :=
  ⟨(stepCoordD4 L x.1.1 (rootD4 k 0),
    stepCoordD4 L x.1.2.1 (rootD4 k 1),
    stepCoordD4 L x.1.2.2.1 (rootD4 k 2),
    stepCoordD4 L x.1.2.2.2 (rootD4 k 3)),
   stepSum_even_rootD4 L hEven x k⟩

/-- Shifting by `k` then by `negRootD4 k` returns to the exact starting site. -/
theorem shiftSiteD4_neg_cancel (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k : Fin 24) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x k) (negRootD4 k) = x := by
  have hroot_neg : ∀ μ : Fin 4, rootD4 (negRootD4 k) μ = -rootD4 k μ := by
    intro μ; fin_cases k <;> fin_cases μ <;> decide
  have hstep_cancel : ∀ (i : Fin L) (δ : ℤ), stepCoordD4 L (stepCoordD4 L i δ) (-δ) = i := by
    intro i δ
    ext
    have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
    have hi_lt : (i.val : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr i.isLt
    have hi_nn : (0 : ℤ) ≤ (i.val : ℤ) := Int.natCast_nonneg _
    have hnn1 : 0 ≤ ((i.val : ℤ) + δ).emod (L : ℤ) := Int.emod_nonneg _ (ne_of_gt hLpos)
    have hnn2 : 0 ≤ ((((i.val : ℤ) + δ).emod (L : ℤ)) + -δ).emod (L : ℤ) :=
      Int.emod_nonneg _ (ne_of_gt hLpos)
    unfold stepCoordD4
    dsimp
    have hcast : (((((i.val : ℤ) + δ).emod (L : ℤ)).toNat : ℤ)) = ((i.val : ℤ) + δ).emod (L : ℤ) :=
      Int.toNat_of_nonneg hnn1
    change Int.toNat ((((((i.val : ℤ) + δ).emod (L : ℤ)).toNat : ℤ) + -δ).emod (L : ℤ)) = i.val
    rw [hcast]
    have hmod_eq : (((i.val : ℤ) + δ).emod (L : ℤ) + -δ).emod (L : ℤ) = (i.val : ℤ) := by
      change (((i.val : ℤ) + δ) % (L : ℤ) + -δ) % (L : ℤ) = (i.val : ℤ)
      rw [Int.add_emod, Int.emod_emod, ← Int.add_emod]
      have hsum : (i.val : ℤ) + δ + -δ = (i.val : ℤ) := by ring
      rw [hsum]
      exact Int.emod_eq_of_lt hi_nn hi_lt
    rw [hmod_eq]
    exact Int.toNat_natCast i.val
  apply Subtype.ext
  dsimp [shiftSiteD4]
  rw [hroot_neg 0, hroot_neg 1, hroot_neg 2, hroot_neg 3]
  rw [hstep_cancel, hstep_cancel, hstep_cancel, hstep_cancel]

/-- Directed link lookup for any of the `24` `D₄` root directions:
    forward links (`k < 12`) read `ω(x, k)`, reverse links (`k ≥ 12`) read `ω(x + k, k - 12)⁻¹`. -/
def linkDirD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (ω : GaugeFieldD4 L G) (x : SiteD4 L) (k : Fin 24) : G :=
  if h : k.val < 12 then ω (x, ⟨k.val, h⟩)
  else (ω (shiftSiteD4 L hEven x k, ⟨k.val - 12,
    Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h) (by simp [show k.val < 12 + 12 from k.isLt])⟩))⁻¹

/-- Local gauge transformation `ω^g(x, d) = g(x) ω(x, d) g(x + posDirD4 d)⁻¹` on `D₄`. -/
def gaugeTransformD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (g : SiteD4 L → G) (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  fun ⟨x, d⟩ => g x * ω (x, d) * (g (shiftSiteD4 L hEven x ⟨d.val, lt_trans d.isLt (by decide)⟩))⁻¹

/-- Exact gauge covariance of `linkDirD4` across all `24` directions (both forward and reverse). -/
theorem linkDirD4_gauge_cov (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (g : SiteD4 L → G) (ω : GaugeFieldD4 L G) (x : SiteD4 L) (k : Fin 24) :
    linkDirD4 L hEven (gaugeTransformD4 L hEven g ω) x k =
      g x * linkDirD4 L hEven ω x k * (g (shiftSiteD4 L hEven x k))⁻¹ := by
  unfold linkDirD4 gaugeTransformD4
  by_cases h : k.val < 12
  · simp [h]
  · simp only [h, ↓reduceDIte]
    have hsub_lt24 : k.val - 12 < 24 := by
      have hk := k.isLt
      have hge : 12 ≤ k.val := Nat.le_of_not_lt h
      exact lt_trans (Nat.sub_lt_left_of_lt_add hge (show k.val < 12 + 12 from hk)) (by decide)
    have hneg_eq : (⟨k.val - 12, hsub_lt24⟩ : Fin 24) = negRootD4 k := by
      have hk := k.isLt
      have hge : 12 ≤ k.val := Nat.le_of_not_lt h
      apply Fin.ext
      dsimp [negRootD4]
      have hadd : k.val + 12 = (k.val - 12) + 24 := by
        calc k.val + 12 = (k.val - 12 + 12) + 12 := by rw [Nat.sub_add_cancel hge]
          _ = (k.val - 12) + 24 := by rw [Nat.add_assoc]
      rw [hadd, Nat.add_mod_right, Nat.mod_eq_of_lt hsub_lt24]
    have hback : shiftSiteD4 L hEven (shiftSiteD4 L hEven x k) ⟨k.val - 12, hsub_lt24⟩ = x := by
      rw [hneg_eq]
      exact shiftSiteD4_neg_cancel L hEven x k
    rw [hback]
    group

/-- Oriented equilateral triangle holonomy `U(x → x+a) * U(x+a → x+b) * U(x → x+b)⁻¹`. -/
def triHolonomyD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (ω : GaugeFieldD4 L G) (x : SiteD4 L) (t : Fin 96) : G :=
  let ⟨a, b, c⟩ := tri96 t
  linkDirD4 L hEven ω x a *
  linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c *
  (linkDirD4 L hEven ω x b)⁻¹

/-- `shiftSiteD4` closure for every triangle triple `(a, b, c) ∈ tri96`: `(x + a) + c = x + b`. -/
theorem shiftSiteD4_tri_closes (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (t : Fin 96) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2 =
      shiftSiteD4 L hEven x (tri96 t).2.1 := by
  have hvec : ∀ μ : Fin 4,
      rootD4 (tri96 t).1 μ + rootD4 (tri96 t).2.2 μ = rootD4 (tri96 t).2.1 μ := by
    intro μ; revert t μ; decide
  have hstep_add : ∀ (i : Fin L) (δ₁ δ₂ : ℤ),
      stepCoordD4 L (stepCoordD4 L i δ₁) δ₂ = stepCoordD4 L i (δ₁ + δ₂) := by
    intro i δ₁ δ₂
    ext
    have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
    have hnn1 : 0 ≤ ((i.val : ℤ) + δ₁).emod (L : ℤ) := Int.emod_nonneg _ (ne_of_gt hLpos)
    unfold stepCoordD4; dsimp
    rw [Int.toNat_of_nonneg hnn1]
    congr 1
    change (((i.val : ℤ) + δ₁) % (L : ℤ) + δ₂) % (L : ℤ) = ((i.val : ℤ) + (δ₁ + δ₂)) % (L : ℤ)
    rw [Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc]
  apply Subtype.ext
  dsimp [shiftSiteD4]
  rw [hstep_add, hstep_add, hstep_add, hstep_add, hvec 0, hvec 1, hvec 2, hvec 3]

/-- Unscaled `D₄` Wilson defect sum `S₁(ω) = (1/3) * ∑_{x, t : Fin 96} (1 - χ(U_△(x, t)))`,
    matching `32` unoriented equilateral triangles per `SiteD4 L` site (`96 / 3 = 32`). -/
noncomputable def wilsonBaseDefectD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  (1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - χ (triHolonomyD4 L hEven ω x t))

/-- Full 4D `D₄` Wilson gauge action `S_{D₄,L,β}(ω) = β * S₁(ω)` (`β_D4 = N / g²`). -/
noncomputable def wilsonActionD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (β : ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  β * wilsonBaseDefectD4 L hEven χ ω

/-- Continuous 4D `D₄` Wilson Boltzmann weight `exp(-S_{D₄,L,β}(ω))`. -/
noncomputable def wilsonBoltzmannWeightD4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} [Group G]
    (χ : G → ℝ) (β : ℝ) (ω : GaugeFieldD4 L G) : ℝ :=
  Real.exp (-wilsonActionD4 L hEven χ β ω)

section D4CompactHaar

variable (L : ℕ) [NeZero L] (hEven : Even L)
variable (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]

/-- Normalized continuous product Haar probability measure on `GaugeFieldD4 L G`. -/
noncomputable def wilsonHaarD4 : Measure (GaugeFieldD4 L G) :=
  haarMeasure (⊤ : PositiveCompacts (GaugeFieldD4 L G))

instance wilsonHaarD4_isHaarMeasure : IsHaarMeasure (wilsonHaarD4 L G) :=
  isHaarMeasure_haarMeasure (⊤ : PositiveCompacts (GaugeFieldD4 L G))

instance wilsonHaarD4_isProbabilityMeasure : IsProbabilityMeasure (wilsonHaarD4 L G) :=
  ⟨by unfold wilsonHaarD4; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩

/-- Continuous 4D `D₄` Wilson–Haar partition function `Z_{D₄,L,β}`. -/
noncomputable def wilsonPartitionD4 (χ : G → ℝ) (β : ℝ) : ℝ :=
  ∫ ω : GaugeFieldD4 L G, wilsonBoltzmannWeightD4 L hEven χ β ω ∂(wilsonHaarD4 L G)

end D4CompactHaar

/-- 1. Exact `D₄` geometry (`Even L ∧ 4 ≤ L`): cardinality `L⁴ / 2`, all `24` root vectors
       pairwise distinct mod `L` (preventing `L = 2` collapse), `96` incident triangles (`32`/site),
       exact plane-bivector isotropy `∑_{t ∈ tri96} B_{ab}² = 12` (`4 = 2 V_cell` per site) in all
       6 planes `(a < b)`, and exact `0` off-diagonal plane mixing. -/
theorem d4_card_24_roots_distinct_and_plane_isotropy_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) :
    Fintype.card (SiteD4 L) = L ^ 4 / 2 ∧
    (∀ k₁ k₂ : Fin 24,
      (∀ μ : Fin 4, (rootD4 k₁ μ).emod (L : ℤ) = (rootD4 k₂ μ).emod (L : ℤ)) → k₁ = k₂) ∧
    tri96Data.length = 96 ∧
    (∀ a b : Fin 4, a < b →
      (tri96Data.foldl (fun acc tr =>
        acc + (rootD4 tr.1 a * rootD4 tr.2.1 b - rootD4 tr.1 b * rootD4 tr.2.1 a) ^ 2) 0) = 48) ∧
    (∀ a b c d : Fin 4, a < b → c < d → (a, b) ≠ (c, d) →
      (tri96Data.foldl (fun acc tr =>
        acc + (rootD4 tr.1 a * rootD4 tr.2.1 b - rootD4 tr.1 b * rootD4 tr.2.1 a) *
              (rootD4 tr.1 c * rootD4 tr.2.1 d - rootD4 tr.1 d * rootD4 tr.2.1 c)) 0) = 0) := by
  have hcard : Fintype.card (SiteD4 L) = L ^ 4 / 2 := by
    let flip : Site4D L → Site4D L := fun x =>
      (⟨(x.1.val + 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩, x.2.1, x.2.2.1, x.2.2.2)
    have hflip_parity : ∀ x : Site4D L,
        Even (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val) ↔
        ¬ Even ((flip x).1.val + (flip x).2.1.val + (flip x).2.2.1.val + (flip x).2.2.2.val) := by
      intro x
      rcases hEven with ⟨m, hm⟩
      have hmod : ((x.1.val + 1) % L) % 2 = (x.1.val + 1) % 2 := by
        by_cases hlt : x.1.val + 1 < L
        · rw [Nat.mod_eq_of_lt hlt]
        · have heq : x.1.val + 1 = L := Nat.le_antisymm (Nat.succ_le_of_lt x.1.isLt) (Nat.le_of_not_lt hlt)
          rw [heq, Nat.mod_self, hm, ← two_mul, Nat.mul_mod_right]
      simp only [Nat.even_iff, flip]
      have h1 : ((x.1.val + 1) % L + x.2.1.val + x.2.2.1.val + x.2.2.2.val) % 2 =
          (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val + 1) % 2 := by
        calc ((x.1.val + 1) % L + x.2.1.val + x.2.2.1.val + x.2.2.2.val) % 2
            = ((x.1.val + 1) % L % 2 + (x.2.1.val + x.2.2.1.val + x.2.2.2.val) % 2) % 2 := by
                have hass : (x.1.val + 1) % L + x.2.1.val + x.2.2.1.val + x.2.2.2.val =
                    (x.1.val + 1) % L + (x.2.1.val + x.2.2.1.val + x.2.2.2.val) := by ring
                rw [hass, Nat.add_mod]
          _ = ((x.1.val + 1) % 2 + (x.2.1.val + x.2.2.1.val + x.2.2.2.val) % 2) % 2 := by
                rw [hmod]
          _ = ((x.1.val + 1) + (x.2.1.val + x.2.2.1.val + x.2.2.2.val)) % 2 := by
                rw [← Nat.add_mod]
          _ = (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val + 1) % 2 := by
                congr 1; ring
      rw [h1]
      rcases Nat.mod_two_eq_zero_or_one (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val) with h0 | h1'
      · simp [Nat.add_mod, h0]
      · simp [Nat.add_mod, h1']
    let e : SiteD4 L ≃ { x : Site4D L // ¬ Even (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val) } :=
      { toFun := fun x => ⟨flip x.1, (hflip_parity x.1).mp x.2⟩
        invFun := fun y => ⟨(⟨(y.1.1.val + L - 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩, y.1.2.1, y.1.2.2.1, y.1.2.2.2), by
          have hback : flip (⟨(y.1.1.val + L - 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩, y.1.2.1, y.1.2.2.1, y.1.2.2.2) = y.1 := by
            have hc : ((y.1.1.val + L - 1) % L + 1) % L = y.1.1.val := by
              have hLpos : 0 < L := NeZero.pos L
              by_cases hz : y.1.1.val = 0
              · rw [hz, zero_add, Nat.mod_eq_of_lt (Nat.sub_lt hLpos one_pos),
                    show L - 1 + 1 = L by exact Nat.sub_add_cancel (Nat.succ_le_of_lt hLpos), Nat.mod_self]
              · have hpos : 1 ≤ y.1.1.val := Nat.pos_of_ne_zero hz
                have hrew : y.1.1.val + L - 1 = (y.1.1.val - 1) + L := by
                  rw [Nat.add_comm, Nat.add_sub_assoc hpos, Nat.add_comm]
                rw [hrew, Nat.add_mod_right,
                    Nat.mod_eq_of_lt (lt_of_le_of_lt (Nat.sub_le _ _) y.1.1.isLt),
                    Nat.sub_add_cancel hpos, Nat.mod_eq_of_lt y.1.1.isLt]
            dsimp [flip]; exact Prod.ext (Fin.ext hc) rfl
          have hinv := hflip_parity (⟨(y.1.1.val + L - 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩, y.1.2.1, y.1.2.2.1, y.1.2.2.2)
          rw [hback] at hinv
          by_contra hnot
          have hn := hinv.not.mp hnot
          exact hn y.2⟩
        left_inv := fun x => by
          apply Subtype.ext; dsimp only [flip]; refine Prod.ext ?_ rfl; apply Fin.ext
          dsimp [flip]
          have hLpos : 0 < L := NeZero.pos L
          by_cases hlast : x.1.1.val + 1 < L
          · rw [Nat.mod_eq_of_lt hlast]
            have hrew : x.1.1.val + 1 + L - 1 = x.1.1.val + L := by
              rw [Nat.add_comm (x.1.1.val + 1), Nat.add_sub_assoc (Nat.succ_pos _), Nat.succ_sub_one, Nat.add_comm]
            rw [hrew, Nat.add_mod_right, Nat.mod_eq_of_lt x.1.1.isLt]
          · have heq : x.1.1.val + 1 = L := Nat.le_antisymm (Nat.succ_le_of_lt x.1.1.isLt) (Nat.le_of_not_lt hlast)
            rw [heq, Nat.mod_self, zero_add, Nat.mod_eq_of_lt (Nat.sub_lt hLpos one_pos)]
            exact (congrArg (· - 1) heq.symm).trans (Nat.add_sub_cancel _ 1)
        right_inv := fun y => by
          apply Subtype.ext; dsimp only [flip]; refine Prod.ext ?_ rfl; apply Fin.ext
          dsimp [flip]
          have hLpos : 0 < L := NeZero.pos L
          by_cases hz : y.1.1.val = 0
          · rw [hz, zero_add, Nat.mod_eq_of_lt (Nat.sub_lt hLpos one_pos),
                show L - 1 + 1 = L from Nat.sub_add_cancel (Nat.succ_le_of_lt hLpos), Nat.mod_self]
          · have hpos : 1 ≤ y.1.1.val := Nat.pos_of_ne_zero hz
            have hrew : y.1.1.val + L - 1 = (y.1.1.val - 1) + L := by
              rw [Nat.add_comm, Nat.add_sub_assoc hpos, Nat.add_comm]
            rw [hrew, Nat.add_mod_right,
                Nat.mod_eq_of_lt (lt_of_le_of_lt (Nat.sub_le _ _) y.1.1.isLt),
                Nat.sub_add_cancel hpos, Nat.mod_eq_of_lt y.1.1.isLt] }
    have hsplit_card :
        Fintype.card (SiteD4 L) +
          Fintype.card { x : Site4D L // ¬ Even (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val) } =
        Fintype.card (Site4D L) := by
      have hle := Fintype.card_subtype_le (fun x : Site4D L => Even (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val))
      have hc := Fintype.card_subtype_compl (fun x : Site4D L => Even (x.1.val + x.2.1.val + x.2.2.1.val + x.2.2.2.val))
      rw [hc]
      exact Nat.add_sub_cancel' hle
    have heq_card := Fintype.card_congr e
    have htot : Fintype.card (Site4D L) = L ^ 4 := by
      simp [Site4D, pow_succ, mul_assoc]
    have h2 : 2 * Fintype.card (SiteD4 L) = L ^ 4 := by
      linarith
    rw [← h2, Nat.mul_div_right _ (by decide : 0 < 2)]
  have hdist : ∀ k₁ k₂ : Fin 24,
      (∀ μ : Fin 4, (rootD4 k₁ μ).emod (L : ℤ) = (rootD4 k₂ μ).emod (L : ℤ)) → k₁ = k₂ := by
    intro k₁ k₂ hmod
    have hcoord_eq : ∀ μ : Fin 4, rootD4 k₁ μ = rootD4 k₂ μ := by
      intro μ
      have hb : ∀ k : Fin 24, -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by
        intro k; revert k μ; decide
      have h1 := hb k₁; have h2 := hb k₂
      have hm := hmod μ
      have hL3 : (3 : ℤ) ≤ (L : ℤ) := by exact_mod_cast (le_trans (by decide : 3 ≤ 4) hL4)
      have hsub : (L : ℤ) ∣ (rootD4 k₁ μ - rootD4 k₂ μ) := by
        have := Int.emod_eq_emod_iff_emod_sub_eq_zero.mp hm
        exact Int.dvd_of_emod_eq_zero this
      rcases hsub with ⟨q, hq⟩
      have hlo : -2 ≤ rootD4 k₁ μ - rootD4 k₂ μ := by linarith
      have hhi : rootD4 k₁ μ - rootD4 k₂ μ ≤ 2 := by linarith
      have hq0 : q = 0 := by
        by_contra hne
        rcases lt_or_gt_of_ne hne with hneg | hpos
        · have : (L : ℤ) * q ≤ -L := by nlinarith
          linarith
        · have : (L : ℤ) ≤ (L : ℤ) * q := by nlinarith
          linarith
      rw [hq0, mul_zero] at hq
      linarith
    have hinj : ∀ a b : Fin 24, (∀ μ : Fin 4, rootD4 a μ = rootD4 b μ) → a = b := by decide
    exact hinj k₁ k₂ hcoord_eq
  have hiso : ∀ a b : Fin 4, a < b →
      (tri96Data.foldl (fun acc tr =>
        acc + (rootD4 tr.1 a * rootD4 tr.2.1 b - rootD4 tr.1 b * rootD4 tr.2.1 a) ^ 2) 0) = 48 := by
    intro a b hab
    fin_cases a <;> fin_cases b <;> first | (exfalso; exact absurd hab (by decide)) | rfl
  have hcross : ∀ a b c d : Fin 4, a < b → c < d → (a, b) ≠ (c, d) →
      (tri96Data.foldl (fun acc tr =>
        acc + (rootD4 tr.1 a * rootD4 tr.2.1 b - rootD4 tr.1 b * rootD4 tr.2.1 a) *
              (rootD4 tr.1 c * rootD4 tr.2.1 d - rootD4 tr.1 d * rootD4 tr.2.1 c)) 0) = 0 := by
    intro a b c d hab hcd hne
    fin_cases a <;> fin_cases b <;> fin_cases c <;> fin_cases d <;>
      first | (exfalso; exact absurd hab (by decide))
            | (exfalso; exact absurd hcd (by decide))
            | (exfalso; exact hne rfl)
            | rfl
  exact ⟨hcard, hdist, by decide, hiso, hcross⟩

/-- 2. Exact `D₄` triangle holonomy gauge covariance, vacuum vanishing, non-negativity,
       continuity, and local gauge invariance of `wilsonActionD4`. -/
theorem d4_tri_holonomy_gauge_covariance_and_action_invariance_4d
    (L : ℕ) [NeZero L] (hEven : Even L)
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (χ : G → ℝ) (hχ_cont : Continuous χ)
    (hχ_one : χ 1 = 1) (hχ_le_one : ∀ u : G, χ u ≤ 1)
    (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u) :
    (∀ (g : SiteD4 L → G) (ω : GaugeFieldD4 L G) (x : SiteD4 L) (t : Fin 96),
      triHolonomyD4 L hEven (gaugeTransformD4 L hEven g ω) x t =
        g x * triHolonomyD4 L hEven ω x t * (g x)⁻¹) ∧
    wilsonBaseDefectD4 L hEven χ 1 = 0 ∧
    (∀ ω : GaugeFieldD4 L G, 0 ≤ wilsonBaseDefectD4 L hEven χ ω) ∧
    (∀ (β : ℝ) (g : SiteD4 L → G) (ω : GaugeFieldD4 L G),
      wilsonActionD4 L hEven χ β (gaugeTransformD4 L hEven g ω) =
        wilsonActionD4 L hEven χ β ω) ∧
    Continuous (wilsonBaseDefectD4 L hEven χ) := by
  have hcov : ∀ (g : SiteD4 L → G) (ω : GaugeFieldD4 L G) (x : SiteD4 L) (t : Fin 96),
      triHolonomyD4 L hEven (gaugeTransformD4 L hEven g ω) x t =
        g x * triHolonomyD4 L hEven ω x t * (g x)⁻¹ := by
    intro g ω x t
    have hcl := shiftSiteD4_tri_closes L hEven x t
    unfold triHolonomyD4
    cases htr : tri96 t with
    | mk a bc =>
      cases bc with
      | mk b c =>
        simp only [htr] at hcl ⊢
        rw [linkDirD4_gauge_cov, linkDirD4_gauge_cov, linkDirD4_gauge_cov, hcl]
        group
  have hlink_cont : ∀ (x : SiteD4 L) (k : Fin 24),
      Continuous (fun ω : GaugeFieldD4 L G => linkDirD4 L hEven ω x k) := by
    intro x k
    unfold linkDirD4
    by_cases h : k.val < 12
    · simp only [h, ↓reduceDIte]
      exact continuous_apply (x, (⟨k.val, h⟩ : Fin 12))
    · simp only [h, ↓reduceDIte]
      exact (continuous_apply _).inv
  refine ⟨hcov, ?_, ?_, ?_, ?_⟩
  · unfold wilsonBaseDefectD4 triHolonomyD4 linkDirD4
    simp [hχ_one]
  · intro ω
    unfold wilsonBaseDefectD4
    refine mul_nonneg (by norm_num) ?_
    exact Finset.sum_nonneg fun x _ => Finset.sum_nonneg fun t _ => sub_nonneg.mpr (hχ_le_one _)
  · intro β g ω
    unfold wilsonActionD4 wilsonBaseDefectD4
    congr 2
    refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun t _ => ?_
    rw [hcov, hχ_conj]
  · unfold wilsonBaseDefectD4
    refine continuous_const.mul (continuous_finsetSum _ fun x _ =>
      continuous_finsetSum _ fun t _ => continuous_const.sub (hχ_cont.comp ?_))
    unfold triHolonomyD4
    exact ((hlink_cont _ _).mul (hlink_cont _ _)).mul (hlink_cont _ _).inv

/-- 3. **FLAG1A on `D₄` (Action-Bridge Check 1A+):** Exact 4D `SU(3)` `D₄` Wilson–Haar
       gauge invariance of the partition function using compact-group left+right Haar invariance. -/
theorem d4_flag1a_wilson_haar_gauge_invariance_4d
    (L : ℕ) [NeZero L] (hEven : Even L)
    (g : SiteD4 L → SUNGroup 3) (β : ℝ) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (gaugeTransformD4 L hEven g ω)
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hact := (d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1).2.2.2.1
  unfold wilsonPartitionD4 wilsonBoltzmannWeightD4
  refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
  dsimp only
  rw [hact β g ω]

/-- 4. Exact `D₄` partition sandwich `0 < Z_{D₄,L,β} ≤ 1` directly on `wilsonHaarD4 L (SUNGroup 3)`. -/
theorem d4_wilson_partition_pos_and_le_one_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  let μ := wilsonHaarD4 L (SUNGroup 3)
  have hw_cont : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  have hw_int : Integrable (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) μ :=
    hw_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hB_open : IsOpen {ω : GaugeFieldD4 L (SUNGroup 3) | wilsonBaseDefectD4 L hEven (sunChar 3) ω < 1} :=
    isOpen_Iio.preimage hbase.2.2.2.2
  have hB_ne : {ω : GaugeFieldD4 L (SUNGroup 3) | wilsonBaseDefectD4 L hEven (sunChar 3) ω < 1}.Nonempty :=
    ⟨1, by simp [hbase.2.1]⟩
  have hμB : 0 < μ.real {ω : GaugeFieldD4 L (SUNGroup 3) | wilsonBaseDefectD4 L hEven (sunChar 3) ω < 1} := by
    rw [Measure.real]
    exact ENNReal.toReal_pos (hB_open.measure_pos μ hB_ne).ne' (measure_ne_top μ _)
  have h_on_B : ∀ ω ∈ {ω : GaugeFieldD4 L (SUNGroup 3) | wilsonBaseDefectD4 L hEven (sunChar 3) ω < 1},
      Real.exp (-β) ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω := by
    intro ω hω
    unfold wilsonBoltzmannWeightD4 wilsonActionD4
    exact Real.exp_le_exp.mpr (by nlinarith [show wilsonBaseDefectD4 L hEven (sunChar 3) ω < 1 from hω])
  have h_lb : μ.real {ω | wilsonBaseDefectD4 L hEven (sunChar 3) ω < 1} * Real.exp (-β) ≤
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β := by
    have hm := setIntegral_mono_on integrableOn_const hw_int.integrableOn hB_open.measurableSet h_on_B
    rw [setIntegral_const, smul_eq_mul] at hm
    exact le_trans hm (setIntegral_le_integral hw_int (Filter.Eventually.of_forall fun _ => le_of_lt (Real.exp_pos _)))
  have h_ub : wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ≤ 1 := by
    unfold wilsonPartitionD4
    have hm := integral_mono hw_int (integrable_const (1 : ℝ)) fun ω => by
      unfold wilsonBoltzmannWeightD4 wilsonActionD4
      exact (Real.exp_le_exp.mpr (by linarith [mul_nonneg hβ (hbase.2.2.1 ω)])).trans_eq Real.exp_zero
    have h1 : (∫ _ : GaugeFieldD4 L (SUNGroup 3), (1 : ℝ) ∂μ) = 1 := by
      rw [integral_const, smul_eq_mul, mul_one, Measure.real, measure_univ, ENNReal.toReal_one]
    linarith
  exact ⟨lt_of_lt_of_le (mul_pos hμB (Real.exp_pos _)) h_lb, h_ub⟩

/-- 5. Milestone F162 Capstone: binds `D₄` geometry (`L⁴/2`, `24` distinct roots, `4 a₀⁴ = 2 V_cell`
       isotropy, `0` cross-plane mixing), `FLAG1A` gauge invariance on `wilsonHaarD4`,
       `0 < Z_{D₄} ≤ 1`, and preserves `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f162_d4_action_and_flag1a_capstone_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (g : SiteD4 L → SUNGroup 3) (β : ℝ) (hβ : 0 ≤ β)
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    Fintype.card (SiteD4 L) = L ^ 4 / 2 ∧
    tri96Data.length = 96 ∧
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (gaugeTransformD4 L hEven g ω)
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ≤ 1 ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hgeo := d4_card_24_roots_distinct_and_plane_isotropy_4d L hEven hL4
  have hgi := d4_flag1a_wilson_haar_gauge_invariance_4d L hEven g β
  have hZ := d4_wilson_partition_pos_and_le_one_4d L hEven β hβ
  exact ⟨hgeo.1, hgeo.2.2.1, hgi, hZ.1, hZ.2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
