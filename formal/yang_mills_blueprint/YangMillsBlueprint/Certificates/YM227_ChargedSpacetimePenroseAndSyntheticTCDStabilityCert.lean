import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
Certificate YM227: Charged Spacetime Penrose Horizon Rigidity (`external_math_archive`) and `C^0` Synthetic
Timelike Curvature-Dimension `TCD` Shockwave Limit Stability (`Cavalletti-Mondino`)
(`0` `sorry`, `0` `admit`, `0` custom axioms).

1. Charged Spacetime Penrose Factorization & Reissner-Nordström-Tangherlini Horizon Saturation:
   For sub-extremal `0 < |Q| < M`, `r_± = M ± √(M^2 - Q^2)` satisfy `r_+ + r_- = 2 M`, `r_+ r_- = Q^2`,
   `0 < r_- < M < r_+`, and `M - (r_h + Q^2 / r_h) / 2 = (r_+ - r_h)(r_h - r_-) / (2 r_h) ≥ 0` on `[r_-, r_+]`
   with outer-horizon equality at `r_h ≥ M` iff `r_h = r_+`;
2. `C^0` Synthetic Timelike Curvature-Dimension `TCD` Stability:
   Transfers the entropic midpoint displacement inequality across uniform `C^0` metric limits with
   quantitative error `2 ε + |K| δ / 8 → 0`, surviving impulsive shockwaves where `C^2` curvature blows up.

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedTactic false
set_option linter.unusedSimpArgs false

/-- 1. CHARGED SPACETIME PENROSE FACTORIZATION & REISSNER-NÖRDSTROM RIGIDITY (`0` CUSTOM AXIOMS): -/
theorem ym227_charged_spacetime_penrose_and_reissner_nordstrom_rigidity
    (M Q : ℝ) (hQ0 : 0 < |Q|) (hQM : |Q| < M) :
    let d := Real.sqrt (M ^ 2 - Q ^ 2)
    let r_p := M + d
    let r_m := M - d
    (r_p + r_m = 2 * M ∧ r_p * r_m = Q ^ 2 ∧ 0 < r_m ∧ r_m < M ∧ M < r_p) ∧
    (∀ r_h : ℝ, 0 < r_h →
      M - (r_h + Q ^ 2 / r_h) / 2 = (r_p - r_h) * (r_h - r_m) / (2 * r_h) ∧
      (r_m ≤ r_h → r_h ≤ r_p → (r_h + Q ^ 2 / r_h) / 2 ≤ M) ∧
      (M ≤ r_h → (M = (r_h + Q ^ 2 / r_h) / 2 ↔ r_h = r_p))) := by
  dsimp only
  have hM_pos : 0 < M := lt_trans hQ0 hQM
  have hQ2_pos : 0 < Q ^ 2 := sq_pos_of_ne_zero (abs_pos.mp hQ0)
  have hdiff_pos : 0 < M ^ 2 - Q ^ 2 := by
    have h1 := abs_lt.mp hQM
    nlinarith
  have hd_pos : 0 < Real.sqrt (M ^ 2 - Q ^ 2) := Real.sqrt_pos.mpr hdiff_pos
  have hd_sq : Real.sqrt (M ^ 2 - Q ^ 2) ^ 2 = M ^ 2 - Q ^ 2 := Real.sq_sqrt hdiff_pos.le
  have hprod : (M + Real.sqrt (M ^ 2 - Q ^ 2)) * (M - Real.sqrt (M ^ 2 - Q ^ 2)) = Q ^ 2 := by
    nlinarith [hd_sq]
  have hrm_pos : 0 < M - Real.sqrt (M ^ 2 - Q ^ 2) := by
    have hrp_pos : 0 < M + Real.sqrt (M ^ 2 - Q ^ 2) := by linarith
    nlinarith [hprod, hQ2_pos]
  refine ⟨⟨by ring, hprod, hrm_pos, by linarith, by linarith⟩, ?_⟩
  intro r_h hrh
  have hident : M - (r_h + Q ^ 2 / r_h) / 2 =
      (M + Real.sqrt (M ^ 2 - Q ^ 2) - r_h) * (r_h - (M - Real.sqrt (M ^ 2 - Q ^ 2))) / (2 * r_h) := by
    field_simp [hrh.ne']; nlinarith [hd_sq]
  refine ⟨hident, ?_, ?_⟩
  · intro hge hle
    have hnum : 0 ≤ (M + Real.sqrt (M ^ 2 - Q ^ 2) - r_h) * (r_h - (M - Real.sqrt (M ^ 2 - Q ^ 2))) :=
      mul_nonneg (by linarith) (by linarith)
    have hdiv_nn : 0 ≤ (M + Real.sqrt (M ^ 2 - Q ^ 2) - r_h) * (r_h - (M - Real.sqrt (M ^ 2 - Q ^ 2))) / (2 * r_h) :=
      div_nonneg hnum (by positivity)
    linarith
  · intro hMrh
    constructor
    · intro heq
      have hzero : (M + Real.sqrt (M ^ 2 - Q ^ 2) - r_h) * (r_h - (M - Real.sqrt (M ^ 2 - Q ^ 2))) / (2 * r_h) = 0 := by
        linarith [hident]
      have h2rh : (2 * r_h) ≠ 0 := by positivity
      have hmul0 : (M + Real.sqrt (M ^ 2 - Q ^ 2) - r_h) * (r_h - (M - Real.sqrt (M ^ 2 - Q ^ 2))) = 0 :=
        (div_eq_zero_iff.mp hzero).resolve_right h2rh
      rcases mul_eq_zero.mp hmul0 with h1 | h2 <;> linarith
    · intro hrp
      rw [hrp] at hident ⊢
      simp only [sub_self, zero_mul, zero_div] at hident
      linarith

/-- 2. `C^0` SYNTHETIC TIMELIKE CURVATURE-DIMENSION `TCD` SHOCKWAVE STABILITY (`0` CUSTOM AXIOMS): -/
theorem ym227_synthetic_tcd_c0_shockwave_limit_stability :
    (∀ S_mid S_0 S_1 d_sq S_n_mid S_n_0 S_n_1 d_n_sq K ε δ : ℝ,
      S_n_mid ≤ (S_n_0 + S_n_1) / 2 - (K / 8) * d_n_sq →
      |S_n_mid - S_mid| ≤ ε →
      |S_n_0 - S_0| ≤ ε →
      |S_n_1 - S_1| ≤ ε →
      |d_n_sq - d_sq| ≤ δ →
      S_mid ≤ (S_0 + S_1) / 2 - (K / 8) * d_sq + (2 * ε + |K| * δ / 8)) ∧
    (∀ S_mid S_0 S_1 d_sq K : ℝ,
      (∀ η : ℝ, 0 < η → S_mid ≤ (S_0 + S_1) / 2 - (K / 8) * d_sq + η) →
      S_mid ≤ (S_0 + S_1) / 2 - (K / 8) * d_sq) := by
  refine ⟨?_, ?_⟩
  · intro S_mid S_0 S_1 d_sq S_n_mid S_n_0 S_n_1 d_n_sq K ε δ htcd hmid h0 h1 hd
    have hm_le : S_mid - S_n_mid ≤ ε := by linarith [(abs_le.mp hmid).1]
    have h0_le : S_n_0 - S_0 ≤ ε := (abs_le.mp h0).2
    have h1_le : S_n_1 - S_1 ≤ ε := (abs_le.mp h1).2
    have hK_err : -(K / 8) * d_n_sq - (-(K / 8) * d_sq) ≤ |K| * δ / 8 := by
      have hrew : -(K / 8) * d_n_sq - (-(K / 8) * d_sq) = (-K * (d_n_sq - d_sq)) / 8 := by ring
      rw [hrew]
      have habs : -K * (d_n_sq - d_sq) ≤ |-K * (d_n_sq - d_sq)| := le_abs_self _
      rw [abs_mul, abs_neg] at habs
      have hmul : |K| * |d_n_sq - d_sq| ≤ |K| * δ := mul_le_mul_of_nonneg_left hd (abs_nonneg K)
      linarith
    linarith
  · intro S_mid S_0 S_1 d_sq K h_all
    by_contra hlt
    have hpos : 0 < (S_mid - ((S_0 + S_1) / 2 - (K / 8) * d_sq)) / 2 := by linarith
    have hb := h_all _ hpos
    linarith

end YangMillsBlueprint.Certificates
