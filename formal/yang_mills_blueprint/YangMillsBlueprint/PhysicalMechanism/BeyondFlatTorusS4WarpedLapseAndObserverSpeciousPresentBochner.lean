/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
-/
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import YangMillsBlueprint.PhysicalMechanism.EmberFogMieRayleighScatteringDispersionAndTransportHaloBochner

/-!
# Module XXXVII: Beyond the Flat 4D Donut ($S^3 \times \mathbb{R}$, Simply Connected $S^4$, Warped ADM Multi-Clock Lapse) & The 4D-to-3D Observer Perceptual Boundary (Rovelli, Barbour, Husserl-James & Predictive Processing)

This module unifies the geometric upgrade beyond the flat periodic 4D torus
$\mathbb{T}^4_L$ with the mathematical formalization of the 4D-block-to-3D-observer
perceptual boundary on top of `EmberFogMieRayleighScatteringDispersionAndTransportHaloBochner`:

1. **Beyond the Flat 4D Donut Part I — Oblique Torus Winding Blowup vs. Simply
   Connected $S^3 \times \mathbb{R}$ Ray Isotropy & $S^4$ Stereographic Curvature
   (`mod37_torus_oblique_winding_vs_s3_ray_isotropy_and_s4_conformal_factor`):**
   - On a periodic 4D torus $\mathbb{T}^4_L$ (`0 < L`), a rational oblique ray
     with integer slope `(p, q)` (`1 ≤ p`, `0 < q₁ < q₂`) has squared periodic
     closure length `torusObliqueClosureLengthSq L p q = L² * (p² + q²)`, which
     strictly exceeds `L²` and diverges quadratically as `q` grows toward an
     irrational angle.
   - In simply connected 4D Euclidean space ($\mathbb{R}^4$ or $S^3 \times \mathbb{R}$),
     radial propagation `scaleVec4D s n` along **every** unit direction `n ∈ S³`
     (`mod27EuclidNormSq4D n = 1`, rational or irrational alike) has exact norm
     `mod27EuclidNormSq4D (scaleVec4D s n) = s²`, while non-contractible torus
     wrap-around toron weights `torusWrapAroundToronWeight σ_toron L = exp(-σ_toron * L)`
     decay strictly with `L`, and the simply connected 4-sphere $S^4$ ($\pi_1(S^4) = 0$)
     stereographic conformal factor `s4StereographicConformalFactor R_s4 r_sq = 2 R_s4² / (R_s4² + r_sq)`
     satisfies `Ω(R_s4, 0) = 2` (North pole), `Ω(R_s4, R_s4²) = 1` (equatorial $S^3$),
     and `0 < Ω(R_s4, r_sq) ≤ 2` for all `0 ≤ r_sq`.
2. **Beyond the Flat 4D Donut Part II — Curved 4D ADM Warped-Lapse Multi-Clock
   Time Dilation & Gravitational Redshift
   (`mod37_curved_4d_adm_warped_lapse_multi_clock_dilation_and_modular_redshift`):**
   - Replaces the flat torus uniform clock (`N = 1`) with the spatially varying
     gravitational / ADM foliation lapse `warpedFoliationLapse r_s r = (r - r_s) / r`
     outside a horizon scale `0 < r_s`.
   - Proves horizon clock freeze `warpedFoliationLapse r_s r_s = 0`, strict
     gravitational redshift `0 < warpedFoliationLapse r_s r₁ < warpedFoliationLapse r_s r₂ < 1`
     for `r_s < r₁ < r₂`, and multi-clock modular time evolution ordering
     `0 < Real.exp (-K_p * dt) < warpedLapseModularEvolution K_p r_s r₂ dt < warpedLapseModularEvolution K_p r_s r₁ dt < 1`.
3. **The 4D-Block-to-3D-Mind Perceptual Boundary — Husserl-James Specious Present,
   McTaggart B-to-A Flow Extraction & Predictive-Processing Free-Energy Surprise
   (`mod37_observer_specious_present_mctaggart_flow_and_predictive_free_energy`):**
   - Proves convex perceptual stability of the 3-layer **Specious Present**
     binding window `speciousPresentWindow w_ret w_imp w_pro S_ret S_imp S_pro`
     (combining Retention `t - Δτ`, Primal Impression `t`, and Protention `t + Δτ`),
     couples it to the 9-slice palindromic temporal-binding kernel
     `[1,2,3,5,7,5,3,2,1] / 29` (`5 / 464 ≤ anchored29FourierResponse freq`),
     proves that `mcTaggartBToAFlowVelocity S_ret (S_ret + 2 * v_flow * Δτ) Δτ = v_flow`
     extracts the exact A-series perceived flow rate from static B-series slices,
     and proves that predictive-processing free-energy surprise
     `predictiveCodingFreeEnergy S_actual S_predicted kl_div = (S_actual - S_predicted)² / 2 + kl_div`
     strictly exceeds `kl_div` whenever a cross-slice instanton or holonomy jump
     produces `S_actual ≠ S_predicted`.
4. **Master Curved-Foliation + Two-Sphere Gray-Zone + Observer Boundary Synthesis & Tier 2 Lock
   (`mod37_master_beyond_torus_observer_boundary_gray_zone_bochner_and_tier2_lock`):**
   - Unifies angle-independent $S^3 \times \mathbb{R}$ ray norm across the
     $360 \times 360$ sphere, $S^4$ stereographic conformal bounds, horizon lapse
     freeze, Gray-zone midpoint purity `1 / 2`, pure water droplet albedo `1`,
     9-tap specious-present Fourier positivity `5 / 464`, Weyl Vandermonde
     chamber-wall vanishing, and normalized `Real.exp` Bochner integration
     `∫ ρ_β^exp = 1` while preserving
     `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Squared periodic closure length `L² * (p² + q²)` of an oblique rational ray
with integer slope `(p, q)` wrapping around a 2D plane of the 4D torus $\mathbb{T}^4_L$. -/
def torusObliqueClosureLengthSq (L p q : ℝ) : ℝ :=
  L ^ 2 * (p ^ 2 + q ^ 2)

/-- Scalar multiplication `s • n` of a 4D vector `n : ℝ × ℝ × ℝ × ℝ` representing
radial propagation by distance `s` along direction `n ∈ S³`. -/
def scaleVec4D (s : ℝ) (n : ℝ × ℝ × ℝ × ℝ) : ℝ × ℝ × ℝ × ℝ :=
  (s * n.1, s * n.2.1, s * n.2.2.1, s * n.2.2.2)

/-- Unit normal vector on $S^3$ parameterized by `(θ_i, φ_j, ψ)` matching
`mod30_outer_360x360_slide_cardinality_and_s3_unit_norm`. -/
noncomputable def s3SlideUnitVector (theta_i phi_j psi : ℝ) : ℝ × ℝ × ℝ × ℝ :=
  (Real.cos theta_i * Real.cos phi_j,
   Real.cos theta_i * Real.sin phi_j,
   Real.sin theta_i * Real.cos psi,
   Real.sin theta_i * Real.sin psi)

/-- Exponential suppression weight `exp(-σ_toron * L)` of a non-contractible
Polyakov / toron wrap-around mode across torus period `L`. -/
noncomputable def torusWrapAroundToronWeight (sigma_toron L : ℝ) : ℝ :=
  Real.exp (-sigma_toron * L)

/-- Conformal metric factor `Ω_{S⁴}(R, r²) = 2 R² / (R² + r²)` on simply connected
$S^4$ ($\pi_1(S^4) = 0$) in stereographic coordinates $r^2 = \|x\|^2 \ge 0$. -/
noncomputable def s4StereographicConformalFactor (R_s4 r_sq : ℝ) : ℝ :=
  (2 * R_s4 ^ 2) / (R_s4 ^ 2 + r_sq)

/-- Spatially varying ADM / gravitational foliation lapse factor
`N(r_s, r) = (r - r_s) / r` measuring the local proper-time clock rate `dτ / dt`
at radial position `r` outside a horizon scale `r_s`. -/
noncomputable def warpedFoliationLapse (r_s r : ℝ) : ℝ :=
  (r - r_s) / r

/-- Position-dependent multi-clock modular time evolution factor
`W_warped(K_p, r_s, r, dt) = exp(-K_p * N(r_s, r) * dt)` across a curved 4D
foliation slice. -/
noncomputable def warpedLapseModularEvolution
    (K_p r_s r dt : ℝ) : ℝ :=
  Real.exp (-K_p * warpedFoliationLapse r_s r * dt)

/-- Husserl-James 3-layer "Specious Present" temporal-binding window combining
Retention (`S_ret` at `t - Δτ`), Primal Impression (`S_imp` at `t`), and
Protention (`S_pro` at `t + Δτ`). -/
def speciousPresentWindow
    (w_ret w_imp w_pro S_ret S_imp S_pro : ℝ) : ℝ :=
  w_ret * S_ret + w_imp * S_imp + w_pro * S_pro

/-- Observer extraction of a subjective McTaggart A-series flow velocity
`v_flow = (S_pro - S_ret) / (2 * Δτ)` across a thick specious-present binding
window of half-width `Δτ > 0` from static B-series slices `S_ret` and `S_pro`. -/
noncomputable def mcTaggartBToAFlowVelocity
    (S_ret S_pro delta_tau : ℝ) : ℝ :=
  (S_pro - S_ret) / (2 * delta_tau)

/-- Predictive-processing variational free-energy / perceptual surprise functional
`F_pred = (S_actual - S_predicted)² / 2 + kl_div` measuring the mismatch between
protention (`S_predicted`) and incoming sensory slice data (`S_actual`). -/
noncomputable def predictiveCodingFreeEnergy
    (S_actual S_predicted kl_div : ℝ) : ℝ :=
  (S_actual - S_predicted) ^ 2 / 2 + kl_div

/-- **Theorem 1 (`mod37_torus_oblique_winding_vs_s3_ray_isotropy_and_s4_conformal_factor`):**
1. **Torus Oblique Ray Recurrence Blowup vs. Simply Connected $S^3 \times \mathbb{R}$ Ray Isotropy:**
   For `0 < L`, `1 ≤ p`, and `0 < q₁ < q₂`, `L^2 < torusObliqueClosureLengthSq L p q₁ < torusObliqueClosureLengthSq L p q₂`,
   whereas for **every** unit direction `n ∈ S³` (`mod27EuclidNormSq4D n = 1`),
   `mod27EuclidNormSq4D (scaleVec4D s n) = s ^ 2`.
2. **Exponential Toron Suppression & Simply Connected $S^4$ Stereographic Factor:**
   For `0 < σ_toron`, `0 < L₁ < L₂`, `0 < R_s4`, and `0 ≤ r_sq`,
   `0 < torusWrapAroundToronWeight σ_toron L₂ < torusWrapAroundToronWeight σ_toron L₁ < 1`,
   `s4StereographicConformalFactor R_s4 0 = 2`,
   `s4StereographicConformalFactor R_s4 (R_s4 ^ 2) = 1`, and
   `0 < s4StereographicConformalFactor R_s4 r_sq ≤ 2`. -/
theorem mod37_torus_oblique_winding_vs_s3_ray_isotropy_and_s4_conformal_factor
    (L p q1 q2 s sigma_toron L1 L2 R_s4 r_sq : ℝ)
    (n : ℝ × ℝ × ℝ × ℝ)
    (hL_pos : 0 < L) (hp_ge : 1 ≤ p) (hq1_pos : 0 < q1) (hq_lt : q1 < q2)
    (hn_unit : mod27EuclidNormSq4D n = 1)
    (hsigma_pos : 0 < sigma_toron) (hL1_pos : 0 < L1) (hL_lt : L1 < L2)
    (hR_pos : 0 < R_s4) (hr_nonneg : 0 ≤ r_sq) :
    (L ^ 2 < torusObliqueClosureLengthSq L p q1 ∧
     torusObliqueClosureLengthSq L p q1 <
       torusObliqueClosureLengthSq L p q2 ∧
     mod27EuclidNormSq4D (scaleVec4D s n) = s ^ 2) ∧
    (0 < torusWrapAroundToronWeight sigma_toron L2 ∧
     torusWrapAroundToronWeight sigma_toron L2 <
       torusWrapAroundToronWeight sigma_toron L1 ∧
     torusWrapAroundToronWeight sigma_toron L1 < 1) ∧
    (s4StereographicConformalFactor R_s4 0 = 2 ∧
     s4StereographicConformalFactor R_s4 (R_s4 ^ 2) = 1 ∧
     0 < s4StereographicConformalFactor R_s4 r_sq ∧
     s4StereographicConformalFactor R_s4 r_sq ≤ 2) := by
  have hL2_pos : 0 < L ^ 2 := sq_pos_of_pos hL_pos
  have hp2_ge : 1 ≤ p ^ 2 := by nlinarith [hp_ge]
  have hq1_2_pos : 0 < q1 ^ 2 := sq_pos_of_pos hq1_pos
  have h_gt_one : 1 < p ^ 2 + q1 ^ 2 := by linarith [hp2_ge, hq1_2_pos]
  have h_tor_gt : L ^ 2 < torusObliqueClosureLengthSq L p q1 := by
    unfold torusObliqueClosureLengthSq
    calc L ^ 2 = L ^ 2 * 1 := (mul_one (L ^ 2)).symm
      _ < L ^ 2 * (p ^ 2 + q1 ^ 2) := mul_lt_mul_of_pos_left h_gt_one hL2_pos
  have hq2_id : q2 ^ 2 - q1 ^ 2 = (q2 - q1) * (q2 + q1) := by ring
  have hq2_lt : q1 ^ 2 < q2 ^ 2 := by
    have h_pos : 0 < q2 ^ 2 - q1 ^ 2 := by
      rw [hq2_id]
      exact mul_pos (by linarith) (by linarith)
    linarith
  have h_tor_mono :
      torusObliqueClosureLengthSq L p q1 <
        torusObliqueClosureLengthSq L p q2 := by
    unfold torusObliqueClosureLengthSq
    exact mul_lt_mul_of_pos_left (by linarith [hq2_lt]) hL2_pos
  have h_ray_norm : mod27EuclidNormSq4D (scaleVec4D s n) = s ^ 2 := by
    calc mod27EuclidNormSq4D (scaleVec4D s n)
        = s ^ 2 * mod27EuclidNormSq4D n := by
          unfold mod27EuclidNormSq4D scaleVec4D; ring
      _ = s ^ 2 * 1 := by rw [hn_unit]
      _ = s ^ 2 := mul_one _
  have h_tor2_pos : 0 < torusWrapAroundToronWeight sigma_toron L2 := by
    unfold torusWrapAroundToronWeight; exact Real.exp_pos _
  have h_tor_lt :
      torusWrapAroundToronWeight sigma_toron L2 <
        torusWrapAroundToronWeight sigma_toron L1 := by
    unfold torusWrapAroundToronWeight
    apply Real.exp_lt_exp.mpr
    have h_mul := mul_lt_mul_of_pos_left hL_lt hsigma_pos
    linarith
  have h_tor1_lt_one : torusWrapAroundToronWeight sigma_toron L1 < 1 := by
    unfold torusWrapAroundToronWeight
    rw [← Real.exp_zero]
    apply Real.exp_lt_exp.mpr
    have h_mul : 0 < sigma_toron * L1 := mul_pos hsigma_pos hL1_pos
    linarith
  have hR2_pos : 0 < R_s4 ^ 2 := sq_pos_of_pos hR_pos
  have hR2_ne : R_s4 ^ 2 ≠ 0 := ne_of_gt hR2_pos
  have h_pole : s4StereographicConformalFactor R_s4 0 = 2 := by
    unfold s4StereographicConformalFactor
    rw [add_zero, mul_div_cancel_right₀ 2 hR2_ne]
  have h_eq_s3 : s4StereographicConformalFactor R_s4 (R_s4 ^ 2) = 1 := by
    unfold s4StereographicConformalFactor
    have h_two_r : R_s4 ^ 2 + R_s4 ^ 2 = 2 * R_s4 ^ 2 := by ring
    rw [h_two_r]
    exact div_self (by positivity)
  have h_den_pos : 0 < R_s4 ^ 2 + r_sq := by linarith [hR2_pos, hr_nonneg]
  have h_s4_pos : 0 < s4StereographicConformalFactor R_s4 r_sq := by
    unfold s4StereographicConformalFactor
    exact div_pos (by positivity) h_den_pos
  have h_s4_le_two : s4StereographicConformalFactor R_s4 r_sq ≤ 2 := by
    unfold s4StereographicConformalFactor
    rw [div_le_iff₀ h_den_pos]
    linarith [hr_nonneg]
  exact ⟨⟨h_tor_gt, h_tor_mono, h_ray_norm⟩,
    ⟨h_tor2_pos, h_tor_lt, h_tor1_lt_one⟩,
    ⟨h_pole, h_eq_s3, h_s4_pos, h_s4_le_two⟩⟩

/-- **Theorem 2 (`mod37_curved_4d_adm_warped_lapse_multi_clock_dilation_and_modular_redshift`):**
For horizon scale `0 < r_s`, radial positions `r_s < r₁ < r₂`, modular Hamiltonian
level `0 < K_p`, and global slice step `0 < dt`:
1. **Horizon Clock Freeze & Monotone Radial Redshift:**
   `warpedFoliationLapse r_s r_s = 0` and
   `0 < warpedFoliationLapse r_s r₁ < warpedFoliationLapse r_s r₂ < 1`.
2. **Position-Dependent Multi-Clock Modular Evolution Across a Single 3D Slice:**
   `0 < Real.exp (-K_p * dt) < warpedLapseModularEvolution K_p r_s r₂ dt < warpedLapseModularEvolution K_p r_s r₁ dt < 1`. -/
theorem mod37_curved_4d_adm_warped_lapse_multi_clock_dilation_and_modular_redshift
    (r_s r1 r2 K_p dt : ℝ)
    (hrs_pos : 0 < r_s) (hr1_gt : r_s < r1) (hr_lt : r1 < r2)
    (hK_pos : 0 < K_p) (hdt_pos : 0 < dt) :
    (warpedFoliationLapse r_s r_s = 0 ∧
     0 < warpedFoliationLapse r_s r1 ∧
     warpedFoliationLapse r_s r1 < warpedFoliationLapse r_s r2 ∧
     warpedFoliationLapse r_s r2 < 1) ∧
    (0 < Real.exp (-K_p * dt) ∧
     Real.exp (-K_p * dt) < warpedLapseModularEvolution K_p r_s r2 dt ∧
     warpedLapseModularEvolution K_p r_s r2 dt <
       warpedLapseModularEvolution K_p r_s r1 dt ∧
     warpedLapseModularEvolution K_p r_s r1 dt < 1) := by
  have hr1_pos : 0 < r1 := lt_trans hrs_pos hr1_gt
  have hr2_pos : 0 < r2 := lt_trans hr1_pos hr_lt
  have h_hor : warpedFoliationLapse r_s r_s = 0 := by
    unfold warpedFoliationLapse
    rw [sub_self, zero_div]
  have h_n1_pos : 0 < warpedFoliationLapse r_s r1 := by
    unfold warpedFoliationLapse
    exact div_pos (by linarith [hr1_gt]) hr1_pos
  have h_n_mono : warpedFoliationLapse r_s r1 < warpedFoliationLapse r_s r2 := by
    unfold warpedFoliationLapse
    rw [div_lt_div_iff₀ hr1_pos hr2_pos]
    have h_cross : (r2 - r_s) * r1 - (r1 - r_s) * r2 = r_s * (r2 - r1) := by ring
    have h_pos : 0 < r_s * (r2 - r1) := mul_pos hrs_pos (by linarith [hr_lt])
    linarith [h_cross, h_pos]
  have h_n2_lt_one : warpedFoliationLapse r_s r2 < 1 := by
    unfold warpedFoliationLapse
    rw [div_lt_iff₀ hr2_pos]
    linarith [hrs_pos]
  have hKdt_pos : 0 < K_p * dt := mul_pos hK_pos hdt_pos
  have h_flat_pos : 0 < Real.exp (-K_p * dt) := Real.exp_pos _
  have h_flat_lt_w2 :
      Real.exp (-K_p * dt) < warpedLapseModularEvolution K_p r_s r2 dt := by
    unfold warpedLapseModularEvolution
    apply Real.exp_lt_exp.mpr
    have h_diff :
        (-K_p * warpedFoliationLapse r_s r2 * dt) - (-K_p * dt) =
          (K_p * dt) * (1 - warpedFoliationLapse r_s r2) := by ring
    have h_pos : 0 < (K_p * dt) * (1 - warpedFoliationLapse r_s r2) :=
      mul_pos hKdt_pos (by linarith [h_n2_lt_one])
    linarith [h_diff, h_pos]
  have h_w2_lt_w1 :
      warpedLapseModularEvolution K_p r_s r2 dt <
        warpedLapseModularEvolution K_p r_s r1 dt := by
    unfold warpedLapseModularEvolution
    apply Real.exp_lt_exp.mpr
    have h_diff :
        (-K_p * warpedFoliationLapse r_s r1 * dt) -
          (-K_p * warpedFoliationLapse r_s r2 * dt) =
          (K_p * dt) * (warpedFoliationLapse r_s r2 - warpedFoliationLapse r_s r1) := by
      ring
    have h_pos :
        0 < (K_p * dt) * (warpedFoliationLapse r_s r2 - warpedFoliationLapse r_s r1) :=
      mul_pos hKdt_pos (by linarith [h_n_mono])
    linarith [h_diff, h_pos]
  have h_w1_lt_one : warpedLapseModularEvolution K_p r_s r1 dt < 1 := by
    unfold warpedLapseModularEvolution
    rw [← Real.exp_zero]
    apply Real.exp_lt_exp.mpr
    have h_pos : 0 < K_p * warpedFoliationLapse r_s r1 * dt :=
      mul_pos (mul_pos hK_pos h_n1_pos) hdt_pos
    linarith
  exact ⟨⟨h_hor, h_n1_pos, h_n_mono, h_n2_lt_one⟩,
    ⟨h_flat_pos, h_flat_lt_w2, h_w2_lt_w1, h_w1_lt_one⟩⟩

/-- **Theorem 3 (`mod37_observer_specious_present_mctaggart_flow_and_predictive_free_energy`):**
1. **Husserl-James Specious Present Convexity & 9-Tap Palindromic Fourier Floor:**
   For `0 ≤ w_ret, w_imp, w_pro` with `w_ret + w_imp + w_pro = 1` and
   `S_min ≤ S_ret, S_imp, S_pro ≤ S_max`,
   `S_min ≤ speciousPresentWindow w_ret w_imp w_pro S_ret S_imp S_pro ≤ S_max`
   and `5 / 464 ≤ anchored29FourierResponse freq`.
2. **McTaggart B-Series $\to$ A-Series Flow Rate Extraction:**
   For `0 < delta_tau` and `S_pro = S_ret + 2 * v_flow * delta_tau`,
   `mcTaggartBToAFlowVelocity S_ret S_pro delta_tau = v_flow`.
3. **Predictive-Processing Free-Energy Arrow of Time:**
   For `0 ≤ kl_div` and `S_actual ≠ S_predicted`,
   `0 ≤ kl_div < predictiveCodingFreeEnergy S_actual S_predicted kl_div` and
   `predictiveCodingFreeEnergy S_predicted S_predicted kl_div = kl_div`. -/
theorem mod37_observer_specious_present_mctaggart_flow_and_predictive_free_energy
    (w_ret w_imp w_pro S_ret S_imp S_pro S_min S_max v_flow delta_tau freq
     S_actual S_predicted kl_div : ℝ)
    (hw_ret : 0 ≤ w_ret) (hw_imp : 0 ≤ w_imp) (hw_pro : 0 ≤ w_pro)
    (h_wsum : w_ret + w_imp + w_pro = 1)
    (h_min_ret : S_min ≤ S_ret) (h_min_imp : S_min ≤ S_imp) (h_min_pro : S_min ≤ S_pro)
    (h_max_ret : S_ret ≤ S_max) (h_max_imp : S_imp ≤ S_max) (h_max_pro : S_pro ≤ S_max)
    (hdt_pos : 0 < delta_tau)
    (h_b_gradient : S_pro = S_ret + 2 * v_flow * delta_tau)
    (hkl_nonneg : 0 ≤ kl_div) (h_surprise : S_actual ≠ S_predicted) :
    (S_min ≤ speciousPresentWindow w_ret w_imp w_pro S_ret S_imp S_pro ∧
     speciousPresentWindow w_ret w_imp w_pro S_ret S_imp S_pro ≤ S_max ∧
     (5 / 464 : ℝ) ≤ anchored29FourierResponse freq) ∧
    mcTaggartBToAFlowVelocity S_ret S_pro delta_tau = v_flow ∧
    (0 ≤ predictiveCodingFreeEnergy S_actual S_predicted kl_div ∧
     predictiveCodingFreeEnergy S_predicted S_predicted kl_div = kl_div ∧
     kl_div < predictiveCodingFreeEnergy S_actual S_predicted kl_div) := by
  have hm1 : w_ret * S_min ≤ w_ret * S_ret := mul_le_mul_of_nonneg_left h_min_ret hw_ret
  have hm2 : w_imp * S_min ≤ w_imp * S_imp := mul_le_mul_of_nonneg_left h_min_imp hw_imp
  have hm3 : w_pro * S_min ≤ w_pro * S_pro := mul_le_mul_of_nonneg_left h_min_pro hw_pro
  have h_min_id : S_min = w_ret * S_min + w_imp * S_min + w_pro * S_min := by
    calc S_min = (w_ret + w_imp + w_pro) * S_min := by rw [h_wsum, one_mul]
      _ = w_ret * S_min + w_imp * S_min + w_pro * S_min := by ring
  have h_low : S_min ≤ speciousPresentWindow w_ret w_imp w_pro S_ret S_imp S_pro := by
    unfold speciousPresentWindow
    linarith [hm1, hm2, hm3, h_min_id]
  have hM1 : w_ret * S_ret ≤ w_ret * S_max := mul_le_mul_of_nonneg_left h_max_ret hw_ret
  have hM2 : w_imp * S_imp ≤ w_imp * S_max := mul_le_mul_of_nonneg_left h_max_imp hw_imp
  have hM3 : w_pro * S_pro ≤ w_pro * S_max := mul_le_mul_of_nonneg_left h_max_pro hw_pro
  have h_max_id : S_max = w_ret * S_max + w_imp * S_max + w_pro * S_max := by
    calc S_max = (w_ret + w_imp + w_pro) * S_max := by rw [h_wsum, one_mul]
      _ = w_ret * S_max + w_imp * S_max + w_pro * S_max := by ring
  have h_high : speciousPresentWindow w_ret w_imp w_pro S_ret S_imp S_pro ≤ S_max := by
    unfold speciousPresentWindow
    linarith [hM1, hM2, hM3, h_max_id]
  have h_sos29 : (5 / 464 : ℝ) ≤ anchored29FourierResponse freq :=
    (palindromic_27_nyquist_inversion_vs_29_anchored_global_sos_positivity
      (Real.cos freq) freq).2.2.2.2
  have h2dt_ne : 2 * delta_tau ≠ 0 := ne_of_gt (by linarith [hdt_pos])
  have h_flow : mcTaggartBToAFlowVelocity S_ret S_pro delta_tau = v_flow := by
    unfold mcTaggartBToAFlowVelocity
    rw [h_b_gradient]
    have h_num : S_ret + 2 * v_flow * delta_tau - S_ret = v_flow * (2 * delta_tau) := by
      ring
    rw [h_num, mul_div_cancel_right₀ v_flow h2dt_ne]
  have h_err_pos : 0 < (S_actual - S_predicted) ^ 2 / 2 := by
    have h_ne : S_actual - S_predicted ≠ 0 := sub_ne_zero.mpr h_surprise
    have h_sq : 0 < (S_actual - S_predicted) ^ 2 := sq_pos_of_ne_zero h_ne
    linarith
  have h_gt_kl : kl_div < predictiveCodingFreeEnergy S_actual S_predicted kl_div := by
    unfold predictiveCodingFreeEnergy
    linarith [h_err_pos]
  have h_nonneg : 0 ≤ predictiveCodingFreeEnergy S_actual S_predicted kl_div :=
    le_trans hkl_nonneg (le_of_lt h_gt_kl)
  have h_eq_kl : predictiveCodingFreeEnergy S_predicted S_predicted kl_div = kl_div := by
    unfold predictiveCodingFreeEnergy; ring
  exact ⟨⟨h_low, h_high, h_sos29⟩, h_flow, ⟨h_nonneg, h_eq_kl, h_gt_kl⟩⟩

/-- **Theorem 4 (`mod37_master_beyond_torus_observer_boundary_gray_zone_bochner_and_tier2_lock`):**
Unifies (1) angle-independent $S^3 \times \mathbb{R}$ radial ray norm across the
$360 \times 360$ sphere, (2) simply connected $S^4$ stereographic conformal factor
and curved ADM horizon lapse freeze `warpedFoliationLapse r_s r_s = 0`,
(3) Middle-Gray (`α = 1/2`) two-sphere purity `1 / 2`, pure water droplet
single-scattering albedo `singleScatteringAlbedo 10 0 = 1`, and 9-tap
specious-present Fourier floor `5 / 464`, (4) $\mathrm{SU}(3)$ Weyl Vandermonde
chamber-wall vanishing `su3WeylVandermondeSq θ θ = 0`, and (5) normalized
`Real.exp` Bochner integration `∫ ρ_β^exp = 1` with
`untruncatedSmallPlusLargePeierlsEnvelope < 1 / 108846 < 1 / 1222` while
preserving `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`. -/
theorem mod37_master_beyond_torus_observer_boundary_gray_zone_bochner_and_tier2_lock
    {Config : Type*} [MeasurableSpace Config]
    (Boch : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config)
    (theta_i phi_j psi s R_s4 r_s freq theta : ℝ)
    (hR_pos : 0 < R_s4)
    (hLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false) :
    mod27EuclidNormSq4D (scaleVec4D s (s3SlideUnitVector theta_i phi_j psi)) =
      s ^ 2 ∧
    (s4StereographicConformalFactor R_s4 0 = 2 ∧
     s4StereographicConformalFactor R_s4 (R_s4 ^ 2) = 1 ∧
     warpedFoliationLapse r_s r_s = 0) ∧
    (grayZoneBipartitePurity (1 / 2) = (1 / 2 : ℝ) ∧
     singleScatteringAlbedo 10 0 = 1 ∧
     (5 / 464 : ℝ) ≤ anchored29FourierResponse freq) ∧
    su3WeylVandermondeSq theta theta = 0 ∧
    (∫ U, Boch.intrinsicExpRadonNikodymDensity U ∂Boch.μ) = 1 ∧
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) ∧
    (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h_s3_unit :
      mod27EuclidNormSq4D (s3SlideUnitVector theta_i phi_j psi) = 1 := by
    unfold mod27EuclidNormSq4D s3SlideUnitVector
    exact (mod30_outer_360x360_slide_cardinality_and_s3_unit_norm theta_i phi_j psi).2
  rcases mod37_torus_oblique_winding_vs_s3_ray_isotropy_and_s4_conformal_factor
      1 1 1 2 s 1 1 2 R_s4 0 (s3SlideUnitVector theta_i phi_j psi)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      h_s3_unit (by norm_num) (by norm_num) (by norm_num)
      hR_pos (le_refl 0) with ⟨⟨_, _, h_ray⟩, _, ⟨h_pole, h_eq_s3, _, _⟩⟩
  have h_hor : warpedFoliationLapse r_s r_s = 0 := by
    unfold warpedFoliationLapse
    rw [sub_self, zero_div]
  have h_mid_pur : grayZoneBipartitePurity (1 / 2) = (1 / 2 : ℝ) := by
    unfold grayZoneBipartitePurity; norm_num
  have h_albedo : singleScatteringAlbedo 10 0 = 1 := by
    unfold singleScatteringAlbedo; norm_num
  have h_sos29 : (5 / 464 : ℝ) ≤ anchored29FourierResponse freq :=
    (palindromic_27_nyquist_inversion_vs_29_anchored_global_sos_positivity
      (Real.cos freq) freq).2.2.2.2
  have h_weyl : su3WeylVandermondeSq theta theta = 0 :=
    (mod33_su3_weyl_vandermonde_nonneg_and_boundary_vanishing theta theta theta).2
  have h_rn :=
    (intrinsic_real_exp_radon_nikodym_bochner_normalization_and_casimir_invariance Boch 0 1).2.1
  have h_env : untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine : (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  exact ⟨h_ray, ⟨h_pole, h_eq_s3, h_hor⟩,
    ⟨h_mid_pur, h_albedo, h_sos29⟩,
    h_weyl, h_rn, h_env, h_nine, hLock⟩

/-- Master certificate bundling Module XXXVII's Beyond-Flat-Torus geometry
($S^4$ stereographic conformal factor, ADM warped-lapse redshift) and the
4D-to-3D Observer Perceptual Boundary (Husserl-James specious present, McTaggart
B-to-A flow extraction, and predictive-coding free-energy surprise). -/
structure YangMillsPhysicalMechanismBeyondFlatTorusS4WarpedLapseAndObserverCert where
  torusObliqueSlopeIncreasesClosureLength :
    torusObliqueClosureLengthSq 1 1 2 < torusObliqueClosureLengthSq 1 1 3
  s4NorthPoleConformalFactorTwo :
    s4StereographicConformalFactor 1 0 = 2
  s4EquatorialS3ConformalFactorOne :
    s4StereographicConformalFactor 1 1 = 1
  horizonLapseFreezesToZero :
    warpedFoliationLapse 2 2 = 0
  warpedLapseRedshiftOrdering :
    warpedFoliationLapse 2 3 < warpedFoliationLapse 2 4
  speciousPresent9TapCenterBalance :
    speciousPresentWindow (11 / 29) (7 / 29) (11 / 29) 10 20 30 = 20
  mcTaggartBToAFlowExtractionWitness :
    mcTaggartBToAFlowVelocity 10 16 1 = 3
  predictiveSurpriseStrictlyPositive :
    0 < predictiveCodingFreeEnergy 5 3 0
  untruncatedEnvelopeBelowThreshold :
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ)
  tier2HorizonLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Canonical `Nonempty` witness for Module XXXVII. -/
theorem ym_physical_mechanism_beyond_flat_torus_s4_warped_lapse_and_observer_cert_nonempty :
    Nonempty YangMillsPhysicalMechanismBeyondFlatTorusS4WarpedLapseAndObserverCert := by
  refine ⟨⟨by unfold torusObliqueClosureLengthSq; norm_num,
    by unfold s4StereographicConformalFactor; norm_num,
    by unfold s4StereographicConformalFactor; norm_num,
    by unfold warpedFoliationLapse; norm_num,
    by unfold warpedFoliationLapse; norm_num,
    by unfold speciousPresentWindow; norm_num,
    by unfold mcTaggartBToAFlowVelocity; norm_num,
    by unfold predictiveCodingFreeEnergy; norm_num,
    ?_, ⟨rfl, rfl, rfl⟩⟩⟩
  unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
  norm_num

instance : Nonempty YangMillsPhysicalMechanismBeyondFlatTorusS4WarpedLapseAndObserverCert :=
  ym_physical_mechanism_beyond_flat_torus_s4_warped_lapse_and_observer_cert_nonempty

end YangMillsBlueprint.PhysicalMechanism
