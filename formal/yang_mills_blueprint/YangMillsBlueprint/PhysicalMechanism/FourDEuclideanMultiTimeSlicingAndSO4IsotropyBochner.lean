/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
-/
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.Exp
import YangMillsBlueprint.PhysicalMechanism.YM234FinsetStencil16ColorMultigridAndGaugeCrossoverDetectorBochner
import YangMillsBlueprint.PhysicalMechanism.PolchinskiRGLSIAndConditionalTier2BridgeBochner

/-!
# Module XXVII: 4D Euclidean Multi-Time Slicing, $S^3$ Directional Isotropy, $(+,+,+,+)$ vs. $(-,-,+,+)$ Signature Well-Posedness & Joint Spacetime-RG Scale Contraction

This module formalizes the four-phase plan connecting the 4 discrete lattice
time axes `μ ∈ Fin 4` on `YM234.GaugeField4D L G` to the infinite continuum
sphere `n ∈ S³` of 4D Euclidean time directions while contrasting `(+,+,+,+)` /
`(-,+,+,+)` single-time causality against `(-,-,+,+)` multi-time ultrahyperbolic
indefiniteness:

1. **4-Axis Transfer & 12-Stencil Isotropy
   (`mod27_four_axis_transfer_and_12stencil_isotropy`):**
   - For **every** choice of lattice transfer-matrix time axis `μ : Fin 4`, the
     12 non-degenerate ordered plaquette planes split symmetrically into `6`
     temporal-electric planes touching `μ` (`mod27OrderedElectricPlanes4D μ`)
     and `6` spatial-magnetic planes in the complementary 3D slice orthogonal to
     `μ` (`mod27OrderedMagneticPlanes4D μ`), with `6 + 6 = 12` and `2 * 6 = 12`
     ordered link-touching stencil plaquettes.
   - Whenever `(S.filter (PlaquetteTouchesLinkProp4D L (x, μ))).card ≤ 12` and
     each plaquette's character value is `su3NormalizedCartanCharacter (ϑ₁ p) (ϑ₂ p)`
     at `0 ≤ β`, the `Finset.sum` stencil defect satisfies
     `0 ≤ ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤ 18` and the stencil action
     satisfies `0 ≤ β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤ 18 * β` with
     `exp(-18 * β) ≤ exp(-(β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ))) ≤ 1`
     identically for every time axis `μ ∈ Fin 4`.
2. **Infinite $S^3$ Euclidean Time Slicings & Hyperplane Reflection Isotropy
   (`mod27_s3_unit_direction_isotropic_mass_gap_envelope`):**
   - For any unit vector `n = (n₀, n₁, n₂, n₃) ∈ S³ ⊂ ℝ⁴` (`mod27EuclidNormSq4D n = 1`)
     representing any of the infinitely many 4D Euclidean time directions and
     any isotropic mass floor `0 < m`:
     (i) `(n₀ * m)^2 + (n₁ * m)^2 + (n₂ * m)^2 + (n₃ * m)^2 = m^2`,
     (ii) the directional Euclidean time reflection `mod27S3TimeReflect4D n x = x - 2 ⟨n, x⟩ n`
          reverses time along `n` (`⟨n, Θ_n(x)⟩ = -⟨n, x⟩`), is an exact involution
          (`Θ_n(Θ_n(x)) = x`), is an exact `O(4)` isometry (`‖Θ_n(x)‖² = ‖x‖²`),
          and commutes identically with every 3D spatial hyperplane displacement
          `y_perp` orthogonal to `n` (`⟨n, y_perp⟩ = 0`), and
     (iii) for `0 ≤ t₁ ≤ t₂`, the directional Euclidean decay envelope satisfies
           `0 < exp(-m * t₂) ≤ exp(-m * t₁) ≤ 1` uniformly across all `n ∈ S³`.
3. **Why `(+,+,+,+)` & `(-,+,+,+)` Work vs. `(-,-,+,+)` Multi-Time Obstruction
   (`mod27_euclidean_reflection_positivity_vs_ultrahyperbolic_indefiniteness`):**
   - The 4D Euclidean norm `mod27EuclidNormSq4D x ≥ 0` and `(3+1)` single-time
     Lorentzian mode energy `mod27Lorentzian3Plus1Energy u_dot k₁ k₂ k₃ m u ≥ 0`
     are globally non-negative and trap `u_dot^2 ≤ 2 * E_{3+1}`.
   - By contrast, the `(2+2)` two-time ultrahyperbolic quadratic form
     `mod27Ultrahyperbolic2Plus2Form t₁ t₂ x₁ x₂ = t₁^2 + t₂^2 - x₁^2 - x₂^2`
     is sign-indefinite (`Q(1,0,0,0) = 1 > 0`, `Q(0,0,1,0) = -1 < 0`) and
     vanishes on arbitrarily large null multi-time vectors `Q(t₁, t₂, t₁, t₂) = 0`,
     while the `(2+2)` mode energy vanishes identically (`= 0`) on exponentially
     growing ghost modes `u_dot1 = γ_ghost * u` whenever `ω₂^2 = k₁^2 + k₂^2 + γ_ghost^2`.
4. **Joint Spacetime-Time `×` Polchinski RG Scale-Time Contraction & Tier 2 Lock
   (`mod27_joint_euclidean_time_and_polchinski_rg_scale_contraction`):**
   - Couples physical Euclidean time separation `0 ≤ t` (`0 < m`) with Polchinski
     RG scale-time `k : ℕ` (`0 < γ_RG < 1`), proving that the joint contraction
     envelope `mod27JointSpacetimeRGCoupling m t γ_RG k = exp(-m * t) * γ_RG ^ k`
     satisfies `0 < exp(-m * t) * γ_RG ^ (k + 1) < exp(-m * t) * γ_RG ^ k ≤ 1`,
     while preserving normalized `Real.exp` Bochner integration `∫ ρ_β^exp = 1`,
     `untruncatedSmallPlusLargePeierlsEnvelope < 1 / 108846 < 1 / 1222`, and
     `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- The `6` ordered non-degenerate temporal-electric plaquette planes
`(α, β) ∈ Fin 4 × Fin 4` (`α ≠ β`) containing the chosen lattice time axis `μ : Fin 4`. -/
def mod27OrderedElectricPlanes4D (μ : Fin 4) : Finset (Fin 4 × Fin 4) :=
  Finset.univ.filter (fun p : Fin 4 × Fin 4 => p.1 ≠ p.2 ∧ (p.1 = μ ∨ p.2 = μ))

/-- The `6` ordered non-degenerate spatial-magnetic plaquette planes
`(α, β) ∈ Fin 4 × Fin 4` (`α ≠ β`) lying in the 3D spatial slice orthogonal to `μ : Fin 4`. -/
def mod27OrderedMagneticPlanes4D (μ : Fin 4) : Finset (Fin 4 × Fin 4) :=
  Finset.univ.filter (fun p : Fin 4 × Fin 4 => p.1 ≠ p.2 ∧ p.1 ≠ μ ∧ p.2 ≠ μ)

/-- 4D Euclidean squared norm `x₀² + x₁² + x₂² + x₃²` on `ℝ × ℝ × ℝ × ℝ`. -/
def mod27EuclidNormSq4D (x : ℝ × ℝ × ℝ × ℝ) : ℝ :=
  x.1 ^ 2 + x.2.1 ^ 2 + x.2.2.1 ^ 2 + x.2.2.2 ^ 2

/-- Componentwise vector addition on `ℝ × ℝ × ℝ × ℝ`. -/
def mod27AddVec4D (x y : ℝ × ℝ × ℝ × ℝ) : ℝ × ℝ × ℝ × ℝ :=
  (x.1 + y.1, x.2.1 + y.2.1, x.2.2.1 + y.2.2.1, x.2.2.2 + y.2.2.2)

/-- Continuum Euclidean time projection `τ_n(x) = ⟨n, x⟩` along `n ∈ S³ ⊂ ℝ⁴`. -/
def mod27S3TimeProj4D (n x : ℝ × ℝ × ℝ × ℝ) : ℝ :=
  n.1 * x.1 + n.2.1 * x.2.1 + n.2.2.1 * x.2.2.1 + n.2.2.2 * x.2.2.2

/-- Continuum Euclidean time-reflection operator `Θ_n(x) = x - 2 ⟨n, x⟩ n`
across the 3D spatial hyperplane orthogonal to `n ∈ S³ ⊂ ℝ⁴`. -/
def mod27S3TimeReflect4D (n x : ℝ × ℝ × ℝ × ℝ) : ℝ × ℝ × ℝ × ℝ :=
  let t_n := mod27S3TimeProj4D n x
  (x.1 - 2 * t_n * n.1,
   x.2.1 - 2 * t_n * n.2.1,
   x.2.2.1 - 2 * t_n * n.2.2.1,
   x.2.2.2 - 2 * t_n * n.2.2.2)

/-- Indefinite `(2+2)` multi-time ultrahyperbolic quadratic form
`Q_{--++}(t₁, t₂, x₁, x₂) = t₁² + t₂² - x₁² - x₂²`. -/
def mod27Ultrahyperbolic2Plus2Form (t1 t2 x1 x2 : ℝ) : ℝ :=
  t1 ^ 2 + t2 ^ 2 - x1 ^ 2 - x2 ^ 2

/-- Conserved mode energy density in `(3+1)` single-time Lorentzian signature `(-,+,+,+)`. -/
noncomputable def mod27Lorentzian3Plus1Energy
    (u_dot k1 k2 k3 m u : ℝ) : ℝ :=
  (u_dot ^ 2 + (k1 ^ 2 + k2 ^ 2 + k3 ^ 2 + m ^ 2) * u ^ 2) / 2

/-- Mode energy functional in `(2+2)` two-time ultrahyperbolic signature `(-,-,+,+)`. -/
noncomputable def mod27Ultrahyperbolic2Plus2Energy
    (u_dot1 omega2 k1 k2 u : ℝ) : ℝ :=
  (u_dot1 ^ 2 + (k1 ^ 2 + k2 ^ 2 - omega2 ^ 2) * u ^ 2) / 2

/-- Joint Euclidean spacetime-time `t` and Polchinski RG scale-time `k` contraction
envelope `exp(-m * t) * γ_RG ^ k`. -/
noncomputable def mod27JointSpacetimeRGCoupling
    (m t gamma_RG : ℝ) (k : ℕ) : ℝ :=
  Real.exp (-m * t) * gamma_RG ^ k

/-- **Theorem 1 (`mod27_four_axis_transfer_and_12stencil_isotropy`):**
1. For **every** choice of transfer-matrix time axis `μ : Fin 4`, the complementary
   3D spatial slice and temporal-electric planes satisfy:
   `(mod27OrderedElectricPlanes4D μ).card = 6`,
   `(mod27OrderedMagneticPlanes4D μ).card = 6`,
   `6 + 6 = 12`, `2 * 6 = 12`, and `Disjoint (mod27OrderedElectricPlanes4D μ) (mod27OrderedMagneticPlanes4D μ)`.
2. For any link `(x, μ)` on `YM234.GaugeField4D L G` with
   `(S.filter (PlaquetteTouchesLinkProp4D L (x, μ))).card ≤ 12` and `SU(3)` Cartan
   characters `su3NormalizedCartanCharacter (ϑ₁ p) (ϑ₂ p)` at `0 ≤ β`, the
   `Finset.sum` stencil defect satisfies `0 ≤ ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤ 18`
   and `0 ≤ β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤ 18 * β` with
   `exp(-18 * β) ≤ exp(-(β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ))) ≤ 1`
   identically for every time axis `μ ∈ Fin 4`. -/
theorem mod27_four_axis_transfer_and_12stencil_isotropy
    {L : ℕ} [NeZero L] {G : Type*} [Group G] [DecidableEq (Site4D L × Fin 4)]
    (S : Finset (PlaquetteIndex4D L)) (χ : G → ℝ) (β : ℝ)
    (ω : GaugeField4D L G) (x : Site4D L) (μ : Fin 4)
    (ϑ₁ ϑ₂ : PlaquetteIndex4D L → ℝ)
    (hbeta : 0 ≤ β)
    (h_card : (S.filter (PlaquetteTouchesLinkProp4D L (x, μ))).card ≤ 12)
    (h_su3_char : ∀ p : PlaquetteIndex4D L,
      χ (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2) =
        su3NormalizedCartanCharacter (ϑ₁ p) (ϑ₂ p)) :
    ((mod27OrderedElectricPlanes4D μ).card = 6 ∧
     (mod27OrderedMagneticPlanes4D μ).card = 6 ∧
     (mod27OrderedElectricPlanes4D μ).card +
       (mod27OrderedMagneticPlanes4D μ).card = 12 ∧
     2 * (mod27OrderedElectricPlanes4D μ).card = 12 ∧
     Disjoint (mod27OrderedElectricPlanes4D μ)
       (mod27OrderedMagneticPlanes4D μ)) ∧
    (0 ≤ ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ∧
     ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤ 18 ∧
     0 ≤ β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ∧
     β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤ 18 * β ∧
     Real.exp (-18 * β) ≤
       Real.exp (-(β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ))) ∧
     Real.exp (-(β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ))) ≤ 1) := by
  have h_axes :
      (mod27OrderedElectricPlanes4D μ).card = 6 ∧
      (mod27OrderedMagneticPlanes4D μ).card = 6 ∧
      (mod27OrderedElectricPlanes4D μ).card +
        (mod27OrderedMagneticPlanes4D μ).card = 12 ∧
      2 * (mod27OrderedElectricPlanes4D μ).card = 12 ∧
      Disjoint (mod27OrderedElectricPlanes4D μ)
        (mod27OrderedMagneticPlanes4D μ) := by
    fin_cases μ <;> decide
  have h_pt : ∀ p : PlaquetteIndex4D L,
      0 ≤ ym234PlaquetteDefectTerm4D L χ ω p ∧
      ym234PlaquetteDefectTerm4D L χ ω p ≤ (3 / 2 : ℝ) := by
    intro p
    have h_sos := catch1a_unconditional_su3_character_sos_and_12plaquette_18beta_bound
      0 (ϑ₁ p) (ϑ₂ p) (fun _ => 0) (fun _ => 0) 0 (by norm_num) (by norm_num) (by norm_num)
    unfold ym234PlaquetteDefectTerm4D
    rw [h_su3_char p]
    exact ⟨by linarith [h_sos.2.2.1], by linarith [h_sos.2.1]⟩
  have h_sum_nonneg : 0 ≤ ym234FinsetLinkStencilSum4D L S χ ω (x, μ) := by
    unfold ym234FinsetLinkStencilSum4D
    exact Finset.sum_nonneg (fun p _ => (h_pt p).1)
  have h_sum_card :
      ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤
        ((S.filter (PlaquetteTouchesLinkProp4D L (x, μ))).card : ℝ) * (3 / 2 : ℝ) := by
    unfold ym234FinsetLinkStencilSum4D
    have h_ns := Finset.sum_le_card_nsmul
      (S.filter (PlaquetteTouchesLinkProp4D L (x, μ)))
      (ym234PlaquetteDefectTerm4D L χ ω)
      (3 / 2 : ℝ)
      (fun p _ => (h_pt p).2)
    rw [nsmul_eq_mul] at h_ns
    exact h_ns
  have h_card_real :
      ((S.filter (PlaquetteTouchesLinkProp4D L (x, μ))).card : ℝ) ≤ 12 :=
    Nat.cast_le.mpr h_card
  have h_sum_le_18 : ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤ 18 := by
    linarith [h_sum_card, h_card_real]
  have h_act_nonneg : 0 ≤ β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ) :=
    mul_nonneg hbeta h_sum_nonneg
  have h_act_le_18b : β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ) ≤ 18 * β := by
    nlinarith [hbeta, h_sum_le_18]
  have h_exp_low :
      Real.exp (-18 * β) ≤
        Real.exp (-(β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ))) := by
    apply Real.exp_le_exp.mpr
    linarith
  have h_exp_high :
      Real.exp (-(β * ym234FinsetLinkStencilSum4D L S χ ω (x, μ))) ≤ 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    linarith
  exact ⟨h_axes,
    ⟨h_sum_nonneg, h_sum_le_18, h_act_nonneg, h_act_le_18b, h_exp_low, h_exp_high⟩⟩

/-- **Theorem 2 (`mod27_s3_unit_direction_isotropic_mass_gap_envelope`):**
For any unit vector `n = (n₀, n₁, n₂, n₃) ∈ S³ ⊂ ℝ⁴` (`mod27EuclidNormSq4D n = 1`),
any spacetime point `x : ℝ × ℝ × ℝ × ℝ`, any 3D spatial hyperplane vector `y_perp`
orthogonal to `n` (`mod27S3TimeProj4D n y_perp = 0`), any isotropic mass gap `0 < m`,
and any Euclidean times `0 ≤ t₁ ≤ t₂`:
1. **Directional Mass-Square Invariance on $S^3$:**
   `(n.1 * m)^2 + (n.2.1 * m)^2 + (n.2.2.1 * m)^2 + (n.2.2.2 * m)^2 = m^2`.
2. **Continuum $S^3$ Time-Reflection Reversal, Involution, Isometry & Hyperplane Commutation:**
   `mod27S3TimeProj4D n (mod27S3TimeReflect4D n x) = -mod27S3TimeProj4D n x`,
   `mod27S3TimeReflect4D n (mod27S3TimeReflect4D n x) = x`,
   `mod27EuclidNormSq4D (mod27S3TimeReflect4D n x) = mod27EuclidNormSq4D x`, and
   `mod27S3TimeReflect4D n (mod27AddVec4D x y_perp) = mod27AddVec4D (mod27S3TimeReflect4D n x) y_perp`.
3. **Uniform Directional Decay Envelope Across $S^3$:**
   `0 < Real.exp (-m * t₂) ≤ Real.exp (-m * t₁) ≤ 1`. -/
theorem mod27_s3_unit_direction_isotropic_mass_gap_envelope
    (n x y_perp : ℝ × ℝ × ℝ × ℝ) (m t1 t2 : ℝ)
    (hn_unit : mod27EuclidNormSq4D n = 1)
    (hy_orthog : mod27S3TimeProj4D n y_perp = 0)
    (hm_pos : 0 < m) (ht1_nonneg : 0 ≤ t1) (ht_le : t1 ≤ t2) :
    (n.1 * m) ^ 2 + (n.2.1 * m) ^ 2 + (n.2.2.1 * m) ^ 2 + (n.2.2.2 * m) ^ 2 =
      m ^ 2 ∧
    (mod27S3TimeProj4D n (mod27S3TimeReflect4D n x) =
       -mod27S3TimeProj4D n x ∧
     mod27S3TimeReflect4D n (mod27S3TimeReflect4D n x) = x ∧
     mod27EuclidNormSq4D (mod27S3TimeReflect4D n x) =
       mod27EuclidNormSq4D x ∧
     mod27S3TimeReflect4D n (mod27AddVec4D x y_perp) =
       mod27AddVec4D (mod27S3TimeReflect4D n x) y_perp) ∧
    (0 < Real.exp (-m * t2) ∧
     Real.exp (-m * t2) ≤ Real.exp (-m * t1) ∧
     Real.exp (-m * t1) ≤ 1) := by
  have h_mass_iso :
      (n.1 * m) ^ 2 + (n.2.1 * m) ^ 2 + (n.2.2.1 * m) ^ 2 + (n.2.2.2 * m) ^ 2 =
        m ^ 2 := by
    calc (n.1 * m) ^ 2 + (n.2.1 * m) ^ 2 + (n.2.2.1 * m) ^ 2 + (n.2.2.2 * m) ^ 2
        = mod27EuclidNormSq4D n * m ^ 2 := by
          unfold mod27EuclidNormSq4D; ring
      _ = 1 * m ^ 2 := by rw [hn_unit]
      _ = m ^ 2 := one_mul _
  have h_rev :
      mod27S3TimeProj4D n (mod27S3TimeReflect4D n x) =
        -mod27S3TimeProj4D n x := by
    calc mod27S3TimeProj4D n (mod27S3TimeReflect4D n x)
        = mod27S3TimeProj4D n x * (1 - 2 * mod27EuclidNormSq4D n) := by
          dsimp only [mod27S3TimeProj4D, mod27S3TimeReflect4D, mod27EuclidNormSq4D]
          ring
      _ = mod27S3TimeProj4D n x * (1 - 2 * 1) := by rw [hn_unit]
      _ = -mod27S3TimeProj4D n x := by ring
  have h_invol : mod27S3TimeReflect4D n (mod27S3TimeReflect4D n x) = x := by
    have h_step : ∀ y : ℝ × ℝ × ℝ × ℝ,
        mod27S3TimeReflect4D n y =
          (y.1 - 2 * mod27S3TimeProj4D n y * n.1,
           y.2.1 - 2 * mod27S3TimeProj4D n y * n.2.1,
           y.2.2.1 - 2 * mod27S3TimeProj4D n y * n.2.2.1,
           y.2.2.2 - 2 * mod27S3TimeProj4D n y * n.2.2.2) := fun _ => rfl
    rw [h_step (mod27S3TimeReflect4D n x), h_rev, h_step x]
    rcases x with ⟨x0, x1, x2, x3⟩
    ext <;> dsimp <;> ring
  have h_isom :
      mod27EuclidNormSq4D (mod27S3TimeReflect4D n x) =
        mod27EuclidNormSq4D x := by
    calc mod27EuclidNormSq4D (mod27S3TimeReflect4D n x)
        = mod27EuclidNormSq4D x +
            4 * (mod27S3TimeProj4D n x) ^ 2 * (mod27EuclidNormSq4D n - 1) := by
          dsimp only [mod27EuclidNormSq4D, mod27S3TimeReflect4D, mod27S3TimeProj4D]
          ring
      _ = mod27EuclidNormSq4D x +
            4 * (mod27S3TimeProj4D n x) ^ 2 * (1 - 1) := by rw [hn_unit]
      _ = mod27EuclidNormSq4D x := by ring
  have h_proj_add :
      mod27S3TimeProj4D n (mod27AddVec4D x y_perp) =
        mod27S3TimeProj4D n x := by
    calc mod27S3TimeProj4D n (mod27AddVec4D x y_perp)
        = mod27S3TimeProj4D n x + mod27S3TimeProj4D n y_perp := by
          dsimp only [mod27S3TimeProj4D, mod27AddVec4D]; ring
      _ = mod27S3TimeProj4D n x + 0 := by rw [hy_orthog]
      _ = mod27S3TimeProj4D n x := by ring
  have h_comm :
      mod27S3TimeReflect4D n (mod27AddVec4D x y_perp) =
        mod27AddVec4D (mod27S3TimeReflect4D n x) y_perp := by
    have h_step : ∀ y : ℝ × ℝ × ℝ × ℝ,
        mod27S3TimeReflect4D n y =
          (y.1 - 2 * mod27S3TimeProj4D n y * n.1,
           y.2.1 - 2 * mod27S3TimeProj4D n y * n.2.1,
           y.2.2.1 - 2 * mod27S3TimeProj4D n y * n.2.2.1,
           y.2.2.2 - 2 * mod27S3TimeProj4D n y * n.2.2.2) := fun _ => rfl
    rw [h_step (mod27AddVec4D x y_perp), h_proj_add, h_step x]
    unfold mod27AddVec4D
    ext <;> dsimp <;> ring
  have h_exp_pos : 0 < Real.exp (-m * t2) := Real.exp_pos (-m * t2)
  have h_exp_mono : Real.exp (-m * t2) ≤ Real.exp (-m * t1) := by
    apply Real.exp_le_exp.mpr
    have h_mul := mul_le_mul_of_nonneg_left ht_le (le_of_lt hm_pos)
    linarith
  have h_exp_le_one : Real.exp (-m * t1) ≤ 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    have h_mul : 0 ≤ m * t1 := mul_nonneg (le_of_lt hm_pos) ht1_nonneg
    linarith
  exact ⟨h_mass_iso, ⟨h_rev, h_invol, h_isom, h_comm⟩,
    ⟨h_exp_pos, h_exp_mono, h_exp_le_one⟩⟩

/-- **Theorem 3 (`mod27_euclidean_reflection_positivity_vs_ultrahyperbolic_indefiniteness`):**
1. **Positive-Definite 4D Euclidean & `(3+1)` Single-Time Lorentzian Forms:**
   `0 ≤ mod27EuclidNormSq4D x` and `0 ≤ mod27Lorentzian3Plus1Energy u_dot k₁ k₂ k₃ m u`
   with `u_dot ^ 2 ≤ 2 * mod27Lorentzian3Plus1Energy u_dot k₁ k₂ k₃ m u`.
2. **Sign-Indefinite `(2+2)` Multi-Time Form & Zero-Energy Ghost Instability:**
   `mod27Ultrahyperbolic2Plus2Form 1 0 0 0 = 1 > 0`,
   `mod27Ultrahyperbolic2Plus2Form 0 0 1 0 = -1 < 0`,
   `mod27Ultrahyperbolic2Plus2Form t₁ t₂ t₁ t₂ = 0` for all `t₁, t₂ : ℝ`, and
   whenever `ω₂^2 = k₁^2 + k₂^2 + γ_ghost^2` (`γ_ghost ≠ 0`, `u ≠ 0`), the growing
   ghost mode `u_dot1 = γ_ghost * u` has `0 < (γ_ghost * u)^2` while carrying
   **exact zero energy** `mod27Ultrahyperbolic2Plus2Energy (γ_ghost * u) ω₂ k₁ k₂ u = 0`. -/
theorem mod27_euclidean_reflection_positivity_vs_ultrahyperbolic_indefiniteness
    (x : ℝ × ℝ × ℝ × ℝ) (t1 t2 u_dot k1 k2 k3 m u omega2 gamma_ghost : ℝ)
    (h_ghost_freq : omega2 ^ 2 = k1 ^ 2 + k2 ^ 2 + gamma_ghost ^ 2)
    (h_gamma_ne : gamma_ghost ≠ 0) (hu_ne : u ≠ 0) :
    (0 ≤ mod27EuclidNormSq4D x ∧
     0 ≤ mod27Lorentzian3Plus1Energy u_dot k1 k2 k3 m u ∧
     u_dot ^ 2 ≤ 2 * mod27Lorentzian3Plus1Energy u_dot k1 k2 k3 m u) ∧
    (mod27Ultrahyperbolic2Plus2Form 1 0 0 0 = 1 ∧
     mod27Ultrahyperbolic2Plus2Form 0 0 1 0 = -1 ∧
     mod27Ultrahyperbolic2Plus2Form t1 t2 t1 t2 = 0 ∧
     0 < (gamma_ghost * u) ^ 2 ∧
     mod27Ultrahyperbolic2Plus2Energy (gamma_ghost * u) omega2 k1 k2 u = 0) := by
  have h_euc_nonneg : 0 ≤ mod27EuclidNormSq4D x := by
    unfold mod27EuclidNormSq4D
    positivity
  have h_spatial_nonneg : 0 ≤ (k1 ^ 2 + k2 ^ 2 + k3 ^ 2 + m ^ 2) * u ^ 2 := by
    positivity
  have h_lor_nonneg : 0 ≤ mod27Lorentzian3Plus1Energy u_dot k1 k2 k3 m u := by
    unfold mod27Lorentzian3Plus1Energy
    linarith [sq_nonneg u_dot, h_spatial_nonneg]
  have h_lor_trap :
      u_dot ^ 2 ≤ 2 * mod27Lorentzian3Plus1Energy u_dot k1 k2 k3 m u := by
    unfold mod27Lorentzian3Plus1Energy
    linarith [h_spatial_nonneg]
  have h_pos_branch : mod27Ultrahyperbolic2Plus2Form 1 0 0 0 = 1 := by
    unfold mod27Ultrahyperbolic2Plus2Form; norm_num
  have h_neg_branch : mod27Ultrahyperbolic2Plus2Form 0 0 1 0 = -1 := by
    unfold mod27Ultrahyperbolic2Plus2Form; norm_num
  have h_null_branch : mod27Ultrahyperbolic2Plus2Form t1 t2 t1 t2 = 0 := by
    unfold mod27Ultrahyperbolic2Plus2Form; ring
  have h_ghost_kin : 0 < (gamma_ghost * u) ^ 2 :=
    sq_pos_of_ne_zero (mul_ne_zero h_gamma_ne hu_ne)
  have h_ghost_zero :
      mod27Ultrahyperbolic2Plus2Energy (gamma_ghost * u) omega2 k1 k2 u = 0 := by
    unfold mod27Ultrahyperbolic2Plus2Energy
    rw [h_ghost_freq]
    ring
  exact ⟨⟨h_euc_nonneg, h_lor_nonneg, h_lor_trap⟩,
    ⟨h_pos_branch, h_neg_branch, h_null_branch, h_ghost_kin, h_ghost_zero⟩⟩

/-- **Theorem 4 (`mod27_joint_euclidean_time_and_polchinski_rg_scale_contraction`):**
For any isotropic mass floor `0 < m`, Euclidean slice time `0 ≤ t`, Polchinski RG
contraction factor `0 < gamma_RG < 1`, and RG scale step `k : ℕ`:
1. The joint spacetime-time `×` RG scale-time envelope
   `mod27JointSpacetimeRGCoupling m t gamma_RG k = exp(-m * t) * gamma_RG ^ k`
   is strictly positive, bounded above by `1`, and strictly contracts at every
   RG step `k → k + 1`:
   `0 < mod27JointSpacetimeRGCoupling m t gamma_RG (k + 1) < mod27JointSpacetimeRGCoupling m t gamma_RG k ≤ 1`.
2. Under `Boch : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config`, the
   normalized `Real.exp` Radon-Nikodym density integrates to `1`, the untruncated
   two-zone projective defect bound `< 1 / 108846 < 1 / 1222` holds, and
   `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false` remains
   strictly locked. -/
theorem mod27_joint_euclidean_time_and_polchinski_rg_scale_contraction
    {Config : Type*} [MeasurableSpace Config]
    (Boch : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config)
    (m t gamma_RG : ℝ) (k : ℕ)
    (hm_pos : 0 < m) (ht_nonneg : 0 ≤ t)
    (hg_pos : 0 < gamma_RG) (hg_lt_one : gamma_RG < 1)
    (hLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false) :
    0 < mod27JointSpacetimeRGCoupling m t gamma_RG (k + 1) ∧
    mod27JointSpacetimeRGCoupling m t gamma_RG (k + 1) <
      mod27JointSpacetimeRGCoupling m t gamma_RG k ∧
    mod27JointSpacetimeRGCoupling m t gamma_RG k ≤ 1 ∧
    (∫ U, Boch.intrinsicExpRadonNikodymDensity U ∂Boch.μ) = 1 ∧
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) ∧
    (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h_exp_pos : 0 < Real.exp (-m * t) := Real.exp_pos (-m * t)
  have h_exp_le_one : Real.exp (-m * t) ≤ 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    have h_mt : 0 ≤ m * t := mul_nonneg (le_of_lt hm_pos) ht_nonneg
    linarith
  have h_gk_pos : 0 < gamma_RG ^ k := pow_pos hg_pos k
  have h_gk1_pos : 0 < gamma_RG ^ (k + 1) := pow_pos hg_pos (k + 1)
  have h_gk_le_one : gamma_RG ^ k ≤ 1 :=
    pow_le_one₀ (le_of_lt hg_pos) (le_of_lt hg_lt_one)
  have h_gk_strict : gamma_RG ^ (k + 1) < gamma_RG ^ k := by
    rw [pow_succ]
    calc gamma_RG ^ k * gamma_RG
        < gamma_RG ^ k * 1 := mul_lt_mul_of_pos_left hg_lt_one h_gk_pos
      _ = gamma_RG ^ k := mul_one _
  have h_joint_pos : 0 < mod27JointSpacetimeRGCoupling m t gamma_RG (k + 1) := by
    unfold mod27JointSpacetimeRGCoupling
    exact mul_pos h_exp_pos h_gk1_pos
  have h_joint_strict :
      mod27JointSpacetimeRGCoupling m t gamma_RG (k + 1) <
        mod27JointSpacetimeRGCoupling m t gamma_RG k := by
    unfold mod27JointSpacetimeRGCoupling
    exact mul_lt_mul_of_pos_left h_gk_strict h_exp_pos
  have h_joint_le_one :
      mod27JointSpacetimeRGCoupling m t gamma_RG k ≤ 1 := by
    unfold mod27JointSpacetimeRGCoupling
    have h1 : Real.exp (-m * t) * gamma_RG ^ k ≤ 1 * gamma_RG ^ k :=
      mul_le_mul_of_nonneg_right h_exp_le_one (le_of_lt h_gk_pos)
    linarith [h_gk_le_one]
  have h_rn :=
    (intrinsic_real_exp_radon_nikodym_bochner_normalization_and_casimir_invariance Boch 0 1).2.1
  have h_env : untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine : (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  exact ⟨h_joint_pos, h_joint_strict, h_joint_le_one, h_rn, h_env, h_nine, hLock⟩

/-- Master certificate bundling Module XXVII's 4-axis lattice transfer isotropy,
continuum $S^3$ directional Euclidean time reflections, `(+,+,+,+)` vs. `(-,-,+,+)`
signature check, and joint spacetime-RG scale contraction. -/
structure YangMillsPhysicalMechanismFourDEuclideanMultiTimeSlicingAndSO4IsotropyCert where
  fourAxisElectricPlaneCount :
    (mod27OrderedElectricPlanes4D 0).card = 6 ∧
    (mod27OrderedElectricPlanes4D 1).card = 6 ∧
    (mod27OrderedElectricPlanes4D 2).card = 6 ∧
    (mod27OrderedElectricPlanes4D 3).card = 6
  ultrahyperbolicIndefiniteSigns :
    mod27Ultrahyperbolic2Plus2Form 1 0 0 0 = 1 ∧
    mod27Ultrahyperbolic2Plus2Form 0 0 1 0 = -1
  untruncatedEnvelopeBelowThreshold :
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ)
  tier2HorizonLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Canonical `Nonempty` witness for Module XXVII. -/
theorem ym_physical_mechanism_four_d_euclidean_multi_time_slicing_and_so4_isotropy_cert_nonempty :
    Nonempty YangMillsPhysicalMechanismFourDEuclideanMultiTimeSlicingAndSO4IsotropyCert := by
  refine ⟨⟨by decide,
    by unfold mod27Ultrahyperbolic2Plus2Form; refine ⟨by norm_num, by norm_num⟩,
    ?_, ⟨rfl, rfl, rfl⟩⟩⟩
  unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
  norm_num

instance : Nonempty YangMillsPhysicalMechanismFourDEuclideanMultiTimeSlicingAndSO4IsotropyCert :=
  ym_physical_mechanism_four_d_euclidean_multi_time_slicing_and_so4_isotropy_cert_nonempty

end YangMillsBlueprint.PhysicalMechanism
