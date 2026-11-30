/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM318_PoincareMilnorRicciVarianceControlJetToHadronFreezeOutAndSO4RotationalInvarianceCert

/-!
# YM319: Feynman-Stuckelberg Forward-Electron / Backward-Positron Wheel, Centrifugal-Confining Virial Equilibrium, and Closed-Loop Reverse-Entropy Recirculation

Formalizes:
1. `ym319_feynman_stueckelberg_forward_electron_backward_positron_closed_wheel`:
   `(+q)*(+dt) = (-q)*(-dt)`, doubled loop current `2*(q*dt)`, timeless 4D loop closure
   `dt + (-dt) = 0`, `omega + (-omega) = 0`, and positive 3D rotational rest-mass energy
   `m * omega^2 * R^2 > 0`.
2. `ym319_feynman_wheel_centrifugal_outward_force_balances_confining_tension`:
   Virial balance `L_spin^2 = 2 * M * sigma_rim * R_eq^4`, exact quadratic completion
   `feynmanWheelEnergy L_spin M sigma_rim R - feynmanWheelEnergy L_spin M sigma_rim R_eq = (sigma_rim * (R^2 - R_eq^2)^2) / R^2 >= 0`,
   strict global minimum at `R_eq`, and centrifugal anti-annihilation barrier for `0 < R <= eps`.
3. `ym319_closed_wheel_reverse_entropy_recirculation_and_weyl_entropic_pull`:
   Time-reversed cycle entropy cancellation `Delta_S_fwd + (-Delta_S_fwd) = 0`, monotonic polar shear
   contraction `0 <= Delta_0 * exp (-2 * Gamma_0 * t) <= Delta_0`, and Weyl Jacobian entropic pull
   `S_ent = 3 * ln 3` locking `w ∈ [1/3, 1]`, `p_w ∈ [5844 / 15625, 52 / 81]`, and
   `8 * |chi_8| <= 80 / 81 < 1`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Total mechanical + gauge energy `L_spin^2 / (2 * M * R^2) + sigma_rim * R^2` of a spinning
    4D Feynman wheel with angular momentum `L_spin`, mass scale `M`, and confining tension `sigma_rim`. -/
noncomputable def feynmanWheelEnergy (L_spin M sigma_rim R : ℝ) : ℝ :=
  (L_spin ^ 2) / (2 * M * (R ^ 2)) + sigma_rim * (R ^ 2)

/--
**Theorem 1 (`YM319` Feynman-Stuckelberg Forward-Electron / Backward-Positron Closed Wheel Identity):**
Proves directed current reinforcement `q * dt = (-q) * (-dt)`, `q * dt + (-q) * (-dt) = 2 * (q * dt)`,
timeless 4D closure `dt + (-dt) = 0`, `omega + (-omega) = 0`, and constructive 3D energy `m * omega^2 * R^2 > 0`.
-/
theorem ym319_feynman_stueckelberg_forward_electron_backward_positron_closed_wheel
    (q dt m omega R : ℝ)
    (hm_pos : 0 < m)
    (homega_ne : omega ≠ 0)
    (hR_ne : R ≠ 0) :
    (q * dt = (-q) * (-dt) ∧
     q * dt + (-q) * (-dt) = 2 * (q * dt)) ∧
    (dt + (-dt) = 0 ∧
     omega + (-omega) = 0) ∧
    ((1 / 2 : ℝ) * m * ((omega * R) ^ 2) + (1 / 2 : ℝ) * m * (((-omega) * R) ^ 2) =
      m * (omega ^ 2) * (R ^ 2) ∧
     0 < m * (omega ^ 2) * (R ^ 2)) := by
  have homega2_pos : 0 < omega ^ 2 := sq_pos_of_ne_zero homega_ne
  have hR2_pos : 0 < R ^ 2 := sq_pos_of_ne_zero hR_ne
  refine ⟨⟨by ring, by ring⟩, ⟨by ring, by ring⟩, ⟨by ring, by positivity⟩⟩

/--
**Theorem 2 (`YM319` Feynman Wheel Centrifugal Outward Force Balances Confining Rim Tension):**
Proves exact virial force cancellation `(L_spin^2) / (M * R_eq^3) - 2 * sigma_rim * R_eq = 0`,
exact quadratic completion `(sigma_rim * (R^2 - R_eq^2)^2) / R^2 >= 0`, strict minimum for `R^2 != R_eq^2`,
and centrifugal barrier `(L_spin^2) / (2 * M * eps^2) <= feynmanWheelEnergy L_spin M sigma_rim R` for `0 < R <= eps`.
-/
theorem ym319_feynman_wheel_centrifugal_outward_force_balances_confining_tension
    (L_spin M sigma_rim R_eq R eps : ℝ)
    (hM_pos : 0 < M)
    (hsigma_pos : 0 < sigma_rim)
    (hReq_pos : 0 < R_eq)
    (hR_pos : 0 < R)
    (h_virial : L_spin ^ 2 = 2 * M * sigma_rim * (R_eq ^ 4))
    (_heps_pos : 0 < eps)
    (hR_le_eps : R ≤ eps) :
    ((L_spin ^ 2) / (M * (R_eq ^ 3)) - 2 * sigma_rim * R_eq = 0) ∧
    (feynmanWheelEnergy L_spin M sigma_rim R_eq = 2 * sigma_rim * (R_eq ^ 2) ∧
     0 < feynmanWheelEnergy L_spin M sigma_rim R_eq ∧
     feynmanWheelEnergy L_spin M sigma_rim R - feynmanWheelEnergy L_spin M sigma_rim R_eq =
      (sigma_rim * ((R ^ 2 - R_eq ^ 2) ^ 2)) / (R ^ 2) ∧
     feynmanWheelEnergy L_spin M sigma_rim R_eq ≤ feynmanWheelEnergy L_spin M sigma_rim R) ∧
    ((R ^ 2 ≠ R_eq ^ 2 →
      feynmanWheelEnergy L_spin M sigma_rim R_eq < feynmanWheelEnergy L_spin M sigma_rim R) ∧
     (L_spin ^ 2) / (2 * M * (eps ^ 2)) ≤ feynmanWheelEnergy L_spin M sigma_rim R) := by
  have hM_ne : M ≠ 0 := ne_of_gt hM_pos
  have hReq2_ne : R_eq ^ 2 ≠ 0 := ne_of_gt (sq_pos_of_pos hReq_pos)
  have hReq3_ne : R_eq ^ 3 ≠ 0 := ne_of_gt (pow_pos hReq_pos 3)
  have hR2_pos : 0 < R ^ 2 := sq_pos_of_pos hR_pos
  have hR2_ne : R ^ 2 ≠ 0 := ne_of_gt hR2_pos
  have h_force : (L_spin ^ 2) / (M * (R_eq ^ 3)) - 2 * sigma_rim * R_eq = 0 := by
    rw [h_virial]
    field_simp [hM_ne, hReq3_ne]
    ring
  have h_eq_eval : feynmanWheelEnergy L_spin M sigma_rim R_eq = 2 * sigma_rim * (R_eq ^ 2) := by
    dsimp [feynmanWheelEnergy]
    rw [h_virial]
    field_simp [hM_ne, hReq2_ne]
    ring
  have h_diff_id :
      feynmanWheelEnergy L_spin M sigma_rim R - feynmanWheelEnergy L_spin M sigma_rim R_eq =
        (sigma_rim * ((R ^ 2 - R_eq ^ 2) ^ 2)) / (R ^ 2) := by
    rw [h_eq_eval]
    dsimp [feynmanWheelEnergy]
    rw [h_virial]
    field_simp [hM_ne, hR2_ne]
    ring
  have h_nonneg_rhs : 0 ≤ (sigma_rim * ((R ^ 2 - R_eq ^ 2) ^ 2)) / (R ^ 2) := by positivity
  refine ⟨h_force,
    ⟨h_eq_eval, by rw [h_eq_eval]; positivity, h_diff_id, by linarith [h_diff_id, h_nonneg_rhs]⟩,
    ⟨?_, ?_⟩⟩
  · intro h_ne
    have h_sub_ne : R ^ 2 - R_eq ^ 2 ≠ 0 := sub_ne_zero.mpr h_ne
    have h_sq_pos : 0 < (R ^ 2 - R_eq ^ 2) ^ 2 := sq_pos_of_ne_zero h_sub_ne
    have h_pos_rhs : 0 < (sigma_rim * ((R ^ 2 - R_eq ^ 2) ^ 2)) / (R ^ 2) := by positivity
    linarith [h_diff_id, h_pos_rhs]
  · dsimp [feynmanWheelEnergy]
    have h_R2_le_eps2 : R ^ 2 ≤ eps ^ 2 := pow_le_pow_left₀ (le_of_lt hR_pos) hR_le_eps 2
    have h_denom_le : 2 * M * (R ^ 2) ≤ 2 * M * (eps ^ 2) :=
      mul_le_mul_of_nonneg_left h_R2_le_eps2 (by positivity)
    have hL2_nonneg : 0 ≤ L_spin ^ 2 := sq_nonneg L_spin
    have h_div_le :
        (L_spin ^ 2) / (2 * M * (eps ^ 2)) ≤ (L_spin ^ 2) / (2 * M * (R ^ 2)) :=
      div_le_div_of_nonneg_left hL2_nonneg (by positivity) h_denom_le
    have h_rim_pos : 0 < sigma_rim * (R ^ 2) := mul_pos hsigma_pos hR2_pos
    linarith

/--
**Theorem 3 (`YM319` Closed-Wheel Reverse-Entropy Recirculation & Weyl Entropic Pull):**
Proves `Delta_S_fwd + (-Delta_S_fwd) = 0`, `0 <= Delta_0 * Real.exp (-2 * Gamma_0 * t) <= Delta_0`,
and Weyl entropic pull `S_ent = 3 * Real.log 3` locking `w ∈ [1 / 3, 1]`, `p_w ∈ [5844 / 15625, 52 / 81]`,
`u_0 <= 625 / 4096`, and `8 * |chi_8| <= 80 / 81`.
-/
theorem ym319_closed_wheel_reverse_entropy_recirculation_and_weyl_entropic_pull
    (Delta_S_fwd Delta_0 Gamma_0 t S_twist : ℝ)
    (hDelta0 : 0 ≤ Delta_0)
    (hGamma0 : 0 ≤ Gamma_0)
    (ht : 0 ≤ t)
    (hS_low : 3 * Real.log 3 ≤ S_twist)
    (hS_high : S_twist ≤ 4 * Real.log 3) :
    let S_ent := 3 * Real.log 3
    let w := vortexFreeEnergyFugacity S_twist S_ent
    let p_w := (2 / 3 : ℝ) * (1 - (1 - 6 * (w ^ 2) / ((1 + 2 * w) ^ 2)) ^ 3)
    (Delta_S_fwd + (-Delta_S_fwd) = 0 ∧
     0 ≤ Delta_0 * Real.exp (-2 * Gamma_0 * t) ∧
     Delta_0 * Real.exp (-2 * Gamma_0 * t) ≤ Delta_0) ∧
    (0 < S_ent ∧
     S_twist - S_ent < S_twist ∧
     0 ≤ S_twist - S_ent ∧
     S_twist - S_ent ≤ Real.log 3) ∧
    ((1 : ℝ) / 3 ≤ w ∧
     w ≤ 1 ∧
     (5844 : ℝ) / 15625 ≤ p_w ∧
     p_w ≤ 52 / 81 ∧
     (pontryaginMeanFundamentalChar p_w) ^ 4 ≤ 625 / 4096 ∧
     8 * |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| ≤ 80 / 81) := by
  intro S_ent w p_w
  have h_exp_pos : 0 ≤ Real.exp (-2 * Gamma_0 * t) := le_of_lt (Real.exp_pos _)
  have h_exp_le1 : Real.exp (-2 * Gamma_0 * t) ≤ 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    nlinarith
  have h_shear_le : Delta_0 * Real.exp (-2 * Gamma_0 * t) ≤ Delta_0 := by
    have h_m := mul_le_mul_of_nonneg_left h_exp_le1 hDelta0
    linarith
  have h_log3_pos : 0 < Real.log 3 := Real.log_pos (by norm_num)
  have h_Sent_pos : 0 < S_ent := by dsimp [S_ent]; linarith
  have h_diff_nonneg : 0 ≤ S_twist - S_ent := by dsimp [S_ent]; linarith
  have h_diff_le : S_twist - S_ent ≤ Real.log 3 := by dsimp [S_ent]; linarith
  have h306 :=
    ym306_weyl_entropy_vortex_free_energy_balance_locks_boltzmann_fugacity_window
      S_twist S_ent h_diff_nonneg h_diff_le
  have hpw_low : (5844 : ℝ) / 15625 ≤ p_w := h306.2.1
  have hpw_high : p_w ≤ 52 / 81 := h306.2.2.1
  have hu0_le : (pontryaginMeanFundamentalChar p_w) ^ 4 ≤ 625 / 4096 := by
    simpa [pontryaginMeanFundamentalChar] using h306.2.2.2
  have h308_1 :=
    ym308_strict_10_over_81_adjoint_bound_and_80_over_81_unit_exchange_coercivity
      p_w 1 0 hpw_low hpw_high (by norm_num) (by simp)
  refine ⟨⟨by ring, mul_nonneg hDelta0 h_exp_pos, h_shear_le⟩,
    ⟨h_Sent_pos, by linarith, h_diff_nonneg, h_diff_le⟩,
    ⟨h306.1.2.1, h306.1.2.2, hpw_low, hpw_high, hu0_le, h308_1.2.1.1⟩⟩

#print axioms ym319_feynman_stueckelberg_forward_electron_backward_positron_closed_wheel
#print axioms ym319_feynman_wheel_centrifugal_outward_force_balances_confining_tension
#print axioms ym319_closed_wheel_reverse_entropy_recirculation_and_weyl_entropic_pull

end YangMillsBlueprint.Certificates
