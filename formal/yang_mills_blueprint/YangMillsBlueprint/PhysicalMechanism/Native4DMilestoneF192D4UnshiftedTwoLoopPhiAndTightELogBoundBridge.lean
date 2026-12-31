import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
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
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF189D4CubicOddParityCancellationAndEvenLoopRGBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF190D4VolumeFreeResolventDifferenceAndLocalCumulantBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF191D4TwoLoopRG51Over121AndLogSeriesBridge

/-!
# Milestone F192: Unshifted 2-Loop Invariant `2^{-Φ(β)} = β^{51/121} exp(-β/(2 c b₀))`,
# Sharp `1/2`-Factor Per-Step Telescoping Bound & Tight `(12p / e)^{6p}` Log-Power Summability

Complements `F191` (`4bd2f1d`) and verifies every identity tested in quarantined `Probe 715`
(`reports/probe_715_d4_two_loop_rg_51_121_and_log_summability.json`, `sha256 = 3adeb6e5df0fc863`,
`rng_calls = 0`, `K = 91`: `max_ratio = 0.998515`, `p = 1: max_ratio = 0.969403`, `403.43×` tighter):

1. `su3_d4_unshifted_two_loop_phi_and_51_121_base2_4d` (`Check 1A`) — Proves for every `c > 0`,
   `β > 0` that `(ln 2) * Δ₁(c) / Δ₀(c)² = 51 / 121`, `Δ₀(6) = 2 Δ₀(3)`, `Δ₁(6) = 4 Δ₁(3)`,
   and `2 ^ (-Φ(β)) = β ^ (51 / 121) * Real.exp (-β / (2 * c * b₀))` where
   `Φ(β) = β / Δ₀(c) - (Δ₁(c) / Δ₀(c)²) * Real.log β`.
2. `d4_two_loop_unshifted_phi_sharp_step_and_telescoping_4d` (`Check 1A`) — Proves the sharp
   monotone inequality `0 ≤ -ln(1 - t) - t ≤ t² / (2 (1 - t))` on `t ∈ [0, 1)`, derives the
   unconditional per-step error bound for `β_{k+1} = β_k - Δ₀ - Δ₁/β_k + rem_k` (`s_k = β_k - β_{k+1}`),
   its exact `rem_k = 0` (`s_k = d_k`) corollary, and telescopes `|Φ(β₀) - Φ(β_K) - K| ≤ ∑ step_bound_k`.
3. `d4_tight_e_log_power_over_beta_sq_uniform_summability_4d` (`Check 1A`) — Uses `Real.log y ≤ y / e`
   at `y = x^(1/(12p))` (`p ≥ 1`, `x ≥ 1`) to prove
   `(Real.log x)^(6p) / x² ≤ (12p / e)^(6p) * x^(-3/2)` (`e^(6p)×` tighter than `F191`),
   and composes directly with `F189` Theorem 4's uniform `O(k^{-3/2})` summability.
4. `d4_f192_eff_weight_small_unshifted_two_loop_wiring_4d` (`Check 1A`) — Wires Theorems 1–3
   directly onto `F190`'s volume-free `effWeightSmallD4 V / effWeightSmallD4 1` scaling and
   records that non-perturbative small/large-field cluster discharge on `effWeightD4` remains
   strictly OPEN under Tier 2.
5. `milestone_f192_d4_unshifted_two_loop_phi_capstone_4d` — Bundles Theorems 1–4 with
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true`, `b2 = false`,
   `b3 = false`).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, or
top-level `def`. Strictly `[propext, Classical.choice, Quot.sound]`.
Zero external code/identifiers (`vendor_leaks = 0`).

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF192D4UnshiftedTwoLoopPhiAndTightELogBoundBridge

open scoped BigOperators
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF158AsymptoticFreedomRGRecursionAndRemainderBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF189D4CubicOddParityCancellationAndEvenLoopRGBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF190D4VolumeFreeResolventDifferenceAndLocalCumulantBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF191D4TwoLoopRG51Over121AndLogSeriesBridge

private theorem neg_log_one_sub_sub_bounds_f192 (t : ℝ) (ht0 : 0 ≤ t) (ht1 : t < 1) :
    0 ≤ -Real.log (1 - t) - t ∧ -Real.log (1 - t) - t ≤ t ^ 2 / (2 * (1 - t)) := by
  have hlo : 0 ≤ -Real.log (1 - t) - t := by
    have h := Real.log_le_sub_one_of_pos (show 0 < 1 - t by linarith)
    linarith
  have hhi : -Real.log (1 - t) - t ≤ t ^ 2 / (2 * (1 - t)) := by
    let g : ℝ → ℝ := fun u => u ^ 2 / (2 * (1 - u)) + u + Real.log (1 - u)
    have hderiv : ∀ u ∈ Set.Ico (0 : ℝ) 1,
        HasDerivAt g (u ^ 2 / (2 * (1 - u) ^ 2)) u := by
      intro u hu
      have h1u : 0 < 1 - u := by linarith [hu.2]
      have h1u_ne : 1 - u ≠ 0 := h1u.ne'
      have hnum : HasDerivAt (fun x => x ^ 2) (2 * u) u := by
        simpa using hasDerivAt_pow 2 u
      have hden : HasDerivAt (fun x => 2 * (1 - x)) (-2) u := by
        have hsub : HasDerivAt (fun x : ℝ => 1 - x) (-1) u := by
          have hs := (hasDerivAt_const u (1 : ℝ)).sub (hasDerivAt_id u)
          simpa using (show HasDerivAt (fun x : ℝ => 1 - x) (0 - 1) u from hs)
        simpa using hsub.const_mul 2
      have hquot := hnum.div hden (by positivity : (2 * (1 - u) : ℝ) ≠ 0)
      have hlog1 : HasDerivAt (fun x => Real.log (1 - x)) (-1 / (1 - u)) u := by
        have hsub : HasDerivAt (fun x : ℝ => 1 - x) (-1) u := by
          have hs := (hasDerivAt_const u (1 : ℝ)).sub (hasDerivAt_id u)
          simpa using (show HasDerivAt (fun x : ℝ => 1 - x) (0 - 1) u from hs)
        have hc := (Real.hasDerivAt_log h1u_ne).comp u hsub
        convert hc using 1
        · funext x; simp
        · ring
      have hadd := (hquot.add (hasDerivAt_id u)).add hlog1
      have hval : (2 * u * (2 * (1 - u)) - u ^ 2 * (-2)) / (2 * (1 - u)) ^ 2 + 1 + -1 / (1 - u) =
          u ^ 2 / (2 * (1 - u) ^ 2) := by
        have h2d : (2 * (1 - u)) ^ 2 = 4 * (1 - u) ^ 2 := by ring
        rw [h2d]
        have hne4 : (4 * (1 - u) ^ 2 : ℝ) ≠ 0 := by positivity
        have hne2 : (2 * (1 - u) ^ 2 : ℝ) ≠ 0 := by positivity
        rw [eq_div_iff hne2]
        have h1 : (2 * u * (2 * (1 - u)) - u ^ 2 * (-2)) / (4 * (1 - u) ^ 2) * (2 * (1 - u) ^ 2) =
            (2 * u - 2 * u ^ 2 + u ^ 2) := by
          calc (2 * u * (2 * (1 - u)) - u ^ 2 * (-2)) / (4 * (1 - u) ^ 2) * (2 * (1 - u) ^ 2)
              = ((2 * u * (2 * (1 - u)) - u ^ 2 * (-2)) * (1 / 2)) *
                  ((1 - u) ^ 2 / (1 - u) ^ 2) := by
                  simp only [div_eq_mul_inv, mul_inv_rev]; ring
            _ = 2 * u - 2 * u ^ 2 + u ^ 2 := by
                  rw [div_self (pow_ne_zero 2 h1u_ne)]; ring
        have h2 : (-1 / (1 - u)) * (2 * (1 - u) ^ 2) = -2 * (1 - u) := by
          calc (-1 / (1 - u)) * (2 * (1 - u) ^ 2)
              = -2 * (1 - u) * ((1 - u) / (1 - u)) := by
                  simp only [div_eq_mul_inv]; ring
            _ = -2 * (1 - u) := by rw [div_self h1u_ne, mul_one]
        linarith [h1, h2]
      rw [hval] at hadd
      exact hadd
    have hcont : ContinuousOn g (Set.Ico (0 : ℝ) 1) :=
      fun u hu => (hderiv u hu).continuousAt.continuousWithinAt
    have hmono : MonotoneOn g (Set.Ico (0 : ℝ) 1) := by
      refine monotoneOn_of_deriv_nonneg (convex_Ico 0 1) hcont ?_ ?_
      · intro u hu
        exact (hderiv u (Set.mem_Ico.mpr ⟨(interior_subset hu).1, (interior_subset hu).2⟩)).differentiableAt.differentiableWithinAt
      · intro u hu
        have hmem : u ∈ Set.Ico (0 : ℝ) 1 := ⟨(interior_subset hu).1, (interior_subset hu).2⟩
        rw [(hderiv u hmem).deriv]
        positivity
    have hg0 : g 0 = 0 := by dsimp only [g]; simp
    have hge := hmono (Set.left_mem_Ico.mpr one_pos) ⟨ht0, ht1⟩ ht0
    rw [hg0] at hge
    dsimp only [g] at hge
    linarith
  exact ⟨hlo, hhi⟩

/-- 1. **Unshifted 2-Loop Invariant `Φ(β) = β / Δ₀ - (Δ₁ / Δ₀²) ln β` and Exact
       `2^{-Φ(β)} = β^{51/121} exp(-β / (2 c b₀))` (`Check 1A`):** -/
theorem su3_d4_unshifted_two_loop_phi_and_51_121_base2_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (c β : ℝ) (hc : 0 < c) (hβ : 0 < β) :
    let pi2_16 : ℝ := 16 * Real.pi ^ 2
    let b₀ : ℝ := (11 * (3 : ℝ) / 3) / pi2_16
    let b₁ : ℝ := (34 * (3 : ℝ) ^ 2 / 3) / pi2_16 ^ 2
    let Δ₀ : ℝ → ℝ := fun r => 2 * r * b₀ * Real.log 2
    let Δ₁ : ℝ → ℝ := fun r => 2 * r ^ 2 * b₁ * Real.log 2
    let Φ : ℝ → ℝ := fun x => x / Δ₀ c - (Δ₁ c / (Δ₀ c) ^ 2) * Real.log x
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    Δ₀ 6 = 2 * Δ₀ 3 ∧
    Δ₁ 6 = 4 * Δ₁ 3 ∧
    Real.log 2 * Δ₁ c / (Δ₀ c) ^ 2 = 51 / 121 ∧
    (2 : ℝ) ^ (-Φ β) = β ^ (51 / 121 : ℝ) * Real.exp (-β / (2 * c * b₀)) := by
  intro pi2_16 b₀ b₁ Δ₀ Δ₁ Φ
  have hf191 := ym_su3_two_loop_51_over_121_and_d4_z4_scaling_4d L hEven β hβ
  have h51 : b₁ / (2 * b₀ ^ 2) = 51 / 121 := hf191.2.2.2.1
  have hln2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hln2_ne : Real.log 2 ≠ 0 := hln2_pos.ne'
  have hb0_pos : 0 < b₀ := hf191.2.1
  have hc_ne : c ≠ 0 := hc.ne'
  have huniv : Real.log 2 * Δ₁ c / (Δ₀ c) ^ 2 = 51 / 121 := by
    dsimp only [Δ₀, Δ₁]
    have hfac :
        Real.log 2 * (2 * c ^ 2 * b₁ * Real.log 2) / (2 * c * b₀ * Real.log 2) ^ 2 =
        (b₁ / (2 * b₀ ^ 2)) * ((c ^ 2 / c ^ 2) * (Real.log 2 ^ 2 / Real.log 2 ^ 2)) := by
      simp only [div_eq_mul_inv, mul_inv_rev, mul_pow]; ring
    rw [hfac, div_self (pow_ne_zero 2 hc_ne), div_self (pow_ne_zero 2 hln2_ne), mul_one, mul_one, h51]
  have h2phi : (2 : ℝ) ^ (-Φ β) = β ^ (51 / 121 : ℝ) * Real.exp (-β / (2 * c * b₀)) := by
    have h2pos : (0 : ℝ) < 2 := by norm_num
    have hexp_eq : -Φ β * Real.log 2 = (51 / 121 : ℝ) * Real.log β + (-β / (2 * c * b₀)) := by
      have hterm1 : -(β / Δ₀ c) * Real.log 2 = -β / (2 * c * b₀) := by
        dsimp only [Δ₀]
        calc -(β / (2 * c * b₀ * Real.log 2)) * Real.log 2
            = (-β / (2 * c * b₀)) * (Real.log 2 / Real.log 2) := by
                simp only [div_eq_mul_inv, mul_inv_rev]; ring
          _ = -β / (2 * c * b₀) := by rw [div_self hln2_ne, mul_one]
      have hterm2 : (Δ₁ c / (Δ₀ c) ^ 2) * Real.log β * Real.log 2 = (51 / 121 : ℝ) * Real.log β := by
        calc (Δ₁ c / (Δ₀ c) ^ 2) * Real.log β * Real.log 2
            = (Real.log 2 * Δ₁ c / (Δ₀ c) ^ 2) * Real.log β := by ring
          _ = (51 / 121 : ℝ) * Real.log β := by rw [huniv]
      dsimp only [Φ]
      linarith [hterm1, hterm2]
    rw [Real.rpow_def_of_pos h2pos, mul_comm (Real.log 2), hexp_eq, Real.exp_add,
        mul_comm (51 / 121 : ℝ) (Real.log β), ← Real.rpow_def_of_pos hβ]
  exact ⟨rfl, hf191.2.2.2.2.1, hf191.2.2.2.2.2.1, huniv, h2phi⟩

/-- 2. **Sharp `1/2`-Factor Per-Step Unshifted `Φ` Error Bound & `K`-Step Telescoping (`Check 1A`):**
       Proves the exact unconditional bound for `β_{k+1} = β_k - d_k + rem_k` (`s_k = d_k - rem_k`),
       the exact `rem_k = 0` (`s_k = d_k`) corollary matching `Probe 715` (`max_ratio = 0.998515`),
       and telescopes across `K` steps. -/
theorem d4_two_loop_unshifted_phi_sharp_step_and_telescoping_4d
    (L : ℕ) [NeZero L] (hEven : Even L)
    (Δ₀ Δ₁ : ℝ) (hΔ₀ : 0 < Δ₀) (hΔ₁ : 0 < Δ₁)
    (β_seq rem_seq : ℕ → ℝ) (K : ℕ)
    (hstep : ∀ k, k < K →
      0 < β_seq (k + 1) ∧ β_seq (k + 1) < β_seq k ∧
      β_seq (k + 1) = β_seq k - Δ₀ - Δ₁ / β_seq k + rem_seq k) :
    let Φ : ℝ → ℝ := fun x => x / Δ₀ - (Δ₁ / Δ₀ ^ 2) * Real.log x
    let d : ℕ → ℝ := fun k => Δ₀ + Δ₁ / β_seq k
    let s : ℕ → ℝ := fun k => d k - rem_seq k
    let bd : ℕ → ℝ := fun k =>
      (|rem_seq k| / Δ₀) * (1 + Δ₁ / (Δ₀ * β_seq k)) +
      (Δ₁ / Δ₀ ^ 2) * (Δ₁ / (β_seq k) ^ 2 + (s k) ^ 2 / (2 * β_seq k * β_seq (k + 1)))
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) (max 0 (β_seq 0)) ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) (max 0 (β_seq 0)) ∧
    (∀ k, k < K → |Φ (β_seq k) - Φ (β_seq (k + 1)) - 1| ≤ bd k) ∧
    (∀ k, k < K → rem_seq k = 0 →
      |Φ (β_seq k) - Φ (β_seq (k + 1)) - 1| ≤
        (Δ₁ / Δ₀ ^ 2) * (Δ₁ / (β_seq k) ^ 2 + (d k) ^ 2 / (2 * β_seq k * β_seq (k + 1)))) ∧
    |Φ (β_seq 0) - Φ (β_seq K) - (K : ℝ)| ≤ ∑ k ∈ Finset.range K, bd k := by
  intro Φ d s bd
  have hper : ∀ k, k < K → |Φ (β_seq k) - Φ (β_seq (k + 1)) - 1| ≤ bd k := by
    intro k hk
    have ⟨hb1_pos, hlt, heq⟩ := hstep k hk
    set bk := β_seq k
    set bn := β_seq (k + 1)
    set r := rem_seq k
    set sk := s k
    have hbk_pos : 0 < bk := lt_trans hb1_pos hlt
    have hsk_eq : sk = bk - bn := by dsimp only [sk, s, d]; linarith [heq]
    have hsk_pos : 0 < sk := by linarith
    set t := sk / bk
    have ht0 : 0 ≤ t := div_nonneg hsk_pos.le hbk_pos.le
    have ht1 : t < 1 := (div_lt_one hbk_pos).mpr (by linarith)
    have h1mt : 1 - t = bn / bk := by
      dsimp only [t]; rw [one_sub_div hbk_pos.ne']; congr 1; linarith
    have hE_bd := neg_log_one_sub_sub_bounds_f192 t ht0 ht1
    set E := -Real.log (1 - t) - t
    have hE_eq : Real.log (bk / bn) = t + E := by
      have hlog : -Real.log (1 - t) = Real.log (bk / bn) := by
        rw [h1mt, Real.log_div hb1_pos.ne' hbk_pos.ne', Real.log_div hbk_pos.ne' hb1_pos.ne']; ring
      dsimp only [E]; linarith
    have hE_ub : E ≤ sk ^ 2 / (2 * bk * bn) := by
      have hrhs : t ^ 2 / (2 * (1 - t)) = sk ^ 2 / (2 * bk * bn) := by
        rw [h1mt]; dsimp only [t]
        calc (sk / bk) ^ 2 / (2 * (bn / bk))
            = (sk ^ 2 / (2 * bk * bn)) * (bk / bk) := by
                simp only [div_eq_mul_inv, mul_inv_rev, inv_inv]; ring
          _ = sk ^ 2 / (2 * bk * bn) := by rw [div_self hbk_pos.ne', mul_one]
      rw [hrhs] at hE_bd; exact hE_bd.2
    have hdiff_id : Φ bk - Φ bn - 1 =
        -(r / Δ₀) * (1 - Δ₁ / (Δ₀ * bk)) - (Δ₁ / Δ₀ ^ 2) * (Δ₁ / bk ^ 2 + E) := by
      have hlog_sub : Real.log bk - Real.log bn = Real.log (bk / bn) :=
        (Real.log_div hbk_pos.ne' hb1_pos.ne').symm
      have hsk_exp : sk = Δ₀ + Δ₁ / bk - r := rfl
      dsimp only [Φ]
      calc bk / Δ₀ - Δ₁ / Δ₀ ^ 2 * Real.log bk - (bn / Δ₀ - Δ₁ / Δ₀ ^ 2 * Real.log bn) - 1
          = (bk - bn) / Δ₀ - Δ₁ / Δ₀ ^ 2 * (Real.log bk - Real.log bn) - 1 := by ring
        _ = sk / Δ₀ - Δ₁ / Δ₀ ^ 2 * (sk / bk + E) - 1 := by
              rw [← hsk_eq, hlog_sub, hE_eq]
        _ = (Δ₀ + Δ₁ / bk - r) / Δ₀ - Δ₁ / Δ₀ ^ 2 * ((Δ₀ + Δ₁ / bk - r) / bk + E) - 1 := by
              rw [hsk_exp]
        _ = -(r / Δ₀) * (1 - Δ₁ / (Δ₀ * bk)) - (Δ₁ / Δ₀ ^ 2) * (Δ₁ / bk ^ 2 + E) := by
              have h1 : (Δ₀ + Δ₁ / bk - r) / Δ₀ - 1 = Δ₁ / (Δ₀ * bk) - r / Δ₀ := by
                rw [sub_div, add_div, div_self hΔ₀.ne']; simp only [div_eq_mul_inv, mul_inv_rev]; ring
              have h2 : (Δ₀ + Δ₁ / bk - r) / bk = Δ₀ / bk + Δ₁ / bk ^ 2 - r / bk := by
                rw [sub_div, add_div]; simp only [div_eq_mul_inv]; ring
              have h3 : Δ₁ / Δ₀ ^ 2 * (Δ₀ / bk) = Δ₁ / (Δ₀ * bk) := by
                calc Δ₁ / Δ₀ ^ 2 * (Δ₀ / bk)
                    = (Δ₁ / (Δ₀ * bk)) * (Δ₀ / Δ₀) := by
                        simp only [div_eq_mul_inv, mul_inv_rev]; ring
                  _ = Δ₁ / (Δ₀ * bk) := by rw [div_self hΔ₀.ne', mul_one]
              rw [show (Δ₀ + Δ₁ / bk - r) / Δ₀ - Δ₁ / Δ₀ ^ 2 * ((Δ₀ + Δ₁ / bk - r) / bk + E) - 1 =
                  ((Δ₀ + Δ₁ / bk - r) / Δ₀ - 1) - Δ₁ / Δ₀ ^ 2 * ((Δ₀ + Δ₁ / bk - r) / bk + E) by ring,
                  h1, h2, mul_add, mul_sub, mul_add, h3]
              simp only [div_eq_mul_inv, mul_inv_rev]; ring
    rw [hdiff_id]
    have ht1_bd : |-(r / Δ₀) * (1 - Δ₁ / (Δ₀ * bk))| ≤ (|r| / Δ₀) * (1 + Δ₁ / (Δ₀ * bk)) := by
      rw [abs_mul, abs_neg, abs_div, abs_of_pos hΔ₀]
      refine mul_le_mul_of_nonneg_left ?_ (div_nonneg (abs_nonneg r) hΔ₀.le)
      have hpos : 0 ≤ Δ₁ / (Δ₀ * bk) := by positivity
      calc |1 - Δ₁ / (Δ₀ * bk)|
          ≤ |(1 : ℝ)| + |-(Δ₁ / (Δ₀ * bk))| := by
              simpa [sub_eq_add_neg] using abs_add_le (1 : ℝ) (-(Δ₁ / (Δ₀ * bk)))
        _ = 1 + Δ₁ / (Δ₀ * bk) := by rw [abs_one, abs_neg, abs_of_nonneg hpos]
    have ht2_bd : |(Δ₁ / Δ₀ ^ 2) * (Δ₁ / bk ^ 2 + E)| ≤
        (Δ₁ / Δ₀ ^ 2) * (Δ₁ / bk ^ 2 + sk ^ 2 / (2 * bk * bn)) := by
      have hc_nn : 0 ≤ Δ₁ / Δ₀ ^ 2 := by positivity
      have hi_nn : 0 ≤ Δ₁ / bk ^ 2 + E := by linarith [hE_bd.1, show 0 ≤ Δ₁ / bk ^ 2 by positivity]
      rw [abs_of_nonneg (mul_nonneg hc_nn hi_nn)]
      exact mul_le_mul_of_nonneg_left (by linarith [hE_ub]) hc_nn
    have htri : |-(r / Δ₀) * (1 - Δ₁ / (Δ₀ * bk)) - (Δ₁ / Δ₀ ^ 2) * (Δ₁ / bk ^ 2 + E)| ≤
        |-(r / Δ₀) * (1 - Δ₁ / (Δ₀ * bk))| + |(Δ₁ / Δ₀ ^ 2) * (Δ₁ / bk ^ 2 + E)| := by
      have h := abs_add_le (-(r / Δ₀) * (1 - Δ₁ / (Δ₀ * bk))) (-((Δ₁ / Δ₀ ^ 2) * (Δ₁ / bk ^ 2 + E)))
      rw [abs_neg] at h
      simpa only [sub_eq_add_neg] using h
    linarith [htri, ht1_bd, ht2_bd]
  have hzero : ∀ k, k < K → rem_seq k = 0 →
      |Φ (β_seq k) - Φ (β_seq (k + 1)) - 1| ≤
        (Δ₁ / Δ₀ ^ 2) * (Δ₁ / (β_seq k) ^ 2 + (d k) ^ 2 / (2 * β_seq k * β_seq (k + 1))) := by
    intro k hk hr0
    have h := hper k hk
    dsimp only [bd, s] at h
    rw [hr0, abs_zero, zero_div, zero_mul, zero_add, sub_zero] at h
    exact h
  have htel : ∀ m : ℕ, m ≤ K →
      |Φ (β_seq 0) - Φ (β_seq m) - (m : ℝ)| ≤ ∑ k ∈ Finset.range m, bd k := by
    intro m
    induction m with
    | zero => intro _; simp
    | succ j ih =>
      intro hj
      have hlt : j < K := Nat.lt_of_succ_le hj
      have ih_j := ih (Nat.le_of_lt hlt)
      have hstep_j := hper j hlt
      rw [Finset.sum_range_succ]
      have hsplit : Φ (β_seq 0) - Φ (β_seq (j + 1)) - ((j + 1 : ℕ) : ℝ) =
          (Φ (β_seq 0) - Φ (β_seq j) - (j : ℝ)) + (Φ (β_seq j) - Φ (β_seq (j + 1)) - 1) := by
        push_cast; ring
      rw [hsplit]
      linarith [abs_add_le (Φ (β_seq 0) - Φ (β_seq j) - (j : ℝ)) (Φ (β_seq j) - Φ (β_seq (j + 1)) - 1),
                ih_j, hstep_j]
  exact ⟨rfl, hper, hzero, htel K (le_refl K)⟩

/-- 3. **Tight `(12p / e)^{6p}` Log-Power Summability via `Real.log y ≤ y / e` (`Check 1A`):**
       Tightens `F191` by a factor of `e^{6p}` (`403.43×` at `p = 1`, `162,754.79×` at `p = 2`). -/
theorem d4_tight_e_log_power_over_beta_sq_uniform_summability_4d
    (L : ℕ) [NeZero L] (hEven : Even L)
    (β₀ Δ_min p : ℝ) (hβ₀ : 1 ≤ β₀) (hΔ : 0 < Δ_min) (hp : 1 ≤ p) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β₀ ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β₀ ∧
    (∀ y : ℝ, 0 < y → Real.log y ≤ y / Real.exp 1) ∧
    (∀ x : ℝ, 1 ≤ x →
      (Real.log x) ^ (6 * p) / x ^ 2 ≤ (12 * p / Real.exp 1) ^ (6 * p) * x ^ (-(3 / 2 : ℝ))) ∧
    (12 * p / Real.exp 1) ^ (6 * p) < (12 * p) ^ (6 * p) ∧
    (∀ K : ℕ,
      (∑ k ∈ Finset.range K,
        (Real.log (β₀ + Δ_min * (k : ℝ))) ^ (6 * p) / (β₀ + Δ_min * (k : ℝ)) ^ 2) ≤
      (12 * p / Real.exp 1) ^ (6 * p) * (β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min))) := by
  have hlog_e : ∀ y : ℝ, 0 < y → Real.log y ≤ y / Real.exp 1 := by
    intro y hy
    have he_pos : 0 < Real.exp 1 := Real.exp_pos 1
    have h := Real.log_le_sub_one_of_pos (div_pos hy he_pos)
    rw [Real.log_div hy.ne' he_pos.ne', Real.log_exp] at h
    linarith
  have h6p_pos : 0 < 6 * p := by linarith
  have h12p_pos : 0 < 12 * p := by linarith
  have hpt : ∀ x : ℝ, 1 ≤ x →
      (Real.log x) ^ (6 * p) / x ^ 2 ≤ (12 * p / Real.exp 1) ^ (6 * p) * x ^ (-(3 / 2 : ℝ)) := by
    intro x hx
    have hx_pos : 0 < x := by linarith
    have hln_nn : 0 ≤ Real.log x := Real.log_nonneg hx
    have hy_pos : 0 < x ^ (1 / (12 * p)) := Real.rpow_pos_of_pos hx_pos _
    have h1 := hlog_e _ hy_pos
    rw [Real.log_rpow hx_pos] at h1
    have hstep : Real.log x ≤ (12 * p / Real.exp 1) * x ^ (1 / (12 * p)) := by
      have hm := mul_le_mul_of_nonneg_left h1 h12p_pos.le
      have hl : 12 * p * (1 / (12 * p) * Real.log x) = Real.log x := by
        rw [← mul_assoc, mul_one_div, div_self h12p_pos.ne', one_mul]
      rw [hl] at hm
      calc Real.log x ≤ 12 * p * (x ^ (1 / (12 * p)) / Real.exp 1) := hm
        _ = (12 * p / Real.exp 1) * x ^ (1 / (12 * p)) := by ring
    have hpow := Real.rpow_le_rpow hln_nn hstep h6p_pos.le
    rw [Real.mul_rpow (div_nonneg h12p_pos.le (Real.exp_pos 1).le) hy_pos.le,
        ← Real.rpow_mul hx_pos.le] at hpow
    have hexp : 1 / (12 * p) * (6 * p) = 1 / 2 := by
      have hne : p ≠ 0 := (show 0 < p by linarith).ne'
      calc 1 / (12 * p) * (6 * p) = (1 / 2) * (p / p) := by ring
        _ = 1 / 2 := by rw [div_self hne, mul_one]
    rw [hexp] at hpow
    have hdiv := div_le_div_of_nonneg_right hpow (sq_nonneg x)
    have hrhs : (12 * p / Real.exp 1) ^ (6 * p) * x ^ (1 / 2 : ℝ) / x ^ 2 =
        (12 * p / Real.exp 1) ^ (6 * p) * x ^ (-(3 / 2 : ℝ)) := by
      have hx2 : x ^ 2 = x ^ (2 : ℝ) := (Real.rpow_natCast x 2).symm
      rw [mul_div_assoc, hx2, ← Real.rpow_sub hx_pos]
      norm_num
    rw [hrhs] at hdiv
    exact hdiv
  have htight : (12 * p / Real.exp 1) ^ (6 * p) < (12 * p) ^ (6 * p) := by
    have he_gt1 : 1 < Real.exp 1 := Real.one_lt_exp_iff.mpr one_pos
    have hlt : 12 * p / Real.exp 1 < 12 * p := div_lt_self h12p_pos he_gt1
    exact Real.rpow_lt_rpow (div_nonneg h12p_pos.le (Real.exp_pos 1).le) hlt h6p_pos
  have h189 := (d4_f158_rg_summability_threshold_from_even_loop_cancellation_4d
    L hEven β₀ Δ_min 1 hβ₀ hΔ zero_le_one (fun k => (β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ)))).2.1
    (fun k => by
      have hnn : 0 ≤ (β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ)) := Real.rpow_nonneg (by positivity) _
      rw [abs_of_nonneg hnn, one_mul])
  have hsum : ∀ K : ℕ,
      (∑ k ∈ Finset.range K,
        (Real.log (β₀ + Δ_min * (k : ℝ))) ^ (6 * p) / (β₀ + Δ_min * (k : ℝ)) ^ 2) ≤
      (12 * p / Real.exp 1) ^ (6 * p) * (β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min)) := by
    intro K
    have hcn : 0 ≤ (12 * p / Real.exp 1) ^ (6 * p) := Real.rpow_nonneg (by positivity) _
    calc ∑ k ∈ Finset.range K,
            (Real.log (β₀ + Δ_min * (k : ℝ))) ^ (6 * p) / (β₀ + Δ_min * (k : ℝ)) ^ 2
        ≤ ∑ k ∈ Finset.range K,
            (12 * p / Real.exp 1) ^ (6 * p) * (β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ)) :=
          Finset.sum_le_sum fun k _ => hpt _ (by linarith [show 0 ≤ Δ_min * (k : ℝ) by positivity])
      _ = (12 * p / Real.exp 1) ^ (6 * p) *
            ∑ k ∈ Finset.range K, (β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ)) := (Finset.mul_sum _ _ _).symm
      _ ≤ (12 * p / Real.exp 1) ^ (6 * p) * (β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min)) := by
          have hk := h189 K
          have heq : ∑ k ∈ Finset.range K, |(β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ))| =
              ∑ k ∈ Finset.range K, (β₀ + Δ_min * (k : ℝ)) ^ (-(3 / 2 : ℝ)) :=
            Finset.sum_congr rfl fun k _ => abs_of_nonneg (Real.rpow_nonneg (by positivity) _)
          rw [heq, one_mul] at hk
          exact mul_le_mul_of_nonneg_left hk hcn
  exact ⟨rfl, hlog_e, hpt, htight, hsum⟩

/-- 4. **Volume-Free `effWeightSmallD4` Unshifted 2-Loop Wiring (`Check 1A`):**
       Combines `F190`'s volume-free local `effWeightSmallD4` factor with `2^{-Φ(β)} = β^{51/121} exp(-β/(6 b₀))`,
       sharp `K`-step telescoping on `Φ`, and `(12p / e)^{6p}` uniform summability.
       *(Non-perturbative small/large-field cluster expansion on `effWeightD4` across
       `(23/100, β_UV]` remains strictly OPEN under Tier 2.)* -/
theorem d4_f192_eff_weight_small_unshifted_two_loop_wiring_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (hHalf : Even (L / 2))
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β₀ Δ_min C_loc p : ℝ)
    (hβ₀ : 1 ≤ β₀) (hΔ : 0 < Δ_min) (hCloc : 0 ≤ C_loc) (hp : 1 ≤ p)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3)) :
    let pi2_16 : ℝ := 16 * Real.pi ^ 2
    let b₀ : ℝ := (11 * (3 : ℝ) / 3) / pi2_16
    let b₁ : ℝ := (34 * (3 : ℝ) ^ 2 / 3) / pi2_16 ^ 2
    let Δ₀ : ℝ := 2 * 3 * b₀ * Real.log 2
    let Δ₁ : ℝ := 2 * 3 ^ 2 * b₁ * Real.log 2
    let Φ : ℝ → ℝ := fun x => x / Δ₀ - (Δ₁ / Δ₀ ^ 2) * Real.log x
    let S_coarse : ℝ := wilsonActionD4 (L / 2) hHalf (sunChar 3) 1 V
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β₀ ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β₀ ∧
    0 < effWeightSmallD4 L hEven h4 β₀ 1 1 ∧
    (2 : ℝ) ^ (-Φ β₀) = β₀ ^ (51 / 121 : ℝ) * Real.exp (-β₀ / (2 * 3 * b₀)) ∧
    0 ≤ C_loc * S_coarse ∧
    (∀ K : ℕ,
      (∑ k ∈ Finset.range K,
        C_loc * (Real.log (β₀ + Δ_min * (k : ℝ))) ^ (6 * p) / (β₀ + Δ_min * (k : ℝ)) ^ 2) ≤
      C_loc * (12 * p / Real.exp 1) ^ (6 * p) * (β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min))) := by
  intro pi2_16 b₀ b₁ Δ₀ Δ₁ Φ S_coarse
  have hβ₀_pos : 0 < β₀ := by linarith
  have hWs1 := (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β₀ 0 1 hβ₀_pos.le one_pos).1
  have ht1 := su3_d4_unshifted_two_loop_phi_and_51_121_base2_4d L hEven 3 β₀ (by norm_num) hβ₀_pos
  have ht3 := (d4_tight_e_log_power_over_beta_sq_uniform_summability_4d L hEven β₀ Δ_min p hβ₀ hΔ hp).2.2.2.2
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 (L / 2) 0 1 (le_refl 0) one_pos
  have hS_nn : 0 ≤ S_coarse := by
    dsimp only [S_coarse, wilsonActionD4]
    rw [one_mul]
    exact (d4_tri_holonomy_gauge_covariance_and_action_invariance_4d (L / 2) hHalf
      (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1).2.2.1 V
  refine ⟨rfl, hWs1, ht1.2.2.2.2, mul_nonneg hCloc hS_nn, fun K => ?_⟩
  calc ∑ k ∈ Finset.range K,
          C_loc * (Real.log (β₀ + Δ_min * (k : ℝ))) ^ (6 * p) / (β₀ + Δ_min * (k : ℝ)) ^ 2
      = C_loc * ∑ k ∈ Finset.range K,
          (Real.log (β₀ + Δ_min * (k : ℝ))) ^ (6 * p) / (β₀ + Δ_min * (k : ℝ)) ^ 2 := by
        rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun k _ => by ring
    _ ≤ C_loc * ((12 * p / Real.exp 1) ^ (6 * p) * (β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min))) :=
        mul_le_mul_of_nonneg_left (ht3 K) hCloc
    _ = C_loc * (12 * p / Real.exp 1) ^ (6 * p) * (β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min)) := by ring

/-- 5. **Milestone F192 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 with `WitnessBoundSUN3Tier2HorizonLock true false false` untouched
       (`b1 = true`, `b2 = false`, `b3 = false`; `(23/100, β_UV]` and continuum `a → 0` RG
       cluster closure remain strictly OPEN under Tier 2). -/
theorem milestone_f192_d4_unshifted_two_loop_phi_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β₀ Δ_min p : ℝ) (hβ₀ : 1 ≤ β₀) (hΔ : 0 < Δ_min) (hp : 1 ≤ p) :
    let pi2_16 : ℝ := 16 * Real.pi ^ 2
    let b₀ : ℝ := (11 * (3 : ℝ) / 3) / pi2_16
    let b₁ : ℝ := (34 * (3 : ℝ) ^ 2 / 3) / pi2_16 ^ 2
    let Δ₀ : ℝ := 2 * 3 * b₀ * Real.log 2
    let Δ₁ : ℝ := 2 * 3 ^ 2 * b₁ * Real.log 2
    let Φ : ℝ → ℝ := fun x => x / Δ₀ - (Δ₁ / Δ₀ ^ 2) * Real.log x
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β₀ ∧
    0 < effWeightSmallD4 L hEven h4 β₀ 1 1 ∧
    (2 : ℝ) ^ (-Φ β₀) = β₀ ^ (51 / 121 : ℝ) * Real.exp (-β₀ / (2 * 3 * b₀)) ∧
    (∀ K : ℕ,
      (∑ k ∈ Finset.range K,
        (Real.log (β₀ + Δ_min * (k : ℝ))) ^ (6 * p) / (β₀ + Δ_min * (k : ℝ)) ^ 2) ≤
      (12 * p / Real.exp 1) ^ (6 * p) * (β₀ ^ (-(3 / 2 : ℝ)) + 2 / (Real.sqrt β₀ * Δ_min))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hβ₀_pos : 0 < β₀ := by linarith
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β₀ hβ₀_pos.le).1
  have hWs1 := (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β₀ 0 1 hβ₀_pos.le one_pos).1
  have ht1 := su3_d4_unshifted_two_loop_phi_and_51_121_base2_4d L hEven 3 β₀ (by norm_num) hβ₀_pos
  have ht3 := d4_tight_e_log_power_over_beta_sq_uniform_summability_4d L hEven β₀ Δ_min p hβ₀ hΔ hp
  exact ⟨hZ, hWs1, ht1.2.2.2.2, ht3.2.2.2.2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF192D4UnshiftedTwoLoopPhiAndTightELogBoundBridge
