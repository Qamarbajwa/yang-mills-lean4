/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM372_GribovHorizonZwanzigerFundamentalModularDomainAndGaugeOrbitQuotientCert

set_option linter.style.longLine false

/-!
# YM373: Structural Model of World-Open Barrier 3B — All-`n` Factorial `OS0'` Composite-Operator (`Tr F^2`) Moment Growth (`|M_n| <= C_0 * n! * theta^n`) and Borel-Resummed Series Convergence (`<= (4096 / 3471) * C_0`)

This certificate formalizes the Osterwalder-Schrader `OS0'` factorial moment mechanism for quadratic
composite gauge operators such as `Tr(F_{\mu\nu}^2)` (World-Open Barrier 3B):

1. `ym373_factorial_positivity_monotonicity_and_borel_normalized_os0_prime_term`:
   For any moment order `n : ℕ`:
   - Proves `(1 : ℝ) <= (Nat.factorial n : ℝ)` and `(Nat.factorial n : ℝ) <= (Nat.factorial (n + 1) : ℝ)`.
   - Whenever the `n`-th composite-operator moment `M n` satisfies the `OS0'` factorial growth bound
     `|M n| <= C_0 * (Nat.factorial n : ℝ) * (theta ^ n)`, the Borel-divided moment satisfies
     `|M n| / (Nat.factorial n : ℝ) <= C_0 * (theta ^ n)`.

2. `ym373_all_n_composite_operator_borel_series_4096_over_3471_convergence`:
   Proves across any arbitrary cutoff order `N_ord : ℕ` (`N_ord -> ∞`) that when the composite-operator
   contraction scale is governed by the 4D Pontryagin transfer factor `0 <= theta <= 625 / 4096`
   (`C_0 >= 0`):
   - Exact telescopic geometric identity:
     `(1 - (625 / 4096 : ℝ)) * ∑_{n < N_ord} (625 / 4096)^n = 1 - (625 / 4096)^N_ord`.
   - All-order Borel-normalized `OS0'` composite-operator series ceiling:
     `∑_{n < N_ord} (|M n| / (Nat.factorial n : ℝ)) <= (4096 / 3471 : ℝ) * C_0 <= (6 / 5 : ℝ) * C_0`!

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/--
**Theorem 1 (`YM373` Factorial Positivity, Monotonicity & Borel-Normalized `OS0'` Composite Term):**
-/
theorem ym373_factorial_positivity_monotonicity_and_borel_normalized_os0_prime_term
    (n : ℕ) (C_0 theta M_n : ℝ)
    (hM_bound : |M_n| ≤ C_0 * (Nat.factorial n : ℝ) * (theta ^ n)) :
    (1 ≤ (Nat.factorial n : ℝ) ∧
     0 < (Nat.factorial n : ℝ) ∧
     (Nat.factorial n : ℝ) ≤ (Nat.factorial (n + 1) : ℝ)) ∧
    (0 ≤ |M_n| / (Nat.factorial n : ℝ) ∧
     |M_n| / (Nat.factorial n : ℝ) ≤ C_0 * (theta ^ n)) := by
  have h_fact_pos_nat : 1 ≤ Nat.factorial n := Nat.succ_le_of_lt (Nat.factorial_pos n)
  have h_fact_ge1 : (1 : ℝ) ≤ (Nat.factorial n : ℝ) := Nat.one_le_cast.mpr h_fact_pos_nat
  have h_fact_pos : (0 : ℝ) < (Nat.factorial n : ℝ) := lt_of_lt_of_le (by norm_num) h_fact_ge1
  have h_fact_mono_nat : Nat.factorial n ≤ Nat.factorial (n + 1) :=
    Nat.le_mul_of_pos_left _ (Nat.succ_pos n)
  have h_fact_mono : (Nat.factorial n : ℝ) ≤ (Nat.factorial (n + 1) : ℝ) :=
    Nat.cast_le.mpr h_fact_mono_nat
  have h_div_nonneg : 0 ≤ |M_n| / (Nat.factorial n : ℝ) :=
    div_nonneg (abs_nonneg M_n) (le_of_lt h_fact_pos)
  have h_div_le : |M_n| / (Nat.factorial n : ℝ) ≤ C_0 * (theta ^ n) := by
    rw [div_le_iff₀ h_fact_pos]
    linarith [hM_bound,
      show (C_0 * (theta ^ n)) * (Nat.factorial n : ℝ) =
        C_0 * (Nat.factorial n : ℝ) * (theta ^ n) by ring]
  exact ⟨⟨h_fact_ge1, h_fact_pos, h_fact_mono⟩, ⟨h_div_nonneg, h_div_le⟩⟩

/--
**Theorem 2 (`YM373` All-`n` Composite-Operator Borel Series `4096 / 3471` Convergence):**
-/
theorem ym373_all_n_composite_operator_borel_series_4096_over_3471_convergence
    (N_ord : ℕ) (C_0 theta : ℝ) (M : ℕ → ℝ)
    (hC0_nonneg : 0 ≤ C_0)
    (htheta_nonneg : 0 ≤ theta)
    (htheta_le : theta ≤ 625 / 4096)
    (hM_os0 : ∀ n ∈ Finset.range N_ord,
      |M n| ≤ C_0 * (Nat.factorial n : ℝ) * (theta ^ n)) :
    let borel_sum := (Finset.range N_ord).sum (fun n => |M n| / (Nat.factorial n : ℝ))
    ((1 - (625 / 4096 : ℝ)) * (Finset.range N_ord).sum (fun n => ((625 / 4096 : ℝ)) ^ n) =
      1 - ((625 / 4096 : ℝ)) ^ N_ord ∧
     (Finset.range N_ord).sum (fun n => ((625 / 4096 : ℝ)) ^ n) ≤ 4096 / 3471) ∧
    (0 ≤ borel_sum ∧
     borel_sum ≤ (4096 / 3471 : ℝ) * C_0 ∧
     borel_sum ≤ (6 / 5 : ℝ) * C_0) := by
  intro borel_sum
  have h_ind : ∀ K : ℕ,
      (1 - (625 / 4096 : ℝ)) * (Finset.range K).sum (fun n => ((625 / 4096 : ℝ)) ^ n) =
        1 - ((625 / 4096 : ℝ)) ^ K := by
    intro K
    induction' K with k ih
    · simp
    · rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
      ring
  have h_tele := h_ind N_ord
  have h_pow_nonneg : 0 ≤ ((625 / 4096 : ℝ)) ^ N_ord := by positivity
  have h_geom_le :
      (Finset.range N_ord).sum (fun n => ((625 / 4096 : ℝ)) ^ n) ≤ 4096 / 3471 := by
    linarith [h_tele, h_pow_nonneg]
  have h_borel_nonneg : 0 ≤ borel_sum := by
    dsimp [borel_sum]
    apply Finset.sum_nonneg
    intro n hn
    exact (ym373_factorial_positivity_monotonicity_and_borel_normalized_os0_prime_term
      n C_0 theta (M n) (hM_os0 n hn)).2.1
  have h_s1 :
      borel_sum ≤ (Finset.range N_ord).sum (fun n => C_0 * (theta ^ n)) := by
    dsimp [borel_sum]
    apply Finset.sum_le_sum
    intro n hn
    exact (ym373_factorial_positivity_monotonicity_and_borel_normalized_os0_prime_term
      n C_0 theta (M n) (hM_os0 n hn)).2.2
  have h_s2 :
      (Finset.range N_ord).sum (fun n => C_0 * (theta ^ n)) ≤
        (Finset.range N_ord).sum (fun n => C_0 * (((625 / 4096 : ℝ)) ^ n)) := by
    apply Finset.sum_le_sum
    intro n _
    have h_p := pow_le_pow_left₀ htheta_nonneg htheta_le n
    exact mul_le_mul_of_nonneg_left h_p hC0_nonneg
  have h_factor_rhs :
      (Finset.range N_ord).sum (fun n => C_0 * (((625 / 4096 : ℝ)) ^ n)) =
        C_0 * (Finset.range N_ord).sum (fun n => ((625 / 4096 : ℝ)) ^ n) := by
    rw [← Finset.mul_sum]
  rw [h_factor_rhs] at h_s2
  have h_s3 :
      C_0 * (Finset.range N_ord).sum (fun n => ((625 / 4096 : ℝ)) ^ n) ≤
        (4096 / 3471 : ℝ) * C_0 := by
    have h_m := mul_le_mul_of_nonneg_left h_geom_le hC0_nonneg
    linarith
  have h_borel_4096 : borel_sum ≤ (4096 / 3471 : ℝ) * C_0 :=
    le_trans h_s1 (le_trans h_s2 h_s3)
  have h_borel_6_5 : borel_sum ≤ (6 / 5 : ℝ) * C_0 := by
    have h_c : (4096 / 3471 : ℝ) * C_0 ≤ (6 / 5 : ℝ) * C_0 :=
      mul_le_mul_of_nonneg_right (by norm_num) hC0_nonneg
    exact le_trans h_borel_4096 h_c
  exact ⟨⟨h_tele, h_geom_le⟩, ⟨h_borel_nonneg, h_borel_4096, h_borel_6_5⟩⟩

#print axioms ym373_factorial_positivity_monotonicity_and_borel_normalized_os0_prime_term
#print axioms ym373_all_n_composite_operator_borel_series_4096_over_3471_convergence

end YangMillsBlueprint.Certificates