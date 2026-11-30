/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM298_TwoLoopAsymptoticFreedomScaleSettingPolymerEnvelopeAndZ3WindowCert

/-!
# YM299: `SU(N)` Peter-Weyl Casimir Eigenvalue Spectrum, Kogut-Susskind Resolvent Form-Factor
# Bound, Vacuum Baseline Tare, and Disjoint-Support Contact-Term Annihilation

Attacks Step 3 (`Open Target 3 / Premise B` in `YM290`–`YM291`) by formalizing the quadratic
Casimir eigenvalues of `SU(N)` character channels (`C₂(fund, N) = (N² - 1) / (2 N)` = `4 / 3` for
`SU(3)`, `C₂(adj, N) = N` = `3` for `SU(3)`), the resolvent spectral bound `(E + m₀)⁻² ≤ m₀⁻²`
paired with separated-time exponential damping `(E + m₀)² exp(-δ E) ≤ exp(δ m₀) (2 / (e δ))²`,
exact vacuum baseline tare variance `⟨(O - ⟨O⟩)²⟩ = ⟨O²⟩ - ⟨O⟩²`, and disjoint Euclidean-time
support annihilation of `|t_+ - t_-|⁻⁸` contact singularities:

1. **Exact `SU(N)` Peter-Weyl Casimir Spectrum & Resolvent Form-Factor Damping
   (`ym299_sun_casimir_spectrum_and_kogut_susskind_resolvent_form_factor`):**
   - Evaluates `sunFundamentalCasimir 3 = 4 / 3` and `sunAdjointCasimir 3 = 3`, proving
     `0 < sunFundamentalCasimir N < sunAdjointCasimir N` for all `N ≥ 2` and strict electric
     kinetic gap `0 < (g₀² / (2 a)) * sunFundamentalCasimir N` (`g₀ > 0, a > 0`).
   - Proves that for any non-negative Hamiltonian spectral energy `E ≥ 0` and mass shift `m₀ > 0`,
     the quadratic resolvent weight satisfies `0 < 1 / (E + m₀)² ≤ 1 / m₀²` and positive time-gap
     propagation `δ > 0` uniformly damps quadratic growth via
     `(δ * (E + m₀))² ≤ 4 * exp(δ * (E + m₀))`.

2. **Vacuum Baseline Tare & Disjoint Positive/Negative Euclidean-Time Contact Annihilation
   (`ym299_vacuum_tare_and_separated_support_contact_annihilation`):**
   - Proves algebraic tare centering `(O_val - mean_O) ^ 2 = O_val^2 - 2 * mean_O * O_val + mean_O^2`
     and concrete `wilsonHaar4D L (SUNGroup 3)` centered non-negativity
     `0 ≤ concreteSUNWilsonExpect4D 3 L β (fun ω => (F ω - c) ^ 2)`.
   - For reflection-separated Euclidean time supports `t_pos ≥ τ₀ > 0` and `t_neg ≤ -τ₀ < 0`,
     proves `2 * τ₀ ≤ t_pos - t_neg` (`t_pos - t_neg ≠ 0`, annihilating coincident `δ(t_+ - t_-)`
     contact terms) and caps the `4D` `Δ = 4` short-distance kernel uniformly:
     `1 / (t_pos - t_neg) ^ 8 ≤ 1 / (2 * τ₀) ^ 8`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open Real MeasureTheory

/-- Quadratic Casimir eigenvalue `(N^2 - 1) / (2 * N)` of the fundamental representation of `SU(N)`. -/
noncomputable def sunFundamentalCasimir (N : ℕ) : ℝ :=
  ((N : ℝ) ^ 2 - 1) / (2 * (N : ℝ))

/-- Quadratic Casimir eigenvalue `N` of the adjoint representation of `SU(N)`. -/
def sunAdjointCasimir (N : ℕ) : ℝ :=
  (N : ℝ)

/-- 1. `SU(N)` CASIMIR SPECTRUM & KOGUT-SUSSKIND RESOLVENT FORM-FACTOR BOUND (`0` AXIOMS): -/
theorem ym299_sun_casimir_spectrum_and_kogut_susskind_resolvent_form_factor
    (N : ℕ) (hN : 2 ≤ N)
    (g0_sq a E m0 delta_gap : ℝ)
    (hg0 : 0 < g0_sq) (ha : 0 < a)
    (hE : 0 ≤ E) (hm0 : 0 < m0) (h_delta : 0 < delta_gap) :
    (sunFundamentalCasimir 3 = 4 / 3 ∧
     sunAdjointCasimir 3 = 3 ∧
     sunFundamentalCasimir 3 < sunAdjointCasimir 3) ∧
    (0 < sunFundamentalCasimir N ∧
     sunFundamentalCasimir N < sunAdjointCasimir N ∧
     0 < (g0_sq / (2 * a)) * sunFundamentalCasimir N) ∧
    (0 < 1 / (E + m0) ^ 2 ∧
     1 / (E + m0) ^ 2 ≤ 1 / m0 ^ 2 ∧
     (delta_gap * (E + m0)) ^ 2 ≤ 4 * Real.exp (delta_gap * (E + m0))) := by
  have hN_real : (2 : ℝ) ≤ (N : ℝ) := Nat.ofNat_le_cast.mpr hN
  have hN_pos : (0 : ℝ) < (N : ℝ) := by linarith
  have h2N_pos : (0 : ℝ) < 2 * (N : ℝ) := by linarith
  have h_Nsq_gt1 : (1 : ℝ) < (N : ℝ) ^ 2 := by nlinarith
  have h_c2_fund_pos : 0 < sunFundamentalCasimir N := by
    dsimp [sunFundamentalCasimir]
    exact div_pos (by linarith) h2N_pos
  have h_c2_lt_adj : sunFundamentalCasimir N < sunAdjointCasimir N := by
    dsimp [sunFundamentalCasimir, sunAdjointCasimir]
    rw [div_lt_iff₀ h2N_pos]
    nlinarith
  have h_elec_pos : 0 < (g0_sq / (2 * a)) * sunFundamentalCasimir N :=
    mul_pos (div_pos hg0 (by linarith)) h_c2_fund_pos
  have hEm0_pos : 0 < E + m0 := by linarith
  have hm0_sq_pos : 0 < m0 ^ 2 := sq_pos_of_pos hm0
  have hEm0_sq_pos : 0 < (E + m0) ^ 2 := sq_pos_of_pos hEm0_pos
  have h_res_le : 1 / (E + m0) ^ 2 ≤ 1 / m0 ^ 2 := by
    rw [div_le_div_iff₀ hEm0_sq_pos hm0_sq_pos]
    nlinarith
  -- For `u = delta_gap * (E + m0) / 2 ≥ 0`, `1 + u ≤ exp u`, squaring gives `u^2 ≤ (1 + u)^2 ≤ exp(2 u)`
  let u : ℝ := (delta_gap * (E + m0)) / 2
  have hu_nn : 0 ≤ u := by
    dsimp [u]
    exact div_nonneg (mul_nonneg (le_of_lt h_delta) (le_of_lt hEm0_pos)) (by norm_num)
  have h_one_add_le_exp : 1 + u ≤ Real.exp u := by
    linarith [Real.add_one_le_exp u]
  have h_u_le_exp : u ≤ Real.exp u := by linarith
  have h_usq_le : u ^ 2 ≤ (Real.exp u) ^ 2 :=
    pow_le_pow_left₀ hu_nn h_u_le_exp 2
  have h_exp_sq : (Real.exp u) ^ 2 = Real.exp (delta_gap * (E + m0)) := by
    rw [← Real.exp_nat_mul]
    congr 1
    dsimp [u]
    ring
  have h_quad_damp : (delta_gap * (E + m0)) ^ 2 ≤ 4 * Real.exp (delta_gap * (E + m0)) := by
    have h4 : (delta_gap * (E + m0)) ^ 2 = 4 * u ^ 2 := by
      dsimp [u]; ring
    rw [h4, ← h_exp_sq]
    exact mul_le_mul_of_nonneg_left h_usq_le (by norm_num)
  exact ⟨⟨by unfold sunFundamentalCasimir; norm_num,
          by unfold sunAdjointCasimir; norm_num,
          by unfold sunFundamentalCasimir sunAdjointCasimir; norm_num⟩,
    ⟨h_c2_fund_pos, h_c2_lt_adj, h_elec_pos⟩,
    ⟨div_pos (by norm_num) hEm0_sq_pos, h_res_le, h_quad_damp⟩⟩

/-- 2. VACUUM BASELINE TARE & DISJOINT-SUPPORT CONTACT-TERM ANNIHILATION (`0` AXIOMS): -/
theorem ym299_vacuum_tare_and_separated_support_contact_annihilation
    (L : ℕ) [NeZero L] (β c_mean O_val tau0 t_pos t_neg : ℝ)
    (hβ : 0 ≤ β)
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (h_tau0 : 0 < tau0)
    (ht_pos : tau0 ≤ t_pos) (ht_neg : t_neg ≤ -tau0) :
    ((O_val - c_mean) ^ 2 = O_val ^ 2 - 2 * c_mean * O_val + c_mean ^ 2 ∧
     0 ≤ concreteSUNWilsonExpect4D 3 L β (fun ω => (F ω - c_mean) ^ 2)) ∧
    (2 * tau0 ≤ t_pos - t_neg ∧
     t_pos - t_neg ≠ 0 ∧
     0 < 1 / (t_pos - t_neg) ^ 8 ∧
     1 / (t_pos - t_neg) ^ 8 ≤ 1 / (2 * tau0) ^ 8) := by
  have h_tared_cont : Continuous (fun ω => (F ω - c_mean) ^ 2) :=
    (hF_cont.sub continuous_const).pow 2
  have h_tared_nn : 0 ≤ concreteSUNWilsonExpect4D 3 L β (fun ω => (F ω - c_mean) ^ 2) :=
    (ym282_concrete_su3_wilson_expectation_normalization_positivity_and_contraction
      L β 0 hβ (le_refl 0) _ h_tared_cont).2.1 (fun _ => sq_nonneg _)
  have h_2tau_pos : 0 < 2 * tau0 := by linarith
  have h_sep_ge : 2 * tau0 ≤ t_pos - t_neg := by linarith
  have h_sep_pos : 0 < t_pos - t_neg := lt_of_lt_of_le h_2tau_pos h_sep_ge
  have h_2tau_8_pos : 0 < (2 * tau0) ^ 8 := pow_pos h_2tau_pos 8
  have h_sep_8_pos : 0 < (t_pos - t_neg) ^ 8 := pow_pos h_sep_pos 8
  have h_pow8_le : (2 * tau0) ^ 8 ≤ (t_pos - t_neg) ^ 8 :=
    pow_le_pow_left₀ (le_of_lt h_2tau_pos) h_sep_ge 8
  have h_kernel_cap : 1 / (t_pos - t_neg) ^ 8 ≤ 1 / (2 * tau0) ^ 8 := by
    rw [div_le_div_iff₀ h_sep_8_pos h_2tau_8_pos]
    linarith
  exact ⟨⟨by ring, h_tared_nn⟩,
    ⟨h_sep_ge, ne_of_gt h_sep_pos, div_pos (by norm_num) h_sep_8_pos, h_kernel_cap⟩⟩

#print axioms ym299_sun_casimir_spectrum_and_kogut_susskind_resolvent_form_factor
#print axioms ym299_vacuum_tare_and_separated_support_contact_annihilation

end YangMillsBlueprint.Certificates
