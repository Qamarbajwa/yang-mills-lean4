import RiemannBlueprint.PipelineStageL132UDCRung5DSimultaneousIRAnchorAndContinuumSyncLimit

/-!
Pipeline Stage L133 — Hop 126 (Correlated 4D Area-Law Attack / Contract C136): Exact Non-Abelian
List Ursell Telescoping Identity (`L_1...L_N - M_1...M_N`) Over Any `[Ring R]`, Perturbed
Schur-Ursell Exponential Area Law (`|E[Tr W_{RxT}]| <= C_0 exp(-σ_corr R T)` when `r_F + ε_cl < 1`),
and Exact Mean-Subtracted `L^infty`-`L^1` Ursell Covariance Tare (`0` `sorry`, `0` Custom Axioms).

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL133UDCCorrelatedUrsellLassoTelescopingAndPerturbedAreaLaw

open scoped BigOperators Matrix ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set

section CorrelatedUrsellLassoAndPerturbedAreaLaw

/-- Non-commutative Ursell telescoping sum over any `[Ring R]`:
    `(l_1 ... l_N) - (m_1 ... m_N) = ∑_k (l_1 ... l_{k-1}) * (l_k - m_k) * (m_{k+1} ... m_N)`. -/
def ursellRingTelescope {R : Type*} [Ring R] : List (R × R) → R
  | [] => 0
  | (l, m) :: rest => (l - m) * (rest.map Prod.snd).prod + l * ursellRingTelescope rest

/-- 1. EXACT NON-ABELIAN LIST URSELL TELESCOPING DECOMPOSITION OVER ANY `[Ring R]` (`0` AXIOMS):
       Applies directly to `R = Matrix (Fin 3) (Fin 3) ℂ` for any `N = R * T` chain of correlated
       non-Abelian lasso matrices `L_k` vs their Schur scalar expectations `M_k = E[L_k]`! -/
theorem nonabelian_list_ursell_telescoping_identity
    {R : Type*} [Ring R] (ps : List (R × R)) :
    (ps.map Prod.fst).prod - (ps.map Prod.snd).prod = ursellRingTelescope ps := by
  induction ps with
  | nil =>
    simp [ursellRingTelescope]
  | cons p rest ih =>
    rcases p with ⟨l, m⟩
    simp only [List.map_cons, List.prod_cons, ursellRingTelescope, ← ih]
    rw [sub_mul, mul_sub]
    abel

/-- 2. CORRELATED SCHUR-URSELL PERTURBED EXPONENTIAL AREA LAW (`0` AXIOMS):
       Suppose along an `R x T` rectangular lasso chain, `W_trace_exp k` (`E[Tr(L_1 ... L_k)]`)
       satisfies `‖W_trace_exp 0‖ <= C₀` (`C₀ = 3` for `I_3`), class-invariant Schur factor
       `‖γ k‖ <= r_F`, and connected Ursell prefix-plaquette covariance bound
       `‖W_trace_exp (k + 1) - γ k * W_trace_exp k‖ <= ε_cl * ‖W_trace_exp k‖`.
       Whenever `0 < r_F + ε_cl < 1`, correlated loops obey EXACT exponential area-law decay:
         `‖W_trace_exp (R * T)‖ <= C₀ * exp(-σ_corr * R * T)` with `σ_corr = -log(r_F + ε_cl) > 0`! -/
theorem correlated_schur_ursell_perturbed_exponential_area_law
    (W_trace_exp γ : ℕ → ℂ) (C₀ r_F ε_cl : ℝ)
    (hC₀ : 0 ≤ C₀) (hr_nn : 0 ≤ r_F) (hε_nn : 0 ≤ ε_cl)
    (h_tot_pos : 0 < r_F + ε_cl) (h_tot_lt1 : r_F + ε_cl < 1)
    (h_init : ‖W_trace_exp 0‖ ≤ C₀)
    (h_schur : ∀ k : ℕ, ‖γ k‖ ≤ r_F)
    (h_ursell : ∀ k : ℕ, ‖W_trace_exp (k + 1) - γ k * W_trace_exp k‖ ≤ ε_cl * ‖W_trace_exp k‖) :
    let σ_corr := -Real.log (r_F + ε_cl)
    0 < σ_corr ∧
    (∀ N : ℕ, ‖W_trace_exp N‖ ≤ C₀ * (r_F + ε_cl) ^ N) ∧
    (∀ R T : ℕ, ‖W_trace_exp (R * T)‖ ≤ C₀ * Real.exp (-(σ_corr * (R : ℝ) * (T : ℝ)))) := by
  intro σ_corr
  have hσ_pos : 0 < σ_corr := by
    dsimp [σ_corr]
    linarith [Real.log_neg h_tot_pos h_tot_lt1]
  have h_ind : ∀ N : ℕ, ‖W_trace_exp N‖ ≤ C₀ * (r_F + ε_cl) ^ N := by
    intro N
    induction N with
    | zero =>
      simpa using h_init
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
          mul_le_mul_of_nonneg_left ih (le_of_lt h_tot_pos)
        _ = C₀ * (r_F + ε_cl) ^ (k + 1) := by rw [pow_succ']; ring
  refine ⟨hσ_pos, h_ind, fun R T => ?_⟩
  have h_exp : (r_F + ε_cl) ^ (R * T) = Real.exp (-(σ_corr * (R : ℝ) * (T : ℝ))) := by
    dsimp [σ_corr]
    have h_alg : -((-Real.log (r_F + ε_cl)) * (R : ℝ) * (T : ℝ)) =
        ((R * T : ℕ) : ℝ) * Real.log (r_F + ε_cl) := by
      push_cast; ring
    rw [h_alg, Real.exp_nat_mul, Real.exp_log h_tot_pos]
  rw [← h_exp]
  exact h_ind (R * T)

/-- 3. MEAN-SUBTRACTED URSELL COVARIANCE TARE & `L^infty`-`L^1` CLUSTER BOUND (`0` AXIOMS):
       On any probability/Boltzmann-Haar space `(Ω, μ)`, subtracting the bulk mean `E[X]` leaves
       the connected Ursell covariance `E[X * (Y - E[Y])]` IDENTICALLY UNCHANGED and bounds it by
       `M_X * E[|Y - E[Y]|]` whenever `|X - E[X]| <= M_X`! -/
theorem mean_subtracted_ursell_covariance_tare_and_l1_linf_bound
    {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (X Y : Ω → ℝ) (M_X : ℝ) (hMX : 0 ≤ M_X)
    (hX : Integrable X μ) (hY : Integrable Y μ)
    (hXY : Integrable (fun ω => X ω * Y ω) μ)
    (hX_dev : ∀ ω : Ω, |X ω - ∫ z, X z ∂μ| ≤ M_X) :
    let μX := ∫ z, X z ∂μ
    let μY := ∫ z, Y z ∂μ
    (∫ ω, X ω * (Y ω - μY) ∂μ = ∫ ω, (X ω - μX) * (Y ω - μY) ∂μ) ∧
    |∫ ω, X ω * (Y ω - μY) ∂μ| ≤ M_X * ∫ ω, |Y ω - μY| ∂μ := by
  intro μX μY
  have hYc : Integrable (fun ω => Y ω - μY) μ := hY.sub (integrable_const μY)
  have hXYc : Integrable (fun ω => X ω * (Y ω - μY)) μ := by
    have hfn : (fun ω => X ω * (Y ω - μY)) = (fun ω => X ω * Y ω - μY * X ω) := by funext ω; ring
    rw [hfn]
    exact hXY.sub (hX.const_mul μY)
  have hcYc : Integrable (fun ω => μX * (Y ω - μY)) μ := hYc.const_mul μX
  have h_zero : ∫ ω, μX * (Y ω - μY) ∂μ = 0 := by
    rw [integral_const_mul, integral_sub hY (integrable_const μY), integral_const, probReal_univ, one_smul]
    dsimp [μY]; ring
  have h_tare : ∫ ω, X ω * (Y ω - μY) ∂μ = ∫ ω, (X ω - μX) * (Y ω - μY) ∂μ := by
    have hfn : (fun ω => (X ω - μX) * (Y ω - μY)) =
        (fun ω => X ω * (Y ω - μY) - μX * (Y ω - μY)) := by funext ω; ring
    rw [hfn, integral_sub hXYc hcYc, h_zero, sub_zero]
  refine ⟨h_tare, ?_⟩
  rw [h_tare]
  have h_prod_int : Integrable (fun ω => (X ω - μX) * (Y ω - μY)) μ := by
    have hfn : (fun ω => (X ω - μX) * (Y ω - μY)) =
        (fun ω => X ω * (Y ω - μY) - μX * (Y ω - μY)) := by funext ω; ring
    rw [hfn]
    exact hXYc.sub hcYc
  calc |∫ ω, (X ω - μX) * (Y ω - μY) ∂μ|
    _ ≤ ∫ ω, |(X ω - μX) * (Y ω - μY)| ∂μ := abs_integral_le_integral_abs
    _ ≤ ∫ ω, M_X * |Y ω - μY| ∂μ := by
      refine integral_mono h_prod_int.abs (hYc.abs.const_mul M_X) (fun ω => ?_)
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_right (hX_dev ω) (abs_nonneg _)
    _ = M_X * ∫ ω, |Y ω - μY| ∂μ := integral_const_mul M_X _

end CorrelatedUrsellLassoAndPerturbedAreaLaw

end RiemannBlueprint.PipelineStageL133UDCCorrelatedUrsellLassoTelescopingAndPerturbedAreaLaw
