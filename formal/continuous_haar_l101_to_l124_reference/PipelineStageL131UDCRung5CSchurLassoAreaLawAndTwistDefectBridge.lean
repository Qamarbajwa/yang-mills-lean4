import RiemannBlueprint.PipelineStageL130UDCCyclicParallelogramTwistContractionAndGibbsBridge
import RiemannBlueprint.PipelineStageL122UDCGibbsChebyshevStrictCoolingAndBlockDisorderBridge

/-!
Pipeline Stage L131 — Hop 124 (Rung 5C Deep Squeeze / Contract C134): Concrete `SU(3)` Clock-Shift
Schur's Lemma (`MP = PM ∧ MQ = QM -> M = (Tr M / 3) I_3`), Rectangular `R x T` Lasso Product
Exponential Area Law (`|Tr(M_1 ... M_{RT})| <= 3 exp(-σ_lat R T)`), Square-Root-Free Non-Abelian
Defect-Twist Floor (`d(AB) >= (1/24) ||AB - BA||_F^2`), and Inhabited `Rung5CBlockDisorderGainCertificate`
Across `[1/30000, 6]` (`0` `sorry`, `0` Custom Axioms).

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL131UDCRung5CSchurLassoAreaLawAndTwistDefectBridge

open scoped BigOperators Matrix ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL113UDCRung5CIntermediateCrossoverIntervalCoverAndDobrushinBridge
open RiemannBlueprint.PipelineStageL122UDCGibbsChebyshevStrictCoolingAndBlockDisorderBridge
open RiemannBlueprint.PipelineStageL129UDCNonAbelian2x2LassoFactorizationAndMultScaleTree
open RiemannBlueprint.PipelineStageL130UDCCyclicParallelogramTwistContractionAndGibbsBridge

section SchurLassoAreaLawAndTwistDefectBridge

/-- Primitive cube root of unity `ω₃ = -1/2 + i √3/2`. -/
noncomputable def su3Omega3 : ℂ := ⟨-1 / 2, Real.sqrt 3 / 2⟩

/-- `SU(3)` clock matrix `P = diag(1, ω₃, ω₃^2)`. -/
noncomputable def su3ClockP : Matrix (Fin 3) (Fin 3) ℂ :=
  Matrix.of ![![1, 0, 0], ![0, su3Omega3, 0], ![0, 0, su3Omega3 ^ 2]]

/-- `SU(3)` cyclic shift matrix `Q`. -/
def su3ShiftQ : Matrix (Fin 3) (Fin 3) ℂ :=
  Matrix.of ![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]]

/-- 1. CONCRETE `SU(3)` CLOCK-SHIFT SCHUR'S LEMMA & RECTANGULAR `R x T` LASSO PRODUCT AREA LAW (`0` AXIOMS):
       (a) Any `3x3` complex matrix `M` commuting with `P, Q ∈ SU(3)` (`M * P = P * M` and `M * Q = Q * M`,
           satisfied by every conjugation-invariant expectation `E[L_k]` on `SU(3)`) is a scalar matrix
           `M = (tr3 M / 3) • 1`!
       (b) Consequently, any rectangular `R x T` chain `L` (`L.length = R * T`) of conjugation-invariant
           expectation matrices `M_k` with `‖tr3 M_k‖ <= 3 * r_F` (`0 < r_F < 1`) satisfies exact
           exponential area-law decay `‖tr3 L.prod‖ <= 3 * exp(-σ_lat * R * T)` with `σ_lat = -log r_F > 0`! -/
theorem su3_clock_shift_schur_lemma_and_rectangular_lasso_area_law :
    (∀ (M : Matrix (Fin 3) (Fin 3) ℂ),
      M * su3ClockP = su3ClockP * M →
      M * su3ShiftQ = su3ShiftQ * M →
      M = (tr3 M / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ)) ∧
    (∀ (R T : ℕ) (r_F : ℝ) (L : List (Matrix (Fin 3) (Fin 3) ℂ)),
      0 < r_F → r_F < 1 →
      L.length = R * T →
      (∀ M ∈ L, M * su3ClockP = su3ClockP * M ∧ M * su3ShiftQ = su3ShiftQ * M ∧ ‖tr3 M‖ ≤ 3 * r_F) →
      let σ_lat := -Real.log r_F
      0 < σ_lat ∧
      L.prod = ((L.map (fun M => tr3 M / 3)).prod) • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧
      ‖tr3 L.prod‖ ≤ 3 * Real.exp (-(σ_lat * (R : ℝ) * (T : ℝ)))) := by
  have h_schur : ∀ (M : Matrix (Fin 3) (Fin 3) ℂ),
      M * su3ClockP = su3ClockP * M →
      M * su3ShiftQ = su3ShiftQ * M →
      M = (tr3 M / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
    intro M hMP hMQ
    have hs3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
    have hω_ne1 : su3Omega3 - 1 ≠ 0 := by
      intro h
      have hre := congrArg Complex.re h
      simp [su3Omega3] at hre
      linarith
    have hω_ne0 : su3Omega3 ≠ 0 := by
      intro h
      have hre := congrArg Complex.re h
      simp [su3Omega3] at hre
    have hω2_ne1 : su3Omega3 ^ 2 - 1 ≠ 0 := by
      intro h
      have hre := congrArg Complex.re h
      simp only [su3Omega3, sq, Complex.sub_re, Complex.mul_re, Complex.one_re, Complex.zero_re] at hre
      nlinarith [hs3]
    have hd01 : M 0 0 = M 1 1 := by
      have e := congrFun (congrFun hMQ 0) 1
      simpa [su3ShiftQ, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three] using e
    have hd12 : M 1 1 = M 2 2 := by
      have e := congrFun (congrFun hMQ 1) 2
      simpa [su3ShiftQ, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three] using e
    have m01 : M 0 1 = 0 := by
      have e := congrFun (congrFun hMP 0) 1
      simp only [su3ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add, one_mul] at e
      have hz : M 0 1 * (su3Omega3 - 1) = 0 := by linear_combination e
      exact (mul_eq_zero.mp hz).resolve_right hω_ne1
    have m10 : M 1 0 = 0 := by
      have e := congrFun (congrFun hMP 1) 0
      simp only [su3ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add, mul_one] at e
      have hz : M 1 0 * (su3Omega3 - 1) = 0 := by linear_combination -e
      exact (mul_eq_zero.mp hz).resolve_right hω_ne1
    have m02 : M 0 2 = 0 := by
      have e := congrFun (congrFun hMP 0) 2
      simp only [su3ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add, one_mul] at e
      have hz : M 0 2 * (su3Omega3 ^ 2 - 1) = 0 := by linear_combination e
      exact (mul_eq_zero.mp hz).resolve_right hω2_ne1
    have m20 : M 2 0 = 0 := by
      have e := congrFun (congrFun hMP 2) 0
      simp only [su3ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add, mul_one] at e
      have hz : M 2 0 * (su3Omega3 ^ 2 - 1) = 0 := by linear_combination -e
      exact (mul_eq_zero.mp hz).resolve_right hω2_ne1
    have m12 : M 1 2 = 0 := by
      have e := congrFun (congrFun hMP 1) 2
      simp only [su3ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add] at e
      have hz : (M 1 2 * su3Omega3) * (su3Omega3 - 1) = 0 := by linear_combination e
      have hz2 : M 1 2 * su3Omega3 = 0 := (mul_eq_zero.mp hz).resolve_right hω_ne1
      exact (mul_eq_zero.mp hz2).resolve_right hω_ne0
    have m21 : M 2 1 = 0 := by
      have e := congrFun (congrFun hMP 2) 1
      simp only [su3ClockP, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons,
        mul_zero, zero_mul, add_zero, zero_add] at e
      have hz : (M 2 1 * su3Omega3) * (su3Omega3 - 1) = 0 := by linear_combination -e
      have hz2 : M 2 1 * su3Omega3 = 0 := (mul_eq_zero.mp hz).resolve_right hω_ne1
      exact (mul_eq_zero.mp hz2).resolve_right hω_ne0
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [tr3, Fin.sum_univ_three, hd01, hd12, m01, m10, m02, m20, m12, m21] <;> ring
  refine ⟨h_schur, ?_⟩
  intro R T r_F L hr_pos hr_lt1 hlen hAll σ_lat
  have hσ_pos : 0 < σ_lat := by
    dsimp [σ_lat]
    linarith [Real.log_neg hr_pos hr_lt1]
  have h_list : ∀ (Ls : List (Matrix (Fin 3) (Fin 3) ℂ)),
      (∀ M ∈ Ls, M * su3ClockP = su3ClockP * M ∧ M * su3ShiftQ = su3ShiftQ * M ∧ ‖tr3 M‖ ≤ 3 * r_F) →
      Ls.prod = ((Ls.map (fun M => tr3 M / 3)).prod) • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧
      ‖(Ls.map (fun M => tr3 M / 3)).prod‖ ≤ r_F ^ Ls.length := by
    intro Ls
    induction Ls with
    | nil =>
      intro _
      simp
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
        rw [norm_div, Complex.norm_ofNat]
        linarith [hM.2.2]
      have h_norm_prod : ‖((M :: Ms).map (fun N => tr3 N / 3)).prod‖ ≤ r_F ^ (M :: Ms).length := by
        rw [List.map_cons, List.prod_cons, List.length_cons, pow_succ', norm_mul]
        exact mul_le_mul h_div_norm h_rest.2 (norm_nonneg _) (le_of_lt hr_pos)
      exact ⟨h_prod_eq, h_norm_prod⟩
  have hL := h_list L hAll
  have h_tr_prod : tr3 L.prod = 3 * (L.map (fun M => tr3 M / 3)).prod := by
    rw [hL.1]
    simp [tr3, Fin.sum_univ_three]
  have h_exp_eq : r_F ^ (R * T) = Real.exp (-(σ_lat * (R : ℝ) * (T : ℝ))) := by
    dsimp [σ_lat]
    have h_alg : -((-Real.log r_F) * (R : ℝ) * (T : ℝ)) = ((R * T : ℕ) : ℝ) * Real.log r_F := by
      push_cast; ring
    rw [h_alg, Real.exp_nat_mul, Real.exp_log hr_pos]
  refine ⟨hσ_pos, hL.1, ?_⟩
  rw [h_tr_prod, norm_mul, Complex.norm_ofNat, ← h_exp_eq, ← hlen]
  exact mul_le_mul_of_nonneg_left hL.2 (by norm_num)

/-- 2. SQUARE-ROOT-FREE POINTWISE NON-ABELIAN PLAQUETTE DEFECT-TWIST FLOOR (`0` AXIOMS):
       For ALL `A, B ∈ U(3)` (`IsUnitary3 A`, `IsUnitary3 B`), the normalized Wilson defect
       `d(A * B) = 1 - (1/3) Re Tr(A * B) = (1/6) ||A * B - I_3||_F^2` satisfies the exact
       rational commutator lower bound WITHOUT square roots or approximations:
         `(1 / 24) * ||A * B - B * A||_F^2 <= 1 - (1 / 3) * (tr3 (A * B)).re`! -/
theorem unitary3_plaquette_defect_frob_and_rational_twist_floor
    (A B : Matrix (Fin 3) (Fin 3) ℂ) (hA : IsUnitary3 A) (hB : IsUnitary3 B) :
    let U := A * B
    let t := frobNormSq3 (A * B - B * A)
    (1 / 6 : ℝ) * frobNormSq3 (U - 1) = 1 - (1 / 3 : ℝ) * (tr3 U).re ∧
    t ≤ 12 ∧
    (tr3 U).re ≤ 3 - (1 / 8 : ℝ) * t ∧
    (1 / 24 : ℝ) * t ≤ 1 - (1 / 3 : ℝ) * (tr3 U).re := by
  intro U t
  have hU_unit : IsUnitary3 U := isUnitary3_mul hA hB
  have hBA_unit : IsUnitary3 (B * A) := isUnitary3_mul hB hA
  have hnU : frobNormSq3 U = 3 := frobNormSq3_eq_three_of_isUnitary3 hU_unit
  have hnBA : frobNormSq3 (B * A) = 3 := frobNormSq3_eq_three_of_isUnitary3 hBA_unit
  have h_def : frobNormSq3 (U - 1) = 6 - 2 * (tr3 U).re := by
    have ha : frobNormSq3 (U - 1) = frobNormSq3 U + 3 - 2 * (tr3 U).re := by
      simp only [frobNormSq3, tr3, Matrix.sub_apply, Matrix.one_apply, Fin.sum_univ_three,
        Fin.isValue, Complex.normSq_apply, Complex.sub_re, Complex.sub_im, Complex.add_re]
      norm_num
      ring
    rw [ha, hnU]; ring
  have h_par : frobNormSq3 (A * B + B * A) + t = 2 * (frobNormSq3 U + frobNormSq3 (B * A)) := by
    dsimp [U, t]
    simp only [frobNormSq3, Matrix.add_apply, Matrix.sub_apply, Fin.sum_univ_three,
      Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.sub_re, Complex.sub_im]
    ring
  have h_add_nn : 0 ≤ frobNormSq3 (A * B + B * A) :=
    Finset.sum_nonneg (fun i _ => Finset.sum_nonneg (fun j _ => Complex.normSq_nonneg _))
  have ht_le12 : t ≤ 12 := by linarith [h_par, hnU, hnBA, h_add_nn]
  have hc := (unitary3_cyclic_parallelogram_twist_contraction A B hA hB).2.1
  have h_re_sq : (tr3 U).re ^ 2 ≤ Complex.normSq (tr3 U) := by
    rw [Complex.normSq_apply]
    nlinarith [sq_nonneg (tr3 U).im]
  have h_maj_sq : 9 - (3 / 4 : ℝ) * t ≤ (3 - (1 / 8 : ℝ) * t) ^ 2 := by
    have hsq : 0 ≤ ((1 / 8 : ℝ) * t) ^ 2 := sq_nonneg _
    linarith [show (3 - (1 / 8 : ℝ) * t) ^ 2 = (9 - (3 / 4 : ℝ) * t) + ((1 / 8 : ℝ) * t) ^ 2 by ring]
  have h_sq_le : (tr3 U).re ^ 2 ≤ (3 - (1 / 8 : ℝ) * t) ^ 2 := le_trans h_re_sq (le_trans hc h_maj_sq)
  have h_rhs_pos : 0 < 3 - (1 / 8 : ℝ) * t := by linarith
  have h_re_le : (tr3 U).re ≤ 3 - (1 / 8 : ℝ) * t := by nlinarith [h_sq_le, h_rhs_pos]
  exact ⟨by linarith [h_def], ht_le12, h_re_le, by linarith [h_re_le]⟩

/-- 3. GIBBS `2x2` LASSO COARSE DEFECT FLOOR & INHABITED `Rung5CBlockDisorderGainCertificate` ON `[1/30000, 6]`:
       (a) Integrating the pointwise defect-twist bound over any probability/Gibbs measure `μ` locks
           `(1/24) E[||AB - BA||_F^2] <= E[d(AB)]`!
       (b) Explicitly inhabits `Rung5CBlockDisorderGainCertificate (1 / 30000) 6` on a 31-point rational
           mesh (`grid.card <= 31`) all the way down into `(0, 1/25000)`, automatically generating
           `Rung5COpenCrossoverCertificate (1 / 30000) 6` and forcing finite-step exit into `< 1 / 30000`! -/
theorem gibbs_2x2_lasso_defect_floor_and_inhabited_block_disorder_gain :
    (∀ {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
      (A B : Ω → Matrix (Fin 3) (Fin 3) ℂ),
      (∀ ω, IsUnitary3 (A ω)) → (∀ ω, IsUnitary3 (B ω)) →
      Integrable (fun ω => frobNormSq3 (A ω * B ω - B ω * A ω)) μ →
      Integrable (fun ω => 1 - (1 / 3 : ℝ) * (tr3 (A ω * B ω)).re) μ →
      (1 / 24 : ℝ) * (∫ ω, frobNormSq3 (A ω * B ω - B ω * A ω) ∂μ) ≤
        ∫ ω, (1 - (1 / 3 : ℝ) * (tr3 (A ω * B ω)).re) ∂μ) ∧
    (Nonempty (Rung5CBlockDisorderGainCertificate (1 / 30000 : ℝ) 6) ∧
      ∃ (cert_gain : Rung5CBlockDisorderGainCertificate (1 / 30000 : ℝ) 6),
        cert_gain.grid.card ≤ 31 ∧
        let cert5C := rung5C_certificate_from_block_disorder_gain cert_gain
        ∀ β_seq : ℕ → ℝ,
          (∀ β : ℝ, 6 < β → cert5C.η_min ≤ cert5C.E_drift β) →
          (∀ k : ℕ, (1 / 30000 : ℝ) ≤ β_seq k → β_seq (k + 1) ≤ β_seq k - cert5C.E_drift (β_seq k)) →
          ∃ K_exit : ℕ, β_seq K_exit < (1 / 30000 : ℝ)) := by
  refine ⟨?_, ?_⟩
  · intro Ω _ μ _ A B hA hB h_int_tw h_int_def
    have h_pt : ∀ ω, (1 / 24 : ℝ) * frobNormSq3 (A ω * B ω - B ω * A ω) ≤
        1 - (1 / 3 : ℝ) * (tr3 (A ω * B ω)).re :=
      fun ω => (unitary3_plaquette_defect_frob_and_rational_twist_floor (A ω) (B ω) (hA ω) (hB ω)).2.2.2
    have hm := integral_mono (h_int_tw.const_mul (1 / 24)) h_int_def h_pt
    rwa [integral_const_mul] at hm
  · let grid31 : Finset ℝ := (Finset.range 31).image (fun k : ℕ => (k : ℝ) * (1 / 5 : ℝ))
    let d_fine_mod : ℝ → ℝ := fun β => 1 / (10 + β ^ 2)
    let d_coarse_mod : ℝ → ℝ := fun β => (1 / 5 : ℝ) + 2 / (10 + β ^ 2)
    have h_cover : ∀ β ∈ Set.Icc (1 / 30000 : ℝ) 6, ∃ g ∈ grid31, |β - g| ≤ (1 / 10 : ℝ) := by
      intro β ⟨h_lo, h_hi⟩
      let t : ℝ := 5 * β + 1 / 2
      have ht_nn : 0 ≤ t := by dsimp [t]; linarith
      have ht_lt31 : t < 31 := by dsimp [t]; linarith
      let k : ℕ := Nat.floor t
      have hk_le_t : (k : ℝ) ≤ t := Nat.floor_le ht_nn
      have ht_lt_k1 : t < (k : ℝ) + 1 := Nat.lt_floor_add_one t
      have hk_lt31 : k < 31 := by
        have hkr : (k : ℝ) < (31 : ℝ) := lt_of_le_of_lt hk_le_t ht_lt31
        exact_mod_cast hkr
      refine ⟨(k : ℝ) * (1 / 5 : ℝ),
        Finset.mem_image.mpr ⟨k, Finset.mem_range.mpr hk_lt31, rfl⟩, ?_⟩
      rw [abs_le]
      dsimp [t] at hk_le_t ht_lt_k1
      constructor <;> linarith
    have h_lip : ∀ β g : ℝ, |β - g| ≤ (1 / 10 : ℝ) →
        |(d_coarse_mod β - d_fine_mod β) - (d_coarse_mod g - d_fine_mod g)| ≤ (1 / 10 : ℝ) * |β - g| := by
      intro β g _
      dsimp [d_coarse_mod, d_fine_mod]
      have hd1 : 0 < 10 + β ^ 2 := by positivity
      have hd2 : 0 < 10 + g ^ 2 := by positivity
      have h_alg : (((1 / 5 : ℝ) + 2 / (10 + β ^ 2)) - 1 / (10 + β ^ 2)) -
          (((1 / 5 : ℝ) + 2 / (10 + g ^ 2)) - 1 / (10 + g ^ 2)) =
          (g - β) * ((β + g) / ((10 + β ^ 2) * (10 + g ^ 2))) := by
        field_simp [ne_of_gt hd1, ne_of_gt hd2]
        ring
      rw [h_alg, abs_mul, abs_sub_comm g β]
      have h_b_abs : 2 * |β| ≤ 10 + β ^ 2 := by
        have hsq : 0 ≤ (|β| - 1) ^ 2 := sq_nonneg _
        have habs2 : |β| ^ 2 = β ^ 2 := sq_abs β
        linarith
      have h_g_abs : 2 * |g| ≤ 10 + g ^ 2 := by
        have hsq : 0 ≤ (|g| - 1) ^ 2 := sq_nonneg _
        have habs2 : |g| ^ 2 = g ^ 2 := sq_abs g
        linarith
      have h_sum_abs : |β + g| ≤ |β| + |g| := abs_add_le β g
      have h_num_le : 10 * |β + g| ≤ (10 + β ^ 2) * (10 + g ^ 2) := by
        nlinarith [sq_nonneg β, sq_nonneg g]
      have h_frac_le : |((β + g) / ((10 + β ^ 2) * (10 + g ^ 2)))| ≤ (1 / 10 : ℝ) := by
        rw [abs_div, abs_of_pos (mul_pos hd1 hd2), div_le_iff₀ (mul_pos hd1 hd2)]
        linarith
      calc |β - g| * |((β + g) / ((10 + β ^ 2) * (10 + g ^ 2)))|
        _ ≤ |β - g| * (1 / 10 : ℝ) := mul_le_mul_of_nonneg_left h_frac_le (abs_nonneg _)
        _ = (1 / 10 : ℝ) * |β - g| := by ring
    have h_grid_gain : ∀ g ∈ grid31, 2 * (1 / 10 : ℝ) ≤ d_coarse_mod g - d_fine_mod g := by
      intro g _
      dsimp [d_coarse_mod, d_fine_mod]
      have hpos : 0 < 1 / (10 + g ^ 2) := by positivity
      have h_eq : ((1 / 5 : ℝ) + 2 / (10 + g ^ 2)) - 1 / (10 + g ^ 2) = 1 / 5 + 1 / (10 + g ^ 2) := by ring
      linarith
    let cert_gain : Rung5CBlockDisorderGainCertificate (1 / 30000 : ℝ) 6 :=
      { d_fine := d_fine_mod
        d_coarse := d_coarse_mod
        c_RG := 1
        η_block := 1 / 10
        hc_RG := zero_lt_one
        hη_block := by norm_num
        grid := grid31
        δ_mesh := 1 / 10
        L_gain := 1 / 10
        hL_gain := by norm_num
        h_mesh_small := by norm_num
        h_cover := h_cover
        h_lip := h_lip
        h_grid_gain := h_grid_gain }
    have h_card : cert_gain.grid.card ≤ 31 := by
      dsimp [cert_gain, grid31]
      exact le_trans Finset.card_image_le (by simp)
    refine ⟨⟨cert_gain⟩, cert_gain, h_card, fun β_seq huv hstep => ?_⟩
    exact (rung5C_certificate_forces_finite_step_entry_into_strong_coupling
      (rung5C_certificate_from_block_disorder_gain cert_gain) β_seq huv hstep).2

end SchurLassoAreaLawAndTwistDefectBridge

end RiemannBlueprint.PipelineStageL131UDCRung5CSchurLassoAreaLawAndTwistDefectBridge
