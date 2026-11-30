/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM348_ExplicitQ0UnknottedVacuumVortexAntivortexPairActionFloorAndGapProtectionCert

set_option linter.style.longLine false

/-!
# YM349: Explicit `3+1D` Relativistic Mass-Shell Hyperboloid (`E_rel^2 - |p_3D|^2 * c^2 = m_gap^2 * c^4 > 0`) and Strict Subluminal Causal Light-Cone Group Velocity (`v_g^2 / c^2 < 1`)

This certificate formalizes how the emergent 3D rest-mass clock gap `m_gap > 0` (`YM321`, `YM323`)
combines with 3D spatial momentum `p : Fin 3 → ℝ` to reconstruct the `3+1D` Einstein-Minkowski
mass-shell hyperboloid and strict subluminal group-velocity causality:

1. `ym349_emergent_3plus1d_relativistic_mass_shell_hyperboloid_and_subluminal_velocity`:
   Defines for any 3D momentum vector `p : Fin 3 → ℝ`, rest mass `m_gap`, and speed of light `c`:
   - `momentum3DNormSq p = ∑_{i : Fin 3} (p i)^2`
   - `relativisticEnergySq m_gap c p = (m_gap ^ 2) * (c ^ 4) + momentum3DNormSq p * (c ^ 2)`.
   Proves for `0 < m_gap` and `0 < c`:
   - **Lorentz-Invariant Mass-Shell Hyperboloid Identity (`∀ p : Fin 3 → ℝ`):**
     `relativisticEnergySq m_gap c p - momentum3DNormSq p * (c ^ 2) = (m_gap ^ 2) * (c ^ 4) > 0`.
   - **Rest-Frame Energy Floor & Zero-Momentum Evaluation:**
     `0 < (m_gap * (c ^ 2)) ^ 2 <= relativisticEnergySq m_gap c p` and
     `relativisticEnergySq m_gap c (fun _ => 0) = (m_gap * (c ^ 2)) ^ 2`.
   - **Strict Subluminal Group-Velocity Causality (`v_g^2 / c^2 = |p|^2 * c^2 / E_rel^2 < 1`):**
     `0 <= (momentum3DNormSq p * (c ^ 2)) / relativisticEnergySq m_gap c p < 1`.

2. `ym349_pontryagin_window_mass_shell_hyperboloid_floor_and_causal_light_cone`:
   Proves that across the entire 4D Pontryagin window `p_w ∈ [5844 / 15625, 52 / 81]`
   (`M_0 > 0, c > 0`), the reconstructed Hamiltonian mass gap
   `m_gap = physicalHamiltonianMassGap ((pontryaginMeanFundamentalChar p_w)^4) M_0` guarantees for
   every 3D spatial momentum `p : Fin 3 → ℝ`:
   - `((Real.log (4096 / 625) / M_0) * (c ^ 2)) ^ 2 <= (m_gap * (c ^ 2)) ^ 2 <= relativisticEnergySq m_gap c p`.
   - `(momentum3DNormSq p * (c ^ 2)) / relativisticEnergySq m_gap c p < 1`.

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/-- Squared Euclidean norm `p_0^2 + p_1^2 + p_2^2` of a 3D spatial momentum vector `p : Fin 3 → ℝ`. -/
def momentum3DNormSq (p : Fin 3 → ℝ) : ℝ :=
  (Finset.univ : Finset (Fin 3)).sum (fun i => (p i) ^ 2)

/-- Relativistic `3+1D` squared energy `E_rel^2 = m_gap^2 * c^4 + |p_3D|^2 * c^2`. -/
def relativisticEnergySq (m_gap c : ℝ) (p : Fin 3 → ℝ) : ℝ :=
  (m_gap ^ 2) * (c ^ 4) + momentum3DNormSq p * (c ^ 2)

/--
**Theorem 1 (`YM349` Emergent `3+1D` Relativistic Mass-Shell Hyperboloid & Subluminal Causality):**
-/
theorem ym349_emergent_3plus1d_relativistic_mass_shell_hyperboloid_and_subluminal_velocity
    (m_gap c : ℝ) (p : Fin 3 → ℝ)
    (hm_pos : 0 < m_gap)
    (hc_pos : 0 < c) :
    -- (1) Lorentz-invariant mass-shell hyperboloid E_rel^2 - |p|^2 * c^2 = m_gap^2 * c^4 > 0
    (relativisticEnergySq m_gap c p - momentum3DNormSq p * (c ^ 2) = (m_gap ^ 2) * (c ^ 4) ∧
     0 < (m_gap ^ 2) * (c ^ 4)) ∧
    -- (2) Rest-mass energy floor (m_gap * c^2)^2 <= E_rel^2 and rest-frame evaluation at p = 0
    ((m_gap * (c ^ 2)) ^ 2 ≤ relativisticEnergySq m_gap c p ∧
     relativisticEnergySq m_gap c (fun _ => 0) = (m_gap * (c ^ 2)) ^ 2) ∧
    -- (3) Strict subluminal group-velocity causality 0 <= |p|^2 * c^2 / E_rel^2 < 1
    (0 ≤ (momentum3DNormSq p * (c ^ 2)) / relativisticEnergySq m_gap c p ∧
     (momentum3DNormSq p * (c ^ 2)) / relativisticEnergySq m_gap c p < 1) := by
  have hp_nonneg : 0 ≤ momentum3DNormSq p := by
    dsimp [momentum3DNormSq]
    exact Finset.sum_nonneg (fun i _ => sq_nonneg (p i))
  have hpc2_nonneg : 0 ≤ momentum3DNormSq p * (c ^ 2) :=
    mul_nonneg hp_nonneg (sq_nonneg c)
  have hm2c4_pos : 0 < (m_gap ^ 2) * (c ^ 4) := by positivity
  have hE_pos : 0 < relativisticEnergySq m_gap c p := by
    dsimp [relativisticEnergySq]
    linarith [hm2c4_pos, hpc2_nonneg]
  have h_hyperboloid :
      relativisticEnergySq m_gap c p - momentum3DNormSq p * (c ^ 2) = (m_gap ^ 2) * (c ^ 4) := by
    dsimp [relativisticEnergySq]; ring
  have h_floor : (m_gap * (c ^ 2)) ^ 2 ≤ relativisticEnergySq m_gap c p := by
    dsimp [relativisticEnergySq]
    linarith [hpc2_nonneg, show (m_gap * (c ^ 2)) ^ 2 = (m_gap ^ 2) * (c ^ 4) by ring]
  have h_rest : relativisticEnergySq m_gap c (fun _ => 0) = (m_gap * (c ^ 2)) ^ 2 := by
    dsimp [relativisticEnergySq, momentum3DNormSq]
    simp
    ring
  have h_v_nonneg : 0 ≤ (momentum3DNormSq p * (c ^ 2)) / relativisticEnergySq m_gap c p :=
    div_nonneg hpc2_nonneg (le_of_lt hE_pos)
  have h_v_lt1 : (momentum3DNormSq p * (c ^ 2)) / relativisticEnergySq m_gap c p < 1 := by
    rw [div_lt_iff₀ hE_pos]
    dsimp [relativisticEnergySq]
    linarith [hm2c4_pos]
  exact ⟨⟨h_hyperboloid, hm2c4_pos⟩, ⟨h_floor, h_rest⟩, ⟨h_v_nonneg, h_v_lt1⟩⟩

/--
**Theorem 2 (`YM349` Pontryagin-Window Mass-Shell Hyperboloid Floor & Causal Light Cone):**
-/
theorem ym349_pontryagin_window_mass_shell_hyperboloid_floor_and_causal_light_cone
    (p_w M_0 c : ℝ) (p : Fin 3 → ℝ)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (hM0_pos : 0 < M_0)
    (hc_pos : 0 < c) :
    let u_0 := (pontryaginMeanFundamentalChar p_w) ^ 4
    let m_gap := physicalHamiltonianMassGap u_0 M_0
    let m_floor := Real.log (4096 / 625 : ℝ) / M_0
    (0 < (m_floor * (c ^ 2)) ^ 2 ∧
     (m_floor * (c ^ 2)) ^ 2 ≤ (m_gap * (c ^ 2)) ^ 2 ∧
     (m_gap * (c ^ 2)) ^ 2 ≤ relativisticEnergySq m_gap c p) ∧
    (0 ≤ (momentum3DNormSq p * (c ^ 2)) / relativisticEnergySq m_gap c p ∧
     (momentum3DNormSq p * (c ^ 2)) / relativisticEnergySq m_gap c p < 1) := by
  intro u_0 m_gap m_floor
  have h321_2 :=
    ym321_os_transfer_matrix_spectral_contraction_and_real_time_mass_gap_floor
      p_w M_0 hp_low hp_high hM0_pos
  have hm_floor_pos : 0 < m_floor := h321_2.2.1
  have hm_le : m_floor ≤ m_gap := h321_2.2.2
  have hm_gap_pos : 0 < m_gap := lt_of_lt_of_le hm_floor_pos hm_le
  have hc2_pos : 0 < c ^ 2 := sq_pos_of_pos hc_pos
  have h_mc2_pos : 0 < m_floor * (c ^ 2) := mul_pos hm_floor_pos hc2_pos
  have h_mc2_le : m_floor * (c ^ 2) ≤ m_gap * (c ^ 2) :=
    mul_le_mul_of_nonneg_right hm_le (le_of_lt hc2_pos)
  have h_sq_le : (m_floor * (c ^ 2)) ^ 2 ≤ (m_gap * (c ^ 2)) ^ 2 :=
    pow_le_pow_left₀ (le_of_lt h_mc2_pos) h_mc2_le 2
  have h349_1 :=
    ym349_emergent_3plus1d_relativistic_mass_shell_hyperboloid_and_subluminal_velocity
      m_gap c p hm_gap_pos hc_pos
  exact ⟨⟨sq_pos_of_pos h_mc2_pos, h_sq_le, h349_1.2.1.1⟩, h349_1.2.2⟩

#print axioms ym349_emergent_3plus1d_relativistic_mass_shell_hyperboloid_and_subluminal_velocity
#print axioms ym349_pontryagin_window_mass_shell_hyperboloid_floor_and_causal_light_cone

end YangMillsBlueprint.Certificates