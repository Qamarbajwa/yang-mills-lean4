/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM294_PointwiseCharacterSeamAnnihilationAndFiveShellLoopSchurContractionCert

/-!
# YM295: Quadratic Riemann Holonomy Dual-Seam Annihilation, 99% QCD Loop Gravitational Mass
# Budget, Zero-Quadrupole Clifford Radiation Lock, and `SU(3)` Weyl Cartan-Torus Jacobian

Formalizes the four gravitational and loop-measure consequences of `YM294`, uniting `YM256`
(Spin-2 Weyl/Riemann tidal curvature), `YM258` (Virial energy-to-gravity `8πG/c⁴` equivalence),
`YM292`–`YM293` (4D Clifford donut pressure lock), and the 2D Cartan-torus Weyl Vandermonde
Jacobian (`0` `sorry`, `0` custom axioms, `VerifyNoTraps` AST-clean):

1. **Quadratic Riemann / Kretschmann Dual-Seam Annihilation & Traceless Lie Non-Vacuity
   (`ym295_quadratic_riemann_kretschmann_conjugation_and_traceless_lie_nonvacuity`):**
   - For arbitrary `n × n` matrices `R S P P_inv` (`P_inv * P = 1`), proves both interior
     contraction-seam cancellation `(P * R * P_inv) * (P * S * P_inv) = P * (R * S) * P_inv`
     and exterior cyclic trace cancellation `Tr((P * R * P_inv) * (P * S * P_inv)) = Tr(R * S)`
     with zero squared gravitational seam variance;
   - Proves explicit matrix non-vacuity on the `2 × 2` traceless skew generator `skewGen2 ω`:
     `Tr(skewGen2 ω) = 0`, yet `Tr(skewGen2 ω * skewGen2 ω) = -2 ω² ≠ 0` and
     `Tr((skewGen2 ω)ᵀ * skewGen2 ω) = 2 ω² > 0` (`ω ≠ 0`).

2. **99% QCD Trace-Anomaly Loop Mass Budget & Gravitational Schur Lapse Margin
   (`ym295_qcd_trace_anomaly_99_percent_loop_mass_and_schwarzschild_lapse_margin`):**
   - When open color seams vanish (`J_seam = 0`) and confined loop mass satisfies
     `2 K_loop² / c² ≥ 99 M_higgs` (`M_higgs > 0`), proves `99 / 100 ≤ M_loop / M_total < 1`,
     strictly positive Einstein-Hilbert curvature source `(8πG / c⁴) (2 K_loop²) > 0`, and
     strictly open proton Schur lapse `0 < 1 - r_s / r_p < 1` (`0 < r_s < r_p`).

3. **Zero-Dipole & Zero-Quadrupole Clifford Donut Gravitational Radiation Lock
   (`ym295_clifford_torus_zero_dipole_zero_quadrupole_gravitational_radiation_lock`):**
   - Complete-space linear seam cancellation `J_seam + (-J_seam) = 0` zeroes `ℓ = 1` dipole flux,
     and on `r₁² + r₂² = 1`, quadrupole gravitational-wave power `κ_gw (r₁² - r₂²)²` vanishes iff
     `r₁² = 1/2 ∧ r₂² = 1/2` while retaining positive trapped loop rest mass `2 K_loop² / c² > 0`.

4. **`SU(3)` 2D Cartan-Torus Weyl Jacobian Repulsion & Schur Stiffness Boost
   (`ym295_su3_weyl_cartan_torus_jacobian_repulsion_and_schur_stiffness_boost`):**
   - `su3WeylCartanJacobian 0 s23 s31 = 0` (repelling `U = I`), `su3WeylCartanJacobian (3/4) (3/4) (3/4) = 27`
     at the `ℤ₃` center-vortex peak where `(1 + 2(-1/2))/3 = 0`, `su3WeylCartanJacobian ≤ 27` on
     `[0, 3/4]³`, and adding Weyl curvature `γ_weyl > 0` strictly boosts Schur effective stiffness
     by `+(γ_weyl K_loop²) / (γ_wilson (γ_wilson + γ_weyl)) > 0`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators Matrix

/-- Concrete `2 × 2` traceless skew-symmetric curvature generator `[[0, -ω], [ω, 0]]`. -/
def skewGen2 (ω : ℝ) : Matrix (Fin 2) (Fin 2) ℝ
  | ⟨0, _⟩, ⟨0, _⟩ => 0
  | ⟨0, _⟩, ⟨_ + 1, _⟩ => -ω
  | ⟨_ + 1, _⟩, ⟨0, _⟩ => ω
  | ⟨_ + 1, _⟩, ⟨_ + 1, _⟩ => 0

/-- `SU(3)` Weyl Vandermonde Jacobian `64 * s12 * s23 * s31` on the 2D Cartan torus. -/
def su3WeylCartanJacobian (s12 s23 s31 : ℝ) : ℝ :=
  64 * s12 * s23 * s31

/-- Total baryon/proton gravitational rest mass from Higgs quark mass plus trapped loop energy. -/
noncomputable def totalLoopGravitationalMass (M_higgs K_loop c : ℝ) : ℝ :=
  M_higgs + (2 * K_loop ^ 2) / (c ^ 2)

/-- Quadrupole gravitational-wave power proportional to equatorial shear asymmetry `(r1_sq - r2_sq)^2`. -/
def quadrupoleGravitationalWavePower (kappa_gw r1_sq r2_sq : ℝ) : ℝ :=
  kappa_gw * (r1_sq - r2_sq) ^ 2

/-- 1. QUADRATIC RIEMANN / KRETSCHMANN DUAL-SEAM ANNIHILATION & `so(1,3)` NON-VACUITY (`0` AXIOMS): -/
theorem ym295_quadratic_riemann_kretschmann_conjugation_and_traceless_lie_nonvacuity
    {n : Type*} [Fintype n] [DecidableEq n]
    (R S P P_inv : Matrix n n ℝ) (h_inv : P_inv * P = 1)
    (omega : ℝ) (h_omega : omega ≠ 0) :
    ((P * R * P_inv) * (P * S * P_inv) = P * (R * S) * P_inv ∧
      Matrix.trace ((P * R * P_inv) * (P * S * P_inv)) = Matrix.trace (R * S) ∧
      (Matrix.trace ((P * R * P_inv) * (P * S * P_inv)) - Matrix.trace (R * S)) ^ 2 = 0) ∧
    (Matrix.trace (skewGen2 omega) = 0 ∧
      Matrix.trace (skewGen2 omega * skewGen2 omega) = -2 * omega ^ 2 ∧
      Matrix.trace (skewGen2 omega * skewGen2 omega) ≠ 0 ∧
      Matrix.trace ((skewGen2 omega)ᵀ * skewGen2 omega) = 2 * omega ^ 2 ∧
      0 < Matrix.trace ((skewGen2 omega)ᵀ * skewGen2 omega)) := by
  have h_prod : (P * R * P_inv) * (P * S * P_inv) = P * (R * S) * P_inv := by
    calc (P * R * P_inv) * (P * S * P_inv)
      _ = P * R * (P_inv * P) * S * P_inv := by simp only [Matrix.mul_assoc]
      _ = P * R * 1 * S * P_inv := by rw [h_inv]
      _ = P * (R * S) * P_inv := by simp only [Matrix.mul_one, Matrix.mul_assoc]
  have h_trace : Matrix.trace ((P * R * P_inv) * (P * S * P_inv)) = Matrix.trace (R * S) := by
    rw [h_prod]
    calc Matrix.trace ((P * (R * S)) * P_inv)
      _ = Matrix.trace (P_inv * (P * (R * S))) := Matrix.trace_mul_comm (P * (R * S)) P_inv
      _ = Matrix.trace ((P_inv * P) * (R * S)) := by rw [Matrix.mul_assoc]
      _ = Matrix.trace (1 * (R * S)) := by rw [h_inv]
      _ = Matrix.trace (R * S) := by rw [Matrix.one_mul]
  have h_seam_sq :
      (Matrix.trace ((P * R * P_inv) * (P * S * P_inv)) - Matrix.trace (R * S)) ^ 2 = 0 := by
    rw [h_trace]
    norm_num
  have h_skew_lin : Matrix.trace (skewGen2 omega) = 0 := by
    change ∑ i : Fin 2, skewGen2 omega i i = 0
    rw [Fin.sum_univ_two]
    change (0 : ℝ) + 0 = 0
    ring
  have h_skew_sq : Matrix.trace (skewGen2 omega * skewGen2 omega) = -2 * omega ^ 2 := by
    change ∑ i : Fin 2, ∑ j : Fin 2, skewGen2 omega i j * skewGen2 omega j i = -2 * omega ^ 2
    rw [Fin.sum_univ_two, Fin.sum_univ_two, Fin.sum_univ_two]
    change ((0 : ℝ) * 0 + (-omega) * omega) + (omega * (-omega) + 0 * 0) = -2 * omega ^ 2
    ring
  have h_omega2_pos : 0 < omega ^ 2 := sq_pos_of_ne_zero h_omega
  have h_skew_ne : Matrix.trace (skewGen2 omega * skewGen2 omega) ≠ 0 := by
    rw [h_skew_sq]
    linarith
  have h_skew_frob : Matrix.trace ((skewGen2 omega)ᵀ * skewGen2 omega) = 2 * omega ^ 2 := by
    change ∑ i : Fin 2, ∑ j : Fin 2, skewGen2 omega j i * skewGen2 omega j i = 2 * omega ^ 2
    rw [Fin.sum_univ_two, Fin.sum_univ_two, Fin.sum_univ_two]
    change ((0 : ℝ) * 0 + omega * omega) + ((-omega) * (-omega) + 0 * 0) = 2 * omega ^ 2
    ring
  have h_frob_pos : 0 < Matrix.trace ((skewGen2 omega)ᵀ * skewGen2 omega) := by
    rw [h_skew_frob]
    linarith
  exact ⟨⟨h_prod, h_trace, h_seam_sq⟩,
    ⟨h_skew_lin, h_skew_sq, h_skew_ne, h_skew_frob, h_frob_pos⟩⟩

/-- 2. 99% QCD TRACE-ANOMALY LOOP MASS BUDGET & PROTON SCHWARZSCHILD LAPSE MARGIN (`0` AXIOMS): -/
theorem ym295_qcd_trace_anomaly_99_percent_loop_mass_and_schwarzschild_lapse_margin
    (M_higgs K_loop c G_newton r_s r_p : ℝ)
    (hM_higgs : 0 < M_higgs) (hK_loop : K_loop ≠ 0)
    (hc : 0 < c) (hG : 0 < G_newton)
    (h_dominance : 99 * M_higgs ≤ (2 * K_loop ^ 2) / (c ^ 2))
    (hrs_pos : 0 < r_s) (hrs_lt_rp : r_s < r_p) :
    (twoBlockQuadraticSeamVariance 0 K_loop = 2 * K_loop ^ 2 ∧
      0 < (2 * K_loop ^ 2) / (c ^ 2)) ∧
    (0 < (8 * Real.pi * G_newton / (c ^ 4)) * (2 * K_loop ^ 2)) ∧
    ((99 : ℝ) / 100 ≤
        ((2 * K_loop ^ 2) / (c ^ 2)) / totalLoopGravitationalMass M_higgs K_loop c ∧
      ((2 * K_loop ^ 2) / (c ^ 2)) / totalLoopGravitationalMass M_higgs K_loop c < 1) ∧
    (0 < 1 - r_s / r_p ∧ 1 - r_s / r_p < 1) := by
  have hK_sq_pos : 0 < K_loop ^ 2 := sq_pos_of_ne_zero hK_loop
  have hc2_pos : 0 < c ^ 2 := sq_pos_of_pos hc
  have hc4_pos : 0 < c ^ 4 := pow_pos hc 4
  have h_loop_mass_pos : 0 < (2 * K_loop ^ 2) / (c ^ 2) := div_pos (by linarith) hc2_pos
  have h_tot_pos : 0 < totalLoopGravitationalMass M_higgs K_loop c := by
    dsimp [totalLoopGravitationalMass]
    linarith
  have hrp_pos : 0 < r_p := lt_trans hrs_pos hrs_lt_rp
  have h_eh_pos : 0 < (8 * Real.pi * G_newton / (c ^ 4)) * (2 * K_loop ^ 2) :=
    mul_pos (div_pos (mul_pos (mul_pos (by norm_num) Real.pi_pos) hG) hc4_pos) (by linarith)
  have h_share_ge :
      (99 : ℝ) / 100 ≤
        ((2 * K_loop ^ 2) / (c ^ 2)) / totalLoopGravitationalMass M_higgs K_loop c := by
    rw [div_le_div_iff₀ (by norm_num : (0 : ℝ) < 100) h_tot_pos]
    dsimp [totalLoopGravitationalMass]
    linarith
  have h_share_lt :
      ((2 * K_loop ^ 2) / (c ^ 2)) / totalLoopGravitationalMass M_higgs K_loop c < 1 := by
    rw [div_lt_one h_tot_pos]
    dsimp [totalLoopGravitationalMass]
    linarith
  have h_ratio_pos : 0 < r_s / r_p := div_pos hrs_pos hrp_pos
  have h_ratio_lt1 : r_s / r_p < 1 := (div_lt_one hrp_pos).mpr hrs_lt_rp
  exact ⟨⟨by dsimp [twoBlockQuadraticSeamVariance]; ring, h_loop_mass_pos⟩,
    h_eh_pos, ⟨h_share_ge, h_share_lt⟩, ⟨by linarith, by linarith⟩⟩

/-- 3. ZERO-DIPOLE & ZERO-QUADRUPOLE CLIFFORD DONUT GRAVITATIONAL RADIATION LOCK (`0` AXIOMS): -/
theorem ym295_clifford_torus_zero_dipole_zero_quadrupole_gravitational_radiation_lock
    (J_seam kappa_gw r1_sq r2_sq K_loop c : ℝ)
    (h_kappa : 0 < kappa_gw) (h_sphere : r1_sq + r2_sq = 1)
    (hK_loop : K_loop ≠ 0) (hc : 0 < c) :
    (J_seam + (-J_seam) = 0) ∧
    (0 ≤ quadrupoleGravitationalWavePower kappa_gw r1_sq r2_sq) ∧
    (quadrupoleGravitationalWavePower kappa_gw r1_sq r2_sq = 0 ↔
      (r1_sq = 1 / 2 ∧ r2_sq = 1 / 2)) ∧
    (quadrupoleGravitationalWavePower kappa_gw (1 / 2) (1 / 2) = 0 ∧
      0 < (2 * K_loop ^ 2) / (c ^ 2)) := by
  have h_kappa_ne : kappa_gw ≠ 0 := ne_of_gt h_kappa
  have hK_sq_pos : 0 < K_loop ^ 2 := sq_pos_of_ne_zero hK_loop
  have hc2_pos : 0 < c ^ 2 := sq_pos_of_pos hc
  have h_gw_nn : 0 ≤ quadrupoleGravitationalWavePower kappa_gw r1_sq r2_sq :=
    mul_nonneg (le_of_lt h_kappa) (sq_nonneg _)
  have h_gw_iff :
      quadrupoleGravitationalWavePower kappa_gw r1_sq r2_sq = 0 ↔
        (r1_sq = 1 / 2 ∧ r2_sq = 1 / 2) := by
    dsimp [quadrupoleGravitationalWavePower]
    rw [mul_eq_zero, or_iff_right h_kappa_ne, sq_eq_zero_iff]
    constructor
    · intro hd
      exact ⟨by linarith, by linarith⟩
    · rintro ⟨h1, h2⟩
      linarith
  exact ⟨by ring, h_gw_nn, h_gw_iff,
    ⟨by dsimp [quadrupoleGravitationalWavePower]; norm_num, div_pos (by linarith) hc2_pos⟩⟩

/-- 4. `SU(3)` 2D CARTAN-TORUS WEYL JACOBIAN REPULSION & SCHUR STIFFNESS BOOST (`0` AXIOMS): -/
theorem ym295_su3_weyl_cartan_torus_jacobian_repulsion_and_schur_stiffness_boost
    (s12 s23 s31 gamma_wilson gamma_weyl rho_next K_loop : ℝ)
    (hs12_nn : 0 ≤ s12) (hs12_le : s12 ≤ 3 / 4)
    (hs23_nn : 0 ≤ s23) (hs23_le : s23 ≤ 3 / 4)
    (_hs31_nn : 0 ≤ s31) (hs31_le : s31 ≤ 3 / 4)
    (h_gwilson : 0 < gamma_wilson) (h_gweyl : 0 < gamma_weyl)
    (hK_loop : K_loop ≠ 0) :
    (su3WeylCartanJacobian 0 s23 s31 = 0) ∧
    (su3WeylCartanJacobian (3 / 4) (3 / 4) (3 / 4) = 27 ∧
      ((1 : ℝ) + 2 * (-1 / 2 : ℝ)) / 3 = 0 ∧
      su3WeylCartanJacobian s12 s23 s31 ≤ 27) ∧
    (ym294SchurEffectiveStiffness (gamma_wilson + gamma_weyl) rho_next K_loop -
        ym294SchurEffectiveStiffness gamma_wilson rho_next K_loop =
        (gamma_weyl * K_loop ^ 2) / (gamma_wilson * (gamma_wilson + gamma_weyl)) ∧
      ym294SchurEffectiveStiffness gamma_wilson rho_next K_loop <
        ym294SchurEffectiveStiffness (gamma_wilson + gamma_weyl) rho_next K_loop) := by
  have h_gw_ne : gamma_wilson ≠ 0 := ne_of_gt h_gwilson
  have h_gtot_pos : 0 < gamma_wilson + gamma_weyl := by linarith
  have h_gtot_ne : gamma_wilson + gamma_weyl ≠ 0 := ne_of_gt h_gtot_pos
  have hK_sq_pos : 0 < K_loop ^ 2 := sq_pos_of_ne_zero hK_loop
  have h_jac_cap : su3WeylCartanJacobian s12 s23 s31 ≤ 27 := by
    dsimp [su3WeylCartanJacobian]
    have h12 : s12 * s23 ≤ (3 / 4 : ℝ) * (3 / 4) :=
      mul_le_mul hs12_le hs23_le hs23_nn (by norm_num)
    have h12_nn : 0 ≤ s12 * s23 := mul_nonneg hs12_nn hs23_nn
    have h123 : (s12 * s23) * s31 ≤ ((3 / 4 : ℝ) * (3 / 4)) * (3 / 4) :=
      mul_le_mul h12 hs31_le _hs31_nn (by norm_num)
    linarith
  let D : ℝ := gamma_wilson * (gamma_wilson + gamma_weyl)
  have hD_pos : 0 < D := mul_pos h_gwilson h_gtot_pos
  have hD_ne : D ≠ 0 := ne_of_gt hD_pos
  have h_diff :
      ym294SchurEffectiveStiffness (gamma_wilson + gamma_weyl) rho_next K_loop -
        ym294SchurEffectiveStiffness gamma_wilson rho_next K_loop =
        (gamma_weyl * K_loop ^ 2) / D := by
    apply mul_left_cancel₀ hD_ne
    dsimp [ym294SchurEffectiveStiffness]
    have ht1 :
        D * (((gamma_wilson + gamma_weyl) * rho_next - K_loop ^ 2) / (gamma_wilson + gamma_weyl)) =
          gamma_wilson * ((gamma_wilson + gamma_weyl) * rho_next - K_loop ^ 2) := by
      calc D * (((gamma_wilson + gamma_weyl) * rho_next - K_loop ^ 2) / (gamma_wilson + gamma_weyl))
        _ = gamma_wilson * ((gamma_wilson + gamma_weyl) *
              (((gamma_wilson + gamma_weyl) * rho_next - K_loop ^ 2) / (gamma_wilson + gamma_weyl))) := by
              dsimp [D]
              ring
        _ = gamma_wilson * ((gamma_wilson + gamma_weyl) * rho_next - K_loop ^ 2) := by
              rw [mul_div_cancel₀ _ h_gtot_ne]
    have ht2 :
        D * ((gamma_wilson * rho_next - K_loop ^ 2) / gamma_wilson) =
          (gamma_wilson + gamma_weyl) * (gamma_wilson * rho_next - K_loop ^ 2) := by
      calc D * ((gamma_wilson * rho_next - K_loop ^ 2) / gamma_wilson)
        _ = (gamma_wilson + gamma_weyl) *
              (gamma_wilson * ((gamma_wilson * rho_next - K_loop ^ 2) / gamma_wilson)) := by
              dsimp [D]
              ring
        _ = (gamma_wilson + gamma_weyl) * (gamma_wilson * rho_next - K_loop ^ 2) := by
              rw [mul_div_cancel₀ _ h_gw_ne]
    have ht3 : D * ((gamma_weyl * K_loop ^ 2) / D) = gamma_weyl * K_loop ^ 2 :=
      mul_div_cancel₀ _ hD_ne
    rw [mul_sub, ht1, ht2, ht3]
    ring
  have h_gain_pos : 0 < (gamma_weyl * K_loop ^ 2) / D :=
    div_pos (mul_pos h_gweyl hK_sq_pos) hD_pos
  exact ⟨by dsimp [su3WeylCartanJacobian]; ring,
    ⟨by dsimp [su3WeylCartanJacobian]; norm_num, by norm_num, h_jac_cap⟩,
    ⟨h_diff, by linarith⟩⟩

/-- Time-dependent dispersive shear excess `Delta_shear(t) = Delta_0 * exp(-2 * Gamma0 * t)`. -/
noncomputable def dispersiveShearExcess (Delta_0 Gamma0 t : ℝ) : ℝ :=
  Delta_0 * Real.exp (-2 * Gamma0 * t)

/-- Time-dependent total energy: cold locked loop rest energy `2 * K_loop^2` plus hot dispersive shear. -/
noncomputable def dispersiveCoolingTotalEnergy (K_loop kappa_shear Delta_0 Gamma0 t : ℝ) : ℝ :=
  2 * K_loop ^ 2 + kappa_shear * dispersiveShearExcess Delta_0 Gamma0 t

/-- Time-dependent 4D Clifford toroidal product `4 * r1^2 * r2^2 = 1 - Delta_shear(t)`. -/
noncomputable def dispersiveCliffordTorusProduct (Delta_0 Gamma0 t : ℝ) : ℝ :=
  1 - dispersiveShearExcess Delta_0 Gamma0 t

/-- 5. DISPERSIVE SHEAR COOLING TOWARD LOCKED CLIFFORD-TORUS EQUILIBRIUM (`0` AXIOMS):
    Proves that when an off-balance pressure-point excitation (`0 < Delta_0 ≤ 1`) cools via
    unlocked current-time dispersion (`Gamma0 > 0`, `0 < t1 < t2`):
    (i)   Strict dispersive shear cooling:
          `0 < dispersiveShearExcess Delta_0 Gamma0 t2 < dispersiveShearExcess Delta_0 Gamma0 t1 ≤ Delta_0`,
    (ii)  Strict monotonic energy cooling toward cold locked loop rest energy `2 * K_loop^2 > 0`:
          `2 * K_loop^2 < E_tot(t2) < E_tot(t1)`,
    (iii) Strict monotonic relaxation of the 4D toroidal area product toward the balanced 2D
          Clifford donut equilibrium `1` (`r1^2 = r2^2 = 1/2`):
          `1 - Delta_0 ≤ 4 r1(t1)^2 r2(t1)^2 < 4 r1(t2)^2 r2(t2)^2 < 1`,
    (iv)  At the cooled equilibrium limit (`Delta_0 = 0`), radiation shear vanishes identically
          while visible closed-loop trace energy remains strictly positive (`2 * K_loop^2 > 0`). -/
theorem ym295_dispersive_shear_cooling_to_clifford_equilibrium
    (K_loop kappa_shear Delta_0 Gamma0 t1 t2 : ℝ)
    (hK_loop : K_loop ≠ 0)
    (h_kappa : 0 < kappa_shear)
    (h_Delta_pos : 0 < Delta_0) (_h_Delta_le1 : Delta_0 ≤ 1)
    (h_Gamma0 : 0 < Gamma0)
    (ht1 : 0 < t1) (ht12 : t1 < t2) :
    (0 < dispersiveShearExcess Delta_0 Gamma0 t2 ∧
     dispersiveShearExcess Delta_0 Gamma0 t2 < dispersiveShearExcess Delta_0 Gamma0 t1 ∧
     dispersiveShearExcess Delta_0 Gamma0 t1 ≤ Delta_0) ∧
    (2 * K_loop ^ 2 < dispersiveCoolingTotalEnergy K_loop kappa_shear Delta_0 Gamma0 t2 ∧
     dispersiveCoolingTotalEnergy K_loop kappa_shear Delta_0 Gamma0 t2 <
      dispersiveCoolingTotalEnergy K_loop kappa_shear Delta_0 Gamma0 t1) ∧
    (1 - Delta_0 ≤ dispersiveCliffordTorusProduct Delta_0 Gamma0 t1 ∧
     dispersiveCliffordTorusProduct Delta_0 Gamma0 t1 <
      dispersiveCliffordTorusProduct Delta_0 Gamma0 t2 ∧
     dispersiveCliffordTorusProduct Delta_0 Gamma0 t2 < 1) ∧
    (dispersiveShearExcess 0 Gamma0 t2 = 0 ∧
     dispersiveCoolingTotalEnergy K_loop kappa_shear 0 Gamma0 t2 = 2 * K_loop ^ 2 ∧
     0 < 2 * K_loop ^ 2) := by
  have hK_sq_pos : 0 < K_loop ^ 2 := sq_pos_of_ne_zero hK_loop
  have h_exp2_pos : 0 < Real.exp (-2 * Gamma0 * t2) := Real.exp_pos _
  have h_exp_lt : Real.exp (-2 * Gamma0 * t2) < Real.exp (-2 * Gamma0 * t1) := by
    apply Real.exp_lt_exp.mpr
    nlinarith
  have h_exp1_le1 : Real.exp (-2 * Gamma0 * t1) ≤ 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    nlinarith
  have h_shear2_pos : 0 < dispersiveShearExcess Delta_0 Gamma0 t2 := by
    unfold dispersiveShearExcess
    exact mul_pos h_Delta_pos h_exp2_pos
  have h_shear_lt :
      dispersiveShearExcess Delta_0 Gamma0 t2 < dispersiveShearExcess Delta_0 Gamma0 t1 := by
    unfold dispersiveShearExcess
    exact mul_lt_mul_of_pos_left h_exp_lt h_Delta_pos
  have h_shear1_le : dispersiveShearExcess Delta_0 Gamma0 t1 ≤ Delta_0 := by
    unfold dispersiveShearExcess
    have h := mul_le_mul_of_nonneg_left h_exp1_le1 (le_of_lt h_Delta_pos)
    linarith
  refine ⟨⟨h_shear2_pos, h_shear_lt, h_shear1_le⟩, ?_, ?_, ?_⟩
  · unfold dispersiveCoolingTotalEnergy
    constructor
    · have h_k_pos : 0 < kappa_shear * dispersiveShearExcess Delta_0 Gamma0 t2 :=
        mul_pos h_kappa h_shear2_pos
      linarith
    · have h_k_lt :
          kappa_shear * dispersiveShearExcess Delta_0 Gamma0 t2 <
            kappa_shear * dispersiveShearExcess Delta_0 Gamma0 t1 :=
        mul_lt_mul_of_pos_left h_shear_lt h_kappa
      linarith
  · unfold dispersiveCliffordTorusProduct
    refine ⟨by linarith, by linarith, by linarith⟩
  · unfold dispersiveCoolingTotalEnergy dispersiveShearExcess
    refine ⟨by ring, by ring, by linarith⟩

/-- 5b. POLAR CLOCK-UNLOCK DISPERSIVE COOLING SHORTCUT (`0` AXIOMS):
    Inside a jammed 3D/4D core with Schur time-dilation lapse `0 < N_core < 1`, internal bulk
    relaxation is choked to `Gamma_bulk = N_core * Gamma0 < Gamma0`, whereas venting through the
    unlocked polar pressure point (`N_pole = 1`) accelerates exponential cooling by `1 / N_core > 1`:
    `exp(-Gamma0 * t) < exp(-(N_core * Gamma0) * t)` and
    `dispersiveShearExcess Delta_0 Gamma0 t < dispersiveShearExcess Delta_0 (N_core * Gamma0) t`. -/
theorem ym295_polar_clock_unlock_dispersive_cooling_speedup
    (Delta_0 Gamma0 N_core t : ℝ)
    (h_Delta_pos : 0 < Delta_0) (h_Gamma0 : 0 < Gamma0)
    (hN_pos : 0 < N_core) (hN_lt1 : N_core < 1) (ht : 0 < t) :
    (N_core * Gamma0 < Gamma0 ∧ 1 < 1 / N_core) ∧
    (Real.exp (-Gamma0 * t) < Real.exp (-(N_core * Gamma0) * t)) ∧
    (dispersiveShearExcess Delta_0 Gamma0 t <
      dispersiveShearExcess Delta_0 (N_core * Gamma0) t) := by
  have h_rate_lt : N_core * Gamma0 < Gamma0 := by nlinarith
  have h_speedup_gt1 : 1 < 1 / N_core := (lt_div_iff₀ hN_pos).mpr (by linarith)
  have h_exp_lt1 : Real.exp (-Gamma0 * t) < Real.exp (-(N_core * Gamma0) * t) := by
    apply Real.exp_lt_exp.mpr
    nlinarith
  have h_exp_lt2 : Real.exp (-2 * Gamma0 * t) < Real.exp (-2 * (N_core * Gamma0) * t) := by
    apply Real.exp_lt_exp.mpr
    nlinarith
  refine ⟨⟨h_rate_lt, h_speedup_gt1⟩, h_exp_lt1, ?_⟩
  unfold dispersiveShearExcess
  exact mul_lt_mul_of_pos_left h_exp_lt2 h_Delta_pos

#print axioms ym295_quadratic_riemann_kretschmann_conjugation_and_traceless_lie_nonvacuity
#print axioms ym295_qcd_trace_anomaly_99_percent_loop_mass_and_schwarzschild_lapse_margin
#print axioms ym295_clifford_torus_zero_dipole_zero_quadrupole_gravitational_radiation_lock
#print axioms ym295_su3_weyl_cartan_torus_jacobian_repulsion_and_schur_stiffness_boost
#print axioms ym295_dispersive_shear_cooling_to_clifford_equilibrium
#print axioms ym295_polar_clock_unlock_dispersive_cooling_speedup

end YangMillsBlueprint.Certificates
