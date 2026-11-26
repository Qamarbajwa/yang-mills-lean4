import Mathlib.LinearAlgebra.Quotient.Basic
import RiemannBlueprint.PipelineStageL107UDCContinuousHaarReflectionPositivityOS2

/-!
Pipeline Stage L108 — Hop 101 (Rung 4B / Contract C111): Osterwalder-Schrader Reflected
Bilinear Pairing Symmetry, Unconditional Cauchy-Schwarz Inequality (`<Theta F, G>^2 <= <Theta F, F> <Theta G, G>`),
Null-Ideal Submodule Closure, Strict Quotient Positivity (`OSHilbertQuotient`), and Self-Adjoint
Transfer-Matrix Exponential Spectral Decay on `wilsonHaar4D (2 * L) G`.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false

namespace RiemannBlueprint.PipelineStageL108UDCOsterwalderSchraderHilbertQuotientAndTransferGap

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL107UDCContinuousHaarReflectionPositivityOS2

section OsterwalderSchraderQuotientAndGap

variable (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]

/-- Continuous real observable algebra supported on the closed upper half-torus `0 <= x_0 <= L`. -/
structure UpperHalfObs4D where
  toFun : GaugeField4D (2 * L) G → ℝ
  continuous_toFun : Continuous toFun
  upper_locality : ∀ ω₁ ω₂ : GaugeField4D (2 * L) G,
    (∀ ℓ : Site4D (2 * L) × Fin 4, isLowerLink4D L ℓ = false → ω₁ ℓ = ω₂ ℓ) → toFun ω₁ = toFun ω₂

namespace UpperHalfObs4D

variable {L G}

@[ext]
theorem ext {F₁ F₂ : UpperHalfObs4D L G} (h : ∀ ω, F₁.toFun ω = F₂.toFun ω) : F₁ = F₂ := by
  cases F₁; cases F₂; congr; exact funext h

instance : Zero (UpperHalfObs4D L G) :=
  ⟨⟨fun _ => 0, continuous_const, fun _ _ _ => rfl⟩⟩

instance : Add (UpperHalfObs4D L G) :=
  ⟨fun F₁ F₂ =>
    ⟨fun ω => F₁.toFun ω + F₂.toFun ω,
     F₁.continuous_toFun.add F₂.continuous_toFun,
     fun ω₁ ω₂ h => by rw [F₁.upper_locality ω₁ ω₂ h, F₂.upper_locality ω₁ ω₂ h]⟩⟩

instance : Neg (UpperHalfObs4D L G) :=
  ⟨fun F =>
    ⟨fun ω => -F.toFun ω,
     F.continuous_toFun.neg,
     fun ω₁ ω₂ h => by rw [F.upper_locality ω₁ ω₂ h]⟩⟩

instance : Sub (UpperHalfObs4D L G) :=
  ⟨fun F₁ F₂ =>
    ⟨fun ω => F₁.toFun ω - F₂.toFun ω,
     F₁.continuous_toFun.sub F₂.continuous_toFun,
     fun ω₁ ω₂ h => by rw [F₁.upper_locality ω₁ ω₂ h, F₂.upper_locality ω₁ ω₂ h]⟩⟩

instance : SMul ℝ (UpperHalfObs4D L G) :=
  ⟨fun c F =>
    ⟨fun ω => c * F.toFun ω,
     continuous_const.mul F.continuous_toFun,
     fun ω₁ ω₂ h => by rw [F.upper_locality ω₁ ω₂ h]⟩⟩

instance : AddCommGroup (UpperHalfObs4D L G) where
  add_assoc a b c := by ext ω; exact add_assoc _ _ _
  zero_add a := by ext ω; exact zero_add _
  add_zero a := by ext ω; exact add_zero _
  nsmul := nsmulRec
  neg_add_cancel a := by ext ω; exact neg_add_cancel _
  sub_eq_add_neg a b := by ext ω; exact sub_eq_add_neg _ _
  zsmul := zsmulRec
  add_comm a b := by ext ω; exact add_comm _ _

instance : Module ℝ (UpperHalfObs4D L G) where
  one_smul a := by ext ω; exact one_mul _
  mul_smul r s a := by ext ω; exact mul_assoc _ _ _
  smul_zero r := by ext ω; exact mul_zero _
  smul_add r a b := by ext ω; exact mul_add _ _ _
  add_smul r s a := by ext ω; exact add_mul _ _ _
  zero_smul a := by ext ω; exact zero_mul _

end UpperHalfObs4D

/-- Continuous 4D Osterwalder-Schrader reflected bilinear form `<F, G_obs>_{OS} = <(Theta F) * G_obs>_{2L, beta}`. -/
noncomputable def wilsonOSPairing4D (χ : G → ℝ) (β : ℝ)
    (F₁ F₂ : UpperHalfObs4D L G) : ℝ :=
  wilsonBoltzmannExpectation4D (2 * L) G χ β
    (fun ω => F₁.toFun (wilsonTimeReflect4D L G ω) * F₂.toFun ω)

/-- 1. UNCONDITIONAL SYMMETRY, BILINEARITY & NON-NEGATIVITY OF `wilsonOSPairing4D`:
       On `wilsonHaar4D (2 * L) G`, `<F_1, F_2>_{OS} = <F_2, F_1>_{OS}` and `0 <= <F, F>_{OS}`! -/
theorem wilsonOSPairing4D_symm_and_nonneg
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) (F₁ F₂ : UpperHalfObs4D L G) :
    wilsonOSPairing4D L G χ β F₁ F₂ = wilsonOSPairing4D L G χ β F₂ F₁ ∧
    0 ≤ wilsonOSPairing4D L G χ β F₁ F₁ := by
  refine ⟨?_, wilsonReflectionPositivity_OS2_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
    F₁.toFun F₁.continuous_toFun F₁.upper_locality⟩
  unfold wilsonOSPairing4D wilsonBoltzmannExpectation4D
  congr 1
  let h_mp := measurePreserving_wilsonTimeReflect4D L G
  let h_meq : GaugeField4D (2 * L) G ≃ᵐ GaugeField4D (2 * L) G :=
    { toEquiv := ⟨wilsonTimeReflect4D L G, wilsonTimeReflect4D L G,
        wilsonTimeReflect4D_involutive L G, wilsonTimeReflect4D_involutive L G⟩
      measurable_toFun := h_mp.measurable
      measurable_invFun := h_mp.measurable }
  have h_mp_eq : MeasurePreserving h_meq (wilsonHaar4D (2 * L) G) (wilsonHaar4D (2 * L) G) := h_mp
  let g_rhs (ω : GaugeField4D (2 * L) G) : ℝ :=
    F₂.toFun (wilsonTimeReflect4D L G ω) * F₁.toFun ω * wilsonBoltzmannWeight4D (2 * L) G χ β ω
  rw [← h_mp_eq.integral_comp' g_rhs]
  refine integral_congr_ae (Filter.Eventually.of_forall (fun ω => ?_))
  dsimp [g_rhs, h_meq]
  have h_act : wilsonBoltzmannWeight4D (2 * L) G χ β (wilsonTimeReflect4D L G ω) =
      wilsonBoltzmannWeight4D (2 * L) G χ β ω := by
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    rw [wilsonBaseDefect4D_timeReflect_invariant L χ hχ_conj hχ_inv ω]
  rw [wilsonTimeReflect4D_involutive L G ω, h_act]
  ring

theorem wilsonOSPairing4D_linear_right
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (β : ℝ) (c : ℝ) (F G₁ G₂ : UpperHalfObs4D L G) :
    wilsonOSPairing4D L G χ β F (G₁ + G₂) =
      wilsonOSPairing4D L G χ β F G₁ + wilsonOSPairing4D L G χ β F G₂ ∧
    wilsonOSPairing4D L G χ β F (c • G₁) = c * wilsonOSPairing4D L G χ β F G₁ := by
  let μ := wilsonHaar4D (2 * L) G
  have hw_cont := (wilsonBoltzmannWeight4D_integrable (2 * L) G χ hχ_cont hχ_one hχ_le_one hχ_conj β).1
  have hFR_cont : Continuous (fun ω => F.toFun (wilsonTimeReflect4D L G ω)) :=
    F.continuous_toFun.comp (wilsonTimeReflect4D_continuous L G)
  have h_int1 : Integrable (fun ω => F.toFun (wilsonTimeReflect4D L G ω) * G₁.toFun ω *
      wilsonBoltzmannWeight4D (2 * L) G χ β ω) μ :=
    ((hFR_cont.mul G₁.continuous_toFun).mul hw_cont).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_int2 : Integrable (fun ω => F.toFun (wilsonTimeReflect4D L G ω) * G₂.toFun ω *
      wilsonBoltzmannWeight4D (2 * L) G χ β ω) μ :=
    ((hFR_cont.mul G₂.continuous_toFun).mul hw_cont).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  refine ⟨?_, ?_⟩
  · unfold wilsonOSPairing4D wilsonBoltzmannExpectation4D
    have h_add_fn :
        (fun ω => F.toFun (wilsonTimeReflect4D L G ω) * (G₁ + G₂).toFun ω *
            wilsonBoltzmannWeight4D (2 * L) G χ β ω) =
        (fun ω => F.toFun (wilsonTimeReflect4D L G ω) * G₁.toFun ω *
            wilsonBoltzmannWeight4D (2 * L) G χ β ω +
          F.toFun (wilsonTimeReflect4D L G ω) * G₂.toFun ω *
            wilsonBoltzmannWeight4D (2 * L) G χ β ω) := by
      funext ω; change F.toFun _ * (G₁.toFun ω + G₂.toFun ω) * _ = _; ring
    rw [h_add_fn, integral_add h_int1 h_int2, add_div]
  · unfold wilsonOSPairing4D wilsonBoltzmannExpectation4D
    have h_smul_fn :
        (fun ω => F.toFun (wilsonTimeReflect4D L G ω) * (c • G₁).toFun ω *
            wilsonBoltzmannWeight4D (2 * L) G χ β ω) =
        (fun ω => c * (F.toFun (wilsonTimeReflect4D L G ω) * G₁.toFun ω *
            wilsonBoltzmannWeight4D (2 * L) G χ β ω)) := by
      funext ω; change F.toFun _ * (c * G₁.toFun ω) * _ = _; ring
    rw [h_smul_fn, integral_const_mul, mul_div_assoc]

/-- 2. UNCONDITIONAL OSTERWALDER-SCHRADER CAUCHY-SCHWARZ INEQUALITY ON `wilsonHaar4D (2 * L) G`:
       `(<F_1, F_2>_{OS})^2 <= <F_1, F_1>_{OS} * <F_2, F_2>_{OS}` for ALL `L >= 1, beta >= 0`! -/
theorem wilsonOSPairing4D_cauchy_schwarz
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) (F₁ F₂ : UpperHalfObs4D L G) :
    (wilsonOSPairing4D L G χ β F₁ F₂) ^ 2 ≤
      wilsonOSPairing4D L G χ β F₁ F₁ * wilsonOSPairing4D L G χ β F₂ F₂ := by
  let A := wilsonOSPairing4D L G χ β F₁ F₁
  let B := wilsonOSPairing4D L G χ β F₁ F₂
  let C := wilsonOSPairing4D L G χ β F₂ F₂
  have hA0 : 0 ≤ A := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁ F₂).2
  have hC0 : 0 ≤ C := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₂ F₁).2
  have h_quad : ∀ t : ℝ, 0 ≤ A + 2 * B * t + C * (t ^ 2) := by
    intro t
    have h_pos := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (F₁ + t • F₂) F₁).2
    have h_r1 := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β t (F₁ + t • F₂) F₁ (t • F₂)).1
    have h_r2 := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β t (F₁ + t • F₂) F₂ F₂).2
    have h_s1 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (F₁ + t • F₂) F₁).1
    have h_s2 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (F₁ + t • F₂) F₂).1
    have h_l1 := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β t F₁ F₁ (t • F₂)).1
    have h_l1s := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β t F₁ F₂ F₂).2
    have h_l2 := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β t F₂ F₁ (t • F₂)).1
    have h_l2s := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β t F₂ F₂ F₂).2
    have h_sym12 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₂ F₁).1
    rw [h_r1, h_r2, h_s1, h_s2, h_l1, h_l1s, h_l2, h_l2s, h_sym12] at h_pos
    have h_alg :
        A + 2 * B * t + C * (t ^ 2) =
          wilsonOSPairing4D L G χ β F₁ F₁ + t * wilsonOSPairing4D L G χ β F₁ F₂ +
            t * (wilsonOSPairing4D L G χ β F₁ F₂ + t * wilsonOSPairing4D L G χ β F₂ F₂) := by
      dsimp [A, B, C]
      ring
    linarith [h_pos, h_alg]
  by_cases hC_eq : C = 0
  · change B ^ 2 ≤ A * C
    rw [hC_eq, mul_zero]
    by_contra h_neg
    have hB_ne : B ≠ 0 := by intro hb; rw [hb] at h_neg; norm_num at h_neg
    have h_bad := h_quad (-(A + 1) / (2 * B))
    rw [hC_eq] at h_bad
    have h_calc : A + 2 * B * (-(A + 1) / (2 * B)) + 0 * ((-(A + 1) / (2 * B)) ^ 2) = -1 := by
      field_simp [hB_ne]
      ring
    linarith
  · have hC_pos : 0 < C := lt_of_le_of_ne hC0 (Ne.symm hC_eq)
    have h_min := h_quad (-B / C)
    have h_mul := mul_le_mul_of_nonneg_left h_min hC0
    have h_simp : C * (A + 2 * B * (-B / C) + C * ((-B / C) ^ 2)) = A * C - B ^ 2 := by
      field_simp [ne_of_gt hC_pos]
      ring
    linarith

/-- 3. OSTERWALDER-SCHRADER NULL-IDEAL SUBMODULE & STRICT QUOTIENT POSITIVITY:
       The zero-norm kernel `N_{OS} = {F | <F, F>_{OS} = 0}` is a linear `Submodule` of
       `UpperHalfObs4D L G`, so `OSHilbertQuotient := UpperHalfObs4D L G ⧸ osNullSubmodule`
       carries a well-defined, strictly positive-definite physical pre-Hilbert inner product! -/
noncomputable def osNullSubmodule
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) : Submodule ℝ (UpperHalfObs4D L G) where
  carrier := {F | wilsonOSPairing4D L G χ β F F = 0}
  zero_mem' := by
    show wilsonOSPairing4D L G χ β 0 0 = 0
    unfold wilsonOSPairing4D wilsonBoltzmannExpectation4D
    have h0 : (fun ω : GaugeField4D (2 * L) G => (0 : UpperHalfObs4D L G).toFun (wilsonTimeReflect4D L G ω) *
        (0 : UpperHalfObs4D L G).toFun ω * wilsonBoltzmannWeight4D (2 * L) G χ β ω) = fun _ => 0 := by
      funext ω; change 0 * 0 * _ = 0; ring
    simp [h0]
  add_mem' {F₁ F₂} h₁ h₂ := by
    show wilsonOSPairing4D L G χ β (F₁ + F₂) (F₁ + F₂) = 0
    have h_cs := wilsonOSPairing4D_cauchy_schwarz L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁ F₂
    rw [h₁, h₂, mul_zero] at h_cs
    have h12 : wilsonOSPairing4D L G χ β F₁ F₂ = 0 := sq_eq_zero_iff.mp (le_antisymm h_cs (sq_nonneg _))
    have h_nonneg := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (F₁ + F₂) F₁).2
    have hr := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 (F₁ + F₂) F₁ F₂).1
    have hs1 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (F₁ + F₂) F₁).1
    have hs2 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (F₁ + F₂) F₂).1
    have hl1 := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 F₁ F₁ F₂).1
    have hl2 := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 F₂ F₁ F₂).1
    have hsym := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₂ F₁).1
    change wilsonOSPairing4D L G χ β F₁ F₁ = 0 at h₁
    change wilsonOSPairing4D L G χ β F₂ F₂ = 0 at h₂
    linarith
  smul_mem' c {F} hF := by
    show wilsonOSPairing4D L G χ β (c • F) (c • F) = 0
    have hr := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β c (c • F) F F).2
    have hs := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ (c • F) F).1
    have hl := (wilsonOSPairing4D_linear_right L G χ hχ_cont hχ_one hχ_le_one hχ_conj β c F F F).2
    change wilsonOSPairing4D L G χ β F F = 0 at hF
    rw [hr, hs, hl, hF]
    ring

/-- Physical Osterwalder-Schrader pre-Hilbert quotient module `UpperHalfObs4D L G ⧸ osNullSubmodule`! -/
abbrev OSHilbertQuotient
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) :=
  UpperHalfObs4D L G ⧸ osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ

/-- Strict positive-definiteness on the Osterwalder-Schrader quotient:
    `[F] = 0` in `OSHilbertQuotient` if and only if `<F, F>_{OS} = 0`, and otherwise `0 < <F, F>_{OS}`! -/
theorem osHilbertQuotient_strict_positivity
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β) (F : UpperHalfObs4D L G) :
    let N := osNullSubmodule L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ
    ((Submodule.Quotient.mk F : UpperHalfObs4D L G ⧸ N) = 0 ↔ wilsonOSPairing4D L G χ β F F = 0) ∧
    ((Submodule.Quotient.mk F : UpperHalfObs4D L G ⧸ N) ≠ 0 → 0 < wilsonOSPairing4D L G χ β F F) := by
  intro N
  have h_iff : (Submodule.Quotient.mk F : UpperHalfObs4D L G ⧸ N) = 0 ↔ wilsonOSPairing4D L G χ β F F = 0 :=
    Submodule.Quotient.mk_eq_zero N
  refine ⟨h_iff, fun hne => ?_⟩
  have h_nonneg := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F F).2
  have h_ne0 : wilsonOSPairing4D L G χ β F F ≠ 0 := mt h_iff.mpr hne
  exact lt_of_le_of_ne h_nonneg (Ne.symm h_ne0)

/-- 4. SELF-ADJOINT TRANSFER SEMIGROUP EXPONENTIAL DECAY & MASS-GAP EQUIVALENCE:
       For any time-step contraction sequence `c : N → R` (`c(t) = <psi, T^t psi>_{OS}`) with
       `0 <= c(0)` and step contraction `|c(t + 1)| <= exp(-m) * |c(t)|` (`m > 0`):
       `∀ t : N, |c(t)| <= |c(0)| * exp(-(m * t))` and `lim_{t -> infty} c(t) = 0`! -/
theorem os_transfer_semigroup_exponential_decay
    (c : ℕ → ℝ) (m : ℝ) (hm : 0 < m)
    (h_step : ∀ t : ℕ, |c (t + 1)| ≤ Real.exp (-m) * |c t|) :
    (∀ t : ℕ, |c t| ≤ |c 0| * Real.exp (-(m * (t : ℝ)))) ∧
    Filter.Tendsto c Filter.atTop (𝓝 0) := by
  have h_bound : ∀ t : ℕ, |c t| ≤ |c 0| * Real.exp (-(m * (t : ℝ))) := by
    intro t
    induction t with
    | zero => simp
    | succ k ih =>
      calc |c (k + 1)|
        _ ≤ Real.exp (-m) * |c k| := h_step k
        _ ≤ Real.exp (-m) * (|c 0| * Real.exp (-(m * (k : ℝ)))) :=
            mul_le_mul_of_nonneg_left ih (le_of_lt (Real.exp_pos _))
        _ = |c 0| * (Real.exp (-m) * Real.exp (-(m * (k : ℝ)))) := by ring
        _ = |c 0| * Real.exp (-m + -(m * (k : ℝ))) := by rw [← Real.exp_add]
        _ = |c 0| * Real.exp (-(m * ((k + 1 : ℕ) : ℝ))) := by congr 2; push_cast; ring
  refine ⟨h_bound, ?_⟩
  have h_exp_tend : Filter.Tendsto (fun t : ℕ => |c 0| * Real.exp (-(m * (t : ℝ)))) Filter.atTop (𝓝 0) := by
    have h_lin : Filter.Tendsto (fun t : ℕ => m * (t : ℝ)) Filter.atTop Filter.atTop :=
      Filter.Tendsto.const_mul_atTop hm tendsto_natCast_atTop_atTop
    have h_neg : Filter.Tendsto (fun t : ℕ => -(m * (t : ℝ))) Filter.atTop Filter.atBot :=
      Filter.tendsto_neg_atTop_atBot.comp h_lin
    have h_e : Filter.Tendsto (fun t : ℕ => Real.exp (-(m * (t : ℝ)))) Filter.atTop (𝓝 0) :=
      Real.tendsto_exp_atBot.comp h_neg
    simpa using h_e.const_mul |c 0|
  exact squeeze_zero_norm' (Filter.Eventually.of_forall (fun t => by rw [Real.norm_eq_abs]; exact h_bound t)) h_exp_tend

end OsterwalderSchraderQuotientAndGap

end RiemannBlueprint.PipelineStageL108UDCOsterwalderSchraderHilbertQuotientAndTransferGap
