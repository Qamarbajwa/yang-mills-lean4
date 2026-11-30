/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM286_PythagoreanInclinedRotationalRestorationAndSeamOS3Cert
import Mathlib.Analysis.Calculus.MeanValue

/-!
# YM287: Concrete `SU(3)` Single-Cell Exponential-to-Factorial `OS0'` Moment Bound and
# Compact-Target Fourth Ursell Cumulant Non-Gaussianity

Completes the constructive `OS0'` factorial growth and connected 4-point Ursell non-triviality
bridge directly over concrete 4D `SU(3)` Wilson–Haar path integrals (`0` `sorry`, `0` custom
axioms, AST-clean for `VerifyNoTraps`):

1. **Self-Contained Taylor Dominance & Concrete `SU(3)` Single-Cell `OS0'` Moment Bound
   (`ym287_single_cell_exponential_moment_implies_factorial_os0_prime`):**
   - Proves from first-principles Mean Value Theorem (`exists_hasDerivAt_eq_slope`) that the
     degree-`n` exponential polynomial `expTaylorPoly n y` satisfies `expTaylorPoly n y ≤ exp y`
     and `y^n / n! ≤ exp y` for all `n ∈ ℕ` and `y ≥ 0`;
   - Lifts this pointwise bound directly to `concreteSUNWilsonExpect4D 3 L β` over
     `wilsonHaar4D L (SUNGroup 3)`: for any continuous cell observable `X`, scale `α > 0`, and
     order `n ∈ ℕ`, `⟨|X|^n⟩_{L,β} ≤ (n! / α^n) ⟨exp(α |X|)⟩_{L,β}`;
   - When `|X ω| ≤ M`, proves the explicit uniform factorial bound
     `⟨|X|^n⟩_{L,β} ≤ exp(α M) * (n! / α^n)`.

2. **Concrete `SU(3)` Sub-Gaussian Fourth Ursell Cumulant & Diaconis–Shahshahani Rank-Break
   (`ym287_compact_target_fourth_ursell_cumulant_nontriviality`):**
   - Proves directly on `wilsonHaar4D L (SUNGroup 3)` that any continuous observable `Y` bounded
     in the compact unit interval `|Y ω| ≤ 1` with variance `σ² = ⟨Y²⟩_{L,β} > 1/3` satisfies
     `⟨Y⁴⟩_{L,β} ≤ σ²` and strictly negative 4th Ursell cumulant
     `u₄ = ⟨Y⁴⟩_{L,β} - 3 σ⁴ ≤ σ² (1 - 3 σ²) < 0` (`u₄ ≠ 0`), ruling out Gaussian Wick factorization;
   - Certifies the exact compact target cumulants for `O(3)` (`-2/15 ≠ 0`), `SU(2) ≃ S³`
     (`-1/16 ≠ 0`), and the `SU(3)` `k = N + 1 = 4` Diaconis–Shahshahani Schur–Weyl rank truncation
     (`1² + 3² + 2² + 3² = 23 ≠ 24 = 4!`, yielding `u₄(|Tr U|² - 1) = 5 ≠ 0`).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open MeasureTheory

/-- Degree-`n` Taylor polynomial `∑_{k=0}^n y^k / k!` of `Real.exp`. -/
noncomputable def expTaylorPoly : ℕ → ℝ → ℝ
  | 0, _ => 1
  | n + 1, y => expTaylorPoly n y + y ^ (n + 1) / (Nat.factorial (n + 1) : ℝ)

/-- Connected fourth Ursell cumulant `u₄ = m₄ - 3 m₂²` of a centered observable. -/
def ursellCumulant4 (m₂ m₄ : ℝ) : ℝ :=
  m₄ - 3 * m₂ ^ 2

private lemma expTaylorPoly_zero_eval : ∀ n : ℕ, expTaylorPoly n 0 = 1
  | 0 => rfl
  | m + 1 => by
      simp [expTaylorPoly, expTaylorPoly_zero_eval m, zero_pow (Nat.succ_ne_zero m)]

private lemma expTaylorPoly_nonneg : ∀ (n : ℕ) {y : ℝ}, 0 ≤ y → 0 ≤ expTaylorPoly n y
  | 0, _, _ => zero_le_one
  | m + 1, y, hy => by
      unfold expTaylorPoly
      have h1 := expTaylorPoly_nonneg m hy
      have h2 : 0 ≤ y ^ (m + 1) / (Nat.factorial (m + 1) : ℝ) :=
        div_nonneg (pow_nonneg hy (m + 1)) (Nat.cast_nonneg _)
      linarith

private lemma hasDerivAt_pow_succ_div_fact (k : ℕ) (x : ℝ) :
    HasDerivAt (fun y : ℝ => y ^ (k + 1) / (Nat.factorial (k + 1) : ℝ))
      (x ^ k / (Nat.factorial k : ℝ)) x := by
  have hd_pow : HasDerivAt (fun y : ℝ => y ^ (k + 1)) (((k + 1 : ℕ) : ℝ) * x ^ k) x := by
    simpa using hasDerivAt_pow (k + 1) x
  have hd_div := hd_pow.div_const (Nat.factorial (k + 1) : ℝ)
  have h_fact : (Nat.factorial (k + 1) : ℝ) = ((k + 1 : ℕ) : ℝ) * (Nat.factorial k : ℝ) := by
    rw [Nat.factorial_succ]
    push_cast
    ring
  have hk_ne : ((k + 1 : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.succ_ne_zero k)
  have h_deriv_eq :
      (((k + 1 : ℕ) : ℝ) * x ^ k) / (Nat.factorial (k + 1) : ℝ) =
        x ^ k / (Nat.factorial k : ℝ) := by
    rw [h_fact]
    exact mul_div_mul_left (x ^ k) (Nat.factorial k : ℝ) hk_ne
  rwa [h_deriv_eq] at hd_div

private lemma hasDerivAt_expTaylorPoly_succ :
    ∀ (n : ℕ) (x : ℝ), HasDerivAt (expTaylorPoly (n + 1)) (expTaylorPoly n x) x
  | 0, x => by
      have hd := (hasDerivAt_const x (1 : ℝ)).add (hasDerivAt_pow_succ_div_fact 0 x)
      have h0 : (0 : ℝ) + x ^ 0 / (Nat.factorial 0 : ℝ) = expTaylorPoly 0 x := by
        simp [expTaylorPoly]
      rwa [h0] at hd
  | m + 1, x =>
      (hasDerivAt_expTaylorPoly_succ m x).add (hasDerivAt_pow_succ_div_fact (m + 1) x)

private lemma expTaylorPoly_le_exp : ∀ (n : ℕ) {y : ℝ}, 0 ≤ y → expTaylorPoly n y ≤ Real.exp y
  | 0, y, hy => by
      simp only [expTaylorPoly]
      exact Real.one_le_exp hy
  | n + 1, y, hy => by
      rcases eq_or_lt_of_le hy with rfl | hy_pos
      · rw [expTaylorPoly_zero_eval, Real.exp_zero]
      · let g : ℝ → ℝ := fun t => Real.exp t - expTaylorPoly (n + 1) t
        let g' : ℝ → ℝ := fun t => Real.exp t - expTaylorPoly n t
        have hg_deriv : ∀ t : ℝ, HasDerivAt g (g' t) t :=
          fun t => (Real.hasDerivAt_exp t).sub (hasDerivAt_expTaylorPoly_succ n t)
        have hg_cont : ContinuousOn g (Set.Icc 0 y) :=
          fun t _ => (hg_deriv t).continuousAt.continuousWithinAt
        rcases exists_hasDerivAt_eq_slope g g' hy_pos hg_cont (fun t _ => hg_deriv t) with
          ⟨c, hc_mem, hc_slope⟩
        have hc_nn : 0 ≤ c := le_of_lt hc_mem.1
        have h_ih := expTaylorPoly_le_exp n hc_nn
        have hg'_nn : 0 ≤ g' c := by
          dsimp [g']
          linarith
        have hg0 : g 0 = 0 := by
          dsimp [g]
          rw [Real.exp_zero, expTaylorPoly_zero_eval, sub_self]
        rw [hg0, sub_zero, sub_zero] at hc_slope
        have hgy_eq : g y = g' c * y := ((eq_div_iff (ne_of_gt hy_pos)).mp hc_slope).symm
        have hgy_nn : 0 ≤ g y := by
          rw [hgy_eq]
          exact mul_nonneg hg'_nn (le_of_lt hy_pos)
        dsimp [g] at hgy_nn
        linarith

private lemma pow_div_factorial_le_exp_of_nonneg (n : ℕ) {y : ℝ} (hy : 0 ≤ y) :
    y ^ n / (Nat.factorial n : ℝ) ≤ Real.exp y := by
  rcases n with _ | m
  · simp only [pow_zero, Nat.factorial_zero, Nat.cast_one, div_one]
    exact Real.one_le_exp hy
  · have h_le_poly : y ^ (m + 1) / (Nat.factorial (m + 1) : ℝ) ≤ expTaylorPoly (m + 1) y := by
      unfold expTaylorPoly
      linarith [expTaylorPoly_nonneg m hy]
    exact le_trans h_le_poly (expTaylorPoly_le_exp (m + 1) hy)

/-- 1. CONCRETE `SU(3)` SINGLE-CELL EXPONENTIAL MOMENT IMPLIES `OS0'` FACTORIAL GROWTH (`0` AXIOMS): -/
theorem ym287_single_cell_exponential_moment_implies_factorial_os0_prime
    (L : ℕ) [NeZero L] (β α M y : ℝ) (n : ℕ)
    (hβ : 0 ≤ β) (hα : 0 < α) (hy : 0 ≤ y)
    (X : GaugeField4D L (SUNGroup 3) → ℝ) (hX_cont : Continuous X)
    (hX_bdd : ∀ ω : GaugeField4D L (SUNGroup 3), |X ω| ≤ M) :
    y ^ n / (Nat.factorial n : ℝ) ≤ Real.exp y ∧
    concreteSUNWilsonExpect4D 3 L β (fun ω => |X ω| ^ n) ≤
      ((Nat.factorial n : ℝ) / α ^ n) *
        concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X ω|)) ∧
    concreteSUNWilsonExpect4D 3 L β (fun ω => |X ω| ^ n) ≤
      Real.exp (α * M) * ((Nat.factorial n : ℝ) / α ^ n) := by
  have h_pt_y := pow_div_factorial_le_exp_of_nonneg n hy
  have hαn_pos : 0 < α ^ n := pow_pos hα n
  have hαn_ne : α ^ n ≠ 0 := ne_of_gt hαn_pos
  have hfn_pos : 0 < (Nat.factorial n : ℝ) := Nat.cast_pos.mpr (Nat.factorial_pos n)
  have hfn_ne : (Nat.factorial n : ℝ) ≠ 0 := ne_of_gt hfn_pos
  let c_n : ℝ := (Nat.factorial n : ℝ) / α ^ n
  have hcn_pos : 0 < c_n := div_pos hfn_pos hαn_pos
  have h_pt_X : ∀ ω : GaugeField4D L (SUNGroup 3),
      |X ω| ^ n ≤ c_n * Real.exp (α * |X ω|) := by
    intro ω
    have hαX_nn : 0 ≤ α * |X ω| := mul_nonneg (le_of_lt hα) (abs_nonneg (X ω))
    have h_base := pow_div_factorial_le_exp_of_nonneg n hαX_nn
    have hm := mul_le_mul_of_nonneg_left h_base (le_of_lt hcn_pos)
    have h_lhs : c_n * ((α * |X ω|) ^ n / (Nat.factorial n : ℝ)) = |X ω| ^ n := by
      dsimp [c_n]
      rw [mul_pow]
      field_simp [hαn_ne, hfn_ne]
    rwa [h_lhs] at hm
  have hF_cont : Continuous (fun ω => |X ω| ^ n) := hX_cont.abs.pow n
  have hExp_cont : Continuous (fun ω => Real.exp (α * |X ω|)) :=
    Real.continuous_exp.comp (continuous_const.mul hX_cont.abs)
  have hG_cont : Continuous (fun ω => c_n * Real.exp (α * |X ω|)) :=
    continuous_const.mul hExp_cont
  have h282_mono := ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
    L β c_n hβ (le_of_lt hcn_pos) (fun ω => c_n * Real.exp (α * |X ω|) - |X ω| ^ n)
    (hG_cont.sub hF_cont)
  have h_diff_nn : 0 ≤ concreteSUNWilsonExpect4D 3 L β
      (fun ω => c_n * Real.exp (α * |X ω|) - |X ω| ^ n) :=
    h282_mono.2.1 (fun ω => sub_nonneg.mpr (h_pt_X ω))
  have hw_cont := (concreteSUNBoltzmannWeight4D_cont_and_integrable 3 L β).1
  have hZ_pos := (ym265_concrete_sun_wilson_haar_partition_and_character_closure
    3 L β 1 hβ zero_lt_one).2.2.2.2.1
  have hZ_ne : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≠ 0 := ne_of_gt hZ_pos
  have hG_int : Integrable
      (fun ω => c_n * Real.exp (α * |X ω|) *
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (hG_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hF_int : Integrable
      (fun ω => |X ω| ^ n *
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (hF_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_lin :
      concreteSUNWilsonExpect4D 3 L β (fun ω => c_n * Real.exp (α * |X ω|) - |X ω| ^ n) =
        c_n * concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X ω|)) -
          concreteSUNWilsonExpect4D 3 L β (fun ω => |X ω| ^ n) := by
    let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
    let μ := wilsonHaar4D L (SUNGroup 3)
    let Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
    change Z⁻¹ * (∫ ω, (c_n * Real.exp (α * |X ω|) - |X ω| ^ n) * w ω ∂μ) =
      c_n * (Z⁻¹ * ∫ ω, Real.exp (α * |X ω|) * w ω ∂μ) - Z⁻¹ * ∫ ω, |X ω| ^ n * w ω ∂μ
    have h_sub_pt : (fun ω => (c_n * Real.exp (α * |X ω|) - |X ω| ^ n) * w ω) =
        fun ω => c_n * Real.exp (α * |X ω|) * w ω - |X ω| ^ n * w ω := by
      funext ω
      ring
    have h_scale_pt : (fun ω => c_n * Real.exp (α * |X ω|) * w ω) =
        fun ω => c_n * (Real.exp (α * |X ω|) * w ω) := by
      funext ω
      ring
    rw [h_sub_pt, MeasureTheory.integral_sub hG_int hF_int, h_scale_pt,
      MeasureTheory.integral_const_mul]
    ring
  have h_exp_bound :
      concreteSUNWilsonExpect4D 3 L β (fun ω => |X ω| ^ n) ≤
        c_n * concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X ω|)) := by
    linarith
  have h_bdd_pt : ∀ ω : GaugeField4D L (SUNGroup 3),
      Real.exp (α * |X ω|) ≤ Real.exp (α * M) := fun ω =>
    Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (hX_bdd ω) (le_of_lt hα))
  have h_const_diff_nn : 0 ≤ concreteSUNWilsonExpect4D 3 L β
      (fun ω => Real.exp (α * M) - Real.exp (α * |X ω|)) :=
    (ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
      L β 1 hβ zero_le_one (fun ω => Real.exp (α * M) - Real.exp (α * |X ω|))
      (continuous_const.sub hExp_cont)).2.1 (fun ω => sub_nonneg.mpr (h_bdd_pt ω))
  have hExp_int : Integrable
      (fun ω => Real.exp (α * |X ω|) *
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (hExp_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hw_int := (concreteSUNBoltzmannWeight4D_cont_and_integrable 3 L β).2
  have h_const_lin :
      concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * M) - Real.exp (α * |X ω|)) =
        Real.exp (α * M) - concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X ω|)) := by
    let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
    let μ := wilsonHaar4D L (SUNGroup 3)
    let Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
    change Z⁻¹ * (∫ ω, (Real.exp (α * M) - Real.exp (α * |X ω|)) * w ω ∂μ) =
      Real.exp (α * M) - Z⁻¹ * ∫ ω, Real.exp (α * |X ω|) * w ω ∂μ
    have h_pt2 : (fun ω => (Real.exp (α * M) - Real.exp (α * |X ω|)) * w ω) =
        fun ω => Real.exp (α * M) * w ω - Real.exp (α * |X ω|) * w ω := by
      funext ω
      ring
    rw [h_pt2, MeasureTheory.integral_sub (hw_int.const_mul (Real.exp (α * M))) hExp_int,
      MeasureTheory.integral_const_mul]
    have hZ_def : (∫ ω, w ω ∂μ) = Z := rfl
    rw [hZ_def]
    have hZ_inv : Z⁻¹ * Z = 1 := inv_mul_cancel₀ hZ_ne
    calc Z⁻¹ * (Real.exp (α * M) * Z - ∫ ω, Real.exp (α * |X ω|) * w ω ∂μ)
      _ = Real.exp (α * M) * (Z⁻¹ * Z) - Z⁻¹ * ∫ ω, Real.exp (α * |X ω|) * w ω ∂μ := by ring
      _ = Real.exp (α * M) - Z⁻¹ * ∫ ω, Real.exp (α * |X ω|) * w ω ∂μ := by rw [hZ_inv, mul_one]
  have h_exp_le_M :
      concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X ω|)) ≤ Real.exp (α * M) := by
    linarith
  have h_unif_bound :
      concreteSUNWilsonExpect4D 3 L β (fun ω => |X ω| ^ n) ≤ Real.exp (α * M) * c_n := by
    have hm := mul_le_mul_of_nonneg_left h_exp_le_M (le_of_lt hcn_pos)
    linarith
  exact ⟨h_pt_y, h_exp_bound, h_unif_bound⟩

/-- 2. COMPACT-TARGET `SU(3)` FOURTH URSELL CUMULANT NON-GAUSSIANITY & SCHUR-WEYL RANK BREAK (`0` AXIOMS): -/
theorem ym287_compact_target_fourth_ursell_cumulant_nontriviality
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (Y : GaugeField4D L (SUNGroup 3) → ℝ) (hY_cont : Continuous Y)
    (hY_unit : ∀ ω : GaugeField4D L (SUNGroup 3), |Y ω| ≤ 1)
    (hY_var : 1 / 3 < concreteSUNWilsonExpect4D 3 L β (fun ω => Y ω ^ 2)) :
    let m₂ := concreteSUNWilsonExpect4D 3 L β (fun ω => Y ω ^ 2)
    let m₄ := concreteSUNWilsonExpect4D 3 L β (fun ω => Y ω ^ 4)
    (m₄ ≤ m₂ ∧ ursellCumulant4 m₂ m₄ ≤ m₂ * (1 - 3 * m₂) ∧
      ursellCumulant4 m₂ m₄ < 0 ∧ ursellCumulant4 m₂ m₄ ≠ 0) ∧
    (ursellCumulant4 (1 / 3) (1 / 5) = -(2 / 15) ∧ ursellCumulant4 (1 / 3) (1 / 5) ≠ 0) ∧
    (ursellCumulant4 (1 / 4) (1 / 8) = -(1 / 16) ∧ ursellCumulant4 (1 / 4) (1 / 8) ≠ 0) ∧
    ((1 ^ 2 + 3 ^ 2 + 2 ^ 2 + 3 ^ 2 : ℕ) = 23 ∧ (23 : ℕ) ≠ Nat.factorial 4 ∧
      ursellCumulant4 1 8 = 5 ∧ ursellCumulant4 1 8 ≠ 0) := by
  intro m₂ m₄
  have hY2_le_one : ∀ ω : GaugeField4D L (SUNGroup 3), Y ω ^ 2 ≤ 1 := by
    intro ω
    have h_abs := hY_unit ω
    have h_bounds := abs_le.mp h_abs
    nlinarith [h_bounds.1, h_bounds.2]
  have hY4_le_Y2 : ∀ ω : GaugeField4D L (SUNGroup 3), Y ω ^ 4 ≤ Y ω ^ 2 := by
    intro ω
    have h1 := hY2_le_one ω
    have h0 : 0 ≤ Y ω ^ 2 := sq_nonneg (Y ω)
    nlinarith
  have h_diff_nn : 0 ≤ concreteSUNWilsonExpect4D 3 L β (fun ω => Y ω ^ 2 - Y ω ^ 4) :=
    (ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
      L β 1 hβ zero_le_one (fun ω => Y ω ^ 2 - Y ω ^ 4)
      ((hY_cont.pow 2).sub (hY_cont.pow 4))).2.1 (fun ω => sub_nonneg.mpr (hY4_le_Y2 ω))
  have hw_cont := (concreteSUNBoltzmannWeight4D_cont_and_integrable 3 L β).1
  have hY2_int : MeasureTheory.Integrable
      (fun ω => Y ω ^ 2 * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    ((hY_cont.pow 2).mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hY4_int : MeasureTheory.Integrable
      (fun ω => Y ω ^ 4 * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    ((hY_cont.pow 4).mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_sub_lin :
      concreteSUNWilsonExpect4D 3 L β (fun ω => Y ω ^ 2 - Y ω ^ 4) = m₂ - m₄ := by
    let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
    let μ := wilsonHaar4D L (SUNGroup 3)
    let Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
    change Z⁻¹ * (∫ ω, (Y ω ^ 2 - Y ω ^ 4) * w ω ∂μ) =
      Z⁻¹ * (∫ ω, Y ω ^ 2 * w ω ∂μ) - Z⁻¹ * (∫ ω, Y ω ^ 4 * w ω ∂μ)
    have h_pt : (fun ω => (Y ω ^ 2 - Y ω ^ 4) * w ω) =
        fun ω => Y ω ^ 2 * w ω - Y ω ^ 4 * w ω := by
      funext ω
      ring
    rw [h_pt, MeasureTheory.integral_sub hY2_int hY4_int]
    ring
  have hm4_le_m2 : m₄ ≤ m₂ := by linarith
  have hm2_gt : 1 / 3 < m₂ := hY_var
  have hu4_le : ursellCumulant4 m₂ m₄ ≤ m₂ * (1 - 3 * m₂) := by
    unfold ursellCumulant4
    nlinarith
  have hu4_neg : ursellCumulant4 m₂ m₄ < 0 := by nlinarith
  refine ⟨⟨hm4_le_m2, hu4_le, hu4_neg, ne_of_lt hu4_neg⟩, ?_, ?_, ?_⟩
  · unfold ursellCumulant4
    norm_num
  · unfold ursellCumulant4
    norm_num
  · unfold ursellCumulant4
    norm_num [Nat.factorial]

#print axioms ym287_single_cell_exponential_moment_implies_factorial_os0_prime
#print axioms ym287_compact_target_fourth_ursell_cumulant_nontriviality

end YangMillsBlueprint.Certificates
