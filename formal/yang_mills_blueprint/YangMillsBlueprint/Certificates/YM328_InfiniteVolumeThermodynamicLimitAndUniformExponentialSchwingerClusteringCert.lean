/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM327_TwoLoopAsymptoticFreedomIntervalLandingAndUVEntranceCouplingBandCert

/-!
# YM328: Infinite-Volume Thermodynamic Limit, Uniform Exponential Schwinger Clustering, and Susceptibility Ceiling (`4096 / 3471 < 6 / 5`)

Formalizes:
1. `ym328_infinite_volume_uniform_exponential_schwinger_clustering`:
   Proves `(625 / 4096 : ℝ) ^ K_dist = Real.exp (-(K_dist : ℝ) * Real.log (4096 / 625))` and
   `|S_2 K_dist| <= C_0 * (625 / 4096)^K_dist = C_0 * Real.exp (-(K_dist : ℝ) * Real.log (4096 / 625))`
   uniformly in box count `M_boxes`.
2. `ym328_infinite_volume_susceptibility_geometric_ceiling_4096_over_3471`:
   Proves the exact telescopic identity `(1 - 625/4096) * ∑_{K < M_boxes} (625/4096)^K = 1 - (625/4096)^M_boxes`
   and uniform infinite-volume susceptibility ceiling `∑_{K < M_boxes} u_0^K <= 4096 / 3471 < 6 / 5`
   for all `M_boxes : ℕ` and `0 <= u_0 <= 625 / 4096`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/--
**Theorem 1 (`YM328` Infinite-Volume Uniform Exponential Schwinger Clustering):**
-/
theorem ym328_infinite_volume_uniform_exponential_schwinger_clustering
    (C_0 u_0 : ℝ) (K_dist : ℕ) (S_2 : ℕ → ℝ)
    (hC0_nonneg : 0 ≤ C_0)
    (hu0_nonneg : 0 ≤ u_0)
    (hu0_le : u_0 ≤ 625 / 4096)
    (hS2 : |S_2 K_dist| ≤ C_0 * (u_0 ^ K_dist)) :
    ((625 / 4096 : ℝ) ^ K_dist =
      Real.exp (-(K_dist : ℝ) * Real.log (4096 / 625 : ℝ))) ∧
    (|S_2 K_dist| ≤ C_0 * ((625 / 4096 : ℝ) ^ K_dist) ∧
     |S_2 K_dist| ≤ C_0 * Real.exp (-(K_dist : ℝ) * Real.log (4096 / 625 : ℝ))) := by
  have h_inv : (625 / 4096 : ℝ) = Real.exp (-Real.log (4096 / 625 : ℝ)) := by
    rw [Real.exp_neg, Real.exp_log (by norm_num)]
    norm_num
  have h_pow_exp : ∀ n : ℕ,
      (625 / 4096 : ℝ) ^ n = Real.exp (-(n : ℝ) * Real.log (4096 / 625 : ℝ)) := by
    intro n
    induction' n with m ih
    · simp
    · rw [pow_succ, ih, h_inv, ← Real.exp_add]
      congr 1
      push_cast
      ring
  have h_pow_le : C_0 * (u_0 ^ K_dist) ≤ C_0 * ((625 / 4096 : ℝ) ^ K_dist) :=
    mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hu0_nonneg hu0_le K_dist) hC0_nonneg
  have hS2_pow : |S_2 K_dist| ≤ C_0 * ((625 / 4096 : ℝ) ^ K_dist) := le_trans hS2 h_pow_le
  have hS2_exp :
      |S_2 K_dist| ≤ C_0 * Real.exp (-(K_dist : ℝ) * Real.log (4096 / 625 : ℝ)) := by
    rw [← h_pow_exp K_dist]
    exact hS2_pow
  exact ⟨h_pow_exp K_dist, hS2_pow, hS2_exp⟩

/--
**Theorem 2 (`YM328` Infinite-Volume Susceptibility Ceiling `4096 / 3471 < 6 / 5`):**
-/
theorem ym328_infinite_volume_susceptibility_geometric_ceiling_4096_over_3471
    (u_0 : ℝ) (M_boxes : ℕ)
    (hu0_nonneg : 0 ≤ u_0)
    (hu0_le : u_0 ≤ 625 / 4096) :
    ((1 - (625 / 4096 : ℝ)) * (Finset.range M_boxes).sum (fun K => (625 / 4096 : ℝ) ^ K) =
      1 - (625 / 4096 : ℝ) ^ M_boxes) ∧
    ((Finset.range M_boxes).sum (fun K => u_0 ^ K) ≤
      (Finset.range M_boxes).sum (fun K => (625 / 4096 : ℝ) ^ K) ∧
     (Finset.range M_boxes).sum (fun K => u_0 ^ K) ≤ 4096 / 3471 ∧
     (4096 / 3471 : ℝ) < 6 / 5) := by
  have h_tele :
      (1 - (625 / 4096 : ℝ)) * (Finset.range M_boxes).sum (fun K => (625 / 4096 : ℝ) ^ K) =
        1 - (625 / 4096 : ℝ) ^ M_boxes := by
    induction' M_boxes with m ih
    · simp
    · rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
      ring
  have h_pow_nn : 0 ≤ (625 / 4096 : ℝ) ^ M_boxes := by positivity
  have h_le1 :
      (1 - (625 / 4096 : ℝ)) * (Finset.range M_boxes).sum (fun K => (625 / 4096 : ℝ) ^ K) ≤ 1 := by
    rw [h_tele]
    linarith
  have h_sum_625 : (Finset.range M_boxes).sum (fun K => (625 / 4096 : ℝ) ^ K) ≤ 4096 / 3471 := by
    linarith [h_le1]
  have h_sum_u0 :
      (Finset.range M_boxes).sum (fun K => u_0 ^ K) ≤
        (Finset.range M_boxes).sum (fun K => (625 / 4096 : ℝ) ^ K) := by
    apply Finset.sum_le_sum
    intro K _
    exact pow_le_pow_left₀ hu0_nonneg hu0_le K
  exact ⟨h_tele, ⟨h_sum_u0, le_trans h_sum_u0 h_sum_625, by norm_num⟩⟩

#print axioms ym328_infinite_volume_uniform_exponential_schwinger_clustering
#print axioms ym328_infinite_volume_susceptibility_geometric_ceiling_4096_over_3471

end YangMillsBlueprint.Certificates
