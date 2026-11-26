import Mathlib.Analysis.InnerProductSpace.Completion
import RiemannBlueprint.PipelineStageL118UDCTightIsoperimetricRadiusAndInhabitedRung5CLocalKernel

/-!
Pipeline Stage L119 — Hop 112 (Item 4A / Contract C122): Exact Bilinear Descent of `wilsonOSPairing4D`
to `OSHilbertQuotient`, Mathlib `InnerProductSpace ℝ` Structure, Cauchy Completion to the Complete
Physical Hilbert Space `OSHilbertComplete4D` (`CompleteSpace`), and Continuous Contraction Semigroup
Extension (`ContinuousLinearMap.completion`) on `wilsonHaar4D (2 * L) G`.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false
set_option linter.style.emptyLine false
set_option warn.classDefReducibility false

namespace RiemannBlueprint.PipelineStageL119UDCOsterwalderSchraderHilbertCompletionAndBoundedTransfer

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL108UDCOsterwalderSchraderHilbertQuotientAndTransferGap

section CompleteOSHilbertSpaceAndTransferExtension

/-- Right-argument `ℝ`-linear map `G_obs ↦ wilsonOSPairing4D L G χ β F₁ G_obs` on `UpperHalfObs4D L G`. -/
noncomputable def osRightLinear
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (β : ℝ) (F₁ : UpperHalfObs4D L G) : UpperHalfObs4D L G →ₗ[ℝ] ℝ where
  toFun G_obs := wilsonOSPairing4D L G χ β F₁ G_obs
  map_add' G₁ G₂ :=
    (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 F₁ G₁ G₂).1
  map_smul' c G₁ := by
    simp only [RingHom.id_apply, smul_eq_mul]
    exact (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β c F₁ G₁ G₁).2

private lemma osNull_le_ker_right
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) (F₁ : UpperHalfObs4D L G) :
    osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ ≤
      LinearMap.ker (osRightLinear L G χ hχ_cont hχ_one hχ_le_one hχ_conj β F₁) := by
  intro G_obs hG
  rw [LinearMap.mem_ker]
  change wilsonOSPairing4D L G χ β F₁ G_obs = 0
  change wilsonOSPairing4D L G χ β G_obs G_obs = 0 at hG
  have hcs := wilsonOSPairing4D_cauchy_schwarz L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁ G_obs
  rw [hG, mul_zero] at hcs
  exact sq_eq_zero_iff.mp (le_antisymm hcs (sq_nonneg _))

/-- Left-argument linear map into quotient functionals before descending left argument modulo `osNullSubmodule`. -/
noncomputable def osLeftLinear
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) :
    UpperHalfObs4D L G →ₗ[ℝ]
      (OSHilbertQuotient L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ →ₗ[ℝ] ℝ) where
  toFun F₁ :=
    Submodule.liftQ (osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ)
      (osRightLinear L G χ hχ_cont hχ_one hχ_le_one hχ_conj β F₁)
      (osNull_le_ker_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁)
  map_add' F₁ F₂ := by
    ext G_obs
    simp only [LinearMap.comp_apply, Submodule.mkQ_apply, LinearMap.add_apply, Submodule.liftQ_apply]
    change wilsonOSPairing4D L G χ β (F₁ + F₂) G_obs =
      wilsonOSPairing4D L G χ β F₁ G_obs + wilsonOSPairing4D L G χ β F₂ G_obs
    rw [(wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (F₁ + F₂) G_obs).1,
        (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 G_obs F₁ F₂).1,
        (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ G_obs F₁).1,
        (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ G_obs F₂).1]
  map_smul' c F₁ := by
    ext G_obs
    simp only [LinearMap.comp_apply, Submodule.mkQ_apply, LinearMap.smul_apply, RingHom.id_apply, smul_eq_mul, Submodule.liftQ_apply]
    change wilsonOSPairing4D L G χ β (c • F₁) G_obs = c * wilsonOSPairing4D L G χ β F₁ G_obs
    rw [(wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (c • F₁) G_obs).1,
        (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β c G_obs F₁ F₁).2,
        (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ G_obs F₁).1]

private lemma osNull_le_ker_left
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) :
    osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ ≤
      LinearMap.ker (osLeftLinear L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ) := by
  intro F₁ hF₁
  rw [LinearMap.mem_ker]
  ext G_obs
  simp only [LinearMap.comp_apply, Submodule.mkQ_apply, LinearMap.zero_apply, osLeftLinear, LinearMap.coe_mk, AddHom.coe_mk, Submodule.liftQ_apply]
  change wilsonOSPairing4D L G χ β F₁ G_obs = 0
  change wilsonOSPairing4D L G χ β F₁ F₁ = 0 at hF₁
  have hcs := wilsonOSPairing4D_cauchy_schwarz L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁ G_obs
  rw [hF₁, zero_mul] at hcs
  exact sq_eq_zero_iff.mp (le_antisymm hcs (sq_nonneg _))

/-- Two-sided `ℝ`-bilinear OS pairing descended cleanly to `OSHilbertQuotient` via `Submodule.liftQ`. -/
noncomputable def osQuotientBilin
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) :
    OSHilbertQuotient L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ →ₗ[ℝ]
      (OSHilbertQuotient L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ →ₗ[ℝ] ℝ) :=
  Submodule.liftQ (osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ)
    (osLeftLinear L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ)
    (osNull_le_ker_left L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ)

@[simp]
lemma osQuotientBilin_mk_mk
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u) (β : ℝ) (hβ : 0 ≤ β)
    (F₁ F₂ : UpperHalfObs4D L G) :
    osQuotientBilin L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
      (Submodule.Quotient.mk F₁) (Submodule.Quotient.mk F₂) =
      wilsonOSPairing4D L G χ β F₁ F₂ := by
  simp [osQuotientBilin, osLeftLinear, osRightLinear]

/-- Dedicated 1-field wrapper for the physical Osterwalder-Schrader pre-Hilbert inner-product space. -/
structure OSHilbertPreSpace
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) where
  val : OSHilbertQuotient L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ

namespace OSHilbertPreSpace

variable (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
  (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
  (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
  (hχ_inv : ∀ u : G, χ u⁻¹ = χ u) (β : ℝ) (hβ : 0 ≤ β)

@[ext]
lemma ext {x y : OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ}
    (h : x.val = y.val) : x = y := by
  cases x; cases y; congr

noncomputable instance : AddCommGroup (OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ) where
  zero := ⟨0⟩
  add x y := ⟨x.val + y.val⟩
  neg x := ⟨-x.val⟩
  sub x y := ⟨x.val - y.val⟩
  nsmul n x := ⟨n • x.val⟩
  zsmul z x := ⟨z • x.val⟩
  add_assoc a b c := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (add_assoc _ _ _)
  zero_add a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (zero_add _)
  add_zero a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (add_zero _)
  neg_add_cancel a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (neg_add_cancel _)
  sub_eq_add_neg a b := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (sub_eq_add_neg _ _)
  nsmul_zero a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (zero_nsmul _)
  nsmul_succ n a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (succ_nsmul _ _)
  zsmul_zero' a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (zero_zsmul _)
  zsmul_succ' n a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (SubNegMonoid.zsmul_succ' n a.val)
  zsmul_neg' n a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (SubNegMonoid.zsmul_neg' n a.val)
  add_comm a b := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (add_comm _ _)

noncomputable instance : Module ℝ (OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ) where
  smul r x := ⟨r • x.val⟩
  one_smul a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (one_smul _ _)
  mul_smul r s a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (mul_smul _ _ _)
  smul_zero r := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (smul_zero _)
  smul_add r a b := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (smul_add _ _ _)
  add_smul r s a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (add_smul _ _ _)
  zero_smul a := ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (zero_smul _ _)

end OSHilbertPreSpace

/-- Canonical quotient map `UpperHalfObs4D L G → OSHilbertPreSpace`. -/
noncomputable def mkOSPreState
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u) (β : ℝ) (hβ : 0 ≤ β)
    (F : UpperHalfObs4D L G) :
    OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ :=
  ⟨Submodule.Quotient.mk F⟩

noncomputable def osInnerCore
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u) (β : ℝ) (hβ : 0 ≤ β) :
    InnerProductSpace.Core ℝ (OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ) where
  inner x y := osQuotientBilin L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ x.val y.val
  conj_inner_symm x y := by
    let N := osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
    rcases x with ⟨qx⟩
    rcases y with ⟨qy⟩
    refine Submodule.Quotient.induction_on N qx (fun F₁ =>
      Submodule.Quotient.induction_on N qy (fun F₂ => ?_))
    simp only [starRingEnd_apply, star_trivial, osQuotientBilin_mk_mk]
    exact (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₂ F₁).1
  re_inner_nonneg x := by
    let N := osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
    rcases x with ⟨qx⟩
    refine Submodule.Quotient.induction_on N qx (fun F => ?_)
    simp only [RCLike.re_to_real, osQuotientBilin_mk_mk]
    exact (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F F).2
  add_left x y z := by
    change osQuotientBilin L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (x.val + y.val) z.val = _
    simp
  smul_left x y r := by
    change osQuotientBilin L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (r • x.val) y.val = _
    simp
  definite x := by
    let N := osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
    rcases x with ⟨qx⟩
    refine Submodule.Quotient.induction_on N qx (fun F hx => ?_)
    change osQuotientBilin L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
      (Submodule.Quotient.mk F) (Submodule.Quotient.mk F) = 0 at hx
    rw [osQuotientBilin_mk_mk] at hx
    have hq0 : (Submodule.Quotient.mk F : OSHilbertQuotient L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ) = 0 :=
      (osHilbertQuotient_strict_positivity L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F).1.mpr hx
    exact OSHilbertPreSpace.ext L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ hq0

noncomputable instance instNormedAddCommGroupOSHilbertPreSpace
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u) (β : ℝ) (hβ : 0 ≤ β) :
    NormedAddCommGroup (OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ) :=
  (osInnerCore L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ).toNormedAddCommGroup

noncomputable instance instInnerProductSpaceOSHilbertPreSpace
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u) (β : ℝ) (hβ : 0 ≤ β) :
    InnerProductSpace ℝ (OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ) :=
  InnerProductSpace.ofCore (osInnerCore L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ).toCore

/-- COMPLETE PHYSICAL OSTERWALDER-SCHRADER HILBERT SPACE (`UniformSpace.Completion` of `OSHilbertPreSpace`)!
    Automatically carries `NormedAddCommGroup`, `InnerProductSpace ℝ`, and `CompleteSpace` in Mathlib! -/
abbrev OSHilbertComplete4D
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u) (β : ℝ) (hβ : 0 ≤ β) : Type _ :=
  UniformSpace.Completion (OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ)

/-- 1. UNCONDITIONAL COMPLETE OSTERWALDER-SCHRADER HILBERT SPACE THEOREM (`0` CUSTOM AXIOMS):
       Directly from `wilsonHaar4D (2 * L) G`, `OSHilbertComplete4D` is a `CompleteSpace` real
       Hilbert space whose dense isometric embedding `coe'` preserves `wilsonOSPairing4D` identically! -/
theorem osHilbertComplete4D_is_complete_hilbert_and_isometry
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u) (β : ℝ) (hβ : 0 ≤ β) :
    let H_pre := OSHilbertPreSpace L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
    let H_comp := OSHilbertComplete4D L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
    CompleteSpace H_comp ∧
    Isometry (UniformSpace.Completion.coe' : H_pre → H_comp) ∧
    DenseRange (UniformSpace.Completion.coe' : H_pre → H_comp) ∧
    (∀ F₁ F₂ : UpperHalfObs4D L G,
      inner ℝ ((mkOSPreState L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁ : H_pre) : H_comp)
              ((mkOSPreState L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₂ : H_pre) : H_comp) =
        wilsonOSPairing4D L G χ β F₁ F₂) := by
  intro H_pre H_comp
  refine ⟨inferInstance, UniformSpace.Completion.coe_isometry,
    UniformSpace.Completion.denseRange_coe, fun F₁ F₂ => ?_⟩
  rw [UniformSpace.Completion.inner_coe]
  change osQuotientBilin L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
    (Submodule.Quotient.mk F₁) (Submodule.Quotient.mk F₂) = wilsonOSPairing4D L G χ β F₁ F₂
  exact osQuotientBilin_mk_mk L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁ F₂

/-- 2. CONTINUOUS TRANSFER CONTRACTION EXTENSION TO COMPLETE HILBERT SPACE `OSHilbertComplete4D`:
       Any bounded contraction `T₀ : H_pre →L[ℝ] H_pre` with mass-gap rate `m > 0`
       (`∀ ψ₀, ‖T₀ ψ₀‖ <= exp(-m) * ‖ψ₀‖`) extends uniquely via `ContinuousLinearMap.completion`
       to `T_bar : H_comp →L[ℝ] H_comp` satisfying `‖(T_bar^[n]) Ψ‖ <= exp(-(m * n)) * ‖Ψ‖`
       and `lim_{n -> infty} ‖(T_bar^[n]) Ψ‖ = 0` on EVERY Cauchy-completed vector `Ψ : H_comp`! -/
theorem osHilbertComplete4D_contraction_semigroup_extension
    {H_pre : Type*} [NormedAddCommGroup H_pre] [InnerProductSpace ℝ H_pre]
    (T₀ : H_pre →L[ℝ] H_pre) (m : ℝ) (hm : 0 < m)
    (h_gap : ∀ ψ₀ : H_pre, ‖T₀ ψ₀‖ ≤ Real.exp (-m) * ‖ψ₀‖) :
    let T_bar : UniformSpace.Completion H_pre →L[ℝ] UniformSpace.Completion H_pre :=
      ContinuousLinearMap.completion T₀
    (∀ Ψ : UniformSpace.Completion H_pre, ‖T_bar Ψ‖ ≤ Real.exp (-m) * ‖Ψ‖) ∧
    (∀ (Ψ : UniformSpace.Completion H_pre) (n : ℕ),
      ‖(T_bar^[n]) Ψ‖ ≤ Real.exp (-(m * (n : ℝ))) * ‖Ψ‖) ∧
    (∀ Ψ : UniformSpace.Completion H_pre,
      Tendsto (fun n : ℕ => ‖(T_bar^[n]) Ψ‖) atTop (nhds 0)) := by
  intro T_bar
  have h_one_step : ∀ Ψ : UniformSpace.Completion H_pre, ‖T_bar Ψ‖ ≤ Real.exp (-m) * ‖Ψ‖ := by
    intro Ψ
    refine UniformSpace.Completion.induction_on Ψ
      (isClosed_le (continuous_norm.comp T_bar.continuous) (continuous_const.mul continuous_norm))
      (fun ψ₀ => ?_)
    dsimp [T_bar]
    rw [ContinuousLinearMap.completion_apply_coe, UniformSpace.Completion.norm_coe,
        UniformSpace.Completion.norm_coe]
    exact h_gap ψ₀
  have h_iter : ∀ (Ψ : UniformSpace.Completion H_pre) (n : ℕ),
      ‖(T_bar^[n]) Ψ‖ ≤ Real.exp (-(m * (n : ℝ))) * ‖Ψ‖ := by
    intro Ψ n
    induction n with
    | zero => simp
    | succ k ih =>
      rw [Function.iterate_succ_apply']
      calc ‖T_bar ((T_bar^[k]) Ψ)‖
        _ ≤ Real.exp (-m) * ‖(T_bar^[k]) Ψ‖ := h_one_step _
        _ ≤ Real.exp (-m) * (Real.exp (-(m * (k : ℝ))) * ‖Ψ‖) :=
          mul_le_mul_of_nonneg_left ih (le_of_lt (Real.exp_pos _))
        _ = (Real.exp (-m) * Real.exp (-(m * (k : ℝ)))) * ‖Ψ‖ := by ring
        _ = Real.exp (-m + -(m * (k : ℝ))) * ‖Ψ‖ := by rw [← Real.exp_add]
        _ = Real.exp (-(m * ((k + 1 : ℕ) : ℝ))) * ‖Ψ‖ := by congr 2; push_cast; ring
  refine ⟨h_one_step, h_iter, fun Ψ => ?_⟩
  have h_lin : Tendsto (fun n : ℕ => m * (n : ℝ)) atTop atTop :=
    Filter.Tendsto.const_mul_atTop hm tendsto_natCast_atTop_atTop
  have h_exp0 : Tendsto (fun n : ℕ => Real.exp (-(m * (n : ℝ))) * ‖Ψ‖) atTop (nhds 0) := by
    simpa using (Real.tendsto_exp_atBot.comp (Filter.tendsto_neg_atTop_atBot.comp h_lin)).mul_const ‖Ψ‖
  exact squeeze_zero (fun n => norm_nonneg _) (h_iter Ψ) h_exp0

end CompleteOSHilbertSpaceAndTransferExtension

end RiemannBlueprint.PipelineStageL119UDCOsterwalderSchraderHilbertCompletionAndBoundedTransfer
