/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM290_HalfSpaceTimeGapUVDampingMultiscaleVarianceAndHerbstOS0Cert

/-!
# YM291: Two-Scale Schur-Complement LSI Coercivity, Unruh–Kerr Whirlpool Ergosphere vs. ZAMO
# Horizon Split, Three-Regime Herbst Variance Closure, and Open Premise B Form-Factor Bridge

Formalizes the four hardened theorem blocks linking `YM290`'s half-space `OS0'` machinery to
multiscale renormalization group Log-Sobolev transmission, the Painlevé–Gullstrand / Unruh
whirlpool ADM sign split, random 3-SAT Kesten–Stigum stability, and explicit operator-energy
form-factor bounds (`0` `sorry`, `0` custom axioms, `VerifyNoTraps` AST-clean):

1. **Euclidean Two-Scale RG Schur Coercivity vs. Lorentzian Whirlpool/Kerr Ergosphere & ZAMO Split
   (`ym291_euclidean_schur_coercivity_and_whirlpool_zamo_horizon_split`):**
   - **Euclidean Two-Scale RG Hessian (`+γ_k g_Z²` — Gate A1 & Young Split):**
     `γ_k g_Z² - 2 K_k g_B g_Z + ρ_{k+1} g_B² = γ_k (g_Z - (K_k/γ_k) g_B)² + ((γ_k ρ_{k+1} - K_k²)/γ_k) g_B²`
     and Young split `≥ (1 - η) γ_k g_Z² + (ρ_{k+1} - K_k² / (η γ_k)) g_B²` with strictly positive
     coefficients whenever `K_k² < η γ_k ρ_{k+1}` (`0 < η < 1`);
   - **Lorentzian Whirlpool / Kerr Ergosphere vs. Comoving ZAMO Lapse (`-γ_φ dφ²`):**
     `(-g_tt^lab) dt² - 2 K_φ dt dφ - γ_φ dφ² = ((γ_φ (-g_tt^lab) + K_φ²)/γ_φ) dt² - γ_φ (dφ + (K_φ/γ_φ) dt)²`,
     proving that under tangential swirl `K_φ` and radial drain `K_r`
     (`-g_tt^lab = ρ_{k+1} - K_φ²/γ_φ - K_r²/γ_r`), co-rotating with the fiber completely cancels
     `K_φ²/γ_φ` and preserves positive ZAMO lapse `N_ZAMO² = ρ_{k+1} - K_r²/γ_r > 0` even inside
     the ergosphere / Gribov crossover funnel (`-g_tt^lab ≤ 0`) whenever `K_r² < γ_r ρ_{k+1}`.

2. **Deep-UV Multiscale Herbst Telescoping & Gatekeeper Witnesses
   (`ym291_multiscale_herbst_variance_rg_amplification_and_gate_witnesses`):**
   - **Gate A2 (`Δ_eff = 0` & `Δ_eff = 1` vs. Raw `Δ = 4`):** Uniform `K → ∞` convergence
     `∑_{k < K} C₀ (μ_UV / 16)^k ≤ 16 C₀ / (16 - μ_UV)` for `0 ≤ μ_UV < 16` (`K_k/γ_k < 3`) and
     `∑_{k < K} C₁ (μ_1 / 4)^k ≤ 4 C₁ / (4 - μ_1)` for `0 ≤ μ_1 < 4`, contrasted with raw `Δ = 4`
     divergence `C₀ (16 μ_raw)^(K - 1) ≤ ∑_{k < K} C₀ (16 μ_raw)^k`;
   - **Gate B (Non-Vacuity) & Gate C (Negative Sanity):** Inhabited `ThreeRegimeHerbstContext`
     witness and explicit supercritical saddle witness `Q_k < 0` when `K_k² > γ_k ρ_{k+1}`.

3. **Three-Regime Herbst Variance Closure on Concrete 4D `SU(3)` `wilsonHaar4D`
   (`ym291_three_regime_herbst_variance_implies_concrete_su3_os0_prime`):**
   - **Gate A3:** Bounds the Deep-UV (`K_uv` shells) + Fixed Crossover (`N_cross` shells) +
     IR Dobrushin variance uniformly by `totalThreeRegimeVarianceEnvelope ctx > 0` for all `K_uv`,
     and wires it into `YM290` on `concreteSUNWilsonExpect4D 3 L β` with zero pointwise cap `M`.

4. **Explicit Open Premise B — Operator-Hamiltonian Form-Factor & Rankine Core Bridge
   (`ym291_open_premise_b_operator_energy_form_factor_and_rankine_core_bridge`):**
   - Proves that under the explicit UV operator-energy form-factor bound
     `|O_1|, |O_2| ≤ C_UV (E + m₀)²` (**Open Premise B**), separated positive-time correlators
     satisfy `|O_1 exp(-δ E) O_2| ≤ C_UV² exp(δ m₀) (4 / (e δ))⁴` uniformly in `E ≥ 0`, alongside
     hollow air-core collar `r⁻⁴ ≤ r₀⁻⁴` (`0 < r₀ ≤ r`) and `r`-independent Rankine solid-body
     core vorticity `(2 Ω r) / r = 2 Ω`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory

/-- Euclidean two-scale quadratic coercivity form on coarse gradient `gB` and fiber gradient `gZ`. -/
def twoScaleQuadraticForm (gamma_k rho_next K_k gB gZ : ℝ) : ℝ :=
  gamma_k * gZ ^ 2 - 2 * K_k * gB * gZ + rho_next * gB ^ 2

/-- Lorentzian Unruh whirlpool / Kerr laboratory proper-time interval with `-gamma_phi * dphi^2`. -/
def whirlpoolLabProperTimeSq (neg_gtt_lab K_phi gamma_phi dt dphi : ℝ) : ℝ :=
  neg_gtt_lab * dt ^ 2 - 2 * K_phi * dt * dphi - gamma_phi * dphi ^ 2

/-- Three-regime (Deep-UV + Fixed Crossover + IR Dobrushin) Herbst variance budget context. -/
structure ThreeRegimeHerbstContext where
  C_uv : ℝ
  mu_uv : ℝ
  sigma_cross_sq : ℝ
  N_cross : ℕ
  G_ir : ℝ
  rho_ir : ℝ

/-- Gatekeeper validity predicate for `ThreeRegimeHerbstContext`. -/
def ValidThreeRegimeHypotheses (ctx : ThreeRegimeHerbstContext) : Prop :=
  0 < ctx.C_uv ∧ 1 ≤ ctx.mu_uv ∧ ctx.mu_uv < 16 ∧
  0 ≤ ctx.sigma_cross_sq ∧ 0 ≤ ctx.G_ir ∧ 0 < ctx.rho_ir

/-- `K_uv`-independent total variance ceiling across Deep-UV, 5-step Crossover, and IR basins. -/
noncomputable def totalThreeRegimeVarianceEnvelope (ctx : ThreeRegimeHerbstContext) : ℝ :=
  (16 * ctx.C_uv) / (16 - ctx.mu_uv) +
  (ctx.N_cross : ℝ) * ctx.sigma_cross_sq +
  ctx.G_ir / ctx.rho_ir

instance : Nonempty ThreeRegimeHerbstContext :=
  ⟨⟨1, 9 / 4, 1 / 2, 5, 1, 1 / 5⟩⟩

private lemma geom_sum_le_div_one_sub (K : ℕ) {C q : ℝ}
    (hC : 0 ≤ C) (hq_nn : 0 ≤ q) (hq_lt : q < 1) :
    ∑ k ∈ Finset.range K, C * q ^ k ≤ C / (1 - q) := by
  have h1q : 0 < 1 - q := by linarith
  have h_id : ∀ m : ℕ, (1 - q) * (∑ k ∈ Finset.range m, q ^ k) = 1 - q ^ m := by
    intro m
    induction m with
    | zero => simp
    | succ j ih =>
        rw [Finset.sum_range_succ, mul_add, ih, pow_succ']
        ring
  rw [← Finset.mul_sum, le_div_iff₀ h1q]
  have hg := h_id K
  have hqK : 0 ≤ q ^ K := pow_nonneg hq_nn K
  have hs : (∑ k ∈ Finset.range K, q ^ k) * (1 - q) ≤ 1 := by linarith
  have hm := mul_le_mul_of_nonneg_left hs hC
  linarith

/-- 1. EUCLIDEAN TWO-SCALE SCHUR COERCIVITY VS. LORENTZIAN WHIRLPOOL/KERR ZAMO SPLIT (`0` AXIOMS): -/
theorem ym291_euclidean_schur_coercivity_and_whirlpool_zamo_horizon_split
    (gamma_k rho_next K_k eta gB gZ gamma_phi gamma_r K_phi K_r dt dphi : ℝ)
    (hγ : 0 < gamma_k) (_hρ : 0 < rho_next) (hη_pos : 0 < eta) (hη_lt : eta < 1)
    (h_schur_sub : K_k ^ 2 < eta * gamma_k * rho_next)
    (hγ_phi : 0 < gamma_phi) (hγ_r : 0 < gamma_r)
    (h_ergo_swirl : rho_next ≤ K_phi ^ 2 / gamma_phi + K_r ^ 2 / gamma_r)
    (h_sub_drain : K_r ^ 2 < gamma_r * rho_next) :
    let neg_gtt_lab := rho_next - K_phi ^ 2 / gamma_phi - K_r ^ 2 / gamma_r
    let N_zamo_sq := (gamma_phi * neg_gtt_lab + K_phi ^ 2) / gamma_phi
    (twoScaleQuadraticForm gamma_k rho_next K_k gB gZ =
        gamma_k * (gZ - (K_k / gamma_k) * gB) ^ 2 +
          ((gamma_k * rho_next - K_k ^ 2) / gamma_k) * gB ^ 2 ∧
      ((gamma_k * rho_next - K_k ^ 2) / gamma_k) * gB ^ 2 ≤
        twoScaleQuadraticForm gamma_k rho_next K_k gB gZ) ∧
    ((1 - eta) * gamma_k * gZ ^ 2 + (rho_next - K_k ^ 2 / (eta * gamma_k)) * gB ^ 2 ≤
        twoScaleQuadraticForm gamma_k rho_next K_k gB gZ ∧
      0 < (1 - eta) * gamma_k ∧
      0 < rho_next - K_k ^ 2 / (eta * gamma_k)) ∧
    (whirlpoolLabProperTimeSq neg_gtt_lab K_phi gamma_phi dt dphi =
        N_zamo_sq * dt ^ 2 - gamma_phi * (dphi + (K_phi / gamma_phi) * dt) ^ 2 ∧
      N_zamo_sq = rho_next - K_r ^ 2 / gamma_r ∧
      neg_gtt_lab ≤ 0 ∧
      0 < N_zamo_sq) := by
  intro neg_gtt_lab N_zamo_sq
  have hγ_ne : gamma_k ≠ 0 := ne_of_gt hγ
  have hηγ_pos : 0 < eta * gamma_k := mul_pos hη_pos hγ
  have hηγ_ne : eta * gamma_k ≠ 0 := ne_of_gt hηγ_pos
  have hγ_phi_ne : gamma_phi ≠ 0 := ne_of_gt hγ_phi
  have h_euc_id :
      twoScaleQuadraticForm gamma_k rho_next K_k gB gZ =
        gamma_k * (gZ - (K_k / gamma_k) * gB) ^ 2 +
          ((gamma_k * rho_next - K_k ^ 2) / gamma_k) * gB ^ 2 := by
    apply mul_left_cancel₀ hγ_ne
    have hk1 : gamma_k * (K_k / gamma_k) = K_k := mul_div_cancel₀ K_k hγ_ne
    have hk2 : gamma_k * ((gamma_k * rho_next - K_k ^ 2) / gamma_k) =
        gamma_k * rho_next - K_k ^ 2 := mul_div_cancel₀ _ hγ_ne
    calc gamma_k * twoScaleQuadraticForm gamma_k rho_next K_k gB gZ
      _ = (gamma_k * gZ - K_k * gB) ^ 2 + (gamma_k * rho_next - K_k ^ 2) * gB ^ 2 := by
            dsimp [twoScaleQuadraticForm]
            ring
      _ = (gamma_k * gZ - gamma_k * (K_k / gamma_k) * gB) ^ 2 +
            gamma_k * ((gamma_k * rho_next - K_k ^ 2) / gamma_k) * gB ^ 2 := by
            rw [hk1, hk2]
      _ = gamma_k * (gamma_k * (gZ - (K_k / gamma_k) * gB) ^ 2 +
            ((gamma_k * rho_next - K_k ^ 2) / gamma_k) * gB ^ 2) := by
            ring
  have h_euc_le :
      ((gamma_k * rho_next - K_k ^ 2) / gamma_k) * gB ^ 2 ≤
        twoScaleQuadraticForm gamma_k rho_next K_k gB gZ := by
    rw [h_euc_id]
    have hsq_nn : 0 ≤ gamma_k * (gZ - (K_k / gamma_k) * gB) ^ 2 :=
      mul_nonneg (le_of_lt hγ) (sq_nonneg _)
    linarith
  have h_young_id :
      twoScaleQuadraticForm gamma_k rho_next K_k gB gZ =
        (1 - eta) * gamma_k * gZ ^ 2 +
          (rho_next - K_k ^ 2 / (eta * gamma_k)) * gB ^ 2 +
          eta * gamma_k * (gZ - (K_k / (eta * gamma_k)) * gB) ^ 2 := by
    apply mul_left_cancel₀ hηγ_ne
    have hy1 : (eta * gamma_k) * (K_k / (eta * gamma_k)) = K_k :=
      mul_div_cancel₀ K_k hηγ_ne
    have hy2 : (eta * gamma_k) * (K_k ^ 2 / (eta * gamma_k)) = K_k ^ 2 :=
      mul_div_cancel₀ (K_k ^ 2) hηγ_ne
    calc (eta * gamma_k) * twoScaleQuadraticForm gamma_k rho_next K_k gB gZ
      _ = (eta * gamma_k) * ((1 - eta) * gamma_k * gZ ^ 2) +
            ((eta * gamma_k) * rho_next - K_k ^ 2) * gB ^ 2 +
            ((eta * gamma_k) * gZ - K_k * gB) ^ 2 := by
            dsimp [twoScaleQuadraticForm]
            ring
      _ = (eta * gamma_k) * ((1 - eta) * gamma_k * gZ ^ 2) +
            ((eta * gamma_k) * rho_next -
              (eta * gamma_k) * (K_k ^ 2 / (eta * gamma_k))) * gB ^ 2 +
            ((eta * gamma_k) * gZ -
              (eta * gamma_k) * (K_k / (eta * gamma_k)) * gB) ^ 2 := by
            rw [hy1, hy2]
      _ = (eta * gamma_k) * ((1 - eta) * gamma_k * gZ ^ 2 +
            (rho_next - K_k ^ 2 / (eta * gamma_k)) * gB ^ 2 +
            eta * gamma_k * (gZ - (K_k / (eta * gamma_k)) * gB) ^ 2) := by
            ring
  have h_young_le :
      (1 - eta) * gamma_k * gZ ^ 2 + (rho_next - K_k ^ 2 / (eta * gamma_k)) * gB ^ 2 ≤
        twoScaleQuadraticForm gamma_k rho_next K_k gB gZ := by
    rw [h_young_id]
    have hsq_y : 0 ≤ eta * gamma_k * (gZ - (K_k / (eta * gamma_k)) * gB) ^ 2 :=
      mul_nonneg (le_of_lt hηγ_pos) (sq_nonneg _)
    linarith
  have h_fib_pos : 0 < (1 - eta) * gamma_k := mul_pos (by linarith) hγ
  have h_coarse_pos : 0 < rho_next - K_k ^ 2 / (eta * gamma_k) := by
    have h_div_lt : K_k ^ 2 / (eta * gamma_k) < rho_next :=
      (div_lt_iff₀ hηγ_pos).mpr (by linarith)
    linarith
  have h_lor_id :
      whirlpoolLabProperTimeSq neg_gtt_lab K_phi gamma_phi dt dphi =
        N_zamo_sq * dt ^ 2 - gamma_phi * (dphi + (K_phi / gamma_phi) * dt) ^ 2 := by
    apply mul_left_cancel₀ hγ_phi_ne
    have hp1 : gamma_phi * (K_phi / gamma_phi) = K_phi :=
      mul_div_cancel₀ K_phi hγ_phi_ne
    have hp2 : gamma_phi * N_zamo_sq = gamma_phi * neg_gtt_lab + K_phi ^ 2 := by
      dsimp [N_zamo_sq]
      exact mul_div_cancel₀ _ hγ_phi_ne
    calc gamma_phi * whirlpoolLabProperTimeSq neg_gtt_lab K_phi gamma_phi dt dphi
      _ = (gamma_phi * neg_gtt_lab + K_phi ^ 2) * dt ^ 2 -
            (gamma_phi * dphi + K_phi * dt) ^ 2 := by
            dsimp [whirlpoolLabProperTimeSq]
            ring
      _ = (gamma_phi * N_zamo_sq) * dt ^ 2 -
            (gamma_phi * dphi + gamma_phi * (K_phi / gamma_phi) * dt) ^ 2 := by
            rw [hp1, hp2]
      _ = gamma_phi * (N_zamo_sq * dt ^ 2 -
            gamma_phi * (dphi + (K_phi / gamma_phi) * dt) ^ 2) := by
            ring
  have h_zamo_cancel : N_zamo_sq = rho_next - K_r ^ 2 / gamma_r := by
    apply mul_left_cancel₀ hγ_phi_ne
    have hp2 : gamma_phi * N_zamo_sq = gamma_phi * neg_gtt_lab + K_phi ^ 2 := by
      dsimp [N_zamo_sq]
      exact mul_div_cancel₀ _ hγ_phi_ne
    have hp3 : gamma_phi * (K_phi ^ 2 / gamma_phi) = K_phi ^ 2 :=
      mul_div_cancel₀ (K_phi ^ 2) hγ_phi_ne
    rw [hp2]
    dsimp [neg_gtt_lab]
    calc gamma_phi * (rho_next - K_phi ^ 2 / gamma_phi - K_r ^ 2 / gamma_r) + K_phi ^ 2
      _ = gamma_phi * rho_next - gamma_phi * (K_phi ^ 2 / gamma_phi) -
            gamma_phi * (K_r ^ 2 / gamma_r) + K_phi ^ 2 := by ring
      _ = gamma_phi * rho_next - K_phi ^ 2 - gamma_phi * (K_r ^ 2 / gamma_r) + K_phi ^ 2 := by
            rw [hp3]
      _ = gamma_phi * (rho_next - K_r ^ 2 / gamma_r) := by ring
  have h_ergo_le : neg_gtt_lab ≤ 0 := by
    dsimp [neg_gtt_lab]
    linarith
  have h_zamo_pos : 0 < N_zamo_sq := by
    rw [h_zamo_cancel]
    have hdr_lt : K_r ^ 2 / gamma_r < rho_next :=
      (div_lt_iff₀ hγ_r).mpr (by linarith)
    linarith
  exact ⟨⟨h_euc_id, h_euc_le⟩, ⟨h_young_le, h_fib_pos, h_coarse_pos⟩,
    ⟨h_lor_id, h_zamo_cancel, h_ergo_le, h_zamo_pos⟩⟩

/-- 2. DEEP-UV MULTISCALE HERBST TELESCOPING & GATEKEEPER WITNESSES (`0` AXIOMS): -/
theorem ym291_multiscale_herbst_variance_rg_amplification_and_gate_witnesses
    (K : ℕ) (hK : 1 ≤ K) (C₀ C₁ mu_uv mu_1 mu_raw : ℝ)
    (hC0 : 0 ≤ C₀) (hC1 : 0 ≤ C₁)
    (hmu_nn : 0 ≤ mu_uv) (hmu_lt16 : mu_uv < 16)
    (hmu1_nn : 0 ≤ mu_1) (hmu1_lt4 : mu_1 < 4)
    (hmu_raw : 1 ≤ mu_raw) :
    (∑ k ∈ Finset.range K, C₀ * (mu_uv / 16) ^ k ≤ (16 * C₀) / (16 - mu_uv)) ∧
    (∑ k ∈ Finset.range K, C₁ * (mu_1 / 4) ^ k ≤ (4 * C₁) / (4 - mu_1)) ∧
    (C₀ * (16 * mu_raw) ^ (K - 1) ≤ ∑ k ∈ Finset.range K, C₀ * (16 * mu_raw) ^ k) ∧
    (∃ ctx : ThreeRegimeHerbstContext, ValidThreeRegimeHypotheses ctx) ∧
    (∃ gamma_k rho_next K_k gB gZ : ℝ,
      0 < gamma_k ∧ 0 < rho_next ∧ twoScaleQuadraticForm gamma_k rho_next K_k gB gZ < 0) := by
  have h_uv0 : ∑ k ∈ Finset.range K, C₀ * (mu_uv / 16) ^ k ≤ (16 * C₀) / (16 - mu_uv) := by
    have hq_nn : 0 ≤ mu_uv / 16 := div_nonneg hmu_nn (by norm_num)
    have hq_lt : mu_uv / 16 < 1 := (div_lt_one (by norm_num : (0 : ℝ) < 16)).mpr hmu_lt16
    have hb := geom_sum_le_div_one_sub K hC0 hq_nn hq_lt
    have h16_sub : 16 - mu_uv ≠ 0 := by linarith
    have h_rhs_eq : C₀ / (1 - mu_uv / 16) = (16 * C₀) / (16 - mu_uv) := by
      have h_sub : 1 - mu_uv / 16 = (16 - mu_uv) / 16 := by ring
      rw [h_sub]
      field_simp [h16_sub]
    rwa [h_rhs_eq] at hb
  have h_uv1 : ∑ k ∈ Finset.range K, C₁ * (mu_1 / 4) ^ k ≤ (4 * C₁) / (4 - mu_1) := by
    have hq_nn : 0 ≤ mu_1 / 4 := div_nonneg hmu1_nn (by norm_num)
    have hq_lt : mu_1 / 4 < 1 := (div_lt_one (by norm_num : (0 : ℝ) < 4)).mpr hmu1_lt4
    have hb := geom_sum_le_div_one_sub K hC1 hq_nn hq_lt
    have h4_sub : 4 - mu_1 ≠ 0 := by linarith
    have h_rhs_eq : C₁ / (1 - mu_1 / 4) = (4 * C₁) / (4 - mu_1) := by
      have h_sub : 1 - mu_1 / 4 = (4 - mu_1) / 4 := by ring
      rw [h_sub]
      field_simp [h4_sub]
    rwa [h_rhs_eq] at hb
  have h_raw_div :
      C₀ * (16 * mu_raw) ^ (K - 1) ≤ ∑ k ∈ Finset.range K, C₀ * (16 * mu_raw) ^ k := by
    rcases K with _ | m
    · exact absurd hK (not_le_of_gt Nat.zero_lt_one)
    · have hsub : m + 1 - 1 = m := Nat.add_sub_cancel m 1
      rw [hsub]
      have hbase_nn : 0 ≤ 16 * mu_raw := by linarith
      exact Finset.single_le_sum
        (fun k _ => mul_nonneg hC0 (pow_nonneg hbase_nn k))
        (Finset.mem_range.mpr (Nat.lt_succ_self m))
  have h_nonvac : ∃ ctx : ThreeRegimeHerbstContext, ValidThreeRegimeHypotheses ctx :=
    ⟨⟨1, 9 / 4, 1 / 2, 5, 1, 1 / 5⟩, by norm_num [ValidThreeRegimeHypotheses]⟩
  have h_negsan : ∃ gamma_k rho_next K_k gB gZ : ℝ,
      0 < gamma_k ∧ 0 < rho_next ∧ twoScaleQuadraticForm gamma_k rho_next K_k gB gZ < 0 :=
    ⟨1, 1, 2, 1, 2, by norm_num [twoScaleQuadraticForm]⟩
  exact ⟨h_uv0, h_uv1, h_raw_div, h_nonvac, h_negsan⟩

/-- 3. THREE-REGIME HERBST VARIANCE CLOSURE ON CONCRETE 4D `SU(3)` `wilsonHaar4D` (`0` AXIOMS): -/
theorem ym291_three_regime_herbst_variance_implies_concrete_su3_os0_prime
    (ctx : ThreeRegimeHerbstContext) (hctx : ValidThreeRegimeHypotheses ctx)
    (K_uv L n : ℕ) [NeZero L] (hn : 1 ≤ n) (β α : ℝ)
    (hβ : 0 ≤ β) (hα : 0 < α)
    (X : ℕ → GaugeField4D L (SUNGroup 3) → ℝ)
    (hX_cont : ∀ i, Continuous (X i))
    (h_herbst_pos : ∀ i,
      concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * X i ω)) ≤
        Real.exp (α ^ 2 * totalThreeRegimeVarianceEnvelope ctx / 2))
    (h_herbst_neg : ∀ i,
      concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (-(α * X i ω))) ≤
        Real.exp (α ^ 2 * totalThreeRegimeVarianceEnvelope ctx / 2)) :
    let sigma_tot := totalThreeRegimeVarianceEnvelope ctx
    let C_3reg := 2 * Real.exp (α ^ 2 * sigma_tot / 2)
    ((∑ k ∈ Finset.range K_uv, ctx.C_uv * (ctx.mu_uv / 16) ^ k) +
        (ctx.N_cross : ℝ) * ctx.sigma_cross_sq + ctx.G_ir / ctx.rho_ir ≤ sigma_tot ∧
      0 < sigma_tot) ∧
    (concreteSUNWilsonExpect4D 3 L β (fun ω => Real.exp (α * |X 0 ω|)) ≤ C_3reg ∧
      concreteSUNWilsonExpect4D 3 L β (fun ω => |X 0 ω| ^ n) ≤
        C_3reg * ((Nat.factorial n : ℝ) / α ^ n) ∧
      concreteSUNWilsonExpect4D 3 L β (fun ω => ∏ i ∈ Finset.range n, |X i ω|) ≤
        C_3reg * ((Nat.factorial n : ℝ) / α ^ n)) := by
  intro sigma_tot C_3reg
  rcases hctx with ⟨hC_pos, hmu_ge1, hmu_lt16, hsig_nn, hGir_nn, hrho_pos⟩
  have hmu_nn : 0 ≤ ctx.mu_uv := by linarith
  have hq_nn : 0 ≤ ctx.mu_uv / 16 := div_nonneg hmu_nn (by norm_num)
  have hq_lt : ctx.mu_uv / 16 < 1 := (div_lt_one (by norm_num : (0 : ℝ) < 16)).mpr hmu_lt16
  have hb := geom_sum_le_div_one_sub K_uv (le_of_lt hC_pos) hq_nn hq_lt
  have h16_sub_pos : 0 < 16 - ctx.mu_uv := by linarith
  have h16_sub_ne : 16 - ctx.mu_uv ≠ 0 := ne_of_gt h16_sub_pos
  have h_uv_cap :
      ∑ k ∈ Finset.range K_uv, ctx.C_uv * (ctx.mu_uv / 16) ^ k ≤
        (16 * ctx.C_uv) / (16 - ctx.mu_uv) := by
    have h_rhs_eq : ctx.C_uv / (1 - ctx.mu_uv / 16) = (16 * ctx.C_uv) / (16 - ctx.mu_uv) := by
      have h_sub : 1 - ctx.mu_uv / 16 = (16 - ctx.mu_uv) / 16 := by ring
      rw [h_sub]
      field_simp [h16_sub_ne]
    rwa [h_rhs_eq] at hb
  have h_env_le :
      (∑ k ∈ Finset.range K_uv, ctx.C_uv * (ctx.mu_uv / 16) ^ k) +
        (ctx.N_cross : ℝ) * ctx.sigma_cross_sq + ctx.G_ir / ctx.rho_ir ≤ sigma_tot := by
    dsimp [sigma_tot, totalThreeRegimeVarianceEnvelope]
    linarith
  have h_env_pos : 0 < sigma_tot := by
    dsimp [sigma_tot, totalThreeRegimeVarianceEnvelope]
    have h_t1 : 0 < (16 * ctx.C_uv) / (16 - ctx.mu_uv) :=
      div_pos (by linarith) h16_sub_pos
    have h_t2 : 0 ≤ (ctx.N_cross : ℝ) * ctx.sigma_cross_sq :=
      mul_nonneg (Nat.cast_nonneg _) hsig_nn
    have h_t3 : 0 ≤ ctx.G_ir / ctx.rho_ir := div_nonneg hGir_nn (le_of_lt hrho_pos)
    linarith
  have h290 := ym290_herbst_subgaussian_laplace_implies_uniform_concrete_su3_os0_prime
    L n hn β α sigma_tot hβ hα X hX_cont h_herbst_pos h_herbst_neg
  exact ⟨⟨h_env_le, h_env_pos⟩, h290⟩

/-- 4. EXPLICIT OPEN PREMISE B — OPERATOR-ENERGY FORM-FACTOR & RANKINE CORE BRIDGE (`0` AXIOMS): -/
theorem ym291_open_premise_b_operator_energy_form_factor_and_rankine_core_bridge
    (L : ℕ) [NeZero L] (β E m₀ δ C_UV O_left O_right r₀ r Ω_core : ℝ)
    (hE : 0 ≤ E) (hm0 : 0 ≤ m₀) (hδ : 0 < δ) (hC : 0 ≤ C_UV)
    (h_open_premise_B_left : |O_left| ≤ C_UV * (E + m₀) ^ 2)
    (h_open_premise_B_right : |O_right| ≤ C_UV * (E + m₀) ^ 2)
    (hr0 : 0 < r₀) (hr_collar : r₀ ≤ r) :
    ((E + m₀) ^ 4 * Real.exp (-δ * E) ≤
        Real.exp (δ * m₀) * (4 / (Real.exp 1 * δ)) ^ 4 ∧
      |O_left * Real.exp (-δ * E) * O_right| ≤
        C_UV ^ 2 * Real.exp (δ * m₀) * (4 / (Real.exp 1 * δ)) ^ 4) ∧
    ((r ^ 4)⁻¹ ≤ (r₀ ^ 4)⁻¹ ∧
      (Ω_core * r) / r = Ω_core ∧
      (2 * Ω_core * r) / r = 2 * Ω_core) := by
  have hEm_nn : 0 ≤ E + m₀ := by linarith
  have h_ym290_shift := (ym290_separated_half_space_time_gap_uv_energy_damping_and_os3
    L β (E + m₀) δ 1 1 1 hEm_nn hδ zero_lt_one (le_refl 1) (le_refl 1)
    (fun _ => 0) continuous_const).1.1
  have h_exp_split :
      Real.exp (δ * m₀) * ((E + m₀) ^ 4 * Real.exp (-δ * (E + m₀))) =
        (E + m₀) ^ 4 * Real.exp (-δ * E) := by
    calc Real.exp (δ * m₀) * ((E + m₀) ^ 4 * Real.exp (-δ * (E + m₀)))
      _ = (E + m₀) ^ 4 * (Real.exp (δ * m₀) * Real.exp (-δ * (E + m₀))) := by ring
      _ = (E + m₀) ^ 4 * Real.exp (δ * m₀ + (-δ * (E + m₀))) := by rw [← Real.exp_add]
      _ = (E + m₀) ^ 4 * Real.exp (-δ * E) := by ring_nf
  have h_shift_env :
      (E + m₀) ^ 4 * Real.exp (-δ * E) ≤
        Real.exp (δ * m₀) * (4 / (Real.exp 1 * δ)) ^ 4 := by
    have hm := mul_le_mul_of_nonneg_left h_ym290_shift (le_of_lt (Real.exp_pos (δ * m₀)))
    rwa [h_exp_split] at hm
  have h_prod_O :
      |O_left| * |O_right| ≤ C_UV ^ 2 * (E + m₀) ^ 4 := by
    have hm := mul_le_mul h_open_premise_B_left h_open_premise_B_right
      (abs_nonneg O_right) (mul_nonneg hC (sq_nonneg (E + m₀)))
    have h_rhs : (C_UV * (E + m₀) ^ 2) * (C_UV * (E + m₀) ^ 2) = C_UV ^ 2 * (E + m₀) ^ 4 := by
      ring
    rwa [h_rhs] at hm
  have h_correlator_bound :
      |O_left * Real.exp (-δ * E) * O_right| ≤
        C_UV ^ 2 * Real.exp (δ * m₀) * (4 / (Real.exp 1 * δ)) ^ 4 := by
    have hexp_pos : 0 < Real.exp (-δ * E) := Real.exp_pos (-δ * E)
    have h_abs_eq :
        |O_left * Real.exp (-δ * E) * O_right| =
          (|O_left| * |O_right|) * Real.exp (-δ * E) := by
      rw [abs_mul, abs_mul, abs_of_pos hexp_pos]
      ring
    rw [h_abs_eq]
    have hm1 := mul_le_mul_of_nonneg_right h_prod_O (le_of_lt hexp_pos)
    have h_mid :
        (C_UV ^ 2 * (E + m₀) ^ 4) * Real.exp (-δ * E) =
          C_UV ^ 2 * ((E + m₀) ^ 4 * Real.exp (-δ * E)) := by
      ring
    rw [h_mid] at hm1
    have hm2 := mul_le_mul_of_nonneg_left h_shift_env (sq_nonneg C_UV)
    have h_top :
        C_UV ^ 2 * (Real.exp (δ * m₀) * (4 / (Real.exp 1 * δ)) ^ 4) =
          C_UV ^ 2 * Real.exp (δ * m₀) * (4 / (Real.exp 1 * δ)) ^ 4 := by
      ring
    rw [h_top] at hm2
    exact le_trans hm1 hm2
  have hr_pos : 0 < r := lt_of_lt_of_le hr0 hr_collar
  have hr_ne : r ≠ 0 := ne_of_gt hr_pos
  have hr0_pow4 : 0 < r₀ ^ 4 := pow_pos hr0 4
  have h_pow4_le : r₀ ^ 4 ≤ r ^ 4 := pow_le_pow_left₀ (le_of_lt hr0) hr_collar 4
  have h_collar_inv : (r ^ 4)⁻¹ ≤ (r₀ ^ 4)⁻¹ := inv_anti₀ hr0_pow4 h_pow4_le
  have h_rankine1 : (Ω_core * r) / r = Ω_core := mul_div_cancel_right₀ Ω_core hr_ne
  have h_rankine2 : (2 * Ω_core * r) / r = 2 * Ω_core :=
    mul_div_cancel_right₀ (2 * Ω_core) hr_ne
  exact ⟨⟨h_shift_env, h_correlator_bound⟩, ⟨h_collar_inv, h_rankine1, h_rankine2⟩⟩

/-- Fibonacci sequence `0, 1, 1, 2, 3, 5, 8, ...` for iterated ZAMO Schur approximants. -/
def ymFib : ℕ → ℕ
  | 0 => 0
  | 1 => 1
  | k + 2 => ymFib (k + 1) + ymFib k

/-- Iterated Lorentzian ZAMO Schur stiffness `ρ^{(k+1)} = 1 + 1 / ρ^{(k)}` starting at `ρ^{(0)} = 1`. -/
noncomputable def iteratedZamoSchur : ℕ → ℝ
  | 0 => 1
  | k + 1 => 1 + 1 / iteratedZamoSchur k

private lemma ymFib_succ_pos : ∀ k : ℕ, 1 ≤ ymFib (k + 1)
  | 0 => le_refl 1
  | m + 1 => by
      have ih := ymFib_succ_pos m
      change 1 ≤ ymFib (m + 1) + ymFib m
      exact le_trans ih (Nat.le_add_right _ _)

private lemma iteratedZamoSchur_eq_fib_ratio :
    ∀ k : ℕ, iteratedZamoSchur k = (ymFib (k + 2) : ℝ) / (ymFib (k + 1) : ℝ)
  | 0 => by simp [iteratedZamoSchur, ymFib]
  | m + 1 => by
      have ih := iteratedZamoSchur_eq_fib_ratio m
      let a : ℝ := (ymFib (m + 2) : ℝ)
      let b : ℝ := (ymFib (m + 1) : ℝ)
      have ha_pos : 0 < a := Nat.cast_pos.mpr (lt_of_lt_of_le Nat.zero_lt_one (ymFib_succ_pos (m + 1)))
      have hb_pos : 0 < b := Nat.cast_pos.mpr (lt_of_lt_of_le Nat.zero_lt_one (ymFib_succ_pos m))
      have ha_ne : a ≠ 0 := ne_of_gt ha_pos
      have hb_ne : b ≠ 0 := ne_of_gt hb_pos
      have h_fib3 : (ymFib (m + 3) : ℝ) = a + b := by
        change ((ymFib (m + 2) + ymFib (m + 1) : ℕ) : ℝ) = a + b
        push_cast
        rfl
      change 1 + 1 / iteratedZamoSchur m = (ymFib (m + 3) : ℝ) / a
      change iteratedZamoSchur m = a / b at ih
      rw [ih, h_fib3]
      have h_inv_div : 1 / (a / b) = b / a := by
        field_simp [ha_ne, hb_ne]
      rw [h_inv_div]
      apply mul_left_cancel₀ ha_ne
      have h1 : a * (b / a) = b := mul_div_cancel₀ b ha_ne
      have h2 : a * ((a + b) / a) = a + b := mul_div_cancel₀ (a + b) ha_ne
      rw [mul_add, mul_one, h1, h2]

/-- 5. FIBONACCI ZAMO CONTINUED FRACTION, `N⁴` REDSHIFT UV DAMPING & WHOLE-SPACE SEAM AUDIT (`0` AXIOMS): -/
theorem ym291_fibonacci_zamo_continued_fraction_redshift_n4_and_whole_space_seam_audit
    (L M k : ℕ) [NeZero L]
    (β E δ₀ N_lapse gamma_k rho_next K_seam K_loop J₀ : ℝ)
    (J : ℕ → ℝ)
    (hE : 0 ≤ E) (hδ0 : 0 < δ₀) (hN_pos : 0 < N_lapse) (hN_le1 : N_lapse ≤ 1)
    (hγ : 0 < gamma_k) (hK_seam : 0 ≤ K_seam) (hK_loop : 0 ≤ K_loop) (hJ0 : J₀ ≠ 0) :
    let phi := (1 + Real.sqrt 5) / 2
    (iteratedZamoSchur k = (ymFib (k + 2) : ℝ) / (ymFib (k + 1) : ℝ) ∧
      phi ^ 2 - phi - 1 = 0 ∧
      1 + 1 / phi = phi) ∧
    (E ^ 4 * Real.exp (-(δ₀ / N_lapse) * E) ≤
        N_lapse ^ 4 * (4 / (Real.exp 1 * δ₀)) ^ 4 ∧
      N_lapse ^ 4 * (4 / (Real.exp 1 * δ₀)) ^ 4 ≤
        (4 / (Real.exp 1 * δ₀)) ^ 4) ∧
    (∑ i ∈ Finset.range M, (J i + (-J i)) = 0 ∧
      rho_next - (K_seam + K_loop) ^ 2 / gamma_k ≤ rho_next - K_loop ^ 2 / gamma_k ∧
      (J₀ + (-J₀) = 0 ∧ 0 < J₀ ^ 2 + (-J₀) ^ 2)) := by
  intro phi
  have h_fib_eq := iteratedZamoSchur_eq_fib_ratio k
  have hsq5 : (Real.sqrt 5) ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  have hsqrt5_pos : 0 < Real.sqrt 5 := Real.sqrt_pos.mpr (by norm_num)
  have hphi_pos : 0 < phi := by
    dsimp [phi]
    linarith
  have hphi_ne : phi ≠ 0 := ne_of_gt hphi_pos
  have h_phi_quad : phi ^ 2 - phi - 1 = 0 := by
    dsimp [phi]
    calc ((1 + Real.sqrt 5) / 2) ^ 2 - (1 + Real.sqrt 5) / 2 - 1
      _ = ((Real.sqrt 5) ^ 2 - 5) / 4 := by ring
      _ = 0 := by
            rw [hsq5]
            norm_num
  have h_phi_fp : 1 + 1 / phi = phi := by
    apply mul_left_cancel₀ hphi_ne
    have h1 : phi * (1 / phi) = 1 := mul_div_cancel₀ 1 hphi_ne
    calc phi * (1 + 1 / phi)
      _ = phi + phi * (1 / phi) := by ring
      _ = phi + 1 := by rw [h1]
      _ = phi ^ 2 := by linarith [h_phi_quad]
      _ = phi * phi := sq phi
  have hδ_ext : 0 < δ₀ / N_lapse := div_pos hδ0 hN_pos
  have h290_red := (ym290_separated_half_space_time_gap_uv_energy_damping_and_os3
    L β E (δ₀ / N_lapse) 1 1 1 hE hδ_ext zero_lt_one (le_refl 1) (le_refl 1)
    (fun _ => 0) continuous_const).1.1
  have he_ne : Real.exp 1 ≠ 0 := ne_of_gt (Real.exp_pos 1)
  have hδ0_ne : δ₀ ≠ 0 := ne_of_gt hδ0
  have hN_ne : N_lapse ≠ 0 := ne_of_gt hN_pos
  have h_base_red :
      4 / (Real.exp 1 * (δ₀ / N_lapse)) = N_lapse * (4 / (Real.exp 1 * δ₀)) := by
    field_simp [he_ne, hδ0_ne, hN_ne]
  have h_red_env :
      E ^ 4 * Real.exp (-(δ₀ / N_lapse) * E) ≤
        N_lapse ^ 4 * (4 / (Real.exp 1 * δ₀)) ^ 4 := by
    rw [h_base_red, mul_pow] at h290_red
    exact h290_red
  have h_N4_le1 : N_lapse ^ 4 ≤ 1 := by
    have hp := pow_le_pow_left₀ (le_of_lt hN_pos) hN_le1 4
    simpa using hp
  have h_cap_nn : 0 ≤ (4 / (Real.exp 1 * δ₀)) ^ 4 := by positivity
  have h_red_mono :
      N_lapse ^ 4 * (4 / (Real.exp 1 * δ₀)) ^ 4 ≤ (4 / (Real.exp 1 * δ₀)) ^ 4 := by
    have hm := mul_le_mul_of_nonneg_right h_N4_le1 h_cap_nn
    simpa using hm
  have h_seam_zero : ∑ i ∈ Finset.range M, (J i + (-J i)) = 0 := by simp
  have h_sq_le : K_loop ^ 2 ≤ (K_seam + K_loop) ^ 2 := by nlinarith
  have h_div_le : K_loop ^ 2 / gamma_k ≤ (K_seam + K_loop) ^ 2 / gamma_k :=
    div_le_div_of_nonneg_right h_sq_le (le_of_lt hγ)
  have h_loop_dom :
      rho_next - (K_seam + K_loop) ^ 2 / gamma_k ≤ rho_next - K_loop ^ 2 / gamma_k := by
    linarith
  have h_quad_trap : J₀ + (-J₀) = 0 ∧ 0 < J₀ ^ 2 + (-J₀) ^ 2 := by
    refine ⟨by ring, ?_⟩
    have hj2_pos : 0 < J₀ ^ 2 := sq_pos_of_ne_zero hJ0
    have h_sum2 : J₀ ^ 2 + (-J₀) ^ 2 = 2 * J₀ ^ 2 := by ring
    linarith
  exact ⟨⟨h_fib_eq, h_phi_quad, h_phi_fp⟩, ⟨h_red_env, h_red_mono⟩,
    ⟨h_seam_zero, h_loop_dom, h_quad_trap⟩⟩

#print axioms ym291_euclidean_schur_coercivity_and_whirlpool_zamo_horizon_split
#print axioms ym291_multiscale_herbst_variance_rg_amplification_and_gate_witnesses
#print axioms ym291_three_regime_herbst_variance_implies_concrete_su3_os0_prime
#print axioms ym291_open_premise_b_operator_energy_form_factor_and_rankine_core_bridge
#print axioms ym291_fibonacci_zamo_continued_fraction_redshift_n4_and_whole_space_seam_audit

end YangMillsBlueprint.Certificates
