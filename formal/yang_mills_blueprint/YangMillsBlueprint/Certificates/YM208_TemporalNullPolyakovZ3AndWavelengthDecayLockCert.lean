import YangMillsBlueprint.Certificates.YM207_AlpogeChainedRGAndNullConeGaugeGravityCert

/-!
# YM208: Temporal-Null Gauge Electric Transition, Polyakov `Z_3` Null-Average Correlator
#        Preservation, and Dyadic Wavelength-to-Decay Lockstep vs. Single-Disc UV Collapse
#        (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false

open scoped BigOperators
open Filter Topology

/-- Temporal-spatial plaquette holonomy `U_t * V_1 * U_next⁻¹ * V_0⁻¹` on any group `G`. -/
def ym208TemporalPlaquette {G : Type*} [Group G] (U_t V_1 U_next V_0 : G) : G :=
  U_t * V_1 * U_next⁻¹ * V_0⁻¹

/-- Explicit `SU(3)` center generator `ω = -1/2 + i √3 / 2 ∈ ℂ`. -/
noncomputable def ym208OmegaZ3 : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩

/-- Explicit `Z_3` center elements `(1, ω, ω^2)` on `Fin 3 → ℂ`. -/
noncomputable def ym208Z3Phase : Fin 3 → ℂ
  | 0 => 1
  | 1 => ym208OmegaZ3
  | 2 => ym208OmegaZ3 ^ 2

/-- 1. TEMPORAL-NULL GAUGE ELECTRIC TRANSITION & CONJUGACY INVARIANCE (`0` HYPOTHESES):
       (a) Setting temporal links to the identity (`V_0 = V_1 = 1`, temporal gauge) reduces
           the temporal-spatial plaquette identically to the inter-slice transition `U_t * U_next⁻¹`,
           vanishing (`= 1`) if and only if the spatial link is static (`U_t = U_next`);
       (b) Under arbitrary 4-corner site gauge transformations `(g00, g10, g01, g11)`, the temporal
           plaquette conjugates by `g00`, preserving every class function `χ` identically. -/
theorem ym208_temporal_null_gauge_electric_transition_and_invariance :
    (∀ {G : Type*} [Group G] (U_t U_next : G),
      ym208TemporalPlaquette U_t 1 U_next 1 = U_t * U_next⁻¹ ∧
      (ym208TemporalPlaquette U_t 1 U_next 1 = 1 ↔ U_t = U_next)) ∧
    (∀ {G : Type*} [Group G] {α : Type*} (χ : G → α)
      (_h_conj : ∀ g u : G, χ (g * u * g⁻¹) = χ u)
      (U_t V_1 U_next V_0 g00 g10 g01 g11 : G),
      let U_t' := g00 * U_t * g10⁻¹
      let V_1' := g10 * V_1 * g11⁻¹
      let U_next' := g01 * U_next * g11⁻¹
      let V_0' := g00 * V_0 * g01⁻¹
      ym208TemporalPlaquette U_t' V_1' U_next' V_0' =
        g00 * ym208TemporalPlaquette U_t V_1 U_next V_0 * g00⁻¹ ∧
      χ (ym208TemporalPlaquette U_t' V_1' U_next' V_0') =
        χ (ym208TemporalPlaquette U_t V_1 U_next V_0)) := by
  refine ⟨?_, ?_⟩
  · intro G _ U_t U_next
    have h_red : ym208TemporalPlaquette U_t 1 U_next 1 = U_t * U_next⁻¹ := by
      dsimp [ym208TemporalPlaquette]; group
    refine ⟨h_red, ?_⟩
    rw [h_red, mul_inv_eq_one]
  · intro G _ α χ h_conj U_t V_1 U_next V_0 g00 g10 g01 g11 U_t' V_1' U_next' V_0'
    have h_p : ym208TemporalPlaquette U_t' V_1' U_next' V_0' =
        g00 * ym208TemporalPlaquette U_t V_1 U_next V_0 * g00⁻¹ := by
      dsimp [ym208TemporalPlaquette, U_t', V_1', U_next', V_0']
      group
    exact ⟨h_p, by rw [h_p, h_conj]⟩

private lemma ym208_omega_normSq_and_sum :
    Complex.normSq ym208OmegaZ3 = 1 ∧
    (1 : ℂ) + ym208OmegaZ3 + ym208OmegaZ3 ^ 2 = 0 ∧
    ym208OmegaZ3 ^ 3 = 1 := by
  have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num)
  have h_norm : Complex.normSq ym208OmegaZ3 = 1 := by
    dsimp [ym208OmegaZ3, Complex.normSq]
    nlinarith [hsq3]
  have h_sum : (1 : ℂ) + ym208OmegaZ3 + ym208OmegaZ3 ^ 2 = 0 := by
    apply Complex.ext
    · simp only [ym208OmegaZ3, sq, Complex.add_re, Complex.one_re, Complex.mul_re, Complex.zero_re]
      nlinarith [hsq3]
    · simp only [ym208OmegaZ3, sq, Complex.add_im, Complex.one_im, Complex.mul_im, Complex.zero_im]
      ring
  have h_cube : ym208OmegaZ3 ^ 3 = 1 := by
    calc ym208OmegaZ3 ^ 3
      _ = (ym208OmegaZ3 - 1) * ((1 : ℂ) + ym208OmegaZ3 + ym208OmegaZ3 ^ 2) + 1 := by ring
      _ = (ym208OmegaZ3 - 1) * 0 + 1 := by rw [h_sum]
      _ = 1 := by ring
  exact ⟨h_norm, h_sum, h_cube⟩

/-- 2. POLYAKOV `Z_3` NULL 1-POINT AVERAGE VS. EXACT 2-POINT CORRELATOR PRESERVATION (`0` HYPOTHESES):
       Proves for the `Z_3` center orbit `{1, ω, ω^2}`:
       (a) Every `ζ_k` has unit modulus `|ζ_k|^2 = 1` and `∑_{k=0}^2 ζ_k = 0`;
       (b) The `Z_3`-averaged 1-point Polyakov loop trace `(1/3) ∑_{k=0}^2 (ζ_k * z)` is identically `0`;
       (c) The `Z_3`-averaged 2-point conjugate correlator `(1/3) ∑_{k=0}^2 (ζ_k * z₁) * star (ζ_k * z₂)`
           equals `z₁ * star z₂` identically (and `(1/3) ∑_{k=0}^2 |ζ_k * z|^2 = |z|^2 > 0` for `z ≠ 0`). -/
theorem ym208_polyakov_z3_null_average_and_positive_correlator_preservation :
    (∀ k : Fin 3, Complex.normSq (ym208Z3Phase k) = 1) ∧
    (∑ k : Fin 3, ym208Z3Phase k) = 0 ∧
    (∀ z : ℂ, (1 / 3 : ℂ) * (∑ k : Fin 3, ym208Z3Phase k * z) = 0) ∧
    (∀ z₁ z₂ : ℂ,
      (1 / 3 : ℂ) * (∑ k : Fin 3, (ym208Z3Phase k * z₁) * star (ym208Z3Phase k * z₂)) =
        z₁ * star z₂) ∧
    (∀ z : ℂ, z ≠ 0 →
      0 < (1 / 3 : ℝ) * (∑ k : Fin 3, Complex.normSq (ym208Z3Phase k * z))) := by
  rcases ym208_omega_normSq_and_sum with ⟨h_norm, h_sum, _⟩
  have h_unit : ∀ k : Fin 3, Complex.normSq (ym208Z3Phase k) = 1 := by
    intro k
    fin_cases k
    · simp [ym208Z3Phase]
    · simpa [ym208Z3Phase] using h_norm
    · simp [ym208Z3Phase, map_pow, h_norm]
  have h_z3_zero : (∑ k : Fin 3, ym208Z3Phase k) = 0 := by
    rw [Fin.sum_univ_three]
    dsimp [ym208Z3Phase]
    exact h_sum
  refine ⟨h_unit, h_z3_zero, ?_, ?_, ?_⟩
  · intro z
    rw [← Finset.sum_mul, h_z3_zero, zero_mul, mul_zero]
  · intro z₁ z₂
    have h_term : ∀ k : Fin 3,
        (ym208Z3Phase k * z₁) * star (ym208Z3Phase k * z₂) = z₁ * star z₂ := by
      intro k
      have h_mul_conj : ym208Z3Phase k * star (ym208Z3Phase k) = 1 := by
        rw [Complex.star_def, Complex.mul_conj, h_unit k, Complex.ofReal_one]
      calc (ym208Z3Phase k * z₁) * star (ym208Z3Phase k * z₂)
        _ = (ym208Z3Phase k * star (ym208Z3Phase k)) * (z₁ * star z₂) := by
          simp only [star_mul']; ring
        _ = 1 * (z₁ * star z₂) := by rw [h_mul_conj]
        _ = z₁ * star z₂ := one_mul _
    rw [Fin.sum_univ_three, h_term 0, h_term 1, h_term 2]
    ring
  · intro z hz
    have hz_pos : 0 < Complex.normSq z := Complex.normSq_pos.mpr hz
    have h_nsq : ∀ k : Fin 3, Complex.normSq (ym208Z3Phase k * z) = Complex.normSq z := by
      intro k; rw [map_mul, h_unit k, one_mul]
    rw [Fin.sum_univ_three, h_nsq 0, h_nsq 1, h_nsq 2]
    linarith

/-- 3. DYADIC WAVELENGTH-TO-DECAY LOCKSTEP IDENTITY & BLOCKED-IR VS. SINGLE-DISC UV COLLAPSE (`0` HYPOTHESES):
       Along the 1-loop `SU(3)` running stiffness `β_k = β_0 + (2 * b_0 * log 2) * k` (`b_0 = 11 / (16 * π^2)`):
       (a) Exact wavelength-coupling lock: `a_0 * exp(-(β_k - β_0) / (2 * b_0)) = a_0 * (1/2)^k`;
       (b) Blocked coarse-IR attenuation `0 < γ_IR <= 1 - Δ_IR` (`0 < Δ_IR < 1`) at scale `a_0 > 0`
           gives a `k`-independent physical decay floor `0 < Δ_IR / a_0 <= (-log γ_IR) / a_0`;
       (c) Conversely, applying the unblocked single-plaquette factor `c_0 * exp(-160 * β_k)` directly at
           microscopic spacing `a_k = a_0 * (1/2)^k` yields `μ_naive(k) -> 0` as `k -> ∞`. -/
theorem ym208_dyadic_wavelength_lockstep_and_blocked_vs_single_disc_decay :
    let b0_su3 : ℝ := 11 / (16 * Real.pi ^ 2)
    let Δβ : ℝ := 2 * b0_su3 * Real.log 2
    let β_seq (β₀ : ℝ) (k : ℕ) : ℝ := β₀ + Δβ * (k : ℝ)
    (∀ (a₀ β₀ : ℝ) (k : ℕ),
      a₀ * Real.exp (-((β_seq β₀ k - β₀) / (2 * b0_su3))) = a₀ * ((1 / 2 : ℝ) ^ k)) ∧
    (∀ (a₀ γ_IR Δ_IR : ℝ),
      0 < a₀ → 0 < γ_IR → 0 < Δ_IR → γ_IR ≤ 1 - Δ_IR →
      0 < Δ_IR / a₀ ∧ Δ_IR / a₀ ≤ (-Real.log γ_IR) / a₀) ∧
    (∀ (a₀ c₀ β₀ : ℝ), 0 < a₀ →
      Tendsto (fun k : ℕ => (c₀ * Real.exp (-(160 * β_seq β₀ k))) / (a₀ * ((1 / 2 : ℝ) ^ k)))
        atTop (nhds 0)) := by
  intro b0_su3 Δβ β_seq
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hb0_pos : 0 < b0_su3 := by dsimp [b0_su3]; positivity
  have hb0_ne : b0_su3 ≠ 0 := ne_of_gt hb0_pos
  have h_exp_half : ∀ k : ℕ, Real.exp (-((k : ℝ) * Real.log 2)) = (1 / 2 : ℝ) ^ k := by
    intro k
    have h_rew : -((k : ℝ) * Real.log 2) = (k : ℝ) * (-Real.log 2) := by ring
    rw [h_rew, Real.exp_nat_mul, Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 2)]
    norm_num
  have h_lock : ∀ (a₀ β₀ : ℝ) (k : ℕ),
      a₀ * Real.exp (-((β_seq β₀ k - β₀) / (2 * b0_su3))) = a₀ * ((1 / 2 : ℝ) ^ k) := by
    intro a₀ β₀ k
    have h_arg : -((β_seq β₀ k - β₀) / (2 * b0_su3)) = -((k : ℝ) * Real.log 2) := by
      dsimp [β_seq, Δβ]
      field_simp [hb0_ne]
      ring
    rw [h_arg, h_exp_half k]
  refine ⟨h_lock, ?_, ?_⟩
  · intro a₀ γ_IR Δ_IR ha₀ hγ_pos hΔ_pos hγ_le
    have h_exp_le : γ_IR ≤ Real.exp (-Δ_IR) :=
      le_trans hγ_le (by linarith [Real.add_one_le_exp (-Δ_IR)])
    have h_log : Real.log γ_IR ≤ -Δ_IR := by
      have hm := Real.log_le_log hγ_pos h_exp_le
      rwa [Real.log_exp] at hm
    have h_neg_log : Δ_IR ≤ -Real.log γ_IR := by linarith
    exact ⟨div_pos hΔ_pos ha₀, div_le_div_of_nonneg_right h_neg_log (le_of_lt ha₀)⟩
  · intro a₀ c₀ β₀ ha₀
    have ha0_ne : a₀ ≠ 0 := ne_of_gt ha₀
    let κ_collapse : ℝ := 160 * Δβ - Real.log 2
    have hκ_pos : 0 < κ_collapse := by
      have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
      have hpi2_le : Real.pi ^ 2 ≤ 16 := by nlinarith [Real.pi_pos, Real.pi_le_four]
      have h320_gt : 1 < 320 * b0_su3 := by
        dsimp [b0_su3]
        have h16pi2_pos : 0 < 16 * Real.pi ^ 2 := by positivity
        rw [show (320 : ℝ) * (11 / (16 * Real.pi ^ 2)) = 3520 / (16 * Real.pi ^ 2) by ring,
            lt_div_iff₀ h16pi2_pos]
        linarith
      dsimp [κ_collapse, Δβ]
      nlinarith
    have h_rew_seq : (fun k : ℕ => (c₀ * Real.exp (-(160 * β_seq β₀ k))) / (a₀ * ((1 / 2 : ℝ) ^ k))) =
        (fun k : ℕ => (c₀ * Real.exp (-(160 * β₀)) / a₀) * Real.exp (-(κ_collapse * (k : ℝ)))) := by
      funext k
      rw [← h_exp_half k]
      have h_e_pos : 0 < Real.exp (-((k : ℝ) * Real.log 2)) := Real.exp_pos _
      have h_div_exp : Real.exp (-(160 * β_seq β₀ k)) / Real.exp (-((k : ℝ) * Real.log 2)) =
          Real.exp (-(160 * β₀)) * Real.exp (-(κ_collapse * (k : ℝ))) := by
        rw [← Real.exp_sub, ← Real.exp_add]
        congr 1
        dsimp [β_seq, κ_collapse]
        ring
      calc (c₀ * Real.exp (-(160 * β_seq β₀ k))) / (a₀ * Real.exp (-((k : ℝ) * Real.log 2)))
        _ = (c₀ / a₀) * (Real.exp (-(160 * β_seq β₀ k)) / Real.exp (-((k : ℝ) * Real.log 2))) := by
          field_simp [ha0_ne, ne_of_gt h_e_pos]
        _ = (c₀ / a₀) * (Real.exp (-(160 * β₀)) * Real.exp (-(κ_collapse * (k : ℝ)))) := by
          rw [h_div_exp]
        _ = (c₀ * Real.exp (-(160 * β₀)) / a₀) * Real.exp (-(κ_collapse * (k : ℝ))) := by ring
    rw [h_rew_seq]
    have h_top : Tendsto (fun k : ℕ => κ_collapse * (k : ℝ)) atTop atTop :=
      Filter.Tendsto.const_mul_atTop hκ_pos tendsto_natCast_atTop_atTop
    have h_exp0 : Tendsto (fun k : ℕ => Real.exp (-(κ_collapse * (k : ℝ)))) atTop (nhds 0) :=
      Real.tendsto_exp_neg_atTop_nhds_zero.comp h_top
    simpa [mul_zero] using h_exp0.const_mul (c₀ * Real.exp (-(160 * β₀)) / a₀)

/-- 4. MÖBIUS HALF-TWIST PLANE BOUNDARY, ZERO-MODE EXCLUSION & DOUBLE-TRAVERSAL RESTORATION (`0` HYPOTHESES):
       Formalizes the Möbius-strip anti-periodic plane mechanism (`ψ(x + L) = -ψ(x)`):
       (a) Zero-Mode Exclusion: any spatially constant mode `c : ℂ` obeying the Möbius half-twist
           `c = -c` vanishes identically (`c = 0`), killing the untwisted `k = 0` massless constant mode;
       (b) Double-Cover Involution: the Möbius twist `M(z) = -z` reverses orientation on one loop
           (`M z ≠ z` for `z ≠ 0`) and restores identity on two loops (`M (M z) = z`);
       (c) Half-Wavelength Fundamental Mode: for any strip length `L ≠ 0`, the half-integer wave
           `ψ_half(x) = cos(π * x / L)` satisfies anti-periodicity `ψ_half(x + L) = -ψ_half(x)` on one
           traversal and full periodicity `ψ_half(x + 2*L) = ψ_half(x)` on two traversals, locking a
           strictly positive fundamental wavenumber `π / L > 0` for `L > 0`. -/
theorem ym208_mobius_half_twist_double_cover_and_zero_mode_exclusion :
    (∀ c : ℂ, (c = -c ↔ c = 0)) ∧
    (∀ z : ℂ, (-(-z) = z) ∧ (z ≠ 0 → -z ≠ z)) ∧
    (∀ (L x : ℝ), L ≠ 0 →
      Real.cos (Real.pi * (x + L) / L) = -Real.cos (Real.pi * x / L) ∧
      Real.cos (Real.pi * (x + 2 * L) / L) = Real.cos (Real.pi * x / L)) ∧
    (∀ L : ℝ, 0 < L → 0 < (Real.pi / L) ^ 2) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro c
    constructor
    · intro hc
      apply Complex.ext
      · have hre := congrArg Complex.re hc
        simp only [Complex.neg_re, Complex.zero_re] at hre ⊢
        linarith
      · have him := congrArg Complex.im hc
        simp only [Complex.neg_im, Complex.zero_im] at him ⊢
        linarith
    · intro hc; simp [hc]
  · intro z
    refine ⟨neg_neg z, ?_⟩
    intro hz h_eq
    apply hz
    apply Complex.ext
    · have hre := congrArg Complex.re h_eq
      simp only [Complex.neg_re, Complex.zero_re] at hre ⊢
      linarith
    · have him := congrArg Complex.im h_eq
      simp only [Complex.neg_im, Complex.zero_im] at him ⊢
      linarith
  · intro L x hL
    have h1 : Real.pi * (x + L) / L = Real.pi * x / L + Real.pi := by
      field_simp [hL]
    have h2 : Real.pi * (x + 2 * L) / L = Real.pi * x / L + 2 * Real.pi := by
      field_simp [hL]
    rw [h1, h2, Real.cos_add_pi, Real.cos_add_two_pi]
    exact ⟨rfl, rfl⟩
  · intro L hL
    have hpi : 0 < Real.pi := Real.pi_pos
    positivity

end YangMillsBlueprint.Certificates
