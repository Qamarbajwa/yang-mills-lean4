import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM225_BakryEmeryGamma2HessianAndOllivierRicciDiamondCert

/-!
# YM255: Penrose–Robinson Twisting Null Congruence and Nested Clifford Torus Foliation

Formalizes why twisting null geodesic congruences (Penrose's twistor Robinson congruence) foliate
nested tori around an equatorial focal ring and avoid `0D` point caustics:
1. `ym255_robinson_skew_null_congruence_throat_and_angular_momentum`:
   For focal ring radius `a > 0` and torus radii `(R, r₀)` satisfying `R² - r₀² = a²` (`0 < r₀ < R`),
   every skew Robinson ray `x(λ) = a c - λ (r₀/R) s`, `y(λ) = a s + λ (r₀/R) c`, `z(λ) = λ (a/R)`
   (`c² + s² = 1`) moves at unit light speed `1 - (vx² + vy² + vz²) = 0`, carries strictly positive
   conserved axial angular momentum `x(λ) vy - y(λ) vx = a r₀ / R > 0`, and satisfies the exact
   radial-time hyperboloidal throat identity `x(λ)² + y(λ)² + z(λ)² = a² + λ² ≥ a² > 0`—avoiding the
   origin `x = y = z = 0` for all `λ ∈ ℝ`.
2. `ym255_nested_clifford_torus_foliation_hole_clearance_and_sachs_barrier`:
   Every Clifford torus `(X, Y, Z) = ((R + r₀ c₂) c₁, (R + r₀ c₂) s₁, r₀ s₂)` (`c₁² + s₁² = 1`,
   `c₂² + s₂² = 1`, `R² - r₀² = a²`, `0 < r₀ < R`) satisfies the quartic torus equation
   `(X² + Y² + Z² + a²)² = 4 R² (X² + Y²)`, maintains strict central-hole clearance
   `(R - r₀)² ≤ X² + Y²` (`0 < (R - r₀)²`), and couples directly to the Sachs vorticity barrier
   `-Tr(B²) > 0` (`YM225`) whenever `θ² / 4 + (σ_p² + σ_x²) < ω_rot²`.

Author: Qamar Munawer
Date: November 28, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

open scoped Matrix

/-- Spatial `x`-coordinate of a skew Robinson null ray at affine time `lam`. -/
noncomputable def robinsonX (a R r0 c s lam : ℝ) : ℝ := a * c - lam * (r0 / R) * s

/-- Spatial `y`-coordinate of a skew Robinson null ray at affine time `lam`. -/
noncomputable def robinsonY (a R r0 c s lam : ℝ) : ℝ := a * s + lam * (r0 / R) * c

/-- Spatial `z`-coordinate of a skew Robinson null ray at affine time `lam`. -/
noncomputable def robinsonZ (a R lam : ℝ) : ℝ := lam * (a / R)

/-- 1. PENROSE–ROBINSON SKEW NULL CONGRUENCE, CONSERVED `L_z`, & ANTI-CAUSTIC THROAT (`0` AXIOMS): -/
theorem ym255_robinson_skew_null_congruence_throat_and_angular_momentum
    (a R r0 c s lam : ℝ)
    (ha : 0 < a) (hr0 : 0 < r0) (hR : 0 < R)
    (hfocal : R ^ 2 - r0 ^ 2 = a ^ 2)
    (hcs : c ^ 2 + s ^ 2 = 1) :
    let vx := -(r0 / R) * s
    let vy := (r0 / R) * c
    let vz := a / R
    (1 ^ 2 - (vx ^ 2 + vy ^ 2 + vz ^ 2) = 0) ∧
    (robinsonX a R r0 c s lam * vy - robinsonY a R r0 c s lam * vx = a * r0 / R ∧
     0 < a * r0 / R) ∧
    (robinsonX a R r0 c s lam ^ 2 + robinsonY a R r0 c s lam ^ 2 + robinsonZ a R lam ^ 2 =
       a ^ 2 + lam ^ 2 ∧
     a ^ 2 ≤ robinsonX a R r0 c s lam ^ 2 + robinsonY a R r0 c s lam ^ 2 + robinsonZ a R lam ^ 2 ∧
     0 < robinsonX a R r0 c s lam ^ 2 + robinsonY a R r0 c s lam ^ 2 + robinsonZ a R lam ^ 2) := by
  dsimp only
  have hR_ne : R ≠ 0 := hR.ne'
  have hsum_R2 : r0 ^ 2 + a ^ 2 = R ^ 2 := by linarith
  have hunit_div : (r0 / R) ^ 2 + (a / R) ^ 2 = 1 := by
    field_simp [hR_ne]
    exact hsum_R2
  refine ⟨?_, ⟨?_, ?_⟩, ?_⟩
  · have h1 : (-(r0 / R) * s) ^ 2 + (r0 / R * c) ^ 2 + (a / R) ^ 2 =
        (r0 / R) ^ 2 * (c ^ 2 + s ^ 2) + (a / R) ^ 2 := by ring
    rw [h1, hcs, mul_one, hunit_div]
    norm_num
  · unfold robinsonX robinsonY
    have h2 : (a * c - lam * (r0 / R) * s) * (r0 / R * c) -
        (a * s + lam * (r0 / R) * c) * (-(r0 / R) * s) =
        (a * (r0 / R)) * (c ^ 2 + s ^ 2) := by ring
    rw [h2, hcs, mul_one]
    ring
  · exact div_pos (mul_pos ha hr0) hR
  · have hrad :
        robinsonX a R r0 c s lam ^ 2 + robinsonY a R r0 c s lam ^ 2 + robinsonZ a R lam ^ 2 =
          a ^ 2 + lam ^ 2 := by
      unfold robinsonX robinsonY robinsonZ
      have h3 : (a * c - lam * (r0 / R) * s) ^ 2 +
          (a * s + lam * (r0 / R) * c) ^ 2 + (lam * (a / R)) ^ 2 =
          a ^ 2 * (c ^ 2 + s ^ 2) + lam ^ 2 * ((r0 / R) ^ 2 * (c ^ 2 + s ^ 2) + (a / R) ^ 2) := by
        ring
      rw [h3, hcs, mul_one, mul_one, hunit_div, mul_one]
    refine ⟨hrad, ?_, ?_⟩
    · rw [hrad]; nlinarith [sq_nonneg lam]
    · rw [hrad]; nlinarith [sq_pos_of_pos ha, sq_nonneg lam]

/-- 2. NESTED CLIFFORD TORUS FOLIATION, HOLE NON-CLOSURE & SACHS ANTI-CAUSTIC BARRIER (`0` AXIOMS): -/
theorem ym255_nested_clifford_torus_foliation_hole_clearance_and_sachs_barrier
    (a R r0 c1 s1 c2 s2 θ σ_p σ_x ω_rot : ℝ)
    (hr0 : 0 < r0) (hrR : r0 < R)
    (hfocal : R ^ 2 - r0 ^ 2 = a ^ 2)
    (hcs1 : c1 ^ 2 + s1 ^ 2 = 1)
    (hcs2 : c2 ^ 2 + s2 ^ 2 = 1)
    (hω : θ ^ 2 / 4 + (σ_p ^ 2 + σ_x ^ 2) < ω_rot ^ 2) :
    let X := (R + r0 * c2) * c1
    let Y := (R + r0 * c2) * s1
    let Z := r0 * s2
    ((X ^ 2 + Y ^ 2 + Z ^ 2 + a ^ 2) ^ 2 = 4 * R ^ 2 * (X ^ 2 + Y ^ 2)) ∧
    ((R - r0) ^ 2 ≤ X ^ 2 + Y ^ 2 ∧
     (R - r0) ^ 2 ≤ X ^ 2 + Y ^ 2 + Z ^ 2 ∧
     X ^ 2 + Y ^ 2 + Z ^ 2 ≤ (R + r0) ^ 2 ∧
     0 < (R - r0) ^ 2) ∧
    (0 < -Matrix.trace (ym225SachsMatrix θ σ_p σ_x ω_rot * ym225SachsMatrix θ σ_p σ_x ω_rot)) := by
  dsimp only
  have hc2_ge : -1 ≤ c2 := by nlinarith [sq_nonneg (c2 + 1), sq_nonneg s2]
  have hc2_le : c2 ≤ 1 := by nlinarith [sq_nonneg (c2 - 1), sq_nonneg s2]
  have hXY : ((R + r0 * c2) * c1) ^ 2 + ((R + r0 * c2) * s1) ^ 2 = (R + r0 * c2) ^ 2 := by
    calc ((R + r0 * c2) * c1) ^ 2 + ((R + r0 * c2) * s1) ^ 2
        = (R + r0 * c2) ^ 2 * (c1 ^ 2 + s1 ^ 2) := by ring
      _ = (R + r0 * c2) ^ 2 := by rw [hcs1, mul_one]
  have hXYZ : ((R + r0 * c2) * c1) ^ 2 + ((R + r0 * c2) * s1) ^ 2 + (r0 * s2) ^ 2 =
      R ^ 2 + 2 * R * r0 * c2 + r0 ^ 2 := by
    rw [hXY]
    calc (R + r0 * c2) ^ 2 + (r0 * s2) ^ 2
        = R ^ 2 + 2 * R * r0 * c2 + r0 ^ 2 * (c2 ^ 2 + s2 ^ 2) := by ring
      _ = R ^ 2 + 2 * R * r0 * c2 + r0 ^ 2 := by rw [hcs2, mul_one]
  refine ⟨?_, ⟨?_, ?_, ?_, ?_⟩, ?_⟩
  · rw [hXYZ, hXY, ← hfocal]
    ring
  · rw [hXY]
    have hlow : R - r0 ≤ R + r0 * c2 := by nlinarith
    have hpos : 0 ≤ R - r0 := by linarith
    nlinarith
  · rw [hXYZ]
    have hR_pos : 0 < R := lt_trans hr0 hrR
    have h2Rr0 : 0 ≤ 2 * R * r0 := mul_nonneg (by linarith) hr0.le
    have hc2_p1 : 0 ≤ c2 + 1 := by linarith
    have hprod : 0 ≤ (2 * R * r0) * (c2 + 1) := mul_nonneg h2Rr0 hc2_p1
    linarith [show R ^ 2 + 2 * R * r0 * c2 + r0 ^ 2 - (R - r0) ^ 2 = (2 * R * r0) * (c2 + 1) by ring]
  · rw [hXYZ]
    have hR_pos : 0 < R := lt_trans hr0 hrR
    have h2Rr0 : 0 ≤ 2 * R * r0 := mul_nonneg (by linarith) hr0.le
    have hc2_m1 : 0 ≤ 1 - c2 := by linarith
    have hprod : 0 ≤ (2 * R * r0) * (1 - c2) := mul_nonneg h2Rr0 hc2_m1
    linarith [show (R + r0) ^ 2 - (R ^ 2 + 2 * R * r0 * c2 + r0 ^ 2) = (2 * R * r0) * (1 - c2) by ring]
  · have hpos : 0 < R - r0 := by linarith
    exact sq_pos_of_pos hpos
  · have hsachs := (ym225_ollivier_ricci_sachs_antifocusing_and_cocycle_gluing.{0}.2.1 θ σ_p σ_x ω_rot).2
    linarith

end YangMillsBlueprint.Certificates
