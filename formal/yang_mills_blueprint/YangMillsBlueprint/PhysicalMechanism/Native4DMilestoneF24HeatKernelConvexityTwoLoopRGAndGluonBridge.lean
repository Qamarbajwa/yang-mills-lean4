import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.LinearAlgebra.Matrix.Trace
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF23Rank8SaturationSpinodalAndSDEndToEndBridge

set_option linter.style.longLine false
set_option maxHeartbeats 1200000

namespace YangMillsBlueprint.PhysicalMechanism

open scoped BigOperators
open Matrix
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Milestone F24 Theorem 1:
SU(5) Casimir heat-kernel character positivity across all dominant weights, exact 24-gluon
adjoint Casimir C_2(24) = 5 in 5 (x) 5_bar = 1 (+) 24, monotone plaquette expectation,
and strict Menotti-Onofri heat-kernel plaquette variance positivity for all tau > 0. -/
theorem su5_casimir_heat_kernel_character_positivity_and_gluon_channels_4d :
    let c2 : ℝ → ℝ → ℝ → ℝ → ℝ := fun l1 l2 l3 l4 =>
      let lbar : ℝ := (l1 + l2 + l3 + l4) / 5
      ((l1 - lbar + 2) ^ 2 + (l2 - lbar + 1) ^ 2 + (l3 - lbar) ^ 2 +
        (l4 - lbar - 1) ^ 2 + (-lbar - 2) ^ 2 - 10) / 2
    (c2 0 0 0 0 = 0 ∧
     c2 1 0 0 0 = 12 / 5 ∧
     c2 1 1 0 0 = 18 / 5 ∧
     c2 2 1 1 1 = 5 ∧
     c2 2 0 0 0 = 28 / 5) ∧
    (∀ l1 l2 l3 l4 : ℝ, 0 ≤ l4 → l4 ≤ l3 → l3 ≤ l2 → l2 ≤ l1 → 0 < l1 →
      2 * l1 ≤ c2 l1 l2 l3 l4 ∧ 0 < c2 l1 l2 l3 l4) ∧
    (∀ τ : ℝ, 0 < τ →
      (∀ d_lam c_lam : ℝ, 0 < d_lam → 0 ≤ c_lam → 0 < d_lam * Real.exp (-(τ / 2) * c_lam)) ∧
      1 < 1 + 25 * Real.exp (-(6 / 5) * τ) + 100 * Real.exp (-(9 / 5) * τ) +
            576 * Real.exp (-(5 / 2) * τ) + 225 * Real.exp (-(14 / 5) * τ) ∧
      0 < 1 - Real.exp (-(6 / 5) * τ) ∧
      1 - Real.exp (-(6 / 5) * τ) < 1 ∧
      HasDerivAt (fun t : ℝ => 1 - Real.exp (-(6 / 5) * t))
        ((6 / 5) * Real.exp (-(6 / 5) * τ)) τ ∧
      0 < (1 / 50 : ℝ) *
            (1 + 10 * Real.exp (-(9 / 5) * τ) + 24 * Real.exp (-(5 / 2) * τ) +
              15 * Real.exp (-(14 / 5) * τ)) -
          Real.exp (-(12 / 5) * τ)) := by
  intro c2
  have h_exp_strict : ∀ u : ℝ, u ≠ 0 → 1 + u < Real.exp u := by
    intro u hu_ne
    rcases lt_trichotomy u 0 with h_neg | rfl | h_pos
    · obtain ⟨c, hc, h_slope⟩ :=
        exists_hasDerivAt_eq_slope Real.exp Real.exp h_neg
          Real.continuous_exp.continuousOn (fun x _ => Real.hasDerivAt_exp x)
      have hc_lt : Real.exp c < 1 := by
        simpa [Real.exp_zero] using Real.exp_lt_exp.mpr hc.2
      have hv_ne : -u ≠ 0 := ne_of_gt (by linarith)
      have h_mul : Real.exp c * (-u) = 1 - Real.exp u := by
        calc Real.exp c * (-u)
            = ((Real.exp 0 - Real.exp u) / (0 - u)) * (-u) := by rw [h_slope]
          _ = ((1 - Real.exp u) / (-u)) * (-u) := by rw [Real.exp_zero, zero_sub]
          _ = (1 - Real.exp u) * ((-u) / (-u)) := by ring
          _ = (1 - Real.exp u) * 1 := by rw [div_self hv_ne]
          _ = 1 - Real.exp u := by ring
      nlinarith
    · exact False.elim (hu_ne rfl)
    · obtain ⟨c, hc, h_slope⟩ :=
        exists_hasDerivAt_eq_slope Real.exp Real.exp h_pos
          Real.continuous_exp.continuousOn (fun x _ => Real.hasDerivAt_exp x)
      have hc_gt : 1 < Real.exp c := by
        simpa [Real.exp_zero] using Real.exp_lt_exp.mpr hc.1
      have hu_pos_ne : u ≠ 0 := ne_of_gt h_pos
      have h_mul : Real.exp c * u = Real.exp u - 1 := by
        calc Real.exp c * u
            = ((Real.exp u - Real.exp 0) / (u - 0)) * u := by rw [h_slope]
          _ = ((Real.exp u - 1) / u) * u := by rw [Real.exp_zero, sub_zero]
          _ = (Real.exp u - 1) * (u / u) := by ring
          _ = (Real.exp u - 1) * 1 := by rw [div_self hu_pos_ne]
          _ = Real.exp u - 1 := by ring
      nlinarith
  refine ⟨⟨by dsimp [c2]; norm_num, by dsimp [c2]; norm_num, by dsimp [c2]; norm_num,
    by dsimp [c2]; norm_num, by dsimp [c2]; norm_num⟩, ?_, ?_⟩
  · intro l1 l2 l3 l4 hl4 hl3 hl2 hl1 hl1_pos
    let b : ℝ := (l1 + l2 + l3 + l4) / 5
    have h_decomp :
        c2 l1 l2 l3 l4 =
          ((l1 - b) ^ 2 + (l2 - b) ^ 2 + (l3 - b) ^ 2 + (l4 - b) ^ 2 + (-b) ^ 2) / 2 +
            (2 * l1 + (l2 - l4)) := by
      dsimp [c2, b]
      ring
    have h_sq_nonneg :
        0 ≤ ((l1 - b) ^ 2 + (l2 - b) ^ 2 + (l3 - b) ^ 2 + (l4 - b) ^ 2 + (-b) ^ 2) / 2 := by
      positivity
    refine ⟨by linarith, by linarith⟩
  · intro τ hτ
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
    · intro d_lam c_lam hd _
      exact mul_pos hd (Real.exp_pos _)
    · have h1 : 0 < Real.exp (-(6 / 5) * τ) := Real.exp_pos _
      have h2 : 0 < Real.exp (-(9 / 5) * τ) := Real.exp_pos _
      have h3 : 0 < Real.exp (-(5 / 2) * τ) := Real.exp_pos _
      have h4 : 0 < Real.exp (-(14 / 5) * τ) := Real.exp_pos _
      linarith
    · have h_lt : Real.exp (-(6 / 5) * τ) < 1 := by
        simpa [Real.exp_zero] using Real.exp_lt_exp.mpr (by linarith : -(6 / 5) * τ < 0)
      linarith
    · have h_pos : 0 < Real.exp (-(6 / 5) * τ) := Real.exp_pos _
      linarith
    · have h_lin : HasDerivAt (fun t : ℝ => -(6 / 5) * t) (-(6 / 5)) τ := by
        simpa using (hasDerivAt_id τ).const_mul (-(6 / 5 : ℝ))
      have h_exp : HasDerivAt (fun t : ℝ => Real.exp (-(6 / 5) * t))
          (Real.exp (-(6 / 5) * τ) * (-(6 / 5))) τ := by
        have h_raw := (Real.hasDerivAt_exp (-(6 / 5) * τ)).comp τ h_lin
        have h_fn : (Real.exp ∘ fun t : ℝ => -(6 / 5) * t) =
            (fun t : ℝ => Real.exp (-(6 / 5) * t)) := rfl
        rw [h_fn] at h_raw
        exact h_raw
      have h_sub := (hasDerivAt_const τ (1 : ℝ)).sub h_exp
      convert h_sub using 1
      ring
    · have hb1 : 1 + (12 / 5) * τ < Real.exp ((12 / 5) * τ) :=
        h_exp_strict ((12 / 5) * τ) (by linarith)
      have hb2 : 1 + (3 / 5) * τ < Real.exp ((3 / 5) * τ) :=
        h_exp_strict ((3 / 5) * τ) (by linarith)
      have hb3 : 1 + (-(1 / 10) * τ) < Real.exp (-(1 / 10) * τ) :=
        h_exp_strict (-(1 / 10) * τ) (by linarith)
      have hb4 : 1 + (-(2 / 5) * τ) < Real.exp (-(2 / 5) * τ) :=
        h_exp_strict (-(2 / 5) * τ) (by linarith)
      have h_sum50 :
          (50 : ℝ) <
            Real.exp ((12 / 5) * τ) + 10 * Real.exp ((3 / 5) * τ) +
              24 * Real.exp (-(1 / 10) * τ) + 15 * Real.exp (-(2 / 5) * τ) := by
        linarith
      let E : ℝ := Real.exp (-(12 / 5) * τ)
      have hE_pos : 0 < (1 / 50 : ℝ) * E := by
        dsimp [E]
        positivity
      have he0 : Real.exp ((12 / 5) * τ) * E = 1 := by
        dsimp [E]
        rw [← Real.exp_add]
        have hz : (12 / 5) * τ + -(12 / 5) * τ = 0 := by ring
        rw [hz, Real.exp_zero]
      have he10 : Real.exp ((3 / 5) * τ) * E = Real.exp (-(9 / 5) * τ) := by
        dsimp [E]
        rw [← Real.exp_add]
        congr 1
        ring
      have he24 : Real.exp (-(1 / 10) * τ) * E = Real.exp (-(5 / 2) * τ) := by
        dsimp [E]
        rw [← Real.exp_add]
        congr 1
        ring
      have he15 : Real.exp (-(2 / 5) * τ) * E = Real.exp (-(14 / 5) * τ) := by
        dsimp [E]
        rw [← Real.exp_add]
        congr 1
        ring
      have h_mul_ineq := mul_lt_mul_of_pos_left h_sum50 hE_pos
      have h_expand :
          (1 / 50 : ℝ) * E *
            (Real.exp ((12 / 5) * τ) + 10 * Real.exp ((3 / 5) * τ) +
              24 * Real.exp (-(1 / 10) * τ) + 15 * Real.exp (-(2 / 5) * τ)) =
          (1 / 50 : ℝ) *
            (1 + 10 * Real.exp (-(9 / 5) * τ) + 24 * Real.exp (-(5 / 2) * τ) +
              15 * Real.exp (-(14 / 5) * τ)) := by
        calc (1 / 50 : ℝ) * E *
              (Real.exp ((12 / 5) * τ) + 10 * Real.exp ((3 / 5) * τ) +
                24 * Real.exp (-(1 / 10) * τ) + 15 * Real.exp (-(2 / 5) * τ))
            = (1 / 50 : ℝ) *
                (Real.exp ((12 / 5) * τ) * E + 10 * (Real.exp ((3 / 5) * τ) * E) +
                  24 * (Real.exp (-(1 / 10) * τ) * E) + 15 * (Real.exp (-(2 / 5) * τ) * E)) := by ring
          _ = (1 / 50 : ℝ) *
                (1 + 10 * Real.exp (-(9 / 5) * τ) + 24 * Real.exp (-(5 / 2) * τ) +
                  15 * Real.exp (-(14 / 5) * τ)) := by
                rw [he0, he10, he24, he15]
      have h_lhs50 : (1 / 50 : ℝ) * E * 50 = Real.exp (-(12 / 5) * τ) := by
        dsimp [E]
        ring
      linarith

/-- Milestone F24 Theorem 2:
Quadratic Menotti-Onofri alcove convexity (geodesic + all 10 SU(5) Weyl root log-Jacobians)
vs. Wilson cosine spinodal concavity along the regular SU(5) Cartan ray theta = alpha * (2,1,0,-1,-2). -/
theorem quadratic_alcove_convexity_vs_wilson_cosine_spinodal_concavity_4d :
    (∀ τ α : ℝ, 0 < τ →
      (2 * α) + α + 0 + (-α) + (-2 * α) = 0 ∧
      (2 * α) ^ 2 + α ^ 2 + (0 : ℝ) ^ 2 + (-α) ^ 2 + (-2 * α) ^ 2 = 10 * α ^ 2 ∧
      HasDerivAt (fun a : ℝ => (10 / τ) * a ^ 2) ((20 / τ) * α) α ∧
      HasDerivAt (fun a : ℝ => (20 / τ) * a) (20 / τ) α ∧
      0 < 20 / τ) ∧
    (∀ m α : ℝ, 0 < α → Real.sin (m * α / 2) ≠ 0 →
      HasDerivAt (fun a : ℝ => Real.log (Real.sin (m * a / 2)) - Real.log a)
        ((m / 2) * Real.cos (m * α / 2) / Real.sin (m * α / 2) - 1 / α) α ∧
      HasDerivAt (fun a : ℝ => (m / 2) * Real.cos (m * a / 2) / Real.sin (m * a / 2) - 1 / a)
        (1 / α ^ 2 - (m ^ 2 / 4) / Real.sin (m * α / 2) ^ 2) α) ∧
    (∀ β α : ℝ,
      HasDerivAt (fun a : ℝ => (2 * β / 5) * (2 - Real.cos a - Real.cos (2 * a)))
        ((2 * β / 5) * (Real.sin α + 2 * Real.sin (2 * α))) α ∧
      HasDerivAt (fun a : ℝ => (2 * β / 5) * (Real.sin a + 2 * Real.sin (2 * a)))
        ((2 * β / 5) * (Real.cos α + 4 * Real.cos (2 * α))) α) ∧
    (∀ β : ℝ, 0 < β →
      (2 * β / 5) * (Real.cos (Real.pi / 3) + 4 * Real.cos (2 * (Real.pi / 3))) = -(3 / 5) * β ∧
      (2 * β / 5) * (Real.cos (Real.pi / 3) + 4 * Real.cos (2 * (Real.pi / 3))) < 0) ∧
    (∀ τ : ℝ, 0 < τ → τ ≤ 1 →
      (20 / τ) + 10 * (1 / (Real.pi / 3) ^ 2) -
        (4 * ((1 ^ 2 / 4 : ℝ) / Real.sin (Real.pi / 6) ^ 2) +
         3 * ((2 ^ 2 / 4 : ℝ) / Real.sin (Real.pi / 3) ^ 2) +
         2 * ((3 ^ 2 / 4 : ℝ) / Real.sin (Real.pi / 2) ^ 2) +
         1 * ((4 ^ 2 / 4 : ℝ) / Real.sin (2 * Real.pi / 3) ^ 2)) =
      (20 / τ) + 90 / Real.pi ^ 2 - 107 / 6 ∧
      (13 / 6 : ℝ) < (20 / τ) + 90 / Real.pi ^ 2 - 107 / 6) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro τ α hτ
    have h_a2 : HasDerivAt (fun a : ℝ => a * a) (1 * α + α * 1) α :=
      (hasDerivAt_id α).mul (hasDerivAt_id α)
    have h_geo1 : HasDerivAt (fun a : ℝ => (10 / τ) * a ^ 2) ((20 / τ) * α) α := by
      have h_raw := h_a2.const_mul (10 / τ)
      have h_fn : (fun a : ℝ => (10 / τ) * (a * a)) = (fun a : ℝ => (10 / τ) * a ^ 2) := by
        funext a
        ring
      rw [h_fn] at h_raw
      convert h_raw using 1
      ring
    have h_geo2 : HasDerivAt (fun a : ℝ => (20 / τ) * a) (20 / τ) α := by
      simpa using (hasDerivAt_id α).const_mul (20 / τ)
    exact ⟨by ring, by ring, h_geo1, h_geo2, by positivity⟩
  · intro m α hα hsin
    have h_lin : HasDerivAt (fun a : ℝ => m * a / 2) (m / 2) α := by
      simpa [mul_one] using ((hasDerivAt_id α).const_mul m).div_const (2 : ℝ)
    have h_sin : HasDerivAt (fun a : ℝ => Real.sin (m * a / 2))
        ((m / 2) * Real.cos (m * α / 2)) α := by
      have h_raw := (Real.hasDerivAt_sin (m * α / 2)).comp α h_lin
      have h_fn : (Real.sin ∘ fun a : ℝ => m * a / 2) = (fun a : ℝ => Real.sin (m * a / 2)) := rfl
      rw [h_fn] at h_raw
      convert h_raw using 1
      ring
    have h_cos : HasDerivAt (fun a : ℝ => Real.cos (m * a / 2))
        (-(m / 2) * Real.sin (m * α / 2)) α := by
      have h_raw := (Real.hasDerivAt_cos (m * α / 2)).comp α h_lin
      have h_fn : (Real.cos ∘ fun a : ℝ => m * a / 2) = (fun a : ℝ => Real.cos (m * a / 2)) := rfl
      rw [h_fn] at h_raw
      convert h_raw using 1
      ring
    have h_log_sin : HasDerivAt (fun a : ℝ => Real.log (Real.sin (m * a / 2)))
        ((m / 2) * Real.cos (m * α / 2) / Real.sin (m * α / 2)) α := by
      have h_raw := (Real.hasDerivAt_log hsin).comp α h_sin
      have h_fn : (Real.log ∘ fun a : ℝ => Real.sin (m * a / 2)) =
          (fun a : ℝ => Real.log (Real.sin (m * a / 2))) := rfl
      rw [h_fn] at h_raw
      convert h_raw using 1
      simp only [inv_eq_one_div]
      ring
    have h_log_a : HasDerivAt Real.log (1 / α) α := by
      simpa only [inv_eq_one_div] using Real.hasDerivAt_log (ne_of_gt hα)
    refine ⟨h_log_sin.sub h_log_a, ?_⟩
    have h_num := h_cos.const_mul (m / 2)
    have h_quot := h_num.div h_sin hsin
    have h_inv := (hasDerivAt_const α (1 : ℝ)).div (hasDerivAt_id α) (ne_of_gt hα)
    have h_diff := h_quot.sub h_inv
    have h_top :
        ((m / 2) * (-(m / 2) * Real.sin (m * α / 2))) * Real.sin (m * α / 2) -
          ((m / 2) * Real.cos (m * α / 2)) * ((m / 2) * Real.cos (m * α / 2)) =
        -(m ^ 2 / 4) := by
      calc ((m / 2) * (-(m / 2) * Real.sin (m * α / 2))) * Real.sin (m * α / 2) -
            ((m / 2) * Real.cos (m * α / 2)) * ((m / 2) * Real.cos (m * α / 2))
          = -(m ^ 2 / 4) * (Real.cos (m * α / 2) ^ 2 + Real.sin (m * α / 2) ^ 2) := by ring
        _ = -(m ^ 2 / 4) * 1 := by rw [Real.cos_sq_add_sin_sq]
        _ = -(m ^ 2 / 4) := by ring
    refine h_diff.congr_deriv ?_
    simp only [id_eq, zero_mul, zero_sub, mul_one]
    have h_q :
        ((m / 2) * (-(m / 2) * Real.sin (m * α / 2)) * Real.sin (m * α / 2) -
          (m / 2) * Real.cos (m * α / 2) * ((m / 2) * Real.cos (m * α / 2))) /
          Real.sin (m * α / 2) ^ 2 =
        -(m ^ 2 / 4) / Real.sin (m * α / 2) ^ 2 := by
      rw [h_top]
    rw [h_q]
    ring
  · intro β α
    have h_2a : HasDerivAt (fun a : ℝ => 2 * a) 2 α := by
      simpa using (hasDerivAt_id α).const_mul (2 : ℝ)
    have h_cos2 : HasDerivAt (fun a : ℝ => Real.cos (2 * a)) (-2 * Real.sin (2 * α)) α := by
      have h_raw := (Real.hasDerivAt_cos (2 * α)).comp α h_2a
      have h_fn : (Real.cos ∘ fun a : ℝ => 2 * a) = (fun a : ℝ => Real.cos (2 * a)) := rfl
      rw [h_fn] at h_raw
      convert h_raw using 1
      ring
    have h_sin2 : HasDerivAt (fun a : ℝ => Real.sin (2 * a)) (2 * Real.cos (2 * α)) α := by
      have h_raw := (Real.hasDerivAt_sin (2 * α)).comp α h_2a
      have h_fn : (Real.sin ∘ fun a : ℝ => 2 * a) = (fun a : ℝ => Real.sin (2 * a)) := rfl
      rw [h_fn] at h_raw
      convert h_raw using 1
      ring
    have h_w1 := (((hasDerivAt_const α (2 : ℝ)).sub (Real.hasDerivAt_cos α)).sub h_cos2).const_mul (2 * β / 5)
    have h_w2 := ((Real.hasDerivAt_sin α).add (h_sin2.const_mul (2 : ℝ))).const_mul (2 * β / 5)
    refine ⟨?_, ?_⟩
    · convert h_w1 using 1
      ring
    · convert h_w2 using 1
      ring
  · intro β hβ
    have h_cos_2pi3 : Real.cos (2 * (Real.pi / 3)) = -1 / 2 := by
      have ha : 2 * (Real.pi / 3) = Real.pi - Real.pi / 3 := by ring
      rw [ha, Real.cos_sub, Real.cos_pi, Real.sin_pi, Real.cos_pi_div_three]
      ring
    have h_val :
        (2 * β / 5) * (Real.cos (Real.pi / 3) + 4 * Real.cos (2 * (Real.pi / 3))) = -(3 / 5) * β := by
      rw [Real.cos_pi_div_three, h_cos_2pi3]
      ring
    exact ⟨h_val, by linarith⟩
  · intro τ hτ_pos hτ_le
    have h_s3 : Real.sin (Real.pi / 3) ^ 2 = 3 / 4 := by
      have hcs := Real.cos_sq_add_sin_sq (Real.pi / 3)
      rw [Real.cos_pi_div_three] at hcs
      linarith
    have h_s6 : Real.sin (Real.pi / 6) ^ 2 = 1 / 4 := by
      have hcs := Real.cos_sq_add_sin_sq (Real.pi / 6)
      have hc2 := Real.cos_two_mul (Real.pi / 6)
      have ha : 2 * (Real.pi / 6) = Real.pi / 3 := by ring
      rw [ha, Real.cos_pi_div_three] at hc2
      linarith
    have h_s2 : Real.sin (Real.pi / 2) ^ 2 = 1 := by
      rw [Real.sin_pi_div_two]
      norm_num
    have h_s23 : Real.sin (2 * Real.pi / 3) ^ 2 = 3 / 4 := by
      have hcs := Real.cos_sq_add_sin_sq (2 * Real.pi / 3)
      have hc : Real.cos (2 * Real.pi / 3) = -1 / 2 := by
        have ha : 2 * Real.pi / 3 = Real.pi - Real.pi / 3 := by ring
        rw [ha, Real.cos_sub, Real.cos_pi, Real.sin_pi, Real.cos_pi_div_three]
        ring
      rw [hc] at hcs
      linarith
    have h_pi2_pos : 0 < Real.pi ^ 2 := sq_pos_of_pos Real.pi_pos
    have h_pi2_ne : Real.pi ^ 2 ≠ 0 := ne_of_gt h_pi2_pos
    have h_pi3_ne : (Real.pi / 3) ^ 2 ≠ 0 :=
      ne_of_gt (sq_pos_of_pos (by linarith [Real.pi_pos]))
    have h_pi_term : 10 * (1 / (Real.pi / 3) ^ 2) = 90 / Real.pi ^ 2 := by
      have h_lhs : (10 * (1 / (Real.pi / 3) ^ 2)) * Real.pi ^ 2 = 90 := by
        calc (10 * (1 / (Real.pi / 3) ^ 2)) * Real.pi ^ 2
            = 90 * ((Real.pi / 3) ^ 2 / (Real.pi / 3) ^ 2) := by ring
          _ = 90 * 1 := by rw [div_self h_pi3_ne]
          _ = 90 := by ring
      have h_rhs : (90 / Real.pi ^ 2) * Real.pi ^ 2 = 90 := by
        calc (90 / Real.pi ^ 2) * Real.pi ^ 2
            = 90 * (Real.pi ^ 2 / Real.pi ^ 2) := by ring
          _ = 90 * 1 := by rw [div_self h_pi2_ne]
          _ = 90 := by ring
      nlinarith
    have h_eval :
        (20 / τ) + 10 * (1 / (Real.pi / 3) ^ 2) -
          (4 * ((1 ^ 2 / 4 : ℝ) / Real.sin (Real.pi / 6) ^ 2) +
           3 * ((2 ^ 2 / 4 : ℝ) / Real.sin (Real.pi / 3) ^ 2) +
           2 * ((3 ^ 2 / 4 : ℝ) / Real.sin (Real.pi / 2) ^ 2) +
           1 * ((4 ^ 2 / 4 : ℝ) / Real.sin (2 * Real.pi / 3) ^ 2)) =
        (20 / τ) + 90 / Real.pi ^ 2 - 107 / 6 := by
      rw [h_pi_term, h_s6, h_s3, h_s2, h_s23]
      ring
    have h_tau_ne : τ ≠ 0 := ne_of_gt hτ_pos
    have h_tau_mul : (20 / τ) * τ = 20 := by
      calc (20 / τ) * τ
          = 20 * (τ / τ) := by ring
        _ = 20 * 1 := by rw [div_self h_tau_ne]
        _ = 20 := by ring
    have h_20_le : (20 : ℝ) ≤ 20 / τ := by
      have h_le_one := mul_le_mul_of_nonneg_left hτ_le (by positivity : (0 : ℝ) ≤ 20 / τ)
      linarith
    have h_90_pos : 0 < 90 / Real.pi ^ 2 := by positivity
    exact ⟨h_eval, by linarith⟩

/-- Milestone F24 Theorem 3:
Calculus 2-loop beta-function reparametrization invariance between Wilson coupling g^2
and Menotti-Onofri heat-kernel diffusion tau, pure-gluon paramagnetic/diamagnetic
anti-screening (4N - N/3 = 11N/3 > 0), and Symanzik tree-level 4-gluon O(a^2) improvement. -/
theorem two_loop_beta_reparametrization_invariance_and_gluon_antiscreening_4d :
    (∀ (g2 : ℝ → ℝ) (s b0 b1 c1 d2 : ℝ),
      HasDerivAt g2 (-2 * b0 * (g2 s) ^ 2 - 2 * b1 * (g2 s) ^ 3) s →
      let τ : ℝ → ℝ := fun u => g2 u + c1 * (g2 u) ^ 2 + d2 * (g2 u) ^ 3
      HasDerivAt τ
        ((1 + 2 * c1 * g2 s + 3 * d2 * (g2 s) ^ 2) *
          (-2 * b0 * (g2 s) ^ 2 - 2 * b1 * (g2 s) ^ 3)) s ∧
      ((1 + 2 * c1 * g2 s + 3 * d2 * (g2 s) ^ 2) *
        (-2 * b0 * (g2 s) ^ 2 - 2 * b1 * (g2 s) ^ 3)) -
        (-2 * b0 * (τ s) ^ 2 - 2 * b1 * (τ s) ^ 3) =
      (g2 s) ^ 4 *
        ((2 * b0 * (c1 ^ 2 - d2) + 2 * b1 * c1) +
         (4 * b0 * c1 * d2 + 6 * b1 * c1 ^ 2) * g2 s +
         (2 * b0 * d2 ^ 2 + 2 * b1 * (c1 ^ 3 + 6 * c1 * d2)) * (g2 s) ^ 2 +
         (6 * b1 * (c1 ^ 2 * d2 + d2 ^ 2)) * (g2 s) ^ 3 +
         (6 * b1 * c1 * d2 ^ 2) * (g2 s) ^ 4 +
         (2 * b1 * d2 ^ 3) * (g2 s) ^ 5)) ∧
    (∀ τ c1 c2 : ℝ, τ ≠ 0 → 1 - c1 * τ - c2 * τ ^ 2 ≠ 0 →
      let gw2 : ℝ := τ / (1 - c1 * τ - c2 * τ ^ 2)
      gw2 ≠ 0 ∧
      1 / gw2 = 1 / τ - c1 - c2 * τ ∧
      gw2 - (τ + c1 * τ ^ 2 + (c1 ^ 2 + c2) * τ ^ 3) =
        τ ^ 4 * ((c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) /
          (1 - c1 * τ - c2 * τ ^ 2))) ∧
    (∀ N : ℝ, 2 ≤ N →
      4 * N - (1 / 3 : ℝ) * N = (11 / 3 : ℝ) * N ∧
      0 < (11 * N) / (48 * Real.pi ^ 2) ∧
      0 < (34 * N ^ 2) / (3 * (4 * Real.pi) ^ 4) ∧
      (∀ c1 : ℝ, 0 < Real.exp (c1 / (2 * ((11 * N) / (48 * Real.pi ^ 2)))))) ∧
    ((11 * (5 : ℝ)) / (48 * Real.pi ^ 2) = 55 / (48 * Real.pi ^ 2) ∧
     (34 * (5 : ℝ) ^ 2) / (3 * (4 * Real.pi) ^ 4) = 850 / (3 * (4 * Real.pi) ^ 4) ∧
     ∀ τ a f : ℝ, τ ≠ 0 →
       ((2 / τ) * ((1 / 2 : ℝ) * a ^ 4 * f ^ 2 - (1 / 24 : ℝ) * a ^ 8 * f ^ 4) =
         (1 / τ) * a ^ 4 * f ^ 2 - (1 / (12 * τ)) * a ^ 8 * f ^ 4) ∧
       ((1 / τ) * (a ^ 2 * f) ^ 2 - (1 / τ) * a ^ 4 * f ^ 2 = 0)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro g2 s b0 b1 c1 d2 hg τ
    have hg2 := hg.mul hg
    have hg3 := hg2.mul hg
    have h_raw := (hg.add (hg2.const_mul c1)).add (hg3.const_mul d2)
    refine ⟨?_, ?_⟩
    · convert h_raw using 1
      · funext u; dsimp [τ]; ring
      · simp only [Pi.mul_apply]; ring
    · dsimp [τ]
      ring
  · intro τ c1 c2 hτ h_den gw2
    have h_gw_mul : gw2 * (1 - c1 * τ - c2 * τ ^ 2) = τ := by
      dsimp [gw2]
      calc (τ / (1 - c1 * τ - c2 * τ ^ 2)) * (1 - c1 * τ - c2 * τ ^ 2)
          = τ * ((1 - c1 * τ - c2 * τ ^ 2) / (1 - c1 * τ - c2 * τ ^ 2)) := by ring
        _ = τ * 1 := by rw [div_self h_den]
        _ = τ := by ring
    have h_gw_ne : gw2 ≠ 0 := by
      intro h0
      rw [h0, zero_mul] at h_gw_mul
      exact hτ h_gw_mul.symm
    have h_inv_eq : 1 / gw2 = 1 / τ - c1 - c2 * τ := by
      have h_lhs : (1 / gw2) * (gw2 * τ) = τ := by
        calc (1 / gw2) * (gw2 * τ)
            = τ * (gw2 / gw2) := by ring
          _ = τ * 1 := by rw [div_self h_gw_ne]
          _ = τ := by ring
      have h_rhs : (1 / τ - c1 - c2 * τ) * (gw2 * τ) = τ := by
        calc (1 / τ - c1 - c2 * τ) * (gw2 * τ)
            = gw2 * (τ / τ) - gw2 * (c1 * τ + c2 * τ ^ 2) := by ring
          _ = gw2 * 1 - gw2 * (c1 * τ + c2 * τ ^ 2) := by rw [div_self hτ]
          _ = gw2 * (1 - c1 * τ - c2 * τ ^ 2) := by ring
          _ = τ := h_gw_mul
      have h_diff_zero : ((1 / gw2) - (1 / τ - c1 - c2 * τ)) * (gw2 * τ) = 0 := by
        linarith
      rcases mul_eq_zero.mp h_diff_zero with h_eq0 | h_prod0
      · linarith
      · exact False.elim ((mul_ne_zero h_gw_ne hτ) h_prod0)
    have h_rem_eq :
        gw2 - (τ + c1 * τ ^ 2 + (c1 ^ 2 + c2) * τ ^ 3) =
          τ ^ 4 * ((c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) /
            (1 - c1 * τ - c2 * τ ^ 2)) := by
      let D : ℝ := 1 - c1 * τ - c2 * τ ^ 2
      have hD_ne : D ≠ 0 := h_den
      have h1 : (gw2 - (τ + c1 * τ ^ 2 + (c1 ^ 2 + c2) * τ ^ 3)) * D =
          τ ^ 4 * (c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) := by
        calc (gw2 - (τ + c1 * τ ^ 2 + (c1 ^ 2 + c2) * τ ^ 3)) * D
            = gw2 * (1 - c1 * τ - c2 * τ ^ 2) -
                (τ + c1 * τ ^ 2 + (c1 ^ 2 + c2) * τ ^ 3) * (1 - c1 * τ - c2 * τ ^ 2) := by
              dsimp [D]; ring
          _ = τ - (τ + c1 * τ ^ 2 + (c1 ^ 2 + c2) * τ ^ 3) * (1 - c1 * τ - c2 * τ ^ 2) := by
              rw [h_gw_mul]
          _ = τ ^ 4 * (c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) := by ring
      have h2 :
          (τ ^ 4 * ((c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) / D)) * D =
            τ ^ 4 * (c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) := by
        calc (τ ^ 4 * ((c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) / D)) * D
            = τ ^ 4 * (c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) * (D / D) := by ring
          _ = τ ^ 4 * (c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) * 1 := by rw [div_self hD_ne]
          _ = τ ^ 4 * (c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) := by ring
      have h_sub0 :
          ((gw2 - (τ + c1 * τ ^ 2 + (c1 ^ 2 + c2) * τ ^ 3)) -
            (τ ^ 4 * ((c1 * (c1 ^ 2 + 2 * c2) + c2 * (c1 ^ 2 + c2) * τ) / D))) * D = 0 := by
        linarith
      rcases mul_eq_zero.mp h_sub0 with h_ok | h_bad
      · dsimp [D] at h_ok
        linarith
      · exact False.elim (hD_ne h_bad)
    exact ⟨h_gw_ne, h_inv_eq, h_rem_eq⟩
  · intro N hN
    have hpi : 0 < Real.pi := Real.pi_pos
    refine ⟨by ring, by positivity, by positivity, fun _ => Real.exp_pos _⟩
  · refine ⟨by ring, by ring, ?_⟩
    intro τ a f _
    refine ⟨?_, by ring⟩
    calc (2 / τ) * ((1 / 2 : ℝ) * a ^ 4 * f ^ 2 - (1 / 24 : ℝ) * a ^ 8 * f ^ 4)
        = (1 / τ) * a ^ 4 * f ^ 2 - ((1 / 12 : ℝ) * (1 / τ)) * a ^ 8 * f ^ 4 := by ring
      _ = (1 / τ) * a ^ 4 * f ^ 2 - (1 / (12 * τ)) * a ^ 8 * f ^ 4 := by
          rw [div_mul_div_comm, one_mul]

/-- Milestone F24 Theorem 4:
24-gluon su(5) adjoint representation: universal 5 (x) 5_bar = 1 (+) 24 orthogonal Frobenius
split, concrete 3-gluon non-Abelian vertex [H12, X12] = i Y12 != 0 & SU(3) c SU(5) block split,
Elitzur 1-gluon erasure vs. gauge-invariant 2-gluon glueball positivity, and 24-gluon equipartition 12. -/
theorem su5_twenty_four_gluon_root_cartan_algebra_elitzur_and_equipartition_4d :
    let H12 : Matrix (Fin 5) (Fin 5) ℂ := Matrix.of fun i j =>
      if i = 0 ∧ j = 0 then ⟨1 / 2, 0⟩
      else if i = 1 ∧ j = 1 then ⟨-1 / 2, 0⟩
      else 0
    let X12 : Matrix (Fin 5) (Fin 5) ℂ := Matrix.of fun i j =>
      if (i = 0 ∧ j = 1) ∨ (i = 1 ∧ j = 0) then ⟨1 / 2, 0⟩ else 0
    let Y12 : Matrix (Fin 5) (Fin 5) ℂ := Matrix.of fun i j =>
      if i = 0 ∧ j = 1 then ⟨0, -1 / 2⟩
      else if i = 1 ∧ j = 0 then ⟨0, 1 / 2⟩
      else 0
    let H24 : Matrix (Fin 5) (Fin 5) ℂ := Matrix.of fun i j =>
      if (i = 0 ∧ j = 0) ∨ (i = 1 ∧ j = 1) ∨ (i = 2 ∧ j = 2) then 2
      else if (i = 3 ∧ j = 3) ∨ (i = 4 ∧ j = 4) then -3
      else 0
    let X14 : Matrix (Fin 5) (Fin 5) ℂ := Matrix.of fun i j =>
      if (i = 0 ∧ j = 3) ∨ (i = 3 ∧ j = 0) then ⟨1 / 2, 0⟩ else 0
    ((H12.conjTranspose = H12 ∧ Matrix.trace H12 = 0) ∧
     (X12.conjTranspose = X12 ∧ Matrix.trace X12 = 0) ∧
     (Y12.conjTranspose = Y12 ∧ Matrix.trace Y12 = 0) ∧
     (H24.conjTranspose = H24 ∧ Matrix.trace H24 = 0) ∧
     (H12 * X12 - X12 * H12 = Complex.I • Y12 ∧
      X12 * Y12 - Y12 * X12 = Complex.I • H12 ∧
      H12 * X12 - X12 * H12 ≠ 0) ∧
     (H24 * X12 - X12 * H24 = 0 ∧ H24 * X14 - X14 * H24 ≠ 0)) ∧
    (∀ M : Matrix (Fin 5) (Fin 5) ℂ,
      let tr5 : ℂ := ⟨(Matrix.trace M).re / 5, (Matrix.trace M).im / 5⟩
      let M24 : Matrix (Fin 5) (Fin 5) ℂ := Matrix.of fun i j => M i j - if i = j then tr5 else 0
      Matrix.trace M24 = 0 ∧
      (∑ i : Fin 5, ∑ j : Fin 5, Complex.normSq (M i j)) =
        (1 / 5 : ℝ) * Complex.normSq (Matrix.trace M) +
          (∑ i : Fin 5, ∑ j : Fin 5, Complex.normSq (M24 i j))) ∧
    (∀ (G U : Matrix (Fin 5) (Fin 5) ℂ) (c : ℂ),
      G.conjTranspose = G →
      Matrix.trace G = 0 →
      U.conjTranspose * U = 1 →
      (∃ i₀ j₀ : Fin 5, G i₀ j₀ ≠ 0) →
      Matrix.trace (G * (c • (1 : Matrix (Fin 5) (Fin 5) ℂ))) = 0 ∧
      Matrix.trace (U * G * U.conjTranspose) = 0 ∧
      Matrix.trace ((U * G * U.conjTranspose) * (U * G * U.conjTranspose)) =
        Matrix.trace (G * G) ∧
      0 < (Matrix.trace (G * G)).re) ∧
    (((5 : ℤ) ^ 2 - 1 = 24 ∧ (4 : ℤ) + 5 * 4 = 24 ∧ (8 : ℤ) + 3 + 1 + 12 = 24) ∧
     (1 / 50 : ℝ) * (1 * 0 + 10 * (9 / 5) + 24 * (5 / 2) + 15 * (14 / 5)) = 12 / 5 ∧
     (100 / (2 * 50) : ℝ) *
       (1 * (12 / 5) ^ 2 + 10 * (3 / 5) ^ 2 + 24 * (-1 / 10) ^ 2 + 15 * (-2 / 5) ^ 2) =
     ((5 : ℝ) ^ 2 - 1) / 2) := by
  intro H12 X12 Y12 H24 X14
  refine ⟨⟨?_, ?_, ?_, ?_, ⟨?_, ?_, ?_⟩, ⟨?_, ?_⟩⟩, ?_, ?_, ⟨⟨by norm_num, by norm_num, by norm_num⟩,
    by norm_num, by norm_num⟩⟩
  · refine ⟨?_, ?_⟩
    · ext i j
      fin_cases i <;> fin_cases j <;> (apply Complex.ext <;> simp [H12, Matrix.conjTranspose_apply])
    · apply Complex.ext <;>
        simp [H12, Matrix.trace, Matrix.diag, Fin.sum_univ_succ, Fin.sum_univ_zero] <;> norm_num
  · refine ⟨?_, ?_⟩
    · ext i j
      fin_cases i <;> fin_cases j <;> (apply Complex.ext <;> simp [X12, Matrix.conjTranspose_apply])
    · apply Complex.ext <;>
        simp [X12, Matrix.trace, Matrix.diag, Fin.sum_univ_succ, Fin.sum_univ_zero]
  · refine ⟨?_, ?_⟩
    · ext i j
      fin_cases i <;> fin_cases j <;> (apply Complex.ext <;> (simp [Y12, Matrix.conjTranspose_apply]; try ring; try norm_num))
    · apply Complex.ext <;>
        simp [Y12, Matrix.trace, Matrix.diag, Fin.sum_univ_succ, Fin.sum_univ_zero]
  · refine ⟨?_, ?_⟩
    · ext i j
      fin_cases i <;> fin_cases j <;> (apply Complex.ext <;> simp [H24, Matrix.conjTranspose_apply])
    · apply Complex.ext <;>
        simp [H24, Matrix.trace, Matrix.diag, Fin.sum_univ_succ, Fin.sum_univ_zero] <;> norm_num
  · ext i j
    fin_cases i <;> fin_cases j <;>
      (apply Complex.ext <;>
        simp [H12, X12, Y12, Matrix.mul_apply, Matrix.smul_apply,
          Fin.sum_univ_succ, Fin.sum_univ_zero] <;> norm_num)
  · ext i j
    fin_cases i <;> fin_cases j <;>
      (apply Complex.ext <;>
        simp [H12, X12, Y12, Matrix.mul_apply, Matrix.smul_apply,
          Fin.sum_univ_succ, Fin.sum_univ_zero] <;> norm_num)
  · intro h_zero
    have h01 := congrArg (fun M => (M 0 1).re) h_zero
    simp [H12, X12, Matrix.mul_apply, Fin.sum_univ_succ, Fin.sum_univ_zero] at h01
    norm_num at h01
  · ext i j
    fin_cases i <;> fin_cases j <;>
      (apply Complex.ext <;>
        simp [H24, X12, Matrix.mul_apply, Fin.sum_univ_succ, Fin.sum_univ_zero] <;> norm_num)
  · intro h_zero
    have h03 := congrArg (fun M => (M 0 3).re) h_zero
    simp [H24, X14, Matrix.mul_apply, Fin.sum_univ_succ, Fin.sum_univ_zero] at h03
    norm_num at h03
  · intro M tr5 M24
    refine ⟨?_, ?_⟩
    · apply Complex.ext <;>
        simp [M24, tr5, Matrix.trace, Matrix.diag, Fin.sum_univ_succ, Fin.sum_univ_zero] <;>
        ring
    · simp [M24, tr5, Matrix.trace, Matrix.diag, Complex.normSq_apply,
        Fin.sum_univ_succ, Fin.sum_univ_zero]
      ring
  · intro G U c hG_herm hG_tr hU_unit ⟨i₀, j₀, h_nz⟩
    have h_singlet : Matrix.trace (G * (c • (1 : Matrix (Fin 5) (Fin 5) ℂ))) = 0 := by
      have htr_exp : G 0 0 + (G 1 1 + (G 2 2 + (G 3 3 + G 4 4))) = 0 := by
        simpa [Matrix.trace, Matrix.diag, Fin.sum_univ_succ, Fin.sum_univ_zero] using hG_tr
      simp [Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.smul_apply, Matrix.one_apply,
        Fin.sum_univ_succ, Fin.sum_univ_zero]
      calc G 0 0 * c + (G 1 1 * c + (G 2 2 * c + (G 3 3 * c + G 4 4 * c)))
          = (G 0 0 + (G 1 1 + (G 2 2 + (G 3 3 + G 4 4)))) * c := by ring
        _ = 0 * c := by rw [htr_exp]
        _ = 0 := by ring
    have h_conj_tr : Matrix.trace (U * G * U.conjTranspose) = 0 := by
      rw [Matrix.trace_mul_comm (U * G) U.conjTranspose, ← Matrix.mul_assoc,
        hU_unit, Matrix.one_mul, hG_tr]
    have h_conj_sq :
        Matrix.trace ((U * G * U.conjTranspose) * (U * G * U.conjTranspose)) =
          Matrix.trace (G * G) := by
      have h_mid :
          (U * G * U.conjTranspose) * (U * G * U.conjTranspose) = U * (G * G) * U.conjTranspose := by
        calc (U * G * U.conjTranspose) * (U * G * U.conjTranspose)
            = U * G * (U.conjTranspose * U) * G * U.conjTranspose := by
                simp only [Matrix.mul_assoc]
          _ = U * G * 1 * G * U.conjTranspose := by rw [hU_unit]
          _ = U * (G * G) * U.conjTranspose := by
                simp only [Matrix.mul_one, Matrix.mul_assoc]
      rw [h_mid, Matrix.trace_mul_comm (U * (G * G)) U.conjTranspose,
        ← Matrix.mul_assoc, hU_unit, Matrix.one_mul]
    have h_entry : ∀ i j : Fin 5, (G i j * G j i).re = Complex.normSq (G i j) := by
      intro i j
      have hij : (G.conjTranspose j i).re = (G j i).re ∧ (G.conjTranspose j i).im = (G j i).im := by
        rw [hG_herm]
        exact ⟨rfl, rfl⟩
      simp [Matrix.conjTranspose_apply] at hij
      simp [Complex.normSq_apply, ← hij.1, ← hij.2]
    have h_tr_frob :
        (Matrix.trace (G * G)).re = ∑ i : Fin 5, ∑ j : Fin 5, Complex.normSq (G i j) := by
      simp [Matrix.trace, Matrix.diag, Matrix.mul_apply, Fin.sum_univ_succ, Fin.sum_univ_zero, h_entry]
    have h_le1 : Complex.normSq (G i₀ j₀) ≤ ∑ j : Fin 5, Complex.normSq (G i₀ j) :=
      Finset.single_le_sum (fun j _ => Complex.normSq_nonneg (G i₀ j)) (Finset.mem_univ j₀)
    have h_le2 :
        (∑ j : Fin 5, Complex.normSq (G i₀ j)) ≤
          ∑ i : Fin 5, ∑ j : Fin 5, Complex.normSq (G i j) :=
      Finset.single_le_sum
        (fun i _ => Finset.sum_nonneg fun j _ => Complex.normSq_nonneg (G i j))
        (Finset.mem_univ i₀)
    have h_pos0 : 0 < Complex.normSq (G i₀ j₀) := Complex.normSq_pos.mpr h_nz
    exact ⟨h_singlet, h_conj_tr, h_conj_sq, by linarith⟩

/-- Milestone F24 Theorem 5 (Capstone):
Unifies SU(5) Casimir heat-kernel character positivity, quadratic alcove convexity vs. Wilson
cosine spinodal concavity, 2-loop RG reparametrization invariance, and 24-gluon root-Cartan
& glueball mechanics with `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f24_heat_kernel_convexity_two_loop_rg_and_gluon_capstone_4d
    (h_lock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    WitnessBoundSUN3Tier2HorizonLock true false false ∧
    ((5 : ℤ) ^ 2 - 1 = 24 ∧
     (100 / (2 * 50) : ℝ) *
       (1 * (12 / 5) ^ 2 + 10 * (3 / 5) ^ 2 + 24 * (-1 / 10) ^ 2 + 15 * (-2 / 5) ^ 2) = 12) ∧
    (∀ β : ℝ, 0 < β →
      (2 * β / 5) * (Real.cos (Real.pi / 3) + 4 * Real.cos (2 * (Real.pi / 3))) < 0) ∧
    (∀ τ : ℝ, 0 < τ → τ ≤ 1 →
      (13 / 6 : ℝ) < (20 / τ) + 90 / Real.pi ^ 2 - 107 / 6) ∧
    (0 < (55 : ℝ) / (48 * Real.pi ^ 2) ∧ 0 < (850 : ℝ) / (3 * (4 * Real.pi) ^ 4)) := by
  have h2 := quadratic_alcove_convexity_vs_wilson_cosine_spinodal_concavity_4d
  have hpi : 0 < Real.pi := Real.pi_pos
  refine ⟨h_lock, ⟨by norm_num, by norm_num⟩, ?_, ?_, ⟨by positivity, by positivity⟩⟩
  · intro β hβ
    exact (h2.2.2.2.1 β hβ).2
  · intro τ hτ1 hτ2
    exact (h2.2.2.2.2 τ hτ1 hτ2).2

end YangMillsBlueprint.PhysicalMechanism
