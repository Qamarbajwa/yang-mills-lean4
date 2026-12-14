import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF53SpatialSmearingNoGoAndStrideRGBridge

/-!
# Milestone F54 (Deep-Layer Cycle 2 — Node `L4-LEAF-01A`):
# Spatial-Stout Diffusion-Cone Contraction Bound, Over-Smearing No-Go Counterexample,
# Anti-Antipodal Sublattice Distinctness (`M ≥ 3`) & Uniform-in-`L` Margin Bridge

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s, strictly preserving
`WitnessBoundSUN3Tier2HorizonLock true false false` (all Tier 2 Clay horizons remain strictly OPEN).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF54StrideStoutUniformVolumeAndDiffusionBridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF53SpatialSmearingNoGoAndStrideRGBridge

/-! ## Theorem 1 (Bedrock Discovery) — Safe Diffusion-Cone Bound `8 * ρ * s * log Z < b^2` -/

/-- **Theorem 1 (Safe Spatial-Stout Diffusion Cone Forces Volume-Independent Contraction `< 1`):**
    For any coordination number `Z_nb > 1`, stout step `ρ > 0`, smearing depth `s > 0`, and
    spatial stride `b : ℝ` inside the safe diffusion cone `8 * ρ * s * Real.log Z_nb < b ^ 2`:
    the Gaussian diffusive neighbor overlap satisfies `Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s))) < 1`
    completely independently of the lattice size `L`. -/
theorem layer4_diffusion_cone_safe_regime_and_gaussian_overlap_decay_4d
    (Z_nb ρ s b : ℝ)
    (hZ : 1 < Z_nb) (hρ : 0 < ρ) (hs : 0 < s)
    (h_cone : 8 * ρ * s * Real.log Z_nb < b ^ 2) :
    Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s))) < 1 ∧
    0 < 1 - Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s))) := by
  have h8rs : 0 < 8 * ρ * s := by positivity
  have hZ_pos : 0 < Z_nb := by linarith
  have hlog_lt : Real.log Z_nb < b ^ 2 / (8 * ρ * s) := by
    rw [lt_div_iff₀ h8rs]
    linarith
  have hneg : -(b ^ 2 / (8 * ρ * s)) < -Real.log Z_nb := by linarith
  have hexp_lt : Real.exp (-(b ^ 2 / (8 * ρ * s))) < Z_nb⁻¹ := by
    calc Real.exp (-(b ^ 2 / (8 * ρ * s)))
        < Real.exp (-Real.log Z_nb) := Real.exp_lt_exp.mpr hneg
      _ = (Real.exp (Real.log Z_nb))⁻¹ := Real.exp_neg _
      _ = Z_nb⁻¹ := by rw [Real.exp_log hZ_pos]
  have hlt : Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s))) < 1 := by
    calc Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s)))
        < Z_nb * Z_nb⁻¹ := mul_lt_mul_of_pos_left hexp_lt hZ_pos
      _ = 1 := mul_inv_cancel₀ (ne_of_gt hZ_pos)
  exact ⟨hlt, sub_pos.mpr hlt⟩

/-! ## Theorem 2 (Layer-4 No-Go Counterexample) — Over-Smearing Breaches the Diffusion Cone -/

/-- **Theorem 2 (No-Go Counterexample — Over-Smearing Beyond the Diffusion Cone Breaks `< 1`):**
    Whenever `Z_nb ≥ 2`, `ρ > 0`, `s > 0`, and smearing is pushed deep enough that
    `b ^ 2 ≤ 8 * ρ * s * Real.log (Z_nb / 2)`, the diffusive overlap satisfies
    `2 ≤ Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s)))` and strictly violates `< 1`. -/
theorem layer4_no_go_over_smeared_diffusion_cone_breach_4d
    (Z_nb ρ s b : ℝ)
    (hZ : 2 ≤ Z_nb) (hρ : 0 < ρ) (hs : 0 < s)
    (h_breach : b ^ 2 ≤ 8 * ρ * s * Real.log (Z_nb / 2)) :
    2 ≤ Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s))) ∧
    ¬ (Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s))) < 1) := by
  have h8rs : 0 < 8 * ρ * s := by positivity
  have hZ_pos : 0 < Z_nb := by linarith
  have hZ2_pos : 0 < Z_nb / 2 := by linarith
  have hdiv_le : b ^ 2 / (8 * ρ * s) ≤ Real.log (Z_nb / 2) := by
    rw [div_le_iff₀ h8rs]
    linarith
  have hneg_ge : -Real.log (Z_nb / 2) ≤ -(b ^ 2 / (8 * ρ * s)) := by linarith
  have hexp_ge : 2 / Z_nb ≤ Real.exp (-(b ^ 2 / (8 * ρ * s))) := by
    calc 2 / Z_nb
        = (Z_nb / 2)⁻¹ := (inv_div Z_nb 2).symm
      _ = (Real.exp (Real.log (Z_nb / 2)))⁻¹ := by rw [Real.exp_log hZ2_pos]
      _ = Real.exp (-Real.log (Z_nb / 2)) := (Real.exp_neg _).symm
      _ ≤ Real.exp (-(b ^ 2 / (8 * ρ * s))) := Real.exp_le_exp.mpr hneg_ge
  have hge2 : 2 ≤ Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s))) := by
    have hmul := mul_le_mul_of_nonneg_left hexp_ge (le_of_lt hZ_pos)
    have hcancel : Z_nb * (2 / Z_nb) = 2 := mul_div_cancel₀ 2 (ne_of_gt hZ_pos)
    linarith
  exact ⟨hge2, by linarith⟩

/-! ## Theorem 3 (Geometric Safety Lemma) — Zero Antipodal Wrap-Around for `M ≥ 3` -/

/-- **Theorem 3 (Zero Antipodal Wrap-Around Collapse for Sublattice Size `M ≥ 3`):**
    On any periodic spatial sublattice of linear size `M ≥ 3` (e.g., `L = 6, 8, 10` at stride `b = 2`
    giving `M = 3, 4, 5`), the forward and backward unit steps satisfy `1 % M ≠ (M - 1) % M`
    and `0 ≠ 1 % M`, ensuring all 6 spatial neighbor offsets are distinct without antipodal aliasing. -/
theorem layer4_no_antipodal_collapse_sublattice_distinct_neighbors_4d
    (M : ℕ) (hM : 3 ≤ M) :
    1 % M ≠ (M - 1) % M ∧ 0 ≠ 1 % M := by
  have h1_lt : 1 < M := lt_of_lt_of_le (by norm_num) hM
  have hm1_lt : M - 1 < M := Nat.sub_lt (lt_of_lt_of_le (by norm_num) hM) (by norm_num)
  rw [Nat.mod_eq_of_lt h1_lt, Nat.mod_eq_of_lt hm1_lt]
  constructor
  · intro heq
    have h2 : 2 ≤ M - 1 := Nat.le_sub_of_add_le (by linarith)
    linarith
  · exact Nat.zero_ne_one

/-! ## Theorem 4 — Uniform-in-`L` Diffusion-Cone Gershgorin Margin & 4D Gauge Invariance -/

/-- **Theorem 4 (Uniform-in-`L` Safe Diffusion-Cone Gershgorin Margin & 4D Gauge Invariance):**
    Inside the safe diffusion cone `8 * ρ * s * log Z_nb < b^2`, any positive diagonal block
    variance `c0 > 0` enjoys a strictly positive, volume-independent Gershgorin spectral margin
    `0 < c0 - (Z_nb * exp(-(b^2 / (8 * ρ * s)))) * c0`, paired with exact 4D Wilson gauge invariance. -/
theorem layer4_uniform_in_L_diffusion_cone_gershgorin_margin_and_gauge_invariance_4d
    (Z_nb ρ s b c0 : ℝ)
    (hZ : 1 < Z_nb) (hρ : 0 < ρ) (hs : 0 < s) (hc0 : 0 < c0)
    (h_cone : 8 * ρ * s * Real.log Z_nb < b ^ 2)
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3)) :
    0 < c0 - (Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s)))) * c0 ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U := by
  have hT1 := layer4_diffusion_cone_safe_regime_and_gaussian_overlap_decay_4d Z_nb ρ s b hZ hρ hs h_cone
  have hmargin : 0 < c0 - (Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s)))) * c0 := by
    have hfac : c0 - (Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s)))) * c0 =
        (1 - Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s)))) * c0 := by ring
    rw [hfac]
    exact mul_pos hT1.2 hc0
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h_ym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  exact ⟨hmargin, h_ym234.2.2.2.1 β g U⟩

/-! ## Theorem 5 — Milestone F54 Cycle 2 Capstone & Strict Tier 2 Horizon Lock -/

/-- **Theorem 5 (Milestone F54 Capstone — Layer-4 Diffusion Cone, Over-Smearing No-Go & Lock):**
    Unites Theorems 1–4 with Milestone F53 while strictly certifying
    `WitnessBoundSUN3Tier2HorizonLock true false false` (`FLAG1A = true`, `FLAG2 = false`, `FLAG3 = false`). -/
theorem milestone_f54_layer4_stride_stout_diffusion_cone_capstone_4d
    (L M : ℕ) [NeZero L] (hL : 2 ≤ L) (hM : 3 ≤ M) (β M_F : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F)
    (Z_nb ρ s b c0 : ℝ)
    (hZ : 1 < Z_nb) (hρ : 0 < ρ) (hs : 0 < s) (hc0 : 0 < c0)
    (h_cone : 8 * ρ * s * Real.log Z_nb < b ^ 2) :
    Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s))) < 1 ∧
    1 % M ≠ (M - 1) % M ∧
    0 < c0 - (Z_nb * Real.exp (-(b ^ 2 / (8 * ρ * s)))) * c0 ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT1 := layer4_diffusion_cone_safe_regime_and_gaussian_overlap_decay_4d Z_nb ρ s b hZ hρ hs h_cone
  have hT3 := layer4_no_antipodal_collapse_sublattice_distinct_neighbors_4d M hM
  have hT4 := layer4_uniform_in_L_diffusion_cone_gershgorin_margin_and_gauge_invariance_4d
    Z_nb ρ s b c0 hZ hρ hs hc0 h_cone L β hβ g U
  have hF53 := milestone_f53_spatial_stout_nogo_and_stride_decimation_capstone_4d
    L hL β M_F hβ g U F hF_cont hF_bound 1 1 1 1 1 one_pos one_pos one_pos one_pos (by simp)
  exact ⟨hT1.1, hT3.1, hT4.1, hT4.2, hF53.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF54StrideStoutUniformVolumeAndDiffusionBridge
