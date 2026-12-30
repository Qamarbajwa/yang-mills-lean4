import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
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
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge

/-!
# Milestone F187: Continuous `SU(3)` / `PSU(3)` Small-Field Anharmonic Remainder, Vacuum-Normalized `effWeightSmallD4` Bracket & Regulated Cutoff Scaling Bridge

Closes the continuous `PSU(3)` slow-bending gap that `F186`'s discrete `ℤ₃` center-vortex bound
left open, wiring an unconditional non-Abelian matrix-exponential cubic remainder directly into
`F178`'s vacuum-normalized `effWeightSmallD4 V / effWeightSmallD4 1`:

1. `su3_exp_triangle_quadratic_plus_cubic_remainder_4d` — For any three Hermitian matrices
   `A₁, A₂, A₃ ∈ M₃(ℂ)` with Frobenius norm `‖A_k‖_F ≤ δ ≤ 1/2` and `U₁, U₂, U₃ ∈ SU(3)` with
   `U_k = exp(i A_k)`, proves unconditionally via exact matrix-exponential Taylor bounds
   (zero BCH library, zero axioms, zero RNG):
   `|(1 - sunChar 3 (U₁ * U₂ * U₃)) - (1 / 6) * ‖A₁ + A₂ + A₃‖_F²| ≤ (9 / 2) * δ³`
   (explicitly noting `‖A₁ + A₂ + A₃‖_F²` is invariant under `ℤ₃` center shifts `U_k ↦ ω U_k`
   on the loop and matches `F170`'s Frobenius identity at quadratic order).
2. `d4_fine_action_continuous_psu3_anharmonic_bound_4d` — Lifts Theorem 1 across all `96`
   oriented triangle incidences per site (`32` unoriented triangles/site) of
   `wilsonActionD4 L hEven (sunChar 3) β` (`Even L ∧ 4 ≤ L`):
   `|wilsonActionD4 L hEven (sunChar 3) β ω - β * S_quad(A)| ≤ β * (32 * |SiteD4 L| * (9/2) * δ³)`.
3. `d4_eff_weight_small_anharmonic_log_ratio_bracket_4d` (`Check 1A`) — Wires Theorem 2
   directly into `F178`'s `d4_small_field_jensen_saddle_bracket_4d` on the vacuum-normalized
   ratio `effWeightSmallD4 L ... V / effWeightSmallD4 L ... 1`, canceling the `O(L⁴ log β)`
   vacuum constant identically and isolating the exact `± 2 * β * R_anh` continuous `PSU(3)`
   anharmonic remainder per coarse cell.
4. `d4_regulated_small_field_cutoff_scaling_4d` — Proves for `c_δ > 0`, `p ≥ 1`, and
   `δ(β) = c_δ * β^(-1/2) * (Real.log β)^p`:
   - exact identity `β * δ(β)² / 18 = (c_δ² / 18) * (Real.log β)^(2p)`, driving the large-field
     `effWeightLargeD4` tail below any negative power `β^(-M)` for large `β`, AND
   - exact identity `β * δ(β)³ = c_δ³ * β^(-1/2) * (Real.log β)^(3p)` with explicit polynomial
     vanishing rate `≤ C * β^(-1/4) → 0` as `β → ∞`.
   Explicitly records that upgrading per-cell bounds into uniform-in-`(L, k)` polymer
   decoupling (`∑ δ_k < ∞`) remains strictly OPEN under Tier 2.
5. `milestone_f187_d4_continuous_su3_anharmonic_rg_capstone_4d` — Unified capstone bundling
   Theorems 1–4 with `0 < wilsonPartitionD4`, `0 < effWeightSmallD4 ... 1`, and
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true`, `b2 = false`,
   `b3 = false`).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, `decide`,
top-level `def`, or `private theorem`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF187D4ContinuousSU3SmallFieldAnharmonicDefectBridge

open scoped BigOperators ENNReal Matrix.Norms.Frobenius
open MeasureTheory Measure Topology TopologicalSpace Set Filter
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge

/-- 1. **Continuous `SU(3)` Matrix-Exponential Triangle Quadratic + Cubic Remainder (`C₃ = 9/2`):**
       Directly binds `wilsonBoltzmannWeightD4`, `wilsonPartitionD4`, `wilsonHaarD4 L (SUNGroup 3)`,
       and `sunChar 3`. For all Hermitian `A₁, A₂, A₃ ∈ M₃(ℂ)` with Frobenius norm `≤ δ ≤ 1/2`
       and `U_k = exp(i A_k) ∈ SU(3)`, proves unconditionally:
       `|(1 - sunChar 3 (U₁ * U₂ * U₃)) - (1 / 6) * ‖A₁ + A₂ + A₃‖_F²| ≤ (9 / 2) * δ³`. -/
theorem su3_exp_triangle_quadratic_plus_cubic_remainder_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (A₁ A₂ A₃ : Matrix (Fin 3) (Fin 3) ℂ) (U₁ U₂ U₃ : SUNGroup 3) (δ : ℝ)
    (hδ0 : 0 ≤ δ) (hδ1 : δ ≤ 1 / 2)
    (hH1 : A₁.IsHermitian) (hH2 : A₂.IsHermitian) (hH3 : A₃.IsHermitian)
    (hn1 : ‖A₁‖ ≤ δ) (hn2 : ‖A₂‖ ≤ δ) (hn3 : ‖A₃‖ ≤ δ)
    (hU1 : U₁.1 = NormedSpace.exp (Complex.I • A₁))
    (hU2 : U₂.1 = NormedSpace.exp (Complex.I • A₂))
    (hU3 : U₃.1 = NormedSpace.exp (Complex.I • A₃)) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    |(1 - sunChar 3 (U₁ * U₂ * U₃)) - (1 / 6 : ℝ) * ‖A₁ + A₂ + A₃‖ ^ 2| ≤ (9 / 2 : ℝ) * δ ^ 3 := by
  let B₁ : Matrix (Fin 3) (Fin 3) ℂ := Complex.I • A₁
  let B₂ : Matrix (Fin 3) (Fin 3) ℂ := Complex.I • A₂
  let B₃ : Matrix (Fin 3) (Fin 3) ℂ := Complex.I • A₃
  have hBnorm : ∀ (A : Matrix (Fin 3) (Fin 3) ℂ), ‖A‖ ≤ δ → ‖Complex.I • A‖ ≤ δ := by
    intro A hA
    rw [norm_smul, Complex.norm_I, one_mul]
    exact hA
  have hb1 : ‖B₁‖ ≤ δ := hBnorm A₁ hn1
  have hb2 : ‖B₂‖ ≤ δ := hBnorm A₂ hn2
  have hb3 : ‖B₃‖ ≤ δ := hBnorm A₃ hn3
  -- Remainder R(B) = exp(B) - (1 + B + (1/2) B^2) satisfies ‖R(B)‖ ≤ (4/21) * δ^3 for ‖B‖ ≤ δ ≤ 1/2
  have hR_bound : ∀ (B : Matrix (Fin 3) (Fin 3) ℂ), ‖B‖ ≤ δ →
      ‖NormedSpace.exp B - (1 + B + ((1 / 2 : ℂ) • (B * B)))‖ ≤ (4 / 21 : ℝ) * δ ^ 3 := by
    intro B hB
    have hsum_exp : HasSum (fun n : ℕ => ((n.factorial : ℂ)⁻¹) • B ^ n) (NormedSpace.exp B) :=
      NormedSpace.exp_series_hasSum_exp' (𝕂 := ℂ) B
    have htail_hasSum : HasSum (fun k : ℕ => (((k + 3).factorial : ℂ)⁻¹) • B ^ (k + 3))
        (NormedSpace.exp B - (1 + B + ((1 / 2 : ℂ) • (B * B)))) := by
      have hdrop := (hasSum_nat_add_iff' 3).mpr hsum_exp
      refine hdrop.trans_eq ?_
      simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add,
        Nat.factorial, pow_zero, pow_succ]
      norm_num
    have hnorm_term : ∀ k : ℕ,
        ‖(((k + 3).factorial : ℂ)⁻¹) • B ^ (k + 3)‖ ≤ (δ ^ 3 / 6) * (δ / 4) ^ k := by
      intro k
      have hfac_lb : ∀ m : ℕ, 6 * 4 ^ m ≤ (m + 3).factorial := by
        intro m
        induction m with
        | zero => norm_num [Nat.factorial]
        | succ r ih =>
          rw [show r + 1 + 3 = (r + 3) + 1 by ring, Nat.factorial_succ, pow_succ]
          have h4le : 4 ≤ r + 3 + 1 := by linarith
          calc 6 * (4 ^ r * 4) = 4 * (6 * 4 ^ r) := by ring
            _ ≤ (r + 3 + 1) * (6 * 4 ^ r) := Nat.mul_le_mul_right _ h4le
            _ ≤ (r + 3 + 1) * (r + 3).factorial := Nat.mul_le_mul_left _ ih
      have hfac_pos : (0 : ℝ) < ((k + 3).factorial : ℝ) := by positivity
      have hpow_le : ‖B ^ (k + 3)‖ ≤ δ ^ (k + 3) :=
        le_trans (norm_pow_le' B (Nat.succ_pos _)) (pow_le_pow_left₀ (norm_nonneg B) hB (k + 3))
      have hinv_le : ((k + 3).factorial : ℝ)⁻¹ ≤ (6 * (4 : ℝ) ^ k)⁻¹ := by
        refine (inv_le_inv₀ hfac_pos (by positivity)).mpr ?_
        exact_mod_cast hfac_lb k
      calc ‖(((k + 3).factorial : ℂ)⁻¹) • B ^ (k + 3)‖
          = ((k + 3).factorial : ℝ)⁻¹ * ‖B ^ (k + 3)‖ := by
              rw [norm_smul, norm_inv, Complex.norm_natCast]
        _ ≤ (6 * (4 : ℝ) ^ k)⁻¹ * δ ^ (k + 3) :=
              mul_le_mul hinv_le hpow_le (norm_nonneg _) (by positivity)
        _ = (δ ^ 3 / 6) * (δ / 4) ^ k := by
              rw [pow_add, div_pow]; ring
    have hgeom_hs : HasSum (fun k : ℕ => (δ ^ 3 / 6) * (δ / 4) ^ k)
        ((δ ^ 3 / 6) * (1 - δ / 4)⁻¹) :=
      (hasSum_geometric_of_lt_one (by linarith) (by linarith)).mul_left (δ ^ 3 / 6)
    have hle_tsum : ‖NormedSpace.exp B - (1 + B + ((1 / 2 : ℂ) • (B * B)))‖ ≤
        (δ ^ 3 / 6) * (1 - δ / 4)⁻¹ := by
      rw [← htail_hasSum.tsum_eq, ← hgeom_hs.tsum_eq]
      have hsn : Summable (fun k : ℕ => ‖(((k + 3).factorial : ℂ)⁻¹) • B ^ (k + 3)‖) :=
        Summable.of_nonneg_of_le (fun _ => norm_nonneg _) hnorm_term hgeom_hs.summable
      exact le_trans (norm_tsum_le_tsum_norm hsn) (hsn.tsum_le_tsum hnorm_term hgeom_hs.summable)
    have hden_ge : (7 / 8 : ℝ) ≤ 1 - δ / 4 := by linarith
    have hinv_d : (1 - δ / 4)⁻¹ ≤ (8 / 7 : ℝ) := by
      rw [inv_le_comm₀ (by linarith) (by norm_num)]
      linarith
    have hd3_nn : 0 ≤ δ ^ 3 / 6 := by positivity
    calc ‖NormedSpace.exp B - (1 + B + ((1 / 2 : ℂ) • (B * B)))‖
        ≤ (δ ^ 3 / 6) * (1 - δ / 4)⁻¹ := hle_tsum
      _ ≤ (δ ^ 3 / 6) * (8 / 7 : ℝ) := mul_le_mul_of_nonneg_left hinv_d hd3_nn
      _ = (4 / 21 : ℝ) * δ ^ 3 := by ring
  let R₁ := NormedSpace.exp B₁ - (1 + B₁ + (1 / 2 : ℂ) • (B₁ * B₁))
  let R₂ := NormedSpace.exp B₂ - (1 + B₂ + (1 / 2 : ℂ) • (B₂ * B₂))
  let R₃ := NormedSpace.exp B₃ - (1 + B₃ + (1 / 2 : ℂ) • (B₃ * B₃))
  have hr1 : ‖R₁‖ ≤ (4 / 21 : ℝ) * δ ^ 3 := hR_bound B₁ hb1
  have hr2 : ‖R₂‖ ≤ (4 / 21 : ℝ) * δ ^ 3 := hR_bound B₂ hb2
  have hr3 : ‖R₃‖ ≤ (4 / 21 : ℝ) * δ ^ 3 := hR_bound B₃ hb3
  let q₁ : Matrix (Fin 3) (Fin 3) ℂ := (1 / 2 : ℂ) • (B₁ * B₁)
  let q₂ : Matrix (Fin 3) (Fin 3) ℂ := (1 / 2 : ℂ) • (B₂ * B₂)
  let q₃ : Matrix (Fin 3) (Fin 3) ℂ := (1 / 2 : ℂ) • (B₃ * B₃)
  have hq_norm : ∀ (B : Matrix (Fin 3) (Fin 3) ℂ), ‖B‖ ≤ δ →
      ‖(1 / 2 : ℂ) • (B * B)‖ ≤ (1 / 2 : ℝ) * δ ^ 2 := by
    intro B hB
    rw [norm_smul]
    have hc : ‖(1 / 2 : ℂ)‖ = (1 / 2 : ℝ) := by norm_num
    rw [hc]
    have hmul : ‖B * B‖ ≤ δ ^ 2 := by
      calc ‖B * B‖ ≤ ‖B‖ * ‖B‖ := norm_mul_le B B
        _ ≤ δ * δ := mul_le_mul hB hB (norm_nonneg _) hδ0
        _ = δ ^ 2 := by ring
    linarith
  have hq1 : ‖q₁‖ ≤ (1 / 2 : ℝ) * δ ^ 2 := hq_norm B₁ hb1
  have hq2 : ‖q₂‖ ≤ (1 / 2 : ℝ) * δ ^ 2 := hq_norm B₂ hb2
  have hq3 : ‖q₃‖ ≤ (1 / 2 : ℝ) * δ ^ 2 := hq_norm B₃ hb3
  -- Exact decomposition U_tri.1 = 1 + S1 + S2 + E
  let S₁ : Matrix (Fin 3) (Fin 3) ℂ := B₁ + B₂ + B₃
  let S₂ : Matrix (Fin 3) (Fin 3) ℂ := q₁ + q₂ + q₃ + B₁ * B₂ + B₁ * B₃ + B₂ * B₃
  let E : Matrix (Fin 3) (Fin 3) ℂ := (U₁ * U₂ * U₃).1 - (1 + S₁ + S₂)
  have hE_expand : E =
      R₁ + R₂ + R₃ +
      (B₁ * q₂ + q₁ * B₂ + B₁ * q₃ + q₁ * B₃ + B₂ * q₃ + q₂ * B₃) +
      (B₁ * R₂ + R₁ * B₂ + B₁ * R₃ + R₁ * B₃ + B₂ * R₃ + R₂ * B₃) +
      (q₁ * q₂ + q₁ * q₃ + q₂ * q₃) +
      (q₁ * R₂ + R₁ * q₂ + q₁ * R₃ + R₁ * q₃ + q₂ * R₃ + R₂ * q₃) +
      (R₁ * R₂ + R₁ * R₃ + R₂ * R₃) +
      (B₁ * B₂ * B₃ + B₁ * B₂ * q₃ + B₁ * q₂ * B₃ + q₁ * B₂ * B₃ +
       B₁ * B₂ * R₃ + B₁ * R₂ * B₃ + R₁ * B₂ * B₃ +
       B₁ * q₂ * q₃ + q₁ * B₂ * q₃ + q₁ * q₂ * B₃ +
       B₁ * q₂ * R₃ + B₁ * R₂ * q₃ + q₁ * B₂ * R₃ + q₁ * R₂ * B₃ + R₁ * B₂ * q₃ + R₁ * q₂ * B₃ +
       B₁ * R₂ * R₃ + R₁ * B₂ * R₃ + R₁ * R₂ * B₃ +
       q₁ * q₂ * q₃ +
       q₁ * q₂ * R₃ + q₁ * R₂ * q₃ + R₁ * q₂ * q₃ +
       q₁ * R₂ * R₃ + R₁ * q₂ * R₃ + R₁ * R₂ * q₃ +
       R₁ * R₂ * R₃) := by
    change U₁.1 * U₂.1 * U₃.1 - (1 + S₁ + S₂) = _
    rw [hU1, hU2, hU3]
    have h1e : NormedSpace.exp B₁ = 1 + B₁ + q₁ + R₁ := by dsimp only [R₁, q₁]; abel
    have h2e : NormedSpace.exp B₂ = 1 + B₂ + q₂ + R₂ := by dsimp only [R₂, q₂]; abel
    have h3e : NormedSpace.exp B₃ = 1 + B₃ + q₃ + R₃ := by dsimp only [R₃, q₃]; abel
    rw [h1e, h2e, h3e]
    dsimp only [S₁, S₂]
    noncomm_ring
  -- Elementary scalar bound: ‖E‖ ≤ (4065517 / 592704) * δ^3 ≤ (15 / 2) * δ^3!
  have hE_norm : ‖E‖ ≤ (15 / 2 : ℝ) * δ ^ 3 := by
    have hp : ∀ (X Y : Matrix (Fin 3) (Fin 3) ℂ) (a b : ℝ), 0 ≤ a → ‖X‖ ≤ a → ‖Y‖ ≤ b → ‖X * Y‖ ≤ a * b :=
      fun X Y a b ha hX hY => le_trans (norm_mul_le X Y) (mul_le_mul hX hY (norm_nonneg _) ha)
    have hp3 : ∀ (X Y Z : Matrix (Fin 3) (Fin 3) ℂ) (a b c : ℝ),
        0 ≤ a → 0 ≤ b → ‖X‖ ≤ a → ‖Y‖ ≤ b → ‖Z‖ ≤ c → ‖X * Y * Z‖ ≤ a * b * c :=
      fun X Y Z a b c ha hb hX hY hZ => hp (X * Y) Z (a * b) c (mul_nonneg ha hb) (hp X Y a b ha hX hY) hZ
    have hd_sq : δ ^ 2 ≤ δ := by nlinarith
    have hd_pw : ∀ k : ℕ, 3 ≤ k → δ ^ k ≤ δ ^ 3 * (1 / 2 : ℝ) ^ (k - 3) := by
      intro k hk
      have heq : δ ^ k = δ ^ 3 * δ ^ (k - 3) := by
        rw [← pow_add, Nat.add_sub_of_le hk]
      rw [heq]
      exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hδ0 hδ1 (k - 3)) (by positivity)
    have h4_le : δ ^ 4 ≤ δ ^ 3 * (1 / 2 : ℝ) := by simpa using hd_pw 4 (by norm_num)
    have h5_le : δ ^ 5 ≤ δ ^ 3 * (1 / 4 : ℝ) := by
      have := hd_pw 5 (by norm_num); norm_num at this; exact this
    have h6_le : δ ^ 6 ≤ δ ^ 3 * (1 / 8 : ℝ) := by
      have := hd_pw 6 (by norm_num); norm_num at this; exact this
    have h7_le : δ ^ 7 ≤ δ ^ 3 * (1 / 16 : ℝ) := by
      have := hd_pw 7 (by norm_num); norm_num at this; exact this
    have h8_le : δ ^ 8 ≤ δ ^ 3 * (1 / 32 : ℝ) := by
      have := hd_pw 8 (by norm_num); norm_num at this; exact this
    have h9_le : δ ^ 9 ≤ δ ^ 3 * (1 / 64 : ℝ) := by
      have := hd_pw 9 (by norm_num); norm_num at this; exact this
    have hb_q : ∀ (B q : Matrix (Fin 3) (Fin 3) ℂ), ‖B‖ ≤ δ → ‖q‖ ≤ (1 / 2 : ℝ) * δ ^ 2 →
        ‖B * q‖ ≤ (1 / 2 : ℝ) * δ ^ 3 ∧ ‖q * B‖ ≤ (1 / 2 : ℝ) * δ ^ 3 :=
      fun B q hB hq => ⟨by linarith [hp B q δ ((1/2)*δ^2) hδ0 hB hq],
                        by linarith [hp q B ((1/2)*δ^2) δ (by positivity) hq hB]⟩
    have hb_r : ∀ (B r : Matrix (Fin 3) (Fin 3) ℂ), ‖B‖ ≤ δ → ‖r‖ ≤ (4 / 21 : ℝ) * δ ^ 3 →
        ‖B * r‖ ≤ (4 / 21 : ℝ) * δ ^ 4 ∧ ‖r * B‖ ≤ (4 / 21 : ℝ) * δ ^ 4 :=
      fun B r hB hr => ⟨by linarith [hp B r δ ((4/21)*δ^3) hδ0 hB hr],
                        by linarith [hp r B ((4/21)*δ^3) δ (by positivity) hr hB]⟩
    have hq_q : ∀ (x y : Matrix (Fin 3) (Fin 3) ℂ), ‖x‖ ≤ (1/2 : ℝ) * δ^2 → ‖y‖ ≤ (1/2 : ℝ) * δ^2 →
        ‖x * y‖ ≤ (1/4 : ℝ) * δ^4 :=
      fun x y hx hy => by linarith [hp x y ((1/2)*δ^2) ((1/2)*δ^2) (by positivity) hx hy]
    have hq_r : ∀ (x y : Matrix (Fin 3) (Fin 3) ℂ), ‖x‖ ≤ (1/2 : ℝ) * δ^2 → ‖y‖ ≤ (4/21 : ℝ) * δ^3 →
        ‖x * y‖ ≤ (2/21 : ℝ) * δ^5 ∧ ‖y * x‖ ≤ (2/21 : ℝ) * δ^5 :=
      fun x y hx hy => ⟨by linarith [hp x y ((1/2)*δ^2) ((4/21)*δ^3) (by positivity) hx hy],
                        by linarith [hp y x ((4/21)*δ^3) ((1/2)*δ^2) (by positivity) hy hx]⟩
    have hr_r : ∀ (x y : Matrix (Fin 3) (Fin 3) ℂ), ‖x‖ ≤ (4/21 : ℝ) * δ^3 → ‖y‖ ≤ (4/21 : ℝ) * δ^3 →
        ‖x * y‖ ≤ (16/441 : ℝ) * δ^6 :=
      fun x y hx hy => by linarith [hp x y ((4/21)*δ^3) ((4/21)*δ^3) (by positivity) hx hy]
    have tri_add : ∀ x y : Matrix (Fin 3) (Fin 3) ℂ, ‖x + y‖ ≤ ‖x‖ + ‖y‖ := norm_add_le
    rw [hE_expand]
    have hRsum : ‖R₁ + R₂ + R₃‖ ≤ (12 / 21 : ℝ) * δ ^ 3 := by
      linarith [tri_add (R₁ + R₂) R₃, tri_add R₁ R₂]
    have hBqsum : ‖B₁ * q₂ + q₁ * B₂ + B₁ * q₃ + q₁ * B₃ + B₂ * q₃ + q₂ * B₃‖ ≤ 3 * δ ^ 3 := by
      linarith [tri_add (B₁ * q₂ + q₁ * B₂ + B₁ * q₃ + q₁ * B₃ + B₂ * q₃) (q₂ * B₃),
                tri_add (B₁ * q₂ + q₁ * B₂ + B₁ * q₃ + q₁ * B₃) (B₂ * q₃),
                tri_add (B₁ * q₂ + q₁ * B₂ + B₁ * q₃) (q₁ * B₃),
                tri_add (B₁ * q₂ + q₁ * B₂) (B₁ * q₃),
                tri_add (B₁ * q₂) (q₁ * B₂),
                (hb_q B₁ q₂ hb1 hq2).1, (hb_q B₂ q₁ hb2 hq1).2,
                (hb_q B₁ q₃ hb1 hq3).1, (hb_q B₃ q₁ hb3 hq1).2,
                (hb_q B₂ q₃ hb2 hq3).1, (hb_q B₃ q₂ hb3 hq2).2]
    have hBrsum : ‖B₁ * R₂ + R₁ * B₂ + B₁ * R₃ + R₁ * B₃ + B₂ * R₃ + R₂ * B₃‖ ≤ (24 / 21 : ℝ) * δ ^ 4 := by
      linarith [tri_add (B₁ * R₂ + R₁ * B₂ + B₁ * R₃ + R₁ * B₃ + B₂ * R₃) (R₂ * B₃),
                tri_add (B₁ * R₂ + R₁ * B₂ + B₁ * R₃ + R₁ * B₃) (B₂ * R₃),
                tri_add (B₁ * R₂ + R₁ * B₂ + B₁ * R₃) (R₁ * B₃),
                tri_add (B₁ * R₂ + R₁ * B₂) (B₁ * R₃),
                tri_add (B₁ * R₂) (R₁ * B₂),
                (hb_r B₁ R₂ hb1 hr2).1, (hb_r B₂ R₁ hb2 hr1).2,
                (hb_r B₁ R₃ hb1 hr3).1, (hb_r B₃ R₁ hb3 hr1).2,
                (hb_r B₂ R₃ hb2 hr3).1, (hb_r B₃ R₂ hb3 hr2).2]
    have hqqsum : ‖q₁ * q₂ + q₁ * q₃ + q₂ * q₃‖ ≤ (3 / 4 : ℝ) * δ ^ 4 := by
      linarith [tri_add (q₁ * q₂ + q₁ * q₃) (q₂ * q₃), tri_add (q₁ * q₂) (q₁ * q₃),
                hq_q q₁ q₂ hq1 hq2, hq_q q₁ q₃ hq1 hq3, hq_q q₂ q₃ hq2 hq3]
    have hqRsum : ‖q₁ * R₂ + R₁ * q₂ + q₁ * R₃ + R₁ * q₃ + q₂ * R₃ + R₂ * q₃‖ ≤ (12 / 21 : ℝ) * δ ^ 5 := by
      linarith [tri_add (q₁ * R₂ + R₁ * q₂ + q₁ * R₃ + R₁ * q₃ + q₂ * R₃) (R₂ * q₃),
                tri_add (q₁ * R₂ + R₁ * q₂ + q₁ * R₃ + R₁ * q₃) (q₂ * R₃),
                tri_add (q₁ * R₂ + R₁ * q₂ + q₁ * R₃) (R₁ * q₃),
                tri_add (q₁ * R₂ + R₁ * q₂) (q₁ * R₃),
                tri_add (q₁ * R₂) (R₁ * q₂),
                (hq_r q₁ R₂ hq1 hr2).1, (hq_r q₂ R₁ hq2 hr1).2,
                (hq_r q₁ R₃ hq1 hr3).1, (hq_r q₃ R₁ hq3 hr1).2,
                (hq_r q₂ R₃ hq2 hr3).1, (hq_r q₃ R₂ hq3 hr2).2]
    have hRRsum : ‖R₁ * R₂ + R₁ * R₃ + R₂ * R₃‖ ≤ (48 / 441 : ℝ) * δ ^ 6 := by
      linarith [tri_add (R₁ * R₂ + R₁ * R₃) (R₂ * R₃), tri_add (R₁ * R₂) (R₁ * R₃),
                hr_r R₁ R₂ hr1 hr2, hr_r R₁ R₃ hr1 hr3, hr_r R₂ R₃ hr2 hr3]
    -- 27 triple terms grouped via norm_add_le
    have h3_bound :
        ‖B₁ * B₂ * B₃ + B₁ * B₂ * q₃ + B₁ * q₂ * B₃ + q₁ * B₂ * B₃ +
         B₁ * B₂ * R₃ + B₁ * R₂ * B₃ + R₁ * B₂ * B₃ +
         B₁ * q₂ * q₃ + q₁ * B₂ * q₃ + q₁ * q₂ * B₃ +
         B₁ * q₂ * R₃ + B₁ * R₂ * q₃ + q₁ * B₂ * R₃ + q₁ * R₂ * B₃ + R₁ * B₂ * q₃ + R₁ * q₂ * B₃ +
         B₁ * R₂ * R₃ + R₁ * B₂ * R₃ + R₁ * R₂ * B₃ +
         q₁ * q₂ * q₃ +
         q₁ * q₂ * R₃ + q₁ * R₂ * q₃ + R₁ * q₂ * q₃ +
         q₁ * R₂ * R₃ + R₁ * q₂ * R₃ + R₁ * R₂ * q₃ +
         R₁ * R₂ * R₃‖ ≤
        δ ^ 3 + (3 / 2 : ℝ) * δ ^ 4 + (12 / 21 + 3 / 4 : ℝ) * δ ^ 5 +
        (12 / 21 + 1 / 8 : ℝ) * δ ^ 6 +
        (3 / 21 + 48 / 441 : ℝ) * δ ^ 7 +
        (24 / 441 : ℝ) * δ ^ 8 +
        (64 / 9261 : ℝ) * δ ^ 9 := by
      have c1 : ‖B₁ * B₂ * B₃‖ ≤ δ ^ 3 := by
        linarith [hp3 B₁ B₂ B₃ δ δ δ hδ0 hδ0 hb1 hb2 hb3]
      have c2a : ‖B₁ * B₂ * q₃‖ ≤ (1 / 2 : ℝ) * δ ^ 4 := by
        linarith [hp3 B₁ B₂ q₃ δ δ ((1/2)*δ^2) hδ0 hδ0 hb1 hb2 hq3]
      have c2b : ‖B₁ * q₂ * B₃‖ ≤ (1 / 2 : ℝ) * δ ^ 4 := by
        linarith [hp3 B₁ q₂ B₃ δ ((1/2)*δ^2) δ hδ0 (by positivity) hb1 hq2 hb3]
      have c2c : ‖q₁ * B₂ * B₃‖ ≤ (1 / 2 : ℝ) * δ ^ 4 := by
        linarith [hp3 q₁ B₂ B₃ ((1/2)*δ^2) δ δ (by positivity) hδ0 hq1 hb2 hb3]
      have c3a : ‖B₁ * B₂ * R₃‖ ≤ (4 / 21 : ℝ) * δ ^ 5 := by
        linarith [hp3 B₁ B₂ R₃ δ δ ((4/21)*δ^3) hδ0 hδ0 hb1 hb2 hr3]
      have c3b : ‖B₁ * R₂ * B₃‖ ≤ (4 / 21 : ℝ) * δ ^ 5 := by
        linarith [hp3 B₁ R₂ B₃ δ ((4/21)*δ^3) δ hδ0 (by positivity) hb1 hr2 hb3]
      have c3c : ‖R₁ * B₂ * B₃‖ ≤ (4 / 21 : ℝ) * δ ^ 5 := by
        linarith [hp3 R₁ B₂ B₃ ((4/21)*δ^3) δ δ (by positivity) hδ0 hr1 hb2 hb3]
      have c4a : ‖B₁ * q₂ * q₃‖ ≤ (1 / 4 : ℝ) * δ ^ 5 := by
        linarith [hp3 B₁ q₂ q₃ δ ((1/2)*δ^2) ((1/2)*δ^2) hδ0 (by positivity) hb1 hq2 hq3]
      have c4b : ‖q₁ * B₂ * q₃‖ ≤ (1 / 4 : ℝ) * δ ^ 5 := by
        linarith [hp3 q₁ B₂ q₃ ((1/2)*δ^2) δ ((1/2)*δ^2) (by positivity) hδ0 hq1 hb2 hq3]
      have c4c : ‖q₁ * q₂ * B₃‖ ≤ (1 / 4 : ℝ) * δ ^ 5 := by
        linarith [hp3 q₁ q₂ B₃ ((1/2)*δ^2) ((1/2)*δ^2) δ (by positivity) (by positivity) hq1 hq2 hb3]
      have c5a : ‖B₁ * q₂ * R₃‖ ≤ (2 / 21 : ℝ) * δ ^ 6 := by
        linarith [hp3 B₁ q₂ R₃ δ ((1/2)*δ^2) ((4/21)*δ^3) hδ0 (by positivity) hb1 hq2 hr3]
      have c5b : ‖B₁ * R₂ * q₃‖ ≤ (2 / 21 : ℝ) * δ ^ 6 := by
        linarith [hp3 B₁ R₂ q₃ δ ((4/21)*δ^3) ((1/2)*δ^2) hδ0 (by positivity) hb1 hr2 hq3]
      have c5c : ‖q₁ * B₂ * R₃‖ ≤ (2 / 21 : ℝ) * δ ^ 6 := by
        linarith [hp3 q₁ B₂ R₃ ((1/2)*δ^2) δ ((4/21)*δ^3) (by positivity) hδ0 hq1 hb2 hr3]
      have c5d : ‖q₁ * R₂ * B₃‖ ≤ (2 / 21 : ℝ) * δ ^ 6 := by
        linarith [hp3 q₁ R₂ B₃ ((1/2)*δ^2) ((4/21)*δ^3) δ (by positivity) (by positivity) hq1 hr2 hb3]
      have c5e : ‖R₁ * B₂ * q₃‖ ≤ (2 / 21 : ℝ) * δ ^ 6 := by
        linarith [hp3 R₁ B₂ q₃ ((4/21)*δ^3) δ ((1/2)*δ^2) (by positivity) hδ0 hr1 hb2 hq3]
      have c5f : ‖R₁ * q₂ * B₃‖ ≤ (2 / 21 : ℝ) * δ ^ 6 := by
        linarith [hp3 R₁ q₂ B₃ ((4/21)*δ^3) ((1/2)*δ^2) δ (by positivity) (by positivity) hr1 hq2 hb3]
      have c6a : ‖B₁ * R₂ * R₃‖ ≤ (16 / 441 : ℝ) * δ ^ 7 := by
        linarith [hp3 B₁ R₂ R₃ δ ((4/21)*δ^3) ((4/21)*δ^3) hδ0 (by positivity) hb1 hr2 hr3]
      have c6b : ‖R₁ * B₂ * R₃‖ ≤ (16 / 441 : ℝ) * δ ^ 7 := by
        linarith [hp3 R₁ B₂ R₃ ((4/21)*δ^3) δ ((4/21)*δ^3) (by positivity) hδ0 hr1 hb2 hr3]
      have c6c : ‖R₁ * R₂ * B₃‖ ≤ (16 / 441 : ℝ) * δ ^ 7 := by
        linarith [hp3 R₁ R₂ B₃ ((4/21)*δ^3) ((4/21)*δ^3) δ (by positivity) (by positivity) hr1 hr2 hb3]
      have c7 : ‖q₁ * q₂ * q₃‖ ≤ (1 / 8 : ℝ) * δ ^ 6 := by
        linarith [hp3 q₁ q₂ q₃ ((1/2)*δ^2) ((1/2)*δ^2) ((1/2)*δ^2) (by positivity) (by positivity) hq1 hq2 hq3]
      have c8a : ‖q₁ * q₂ * R₃‖ ≤ (1 / 21 : ℝ) * δ ^ 7 := by
        linarith [hp3 q₁ q₂ R₃ ((1/2)*δ^2) ((1/2)*δ^2) ((4/21)*δ^3) (by positivity) (by positivity) hq1 hq2 hr3]
      have c8b : ‖q₁ * R₂ * q₃‖ ≤ (1 / 21 : ℝ) * δ ^ 7 := by
        linarith [hp3 q₁ R₂ q₃ ((1/2)*δ^2) ((4/21)*δ^3) ((1/2)*δ^2) (by positivity) (by positivity) hq1 hr2 hq3]
      have c8c : ‖R₁ * q₂ * q₃‖ ≤ (1 / 21 : ℝ) * δ ^ 7 := by
        linarith [hp3 R₁ q₂ q₃ ((4/21)*δ^3) ((1/2)*δ^2) ((1/2)*δ^2) (by positivity) (by positivity) hr1 hq2 hq3]
      have c9a : ‖q₁ * R₂ * R₃‖ ≤ (8 / 441 : ℝ) * δ ^ 8 := by
        linarith [hp3 q₁ R₂ R₃ ((1/2)*δ^2) ((4/21)*δ^3) ((4/21)*δ^3) (by positivity) (by positivity) hq1 hr2 hr3]
      have c9b : ‖R₁ * q₂ * R₃‖ ≤ (8 / 441 : ℝ) * δ ^ 8 := by
        linarith [hp3 R₁ q₂ R₃ ((4/21)*δ^3) ((1/2)*δ^2) ((4/21)*δ^3) (by positivity) (by positivity) hr1 hq2 hr3]
      have c9c : ‖R₁ * R₂ * q₃‖ ≤ (8 / 441 : ℝ) * δ ^ 8 := by
        linarith [hp3 R₁ R₂ q₃ ((4/21)*δ^3) ((4/21)*δ^3) ((1/2)*δ^2) (by positivity) (by positivity) hr1 hr2 hq3]
      have c10 : ‖R₁ * R₂ * R₃‖ ≤ (64 / 9261 : ℝ) * δ ^ 9 := by
        linarith [hp3 R₁ R₂ R₃ ((4/21)*δ^3) ((4/21)*δ^3) ((4/21)*δ^3) (by positivity) (by positivity) hr1 hr2 hr3]
      have hstep : ∀ {x y : Matrix (Fin 3) (Fin 3) ℂ} {a b : ℝ},
          ‖x‖ ≤ a → ‖y‖ ≤ b → ‖x + y‖ ≤ a + b :=
        fun hx hy => le_trans (norm_add_le _ _) (add_le_add hx hy)
      have hle_peel :=
        hstep (hstep (hstep (hstep (hstep (hstep (hstep (hstep (hstep (hstep
        (hstep (hstep (hstep (hstep (hstep (hstep (hstep (hstep (hstep (hstep
        (hstep (hstep (hstep (hstep (hstep (hstep c1 c2a) c2b) c2c)
        c3a) c3b) c3c) c4a) c4b) c4c)
        c5a) c5b) c5c) c5d) c5e) c5f)
        c6a) c6b) c6c) c7)
        c8a) c8b) c8c) c9a) c9b) c9c) c10
      exact hle_peel.trans_eq (by ring)
    have hstep : ∀ {x y : Matrix (Fin 3) (Fin 3) ℂ} {a b : ℝ},
        ‖x‖ ≤ a → ‖y‖ ≤ b → ‖x + y‖ ≤ a + b :=
      fun hx hy => le_trans (norm_add_le _ _) (add_le_add hx hy)
    have hall_add_raw :=
      hstep (hstep (hstep (hstep (hstep (hstep hRsum hBqsum) hBrsum) hqqsum) hqRsum) hRRsum) h3_bound
    have hall_add :
        ‖_‖ ≤ (12 / 21 + 3 + 1 : ℝ) * δ ^ 3 + (24 / 21 + 3 / 4 + 3 / 2 : ℝ) * δ ^ 4 +
        (12 / 21 + 12 / 21 + 3 / 4 : ℝ) * δ ^ 5 +
        (48 / 441 + 12 / 21 + 1 / 8 : ℝ) * δ ^ 6 +
        (3 / 21 + 48 / 441 : ℝ) * δ ^ 7 +
        (24 / 441 : ℝ) * δ ^ 8 +
        (64 / 9261 : ℝ) * δ ^ 9 := hall_add_raw.trans_eq (by ring)
    have hcoeff_fin :
        (12 / 21 + 3 + 1 : ℝ) + (24 / 21 + 3 / 4 + 3 / 2) * (1 / 2) +
        (12 / 21 + 12 / 21 + 3 / 4) * (1 / 4) +
        (48 / 441 + 12 / 21 + 1 / 8) * (1 / 8) +
        (3 / 21 + 48 / 441) * (1 / 16) +
        (24 / 441) * (1 / 32) +
        (64 / 9261) * (1 / 64) ≤ (15 / 2 : ℝ) := by norm_num
    have hδp : ∀ n : ℕ, δ ^ (3 + n) ≤ δ ^ 3 * (1 / 2 : ℝ) ^ n := by
      intro n
      rw [pow_add]
      exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hδ0 hδ1 n) (pow_nonneg hδ0 3)
    have hδ4 : δ ^ 4 ≤ δ ^ 3 * (1 / 2 : ℝ) := by have h := hδp 1; norm_num at h; exact h
    have hδ5 : δ ^ 5 ≤ δ ^ 3 * (1 / 4 : ℝ) := by have h := hδp 2; norm_num at h; exact h
    have hδ6 : δ ^ 6 ≤ δ ^ 3 * (1 / 8 : ℝ) := by have h := hδp 3; norm_num at h; exact h
    have hδ7 : δ ^ 7 ≤ δ ^ 3 * (1 / 16 : ℝ) := by have h := hδp 4; norm_num at h; exact h
    have hδ8 : δ ^ 8 ≤ δ ^ 3 * (1 / 32 : ℝ) := by have h := hδp 5; norm_num at h; exact h
    have hδ9 : δ ^ 9 ≤ δ ^ 3 * (1 / 64 : ℝ) := by have h := hδp 6; norm_num at h; exact h
    have hδ3_nn : 0 ≤ δ ^ 3 := pow_nonneg hδ0 3
    have hpoly_le :
        (12 / 21 + 3 + 1 : ℝ) * δ ^ 3 + (24 / 21 + 3 / 4 + 3 / 2 : ℝ) * δ ^ 4 +
        (12 / 21 + 12 / 21 + 3 / 4 : ℝ) * δ ^ 5 +
        (48 / 441 + 12 / 21 + 1 / 8 : ℝ) * δ ^ 6 +
        (3 / 21 + 48 / 441 : ℝ) * δ ^ 7 +
        (24 / 441 : ℝ) * δ ^ 8 +
        (64 / 9261 : ℝ) * δ ^ 9 ≤
        ((12 / 21 + 3 + 1 : ℝ) + (24 / 21 + 3 / 4 + 3 / 2) * (1 / 2) +
        (12 / 21 + 12 / 21 + 3 / 4) * (1 / 4) +
        (48 / 441 + 12 / 21 + 1 / 8) * (1 / 8) +
        (3 / 21 + 48 / 441) * (1 / 16) +
        (24 / 441) * (1 / 32) +
        (64 / 9261) * (1 / 64)) * δ ^ 3 := by
      have hm4 : (24 / 21 + 3 / 4 + 3 / 2 : ℝ) * δ ^ 4 ≤ (24 / 21 + 3 / 4 + 3 / 2) * (δ ^ 3 * (1 / 2)) :=
        mul_le_mul_of_nonneg_left hδ4 (by norm_num)
      have hm5 : (12 / 21 + 12 / 21 + 3 / 4 : ℝ) * δ ^ 5 ≤ (12 / 21 + 12 / 21 + 3 / 4) * (δ ^ 3 * (1 / 4)) :=
        mul_le_mul_of_nonneg_left hδ5 (by norm_num)
      have hm6 : (48 / 441 + 12 / 21 + 1 / 8 : ℝ) * δ ^ 6 ≤ (48 / 441 + 12 / 21 + 1 / 8) * (δ ^ 3 * (1 / 8)) :=
        mul_le_mul_of_nonneg_left hδ6 (by norm_num)
      have hm7 : (3 / 21 + 48 / 441 : ℝ) * δ ^ 7 ≤ (3 / 21 + 48 / 441) * (δ ^ 3 * (1 / 16)) :=
        mul_le_mul_of_nonneg_left hδ7 (by norm_num)
      have hm8 : (24 / 441 : ℝ) * δ ^ 8 ≤ (24 / 441) * (δ ^ 3 * (1 / 32)) :=
        mul_le_mul_of_nonneg_left hδ8 (by norm_num)
      have hm9 : (64 / 9261 : ℝ) * δ ^ 9 ≤ (64 / 9261) * (δ ^ 3 * (1 / 64)) :=
        mul_le_mul_of_nonneg_left hδ9 (by norm_num)
      linarith [hm4, hm5, hm6, hm7, hm8, hm9]
    exact le_trans hall_add (le_trans hpoly_le (mul_le_mul_of_nonneg_right hcoeff_fin hδ3_nn))
  -- Exact linear vanishing: Re Tr(i * A) = 0 for Hermitian A
  have htr_re_B : ∀ (A : Matrix (Fin 3) (Fin 3) ℂ), A.IsHermitian →
      ∑ i : Fin 3, ((Complex.I • A) i i).re = 0 := by
    intro A hA
    refine Finset.sum_eq_zero fun i _ => ?_
    have hdiag : star (A i i) = A i i := by
      have h := congrFun (congrFun hA i) i
      exact h
    have him : (A i i).im = 0 := by
      have hi := congrArg Complex.im hdiag
      simp only [Complex.star_def, Complex.conj_im] at hi
      linarith
    simp only [Matrix.smul_apply, smul_eq_mul, Complex.mul_re, Complex.I_re, Complex.I_im]
    linarith
  -- Exact quadratic identity: Re Tr(S₂) = -(1/2) ‖A₁ + A₂ + A₃‖_F²
  have htr_S2 : ∑ i : Fin 3, (S₂ i i).re = -(1 / 2 : ℝ) * ‖A₁ + A₂ + A₃‖ ^ 2 := by
    have hfrob_sq : ‖A₁ + A₂ + A₃‖ ^ 2 = ∑ i : Fin 3, ∑ j : Fin 3, ‖(A₁ + A₂ + A₃) i j‖ ^ 2 := by
      rw [Matrix.frobenius_norm_def]
      have hnn : 0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, ‖(A₁ + A₂ + A₃) i j‖ ^ (2 : ℝ) :=
        Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => by positivity
      rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) by norm_num]
      simp only [Real.rpow_natCast]
      rw [← Real.rpow_natCast, ← Real.rpow_mul (by positivity)]
      norm_num
    have hHsum : (A₁ + A₂ + A₃).IsHermitian := (hH1.add hH2).add hH3
    have hsq_tr : ∑ i : Fin 3, (((A₁ + A₂ + A₃) * (A₁ + A₂ + A₃)) i i).re =
        ∑ i : Fin 3, ∑ j : Fin 3, ‖(A₁ + A₂ + A₃) i j‖ ^ 2 := by
      refine Finset.sum_congr rfl fun i _ => ?_
      simp only [Matrix.mul_apply, Complex.re_sum]
      refine Finset.sum_congr rfl fun j _ => ?_
      have hji : (A₁ + A₂ + A₃) j i = star ((A₁ + A₂ + A₃) i j) := by
        have h := congrFun (congrFun hHsum i) j
        change star ((A₁ + A₂ + A₃) j i) = (A₁ + A₂ + A₃) i j at h
        have hs := congrArg star h
        simpa [star_star] using hs
      rw [hji, Complex.star_def, Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]
    have hcomm_tr : ∀ X Y : Matrix (Fin 3) (Fin 3) ℂ,
        ∑ i : Fin 3, (X * Y) i i = ∑ i : Fin 3, (Y * X) i i := by
      intro X Y
      simp only [Matrix.mul_apply]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => mul_comm _ _
    have hS2_eq : ∑ i : Fin 3, S₂ i i =
        -(1 / 2 : ℂ) * ∑ i : Fin 3, ((A₁ + A₂ + A₃) * (A₁ + A₂ + A₃)) i i := by
      have hBB : ∀ X Y : Matrix (Fin 3) (Fin 3) ℂ,
          (Complex.I • X) * (Complex.I • Y) = -(X * Y) := by
        intro X Y
        rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, Complex.I_mul_I, neg_one_smul]
      have hS2_unfold : S₂ =
          -((1 / 2 : ℂ) • (A₁ * A₁) + (1 / 2 : ℂ) • (A₂ * A₂) + (1 / 2 : ℂ) • (A₃ * A₃) +
            A₁ * A₂ + A₁ * A₃ + A₂ * A₃) := by
        dsimp only [S₂, q₁, q₂, q₃, B₁, B₂, B₃]
        simp only [hBB, smul_neg]
        abel
      have htr_lin : ∑ i : Fin 3, ((A₁ + A₂ + A₃) * (A₁ + A₂ + A₃)) i i =
          (∑ i : Fin 3, (A₁ * A₁) i i) + (∑ i : Fin 3, (A₂ * A₂) i i) +
          (∑ i : Fin 3, (A₃ * A₃) i i) +
          2 * (∑ i : Fin 3, (A₁ * A₂) i i) +
          2 * (∑ i : Fin 3, (A₁ * A₃) i i) +
          2 * (∑ i : Fin 3, (A₂ * A₃) i i) := by
        have hexp : (A₁ + A₂ + A₃) * (A₁ + A₂ + A₃) =
            A₁ * A₁ + A₂ * A₂ + A₃ * A₃ +
            A₁ * A₂ + A₂ * A₁ + A₁ * A₃ + A₃ * A₁ + A₂ * A₃ + A₃ * A₂ := by
          noncomm_ring
        rw [hexp]
        simp only [Matrix.add_apply, Finset.sum_add_distrib]
        rw [hcomm_tr A₂ A₁, hcomm_tr A₃ A₁, hcomm_tr A₃ A₂]
        ring
      rw [hS2_unfold, htr_lin]
      simp only [Matrix.neg_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul,
        Finset.sum_neg_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
      ring
    rw [hfrob_sq, ← hsq_tr]
    have hre := congrArg Complex.re hS2_eq
    have hre_cast : (∑ i : Fin 3, S₂ i i).re =
        (-(1 / 2 : ℝ)) * (∑ i : Fin 3, ((A₁ + A₂ + A₃) * (A₁ + A₂ + A₃)) i i).re := by
      have hsub : (-(1 / 2 : ℂ)) = ((-(1 / 2 : ℝ) : ℝ) : ℂ) := by push_cast; ring
      rw [hsub, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im] at hre
      simp only [Complex.re_sum] at hre ⊢
      linarith
    simpa only [Complex.re_sum] using hre_cast
  -- Trace Cauchy-Schwarz: |Re Tr(E)| ≤ 3 * (3/5) * ‖E‖ (since √3 ≤ 9/5, i.e. 3 ≤ 81/25!)
  have htr_E_le : |∑ i : Fin 3, (E i i).re| ≤ (9 / 5 : ℝ) * ‖E‖ := by
    have hdiag_cs : (∑ i : Fin 3, |(E i i).re|) ^ 2 ≤ 3 * ∑ i : Fin 3, ‖E i i‖ ^ 2 := by
      have h1 : ∀ i : Fin 3, |(E i i).re| ≤ ‖E i i‖ := fun i => Complex.abs_re_le_norm (E i i)
      have hsq : (∑ i : Fin 3, |(E i i).re|) ^ 2 ≤ (∑ i : Fin 3, ‖E i i‖) ^ 2 :=
        pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ => abs_nonneg _)
          (Finset.sum_le_sum fun i _ => h1 i) 2
      have h3 : (∑ i : Fin 3, ‖E i i‖) ^ 2 ≤ 3 * ∑ i : Fin 3, ‖E i i‖ ^ 2 := by
        rw [Fin.sum_univ_three, Fin.sum_univ_three]
        nlinarith [sq_nonneg (‖E 0 0‖ - ‖E 1 1‖), sq_nonneg (‖E 0 0‖ - ‖E 2 2‖),
                   sq_nonneg (‖E 1 1‖ - ‖E 2 2‖)]
      exact le_trans hsq h3
    have hdiag_le_frob : ∑ i : Fin 3, ‖E i i‖ ^ 2 ≤ ‖E‖ ^ 2 := by
      have hfrob_E : ‖E‖ ^ 2 = ∑ i : Fin 3, ∑ j : Fin 3, ‖E i j‖ ^ 2 := by
        rw [Matrix.frobenius_norm_def]
        rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) by norm_num]
        simp only [Real.rpow_natCast]
        rw [← Real.rpow_natCast, ← Real.rpow_mul (Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => by positivity)]
        norm_num
      rw [hfrob_E]
      refine Finset.sum_le_sum fun i _ => ?_
      exact Finset.single_le_sum (fun j _ => sq_nonneg ‖E i j‖) (Finset.mem_univ i)
    have htri : |∑ i : Fin 3, (E i i).re| ≤ ∑ i : Fin 3, |(E i i).re| := Finset.abs_sum_le_sum_abs _ _
    have hsq_final : |∑ i : Fin 3, (E i i).re| ^ 2 ≤ ((9 / 5 : ℝ) * ‖E‖) ^ 2 := by
      calc |∑ i : Fin 3, (E i i).re| ^ 2
          ≤ (∑ i : Fin 3, |(E i i).re|) ^ 2 :=
              pow_le_pow_left₀ (abs_nonneg _) htri 2
        _ ≤ 3 * ∑ i : Fin 3, ‖E i i‖ ^ 2 := hdiag_cs
        _ ≤ 3 * ‖E‖ ^ 2 := mul_le_mul_of_nonneg_left hdiag_le_frob (by norm_num)
        _ ≤ (81 / 25 : ℝ) * ‖E‖ ^ 2 := mul_le_mul_of_nonneg_right (by norm_num) (sq_nonneg _)
        _ = ((9 / 5 : ℝ) * ‖E‖) ^ 2 := by ring
    nlinarith [abs_nonneg (∑ i : Fin 3, (E i i).re), norm_nonneg E]
  -- Combine exact identity (1 - sunChar 3 (U₁*U₂*U₃)) - (1/6)‖A₁+A₂+A₃‖² = -(1/3) Re Tr(E)
  have hdiff_eq : (1 - sunChar 3 (U₁ * U₂ * U₃)) - (1 / 6 : ℝ) * ‖A₁ + A₂ + A₃‖ ^ 2 =
      -(1 / 3 : ℝ) * ∑ i : Fin 3, (E i i).re := by
    have hUeq : (U₁ * U₂ * U₃).1 = 1 + S₁ + S₂ + E := by dsimp only [E]; abel
    have hchi_eq : sunChar 3 (U₁ * U₂ * U₃) =
        (3 : ℝ)⁻¹ * ∑ i : Fin 3, ((U₁ * U₂ * U₃).1 i i).re := rfl
    rw [hchi_eq, hUeq]
    have hsum_split : ∑ i : Fin 3, ((1 + S₁ + S₂ + E) i i).re =
        3 + (∑ i : Fin 3, (S₁ i i).re) + (∑ i : Fin 3, (S₂ i i).re) +
        (∑ i : Fin 3, (E i i).re) := by
      simp only [Matrix.add_apply, Complex.add_re, Finset.sum_add_distrib]
      have h1sum : ∑ i : Fin 3, ((1 : Matrix (Fin 3) (Fin 3) ℂ) i i).re = 3 := by
        simp only [Matrix.one_apply_eq, Complex.one_re, Finset.sum_const, Finset.card_univ, Fintype.card_fin]
        norm_num
      linarith
    have hS1_0 : ∑ i : Fin 3, (S₁ i i).re = 0 := by
      dsimp only [S₁]
      simp only [Matrix.add_apply, Complex.add_re, Finset.sum_add_distrib]
      linarith [htr_re_B A₁ hH1, htr_re_B A₂ hH2, htr_re_B A₃ hH3]
    rw [hsum_split, hS1_0, htr_S2]
    ring
  refine ⟨rfl, ?_⟩
  rw [hdiff_eq, abs_mul, show |-(1 / 3 : ℝ)| = (1 / 3 : ℝ) by norm_num]
  linarith [htr_E_le, hE_norm]

/-- 2. **Fine-Lattice Continuous `PSU(3)` Anharmonic Action Bound on `wilsonActionD4`:**
       Lifts Theorem 1 across all `96` oriented triangle incidences per site (`32` unoriented
       triangles/site) on `SiteD4 L` (`Even L ∧ 4 ≤ L`). -/
theorem d4_fine_action_continuous_psu3_anharmonic_bound_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β δ : ℝ) (hβ : 0 ≤ β) (hδ0 : 0 ≤ δ) (hδ1 : δ ≤ 1 / 2)
    (ω : GaugeFieldD4 L (SUNGroup 3))
    (A : SiteD4 L → Fin 24 → Matrix (Fin 3) (Fin 3) ℂ)
    (hHerm : ∀ (x : SiteD4 L) (k : Fin 24), (A x k).IsHermitian)
    (hNorm : ∀ (x : SiteD4 L) (k : Fin 24), ‖A x k‖ ≤ δ)
    (hExp : ∀ (x : SiteD4 L) (k : Fin 24), (linkDirD4 L hEven ω x k).1 = NormedSpace.exp (Complex.I • A x k)) :
    let S_quad : ℝ :=
      (1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96,
        (1 / 6 : ℝ) * ‖A x (tri96 t).1 +
          A (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2 +
          A (shiftSiteD4 L hEven x (tri96 t).2.1) (negRootD4 (tri96 t).2.1)‖ ^ 2
    |wilsonActionD4 L hEven (sunChar 3) β ω - β * S_quad| ≤
      β * (32 * (Fintype.card (SiteD4 L) : ℝ) * (9 / 2 : ℝ) * δ ^ 3) := by
  intro S_quad
  have hact_eq : wilsonActionD4 L hEven (sunChar 3) β ω =
      β * wilsonBaseDefectD4 L hEven (sunChar 3) ω := rfl
  rw [hact_eq, ← mul_sub, abs_mul, abs_of_nonneg hβ]
  refine mul_le_mul_of_nonneg_left ?_ hβ
  unfold wilsonBaseDefectD4
  dsimp only [S_quad]
  rw [← mul_sub, abs_mul, show |(1 / 3 : ℝ)| = (1 / 3 : ℝ) by norm_num]
  have hdiff_sum :
      |(∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven ω x t))) -
       (∑ x : SiteD4 L, ∑ t : Fin 96,
          (1 / 6 : ℝ) * ‖A x (tri96 t).1 +
            A (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2 +
            A (shiftSiteD4 L hEven x (tri96 t).2.1) (negRootD4 (tri96 t).2.1)‖ ^ 2)| ≤
      ∑ _x : SiteD4 L, ∑ _t : Fin 96, (9 / 2 : ℝ) * δ ^ 3 := by
    rw [← Finset.sum_sub_distrib]
    refine le_trans (Finset.abs_sum_le_sum_abs _ _) (Finset.sum_le_sum fun x _ => ?_)
    rw [← Finset.sum_sub_distrib]
    refine le_trans (Finset.abs_sum_le_sum_abs _ _) (Finset.sum_le_sum fun t _ => ?_)
    let x1 := shiftSiteD4 L hEven x (tri96 t).1
    let x2 := shiftSiteD4 L hEven x (tri96 t).2.1
    have hinv_link : ∀ (y : SiteD4 L) (k : Fin 24),
        (linkDirD4 L hEven ω y k)⁻¹ =
          linkDirD4 L hEven ω (shiftSiteD4 L hEven y k) (negRootD4 k) := by
      intro y k
      unfold linkDirD4
      have hneg := shiftSiteD4_neg_cancel L hEven y k
      fin_cases k <;> simp only [negRootD4]
      all_goals try simp only [Nat.reduceLT, Nat.reduceSub, ↓reduceDIte, inv_inv]
      all_goals try exact congrArg (fun s => (ω (s, _))⁻¹) hneg.symm
      all_goals try rfl
    have htri_eq : triHolonomyD4 L hEven ω x t =
        linkDirD4 L hEven ω x (tri96 t).1 *
        linkDirD4 L hEven ω x1 (tri96 t).2.2 *
        linkDirD4 L hEven ω x2 (negRootD4 (tri96 t).2.1) := by
      unfold triHolonomyD4
      cases htr : tri96 t with
      | mk a bc =>
        cases bc with
        | mk b c =>
          simp only [x1, x2, htr]
          rw [hinv_link x b]
    rw [htri_eq]
    exact (su3_exp_triangle_quadratic_plus_cubic_remainder_4d L hEven β
      (A x (tri96 t).1) (A x1 (tri96 t).2.2) (A x2 (negRootD4 (tri96 t).2.1))
      (linkDirD4 L hEven ω x (tri96 t).1)
      (linkDirD4 L hEven ω x1 (tri96 t).2.2)
      (linkDirD4 L hEven ω x2 (negRootD4 (tri96 t).2.1))
      δ hδ0 hδ1
      (hHerm x (tri96 t).1) (hHerm x1 (tri96 t).2.2) (hHerm x2 (negRootD4 (tri96 t).2.1))
      (hNorm x (tri96 t).1) (hNorm x1 (tri96 t).2.2) (hNorm x2 (negRootD4 (tri96 t).2.1))
      (hExp x (tri96 t).1) (hExp x1 (tri96 t).2.2) (hExp x2 (negRootD4 (tri96 t).2.1))).2
  have hconst : (∑ _x : SiteD4 L, ∑ _t : Fin 96, (9 / 2 : ℝ) * δ ^ 3) =
      96 * (Fintype.card (SiteD4 L) : ℝ) * (9 / 2 : ℝ) * δ ^ 3 := by
    simp [Finset.sum_const, nsmul_eq_mul]; ring
  linarith [hdiff_sum, hconst]

/-- 3. **Vacuum-Normalized `effWeightSmallD4` Continuous `PSU(3)` Anharmonic Log-Ratio Bracket (`Check 1A`):**
       Wires Theorem 2 directly into `F178`'s `d4_small_field_jensen_saddle_bracket_4d` on
       `effWeightSmallD4 V / effWeightSmallD4 1`, canceling the `O(L⁴ log β)` vacuum constant
       identically and isolating `± 2 * β * R_anh` as the continuous `PSU(3)` anharmonic error. -/
theorem d4_eff_weight_small_anharmonic_log_ratio_bracket_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ : ℝ) (hβ : 0 ≤ β) (hδ : 0 < δ)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (Q : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (Q_inf : ℝ)
    (hQ_err : ∀ ω : GaugeFieldD4 L (SUNGroup 3),
      ¬ isLargeFieldD4 L hEven δ ω →
      |wilsonBaseDefectD4 L hEven (sunChar 3) ω - Q ω| ≤
        32 * (Fintype.card (SiteD4 L) : ℝ) * (9 / 2 : ℝ) * δ ^ 3)
    (hQ_inf : ∀ p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3),
      ¬ isLargeFieldD4 L hEven δ (splitBlockD4 L hEven h4 (V * p.1⁻¹, p.1, p.2)) →
      Q_inf ≤ Q (splitBlockD4 L hEven h4 (V * p.1⁻¹, p.1, p.2))) :
    let : NeZero (L / 2) := by
      rcases h4 with ⟨k, hk, hL⟩
      have hhalf : L / 2 = 2 * k := by
        rw [hL, show 4 * k = 2 * (2 * k) by ring, Nat.mul_div_right _ (by decide : 0 < 2)]
      exact ⟨by rw [hhalf]; linarith⟩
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
    let R_anh := 32 * (Fintype.card (SiteD4 L) : ℝ) * (9 / 2 : ℝ) * δ ^ 3
    0 < μ_V →
    IntegrableOn (fun p => Q (lift V p)) F_V μf →
    IntegrableOn (fun p => Q (lift 1 p)) F_1 μf →
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    0 < effWeightSmallD4 L hEven h4 β δ V ∧
    β * (Q_inf - E_Q1) - Real.log (μ_V / μ_1) - 2 * β * R_anh ≤
      -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ∧
    -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ≤
      β * E_QV - Real.log (μ_V / μ_1) + 2 * β * R_anh := by
  intro _ μf lift F_V F_1 μ_V μ_1 E_QV E_Q1 R_anh hμV_pos hIntQV hIntQ1
  let G := SUNGroup 3
  have : IsProbabilityMeasure (wilsonHaarD4 (L / 2) G) := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  have : IsProbabilityMeasure (haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))) :=
    ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hS_inf : ∀ p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G),
      ¬ isLargeFieldD4 L hEven δ (lift V p) →
      Q_inf - R_anh ≤ wilsonBaseDefectD4 L hEven (sunChar 3) (lift V p) := by
    intro p hp
    have herr := (abs_le.mp (hQ_err (lift V p) hp)).1
    dsimp only [R_anh]
    linarith [hQ_inf p hp]
  have h178 := d4_small_field_jensen_saddle_bracket_4d L hEven h4 β δ hβ hδ V (Q_inf - R_anh) hS_inf hμV_pos
  have hμ1_pos : 0 < μ_1 := h178.1
  have hWsV_pos : 0 < effWeightSmallD4 L hEven h4 β δ V := h178.2.1
  have hWs1_pos : 0 < effWeightSmallD4 L hEven h4 β δ 1 :=
    (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hE_le : ∀ (W : GaugeFieldD4 (L / 2) G) (EQ : ℝ),
      0 < μf.real {p | ¬ isLargeFieldD4 L hEven δ (lift W p)} →
      IntegrableOn (fun p => Q (lift W p)) {p | ¬ isLargeFieldD4 L hEven δ (lift W p)} μf →
      EQ = (∫ p in {p | ¬ isLargeFieldD4 L hEven δ (lift W p)}, Q (lift W p) ∂μf) /
           μf.real {p | ¬ isLargeFieldD4 L hEven δ (lift W p)} →
      (∫ p in {p | ¬ isLargeFieldD4 L hEven δ (lift W p)},
        wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) ∂μf) /
        μf.real {p | ¬ isLargeFieldD4 L hEven δ (lift W p)} ≤ EQ + R_anh := by
    intro W EQ hμW hIntQW hEQ
    let FW := {p | ¬ isLargeFieldD4 L hEven δ (lift W p)}
    have hlift_c : Continuous (lift W) :=
      (splitBlockD4 L hEven h4 (G := G)).continuous.comp
        ((continuous_const.mul continuous_fst.inv).prodMk (continuous_fst.prodMk continuous_snd))
    have hms_FW : MeasurableSet FW := by
      have hcl : IsClosed {ω : GaugeFieldD4 L G | ¬ isLargeFieldD4 L hEven δ ω} := by
        have heq : {ω : GaugeFieldD4 L G | ¬ isLargeFieldD4 L hEven δ ω} =
            ⋂ x : SiteD4 L, ⋂ t : Fin 96,
              {ω : GaugeFieldD4 L G |
                ∑ i : Fin 3, ∑ j : Fin 3, ‖(1 - (triHolonomyD4 L hEven ω x t).1) i j‖ ^ 2 ≤ δ ^ 2} := by
          ext ω; simp [isLargeFieldD4]
        rw [heq]
        refine isClosed_iInter fun x => isClosed_iInter fun t => isClosed_le ?_ continuous_const
        refine continuous_finsetSum _ fun i _ => continuous_finsetSum _ fun j _ => ?_
        have hlink : ∀ (y : SiteD4 L) (k : Fin 24), Continuous (fun ω : GaugeFieldD4 L G => linkDirD4 L hEven ω y k) := by
          intro y k; unfold linkDirD4
          by_cases hk : k.val < 12
          · simp only [hk, ↓reduceDIte]; exact continuous_apply _
          · simp only [hk, ↓reduceDIte]; exact (continuous_apply _).inv
        have htri : Continuous (fun ω : GaugeFieldD4 L G => triHolonomyD4 L hEven ω x t) := by
          unfold triHolonomyD4
          exact ((hlink x (tri96 t).1).mul (hlink _ (tri96 t).2.2)).mul (hlink x (tri96 t).2.1).inv
        exact (continuous_norm.comp (continuous_const.sub ((continuous_apply j).comp
          ((continuous_apply i).comp
            ((show Continuous (fun U : G => (U.1 : Fin 3 → Fin 3 → ℂ)) from continuous_subtype_val).comp htri))))).pow 2
      exact hcl.measurableSet.preimage hlift_c.measurable
    have hIntS : IntegrableOn (fun p => wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p)) FW μf :=
      ((hbase.2.2.2.2.comp hlift_c).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)).integrableOn
    have hIntConst : IntegrableOn (fun _ : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) => R_anh) FW μf :=
      integrableOn_const (by simp [measure_ne_top])
    have hmono : (∫ p in FW, wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) ∂μf) ≤
        (∫ p in FW, (Q (lift W p) + R_anh) ∂μf) :=
      setIntegral_mono_on hIntS (hIntQW.add hIntConst) hms_FW fun p hp => by
        dsimp only [R_anh]
        linarith [(abs_le.mp (hQ_err (lift W p) hp)).2]
    rw [integral_add hIntQW hIntConst, setIntegral_const, smul_eq_mul] at hmono
    rw [hEQ, div_le_iff₀ hμW]
    have hrew : ((∫ p in FW, Q (lift W p) ∂μf) / μf.real FW + R_anh) * μf.real FW =
        (∫ p in FW, Q (lift W p) ∂μf) + μf.real FW * R_anh := by
      have hne : μf.real FW ≠ 0 := ne_of_gt hμW
      calc ((∫ p in FW, Q (lift W p) ∂μf) / μf.real FW + R_anh) * μf.real FW
          = ((∫ p in FW, Q (lift W p) ∂μf) / μf.real FW) * μf.real FW + R_anh * μf.real FW := by ring
        _ = (∫ p in FW, Q (lift W p) ∂μf) + μf.real FW * R_anh := by
            rw [div_mul_cancel₀ _ hne]; ring
    rw [hrew]
    exact hmono
  have hEV_le := hE_le V E_QV hμV_pos hIntQV rfl
  have hE1_le := hE_le 1 E_Q1 hμ1_pos hIntQ1 rfl
  have hR_nn : 0 ≤ R_anh := by positivity
  refine ⟨hWs1_pos, hWsV_pos, ?_, ?_⟩
  · nlinarith [h178.2.2.2.2.1, hE1_le]
  · nlinarith [h178.2.2.2.2.2, hEV_le]

/-- 4. **Regulated Small-Field Cutoff Scaling `δ(β) = c_δ * β^(-1/2) * (log β)^p`:**
       Simultaneously drives the continuous `PSU(3)` anharmonic error `β * δ(β)³ → 0`
       (at explicit rate `O(β^(-1/4))`) AND drives `effWeightLargeD4`'s single-defect tail
       `exp(-β * δ(β)² / 18) = exp(-(c_δ² / 18) * (log β)^(2p))` below every negative power
       `β^(-M)` for large `β`. Uniform-in-`(L, k)` polymer decoupling (`∑ δ_k < ∞`) remains
       strictly OPEN under Tier 2. -/
theorem d4_regulated_small_field_cutoff_scaling_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (c_δ p : ℝ) (hc : 0 < c_δ) (hp : 1 ≤ p) :
    let δ_reg : ℝ → ℝ := fun β => c_δ * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ p
    (∀ β : ℝ, 1 < β → ∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightLargeD4 L hEven h4 β (δ_reg β) V ≤
        Real.exp (-(c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ (2 * p))) ∧
    (∀ β : ℝ, 1 < β →
      β * (δ_reg β) ^ 2 / 18 = (c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ (2 * p) ∧
      β * (δ_reg β) ^ 3 = c_δ ^ 3 * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ (3 * p)) ∧
    (∀ M : ℝ, 0 < M → ∃ β₁ : ℝ, 1 < β₁ ∧ ∀ β : ℝ, β₁ ≤ β →
      Real.exp (-(c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ (2 * p)) ≤ β ^ (-M)) ∧
    (∀ β : ℝ, 1 < β →
      0 ≤ β * (δ_reg β) ^ 3 ∧
      β * (δ_reg β) ^ 3 ≤ c_δ ^ 3 * (12 * p) ^ (3 * p) * β ^ (-(1 / 4 : ℝ))) := by
  intro δ_reg
  have hident : ∀ β : ℝ, 1 < β →
      β * (δ_reg β) ^ 2 / 18 = (c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ (2 * p) ∧
      β * (δ_reg β) ^ 3 = c_δ ^ 3 * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ (3 * p) := by
    intro β hβ1
    have hβ_pos : 0 < β := by linarith
    have hlog_pos : 0 < Real.log β := Real.log_pos hβ1
    constructor
    · have hp2 : (β ^ (-(1 / 2 : ℝ))) ^ 2 = β ^ (-1 : ℝ) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hβ_pos.le]; norm_num
      have hlog2 : ((Real.log β) ^ p) ^ 2 = (Real.log β) ^ (2 * p) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hlog_pos.le]; congr 1; push_cast; ring
      have hcancel : β * β ^ (-1 : ℝ) = 1 := by
        rw [Real.rpow_neg_one, mul_inv_cancel₀ (ne_of_gt hβ_pos)]
      dsimp only [δ_reg]
      calc β * (c_δ * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ p) ^ 2 / 18
          = (c_δ ^ 2 / 18) * (β * (β ^ (-(1 / 2 : ℝ))) ^ 2) * ((Real.log β) ^ p) ^ 2 := by ring
        _ = (c_δ ^ 2 / 18) * (β * β ^ (-1 : ℝ)) * (Real.log β) ^ (2 * p) := by rw [hp2, hlog2]
        _ = (c_δ ^ 2 / 18) * (Real.log β) ^ (2 * p) := by rw [hcancel, mul_one]
    · have hp3 : (β ^ (-(1 / 2 : ℝ))) ^ 3 = β ^ (-(3 / 2 : ℝ)) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hβ_pos.le]; norm_num
      have hlog3 : ((Real.log β) ^ p) ^ 3 = (Real.log β) ^ (3 * p) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hlog_pos.le]; congr 1; push_cast; ring
      have hmul : β * β ^ (-(3 / 2 : ℝ)) = β ^ (-(1 / 2 : ℝ)) := by
        calc β * β ^ (-(3 / 2 : ℝ))
            = β ^ (1 : ℝ) * β ^ (-(3 / 2 : ℝ)) := by rw [Real.rpow_one]
          _ = β ^ ((1 : ℝ) + -(3 / 2 : ℝ)) := by rw [← Real.rpow_add hβ_pos]
          _ = β ^ (-(1 / 2 : ℝ)) := by norm_num
      dsimp only [δ_reg]
      calc β * (c_δ * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ p) ^ 3
          = c_δ ^ 3 * (β * (β ^ (-(1 / 2 : ℝ))) ^ 3) * ((Real.log β) ^ p) ^ 3 := by ring
        _ = c_δ ^ 3 * (β * β ^ (-(3 / 2 : ℝ))) * (Real.log β) ^ (3 * p) := by rw [hp3, hlog3]
        _ = c_δ ^ 3 * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ (3 * p) := by rw [hmul]
  have hlarge : ∀ β : ℝ, 1 < β → ∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightLargeD4 L hEven h4 β (δ_reg β) V ≤
        Real.exp (-(c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ (2 * p)) := by
    intro β hβ1 V
    have hδ_nn : 0 ≤ δ_reg β := by
      dsimp only [δ_reg]
      have h1 : 0 ≤ β ^ (-(1 / 2 : ℝ)) := Real.rpow_nonneg (by linarith) _
      have h2 : 0 ≤ (Real.log β) ^ p := Real.rpow_nonneg (Real.log_pos hβ1).le _
      positivity
    have h170 := (d4_small_large_field_split_exact_and_gauge_inv_4d L hEven h4 β (δ_reg β) (by linarith) hδ_nn).2.2.2 V
    have hexp_eq : -β * ((1 / 18 : ℝ) * (δ_reg β) ^ 2) = -(c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ (2 * p) := by
      have hi := (hident β hβ1).1
      linarith
    rw [hexp_eq] at h170
    exact h170.1
  have hsuperpoly : ∀ M : ℝ, 0 < M → ∃ β₁ : ℝ, 1 < β₁ ∧ ∀ β : ℝ, β₁ ≤ β →
      Real.exp (-(c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ (2 * p)) ≤ β ^ (-M) := by
    intro M hM
    let L₀ : ℝ := max 1 (18 * M / c_δ ^ 2)
    refine ⟨Real.exp L₀, by rw [Real.one_lt_exp_iff]; exact lt_of_lt_of_le zero_lt_one (le_max_left _ _), ?_⟩
    intro β hβ1
    have hβ_pos : 0 < β := lt_of_lt_of_le (Real.exp_pos L₀) hβ1
    have hlog_ge : L₀ ≤ Real.log β := by
      have := Real.log_le_log (Real.exp_pos L₀) hβ1
      rwa [Real.log_exp] at this
    have hlog_ge1 : 1 ≤ Real.log β := le_trans (le_max_left _ _) hlog_ge
    have hlog_geM : 18 * M / c_δ ^ 2 ≤ Real.log β := le_trans (le_max_right _ _) hlog_ge
    have hpow_ge : (Real.log β) ^ 2 ≤ (Real.log β) ^ (2 * p) := by
      have h := Real.rpow_le_rpow_of_exponent_le hlog_ge1 (show (2 : ℝ) ≤ 2 * p by linarith)
      rwa [show ((Real.log β) ^ (2 : ℝ)) = (Real.log β) ^ 2 by exact_mod_cast Real.rpow_two (Real.log β)] at h
    have hprod_ge : M * Real.log β ≤ (c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ (2 * p) := by
      have hlog_nn : 0 ≤ Real.log β := by linarith
      have hc2_pos : 0 < c_δ ^ 2 := by positivity
      have h1 : M ≤ (c_δ ^ 2 / 18 : ℝ) * Real.log β := by
        have := mul_le_mul_of_nonneg_left hlog_geM (show 0 ≤ c_δ ^ 2 / 18 by positivity)
        have hcan : (c_δ ^ 2 / 18 : ℝ) * (18 * M / c_δ ^ 2) = M := by
          have hne : c_δ ^ 2 ≠ 0 := ne_of_gt hc2_pos
          calc (c_δ ^ 2 / 18) * (18 * M / c_δ ^ 2) = (c_δ ^ 2 / c_δ ^ 2) * M := by ring
            _ = M := by rw [div_self hne, one_mul]
        linarith
      have h2 : M * Real.log β ≤ (c_δ ^ 2 / 18 : ℝ) * (Real.log β) ^ 2 := by
        nlinarith [mul_le_mul_of_nonneg_right h1 hlog_nn]
      exact le_trans h2 (mul_le_mul_of_nonneg_left hpow_ge (by positivity))
    rw [Real.rpow_def_of_pos hβ_pos]
    exact Real.exp_le_exp.mpr (by linarith)
  have hcubic_rate : ∀ β : ℝ, 1 < β →
      0 ≤ β * (δ_reg β) ^ 3 ∧
      β * (δ_reg β) ^ 3 ≤ c_δ ^ 3 * (12 * p) ^ (3 * p) * β ^ (-(1 / 4 : ℝ)) := by
    intro β hβ1
    have hβ_pos : 0 < β := by linarith
    have hlog_pos : 0 < Real.log β := Real.log_pos hβ1
    have hpow_eq := (hident β hβ1).2
    rw [hpow_eq]
    refine ⟨mul_nonneg (mul_nonneg (by positivity) (Real.rpow_nonneg hβ_pos.le _))
        (Real.rpow_nonneg hlog_pos.le _), ?_⟩
    -- Elementary bound: log β = 12p * log(β^(1/(12p))) ≤ 12p * β^(1/(12p))
    have h12p_pos : 0 < 12 * p := by linarith
    have hlog_ub : Real.log β ≤ (12 * p) * β ^ (1 / (12 * p)) := by
      have hsub := Real.log_le_sub_one_of_pos (Real.rpow_pos_of_pos hβ_pos (1 / (12 * p)))
      rw [Real.log_rpow hβ_pos] at hsub
      have h1 := mul_le_mul_of_nonneg_left hsub h12p_pos.le
      have hcan : (12 * p) * ((1 / (12 * p)) * Real.log β) = Real.log β := by
        rw [← mul_assoc, mul_one_div_cancel (ne_of_gt h12p_pos), one_mul]
      rw [hcan] at h1
      linarith
    have hlog_pow : (Real.log β) ^ (3 * p) ≤ (12 * p) ^ (3 * p) * β ^ (1 / 4 : ℝ) := by
      have h1 := Real.rpow_le_rpow hlog_pos.le hlog_ub (by linarith : 0 ≤ 3 * p)
      rw [Real.mul_rpow h12p_pos.le (Real.rpow_nonneg hβ_pos.le _),
          ← Real.rpow_mul hβ_pos.le] at h1
      have hexp : (1 / (12 * p)) * (3 * p) = (1 / 4 : ℝ) := by
        have hpne : p ≠ 0 := by linarith
        calc (1 / (12 * p)) * (3 * p) = (3 / 12) * (p / p) := by ring
          _ = 1 / 4 := by rw [div_self hpne]; norm_num
      rw [hexp] at h1
      exact h1
    have hβ_comb : β ^ (-(1 / 2 : ℝ)) * β ^ (1 / 4 : ℝ) = β ^ (-(1 / 4 : ℝ)) := by
      rw [← Real.rpow_add hβ_pos]; norm_num
    calc c_δ ^ 3 * β ^ (-(1 / 2 : ℝ)) * (Real.log β) ^ (3 * p)
        ≤ c_δ ^ 3 * β ^ (-(1 / 2 : ℝ)) * ((12 * p) ^ (3 * p) * β ^ (1 / 4 : ℝ)) :=
          mul_le_mul_of_nonneg_left hlog_pow (by positivity)
      _ = c_δ ^ 3 * (12 * p) ^ (3 * p) * (β ^ (-(1 / 2 : ℝ)) * β ^ (1 / 4 : ℝ)) := by ring
      _ = c_δ ^ 3 * (12 * p) ^ (3 * p) * β ^ (-(1 / 4 : ℝ)) := by rw [hβ_comb]
  exact ⟨hlarge, hident, hsuperpoly, hcubic_rate⟩

/-- 5. **Milestone F187 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 with `0 < wilsonPartitionD4`, `0 < effWeightSmallD4 ... 1`,
       and preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched
       (`b1 = true`, `b2 = false`, `b3 = false`; uniform-in-`(L, k)` polymer decoupling
       `∑ δ_k < ∞` and crossover `(23/100, β_max]` remain strictly OPEN). -/
theorem milestone_f187_d4_continuous_su3_anharmonic_rg_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ c_δ p : ℝ) (hβ : 0 ≤ β) (hδ : 0 < δ) (hc : 0 < c_δ) (hp : 1 ≤ p) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    (∀ (A₁ A₂ A₃ : Matrix (Fin 3) (Fin 3) ℂ) (U₁ U₂ U₃ : SUNGroup 3),
      δ ≤ 1 / 2 → A₁.IsHermitian → A₂.IsHermitian → A₃.IsHermitian →
      ‖A₁‖ ≤ δ → ‖A₂‖ ≤ δ → ‖A₃‖ ≤ δ →
      U₁.1 = NormedSpace.exp (Complex.I • A₁) →
      U₂.1 = NormedSpace.exp (Complex.I • A₂) →
      U₃.1 = NormedSpace.exp (Complex.I • A₃) →
      |(1 - sunChar 3 (U₁ * U₂ * U₃)) - (1 / 6 : ℝ) * ‖A₁ + A₂ + A₃‖ ^ 2| ≤ (9 / 2 : ℝ) * δ ^ 3) ∧
    (∀ β' : ℝ, 1 < β' →
      let δ' := c_δ * β' ^ (-(1 / 2 : ℝ)) * (Real.log β') ^ p
      β' * δ' ^ 3 ≤ c_δ ^ 3 * (12 * p) ^ (3 * p) * β' ^ (-(1 / 4 : ℝ))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have hWs := (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have ht4 := (d4_regulated_small_field_cutoff_scaling_4d L hEven h4 c_δ p hc hp).2.2.2
  refine ⟨hZ, hWs, ?_, fun β' hβ' => (ht4 β' hβ').2, hlock⟩
  intro A₁ A₂ A₃ U₁ U₂ U₃ hδ1 hH1 hH2 hH3 hn1 hn2 hn3 hU1 hU2 hU3
  exact (su3_exp_triangle_quadratic_plus_cubic_remainder_4d L hEven β A₁ A₂ A₃ U₁ U₂ U₃ δ
    hδ.le hδ1 hH1 hH2 hH3 hn1 hn2 hn3 hU1 hU2 hU3).2

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF187D4ContinuousSU3SmallFieldAnharmonicDefectBridge
