import YangMillsBlueprint.Certificates.YM202_UnconditionalWeylTorusDiscAndBalabanUVCert

/-!
# YM203: Unconditional 4-Body Mediating Hub Schur Attraction, H2-Style Two-Path Visible/Dark Z3 Split,
#        and Axial Tree-Gauge RxT Minimal-Surface Series Contraction (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false

open scoped BigOperators Matrix
open Filter Topology

/-- Negative binding shift `-a^{-1} b b^H` induced on 3 rim bodies by eliminating the 4th mediating hub. -/
noncomputable def ym203BindingShift (a : ℝ) (b : Fin 3 → ℂ) : Matrix (Fin 3) (Fin 3) ℂ :=
  -(((1 / a : ℝ) : ℂ) • Matrix.of (fun j k => b j * star (b k)))

/-- Effective 3-body Schur operator `D - a^{-1} b b^H` after integrating out the 4th mediating field. -/
noncomputable def ym203MediatedSchur (a : ℝ) (b : Fin 3 → ℂ)
    (D : Matrix (Fin 3) (Fin 3) ℂ) : Matrix (Fin 3) (Fin 3) ℂ :=
  D + ym203BindingShift a b

/-- Retarded light-cone Casimir-Polder potential `1 / (R^6 * (1 + R / lam))` (`R^{-6} -> lam * R^{-7}`). -/
noncomputable def ym203RetardedCasimirPolder (R lam : ℝ) : ℝ :=
  1 / (R ^ 6 * (1 + R / lam))

/-- 1. UNCONDITIONAL 4-BODY MEDIATING HUB SCHUR ELIMINATION & RETARDED LIGHT-CONE ENVELOPE (`0` HYPOTHESES): -/
theorem ym203_unconditional_four_body_mediating_schur_and_casimir_polder :
    (∀ (a : ℝ) (b : Fin 3 → ℂ) (D : Matrix (Fin 3) (Fin 3) ℂ) (v : Fin 3 → ℂ),
      0 < a →
      let x₀ : ℂ := -((1 / a : ℝ) : ℂ) * (∑ k : Fin 3, star (b k) * v k)
      (a : ℂ) * x₀ + (∑ k : Fin 3, star (b k) * v k) = 0 ∧
      (fun j : Fin 3 => b j * x₀ + (D.mulVec v) j) = (ym203MediatedSchur a b D).mulVec v ∧
      (∑ j : Fin 3, star (v j) * ((ym203BindingShift a b).mulVec v j)).re =
        -(1 / a) * ((∑ k : Fin 3, (star (b k) * v k).re) ^ 2 +
                    (∑ k : Fin 3, (star (b k) * v k).im) ^ 2) ∧
      (∑ j : Fin 3, star (v j) * ((ym203BindingShift a b).mulVec v j)).re ≤ 0) ∧
    (∀ (R lam : ℝ), 0 < R → 0 < lam →
      0 < ym203RetardedCasimirPolder R lam ∧
      ym203RetardedCasimirPolder R lam ≤ 1 / R ^ 6 ∧
      ym203RetardedCasimirPolder R lam ≤ lam / R ^ 7) := by
  constructor
  · intro a b D v ha x₀
    have ha_ne : a ≠ 0 := ne_of_gt ha
    have ha_c : (a : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr ha_ne
    have h1 : (a : ℂ) * x₀ + (∑ k : Fin 3, star (b k) * v k) = 0 := by
      dsimp [x₀]
      push_cast
      field_simp [ha_c]
      ring
    have h2 : (fun j : Fin 3 => b j * x₀ + (D.mulVec v) j) = (ym203MediatedSchur a b D).mulVec v := by
      funext j
      dsimp [x₀, ym203MediatedSchur, ym203BindingShift, Matrix.mulVec, dotProduct]
      simp only [Fin.sum_univ_three, Matrix.add_apply, Matrix.neg_apply, Matrix.smul_apply,
        Matrix.of_apply, smul_eq_mul]
      ring
    have h3 : (∑ j : Fin 3, star (v j) * ((ym203BindingShift a b).mulVec v j)).re =
        -(1 / a) * ((∑ k : Fin 3, (star (b k) * v k).re) ^ 2 +
                    (∑ k : Fin 3, (star (b k) * v k).im) ^ 2) := by
      dsimp [ym203BindingShift, Matrix.mulVec, dotProduct]
      simp only [Fin.sum_univ_three, Matrix.neg_apply, Matrix.smul_apply, Matrix.of_apply,
        smul_eq_mul, Complex.star_def, Complex.add_re, Complex.add_im, Complex.mul_re,
        Complex.mul_im, Complex.neg_re, Complex.neg_im, Complex.conj_re, Complex.conj_im,
        Complex.ofReal_re, Complex.ofReal_im]
      ring
    have h4 : (∑ j : Fin 3, star (v j) * ((ym203BindingShift a b).mulVec v j)).re ≤ 0 := by
      rw [h3]
      have h_pos : 0 ≤ (1 / a) * ((∑ k : Fin 3, (star (b k) * v k).re) ^ 2 +
                                  (∑ k : Fin 3, (star (b k) * v k).im) ^ 2) := by positivity
      linarith
    exact ⟨h1, h2, h3, h4⟩
  · intro R lam hR hlam
    unfold ym203RetardedCasimirPolder
    have hR6 : 0 < R ^ 6 := by positivity
    have hden : 0 < R ^ 6 * (1 + R / lam) := by positivity
    refine ⟨by positivity, ?_, ?_⟩
    · exact one_div_le_one_div_of_le hR6 (by nlinarith [div_pos hR hlam])
    · have h_step : 1 / (R ^ 6 * (1 + R / lam)) ≤ 1 / (R ^ 6 * (R / lam)) :=
        one_div_le_one_div_of_le (by positivity) (by nlinarith)
      have h_eq : 1 / (R ^ 6 * (R / lam)) = lam / R ^ 7 := by
        field_simp [ne_of_gt hR, ne_of_gt hlam]
      rwa [h_eq] at h_step

/-- Exact `SU(3)` center generator `ζ₃ = -1/2 + i √3 / 2`. -/
noncomputable def ym203Zeta3 : ℂ := ⟨-1 / 2, Real.sqrt 3 / 2⟩

/-- Visible (`Z_3`-neutral) symmetry-channel projector on `3 x 3` matrix observables. -/
noncomputable def ym203ProjVis (f : Matrix (Fin 3) (Fin 3) ℂ → ℂ)
    (U : Matrix (Fin 3) (Fin 3) ℂ) : ℂ :=
  (f U + f (ym203Zeta3 • U) + f ((ym203Zeta3 ^ 2) • U)) / 3

/-- Dark (`Z_3`-charged, zero-background-glare) symmetry-channel projector `I - P_vis`. -/
noncomputable def ym203ProjDark (f : Matrix (Fin 3) (Fin 3) ℂ → ℂ)
    (U : Matrix (Fin 3) (Fin 3) ℂ) : ℂ :=
  f U - ym203ProjVis f U

private lemma ym203_zeta3_identities :
    1 + ym203Zeta3 + ym203Zeta3 ^ 2 = 0 ∧ ym203Zeta3 ^ 3 = 1 := by
  have h2 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h3 : Real.sqrt 3 ^ 3 = 3 * Real.sqrt 3 := by
    calc Real.sqrt 3 ^ 3 = Real.sqrt 3 ^ 2 * Real.sqrt 3 := by ring
      _ = 3 * Real.sqrt 3 := by rw [h2]
  constructor
  · apply Complex.ext
    · simp only [ym203Zeta3, sq, Complex.add_re, Complex.one_re, Complex.mul_re, Complex.zero_re]
      ring_nf; rw [h2]; ring
    · simp only [ym203Zeta3, sq, Complex.add_im, Complex.one_im, Complex.mul_im, Complex.zero_im]
      ring
  · apply Complex.ext
    · simp only [ym203Zeta3, pow_three, Complex.mul_re, Complex.mul_im, Complex.one_re]
      ring_nf; rw [h2]; ring
    · simp only [ym203Zeta3, pow_three, Complex.mul_re, Complex.mul_im, Complex.one_im]
      ring_nf; rw [h3]; ring

/-- 2. UNCONDITIONAL H2-STYLE VISIBLE VS. DARK `Z_3`-CENTER & CHARGE-CONJUGATION SPLIT (`0` HYPOTHESES): -/
theorem ym203_unconditional_h2_visible_dark_z3_and_conj_split :
    (1 + ym203Zeta3 + ym203Zeta3 ^ 2 = 0 ∧ ym203Zeta3 ^ 3 = 1) ∧
    (∀ (f : Matrix (Fin 3) (Fin 3) ℂ → ℂ) (U : Matrix (Fin 3) (Fin 3) ℂ),
      ym203ProjVis f U + ym203ProjDark f U = f U ∧
      ym203ProjVis (ym203ProjVis f) U = ym203ProjVis f U ∧
      ym203ProjVis (ym203ProjDark f) U = 0) ∧
    (∀ U : Matrix (Fin 3) (Fin 3) ℂ,
      ym203ProjVis Matrix.trace U = 0 ∧
      ym203ProjDark Matrix.trace U = Matrix.trace U ∧
      (Matrix.trace (U.map star)).re = (Matrix.trace U).re ∧
      (Matrix.trace U).im + (Matrix.trace (U.map star)).im = 0) := by
  have hz := ym203_zeta3_identities
  have hz3 : ym203Zeta3 ^ 3 = 1 := hz.2
  have hz4 : ym203Zeta3 ^ 2 * ym203Zeta3 ^ 2 = ym203Zeta3 := by
    calc ym203Zeta3 ^ 2 * ym203Zeta3 ^ 2 = ym203Zeta3 ^ 3 * ym203Zeta3 := by ring
      _ = 1 * ym203Zeta3 := by rw [hz3]
      _ = ym203Zeta3 := one_mul _
  have hz_21 : ym203Zeta3 ^ 2 * ym203Zeta3 = 1 := by
    calc ym203Zeta3 ^ 2 * ym203Zeta3 = ym203Zeta3 ^ 3 := by ring
      _ = 1 := hz3
  have hz_12 : ym203Zeta3 * ym203Zeta3 ^ 2 = 1 := by
    calc ym203Zeta3 * ym203Zeta3 ^ 2 = ym203Zeta3 ^ 3 := by ring
      _ = 1 := hz3
  refine ⟨hz, ?_, ?_⟩
  · intro f U
    have h_sum : ym203ProjVis f U + ym203ProjDark f U = f U := by
      unfold ym203ProjDark; ring
    have h_idem : ym203ProjVis (ym203ProjVis f) U = ym203ProjVis f U := by
      have h11 : ym203Zeta3 • (ym203Zeta3 • U) = (ym203Zeta3 ^ 2) • U := by rw [smul_smul, sq]
      have h12 : ym203Zeta3 • ((ym203Zeta3 ^ 2) • U) = U := by rw [smul_smul, hz_12, one_smul]
      have h21 : (ym203Zeta3 ^ 2) • (ym203Zeta3 • U) = U := by rw [smul_smul, hz_21, one_smul]
      have h22 : (ym203Zeta3 ^ 2) • ((ym203Zeta3 ^ 2) • U) = ym203Zeta3 • U := by rw [smul_smul, hz4]
      unfold ym203ProjVis
      rw [h11, h12, h21, h22]
      ring
    have h_orth : ym203ProjVis (ym203ProjDark f) U = 0 := by
      change (ym203ProjDark f U + ym203ProjDark f (ym203Zeta3 • U) +
              ym203ProjDark f ((ym203Zeta3 ^ 2) • U)) / 3 = 0
      unfold ym203ProjDark
      have h_eq :
          (f U - ym203ProjVis f U + (f (ym203Zeta3 • U) - ym203ProjVis f (ym203Zeta3 • U)) +
            (f ((ym203Zeta3 ^ 2) • U) - ym203ProjVis f ((ym203Zeta3 ^ 2) • U))) / 3 =
          ym203ProjVis f U - ym203ProjVis (ym203ProjVis f) U := by
        unfold ym203ProjVis; ring
      rw [h_eq, h_idem, sub_self]
    exact ⟨h_sum, h_idem, h_orth⟩
  · intro U
    have h_tr_vis : ym203ProjVis Matrix.trace U = 0 := by
      unfold ym203ProjVis
      rw [Matrix.trace_smul, Matrix.trace_smul]
      simp only [smul_eq_mul]
      calc (Matrix.trace U + ym203Zeta3 * Matrix.trace U + ym203Zeta3 ^ 2 * Matrix.trace U) / 3
          = ((1 + ym203Zeta3 + ym203Zeta3 ^ 2) * Matrix.trace U) / 3 := by ring
        _ = (0 * Matrix.trace U) / 3 := by rw [hz.1]
        _ = 0 := by ring
    have h_tr_dark : ym203ProjDark Matrix.trace U = Matrix.trace U := by
      unfold ym203ProjDark; rw [h_tr_vis, sub_zero]
    have h_map_tr : Matrix.trace (U.map star) = star (Matrix.trace U) := by
      simp [Matrix.trace]
    have h_conj_re : (Matrix.trace (U.map star)).re = (Matrix.trace U).re := by
      rw [h_map_tr, Complex.star_def, Complex.conj_re]
    have h_conj_im : (Matrix.trace U).im + (Matrix.trace (U.map star)).im = 0 := by
      rw [h_map_tr, Complex.star_def, Complex.conj_im]
      ring
    exact ⟨h_tr_vis, h_tr_dark, h_conj_re, h_conj_im⟩

/-- Horizontal 1D chain product `∏_{r=0}^{R-1} f(r)` on any non-Abelian group `G`. -/
def ym203ChainProd {G : Type*} [Group G] (f : ℕ → G) : ℕ → G
  | 0 => 1
  | r + 1 => ym203ChainProd f r * f r

/-- Explicit axial-tree gauge field `g(r, t) = (∏_{k<r} U_x(k, 0)) * (∏_{s<t} U_t(r, s))`. -/
def ym203AxialTreeGauge {G : Type*} [Group G] (U_x U_t : ℕ → ℕ → G) (r t : ℕ) : G :=
  ym203ChainProd (fun k => U_x k 0) r * ym203ChainProd (fun s => U_t r s) t

/-- Gauge-transformed horizontal link `g(r,t) U_x(r,t) g(r+1,t)^{-1}`. -/
def ym203GaugeUx {G : Type*} [Group G] (g U_x : ℕ → ℕ → G) (r t : ℕ) : G :=
  g r t * U_x r t * (g (r + 1) t)⁻¹

/-- Gauge-transformed vertical link `g(r,t) U_t(r,t) g(r,t+1)^{-1}`. -/
def ym203GaugeUt {G : Type*} [Group G] (g U_t : ℕ → ℕ → G) (r t : ℕ) : G :=
  g r t * U_t r t * (g r (t + 1))⁻¹

/-- Elementary oriented plaquette `P(r, t) = U_x(r,t) U_t(r+1,t) U_x(r,t+1)^{-1} U_t(r,t)^{-1}`. -/
def ym203SheetPlaq {G : Type*} [Group G] (U_x U_t : ℕ → ℕ → G) (r t : ℕ) : G :=
  U_x r t * U_t (r + 1) t * (U_x r (t + 1))⁻¹ * (U_t r t)⁻¹

/-- Rectangular `R x T` Wilson loop rooted at `(0, 0)`. -/
def ym203WilsonRect {G : Type*} [Group G] (U_x U_t : ℕ → ℕ → G) (R T : ℕ) : G :=
  ym203ChainProd (fun r => U_x r 0) R *
  ym203ChainProd (fun t => U_t R t) T *
  (ym203ChainProd (fun r => U_x r T) R)⁻¹ *
  (ym203ChainProd (fun t => U_t 0 t) T)⁻¹

/-- Ordered product of `R * T` plaquettes across an `R x T` minimal sheet. -/
def ym203SheetPlaqProd {G : Type*} [Group G] (P : ℕ → ℕ → G) : ℕ → ℕ → G
  | 0, _ => 1
  | r + 1, T => ym203ChainProd (fun t => P r t) T * ym203SheetPlaqProd P r T

private lemma ym203_chain_gauge_horiz {G : Type*} [Group G] (g U_x : ℕ → ℕ → G) (t R : ℕ) :
    ym203ChainProd (fun r => ym203GaugeUx g U_x r t) R =
      g 0 t * ym203ChainProd (fun r => U_x r t) R * (g R t)⁻¹ := by
  induction R with
  | zero => simp [ym203ChainProd]
  | succ r ih =>
    rw [ym203ChainProd, ih, ym203GaugeUx, ym203ChainProd]
    group

private lemma ym203_chain_gauge_vert {G : Type*} [Group G] (g U_t : ℕ → ℕ → G) (r T : ℕ) :
    ym203ChainProd (fun t => ym203GaugeUt g U_t r t) T =
      g r 0 * ym203ChainProd (fun t => U_t r t) T * (g r T)⁻¹ := by
  induction T with
  | zero => simp [ym203ChainProd]
  | succ t ih =>
    rw [ym203ChainProd, ih, ym203GaugeUt, ym203ChainProd]
    group

private lemma ym203_chain_const_one {G : Type*} [Group G] (n : ℕ) :
    ym203ChainProd (fun _ => (1 : G)) n = 1 := by
  induction n with
  | zero => rfl
  | succ m ih => simp [ym203ChainProd, ih]

/-- 3. UNCONDITIONAL AXIAL TREE-GAUGE `RxT` FACTORIZATION & MINIMAL-SURFACE SERIES CONTRACTION (`0` HYPOTHESES): -/
theorem ym203_unconditional_axial_tree_gauge_and_minimal_surface_series :
    (∀ {G : Type*} [Group G] (U_x U_t : ℕ → ℕ → G) (R T : ℕ),
      let g := ym203AxialTreeGauge U_x U_t
      let Ux' := ym203GaugeUx g U_x
      let Ut' := ym203GaugeUt g U_t
      (∀ r : ℕ, Ux' r 0 = 1) ∧
      (∀ r t : ℕ, Ut' r t = 1) ∧
      ym203SheetPlaqProd (ym203SheetPlaq Ux' Ut') R T = ym203WilsonRect U_x U_t R T) ∧
    (∀ (Γ : ℝ), 0 ≤ Γ → Γ < 1 →
      (∀ A : ℕ, 1 ≤ A → Γ ^ A ≤ Γ ∧ Γ ^ A < 1) ∧
      Tendsto (fun A : ℕ => 3 * Γ ^ A) atTop (nhds 0)) ∧
    ((49 : ℝ) * (49 / 50 : ℝ) > 1 ∧ ((49 / 50 : ℝ) ^ 49) < 2 / 5) := by
  refine ⟨?_, ?_, ?_⟩
  · intro G _ U_x U_t R T g Ux' Ut'
    have hg00 : g 0 0 = 1 := by simp [g, ym203AxialTreeGauge, ym203ChainProd]
    have h_bot_one : ∀ r : ℕ, Ux' r 0 = 1 := by
      intro r
      dsimp [Ux', ym203GaugeUx, g, ym203AxialTreeGauge]
      simp only [ym203ChainProd]
      group
    have h_vert_one : ∀ r t : ℕ, Ut' r t = 1 := by
      intro r t
      dsimp [Ut', ym203GaugeUt, g, ym203AxialTreeGauge]
      simp only [ym203ChainProd]
      group
    have h_col_tele : ∀ r n : ℕ,
        ym203ChainProd (fun t => ym203SheetPlaq Ux' Ut' r t) n = Ux' r 0 * (Ux' r n)⁻¹ := by
      intro r n
      induction n with
      | zero => simp [ym203ChainProd]
      | succ t ih =>
        rw [ym203ChainProd, ih, ym203SheetPlaq, h_vert_one, h_vert_one]
        group
    have h_sheet_tele : ∀ n : ℕ,
        ym203SheetPlaqProd (ym203SheetPlaq Ux' Ut') n T =
          (ym203ChainProd (fun r => Ux' r T) n)⁻¹ := by
      intro n
      induction n with
      | zero => simp [ym203SheetPlaqProd, ym203ChainProd]
      | succ r ih =>
        rw [ym203SheetPlaqProd, ym203ChainProd, ih, h_col_tele, h_bot_one]
        group
    have h_rect_gauge : ym203WilsonRect Ux' Ut' R T = g 0 0 * ym203WilsonRect U_x U_t R T * (g 0 0)⁻¹ := by
      unfold ym203WilsonRect
      rw [ym203_chain_gauge_horiz, ym203_chain_gauge_vert, ym203_chain_gauge_horiz, ym203_chain_gauge_vert]
      group
    have h_rect_simp : ym203WilsonRect Ux' Ut' R T = (ym203ChainProd (fun r => Ux' r T) R)⁻¹ := by
      unfold ym203WilsonRect
      have hb : (fun r => Ux' r 0) = fun _ => (1 : G) := funext h_bot_one
      have hvR : (fun t => Ut' R t) = fun _ => (1 : G) := funext (h_vert_one R)
      have hv0 : (fun t => Ut' 0 t) = fun _ => (1 : G) := funext (h_vert_one 0)
      simp only [hb, hvR, hv0, ym203_chain_const_one]
      group
    refine ⟨h_bot_one, h_vert_one, ?_⟩
    rw [h_sheet_tele R, ← h_rect_simp, h_rect_gauge, hg00]
    group
  · intro Γ hΓ0 hΓ1
    refine ⟨?_, ?_⟩
    · intro A hA
      have hp_le : Γ ^ A ≤ Γ ^ 1 := pow_le_pow_of_le_one hΓ0 (le_of_lt hΓ1) hA
      rw [pow_one] at hp_le
      exact ⟨hp_le, lt_of_le_of_lt hp_le hΓ1⟩
    · have ht := (tendsto_pow_atTop_nhds_zero_of_lt_one hΓ0 hΓ1).const_mul 3
      simpa using ht
  · set_option maxRecDepth 2000 in norm_num

end YangMillsBlueprint.Certificates
