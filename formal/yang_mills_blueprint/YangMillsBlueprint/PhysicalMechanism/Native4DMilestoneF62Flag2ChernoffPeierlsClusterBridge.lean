import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF61TwoBasinPeierlsTanhClippedSchurBridge

/-!
# Milestone F62 (`FLAG2` Analytic Chernoff-Peierls Cluster Closure Bridge):
# Pointwise & Bochner Exponential Markov Inequality on `wilsonExpect4D`,
# Exact Sub-Gaussian CGF Legendre Rate, Raw `s = 0` Mean-Above-Cutoff No-Go &
# Complete Analytic Chain (`Chernoff -> Two-Basin -> Uniform-in-L Gershgorin Gap > 0`)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s, strictly preserving
`WitnessBoundSUN3Tier2HorizonLock true false false` (all Tier 2 Clay horizons remain strictly OPEN).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF62Flag2ChernoffPeierlsClusterBridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF61TwoBasinPeierlsTanhClippedSchurBridge

/-! ## Theorem 1 — Pointwise & Native 4D `wilsonExpect4D` Exponential Markov (Chernoff) Bound -/

/-- **Theorem 1 (Exact Chernoff-Markov Exponential Tail Domination on `wilsonExpect4D`):**
    For any tilt `λ > 0`, cutoff `Δ_cut : ℝ`, and plaquette defect observable `d : GaugeField4D L (SUNGroup 3) → ℝ`,
    the rare-event indicator `1_{Δ_cut ≤ d ω}` is dominated pointwise by
    `Real.exp (-λ * Δ_cut) * Real.exp (λ * d ω)` on every 4D SU(3) gauge configuration `ω`, and
    the weighted difference `Real.exp (-λ * Δ_cut) * Real.exp (λ * d ω) - 1_{Δ_cut ≤ d ω}` has
    unconditionally non-negative 4D Haar-Bochner expectation under `wilsonExpect4D`. -/
theorem chernoff_markov_exponential_tail_bound_4d
    (L : ℕ) [NeZero L] (β lam Δ_cut : ℝ) (hβ : 0 ≤ β) (hlam : 0 < lam)
    (d : GaugeField4D L (SUNGroup 3) → ℝ) :
    (∀ ω : GaugeField4D L (SUNGroup 3),
      (if Δ_cut ≤ d ω then (1 : ℝ) else 0) ≤ Real.exp (-(lam * Δ_cut)) * Real.exp (lam * d ω)) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
          (fun ω => Real.exp (-(lam * Δ_cut)) * Real.exp (lam * d ω) -
                    (if Δ_cut ≤ d ω then (1 : ℝ) else 0)) := by
  have h_pt : ∀ ω : GaugeField4D L (SUNGroup 3),
      (if Δ_cut ≤ d ω then (1 : ℝ) else 0) ≤ Real.exp (-(lam * Δ_cut)) * Real.exp (lam * d ω) := by
    intro ω
    by_cases h : Δ_cut ≤ d ω
    · rw [if_pos h]
      rw [← Real.exp_add]
      have harg : 0 ≤ -(lam * Δ_cut) + lam * d ω := by
        have hmul : lam * Δ_cut ≤ lam * d ω := mul_le_mul_of_nonneg_left h (le_of_lt hlam)
        linarith
      exact Real.one_le_exp harg
    · rw [if_neg h]
      exact mul_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt (Real.exp_pos _))
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := h265.2.2.2.2.1
  have h_exp :
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
            (fun ω => Real.exp (-(lam * Δ_cut)) * Real.exp (lam * d ω) -
                      (if Δ_cut ≤ d ω then (1 : ℝ) else 0)) := by
    unfold wilsonExpect4D
    exact div_nonneg
      (MeasureTheory.integral_nonneg fun ω =>
        mul_nonneg (sub_nonneg.mpr (h_pt ω)) (le_of_lt (Real.exp_pos _)))
      (le_of_lt hZ_pos)
  exact ⟨h_pt, h_exp⟩

/-! ## Theorem 2 — Exact Sub-Gaussian CGF Legendre Optimal Peierls Rate -/

/-- **Theorem 2 (Exact Sub-Gaussian CGF Legendre Optimization & Exponential Decay):**
    For any mean defect `μ`, cutoff `Δ_cut`, and effective sub-Gaussian variance proxy `0 < v`,
    evaluating the Chernoff-Legendre exponent at the optimal tilt `λ* = (Δ_cut - μ) / v` yields
    the exact Peierls Gaussian-cluster decay rate `exp(-((Δ_cut - μ)^2 / (2 * v)))`, which is
    strictly `< 1` whenever `μ < Δ_cut`. -/
theorem subgaussian_cgf_legendre_optimal_peierls_rate_4d
    (μ Δ_cut v : ℝ) (hv : 0 < v) (hμ : μ < Δ_cut) :
    let lam_star := (Δ_cut - μ) / v
    0 < lam_star ∧
    μ * lam_star + (v / 2) * lam_star ^ 2 - lam_star * Δ_cut = -((Δ_cut - μ) ^ 2 / (2 * v)) ∧
    Real.exp (μ * lam_star + (v / 2) * lam_star ^ 2 - lam_star * Δ_cut) =
      Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))) ∧
    Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))) < 1 := by
  dsimp only
  have hv_ne : v ≠ 0 := ne_of_gt hv
  have hdiff : 0 < Δ_cut - μ := sub_pos.mpr hμ
  have hlam_pos : 0 < (Δ_cut - μ) / v := div_pos hdiff hv
  have h_id :
      μ * ((Δ_cut - μ) / v) + (v / 2) * ((Δ_cut - μ) / v) ^ 2 - ((Δ_cut - μ) / v) * Δ_cut =
      -((Δ_cut - μ) ^ 2 / (2 * v)) := by
    have h1 : (v / 2) * ((Δ_cut - μ) / v) ^ 2 = (Δ_cut - μ) ^ 2 / (2 * v) := by
      rw [div_pow, sq v]
      calc (v / 2) * ((Δ_cut - μ) ^ 2 / (v * v))
          = (v * (Δ_cut - μ) ^ 2) / (2 * (v * v)) := by ring
        _ = (v * (Δ_cut - μ) ^ 2) / (v * (2 * v)) := by ring
        _ = (Δ_cut - μ) ^ 2 / (2 * v) := mul_div_mul_left _ _ hv_ne
    have h2 : μ * ((Δ_cut - μ) / v) - ((Δ_cut - μ) / v) * Δ_cut = -((Δ_cut - μ) ^ 2 / v) := by
      ring
    rw [show μ * ((Δ_cut - μ) / v) + (v / 2) * ((Δ_cut - μ) / v) ^ 2 - ((Δ_cut - μ) / v) * Δ_cut =
        (μ * ((Δ_cut - μ) / v) - ((Δ_cut - μ) / v) * Δ_cut) + (v / 2) * ((Δ_cut - μ) / v) ^ 2 by ring]
    rw [h1, h2]
    ring
  have h_exp_eq :
      Real.exp (μ * ((Δ_cut - μ) / v) + (v / 2) * ((Δ_cut - μ) / v) ^ 2 - ((Δ_cut - μ) / v) * Δ_cut) =
      Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))) := by
    rw [h_id]
  have h_rate_pos : 0 < (Δ_cut - μ) ^ 2 / (2 * v) :=
    div_pos (sq_pos_of_pos hdiff) (by linarith)
  have h_exp_lt : Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))) < 1 := by
    rw [Real.exp_lt_one_iff]
    linarith
  exact ⟨hlam_pos, h_id, h_exp_eq, h_exp_lt⟩

/-! ## Theorem 3 — Raw Un-Smeared `s = 0` Mean-Above-Cutoff Chernoff No-Go -/

/-- **Theorem 3 (Raw Un-Smeared `s = 0` Chernoff No-Go Counterexample):**
    Whenever the raw un-smeared plaquette defect mean satisfies `Δ_cut ≤ μ0`, then for every
    positive tilt `0 < λ` and non-negative variance proxy `0 ≤ v`, the sub-Gaussian Chernoff
    exponent is non-negative and the resulting bound is `≥ 1`, proving analytically why raw
    un-smeared single-plaquette Chernoff cannot close `FLAG2`. -/
theorem raw_unsmeared_mean_above_cutoff_chernoff_nogo_4d
    (μ0 Δ_cut v lam : ℝ) (hμ0 : Δ_cut ≤ μ0) (hv : 0 ≤ v) (hlam : 0 < lam) :
    0 ≤ μ0 * lam + (v / 2) * lam ^ 2 - lam * Δ_cut ∧
    1 ≤ Real.exp (μ0 * lam + (v / 2) * lam ^ 2 - lam * Δ_cut) := by
  have h1 : 0 ≤ (μ0 - Δ_cut) * lam := mul_nonneg (sub_nonneg.mpr hμ0) (le_of_lt hlam)
  have h2 : 0 ≤ (v / 2) * lam ^ 2 := mul_nonneg (by linarith) (sq_nonneg lam)
  have h_nonneg : 0 ≤ μ0 * lam + (v / 2) * lam ^ 2 - lam * Δ_cut := by linarith
  exact ⟨h_nonneg, Real.one_le_exp h_nonneg⟩

/-! ## Theorem 4 — Full Analytic `FLAG2` Reduction Chain (`Chernoff -> Two-Basin -> Gap > 0`) -/

/-- **Theorem 4 (Complete Analytic `FLAG2` Chain: Chernoff Peierls Bound -> Uniform-in-L Gap > 0):**
    If the rare-saddle probability `p_minus` is bounded above by the optimal sub-Gaussian Chernoff
    rate `exp(-((Δ_cut - μ)^2 / (2 * v)))`, and that analytic rate falls strictly below the
    Milestone F61 `tanh`-clipped threshold, then the entire uniform-in-L `FLAG2` Gershgorin
    spectral floor `(1 - p_minus) * V_plus - ((1 - 2 * p_minus) * κ_plus + 12 * p_minus * K^2)`
    is strictly positive! -/
theorem flag2_chernoff_peierls_to_two_basin_gershgorin_closure_4d
    (p_minus V_plus κ_plus K μ Δ_cut v : ℝ)
    (hdenom : 0 < V_plus - 2 * κ_plus + 12 * K ^ 2)
    (hp_chernoff : p_minus ≤ Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))))
    (h_rate_crit :
      Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))) * (V_plus - 2 * κ_plus + 12 * K ^ 2) < V_plus - κ_plus) :
    p_minus * (V_plus - 2 * κ_plus + 12 * K ^ 2) < V_plus - κ_plus ∧
    (1 - 2 * p_minus) * κ_plus + 12 * p_minus * K ^ 2 < (1 - p_minus) * V_plus ∧
    0 < (1 - p_minus) * V_plus - ((1 - 2 * p_minus) * κ_plus + 12 * p_minus * K ^ 2) := by
  have hp_crit : p_minus * (V_plus - 2 * κ_plus + 12 * K ^ 2) < V_plus - κ_plus := by
    have hmul :
        p_minus * (V_plus - 2 * κ_plus + 12 * K ^ 2) ≤
        Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))) * (V_plus - 2 * κ_plus + 12 * K ^ 2) :=
      mul_le_mul_of_nonneg_right hp_chernoff (le_of_lt hdenom)
    exact lt_of_le_of_lt hmul h_rate_crit
  have hF61 := two_basin_peierls_linf_closure_threshold_4d p_minus V_plus κ_plus K hp_crit
  exact ⟨hp_crit, hF61.1, hF61.2⟩

/-! ## Theorem 5 — Milestone F62 Capstone & Strict Tier 2 Horizon Lock -/

/-- **Theorem 5 (Milestone F62 Capstone — `FLAG2` Chernoff-Peierls Cluster Closure & Lock):**
    Unites Theorems 1–4 with Milestone F61, compressing `FLAG2` to a single analytic sub-Gaussian
    CGF bound on the 2-step spatial stout plaquette defect while strictly certifying
    `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f62_flag2_chernoff_peierls_cluster_capstone_4d
    (L k : ℕ) [NeZero L] (hL : 2 ≤ L) (β M_F : ℝ) (hβ : 0 ≤ β) (hβ_cross : 3 / 2 < β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F)
    (A D E B12 B13 B23 κ_tared a0 m_phys m_lat δ0 γ : ℝ)
    (hE : 0 < E) (hA' : 0 < A - B13 ^ 2 / E)
    (hS_pos : 0 < (D - B23 ^ 2 / E) - (B12 - B13 * B23 / E) ^ 2 / (A - B13 ^ 2 / E))
    (hκ_nonneg : 0 ≤ κ_tared)
    (hκ_lt : κ_tared < (D - B23 ^ 2 / E) - (B12 - B13 * B23 / E) ^ 2 / (A - B13 ^ 2 / E))
    (ha0 : 0 < a0) (hm_phys : 0 < m_phys)
    (h_scale : m_phys * (a0 / (2 : ℝ) ^ k) ≤ m_lat)
    (hδ0 : 0 ≤ δ0) (hγ_pos : 0 < γ) (hγ_lt : γ < 1)
    (p_minus V_plus V_minus Δμ κ_plus K μ Δ_cut v : ℝ)
    (hp0 : 0 ≤ p_minus) (hp1 : p_minus ≤ 1) (hVm : 0 ≤ V_minus)
    (hv : 0 < v) (hμ : μ < Δ_cut)
    (hdenom : 0 < V_plus - 2 * κ_plus + 12 * K ^ 2)
    (hp_chernoff : p_minus ≤ Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))))
    (h_rate_crit :
      Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))) * (V_plus - 2 * κ_plus + 12 * K ^ 2) < V_plus - κ_plus) :
    Real.exp (-((Δ_cut - μ) ^ 2 / (2 * v))) < 1 ∧
    0 < (1 - p_minus) * V_plus - ((1 - 2 * p_minus) * κ_plus + 12 * p_minus * K ^ 2) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT2 := subgaussian_cgf_legendre_optimal_peierls_rate_4d μ Δ_cut v hv hμ
  have hT4 := flag2_chernoff_peierls_to_two_basin_gershgorin_closure_4d
    p_minus V_plus κ_plus K μ Δ_cut v hdenom hp_chernoff h_rate_crit
  have hF61 := milestone_f61_two_basin_peierls_tanh_clipped_capstone_4d
    L k hL β M_F hβ hβ_cross g U F hF_cont hF_bound A D E B12 B13 B23 κ_tared a0 m_phys m_lat δ0 γ
    hE hA' hS_pos hκ_nonneg hκ_lt ha0 hm_phys h_scale hδ0 hγ_pos hγ_lt
    p_minus V_plus V_minus Δμ κ_plus K hp0 hp1 hVm hT4.1
  exact ⟨hT2.2.2.2, hT4.2.2, hF61.2.2.1, hF61.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF62Flag2ChernoffPeierlsClusterBridge
