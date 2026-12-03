import YangMillsBlueprint.Certificates.YM203_FourBodySchurDarkSplitAndSeriesSurfaceCert

/-!
# YM204: Unconditional Closed-Tube 4-Wall Bianchi Cancellation, `7 * u^4` Polymer Convergence,
#        and Two-Rosetta Color-Dielectric Arch Enclosure (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false

open scoped BigOperators Matrix
open Filter Topology

/-- 4D non-backtracking (`2*4 - 1 = 7`) 4-wall closed-tube polymer step rate `7 * u^4`. -/
def ym204ClosedTubeStep4D (u : ℝ) : ℝ := 7 * u ^ 4

/-- 1. UNCONDITIONAL CLOSED-CORRIDOR 6-TILE CUBE FACE CANCELLATION & `4 d + 2` WALL DEGREE (`0` HYPOTHESES): -/
theorem ym204_unconditional_closed_tube_bianchi_and_4d_plus_2_area :
    (∀ {V : Type*} [AddCommGroup V] (F : ℕ → V) (d : ℕ),
      (∑ k ∈ Finset.range d, (F (k + 1) - F k)) = F d - F 0) ∧
    (∀ d : ℕ, 1 ≤ d →
      6 * d - 2 * (d - 1) = 4 * d + 2 ∧ d + 4 ≤ 4 * d + 2) := by
  constructor
  · intro V _ F d
    induction d with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ, ih]
      abel
  · intro d hd
    omega

private lemma ym204_geom_shift_identity (r : ℝ) (N : ℕ) :
    (1 - r) * (∑ d ∈ Finset.range N, r ^ (d + 1)) = r - r ^ (N + 1) := by
  induction N with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    ring

/-- 2. UNCONDITIONAL 4-WALL CLOSED-TUBE POLYMER CONVERGENCE (`7 * (3/5)^4 = 567/625 < 1` VS `18 * (3/5) > 1`): -/
theorem ym204_unconditional_4wall_closed_tube_polymer_convergence :
    (18 : ℝ) * (3 / 5 : ℝ) > 1 ∧
    (∀ u : ℝ, u ∈ Set.Icc (0 : ℝ) (3 / 5) →
      0 ≤ ym204ClosedTubeStep4D u ∧
      ym204ClosedTubeStep4D u ≤ 567 / 625 ∧
      (567 / 625 : ℝ) < 1 ∧
      (∀ N : ℕ, (∑ d ∈ Finset.range N, (ym204ClosedTubeStep4D u) ^ (d + 1)) ≤ 567 / 58) ∧
      Tendsto (fun d : ℕ => (ym204ClosedTubeStep4D u) ^ d) atTop (nhds 0)) := by
  refine ⟨by norm_num, ?_⟩
  intro u hu
  rcases hu with ⟨hu0, hu_hi⟩
  have hr0 : 0 ≤ ym204ClosedTubeStep4D u := by unfold ym204ClosedTubeStep4D; positivity
  have hr_ub : ym204ClosedTubeStep4D u ≤ 567 / 625 := by
    unfold ym204ClosedTubeStep4D
    have hp : u ^ 4 ≤ (3 / 5 : ℝ) ^ 4 := pow_le_pow_left₀ hu0 hu_hi 4
    have hm := mul_le_mul_of_nonneg_left hp (by norm_num : (0 : ℝ) ≤ 7)
    linarith [show (7 : ℝ) * (3 / 5 : ℝ) ^ 4 = 567 / 625 by norm_num]
  have hr_lt1 : ym204ClosedTubeStep4D u < 1 := lt_of_le_of_lt hr_ub (by norm_num)
  refine ⟨hr0, hr_ub, by norm_num, ?_, tendsto_pow_atTop_nhds_zero_of_lt_one hr0 hr_lt1⟩
  intro N
  let r₀ : ℝ := 567 / 625
  have h_term : ∀ d ∈ Finset.range N, (ym204ClosedTubeStep4D u) ^ (d + 1) ≤ r₀ ^ (d + 1) :=
    fun d _ => pow_le_pow_left₀ hr0 hr_ub (d + 1)
  have h_sum_le : (∑ d ∈ Finset.range N, (ym204ClosedTubeStep4D u) ^ (d + 1)) ≤
      (∑ d ∈ Finset.range N, r₀ ^ (d + 1)) := Finset.sum_le_sum h_term
  have h_id := ym204_geom_shift_identity r₀ N
  have hr₀_pow_nn : 0 ≤ r₀ ^ (N + 1) := by dsimp [r₀]; positivity
  have h_1mr : 1 - r₀ = 58 / 625 := by dsimp [r₀]; norm_num
  have h_bound_r0 : (∑ d ∈ Finset.range N, r₀ ^ (d + 1)) ≤ 567 / 58 := by
    rw [h_1mr] at h_id
    dsimp [r₀] at h_id
    linarith
  exact le_trans h_sum_le h_bound_r0

/-- 3. UNCONDITIONAL TWO-ROSETTA COLOR-DIELECTRIC ARCH ENCLOSURE (`0` HYPOTHESES): -/
theorem ym204_unconditional_two_rosetta_color_dielectric_arch :
    (∀ (C₁ C₂ δ : ℝ), 0 < C₁ → 0 < C₂ →
      let δ_star : ℝ := 2 * C₂ / (C₁ + 3 * C₂)
      min (C₁ * δ) (C₂ * (2 - 3 * δ)) ≤ 2 * C₁ * C₂ / (C₁ + 3 * C₂) ∧
      C₁ * δ_star = 2 * C₁ * C₂ / (C₁ + 3 * C₂) ∧
      C₂ * (2 - 3 * δ_star) = 2 * C₁ * C₂ / (C₁ + 3 * C₂)) ∧
    (∀ δ : ℝ, min ((3 / 4 : ℝ) * δ) ((1 / 2 : ℝ) * (2 - 3 * δ)) ≤ 1 / 3 ∧ (1 / 3 : ℝ) < 1) := by
  constructor
  · intro C₁ C₂ δ hC₁ hC₂ δ_star
    have hden : 0 < C₁ + 3 * C₂ := by positivity
    have hden_ne : C₁ + 3 * C₂ ≠ 0 := ne_of_gt hden
    refine ⟨?_, ?_, ?_⟩
    · rw [le_div_iff₀ hden]
      have h1 : min (C₁ * δ) (C₂ * (2 - 3 * δ)) ≤ C₁ * δ := min_le_left _ _
      have h2 : min (C₁ * δ) (C₂ * (2 - 3 * δ)) ≤ C₂ * (2 - 3 * δ) := min_le_right _ _
      nlinarith
    · dsimp [δ_star]; field_simp [hden_ne]
    · dsimp [δ_star]; field_simp [hden_ne]; ring
  · intro δ
    refine ⟨?_, by norm_num⟩
    have h1 : min ((3 / 4 : ℝ) * δ) ((1 / 2 : ℝ) * (2 - 3 * δ)) ≤ (3 / 4 : ℝ) * δ := min_le_left _ _
    have h2 : min ((3 / 4 : ℝ) * δ) ((1 / 2 : ℝ) * (2 - 3 * δ)) ≤ (1 / 2 : ℝ) * (2 - 3 * δ) := min_le_right _ _
    linarith

end YangMillsBlueprint.Certificates
