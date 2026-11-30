import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic

/-!
# YM254: Kerr Ring Singularity vs. Schwarzschild Point and Pinched Toroidal Ergoregion Geometry

Formalizes the stationary macroscopic toroidal geometry of rotating general relativity (`Petrov D`):
1. `ym254_kerr_schild_ring_singularity_vs_schwarzschild_point`:
   In Kerr–Schild Cartesian coordinates `(x, y, z)`, the oblate-spheroidal polynomial
   `r⁴ - (x² + y² + z² - a²) r² - a² z² = 0` collapses at `a = 0, r = 0` to the `0D` Schwarzschild
   point `x = y = z = 0`, whereas for every non-zero spin `a ≠ 0`, `r = 0` on `x² + y² + z² = a²`
   forces `z = 0 ∧ x² + y² = a²`—an exact `1D` equatorial ring of positive squared diameter `4 a² > 0`.
2. `ym254_pinched_toroidal_ergoregion_and_frame_dragging_swirl`:
   For `0 < a ≤ M` and `cosTheta² ≤ 1`, proves:
   - Polar pinch `r_ergo(±1) - r_+ = 0` at the rotation axis `θ = 0, π`,
   - Non-negative ergoregion belt thickness `r_+ ≤ r_ergo(cosTheta)` everywhere,
   - Strict equatorial toroidal bulge `r_ergo(0) = 2 M` and `0 < r_ergo(0) - r_+`,
   - Exact outer-horizon quadratic root `r_+² - 2 M r_+ + a² = 0` and positive horizon frame-dragging
     numerator `2 M r_+ - (r_+² + a² cosTheta²) = a² (1 - cosTheta²) > 0` whenever `cosTheta² < 1`.

Author: Qamar Munawer
Date: November 28, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

/-- Kerr–Schild oblate-spheroidal quartic polynomial `r⁴ - (x² + y² + z² - a²) r² - a² z²`. -/
def kerrSchildQuartic (x y z a r : ℝ) : ℝ :=
  r ^ 4 - (x ^ 2 + y ^ 2 + z ^ 2 - a ^ 2) * r ^ 2 - a ^ 2 * z ^ 2

/-- Kerr outer event horizon radius `r_+ = M + √(M² - a²)`. -/
noncomputable def kerrOuterHorizon (M a : ℝ) : ℝ :=
  M + Real.sqrt (M ^ 2 - a ^ 2)

/-- Kerr static-limit (ergosphere) radius `r_ergo(θ) = M + √(M² - a² cos²θ)`. -/
noncomputable def kerrErgoRadius (M a cosTheta : ℝ) : ℝ :=
  M + Real.sqrt (M ^ 2 - a ^ 2 * cosTheta ^ 2)

/-- 1. KERR–SCHILD EQUATORIAL RING SINGULARITY (`a ≠ 0`) VS. SCHWARZSCHILD `0D` POINT (`a = 0`) (`0` AXIOMS): -/
theorem ym254_kerr_schild_ring_singularity_vs_schwarzschild_point
    (x y z a : ℝ) :
    (x ^ 2 + y ^ 2 + z ^ 2 = 0 ↔ x = 0 ∧ y = 0 ∧ z = 0) ∧
    (a ≠ 0 →
      ((kerrSchildQuartic x y z a 0 = 0 ∧ x ^ 2 + y ^ 2 + z ^ 2 = a ^ 2) ↔
        (z = 0 ∧ x ^ 2 + y ^ 2 = a ^ 2))) ∧
    (a ≠ 0 →
      kerrSchildQuartic a 0 0 a 0 = 0 ∧
      kerrSchildQuartic (-a) 0 0 a 0 = 0 ∧
      (a - (-a)) ^ 2 = 4 * a ^ 2 ∧
      0 < 4 * a ^ 2) := by
  refine ⟨?_, ?_, ?_⟩
  · constructor
    · intro hxyz
      have hx2 : x ^ 2 = 0 := by nlinarith [sq_nonneg x, sq_nonneg y, sq_nonneg z]
      have hy2 : y ^ 2 = 0 := by nlinarith [sq_nonneg x, sq_nonneg y, sq_nonneg z]
      have hz2 : z ^ 2 = 0 := by nlinarith [sq_nonneg x, sq_nonneg y, sq_nonneg z]
      exact ⟨sq_eq_zero_iff.mp hx2, sq_eq_zero_iff.mp hy2, sq_eq_zero_iff.mp hz2⟩
    · rintro ⟨rfl, rfl, rfl⟩
      ring
  · intro ha
    unfold kerrSchildQuartic
    constructor
    · rintro ⟨hq, hrad⟩
      have haz : a ^ 2 * z ^ 2 = 0 := by linarith
      have ha2 : a ^ 2 ≠ 0 := pow_ne_zero 2 ha
      have hz2 : z ^ 2 = 0 := (mul_eq_zero.mp haz).resolve_left ha2
      have hz0 : z = 0 := sq_eq_zero_iff.mp hz2
      subst hz0
      exact ⟨rfl, by linarith⟩
    · rintro ⟨rfl, hxy⟩
      exact ⟨by ring, by linarith⟩
  · intro ha
    unfold kerrSchildQuartic
    have ha2_pos : 0 < a ^ 2 := sq_pos_of_ne_zero ha
    exact ⟨by ring, by ring, by ring, by linarith⟩

/-- 2. PINCHED TOROIDAL ERGOREGION BELT & MANDATORY HORIZON FRAME-DRAGGING (`0` AXIOMS): -/
theorem ym254_pinched_toroidal_ergoregion_and_frame_dragging_swirl
    (M a cosTheta : ℝ) (ha_pos : 0 < a) (haM : a ≤ M) (hcos : cosTheta ^ 2 ≤ 1) :
    (kerrErgoRadius M a 1 - kerrOuterHorizon M a = 0 ∧
     kerrErgoRadius M a (-1) - kerrOuterHorizon M a = 0) ∧
    kerrOuterHorizon M a ≤ kerrErgoRadius M a cosTheta ∧
    (kerrErgoRadius M a 0 = 2 * M ∧
     0 < kerrErgoRadius M a 0 - kerrOuterHorizon M a) ∧
    (kerrOuterHorizon M a ^ 2 - 2 * M * kerrOuterHorizon M a + a ^ 2 = 0 ∧
     2 * M * kerrOuterHorizon M a - (kerrOuterHorizon M a ^ 2 + a ^ 2 * cosTheta ^ 2) =
       a ^ 2 * (1 - cosTheta ^ 2) ∧
     (cosTheta ^ 2 < 1 →
       0 < 2 * M * kerrOuterHorizon M a - (kerrOuterHorizon M a ^ 2 + a ^ 2 * cosTheta ^ 2))) := by
  have hM_nonneg : 0 ≤ M := by linarith
  have hdiff_nonneg : 0 ≤ M ^ 2 - a ^ 2 := by nlinarith
  have hsqrt_M2 : Real.sqrt (M ^ 2) = M := Real.sqrt_sq hM_nonneg
  refine ⟨⟨?_, ?_⟩, ?_, ⟨?_, ?_⟩, ⟨?_, ?_, ?_⟩⟩
  · unfold kerrErgoRadius kerrOuterHorizon
    ring_nf
  · unfold kerrErgoRadius kerrOuterHorizon
    ring_nf
  · unfold kerrOuterHorizon kerrErgoRadius
    have hle : M ^ 2 - a ^ 2 ≤ M ^ 2 - a ^ 2 * cosTheta ^ 2 := by
      have hmul : a ^ 2 * cosTheta ^ 2 ≤ a ^ 2 * 1 :=
        mul_le_mul_of_nonneg_left hcos (sq_nonneg a)
      linarith
    linarith [Real.sqrt_le_sqrt hle]
  · unfold kerrErgoRadius
    have h0 : M ^ 2 - a ^ 2 * (0 : ℝ) ^ 2 = M ^ 2 := by ring
    rw [h0, hsqrt_M2]
    ring
  · unfold kerrErgoRadius kerrOuterHorizon
    have h0 : M ^ 2 - a ^ 2 * (0 : ℝ) ^ 2 = M ^ 2 := by ring
    rw [h0, hsqrt_M2]
    have hlt_sq : M ^ 2 - a ^ 2 < M ^ 2 := by nlinarith [sq_pos_of_pos ha_pos]
    have hlt_sqrt : Real.sqrt (M ^ 2 - a ^ 2) < Real.sqrt (M ^ 2) :=
      Real.sqrt_lt_sqrt hdiff_nonneg hlt_sq
    rw [hsqrt_M2] at hlt_sqrt
    linarith
  · unfold kerrOuterHorizon
    set s := Real.sqrt (M ^ 2 - a ^ 2)
    have hs2 : s ^ 2 = M ^ 2 - a ^ 2 := Real.sq_sqrt hdiff_nonneg
    calc (M + s) ^ 2 - 2 * M * (M + s) + a ^ 2
        = s ^ 2 - (M ^ 2 - a ^ 2) := by ring
      _ = 0 := by linarith
  · have hroot : kerrOuterHorizon M a ^ 2 - 2 * M * kerrOuterHorizon M a + a ^ 2 = 0 := by
      unfold kerrOuterHorizon
      set s := Real.sqrt (M ^ 2 - a ^ 2)
      have hs2 : s ^ 2 = M ^ 2 - a ^ 2 := Real.sq_sqrt hdiff_nonneg
      nlinarith
    linarith
  · intro hstrict
    have hroot : kerrOuterHorizon M a ^ 2 - 2 * M * kerrOuterHorizon M a + a ^ 2 = 0 := by
      unfold kerrOuterHorizon
      set s := Real.sqrt (M ^ 2 - a ^ 2)
      have hs2 : s ^ 2 = M ^ 2 - a ^ 2 := Real.sq_sqrt hdiff_nonneg
      nlinarith
    have hpos : 0 < a ^ 2 * (1 - cosTheta ^ 2) :=
      mul_pos (sq_pos_of_pos ha_pos) (by linarith)
    linarith

end YangMillsBlueprint.Certificates
