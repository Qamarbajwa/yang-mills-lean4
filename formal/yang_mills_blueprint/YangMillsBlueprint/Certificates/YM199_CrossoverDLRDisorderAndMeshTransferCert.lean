/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import YangMillsBlueprint.Certificates.YM198_UrsellTelescopingAndDim6ContractiveRGCert

/-!
# YM199: Unconditional Single-Plaquette DLR Disorder Floor, Sub-Unit `SU(3)` Schur Contraction
Across `[0, β_UV*]`, and Rational-Mesh Lipschitz + Boundary-Tail Ursell Bridge

Methodology Note: ai is being used as a tool.
Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedVariables false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory Measure Set

/-- 1. UNCONDITIONAL SINGLE-PLAQUETTE DLR DISORDER FLOOR & SUB-UNIT `SU(3)` SCHUR CONTRACTION (`0` AXIOMS):
       On any normalized single-link or local fiber probability measure `μ`, whenever a disorder cap
       `W_cap` of measure `>= p₀ > 0` has plaquette defect `1 - χ_P >= δ₀ > 0`, the local touching
       action satisfies `0 <= S_touch <= 160` (`L`-independent), and `-1/2 <= χ_P <= 1` (`SU(3)` `Z_3`
       equilateral triangle), the Boltzmann expectation `E_plaq` across ALL `β ∈ [0, β_UV_star]` obeys:
         `δ₀ * p₀ * exp(-160 * β_UV_star) <= 1 - E_plaq` AND `|E_plaq| <= max (1/2) (1 - Δ_floor) < 1`! -/
theorem ym199_single_plaquette_dlr_disorder_and_su3_subunit_schur
    {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (χ_P S_touch : Ω → ℝ) (W_cap : Set Ω)
    (δ₀ p₀ β β_UV_star : ℝ)
    (hδ₀ : 0 < δ₀) (hp₀ : 0 < p₀) (hβ0 : 0 ≤ β) (hβ_le : β ≤ β_UV_star)
    (hW_meas : MeasurableSet W_cap) (hp_cap : p₀ ≤ μ.real W_cap)
    (hχ_int : Integrable (fun ω => (1 - χ_P ω) * Real.exp (-(β * S_touch ω))) μ)
    (hw_int : Integrable (fun ω => Real.exp (-(β * S_touch ω))) μ)
    (hχ_lo : ∀ ω : Ω, -(1 / 2 : ℝ) ≤ χ_P ω)
    (hχ_hi : ∀ ω : Ω, χ_P ω ≤ 1)
    (hS_bds : ∀ ω : Ω, 0 ≤ S_touch ω ∧ S_touch ω ≤ 160)
    (h_cap : ∀ ω ∈ W_cap, δ₀ ≤ 1 - χ_P ω) :
    let Z_loc := ∫ ω, Real.exp (-(β * S_touch ω)) ∂μ
    let E_plaq := (∫ ω, χ_P ω * Real.exp (-(β * S_touch ω)) ∂μ) / Z_loc
    let Δ_floor := δ₀ * p₀ * Real.exp (-(160 * β_UV_star))
    let r_max := max (1 / 2 : ℝ) (1 - Δ_floor)
    0 < Z_loc ∧ 0 < Δ_floor ∧ r_max < 1 ∧
    Δ_floor ≤ 1 - E_plaq ∧ |E_plaq| ≤ r_max := by
  intro Z_loc E_plaq Δ_floor r_max
  have hZ_lb : Real.exp (-(160 * β)) ≤ Z_loc := by
    have hpt : ∀ ω : Ω, Real.exp (-(160 * β)) ≤ Real.exp (-(β * S_touch ω)) := by
      intro ω
      apply Real.exp_le_exp.mpr
      have hm := mul_le_mul_of_nonneg_left (hS_bds ω).2 hβ0
      linarith
    have hm := integral_mono (integrable_const (Real.exp (-(160 * β)))) hw_int hpt
    simpa [Z_loc, integral_const, Measure.real, measure_univ] using hm
  have hZ_pos : 0 < Z_loc := lt_of_lt_of_le (Real.exp_pos _) hZ_lb
  have hZ_le1 : Z_loc ≤ 1 := by
    have hpt1 : ∀ ω : Ω, Real.exp (-(β * S_touch ω)) ≤ 1 := by
      intro ω
      exact Real.exp_le_one_iff.mpr (by nlinarith [(hS_bds ω).1])
    have hm := integral_mono hw_int (integrable_const (1 : ℝ)) hpt1
    simpa [Z_loc, integral_const, Measure.real, measure_univ] using hm
  have hΔ_pos : 0 < Δ_floor := by
    dsimp [Δ_floor]
    exact mul_pos (mul_pos hδ₀ hp₀) (Real.exp_pos _)
  have hrmax_lt1 : r_max < 1 := by
    dsimp [r_max]
    exact max_lt (by norm_num) (by linarith)
  -- Disorder integral lower bound on `W_cap`
  have h_pt_cap : ∀ ω ∈ W_cap,
      δ₀ * Real.exp (-(160 * β)) ≤ (1 - χ_P ω) * Real.exp (-(β * S_touch ω)) := by
    intro ω hω
    have hexp_ge : Real.exp (-(160 * β)) ≤ Real.exp (-(β * S_touch ω)) := by
      apply Real.exp_le_exp.mpr
      have hm := mul_le_mul_of_nonneg_left (hS_bds ω).2 hβ0
      linarith
    exact mul_le_mul (h_cap ω hω) hexp_ge (le_of_lt (Real.exp_pos _)) (sub_nonneg.mpr (hχ_hi ω))
  have h_set_lb := setIntegral_mono_on (integrableOn_const (hs := measure_ne_top μ W_cap))
    hχ_int.integrableOn hW_meas h_pt_cap
  rw [setIntegral_const, smul_eq_mul] at h_set_lb
  have h_full_lb := setIntegral_le_integral (s := W_cap) hχ_int
    (Filter.Eventually.of_forall (fun ω =>
      mul_nonneg (sub_nonneg.mpr (hχ_hi ω)) (le_of_lt (Real.exp_pos _))))
  have h_num_def_lb : Δ_floor ≤ ∫ ω, (1 - χ_P ω) * Real.exp (-(β * S_touch ω)) ∂μ := by
    have hexp_uv : Real.exp (-(160 * β_UV_star)) ≤ Real.exp (-(160 * β)) :=
      Real.exp_le_exp.mpr (by linarith)
    have h1 : Δ_floor ≤ δ₀ * p₀ * Real.exp (-(160 * β)) := by
      dsimp [Δ_floor]
      exact mul_le_mul_of_nonneg_left hexp_uv (le_of_lt (mul_pos hδ₀ hp₀))
    have h2 : δ₀ * p₀ * Real.exp (-(160 * β)) ≤ μ.real W_cap * (δ₀ * Real.exp (-(160 * β))) := by
      have hm := mul_le_mul_of_nonneg_right hp_cap (le_of_lt (mul_pos hδ₀ (Real.exp_pos (-(160 * β)))))
      linarith [show p₀ * (δ₀ * Real.exp (-(160 * β))) = δ₀ * p₀ * Real.exp (-(160 * β)) by ring]
    linarith
  have hχw_int : Integrable (fun ω => χ_P ω * Real.exp (-(β * S_touch ω))) μ :=
    (hw_int.sub hχ_int).congr (Filter.Eventually.of_forall (fun ω => by simp only [Pi.sub_apply]; ring))
  have h_one_sub : 1 - E_plaq = (∫ ω, (1 - χ_P ω) * Real.exp (-(β * S_touch ω)) ∂μ) / Z_loc := by
    dsimp [E_plaq]
    have h_sub_eq : (∫ ω, (1 - χ_P ω) * Real.exp (-(β * S_touch ω)) ∂μ) =
        Z_loc - ∫ ω, χ_P ω * Real.exp (-(β * S_touch ω)) ∂μ := by
      dsimp [Z_loc]
      rw [← integral_sub hw_int hχw_int]
      exact integral_congr_ae (Filter.Eventually.of_forall (fun ω => by ring))
    rw [h_sub_eq]
    field_simp [ne_of_gt hZ_pos]
  have hΔ_le_def : Δ_floor ≤ 1 - E_plaq := by
    rw [h_one_sub, le_div_iff₀ hZ_pos]
    have hm := mul_le_mul_of_nonneg_left hZ_le1 (le_of_lt hΔ_pos)
    linarith
  -- Lower bound `-1/2 <= E_plaq` from `SU(3)` `Z_3` triangle
  have h_E_lo : -(1 / 2 : ℝ) ≤ E_plaq := by
    dsimp [E_plaq]
    rw [le_div_iff₀ hZ_pos]
    have hm := integral_mono (hw_int.const_mul (-(1 / 2 : ℝ))) hχw_int
      (fun ω => mul_le_mul_of_nonneg_right (hχ_lo ω) (le_of_lt (Real.exp_pos _)))
    rw [integral_const_mul] at hm
    exact hm
  have h_abs : |E_plaq| ≤ r_max := by
    apply abs_le.mpr
    constructor
    · have hm1 : (1 / 2 : ℝ) ≤ r_max := le_max_left _ _
      linarith
    · have hm2 : 1 - Δ_floor ≤ r_max := le_max_right _ _
      linarith
  exact ⟨hZ_pos, hΔ_pos, hrmax_lt1, hΔ_le_def, h_abs⟩

/-- 2. RATIONAL-MESH LIPSCHITZ CONTINUITY + DISTANCE-`R` BOUNDARY-TAIL URSELL BRIDGE (`0` AXIOMS):
       Transfers finite-grid local Ursell bounds on `grid ⊂ [β_IR, β_UV_star]` plus bounded
       distance-`R` boundary-to-center correlation tail `τ_bdy <= η_margin / 2` to EVERY real
       `β ∈ [β_IR, β_UV_star]`, proving `r_F(β) + |E_glob(β)| <= 1 - η_margin < 1` and uniform
       positive string tension `-log(1 - η_margin) >= η_margin > 0`! -/
theorem ym199_rational_mesh_ursell_and_boundary_tail_area_law_bridge
    (r_F E_glob E_loc : ℝ → ℝ) (grid : Finset ℝ)
    (β_IR β_UV_star δ_mesh L_lip Δ_DLR η_margin τ_bdy : ℝ)
    (hΔ_pos : 0 < Δ_DLR) (hΔ_le_half : Δ_DLR ≤ 1 / 2)
    (hη_pos : 0 < η_margin) (hη_lt : 2 * η_margin < Δ_DLR)
    (hL_nn : 0 ≤ L_lip)
    (h_schur : ∀ β ∈ Set.Icc β_IR β_UV_star, 0 ≤ r_F β ∧ r_F β ≤ 1 - Δ_DLR)
    (h_cover : ∀ β ∈ Set.Icc β_IR β_UV_star, ∃ g ∈ grid, |β - g| ≤ δ_mesh)
    (h_lip : ∀ β g : ℝ, |β - g| ≤ δ_mesh → |E_loc β - E_loc g| ≤ L_lip * |β - g|)
    (h_grid : ∀ g ∈ grid, |E_loc g| ≤ Δ_DLR - 2 * η_margin)
    (h_mesh : L_lip * δ_mesh ≤ η_margin / 2)
    (h_bdy : ∀ β ∈ Set.Icc β_IR β_UV_star, |E_glob β - E_loc β| ≤ τ_bdy)
    (h_tail : τ_bdy ≤ η_margin / 2) :
    ∀ β ∈ Set.Icc β_IR β_UV_star,
      |E_loc β| ≤ Δ_DLR - (3 / 2 : ℝ) * η_margin ∧
      |E_glob β| ≤ Δ_DLR - η_margin ∧
      r_F β + |E_glob β| ≤ 1 - η_margin ∧
      η_margin ≤ -Real.log (1 - η_margin) := by
  intro β hβ
  obtain ⟨g, hg_mem, hdist⟩ := h_cover β hβ
  have h_lip_err : |E_loc β - E_loc g| ≤ η_margin / 2 :=
    le_trans (h_lip β g hdist) (le_trans (mul_le_mul_of_nonneg_left hdist hL_nn) h_mesh)
  have h_loc_bd : |E_loc β| ≤ Δ_DLR - (3 / 2 : ℝ) * η_margin := by
    have h_tri : |E_loc β| ≤ |E_loc g| + |E_loc β - E_loc g| := by
      conv_lhs => rw [show E_loc β = E_loc g + (E_loc β - E_loc g) by ring]
      exact abs_add_le _ _
    linarith [h_grid g hg_mem]
  have h_glob_bd : |E_glob β| ≤ Δ_DLR - η_margin := by
    have h_tri : |E_glob β| ≤ |E_loc β| + |E_glob β - E_loc β| := by
      conv_lhs => rw [show E_glob β = E_loc β + (E_glob β - E_loc β) by ring]
      exact abs_add_le _ _
    linarith [h_bdy β hβ, h_tail]
  have h_sum_bd : r_F β + |E_glob β| ≤ 1 - η_margin := by
    linarith [(h_schur β hβ).2, h_glob_bd]
  have h1mη_pos : 0 < 1 - η_margin := by linarith
  have h_exp : 1 - η_margin ≤ Real.exp (-η_margin) := by
    linarith [Real.add_one_le_exp (-η_margin)]
  have h_log : Real.log (1 - η_margin) ≤ -η_margin := by
    have hl := Real.log_le_log h1mη_pos h_exp
    rwa [Real.log_exp] at hl
  exact ⟨h_loc_bd, h_glob_bd, h_sum_bd, by linarith⟩

end YangMillsBlueprint.Certificates
