import YangMillsBlueprint.Certificates.YM210_OmnipresentCondensateZBosonWeinbergAndShortLifetimeCert

/-!
# YM211: Universal `3×3` Trace-Null Cubic Identity, `Gal3` Octant Split & `Z_3` Area Law,
#        and Toroidal-Poloidal `(p, q)` Donut Winding, `(2, 1)` Möbius Double-Loop & Drift Tare
#        (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false

open scoped BigOperators Matrix
open MeasureTheory Filter Topology

private lemma ym211_trace_cubic_comm_ring {R : Type*} [CommRing R] (M : Matrix (Fin 3) (Fin 3) R) :
    2 * (Matrix.trace (M ^ 3) - 3 * Matrix.det M) =
      Matrix.trace M * (3 * Matrix.trace (M ^ 2) - (Matrix.trace M) ^ 2) := by
  have h2 : M ^ 2 = M * M := sq M
  have h3 : M ^ 3 = M * (M * M) := pow_three M
  rw [h2, h3, Matrix.det_fin_three]
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Fin.sum_univ_three]
  ring

/-- 1. UNIVERSAL `3×3` TRACE-NULL CUBIC IDENTITY & `SU(3)` ENTRY FLOOR (`0` HYPOTHESES):
       (a) Over ANY commutative ring `R`, every `3×3` matrix `M` satisfies
           `2 * (Tr(M^3) - 3 * det M) = Tr(M) * (3 * Tr(M^2) - (Tr M)^2)`;
       (b) In 4D `SU(3)` (`Tr U = 0 ∧ det U = 1` over `ℂ`), `Tr(U^3) = 3` even when `Tr U = 0`;
           in 3D incompressible Navier-Stokes (`Tr S = 0` over `ℝ`), `Tr(S^3) = 3 * det S`;
       (c) Alpoge-Chained-RH `growthLoc` `3×3` entry floor: if `det M = 1` (`M : Matrix (Fin 3) (Fin 3) ℂ`)
           and `∀ i j, ‖M i j‖ ≤ B` (`0 ≤ B`), then `1 ≤ 6 * B^3` (`B^3 ≥ 1 / 6`). -/
theorem ym211_universal_3x3_trace_null_cubic_and_entry_floor :
    (∀ {R : Type*} [CommRing R] (M : Matrix (Fin 3) (Fin 3) R),
      2 * (Matrix.trace (M ^ 3) - 3 * Matrix.det M) =
        Matrix.trace M * (3 * Matrix.trace (M ^ 2) - (Matrix.trace M) ^ 2)) ∧
    (∀ U : Matrix (Fin 3) (Fin 3) ℂ,
      Matrix.trace U = 0 → Matrix.det U = 1 → Matrix.trace (U ^ 3) = 3) ∧
    (∀ S : Matrix (Fin 3) (Fin 3) ℝ,
      Matrix.trace S = 0 → Matrix.trace (S ^ 3) = 3 * Matrix.det S) ∧
    (∀ (M : Matrix (Fin 3) (Fin 3) ℂ) (B : ℝ),
      Matrix.det M = 1 → 0 ≤ B → (∀ i j : Fin 3, ‖M i j‖ ≤ B) →
      (1 / 6 : ℝ) ≤ B ^ 3) := by
  refine ⟨fun M => ym211_trace_cubic_comm_ring M, ?_, ?_, ?_⟩
  · intro U htr hdet
    have hid := ym211_trace_cubic_comm_ring U
    rw [htr, hdet, mul_one, zero_mul] at hid
    have h_sub : Matrix.trace (U ^ 3) - 3 = 0 :=
      (mul_eq_zero.mp hid).resolve_left (by norm_num)
    exact sub_eq_zero.mp h_sub
  · intro S htr
    have hid := ym211_trace_cubic_comm_ring S
    rw [htr, zero_mul] at hid
    linarith
  · intro M B hdet hB h_ent
    have h_prod : ∀ i₀ j₀ i₁ j₁ i₂ j₂ : Fin 3,
        ‖M i₀ j₀ * M i₁ j₁ * M i₂ j₂‖ ≤ B ^ 3 := by
      intro i₀ j₀ i₁ j₁ i₂ j₂
      rw [norm_mul, norm_mul]
      have h01 : ‖M i₀ j₀‖ * ‖M i₁ j₁‖ ≤ B * B :=
        mul_le_mul (h_ent i₀ j₀) (h_ent i₁ j₁) (norm_nonneg _) hB
      have h012 : ‖M i₀ j₀‖ * ‖M i₁ j₁‖ * ‖M i₂ j₂‖ ≤ (B * B) * B :=
        mul_le_mul h01 (h_ent i₂ j₂) (norm_nonneg _) (by positivity)
      simpa [pow_three, mul_assoc] using h012
    let t1 := M 0 0 * M 1 1 * M 2 2
    let t2 := M 0 0 * M 1 2 * M 2 1
    let t3 := M 0 1 * M 1 0 * M 2 2
    let t4 := M 0 1 * M 1 2 * M 2 0
    let t5 := M 0 2 * M 1 0 * M 2 1
    let t6 := M 0 2 * M 1 1 * M 2 0
    have h_det_eq : Matrix.det M = (t1 - t2) - (t3 - t4) + (t5 - t6) := by
      rw [Matrix.det_fin_three]
      dsimp [t1, t2, t3, t4, t5, t6]
      ring
    have h1 : (1 : ℝ) = ‖(t1 - t2) - (t3 - t4) + (t5 - t6)‖ := by
      rw [← h_det_eq, hdet, norm_one]
    have hb12 : ‖t1 - t2‖ ≤ ‖t1‖ + ‖t2‖ := norm_sub_le _ _
    have hb34 : ‖t3 - t4‖ ≤ ‖t3‖ + ‖t4‖ := norm_sub_le _ _
    have hb56 : ‖t5 - t6‖ ≤ ‖t5‖ + ‖t6‖ := norm_sub_le _ _
    have hb1234 : ‖(t1 - t2) - (t3 - t4)‖ ≤ ‖t1 - t2‖ + ‖t3 - t4‖ := norm_sub_le _ _
    have hball : ‖(t1 - t2) - (t3 - t4) + (t5 - t6)‖ ≤
        ‖(t1 - t2) - (t3 - t4)‖ + ‖t5 - t6‖ := norm_add_le _ _
    have hp1 : ‖t1‖ ≤ B ^ 3 := h_prod 0 0 1 1 2 2
    have hp2 : ‖t2‖ ≤ B ^ 3 := h_prod 0 0 1 2 2 1
    have hp3 : ‖t3‖ ≤ B ^ 3 := h_prod 0 1 1 0 2 2
    have hp4 : ‖t4‖ ≤ B ^ 3 := h_prod 0 1 1 2 2 0
    have hp5 : ‖t5‖ ≤ B ^ 3 := h_prod 0 2 1 0 2 1
    have hp6 : ‖t6‖ ≤ B ^ 3 := h_prod 0 2 1 1 2 0
    linarith

/-- 2. `Gal3` 8-OCTANT CHIRAL SPLIT, `2×2` HERMITIAN `det(I + H) ≥ 1` & `Z_3` AREA LAW (`0` HYPOTHESES):
       (a) `Bool × Bool × Bool` (`Gal3`) has cardinality `8` and splits by parity `b₁ ^^ b₂ ^^ b₃`
           into exact `4 + 4` chiral half-links;
       (b) For any `2×2` PSD Hermitian matrix `H = [[a, z], [star z, d]]` (`a, d ≥ 0`, `|z|^2 ≤ a*d`),
           `Re(det(1 + H)) = 1 + a + d + (a * d - |z|^2) ≥ 1`;
       (c) Under `Z_3` vortex disorder `0 < γ_v ≤ 1 - σ_v` (`0 < σ_v < 1`), any loop spanning `A : ℕ`
           plaquettes obeys `γ_v^A ≤ exp(-σ_v * A)` uniformly across lattice size `L`. -/
theorem ym211_gal3_octant_split_det_monotone_and_z3_area_law :
    (Fintype.card (Bool × Bool × Bool) = 8 ∧
      (Finset.univ.filter (fun x : Bool × Bool × Bool => (x.1 ^^ (x.2.1 ^^ x.2.2)) = true)).card = 4 ∧
      (Finset.univ.filter (fun x : Bool × Bool × Bool => (x.1 ^^ (x.2.1 ^^ x.2.2)) = false)).card = 4) ∧
    (∀ (a d : ℝ) (z : ℂ), 0 ≤ a → 0 ≤ d → Complex.normSq z ≤ a * d →
      let H : Matrix (Fin 2) (Fin 2) ℂ := !![(a : ℂ), z; star z, (d : ℂ)]
      (Matrix.det (1 + H)).re = 1 + a + d + (a * d - Complex.normSq z) ∧
      1 ≤ (Matrix.det (1 + H)).re) ∧
    (∀ (γ_v σ_v : ℝ) (A _L : ℕ), 0 < γ_v → 0 < σ_v → γ_v ≤ 1 - σ_v →
      γ_v ^ A ≤ Real.exp (-(σ_v * (A : ℝ)))) := by
  refine ⟨by decide, ?_, ?_⟩
  · intro a d z ha hd hz H
    have h_zconj : z * star z = ((Complex.normSq z : ℝ) : ℂ) := by
      rw [Complex.star_def, Complex.mul_conj]
    have h_det : Matrix.det (1 + H) = ((1 + a + d + (a * d - Complex.normSq z) : ℝ) : ℂ) := by
      dsimp [H]
      rw [Matrix.det_fin_two]
      simp only [Matrix.add_apply, Matrix.one_apply_eq, Matrix.of_apply,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons]
      have h01 : (1 : Matrix (Fin 2) (Fin 2) ℂ) 0 1 = 0 := Matrix.one_apply_ne (by decide)
      have h10 : (1 : Matrix (Fin 2) (Fin 2) ℂ) 1 0 = 0 := Matrix.one_apply_ne (by decide)
      rw [h01, h10, zero_add, zero_add]
      calc (1 + (a : ℂ)) * (1 + (d : ℂ)) - z * star z
        _ = (1 + (a : ℂ)) * (1 + (d : ℂ)) - ((Complex.normSq z : ℝ) : ℂ) := by rw [h_zconj]
        _ = ((1 + a + d + (a * d - Complex.normSq z) : ℝ) : ℂ) := by push_cast; ring
    have h_re : (Matrix.det (1 + H)).re = 1 + a + d + (a * d - Complex.normSq z) := by
      rw [h_det, Complex.ofReal_re]
    exact ⟨h_re, by linarith⟩
  · intro γ_v σ_v A _L hγ hσ hle
    have h_step : γ_v ≤ Real.exp (-σ_v) :=
      le_trans hle (by linarith [Real.add_one_le_exp (-σ_v)])
    have h_pow : γ_v ^ A ≤ (Real.exp (-σ_v)) ^ A :=
      pow_le_pow_left₀ (le_of_lt hγ) h_step A
    have h_exp : (Real.exp (-σ_v)) ^ A = Real.exp (-(σ_v * (A : ℝ))) := by
      rw [← Real.exp_nat_mul]
      congr 1; ring
    exact le_trans h_pow (le_of_eq h_exp)

/-- 3. TOROIDAL-POLOIDAL `(p, q)` DONUT WINDING, `(2, 1)` MÖBIUS DOUBLE-LOOP & DRIFT TARE (`0` HYPOTHESES):
       (a) On a torus `R > r > 0` with winding rates `p^2 + q^2 > 0`, instantaneous squared speed
           `v^2(t) = p^2 * (R + r * cos(q*t))^2 + q^2 * r^2` satisfies `v^2(t) ≥ p^2*(R - r)^2 + q^2*r^2 > 0`
           everywhere (no stagnant point anywhere on the donut trajectory);
       (b) On the `(2, 1)` Möbius half-twist trajectory `θ_pol(s) = s / 2`, one `2π` toroidal lap flips
           `(cos((s+2π)/2), sin((s+2π)/2)) = (-cos(s/2), -sin(s/2))` while two laps (`4π`) close identically;
       (c) Rotational-transform vertical drift taring: for every poloidal winding `q ≥ 1`,
           `∫_{0}^{2π} cos(q * t) dt = 0`. -/
theorem ym211_toroidal_poloidal_donut_winding_mobius_double_loop_and_drift_tare :
    (∀ (R r p q t : ℝ), 0 < r → r < R → 0 < p ^ 2 + q ^ 2 →
      let vx := -p * (R + r * Real.cos (q * t)) * Real.sin (p * t) -
                  q * r * Real.sin (q * t) * Real.cos (p * t)
      let vy :=  p * (R + r * Real.cos (q * t)) * Real.cos (p * t) -
                  q * r * Real.sin (q * t) * Real.sin (p * t)
      let vz :=  q * r * Real.cos (q * t)
      vx ^ 2 + vy ^ 2 + vz ^ 2 = p ^ 2 * (R + r * Real.cos (q * t)) ^ 2 + q ^ 2 * r ^ 2 ∧
      p ^ 2 * (R - r) ^ 2 + q ^ 2 * r ^ 2 ≤ vx ^ 2 + vy ^ 2 + vz ^ 2 ∧
      0 < p ^ 2 * (R - r) ^ 2 + q ^ 2 * r ^ 2) ∧
    (∀ s : ℝ,
      (Real.cos ((s + 2 * Real.pi) / 2) = -Real.cos (s / 2) ∧
       Real.sin ((s + 2 * Real.pi) / 2) = -Real.sin (s / 2)) ∧
      (Real.cos ((s + 4 * Real.pi) / 2) = Real.cos (s / 2) ∧
       Real.sin ((s + 4 * Real.pi) / 2) = Real.sin (s / 2))) ∧
    (∀ q : ℕ, 0 < q → (∫ t in (0 : ℝ)..(2 * Real.pi), Real.cos ((q : ℝ) * t)) = 0) := by
  refine ⟨?_, ?_, ?_⟩
  · intro R r p q t hr hR hpq vx vy vz
    have h_sc_p := Real.sin_sq_add_cos_sq (p * t)
    have h_sc_q := Real.sin_sq_add_cos_sq (q * t)
    have h_v2 : vx ^ 2 + vy ^ 2 + vz ^ 2 =
        p ^ 2 * (R + r * Real.cos (q * t)) ^ 2 + q ^ 2 * r ^ 2 := by
      dsimp [vx, vy, vz]
      calc (-p * (R + r * Real.cos (q * t)) * Real.sin (p * t) -
              q * r * Real.sin (q * t) * Real.cos (p * t)) ^ 2 +
           (p * (R + r * Real.cos (q * t)) * Real.cos (p * t) -
              q * r * Real.sin (q * t) * Real.sin (p * t)) ^ 2 +
           (q * r * Real.cos (q * t)) ^ 2
        _ = p ^ 2 * (R + r * Real.cos (q * t)) ^ 2 * (Real.sin (p * t) ^ 2 + Real.cos (p * t) ^ 2) +
            q ^ 2 * r ^ 2 * (Real.sin (q * t) ^ 2 * (Real.sin (p * t) ^ 2 + Real.cos (p * t) ^ 2) +
              Real.cos (q * t) ^ 2) := by ring
        _ = p ^ 2 * (R + r * Real.cos (q * t)) ^ 2 * 1 +
            q ^ 2 * r ^ 2 * (Real.sin (q * t) ^ 2 * 1 + Real.cos (q * t) ^ 2) := by rw [h_sc_p]
        _ = p ^ 2 * (R + r * Real.cos (q * t)) ^ 2 +
            q ^ 2 * r ^ 2 * (Real.sin (q * t) ^ 2 + Real.cos (q * t) ^ 2) := by ring
        _ = p ^ 2 * (R + r * Real.cos (q * t)) ^ 2 + q ^ 2 * r ^ 2 := by rw [h_sc_q]; ring
    have h_cos_lo : -1 ≤ Real.cos (q * t) := Real.neg_one_le_cos (q * t)
    have h_rad_lo : R - r ≤ R + r * Real.cos (q * t) := by nlinarith
    have h_Rr_pos : 0 < R - r := by linarith
    have h_sq_lo : (R - r) ^ 2 ≤ (R + r * Real.cos (q * t)) ^ 2 := by nlinarith
    have h_floor : p ^ 2 * (R - r) ^ 2 + q ^ 2 * r ^ 2 ≤ vx ^ 2 + vy ^ 2 + vz ^ 2 := by
      rw [h_v2]
      have hp2 : 0 ≤ p ^ 2 := sq_nonneg p
      nlinarith
    have h_pos : 0 < p ^ 2 * (R - r) ^ 2 + q ^ 2 * r ^ 2 := by
      by_cases hp : p = 0
      · subst hp
        have hq2 : 0 < q ^ 2 := by linarith
        have hr2 : 0 < r ^ 2 := sq_pos_of_pos hr
        nlinarith
      · have hp2 : 0 < p ^ 2 := sq_pos_of_ne_zero hp
        have hRr2 : 0 < (R - r) ^ 2 := sq_pos_of_pos h_Rr_pos
        have hq2r2 : 0 ≤ q ^ 2 * r ^ 2 := by positivity
        nlinarith
    exact ⟨h_v2, h_floor, h_pos⟩
  · intro s
    have h1 : (s + 2 * Real.pi) / 2 = s / 2 + Real.pi := by ring
    have h2 : (s + 4 * Real.pi) / 2 = s / 2 + 2 * Real.pi := by ring
    rw [h1, h2, Real.cos_add_pi, Real.sin_add_pi, Real.cos_add_two_pi, Real.sin_add_two_pi]
    exact ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩
  · intro q hq
    have hq_pos : 0 < (q : ℝ) := Nat.cast_pos.mpr hq
    have hq_ne : (q : ℝ) ≠ 0 := ne_of_gt hq_pos
    have h_sin_2pi : ∀ n : ℕ, Real.sin ((n : ℝ) * (2 * Real.pi)) = 0 := by
      intro n
      induction n with
      | zero => simp
      | succ m ih =>
          have h_step : ((m + 1 : ℕ) : ℝ) * (2 * Real.pi) = (m : ℝ) * (2 * Real.pi) + 2 * Real.pi := by
            push_cast; ring
          rw [h_step, Real.sin_add_two_pi, ih]
    let F : ℝ → ℝ := fun t => Real.sin ((q : ℝ) * t) / (q : ℝ)
    have h_deriv : ∀ t ∈ Set.uIcc (0 : ℝ) (2 * Real.pi), HasDerivAt F (Real.cos ((q : ℝ) * t)) t := by
      intro t _
      have h_lin : HasDerivAt (fun u : ℝ => (q : ℝ) * u) (q : ℝ) t := by
        simpa [mul_one] using (hasDerivAt_id t).const_mul (q : ℝ)
      have h_s : HasDerivAt (fun u : ℝ => Real.sin ((q : ℝ) * u)) (Real.cos ((q : ℝ) * t) * (q : ℝ)) t :=
        h_lin.sin
      have h_d := h_s.div_const (q : ℝ)
      have h_cancel : Real.cos ((q : ℝ) * t) * (q : ℝ) / (q : ℝ) = Real.cos ((q : ℝ) * t) := by
        field_simp [hq_ne]
      rwa [h_cancel] at h_d
    have h_cont : ContinuousOn (fun t : ℝ => Real.cos ((q : ℝ) * t)) (Set.uIcc (0 : ℝ) (2 * Real.pi)) :=
      (Real.continuous_cos.comp (continuous_const.mul continuous_id)).continuousOn
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt h_deriv h_cont.intervalIntegrable]
    dsimp [F]
    rw [mul_zero, Real.sin_zero, h_sin_2pi q]
    ring

end YangMillsBlueprint.Certificates
