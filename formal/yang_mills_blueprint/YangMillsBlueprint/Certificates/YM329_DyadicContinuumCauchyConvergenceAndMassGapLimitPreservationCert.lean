/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM328_InfiniteVolumeThermodynamicLimitAndUniformExponentialSchwingerClusteringCert

/-!
# YM329: Dyadic Continuum Cauchy Convergence (`1/4`-Ratio Tail) and Mass-Gap Floor Preservation

Formalizes:
1. `ym329_dyadic_continuum_quarter_ratio_cauchy_tail_bound`:
   Proves that the `1/4`-ratio dyadic Symanzik refinement tail satisfies
   `(3 / 4 : ℝ) * ∑_{j < M_span} (C_rot / (((2 ^ (K_start + j) * N0 : ℕ) : ℝ) ^ 2)) = (C_rot / (((2 ^ K_start * N0 : ℕ) : ℝ) ^ 2)) * (1 - (1 / 4 : ℝ) ^ M_span)`
   and is uniformly bounded by `(4 / 3 : ℝ) * (C_rot / (((2 ^ K_start * N0 : ℕ) : ℝ) ^ 2))` for all `M_span : ℕ`.
2. `ym329_continuum_mass_gap_floor_preserved_under_cauchy_perturbations`:
   Proves that for any `0 < u_lim <= 625 / 4096` and `0 < M_0`, any dyadic approximant `m_K` within
   `|m_K - physicalHamiltonianMassGap u_lim M_0| <= (1 / 2) * (Real.log (4096 / 625 : ℝ) / M_0)`
   preserves a strictly positive continuum mass-gap floor:
   `0 < (1 / 2 : ℝ) * (Real.log (4096 / 625 : ℝ) / M_0) <= m_K`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/--
**Theorem 1 (`YM329` Dyadic Continuum `1/4`-Ratio Cauchy Tail Bound):**
-/
theorem ym329_dyadic_continuum_quarter_ratio_cauchy_tail_bound
    (C_rot : ℝ) (N0 K_start M_span : ℕ)
    (hC_rot : 0 ≤ C_rot)
    (hN0 : 1 ≤ N0) :
    let base := C_rot / (((2 ^ K_start * N0 : ℕ) : ℝ) ^ 2)
    ((3 / 4 : ℝ) *
        (Finset.range M_span).sum (fun j => C_rot / (((2 ^ (K_start + j) * N0 : ℕ) : ℝ) ^ 2)) =
      base * (1 - (1 / 4 : ℝ) ^ M_span)) ∧
    ((Finset.range M_span).sum (fun j => C_rot / (((2 ^ (K_start + j) * N0 : ℕ) : ℝ) ^ 2)) ≤
      (4 / 3 : ℝ) * base) := by
  intro base
  have hN0_nat_pos : 0 < N0 := Nat.lt_of_lt_of_le (by norm_num) hN0
  have hKs_pos : (0 : ℝ) < ((2 ^ K_start * N0 : ℕ) : ℝ) := by
    have h1 : (0 : ℕ) < 2 ^ K_start * N0 := Nat.mul_pos (pow_pos (by norm_num) K_start) hN0_nat_pos
    exact Nat.cast_pos.mpr h1
  have hKs2_ne : (((2 ^ K_start * N0 : ℕ) : ℝ) ^ 2) ≠ 0 := ne_of_gt (sq_pos_of_pos hKs_pos)
  have h_term : ∀ j : ℕ,
      C_rot / (((2 ^ (K_start + j) * N0 : ℕ) : ℝ) ^ 2) = base * ((1 / 4 : ℝ) ^ j) := by
    intro j
    have h_nat : 2 ^ (K_start + j) * N0 = 2 ^ j * (2 ^ K_start * N0) := by
      rw [pow_add]
      ring
    have h_cast :
        ((2 ^ (K_start + j) * N0 : ℕ) : ℝ) = ((2 : ℝ) ^ j) * ((2 ^ K_start * N0 : ℕ) : ℝ) := by
      rw [h_nat]
      push_cast
      rfl
    have h_four_j : ((2 : ℝ) ^ j) ^ 2 = (4 : ℝ) ^ j := by
      rw [← pow_mul, mul_comm j 2, pow_mul]
      norm_num
    have h_sq_eq :
        (((2 ^ (K_start + j) * N0 : ℕ) : ℝ) ^ 2) =
          (4 : ℝ) ^ j * (((2 ^ K_start * N0 : ℕ) : ℝ) ^ 2) := by
      rw [h_cast]
      have h_mul_sq :
          (((2 : ℝ) ^ j) * ((2 ^ K_start * N0 : ℕ) : ℝ)) ^ 2 =
            (((2 : ℝ) ^ j) ^ 2) * (((2 ^ K_start * N0 : ℕ) : ℝ) ^ 2) := by ring
      rw [h_mul_sq, h_four_j]
    have h4j_ne : (4 : ℝ) ^ j ≠ 0 := ne_of_gt (pow_pos (by norm_num) j)
    dsimp [base]
    rw [h_sq_eq, one_div, inv_pow]
    field_simp [h4j_ne, hKs2_ne]
  have h_sum_rewrite :
      (Finset.range M_span).sum (fun j => C_rot / (((2 ^ (K_start + j) * N0 : ℕ) : ℝ) ^ 2)) =
        base * (Finset.range M_span).sum (fun j => (1 / 4 : ℝ) ^ j) := by
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro j _
    exact h_term j
  have h_tele_q : ∀ M : ℕ,
      (3 / 4 : ℝ) * (Finset.range M).sum (fun j => (1 / 4 : ℝ) ^ j) =
        1 - (1 / 4 : ℝ) ^ M := by
    intro M
    induction' M with m ih
    · simp
    · rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
      ring
  have h_eq :
      (3 / 4 : ℝ) *
          (Finset.range M_span).sum (fun j => C_rot / (((2 ^ (K_start + j) * N0 : ℕ) : ℝ) ^ 2)) =
        base * (1 - (1 / 4 : ℝ) ^ M_span) := by
    rw [h_sum_rewrite]
    calc
      (3 / 4 : ℝ) * (base * (Finset.range M_span).sum (fun j => (1 / 4 : ℝ) ^ j))
          = base * ((3 / 4 : ℝ) * (Finset.range M_span).sum (fun j => (1 / 4 : ℝ) ^ j)) := by ring
      _ = base * (1 - (1 / 4 : ℝ) ^ M_span) := by rw [h_tele_q M_span]
  have h_base_nn : 0 ≤ base := by dsimp [base]; positivity
  have h_pow_nn : 0 ≤ (1 / 4 : ℝ) ^ M_span := by positivity
  have h_rhs_le : base * (1 - (1 / 4 : ℝ) ^ M_span) ≤ base := by
    nlinarith
  have h_sum_le :
      (Finset.range M_span).sum (fun j => C_rot / (((2 ^ (K_start + j) * N0 : ℕ) : ℝ) ^ 2)) ≤
        (4 / 3 : ℝ) * base := by
    linarith [h_eq, h_rhs_le]
  exact ⟨h_eq, h_sum_le⟩

/--
**Theorem 2 (`YM329` Continuum Mass-Gap Floor Preserved Under Cauchy Discretization Perturbations):**
-/
theorem ym329_continuum_mass_gap_floor_preserved_under_cauchy_perturbations
    (u_lim M_0 m_K : ℝ)
    (hu_pos : 0 < u_lim)
    (hu_le : u_lim ≤ 625 / 4096)
    (hM0_pos : 0 < M_0)
    (h_cauchy_tol :
      |m_K - physicalHamiltonianMassGap u_lim M_0| ≤
        (1 / 2 : ℝ) * (Real.log (4096 / 625 : ℝ) / M_0)) :
    (Real.log (4096 / 625 : ℝ) / M_0 ≤ physicalHamiltonianMassGap u_lim M_0) ∧
    (0 < (1 / 2 : ℝ) * (Real.log (4096 / 625 : ℝ) / M_0) ∧
     (1 / 2 : ℝ) * (Real.log (4096 / 625 : ℝ) / M_0) ≤ m_K) := by
  have h_log_le : Real.log u_lim ≤ Real.log (625 / 4096 : ℝ) :=
    Real.log_le_log hu_pos hu_le
  have h_inv_log : -Real.log (625 / 4096 : ℝ) = Real.log (4096 / 625 : ℝ) := by
    rw [← Real.log_inv]
    norm_num
  have h_neg_log : Real.log (4096 / 625 : ℝ) ≤ -Real.log u_lim := by
    linarith [h_log_le, h_inv_log]
  have h_log_pos : 0 < Real.log (4096 / 625 : ℝ) := Real.log_pos (by norm_num)
  have h_floor_pos : 0 < Real.log (4096 / 625 : ℝ) / M_0 := div_pos h_log_pos hM0_pos
  have h_gap_le : Real.log (4096 / 625 : ℝ) / M_0 ≤ physicalHamiltonianMassGap u_lim M_0 := by
    dsimp [physicalHamiltonianMassGap]
    exact div_le_div_of_nonneg_right h_neg_log (le_of_lt hM0_pos)
  have h_abs := abs_le.mp h_cauchy_tol
  exact ⟨h_gap_le, ⟨by positivity, by linarith [h_gap_le, h_abs.1]⟩⟩

#print axioms ym329_dyadic_continuum_quarter_ratio_cauchy_tail_bound
#print axioms ym329_continuum_mass_gap_floor_preserved_under_cauchy_perturbations

end YangMillsBlueprint.Certificates
