import YangMillsBlueprint.Certificates.YM211_WholeWorkRosettaBridgeAndTorusDonutWindingCert

/-!
# YM212: Star-Birth `50% / 50%` Virial Split & Gamow Tunneling Window, Orthogonal Torus
#        Multi-Wavelength Harvester Breaking the Planar `μ * L_d` Ceiling, and Tandem
#        Window Cascade & Carnot-Bounded Rectenna (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false

open scoped BigOperators
open Filter Topology

/-- 1. STAR-BIRTH `50% / 50%` VIRIAL SPLIT & CALCULUS-FREE GAMOW TUNNELING WINDOW (`0` HYPOTHESES):
       (a) Kelvin-Helmholtz gravitational contraction (`U_f < U_i`, `2*K + U = 0`, `ΔK + ΔU + E_rad = 0`)
           splits released potential energy `-(U_f - U_i) > 0` into exact `50%` core thermal heating
           `K_f - K_i = -(U_f - U_i) / 2 > 0` and exact `50%` radiated starlight `E_rad = -(U_f - U_i) / 2 > 0`;
       (b) Gamow fusion window (`x > 0`, `T > 0`, `b > 0`, `2 * x_*^3 = b * T`):
           `(x^2 / T + b / x) - 3 * x_*^2 / T = (x - x_*)^2 * (x + 2 * x_*) / (T * x) ≥ 0`,
           vanishing if and only if `x = x_*`. -/
theorem ym212_star_birth_virial_half_split_and_gamow_fusion_window :
    (∀ (U_i U_f K_i K_f E_rad : ℝ),
      U_f < U_i → 2 * K_i + U_i = 0 → 2 * K_f + U_f = 0 →
      (K_f - K_i) + (U_f - U_i) + E_rad = 0 →
      K_f - K_i = -(U_f - U_i) / 2 ∧
      E_rad = -(U_f - U_i) / 2 ∧
      0 < K_f - K_i ∧
      K_f - K_i = E_rad ∧
      (K_f - K_i) + E_rad = -(U_f - U_i)) ∧
    (∀ (x x_star T b : ℝ),
      0 < x → 0 < x_star → 0 < T → 2 * x_star ^ 3 = b * T →
      (x ^ 2 / T + b / x) - 3 * x_star ^ 2 / T =
        (x - x_star) ^ 2 * (x + 2 * x_star) / (T * x) ∧
      0 ≤ (x ^ 2 / T + b / x) - 3 * x_star ^ 2 / T ∧
      ((x ^ 2 / T + b / x) - 3 * x_star ^ 2 / T = 0 ↔ x = x_star)) := by
  refine ⟨?_, ?_⟩
  · intro U_i U_f K_i K_f E_rad hU hKi hKf hE
    exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith⟩
  · intro x x_star T b hx hxs hT h_gamow
    have hx_ne : x ≠ 0 := ne_of_gt hx
    have hT_ne : T ≠ 0 := ne_of_gt hT
    have hb_eq : b = 2 * x_star ^ 3 / T := by
      field_simp [hT_ne]; linarith
    have h_id : (x ^ 2 / T + b / x) - 3 * x_star ^ 2 / T =
        (x - x_star) ^ 2 * (x + 2 * x_star) / (T * x) := by
      rw [hb_eq]
      field_simp [hx_ne, hT_ne]; try ring
    have h_pos_fac : 0 < x + 2 * x_star := by linarith
    have h_pos_den : 0 < T * x := mul_pos hT hx
    have h_nonneg : 0 ≤ (x ^ 2 / T + b / x) - 3 * x_star ^ 2 / T := by
      rw [h_id]
      exact div_nonneg (mul_nonneg (sq_nonneg _) (le_of_lt h_pos_fac)) (le_of_lt h_pos_den)
    refine ⟨h_id, h_nonneg, ?_⟩
    rw [h_id, div_eq_zero_iff]
    constructor
    · intro h0
      rcases h0 with h_num | h_den
      · rcases mul_eq_zero.mp h_num with hsq | hlin
        · exact sub_eq_zero.mp (sq_eq_zero_iff.mp hsq)
        · linarith
      · exfalso; exact ne_of_gt h_pos_den h_den
    · intro h_eq
      left; rw [h_eq]; ring

/-- 2. PLANAR WAFER `μ * L_d` CEILING VS. ORTHOGONAL TORUS MULTI-WAVELENGTH HARVESTER (`0` HYPOTHESES):
       (a) Any collinear planar junction of thickness `d > 0` (`μ > 0`, `L_d > 0`) obeys
           `0 < (1 - exp(-μ*d)) * exp(-d / L_d) < μ * L_d`;
       (b) Decoupling photon toroidal circulation `2 * π * R * N` (`R > 0`, `N : ℕ`) from radial carrier
           extraction `r > 0` yields `0 ≤ η_torus(N) < 1` (strict First-Law conservation) with
           `lim_{N → ∞} η_torus(N) = exp(-r / L_d)`, strictly beating `μ * L_d` (and hence every planar
           wafer thickness `d > 0`) whenever `μ * L_d < exp(-r / L_d)`. -/
theorem ym212_planar_wafer_ceiling_vs_orthogonal_torus_harvester :
    (∀ (μ L_d d : ℝ), 0 < μ → 0 < L_d → 0 < d →
      0 < (1 - Real.exp (-(μ * d))) * Real.exp (-(d / L_d)) ∧
      (1 - Real.exp (-(μ * d))) * Real.exp (-(d / L_d)) < μ * L_d) ∧
    (∀ (μ L_d R r : ℝ), 0 < μ → 0 < L_d → 0 < R → 0 < r →
      let η_torus : ℕ → ℝ :=
        fun N => (1 - Real.exp (-(μ * (2 * Real.pi * R * (N : ℝ))))) * Real.exp (-(r / L_d))
      (∀ N : ℕ, 0 ≤ η_torus N ∧ η_torus N < 1) ∧
      Tendsto η_torus atTop (nhds (Real.exp (-(r / L_d)))) ∧
      (μ * L_d < Real.exp (-(r / L_d)) →
        ∃ N : ℕ, μ * L_d < η_torus N)) := by
  refine ⟨?_, ?_⟩
  · intro μ L_d d hμ hLd hd
    have hμd : 0 < μ * d := mul_pos hμ hd
    have hu : 0 < d / L_d := div_pos hd hLd
    have hexp_lt1 : Real.exp (-(μ * d)) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    have h1_pos : 0 < 1 - Real.exp (-(μ * d)) := by linarith
    have h2_pos : 0 < Real.exp (-(d / L_d)) := Real.exp_pos _
    have h1_le : 1 - Real.exp (-(μ * d)) ≤ μ * d := by
      linarith [Real.add_one_le_exp (-(μ * d))]
    have hu_lt_exp : d / L_d < Real.exp (d / L_d) := by
      linarith [Real.add_one_le_exp (d / L_d)]
    have hu_prod_lt1 : (d / L_d) * Real.exp (-(d / L_d)) < 1 := by
      rw [Real.exp_neg]
      exact (mul_inv_lt_iff₀ (Real.exp_pos _)).mpr (by linarith)
    have h_step1 : (1 - Real.exp (-(μ * d))) * Real.exp (-(d / L_d)) ≤
        (μ * d) * Real.exp (-(d / L_d)) :=
      mul_le_mul_of_nonneg_right h1_le (le_of_lt h2_pos)
    have h_step2 : (μ * d) * Real.exp (-(d / L_d)) < μ * L_d := by
      have h_rew : (μ * d) * Real.exp (-(d / L_d)) =
          (μ * L_d) * ((d / L_d) * Real.exp (-(d / L_d))) := by
        field_simp [ne_of_gt hLd]; try ring
      rw [h_rew]
      nlinarith [mul_pos hμ hLd]
    exact ⟨mul_pos h1_pos h2_pos, lt_of_le_of_lt h_step1 h_step2⟩
  · intro μ L_d R r hμ hLd hR hr η_torus
    have hpi : 0 < Real.pi := Real.pi_pos
    have hκ : 0 < μ * (2 * Real.pi * R) := by positivity
    have h_rad_lt1 : Real.exp (-(r / L_d)) < 1 :=
      Real.exp_lt_one_iff.mpr (by linarith [div_pos hr hLd])
    have h_rad_pos : 0 < Real.exp (-(r / L_d)) := Real.exp_pos _
    have h_bounds : ∀ N : ℕ, 0 ≤ η_torus N ∧ η_torus N < 1 := by
      intro N
      dsimp [η_torus]
      have harg_nonneg : 0 ≤ μ * (2 * Real.pi * R * (N : ℝ)) := by positivity
      have hexp_le1 : Real.exp (-(μ * (2 * Real.pi * R * (N : ℝ)))) ≤ 1 :=
        Real.exp_le_one_iff.mpr (by linarith)
      have h_abs_nonneg : 0 ≤ 1 - Real.exp (-(μ * (2 * Real.pi * R * (N : ℝ)))) := by linarith
      have h_abs_le1 : 1 - Real.exp (-(μ * (2 * Real.pi * R * (N : ℝ)))) ≤ 1 := by
        linarith [Real.exp_pos (-(μ * (2 * Real.pi * R * (N : ℝ))))]
      refine ⟨mul_nonneg h_abs_nonneg (le_of_lt h_rad_pos), ?_⟩
      have h_le_rad : (1 - Real.exp (-(μ * (2 * Real.pi * R * (N : ℝ))))) * Real.exp (-(r / L_d)) ≤
          1 * Real.exp (-(r / L_d)) :=
        mul_le_mul_of_nonneg_right h_abs_le1 (le_of_lt h_rad_pos)
      linarith
    have h_tendsto : Tendsto η_torus atTop (nhds (Real.exp (-(r / L_d)))) := by
      have h_top : Tendsto (fun N : ℕ => (μ * (2 * Real.pi * R)) * (N : ℝ)) atTop atTop :=
        Filter.Tendsto.const_mul_atTop hκ tendsto_natCast_atTop_atTop
      have h_exp0 : Tendsto (fun N : ℕ => Real.exp (-((μ * (2 * Real.pi * R)) * (N : ℝ))))
          atTop (nhds 0) :=
        Real.tendsto_exp_neg_atTop_nhds_zero.comp h_top
      have h_rew : η_torus = fun N : ℕ =>
          (1 - Real.exp (-((μ * (2 * Real.pi * R)) * (N : ℝ)))) * Real.exp (-(r / L_d)) := by
        funext N; dsimp [η_torus]; ring_nf
      rw [h_rew]
      have h_one_sub : Tendsto (fun N : ℕ => (1 : ℝ) - Real.exp (-((μ * (2 * Real.pi * R)) * (N : ℝ))))
          atTop (nhds ((1 : ℝ) - 0)) :=
        (tendsto_const_nhds (x := (1 : ℝ))).sub h_exp0
      simpa [sub_zero, one_mul] using h_one_sub.mul_const (Real.exp (-(r / L_d)))
    refine ⟨h_bounds, h_tendsto, ?_⟩
    intro h_beat
    exact (h_tendsto.eventually (Ioi_mem_nhds h_beat)).exists

/-- 3. WINDOWED TANDEM SPECTRAL GAIN, CARNOT BOUND & FAST TUNNELING RECTENNA CUTOFF (`0` HYPOTHESES):
       (a) Splitting a two-band photon flux `(Φ₁, Φ₂ > 0)` at energies `0 < E₁ < E₂` across a selective
           windowed tandem (`E₂` top + `E₁` bottom) beats single-bandgap `E₁` harvesting by exact saved
           thermalization heat `Φ₂ * (E₂ - E₁) > 0`, while obeying `P_tandem ≤ Φ₁*E_ph1 + Φ₂*E_ph2`
           for `E₁ ≤ E_ph1`, `E₂ ≤ E_ph2`;
       (b) Carnot thermal radiative efficiency `1 - T_c / T_h` lies strictly in `(0, 1)` for `0 < T_c < T_h`;
       (c) Tunneling rectenna RC transfer `1 / (1 + (ω * τ_RC)^2)` exceeds `1/2` iff `|ω * τ_RC| < 1`. -/
theorem ym212_windowed_tandem_cascade_carnot_bound_and_rectenna_cutoff :
    (∀ (Φ₁ Φ₂ E₁ E₂ E_ph1 E_ph2 : ℝ),
      0 < Φ₁ → 0 < Φ₂ → 0 < E₁ → E₁ < E₂ → E₁ ≤ E_ph1 → E₂ ≤ E_ph2 →
      let P_single := (Φ₁ + Φ₂) * E₁
      let P_tandem := Φ₁ * E₁ + Φ₂ * E₂
      P_tandem - P_single = Φ₂ * (E₂ - E₁) ∧
      0 < P_tandem - P_single ∧
      P_tandem ≤ Φ₁ * E_ph1 + Φ₂ * E_ph2) ∧
    (∀ (T_c T_h : ℝ), 0 < T_c → T_c < T_h →
      0 < 1 - T_c / T_h ∧ 1 - T_c / T_h < 1) ∧
    (∀ u : ℝ, (1 / 2 : ℝ) < 1 / (1 + u ^ 2) ↔ u ^ 2 < 1) := by
  refine ⟨?_, ?_, ?_⟩
  · intro Φ₁ Φ₂ E₁ E₂ E_ph1 E_ph2 hΦ1 hΦ2 hE1 hE12 hph1 hph2 P_single P_tandem
    have h_diff : P_tandem - P_single = Φ₂ * (E₂ - E₁) := by
      dsimp [P_tandem, P_single]; ring
    have h_pos : 0 < P_tandem - P_single := by
      rw [h_diff]; exact mul_pos hΦ2 (by linarith)
    have h_conservation : P_tandem ≤ Φ₁ * E_ph1 + Φ₂ * E_ph2 := by
      dsimp [P_tandem]; nlinarith
    exact ⟨h_diff, h_pos, h_conservation⟩
  · intro T_c T_h hTc hTh_gt
    have hTh_pos : 0 < T_h := lt_trans hTc hTh_gt
    have h_rat_pos : 0 < T_c / T_h := div_pos hTc hTh_pos
    have h_rat_lt1 : T_c / T_h < 1 := (div_lt_one hTh_pos).mpr hTh_gt
    exact ⟨by linarith, by linarith⟩
  · intro u
    have h1u : 0 < 1 + u ^ 2 := by positivity
    rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 2) h1u]
    constructor <;> intro h <;> linarith

end YangMillsBlueprint.Certificates
