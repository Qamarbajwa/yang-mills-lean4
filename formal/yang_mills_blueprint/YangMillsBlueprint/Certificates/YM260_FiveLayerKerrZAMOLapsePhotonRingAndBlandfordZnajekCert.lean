/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# YM260: Five-Layer Kerr Geometry, ZAMO vs. Static Clock Zeros, Photon-Ring Spin Splitting, and Blandford–Znajek Impedance Certificate

Completes **Stage 4 (`Toroidal Horizon & Magnetic Dynamo`)** of the four-stage Energy-to-Gravity
pipeline natively inside `YangMillsBlueprint` (`0` `sorry`, `0` custom axioms):

1. **Five-Layer Kerr Interior/Exterior Radial Ordering & Distinct Clock Zeros:**
   For `0 < a ≤ M` and `cos²θ ≤ 1`, proves the complete five-surface ordering
   `0 ≤ r_ergo⁻(θ) ≤ r₋ ≤ M ≤ r₊ ≤ r_ergo⁺(θ) ≤ 2M` with equatorial inner-ergosphere touch
   `r_ergo⁻(π/2) = 0` on the ring singularity core. Strictly inside the outer ergosphere
   `r₊ < r < r_ergo⁺(θ)`, proves that the static-observer clock numerator `g_tt_num = Δ - a² sin²θ`
   has already flipped negative (`< 0`, forcing frame-dragging swirl) while the locally
   non-rotating ZAMO lapse factor `Δ = (r - r₊)(r - r₋) > 0` remains strictly positive (permitting
   causal escape and Penrose rotational extraction).
2. **Equatorial Photon-Ring Spin Splitting & Blandford–Znajek Magnetic Torus Impedance:**
   Certifies the Kerr equatorial photon-orbit cubic `P_ph(M, a, r) = r(r - 3M)² - 4Ma²`:
   Schwarzschild photon sphere `r_ph = 3M` with Event Horizon Telescope critical shadow squared
   impact parameter `b_crit² = (3M)³ / (3M - 2M) = 27 M²`, extremal `a = M` spin splitting into
   prograde `r_ph⁺ = M` and retrograde `r_ph⁻ = 4M` (`Δr_ph = 3M > 0`), and the Blandford–Znajek
   magnetic torus extraction law `P_BZ = κ Ω_F (Ω_H - Ω_F) = κ Ω_H² / 4 - κ (Ω_F - Ω_H / 2)²`,
   uniquely maximized at half-speed horizon impedance matching `Ω_F = Ω_H / 2`.

Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/

namespace YangMillsBlueprint.Certificates

/-- Inner ergosphere radius `r_ergo⁻(θ) = M - √(M² - a² cos²θ)`. -/
noncomputable def innerErgoRadius (M a cosθ : ℝ) : ℝ :=
  M - Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2)

/-- Inner Cauchy horizon radius `r₋ = M - √(M² - a²)`. -/
noncomputable def innerHorizonRadius (M a : ℝ) : ℝ :=
  M - Real.sqrt (M ^ 2 - a ^ 2)

/-- Outer event horizon radius `r₊ = M + √(M² - a²)`. -/
noncomputable def outerHorizonRadius (M a : ℝ) : ℝ :=
  M + Real.sqrt (M ^ 2 - a ^ 2)

/-- Outer ergosphere radius `r_ergo⁺(θ) = M + √(M² - a² cos²θ)`. -/
noncomputable def outerErgoRadius (M a cosθ : ℝ) : ℝ :=
  M + Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2)

/-- Kerr horizon polynomial `Δ(r) = r² - 2Mr + a²` governing ZAMO lapse `α² = Δ Σ / A`. -/
def kerrDelta (M a r : ℝ) : ℝ :=
  r ^ 2 - 2 * M * r + a ^ 2

/-- Static-observer clock numerator `Δ(r) - a²(1 - cos²θ) = r² - 2Mr + a² cos²θ` (`g_tt = -num / Σ`). -/
def kerrStaticGttNum (M a r cosθ : ℝ) : ℝ :=
  kerrDelta M a r - a ^ 2 * (1 - cosθ ^ 2)

/-- Kerr equatorial circular photon-orbit cubic `P_ph(M, a, r) = r(r - 3M)² - 4Ma²`. -/
def kerrPhotonCubic (M a r : ℝ) : ℝ :=
  r * (r - 3 * M) ^ 2 - 4 * M * a ^ 2

/-- Squared critical photon impact radius `b_crit² = r_ph³ / (r_ph - 2M)` for `a = 0`. -/
noncomputable def schwarzschildShadowSq (M r_ph : ℝ) : ℝ :=
  r_ph ^ 3 / (r_ph - 2 * M)

/-- Blandford–Znajek relativistic magnetic torus extraction power `P_BZ = κ Ω_F (Ω_H - Ω_F)`. -/
def blandfordZnajekPower (κ Ω_H Ω_F : ℝ) : ℝ :=
  κ * Ω_F * (Ω_H - Ω_F)

/-- 1. FIVE-LAYER KERR RADIAL NESTING & ZAMO VS. STATIC CLOCK ZEROS (`0` AXIOMS): -/
theorem ym260_five_layer_kerr_nesting_and_zamo_vs_static_clock_zeros
    (M a cosθ r : ℝ) (ha : 0 < a) (hMa : a ≤ M) (hcos : cosθ ^ 2 ≤ 1)
    (hr_low : outerHorizonRadius M a < r) (hr_high : r < outerErgoRadius M a cosθ) :
    (0 ≤ innerErgoRadius M a cosθ ∧
      innerErgoRadius M a cosθ ≤ innerHorizonRadius M a ∧
      innerHorizonRadius M a ≤ M ∧
      M ≤ outerHorizonRadius M a ∧
      outerHorizonRadius M a ≤ outerErgoRadius M a cosθ ∧
      outerErgoRadius M a cosθ ≤ 2 * M ∧
      innerErgoRadius M a 0 = 0) ∧
    (kerrDelta M a r = (r - outerHorizonRadius M a) * (r - innerHorizonRadius M a) ∧
      0 < kerrDelta M a r ∧
      kerrStaticGttNum M a r cosθ < 0) := by
  have hM_pos : 0 < M := lt_of_lt_of_le ha hMa
  have ha2_pos : 0 < a ^ 2 := sq_pos_of_pos ha
  have h_disc_hor_nonneg : 0 ≤ M ^ 2 - a ^ 2 := by nlinarith [ha, hMa]
  have h_a2cos_le : a ^ 2 * cosθ ^ 2 ≤ a ^ 2 := by nlinarith [ha2_pos, hcos]
  have h_a2cos_nonneg : 0 ≤ a ^ 2 * cosθ ^ 2 := by positivity
  have h_disc_ergo_nonneg : 0 ≤ M ^ 2 - a ^ 2 * cosθ ^ 2 := by linarith
  have h_sqrt_hor_nonneg : 0 ≤ Real.sqrt (M ^ 2 - a ^ 2) := Real.sqrt_nonneg _
  have h_sqrt_le : Real.sqrt (M ^ 2 - a ^ 2) ≤ Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2) := by
    apply Real.sqrt_le_sqrt
    linarith
  have h_sqrt_ergo_le_M : Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2) ≤ M := by
    calc Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2)
      _ ≤ Real.sqrt (M ^ 2) := Real.sqrt_le_sqrt (by linarith)
      _ = M := Real.sqrt_sq (le_of_lt hM_pos)
  have h_eq_touch : innerErgoRadius M a 0 = 0 := by
    dsimp [innerErgoRadius]
    have h0 : M ^ 2 - a ^ 2 * 0 ^ 2 = M ^ 2 := by ring
    rw [h0, Real.sqrt_sq (le_of_lt hM_pos), sub_self]
  have h_delta_fact :
      kerrDelta M a r = (r - outerHorizonRadius M a) * (r - innerHorizonRadius M a) := by
    dsimp [kerrDelta, outerHorizonRadius, innerHorizonRadius]
    have hsq : Real.sqrt (M ^ 2 - a ^ 2) ^ 2 = M ^ 2 - a ^ 2 :=
      Real.sq_sqrt h_disc_hor_nonneg
    calc r ^ 2 - 2 * M * r + a ^ 2
      _ = (r - M) ^ 2 - (M ^ 2 - a ^ 2) := by ring
      _ = (r - M) ^ 2 - Real.sqrt (M ^ 2 - a ^ 2) ^ 2 := by rw [hsq]
      _ = (r - (M + Real.sqrt (M ^ 2 - a ^ 2))) *
            (r - (M - Real.sqrt (M ^ 2 - a ^ 2))) := by ring
  have h_inner_le_outer : innerHorizonRadius M a ≤ outerHorizonRadius M a := by
    dsimp [innerHorizonRadius, outerHorizonRadius]
    linarith
  have h_delta_pos : 0 < kerrDelta M a r := by
    rw [h_delta_fact]
    exact mul_pos (by linarith) (by linarith)
  have h_gtt_fact :
      kerrStaticGttNum M a r cosθ =
        (r - outerErgoRadius M a cosθ) * (r - innerErgoRadius M a cosθ) := by
    dsimp [kerrStaticGttNum, kerrDelta, outerErgoRadius, innerErgoRadius]
    have hsq : Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2) ^ 2 = M ^ 2 - a ^ 2 * cosθ ^ 2 :=
      Real.sq_sqrt h_disc_ergo_nonneg
    calc r ^ 2 - 2 * M * r + a ^ 2 - a ^ 2 * (1 - cosθ ^ 2)
      _ = (r - M) ^ 2 - (M ^ 2 - a ^ 2 * cosθ ^ 2) := by ring
      _ = (r - M) ^ 2 - Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2) ^ 2 := by rw [hsq]
      _ = (r - (M + Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2))) *
            (r - (M - Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2))) := by ring
  have h_ergo_in_le_hor_out : innerErgoRadius M a cosθ ≤ outerHorizonRadius M a := by
    dsimp [innerErgoRadius, outerHorizonRadius]
    have h_s2_nonneg : 0 ≤ Real.sqrt (M ^ 2 - a ^ 2 * cosθ ^ 2) := Real.sqrt_nonneg _
    linarith
  have h_gtt_neg : kerrStaticGttNum M a r cosθ < 0 := by
    rw [h_gtt_fact]
    exact mul_neg_of_neg_of_pos (by linarith) (by linarith)
  refine ⟨⟨?_, ?_, ?_, ?_, ?_, ?_, h_eq_touch⟩, ⟨h_delta_fact, h_delta_pos, h_gtt_neg⟩⟩
  · dsimp [innerErgoRadius]; linarith
  · dsimp [innerErgoRadius, innerHorizonRadius]; linarith
  · dsimp [innerHorizonRadius]; linarith
  · dsimp [outerHorizonRadius]; linarith
  · dsimp [outerHorizonRadius, outerErgoRadius]; linarith
  · dsimp [outerErgoRadius]; linarith

/-- 2. KERR PHOTON-RING SPIN SPLITTING & BLANDFORD–ZNAJEK MAGNETIC TORUS IMPEDANCE (`0` AXIOMS): -/
theorem ym260_kerr_photon_ring_spin_splitting_and_blandford_znajek_impedance
    (M κ Ω_H Ω_F : ℝ) (hM : 0 < M) (hκ : 0 < κ) :
    (kerrPhotonCubic M 0 (3 * M) = 0 ∧
      schwarzschildShadowSq M (3 * M) = 27 * M ^ 2 ∧
      kerrPhotonCubic M M M = 0 ∧
      kerrPhotonCubic M M (4 * M) = 0 ∧
      4 * M - M = 3 * M ∧
      0 < 3 * M) ∧
    (blandfordZnajekPower κ Ω_H Ω_F =
        (κ * Ω_H ^ 2) / 4 - κ * (Ω_F - Ω_H / 2) ^ 2 ∧
      blandfordZnajekPower κ Ω_H Ω_F ≤ (κ * Ω_H ^ 2) / 4 ∧
      (blandfordZnajekPower κ Ω_H Ω_F = (κ * Ω_H ^ 2) / 4 ↔ Ω_F = Ω_H / 2)) := by
  have hM0 : M ≠ 0 := ne_of_gt hM
  have h_sch_shadow : schwarzschildShadowSq M (3 * M) = 27 * M ^ 2 := by
    dsimp [schwarzschildShadowSq]
    have hden : 3 * M - 2 * M = M := by ring
    have hnum : (3 * M) ^ 3 = (27 * M ^ 2) * M := by ring
    rw [hden, hnum, mul_div_cancel_right₀ _ hM0]
  have h_bz_sq :
      blandfordZnajekPower κ Ω_H Ω_F =
        (κ * Ω_H ^ 2) / 4 - κ * (Ω_F - Ω_H / 2) ^ 2 := by
    dsimp [blandfordZnajekPower]
    ring
  have h_bz_pen_nonneg : 0 ≤ κ * (Ω_F - Ω_H / 2) ^ 2 :=
    mul_nonneg (le_of_lt hκ) (sq_nonneg _)
  have h_bz_le : blandfordZnajekPower κ Ω_H Ω_F ≤ (κ * Ω_H ^ 2) / 4 := by
    rw [h_bz_sq]
    linarith
  have h_bz_iff :
      blandfordZnajekPower κ Ω_H Ω_F = (κ * Ω_H ^ 2) / 4 ↔ Ω_F = Ω_H / 2 := by
    rw [h_bz_sq]
    constructor
    · intro heq
      have hzero : κ * (Ω_F - Ω_H / 2) ^ 2 = 0 := by linarith
      rcases mul_eq_zero.mp hzero with hκ0 | hsq0
      · exfalso; exact (ne_of_gt hκ) hκ0
      · have hdiff : Ω_F - Ω_H / 2 = 0 := sq_eq_zero_iff.mp hsq0
        linarith
    · intro hopt
      rw [hopt]
      ring
  refine ⟨⟨?_, h_sch_shadow, ?_, ?_, by ring, by linarith⟩, ⟨h_bz_sq, h_bz_le, h_bz_iff⟩⟩
  · dsimp [kerrPhotonCubic]; ring
  · dsimp [kerrPhotonCubic]; ring
  · dsimp [kerrPhotonCubic]; ring

end YangMillsBlueprint.Certificates
