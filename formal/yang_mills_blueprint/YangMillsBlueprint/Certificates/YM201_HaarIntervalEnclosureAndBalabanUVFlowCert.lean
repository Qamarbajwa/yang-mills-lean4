/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import YangMillsBlueprint.Certificates.YM200_DobrushinShlosmanShellAndMarkovBoundaryCert

/-!
# YM201: Rigorous Haar Cell-Partition Boltzmann Interval Enclosure and Two-Channel Balaban
Small-Field (`1/β_k`) + Peierls Large-Field (`exp(-σ_lg β_k)`) UV RG Remainder Extinction

Methodology Note: ai is being used as a tool.
Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedVariables false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory Measure Filter Topology Set

/-- 1. RIGOROUS HAAR CELL-PARTITION BOLTZMANN EXPECTATION INTERVAL ENCLOSURE (`0` AXIOMS):
       Given any finite measurable partition `{C_i}_{i ∈ I}` (`∑_i 1_{C_i}(ω) = 1`) of a group or
       product manifold `(Ω, μ)` with cellwise bounds `F_lo i <= F ω <= F_hi i` (`-M_F <= F_lo i`)
       and `0 <= S_lo i <= S ω <= S_hi i` (`β >= 0`), the continuous Boltzmann expectation `E_true`
       is rigorously bracketed with ZERO Monte Carlo sampling error between explicit finite sums:
         `E_lower <= E_true <= E_upper`! -/
theorem ym201_haar_partition_boltzmann_interval_enclosure
    {Ω ι : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsFiniteMeasure μ]
    (I : Finset ι) (C : ι → Set Ω)
    (hC_meas : ∀ i ∈ I, MeasurableSet (C i))
    (h_part : ∀ ω : Ω, (∑ i ∈ I, (C i).indicator (fun _ : Ω => (1 : ℝ)) ω) = 1)
    (F S : Ω → ℝ) (F_lo F_hi S_lo S_hi : ι → ℝ) (M_F β : ℝ)
    (hMF : 0 ≤ M_F) (hβ : 0 ≤ β)
    (hFw_int : Integrable (fun ω => F ω * Real.exp (-(β * S ω))) μ)
    (hw_int : Integrable (fun ω => Real.exp (-(β * S ω))) μ)
    (hFlo_ge : ∀ i ∈ I, -M_F ≤ F_lo i)
    (h_cell_F : ∀ i ∈ I, ∀ ω ∈ C i, F_lo i ≤ F ω ∧ F ω ≤ F_hi i)
    (h_cell_S : ∀ i ∈ I, ∀ ω ∈ C i, S_lo i ≤ S ω ∧ S ω ≤ S_hi i)
    (hZ_lo_pos : 0 < ∑ i ∈ I, μ.real (C i) * Real.exp (-(β * S_hi i))) :
    let Z_lo := ∑ i ∈ I, μ.real (C i) * Real.exp (-(β * S_hi i))
    let Z_hi := ∑ i ∈ I, μ.real (C i) * Real.exp (-(β * S_lo i))
    let N_shift_lo := ∑ i ∈ I, μ.real (C i) * ((F_lo i + M_F) * Real.exp (-(β * S_hi i)))
    let N_shift_hi := ∑ i ∈ I, μ.real (C i) * ((F_hi i + M_F) * Real.exp (-(β * S_lo i)))
    let Z_true := ∫ ω, Real.exp (-(β * S ω)) ∂μ
    let E_true := (∫ ω, F ω * Real.exp (-(β * S ω)) ∂μ) / Z_true
    let E_lower := N_shift_lo / Z_hi - M_F
    let E_upper := N_shift_hi / Z_lo - M_F
    Z_lo ≤ Z_true ∧ Z_true ≤ Z_hi ∧ E_lower ≤ E_true ∧ E_true ≤ E_upper := by
  intro Z_lo Z_hi N_shift_lo N_shift_hi Z_true E_true E_lower E_upper
  -- Finite-partition integral decomposition helper
  have h_decomp : ∀ (g : Ω → ℝ), Integrable g μ →
      (∫ ω, g ω ∂μ) = ∑ i ∈ I, ∫ ω in C i, g ω ∂μ := by
    intro g hg
    have hpt : ∀ ω : Ω, g ω = ∑ i ∈ I, (C i).indicator g ω := by
      intro ω
      calc g ω = g ω * 1 := (mul_one _).symm
        _ = g ω * (∑ i ∈ I, (C i).indicator (fun _ : Ω => (1 : ℝ)) ω) := by rw [h_part ω]
        _ = ∑ i ∈ I, g ω * (C i).indicator (fun _ : Ω => (1 : ℝ)) ω := Finset.mul_sum _ _ _
        _ = ∑ i ∈ I, (C i).indicator g ω :=
          Finset.sum_congr rfl (fun i _ => by by_cases h : ω ∈ C i <;> simp [h])
    conv_lhs => rw [show g = (fun ω => ∑ i ∈ I, (C i).indicator g ω) from funext hpt]
    rw [integral_finsetSum I (fun i hi => hg.indicator (hC_meas i hi))]
    exact Finset.sum_congr rfl (fun i hi => integral_indicator (hC_meas i hi))
  -- 1. Partition denominator enclosure `Z_lo <= Z_true <= Z_hi`
  have hZ_split := h_decomp (fun ω => Real.exp (-(β * S ω))) hw_int
  have hZ_lo_le : Z_lo ≤ Z_true := by
    dsimp [Z_lo, Z_true]
    rw [hZ_split]
    refine Finset.sum_le_sum (fun i hi => ?_)
    have hm := setIntegral_mono_on (integrable_const (Real.exp (-(β * S_hi i)))).integrableOn
      hw_int.integrableOn (hC_meas i hi) (fun ω hω => by
        apply Real.exp_le_exp.mpr
        have hs := mul_le_mul_of_nonneg_left (h_cell_S i hi ω hω).2 hβ
        linarith)
    rwa [setIntegral_const, smul_eq_mul] at hm
  have hZ_le_hi : Z_true ≤ Z_hi := by
    dsimp [Z_true, Z_hi]
    rw [hZ_split]
    refine Finset.sum_le_sum (fun i hi => ?_)
    have hm := setIntegral_mono_on hw_int.integrableOn
      (integrable_const (Real.exp (-(β * S_lo i)))).integrableOn (hC_meas i hi) (fun ω hω => by
        apply Real.exp_le_exp.mpr
        have hs := mul_le_mul_of_nonneg_left (h_cell_S i hi ω hω).1 hβ
        linarith)
    rwa [setIntegral_const, smul_eq_mul] at hm
  have hZt_pos : 0 < Z_true := lt_of_lt_of_le hZ_lo_pos hZ_lo_le
  have hZhi_pos : 0 < Z_hi := lt_of_lt_of_le hZt_pos hZ_le_hi
  -- 2. Shifted non-negative numerator enclosure `N_shift_lo <= N_shift_true <= N_shift_hi`
  let g_sh : Ω → ℝ := fun ω => (F ω + M_F) * Real.exp (-(β * S ω))
  have hg_int : Integrable g_sh μ :=
    (hFw_int.add (hw_int.const_mul M_F)).congr
      (Filter.Eventually.of_forall (fun ω => by
        change F ω * Real.exp (-(β * S ω)) + M_F * Real.exp (-(β * S ω)) =
          (F ω + M_F) * Real.exp (-(β * S ω))
        ring))
  let N_true := ∫ ω, g_sh ω ∂μ
  have hN_split := h_decomp g_sh hg_int
  have hN_lo_nn : 0 ≤ N_shift_lo := by
    dsimp [N_shift_lo]
    refine Finset.sum_nonneg (fun i hi => ?_)
    have hμ_nn : 0 ≤ μ.real (C i) := ENNReal.toReal_nonneg
    have hf_nn : 0 ≤ F_lo i + M_F := by linarith [hFlo_ge i hi]
    exact mul_nonneg hμ_nn (mul_nonneg hf_nn (le_of_lt (Real.exp_pos _)))
  have hN_lo_le : N_shift_lo ≤ N_true := by
    dsimp [N_shift_lo, N_true]
    rw [hN_split]
    refine Finset.sum_le_sum (fun i hi => ?_)
    have hm := setIntegral_mono_on
      (integrable_const ((F_lo i + M_F) * Real.exp (-(β * S_hi i)))).integrableOn
      hg_int.integrableOn (hC_meas i hi) (fun ω hω => by
        dsimp [g_sh]
        have hf1 : F_lo i + M_F ≤ F ω + M_F := by linarith [(h_cell_F i hi ω hω).1]
        have hf_nn : 0 ≤ F ω + M_F := by linarith [hFlo_ge i hi, (h_cell_F i hi ω hω).1]
        have he1 : Real.exp (-(β * S_hi i)) ≤ Real.exp (-(β * S ω)) := by
          apply Real.exp_le_exp.mpr
          have hs := mul_le_mul_of_nonneg_left (h_cell_S i hi ω hω).2 hβ
          linarith
        exact mul_le_mul hf1 he1 (le_of_lt (Real.exp_pos _)) hf_nn)
    rwa [setIntegral_const, smul_eq_mul] at hm
  have hN_le_hi : N_true ≤ N_shift_hi := by
    dsimp [N_true, N_shift_hi]
    rw [hN_split]
    refine Finset.sum_le_sum (fun i hi => ?_)
    have hm := setIntegral_mono_on hg_int.integrableOn
      (integrable_const ((F_hi i + M_F) * Real.exp (-(β * S_lo i)))).integrableOn
      (hC_meas i hi) (fun ω hω => by
        dsimp [g_sh]
        have hf2 : F ω + M_F ≤ F_hi i + M_F := by linarith [(h_cell_F i hi ω hω).2]
        have hhi_nn : 0 ≤ F_hi i + M_F := by
          linarith [hFlo_ge i hi, (h_cell_F i hi ω hω).1, (h_cell_F i hi ω hω).2]
        have he2 : Real.exp (-(β * S ω)) ≤ Real.exp (-(β * S_lo i)) := by
          apply Real.exp_le_exp.mpr
          have hs := mul_le_mul_of_nonneg_left (h_cell_S i hi ω hω).1 hβ
          linarith
        exact mul_le_mul hf2 he2 (le_of_lt (Real.exp_pos _)) hhi_nn)
    rwa [setIntegral_const, smul_eq_mul] at hm
  have hNt_nn : 0 ≤ N_true := le_trans hN_lo_nn hN_lo_le
  -- 3. Exact shift identity `N_true / Z_true - M_F = E_true`
  have hE_eq : N_true / Z_true - M_F = E_true := by
    have hN_eq : N_true = (∫ ω, F ω * Real.exp (-(β * S ω)) ∂μ) + M_F * Z_true := by
      dsimp [N_true, Z_true, g_sh]
      rw [← integral_const_mul, ← integral_add hFw_int (hw_int.const_mul M_F)]
      exact integral_congr_ae (Filter.Eventually.of_forall (fun ω => by ring))
    dsimp [E_true]
    rw [hN_eq, add_div, mul_div_cancel_right₀ M_F (ne_of_gt hZt_pos), add_sub_cancel_right]
  have h_div_lo : N_shift_lo / Z_hi ≤ N_true / Z_true :=
    le_trans (div_le_div_of_nonneg_left hN_lo_nn hZt_pos hZ_le_hi)
      (div_le_div_of_nonneg_right hN_lo_le (le_of_lt hZt_pos))
  have h_div_hi : N_true / Z_true ≤ N_shift_hi / Z_lo :=
    le_trans (div_le_div_of_nonneg_right hN_le_hi (le_of_lt hZt_pos))
      (div_le_div_of_nonneg_left (le_trans hNt_nn hN_le_hi) hZ_lo_pos hZ_lo_le)
  exact ⟨hZ_lo_le, hZ_le_hi, by dsimp [E_lower]; linarith [hE_eq], by dsimp [E_upper]; linarith [hE_eq]⟩

/-- 2. TWO-CHANNEL BALABAN SMALL-FIELD (`C_pert / β_k`) + PEIERLS LARGE-FIELD (`C_lg exp(-σ_lg β_k)`)
       4D DIMENSION-6 UV ASYMPTOTIC-FREEDOM EXTINCTION (`0` AXIOMS): -/
theorem ym201_balaban_two_channel_uv_rg_extinction
    (β_UV_star c_step σ_lg C_pert C_lg : ℝ)
    (hβ_pos : 0 < β_UV_star) (hc_pos : 0 < c_step) (hσ_pos : 0 < σ_lg)
    (hCp : 0 ≤ C_pert) (hCl : 0 ≤ C_lg)
    (r : ℕ → ℝ) (hr_nn : ∀ k : ℕ, 0 ≤ r k)
    (h_step : ∀ k : ℕ,
      let β_k := β_UV_star + c_step * (k : ℝ)
      r (k + 1) ≤ (1 / 4 : ℝ) * r k + C_pert / β_k + C_lg * Real.exp (-(σ_lg * β_k))) :
    let b_min := min β_UV_star c_step
    let C_tot := C_pert / b_min +
      C_lg * Real.exp (-(σ_lg * β_UV_star)) * (1 + 1 / (σ_lg * c_step))
    let M_UV := max (r 0) (4 * C_tot)
    0 < b_min ∧ 0 ≤ C_tot ∧
    (∀ k : ℕ, r k ≤ M_UV / ((k : ℝ) + 1)) ∧
    Tendsto r atTop (nhds 0) := by
  intro b_min C_tot M_UV
  have hb_pos : 0 < b_min := lt_min hβ_pos hc_pos
  let α := σ_lg * c_step
  have hα_pos : 0 < α := mul_pos hσ_pos hc_pos
  have hCtot_nn : 0 ≤ C_tot := by
    dsimp [C_tot]
    have h1 : 0 ≤ C_pert / b_min := div_nonneg hCp (le_of_lt hb_pos)
    have h2 : 0 ≤ C_lg * Real.exp (-(σ_lg * β_UV_star)) * (1 + 1 / α) := by positivity
    linarith
  have h_harm_step : ∀ k : ℕ, r (k + 1) ≤ (1 / 4 : ℝ) * r k + C_tot / ((k : ℝ) + 1) := by
    intro k
    let β_k := β_UV_star + c_step * (k : ℝ)
    have hk_nn : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
    have hk1_pos : (0 : ℝ) < (k : ℝ) + 1 := by positivity
    -- Channel 1: `C_pert / β_k <= (C_pert / b_min) / (k + 1)`
    have hb_le : b_min * ((k : ℝ) + 1) ≤ β_k := by
      have hm1 : b_min ≤ β_UV_star := min_le_left _ _
      have hm2 : b_min ≤ c_step := min_le_right _ _
      have hmul : b_min * (k : ℝ) ≤ c_step * (k : ℝ) := mul_le_mul_of_nonneg_right hm2 hk_nn
      dsimp [β_k]
      linarith
    have hch1 : C_pert / β_k ≤ (C_pert / b_min) / ((k : ℝ) + 1) := by
      rw [div_div]
      exact div_le_div_of_nonneg_left hCp (mul_pos hb_pos hk1_pos) hb_le
    -- Channel 2: `C_lg * exp(-σ_lg * β_k) <= (C_lg * exp(-σ_lg * β_UV_star) * (1 + 1/α)) / (k + 1)`
    have hexp_split : Real.exp (-(σ_lg * β_k)) =
        Real.exp (-(σ_lg * β_UV_star)) * Real.exp (-(α * (k : ℝ))) := by
      dsimp [β_k, α]
      rw [← Real.exp_add]
      congr 1; ring
    have hexp_inv : Real.exp (-(α * (k : ℝ))) ≤ (1 + 1 / α) / ((k : ℝ) + 1) := by
      have h_lin : 1 + α * (k : ℝ) ≤ Real.exp (α * (k : ℝ)) := by
        linarith [Real.add_one_le_exp (α * (k : ℝ))]
      have h_one : 1 ≤ Real.exp (α * (k : ℝ)) := Real.one_le_exp (mul_nonneg (le_of_lt hα_pos) hk_nn)
      have h_alpha : α ≤ α * Real.exp (α * (k : ℝ)) := by nlinarith
      have h_comb : α * ((k : ℝ) + 1) ≤ (1 + α) * Real.exp (α * (k : ℝ)) := by linarith
      have hm := mul_le_mul_of_nonneg_right h_comb (le_of_lt (Real.exp_pos (-(α * (k : ℝ)))))
      have h_cancel : (1 + α) * Real.exp (α * (k : ℝ)) * Real.exp (-(α * (k : ℝ))) = 1 + α := by
        rw [mul_assoc, ← Real.exp_add]
        simp
      rw [h_cancel] at hm
      have h_div : Real.exp (-(α * (k : ℝ))) ≤ (1 + α) / (α * ((k : ℝ) + 1)) := by
        rw [le_div_iff₀ (mul_pos hα_pos hk1_pos)]
        linarith
      have h_alg : (1 + α) / (α * ((k : ℝ) + 1)) = (1 + 1 / α) / ((k : ℝ) + 1) := by
        field_simp [ne_of_gt hα_pos, ne_of_gt hk1_pos]
        ring
      rwa [h_alg] at h_div
    have hch2 : C_lg * Real.exp (-(σ_lg * β_k)) ≤
        (C_lg * Real.exp (-(σ_lg * β_UV_star)) * (1 + 1 / α)) / ((k : ℝ) + 1) := by
      rw [hexp_split, ← mul_assoc]
      have hm := mul_le_mul_of_nonneg_left hexp_inv
        (mul_nonneg hCl (le_of_lt (Real.exp_pos (-(σ_lg * β_UV_star)))))
      linarith [show (C_lg * Real.exp (-(σ_lg * β_UV_star))) * ((1 + 1 / α) / ((k : ℝ) + 1)) =
        (C_lg * Real.exp (-(σ_lg * β_UV_star)) * (1 + 1 / α)) / ((k : ℝ) + 1) by ring]
    have h_raw := h_step k
    have h_sum_div : (C_pert / b_min) / ((k : ℝ) + 1) +
        (C_lg * Real.exp (-(σ_lg * β_UV_star)) * (1 + 1 / α)) / ((k : ℝ) + 1) =
        C_tot / ((k : ℝ) + 1) := by
      dsimp [C_tot, α]
      ring
    linarith
  have h_rate := ym198_dim6_quarter_contraction_harmonic_af_rate C_tot hCtot_nn r hr_nn h_harm_step
  exact ⟨hb_pos, hCtot_nn, h_rate.1, h_rate.2⟩

end YangMillsBlueprint.Certificates
