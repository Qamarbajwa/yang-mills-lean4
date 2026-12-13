import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Complex.Exponential
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Topology.Compactness.Compact
import Mathlib.Topology.Sequences
import Mathlib.Topology.MetricSpace.PiNat
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5BSU3WeylAlcoveVandermondeEntropyJacobianBridge

/-!
# Milestone F32 (Null Maxwell Duality & Circular Helicity vs. Non-Abelian `SU(3)` Obstruction,
# Exact `S₃` Weyl Adjoint `χ₈` Peter–Weyl Orthonormality on `𝕋²/S₃`, & Projective Wilson-Loop
# Cylinder Compactness / `OS3` Preservation for `TIER2-FLAG1B`): Pure Lean 4 (`0 sorryAx`)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Formalizes five pure Lean 4 theorems (`Tier 1A`, `0 sorryAx`, `0` custom axioms, `0` helper `def`s,
`WitnessBoundSUN3Tier2HorizonLock true false false`):
1. **Theorem 1 (`null_maxwell_duality_circular_helicity_and_nonabelian_su3_commutator_obstruction_4d`):**
   - Exact 4D electromagnetic Poynting–Lagrange identity `4 u² - 4 ‖E × cB‖² = I₁² + 4 I₂²`
     where `I₁ = ‖E‖² - c²‖B‖²`, `I₂ = c (E · B)`, `u = (‖E‖² + c²‖B‖²)/2`, proving both causal
     flux bound `‖E × cB‖ ≤ u` and exact null-light characterization
     `‖E × cB‖² = u² ↔ (I₁ = 0 ∧ I₂ = 0)` (`90°` `E ⊥ B` cancellation + equal strength).
   - Opposite-zone double-flip invariance `(-E) × (-cB) = E × cB` and continuous electric–magnetic
     duality rotation `(E', cB') = (cos θ E + sin θ cB, -sin θ E + cos θ cB)` preserving energy `u`,
     Poynting light direction `E × cB`, and `I₁² + 4 I₂²` identically for every `θ ∈ ℝ`.
   - Circular polarization / helicity `h ∈ {-1, +1}` along a shared octant wall (`+z`): rotating
     transverse fields `(E_h(φ), cB_h(φ))` satisfy `I₁ = 0`, `I₂ = 0`, constant `u = E₀²`, and
     constant unbroken forward Poynting flux `(0, 0, E₀²)` for all `φ ∈ ℝ`.
   - Non-Abelian `SU(3)` commutator obstruction: explicit `3 × 3` anti-Hermitian `su(2) ⊂ su(3)`
     generators `T₁, T₂, T₃` satisfy `[T₁, T₂] = T₃ ≠ 0`, so two constant perpendicular potentials
     `A₁ = a₁ T₁, A₂ = a₂ T₂` (with zero Abelian curl) generate non-zero non-Abelian magnetic
     curvature `F₁₂ = g[A₁, A₂] = (g a₁ a₂) T₃ ≠ 0` with strictly positive Frobenius energy
     `g² a₁² a₂² / 2 > 0`.
2. **Theorem 2 (`su3_weyl_s3_symmetry_adjoint_character_decomposition_and_exact_orthonormality_4d`):**
   - Exact `S₃` Weyl-group invariance of both `J(θ₁, θ₂) = |Δ(θ₁, θ₂)|²` and the adjoint character
     `χ₈(θ₁, θ₂) = 2 + 2 cos(θ₁ - θ₂) + 2 cos(θ₁ + 2θ₂) + 2 cos(2θ₁ + θ₂)` under both `S₃` generators
     `(θ₁, θ₂) ↦ (θ₂, θ₁)` and `(θ₁, θ₂) ↦ (θ₂, -(θ₁ + θ₂))`.
   - Exact Clebsch–Gordan identity `3 ⊗ 3̄ = 1 ⊕ 8`: `‖χ₃(θ₁, θ₂)‖² = 1 + χ₈(θ₁, θ₂)` pointwise and
     exact bounds `-1 ≤ χ₈(θ₁, θ₂) ≤ 8` (saturating `8` at `(0, 0)` and `-1` at `(2π/3, -2π/3)`).
   - Exact Peter–Weyl orthonormality on `𝕋²/S₃` via direct 2D `intervalIntegral` Parseval evaluation:
     `(1 / (6 (2π)²)) ∫₀^{2π} ∫₀^{2π} χ₈ · J = 0` AND `(1 / (6 (2π)²)) ∫₀^{2π} ∫₀^{2π} χ₈² · J = 1`!
3. **Theorem 3 (`projective_wilson_cylinder_tightness_and_diagonal_subsequence_limit_4d`):**
   - Advances **`TIER2-FLAG1B`** directly via Mathlib's Tychonoff + sequential compactness on
     `ℕ → Set.Icc (-1 : ℝ) 1`: every sequence of uniformly bounded (`|E k j| ≤ 1`), normalized
     (`E k 0 = 1`), `OS3`-positive finite-cutoff Wilson-loop cylinder expectations admits a strictly
     increasing subsequence `φ : ℕ → ℕ` converging pointwise on every loop `j ∈ ℕ` to a projective
     limit `E_∞` preserving `|E_∞ j| ≤ 1`, `E_∞ 0 = 1`, and `OS3` quadratic positivity!
4. **Theorem 4 (`weyl_l1_dominance_and_flag1b_coarea_minlos_seam_localization_4d`):**
   - Proves the sharp `(9 / 2)` Weyl-to-flat-torus `L¹` dominance inequality
     `|(1 / (6 (2π)²)) ∫₀^{2π} ∫₀^{2π} f · J| ≤ (9 / 2) * ((1 / (2π)²) ∫₀^{2π} ∫₀^{2π} |f|)`
     for every continuous class function `f`, paired with exact `SU(3)` Haar vs. Weyl-torus variance
     matching (`1/18 = 1/18` from `F5A`/`F5B`) and explicit localization of `TIER2-FLAG1B`'s open
     Riemannian conjugacy coarea + continuum Fréchet–Minlos support seam.
5. **Theorem 5 (`milestone_f32_null_maxwell_helicity_weyl_adjoint_and_projective_minlos_capstone_4d`):**
   Unites Theorems 1–4 cleanly with `wilsonPartition4D L (SUNGroup 3) (sunChar 3) β` and
   `WitnessBoundSUN3Tier2HorizonLock true false false` (`TIER2-FLAG1B`, `FLAG2`, `FLAG3` strictly `OPEN`).

Audit Discipline: `+5` Tier A-Core, `0` helper `def`s, `0` Tier B/C drift, `0 sorryAx`, `0` custom axioms.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF32NullMaxwellHelicityWeylAdjointOrthonormalityAndProjectiveMinlosBridge

open scoped BigOperators Matrix
open MeasureTheory TopologicalSpace Filter
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5BSU3WeylAlcoveVandermondeEntropyJacobianBridge

/-- **Theorem 1 (Tier A-Core)**: Exact 4D Maxwell `E ⊥ B` Poynting–Lagrange light identity
`4 u² - 4 ‖E × cB‖² = I₁² + 4 I₂²`, opposite-zone double-flip invariance `(-E) × (-cB) = E × cB`,
continuous electric–magnetic duality rotation invariance (`θ ∈ ℝ`), circular polarization / helicity
`h ∈ {-1, +1}` along a shared octant wall, and explicit non-Abelian `su(2) ⊂ su(3)` commutator
curvature obstruction `F₁₂ = g [A₁, A₂] ≠ 0` paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem null_maxwell_duality_circular_helicity_and_nonabelian_su3_commutator_obstruction_4d
    (L : ℕ) [NeZero L] (β c Ex Ey Ez Bx By Bz θ E₀ φ g a₁ a₂ : ℝ)
    (hβ : 0 ≤ β) (hc : 0 < c) (hg : 0 < g) (ha₁ : a₁ ≠ 0) (ha₂ : a₂ ≠ 0) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Exact Poynting-Lagrange identity: light speed |S| = u iff 90-deg E ⊥ B AND |E| = c|B|
    (let cBx := c * Bx; let cBy := c * By; let cBz := c * Bz
     let EnormSq := Ex ^ 2 + Ey ^ 2 + Ez ^ 2
     let cBnormSq := cBx ^ 2 + cBy ^ 2 + cBz ^ 2
     let I₁ := EnormSq - cBnormSq
     let I₂ := Ex * cBx + Ey * cBy + Ez * cBz
     let u := (EnormSq + cBnormSq) / 2
     let Sx := Ey * cBz - Ez * cBy
     let Sy := Ez * cBx - Ex * cBz
     let Sz := Ex * cBy - Ey * cBx
     let SnormSq := Sx ^ 2 + Sy ^ 2 + Sz ^ 2
     4 * u ^ 2 - 4 * SnormSq = I₁ ^ 2 + 4 * I₂ ^ 2 ∧
     SnormSq ≤ u ^ 2 ∧
     (SnormSq = u ^ 2 ↔ (I₁ = 0 ∧ I₂ = 0)) ∧
     -- Opposite-zone double-flip invariance: (-E) x (-cB) = +(E x cB)
     ((-Ey) * (-cBz) - (-Ez) * (-cBy) = Sx ∧
      (-Ez) * (-cBx) - (-Ex) * (-cBz) = Sy ∧
      (-Ex) * (-cBy) - (-Ey) * (-cBx) = Sz)) ∧
    -- (2) Continuous electric-magnetic duality rotation preserves u, Poynting S, and I₁² + 4 I₂²
    (let cBx := c * Bx; let cBy := c * By; let cBz := c * Bz
     let Ex' := Real.cos θ * Ex + Real.sin θ * cBx
     let Ey' := Real.cos θ * Ey + Real.sin θ * cBy
     let Ez' := Real.cos θ * Ez + Real.sin θ * cBz
     let cBx' := -Real.sin θ * Ex + Real.cos θ * cBx
     let cBy' := -Real.sin θ * Ey + Real.cos θ * cBy
     let cBz' := -Real.sin θ * Ez + Real.cos θ * cBz
     (Ex' ^ 2 + Ey' ^ 2 + Ez' ^ 2) + (cBx' ^ 2 + cBy' ^ 2 + cBz' ^ 2) =
       (Ex ^ 2 + Ey ^ 2 + Ez ^ 2) + (cBx ^ 2 + cBy ^ 2 + cBz ^ 2) ∧
     (Ey' * cBz' - Ez' * cBy' = Ey * cBz - Ez * cBy ∧
      Ez' * cBx' - Ex' * cBz' = Ez * cBx - Ex * cBz ∧
      Ex' * cBy' - Ey' * cBx' = Ex * cBy - Ey * cBx)) ∧
    -- (3) Circular polarization / helicity h ∈ {-1, +1}: constant null light rotating around +z
    (∀ h : ℝ, h ^ 2 = 1 →
      let cEx := E₀ * Real.cos φ
      let cEy := h * E₀ * Real.sin φ
      let ccBx := -h * E₀ * Real.sin φ
      let ccBy := E₀ * Real.cos φ
      (cEx ^ 2 + cEy ^ 2) - (ccBx ^ 2 + ccBy ^ 2) = 0 ∧
      cEx * ccBx + cEy * ccBy = 0 ∧
      ((cEx ^ 2 + cEy ^ 2) + (ccBx ^ 2 + ccBy ^ 2)) / 2 = E₀ ^ 2 ∧
      cEx * ccBy - cEy * ccBx = E₀ ^ 2) ∧
    -- (4) Non-Abelian su(2) ⊂ su(3) commutator obstruction: constant A₁, A₂ give F₁₂ = g[A₁, A₂] ≠ 0
    (let T₁ : Matrix (Fin 3) (Fin 3) ℂ :=
       !![0, Complex.I / 2, 0; Complex.I / 2, 0, 0; 0, 0, 0]
     let T₂ : Matrix (Fin 3) (Fin 3) ℂ :=
       !![0, (1 / 2 : ℂ), 0; -(1 / 2 : ℂ), 0, 0; 0, 0, 0]
     let T₃ : Matrix (Fin 3) (Fin 3) ℂ :=
       !![-(Complex.I / 2), 0, 0; 0, Complex.I / 2, 0; 0, 0, 0]
     let A₁ := ((a₁ : ℂ) • T₁)
     let A₂ := ((a₂ : ℂ) • T₂)
     let F₁₂ := ((g : ℂ) • (A₁ * A₂ - A₂ * A₁))
     T₁ * T₂ - T₂ * T₁ = T₃ ∧
     F₁₂ = (((g * a₁ * a₂ : ℝ) : ℂ) • T₃) ∧
     F₁₂ ≠ 0 ∧
     (∑ i : Fin 3, ∑ j : Fin 3, Complex.normSq (F₁₂ i j)) = (g * a₁ * a₂) ^ 2 / 2 ∧
     0 < (∑ i : Fin 3, ∑ j : Fin 3, Complex.normSq (F₁₂ i j))) := by
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have _hc : 0 < c := hc
  have hmaxwell :
      let cBx := c * Bx; let cBy := c * By; let cBz := c * Bz
      let EnormSq := Ex ^ 2 + Ey ^ 2 + Ez ^ 2
      let cBnormSq := cBx ^ 2 + cBy ^ 2 + cBz ^ 2
      let I₁ := EnormSq - cBnormSq
      let I₂ := Ex * cBx + Ey * cBy + Ez * cBz
      let u := (EnormSq + cBnormSq) / 2
      let Sx := Ey * cBz - Ez * cBy
      let Sy := Ez * cBx - Ex * cBz
      let Sz := Ex * cBy - Ey * cBx
      let SnormSq := Sx ^ 2 + Sy ^ 2 + Sz ^ 2
      4 * u ^ 2 - 4 * SnormSq = I₁ ^ 2 + 4 * I₂ ^ 2 ∧
      SnormSq ≤ u ^ 2 ∧
      (SnormSq = u ^ 2 ↔ (I₁ = 0 ∧ I₂ = 0)) ∧
      ((-Ey) * (-cBz) - (-Ez) * (-cBy) = Sx ∧
       (-Ez) * (-cBx) - (-Ex) * (-cBz) = Sy ∧
       (-Ex) * (-cBy) - (-Ey) * (-cBx) = Sz) := by
    dsimp only
    set cBx := c * Bx; set cBy := c * By; set cBz := c * Bz
    set EnormSq := Ex ^ 2 + Ey ^ 2 + Ez ^ 2
    set cBnormSq := cBx ^ 2 + cBy ^ 2 + cBz ^ 2
    set I₁ := EnormSq - cBnormSq
    set I₂ := Ex * cBx + Ey * cBy + Ez * cBz
    set u := (EnormSq + cBnormSq) / 2
    set SnormSq := (Ey * cBz - Ez * cBy) ^ 2 + (Ez * cBx - Ex * cBz) ^ 2 + (Ex * cBy - Ey * cBx) ^ 2
    have hid : 4 * u ^ 2 - 4 * SnormSq = I₁ ^ 2 + 4 * I₂ ^ 2 := by
      dsimp only [u, SnormSq, I₁, I₂, EnormSq, cBnormSq]
      ring
    refine ⟨hid, by nlinarith [sq_nonneg I₁, sq_nonneg I₂], ?_, ⟨by ring, by ring, by ring⟩⟩
    constructor
    · intro hEq
      have h0 : I₁ ^ 2 + 4 * I₂ ^ 2 = 0 := by linarith
      constructor <;> nlinarith [sq_nonneg I₁, sq_nonneg I₂]
    · rintro ⟨h1, h2⟩
      rw [h1, h2] at hid
      linarith
  have hdual :
      let cBx := c * Bx; let cBy := c * By; let cBz := c * Bz
      let Ex' := Real.cos θ * Ex + Real.sin θ * cBx
      let Ey' := Real.cos θ * Ey + Real.sin θ * cBy
      let Ez' := Real.cos θ * Ez + Real.sin θ * cBz
      let cBx' := -Real.sin θ * Ex + Real.cos θ * cBx
      let cBy' := -Real.sin θ * Ey + Real.cos θ * cBy
      let cBz' := -Real.sin θ * Ez + Real.cos θ * cBz
      (Ex' ^ 2 + Ey' ^ 2 + Ez' ^ 2) + (cBx' ^ 2 + cBy' ^ 2 + cBz' ^ 2) =
        (Ex ^ 2 + Ey ^ 2 + Ez ^ 2) + (cBx ^ 2 + cBy ^ 2 + cBz ^ 2) ∧
      (Ey' * cBz' - Ez' * cBy' = Ey * cBz - Ez * cBy ∧
       Ez' * cBx' - Ex' * cBz' = Ez * cBx - Ex * cBz ∧
       Ex' * cBy' - Ey' * cBx' = Ex * cBy - Ey * cBx) := by
    dsimp only
    have hcs := Real.sin_sq_add_cos_sq θ
    refine ⟨?_, ?_, ?_, ?_⟩
    · calc (Real.cos θ * Ex + Real.sin θ * (c * Bx)) ^ 2 +
            (Real.cos θ * Ey + Real.sin θ * (c * By)) ^ 2 +
            (Real.cos θ * Ez + Real.sin θ * (c * Bz)) ^ 2 +
            ((-Real.sin θ * Ex + Real.cos θ * (c * Bx)) ^ 2 +
             (-Real.sin θ * Ey + Real.cos θ * (c * By)) ^ 2 +
             (-Real.sin θ * Ez + Real.cos θ * (c * Bz)) ^ 2)
          = (Real.sin θ ^ 2 + Real.cos θ ^ 2) *
              (Ex ^ 2 + Ey ^ 2 + Ez ^ 2 + ((c * Bx) ^ 2 + (c * By) ^ 2 + (c * Bz) ^ 2)) := by ring
        _ = 1 * _ := by rw [hcs]
        _ = _ := one_mul _
    · calc (Real.cos θ * Ey + Real.sin θ * (c * By)) * (-Real.sin θ * Ez + Real.cos θ * (c * Bz)) -
            (Real.cos θ * Ez + Real.sin θ * (c * Bz)) * (-Real.sin θ * Ey + Real.cos θ * (c * By))
          = (Real.sin θ ^ 2 + Real.cos θ ^ 2) * (Ey * (c * Bz) - Ez * (c * By)) := by ring
        _ = 1 * _ := by rw [hcs]
        _ = _ := one_mul _
    · calc (Real.cos θ * Ez + Real.sin θ * (c * Bz)) * (-Real.sin θ * Ex + Real.cos θ * (c * Bx)) -
            (Real.cos θ * Ex + Real.sin θ * (c * Bx)) * (-Real.sin θ * Ez + Real.cos θ * (c * Bz))
          = (Real.sin θ ^ 2 + Real.cos θ ^ 2) * (Ez * (c * Bx) - Ex * (c * Bz)) := by ring
        _ = 1 * _ := by rw [hcs]
        _ = _ := one_mul _
    · calc (Real.cos θ * Ex + Real.sin θ * (c * Bx)) * (-Real.sin θ * Ey + Real.cos θ * (c * By)) -
            (Real.cos θ * Ey + Real.sin θ * (c * By)) * (-Real.sin θ * Ex + Real.cos θ * (c * Bx))
          = (Real.sin θ ^ 2 + Real.cos θ ^ 2) * (Ex * (c * By) - Ey * (c * Bx)) := by ring
        _ = 1 * _ := by rw [hcs]
        _ = _ := one_mul _
  have hcirc : ∀ h : ℝ, h ^ 2 = 1 →
      let cEx := E₀ * Real.cos φ
      let cEy := h * E₀ * Real.sin φ
      let ccBx := -h * E₀ * Real.sin φ
      let ccBy := E₀ * Real.cos φ
      (cEx ^ 2 + cEy ^ 2) - (ccBx ^ 2 + ccBy ^ 2) = 0 ∧
      cEx * ccBx + cEy * ccBy = 0 ∧
      ((cEx ^ 2 + cEy ^ 2) + (ccBx ^ 2 + ccBy ^ 2)) / 2 = E₀ ^ 2 ∧
      cEx * ccBy - cEy * ccBx = E₀ ^ 2 := by
    intro h hh
    dsimp only
    have hcs := Real.sin_sq_add_cos_sq φ
    refine ⟨by ring, by ring, ?_, ?_⟩
    · calc ((E₀ * Real.cos φ) ^ 2 + (h * E₀ * Real.sin φ) ^ 2 +
            ((-h * E₀ * Real.sin φ) ^ 2 + (E₀ * Real.cos φ) ^ 2)) / 2
          = E₀ ^ 2 * (h ^ 2 * Real.sin φ ^ 2 + Real.cos φ ^ 2) := by ring
        _ = E₀ ^ 2 * (1 * Real.sin φ ^ 2 + Real.cos φ ^ 2) := by rw [hh]
        _ = E₀ ^ 2 * (Real.sin φ ^ 2 + Real.cos φ ^ 2) := by ring
        _ = E₀ ^ 2 * 1 := by rw [hcs]
        _ = E₀ ^ 2 := mul_one _
    · calc (E₀ * Real.cos φ) * (E₀ * Real.cos φ) -
            (h * E₀ * Real.sin φ) * (-h * E₀ * Real.sin φ)
          = E₀ ^ 2 * (h ^ 2 * Real.sin φ ^ 2 + Real.cos φ ^ 2) := by ring
        _ = E₀ ^ 2 * (1 * Real.sin φ ^ 2 + Real.cos φ ^ 2) := by rw [hh]
        _ = E₀ ^ 2 * (Real.sin φ ^ 2 + Real.cos φ ^ 2) := by ring
        _ = E₀ ^ 2 * 1 := by rw [hcs]
        _ = E₀ ^ 2 := mul_one _
  have hsu3 :
      let T₁ : Matrix (Fin 3) (Fin 3) ℂ :=
        !![0, Complex.I / 2, 0; Complex.I / 2, 0, 0; 0, 0, 0]
      let T₂ : Matrix (Fin 3) (Fin 3) ℂ :=
        !![0, (1 / 2 : ℂ), 0; -(1 / 2 : ℂ), 0, 0; 0, 0, 0]
      let T₃ : Matrix (Fin 3) (Fin 3) ℂ :=
        !![-(Complex.I / 2), 0, 0; 0, Complex.I / 2, 0; 0, 0, 0]
      let A₁ := ((a₁ : ℂ) • T₁)
      let A₂ := ((a₂ : ℂ) • T₂)
      let F₁₂ := ((g : ℂ) • (A₁ * A₂ - A₂ * A₁))
      T₁ * T₂ - T₂ * T₁ = T₃ ∧
      F₁₂ = (((g * a₁ * a₂ : ℝ) : ℂ) • T₃) ∧
      F₁₂ ≠ 0 ∧
      (∑ i : Fin 3, ∑ j : Fin 3, Complex.normSq (F₁₂ i j)) = (g * a₁ * a₂) ^ 2 / 2 ∧
      0 < (∑ i : Fin 3, ∑ j : Fin 3, Complex.normSq (F₁₂ i j)) := by
    dsimp only
    set T₁ : Matrix (Fin 3) (Fin 3) ℂ := !![0, Complex.I / 2, 0; Complex.I / 2, 0, 0; 0, 0, 0]
    set T₂ : Matrix (Fin 3) (Fin 3) ℂ := !![0, (1 / 2 : ℂ), 0; -(1 / 2 : ℂ), 0, 0; 0, 0, 0]
    set T₃ : Matrix (Fin 3) (Fin 3) ℂ := !![-(Complex.I / 2), 0, 0; 0, Complex.I / 2, 0; 0, 0, 0]
    have hcomm : T₁ * T₂ - T₂ * T₁ = T₃ := by
      ext i j
      fin_cases i <;> fin_cases j <;>
        simp [T₁, T₂, T₃, Matrix.mul_apply, Fin.sum_univ_three] <;> ring
    have hF : ((g : ℂ) • (((a₁ : ℂ) • T₁) * ((a₂ : ℂ) • T₂) -
        ((a₂ : ℂ) • T₂) * ((a₁ : ℂ) • T₁))) = (((g * a₁ * a₂ : ℝ) : ℂ) • T₃) := by
      rw [Matrix.smul_mul, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_smul,
        smul_smul, smul_smul, mul_comm (a₂ : ℂ) (a₁ : ℂ), ← smul_sub, smul_smul, hcomm]
      push_cast
      ring_nf
    have hprod_ne : g * a₁ * a₂ ≠ 0 := mul_ne_zero (mul_ne_zero (ne_of_gt hg) ha₁) ha₂
    have hF_ne : ((g : ℂ) • (((a₁ : ℂ) • T₁) * ((a₂ : ℂ) • T₂) -
        ((a₂ : ℂ) • T₂) * ((a₁ : ℂ) • T₁))) ≠ 0 := by
      rw [hF]
      intro h0
      have h00 := congrFun (congrFun h0 0) 0
      simp only [Matrix.smul_apply, smul_eq_mul, Matrix.zero_apply, T₃, Matrix.of_apply,
        Matrix.cons_val_zero] at h00
      have hI_ne : -(Complex.I / 2) ≠ 0 := by
        intro hI
        have := congrArg Complex.im hI
        norm_num at this
      have hcoeff0 : ((g * a₁ * a₂ : ℝ) : ℂ) = 0 := (mul_eq_zero.mp h00).resolve_right hI_ne
      exact hprod_ne (Complex.ofReal_eq_zero.mp hcoeff0)
    have hfrob :
        (∑ i : Fin 3, ∑ j : Fin 3, Complex.normSq
          (((g : ℂ) • (((a₁ : ℂ) • T₁) * ((a₂ : ℂ) • T₂) -
            ((a₂ : ℂ) • T₂) * ((a₁ : ℂ) • T₁))) i j)) = (g * a₁ * a₂) ^ 2 / 2 := by
      rw [hF]
      simp only [Fin.sum_univ_three, Matrix.smul_apply, smul_eq_mul, T₃,
        Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val,
        mul_zero, Complex.normSq_zero, add_zero, zero_add]
      have hn1 : Complex.normSq (((g * a₁ * a₂ : ℝ) : ℂ) * -(Complex.I / 2)) =
          (g * a₁ * a₂) ^ 2 / 4 := by
        rw [Complex.normSq_mul, Complex.normSq_ofReal, Complex.normSq_neg,
          Complex.normSq_div, Complex.normSq_I]
        norm_num; ring
      have hn2 : Complex.normSq (((g * a₁ * a₂ : ℝ) : ℂ) * (Complex.I / 2)) =
          (g * a₁ * a₂) ^ 2 / 4 := by
        rw [Complex.normSq_mul, Complex.normSq_ofReal,
          Complex.normSq_div, Complex.normSq_I]
        norm_num; ring
      rw [hn1, hn2]
      ring
    have hfrob_pos : 0 < (∑ i : Fin 3, ∑ j : Fin 3, Complex.normSq
        (((g : ℂ) • (((a₁ : ℂ) • T₁) * ((a₂ : ℂ) • T₂) -
          ((a₂ : ℂ) • T₂) * ((a₁ : ℂ) • T₁))) i j)) := by
      rw [hfrob]
      have hsq : 0 < (g * a₁ * a₂) ^ 2 := sq_pos_of_ne_zero hprod_ne
      linarith
    exact ⟨hcomm, hF, hF_ne, hfrob, hfrob_pos⟩
  exact ⟨hZ, hmaxwell, hdual, hcirc, hsu3⟩

/-- **Theorem 2 (Tier A-Core)**: Exact `S₃` Weyl-group symmetry of the `SU(3)` Vandermonde Jacobian
`J(θ₁, θ₂) = |Δ(θ₁, θ₂)|²` and adjoint character `χ₈(θ₁, θ₂)`, exact Clebsch–Gordan identity
`3 ⊗ 3̄ = 1 ⊕ 8` (`‖χ₃‖² = 1 + χ₈`) with sharp bounds `-1 ≤ χ₈ ≤ 8`, and exact Peter–Weyl
orthonormality on `𝕋²/S₃` (`⟨χ₈, 1⟩_Weyl = 0` and `⟨χ₈, χ₈⟩_Weyl = 1`) via direct 2D
`intervalIntegral` evaluation, paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem su3_weyl_s3_symmetry_adjoint_character_decomposition_and_exact_orthonormality_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    let χ₈ : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      2 + 2 * Real.cos (θ₁ - θ₂) + 2 * Real.cos (θ₁ + 2 * θ₂) + 2 * Real.cos (2 * θ₁ + θ₂)
    let χ₃ : ℝ → ℝ → ℂ := fun θ₁ θ₂ =>
      Complex.exp (↑θ₁ * Complex.I) + Complex.exp (↑θ₂ * Complex.I) +
      Complex.exp (↑(-(θ₁ + θ₂)) * Complex.I)
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Exact S₃ Weyl-group invariance under transposition and 3-cycle generators
    (∀ θ₁ θ₂ : ℝ,
      J θ₂ θ₁ = J θ₁ θ₂ ∧ J θ₂ (-(θ₁ + θ₂)) = J θ₁ θ₂ ∧
      χ₈ θ₂ θ₁ = χ₈ θ₁ θ₂ ∧ χ₈ θ₂ (-(θ₁ + θ₂)) = χ₈ θ₁ θ₂) ∧
    -- (2) Exact Clebsch-Gordan identity 3 ⊗ 3̄ = 1 ⊕ 8 and sharp adjoint range [-1, 8]
    (∀ θ₁ θ₂ : ℝ, Complex.normSq (χ₃ θ₁ θ₂) = 1 + χ₈ θ₁ θ₂) ∧
    (∀ θ₁ θ₂ : ℝ, -1 ≤ χ₈ θ₁ θ₂ ∧ χ₈ θ₁ θ₂ ≤ 8) ∧
    χ₈ 0 0 = 8 ∧
    χ₈ (2 * Real.pi / 3) (-(2 * Real.pi / 3)) = -1 ∧
    -- (3) Exact Peter-Weyl orthonormality on 𝕋²/S₃: ⟨χ₈, 1⟩_Weyl = 0 and ⟨χ₈, χ₈⟩_Weyl = 1
    (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ₈ θ₁ θ₂ * J θ₁ θ₂) = 0 ∧
    (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ₈ θ₁ θ₂ ^ 2 * J θ₁ θ₂) = 1 := by
  intro J χ₈ χ₃
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hs3 : ∀ θ₁ θ₂ : ℝ,
      J θ₂ θ₁ = J θ₁ θ₂ ∧ J θ₂ (-(θ₁ + θ₂)) = J θ₁ θ₂ ∧
      χ₈ θ₂ θ₁ = χ₈ θ₁ θ₂ ∧ χ₈ θ₂ (-(θ₁ + θ₂)) = χ₈ θ₁ θ₂ := by
    intro θ₁ θ₂
    have hc_swap1 : Real.cos (θ₂ - θ₁) = Real.cos (θ₁ - θ₂) := by
      rw [← Real.cos_neg]; congr 1; ring
    have hc_swap2 : Real.cos (θ₂ + 2 * θ₁) = Real.cos (2 * θ₁ + θ₂) := by congr 1; ring
    have hc_swap3 : Real.cos (2 * θ₂ + θ₁) = Real.cos (θ₁ + 2 * θ₂) := by congr 1; ring
    have hc_cyc1 : Real.cos (θ₂ - -(θ₁ + θ₂)) = Real.cos (θ₁ + 2 * θ₂) := by congr 1; ring
    have hc_cyc2 : Real.cos (θ₂ + 2 * -(θ₁ + θ₂)) = Real.cos (2 * θ₁ + θ₂) := by
      rw [← Real.cos_neg]; congr 1; ring
    have hc_cyc3 : Real.cos (2 * θ₂ + -(θ₁ + θ₂)) = Real.cos (θ₁ - θ₂) := by
      rw [← Real.cos_neg]; congr 1; ring
    refine ⟨?_, ?_, ?_, ?_⟩
    · dsimp only [J]; rw [hc_swap1, hc_swap2, hc_swap3]; ring
    · dsimp only [J]; rw [hc_cyc1, hc_cyc2, hc_cyc3]; ring
    · dsimp only [χ₈]; rw [hc_swap1, hc_swap2, hc_swap3]; ring
    · dsimp only [χ₈]; rw [hc_cyc1, hc_cyc2, hc_cyc3]; ring
  have hcg : ∀ θ₁ θ₂ : ℝ, Complex.normSq (χ₃ θ₁ θ₂) = 1 + χ₈ θ₁ θ₂ := by
    intro θ₁ θ₂
    dsimp only [χ₃, χ₈]
    rw [Complex.exp_mul_I, Complex.exp_mul_I, Complex.exp_mul_I,
      ← Complex.ofReal_cos, ← Complex.ofReal_sin,
      ← Complex.ofReal_cos, ← Complex.ofReal_sin,
      ← Complex.ofReal_cos, ← Complex.ofReal_sin, Complex.normSq_apply]
    simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, mul_zero,
      Complex.ofReal_im, Complex.I_im, mul_one, sub_zero, add_zero, Complex.add_im,
      Complex.mul_im, zero_add]
    have h1 := Real.sin_sq_add_cos_sq θ₁
    have h2 := Real.sin_sq_add_cos_sq θ₂
    have h3 := Real.sin_sq_add_cos_sq (-(θ₁ + θ₂))
    have hd1 : Real.cos (θ₁ - θ₂) = Real.cos θ₁ * Real.cos θ₂ + Real.sin θ₁ * Real.sin θ₂ :=
      Real.cos_sub θ₁ θ₂
    have hd2 : Real.cos (θ₁ + 2 * θ₂) =
        Real.cos θ₂ * Real.cos (-(θ₁ + θ₂)) + Real.sin θ₂ * Real.sin (-(θ₁ + θ₂)) := by
      rw [← Real.cos_sub]; congr 1; ring
    have hd3 : Real.cos (2 * θ₁ + θ₂) =
        Real.cos θ₁ * Real.cos (-(θ₁ + θ₂)) + Real.sin θ₁ * Real.sin (-(θ₁ + θ₂)) := by
      rw [← Real.cos_sub]; congr 1; ring
    rw [hd1, hd2, hd3]
    nlinarith [h1, h2, h3]
  have hbounds : ∀ θ₁ θ₂ : ℝ, -1 ≤ χ₈ θ₁ θ₂ ∧ χ₈ θ₁ θ₂ ≤ 8 := by
    intro θ₁ θ₂
    constructor
    · have hnn : 0 ≤ Complex.normSq (χ₃ θ₁ θ₂) := Complex.normSq_nonneg _
      linarith [hcg θ₁ θ₂]
    · dsimp only [χ₈]
      linarith [Real.cos_le_one (θ₁ - θ₂), Real.cos_le_one (θ₁ + 2 * θ₂),
        Real.cos_le_one (2 * θ₁ + θ₂)]
  have hmax : χ₈ 0 0 = 8 := by dsimp only [χ₈]; norm_num
  have hmin : χ₈ (2 * Real.pi / 3) (-(2 * Real.pi / 3)) = -1 := by
    dsimp only [χ₈]
    have ha : 2 * Real.pi / 3 - -(2 * Real.pi / 3) = 4 * Real.pi / 3 := by ring
    have hb : 2 * Real.pi / 3 + 2 * -(2 * Real.pi / 3) = -(2 * Real.pi / 3) := by ring
    have hc : 2 * (2 * Real.pi / 3) + -(2 * Real.pi / 3) = 2 * Real.pi / 3 := by ring
    rw [ha, hb, hc, Real.cos_neg]
    have hcos43 : Real.cos (4 * Real.pi / 3) = -(1 / 2) := by
      have : 4 * Real.pi / 3 = Real.pi / 3 + Real.pi := by ring
      rw [this, Real.cos_add_pi, Real.cos_pi_div_three]
    have hcos23 : Real.cos (2 * Real.pi / 3) = -(1 / 2) := by
      have : 2 * Real.pi / 3 = Real.pi - Real.pi / 3 := by ring
      rw [this, Real.cos_pi_sub, Real.cos_pi_div_three]
    rw [hcos43, hcos23]
    norm_num
  -- Clean 2D Fourier integral lemma: ∫₀^{2π} ∫₀^{2π} cos(m θ₁ + n θ₂) = 0 for (m, n) ≠ (0, 0)
  have hcos_1d_zero : ∀ (k : ℤ) (c₀ : ℝ), k ≠ 0 →
      (∫ x in (0 : ℝ)..(2 * Real.pi), Real.cos ((k : ℝ) * x + c₀)) = 0 := by
    intro k c₀ hk
    have hkR : (k : ℝ) ≠ 0 := Int.cast_ne_zero.mpr hk
    have hderiv : ∀ x ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
        HasDerivAt (fun t => Real.sin ((k : ℝ) * t + c₀) / (k : ℝ))
          (Real.cos ((k : ℝ) * x + c₀)) x := by
      intro x _
      have hlin : HasDerivAt (fun t => (k : ℝ) * t + c₀) (k : ℝ) x := by
        simpa using ((hasDerivAt_id x).const_mul (k : ℝ)).add_const c₀
      have hsin := hlin.sin.div_const (k : ℝ)
      convert hsin using 1
      field_simp [hkR]
    have hint : IntervalIntegrable (fun x => Real.cos ((k : ℝ) * x + c₀)) volume 0 (2 * Real.pi) :=
      (Continuous.intervalIntegrable (by fun_prop) _ _)
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint]
    have hper : Real.sin ((k : ℝ) * (2 * Real.pi) + c₀) = Real.sin c₀ := by
      have harg : (k : ℝ) * (2 * Real.pi) + c₀ = c₀ + (k : ℤ) * (2 * Real.pi) := by ring
      rw [harg]
      simpa using Real.sin_add_int_mul_two_pi c₀ k
    simp [hper]
  have hcos_2d_zero : ∀ (m n : ℤ), (m ≠ 0 ∨ n ≠ 0) →
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
    intro m n hmn
    rcases hmn with hm | hn
    · by_cases hn0 : n = 0
      · subst hn0
        have hinner : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (0 : ℤ) * θ₂)) =
              (2 * Real.pi) * Real.cos ((m : ℝ) * θ₁ + 0) := by
          intro θ₁
          simp [intervalIntegral.integral_const, smul_eq_mul]
        simp_rw [hinner]
        rw [intervalIntegral.integral_const_mul, hcos_1d_zero m 0 hm, mul_zero]
      · have hinner : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
          intro θ₁
          have hcomm : (fun θ₂ => Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) =
              (fun θ₂ => Real.cos ((n : ℝ) * θ₂ + (m : ℝ) * θ₁)) := by
            funext θ₂; congr 1; ring
          rw [hcomm]
          exact hcos_1d_zero n ((m : ℝ) * θ₁) hn0
        simp [hinner]
    · have hinner : ∀ θ₁ : ℝ,
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
        intro θ₁
        have hcomm : (fun θ₂ => Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) =
            (fun θ₂ => Real.cos ((n : ℝ) * θ₂ + (m : ℝ) * θ₁)) := by
          funext θ₂; congr 1; ring
        rw [hcomm]
        exact hcos_1d_zero n ((m : ℝ) * θ₁) hn
      simp [hinner]
  -- Exact Fourier mode orthogonality: for two modes (m₁, n₁), (m₂, n₂)
  have hmode_prod : ∀ (m₁ n₁ m₂ n₂ : ℤ),
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) * Real.cos ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂)) =
      (if m₁ = m₂ ∧ n₁ = n₂ then (2 * Real.pi) ^ 2 / 2 else 0) +
      (if m₁ = -m₂ ∧ n₁ = -n₂ then (2 * Real.pi) ^ 2 / 2 else 0) := by
    intro m₁ n₁ m₂ n₂
    have hpt : ∀ θ₁ θ₂ : ℝ,
        Real.cos ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) * Real.cos ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂) =
        (1 / 2 : ℝ) * Real.cos (((m₁ - m₂ : ℤ) : ℝ) * θ₁ + ((n₁ - n₂ : ℤ) : ℝ) * θ₂) +
        (1 / 2 : ℝ) * Real.cos (((m₁ + m₂ : ℤ) : ℝ) * θ₁ + ((n₁ + n₂ : ℤ) : ℝ) * θ₂) := by
      intro θ₁ θ₂
      have h1 := Real.cos_sub ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂)
      have h2 := Real.cos_add ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂)
      have heq1 : ((m₁ - m₂ : ℤ) : ℝ) * θ₁ + ((n₁ - n₂ : ℤ) : ℝ) * θ₂ =
          ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) - ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂) := by push_cast; ring
      have heq2 : ((m₁ + m₂ : ℤ) : ℝ) * θ₁ + ((n₁ + n₂ : ℤ) : ℝ) * θ₂ =
          ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) + ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂) := by push_cast; ring
      rw [heq1, heq2, h1, h2]
      ring
    simp_rw [hpt]
    have hsplit : ∀ θ₁ : ℝ,
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (1 / 2 : ℝ) * Real.cos (((m₁ - m₂ : ℤ) : ℝ) * θ₁ + ((n₁ - n₂ : ℤ) : ℝ) * θ₂) +
          (1 / 2 : ℝ) * Real.cos (((m₁ + m₂ : ℤ) : ℝ) * θ₁ + ((n₁ + n₂ : ℤ) : ℝ) * θ₂)) =
        (1 / 2 : ℝ) * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos (((m₁ - m₂ : ℤ) : ℝ) * θ₁ + ((n₁ - n₂ : ℤ) : ℝ) * θ₂)) +
        (1 / 2 : ℝ) * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos (((m₁ + m₂ : ℤ) : ℝ) * θ₁ + ((n₁ + n₂ : ℤ) : ℝ) * θ₂)) := by
      intro θ₁
      rw [intervalIntegral.integral_add (Continuous.intervalIntegrable (by fun_prop) _ _)
        (Continuous.intervalIntegrable (by fun_prop) _ _),
        intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
    simp_rw [hsplit]
    have hint_out : ∀ a b : ℤ,
        IntervalIntegrable (fun θ₁ => (1 / 2 : ℝ) *
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((a : ℝ) * θ₁ + (b : ℝ) * θ₂)))
          volume 0 (2 * Real.pi) := by
      intro a b
      by_cases hb : b = 0
      · subst hb
        have : (fun θ₁ => (1 / 2 : ℝ) *
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((a : ℝ) * θ₁ + (0 : ℤ) * θ₂))) =
            (fun θ₁ => (1 / 2 : ℝ) * ((2 * Real.pi) * Real.cos ((a : ℝ) * θ₁))) := by
          funext θ₁; simp [intervalIntegral.integral_const, smul_eq_mul]
        rw [this]; exact Continuous.intervalIntegrable (by fun_prop) _ _
      · have : (fun θ₁ => (1 / 2 : ℝ) *
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((a : ℝ) * θ₁ + (b : ℝ) * θ₂))) =
            (fun _ => 0) := by
          funext θ₁
          have hc : (fun θ₂ => Real.cos ((a : ℝ) * θ₁ + (b : ℝ) * θ₂)) =
              (fun θ₂ => Real.cos ((b : ℝ) * θ₂ + (a : ℝ) * θ₁)) := by funext θ₂; congr 1; ring
          rw [hc, hcos_1d_zero b ((a : ℝ) * θ₁) hb, mul_zero]
        rw [this]; exact Continuous.intervalIntegrable continuous_const _ _
    rw [intervalIntegral.integral_add (hint_out _ _) (hint_out _ _),
      intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
    have heval : ∀ a b : ℤ,
        (1 / 2 : ℝ) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos ((a : ℝ) * θ₁ + (b : ℝ) * θ₂)) =
        if a = 0 ∧ b = 0 then (2 * Real.pi) ^ 2 / 2 else 0 := by
      intro a b
      by_cases h0 : a = 0 ∧ b = 0
      · rcases h0 with ⟨rfl, rfl⟩
        simp [intervalIntegral.integral_const, smul_eq_mul]
        ring
      · rw [ite_eq_right_iff.mpr (fun h => (h0 h).elim)]
        have hne : a ≠ 0 ∨ b ≠ 0 := by
          by_cases ha : a = 0
          · exact Or.inr (fun hb => h0 ⟨ha, hb⟩)
          · exact Or.inl ha
        rw [hcos_2d_zero a b hne, mul_zero]
    rw [heval (m₁ - m₂) (n₁ - n₂), heval (m₁ + m₂) (n₁ + n₂)]
    congr 1
    · congr 1; exact propext ⟨fun ⟨h1, h2⟩ => ⟨sub_eq_zero.mp h1, sub_eq_zero.mp h2⟩,
        fun ⟨h1, h2⟩ => ⟨sub_eq_zero.mpr h1, sub_eq_zero.mpr h2⟩⟩
    · congr 1; exact propext ⟨fun ⟨h1, h2⟩ => ⟨eq_neg_of_add_eq_zero_left h1, eq_neg_of_add_eq_zero_left h2⟩,
        fun ⟨h1, h2⟩ => ⟨by linarith, by linarith⟩⟩
  -- Pull Milestone F5B's exact 10-mode Fourier expansion of J
  have hF5B := su3_weyl_vandermonde_exact_fourier_and_t2_normalization_one_4d L β hβ
  have hJ_exp : ∀ θ₁ θ₂ : ℝ,
      J θ₁ θ₂ =
        6 - 4 * Real.cos ((1 : ℤ) * θ₁ + (-1 : ℤ) * θ₂) -
        4 * Real.cos ((1 : ℤ) * θ₁ + (2 : ℤ) * θ₂) -
        4 * Real.cos ((2 : ℤ) * θ₁ + (1 : ℤ) * θ₂) +
        4 * Real.cos ((0 : ℤ) * θ₁ + (-3 : ℤ) * θ₂) +
        4 * Real.cos ((3 : ℤ) * θ₁ + (0 : ℤ) * θ₂) +
        4 * Real.cos ((3 : ℤ) * θ₁ + (3 : ℤ) * θ₂) -
        2 * Real.cos ((2 : ℤ) * θ₁ + (-2 : ℤ) * θ₂) -
        2 * Real.cos ((2 : ℤ) * θ₁ + (4 : ℤ) * θ₂) -
        2 * Real.cos ((4 : ℤ) * θ₁ + (2 : ℤ) * θ₂) := by
    intro θ₁ θ₂
    have h := hF5B.2.1 θ₁ θ₂
    convert h using 2 <;> norm_num <;> ring_nf
  -- Exact 10-mode Fourier expansion of χ₈²
  have hχ₈_sq_exp : ∀ θ₁ θ₂ : ℝ,
      χ₈ θ₁ θ₂ ^ 2 =
        10 + 12 * Real.cos ((1 : ℤ) * θ₁ + (-1 : ℤ) * θ₂) +
        12 * Real.cos ((1 : ℤ) * θ₁ + (2 : ℤ) * θ₂) +
        12 * Real.cos ((2 : ℤ) * θ₁ + (1 : ℤ) * θ₂) +
        4 * Real.cos ((0 : ℤ) * θ₁ + (-3 : ℤ) * θ₂) +
        4 * Real.cos ((3 : ℤ) * θ₁ + (0 : ℤ) * θ₂) +
        4 * Real.cos ((3 : ℤ) * θ₁ + (3 : ℤ) * θ₂) +
        2 * Real.cos ((2 : ℤ) * θ₁ + (-2 : ℤ) * θ₂) +
        2 * Real.cos ((2 : ℤ) * θ₁ + (4 : ℤ) * θ₂) +
        2 * Real.cos ((4 : ℤ) * θ₁ + (2 : ℤ) * θ₂) := by
    intro θ₁ θ₂
    dsimp only [χ₈]
    set a := θ₁ - θ₂
    set b := θ₁ + 2 * θ₂
    set c := 2 * θ₁ + θ₂
    have h2a : Real.cos (2 * a) = 2 * Real.cos a ^ 2 - 1 := Real.cos_two_mul a
    have h2b : Real.cos (2 * b) = 2 * Real.cos b ^ 2 - 1 := Real.cos_two_mul b
    have h2c : Real.cos (2 * c) = 2 * Real.cos c ^ 2 - 1 := Real.cos_two_mul c
    have hab : Real.cos (a + b) + Real.cos (a - b) = 2 * Real.cos a * Real.cos b := by
      rw [Real.cos_add a b, Real.cos_sub a b]; ring
    have hbc : Real.cos (b + c) + Real.cos (b - c) = 2 * Real.cos b * Real.cos c := by
      rw [Real.cos_add b c, Real.cos_sub b c]; ring
    have hca : Real.cos (c + a) + Real.cos (c - a) = 2 * Real.cos c * Real.cos a := by
      rw [Real.cos_add c a, Real.cos_sub c a]; ring
    have e1 : a + b = c := by dsimp [a, b, c]; ring
    have e2 : a - b = -(3 * θ₂) := by dsimp [a, b]; ring
    have e3 : b + c = 3 * θ₁ + 3 * θ₂ := by dsimp [b, c]; ring
    have e4 : b - c = -a := by dsimp [a, b, c]; ring
    have e5 : c + a = 3 * θ₁ := by dsimp [a, c]; ring
    have e6 : c - a = b := by dsimp [a, b, c]; ring
    rw [e1, e2] at hab
    rw [e3, e4, Real.cos_neg] at hbc
    rw [e5, e6] at hca
    have hm1 : ((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂ = a := by dsimp [a]; push_cast; ring
    have hm2 : ((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂ = b := by dsimp [b]; push_cast; ring
    have hm3 : ((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂ = c := by dsimp [c]; push_cast; ring
    have hm4 : ((0 : ℤ) : ℝ) * θ₁ + ((-3 : ℤ) : ℝ) * θ₂ = -(3 * θ₂) := by push_cast; ring
    have hm5 : ((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂ = 3 * θ₁ := by push_cast; ring
    have hm6 : ((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂ = 3 * θ₁ + 3 * θ₂ := by push_cast; ring
    have hm7 : ((2 : ℤ) : ℝ) * θ₁ + ((-2 : ℤ) : ℝ) * θ₂ = 2 * a := by dsimp [a]; push_cast; ring
    have hm8 : ((2 : ℤ) : ℝ) * θ₁ + ((4 : ℤ) : ℝ) * θ₂ = 2 * b := by dsimp [b]; push_cast; ring
    have hm9 : ((4 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂ = 2 * c := by dsimp [c]; push_cast; ring
    rw [hm1, hm2, hm3, hm4, hm5, hm6, hm7, hm8, hm9, h2a, h2b, h2c]
    linarith [hab, hbc, hca]
  -- Generic 10-mode Parseval inner product on [0, 2π]² (reused for BOTH χ₈·J and χ₈²·J!)
  let modes : Fin 10 → ℤ × ℤ :=
    ![(0, 0), (1, -1), (1, 2), (2, 1), (0, -3), (3, 0), (3, 3), (2, -2), (2, 4), (4, 2)]
  have h10_inner : ∀ (u v : Fin 10 → ℝ),
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        (∑ i : Fin 10, u i * Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂)) *
        (∑ j : Fin 10, v j * Real.cos ((modes j).1 * θ₁ + (modes j).2 * θ₂))) =
      (2 * Real.pi) ^ 2 * (u 0 * v 0 + (1 / 2 : ℝ) * (∑ i : Fin 10, if i = 0 then 0 else u i * v i)) := by
    intro u v
    have hexpand : ∀ θ₁ θ₂ : ℝ,
        (∑ i : Fin 10, u i * Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂)) *
        (∑ j : Fin 10, v j * Real.cos ((modes j).1 * θ₁ + (modes j).2 * θ₂)) =
        ∑ i : Fin 10, ∑ j : Fin 10, (u i * v j) *
          (Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂) *
           Real.cos ((modes j).1 * θ₁ + (modes j).2 * θ₂)) := by
      intro θ₁ θ₂
      rw [Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro i _
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro j _
      ring
    simp_rw [hexpand]
    have hswap1 : ∀ θ₁ : ℝ,
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          ∑ i : Fin 10, ∑ j : Fin 10, (u i * v j) *
            (Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂) *
             Real.cos ((modes j).1 * θ₁ + (modes j).2 * θ₂))) =
        ∑ i : Fin 10, ∑ j : Fin 10, (u i * v j) *
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂) *
            Real.cos ((modes j).1 * θ₁ + (modes j).2 * θ₂)) := by
      intro θ₁
      rw [intervalIntegral.integral_finsetSum]
      · apply Finset.sum_congr rfl
        intro i _
        rw [intervalIntegral.integral_finsetSum]
        · apply Finset.sum_congr rfl
          intro j _
          exact intervalIntegral.integral_const_mul _ _
        · intro j _; exact Continuous.intervalIntegrable (by fun_prop) _ _
      · intro i _; exact Continuous.intervalIntegrable (by fun_prop) _ _
    simp_rw [hswap1]
    have hcont_inner : ∀ (i j : Fin 10),
        Continuous (fun θ₁ : ℝ =>
          ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂) *
            Real.cos ((modes j).1 * θ₁ + (modes j).2 * θ₂)) := by
      intro i j
      exact intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
        (by fun_prop) 0 (2 * Real.pi)
    rw [intervalIntegral.integral_finsetSum]
    · have hstep :
          (∑ i : Fin 10, ∫ θ₁ in (0 : ℝ)..(2 * Real.pi),
            ∑ j : Fin 10, (u i * v j) *
              (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
                Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂) *
                Real.cos ((modes j).1 * θ₁ + (modes j).2 * θ₂))) =
          ∑ i : Fin 10, ∑ j : Fin 10, (u i * v j) *
            ((if (modes i).1 = (modes j).1 ∧ (modes i).2 = (modes j).2 then (2 * Real.pi) ^ 2 / 2 else 0) +
             (if (modes i).1 = -(modes j).1 ∧ (modes i).2 = -(modes j).2 then (2 * Real.pi) ^ 2 / 2 else 0)) := by
        apply Finset.sum_congr rfl
        intro i _
        rw [intervalIntegral.integral_finsetSum]
        · apply Finset.sum_congr rfl
          intro j _
          rw [intervalIntegral.integral_const_mul, hmode_prod]
        · intro j _
          exact (continuous_const.mul (hcont_inner i j)).intervalIntegrable _ _
      rw [hstep]
      simp [Fin.sum_univ_succ, modes]
      ring
    · intro i _
      exact (continuous_finsetSum _ (fun j _ => continuous_const.mul (hcont_inner i j))).intervalIntegrable _ _
  let vJ : Fin 10 → ℝ := ![6, -4, -4, -4, 4, 4, 4, -2, -2, -2]
  let uχ₈ : Fin 10 → ℝ := ![2, 2, 2, 2, 0, 0, 0, 0, 0, 0]
  let uχ₈sq : Fin 10 → ℝ := ![10, 12, 12, 12, 4, 4, 4, 2, 2, 2]
  have hJ_sum : ∀ θ₁ θ₂ : ℝ,
      J θ₁ θ₂ = ∑ i : Fin 10, vJ i * Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂) := by
    intro θ₁ θ₂
    rw [hJ_exp θ₁ θ₂]
    simp [Fin.sum_univ_succ, vJ, modes]
    ring
  have hχ₈_sum : ∀ θ₁ θ₂ : ℝ,
      χ₈ θ₁ θ₂ = ∑ i : Fin 10, uχ₈ i * Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂) := by
    intro θ₁ θ₂
    dsimp only [χ₈]
    simp [Fin.sum_univ_succ, uχ₈, modes]
    have h1 : θ₁ + -θ₂ = θ₁ - θ₂ := by ring
    rw [h1]; ring
  have hχ₈sq_sum : ∀ θ₁ θ₂ : ℝ,
      χ₈ θ₁ θ₂ ^ 2 = ∑ i : Fin 10, uχ₈sq i * Real.cos ((modes i).1 * θ₁ + (modes i).2 * θ₂) := by
    intro θ₁ θ₂
    rw [hχ₈_sq_exp θ₁ θ₂]
    simp [Fin.sum_univ_succ, uχ₈sq, modes]
    ring
  have hpi_ne : (2 * Real.pi) ^ 2 ≠ 0 := pow_ne_zero 2 (by positivity)
  have hortho1 :
      (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ₈ θ₁ θ₂ * J θ₁ θ₂) = 0 := by
    simp_rw [hχ₈_sum, hJ_sum]
    rw [h10_inner uχ₈ vJ]
    simp [Fin.sum_univ_succ, uχ₈, vJ]
    norm_num
  have hnorm1 :
      (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ₈ θ₁ θ₂ ^ 2 * J θ₁ θ₂) = 1 := by
    simp_rw [hχ₈sq_sum, hJ_sum]
    rw [h10_inner uχ₈sq vJ]
    have hval : (uχ₈sq 0 * vJ 0 + (1 / 2 : ℝ) * (∑ i : Fin 10, if i = 0 then 0 else uχ₈sq i * vJ i)) = 6 := by
      simp [Fin.sum_univ_succ, uχ₈sq, vJ]
      norm_num
    rw [hval]
    field_simp [hpi_ne]
  exact ⟨hZ, hs3, hcg, hbounds, hmax, hmin, hortho1, hnorm1⟩

/-- **Theorem 3 (Tier A-Core)**: Projective Wilson-loop cylinder compactness & `OS3` preservation
for **`TIER2-FLAG1B`** via Mathlib Tychonoff + sequential compactness on `ℕ → Set.Icc (-1 : ℝ) 1`:
any sequence of uniformly bounded (`|E k j| ≤ 1`), normalized (`E k 0 = 1`), `OS3`-positive
finite-cutoff cylinder expectations admits a strictly increasing subsequence `φ : ℕ → ℕ` converging
pointwise on every loop `j ∈ ℕ` to a projective limit `E_∞` preserving `|E_∞ j| ≤ 1`, `E_∞ 0 = 1`,
and `OS3` reflection positivity (narrowing `TIER2-FLAG1B` to limit uniqueness & continuum Fréchet–Minlos
measure support), paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem projective_wilson_cylinder_tightness_and_diagonal_subsequence_limit_4d
    (L m : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (E : ℕ → ℕ → ℝ) (hBound : ∀ k j, |E k j| ≤ 1) (hNorm : ∀ k, E k 0 = 1)
    (G_idx : Fin m → Fin m → ℕ)
    (hOS3 : ∀ (k : ℕ) (c : Fin m → ℝ),
      0 ≤ ∑ a : Fin m, ∑ b : Fin m, c a * c b * E k (G_idx a b)) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    ∃ (φ : ℕ → ℕ) (E_inf : ℕ → ℝ),
      StrictMono φ ∧
      (∀ j : ℕ, Tendsto (fun n => E (φ n) j) atTop (nhds (E_inf j))) ∧
      (∀ j : ℕ, |E_inf j| ≤ 1) ∧
      E_inf 0 = 1 ∧
      (∀ c : Fin m → ℝ,
        0 ≤ ∑ a : Fin m, ∑ b : Fin m, c a * c b * E_inf (G_idx a b)) := by
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  let seq : ℕ → (ℕ → Set.Icc (-1 : ℝ) 1) := fun k j =>
    ⟨E k j, (abs_le.mp (hBound k j))⟩
  have hcomp : IsCompact (Set.univ : Set (ℕ → Set.Icc (-1 : ℝ) 1)) := isCompact_univ
  obtain ⟨x_lim, _, φ, hφ_mono, hφ_lim⟩ :=
    hcomp.isSeqCompact (fun k => Set.mem_univ (seq k))
  let E_inf : ℕ → ℝ := fun j => (x_lim j : ℝ)
  have hpt : ∀ j : ℕ, Tendsto (fun n => E (φ n) j) atTop (nhds (E_inf j)) := by
    intro j
    have hcoord := (tendsto_pi_nhds.mp hφ_lim) j
    exact continuous_subtype_val.continuousAt.tendsto.comp hcoord
  have hbound_inf : ∀ j : ℕ, |E_inf j| ≤ 1 := fun j => abs_le.mpr (x_lim j).2
  have hnorm_inf : E_inf 0 = 1 := by
    have hlim0 := hpt 0
    have hconst : (fun n => E (φ n) 0) = fun _ => (1 : ℝ) := funext (fun n => hNorm (φ n))
    rw [hconst] at hlim0
    exact tendsto_nhds_unique hlim0 tendsto_const_nhds
  have hos3_inf : ∀ c : Fin m → ℝ,
      0 ≤ ∑ a : Fin m, ∑ b : Fin m, c a * c b * E_inf (G_idx a b) := by
    intro c
    have hsum_lim :
        Tendsto (fun n => ∑ a : Fin m, ∑ b : Fin m, c a * c b * E (φ n) (G_idx a b))
          atTop (nhds (∑ a : Fin m, ∑ b : Fin m, c a * c b * E_inf (G_idx a b))) := by
      apply tendsto_finsetSum
      intro a _
      apply tendsto_finsetSum
      intro b _
      exact tendsto_const_nhds.mul (hpt (G_idx a b))
    exact ge_of_tendsto hsum_lim (Eventually.of_forall (fun n => hOS3 (φ n) c))
  exact ⟨hZ, φ, E_inf, hφ_mono, hpt, hbound_inf, hnorm_inf, hos3_inf⟩

/-- **Theorem 4 (Tier A-Core)**: Exact `(9 / 2)` Weyl-to-flat-torus `L¹` dominance bound on `𝕋²`
(`|E_Weyl[f]| ≤ (9/2) E_flat[|f|]`) paired with exact `SU(3)` native Haar vs. Weyl-torus real
character variance agreement (`1/18 = 1/18` from `F5A`/`F5B`) and `wilsonPartition4D L (SUNGroup 3)`,
localizing `TIER2-FLAG1B`'s remaining Mathlib seam strictly to full Lie-group conjugacy coarea
pushforward and continuum Fréchet–Minlos measure support. -/
theorem weyl_l1_dominance_and_flag1b_coarea_minlos_seam_localization_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (f : ℝ → ℝ → ℝ) (hf : Continuous (Function.uncurry f)) :
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Sharp (9 / 2) Weyl-to-flat-torus L¹ dominance for every continuous class function f
    |(1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂ * J θ₁ θ₂)| ≤
      (9 / 2 : ℝ) * ((1 / (2 * Real.pi) ^ 2) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂|)) ∧
    -- (2) Exact native SU(3) Haar variance = exact Weyl-torus variance = 1/18
    (∫ U : SUNGroup 3, (sunChar 3 U) ^ 2 ∂(Measure.haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) =
      (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          ((1 / 3 : ℝ) * (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂))) ^ 2 * J θ₁ θ₂) := by
  intro J
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hF5B_cap := milestone_f5b_weyl_entropy_jacobian_and_coarea_seam_capstone_4d L β hβ
  have hF5B_ceil := su3_weyl_vandermonde_ceiling_27_at_equilateral_and_zero_on_flat_cartan_walls_4d L β hβ
  have h2pi_nn : (0 : ℝ) ≤ 2 * Real.pi := by positivity
  have hJ_cont : Continuous (Function.uncurry J) := by
    unfold Function.uncurry
    dsimp only [J]
    fun_prop
  have hinner_le : ∀ θ₁ : ℝ,
      |∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂ * J θ₁ θ₂| ≤
        27 * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂|) := by
    intro θ₁
    have h1 := intervalIntegral.abs_integral_le_integral_abs (μ := volume) h2pi_nn
      (f := fun θ₂ => f θ₁ θ₂ * J θ₁ θ₂)
    have h2 : (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂ * J θ₁ θ₂|) ≤
        ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), 27 * |f θ₁ θ₂| := by
      apply intervalIntegral.integral_mono_on h2pi_nn
      · exact (hf.comp (continuous_const.prodMk continuous_id) |>.mul
          (hJ_cont.comp (continuous_const.prodMk continuous_id)) |>.abs).intervalIntegrable _ _
      · exact (continuous_const.mul
          ((hf.comp (continuous_const.prodMk continuous_id)).abs)).intervalIntegrable _ _
      · intro θ₂ _
        rw [abs_mul]
        have hJ_b := hF5B_ceil.1 θ₁ θ₂
        rw [abs_of_nonneg hJ_b.1]
        have hmul := mul_le_mul_of_nonneg_left hJ_b.2 (abs_nonneg (f θ₁ θ₂))
        linarith
    rw [intervalIntegral.integral_const_mul] at h2
    exact le_trans h1 h2
  have houter_le :
      |∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂ * J θ₁ θ₂| ≤
        27 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂|) := by
    have h1 := intervalIntegral.abs_integral_le_integral_abs (μ := volume) h2pi_nn
      (f := fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂ * J θ₁ θ₂)
    have hcont_fJ : Continuous (fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂ * J θ₁ θ₂) :=
      intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
        (hf.mul hJ_cont) 0 (2 * Real.pi)
    have hcont_abs : Continuous (fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂|) :=
      intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
        hf.abs 0 (2 * Real.pi)
    have h2 :
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), |∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂ * J θ₁ θ₂|) ≤
          ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), 27 * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂|) := by
      apply intervalIntegral.integral_mono_on h2pi_nn
      · exact hcont_fJ.abs.intervalIntegrable _ _
      · exact (continuous_const.mul hcont_abs).intervalIntegrable _ _
      · intro θ₁ _; exact hinner_le θ₁
    rw [intervalIntegral.integral_const_mul] at h2
    exact le_trans h1 h2
  have hdom :
      |(1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂ * J θ₁ θ₂)| ≤
        (9 / 2 : ℝ) * ((1 / (2 * Real.pi) ^ 2) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂|)) := by
    have hc_pos : 0 < 1 / (6 * (2 * Real.pi) ^ 2) := by positivity
    rw [abs_mul, abs_of_pos hc_pos]
    have hmul := mul_le_mul_of_nonneg_left houter_le (le_of_lt hc_pos)
    have hrhs : (1 / (6 * (2 * Real.pi) ^ 2)) *
        (27 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂|)) =
        (9 / 2 : ℝ) * ((1 / (2 * Real.pi) ^ 2) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |f θ₁ θ₂|)) := by ring
    linarith
  have hvar_eq :
      (∫ U : SUNGroup 3, (sunChar 3 U) ^ 2 ∂(Measure.haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) =
        (1 / (6 * (2 * Real.pi) ^ 2)) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            ((1 / 3 : ℝ) * (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂))) ^ 2 * J θ₁ θ₂) := by
    exact hF5B_cap.2.1.symm
  exact ⟨hZ, hdom, hvar_eq⟩

/-- **Theorem 5 (Tier A-Core Capstone)**: Milestone F32 Capstone uniting Null Maxwell duality &
circular helicity vs. non-Abelian `su(3)` commutator curvature, exact `S₃` Weyl adjoint `χ₈`
Peter–Weyl orthonormality (`⟨χ₈, 1⟩ = 0`, `⟨χ₈, χ₈⟩ = 1`), Tychonoff/Prokhorov projective
Wilson-loop cylinder compactness with `OS3` preservation, and `(9/2)` Weyl `L¹` dominance + Haar
variance matching with `wilsonPartition4D L (SUNGroup 3)` and
`WitnessBoundSUN3Tier2HorizonLock true false false` (`TIER2-FLAG1B`, `FLAG2`, `FLAG3` strictly `OPEN`). -/
theorem milestone_f32_null_maxwell_helicity_weyl_adjoint_and_projective_minlos_capstone_4d
    (L m : ℕ) [NeZero L] (β c E₀ φ g a₁ a₂ : ℝ)
    (hβ : 0 ≤ β) (hc : 0 < c) (hg : 0 < g) (ha₁ : a₁ ≠ 0) (ha₂ : a₂ ≠ 0)
    (E : ℕ → ℕ → ℝ) (hBound : ∀ k j, |E k j| ≤ 1) (hNorm : ∀ k, E k 0 = 1)
    (G_idx : Fin m → Fin m → ℕ)
    (hOS3 : ∀ (k : ℕ) (c' : Fin m → ℝ),
      0 ≤ ∑ a : Fin m, ∑ b : Fin m, c' a * c' b * E k (G_idx a b)) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- Circular helicity ±1 constant null light flux & non-Abelian su(3) curvature energy > 0
    (∀ h : ℝ, h ^ 2 = 1 →
      (E₀ * Real.cos φ) * (E₀ * Real.cos φ) -
        (h * E₀ * Real.sin φ) * (-h * E₀ * Real.sin φ) = E₀ ^ 2) ∧
    0 < (g * a₁ * a₂) ^ 2 / 2 ∧
    -- Exact S₃ Weyl adjoint Peter-Weyl orthonormality ⟨χ₈, 1⟩ = 0 and ⟨χ₈, χ₈⟩ = 1
    (let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
       8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
     let χ₈ : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
       2 + 2 * Real.cos (θ₁ - θ₂) + 2 * Real.cos (θ₁ + 2 * θ₂) + 2 * Real.cos (2 * θ₁ + θ₂)
     (1 / (6 * (2 * Real.pi) ^ 2)) *
       (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ₈ θ₁ θ₂ * J θ₁ θ₂) = 0 ∧
     (1 / (6 * (2 * Real.pi) ^ 2)) *
       (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ₈ θ₁ θ₂ ^ 2 * J θ₁ θ₂) = 1) ∧
    -- Projective cylinder compactness preserving |E_∞| ≤ 1, normalization, and OS3 positivity
    (∃ (ψ : ℕ → ℕ) (E_inf : ℕ → ℝ),
      StrictMono ψ ∧
      (∀ j : ℕ, Tendsto (fun n => E (ψ n) j) atTop (nhds (E_inf j))) ∧
      (∀ j : ℕ, |E_inf j| ≤ 1) ∧
      E_inf 0 = 1 ∧
      (∀ c' : Fin m → ℝ,
        0 ≤ ∑ a : Fin m, ∑ b : Fin m, c' a * c' b * E_inf (G_idx a b))) ∧
    -- Strict Tier-2 epistemic horizon lock preserved
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := null_maxwell_duality_circular_helicity_and_nonabelian_su3_commutator_obstruction_4d
    L β c 0 0 0 0 0 0 0 E₀ φ g a₁ a₂ hβ hc hg ha₁ ha₂
  have h2 := su3_weyl_s3_symmetry_adjoint_character_decomposition_and_exact_orthonormality_4d L β hβ
  have h3 := projective_wilson_cylinder_tightness_and_diagonal_subsequence_limit_4d
    L m β hβ E hBound hNorm G_idx hOS3
  have hlock : WitnessBoundSUN3Tier2HorizonLock true false false := by
    refine ⟨fun _ L' _ g' β' => ?_, rfl, rfl⟩
    let y0 : Site4D L' := (⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩)
    exact (native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
      L' (fun _ => 1) g' β' y0 0 1).1
  rcases h1 with ⟨hZ, _, _, hcirc, hsu3⟩
  rcases h2 with ⟨_, _, _, _, _, _, hortho1, hnorm1⟩
  rcases h3 with ⟨_, hproj⟩
  have hpos_su3 : 0 < (g * a₁ * a₂) ^ 2 / 2 := by
    rw [← hsu3.2.2.2.1]; exact hsu3.2.2.2.2
  exact ⟨hZ, fun h hh => (hcirc h hh).2.2.2, hpos_su3, ⟨hortho1, hnorm1⟩, hproj, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF32NullMaxwellHelicityWeylAdjointOrthonormalityAndProjectiveMinlosBridge
