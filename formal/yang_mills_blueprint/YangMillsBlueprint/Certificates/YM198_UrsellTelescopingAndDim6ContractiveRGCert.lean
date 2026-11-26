/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import Mathlib.Tactic.Abel
import YangMillsBlueprint.Certificates.YM197_Rung5CAnd5DAreaLawAndContinuumSyncCert

/-!
# YM198: Non-Abelian List Ursell Telescoping, Perturbed Schur-Ursell Exponential Area Law,
and 4D Dimension-6 (`1/4`) Contractive RG Remainder Extinction Under Harmonic Running Driving

Methodology Note: ai is being used as a tool.
Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedVariables false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators Matrix
open Filter Topology

/-- Non-commutative Ursell telescoping sum over any `[Ring R]`. -/
def ym198UrsellTelescope {R : Type*} [Ring R] : List (R × R) → R
  | [] => 0
  | (l, m) :: rest => (l - m) * (rest.map Prod.snd).prod + l * ym198UrsellTelescope rest

/-- 1. EXACT NON-ABELIAN LIST URSELL TELESCOPING & PERTURBED SCHUR-URSELL AREA LAW (`0` AXIOMS): -/
theorem ym198_nonabelian_ursell_telescoping_and_perturbed_area_law :
    (∀ {R : Type*} [Ring R] (ps : List (R × R)),
      (ps.map Prod.fst).prod - (ps.map Prod.snd).prod = ym198UrsellTelescope ps) ∧
    (∀ (W_trace_exp γ : ℕ → ℂ) (C₀ r_F ε_cl : ℝ),
      0 ≤ C₀ → 0 ≤ r_F → 0 ≤ ε_cl →
      0 < r_F + ε_cl → r_F + ε_cl < 1 →
      ‖W_trace_exp 0‖ ≤ C₀ →
      (∀ k : ℕ, ‖γ k‖ ≤ r_F) →
      (∀ k : ℕ, ‖W_trace_exp (k + 1) - γ k * W_trace_exp k‖ ≤ ε_cl * ‖W_trace_exp k‖) →
      let σ_corr := -Real.log (r_F + ε_cl)
      0 < σ_corr ∧
      ∀ R T : ℕ, ‖W_trace_exp (R * T)‖ ≤ C₀ * Real.exp (-(σ_corr * (R : ℝ) * (T : ℝ)))) := by
  refine ⟨?_, ?_⟩
  · intro R _ ps
    induction ps with
    | nil => simp [ym198UrsellTelescope]
    | cons p rest ih =>
      rcases p with ⟨l, m⟩
      simp only [List.map_cons, List.prod_cons, ym198UrsellTelescope, ← ih]
      rw [sub_mul, mul_sub]
      abel
  · intro W_trace_exp γ C₀ r_F ε_cl hC₀ hr_nn hε_nn h_pos h_lt1 h_init h_schur h_ursell σ_corr
    have hσ_pos : 0 < σ_corr := by dsimp [σ_corr]; linarith [Real.log_neg h_pos h_lt1]
    have h_ind : ∀ N : ℕ, ‖W_trace_exp N‖ ≤ C₀ * (r_F + ε_cl) ^ N := by
      intro N
      induction N with
      | zero => simpa using h_init
      | succ k ih =>
        have h_split : W_trace_exp (k + 1) =
            γ k * W_trace_exp k + (W_trace_exp (k + 1) - γ k * W_trace_exp k) := by ring
        have h_tri : ‖W_trace_exp (k + 1)‖ ≤
            ‖γ k * W_trace_exp k‖ + ‖W_trace_exp (k + 1) - γ k * W_trace_exp k‖ := by
          conv_lhs => rw [h_split]
          exact norm_add_le _ _
        have h_m1 : ‖γ k * W_trace_exp k‖ ≤ r_F * ‖W_trace_exp k‖ := by
          rw [norm_mul]
          exact mul_le_mul_of_nonneg_right (h_schur k) (norm_nonneg _)
        have h_step : ‖W_trace_exp (k + 1)‖ ≤ (r_F + ε_cl) * ‖W_trace_exp k‖ := by
          linarith [h_tri, h_m1, h_ursell k]
        calc ‖W_trace_exp (k + 1)‖
          _ ≤ (r_F + ε_cl) * ‖W_trace_exp k‖ := h_step
          _ ≤ (r_F + ε_cl) * (C₀ * (r_F + ε_cl) ^ k) :=
            mul_le_mul_of_nonneg_left ih (le_of_lt h_pos)
          _ = C₀ * (r_F + ε_cl) ^ (k + 1) := by rw [pow_succ']; ring
    refine ⟨hσ_pos, fun R T => ?_⟩
    have h_exp : (r_F + ε_cl) ^ (R * T) = Real.exp (-(σ_corr * (R : ℝ) * (T : ℝ))) := by
      dsimp [σ_corr]
      have h_alg : -((-Real.log (r_F + ε_cl)) * (R : ℝ) * (T : ℝ)) =
          ((R * T : ℕ) : ℝ) * Real.log (r_F + ε_cl) := by push_cast; ring
      rw [h_alg, Real.exp_nat_mul, Real.exp_log h_pos]
    rw [← h_exp]
    exact h_ind (R * T)

/-- 2. CONTRACTIVE RG REMAINDER EXTINCTION WITHOUT SUMMABILITY (`s_k -> 0 -> r_k -> 0`): -/
theorem ym198_contractive_rg_remainder_tendsto_zero
    (θ : ℝ) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (r s : ℕ → ℝ) (hr_nn : ∀ k : ℕ, 0 ≤ r k)
    (hs_lim : Tendsto s atTop (nhds 0))
    (h_step : ∀ k : ℕ, r (k + 1) ≤ θ * r k + s k) :
    Tendsto r atTop (nhds 0) := by
  rw [Metric.tendsto_atTop] at hs_lim ⊢
  intro ε hε
  have h1mθ : 0 < 1 - θ := sub_pos.mpr hθ1
  have hη : 0 < (1 - θ) * (ε / 2) := mul_pos h1mθ (half_pos hε)
  obtain ⟨N₁, hN₁⟩ := hs_lim ((1 - θ) * (ε / 2)) hη
  have hs_le : ∀ k ≥ N₁, s k ≤ (1 - θ) * (ε / 2) := by
    intro k hk
    have hd := hN₁ k hk
    rw [Real.dist_eq, sub_zero] at hd
    exact le_of_lt (lt_of_le_of_lt (le_abs_self (s k)) hd)
  have h_ind : ∀ m : ℕ, r (N₁ + m) ≤ (θ ^ m) * r N₁ + ε / 2 := by
    intro m
    induction m with
    | zero => simp only [Nat.add_zero, pow_zero, one_mul]; linarith
    | succ m ih =>
      have h_rec := h_step (N₁ + m)
      have h_s := hs_le (N₁ + m) (Nat.le_add_right N₁ m)
      have h_mul : θ * r (N₁ + m) ≤ θ * ((θ ^ m) * r N₁ + ε / 2) :=
        mul_le_mul_of_nonneg_left ih hθ0
      have h_eq : N₁ + (m + 1) = (N₁ + m) + 1 := by omega
      rw [h_eq, pow_succ']
      linarith [show θ * ((θ ^ m) * r N₁ + ε / 2) + (1 - θ) * (ε / 2) =
        (θ * θ ^ m) * r N₁ + ε / 2 by ring]
  have h_pow_lim : Tendsto (fun m : ℕ => (θ ^ m) * r N₁) atTop (nhds 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hθ0 hθ1).mul_const (r N₁)
  rw [Metric.tendsto_atTop] at h_pow_lim
  obtain ⟨M₂, hM₂⟩ := h_pow_lim (ε / 2) (half_pos hε)
  refine ⟨N₁ + M₂, fun n hn => ?_⟩
  have hm_ge : M₂ ≤ n - N₁ := by omega
  have hn_eq : n = N₁ + (n - N₁) := by omega
  have hd2 := hM₂ (n - N₁) hm_ge
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (mul_nonneg (pow_nonneg hθ0 _) (hr_nn N₁))] at hd2
  have h_rn := h_ind (n - N₁)
  rw [← hn_eq] at h_rn
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (hr_nn n)]
  linarith

/-- 3. 4D DIMENSION-6 (`θ = 1/4`) `O(1/(k+1))` DECAY UNDER HARMONIC RUNNING SOURCE (`0` AXIOMS): -/
theorem ym198_dim6_quarter_contraction_harmonic_af_rate
    (C_AF : ℝ) (hC : 0 ≤ C_AF)
    (r : ℕ → ℝ) (hr_nn : ∀ k : ℕ, 0 ≤ r k)
    (h_step : ∀ k : ℕ, r (k + 1) ≤ (1 / 4 : ℝ) * r k + C_AF / ((k : ℝ) + 1)) :
    let M := max (r 0) (4 * C_AF)
    (∀ k : ℕ, r k ≤ M / ((k : ℝ) + 1)) ∧
    Tendsto r atTop (nhds 0) := by
  intro M
  have hM_nn : 0 ≤ M := le_trans (hr_nn 0) (le_max_left _ _)
  have h4C : C_AF ≤ (1 / 4 : ℝ) * M := by
    have hm := le_max_right (r 0) (4 * C_AF); linarith
  have h_bound : ∀ k : ℕ, r k ≤ M / ((k : ℝ) + 1) := by
    intro k
    induction k with
    | zero => simp [M]
    | succ k ih =>
      have hk1 : (0 : ℝ) < (k : ℝ) + 1 := by positivity
      have hk2 : (0 : ℝ) < ((k + 1 : ℕ) : ℝ) + 1 := by positivity
      calc r (k + 1)
        _ ≤ (1 / 4 : ℝ) * r k + C_AF / ((k : ℝ) + 1) := h_step k
        _ ≤ (1 / 4 : ℝ) * (M / ((k : ℝ) + 1)) + ((1 / 4 : ℝ) * M) / ((k : ℝ) + 1) :=
          add_le_add (mul_le_mul_of_nonneg_left ih (by norm_num))
            (div_le_div_of_nonneg_right h4C (le_of_lt hk1))
        _ = M / (2 * ((k : ℝ) + 1)) := by field_simp [ne_of_gt hk1]; ring
        _ ≤ M / (((k + 1 : ℕ) : ℝ) + 1) :=
          div_le_div_of_nonneg_left hM_nn hk2 (by push_cast; linarith)
  have hs_zero : Tendsto (fun k : ℕ => C_AF / ((k : ℝ) + 1)) atTop (nhds 0) := by
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨N, hN⟩ := exists_nat_gt (C_AF / ε)
    refine ⟨N, fun n hn => ?_⟩
    have hn_pos : (0 : ℝ) < (n : ℝ) + 1 := by positivity
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (div_nonneg hC (le_of_lt hn_pos)), div_lt_iff₀ hn_pos]
    have hN_le : (N : ℝ) ≤ (n : ℝ) := Nat.cast_le.mpr hn
    have h1 : C_AF / ε < (n : ℝ) + 1 := by linarith
    have h2 := (div_lt_iff₀ hε).mp h1
    linarith [show ((n : ℝ) + 1) * ε = ε * ((n : ℝ) + 1) by ring]
  exact ⟨h_bound, ym198_contractive_rg_remainder_tendsto_zero
    (1 / 4 : ℝ) (by norm_num) (by norm_num) r _ hr_nn hs_zero h_step⟩

end YangMillsBlueprint.Certificates
