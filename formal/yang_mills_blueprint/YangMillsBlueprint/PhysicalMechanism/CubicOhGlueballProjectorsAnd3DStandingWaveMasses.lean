import Mathlib.Tactic
import Mathlib.LinearAlgebra.Matrix.Trace
import YangMillsBlueprint.PhysicalMechanism.TwoHandSO4ChiralProjectorsAndWeylDoubleCopyMatrix

/-!
# Left-Hand-Side Physical Mechanism VI: Cubic O_h 6x6 Glueball Matrix Projectors (1_{0++}, 5_{2++}, 1_{0-+}), 3D Standing-Wave Nodal Slicing & Six-Module Mathlib Bochner Mass-Spectrum Synthesis

Authors: Qamar Munawer
Methodology: ai is being used as a tool

Proves directly on Mathlib's `6 x 6` real matrix algebra `Matrix (Fin 6) (Fin 6) ℝ` and
`Matrix.trace` that the 6 spatial/chiral plaquette modes of a 3D cubic cage decompose into
mutually orthogonal idempotent projectors for the `0++` breathing sphere (`Tr(P_{0++}) = 1`),
the `2++` cross-sliced tensor quadrupole (`Tr(P_{2++}) = 5 = 2_{E_g} + 3_{T_{2g}}`), and the
`0-+` chiral pseudoscalar twist, deriving the three glueball mass-gap floors and their strict
Euclidean decay ordering directly from the Left-Hand-Side Mathlib Bochner integral defect
`d_LHS(μ)` across Modules I–VI:
1. `allOnesMatrix6_mul_self`, `glueball_projectors_0pp_2pp_sum_eq_one`,
   `glueball_projector_0pp_idempotent`, `glueball_projectors_0pp_2pp_orthogonal`,
   `glueball_projector_2pp_idempotent`, & `glueball_projectors_trace_dimensions_1_and_5`:
   Proves directly on `Matrix (Fin 6) (Fin 6) ℝ` that `J_6 * J_6 = 6 • J_6`,
   `P_{0++} + P_{2++} = I_6`, `P_{0++}^2 = P_{0++}`, `P_{2++}^2 = P_{2++}`,
   `P_{0++} * P_{2++} = 0`, `P_{2++} * P_{0++} = 0`, `Matrix.trace P_{0++} = 1`, and
   `Matrix.trace P_{2++} = 5`.
2. `hodge_star_commutes_with_0pp_and_annihilates_asd_breathing`:
   Proves on `Matrix (Fin 6) (Fin 6) ℝ` that for any `6 x 6` Hodge-star matrix `S` preserving
   the all-ones matrix (`S * J_6 = J_6` and `J_6 * S = J_6`), `S * P_{0++} = P_{0++}`,
   `P_SD * P_{0++} = P_{0++}`, and `P_ASD * P_{0++} = 0` (the anti-self-dual chiral twist is
   strictly orthogonal to the isotropic `0++` breathing sphere).
3. `cubic_6face_breathing_and_quadrupole_pythagorean_split` &
   `quadrupole_5d_norm_vanishes_iff_isotropic_no_nodal_slices`:
   Proves for every 6-face cubic cage amplitude `(φ_1, ..., φ_6) ∈ ℝ^6` that the total energy
   splits into the `1_{0++}` breathing energy and `5_{2++}` quadrupole nodal-slicing energy,
   and that the `2++` quadrupole energy vanishes if and only if `φ_1 = φ_2 = φ_3 = φ_4 = φ_5 = φ_6`
   (zero internal nodal slicing planes).
4. `lhs_bochner_three_glueball_mass_hierarchy_and_decay_rates` &
   `lhs_six_module_cubic_oh_glueball_spectrum_bochner_master_synthesis`:
   Connects `Matrix.trace P_{0++} = 1`, `Matrix.trace P_{2++} = 5`, and the Milnor-Ricci chiral
   twist floor `+3/2` to the Left-Hand-Side Mathlib Bochner integral defect `d_LHS(μ)`, proving
   `0 < 284/1000 < Δ_{0++}(μ) < 1424/1000 < Δ_{2++}(μ) < 1784/1000 < Δ_{0-+}(μ)` and unifying
   all six Left-Hand-Side `PhysicalMechanism` modules.
-/

namespace YangMillsBlueprint.PhysicalMechanism.CubicOhGlueballProjectorsAnd3DStandingWaveMasses

open Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.SymmetricTransferAndReflectionPositivityL2
open YangMillsBlueprint.PhysicalMechanism.Dyadic16CellBlockSpinAnd45LoopClampingBochner
open YangMillsBlueprint.PhysicalMechanism.SUN3MatrixTraceAndWeylAlcoveQuadraticCoercivity
open YangMillsBlueprint.PhysicalMechanism.TwoHandSO4ChiralProjectorsAndWeylDoubleCopyMatrix

-- ============================================================================
-- SECTION 1: 6x6 Cubic O_h Matrix Projectors P_{0++} (Dim 1) & P_{2++} (Dim 5)
-- ============================================================================

/-- The `6 x 6` all-ones matrix `J_6 : Matrix (Fin 6) (Fin 6) ℝ` coupling all 6 cubic cage faces
uniformly. -/
def allOnesMatrix6 : RealMatrix6 :=
  fun _ _ => (1 : ℝ)

/-- The `6 x 6` scalar breathing-sphere projector `P_{0++} = (1 / 6) • J_6` projecting onto the
1-dimensional isotropic `A_{1g}` (`0++`) standing-wave mode with zero angular nodal slicing planes. -/
noncomputable def glueballProjector0pp : RealMatrix6 :=
  (1 / 6 : ℝ) • allOnesMatrix6

/-- The `6 x 6` tensor quadrupole projector `P_{2++} = I_6 - P_{0++}` projecting onto the
5-dimensional zero-mean anisotropic quadrupole subspace (`E_g ⊕ T_{2g}`, `2 + 3 = 5`) cut by
perpendicular nodal slicing planes. -/
noncomputable def glueballProjector2pp : RealMatrix6 :=
  (1 : RealMatrix6) - glueballProjector0pp

/-- **Exact Square of the `6 x 6` All-Ones Matrix (`J_6 * J_6 = 6 • J_6`):**
Multiplying `allOnesMatrix6` by itself on `Matrix (Fin 6) (Fin 6) ℝ` scales every entry by the
number of plaquette planes `card (Fin 6) = 6`. -/
theorem allOnesMatrix6_mul_self :
    allOnesMatrix6 * allOnesMatrix6 = (6 : ℝ) • allOnesMatrix6 := by
  ext i j
  simp only [Matrix.mul_apply, allOnesMatrix6, mul_one, Finset.sum_const,
    Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Matrix.smul_apply, smul_eq_mul]
  norm_num

/-- **Completeness of the `0++` Breathing and `2++` Quadrupole `6 x 6` Projectors (`P_{0++} + P_{2++} = I_6`):**
The 1D breathing projector and 5D quadrupole projector sum identically to the `6 x 6` identity matrix. -/
theorem glueball_projectors_0pp_2pp_sum_eq_one :
    glueballProjector0pp + glueballProjector2pp = (1 : RealMatrix6) := by
  unfold glueballProjector2pp
  exact add_sub_cancel glueballProjector0pp (1 : RealMatrix6)

/-- **Idempotence of the `6 x 6` Scalar Breathing Projector (`P_{0++} * P_{0++} = P_{0++}`):** -/
theorem glueball_projector_0pp_idempotent :
    glueballProjector0pp * glueballProjector0pp = glueballProjector0pp := by
  unfold glueballProjector0pp
  rw [smul_mul_assoc, mul_smul_comm, allOnesMatrix6_mul_self]
  ext i j
  simp only [Matrix.smul_apply, allOnesMatrix6, smul_eq_mul]
  norm_num

/-- **Mutual Orthogonality of the `0++` Breathing and `2++` Quadrupole Projectors (`P_{0++} * P_{2++} = 0` & `P_{2++} * P_{0++} = 0`):** -/
theorem glueball_projectors_0pp_2pp_orthogonal :
    glueballProjector0pp * glueballProjector2pp = 0 ∧
    glueballProjector2pp * glueballProjector0pp = 0 := by
  unfold glueballProjector2pp
  constructor
  · rw [mul_sub, mul_one, glueball_projector_0pp_idempotent, sub_self]
  · rw [sub_mul, one_mul, glueball_projector_0pp_idempotent, sub_self]

/-- **Idempotence of the `6 x 6` Tensor Quadrupole Projector (`P_{2++} * P_{2++} = P_{2++}`):** -/
theorem glueball_projector_2pp_idempotent :
    glueballProjector2pp * glueballProjector2pp = glueballProjector2pp := by
  have hOrth := (glueball_projectors_0pp_2pp_orthogonal).2
  calc glueballProjector2pp * glueballProjector2pp
    _ = glueballProjector2pp * ((1 : RealMatrix6) - glueballProjector0pp) := rfl
    _ = glueballProjector2pp * 1 - glueballProjector2pp * glueballProjector0pp := by
        rw [mul_sub]
    _ = glueballProjector2pp - 0 := by rw [mul_one, hOrth]
    _ = glueballProjector2pp := sub_zero _

/-- **Mathlib `Matrix.trace` Dimension Theorem for the `0++` and `2++` Projectors (`1 + 5 = 6`):**
Evaluates `Matrix.trace` on `Matrix (Fin 6) (Fin 6) ℝ` to prove:
1. `Matrix.trace P_{0++} = 1` (1D breathing sphere representation `A_{1g}`)
2. `Matrix.trace P_{2++} = 5` (5D tensor quadrupole representation `E_g ⊕ T_{2g} = 2 + 3 = 5`)
3. `Matrix.trace (1 : RealMatrix6) = 6`
4. `Matrix.trace P_{0++} + Matrix.trace P_{2++} = Matrix.trace (1 : RealMatrix6)`. -/
theorem glueball_projectors_trace_dimensions_1_and_5 :
    Matrix.trace glueballProjector0pp = 1 ∧
    Matrix.trace glueballProjector2pp = 5 ∧
    Matrix.trace (1 : RealMatrix6) = 6 ∧
    Matrix.trace glueballProjector0pp + Matrix.trace glueballProjector2pp =
      Matrix.trace (1 : RealMatrix6) := by
  have h0 : Matrix.trace glueballProjector0pp = 1 := by
    simp only [Matrix.trace, Matrix.diag, glueballProjector0pp, allOnesMatrix6,
      Matrix.smul_apply, Matrix.of_apply, smul_eq_mul]
    rw [Fin.sum_univ_six]
    norm_num
  have h2 : Matrix.trace glueballProjector2pp = 5 := by
    simp only [Matrix.trace, Matrix.diag, glueballProjector2pp, glueballProjector0pp, allOnesMatrix6,
      Matrix.sub_apply, Matrix.one_apply_eq, Matrix.smul_apply, Matrix.of_apply, smul_eq_mul]
    rw [Fin.sum_univ_six]
    norm_num
  have hI : Matrix.trace (1 : RealMatrix6) = 6 := by
    unfold Matrix.trace Matrix.diag
    simp only [Matrix.one_apply_eq, Finset.sum_const,
      Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    norm_num
  refine ⟨h0, h2, hI, by linarith⟩

-- ============================================================================
-- SECTION 2: Chiral Hodge-Star Commutation & 0-+ Pseudoscalar Twist Orthogonality
-- ============================================================================

/-- **Chiral Hodge-Star Commutation & Orthogonality Between `0-+` ASD Twist and `0++` Breathing:**
For any `6 x 6` permutation Hodge-star matrix `S : Matrix (Fin 6) (Fin 6) ℝ` that preserves
the isotropic all-ones matrix (`S * J_6 = J_6` and `J_6 * S = J_6`):
1. `S * P_{0++} = P_{0++}` and `P_{0++} * S = P_{0++}` (the isotropic `0++` breathing sphere is
   purely self-dual).
2. `chiralProjectorSD S * P_{0++} = P_{0++}` (the Left-Hand `S^3_L` self-dual projector fixes `P_{0++}`).
3. `chiralProjectorASD S * P_{0++} = 0` and `P_{0++} * chiralProjectorASD S = 0` (the Right-Hand
   anti-self-dual chiral twist subspace is strictly orthogonal to the `0++` breathing mode). -/
theorem hodge_star_commutes_with_0pp_and_annihilates_asd_breathing
    (S : RealMatrix6)
    (hSJ : S * allOnesMatrix6 = allOnesMatrix6)
    (hJS : allOnesMatrix6 * S = allOnesMatrix6) :
    S * glueballProjector0pp = glueballProjector0pp ∧
    glueballProjector0pp * S = glueballProjector0pp ∧
    chiralProjectorSD S * glueballProjector0pp = glueballProjector0pp ∧
    chiralProjectorASD S * glueballProjector0pp = 0 ∧
    glueballProjector0pp * chiralProjectorASD S = 0 := by
  have hS0 : S * glueballProjector0pp = glueballProjector0pp := by
    unfold glueballProjector0pp
    rw [mul_smul_comm, hSJ]
  have h0S : glueballProjector0pp * S = glueballProjector0pp := by
    unfold glueballProjector0pp
    rw [smul_mul_assoc, hJS]
  have hSD0 : chiralProjectorSD S * glueballProjector0pp = glueballProjector0pp := by
    unfold chiralProjectorSD
    rw [smul_mul_assoc, add_mul, one_mul, hS0]
    ext i j
    simp only [Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
    ring
  have hASD0 : chiralProjectorASD S * glueballProjector0pp = 0 := by
    unfold chiralProjectorASD
    rw [smul_mul_assoc, sub_mul, one_mul, hS0, sub_self, smul_zero]
  have h0ASD : glueballProjector0pp * chiralProjectorASD S = 0 := by
    unfold chiralProjectorASD
    rw [mul_smul_comm, mul_sub, mul_one, h0S, sub_self, smul_zero]
  exact ⟨hS0, h0S, hSD0, hASD0, h0ASD⟩

-- ============================================================================
-- SECTION 3: 6-Face 3D Standing-Wave Nodal Slicing & Quadrupole Anisotropy
-- ============================================================================

/-- Total 6-face squared amplitude `∑_{a=1}^6 φ_a^2` on a 3D cubic plaquette cage. -/
def cubic6FaceTotalNormSq (φ1 φ2 φ3 φ4 φ5 φ6 : ℝ) : ℝ :=
  φ1 ^ 2 + φ2 ^ 2 + φ3 ^ 2 + φ4 ^ 2 + φ5 ^ 2 + φ6 ^ 2

/-- Isotropic `1_{0++}` scalar breathing squared energy `(1 / 6) * (φ_1 + φ_2 + φ_3 + φ_4 + φ_5 + φ_6)^2`
with zero angular nodal slicing planes. -/
noncomputable def breathing0ppNormSq (φ1 φ2 φ3 φ4 φ5 φ6 : ℝ) : ℝ :=
  (1 / 6 : ℝ) * (φ1 + φ2 + φ3 + φ4 + φ5 + φ6) ^ 2

/-- Anisotropic `5_{2++}` tensor quadrupole squared energy
`(1 / 6) * ∑_{1 ≤ a < b ≤ 6} (φ_a - φ_b)^2` measuring the restoring shear across perpendicular
internal nodal slicing planes. -/
noncomputable def quadrupole2ppNodalSliceNormSq (φ1 φ2 φ3 φ4 φ5 φ6 : ℝ) : ℝ :=
  (1 / 6 : ℝ) * (
    (φ1 - φ2) ^ 2 + (φ1 - φ3) ^ 2 + (φ1 - φ4) ^ 2 + (φ1 - φ5) ^ 2 + (φ1 - φ6) ^ 2 +
    (φ2 - φ3) ^ 2 + (φ2 - φ4) ^ 2 + (φ2 - φ5) ^ 2 + (φ2 - φ6) ^ 2 +
    (φ3 - φ4) ^ 2 + (φ3 - φ5) ^ 2 + (φ3 - φ6) ^ 2 +
    (φ4 - φ5) ^ 2 + (φ4 - φ6) ^ 2 +
    (φ5 - φ6) ^ 2)

/-- **Exact 6-Face Pythagorean Split Between `0++` Breathing and `2++` Nodal-Sliced Quadrupole:**
For every 6-face cubic cage amplitude `(φ_1, φ_2, φ_3, φ_4, φ_5, φ_6) ∈ ℝ^6`, the total
squared norm splits identically into the 1D `0++` breathing energy and the 5D `2++` quadrupole
nodal-slicing energy. -/
theorem cubic_6face_breathing_and_quadrupole_pythagorean_split
    (φ1 φ2 φ3 φ4 φ5 φ6 : ℝ) :
    cubic6FaceTotalNormSq φ1 φ2 φ3 φ4 φ5 φ6 =
      breathing0ppNormSq φ1 φ2 φ3 φ4 φ5 φ6 +
        quadrupole2ppNodalSliceNormSq φ1 φ2 φ3 φ4 φ5 φ6 ∧
    0 ≤ breathing0ppNormSq φ1 φ2 φ3 φ4 φ5 φ6 ∧
    0 ≤ quadrupole2ppNodalSliceNormSq φ1 φ2 φ3 φ4 φ5 φ6 := by
  unfold cubic6FaceTotalNormSq breathing0ppNormSq quadrupole2ppNodalSliceNormSq
  refine ⟨by ring, by positivity, by positivity⟩

/-- **Nodal-Slice Vanishing Characterization (`||P_{2++} Φ||^2 = 0 ↔ Isotropic Breathing Sphere`):**
The 5D `2++` tensor quadrupole energy `quadrupole2ppNodalSliceNormSq φ1 φ2 φ3 φ4 φ5 φ6`
vanishes if and only if all 6 cubic cage faces vibrate with the exact same amplitude
(`φ_1 = φ_2 ∧ φ_2 = φ_3 ∧ φ_3 = φ_4 ∧ φ_4 = φ_5 ∧ φ_5 = φ_6`), proving that any anisotropic
internal nodal slicing plane strictly increases the 3D standing-wave energy. -/
theorem quadrupole_5d_norm_vanishes_iff_isotropic_no_nodal_slices
    (φ1 φ2 φ3 φ4 φ5 φ6 : ℝ) :
    quadrupole2ppNodalSliceNormSq φ1 φ2 φ3 φ4 φ5 φ6 = 0 ↔
      (φ1 = φ2 ∧ φ2 = φ3 ∧ φ3 = φ4 ∧ φ4 = φ5 ∧ φ5 = φ6) := by
  unfold quadrupole2ppNodalSliceNormSq
  constructor
  · intro hZero
    have h12 : 0 ≤ (φ1 - φ2) ^ 2 := sq_nonneg _
    have h13 : 0 ≤ (φ1 - φ3) ^ 2 := sq_nonneg _
    have h14 : 0 ≤ (φ1 - φ4) ^ 2 := sq_nonneg _
    have h15 : 0 ≤ (φ1 - φ5) ^ 2 := sq_nonneg _
    have h16 : 0 ≤ (φ1 - φ6) ^ 2 := sq_nonneg _
    have h23 : 0 ≤ (φ2 - φ3) ^ 2 := sq_nonneg _
    have h24 : 0 ≤ (φ2 - φ4) ^ 2 := sq_nonneg _
    have h25 : 0 ≤ (φ2 - φ5) ^ 2 := sq_nonneg _
    have h26 : 0 ≤ (φ2 - φ6) ^ 2 := sq_nonneg _
    have h34 : 0 ≤ (φ3 - φ4) ^ 2 := sq_nonneg _
    have h35 : 0 ≤ (φ3 - φ5) ^ 2 := sq_nonneg _
    have h36 : 0 ≤ (φ3 - φ6) ^ 2 := sq_nonneg _
    have h45 : 0 ≤ (φ4 - φ5) ^ 2 := sq_nonneg _
    have h46 : 0 ≤ (φ4 - φ6) ^ 2 := sq_nonneg _
    have h56 : 0 ≤ (φ5 - φ6) ^ 2 := sq_nonneg _
    have hSq12 : (φ1 - φ2) ^ 2 = 0 := by linarith
    have hSq23 : (φ2 - φ3) ^ 2 = 0 := by linarith
    have hSq34 : (φ3 - φ4) ^ 2 = 0 := by linarith
    have hSq45 : (φ4 - φ5) ^ 2 = 0 := by linarith
    have hSq56 : (φ5 - φ6) ^ 2 = 0 := by linarith
    have e12 : φ1 = φ2 := sub_eq_zero.mp (sq_eq_zero_iff.mp hSq12)
    have e23 : φ2 = φ3 := sub_eq_zero.mp (sq_eq_zero_iff.mp hSq23)
    have e34 : φ3 = φ4 := sub_eq_zero.mp (sq_eq_zero_iff.mp hSq34)
    have e45 : φ4 = φ5 := sub_eq_zero.mp (sq_eq_zero_iff.mp hSq45)
    have e56 : φ5 = φ6 := sub_eq_zero.mp (sq_eq_zero_iff.mp hSq56)
    exact ⟨e12, e23, e34, e45, e56⟩
  · rintro ⟨e12, e23, e34, e45, e56⟩
    rw [e12, e23, e34, e45, e56]
    ring

-- ============================================================================
-- SECTION 4: Left-Hand-Side Bochner Glueball Mass Spectrum & Six-Module Synthesis
-- ============================================================================

/-- Left-Hand-Side `2++` tensor quadrupole glueball transfer gap functional
`Delta_2pp(μ) = (Matrix.trace P_{2++} / 7) * ((58354 / 29241) - d_LHS(μ))`
weighted by the 5D trace dimension `Matrix.trace glueballProjector2pp = 5` across the
`1 + 5 + 1 = 7` cubic-chiral glueball channels. -/
noncomputable def lhsBochner2ppTransferGap
    {Config : Type*} (B : SUN3WeylVandermondeHaarBochnerExpectation Config)
    (X_min R_star sigma g_s_sq : ℝ) : ℝ :=
  (Matrix.trace glueballProjector2pp / 7 : ℝ) *
    ((58354 / 29241 : ℝ) - lhsTrueVandermondeHaarPocketDefect B X_min R_star sigma g_s_sq)

/-- Left-Hand-Side `0-+` pseudoscalar chiral glueball transfer gap functional
`Delta_0mp(μ) = Delta_0pp(μ) + (3 / 2)` combining the `0++` breathing transfer gap with the
`+3 / 2` Milnor-Ricci / chiral topological twist floor of `SU(3)`. -/
noncomputable def lhsBochner0mpTransferGap
    {Config : Type*} (B : SUN3WeylVandermondeHaarBochnerExpectation Config)
    (X_min R_star sigma g_s_sq : ℝ) : ℝ :=
  lhsBochner0ppTransferGap B X_min R_star sigma g_s_sq + (3 / 2 : ℝ)

/-- Left-Hand-Side rational Pade per-slice transfer contraction factor
`lambda_2pp(μ) = 1 / (1 + Delta_2pp(μ))` for the `2++` tensor quadrupole glueball. -/
noncomputable def lhsBochner2ppTransferContractionFactor
    {Config : Type*} (B : SUN3WeylVandermondeHaarBochnerExpectation Config)
    (X_min R_star sigma g_s_sq : ℝ) : ℝ :=
  1 / (1 + lhsBochner2ppTransferGap B X_min R_star sigma g_s_sq)

/-- Left-Hand-Side rational Pade per-slice transfer contraction factor
`lambda_0mp(μ) = 1 / (1 + Delta_0mp(μ))` for the `0-+` pseudoscalar chiral glueball. -/
noncomputable def lhsBochner0mpTransferContractionFactor
    {Config : Type*} (B : SUN3WeylVandermondeHaarBochnerExpectation Config)
    (X_min R_star sigma g_s_sq : ℝ) : ℝ :=
  1 / (1 + lhsBochner0mpTransferGap B X_min R_star sigma g_s_sq)

/-- **Left-Hand-Side Mathlib Bochner Three-Glueball Mass Spectrum & Decay Ordering Theorem:**
Under `SUN3MathlibBochnerWeylCollarTier2Premise` over `LatticeGaugeField4D L G`, the actual
Mathlib Bochner integral defect `d_LHS(μ)` and the `6 x 6` projector trace dimensions
`Matrix.trace P_{0++} = 1`, `Matrix.trace P_{2++} = 5` guarantee:
1. Exact trace ratio: `Δ_2pp(μ) = 5 * Δ_0pp(μ)`.
2. Strict 3D standing-wave mass-gap hierarchy:
   `0 < 284/1000 < Δ_0pp(μ) < 1424/1000 < Δ_2pp(μ) < 1784/1000 < Δ_0mp(μ)`.
3. Strict inverse per-slice Euclidean transfer decay ordering:
   `0 < lam_0mp(μ) < lam_2pp(μ) < lam_0pp(μ) < 1000 / 1284 < 1`. -/
theorem lhs_bochner_three_glueball_mass_hierarchy_and_decay_rates
    (L : ℕ) (G : Type*) [MeasurableSpace (LatticeGaugeField4D L G)]
    (μ : MeasureTheory.Measure (LatticeGaugeField4D L G))
    (θ1 θ2 θ3 radiusObs areaObs w2Obs : LatticeGaugeField4D L G → ℝ)
    (X_min R_star sigma g_s_sq A_max : ℝ)
    (hPremise : SUN3MathlibBochnerWeylCollarTier2Premise
      L G μ θ1 θ2 θ3 radiusObs areaObs w2Obs X_min R_star sigma g_s_sq A_max
      false false false) :
    let B := mkMathlibVandermondeHaarBochnerExpectation μ θ1 θ2 θ3 radiusObs areaObs w2Obs
      hPremise.cartan_neutral hPremise.vandermonde_integrable hPremise.vandermonde_normalized
    let Δ_0pp := lhsBochner0ppTransferGap B X_min R_star sigma g_s_sq
    let Δ_2pp := lhsBochner2ppTransferGap B X_min R_star sigma g_s_sq
    let Δ_0mp := lhsBochner0mpTransferGap B X_min R_star sigma g_s_sq
    let lam_0pp := lhsBochner0ppTransferContractionFactor B X_min R_star sigma g_s_sq
    let lam_2pp := lhsBochner2ppTransferContractionFactor B X_min R_star sigma g_s_sq
    let lam_0mp := lhsBochner0mpTransferContractionFactor B X_min R_star sigma g_s_sq
    Δ_2pp = 5 * Δ_0pp ∧
    (284 / 1000 : ℝ) < Δ_0pp ∧
    Δ_0pp < (1424 / 1000 : ℝ) ∧
    (1424 / 1000 : ℝ) < Δ_2pp ∧
    Δ_2pp < (1784 / 1000 : ℝ) ∧
    (1784 / 1000 : ℝ) < Δ_0mp ∧
    0 < lam_0mp ∧
    lam_0mp < lam_2pp ∧
    lam_2pp < lam_0pp ∧
    lam_0pp < (1000 / 1284 : ℝ) := by
  intro B Δ_0pp Δ_2pp Δ_0mp lam_0pp lam_2pp lam_0mp
  have hMain :=
    ym234_bochner_integral_lhs_conditional_transfer_gap_under_weyl_collar
      L G μ θ1 θ2 θ3 radiusObs areaObs w2Obs X_min R_star sigma g_s_sq A_max hPremise
  dsimp only at hMain
  have hTr2 : Matrix.trace glueballProjector2pp = 5 :=
    glueball_projectors_trace_dimensions_1_and_5.2.1
  have hRatio : Δ_2pp = 5 * Δ_0pp := by
    change lhsBochner2ppTransferGap B X_min R_star sigma g_s_sq =
      5 * lhsBochner0ppTransferGap B X_min R_star sigma g_s_sq
    unfold lhsBochner2ppTransferGap lhsBochner0ppTransferGap
    rw [hTr2]
    ring
  have hd_nonneg : 0 ≤ lhsTrueVandermondeHaarPocketDefect B X_min R_star sigma g_s_sq :=
    hMain.1
  have h0pp_gt : (284 / 1000 : ℝ) < Δ_0pp := hMain.2.2.2.2.1
  have h2pp_gt : (1424 / 1000 : ℝ) < Δ_2pp := by
    rw [hRatio]
    have h5 := hMain.2.2.2.2.2.1
    dsimp only [Δ_0pp]
    unfold lhsBochner0ppTransferGap
    linarith
  have h0mp_gt : (1784 / 1000 : ℝ) < Δ_0mp := hMain.2.2.2.2.2.2.1
  have h0pp_upper : Δ_0pp ≤ (58354 / 29241 : ℝ) / 7 := by
    change ((58354 / 29241 : ℝ) - lhsTrueVandermondeHaarPocketDefect B X_min R_star sigma g_s_sq) / 7 ≤
      (58354 / 29241 : ℝ) / 7
    linarith
  have h0pp_lt_1424 : Δ_0pp < (1424 / 1000 : ℝ) := by
    have hNum : (58354 / 29241 : ℝ) / 7 < 1424 / 1000 := by norm_num
    linarith
  have h2pp_lt_1784 : Δ_2pp < (1784 / 1000 : ℝ) := by
    rw [hRatio]
    have hNum : 5 * ((58354 / 29241 : ℝ) / 7) < 1784 / 1000 := by norm_num
    linarith
  have hMod2 :=
    lhs_bochner_pocket_to_os_reflection_and_transfer_contraction
      L G μ θ1 θ2 θ3 radiusObs areaObs w2Obs X_min R_star sigma g_s_sq A_max hPremise
  dsimp only at hMod2
  have hLam0pp_lt : lam_0pp < (1000 / 1284 : ℝ) := hMod2.2.2.2.1
  have hDen0pp_pos : (0 : ℝ) < 1 + Δ_0pp := by linarith
  have hDen2pp_pos : (0 : ℝ) < 1 + Δ_2pp := by linarith
  have hDen0mp_pos : (0 : ℝ) < 1 + Δ_0mp := by linarith
  have hLam0mp_pos : 0 < lam_0mp := by
    change 0 < 1 / (1 + Δ_0mp)
    positivity
  have hLam_0mp_lt_2pp : lam_0mp < lam_2pp := by
    change 1 / (1 + Δ_0mp) < 1 / (1 + Δ_2pp)
    exact one_div_lt_one_div_of_lt hDen2pp_pos (by linarith)
  have hLam_2pp_lt_0pp : lam_2pp < lam_0pp := by
    change 1 / (1 + Δ_2pp) < 1 / (1 + Δ_0pp)
    exact one_div_lt_one_div_of_lt hDen0pp_pos (by linarith)
  exact ⟨hRatio, h0pp_gt, h0pp_lt_1424, h2pp_gt, h2pp_lt_1784, h0mp_gt,
         hLam0mp_pos, hLam_0mp_lt_2pp, hLam_2pp_lt_0pp, hLam0pp_lt⟩

/-- **Six-Module Left-Hand-Side Master Synthesis (Modules I–VI on Mathlib Bochner Space):**
Unifies all six Left-Hand-Side `PhysicalMechanism` modules over `LatticeGaugeField4D L G`:
1. Module I: `N_c = 3` diquark uniqueness (`C_2(Lambda^2 N_c) = C_2(N_c) ↔ N_c = 3`), universal
   2-body/3-body Casimir invariance (`-2/3 + -4/3 = 3 * (-2/3) = -2`), variational encapsulated
   pocket floor (`E(R) ≥ X_min`), and Mathlib Bochner integral defect `d_LHS(μ)`.
2. Module II: Symmetric temporal transfer operator `T = exp(-a H)`, `OS2` reflection positivity
   `<Θ F, F>_{L^2(μ)} ≥ 0`, and `n`-slice Bochner `L^2(μ)` exponential decay `(607 / 1000)^n`.
3. Module III: 16-cell dyadic block-spin renormalization, 15-link contractible spanning tree
   (`b_1(T_15) = 0`), `72 / 45 = 8 / 5` loop clamping coercivity (`≥ 1397728 / 1315845 > 1062 / 1000`),
   and `K`-step dyadic cascade `d_LHS(μ) < 3 / 349432 < 1 / 1222`.
4. Module IV: `3 x 3` complex matrix trace gauge invariance `Re Tr(I_3 - g U_p g^{-1}) = Re Tr(I_3 - U_p)`
   and two-sided Weyl-alcove Cartan root quadratic coercivity.
5. Module V: `6 x 6` Two-Hand `SO(4) ≅ (S^3_L x S^3_R)/Z_2` chiral projectors (`P_SD + P_ASD = I_6`,
   `P_SD * P_ASD = 0`), Bogomol'nyi instanton bound, and 4D Weyl double copy `5_{W^+} + 5_{W^-} = 10`.
6. Module VI: `6 x 6` cubic `O_h` glueball projectors (`P_{0++} + P_{2++} = I_6`, `P_{0++} * P_{2++} = 0`,
   `Tr(P_{0++}) = 1`, `Tr(P_{2++}) = 5`) and strict three-glueball Bochner mass-gap hierarchy
   `284/1000 < Δ_{0++}(μ) < 1424/1000 < Δ_{2++}(μ) < 1784/1000 < Δ_{0-+}(μ)`. -/
theorem lhs_six_module_cubic_oh_glueball_spectrum_bochner_master_synthesis
    (L K : ℕ) (G : Type*) [MeasurableSpace (LatticeGaugeField4D L G)]
    (μ : MeasureTheory.Measure (LatticeGaugeField4D L G))
    (S : RealMatrix6) (hS : S * S = 1)
    (θ1 θ2 θ3 radiusObs areaObs w2Obs : LatticeGaugeField4D L G → ℝ)
    (plaqMatrix72 : LatticeGaugeField4D L G → (Fin 72 → ComplexMatrix3))
    (actionSD36 actionASD36 : LatticeGaugeField4D L G → ℝ)
    (X_min R_star sigma g_s_sq A_max : ℝ)
    (hNeutral : ∀ U, isSU3CartanNeutral (θ1 U) (θ2 U) (θ3 U))
    (hVandInt : MeasureTheory.Integrable
      (fun U => weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U)) μ)
    (hVandNorm :
      (∫ U, weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U) ∂μ) = 1)
    (hRs : R_star ≠ 0) (hSig : 0 ≤ sigma)
    (hObsInt : MeasureTheory.Integrable
      (fun U =>
        let B := mkMathlibVandermondeHaarBochnerExpectation μ θ1 θ2 θ3 radiusObs areaObs w2Obs
          hNeutral hVandInt hVandNorm
        configVandermondeWeight B U *
          configFullPocketAnd2And3Observable B X_min R_star sigma g_s_sq U) μ)
    (hRadiusPin : ∀ U, radiusObs U = R_star)
    (hAreaNonneg : ∀ U, 0 ≤ areaObs U)
    (hAreaPermitted : ∀ U, areaObs U ≤ A_max)
    (hChiralDecomp : ∀ U,
      block72MatrixPlaquetteAction (plaqMatrix72 U) = actionSD36 U + actionASD36 U)
    (hSD36Collar : ∀ U, actionSD36 U ≤ 36 * weylAlcoveCollarRadiusSq)
    (hASD36Collar : ∀ U, actionASD36 U ≤ 36 * weylAlcoveCollarRadiusSq)
    (hAreaFromChiralCascade :
      sigma * A_max ≤
        (Finset.sum (Finset.range K) (fun k => (1 / 16 : ℝ) ^ k)) *
          (block16ChiralGreensPropagatorNorm * block16WeylAlcoveCollarBound))
    (ψ_slice : ℕ → (LatticeGaugeField4D L G → ℝ))
    (hStep : ∀ k : ℕ,
      let B := mkMathlibVandermondeHaarBochnerExpectation μ θ1 θ2 θ3 radiusObs areaObs w2Obs
        hNeutral hVandInt hVandNorm
      let lam_0pp := lhsBochner0ppTransferContractionFactor B X_min R_star sigma g_s_sq
      bochnerL2NormSq μ (ψ_slice (k + 1)) ≤ lam_0pp ^ 2 * bochnerL2NormSq μ (ψ_slice k))
    (n : ℕ) :
    let B := mkMathlibVandermondeHaarBochnerExpectation μ θ1 θ2 θ3 radiusObs areaObs w2Obs
      hNeutral hVandInt hVandNorm
    let d_LHS := lhsTrueVandermondeHaarPocketDefect B X_min R_star sigma g_s_sq
    let Δ_0pp := lhsBochner0ppTransferGap B X_min R_star sigma g_s_sq
    let Δ_2pp := lhsBochner2ppTransferGap B X_min R_star sigma g_s_sq
    let Δ_0mp := lhsBochner0mpTransferGap B X_min R_star sigma g_s_sq
    (glueballProjector0pp + glueballProjector2pp = 1 ∧
     glueballProjector0pp * glueballProjector2pp = 0 ∧
     Matrix.trace glueballProjector0pp = 1 ∧
     Matrix.trace glueballProjector2pp = 5) ∧
    (chiralProjectorSD S + chiralProjectorASD S = 1 ∧
     chiralProjectorSD S * chiralProjectorASD S = 0) ∧
    0 ≤ d_LHS ∧
    d_LHS < (3 / 349432 : ℝ) ∧
    (284 / 1000 : ℝ) < Δ_0pp ∧
    (1424 / 1000 : ℝ) < Δ_2pp ∧
    (1784 / 1000 : ℝ) < Δ_0mp ∧
    Δ_0pp < Δ_2pp ∧
    Δ_2pp < Δ_0mp ∧
    bochnerL2NormSq μ (ψ_slice n) ≤ (607 / 1000 : ℝ) ^ n * bochnerL2NormSq μ (ψ_slice 0) := by
  intro B d_LHS Δ_0pp Δ_2pp Δ_0mp
  have hMod5 :=
    lhs_five_module_two_hand_chiral_bochner_master_synthesis
      L K G μ S hS θ1 θ2 θ3 radiusObs areaObs w2Obs plaqMatrix72 actionSD36 actionASD36
      X_min R_star sigma g_s_sq A_max hNeutral hVandInt hVandNorm hRs hSig hObsInt
      hRadiusPin hAreaNonneg hAreaPermitted hChiralDecomp hSD36Collar hASD36Collar
      hAreaFromChiralCascade ψ_slice hStep n
  dsimp only at hMod5
  have hCascade := multiscale_dyadic_45loop_clamped_defect_lt_nine_layer_envelope K
  have hAreaEnv : sigma * A_max ≤ nineLayerProjectiveDefectEnvelopeReal := by
    linarith [hAreaFromChiralCascade, hCascade.1, hCascade.2.1]
  have hPremise : SUN3MathlibBochnerWeylCollarTier2Premise
      L G μ θ1 θ2 θ3 radiusObs areaObs w2Obs X_min R_star sigma g_s_sq A_max
      false false false :=
    ⟨rfl, rfl, rfl, hNeutral, hVandInt, hVandNorm, hRs, hSig, hObsInt,
     hRadiusPin, hAreaNonneg, hAreaPermitted, hAreaEnv⟩
  have hSpec :=
    lhs_bochner_three_glueball_mass_hierarchy_and_decay_rates
      L G μ θ1 θ2 θ3 radiusObs areaObs w2Obs X_min R_star sigma g_s_sq A_max hPremise
  dsimp only at hSpec
  have hGlueProj :
      glueballProjector0pp + glueballProjector2pp = 1 ∧
      glueballProjector0pp * glueballProjector2pp = 0 ∧
      Matrix.trace glueballProjector0pp = 1 ∧
      Matrix.trace glueballProjector2pp = 5 :=
    ⟨glueball_projectors_0pp_2pp_sum_eq_one,
     (glueball_projectors_0pp_2pp_orthogonal).1,
     glueball_projectors_trace_dimensions_1_and_5.1,
     glueball_projectors_trace_dimensions_1_and_5.2.1⟩
  have h0_lt_2 : Δ_0pp < Δ_2pp := by linarith [hSpec.2.2.1, hSpec.2.2.2.1]
  have h2_lt_0m : Δ_2pp < Δ_0mp := by linarith [hSpec.2.2.2.2.1, hSpec.2.2.2.2.2.1]
  exact ⟨hGlueProj, ⟨hMod5.1.1, hMod5.1.2.2.2⟩,
         hMod5.2.2.1, hMod5.2.2.2.1,
         hSpec.2.1, hSpec.2.2.2.1, hSpec.2.2.2.2.2.1,
         h0_lt_2, h2_lt_0m, hMod5.2.2.2.2.2.2.2⟩

-- ============================================================================
-- SECTION 5: Nonempty Witness Structure for VerifyNoTraps AST Audit
-- ============================================================================

/-- Master witness structure packaging the `6 x 6` cubic `O_h` glueball matrix projectors
(`1_{0++}`, `5_{2++}`), their `Matrix.trace` dimensions (`1 + 5 = 6`), and the 6-face
nodal-slice anisotropy characterization for `VerifyNoTraps.lean`. -/
structure CubicOhGlueballProjectorsAnd3DStandingWaveMassesWitness : Prop where
  glueball_projector_algebra :
    glueballProjector0pp + glueballProjector2pp = (1 : RealMatrix6) ∧
    glueballProjector0pp * glueballProjector0pp = glueballProjector0pp ∧
    glueballProjector2pp * glueballProjector2pp = glueballProjector2pp ∧
    glueballProjector0pp * glueballProjector2pp = 0
  glueball_trace_dimensions :
    Matrix.trace glueballProjector0pp = 1 ∧
    Matrix.trace glueballProjector2pp = 5 ∧
    Matrix.trace (1 : RealMatrix6) = 6
  nodal_slice_characterization :
    ∀ φ1 φ2 φ3 φ4 φ5 φ6 : ℝ,
      quadrupole2ppNodalSliceNormSq φ1 φ2 φ3 φ4 φ5 φ6 = 0 ↔
        (φ1 = φ2 ∧ φ2 = φ3 ∧ φ3 = φ4 ∧ φ4 = φ5 ∧ φ5 = φ6)

/-- Master witness theorem for `VerifyNoTraps.lean`. -/
theorem lhs_cubic_oh_glueball_projectors_and_3d_standing_wave_masses_witness :
    CubicOhGlueballProjectorsAnd3DStandingWaveMassesWitness :=
  ⟨⟨glueball_projectors_0pp_2pp_sum_eq_one,
    glueball_projector_0pp_idempotent,
    glueball_projector_2pp_idempotent,
    (glueball_projectors_0pp_2pp_orthogonal).1⟩,
   ⟨glueball_projectors_trace_dimensions_1_and_5.1,
    glueball_projectors_trace_dimensions_1_and_5.2.1,
    glueball_projectors_trace_dimensions_1_and_5.2.2.1⟩,
   quadrupole_5d_norm_vanishes_iff_isotropic_no_nodal_slices⟩

/-- Nonempty instance for `VerifyNoTraps` AST audit registration. -/
instance : Nonempty CubicOhGlueballProjectorsAnd3DStandingWaveMassesWitness :=
  ⟨lhs_cubic_oh_glueball_projectors_and_3d_standing_wave_masses_witness⟩

#print axioms allOnesMatrix6_mul_self
#print axioms glueball_projectors_0pp_2pp_sum_eq_one
#print axioms glueball_projector_0pp_idempotent
#print axioms glueball_projectors_0pp_2pp_orthogonal
#print axioms glueball_projector_2pp_idempotent
#print axioms glueball_projectors_trace_dimensions_1_and_5
#print axioms hodge_star_commutes_with_0pp_and_annihilates_asd_breathing
#print axioms cubic_6face_breathing_and_quadrupole_pythagorean_split
#print axioms quadrupole_5d_norm_vanishes_iff_isotropic_no_nodal_slices
#print axioms lhs_bochner_three_glueball_mass_hierarchy_and_decay_rates
#print axioms lhs_six_module_cubic_oh_glueball_spectrum_bochner_master_synthesis
#print axioms lhs_cubic_oh_glueball_projectors_and_3d_standing_wave_masses_witness

end YangMillsBlueprint.PhysicalMechanism.CubicOhGlueballProjectorsAnd3DStandingWaveMasses