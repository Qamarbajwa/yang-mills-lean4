import RiemannBlueprint.PipelineStageL112UDCRung5BKoteckyPreissPolymerTreeAndSmallFieldCoercivity

/-!
Pipeline Stage L113 — Hop 106 (Rung 5C / Contract C116): Unconditional `L`-Independent Local DLR
`beta`-Lipschitz Continuity, Finite-Grid Compactness Reduction Across `[beta_IR, beta_UV*]`,
Dobrushin Correlation Contraction, and Explicit `Rung5COpenCrossoverCertificate` Isolation.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL113UDCRung5CIntermediateCrossoverIntervalCoverAndDobrushinBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL110UDCContinuousHaarYM188Hypothesis41UnificationAndRung5Isolator

section Rung5CCrossoverAndDobrushin

/-- 1. UNCONDITIONAL `L`-INDEPENDENT LOCAL DLR GIBBS `beta`-LIPSCHITZ CONTINUITY:
       On ANY probability space `(Ω_loc, μ_loc)` (such as the `4 * R^4`-link local Haar measure
       `μ_loc` of Stage `L111` conditioned on ANY exterior boundary `ω_ext`), if `0 <= S_touch(u) <= M_S`
       (`M_S = 32 * (R + 1)^4`, **completely independent of global torus size `L`!**) and `|F(u)| <= M_F`,
       then for ALL `β₁, β₂ : R`, the conditional DLR Gibbs expectation
       `E_loc(β) := (∫ F * exp(-β * S_touch) dμ_loc) / (∫ exp(-β * S_touch) dμ_loc)` satisfies:
         `|E_loc(β₁) - E_loc(β₂)| <= 2 * M_F * M_S * exp(M_S * |β₁ - β₂|) * |β₁ - β₂|`! -/
theorem localDLR_gibbs_expectation_lipschitz_bound
    {Ω_loc : Type*} [MeasurableSpace Ω_loc] (μ_loc : Measure Ω_loc) [IsProbabilityMeasure μ_loc]
    (S_touch F : Ω_loc → ℝ) (M_S M_F : ℝ)
    (hMS : 0 ≤ M_S) (hMF : 0 ≤ M_F)
    (hS_meas : AEMeasurable S_touch μ_loc) (hF_meas : AEStronglyMeasurable F μ_loc)
    (hS_bounds : ∀ u : Ω_loc, 0 ≤ S_touch u ∧ S_touch u ≤ M_S)
    (hF_bounds : ∀ u : Ω_loc, |F u| ≤ M_F)
    (β₁ β₂ : ℝ) :
    let E_loc := fun β : ℝ =>
      (∫ u, F u * Real.exp (-(β * S_touch u)) ∂μ_loc) /
        (∫ u, Real.exp (-(β * S_touch u)) ∂μ_loc)
    |E_loc β₁ - E_loc β₂| ≤ 2 * M_F * M_S * Real.exp (M_S * |β₁ - β₂|) * |β₁ - β₂| := by
  intro E_loc
  -- Helper for ordered `b_lo <= b_hi`
  have h_ord : ∀ b₁ b₂ : ℝ, b₁ ≤ b₂ →
      |E_loc b₁ - E_loc b₂| ≤ 2 * M_F * M_S * Real.exp (M_S * (b₂ - b₁)) * (b₂ - b₁) := by
    intro b₁ b₂ hle
    let Δ := b₂ - b₁
    have hΔ : 0 ≤ Δ := sub_nonneg.mpr hle
    let w₁ : Ω_loc → ℝ := fun u => Real.exp (-(b₁ * S_touch u))
    let w₂ : Ω_loc → ℝ := fun u => Real.exp (-(b₂ * S_touch u))
    -- Boundedness & integrability on probability space `μ_loc`
    have hw_int : ∀ b : ℝ, Integrable (fun u => Real.exp (-(b * S_touch u))) μ_loc := by
      intro b
      let B_up := Real.exp (|b| * M_S)
      refine Integrable.of_bound ((Real.continuous_exp.comp continuous_neg).measurable.comp_aemeasurable
        (hS_meas.const_mul b)).aestronglyMeasurable B_up (Filter.Eventually.of_forall (fun u => ?_))
      rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
      apply Real.exp_le_exp.mpr
      have h1 : -(b * S_touch u) ≤ |b * S_touch u| := neg_le_abs _
      rw [abs_mul, abs_of_nonneg (hS_bounds u).1] at h1
      have h2 := mul_le_mul_of_nonneg_left (hS_bounds u).2 (abs_nonneg b)
      linarith
    have hFw_int : ∀ b : ℝ, Integrable (fun u => F u * Real.exp (-(b * S_touch u))) μ_loc := by
      intro b
      refine Integrable.of_bound (hF_meas.mul ((hw_int b).aestronglyMeasurable))
        (M_F * Real.exp (|b| * M_S)) (Filter.Eventually.of_forall (fun u => ?_))
      rw [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
      apply mul_le_mul (hF_bounds u) _ (le_of_lt (Real.exp_pos _)) hMF
      apply Real.exp_le_exp.mpr
      have h1 : -(b * S_touch u) ≤ |b| * S_touch u := by
        have ha := neg_le_abs (b * S_touch u)
        rw [abs_mul, abs_of_nonneg (hS_bounds u).1] at ha
        exact ha
      have h2 := mul_le_mul_of_nonneg_left (hS_bounds u).2 (abs_nonneg b)
      linarith
    -- Partition lower bounds & positivity
    have hZ_pos : ∀ b : ℝ, 0 < ∫ u, Real.exp (-(b * S_touch u)) ∂μ_loc := by
      intro b
      let c_min := Real.exp (-(|b| * M_S))
      have hc_pos : 0 < c_min := Real.exp_pos _
      have hpt : ∀ u, c_min ≤ Real.exp (-(b * S_touch u)) := by
        intro u
        apply Real.exp_le_exp.mpr
        have h1 : b * S_touch u ≤ |b| * M_S := by
          have ha : b * S_touch u ≤ |b * S_touch u| := le_abs_self _
          rw [abs_mul, abs_of_nonneg (hS_bounds u).1] at ha
          have hb := mul_le_mul_of_nonneg_left (hS_bounds u).2 (abs_nonneg b)
          linarith
        linarith
      have hm := integral_mono (integrable_const c_min) (hw_int b) hpt
      simp [integral_const, Measure.real, measure_univ] at hm
      exact lt_of_lt_of_le hc_pos hm
    let Z₁ := ∫ u, w₁ u ∂μ_loc
    let Z₂ := ∫ u, w₂ u ∂μ_loc
    let N₁ := ∫ u, F u * w₁ u ∂μ_loc
    let N₂ := ∫ u, F u * w₂ u ∂μ_loc
    have hZ₁_pos : 0 < Z₁ := hZ_pos b₁
    have hZ₂_pos : 0 < Z₂ := hZ_pos b₂
    -- Pointwise weight difference: `0 <= w₁ u - w₂ u <= (Δ * M_S) * w₁ u` and `exp(-M_S * Δ) * w₁ u <= w₂ u`!
    have h_w_diff : ∀ u : Ω_loc, 0 ≤ w₁ u - w₂ u ∧ w₁ u - w₂ u ≤ (M_S * Δ) * w₁ u ∧
        Real.exp (-(M_S * Δ)) * w₁ u ≤ w₂ u := by
      intro u
      have hw2_eq : w₂ u = w₁ u * Real.exp (-(Δ * S_touch u)) := by
        dsimp [w₁, w₂, Δ]
        rw [← Real.exp_add]
        congr 1; ring
      have hSu_nonneg := (hS_bounds u).1
      have hSu_le := (hS_bounds u).2
      have hΔS_nonneg : 0 ≤ Δ * S_touch u := mul_nonneg hΔ hSu_nonneg
      have hΔS_le : Δ * S_touch u ≤ M_S * Δ := by nlinarith
      have hexp_le1 : Real.exp (-(Δ * S_touch u)) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
      have hexp_lb1 : 1 - Δ * S_touch u ≤ Real.exp (-(Δ * S_touch u)) := by
        have ha := Real.add_one_le_exp (-(Δ * S_touch u))
        linarith
      have hexp_lb2 : Real.exp (-(M_S * Δ)) ≤ Real.exp (-(Δ * S_touch u)) :=
        Real.exp_le_exp.mpr (by linarith)
      have hw1_pos : 0 ≤ w₁ u := le_of_lt (Real.exp_pos _)
      refine ⟨?_, ?_, ?_⟩
      · rw [hw2_eq]
        have hm := mul_le_mul_of_nonneg_left hexp_le1 hw1_pos
        linarith
      · rw [hw2_eq]
        have h1mr : 1 - Real.exp (-(Δ * S_touch u)) ≤ M_S * Δ := by linarith
        have hm := mul_le_mul_of_nonneg_left h1mr hw1_pos
        linarith [show w₁ u - w₁ u * Real.exp (-(Δ * S_touch u)) = w₁ u * (1 - Real.exp (-(Δ * S_touch u))) by ring,
          show w₁ u * (M_S * Δ) = (M_S * Δ) * w₁ u by ring]
      · rw [hw2_eq, mul_comm (Real.exp (-(M_S * Δ))) (w₁ u)]
        exact mul_le_mul_of_nonneg_left hexp_lb2 hw1_pos
    -- Integral bounds on `|N₁ - N₂|`, `|Z₁ - Z₂|`, `|N₁| <= M_F * Z₁`, and `Z₁ / Z₂ <= exp(M_S * Δ)`!
    have h_N_diff : |N₁ - N₂| ≤ (M_F * M_S * Δ) * Z₁ := by
      have hsub : N₁ - N₂ = ∫ u, F u * (w₁ u - w₂ u) ∂μ_loc := by
        dsimp [N₁, N₂]
        rw [← integral_sub (hFw_int b₁) (hFw_int b₂)]
        exact integral_congr_ae (Filter.Eventually.of_forall (fun u => by ring))
      rw [hsub]
      calc |∫ u, F u * (w₁ u - w₂ u) ∂μ_loc|
        _ ≤ ∫ u, |F u * (w₁ u - w₂ u)| ∂μ_loc := abs_integral_le_integral_abs
        _ ≤ ∫ u, (M_F * M_S * Δ) * w₁ u ∂μ_loc := by
          refine integral_mono ((hFw_int b₁).sub (hFw_int b₂) |>.congr
            (Filter.Eventually.of_forall (fun u => by simp only [Pi.sub_apply, w₁, w₂]; ring))).abs ((hw_int b₁).const_mul _) (fun u => ?_)
          rw [abs_mul, abs_of_nonneg (h_w_diff u).1]
          have hm := mul_le_mul (hF_bounds u) (h_w_diff u).2.1 (h_w_diff u).1 hMF
          linarith [show M_F * ((M_S * Δ) * w₁ u) = (M_F * M_S * Δ) * w₁ u by ring]
        _ = (M_F * M_S * Δ) * Z₁ := by rw [integral_const_mul]
    have h_Z_diff : |Z₂ - Z₁| ≤ (M_S * Δ) * Z₁ := by
      have hZ_ge : Z₂ ≤ Z₁ := integral_mono (hw_int b₂) (hw_int b₁) (fun u => by linarith [(h_w_diff u).1])
      have h_abs : |Z₂ - Z₁| = Z₁ - Z₂ := by rw [abs_of_nonpos (by linarith)]; ring
      rw [h_abs]
      have hsub : Z₁ - Z₂ = ∫ u, (w₁ u - w₂ u) ∂μ_loc :=
        (integral_sub (hw_int b₁) (hw_int b₂)).symm
      rw [hsub]
      have hm := integral_mono ((hw_int b₁).sub (hw_int b₂)) ((hw_int b₁).const_mul (M_S * Δ))
        (fun u => (h_w_diff u).2.1)
      rw [integral_const_mul] at hm
      exact hm
    have h_N1_bound : |N₁| ≤ M_F * Z₁ := by
      calc |N₁|
        _ ≤ ∫ u, |F u * w₁ u| ∂μ_loc := abs_integral_le_integral_abs
        _ ≤ ∫ u, M_F * w₁ u ∂μ_loc := by
          refine integral_mono (hFw_int b₁).abs ((hw_int b₁).const_mul M_F) (fun u => ?_)
          rw [abs_mul, abs_of_pos (Real.exp_pos _)]
          exact mul_le_mul_of_nonneg_right (hF_bounds u) (le_of_lt (Real.exp_pos _))
        _ = M_F * Z₁ := by rw [integral_const_mul]
    have h_Z_ratio : Z₁ / Z₂ ≤ Real.exp (M_S * Δ) := by
      have hm := integral_mono ((hw_int b₁).const_mul (Real.exp (-(M_S * Δ)))) (hw_int b₂)
        (fun u => (h_w_diff u).2.2)
      rw [integral_const_mul] at hm
      rw [div_le_iff₀ hZ₂_pos]
      have hm2 := mul_le_mul_of_nonneg_left hm (le_of_lt (Real.exp_pos (M_S * Δ)))
      have hc : Real.exp (M_S * Δ) * (Real.exp (-(M_S * Δ)) * Z₁) = Z₁ := by
        rw [← mul_assoc, ← Real.exp_add]
        simp
      linarith
    -- Algebraic split: `E_loc b₁ - E_loc b₂ = (N₁ - N₂) / Z₂ + (N₁ / Z₁) * ((Z₂ - Z₁) / Z₂)`!
    have h_alg_div : ∀ (n1 n2 z1 z2 : ℝ), z1 ≠ 0 → z2 ≠ 0 →
        n1 / z1 - n2 / z2 = (n1 - n2) / z2 + (n1 / z1) * ((z2 - z1) / z2) := by
      intro n1 n2 z1 z2 hz1 hz2
      field_simp [hz1, hz2]
      ring
    have h_split : E_loc b₁ - E_loc b₂ = (N₁ - N₂) / Z₂ + (N₁ / Z₁) * ((Z₂ - Z₁) / Z₂) :=
      h_alg_div N₁ N₂ Z₁ Z₂ (ne_of_gt hZ₁_pos) (ne_of_gt hZ₂_pos)
    rw [h_split]
    have h_term1 : |(N₁ - N₂) / Z₂| ≤ M_F * M_S * Real.exp (M_S * Δ) * Δ := by
      rw [abs_div, abs_of_pos hZ₂_pos]
      calc |N₁ - N₂| / Z₂
        _ ≤ ((M_F * M_S * Δ) * Z₁) / Z₂ := div_le_div_of_nonneg_right h_N_diff (le_of_lt hZ₂_pos)
        _ = (M_F * M_S * Δ) * (Z₁ / Z₂) := by ring
        _ ≤ (M_F * M_S * Δ) * Real.exp (M_S * Δ) :=
          mul_le_mul_of_nonneg_left h_Z_ratio (by positivity)
        _ = M_F * M_S * Real.exp (M_S * Δ) * Δ := by ring
    have h_E1_le : |N₁ / Z₁| ≤ M_F := by
      rw [abs_div, abs_of_pos hZ₁_pos]
      exact (div_le_iff₀ hZ₁_pos).mpr h_N1_bound
    have h_Zdiff_div : |(Z₂ - Z₁) / Z₂| ≤ M_S * Real.exp (M_S * Δ) * Δ := by
      rw [abs_div, abs_of_pos hZ₂_pos]
      calc |Z₂ - Z₁| / Z₂
        _ ≤ ((M_S * Δ) * Z₁) / Z₂ := div_le_div_of_nonneg_right h_Z_diff (le_of_lt hZ₂_pos)
        _ = (M_S * Δ) * (Z₁ / Z₂) := by ring
        _ ≤ (M_S * Δ) * Real.exp (M_S * Δ) := mul_le_mul_of_nonneg_left h_Z_ratio (by positivity)
        _ = M_S * Real.exp (M_S * Δ) * Δ := by ring
    have h_term2 : |(N₁ / Z₁) * ((Z₂ - Z₁) / Z₂)| ≤ M_F * M_S * Real.exp (M_S * Δ) * Δ := by
      rw [abs_mul]
      have hm := mul_le_mul h_E1_le h_Zdiff_div (abs_nonneg _) hMF
      linarith [show M_F * (M_S * Real.exp (M_S * Δ) * Δ) = M_F * M_S * Real.exp (M_S * Δ) * Δ by ring]
    have h_tri := abs_add_le ((N₁ - N₂) / Z₂) ((N₁ / Z₁) * ((Z₂ - Z₁) / Z₂))
    dsimp [Δ] at h_term1 h_term2
    linarith
  rcases le_total β₁ β₂ with hle | hge
  · have h_abs : |β₁ - β₂| = β₂ - β₁ := by rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.mpr hle)]
    rw [h_abs]
    exact h_ord β₁ β₂ hle
  · have h_abs : |β₁ - β₂| = β₁ - β₂ := abs_of_nonneg (sub_nonneg.mpr hge)
    rw [abs_sub_comm (E_loc β₁) (E_loc β₂), h_abs]
    exact h_ord β₂ β₁ hge

/-- 2. FINITE RATIONAL/GRID COMPACTNESS REDUCTION ACROSS `[β_IR, β_UV_star]`:
       If a finite mesh `grid : Finset ℝ` covers `[β_IR, β_UV_star]` up to `δ_mesh >= 0`, every
       grid point satisfies `2 * η_min <= E_drift g`, and `L_lip * δ_mesh <= η_min` (`η_min > 0`),
       then `η_min <= E_drift β` holds UNCONDITIONALLY across the ENTIRE continuum `[β_IR, β_UV_star]`! -/
theorem compact_crossover_finite_grid_positivity_reduction
    (E_drift : ℝ → ℝ) (grid : Finset ℝ)
    (β_IR β_UV_star δ_mesh L_lip η_min : ℝ)
    (hη : 0 < η_min)
    (h_cover : ∀ β ∈ Set.Icc β_IR β_UV_star, ∃ g ∈ grid, |β - g| ≤ δ_mesh)
    (h_lip : ∀ β g : ℝ, |β - g| ≤ δ_mesh → |E_drift β - E_drift g| ≤ L_lip * |β - g|)
    (h_grid_pos : ∀ g ∈ grid, 2 * η_min ≤ E_drift g)
    (hL_nonneg : 0 ≤ L_lip)
    (h_mesh_small : L_lip * δ_mesh ≤ η_min) :
    ∀ β ∈ Set.Icc β_IR β_UV_star, η_min ≤ E_drift β ∧ 0 < E_drift β := by
  intro β hβ
  obtain ⟨g, hg_mem, hdist⟩ := h_cover β hβ
  have hdev := h_lip β g hdist
  have hdev_le : |E_drift β - E_drift g| ≤ η_min :=
    le_trans hdev (le_trans (mul_le_mul_of_nonneg_left hdist hL_nonneg) h_mesh_small)
  have hlb := (abs_le.mp hdev_le).1
  have hgrid := h_grid_pos g hg_mem
  exact ⟨by linarith, by linarith⟩

/-- 3. DOBRUSHIN UNIQUENESS CORRELATION DECAY ENGINE:
       Whenever the single-link Dobrushin interdependence sum satisfies `0 <= α_Dob < 1`,
       the `d`-step influence bound `α_Dob ^ d` decays exponentially as `exp(-m_Dob * d)`
       with positive spatial mass rate `m_Dob = -Real.log α_Dob > 0` (`α_Dob > 0`)! -/
theorem dobrushin_uniqueness_exponential_decay
    (α_Dob : ℝ) (hα_pos : 0 < α_Dob) (hα_lt1 : α_Dob < 1) :
    let m_Dob := -Real.log α_Dob
    0 < m_Dob ∧ ∀ d : ℕ, α_Dob ^ d = Real.exp (-(m_Dob * (d : ℝ))) := by
  intro m_Dob
  have hm_pos : 0 < m_Dob := by
    dsimp [m_Dob]
    have hl := Real.log_neg hα_pos hα_lt1
    linarith
  refine ⟨hm_pos, fun d => ?_⟩
  dsimp [m_Dob]
  rw [neg_mul, neg_neg, mul_comm (Real.log α_Dob) (d : ℝ), Real.exp_nat_mul, Real.exp_log hα_pos]

/-- Explicit Open Clay Frontier Certificate for Rung 5C (Intermediate Crossover `[β_IR, β_UV_star]`). -/
structure Rung5COpenCrossoverCertificate (β_IR β_UV_star : ℝ) where
  η_min : ℝ
  hη_pos : 0 < η_min
  grid : Finset ℝ
  δ_mesh : ℝ
  L_lip : ℝ
  hL_nonneg : 0 ≤ L_lip
  h_mesh_small : L_lip * δ_mesh ≤ η_min
  E_drift : ℝ → ℝ
  h_cover : ∀ β ∈ Set.Icc β_IR β_UV_star, ∃ g ∈ grid, |β - g| ≤ δ_mesh
  h_lip : ∀ β g : ℝ, |β - g| ≤ δ_mesh → |E_drift β - E_drift g| ≤ L_lip * |β - g|
  h_grid_pos : ∀ g ∈ grid, 2 * η_min ≤ E_drift g

/-- 4. RUNG 5C BRIDGE THEOREM:
       Any verified `Rung5COpenCrossoverCertificate` on `[β_IR, β_UV_star]`, combined with UV drift
       `η_min` above `β_UV_star` (from Rungs 5A-5B), forces every RG trajectory `β_seq` to exit `[β_IR, +∞)`
       into the proven `Stage L106` strong-coupling confinement window `(0, β_IR]` in finite steps! -/
theorem rung5C_certificate_forces_finite_step_entry_into_strong_coupling
    {β_IR β_UV_star : ℝ} (cert : Rung5COpenCrossoverCertificate β_IR β_UV_star)
    (β_seq : ℕ → ℝ)
    (h_uv_drift : ∀ β : ℝ, β_UV_star < β → cert.η_min ≤ cert.E_drift β)
    (h_rg_step : ∀ k : ℕ, β_IR ≤ β_seq k → β_seq (k + 1) ≤ β_seq k - cert.E_drift (β_seq k)) :
    ¬ (∀ k : ℕ, β_IR ≤ β_seq k) ∧ ∃ K_exit : ℕ, β_seq K_exit < β_IR := by
  have h_xover := compact_crossover_finite_grid_positivity_reduction
    cert.E_drift cert.grid β_IR β_UV_star cert.δ_mesh cert.L_lip cert.η_min cert.hη_pos
    cert.h_cover cert.h_lip cert.h_grid_pos cert.hL_nonneg cert.h_mesh_small
  have h_step_all : ∀ k : ℕ, β_IR ≤ β_seq k → β_seq (k + 1) ≤ β_seq k - cert.η_min := by
    intro k hk
    by_cases huv : β_seq k ≤ β_UV_star
    · have hc := (h_xover (β_seq k) ⟨hk, huv⟩).1
      linarith [h_rg_step k hk]
    · have hc := h_uv_drift (β_seq k) (not_le.mp huv)
      linarith [h_rg_step k hk]
  exact ym188_no_eternal_uv_stagnation_real β_seq β_IR cert.η_min cert.hη_pos h_step_all

end Rung5CCrossoverAndDobrushin

end RiemannBlueprint.PipelineStageL113UDCRung5CIntermediateCrossoverIntervalCoverAndDobrushinBridge
