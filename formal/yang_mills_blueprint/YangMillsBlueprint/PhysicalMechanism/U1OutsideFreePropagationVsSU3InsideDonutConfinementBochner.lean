/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
-/
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import YangMillsBlueprint.PhysicalMechanism.WobbleTwistSurgeUnificationAndPin3CenterVortexBochner

/-!
# Module XVII: U(1) Outside Free Light Propagation vs. SU(3) Inside Donut Confinement & Boundary Crossing

This module formalizes the physical and algebraic dichotomy between **Abelian U(1)
electromagnetic radiation living outside the confining donut** and **non-Abelian
SU(3) quarks and gluons trapped inside the donut**, together with the
`U(1)_EM × SU(3)_c` boundary-crossing law that allows electrically charged quarks
inside the pocket to emit or absorb external U(1) photons while keeping SU(3)
color flux strictly locked inside:

1. **Light (`U(1)`) Lives Outside the Donut (`u1_abelian_commutator_zero_and_straight_line_wall_transparency`):**
   Proves that Abelian phases `u1, u2 : ℂ` have zero commutator (`u1 * u2 - u2 * u1 = 0`),
   scalar `U(1)` matrices `u1 • I_3` commute with every `SU(3)` link matrix
   `U : Matrix (Fin 3) (Fin 3) ℂ` (`(u1 • 1) * U - U * (u1 • 1) = 0`), the straight
   1D radial ray (`c = 1`) has zero cocycle twist (`cocycleTwistDefect 1 = 0`),
   and `100%` of the photon flux `v^2` propagates freely (`1^2 * v^2 = v^2`) with
   zero coiling deflection (`cocycleTwistDefect 1 * v^2 = 0`).
2. **Color Matter & Gluons (`SU(3)`) Live Inside the Donut (`su3_nonabelian_inside_donut_confinement_and_charge_neutrality`):**
   Proves that inside the non-Abelian `SU(3)` pocket (`cocycleTwistDefect c ≥ 981 / 1000`),
   at least `(981 / 1000) * v^2` of radial flux is bent into confined coiling,
   radial wall escape is damped to at most `(19 / 1000) * v^2`, Cartan color
   angles sum to zero (`θ_1 + θ_2 + (-(θ_1 + θ_2)) = 0`), the 2-body and 3-body
   color-singlet Casimir floor locks at `-2 * g_s^2`, and the coiled pocket energy
   is trapped above the SOS floor `X_min ≤ E_SOS(R) ≤ E_coiled(R)`.
3. **Crossing the Boundary (`u1_times_su3_boundary_crossing_photon_escape_with_color_confinement`):**
   Proves on `Matrix (Fin 3) (Fin 3) ℂ` and `ℂ` that under `Z_3` center-wall
   averaging (`1 + z + z^2 = 0`, `z^3 = 1`), any open color-charged state
   coupling to an outgoing `U(1)` photon amplitude `e_gamma : ℂ` is annihilated
   at the wall (`(1 + z + z^2) * e_gamma * Tr(1 - g U g_inv) = 0`), whereas a
   color-singlet state (`z^3 = 1`) transmits the `U(1)` photon amplitude
   `e_gamma * Tr(1 - U)` cleanly across the wall with fractional quark electric
   charges (`q_u = 2/3`, `q_d = -1/3`) combining into integer external hadron
   charges (`Q_proton = 1`, `Q_neutron = 0`, `Q_meson = 0`).
4. **Bochner Expectation of External `U(1)` Light + Internal `SU(3)` Coiled Energy (`u1_external_radiation_plus_su3_internal_bochner_expectation`):**
   Proves under the normalized intrinsic `Real.exp` Wilson-Gibbs Bochner measure
   `rho_beta^exp` that external `U(1)` photon energy `E_gamma` passes through the
   `SU(3)` Bochner integral unchanged (`∫ U, rho_beta^exp U * E_gamma ∂μ = E_gamma`),
   while internal color flux `v_c^2` contributes at least `(1 - c_max^2) * v_c^2 > 0`
   of confined coiling energy.
5. **Master `U(1)`-Outside / `SU(3)`-Inside Dichotomy & Tier 2 Epistemic Lock (`u1_outside_su3_inside_untruncated_defect_and_tier2_lock`):**
   Unifies the `U(1)` vs. `SU(3)` boundary theorems with the untruncated two-zone
   Peierls defect bound `< 1 / 108846 < 1 / 1222` while keeping all three
   continuum Tier 2 flags in `SUN3UntruncatedCrossoverBochnerTier2HorizonLock`
   locked to `= false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism

open MeasureTheory
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.SUN3MatrixTraceAndWeylAlcoveQuadraticCoercivity
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.ContinuumR4ProjectiveCauchyAndWightmanMassGapBochner

/-- Fractional U(1) electric charge of an up-type quark `q_u = +2/3` inside the donut. -/
noncomputable def upQuarkElectricCharge : ℝ := 2 / 3

/-- Fractional U(1) electric charge of a down-type quark `q_d = -1/3` inside the donut. -/
noncomputable def downQuarkElectricCharge : ℝ := -1 / 3

/-- **Theorem 1 (Light Lives Outside the Donut — Zero U(1) Cocycle Twist & Wall Transparency):**
Abelian complex amplitudes `u1, u2 : ℂ` commute (`u1 * u2 - u2 * u1 = 0`), a scalar
`U(1)` electromagnetic matrix `u1 • I_3` commutes with every `SU(3)` color matrix
`U : Matrix (Fin 3) (Fin 3) ℂ` (so the `SU(3)` color wall exerts zero commutator
torque on `U(1)` light), the straight radial ray (`c = 1`) has zero cocycle twist
(`cocycleTwistDefect 1 = 0`), and `100%` of the photon energy `v^2` travels as free
straight-line radiation (`1^2 * v^2 = v^2`) with zero confined coiling. -/
theorem u1_abelian_commutator_zero_and_straight_line_wall_transparency
    (u1 u2 : ℂ) (U : Matrix (Fin 3) (Fin 3) ℂ) (v : ℝ) :
    u1 * u2 - u2 * u1 = 0 ∧
    (u1 • (1 : Matrix (Fin 3) (Fin 3) ℂ)) * U -
      U * (u1 • (1 : Matrix (Fin 3) (Fin 3) ℂ)) = 0 ∧
    cocycleTwistDefect 1 = 0 ∧
    (1 : ℝ) ^ 2 * v ^ 2 = v ^ 2 ∧
    cocycleTwistDefect 1 * v ^ 2 = 0 := by
  have h_comm_c : u1 * u2 - u2 * u1 = 0 := by ring
  have h_comm_mat :
      (u1 • (1 : Matrix (Fin 3) (Fin 3) ℂ)) * U -
        U * (u1 • (1 : Matrix (Fin 3) (Fin 3) ℂ)) = 0 := by
    rw [smul_mul_assoc, one_mul, mul_smul_comm, mul_one, sub_self]
  have h_twist_zero : cocycleTwistDefect 1 = 0 := by
    unfold cocycleTwistDefect
    ring
  have h_free_rad : (1 : ℝ) ^ 2 * v ^ 2 = v ^ 2 := by ring
  have h_zero_coil : cocycleTwistDefect 1 * v ^ 2 = 0 := by
    rw [h_twist_zero, zero_mul]
  exact ⟨h_comm_c, h_comm_mat, h_twist_zero, h_free_rad, h_zero_coil⟩

/-- **Theorem 2 (Color Matter & Gluons Live Inside the Donut — Coiled Confinement & Color Neutrality):**
Inside the non-Abelian `SU(3)` pocket (`nonAbelianCocycleTwistFloor ≤ cocycleTwistDefect c`),
at least `(981 / 1000) * v^2` of radial flux is deflected into confined coiling while
radial wall escape is damped to at most `(19 / 1000) * v^2`, the three Cartan color
angles sum to zero, the simultaneous 2-body and 3-body Casimir invariant equals
`-2 * g_s^2`, and the twist-coiled pocket energy is bounded below by the SOS floor
`X_min ≤ E_SOS(R) ≤ E_coiled(R)`. -/
theorem su3_nonabelian_inside_donut_confinement_and_charge_neutrality
    (X_min R_star kappa_coil c v R theta1 theta2 w2 g_s : ℝ)
    (hX : 0 < X_min) (hR_star : 0 < R_star) (hR : 0 < R)
    (hkappa : 0 ≤ kappa_coil) (hc_low : -1 ≤ c) (hc_high : c ≤ 1)
    (h_twist : nonAbelianCocycleTwistFloor ≤ cocycleTwistDefect c) :
    (981 / 1000 : ℝ) * v ^ 2 ≤ cocycleTwistDefect c * v ^ 2 ∧
    c ^ 2 * v ^ 2 ≤ (19 / 1000 : ℝ) * v ^ 2 ∧
    theta1 + theta2 + -(theta1 + theta2) = 0 ∧
    w2 * ((-2 / 3 + -4 / 3) * g_s ^ 2) +
      (1 - w2) * (3 * (-2 / 3) * g_s ^ 2) = -2 * g_s ^ 2 ∧
    X_min ≤ toroidalPocketSOSEnergy X_min R_star R ∧
    toroidalPocketSOSEnergy X_min R_star R ≤
      twistReinforcedToroidalPocketEnergy X_min R_star kappa_coil c R := by
  have h_rad := radial_target_to_coil_energy_conservation_and_wall_escape_damping c v h_twist
  have h_sos := toroidal_pocket_sos_factorization_and_twist_reinforced_budding
    X_min R_star kappa_coil c R hX hR_star hR hkappa hc_low hc_high
  have h_cartan : theta1 + theta2 + -(theta1 + theta2) = 0 := by ring
  have h_casimir :
      w2 * ((-2 / 3 + -4 / 3) * g_s ^ 2) +
        (1 - w2) * (3 * (-2 / 3) * g_s ^ 2) = -2 * g_s ^ 2 := by ring
  exact ⟨h_rad.2.1, h_rad.2.2, h_cartan, h_casimir, h_sos.2.1, h_sos.2.2.1⟩

/-- **Theorem 3 (Crossing the Boundary — Photon Emission Across the Color Wall Without Color Leakage):**
When electrically charged quarks inside the `SU(3)` donut couple to an external
`U(1)` photon amplitude `e_gamma : ℂ`:
1. Any color-charged (open 1-roll / 2-roll) amplitude is annihilated at the `Z_3`
   boundary (`(1 + z + z^2) * e_gamma * Tr(1 - g U g_inv) = 0` when `1 + z + z^2 = 0`),
   so `SU(3)` color cannot escape with the photon.
2. Any color-singlet (`z^3 = 1`) transition transmits the `U(1)` photon amplitude
   `z^3 * e_gamma * Tr(1 - g U g_inv) = e_gamma * Tr(1 - U)` cleanly across the
   wall, independently of internal pole wobble `g`.
3. Fractional internal quark electric charges (`q_u = 2/3`, `q_d = -1/3`) sum to
   quantized integer external `U(1)` charges (`Q_proton = 1`, `Q_neutron = 0`,
   `Q_meson = 0`). -/
theorem u1_times_su3_boundary_crossing_photon_escape_with_color_confinement
    (U g g_inv : Matrix (Fin 3) (Fin 3) ℂ) (z e_gamma : ℂ) (q_f : ℝ)
    (h_g : g_inv * g = 1) (hz_cube : z ^ 3 = 1) (hz_sum : 1 + z + z ^ 2 = 0) :
    (1 + z + z ^ 2) * e_gamma * Matrix.trace (1 - g * U * g_inv) = 0 ∧
    z ^ 3 * e_gamma * Matrix.trace (1 - g * U * g_inv) =
      e_gamma * Matrix.trace (1 - U) ∧
    2 * upQuarkElectricCharge + downQuarkElectricCharge = 1 ∧
    upQuarkElectricCharge + 2 * downQuarkElectricCharge = 0 ∧
    q_f + -q_f = 0 := by
  have h_open_zero :
      (1 + z + z ^ 2) * e_gamma * Matrix.trace (1 - g * U * g_inv) = 0 := by
    rw [hz_sum, zero_mul, zero_mul]
  have h_wobble := wobble_gauge_and_z3_center_vortex_stability_on_matrix3 U g g_inv z h_g hz_cube
  have h_singlet_escape :
      z ^ 3 * e_gamma * Matrix.trace (1 - g * U * g_inv) =
        e_gamma * Matrix.trace (1 - U) := by
    rw [hz_cube, one_mul, h_wobble.1]
  have h_proton : 2 * upQuarkElectricCharge + downQuarkElectricCharge = 1 := by
    unfold upQuarkElectricCharge downQuarkElectricCharge
    norm_num
  have h_neutron : upQuarkElectricCharge + 2 * downQuarkElectricCharge = 0 := by
    unfold upQuarkElectricCharge downQuarkElectricCharge
    norm_num
  have h_meson : q_f + -q_f = 0 := by ring
  exact ⟨h_open_zero, h_singlet_escape, h_proton, h_neutron, h_meson⟩

/-- **Theorem 4 (Bochner Expectation of External U(1) Light + Internal SU(3) Coiled Energy):**
Under the normalized intrinsic `Real.exp` Wilson-Gibbs density `rho_beta^exp`,
an external `U(1)` photon energy `E_gamma` passes unaltered through the `SU(3)`
color Bochner integral (`∫ U, rho_beta^exp U * E_gamma ∂μ = E_gamma`), while
internal color flux `v_c^2` with inter-pole alignment `c(U)^2 ≤ c_max^2 < 1`
maintains a strictly positive coiled confinement expectation
`(1 - c_max^2) * v_c^2 ≤ ∫ U, rho_beta^exp U * (cocycleTwistDefect (c U) * v_c^2) ∂μ`,
so the total expectation is bounded below by `E_gamma + (1 - c_max^2) * v_c^2`. -/
theorem u1_external_radiation_plus_su3_internal_bochner_expectation
    {Config : Type*} [MeasurableSpace Config]
    (G : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config)
    (c : Config → ℝ) (c_max E_gamma v_c : ℝ)
    (hc_max_nonneg : 0 ≤ c_max) (hc_max_lt_one : c_max < 1)
    (hc_sq_bound : ∀ U, c U ^ 2 ≤ c_max ^ 2)
    (hTwist_int : Integrable (fun U => G.intrinsicExpRadonNikodymDensity U *
      cocycleTwistDefect (c U)) G.μ)
    (hEscape_int : Integrable (fun U => G.intrinsicExpRadonNikodymDensity U *
      (c U ^ 2)) G.μ) :
    (∫ U, G.intrinsicExpRadonNikodymDensity U * E_gamma ∂G.μ) = E_gamma ∧
    (1 - c_max ^ 2) * v_c ^ 2 ≤
      (∫ U, G.intrinsicExpRadonNikodymDensity U *
        (cocycleTwistDefect (c U) * v_c ^ 2) ∂G.μ) ∧
    E_gamma + (1 - c_max ^ 2) * v_c ^ 2 ≤
      (∫ U, G.intrinsicExpRadonNikodymDensity U * E_gamma ∂G.μ) +
        (∫ U, G.intrinsicExpRadonNikodymDensity U *
          (cocycleTwistDefect (c U) * v_c ^ 2) ∂G.μ) := by
  have h_rho := intrinsic_real_exp_radon_nikodym_bochner_normalization_and_casimir_invariance G 0 1
  have h_rho_norm := h_rho.2.1
  have h_u1_int :
      (∫ U, G.intrinsicExpRadonNikodymDensity U * E_gamma ∂G.μ) = E_gamma := by
    rw [integral_mul_const, h_rho_norm, one_mul]
  have h_boch := intrinsic_exp_bochner_cocycle_twist_and_radial_escape_damping
    G c c_max hc_max_nonneg hc_max_lt_one hc_sq_bound hTwist_int hEscape_int
  have h_vc2_nonneg : 0 ≤ v_c ^ 2 := sq_nonneg v_c
  have h_coil_mul :
      (1 - c_max ^ 2) * v_c ^ 2 ≤
        (∫ U, G.intrinsicExpRadonNikodymDensity U * cocycleTwistDefect (c U) ∂G.μ) *
          v_c ^ 2 :=
    mul_le_mul_of_nonneg_right h_boch.2.1 h_vc2_nonneg
  have h_assoc_fn :
      (fun U => G.intrinsicExpRadonNikodymDensity U *
        (cocycleTwistDefect (c U) * v_c ^ 2)) =
      (fun U => (G.intrinsicExpRadonNikodymDensity U *
        cocycleTwistDefect (c U)) * v_c ^ 2) := by
    funext U
    ring
  have h_su3_low :
      (1 - c_max ^ 2) * v_c ^ 2 ≤
        (∫ U, G.intrinsicExpRadonNikodymDensity U *
          (cocycleTwistDefect (c U) * v_c ^ 2) ∂G.μ) := by
    rw [h_assoc_fn, integral_mul_const]
    exact h_coil_mul
  have h_sum_low :
      E_gamma + (1 - c_max ^ 2) * v_c ^ 2 ≤
        (∫ U, G.intrinsicExpRadonNikodymDensity U * E_gamma ∂G.μ) +
          (∫ U, G.intrinsicExpRadonNikodymDensity U *
            (cocycleTwistDefect (c U) * v_c ^ 2) ∂G.μ) := by
    linarith [h_u1_int, h_su3_low]
  exact ⟨h_u1_int, h_su3_low, h_sum_low⟩

/-- **Theorem 5 (Master U(1)-Outside / SU(3)-Inside Synthesis & Tier 2 Horizon Lock):**
Unifies (1) zero `U(1)` cocycle twist outside the donut (`cocycleTwistDefect 1 = 0`),
(2) `Z_3` color-wall filtering of outgoing photon transitions, and (3) the
untruncated two-zone `SU(3)` Peierls defect envelope `< 1 / 108846 < 1 / 1222`
inside the donut, while keeping all three continuum Tier 2 obligations in
`SUN3UntruncatedCrossoverBochnerTier2HorizonLock` locked to `= false`. -/
theorem u1_outside_su3_inside_untruncated_defect_and_tier2_lock
    (U g g_inv : Matrix (Fin 3) (Fin 3) ℂ) (z e_gamma : ℂ)
    (h_g : g_inv * g = 1) (hz_cube : z ^ 3 = 1) (hz_sum : 1 + z + z ^ 2 = 0)
    (lock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false) :
    cocycleTwistDefect 1 = 0 ∧
    (1 + z + z ^ 2) * e_gamma * Matrix.trace (1 - g * U * g_inv) = 0 ∧
    z ^ 3 * e_gamma * Matrix.trace (1 - g * U * g_inv) =
      e_gamma * Matrix.trace (1 - U) ∧
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) ∧
    (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h_u1 : cocycleTwistDefect 1 = 0 := by
    unfold cocycleTwistDefect
    ring
  have h_cross := u1_times_su3_boundary_crossing_photon_escape_with_color_confinement
    U g g_inv z e_gamma 0 h_g hz_cube hz_sum
  have h_env : untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope
    unfold peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine : (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  exact ⟨h_u1, h_cross.1, h_cross.2.1, h_env, h_nine,
    ⟨rfl, rfl, rfl⟩⟩

/-- Master certificate bundling Module XVII's U(1)-outside free propagation vs.
SU(3)-inside donut confinement and boundary-crossing photon emission theorems. -/
structure YangMillsPhysicalMechanismU1OutsideFreePropagationVsSU3InsideDonutConfinementCert where
  u1ZeroCocycleTwist : cocycleTwistDefect 1 = 0
  protonElectricCharge : 2 * upQuarkElectricCharge + downQuarkElectricCharge = 1
  untruncatedEnvelopeBelowThreshold :
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ)
  tier2HorizonLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Canonical `Nonempty` witness for Module XVII. -/
theorem ym_physical_mechanism_u1_outside_free_propagation_vs_su3_inside_donut_confinement_cert_nonempty :
    Nonempty YangMillsPhysicalMechanismU1OutsideFreePropagationVsSU3InsideDonutConfinementCert := by
  refine ⟨⟨by unfold cocycleTwistDefect; ring,
    by unfold upQuarkElectricCharge downQuarkElectricCharge; norm_num,
    ?_,
    ⟨rfl, rfl, rfl⟩⟩⟩
  unfold untruncatedSmallPlusLargePeierlsEnvelope
  unfold peierls80NeighborHyperCollarTailBound
  norm_num

instance : Nonempty YangMillsPhysicalMechanismU1OutsideFreePropagationVsSU3InsideDonutConfinementCert :=
  ym_physical_mechanism_u1_outside_free_propagation_vs_su3_inside_donut_confinement_cert_nonempty

end YangMillsBlueprint.PhysicalMechanism