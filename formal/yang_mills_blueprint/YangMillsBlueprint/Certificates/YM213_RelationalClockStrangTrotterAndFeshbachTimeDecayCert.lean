import YangMillsBlueprint.Certificates.YM212_StarVirialGamowAndMultiWavelengthTorusHarvesterCert

/-!
# YM213: Symmetric Strang-Trotter Hermitian Time-Step Sandwich vs. Lie Skew Defect,
#        Page-Wootters Relational Rim Beat Clock & Spinor Proper Time, and Dynamic
#        Feshbach-Schur Causal Decay Width & Critical Time-Rate Matching (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false

open scoped BigOperators Matrix

/-- `2×2` Hermitian spacetime spinor wristwatch matrix `X(ct, x, y, z)`. -/
def ym213SpinorEvent (ct x y z : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![(ct + z : ℂ), (x : ℂ) - Complex.I * (y : ℂ);
     (x : ℂ) + Complex.I * (y : ℂ), (ct - z : ℂ)]

/-- 1. SYMMETRIC STRANG-TROTTER HERMITIAN TIME SANDWICH VS. LIE-TROTTER SKEW DEFECT (`0` HYPOTHESES):
       For any Hermitian matrices `Aᴴ = A`, `Bᴴ = B` (`Matrix n n ℂ`) and real step `τ : ℝ`:
       (a) The asymmetric Lie-Trotter step `L(τ) = (1 - τ A)(1 - τ B)` suffers exact non-Hermitian
           skew defect `L(τ) - L(τ)ᴴ = τ^2 • (A * B - B * A)` (non-zero whenever `τ ≠ 0` and `A*B ≠ B*A`);
       (b) The Symmetric Strang-Trotter half-step sandwich
           `S(τ) = (1 - (τ/2) A) * (1 - τ B) * (1 - (τ/2) A)` satisfies `S(τ)ᴴ = S(τ)` identically
           for EVERY `τ : ℝ`, preserving real eigenvalues and discrete reflection positivity. -/
theorem ym213_strang_trotter_hermitian_sandwich_vs_lie_skew_defect :
    ∀ {n : Type*} [Fintype n] [DecidableEq n] (A B : Matrix n n ℂ) (τ : ℝ),
      A.conjTranspose = A → B.conjTranspose = B →
      let L := (1 - τ • A) * (1 - τ • B)
      let P := (1 - (τ / 2) • A)
      let Q := (1 - τ • B)
      let S := P * Q * P
      L - L.conjTranspose = (τ ^ 2) • (A * B - B * A) ∧
      (τ ≠ 0 → A * B ≠ B * A → L ≠ L.conjTranspose) ∧
      S.conjTranspose = S := by
  intro n _ _ A B τ hA hB L P Q S
  have h1A_herm : (1 - τ • A).conjTranspose = 1 - τ • A := by
    rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_one, Matrix.conjTranspose_smul, star_trivial, hA]
  have hQ_herm : Q.conjTranspose = Q := by
    dsimp [Q]
    rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_one, Matrix.conjTranspose_smul, star_trivial, hB]
  have hP_herm : P.conjTranspose = P := by
    dsimp [P]
    rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_one, Matrix.conjTranspose_smul, star_trivial, hA]
  have hL_adj : L.conjTranspose = (1 - τ • B) * (1 - τ • A) := by
    change ((1 - τ • A) * Q).conjTranspose = Q * (1 - τ • A)
    rw [Matrix.conjTranspose_mul, hQ_herm, h1A_herm]
  have h_skew : L - L.conjTranspose = (τ ^ 2) • (A * B - B * A) := by
    rw [hL_adj]
    dsimp [L]
    simp only [sub_mul, mul_sub, one_mul, mul_one, smul_mul_assoc, mul_smul_comm,
      smul_smul, smul_sub, sq]
    abel
  have hS_herm : S.conjTranspose = S := by
    dsimp [S]
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, hP_herm, hQ_herm, Matrix.mul_assoc]
  refine ⟨h_skew, ?_, hS_herm⟩
  intro hτ_ne hAB_ne hL_eq
  have h_zero : L - L.conjTranspose = 0 := sub_eq_zero.mpr hL_eq
  rw [h_skew] at h_zero
  have hτ2_ne : τ ^ 2 ≠ 0 := pow_ne_zero 2 hτ_ne
  have hAB_zero : A * B - B * A = 0 := (smul_eq_zero.mp h_zero).resolve_left hτ2_ne
  exact hAB_ne (sub_eq_zero.mp hAB_zero)

/-- 2. PAGE-WOOTTERS RELATIONAL RIM BEAT CLOCK & SPINOR PROPER-TIME WRISTWATCH (`0` HYPOTHESES):
       (a) For rotating spokes `z(ω, t) = exp(i * ω * t)`, diagonal self-correlation `star(z(ω,t)) * z(ω,t) = 1`
           is strictly timeless for all `t`, whereas off-diagonal rim coherence `star(z(ω₁,t)) * z(ω₂,t)`
           equals `exp(i * (ω₂ - ω₁) * t)` and reaches imaginary amplitude `1 ≠ 0` at `t = π / (2*(ω₂ - ω₁))`;
       (b) The Hermitian `2×2` spinor wristwatch `ym213SpinorEvent ct x y z` has exact Minkowski determinant
           `ct^2 - x^2 - y^2 - z^2` (`= 0` on massless photons, `= τ^2 > 0` across all hyperbolic boosts
           `(τ cosh φ, 0, 0, τ sinh φ)` with lab time dilation `τ ≤ τ * cosh φ`). -/
theorem ym213_page_wootters_rim_beat_clock_and_spinor_proper_time :
    (let spoke : ℝ → ℝ → ℂ := fun ω t => Complex.exp (((ω * t : ℝ) : ℂ) * Complex.I)
     (∀ ω t : ℝ, star (spoke ω t) * spoke ω t = 1 ∧ (star (spoke ω t) * spoke ω t).im = 0) ∧
     (∀ ω₁ ω₂ t : ℝ,
       star (spoke ω₁ t) * spoke ω₂ t = Complex.exp ((((ω₂ - ω₁) * t : ℝ) : ℂ) * Complex.I)) ∧
     (∀ ω₁ ω₂ : ℝ, ω₁ ≠ ω₂ →
       (star (spoke ω₁ (Real.pi / (2 * (ω₂ - ω₁)))) *
         spoke ω₂ (Real.pi / (2 * (ω₂ - ω₁)))).im = 1)) ∧
    (∀ ct x y z : ℝ,
      (ym213SpinorEvent ct x y z).conjTranspose = ym213SpinorEvent ct x y z ∧
      Matrix.det (ym213SpinorEvent ct x y z) = ((ct ^ 2 - x ^ 2 - y ^ 2 - z ^ 2 : ℝ) : ℂ)) ∧
    (∀ τ φ : ℝ, 0 < τ →
      (Matrix.det (ym213SpinorEvent (τ * Real.cosh φ) 0 0 (τ * Real.sinh φ))).re = τ ^ 2 ∧
      0 < τ ^ 2 ∧
      τ ≤ τ * Real.cosh φ) := by
  refine ⟨?_, ?_, ?_⟩
  · intro spoke
    have h_conj_spoke : ∀ ω t : ℝ,
        star (spoke ω t) = Complex.exp (-(((ω * t : ℝ) : ℂ) * Complex.I)) := by
      intro ω t
      change (starRingEnd ℂ) (Complex.exp (((ω * t : ℝ) : ℂ) * Complex.I)) = _
      rw [← Complex.exp_conj]
      congr 1
      simp [Complex.conj_ofReal]
    have h_diag : ∀ ω t : ℝ,
        star (spoke ω t) * spoke ω t = 1 ∧ (star (spoke ω t) * spoke ω t).im = 0 := by
      intro ω t
      have h1 : star (spoke ω t) * spoke ω t = 1 := by
        rw [h_conj_spoke, ← Complex.exp_add]
        simp
      exact ⟨h1, by rw [h1]; simp⟩
    have h_rim : ∀ ω₁ ω₂ t : ℝ,
        star (spoke ω₁ t) * spoke ω₂ t = Complex.exp ((((ω₂ - ω₁) * t : ℝ) : ℂ) * Complex.I) := by
      intro ω₁ ω₂ t
      rw [h_conj_spoke, ← Complex.exp_add]
      congr 1
      push_cast
      ring
    refine ⟨h_diag, h_rim, ?_⟩
    intro ω₁ ω₂ hne
    have hdiff_ne : ω₂ - ω₁ ≠ 0 := sub_ne_zero.mpr (Ne.symm hne)
    rw [h_rim]
    have h_arg : (ω₂ - ω₁) * (Real.pi / (2 * (ω₂ - ω₁))) = Real.pi / 2 := by
      field_simp [hdiff_ne]
    rw [h_arg, Complex.exp_ofReal_mul_I_im, Real.sin_pi_div_two]
  · intro ct x y z
    have h_herm : (ym213SpinorEvent ct x y z).conjTranspose = ym213SpinorEvent ct x y z := by
      ext i j
      fin_cases i <;> fin_cases j <;>
        (simp [ym213SpinorEvent, Matrix.conjTranspose_apply, Complex.conj_ofReal]; try ring)
    have h_det : Matrix.det (ym213SpinorEvent ct x y z) =
        ((ct ^ 2 - x ^ 2 - y ^ 2 - z ^ 2 : ℝ) : ℂ) := by
      dsimp [ym213SpinorEvent]
      rw [Matrix.det_fin_two]
      simp only [Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons]
      push_cast
      calc ((ct : ℂ) + z) * ((ct : ℂ) - z) - ((x : ℂ) - Complex.I * y) * ((x : ℂ) + Complex.I * y)
        _ = (ct : ℂ) ^ 2 - (z : ℂ) ^ 2 - (x : ℂ) ^ 2 + (Complex.I ^ 2) * (y : ℂ) ^ 2 := by ring
        _ = (ct : ℂ) ^ 2 - (x : ℂ) ^ 2 - (y : ℂ) ^ 2 - (z : ℂ) ^ 2 := by
          rw [Complex.I_sq]; ring
    exact ⟨h_herm, h_det⟩
  · intro τ φ hτ
    have h_eval : Matrix.det (ym213SpinorEvent (τ * Real.cosh φ) 0 0 (τ * Real.sinh φ)) =
        (((τ * Real.cosh φ) ^ 2 - 0 ^ 2 - 0 ^ 2 - (τ * Real.sinh φ) ^ 2 : ℝ) : ℂ) := by
      dsimp [ym213SpinorEvent]
      rw [Matrix.det_fin_two]
      simp only [Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons]
      push_cast; ring
    have h_hyp : (τ * Real.cosh φ) ^ 2 - 0 ^ 2 - 0 ^ 2 - (τ * Real.sinh φ) ^ 2 = τ ^ 2 := by
      calc (τ * Real.cosh φ) ^ 2 - 0 ^ 2 - 0 ^ 2 - (τ * Real.sinh φ) ^ 2
        _ = τ ^ 2 * (Real.cosh φ ^ 2 - Real.sinh φ ^ 2) := by ring
        _ = τ ^ 2 * 1 := by rw [Real.cosh_sq_sub_sinh_sq]
        _ = τ ^ 2 := mul_one _
    rw [h_eval, h_hyp, Complex.ofReal_re]
    have h_cpos : 0 < Real.cosh φ := by rw [Real.cosh_eq]; positivity
    have h_cosh : 1 ≤ Real.cosh φ := by
      nlinarith [Real.cosh_sq_sub_sinh_sq φ, sq_nonneg (Real.sinh φ), h_cpos]
    exact ⟨rfl, sq_pos_of_pos hτ, by nlinarith⟩

/-- 3. DYNAMIC FESHBACH-SCHUR CAUSAL DECAY WIDTH & CRITICAL TIME-RATE MATCHING (`0` HYPOTHESES):
       (a) Eliminating a fast bath mode at `E_bath` (`b ≠ 0`, `ε > 0`) via the dynamic Schur complement
           `S_eff = E₀ - b^2 / ((E_bath - E) - i * ε)` induces exact real level shift
           `S_eff.re = E₀ - b^2 * (E_bath - E) / ((E_bath - E)^2 + ε^2)` and strictly negative imaginary
           decay half-width `S_eff.im = -(b^2 * ε) / ((E_bath - E)^2 + ε^2) < 0`;
       (b) Temporal coupled-mode energy harvesting (`γ_c > 0`, `γ_a > 0`):
           `4 * γ_c * γ_a / (γ_c + γ_a)^2 = 1 - ((γ_c - γ_a) / (γ_c + γ_a))^2 ∈ (0, 1]`,
           achieving exact `100%` reflectionless coupling (`= 1`) if and only if `γ_c = γ_a` (`τ_c = τ_a`). -/
theorem ym213_feshbach_schur_causal_decay_width_and_critical_time_matching :
    (∀ (E₀ E_bath E b ε : ℝ), b ≠ 0 → 0 < ε →
      let S_eff : ℂ :=
        (E₀ : ℂ) - ((b ^ 2 : ℝ) : ℂ) / (((E_bath - E : ℝ) : ℂ) - Complex.I * (ε : ℂ))
      S_eff.re = E₀ - b ^ 2 * (E_bath - E) / ((E_bath - E) ^ 2 + ε ^ 2) ∧
      S_eff.im = -(b ^ 2 * ε) / ((E_bath - E) ^ 2 + ε ^ 2) ∧
      S_eff.im < 0) ∧
    (∀ (γ_c γ_a : ℝ), 0 < γ_c → 0 < γ_a →
      (4 * γ_c * γ_a) / (γ_c + γ_a) ^ 2 = 1 - ((γ_c - γ_a) / (γ_c + γ_a)) ^ 2 ∧
      0 < (4 * γ_c * γ_a) / (γ_c + γ_a) ^ 2 ∧
      (4 * γ_c * γ_a) / (γ_c + γ_a) ^ 2 ≤ 1 ∧
      ((4 * γ_c * γ_a) / (γ_c + γ_a) ^ 2 = 1 ↔ γ_c = γ_a)) := by
  refine ⟨?_, ?_⟩
  · intro E₀ E_bath E b ε hb hε S_eff
    let Δ := E_bath - E
    let d := Δ ^ 2 + ε ^ 2
    have hd_pos : 0 < d := by dsimp [d]; positivity
    have hd_ne_r : d ≠ 0 := ne_of_gt hd_pos
    have hd_ne_c : (d : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hd_ne_r
    let z_den : ℂ := (Δ : ℂ) - Complex.I * (ε : ℂ)
    let z_conj : ℂ := (Δ : ℂ) + Complex.I * (ε : ℂ)
    have h_prod : z_den * z_conj = (d : ℂ) := by
      dsimp [z_den, z_conj, d]
      calc ((Δ : ℂ) - Complex.I * (ε : ℂ)) * ((Δ : ℂ) + Complex.I * (ε : ℂ))
        _ = (Δ : ℂ) ^ 2 - (Complex.I ^ 2) * (ε : ℂ) ^ 2 := by ring
        _ = (Δ : ℂ) ^ 2 + (ε : ℂ) ^ 2 := by rw [Complex.I_sq]; ring
        _ = ((Δ ^ 2 + ε ^ 2 : ℝ) : ℂ) := by push_cast; ring
    have hz_ne : z_den ≠ 0 := by
      intro hz0
      rw [hz0, zero_mul] at h_prod
      exact hd_ne_c h_prod.symm
    have h_div : ((b ^ 2 : ℝ) : ℂ) / z_den =
        (((b ^ 2 * Δ / d : ℝ) : ℂ) + Complex.I * ((b ^ 2 * ε / d : ℝ) : ℂ)) := by
      rw [div_eq_iff hz_ne]
      have h_rhs : (((b ^ 2 * Δ / d : ℝ) : ℂ) + Complex.I * ((b ^ 2 * ε / d : ℝ) : ℂ)) * z_den =
          (((b ^ 2 / d : ℝ) : ℂ) * z_conj) * z_den := by
        dsimp [z_conj]
        push_cast
        ring
      rw [h_rhs, mul_assoc, mul_comm z_conj z_den, h_prod]
      push_cast
      field_simp [hd_ne_c]
    have h_Seff : S_eff =
        (((E₀ - b ^ 2 * Δ / d : ℝ) : ℂ) + Complex.I * ((-(b ^ 2 * ε) / d : ℝ) : ℂ)) := by
      dsimp [S_eff]
      change (E₀ : ℂ) - ((b ^ 2 : ℝ) : ℂ) / z_den = _
      rw [h_div]
      push_cast
      ring
    have h_re : S_eff.re = E₀ - b ^ 2 * Δ / d := by
      rw [h_Seff]
      simp [sq, Complex.add_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
        Complex.I_re, Complex.I_im]
    have h_im : S_eff.im = -(b ^ 2 * ε) / d := by
      rw [h_Seff]
      simp [sq, Complex.add_im, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
        Complex.I_re, Complex.I_im]
    have hb2_pos : 0 < b ^ 2 := sq_pos_of_ne_zero hb
    have him_neg : S_eff.im < 0 := by
      rw [h_im]
      have h_num_pos : 0 < b ^ 2 * ε := mul_pos hb2_pos hε
      exact div_neg_of_neg_of_pos (by linarith) hd_pos
    exact ⟨h_re, h_im, him_neg⟩
  · intro γ_c γ_a hγc hγa
    have hsum_pos : 0 < γ_c + γ_a := by linarith
    have hsum_ne : γ_c + γ_a ≠ 0 := ne_of_gt hsum_pos
    have h_id : (4 * γ_c * γ_a) / (γ_c + γ_a) ^ 2 =
        1 - ((γ_c - γ_a) / (γ_c + γ_a)) ^ 2 := by
      field_simp [hsum_ne]; try ring
    have h_pos : 0 < (4 * γ_c * γ_a) / (γ_c + γ_a) ^ 2 := by positivity
    have h_le1 : (4 * γ_c * γ_a) / (γ_c + γ_a) ^ 2 ≤ 1 := by
      rw [h_id]
      linarith [sq_nonneg ((γ_c - γ_a) / (γ_c + γ_a))]
    refine ⟨h_id, h_pos, h_le1, ?_⟩
    rw [h_id]
    constructor
    · intro h1
      have h_sq0 : ((γ_c - γ_a) / (γ_c + γ_a)) ^ 2 = 0 := by linarith
      have h_div0 : (γ_c - γ_a) / (γ_c + γ_a) = 0 := sq_eq_zero_iff.mp h_sq0
      have h_sub0 : γ_c - γ_a = 0 := (div_eq_zero_iff.mp h_div0).resolve_right hsum_ne
      linarith
    · intro heq
      rw [heq]; ring

end YangMillsBlueprint.Certificates
