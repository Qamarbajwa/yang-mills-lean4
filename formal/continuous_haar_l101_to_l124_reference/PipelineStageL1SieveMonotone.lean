import Mathlib.Tactic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import RiemannBlueprint.Section2_PrimeAtoms
import RiemannBlueprint.ClassicalAnalyticInterface

/-!
# Pipeline Stage L1: Sieve Projection, Chebyshev Monotonicity & Unconditional Bochner Primitive
Connects modulo-30 confinement to `Section2_PrimeAtoms.modulo_6_sieve_confinement`,
proves unconditional monotonicity of `RiemannBlueprint.chebyshevPsi`, defines the
genuine Bochner integral primitive `chebyshevPsi1 x = ∫ t in (0)..x, chebyshevPsi t`,
and discharges `h_prim` unconditionally without assumptions.

Author: Qamar Munawer
Affiliation: Brandenburg University of Technology Cottbus-Senftenberg
Date: 2026-11-23
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.style.openClassical false

namespace RiemannBlueprint.PipelineStageL1

open RiemannBlueprint MeasureTheory

/-- 1. Modulo-30 Primorial Sieve Confinement for primes p > 5. -/
theorem modulo_30_sieve_confinement (p : ℕ) (hp : Nat.Prime p) (hp5 : 5 < p) :
    p % 30 = 1 ∨ p % 30 = 7 ∨ p % 30 = 11 ∨ p % 30 = 13 ∨
    p % 30 = 17 ∨ p % 30 = 19 ∨ p % 30 = 23 ∨ p % 30 = 29 := by
  have hnot2 : ¬ 2 ∣ p := by
    intro h
    have := (Nat.Prime.eq_one_or_self_of_dvd hp 2 h).resolve_left (by decide)
    omega
  have hnot3 : ¬ 3 ∣ p := by
    intro h
    have := (Nat.Prime.eq_one_or_self_of_dvd hp 3 h).resolve_left (by decide)
    omega
  have hnot5 : ¬ 5 ∣ p := by
    intro h
    have := (Nat.Prime.eq_one_or_self_of_dvd hp 5 h).resolve_left (by decide)
    omega
  have hm2 : (p % 30) % 2 ≠ 0 := by
    rw [show (p % 30) % 2 = p % 2 from by omega]
    exact fun h => hnot2 (Nat.dvd_of_mod_eq_zero h)
  have hm3 : (p % 30) % 3 ≠ 0 := by
    rw [show (p % 30) % 3 = p % 3 from by omega]
    exact fun h => hnot3 (Nat.dvd_of_mod_eq_zero h)
  have hm5 : (p % 30) % 5 ≠ 0 := by
    rw [show (p % 30) % 5 = p % 5 from by omega]
    exact fun h => hnot5 (Nat.dvd_of_mod_eq_zero h)
  have hlt : p % 30 < 30 := Nat.mod_lt p (by decide)
  generalize p % 30 = r at hm2 hm3 hm5 hlt
  interval_cases r <;> simp_all

/-- 2. Projection Compatibility with Section2_PrimeAtoms. -/
theorem modulo_30_projects_to_modulo_6 (p : ℕ) (hp : Nat.Prime p) (hp5 : 5 < p) :
    (p % 6 = 1 ∨ p % 6 = 5) ∧
    (p % 30 = 1 ∨ p % 30 = 7 ∨ p % 30 = 11 ∨ p % 30 = 13 ∨
     p % 30 = 17 ∨ p % 30 = 19 ∨ p % 30 = 23 ∨ p % 30 = 29) := by
  exact ⟨RiemannBlueprint.Section2_PrimeAtoms.modulo_6_sieve_confinement p hp (by omega),
    modulo_30_sieve_confinement p hp hp5⟩

/-- 3. Unconditional Monotonicity of `RiemannBlueprint.chebyshevPsi`. -/
theorem chebyshevPsi_monotone : Monotone RiemannBlueprint.chebyshevPsi := by
  intro x y hxy
  unfold RiemannBlueprint.chebyshevPsi
  have h_sub : Finset.Iic (Nat.floor x) ⊆ Finset.Iic (Nat.floor y) :=
    Finset.Iic_subset_Iic.mpr (Nat.floor_mono hxy)
  exact Finset.sum_le_sum_of_subset_of_nonneg h_sub (fun _ _ _ => ArithmeticFunction.vonMangoldt_nonneg)

/-- 4. Genuine Integrated Chebyshev Function ψ₁(x) = ∫ t in 0..x, ψ(t) dt. -/
noncomputable def chebyshevPsi1 (x : ℝ) : ℝ :=
  ∫ t in (0 : ℝ)..x, RiemannBlueprint.chebyshevPsi t

/-- 5. Unconditional Discharge of `h_prim` for `chebyshevPsi1`:
    Proved directly from `chebyshevPsi_monotone.intervalIntegrable` and
    `intervalIntegral.integral_mono_on` with zero external hypotheses. -/
theorem chebyshevPsi1_interval_bounds (a b : ℝ) (hab : a ≤ b) :
    (b - a) * RiemannBlueprint.chebyshevPsi a ≤ chebyshevPsi1 b - chebyshevPsi1 a ∧
    chebyshevPsi1 b - chebyshevPsi1 a ≤ (b - a) * RiemannBlueprint.chebyshevPsi b := by
  unfold chebyshevPsi1
  have hint_0a : IntervalIntegrable RiemannBlueprint.chebyshevPsi volume 0 a :=
    chebyshevPsi_monotone.intervalIntegrable
  have hint_ab : IntervalIntegrable RiemannBlueprint.chebyshevPsi volume a b :=
    chebyshevPsi_monotone.intervalIntegrable
  have h_adj : (∫ t in (0 : ℝ)..b, RiemannBlueprint.chebyshevPsi t) -
      (∫ t in (0 : ℝ)..a, RiemannBlueprint.chebyshevPsi t) =
      ∫ t in a..b, RiemannBlueprint.chebyshevPsi t := by
    have hsum := intervalIntegral.integral_add_adjacent_intervals hint_0a hint_ab
    linarith
  rw [h_adj]
  have h_lo : (∫ _ in a..b, RiemannBlueprint.chebyshevPsi a) ≤
      ∫ t in a..b, RiemannBlueprint.chebyshevPsi t :=
    intervalIntegral.integral_mono_on hab intervalIntegrable_const hint_ab
      (fun t ht => chebyshevPsi_monotone ht.1)
  have h_hi : (∫ t in a..b, RiemannBlueprint.chebyshevPsi t) ≤
      ∫ _ in a..b, RiemannBlueprint.chebyshevPsi b :=
    intervalIntegral.integral_mono_on hab hint_ab intervalIntegrable_const
      (fun t ht => chebyshevPsi_monotone ht.2)
  simp only [intervalIntegral.integral_const, smul_eq_mul] at h_lo h_hi
  exact ⟨h_lo, h_hi⟩

/-- 6. Unconditional Two-Sided Difference-Squeeze on `chebyshevPsi` via `chebyshevPsi1`. -/
theorem chebyshevPsi_unconditional_difference_squeeze (x h : ℝ) (hh : 0 < h) :
    (chebyshevPsi1 x - chebyshevPsi1 (x - h)) / h ≤ RiemannBlueprint.chebyshevPsi x ∧
    RiemannBlueprint.chebyshevPsi x ≤ (chebyshevPsi1 (x + h) - chebyshevPsi1 x) / h := by
  have h_back := (chebyshevPsi1_interval_bounds (x - h) x (by linarith)).2
  have h_fwd := (chebyshevPsi1_interval_bounds x (x + h) (by linarith)).1
  exact ⟨(div_le_iff₀ hh).mpr (by linarith), (le_div_iff₀ hh).mpr (by linarith)⟩

#print axioms modulo_30_projects_to_modulo_6
#print axioms chebyshevPsi_monotone
#print axioms chebyshevPsi1_interval_bounds
#print axioms chebyshevPsi_unconditional_difference_squeeze

end RiemannBlueprint.PipelineStageL1
