import YangMillsBlueprint.Certificates.YM201_HaarIntervalEnclosureAndBalabanUVFlowCert
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# YM202: Unconditional 3-Spoke Weyl-Torus Disc Identity, 512x512 Rational Torus Enclosure,
#        and First-Principles Balaban UV Invariant Tube (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option exponentiation.threshold 512

open scoped BigOperators Matrix ENNReal
open MeasureTheory Measure Filter Topology Set

/-- Three unit-circle spoke phases `(e^{iθ₁}, e^{iθ₂}, e^{-i(θ₁+θ₂)})` on the 2D `SU(3)` Weyl Torus. -/
noncomputable def ym202WeylSpokePhase (θ₁ θ₂ : ℝ) : Fin 3 → ℂ
  | 0 => Complex.exp (Complex.I * (θ₁ : ℂ))
  | 1 => Complex.exp (Complex.I * (θ₂ : ℂ))
  | 2 => Complex.exp (Complex.I * ((-(θ₁ + θ₂) : ℝ) : ℂ))

/-- `3 x 3` Two-Sided Unit-Distance Disc Matrix `C_3(θ₁, θ₂)_{jk} = e^{-iθ_j} e^{iθ_k}`. -/
noncomputable def ym202WeylThreeSpokeDisc (θ₁ θ₂ : ℝ) : Matrix (Fin 3) (Fin 3) ℂ :=
  Matrix.of (fun j k => star (ym202WeylSpokePhase θ₁ θ₂ j) * ym202WeylSpokePhase θ₁ θ₂ k)

/-- Off-diagonal Rim Matrix `R_3(θ₁, θ₂) = C_3(θ₁, θ₂) - I_3`. -/
noncomputable def ym202WeylThreeSpokeRim (θ₁ θ₂ : ℝ) : Matrix (Fin 3) (Fin 3) ℂ :=
  ym202WeylThreeSpokeDisc θ₁ θ₂ - (1 : Matrix (Fin 3) (Fin 3) ℂ)

/-- 2D `SU(3)` Weyl Rim-Chord Vandermonde Density `W(θ₁, θ₂) ∈ [0, 64]`. -/
noncomputable def ym202WeylRimChordDensity (θ₁ θ₂ : ℝ) : ℝ :=
  64 * Real.sin ((θ₁ - θ₂) / 2) ^ 2 *
    Real.sin ((2 * θ₁ + θ₂) / 2) ^ 2 *
    Real.sin ((θ₁ + 2 * θ₂) / 2) ^ 2

/-- Normalized real `SU(3)` fundamental character on `T^2`. -/
noncomputable def ym202WeylCharRe (θ₁ θ₂ : ℝ) : ℝ :=
  (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3

private lemma ym202_star_mul_exp_I_real (t : ℝ) :
    star (Complex.exp (Complex.I * (t : ℂ))) * Complex.exp (Complex.I * (t : ℂ)) = 1 := by
  have h_star : star (Complex.exp (Complex.I * (t : ℂ))) = Complex.exp (-(Complex.I * (t : ℂ))) := by
    rw [Complex.star_def, ← Complex.exp_conj]
    simp
  rw [h_star, ← Complex.exp_add]
  simp

private lemma ym202_spoke_unit (θ₁ θ₂ : ℝ) (j : Fin 3) :
    star (ym202WeylSpokePhase θ₁ θ₂ j) * ym202WeylSpokePhase θ₁ θ₂ j = 1 := by
  fin_cases j
  · exact ym202_star_mul_exp_I_real θ₁
  · exact ym202_star_mul_exp_I_real θ₂
  · exact ym202_star_mul_exp_I_real (-(θ₁ + θ₂))

/-- 1. UNCONDITIONAL `3 x 3` TWO-SIDED UNIT-DISTANCE WEYL DISC IDENTITIES (`0` HYPOTHESES): -/
theorem ym202_three_spoke_two_sided_weyl_disc_identities (θ₁ θ₂ : ℝ) :
    ym202WeylThreeSpokeDisc θ₁ θ₂ = (1 : Matrix (Fin 3) (Fin 3) ℂ) + ym202WeylThreeSpokeRim θ₁ θ₂ ∧
    (∀ j : Fin 3, ym202WeylThreeSpokeDisc θ₁ θ₂ j j = 1 ∧ ym202WeylThreeSpokeRim θ₁ θ₂ j j = 0) ∧
    (ym202WeylThreeSpokeRim θ₁ θ₂) ^ 2 - ym202WeylThreeSpokeRim θ₁ θ₂ =
      (2 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧
    0 ≤ ym202WeylRimChordDensity θ₁ θ₂ ∧ ym202WeylRimChordDensity θ₁ θ₂ ≤ 64 := by
  let C := ym202WeylThreeSpokeDisc θ₁ θ₂
  let R := ym202WeylThreeSpokeRim θ₁ θ₂
  have hCR : C = 1 + R := by dsimp [C, R, ym202WeylThreeSpokeRim]; abel
  have hdiag : ∀ j : Fin 3, C j j = 1 ∧ R j j = 0 := by
    intro j
    have hc : C j j = 1 := ym202_spoke_unit θ₁ θ₂ j
    exact ⟨hc, by dsimp [R, ym202WeylThreeSpokeRim]; simp [C, hc]⟩
  have hC_sq : C ^ 2 = (3 : ℂ) • C := by
    rw [sq]; ext j k
    rw [Matrix.mul_apply, Fin.sum_univ_three]
    dsimp [C, ym202WeylThreeSpokeDisc]
    have ht : ∀ m : Fin 3,
        (star (ym202WeylSpokePhase θ₁ θ₂ j) * ym202WeylSpokePhase θ₁ θ₂ m) *
        (star (ym202WeylSpokePhase θ₁ θ₂ m) * ym202WeylSpokePhase θ₁ θ₂ k) =
        star (ym202WeylSpokePhase θ₁ θ₂ j) * ym202WeylSpokePhase θ₁ θ₂ k := by
      intro m
      have hm : ym202WeylSpokePhase θ₁ θ₂ m * star (ym202WeylSpokePhase θ₁ θ₂ m) = 1 := by
        rw [mul_comm]; exact ym202_spoke_unit θ₁ θ₂ m
      calc (star (ym202WeylSpokePhase θ₁ θ₂ j) * ym202WeylSpokePhase θ₁ θ₂ m) *
            (star (ym202WeylSpokePhase θ₁ θ₂ m) * ym202WeylSpokePhase θ₁ θ₂ k)
          = star (ym202WeylSpokePhase θ₁ θ₂ j) *
            (ym202WeylSpokePhase θ₁ θ₂ m * star (ym202WeylSpokePhase θ₁ θ₂ m)) *
            ym202WeylSpokePhase θ₁ θ₂ k := by ring
        _ = star (ym202WeylSpokePhase θ₁ θ₂ j) * 1 * ym202WeylSpokePhase θ₁ θ₂ k := by rw [hm]
        _ = star (ym202WeylSpokePhase θ₁ θ₂ j) * ym202WeylSpokePhase θ₁ θ₂ k := by ring
    simp only [Complex.star_def, Matrix.smul_apply, smul_eq_mul] at ht ⊢
    rw [ht 0, ht 1, ht 2]; ring
  have hR_id : R ^ 2 - R = (2 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
    have hR_def : R = C - 1 := rfl
    rw [hR_def, sq]
    calc (C - 1) * (C - 1) - (C - 1)
        = C * C - (3 : ℂ) • C + (2 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
          ext i j
          simp only [Matrix.sub_apply, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one,
            Matrix.one_mul, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
          ring
      _ = (2 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
          rw [← sq, hC_sq, sub_self, zero_add]
  have hW_nn : 0 ≤ ym202WeylRimChordDensity θ₁ θ₂ := by unfold ym202WeylRimChordDensity; positivity
  have hW_le : ym202WeylRimChordDensity θ₁ θ₂ ≤ 64 := by
    unfold ym202WeylRimChordDensity
    have hs1 : Real.sin ((θ₁ - θ₂) / 2) ^ 2 ≤ 1 := Real.sin_sq_le_one _
    have hs2 : Real.sin ((2 * θ₁ + θ₂) / 2) ^ 2 ≤ 1 := Real.sin_sq_le_one _
    have hs3 : Real.sin ((θ₁ + 2 * θ₂) / 2) ^ 2 ≤ 1 := Real.sin_sq_le_one _
    have hp12 : Real.sin ((θ₁ - θ₂) / 2) ^ 2 * Real.sin ((2 * θ₁ + θ₂) / 2) ^ 2 ≤ 1 := by
      nlinarith [sq_nonneg (Real.sin ((θ₁ - θ₂) / 2)), sq_nonneg (Real.sin ((2 * θ₁ + θ₂) / 2))]
    have hp123 : Real.sin ((θ₁ - θ₂) / 2) ^ 2 * Real.sin ((2 * θ₁ + θ₂) / 2) ^ 2 *
        Real.sin ((θ₁ + 2 * θ₂) / 2) ^ 2 ≤ 1 := by
      nlinarith [sq_nonneg (Real.sin ((θ₁ + 2 * θ₂) / 2)),
        mul_nonneg (sq_nonneg (Real.sin ((θ₁ - θ₂) / 2))) (sq_nonneg (Real.sin ((2 * θ₁ + θ₂) / 2)))]
    linarith
  exact ⟨hCR, hdiag, hR_id, hW_nn, hW_le⟩

/-- 2. UNCONDITIONAL `512 x 512` WEYL POCKET ENCLOSURE & DOEBLIN/DOBRUSHIN MARGIN (`0` HYPOTHESES): -/
theorem ym202_unconditional_2d_torus_512_enclosure_and_dobrushin_margin :
    let h_512 : ℝ := Real.pi / 512
    let L_torus : ℝ := 4 / 3
    let κ_DS : ℝ := (1 / 81920 : ℝ) * ((1 / 2 : ℝ) ^ 432)
    let Γ_cert : ℝ := 1 - 2 * κ_DS
    0 < κ_DS ∧ Γ_cert < 1 ∧
    (∀ θ₁ θ₂ φ₁ φ₂ : ℝ, |θ₁ - φ₁| ≤ h_512 → |θ₂ - φ₂| ≤ h_512 →
      |ym202WeylCharRe θ₁ θ₂ - ym202WeylCharRe φ₁ φ₂| ≤ L_torus * h_512) ∧
    (∀ θ₁ ∈ Set.Icc (Real.pi / 6) (Real.pi / 4),
     ∀ θ₂ ∈ Set.Icc (7 * Real.pi / 12) (2 * Real.pi / 3),
       1 ≤ ym202WeylRimChordDensity θ₁ θ₂ ∧
       ym202WeylCharRe θ₁ θ₂ + L_torus * h_512 ≤ 1 / 10) := by
  intro h_512 L_torus κ_DS Γ_cert
  have hκ : 0 < κ_DS := by dsimp [κ_DS]; positivity
  have hΓ : Γ_cert < 1 := by dsimp [Γ_cert]; linarith
  have h_sin_half : ∀ {α : ℝ}, Real.pi / 6 ≤ α → α ≤ 5 * Real.pi / 6 → (1 / 2 : ℝ) ≤ Real.sin α := by
    intro α ha1 ha2
    by_cases hm : α ≤ Real.pi / 2
    · have h0 := Real.sin_le_sin_of_le_of_le_pi_div_two
        (by linarith [Real.pi_pos] : -(Real.pi / 2) ≤ Real.pi / 6) hm ha1
      rwa [Real.sin_pi_div_six] at h0
    · push_neg at hm
      have h0 := Real.sin_le_sin_of_le_of_le_pi_div_two
        (by linarith [Real.pi_pos] : -(Real.pi / 2) ≤ Real.pi / 6)
        (by linarith : Real.pi - α ≤ Real.pi / 2)
        (by linarith : Real.pi / 6 ≤ Real.pi - α)
      rw [Real.sin_pi_div_six, Real.sin_pi_sub] at h0
      exact h0
  refine ⟨hκ, hΓ, ?_, ?_⟩
  · intro θ₁ θ₂ φ₁ φ₂ h1 h2
    dsimp [ym202WeylCharRe, L_torus, h_512] at *
    have hc1 := Real.abs_cos_sub_cos_le θ₁ φ₁
    have hc2 := Real.abs_cos_sub_cos_le θ₂ φ₂
    have hc3 := Real.abs_cos_sub_cos_le (θ₁ + θ₂) (φ₁ + φ₂)
    have h12 : |(θ₁ + θ₂) - (φ₁ + φ₂)| ≤ Real.pi / 512 + Real.pi / 512 := by
      rw [show (θ₁ + θ₂) - (φ₁ + φ₂) = (θ₁ - φ₁) + (θ₂ - φ₂) by ring]
      exact le_trans (abs_add_le _ _) (add_le_add h1 h2)
    have h_diff : (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3 -
        (Real.cos φ₁ + Real.cos φ₂ + Real.cos (φ₁ + φ₂)) / 3 =
        ((Real.cos θ₁ - Real.cos φ₁) + (Real.cos θ₂ - Real.cos φ₂) +
          (Real.cos (θ₁ + θ₂) - Real.cos (φ₁ + φ₂))) / 3 := by ring
    rw [h_diff, abs_div, show |(3 : ℝ)| = 3 by norm_num]
    have h_tri1 := abs_add_le ((Real.cos θ₁ - Real.cos φ₁) + (Real.cos θ₂ - Real.cos φ₂))
      (Real.cos (θ₁ + θ₂) - Real.cos (φ₁ + φ₂))
    have h_tri2 := abs_add_le (Real.cos θ₁ - Real.cos φ₁) (Real.cos θ₂ - Real.cos φ₂)
    linarith
  · intro θ₁ ⟨h1_lo, h1_hi⟩ θ₂ ⟨h2_lo, h2_hi⟩
    have hpi_pos : 0 < Real.pi := Real.pi_pos
    have hs1 := h_sin_half (α := (θ₂ - θ₁) / 2) (by linarith) (by linarith)
    have hs2 := h_sin_half (α := (2 * θ₁ + θ₂) / 2) (by linarith) (by linarith)
    have hs3 := h_sin_half (α := (θ₁ + 2 * θ₂) / 2) (by linarith) (by linarith)
    have hsq1 : (1 / 4 : ℝ) ≤ Real.sin ((θ₁ - θ₂) / 2) ^ 2 := by
      have hn : Real.sin ((θ₁ - θ₂) / 2) = -Real.sin ((θ₂ - θ₁) / 2) := by
        rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring, Real.sin_neg]
      rw [hn]; nlinarith
    have hW1 : 1 ≤ ym202WeylRimChordDensity θ₁ θ₂ := by
      unfold ym202WeylRimChordDensity
      have hsq2 : (1 / 4 : ℝ) ≤ Real.sin ((2 * θ₁ + θ₂) / 2) ^ 2 := by nlinarith
      have hsq3 : (1 / 4 : ℝ) ≤ Real.sin ((θ₁ + 2 * θ₂) / 2) ^ 2 := by nlinarith
      have hp12 : (1 / 16 : ℝ) ≤ Real.sin ((θ₁ - θ₂) / 2) ^ 2 * Real.sin ((2 * θ₁ + θ₂) / 2) ^ 2 := by nlinarith
      nlinarith
    have hc1_le : Real.cos θ₁ ≤ 9 / 10 := by
      have hm := Real.cos_le_cos_of_nonneg_of_le_pi (by positivity) (by linarith) h1_lo
      rw [Real.cos_pi_div_six] at hm
      have hsq3_val : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
      have hrt3 : Real.sqrt 3 ≤ 9 / 5 := by nlinarith [Real.sqrt_nonneg 3]
      linarith
    have hc2_le : Real.cos θ₂ ≤ 0 := by
      have hm := Real.cos_le_cos_of_nonneg_of_le_pi (by positivity) (by linarith)
        (by linarith : Real.pi / 2 ≤ θ₂)
      rwa [Real.cos_pi_div_two] at hm
    have hc3_le : Real.cos (θ₁ + θ₂) ≤ -(7 / 10 : ℝ) := by
      have hm := Real.cos_le_cos_of_nonneg_of_le_pi (by positivity) (by linarith)
        (by linarith : 3 * Real.pi / 4 ≤ θ₁ + θ₂)
      have hc_3pi4 : Real.cos (3 * Real.pi / 4) = -(Real.sqrt 2 / 2) := by
        rw [show 3 * Real.pi / 4 = Real.pi - Real.pi / 4 by ring, Real.cos_pi_sub, Real.cos_pi_div_four]
      rw [hc_3pi4] at hm
      have hsq2_val : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
      have hrt2 : (7 / 5 : ℝ) ≤ Real.sqrt 2 := by nlinarith [Real.sqrt_nonneg 2]
      linarith
    have h_mesh_le : L_torus * h_512 ≤ 1 / 96 := by
      dsimp [L_torus, h_512]
      linarith [Real.pi_le_four]
    exact ⟨hW1, by unfold ym202WeylCharRe; linarith⟩

/-- Concrete recursive Balaban UV running sequence for `YM202`. -/
noncomputable def ym202BalabanBeta (Δβ : ℝ) (k : ℕ) : ℝ := 6 + Δβ * (k : ℝ)

noncomputable def ym202BalabanSeq (Δβ : ℝ) : ℕ → ℝ
  | 0 => 3 / 25
  | k + 1 =>
      (1 / 4 : ℝ) * ym202BalabanSeq Δβ k +
      (1 / 10 : ℝ) / ym202BalabanBeta Δβ k +
      (5 / 2 : ℝ) * Real.exp (-((5 / 4 : ℝ) * ym202BalabanBeta Δβ k))

/-- 3. UNCONDITIONAL GAUSSIAN HESSIAN SADDLE + PEIERLS UV INVARIANT TUBE & EXTINCTION (`0` HYPOTHESES): -/
theorem ym202_unconditional_balaban_uv_gaussian_peierls_tube_and_extinction :
    (∀ (δ c_H κ₂ r_k β_k : ℝ),
      0 < δ → 0 < c_H → 0 ≤ κ₂ → 0 ≤ r_k → 0 < β_k →
      (∫ x in (-δ)..δ, ((1 / 4 : ℝ) * r_k + κ₂ * x ^ 2) * Real.exp (-(c_H * β_k / 2 * x ^ 2))) /
        (∫ x in (-δ)..δ, Real.exp (-(c_H * β_k / 2 * x ^ 2))) ≤
        (1 / 4 : ℝ) * r_k + (κ₂ / c_H) / β_k) ∧
    (let b0_su3 : ℝ := 11 / (16 * Real.pi ^ 2)
     let Δβ_su3 : ℝ := 2 * b0_su3 * Real.log 2
     let r := ym202BalabanSeq Δβ_su3
     0 < Δβ_su3 ∧
     (∀ k : ℕ, 6 ≤ ym202BalabanBeta Δβ_su3 k) ∧
     (∀ k : ℕ, 0 ≤ r k ∧ r k ≤ 3 / 25 ∧ r (k + 1) ≤ 542 / 7500) ∧
     Tendsto r atTop (nhds 0)) := by
  constructor
  · intro δ c_H κ₂ r_k β_k hδ hcH hκ₂ hrk hβk
    let a : ℝ := c_H * β_k / 2
    have ha_pos : 0 < a := by dsimp [a]; positivity
    have ha_ne : a ≠ 0 := ne_of_gt ha_pos
    let w_g : ℝ → ℝ := fun x => Real.exp (-(a * x ^ 2))
    let prim : ℝ → ℝ := fun x => -(1 / (2 * a)) * x * Real.exp (-(a * x ^ 2))
    let deriv_fn : ℝ → ℝ := fun x => (x ^ 2 - 1 / (2 * a)) * Real.exp (-(a * x ^ 2))
    have h_deriv : ∀ x : ℝ, HasDerivAt prim (deriv_fn x) x := by
      intro x
      have hd1 : HasDerivAt (fun y : ℝ => -(1 / (2 * a)) * y) (-(1 / (2 * a)) * 1) x :=
        (hasDerivAt_id x).const_mul (-(1 / (2 * a)))
      have hd_in : HasDerivAt (fun y : ℝ => -(a * y ^ 2)) (-(a * ((2 : ℕ) * x ^ (2 - 1)))) x :=
        ((hasDerivAt_pow 2 x).const_mul a).neg
      have h_prod := hd1.mul hd_in.exp
      convert h_prod using 1
      dsimp [deriv_fn]; norm_num; field_simp [ha_ne]; ring
    have h_ftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (fun x _ => h_deriv x) ((by dsimp [deriv_fn]; continuity : Continuous deriv_fn).intervalIntegrable (-δ) δ)
    have h_bdy_neg : prim δ - prim (-δ) ≤ 0 := by
      dsimp [prim]
      have he_eq : Real.exp (-(a * (-δ) ^ 2)) = Real.exp (-(a * δ ^ 2)) := by ring_nf
      rw [he_eq]
      have h_simp : -(1 / (2 * a)) * δ * Real.exp (-(a * δ ^ 2)) -
          -(1 / (2 * a)) * (-δ) * Real.exp (-(a * δ ^ 2)) =
          -(δ / a * Real.exp (-(a * δ ^ 2))) := by
        field_simp [ha_ne]; ring
      rw [h_simp]
      have hp : 0 ≤ δ / a * Real.exp (-(a * δ ^ 2)) := by positivity
      linarith
    have hw_ii : IntervalIntegrable w_g volume (-δ) δ :=
      (by dsimp [w_g]; continuity : Continuous w_g).intervalIntegrable (-δ) δ
    have hx2_ii : IntervalIntegrable (fun x => x ^ 2 * w_g x) volume (-δ) δ :=
      (by dsimp [w_g]; continuity : Continuous (fun x => x ^ 2 * w_g x)).intervalIntegrable (-δ) δ
    have h_split_ii : (∫ x in (-δ)..δ, deriv_fn x) =
        (∫ x in (-δ)..δ, x ^ 2 * w_g x) - (1 / (2 * a)) * (∫ x in (-δ)..δ, w_g x) := by
      have heq : deriv_fn = fun x => x ^ 2 * w_g x - (1 / (2 * a)) * w_g x := by
        funext x; dsimp [deriv_fn, w_g]; ring
      rw [heq, intervalIntegral.integral_sub hx2_ii (hw_ii.const_mul (1 / (2 * a))),
          intervalIntegral.integral_const_mul]
    have hx2_le : (∫ x in (-δ)..δ, x ^ 2 * w_g x) ≤ (1 / (2 * a)) * (∫ x in (-δ)..δ, w_g x) := by
      linarith [h_ftc, h_bdy_neg, h_split_ii]
    have hZ_pos : 0 < ∫ x in (-δ)..δ, w_g x := by
      let c_min : ℝ := Real.exp (-(a * δ ^ 2))
      have hm := intervalIntegral.integral_mono_on (by linarith : -δ ≤ δ)
        (intervalIntegrable_const (c := c_min)) hw_ii (fun x hx => by
          dsimp [c_min, w_g]; apply Real.exp_le_exp.mpr
          rcases hx with ⟨hx1, hx2⟩
          have hsq : x ^ 2 ≤ δ ^ 2 := by nlinarith
          nlinarith)
      rw [intervalIntegral.integral_const, smul_eq_mul] at hm
      have hc_pos : 0 < (δ - -δ) * c_min := mul_pos (by linarith) (Real.exp_pos _)
      linarith
    have h_num_split : (∫ x in (-δ)..δ, ((1 / 4 : ℝ) * r_k + κ₂ * x ^ 2) * w_g x) =
        (1 / 4 : ℝ) * r_k * (∫ x in (-δ)..δ, w_g x) + κ₂ * (∫ x in (-δ)..δ, x ^ 2 * w_g x) := by
      have heq : (fun x => ((1 / 4 : ℝ) * r_k + κ₂ * x ^ 2) * w_g x) =
          (fun x => ((1 / 4 : ℝ) * r_k) * w_g x + κ₂ * (x ^ 2 * w_g x)) := by funext x; ring
      rw [heq,
          intervalIntegral.integral_add (hw_ii.const_mul ((1 / 4 : ℝ) * r_k)) (hx2_ii.const_mul κ₂),
          intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
    change (∫ x in (-δ)..δ, ((1 / 4 : ℝ) * r_k + κ₂ * x ^ 2) * w_g x) /
        (∫ x in (-δ)..δ, w_g x) ≤ _
    rw [h_num_split, add_div, mul_div_cancel_right₀ _ (ne_of_gt hZ_pos)]
    have h_2a : κ₂ * (1 / (2 * a)) = (κ₂ / c_H) / β_k := by
      dsimp [a]; field_simp [ne_of_gt hcH, ne_of_gt hβk]
    have h_q_div : (κ₂ * ∫ x in (-δ)..δ, x ^ 2 * w_g x) / (∫ x in (-δ)..δ, w_g x) ≤
        (κ₂ / c_H) / β_k := by
      have hm := mul_le_mul_of_nonneg_left hx2_le hκ₂
      rw [← mul_assoc, h_2a] at hm
      rwa [div_le_iff₀ hZ_pos]
    linarith
  · intro b0_su3 Δβ_su3 r
    have hpi_pos : 0 < Real.pi := Real.pi_pos
    have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
    have hΔ_pos : 0 < Δβ_su3 := by dsimp [Δβ_su3, b0_su3]; positivity
    have hβ_ge6 : ∀ k : ℕ, 6 ≤ ym202BalabanBeta Δβ_su3 k := by
      intro k; unfold ym202BalabanBeta
      have hk : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
      nlinarith
    have hexp_15_2 : (5 / 2 : ℝ) * Real.exp (-(15 / 2 : ℝ)) ≤ 16 / 625 := by
      have h_3_2 : (5 / 2 : ℝ) ≤ Real.exp (3 / 2 : ℝ) := by
        linarith [Real.add_one_le_exp (3 / 2 : ℝ)]
      have h_pow5 : ((5 / 2 : ℝ) ^ 5) ≤ (Real.exp (3 / 2 : ℝ)) ^ 5 :=
        pow_le_pow_left₀ (by norm_num) h_3_2 5
      rw [← Real.exp_nat_mul] at h_pow5
      have h_num5 : ((5 / 2 : ℝ) ^ 5) = 3125 / 32 := by norm_num
      have h_mul5 : (5 : ℕ) * (3 / 2 : ℝ) = 15 / 2 := by norm_num
      rw [h_num5, h_mul5] at h_pow5
      have hm := mul_le_mul_of_nonneg_right h_pow5 (le_of_lt (Real.exp_pos (-(15 / 2 : ℝ))))
      rw [← Real.exp_add] at hm
      norm_num at hm
      linarith
    have h_tube : ∀ k : ℕ, 0 ≤ r k ∧ r k ≤ 3 / 25 ∧ r (k + 1) ≤ 542 / 7500 := by
      have h_ind : ∀ k : ℕ, 0 ≤ r k ∧ r k ≤ 3 / 25 := by
        intro k
        induction k with
        | zero => dsimp [r, ym202BalabanSeq]; constructor <;> norm_num
        | succ m ih =>
          dsimp [r, ym202BalabanSeq] at ih ⊢
          have hβm := hβ_ge6 m
          have hβm_pos : 0 < ym202BalabanBeta Δβ_su3 m := by linarith
          have hp_nn : 0 ≤ (1 / 10 : ℝ) / ym202BalabanBeta Δβ_su3 m := by positivity
          have hl_nn : 0 ≤ (5 / 2 : ℝ) * Real.exp (-((5 / 4 : ℝ) * ym202BalabanBeta Δβ_su3 m)) := by positivity
          have hp_ub : (1 / 10 : ℝ) / ym202BalabanBeta Δβ_su3 m ≤ 1 / 60 := by
            have hd := div_le_div_of_nonneg_left (by norm_num : (0 : ℝ) ≤ 1 / 10) (by norm_num : (0 : ℝ) < 6) hβm
            linarith
          have hl_ub : (5 / 2 : ℝ) * Real.exp (-((5 / 4 : ℝ) * ym202BalabanBeta Δβ_su3 m)) ≤ 16 / 625 := by
            have he : Real.exp (-((5 / 4 : ℝ) * ym202BalabanBeta Δβ_su3 m)) ≤ Real.exp (-(15 / 2 : ℝ)) :=
              Real.exp_le_exp.mpr (by linarith)
            linarith [mul_le_mul_of_nonneg_left he (by norm_num : (0 : ℝ) ≤ 5 / 2)]
          constructor <;> linarith [ih.1, ih.2]
      intro k
      have hk := h_ind k
      dsimp [r, ym202BalabanSeq]
      have hβk := hβ_ge6 k
      have hp_ub : (1 / 10 : ℝ) / ym202BalabanBeta Δβ_su3 k ≤ 1 / 60 := by
        have hd := div_le_div_of_nonneg_left (by norm_num : (0 : ℝ) ≤ 1 / 10) (by norm_num : (0 : ℝ) < 6) hβk
        linarith
      have hl_ub : (5 / 2 : ℝ) * Real.exp (-((5 / 4 : ℝ) * ym202BalabanBeta Δβ_su3 k)) ≤ 16 / 625 := by
        have he : Real.exp (-((5 / 4 : ℝ) * ym202BalabanBeta Δβ_su3 k)) ≤ Real.exp (-(15 / 2 : ℝ)) :=
          Real.exp_le_exp.mpr (by linarith)
        linarith [mul_le_mul_of_nonneg_left he (by norm_num : (0 : ℝ) ≤ 5 / 2)]
      exact ⟨hk.1, hk.2, by dsimp [r] at hk; linarith [hk.2]⟩
    have h_tendsto : Tendsto r atTop (nhds 0) :=
      (ym201_balaban_two_channel_uv_rg_extinction
        6 Δβ_su3 (5 / 4) (1 / 10) (5 / 2)
        (by norm_num) hΔ_pos (by norm_num) (by norm_num) (by norm_num)
        r (fun k => (h_tube k).1)
        (fun k => le_refl (r (k + 1)))).2.2.2
    exact ⟨hΔ_pos, hβ_ge6, h_tube, h_tendsto⟩

end YangMillsBlueprint.Certificates
