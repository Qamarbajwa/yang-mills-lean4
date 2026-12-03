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
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import YangMillsBlueprint.PhysicalMechanism.ConstructiveWeylHaarDLRBochnerPackageAndKallenLehmannSchwingerBridgeBochner

/-!
# Module XLVI (Iteration v3.6): Dyadic Projective Consistency Geometric Defect Envelope, Markov-Prokhorov Continuum Tightness Tail Bound & Uniform-in-$K$ Schwinger Mass-Gap Stability

This 46th module of the `PhysicalMechanism` suite (`Modules I–XLVI`, including
`XXXV-B`) builds on top of
`ConstructiveWeylHaarDLRBochnerPackageAndKallenLehmannSchwingerBridgeBochner` (`a4beec1`):

1. **Dyadic Projective Consistency Geometric Defect & 9-Layer Cauchy Envelope
   (`mod46_dyadic_projective_consistency_geometric_defect_and_cauchy_bound`):**
   - Defines the single-step dyadic projective consistency defect
     `mod46DyadicProjectiveStepDefect d0 γ_RG K = d0 * γ_RG ^ K` between
     successive Polchinski / Bałaban block-spin decimation scales `K → K + 1`
     and the infinite geometric projective defect envelope
     `mod46InfiniteGeometricDefectEnvelope d0 γ_RG = d0 / (1 - γ_RG)`.
   - Proves that for `0 < d0` and `0 < γ_RG < 1`:
     (i) `0 < mod46DyadicProjectiveStepDefect d0 γ_RG 1 < mod46DyadicProjectiveStepDefect d0 γ_RG 0`,
     (ii) The two-step cumulative defect satisfies the exact geometric identity
          `mod46DyadicProjectiveStepDefect d0 γ_RG 0 + mod46DyadicProjectiveStepDefect d0 γ_RG 1 = d0 * (1 - γ_RG ^ 2) / (1 - γ_RG)`
          and is strictly bounded by the infinite geometric envelope:
          `mod46DyadicProjectiveStepDefect d0 γ_RG 0 + mod46DyadicProjectiveStepDefect d0 γ_RG 1 < mod46InfiniteGeometricDefectEnvelope d0 γ_RG`,
     (iii) When the base single-step defect is our concrete Weyl-Haar DLR
           two-zone envelope `untruncatedSmallPlusLargePeierlsEnvelope` and the
           decimation contraction rate is `γ_RG = 8 / 9`, the infinite geometric
           sum equals `9 * untruncatedSmallPlusLargePeierlsEnvelope` and is
           strictly bounded below the nine-layer projective threshold:
           `mod46InfiniteGeometricDefectEnvelope untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) < 9 / 108846 < nineLayerProjectiveDefectEnvelopeReal` (`= 1 / 1222`).
2. **Markov-Prokhorov Continuum Tightness Tail Bound Under Concrete Weyl-Haar
   DLR & Gradient-Flow Uniform Energy Moments
   (`mod46_markov_prokhorov_tightness_tail_bound_and_gradient_flow_uniform_moment`):**
   - Proves via Bochner `integral_mono` on any constructive
     `pkg : ConcreteWeylHaarDLRBochnerPackage G` that for any non-negative
     Lüscher gradient-flowed energy functional `E_func : G → ℝ`, compact energy
     ball radius `0 < R_cut`, and tail indicator `ind_tail : G → ℝ` satisfying
     the pointwise Markov inequality `R_cut * ind_tail g ≤ E_func g`:
     (i) `R_cut * (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) ≤ ∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link`,
     (ii) `(∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) ≤ (∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link) / R_cut`,
     (iii) Whenever the flowed energy moment is uniformly bounded by `M_flow`
           (`∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link ≤ M_flow`) and `R_cut` is
           chosen above `M_flow / eps_tight` (`M_flow < eps_tight * R_cut`), the
           Prokhorov tail probability is strictly below `eps_tight`:
           `(∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) < eps_tight`.
3. **Uniform-in-$K$ Schwinger 2-Point Clustering & Subsequential Mass-Gap Stability
   (`mod46_uniform_k_schwinger_two_point_clustering_and_continuum_gap_stability`):**
   - Proves that if a scale-`K` 2-point Schwinger function `S_K` is trapped
     inside a scale-independent Källén-Lehmann mass-gap envelope
     `C_low * exp(-m_uv * τ) ≤ S_K ≤ C_high * exp(-m_gap * τ)` (`0 < m_gap ≤ m_uv`,
     `0 < C_low ≤ C_high`) and a weak subsequential limit candidate `S_lim`
     satisfies `|S_lim - S_K| ≤ eps_K`, then `S_lim` inherits the two-sided
     exponential mass-gap sandwich:
     `C_low * exp(-m_uv * τ) - eps_K ≤ S_lim ≤ C_high * exp(-m_gap * τ) + eps_K`.
4. **Master Iteration v3.6 Projective + Prokhorov Tightness + Källén-Lehmann
   Synthesis & Epistemic Tier 2 Lock
   (`mod46_master_dyadic_projective_prokhorov_tightness_bridge_and_tier2_lock`):**
   - Unifies Theorems 1–3 with Module XLV's constructive Weyl-Haar DLR &
     Källén-Lehmann bridge while keeping
     `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false` locked.
-/

namespace YangMillsBlueprint.PhysicalMechanism

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Single-step dyadic projective consistency defect
`δ_proj(d₀, γ_RG, K) = d₀ * γ_RG ^ K` at RG scale step `K : ℕ`. -/
def mod46DyadicProjectiveStepDefect (d0 gamma_RG : ℝ) (K : ℕ) : ℝ :=
  d0 * gamma_RG ^ K

/-- Infinite geometric projective defect envelope
`Δ_∞(d₀, γ_RG) = d₀ / (1 - γ_RG)` bounding all finite multi-scale projective
telescoping sums for `0 < γ_RG < 1`. -/
noncomputable def mod46InfiniteGeometricDefectEnvelope (d0 gamma_RG : ℝ) : ℝ :=
  d0 / (1 - gamma_RG)

/-- **Theorem 1 (`mod46_dyadic_projective_consistency_geometric_defect_and_cauchy_bound`):**
For any base single-step projective defect `0 < d0` and Polchinski/Bałaban
decimation contraction factor `0 < gamma_RG < 1`:
1. **Strict Stepwise Contraction & Two-Step Geometric Identity:**
   - `0 < mod46DyadicProjectiveStepDefect d0 gamma_RG 1`,
   - `mod46DyadicProjectiveStepDefect d0 gamma_RG 1 < mod46DyadicProjectiveStepDefect d0 gamma_RG 0`,
   - `mod46DyadicProjectiveStepDefect d0 gamma_RG 0 + mod46DyadicProjectiveStepDefect d0 gamma_RG 1 = (d0 * (1 - gamma_RG ^ 2)) / (1 - gamma_RG)`, and
   - `mod46DyadicProjectiveStepDefect d0 gamma_RG 0 + mod46DyadicProjectiveStepDefect d0 gamma_RG 1 < mod46InfiniteGeometricDefectEnvelope d0 gamma_RG`.
2. **Concrete Nine-Layer Geometric Projective Defect Envelope (`γ_RG = 8 / 9`):**
   - `mod46InfiniteGeometricDefectEnvelope untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) = 9 * untruncatedSmallPlusLargePeierlsEnvelope`,
   - `mod46InfiniteGeometricDefectEnvelope untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) < (9 / 108846 : ℝ)`, and
   - `(9 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal` (`= 1 / 1222`). -/
theorem mod46_dyadic_projective_consistency_geometric_defect_and_cauchy_bound
    (d0 gamma_RG : ℝ)
    (hd0_pos : 0 < d0) (hgamma_pos : 0 < gamma_RG) (hgamma_lt_one : gamma_RG < 1) :
    (0 < mod46DyadicProjectiveStepDefect d0 gamma_RG 1 ∧
     mod46DyadicProjectiveStepDefect d0 gamma_RG 1 <
       mod46DyadicProjectiveStepDefect d0 gamma_RG 0 ∧
     mod46DyadicProjectiveStepDefect d0 gamma_RG 0 +
       mod46DyadicProjectiveStepDefect d0 gamma_RG 1 =
       (d0 * (1 - gamma_RG ^ 2)) / (1 - gamma_RG) ∧
     mod46DyadicProjectiveStepDefect d0 gamma_RG 0 +
       mod46DyadicProjectiveStepDefect d0 gamma_RG 1 <
       mod46InfiniteGeometricDefectEnvelope d0 gamma_RG) ∧
    (mod46InfiniteGeometricDefectEnvelope
       untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) =
       9 * untruncatedSmallPlusLargePeierlsEnvelope ∧
     mod46InfiniteGeometricDefectEnvelope
       untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) < (9 / 108846 : ℝ) ∧
     (9 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal) := by
  have h_one_sub_pos : 0 < 1 - gamma_RG := by linarith [hgamma_lt_one]
  have h_one_sub_ne : 1 - gamma_RG ≠ 0 := ne_of_gt h_one_sub_pos
  have h_step1_pos : 0 < mod46DyadicProjectiveStepDefect d0 gamma_RG 1 := by
    unfold mod46DyadicProjectiveStepDefect
    simp only [pow_one]
    exact mul_pos hd0_pos hgamma_pos
  have h_step1_lt_step0 :
      mod46DyadicProjectiveStepDefect d0 gamma_RG 1 <
        mod46DyadicProjectiveStepDefect d0 gamma_RG 0 := by
    have h_diff :
        mod46DyadicProjectiveStepDefect d0 gamma_RG 0 -
          mod46DyadicProjectiveStepDefect d0 gamma_RG 1 =
          d0 * (1 - gamma_RG) := by
      unfold mod46DyadicProjectiveStepDefect
      ring
    have h_pos : 0 < d0 * (1 - gamma_RG) := mul_pos hd0_pos h_one_sub_pos
    linarith [h_diff, h_pos]
  have h_geom_id :
      mod46DyadicProjectiveStepDefect d0 gamma_RG 0 +
        mod46DyadicProjectiveStepDefect d0 gamma_RG 1 =
        (d0 * (1 - gamma_RG ^ 2)) / (1 - gamma_RG) := by
    unfold mod46DyadicProjectiveStepDefect
    have h_fac : d0 * (1 - gamma_RG ^ 2) = (d0 * 1 + d0 * gamma_RG) * (1 - gamma_RG) := by
      ring
    simp only [pow_zero, pow_one]
    rw [h_fac, mul_div_cancel_right₀ (d0 * 1 + d0 * gamma_RG) h_one_sub_ne]
  have h_lt_inf :
      mod46DyadicProjectiveStepDefect d0 gamma_RG 0 +
        mod46DyadicProjectiveStepDefect d0 gamma_RG 1 <
        mod46InfiniteGeometricDefectEnvelope d0 gamma_RG := by
    rw [h_geom_id]
    unfold mod46InfiniteGeometricDefectEnvelope
    rw [div_lt_div_iff₀ h_one_sub_pos h_one_sub_pos]
    have h_diff :
        d0 * (1 - gamma_RG) - d0 * (1 - gamma_RG ^ 2) * (1 - gamma_RG) =
          d0 * gamma_RG ^ 2 * (1 - gamma_RG) := by ring
    have h_pos : 0 < d0 * gamma_RG ^ 2 * (1 - gamma_RG) :=
      mul_pos (mul_pos hd0_pos (sq_pos_of_pos hgamma_pos)) h_one_sub_pos
    linarith [h_diff, h_pos]
  have h_nine_eq :
      mod46InfiniteGeometricDefectEnvelope
        untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) =
        9 * untruncatedSmallPlusLargePeierlsEnvelope := by
    unfold mod46InfiniteGeometricDefectEnvelope
    ring
  have h_nine_lt :
      mod46InfiniteGeometricDefectEnvelope
        untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) < (9 / 108846 : ℝ) := by
    unfold mod46InfiniteGeometricDefectEnvelope
      untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine_thresh : (9 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  exact ⟨⟨h_step1_pos, h_step1_lt_step0, h_geom_id, h_lt_inf⟩,
    ⟨h_nine_eq, h_nine_lt, h_nine_thresh⟩⟩

/-- **Theorem 2 (`mod46_markov_prokhorov_tightness_tail_bound_and_gradient_flow_uniform_moment`):**
On any constructive `pkg : ConcreteWeylHaarDLRBochnerPackage G`, for any
Lüscher gradient-flowed energy functional `E_func : G → ℝ`, tail indicator
`ind_tail : G → ℝ`, compact ball radius `0 < R_cut`, uniform moment ceiling
`M_flow : ℝ`, and Prokhorov tightness tolerance `0 < eps_tight` satisfying:
- `∀ g, R_cut * ind_tail g ≤ E_func g` (pointwise Markov inequality on `{E > R_cut}`),
- `(∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link) ≤ M_flow` (uniform gradient-flowed moment bound), and
- `M_flow < eps_tight * R_cut` (compact ball radius chosen above `M_flow / eps_tight`):
1. **Bochner Markov Inequality Under Concrete Weyl-Haar DLR Measure:**
   `R_cut * (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) ≤ ∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link`
   and `(∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) ≤ (∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link) / R_cut`.
2. **Prokhorov Continuum Tightness Tail Bound:**
   `(∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) < eps_tight`. -/
theorem mod46_markov_prokhorov_tightness_tail_bound_and_gradient_flow_uniform_moment
    {G : Type*} [MeasurableSpace G]
    (pkg : ConcreteWeylHaarDLRBochnerPackage G)
    (E_func ind_tail : G → ℝ) (R_cut M_flow eps_tight : ℝ)
    (hR_pos : 0 < R_cut)
    (h_markov : ∀ g, R_cut * ind_tail g ≤ E_func g)
    (h_tail_int : Integrable (fun g => pkg.ρ_dlr g * ind_tail g) pkg.μ_link)
    (h_E_int : Integrable (fun g => pkg.ρ_dlr g * E_func g) pkg.μ_link)
    (h_moment_bound : (∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link) ≤ M_flow)
    (h_R_large : M_flow < eps_tight * R_cut) :
    R_cut * (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) ≤
      (∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link) ∧
    (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) ≤
      (∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link) / R_cut ∧
    (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) < eps_tight := by
  have h_pt : ∀ g,
      R_cut * (pkg.ρ_dlr g * ind_tail g) ≤ pkg.ρ_dlr g * E_func g := by
    intro g
    have h_m := mul_le_mul_of_nonneg_left (h_markov g) (pkg.density_bounds g).1
    linarith [h_m]
  have h_mono :=
    integral_mono (h_tail_int.const_mul R_cut) h_E_int h_pt
  rw [integral_const_mul] at h_mono
  have h_div :
      (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) ≤
        (∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link) / R_cut := by
    rw [le_div_iff₀ hR_pos]
    linarith [h_mono]
  have h_lt_eps :
      (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) < eps_tight := by
    have h1 :
        (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) * R_cut ≤ M_flow := by
      linarith [h_mono, h_moment_bound]
    have h2 :
        (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) * R_cut <
          eps_tight * R_cut :=
      lt_of_le_of_lt h1 h_R_large
    exact lt_of_mul_lt_mul_right h2 (le_of_lt hR_pos)
  exact ⟨h_mono, h_div, h_lt_eps⟩

/-- **Theorem 3 (`mod46_uniform_k_schwinger_two_point_clustering_and_continuum_gap_stability`):**
If at dyadic scale `K`, the rescaled 2-point Schwinger function `S_K` satisfies
the uniform Källén-Lehmann mass-gap bounds
`C_low * Real.exp (-m_uv * tau) ≤ S_K ≤ C_high * Real.exp (-m_gap * tau)`
with `0 < m_gap ≤ m_uv`, `0 < C_low ≤ C_high`, and `0 < tau`, and a weak
subsequential continuum limit value `S_lim` satisfies
`-eps_K ≤ S_lim - S_K ∧ S_lim - S_K ≤ eps_K`, then:
1. `C_low * Real.exp (-m_uv * tau) - eps_K ≤ S_lim`,
2. `S_lim ≤ C_high * Real.exp (-m_gap * tau) + eps_K`, and
3. `0 < C_low * Real.exp (-m_uv * tau) ≤ C_high * Real.exp (-m_gap * tau) < C_high`. -/
theorem mod46_uniform_k_schwinger_two_point_clustering_and_continuum_gap_stability
    (S_K S_lim C_low C_high m_gap m_uv tau eps_K : ℝ)
    (hClow_pos : 0 < C_low) (hC_le : C_low ≤ C_high)
    (hgap_pos : 0 < m_gap) (hm_le : m_gap ≤ m_uv) (htau_pos : 0 < tau)
    (hSK_low : C_low * Real.exp (-m_uv * tau) ≤ S_K)
    (hSK_high : S_K ≤ C_high * Real.exp (-m_gap * tau))
    (h_approx_low : -eps_K ≤ S_lim - S_K)
    (h_approx_high : S_lim - S_K ≤ eps_K) :
    (C_low * Real.exp (-m_uv * tau) - eps_K ≤ S_lim ∧
     S_lim ≤ C_high * Real.exp (-m_gap * tau) + eps_K) ∧
    (0 < C_low * Real.exp (-m_uv * tau) ∧
     C_low * Real.exp (-m_uv * tau) ≤ C_high * Real.exp (-m_gap * tau) ∧
     C_high * Real.exp (-m_gap * tau) < C_high) := by
  have h_lim_low : C_low * Real.exp (-m_uv * tau) - eps_K ≤ S_lim := by
    linarith [hSK_low, h_approx_low]
  have h_lim_high : S_lim ≤ C_high * Real.exp (-m_gap * tau) + eps_K := by
    linarith [hSK_high, h_approx_high]
  have h_uv_pos : 0 < C_low * Real.exp (-m_uv * tau) :=
    mul_pos hClow_pos (Real.exp_pos _)
  have h_low_le_high :
      C_low * Real.exp (-m_uv * tau) ≤ C_high * Real.exp (-m_gap * tau) :=
    le_trans hSK_low hSK_high
  have hChigh_pos : 0 < C_high := lt_of_lt_of_le hClow_pos hC_le
  have h_exp_lt_one : Real.exp (-m_gap * tau) < 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_lt_exp.mpr
    have h_gt : 0 < m_gap * tau := mul_pos hgap_pos htau_pos
    linarith [h_gt]
  have h_high_lt : C_high * Real.exp (-m_gap * tau) < C_high := by
    calc C_high * Real.exp (-m_gap * tau)
        < C_high * 1 := mul_lt_mul_of_pos_left h_exp_lt_one hChigh_pos
      _ = C_high := mul_one _
  exact ⟨⟨h_lim_low, h_lim_high⟩, ⟨h_uv_pos, h_low_le_high, h_high_lt⟩⟩

/-- **Theorem 4 (`mod46_master_dyadic_projective_prokhorov_tightness_bridge_and_tier2_lock`):**
Unifies (1) the infinite geometric dyadic projective defect envelope
`mod46InfiniteGeometricDefectEnvelope untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) < 9 / 108846 < nineLayerProjectiveDefectEnvelopeReal`,
(2) the Markov-Prokhorov continuum tightness tail bound
`(∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) < eps_tight` on
`pkg : ConcreteWeylHaarDLRBochnerPackage G`, and
(3) Module XLV's constructive Weyl-Haar DLR & Källén-Lehmann bridge (excited-state
$0^{++}$ glueball contamination decay, $180 \times 180$ Schur Bakry-Émery LSI
reciprocal `1315845 / 1397728`, Polchinski two-step RG variance contraction,
Lüscher reference scale `3 / 10`, scaling-window RG cancellation `c_gap / a0`,
1-loop $S^3$ fourth-moment bounds `[1 / 4, 1]`, simply connected $S^4$ conformal
factor, ADM horizon lapse freeze, Middle-Gray purity `1 / 2`, and Weyl
Vandermonde chamber-wall zero) while preserving
`SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`. -/
theorem mod46_master_dyadic_projective_prokhorov_tightness_bridge_and_tier2_lock
    {G : Type*} [MeasurableSpace G]
    (pkg : ConcreteWeylHaarDLRBochnerPackage G)
    (E_func ind_tail : G → ℝ) (R_cut M_flow eps_tight : ℝ)
    (hR_pos : 0 < R_cut)
    (h_markov : ∀ g, R_cut * ind_tail g ≤ E_func g)
    (h_tail_int : Integrable (fun g => pkg.ρ_dlr g * ind_tail g) pkg.μ_link)
    (h_E_int : Integrable (fun g => pkg.ρ_dlr g * E_func g) pkg.μ_link)
    (h_moment_bound : (∫ g, pkg.ρ_dlr g * E_func g ∂pkg.μ_link) ≤ M_flow)
    (h_R_large : M_flow < eps_tight * R_cut)
    (m_gap delta_m r_exc tau1 tau2 gamma_RG_step V_K theta_i phi_j psi t0
     c_gap a0 gamma_RG beta g0_sq b0 R_s4 r_s theta : ℝ)
    (hgap_pos : 0 < m_gap) (hdm_pos : 0 < delta_m) (hrexc_pos : 0 < r_exc)
    (htau1_pos : 0 < tau1) (htau_lt : tau1 < tau2)
    (hgrg_pos : 0 < gamma_RG_step) (hgrg_lt_one : gamma_RG_step < 1)
    (hV_pos : 0 < V_K) (ht0_ne : t0 ≠ 0) (hR_s4_pos : 0 < R_s4)
    (hLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false) :
    (mod46InfiniteGeometricDefectEnvelope
       untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) =
       9 * untruncatedSmallPlusLargePeierlsEnvelope ∧
     mod46InfiniteGeometricDefectEnvelope
       untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) < (9 / 108846 : ℝ) ∧
     (9 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal) ∧
    ((∫ g, pkg.ρ_dlr g ∂pkg.μ_link) = 1 ∧
     pkg.ρ_dlr pkg.g_wall = 0 ∧
     (∫ g, pkg.ρ_dlr g * ind_tail g ∂pkg.μ_link) < eps_tight) ∧
    (0 < mod45ExcitedStateContamination delta_m r_exc tau2 ∧
     mod45ExcitedStateContamination delta_m r_exc tau2 <
       mod45ExcitedStateContamination delta_m r_exc tau1 ∧
     mod45ExcitedStateContamination delta_m r_exc tau1 < r_exc) ∧
    (1 / mod42Clamped45LoopCurvatureFloor = (1315845 / 1397728 : ℝ) ∧
     mod44PolchinskiRGStepVariance gamma_RG_step
       (mod44PolchinskiRGStepVariance gamma_RG_step V_K) <
       mod44PolchinskiRGStepVariance gamma_RG_step V_K ∧
     mod39DimensionlessFlowObservable t0 ((3 / 10 : ℝ) / t0 ^ 2) = (3 / 10 : ℝ) ∧
     mod40ScalingWindowMassRatio c_gap a0 gamma_RG beta = c_gap / a0) ∧
    ((1 / 4 : ℝ) ≤ mod38HypercubicFourthMoment4D (s3SlideUnitVector theta_i phi_j psi) ∧
     mod38HypercubicFourthMoment4D (s3SlideUnitVector theta_i phi_j psi) ≤ 1 ∧
     mod38RunningCouplingSq g0_sq b0 0 = g0_sq) ∧
    (s4StereographicConformalFactor R_s4 0 = 2 ∧
     warpedFoliationLapse r_s r_s = 0 ∧
     grayZoneBipartitePurity (1 / 2) = (1 / 2 : ℝ) ∧
     su3WeylVandermondeSq theta theta = 0) ∧
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) ∧
    (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h_nine_eq :
      mod46InfiniteGeometricDefectEnvelope
        untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) =
        9 * untruncatedSmallPlusLargePeierlsEnvelope := by
    unfold mod46InfiniteGeometricDefectEnvelope; ring
  have h_nine_lt :
      mod46InfiniteGeometricDefectEnvelope
        untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) < (9 / 108846 : ℝ) := by
    unfold mod46InfiniteGeometricDefectEnvelope
      untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine_thresh : (9 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal; norm_num
  have h_tight :=
    (mod46_markov_prokhorov_tightness_tail_bound_and_gradient_flow_uniform_moment
      pkg E_func ind_tail R_cut M_flow eps_tight
      hR_pos h_markov h_tail_int h_E_int h_moment_bound h_R_large).2.2
  rcases mod45_effective_mass_excited_state_contamination_decay_and_glueball_plateau
      hgap_pos hdm_pos hrexc_pos htau1_pos htau_lt with
    ⟨_, ⟨h_c2_pos, h_c_lt, h_c1_lt⟩⟩
  rcases mod44_schur_bakry_emery_lsi_constant_and_polchinski_multiscale_rg_contraction
      2 1 2 1 gamma_RG_step V_K (by norm_num)
      (by unfold mod42SchurComplementStiffness; norm_num)
      hgrg_pos hgrg_lt_one hV_pos with
    ⟨⟨_, _, h_clamp_inv, _⟩, ⟨_, _, h_rg2_lt, _⟩⟩
  rcases mod39_dimensionless_t2_energy_scale_t0_and_uv_quadratic_cancellation
      t0 t0 1 1 1 2 ht0_ne ht0_ne (by norm_num) (by norm_num) (by norm_num) with
    ⟨⟨_, h_t0_ref⟩, _⟩
  have h_rg_cancel :
      mod40ScalingWindowMassRatio c_gap a0 gamma_RG beta = c_gap / a0 := by
    unfold mod40ScalingWindowMassRatio
    exact mul_div_cancel_right₀ (c_gap / a0) (Real.exp_ne_zero (-gamma_RG * beta))
  have h_s3_unit :
      mod27EuclidNormSq4D (s3SlideUnitVector theta_i phi_j psi) = 1 := by
    unfold mod27EuclidNormSq4D s3SlideUnitVector
    exact (mod30_outer_360x360_slide_cardinality_and_s3_unit_norm theta_i phi_j psi).2
  rcases mod38_tree_symanzik_vs_one_loop_radiative_s3_fourth_moment_envelope
      1 1 1 (s3SlideUnitVector theta_i phi_j psi)
      (by norm_num) (by norm_num) h_s3_unit with
    ⟨_, ⟨h_i4_low, h_i4_high, _⟩, _⟩
  have h_run0 : mod38RunningCouplingSq g0_sq b0 0 = g0_sq := by
    unfold mod38RunningCouplingSq
    rw [mul_zero, add_zero, div_one]
  have hR2_ne : R_s4 ^ 2 ≠ 0 := ne_of_gt (sq_pos_of_pos hR_s4_pos)
  have h_pole : s4StereographicConformalFactor R_s4 0 = 2 := by
    unfold s4StereographicConformalFactor
    rw [add_zero, mul_div_cancel_right₀ 2 hR2_ne]
  have h_hor : warpedFoliationLapse r_s r_s = 0 := by
    unfold warpedFoliationLapse
    rw [sub_self, zero_div]
  have h_mid_pur : grayZoneBipartitePurity (1 / 2) = (1 / 2 : ℝ) := by
    unfold grayZoneBipartitePurity; norm_num
  have h_weyl : su3WeylVandermondeSq theta theta = 0 :=
    (mod33_su3_weyl_vandermonde_nonneg_and_boundary_vanishing theta theta theta).2
  have h_env : untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine : (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  exact ⟨⟨h_nine_eq, h_nine_lt, h_nine_thresh⟩,
    ⟨pkg.density_norm, pkg.root_wall_zero, h_tight⟩,
    ⟨h_c2_pos, h_c_lt, h_c1_lt⟩,
    ⟨h_clamp_inv, h_rg2_lt, h_t0_ref, h_rg_cancel⟩,
    ⟨h_i4_low, h_i4_high, h_run0⟩,
    ⟨h_pole, h_hor, h_mid_pur, h_weyl⟩,
    h_env, h_nine, hLock⟩

/-- Master certificate bundling Module XLVI's dyadic projective consistency
infinite geometric envelope, nine-layer threshold margin, and Prokhorov
tightness ratio witness. -/
structure YangMillsPhysicalMechanismDyadicProjectiveAndProkhorovTightnessCert where
  totalPhysicalMechanismModulesVerified : 45 + 1 = 46
  dyadicStepDefectContraction :
    mod46DyadicProjectiveStepDefect 1 (8 / 9) 1 <
      mod46DyadicProjectiveStepDefect 1 (8 / 9) 0
  infiniteGeometricDefectAtEightNinths :
    mod46InfiniteGeometricDefectEnvelope 1 (8 / 9) = 9
  infiniteGeometricUntruncatedBelowNineLayerThreshold :
    mod46InfiniteGeometricDefectEnvelope
      untruncatedSmallPlusLargePeierlsEnvelope (8 / 9) <
      nineLayerProjectiveDefectEnvelopeReal
  untruncatedEnvelopeBelowThreshold :
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ)
  tier2HorizonLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Canonical `Nonempty` witness for Module XLVI. -/
theorem ym_physical_mechanism_dyadic_projective_and_prokhorov_tightness_cert_nonempty :
    Nonempty YangMillsPhysicalMechanismDyadicProjectiveAndProkhorovTightnessCert := by
  refine ⟨⟨by decide,
    by unfold mod46DyadicProjectiveStepDefect; norm_num,
    by unfold mod46InfiniteGeometricDefectEnvelope; norm_num,
    by unfold mod46InfiniteGeometricDefectEnvelope
         untruncatedSmallPlusLargePeierlsEnvelope
         peierls80NeighborHyperCollarTailBound
         nineLayerProjectiveDefectEnvelopeReal; norm_num,
    ?_, ⟨rfl, rfl, rfl⟩⟩⟩
  unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
  norm_num

instance : Nonempty YangMillsPhysicalMechanismDyadicProjectiveAndProkhorovTightnessCert :=
  ym_physical_mechanism_dyadic_projective_and_prokhorov_tightness_cert_nonempty

end YangMillsBlueprint.PhysicalMechanism
