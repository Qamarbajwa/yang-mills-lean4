import YangMillsBlueprint.Certificates.YM239_MakeenkoMigdalPosSemidefLoopBootstrapCert

/-!
# YM243: Schwinger-Dyson Coupled Makeenko-Migdal Loop Bootstrap Ribbon and Strict Sub-Unity Pinch

Couples the `3×3` positive-semidefinite Makeenko-Migdal loop-moment cone (`YM239`) to the linear
Schwinger-Dyson / Makeenko-Migdal link integration-by-parts identity:
1. `ym243_schwinger_dyson_coupled_quadratic_pinch_and_ribbon_width`:
   Intersecting the `YM239` quadratic determinant lower bound `2 u_p² - 1 ≤ u_{2p}` with the
   Schwinger-Dyson hyperplane band `|u_{2p} - (1 - γ u_p)| ≤ ε_sd` (`γ > 0`, `ε_sd ≥ 0`) enforces
   `2 u_p² + γ u_p ≤ 2 + ε_sd`, collapses vertical slice width to `2 ε_sd` (`= 0` at exact SD
   closure `ε_sd = 0`), and strictly pinches `u_p ≤ 4 / (4 + γ) < 1` away from triviality at `ε_sd = 0`.
2. `ym243_plaquette_variance_minor_and_two_sided_bootstrap_sandwich`:
   Combines the `2×2` plaquette-square Hankel minor `u_p² ≤ w_sq` with the `3×3` chair-plaquette
   cone to certify simultaneously non-negative plaquette variance `0 ≤ w_sq - u_p²` and the
   two-sided correlator sandwich `2 u_p² - 1 ≤ u_{2p} ≤ 1 - γ u_p + ε_sd`.

Author: Qamar Munawer
Date: November 27, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

/-- Symmetric `2×2` single-plaquette variance moment matrix `[[1, u_p], [u_p, w_sq]]`. -/
def plaquetteVar2x2 (u_p w_sq : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![1, u_p; u_p, w_sq]

/-- 1. SCHWINGER-DYSON COUPLED QUADRATIC PINCH & RIBBON WIDTH COLLAPSE (`0` AXIOMS): -/
theorem ym243_schwinger_dyson_coupled_quadratic_pinch_and_ribbon_width
    (u_p u_2p gamma eps_sd : ℝ)
    (hminor2 : 0 ≤ 1 - u_p ^ 2)
    (hu2_lt : u_2p < 1)
    (hdet_nonneg : 0 ≤ (loopMoment3x3 u_p u_2p).det)
    (hgamma : 0 < gamma)
    (heps : 0 ≤ eps_sd)
    (hsd : |u_2p - (1 - gamma * u_p)| ≤ eps_sd) :
    let u2_lo := 1 - gamma * u_p - eps_sd
    let u2_hi := 1 - gamma * u_p + eps_sd
    (2 * u_p ^ 2 + gamma * u_p ≤ 2 + eps_sd) ∧
    (u2_lo ≤ u_2p ∧ u_2p ≤ u2_hi ∧ u2_hi - u2_lo = 2 * eps_sd) ∧
    (eps_sd = 0 → 0 ≤ u_p → u_p ≤ 4 / (4 + gamma) ∧ 4 / (4 + gamma) < 1) := by
  dsimp only
  have h239 := ym239_three_loop_moment_determinant_and_plaquette_bootstrap
    u_p u_2p hminor2 hu2_lt hdet_nonneg
  have hboot : 2 * u_p ^ 2 - 1 ≤ u_2p := h239.2.2
  have habs_p : -1 ≤ u_p ∧ u_p ≤ 1 := abs_le.mp h239.2.1
  have hsd_bounds : -eps_sd ≤ u_2p - (1 - gamma * u_p) ∧ u_2p - (1 - gamma * u_p) ≤ eps_sd :=
    abs_le.mp hsd
  refine ⟨by linarith, ⟨by linarith, by linarith, by ring⟩, ?_⟩
  intro heps0 hup0
  have hquad : 2 * u_p ^ 2 + gamma * u_p ≤ 2 := by linarith
  have hfac : gamma * u_p ≤ 4 * (1 - u_p) := by
    have hdiff : 2 * (1 - u_p ^ 2) = 2 * (1 - u_p) * (1 + u_p) := by ring
    have h1 : 1 + u_p ≤ 2 := by linarith
    have h2 : 0 ≤ 1 - u_p := by linarith
    nlinarith
  have hden_pos : 0 < 4 + gamma := by linarith
  refine ⟨?_, ?_⟩
  · rw [le_div_iff₀ hden_pos]
    linarith
  · rw [div_lt_iff₀ hden_pos]
    linarith

/-- 2. TWO-SIDED PLAQUETTE VARIANCE & CORRELATOR BOOTSTRAP SANDWICH (`0` AXIOMS): -/
theorem ym243_plaquette_variance_minor_and_two_sided_bootstrap_sandwich
    (u_p u_2p w_sq gamma eps_sd : ℝ)
    (hminor2 : 0 ≤ 1 - u_p ^ 2)
    (hu2_lt : u_2p < 1)
    (hdet3 : 0 ≤ (loopMoment3x3 u_p u_2p).det)
    (hdet2 : 0 ≤ (plaquetteVar2x2 u_p w_sq).det)
    (hsd_upper : u_2p ≤ 1 - gamma * u_p + eps_sd) :
    (plaquetteVar2x2 u_p w_sq).det = w_sq - u_p ^ 2 ∧
    u_p ^ 2 ≤ w_sq ∧
    2 * u_p ^ 2 - 1 ≤ u_2p ∧
    u_2p ≤ 1 - gamma * u_p + eps_sd := by
  have h239 := ym239_three_loop_moment_determinant_and_plaquette_bootstrap
    u_p u_2p hminor2 hu2_lt hdet3
  have hd2 : (plaquetteVar2x2 u_p w_sq).det = w_sq - u_p ^ 2 := by
    unfold plaquetteVar2x2
    simp [Matrix.det_fin_two]
    ring
  refine ⟨hd2, ?_, h239.2.2, hsd_upper⟩
  linarith

end YangMillsBlueprint.Certificates
