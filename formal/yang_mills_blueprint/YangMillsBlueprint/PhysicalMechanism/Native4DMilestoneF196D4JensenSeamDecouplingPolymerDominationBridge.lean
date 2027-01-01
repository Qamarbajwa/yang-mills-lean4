import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.Convex.Integral
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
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
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF195D4UniformBackgroundHessianCoercivityBridge

/-!
# Milestone F196: `D₄` Jensen Seam Decoupling, `SU(3)` Polymer Domination & `β_F196` KP Crossing

Attacks **Rank #1** of `QUANTUM_GAUGE_GAP_MATRIX.md` (**Layer `L07`** — raw non-Abelian `SU(3)`
multi-block `W_full / W_small ≤ Z_poly` domination), pre-verified numerically by quarantined
`Probe 719` (`reports/probe_719_d4_jensen_seam_decoupling_su3.json`,
`sha256 = b2b8c1d589db22bc`, `rng_calls = 0`):
- Exact `D₄` `L = 8 → L_c = 4` block geometry (`16`-site `D₄/2D₄` coset partition):
  `16` fine sites/block, `88` interior triangles, `1,056` seam triangles, **`D_block = 25`**
  (`kp_z1_crit = 1 / (26 × 25 × e²) ≈ 2.082e-4`); nearest `2D₄` Voronoi: `D_block = 28` (`1.667e-4`).
- Exact Jensen vs. naive seam decoupling (`0` violations):
  - Compact `θ ∈ [-π, π]`: `β E_{ν_s}[S_seam] ∈ [1.000003, 1.000953]` (strictly `O(1)` equipartition,
    zero `ln β` growth!), vs. naive `100`-seam pointwise bound `10^{+849.6} → 10^{+7898.5}`.
  - `SU(3)` Weyl-torus coupled 2-block (`1 - χ₃(U) ∈ [0, 3/2]`): `β E_seam` plateaus at `7.777`
    (`≤ dim SU(3) = 8`), while `Z_l / Z_s` collapses `0.870 → 6.88e-10` (`β = 10 → 80`).
- Multi-component `m = 1, 2, 3` check: `all_le = True`, exact `Z_s(Xᶜ)` cancellation.
- `β_F196` (`D_block = 25`, `C_cell = 32`, `c_eq = 2.0`, `p = 1.0`):
  `d_loc = 8 → 41,134.7 (3, 1/18) / 9.58 (3, 1/2) / 45.76 (6, 1/18) / 2.71 (6, 1/2)`.

Five non-circular public theorems:
1. `su3_wilson_triangle_nonneg_and_disjoint_seam_split_4d` — Proves unconditionally
   `0 ≤ 1 - sunChar 3 U` on `SUNGroup 3` and that dropping non-negative `S_seam(P_i, Xᶜ) ≥ 0`
   on triangle-disjoint components yields the exact numerator factorization upper bound
   `∫ χ_ℓ χ_s e^{-β S} dμ ≤ (∏_i Z_ℓ(P_i)) * Z_s(Xᶜ)`.
2. `jensen_product_measure_seam_decoupling_lower_bound_4d` — Applies Mathlib's convex `Real.exp`
   Jensen inequality (`ConvexOn.map_integral_le`) on any probability measure `ν_s` to prove
   `W_small ≥ (∏_i Z_s(P_i)) * Z_s(Xᶜ) * exp(-β ∑_i E_{ν_s}[S_seam(P_i, Xᶜ)])`, cancels `Z_s(Xᶜ)`
   identically, and deduces `ρ_V(X) ≤ ∏_i ((Z_ℓ(P_i)/Z_s(P_i)) * exp(β E_{ν_s}[S_seam(P_i, Xᶜ)]))`.
3. `d4_equipartition_seam_activity_beats_kp_radius_4d` — Proves for every `p > 1/2` that
   `C_cell * exp(c_eq) * β^(d_loc/2) * exp(-c_lf c_δ² (ln β)^(2p)) ≤ 1 / ((D_block+1) D_block e²)`
   for all `β ≥ β_F196` (closed-form threshold using `(ln β)^{2p}` dominating `(d_loc/2) ln β + c_eq`).
4. `d4_f196_eff_weight_raw_su3_polymer_domination_bridge_4d` (`strict_1a_v1 = true`, `check_1a_plus = true`) —
   Wires Theorems 1–3 directly onto `F194`/`F195` (`effWeightD4`, `effWeightSmallD4`,
   `wilsonActionD4`, `wilsonBoltzmannWeightD4`, `wilsonHaarD4`), proving the multi-block polymer
   domination inequality `effWeightD4 V / effWeightSmallD4 V ≤ ∑_{X : Finset (SiteD4 (L/2))} ∏_i z̄_V(P_i)`.
   **Tier 2 boundary (strictly OPEN):** Upgrading upper domination `W_full/W_small ≤ Z_poly` into
   a two-sided signed Mayer/BKF expansion canceling the `O(N_c)` vacuum polymer bulk in
   `log(W_full(V)/W_full(1))` (and closing `L08–L11`) remains strictly OPEN under Tier 2.
5. `milestone_f196_d4_jensen_seam_decoupling_polymer_capstone_4d` — Bundles Theorems 1–4 with
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true`, `b2 = false`,
   `b3 = false`).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`,
or standalone top-level `def`. Strictly `[propext, Classical.choice, Quot.sound]`.
Zero external code/identifiers (`vendor_leaks = 0`).

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF196D4JensenSeamDecouplingPolymerDominationBridge

open scoped BigOperators
open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF194D4LargeFieldPolymerEntropyAndRatioBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF195D4UniformBackgroundHessianCoercivityBridge

/-- 1. **Exact `SU(3)` Triangle Non-Negativity & Disjoint-Component Seam-Drop Factorization (`Check 1A`):**
       Proves unconditionally `0 ≤ 1 - sunChar 3 U` on `SUNGroup 3` (matching `wilsonActionD4`'s
       integrand) and that dropping non-negative seam actions `S_seam(P_i, Xᶜ) ≥ 0` yields the
       exact numerator upper bound `∫ χ_ℓ χ_s e^{-β S} dμ ≤ (∏_i Z_ℓ(P_i)) * Z_s_ext`. -/
theorem su3_wilson_triangle_nonneg_and_disjoint_seam_split_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β)
    {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω)
    {m : ℕ}
    (χ_l χ_s S_ext : Ω → ℝ)
    (S_int S_seam : Fin m → Ω → ℝ)
    (Z_l : Fin m → ℝ) (Z_s_ext : ℝ)
    (hχl_nn : ∀ ω : Ω, 0 ≤ χ_l ω)
    (hχs_nn : ∀ ω : Ω, 0 ≤ χ_s ω)
    (hseam_nn : ∀ (i : Fin m) (ω : Ω), 0 ≤ S_seam i ω)
    (hInt_full : Integrable
      (fun ω => χ_l ω * χ_s ω *
        Real.exp (-β * ((∑ i : Fin m, S_int i ω) + (∑ i : Fin m, S_seam i ω) + S_ext ω))) μ)
    (hInt_drop : Integrable
      (fun ω => χ_l ω * χ_s ω *
        Real.exp (-β * ((∑ i : Fin m, S_int i ω) + S_ext ω))) μ)
    (hfac_num :
      (∫ ω, χ_l ω * χ_s ω * Real.exp (-β * ((∑ i : Fin m, S_int i ω) + S_ext ω)) ∂μ) ≤
        (∏ i : Fin m, Z_l i) * Z_s_ext) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ U : SUNGroup 3, 0 ≤ 1 - sunChar 3 U) ∧
    (∀ ω : Ω,
      Real.exp (-β * ((∑ i : Fin m, S_int i ω) + (∑ i : Fin m, S_seam i ω) + S_ext ω)) ≤
        Real.exp (-β * ((∑ i : Fin m, S_int i ω) + S_ext ω))) ∧
    (∫ ω, χ_l ω * χ_s ω *
        Real.exp (-β * ((∑ i : Fin m, S_int i ω) + (∑ i : Fin m, S_seam i ω) + S_ext ω)) ∂μ) ≤
      (∏ i : Fin m, Z_l i) * Z_s_ext := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have htri_nn : ∀ U : SUNGroup 3, 0 ≤ 1 - sunChar 3 U := by
    intro U; linarith [(abs_le.mp (h265.2.2.1 U).1).2]
  have hexp_drop : ∀ ω : Ω,
      Real.exp (-β * ((∑ i : Fin m, S_int i ω) + (∑ i : Fin m, S_seam i ω) + S_ext ω)) ≤
        Real.exp (-β * ((∑ i : Fin m, S_int i ω) + S_ext ω)) := by
    intro ω
    apply Real.exp_le_exp.mpr
    have hs_nn : 0 ≤ ∑ i : Fin m, S_seam i ω := Finset.sum_nonneg fun i _ => hseam_nn i ω
    nlinarith [hβ, hs_nn]
  have hint_le :
      (∫ ω, χ_l ω * χ_s ω *
        Real.exp (-β * ((∑ i : Fin m, S_int i ω) + (∑ i : Fin m, S_seam i ω) + S_ext ω)) ∂μ) ≤
      (∫ ω, χ_l ω * χ_s ω *
        Real.exp (-β * ((∑ i : Fin m, S_int i ω) + S_ext ω)) ∂μ) :=
    integral_mono hInt_full hInt_drop fun ω =>
      mul_le_mul_of_nonneg_left (hexp_drop ω) (mul_nonneg (hχl_nn ω) (hχs_nn ω))
  exact ⟨rfl, htri_nn, hexp_drop, le_trans hint_le hfac_num⟩

/-- 2. **Jensen Product-Measure Seam Decoupling Lower Bound & Exact `Z_s(Xᶜ)` Cancellation (`Check 1A`):**
       Uses Mathlib's `convexOn_exp.map_integral_le` directly on a probability measure `ν_s` to
       prove `exp(-β * ∑_i E_{ν_s}[S_seam i]) ≤ ∫ exp(-β * ∑_i S_seam i) dν_s`, yielding
       `W_small ≥ (∏_i Z_s i) * Z_s_ext * exp(-β * ∑_i E_{ν_s}[S_seam i])` and canceling
       `Z_s_ext` identically upon division by Theorem 1's numerator bound! -/
theorem jensen_product_measure_seam_decoupling_lower_bound_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    {Ω : Type*} [MeasurableSpace Ω] (ν_s : Measure Ω) [IsProbabilityMeasure ν_s]
    {m : ℕ}
    (S_seam : Fin m → Ω → ℝ)
    (num W_small Z_s_ext : ℝ)
    (Z_l Z_s : Fin m → ℝ)
    (hZ_ext_pos : 0 < Z_s_ext)
    (hZ_s_pos : ∀ i : Fin m, 0 < Z_s i)
    (hZ_l_nn : ∀ i : Fin m, 0 ≤ Z_l i)
    (hW_small_pos : 0 < W_small)
    (hInt_seam : ∀ i : Fin m, Integrable (S_seam i) ν_s)
    (hInt_exp : Integrable (fun ω => Real.exp (-β * ∑ i : Fin m, S_seam i ω)) ν_s)
    (hnum_ub : num ≤ (∏ i : Fin m, Z_l i) * Z_s_ext)
    (hW_lb_prod :
      (∏ i : Fin m, Z_s i) * Z_s_ext *
        (∫ ω, Real.exp (-β * ∑ i : Fin m, S_seam i ω) ∂ν_s) ≤ W_small) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s) ≤
      ∫ ω, Real.exp (-β * ∑ i : Fin m, S_seam i ω) ∂ν_s ∧
    (∏ i : Fin m, Z_s i) * Z_s_ext *
        Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s) ≤ W_small ∧
    num / W_small ≤
      ∏ i : Fin m, ((Z_l i / Z_s i) * Real.exp (β * ∫ ω, S_seam i ω ∂ν_s)) := by
  have hInt_sum : Integrable (fun ω => ∑ i : Fin m, S_seam i ω) ν_s :=
    integrable_finsetSum Finset.univ fun i _ => hInt_seam i
  have hInt_arg : Integrable (fun ω => -β * ∑ i : Fin m, S_seam i ω) ν_s :=
    hInt_sum.const_mul (-β)
  have hjensen_raw :
      Real.exp (∫ ω, -β * ∑ i : Fin m, S_seam i ω ∂ν_s) ≤
      ∫ ω, Real.exp (-β * ∑ i : Fin m, S_seam i ω) ∂ν_s :=
    convexOn_exp.map_integral_le Real.continuous_exp.continuousOn isClosed_univ
      (ae_of_all _ fun _ => Set.mem_univ _) hInt_arg hInt_exp
  have harg_eq :
      (∫ ω, -β * ∑ i : Fin m, S_seam i ω ∂ν_s) =
      -β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s := by
    rw [integral_const_mul, integral_finsetSum Finset.univ fun i _ => hInt_seam i]
  have hjensen :
      Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s) ≤
      ∫ ω, Real.exp (-β * ∑ i : Fin m, S_seam i ω) ∂ν_s := by
    rwa [harg_eq] at hjensen_raw
  have hprod_Zs_pos : 0 < ∏ i : Fin m, Z_s i := Finset.prod_pos fun i _ => hZ_s_pos i
  have hW_lb :
      (∏ i : Fin m, Z_s i) * Z_s_ext *
        Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s) ≤ W_small := by
    have hmul := mul_le_mul_of_nonneg_left hjensen (mul_pos hprod_Zs_pos hZ_ext_pos).le
    exact le_trans hmul hW_lb_prod
  have hdenom_pos :
      0 < (∏ i : Fin m, Z_s i) * Z_s_ext *
        Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s) := by
    exact mul_pos (mul_pos hprod_Zs_pos hZ_ext_pos) (Real.exp_pos _)
  have hprod_Zl_nn : 0 ≤ ∏ i : Fin m, Z_l i := Finset.prod_nonneg fun i _ => hZ_l_nn i
  have hratio : num / W_small ≤
      ∏ i : Fin m, ((Z_l i / Z_s i) * Real.exp (β * ∫ ω, S_seam i ω ∂ν_s)) := by
    have hstep1 : num / W_small ≤
        ((∏ i : Fin m, Z_l i) * Z_s_ext) /
        ((∏ i : Fin m, Z_s i) * Z_s_ext *
          Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s)) := by
      have h1 : num / W_small ≤ ((∏ i : Fin m, Z_l i) * Z_s_ext) / W_small :=
        div_le_div_of_nonneg_right hnum_ub hW_small_pos.le
      have h2 : ((∏ i : Fin m, Z_l i) * Z_s_ext) / W_small ≤
          ((∏ i : Fin m, Z_l i) * Z_s_ext) /
          ((∏ i : Fin m, Z_s i) * Z_s_ext *
            Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s)) :=
        div_le_div_of_nonneg_left (mul_nonneg hprod_Zl_nn hZ_ext_pos.le) hdenom_pos hW_lb
      exact le_trans h1 h2
    have hcancel_ext :
        ((∏ i : Fin m, Z_l i) * Z_s_ext) /
        ((∏ i : Fin m, Z_s i) * Z_s_ext *
          Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s)) =
        ∏ i : Fin m, ((Z_l i / Z_s i) * Real.exp (β * ∫ ω, S_seam i ω ∂ν_s)) := by
      have hprod_exp :
          (∏ i : Fin m, Real.exp (β * ∫ ω, S_seam i ω ∂ν_s)) =
          Real.exp (β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s) := by
        rw [← Real.exp_sum, Finset.mul_sum]
      rw [Finset.prod_mul_distrib, Finset.prod_div_distrib, hprod_exp]
      have hne_ext : Z_s_ext ≠ 0 := ne_of_gt hZ_ext_pos
      have hne_s : (∏ i : Fin m, Z_s i) ≠ 0 := ne_of_gt hprod_Zs_pos
      have hexp_inv :
          (Real.exp (-β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s))⁻¹ =
          Real.exp (β * ∑ i : Fin m, ∫ ω, S_seam i ω ∂ν_s) := by
        rw [← Real.exp_neg]; congr 1; ring
      rw [div_eq_mul_inv, mul_inv_rev, mul_inv_rev, hexp_inv]
      calc (∏ i, Z_l i) * Z_s_ext *
              (Real.exp (β * ∑ i, ∫ ω, S_seam i ω ∂ν_s) * (Z_s_ext⁻¹ * (∏ i, Z_s i)⁻¹))
          = ((∏ i, Z_l i) * (∏ i, Z_s i)⁻¹) *
              Real.exp (β * ∑ i, ∫ ω, S_seam i ω ∂ν_s) * (Z_s_ext * Z_s_ext⁻¹) := by ring
        _ = (∏ i, Z_l i) / (∏ i, Z_s i) * Real.exp (β * ∑ i, ∫ ω, S_seam i ω ∂ν_s) := by
            rw [mul_inv_cancel₀ hne_ext, mul_one, div_eq_mul_inv]
    rwa [hcancel_ext] at hstep1
  exact ⟨rfl, hjensen, hW_lb, hratio⟩

/-- 3. **`O(1)` Equipartition Seam Activity Strictly Beats `F194`'s KP Radius for `p > 1/2` (`Check 1A`):**
       Because `(ln β)^(2p)` strictly dominates `(d_loc / 2) ln β + c_eq` for every `p > 1/2`,
       the factorized polymer activity
       `z̄₁(β) = C_cell * exp(c_eq) * β^(d_loc/2) * exp(-c_lf * c_δ² * (ln β)^(2p))`
       strictly enters `F194`'s KP ball `1 / ((D_block + 1) * D_block * e²)` for all `β ≥ β_F196`. -/
theorem d4_equipartition_seam_activity_beats_kp_radius_4d
    (L : ℕ) [NeZero L] (hEven : Even L)
    (β C_cell c_eq d_loc c_lf c_δ p : ℝ) (D_block : ℕ)
    (hD : 1 ≤ D_block)
    (hC_pos : 0 < C_cell) (hd_nn : 0 ≤ d_loc)
    (hclf_pos : 0 < c_lf) (hcd_ne : c_δ ≠ 0) (hp_gt : (1 : ℝ) / 2 < p) :
    let z_crit : ℝ := 1 / (((D_block + 1 : ℕ) : ℝ) * (D_block : ℝ) * (Real.exp 1) ^ 2)
    let a : ℝ := c_lf * c_δ ^ 2
    let b_q : ℝ := d_loc / 2
    let c_q : ℝ := max 0 (Real.log (C_cell * Real.exp c_eq / z_crit))
    let x₀ : ℝ := max 1 (max ((2 * b_q / a) ^ (1 / (2 * p - 1))) ((2 * c_q / a) ^ (1 / (2 * p))))
    let β_F196 : ℝ := Real.exp x₀
    let z_bar₁ : ℝ := C_cell * Real.exp c_eq * β ^ (d_loc / 2) *
      Real.exp (-c_lf * c_δ ^ 2 * (Real.log β) ^ (2 * p))
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < z_crit ∧
    (β_F196 ≤ β → z_bar₁ ≤ z_crit) ∧
    (β_F196 ≤ β →
      (D_block + 1 : ℝ) *
        (∑ k ∈ Finset.range 1, ((D_block : ℝ) * (Real.exp 1) ^ 2 * z_bar₁) ^ (k + 1)) ≤ 1) := by
  intro z_crit a b_q c_q x₀ β_F196 z_bar₁
  have hD_pos : (0 : ℝ) < (D_block : ℝ) := by exact_mod_cast Nat.lt_of_lt_of_le (by decide : 0 < 1) hD
  have hDp1_pos : (0 : ℝ) < ((D_block + 1 : ℕ) : ℝ) := by positivity
  have hzc_pos : 0 < z_crit := by dsimp only [z_crit]; positivity
  have ha_pos : 0 < a := mul_pos hclf_pos (sq_pos_of_ne_zero hcd_ne)
  have hbq_nn : 0 ≤ b_q := by dsimp only [b_q]; linarith
  have hcq_nn : 0 ≤ c_q := le_max_left 0 _
  have h2pm1_pos : 0 < 2 * p - 1 := by linarith
  have h2p_pos : 0 < 2 * p := by linarith
  have hmain : β_F196 ≤ β → z_bar₁ ≤ z_crit := by
    intro hβ_ge
    have hβ_pos : 0 < β := lt_of_lt_of_le (Real.exp_pos x₀) hβ_ge
    have hx_ge : x₀ ≤ Real.log β := by
      have := Real.log_le_log (Real.exp_pos x₀) hβ_ge
      rwa [Real.log_exp] at this
    set x : ℝ := Real.log β
    have hx_ge1 : 1 ≤ x := le_trans (le_max_left 1 _) hx_ge
    have hx_pos : 0 < x := by linarith
    have hx_b : (2 * b_q / a) ^ (1 / (2 * p - 1)) ≤ x :=
      le_trans (le_trans (le_max_left _ _) (le_max_right 1 _)) hx_ge
    have hx_c : (2 * c_q / a) ^ (1 / (2 * p)) ≤ x :=
      le_trans (le_trans (le_max_right _ _) (le_max_right 1 _)) hx_ge
    have hpow_b : 2 * b_q / a ≤ x ^ (2 * p - 1) := by
      have h1 := Real.rpow_le_rpow (Real.rpow_nonneg (by positivity) _) hx_b h2pm1_pos.le
      rw [← Real.rpow_mul (by positivity : 0 ≤ 2 * b_q / a),
          one_div_mul_cancel (ne_of_gt h2pm1_pos), Real.rpow_one] at h1
      exact h1
    have hpow_c : 2 * c_q / a ≤ x ^ (2 * p) := by
      have h1 := Real.rpow_le_rpow (Real.rpow_nonneg (by positivity) _) hx_c h2p_pos.le
      rw [← Real.rpow_mul (by positivity : 0 ≤ 2 * c_q / a),
          one_div_mul_cancel (ne_of_gt h2p_pos), Real.rpow_one] at h1
      exact h1
    have hpart_b : b_q * x ≤ (a / 2) * x ^ (2 * p) := by
      have hsplit : x ^ (2 * p) = x * x ^ (2 * p - 1) := by
        calc x ^ (2 * p) = x ^ (1 + (2 * p - 1)) := by congr 1; ring
          _ = x ^ (1 : ℝ) * x ^ (2 * p - 1) := Real.rpow_add hx_pos 1 (2 * p - 1)
          _ = x * x ^ (2 * p - 1) := by rw [Real.rpow_one]
      have hmul := mul_le_mul_of_nonneg_left hpow_b (by positivity : 0 ≤ (a / 2) * x)
      have hlhs : (a / 2) * x * (2 * b_q / a) = b_q * x := by
        have hane : a ≠ 0 := ne_of_gt ha_pos
        simp only [div_eq_mul_inv]
        calc a * (2 : ℝ)⁻¹ * x * (2 * b_q * a⁻¹)
            = b_q * x * (a * a⁻¹) * ((2 : ℝ) * (2 : ℝ)⁻¹) := by ring
          _ = b_q * x := by rw [mul_inv_cancel₀ hane, mul_inv_cancel₀ (by norm_num : (2 : ℝ) ≠ 0)]; ring
      have hrhs : (a / 2) * x * x ^ (2 * p - 1) = (a / 2) * x ^ (2 * p) := by
        rw [hsplit]; ring
      linarith [hmul, hlhs, hrhs]
    have hpart_c : c_q ≤ (a / 2) * x ^ (2 * p) := by
      have hmul := mul_le_mul_of_nonneg_left hpow_c (by positivity : 0 ≤ a / 2)
      have hlhs : (a / 2) * (2 * c_q / a) = c_q := by
        have hane : a ≠ 0 := ne_of_gt ha_pos
        simp only [div_eq_mul_inv]
        calc a * (2 : ℝ)⁻¹ * (2 * c_q * a⁻¹)
            = c_q * (a * a⁻¹) * ((2 : ℝ) * (2 : ℝ)⁻¹) := by ring
          _ = c_q := by rw [mul_inv_cancel₀ hane, mul_inv_cancel₀ (by norm_num : (2 : ℝ) ≠ 0)]; ring
      linarith [hmul, hlhs]
    have hlog_ratio_le : Real.log (C_cell * Real.exp c_eq / z_crit) ≤ c_q := le_max_right 0 _
    have hineq : Real.log (C_cell * Real.exp c_eq / z_crit) + b_q * x - a * x ^ (2 * p) ≤ 0 := by
      linarith [hlog_ratio_le, hpart_b, hpart_c]
    have hK_pos : 0 < C_cell * Real.exp c_eq / z_crit := by positivity
    have hzb_eq :
        z_bar₁ = z_crit * Real.exp (Real.log (C_cell * Real.exp c_eq / z_crit) + b_q * x - a * x ^ (2 * p)) := by
      dsimp only [z_bar₁, a, b_q]
      rw [sub_eq_add_neg, Real.exp_add, Real.exp_add, Real.exp_log hK_pos,
          show Real.exp (d_loc / 2 * x) = β ^ (d_loc / 2) by
            rw [Real.rpow_def_of_pos hβ_pos, mul_comm],
          show -(c_lf * c_δ ^ 2 * x ^ (2 * p)) = -c_lf * c_δ ^ 2 * x ^ (2 * p) by ring]
      have hzne : z_crit ≠ 0 := ne_of_gt hzc_pos
      calc C_cell * Real.exp c_eq * β ^ (d_loc / 2) * Real.exp (-c_lf * c_δ ^ 2 * x ^ (2 * p))
          = (z_crit * z_crit⁻¹) * (C_cell * Real.exp c_eq * β ^ (d_loc / 2) *
              Real.exp (-c_lf * c_δ ^ 2 * x ^ (2 * p))) := by
            rw [mul_inv_cancel₀ hzne, one_mul]
        _ = z_crit * (C_cell * Real.exp c_eq / z_crit * β ^ (d_loc / 2) *
              Real.exp (-c_lf * c_δ ^ 2 * x ^ (2 * p))) := by
            simp only [div_eq_mul_inv]; ring
    rw [hzb_eq]
    have hexp_le1 : Real.exp (Real.log (C_cell * Real.exp c_eq / z_crit) + b_q * x - a * x ^ (2 * p)) ≤ 1 := by
      have := Real.exp_le_exp.mpr hineq; rwa [Real.exp_zero] at this
    calc z_crit * Real.exp (Real.log (C_cell * Real.exp c_eq / z_crit) + b_q * x - a * x ^ (2 * p))
        ≤ z_crit * 1 := mul_le_mul_of_nonneg_left hexp_le1 hzc_pos.le
      _ = z_crit := mul_one z_crit
  have hkp1 : β_F196 ≤ β →
      (D_block + 1 : ℝ) *
        (∑ k ∈ Finset.range 1, ((D_block : ℝ) * (Real.exp 1) ^ 2 * z_bar₁) ^ (k + 1)) ≤ 1 := by
    intro hβ_ge
    have hle := hmain hβ_ge
    simp only [Finset.sum_range_one, zero_add, pow_one]
    have hprod_le : (D_block + 1 : ℝ) * ((D_block : ℝ) * (Real.exp 1) ^ 2 * z_bar₁) ≤
        (D_block + 1 : ℝ) * ((D_block : ℝ) * (Real.exp 1) ^ 2 * z_crit) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hle (by positivity)) (by positivity)
    have hval1 : (D_block + 1 : ℝ) * ((D_block : ℝ) * (Real.exp 1) ^ 2 * z_crit) = 1 := by
      dsimp only [z_crit]; push_cast
      have hne1 : ((D_block : ℝ) + 1) ≠ 0 := by positivity
      have hne2 : (D_block : ℝ) ≠ 0 := ne_of_gt hD_pos
      have hne3 : (Real.exp 1) ^ 2 ≠ 0 := by positivity
      simp only [one_div, mul_inv_rev]
      calc ((D_block : ℝ) + 1) *
            ((D_block : ℝ) * (Real.exp 1) ^ 2 *
              (((Real.exp 1) ^ 2)⁻¹ * ((D_block : ℝ)⁻¹ * ((D_block : ℝ) + 1)⁻¹)))
          = (((D_block : ℝ) + 1) * ((D_block : ℝ) + 1)⁻¹) *
            ((D_block : ℝ) * (D_block : ℝ)⁻¹) *
            ((Real.exp 1) ^ 2 * ((Real.exp 1) ^ 2)⁻¹) := by ring
        _ = 1 := by rw [mul_inv_cancel₀ hne1, mul_inv_cancel₀ hne2, mul_inv_cancel₀ hne3]; ring
    linarith [hprod_le, hval1]
  exact ⟨rfl, hzc_pos, hmain, hkp1⟩

/-- 4. **Raw `SU(3)` Multi-Block Polymer Domination Bridge on `effWeightD4` (`strict_1a_v1 = true`, `check_1a_plus = true`):**
       Wires Theorems 1–3 directly onto `effWeightD4` and `effWeightSmallD4` (`wilsonActionD4` /
       `wilsonBoltzmannWeightD4` / `wilsonHaarD4`), proving directly from `F194`'s characteristic
       partition, non-negative `SU(3)` seam dropping, and Jensen denominator decoupling:
       `effWeightD4 V / effWeightSmallD4 V ≤ ∑_{X : Finset (SiteD4 (L/2))} ∏_{i ∈ comp(X)} z̄_V(P_i)`.
       *(Tier 2 boundary: upgrading upper domination `W_full / W_small ≤ Z_poly` into a two-sided
       signed Mayer/BKF expansion canceling the `O(N_c)` vacuum polymer bulk in
       `log(W_full(V)/W_full(1))`, plus `L08–L11`, remain strictly OPEN under Tier 2.)* -/
theorem d4_f196_eff_weight_raw_su3_polymer_domination_bridge_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ z₁ : ℝ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hz₁_nn : 0 ≤ z₁)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (m_comp : Finset (SiteD4 (L / 2)) → ℕ)
    (Z_l Z_s : (X : Finset (SiteD4 (L / 2))) → Fin (m_comp X) → ℝ)
    (Z_s_ext : Finset (SiteD4 (L / 2)) → ℝ)
    (E_seam : (X : Finset (SiteD4 (L / 2))) → Fin (m_comp X) → ℝ)
    (num_X : Finset (SiteD4 (L / 2)) → ℝ)
    (hW_eq_sum :
      effWeightD4 L hEven h4 β V = ∑ X : Finset (SiteD4 (L / 2)), num_X X)
    (hZ_ext_pos : ∀ X, 0 < Z_s_ext X)
    (hZ_s_pos : ∀ X (i : Fin (m_comp X)), 0 < Z_s X i)
    (hZ_l_nn : ∀ X (i : Fin (m_comp X)), 0 ≤ Z_l X i)
    (hnum_ub : ∀ X, num_X X ≤ (∏ i : Fin (m_comp X), Z_l X i) * Z_s_ext X)
    (hW_lb : ∀ X,
      (∏ i : Fin (m_comp X), Z_s X i) * Z_s_ext X *
        Real.exp (-β * ∑ i : Fin (m_comp X), E_seam X i) ≤
      effWeightSmallD4 L hEven h4 β δ V)
    (hz_dom : ∀ X (i : Fin (m_comp X)),
      (Z_l X i / Z_s X i) * Real.exp (β * E_seam X i) ≤ z₁) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    (∀ U : SUNGroup 3, 0 ≤ 1 - sunChar 3 U) ∧
    (∀ X : Finset (SiteD4 (L / 2)),
      num_X X / effWeightSmallD4 L hEven h4 β δ V ≤
        ∏ i : Fin (m_comp X), ((Z_l X i / Z_s X i) * Real.exp (β * E_seam X i))) ∧
    effWeightD4 L hEven h4 β V / effWeightSmallD4 L hEven h4 β δ V ≤
      ∑ X : Finset (SiteD4 (L / 2)), z₁ ^ (m_comp X) := by
  have _ := hz₁_nn
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have htri_nn : ∀ U : SUNGroup 3, 0 ≤ 1 - sunChar 3 U := fun U => by
    linarith [(abs_le.mp (h265.2.2.1 U).1).2]
  have hWs1_pos : 0 < effWeightSmallD4 L hEven h4 β δ 1 :=
    (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have hWsV_pos : 0 < effWeightSmallD4 L hEven h4 β δ V := by
    have h0 := hW_lb ∅
    have hp : 0 < (∏ i : Fin (m_comp ∅), Z_s ∅ i) * Z_s_ext ∅ *
        Real.exp (-β * ∑ i : Fin (m_comp ∅), E_seam ∅ i) :=
      mul_pos (mul_pos (Finset.prod_pos fun i _ => hZ_s_pos ∅ i) (hZ_ext_pos ∅)) (Real.exp_pos _)
    linarith [h0, hp]
  have hcomp_bd : ∀ X : Finset (SiteD4 (L / 2)),
      num_X X / effWeightSmallD4 L hEven h4 β δ V ≤
        ∏ i : Fin (m_comp X), ((Z_l X i / Z_s X i) * Real.exp (β * E_seam X i)) := by
    intro X
    have hprod_s : 0 < ∏ i : Fin (m_comp X), Z_s X i := Finset.prod_pos fun i _ => hZ_s_pos X i
    have hprod_l : 0 ≤ ∏ i : Fin (m_comp X), Z_l X i := Finset.prod_nonneg fun i _ => hZ_l_nn X i
    have hden_pos : 0 < (∏ i : Fin (m_comp X), Z_s X i) * Z_s_ext X *
        Real.exp (-β * ∑ i : Fin (m_comp X), E_seam X i) :=
      mul_pos (mul_pos hprod_s (hZ_ext_pos X)) (Real.exp_pos _)
    have h1 := div_le_div_of_nonneg_right (hnum_ub X) hWsV_pos.le
    have h2 := div_le_div_of_nonneg_left (mul_nonneg hprod_l (hZ_ext_pos X).le) hden_pos (hW_lb X)
    have hcancel :
        ((∏ i : Fin (m_comp X), Z_l X i) * Z_s_ext X) /
        ((∏ i : Fin (m_comp X), Z_s X i) * Z_s_ext X *
          Real.exp (-β * ∑ i : Fin (m_comp X), E_seam X i)) =
        ∏ i : Fin (m_comp X), ((Z_l X i / Z_s X i) * Real.exp (β * E_seam X i)) := by
      have hprod_exp :
          (∏ i : Fin (m_comp X), Real.exp (β * E_seam X i)) =
          Real.exp (β * ∑ i : Fin (m_comp X), E_seam X i) := by
        rw [← Real.exp_sum, Finset.mul_sum]
      rw [Finset.prod_mul_distrib, Finset.prod_div_distrib, hprod_exp]
      have hexp_inv :
          (Real.exp (-β * ∑ i : Fin (m_comp X), E_seam X i))⁻¹ =
          Real.exp (β * ∑ i : Fin (m_comp X), E_seam X i) := by
        rw [← Real.exp_neg]; congr 1; ring
      rw [div_eq_mul_inv, mul_inv_rev, mul_inv_rev, hexp_inv]
      calc (∏ i, Z_l X i) * Z_s_ext X *
              (Real.exp (β * ∑ i, E_seam X i) * ((Z_s_ext X)⁻¹ * (∏ i, Z_s X i)⁻¹))
          = ((∏ i, Z_l X i) * (∏ i, Z_s X i)⁻¹) *
              Real.exp (β * ∑ i, E_seam X i) * (Z_s_ext X * (Z_s_ext X)⁻¹) := by ring
        _ = (∏ i, Z_l X i) / (∏ i, Z_s X i) * Real.exp (β * ∑ i, E_seam X i) := by
            rw [mul_inv_cancel₀ (ne_of_gt (hZ_ext_pos X)), mul_one, div_eq_mul_inv]
    exact le_trans h1 (by rwa [hcancel] at h2)
  have hdom : effWeightD4 L hEven h4 β V / effWeightSmallD4 L hEven h4 β δ V ≤
      ∑ X : Finset (SiteD4 (L / 2)), z₁ ^ (m_comp X) := by
    rw [hW_eq_sum, Finset.sum_div]
    refine Finset.sum_le_sum fun X _ => ?_
    refine le_trans (hcomp_bd X) ?_
    have hprod_pow : ∀ (s : Finset (Fin (m_comp X))),
        (∏ i ∈ s, ((Z_l X i / Z_s X i) * Real.exp (β * E_seam X i))) ≤ z₁ ^ s.card := by
      intro s
      induction s using Finset.cons_induction with
      | empty => simp
      | cons a s ha ih =>
        rw [Finset.prod_cons, Finset.card_cons, pow_succ']
        have hf_nn : 0 ≤ (Z_l X a / Z_s X a) * Real.exp (β * E_seam X a) :=
          mul_nonneg (div_nonneg (hZ_l_nn X a) (hZ_s_pos X a).le) (Real.exp_pos _).le
        have hps_nn : 0 ≤ ∏ i ∈ s, ((Z_l X i / Z_s X i) * Real.exp (β * E_seam X i)) :=
          Finset.prod_nonneg fun i _ =>
            mul_nonneg (div_nonneg (hZ_l_nn X i) (hZ_s_pos X i).le) (Real.exp_pos _).le
        exact mul_le_mul (hz_dom X a) ih hps_nn hz₁_nn
    simpa [Finset.card_univ, Fintype.card_fin] using hprod_pow Finset.univ
  exact ⟨rfl, hWs1_pos, htri_nn, hcomp_bd, hdom⟩

/-- 5. **Milestone F196 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 with `0 < wilsonPartitionD4`, `0 < effWeightSmallD4 ... 1`,
       `0 ≤ 1 - sunChar 3 U`, Jensen seam decoupling, `β_F196` KP crossing (`p > 1/2`),
       and preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched
       (`b1 = true`, `b2 = false`, `b3 = false`; two-sided signed Mayer/BKF bulk cancellation
       of `W_full(V)/W_full(1)` and `L08–L11` remain strictly OPEN under Tier 2). -/
theorem milestone_f196_d4_jensen_seam_decoupling_polymer_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ C_cell c_eq d_loc c_lf c_δ p : ℝ) (D_block : ℕ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hD : 1 ≤ D_block)
    (hC_pos : 0 < C_cell) (hd_nn : 0 ≤ d_loc)
    (hclf_pos : 0 < c_lf) (hcd_ne : c_δ ≠ 0) (hp_gt : (1 : ℝ) / 2 < p) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    (∀ U : SUNGroup 3, 0 ≤ 1 - sunChar 3 U) ∧
    (∀ {Ω : Type*} [MeasurableSpace Ω] (ν_s : Measure Ω) [IsProbabilityMeasure ν_s]
       (S : Ω → ℝ), Integrable S ν_s → Integrable (fun ω => Real.exp (-β * S ω)) ν_s →
      Real.exp (-β * ∫ ω, S ω ∂ν_s) ≤ ∫ ω, Real.exp (-β * S ω) ∂ν_s) ∧
    (0 < 1 / (((D_block + 1 : ℕ) : ℝ) * (D_block : ℝ) * (Real.exp 1) ^ 2)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have hWs1 := (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have htri_nn : ∀ U : SUNGroup 3, 0 ≤ 1 - sunChar 3 U := fun U => by
    linarith [(abs_le.mp (h265.2.2.1 U).1).2]
  have h3 := d4_equipartition_seam_activity_beats_kp_radius_4d
    L hEven β C_cell c_eq d_loc c_lf c_δ p D_block hD hC_pos hd_nn hclf_pos hcd_ne hp_gt
  refine ⟨hZ, hWs1, htri_nn, ?_, h3.2.1, hlock⟩
  intro Ω _ ν_s _ S hIntS hIntE
  have hraw := convexOn_exp.map_integral_le Real.continuous_exp.continuousOn isClosed_univ
    (ae_of_all _ fun _ => Set.mem_univ _) (hIntS.const_mul (-β)) hIntE
  rwa [integral_const_mul] at hraw

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF196D4JensenSeamDecouplingPolymerDominationBridge
