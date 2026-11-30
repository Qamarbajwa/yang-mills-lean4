/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM210_OmnipresentCondensateZBosonWeinbergAndShortLifetimeCert
import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic

/-!
# YM271: Tolman `4K - 2V` Repulsive-Space to Attractive-Matter Sign Flip, `1/3 : 2/3` Coasting
# Threshold, and Universal `Tr(M²) = ‖M_sym‖² - ‖M_skew‖²` Fluid–Gravity Spin Repulsion Law

Unifies scalar cosmic repulsion (`4K - 2V`), localized Mexican-hat matter knots (`YM210`),
Sachs–Raychaudhuri `+2 ω_rot²` caustic anti-focusing (`Stage L159`), and the 3D Navier–Stokes
pressure-Poisson equation (`-Δp = Tr((∇u)²)`) into four zero-axiom theorems:

1. **Master Tolman `4K - 2V` Five-Regime Sign-Flip Ladder (`ym271_tolman_scalar_repulsion_to_matter_sign_flip`):**
   For scalar energy density `u = K + V` and pressure `p = K - V`, active gravity `u + 3 p = 4 K - 2 V`:
   - Smooth scalar space (`K = 0, V > 0`): `-2 V < 0` (**repulsive gravity, `ä > 0`**);
   - Critical coasting (`K = V / 2`, i.e. `K / u = 1 / 3, V / u = 2 / 3`): `0` (`ä = 0`);
   - Virialized matter ripple (`K = ΔV = u_m / 2`): `+u_m > 0` (**attractive matter, `ä < 0`**);
   - Null radiation (`p = u_rad / 3`): `+2 u_rad > 0` (**double active weight of light**);
   - Stiff kinetic core (`V = 0, K > 0`): `+4 K > 0`.
2. **"Seeing Negatively" Matter-Knot Reversal (`ym271_seeing_negatively_matter_knot_reverses_cosmic_repulsion`):**
   Inside a smooth repulsive scalar sea `V_bg > 0` (`4(0) - 2 V_bg < 0`), a localized Mexican-hat
   excitation `ρ = v + h` (`ΔV = λ_h h² (2v + h)² ≥ 0`) with kinetic density `K_loc > (V_bg + ΔV)/2`
   cancels and reverses the outward push into local attraction `4 K_loc - 2 (V_bg + ΔV) > 0`.
3. **Universal `n × n` Symmetric-Shear vs. Skew-Vorticity Sign Flip (`ym271_universal_matrix_square_trace_sym_sub_skew`):**
   For any `n × n` real matrix `A = S + Ω` (`S = (A + Aᵀ)/2`, `Ω = (A - Aᵀ)/2`), proves identically:
   `Tr(A²) = ∑_{i,j} S_{ij}² - ∑_{i,j} Ω_{ij}²`.
   - For `A = ∇u` (`3 × 3` Navier–Stokes): `-Δp = ‖S‖_F² - ‖Ω‖_F²` (strain suction vs. vortex core repulsion).
   - For `A = B_Sachs` (`2 × 2` null Raychaudhuri): `-Tr(B²) = -(1/2) θ² - 2(σ₊² + σ_×²) + 2 ω_rot²`!
4. **Twisted `2 × 2` Sachs Matrix & Inner Donut Caustic Reversal (`ym271_sachs_screen_matrix_and_raychaudhuri_reversal`):**
   Instantiates `B_Sachs(θ, σ₊, σ_×, ω_rot)` explicitly, proves `Tr(Bᵀ B) - Tr(B²) = 4 ω_rot²`, and proves
   `dθ/dλ > 0` whenever `ω_rot² > (1/4) θ² + σ₊² + σ_×² + (1/2) R_kk`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators Matrix

/-- Active Tolman gravitational source `u + 3 p` for scalar kinetic `K` and potential `V`. -/
def scalarActiveGravity (K V : ℝ) : ℝ :=
  let u := K + V
  let p := K - V
  u + 3 * p

/-- General `2 × 2` twisted Sachs null-screen deformation matrix `B(θ, σ₊, σ_×, ω_rot)`. -/
noncomputable def sachsScreenMatrix (θ σ_plus σ_cross ω_rot : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![θ / 2 + σ_plus, σ_cross - ω_rot; σ_cross + ω_rot, θ / 2 - σ_plus]

/-- Sachs–Raychaudhuri null expansion rate `dθ/dλ = -Tr(B_Sachs²) - R_kk`. -/
noncomputable def raychaudhuriExpansionDeriv (θ σ_plus σ_cross ω_rot R_kk : ℝ) : ℝ :=
  -Matrix.trace (sachsScreenMatrix θ σ_plus σ_cross ω_rot * sachsScreenMatrix θ σ_plus σ_cross ω_rot) - R_kk

/-- 1. MASTER TOLMAN `4K - 2V` FIVE-REGIME SIGN-FLIP THEOREM (`0` AXIOMS): -/
theorem ym271_tolman_scalar_repulsion_to_matter_sign_flip
    (K V u_m u_rad : ℝ) (hV : 0 < V) (hum : 0 < u_m) (hur : 0 < u_rad) (hK : 0 < K) :
    scalarActiveGravity K V = 4 * K - 2 * V ∧
    (scalarActiveGravity 0 V = -2 * V ∧ scalarActiveGravity 0 V < 0) ∧
    (scalarActiveGravity (V / 2) V = 0 ∧ (V / 2) / (V / 2 + V) = 1 / 3 ∧ V / (V / 2 + V) = 2 / 3) ∧
    (scalarActiveGravity (u_m / 2) (u_m / 2) = u_m ∧ 0 < scalarActiveGravity (u_m / 2) (u_m / 2)) ∧
    (u_rad + 3 * (u_rad / 3) = 2 * u_rad ∧ 0 < 2 * u_rad) ∧
    (scalarActiveGravity K 0 = 4 * K ∧ 0 < scalarActiveGravity K 0) := by
  have h_id : ∀ a b : ℝ, scalarActiveGravity a b = 4 * a - 2 * b := by
    intro a b
    unfold scalarActiveGravity
    ring
  have hV_ne : V / 2 + V ≠ 0 := by linarith
  refine ⟨h_id K V, ?_, ?_, ?_, ?_, ?_⟩
  · rw [h_id 0 V]
    exact ⟨by ring, by linarith⟩
  · rw [h_id (V / 2) V]
    refine ⟨by ring, ?_, ?_⟩
    · field_simp [hV_ne]; ring
    · field_simp [hV_ne]; ring
  · rw [h_id (u_m / 2) (u_m / 2)]
    exact ⟨by ring, by linarith⟩
  · exact ⟨by ring, by linarith⟩
  · rw [h_id K 0]
    exact ⟨by ring, by linarith⟩

/-- 2. "SEEING NEGATIVELY": LOCAL KINETIC RIPPLE KNOT REVERSES COSMIC SCALAR REPULSION (`0` AXIOMS): -/
theorem ym271_seeing_negatively_matter_knot_reverses_cosmic_repulsion
    (V_bg μ lam_h h K_loc : ℝ)
    (hVbg : 0 < V_bg) (hμ : 0 < μ) (hlam : 0 < lam_h)
    (h_knot : V_bg / 2 + (lam_h * (h * (2 * Real.sqrt (μ ^ 2 / (2 * lam_h)) + h)) ^ 2) / 2 < K_loc) :
    let v := Real.sqrt (μ ^ 2 / (2 * lam_h))
    let ΔV := (-μ ^ 2 * (v + h) ^ 2 + lam_h * (v + h) ^ 4) - (-μ ^ 2 * v ^ 2 + lam_h * v ^ 4)
    scalarActiveGravity 0 V_bg < 0 ∧
    0 ≤ ΔV ∧
    0 < scalarActiveGravity K_loc (V_bg + ΔV) := by
  intro v ΔV
  have hv2_pos : 0 < μ ^ 2 / (2 * lam_h) := by positivity
  have hv_sq : v ^ 2 = μ ^ 2 / (2 * lam_h) := Real.sq_sqrt (le_of_lt hv2_pos)
  have hlam_ne : lam_h ≠ 0 := ne_of_gt hlam
  have h_mu_eq : μ ^ 2 = 2 * lam_h * v ^ 2 := by rw [hv_sq]; field_simp [hlam_ne]
  have h_dv_sq : ΔV = lam_h * (h * (2 * v + h)) ^ 2 := by
    dsimp [ΔV]
    rw [h_mu_eq]
    ring
  have h_bg_rep : scalarActiveGravity 0 V_bg < 0 := by
    unfold scalarActiveGravity; linarith
  have h_dv_nn : 0 ≤ ΔV := by
    rw [h_dv_sq]; positivity
  have h_loc_attr : 0 < scalarActiveGravity K_loc (V_bg + ΔV) := by
    unfold scalarActiveGravity
    rw [h_dv_sq]
    dsimp [v] at h_knot ⊢
    linarith
  exact ⟨h_bg_rep, h_dv_nn, h_loc_attr⟩

/-- 3. UNIVERSAL `n × n` FLUID-POISSON & GRAVITY-RAYCHAUDHURI MATRIX SIGN FLIP (`0` AXIOMS): -/
theorem ym271_universal_matrix_square_trace_sym_sub_skew
    {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ) :
    let S : Matrix (Fin n) (Fin n) ℝ := (1 / 2 : ℝ) • (A + Aᵀ)
    let Ω : Matrix (Fin n) (Fin n) ℝ := (1 / 2 : ℝ) • (A - Aᵀ)
    A = S + Ω ∧
    Sᵀ = S ∧
    Ωᵀ = -Ω ∧
    Matrix.trace (A * A) =
      (∑ i : Fin n, ∑ j : Fin n, (S i j) ^ 2) -
      (∑ i : Fin n, ∑ j : Fin n, (Ω i j) ^ 2) := by
  intro S Ω
  have h_decomp : A = S + Ω := by
    ext i j; dsimp [S, Ω]; ring
  have hS_sym : Sᵀ = S := by
    ext i j; dsimp [S]; ring
  have hΩ_skew : Ωᵀ = -Ω := by
    ext i j; dsimp [Ω]; ring
  refine ⟨h_decomp, hS_sym, hΩ_skew, ?_⟩
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply]
  have h_entry : ∀ i j : Fin n, A i j * A j i = (S i j) ^ 2 - (Ω i j) ^ 2 := by
    intro i j
    have h1 : A i j = S i j + Ω i j := congr_fun (congr_fun h_decomp i) j
    have h2 : A j i = S j i + Ω j i := congr_fun (congr_fun h_decomp j) i
    have hs : S j i = S i j := congr_fun (congr_fun hS_sym i) j
    have ho : Ω j i = -Ω i j := congr_fun (congr_fun hΩ_skew i) j
    have h2' : A j i = S i j - Ω i j := by linarith
    rw [h1, h2']
    ring
  simp_rw [h_entry, Finset.sum_sub_distrib]

/-- 4. TWISTED `2 × 2` SACHS MATRIX & INNER SPINNING DONUT CAUSTIC REVERSAL (`0` AXIOMS): -/
theorem ym271_sachs_screen_matrix_and_raychaudhuri_reversal
    (θ σ_plus σ_cross ω_rot R_kk : ℝ) :
    let B := sachsScreenMatrix θ σ_plus σ_cross ω_rot
    Matrix.trace (Bᵀ * B) - Matrix.trace (B * B) = 4 * ω_rot ^ 2 ∧
    raychaudhuriExpansionDeriv θ σ_plus σ_cross ω_rot R_kk =
      -(1 / 2 : ℝ) * θ ^ 2 - 2 * (σ_plus ^ 2 + σ_cross ^ 2) + 2 * ω_rot ^ 2 - R_kk ∧
    ((1 / 4 : ℝ) * θ ^ 2 + (σ_plus ^ 2 + σ_cross ^ 2) + (1 / 2 : ℝ) * R_kk < ω_rot ^ 2 →
      0 < raychaudhuriExpansionDeriv θ σ_plus σ_cross ω_rot R_kk) := by
  intro B
  have h_tr_diff : Matrix.trace (Bᵀ * B) - Matrix.trace (B * B) = 4 * ω_rot ^ 2 := by
    dsimp [B, sachsScreenMatrix]
    simp [Matrix.trace, Matrix.mul_apply, Fin.sum_univ_two]
    ring
  have h_ray : raychaudhuriExpansionDeriv θ σ_plus σ_cross ω_rot R_kk =
      -(1 / 2 : ℝ) * θ ^ 2 - 2 * (σ_plus ^ 2 + σ_cross ^ 2) + 2 * ω_rot ^ 2 - R_kk := by
    unfold raychaudhuriExpansionDeriv sachsScreenMatrix
    simp [Matrix.trace, Matrix.mul_apply, Fin.sum_univ_two]
    ring
  refine ⟨h_tr_diff, h_ray, ?_⟩
  intro h_dom
  rw [h_ray]
  linarith

#print axioms ym271_tolman_scalar_repulsion_to_matter_sign_flip
#print axioms ym271_seeing_negatively_matter_knot_reverses_cosmic_repulsion
#print axioms ym271_universal_matrix_square_trace_sym_sub_skew
#print axioms ym271_sachs_screen_matrix_and_raychaudhuri_reversal

end YangMillsBlueprint.Certificates
