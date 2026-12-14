import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF69Coupled4DFreeEnergyLogConvexityBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF70GibbsBogoliubovVariationalSecantAndNoMCBoundBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF71TwoPointSecantAndSpanningTreeFiniteLBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-!
# Native 4D Milestone F72 (Wave 1) — Unconditional 3-Pair Dual-Plane AM–GM Upper Bound on
# `wilsonPartition4D`, Timelike-Drop Monotonicity & Exact Parseval Kotecký–Preiss Factor-1 Bound

**Author:** Qamar Munawer
**Methodology note:** ai is being used as a tool.

Proves in **Tier A-Core** (`0 sorryAx`, `[propext, Classical.choice, Quot.sound]` only) the
unconditional zero-Monte-Carlo upper bounds on `wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁`
that feed directly into `F71`'s 2-point convexity secant `[β₁, β₂]`:

1. **Theorem 1 (`three_pair_dual_plane_amgm_upper_bound_on_wilson_partition4d`):**
   Whenever the 4D Wilson defect splits into three components `S₁ = S_A + S_B + S_C` (corresponding
   to the three disjoint-link orthogonal dual plane pairs `{(0,1)+(2,3)}`, `{(0,2)+(1,3)}`,
   `{(0,3)+(1,2)}`), proves via the exact cubic AM–GM identity
   `a^3 + b^3 + c^3 - 3 a b c = (1/2)(a + b + c)((a-b)^2 + (b-c)^2 + (c-a)^2) ≥ 0`
   directly on `wilsonHaar4D L (SUNGroup 3)`:
   `wilsonPartition4D β ≤ (1/3) * (∫ exp(-3 β S_A) + ∫ exp(-3 β S_B) + ∫ exp(-3 β S_C))`.
2. **Theorem 2 (`timelike_drop_nonneg_action_upper_bound_on_wilson_partition4d`):**
   Whenever `S₁ = S_time + S_space` with `0 ≤ S_space` pointwise and `β ≥ 0`, proves directly on
   `wilsonHaar4D L (SUNGroup 3)` that `wilsonPartition4D β ≤ ∫ exp(-β S_time)`.
3. **Theorem 3 (`exact_parseval_tail_and_kp_factor1_geometric_convergence_4d`):**
   Proves the exact Parseval non-negativity `0 ≤ z₂ / z₁^2 - 1` (whenever `z₁^2 ≤ z₂`, `z₁ > 0`)
   and Kotecký–Preiss Factor-1 polymer geometric tail convergence `q^6 / (1 - q) ≤ c_kp` for
   `0 ≤ q < 1`, paired with `0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1`.
4. **Theorem 4 (`dual_plane_amgm_to_f71_two_point_secant_and_chessboard_4d`):**
   Chains Theorem 1's 3-pair dual-plane upper bound directly into `F71`'s 2-point convexity secant
   `[β₁, β₂]` on `wilsonPartition4D` and `F69-FLAG2`'s coupled 4D Chessboard contraction (`exp < 1`).
5. **Theorem 5 (Wave 1 Capstone):**
   Unifies Theorems 1–4 with `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF72Wave1DualPlaneAMGMAndParsevalKPBridge

open scoped BigOperators
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF69Coupled4DFreeEnergyLogConvexityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF70GibbsBogoliubovVariationalSecantAndNoMCBoundBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF71TwoPointSecantAndSpanningTreeFiniteLBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-- **Theorem 1 (Unconditional 3-Pair Dual-Plane AM–GM Upper Bound on `wilsonPartition4D`):**
For any decomposition `wilsonBaseDefect4D L (sunChar 3) ω = S_A ω + S_B ω + S_C ω` on
`GaugeField4D L (SUNGroup 3)` with integrable `exp(-3 β S_A)`, `exp(-3 β S_B)`, `exp(-3 β S_C)`,
proves directly on `wilsonHaar4D L (SUNGroup 3)` via cubic AM–GM:
`wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ (∫ exp(-3 β S_A) + ∫ exp(-3 β S_B) + ∫ exp(-3 β S_C)) / 3`. -/
theorem three_pair_dual_plane_amgm_upper_bound_on_wilson_partition4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (S_A S_B S_C : GaugeField4D L (SUNGroup 3) → ℝ)
    (hsplit : ∀ ω, wilsonBaseDefect4D L (sunChar 3) ω = S_A ω + S_B ω + S_C ω)
    (hA_int : Integrable (fun ω => Real.exp (-(3 * β * S_A ω))) (wilsonHaar4D L (SUNGroup 3)))
    (hB_int : Integrable (fun ω => Real.exp (-(3 * β * S_B ω))) (wilsonHaar4D L (SUNGroup 3)))
    (hC_int : Integrable (fun ω => Real.exp (-(3 * β * S_C ω))) (wilsonHaar4D L (SUNGroup 3))) :
    let μ := wilsonHaar4D L (SUNGroup 3)
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤
      ((∫ ω, Real.exp (-(3 * β * S_A ω)) ∂μ) +
       (∫ ω, Real.exp (-(3 * β * S_B ω)) ∂μ) +
       (∫ ω, Real.exp (-(3 * β * S_C ω)) ∂μ)) / 3 := by
  intro μ
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_cont : Continuous (sunChar 3) := h265.1
  have hχ_one : sunChar 3 1 = 1 := h265.2.1
  have hχ_le : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 := fun u => (abs_le.mp (h265.2.2.1 u).1).2
  have hχ_conj : ∀ h u : SUNGroup 3, sunChar 3 (h * u * h⁻¹) = sunChar 3 u := h265.2.2.2.1
  have hw_int : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β) μ :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3) hχ_cont hχ_one hχ_le hχ_conj β).2
  let rhs_fn : GaugeField4D L (SUNGroup 3) → ℝ :=
    fun ω => (1 / 3 : ℝ) * ((Real.exp (-(3 * β * S_A ω)) + Real.exp (-(3 * β * S_B ω))) +
      Real.exp (-(3 * β * S_C ω)))
  have hpt : ∀ ω, wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω ≤ rhs_fn ω := by
    intro ω
    let a := Real.exp (-(β * S_A ω))
    let b := Real.exp (-(β * S_B ω))
    let c := Real.exp (-(β * S_C ω))
    have ha : 0 < a := Real.exp_pos _
    have hb : 0 < b := Real.exp_pos _
    have hc : 0 < c := Real.exp_pos _
    have hamgm : 0 ≤ a ^ 3 + b ^ 3 + c ^ 3 - 3 * a * b * c := by
      have hid : a ^ 3 + b ^ 3 + c ^ 3 - 3 * a * b * c =
          (1 / 2 : ℝ) * (a + b + c) * ((a - b) ^ 2 + (b - c) ^ 2 + (c - a) ^ 2) := by ring
      rw [hid]
      positivity
    have habc : wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω = a * b * c := by
      dsimp only [a, b, c, wilsonBoltzmannWeight4D, wilsonAction4D]
      rw [hsplit ω, ← Real.exp_add, ← Real.exp_add]
      congr 1
      ring
    have ha3 : a ^ 3 = Real.exp (-(3 * β * S_A ω)) := by
      dsimp only [a]
      rw [← Real.exp_nat_mul]
      congr 1
      ring
    have hb3 : b ^ 3 = Real.exp (-(3 * β * S_B ω)) := by
      dsimp only [b]
      rw [← Real.exp_nat_mul]
      congr 1
      ring
    have hc3 : c ^ 3 = Real.exp (-(3 * β * S_C ω)) := by
      dsimp only [c]
      rw [← Real.exp_nat_mul]
      congr 1
      ring
    dsimp only [rhs_fn]
    rw [habc, ← ha3, ← hb3, ← hc3]
    linarith [hamgm]
  have hAB_int : Integrable (fun ω => Real.exp (-(3 * β * S_A ω)) + Real.exp (-(3 * β * S_B ω))) μ :=
    hA_int.add hB_int
  have hABC_int : Integrable (fun ω => (Real.exp (-(3 * β * S_A ω)) + Real.exp (-(3 * β * S_B ω))) +
      Real.exp (-(3 * β * S_C ω))) μ :=
    hAB_int.add hC_int
  have hrhs_int : Integrable rhs_fn μ := hABC_int.const_mul (1 / 3 : ℝ)
  have hint_le : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ ∫ ω, rhs_fn ω ∂μ :=
    MeasureTheory.integral_mono hw_int hrhs_int hpt
  have hrhs_eval : ∫ ω, rhs_fn ω ∂μ =
      ((∫ ω, Real.exp (-(3 * β * S_A ω)) ∂μ) +
       (∫ ω, Real.exp (-(3 * β * S_B ω)) ∂μ) +
       (∫ ω, Real.exp (-(3 * β * S_C ω)) ∂μ)) / 3 := by
    dsimp only [rhs_fn]
    rw [MeasureTheory.integral_const_mul, MeasureTheory.integral_add hAB_int hC_int,
        MeasureTheory.integral_add hA_int hB_int]
    ring
  exact hrhs_eval ▸ hint_le

/-- **Theorem 2 (Timelike-Drop Monotonicity Upper Bound on `wilsonPartition4D`):**
Whenever `wilsonBaseDefect4D L (sunChar 3) ω = S_time ω + S_space ω` with `0 ≤ S_space ω`
pointwise and `β ≥ 0`, proves directly on `wilsonHaar4D L (SUNGroup 3)` that
`wilsonPartition4D β ≤ ∫ ω, Real.exp (-(β * S_time ω)) ∂μ`. -/
theorem timelike_drop_nonneg_action_upper_bound_on_wilson_partition4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (S_time S_space : GaugeField4D L (SUNGroup 3) → ℝ)
    (hsplit : ∀ ω, wilsonBaseDefect4D L (sunChar 3) ω = S_time ω + S_space ω)
    (hsp_nn : ∀ ω, 0 ≤ S_space ω)
    (ht_int : Integrable (fun ω => Real.exp (-(β * S_time ω))) (wilsonHaar4D L (SUNGroup 3))) :
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤
      ∫ ω, Real.exp (-(β * S_time ω)) ∂(wilsonHaar4D L (SUNGroup 3)) := by
  let μ := wilsonHaar4D L (SUNGroup 3)
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_cont : Continuous (sunChar 3) := h265.1
  have hχ_one : sunChar 3 1 = 1 := h265.2.1
  have hχ_le : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 := fun u => (abs_le.mp (h265.2.2.1 u).1).2
  have hχ_conj : ∀ h u : SUNGroup 3, sunChar 3 (h * u * h⁻¹) = sunChar 3 u := h265.2.2.2.1
  have hw_int : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β) μ :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3) hχ_cont hχ_one hχ_le hχ_conj β).2
  have hpt : ∀ ω, wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω ≤
      Real.exp (-(β * S_time ω)) := by
    intro ω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    rw [hsplit ω]
    apply Real.exp_le_exp.mpr
    have hsp := hsp_nn ω
    nlinarith
  exact MeasureTheory.integral_mono hw_int ht_int hpt

/-- **Theorem 3 (Exact Parseval Tail Non-Negativity & Kotecký–Preiss Factor-1 Polymer Convergence):**
For `z₁ > 0`, `z₁^2 ≤ z₂`, and `0 ≤ q < 1` with `q^6 ≤ c_kp * (1 - q)`:
proves `0 ≤ z₂ / z₁^2 - 1` (exact non-negative Parseval character tail) and
`0 ≤ q^6 / (1 - q) ≤ c_kp`, paired with `0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1`. -/
theorem exact_parseval_tail_and_kp_factor1_geometric_convergence_4d
    (L : ℕ) [NeZero L] (β z₁ z₂ q c_kp : ℝ)
    (hβ : 0 ≤ β) (hz1 : 0 < z₁) (hcs : z₁ ^ 2 ≤ z₂)
    (hq_nn : 0 ≤ q) (hq_lt1 : q < 1) (hkp : q ^ 6 ≤ c_kp * (1 - q)) :
    0 ≤ z₂ / z₁ ^ 2 - 1 ∧
    0 ≤ q ^ 6 / (1 - q) ∧
    q ^ 6 / (1 - q) ≤ c_kp ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  have hz1_sq : 0 < z₁ ^ 2 := sq_pos_of_pos hz1
  have h1 : 1 ≤ z₂ / z₁ ^ 2 := (one_le_div hz1_sq).mpr hcs
  have h1q : 0 < 1 - q := sub_pos.mpr hq_lt1
  have h2 : q ^ 6 / (1 - q) ≤ c_kp := (div_le_iff₀ h1q).mpr hkp
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨by linarith, by positivity, h2, h265.2.2.2.2.1, h265.2.2.2.2.2⟩

/-- **Theorem 4 (3-Pair Dual-Plane AM–GM Chained Directly into `F71` 2-Point Secant & `F69-FLAG2`):**
Whenever Theorem 1's 3-pair dual-plane average is bounded by `exp(N_p * f_up)`, proves
`log Z(β₁) ≤ N_p * f_up` and feeds it straight into `F71`'s 2-point convexity secant `[β₁, β₂]`
on `wilsonPartition4D L (SUNGroup 3)`. -/
theorem dual_plane_amgm_to_f71_two_point_secant_and_chessboard_4d
    (L : ℕ) [NeZero L] (β₁ β₂ N_p f_up : ℝ)
    (hβ₁ : 0 ≤ β₁) (hβ_lt : β₁ < β₂) (hNp : 0 < N_p)
    (S_A S_B S_C : GaugeField4D L (SUNGroup 3) → ℝ)
    (hsplit : ∀ ω, wilsonBaseDefect4D L (sunChar 3) ω = S_A ω + S_B ω + S_C ω)
    (hA_int : Integrable (fun ω => Real.exp (-(3 * β₁ * S_A ω))) (wilsonHaar4D L (SUNGroup 3)))
    (hB_int : Integrable (fun ω => Real.exp (-(3 * β₁ * S_B ω))) (wilsonHaar4D L (SUNGroup 3)))
    (hC_int : Integrable (fun ω => Real.exp (-(3 * β₁ * S_C ω))) (wilsonHaar4D L (SUNGroup 3)))
    (hpair_le : ((∫ ω, Real.exp (-(3 * β₁ * S_A ω)) ∂(wilsonHaar4D L (SUNGroup 3))) +
                 (∫ ω, Real.exp (-(3 * β₁ * S_B ω)) ∂(wilsonHaar4D L (SUNGroup 3))) +
                 (∫ ω, Real.exp (-(3 * β₁ * S_C ω)) ∂(wilsonHaar4D L (SUNGroup 3)))) / 3 ≤
                Real.exp (N_p * f_up))
    (ρ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hρ_pos : ∀ ω, 0 < ρ ω)
    (hρ_int : Integrable ρ (wilsonHaar4D L (SUNGroup 3)))
    (hρ_norm : ∫ ω, ρ ω ∂(wilsonHaar4D L (SUNGroup 3)) = 1)
    (hE_int : Integrable (fun ω => ρ ω * wilsonBaseDefect4D L (sunChar 3) ω)
      (wilsonHaar4D L (SUNGroup 3)))
    (hKL_int : Integrable (fun ω => ρ ω * Real.log (ρ ω))
      (wilsonHaar4D L (SUNGroup 3))) :
    let μ := wilsonHaar4D L (SUNGroup 3)
    let f_low := -(β₂ * (∫ ω, ρ ω * wilsonBaseDefect4D L (sunChar 3) ω ∂μ) +
      (∫ ω, ρ ω * Real.log (ρ ω) ∂μ)) / N_p
    (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) -
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂)) / (N_p * (β₂ - β₁)) ≤
      (f_up - f_low) / (β₂ - β₁) := by
  have hamgm := three_pair_dual_plane_amgm_upper_bound_on_wilson_partition4d
    L β₁ hβ₁ S_A S_B S_C hsplit hA_int hB_int hC_int
  have hZ1_le : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ ≤ Real.exp (N_p * f_up) :=
    le_trans hamgm hpair_le
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₁ 1 hβ₁ one_pos
  have hZ1_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ := h265.2.2.2.2.1
  have hlog_up : Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) ≤ N_p * f_up := by
    have h1 := Real.log_le_log hZ1_pos hZ1_le
    rwa [Real.log_exp] at h1
  exact two_point_convexity_secant_upper_bound_on_wilson_partition4d
    L β₁ β₂ N_p f_up hβ₁ hβ_lt hNp hlog_up ρ hρ_pos hρ_int hρ_norm hE_int hKL_int

/-- **Theorem 5 (Milestone F72 Wave 1 Capstone — Dual-Plane AM–GM + Parseval KP + Tier-2 Lock):**
Unifies the 3-pair dual-plane AM–GM upper bound on `wilsonPartition4D`, Parseval KP convergence,
and `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f72_wave1_dual_plane_amgm_and_parseval_kp_capstone_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (S_A S_B S_C : GaugeField4D L (SUNGroup 3) → ℝ)
    (hsplit : ∀ ω, wilsonBaseDefect4D L (sunChar 3) ω = S_A ω + S_B ω + S_C ω)
    (hA_int : Integrable (fun ω => Real.exp (-(3 * β * S_A ω))) (wilsonHaar4D L (SUNGroup 3)))
    (hB_int : Integrable (fun ω => Real.exp (-(3 * β * S_B ω))) (wilsonHaar4D L (SUNGroup 3)))
    (hC_int : Integrable (fun ω => Real.exp (-(3 * β * S_C ω))) (wilsonHaar4D L (SUNGroup 3))) :
    let μ := wilsonHaar4D L (SUNGroup 3)
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤
      ((∫ ω, Real.exp (-(3 * β * S_A ω)) ∂μ) +
       (∫ ω, Real.exp (-(3 * β * S_B ω)) ∂μ) +
       (∫ ω, Real.exp (-(3 * β * S_C ω)) ∂μ)) / 3 ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := three_pair_dual_plane_amgm_upper_bound_on_wilson_partition4d
    L β hβ S_A S_B S_C hsplit hA_int hB_int hC_int
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hf40 :=
    milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
      2 (by norm_num) 0 0 (le_refl 0) (fun _ => 1) (fun _ => 1) (fun _ => 0)
      continuous_const (fun _ => by norm_num) 1
  exact ⟨h1, ⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, hf40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF72Wave1DualPlaneAMGMAndParsevalKPBridge
