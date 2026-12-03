import YangMillsBlueprint.Certificates.YM208_TemporalNullPolyakovZ3AndWavelengthDecayLockCert

/-!
# YM209: `SU(3)` Three-Spoke Half-Angle Dispersion, `g^2`-Cancelled Electric-Magnetic
#        Uncertainty Floor, Smooth Horizon Crossover `r_h = √(α_s / σ)`, and Self-Shielded
#        Micro-Cell Pitch & `M`-Uniform Möbius Floor (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false

open scoped BigOperators
open Filter Topology

/-- Normalized real `SU(3)` 3-spoke Weyl character `(cos θ₀ + cos θ₁ + cos θ₂) / 3`. -/
noncomputable def ym209Su3RealChar (θ₀ θ₁ θ₂ : ℝ) : ℝ :=
  (Real.cos θ₀ + Real.cos θ₁ + Real.cos θ₂) / 3

/-- 1. `SU(3)` THREE-SPOKE HALF-ANGLE DISPERSION & `g^2`-CANCELLED UNCERTAINTY FLOOR (`0` HYPOTHESES):
       (a) Exact trigonometric dispersion identity (`RosettaPhaseDispersion` bridge):
           `1 - χ_P(θ₀, θ₁, θ₂) = (2/3) * (sin²(θ₀/2) + sin²(θ₁/2) + sin²(θ₂/2))`, bounded in `[0, 2]`;
       (b) `g^2`-cancelled `3+3` electric-magnetic uncertainty floor: for any coupling `g ≠ 0` and
           uncertainties `Δ_E, Δ_B, C_EB : ℝ` satisfying `|C_EB| / 2 ≤ Δ_E * Δ_B`, the Hamiltonian sum
           `(1 / (2 * g^2)) * Δ_E^2 + (g^2 / 2) * Δ_B^2` dominates `Δ_E * Δ_B ≥ |C_EB| / 2` identically
           via the completed square `(Δ_E - g^2 * Δ_B)^2 / (2 * g^2) ≥ 0`. -/
theorem ym209_su3_three_spoke_half_angle_dispersion_and_uncertainty_floor :
    (∀ θ₀ θ₁ θ₂ : ℝ,
      1 - ym209Su3RealChar θ₀ θ₁ θ₂ =
        (2 / 3 : ℝ) * (Real.sin (θ₀ / 2) ^ 2 + Real.sin (θ₁ / 2) ^ 2 + Real.sin (θ₂ / 2) ^ 2) ∧
      0 ≤ 1 - ym209Su3RealChar θ₀ θ₁ θ₂ ∧
      1 - ym209Su3RealChar θ₀ θ₁ θ₂ ≤ 2) ∧
    (∀ (g Δ_E Δ_B C_EB : ℝ),
      g ≠ 0 → |C_EB| / 2 ≤ Δ_E * Δ_B →
      (1 / (2 * g ^ 2)) * Δ_E ^ 2 + (g ^ 2 / 2) * Δ_B ^ 2 - Δ_E * Δ_B =
        (Δ_E - g ^ 2 * Δ_B) ^ 2 / (2 * g ^ 2) ∧
      |C_EB| / 2 ≤ (1 / (2 * g ^ 2)) * Δ_E ^ 2 + (g ^ 2 / 2) * Δ_B ^ 2) := by
  have h_half : ∀ x : ℝ, 1 - Real.cos x = 2 * Real.sin (x / 2) ^ 2 := by
    intro x
    have h1 : Real.cos x = Real.cos (2 * (x / 2)) := by ring_nf
    have h2 := Real.cos_two_mul (x / 2)
    have h3 := Real.sin_sq_add_cos_sq (x / 2)
    linarith
  refine ⟨?_, ?_⟩
  · intro θ₀ θ₁ θ₂
    have h_id : 1 - ym209Su3RealChar θ₀ θ₁ θ₂ =
        (2 / 3 : ℝ) * (Real.sin (θ₀ / 2) ^ 2 + Real.sin (θ₁ / 2) ^ 2 + Real.sin (θ₂ / 2) ^ 2) := by
      dsimp [ym209Su3RealChar]
      linarith [h_half θ₀, h_half θ₁, h_half θ₂]
    refine ⟨h_id, ?_, ?_⟩
    · rw [h_id]; positivity
    · rw [h_id]
      have hs0 : Real.sin (θ₀ / 2) ^ 2 ≤ 1 := Real.sin_sq_le_one _
      have hs1 : Real.sin (θ₁ / 2) ^ 2 ≤ 1 := Real.sin_sq_le_one _
      have hs2 : Real.sin (θ₂ / 2) ^ 2 ≤ 1 := Real.sin_sq_le_one _
      linarith
  · intro g Δ_E Δ_B C_EB hg hC
    have hg2_pos : 0 < 2 * g ^ 2 := by positivity
    have hg2_ne : g ^ 2 ≠ 0 := pow_ne_zero 2 hg
    have h_sq : (1 / (2 * g ^ 2)) * Δ_E ^ 2 + (g ^ 2 / 2) * Δ_B ^ 2 - Δ_E * Δ_B =
        (Δ_E - g ^ 2 * Δ_B) ^ 2 / (2 * g ^ 2) := by
      field_simp [hg2_ne]
      ring
    have h_nonneg : 0 ≤ (Δ_E - g ^ 2 * Δ_B) ^ 2 / (2 * g ^ 2) := div_nonneg (sq_nonneg _) (le_of_lt hg2_pos)
    exact ⟨h_sq, by linarith⟩

/-- 2. COORDINATE POLE `(1 - c)⁻¹` VS. SMOOTH SATURATION & CORNELL HORIZON CROSSOVER (`0` HYPOTHESES):
       (a) While the unresummed coordinate factor `(1 - c_k)⁻¹` along `c_k = 1 - 1 / (k + 2)` diverges to
           `+∞`, the resummed physical saturation `1 - exp(-c)` satisfies
           `c / (1 + c) ≤ 1 - exp(-c) ≤ min(c, 1)` for all `c ≥ 0`;
       (b) For the Cornell quark-antiquark potential `V(r) = -α_s / r + σ * r` (`α_s > 0`, `σ > 0`),
           the crossover horizon `r_h = √(α_s / σ) > 0` has exact zero potential `V(r_h) = 0` while the
           gauge-invariant confining force `F(r_h) = α_s / r_h^2 + σ = 2 * σ > 0` crosses smoothly with
           exact `50% / 50%` Coulomb-to-string-tension force equipartition. -/
theorem ym209_coordinate_pole_vs_smooth_saturation_and_cornell_horizon :
    (∀ k : ℕ, (1 - (1 - 1 / ((k : ℝ) + 2)))⁻¹ = (k : ℝ) + 2) ∧
    (∀ c : ℝ, 0 ≤ c →
      c / (1 + c) ≤ 1 - Real.exp (-c) ∧
      1 - Real.exp (-c) ≤ c ∧
      1 - Real.exp (-c) ≤ 1) ∧
    (∀ (α_s σ : ℝ), 0 < α_s → 0 < σ →
      let r_h := Real.sqrt (α_s / σ)
      0 < r_h ∧
      -α_s / r_h + σ * r_h = 0 ∧
      α_s / (r_h ^ 2) = σ ∧
      α_s / (r_h ^ 2) + σ = 2 * σ ∧
      0 < 2 * σ) := by
  refine ⟨?_, ?_, ?_⟩
  · intro k
    have hk : (k : ℝ) + 2 ≠ 0 := by positivity
    field_simp [hk]
    ring
  · intro c hc
    have h1c_pos : 0 < 1 + c := by linarith
    have hexp_pos : 0 < Real.exp c := Real.exp_pos c
    have h_lo_exp : 1 + c ≤ Real.exp c := by linarith [Real.add_one_le_exp c]
    have h_inv_le : Real.exp (-c) ≤ 1 / (1 + c) := by
      rw [Real.exp_neg, ← one_div]
      exact one_div_le_one_div_of_le h1c_pos h_lo_exp
    have h_rat : 1 - 1 / (1 + c) = c / (1 + c) := by
      field_simp [ne_of_gt h1c_pos]
      ring
    have h_lo : c / (1 + c) ≤ 1 - Real.exp (-c) := by linarith
    have h_hi_c : 1 - Real.exp (-c) ≤ c := by linarith [Real.add_one_le_exp (-c)]
    have h_hi_1 : 1 - Real.exp (-c) ≤ 1 := by linarith [Real.exp_pos (-c)]
    exact ⟨h_lo, h_hi_c, h_hi_1⟩
  · intro α_s σ hα hσ r_h
    have h_div_pos : 0 < α_s / σ := div_pos hα hσ
    have hr_pos : 0 < r_h := Real.sqrt_pos.mpr h_div_pos
    have hr_ne : r_h ≠ 0 := ne_of_gt hr_pos
    have hσ_ne : σ ≠ 0 := ne_of_gt hσ
    have hr_sq : r_h ^ 2 = α_s / σ := Real.sq_sqrt (le_of_lt h_div_pos)
    have h_pot : -α_s / r_h + σ * r_h = 0 := by
      have h_mul : σ * (r_h ^ 2) = α_s := by rw [hr_sq]; field_simp [hσ_ne]
      field_simp [hr_ne]
      linarith
    have h_coul : α_s / (r_h ^ 2) = σ := by
      rw [hr_sq]
      field_simp [ne_of_gt hα, hσ_ne]
    exact ⟨hr_pos, h_pot, h_coul, by linarith, by positivity⟩

/-- 3. SELF-SHIELDING ESCAPE FRACTION, `M`-INDEPENDENT MICRO-CELL PITCH & UNIFORM MÖBIUS FLOOR (`0` HYPOTHESES):
       (a) Self-shielding escape fraction `(1 - exp(-μ * d)) / (μ * d)` lies strictly in `(0, 1]` for `μ, d > 0`;
       (b) Partitioning footprint `M * (ℓ + w)` into `M ≥ 1` micro-cells of pitch `ℓ > 0` and wall `w ≥ 0`
           achieves `M`-invariant specific yield `(1 - exp(-μ * ℓ)) / (μ * (ℓ + w))`, whereas an unpartitioned
           monolith of thickness `M * ℓ` decays as `≤ 1 / (μ * M * (ℓ + w))`;
       (c) Across `M` tiled Möbius cells of pitch `ℓ_IR > 0`, the sum of cell kinetic floors equals
           `(π / ℓ_IR)^2 * ∑ i, u_i^2`, keeping the spectral floor `(π / ℓ_IR)^2 > 0` independent of `M`. -/
theorem ym209_self_shielding_micro_cell_pitch_and_uniform_mobius_floor :
    (∀ μ d : ℝ, 0 < μ → 0 < d →
      0 < (1 - Real.exp (-(μ * d))) / (μ * d) ∧
      (1 - Real.exp (-(μ * d))) / (μ * d) ≤ 1) ∧
    (∀ (μ ℓ w : ℝ) (M : ℕ), 0 < μ → 0 < ℓ → 0 ≤ w → 0 < M →
      ((M : ℝ) * ((1 - Real.exp (-(μ * ℓ))) / μ)) / ((M : ℝ) * (ℓ + w)) =
        (1 - Real.exp (-(μ * ℓ))) / (μ * (ℓ + w)) ∧
      ((1 - Real.exp (-(μ * ((M : ℝ) * ℓ)))) / μ) / ((M : ℝ) * (ℓ + w)) ≤
        1 / (μ * (M : ℝ) * (ℓ + w))) ∧
    (∀ (ℓ_IR : ℝ) (M : ℕ) (u : Fin M → ℝ), 0 < ℓ_IR →
      0 < (Real.pi / ℓ_IR) ^ 2 ∧
      (∑ i : Fin M, (Real.pi / ℓ_IR) ^ 2 * (u i) ^ 2) =
        (Real.pi / ℓ_IR) ^ 2 * (∑ i : Fin M, (u i) ^ 2)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro μ d hμ hd
    have hμd : 0 < μ * d := mul_pos hμ hd
    have hexp_lt : Real.exp (-(μ * d)) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    have hnum_pos : 0 < 1 - Real.exp (-(μ * d)) := by linarith
    have hnum_le : 1 - Real.exp (-(μ * d)) ≤ μ * d := by
      linarith [Real.add_one_le_exp (-(μ * d))]
    refine ⟨div_pos hnum_pos hμd, ?_⟩
    exact (div_le_one hμd).mpr hnum_le
  · intro μ ℓ w M hμ hℓ hw hM
    have hM_pos : 0 < (M : ℝ) := Nat.cast_pos.mpr hM
    have hlw_pos : 0 < ℓ + w := by linarith
    have hM_ne : (M : ℝ) ≠ 0 := ne_of_gt hM_pos
    have hμ_ne : μ ≠ 0 := ne_of_gt hμ
    have hlw_ne : ℓ + w ≠ 0 := ne_of_gt hlw_pos
    have h_tiled : ((M : ℝ) * ((1 - Real.exp (-(μ * ℓ))) / μ)) / ((M : ℝ) * (ℓ + w)) =
        (1 - Real.exp (-(μ * ℓ))) / (μ * (ℓ + w)) := by
      field_simp [hM_ne, hμ_ne, hlw_ne]
    have h_mono_num : 1 - Real.exp (-(μ * ((M : ℝ) * ℓ))) ≤ 1 := by
      linarith [Real.exp_pos (-(μ * ((M : ℝ) * ℓ)))]
    have h_div1 : (1 - Real.exp (-(μ * ((M : ℝ) * ℓ)))) / μ ≤ 1 / μ :=
      div_le_div_of_nonneg_right h_mono_num (le_of_lt hμ)
    have h_div2 : ((1 - Real.exp (-(μ * ((M : ℝ) * ℓ)))) / μ) / ((M : ℝ) * (ℓ + w)) ≤
        (1 / μ) / ((M : ℝ) * (ℓ + w)) :=
      div_le_div_of_nonneg_right h_div1 (le_of_lt (mul_pos hM_pos hlw_pos))
    have h_rew : (1 / μ) / ((M : ℝ) * (ℓ + w)) = 1 / (μ * (M : ℝ) * (ℓ + w)) := by
      field_simp [hM_ne, hμ_ne, hlw_ne]
    exact ⟨h_tiled, le_trans h_div2 (le_of_eq h_rew)⟩
  · intro ℓ_IR M u hℓ
    have hpi : 0 < Real.pi := Real.pi_pos
    exact ⟨by positivity, (Finset.mul_sum Finset.univ (fun i : Fin M => (u i) ^ 2) ((Real.pi / ℓ_IR) ^ 2)).symm⟩

end YangMillsBlueprint.Certificates
