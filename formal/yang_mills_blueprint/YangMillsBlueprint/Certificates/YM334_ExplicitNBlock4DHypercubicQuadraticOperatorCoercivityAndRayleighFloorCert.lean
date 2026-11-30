/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM333_ExplicitFin3SixPlane729PartitionFunctionAndPontryaginPiercingDerivationCert

/-!
# YM334: Explicit `N_blocks`-Block 4D Hypercubic Quadratic Operator Coercivity and Rayleigh Floors

Formalizes the finite-dimensional quadratic form coercivity on an arbitrary `N_blocks`-block
4D hypercubic torus (8 nearest-neighbor shifts `Fin 8` per block `b : Fin N_blocks`):
1. `ym334_explicit_n_block_4d_quadratic_operator_coercivity`:
   - Proves the Young/Cauchy–Schwarz pairwise lower bound `-(A_max * (x^2 + y^2) / 2) <= a * (x * y)`
     whenever `|a| <= A_max`.
   - Proves neighbor-shift `L^2` norm invariance `∑ b, v (nbr b d)^2 = blockNormSq N_blocks v`
     for every bijective shift `nbr · d : Fin N_blocks → Fin N_blocks`.
   - Proves the volume-uniform Gershgorin/Rayleigh lower bound:
     `(rho_int - 8 * A_max) * blockNormSq N_blocks v <= blockVaultQuadraticForm N_blocks rho_int A nbr v`.
2. `ym334_unit_exchange_and_fibonacci_rayleigh_floors_across_pontryagin_window`:
   - Across `p_w ∈ [5844 / 15625, 52 / 81]`, proves the unassisted unit-exchange Rayleigh floor
     `((1 / 81) * rho_int) * blockNormSq N_blocks v <= blockVaultQuadraticForm N_blocks rho_int A_unit nbr v`.
   - For golden ratio `phi > 0` (`phi^2 = phi + 1`) and Fibonacci-damped couplings
     `8 * |A_fib b d| <= (1 / phi^2) * rho_int`, proves the Fibonacci-damped Rayleigh floor
     `((1 / phi) * rho_int) * blockNormSq N_blocks v <= blockVaultQuadraticForm N_blocks rho_int A_fib nbr v`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Squared `L²` norm `‖v‖² = ∑_{b : Fin N_blocks} v(b)²` on the `N_blocks`-block space. -/
noncomputable def blockNormSq (N_blocks : ℕ) (v : Fin N_blocks → ℝ) : ℝ :=
  ∑ b : Fin N_blocks, v b ^ 2

/-- Explicit `N_blocks`-block 4D hypercubic quadratic operator `<v, H v>` with intra-block
    stiffness `rho_int` and 8 directional neighbor couplings `A b d` along `nbr b d`. -/
noncomputable def blockVaultQuadraticForm
    (N_blocks : ℕ) (rho_int : ℝ)
    (A : Fin N_blocks → Fin 8 → ℝ)
    (nbr : Fin N_blocks → Fin 8 → Fin N_blocks)
    (v : Fin N_blocks → ℝ) : ℝ :=
  (∑ b : Fin N_blocks, rho_int * v b ^ 2) +
    (∑ b : Fin N_blocks, ∑ d : Fin 8, A b d * (v b * v (nbr b d)))

/--
**Theorem 1 (`YM334` Explicit `N_blocks`-Block 4D Hypercubic Quadratic Operator Coercivity):**
Proves the Young inequality `-(A_max * (x^2 + y^2) / 2) <= a * (x * y)`, neighbor-shift `L^2`
norm invariance, and arbitrary-volume coercivity `(rho_int - 8 * A_max) * ‖v‖² <= <v, H v>`.
-/
theorem ym334_explicit_n_block_4d_quadratic_operator_coercivity
    (N_blocks : ℕ) (rho_int A_max : ℝ)
    (A : Fin N_blocks → Fin 8 → ℝ)
    (nbr : Fin N_blocks → Fin 8 → Fin N_blocks)
    (v : Fin N_blocks → ℝ)
    (h_bij : ∀ d : Fin 8, Function.Bijective (fun b => nbr b d))
    (hA : ∀ b : Fin N_blocks, ∀ d : Fin 8, |A b d| ≤ A_max) :
    (∀ a B x y : ℝ, |a| ≤ B → -(B * (x ^ 2 + y ^ 2) / 2) ≤ a * (x * y)) ∧
    (∀ d : Fin 8, (∑ b : Fin N_blocks, v (nbr b d) ^ 2) = blockNormSq N_blocks v) ∧
    (rho_int - 8 * A_max) * blockNormSq N_blocks v ≤
      blockVaultQuadraticForm N_blocks rho_int A nbr v := by
  have h_young : ∀ a B x y : ℝ, |a| ≤ B → -(B * (x ^ 2 + y ^ 2) / 2) ≤ a * (x * y) := by
    intro a B x y hab
    rcases abs_le.mp hab with ⟨h_lo, h_hi⟩
    have h1 : 0 ≤ (B + a) * (x + y) ^ 2 := mul_nonneg (by linarith) (sq_nonneg (x + y))
    have h2 : 0 ≤ (B - a) * (x - y) ^ 2 := mul_nonneg (by linarith) (sq_nonneg (x - y))
    have h_id : (B + a) * (x + y) ^ 2 + (B - a) * (x - y) ^ 2 =
        2 * B * (x ^ 2 + y ^ 2) + 4 * (a * (x * y)) := by ring
    linarith
  have h_shift : ∀ d : Fin 8, (∑ b : Fin N_blocks, v (nbr b d) ^ 2) = blockNormSq N_blocks v := by
    intro d
    dsimp [blockNormSq]
    exact Fintype.sum_bijective (fun b => nbr b d) (h_bij d)
      (fun b => v (nbr b d) ^ 2) (fun b => v b ^ 2) (fun _ => rfl)
  have h_diag : (∑ b : Fin N_blocks, rho_int * v b ^ 2) = rho_int * blockNormSq N_blocks v := by
    dsimp [blockNormSq]
    rw [← Finset.mul_sum]
  have h_off :
      -(8 * A_max * blockNormSq N_blocks v) ≤
        ∑ b : Fin N_blocks, ∑ d : Fin 8, A b d * (v b * v (nbr b d)) := by
    rw [Finset.sum_comm]
    have h_dir : ∀ d : Fin 8,
        -(A_max * blockNormSq N_blocks v) ≤
          ∑ b : Fin N_blocks, A b d * (v b * v (nbr b d)) := by
      intro d
      have h_pw : ∀ b ∈ (Finset.univ : Finset (Fin N_blocks)),
          -(A_max * (v b ^ 2 + v (nbr b d) ^ 2) / 2) ≤ A b d * (v b * v (nbr b d)) := by
        intro b _
        exact h_young (A b d) A_max (v b) (v (nbr b d)) (hA b d)
      have h_sum := Finset.sum_le_sum h_pw
      have h_lhs :
          (∑ b : Fin N_blocks, -(A_max * (v b ^ 2 + v (nbr b d) ^ 2) / 2)) =
            -(A_max * blockNormSq N_blocks v) := by
        simp only [Finset.sum_neg_distrib, ← Finset.sum_div, ← Finset.mul_sum,
          Finset.sum_add_distrib]
        rw [h_shift d]
        dsimp [blockNormSq]
        ring
      linarith
    have h_sum_d := Finset.sum_le_sum (fun d (_ : d ∈ (Finset.univ : Finset (Fin 8))) => h_dir d)
    have h_const_d :
        (∑ _d : Fin 8, -(A_max * blockNormSq N_blocks v)) =
          -(8 * A_max * blockNormSq N_blocks v) := by
      simp [Finset.sum_const, Finset.card_univ]
      ring
    linarith
  have h_coerc :
      (rho_int - 8 * A_max) * blockNormSq N_blocks v ≤
        blockVaultQuadraticForm N_blocks rho_int A nbr v := by
    dsimp [blockVaultQuadraticForm]
    linarith
  exact ⟨h_young, h_shift, h_coerc⟩

/--
**Theorem 2 (`YM334` Unit-Exchange `1/81` and Fibonacci `1/φ` Rayleigh Floors across Pontryagin Window):**
Certifies both the unit-exchange Rayleigh floor `((1/81) * rho_int) * ‖v‖² <= <v, H_unit v>`
and the Fibonacci-damped Rayleigh floor `((1/phi) * rho_int) * ‖v‖² <= <v, H_fib v>`
uniformly across `p_w ∈ [5844 / 15625, 52 / 81]`.
-/
theorem ym334_unit_exchange_and_fibonacci_rayleigh_floors_across_pontryagin_window
    (N_blocks : ℕ) (p_w rho_int phi : ℝ)
    (A_unit A_fib : Fin N_blocks → Fin 8 → ℝ)
    (nbr : Fin N_blocks → Fin 8 → Fin N_blocks)
    (v : Fin N_blocks → ℝ)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (h_rho_pos : 0 < rho_int)
    (h_phi_pos : 0 < phi)
    (h_golden : phi ^ 2 = phi + 1)
    (h_bij : ∀ d : Fin 8, Function.Bijective (fun b => nbr b d))
    (hA_unit : ∀ b : Fin N_blocks, ∀ d : Fin 8,
      |A_unit b d| ≤ |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| * rho_int)
    (hA_fib : ∀ b : Fin N_blocks, ∀ d : Fin 8,
      |A_fib b d| ≤ (1 / (8 * phi ^ 2)) * rho_int) :
    0 ≤ blockNormSq N_blocks v ∧
    ((1 / 81 : ℝ) * rho_int) * blockNormSq N_blocks v ≤
      blockVaultQuadraticForm N_blocks rho_int A_unit nbr v ∧
    ((1 / phi) * rho_int) * blockNormSq N_blocks v ≤
      blockVaultQuadraticForm N_blocks rho_int A_fib nbr v := by
  have h_norm_nonneg : 0 ≤ blockNormSq N_blocks v := by
    dsimp [blockNormSq]
    exact Finset.sum_nonneg (fun _ _ => sq_nonneg _)
  have h307 :=
    ym307_pontryagin_window_automatically_implies_vortex_basin_and_adjoint_eighth_bound
      p_w hp_low hp_high
  have h_abs_10_81 :
      |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| ≤ 10 / 81 :=
    abs_le.mpr ⟨h307.2.2.1, by linarith [h307.2.2.2.1]⟩
  have hA_unit_max : ∀ b : Fin N_blocks, ∀ d : Fin 8,
      |A_unit b d| ≤ ((10 / 81 : ℝ) * rho_int) := by
    intro b d
    have h_mul := mul_le_mul_of_nonneg_right h_abs_10_81 (le_of_lt h_rho_pos)
    exact le_trans (hA_unit b d) h_mul
  have h_unit_coerc :=
    (ym334_explicit_n_block_4d_quadratic_operator_coercivity
      N_blocks rho_int ((10 / 81 : ℝ) * rho_int) A_unit nbr v h_bij hA_unit_max).2.2
  have h_unit_floor :
      ((1 / 81 : ℝ) * rho_int) * blockNormSq N_blocks v ≤
        blockVaultQuadraticForm N_blocks rho_int A_unit nbr v := by
    have h_coeff : rho_int - 8 * ((10 / 81 : ℝ) * rho_int) = (1 / 81 : ℝ) * rho_int := by ring
    rwa [h_coeff] at h_unit_coerc
  have h_fib_coerc :=
    (ym334_explicit_n_block_4d_quadratic_operator_coercivity
      N_blocks rho_int ((1 / (8 * phi ^ 2)) * rho_int) A_fib nbr v h_bij hA_fib).2.2
  have h_phi_ne : phi ≠ 0 := ne_of_gt h_phi_pos
  have h_phi2_ne : phi ^ 2 ≠ 0 := pow_ne_zero 2 h_phi_ne
  have h_fib_id : 1 - 1 / phi ^ 2 = 1 / phi := by
    field_simp [h_phi_ne, h_phi2_ne]
    linarith [h_golden]
  have h_fib_coeff :
      rho_int - 8 * ((1 / (8 * phi ^ 2)) * rho_int) = (1 / phi) * rho_int := by
    have h_eq1 :
        rho_int - 8 * ((1 / (8 * phi ^ 2)) * rho_int) = (1 - 1 / phi ^ 2) * rho_int := by
      field_simp [h_phi2_ne]
    rw [h_eq1, h_fib_id]
  have h_fib_floor :
      ((1 / phi) * rho_int) * blockNormSq N_blocks v ≤
        blockVaultQuadraticForm N_blocks rho_int A_fib nbr v := by
    rwa [h_fib_coeff] at h_fib_coerc
  exact ⟨h_norm_nonneg, h_unit_floor, h_fib_floor⟩

#print axioms ym334_explicit_n_block_4d_quadratic_operator_coercivity
#print axioms ym334_unit_exchange_and_fibonacci_rayleigh_floors_across_pontryagin_window

end YangMillsBlueprint.Certificates
