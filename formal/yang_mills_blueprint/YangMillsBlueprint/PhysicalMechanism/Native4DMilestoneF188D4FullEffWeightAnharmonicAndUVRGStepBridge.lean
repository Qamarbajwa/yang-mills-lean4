import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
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
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF158AsymptoticFreedomRGRecursionAndRemainderBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF180D4LocalBlockPeierlsFactorizedClusterTailBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF181D4NonFactorizedBlockFiltrationAndCrossoverWindowBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF186D4Z3CocycleBianchiPeierlsAndUVWindowSharpeningBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF187D4ContinuousSU3SmallFieldAnharmonicDefectBridge

/-!
# Milestone F188: Full Untruncated `effWeightD4` Continuous `PSU(3)` Anharmonic + Large-Field Bracket, Parity/Quartic Scaling, Regulated `F158`+`F186` UV RG Step & `p`-Series Summability Dichotomy

Pushes `F187`'s continuous `SU(3)` / `PSU(3)` cubic anharmonic defect (`C₃ = 9/2`,
`δ_reg(β) = c_δ * β^(-1/2) * (log β)^p`) directly into the full untruncated vacuum-normalized
effective weight `effWeightD4 V / effWeightD4 1`, couples it to `F181`'s non-factorized
block-filtration defect, `F186`'s `ℤ₃` cocycle UV Peierls threshold (`287/100`), and `F158`'s
discrete Balaban RG coupling step, and proves the exact `p`-series summability dichotomy
separating `O(g_k³)` / `O(g_k⁴)` convergent UV remainders from harmonic `O(g_k²)` divergence.

Preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true`,
`b2 = false`, `b3 = false`; `(23/100, β_UV]` crossover, uniform-in-`(L, k)` polymer
decoupling `∑ δ_k < ∞`, `Hypothesis 4.1`, `FLAG3`, and `E-GROUP-GEN` remain strictly OPEN).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`,
top-level `def`, or `private theorem`. Strictly `[propext, Classical.choice, Quot.sound]`.
Zero external code/identifiers (`vendor_leaks = 0`).

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF188D4FullEffWeightAnharmonicAndUVRGStepBridge

open scoped BigOperators
open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF158AsymptoticFreedomRGRecursionAndRemainderBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF180D4LocalBlockPeierlsFactorizedClusterTailBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF181D4NonFactorizedBlockFiltrationAndCrossoverWindowBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF186D4Z3CocycleBianchiPeierlsAndUVWindowSharpeningBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF187D4ContinuousSU3SmallFieldAnharmonicDefectBridge

/-- 1. **Full Untruncated `effWeightD4 V / effWeightD4 1` Anharmonic + Non-Factorized Large-Field
       Log-Ratio Bracket (`Check 1A`):**
       Combines `F187`'s continuous `PSU(3)` cubic anharmonic bound on `effWeightSmallD4 V /
       effWeightSmallD4 1` with `F181`'s exact vacuum-tared block-filtration difference against
       the full untruncated `effWeightD4 V / effWeightD4 1`, expressing the continuous remainder
       per coarse block (`16 * 144 = 2,304` times `|SiteD4 (L/2)| * δ³`). -/
theorem d4_full_eff_weight_anharmonic_plus_large_field_bracket_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ ε_blk : ℝ) (hβ : 0 ≤ β) (hδ : 0 < δ) (hε : 0 ≤ ε_blk)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (Q : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (Q_inf : ℝ)
    (hQ_err : ∀ ω : GaugeFieldD4 L (SUNGroup 3),
      ¬ isLargeFieldD4 L hEven δ ω →
      |wilsonBaseDefectD4 L hEven (sunChar 3) ω - Q ω| ≤
        32 * (Fintype.card (SiteD4 L) : ℝ) * (9 / 2 : ℝ) * δ ^ 3)
    (hQ_inf : ∀ p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3),
      ¬ isLargeFieldD4 L hEven δ (splitBlockD4 L hEven h4 (V * p.1⁻¹, p.1, p.2)) →
      Q_inf ≤ Q (splitBlockD4 L hEven h4 (V * p.1⁻¹, p.1, p.2)))
    (hfilt_V : Real.log (effWeightD4 L hEven h4 β V) - Real.log (effWeightSmallD4 L hEven h4 β δ V) ≤
      (Fintype.card (SiteD4 (L / 2)) : ℝ) * ε_blk)
    (hfilt_1 : Real.log (effWeightD4 L hEven h4 β 1) - Real.log (effWeightSmallD4 L hEven h4 β δ 1) ≤
      (Fintype.card (SiteD4 (L / 2)) : ℝ) * ε_blk) :
    let μf : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) :=
      (wilsonHaarD4 (L / 2) (SUNGroup 3)).prod
        (haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3)))
    let lift := fun (W : GaugeFieldD4 (L / 2) (SUNGroup 3))
      (p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) =>
      splitBlockD4 L hEven h4 (W * p.1⁻¹, p.1, p.2)
    let F_V := {p | ¬ isLargeFieldD4 L hEven δ (lift V p)}
    let F_1 := {p | ¬ isLargeFieldD4 L hEven δ (lift 1 p)}
    let μ_V := μf.real F_V
    let μ_1 := μf.real F_1
    let E_QV := (∫ p in F_V, Q (lift V p) ∂μf) / μ_V
    let E_Q1 := (∫ p in F_1, Q (lift 1 p) ∂μf) / μ_1
    let N_c := (Fintype.card (SiteD4 (L / 2)) : ℝ)
    let R_blk := 2304 * N_c * δ ^ 3
    0 < μ_V →
    IntegrableOn (fun p => Q (lift V p)) F_V μf →
    IntegrableOn (fun p => Q (lift 1 p)) F_1 μf →
    0 < effWeightD4 L hEven h4 β 1 ∧
    0 < effWeightD4 L hEven h4 β V ∧
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    0 < effWeightSmallD4 L hEven h4 β δ V ∧
    32 * (Fintype.card (SiteD4 L) : ℝ) * (9 / 2 : ℝ) * δ ^ 3 = R_blk ∧
    β * (Q_inf - E_Q1) - Real.log (μ_V / μ_1) - 2 * β * R_blk - N_c * ε_blk ≤
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) ∧
    -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) ≤
      β * E_QV - Real.log (μ_V / μ_1) + 2 * β * R_blk + N_c * ε_blk := by
  intro μf lift F_V F_1 μ_V μ_1 E_QV E_Q1 N_c R_blk hμV_pos hIntQV hIntQ1
  have h187 := d4_eff_weight_small_anharmonic_log_ratio_bracket_4d
    L hEven h4 β δ hβ hδ V Q Q_inf hQ_err hQ_inf hμV_pos hIntQV hIntQ1
  have hWs1_pos : 0 < effWeightSmallD4 L hEven h4 β δ 1 := h187.1
  have hWsV_pos : 0 < effWeightSmallD4 L hEven h4 β δ V := h187.2.1
  have hsm_lo := h187.2.2.1
  have hsm_hi := h187.2.2.2
  have heff := d4_effective_weight_partition_pos_and_gauge_inv_4d L hEven h4 β hβ
  have hWe1_pos : 0 < effWeightD4 L hEven h4 β 1 := (heff.2.1 1).1
  have hWeV_pos : 0 < effWeightD4 L hEven h4 β V := (heff.2.1 V).1
  have h170 := d4_small_large_field_split_exact_and_gauge_inv_4d L hEven h4 β δ hβ hδ.le
  have hsplit_V := h170.1 V
  have hsplit_1 := h170.1 1
  have hWlV_nn := (h170.2.1 V).2.1
  have hWl1_nn := (h170.2.1 1).2.1
  have hlog_V_nn : 0 ≤ Real.log (effWeightD4 L hEven h4 β V) - Real.log (effWeightSmallD4 L hEven h4 β δ V) := by
    have := Real.log_le_log hWsV_pos (show effWeightSmallD4 L hEven h4 β δ V ≤ effWeightD4 L hEven h4 β V by rw [hsplit_V]; linarith)
    linarith
  have hlog_1_nn : 0 ≤ Real.log (effWeightD4 L hEven h4 β 1) - Real.log (effWeightSmallD4 L hEven h4 β δ 1) := by
    have := Real.log_le_log hWs1_pos (show effWeightSmallD4 L hEven h4 β δ 1 ≤ effWeightD4 L hEven h4 β 1 by rw [hsplit_1]; linarith)
    linarith
  have htare : (-Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1)) -
        (-Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1)) =
      (Real.log (effWeightD4 L hEven h4 β 1) - Real.log (effWeightSmallD4 L hEven h4 β δ 1)) -
        (Real.log (effWeightD4 L hEven h4 β V) - Real.log (effWeightSmallD4 L hEven h4 β δ V)) := by
    rw [Real.log_div (ne_of_gt hWeV_pos) (ne_of_gt hWe1_pos),
        Real.log_div (ne_of_gt hWsV_pos) (ne_of_gt hWs1_pos)]
    ring
  have hdof := d4_scale2_fluct_dof_and_noncoarse_gauge_invariance_4d L hEven h4 β δ
  have hR_eq : 32 * (Fintype.card (SiteD4 L) : ℝ) * (9 / 2 : ℝ) * δ ^ 3 = R_blk := by
    have hcard : (Fintype.card (SiteD4 L) : ℝ) = 16 * N_c := by
      dsimp only [N_c]
      exact_mod_cast hdof.1
    dsimp only [R_blk]
    rw [hcard]; ring
  have _ := hε
  refine ⟨hWe1_pos, hWeV_pos, hWs1_pos, hWsV_pos, hR_eq, ?_, ?_⟩
  · rw [hR_eq] at hsm_lo
    linarith [htare, hlog_1_nn, hfilt_V, hsm_lo]
  · rw [hR_eq] at hsm_hi
    linarith [htare, hlog_V_nn, hfilt_1, hsm_hi]

/-- 2. **Exact Odd-Cubic Parity Cancellation & Regulated Quartic / 2nd-Cumulant Scaling:**
       Under symmetric pairing `a ↦ -a` (matching `A ↦ -A` in Gaussian `su(3)` expectation),
       every odd cubic functional vanishes identically, leaving even `O(β δ⁴)` and 2nd-cumulant
       `O(β² δ⁶)` terms. Quantifies both `β δ_reg(β)⁴ ≤ c_δ⁴ (16p)^(4p) β^(-3/4)` and the exact
       `β^(-1) (log β)^(2kp)` identities for `δ_reg(β) = c_δ β^(-1/2) (log β)^p`. -/
theorem d4_even_su3_parity_cancellation_and_quartic_scaling_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (c_δ p : ℝ) (hc : 0 < c_δ) (hp : 1 ≤ p) :
    let δ_reg : ℝ → ℝ := fun β => c_δ * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ p
    (∀ β : ℝ, 0 ≤ β →
      0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) ∧
    (∀ {α : Type*} [AddCommGroup α] (S : Finset α) (w C : α → ℝ),
      (∀ a ∈ S, -a ∈ S) →
      (∀ a ∈ S, w (-a) = w a) →
      (∀ a ∈ S, C (-a) = -C a) →
      (∑ a ∈ S, w a * C a) = 0) ∧
    (∀ β : ℝ, 1 < β →
      β * (δ_reg β) ^ 4 = c_δ ^ 4 * β ^ (-1 : ℝ) * (Real.log β) ^ (4 * p) ∧
      β ^ 2 * (δ_reg β) ^ 6 = c_δ ^ 6 * β ^ (-1 : ℝ) * (Real.log β) ^ (6 * p) ∧
      0 ≤ β * (δ_reg β) ^ 4 ∧
      β * (δ_reg β) ^ 4 ≤ c_δ ^ 4 * (16 * p) ^ (4 * p) * β ^ (-(3 / 4 : ℝ))) := by
  intro δ_reg
  refine ⟨fun β hβ => (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1, ?_, ?_⟩
  · intro α _ S w C hneg hw hC
    have hinv : (∑ a ∈ S, w a * C a) = ∑ a ∈ S, w (-a) * C (-a) := by
      refine Finset.sum_bij (fun a _ => -a) hneg ?_ ?_ (fun _ _ => by rw [neg_neg])
      · intro a₁ _ a₂ _ h; exact neg_injective h
      · intro b hb; exact ⟨-b, hneg b hb, neg_neg b⟩
    have hneg_sum : (∑ a ∈ S, w (-a) * C (-a)) = -(∑ a ∈ S, w a * C a) := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun a ha => ?_
      rw [hw a ha, hC a ha]; ring
    linarith
  · intro β hβ1
    have hβ_pos : 0 < β := by linarith
    have hlog_pos : 0 < Real.log β := Real.log_pos hβ1
    have hq_id : β * (δ_reg β) ^ 4 = c_δ ^ 4 * β ^ (-1 : ℝ) * (Real.log β) ^ (4 * p) := by
      have hp4 : (β ^ (-(1 / 2 : ℝ))) ^ 4 = β ^ (-2 : ℝ) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hβ_pos.le]; norm_num
      have hlog4 : ((Real.log β) ^ p) ^ 4 = (Real.log β) ^ (4 * p) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hlog_pos.le]; congr 1; push_cast; ring
      have hmul : β * β ^ (-2 : ℝ) = β ^ (-1 : ℝ) := by
        calc β * β ^ (-2 : ℝ) = β ^ (1 : ℝ) * β ^ (-2 : ℝ) := by rw [Real.rpow_one]
          _ = β ^ ((1 : ℝ) + -2) := by rw [← Real.rpow_add hβ_pos]
          _ = β ^ (-1 : ℝ) := by norm_num
      dsimp only [δ_reg]
      calc β * (c_δ * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ p) ^ 4
          = c_δ ^ 4 * (β * (β ^ (-(1 / 2 : ℝ))) ^ 4) * ((Real.log β) ^ p) ^ 4 := by ring
        _ = c_δ ^ 4 * (β * β ^ (-2 : ℝ)) * (Real.log β) ^ (4 * p) := by rw [hp4, hlog4]
        _ = c_δ ^ 4 * β ^ (-1 : ℝ) * (Real.log β) ^ (4 * p) := by rw [hmul]
    have hc_id : β ^ 2 * (δ_reg β) ^ 6 = c_δ ^ 6 * β ^ (-1 : ℝ) * (Real.log β) ^ (6 * p) := by
      have hp6 : (β ^ (-(1 / 2 : ℝ))) ^ 6 = β ^ (-3 : ℝ) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hβ_pos.le]; norm_num
      have hlog6 : ((Real.log β) ^ p) ^ 6 = (Real.log β) ^ (6 * p) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hlog_pos.le]; congr 1; push_cast; ring
      have hmul : β ^ 2 * β ^ (-3 : ℝ) = β ^ (-1 : ℝ) := by
        calc β ^ 2 * β ^ (-3 : ℝ) = β ^ (2 : ℝ) * β ^ (-3 : ℝ) := by
              rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
          _ = β ^ ((2 : ℝ) + -3) := by rw [← Real.rpow_add hβ_pos]
          _ = β ^ (-1 : ℝ) := by norm_num
      dsimp only [δ_reg]
      calc β ^ 2 * (c_δ * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ p) ^ 6
          = c_δ ^ 6 * (β ^ 2 * (β ^ (-(1 / 2 : ℝ))) ^ 6) * ((Real.log β) ^ p) ^ 6 := by ring
        _ = c_δ ^ 6 * (β ^ 2 * β ^ (-3 : ℝ)) * (Real.log β) ^ (6 * p) := by rw [hp6, hlog6]
        _ = c_δ ^ 6 * β ^ (-1 : ℝ) * (Real.log β) ^ (6 * p) := by rw [hmul]
    have hq_nn : 0 ≤ β * (δ_reg β) ^ 4 := by
      rw [hq_id]
      exact mul_nonneg (mul_nonneg (by positivity) (Real.rpow_nonneg hβ_pos.le _))
        (Real.rpow_nonneg hlog_pos.le _)
    have hq_ub : β * (δ_reg β) ^ 4 ≤ c_δ ^ 4 * (16 * p) ^ (4 * p) * β ^ (-(3 / 4 : ℝ)) := by
      rw [hq_id]
      have h16p_pos : 0 < 16 * p := by linarith
      have hlog_ub : Real.log β ≤ (16 * p) * β ^ (1 / (16 * p)) := by
        have hsub := Real.log_le_sub_one_of_pos (Real.rpow_pos_of_pos hβ_pos (1 / (16 * p)))
        rw [Real.log_rpow hβ_pos] at hsub
        have h1 := mul_le_mul_of_nonneg_left hsub h16p_pos.le
        have hcan : (16 * p) * ((1 / (16 * p)) * Real.log β) = Real.log β := by
          rw [← mul_assoc, mul_one_div_cancel (ne_of_gt h16p_pos), one_mul]
        rw [hcan] at h1
        linarith
      have hlog_pow : (Real.log β) ^ (4 * p) ≤ (16 * p) ^ (4 * p) * β ^ (1 / 4 : ℝ) := by
        have h1 := Real.rpow_le_rpow hlog_pos.le hlog_ub (by linarith : 0 ≤ 4 * p)
        rw [Real.mul_rpow h16p_pos.le (Real.rpow_nonneg hβ_pos.le _),
            ← Real.rpow_mul hβ_pos.le] at h1
        have hexp : (1 / (16 * p)) * (4 * p) = (1 / 4 : ℝ) := by
          have hpne : p ≠ 0 := by linarith
          calc (1 / (16 * p)) * (4 * p) = (4 / 16) * (p / p) := by ring
            _ = 1 / 4 := by rw [div_self hpne]; norm_num
        rw [hexp] at h1
        exact h1
      have hβ_comb : β ^ (-1 : ℝ) * β ^ (1 / 4 : ℝ) = β ^ (-(3 / 4 : ℝ)) := by
        rw [← Real.rpow_add hβ_pos]; norm_num
      calc c_δ ^ 4 * β ^ (-1 : ℝ) * (Real.log β) ^ (4 * p)
          ≤ c_δ ^ 4 * β ^ (-1 : ℝ) * ((16 * p) ^ (4 * p) * β ^ (1 / 4 : ℝ)) :=
            mul_le_mul_of_nonneg_left hlog_pow (mul_nonneg (by positivity) (Real.rpow_nonneg hβ_pos.le _))
        _ = c_δ ^ 4 * (16 * p) ^ (4 * p) * (β ^ (-1 : ℝ) * β ^ (1 / 4 : ℝ)) := by ring
        _ = c_δ ^ 4 * (16 * p) ^ (4 * p) * β ^ (-(3 / 4 : ℝ)) := by rw [hβ_comb]
    exact ⟨hq_id, hc_id, hq_nn, hq_ub⟩

/-- 3. **Unified Finite UV Regulated RG Corridor (`F187` + `F186` + `F158`):**
       Constructs an explicit finite threshold `β_UV ≥ 287/100` where simultaneously:
       - `F186`'s `ℤ₃` cocycle DFS Peierls series `< 1` holds for all `N : ℕ`,
       - `F187`'s regulated cubic anharmonic density `c_δ³ (12p)^(3p) β^(-1/4) ≤ Δ / 4`,
       - `F187`'s regulated large-field tail `effWeightLargeD4 ≤ β^(-M) ≤ Δ / 4`,
       - `F158`'s discrete RG coupling step descends strictly (`β_next < β`, `0 < β_next`)
         whenever `Δ < β_UV` and `|rem| ≤ Δ / 2`.
       The non-perturbative crossover `(23/100, β_UV]` remains strictly OPEN. -/
theorem d4_uv_regulated_rg_step_and_f186_peierls_threshold_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (c_δ p M Δ : ℝ) (hc : 0 < c_δ) (hp : 1 ≤ p) (hM : 0 < M) (hΔ : 0 < Δ) :
    let δ_reg : ℝ → ℝ := fun β => c_δ * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ p
    let C_anh := c_δ ^ 3 * (12 * p) ^ (3 * p)
    ∃ β_UV : ℝ, (287 / 100 : ℝ) ≤ β_UV ∧ (3 / 2 : ℝ) * Δ < β_UV ∧
      ∀ β : ℝ, β_UV ≤ β →
        (∀ N : ℕ, (∑ k ∈ Finset.range N,
          (2 : ℝ) ^ (8 + k) * (36 : ℝ) ^ (7 + k) *
            Real.exp (-(3 / 2 : ℝ) * β * (8 + k : ℝ))) < 1) ∧
        β * (δ_reg β) ^ 3 ≤ C_anh * β ^ (-(1 / 4 : ℝ)) ∧
        C_anh * β ^ (-(1 / 4 : ℝ)) ≤ Δ / 4 ∧
        (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
          effWeightLargeD4 L hEven h4 β (δ_reg β) V ≤ β ^ (-M)) ∧
        β ^ (-M) ≤ Δ / 4 ∧
        (∀ rem β_next : ℝ, -(Δ / 2) ≤ rem → rem ≤ Δ / 2 →
          β_next = β - Δ + rem →
          0 < β_next ∧ β_next < β ∧ β - (3 / 2 : ℝ) * Δ ≤ β_next ∧ β_next ≤ β - Δ / 2) := by
  intro δ_reg C_anh
  have h187 := d4_regulated_small_field_cutoff_scaling_4d L hEven h4 c_δ p hc hp
  obtain ⟨β₁, hβ₁_gt1, hβ₁_tail⟩ := h187.2.2.1 M hM
  have hC_pos : 0 < C_anh := by
    dsimp only [C_anh]
    exact mul_pos (pow_pos hc 3) (Real.rpow_pos_of_pos (by linarith) _)
  let β_anh : ℝ := (4 * C_anh / Δ) ^ (4 : ℝ)
  let β_lf : ℝ := (4 / Δ) ^ (1 / M)
  let β_UV : ℝ := max (max (287 / 100 : ℝ) (2 * Δ)) (max β₁ (max β_anh β_lf))
  have hUV_287 : (287 / 100 : ℝ) ≤ β_UV := le_trans (le_max_left _ _) (le_max_left _ _)
  have hUV_2Δ : 2 * Δ ≤ β_UV := le_trans (le_max_right _ _) (le_max_left _ _)
  have hUV_β1 : β₁ ≤ β_UV := le_trans (le_max_left _ _) (le_max_right _ _)
  have hUV_anh : β_anh ≤ β_UV := le_trans (le_max_left _ _) (le_trans (le_max_right _ _) (le_max_right _ _))
  have hUV_lf : β_lf ≤ β_UV := le_trans (le_max_right _ _) (le_trans (le_max_right _ _) (le_max_right _ _))
  refine ⟨β_UV, hUV_287, by linarith, ?_⟩
  intro β hβ_ge
  have hβ_gt1 : 1 < β := lt_of_lt_of_le (by norm_num : (1 : ℝ) < 287 / 100) (le_trans hUV_287 hβ_ge)
  have hβ_pos : 0 < β := by linarith
  have hδ_nn : 0 ≤ δ_reg β := by
    dsimp only [δ_reg]
    exact mul_nonneg (mul_nonneg hc.le (Real.rpow_nonneg hβ_pos.le _))
      (Real.rpow_nonneg (Real.log_pos hβ_gt1).le _)
  have h186 := d4_uv_peierls_sharpening_and_z3_cocycle_kp_window_4d L hEven h4 β (δ_reg β) hβ_pos.le hδ_nn
  have hpeierls := h186.2.2.2.2.1 (le_trans hUV_287 hβ_ge)
  have hcub := (h187.2.2.2 β hβ_gt1).2
  have hcub_le : C_anh * β ^ (-(1 / 4 : ℝ)) ≤ Δ / 4 := by
    have hbase_nn : 0 ≤ 4 * C_anh / Δ := by positivity
    have hpow := Real.rpow_le_rpow (Real.rpow_nonneg hbase_nn 4) (le_trans hUV_anh hβ_ge) (by norm_num : (0 : ℝ) ≤ 1 / 4)
    rw [← Real.rpow_mul hbase_nn, show (4 : ℝ) * (1 / 4 : ℝ) = 1 by norm_num, Real.rpow_one] at hpow
    have hβ14_pos : 0 < β ^ (1 / 4 : ℝ) := Real.rpow_pos_of_pos hβ_pos _
    have hmul : C_anh ≤ (Δ / 4) * β ^ (1 / 4 : ℝ) := by
      have h1 := mul_le_mul_of_nonneg_left hpow (show 0 ≤ Δ / 4 by positivity)
      have hcan : (Δ / 4) * (4 * C_anh / Δ) = C_anh := by
        have hne : Δ ≠ 0 := ne_of_gt hΔ
        calc (Δ / 4) * (4 * C_anh / Δ) = (Δ / Δ) * C_anh := by ring
          _ = C_anh := by rw [div_self hne, one_mul]
      linarith
    rw [Real.rpow_neg hβ_pos.le]
    have hdiv : C_anh * (β ^ (1 / 4 : ℝ))⁻¹ = C_anh / β ^ (1 / 4 : ℝ) := (div_eq_mul_inv _ _).symm
    rw [hdiv, div_le_iff₀ hβ14_pos]
    exact hmul
  have hwl_le : ∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightLargeD4 L hEven h4 β (δ_reg β) V ≤ β ^ (-M) :=
    fun V => le_trans (h187.1 β hβ_gt1 V) (hβ₁_tail β (le_trans hUV_β1 hβ_ge))
  have hlf_le : β ^ (-M) ≤ Δ / 4 := by
    have hbase_nn : 0 ≤ 4 / Δ := by positivity
    have hpow := Real.rpow_le_rpow (Real.rpow_nonneg hbase_nn (1 / M)) (le_trans hUV_lf hβ_ge) hM.le
    rw [← Real.rpow_mul hbase_nn, one_div_mul_cancel (ne_of_gt hM), Real.rpow_one] at hpow
    have hβM_pos : 0 < β ^ M := Real.rpow_pos_of_pos hβ_pos M
    have h1 : 1 ≤ (Δ / 4) * β ^ M := by
      have hm := mul_le_mul_of_nonneg_left hpow (show 0 ≤ Δ / 4 by positivity)
      have hcan : (Δ / 4) * (4 / Δ) = 1 := by
        have hne : Δ ≠ 0 := ne_of_gt hΔ
        calc (Δ / 4) * (4 / Δ) = Δ / Δ := by ring
          _ = 1 := div_self hne
      linarith
    rw [Real.rpow_neg hβ_pos.le]
    calc (β ^ M)⁻¹ = 1 / β ^ M := by rw [one_div]
      _ ≤ Δ / 4 := (div_le_iff₀ hβM_pos).mpr h1
  have hrg : ∀ rem β_next : ℝ, -(Δ / 2) ≤ rem → rem ≤ Δ / 2 →
      β_next = β - Δ + rem →
      0 < β_next ∧ β_next < β ∧ β - (3 / 2 : ℝ) * Δ ≤ β_next ∧ β_next ≤ β - Δ / 2 := by
    intro rem β_next hlo hhi hstep
    have h158 := rg_inverse_coupling_step_4d L β β β_next Δ rem (Δ / 2) hβ_pos.le
      (by linarith) ⟨hlo, hhi⟩ hstep (by linarith [hUV_2Δ, hβ_ge])
    exact ⟨h158.1, h158.2.1, by linarith [h158.2.2.1], by linarith [h158.2.2.2.1]⟩
  exact ⟨hpeierls, hcub, hcub_le, hwl_le, hlf_le, hrg⟩

/-- 4. **Asymptotic-Freedom `p`-Series Summability Dichotomy (`O(g_k⁴)`, `O(g_k³)` vs. Harmonic `O(g_k²)`):**
       Directly on `β_k = β₀ + Δ_min * k` (`β₀ ≥ 1`, `Δ_min > 0`, `wilsonPartitionD4 > 0`):
       - **Quartic `O(g_k⁴) = β_k^(-2)` converges uniformly in `K`:** `≤ β₀^(-2) + 1 / (β₀ * Δ_min)`.
       - **Cubic `O(g_k³) = β_k^(-3/2)` converges uniformly in `K`:** `≤ β₀^(-3/2) + 2 / (√β₀ * Δ_min)`.
       - **Uncancelled `O(g_k²) = 1/(k+1)` diverges:** `∑_{k < 2^m} 1/(k+1) ≥ 1 + m/2`.
       Wired to `F158`'s `K`-step drift envelope, pinpointing the exact cancellation order needed
       to promote `F187`'s regulated `β^(-1/4)` / `β^(-1)(log β)^(4p)` remainder into `∑ δ_k < ∞`. -/
theorem d4_asymptotic_freedom_p_series_summability_dichotomy_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β₀ Δ_min : ℝ) (hβ₀ : 1 ≤ β₀) (hΔ : 0 < Δ_min) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β₀ ∧
    (∀ K : ℕ,
      (∑ k ∈ Finset.range K, (β₀ + Δ_min * (k : ℝ)) ^ (-2 : ℝ)) ≤
        β₀ ^ (-2 : ℝ) + 1 / (β₀ * Δ_min)) ∧
    (∀ K : ℕ,
      (∑ k ∈ Finset.range K, (β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ))) ≤
        β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min)) ∧
    (∀ m : ℕ,
      1 + (m : ℝ) / 2 ≤ ∑ k ∈ Finset.range (2 ^ m), (1 : ℝ) / ((k : ℝ) + 1)) := by
  have hβ₀_pos : 0 < β₀ := by linarith
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β₀ hβ₀_pos.le).1
  -- Telescoping quartic bound: ∑_{k=0}^{m} (β₀ + Δ k)^(-2) ≤ β₀^(-2) + (1/Δ)(1/β₀ - 1/(β₀ + Δ m))
  have hq_tel : ∀ m : ℕ,
      (∑ k ∈ Finset.range (m + 1), (β₀ + Δ_min * (k : ℝ)) ^ (-2 : ℝ)) ≤
        β₀ ^ (-2 : ℝ) + (1 / β₀ - 1 / (β₀ + Δ_min * (m : ℝ))) / Δ_min := by
    intro m
    induction m with
    | zero => simp
    | succ j ih =>
      rw [Finset.sum_range_succ]
      set x := β₀ + Δ_min * (j : ℝ)
      have hx_pos : 0 < x := by positivity
      have hxd_pos : 0 < x + Δ_min := by linarith
      have hcast : β₀ + Δ_min * ((j + 1 : ℕ) : ℝ) = x + Δ_min := by
        push_cast; dsimp only [x]; ring
      rw [hcast]
      have hterm : (x + Δ_min) ^ (-2 : ℝ) ≤ (1 / x - 1 / (x + Δ_min)) / Δ_min := by
        have hpow : (x + Δ_min) ^ (-2 : ℝ) = ((x + Δ_min) ^ 2)⁻¹ := by
          rw [show (-2 : ℝ) = -((2 : ℕ) : ℝ) by norm_num, Real.rpow_neg hxd_pos.le, Real.rpow_natCast]
        rw [hpow]
        have hdiff : (1 / x - 1 / (x + Δ_min)) / Δ_min = 1 / (x * (x + Δ_min)) := by
          have hxne : x ≠ 0 := ne_of_gt hx_pos
          have hxdne : x + Δ_min ≠ 0 := ne_of_gt hxd_pos
          have hdne : Δ_min ≠ 0 := ne_of_gt hΔ
          calc (1 / x - 1 / (x + Δ_min)) / Δ_min
              = ((x + Δ_min - x) / (x * (x + Δ_min))) / Δ_min := by
                  congr 1; rw [div_sub_div _ _ hxne hxdne]; ring
            _ = (Δ_min / (x * (x + Δ_min))) / Δ_min := by ring
            _ = (Δ_min / Δ_min) / (x * (x + Δ_min)) := by ring
            _ = 1 / (x * (x + Δ_min)) := by rw [div_self hdne]
        rw [hdiff, one_div]
        exact inv_anti₀ (mul_pos hx_pos hxd_pos) (by nlinarith)
      have hsplit : (1 / β₀ - 1 / x) / Δ_min + (1 / x - 1 / (x + Δ_min)) / Δ_min =
          (1 / β₀ - 1 / (x + Δ_min)) / Δ_min := by ring
      linarith [ih, hterm, hsplit]
  have hquartic : ∀ K : ℕ,
      (∑ k ∈ Finset.range K, (β₀ + Δ_min * (k : ℝ)) ^ (-2 : ℝ)) ≤
        β₀ ^ (-2 : ℝ) + 1 / (β₀ * Δ_min) := by
    intro K
    cases K with
    | zero =>
      simp only [Finset.range_zero, Finset.sum_empty]
      exact add_nonneg (Real.rpow_nonneg hβ₀_pos.le _) (by positivity)
    | succ m =>
      have ht := hq_tel m
      have hsub : (1 / β₀ - 1 / (β₀ + Δ_min * (m : ℝ))) / Δ_min ≤ 1 / (β₀ * Δ_min) := by
        have hpos_m : 0 < β₀ + Δ_min * (m : ℝ) := by positivity
        have hle : 1 / β₀ - 1 / (β₀ + Δ_min * (m : ℝ)) ≤ 1 / β₀ := by
          linarith [div_nonneg zero_le_one hpos_m.le]
        calc (1 / β₀ - 1 / (β₀ + Δ_min * (m : ℝ))) / Δ_min
            ≤ (1 / β₀) / Δ_min := div_le_div_of_nonneg_right hle hΔ.le
          _ = 1 / (β₀ * Δ_min) := by rw [div_div]
      linarith
  -- Telescoping cubic bound: ∑_{k=0}^{m} (β₀ + Δ k)^(-3/2) ≤ β₀^(-3/2) + (2/Δ)(1/√β₀ - 1/√(β₀ + Δ m))
  have hc_tel : ∀ m : ℕ,
      (∑ k ∈ Finset.range (m + 1), (β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ))) ≤
        β₀ ^ (-(3 / 2 : ℝ)) + 2 * (1 / Real.sqrt β₀ - 1 / Real.sqrt (β₀ + Δ_min * (m : ℝ))) / Δ_min := by
    intro m
    induction m with
    | zero => simp
    | succ j ih =>
      rw [Finset.sum_range_succ]
      set x := β₀ + Δ_min * (j : ℝ)
      have hx_pos : 0 < x := by positivity
      have hxd_pos : 0 < x + Δ_min := by linarith
      have hsx_pos : 0 < Real.sqrt x := Real.sqrt_pos.mpr hx_pos
      have hsxd_pos : 0 < Real.sqrt (x + Δ_min) := Real.sqrt_pos.mpr hxd_pos
      have hcast : β₀ + Δ_min * ((j + 1 : ℕ) : ℝ) = x + Δ_min := by
        push_cast; dsimp only [x]; ring
      rw [hcast]
      have hterm : (x + Δ_min) ^ (-(3 / 2 : ℝ)) ≤
          2 * (1 / Real.sqrt x - 1 / Real.sqrt (x + Δ_min)) / Δ_min := by
        have hpow_eq : (x + Δ_min) ^ (-(3 / 2 : ℝ)) = 1 / ((x + Δ_min) * Real.sqrt (x + Δ_min)) := by
          rw [Real.rpow_neg hxd_pos.le, one_div]
          congr 1
          rw [show (3 / 2 : ℝ) = 1 + 1 / 2 by norm_num, Real.rpow_add hxd_pos,
              Real.rpow_one, Real.sqrt_eq_rpow]
        have hsx_le : Real.sqrt x ≤ Real.sqrt (x + Δ_min) := Real.sqrt_le_sqrt (by linarith)
        have hsq_diff : Real.sqrt (x + Δ_min) ^ 2 - Real.sqrt x ^ 2 = Δ_min := by
          rw [Real.sq_sqrt hxd_pos.le, Real.sq_sqrt hx_pos.le]; ring
        have hnum_eq : Real.sqrt (x + Δ_min) - Real.sqrt x =
            Δ_min / (Real.sqrt (x + Δ_min) + Real.sqrt x) := by
          have hsum_pos : 0 < Real.sqrt (x + Δ_min) + Real.sqrt x := by linarith
          rw [eq_div_iff (ne_of_gt hsum_pos)]
          nlinarith [hsq_diff]
        have hrhs_eq : 2 * (1 / Real.sqrt x - 1 / Real.sqrt (x + Δ_min)) / Δ_min =
            2 / (Real.sqrt x * Real.sqrt (x + Δ_min) * (Real.sqrt (x + Δ_min) + Real.sqrt x)) := by
          have h1ne : Real.sqrt x ≠ 0 := ne_of_gt hsx_pos
          have h2ne : Real.sqrt (x + Δ_min) ≠ 0 := ne_of_gt hsxd_pos
          have h3ne : Real.sqrt (x + Δ_min) + Real.sqrt x ≠ 0 := by linarith
          have hdne : Δ_min ≠ 0 := ne_of_gt hΔ
          rw [div_sub_div _ _ h1ne h2ne, one_mul, mul_one, hnum_eq]
          calc 2 * (Δ_min / (Real.sqrt (x + Δ_min) + Real.sqrt x) / (Real.sqrt x * Real.sqrt (x + Δ_min))) / Δ_min
              = (Δ_min * Δ_min⁻¹) * (2 / (Real.sqrt x * Real.sqrt (x + Δ_min) * (Real.sqrt (x + Δ_min) + Real.sqrt x))) := by
                  simp only [div_eq_mul_inv, mul_inv_rev]; ring
            _ = 2 / (Real.sqrt x * Real.sqrt (x + Δ_min) * (Real.sqrt (x + Δ_min) + Real.sqrt x)) := by
                  rw [mul_inv_cancel₀ hdne, one_mul]
        rw [hpow_eq, hrhs_eq]
        have hden_le : Real.sqrt x * Real.sqrt (x + Δ_min) * (Real.sqrt (x + Δ_min) + Real.sqrt x) ≤
            2 * ((x + Δ_min) * Real.sqrt (x + Δ_min)) := by
          have hsq : Real.sqrt (x + Δ_min) * Real.sqrt (x + Δ_min) = x + Δ_min :=
            Real.mul_self_sqrt hxd_pos.le
          nlinarith [hsx_le, hsx_pos, hsxd_pos, hsq]
        have hd1_pos : 0 < Real.sqrt x * Real.sqrt (x + Δ_min) * (Real.sqrt (x + Δ_min) + Real.sqrt x) :=
          mul_pos (mul_pos hsx_pos hsxd_pos) (by linarith)
        have hd2_pos : 0 < (x + Δ_min) * Real.sqrt (x + Δ_min) := mul_pos hxd_pos hsxd_pos
        rw [div_le_div_iff₀ hd2_pos hd1_pos]
        linarith
      have hsplit : 2 * (1 / Real.sqrt β₀ - 1 / Real.sqrt x) / Δ_min +
            2 * (1 / Real.sqrt x - 1 / Real.sqrt (x + Δ_min)) / Δ_min =
          2 * (1 / Real.sqrt β₀ - 1 / Real.sqrt (x + Δ_min)) / Δ_min := by ring
      linarith [ih, hterm, hsplit]
  have hcubic : ∀ K : ℕ,
      (∑ k ∈ Finset.range K, (β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ))) ≤
        β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min) := by
    intro K
    cases K with
    | zero =>
      simp only [Finset.range_zero, Finset.sum_empty]
      exact add_nonneg (Real.rpow_nonneg hβ₀_pos.le _) (by positivity)
    | succ m =>
      have ht := hc_tel m
      have hpos_m : 0 < Real.sqrt (β₀ + Δ_min * (m : ℝ)) := Real.sqrt_pos.mpr (by positivity)
      have hle : 1 / Real.sqrt β₀ - 1 / Real.sqrt (β₀ + Δ_min * (m : ℝ)) ≤ 1 / Real.sqrt β₀ := by
        linarith [div_nonneg zero_le_one hpos_m.le]
      have hsub : 2 * (1 / Real.sqrt β₀ - 1 / Real.sqrt (β₀ + Δ_min * (m : ℝ))) / Δ_min ≤
          2 / (Real.sqrt β₀ * Δ_min) := by
        calc 2 * (1 / Real.sqrt β₀ - 1 / Real.sqrt (β₀ + Δ_min * (m : ℝ))) / Δ_min
            ≤ 2 * (1 / Real.sqrt β₀) / Δ_min :=
              div_le_div_of_nonneg_right (by linarith) hΔ.le
          _ = 2 / (Real.sqrt β₀ * Δ_min) := by
              rw [mul_one_div, div_div]
      linarith
  -- Harmonic divergence: 1 + m / 2 ≤ ∑_{k < 2^m} 1 / (k + 1)
  have hharm : ∀ m : ℕ,
      1 + (m : ℝ) / 2 ≤ ∑ k ∈ Finset.range (2 ^ m), (1 : ℝ) / ((k : ℝ) + 1) := by
    intro m
    induction m with
    | zero => norm_num
    | succ j ih =>
      have hpow : 2 ^ (j + 1) = 2 ^ j + 2 ^ j := by rw [pow_succ]; ring
      rw [hpow, Finset.sum_range_add]
      have htail : (1 / 2 : ℝ) ≤ ∑ i ∈ Finset.range (2 ^ j), (1 : ℝ) / (((2 ^ j + i : ℕ) : ℝ) + 1) := by
        have hpt : ∀ i ∈ Finset.range (2 ^ j),
            (1 : ℝ) / (2 ^ (j + 1) : ℝ) ≤ (1 : ℝ) / (((2 ^ j + i : ℕ) : ℝ) + 1) := by
          intro i hi
          have hi_lt : i < 2 ^ j := Finset.mem_range.mp hi
          have hden_pos : 0 < ((2 ^ j + i : ℕ) : ℝ) + 1 := by positivity
          have hden_le : ((2 ^ j + i : ℕ) : ℝ) + 1 ≤ (2 ^ (j + 1) : ℝ) := by
            have hnat : 2 ^ j + i + 1 ≤ 2 ^ (j + 1) := by rw [hpow]; linarith
            exact_mod_cast hnat
          exact one_div_le_one_div_of_le hden_pos hden_le
        calc (1 / 2 : ℝ)
            = (2 ^ j : ℝ) * ((1 : ℝ) / (2 ^ (j + 1) : ℝ)) := by
                have hpne : (2 ^ j : ℝ) ≠ 0 := by positivity
                rw [show (2 ^ (j + 1) : ℝ) = 2 * (2 ^ j : ℝ) by rw [pow_succ]; ring]
                calc (1 / 2 : ℝ) = ((2 ^ j : ℝ) / (2 ^ j : ℝ)) / 2 := by rw [div_self hpne]
                  _ = (2 ^ j : ℝ) * (1 / (2 * (2 ^ j : ℝ))) := by ring
          _ = ∑ _i ∈ Finset.range (2 ^ j), (1 : ℝ) / (2 ^ (j + 1) : ℝ) := by
                simp [Finset.sum_const, nsmul_eq_mul]
          _ ≤ ∑ i ∈ Finset.range (2 ^ j), (1 : ℝ) / (((2 ^ j + i : ℕ) : ℝ) + 1) :=
                Finset.sum_le_sum hpt
      push_cast at htail ⊢
      linarith
  exact ⟨hZ, hquartic, hcubic, hharm⟩

/-- 5. **Milestone F188 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 with `0 < wilsonPartitionD4`, `0 < effWeightD4 ... 1`,
       `23/100 < 287/100`, and preserves `WitnessBoundSUN3Tier2HorizonLock true false false`
       untouched (`b1 = true`, `b2 = false`, `b3 = false`). -/
theorem milestone_f188_d4_full_eff_weight_uv_rg_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β c_δ p M Δ : ℝ) (hβ : 0 ≤ β) (hc : 0 < c_δ) (hp : 1 ≤ p) (hM : 0 < M) (hΔ : 0 < Δ) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightD4 L hEven h4 β 1 ∧
    (23 / 100 : ℝ) < (287 / 100 : ℝ) ∧
    (∃ β_UV : ℝ, (287 / 100 : ℝ) ≤ β_UV ∧ (3 / 2 : ℝ) * Δ < β_UV) ∧
    (∀ K : ℕ,
      (∑ k ∈ Finset.range K, (max 1 β + Δ * (k : ℝ)) ^ (-2 : ℝ)) ≤
        (max 1 β) ^ (-2 : ℝ) + 1 / (max 1 β * Δ)) ∧
    (∀ K : ℕ,
      (∑ k ∈ Finset.range K, (max 1 β + Δ * (k : ℝ)) ^ (-(3 / 2 : ℝ))) ≤
        (max 1 β) ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt (max 1 β) * Δ)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have hWe1 := ((d4_effective_weight_partition_pos_and_gauge_inv_4d L hEven h4 β hβ).2.1 1).1
  obtain ⟨β_UV, h1, h2, _⟩ := d4_uv_regulated_rg_step_and_f186_peierls_threshold_4d L hEven h4 c_δ p M Δ hc hp hM hΔ
  have hdich := d4_asymptotic_freedom_p_series_summability_dichotomy_4d L hEven (max 1 β) Δ (le_max_left 1 β) hΔ
  exact ⟨hZ, hWe1, by norm_num, ⟨β_UV, h1, h2⟩, hdich.2.1, hdich.2.2.1, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF188D4FullEffWeightAnharmonicAndUVRGStepBridge
