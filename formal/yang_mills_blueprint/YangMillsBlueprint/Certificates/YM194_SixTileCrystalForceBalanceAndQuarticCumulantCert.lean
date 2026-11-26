/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer

Methodology note: ai is being used as a tool.
-/
import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Tactic.FinCases

/-!
# YM-194: 6-Tile Crystal Cell Force Balance (`1/6` Stress Minimum), Coupled `SU(3)` Weyl-Deltoid
# Variance Sharpening (`-(1/3) * sum |z_k - z_bar|^2`), and Rigid-Wall Quartic Cumulant (`S_4^c < 0`)

Formalizes the Closed-Cube & 6-Staple Multi-Tile Force Balance theorems and their Item 3
non-triviality companion (`Stages L125..L126`, `v1.27.0`):
1. `ym194_six_tile_energy_dispersion_force_balance_iff`:
   For any 6 coupled tiles `δ : Fin 6 → ℝ` with `E = ∑ i, δ i`, `∑ i, (δ i)^2 >= E^2 / 6`
   with equality IF AND ONLY IF all 6 tiles sit in exact force balance (`∀ i j, δ i = δ j`).
2. `ym194_six_tile_coupled_deltoid_variance_lock`:
   `(1/6) * ∑ k, (27 - 2 * normSq (z k)) = (27 - 2 * normSq z_bar) - (2/6) * ∑ k, normSq (z k - z_bar)`,
   proving that any inter-tile shape imbalance (`∃ k, z k ≠ z_bar`) strictly tightens the barrier!
3. `ym194_rigid_wall_quartic_ursell_cumulant_neg`:
   Any crystal-wall observable obeying `m4 <= M^2 * m2` with `0 < m2` and `M^2 < 3 * m2` has
   strictly negative connected 4th cumulant `m4 - 3 * m2^2 < 0` (`S_4^c ≠ 0`).

EPISTEMIC BOUNDARY:
`status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (4D continuum mass gap remains open).
-/

namespace YangMillsBlueprint.Certificates

open scoped BigOperators

/-- **Theorem 1 (Multi-Atom 6-Tile Energy Dispersion & Force-Balance Characterization):**
    For any `δ : Fin 6 → ℝ` with total distortion `E = ∑ i : Fin 6, δ i`, uniform balance
    `δ i = E / 6` uniquely minimizes total quadratic stress at `E^2 / 6`:
      `E^2 / 6 <= ∑ i : Fin 6, (δ i)^2`, with equality `↔ ∀ i j : Fin 6, δ i = δ j`. -/
theorem ym194_six_tile_energy_dispersion_force_balance_iff (δ : Fin 6 → ℝ) :
    let E := ∑ i : Fin 6, δ i
    (∑ i : Fin 6, (δ i) ^ 2 - E ^ 2 / 6 = ∑ i : Fin 6, (δ i - E / 6) ^ 2) ∧
    E ^ 2 / 6 ≤ ∑ i : Fin 6, (δ i) ^ 2 ∧
    (∑ i : Fin 6, (δ i) ^ 2 = E ^ 2 / 6 ↔ ∀ i j : Fin 6, δ i = δ j) := by
  intro E
  have h_id : ∑ i : Fin 6, (δ i) ^ 2 - E ^ 2 / 6 = ∑ i : Fin 6, (δ i - E / 6) ^ 2 := by
    dsimp [E]
    simp only [Fin.sum_univ_six]
    ring
  have h_nn : 0 ≤ ∑ i : Fin 6, (δ i - E / 6) ^ 2 :=
    Finset.sum_nonneg (fun i _ => sq_nonneg _)
  refine ⟨h_id, by linarith, ?_⟩
  constructor
  · intro heq
    have hsum0 : ∑ i : Fin 6, (δ i - E / 6) ^ 2 = 0 := by linarith
    have h_each : ∀ i : Fin 6, δ i = E / 6 := by
      intro i
      have hle : (δ i - E / 6) ^ 2 ≤ ∑ k : Fin 6, (δ k - E / 6) ^ 2 :=
        Finset.single_le_sum (f := fun k : Fin 6 => (δ k - E / 6) ^ 2)
          (fun k _ => sq_nonneg _) (Finset.mem_univ i)
      have hsq0 : (δ i - E / 6) ^ 2 = 0 := le_antisymm (hle.trans_eq hsum0) (sq_nonneg _)
      linarith [sq_eq_zero_iff.mp hsq0]
    intro i j
    rw [h_each i, h_each j]
  · intro hall
    have h1 := hall 1 0
    have h2 := hall 2 0
    have h3 := hall 3 0
    have h4 := hall 4 0
    have h5 := hall 5 0
    dsimp [E]
    simp only [Fin.sum_univ_six, h1, h2, h3, h4, h5]
    ring

/-- **Theorem 2 (Coupled 6-Tile Complex Weyl-Deltoid Variance Sharpening Identity):**
    For any 6 complex tile traces `z : Fin 6 → ℂ` with mean `z_bar = (1/6) * ∑ k, z k`,
      `(1/6) * ∑ k, (27 - 2 * normSq (z k)) = (27 - 2 * normSq z_bar) - (2/6) * ∑ k, normSq (z k - z_bar)`,
    and any inter-tile shape imbalance (`∃ k, z k ≠ z_bar`) strictly tightens the barrier! -/
theorem ym194_six_tile_coupled_deltoid_variance_lock (z : Fin 6 → ℂ) :
    let z_bar : ℂ := (1 / 6 : ℂ) * ∑ k : Fin 6, z k
    ((1 / 6 : ℝ) * ∑ k : Fin 6, (27 - 2 * Complex.normSq (z k)) =
      (27 - 2 * Complex.normSq z_bar) - (2 / 6 : ℝ) * ∑ k : Fin 6, Complex.normSq (z k - z_bar)) ∧
    ((∃ k : Fin 6, z k ≠ z_bar) →
      (1 / 6 : ℝ) * ∑ k : Fin 6, (27 - 2 * Complex.normSq (z k)) <
        27 - 2 * Complex.normSq z_bar) := by
  intro z_bar
  have h_id : (1 / 6 : ℝ) * ∑ k : Fin 6, (27 - 2 * Complex.normSq (z k)) =
      (27 - 2 * Complex.normSq z_bar) - (2 / 6 : ℝ) * ∑ k : Fin 6, Complex.normSq (z k - z_bar) := by
    dsimp [z_bar]
    simp only [Fin.sum_univ_six, Complex.normSq_apply, Complex.add_re, Complex.add_im,
      Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im,
      Complex.one_re, Complex.one_im, Complex.div_ofNat_re, Complex.div_ofNat_im]
    ring
  refine ⟨h_id, ?_⟩
  rintro ⟨k₀, hk₀⟩
  have h_pos_k₀ : 0 < Complex.normSq (z k₀ - z_bar) :=
    Complex.normSq_pos.mpr (sub_ne_zero.mpr hk₀)
  have h_le_sum : Complex.normSq (z k₀ - z_bar) ≤ ∑ k : Fin 6, Complex.normSq (z k - z_bar) :=
    Finset.single_le_sum (f := fun k : Fin 6 => Complex.normSq (z k - z_bar))
      (fun k _ => Complex.normSq_nonneg _) (Finset.mem_univ k₀)
  linarith

/-- **Theorem 3 (Rigid-Wall Quartic Connected Ursell Cumulant Non-Triviality `S_4^c < 0`):**
    Whenever `0 < m2`, `m4 <= M^2 * m2`, and `M^2 < 3 * m2`, the connected 4th cumulant
    `s4c = m4 - 3 * m2^2` is strictly negative (`s4c < 0` and `s4c ≠ 0`), ruling out
    free-particle Gaussian collapse (`s4c = 0`). -/
theorem ym194_rigid_wall_quartic_ursell_cumulant_neg
    (m2 m4 M : ℝ) (hm2 : 0 < m2) (h_wall : m4 ≤ M ^ 2 * m2) (h_var : M ^ 2 < 3 * m2) :
    m4 - 3 * m2 ^ 2 ≤ m2 * (M ^ 2 - 3 * m2) ∧
    m4 - 3 * m2 ^ 2 < 0 ∧
    m4 - 3 * m2 ^ 2 ≠ 0 := by
  have h_le : m4 - 3 * m2 ^ 2 ≤ m2 * (M ^ 2 - 3 * m2) := by nlinarith
  have h_lt : m2 * (M ^ 2 - 3 * m2) < 0 := mul_neg_of_pos_of_neg hm2 (by linarith)
  exact ⟨h_le, lt_of_le_of_lt h_le h_lt, ne_of_lt (lt_of_le_of_lt h_le h_lt)⟩

end YangMillsBlueprint.Certificates
