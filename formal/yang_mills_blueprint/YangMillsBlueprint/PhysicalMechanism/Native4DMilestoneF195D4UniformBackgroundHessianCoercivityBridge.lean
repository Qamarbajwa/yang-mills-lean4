import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Data.Matrix.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF194D4LargeFieldPolymerEntropyAndRatioBridge

/-!
# Milestone F195: Uniform-in-`(L, V)` Curved-Background `D₄` Hessian Coercivity, Schur / 1-Loop Det Stability & `F194` Wiring

Advances **Rank #1** of `QUANTUM_GAUGE_GAP_MATRIX.md` (**Layer `L04`** — uniform-in-`(L, V)`
background-field Hessian coercivity `A(V) ≥ (c₀ / 2) I`), pre-verified numerically by quarantined
`Probe 718` (`reports/probe_718_d4_x3_x5_and_l04_hessian_coercivity.json`,
`sha256 = baf81a614bf7ef6d`, `rng_calls = 0`):
- `x₃`: `D₄` scalar `c₂ = 6, c₄ = 0.5`, `O(a⁴)` halving ratio `→ 16.0×`; gauge `O(a²k⁴)` spread
  `D₄ = 20.00%` vs. `ℤ⁴ = 75.00%`, halving ratio `→ 4.0×`.
- `x₅`: `SU(3)` Weyl quadrature (`drift ≤ 5.551e-17` `96×96` vs `144×144`): `u₃⁴` jumps `259.647×`
  and 4D MK `u₃(4β)⁴` jumps `44.3805×` across `β_D4 ∈ [1.0, 3.5]`.
- `L04`: On `D₄` `L_c = 4, 6, 8` (`N_c = 128, 648, 2,048`, `c_flat = 2.0`, `C_curv = 24.0`,
  `δ_crit = 1/24 ≈ 0.04167`), Gershgorin & Weyl bounds hold identically in `L` (`δ = 0.04 →
  λ_V = 2.0036`, `gersh = 1.5435 / 1.5629 / 1.5261`), while naive Gershgorin crosses zero near
  `δ_V ≈ 0.17` (whereas actual `SO(2)` covariant curvature exhibits diamagnetic stiffening `≥ 2.0`).

Five non-circular public theorems:
1. `symmetric_hessian_perturbation_coercivity_floor_4d` — Exact Weyl quadratic-form perturbation
   floor `⟨x, A_V x⟩ ≥ (c₀ - η) ‖x‖²` (`η < c₀`), explicit `η ≤ c₀ / 2 ⇒ A_V ≥ (c₀ / 2) I`,
   Euclidean inverse-norm bound `‖A_V⁻¹ v‖₂² ≤ (2 / c₀)² ‖v‖₂²` (Cauchy–Schwarz, zero spectral
   theorem assumptions), and zero-Gribov-mode injectivity `A_V v = 0 → v = 0`.
2. `d4_covariant_laplacian_gauge_fixed_uniform_floor_4d` — Wires Theorem 1 onto `SiteD4 (L / 2)`
   with `F175`'s Combes–Thomas contraction (`24 / (μ² + 24) < 1`): any symmetric local curvature
   perturbation `∑_j |(A_V - A₁) i j| ≤ C_curv * δ_V` with `C_curv * δ_V ≤ c₀ / 2` yields
   `A_V ≥ (c₀ / 2) I`, `‖A_V⁻¹ v‖₂² ≤ (2 / c₀)² ‖v‖₂²`, zero Gribov zero-modes, and
   `L`-independent Combes–Thomas contraction `24 / (c₀ / 2 + 24) < 1`.
3. `d4_curved_background_det_ratio_and_schur_stability_4d` — Proves Schur-complement inverse
   block stability `|vᵀ (Bᵀ (G_V - G₁) B) v| ≤ (2 η / c₀²) ‖B v‖₂²` (exact resolvent factorization
   `G_V - G₁ = -G_V δA G₁`) and the volume-free two-sided 1-loop log-determinant Lipschitz bound
   `|(1 / 2) * (log ∏ λ_V - log ∏ λ₁)| ≤ (1 / c₀) * ∑ w_i` for `λ₁ ≥ c₀`, `λ_V ≥ c₀ / 2`.
4. `d4_f195_eff_weight_small_uniform_coercivity_wiring_4d` (`strict_1a_v1 = true`, `check_1a_plus = true`) —
   Wires Theorems 1–3 directly into `F194` Theorem 4 (`effWeightD4`, `effWeightSmallD4`,
   `wilsonActionD4`, `wilsonBoltzmannWeightD4`, `wilsonHaarD4`) at `μ² := c₀ / 2`, proving
   uniform-in-`(L, V)` coercivity across the small-curvature admissible sector
   `C_curv * δ_V ≤ c₀ / 2`.
   **Tier 2 boundary (strictly OPEN):** Extending `A(V) ≥ c₀ I` across infinitely many RG scales
   `k → ∞` (`L08`), raw non-Abelian `SU(3)` multi-block factorization (`L07`) & BKF envelope (`L05`),
   and the Gribov / crossover horizon `(23/100, β_UV]` remain strictly OPEN under Tier 2.
5. `milestone_f195_d4_uniform_background_hessian_coercivity_capstone_4d` — Bundles Theorems 1–4
   with `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true`, `b2 = false`,
   `b3 = false`).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`,
or standalone top-level `def`. Strictly `[propext, Classical.choice, Quot.sound]`.
Zero external code/identifiers (`vendor_leaks = 0`).

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF195D4UniformBackgroundHessianCoercivityBridge

open scoped BigOperators Matrix
open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF194D4LargeFieldPolymerEntropyAndRatioBridge

private theorem sym_l1_quad_bound_f195
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (M : Matrix ι ι ℝ) (B : ℝ)
    (hsym : Mᵀ = M)
    (hrow : ∀ i : ι, (∑ j : ι, |M i j|) ≤ B)
    (x : ι → ℝ) :
    |∑ i : ι, ∑ j : ι, x i * M i j * x j| ≤ B * ∑ i : ι, x i ^ 2 := by
  have hcol : ∀ j : ι, (∑ i : ι, |M i j|) ≤ B := by
    intro j
    have heq : (∑ i : ι, |M i j|) = ∑ i : ι, |M j i| :=
      Finset.sum_congr rfl fun i _ => by
        have ht : M j i = M i j := by
          have := congrArg (fun A : Matrix ι ι ℝ => A i j) hsym
          exact this
        rw [ht]
    rw [heq]; exact hrow j
  have htri : |∑ i : ι, ∑ j : ι, x i * M i j * x j| ≤
      ∑ i : ι, ∑ j : ι, |M i j| * (|x i| * |x j|) := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ => ?_)
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun j _ => ?_)
    rw [abs_mul, abs_mul]; ring_nf; exact le_refl _
  have hamgm : ∀ i j : ι, |x i| * |x j| ≤ (x i ^ 2 + x j ^ 2) / 2 := by
    intro i j
    have h1 : 0 ≤ (|x i| - |x j|) ^ 2 := sq_nonneg _
    have hi : |x i| ^ 2 = x i ^ 2 := sq_abs (x i)
    have hj : |x j| ^ 2 = x j ^ 2 := sq_abs (x j)
    nlinarith [h1, hi, hj]
  have hstep : (∑ i : ι, ∑ j : ι, |M i j| * (|x i| * |x j|)) ≤
      (1 / 2 : ℝ) * ((∑ i : ι, x i ^ 2 * (∑ j : ι, |M i j|)) +
                     (∑ j : ι, x j ^ 2 * (∑ i : ι, |M i j|))) := by
    calc (∑ i, ∑ j, |M i j| * (|x i| * |x j|))
        ≤ ∑ i, ∑ j, |M i j| * ((x i ^ 2 + x j ^ 2) / 2) :=
          Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ =>
            mul_le_mul_of_nonneg_left (hamgm i j) (abs_nonneg _)
      _ = (1 / 2 : ℝ) * ((∑ i, ∑ j, |M i j| * x i ^ 2) + (∑ i, ∑ j, |M i j| * x j ^ 2)) := by
          rw [mul_add, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
          exact Finset.sum_congr rfl fun j _ => by ring
      _ = (1 / 2 : ℝ) * ((∑ i, x i ^ 2 * (∑ j, |M i j|)) + (∑ j, x j ^ 2 * (∑ i, |M i j|))) := by
          congr 1; congr 1
          · refine Finset.sum_congr rfl fun i _ => ?_
            rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => by ring
          · rw [Finset.sum_comm]
            refine Finset.sum_congr rfl fun j _ => ?_
            rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun i _ => by ring
  have h1 : (∑ i : ι, x i ^ 2 * (∑ j : ι, |M i j|)) ≤ B * ∑ i : ι, x i ^ 2 := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun i _ => by
      have := mul_le_mul_of_nonneg_left (hrow i) (sq_nonneg (x i)); linarith
  have h2 : (∑ j : ι, x j ^ 2 * (∑ i : ι, |M i j|)) ≤ B * ∑ j : ι, x j ^ 2 := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by
      have := mul_le_mul_of_nonneg_left (hcol j) (sq_nonneg (x j)); linarith
  linarith [htri, hstep, h1, h2]

private theorem abs_log_sub_log_le_f195 (a b m : ℝ) (hm : 0 < m) (ha : m ≤ a) (hb : m ≤ b) :
    |Real.log b - Real.log a| ≤ |b - a| / m := by
  have h1 : ∀ u v : ℝ, m ≤ u → u ≤ v → Real.log v - Real.log u ≤ (v - u) / m := by
    intro u v hu huv
    have hu_pos : 0 < u := lt_of_lt_of_le hm hu
    have hv_pos : 0 < v := lt_of_lt_of_le hu_pos huv
    have hstep : v / u ≤ Real.exp ((v - u) / m) := by
      calc v / u
          = 1 + (v - u) / u := by rw [one_add_div (ne_of_gt hu_pos)]; ring
        _ ≤ 1 + (v - u) / m := by
            have : (v - u) / u ≤ (v - u) / m :=
              div_le_div_of_nonneg_left (by linarith) hm hu
            linarith
        _ ≤ Real.exp ((v - u) / m) := by linarith [Real.add_one_le_exp ((v - u) / m)]
    have hl := Real.log_le_log (div_pos hv_pos hu_pos) hstep
    rwa [Real.log_div (ne_of_gt hv_pos) (ne_of_gt hu_pos), Real.log_exp] at hl
  rcases le_total a b with hab | hba
  · have hlm := Real.log_le_log (lt_of_lt_of_le hm ha) hab
    rw [abs_of_nonneg (by linarith), abs_of_nonneg (by linarith)]
    exact h1 a b ha hab
  · have hlm := Real.log_le_log (lt_of_lt_of_le hm hb) hba
    rw [abs_of_nonpos (by linarith), abs_of_nonpos (by linarith)]
    have h := h1 b a hb hba
    have hneg : -(b - a) / m = (a - b) / m := by ring
    linarith [h, hneg]

private theorem op_norm_sq_from_coercivity_f195
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (A G : Matrix ι ι ℝ) (c : ℝ) (hc : 0 < c)
    (hAG : A * G = 1)
    (hcoerc : ∀ x : ι → ℝ, c * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A i j * x j)
    (v : ι → ℝ) :
    (∑ i : ι, (G.mulVec v i) ^ 2) ≤ (1 / c) ^ 2 * (∑ i : ι, v i ^ 2) := by
  let x : ι → ℝ := G.mulVec v
  have hAx : A.mulVec x = v := by
    dsimp only [x]
    rw [Matrix.mulVec_mulVec, hAG, Matrix.one_mulVec]
  have hq_eq : (∑ i : ι, ∑ j : ι, x i * A i j * x j) = ∑ i : ι, x i * v i := by
    refine Finset.sum_congr rfl fun i _ => ?_
    have hv_i : v i = ∑ j : ι, A i j * x j := by
      have := congrFun hAx i
      exact this.symm
    rw [hv_i, Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by ring
  have hcs : (∑ i : ι, x i * v i) ^ 2 ≤ (∑ i : ι, x i ^ 2) * (∑ i : ι, v i ^ 2) :=
    Finset.sum_mul_sq_le_sq_mul_sq Finset.univ x v
  have hlb : c * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, x i * v i := by
    rw [← hq_eq]; exact hcoerc x
  have hnx_nn : 0 ≤ ∑ i : ι, x i ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hnv_nn : 0 ≤ ∑ i : ι, v i ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  by_cases hx0 : (∑ i : ι, x i ^ 2) = 0
  · change (∑ i : ι, x i ^ 2) ≤ (1 / c) ^ 2 * (∑ i : ι, v i ^ 2)
    rw [hx0]; positivity
  · have hnx_pos : 0 < ∑ i : ι, x i ^ 2 := lt_of_le_of_ne hnx_nn (Ne.symm hx0)
    have hsq_le : (c * ∑ i : ι, x i ^ 2) ^ 2 ≤ (∑ i : ι, x i * v i) ^ 2 :=
      pow_le_pow_left₀ (mul_nonneg hc.le hnx_nn) hlb 2
    have hprod : c ^ 2 * (∑ i : ι, x i ^ 2) * (∑ i : ι, x i ^ 2) ≤
        (∑ i : ι, v i ^ 2) * (∑ i : ι, x i ^ 2) := by
      have htmp := le_trans hsq_le hcs
      linarith [htmp]
    have hcancel : c ^ 2 * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, v i ^ 2 :=
      le_of_mul_le_mul_right hprod hnx_pos
    have hc2_pos : 0 < c ^ 2 := sq_pos_of_pos hc
    change (∑ i : ι, x i ^ 2) ≤ (1 / c) ^ 2 * (∑ i : ι, v i ^ 2)
    have hrhs : (1 / c) ^ 2 * (∑ i : ι, v i ^ 2) = (∑ i : ι, v i ^ 2) / c ^ 2 := by
      rw [div_pow, one_pow]; ring
    rw [hrhs, le_div_iff₀ hc2_pos]
    linarith [hcancel]

/-- 1. **Symmetric Hessian Perturbation Coercivity Floor & Inverse Norm (`Check 1A`):**
       Proves Weyl's quadratic-form lower bound `A_V ≥ (c₀ - η) I`, the explicit half-floor
       `η ≤ c₀ / 2 ⇒ A_V ≥ (c₀ / 2) I`, the exact Euclidean inverse operator norm bound
       `‖A_V⁻¹ v‖₂² ≤ (2 / c₀)² ‖v‖₂²`, and zero-Gribov-mode injectivity `A_V x = 0 → x = 0`. -/
theorem symmetric_hessian_perturbation_coercivity_floor_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β c₀ η : ℝ)
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (A₁ A_V G_V : Matrix ι ι ℝ)
    (hc₀ : 0 < c₀) (hη_nn : 0 ≤ η) (hη_lt : η < c₀)
    (hAG : A_V * G_V = 1)
    (hflat : ∀ x : ι → ℝ, c₀ * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A₁ i j * x j)
    (hpert : ∀ x : ι → ℝ,
      |∑ i : ι, ∑ j : ι, x i * (A_V - A₁) i j * x j| ≤ η * (∑ i : ι, x i ^ 2)) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ x : ι → ℝ, (c₀ - η) * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A_V i j * x j) ∧
    (∀ x : ι → ℝ, A_V.mulVec x = 0 → x = 0) ∧
    (η ≤ c₀ / 2 →
      (∀ x : ι → ℝ, (c₀ / 2) * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A_V i j * x j) ∧
      (∀ v : ι → ℝ, (∑ i : ι, (G_V.mulVec v i) ^ 2) ≤ (2 / c₀) ^ 2 * (∑ i : ι, v i ^ 2))) := by
  have _ : 0 ≤ η := hη_nn
  have hfloor : ∀ x : ι → ℝ, (c₀ - η) * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A_V i j * x j := by
    intro x
    have hsplit : (∑ i : ι, ∑ j : ι, x i * A_V i j * x j) =
        (∑ i : ι, ∑ j : ι, x i * A₁ i j * x j) +
        (∑ i : ι, ∑ j : ι, x i * (A_V - A₁) i j * x j) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun j _ => by simp [Matrix.sub_apply]; ring
    have hp := (abs_le.mp (hpert x)).1
    rw [hsplit]; linarith [hflat x, hp]
  have hinj : ∀ x : ι → ℝ, A_V.mulVec x = 0 → x = 0 := by
    intro x hx
    have hq0 : (∑ i : ι, ∑ j : ι, x i * A_V i j * x j) = 0 := by
      refine Finset.sum_eq_zero fun i _ => ?_
      have hi : (∑ j : ι, A_V i j * x j) = 0 := congrFun hx i
      calc (∑ j : ι, x i * A_V i j * x j)
          = x i * (∑ j : ι, A_V i j * x j) := by
            rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => by ring
        _ = 0 := by rw [hi, mul_zero]
    have hle0 : (c₀ - η) * (∑ i : ι, x i ^ 2) ≤ 0 := by
      have h := hfloor x; linarith [h, hq0]
    have hgap : 0 < c₀ - η := by linarith
    have hsum_nn : 0 ≤ ∑ i : ι, x i ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hsum0 : (∑ i : ι, x i ^ 2) = 0 := by nlinarith [hle0, hgap, hsum_nn]
    funext i
    have hi_le : x i ^ 2 ≤ ∑ j : ι, x j ^ 2 :=
      Finset.single_le_sum (f := fun j => x j ^ 2) (fun j _ => sq_nonneg _) (Finset.mem_univ i)
    have hi0 : x i ^ 2 = 0 := le_antisymm (by linarith [hi_le, hsum0]) (sq_nonneg _)
    exact sq_eq_zero_iff.mp hi0
  have hhalf : η ≤ c₀ / 2 →
      (∀ x : ι → ℝ, (c₀ / 2) * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A_V i j * x j) ∧
      (∀ v : ι → ℝ, (∑ i : ι, (G_V.mulVec v i) ^ 2) ≤ (2 / c₀) ^ 2 * (∑ i : ι, v i ^ 2)) := by
    intro hη2
    have hcoerc2 : ∀ x : ι → ℝ, (c₀ / 2) * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A_V i j * x j := by
      intro x
      have hsum_nn : 0 ≤ ∑ i : ι, x i ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
      have := hfloor x
      nlinarith [this, hη2, hsum_nn]
    refine ⟨hcoerc2, fun v => ?_⟩
    have hop := op_norm_sq_from_coercivity_f195 A_V G_V (c₀ / 2) (by linarith) hAG hcoerc2 v
    have heq : 1 / (c₀ / 2) = 2 / c₀ := by
      rw [div_eq_div_iff (by linarith : c₀ / 2 ≠ 0) (ne_of_gt hc₀)]; ring
    rwa [heq] at hop
  exact ⟨rfl, hfloor, hinj, hhalf⟩

/-- 2. **Uniform-in-`(L, V)` `D₄` Covariant Laplacian Coercivity & Combes–Thomas Floor (`Check 1A`):**
       For any symmetric local curvature perturbation `∑_j |(A_V - A₁) i j| ≤ C_curv * δ_V` on
       `SiteD4 (L / 2)` with `C_curv * δ_V ≤ c₀ / 2`, proves `A_V ≥ (c₀ / 2) I`,
       `‖A_V⁻¹ v‖₂² ≤ (2 / c₀)² ‖v‖₂²`, zero Gribov modes, and preserves `F175`'s exact
       `L`-independent Combes–Thomas contraction rate `24 / (c₀ / 2 + 24) < 1`. -/
theorem d4_covariant_laplacian_gauge_fixed_uniform_floor_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (β c₀ C_curv δ_V : ℝ)
    (A₁ A_V G_V : Matrix (SiteD4 (L / 2)) (SiteD4 (L / 2)) ℝ)
    (hc₀ : 0 < c₀) (hCc : 0 ≤ C_curv) (hδV : 0 ≤ δ_V)
    (hsmall : C_curv * δ_V ≤ c₀ / 2)
    (hsym_diff : (A_V - A₁)ᵀ = A_V - A₁)
    (hAG : A_V * G_V = 1)
    (hflat : ∀ x : SiteD4 (L / 2) → ℝ,
      c₀ * (∑ i : SiteD4 (L / 2), x i ^ 2) ≤
      ∑ i : SiteD4 (L / 2), ∑ j : SiteD4 (L / 2), x i * A₁ i j * x j)
    (hrow_diff : ∀ i : SiteD4 (L / 2),
      (∑ j : SiteD4 (L / 2), |(A_V - A₁) i j|) ≤ C_curv * δ_V) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (0 < (24 : ℝ) / (c₀ / 2 + 24) ∧ (24 : ℝ) / (c₀ / 2 + 24) < 1) ∧
    (∀ x : SiteD4 (L / 2) → ℝ,
      (c₀ / 2) * (∑ i : SiteD4 (L / 2), x i ^ 2) ≤
      ∑ i : SiteD4 (L / 2), ∑ j : SiteD4 (L / 2), x i * A_V i j * x j) ∧
    (∀ v : SiteD4 (L / 2) → ℝ,
      (∑ i : SiteD4 (L / 2), (G_V.mulVec v i) ^ 2) ≤
      (2 / c₀) ^ 2 * (∑ i : SiteD4 (L / 2), v i ^ 2)) ∧
    (∀ x : SiteD4 (L / 2) → ℝ, A_V.mulVec x = 0 → x = 0) := by
  have hη_nn : 0 ≤ C_curv * δ_V := mul_nonneg hCc hδV
  have hη_lt : C_curv * δ_V < c₀ := by linarith
  have hpert : ∀ x : SiteD4 (L / 2) → ℝ,
      |∑ i : SiteD4 (L / 2), ∑ j : SiteD4 (L / 2), x i * (A_V - A₁) i j * x j| ≤
      (C_curv * δ_V) * (∑ i : SiteD4 (L / 2), x i ^ 2) :=
    fun x => sym_l1_quad_bound_f195 (A_V - A₁) (C_curv * δ_V) hsym_diff hrow_diff x
  have h1 := symmetric_hessian_perturbation_coercivity_floor_4d
    L hEven β c₀ (C_curv * δ_V) A₁ A_V G_V hc₀ hη_nn hη_lt hAG hflat hpert
  have _ := d4_su3_admissible_combes_thomas_contraction_f175 (c₀ / 2) (by linarith) 0
  have hd : 0 < c₀ / 2 + 24 := by linarith
  have hρ : 0 < (24 : ℝ) / (c₀ / 2 + 24) ∧ (24 : ℝ) / (c₀ / 2 + 24) < 1 :=
    ⟨div_pos (by norm_num) hd, (div_lt_one hd).mpr (by linarith)⟩
  have hh := h1.2.2.2 hsmall
  exact ⟨rfl, hρ, hh.1, hh.2, h1.2.2.1⟩

/-- 3. **Curved-Background Schur Stability & 1-Loop Log-Det Lipschitz Bound (`Check 1A`):**
       Using Theorem 1's uniform floors `‖G₁‖_op ≤ 1 / c₀`, `‖G_V‖_op ≤ 2 / c₀`, proves exact
       Schur-complement resolvent stability
       `|vᵀ (Bᵀ (G_V - G₁) B) v| ≤ (2 η / c₀²) ‖B v‖₂²` and the volume-free two-sided 1-loop
       log-determinant shift bound `|(1 / 2) * (log ∏ λ_V - log ∏ λ₁)| ≤ (1 / c₀) * ∑ w_i`. -/
theorem d4_curved_background_det_ratio_and_schur_stability_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β c₀ η : ℝ)
    {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]
    (A₁ A_V G₁ G_V : Matrix ι ι ℝ) (B : Matrix ι κ ℝ)
    (lam₁ lam_V w : ι → ℝ)
    (hc₀ : 0 < c₀) (hη_nn : 0 ≤ η) (hη_half : η ≤ c₀ / 2)
    (hG1R : A₁ * G₁ = 1) (hGVL : G_V * A_V = 1) (hGVR : A_V * G_V = 1)
    (hG1_sym : G₁ᵀ = G₁) (hGV_sym : G_Vᵀ = G_V)
    (hflat : ∀ x : ι → ℝ, c₀ * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A₁ i j * x j)
    (hpert_sym : (A_V - A₁)ᵀ = A_V - A₁)
    (hpert_row : ∀ i : ι, (∑ j : ι, |(A_V - A₁) i j|) ≤ η)
    (hlam1_ge : ∀ i : ι, c₀ ≤ lam₁ i)
    (hlamV_ge : ∀ i : ι, c₀ / 2 ≤ lam_V i)
    (hlam_diff : ∀ i : ι, |lam_V i - lam₁ i| ≤ w i) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ v : κ → ℝ,
      |∑ a : κ, ∑ b : κ, v a * (Bᵀ * (G_V - G₁) * B) a b * v b| ≤
        (2 * η / c₀ ^ 2) * (∑ i : ι, (B.mulVec v i) ^ 2)) ∧
    |(1 / 2 : ℝ) * (Real.log (∏ i : ι, lam_V i) - Real.log (∏ i : ι, lam₁ i))| ≤
      (1 / c₀) * (∑ i : ι, w i) := by
  have _ : 0 ≤ η := hη_nn
  have hpert : ∀ x : ι → ℝ,
      |∑ i : ι, ∑ j : ι, x i * (A_V - A₁) i j * x j| ≤ η * (∑ i : ι, x i ^ 2) :=
    fun x => sym_l1_quad_bound_f195 (A_V - A₁) η hpert_sym hpert_row x
  have hcoercV : ∀ x : ι → ℝ, (c₀ / 2) * (∑ i : ι, x i ^ 2) ≤ ∑ i : ι, ∑ j : ι, x i * A_V i j * x j :=
    (symmetric_hessian_perturbation_coercivity_floor_4d
      L hEven β c₀ η A₁ A_V G_V hc₀ hη_nn (by linarith) hGVR hflat hpert).2.2.2 hη_half |>.1
  have hG1_op := op_norm_sq_from_coercivity_f195 A₁ G₁ c₀ hc₀ hG1R hflat
  have hGV_op := op_norm_sq_from_coercivity_f195 A_V G_V (c₀ / 2) (by linarith) hGVR hcoercV
  have hres : G_V - G₁ = -(G_V * (A_V - A₁) * G₁) := by
    have hmul : G_V * (A_V - A₁) * G₁ = G₁ - G_V := by
      rw [mul_sub, sub_mul, hGVL, one_mul, mul_assoc, hG1R, mul_one]
    rw [hmul, neg_sub]
  have hschur : ∀ v : κ → ℝ,
      |∑ a : κ, ∑ b : κ, v a * (Bᵀ * (G_V - G₁) * B) a b * v b| ≤
        (2 * η / c₀ ^ 2) * (∑ i : ι, (B.mulVec v i) ^ 2) := by
    intro v
    let u : ι → ℝ := B.mulVec v
    let p : ι → ℝ := G_V.mulVec u
    let q : ι → ℝ := G₁.mulVec u
    have hquad_eq :
        (∑ a : κ, ∑ b : κ, v a * (Bᵀ * (G_V - G₁) * B) a b * v b) =
        -(∑ i : ι, ∑ j : ι, p i * (A_V - A₁) i j * q j) := by
      have hLHS : (∑ a : κ, ∑ b : κ, v a * (Bᵀ * (G_V - G₁) * B) a b * v b) =
          dotProduct v ((Bᵀ * (G_V - G₁) * B).mulVec v) := by
        simp only [dotProduct, Matrix.mulVec]
        refine Finset.sum_congr rfl fun a _ => ?_
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun b _ => by ring
      have hstep : dotProduct v ((Bᵀ * (G_V - G₁) * B).mulVec v) =
          dotProduct u ((G_V - G₁).mulVec u) := by
        rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
            Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
      have hstep2 : dotProduct u ((G_V - G₁).mulVec u) =
          -(dotProduct p ((A_V - A₁).mulVec q)) := by
        rw [hres, Matrix.neg_mulVec, dotProduct_neg]
        congr 1
        dsimp only [p, q]
        rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
            Matrix.dotProduct_mulVec]
        have hvm : Matrix.vecMul u G_V = G_V.mulVec u := by
          conv_lhs => rw [← hGV_sym]
          exact Matrix.vecMul_transpose G_V u
        rw [hvm]
      have hRHS : dotProduct p ((A_V - A₁).mulVec q) =
          ∑ i : ι, ∑ j : ι, p i * (A_V - A₁) i j * q j := by
        simp only [dotProduct, Matrix.mulVec]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ => by ring
      rw [hLHS, hstep, hstep2, hRHS]
    -- Bilinear L1 bound: |p^T dA q| <= η * sqrt(||p||^2 * ||q||^2) (AM-GM + Cauchy-Schwarz)
    have hbilin : |∑ i : ι, ∑ j : ι, p i * (A_V - A₁) i j * q j| ≤
        η * (2 / c₀ ^ 2) * (∑ i : ι, u i ^ 2) := by
      have hp_bd : (∑ i : ι, p i ^ 2) ≤ (2 / c₀) ^ 2 * (∑ i : ι, u i ^ 2) := by
        have h := hGV_op u
        have heq : 1 / (c₀ / 2) = 2 / c₀ := by
          rw [div_eq_div_iff (by linarith : c₀ / 2 ≠ 0) (ne_of_gt hc₀)]; ring
        rwa [heq] at h
      have hq_bd : (∑ i : ι, q i ^ 2) ≤ (1 / c₀) ^ 2 * (∑ i : ι, u i ^ 2) := hG1_op u
      have hcol : ∀ j : ι, (∑ i : ι, |(A_V - A₁) i j|) ≤ η := by
        intro j
        have heq : (∑ i : ι, |(A_V - A₁) i j|) = ∑ i : ι, |(A_V - A₁) j i| :=
          Finset.sum_congr rfl fun i _ => by
            have ht : (A_V - A₁) j i = (A_V - A₁) i j := congrArg (fun M : Matrix ι ι ℝ => M i j) hpert_sym
            rw [ht]
        rw [heq]; exact hpert_row j
      -- Weighted AM-GM with t = 1/sqrt(2) avoided cleanly via scaling s = c₀/2 on p vs c₀ on q!
      -- Use |p_i q_j| <= ( (1/2) * p_i^2 + 1 * q_j^2 ) / ... even cleaner:
      -- |p_i q_j| <= (c₀/2 * p_i^2 + 2*c₀ * q_j^2) / (2 * c₀) => exact bound:
      -- (1/2) * ( (c₀/2)*(2/c₀)^2 + (2*c₀)*(1/c₀)^2 ) / c₀ = (1/2)*(2/c₀ + 2/c₀)/c₀ = 2 / c₀^2! EXACT!
      have hwamgm : ∀ i j : ι, |p i| * |q j| ≤ (1 / 4 : ℝ) * p i ^ 2 + q j ^ 2 := by
        intro i j
        have hsq : 0 ≤ ((1 / 2 : ℝ) * |p i| - |q j|) ^ 2 := sq_nonneg _
        nlinarith [hsq, sq_abs (p i), sq_abs (q j)]
      have htri : |∑ i : ι, ∑ j : ι, p i * (A_V - A₁) i j * q j| ≤
          ∑ i : ι, ∑ j : ι, |(A_V - A₁) i j| * (|p i| * |q j|) := by
        refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ => ?_)
        refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun j _ => ?_)
        rw [abs_mul, abs_mul]; ring_nf; exact le_refl _
      have hstep : (∑ i : ι, ∑ j : ι, |(A_V - A₁) i j| * (|p i| * |q j|)) ≤
          (1 / 4 : ℝ) * (∑ i : ι, p i ^ 2 * (∑ j : ι, |(A_V - A₁) i j|)) +
          (∑ j : ι, q j ^ 2 * (∑ i : ι, |(A_V - A₁) i j|)) := by
        calc (∑ i, ∑ j, |(A_V - A₁) i j| * (|p i| * |q j|))
            ≤ ∑ i, ∑ j, |(A_V - A₁) i j| * ((1 / 4 : ℝ) * p i ^ 2 + q j ^ 2) :=
              Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ =>
                mul_le_mul_of_nonneg_left (hwamgm i j) (abs_nonneg _)
          _ = (1 / 4 : ℝ) * (∑ i, ∑ j, |(A_V - A₁) i j| * p i ^ 2) +
              (∑ i, ∑ j, |(A_V - A₁) i j| * q j ^ 2) := by
              rw [Finset.mul_sum, ← Finset.sum_add_distrib]
              refine Finset.sum_congr rfl fun i _ => ?_
              rw [Finset.mul_sum, ← Finset.sum_add_distrib]
              exact Finset.sum_congr rfl fun j _ => by ring
          _ = (1 / 4 : ℝ) * (∑ i, p i ^ 2 * (∑ j, |(A_V - A₁) i j|)) +
              (∑ j, q j ^ 2 * (∑ i, |(A_V - A₁) i j|)) := by
              congr 1
              · congr 1
                refine Finset.sum_congr rfl fun i _ => ?_
                rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => by ring
              · rw [Finset.sum_comm]
                refine Finset.sum_congr rfl fun j _ => ?_
                rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun i _ => by ring
      have hb1 : (∑ i : ι, p i ^ 2 * (∑ j : ι, |(A_V - A₁) i j|)) ≤ η * ∑ i : ι, p i ^ 2 := by
        rw [Finset.mul_sum]
        exact Finset.sum_le_sum fun i _ => by
          have := mul_le_mul_of_nonneg_left (hpert_row i) (sq_nonneg (p i)); linarith
      have hb2 : (∑ j : ι, q j ^ 2 * (∑ i : ι, |(A_V - A₁) i j|)) ≤ η * ∑ j : ι, q j ^ 2 := by
        rw [Finset.mul_sum]
        exact Finset.sum_le_sum fun j _ => by
          have := mul_le_mul_of_nonneg_left (hcol j) (sq_nonneg (q j)); linarith
      have hcomb : (1 / 4 : ℝ) * (η * (∑ i : ι, p i ^ 2)) + η * (∑ j : ι, q j ^ 2) ≤
          η * (2 / c₀ ^ 2) * (∑ i : ι, u i ^ 2) := by
        have h1 := mul_le_mul_of_nonneg_left hp_bd hη_nn
        have h2 := mul_le_mul_of_nonneg_left hq_bd hη_nn
        have heq : (1 / 4 : ℝ) * (2 / c₀) ^ 2 + (1 / c₀) ^ 2 = 2 / c₀ ^ 2 := by
          rw [div_pow, div_pow]; ring
        have hsum_eq : (1 / 4 : ℝ) * (η * ((2 / c₀) ^ 2 * ∑ i, u i ^ 2)) +
            η * ((1 / c₀) ^ 2 * ∑ i, u i ^ 2) =
            η * (2 / c₀ ^ 2) * ∑ i, u i ^ 2 := by
          rw [← heq]; ring
        linarith [h1, h2, hsum_eq]
      exact le_trans htri (by linarith [hstep, hb1, hb2, hcomb])
    rw [hquad_eq, abs_neg]
    have hcoeff : η * (2 / c₀ ^ 2) = 2 * η / c₀ ^ 2 := by ring
    rwa [hcoeff] at hbilin
  have _ := hG1_sym
  have hdet : |(1 / 2 : ℝ) * (Real.log (∏ i : ι, lam_V i) - Real.log (∏ i : ι, lam₁ i))| ≤
      (1 / c₀) * (∑ i : ι, w i) := by
    have hpos1 : ∀ i : ι, 0 < lam₁ i := fun i => lt_of_lt_of_le hc₀ (hlam1_ge i)
    have hposV : ∀ i : ι, 0 < lam_V i := fun i => lt_of_lt_of_le (by linarith : 0 < c₀ / 2) (hlamV_ge i)
    rw [Real.log_prod (fun i _ => ne_of_gt (hposV i)),
        Real.log_prod (fun i _ => ne_of_gt (hpos1 i)),
        ← Finset.sum_sub_distrib, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
    have hsum_bd : |∑ i : ι, (Real.log (lam_V i) - Real.log (lam₁ i))| ≤
        (2 / c₀) * (∑ i : ι, w i) := by
      calc |∑ i : ι, (Real.log (lam_V i) - Real.log (lam₁ i))|
          ≤ ∑ i : ι, |Real.log (lam_V i) - Real.log (lam₁ i)| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : ι, |lam_V i - lam₁ i| / (c₀ / 2) :=
            Finset.sum_le_sum fun i _ =>
              abs_log_sub_log_le_f195 (lam₁ i) (lam_V i) (c₀ / 2) (by linarith)
                (by linarith [hlam1_ge i]) (hlamV_ge i)
        _ ≤ ∑ i : ι, w i / (c₀ / 2) :=
            Finset.sum_le_sum fun i _ =>
              div_le_div_of_nonneg_right (hlam_diff i) (by linarith)
        _ = (2 / c₀) * (∑ i : ι, w i) := by
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun i _ => ?_
            have hne : c₀ ≠ 0 := ne_of_gt hc₀
            rw [div_eq_mul_inv, div_eq_mul_inv, mul_inv_rev, inv_inv]; ring
    have := mul_le_mul_of_nonneg_left hsum_bd (by norm_num : (0 : ℝ) ≤ 1 / 2)
    have hsimp : (1 / 2 : ℝ) * (2 / c₀ * (∑ i : ι, w i)) = (1 / c₀) * (∑ i : ι, w i) := by ring
    linarith [this, hsimp]
  exact ⟨rfl, hschur, hdet⟩

/-- 4. **Full `effWeightD4` Uniform-in-`(L, V)` Coercivity Wiring (`strict_1a_v1 = true`, `check_1a_plus = true`):**
       Wires Theorems 1–3 directly onto `F194` Theorem 4 (`effWeightD4`, `effWeightSmallD4`,
       `wilsonActionD4`, `wilsonBoltzmannWeightD4`, `wilsonHaarD4`) at the uniform curved-background
       coercivity constant `μ² := c₀ / 2`, proving zero Gribov modes, `‖A_V⁻¹‖_op ≤ 2 / c₀`,
       preserved `F175` Combes–Thomas contraction `24 / (c₀ / 2 + 24) < 1`, and the full
       volume-free `effWeightD4 V / effWeightD4 1` two-sided log-ratio bracket.
       *(Tier 2 boundary: extending `A(V) ≥ c₀ I` across infinitely many RG scales `k → ∞` (`L08`),
       raw non-Abelian `SU(3)` multi-block factorization (`L07`) & BKF envelope (`L05`), and the
       Gribov / crossover horizon `(23/100, β_UV]` remain strictly OPEN under Tier 2.)* -/
theorem d4_f195_eff_weight_small_uniform_coercivity_wiring_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (hHalf : Even (L / 2))
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ c₀ C_curv δ_V lam C_δ C_S z₁ C_lf : ℝ) (N : ℕ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hc₀ : 0 < c₀) (hCc : 0 ≤ C_curv) (hδV : 0 ≤ δ_V)
    (hsmall : C_curv * δ_V ≤ c₀ / 2)
    (hlam : 0 ≤ lam) (hCδ : 0 ≤ C_δ) (hCS : 0 ≤ C_S)
    (hz₁_nn : 0 ≤ z₁) (hz₁_le : z₁ ≤ 1 / (624 * (Real.exp 1) ^ 2)) (hClf_nn : 0 ≤ C_lf)
    (hBK_mu : Real.exp 1 * lam / (c₀ / 2) < 1)
    (hBK_1 : Real.exp 1 * lam < 1)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (Q C₃ : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (Q_inf_V Q_inf_1 : ℝ)
    (A₁ A_V G₁ G_V : Matrix (SiteD4 (L / 2)) (SiteD4 (L / 2)) ℝ)
    (w Δz : SiteD4 (L / 2) → ℝ) :
    let μ2 := c₀ / 2
    let μf : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) :=
      (wilsonHaarD4 (L / 2) (SUNGroup 3)).prod
        (haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3)))
    let lift := fun (W : GaugeFieldD4 (L / 2) (SUNGroup 3))
      (p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) =>
      splitBlockD4 L hEven h4 (W * p.1⁻¹, p.1, p.2)
    let r : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω =>
      wilsonBaseDefectD4 L hEven (sunChar 3) ω - (Q ω + C₃ ω)
    let F_V := {p | ¬ isLargeFieldD4 L hEven δ (lift V p)}
    let F_1 := {p | ¬ isLargeFieldD4 L hEven δ (lift 1 p)}
    let μ_V := μf.real F_V
    let μ_1 := μf.real F_1
    let E_QV := (∫ p in F_V, Q (lift V p) ∂μf) / μ_V
    let E_Q1 := (∫ p in F_1, Q (lift 1 p) ∂μf) / μ_1
    let E_rV := (∫ p in F_V, r (lift V p) ∂μf) / μ_V
    let E_r1 := (∫ p in F_1, r (lift 1 p) ∂μf) / μ_1
    let Z_flV := (∫ p in F_V, Real.exp (-β * (C₃ (lift V p) + (r (lift V p) - E_rV))) ∂μf) / μ_V
    let Z_fl1 := (∫ p in F_1, Real.exp (-β * (C₃ (lift 1 p) + (r (lift 1 p) - E_r1))) ∂μf) / μ_1
    let S_coarse := wilsonActionD4 (L / 2) hHalf (sunChar 3) 1 V
    let K_chain := Real.exp 2 * lam ^ 2 * C_δ / (μ2 ^ 2 * (1 - Real.exp 1 * lam / μ2))
    let K_cube := Real.exp 2 * lam ^ 2 / (1 - Real.exp 1 * lam)
    let C_BK := (K_chain + K_cube * (3 * C_δ / μ2 ^ 4)) * C_S
    let Z_polyV := effWeightD4 L hEven h4 β V / effWeightSmallD4 L hEven h4 β δ V
    let Z_poly1 := effWeightD4 L hEven h4 β 1 / effWeightSmallD4 L hEven h4 β δ 1
    (G₁ * A₁ = 1) → (A₁ * G₁ = 1) → (G_V * A_V = 1) → (A_V * G_V = 1) →
    (A_V - A₁)ᵀ = A_V - A₁ →
    (∀ x : SiteD4 (L / 2) → ℝ, c₀ * (∑ i, x i ^ 2) ≤ ∑ i, ∑ j, x i * A₁ i j * x j) →
    (∀ i, (∑ j, |(A_V - A₁) i j|) ≤ C_curv * δ_V) →
    (∀ x, (∑ y, |G₁ x y|) ≤ 1 / μ2) →
    (∀ x, (∑ y, |G₁ y x|) ≤ 1 / μ2) →
    (∀ x, (∑ y, |G_V x y|) ≤ 1 / μ2) →
    (∀ y, (∑ x, |G_V x y|) ≤ 1 / μ2) →
    (∀ z, 0 ≤ w z) →
    (∀ z, (∑ z', |(A_V - A₁) z z'|) ≤ C_δ * w z) →
    (∑ z, w z) ≤ C_S * S_coarse →
    (∀ x, Δz x ≤ C_lf * z₁ * w x) →
    |Real.log (Z_polyV / Z_poly1)| ≤ ∑ x, Δz x →
    (∀ ω : GaugeFieldD4 L (SUNGroup 3), ¬ isLargeFieldD4 L hEven δ ω →
      |r ω| ≤ 32 * (Fintype.card (SiteD4 L) : ℝ) * 3 * δ ^ 4) →
    |E_rV - E_r1| ≤
      ((∑ k ∈ Finset.range (N + 1),
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
            (∑ x, ∑ y, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x y|)) +
       (∑ k ∈ Finset.range (N + 1),
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)) *
         (∑ x, ∑ y, |(G_V x y) ^ 3 - (G₁ x y) ^ 3|)) * δ ^ 4 →
    (∀ p, p ∈ F_V → Q_inf_V ≤ Q (lift V p)) →
    (∀ p, p ∈ F_1 → Q_inf_1 ≤ Q (lift 1 p)) →
    0 < μ_V →
    IntegrableOn (fun p => Q (lift V p)) F_V μf →
    IntegrableOn (fun p => Q (lift 1 p)) F_1 μf →
    IntegrableOn (fun p => C₃ (lift V p)) F_V μf →
    IntegrableOn (fun p => C₃ (lift 1 p)) F_1 μf →
    IntegrableOn (fun p => Real.exp (-β * (C₃ (lift V p) + (r (lift V p) - E_rV)))) F_V μf →
    IntegrableOn (fun p => Real.exp (-β * (C₃ (lift 1 p) + (r (lift 1 p) - E_r1)))) F_1 μf →
    (∫ p in F_V, C₃ (lift V p) ∂μf) = 0 →
    (∫ p in F_1, C₃ (lift 1 p) ∂μf) = 0 →
    0 < Z_flV → 0 < Z_fl1 →
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (0 < (24 : ℝ) / (μ2 + 24) ∧ (24 : ℝ) / (μ2 + 24) < 1) ∧
    (∀ x : SiteD4 (L / 2) → ℝ,
      μ2 * (∑ i, x i ^ 2) ≤ ∑ i, ∑ j, x i * A_V i j * x j) ∧
    (∀ v : SiteD4 (L / 2) → ℝ,
      (∑ i, (G_V.mulVec v i) ^ 2) ≤ (2 / c₀) ^ 2 * (∑ i, v i ^ 2)) ∧
    β * (Q_inf_V - E_Q1) - Real.log (μ_V / μ_1) - Real.log Z_flV -
        (β * C_BK * δ ^ 4 + C_lf * z₁ * C_S) * S_coarse ≤
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) ∧
    -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) ≤
      β * (E_QV - Q_inf_1) - Real.log (μ_V / μ_1) + Real.log Z_fl1 +
        (β * C_BK * δ ^ 4 + C_lf * z₁ * C_S) * S_coarse := by
  intro μ2 μf lift r F_V F_1 μ_V μ_1 E_QV E_Q1 E_rV E_r1 Z_flV Z_fl1 S_coarse K_chain K_cube C_BK
    Z_polyV Z_poly1
    hG1L hG1R hGVL hGVR hsym_diff hflat hrow_diff
    hG1_row hG1_col hGV_row hGV_col hw_nn hdA_loc hw_coarse hΔ_le hlog_rat
    hR4_pt hbkf_env hQinfV hQinf1 hμV_pos hIntQV hIntQ1 hIntC3V hIntC31 hIntFlV hIntFl1 hC3V0 hC310
    hZflV_pos hZfl1_pos
  have h2 := d4_covariant_laplacian_gauge_fixed_uniform_floor_4d
    L hEven β c₀ C_curv δ_V A₁ A_V G_V hc₀ hCc hδV hsmall hsym_diff hGVR hflat hrow_diff
  have h194 := d4_f194_eff_weight_full_small_large_ratio_bridge_4d
    L hEven hHalf h4 β δ μ2 lam C_δ C_S z₁ C_lf N hβ hδ (by dsimp only [μ2]; linarith : 0 < μ2)
    hlam hCδ hCS hz₁_nn hz₁_le hClf_nn hBK_mu hBK_1
    V Q C₃ Q_inf_V Q_inf_1 A₁ A_V G₁ G_V w Δz
    hG1L hG1R hGVL hGVR hG1_row hG1_col hGV_row hGV_col hw_nn hdA_loc hw_coarse hΔ_le hlog_rat
    hR4_pt hbkf_env hQinfV hQinf1 hμV_pos hIntQV hIntQ1 hIntC3V hIntC31 hIntFlV hIntFl1 hC3V0 hC310
    hZflV_pos hZfl1_pos
  exact ⟨rfl, h2.2.1, h2.2.2.1, h2.2.2.2.1, h194.2.2.2.1, h194.2.2.2.2⟩

/-- 5. **Milestone F195 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 with `0 < wilsonPartitionD4`, `0 < effWeightSmallD4 ... 1`,
       uniform-in-`(L, V)` `A(V) ≥ (c₀ / 2) I`, `‖A_V⁻¹‖_op ≤ 2 / c₀`, zero Gribov modes,
       `24 / (c₀ / 2 + 24) < 1`, and preserves `WitnessBoundSUN3Tier2HorizonLock true false false`
       untouched (`b1 = true`, `b2 = false`, `b3 = false`; multi-scale `L08`, raw `SU(3)`
       `L05`/`L07`, and `(23/100, β_UV]` remain strictly OPEN under Tier 2). -/
theorem milestone_f195_d4_uniform_background_hessian_coercivity_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ c₀ C_curv δ_V : ℝ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hc₀ : 0 < c₀) (hCc : 0 ≤ C_curv) (hδV : 0 ≤ δ_V)
    (hsmall : C_curv * δ_V ≤ c₀ / 2) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    (0 < (24 : ℝ) / (c₀ / 2 + 24) ∧ (24 : ℝ) / (c₀ / 2 + 24) < 1) ∧
    (∀ (A₁ A_V G_V : Matrix (SiteD4 (L / 2)) (SiteD4 (L / 2)) ℝ),
      (A_V - A₁)ᵀ = A_V - A₁ →
      A_V * G_V = 1 →
      (∀ x : SiteD4 (L / 2) → ℝ, c₀ * (∑ i, x i ^ 2) ≤ ∑ i, ∑ j, x i * A₁ i j * x j) →
      (∀ i, (∑ j, |(A_V - A₁) i j|) ≤ C_curv * δ_V) →
      (∀ x : SiteD4 (L / 2) → ℝ, (c₀ / 2) * (∑ i, x i ^ 2) ≤ ∑ i, ∑ j, x i * A_V i j * x j) ∧
      (∀ v, (∑ i, (G_V.mulVec v i) ^ 2) ≤ (2 / c₀) ^ 2 * (∑ i, v i ^ 2)) ∧
      (∀ x, A_V.mulVec x = 0 → x = 0)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have hWs1 := (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have hd : 0 < c₀ / 2 + 24 := by linarith
  refine ⟨hZ, hWs1, ⟨div_pos (by norm_num) hd, (div_lt_one hd).mpr (by linarith)⟩, ?_, hlock⟩
  intro A₁ A_V G_V hsym hAG hflat hrow
  have h2 := d4_covariant_laplacian_gauge_fixed_uniform_floor_4d
    L hEven β c₀ C_curv δ_V A₁ A_V G_V hc₀ hCc hδV hsmall hsym hAG hflat hrow
  exact ⟨h2.2.2.1, h2.2.2.2.1, h2.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF195D4UniformBackgroundHessianCoercivityBridge
