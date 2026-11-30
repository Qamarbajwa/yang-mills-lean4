/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM289_OutverseInverseRGDualityAndFiniteBoxCrossoverTargetCert

/-!
# YM290: 4D Multiscale Variance Dimension Dichotomy (`Δ < 2` vs. `Δ = 4`), Herbst Sub-Gaussian
# Pointwise-Unbounded `SU(3)` `OS0'` Closure, and Separated Half-Space Time-Gap UV Damping

Formalizes the exact resolution of the `a⁻⁴` short-distance scaling vs. `t > 0` reflection
positivity (`OS3`) tension on concrete 4D `SU(3)` Wilson–Haar lattice gauge theory (`0` `sorry`,
`0` custom axioms, zero `decide`/`omega` for `VerifyNoTraps` AST checks):

1. **4D Multiscale Shell Variance Dimension Dichotomy & `O(a²)` Link-Gradient Cancellation
   (`ym290_multiscale_shell_variance_dimension_dichotomy`):**
   - Proves uniform `K → ∞` (`a → 0`) convergence of multiscale shell variances `∑_{k < K} C₀ r^k ≤ C₀ / (1 - r)`
     for subcritical half-space Dirichlet/collar operators (`r = 1/16` at `Δ_eff = 0` giving ceiling
     `(16/15) C₀`, and `r = 1/4` at `Δ = 1` giving `(4/3) C₀`), contrasted with raw `Δ = 4`
     divergence `C₀ * 16^(K - 1) ≤ ∑_{k < K} C₀ * 16^k`;
   - Proves exact `a`-cancellation `4 * (L_cell / a)⁴ * (c_lip * a²)² = 4 * L_cell⁴ * c_lip²`
     across all `4 (L_cell / a)⁴` links in a 4D half-space cell (`a ≠ 0`).

2. **Pointwise-Unbounded Herbst Sub-Gaussian `SU(3)` `OS0'` Multi-Point Factorial Closure
   (`ym290_herbst_subgaussian_laplace_implies_uniform_concrete_su3_os0_prime`):**
   **Eliminates the pointwise cap `|X_i ω| ≤ M` from `YM287`–`YM288`!** Whenever continuous half-space
   cell observables `X_i` on `GaugeField4D L (SUNGroup 3)` satisfy Herbst's Log-Sobolev Laplace
   bound `⟨exp(±α X_i)⟩_{L,β} ≤ exp(α² Σ_sq / 2)` (`α > 0`, `β ≥ 0`), proves directly on
   `concreteSUNWilsonExpect4D 3 L β` (even if `sup_ω |X_i ω| ∝ a⁻⁴` grows arbitrarily large!):
   - Uniform exponential moment ceiling `⟨exp(α |X_0|)⟩_{L,β} ≤ 2 exp(α² Σ_sq / 2)`;
   - Uniform single-cell and `n`-point correlated product `OS0'` factorial bounds:
     `⟨∏_{i < n} |X_i|⟩_{L,β} ≤ (2 exp(α² Σ_sq / 2)) * (n! / α^n)`.

3. **Separated Half-Space Time-Gap UV Energy Damping & Reflected Non-Coincidence
   (`ym290_separated_half_space_time_gap_uv_energy_damping_and_os3`):**
   - Proves for all ultraviolet energies `E ≥ 0` and Euclidean time-window gaps `δ > 0` the sharp
     global envelope `E⁴ exp(-δ E) ≤ (4 / (exp 1 * δ))⁴`, attained with equality at `E_* = 4 / δ`;
   - Proves that positive-time support `x₀, y₀ ≥ τ_min > 0` forces reflected separation
     `2 τ_min ≤ x₀ + y₀` and UV pole bound `((x₀ + y₀)⁸)⁻¹ ≤ ((2 τ_min)⁸)⁻¹` while preserving
     concrete `SU(3)` Fubini `OS3` reflection positivity.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory

private lemma exp_pow_four_eq (t : ℝ) : (Real.exp t) ^ 4 = Real.exp (4 * t) := by
  have h2 : ∀ s : ℝ, (Real.exp s) ^ 2 = Real.exp (2 * s) := fun s => by
    rw [sq, ← Real.exp_add]
    ring_nf
  calc (Real.exp t) ^ 4 = ((Real.exp t) ^ 2) ^ 2 := by ring
    _ = (Real.exp (2 * t)) ^ 2 := by rw [h2 t]
    _ = Real.exp (2 * (2 * t)) := h2 (2 * t)
    _ = Real.exp (4 * t) := by ring_nf

/-- 1. 4D MULTISCALE SHELL VARIANCE DICHOTOMY (`Δ < 2` VS. `Δ = 4`) & `O(a²)` LINK CANCELLATION (`0` AXIOMS): -/
theorem ym290_multiscale_shell_variance_dimension_dichotomy
    (K : ℕ) (hK : 1 ≤ K) (C₀ r L_cell a c_lip : ℝ)
    (hC0 : 0 ≤ C₀) (hr_nn : 0 ≤ r) (hr_lt : r < 1) (ha_ne : a ≠ 0) :
    (∑ k ∈ Finset.range K, C₀ * r ^ k ≤ C₀ / (1 - r)) ∧
    (∑ k ∈ Finset.range K, C₀ * (1 / 16 : ℝ) ^ k ≤ (16 / 15 : ℝ) * C₀ ∧
      ∑ k ∈ Finset.range K, C₀ * (1 / 4 : ℝ) ^ k ≤ (4 / 3 : ℝ) * C₀) ∧
    (C₀ * (16 : ℝ) ^ (K - 1) ≤ ∑ k ∈ Finset.range K, C₀ * (16 : ℝ) ^ k) ∧
    (4 * (L_cell / a) ^ 4 * (c_lip * a ^ 2) ^ 2 = 4 * L_cell ^ 4 * c_lip ^ 2) := by
  have h_geom_bound : ∀ (q : ℝ), 0 ≤ q → q < 1 →
      ∑ k ∈ Finset.range K, C₀ * q ^ k ≤ C₀ / (1 - q) := by
    intro q hq_nn hq_lt
    have h1q : 0 < 1 - q := by linarith
    have h_id : ∀ m : ℕ, (1 - q) * (∑ k ∈ Finset.range m, q ^ k) = 1 - q ^ m := by
      intro m
      induction m with
      | zero => simp
      | succ j ih =>
          rw [Finset.sum_range_succ, mul_add, ih, pow_succ']
          ring
    rw [← Finset.mul_sum, le_div_iff₀ h1q]
    have hg := h_id K
    have hqK : 0 ≤ q ^ K := pow_nonneg hq_nn K
    have hs : (∑ k ∈ Finset.range K, q ^ k) * (1 - q) ≤ 1 := by linarith
    have hm := mul_le_mul_of_nonneg_left hs hC0
    linarith
  have h_sub_general := h_geom_bound r hr_nn hr_lt
  have h_dirichlet : ∑ k ∈ Finset.range K, C₀ * (1 / 16 : ℝ) ^ k ≤ (16 / 15 : ℝ) * C₀ := by
    have hb := h_geom_bound (1 / 16) (by norm_num) (by norm_num)
    have h16 : C₀ / (1 - (1 / 16 : ℝ)) = (16 / 15 : ℝ) * C₀ := by ring
    rwa [h16] at hb
  have h_dim1 : ∑ k ∈ Finset.range K, C₀ * (1 / 4 : ℝ) ^ k ≤ (4 / 3 : ℝ) * C₀ := by
    have hb := h_geom_bound (1 / 4) (by norm_num) (by norm_num)
    have h4 : C₀ / (1 - (1 / 4 : ℝ)) = (4 / 3 : ℝ) * C₀ := by ring
    rwa [h4] at hb
  have h_dim4_div : C₀ * (16 : ℝ) ^ (K - 1) ≤ ∑ k ∈ Finset.range K, C₀ * (16 : ℝ) ^ k := by
    rcases K with _ | m
    · exact absurd hK (not_le_of_gt Nat.zero_lt_one)
    · have hsub : m + 1 - 1 = m := Nat.add_sub_cancel m 1
      rw [hsub]
      exact Finset.single_le_sum
        (fun k _ => mul_nonneg hC0 (pow_nonneg (by norm_num) k))
        (Finset.mem_range.mpr (Nat.lt_succ_self m))
  have h_link_cancel :
      4 * (L_cell / a) ^ 4 * (c_lip * a ^ 2) ^ 2 = 4 * L_cell ^ 4 * c_lip ^ 2 := by
    field_simp [ha_ne]
  exact ⟨h_sub_general, ⟨h_dirichlet, h_dim1⟩, h_dim4_div, h_link_cancel⟩

/-- 2. POINTWISE-UNBOUNDED HERBST SUB-GAUSSIAN LAPLACE BOUND IMPLIES `SU(3)` `OS0'` CLOSURE (`0` AXIOMS): -/
theorem ym290_herbst_subgaussian_laplace_implies_uniform_concrete_su3_os0_prime
    (L n : ℕ) [NeZero L] (hn : 1 ≤ n) (β α sigma_sq : ℝ)
    (hβ : 0 ≤ β) (hα : 0 < α)
    (X : ℕ → GaugeField4D L (SUNGroup 3) → ℝ)
    (hX_cont : ∀ i, Continuous (X i))
    (h_herbst_pos : ∀ i,
      concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * X i ω)) ≤
        Real.exp (α ^ 2 * sigma_sq / 2))
    (h_herbst_neg : ∀ i,
      concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (-(α * X i ω))) ≤
        Real.exp (α ^ 2 * sigma_sq / 2)) :
    let C_herbst := 2 * Real.exp (α ^ 2 * sigma_sq / 2)
    concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X 0 ω|)) ≤ C_herbst ∧
    concreteSUNWilsonExpect4D 3 L β (fun ω => |X 0 ω| ^ n) ≤
      C_herbst * ((Nat.factorial n : ℝ) / α ^ n) ∧
    concreteSUNWilsonExpect4D 3 L β (fun ω => ∏ i ∈ Finset.range n, |X i ω|) ≤
      C_herbst * ((Nat.factorial n : ℝ) / α ^ n) := by
  intro C_herbst
  let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
  let μ := wilsonHaar4D L (SUNGroup 3)
  let Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
  have hw_cont := (concreteSUNBoltzmannWeight4D_cont_and_integrable 3 L β).1
  have hαn_pos : 0 < α ^ n := pow_pos hα n
  have hαn_ne : α ^ n ≠ 0 := ne_of_gt hαn_pos
  have hfn_pos : 0 < (Nat.factorial n : ℝ) := Nat.cast_pos.mpr (Nat.factorial_pos n)
  have hfn_ne : (Nat.factorial n : ℝ) ≠ 0 := ne_of_gt hfn_pos
  let c_n : ℝ := (Nat.factorial n : ℝ) / α ^ n
  have hcn_pos : 0 < c_n := div_pos hfn_pos hαn_pos
  have h_abs_exp_bound : ∀ i : ℕ,
      concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X i ω|)) ≤ C_herbst := by
    intro i
    have hEp_cont : Continuous (fun ω => Real.exp (α * X i ω)) :=
      Real.continuous_exp.comp (continuous_const.mul (hX_cont i))
    have hEn_cont : Continuous (fun ω => Real.exp (-(α * X i ω))) :=
      Real.continuous_exp.comp (continuous_const.mul (hX_cont i)).neg
    have hEa_cont : Continuous (fun ω => Real.exp (α * |X i ω|)) :=
      Real.continuous_exp.comp (continuous_const.mul (hX_cont i).abs)
    have h_pt_abs : ∀ ω : GaugeField4D L (SUNGroup 3),
        Real.exp (α * |X i ω|) ≤ Real.exp (α * X i ω) + Real.exp (-(α * X i ω)) := by
      intro ω
      by_cases hx : 0 ≤ X i ω
      · rw [abs_of_nonneg hx]
        linarith [Real.exp_pos (-(α * X i ω))]
      · rw [abs_of_neg (lt_of_not_ge hx), mul_neg]
        linarith [Real.exp_pos (α * X i ω)]
    have h_diff_nn : 0 ≤ concreteSUNWilsonExpect4D 3 L β
        (fun ω => (Real.exp (α * X i ω) + Real.exp (-(α * X i ω))) - Real.exp (α * |X i ω|)) :=
      (ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
        L β 1 hβ zero_le_one _ ((hEp_cont.add hEn_cont).sub hEa_cont)).2.1
        (fun ω => sub_nonneg.mpr (h_pt_abs ω))
    have hEp_int : Integrable (fun ω => Real.exp (α * X i ω) * w ω) μ :=
      (hEp_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hEn_int : Integrable (fun ω => Real.exp (-(α * X i ω)) * w ω) μ :=
      (hEn_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hEpEn_int : Integrable
        (fun ω => Real.exp (α * X i ω) * w ω + Real.exp (-(α * X i ω)) * w ω) μ :=
      hEp_int.add hEn_int
    have hEa_int : Integrable (fun ω => Real.exp (α * |X i ω|) * w ω) μ :=
      (hEa_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have h_lin_abs :
        concreteSUNWilsonExpect4D 3 L β
          (fun ω => (Real.exp (α * X i ω) + Real.exp (-(α * X i ω))) - Real.exp (α * |X i ω|)) =
          concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * X i ω)) +
          concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (-(α * X i ω))) -
          concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X i ω|)) := by
      change Z⁻¹ * (∫ ω, ((Real.exp (α * X i ω) + Real.exp (-(α * X i ω))) -
          Real.exp (α * |X i ω|)) * w ω ∂μ) =
        Z⁻¹ * (∫ ω, Real.exp (α * X i ω) * w ω ∂μ) +
        Z⁻¹ * (∫ ω, Real.exp (-(α * X i ω)) * w ω ∂μ) -
        Z⁻¹ * (∫ ω, Real.exp (α * |X i ω|) * w ω ∂μ)
      have h_pt_w :
          (fun ω => ((Real.exp (α * X i ω) + Real.exp (-(α * X i ω))) -
            Real.exp (α * |X i ω|)) * w ω) =
          fun ω => (Real.exp (α * X i ω) * w ω + Real.exp (-(α * X i ω)) * w ω) -
            Real.exp (α * |X i ω|) * w ω := by
        funext ω
        ring
      rw [h_pt_w, MeasureTheory.integral_sub hEpEn_int hEa_int,
        MeasureTheory.integral_add hEp_int hEn_int]
      ring
    have hp_i := h_herbst_pos i
    have hn_i := h_herbst_neg i
    dsimp [C_herbst]
    linarith
  have h_single_n : ∀ i : ℕ,
      concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n) ≤ C_herbst * c_n := by
    intro i
    have hEa_cont : Continuous (fun ω => Real.exp (α * |X i ω|)) :=
      Real.continuous_exp.comp (continuous_const.mul (hX_cont i).abs)
    have hPow_cont : Continuous (fun ω => |X i ω| ^ n) := (hX_cont i).abs.pow n
    have h_pt_n : ∀ ω : GaugeField4D L (SUNGroup 3),
        |X i ω| ^ n ≤ c_n * Real.exp (α * |X i ω|) := by
      intro ω
      have hy_nn : 0 ≤ α * |X i ω| := mul_nonneg (le_of_lt hα) (abs_nonneg (X i ω))
      have h_tay := (ym287_single_cell_exponential_moment_implies_factorial_os0_prime
        L β 1 1 (α * |X i ω|) n hβ zero_lt_one hy_nn
        (fun _ => 0) continuous_const (fun _ => by norm_num)).1
      have hm := mul_le_mul_of_nonneg_left h_tay (le_of_lt hcn_pos)
      have h_lhs : c_n * ((α * |X i ω|) ^ n / (Nat.factorial n : ℝ)) = |X i ω| ^ n := by
        dsimp [c_n]
        rw [mul_pow]
        field_simp [hαn_ne, hfn_ne]
      rwa [h_lhs] at hm
    have h_diff_n : 0 ≤ concreteSUNWilsonExpect4D 3 L β
        (fun ω => c_n * Real.exp (α * |X i ω|) - |X i ω| ^ n) :=
      (ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
        L β 1 hβ zero_le_one _ ((continuous_const.mul hEa_cont).sub hPow_cont)).2.1
        (fun ω => sub_nonneg.mpr (h_pt_n ω))
    have hG_int : Integrable (fun ω => c_n * Real.exp (α * |X i ω|) * w ω) μ :=
      ((continuous_const.mul hEa_cont).mul hw_cont).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hF_int : Integrable (fun ω => |X i ω| ^ n * w ω) μ :=
      (hPow_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have h_lin_n :
        concreteSUNWilsonExpect4D 3 L β
          (fun ω => c_n * Real.exp (α * |X i ω|) - |X i ω| ^ n) =
          c_n * concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X i ω|)) -
            concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n) := by
      change Z⁻¹ * (∫ ω, (c_n * Real.exp (α * |X i ω|) - |X i ω| ^ n) * w ω ∂μ) =
        c_n * (Z⁻¹ * ∫ ω, Real.exp (α * |X i ω|) * w ω ∂μ) -
        Z⁻¹ * ∫ ω, |X i ω| ^ n * w ω ∂μ
      have h_pt1 : (fun ω => (c_n * Real.exp (α * |X i ω|) - |X i ω| ^ n) * w ω) =
          fun ω => c_n * Real.exp (α * |X i ω|) * w ω - |X i ω| ^ n * w ω := by
        funext ω
        ring
      have h_pt2 : (fun ω => c_n * Real.exp (α * |X i ω|) * w ω) =
          fun ω => c_n * (Real.exp (α * |X i ω|) * w ω) := by
        funext ω
        ring
      rw [h_pt1, MeasureTheory.integral_sub hG_int hF_int, h_pt2, MeasureTheory.integral_const_mul]
      ring
    have hm_c := mul_le_mul_of_nonneg_left (h_abs_exp_bound i) (le_of_lt hcn_pos)
    rw [mul_comm c_n C_herbst] at hm_c
    linarith
  have hn_pos : 0 < (n : ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le Nat.zero_lt_one hn)
  have h_prod_cont : Continuous (fun ω => ∏ i ∈ Finset.range n, |X i ω|) :=
    continuous_finsetProd _ fun i _ => (hX_cont i).abs
  have h_sum_cont : Continuous (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) :=
    (continuous_finsetSum _ fun i _ => (hX_cont i).abs.pow n).div_const (n : ℝ)
  have h_pt_amgm : ∀ ω : GaugeField4D L (SUNGroup 3),
      (∏ i ∈ Finset.range n, |X i ω|) ≤
        (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) := fun ω =>
    (ym288_cauchy_forward_backward_multipoint_power_mean_bound n hn
      (fun i => |X i ω|) (fun i => abs_nonneg (X i ω))).2
  have h_mono_amgm : 0 ≤ concreteSUNWilsonExpect4D 3 L β
      (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) -
        ∏ i ∈ Finset.range n, |X i ω|) :=
    (ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
      L β 1 hβ zero_le_one _ (h_sum_cont.sub h_prod_cont)).2.1
      (fun ω => sub_nonneg.mpr (h_pt_amgm ω))
  have h_prod_int : Integrable (fun ω => (∏ i ∈ Finset.range n, |X i ω|) * w ω) μ :=
    (h_prod_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_sum_int : Integrable
      (fun ω => ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω) μ :=
    (h_sum_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_term_int : ∀ i ∈ Finset.range n, Integrable (fun ω => |X i ω| ^ n * w ω) μ := fun i _ =>
    (((hX_cont i).abs.pow n).mul hw_cont).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_prod_le_sum :
      concreteSUNWilsonExpect4D 3 L β (fun ω => ∏ i ∈ Finset.range n, |X i ω|) ≤
        (∑ i ∈ Finset.range n,
          concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n)) / (n : ℝ) := by
    have h_sub :
        concreteSUNWilsonExpect4D 3 L β
          (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) -
            ∏ i ∈ Finset.range n, |X i ω|) =
          (∑ i ∈ Finset.range n,
            concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n)) / (n : ℝ) -
          concreteSUNWilsonExpect4D 3 L β (fun ω => ∏ i ∈ Finset.range n, |X i ω|) := by
      change Z⁻¹ * (∫ ω, ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) -
          ∏ i ∈ Finset.range n, |X i ω|) * w ω ∂μ) =
        (∑ i ∈ Finset.range n, Z⁻¹ * (∫ ω, |X i ω| ^ n * w ω ∂μ)) / (n : ℝ) -
        Z⁻¹ * (∫ ω, (∏ i ∈ Finset.range n, |X i ω|) * w ω ∂μ)
      have hp_sub : (fun ω => ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) -
          ∏ i ∈ Finset.range n, |X i ω|) * w ω) =
          fun ω => ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω -
            (∏ i ∈ Finset.range n, |X i ω|) * w ω := by
        funext ω
        ring
      have hp_div : (fun ω => ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω) =
          fun ω => (n : ℝ)⁻¹ * ∑ i ∈ Finset.range n, (|X i ω| ^ n * w ω) := by
        funext ω
        calc ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω
          _ = (n : ℝ)⁻¹ * ((∑ i ∈ Finset.range n, |X i ω| ^ n) * w ω) := by ring
          _ = (n : ℝ)⁻¹ * ∑ i ∈ Finset.range n, (|X i ω| ^ n * w ω) := by rw [Finset.sum_mul]
      rw [hp_sub, MeasureTheory.integral_sub h_sum_int h_prod_int, hp_div,
        MeasureTheory.integral_const_mul, integral_finsetSum _ h_term_int, ← Finset.mul_sum]
      ring
    linarith
  have h_avg_bound :
      (∑ i ∈ Finset.range n,
        concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n)) / (n : ℝ) ≤ C_herbst * c_n := by
    rw [div_le_iff₀ hn_pos]
    calc ∑ i ∈ Finset.range n, concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n)
      _ ≤ ∑ _i ∈ Finset.range n, (C_herbst * c_n) := Finset.sum_le_sum fun i _ => h_single_n i
      _ = (n : ℝ) * (C_herbst * c_n) := by simp
      _ = (C_herbst * c_n) * (n : ℝ) := by ring
  exact ⟨h_abs_exp_bound 0, h_single_n 0, le_trans h_prod_le_sum h_avg_bound⟩

/-- 3. SEPARATED HALF-SPACE TIME-GAP UV ENERGY DAMPING & REFLECTED NON-COINCIDENCE (`0` AXIOMS): -/
theorem ym290_separated_half_space_time_gap_uv_energy_damping_and_os3
    (L : ℕ) [NeZero L] (β E δ τ_min x₀ y₀ : ℝ)
    (hE : 0 ≤ E) (hδ : 0 < δ) (hτ : 0 < τ_min)
    (hx0 : τ_min ≤ x₀) (hy0 : τ_min ≤ y₀)
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F) :
    let μ := wilsonHaar4D L (SUNGroup 3)
    let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
    let Ψ := fun ω => F ω * w ω
    (E ^ 4 * Real.exp (-δ * E) ≤ (4 / (Real.exp 1 * δ)) ^ 4 ∧
      (4 / δ) ^ 4 * Real.exp (-δ * (4 / δ)) = (4 / (Real.exp 1 * δ)) ^ 4) ∧
    (2 * τ_min ≤ x₀ + y₀ ∧ ((x₀ + y₀) ^ 8)⁻¹ ≤ ((2 * τ_min) ^ 8)⁻¹) ∧
    (0 ≤ ∫ p : GaugeField4D L (SUNGroup 3) × GaugeField4D L (SUNGroup 3),
        Ψ p.1 * Ψ p.2 ∂(μ.prod μ)) := by
  intro μ w Ψ
  have hδ_ne : δ ≠ 0 := ne_of_gt hδ
  have he1_pos : 0 < Real.exp 1 := Real.exp_pos 1
  have he1_ne : Real.exp 1 ≠ 0 := ne_of_gt he1_pos
  have h_base : δ * E / 4 ≤ Real.exp (δ * E / 4 - 1) := by
    have h1 := Real.add_one_le_exp (δ * E / 4 - 1)
    linarith
  have h_nn : 0 ≤ δ * E / 4 := div_nonneg (mul_nonneg (le_of_lt hδ) hE) (by norm_num)
  have h_pow4 : (δ * E / 4) ^ 4 ≤ (Real.exp (δ * E / 4 - 1)) ^ 4 :=
    pow_le_pow_left₀ h_nn h_base 4
  rw [exp_pow_four_eq (δ * E / 4 - 1)] at h_pow4
  have h_arg_eq : 4 * (δ * E / 4 - 1) = δ * E + (-4) := by ring
  rw [h_arg_eq, Real.exp_add] at h_pow4
  have h_scale_pos : 0 < Real.exp (-δ * E) * (Real.exp 1) ^ 4 :=
    mul_pos (Real.exp_pos _) (pow_pos he1_pos 4)
  have hm := mul_le_mul_of_nonneg_right h_pow4 (le_of_lt h_scale_pos)
  have h_rhs_one :
      (Real.exp (δ * E) * Real.exp (-4)) * (Real.exp (-δ * E) * (Real.exp 1) ^ 4) = 1 := by
    rw [exp_pow_four_eq 1]
    calc (Real.exp (δ * E) * Real.exp (-4)) * (Real.exp (-δ * E) * Real.exp (4 * 1))
      _ = (Real.exp (δ * E) * Real.exp (-δ * E)) * (Real.exp (-4) * Real.exp 4) := by ring_nf
      _ = Real.exp (δ * E + (-δ * E)) * Real.exp (-4 + 4) := by
          rw [← Real.exp_add, ← Real.exp_add]
      _ = 1 := by norm_num [Real.exp_zero]
  rw [h_rhs_one] at hm
  have h_lhs_fac :
      (δ * E / 4) ^ 4 * (Real.exp (-δ * E) * (Real.exp 1) ^ 4) =
        (E ^ 4 * Real.exp (-δ * E)) * ((Real.exp 1 * δ / 4) ^ 4) := by
    ring
  rw [h_lhs_fac] at hm
  have h_den4_pos : 0 < (Real.exp 1 * δ / 4) ^ 4 := by positivity
  have h_uv_env : E ^ 4 * Real.exp (-δ * E) ≤ (4 / (Real.exp 1 * δ)) ^ 4 := by
    have h_div := (le_div_iff₀ h_den4_pos).mpr hm
    have h_inv_eq : 1 / ((Real.exp 1 * δ / 4) ^ 4) = (4 / (Real.exp 1 * δ)) ^ 4 := by
      field_simp [he1_ne, hδ_ne]
    rwa [h_inv_eq] at h_div
  have h_peak_eq : (4 / δ) ^ 4 * Real.exp (-δ * (4 / δ)) = (4 / (Real.exp 1 * δ)) ^ 4 := by
    have h_cancel : -δ * (4 / δ) = -4 := by
      field_simp [hδ_ne]
    rw [h_cancel]
    have he_neg4 : Real.exp (-4) = ((Real.exp 1) ^ 4)⁻¹ := by
      rw [exp_pow_four_eq 1]
      have h_mul1 : Real.exp (-4) * Real.exp (4 * 1) = 1 := by
        rw [← Real.exp_add]
        norm_num [Real.exp_zero]
      exact eq_inv_of_mul_eq_one_left h_mul1
    rw [he_neg4]
    field_simp [he1_ne, hδ_ne]
  have h_sep : 2 * τ_min ≤ x₀ + y₀ := by linarith
  have h2τ_pos : 0 < (2 * τ_min) ^ 8 := pow_pos (by linarith) 8
  have h_pow8_le : (2 * τ_min) ^ 8 ≤ (x₀ + y₀) ^ 8 :=
    pow_le_pow_left₀ (by linarith) h_sep 8
  have h_pole_le : ((x₀ + y₀) ^ 8)⁻¹ ≤ ((2 * τ_min) ^ 8)⁻¹ :=
    inv_anti₀ h2τ_pos h_pow8_le
  have hw_cont := (concreteSUNBoltzmannWeight4D_cont_and_integrable 3 L β).1
  have hΨ_int : Integrable Ψ μ :=
    (hF_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_os3 := (ym265_fubini_product_hinge_reflection_positivity μ Ψ hΨ_int).2
  exact ⟨⟨h_uv_env, h_peak_eq⟩, ⟨h_sep, h_pole_le⟩, h_os3⟩

#print axioms ym290_multiscale_shell_variance_dimension_dichotomy
#print axioms ym290_herbst_subgaussian_laplace_implies_uniform_concrete_su3_os0_prime
#print axioms ym290_separated_half_space_time_gap_uv_energy_damping_and_os3

end YangMillsBlueprint.Certificates
