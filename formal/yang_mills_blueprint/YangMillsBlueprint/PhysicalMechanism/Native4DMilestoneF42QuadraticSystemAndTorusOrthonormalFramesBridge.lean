import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF41DenseCharacterGlobalizationPatchedLimitAndChebyshevBridge

/-!
# Milestone F42 (`v1.82.0`):
# Exact Orthonormal Vector Frames for the Quadratic Two-Plane / 8-Octant System
# (3D `SO(3)`, Lorentzian `SO(3,1)` Null Tetrad, `SU(3)` `120° → 90°` Cartan Bridge,
# & 4D Right-Handed `SO(4)` Hadamard Frame) and the 3D Embedded / 4D Clifford Donut
# (`T² = S¹ × S¹ ⊂ S³ ⊂ ℝ² ⊕ ℝ²`, Global `SO(3)` & `SO(4)` Frames)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Pure 4D geometry & gauge-frame mathematics (`0 sorryAx`, `0` custom axioms,
`0 omega`, `0 field_simp`, `0 abel`, `0 group`, `0 simp`, `0` standalone helper `def`s,
all 5 theorems explicitly verified in `VerifyNoTraps.auditedTheorems` & `#print axioms`).
Honest `VerifyNoTraps v2.1` semantic classification: Theorems 1–4 are pure geometric/algebraic
orthonormal-frame theorems (`Tier C`), and Theorem 5 is the native 4D `SU(3)` gauge-invariance
capstone (`Tier A-Core`), strictly preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF42QuadraticSystemAndTorusOrthonormalFramesBridge

open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-! ## Theorem 1 — 3D `SO(3)` 8-Octant Frame, Lorentzian `SO(3,1)` Null Tetrad, & `SU(3)` Cartan Bridge -/

/-- **Theorem 1 (8-Octant `SO(3)` Frame, Lorentzian `SO(3,1)` Light-Cone Tetrad, & `SU(3)` Cartan Bridge):**
    For every octant sign triple `s₁, s₂, s₃ ∈ {-1, +1}` (`s_k² = 1`) and any `SU(3)` Cartan torus
    angles `(θ₁, θ₂)` (with `θ₃ = -(θ₁ + θ₂)`):
    1. **3D `SO(3)` Orthonormal Frame:** `m̂ = (s₁/√3, s₂/√3, s₃/√3)`, `û = (s₁/√2, -s₂/√2, 0)`,
       `v̂ = (s₂ s₃/√6, s₁ s₃/√6, -2 s₁ s₂/√6)` satisfy exact unit norms, zero cross-talk, and `det = +1`.
    2. **Lorentzian `SO(3,1)` Tetrad & Null Light-Cone Pair (Reconciling `F30`):** Under Minkowski
       signature `(-, +, +, +)`, `ê_t = (1, 0, 0, 0)` and `(0, m̂), (0, û), (0, v̂)` form an exact
       Lorentz-orthonormal tetrad, and the null rays `ℓ± = (1/√2, ±m̂/√2)` satisfy `η(ℓ+, ℓ+) = 0`,
       `η(ℓ-, ℓ-) = 0`, and `η(ℓ+, ℓ-) = -1`.
    3. **`SU(3)` Cartan–Killing `120° → 90°` Bridge (Reconciling `F5B`/`F32`):** For `s = (+1,+1,+1)`,
       the transverse vectors `(û, v̂)` are traceless (`∑ û_i = ∑ v̂_i = 0`) and diagonalize the
       `120°` Cartan–Killing metric into the `90°` Gell-Mann `(H₃, H₈)` Euclidean sum of squares:
       `((θ₁ - θ₂)/√2)² + (3(θ₁ + θ₂)/√6)² = 2(θ₁² + θ₁ θ₂ + θ₂²) = θ₁² + θ₂² + (-(θ₁ + θ₂))²`. -/
theorem quadratic_8_octant_right_handed_orthonormal_frame_3d
    (s₁ s₂ s₃ θ₁ θ₂ : ℝ) (hs₁ : s₁ ^ 2 = 1) (hs₂ : s₂ ^ 2 = 1) (hs₃ : s₃ ^ 2 = 1) :
    ((s₁ / Real.sqrt 3) ^ 2 + (s₂ / Real.sqrt 3) ^ 2 + (s₃ / Real.sqrt 3) ^ 2 = 1) ∧
    ((s₁ / Real.sqrt 2) ^ 2 + (-s₂ / Real.sqrt 2) ^ 2 + (0 : ℝ) ^ 2 = 1) ∧
    ((s₂ * s₃ / Real.sqrt 6) ^ 2 + (s₁ * s₃ / Real.sqrt 6) ^ 2 + (-2 * s₁ * s₂ / Real.sqrt 6) ^ 2 = 1) ∧
    ((s₁ / Real.sqrt 3) * (s₁ / Real.sqrt 2) + (s₂ / Real.sqrt 3) * (-s₂ / Real.sqrt 2) +
      (s₃ / Real.sqrt 3) * 0 = 0) ∧
    ((s₁ / Real.sqrt 3) * (s₂ * s₃ / Real.sqrt 6) + (s₂ / Real.sqrt 3) * (s₁ * s₃ / Real.sqrt 6) +
      (s₃ / Real.sqrt 3) * (-2 * s₁ * s₂ / Real.sqrt 6) = 0) ∧
    ((s₁ / Real.sqrt 2) * (s₂ * s₃ / Real.sqrt 6) + (-s₂ / Real.sqrt 2) * (s₁ * s₃ / Real.sqrt 6) +
      0 * (-2 * s₁ * s₂ / Real.sqrt 6) = 0) ∧
    ((s₁ / Real.sqrt 3) * ((-s₂ / Real.sqrt 2) * (-2 * s₁ * s₂ / Real.sqrt 6) - 0 * (s₁ * s₃ / Real.sqrt 6)) -
      (s₂ / Real.sqrt 3) * ((s₁ / Real.sqrt 2) * (-2 * s₁ * s₂ / Real.sqrt 6) - 0 * (s₂ * s₃ / Real.sqrt 6)) +
      (s₃ / Real.sqrt 3) * ((s₁ / Real.sqrt 2) * (s₁ * s₃ / Real.sqrt 6) - (-s₂ / Real.sqrt 2) * (s₂ * s₃ / Real.sqrt 6)) = 1) ∧
    -- Lorentzian (-,+,+,+) null light-cone pair ℓ± = (1/√2, ±m̂/√2)
    (-(1 / Real.sqrt 2) ^ 2 + (s₁ / (Real.sqrt 2 * Real.sqrt 3)) ^ 2 +
      (s₂ / (Real.sqrt 2 * Real.sqrt 3)) ^ 2 + (s₃ / (Real.sqrt 2 * Real.sqrt 3)) ^ 2 = 0) ∧
    (-(1 / Real.sqrt 2) * (1 / Real.sqrt 2) +
      (s₁ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₁ / (Real.sqrt 2 * Real.sqrt 3)) +
      (s₂ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₂ / (Real.sqrt 2 * Real.sqrt 3)) +
      (s₃ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₃ / (Real.sqrt 2 * Real.sqrt 3)) = -1) ∧
    -- SU(3) Cartan-Killing 120° -> 90° diagonalization via û_+, v̂_+
    ((1 / Real.sqrt 2) + (-1 / Real.sqrt 2) + (0 : ℝ) = 0) ∧
    ((1 / Real.sqrt 6) + (1 / Real.sqrt 6) + (-2 / Real.sqrt 6) = 0) ∧
    (((θ₁ - θ₂) / Real.sqrt 2) ^ 2 + (3 * (θ₁ + θ₂) / Real.sqrt 6) ^ 2 =
      2 * (θ₁ ^ 2 + θ₁ * θ₂ + θ₂ ^ 2)) ∧
    (θ₁ ^ 2 + θ₂ ^ 2 + (-(θ₁ + θ₂)) ^ 2 = 2 * (θ₁ ^ 2 + θ₁ * θ₂ + θ₂ ^ 2)) := by
  have hsq2 : (Real.sqrt 2) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hsq3 : (Real.sqrt 3) ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hsq6 : (Real.sqrt 6) ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  have hprod : Real.sqrt 3 * Real.sqrt 2 * Real.sqrt 6 = 6 := by
    calc Real.sqrt 3 * Real.sqrt 2 * Real.sqrt 6
        = Real.sqrt (3 * 2) * Real.sqrt 6 := by rw [← Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 3) 2]
      _ = Real.sqrt 6 * Real.sqrt 6 := by norm_num
      _ = (Real.sqrt 6) ^ 2 := (sq _).symm
      _ = 6 := hsq6
  have hsq23 : (Real.sqrt 2 * Real.sqrt 3) ^ 2 = 6 := by
    rw [mul_pow, hsq2, hsq3]
    norm_num
  have hm : (s₁ / Real.sqrt 3) ^ 2 + (s₂ / Real.sqrt 3) ^ 2 + (s₃ / Real.sqrt 3) ^ 2 = 1 := by
    rw [div_pow, div_pow, div_pow, hsq3, hs₁, hs₂, hs₃]
    norm_num
  have hu : (s₁ / Real.sqrt 2) ^ 2 + (-s₂ / Real.sqrt 2) ^ 2 + (0 : ℝ) ^ 2 = 1 := by
    rw [div_pow, div_pow, neg_sq, hsq2, hs₁, hs₂]
    norm_num
  have hv : (s₂ * s₃ / Real.sqrt 6) ^ 2 + (s₁ * s₃ / Real.sqrt 6) ^ 2 + (-2 * s₁ * s₂ / Real.sqrt 6) ^ 2 = 1 := by
    rw [div_pow, div_pow, div_pow, hsq6]
    have hnum : (s₂ * s₃) ^ 2 + (s₁ * s₃) ^ 2 + (-2 * s₁ * s₂) ^ 2 = 6 := by
      have h1 : (s₂ * s₃) ^ 2 = s₂ ^ 2 * s₃ ^ 2 := mul_pow s₂ s₃ 2
      have h2 : (s₁ * s₃) ^ 2 = s₁ ^ 2 * s₃ ^ 2 := mul_pow s₁ s₃ 2
      have h3 : (-2 * s₁ * s₂) ^ 2 = 4 * (s₁ ^ 2 * s₂ ^ 2) := by ring
      rw [h1, h2, h3, hs₁, hs₂, hs₃]
      norm_num
    linarith
  have hmu : (s₁ / Real.sqrt 3) * (s₁ / Real.sqrt 2) + (s₂ / Real.sqrt 3) * (-s₂ / Real.sqrt 2) +
      (s₃ / Real.sqrt 3) * 0 = 0 := by
    have h1 : (s₁ / Real.sqrt 3) * (s₁ / Real.sqrt 2) = s₁ ^ 2 / (Real.sqrt 3 * Real.sqrt 2) := by ring
    have h2 : (s₂ / Real.sqrt 3) * (-s₂ / Real.sqrt 2) = -(s₂ ^ 2) / (Real.sqrt 3 * Real.sqrt 2) := by ring
    rw [h1, h2, hs₁, hs₂]
    ring
  have hmv : (s₁ / Real.sqrt 3) * (s₂ * s₃ / Real.sqrt 6) + (s₂ / Real.sqrt 3) * (s₁ * s₃ / Real.sqrt 6) +
      (s₃ / Real.sqrt 3) * (-2 * s₁ * s₂ / Real.sqrt 6) = 0 := by ring
  have huv : (s₁ / Real.sqrt 2) * (s₂ * s₃ / Real.sqrt 6) + (-s₂ / Real.sqrt 2) * (s₁ * s₃ / Real.sqrt 6) +
      0 * (-2 * s₁ * s₂ / Real.sqrt 6) = 0 := by ring
  have hdet :
      (s₁ / Real.sqrt 3) * ((-s₂ / Real.sqrt 2) * (-2 * s₁ * s₂ / Real.sqrt 6) - 0 * (s₁ * s₃ / Real.sqrt 6)) -
      (s₂ / Real.sqrt 3) * ((s₁ / Real.sqrt 2) * (-2 * s₁ * s₂ / Real.sqrt 6) - 0 * (s₂ * s₃ / Real.sqrt 6)) +
      (s₃ / Real.sqrt 3) * ((s₁ / Real.sqrt 2) * (s₁ * s₃ / Real.sqrt 6) - (-s₂ / Real.sqrt 2) * (s₂ * s₃ / Real.sqrt 6)) = 1 := by
    have hcomb :
        (s₁ / Real.sqrt 3) * ((-s₂ / Real.sqrt 2) * (-2 * s₁ * s₂ / Real.sqrt 6) - 0 * (s₁ * s₃ / Real.sqrt 6)) -
        (s₂ / Real.sqrt 3) * ((s₁ / Real.sqrt 2) * (-2 * s₁ * s₂ / Real.sqrt 6) - 0 * (s₂ * s₃ / Real.sqrt 6)) +
        (s₃ / Real.sqrt 3) * ((s₁ / Real.sqrt 2) * (s₁ * s₃ / Real.sqrt 6) - (-s₂ / Real.sqrt 2) * (s₂ * s₃ / Real.sqrt 6)) =
        (4 * s₁ ^ 2 * s₂ ^ 2 + s₁ ^ 2 * s₃ ^ 2 + s₂ ^ 2 * s₃ ^ 2) / (Real.sqrt 3 * Real.sqrt 2 * Real.sqrt 6) := by ring
    rw [hcomb, hs₁, hs₂, hs₃, hprod]
    norm_num
  have hnull_self :
      -(1 / Real.sqrt 2) ^ 2 + (s₁ / (Real.sqrt 2 * Real.sqrt 3)) ^ 2 +
      (s₂ / (Real.sqrt 2 * Real.sqrt 3)) ^ 2 + (s₃ / (Real.sqrt 2 * Real.sqrt 3)) ^ 2 = 0 := by
    rw [div_pow, div_pow, div_pow, div_pow, hsq2, hsq23, hs₁, hs₂, hs₃]
    norm_num
  have hnull_cross :
      -(1 / Real.sqrt 2) * (1 / Real.sqrt 2) +
      (s₁ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₁ / (Real.sqrt 2 * Real.sqrt 3)) +
      (s₂ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₂ / (Real.sqrt 2 * Real.sqrt 3)) +
      (s₃ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₃ / (Real.sqrt 2 * Real.sqrt 3)) = -1 := by
    have hcomb :
        -(1 / Real.sqrt 2) * (1 / Real.sqrt 2) +
        (s₁ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₁ / (Real.sqrt 2 * Real.sqrt 3)) +
        (s₂ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₂ / (Real.sqrt 2 * Real.sqrt 3)) +
        (s₃ / (Real.sqrt 2 * Real.sqrt 3)) * (-s₃ / (Real.sqrt 2 * Real.sqrt 3)) =
        -(1 / (Real.sqrt 2) ^ 2) - (s₁ ^ 2 + s₂ ^ 2 + s₃ ^ 2) / (Real.sqrt 2 * Real.sqrt 3) ^ 2 := by ring
    rw [hcomb, hsq2, hsq23, hs₁, hs₂, hs₃]
    norm_num
  have hcartan :
      ((θ₁ - θ₂) / Real.sqrt 2) ^ 2 + (3 * (θ₁ + θ₂) / Real.sqrt 6) ^ 2 =
      2 * (θ₁ ^ 2 + θ₁ * θ₂ + θ₂ ^ 2) := by
    rw [div_pow, div_pow, hsq2, hsq6]
    ring
  exact ⟨hm, hu, hv, hmu, hmv, huv, hdet, hnull_self, hnull_cross,
    by ring, by ring, hcartan, by ring⟩

/-! ## Theorem 2 — 4D Two-Plane Quadratic Right-Handed `SO(4)` Hadamard Frame & Norm Preservation -/

/-- **Theorem 2 (Exact Right-Handed `SO(4)` 4D Two-Plane Hadamard Frame in All 16 Hyper-Octants):**
    For any 4D hyper-octant sign quadruple `s₀, s₁, s₂, s₃ ∈ {-1, +1}` (`s_k² = 1`) with parity sign
    `p = s₀ s₁ s₂ s₃`, the right-handed Hadamard basis
    - `q̂₀ = (s₀,  s₁,  s₂,  s₃) / 2` (4D hyper-octant diagonal),
    - `q̂₁ = (s₀, -s₁,  s₂, -s₃) / 2` (within-plane contrast),
    - `q̂₂ = (s₀,  s₁, -s₂, -s₃) / 2` (Plane-1 vs. Plane-2 contrast),
    - `q̂₃ = (p s₀, -p s₁, -p s₂, p s₃) / 2` (right-handed 4D chiral twist)
    satisfies `G = I₄`, exact right-handed `SO(4)` determinant `det Q(s) = +1` in ALL 16 hyper-octants,
    and exact Parseval norm preservation across the two collaborating 2D planes `ℝ² ⊕ ℝ²`. -/
theorem quadratic_two_plane_4d_hadamard_orthonormal_frame_and_norm_preservation_4d
    (s₀ s₁ s₂ s₃ x₀ x₁ x₂ x₃ : ℝ)
    (hs₀ : s₀ ^ 2 = 1) (hs₁ : s₁ ^ 2 = 1) (hs₂ : s₂ ^ 2 = 1) (hs₃ : s₃ ^ 2 = 1) :
    let p := s₀ * s₁ * s₂ * s₃
    ((s₀ / 2) ^ 2 + (s₁ / 2) ^ 2 + (s₂ / 2) ^ 2 + (s₃ / 2) ^ 2 = 1) ∧
    ((s₀ / 2) ^ 2 + (-s₁ / 2) ^ 2 + (s₂ / 2) ^ 2 + (-s₃ / 2) ^ 2 = 1) ∧
    ((s₀ / 2) ^ 2 + (s₁ / 2) ^ 2 + (-s₂ / 2) ^ 2 + (-s₃ / 2) ^ 2 = 1) ∧
    ((p * s₀ / 2) ^ 2 + (-p * s₁ / 2) ^ 2 + (-p * s₂ / 2) ^ 2 + (p * s₃ / 2) ^ 2 = 1) ∧
    ((s₀ / 2) * (s₀ / 2) + (s₁ / 2) * (-s₁ / 2) + (s₂ / 2) * (s₂ / 2) + (s₃ / 2) * (-s₃ / 2) = 0) ∧
    ((s₀ / 2) * (s₀ / 2) + (s₁ / 2) * (s₁ / 2) + (s₂ / 2) * (-s₂ / 2) + (s₃ / 2) * (-s₃ / 2) = 0) ∧
    ((s₀ / 2) * (p * s₀ / 2) + (s₁ / 2) * (-p * s₁ / 2) + (s₂ / 2) * (-p * s₂ / 2) + (s₃ / 2) * (p * s₃ / 2) = 0) ∧
    ((s₀ / 2) * (s₀ / 2) + (-s₁ / 2) * (s₁ / 2) + (s₂ / 2) * (-s₂ / 2) + (-s₃ / 2) * (-s₃ / 2) = 0) ∧
    ((s₀ / 2) * (p * s₀ / 2) + (-s₁ / 2) * (-p * s₁ / 2) + (s₂ / 2) * (-p * s₂ / 2) + (-s₃ / 2) * (p * s₃ / 2) = 0) ∧
    ((s₀ / 2) * (p * s₀ / 2) + (s₁ / 2) * (-p * s₁ / 2) + (-s₂ / 2) * (-p * s₂ / 2) + (-s₃ / 2) * (p * s₃ / 2) = 0) ∧
    -- Exact 4x4 Laplace determinant det[q̂₀, q̂₁, q̂₂, q̂₃] = +1 (SO(4))
    ((s₀ / 2) * ((-s₁ / 2) * ((-s₂ / 2) * (p * s₃ / 2) - (-s₃ / 2) * (-p * s₂ / 2)) -
                 (s₂ / 2) * ((s₁ / 2) * (p * s₃ / 2) - (-s₃ / 2) * (-p * s₁ / 2)) +
                 (-s₃ / 2) * ((s₁ / 2) * (-p * s₂ / 2) - (-s₂ / 2) * (-p * s₁ / 2))) -
     (s₁ / 2) * ((s₀ / 2) * ((-s₂ / 2) * (p * s₃ / 2) - (-s₃ / 2) * (-p * s₂ / 2)) -
                 (s₂ / 2) * ((s₀ / 2) * (p * s₃ / 2) - (-s₃ / 2) * (p * s₀ / 2)) +
                 (-s₃ / 2) * ((s₀ / 2) * (-p * s₂ / 2) - (-s₂ / 2) * (p * s₀ / 2))) +
     (s₂ / 2) * ((s₀ / 2) * ((s₁ / 2) * (p * s₃ / 2) - (-s₃ / 2) * (-p * s₁ / 2)) -
                 (-s₁ / 2) * ((s₀ / 2) * (p * s₃ / 2) - (-s₃ / 2) * (p * s₀ / 2)) +
                 (-s₃ / 2) * ((s₀ / 2) * (-p * s₁ / 2) - (s₁ / 2) * (p * s₀ / 2))) -
     (s₃ / 2) * ((s₀ / 2) * ((s₁ / 2) * (-p * s₂ / 2) - (-s₂ / 2) * (-p * s₁ / 2)) -
                 (-s₁ / 2) * ((s₀ / 2) * (-p * s₂ / 2) - (-s₂ / 2) * (p * s₀ / 2)) +
                 (s₂ / 2) * ((s₀ / 2) * (-p * s₁ / 2) - (s₁ / 2) * (p * s₀ / 2))) = 1) ∧
    (((s₀ * x₀ + s₁ * x₁ + s₂ * x₂ + s₃ * x₃) / 2) ^ 2 +
     ((s₀ * x₀ - s₁ * x₁ + s₂ * x₂ - s₃ * x₃) / 2) ^ 2 +
     ((s₀ * x₀ + s₁ * x₁ - s₂ * x₂ - s₃ * x₃) / 2) ^ 2 +
     ((p * s₀ * x₀ - p * s₁ * x₁ - p * s₂ * x₂ + p * s₃ * x₃) / 2) ^ 2 =
     (x₀ ^ 2 + x₁ ^ 2) + (x₂ ^ 2 + x₃ ^ 2)) := by
  dsimp only
  have hp2 : (s₀ * s₁ * s₂ * s₃) ^ 2 = 1 := by
    have h : (s₀ * s₁ * s₂ * s₃) ^ 2 = s₀ ^ 2 * s₁ ^ 2 * s₂ ^ 2 * s₃ ^ 2 := by ring
    rw [h, hs₀, hs₁, hs₂, hs₃]
    norm_num
  refine ⟨
    by (have h : (s₀ / 2) ^ 2 + (s₁ / 2) ^ 2 + (s₂ / 2) ^ 2 + (s₃ / 2) ^ 2 = (s₀ ^ 2 + s₁ ^ 2 + s₂ ^ 2 + s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; norm_num,
    by (have h : (s₀ / 2) ^ 2 + (-s₁ / 2) ^ 2 + (s₂ / 2) ^ 2 + (-s₃ / 2) ^ 2 = (s₀ ^ 2 + s₁ ^ 2 + s₂ ^ 2 + s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; norm_num,
    by (have h : (s₀ / 2) ^ 2 + (s₁ / 2) ^ 2 + (-s₂ / 2) ^ 2 + (-s₃ / 2) ^ 2 = (s₀ ^ 2 + s₁ ^ 2 + s₂ ^ 2 + s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; norm_num,
    by (have h : (s₀ * s₁ * s₂ * s₃ * s₀ / 2) ^ 2 + (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2) ^ 2 + (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2) ^ 2 + (s₀ * s₁ * s₂ * s₃ * s₃ / 2) ^ 2 = (s₀ * s₁ * s₂ * s₃) ^ 2 * (s₀ ^ 2 + s₁ ^ 2 + s₂ ^ 2 + s₃ ^ 2) / 4 := by ring); rw [h, hp2, hs₀, hs₁, hs₂, hs₃]; norm_num,
    by (have h : (s₀ / 2) * (s₀ / 2) + (s₁ / 2) * (-s₁ / 2) + (s₂ / 2) * (s₂ / 2) + (s₃ / 2) * (-s₃ / 2) = (s₀ ^ 2 - s₁ ^ 2 + s₂ ^ 2 - s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; norm_num,
    by (have h : (s₀ / 2) * (s₀ / 2) + (s₁ / 2) * (s₁ / 2) + (s₂ / 2) * (-s₂ / 2) + (s₃ / 2) * (-s₃ / 2) = (s₀ ^ 2 + s₁ ^ 2 - s₂ ^ 2 - s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; norm_num,
    by (have h : (s₀ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2) + (s₁ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2) + (s₂ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2) + (s₃ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) = (s₀ * s₁ * s₂ * s₃) * (s₀ ^ 2 - s₁ ^ 2 - s₂ ^ 2 + s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; ring,
    by (have h : (s₀ / 2) * (s₀ / 2) + (-s₁ / 2) * (s₁ / 2) + (s₂ / 2) * (-s₂ / 2) + (-s₃ / 2) * (-s₃ / 2) = (s₀ ^ 2 - s₁ ^ 2 - s₂ ^ 2 + s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; norm_num,
    by (have h : (s₀ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2) + (-s₁ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2) + (s₂ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2) + (-s₃ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) = (s₀ * s₁ * s₂ * s₃) * (s₀ ^ 2 + s₁ ^ 2 - s₂ ^ 2 - s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; ring,
    by (have h : (s₀ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2) + (s₁ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2) + (-s₂ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2) + (-s₃ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) = (s₀ * s₁ * s₂ * s₃) * (s₀ ^ 2 - s₁ ^ 2 + s₂ ^ 2 - s₃ ^ 2) / 4 := by ring); rw [h, hs₀, hs₁, hs₂, hs₃]; ring,
    ?_, ?_⟩
  · have hdet :
        (s₀ / 2) * ((-s₁ / 2) * ((-s₂ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) - (-s₃ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2)) -
                    (s₂ / 2) * ((s₁ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) - (-s₃ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2)) +
                    (-s₃ / 2) * ((s₁ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2) - (-s₂ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2))) -
        (s₁ / 2) * ((s₀ / 2) * ((-s₂ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) - (-s₃ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2)) -
                    (s₂ / 2) * ((s₀ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) - (-s₃ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2)) +
                    (-s₃ / 2) * ((s₀ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2) - (-s₂ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2))) +
        (s₂ / 2) * ((s₀ / 2) * ((s₁ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) - (-s₃ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2)) -
                    (-s₁ / 2) * ((s₀ / 2) * (s₀ * s₁ * s₂ * s₃ * s₃ / 2) - (-s₃ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2)) +
                    (-s₃ / 2) * ((s₀ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2) - (s₁ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2))) -
        (s₃ / 2) * ((s₀ / 2) * ((s₁ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2) - (-s₂ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2)) -
                    (-s₁ / 2) * ((s₀ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₂ / 2) - (-s₂ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2)) +
                    (s₂ / 2) * ((s₀ / 2) * (-(s₀ * s₁ * s₂ * s₃) * s₁ / 2) - (s₁ / 2) * (s₀ * s₁ * s₂ * s₃ * s₀ / 2))) =
        (s₀ * s₁ * s₂ * s₃) ^ 2 := by ring
    rw [hdet, hp2]
  · have hparseval :
        ((s₀ * x₀ + s₁ * x₁ + s₂ * x₂ + s₃ * x₃) / 2) ^ 2 +
        ((s₀ * x₀ - s₁ * x₁ + s₂ * x₂ - s₃ * x₃) / 2) ^ 2 +
        ((s₀ * x₀ + s₁ * x₁ - s₂ * x₂ - s₃ * x₃) / 2) ^ 2 +
        ((s₀ * s₁ * s₂ * s₃ * s₀ * x₀ - s₀ * s₁ * s₂ * s₃ * s₁ * x₁ -
          s₀ * s₁ * s₂ * s₃ * s₂ * x₂ + s₀ * s₁ * s₂ * s₃ * s₃ * x₃) / 2) ^ 2 =
        ((s₀ * x₀ + s₁ * x₁ + s₂ * x₂ + s₃ * x₃) / 2) ^ 2 +
        ((s₀ * x₀ - s₁ * x₁ + s₂ * x₂ - s₃ * x₃) / 2) ^ 2 +
        ((s₀ * x₀ + s₁ * x₁ - s₂ * x₂ - s₃ * x₃) / 2) ^ 2 +
        (s₀ * s₁ * s₂ * s₃) ^ 2 * ((s₀ * x₀ - s₁ * x₁ - s₂ * x₂ + s₃ * x₃) / 2) ^ 2 := by ring
    rw [hparseval, hp2, one_mul]
    have hsum :
        ((s₀ * x₀ + s₁ * x₁ + s₂ * x₂ + s₃ * x₃) / 2) ^ 2 +
        ((s₀ * x₀ - s₁ * x₁ + s₂ * x₂ - s₃ * x₃) / 2) ^ 2 +
        ((s₀ * x₀ + s₁ * x₁ - s₂ * x₂ - s₃ * x₃) / 2) ^ 2 +
        ((s₀ * x₀ - s₁ * x₁ - s₂ * x₂ + s₃ * x₃) / 2) ^ 2 =
        s₀ ^ 2 * x₀ ^ 2 + s₁ ^ 2 * x₁ ^ 2 + s₂ ^ 2 * x₂ ^ 2 + s₃ ^ 2 * x₃ ^ 2 := by ring
    rw [hsum, hs₀, hs₁, hs₂, hs₃]
    ring

/-! ## Theorem 3 — 3D Embedded Donut (`T²(R, r) ⊂ ℝ³`) Global Moving Orthonormal Frame (`SO(3)`) -/

/-- **Theorem 3 (Global Smooth Right-Handed `SO(3)` Orthonormal Frame on the 3D Donut `T²(R, r)`):**
    At every point `(φ, θ)` on the embedded 3D donut
    `p(φ, θ) = ((R + r cos θ) cos φ, (R + r cos θ) sin φ, r sin θ)`:
    - `ê_φ = (-sin φ, cos φ, 0)` (toroidal unit tangent around the donut hole),
    - `ê_θ = (-sin θ cos φ, -sin θ sin φ, cos θ)` (poloidal unit tangent around the tube),
    - `n̂   = (cos θ cos φ, cos θ sin φ, sin θ)` (outward unit normal to the donut skin)
    satisfy `‖ê_φ‖² = ‖ê_θ‖² = ‖n̂‖² = 1`, `ê_φ·ê_θ = ê_φ·n̂ = ê_θ·n̂ = 0`, `det[ê_φ, ê_θ, n̂] = +1`
    globally with zero singularities, and `p` satisfies the exact torus ring equations. -/
theorem donut_3d_embedded_torus_right_handed_orthonormal_frame_4d
    (φ θ R r : ℝ) :
    ((-Real.sin φ) ^ 2 + (Real.cos φ) ^ 2 + (0 : ℝ) ^ 2 = 1) ∧
    ((-Real.sin θ * Real.cos φ) ^ 2 + (-Real.sin θ * Real.sin φ) ^ 2 + (Real.cos θ) ^ 2 = 1) ∧
    ((Real.cos θ * Real.cos φ) ^ 2 + (Real.cos θ * Real.sin φ) ^ 2 + (Real.sin θ) ^ 2 = 1) ∧
    ((-Real.sin φ) * (-Real.sin θ * Real.cos φ) + (Real.cos φ) * (-Real.sin θ * Real.sin φ) + 0 * Real.cos θ = 0) ∧
    ((-Real.sin φ) * (Real.cos θ * Real.cos φ) + (Real.cos φ) * (Real.cos θ * Real.sin φ) + 0 * Real.sin θ = 0) ∧
    ((-Real.sin θ * Real.cos φ) * (Real.cos θ * Real.cos φ) +
      (-Real.sin θ * Real.sin φ) * (Real.cos θ * Real.sin φ) + Real.cos θ * Real.sin θ = 0) ∧
    ((-Real.sin φ) * ((-Real.sin θ * Real.sin φ) * Real.sin θ - Real.cos θ * (Real.cos θ * Real.sin φ)) -
      Real.cos φ * ((-Real.sin θ * Real.cos φ) * Real.sin θ - Real.cos θ * (Real.cos θ * Real.cos φ)) +
      0 * ((-Real.sin θ * Real.cos φ) * (Real.cos θ * Real.sin φ) - (-Real.sin θ * Real.sin φ) * (Real.cos θ * Real.cos φ)) = 1) ∧
    (((R + r * Real.cos θ) * Real.cos φ) ^ 2 + ((R + r * Real.cos θ) * Real.sin φ) ^ 2 = (R + r * Real.cos θ) ^ 2) ∧
    (((R + r * Real.cos θ) - R) ^ 2 + (r * Real.sin θ) ^ 2 = r ^ 2) := by
  have hφ : Real.sin φ ^ 2 + Real.cos φ ^ 2 = 1 := Real.sin_sq_add_cos_sq φ
  have hθ : Real.sin θ ^ 2 + Real.cos θ ^ 2 = 1 := Real.sin_sq_add_cos_sq θ
  have hn1 : (-Real.sin φ) ^ 2 + (Real.cos φ) ^ 2 + (0 : ℝ) ^ 2 = 1 := by nlinarith
  have hn2 : (-Real.sin θ * Real.cos φ) ^ 2 + (-Real.sin θ * Real.sin φ) ^ 2 + (Real.cos θ) ^ 2 = 1 := by
    have h : (-Real.sin θ * Real.cos φ) ^ 2 + (-Real.sin θ * Real.sin φ) ^ 2 + (Real.cos θ) ^ 2 =
        Real.sin θ ^ 2 * (Real.sin φ ^ 2 + Real.cos φ ^ 2) + Real.cos θ ^ 2 := by ring
    rw [h, hφ]
    nlinarith
  have hn3 : (Real.cos θ * Real.cos φ) ^ 2 + (Real.cos θ * Real.sin φ) ^ 2 + (Real.sin θ) ^ 2 = 1 := by
    have h : (Real.cos θ * Real.cos φ) ^ 2 + (Real.cos θ * Real.sin φ) ^ 2 + (Real.sin θ) ^ 2 =
        Real.cos θ ^ 2 * (Real.sin φ ^ 2 + Real.cos φ ^ 2) + Real.sin θ ^ 2 := by ring
    rw [h, hφ]
    nlinarith
  have h12 : (-Real.sin φ) * (-Real.sin θ * Real.cos φ) + (Real.cos φ) * (-Real.sin θ * Real.sin φ) + 0 * Real.cos θ = 0 := by ring
  have h13 : (-Real.sin φ) * (Real.cos θ * Real.cos φ) + (Real.cos φ) * (Real.cos θ * Real.sin φ) + 0 * Real.sin θ = 0 := by ring
  have h23 : (-Real.sin θ * Real.cos φ) * (Real.cos θ * Real.cos φ) +
      (-Real.sin θ * Real.sin φ) * (Real.cos θ * Real.sin φ) + Real.cos θ * Real.sin θ = 0 := by
    have h : (-Real.sin θ * Real.cos φ) * (Real.cos θ * Real.cos φ) +
        (-Real.sin θ * Real.sin φ) * (Real.cos θ * Real.sin φ) + Real.cos θ * Real.sin θ =
        Real.cos θ * Real.sin θ * (1 - (Real.sin φ ^ 2 + Real.cos φ ^ 2)) := by ring
    rw [h, hφ]
    ring
  have hdet :
      (-Real.sin φ) * ((-Real.sin θ * Real.sin φ) * Real.sin θ - Real.cos θ * (Real.cos θ * Real.sin φ)) -
      Real.cos φ * ((-Real.sin θ * Real.cos φ) * Real.sin θ - Real.cos θ * (Real.cos θ * Real.cos φ)) +
      0 * ((-Real.sin θ * Real.cos φ) * (Real.cos θ * Real.sin φ) - (-Real.sin θ * Real.sin φ) * (Real.cos θ * Real.cos φ)) = 1 := by
    have h :
        (-Real.sin φ) * ((-Real.sin θ * Real.sin φ) * Real.sin θ - Real.cos θ * (Real.cos θ * Real.sin φ)) -
        Real.cos φ * ((-Real.sin θ * Real.cos φ) * Real.sin θ - Real.cos θ * (Real.cos θ * Real.cos φ)) +
        0 * ((-Real.sin θ * Real.cos φ) * (Real.cos θ * Real.sin φ) - (-Real.sin θ * Real.sin φ) * (Real.cos θ * Real.cos φ)) =
        (Real.sin φ ^ 2 + Real.cos φ ^ 2) * (Real.sin θ ^ 2 + Real.cos θ ^ 2) := by ring
    rw [h, hφ, hθ]
    ring
  have hring1 : ((R + r * Real.cos θ) * Real.cos φ) ^ 2 + ((R + r * Real.cos θ) * Real.sin φ) ^ 2 = (R + r * Real.cos θ) ^ 2 := by
    have h : ((R + r * Real.cos θ) * Real.cos φ) ^ 2 + ((R + r * Real.cos θ) * Real.sin φ) ^ 2 =
        (R + r * Real.cos θ) ^ 2 * (Real.sin φ ^ 2 + Real.cos φ ^ 2) := by ring
    rw [h, hφ]
    ring
  have hring2 : ((R + r * Real.cos θ) - R) ^ 2 + (r * Real.sin θ) ^ 2 = r ^ 2 := by
    have h : ((R + r * Real.cos θ) - R) ^ 2 + (r * Real.sin θ) ^ 2 =
        r ^ 2 * (Real.sin θ ^ 2 + Real.cos θ ^ 2) := by ring
    rw [h, hθ]
    ring
  exact ⟨hn1, hn2, hn3, h12, h13, h23, hdet, hring1, hring2⟩

/-! ## Theorem 4 — 4D Clifford Donut (`S¹ × S¹ ⊂ S³ ⊂ ℝ² ⊕ ℝ²`) Right-Handed `SO(4)` Frame -/

/-- **Theorem 4 (Exact Right-Handed `SO(4)` Frame of the Flat Clifford Donut in `ℝ² ⊕ ℝ²`):**
    On the flat 4D Clifford donut `X(φ, θ) = (cos φ/√2, sin φ/√2, cos θ/√2, sin θ/√2) ∈ S³ ⊂ ℝ² ⊕ ℝ²`:
    - `T̂₁ = (-sin φ, cos φ, 0, 0)` (Plane-1 toroidal unit tangent),
    - `T̂₂ = (0, 0, -sin θ, cos θ)` (Plane-2 poloidal unit tangent),
    - `N̂_rad = (cos φ/√2, sin φ/√2, cos θ/√2, sin θ/√2) = X(φ, θ)` (unit normal to `S³`),
    - `N̂_skin = (cos φ/√2, sin φ/√2, -cos θ/√2, -sin θ/√2)` (unit normal to the donut inside `S³`)
    form an exact right-handed `SO(4)` orthonormal basis (`G = I₄`, `det = +1` globally), with exact
    50/50 Plane-1 / Plane-2 norm split (`‖X_plane1‖² = 1/2`, `‖X_plane2‖² = 1/2`, `‖X‖² = 1`). -/
theorem clifford_4d_two_plane_donut_orthonormal_frame_and_s3_split_4d
    (φ θ : ℝ) :
    ((-Real.sin φ) ^ 2 + (Real.cos φ) ^ 2 + (0 : ℝ) ^ 2 + (0 : ℝ) ^ 2 = 1) ∧
    ((0 : ℝ) ^ 2 + (0 : ℝ) ^ 2 + (-Real.sin θ) ^ 2 + (Real.cos θ) ^ 2 = 1) ∧
    ((Real.cos φ / Real.sqrt 2) ^ 2 + (Real.sin φ / Real.sqrt 2) ^ 2 = (1 : ℝ) / 2) ∧
    ((Real.cos θ / Real.sqrt 2) ^ 2 + (Real.sin θ / Real.sqrt 2) ^ 2 = (1 : ℝ) / 2) ∧
    ((Real.cos φ / Real.sqrt 2) ^ 2 + (Real.sin φ / Real.sqrt 2) ^ 2 +
      (Real.cos θ / Real.sqrt 2) ^ 2 + (Real.sin θ / Real.sqrt 2) ^ 2 = 1) ∧
    ((Real.cos φ / Real.sqrt 2) ^ 2 + (Real.sin φ / Real.sqrt 2) ^ 2 +
      (-Real.cos θ / Real.sqrt 2) ^ 2 + (-Real.sin θ / Real.sqrt 2) ^ 2 = 1) ∧
    ((-Real.sin φ) * 0 + Real.cos φ * 0 + 0 * (-Real.sin θ) + 0 * Real.cos θ = 0) ∧
    ((-Real.sin φ) * (Real.cos φ / Real.sqrt 2) + Real.cos φ * (Real.sin φ / Real.sqrt 2) +
      0 * (Real.cos θ / Real.sqrt 2) + 0 * (Real.sin θ / Real.sqrt 2) = 0) ∧
    ((-Real.sin φ) * (Real.cos φ / Real.sqrt 2) + Real.cos φ * (Real.sin φ / Real.sqrt 2) +
      0 * (-Real.cos θ / Real.sqrt 2) + 0 * (-Real.sin θ / Real.sqrt 2) = 0) ∧
    (0 * (Real.cos φ / Real.sqrt 2) + 0 * (Real.sin φ / Real.sqrt 2) +
      (-Real.sin θ) * (Real.cos θ / Real.sqrt 2) + Real.cos θ * (Real.sin θ / Real.sqrt 2) = 0) ∧
    (0 * (Real.cos φ / Real.sqrt 2) + 0 * (Real.sin φ / Real.sqrt 2) +
      (-Real.sin θ) * (-Real.cos θ / Real.sqrt 2) + Real.cos θ * (-Real.sin θ / Real.sqrt 2) = 0) ∧
    ((Real.cos φ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2) +
      (Real.sin φ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2) +
      (Real.cos θ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) +
      (Real.sin θ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) = 0) ∧
    -- Exact 4x4 Laplace determinant det[T̂₁, T̂₂, N̂_rad, N̂_skin] = +1 (SO(4))
    ((-Real.sin φ) * (0 - (-Real.sin θ) * ((Real.sin φ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) -
                        (Real.sin θ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2)) +
                      Real.cos θ * ((Real.sin φ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) -
                        (Real.cos θ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2))) -
     Real.cos φ * (0 - (-Real.sin θ) * ((Real.cos φ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) -
                        (Real.sin θ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2)) +
                      Real.cos θ * ((Real.cos φ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) -
                        (Real.cos θ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2))) = 1) := by
  have hφ : Real.sin φ ^ 2 + Real.cos φ ^ 2 = 1 := Real.sin_sq_add_cos_sq φ
  have hθ : Real.sin θ ^ 2 + Real.cos θ ^ 2 = 1 := Real.sin_sq_add_cos_sq θ
  have hsq2 : (Real.sqrt 2) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hp1 : (Real.cos φ / Real.sqrt 2) ^ 2 + (Real.sin φ / Real.sqrt 2) ^ 2 = (1 : ℝ) / 2 := by
    rw [div_pow, div_pow, hsq2]
    linarith
  have hp2 : (Real.cos θ / Real.sqrt 2) ^ 2 + (Real.sin θ / Real.sqrt 2) ^ 2 = (1 : ℝ) / 2 := by
    rw [div_pow, div_pow, hsq2]
    linarith
  have hp2neg : (-Real.cos θ / Real.sqrt 2) ^ 2 + (-Real.sin θ / Real.sqrt 2) ^ 2 = (1 : ℝ) / 2 := by
    rw [div_pow, div_pow, neg_sq, neg_sq, hsq2]
    linarith
  have hrad_skin :
      (Real.cos φ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2) +
      (Real.sin φ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2) +
      (Real.cos θ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) +
      (Real.sin θ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) = 0 := by
    have h :
        (Real.cos φ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2) +
        (Real.sin φ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2) +
        (Real.cos θ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) +
        (Real.sin θ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) =
        ((Real.cos φ / Real.sqrt 2) ^ 2 + (Real.sin φ / Real.sqrt 2) ^ 2) -
        ((Real.cos θ / Real.sqrt 2) ^ 2 + (Real.sin θ / Real.sqrt 2) ^ 2) := by ring
    rw [h, hp1, hp2]
    ring
  have hdet4 :
      (-Real.sin φ) * (0 - (-Real.sin θ) * ((Real.sin φ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) -
                          (Real.sin θ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2)) +
                        Real.cos θ * ((Real.sin φ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) -
                          (Real.cos θ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2))) -
      Real.cos φ * (0 - (-Real.sin θ) * ((Real.cos φ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) -
                          (Real.sin θ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2)) +
                        Real.cos θ * ((Real.cos φ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) -
                          (Real.cos θ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2))) = 1 := by
    have h :
        (-Real.sin φ) * (0 - (-Real.sin θ) * ((Real.sin φ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) -
                            (Real.sin θ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2)) +
                          Real.cos θ * ((Real.sin φ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) -
                            (Real.cos θ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2))) -
        Real.cos φ * (0 - (-Real.sin θ) * ((Real.cos φ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) -
                            (Real.sin θ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2)) +
                          Real.cos θ * ((Real.cos φ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) -
                            (Real.cos θ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2))) =
        2 * (Real.sin φ ^ 2 + Real.cos φ ^ 2) * (Real.sin θ ^ 2 + Real.cos θ ^ 2) / (Real.sqrt 2) ^ 2 := by ring
    rw [h, hφ, hθ, hsq2]
    norm_num
  refine ⟨by nlinarith, by nlinarith, hp1, hp2, by linarith, by linarith,
    by ring, by ring, by ring, by ring, by ring, hrad_skin, hdet4⟩

/-! ## Theorem 5 — Milestone F42 Capstone (Tier A-Core & Strict Tier-2 Horizon Lock) -/

/-- **Theorem 5 (Milestone F42 Capstone — Quadratic `SO(3)`/`SO(3,1)`/`SO(4)` + Donut Frames & Tier-2 Lock):**
    Unites the 3D 8-octant `SO(3)` frame, Lorentzian `SO(3,1)` light-cone pair, `SU(3)` `120° → 90°`
    Cartan bridge, 4D right-handed `SO(4)` Hadamard frame, 3D embedded donut `SO(3)` frame, and 4D
    Clifford donut `SO(4)` frame with native 4D `SU(3)` gauge invariance while strictly certifying
    `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f42_quadratic_system_and_donut_orthonormal_frames_capstone_4d
    (L : ℕ) [NeZero L] (hL : 2 ≤ L) (β M_F φ θ R r θ₁ θ₂ : ℝ) (hβ : 0 ≤ β)
    (s₀ s₁ s₂ s₃ : ℝ) (hs₀ : s₀ ^ 2 = 1) (hs₁ : s₁ ^ 2 = 1) (hs₂ : s₂ ^ 2 = 1) (hs₃ : s₃ ^ 2 = 1)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F) :
    ((s₁ / Real.sqrt 3) * ((-s₂ / Real.sqrt 2) * (-2 * s₁ * s₂ / Real.sqrt 6) - 0 * (s₁ * s₃ / Real.sqrt 6)) -
      (s₂ / Real.sqrt 3) * ((s₁ / Real.sqrt 2) * (-2 * s₁ * s₂ / Real.sqrt 6) - 0 * (s₂ * s₃ / Real.sqrt 6)) +
      (s₃ / Real.sqrt 3) * ((s₁ / Real.sqrt 2) * (s₁ * s₃ / Real.sqrt 6) - (-s₂ / Real.sqrt 2) * (s₂ * s₃ / Real.sqrt 6)) = 1) ∧
    (((θ₁ - θ₂) / Real.sqrt 2) ^ 2 + (3 * (θ₁ + θ₂) / Real.sqrt 6) ^ 2 =
      2 * (θ₁ ^ 2 + θ₁ * θ₂ + θ₂ ^ 2)) ∧
    ((s₀ / 2) ^ 2 + (s₁ / 2) ^ 2 + (s₂ / 2) ^ 2 + (s₃ / 2) ^ 2 = 1) ∧
    ((-Real.sin φ) * ((-Real.sin θ * Real.sin φ) * Real.sin θ - Real.cos θ * (Real.cos θ * Real.sin φ)) -
      Real.cos φ * ((-Real.sin θ * Real.cos φ) * Real.sin θ - Real.cos θ * (Real.cos θ * Real.cos φ)) +
      0 * ((-Real.sin θ * Real.cos φ) * (Real.cos θ * Real.sin φ) - (-Real.sin θ * Real.sin φ) * (Real.cos θ * Real.cos φ)) = 1) ∧
    ((-Real.sin φ) * (0 - (-Real.sin θ) * ((Real.sin φ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) -
                        (Real.sin θ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2)) +
                      Real.cos θ * ((Real.sin φ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) -
                        (Real.cos θ / Real.sqrt 2) * (Real.sin φ / Real.sqrt 2))) -
     Real.cos φ * (0 - (-Real.sin θ) * ((Real.cos φ / Real.sqrt 2) * (-Real.sin θ / Real.sqrt 2) -
                        (Real.sin θ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2)) +
                      Real.cos θ * ((Real.cos φ / Real.sqrt 2) * (-Real.cos θ / Real.sqrt 2) -
                        (Real.cos θ / Real.sqrt 2) * (Real.cos φ / Real.sqrt 2))) = 1) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT1 := quadratic_8_octant_right_handed_orthonormal_frame_3d s₁ s₂ s₃ θ₁ θ₂ hs₁ hs₂ hs₃
  have hT2 := quadratic_two_plane_4d_hadamard_orthonormal_frame_and_norm_preservation_4d s₀ s₁ s₂ s₃ 0 0 0 0 hs₀ hs₁ hs₂ hs₃
  have hT3 := donut_3d_embedded_torus_right_handed_orthonormal_frame_4d φ θ R r
  have hT4 := clifford_4d_two_plane_donut_orthonormal_frame_and_s3_split_4d φ θ
  have hF40 := milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
    L hL β M_F hβ g U F hF_cont hF_bound 1
  exact ⟨hT1.2.2.2.2.2.2.1, hT1.2.2.2.2.2.2.2.2.2.2.2.1, hT2.1, hT3.2.2.2.2.2.2.1,
    hT4.2.2.2.2.2.2.2.2.2.2.2.2, hF40.2.2.1, hF40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF42QuadraticSystemAndTorusOrthonormalFramesBridge
