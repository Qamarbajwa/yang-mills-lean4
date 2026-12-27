import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Orthonormal
import Mathlib.LinearAlgebra.Eigenspace.Basic
import Mathlib.LinearAlgebra.Eigenspace.Triangularizable
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FunProp
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge

/-!
# Milestone F167: Exact `SU(3)` Center-Sharp Dobrushin Window (`0 ≤ β < 1/12`)
# & Banach–Neumann Resolvent Susceptibility Bridge on 4D `D₄`

Bridges the standalone `InfinityIsLightHorizon.lean` formalization directly into
`YangMillsBlueprint` without weakening `WitnessBoundSUN3Tier2HorizonLock true false false`:

1. **Exact `SU(3)` fundamental-character range & center-element sharpness (`su3_char_lower_bound_neg_half_and_sharp_diam`):**
   - Proves via unitary eigen-decomposition on `EuclideanSpace ℂ (Fin 3)` and the 1-line identity
     `‖1 + z₀ + conj(z₁)‖² = 3 + 2 Re(z₀ + z₁ + z₂) ≥ 0` that for **every** `U ∈ SU(3)`,
     `-(1 / 2) ≤ sunChar 3 U ≤ 1`.
   - Proves exact diameter `|sunChar 3 U - sunChar 3 V| ≤ 3 / 2`, explicit attainment at
     `U = 1`, `V = ω • 1` (`ω = -1/2 + i √3/2`, `ω³ = 1`), and exact triangle-holonomy
     oscillation `3` (`+1.5` at `I₃`, `-1.5` at `ω² I₃`).

2. **Sharp `D₄` single-link Dobrushin tilt (`d4_su3_sharp_single_link_dobrushin_tilt_4d`):**
   - Tightens `F164`'s per-link contraction weight from `β` to `(3 / 4) * β` using exact `SU(3)`
     diameter `3 / 2` (`|f u| ≤ (3/2)β`, `d_TV ≤ tanh(3β/4) ≤ 3β/4`), reusing `F164`'s `stepOscD4`
     and `wilsonCovD4`.

3. **Unconditional `Check 3A` uniform-in-`L` clustering on `0 ≤ β < 1 / 12` (`+33.33%` over `F164`):**
   - `d4_su3_sharp_dobrushin_check3a_one_twelfth_4d` proves uniform exponential decay with
     `m₀ = -Real.log (12 * β) > 0` quantified strictly **outside** `∀ L` (`Even L ∧ 4 ≤ L`)
     and tighter prefactor **`27 / 16`** (`= (1/4) * (3/2) * (3 * 3/2)`).
   - `d4_su3_sharp_spatial_correlator_decay_one_twelfth_4d` fuses with `F165`'s `Δt = 2` OS
     correlator `sliceCorr2mD4` yielding `0 ≤ C_L(2k) ≤ (27 / 16) * (12 * β)^(2k)`.

4. **Neumann-Resolvent Susceptibility & Cavity Blow-Up Bridge (`d4_neumann_resolvent_susceptibility_and_tail_bound_4d`):**
   - Proves the exact finite-horizon Euclidean susceptibility ceiling
     `∑ k ∈ Finset.range N, C_L(2k) ≤ (27 / 16) / (1 - (12 * β) ^ 2)` and explicit geometric tail
     `∑ k ∈ Finset.Ico M (M + N), C_L(2k) ≤ (27 / 16) * (12 * β) ^ (2 * M) / (1 - (12 * β) ^ 2)`
     uniformly for all `Even L ∧ 4 ≤ L` and `2 * (M + N - 1) ≤ L / 2`.
   - Proves exact finite-cavity blow-up laws at the Dobrushin threshold `β → (1/12)⁻`:
     `(1 - (12 * β) ^ 2)⁻¹ → +∞` and `(1 + 12 * β) / (1 - 12 * β) → +∞`.
   - Proves the constructive finite-susceptibility → first-step ratio bound:
     if `0 < C_L(0)` and `∑ k ∈ Finset.range N, C_L(2k) ≤ B` (with `2 ≤ N`), then
     `C_L(2) / C_L(0) ≤ 1 - C_L(0) / B`.

**Epistemic Lock (`Tier 1A` vs `Tier 2`):**
- All theorems below are strictly `Tier 1A` (`0 sorry`, `0` custom axioms).
- `WitnessBoundSUN3Tier2HorizonLock true false false`, `Target_FLAG2_UniformCrossoverGap` on
  `[1/12, β_max]`, and continuum `Target_FLAG3_ContinuumAndGroupGen` remain strictly **OPEN**.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge

open scoped BigOperators ENNReal Matrix ComplexConjugate
open MeasureTheory Measure Topology TopologicalSpace Set Filter
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge

/-! ## 1. Exact `SU(3)` Fundamental-Character Lower Bound (`-1/2 ≤ sunChar 3 U ≤ 1`) & Sharpness -/

private theorem sun3_toEuclideanLin_inner (U : SUNGroup 3)
    (x y : EuclideanSpace ℂ (Fin 3)) :
    inner ℂ (Matrix.toEuclideanLin U.1 x) (Matrix.toEuclideanLin U.1 y) = inner ℂ x y := by
  have hunit : star U.1 * U.1 = 1 := U.2.1.1
  have happ : ∀ v : EuclideanSpace ℂ (Fin 3),
      (Matrix.toEuclideanLin U.1 v).ofLp = U.1.mulVec v.ofLp := by
    intro v; rfl
  have hlhs : inner ℂ (Matrix.toEuclideanLin U.1 x) (Matrix.toEuclideanLin U.1 y) =
      star (U.1.mulVec x.ofLp) ⬝ᵥ (U.1.mulVec y.ofLp) := by
    simp only [EuclideanSpace.inner_eq_star_dotProduct, happ, dotProduct_comm]
  have hrhs : inner ℂ x y = star x.ofLp ⬝ᵥ y.ofLp := by
    simp only [EuclideanSpace.inner_eq_star_dotProduct, dotProduct_comm]
  rw [hlhs, hrhs]
  have hstep : star (U.1.mulVec x.ofLp) ⬝ᵥ (U.1.mulVec y.ofLp) =
      star x.ofLp ⬝ᵥ ((star U.1 * U.1).mulVec y.ofLp) := by
    rw [Matrix.star_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_vecMul]
    rw [Matrix.dotProduct_mulVec]
    rfl
  rw [hstep, hunit, Matrix.one_mulVec]

private theorem orth_invariant_of_isometry {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
    (T : E →ₗ[ℂ] E) (hiso : ∀ x y : E, inner ℂ (T x) (T y) = inner ℂ x y)
    (W : Submodule ℂ E) (hW : ∀ w ∈ W, T w ∈ W) :
    ∀ x ∈ Wᗮ, T x ∈ Wᗮ := by
  intro x hx w hw
  let Tw : W →ₗ[ℂ] W := T.restrict hW
  have hinj : Function.Injective Tw := by
    intro a b hab
    have h0 : T (a.1 - b.1) = 0 := by
      have : T a.1 = T b.1 := congrArg Subtype.val hab
      rw [map_sub, this, sub_self]
    have hnorm : inner ℂ (a.1 - b.1) (a.1 - b.1) = 0 := by
      rw [← hiso, h0, inner_zero_left]
    exact Subtype.ext (sub_eq_zero.mp (inner_self_eq_zero.mp hnorm))
  have hsurj : Function.Surjective Tw := LinearMap.injective_iff_surjective.mp hinj
  obtain ⟨⟨w', hw'⟩, hTw'⟩ := hsurj ⟨w, hw⟩
  have heq : T w' = w := congrArg Subtype.val hTw'
  rw [← heq, hiso w' x]
  exact hx w' hw'

private theorem exists_unit_eig_on_inv {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
    (T : E →ₗ[ℂ] E) (hiso : ∀ x y : E, inner ℂ (T x) (T y) = inner ℂ x y)
    (W : Submodule ℂ E) (hW : ∀ w ∈ W, T w ∈ W) (hnt : Nontrivial W) :
    ∃ (u : E) (z : ℂ), u ∈ W ∧ ‖u‖ = 1 ∧ T u = z • u ∧ ‖z‖ = 1 := by
  let _ : Nontrivial W := hnt
  let Tw : W →ₗ[ℂ] W := T.restrict hW
  obtain ⟨z, hz⟩ := Module.End.exists_eigenvalue Tw
  obtain ⟨⟨v, hvW⟩, hv_mem, hv_ne⟩ := hz.exists_hasEigenvector
  have hv_eig : T v = z • v := by
    have := Module.End.mem_eigenspace_iff.mp hv_mem
    exact congrArg Subtype.val this
  have hv_ne0 : v ≠ 0 := fun h => hv_ne (Subtype.ext h)
  have hnv_pos : 0 < ‖v‖ := norm_pos_iff.mpr hv_ne0
  let u : E := ((‖v‖⁻¹ : ℝ) : ℂ) • v
  have huW : u ∈ W := W.smul_mem _ hvW
  have hnu : ‖u‖ = 1 := by
    dsimp [u]
    rw [norm_smul, Real.norm_eq_abs, abs_inv, abs_of_pos hnv_pos,
        inv_mul_cancel₀ (ne_of_gt hnv_pos)]
  have hu_eig : T u = z • u := by
    dsimp only [u]
    rw [LinearMap.map_smul, hv_eig, smul_comm]
  have hz_norm : ‖z‖ = 1 := by
    have hnorm_eq : ‖T u‖ = ‖u‖ := by
      have h := congrArg RCLike.re (hiso u u)
      rw [inner_self_eq_norm_sq, inner_self_eq_norm_sq] at h
      nlinarith [norm_nonneg (T u), norm_nonneg u]
    rw [hu_eig, norm_smul, hnu, mul_one] at hnorm_eq
    exact hnorm_eq
  exact ⟨u, z, huW, hnu, hu_eig, hz_norm⟩

private theorem su3_eig_sum_re_ge_neg_three_halves (z₀ z₁ z₂ : ℂ)
    (h0 : ‖z₀‖ = 1) (h1 : ‖z₁‖ = 1) (h2 : ‖z₂‖ = 1) (hdet : z₀ * z₁ * z₂ = 1) :
    -(3 / 2 : ℝ) ≤ (z₀ + z₁ + z₂).re := by
  have hns : ∀ z : ℂ, ‖z‖ = 1 → z * conj z = 1 := by
    intro z hz
    have hsq : Complex.normSq z = 1 := by
      have := Complex.normSq_eq_norm_sq z; rw [hz] at this; linarith
    have : z * conj z = (Complex.normSq z : ℂ) := Complex.mul_conj z
    rw [this, hsq]; simp
  have hz01 : z₀ * z₁ = conj z₂ := by
    calc z₀ * z₁ = (z₀ * z₁) * (z₂ * conj z₂) := by rw [hns z₂ h2, mul_one]
      _ = (z₀ * z₁ * z₂) * conj z₂ := by ring
      _ = conj z₂ := by rw [hdet, one_mul]
  have hid : Complex.normSq (1 + z₀ + conj z₁) = 3 + 2 * (z₀ + z₁ + z₂).re := by
    have hprod : (1 + z₀ + conj z₁) * conj (1 + z₀ + conj z₁) =
        (Complex.normSq (1 + z₀ + conj z₁) : ℂ) := Complex.mul_conj _
    have hre := congrArg Complex.re hprod
    rw [Complex.ofReal_re] at hre
    rw [← hre]
    simp only [map_add, map_one, Complex.conj_conj]
    have hexp : (1 + z₀ + conj z₁) * (1 + conj z₀ + z₁) =
        1 + z₀ * conj z₀ + z₁ * conj z₁ + (z₀ + conj z₀) + (z₁ + conj z₁) +
        (z₀ * z₁ + conj (z₀ * z₁)) := by
      simp only [map_mul]; ring
    rw [hexp, hns z₀ h0, hns z₁ h1, hz01, Complex.conj_conj]
    simp only [Complex.add_re, Complex.one_re, Complex.conj_re]
    ring
  linarith [Complex.normSq_nonneg (1 + z₀ + conj z₁)]

private theorem omega_complex_props :
    let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
    ω * star ω = 1 ∧ ω * (ω * ω) = 1 ∧ (ω * ω).re = -(1 / 2 : ℝ) := by
  intro ω
  have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num)
  have hω_ns : ω * star ω = 1 := by
    apply Complex.ext
    · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]
      nlinarith [hsq3]
    · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]
      ring
  have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
    apply Complex.ext
    · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im]; ring
  have hω_cube : ω * (ω * ω) = 1 := by
    rw [hω2]; apply Complex.ext
    · simp only [ω, Complex.mul_re, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im, Complex.one_im]; ring
  refine ⟨hω_ns, hω_cube, ?_⟩
  rw [hω2]

/-- 1. **Exact `SU(3)` fundamental-character range & center-element sharpness:**
       For every `U ∈ SU(3)`, `-(1/2) ≤ sunChar 3 U ≤ 1` and `|sunChar 3 U - sunChar 3 V| ≤ 3 / 2`.
       Both bounds are strictly attained at the center element `ω • I₃ ∈ SU(3)`, and the exact
       triangle-holonomy oscillation `3` is attained at `V = ω • I₃`, `U₁ = I₃`, `U₂ = ω² • I₃`. -/
theorem su3_char_lower_bound_neg_half_and_sharp_diam :
    (∀ U : SUNGroup 3, -(1 / 2 : ℝ) ≤ sunChar 3 U ∧ sunChar 3 U ≤ 1) ∧
    (∀ U V : SUNGroup 3, |sunChar 3 U - sunChar 3 V| ≤ 3 / 2) ∧
    (∃ U V : SUNGroup 3, sunChar 3 U = 1 ∧ sunChar 3 V = -(1 / 2 : ℝ) ∧
      |sunChar 3 U - sunChar 3 V| = 3 / 2) ∧
    (∃ V U₁ U₂ : SUNGroup 3,
      sunChar 3 (U₁ * (1 : SUNGroup 3)) - sunChar 3 (U₁ * V) = (3 / 2 : ℝ) ∧
      sunChar 3 (U₂ * (1 : SUNGroup 3)) - sunChar 3 (U₂ * V) = -(3 / 2 : ℝ) ∧
      |(sunChar 3 U₁ - sunChar 3 (U₁ * V)) - (sunChar 3 U₂ - sunChar 3 (U₂ * V))| = 3) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 4 (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hle1 : ∀ U : SUNGroup 3, sunChar 3 U ≤ 1 := fun U => (abs_le.mp (h265.2.2.1 U).1).2
  have hge : ∀ U : SUNGroup 3, -(1 / 2 : ℝ) ≤ sunChar 3 U := by
    intro U
    let E := EuclideanSpace ℂ (Fin 3)
    let T : E →ₗ[ℂ] E := Matrix.toEuclideanLin U.1
    have hiso : ∀ x y : E, inner ℂ (T x) (T y) = inner ℂ x y := sun3_toEuclideanLin_inner U
    have hfinE : Module.finrank ℂ E = 3 := by simp [E]
    have hnt0 : Nontrivial (⊤ : Submodule ℂ E) :=
      Module.nontrivial_of_finrank_pos (by rw [finrank_top, hfinE]; norm_num)
    obtain ⟨u₀, z₀, _, hnu₀, heig₀, hnz₀⟩ :=
      exists_unit_eig_on_inv T hiso ⊤ (fun _ _ => Submodule.mem_top) hnt0
    let S₀ : Submodule ℂ E := ℂ ∙ u₀
    have hS₀_inv : ∀ w ∈ S₀, T w ∈ S₀ := by
      intro w hw; rw [Submodule.mem_span_singleton] at hw
      obtain ⟨c, rfl⟩ := hw; rw [map_smul, heig₀]
      exact Submodule.smul_mem _ _ (Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_singleton u₀)))
    let W₁ : Submodule ℂ E := S₀ᗮ
    have hW₁_inv : ∀ w ∈ W₁, T w ∈ W₁ := orth_invariant_of_isometry T hiso S₀ hS₀_inv
    have hS₀_dim : Module.finrank ℂ S₀ = 1 :=
      finrank_span_singleton (fun h => by rw [h, norm_zero] at hnu₀; norm_num at hnu₀)
    have hW₁_dim : Module.finrank ℂ W₁ = 2 := by
      have := Submodule.finrank_add_finrank_orthogonal S₀; linarith [hS₀_dim, hfinE]
    have hnt1 : Nontrivial W₁ := Module.nontrivial_of_finrank_pos (by linarith [hW₁_dim])
    obtain ⟨u₁, z₁, hu₁W, hnu₁, heig₁, hnz₁⟩ :=
      exists_unit_eig_on_inv T hiso W₁ hW₁_inv hnt1
    let S₁ : Submodule ℂ E := S₀ ⊔ (ℂ ∙ u₁)
    have hS₁_inv : ∀ w ∈ S₁, T w ∈ S₁ := by
      intro w hw; rcases Submodule.mem_sup.mp hw with ⟨a, ha, b, hb, rfl⟩
      rw [map_add]
      refine Submodule.add_mem _ (Submodule.mem_sup_left (hS₀_inv a ha)) (Submodule.mem_sup_right ?_)
      rw [Submodule.mem_span_singleton] at hb; obtain ⟨c, rfl⟩ := hb; rw [map_smul, heig₁]
      exact Submodule.smul_mem _ _ (Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_singleton u₁)))
    let W₂ : Submodule ℂ E := S₁ᗮ
    have hW₂_inv : ∀ w ∈ W₂, T w ∈ W₂ := orth_invariant_of_isometry T hiso S₁ hS₁_inv
    have h_orth01 : inner ℂ u₀ u₁ = 0 :=
      hu₁W u₀ (Submodule.subset_span (Set.mem_singleton u₀))
    have hS₁_dim : Module.finrank ℂ S₁ = 2 := by
      have hdisj : Disjoint S₀ (ℂ ∙ u₁) := by
        rw [Submodule.disjoint_def]
        intro x hx0 hx1
        rw [Submodule.mem_span_singleton] at hx1; obtain ⟨c, rfl⟩ := hx1
        have h1 : inner ℂ (c • u₁) u₁ = 0 := hu₁W (c • u₁) hx0
        have h2 : inner ℂ (c • u₁) (c • u₁) = c * inner ℂ (c • u₁) u₁ := inner_smul_right _ _ _
        rw [h1, mul_zero] at h2
        exact inner_self_eq_zero.mp h2
      have hsup := Submodule.finrank_sup_add_finrank_inf_eq S₀ (ℂ ∙ u₁)
      have hinf0 : Module.finrank ℂ (S₀ ⊓ (ℂ ∙ u₁) : Submodule ℂ E) = 0 := by
        rw [disjoint_iff.mp hdisj, finrank_bot]
      have h1d : Module.finrank ℂ (ℂ ∙ u₁) = 1 :=
        finrank_span_singleton (fun h => by rw [h, norm_zero] at hnu₁; norm_num at hnu₁)
      linarith [hsup, hinf0, hS₀_dim, h1d]
    have hW₂_dim : Module.finrank ℂ W₂ = 1 := by
      have := Submodule.finrank_add_finrank_orthogonal S₁; linarith [hS₁_dim, hfinE]
    have hnt2 : Nontrivial W₂ := Module.nontrivial_of_finrank_pos (by linarith [hW₂_dim])
    obtain ⟨u₂, z₂, hu₂W, hnu₂, heig₂, hnz₂⟩ :=
      exists_unit_eig_on_inv T hiso W₂ hW₂_inv hnt2
    have h_orth02 : inner ℂ u₀ u₂ = 0 :=
      hu₂W u₀ (Submodule.mem_sup_left (Submodule.subset_span (Set.mem_singleton u₀)))
    have h_orth12 : inner ℂ u₁ u₂ = 0 :=
      hu₂W u₁ (Submodule.mem_sup_right (Submodule.subset_span (Set.mem_singleton u₁)))
    let v : Fin 3 → E := ![u₀, u₁, u₂]
    let z : Fin 3 → ℂ := ![z₀, z₁, z₂]
    have hv_orth : Orthonormal ℂ v := by
      rw [orthonormal_iff_ite]
      intro i j
      fin_cases i <;> fin_cases j <;>
        simp only [v, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
          Matrix.cons_val, Matrix.head_cons, Matrix.tail_cons, Fin.isValue, Fin.zero_eta,
          Fin.mk_one, Fin.reduceFinMk, Fin.reduceEq, ↓reduceIte]
      · rw [inner_self_eq_norm_sq_to_K, hnu₀]; norm_num
      · exact h_orth01
      · exact h_orth02
      · rw [← inner_conj_symm, h_orth01, map_zero]
      · rw [inner_self_eq_norm_sq_to_K, hnu₁]; norm_num
      · exact h_orth12
      · rw [← inner_conj_symm, h_orth02, map_zero]
      · rw [← inner_conj_symm, h_orth12, map_zero]
      · rw [inner_self_eq_norm_sq_to_K, hnu₂]; norm_num
    let b : Module.Basis (Fin 3) ℂ E :=
      basisOfOrthonormalOfCardEqFinrank hv_orth (by simp [hfinE])
    have hb_apply : ∀ i : Fin 3, b i = v i := fun i => by
      dsimp [b]; rw [coe_basisOfOrthonormalOfCardEqFinrank]
    have hT_diag : LinearMap.toMatrix b b T = Matrix.diagonal z := by
      ext i j
      rw [LinearMap.toMatrix_apply, hb_apply j]
      have hTv : T (v j) = z j • v j := by
        fin_cases j
        · exact heig₀
        · exact heig₁
        · exact heig₂
      rw [hTv, map_smul, ← hb_apply j, b.repr_self, Finsupp.smul_apply, Finsupp.single_apply]
      by_cases h : j = i
      · subst h; simp [Matrix.diagonal_apply_eq]
      · simp [h, Ne.symm h, Matrix.diagonal_apply_ne]
    have hstd_mat : LinearMap.toMatrix (EuclideanSpace.basisFun (Fin 3) ℂ).toBasis
        (EuclideanSpace.basisFun (Fin 3) ℂ).toBasis T = U.1 := by
      dsimp only [T]
      rw [Matrix.toEuclideanLin_eq_toLin_orthonormal, LinearMap.toMatrix_toLin]
    have htr_eq : Matrix.trace U.1 = z₀ + z₁ + z₂ := by
      have h1 := LinearMap.trace_eq_matrix_trace ℂ b T
      have h2 := LinearMap.trace_eq_matrix_trace ℂ (EuclideanSpace.basisFun (Fin 3) ℂ).toBasis T
      rw [hstd_mat] at h2
      rw [← h2, h1, hT_diag, Matrix.trace_diagonal, Fin.sum_univ_three]
      simp [z]
    have hdet_eq : z₀ * z₁ * z₂ = 1 := by
      have h1 := (LinearMap.det_toMatrix b T).symm
      have h2 := (LinearMap.det_toMatrix (EuclideanSpace.basisFun (Fin 3) ℂ).toBasis T).symm
      rw [hstd_mat] at h2
      have hprod : Matrix.det (LinearMap.toMatrix b b T) = z₀ * z₁ * z₂ := by
        rw [hT_diag, Matrix.det_diagonal, Fin.prod_univ_three]
        simp only [z, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
          Matrix.head_cons, Matrix.tail_cons]
      calc z₀ * z₁ * z₂ = Matrix.det (LinearMap.toMatrix b b T) := hprod.symm
        _ = LinearMap.det T := h1.symm
        _ = Matrix.det U.1 := h2
        _ = 1 := U.2.2
    have hre_ge := su3_eig_sum_re_ge_neg_three_halves z₀ z₁ z₂ hnz₀ hnz₁ hnz₂ hdet_eq
    unfold sunChar
    have hsum_re : ∑ i : Fin 3, (U.1 i i).re = (Matrix.trace U.1).re := by
      simp [Matrix.trace, Complex.re_sum]
    rw [hsum_re, htr_eq]
    have hre3 : -(3 / 2 : ℝ) ≤ (z₀ + z₁ + z₂).re := hre_ge
    change -(1 / 2 : ℝ) ≤ (3 : ℝ)⁻¹ * (z₀ + z₁ + z₂).re
    linarith
  have hdiam : ∀ U V : SUNGroup 3, |sunChar 3 U - sunChar 3 V| ≤ 3 / 2 := by
    intro U V; rw [abs_le]; constructor <;> linarith [hge U, hle1 U, hge V, hle1 V]
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have ⟨hω_ns, hω_cube, hω2_re⟩ := omega_complex_props
  let ωG : SUNGroup 3 := ⟨ω • (1 : Matrix (Fin 3) (Fin 3) ℂ), by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff', star_smul, star_one, smul_mul_smul_comm, mul_one,
          mul_comm (star ω) ω, hω_ns, one_smul]
    · rw [Matrix.det_smul, Matrix.det_one, mul_one, Fintype.card_fin,
          show ω ^ 3 = ω * (ω * ω) by ring, hω_cube]⟩
  have hχ_one : sunChar 3 (1 : SUNGroup 3) = 1 := h265.2.1
  have hχ_ω : sunChar 3 ωG = -(1 / 2 : ℝ) := by
    unfold sunChar
    change (3 : ℝ)⁻¹ * ∑ i : Fin 3, ((ω • (1 : Matrix (Fin 3) (Fin 3) ℂ)) i i).re = -(1 / 2 : ℝ)
    simp only [Matrix.smul_apply, Matrix.one_apply_eq, smul_eq_mul, mul_one, Fin.sum_univ_three]
    dsimp [ω]; norm_num
  have hχ_ω2 : sunChar 3 (ωG * ωG) = -(1 / 2 : ℝ) := by
    unfold sunChar
    have hmul : (ωG * ωG).1 = (ω * ω) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
      change (ω • 1) * (ω • 1) = _; rw [smul_mul_smul_comm, mul_one]
    rw [hmul]
    simp only [Matrix.smul_apply, Matrix.one_apply_eq, smul_eq_mul, mul_one, Fin.sum_univ_three]
    rw [hω2_re]; norm_num
  have hωG_cube : ωG * ωG * ωG = 1 := by
    apply Subtype.ext
    change ((ω • 1) * (ω • 1)) * (ω • 1) = (1 : Matrix (Fin 3) (Fin 3) ℂ)
    rw [smul_mul_smul_comm, smul_mul_smul_comm, mul_one, mul_one, mul_assoc, hω_cube, one_smul]
  refine ⟨fun U => ⟨hge U, hle1 U⟩, hdiam, ?_, ?_⟩
  · exact ⟨1, ωG, hχ_one, hχ_ω, by rw [hχ_one, hχ_ω]; norm_num⟩
  · refine ⟨ωG, 1, ωG * ωG, ?_, ?_, ?_⟩
    · rw [mul_one, one_mul, hχ_one, hχ_ω]; norm_num
    · rw [mul_one, hωG_cube, hχ_ω2, hχ_one]; norm_num
    · rw [one_mul, hωG_cube, hχ_one, hχ_ω, hχ_ω2]; norm_num

/-! ## 2. Sharp `D₄` Single-Link Dobrushin Tilt (`α_edge = (3/4) * β`) -/

private theorem dobrushin_tilt_expect_diff_le_sharp
    {G : Type*} [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
    [Nonempty G] (μ : Measure G) [IsProbabilityMeasure μ]
    (h : G → ℝ) (hh_cont : Continuous h) (B : ℝ) (hB : 0 ≤ B)
    (hh_osc : ∀ u₁ u₂ : G, |h u₁ - h u₂| ≤ B)
    (f : G → ℝ) (hf_cont : Continuous f) (A : ℝ) (hA : 0 ≤ A)
    (hf_bd : ∀ u : G, |f u| ≤ A) :
    let p : G → ℝ := fun u => Real.exp (f u)
    let pbar : ℝ := ∫ u : G, p u ∂μ
    |(∫ u : G, h u * p u ∂μ) / pbar - ∫ u : G, h u ∂μ| ≤ B * (A / 2) := by
  intro p pbar
  have ⟨hpbar_pos, htv1, htv2⟩ := dobrushin_tv_bound_tanh_and_linear μ f hf_cont A hA hf_bd
  have htv : ∫ u : G, max 0 (p u / pbar - 1) ∂μ ≤ A / 2 := le_trans htv1 htv2
  have hp_cont : Continuous p := Real.continuous_exp.comp hf_cont
  have hp_int : Integrable p μ := hp_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hh_int : Integrable h μ := hh_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hhp_int : Integrable (fun u : G => h u * p u) μ :=
    (hh_cont.mul hp_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  obtain ⟨umax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hh_cont.continuousOn
  obtain ⟨umin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hh_cont.continuousOn
  set mid := (h umax + h umin) / 2
  have hh_mid : ∀ u : G, |h u - mid| ≤ B / 2 := fun u => by
    have h1 : h u ≤ h umax := hmax (Set.mem_univ u)
    have h2 : h umin ≤ h u := hmin (Set.mem_univ u)
    have h3 : h umax - h umin ≤ B := le_trans (le_abs_self _) (hh_osc umax umin)
    rw [abs_le]; constructor <;> (dsimp [mid]; linarith)
  have hzero : ∫ u : G, (p u / pbar - 1) ∂μ = 0 := by
    rw [integral_sub (hp_int.div_const pbar) (integrable_const 1), integral_div,
        div_self (ne_of_gt hpbar_pos)]
    simp [Measure.real, measure_univ]
  have hdiff_eq : ((∫ u : G, h u * p u ∂μ) / pbar) - ∫ u : G, h u ∂μ =
      ∫ u : G, (h u - mid) * (p u / pbar - 1) ∂μ := by
    symm
    calc ∫ u : G, (h u - mid) * (p u / pbar - 1) ∂μ
        = ∫ u : G, ((h u * p u / pbar - h u) - mid * (p u / pbar - 1)) ∂μ :=
          integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
      _ = (∫ u : G, (h u * p u / pbar - h u) ∂μ) - ∫ u : G, mid * (p u / pbar - 1) ∂μ :=
          integral_sub ((hhp_int.div_const pbar).sub hh_int)
            (((hp_int.div_const pbar).sub (integrable_const 1)).const_mul mid)
      _ = ((∫ u : G, h u * p u ∂μ) / pbar - ∫ u : G, h u ∂μ) - mid * (∫ u : G, (p u / pbar - 1) ∂μ) := by
          rw [integral_sub (hhp_int.div_const pbar) hh_int, integral_div, integral_const_mul]
      _ = (∫ u : G, h u * p u ∂μ) / pbar - ∫ u : G, h u ∂μ := by rw [hzero, mul_zero, sub_zero]
  have habs_int : ∫ u : G, |p u / pbar - 1| ∂μ = 2 * ∫ u : G, max 0 (p u / pbar - 1) ∂μ := by
    have hpt : ∀ u : G, |p u / pbar - 1| = 2 * max 0 (p u / pbar - 1) - (p u / pbar - 1) := by
      intro u; by_cases hpos : 0 ≤ p u / pbar - 1
      · rw [abs_of_nonneg hpos, max_eq_right hpos]; ring
      · rw [abs_of_neg (lt_of_not_ge hpos), max_eq_left (le_of_not_ge hpos)]; ring
    have hm_int : Integrable (fun u : G => max 0 (p u / pbar - 1)) μ :=
      (continuous_const.max ((hp_cont.div_const pbar).sub continuous_const)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    calc ∫ u : G, |p u / pbar - 1| ∂μ
        = ∫ u : G, (2 * max 0 (p u / pbar - 1) - (p u / pbar - 1)) ∂μ :=
          integral_congr_ae (Filter.Eventually.of_forall hpt)
      _ = (∫ u : G, 2 * max 0 (p u / pbar - 1) ∂μ) - ∫ u : G, (p u / pbar - 1) ∂μ :=
          integral_sub (hm_int.const_mul 2) ((hp_int.div_const pbar).sub (integrable_const 1))
      _ = 2 * ∫ u : G, max 0 (p u / pbar - 1) ∂μ := by rw [integral_const_mul, hzero, sub_zero]
  rw [hdiff_eq]
  calc |∫ u : G, (h u - mid) * (p u / pbar - 1) ∂μ|
      ≤ ∫ u : G, |(h u - mid) * (p u / pbar - 1)| ∂μ := abs_integral_le_integral_abs
    _ ≤ ∫ u : G, (B / 2) * |p u / pbar - 1| ∂μ :=
        integral_mono
          (((hh_cont.sub continuous_const).mul ((hp_cont.div_const pbar).sub continuous_const)).abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
          ((((hp_cont.div_const pbar).sub continuous_const).abs.const_mul (B / 2)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
          (fun u => by rw [abs_mul]; exact mul_le_mul_of_nonneg_right (hh_mid u) (abs_nonneg _))
    _ = (B / 2) * ∫ u : G, |p u / pbar - 1| ∂μ := integral_const_mul _ _
    _ = B * ∫ u : G, max 0 (p u / pbar - 1) ∂μ := by rw [habs_int]; ring
    _ ≤ B * (A / 2) := mul_le_mul_of_nonneg_left htv hB

private theorem updateLinkD4_cont_f167 (L : ℕ) {G : Type*} [TopologicalSpace G]
    (e : SiteD4 L × Fin 12) :
    Continuous (fun p : GaugeFieldD4 L G × G => updateLinkD4 L p.1 e p.2) :=
  continuous_pi fun e' => by
    unfold updateLinkD4; by_cases h : e' = e
    · simp only [h, ↓reduceIte]; exact continuous_snd
    · simp only [h, ↓reduceIte]; exact (continuous_apply e').comp continuous_fst

private theorem wilsonBoltzmannWeightD4_cont_f167 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) :
    Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  exact Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))

private theorem pos_integral_of_pos_cont_f167
    {G : Type*} [TopologicalSpace G] [CompactSpace G] [Nonempty G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (f : G → ℝ) (hf_c : Continuous f) (hf_pos : ∀ u, 0 < f u) :
    0 < ∫ u : G, f u ∂μ := by
  obtain ⟨um, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hf_c.continuousOn
  have hle := integral_mono (μ := μ) (f := fun _ : G => f um) (g := f)
    (integrable_const (f um))
    (hf_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    (fun u => hmin (Set.mem_univ u))
  simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
  exact lt_of_lt_of_le (hf_pos um) hle

private theorem continuous_integral_compact_param_f167
    {X G : Type*} [TopologicalSpace X] [CompactSpace X] [Nonempty X] [FirstCountableTopology X]
    [TopologicalSpace G] [CompactSpace G] [Nonempty G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (F : X × G → ℝ) (hF : Continuous F) :
    Continuous (fun x : X => ∫ u : G, F (x, u) ∂μ) := by
  obtain ⟨pm, _, hM⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hF.abs.continuousOn
  exact continuous_of_dominated (bound := fun _ : G => |F pm|)
    (fun x => (hF.comp (Continuous.prodMk continuous_const continuous_id)).aestronglyMeasurable)
    (fun x => Filter.Eventually.of_forall fun u => by rw [Real.norm_eq_abs]; exact hM (Set.mem_univ (x, u)))
    (integrable_const _)
    (Filter.Eventually.of_forall fun u => hF.comp (Continuous.prodMk continuous_id continuous_const))

private theorem condExpLinkD4_cont_f167 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H) :
    Continuous (condExpLinkD4 L hEven β e H) := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  haveI : IsProbabilityMeasure μG :=
    ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hW_c := wilsonBoltzmannWeightD4_cont_f167 L hEven β
  have hup_c := updateLinkD4_cont_f167 L (G := SUNGroup 3) e
  exact Continuous.div
    (continuous_integral_compact_param_f167 μG
      (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 =>
        H (updateLinkD4 L p.1 e p.2) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2))
      ((hH.comp hup_c).mul (hW_c.comp hup_c)))
    (continuous_integral_compact_param_f167 μG
      (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 =>
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2))
      (hW_c.comp hup_c))
    (fun x => ne_of_gt (by
      have hcx : Continuous (fun u : SUNGroup 3 =>
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L x e u)) :=
        hW_c.comp (hup_c.comp (continuous_const.prodMk continuous_id))
      exact pos_integral_of_pos_cont_f167 μG _ hcx (fun _ => Real.exp_pos _)))

private theorem triHolonomyD4_indep_of_not_mem_f167 (L : ℕ) [NeZero L] (hEven : Even L)
    (e : SiteD4 L × Fin 12) (x : SiteD4 L) (t : Fin 96)
    (hnot : edgeInTriD4 L hEven e x t = false)
    (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3))
    (heq : ∀ e' : SiteD4 L × Fin 12, e' ≠ e → ω₁ e' = ω₂ e') :
    triHolonomyD4 L hEven ω₁ x t = triHolonomyD4 L hEven ω₂ x t := by
  have hlink : ∀ (y : SiteD4 L) (k : Fin 24),
      edgeOfRootD4 L hEven y k ≠ e → linkDirD4 L hEven ω₁ y k = linkDirD4 L hEven ω₂ y k := by
    intro y k hne; unfold linkDirD4; unfold edgeOfRootD4 at hne
    by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hne ⊢
    · exact heq _ hne
    · exact congrArg Inv.inv (heq _ hne)
  unfold edgeInTriD4 at hnot
  have hnot' : e ∉ triEdgesD4 L hEven x t := of_decide_eq_false hnot
  unfold triEdgesD4 at hnot'; unfold triHolonomyD4
  cases htr : tri96 t with
  | mk a bc => cases bc with | mk b c =>
    simp only [htr, Finset.mem_insert, Finset.mem_singleton, not_or] at hnot' ⊢
    rw [hlink x a (Ne.symm hnot'.1),
        hlink (shiftSiteD4 L hEven x a) c (Ne.symm hnot'.2.1),
        hlink x b (Ne.symm hnot'.2.2)]

/-- 2. **Sharp `SU(3)` Single-Link Dobrushin Tilt (`α_edge = (3/4) * β`):**
       Replaces `F164`'s `β` coupling with `(3 / 4) * β` using exact `SU(3)` diameter `3 / 2`,
       reusing `F164`'s `stepOscD4` and preserving the exact Fubini tower property for `wilsonCovD4`. -/
theorem d4_su3_sharp_single_link_dobrushin_tilt_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ) (hβ : 0 ≤ β)
    (e : SiteD4 L × Fin 12)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H)
    (b : (SiteD4 L × Fin 12) → ℝ) (hb_nn : ∀ v, 0 ≤ b v)
    (hb : ∀ (v : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) :
    (∀ (e' : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₁) -
       condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₂)| ≤
        stepOscD4 L hEven ((3 / 4 : ℝ) * β) e b e') ∧
    (∀ (F : GaugeFieldD4 L (SUNGroup 3) → ℝ), Continuous F →
      (∀ (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
        F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂)) →
      wilsonCovD4 L hEven β F (condExpLinkD4 L hEven β e H) =
        wilsonCovD4 L hEven β F H) := by
  refine ⟨?_, (d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ e H hH b hb_nn hb).2.2⟩
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hchi_diam : ∀ W₁ W₂ : G, |sunChar 3 W₁ - sunChar 3 W₂| ≤ 3 / 2 :=
    su3_char_lower_bound_neg_half_and_sharp_diam.2.1
  have hW_c := wilsonBoltzmannWeightD4_cont_f167 L hEven β
  have hinc := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
  intro e' ω u₁ u₂
  unfold stepOscD4
  by_cases heq : e' = e
  · rw [if_pos heq, heq]
    exact le_of_eq ((d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ e H hH b hb_nn hb).1 ω u₁ u₂)
  · rw [if_neg heq]
    set ω₁ := updateLinkD4 L ω e' u₁
    set ω₂ := updateLinkD4 L ω e' u₂
    have hcomm : ∀ u : G, updateLinkD4 L ω₁ e u = updateLinkD4 L (updateLinkD4 L ω e u) e' u₁ := by
      intro u; funext z
      by_cases h1 : z = e
      · subst h1; dsimp [updateLinkD4, ω₁]; rw [if_pos rfl, if_neg (Ne.symm heq), if_pos rfl]
      · by_cases h2 : z = e'
        · subst h2; dsimp [updateLinkD4, ω₁]; rw [if_neg h1, if_pos rfl, if_pos rfl]
        · dsimp [updateLinkD4, ω₁]; rw [if_neg h1, if_neg h2, if_neg h2, if_neg h1]
    have hcomm2 : ∀ u : G, updateLinkD4 L ω₂ e u = updateLinkD4 L (updateLinkD4 L ω e u) e' u₂ := by
      intro u; funext z
      by_cases h1 : z = e
      · subst h1; dsimp [updateLinkD4, ω₂]; rw [if_pos rfl, if_neg (Ne.symm heq), if_pos rfl]
      · by_cases h2 : z = e'
        · subst h2; dsimp [updateLinkD4, ω₂]; rw [if_neg h1, if_pos rfl, if_pos rfl]
        · dsimp [updateLinkD4, ω₂]; rw [if_neg h1, if_neg h2, if_neg h2, if_neg h1]
    set S_both := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
      edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true)
    let w₂ : G → ℝ := fun u => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u)
    let f : G → ℝ := fun u =>
      β * ((1 / 3 : ℝ) * ∑ p ∈ S_both,
        (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
         sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)))
    let const_diff : ℝ :=
      β * ((1 / 3 : ℝ) * ∑ p ∈ (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
        edgeInTriD4 L hEven e p.1 p.2 = false),
        (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e 1) p.1 p.2) -
         sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2)))
    have hw₂_c : Continuous w₂ := hW_c.comp ((updateLinkD4_cont_f167 L e).comp (continuous_const.prodMk continuous_id))
    have hw₂_pos : ∀ u : G, 0 < w₂ u := fun _ => Real.exp_pos _
    have hw₂_int : Integrable w₂ μG := hw₂_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hZ₂_pos : 0 < ∫ u : G, w₂ u ∂μG := pos_integral_of_pos_cont_f167 μG w₂ hw₂_c hw₂_pos
    have hfac : ∀ u : G,
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) =
        Real.exp const_diff * Real.exp (f u) * w₂ u := by
      intro u
      rw [← Real.exp_add]
      dsimp only [w₂]
      unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4
      rw [← Real.exp_add]
      congr 1
      have hsub :
          -(β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t)))) -
          -(β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t)))) =
          const_diff + f u := by
        dsimp only [const_diff, f]
        rw [show -(β * ((1 / 3 : ℝ) * ∑ x, ∑ t, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t)))) -
            -(β * ((1 / 3 : ℝ) * ∑ x, ∑ t, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t)))) =
            β * ((1 / 3 : ℝ) * ((∑ x, ∑ t, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) -
              (∑ x, ∑ t, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t))))) by ring,
            ← mul_add, ← mul_add]
        congr 2
        have hlhs_eq :
            (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) -
            (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t))) =
            ∑ p : SiteD4 L × Fin 96,
              (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
               sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) := by
          rw [← Finset.sum_sub_distrib, Fintype.sum_prod_type]
          refine Finset.sum_congr rfl fun x _ => ?_
          rw [← Finset.sum_sub_distrib]
          exact Finset.sum_congr rfl fun t _ => by ring
        rw [hlhs_eq, Finset.sum_filter, Finset.sum_filter, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun ⟨x, t⟩ _ => ?_
        by_cases he_in : edgeInTriD4 L hEven e x t = true
        · have he_nf : ¬ edgeInTriD4 L hEven e x t = false := by simp [he_in]
          rw [if_neg he_nf, zero_add]
          by_cases he'_in : edgeInTriD4 L hEven e' x t = true
          · rw [if_pos ⟨he_in, he'_in⟩]
          · rw [if_neg (fun h => he'_in h.2)]
            have he'_f : edgeInTriD4 L hEven e' x t = false := Bool.eq_false_iff.mpr he'_in
            have hsame := triHolonomyD4_indep_of_not_mem_f167 L hEven e' x t he'_f
              (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₂ e u) fun z hz => by
                rw [hcomm u, hcomm2 u]; unfold updateLinkD4; simp [hz]
            rw [hsame, sub_self]
        · have he_f : edgeInTriD4 L hEven e x t = false := Bool.eq_false_iff.mpr he_in
          rw [if_pos he_f, if_neg (fun h => he_in h.1), add_zero]
          have h1 := triHolonomyD4_indep_of_not_mem_f167 L hEven e x t he_f
            (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₁ e 1) fun z hz => by unfold updateLinkD4; simp [hz]
          have h2 := triHolonomyD4_indep_of_not_mem_f167 L hEven e x t he_f
            (updateLinkD4 L ω₂ e u) (updateLinkD4 L ω₂ e 1) fun z hz => by unfold updateLinkD4; simp [hz]
          rw [h1, h2]
      linarith
    have hf_c : Continuous f := by
      have hlink_c : ∀ (ω₀ : GaugeFieldD4 L G) y k,
          Continuous (fun v : G => linkDirD4 L hEven (updateLinkD4 L ω₀ e v) y k) := fun ω₀ y k => by
        unfold linkDirD4
        have hup : Continuous (fun v : G => updateLinkD4 L ω₀ e v) :=
          (updateLinkD4_cont_f167 L (G := G) e).comp (continuous_const.prodMk continuous_id)
        by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
        · let idx : SiteD4 L × Fin 12 := (y, ⟨k.val, h⟩)
          have hc : Continuous (fun v : G => (updateLinkD4 L ω₀ e v) idx) :=
            (continuous_apply idx).comp hup
          exact hc
        · let idx : SiteD4 L × Fin 12 :=
            (shiftSiteD4 L hEven y k, ⟨k.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
              (by show k.val < 12 + 12; exact k.isLt)⟩)
          have hc : Continuous (fun v : G => ((updateLinkD4 L ω₀ e v) idx)⁻¹) :=
            ((continuous_apply idx).comp hup).inv
          exact hc
      refine continuous_const.mul (continuous_const.mul (continuous_finsetSum _ fun p _ => ?_))
      exact (h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c ω₁ _ _).mul (hlink_c ω₁ _ _)).mul (hlink_c ω₁ _ _).inv)).sub
            (h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c ω₂ _ _).mul (hlink_c ω₂ _ _)).mul (hlink_c ω₂ _ _).inv))
    have hf_bd_gen : ∀ (A : ℝ), (∀ u : G, |f u| ≤ A) → 0 ≤ A →
        |condExpLinkD4 L hEven β e H ω₁ - condExpLinkD4 L hEven β e H ω₂| ≤ b e' + b e * (A / 2) := by
      intro A hfA hAnn
      let h₁ : G → ℝ := fun u => H (updateLinkD4 L ω₁ e u)
      let h₂ : G → ℝ := fun u => H (updateLinkD4 L ω₂ e u)
      have hh₁_c : Continuous h₁ := hH.comp ((updateLinkD4_cont_f167 L e).comp (continuous_const.prodMk continuous_id))
      have hh₂_c : Continuous h₂ := hH.comp ((updateLinkD4_cont_f167 L e).comp (continuous_const.prodMk continuous_id))
      let Z₂ := ∫ u : G, w₂ u ∂μG
      let ρ₂ : G → ℝ≥0∞ := fun u => ENNReal.ofReal (w₂ u / Z₂)
      let ν : Measure G := μG.withDensity ρ₂
      haveI : IsProbabilityMeasure ν := by
        refine ⟨?_⟩
        rw [withDensity_apply _ MeasurableSet.univ, setLIntegral_univ]
        rw [← ofReal_integral_eq_lintegral_ofReal (hw₂_int.div_const Z₂)
          (Filter.Eventually.of_forall fun u => div_nonneg (le_of_lt (hw₂_pos u)) (le_of_lt hZ₂_pos))]
        rw [integral_div, div_self (ne_of_gt hZ₂_pos), ENNReal.ofReal_one]
      have hν_int : ∀ (φ : G → ℝ), Continuous φ →
          ∫ u : G, φ u ∂ν = (∫ u : G, φ u * w₂ u ∂μG) / Z₂ := by
        intro φ _
        rw [integral_withDensity_eq_integral_toReal_smul
          ((hw₂_c.div_const Z₂).measurable.ennreal_ofReal)
          (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
        calc ∫ u : G, (ρ₂ u).toReal • φ u ∂μG
            = ∫ u : G, φ u * w₂ u / Z₂ ∂μG := integral_congr_ae (Filter.Eventually.of_forall fun u => by
                change (ENNReal.ofReal (w₂ u / Z₂)).toReal * φ u = φ u * w₂ u / Z₂
                rw [ENNReal.toReal_ofReal (div_nonneg (le_of_lt (hw₂_pos u)) (le_of_lt hZ₂_pos))]; ring)
          _ = (∫ u : G, φ u * w₂ u ∂μG) / Z₂ := integral_div Z₂ _
      have hlhs1 : condExpLinkD4 L hEven β e H ω₁ =
          (∫ u : G, h₁ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν) := by
        have hnum_eq :
            (∫ u : G, H (updateLinkD4 L ω₁ e u) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
            Real.exp const_diff * ∫ u : G, (h₁ u * Real.exp (f u)) * w₂ u ∂μG := by
          rw [← integral_const_mul]
          refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
          have hf := hfac u; dsimp [h₁] at hf ⊢; rw [hf]; ring
        have hden_eq :
            (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
            Real.exp const_diff * ∫ u : G, Real.exp (f u) * w₂ u ∂μG := by
          rw [← integral_const_mul]
          refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
          have hf := hfac u; dsimp at hf ⊢; rw [hf]; ring
        change (∫ u : G, H (updateLinkD4 L ω₁ e u) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) /
          (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) = _
        rw [hnum_eq, hden_eq, mul_div_mul_left _ _ (ne_of_gt (Real.exp_pos const_diff)),
            hν_int (fun u => h₁ u * Real.exp (f u)) (hh₁_c.mul (Real.continuous_exp.comp hf_c)),
            hν_int (fun u => Real.exp (f u)) (Real.continuous_exp.comp hf_c),
            div_div_div_cancel_right₀ (ne_of_gt hZ₂_pos)]
      have hterm1 : |condExpLinkD4 L hEven β e H ω₁ -
          (∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν)| ≤ b e' := by
        rw [hlhs1]
        have hp_pos : 0 < ∫ u : G, Real.exp (f u) ∂ν :=
          (dobrushin_tv_bound_tanh_and_linear ν f hf_c A hAnn hfA).1
        rw [← sub_div, abs_div, abs_of_pos hp_pos, div_le_iff₀ hp_pos,
            ← integral_sub
              (f := fun u : G => h₁ u * Real.exp (f u))
              (g := fun u : G => h₂ u * Real.exp (f u))
              ((hh₁_c.mul (Real.continuous_exp.comp hf_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              ((hh₂_c.mul (Real.continuous_exp.comp hf_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
        calc |∫ u : G, (h₁ u * Real.exp (f u) - h₂ u * Real.exp (f u)) ∂ν|
            ≤ ∫ u : G, |h₁ u * Real.exp (f u) - h₂ u * Real.exp (f u)| ∂ν := abs_integral_le_integral_abs
          _ ≤ ∫ u : G, b e' * Real.exp (f u) ∂ν :=
              integral_mono
                (((hh₁_c.mul (Real.continuous_exp.comp hf_c)).sub (hh₂_c.mul (Real.continuous_exp.comp hf_c))).abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (((Real.continuous_exp.comp hf_c).const_mul (b e')).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (fun u => by
                  rw [show h₁ u * Real.exp (f u) - h₂ u * Real.exp (f u) = (h₁ u - h₂ u) * Real.exp (f u) by ring,
                      abs_mul, abs_of_pos (Real.exp_pos _)]
                  refine mul_le_mul_of_nonneg_right ?_ (le_of_lt (Real.exp_pos _))
                  dsimp [h₁, h₂]; rw [hcomm u, hcomm2 u]; exact hb e' (updateLinkD4 L ω e u) u₁ u₂)
          _ = b e' * ∫ u : G, Real.exp (f u) ∂ν := integral_const_mul _ _
      have hterm2 : |(∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν) -
          condExpLinkD4 L hEven β e H ω₂| ≤ b e * (A / 2) := by
        have h2eq : condExpLinkD4 L hEven β e H ω₂ = ∫ u : G, h₂ u ∂ν := by
          unfold condExpLinkD4; exact (hν_int h₂ hh₂_c).symm
        rw [h2eq]
        exact dobrushin_tilt_expect_diff_le_sharp ν h₂ hh₂_c (b e) (hb_nn e) (fun v₁ v₂ => hb e ω₂ v₁ v₂) f hf_c A hAnn hfA
      calc |condExpLinkD4 L hEven β e H ω₁ - condExpLinkD4 L hEven β e H ω₂|
          = |(condExpLinkD4 L hEven β e H ω₁ - (∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν)) +
             ((∫ u : G, h₂ u * Real.exp (f u) ∂ν) / (∫ u : G, Real.exp (f u) ∂ν) - condExpLinkD4 L hEven β e H ω₂)| := by ring_nf
        _ ≤ _ := abs_add_le _ _
        _ ≤ b e' + b e * (A / 2) := add_le_add hterm1 hterm2
    by_cases hnbr : e' ∈ nbrLinks16D4 L hEven e
    · rw [if_pos hnbr]
      have hf32b : ∀ u : G, |f u| ≤ (3 / 2 : ℝ) * β := by
        intro u; dsimp [f]
        rw [abs_mul, abs_of_nonneg hβ, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 3)]
        have hsc : S_both.card ≤ 3 := hinc.2.2.2.2.2.2 e' heq
        have hsb : |∑ p ∈ S_both, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
            sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))| ≤ (9 / 2 : ℝ) := by
          calc _ ≤ ∑ p ∈ S_both, |sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                    sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)| :=
                  Finset.abs_sum_le_sum_abs _ _
            _ ≤ ∑ _p ∈ S_both, (3 / 2 : ℝ) := Finset.sum_le_sum fun _ _ => hchi_diam _ _
            _ = (S_both.card : ℝ) * (3 / 2 : ℝ) := by simp
            _ ≤ 3 * (3 / 2 : ℝ) := mul_le_mul_of_nonneg_right (by exact_mod_cast hsc) (by norm_num)
            _ = 9 / 2 := by norm_num
        nlinarith
      have := hf_bd_gen ((3 / 2 : ℝ) * β) hf32b (by linarith)
      linarith
    · rw [if_neg hnbr]
      have hf0 : ∀ u : G, |f u| ≤ 0 := by
        intro u; dsimp [f]
        have hempty : S_both = ∅ := by
          rw [Finset.eq_empty_iff_forall_notMem]
          intro ⟨x, t⟩ hp
          simp only [S_both, Finset.mem_filter, Finset.mem_univ, true_and] at hp
          exact hnbr (hinc.2.2.2.2.2.1 x t e' hp.1 hp.2 heq)
        rw [hempty]; simp
      have := hf_bd_gen 0 hf0 (le_refl 0)
      linarith

/-! ## 3. Torus Time Distance Helpers & Sharp `0 ≤ β < 1 / 12` Uniform Clustering -/

private theorem torusTimeDist_self_f167 (L a : ℕ) : torusTimeDist L a a = 0 := by
  unfold torusTimeDist; rw [Nat.add_sub_cancel_left, Nat.mod_self, min_self]

private theorem torusTimeDist_sym_f167 (L a b : ℕ) :
    torusTimeDist L a b = torusTimeDist L b a := min_comm _ _

private theorem stepCoordD4_int_f167 (L : ℕ) [NeZero L] (i : Fin L) (δ : ℤ) :
    ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) :=
  Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt (Int.natCast_pos.mpr (NeZero.pos L))))

private theorem stepCoordD4_add_f167 (L : ℕ) [NeZero L] (i : Fin L) (δ₁ δ₂ : ℤ) :
    stepCoordD4 L (stepCoordD4 L i δ₁) δ₂ = stepCoordD4 L i (δ₁ + δ₂) := by
  ext; apply Int.ofNat.inj
  change ((stepCoordD4 L (stepCoordD4 L i δ₁) δ₂).val : ℤ) = ((stepCoordD4 L i (δ₁ + δ₂)).val : ℤ)
  rw [stepCoordD4_int_f167, stepCoordD4_int_f167, stepCoordD4_int_f167,
      Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc]

private theorem shiftSiteD4_add_f167 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k₁ k₂ k₃ : Fin 24)
    (h : ∀ μ : Fin 4, rootD4 k₁ μ + rootD4 k₂ μ = rootD4 k₃ μ) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₁) k₂ = shiftSiteD4 L hEven x k₃ := by
  apply Subtype.ext; dsimp [shiftSiteD4]
  rw [stepCoordD4_add_f167, stepCoordD4_add_f167, stepCoordD4_add_f167, stepCoordD4_add_f167,
      h 0, h 1, h 2, h 3]

private theorem torusTimeDist_shift_le_one_f167 (L : ℕ) [NeZero L] (hEven : Even L)
    (u : SiteD4 L) (k : Fin 24) :
    torusTimeDist L (shiftSiteD4 L hEven u k).1.1.val u.1.1.val ≤ 1 := by
  have hb : -1 ≤ rootD4 k 0 ∧ rootD4 k 0 ≤ 1 := by revert k; decide
  have hstep := stepCoordD4_int_f167 L u.1.1 (rootD4 k 0)
  have hroot : rootD4 k 0 = -1 ∨ rootD4 k 0 = 0 ∨ rootD4 k 0 = 1 := by
    by_cases hm : rootD4 k 0 = -1
    · exact Or.inl hm
    · by_cases hz : rootD4 k 0 = 0
      · exact Or.inr (Or.inl hz)
      · exact Or.inr (Or.inr (le_antisymm hb.2 (Int.add_one_le_iff.mpr
          (lt_of_le_of_ne (Int.add_one_le_iff.mpr (lt_of_le_of_ne hb.1 (Ne.symm hm))) (Ne.symm hz)))))
  unfold torusTimeDist
  rcases hroot with hr | hr | hr
  · by_cases hz : u.1.1.val = 0
    · have hv : (shiftSiteD4 L hEven u k).1.1.val = L - 1 := by
        have hL1 : (1 : ℤ) ≤ (L : ℤ) := by exact_mod_cast NeZero.pos L
        have hcast : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (L : ℤ) - 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hz, hr]; simp only [Int.natCast_zero, zero_add]
          rw [show (-1 : ℤ) = ((L : ℤ) - 1) + (L : ℤ) * (-1) by ring,
              Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)]
        apply Int.ofNat.inj
        change ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = ((L - 1 : ℕ) : ℤ)
        rw [hcast, Int.ofNat_sub (NeZero.pos L)]; rfl
      refine le_trans (min_le_right _ _) ?_
      rw [hz, hv, zero_add, Nat.sub_sub_self (NeZero.pos L)]; exact Nat.mod_le 1 L
    · have hpos : 1 ≤ u.1.1.val := Nat.pos_of_ne_zero hz
      have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val - 1 := by
        have hcast : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) - 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, show (u.1.1.val : ℤ) + -1 = (u.1.1.val : ℤ) - 1 by ring,
              Int.emod_eq_of_lt (by have : (1 : ℤ) ≤ (u.1.1.val : ℤ) := Int.ofNat_le.mpr hpos; linarith)
                (by have : (u.1.1.val : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr u.1.1.isLt; linarith)]
        apply Int.ofNat.inj
        change ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = ((u.1.1.val - 1 : ℕ) : ℤ)
        rw [hcast, Int.ofNat_sub hpos]; rfl
      refine le_trans (min_le_right _ _) ?_
      rw [hv, show u.1.1.val + L - (u.1.1.val - 1) = 1 + L by
        calc u.1.1.val + L - (u.1.1.val - 1) = (u.1.1.val - (u.1.1.val - 1)) + L := by
              rw [Nat.sub_add_comm (Nat.sub_le u.1.1.val 1)]
          _ = 1 + L := by rw [Nat.sub_sub_self hpos], Nat.add_mod_right]
      exact Nat.mod_le 1 L
  · have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val := by
      have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) := by
        change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
        rw [hstep, hr, add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr u.1.1.isLt)]
      exact_mod_cast this
    rw [hv, Nat.add_sub_cancel_left, Nat.mod_self]; simp
  · by_cases hlast : u.1.1.val + 1 = L
    · have hv : (shiftSiteD4 L hEven u k).1.1.val = 0 := by
        have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = 0 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, show (u.1.1.val : ℤ) + 1 = (L : ℤ) by exact_mod_cast hlast, Int.emod_self]
        exact_mod_cast this
      refine le_trans (min_le_left _ _) ?_
      rw [hv, zero_add, show L - u.1.1.val = 1 by
        calc L - u.1.1.val = (u.1.1.val + 1) - u.1.1.val := by rw [hlast]
          _ = 1 := Nat.add_sub_cancel_left _ _]
      exact Nat.mod_le 1 L
    · have hlt : u.1.1.val + 1 < L := lt_of_le_of_ne (Nat.succ_le_of_lt u.1.1.isLt) hlast
      have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val + 1 := by
        have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) + 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, Int.emod_eq_of_lt (by linarith) (by exact_mod_cast hlt)]
        exact_mod_cast this
      refine le_trans (min_le_left _ _) ?_
      rw [hv, show u.1.1.val + 1 + L - u.1.1.val = 1 + L by
        calc u.1.1.val + 1 + L - u.1.1.val = u.1.1.val + (1 + L) - u.1.1.val := by rw [Nat.add_assoc]
          _ = 1 + L := Nat.add_sub_cancel_left _ _, Nat.add_mod_right]
      exact Nat.mod_le 1 L

private theorem torusTimeDist_tri_f167 (L : ℕ) [NeZero L] (a b c : ℕ) (ha : a < L) (hb : b < L) (hc : c < L) :
    torusTimeDist L a c ≤ torusTimeDist L a b + torusTimeDist L b c := by
  have hmod : ∀ x y z : ℕ, x < L → y < L → z < L →
      (x + L - z) % L ≤ (x + L - y) % L + (y + L - z) % L := by
    intro x y z hx hy hz
    have hsum : ((x + L - y) % L + (y + L - z) % L) % L = (x + L - z) % L := by
      rw [← Nat.add_mod]
      have heq : (x + L - y) + (y + L - z) = (x + L - z) + L := by
        zify [show y ≤ x + L by linarith, show z ≤ y + L by linarith, show z ≤ x + L by linarith]; ring
      rw [heq, Nat.add_mod_right]
    rw [← hsum]; exact Nat.mod_le _ L
  have hneg : ∀ x y : ℕ, x < L → y < L →
      (y + L - x) % L = if (x + L - y) % L = 0 then 0 else L - (x + L - y) % L := by
    intro x y hx hy
    have hsum : ((x + L - y) % L + (y + L - x) % L) % L = 0 := by
      rw [← Nat.add_mod]
      have heq : (x + L - y) + (y + L - x) = L + L := by
        zify [show y ≤ x + L by linarith, show x ≤ y + L by linarith]; ring
      rw [heq, Nat.add_mod_right, Nat.mod_self]
    have h1 := Nat.mod_lt (x + L - y) (NeZero.pos L)
    have h2 := Nat.mod_lt (y + L - x) (NeZero.pos L)
    by_cases hz : (x + L - y) % L = 0
    · rw [if_pos hz]; rw [hz, zero_add, Nat.mod_eq_of_lt h2] at hsum; exact hsum
    · rw [if_neg hz]
      have hp1 : 0 < (x + L - y) % L := Nat.pos_of_ne_zero hz
      have hp2 : 0 < (y + L - x) % L := by
        by_contra h0; have hz2 : (y + L - x) % L = 0 := Nat.eq_zero_of_not_pos h0
        rw [hz2, add_zero, Nat.mod_eq_of_lt h1] at hsum; exact hz hsum
      by_cases heqL : (x + L - y) % L + (y + L - x) % L = L
      · exact Nat.eq_sub_of_add_eq' heqL
      · exfalso
        by_cases hlt : (x + L - y) % L + (y + L - x) % L < L
        · rw [Nat.mod_eq_of_lt hlt] at hsum; linarith
        · have hgt : L < (x + L - y) % L + (y + L - x) % L :=
            lt_of_le_of_ne (Nat.le_of_not_lt hlt) (Ne.symm heqL)
          have heq' : (x + L - y) % L + (y + L - x) % L =
              ((x + L - y) % L + (y + L - x) % L - L) + L := (Nat.sub_add_cancel (le_of_lt hgt)).symm
          rw [heq', Nat.add_mod_right, Nat.mod_eq_of_lt (by linarith)] at hsum; linarith
  have hdiff_mod : ∀ u v w : ℕ, u < L → v < L → w < L →
      (((u + L - w) % L : ℕ) : ℤ) = ((((u + L - v) % L : ℕ) : ℤ) - (((w + L - v) % L : ℕ) : ℤ)) % (L : ℤ) := by
    intro u v w hu hv hw
    have hsum : (((u + L - v) % L + (v + L - w) % L) % L) = (u + L - w) % L := by
      rw [← Nat.add_mod]
      have heq : (u + L - v) + (v + L - w) = (u + L - w) + L := by
        zify [show v ≤ u + L by linarith, show w ≤ v + L by linarith, show w ≤ u + L by linarith]; ring
      rw [heq, Nat.add_mod_right]
    have hs1 : ((((u + L - v) % L : ℕ) : ℤ) + (((v + L - w) % L : ℕ) : ℤ)) % (L : ℤ) =
        (((u + L - w) % L : ℕ) : ℤ) := by
      simpa only [Int.natCast_emod, Int.natCast_add] using congrArg (fun n : ℕ => (n : ℤ)) hsum
    have hwv_lt := Nat.mod_lt (w + L - v) (NeZero.pos L)
    have hrel : ((((u + L - v) % L : ℕ) : ℤ) - (((w + L - v) % L : ℕ) : ℤ)) % (L : ℤ) =
        ((((u + L - v) % L : ℕ) : ℤ) + (((v + L - w) % L : ℕ) : ℤ)) % (L : ℤ) := by
      rw [hneg w v hw hv]; split_ifs with hz
      · simp [hz]
      · rw [Int.ofNat_sub (le_of_lt hwv_lt)]
        rw [show (((u + L - v) % L : ℕ) : ℤ) + ((L : ℤ) - (((w + L - v) % L : ℕ) : ℤ)) =
            ((((u + L - v) % L : ℕ) : ℤ) - (((w + L - v) % L : ℕ) : ℤ)) + (L : ℤ) * 1 by ring,
            Int.add_mul_emod_self_left]
    exact (hrel.trans hs1).symm
  unfold torusTimeDist
  by_cases hab : (a + L - b) % L ≤ (b + L - a) % L <;>
  by_cases hbc : (b + L - c) % L ≤ (c + L - b) % L
  · rw [min_eq_left hab, min_eq_left hbc]; exact le_trans (min_le_left _ _) (hmod a b c ha hb hc)
  · rw [min_eq_left hab, min_eq_right (le_of_not_ge hbc)]
    have hdm := hdiff_mod a b c ha hb hc
    have hcl := Nat.mod_lt (a + L - c) (NeZero.pos L)
    have hal := Nat.mod_lt (a + L - b) (NeZero.pos L)
    have hcl' := Nat.mod_lt (c + L - b) (NeZero.pos L)
    by_cases hge : (c + L - b) % L ≤ (a + L - b) % L
    · have hsub_eq : (((a + L - b) % L : ℕ) : ℤ) - (((c + L - b) % L : ℕ) : ℤ) =
          (((a + L - c) % L : ℕ) : ℤ) := by
        rw [hdm, Int.emod_eq_of_lt (by have := Int.ofNat_le.mpr hge; linarith)
              (by have := Int.ofNat_lt.mpr hal; have := Int.natCast_nonneg ((c + L - b) % L); linarith)]
      exact le_trans (min_le_left _ _) (Int.ofNat_le.mp (by rw [Int.natCast_add]; linarith))
    · have hlt_z : (((a + L - b) % L : ℕ) : ℤ) < (((c + L - b) % L : ℕ) : ℤ) := Int.ofNat_lt.mpr (lt_of_not_ge hge)
      have hsub_eq : (((a + L - c) % L : ℕ) : ℤ) =
          (L : ℤ) + (((a + L - b) % L : ℕ) : ℤ) - (((c + L - b) % L : ℕ) : ℤ) := by
        rw [hdm, show (((a + L - b) % L : ℕ) : ℤ) - (((c + L - b) % L : ℕ) : ℤ) =
            ((L : ℤ) + (((a + L - b) % L : ℕ) : ℤ) - (((c + L - b) % L : ℕ) : ℤ)) + (L : ℤ) * (-1) by ring,
            Int.add_mul_emod_self_left,
            Int.emod_eq_of_lt (by have := Int.ofNat_lt.mpr hcl'; have := Int.natCast_nonneg ((a + L - b) % L); linarith)
              (by linarith)]
      have hnz : (a + L - c) % L ≠ 0 := by
        intro hz; have hz' : (((a + L - c) % L : ℕ) : ℤ) = 0 := by simp [hz]
        rw [hz'] at hsub_eq; linarith [Int.ofNat_lt.mpr hcl']
      refine le_trans (min_le_right _ _) ?_
      rw [hneg a c ha hc, if_neg hnz]
      exact Int.ofNat_le.mp (by rw [Int.natCast_add, Int.ofNat_sub (le_of_lt hcl)]; linarith)
  · rw [min_eq_right (le_of_not_ge hab), min_eq_left hbc]
    have hdm := hdiff_mod c b a hc hb ha
    have hcl := Nat.mod_lt (c + L - a) (NeZero.pos L)
    have hal := Nat.mod_lt (b + L - a) (NeZero.pos L)
    have hcl' := Nat.mod_lt (b + L - c) (NeZero.pos L)
    have hdm' : (((c + L - a) % L : ℕ) : ℤ) = ((((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ)) % (L : ℤ) := by
      have hpair : ∀ x y : ℕ, x < L → y < L →
          ((((x + L - y) % L : ℕ) : ℤ) + (((y + L - x) % L : ℕ) : ℤ)) % (L : ℤ) = 0 := by
        intro x y hx hy; rw [hneg x y hx hy]; split_ifs with hz
        · simp [hz]
        · rw [Int.ofNat_sub (le_of_lt (Nat.mod_lt _ (NeZero.pos L))),
              show (((x + L - y) % L : ℕ) : ℤ) + ((L : ℤ) - (((x + L - y) % L : ℕ) : ℤ)) = (L : ℤ) by ring,
              Int.emod_self]
      rw [hdm, Int.emod_eq_emod_iff_emod_sub_eq_zero,
          show (((c + L - b) % L : ℕ) : ℤ) - (((a + L - b) % L : ℕ) : ℤ) -
              ((((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ)) =
            ((((c + L - b) % L : ℕ) : ℤ) + (((b + L - c) % L : ℕ) : ℤ)) -
              ((((a + L - b) % L : ℕ) : ℤ) + (((b + L - a) % L : ℕ) : ℤ)) by ring,
          Int.sub_emod, hpair c b hc hb, hpair a b ha hb, sub_self, Int.zero_emod]
    by_cases hge : (b + L - c) % L ≤ (b + L - a) % L
    · have hsub_eq : (((c + L - a) % L : ℕ) : ℤ) =
          (((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ) := by
        rw [hdm', Int.emod_eq_of_lt (by have := Int.ofNat_le.mpr hge; linarith)
              (by have := Int.ofNat_lt.mpr hal; have := Int.natCast_nonneg ((b + L - c) % L); linarith)]
      exact le_trans (min_le_right _ _) (Int.ofNat_le.mp (by rw [Int.natCast_add]; linarith))
    · have hlt_z : (((b + L - a) % L : ℕ) : ℤ) < (((b + L - c) % L : ℕ) : ℤ) := Int.ofNat_lt.mpr (lt_of_not_ge hge)
      have hsub_eq : (((c + L - a) % L : ℕ) : ℤ) =
          (L : ℤ) + (((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ) := by
        rw [hdm', show (((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ) =
            ((L : ℤ) + (((b + L - a) % L : ℕ) : ℤ) - (((b + L - c) % L : ℕ) : ℤ)) + (L : ℤ) * (-1) by ring,
            Int.add_mul_emod_self_left,
            Int.emod_eq_of_lt (by have := Int.ofNat_lt.mpr hcl'; have := Int.natCast_nonneg ((b + L - a) % L); linarith)
              (by linarith)]
      have hnz : (c + L - a) % L ≠ 0 := by
        intro hz; have hz' : (((c + L - a) % L : ℕ) : ℤ) = 0 := by simp [hz]
        rw [hz'] at hsub_eq; linarith [Int.ofNat_lt.mpr hcl']
      refine le_trans (min_le_left _ _) ?_
      rw [hneg c a hc ha, if_neg hnz]
      exact Int.ofNat_le.mp (by rw [Int.natCast_add, Int.ofNat_sub (le_of_lt hcl)]; linarith)
  · rw [min_eq_right (le_of_not_ge hab), min_eq_right (le_of_not_ge hbc)]
    exact le_trans (min_le_right _ _) (by linarith [hmod c b a hc hb ha])

private theorem nbrLinks16D4_time_dist_step_f167 (L : ℕ) [NeZero L] (hEven : Even L)
    (e e' : SiteD4 L × Fin 12) (he : e' ∈ nbrLinks16D4 L hEven e) (t₀ : ℕ) (ht₀ : t₀ < L) :
    torusTimeDist L e'.1.1.1.val t₀ ≤ torusTimeDist L e.1.1.1.val t₀ + 1 := by
  have hspec : ∀ (d : Fin 12) (p : Fin 24 × Fin 24), p ∈ thirdPairsOfDir d →
      ∀ μ : Fin 4, rootD4 ⟨d.val, lt_trans d.isLt (by decide)⟩ μ + rootD4 p.2 μ = rootD4 p.1 μ := by
    decide
  unfold nbrLinks16D4 at he
  rw [List.mem_flatMap] at he
  obtain ⟨p, hp, hmem⟩ := he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
  rcases hmem with rfl | rfl
  · have hstep : torusTimeDist L (edgeOfRootD4 L hEven e.1 p.1).1.1.1.val e.1.1.1.val ≤ 1 := by
      unfold edgeOfRootD4; by_cases h : p.1.val < 12
      · rw [dif_pos h, torusTimeDist_self_f167]; exact Nat.zero_le 1
      · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f167 L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri_f167 L _ e.1.1.1.val t₀
      (edgeOfRootD4 L hEven e.1 p.1).1.1.1.isLt e.1.1.1.isLt ht₀) (by linarith)
  · have hstep : torusTimeDist L
        (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.val
        e.1.1.1.val ≤ 1 := by
      unfold edgeOfRootD4; by_cases h : p.2.val < 12
      · rw [dif_pos h]; exact torusTimeDist_shift_le_one_f167 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩
      · rw [dif_neg h]; dsimp
        rw [shiftSiteD4_add_f167 L hEven e.1 _ p.2 p.1 (hspec e.2 p hp)]
        exact torusTimeDist_shift_le_one_f167 L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri_f167 L _ e.1.1.1.val t₀
      (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.isLt
      e.1.1.1.isLt ht₀) (by linarith)

private theorem diff_le_sum_osc_f167 (L : ℕ) {G : Type*}
    (H : GaugeFieldD4 L G → ℝ) (b : (SiteD4 L × Fin 12) → ℝ)
    (hb : ∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) :
    ∀ (ls : List (SiteD4 L × Fin 12)) (ω₁ ω₂ : GaugeFieldD4 L G),
      (∀ e, e ∉ ls → ω₁ e = ω₂ e) →
      |H ω₁ - H ω₂| ≤ (ls.map b).sum := by
  intro ls; induction ls with
  | nil => intro ω₁ ω₂ h; have : ω₁ = ω₂ := funext fun e => h e (by simp); simp [this]
  | cons e rest ih =>
    intro ω₁ ω₂ h
    let ωmid := updateLinkD4 L ω₁ e (ω₂ e)
    have h1 : |H ω₁ - H ωmid| ≤ b e := by
      have : ω₁ = updateLinkD4 L ω₁ e (ω₁ e) := by funext z; unfold updateLinkD4; by_cases hz : z = e <;> simp [hz]
      calc |H ω₁ - H ωmid| = |H (updateLinkD4 L ω₁ e (ω₁ e)) - H (updateLinkD4 L ω₁ e (ω₂ e))| := by rw [← this]
        _ ≤ b e := hb e ω₁ (ω₁ e) (ω₂ e)
    have h2 : |H ωmid - H ω₂| ≤ (rest.map b).sum := ih ωmid ω₂ fun z hz => by
      dsimp [ωmid]; unfold updateLinkD4
      by_cases he : z = e
      · rw [if_pos he, he]
      · rw [if_neg he]; exact h z (by simp [he, hz])
    simp only [List.map_cons, List.sum_cons]
    calc |H ω₁ - H ω₂| = |(H ω₁ - H ωmid) + (H ωmid - H ω₂)| := by ring_nf
      _ ≤ |H ω₁ - H ωmid| + |H ωmid - H ω₂| := abs_add_le _ _
      _ ≤ b e + (rest.map b).sum := add_le_add h1 h2

private theorem abs_cov_le_quarter_osc_of_pos_exp_f167 {α : Type*}
    (P : (α → ℝ) → Prop) (E : (α → ℝ) → ℝ)
    (hP_const : ∀ c, P (fun _ => c))
    (hP_add : ∀ {f g}, P f → P g → P (fun x => f x + g x))
    (hP_sub : ∀ {f g}, P f → P g → P (fun x => f x - g x))
    (hP_mul : ∀ {f g}, P f → P g → P (fun x => f x * g x))
    (hP_smul : ∀ c {f}, P f → P (fun x => c * f x))
    (hE_one : E (fun _ => 1) = 1)
    (hE_add : ∀ {f g}, P f → P g → E (fun x => f x + g x) = E f + E g)
    (hE_smul : ∀ c {f}, P f → E (fun x => c * f x) = c * E f)
    (hE_nonneg : ∀ {f}, P f → (∀ x, 0 ≤ f x) → 0 ≤ E f)
    (F H : α → ℝ) (hF : P F) (hH : P H)
    (cF cH BF BH : ℝ) (hBF : 0 ≤ BF) (hBH : 0 ≤ BH)
    (hcF : ∀ x, |F x - cF| ≤ BF / 2) (hcH : ∀ x, |H x - cH| ≤ BH / 2) :
    |E (fun x => (F x - E F) * (H x - E H))| ≤ (1 / 4 : ℝ) * BF * BH := by
  have hE_const : ∀ c, E (fun _ => c) = c := fun c => by
    have := hE_smul c (hP_const 1); simpa [hE_one] using this
  have hE_sub : ∀ {f g}, P f → P g → E (fun x => f x - g x) = E f - E g := fun {f g} hf hg => by
    have h1 := hE_add hf (hP_smul (-1) hg)
    have h2 := hE_smul (-1) hg
    have hfun : (fun x => f x - g x) = (fun x => f x + (-1) * g x) := by funext x; ring
    rw [hfun, h1, h2]; ring
  let X : α → ℝ := fun x => F x - cF
  let Y : α → ℝ := fun x => H x - cH
  have hX : P X := hP_sub hF (hP_const cF)
  have hY : P Y := hP_sub hH (hP_const cH)
  have hEX : E X = E F - cF := by
    change E (fun x => F x - cF) = _; rw [hE_sub hF (hP_const cF), hE_const]
  have hEY : E Y = E H - cH := by
    change E (fun x => H x - cH) = _; rw [hE_sub hH (hP_const cH), hE_const]
  have hcov_eq : E (fun x => (F x - E F) * (H x - E H)) =
      E (fun x => (X x - E X) * (Y x - E Y)) := by
    congr 1; funext x; dsimp only [X, Y]; rw [hEX, hEY]; ring
  have hquad : ∀ a b : ℝ,
      0 ≤ a ^ 2 * E (fun x => (X x - E X) * (X x - E X)) +
          2 * a * b * E (fun x => (X x - E X) * (Y x - E Y)) +
          b ^ 2 * E (fun x => (Y x - E Y) * (Y x - E Y)) := by
    intro a b
    let U : α → ℝ := fun x => X x - E X
    let V : α → ℝ := fun x => Y x - E Y
    have hU : P U := hP_sub hX (hP_const (E X))
    have hV : P V := hP_sub hY (hP_const (E Y))
    have hnn : 0 ≤ E (fun x => (a * U x + b * V x) * (a * U x + b * V x)) :=
      hE_nonneg (hP_mul (hP_add (hP_smul a hU) (hP_smul b hV))
                        (hP_add (hP_smul a hU) (hP_smul b hV)))
        (fun x => mul_self_nonneg _)
    have hpt : (fun x => (a * U x + b * V x) * (a * U x + b * V x)) =
        (fun x => (a ^ 2 * (U x * U x) + (2 * a * b) * (U x * V x)) + b ^ 2 * (V x * V x)) := by
      funext x; ring
    rw [hpt,
        hE_add (hP_add (hP_smul (a ^ 2) (hP_mul hU hU))
                       (hP_smul (2 * a * b) (hP_mul hU hV)))
               (hP_smul (b ^ 2) (hP_mul hV hV)),
        hE_add (hP_smul (a ^ 2) (hP_mul hU hU))
               (hP_smul (2 * a * b) (hP_mul hU hV)),
        hE_smul (a ^ 2) (hP_mul hU hU),
        hE_smul (2 * a * b) (hP_mul hU hV),
        hE_smul (b ^ 2) (hP_mul hV hV)] at hnn
    exact hnn
  have hvar_bd : ∀ (Z : α → ℝ) (B : ℝ), P Z → (∀ x, |Z x| ≤ B / 2) →
      E (fun x => (Z x - E Z) * (Z x - E Z)) ≤ (B / 2) ^ 2 := by
    intro Z B hZ hbd
    have hUZ : P (fun x => Z x - E Z) := hP_sub hZ (hP_const (E Z))
    have hpt : (fun x => (Z x - E Z) * (Z x - E Z)) =
        (fun x => (Z x * Z x - (2 * E Z) * Z x) + E Z * E Z) := by
      funext x; ring
    have heq : E (fun x => (Z x - E Z) * (Z x - E Z)) =
        E (fun x => Z x * Z x) - E Z * E Z := by
      rw [hpt,
          hE_add (hP_sub (hP_mul hZ hZ) (hP_smul (2 * E Z) hZ)) (hP_const (E Z * E Z)),
          hE_sub (hP_mul hZ hZ) (hP_smul (2 * E Z) hZ),
          hE_smul (2 * E Z) hZ, hE_const]
      ring
    have hsq : E (fun x => Z x * Z x) ≤ (B / 2) ^ 2 := by
      have hnn := hE_nonneg (hP_sub (hP_const ((B / 2) ^ 2)) (hP_mul hZ hZ)) (fun x => by
        have h := hbd x
        have h2 : Z x * Z x ≤ (B / 2) ^ 2 := by
          have hs : |Z x| ^ 2 ≤ (B / 2) ^ 2 := by nlinarith [abs_nonneg (Z x)]
          rw [sq_abs] at hs; nlinarith
        linarith)
      rw [hE_sub (hP_const ((B / 2) ^ 2)) (hP_mul hZ hZ), hE_const] at hnn
      linarith
    rw [heq]; nlinarith [mul_self_nonneg (E Z)]
  set vX := E (fun x => (X x - E X) * (X x - E X))
  set vY := E (fun x => (Y x - E Y) * (Y x - E Y))
  set cXY := E (fun x => (X x - E X) * (Y x - E Y))
  have hvX_nn : 0 ≤ vX := by simpa using hquad 1 0
  have hvY_nn : 0 ≤ vY := by simpa using hquad 0 1
  have hcs : cXY ^ 2 ≤ vX * vY := by
    by_cases hvY0 : vY = 0
    · have hc0 : cXY = 0 := by
        by_contra hne
        have hbad := hquad 1 (-(vX + 1) / (2 * cXY))
        rw [hvY0] at hbad
        have hsimp : 2 * 1 * (-(vX + 1) / (2 * cXY)) * cXY = -(vX + 1) := by
          rw [mul_one, show 2 * (-(vX + 1) / (2 * cXY)) * cXY =
              (-(vX + 1) / (2 * cXY)) * (2 * cXY) by ring,
              div_mul_cancel₀ _ (mul_ne_zero (by norm_num) hne)]
        linarith
      rw [hc0, hvY0]; norm_num
    · have hvY_pos : 0 < vY := lt_of_le_of_ne hvY_nn (Ne.symm hvY0)
      have hbad := hquad vY (-cXY)
      have hfac : vY ^ 2 * vX + 2 * vY * (-cXY) * cXY + (-cXY) ^ 2 * vY =
          vY * (vX * vY - cXY ^ 2) := by ring
      rw [hfac] at hbad; nlinarith
  have hvX_bd : vX ≤ (BF / 2) ^ 2 := hvar_bd X BF hX hcF
  have hvY_bd : vY ≤ (BH / 2) ^ 2 := hvar_bd Y BH hY hcH
  have hsq_bd : cXY ^ 2 ≤ ((1 / 4 : ℝ) * BF * BH) ^ 2 := by
    have hmul : vX * vY ≤ (BF / 2) ^ 2 * (BH / 2) ^ 2 :=
      mul_le_mul hvX_bd hvY_bd hvY_nn (sq_nonneg _)
    nlinarith
  rw [hcov_eq, show |cXY| = Real.sqrt (cXY ^ 2) by rw [Real.sqrt_sq_eq_abs]]
  have hR_nn : 0 ≤ (1 / 4 : ℝ) * BF * BH :=
    mul_nonneg (mul_nonneg (by norm_num) hBF) hBH
  calc Real.sqrt (cXY ^ 2) ≤ Real.sqrt (((1 / 4 : ℝ) * BF * BH) ^ 2) := Real.sqrt_le_sqrt hsq_bd
    _ = (1 / 4 : ℝ) * BF * BH := Real.sqrt_sq hR_nn

private theorem wilsonCovD4_le_quarter_osc_f167 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (BF BH : ℝ) (hBF : 0 ≤ BF) (hBH : 0 ≤ BH)
    (hF_osc : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ BF) (hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ BH) :
    |wilsonCovD4 L hEven β F H| ≤ (1 / 4 : ℝ) * BF * BH := by
  let W := wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
  let Z := wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β
  have hW_c : Continuous W := wilsonBoltzmannWeightD4_cont_f167 L hEven β
  have hW_pos : ∀ ω, 0 < W ω := fun _ => Real.exp_pos _
  have hZ_pos : 0 < Z := pos_integral_of_pos_cont_f167 (wilsonHaarD4 L (SUNGroup 3)) W hW_c hW_pos
  have hmid : ∀ (φ : GaugeFieldD4 L (SUNGroup 3) → ℝ) (B : ℝ), Continuous φ →
      (∀ ω₁ ω₂, |φ ω₁ - φ ω₂| ≤ B) → ∃ c : ℝ, ∀ ω, |φ ω - c| ≤ B / 2 := by
    intro φ B hφ hosc
    obtain ⟨wmax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hφ.continuousOn
    obtain ⟨wmin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hφ.continuousOn
    refine ⟨(φ wmax + φ wmin) / 2, fun ω => ?_⟩
    have h1 : φ ω ≤ φ wmax := hmax (Set.mem_univ ω)
    have h2 : φ wmin ≤ φ ω := hmin (Set.mem_univ ω)
    have h3 : φ wmax - φ wmin ≤ B := le_trans (le_abs_self _) (hosc wmax wmin)
    rw [abs_le]; constructor <;> linarith
  obtain ⟨cF, hcF⟩ := hmid F BF hF hF_osc
  obtain ⟨cH, hcH⟩ := hmid H BH hH hH_osc
  exact abs_cov_le_quarter_osc_of_pos_exp_f167
    Continuous (wilsonExpectD4 L hEven β)
    (fun c => continuous_const)
    (fun hf hg => hf.add hg)
    (fun hf hg => hf.sub hg)
    (fun hf hg => hf.mul hg)
    (fun c {f} hf => continuous_const.mul hf)
    (by
      unfold wilsonExpectD4
      simp only [one_mul]
      exact div_self (ne_of_gt hZ_pos))
    (fun {f g} hf hg => by
      unfold wilsonExpectD4
      have hpt : (fun ω => (f ω + g ω) * W ω) = (fun ω => f ω * W ω + g ω * W ω) := by
        funext ω; ring
      rw [hpt, integral_add (f := fun ω => f ω * W ω) (g := fun ω => g ω * W ω)
            ((hf.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((hg.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)),
          add_div])
    (fun c {f} _ => by
      unfold wilsonExpectD4
      have hpt : (fun ω => c * f ω * W ω) = (fun ω => c * (f ω * W ω)) := by
        funext ω; ring
      rw [hpt, integral_const_mul, mul_div_assoc])
    (fun {f} _ hnn => by
      unfold wilsonExpectD4
      exact div_nonneg
        (integral_nonneg fun ω => mul_nonneg (hnn ω) (le_of_lt (hW_pos ω)))
        (le_of_lt hZ_pos))
    F H hF hH cF cH BF BH hBF hBH hcF hcH

/-- Exact sharp `D₄` weighted-sweep exponential clustering on **`0 ≤ β < 1 / 12` (`α = 12 * β < 1`)**. -/
theorem d4_su3_sharp_dobrushin_clustering_gen_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 12 : ℝ))
    (S_F S_G : Finset (SiteD4 L × Fin 12))
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (hF_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ S_F, ω₁ e = ω₂ e) → F ω₁ = F ω₂)
    (hH_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ S_G, ω₁ e = ω₂ e) → H ω₁ = H ω₂)
    (oscF : ℝ) (hoscF_nn : 0 ≤ oscF) (hoscF : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ oscF)
    (b0 : (SiteD4 L × Fin 12) → ℝ) (hb0_nn : ∀ v, 0 ≤ b0 v)
    (hb0_supp : ∀ v, v ∉ S_G → b0 v = 0)
    (hb0 : ∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b0 v)
    (t₀ : ℕ) (ht₀ : t₀ < L) (d_F d_G : ℕ)
    (hdF : ∀ u ∈ S_F, d_F ≤ torusTimeDist L u.1.1.1.val t₀)
    (hdG : ∀ v ∈ S_G, torusTimeDist L v.1.1.1.val t₀ ≤ d_G) :
    |wilsonCovD4 L hEven β F H| ≤
      (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * (12 * β) ^ (d_F - d_G) := by
  set α_edge : ℝ := (3 / 4 : ℝ) * β
  set α : ℝ := 12 * β
  have hαe_nn : 0 ≤ α_edge := by dsimp [α_edge]; linarith
  have hα_nn : 0 ≤ α := by dsimp [α]; linarith
  have hα_lt1 : α < 1 := by dsimp [α]; linarith
  have hinc := fun e => d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
  have hstep_nn : ∀ e b, (∀ v, 0 ≤ b v) → ∀ v, 0 ≤ stepOscD4 L hEven α_edge e b v := by
    intro e b hb v; unfold stepOscD4; split_ifs
    · exact le_refl 0
    · exact add_nonneg (hb v) (mul_nonneg hαe_nn (hb e))
    · exact hb v
  have hΦ_mono : ∀ (ρ : ℝ), 1 ≤ ρ → ρ * α ≤ 1 →
      ∀ (e : SiteD4 L × Fin 12) (b : (SiteD4 L × Fin 12) → ℝ), (∀ v, 0 ≤ b v) →
      (∑ v : SiteD4 L × Fin 12, ρ ^ torusTimeDist L v.1.1.1.val t₀ * stepOscD4 L hEven α_edge e b v) ≤
      (∑ v : SiteD4 L × Fin 12, ρ ^ torusTimeDist L v.1.1.1.val t₀ * b v) := by
    intro ρ hρ1 hρα e b hb
    set w : (SiteD4 L × Fin 12) → ℝ := fun v => ρ ^ torusTimeDist L v.1.1.1.val t₀
    have hw_nn : ∀ v, 0 ≤ w v := fun v => pow_nonneg (by linarith) _
    have hdiff_sum : (∑ v, w v * stepOscD4 L hEven α_edge e b v) - (∑ v, w v * b v) =
        ∑ v, w v * (stepOscD4 L hEven α_edge e b v - b v) := by
      rw [← Finset.sum_sub_distrib]; refine Finset.sum_congr rfl fun _ _ => by ring
    have hnbr_sum : ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (α_edge * b e) ≤ w e * b e := by
      have hcard : (nbrLinks16D4 L hEven e).toFinset.card = 16 := by
        rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1]
      calc ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (α_edge * b e)
          ≤ ∑ _v ∈ (nbrLinks16D4 L hEven e).toFinset, (ρ * w e) * (α_edge * b e) :=
            Finset.sum_le_sum fun v hv => by
              have hd := nbrLinks16D4_time_dist_step_f167 L hEven e v (List.mem_toFinset.mp hv) t₀ ht₀
              have hwv : w v ≤ ρ * w e := by
                calc w v = ρ ^ torusTimeDist L v.1.1.1.val t₀ := rfl
                  _ ≤ ρ ^ (torusTimeDist L e.1.1.1.val t₀ + 1) := pow_le_pow_right₀ hρ1 hd
                  _ = ρ * w e := by rw [pow_succ]; ring
              exact mul_le_mul_of_nonneg_right hwv (mul_nonneg hαe_nn (hb e))
        _ = (16 : ℝ) * (ρ * w e * (α_edge * b e)) := by simp [hcard]
        _ = (ρ * α) * (w e * b e) := by dsimp [α, α_edge]; ring
        _ ≤ 1 * (w e * b e) := mul_le_mul_of_nonneg_right hρα (mul_nonneg (hw_nn e) (hb e))
        _ = w e * b e := one_mul _
    have hrew : ∑ v, w v * (stepOscD4 L hEven α_edge e b v - b v) =
        -(w e * b e) + ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (α_edge * b e) := by
      have hterm : ∀ v, w v * (stepOscD4 L hEven α_edge e b v - b v) =
          (if v = e then -(w e * b e) else 0) +
          (if v ∈ (nbrLinks16D4 L hEven e).toFinset then w v * (α_edge * b e) else 0) := by
        intro v; unfold stepOscD4
        by_cases hve : v = e
        · subst hve; simp [(hinc v).2.2.2.1]
        · by_cases hvn : v ∈ nbrLinks16D4 L hEven e <;> simp [hve, hvn]
      simp_rw [hterm]
      rw [Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.sum_ite_mem, Finset.univ_inter,
          if_pos (Finset.mem_univ e)]
    linarith
  set compF : Finset (SiteD4 L × Fin 12) := Finset.univ \ S_F
  set es : List (SiteD4 L × Fin 12) := compF.toList
  have hes_nodup : es.Nodup := Finset.nodup_toList compF
  have hmem_es : ∀ v, v ∈ es ↔ v ∉ S_F := fun v => by simp [es, compF]
  have hsweep_contract : ∀ (b : (SiteD4 L × Fin 12) → ℝ), (∀ v, 0 ≤ b v) →
      (∑ v ∈ compF, sweepOscD4 L hEven α_edge es b v) ≤ α * (∑ v ∈ compF, b v) := by
    intro b hb
    have hind : ∀ (l : List (SiteD4 L × Fin 12)), l.Nodup → (∀ e ∈ l, e ∈ compF) →
        ∃ (A : ℝ), 0 ≤ A ∧
          (1 - α) * A ≤ (∑ v ∈ compF, b v) - (∑ v ∈ compF, sweepOscD4 L hEven α_edge l b v) ∧
          (∑ v ∈ l.toFinset, sweepOscD4 L hEven α_edge l b v) ≤ α * A := by
      intro l hlnd hlsub
      induction l using List.reverseRecOn with
      | nil => exact ⟨0, le_refl 0, by simp [sweepOscD4], by simp [sweepOscD4]⟩
      | append_singleton init e ih =>
        rw [List.nodup_append] at hlnd
        have he_not : e ∉ init := fun hm => hlnd.2.2 e hm e (by simp) rfl
        have he_in : e ∈ compF := hlsub e (by simp)
        obtain ⟨A, hA_nn, hA_tel, hA_rem⟩ := ih hlnd.1 (fun x hx => hlsub x (by simp [hx]))
        set b_mid := sweepOscD4 L hEven α_edge init b
        have hb_mid_nn : ∀ v, 0 ≤ b_mid v := by
          have : ∀ (ls : List (SiteD4 L × Fin 12)), ∀ v, 0 ≤ sweepOscD4 L hEven α_edge ls b v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => exact hb
            | append_singleton pre x ihp =>
              intro v; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              exact hstep_nn x _ ihp v
          exact this init
        set a := b_mid e
        have ha_nn : 0 ≤ a := hb_mid_nn e
        have hstep_eq : sweepOscD4 L hEven α_edge (init ++ [e]) b = stepOscD4 L hEven α_edge e b_mid := by
          unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
        have hsum_drop : (∑ v ∈ compF, stepOscD4 L hEven α_edge e b_mid v) - (∑ v ∈ compF, b_mid v) ≤
            -(1 - α) * a := by
          rw [← Finset.sum_sub_distrib]
          have hterm : ∀ v ∈ compF, stepOscD4 L hEven α_edge e b_mid v - b_mid v =
              (if v = e then -a else 0) +
              (if v ∈ (nbrLinks16D4 L hEven e).toFinset then α_edge * a else 0) := by
            intro v _; unfold stepOscD4
            by_cases hve : v = e
            · subst hve; simp [a, (hinc v).2.2.2.1]
            · by_cases hvn : v ∈ nbrLinks16D4 L hEven e <;> simp [hve, hvn, a]
          rw [Finset.sum_congr rfl hterm, Finset.sum_add_distrib, Finset.sum_ite_eq', if_pos he_in,
              Finset.sum_ite_mem]
          have hnbr_card : (compF ∩ (nbrLinks16D4 L hEven e).toFinset).card ≤ 16 :=
            le_trans (Finset.card_le_card Finset.inter_subset_right)
              (by rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1])
          have : ∑ _v ∈ compF ∩ (nbrLinks16D4 L hEven e).toFinset, α_edge * a ≤ α * a := by
            rw [Finset.sum_const, nsmul_eq_mul]
            calc ((compF ∩ (nbrLinks16D4 L hEven e).toFinset).card : ℝ) * (α_edge * a)
                ≤ (16 : ℝ) * (α_edge * a) := mul_le_mul_of_nonneg_right (by exact_mod_cast hnbr_card) (mul_nonneg hαe_nn ha_nn)
              _ = α * a := by dsimp [α, α_edge]; ring
          linarith
        have hrem_next : ∑ v ∈ (init ++ [e]).toFinset, stepOscD4 L hEven α_edge e b_mid v ≤ α * (A + a) := by
          have hset_eq : (init ++ [e]).toFinset = insert e init.toFinset := by ext x; simp [or_comm]
          have he_nf : e ∉ init.toFinset := by simpa using he_not
          rw [hset_eq, Finset.sum_insert he_nf, show stepOscD4 L hEven α_edge e b_mid e = 0 by simp [stepOscD4], zero_add]
          have hsplit : ∑ v ∈ init.toFinset, stepOscD4 L hEven α_edge e b_mid v =
              (∑ v ∈ init.toFinset, b_mid v) +
              ∑ v ∈ init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset, α_edge * a := by
            rw [← Finset.sum_ite_mem init.toFinset (nbrLinks16D4 L hEven e).toFinset (fun _ => α_edge * a),
                ← Finset.sum_add_distrib]
            refine Finset.sum_congr rfl fun v hv => by
              have hne : v ≠ e := fun h => he_nf (h ▸ hv)
              unfold stepOscD4; rw [if_neg hne]
              by_cases hvn : v ∈ nbrLinks16D4 L hEven e <;> simp [hvn, a]
          rw [hsplit]
          have hcard2 : (init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset).card ≤ 16 :=
            le_trans (Finset.card_le_card Finset.inter_subset_right)
              (by rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1])
          have hadd_le : ∑ _v ∈ init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset, α_edge * a ≤ α * a := by
            rw [Finset.sum_const, nsmul_eq_mul]
            calc ((init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset).card : ℝ) * (α_edge * a)
                ≤ (16 : ℝ) * (α_edge * a) := mul_le_mul_of_nonneg_right (by exact_mod_cast hcard2) (mul_nonneg hαe_nn ha_nn)
              _ = α * a := by dsimp [α, α_edge]; ring
          linarith
        exact ⟨A + a, add_nonneg hA_nn ha_nn, by rw [hstep_eq]; linarith, by rw [hstep_eq]; exact hrem_next⟩
    obtain ⟨A, hA_nn, htel, hrem⟩ := hind es hes_nodup (fun e he => by simpa [es] using he)
    have htofin : es.toFinset = compF := by simp [es]
    rw [htofin] at hrem
    have h1mα : 0 < 1 - α := by linarith
    have hcomb : (1 - α) * (∑ v ∈ compF, sweepOscD4 L hEven α_edge es b v) ≤
        α * ((∑ v ∈ compF, b v) - (∑ v ∈ compF, sweepOscD4 L hEven α_edge es b v)) := by nlinarith
    linarith
  have hiter_props : ∀ n : ℕ,
      let Hn := (sweepLinksD4 L hEven β es)^[n] H
      let bn := (sweepOscD4 L hEven α_edge es)^[n] b0
      Continuous Hn ∧
      (∀ v, 0 ≤ bn v) ∧
      (∀ v ω u₁ u₂, |Hn (updateLinkD4 L ω v u₁) - Hn (updateLinkD4 L ω v u₂)| ≤ bn v) ∧
      wilsonCovD4 L hEven β F Hn = wilsonCovD4 L hEven β F H ∧
      (∑ v ∈ compF, bn v) ≤ α ^ n * (∑ v ∈ compF, b0 v) := by
    intro n; induction n with
    | zero =>
      simp only [Function.iterate_zero, id_eq, pow_zero, one_mul]
      exact ⟨hH, hb0_nn, hb0, trivial, le_refl _⟩
    | succ n ih =>
      obtain ⟨hHn_c, hbn_nn, hbn_bd, hcov_n, hSn_le⟩ := ih
      have hfold_step : ∀ (ls : List (SiteD4 L × Fin 12)), (∀ e ∈ ls, e ∉ S_F) →
          Continuous (sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H)) ∧
          (∀ v, 0 ≤ sweepOscD4 L hEven α_edge ls ((sweepOscD4 L hEven α_edge es)^[n] b0) v) ∧
          (∀ v ω u₁ u₂,
            |sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H) (updateLinkD4 L ω v u₁) -
             sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H) (updateLinkD4 L ω v u₂)| ≤
              sweepOscD4 L hEven α_edge ls ((sweepOscD4 L hEven α_edge es)^[n] b0) v) ∧
          wilsonCovD4 L hEven β F (sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H)) =
            wilsonCovD4 L hEven β F ((sweepLinksD4 L hEven β es)^[n] H) := by
        intro ls hls; induction ls using List.reverseRecOn with
        | nil => exact ⟨hHn_c, hbn_nn, hbn_bd, rfl⟩
        | append_singleton pre e ihp =>
          obtain ⟨hpre_c, hpre_nn, hpre_bd, hpre_cov⟩ := ihp (fun x hx => hls x (by simp [hx]))
          have he_nf : e ∉ S_F := hls e (by simp)
          have hF_ind_e : ∀ ω u₁ u₂, F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂) :=
            fun ω u₁ u₂ => hF_supp _ _ fun z hz => by
              unfold updateLinkD4; simp [show z ≠ e from fun h => he_nf (h ▸ hz)]
          have htilt := d4_su3_sharp_single_link_dobrushin_tilt_4d L hEven hL4 β hβ0 e _ hpre_c _ hpre_nn hpre_bd
          have heqL : sweepLinksD4 L hEven β (pre ++ [e]) ((sweepLinksD4 L hEven β es)^[n] H) =
              condExpLinkD4 L hEven β e (sweepLinksD4 L hEven β pre ((sweepLinksD4 L hEven β es)^[n] H)) := by
            unfold sweepLinksD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
          have heqO : sweepOscD4 L hEven α_edge (pre ++ [e]) ((sweepOscD4 L hEven α_edge es)^[n] b0) =
              stepOscD4 L hEven α_edge e (sweepOscD4 L hEven α_edge pre ((sweepOscD4 L hEven α_edge es)^[n] b0)) := by
            unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
          rw [heqL, heqO]
          exact ⟨condExpLinkD4_cont_f167 L hEven β e _ hpre_c, hstep_nn e _ hpre_nn, htilt.1,
            by rw [htilt.2 F hF hF_ind_e, hpre_cov]⟩
      obtain ⟨hc', hnn', hbd', hcov'⟩ := hfold_step es (fun e he => (hmem_es e).mp he)
      refine ⟨by simpa [Function.iterate_succ_apply'] using hc',
              by simpa [Function.iterate_succ_apply'] using hnn',
              by simpa [Function.iterate_succ_apply'] using hbd',
              by rw [Function.iterate_succ_apply', hcov', hcov_n], ?_⟩
      rw [Function.iterate_succ_apply']
      calc ∑ v ∈ compF, sweepOscD4 L hEven α_edge es ((sweepOscD4 L hEven α_edge es)^[n] b0) v
          ≤ α * ∑ v ∈ compF, ((sweepOscD4 L hEven α_edge es)^[n] b0) v := hsweep_contract _ hbn_nn
        _ ≤ α * (α ^ n * ∑ v ∈ compF, b0 v) := mul_le_mul_of_nonneg_left hSn_le hα_nn
        _ = α ^ (n + 1) * ∑ v ∈ compF, b0 v := by rw [pow_succ]; ring
  by_cases hle_dg : d_G ≤ d_F
  · by_cases hβz : β = 0
    · subst hβz
      by_cases hdg : d_F - d_G = 0
      · rw [hdg, pow_zero, mul_one]
        have hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ ∑ v ∈ S_G, b0 v := fun ω₁ ω₂ => by
          have := diff_le_sum_osc_f167 L H b0 hb0 (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂
            (fun _ h => absurd (by simp) h)
          have hsum_eq : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map b0).sum = ∑ v ∈ S_G, b0 v := by
            rw [Finset.sum_map_toList]; symm
            exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => hb0_supp v hv
          exact hsum_eq ▸ this
        exact wilsonCovD4_le_quarter_osc_f167 L hEven 0 F H hF hH oscF (∑ v ∈ S_G, b0 v)
          hoscF_nn (Finset.sum_nonneg fun v _ => hb0_nn v) hoscF hH_osc
      · have hpos : 0 < d_F - d_G := Nat.pos_of_ne_zero hdg
        rw [show α = 0 by simp [α], zero_pow (ne_of_gt hpos), mul_zero]
        have hdisj : Disjoint S_F S_G := Finset.disjoint_left.mpr fun e heF heG =>
          absurd (le_trans (hdF e heF) (hdG e heG)) (not_le_of_gt (Nat.lt_of_sub_pos hpos))
        obtain ⟨hH1_c, hbn1_nn, hbd1, hcov1, hS1⟩ := hiter_props 1
        have hS1_zero : ∑ v ∈ compF, ((sweepOscD4 L hEven α_edge es)^[1] b0) v ≤ 0 := by simpa [α] using hS1
        have hsum_SF : ∀ v ∈ S_F, ((sweepOscD4 L hEven α_edge es)^[1] b0) v = 0 := by
          intro v hv
          have h0e : ∀ (ls : List (SiteD4 L × Fin 12)), ∀ v,
              v ∉ ls → sweepOscD4 L hEven α_edge ls b0 v = b0 v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => intro v _; rfl
            | append_singleton pre e ihp =>
              intro v hnv; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              unfold stepOscD4; rw [if_neg (fun h => hnv (by rw [h]; exact List.mem_append_right _ (List.mem_singleton_self e)))]
              have hpre_v : sweepOscD4 L hEven α_edge pre b0 v = b0 v :=
                ihp v (fun h => hnv (List.mem_append_left [e] h))
              split_ifs
              · change sweepOscD4 L hEven α_edge pre b0 v + α_edge * sweepOscD4 L hEven α_edge pre b0 e = b0 v
                rw [hpre_v, show α_edge = 0 by simp [α_edge], zero_mul, add_zero]
              · exact hpre_v
          change sweepOscD4 L hEven α_edge es b0 v = 0
          have hv_n_es : v ∉ es := fun hm => (hmem_es v).mp hm hv
          rw [h0e es v hv_n_es]
          exact hb0_supp v (Finset.disjoint_left.mp hdisj hv)
        have hH1_const : ∀ ω₁ ω₂,
            (sweepLinksD4 L hEven 0 es)^[1] H ω₁ = (sweepLinksD4 L hEven 0 es)^[1] H ω₂ := by
          intro ω₁ ω₂
          have hle := diff_le_sum_osc_f167 L _ _ hbd1
            (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂ (fun _ h => absurd (by simp) h)
          have hsum_all : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map
              ((sweepOscD4 L hEven α_edge es)^[1] b0)).sum = 0 := by
            rw [Finset.sum_map_toList, (Finset.sum_sdiff (Finset.subset_univ S_F)).symm,
                Finset.sum_eq_zero hsum_SF, le_antisymm hS1_zero (Finset.sum_nonneg fun v _ => hbn1_nn v),
                add_zero]
          rw [hsum_all] at hle; exact sub_eq_zero.mp (abs_nonpos_iff.mp hle)
        have hcov0 := wilsonCovD4_le_quarter_osc_f167 L hEven 0 F _ hF hH1_c oscF 0 hoscF_nn (le_refl 0) hoscF
          (fun ω₁ ω₂ => by rw [hH1_const ω₁ ω₂, sub_self, abs_zero])
        rw [← hcov1]; simpa using hcov0
    · have hα_pos : 0 < α := by dsimp [α]; linarith [lt_of_le_of_ne hβ0 (Ne.symm hβz)]
      set ρ : ℝ := 1 / α
      have hρ1 : 1 ≤ ρ := by dsimp [ρ]; rw [le_div_iff₀ hα_pos]; linarith
      have hρα : ρ * α ≤ 1 := by dsimp [ρ]; rw [div_mul_cancel₀ 1 (ne_of_gt hα_pos)]
      have hρ_pos : 0 < ρ := by linarith
      set w : (SiteD4 L × Fin 12) → ℝ := fun v => ρ ^ torusTimeDist L v.1.1.1.val t₀
      have hΦ_iter : ∀ n : ℕ, ∑ v, w v * ((sweepOscD4 L hEven α_edge es)^[n] b0) v ≤ ∑ v, w v * b0 v := by
        intro n; induction n with
        | zero => simp
        | succ n ih =>
          rw [Function.iterate_succ_apply']
          have hfold_Φ : ∀ (ls : List (SiteD4 L × Fin 12)),
              ∑ v, w v * sweepOscD4 L hEven α_edge ls ((sweepOscD4 L hEven α_edge es)^[n] b0) v ≤
              ∑ v, w v * ((sweepOscD4 L hEven α_edge es)^[n] b0) v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => exact le_refl _
            | append_singleton pre e ihp =>
              unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              have hnn_pre : ∀ v, 0 ≤ sweepOscD4 L hEven α_edge pre ((sweepOscD4 L hEven α_edge es)^[n] b0) v := by
                have : ∀ (ms : List (SiteD4 L × Fin 12)), ∀ v,
                    0 ≤ sweepOscD4 L hEven α_edge ms ((sweepOscD4 L hEven α_edge es)^[n] b0) v := by
                  intro ms; induction ms using List.reverseRecOn with
                  | nil => exact (hiter_props n).2.1
                  | append_singleton p2 x ih2 =>
                    intro v; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
                    exact hstep_nn x _ ih2 v
                exact this pre
              exact le_trans (hΦ_mono ρ hρ1 hρα e _ hnn_pre) ihp
          exact le_trans (hfold_Φ es) ih
      have hΦ0_le : ∑ v, w v * b0 v ≤ ρ ^ d_G * ∑ v ∈ S_G, b0 v := by
        calc ∑ v, w v * b0 v = ∑ v ∈ S_G, w v * b0 v := by
              symm; exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => by rw [hb0_supp v hv, mul_zero]
          _ ≤ ∑ v ∈ S_G, ρ ^ d_G * b0 v := Finset.sum_le_sum fun v hv =>
              mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hρ1 (hdG v hv)) (hb0_nn v)
          _ = ρ ^ d_G * ∑ v ∈ S_G, b0 v := (Finset.mul_sum _ _ _).symm
      have hbound_n : ∀ n : ℕ,
          |wilsonCovD4 L hEven β F H| ≤
            (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) +
            (1 / 2 : ℝ) * oscF * (α ^ n * ∑ v ∈ compF, b0 v) := by
        intro n
        obtain ⟨hHn_c, hbn_nn, hbn_bd, hcov_n, hSn_le⟩ := hiter_props n
        let Gn : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω => (sweepLinksD4 L hEven β es)^[n] H (clampToD4 L S_F ω)
        have hclamp_c : Continuous (clampToD4 L (G := SUNGroup 3) S_F) := continuous_pi fun e' => by
          unfold clampToD4; by_cases h : e' ∈ S_F
          · simp only [h, ↓reduceIte]; exact continuous_apply e'
          · simp only [h, ↓reduceIte]; exact continuous_const
        have hGn_c : Continuous Gn := hHn_c.comp hclamp_c
        have happrox : ∀ ω, |(sweepLinksD4 L hEven β es)^[n] H ω - Gn ω| ≤ α ^ n * ∑ v ∈ compF, b0 v := fun ω => by
          have h1 := diff_le_sum_osc_f167 L _ _ hbn_bd es ω (clampToD4 L S_F ω) fun e' he' => by
            unfold clampToD4; rw [if_pos (not_not.mp (mt (hmem_es e').mpr he'))]
          exact le_trans h1 ((Finset.sum_map_toList compF ((sweepOscD4 L hEven α_edge es)^[n] b0)).symm ▸ hSn_le)
        have hGn_osc : ∀ ω₁ ω₂, |Gn ω₁ - Gn ω₂| ≤ (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) := fun ω₁ ω₂ => by
          have h1 := diff_le_sum_osc_f167 L _ _ hbn_bd S_F.toList
            (clampToD4 L S_F ω₁) (clampToD4 L S_F ω₂) fun e' he' => by
              unfold clampToD4; have hnf : e' ∉ S_F := fun hm => he' (Finset.mem_toList.mpr hm)
              rw [if_neg hnf, if_neg hnf]
          rw [Finset.sum_map_toList S_F _] at h1
          have h2 : ρ ^ d_F * ∑ v ∈ S_F, ((sweepOscD4 L hEven α_edge es)^[n] b0) v ≤
              ρ ^ d_G * ∑ v ∈ S_G, b0 v :=
            calc ρ ^ d_F * ∑ v ∈ S_F, ((sweepOscD4 L hEven α_edge es)^[n] b0) v
                = ∑ v ∈ S_F, ρ ^ d_F * ((sweepOscD4 L hEven α_edge es)^[n] b0) v := Finset.mul_sum _ _ _
              _ ≤ ∑ v ∈ S_F, w v * ((sweepOscD4 L hEven α_edge es)^[n] b0) v :=
                  Finset.sum_le_sum fun v hv => mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hρ1 (hdF v hv)) (hbn_nn v)
              _ ≤ ∑ v, w v * ((sweepOscD4 L hEven α_edge es)^[n] b0) v :=
                  Finset.sum_le_univ_sum_of_nonneg fun v => mul_nonneg (pow_nonneg (le_of_lt hρ_pos) _) (hbn_nn v)
              _ ≤ ∑ v, w v * b0 v := hΦ_iter n
              _ ≤ ρ ^ d_G * ∑ v ∈ S_G, b0 v := hΦ0_le
          have hpow_le : (ρ ^ d_G) / (ρ ^ d_F) ≤ α ^ (d_F - d_G) := by
            rw [show ρ ^ d_F = ρ ^ d_G * ρ ^ (d_F - d_G) by rw [← pow_add, Nat.add_sub_cancel' hle_dg],
                div_mul_eq_div_div, div_self (ne_of_gt (pow_pos hρ_pos d_G)), one_div, ← inv_pow,
                show ρ⁻¹ = α by dsimp [ρ]; rw [one_div, inv_inv]]
          have hstep_div := (le_div_iff₀' (pow_pos hρ_pos d_F)).mpr h2
          rw [mul_div_right_comm] at hstep_div
          exact le_trans h1 (le_trans hstep_div (by
            rw [mul_comm]; exact mul_le_mul_of_nonneg_left hpow_le (Finset.sum_nonneg fun v _ => hb0_nn v)))
        have hcov_split : wilsonCovD4 L hEven β F ((sweepLinksD4 L hEven β es)^[n] H) =
            wilsonCovD4 L hEven β F Gn +
            wilsonCovD4 L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) := by
          unfold wilsonCovD4 wilsonExpectD4
          have hW_c := wilsonBoltzmannWeightD4_cont_f167 L hEven β
          have hE_sub :
              ∫ ω, ((sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3)) =
              (∫ ω, (sweepLinksD4 L hEven β es)^[n] H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3))) -
              (∫ ω, Gn ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3))) := by
            rw [← integral_sub
              (f := fun ω => (sweepLinksD4 L hEven β es)^[n] H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
              (g := fun ω => Gn ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
              ((hHn_c.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              ((hGn_c.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
            exact integral_congr_ae (Filter.Eventually.of_forall fun ω => by ring)
          rw [← add_div, ← integral_add
            (f := fun ω => (F ω - (∫ ω', F ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              (Gn ω - (∫ ω', Gn ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
            (g := fun ω => (F ω - (∫ ω', F ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              (((sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) - (∫ ω', ((sweepLinksD4 L hEven β es)^[n] H ω' - Gn ω') * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
            ((((hF.sub continuous_const).mul (hGn_c.sub continuous_const)).mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((((hF.sub continuous_const).mul ((hHn_c.sub hGn_c).sub continuous_const)).mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
          congr 1; exact integral_congr_ae (Filter.Eventually.of_forall fun ω => by rw [hE_sub, sub_div]; ring)
        have hc1 := wilsonCovD4_le_quarter_osc_f167 L hEven β F Gn hF hGn_c oscF
          ((∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G)) hoscF_nn
          (mul_nonneg (Finset.sum_nonneg fun v _ => hb0_nn v) (pow_nonneg hα_nn _)) hoscF hGn_osc
        have hc2 := wilsonCovD4_le_quarter_osc_f167 L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω)
          hF (hHn_c.sub hGn_c) oscF (2 * (α ^ n * ∑ v ∈ compF, b0 v)) hoscF_nn
          (mul_nonneg (by norm_num) (mul_nonneg (pow_nonneg hα_nn n) (Finset.sum_nonneg fun v _ => hb0_nn v))) hoscF
          (fun ω₁ ω₂ => by
            calc _ ≤ |(sweepLinksD4 L hEven β es)^[n] H ω₁ - Gn ω₁| + |(sweepLinksD4 L hEven β es)^[n] H ω₂ - Gn ω₂| := abs_sub _ _
              _ ≤ (α ^ n * ∑ v ∈ compF, b0 v) + (α ^ n * ∑ v ∈ compF, b0 v) := add_le_add (happrox ω₁) (happrox ω₂)
              _ = 2 * (α ^ n * ∑ v ∈ compF, b0 v) := by ring)
        rw [← hcov_n, hcov_split]
        calc _ ≤ |wilsonCovD4 L hEven β F Gn| +
                |wilsonCovD4 L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω)| := abs_add_le _ _
          _ ≤ _ := add_le_add hc1 hc2
          _ = _ := by ring
      by_contra hlt; push_neg at hlt
      set target := (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G)
      set ε := |wilsonCovD4 L hEven β F H| - target
      have hε_pos : 0 < ε := sub_pos.mpr hlt
      set K := (1 / 2 : ℝ) * oscF * (∑ v ∈ compF, b0 v) + 1
      have hK_pos : 0 < K := by
        have hSnn : 0 ≤ ∑ v ∈ compF, b0 v := Finset.sum_nonneg fun v _ => hb0_nn v
        have : 0 ≤ (1 / 2 : ℝ) * oscF * ∑ v ∈ compF, b0 v :=
          mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) hoscF_nn) hSnn
        dsimp [K]; linarith
      obtain ⟨n, hn⟩ := exists_pow_lt_of_lt_one (div_pos hε_pos hK_pos) hα_lt1
      have hbn := hbound_n n
      have hsmall : (1 / 2 : ℝ) * oscF * (α ^ n * ∑ v ∈ compF, b0 v) < ε := by
        have h2 : α ^ n * K < ε := (lt_div_iff₀ hK_pos).mp hn
        have h3 : α ^ n * ((1 / 2 : ℝ) * oscF * ∑ v ∈ compF, b0 v) ≤ α ^ n * K :=
          mul_le_mul_of_nonneg_left (by dsimp [K]; linarith) (pow_nonneg hα_nn n)
        linarith
      linarith
  · rw [Nat.sub_eq_zero_of_le (le_of_not_ge hle_dg), pow_zero, mul_one]
    have hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ ∑ v ∈ S_G, b0 v := fun ω₁ ω₂ => by
      have := diff_le_sum_osc_f167 L H b0 hb0 (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂
        (fun _ h => absurd (by simp) h)
      have hsum_eq : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map b0).sum = ∑ v ∈ S_G, b0 v := by
        rw [Finset.sum_map_toList]; symm
        exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => hb0_supp v hv
      exact hsum_eq ▸ this
    exact wilsonCovD4_le_quarter_osc_f167 L hEven β F H hF hH oscF (∑ v ∈ S_G, b0 v)
      hoscF_nn (Finset.sum_nonneg fun v _ => hb0_nn v) hoscF hH_osc

/-! ## 4. Theorem 3: `Check 3A` Uniform-in-`L` Clustering on `0 ≤ β < 1 / 12` (`+33.33%` Over `F164`) -/

/-- 3. **Unconditional `Check 3A` Sharp Strong-Coupling Clustering (`0 ≤ β < 1 / 12`):**
       Expands `F164`'s unconditional uniform-in-`L` clustering window from `[0, 1/16)` to
       **`[0, 1/12)` (`+33.33%`)** with tighter prefactor **`27 / 16`** (`= (1/4) * (3/2) * (9/2)`)
       and `m₀ = -Real.log (12 * β) > 0` quantified strictly **outside** `∀ L`. -/
theorem d4_su3_sharp_dobrushin_check3a_one_twelfth_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 12 : ℝ)) :
    ∃ m₀ : ℝ, 0 < m₀ ∧
      ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) := by
  have hchi_diam : ∀ W₁ W₂ : SUNGroup 3, |sunChar 3 W₁ - sunChar 3 W₂| ≤ 3 / 2 :=
    su3_char_lower_bound_neg_half_and_sharp_diam.2.1
  have htri_bd : ∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
      |wilsonCovD4 L hEven β
        (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
        (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
        (27 / 16 : ℝ) * (12 * β) ^ (torusTimeDist L x.1.1.val y.1.1.val - 2) := by
    intro L _ hEven hL4 x y t₁ t₂
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
    have hlink_c : ∀ u k, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω u k) :=
      fun u k => by unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
                    · exact continuous_apply _
                    · exact (continuous_apply _).inv
    have htri_c : ∀ u t, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => sunChar 3 (triHolonomyD4 L hEven ω u t)) :=
      fun u t => h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv)
    let SF := triEdgesD4 L hEven x t₁
    let SG := triEdgesD4 L hEven y t₂
    let b0 : (SiteD4 L × Fin 12) → ℝ := fun v => if v ∈ SG then (3 / 2 : ℝ) else 0
    have hsupp : ∀ u t, ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3),
        (∀ e ∈ triEdgesD4 L hEven u t, ω₁ e = ω₂ e) →
        sunChar 3 (triHolonomyD4 L hEven ω₁ u t) = sunChar 3 (triHolonomyD4 L hEven ω₂ u t) := by
      intro u t ω₁ ω₂ heq; congr 1
      have hlink : ∀ (z : SiteD4 L) (k : Fin 24), edgeOfRootD4 L hEven z k ∈ triEdgesD4 L hEven u t →
          linkDirD4 L hEven ω₁ z k = linkDirD4 L hEven ω₂ z k := by
        intro z k hm; unfold linkDirD4; unfold edgeOfRootD4 at hm
        by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hm ⊢
        · exact heq _ hm
        · exact congrArg Inv.inv (heq _ hm)
      unfold triHolonomyD4; cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr]
        rw [hlink u a (by simp [triEdgesD4, htr]),
            hlink (shiftSiteD4 L hEven u a) c (by simp [triEdgesD4, htr]),
            hlink u b (by simp [triEdgesD4, htr])]
    have hsum_b0 : ∑ v ∈ SG, b0 v ≤ (9 / 2 : ℝ) := by
      have hSG_card : SG.card ≤ 3 := by
        unfold SG triEdgesD4; exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (Finset.card_le_two))
      calc ∑ v ∈ SG, b0 v = ∑ _v ∈ SG, (3 / 2 : ℝ) := Finset.sum_congr rfl fun v hv => by simp [b0, hv]
        _ = (SG.card : ℝ) * (3 / 2 : ℝ) := by simp
        _ ≤ 3 * (3 / 2 : ℝ) := mul_le_mul_of_nonneg_right (by exact_mod_cast hSG_card) (by norm_num)
        _ = 9 / 2 := by norm_num
    have hd_edge : ∀ (u : SiteD4 L) (t : Fin 96) (e : SiteD4 L × Fin 12), e ∈ triEdgesD4 L hEven u t →
        torusTimeDist L e.1.1.1.val u.1.1.val ≤ 1 := by
      intro u t e he; unfold triEdgesD4 at he
      have hvec : ∀ (t : Fin 96) (μ : Fin 4),
          rootD4 (tri96 t).1 μ + rootD4 (tri96 t).2.2 μ = rootD4 (tri96 t).2.1 μ := by decide
      cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr, Finset.mem_insert, Finset.mem_singleton] at he
        rcases he with rfl | rfl | rfl
        · unfold edgeOfRootD4; by_cases h : a.val < 12
          · rw [dif_pos h, torusTimeDist_self_f167]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f167 L hEven u a
        · have hv : ∀ μ : Fin 4, rootD4 a μ + rootD4 c μ = rootD4 b μ := by
            intro μ; have := hvec t μ; simp only [htr] at this; exact this
          unfold edgeOfRootD4; by_cases h : c.val < 12
          · rw [dif_pos h]; exact torusTimeDist_shift_le_one_f167 L hEven u a
          · rw [dif_neg h]; dsimp; rw [shiftSiteD4_add_f167 L hEven u a c b hv]
            exact torusTimeDist_shift_le_one_f167 L hEven u b
        · unfold edgeOfRootD4; by_cases h : b.val < 12
          · rw [dif_pos h, torusTimeDist_self_f167]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f167 L hEven u b
    have hmain := d4_su3_sharp_dobrushin_clustering_gen_4d L hEven hL4 β hβ0 hβ SF SG
      (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
      (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))
      (htri_c x t₁) (htri_c y t₂) (hsupp x t₁) (hsupp y t₂)
      (3 / 2 : ℝ) (by norm_num) (fun _ _ => hchi_diam _ _)
      b0 (fun v => by dsimp [b0]; split_ifs <;> norm_num)
      (fun v hv => by simp [b0, hv])
      (fun v ω u₁ u₂ => by
        dsimp [b0]; by_cases hv : v ∈ SG
        · rw [if_pos hv]; exact hchi_diam _ _
        · rw [if_neg hv]
          have heq := hsupp y t₂ (updateLinkD4 L ω v u₁) (updateLinkD4 L ω v u₂) fun z hz => by
            unfold updateLinkD4; simp [show z ≠ v from fun h => hv (h ▸ hz)]
          rw [heq, sub_self, abs_zero])
      y.1.1.val y.1.1.isLt (torusTimeDist L x.1.1.val y.1.1.val - 1) 1
      (fun e he => by
        have hstep := hd_edge x t₁ e he
        have htri := torusTimeDist_tri_f167 L x.1.1.val e.1.1.1.val y.1.1.val x.1.1.isLt e.1.1.1.isLt y.1.1.isLt
        rw [torusTimeDist_sym_f167 L x.1.1.val e.1.1.1.val] at htri
        exact Nat.sub_le_of_le_add (by linarith))
      (fun v hv => hd_edge y t₂ v hv)
    rw [Nat.sub_sub] at hmain
    exact le_trans hmain (mul_le_mul_of_nonneg_right (by linarith) (pow_nonneg (by linarith) _))
  by_cases hβz : β = 0
  · subst hβz; refine ⟨1, by norm_num, (27 / 16 : ℝ) * Real.exp 2, by positivity, ?_⟩
    intro L _ hEven hL4 x y t₁ t₂
    have hb := htri_bd L hEven hL4 x y t₁ t₂; rw [mul_zero] at hb
    by_cases hd : 2 < torusTimeDist L x.1.1.val y.1.1.val
    · rw [zero_pow (Nat.sub_ne_zero_of_lt hd), mul_zero] at hb
      exact le_trans hb (by positivity)
    · have hle2 : (torusTimeDist L x.1.1.val y.1.1.val : ℝ) ≤ 2 := by
        exact_mod_cast (Nat.le_of_not_lt hd : torusTimeDist L x.1.1.val y.1.1.val ≤ 2)
      calc |wilsonCovD4 L hEven 0 _ _|
          ≤ (27 / 16 : ℝ) * (0 : ℝ) ^ (torusTimeDist L x.1.1.val y.1.1.val - 2) := hb
        _ ≤ (27 / 16 : ℝ) * 1 := mul_le_mul_of_nonneg_left (by
              cases torusTimeDist L x.1.1.val y.1.1.val - 2 <;> simp) (by norm_num)
        _ ≤ (27 / 16 : ℝ) * Real.exp (2 - (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) :=
            mul_le_mul_of_nonneg_left (Real.one_le_exp (by linarith)) (by norm_num)
        _ = (27 / 16 : ℝ) * Real.exp 2 * Real.exp (-1 * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) := by
            rw [mul_assoc, ← Real.exp_add]; congr 2; ring
  · have hα_pos : 0 < 12 * β := by linarith [lt_of_le_of_ne hβ0 (Ne.symm hβz)]
    have hα_lt1 : 12 * β < 1 := by linarith
    refine ⟨-Real.log (12 * β), neg_pos.mpr (Real.log_neg hα_pos hα_lt1),
            (27 / 16 : ℝ) / (12 * β) ^ 2, by positivity, ?_⟩
    intro L _ hEven hL4 x y t₁ t₂
    have hb := htri_bd L hEven hL4 x y t₁ t₂
    set dt := torusTimeDist L x.1.1.val y.1.1.val
    rw [show Real.exp (-(-Real.log (12 * β)) * (dt : ℝ)) = (12 * β) ^ dt by
      rw [neg_neg, Real.exp_mul, Real.exp_log hα_pos, Real.rpow_natCast]]
    by_cases hge2 : 2 ≤ dt
    · rw [show (12 * β) ^ dt = (12 * β) ^ 2 * (12 * β) ^ (dt - 2) by rw [← pow_add, Nat.add_sub_cancel' hge2],
          show ((27 / 16 : ℝ) / (12 * β) ^ 2) * ((12 * β) ^ 2 * (12 * β) ^ (dt - 2)) =
            (27 / 16 : ℝ) * (12 * β) ^ (dt - 2) by
            rw [← mul_assoc, div_mul_cancel₀ _ (ne_of_gt (pow_pos hα_pos 2))]]
      exact hb
    · rw [Nat.sub_eq_zero_of_le (le_of_not_ge hge2), pow_zero, mul_one] at hb
      have hpow_le : (12 * β) ^ 2 ≤ (12 * β) ^ dt :=
        pow_le_pow_of_le_one (le_of_lt hα_pos) (le_of_lt hα_lt1) (le_of_lt (lt_of_not_ge hge2))
      have h1 : (1 : ℝ) ≤ (12 * β) ^ dt / (12 * β) ^ 2 :=
        (one_le_div (pow_pos hα_pos 2)).mpr hpow_le
      calc |wilsonCovD4 L hEven β _ _| ≤ 27 / 16 := hb
        _ ≤ (27 / 16 : ℝ) * ((12 * β) ^ dt / (12 * β) ^ 2) := by linarith
        _ = (27 / 16 : ℝ) / (12 * β) ^ 2 * (12 * β) ^ dt := by ring

/-! ## 5. Theorem 4: Neumann-Resolvent Susceptibility, Tail Bound & Cavity Blow-Up Bridge -/

private theorem torusTimeDist_two_mul_zero_f167 (L k : ℕ) [NeZero L] (hk : 2 * k ≤ L / 2) :
    torusTimeDist L (2 * k) 0 = 2 * k := by
  have hle : 2 * k + 2 * k ≤ L := le_trans (by linarith) (Nat.mul_div_le L 2)
  have hlt : 2 * k < L := by
    by_cases hz : k = 0
    · subst hz; exact NeZero.pos L
    · linarith [Nat.pos_of_ne_zero hz]
  unfold torusTimeDist
  rw [Nat.sub_zero, Nat.add_mod_right, Nat.mod_eq_of_lt hlt]
  by_cases hz : k = 0
  · subst hz; simp
  · rw [zero_add, Nat.mod_eq_of_lt (Nat.sub_lt (NeZero.pos L) (by linarith [Nat.pos_of_ne_zero hz]))]
    exact min_eq_left (Nat.le_sub_of_add_le hle)

private theorem geom_range_sum_eq (r : ℝ) (N : ℕ) :
    (∑ k ∈ Finset.range N, r ^ k) * (1 - r) = 1 - r ^ N := by
  induction N with
  | zero => simp
  | succ n ih => rw [Finset.sum_range_succ, add_mul, ih, pow_succ]; ring

private theorem geom_range_sum_le (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (N : ℕ) :
    ∑ k ∈ Finset.range N, r ^ k ≤ (1 - r)⁻¹ := by
  have hpos : 0 < 1 - r := by linarith
  rw [show (1 - r)⁻¹ = 1 / (1 - r) by rw [one_div], le_div_iff₀ hpos, geom_range_sum_eq]
  linarith [pow_nonneg hr0 N]

/-- 4. **Neumann-Resolvent Susceptibility, Explicit Geometric Tail & Cavity Blow-Up Bridge:**
       Directly transplants the `InfinityIsLightHorizon.lean` optical-cavity Neumann series
       and noise/conditioning divergence theorems onto `F165`'s `sliceCorr2mD4` over **`0 ≤ β < 1/12`**. -/
theorem d4_neumann_resolvent_susceptibility_and_tail_bound_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 12 : ℝ)) :
    (∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (k : ℕ), 2 * k ≤ L / 2 →
      0 ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ∧
      sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤ (27 / 16 : ℝ) * (12 * β) ^ (2 * k)) ∧
    (∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (N : ℕ), 2 * N ≤ L / 2 + 2 →
      ∑ k ∈ Finset.range N, sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤
        (27 / 16 : ℝ) / (1 - (12 * β) ^ 2)) ∧
    (∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (M N : ℕ), 2 * (M + N) ≤ L / 2 + 2 →
      ∑ k ∈ Finset.Ico M (M + N), sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤
        (27 / 16 : ℝ) * (12 * β) ^ (2 * M) / (1 - (12 * β) ^ 2)) ∧
    Tendsto (fun b : ℝ => (1 - (12 * b) ^ 2)⁻¹) (𝓝[<] (1 / 12 : ℝ)) atTop ∧
    Tendsto (fun b : ℝ => (1 + 12 * b) / (1 - 12 * b)) (𝓝[<] (1 / 12 : ℝ)) atTop := by
  have hchi_diam : ∀ W₁ W₂ : SUNGroup 3, |sunChar 3 W₁ - sunChar 3 W₂| ≤ 3 / 2 :=
    su3_char_lower_bound_neg_half_and_sharp_diam.2.1
  have hcorr_bd : ∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (k : ℕ), 2 * k ≤ L / 2 →
      0 ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ∧
      sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤ (27 / 16 : ℝ) * (12 * β) ^ (2 * k) := by
    intro L _ hEven hL4 k hk
    have hsp_edges : ∀ e ∈ triEdgesD4 L hEven (originSiteD4 L) spatialTriIdxD4,
        e.1.1.1.val = 0 ∧ 6 ≤ e.2.val := by
      intro e he; unfold triEdgesD4 spatialTriIdxD4 at he
      have htr : tri96 ⟨36, by decide⟩ = (6, 8, 10) := by decide
      simp only [htr, Finset.mem_insert, Finset.mem_singleton] at he
      rcases he with rfl | rfl | rfl
      · exact ⟨rfl, by dsimp [edgeOfRootD4]; norm_num⟩
      · refine ⟨?_, by dsimp [edgeOfRootD4]; norm_num⟩
        change (stepCoordD4 L (originSiteD4 L).1.1 (rootD4 6 0)).val = 0
        have hr0 : rootD4 6 0 = 0 := by decide
        have ho0 : (originSiteD4 L).1.1.val = 0 := rfl
        have hst := stepCoordD4_int_f167 L (originSiteD4 L).1.1 0
        rw [hr0]; have : ((stepCoordD4 L (originSiteD4 L).1.1 0).val : ℤ) = 0 := by
          rw [hst, ho0]; simp
        exact_mod_cast this
      · exact ⟨rfl, by dsimp [edgeOfRootD4]; norm_num⟩
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
    have hlink_c : ∀ u r, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω u r) :=
      fun u r => by unfold linkDirD4; by_cases h : r.val < 12 <;> simp only [h, ↓reduceDIte]
                    · exact continuous_apply _
                    · exact (continuous_apply _).inv
    have hF_c : Continuous (spatialTriObsD4 L hEven) :=
      h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv)
    have hF_slice0 : ∀ (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3)),
        (∀ e : SiteD4 L × Fin 12, e.1.1.1.val = 0 ∧ 6 ≤ e.2.val → ω₁ e = ω₂ e) →
        spatialTriObsD4 L hEven ω₁ = spatialTriObsD4 L hEven ω₂ := by
      intro ω₁ ω₂ heq; unfold spatialTriObsD4; congr 1
      have htr : tri96 spatialTriIdxD4 = (6, 8, 10) := by decide
      unfold triHolonomyD4; rw [htr]; dsimp only
      have hlink : ∀ x r, edgeOfRootD4 L hEven x r ∈ triEdgesD4 L hEven (originSiteD4 L) spatialTriIdxD4 →
          linkDirD4 L hEven ω₁ x r = linkDirD4 L hEven ω₂ x r := by
        intro x r hm; have ⟨ht0, hr6⟩ := hsp_edges _ hm
        unfold linkDirD4; unfold edgeOfRootD4 at hm ht0 hr6
        by_cases h : r.val < 12 <;> simp only [h, ↓reduceDIte] at hm ht0 hr6 ⊢
        · exact heq _ ⟨ht0, hr6⟩
        · exact congrArg Inv.inv (heq _ ⟨ht0, hr6⟩)
      rw [hlink _ 6 (by simp [triEdgesD4, htr]),
          hlink _ 10 (by simp [triEdgesD4, htr]),
          hlink _ 8 (by simp [triEdgesD4, htr])]
    have hpos := (d4_slice_correlator_pos_and_log_convex_4d L hEven hL4 β (spatialTriObsD4 L hEven) hF_c hF_slice0).1
      k (le_trans (Nat.le_mul_of_pos_left k (by decide : 0 < 2)) hk)
    refine ⟨hpos, ?_⟩
    have h2k_even : Even (2 * k + 0) := by rw [add_zero]; exact even_two_mul k
    let SG := triEdgesD4 L hEven (originSiteD4 L) spatialTriIdxD4
    let SF := SG.image (shiftWithLinkD4 L hEven (2 * k) 0 h2k_even)
    let b0 : (SiteD4 L × Fin 12) → ℝ := fun v => if v ∈ SG then (3 / 2 : ℝ) else 0
    let Hk : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω => spatialTriObsD4 L hEven ((tau2D4 L hEven)^[k] ω)
    have htau_eq : ∀ ω : GaugeFieldD4 L (SUNGroup 3),
        (tau2D4 L hEven)^[k] ω = shiftWithFieldD4 L hEven (2 * k) 0 h2k_even ω := by
      have hgen : ∀ n : ℕ, ∀ (hn : Even (2 * n + 0)) (ω : GaugeFieldD4 L (SUNGroup 3)),
          (tau2D4 L hEven)^[n] ω = shiftWithFieldD4 L hEven (2 * n) 0 hn ω := by
        intro n; induction n with
        | zero =>
          intro hn ω
          simp only [Function.iterate_zero, id_eq, mul_zero]
          funext ⟨x, d⟩; change ω (x, d) = ω (shiftWithSiteD4 L hEven 0 0 hn x, d)
          refine congrArg ω (Prod.ext ?_ rfl)
          apply Subtype.ext; dsimp [shiftWithSiteD4]
          refine Prod.ext (Fin.ext (by simp [Nat.mod_eq_of_lt x.1.1.isLt]))
            (Prod.ext (Fin.ext (by simp [Nat.mod_eq_of_lt x.1.2.1.isLt]))
              (Prod.ext (Fin.ext (by simp [Nat.mod_eq_of_lt x.1.2.2.1.isLt]))
                (Fin.ext (by simp [Nat.mod_eq_of_lt x.1.2.2.2.isLt]))))
        | succ n ih =>
          intro hn ω
          have hn' : Even (2 * n + 0) := by rw [add_zero]; exact even_two_mul n
          rw [Function.iterate_succ_apply', ih hn' ω]
          funext ⟨x, d⟩; unfold tau2D4 shiftWithFieldD4 shiftWithLinkD4 shiftWithSiteD4
          refine congrArg ω (Prod.ext ?_ rfl)
          apply Subtype.ext; dsimp only
          refine Prod.ext (Fin.ext ?_)
            (Prod.ext (Fin.ext (by simp [Nat.mod_eq_of_lt x.1.2.1.isLt]))
              (Prod.ext (Fin.ext (by simp [Nat.mod_eq_of_lt x.1.2.2.1.isLt]))
                (Fin.ext (by simp [Nat.mod_eq_of_lt x.1.2.2.2.isLt]))))
          change ((x.1.1.val + 2) % L + 2 * n) % L = (x.1.1.val + 2 * (n + 1)) % L
          rw [Nat.add_mod, Nat.mod_mod, ← Nat.add_mod,
              show x.1.1.val + 2 + 2 * n = x.1.1.val + 2 * (n + 1) by ring]
      exact hgen k h2k_even
    have hHk_c : Continuous Hk := hF_c.comp (by
      have heq : (tau2D4 L hEven (G := SUNGroup 3))^[k] =
          shiftWithFieldD4 L hEven (2 * k) 0 h2k_even := funext htau_eq
      rw [heq]; exact (continuous_pi fun e => continuous_apply _))
    have hF_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ SF, ω₁ e = ω₂ e) → Hk ω₁ = Hk ω₂ := by
      intro ω₁ ω₂ heq; dsimp [Hk]; rw [htau_eq, htau_eq]; unfold spatialTriObsD4; congr 1
      have htr : tri96 spatialTriIdxD4 = (6, 8, 10) := by decide
      unfold triHolonomyD4; rw [htr]; dsimp only
      have hlink : ∀ x r, edgeOfRootD4 L hEven x r ∈ SG →
          linkDirD4 L hEven (shiftWithFieldD4 L hEven (2 * k) 0 h2k_even ω₁) x r =
          linkDirD4 L hEven (shiftWithFieldD4 L hEven (2 * k) 0 h2k_even ω₂) x r := by
        intro x r hm; unfold linkDirD4; unfold edgeOfRootD4 at hm
        by_cases h : r.val < 12 <;> simp only [h, ↓reduceDIte] at hm ⊢
        · exact heq _ (Finset.mem_image.mpr ⟨(x, ⟨r.val, h⟩), hm, rfl⟩)
        · have hmem : shiftWithLinkD4 L hEven (2 * k) 0 h2k_even (shiftSiteD4 L hEven x r, ⟨r.val - 12,
              Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h) r.isLt⟩) ∈ SF :=
            Finset.mem_image.mpr ⟨_, hm, rfl⟩
          exact congrArg Inv.inv (heq _ hmem)
      rw [hlink _ 6 (by simp [SG, triEdgesD4, htr]),
          hlink _ 10 (by simp [SG, triEdgesD4, htr]),
          hlink _ 8 (by simp [SG, triEdgesD4, htr])]
    have hG_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ SG, ω₁ e = ω₂ e) →
        spatialTriObsD4 L hEven ω₁ = spatialTriObsD4 L hEven ω₂ := by
      intro ω₁ ω₂ heq; unfold spatialTriObsD4; congr 1
      have htr : tri96 spatialTriIdxD4 = (6, 8, 10) := by decide
      unfold triHolonomyD4; rw [htr]; dsimp only
      have hlink : ∀ x r, edgeOfRootD4 L hEven x r ∈ SG →
          linkDirD4 L hEven ω₁ x r = linkDirD4 L hEven ω₂ x r := by
        intro x r hm; unfold linkDirD4; unfold edgeOfRootD4 at hm
        by_cases h : r.val < 12 <;> simp only [h, ↓reduceDIte] at hm ⊢
        · exact heq _ hm
        · exact congrArg Inv.inv (heq _ hm)
      rw [hlink _ 6 (by simp [SG, triEdgesD4, htr]),
          hlink _ 10 (by simp [SG, triEdgesD4, htr]),
          hlink _ 8 (by simp [SG, triEdgesD4, htr])]
    have hsum_b0 : ∑ v ∈ SG, b0 v ≤ (9 / 2 : ℝ) := by
      have hSG_card : SG.card ≤ 3 := by
        unfold SG triEdgesD4; exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (Finset.card_le_two))
      calc ∑ v ∈ SG, b0 v = ∑ _v ∈ SG, (3 / 2 : ℝ) := Finset.sum_congr rfl fun v hv => by simp [b0, hv]
        _ = (SG.card : ℝ) * (3 / 2 : ℝ) := by simp
        _ ≤ 3 * (3 / 2 : ℝ) := mul_le_mul_of_nonneg_right (by exact_mod_cast hSG_card) (by norm_num)
        _ = 9 / 2 := by norm_num
    have h2k_lt : 2 * k < L := by
      have := Nat.mul_div_le L 2; by_cases hz : k = 0
      · subst hz; exact NeZero.pos L
      · linarith
    have hmain := d4_su3_sharp_dobrushin_clustering_gen_4d L hEven hL4 β hβ0 hβ SF SG Hk
      (spatialTriObsD4 L hEven) hHk_c hF_c hF_supp hG_supp
      (3 / 2 : ℝ) (by norm_num) (fun _ _ => hchi_diam _ _)
      b0 (fun v => by dsimp [b0]; split_ifs <;> norm_num)
      (fun v hv => by simp [b0, hv])
      (fun v ω u₁ u₂ => by
        dsimp [b0]; by_cases hv : v ∈ SG
        · rw [if_pos hv]; exact hchi_diam _ _
        · rw [if_neg hv]
          have heq := hG_supp (updateLinkD4 L ω v u₁) (updateLinkD4 L ω v u₂) fun z hz => by
            unfold updateLinkD4; simp [show z ≠ v from fun h => hv (h ▸ hz)]
          rw [heq, sub_self, abs_zero])
      0 (NeZero.pos L) (2 * k) 0
      (fun u hu => by
        rcases Finset.mem_image.mp hu with ⟨v, hv, rfl⟩
        have hv0 := (hsp_edges v hv).1
        dsimp [shiftWithLinkD4, shiftWithSiteD4]; rw [hv0, zero_add, Nat.mod_eq_of_lt h2k_lt]
        rw [torusTimeDist_two_mul_zero_f167 L k hk])
      (fun v hv => by rw [(hsp_edges v hv).1]; unfold torusTimeDist; simp)
    have hcov_sym : sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k =
        wilsonCovD4 L hEven β Hk (spatialTriObsD4 L hEven) := by
      unfold sliceCorr2mD4 wilsonCovD4 wilsonExpectD4; congr 1
      exact integral_congr_ae (Filter.Eventually.of_forall fun ω => by dsimp [Hk]; ring)
    rw [← hcov_sym, Nat.sub_zero] at hmain
    exact le_trans (le_trans (le_abs_self _) hmain) (mul_le_mul_of_nonneg_right (by linarith) (pow_nonneg (by linarith) _))
  set r : ℝ := (12 * β) ^ 2
  have hr0 : 0 ≤ r := sq_nonneg _
  have hr1 : r < 1 := by dsimp [r]; nlinarith [hβ0, hβ]
  have hsum_range : ∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (N : ℕ), 2 * N ≤ L / 2 + 2 →
      ∑ k ∈ Finset.range N, sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤
        (27 / 16 : ℝ) / (1 - r) := by
    intro L _ hEven hL4 N hN
    calc ∑ k ∈ Finset.range N, sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k
        ≤ ∑ k ∈ Finset.range N, (27 / 16 : ℝ) * r ^ k :=
          Finset.sum_le_sum fun k hk => by
            have hk_lt : k < N := Finset.mem_range.mp hk
            have hk_bd : 2 * k ≤ L / 2 := by
              have h1 := Nat.mul_le_mul_left 2 (Nat.succ_le_of_lt hk_lt)
              have h2 : 2 * (k + 1) = 2 * k + 2 := by ring
              exact Nat.le_of_add_le_add_right (le_trans (h2 ▸ h1) hN)
            have h := (hcorr_bd L hEven hL4 k hk_bd).2
            rw [show (12 * β) ^ (2 * k) = r ^ k by dsimp [r]; rw [pow_mul]] at h
            exact h
      _ = (27 / 16 : ℝ) * ∑ k ∈ Finset.range N, r ^ k := (Finset.mul_sum _ _ _).symm
      _ ≤ (27 / 16 : ℝ) * (1 - r)⁻¹ := mul_le_mul_of_nonneg_left (geom_range_sum_le r hr0 hr1 N) (by norm_num)
      _ = (27 / 16 : ℝ) / (1 - r) := by rw [← div_eq_mul_inv]
  have hsum_tail : ∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (M N : ℕ), 2 * (M + N) ≤ L / 2 + 2 →
      ∑ k ∈ Finset.Ico M (M + N), sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤
        (27 / 16 : ℝ) * (12 * β) ^ (2 * M) / (1 - r) := by
    intro L _ hEven hL4 M N hMN
    have hshift : ∑ k ∈ Finset.Ico M (M + N), sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k =
        ∑ j ∈ Finset.range N, sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) (M + j) := by
      rw [Finset.sum_Ico_eq_sum_range, show M + N - M = N by exact Nat.add_sub_cancel_left M N]
    rw [hshift]
    calc ∑ j ∈ Finset.range N, sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) (M + j)
        ≤ ∑ j ∈ Finset.range N, ((27 / 16 : ℝ) * (12 * β) ^ (2 * M)) * r ^ j :=
          Finset.sum_le_sum fun j hj => by
            have hj_lt : j < N := Finset.mem_range.mp hj
            have hmj_bd : 2 * (M + j) ≤ L / 2 := by
              have h1 := Nat.mul_le_mul_left 2 (Nat.succ_le_of_lt (Nat.add_lt_add_left hj_lt M))
              have h2 : 2 * (M + j + 1) = 2 * (M + j) + 2 := by ring
              exact Nat.le_of_add_le_add_right (le_trans (h2 ▸ h1) hMN)
            have h := (hcorr_bd L hEven hL4 (M + j) hmj_bd).2
            rw [show (12 * β) ^ (2 * (M + j)) = (12 * β) ^ (2 * M) * r ^ j by
              dsimp [r]; rw [mul_add, pow_add, pow_mul (12 * β) 2 j], ← mul_assoc] at h
            exact h
      _ = ((27 / 16 : ℝ) * (12 * β) ^ (2 * M)) * ∑ j ∈ Finset.range N, r ^ j := (Finset.mul_sum _ _ _).symm
      _ ≤ ((27 / 16 : ℝ) * (12 * β) ^ (2 * M)) * (1 - r)⁻¹ :=
          mul_le_mul_of_nonneg_left (geom_range_sum_le r hr0 hr1 N) (by positivity)
      _ = (27 / 16 : ℝ) * (12 * β) ^ (2 * M) / (1 - r) := by rw [← div_eq_mul_inv]
  have hblow_noise : Tendsto (fun b : ℝ => (1 - (12 * b) ^ 2)⁻¹) (𝓝[<] (1 / 12 : ℝ)) atTop := by
    have hpos : ∀ᶠ b in 𝓝[<] (1 / 12 : ℝ), 0 < 1 - (12 * b) ^ 2 := by
      filter_upwards [Ioo_mem_nhdsLT (by norm_num : (0 : ℝ) < 1 / 12)] with b hb
      nlinarith [hb.1, hb.2]
    have hzero : Tendsto (fun b : ℝ => 1 - (12 * b) ^ 2) (𝓝[<] (1 / 12 : ℝ)) (𝓝 0) := by
      have hc : Continuous (fun b : ℝ => 1 - (12 * b) ^ 2) := by fun_prop
      have hv : 1 - (12 * (1 / 12 : ℝ)) ^ 2 = 0 := by norm_num
      rw [← hv]; exact hc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds
    exact tendsto_inv_nhdsGT_zero.comp (tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within _ hzero hpos)
  have hblow_cond : Tendsto (fun b : ℝ => (1 + 12 * b) / (1 - 12 * b)) (𝓝[<] (1 / 12 : ℝ)) atTop := by
    have hge : ∀ᶠ b in 𝓝[<] (1 / 12 : ℝ), (1 - 12 * b)⁻¹ ≤ (1 + 12 * b) / (1 - 12 * b) := by
      filter_upwards [Ioo_mem_nhdsLT (by norm_num : (0 : ℝ) < 1 / 12)] with b hb
      have hp : 0 < 1 - 12 * b := by linarith [hb.2]
      rw [div_eq_mul_inv]; nlinarith [inv_pos.mpr hp, hb.1]
    have hpos : ∀ᶠ b in 𝓝[<] (1 / 12 : ℝ), 0 < 1 - 12 * b := by
      filter_upwards [Ioo_mem_nhdsLT (by norm_num : (0 : ℝ) < 1 / 12)] with b hb
      linarith [hb.2]
    have hzero : Tendsto (fun b : ℝ => 1 - 12 * b) (𝓝[<] (1 / 12 : ℝ)) (𝓝 0) := by
      have hc : Continuous (fun b : ℝ => 1 - 12 * b) := by fun_prop
      have hv : (1 : ℝ) - 12 * (1 / 12 : ℝ) = 0 := by norm_num
      rw [← hv]; exact hc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds
    exact tendsto_atTop_mono' _ hge
      (tendsto_inv_nhdsGT_zero.comp (tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within _ hzero hpos))
  exact ⟨hcorr_bd, hsum_range, hsum_tail, hblow_noise, hblow_cond⟩

/-- 5. **Constructive Finite-Susceptibility → Strict First-Step Ratio Gap (`∀ β ≥ 0`):**
       On any finite `D₄` torus (`Even L ∧ 4 ≤ L`) at ANY coupling `β ≥ 0` (including the open
       crossover window `[1/12, β_max]`), a finite susceptibility bound `∑_{k < N} C_L(2k) ≤ B`
       with `2 ≤ N`, `0 < C_L(0)`, and `B < N * C_L(0)` strictly forces `q₀ = C_L(2) / C_L(0) < 1`
       and `q₀ ≤ 1 - C_L(0) * (1 - q₀^N) / B` via `F165` log-convexity! -/
theorem d4_finite_susceptibility_caps_first_step_ratio_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ) (N : ℕ) (hN : 2 ≤ N)
    (hNL : N - 1 ≤ L / 2) (B : ℝ)
    (hC0_pos : 0 < sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0)
    (hsum_le : ∑ k ∈ Finset.range N, sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤ B)
    (hB_lt : B < (N : ℝ) * sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0) :
    let C0 := sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0
    let q0 := sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1 / C0
    0 < B ∧ 0 ≤ q0 ∧ q0 < 1 ∧ q0 ≤ 1 - C0 * (1 - q0 ^ N) / B := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hlink_c : ∀ u r, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω u r) :=
    fun u r => by unfold linkDirD4; by_cases h : r.val < 12 <;> simp only [h, ↓reduceDIte]
                  · exact continuous_apply _
                  · exact (continuous_apply _).inv
  have hF_c : Continuous (spatialTriObsD4 L hEven) :=
    h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv)
  have hF_slice0 : ∀ (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3)),
      (∀ e : SiteD4 L × Fin 12, e.1.1.1.val = 0 ∧ 6 ≤ e.2.val → ω₁ e = ω₂ e) →
      spatialTriObsD4 L hEven ω₁ = spatialTriObsD4 L hEven ω₂ := by
    intro ω₁ ω₂ heq; unfold spatialTriObsD4; congr 1
    have htr : tri96 spatialTriIdxD4 = (6, 8, 10) := by decide
    unfold triHolonomyD4; rw [htr]; dsimp only
    have hsp : ∀ e ∈ triEdgesD4 L hEven (originSiteD4 L) spatialTriIdxD4,
        e.1.1.1.val = 0 ∧ 6 ≤ e.2.val := by
      intro e he; unfold triEdgesD4 spatialTriIdxD4 at he
      have htr' : tri96 ⟨36, by decide⟩ = (6, 8, 10) := by decide
      simp only [htr', Finset.mem_insert, Finset.mem_singleton] at he
      rcases he with rfl | rfl | rfl
      · exact ⟨rfl, by dsimp [edgeOfRootD4]; norm_num⟩
      · refine ⟨?_, by dsimp [edgeOfRootD4]; norm_num⟩
        have hst := stepCoordD4_int_f167 L (originSiteD4 L).1.1 0
        have hr0 : rootD4 6 0 = 0 := by decide
        change (stepCoordD4 L (originSiteD4 L).1.1 (rootD4 6 0)).val = 0
        rw [hr0]; have : ((stepCoordD4 L (originSiteD4 L).1.1 0).val : ℤ) = 0 := by rw [hst]; simp [originSiteD4]
        exact_mod_cast this
      · exact ⟨rfl, by dsimp [edgeOfRootD4]; norm_num⟩
    have hlink : ∀ x r, edgeOfRootD4 L hEven x r ∈ triEdgesD4 L hEven (originSiteD4 L) spatialTriIdxD4 →
        linkDirD4 L hEven ω₁ x r = linkDirD4 L hEven ω₂ x r := by
      intro x r hm; have ⟨ht0, hr6⟩ := hsp _ hm
      unfold linkDirD4; unfold edgeOfRootD4 at hm ht0 hr6
      by_cases h : r.val < 12 <;> simp only [h, ↓reduceDIte] at hm ht0 hr6 ⊢
      · exact heq _ ⟨ht0, hr6⟩
      · exact congrArg Inv.inv (heq _ ⟨ht0, hr6⟩)
    rw [hlink _ 6 (by simp [triEdgesD4, htr]),
        hlink _ 10 (by simp [triEdgesD4, htr]),
        hlink _ 8 (by simp [triEdgesD4, htr])]
  have hlc := d4_slice_correlator_pos_and_log_convex_4d L hEven hL4 β (spatialTriObsD4 L hEven) hF_c hF_slice0
  intro C0 q0
  have h1L : 1 ≤ L / 2 := le_trans (by
    have := Nat.sub_le_sub_right hN 1; simpa using this) hNL
  have hC1_nn : 0 ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1 := hlc.1 1 h1L
  have hq0_nn : 0 ≤ q0 := div_nonneg hC1_nn (le_of_lt hC0_pos)
  have hgeom_lb : ∀ k : ℕ, k ≤ N - 1 → C0 * q0 ^ k ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k := by
    intro k hk
    by_cases hk0 : k = 0
    · subst hk0; simp [C0]
    · have hk1 : 1 ≤ k := Nat.pos_of_ne_zero hk0
      have htel := hlc.2.2 k hk1 (le_trans hk hNL)
      have hpow0 : C0 ^ k = C0 ^ (k - 1) * C0 := by rw [← pow_succ, Nat.sub_add_cancel hk1]
      have hdiv_le : q0 ^ k ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k / C0 := by
        dsimp [q0]; rw [div_pow, div_le_div_iff₀ (pow_pos hC0_pos k) hC0_pos, hpow0]
        calc sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1 ^ k * C0
            ≤ (C0 ^ (k - 1) * sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k) * C0 :=
              mul_le_mul_of_nonneg_right htel (le_of_lt hC0_pos)
          _ = sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k * (C0 ^ (k - 1) * C0) := by ring
      rwa [le_div_iff₀' hC0_pos] at hdiv_le
  have hsum_geom_le_B : C0 * ∑ k ∈ Finset.range N, q0 ^ k ≤ B := by
    rw [Finset.mul_sum]
    exact le_trans (Finset.sum_le_sum fun k hk => hgeom_lb k (Nat.le_pred_of_lt (Finset.mem_range.mp hk))) hsum_le
  have hB_pos : 0 < B := lt_of_lt_of_le (by
    have h0 : C0 ≤ C0 * ∑ k ∈ Finset.range N, q0 ^ k := by
      have : (1 : ℝ) ≤ ∑ k ∈ Finset.range N, q0 ^ k := by
        have hmem : (0 : ℕ) ∈ Finset.range N := Finset.mem_range.mpr (by linarith)
        have hle := Finset.single_le_sum (f := fun k => q0 ^ k) (fun k _ => pow_nonneg hq0_nn k) hmem
        simpa using hle
      nlinarith
    exact lt_of_lt_of_le hC0_pos h0) hsum_geom_le_B
  have hq0_lt1 : q0 < 1 := by
    by_contra hge; push_neg at hge
    have hsum_ge_N : (N : ℝ) ≤ ∑ k ∈ Finset.range N, q0 ^ k := by
      calc (N : ℝ) = ∑ _k ∈ Finset.range N, (1 : ℝ) := by simp
        _ ≤ ∑ k ∈ Finset.range N, q0 ^ k := Finset.sum_le_sum fun k _ => one_le_pow₀ hge
    have : (N : ℝ) * C0 ≤ B := by nlinarith
    linarith
  have hbound : q0 ≤ 1 - C0 * (1 - q0 ^ N) / B := by
    have hmul : C0 * (1 - q0 ^ N) ≤ (1 - q0) * B := by
      rw [← geom_range_sum_eq q0 N]; nlinarith
    have hdiv : C0 * (1 - q0 ^ N) / B ≤ 1 - q0 := (div_le_iff₀ hB_pos).mpr hmul
    linarith
  exact ⟨hB_pos, hq0_nn, hq0_lt1, hbound⟩

/-! ## 6. Capstone: Milestone F167 -/

/-- 6. **Milestone F167 Capstone (`SU(3)` Sharp `1/12` Dobrushin + Neumann-Resolvent Bridge):**
       Packages exact `SU(3)` character sharpness (`-1/2 ≤ sunChar 3 U ≤ 1`), the `+33.33%`
       expanded unconditional `Check 3A` window (`0 ≤ β < 1/12`, prefactor `27/16`), the
       uniform-in-`L` Neumann-resolvent susceptibility ceiling & geometric tail, and the exact
       `β → (1/12)⁻` cavity blow-up obstruction laws — while preserving
       `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`[1/12, β_max]` crossover
       `FLAG2` and continuum `FLAG3` remain strictly OPEN). -/
theorem milestone_f167_su3_sharp_dobrushin_and_neumann_resolvent_capstone_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 12 : ℝ))
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (∀ U : SUNGroup 3, -(1 / 2 : ℝ) ≤ sunChar 3 U ∧ sunChar 3 U ≤ 1) ∧
    (∃ m₀ : ℝ, 0 < m₀ ∧
      ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) ∧
    (∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (N : ℕ), 2 * N ≤ L / 2 + 2 →
      ∑ k ∈ Finset.range N, sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤
        (27 / 16 : ℝ) / (1 - (12 * β) ^ 2)) ∧
    Tendsto (fun b : ℝ => (1 - (12 * b) ^ 2)⁻¹) (𝓝[<] (1 / 12 : ℝ)) atTop ∧
    Tendsto (fun b : ℝ => (1 + 12 * b) / (1 - 12 * b)) (𝓝[<] (1 / 12 : ℝ)) atTop ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hneu := d4_neumann_resolvent_susceptibility_and_tail_bound_4d β hβ0 hβ
  exact ⟨su3_char_lower_bound_neg_half_and_sharp_diam.1,
         d4_su3_sharp_dobrushin_check3a_one_twelfth_4d β hβ0 hβ,
         hneu.2.1,
         hneu.2.2.2.1,
         hneu.2.2.2.2,
         hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge
