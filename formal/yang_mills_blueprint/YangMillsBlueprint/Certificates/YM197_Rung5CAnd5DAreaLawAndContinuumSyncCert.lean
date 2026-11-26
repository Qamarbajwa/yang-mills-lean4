/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Topology.MetricSpace.Basic
import YangMillsBlueprint.Certificates.YM196_MultiplicativeLassoAndNonAbelianTwistBridgeCert

/-!
# YM197: Rung 5C & Rung 5D Concrete `SU(3)` Schur-Lasso Area Law, Square-Root-Free Defect-Twist
Floor, Simultaneous Coarse-IR Confinement-Uniqueness Window, and Synchronized Continuum Limit

Methodology Note: ai is being used as a tool.
Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedVariables false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators Matrix
open Filter Topology

/-- Primitive cube root of unity `ω₃ = -1/2 + i √3/2` for YM197 Schur's Lemma. -/
noncomputable def ym197Omega3 : ℂ := ⟨-1 / 2, Real.sqrt 3 / 2⟩

/-- `SU(3)` clock matrix `P = diag(1, ω₃, ω₃^2)`. -/
noncomputable def ym197ClockP : Matrix (Fin 3) (Fin 3) ℂ :=
  Matrix.of ![![1, 0, 0], ![0, ym197Omega3, 0], ![0, 0, ym197Omega3 ^ 2]]

/-- `SU(3)` cyclic shift matrix `Q`. -/
def ym197ShiftQ : Matrix (Fin 3) (Fin 3) ℂ :=
  Matrix.of ![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]]

/-- 1. CONCRETE `SU(3)` CLOCK-SHIFT SCHUR'S LEMMA & `R x T` LASSO EXPONENTIAL AREA LAW (`0` AXIOMS): -/
theorem ym197_su3_clock_shift_schur_lemma_and_lasso_area_law :
    (∀ (M : Matrix (Fin 3) (Fin 3) ℂ),
      M * ym197ClockP = ym197ClockP * M →
      M * ym197ShiftQ = ym197ShiftQ * M →
      M = (tr3 M / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ)) ∧
    (∀ (R T : ℕ) (r_F : ℝ) (L : List (Matrix (Fin 3) (Fin 3) ℂ)),
      0 < r_F → r_F < 1 →
      L.length = R * T →
      (∀ M ∈ L, M * ym197ClockP = ym197ClockP * M ∧ M * ym197ShiftQ = ym197ShiftQ * M ∧ ‖tr3 M‖ ≤ 3 * r_F) →
      let σ_lat := -Real.log r_F
      0 < σ_lat ∧
      ‖tr3 L.prod‖ ≤ 3 * Real.exp (-(σ_lat * (R : ℝ) * (T : ℝ)))) := by
  have h_schur : ∀ (M : Matrix (Fin 3) (Fin 3) ℂ),
      M * ym197ClockP = ym197ClockP * M →
      M * ym197ShiftQ = ym197ShiftQ * M →
      M = (tr3 M / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
    intro M hMP hMQ
    have hs3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
    have hω_ne1 : ym197Omega3 - 1 ≠ 0 := by
      intro h; have hre := congrArg Complex.re h; simp [ym197Omega3] at hre; linarith
    have hω_ne0 : ym197Omega3 ≠ 0 := by
      intro h; have hre := congrArg Complex.re h; simp [ym197Omega3] at hre
    have hω2_ne1 : ym197Omega3 ^ 2 - 1 ≠ 0 := by
      intro h; have hre := congrArg Complex.re h
      simp only [ym197Omega3, sq, Complex.sub_re, Complex.mul_re, Complex.one_re, Complex.zero_re] at hre
      nlinarith [hs3]
    have hd01 : M 0 0 = M 1 1 := by
      have e := congrFun (congrFun hMQ 0) 1
      simpa [ym197ShiftQ, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three] using e
    have hd12 : M 1 1 = M 2 2 := by
      have e := congrFun (congrFun hMQ 1) 2
      simpa [ym197ShiftQ, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three] using e
    have m01 : M 0 1 = 0 := by
      have e := congrFun (congrFun hMP 0) 1
      simp only [ym197ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add, one_mul] at e
      exact (mul_eq_zero.mp (show M 0 1 * (ym197Omega3 - 1) = 0 by linear_combination e)).resolve_right hω_ne1
    have m10 : M 1 0 = 0 := by
      have e := congrFun (congrFun hMP 1) 0
      simp only [ym197ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add, mul_one] at e
      exact (mul_eq_zero.mp (show M 1 0 * (ym197Omega3 - 1) = 0 by linear_combination -e)).resolve_right hω_ne1
    have m02 : M 0 2 = 0 := by
      have e := congrFun (congrFun hMP 0) 2
      simp only [ym197ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add, one_mul] at e
      exact (mul_eq_zero.mp (show M 0 2 * (ym197Omega3 ^ 2 - 1) = 0 by linear_combination e)).resolve_right hω2_ne1
    have m20 : M 2 0 = 0 := by
      have e := congrFun (congrFun hMP 2) 0
      simp only [ym197ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add, mul_one] at e
      exact (mul_eq_zero.mp (show M 2 0 * (ym197Omega3 ^ 2 - 1) = 0 by linear_combination -e)).resolve_right hω2_ne1
    have m12 : M 1 2 = 0 := by
      have e := congrFun (congrFun hMP 1) 2
      simp only [ym197ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add] at e
      have hz : M 1 2 * ym197Omega3 = 0 :=
        (mul_eq_zero.mp (show (M 1 2 * ym197Omega3) * (ym197Omega3 - 1) = 0 by linear_combination e)).resolve_right hω_ne1
      exact (mul_eq_zero.mp hz).resolve_right hω_ne0
    have m21 : M 2 1 = 0 := by
      have e := congrFun (congrFun hMP 2) 1
      simp only [ym197ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add] at e
      have hz : M 2 1 * ym197Omega3 = 0 :=
        (mul_eq_zero.mp (show (M 2 1 * ym197Omega3) * (ym197Omega3 - 1) = 0 by linear_combination -e)).resolve_right hω_ne1
      exact (mul_eq_zero.mp hz).resolve_right hω_ne0
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [tr3, Fin.sum_univ_three, hd01, hd12, m01, m10, m02, m20, m12, m21] <;> ring
  refine ⟨h_schur, ?_⟩
  intro R T r_F L hr_pos hr_lt1 hlen hAll σ_lat
  have hσ_pos : 0 < σ_lat := by dsimp [σ_lat]; linarith [Real.log_neg hr_pos hr_lt1]
  have h_list : ∀ (Ls : List (Matrix (Fin 3) (Fin 3) ℂ)),
      (∀ M ∈ Ls, M * ym197ClockP = ym197ClockP * M ∧ M * ym197ShiftQ = ym197ShiftQ * M ∧ ‖tr3 M‖ ≤ 3 * r_F) →
      Ls.prod = ((Ls.map (fun M => tr3 M / 3)).prod) • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧
      ‖(Ls.map (fun M => tr3 M / 3)).prod‖ ≤ r_F ^ Ls.length := by
    intro Ls
    induction Ls with
    | nil => intro _; simp
    | cons M Ms ih =>
      intro hMs
      have hM := hMs M List.mem_cons_self
      have h_rest := ih (fun N hN => hMs N (List.mem_cons_of_mem M hN))
      have hM_eq := h_schur M hM.1 hM.2.1
      have h_prod_eq : (M :: Ms).prod =
          (((M :: Ms).map (fun N => tr3 N / 3)).prod) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
        rw [List.prod_cons, List.map_cons, List.prod_cons, h_rest.1]
        conv_lhs => rw [hM_eq]
        rw [smul_mul_smul, one_mul]
      have h_div_norm : ‖tr3 M / 3‖ ≤ r_F := by
        rw [norm_div, Complex.norm_ofNat]; linarith [hM.2.2]
      have h_norm_prod : ‖((M :: Ms).map (fun N => tr3 N / 3)).prod‖ ≤ r_F ^ (M :: Ms).length := by
        rw [List.map_cons, List.prod_cons, List.length_cons, pow_succ', norm_mul]
        exact mul_le_mul h_div_norm h_rest.2 (norm_nonneg _) (le_of_lt hr_pos)
      exact ⟨h_prod_eq, h_norm_prod⟩
  have hL := h_list L hAll
  have h_tr_prod : tr3 L.prod = 3 * (L.map (fun M => tr3 M / 3)).prod := by
    rw [hL.1]; simp [tr3, Fin.sum_univ_three]
  have h_exp_eq : r_F ^ (R * T) = Real.exp (-(σ_lat * (R : ℝ) * (T : ℝ))) := by
    dsimp [σ_lat]
    have h_alg : -((-Real.log r_F) * (R : ℝ) * (T : ℝ)) = ((R * T : ℕ) : ℝ) * Real.log r_F := by
      push_cast; ring
    rw [h_alg, Real.exp_nat_mul, Real.exp_log hr_pos]
  refine ⟨hσ_pos, ?_⟩
  rw [h_tr_prod, norm_mul, Complex.norm_ofNat, ← h_exp_eq, ← hlen]
  exact mul_le_mul_of_nonneg_left hL.2 (by norm_num)

/-- 2. SQUARE-ROOT-FREE POINTWISE NON-ABELIAN DEFECT-TWIST FLOOR (`d(AB) >= (1/24)||AB - BA||_F^2`): -/
theorem ym197_unitary3_plaquette_defect_rational_twist_floor
    (A B : Matrix (Fin 3) (Fin 3) ℂ) (hA : IsUnitary3 A) (hB : IsUnitary3 B) :
    let t := frobNormSq3 (A * B - B * A)
    t ≤ 12 ∧
    (tr3 (A * B)).re ≤ 3 - (1 / 8 : ℝ) * t ∧
    (1 / 24 : ℝ) * t ≤ 1 - (1 / 3 : ℝ) * (tr3 (A * B)).re := by
  intro t
  have hU : IsUnitary3 (A * B) := isUnitary3_mul hA hB
  have hBA : IsUnitary3 (B * A) := isUnitary3_mul hB hA
  have hnU : frobNormSq3 (A * B) = 3 := frobNormSq3_eq_three_of_unitary hU
  have hnBA : frobNormSq3 (B * A) = 3 := frobNormSq3_eq_three_of_unitary hBA
  have h_par : frobNormSq3 (A * B + B * A) + t = 2 * (frobNormSq3 (A * B) + frobNormSq3 (B * A)) := by
    dsimp [t]
    simp only [frobNormSq3, Matrix.add_apply, Matrix.sub_apply, Fin.sum_univ_three,
      Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.sub_re, Complex.sub_im]
    ring
  have h_add_nn : 0 ≤ frobNormSq3 (A * B + B * A) :=
    Finset.sum_nonneg (fun i _ => Finset.sum_nonneg (fun j _ => Complex.normSq_nonneg _))
  have ht_le12 : t ≤ 12 := by linarith [h_par, hnU, hnBA, h_add_nn]
  have hc := (ym196_unitary3_cyclic_parallelogram_twist_contraction A B hA hB).2.2.1
  have h_re_sq : (tr3 (A * B)).re ^ 2 ≤ Complex.normSq (tr3 (A * B)) := by
    rw [Complex.normSq_apply]; nlinarith [sq_nonneg (tr3 (A * B)).im]
  have h_maj_sq : 9 - (3 / 4 : ℝ) * t ≤ (3 - (1 / 8 : ℝ) * t) ^ 2 := by
    have hsq : 0 ≤ ((1 / 8 : ℝ) * t) ^ 2 := sq_nonneg _
    linarith [show (3 - (1 / 8 : ℝ) * t) ^ 2 = (9 - (3 / 4 : ℝ) * t) + ((1 / 8 : ℝ) * t) ^ 2 by ring]
  have h_sq_le : (tr3 (A * B)).re ^ 2 ≤ (3 - (1 / 8 : ℝ) * t) ^ 2 := le_trans h_re_sq (le_trans hc h_maj_sq)
  have h_rhs_pos : 0 < 3 - (1 / 8 : ℝ) * t := by linarith
  have h_re_le : (tr3 (A * B)).re ≤ 3 - (1 / 8 : ℝ) * t := by nlinarith [h_sq_le, h_rhs_pos]
  exact ⟨ht_le12, h_re_le, by linarith [h_re_le]⟩

/-- 3. SIMULTANEOUS COARSE-IR WINDOW & SYNCHRONIZED CONTINUUM LIMIT (`m_lat / sqrt(σ_lat) -> c_sync > 0`): -/
theorem ym197_simultaneous_ir_anchor_and_continuum_sync_tendsto
    (K_seq : ℕ → ℕ)
    (m₀ σ₀ : ℝ) (hm₀ : 0 < m₀) (hσ₀ : 0 < σ₀)
    (δ_m δ_σ : ℕ → ℝ)
    (hδm : Tendsto δ_m atTop (nhds 0))
    (hδσ : Tendsto δ_σ atTop (nhds 0))
    (hσ_pos : ∀ n : ℕ, 0 < σ₀ + δ_σ n) :
    let β₀ : ℝ := 1 / 30000
    let σ_OS₀ := -Real.log (β₀ * Real.exp (2 * β₀))
    let m_Dob₀ := -Real.log (11520 * Real.exp (160 * β₀) * β₀)
    let m_lat : ℕ → ℝ := fun n => (m₀ + δ_m n) / ((2 : ℝ) ^ (K_seq n))
    let σ_lat : ℕ → ℝ := fun n => (σ₀ + δ_σ n) / ((4 : ℝ) ^ (K_seq n))
    let c_sync : ℝ := m₀ / Real.sqrt σ₀
    0 < σ_OS₀ ∧
    0 < m_Dob₀ ∧
    0 < m_Dob₀ / Real.sqrt σ_OS₀ ∧
    0 < c_sync ∧
    Tendsto (fun n : ℕ => m_lat n / Real.sqrt (σ_lat n)) atTop (nhds c_sync) := by
  intro β₀ σ_OS₀ m_Dob₀ m_lat σ_lat c_sync
  have hexp_m2 : (1 / 2 : ℝ) ≤ Real.exp (-(2 * β₀)) := by
    have ha := Real.add_one_le_exp (-(2 * β₀)); dsimp [β₀] at ha ⊢; linarith
  have hexp_p2 : Real.exp (2 * β₀) ≤ 2 := by
    have hp : 0 < Real.exp (2 * β₀) := Real.exp_pos _
    have hprod : (1 / 2 : ℝ) * Real.exp (2 * β₀) ≤ 1 := by
      calc (1 / 2 : ℝ) * Real.exp (2 * β₀)
        _ ≤ Real.exp (-(2 * β₀)) * Real.exp (2 * β₀) := mul_le_mul_of_nonneg_right hexp_m2 (le_of_lt hp)
        _ = Real.exp (-(2 * β₀) + 2 * β₀) := (Real.exp_add _ _).symm
        _ = 1 := by simp
    calc Real.exp (2 * β₀)
      _ = 2 * ((1 / 2 : ℝ) * Real.exp (2 * β₀)) := by ring
      _ ≤ 2 * 1 := mul_le_mul_of_nonneg_left hprod (by norm_num)
      _ = 2 := by ring
  have hσ_OS_pos : 0 < σ_OS₀ := by
    dsimp [σ_OS₀]
    have hp : 0 < β₀ * Real.exp (2 * β₀) := mul_pos (by dsimp [β₀]; norm_num) (Real.exp_pos _)
    have hlt : β₀ * Real.exp (2 * β₀) < 1 := by dsimp [β₀] at hexp_p2 ⊢; nlinarith
    linarith [Real.log_neg hp hlt]
  have hexp_m160 : (1 / 2 : ℝ) ≤ Real.exp (-(160 * β₀)) := by
    have ha := Real.add_one_le_exp (-(160 * β₀)); dsimp [β₀] at ha ⊢; linarith
  have hexp_p160 : Real.exp (160 * β₀) ≤ 2 := by
    have hp : 0 < Real.exp (160 * β₀) := Real.exp_pos _
    have hprod : (1 / 2 : ℝ) * Real.exp (160 * β₀) ≤ 1 := by
      calc (1 / 2 : ℝ) * Real.exp (160 * β₀)
        _ ≤ Real.exp (-(160 * β₀)) * Real.exp (160 * β₀) := mul_le_mul_of_nonneg_right hexp_m160 (le_of_lt hp)
        _ = Real.exp (-(160 * β₀) + 160 * β₀) := (Real.exp_add _ _).symm
        _ = 1 := by simp
    calc Real.exp (160 * β₀)
      _ = 2 * ((1 / 2 : ℝ) * Real.exp (160 * β₀)) := by ring
      _ ≤ 2 * 1 := mul_le_mul_of_nonneg_left hprod (by norm_num)
      _ = 2 := by ring
  have hm_Dob_pos : 0 < m_Dob₀ := by
    dsimp [m_Dob₀]
    have hp : 0 < 11520 * Real.exp (160 * β₀) * β₀ :=
      mul_pos (mul_pos (by norm_num) (Real.exp_pos _)) (by dsimp [β₀]; norm_num)
    have hlt : 11520 * Real.exp (160 * β₀) * β₀ < 1 := by dsimp [β₀] at hexp_p160 ⊢; nlinarith
    linarith [Real.log_neg hp hlt]
  have h_ratio_eq : ∀ n : ℕ, m_lat n / Real.sqrt (σ_lat n) = (m₀ + δ_m n) / Real.sqrt (σ₀ + δ_σ n) := by
    intro n
    dsimp [m_lat, σ_lat]
    have h2K_pos : 0 < (2 : ℝ) ^ (K_seq n) := by positivity
    have h4_eq : (4 : ℝ) ^ (K_seq n) = ((2 : ℝ) ^ (K_seq n)) ^ 2 := by
      calc (4 : ℝ) ^ (K_seq n) = ((2 : ℝ) ^ 2) ^ (K_seq n) := by norm_num
        _ = (2 : ℝ) ^ (2 * K_seq n) := (pow_mul 2 2 (K_seq n)).symm
        _ = (2 : ℝ) ^ (K_seq n * 2) := by rw [mul_comm]
        _ = ((2 : ℝ) ^ (K_seq n)) ^ 2 := pow_mul 2 (K_seq n) 2
    rw [Real.sqrt_div (le_of_lt (hσ_pos n)), h4_eq, Real.sqrt_sq (le_of_lt h2K_pos)]
    have hs_ne : Real.sqrt (σ₀ + δ_σ n) ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (hσ_pos n))
    have h2_ne : (2 : ℝ) ^ (K_seq n) ≠ 0 := ne_of_gt h2K_pos
    field_simp [hs_ne, h2_ne]
  have h_num : Tendsto (fun n : ℕ => m₀ + δ_m n) atTop (nhds m₀) := by
    simpa using (tendsto_const_nhds (x := m₀)).add hδm
  have h_den_in : Tendsto (fun n : ℕ => σ₀ + δ_σ n) atTop (nhds σ₀) := by
    simpa using (tendsto_const_nhds (x := σ₀)).add hδσ
  have h_den : Tendsto (fun n : ℕ => Real.sqrt (σ₀ + δ_σ n)) atTop (nhds (Real.sqrt σ₀)) :=
    (Real.continuous_sqrt.tendsto σ₀).comp h_den_in
  have hc_pos : 0 < c_sync := div_pos hm₀ (Real.sqrt_pos.mpr hσ₀)
  refine ⟨hσ_OS_pos, hm_Dob_pos, div_pos hm_Dob_pos (Real.sqrt_pos.mpr hσ_OS_pos), hc_pos, ?_⟩
  rw [funext h_ratio_eq]
  exact Tendsto.div h_num h_den (ne_of_gt (Real.sqrt_pos.mpr hσ₀))

end YangMillsBlueprint.Certificates
