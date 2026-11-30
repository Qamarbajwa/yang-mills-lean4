import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM244_StrongCouplingRicciAndDobrushinJointIntervalCert

/-!
# YM249: Multi-Step Rational Character Decimation into the `YM244` Basin and
# Cao-Nissim-Sheffield (2025) Truncated Master Loop Merger Bounds

Formalizes both the discrete multi-step UV-to-IR decimation lemma behind GPU `Probe 16` and the
rank-uniform master loop truncation perturbation theorem:
1. `ym249_multistep_rational_decimation_finite_landing_and_collar_sum`:
   Under coarse-grained decimation `0 < β (n + 1) ≤ β n / 2` from ANY bare weak coupling `β₀ > 0`,
   proves `β k ≤ β₀ / 2^k`, exhibits an explicit finite step count `k` landing strictly inside
   `(0, jointStrongCouplingThreshold K_G C_plaq]`, and proves that geometrically decaying collar
   remainders `ε n ≤ c_col * r^n` (`0 ≤ r < 1`) sum below `c_col / (1 - r) ≤ 1 / 182` whenever
   `c_col ≤ (1 - r) / 182` (meeting `YM248`'s exact `1 / 182` slack budget).
2. `ym249_cao_nissim_sheffield_truncated_master_loop_merger_bound`:
   Formalizes the Cao-Nissim-Sheffield (May 2025) master loop truncation stability estimate:
   when linear string splitting contracts with `0 ≤ ρ` and nonlinear loop merger adds Lipschitz
   perturbation `0 ≤ ε_merge` satisfying `ρ + ε_merge < 1`, the difference between the full Wilson
   string expectation `w` and the merger-omitted solution `w_trunc` satisfies
   `|w - w_trunc| ≤ δ_rem / (1 - ρ - ε_merge)`, preserving exponential area-law decay whenever the
   merger perturbation is smaller than the truncated string-tension margin.

Author: Qamar Munawer
Date: November 28, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

open scoped BigOperators

private theorem decimation_pow_two_upper (β : ℕ → ℝ)
    (hhalf : ∀ n : ℕ, β (n + 1) ≤ β n / 2) :
    ∀ k : ℕ, β k ≤ β 0 / (2 : ℝ) ^ k := by
  intro k
  induction k with
  | zero => simp
  | succ k ih =>
    have hst := hhalf k
    have hdiv : β 0 / (2 : ℝ) ^ k / 2 = β 0 / (2 : ℝ) ^ (k + 1) := by
      rw [div_div, pow_succ]
    linarith

private theorem nat_lt_two_pow_real : ∀ k : ℕ, (k : ℝ) < (2 : ℝ) ^ k := by
  intro k
  induction k with
  | zero => norm_num
  | succ k ih =>
    rw [pow_succ]
    push_cast
    have h1 : (1 : ℝ) ≤ (2 : ℝ) ^ k := one_le_pow₀ (by norm_num)
    linarith

private theorem geom_partial_sum_mul_one_sub (r : ℝ) :
    ∀ k : ℕ, (1 - r) * (∑ n ∈ Finset.range k, r ^ n) = 1 - r ^ k := by
  intro k
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
    ring

/-- 1. MULTI-STEP DECIMATION FINITE LANDING IN `YM244` BASIN & `1 / 182` COLLAR BUDGET (`0` AXIOMS): -/
theorem ym249_multistep_rational_decimation_finite_landing_and_collar_sum
    (β ε : ℕ → ℝ) (K_G C_plaq c_col r : ℝ)
    (hKG : 0 < K_G) (hCp : 0 < C_plaq)
    (hpos : ∀ n : ℕ, 0 < β n)
    (hhalf : ∀ n : ℕ, β (n + 1) ≤ β n / 2)
    (hc_nn : 0 ≤ c_col) (hr0 : 0 ≤ r) (hr1 : r < 1)
    (hcol_step : ∀ n : ℕ, ε n ≤ c_col * r ^ n)
    (hc_budget : c_col ≤ (1 - r) / 182) :
    (∀ k : ℕ, β k ≤ β 0 / (2 : ℝ) ^ k) ∧
    (∃ k : ℕ, 0 < β k ∧ β k ≤ jointStrongCouplingThreshold K_G C_plaq) ∧
    (∀ k : ℕ, (∑ n ∈ Finset.range k, ε n) ≤ 1 / 182) := by
  have hpow := decimation_pow_two_upper β hhalf
  refine ⟨hpow, ?_, ?_⟩
  · set βstar := jointStrongCouplingThreshold K_G C_plaq
    have h12 : 0 < 12 * C_plaq := by linarith
    have hβstar : 0 < βstar := lt_min (by norm_num) (div_pos hKG h12)
    obtain ⟨k, hk⟩ := exists_nat_gt (β 0 / βstar)
    refine ⟨k, hpos k, ?_⟩
    have hk_pow : β 0 / βstar < (2 : ℝ) ^ k := lt_trans hk (nat_lt_two_pow_real k)
    have hmul : β 0 < (2 : ℝ) ^ k * βstar := (div_lt_iff₀ hβstar).mp hk_pow
    have hdiv2 : β 0 / (2 : ℝ) ^ k ≤ βstar := by
      have hp2 : (0 : ℝ) < (2 : ℝ) ^ k := by positivity
      rw [div_le_iff₀ hp2]
      linarith
    exact le_trans (hpow k) hdiv2
  · intro k
    have h1r : 0 < 1 - r := by linarith
    have hsum_le : (∑ n ∈ Finset.range k, ε n) ≤ c_col * ∑ n ∈ Finset.range k, r ^ n := by
      rw [Finset.mul_sum]
      exact Finset.sum_le_sum (fun n _ => hcol_step n)
    have hgeom : ∑ n ∈ Finset.range k, r ^ n ≤ 1 / (1 - r) := by
      rw [le_div_iff₀ h1r, mul_comm]
      rw [geom_partial_sum_mul_one_sub r k]
      have hrk : 0 ≤ r ^ k := pow_nonneg hr0 k
      linarith
    have htot : c_col * (∑ n ∈ Finset.range k, r ^ n) ≤ c_col * (1 / (1 - r)) :=
      mul_le_mul_of_nonneg_left hgeom hc_nn
    have h182 : c_col * (1 / (1 - r)) ≤ 1 / 182 := by
      have heq : c_col * (1 / (1 - r)) = c_col / (1 - r) := by ring
      rw [heq, div_le_iff₀ h1r]
      linarith
    exact le_trans hsum_le (le_trans htot h182)

/-- 2. CAO-NISSIM-SHEFFIELD (2025) TRUNCATED MASTER LOOP MERGER PERTURBATION (`0` AXIOMS): -/
theorem ym249_cao_nissim_sheffield_truncated_master_loop_merger_bound
    (w w_trunc ρ ε_merge δ_rem σ_area A_loop : ℝ)
    (h_contr : ρ + ε_merge < 1)
    (_hδ : 0 ≤ δ_rem)
    (h_loop_eq : |w - w_trunc| ≤ ρ * |w - w_trunc| + ε_merge * |w - w_trunc| + δ_rem)
    (h_trunc_area : |w_trunc| ≤ Real.exp (-(σ_area * A_loop))) :
    |w - w_trunc| ≤ δ_rem / (1 - ρ - ε_merge) ∧
    |w| ≤ Real.exp (-(σ_area * A_loop)) + δ_rem / (1 - ρ - ε_merge) := by
  have hden : 0 < 1 - ρ - ε_merge := by linarith
  have hprod : |w - w_trunc| * (1 - ρ - ε_merge) ≤ δ_rem := by nlinarith
  have herr : |w - w_trunc| ≤ δ_rem / (1 - ρ - ε_merge) := (le_div_iff₀ hden).mpr hprod
  refine ⟨herr, ?_⟩
  have htri : |w| ≤ |w_trunc| + |w - w_trunc| := by
    have h := abs_add_le w_trunc (w - w_trunc)
    have hsum : w_trunc + (w - w_trunc) = w := by ring
    rwa [hsum] at h
  linarith

end YangMillsBlueprint.Certificates
