/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM287_SingleCellExponentialMomentOS0PrimeAndSU3FourthCumulantCert

/-!
# YM288: Self-Contained Cauchy `n`-Variable AM–GM Power Inequality and Multi-Point `n`-Observable
# `OS0'` Factorial Product Closure on Concrete 4D `SU(3)` Wilson–Haar Measure

Closes Gap `YM-A1` by upgrading `YM287`'s single-observable `n!` bound to arbitrary `n`-point
correlated product expectations `⟨∏_{i < n} |X_i|⟩_{L,β}` over `wilsonHaar4D L (SUNGroup 3)`
(`0` `sorry`, `0` custom axioms, zero `rpow`/`decide`/`omega` for `VerifyNoTraps` AST purity):

1. **Cauchy Forward–Backward `n`-Variable Power-Mean Inequality
   (`ym288_cauchy_forward_backward_multipoint_power_mean_bound`):**
   Proves by elementary dyadic `2^k` pairing followed by backward padding with the arithmetic mean
   that for every `n ≥ 1` and every non-negative family `a : ℕ → ℝ` (`0 ≤ a i`),
   `∏_{i < n} a_i ≤ ((∑_{i < n} a_i) / n)^n` and `∏_{i < n} a_i ≤ (∑_{i < n} a_i^n) / n`.

2. **Concrete 4D `SU(3)` Multi-Point `n`-Observable `OS0'` Factorial Growth Closure
   (`ym288_concrete_su3_multipoint_product_os0_prime_factorial_closure`):**
   For any `n ≥ 1` continuous observables `X_0, ..., X_{n-1}` on `GaugeField4D L (SUNGroup 3)`
   uniformly bounded by `|X_i ω| ≤ M` (`α > 0`, `β ≥ 0`), proves directly on
   `concreteSUNWilsonExpect4D 3 L β`:
   `⟨∏_{i < n} |X_i|⟩_{L,β} ≤ exp(α M) * (n! / α^n)`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory

private lemma dyadic_am_gm :
    ∀ (k : ℕ) (y : ℕ → ℝ), (∀ i, 0 ≤ y i) →
      (∏ i ∈ Finset.range (2 ^ k), y i) ≤
        ((∑ i ∈ Finset.range (2 ^ k), y i) / ((2 ^ k : ℕ) : ℝ)) ^ (2 ^ k)
  | 0, y, _ => by simp
  | k + 1, y, hy => by
      let m : ℕ := 2 ^ k
      have hm_pos : 0 < (m : ℝ) := by
        dsimp [m]
        exact_mod_cast pow_pos (by norm_num : 0 < 2) k
      have hm_ne : (m : ℝ) ≠ 0 := ne_of_gt hm_pos
      have h2k1 : 2 ^ (k + 1) = m + m := by
        dsimp [m]
        ring
      rw [h2k1, Finset.prod_range_add, Finset.sum_range_add]
      let A₁ : ℝ := (∑ i ∈ Finset.range m, y i) / (m : ℝ)
      let A₂ : ℝ := (∑ i ∈ Finset.range m, y (m + i)) / (m : ℝ)
      have ih1 := dyadic_am_gm k y hy
      have ih2 := dyadic_am_gm k (fun i => y (m + i)) (fun i => hy (m + i))
      have hp2_nn : 0 ≤ ∏ i ∈ Finset.range (2 ^ k), y (m + i) :=
        Finset.prod_nonneg fun i _ => hy (m + i)
      have hA1_nn : 0 ≤ A₁ :=
        div_nonneg (Finset.sum_nonneg fun i _ => hy i) (le_of_lt hm_pos)
      have hA2_nn : 0 ≤ A₂ :=
        div_nonneg (Finset.sum_nonneg fun i _ => hy (m + i)) (le_of_lt hm_pos)
      have h_mul :
          (∏ i ∈ Finset.range m, y i) * (∏ i ∈ Finset.range m, y (m + i)) ≤
            (A₁ * A₂) ^ m := by
        have hm_step := mul_le_mul ih1 ih2 hp2_nn (pow_nonneg hA1_nn m)
        rwa [← mul_pow] at hm_step
      have h_two_am : A₁ * A₂ ≤ ((A₁ + A₂) / 2) ^ 2 := by
        have hsq : 0 ≤ ((A₁ - A₂) / 2) ^ 2 := sq_nonneg ((A₁ - A₂) / 2)
        linarith
      have h_pow_am :
          (A₁ * A₂) ^ m ≤ (((A₁ + A₂) / 2) ^ 2) ^ m :=
        pow_le_pow_left₀ (mul_nonneg hA1_nn hA2_nn) h_two_am m
      have h_avg_eq :
          (A₁ + A₂) / 2 =
            (∑ x ∈ Finset.range m, y x + ∑ x ∈ Finset.range m, y (m + x)) /
              ((m + m : ℕ) : ℝ) := by
        dsimp [A₁, A₂]
        push_cast
        field_simp [hm_ne]
        ring
      have h_exp_eq : (((A₁ + A₂) / 2) ^ 2) ^ m = ((A₁ + A₂) / 2) ^ (m + m) := by
        rw [← pow_mul, two_mul]
      rw [h_exp_eq, h_avg_eq] at h_pow_am
      exact le_trans h_mul h_pow_am

private lemma nat_le_two_pow : ∀ n : ℕ, n ≤ 2 ^ n
  | 0 => Nat.zero_le _
  | m + 1 => by
      have ih := nat_le_two_pow m
      have h1 : 1 ≤ 2 ^ m := Nat.one_le_pow m 2 (by norm_num)
      have h_two : 2 ^ (m + 1) = 2 ^ m + 2 ^ m := by ring
      rw [h_two]
      exact Nat.add_le_add ih h1

/-- 1. CAUCHY `n`-VARIABLE AM–GM AND `n`-TH POWER MEAN BOUND (`0` AXIOMS, AST-CLEAN): -/
theorem ym288_cauchy_forward_backward_multipoint_power_mean_bound
    (n : ℕ) (hn : 1 ≤ n) (a : ℕ → ℝ) (ha : ∀ i, 0 ≤ a i) :
    (∏ i ∈ Finset.range n, a i ≤ ((∑ i ∈ Finset.range n, a i) / (n : ℝ)) ^ n) ∧
    (∏ i ∈ Finset.range n, a i ≤ (∑ i ∈ Finset.range n, (a i) ^ n) / (n : ℝ)) := by
  have h_general_amgm :
      ∀ (x : ℕ → ℝ), (∀ i, 0 ≤ x i) →
        ∏ i ∈ Finset.range n, x i ≤ ((∑ i ∈ Finset.range n, x i) / (n : ℝ)) ^ n := by
    intro x hx
    let K : ℕ := 2 ^ n
    let d : ℕ := K - n
    have h_le_K : n ≤ K := nat_le_two_pow n
    have hK_eq : K = n + d := (Nat.add_sub_of_le h_le_K).symm
    have hn_pos : 0 < (n : ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le Nat.zero_lt_one hn)
    have hn_ne : (n : ℝ) ≠ 0 := ne_of_gt hn_pos
    have hK_pos : 0 < (K : ℝ) := by
      dsimp [K]
      exact_mod_cast pow_pos (by norm_num : 0 < 2) n
    have hK_ne : (K : ℝ) ≠ 0 := ne_of_gt hK_pos
    let A : ℝ := (∑ i ∈ Finset.range n, x i) / (n : ℝ)
    have hA_nn : 0 ≤ A := div_nonneg (Finset.sum_nonneg fun i _ => hx i) (le_of_lt hn_pos)
    let y : ℕ → ℝ := fun i => if i < n then x i else A
    have hy_nn : ∀ i, 0 ≤ y i := fun i => by
      dsimp [y]
      split_ifs
      · exact hx i
      · exact hA_nn
    have h_dy := dyadic_am_gm n y hy_nn
    change (∏ i ∈ Finset.range K, y i) ≤ ((∑ i ∈ Finset.range K, y i) / (K : ℝ)) ^ K at h_dy
    have h_prod_y : (∏ i ∈ Finset.range K, y i) = (∏ i ∈ Finset.range n, x i) * A ^ d := by
      rw [hK_eq, Finset.prod_range_add]
      have hp1 : (∏ i ∈ Finset.range n, y i) = ∏ i ∈ Finset.range n, x i := by
        refine Finset.prod_congr rfl fun i hi => ?_
        have hi_lt : i < n := Finset.mem_range.mp hi
        simp [y, hi_lt]
      have hp2 : (∏ i ∈ Finset.range d, y (n + i)) = A ^ d := by
        have h_const : ∀ i ∈ Finset.range d, y (n + i) = A := by
          intro i _
          have h_not_lt : ¬(n + i < n) := not_lt_of_ge (Nat.le_add_right n i)
          simp [y, h_not_lt]
        rw [Finset.prod_congr rfl h_const, Finset.prod_const, Finset.card_range]
      rw [hp1, hp2]
    have h_sum_y : (∑ i ∈ Finset.range K, y i) / (K : ℝ) = A := by
      have hs_split : (∑ i ∈ Finset.range K, y i) = (n : ℝ) * A + (d : ℝ) * A := by
        rw [hK_eq, Finset.sum_range_add]
        have hs1 : (∑ i ∈ Finset.range n, y i) = (n : ℝ) * A := by
          have hc1 : (∑ i ∈ Finset.range n, y i) = ∑ i ∈ Finset.range n, x i := by
            refine Finset.sum_congr rfl fun i hi => ?_
            simp [y, Finset.mem_range.mp hi]
          rw [hc1]
          dsimp [A]
          field_simp [hn_ne]
        have hs2 : (∑ i ∈ Finset.range d, y (n + i)) = (d : ℝ) * A := by
          have hc2 : ∀ i ∈ Finset.range d, y (n + i) = A := by
            intro i _
            have h_not_lt : ¬(n + i < n) := not_lt_of_ge (Nat.le_add_right n i)
            simp [y, h_not_lt]
          rw [Finset.sum_congr rfl hc2, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
        rw [hs1, hs2]
      rw [hs_split]
      have hK_cast : (K : ℝ) = (n : ℝ) + (d : ℝ) := by
        rw [hK_eq]
        push_cast
        rfl
      rw [hK_cast]
      have hnd_ne : (n : ℝ) + (d : ℝ) ≠ 0 := hK_cast ▸ hK_ne
      field_simp [hnd_ne]
    rw [h_prod_y, h_sum_y] at h_dy
    have hA_K : A ^ K = A ^ n * A ^ d := by
      rw [hK_eq, pow_add]
    rw [hA_K] at h_dy
    rcases eq_or_lt_of_le hA_nn with hA0 | hA_pos
    · rcases n with _ | m
      · exact absurd hn (not_le_of_gt Nat.zero_lt_one)
      · have h_sum_zero : ∑ i ∈ Finset.range (m + 1), x i = 0 := by
          dsimp [A] at hA0
          have hm0 := (div_eq_zero_iff.mp hA0.symm)
          rcases hm0 with hs0 | hn0
          · exact hs0
          · exact absurd hn0 hn_ne
        have hx0_le : x 0 ≤ ∑ i ∈ Finset.range (m + 1), x i :=
          Finset.single_le_sum (fun i _ => hx i) (Finset.mem_range.mpr (Nat.zero_lt_succ m))
        have hx0_zero : x 0 = 0 := le_antisymm (h_sum_zero ▸ hx0_le) (hx 0)
        have hp_zero : ∏ i ∈ Finset.range (m + 1), x i = 0 :=
          Finset.prod_eq_zero (Finset.mem_range.mpr (Nat.zero_lt_succ m)) hx0_zero
        rw [hp_zero]
        exact pow_nonneg hA_nn (m + 1)
    · have hAd_pos : 0 < A ^ d := pow_pos hA_pos d
      exact le_of_mul_le_mul_right h_dy hAd_pos
  have h1 := h_general_amgm a ha
  have h_pow_step := h_general_amgm (fun i => (a i) ^ n) (fun i => pow_nonneg (ha i) n)
  rw [Finset.prod_pow] at h_pow_step
  have hU_nn : 0 ≤ ∏ i ∈ Finset.range n, a i := Finset.prod_nonneg fun i _ => ha i
  have hn_pos_r : 0 < (n : ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le Nat.zero_lt_one hn)
  have hV_nn : 0 ≤ (∑ i ∈ Finset.range n, (a i) ^ n) / (n : ℝ) :=
    div_nonneg (Finset.sum_nonneg fun i _ => pow_nonneg (ha i) n) (le_of_lt hn_pos_r)
  have hn_ne_zero : n ≠ 0 := ne_of_gt (lt_of_lt_of_le Nat.zero_lt_one hn)
  have h2 : ∏ i ∈ Finset.range n, a i ≤ (∑ i ∈ Finset.range n, (a i) ^ n) / (n : ℝ) := by
    by_contra h_not_le
    have h_gt : (∑ i ∈ Finset.range n, (a i) ^ n) / (n : ℝ) < ∏ i ∈ Finset.range n, a i :=
      lt_of_not_ge h_not_le
    have h_pow_lt := pow_lt_pow_left₀ h_gt hV_nn hn_ne_zero
    linarith
  exact ⟨h1, h2⟩

/-- 2. CONCRETE 4D `SU(3)` MULTI-POINT `n`-OBSERVABLE `OS0'` FACTORIAL GROWTH (`0` AXIOMS): -/
theorem ym288_concrete_su3_multipoint_product_os0_prime_factorial_closure
    (L n : ℕ) [NeZero L] (hn : 1 ≤ n) (β α M : ℝ)
    (hβ : 0 ≤ β) (hα : 0 < α)
    (X : ℕ → GaugeField4D L (SUNGroup 3) → ℝ)
    (hX_cont : ∀ i, Continuous (X i))
    (hX_bdd : ∀ (i : ℕ) (ω : GaugeField4D L (SUNGroup 3)), |X i ω| ≤ M) :
    concreteSUNWilsonExpect4D 3 L β (fun ω => ∏ i ∈ Finset.range n, |X i ω|) ≤
      Real.exp (α * M) * ((Nat.factorial n : ℝ) / α ^ n) := by
  let B : ℝ := Real.exp (α * M) * ((Nat.factorial n : ℝ) / α ^ n)
  have hn_pos : 0 < (n : ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le Nat.zero_lt_one hn)
  have hn_ne : (n : ℝ) ≠ 0 := ne_of_gt hn_pos
  have h_prod_cont : Continuous (fun ω => ∏ i ∈ Finset.range n, |X i ω|) :=
    continuous_finsetProd _ fun i _ => (hX_cont i).abs
  have h_sum_cont : Continuous (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) :=
    (continuous_finsetSum _ fun i _ => (hX_cont i).abs.pow n).div_const (n : ℝ)
  have h_pt_amgm : ∀ ω : GaugeField4D L (SUNGroup 3),
      (∏ i ∈ Finset.range n, |X i ω|) ≤
        (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) := fun ω =>
    (ym288_cauchy_forward_backward_multipoint_power_mean_bound n hn
      (fun i => |X i ω|) (fun i => abs_nonneg (X i ω))).2
  have h_mono_diff : 0 ≤ concreteSUNWilsonExpect4D 3 L β
      (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) -
        ∏ i ∈ Finset.range n, |X i ω|) :=
    (ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
      L β 1 hβ zero_le_one _ (h_sum_cont.sub h_prod_cont)).2.1
      (fun ω => sub_nonneg.mpr (h_pt_amgm ω))
  have hw_cont := (concreteSUNBoltzmannWeight4D_cont_and_integrable 3 L β).1
  have h_prod_int : Integrable
      (fun ω => (∏ i ∈ Finset.range n, |X i ω|) *
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (h_prod_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_sum_int : Integrable
      (fun ω => ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) *
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (h_sum_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_sub_lin :
      concreteSUNWilsonExpect4D 3 L β
        (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) -
          ∏ i ∈ Finset.range n, |X i ω|) =
        concreteSUNWilsonExpect4D 3 L β
          (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) -
        concreteSUNWilsonExpect4D 3 L β (fun ω => ∏ i ∈ Finset.range n, |X i ω|) := by
    let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
    let μ := wilsonHaar4D L (SUNGroup 3)
    let Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
    change Z⁻¹ * (∫ ω, ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) -
        ∏ i ∈ Finset.range n, |X i ω|) * w ω ∂μ) =
      Z⁻¹ * (∫ ω, ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω ∂μ) -
      Z⁻¹ * (∫ ω, (∏ i ∈ Finset.range n, |X i ω|) * w ω ∂μ)
    have h_pt : (fun ω => ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ) -
        ∏ i ∈ Finset.range n, |X i ω|) * w ω) =
        fun ω => ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω -
          (∏ i ∈ Finset.range n, |X i ω|) * w ω := by
      funext ω
      ring
    rw [h_pt, MeasureTheory.integral_sub h_sum_int h_prod_int]
    ring
  have h_le_avg :
      concreteSUNWilsonExpect4D 3 L β (fun ω => ∏ i ∈ Finset.range n, |X i ω|) ≤
        concreteSUNWilsonExpect4D 3 L β
          (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) := by
    linarith
  have h_term_int : ∀ i ∈ Finset.range n, Integrable
      (fun ω => |X i ω| ^ n * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) := fun i _ =>
    (((hX_cont i).abs.pow n).mul hw_cont).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_avg_split :
      concreteSUNWilsonExpect4D 3 L β
        (fun ω => (∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) =
        (∑ i ∈ Finset.range n,
          concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n)) / (n : ℝ) := by
    let w := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
    let μ := wilsonHaar4D L (SUNGroup 3)
    let Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
    change Z⁻¹ * (∫ ω, ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω ∂μ) =
      (∑ i ∈ Finset.range n, Z⁻¹ * (∫ ω, |X i ω| ^ n * w ω ∂μ)) / (n : ℝ)
    have h_pt2 : (fun ω => ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω) =
        fun ω => (n : ℝ)⁻¹ * ∑ i ∈ Finset.range n, (|X i ω| ^ n * w ω) := by
      funext ω
      calc ((∑ i ∈ Finset.range n, |X i ω| ^ n) / (n : ℝ)) * w ω
        _ = (n : ℝ)⁻¹ * ((∑ i ∈ Finset.range n, |X i ω| ^ n) * w ω) := by ring
        _ = (n : ℝ)⁻¹ * ∑ i ∈ Finset.range n, (|X i ω| ^ n * w ω) := by rw [Finset.sum_mul]
    rw [h_pt2, MeasureTheory.integral_const_mul, integral_finsetSum _ h_term_int,
      ← Finset.mul_sum]
    ring
  have h_each_B : ∀ i ∈ Finset.range n,
      concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n) ≤ B := fun i _ =>
    (ym287_single_cell_exponential_moment_implies_factorial_os0_prime
      L β α M 0 n hβ hα (le_refl 0) (X i) (hX_cont i) (hX_bdd i)).2.2
  have h_sum_le_B :
      (∑ i ∈ Finset.range n,
        concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n)) / (n : ℝ) ≤ B := by
    rw [div_le_iff₀ hn_pos]
    calc ∑ i ∈ Finset.range n, concreteSUNWilsonExpect4D 3 L β (fun ω => |X i ω| ^ n)
      _ ≤ ∑ _i ∈ Finset.range n, B := Finset.sum_le_sum h_each_B
      _ = (n : ℝ) * B := by simp
      _ = B * (n : ℝ) := by ring
  rw [h_avg_split] at h_le_avg
  exact le_trans h_le_avg h_sum_le_B

#print axioms ym288_cauchy_forward_backward_multipoint_power_mean_bound
#print axioms ym288_concrete_su3_multipoint_product_os0_prime_factorial_closure

end YangMillsBlueprint.Certificates
