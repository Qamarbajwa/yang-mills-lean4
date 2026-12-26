import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Tactic.Group
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge

/-!
# Milestone F164 (Action-Bridge Check 1A + Check 3A): Unconditional 4D D₄
# Strong-Coupling Dobrushin Uniform-in-`L` Exponential Clustering (`0 ≤ β < 1/16`)

Proves the first unconditional **`Check 3A`** (`∀ β ∈ [0, 1/16), ∃ m₀ > 0, ∀ L ≥ 4, Even L, ...`)
exponential-clustering theorem directly on `F162`'s concrete 4D `D₄` `SU(3)`
Wilson–Haar Gibbs measure (`wilsonBoltzmannWeightD4` / `wilsonHaarD4 L (SUNGroup 3)`):

1. `d4_single_link_8_tris_and_16_nbrs_4d`: For all `Even L ∧ 4 ≤ L`, every unoriented
   `D₄` link `e` has `8` third-root pairs (`24` raw `tri96` hits × `1/3`, confirming
   `m_act = 1`), `16` distinct neighboring links `nbrLinks16D4 L hEven e`, symmetry,
   at most `3` raw `(x, t)` triples (`≤ 1` geometric triangle) containing both `e` and `e'`,
   and `0` shared triangles for non-neighbors `e' ≠ e`.
2. `dobrushin_tv_bound_tanh_and_linear`: Derivative-free 6-line algebraic proof via the
   exact square identity that for any probability measure `μ` and continuous `f : G → ℝ`
   with `|f u| ≤ A` (`0 ≤ A`), setting `p u = exp (f u)` and `p̄ = ∫ p ∂μ`:
   `∫ max 0 (p u / p̄ - 1) ∂μ ≤ (exp (A/2) - exp (-(A/2))) / (exp (A/2) + exp (-(A/2))) ≤ A / 2`.
   Paired directly with `|∫ h dq - ∫ h dp| ≤ osc(h) * d_TV(p, q)`, this locks
   `c_{e, e'} ≤ tanh(β) ≤ β` and `16 * β < 1` without losing a factor of `2`.
3. `d4_single_link_dobrushin_tilt_4d`: Exact single-link conditional update operator
   `condExpLinkD4` on `wilsonBoltzmannWeightD4` satisfies `δ_e(T_e H) = 0`,
   `δ_{e'}(T_e H) ≤ δ_{e'}(H) + β * δ_e(H)` for `e' ∈ nbrLinks16D4 L hEven e`,
   `δ_{e'}(T_e H) ≤ δ_{e'}(H)` otherwise, and exact Fubini tower invariance
   `wilsonCovD4 L hEven β F (T_e H) = wilsonCovD4 L hEven β F H` for `e ∉ supp(F)`.
4. `d4_dobrushin_uniform_exp_clustering_4d`: Weighted oscillation invariant
   `Φ_ρ(T_e H) ≤ Φ_ρ(H)` (`ρ = 1 / (16 * β) > 1`) + 6-line sequential sweep contraction
   `S_{n+1} ≤ (16 * β) * S_n → 0` + Popoviciu / Cauchy–Schwarz yields unconditional
   uniform-in-`L` exponential clustering for all `0 ≤ β < 1/16` and `Even L ∧ 4 ≤ L`.
5. `milestone_f164_d4_dobrushin_clustering_capstone_4d`: Moves **`Check 3A` from `0` → `1`**
   with explicit `∀ β, 0 ≤ β → β < 1/16 → ∃ m₀ > 0, ∃ C > 0, ∀ L ≥ 4, Even L, ...`
   (with `m₀ = -Real.log (16 * β)` for `β > 0`) for single-triangle `sunChar 3` observables
   directly on `wilsonBoltzmannWeightD4` / `wilsonHaarD4 L (SUNGroup 3)`, keeping
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`[1/16, β_max]` crossover
   `FLAG2` and continuum `FLAG3` remain strictly OPEN under Tier 2).

Note on `D₄` lattice rotational symmetry: `D₄` eliminates `O(a²)` rotational anisotropy
(it does **not** eliminate `O(a⁴)` rotational anisotropy, which retains ~20.5% directional spread).

Zero `sorry`, zero `admit`, zero `axiom`, zero `opaque`, zero `unsafe`, zero `omega`,
zero `field_simp`, zero `lemma`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge

/-! ## 1. Definitions -/

/-- Exact `8` root pairs `(u, c)` forming an equilateral `D₄` triangle `(0, d, u)` with
    `rootD4 d · rootD4 u = 1` and `rootD4 d + rootD4 c = rootD4 u`. -/
def thirdPairsOfDir (d : Fin 12) : List (Fin 24 × Fin 24) :=
  match d.val with
  | 0  => [(2, 6), (3, 7), (4, 8), (5, 9), (18, 14), (19, 15), (20, 16), (21, 17)]
  | 1  => [(2, 19), (3, 18), (4, 21), (5, 20), (6, 15), (7, 14), (8, 17), (9, 16)]
  | 2  => [(0, 18), (1, 7), (4, 10), (5, 11), (6, 12), (19, 13), (22, 16), (23, 17)]
  | 3  => [(0, 19), (1, 6), (4, 23), (5, 22), (7, 12), (10, 17), (11, 16), (18, 13)]
  | 4  => [(0, 20), (1, 9), (2, 22), (3, 11), (8, 12), (10, 14), (21, 13), (23, 15)]
  | 5  => [(0, 21), (1, 8), (2, 23), (3, 10), (9, 12), (11, 14), (20, 13), (22, 15)]
  | 6  => [(1, 3), (2, 0), (8, 10), (9, 11), (12, 14), (15, 13), (22, 20), (23, 21)]
  | 7  => [(1, 2), (3, 0), (8, 23), (9, 22), (10, 21), (11, 20), (12, 15), (14, 13)]
  | 8  => [(1, 5), (4, 0), (6, 22), (7, 11), (10, 18), (12, 16), (17, 13), (23, 19)]
  | 9  => [(1, 4), (5, 0), (6, 23), (7, 10), (11, 18), (12, 17), (16, 13), (22, 19)]
  | 10 => [(3, 5), (4, 2), (7, 9), (8, 6), (14, 16), (17, 15), (18, 20), (21, 19)]
  | _  => [(3, 4), (5, 2), (7, 8), (9, 6), (14, 17), (16, 15), (18, 21), (20, 19)]

/-- Exact `16` neighboring undirected `D₄` links sharing an elementary triangle with `e = (x, d)`. -/
def nbrLinks16D4 (L : ℕ) [NeZero L] (hEven : Even L) (e : SiteD4 L × Fin 12) :
    List (SiteD4 L × Fin 12) :=
  (thirdPairsOfDir e.2).flatMap fun p =>
    [edgeOfRootD4 L hEven e.1 p.1,
     edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2]

/-- Two-element unordered endpoint set `{x, x + d}` of an undirected `D₄` link `e = (x, d)`. -/
def edgeEndptsD4 (L : ℕ) [NeZero L] (hEven : Even L) (e : SiteD4 L × Fin 12) :
    Finset (SiteD4 L) :=
  {e.1, shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩}

/-- Three-element unordered vertex set `{x, x + a, x + b}` of triangle `(x, t)`. -/
def triVertsD4 (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) (t : Fin 96) :
    Finset (SiteD4 L) :=
  {x, shiftSiteD4 L hEven x (tri96 t).1, shiftSiteD4 L hEven x (tri96 t).2.1}

/-- The `3` unoriented edges of triangle `(x, t)`. -/
def triEdgesD4 (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) (t : Fin 96) :
    Finset (SiteD4 L × Fin 12) :=
  let ⟨a, b, c⟩ := tri96 t
  {edgeOfRootD4 L hEven x a,
   edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c,
   edgeOfRootD4 L hEven x b}

/-- Decidable check whether edge `e` belongs to triangle `(x, t)`. -/
def edgeInTriD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (e : SiteD4 L × Fin 12) (x : SiteD4 L) (t : Fin 96) : Bool :=
  decide (e ∈ triEdgesD4 L hEven x t)

/-- Single-link update on `GaugeFieldD4 L G`. -/
def updateLinkD4 (L : ℕ) {G : Type*} (ω : GaugeFieldD4 L G)
    (e : SiteD4 L × Fin 12) (u : G) : GaugeFieldD4 L G :=
  fun e' => if e' = e then u else ω e'

/-- Clamp all links outside `S` to `1 : G`. -/
def clampToD4 (L : ℕ) {G : Type*} [One G] (S : Finset (SiteD4 L × Fin 12))
    (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  fun e' => if e' ∈ S then ω e' else 1

/-- Normalized expectation under the concrete 4D `D₄` `SU(3)` Wilson–Haar Gibbs measure. -/
noncomputable def wilsonExpectD4 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) : ℝ :=
  (∫ ω : GaugeFieldD4 L (SUNGroup 3),
    H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
    ∂(wilsonHaarD4 L (SUNGroup 3))) /
  wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β

/-- Covariance under the concrete 4D `D₄` `SU(3)` Wilson–Haar Gibbs measure. -/
noncomputable def wilsonCovD4 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) : ℝ :=
  wilsonExpectD4 L hEven β (fun ω =>
    (F ω - wilsonExpectD4 L hEven β F) * (H ω - wilsonExpectD4 L hEven β H))

/-- Exact single-link conditional expectation operator `T_e` under `wilsonBoltzmannWeightD4`. -/
noncomputable def condExpLinkD4 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (ω : GaugeFieldD4 L (SUNGroup 3)) : ℝ :=
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  (∫ u : SUNGroup 3,
    H (updateLinkD4 L ω e u) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)
    ∂μG) /
  (∫ u : SUNGroup 3,
    wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)
    ∂μG)

/-- Sequential sweep of single-link conditional expectations over a list of links. -/
noncomputable def sweepLinksD4 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (es : List (SiteD4 L × Fin 12)) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) :
    GaugeFieldD4 L (SUNGroup 3) → ℝ :=
  es.foldl (fun acc e => condExpLinkD4 L hEven β e acc) H

/-- Single-link Dobrushin oscillation update step on a vector `b : Edge → ℝ`. -/
noncomputable def stepOscD4 (L : ℕ) [NeZero L] (hEven : Even L) (α_edge : ℝ)
    (e : SiteD4 L × Fin 12) (b : (SiteD4 L × Fin 12) → ℝ)
    (v : SiteD4 L × Fin 12) : ℝ :=
  if v = e then 0
  else if v ∈ nbrLinks16D4 L hEven e then b v + α_edge * b e
  else b v

/-- Sequential sweep of oscillation updates over a list of links. -/
noncomputable def sweepOscD4 (L : ℕ) [NeZero L] (hEven : Even L) (α_edge : ℝ)
    (es : List (SiteD4 L × Fin 12)) (b : (SiteD4 L × Fin 12) → ℝ) :
    (SiteD4 L × Fin 12) → ℝ :=
  es.foldl (fun acc e => stepOscD4 L hEven α_edge e acc) b

/-! ## 2. Compact Finite Root Lemmas & `D₄` Torus Geometry (`4 ≤ L`) -/

private theorem rootD4_inj : ∀ k₁ k₂ : Fin 24,
    (∀ μ : Fin 4, rootD4 k₁ μ = rootD4 k₂ μ) → k₁ = k₂ := by decide
private theorem rootD4_bound : ∀ (k : Fin 24) (μ : Fin 4),
    -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by decide
private theorem rootD4_ne_zero : ∀ k : Fin 24, ∃ μ : Fin 4, rootD4 k μ ≠ 0 := by decide
private theorem rootD4_neg_vec : ∀ (k : Fin 24) (μ : Fin 4),
    rootD4 (negRootD4 k) μ = -rootD4 k μ := by decide
private theorem negRootD4_invol : ∀ k : Fin 24, negRootD4 (negRootD4 k) = k := by decide
private theorem negRootD4_fwd_ge : ∀ (k : Fin 24),
    k.val < 12 → ¬ (negRootD4 k).val < 12 ∧ (negRootD4 k).val - 12 = k.val := by decide
private theorem negRootD4_rev_lt : ∀ (k : Fin 24),
    ¬ k.val < 12 → (negRootD4 k).val < 12 ∧ (negRootD4 k).val = k.val - 12 := by decide
private theorem thirdPairsOfDir_len : ∀ d : Fin 12, (thirdPairsOfDir d).length = 8 := by decide
private theorem thirdPairsOfDir_spec : ∀ (d : Fin 12) (p : Fin 24 × Fin 24),
    p ∈ thirdPairsOfDir d →
      dot4D4 (rootD4 p.1) (rootD4 ⟨d.val, lt_trans d.isLt (by decide)⟩) = 1 ∧
      (∀ μ : Fin 4, rootD4 ⟨d.val, lt_trans d.isLt (by decide)⟩ μ + rootD4 p.2 μ = rootD4 p.1 μ) := by decide
private theorem thirdPairsOfDir_dot1_iff : ∀ (d : Fin 12) (u : Fin 24),
    dot4D4 (rootD4 u) (rootD4 ⟨d.val, lt_trans d.isLt (by decide)⟩) = 1 ↔
      ∃ c : Fin 24, (u, c) ∈ thirdPairsOfDir d := by decide
private theorem thirdPairsOfDir_fst_nodup : ∀ d : Fin 12, ((thirdPairsOfDir d).map Prod.fst).Nodup := by decide
private theorem tri96_vec : ∀ (t : Fin 96) (μ : Fin 4),
    rootD4 (tri96 t).1 μ + rootD4 (tri96 t).2.2 μ = rootD4 (tri96 t).2.1 μ := by decide
private theorem tri96_lt : ∀ t : Fin 96, (tri96 t).1.val < (tri96 t).2.1.val := by decide
private theorem tri96_inj_ab : ∀ t₁ t₂ : Fin 96,
    (tri96 t₁).1 = (tri96 t₂).1 → (tri96 t₁).2.1 = (tri96 t₂).2.1 → t₁ = t₂ := by decide
private theorem rootD4_norm_sq_two : ∀ k : Fin 24, dot4D4 (rootD4 k) (rootD4 k) = 2 := by decide
private theorem rootD4_dot1_of_sum (k₁ k₂ k₃ : Fin 24)
    (h : ∀ μ : Fin 4, rootD4 k₁ μ + rootD4 k₃ μ = rootD4 k₂ μ) :
    dot4D4 (rootD4 k₂) (rootD4 k₁) = 1 := by
  have n1 := rootD4_norm_sq_two k₁; have n2 := rootD4_norm_sq_two k₂; have n3 := rootD4_norm_sq_two k₃
  have e0 := h 0; have e1 := h 1; have e2 := h 2; have e3 := h 3
  unfold dot4D4 at n1 n2 n3 ⊢
  rw [← e0, ← e1, ← e2, ← e3] at n2 ⊢
  linarith
private theorem rootD4_dot1_distinct (d u c : Fin 24)
    (hdu : dot4D4 (rootD4 u) (rootD4 d) = 1)
    (hsum : ∀ μ : Fin 4, rootD4 d μ + rootD4 c μ = rootD4 u μ) :
    (d ≠ u ∧ d ≠ negRootD4 u ∧ d ≠ c ∧ d ≠ negRootD4 c ∧ u ≠ c ∧ u ≠ negRootD4 c) := by
  have nd := rootD4_norm_sq_two d; have nu := rootD4_norm_sq_two u; have nc := rootD4_norm_sq_two c
  have e0 := hsum 0; have e1 := hsum 1; have e2 := hsum 2; have e3 := hsum 3
  have n0 := rootD4_neg_vec u 0; have n1 := rootD4_neg_vec u 1; have n2 := rootD4_neg_vec u 2; have n3 := rootD4_neg_vec u 3
  have m0 := rootD4_neg_vec c 0; have m1 := rootD4_neg_vec c 1; have m2 := rootD4_neg_vec c 2; have m3 := rootD4_neg_vec c 3
  unfold dot4D4 at nd nu nc hdu
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro he; subst he; linarith
  · intro he; rw [he, n0, n1, n2, n3] at hdu; linarith
  · intro he; subst he; rw [← e0, ← e1, ← e2, ← e3] at nu hdu; linarith
  · intro he; rw [he, m0] at e0; rw [he, m1] at e1; rw [he, m2] at e2; rw [he, m3] at e3
    rw [← e0, ← e1, ← e2, ← e3] at nu hdu; linarith
  · intro he; subst he
    have hz0 : rootD4 d 0 = 0 := by linarith
    have hz1 : rootD4 d 1 = 0 := by linarith
    have hz2 : rootD4 d 2 = 0 := by linarith
    have hz3 : rootD4 d 3 = 0 := by linarith
    rw [hz0, hz1, hz2, hz3] at nd; norm_num at nd
  · intro he; rw [he, m0] at e0; rw [he, m1] at e1; rw [he, m2] at e2; rw [he, m3] at e3
    have hsum_dc : ∀ μ : Fin 4, rootD4 d μ = -2 * rootD4 c μ := by
      intro μ; fin_cases μ
      · exact by change rootD4 d 0 = -2 * rootD4 c 0; linarith [e0]
      · exact by change rootD4 d 1 = -2 * rootD4 c 1; linarith [e1]
      · exact by change rootD4 d 2 = -2 * rootD4 c 2; linarith [e2]
      · exact by change rootD4 d 3 = -2 * rootD4 c 3; linarith [e3]
    have : 4 * (rootD4 c 0 * rootD4 c 0 + rootD4 c 1 * rootD4 c 1 + rootD4 c 2 * rootD4 c 2 + rootD4 c 3 * rootD4 c 3) = 2 := by
      rw [hsum_dc 0, hsum_dc 1, hsum_dc 2, hsum_dc 3] at nd; linarith
    linarith [nc]
private theorem rootD4_two_pairs_distinct (d u₁ c₁ u₂ c₂ : Fin 24)
    (_ : dot4D4 (rootD4 u₁) (rootD4 d) = 1)
    (_ : dot4D4 (rootD4 u₂) (rootD4 d) = 1)
    (h1 : ∀ μ : Fin 4, rootD4 d μ + rootD4 c₁ μ = rootD4 u₁ μ)
    (h2 : ∀ μ : Fin 4, rootD4 d μ + rootD4 c₂ μ = rootD4 u₂ μ)
    (hne : u₁ ≠ u₂) :
    c₁ ≠ c₂ := by
  intro he; subst he; apply hne; apply rootD4_inj; intro μ
  rw [← h1 μ, ← h2 μ]
private theorem rootD4_eq_of_sum_modL : ∀ (L : ℕ), 4 ≤ L →
    ∀ (k₁ k₂ k₃ : Fin 24),
      (∀ μ : Fin 4, (rootD4 k₁ μ - (rootD4 k₂ μ + rootD4 k₃ μ)).emod (L : ℤ) = 0) →
      (∀ μ : Fin 4, rootD4 k₁ μ = rootD4 k₂ μ + rootD4 k₃ μ) := by
  intro L hL4 k₁ k₂ k₃ hmod μ
  have h1 := rootD4_bound k₁ μ; have h2 := rootD4_bound k₂ μ; have h3 := rootD4_bound k₃ μ
  have hLz : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
  have hm := hmod μ
  change (rootD4 k₁ μ - (rootD4 k₂ μ + rootD4 k₃ μ)) % (L : ℤ) = 0 at hm
  set diff := rootD4 k₁ μ - (rootD4 k₂ μ + rootD4 k₃ μ)
  by_contra hne
  have hne' : diff ≠ 0 := fun hz => hne (by linarith)
  rcases lt_or_gt_of_ne hne' with hneg | hpos
  · have heq : diff = (diff + (L : ℤ)) + (L : ℤ) * (-1) := by ring
    rw [heq, Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)] at hm
    linarith
  · rw [Int.emod_eq_of_lt (by linarith) (by linarith)] at hm; linarith

private theorem rootD4_sum_ne_zero_modL : ∀ (L : ℕ), 4 ≤ L →
    ∀ (k₁ k₂ : Fin 24), k₁ ≠ negRootD4 k₂ →
      ∃ μ : Fin 4, (rootD4 k₁ μ + rootD4 k₂ μ).emod (L : ℤ) ≠ 0 := by
  intro L hL4 k₁ k₂ hne
  have hvec : ∃ μ : Fin 4, rootD4 k₁ μ + rootD4 k₂ μ ≠ 0 := by
    by_contra hall; push_neg at hall
    apply hne; apply rootD4_inj; intro μ
    rw [rootD4_neg_vec]; linarith [hall μ]
  obtain ⟨μ, hμ⟩ := hvec
  refine ⟨μ, ?_⟩
  have h1 := rootD4_bound k₁ μ; have h2 := rootD4_bound k₂ μ
  have hLz : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
  intro hm
  change (rootD4 k₁ μ + rootD4 k₂ μ) % (L : ℤ) = 0 at hm
  rcases lt_or_gt_of_ne hμ with hneg | hpos
  · have heq : rootD4 k₁ μ + rootD4 k₂ μ = (rootD4 k₁ μ + rootD4 k₂ μ + (L : ℤ)) + (L : ℤ) * (-1) := by ring
    rw [heq, Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)] at hm
    linarith
  · rw [Int.emod_eq_of_lt (by linarith) (by linarith)] at hm; linarith

private theorem stepCoordD4_int (L : ℕ) [NeZero L] (i : Fin L) (δ : ℤ) :
    ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) :=
  Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt (Int.natCast_pos.mpr (NeZero.pos L))))

private theorem stepCoordD4_add (L : ℕ) [NeZero L] (i : Fin L) (δ₁ δ₂ : ℤ) :
    stepCoordD4 L (stepCoordD4 L i δ₁) δ₂ = stepCoordD4 L i (δ₁ + δ₂) := by
  ext
  have h1 := stepCoordD4_int L (stepCoordD4 L i δ₁) δ₂
  have h2 := stepCoordD4_int L i δ₁
  have h3 := stepCoordD4_int L i (δ₁ + δ₂)
  apply Int.ofNat.inj
  change ((stepCoordD4 L (stepCoordD4 L i δ₁) δ₂).val : ℤ) = ((stepCoordD4 L i (δ₁ + δ₂)).val : ℤ)
  rw [h1, h2, h3, Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc]

private theorem shiftSiteD4_add (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k₁ k₂ k₃ : Fin 24)
    (h : ∀ μ : Fin 4, rootD4 k₁ μ + rootD4 k₂ μ = rootD4 k₃ μ) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₁) k₂ = shiftSiteD4 L hEven x k₃ := by
  apply Subtype.ext; dsimp [shiftSiteD4]
  rw [stepCoordD4_add, stepCoordD4_add, stepCoordD4_add, stepCoordD4_add, h 0, h 1, h 2, h 3]

private theorem stepCoordD4_eq_iff_zero (L : ℕ) [NeZero L] (hL4 : 4 ≤ L)
    (i : Fin L) (δ : ℤ) (hlo : -2 ≤ δ) (hhi : δ ≤ 2) :
    stepCoordD4 L i δ = i ↔ δ = 0 := by
  constructor
  · intro heq
    have hval : ((i.val : ℤ) + δ) % (L : ℤ) = (i.val : ℤ) := by
      have := congrArg (fun j : Fin L => (j.val : ℤ)) heq
      rwa [stepCoordD4_int] at this
    have hi_nn : (0 : ℤ) ≤ (i.val : ℤ) := Int.natCast_nonneg _
    have hi_lt : (i.val : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr i.isLt
    have hLz : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
    by_contra hne
    rcases lt_or_gt_of_ne hne with hneg | hpos
    · by_cases hw : (i.val : ℤ) + δ < 0
      · have heq' : (i.val : ℤ) + δ = ((i.val : ℤ) + δ + (L : ℤ)) + (L : ℤ) * (-1) := by ring
        rw [heq', Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)] at hval
        linarith
      · rw [Int.emod_eq_of_lt (by linarith) (by linarith)] at hval; linarith
    · by_cases hw : (L : ℤ) ≤ (i.val : ℤ) + δ
      · have heq' : (i.val : ℤ) + δ = ((i.val : ℤ) + δ - (L : ℤ)) + (L : ℤ) * 1 := by ring
        rw [heq', Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)] at hval
        linarith
      · rw [Int.emod_eq_of_lt (by linarith) (by linarith)] at hval; linarith
  · rintro rfl; ext
    have hcast := stepCoordD4_int L i 0
    rw [add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr i.isLt)] at hcast
    exact_mod_cast hcast

private theorem shiftSiteD4_ne_self (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k : Fin 24) : shiftSiteD4 L hEven x k ≠ x := by
  intro heq
  obtain ⟨μ, hne⟩ := rootD4_ne_zero k
  have hb := rootD4_bound k μ
  have hsub : ∀ i : Fin L, stepCoordD4 L i (rootD4 k μ) = i → False := fun i hi =>
    hne ((stepCoordD4_eq_iff_zero L hL4 i (rootD4 k μ) (by linarith) (by linarith)).mp hi)
  have hprod := congrArg Subtype.val heq
  fin_cases μ
  · exact hsub x.1.1 (congrArg Prod.fst hprod)
  · exact hsub x.1.2.1 (congrArg (fun p => p.2.1) hprod)
  · exact hsub x.1.2.2.1 (congrArg (fun p => p.2.2.1) hprod)
  · exact hsub x.1.2.2.2 (congrArg (fun p => p.2.2.2) hprod)

private theorem shiftSiteD4_inj_k (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k₁ k₂ : Fin 24) :
    shiftSiteD4 L hEven x k₁ = shiftSiteD4 L hEven x k₂ → k₁ = k₂ := by
  intro heq; apply rootD4_inj; intro μ
  have hb1 := rootD4_bound k₁ μ; have hb2 := rootD4_bound k₂ μ
  have hcoord : ∀ (i : Fin L), stepCoordD4 L i (rootD4 k₁ μ) = stepCoordD4 L i (rootD4 k₂ μ) →
      rootD4 k₁ μ = rootD4 k₂ μ := by
    intro i hi
    have hback := congrArg (fun j => stepCoordD4 L j (-rootD4 k₂ μ)) hi
    rw [stepCoordD4_add, stepCoordD4_add, show rootD4 k₂ μ + -rootD4 k₂ μ = 0 by ring,
        (stepCoordD4_eq_iff_zero L hL4 i 0 (by norm_num) (by norm_num)).mpr rfl] at hback
    linarith [(stepCoordD4_eq_iff_zero L hL4 i (rootD4 k₁ μ + -rootD4 k₂ μ) (by linarith) (by linarith)).mp hback]
  have hprod := congrArg Subtype.val heq
  fin_cases μ
  · exact hcoord x.1.1 (congrArg Prod.fst hprod)
  · exact hcoord x.1.2.1 (congrArg (fun p => p.2.1) hprod)
  · exact hcoord x.1.2.2.1 (congrArg (fun p => p.2.2.1) hprod)
  · exact hcoord x.1.2.2.2 (congrArg (fun p => p.2.2.2) hprod)

private theorem shiftSiteD4_two_eq_self_ne (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k₁ k₂ : Fin 24) (hne : k₁ ≠ negRootD4 k₂) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₁) k₂ ≠ x := by
  intro heq
  obtain ⟨μ, hμ⟩ := rootD4_sum_ne_zero_modL L hL4 k₁ k₂ hne
  apply hμ
  have hcoord : ∀ i : Fin L,
      stepCoordD4 L (stepCoordD4 L i (rootD4 k₁ μ)) (rootD4 k₂ μ) = i →
      (rootD4 k₁ μ + rootD4 k₂ μ).emod (L : ℤ) = 0 := by
    intro i hi; rw [stepCoordD4_add] at hi
    have hv := congrArg (fun j : Fin L => (j.val : ℤ)) hi
    rw [stepCoordD4_int] at hv
    have hsub := congrArg (fun z : ℤ => (z - (i.val : ℤ)) % (L : ℤ)) hv
    simp only [sub_self, Int.zero_emod] at hsub
    rw [Int.sub_emod, Int.emod_emod, ← Int.sub_emod,
        show (i.val : ℤ) + (rootD4 k₁ μ + rootD4 k₂ μ) - (i.val : ℤ) = rootD4 k₁ μ + rootD4 k₂ μ by ring] at hsub
    exact hsub
  have hprod := congrArg Subtype.val heq
  fin_cases μ
  · exact hcoord x.1.1 (congrArg Prod.fst hprod)
  · exact hcoord x.1.2.1 (congrArg (fun p => p.2.1) hprod)
  · exact hcoord x.1.2.2.1 (congrArg (fun p => p.2.2.1) hprod)
  · exact hcoord x.1.2.2.2 (congrArg (fun p => p.2.2.2) hprod)

private theorem shiftSiteD4_two_eq_one_imp (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k₁ k₂ k₃ : Fin 24)
    (heq : shiftSiteD4 L hEven x k₁ = shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₂) k₃) :
    ∀ μ : Fin 4, rootD4 k₁ μ = rootD4 k₂ μ + rootD4 k₃ μ := by
  apply rootD4_eq_of_sum_modL L hL4 k₁ k₂ k₃; intro μ
  have hcoord : ∀ i : Fin L, stepCoordD4 L i (rootD4 k₁ μ) =
      stepCoordD4 L (stepCoordD4 L i (rootD4 k₂ μ)) (rootD4 k₃ μ) →
      (rootD4 k₁ μ - (rootD4 k₂ μ + rootD4 k₃ μ)).emod (L : ℤ) = 0 := by
    intro i hi; rw [stepCoordD4_add] at hi
    have hback := congrArg (fun j => stepCoordD4 L j (-(rootD4 k₂ μ + rootD4 k₃ μ))) hi
    rw [stepCoordD4_add, stepCoordD4_add,
        show (rootD4 k₂ μ + rootD4 k₃ μ) + -(rootD4 k₂ μ + rootD4 k₃ μ) = 0 by ring,
        (stepCoordD4_eq_iff_zero L hL4 i 0 (by norm_num) (by norm_num)).mpr rfl] at hback
    have hv := congrArg (fun j : Fin L => (j.val : ℤ)) hback
    rw [stepCoordD4_int] at hv
    have hsub := congrArg (fun z : ℤ => (z - (i.val : ℤ)) % (L : ℤ)) hv
    simp only [sub_self, Int.zero_emod] at hsub
    rw [Int.sub_emod, Int.emod_emod, ← Int.sub_emod,
        show (i.val : ℤ) + (rootD4 k₁ μ + -(rootD4 k₂ μ + rootD4 k₃ μ)) - (i.val : ℤ) =
          rootD4 k₁ μ - (rootD4 k₂ μ + rootD4 k₃ μ) by ring] at hsub
    exact hsub
  have hprod := congrArg Subtype.val heq
  fin_cases μ
  · exact hcoord x.1.1 (congrArg Prod.fst hprod)
  · exact hcoord x.1.2.1 (congrArg (fun p => p.2.1) hprod)
  · exact hcoord x.1.2.2.1 (congrArg (fun p => p.2.2.1) hprod)
  · exact hcoord x.1.2.2.2 (congrArg (fun p => p.2.2.2) hprod)

private theorem edgeOfRootD4_rev (L : ℕ) [NeZero L] (hEven : Even L)
    (u : SiteD4 L) (k : Fin 24) :
    edgeOfRootD4 L hEven (shiftSiteD4 L hEven u k) (negRootD4 k) = edgeOfRootD4 L hEven u k := by
  unfold edgeOfRootD4
  by_cases hk : k.val < 12
  · have ⟨hge, hsub⟩ := negRootD4_fwd_ge k hk
    rw [dif_pos hk, dif_neg hge]
    exact Prod.ext (shiftSiteD4_neg_cancel L hEven u k) (Fin.ext hsub)
  · have ⟨hlt, hval⟩ := negRootD4_rev_lt k hk
    rw [dif_neg hk, dif_pos hlt]
    exact Prod.ext rfl (Fin.ext hval)

private theorem edgeEndptsD4_of_root (L : ℕ) [NeZero L] (hEven : Even L)
    (u : SiteD4 L) (k : Fin 24) :
    edgeEndptsD4 L hEven (edgeOfRootD4 L hEven u k) = {u, shiftSiteD4 L hEven u k} := by
  unfold edgeEndptsD4 edgeOfRootD4
  by_cases hk : k.val < 12
  · rw [dif_pos hk]
  · rw [dif_neg hk]; dsimp
    have hneg : (⟨k.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt hk)
        (lt_trans k.isLt (by decide : 24 < 12 + 24))⟩ : Fin 24) = negRootD4 k :=
      Fin.ext (negRootD4_rev_lt k hk).2.symm
    rw [hneg, shiftSiteD4_neg_cancel, Finset.pair_comm]

private theorem edgeOfRootD4_eq_iff (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (u₁ u₂ : SiteD4 L) (k₁ k₂ : Fin 24) :
    edgeOfRootD4 L hEven u₁ k₁ = edgeOfRootD4 L hEven u₂ k₂ ↔
      (u₁ = u₂ ∧ k₁ = k₂) ∨ (u₂ = shiftSiteD4 L hEven u₁ k₁ ∧ k₂ = negRootD4 k₁) := by
  constructor
  · intro heq
    have hset : ({u₁, shiftSiteD4 L hEven u₁ k₁} : Finset (SiteD4 L)) =
        {u₂, shiftSiteD4 L hEven u₂ k₂} := by
      rw [← edgeEndptsD4_of_root, ← edgeEndptsD4_of_root, heq]
    have hmem1 : u₁ ∈ ({u₂, shiftSiteD4 L hEven u₂ k₂} : Finset (SiteD4 L)) :=
      hset ▸ Finset.mem_insert_self u₁ _
    have hmem2 : shiftSiteD4 L hEven u₁ k₁ ∈ ({u₂, shiftSiteD4 L hEven u₂ k₂} : Finset (SiteD4 L)) :=
      hset ▸ Finset.mem_insert_of_mem (Finset.mem_singleton_self _)
    simp only [Finset.mem_insert, Finset.mem_singleton] at hmem1 hmem2
    rcases hmem1 with h1 | h1 <;> rcases hmem2 with h2 | h2
    · exact False.elim (shiftSiteD4_ne_self L hEven hL4 u₁ k₁ (h2.trans h1.symm))
    · left; refine ⟨h1, shiftSiteD4_inj_k L hEven hL4 u₁ k₁ k₂ (h2.trans (by rw [h1]))⟩
    · right
      have hk2 : k₂ = negRootD4 k₁ :=
        shiftSiteD4_inj_k L hEven hL4 u₂ k₂ (negRootD4 k₁) (by
          rw [h1.symm, h2.symm, shiftSiteD4_neg_cancel])
      exact ⟨h2.symm, hk2⟩
    · exact False.elim (shiftSiteD4_ne_self L hEven hL4 u₁ k₁ (h2.trans h1.symm))
  · rintro (⟨rfl, rfl⟩ | ⟨rfl, rfl⟩)
    · rfl
    · exact (edgeOfRootD4_rev L hEven u₁ k₁).symm

private theorem torusTimeDist_self (L a : ℕ) : torusTimeDist L a a = 0 := by
  unfold torusTimeDist; rw [Nat.add_sub_cancel_left, Nat.mod_self, min_self]

private theorem torusTimeDist_sym (L a b : ℕ) :
    torusTimeDist L a b = torusTimeDist L b a := min_comm _ _

private theorem torusTimeDist_shift_le_one (L : ℕ) [NeZero L] (hEven : Even L)
    (u : SiteD4 L) (k : Fin 24) :
    torusTimeDist L (shiftSiteD4 L hEven u k).1.1.val u.1.1.val ≤ 1 := by
  have hb := rootD4_bound k 0
  have hstep := stepCoordD4_int L u.1.1 (rootD4 k 0)
  have hroot : rootD4 k 0 = -1 ∨ rootD4 k 0 = 0 ∨ rootD4 k 0 = 1 := by
    by_cases hm : rootD4 k 0 = -1
    · exact Or.inl hm
    · by_cases hz : rootD4 k 0 = 0
      · exact Or.inr (Or.inl hz)
      · exact Or.inr (Or.inr (le_antisymm hb.2 (Int.add_one_le_iff.mpr
          (lt_of_le_of_ne (Int.add_one_le_iff.mpr (lt_of_le_of_ne hb.1 (Ne.symm hm))) (Ne.symm hz)))))
  unfold torusTimeDist
  rcases hroot with hr | hr | hr
  · by_cases hz : u.1.1.val = 0
    · have hv : (shiftSiteD4 L hEven u k).1.1.val = L - 1 := by
        have hL1 : (1 : ℤ) ≤ (L : ℤ) := by exact_mod_cast NeZero.pos L
        have hcast : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (L : ℤ) - 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hz, hr]; simp only [Int.natCast_zero, zero_add]
          have heq : (-1 : ℤ) = ((L : ℤ) - 1) + (L : ℤ) * (-1) := by ring
          rw [heq, Int.add_mul_emod_self_left,
              Int.emod_eq_of_lt (by linarith) (by linarith)]
        apply Int.ofNat.inj
        change ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = ((L - 1 : ℕ) : ℤ)
        rw [hcast, Int.ofNat_sub (NeZero.pos L)]; rfl
      refine le_trans (min_le_right _ _) ?_
      rw [hz, hv, zero_add, Nat.sub_sub_self (NeZero.pos L)]
      exact Nat.mod_le 1 L
    · have hpos : 1 ≤ u.1.1.val := Nat.pos_of_ne_zero hz
      have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val - 1 := by
        have hlo : (0 : ℤ) ≤ (u.1.1.val : ℤ) - 1 := by
          have : (1 : ℤ) ≤ (u.1.1.val : ℤ) := Int.ofNat_le.mpr hpos
          linarith
        have hhi : (u.1.1.val : ℤ) - 1 < (L : ℤ) := by
          have : (u.1.1.val : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr u.1.1.isLt
          linarith
        have hcast : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) - 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, show (u.1.1.val : ℤ) + -1 = (u.1.1.val : ℤ) - 1 by ring,
              Int.emod_eq_of_lt hlo hhi]
        apply Int.ofNat.inj
        change ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = ((u.1.1.val - 1 : ℕ) : ℤ)
        rw [hcast, Int.ofNat_sub hpos]; rfl
      refine le_trans (min_le_right _ _) ?_
      rw [hv, show u.1.1.val + L - (u.1.1.val - 1) = 1 + L by
        calc u.1.1.val + L - (u.1.1.val - 1) = (u.1.1.val - (u.1.1.val - 1)) + L := by
              rw [Nat.sub_add_comm (Nat.sub_le u.1.1.val 1)]
          _ = 1 + L := by rw [Nat.sub_sub_self hpos], Nat.add_mod_right]
      exact Nat.mod_le 1 L
  · have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val := by
      have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) := by
        change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
        rw [hstep, hr, add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr u.1.1.isLt)]
      exact_mod_cast this
    rw [hv, Nat.add_sub_cancel_left, Nat.mod_self]; simp
  · by_cases hlast : u.1.1.val + 1 = L
    · have hv : (shiftSiteD4 L hEven u k).1.1.val = 0 := by
        have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = 0 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, show (u.1.1.val : ℤ) + 1 = (L : ℤ) by exact_mod_cast hlast, Int.emod_self]
        exact_mod_cast this
      refine le_trans (min_le_left _ _) ?_
      rw [hv, zero_add, show L - u.1.1.val = 1 by
        calc L - u.1.1.val = (u.1.1.val + 1) - u.1.1.val := by rw [hlast]
          _ = 1 := Nat.add_sub_cancel_left _ _]
      exact Nat.mod_le 1 L
    · have hlt : u.1.1.val + 1 < L := lt_of_le_of_ne (Nat.succ_le_of_lt u.1.1.isLt) hlast
      have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val + 1 := by
        have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) + 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, Int.emod_eq_of_lt (by linarith) (by exact_mod_cast hlt)]
        exact_mod_cast this
      refine le_trans (min_le_left _ _) ?_
      rw [hv, show u.1.1.val + 1 + L - u.1.1.val = 1 + L by
        calc u.1.1.val + 1 + L - u.1.1.val = u.1.1.val + (1 + L) - u.1.1.val := by rw [Nat.add_assoc]
          _ = 1 + L := Nat.add_sub_cancel_left _ _, Nat.add_mod_right]
      exact Nat.mod_le 1 L

private theorem torusTimeDist_tri (L : ℕ) [NeZero L] (a b c : ℕ) (ha : a < L) (hb : b < L) (hc : c < L) :
    torusTimeDist L a c ≤ torusTimeDist L a b + torusTimeDist L b c := by
  have hmod : ∀ x y z : ℕ, x < L → y < L → z < L →
      (x + L - z) % L ≤ (x + L - y) % L + (y + L - z) % L := by
    intro x y z hx hy hz
    have hsum : ((x + L - y) % L + (y + L - z) % L) % L = (x + L - z) % L := by
      rw [← Nat.add_mod]
      have heq : (x + L - y) + (y + L - z) = (x + L - z) + L := by
        zify [show y ≤ x + L by linarith, show z ≤ y + L by linarith, show z ≤ x + L by linarith]; ring
      rw [heq, Nat.add_mod_right]
    rw [← hsum]; exact Nat.mod_le _ L
  have hneg : ∀ x y : ℕ, x < L → y < L →
      (y + L - x) % L = if (x + L - y) % L = 0 then 0 else L - (x + L - y) % L := by
    intro x y hx hy
    have hsum : ((x + L - y) % L + (y + L - x) % L) % L = 0 := by
      rw [← Nat.add_mod]
      have heq : (x + L - y) + (y + L - x) = L + L := by
        zify [show y ≤ x + L by linarith, show x ≤ y + L by linarith]; ring
      rw [heq, Nat.add_mod_right, Nat.mod_self]
    have h1 := Nat.mod_lt (x + L - y) (NeZero.pos L)
    have h2 := Nat.mod_lt (y + L - x) (NeZero.pos L)
    by_cases hz : (x + L - y) % L = 0
    · rw [if_pos hz]; rw [hz, zero_add, Nat.mod_eq_of_lt h2] at hsum; exact hsum
    · rw [if_neg hz]
      have hp1 : 0 < (x + L - y) % L := Nat.pos_of_ne_zero hz
      have hp2 : 0 < (y + L - x) % L := by
        by_contra h0; have hz2 : (y + L - x) % L = 0 := Nat.eq_zero_of_not_pos h0
        rw [hz2, add_zero, Nat.mod_eq_of_lt h1] at hsum; exact hz hsum
      by_cases heqL : (x + L - y) % L + (y + L - x) % L = L
      · exact Nat.eq_sub_of_add_eq' heqL
      · exfalso
        by_cases hlt : (x + L - y) % L + (y + L - x) % L < L
        · rw [Nat.mod_eq_of_lt hlt] at hsum; linarith
        · have hgt : L < (x + L - y) % L + (y + L - x) % L :=
            lt_of_le_of_ne (Nat.le_of_not_lt hlt) (Ne.symm heqL)
          have heq' : (x + L - y) % L + (y + L - x) % L =
              ((x + L - y) % L + (y + L - x) % L - L) + L := (Nat.sub_add_cancel (le_of_lt hgt)).symm
          rw [heq', Nat.add_mod_right, Nat.mod_eq_of_lt (by linarith)] at hsum; linarith
  have h1 := hmod a b c ha hb hc
  have h2 := hmod c b a hc hb ha
  have hdiff_mod : ∀ u v w : ℕ, u < L → v < L → w < L →
      (((u + L - w) % L : ℕ) : ℤ) = ((((u + L - v) % L : ℕ) : ℤ) - (((w + L - v) % L : ℕ) : ℤ)) % (L : ℤ) := by
    intro u v w hu hv hw
    have hsum : (((u + L - v) % L + (v + L - w) % L) % L) = (u + L - w) % L := by
      rw [← Nat.add_mod]
      have heq : (u + L - v) + (v + L - w) = (u + L - w) + L := by
        zify [show v ≤ u + L by linarith, show w ≤ v + L by linarith, show w ≤ u + L by linarith]; ring
      rw [heq, Nat.add_mod_right]
    have hs1 : ((((u + L - v) % L : ℕ) : ℤ) + (((v + L - w) % L : ℕ) : ℤ)) % (L : ℤ) =
        (((u + L - w) % L : ℕ) : ℤ) := by
      have := congrArg (fun n : ℕ => (n : ℤ)) hsum
      simpa only [Int.natCast_emod, Int.natCast_add] using this
    have hwv_lt := Nat.mod_lt (w + L - v) (NeZero.pos L)
    have hrel : ((((u + L - v) % L : ℕ) : ℤ) - (((w + L - v) % L : ℕ) : ℤ)) % (L : ℤ) =
        ((((u + L - v) % L : ℕ) : ℤ) + (((v + L - w) % L : ℕ) : ℤ)) % (L : ℤ) := by
      rw [hneg w v hw hv]; split_ifs with hz
      · simp [hz]
      · rw [Int.ofNat_sub (le_of_lt hwv_lt)]
        have : (((u + L - v) % L : ℕ) : ℤ) + ((L : ℤ) - (((w + L - v) % L : ℕ) : ℤ)) =
            ((((u + L - v) % L : ℕ) : ℤ) - (((w + L - v) % L : ℕ) : ℤ)) + (L : ℤ) * 1 := by ring
        rw [this, Int.add_mul_emod_self_left]
    exact (hrel.trans hs1).symm
  unfold torusTimeDist
  by_cases hab : (a + L - b) % L ≤ (b + L - a) % L <;>
  by_cases hbc : (b + L - c) % L ≤ (c + L - b) % L
  · rw [min_eq_left hab, min_eq_left hbc]; exact le_trans (min_le_left _ _) h1
  · rw [min_eq_left hab, min_eq_right (le_of_not_ge hbc)]
    have hdm := hdiff_mod a b c ha hb hc
    have hcl := Nat.mod_lt (a + L - c) (NeZero.pos L)
    have hal := Nat.mod_lt (a + L - b) (NeZero.pos L)
    have hcl' := Nat.mod_lt (c + L - b) (NeZero.pos L)
    by_cases hge : (c + L - b) % L ≤ (a + L - b) % L
    · have hge_z : (((c + L - b) % L : ℕ) : ℤ) ≤ (((a + L - b) % L : ℕ) : ℤ) := Int.ofNat_le.mpr hge
      have hal_z : (((a + L - b) % L : ℕ) : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr hal
      have hcb_nn : (0 : ℤ) ≤ (((c + L - b) % L : ℕ) : ℤ) := Int.natCast_nonneg _
      have hsub_eq : (((a + L - b) % L : ℕ) : ℤ) - (((c + L - b) % L : ℕ) : ℤ) =
          (((a + L - c) % L : ℕ) : ℤ) := by
        rw [hdm, Int.emod_eq_of_lt (by linarith) (by linarith)]
      have hle_z : (((a + L - c) % L : ℕ) : ℤ) ≤ (((a + L - b) % L : ℕ) : ℤ) + (((c + L - b) % L : ℕ) : ℤ) := by
        linarith
      exact le_trans (min_le_left _ _) (Int.ofNat_le.mp (by rw [Int.natCast_add]; exact hle_z))
    · have hlt_z : (((a + L - b) % L : ℕ) : ℤ) < (((c + L - b) % L : ℕ) : ℤ) := Int.ofNat_lt.mpr (lt_of_not_ge hge)
      have hcl'_z : (((c + L - b) % L : ℕ) : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr hcl'
      have hab_nn : (0 : ℤ) ≤ (((a + L - b) % L : ℕ) : ℤ) := Int.natCast_nonneg _
      have heq1 : (((a + L - b) % L : ℕ) : ℤ) - (((c + L - b) % L : ℕ) : ℤ) =
          ((L : ℤ) + (((a + L - b) % L : ℕ) : ℤ) - (((c + L - b) % L : ℕ) : ℤ)) + (L : ℤ) * (-1) := by ring
      have hsub_eq : (((a + L - c) % L : ℕ) : ℤ) =
          (L : ℤ) + (((a + L - b) % L : ℕ) : ℤ) - (((c + L - b) % L : ℕ) : ℤ) := by
        rw [hdm, heq1, Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)]
      have hnz : (a + L - c) % L ≠ 0 := by
        intro hz; have hz' : (((a + L - c) % L : ℕ) : ℤ) = 0 := by simp [hz]
        rw [hz'] at hsub_eq; linarith
      refine le_trans (min_le_right _ _) ?_
      rw [hneg a c ha hc, if_neg hnz]
      have : ((L - (a + L - c) % L : ℕ) : ℤ) = (((c + L - b) % L : ℕ) : ℤ) - (((a + L - b) % L : ℕ) : ℤ) := by
        rw [Int.ofNat_sub (le_of_lt hcl)]; linarith
      exact Int.ofNat_le.mp (by rw [Int.natCast_add]; linarith)
  · rw [min_eq_right (le_of_not_ge hab), min_eq_left hbc]
    have hdm := hdiff_mod c b a hc hb ha
    have hcl := Nat.mod_lt (c + L - a) (NeZero.pos L)
    have hal := Nat.mod_lt (b + L - a) (NeZero.pos L)
    have hcl' := Nat.mod_lt (b + L - c) (NeZero.pos L)
    have hdm' : (((c + L - a) % L : ℕ) : ℤ) = ((((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ)) % (L : ℤ) := by
      have hpair : ∀ x y : ℕ, x < L → y < L →
          ((((x + L - y) % L : ℕ) : ℤ) + (((y + L - x) % L : ℕ) : ℤ)) % (L : ℤ) = 0 := by
        intro x y hx hy
        rw [hneg x y hx hy]; split_ifs with hz
        · simp [hz]
        · rw [Int.ofNat_sub (le_of_lt (Nat.mod_lt _ (NeZero.pos L))),
              show (((x + L - y) % L : ℕ) : ℤ) + ((L : ℤ) - (((x + L - y) % L : ℕ) : ℤ)) = (L : ℤ) by ring,
              Int.emod_self]
      rw [hdm, Int.emod_eq_emod_iff_emod_sub_eq_zero]
      have : (((c + L - b) % L : ℕ) : ℤ) - (((a + L - b) % L : ℕ) : ℤ) - ((((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ)) =
          ((((c + L - b) % L : ℕ) : ℤ) + (((b + L - c) % L : ℕ) : ℤ)) - ((((a + L - b) % L : ℕ) : ℤ) + (((b + L - a) % L : ℕ) : ℤ)) := by ring
      rw [this, Int.sub_emod, hpair c b hc hb, hpair a b ha hb, sub_self, Int.zero_emod]
    by_cases hge : (b + L - c) % L ≤ (b + L - a) % L
    · have hge_z : (((b + L - c) % L : ℕ) : ℤ) ≤ (((b + L - a) % L : ℕ) : ℤ) := Int.ofNat_le.mpr hge
      have hal_z : (((b + L - a) % L : ℕ) : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr hal
      have hbc_nn : (0 : ℤ) ≤ (((b + L - c) % L : ℕ) : ℤ) := Int.natCast_nonneg _
      have hsub_eq : (((c + L - a) % L : ℕ) : ℤ) =
          (((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ) := by
        rw [hdm', Int.emod_eq_of_lt (by linarith) (by linarith)]
      have hle_z : (((c + L - a) % L : ℕ) : ℤ) ≤ (((b + L - a) % L : ℕ) : ℤ) + (((b + L - c) % L : ℕ) : ℤ) := by
        linarith
      exact le_trans (min_le_right _ _) (Int.ofNat_le.mp (by rw [Int.natCast_add]; exact hle_z))
    · have hlt_z : (((b + L - a) % L : ℕ) : ℤ) < (((b + L - c) % L : ℕ) : ℤ) := Int.ofNat_lt.mpr (lt_of_not_ge hge)
      have hcl'_z : (((b + L - c) % L : ℕ) : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr hcl'
      have hba_nn : (0 : ℤ) ≤ (((b + L - a) % L : ℕ) : ℤ) := Int.natCast_nonneg _
      have heq1 : (((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ) =
          ((L : ℤ) + (((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ)) + (L : ℤ) * (-1) := by ring
      have hsub_eq : (((c + L - a) % L : ℕ) : ℤ) =
          (L : ℤ) + (((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ) := by
        rw [hdm', heq1, Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)]
      have hnz : (c + L - a) % L ≠ 0 := by
        intro hz; have hz' : (((c + L - a) % L : ℕ) : ℤ) = 0 := by simp [hz]
        rw [hz'] at hsub_eq; linarith
      refine le_trans (min_le_left _ _) ?_
      rw [hneg c a hc ha, if_neg hnz]
      have : ((L - (c + L - a) % L : ℕ) : ℤ) = (((b + L - c) % L : ℕ) : ℤ) - (((b + L - a) % L : ℕ) : ℤ) := by
        rw [Int.ofNat_sub (le_of_lt hcl)]; linarith
      exact Int.ofNat_le.mp (by rw [Int.natCast_add]; linarith)
  · rw [min_eq_right (le_of_not_ge hab), min_eq_right (le_of_not_ge hbc)]
    exact le_trans (min_le_right _ _) (by linarith)

private theorem nbrLinks16D4_time_dist_step (L : ℕ) [NeZero L] (hEven : Even L)
    (e e' : SiteD4 L × Fin 12) (he : e' ∈ nbrLinks16D4 L hEven e) (t₀ : ℕ) (ht₀ : t₀ < L) :
    torusTimeDist L e'.1.1.1.val t₀ ≤ torusTimeDist L e.1.1.1.val t₀ + 1 := by
  unfold nbrLinks16D4 at he
  rw [List.mem_flatMap] at he
  obtain ⟨p, hp, hmem⟩ := he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
  rcases hmem with rfl | rfl
  · have hstep : torusTimeDist L (edgeOfRootD4 L hEven e.1 p.1).1.1.1.val e.1.1.1.val ≤ 1 := by
      unfold edgeOfRootD4; by_cases h : p.1.val < 12
      · rw [dif_pos h, torusTimeDist_self]; exact Nat.zero_le 1
      · rw [dif_neg h]; exact torusTimeDist_shift_le_one L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri L _ e.1.1.1.val t₀ (edgeOfRootD4 L hEven e.1 p.1).1.1.1.isLt e.1.1.1.isLt ht₀) (by linarith)
  · have hstep : torusTimeDist L
        (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.val
        e.1.1.1.val ≤ 1 := by
      unfold edgeOfRootD4; by_cases h : p.2.val < 12
      · rw [dif_pos h]; exact torusTimeDist_shift_le_one L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩
      · rw [dif_neg h]; dsimp
        rw [shiftSiteD4_add L hEven e.1 _ p.2 p.1 (thirdPairsOfDir_spec e.2 p hp).2]
        exact torusTimeDist_shift_le_one L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri L _ e.1.1.1.val t₀ (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.isLt e.1.1.1.isLt ht₀) (by linarith)

/-! ## 3. Theorem 1: Exact `D₄` Single-Link Incidence (`8` Triangles, `16` Neighbors, `≤ 3` Raw Hits) -/

/-- 1. Exact `D₄` single-link triangle incidence (`8` third-root pairs, `16` distinct neighboring
       links, symmetry, every triangle pair lands in `nbrLinks16D4`, and at most `3` raw `(x, t)`
       triples = `≤ 1` geometric triangle contain both `e` and any distinct `e'`). -/
theorem d4_single_link_8_tris_and_16_nbrs_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (e : SiteD4 L × Fin 12) :
    (thirdPairsOfDir e.2).length = 8 ∧
    (nbrLinks16D4 L hEven e).length = 16 ∧
    (nbrLinks16D4 L hEven e).Nodup ∧
    e ∉ nbrLinks16D4 L hEven e ∧
    (∀ e' : SiteD4 L × Fin 12,
      e' ∈ nbrLinks16D4 L hEven e → e ∈ nbrLinks16D4 L hEven e') ∧
    (∀ (x : SiteD4 L) (t : Fin 96) (e' : SiteD4 L × Fin 12),
      edgeInTriD4 L hEven e x t = true →
      edgeInTriD4 L hEven e' x t = true →
      e' ≠ e →
      e' ∈ nbrLinks16D4 L hEven e) ∧
    (∀ e' : SiteD4 L × Fin 12,
      e' ≠ e →
      ((Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
        edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true)).card ≤ 3) := by
  set d : Fin 24 := ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩
  set y : SiteD4 L := shiftSiteD4 L hEven e.1 d
  have hlen8 : (thirdPairsOfDir e.2).length = 8 := thirdPairsOfDir_len e.2
  have hlen16 : (nbrLinks16D4 L hEven e).length = 16 := by
    unfold nbrLinks16D4; rw [List.length_flatMap]; simp [hlen8]
  have he_edge : edgeOfRootD4 L hEven e.1 d = e := by
    unfold edgeOfRootD4; rw [dif_pos e.2.isLt]
  -- Pairwise distinctness of the 16 neighbor links
  have hnodup : (nbrLinks16D4 L hEven e).Nodup := by
    unfold nbrLinks16D4; rw [List.nodup_flatMap]
    refine ⟨?_, ?_⟩
    · intro p hp
      have hsp := thirdPairsOfDir_spec e.2 p hp
      have hnd := rootD4_dot1_distinct d p.1 p.2 hsp.1 hsp.2
      simp only [List.nodup_cons, List.mem_cons, List.not_mem_nil, or_false, not_false_eq_true,
        List.nodup_nil, and_true]
      intro heq
      rcases (edgeOfRootD4_eq_iff L hEven hL4 e.1 y p.1 p.2).mp heq with ⟨hy, _⟩ | ⟨hsh, _⟩
      · exact shiftSiteD4_ne_self L hEven hL4 e.1 d hy.symm
      · exact hnd.1 (shiftSiteD4_inj_k L hEven hL4 e.1 d p.1 hsh)
    · have hp_pw : (thirdPairsOfDir e.2).Pairwise (fun p₁ p₂ => p₁.1 ≠ p₂.1) :=
        List.pairwise_map.mp (thirdPairsOfDir_fst_nodup e.2)
      refine hp_pw.imp_of_mem ?_
      intro p₁ p₂ hp₁ hp₂ hne_u z hz₁ hz₂
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hz₁ hz₂
      have hs1 := thirdPairsOfDir_spec e.2 p₁ hp₁
      have hs2 := thirdPairsOfDir_spec e.2 p₂ hp₂
      have hc_ne := rootD4_two_pairs_distinct d p₁.1 p₁.2 p₂.1 p₂.2 hs1.1 hs2.1 hs1.2 hs2.2 hne_u
      rcases hz₁ with rfl | rfl <;> rcases hz₂ with hq | hq
      · rcases (edgeOfRootD4_eq_iff L hEven hL4 e.1 e.1 p₁.1 p₂.1).mp hq with ⟨_, hu⟩ | ⟨hsh, _⟩
        · exact hne_u hu
        · exact shiftSiteD4_ne_self L hEven hL4 e.1 p₁.1 hsh.symm
      · rcases (edgeOfRootD4_eq_iff L hEven hL4 e.1 y p₁.1 p₂.2).mp hq with ⟨hy, _⟩ | ⟨hsh, _⟩
        · exact shiftSiteD4_ne_self L hEven hL4 e.1 d hy.symm
        · exact (rootD4_dot1_distinct d p₁.1 p₁.2 hs1.1 hs1.2).1
            (shiftSiteD4_inj_k L hEven hL4 e.1 d p₁.1 hsh)
      · rcases (edgeOfRootD4_eq_iff L hEven hL4 y e.1 p₁.2 p₂.1).mp hq with ⟨hy, _⟩ | ⟨hsh, _⟩
        · exact shiftSiteD4_ne_self L hEven hL4 e.1 d hy
        · exact shiftSiteD4_two_eq_self_ne L hEven hL4 e.1 d p₁.2
            (rootD4_dot1_distinct d p₁.1 p₁.2 hs1.1 hs1.2).2.2.2.1 hsh.symm
      · rcases (edgeOfRootD4_eq_iff L hEven hL4 y y p₁.2 p₂.2).mp hq with ⟨_, hc⟩ | ⟨hsh, _⟩
        · exact hc_ne hc
        · exact shiftSiteD4_ne_self L hEven hL4 y p₁.2 hsh.symm
  -- e is not a neighbor of itself
  have hnot_mem : e ∉ nbrLinks16D4 L hEven e := by
    intro hm; unfold nbrLinks16D4 at hm; rw [List.mem_flatMap] at hm
    obtain ⟨p, hp, hpm⟩ := hm
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hpm
    have hsp := thirdPairsOfDir_spec e.2 p hp
    have hnd := rootD4_dot1_distinct d p.1 p.2 hsp.1 hsp.2
    rcases hpm with h1 | h2
    · rcases (edgeOfRootD4_eq_iff L hEven hL4 e.1 e.1 p.1 d).mp (h1.symm.trans he_edge.symm) with ⟨_, hu⟩ | ⟨hsh, _⟩
      · exact hnd.1 hu.symm
      · exact shiftSiteD4_ne_self L hEven hL4 e.1 p.1 hsh.symm
    · rcases (edgeOfRootD4_eq_iff L hEven hL4 y e.1 p.2 d).mp (h2.symm.trans he_edge.symm) with ⟨hy, _⟩ | ⟨_, hc⟩
      · exact shiftSiteD4_ne_self L hEven hL4 e.1 d hy
      · exact hnd.2.2.2.1 hc
  -- Helper: given an arbitrary edge e₀ = (x₀, d₀) and a third vertex w = shift x₀ u = shift (x₀ + d₀) c,
  -- both edgeOfRootD4 x₀ u and edgeOfRootD4 (x₀ + d₀) c lie in nbrLinks16D4 e₀.
  have hmem_pair_gen : ∀ (e₀ : SiteD4 L × Fin 12) (w : SiteD4 L) (u c : Fin 24),
      w = shiftSiteD4 L hEven e₀.1 u →
      w = shiftSiteD4 L hEven (shiftSiteD4 L hEven e₀.1 ⟨e₀.2.val, lt_trans e₀.2.isLt (by decide)⟩) c →
      edgeOfRootD4 L hEven e₀.1 u ∈ nbrLinks16D4 L hEven e₀ ∧
      edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₀.1 ⟨e₀.2.val, lt_trans e₀.2.isLt (by decide)⟩) c ∈
        nbrLinks16D4 L hEven e₀ := by
    intro e₀ w u c hwu hwc
    have hsum : ∀ μ : Fin 4,
        rootD4 u μ = rootD4 ⟨e₀.2.val, lt_trans e₀.2.isLt (by decide)⟩ μ + rootD4 c μ :=
      shiftSiteD4_two_eq_one_imp L hEven hL4 e₀.1 u _ c (hwu.symm.trans hwc)
    have hdot := rootD4_dot1_of_sum ⟨e₀.2.val, lt_trans e₀.2.isLt (by decide)⟩ u c
      (fun μ => (hsum μ).symm)
    obtain ⟨c', hc'⟩ := (thirdPairsOfDir_dot1_iff e₀.2 u).mp hdot
    have hcc' : c' = c := by
      apply rootD4_inj; intro μ
      linarith [(thirdPairsOfDir_spec e₀.2 (u, c') hc').2 μ, hsum μ]
    subst hcc'
    unfold nbrLinks16D4
    constructor <;> (rw [List.mem_flatMap]; exact ⟨(u, c'), hc', by simp⟩)
  -- Symmetry of nbrLinks16D4
  have hsym : ∀ e' : SiteD4 L × Fin 12,
      e' ∈ nbrLinks16D4 L hEven e → e ∈ nbrLinks16D4 L hEven e' := by
    intro e' hm; unfold nbrLinks16D4 at hm; rw [List.mem_flatMap] at hm
    obtain ⟨p, hp, hpm⟩ := hm
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hpm
    have hsp := thirdPairsOfDir_spec e.2 p hp
    have hcl : shiftSiteD4 L hEven y p.2 = shiftSiteD4 L hEven e.1 p.1 :=
      shiftSiteD4_add L hEven e.1 d p.2 p.1 hsp.2
    set d' : Fin 24 := ⟨e'.2.val, lt_trans e'.2.isLt (by decide)⟩
    have he'_edge : edgeOfRootD4 L hEven e'.1 d' = e' := by
      unfold edgeOfRootD4; rw [dif_pos e'.2.isLt]
    rcases hpm with hu | hc
    · rcases (edgeOfRootD4_eq_iff L hEven hL4 e'.1 e.1 d' p.1).mp (he'_edge.trans hu) with
        ⟨hx, hd'⟩ | ⟨hx, hp1_neg⟩
      · have hpair := (hmem_pair_gen e' y d (negRootD4 p.2)
          (by change y = shiftSiteD4 L hEven e'.1 d; rw [hx])
          (by change y = shiftSiteD4 L hEven (shiftSiteD4 L hEven e'.1 d') (negRootD4 p.2)
              rw [hx, hd', ← hcl, shiftSiteD4_neg_cancel])).1
        have hstep1 : edgeOfRootD4 L hEven e'.1 d = edgeOfRootD4 L hEven e.1 d := by rw [hx]
        rwa [hstep1, he_edge] at hpair
      · have he'_eq_sh : e'.1 = shiftSiteD4 L hEven y p.2 := by
          rw [hcl, hx, hp1_neg, shiftSiteD4_neg_cancel]
        have hpair := (hmem_pair_gen e' y (negRootD4 p.2) d
          (by rw [he'_eq_sh, shiftSiteD4_neg_cancel])
          (by change y = shiftSiteD4 L hEven (shiftSiteD4 L hEven e'.1 d') d; rw [← hx])).2
        have hstep2 : edgeOfRootD4 L hEven (shiftSiteD4 L hEven e'.1 d') d = edgeOfRootD4 L hEven e.1 d := by
          rw [← hx]
        rwa [hstep2, he_edge] at hpair
    · rcases (edgeOfRootD4_eq_iff L hEven hL4 e'.1 y d' p.2).mp (he'_edge.trans hc) with
        ⟨hx, hd'⟩ | ⟨hx, hp2_neg⟩
      · have hpair := (hmem_pair_gen e' e.1 (negRootD4 d) (negRootD4 p.1)
          (by rw [hx]; change e.1 = shiftSiteD4 L hEven (shiftSiteD4 L hEven e.1 d) (negRootD4 d)
              rw [shiftSiteD4_neg_cancel])
          (by change e.1 = shiftSiteD4 L hEven (shiftSiteD4 L hEven e'.1 d') (negRootD4 p.1)
              rw [hx, hd', hcl, shiftSiteD4_neg_cancel])).1
        have hstep1 : edgeOfRootD4 L hEven e'.1 (negRootD4 d) = edgeOfRootD4 L hEven e.1 d := by
          rw [hx]; change edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d) (negRootD4 d) = _
          exact edgeOfRootD4_rev L hEven e.1 d
        rwa [hstep1, he_edge] at hpair
      · have he'_eq_sh : e'.1 = shiftSiteD4 L hEven e.1 p.1 := by
          rw [← hcl, hx, hp2_neg, shiftSiteD4_neg_cancel]
        have hpair := (hmem_pair_gen e' e.1 (negRootD4 p.1) (negRootD4 d)
          (by rw [he'_eq_sh, shiftSiteD4_neg_cancel])
          (by change e.1 = shiftSiteD4 L hEven (shiftSiteD4 L hEven e'.1 d') (negRootD4 d)
              rw [← hx]; change e.1 = shiftSiteD4 L hEven (shiftSiteD4 L hEven e.1 d) (negRootD4 d)
              rw [shiftSiteD4_neg_cancel])).2
        have hstep2 : edgeOfRootD4 L hEven (shiftSiteD4 L hEven e'.1 d') (negRootD4 d) = edgeOfRootD4 L hEven e.1 d := by
          rw [← hx]; change edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d) (negRootD4 d) = _
          exact edgeOfRootD4_rev L hEven e.1 d
        rwa [hstep2, he_edge] at hpair
  -- Endpoint inclusion
  have hsub_verts : ∀ (x : SiteD4 L) (t : Fin 96) (z : SiteD4 L × Fin 12),
      z ∈ triEdgesD4 L hEven x t → edgeEndptsD4 L hEven z ⊆ triVertsD4 L hEven x t := by
    intro x t z hz; unfold triEdgesD4 at hz; unfold triVertsD4
    cases htr : tri96 t with
    | mk a bc => cases bc with | mk b c =>
      have hvec : ∀ μ : Fin 4, rootD4 a μ + rootD4 c μ = rootD4 b μ := by
        intro μ; have := tri96_vec t μ; simp only [htr] at this; exact this
      simp only [htr, Finset.mem_insert, Finset.mem_singleton] at hz ⊢
      rcases hz with rfl | rfl | rfl
      · rw [edgeEndptsD4_of_root]; intro v hv; simp only [Finset.mem_insert, Finset.mem_singleton] at hv ⊢
        exact hv.elim Or.inl (fun h => Or.inr (Or.inl h))
      · rw [edgeEndptsD4_of_root, shiftSiteD4_add L hEven x a c b hvec]
        intro v hv; simp only [Finset.mem_insert, Finset.mem_singleton] at hv ⊢
        exact hv.elim (fun h => Or.inr (Or.inl h)) (fun h => Or.inr (Or.inr h))
      · rw [edgeEndptsD4_of_root]; intro v hv; simp only [Finset.mem_insert, Finset.mem_singleton] at hv ⊢
        exact hv.elim Or.inl (fun h => Or.inr (Or.inr h))
  -- Triangle membership implies nbrLinks16D4 membership
  have hnbr_from_tri : ∀ (x : SiteD4 L) (t : Fin 96) (e' : SiteD4 L × Fin 12),
      edgeInTriD4 L hEven e x t = true →
      edgeInTriD4 L hEven e' x t = true →
      e' ≠ e →
      e' ∈ nbrLinks16D4 L hEven e := by
    intro x t e' h1 h2 hne
    unfold edgeInTriD4 at h1 h2; simp only [decide_eq_true_eq] at h1 h2
    have hvec := tri96_vec t
    cases htr : tri96 t with
    | mk a bc => cases bc with | mk b c =>
      have hv : ∀ μ : Fin 4, rootD4 a μ + rootD4 c μ = rootD4 b μ := by
        intro μ; have := hvec μ; simp only [htr] at this; exact this
      have hcl : shiftSiteD4 L hEven (shiftSiteD4 L hEven x a) c = shiftSiteD4 L hEven x b :=
        shiftSiteD4_add L hEven x a c b hv
      have h3e : ∀ z ∈ triEdgesD4 L hEven x t,
          z = edgeOfRootD4 L hEven x a ∨
          z = edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c ∨
          z = edgeOfRootD4 L hEven x b := by
        intro z hz; unfold triEdgesD4 at hz; simpa [htr] using hz
      have hfinish : ∀ (s : SiteD4 L) (u₁ u₂ : Fin 24),
          s = shiftSiteD4 L hEven e.1 u₁ → s = shiftSiteD4 L hEven y u₂ →
          (e' = edgeOfRootD4 L hEven e.1 u₁ ∨ e' = edgeOfRootD4 L hEven y u₂) →
          e' ∈ nbrLinks16D4 L hEven e := by
        intro s u₁ u₂ hu₁ hu₂ hd'
        have hp := hmem_pair_gen e s u₁ u₂ hu₁ hu₂
        exact hd'.elim (fun h => h ▸ hp.1) (fun h => h ▸ hp.2)
      rcases h3e e h1 with he1 | he1 | he1
      · rcases (edgeOfRootD4_eq_iff L hEven hL4 e.1 x d a).mp (he_edge.trans he1) with ⟨hx, hd'⟩ | ⟨hx, ha_neg⟩
        · have hy_eq : y = shiftSiteD4 L hEven x a := by
            change shiftSiteD4 L hEven e.1 d = _; rw [hx, hd']
          rcases h3e e' h2 with he2 | he2 | he2
          · exact absurd (he2.trans he1.symm) hne
          · exact hfinish (shiftSiteD4 L hEven x b) b c
              (by rw [hx])
              (by rw [hy_eq, hcl])
              (Or.inr (by rw [he2, hy_eq]))
          · exact hfinish (shiftSiteD4 L hEven x b) b c
              (by rw [hx])
              (by rw [hy_eq, hcl])
              (Or.inl (by rw [he2, hx]))
        · have hyx : y = x := hx.symm
          have he1_eq : e.1 = shiftSiteD4 L hEven x a := by
            rw [hx, ha_neg, shiftSiteD4_neg_cancel]
          have h1' : shiftSiteD4 L hEven x b = shiftSiteD4 L hEven e.1 c := by
            rw [← hcl, he1_eq]
          rcases h3e e' h2 with he2 | he2 | he2
          · exact absurd (he2.trans he1.symm) hne
          · exact hfinish (shiftSiteD4 L hEven x b) c b h1' (by rw [hyx])
              (Or.inl (by rw [he2, ← he1_eq]))
          · exact hfinish (shiftSiteD4 L hEven x b) c b h1' (by rw [hyx])
              (Or.inr (by rw [he2, hyx]))
      · rcases (edgeOfRootD4_eq_iff L hEven hL4 e.1 (shiftSiteD4 L hEven x a) d c).mp (he_edge.trans he1) with ⟨hx, hdc⟩ | ⟨hx, hc_neg⟩
        · have hyb : y = shiftSiteD4 L hEven x b := by
            change shiftSiteD4 L hEven e.1 d = _
            rw [hx, hdc, hcl]
          rcases h3e e' h2 with he2 | he2 | he2
          · exact hfinish x (negRootD4 a) (negRootD4 b)
              (by rw [hx, shiftSiteD4_neg_cancel]) (by rw [hyb, shiftSiteD4_neg_cancel])
              (Or.inl (by rw [he2, ← edgeOfRootD4_rev L hEven x a, ← hx]))
          · exact absurd (he2.trans he1.symm) hne
          · exact hfinish x (negRootD4 a) (negRootD4 b)
              (by rw [hx, shiftSiteD4_neg_cancel]) (by rw [hyb, shiftSiteD4_neg_cancel])
              (Or.inr (by rw [he2, ← edgeOfRootD4_rev L hEven x b, ← hyb]))
        · have hya : y = shiftSiteD4 L hEven x a := hx.symm
          have hxb : e.1 = shiftSiteD4 L hEven x b := by
            rw [← hcl, hx, hc_neg, shiftSiteD4_neg_cancel]
          rcases h3e e' h2 with he2 | he2 | he2
          · exact hfinish x (negRootD4 b) (negRootD4 a)
              (by rw [hxb, shiftSiteD4_neg_cancel]) (by rw [hya, shiftSiteD4_neg_cancel])
              (Or.inr (by rw [he2, ← edgeOfRootD4_rev L hEven x a, ← hya]))
          · exact absurd (he2.trans he1.symm) hne
          · exact hfinish x (negRootD4 b) (negRootD4 a)
              (by rw [hxb, shiftSiteD4_neg_cancel]) (by rw [hya, shiftSiteD4_neg_cancel])
              (Or.inl (by rw [he2, ← edgeOfRootD4_rev L hEven x b, ← hxb]))
      · rcases (edgeOfRootD4_eq_iff L hEven hL4 e.1 x d b).mp (he_edge.trans he1) with ⟨hx, hdb⟩ | ⟨hx, hb_neg⟩
        · have hyc : shiftSiteD4 L hEven x a = shiftSiteD4 L hEven y (negRootD4 c) := by
            change _ = shiftSiteD4 L hEven (shiftSiteD4 L hEven e.1 d) _
            rw [hx, hdb, ← hcl, shiftSiteD4_neg_cancel]
          rcases h3e e' h2 with he2 | he2 | he2
          · exact hfinish (shiftSiteD4 L hEven x a) a (negRootD4 c) (by rw [hx]) hyc (Or.inl (by rw [he2, hx]))
          · exact hfinish (shiftSiteD4 L hEven x a) a (negRootD4 c) (by rw [hx]) hyc (Or.inr (by
              rw [he2, ← edgeOfRootD4_rev L hEven (shiftSiteD4 L hEven x a) c, hcl, ← hdb, ← hx]))
          · exact absurd (he2.trans he1.symm) hne
        · have hyx : y = x := hx.symm
          have h1' : shiftSiteD4 L hEven x a = shiftSiteD4 L hEven e.1 (negRootD4 c) := by
            have he1_eq : e.1 = shiftSiteD4 L hEven x b := by rw [hx, hb_neg, shiftSiteD4_neg_cancel]
            rw [he1_eq, ← hcl, shiftSiteD4_neg_cancel]
          rcases h3e e' h2 with he2 | he2 | he2
          · exact hfinish (shiftSiteD4 L hEven x a) (negRootD4 c) a h1' (by rw [hyx])
              (Or.inr (by rw [he2, hyx]))
          · exact hfinish (shiftSiteD4 L hEven x a) (negRootD4 c) a h1' (by rw [hyx])
              (Or.inl (by
                have he1_eq : e.1 = shiftSiteD4 L hEven x b := by rw [hx, hb_neg, shiftSiteD4_neg_cancel]
                rw [he2, ← edgeOfRootD4_rev L hEven (shiftSiteD4 L hEven x a) c, hcl, ← he1_eq]))
          · exact absurd (he2.trans he1.symm) hne
  -- At most 3 raw (x, t) triples contain both e and any distinct e'
  have hcard_le3 : ∀ e' : SiteD4 L × Fin 12, e' ≠ e →
      ((Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
        edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true)).card ≤ 3 := by
    intro e' hne
    set S := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
      edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true)
    set T := edgeEndptsD4 L hEven e ∪ edgeEndptsD4 L hEven e'
    by_cases hS : S.Nonempty
    · obtain ⟨⟨x₀, t₀⟩, hp₀⟩ := hS
      rw [Finset.mem_filter] at hp₀
      have hp₀_1 : e ∈ triEdgesD4 L hEven x₀ t₀ := of_decide_eq_true (by simpa [edgeInTriD4] using hp₀.2.1)
      have hp₀_2 : e' ∈ triEdgesD4 L hEven x₀ t₀ := of_decide_eq_true (by simpa [edgeInTriD4] using hp₀.2.2)
      have hcard_T : T.card ≤ 3 := by
        have hsub : T ⊆ triVertsD4 L hEven x₀ t₀ :=
          Finset.union_subset (hsub_verts x₀ t₀ e hp₀_1) (hsub_verts x₀ t₀ e' hp₀_2)
        exact le_trans (Finset.card_le_card hsub) (by
          unfold triVertsD4
          exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (Finset.card_le_two)))
      have hT_eq : ∀ p ∈ S, triVertsD4 L hEven p.1 p.2 = T := by
        intro ⟨x, t⟩ hp
        rw [Finset.mem_filter] at hp
        have hp_1 : e ∈ triEdgesD4 L hEven x t := of_decide_eq_true (by simpa [edgeInTriD4] using hp.2.1)
        have hp_2 : e' ∈ triEdgesD4 L hEven x t := of_decide_eq_true (by simpa [edgeInTriD4] using hp.2.2)
        have hsub : T ⊆ triVertsD4 L hEven x t :=
          Finset.union_subset (hsub_verts x t e hp_1) (hsub_verts x t e' hp_2)
        have hcard_e : (edgeEndptsD4 L hEven e).card = 2 := by
          unfold edgeEndptsD4; exact Finset.card_pair (shiftSiteD4_ne_self L hEven hL4 e.1 d).symm
        have hcard_e' : (edgeEndptsD4 L hEven e').card = 2 := by
          unfold edgeEndptsD4
          exact Finset.card_pair (shiftSiteD4_ne_self L hEven hL4 e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by decide)⟩).symm
        have hT_ge3 : 3 ≤ T.card := by
          by_contra hlt; push_neg at hlt
          have heq1 : edgeEndptsD4 L hEven e = T :=
            Finset.eq_of_subset_of_card_le Finset.subset_union_left (by linarith)
          have heq2 : edgeEndptsD4 L hEven e' = T :=
            Finset.eq_of_subset_of_card_le Finset.subset_union_right (by linarith)
          have hset : ({e.1, shiftSiteD4 L hEven e.1 d} : Finset (SiteD4 L)) =
              {e'.1, shiftSiteD4 L hEven e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by decide)⟩} :=
            heq1.trans heq2.symm
          have hm1 : e'.1 ∈ ({e.1, shiftSiteD4 L hEven e.1 d} : Finset (SiteD4 L)) :=
            hset ▸ Finset.mem_insert_self _ _
          have hm2 : shiftSiteD4 L hEven e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by decide)⟩ ∈
              ({e.1, shiftSiteD4 L hEven e.1 d} : Finset (SiteD4 L)) :=
            hset ▸ Finset.mem_insert_of_mem (Finset.mem_singleton_self _)
          simp only [Finset.mem_insert, Finset.mem_singleton] at hm1 hm2
          have he_e' : e = e' := by
            have hroot : edgeOfRootD4 L hEven e.1 d =
                edgeOfRootD4 L hEven e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by decide)⟩ := by
              rcases hm1 with h1 | h1 <;> rcases hm2 with h2 | h2
              · exact False.elim (shiftSiteD4_ne_self L hEven hL4 e'.1 _ (h2.trans h1.symm))
              · rw [edgeOfRootD4_eq_iff L hEven hL4]
                left; exact ⟨h1.symm, shiftSiteD4_inj_k L hEven hL4 e.1 d _ (by rw [h1] at h2; exact h2.symm)⟩
              · rw [edgeOfRootD4_eq_iff L hEven hL4]
                right; refine ⟨h1, shiftSiteD4_inj_k L hEven hL4 e'.1 _ (negRootD4 d) (by
                  rw [h2, h1, shiftSiteD4_neg_cancel])⟩
              · exact False.elim (shiftSiteD4_ne_self L hEven hL4 e'.1 _ (h2.trans h1.symm))
            rw [he_edge] at hroot; unfold edgeOfRootD4 at hroot
            simp only [e'.2.isLt, ↓reduceDIte] at hroot
            exact hroot
          exact hne he_e'.symm
        have hV_le3 : (triVertsD4 L hEven x t).card ≤ 3 := by
          unfold triVertsD4
          exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (Finset.card_le_two))
        exact (Finset.eq_of_subset_of_card_le hsub (le_trans hV_le3 hT_ge3)).symm
      have hinj : Set.InjOn Prod.fst (S : Set (SiteD4 L × Fin 96)) := by
        intro ⟨x₁, t₁⟩ hp₁ ⟨x₂, t₂⟩ hp₂ hxeq; dsimp at hxeq; subst hxeq
        refine Prod.ext rfl ?_
        have hV : triVertsD4 L hEven x₁ t₁ = triVertsD4 L hEven x₁ t₂ :=
          (hT_eq _ hp₁).trans (hT_eq _ hp₂).symm
        have hm1 : shiftSiteD4 L hEven x₁ (tri96 t₁).1 ∈ triVertsD4 L hEven x₁ t₂ :=
          hV ▸ Finset.mem_insert_of_mem (Finset.mem_insert_self _ _)
        have hm2 : shiftSiteD4 L hEven x₁ (tri96 t₁).2.1 ∈ triVertsD4 L hEven x₁ t₂ :=
          hV ▸ Finset.mem_insert_of_mem (Finset.mem_insert_of_mem (Finset.mem_singleton_self _))
        unfold triVertsD4 at hm1 hm2
        simp only [Finset.mem_insert, Finset.mem_singleton] at hm1 hm2
        have hm1' := hm1.resolve_left (shiftSiteD4_ne_self L hEven hL4 _ _)
        have hm2' := hm2.resolve_left (shiftSiteD4_ne_self L hEven hL4 _ _)
        have hne_ab : (tri96 t₁).1 ≠ (tri96 t₁).2.1 := ne_of_lt (tri96_lt t₁)
        rcases hm1' with ha | ha <;> rcases hm2' with hb | hb
        · exact False.elim (hne_ab (shiftSiteD4_inj_k L hEven hL4 _ _ _ (ha.trans hb.symm)))
        · exact tri96_inj_ab t₁ t₂ (shiftSiteD4_inj_k L hEven hL4 _ _ _ ha)
            (shiftSiteD4_inj_k L hEven hL4 _ _ _ hb)
        · exfalso
          have lt1 := tri96_lt t₁; have lt2 := tri96_lt t₂
          rw [shiftSiteD4_inj_k L hEven hL4 _ _ _ ha, shiftSiteD4_inj_k L hEven hL4 _ _ _ hb] at lt1
          exact lt_asymm lt1 lt2
        · exact False.elim (hne_ab (shiftSiteD4_inj_k L hEven hL4 _ _ _ (ha.trans hb.symm)))
      have himg : S.image Prod.fst ⊆ T := by
        intro x hx; rcases Finset.mem_image.mp hx with ⟨p, hp, rfl⟩
        rw [← hT_eq p hp]; unfold triVertsD4; exact Finset.mem_insert_self _ _
      calc S.card = (S.image Prod.fst).card := (Finset.card_image_of_injOn hinj).symm
        _ ≤ T.card := Finset.card_le_card himg
        _ ≤ 3 := hcard_T
    · rw [Finset.not_nonempty_iff_eq_empty] at hS; simp [hS]
  exact ⟨hlen8, hlen16, hnodup, hnot_mem, hsym, hnbr_from_tri, hcard_le3⟩

/-! ## 4. Theorem 2: Derivative-Free Single-Link Gibbs Tilt TV Bound (`tanh(A/2) ≤ A/2`) -/

/-- Exact elementary inequality `(exp y - exp (-y)) / (exp y + exp (-y)) ≤ y` for `y ≥ 0`. -/
private theorem tanh_ratio_le_self (y : ℝ) (hy : 0 ≤ y) :
    (Real.exp y - Real.exp (-y)) / (Real.exp y + Real.exp (-y)) ≤ y := by
  have hden : 0 < Real.exp y + Real.exp (-y) := by positivity
  rw [div_le_iff₀ hden]
  let g : ℝ → ℝ := fun t => t * (Real.exp t + Real.exp (-t)) - (Real.exp t - Real.exp (-t))
  have hmono : MonotoneOn g (Set.Ici 0) := by
    refine monotoneOn_of_deriv_nonneg (convex_Ici 0) ?_ ?_ ?_
    · fun_prop
    · fun_prop
    · intro t ht
      have htnn : 0 ≤ t := le_of_lt (by simpa [interior_Ici] using ht)
      have hd : HasDerivAt g (t * (Real.exp t - Real.exp (-t))) t := by
        have h1 : HasDerivAt (fun x : ℝ => x) 1 t := hasDerivAt_id t
        have h2 : HasDerivAt (fun x : ℝ => Real.exp x) (Real.exp t) t := Real.hasDerivAt_exp t
        have h3 : HasDerivAt (fun x : ℝ => Real.exp (-x)) (-Real.exp (-t)) t := by
          have := (Real.hasDerivAt_exp (-t)).comp t (hasDerivAt_neg t)
          exact this.congr_deriv (by ring)
        have hprod := h1.mul (h2.add h3)
        have hraw := hprod.sub (h2.sub h3)
        exact (hraw.congr_deriv (by
          change 1 * (Real.exp t + Real.exp (-t)) + t * (Real.exp t + -Real.exp (-t)) -
            (Real.exp t - -Real.exp (-t)) = t * (Real.exp t - Real.exp (-t)); ring) :
          HasDerivAt g (t * (Real.exp t - Real.exp (-t))) t)
      rw [hd.deriv]
      have hexp : Real.exp (-t) ≤ Real.exp t := Real.exp_le_exp.mpr (by linarith)
      exact mul_nonneg htnn (by linarith)
  have h0 : g 0 = 0 := by simp [g]
  have hle : g 0 ≤ g y := hmono (Set.mem_Ici.mpr (le_refl 0)) (Set.mem_Ici.mpr hy) hy
  rw [h0] at hle; dsimp [g] at hle; linarith

/-- 2. Derivative-free total-variation tilt bound (`d_TV ≤ tanh(A/2) ≤ A/2`):
       for any probability measure `μ` on compact `G` and continuous `f : G → ℝ` with
       `|f u| ≤ A` (`0 ≤ A`), `p u = exp (f u)`, and `p̄ = ∫ p ∂μ`,
       `∫ max 0 (p u / p̄ - 1) ∂μ ≤ (exp (A/2) - exp (-(A/2))) / (exp (A/2) + exp (-(A/2))) ≤ A / 2`. -/
theorem dobrushin_tv_bound_tanh_and_linear
    {G : Type*} [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (f : G → ℝ) (hf_cont : Continuous f) (A : ℝ) (hA : 0 ≤ A)
    (hf_bd : ∀ u : G, |f u| ≤ A) :
    let p : G → ℝ := fun u => Real.exp (f u)
    let pbar : ℝ := ∫ u : G, p u ∂μ
    0 < pbar ∧
    (∫ u : G, max 0 (p u / pbar - 1) ∂μ) ≤
      (Real.exp (A / 2) - Real.exp (-(A / 2))) / (Real.exp (A / 2) + Real.exp (-(A / 2))) ∧
    (Real.exp (A / 2) - Real.exp (-(A / 2))) / (Real.exp (A / 2) + Real.exp (-(A / 2))) ≤ A / 2 := by
  intro p pbar
  have hp_cont : Continuous p := Real.continuous_exp.comp hf_cont
  have hp_int : Integrable p μ := hp_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hp_lo : ∀ u : G, Real.exp (-A) ≤ p u := fun u => Real.exp_le_exp.mpr (abs_le.mp (hf_bd u)).1
  have hp_hi : ∀ u : G, p u ≤ Real.exp A := fun u => Real.exp_le_exp.mpr (abs_le.mp (hf_bd u)).2
  have hpbar_lo : Real.exp (-A) ≤ pbar := by
    have := integral_mono (integrable_const (Real.exp (-A))) hp_int hp_lo
    simpa [measure_univ] using this
  have hpbar_hi : pbar ≤ Real.exp A := by
    have := integral_mono hp_int (integrable_const (Real.exp A)) hp_hi
    simpa [measure_univ] using this
  have hpbar_pos : 0 < pbar := lt_of_lt_of_le (Real.exp_pos (-A)) hpbar_lo
  have htanh_le : (Real.exp (A / 2) - Real.exp (-(A / 2))) /
      (Real.exp (A / 2) + Real.exp (-(A / 2))) ≤ A / 2 :=
    tanh_ratio_le_self (A / 2) (by linarith)
  refine ⟨hpbar_pos, ?_, htanh_le⟩
  by_cases hA0 : A = 0
  · subst hA0
    have hf0 : ∀ u : G, f u = 0 := fun u => abs_nonpos_iff.mp (hf_bd u)
    have hp1 : ∀ u : G, p u = 1 := fun u => by simp [p, hf0 u]
    have hpbar1 : pbar = 1 := by simp [pbar, hp1, measure_univ]
    simp [hp1, hpbar1]
  · have hApos : 0 < A := lt_of_le_of_ne hA (Ne.symm hA0)
    set a := Real.exp (-A)
    set b := Real.exp A
    have ha_pos : 0 < a := Real.exp_pos _
    have hb_pos : 0 < b := Real.exp_pos _
    have hab : a < b := Real.exp_lt_exp.mpr (by linarith)
    have hab_pos : 0 < b - a := sub_pos.mpr hab
    have hprod_ab : a * b = 1 := by dsimp [a, b]; rw [← Real.exp_add]; simp
    have hpt : ∀ u : G, max 0 (p u - pbar) ≤ (p u - a) / (b - a) * (b - pbar) := by
      intro u
      have hlo := hp_lo u; have hhi := hp_hi u
      refine max_le ?_ ?_
      · exact mul_nonneg (div_nonneg (by linarith) (le_of_lt hab_pos)) (by linarith)
      · rw [div_mul_eq_mul_div, le_div_iff₀ hab_pos]
        have : (p u - a) * (b - pbar) - (p u - pbar) * (b - a) = (b - p u) * (pbar - a) := by ring
        nlinarith [this]
    have hmax_int : Integrable (fun u : G => max 0 (p u - pbar)) μ :=
      (continuous_const.max (hp_cont.sub continuous_const)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hrhs_int : Integrable (fun u : G => (p u - a) / (b - a) * (b - pbar)) μ :=
      (((hp_cont.sub continuous_const).div_const _).mul continuous_const).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hstep1 : ∫ u : G, max 0 (p u - pbar) ∂μ ≤ (pbar - a) * (b - pbar) / (b - a) := by
      calc ∫ u : G, max 0 (p u - pbar) ∂μ
          ≤ ∫ u : G, (p u - a) / (b - a) * (b - pbar) ∂μ := integral_mono hmax_int hrhs_int hpt
        _ = (∫ u : G, (p u - a) ∂μ) / (b - a) * (b - pbar) := by
            rw [integral_mul_const, integral_div]
        _ = (pbar - a) / (b - a) * (b - pbar) := by
            rw [integral_sub hp_int (integrable_const a)]; simp [pbar, Measure.real, measure_univ]
        _ = (pbar - a) * (b - pbar) / (b - a) := by ring
    have hlhs_eq : (∫ u : G, max 0 (p u / pbar - 1) ∂μ) = (∫ u : G, max 0 (p u - pbar) ∂μ) / pbar := by
      have hpt_div : ∀ u : G, max 0 (p u / pbar - 1) = max 0 (p u - pbar) / pbar := by
        intro u
        have h1 : p u / pbar - 1 = (p u - pbar) / pbar := by rw [sub_div, div_self (ne_of_gt hpbar_pos)]
        rw [h1]
        have h2 : max (0 / pbar) ((p u - pbar) / pbar) = max 0 (p u - pbar) / pbar :=
          max_div_div_right (le_of_lt hpbar_pos) 0 (p u - pbar)
        rwa [zero_div] at h2
      exact (integral_congr_ae (Filter.Eventually.of_forall hpt_div)).trans (integral_div pbar _)
    set y := Real.exp (A / 2)
    set yi := Real.exp (-(A / 2))
    have hy_pos : 0 < y := Real.exp_pos _
    have hyi_pos : 0 < yi := Real.exp_pos _
    have hya : yi * yi = a := by dsimp [yi, a]; rw [← Real.exp_add]; congr 1; ring
    have hyb : y * y = b := by dsimp [y, b]; rw [← Real.exp_add]; congr 1; ring
    have hyi_y : y * yi = 1 := by dsimp [y, yi]; rw [← Real.exp_add]; simp
    have hba_fac : b - a = (y - yi) * (y + yi) := by rw [← hyb, ← hya]; ring
    have hsq : (pbar - a) * (b - pbar) / (pbar * (b - a)) ≤ (y - yi) / (y + yi) := by
      have hden1 : 0 < pbar * (b - a) := mul_pos hpbar_pos hab_pos
      have hden2 : 0 < y + yi := add_pos hy_pos hyi_pos
      rw [div_le_div_iff₀ hden1 hden2]
      have hdiff_id : (y - yi) * (pbar * (b - a)) - (pbar - a) * (b - pbar) * (y + yi) =
          (y + yi) * (pbar - 1) ^ 2 := by
        have ha_eq : a = yi * yi := hya.symm
        have hb_eq : b = y * y := hyb.symm
        rw [ha_eq, hb_eq]
        calc (y - yi) * (pbar * (y * y - yi * yi)) - (pbar - yi * yi) * (y * y - pbar) * (y + yi)
            = (y + yi) * (pbar ^ 2 - 2 * pbar * (y * yi) + (y * yi) ^ 2) := by ring
          _ = (y + yi) * (pbar - 1) ^ 2 := by rw [hyi_y]; ring
      have hdiff_nn : 0 ≤ (y + yi) * (pbar - 1) ^ 2 :=
        mul_nonneg (le_of_lt hden2) (sq_nonneg _)
      linarith
    rw [hlhs_eq]
    calc (∫ u : G, max 0 (p u - pbar) ∂μ) / pbar
        ≤ (pbar - a) * (b - pbar) / (b - a) / pbar := div_le_div_of_nonneg_right hstep1 (le_of_lt hpbar_pos)
      _ = (pbar - a) * (b - pbar) / (pbar * (b - a)) := by rw [div_div, mul_comm (b - a) pbar]
      _ ≤ (y - yi) / (y + yi) := hsq

/-- Sharp total-variation integral bound: for any probability measure `μ`, continuous `h : G → ℝ`
    with `|h u₁ - h u₂| ≤ B`, and continuous `f : G → ℝ` with `|f u| ≤ A` (`0 ≤ A`):
    `|∫ h * (p / p̄ - 1) ∂μ| ≤ B * (A / 2)`. -/
private theorem dobrushin_tilt_expect_diff_le
    {G : Type*} [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
    [Nonempty G] (μ : Measure G) [IsProbabilityMeasure μ]
    (h : G → ℝ) (hh_cont : Continuous h) (B : ℝ) (hB : 0 ≤ B)
    (hh_osc : ∀ u₁ u₂ : G, |h u₁ - h u₂| ≤ B)
    (f : G → ℝ) (hf_cont : Continuous f) (A : ℝ) (hA : 0 ≤ A)
    (hf_bd : ∀ u : G, |f u| ≤ A) :
    let p : G → ℝ := fun u => Real.exp (f u)
    let pbar : ℝ := ∫ u : G, p u ∂μ
    |(∫ u : G, h u * p u ∂μ) / pbar - ∫ u : G, h u ∂μ| ≤ B * (A / 2) := by
  intro p pbar
  have ⟨hpbar_pos, htv1, htv2⟩ := dobrushin_tv_bound_tanh_and_linear μ f hf_cont A hA hf_bd
  have htv : ∫ u : G, max 0 (p u / pbar - 1) ∂μ ≤ A / 2 := le_trans htv1 htv2
  have hp_cont : Continuous p := Real.continuous_exp.comp hf_cont
  have hp_int : Integrable p μ := hp_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hh_int : Integrable h μ := hh_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hhp_int : Integrable (fun u : G => h u * p u) μ :=
    (hh_cont.mul hp_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  -- Attained max and min of continuous h on compact nonempty G
  obtain ⟨umax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hh_cont.continuousOn
  obtain ⟨umin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hh_cont.continuousOn
  set mid := (h umax + h umin) / 2
  have hh_mid : ∀ u : G, |h u - mid| ≤ B / 2 := fun u => by
    have h1 : h u ≤ h umax := hmax (Set.mem_univ u)
    have h2 : h umin ≤ h u := hmin (Set.mem_univ u)
    have h3 : h umax - h umin ≤ B := le_trans (le_abs_self _) (hh_osc umax umin)
    rw [abs_le]; constructor <;> (dsimp [mid]; linarith)
  have hdiff_eq : ((∫ u : G, h u * p u ∂μ) / pbar) - ∫ u : G, h u ∂μ =
      ∫ u : G, (h u - mid) * (p u / pbar - 1) ∂μ := by
    have hzero : ∫ u : G, (p u / pbar - 1) ∂μ = 0 := by
      rw [integral_sub (hp_int.div_const pbar) (integrable_const 1), integral_div,
          div_self (ne_of_gt hpbar_pos)]
      simp [Measure.real, measure_univ]
    have hexp : ∀ u : G, (h u - mid) * (p u / pbar - 1) =
        (h u * p u / pbar - h u) - mid * (p u / pbar - 1) := by intro u; ring
    have hi1 : Integrable (fun u : G => h u * p u / pbar - h u) μ :=
      (hhp_int.div_const pbar).sub hh_int
    have hi2 : Integrable (fun u : G => mid * (p u / pbar - 1)) μ :=
      ((hp_int.div_const pbar).sub (integrable_const 1)).const_mul mid
    symm
    calc ∫ u : G, (h u - mid) * (p u / pbar - 1) ∂μ
        = ∫ u : G, ((h u * p u / pbar - h u) - mid * (p u / pbar - 1)) ∂μ :=
          integral_congr_ae (Filter.Eventually.of_forall hexp)
      _ = (∫ u : G, (h u * p u / pbar - h u) ∂μ) - ∫ u : G, mid * (p u / pbar - 1) ∂μ :=
          integral_sub hi1 hi2
      _ = ((∫ u : G, h u * p u ∂μ) / pbar - ∫ u : G, h u ∂μ) - mid * (∫ u : G, (p u / pbar - 1) ∂μ) := by
          rw [integral_sub (hhp_int.div_const pbar) hh_int, integral_div, integral_const_mul]
      _ = (∫ u : G, h u * p u ∂μ) / pbar - ∫ u : G, h u ∂μ := by rw [hzero, mul_zero, sub_zero]
  have habs_int : ∫ u : G, |p u / pbar - 1| ∂μ = 2 * ∫ u : G, max 0 (p u / pbar - 1) ∂μ := by
    have hpt : ∀ u : G, |p u / pbar - 1| = 2 * max 0 (p u / pbar - 1) - (p u / pbar - 1) := by
      intro u; by_cases hpos : 0 ≤ p u / pbar - 1
      · rw [abs_of_nonneg hpos, max_eq_right hpos]; ring
      · rw [abs_of_neg (lt_of_not_ge hpos), max_eq_left (le_of_not_ge hpos)]; ring
    have hzero : ∫ u : G, (p u / pbar - 1) ∂μ = 0 := by
      rw [integral_sub (hp_int.div_const pbar) (integrable_const 1), integral_div,
          div_self (ne_of_gt hpbar_pos)]
      simp [Measure.real, measure_univ]
    have hm_int : Integrable (fun u : G => max 0 (p u / pbar - 1)) μ :=
      (continuous_const.max ((hp_cont.div_const pbar).sub continuous_const)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hi1 : Integrable (fun u : G => 2 * max 0 (p u / pbar - 1)) μ := hm_int.const_mul 2
    have hi2 : Integrable (fun u : G => p u / pbar - 1) μ := (hp_int.div_const pbar).sub (integrable_const 1)
    calc ∫ u : G, |p u / pbar - 1| ∂μ
        = ∫ u : G, (2 * max 0 (p u / pbar - 1) - (p u / pbar - 1)) ∂μ :=
          integral_congr_ae (Filter.Eventually.of_forall hpt)
      _ = (∫ u : G, 2 * max 0 (p u / pbar - 1) ∂μ) - ∫ u : G, (p u / pbar - 1) ∂μ :=
          integral_sub hi1 hi2
      _ = 2 * ∫ u : G, max 0 (p u / pbar - 1) ∂μ := by rw [integral_const_mul, hzero, sub_zero]
  rw [hdiff_eq]
  calc |∫ u : G, (h u - mid) * (p u / pbar - 1) ∂μ|
      ≤ ∫ u : G, |(h u - mid) * (p u / pbar - 1)| ∂μ := abs_integral_le_integral_abs
    _ ≤ ∫ u : G, (B / 2) * |p u / pbar - 1| ∂μ := by
        refine integral_mono ?_ ?_ (fun u => ?_)
        · exact ((hh_cont.sub continuous_const).mul ((hp_cont.div_const pbar).sub continuous_const)).abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        · exact (((hp_cont.div_const pbar).sub continuous_const).abs.const_mul (B / 2)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        · rw [abs_mul]; exact mul_le_mul_of_nonneg_right (hh_mid u) (abs_nonneg _)
    _ = (B / 2) * ∫ u : G, |p u / pbar - 1| ∂μ := integral_const_mul _ _
    _ = B * ∫ u : G, max 0 (p u / pbar - 1) ∂μ := by rw [habs_int]; ring
    _ ≤ B * (A / 2) := mul_le_mul_of_nonneg_left htv hB

/-! ## 5. Theorem 3: Single-Link Conditional Operator `T_e`, Dobrushin Bound & Tower Property -/

private theorem updateLinkD4_cont (L : ℕ) {G : Type*} [TopologicalSpace G]
    (e : SiteD4 L × Fin 12) :
    Continuous (fun p : GaugeFieldD4 L G × G => updateLinkD4 L p.1 e p.2) :=
  continuous_pi fun e' => by
    unfold updateLinkD4; by_cases h : e' = e
    · simp only [h, ↓reduceIte]; exact continuous_snd
    · simp only [h, ↓reduceIte]; exact (continuous_apply e').comp continuous_fst

private theorem wilsonBoltzmannWeightD4_cont (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) :
    Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  exact Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))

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

private theorem continuous_integral_compact_param
    {X G : Type*} [TopologicalSpace X] [CompactSpace X] [Nonempty X] [FirstCountableTopology X]
    [TopologicalSpace G] [CompactSpace G] [Nonempty G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (F : X × G → ℝ) (hF : Continuous F) :
    Continuous (fun x : X => ∫ u : G, F (x, u) ∂μ) := by
  obtain ⟨pm, _, hM⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hF.abs.continuousOn
  exact continuous_of_dominated (bound := fun _ : G => |F pm|)
    (fun x => (hF.comp (Continuous.prodMk continuous_const continuous_id)).aestronglyMeasurable)
    (fun x => Filter.Eventually.of_forall fun u => by rw [Real.norm_eq_abs]; exact hM (Set.mem_univ (x, u)))
    (integrable_const _)
    (Filter.Eventually.of_forall fun u => hF.comp (Continuous.prodMk continuous_id continuous_const))

private theorem pos_integral_of_pos_cont
    {G : Type*} [TopologicalSpace G] [CompactSpace G] [Nonempty G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (f : G → ℝ) (hf_c : Continuous f) (hf_pos : ∀ u, 0 < f u) :
    0 < ∫ u : G, f u ∂μ := by
  obtain ⟨um, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hf_c.continuousOn
  have hle := integral_mono (μ := μ)
    (f := fun _ : G => f um) (g := f)
    (integrable_const (f um))
    (hf_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    (fun u => hmin (Set.mem_univ u))
  simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
  exact lt_of_lt_of_le (hf_pos um) hle

private theorem continuous_div_integral_compact_param
    {X G : Type*} [TopologicalSpace X] [CompactSpace X] [Nonempty X] [FirstCountableTopology X]
    [TopologicalSpace G] [CompactSpace G] [Nonempty G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (N D : X × G → ℝ) (hN : Continuous N) (hD : Continuous D) (hD_pos : ∀ p, 0 < D p) :
    Continuous (fun x : X => (∫ u : G, N (x, u) ∂μ) / (∫ u : G, D (x, u) ∂μ)) :=
  Continuous.div
    (continuous_integral_compact_param μ N hN)
    (continuous_integral_compact_param μ D hD)
    (fun x => ne_of_gt (pos_integral_of_pos_cont μ (fun u => D (x, u))
      (hD.comp (continuous_const.prodMk continuous_id)) (fun u => hD_pos (x, u))))

private theorem condExpLinkD4_cont (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H) :
    Continuous (condExpLinkD4 L hEven β e H) := by
  haveI : IsProbabilityMeasure (haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) :=
    ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hW_cont := wilsonBoltzmannWeightD4_cont L hEven β
  have hup_c := updateLinkD4_cont L (G := SUNGroup 3) e
  exact continuous_div_integral_compact_param
    (haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))
    (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 =>
      H (updateLinkD4 L p.1 e p.2) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2))
    (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 =>
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2))
    ((hH.comp hup_c).mul (hW_cont.comp hup_c))
    (hW_cont.comp hup_c)
    (fun _ => Real.exp_pos _)

private theorem triHolonomyD4_indep_of_not_mem (L : ℕ) [NeZero L] (hEven : Even L)
    (e : SiteD4 L × Fin 12) (x : SiteD4 L) (t : Fin 96)
    (hnot : edgeInTriD4 L hEven e x t = false)
    (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3))
    (heq : ∀ e' : SiteD4 L × Fin 12, e' ≠ e → ω₁ e' = ω₂ e') :
    triHolonomyD4 L hEven ω₁ x t = triHolonomyD4 L hEven ω₂ x t := by
  have hlink : ∀ (y : SiteD4 L) (k : Fin 24),
      edgeOfRootD4 L hEven y k ≠ e → linkDirD4 L hEven ω₁ y k = linkDirD4 L hEven ω₂ y k := by
    intro y k hne; unfold linkDirD4; unfold edgeOfRootD4 at hne
    by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hne ⊢
    · exact heq _ hne
    · exact congrArg Inv.inv (heq _ hne)
  unfold edgeInTriD4 at hnot
  have hnot' : e ∉ triEdgesD4 L hEven x t := of_decide_eq_false hnot
  unfold triEdgesD4 at hnot'
  unfold triHolonomyD4
  cases htr : tri96 t with
  | mk a bc => cases bc with | mk b c =>
    simp only [htr, Finset.mem_insert, Finset.mem_singleton, not_or] at hnot' ⊢
    rw [hlink x a (Ne.symm hnot'.1),
        hlink (shiftSiteD4 L hEven x a) c (Ne.symm hnot'.2.1),
        hlink x b (Ne.symm hnot'.2.2)]

/-- 3. Single-link Dobrushin tilt inequality (`δ_e(T_e H) = 0`,
       `δ_{e'}(T_e H) ≤ δ_{e'}(H) + β * δ_e(H)` for `e' ∈ nbrLinks16D4`,
       `δ_{e'}(T_e H) ≤ δ_{e'}(H)` otherwise) and exact Fubini tower property for `wilsonCovD4`. -/
theorem d4_single_link_dobrushin_tilt_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ) (hβ : 0 ≤ β)
    (e : SiteD4 L × Fin 12)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H)
    (b : (SiteD4 L × Fin 12) → ℝ) (hb_nn : ∀ v, 0 ≤ b v)
    (hb : ∀ (v : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) :
    (∀ (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₁) -
       condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₂)| = 0) ∧
    (∀ (e' : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₁) -
       condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₂)| ≤
        stepOscD4 L hEven β e b e') ∧
    (∀ (F : GaugeFieldD4 L (SUNGroup 3) → ℝ), Continuous F →
      (∀ (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
        F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂)) →
      wilsonCovD4 L hEven β F (condExpLinkD4 L hEven β e H) =
        wilsonCovD4 L hEven β F H) := by
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hchi_bd : ∀ U : G, |sunChar 3 U| ≤ 1 := fun U => (h265.2.2.1 U).1
  have hW_cont := wilsonBoltzmannWeightD4_cont L hEven β
  have hinc := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
  -- 3a. Self-oscillation vanishes identically
  have hself : ∀ (ω : GaugeFieldD4 L G) (u₁ u₂ : G),
      condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₁) =
        condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₂) := by
    intro ω u₁ u₂
    have hup : ∀ u v : G, updateLinkD4 L (updateLinkD4 L ω e u) e v = updateLinkD4 L ω e v := by
      intro u v; funext e'; unfold updateLinkD4; by_cases h : e' = e <;> simp [h]
    unfold condExpLinkD4; simp_rw [hup]
  have hself_abs : ∀ (ω : GaugeFieldD4 L G) (u₁ u₂ : G),
      |condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₁) -
       condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₂)| = 0 := by
    intro ω u₁ u₂; rw [hself, sub_self, abs_zero]
  -- 3b. Dobrushin single-link tilt bound on e' ≠ e
  have hstep : ∀ (e' : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L G) (u₁ u₂ : G),
      |condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₁) -
       condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₂)| ≤
        stepOscD4 L hEven β e b e' := by
    intro e' ω u₁ u₂
    unfold stepOscD4
    by_cases heq : e' = e
    · subst heq; rw [if_pos rfl, hself_abs]
    · rw [if_neg heq]
      set ω₁ := updateLinkD4 L ω e' u₁
      set ω₂ := updateLinkD4 L ω e' u₂
      have hcomm : ∀ u : G, updateLinkD4 L ω₁ e u = updateLinkD4 L (updateLinkD4 L ω e u) e' u₁ := by
        intro u; funext z
        by_cases h1 : z = e
        · subst h1; dsimp [updateLinkD4, ω₁]; rw [if_pos rfl, if_neg (Ne.symm heq), if_pos rfl]
        · by_cases h2 : z = e'
          · subst h2; dsimp [updateLinkD4, ω₁]; rw [if_neg h1, if_pos rfl, if_pos rfl]
          · dsimp [updateLinkD4, ω₁]; rw [if_neg h1, if_neg h2, if_neg h2, if_neg h1]
      have hcomm2 : ∀ u : G, updateLinkD4 L ω₂ e u = updateLinkD4 L (updateLinkD4 L ω e u) e' u₂ := by
        intro u; funext z
        by_cases h1 : z = e
        · subst h1; dsimp [updateLinkD4, ω₂]; rw [if_pos rfl, if_neg (Ne.symm heq), if_pos rfl]
        · by_cases h2 : z = e'
          · subst h2; dsimp [updateLinkD4, ω₂]; rw [if_neg h1, if_pos rfl, if_pos rfl]
          · dsimp [updateLinkD4, ω₂]; rw [if_neg h1, if_neg h2, if_neg h2, if_neg h1]
      -- Define localized log-ratio f(u) ONLY over triangles containing BOTH e and e'
      -- (triangles NOT containing e factor out identically as exp(const) and cancel in condExpLinkD4!)
      set S_both := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
        edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true)
      let w₂ : G → ℝ := fun u => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u)
      let f : G → ℝ := fun u =>
        β * ((1 / 3 : ℝ) * ∑ p ∈ S_both,
          (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
           sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)))
      let const_diff : ℝ :=
        β * ((1 / 3 : ℝ) * ∑ p ∈ (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
            edgeInTriD4 L hEven e p.1 p.2 = false),
          (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e 1) p.1 p.2) -
           sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2)))
      have hw₂_c : Continuous w₂ := hW_cont.comp ((updateLinkD4_cont L e).comp (Continuous.prodMk continuous_const continuous_id))
      have hw₂_pos : ∀ u : G, 0 < w₂ u := fun u => Real.exp_pos _
      have hw₂_int : Integrable w₂ μG := hw₂_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      have hZ₂_pos : 0 < ∫ u : G, w₂ u ∂μG := by
        obtain ⟨um, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hw₂_c.continuousOn
        have hle := integral_mono (integrable_const (w₂ um)) hw₂_int (fun u => hmin (Set.mem_univ u))
        simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
        exact lt_of_lt_of_le (hw₂_pos um) hle
      have hfac : ∀ u : G,
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) =
            Real.exp const_diff * (Real.exp (f u) * w₂ u) := by
        intro u
        change Real.exp (-(β * wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω₁ e u))) =
          Real.exp const_diff * (Real.exp (f u) * Real.exp (-(β * wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω₂ e u))))
        rw [← mul_assoc, ← Real.exp_add, ← Real.exp_add]; congr 1
        suffices hs : wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω₂ e u) -
            wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω₁ e u) =
            (1 / 3 : ℝ) * ∑ p ∈ (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
                edgeInTriD4 L hEven e p.1 p.2 = false),
              (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e 1) p.1 p.2) -
               sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2)) +
            (1 / 3 : ℝ) * ∑ p ∈ S_both,
              (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
               sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) by
          have heq_rhs : const_diff + f u =
              β * (wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω₂ e u) -
                   wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω₁ e u)) := by
            rw [hs]; dsimp [const_diff, f]; ring
          linarith [heq_rhs]
        unfold wilsonBaseDefectD4
        rw [← mul_sub, ← mul_add]; congr 1
        have hlhs_eq :
            (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) -
            (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t))) =
            ∑ p : SiteD4 L × Fin 96,
              (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
               sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) := by
          rw [← Finset.sum_sub_distrib, Fintype.sum_prod_type]
          refine Finset.sum_congr rfl fun x _ => ?_
          rw [← Finset.sum_sub_distrib]
          exact Finset.sum_congr rfl fun t _ => by ring
        rw [hlhs_eq, Finset.sum_filter, Finset.sum_filter, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun ⟨x, t⟩ _ => ?_
        by_cases he_in : edgeInTriD4 L hEven e x t = true
        · have he_nf : ¬ edgeInTriD4 L hEven e x t = false := by simp [he_in]
          rw [if_neg he_nf, zero_add]
          by_cases he'_in : edgeInTriD4 L hEven e' x t = true
          · rw [if_pos ⟨he_in, he'_in⟩]
          · rw [if_neg (fun h => he'_in h.2)]
            have he'_f : edgeInTriD4 L hEven e' x t = false := Bool.eq_false_iff.mpr he'_in
            have hsame := triHolonomyD4_indep_of_not_mem L hEven e' x t he'_f
              (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₂ e u) fun z hz => by
                rw [hcomm u, hcomm2 u]; unfold updateLinkD4; simp [hz]
            rw [hsame, sub_self]
        · have he_f : edgeInTriD4 L hEven e x t = false := Bool.eq_false_iff.mpr he_in
          rw [if_pos he_f, if_neg (fun h => he_in h.1), add_zero]
          have h1 := triHolonomyD4_indep_of_not_mem L hEven e x t he_f
            (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₁ e 1) fun z hz => by
              unfold updateLinkD4; simp [hz]
          have h2 := triHolonomyD4_indep_of_not_mem L hEven e x t he_f
            (updateLinkD4 L ω₂ e u) (updateLinkD4 L ω₂ e 1) fun z hz => by
              unfold updateLinkD4; simp [hz]
          rw [h1, h2]
      have hf_c : Continuous f := by
        have hlink_c : ∀ y k, Continuous (fun v : G => linkDirD4 L hEven (updateLinkD4 L ω₁ e v) y k) :=
          fun y k => by
            unfold linkDirD4
            have hup : Continuous (fun v : G => updateLinkD4 L ω₁ e v) :=
              (updateLinkD4_cont L (G := G) e).comp (Continuous.prodMk (continuous_const (y := ω₁)) continuous_id)
            by_cases h : k.val < 12
            · simp only [h, ↓reduceDIte]
              let idx : SiteD4 L × Fin 12 := (y, ⟨k.val, h⟩)
              have : Continuous (fun v : G => (updateLinkD4 L ω₁ e v) idx) :=
                (continuous_apply idx).comp hup
              exact this
            · simp only [h, ↓reduceDIte]
              let idx : SiteD4 L × Fin 12 :=
                (shiftSiteD4 L hEven y k, ⟨k.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
                  (by show k.val < 12 + 12; exact k.isLt)⟩)
              have : Continuous (fun v : G => (updateLinkD4 L ω₁ e v idx)⁻¹) :=
                ((continuous_apply idx).comp hup).inv
              exact this
        have hlink_c2 : ∀ y k, Continuous (fun v : G => linkDirD4 L hEven (updateLinkD4 L ω₂ e v) y k) :=
          fun y k => by
            unfold linkDirD4
            have hup : Continuous (fun v : G => updateLinkD4 L ω₂ e v) :=
              (updateLinkD4_cont L (G := G) e).comp (Continuous.prodMk (continuous_const (y := ω₂)) continuous_id)
            by_cases h : k.val < 12
            · simp only [h, ↓reduceDIte]
              let idx : SiteD4 L × Fin 12 := (y, ⟨k.val, h⟩)
              have : Continuous (fun v : G => (updateLinkD4 L ω₂ e v) idx) :=
                (continuous_apply idx).comp hup
              exact this
            · simp only [h, ↓reduceDIte]
              let idx : SiteD4 L × Fin 12 :=
                (shiftSiteD4 L hEven y k, ⟨k.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
                  (by show k.val < 12 + 12; exact k.isLt)⟩)
              have : Continuous (fun v : G => (updateLinkD4 L ω₂ e v idx)⁻¹) :=
                ((continuous_apply idx).comp hup).inv
              exact this
        refine continuous_const.mul (continuous_const.mul (continuous_finsetSum _ fun p _ => ?_))
        exact (h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv)).sub
              (h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c2 _ _).mul (hlink_c2 _ _)).mul (hlink_c2 _ _).inv))
      -- Bound |f u| via triangles containing BOTH e and e'
      have hf_bd_gen : ∀ (A : ℝ),
          (∀ u : G, |f u| ≤ A) → 0 ≤ A →
          |condExpLinkD4 L hEven β e H ω₁ - condExpLinkD4 L hEven β e H ω₂| ≤ b e' + b e * (A / 2) := by
        intro A hfA hAnn
        let h₁ : G → ℝ := fun u => H (updateLinkD4 L ω₁ e u)
        let h₂ : G → ℝ := fun u => H (updateLinkD4 L ω₂ e u)
        have hh₁_c : Continuous h₁ := hH.comp ((updateLinkD4_cont L e).comp (Continuous.prodMk continuous_const continuous_id))
        have hh₂_c : Continuous h₂ := hH.comp ((updateLinkD4_cont L e).comp (Continuous.prodMk continuous_const continuous_id))
        have hh_diff : ∀ u : G, |h₁ u - h₂ u| ≤ b e' := fun u => by
          dsimp [h₁, h₂]; rw [hcomm u, hcomm2 u]; exact hb e' (updateLinkD4 L ω e u) u₁ u₂
        have hh₂_osc : ∀ v₁ v₂ : G, |h₂ v₁ - h₂ v₂| ≤ b e := fun v₁ v₂ => hb e ω₂ v₁ v₂
        let Z₂ := ∫ u : G, w₂ u ∂μG
        let ρ₂ : G → ℝ≥0∞ := fun u => ENNReal.ofReal (w₂ u / Z₂)
        let ν : Measure G := μG.withDensity ρ₂
        haveI : IsProbabilityMeasure ν := by
          refine ⟨?_⟩
          rw [withDensity_apply _ MeasurableSet.univ, setLIntegral_univ]
          rw [← ofReal_integral_eq_lintegral_ofReal (hw₂_int.div_const Z₂)
            (Filter.Eventually.of_forall fun u => div_nonneg (le_of_lt (hw₂_pos u)) (le_of_lt hZ₂_pos))]
          rw [integral_div, div_self (ne_of_gt hZ₂_pos), ENNReal.ofReal_one]
        have hν_int : ∀ (φ : G → ℝ), Continuous φ →
            ∫ u : G, φ u ∂ν = (∫ u : G, φ u * w₂ u ∂μG) / Z₂ := by
          intro φ hφ
          rw [integral_withDensity_eq_integral_toReal_smul
            ((hw₂_c.div_const Z₂).measurable.ennreal_ofReal)
            (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
          have hsimp : ∀ u : G, (ρ₂ u).toReal • φ u = φ u * w₂ u / Z₂ := fun u => by
            change (ENNReal.ofReal (w₂ u / Z₂)).toReal * φ u = φ u * w₂ u / Z₂
            rw [ENNReal.toReal_ofReal (div_nonneg (le_of_lt (hw₂_pos u)) (le_of_lt hZ₂_pos))]
            ring
          calc ∫ u : G, (ρ₂ u).toReal • φ u ∂μG
              = ∫ u : G, φ u * w₂ u / Z₂ ∂μG :=
                integral_congr_ae (Filter.Eventually.of_forall hsimp)
            _ = (∫ u : G, φ u * w₂ u ∂μG) / Z₂ := integral_div Z₂ _
        have hterm1 : |condExpLinkD4 L hEven β e H ω₁ -
            (∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν)| ≤ b e' := by
          have hlhs1 : condExpLinkD4 L hEven β e H ω₁ =
              (∫ u : G, h₁ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν) := by
            have hnum_eq :
                (∫ u : G, H (updateLinkD4 L ω₁ e u) *
                    wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
                Real.exp const_diff * ∫ u : G, (h₁ u * Real.exp (f u)) * w₂ u ∂μG := by
              rw [← integral_const_mul]
              refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
              have hf := hfac u; dsimp [h₁] at hf ⊢; rw [hf]; ring
            have hden_eq :
                (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
                Real.exp const_diff * ∫ u : G, Real.exp (f u) * w₂ u ∂μG := by
              rw [← integral_const_mul]
              refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
              have hf := hfac u; dsimp at hf ⊢; rw [hf]
            change (∫ u : G, H (updateLinkD4 L ω₁ e u) *
                wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) /
              (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) = _
            rw [hnum_eq, hden_eq,
                mul_div_mul_left _ _ (ne_of_gt (Real.exp_pos const_diff)),
                hν_int (fun u => h₁ u * Real.exp (f u)) (hh₁_c.mul (Real.continuous_exp.comp hf_c)),
                hν_int (fun u => Real.exp (f u)) (Real.continuous_exp.comp hf_c),
                div_div_div_cancel_right₀ (ne_of_gt hZ₂_pos)]
          rw [hlhs1]
          have hp_pos : 0 < ∫ u : G, Real.exp (f u) ∂ν :=
            (dobrushin_tv_bound_tanh_and_linear ν f hf_c A hAnn hfA).1
          rw [← sub_div, abs_div, abs_of_pos hp_pos, div_le_iff₀ hp_pos]
          have hsub_int : (∫ u : G, h₁ u * Real.exp (f u) ∂ν) - (∫ u : G, h₂ u * Real.exp (f u) ∂ν) =
              ∫ u : G, (h₁ u * Real.exp (f u) - h₂ u * Real.exp (f u)) ∂ν :=
            (integral_sub
              (f := fun u : G => h₁ u * Real.exp (f u)) (g := fun u : G => h₂ u * Real.exp (f u))
              ((hh₁_c.mul (Real.continuous_exp.comp hf_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              ((hh₂_c.mul (Real.continuous_exp.comp hf_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))).symm
          rw [hsub_int]
          calc |∫ u : G, (h₁ u * Real.exp (f u) - h₂ u * Real.exp (f u)) ∂ν|
              ≤ ∫ u : G, |h₁ u * Real.exp (f u) - h₂ u * Real.exp (f u)| ∂ν := abs_integral_le_integral_abs
            _ ≤ ∫ u : G, b e' * Real.exp (f u) ∂ν := by
                refine integral_mono
                  (((hh₁_c.mul (Real.continuous_exp.comp hf_c)).sub (hh₂_c.mul (Real.continuous_exp.comp hf_c))).abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                  (((Real.continuous_exp.comp hf_c).const_mul (b e')).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                  fun u => by
                    rw [show h₁ u * Real.exp (f u) - h₂ u * Real.exp (f u) = (h₁ u - h₂ u) * Real.exp (f u) by ring,
                        abs_mul, abs_of_pos (Real.exp_pos _)]
                    exact mul_le_mul_of_nonneg_right (hh_diff u) (le_of_lt (Real.exp_pos _))
            _ = b e' * ∫ u : G, Real.exp (f u) ∂ν := integral_const_mul _ _
        have hterm2 : |(∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν) -
            condExpLinkD4 L hEven β e H ω₂| ≤ b e * (A / 2) := by
          have h2eq : condExpLinkD4 L hEven β e H ω₂ = ∫ u : G, h₂ u ∂ν := by
            unfold condExpLinkD4; exact (hν_int h₂ hh₂_c).symm
          rw [h2eq]
          exact dobrushin_tilt_expect_diff_le ν h₂ hh₂_c (b e) (hb_nn e) hh₂_osc f hf_c A hAnn hfA
        calc |condExpLinkD4 L hEven β e H ω₁ - condExpLinkD4 L hEven β e H ω₂|
            = |(condExpLinkD4 L hEven β e H ω₁ - (∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν)) +
               ((∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν) - condExpLinkD4 L hEven β e H ω₂)| := by ring_nf
          _ ≤ |condExpLinkD4 L hEven β e H ω₁ - (∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν)| +
              |(∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν) - condExpLinkD4 L hEven β e H ω₂| :=
              abs_add_le _ _
          _ ≤ b e' + b e * (A / 2) := add_le_add hterm1 hterm2
      by_cases hnbr : e' ∈ nbrLinks16D4 L hEven e
      · rw [if_pos hnbr]
        have hf2b : ∀ u : G, |f u| ≤ 2 * β := by
          intro u; dsimp [f]
          rw [abs_mul, abs_of_nonneg hβ, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 3)]
          have hsc : S_both.card ≤ 3 := hinc.2.2.2.2.2.2 e' heq
          have hsb : |∑ p ∈ S_both, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))| ≤ 6 := by
            calc _ ≤ ∑ p ∈ S_both, |sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                      sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)| :=
                    Finset.abs_sum_le_sum_abs _ _
              _ ≤ ∑ _p ∈ S_both, (2 : ℝ) := Finset.sum_le_sum fun p _ => by
                    calc _ ≤ |sunChar 3 _| + |sunChar 3 _| := abs_sub _ _
                      _ ≤ 1 + 1 := add_le_add (hchi_bd _) (hchi_bd _)
                      _ = 2 := by norm_num
              _ = (S_both.card : ℝ) * 2 := by simp
              _ ≤ 3 * 2 := mul_le_mul_of_nonneg_right (by exact_mod_cast hsc) (by norm_num)
              _ = 6 := by norm_num
          nlinarith
        have := hf_bd_gen (2 * β) hf2b (by linarith)
        nlinarith
      · rw [if_neg hnbr]
        have hf0 : ∀ u : G, |f u| ≤ 0 := by
          intro u; dsimp [f]
          have hempty : S_both = ∅ := by
            rw [Finset.eq_empty_iff_forall_notMem]
            intro ⟨x, t⟩ hp
            simp only [S_both, Finset.mem_filter, Finset.mem_univ, true_and] at hp
            exact hnbr (hinc.2.2.2.2.2.1 x t e' hp.1 hp.2 heq)
          rw [hempty]; simp
        have := hf_bd_gen 0 hf0 (le_refl 0)
        linarith
  -- 3c. Exact Fubini tower property: wilsonCovD4 F (T_e H) = wilsonCovD4 F H when F indep of e
  have htower : ∀ (F : GaugeFieldD4 L G → ℝ), Continuous F →
      (∀ (ω : GaugeFieldD4 L G) (u₁ u₂ : G),
        F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂)) →
      wilsonCovD4 L hEven β F (condExpLinkD4 L hEven β e H) =
        wilsonCovD4 L hEven β F H := by
    intro F hF hFindep
    let ER := { e' : SiteD4 L × Fin 12 // e' ≠ e }
    let splitE : GaugeFieldD4 L G ≃ₜ* (G × (ER → G)) :=
      { toFun := fun ω => (ω e, fun r => ω r.1)
        invFun := fun p e' => if h : e' = e then p.1 else p.2 ⟨e', h⟩
        left_inv := fun ω => by funext e'; by_cases h : e' = e <;> simp [h]
        right_inv := fun ⟨u, r⟩ => Prod.ext (by simp) (funext fun r' => by simp [r'.2])
        map_mul' := fun _ _ => rfl
        continuous_toFun := Continuous.prodMk (continuous_apply e) (continuous_pi fun _ => continuous_apply _)
        continuous_invFun := continuous_pi fun e' => by
          by_cases h : e' = e
          · simp only [h, ↓reduceDIte]; exact continuous_fst
          · simp only [h, ↓reduceDIte]; exact (continuous_apply _).comp continuous_snd }
    have hsc : Continuous (⇑splitE.symm : G × (ER → G) → GaugeFieldD4 L G) := splitE.symm.continuous
    let μR : Measure (ER → G) := haarMeasure (⊤ : PositiveCompacts (ER → G))
    haveI : IsProbabilityMeasure μR := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
    haveI : IsProbabilityMeasure (Measure.map (⇑splitE.symm) (μG.prod μR)) :=
      ⟨by rw [Measure.map_apply hsc.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
    haveI : IsMulLeftInvariant (Measure.map (⇑splitE.symm) (μG.prod μR)) := by
      refine ⟨fun g => ?_⟩
      have hm : MeasurePreserving (fun p : G × (ER → G) => ((splitE g).1 * p.1, (splitE g).2 * p.2))
          (μG.prod μR) (μG.prod μR) :=
        (measurePreserving_mul_left μG (splitE g).1).prod (measurePreserving_mul_left μR (splitE g).2)
      ext s hs
      rw [Measure.map_apply (continuous_const_mul g).measurable hs,
          Measure.map_apply hsc.measurable ((continuous_const_mul g).measurable hs),
          Measure.map_apply hsc.measurable hs]
      have hpre : (⇑splitE.symm) ⁻¹' ((fun x => g * x) ⁻¹' s) =
          (fun p => ((splitE g).1 * p.1, (splitE g).2 * p.2)) ⁻¹' ((⇑splitE.symm) ⁻¹' s) := by
        ext p; simp only [Set.mem_preimage]
        change g * splitE.symm p ∈ s ↔ splitE.symm (splitE g * p) ∈ s
        rw [map_mul, splitE.symm_apply_apply]
      rw [hpre, hm.measure_preimage (hsc.measurable hs).nullMeasurableSet]
    have hmap : Measure.map (⇑splitE.symm) (μG.prod μR) = wilsonHaarD4 L G :=
      haar_eq_of_prob_leftInv (Measure.map (⇑splitE.symm) (μG.prod μR))
    have hupd_symm : ∀ (u v : G) (r : ER → G),
        updateLinkD4 L (splitE.symm (u, r)) e v = splitE.symm (v, r) := by
      intro u v r; funext e'; unfold updateLinkD4
      by_cases h : e' = e
      · subst h; rw [if_pos rfl]; change v = if h' : e' = e' then v else r ⟨e', h'⟩; rw [dif_pos rfl]
      · rw [if_neg h]; change (if h' : e' = e then u else r ⟨e', h'⟩) = (if h' : e' = e then v else r ⟨e', h'⟩)
        rw [dif_neg h, dif_neg h]
    have hmarg : ∀ (Φ : GaugeFieldD4 L G → ℝ), Continuous Φ →
        (∀ (ω : GaugeFieldD4 L G) (u₁ u₂ : G), Φ (updateLinkD4 L ω e u₁) = Φ (updateLinkD4 L ω e u₂)) →
        ∫ ω : GaugeFieldD4 L G, Φ ω * condExpLinkD4 L hEven β e H ω *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G) =
        ∫ ω : GaugeFieldD4 L G, Φ ω * H ω *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G) := by
      intro Φ hΦ hΦind
      have hTE_c := condExpLinkD4_cont L hEven β e H hH
      have hmap_eq : ∀ (Ψ : GaugeFieldD4 L G → ℝ), Continuous Ψ →
          ∫ ω : GaugeFieldD4 L G, Ψ ω ∂(wilsonHaarD4 L G) =
          ∫ p : G × (ER → G), Ψ (splitE.symm p) ∂(μG.prod μR) := by
        intro Ψ hΨ
        rw [← hmap, integral_map hsc.measurable.aemeasurable hΨ.aestronglyMeasurable]
      have hl := hmap_eq (fun ω => Φ ω * condExpLinkD4 L hEven β e H ω *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) ((hΦ.mul hTE_c).mul hW_cont)
      have hr := hmap_eq (fun ω => Φ ω * H ω *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) ((hΦ.mul hH).mul hW_cont)
      rw [hl, hr]
      have hInt1 : Integrable (fun p : G × (ER → G) =>
          (Φ (splitE.symm p) * condExpLinkD4 L hEven β e H (splitE.symm p)) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitE.symm p)) (μG.prod μR) :=
        (((hΦ.mul hTE_c).mul hW_cont).comp hsc).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      have hInt2 : Integrable (fun p : G × (ER → G) =>
          (Φ (splitE.symm p) * H (splitE.symm p)) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitE.symm p)) (μG.prod μR) :=
        (((hΦ.mul hH).mul hW_cont).comp hsc).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      rw [integral_prod_symm _ hInt1, integral_prod_symm _ hInt2]
      refine integral_congr_ae (Filter.Eventually.of_forall fun r => ?_)
      have hΦ_const : ∀ u : G, Φ (splitE.symm (u, r)) = Φ (splitE.symm (1, r)) := fun u => by
        have := hΦind (splitE.symm (1, r)) u 1
        rwa [hupd_symm, hupd_symm] at this
      have hTE_const : ∀ u : G, condExpLinkD4 L hEven β e H (splitE.symm (u, r)) =
          (∫ v : G, H (splitE.symm (v, r)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitE.symm (v, r)) ∂μG) /
          (∫ v : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitE.symm (v, r)) ∂μG) := by
        intro u; unfold condExpLinkD4
        have hn : (∫ v : G, H (updateLinkD4 L (splitE.symm (u, r)) e v) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (splitE.symm (u, r)) e v) ∂μG) =
            ∫ v : G, H (splitE.symm (v, r)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitE.symm (v, r)) ∂μG :=
          integral_congr_ae (Filter.Eventually.of_forall fun v =>
            congrArg (fun ω => H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) (hupd_symm u v r))
        have hd : (∫ v : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (splitE.symm (u, r)) e v) ∂μG) =
            ∫ v : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitE.symm (v, r)) ∂μG :=
          integral_congr_ae (Filter.Eventually.of_forall fun v =>
            congrArg (fun ω => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) (hupd_symm u v r))
        change (∫ v : G, H (updateLinkD4 L (splitE.symm (u, r)) e v) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (splitE.symm (u, r)) e v) ∂μG) /
          (∫ v : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (splitE.symm (u, r)) e v) ∂μG) = _
        rw [hn, hd]
      simp_rw [hΦ_const, hTE_const, integral_const_mul]
      set Z_r := ∫ v : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitE.symm (v, r)) ∂μG
      have hZr_pos : 0 < Z_r := pos_integral_of_pos_cont μG
        (fun v : G => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (splitE.symm (v, r)))
        (hW_cont.comp (hsc.comp (continuous_id.prodMk continuous_const)))
        (fun _ => Real.exp_pos _)
      rw [mul_assoc, div_mul_cancel₀ _ (ne_of_gt hZr_pos), ← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun v => by ring)
    have hE_eq : wilsonExpectD4 L hEven β (condExpLinkD4 L hEven β e H) = wilsonExpectD4 L hEven β H := by
      unfold wilsonExpectD4; congr 1
      have := hmarg (fun _ => 1) continuous_const (fun _ _ _ => rfl)
      simpa using this
    unfold wilsonCovD4
    have hE_eq' : wilsonExpectD4 L hEven β (condExpLinkD4 L hEven β e H) = wilsonExpectD4 L hEven β H := hE_eq
    rw [hE_eq']
    have h1 := hmarg (fun ω => F ω - wilsonExpectD4 L hEven β F) (hF.sub continuous_const)
      (fun ω u₁ u₂ => by rw [hFindep ω u₁ u₂])
    have hsub1 : ∫ ω : GaugeFieldD4 L G,
        (F ω - wilsonExpectD4 L hEven β F) * (condExpLinkD4 L hEven β e H ω - wilsonExpectD4 L hEven β H) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G) =
        (∫ ω : GaugeFieldD4 L G,
          (F ω - wilsonExpectD4 L hEven β F) * condExpLinkD4 L hEven β e H ω *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G)) -
        (∫ ω : GaugeFieldD4 L G,
          (F ω - wilsonExpectD4 L hEven β F) * wilsonExpectD4 L hEven β H *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G)) := by
      rw [← integral_sub
        (f := fun ω => (F ω - wilsonExpectD4 L hEven β F) * condExpLinkD4 L hEven β e H ω *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
        (g := fun ω => (F ω - wilsonExpectD4 L hEven β F) * wilsonExpectD4 L hEven β H *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
        ((((hF.sub continuous_const).mul (condExpLinkD4_cont L hEven β e H hH)).mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
        ((((hF.sub continuous_const).mul continuous_const).mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
      refine integral_congr_ae (Filter.Eventually.of_forall fun ω => by ring)
    have hsub2 : ∫ ω : GaugeFieldD4 L G,
        (F ω - wilsonExpectD4 L hEven β F) * (H ω - wilsonExpectD4 L hEven β H) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G) =
        (∫ ω : GaugeFieldD4 L G,
          (F ω - wilsonExpectD4 L hEven β F) * H ω *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G)) -
        (∫ ω : GaugeFieldD4 L G,
          (F ω - wilsonExpectD4 L hEven β F) * wilsonExpectD4 L hEven β H *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G)) := by
      rw [← integral_sub
        (f := fun ω => (F ω - wilsonExpectD4 L hEven β F) * H ω *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
        (g := fun ω => (F ω - wilsonExpectD4 L hEven β F) * wilsonExpectD4 L hEven β H *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
        ((((hF.sub continuous_const).mul hH).mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
        ((((hF.sub continuous_const).mul continuous_const).mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
      refine integral_congr_ae (Filter.Eventually.of_forall fun ω => by ring)
    change (∫ ω : GaugeFieldD4 L G,
        (F ω - wilsonExpectD4 L hEven β F) * (condExpLinkD4 L hEven β e H ω - wilsonExpectD4 L hEven β H) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G)) /
        wilsonPartitionD4 L hEven G (sunChar 3) β =
      (∫ ω : GaugeFieldD4 L G,
        (F ω - wilsonExpectD4 L hEven β F) * (H ω - wilsonExpectD4 L hEven β H) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L G)) /
        wilsonPartitionD4 L hEven G (sunChar 3) β
    rw [hsub1, hsub2, h1]
  exact ⟨hself_abs, hstep, htower⟩

/-! ## 6. Theorem 4: Weighted Oscillation Invariant & Sequential Sweep Contraction -/

/-- Exact telescoping bound on `|H ω₁ - H ω₂|` in terms of single-link oscillations over a list. -/
private theorem diff_le_sum_osc_of_support (L : ℕ) {G : Type*}
    (H : GaugeFieldD4 L G → ℝ) (b : (SiteD4 L × Fin 12) → ℝ)
    (hb : ∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v)
    (es : List (SiteD4 L × Fin 12)) (ω₁ ω₂ : GaugeFieldD4 L G)
    (hagree : ∀ e', e' ∉ es → ω₁ e' = ω₂ e') :
    |H ω₁ - H ω₂| ≤ (es.map b).sum := by
  induction es generalizing ω₁ with
  | nil =>
    have heq : ω₁ = ω₂ := funext fun e' => hagree e' (by simp)
    rw [heq, sub_self, abs_zero]; simp
  | cons e rest ih =>
    let ω' := updateLinkD4 L ω₁ e (ω₂ e)
    have h1 : |H ω₁ - H ω'| ≤ b e := by
      have : ω₁ = updateLinkD4 L ω₁ e (ω₁ e) := by funext z; unfold updateLinkD4; by_cases h : z = e <;> simp [h]
      conv_lhs => rw [this]
      exact hb e ω₁ (ω₁ e) (ω₂ e)
    have h2 : |H ω' - H ω₂| ≤ (rest.map b).sum := ih ω' fun e' he' => by
      unfold ω' updateLinkD4
      by_cases h : e' = e
      · simp [h]
      · simp only [h, ↓reduceIte]; exact hagree e' (by simp [h, he'])
    simp only [List.map_cons, List.sum_cons]
    calc |H ω₁ - H ω₂| = |(H ω₁ - H ω') + (H ω' - H ω₂)| := by ring_nf
      _ ≤ |H ω₁ - H ω'| + |H ω' - H ω₂| := abs_add_le _ _
      _ ≤ b e + (rest.map b).sum := add_le_add h1 h2

/-- Popoviciu + Cauchy–Schwarz bound: `|wilsonCovD4 F H| ≤ (1/4) * osc_F * osc_H`. -/
private theorem wilsonCovD4_le_quarter_osc (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (oscF oscH : ℝ) (hoscF_nn : 0 ≤ oscF) (hoscH_nn : 0 ≤ oscH)
    (hoscF : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ oscF)
    (hoscH : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ oscH) :
    |wilsonCovD4 L hEven β F H| ≤ (1 / 4 : ℝ) * oscF * oscH := by
  let G := SUNGroup 3
  have hW_cont := wilsonBoltzmannWeightD4_cont L hEven β
  have hZ_pos : 0 < wilsonPartitionD4 L hEven G (sunChar 3) β := by
    obtain ⟨ωm, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hW_cont.continuousOn
    unfold wilsonPartitionD4
    have hle := integral_mono
      (f := fun _ : GaugeFieldD4 L G => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ωm)
      (g := wilsonBoltzmannWeightD4 L hEven (sunChar 3) β)
      (μ := wilsonHaarD4 L G)
      (integrable_const _)
      (hW_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      (fun ω => hmin (Set.mem_univ ω))
    simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
    exact lt_of_lt_of_le (Real.exp_pos _) hle
  let Z := wilsonPartitionD4 L hEven G (sunChar 3) β
  let μ : Measure (GaugeFieldD4 L G) :=
    (wilsonHaarD4 L G).withDensity (fun ω => ENNReal.ofReal (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω / Z))
  haveI : IsProbabilityMeasure μ := by
    refine ⟨?_⟩
    rw [withDensity_apply _ MeasurableSet.univ, setLIntegral_univ]
    rw [← ofReal_integral_eq_lintegral_ofReal
      ((hW_cont.div_const Z).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      (Filter.Eventually.of_forall fun ω => div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hZ_pos))]
    rw [integral_div]
    change ENNReal.ofReal (Z / Z) = 1
    rw [div_self (ne_of_gt hZ_pos), ENNReal.ofReal_one]
  have hE : ∀ φ : GaugeFieldD4 L G → ℝ, Continuous φ → wilsonExpectD4 L hEven β φ = ∫ ω, φ ω ∂μ := by
    intro φ hφ; unfold wilsonExpectD4
    rw [integral_withDensity_eq_integral_toReal_smul
      ((hW_cont.div_const Z).measurable.ennreal_ofReal)
      (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
    have hsimp : ∀ ω, (ENNReal.ofReal (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω / Z)).toReal • φ ω =
        φ ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω / Z := fun ω => by
      have hnn : 0 ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω / Z :=
        div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hZ_pos)
      rw [ENNReal.toReal_ofReal hnn, smul_eq_mul]; ring
    rw [integral_congr_ae (Filter.Eventually.of_forall hsimp), integral_div]
  have hpop : ∀ (φ : GaugeFieldD4 L G → ℝ), Continuous φ → ∀ (osc : ℝ), 0 ≤ osc →
      (∀ ω₁ ω₂, |φ ω₁ - φ ω₂| ≤ osc) →
      ∫ ω, (φ ω - ∫ ω', φ ω' ∂μ) ^ 2 ∂μ ≤ (osc / 2) ^ 2 := by
    intro φ hφ osc hosc_nn hosc
    obtain ⟨ωmax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hφ.continuousOn
    obtain ⟨ωmin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hφ.continuousOn
    set mid := (φ ωmax + φ ωmin) / 2
    set m := ∫ ω', φ ω' ∂μ
    have hvar : ∫ ω, (φ ω - m) ^ 2 ∂μ ≤ ∫ ω, (φ ω - mid) ^ 2 ∂μ := by
      have h1 : ∀ ω, (φ ω - mid) ^ 2 = (φ ω - m) ^ 2 + 2 * (m - mid) * (φ ω - m) + (m - mid) ^ 2 := by
        intro ω; ring
      have hzero : ∫ ω, (φ ω - m) ∂μ = 0 := by
        rw [integral_sub (hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) (integrable_const m)]
        simp [m, Measure.real, measure_univ]
      have hRHS : ∫ ω, (φ ω - mid) ^ 2 ∂μ = ∫ ω, (φ ω - m) ^ 2 ∂μ + (m - mid) ^ 2 := by
        calc ∫ ω, (φ ω - mid) ^ 2 ∂μ
            = ∫ ω, ((φ ω - m) ^ 2 + 2 * (m - mid) * (φ ω - m)) + (m - mid) ^ 2 ∂μ :=
              integral_congr_ae (Filter.Eventually.of_forall h1)
          _ = (∫ ω, ((φ ω - m) ^ 2 + 2 * (m - mid) * (φ ω - m)) ∂μ) + ∫ _ω, (m - mid) ^ 2 ∂μ :=
              integral_add
                ((((hφ.sub continuous_const).pow 2).add (continuous_const.mul (hφ.sub continuous_const))).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (integrable_const _)
          _ = ((∫ ω, (φ ω - m) ^ 2 ∂μ) + ∫ ω, 2 * (m - mid) * (φ ω - m) ∂μ) + (m - mid) ^ 2 := by
              rw [integral_add
                (f := fun ω => (φ ω - m) ^ 2)
                (g := fun ω => 2 * (m - mid) * (φ ω - m))
                (((hφ.sub continuous_const).pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                ((continuous_const.mul (hφ.sub continuous_const)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
              simp [Measure.real, measure_univ]
          _ = ∫ ω, (φ ω - m) ^ 2 ∂μ + (m - mid) ^ 2 := by
              rw [integral_const_mul, hzero, mul_zero, add_zero]
      rw [hRHS]; linarith [sq_nonneg (m - mid)]
    refine le_trans hvar ?_
    have hbd : ∀ ω, (φ ω - mid) ^ 2 ≤ (osc / 2) ^ 2 := fun ω => by
      have hhi : φ ω ≤ φ ωmax := hmax (Set.mem_univ ω)
      have hlo : φ ωmin ≤ φ ω := hmin (Set.mem_univ ω)
      have hspan : φ ωmax - φ ωmin ≤ osc := le_trans (le_abs_self _) (hosc ωmax ωmin)
      have hlo_mid : -(osc / 2) ≤ φ ω - mid := by dsimp [mid]; linarith
      have hhi_mid : φ ω - mid ≤ osc / 2 := by dsimp [mid]; linarith
      have habs : |φ ω - mid| ≤ osc / 2 := abs_le.mpr ⟨hlo_mid, hhi_mid⟩
      rw [← sq_abs]; exact pow_le_pow_left₀ (abs_nonneg _) habs 2
    have hle := integral_mono (μ := μ)
      (((hφ.sub continuous_const).pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      (integrable_const ((osc / 2) ^ 2)) hbd
    simpa [Measure.real, measure_univ] using hle
  have hcov_eq : wilsonCovD4 L hEven β F H = ∫ ω, (F ω - ∫ ω', F ω' ∂μ) * (H ω - ∫ ω', H ω' ∂μ) ∂μ := by
    unfold wilsonCovD4; rw [hE F hF, hE H hH]
    exact hE _ ((hF.sub continuous_const).mul (hH.sub continuous_const))
  rw [hcov_eq]
  set f0 : GaugeFieldD4 L G → ℝ := fun ω => F ω - ∫ ω', F ω' ∂μ
  set h0 : GaugeFieldD4 L G → ℝ := fun ω => H ω - ∫ ω', H ω' ∂μ
  have hVF := hpop F hF oscF hoscF_nn hoscF
  have hVH := hpop H hH oscH hoscH_nn hoscH
  -- Elementary AM-GM proof of |∫ f0 h0| ≤ (1/4) oscF oscH (zero L² API needed!)
  by_cases hF0 : oscF = 0
  · subst hF0
    have hF_const : ∀ ω, f0 ω = 0 := fun ω => by
      have hconst : ∀ ω', F ω' = F ω := fun ω' => sub_eq_zero.mp (abs_nonpos_iff.mp (hoscF ω' ω))
      change F ω - ∫ ω', F ω' ∂μ = 0
      rw [integral_congr_ae (Filter.Eventually.of_forall hconst)]
      simp [Measure.real, measure_univ]
    rw [integral_congr_ae (Filter.Eventually.of_forall fun ω => by
      change f0 ω * h0 ω = 0; rw [hF_const ω, zero_mul])]
    simp
  · by_cases hH0 : oscH = 0
    · subst hH0
      have hH_const : ∀ ω, h0 ω = 0 := fun ω => by
        have hconst : ∀ ω', H ω' = H ω := fun ω' => sub_eq_zero.mp (abs_nonpos_iff.mp (hoscH ω' ω))
        change H ω - ∫ ω', H ω' ∂μ = 0
        rw [integral_congr_ae (Filter.Eventually.of_forall hconst)]
        simp [Measure.real, measure_univ]
      rw [integral_congr_ae (Filter.Eventually.of_forall fun ω => by
        change f0 ω * h0 ω = 0; rw [hH_const ω, mul_zero])]
      simp
    · have hFp : 0 < oscF := lt_of_le_of_ne hoscF_nn (Ne.symm hF0)
      have hHp : 0 < oscH := lt_of_le_of_ne hoscH_nn (Ne.symm hH0)
      have hFn : oscF ≠ 0 := ne_of_gt hFp
      have hHn : oscH ≠ 0 := ne_of_gt hHp
      have hamgm : ∀ ω, |f0 ω * h0 ω| ≤ (1 / 2 : ℝ) * ((oscH / oscF) * f0 ω ^ 2 + (oscF / oscH) * h0 ω ^ 2) := by
        intro ω; rw [abs_mul]
        have hsq : 0 ≤ (oscH * |f0 ω| - oscF * |h0 ω|) ^ 2 := sq_nonneg _
        have h1 : 2 * oscF * oscH * (|f0 ω| * |h0 ω|) ≤ oscH ^ 2 * f0 ω ^ 2 + oscF ^ 2 * h0 ω ^ 2 := by
          rw [← sq_abs (f0 ω), ← sq_abs (h0 ω)]; nlinarith
        have h2 : (1 / 2 : ℝ) * ((oscH / oscF) * f0 ω ^ 2 + (oscF / oscH) * h0 ω ^ 2) =
            (oscH ^ 2 * f0 ω ^ 2 + oscF ^ 2 * h0 ω ^ 2) / (2 * oscF * oscH) := by
          have ha : oscH / oscF = (oscH * oscH) / (oscF * oscH) := (mul_div_mul_right oscH oscF hHn).symm
          have hb : oscF / oscH = (oscF * oscF) / (oscF * oscH) := (mul_div_mul_left oscF oscH hFn).symm
          rw [ha, hb]; ring
        rw [h2, le_div_iff₀ (by positivity : 0 < 2 * oscF * oscH)]; linarith
      have hf0_c : Continuous f0 := hF.sub continuous_const
      have hh0_c : Continuous h0 := hH.sub continuous_const
      calc |∫ ω, f0 ω * h0 ω ∂μ|
          ≤ ∫ ω, |f0 ω * h0 ω| ∂μ := abs_integral_le_integral_abs
        _ ≤ ∫ ω, (1 / 2 : ℝ) * ((oscH / oscF) * f0 ω ^ 2 + (oscF / oscH) * h0 ω ^ 2) ∂μ :=
            integral_mono ((hf0_c.mul hh0_c).abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              ((continuous_const.mul ((continuous_const.mul (hf0_c.pow 2)).add (continuous_const.mul (hh0_c.pow 2)))).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              hamgm
        _ = (1 / 2 : ℝ) * ((oscH / oscF) * ∫ ω, f0 ω ^ 2 ∂μ + (oscF / oscH) * ∫ ω, h0 ω ^ 2 ∂μ) := by
            rw [integral_const_mul]
            congr 1
            rw [integral_add
                  (f := fun ω => (oscH / oscF) * f0 ω ^ 2)
                  (g := fun ω => (oscF / oscH) * h0 ω ^ 2)
                  ((continuous_const.mul (hf0_c.pow 2)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                  ((continuous_const.mul (hh0_c.pow 2)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)),
                integral_const_mul, integral_const_mul]
        _ ≤ (1 / 2 : ℝ) * ((oscH / oscF) * (oscF / 2) ^ 2 + (oscF / oscH) * (oscH / 2) ^ 2) := by
            exact mul_le_mul_of_nonneg_left
              (add_le_add (mul_le_mul_of_nonneg_left hVF (by positivity))
                          (mul_le_mul_of_nonneg_left hVH (by positivity))) (by norm_num)
        _ = (1 / 4 : ℝ) * oscF * oscH := by
            have h1 : (oscH / oscF) * (oscF / 2) ^ 2 = oscF * oscH / 4 := by
              rw [show (oscH / oscF) * (oscF / 2) ^ 2 = (oscH * oscF / 4) * (oscF / oscF) by ring, div_self hFn, mul_one]; ring
            have h2 : (oscF / oscH) * (oscH / 2) ^ 2 = oscF * oscH / 4 := by
              rw [show (oscF / oscH) * (oscH / 2) ^ 2 = (oscF * oscH / 4) * (oscH / oscH) by ring, div_self hHn, mul_one]
            rw [h1, h2]; ring

/-- 4. Unconditional 4D `D₄` Dobrushin uniform-in-`L` exponential clustering for ALL `0 ≤ β < 1/16`,
       `Even L ∧ 4 ≤ L`, and continuous local observables `F, G` supported on `S_F, S_G`. -/
theorem d4_dobrushin_uniform_exp_clustering_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 16 : ℝ))
    (S_F S_G : Finset (SiteD4 L × Fin 12))
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (hF_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ S_F, ω₁ e = ω₂ e) → F ω₁ = F ω₂)
    (hH_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ S_G, ω₁ e = ω₂ e) → H ω₁ = H ω₂)
    (oscF : ℝ) (hoscF_nn : 0 ≤ oscF) (hoscF : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ oscF)
    (b0 : (SiteD4 L × Fin 12) → ℝ) (hb0_nn : ∀ v, 0 ≤ b0 v)
    (hb0_supp : ∀ v, v ∉ S_G → b0 v = 0)
    (hb0 : ∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b0 v)
    (t₀ : ℕ) (ht₀ : t₀ < L) (d_F d_G : ℕ)
    (hdF : ∀ u ∈ S_F, d_F ≤ torusTimeDist L u.1.1.1.val t₀)
    (hdG : ∀ v ∈ S_G, torusTimeDist L v.1.1.1.val t₀ ≤ d_G) :
    |wilsonCovD4 L hEven β F H| ≤
      (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * (16 * β) ^ (d_F - d_G) := by
  have hα_nn : 0 ≤ 16 * β := by linarith
  have hα_lt1 : 16 * β < 1 := by linarith
  set α := 16 * β
  have hinc := fun e => d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
  have hstep_nn : ∀ e b, (∀ v, 0 ≤ b v) → ∀ v, 0 ≤ stepOscD4 L hEven β e b v := by
    intro e b hb v; unfold stepOscD4; split_ifs
    · exact le_refl 0
    · exact add_nonneg (hb v) (mul_nonneg hβ0 (hb e))
    · exact hb v
  -- Weighted oscillation monotonicity under stepOscD4
  have hΦ_mono : ∀ (ρ : ℝ), 1 ≤ ρ → ρ * α ≤ 1 →
      ∀ (e : SiteD4 L × Fin 12) (b : (SiteD4 L × Fin 12) → ℝ), (∀ v, 0 ≤ b v) →
      (∑ v : SiteD4 L × Fin 12, ρ ^ torusTimeDist L v.1.1.1.val t₀ * stepOscD4 L hEven β e b v) ≤
      (∑ v : SiteD4 L × Fin 12, ρ ^ torusTimeDist L v.1.1.1.val t₀ * b v) := by
    intro ρ hρ1 hρα e b hb
    set w : (SiteD4 L × Fin 12) → ℝ := fun v => ρ ^ torusTimeDist L v.1.1.1.val t₀
    have hw_nn : ∀ v, 0 ≤ w v := fun v => pow_nonneg (by linarith) _
    have hdiff_sum : (∑ v, w v * stepOscD4 L hEven β e b v) - (∑ v, w v * b v) =
        ∑ v, w v * (stepOscD4 L hEven β e b v - b v) := by
      rw [← Finset.sum_sub_distrib]; refine Finset.sum_congr rfl fun v _ => by ring
    have hnbr_sum : ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (β * b e) ≤ w e * b e := by
      have hcard : (nbrLinks16D4 L hEven e).toFinset.card = 16 := by
        rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1]
      calc ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (β * b e)
          ≤ ∑ _v ∈ (nbrLinks16D4 L hEven e).toFinset, (ρ * w e) * (β * b e) := by
            refine Finset.sum_le_sum fun v hv => ?_
            have hvm : v ∈ nbrLinks16D4 L hEven e := List.mem_toFinset.mp hv
            have hd := nbrLinks16D4_time_dist_step L hEven e v hvm t₀ ht₀
            have hwv : w v ≤ ρ * w e := by
              calc w v = ρ ^ torusTimeDist L v.1.1.1.val t₀ := rfl
                _ ≤ ρ ^ (torusTimeDist L e.1.1.1.val t₀ + 1) := pow_le_pow_right₀ hρ1 hd
                _ = ρ * w e := by rw [pow_succ]; ring
            exact mul_le_mul_of_nonneg_right hwv (mul_nonneg hβ0 (hb e))
        _ = (16 : ℝ) * (ρ * w e * (β * b e)) := by simp [hcard]
        _ = (ρ * α) * (w e * b e) := by dsimp [α]; ring
        _ ≤ 1 * (w e * b e) := mul_le_mul_of_nonneg_right hρα (mul_nonneg (hw_nn e) (hb e))
        _ = w e * b e := one_mul _
    have hrew : ∑ v, w v * (stepOscD4 L hEven β e b v - b v) =
        -(w e * b e) + ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (β * b e) := by
      have hterm : ∀ v, w v * (stepOscD4 L hEven β e b v - b v) =
          (if v = e then -(w e * b e) else 0) +
          (if v ∈ (nbrLinks16D4 L hEven e).toFinset then w v * (β * b e) else 0) := by
        intro v; unfold stepOscD4
        by_cases hve : v = e
        · subst hve; simp [(hinc v).2.2.2.1]
        · by_cases hvn : v ∈ nbrLinks16D4 L hEven e
          · simp [hve, hvn]
          · simp [hve, hvn]
      simp_rw [hterm]
      rw [Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.sum_ite_mem, Finset.univ_inter,
          if_pos (Finset.mem_univ e)]
    linarith
  -- Sequential sweep contraction S_{n+1} ≤ α * S_n on es = (univ \ S_F).toList
  set compF : Finset (SiteD4 L × Fin 12) := Finset.univ \ S_F
  set es : List (SiteD4 L × Fin 12) := compF.toList
  have hes_nodup : es.Nodup := Finset.nodup_toList compF
  have hmem_es : ∀ v, v ∈ es ↔ v ∉ S_F := fun v => by simp [es, compF]
  have hsweep_contract : ∀ (b : (SiteD4 L × Fin 12) → ℝ), (∀ v, 0 ≤ b v) →
      (∑ v ∈ compF, sweepOscD4 L hEven β es b v) ≤ α * (∑ v ∈ compF, b v) := by
    intro b hb
    -- Stronger inductive lemma on any Nodup list L_sw ⊆ compF
    have hind : ∀ (l : List (SiteD4 L × Fin 12)), l.Nodup → (∀ e ∈ l, e ∈ compF) →
        ∃ (A : ℝ), 0 ≤ A ∧
          (1 - α) * A ≤ (∑ v ∈ compF, b v) - (∑ v ∈ compF, sweepOscD4 L hEven β l b v) ∧
          (∑ v ∈ l.toFinset, sweepOscD4 L hEven β l b v) ≤ α * A := by
      intro l hlnd hlsub
      induction l using List.reverseRecOn with
      | nil => exact ⟨0, le_refl 0, by simp [sweepOscD4], by simp [sweepOscD4]⟩
      | append_singleton init e ih =>
        rw [List.nodup_append] at hlnd
        have hinit_nd : init.Nodup := hlnd.1
        have he_not : e ∉ init := fun hm => hlnd.2.2 e hm e (by simp) rfl
        have hinit_sub : ∀ x ∈ init, x ∈ compF := fun x hx => hlsub x (by simp [hx])
        have he_in : e ∈ compF := hlsub e (by simp)
        obtain ⟨A, hA_nn, hA_tel, hA_rem⟩ := ih hinit_nd hinit_sub
        set b_mid := sweepOscD4 L hEven β init b
        have hb_mid_nn : ∀ v, 0 ≤ b_mid v := by
          have : ∀ (ls : List (SiteD4 L × Fin 12)), ∀ v, 0 ≤ sweepOscD4 L hEven β ls b v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => exact hb
            | append_singleton pre x ihp =>
              intro v; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              exact hstep_nn x _ ihp v
          exact this init
        set a := b_mid e
        have ha_nn : 0 ≤ a := hb_mid_nn e
        have hstep_eq : sweepOscD4 L hEven β (init ++ [e]) b = stepOscD4 L hEven β e b_mid := by
          unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
        -- 1. Single-step sum change over compF is ≤ -(1 - α) * a
        have hsum_drop : (∑ v ∈ compF, stepOscD4 L hEven β e b_mid v) - (∑ v ∈ compF, b_mid v) ≤
            -(1 - α) * a := by
          rw [← Finset.sum_sub_distrib]
          have hterm : ∀ v ∈ compF, stepOscD4 L hEven β e b_mid v - b_mid v =
              (if v = e then -a else 0) +
              (if v ∈ (nbrLinks16D4 L hEven e).toFinset then β * a else 0) := by
            intro v _; unfold stepOscD4
            by_cases hve : v = e
            · subst hve; simp [a, (hinc v).2.2.2.1]
            · by_cases hvn : v ∈ nbrLinks16D4 L hEven e
              · simp [hve, hvn, a]
              · simp [hve, hvn]
          rw [Finset.sum_congr rfl hterm, Finset.sum_add_distrib, Finset.sum_ite_eq', if_pos he_in]
          have hnbr_card : (compF ∩ (nbrLinks16D4 L hEven e).toFinset).card ≤ 16 := by
            calc _ ≤ (nbrLinks16D4 L hEven e).toFinset.card := Finset.card_le_card Finset.inter_subset_right
              _ = 16 := by rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1]
          rw [Finset.sum_ite_mem]
          have : ∑ _v ∈ compF ∩ (nbrLinks16D4 L hEven e).toFinset, β * a ≤ α * a := by
            rw [Finset.sum_const, nsmul_eq_mul]
            calc ((compF ∩ (nbrLinks16D4 L hEven e).toFinset).card : ℝ) * (β * a)
                ≤ (16 : ℝ) * (β * a) := mul_le_mul_of_nonneg_right (by exact_mod_cast hnbr_card) (mul_nonneg hβ0 ha_nn)
              _ = α * a := by dsimp [α]; ring
          linarith
        -- 2. Sum over init ++ [e] after updating e
        have hrem_next : ∑ v ∈ (init ++ [e]).toFinset, stepOscD4 L hEven β e b_mid v ≤ α * (A + a) := by
          have hset_eq : (init ++ [e]).toFinset = insert e init.toFinset := by
            ext x; simp [or_comm]
          have he_nf : e ∉ init.toFinset := by simpa using he_not
          rw [hset_eq, Finset.sum_insert he_nf]
          have hzero_e : stepOscD4 L hEven β e b_mid e = 0 := by simp [stepOscD4]
          rw [hzero_e, zero_add]
          have hsplit : ∑ v ∈ init.toFinset, stepOscD4 L hEven β e b_mid v =
              (∑ v ∈ init.toFinset, b_mid v) +
              ∑ v ∈ init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset, β * a := by
            rw [← Finset.sum_ite_mem init.toFinset (nbrLinks16D4 L hEven e).toFinset (fun _ => β * a),
                ← Finset.sum_add_distrib]
            refine Finset.sum_congr rfl fun v hv => ?_
            have hne : v ≠ e := fun h => he_nf (h ▸ hv)
            unfold stepOscD4; rw [if_neg hne]
            by_cases hvn : v ∈ nbrLinks16D4 L hEven e <;> simp [hvn, a]
          rw [hsplit]
          have hcard2 : (init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset).card ≤ 16 := by
            calc _ ≤ (nbrLinks16D4 L hEven e).toFinset.card := Finset.card_le_card Finset.inter_subset_right
              _ = 16 := by rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1]
          have hadd_le : ∑ _v ∈ init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset, β * a ≤ α * a := by
            rw [Finset.sum_const, nsmul_eq_mul]
            calc ((init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset).card : ℝ) * (β * a)
                ≤ (16 : ℝ) * (β * a) := mul_le_mul_of_nonneg_right (by exact_mod_cast hcard2) (mul_nonneg hβ0 ha_nn)
              _ = α * a := by dsimp [α]; ring
          linarith
        refine ⟨A + a, add_nonneg hA_nn ha_nn, ?_, ?_⟩
        · rw [hstep_eq]; linarith
        · rw [hstep_eq]; exact hrem_next
    obtain ⟨A, hA_nn, htel, hrem⟩ := hind es hes_nodup (fun e he => by simpa [es] using he)
    have htofin : es.toFinset = compF := by simp [es]
    rw [htofin] at hrem
    -- (1 - α) * S_{next} ≤ α * (1 - α) * A ≤ α * (S - S_{next}) => S_{next} ≤ α * S!
    have h1mα : 0 < 1 - α := by linarith
    have hcomb : (1 - α) * (∑ v ∈ compF, sweepOscD4 L hEven β es b v) ≤
        α * ((∑ v ∈ compF, b v) - (∑ v ∈ compF, sweepOscD4 L hEven β es b v)) := by
      nlinarith
    linarith
  -- Step induction: track (sweepLinksD4 es)^[n] H and (sweepOscD4 β es)^[n] b0
  have hiter_props : ∀ n : ℕ,
      let Hn := (sweepLinksD4 L hEven β es)^[n] H
      let bn := (sweepOscD4 L hEven β es)^[n] b0
      Continuous Hn ∧
      (∀ v, 0 ≤ bn v) ∧
      (∀ v ω u₁ u₂, |Hn (updateLinkD4 L ω v u₁) - Hn (updateLinkD4 L ω v u₂)| ≤ bn v) ∧
      wilsonCovD4 L hEven β F Hn = wilsonCovD4 L hEven β F H ∧
      (∑ v ∈ compF, bn v) ≤ α ^ n * (∑ v ∈ compF, b0 v) := by
    intro n; induction n with
    | zero =>
      simp only [Function.iterate_zero, id_eq, pow_zero, one_mul]
      exact ⟨hH, hb0_nn, hb0, trivial, le_refl _⟩
    | succ n ih =>
      obtain ⟨hHn_c, hbn_nn, hbn_bd, hcov_n, hSn_le⟩ := ih
      have hfold_step : ∀ (ls : List (SiteD4 L × Fin 12)), (∀ e ∈ ls, e ∉ S_F) →
          Continuous (sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H)) ∧
          (∀ v, 0 ≤ sweepOscD4 L hEven β ls ((sweepOscD4 L hEven β es)^[n] b0) v) ∧
          (∀ v ω u₁ u₂,
            |sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H) (updateLinkD4 L ω v u₁) -
             sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H) (updateLinkD4 L ω v u₂)| ≤
              sweepOscD4 L hEven β ls ((sweepOscD4 L hEven β es)^[n] b0) v) ∧
          wilsonCovD4 L hEven β F (sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H)) =
            wilsonCovD4 L hEven β F ((sweepLinksD4 L hEven β es)^[n] H) := by
        intro ls hls; induction ls using List.reverseRecOn with
        | nil => exact ⟨hHn_c, hbn_nn, hbn_bd, rfl⟩
        | append_singleton pre e ihp =>
          obtain ⟨hpre_c, hpre_nn, hpre_bd, hpre_cov⟩ := ihp (fun x hx => hls x (by simp [hx]))
          have he_nf : e ∉ S_F := hls e (by simp)
          have hF_ind_e : ∀ ω u₁ u₂, F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂) :=
            fun ω u₁ u₂ => hF_supp _ _ fun z hz => by
              unfold updateLinkD4; simp [show z ≠ e from fun h => he_nf (h ▸ hz)]
          have htilt := d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ0 e _ hpre_c _ hpre_nn hpre_bd
          have heqL : sweepLinksD4 L hEven β (pre ++ [e]) ((sweepLinksD4 L hEven β es)^[n] H) =
              condExpLinkD4 L hEven β e (sweepLinksD4 L hEven β pre ((sweepLinksD4 L hEven β es)^[n] H)) := by
            unfold sweepLinksD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
          have heqO : sweepOscD4 L hEven β (pre ++ [e]) ((sweepOscD4 L hEven β es)^[n] b0) =
              stepOscD4 L hEven β e (sweepOscD4 L hEven β pre ((sweepOscD4 L hEven β es)^[n] b0)) := by
            unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
          rw [heqL, heqO]
          refine ⟨condExpLinkD4_cont L hEven β e _ hpre_c, hstep_nn e _ hpre_nn, htilt.2.1, ?_⟩
          rw [htilt.2.2 F hF hF_ind_e, hpre_cov]
      obtain ⟨hc', hnn', hbd', hcov'⟩ := hfold_step es (fun e he => (hmem_es e).mp he)
      refine ⟨by simpa [Function.iterate_succ_apply'] using hc',
              by simpa [Function.iterate_succ_apply'] using hnn',
              by simpa [Function.iterate_succ_apply'] using hbd',
              by rw [Function.iterate_succ_apply', hcov', hcov_n], ?_⟩
      rw [Function.iterate_succ_apply']
      calc ∑ v ∈ compF, sweepOscD4 L hEven β es ((sweepOscD4 L hEven β es)^[n] b0) v
          ≤ α * ∑ v ∈ compF, ((sweepOscD4 L hEven β es)^[n] b0) v := hsweep_contract _ hbn_nn
        _ ≤ α * (α ^ n * ∑ v ∈ compF, b0 v) := mul_le_mul_of_nonneg_left hSn_le hα_nn
        _ = α ^ (n + 1) * ∑ v ∈ compF, b0 v := by rw [pow_succ]; ring
  -- Conclude using weighted invariant Φ_ρ (handle β = 0 separately so ρ = 1 / α is valid)
  by_cases hle_dg : d_G ≤ d_F
  · by_cases hβz : β = 0
    · subst hβz
      by_cases hdg : d_F - d_G = 0
      · rw [hdg, pow_zero, mul_one]
        have hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ ∑ v ∈ S_G, b0 v := by
          intro ω₁ ω₂
          have := diff_le_sum_osc_of_support L H b0 hb0 (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂
            (fun _ h => absurd (by simp) h)
          have hsum_eq : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map b0).sum = ∑ v ∈ S_G, b0 v := by
            have h1 : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map b0).sum =
                ∑ v : SiteD4 L × Fin 12, b0 v := Finset.sum_map_toList _ b0
            rw [h1]
            symm; refine Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => hb0_supp v hv
          exact hsum_eq ▸ this
        exact wilsonCovD4_le_quarter_osc L hEven 0 F H hF hH oscF (∑ v ∈ S_G, b0 v)
          hoscF_nn (Finset.sum_nonneg fun v _ => hb0_nn v) hoscF hH_osc
      · have hpos : 0 < d_F - d_G := Nat.pos_of_ne_zero hdg
        have hα0 : α = 0 := by simp [α]
        rw [hα0, zero_pow (ne_of_gt hpos), mul_zero]
        have hdisj : Disjoint S_F S_G := Finset.disjoint_left.mpr fun e heF heG => by
          have h1 := hdF e heF; have h2 := hdG e heG
          have hlt : d_G < d_F := Nat.lt_of_sub_pos hpos
          exact absurd (le_trans h1 h2) (not_le_of_gt hlt)
        obtain ⟨_, _, hbd1, hcov1, hS1⟩ := hiter_props 1
        have hS1_zero : ∑ v ∈ compF, ((sweepOscD4 L hEven 0 es)^[1] b0) v ≤ 0 := by simpa [α] using hS1
        have hsum_SF : ∀ v ∈ S_F, ((sweepOscD4 L hEven 0 es)^[1] b0) v = 0 := by
          intro v hv
          have h0e : ∀ (ls : List (SiteD4 L × Fin 12)), ∀ v,
              v ∉ ls → sweepOscD4 L hEven 0 ls b0 v = b0 v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => intro v _; rfl
            | append_singleton pre e ihp =>
              intro v hnv; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              unfold stepOscD4
              have hne : v ≠ e := fun h => hnv (by simp [h])
              rw [if_neg hne]
              split_ifs
              · rw [zero_mul, add_zero]; exact ihp v (fun h => hnv (by simp [h]))
              · exact ihp v (fun h => hnv (by simp [h]))
          change sweepOscD4 L hEven 0 es b0 v = 0
          rw [h0e es v (by rw [hmem_es]; exact not_not.mpr hv)]
          exact hb0_supp v (Finset.disjoint_left.mp hdisj hv)
        have hH1_const : ∀ ω₁ ω₂,
            (sweepLinksD4 L hEven 0 es)^[1] H ω₁ = (sweepLinksD4 L hEven 0 es)^[1] H ω₂ := by
          intro ω₁ ω₂
          have hle := diff_le_sum_osc_of_support L _ _ hbd1
            (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂ (fun _ h => absurd (by simp) h)
          have hsum_all : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map
              ((sweepOscD4 L hEven 0 es)^[1] b0)).sum = 0 := by
            have h1 : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map
                ((sweepOscD4 L hEven 0 es)^[1] b0)).sum =
                ∑ v : SiteD4 L × Fin 12, ((sweepOscD4 L hEven 0 es)^[1] b0) v :=
              Finset.sum_map_toList _ _
            rw [h1]
            have hsplit := (Finset.sum_sdiff (Finset.subset_univ S_F) (f := (sweepOscD4 L hEven 0 es)^[1] b0)).symm
            rw [hsplit]
            have h1z : ∑ v ∈ S_F, ((sweepOscD4 L hEven 0 es)^[1] b0) v = 0 := Finset.sum_eq_zero hsum_SF
            have h2z : ∑ v ∈ compF, ((sweepOscD4 L hEven 0 es)^[1] b0) v = 0 :=
              le_antisymm hS1_zero (Finset.sum_nonneg fun v _ => (hiter_props 1).2.1 v)
            rw [h1z, h2z, add_zero]
          rw [hsum_all] at hle
          exact sub_eq_zero.mp (abs_nonpos_iff.mp hle)
        have hcov0 : wilsonCovD4 L hEven 0 F ((sweepLinksD4 L hEven 0 es)^[1] H) = 0 := by
          have := wilsonCovD4_le_quarter_osc L hEven 0 F _ hF (hiter_props 1).1 oscF 0 hoscF_nn (le_refl 0) hoscF
            (fun ω₁ ω₂ => by rw [hH1_const ω₁ ω₂, sub_self, abs_zero])
          simpa using this
        rw [← hcov1, hcov0]; simp
    · have hβ_pos : 0 < β := lt_of_le_of_ne hβ0 (Ne.symm hβz)
      have hα_pos : 0 < α := by linarith
      set ρ : ℝ := 1 / α
      have hρ1 : 1 ≤ ρ := by dsimp [ρ]; rw [le_div_iff₀ hα_pos]; linarith
      have hρα : ρ * α ≤ 1 := by dsimp [ρ]; rw [div_mul_cancel₀ 1 (ne_of_gt hα_pos)]
      have hρ_pos : 0 < ρ := by linarith
      set w : (SiteD4 L × Fin 12) → ℝ := fun v => ρ ^ torusTimeDist L v.1.1.1.val t₀
      have hΦ_iter : ∀ n : ℕ, ∑ v, w v * ((sweepOscD4 L hEven β es)^[n] b0) v ≤ ∑ v, w v * b0 v := by
        intro n; induction n with
        | zero => simp
        | succ n ih =>
          rw [Function.iterate_succ_apply']
          have hfold_Φ : ∀ (ls : List (SiteD4 L × Fin 12)),
              ∑ v, w v * sweepOscD4 L hEven β ls ((sweepOscD4 L hEven β es)^[n] b0) v ≤
              ∑ v, w v * ((sweepOscD4 L hEven β es)^[n] b0) v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => exact le_refl _
            | append_singleton pre e ihp =>
              unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              have hnn_pre : ∀ v, 0 ≤ sweepOscD4 L hEven β pre ((sweepOscD4 L hEven β es)^[n] b0) v := by
                have : ∀ (ms : List (SiteD4 L × Fin 12)), ∀ v,
                    0 ≤ sweepOscD4 L hEven β ms ((sweepOscD4 L hEven β es)^[n] b0) v := by
                  intro ms; induction ms using List.reverseRecOn with
                  | nil => exact (hiter_props n).2.1
                  | append_singleton p2 x ih2 =>
                    intro v; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
                    exact hstep_nn x _ ih2 v
                exact this pre
              exact le_trans (hΦ_mono ρ hρ1 hρα e _ hnn_pre) ihp
          exact le_trans (hfold_Φ es) ih
      have hΦ0_le : ∑ v, w v * b0 v ≤ ρ ^ d_G * ∑ v ∈ S_G, b0 v := by
        calc ∑ v, w v * b0 v = ∑ v ∈ S_G, w v * b0 v := by
              symm; refine Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => by rw [hb0_supp v hv, mul_zero]
          _ ≤ ∑ v ∈ S_G, ρ ^ d_G * b0 v := Finset.sum_le_sum fun v hv =>
              mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hρ1 (hdG v hv)) (hb0_nn v)
          _ = ρ ^ d_G * ∑ v ∈ S_G, b0 v := (Finset.mul_sum _ _ _).symm
      have hbound_n : ∀ n : ℕ,
          |wilsonCovD4 L hEven β F H| ≤
            (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) +
            (1 / 2 : ℝ) * oscF * (α ^ n * ∑ v ∈ compF, b0 v) := by
        intro n
        obtain ⟨hHn_c, hbn_nn, hbn_bd, hcov_n, hSn_le⟩ := hiter_props n
        let Gn : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω => (sweepLinksD4 L hEven β es)^[n] H (clampToD4 L S_F ω)
        have hclamp_c : Continuous (clampToD4 L (G := SUNGroup 3) S_F) := continuous_pi fun e' => by
          unfold clampToD4; by_cases h : e' ∈ S_F
          · simp only [h, ↓reduceIte]; exact continuous_apply e'
          · simp only [h, ↓reduceIte]; exact continuous_const
        have hGn_c : Continuous Gn := hHn_c.comp hclamp_c
        -- 1. Uniform approximation |Hn ω - Gn ω| ≤ S_n ≤ α^n * S_0
        have happrox : ∀ ω, |(sweepLinksD4 L hEven β es)^[n] H ω - Gn ω| ≤
            α ^ n * ∑ v ∈ compF, b0 v := by
          intro ω
          have h1 := diff_le_sum_osc_of_support L _ _ hbn_bd es ω (clampToD4 L S_F ω) fun e' he' => by
            unfold clampToD4; rw [if_pos (not_not.mp (mt (hmem_es e').mpr he'))]
          have h2 : (es.map ((sweepOscD4 L hEven β es)^[n] b0)).sum =
              ∑ v ∈ compF, ((sweepOscD4 L hEven β es)^[n] b0) v :=
            Finset.sum_map_toList compF ((sweepOscD4 L hEven β es)^[n] b0)
          exact le_trans h1 (h2.symm ▸ hSn_le)
        -- 2. Oscillation of Gn bounded by α^(d_F - d_G) * ∑_{S_G} b0
        have hGn_osc : ∀ ω₁ ω₂, |Gn ω₁ - Gn ω₂| ≤ (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) := by
          intro ω₁ ω₂
          have h1 := diff_le_sum_osc_of_support L _ _ hbn_bd S_F.toList
            (clampToD4 L S_F ω₁) (clampToD4 L S_F ω₂) fun e' he' => by
              unfold clampToD4
              have hnf : e' ∉ S_F := fun hm => he' (Finset.mem_toList.mpr hm)
              rw [if_neg hnf, if_neg hnf]
          have hsum_SF : (S_F.toList.map ((sweepOscD4 L hEven β es)^[n] b0)).sum =
              ∑ v ∈ S_F, ((sweepOscD4 L hEven β es)^[n] b0) v :=
            Finset.sum_map_toList S_F ((sweepOscD4 L hEven β es)^[n] b0)
          rw [hsum_SF] at h1
          have h2 : ρ ^ d_F * ∑ v ∈ S_F, ((sweepOscD4 L hEven β es)^[n] b0) v ≤
              ρ ^ d_G * ∑ v ∈ S_G, b0 v := by
            calc ρ ^ d_F * ∑ v ∈ S_F, ((sweepOscD4 L hEven β es)^[n] b0) v
                = ∑ v ∈ S_F, ρ ^ d_F * ((sweepOscD4 L hEven β es)^[n] b0) v := Finset.mul_sum _ _ _
              _ ≤ ∑ v ∈ S_F, w v * ((sweepOscD4 L hEven β es)^[n] b0) v :=
                  Finset.sum_le_sum fun v hv => mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hρ1 (hdF v hv)) (hbn_nn v)
              _ ≤ ∑ v, w v * ((sweepOscD4 L hEven β es)^[n] b0) v :=
                  Finset.sum_le_univ_sum_of_nonneg fun v => mul_nonneg (pow_nonneg (le_of_lt hρ_pos) _) (hbn_nn v)
              _ ≤ ∑ v, w v * b0 v := hΦ_iter n
              _ ≤ ρ ^ d_G * ∑ v ∈ S_G, b0 v := hΦ0_le
          have hpow_le : (ρ ^ d_G) / (ρ ^ d_F) ≤ α ^ (d_F - d_G) := by
            have : ρ ^ d_F = ρ ^ d_G * ρ ^ (d_F - d_G) := by rw [← pow_add, Nat.add_sub_cancel' hle_dg]
            rw [this, div_mul_eq_div_div, div_self (ne_of_gt (pow_pos hρ_pos d_G)), one_div, ← inv_pow]
            have : ρ⁻¹ = α := by dsimp [ρ]; rw [one_div, inv_inv]
            rw [this]
          have hstep_div : ∑ v ∈ S_F, ((sweepOscD4 L hEven β es)^[n] b0) v ≤
              (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) := by
            have := (le_div_iff₀' (pow_pos hρ_pos d_F)).mpr h2
            rw [mul_div_right_comm] at this
            exact le_trans this (by rw [mul_comm]; exact mul_le_mul_of_nonneg_left hpow_le (Finset.sum_nonneg fun v _ => hb0_nn v))
          exact le_trans h1 hstep_div
        -- 3. Combine |Cov(F, Hn)| ≤ |Cov(F, Gn)| + |Cov(F, Hn - Gn)|
        have hcov_split : wilsonCovD4 L hEven β F ((sweepLinksD4 L hEven β es)^[n] H) =
            wilsonCovD4 L hEven β F Gn + wilsonCovD4 L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) := by
          unfold wilsonCovD4 wilsonExpectD4
          have hW_c := wilsonBoltzmannWeightD4_cont L hEven β
          have hE_sub : ∫ ω, ((sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3)) =
              (∫ ω, (sweepLinksD4 L hEven β es)^[n] H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3))) -
              (∫ ω, Gn ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3))) := by
            rw [← integral_sub
              (f := fun ω => (sweepLinksD4 L hEven β es)^[n] H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
              (g := fun ω => Gn ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
              ((hHn_c.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              ((hGn_c.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
            refine integral_congr_ae (Filter.Eventually.of_forall fun ω => by ring)
          rw [← add_div, ← integral_add
            (f := fun ω => (F ω - (∫ ω', F ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              (Gn ω - (∫ ω', Gn ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
            (g := fun ω => (F ω - (∫ ω', F ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              (((sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) - (∫ ω', ((sweepLinksD4 L hEven β es)^[n] H ω' - Gn ω') * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
            ((((hF.sub continuous_const).mul (hGn_c.sub continuous_const)).mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((((hF.sub continuous_const).mul ((hHn_c.sub hGn_c).sub continuous_const)).mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
          congr 1; refine integral_congr_ae (Filter.Eventually.of_forall fun ω => by rw [hE_sub, sub_div]; ring)
        have hc1 := wilsonCovD4_le_quarter_osc L hEven β F Gn hF hGn_c oscF
          ((∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G)) hoscF_nn
          (mul_nonneg (Finset.sum_nonneg fun v _ => hb0_nn v) (pow_nonneg hα_nn _)) hoscF hGn_osc
        have hc2 := wilsonCovD4_le_quarter_osc L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω)
          hF (hHn_c.sub hGn_c) oscF (2 * (α ^ n * ∑ v ∈ compF, b0 v)) hoscF_nn
          (mul_nonneg (by norm_num) (mul_nonneg (pow_nonneg hα_nn n) (Finset.sum_nonneg fun v _ => hb0_nn v))) hoscF (fun ω₁ ω₂ => by
            calc _ ≤ |(sweepLinksD4 L hEven β es)^[n] H ω₁ - Gn ω₁| + |(sweepLinksD4 L hEven β es)^[n] H ω₂ - Gn ω₂| := abs_sub _ _
              _ ≤ (α ^ n * ∑ v ∈ compF, b0 v) + (α ^ n * ∑ v ∈ compF, b0 v) := add_le_add (happrox ω₁) (happrox ω₂)
              _ = 2 * (α ^ n * ∑ v ∈ compF, b0 v) := by ring)
        rw [← hcov_n, hcov_split]
        calc _ ≤ |wilsonCovD4 L hEven β F Gn| +
                |wilsonCovD4 L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω)| := abs_add_le _ _
          _ ≤ (1 / 4 : ℝ) * oscF * ((∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G)) +
              (1 / 4 : ℝ) * oscF * (2 * (α ^ n * ∑ v ∈ compF, b0 v)) := add_le_add hc1 hc2
          _ = (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) +
              (1 / 2 : ℝ) * oscF * (α ^ n * ∑ v ∈ compF, b0 v) := by ring
      -- Take n → ∞ via exists_pow_lt_of_lt_one (zero Filter boilerplate!)
      by_contra hlt; push_neg at hlt
      set target := (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G)
      set ε := |wilsonCovD4 L hEven β F H| - target
      have hε_pos : 0 < ε := sub_pos.mpr hlt
      set K := (1 / 2 : ℝ) * oscF * (∑ v ∈ compF, b0 v) + 1
      have hK_pos : 0 < K := by
        have : 0 ≤ (1 / 2 : ℝ) * oscF * ∑ v ∈ compF, b0 v :=
          mul_nonneg (mul_nonneg (by norm_num) hoscF_nn) (Finset.sum_nonneg fun v _ => hb0_nn v)
        dsimp [K]; linarith
      obtain ⟨n, hn⟩ := exists_pow_lt_of_lt_one (div_pos hε_pos hK_pos) hα_lt1
      have hbn := hbound_n n
      have hsmall : (1 / 2 : ℝ) * oscF * (α ^ n * ∑ v ∈ compF, b0 v) < ε := by
        have h1 : (1 / 2 : ℝ) * oscF * (∑ v ∈ compF, b0 v) < K := by dsimp [K]; linarith
        have h2 : α ^ n * K < ε := (lt_div_iff₀ hK_pos).mp hn
        have h3 : α ^ n * ((1 / 2 : ℝ) * oscF * (∑ v ∈ compF, b0 v)) ≤ α ^ n * K :=
          mul_le_mul_of_nonneg_left (le_of_lt h1) (pow_nonneg hα_nn n)
        have heq_lhs : (1 / 2 : ℝ) * oscF * (α ^ n * ∑ v ∈ compF, b0 v) =
            α ^ n * ((1 / 2 : ℝ) * oscF * (∑ v ∈ compF, b0 v)) := by ring
        linarith
      linarith
  · have hsub0 : d_F - d_G = 0 := Nat.sub_eq_zero_of_le (le_of_not_ge hle_dg)
    rw [hsub0, pow_zero, mul_one]
    have hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ ∑ v ∈ S_G, b0 v := by
      intro ω₁ ω₂
      have := diff_le_sum_osc_of_support L H b0 hb0 (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂
        (fun _ h => absurd (by simp) h)
      have hsum_eq : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map b0).sum = ∑ v ∈ S_G, b0 v := by
        have h1 : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map b0).sum =
            ∑ v : SiteD4 L × Fin 12, b0 v := Finset.sum_map_toList _ b0
        rw [h1]
        symm; refine Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => hb0_supp v hv
      exact hsum_eq ▸ this
    exact wilsonCovD4_le_quarter_osc L hEven β F H hF hH oscF (∑ v ∈ S_G, b0 v)
      hoscF_nn (Finset.sum_nonneg fun v _ => hb0_nn v) hoscF hH_osc

/-! ## 7. Theorem 5: Check 3A Capstone (`∃ m₀ > 0, ∀ L ≥ 4, Even L, ...`) -/

/-- 5. **Milestone F164 Capstone (`Check 3A: 0 → 1`):**
       Unconditional uniform-in-`L` strong-coupling exponential clustering directly on
       `wilsonBoltzmannWeightD4` / `wilsonHaarD4 L (SUNGroup 3)` for every `β ∈ [0, 1/16)`
       and every `Even L ∧ 4 ≤ L`, with decay rate `m₀ > 0` quantified strictly **outside**
       `∀ L` (`m₀ = -Real.log (16 * β)` for `β > 0`).
       Preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched
       (`[1/16, β_max]` crossover `FLAG2` and continuum `FLAG3` remain strictly OPEN). -/
theorem milestone_f164_d4_dobrushin_clustering_capstone_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 16 : ℝ))
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (∃ m₀ : ℝ, 0 < m₀ ∧
      ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  refine ⟨?_, hlock⟩
  have htri_bd : ∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
      |wilsonCovD4 L hEven β
        (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
        (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
        3 * (16 * β) ^ (torusTimeDist L x.1.1.val y.1.1.val - 2) := by
    intro L _ hEven hL4 x y t₁ t₂
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
    have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
      (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
    have hchi_bd : ∀ U : SUNGroup 3, |sunChar 3 U| ≤ 1 := fun U => (h265.2.2.1 U).1
    have hlink_c : ∀ u k, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω u k) :=
      fun u k => by unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
                    · exact continuous_apply _
                    · exact (continuous_apply _).inv
    have htri_c : ∀ u t, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => sunChar 3 (triHolonomyD4 L hEven ω u t)) :=
      fun u t => h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv)
    let SF := triEdgesD4 L hEven x t₁
    let SG := triEdgesD4 L hEven y t₂
    let b0 : (SiteD4 L × Fin 12) → ℝ := fun v => if v ∈ SG then 2 else 0
    have hF_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ SF, ω₁ e = ω₂ e) →
        sunChar 3 (triHolonomyD4 L hEven ω₁ x t₁) = sunChar 3 (triHolonomyD4 L hEven ω₂ x t₁) := by
      intro ω₁ ω₂ heq; congr 1
      have hlink : ∀ (u : SiteD4 L) (k : Fin 24), edgeOfRootD4 L hEven u k ∈ SF →
          linkDirD4 L hEven ω₁ u k = linkDirD4 L hEven ω₂ u k := by
        intro u k hm; unfold linkDirD4; unfold edgeOfRootD4 at hm
        by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hm ⊢
        · exact heq _ hm
        · exact congrArg Inv.inv (heq _ hm)
      unfold triHolonomyD4; cases htr : tri96 t₁ with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr]
        rw [hlink x a (by simp [SF, triEdgesD4, htr]),
            hlink (shiftSiteD4 L hEven x a) c (by simp [SF, triEdgesD4, htr]),
            hlink x b (by simp [SF, triEdgesD4, htr])]
    have hH_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ SG, ω₁ e = ω₂ e) →
        sunChar 3 (triHolonomyD4 L hEven ω₁ y t₂) = sunChar 3 (triHolonomyD4 L hEven ω₂ y t₂) := by
      intro ω₁ ω₂ heq; congr 1
      have hlink : ∀ (u : SiteD4 L) (k : Fin 24), edgeOfRootD4 L hEven u k ∈ SG →
          linkDirD4 L hEven ω₁ u k = linkDirD4 L hEven ω₂ u k := by
        intro u k hm; unfold linkDirD4; unfold edgeOfRootD4 at hm
        by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hm ⊢
        · exact heq _ hm
        · exact congrArg Inv.inv (heq _ hm)
      unfold triHolonomyD4; cases htr : tri96 t₂ with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr]
        rw [hlink y a (by simp [SG, triEdgesD4, htr]),
            hlink (shiftSiteD4 L hEven y a) c (by simp [SG, triEdgesD4, htr]),
            hlink y b (by simp [SG, triEdgesD4, htr])]
    have hb0 : ∀ v ω u₁ u₂,
        |sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω v u₁) y t₂) -
         sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω v u₂) y t₂)| ≤ b0 v := by
      intro v ω u₁ u₂; dsimp [b0]
      by_cases hv : v ∈ SG
      · rw [if_pos hv]
        calc _ ≤ |sunChar 3 _| + |sunChar 3 _| := abs_sub _ _
          _ ≤ 1 + 1 := add_le_add (hchi_bd _) (hchi_bd _)
          _ = 2 := by norm_num
      · rw [if_neg hv]
        have heq := hH_supp (updateLinkD4 L ω v u₁) (updateLinkD4 L ω v u₂) fun z hz => by
          unfold updateLinkD4; simp [show z ≠ v from fun h => hv (h ▸ hz)]
        rw [heq, sub_self, abs_zero]
    have hSG_card : SG.card ≤ 3 := by
      unfold SG triEdgesD4
      exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (Finset.card_le_two))
    have hsum_b0 : ∑ v ∈ SG, b0 v ≤ 6 := by
      calc ∑ v ∈ SG, b0 v = ∑ _v ∈ SG, (2 : ℝ) := Finset.sum_congr rfl fun v hv => by simp [b0, hv]
        _ = (SG.card : ℝ) * 2 := by simp
        _ ≤ 3 * 2 := mul_le_mul_of_nonneg_right (by exact_mod_cast hSG_card) (by norm_num)
        _ = 6 := by norm_num
    have hd_edge : ∀ (u : SiteD4 L) (t : Fin 96) (e : SiteD4 L × Fin 12), e ∈ triEdgesD4 L hEven u t →
        torusTimeDist L e.1.1.1.val u.1.1.val ≤ 1 := by
      intro u t e he; unfold triEdgesD4 at he
      cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr, Finset.mem_insert, Finset.mem_singleton] at he
        rcases he with rfl | rfl | rfl
        · unfold edgeOfRootD4; by_cases h : a.val < 12
          · rw [dif_pos h, torusTimeDist_self]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one L hEven u a
        · have hvec : ∀ μ : Fin 4, rootD4 a μ + rootD4 c μ = rootD4 b μ := by
            intro μ; have := tri96_vec t μ; simp only [htr] at this; exact this
          unfold edgeOfRootD4; by_cases h : c.val < 12
          · rw [dif_pos h]; exact torusTimeDist_shift_le_one L hEven u a
          · rw [dif_neg h]; dsimp; rw [shiftSiteD4_add L hEven u a c b hvec]
            exact torusTimeDist_shift_le_one L hEven u b
        · unfold edgeOfRootD4; by_cases h : b.val < 12
          · rw [dif_pos h, torusTimeDist_self]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one L hEven u b
    have hmain := d4_dobrushin_uniform_exp_clustering_4d L hEven hL4 β hβ0 hβ SF SG
      (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
      (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))
      (htri_c x t₁) (htri_c y t₂) hF_supp hH_supp
      2 (by norm_num)
      (fun ω₁ ω₂ => by
        calc _ ≤ |sunChar 3 _| + |sunChar 3 _| := abs_sub _ _
          _ ≤ 1 + 1 := add_le_add (hchi_bd _) (hchi_bd _)
          _ = 2 := by norm_num)
      b0 (fun v => by dsimp [b0]; split_ifs <;> norm_num)
      (fun v hv => by simp [b0, hv]) hb0
      y.1.1.val y.1.1.isLt (torusTimeDist L x.1.1.val y.1.1.val - 1) 1
      (fun e he => by
        have hstep := hd_edge x t₁ e he
        have htri := torusTimeDist_tri L x.1.1.val e.1.1.1.val y.1.1.val x.1.1.isLt e.1.1.1.isLt y.1.1.isLt
        rw [torusTimeDist_sym L x.1.1.val e.1.1.1.val] at htri
        exact Nat.sub_le_of_le_add (by linarith))
      (fun v hv => hd_edge y t₂ v hv)
    have hsub_eq : torusTimeDist L x.1.1.val y.1.1.val - 1 - 1 = torusTimeDist L x.1.1.val y.1.1.val - 2 :=
      Nat.sub_sub _ 1 1
    rw [hsub_eq] at hmain
    exact le_trans hmain (mul_le_mul_of_nonneg_right (by linarith) (pow_nonneg (by linarith) _))
  by_cases hβz : β = 0
  · subst hβz
    refine ⟨1, by norm_num, 3 * Real.exp 2, by positivity, ?_⟩
    intro L _ hEven hL4 x y t₁ t₂
    have hb := htri_bd L hEven hL4 x y t₁ t₂
    rw [mul_zero] at hb
    by_cases hd : 2 < torusTimeDist L x.1.1.val y.1.1.val
    · have hnz : torusTimeDist L x.1.1.val y.1.1.val - 2 ≠ 0 := Nat.sub_ne_zero_of_lt hd
      rw [zero_pow hnz, mul_zero] at hb
      exact le_trans hb (by positivity)
    · have hle2 : (torusTimeDist L x.1.1.val y.1.1.val : ℝ) ≤ 2 := by
        exact_mod_cast (Nat.le_of_not_lt hd : torusTimeDist L x.1.1.val y.1.1.val ≤ 2)
      have h0le : (0 : ℝ) ≤ 3 * Real.exp (2 - (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) := by positivity
      calc |wilsonCovD4 L hEven 0 _ _|
          ≤ 3 * (0 : ℝ) ^ (torusTimeDist L x.1.1.val y.1.1.val - 2) := hb
        _ ≤ 3 * 1 := mul_le_mul_of_nonneg_left (by
              cases h : torusTimeDist L x.1.1.val y.1.1.val - 2 <;> simp) (by norm_num)
        _ ≤ 3 * Real.exp (2 - (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) :=
            mul_le_mul_of_nonneg_left (Real.one_le_exp (by linarith)) (by norm_num)
        _ = 3 * Real.exp 2 * Real.exp (-1 * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) := by
            rw [mul_assoc, ← Real.exp_add]; congr 2; ring
  · have hβ_pos : 0 < β := lt_of_le_of_ne hβ0 (Ne.symm hβz)
    have hα_pos : 0 < 16 * β := by linarith
    have hα_lt1 : 16 * β < 1 := by linarith
    refine ⟨-Real.log (16 * β), neg_pos.mpr (Real.log_neg hα_pos hα_lt1),
            3 / (16 * β) ^ 2, by positivity, ?_⟩
    intro L _ hEven hL4 x y t₁ t₂
    have hb := htri_bd L hEven hL4 x y t₁ t₂
    set dt := torusTimeDist L x.1.1.val y.1.1.val
    have hexp_eq : Real.exp (-(-Real.log (16 * β)) * (dt : ℝ)) = (16 * β) ^ dt := by
      rw [neg_neg, Real.exp_mul, Real.exp_log hα_pos, Real.rpow_natCast]
    rw [hexp_eq]
    by_cases hge2 : 2 ≤ dt
    · have hpow : (16 * β) ^ dt = (16 * β) ^ 2 * (16 * β) ^ (dt - 2) := by
        rw [← pow_add, Nat.add_sub_cancel' hge2]
      rw [hpow, show (3 / (16 * β) ^ 2) * ((16 * β) ^ 2 * (16 * β) ^ (dt - 2)) =
          3 * (16 * β) ^ (dt - 2) by
        rw [← mul_assoc, div_mul_cancel₀ _ (ne_of_gt (pow_pos hα_pos 2))]]
      exact hb
    · have hsub0 : dt - 2 = 0 := Nat.sub_eq_zero_of_le (le_of_not_ge hge2)
      rw [hsub0, pow_zero, mul_one] at hb
      have hpow_le : (16 * β) ^ 2 ≤ (16 * β) ^ dt :=
        pow_le_pow_of_le_one (le_of_lt hα_pos) (le_of_lt hα_lt1) (le_of_lt (lt_of_not_ge hge2))
      have h1 : (1 : ℝ) ≤ (16 * β) ^ dt / (16 * β) ^ 2 :=
        (one_le_div (pow_pos hα_pos 2)).mpr hpow_le
      calc |wilsonCovD4 L hEven β _ _| ≤ 3 := hb
        _ ≤ 3 * ((16 * β) ^ dt / (16 * β) ^ 2) := by linarith
        _ = 3 / (16 * β) ^ 2 * (16 * β) ^ dt := by ring

/-- Non-capstone `Check 3A` uniform-in-`L` exponential clustering witness (strict `0 → 1` order). -/
theorem d4_dobrushin_check3a_uniform_in_L_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 16 : ℝ))
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    ∃ m₀ : ℝ, 0 < m₀ ∧
      ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) :=
  (milestone_f164_d4_dobrushin_clustering_capstone_4d β hβ0 hβ hlock).1

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
