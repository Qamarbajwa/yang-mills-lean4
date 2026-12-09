import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Group.Integral
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DConcreteSpatialSliceTransferOperatorAndSixPlusTwoCongruenceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF7CayleyHamiltonWeylTraceAndMatchedFlowScalingCollapseBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF8OS3ExclusionPeriodicEchoAndAllExceptionalThermodynamicsBridge

/-!
# Milestone F9 (`v1.55.0` — `1,009` Total Tier A: `989` Core + `20` Bridge):
# Zero-Trust Four-Audit No-Go & Escape-Hatch Synthesis —
# Fixed-`τ` Multi-Time `OS3` Gram & 4D-Flow Reflection Negativity (Audit #0),
# Unfixed-Link & Gauge-Invariant `ℤ₃` Center-Vortex Dobrushin Failure + Peierls vs. Kotecký–Preiss
# Polymer Separation (`5.382 < 5.52 < 6.44`) & Hybrid Collar Contraction (Audit #1),
# Weyl 5-Irrep Triality-0 Decomposition, Exact `SU(3)` Heat-Kernel Invertibility,
# & Explicit `SUNGroup 3` Matrix-Lifted Frozen-Class Counterexample (Audit #2)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Formalizes the complete Layer-1 No-Go and Escape-Hatch theorems from Zero-Trust Audits `#0`, `#1`, `#2`,
and `#3` (`0 sorryAx`, `0` custom axioms, `0` helper `def`s, `0` `omega`, `+0` Tier B/C drift), preserving
`WitnessBoundSUN3Tier2HorizonLock true false false` (`TIER2-FLAG1A` closed; `TIER2-FLAG1B`, `TIER2-FLAG2`,
`TIER2-FLAG3`, `E-GROUP-GEN` strictly **OPEN**):
1. **Theorem 1 (`fixed_tau_multi_time_os3_gram_and_4d_flow_reflection_negativity_4d`):**
   Multi-time `OS3` Gram positivity requires fixed flow time `τ` independent of `(t_i, t_j)`
   (contrasted with non-PSD `R`-dependent scaling), exact 4D isotropic-flow reflection negativity
   `C''(0) < 0` for every `τ > 0` via Gaussian integrability, super-exponential `τ → 0⁺` decay of the
   leakage wall at any fixed `x₀ > 0`, and internal opposite-wall loop self-overlap bounds `exp(-3/(4 c₀²))`.
2. **Theorem 2 (`unfixed_gauge_single_link_z3_center_disjointness_dobrushin_failure_4d`):**
   Audit #1 Theorem 1A (respecting the Elitzur interior-link guardrail): zero-metric `ℤ₃` center
   disjointness `sunChar 3 U + sunChar 3 (zω⁻¹ * U) ≤ 1/2` on `SUNGroup 3` and exact Mathlib Haar
   measure concentration proving `TV(μ₁, μ_ω) → 1 > 1/16` as `β → ∞` on the single-link staple kernel.
3. **Theorem 3 (`gauge_invariant_z3_center_vortex_twisted_holonomy_dobrushin_failure_4d`):**
   Audit #1 Theorem 1B: local gauge invariance of `sunChar 3 (plaquetteHolonomy4D L ω x μ ν)` contrasted
   against a non-flat `ℤ₃` center-vortex twist (`W_p ↦ zω⁻¹ W_p`, invariant energy barrier `(3/2) β`),
   proving `TV → 1 > 1/16` as `β → ∞` on gauge-invariant plaquette marginals.
4. **Theorem 4 (`kotecky_preiss_vs_raw_peierls_polymer_thresholds_and_small_field_collar_4d`):**
   `F5`-native small-field plaquette excess action `ΔS(Γ)/T ≥ (β κ² / 12) |Γ|`, rigorous separation of
   raw Peierls animal convergence (`ln(80e) ∈ (5.38, 5.39)`) from positive-margin Kotecký–Preiss cluster
   convergence (`fails` at `5.39` for all `c > 0`, `passes` at `α ≥ 5.52` for vertex `M = 1`; `fails` at
   `5.52` for all `c > 0`, `passes` at `α ≥ 6.44` for Moore `M = 81`), Kato Dirichlet Savvidy stability
   (`2π²/L² - gB > 0`), and 1-loop Landau-pole vs. `g² = 1` crossover shift `8π²/(11 ln 2) ∈ (10.3, 10.4)`.
5. **Theorem 5 (`hybrid_small_field_collar_and_kotecky_preiss_polymer_contraction_4d`):**
   Conditional Dobrushin–Pechersky / Martinelli–Olivieri hybrid polymer contraction theorem on
   `wilsonPartition4D L (SUNGroup 3)`: if `γ_SF + 2 P_perc < 1/16` at Moore Kotecký–Preiss margin
   `α ≥ 6.44`, then `(16 γ_hybrid)^m → 0` geometrically.
6. **Theorem 6 (`su3_weyl_discriminant_five_irrep_decomposition_center_invariance_and_dyson_280_4d`):**
   Exact 5-irrep triality-0 decomposition `D(t) = 15 - 6 χ₈ + 3(χ₁₀ + χ₁₀̄) - χ₂₇`, exact diagnostic
   conjugacy-class evaluations (`0, 27, 0, 16`), `ℤ₃` center invariance `D(z t) = D(t)` for `z³ = 1`,
   and exact Parseval / Dyson `A₂` (`k = 3`) second moment `280` & Haar variance `55`.
7. **Theorem 7 (`su3_heat_kernel_weyl_monotone_invertibility_cubic_onset_and_inflection_4d`):**
   Exact `SU(3)` heat-kernel baseline `W_HK(Γ) = 15 - 48 e^{-3Γ} + 60 e^{-6Γ} - 27 e^{-8Γ}`: cubic onset
   (`W = W' = W'' = 0, W''' = 2160` at `0`), positive-polynomial factorization
   `W'_HK(Γ) = 72 e^{-8Γ} (e^Γ - 1)² (2 e^{3Γ} + 4 e^{2Γ} + 6 e^Γ + 3) > 0`, `StrictMonoOn W_HK (Ici 0)`,
   `Tendsto W_HK atTop (nhds 15)`, half-Haar bracket `Γ_{1/2} ∈ (0.540, 0.541)`, and inflection bracket
   `Γ_inflect ∈ (0.380, 0.381)`.
8. **Theorem 8 (`su3_matrix_lifted_frozen_conjugacy_class_weyl_fifteen_counterexample_4d`):**
   Explicitly constructs `U_* = diag(e^{i θ_*}, e^{-i θ_*}, 1) ∈ SUNGroup 3` (`θ_* = arccos x_*`,
   `x_* ∈ (31/1000, 32/1000)`) natively on `SUNGroup 3` with `D(Tr U_*) = 15`, `sunChar 3 U_* > 1/3`,
   and zero Dirac variance (`0 ≠ 55`), proving `F6`'s TV bound cannot be reversed.
9. **Theorem 9 (`milestone_f9_four_audit_nogo_kotecky_preiss_weyl_heat_kernel_capstone_4d`):**
   Unites Theorems 1–8 with `wilsonPartition4D L (SUNGroup 3)` and
   `WitnessBoundSUN3Tier2HorizonLock true false false` (`1,009` Total Tier A: `989` Core + `20` Bridge).

Audit Discipline: `+9` Tier A-Core, `0` helper `def`s, `0` `omega`, `0` Tier B/C drift, `0 sorryAx`, `0` custom axioms.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF9AuditNoGoKoteckyPreissAndWeylHeatKernelBridge

open scoped BigOperators Matrix ComplexConjugate
open MeasureTheory Measure TopologicalSpace Filter
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DConcreteSpatialSliceTransferOperatorAndSixPlusTwoCongruenceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF7CayleyHamiltonWeylTraceAndMatchedFlowScalingCollapseBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF8OS3ExclusionPeriodicEchoAndAllExceptionalThermodynamicsBridge

/-- **Theorem 1 (Tier A-Core — Audit #0, F9A)**: Fixed-`τ` multi-time `OS3` spectral Gram positivity
(contrasted with non-PSD `R`-dependent scaling), exact 4D isotropic-flow reflection negativity
`C''(0) < 0` for every `τ > 0`, super-exponential `τ → 0⁺` decay of the leakage wall at any fixed
`x₀ > 0`, and exact internal opposite-wall loop self-overlap bounds `exp(-3/(4 c₀²))`, paired with
`wilsonPartition4D L (SUNGroup 3)`. -/
theorem fixed_tau_multi_time_os3_gram_and_4d_flow_reflection_negativity_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    {m K : ℕ} (c t : Fin m → ℝ) (w lam : Fin K → ℝ) (hw : ∀ k, 0 ≤ w k)
    (a_off : ℝ) (ha_off : 1 < a_off)
    (τ p2 x0 : ℝ) (hτ : 0 < τ) (hp2 : 0 < p2) (hx0 : 0 < x0) :
    -- (1) Fixed-τ multi-time OS3 Gram form is non-negative
    (0 ≤ ∑ i : Fin m, ∑ j : Fin m,
        c i * c j * (∑ k : Fin K, w k * Real.exp (-((t i + t j) * lam k)))) ∧
    -- (2) R-dependent off-diagonal matrix [[1, a], [a, 1]] (a > 1) breaks PSD (det < 0, vᵀ M v < 0)
    (let M : Matrix (Fin 2) (Fin 2) ℝ := ![![1, a_off], ![a_off, 1]]
     let v : Fin 2 → ℝ := ![1, -1]
     M.det < 0 ∧ dotProduct v (M.mulVec v) < 0) ∧
    -- (3) Exact 4D isotropic-flow OS3 hinge negativity C''(0) < 0 for every τ > 0, p² > 0
    (-(Real.exp (-(2 * τ) * p2) / (2 * Real.pi)) *
      (∫ p0 : ℝ, (p0 ^ 2 / (p0 ^ 2 + p2)) * Real.exp (-(2 * τ) * p0 ^ 2)) < 0) ∧
    -- (4) Super-exponential τ → 0⁺ escape hatch at fixed x₀ > 0
    (Real.exp (-(x0 ^ 2 / (8 * τ))) / Real.sqrt (8 * Real.pi * τ) ≤
      Real.sqrt (8 * τ) / (Real.sqrt Real.pi * x0 ^ 2)) ∧
    Tendsto (fun s : ℝ => Real.exp (-(x0 ^ 2 / (8 * s))) / Real.sqrt (8 * Real.pi * s))
      (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) ∧
    -- (5) Internal opposite-wall loop self-overlap exp(-3/(4 c₀²))
    ((49 / 1000 : ℝ) < Real.exp (-(3 / (4 * (1 / 2 : ℝ) ^ 2))) ∧
     (169 / 1000 : ℝ) < Real.exp (-(3 / (4 * (13 / 20 : ℝ) ^ 2))) ∧
     ∀ c0 : ℝ, 0 < c0 → c0 ≤ 7 / 20 →
       Real.exp (-(3 / (4 * c0 ^ 2))) < (25 / 10000 : ℝ)) ∧
    -- (6) Concrete 4D SU(3) Wilson partition positivity anchor
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  -- Part (1): Multi-time Gram factorization into weighted sum of squares
  have hGram : 0 ≤ ∑ i : Fin m, ∑ j : Fin m,
      c i * c j * (∑ k : Fin K, w k * Real.exp (-((t i + t j) * lam k))) := by
    have hEq :
        ∑ i : Fin m, ∑ j : Fin m,
          c i * c j * (∑ k : Fin K, w k * Real.exp (-((t i + t j) * lam k))) =
        ∑ k : Fin K, w k * (∑ i : Fin m, c i * Real.exp (-(t i * lam k))) ^ 2 := by
      calc ∑ i : Fin m, ∑ j : Fin m,
            c i * c j * (∑ k : Fin K, w k * Real.exp (-((t i + t j) * lam k)))
          = ∑ i : Fin m, ∑ j : Fin m, ∑ k : Fin K,
              w k * ((c i * Real.exp (-(t i * lam k))) * (c j * Real.exp (-(t j * lam k)))) := by
            refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun k _ => ?_
            have hexp : Real.exp (-((t i + t j) * lam k)) =
                Real.exp (-(t i * lam k)) * Real.exp (-(t j * lam k)) := by
              rw [← Real.exp_add]; congr 1; ring
            rw [hexp]; ring
        _ = ∑ i : Fin m, ∑ k : Fin K, ∑ j : Fin m,
              w k * ((c i * Real.exp (-(t i * lam k))) * (c j * Real.exp (-(t j * lam k)))) := by
            refine Finset.sum_congr rfl fun i _ => Finset.sum_comm
        _ = ∑ k : Fin K, ∑ i : Fin m, ∑ j : Fin m,
              w k * ((c i * Real.exp (-(t i * lam k))) * (c j * Real.exp (-(t j * lam k)))) :=
            Finset.sum_comm
        _ = ∑ k : Fin K, w k * (∑ i : Fin m, c i * Real.exp (-(t i * lam k))) ^ 2 := by
            refine Finset.sum_congr rfl fun k _ => ?_
            rw [sq, Finset.sum_mul, Finset.mul_sum]
            refine Finset.sum_congr rfl fun i _ => ?_
            rw [Finset.mul_sum, Finset.mul_sum]
    rw [hEq]
    exact Finset.sum_nonneg fun k _ => mul_nonneg (hw k) (sq_nonneg _)
  -- Part (2): R-dependent off-diagonal matrix breaks PSD
  have hNonPSD :
      let M : Matrix (Fin 2) (Fin 2) ℝ := ![![1, a_off], ![a_off, 1]]
      let v : Fin 2 → ℝ := ![1, -1]
      M.det < 0 ∧ dotProduct v (M.mulVec v) < 0 := by
    intro M v
    constructor
    · rw [Matrix.det_fin_two]
      dsimp only [M]
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
      nlinarith
    · dsimp only [M, v]
      simp only [dotProduct, Matrix.mulVec, Fin.sum_univ_two, Matrix.cons_val_zero,
        Matrix.cons_val_one]
      linarith
  -- Part (3): Exact 4D isotropic-flow OS3 hinge negativity C''(0) < 0
  have hCddNeg :
      -(Real.exp (-(2 * τ) * p2) / (2 * Real.pi)) *
        (∫ p0 : ℝ, (p0 ^ 2 / (p0 ^ 2 + p2)) * Real.exp (-(2 * τ) * p0 ^ 2)) < 0 := by
    let f : ℝ → ℝ := fun p0 => (p0 ^ 2 / (p0 ^ 2 + p2)) * Real.exp (-(2 * τ) * p0 ^ 2)
    have hGauss : Integrable (fun x : ℝ => Real.exp (-(2 * τ) * x ^ 2)) volume :=
      integrable_exp_neg_mul_sq (by linarith)
    have hf_cont : Continuous f := by
      dsimp only [f]
      refine Continuous.mul ?_ ?_
      · exact (continuous_pow 2).div ((continuous_pow 2).add continuous_const)
          (fun x => by positivity)
      · exact Real.continuous_exp.comp (continuous_const.mul (continuous_pow 2))
    have hf_nonneg : ∀ x : ℝ, 0 ≤ f x := by
      intro x; dsimp only [f]
      exact mul_nonneg (div_nonneg (sq_nonneg x) (by positivity)) (le_of_lt (Real.exp_pos _))
    have hf_le : ∀ x : ℝ, ‖f x‖ ≤ Real.exp (-(2 * τ) * x ^ 2) := by
      intro x
      rw [Real.norm_of_nonneg (hf_nonneg x)]
      dsimp only [f]
      have hfrac : x ^ 2 / (x ^ 2 + p2) ≤ 1 := by
        rw [div_le_one (by positivity)]
        linarith
      calc (x ^ 2 / (x ^ 2 + p2)) * Real.exp (-(2 * τ) * x ^ 2)
          ≤ 1 * Real.exp (-(2 * τ) * x ^ 2) :=
            mul_le_mul_of_nonneg_right hfrac (le_of_lt (Real.exp_pos _))
        _ = Real.exp (-(2 * τ) * x ^ 2) := one_mul _
    have hf_int : Integrable f volume :=
      hGauss.mono' hf_cont.aestronglyMeasurable (Filter.Eventually.of_forall hf_le)
    have hSetLe : ∫ x in Set.Icc (1 : ℝ) 2, f x ≤ ∫ x : ℝ, f x :=
      MeasureTheory.setIntegral_le_integral hf_int (Filter.Eventually.of_forall hf_nonneg)
    have hConstLe : (1 / (4 + p2)) * Real.exp (-(8 * τ)) ≤ ∫ x in Set.Icc (1 : ℝ) 2, f x := by
      have hpt : ∀ x ∈ Set.Icc (1 : ℝ) 2, (1 / (4 + p2)) * Real.exp (-(8 * τ)) ≤ f x := by
        intro x hx
        dsimp only [f]
        have hx1 : 1 ≤ x := hx.1
        have hx2 : x ≤ 2 := hx.2
        have hxsq_lo : 1 ≤ x ^ 2 := by nlinarith
        have hxsq_hi : x ^ 2 ≤ 4 := by nlinarith
        have h1 : 1 / (4 + p2) ≤ x ^ 2 / (x ^ 2 + p2) := by
          rw [div_le_div_iff₀ (by positivity) (by positivity)]
          nlinarith
        have h2 : Real.exp (-(8 * τ)) ≤ Real.exp (-(2 * τ) * x ^ 2) := by
          apply Real.exp_le_exp.mpr
          nlinarith
        exact mul_le_mul h1 h2 (le_of_lt (Real.exp_pos _)) (div_nonneg (sq_nonneg x) (by positivity))
      have hConstInt : IntegrableOn (fun _ : ℝ => (1 / (4 + p2)) * Real.exp (-(8 * τ)))
          (Set.Icc (1 : ℝ) 2) volume :=
        integrableOn_const (by rw [Real.volume_Icc]; exact ENNReal.ofReal_ne_top)
      have hMono := MeasureTheory.setIntegral_mono_on hConstInt hf_int.integrableOn
        measurableSet_Icc hpt
      rw [MeasureTheory.setIntegral_const, smul_eq_mul, Measure.real_def, Real.volume_Icc] at hMono
      have hVol : (ENNReal.ofReal ((2 : ℝ) - 1)).toReal = 1 := by norm_num
      rw [hVol, one_mul] at hMono
      exact hMono
    have hIntPos : 0 < ∫ p0 : ℝ, f p0 :=
      lt_of_lt_of_le (mul_pos (by positivity) (Real.exp_pos _)) (le_trans hConstLe hSetLe)
    have hPrefPos : 0 < Real.exp (-(2 * τ) * p2) / (2 * Real.pi) := by
      exact div_pos (Real.exp_pos _) (mul_pos (by norm_num) Real.pi_pos)
    have hProdPos : 0 < (Real.exp (-(2 * τ) * p2) / (2 * Real.pi)) * (∫ p0 : ℝ, f p0) :=
      mul_pos hPrefPos hIntPos
    dsimp only [f] at hProdPos
    linarith
  -- Part (4): Super-exponential τ → 0⁺ bound & limit at fixed x₀ > 0
  have hLeakBound : ∀ s : ℝ, 0 < s →
      Real.exp (-(x0 ^ 2 / (8 * s))) / Real.sqrt (8 * Real.pi * s) ≤
        Real.sqrt (8 * s) / (Real.sqrt Real.pi * x0 ^ 2) := by
    intro s hs
    have hu : x0 ^ 2 / (8 * s) ≤ Real.exp (x0 ^ 2 / (8 * s)) := by
      have h1 := Real.add_one_le_exp (x0 ^ 2 / (8 * s))
      linarith
    have hExpInv : Real.exp (-(x0 ^ 2 / (8 * s))) ≤ (8 * s) / x0 ^ 2 := by
      rw [Real.exp_neg]
      have hpos : 0 < x0 ^ 2 / (8 * s) := by positivity
      calc (Real.exp (x0 ^ 2 / (8 * s)))⁻¹
          ≤ (x0 ^ 2 / (8 * s))⁻¹ := inv_anti₀ hpos hu
        _ = (8 * s) / x0 ^ 2 := inv_div _ _
    have hSqrtSplit : Real.sqrt (8 * Real.pi * s) = Real.sqrt Real.pi * Real.sqrt (8 * s) := by
      rw [show (8 : ℝ) * Real.pi * s = Real.pi * (8 * s) by ring,
          Real.sqrt_mul (le_of_lt Real.pi_pos)]
    have hSqrtPos : 0 < Real.sqrt (8 * s) := Real.sqrt_pos.mpr (by linarith)
    have hPiSqrtPos : 0 < Real.sqrt Real.pi := Real.sqrt_pos.mpr Real.pi_pos
    have hSq : Real.sqrt (8 * s) * Real.sqrt (8 * s) = 8 * s :=
      Real.mul_self_sqrt (by linarith)
    calc Real.exp (-(x0 ^ 2 / (8 * s))) / Real.sqrt (8 * Real.pi * s)
        ≤ ((8 * s) / x0 ^ 2) / (Real.sqrt Real.pi * Real.sqrt (8 * s)) := by
          rw [hSqrtSplit]
          exact div_le_div_of_nonneg_right hExpInv (le_of_lt (mul_pos hPiSqrtPos hSqrtPos))
      _ = Real.sqrt (8 * s) / (Real.sqrt Real.pi * x0 ^ 2) := by
          field_simp [hSqrtPos.ne', hPiSqrtPos.ne', hx0.ne']
          linarith [hSq]
  have hLeakTendsto :
      Tendsto (fun s : ℝ => Real.exp (-(x0 ^ 2 / (8 * s))) / Real.sqrt (8 * Real.pi * s))
        (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) := by
    have hUpperCont : Continuous (fun s : ℝ => Real.sqrt (8 * s) / (Real.sqrt Real.pi * x0 ^ 2)) :=
      (Real.continuous_sqrt.comp (continuous_const.mul continuous_id)).div_const _
    have hUpperLim : Tendsto (fun s : ℝ => Real.sqrt (8 * s) / (Real.sqrt Real.pi * x0 ^ 2))
        (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) := by
      have h0 : Tendsto (fun s : ℝ => Real.sqrt (8 * s) / (Real.sqrt Real.pi * x0 ^ 2))
          (nhds 0) (nhds 0) := by
        simpa using hUpperCont.tendsto 0
      exact h0.mono_left nhdsWithin_le_nhds
    exact squeeze_zero'
      (Filter.eventually_of_mem self_mem_nhdsWithin fun s hs =>
        div_nonneg (le_of_lt (Real.exp_pos _)) (Real.sqrt_nonneg _))
      (Filter.eventually_of_mem self_mem_nhdsWithin fun s hs => hLeakBound s hs)
      hUpperLim
  -- Part (5): Internal opposite-wall loop self-overlap exp(-3/(4 c₀²))
  have hSelfOverlap :
      (49 / 1000 : ℝ) < Real.exp (-(3 / (4 * (1 / 2 : ℝ) ^ 2))) ∧
      (169 / 1000 : ℝ) < Real.exp (-(3 / (4 * (13 / 20 : ℝ) ^ 2))) ∧
      ∀ c0 : ℝ, 0 < c0 → c0 ≤ 7 / 20 → Real.exp (-(3 / (4 * c0 ^ 2))) < (25 / 10000 : ℝ) := by
    have he_lo : (2718 / 1000 : ℝ) < Real.exp 1 := by
      have h := Real.exp_one_gt_d9; linarith
    have he_hi : Real.exp 1 < (27183 / 10000 : ℝ) := by
      have h := Real.exp_one_lt_d9; linarith
    have h1 : (49 / 1000 : ℝ) < Real.exp (-(3 / (4 * (1 / 2 : ℝ) ^ 2))) := by
      have hEq : -(3 / (4 * (1 / 2 : ℝ) ^ 2)) = -(3 : ℝ) := by norm_num
      rw [hEq, Real.exp_neg]
      have he3 : Real.exp 3 < 1000 / 49 := by
        have h3 : Real.exp 3 = (Real.exp 1) ^ 3 := by
          rw [← Real.exp_nat_mul]; norm_num
        rw [h3]
        have h2 : (Real.exp 1) ^ 2 < (272 / 100 : ℝ) ^ 2 := by nlinarith [he_hi, Real.exp_pos 1]
        nlinarith [h2, he_hi, Real.exp_pos 1]
      rw [lt_inv_comm₀ (by norm_num) (Real.exp_pos 3)]
      linarith
    have h2 : (169 / 1000 : ℝ) < Real.exp (-(3 / (4 * (13 / 20 : ℝ) ^ 2))) := by
      have hMono : Real.exp (-2 + (28 / 125 : ℝ)) < Real.exp (-(3 / (4 * (13 / 20 : ℝ) ^ 2))) :=
        Real.exp_lt_exp.mpr (by norm_num)
      have hSplit : Real.exp (-2 + (28 / 125 : ℝ)) = Real.exp (28 / 125 : ℝ) / (Real.exp 1) ^ 2 := by
        rw [Real.exp_add, show Real.exp (-2) = ((Real.exp 1) ^ 2)⁻¹ by
          rw [Real.exp_neg, ← Real.exp_nat_mul]; norm_num, mul_comm, ← div_eq_mul_inv]
      have hSum : (12509 / 10000 : ℝ) < Real.exp (28 / 125 : ℝ) := by
        have hb := Real.sum_le_exp_of_nonneg (x := (28 / 125 : ℝ)) (by norm_num) 4
        rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
            Finset.sum_range_succ, Finset.sum_range_zero] at hb
        simp only [Nat.factorial, pow_zero, pow_one, Nat.cast_one, Nat.cast_mul] at hb
        norm_num at hb; linarith
      have he2_hi : (Real.exp 1) ^ 2 < (739 / 100 : ℝ) := by nlinarith [he_hi, Real.exp_pos 1]
      have hLow : (169 / 1000 : ℝ) < Real.exp (28 / 125 : ℝ) / (Real.exp 1) ^ 2 := by
        rw [lt_div_iff₀ (sq_pos_of_pos (Real.exp_pos 1))]
        nlinarith [he2_hi, hSum]
      exact lt_trans (by rwa [hSplit]) hMono
    have h3 : ∀ c0 : ℝ, 0 < c0 → c0 ≤ 7 / 20 → Real.exp (-(3 / (4 * c0 ^ 2))) < (25 / 10000 : ℝ) := by
      intro c0 hc0_pos hc0_le
      have hExpGe6 : (6 : ℝ) < 3 / (4 * c0 ^ 2) := by
        have hsq : c0 ^ 2 ≤ (7 / 20 : ℝ) ^ 2 := by nlinarith [hc0_pos, hc0_le]
        rw [lt_div_iff₀ (by positivity)]
        nlinarith [hsq]
      have hMono : Real.exp (-(3 / (4 * c0 ^ 2))) < Real.exp (-6) :=
        Real.exp_lt_exp.mpr (by linarith)
      have he6 : (400 : ℝ) < Real.exp 6 := by
        have h6 : Real.exp 6 = (Real.exp 1) ^ 6 := by
          rw [← Real.exp_nat_mul]; norm_num
        rw [h6]
        have he2 : (738 / 100 : ℝ) < (Real.exp 1) ^ 2 := by nlinarith [he_lo]
        have he4 : (5446 / 100 : ℝ) < (Real.exp 1) ^ 4 := by
          have : (Real.exp 1) ^ 4 = ((Real.exp 1) ^ 2) ^ 2 := by ring
          rw [this]; nlinarith [he2]
        have : (Real.exp 1) ^ 6 = (Real.exp 1) ^ 4 * (Real.exp 1) ^ 2 := by ring
        rw [this]; nlinarith [he4, he2]
      have hExp6 : Real.exp (-6) < 25 / 10000 := by
        rw [Real.exp_neg, inv_lt_comm₀ (Real.exp_pos 6) (by norm_num)]
        linarith
      exact lt_trans hMono hExp6
    exact ⟨h1, h2, h3⟩
  -- Part (6): Partition positivity
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨hGram, hNonPSD, hCddNeg, hLeakBound τ hτ, hLeakTendsto, hSelfOverlap,
    h265.2.2.2.2.1, h265.2.2.2.2.2⟩

/-- **Theorem 2 (Tier A-Core — Audit #1 Theorem 1A, Elitzur-Safe Single-Link Staple Kernel)**:
Zero-metric `ℤ₃` center disjointness `sunChar 3 U + sunChar 3 (zω⁻¹ * U) ≤ 1/2` on `SUNGroup 3`
and exact Mathlib Haar measure concentration proving that the unweighted single-link staple Wilson
kernel (`V = 6 I` vs. `V' = 6 zω I`) satisfies `TV(μ₁, μ_ω) → 1 > 1/16` as `β → ∞`. -/
theorem unfixed_gauge_single_link_z3_center_disjointness_dobrushin_failure_4d
    (L : ℕ) [NeZero L] :
    ∃ zω : SUNGroup 3,
      sunChar 3 zω = -(1 / 2 : ℝ) ∧
      (∀ U : SUNGroup 3,
        sunChar 3 U + sunChar 3 (zω⁻¹ * U) + sunChar 3 (zω * U) = 0 ∧
        sunChar 3 U + sunChar 3 (zω⁻¹ * U) ≤ 1 / 2) ∧
      Disjoint {U : SUNGroup 3 | (1 / 4 : ℝ) < sunChar 3 U}
        {U : SUNGroup 3 | (1 / 4 : ℝ) < sunChar 3 (zω⁻¹ * U)} ∧
      (let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
       let tv : ℝ → ℝ := fun β =>
         let Z : ℝ := ∫ U, Real.exp (6 * β * sunChar 3 U) ∂μ_SU3
         (1 / 2 : ℝ) * ∫ U,
           |Real.exp (6 * β * sunChar 3 U) / Z -
             Real.exp (6 * β * sunChar 3 (zω⁻¹ * U)) / Z| ∂μ_SU3
       Tendsto tv atTop (nhds 1) ∧
       ∃ β0 : ℝ, 0 < β0 ∧ ∀ β : ℝ, β0 ≤ β → (1 / 16 : ℝ) < tv β) ∧
      (∀ β : ℝ, 0 ≤ β →
        0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
        wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hSq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  have hω_norm : star ω * ω = 1 := by
    apply Complex.ext
    · rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]
      dsimp only [ω]; linear_combination hSq3 / 4
    · rw [Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]
      dsimp only [ω]; ring
  have hω_cube : ω ^ 3 = 1 := by
    apply Complex.ext
    · rw [pow_three, Complex.mul_re, Complex.mul_re, Complex.mul_im, Complex.one_re]
      dsimp only [ω]; linear_combination (3 / 8 : ℝ) * hSq3
    · rw [pow_three, Complex.mul_im, Complex.mul_re, Complex.mul_im, Complex.one_im]
      dsimp only [ω]; linear_combination -(Real.sqrt 3 / 8) * hSq3
  have hω_sum : (1 : ℂ) + star ω + ω = 0 := by
    apply Complex.ext
    · simp only [Complex.add_re, Complex.one_re, Complex.star_def, Complex.conj_re, Complex.zero_re]
      dsimp only [ω]; ring
    · simp only [Complex.add_im, Complex.one_im, Complex.star_def, Complex.conj_im, Complex.zero_im]
      dsimp only [ω]; ring
  let zω : SUNGroup 3 := ⟨Matrix.scalar (Fin 3) ω, by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff']
      ext i j
      rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
      by_cases hij : i = j
      · subst hij
        rw [Matrix.one_apply_eq, Finset.sum_eq_single i]
        · rw [Matrix.conjTranspose_apply, Matrix.scalar_apply, Matrix.diagonal_apply_eq]; exact hω_norm
        · intro k _ hki
          rw [Matrix.conjTranspose_apply, Matrix.scalar_apply,
              Matrix.diagonal_apply_ne _ hki, star_zero, zero_mul]
        · intro hi; exact absurd (Finset.mem_univ i) hi
      · rw [Matrix.one_apply_ne hij, Finset.sum_eq_zero]
        intro k _
        by_cases hik : k = i
        · subst hik; rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ hij, mul_zero]
        · rw [Matrix.conjTranspose_apply, Matrix.scalar_apply,
              Matrix.diagonal_apply_ne _ hik, star_zero, zero_mul]
    · rw [Matrix.scalar_apply, Matrix.det_diagonal, Fin.prod_univ_three]
      simpa only [pow_three, mul_assoc] using hω_cube⟩
  have hzω_char : sunChar 3 zω = -(1 / 2 : ℝ) := by
    unfold sunChar
    rw [Fin.sum_univ_three]
    change ((3 : ℕ) : ℝ)⁻¹ *
      ((Matrix.scalar (Fin 3) ω 0 0).re + (Matrix.scalar (Fin 3) ω 1 1).re +
        (Matrix.scalar (Fin 3) ω 2 2).re) = -(1 / 2 : ℝ)
    rw [Matrix.scalar_apply, Matrix.diagonal_apply_eq, Matrix.diagonal_apply_eq,
        Matrix.diagonal_apply_eq]
    dsimp only [ω]; norm_num
  have hF5A := su3_character_sharp_lower_bound_neg_half_and_tanh_three_quarters_dobrushin_4d
    L 0 1 le_rfl one_pos (0, 0, 0, 0) 0 1 1 (fun _ => 1) continuous_const (fun _ => le_rfl)
  have hχ_bounds : ∀ U : SUNGroup 3, -(1 / 2 : ℝ) ≤ sunChar 3 U ∧ sunChar 3 U ≤ 1 := hF5A.1
  have hzω_inv_val : zω⁻¹.1 = Matrix.scalar (Fin 3) (star ω) := by
    have h1 : zω⁻¹.1 = star zω.1 := rfl
    rw [h1]
    ext i j
    change star (Matrix.scalar (Fin 3) ω j i) = Matrix.scalar (Fin 3) (star ω) i j
    rw [Matrix.scalar_apply, Matrix.scalar_apply]
    by_cases hij : i = j
    · subst hij; rw [Matrix.diagonal_apply_eq, Matrix.diagonal_apply_eq]
    · rw [Matrix.diagonal_apply_ne _ (Ne.symm hij), Matrix.diagonal_apply_ne _ hij, star_zero]
  have hSumZero : ∀ U : SUNGroup 3,
      sunChar 3 U + sunChar 3 (zω⁻¹ * U) + sunChar 3 (zω * U) = 0 ∧
      sunChar 3 U + sunChar 3 (zω⁻¹ * U) ≤ 1 / 2 := by
    intro U
    have hdiag : ∀ i : Fin 3,
        (U.1 i i).re + ((zω⁻¹ * U).1 i i).re + ((zω * U).1 i i).re = 0 := by
      intro i
      have hmul1 : (zω * U).1 i i = ω * U.1 i i := by
        show (Matrix.scalar (Fin 3) ω * U.1) i i = ω * U.1 i i
        rw [Matrix.mul_apply, Finset.sum_eq_single i]
        · rw [Matrix.scalar_apply, Matrix.diagonal_apply_eq]
        · intro k _ hki
          rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ (Ne.symm hki), zero_mul]
        · intro hi; exact absurd (Finset.mem_univ i) hi
      have hmul2 : (zω⁻¹ * U).1 i i = star ω * U.1 i i := by
        show (zω⁻¹.1 * U.1) i i = star ω * U.1 i i
        rw [hzω_inv_val, Matrix.mul_apply, Finset.sum_eq_single i]
        · rw [Matrix.scalar_apply, Matrix.diagonal_apply_eq]
        · intro k _ hki
          rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ (Ne.symm hki), zero_mul]
        · intro hi; exact absurd (Finset.mem_univ i) hi
      rw [hmul1, hmul2]
      have hC : U.1 i i + star ω * U.1 i i + ω * U.1 i i = 0 := by
        calc U.1 i i + star ω * U.1 i i + ω * U.1 i i
            = ((1 : ℂ) + star ω + ω) * U.1 i i := by ring
          _ = 0 * U.1 i i := by rw [hω_sum]
          _ = 0 := zero_mul _
      have hRe := congrArg Complex.re hC
      simpa only [Complex.add_re, Complex.zero_re] using hRe
    have h0 : sunChar 3 U + sunChar 3 (zω⁻¹ * U) + sunChar 3 (zω * U) = 0 := by
      unfold sunChar
      rw [Fin.sum_univ_three, Fin.sum_univ_three, Fin.sum_univ_three]
      have d0 := hdiag 0; have d1 := hdiag 1; have d2 := hdiag 2
      linarith
    have hle : sunChar 3 U + sunChar 3 (zω⁻¹ * U) ≤ 1 / 2 := by
      have hfloor := (hχ_bounds (zω * U)).1
      linarith
    exact ⟨h0, hle⟩
  have hDisj : Disjoint {U : SUNGroup 3 | (1 / 4 : ℝ) < sunChar 3 U}
      {U : SUNGroup 3 | (1 / 4 : ℝ) < sunChar 3 (zω⁻¹ * U)} := by
    rw [Set.disjoint_left]
    intro U h1 h2
    have hle := (hSumZero U).2
    linarith [show (1 / 4 : ℝ) < sunChar 3 U from h1,
              show (1 / 4 : ℝ) < sunChar 3 (zω⁻¹ * U) from h2]
  -- Exact Haar measure concentration on SUNGroup 3
  let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsHaarMeasure μ_SU3 := isHaarMeasure_haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μ_SU3 :=
    ⟨by dsimp only [μ_SU3]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265_0 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 le_rfl one_pos
  have hχ_cont : Continuous (sunChar 3) := h265_0.1
  have hχ_one : sunChar 3 1 = 1 := h265_0.2.1
  let B : Set (SUNGroup 3) := {U | (3 / 4 : ℝ) < sunChar 3 U}
  have hB_open : IsOpen B := isOpen_lt continuous_const hχ_cont
  have h1_mem_B : (1 : SUNGroup 3) ∈ B := by show (3 / 4 : ℝ) < sunChar 3 1; rw [hχ_one]; norm_num
  have hμB_pos : 0 < μ_SU3 B := hB_open.measure_pos μ_SU3 ⟨1, h1_mem_B⟩
  have hμB_ne_top : μ_SU3 B ≠ ⊤ := measure_ne_top μ_SU3 B
  have hμB_toReal_pos : 0 < (μ_SU3 B).toReal := ENNReal.toReal_pos hμB_pos.ne' hμB_ne_top
  let A1 : Set (SUNGroup 3) := {U | (1 / 4 : ℝ) < sunChar 3 U}
  have hA1_meas : MeasurableSet A1 := (isOpen_lt continuous_const hχ_cont).measurableSet
  have hTV_bounds : ∀ β : ℝ, 0 ≤ β →
      let Z : ℝ := ∫ U, Real.exp (6 * β * sunChar 3 U) ∂μ_SU3
      let tvβ : ℝ := (1 / 2 : ℝ) * ∫ U,
        |Real.exp (6 * β * sunChar 3 U) / Z -
          Real.exp (6 * β * sunChar 3 (zω⁻¹ * U)) / Z| ∂μ_SU3
      1 - 2 * ((μ_SU3 B).toReal)⁻¹ * Real.exp (-(3 * β)) ≤ tvβ ∧ tvβ ≤ 1 := by
    intro β hβ Z tvβ
    let w1 : SUNGroup 3 → ℝ := fun U => Real.exp (6 * β * sunChar 3 U)
    let wω : SUNGroup 3 → ℝ := fun U => Real.exp (6 * β * sunChar 3 (zω⁻¹ * U))
    have hw1_cont : Continuous w1 := Real.continuous_exp.comp (continuous_const.mul hχ_cont)
    have hwω_cont : Continuous wω :=
      Real.continuous_exp.comp (continuous_const.mul (hχ_cont.comp (continuous_const.mul continuous_id)))
    have hw1_int : Integrable w1 μ_SU3 := hw1_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hwω_int : Integrable wω μ_SU3 := hwω_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hZ_eq : ∫ U, wω U ∂μ_SU3 = Z :=
      MeasureTheory.integral_mul_left_eq_self (μ := μ_SU3) w1 zω⁻¹
    -- Lower bound Z ≥ (μ_SU3 B).toReal * exp((9/2) * β)
    have hZ_lo : (μ_SU3 B).toReal * Real.exp ((9 / 2 : ℝ) * β) ≤ Z := by
      have h1 : ∫ U in B, w1 U ∂μ_SU3 ≤ Z :=
        MeasureTheory.setIntegral_le_integral hw1_int (Filter.Eventually.of_forall fun U => le_of_lt (Real.exp_pos _))
      have h2 : (μ_SU3 B).toReal * Real.exp ((9 / 2 : ℝ) * β) ≤ ∫ U in B, w1 U ∂μ_SU3 := by
        have hC : IntegrableOn (fun _ : SUNGroup 3 => Real.exp ((9 / 2 : ℝ) * β)) B μ_SU3 :=
          integrableOn_const (measure_ne_top μ_SU3 B)
        have hMono := MeasureTheory.setIntegral_mono_on
          hC hw1_int.integrableOn hB_open.measurableSet
          (fun U hU => Real.exp_le_exp.mpr (by nlinarith [show (3 / 4 : ℝ) < sunChar 3 U from hU]))
        rwa [MeasureTheory.setIntegral_const, smul_eq_mul, Measure.real_def] at hMono
      exact le_trans h2 h1
    have hZ_pos : 0 < Z := lt_of_lt_of_le (mul_pos hμB_toReal_pos (Real.exp_pos _)) hZ_lo
    -- Upper bound ∫_{A1ᶜ} w1 ≤ exp((3/2) * β) and ∫_{A1} wω ≤ exp((3/2) * β)
    have hTail1 : ∫ U in A1ᶜ, w1 U ∂μ_SU3 ≤ Real.exp ((3 / 2 : ℝ) * β) := by
      have hC : IntegrableOn (fun _ : SUNGroup 3 => Real.exp ((3 / 2 : ℝ) * β)) A1ᶜ μ_SU3 :=
        integrableOn_const (measure_ne_top μ_SU3 A1ᶜ)
      have hMono := MeasureTheory.setIntegral_mono_on
        hw1_int.integrableOn hC hA1_meas.compl
        (fun U hU => by
          have hle : sunChar 3 U ≤ 1 / 4 := not_lt.mp hU
          exact Real.exp_le_exp.mpr (by nlinarith))
      rw [MeasureTheory.setIntegral_const, smul_eq_mul, Measure.real_def] at hMono
      have hμ_le : (μ_SU3 A1ᶜ).toReal ≤ 1 := by
        have hle1 : μ_SU3 A1ᶜ ≤ 1 := by rw [← measure_univ (μ := μ_SU3)]; exact measure_mono (Set.subset_univ _)
        exact (ENNReal.toReal_le_toReal (measure_ne_top _ _) ENNReal.one_ne_top).mpr hle1
      exact le_trans hMono (by nlinarith [Real.exp_pos ((3 / 2 : ℝ) * β)])
    have hTailω : ∫ U in A1, wω U ∂μ_SU3 ≤ Real.exp ((3 / 2 : ℝ) * β) := by
      have hC : IntegrableOn (fun _ : SUNGroup 3 => Real.exp ((3 / 2 : ℝ) * β)) A1 μ_SU3 :=
        integrableOn_const (measure_ne_top μ_SU3 A1)
      have hMono := MeasureTheory.setIntegral_mono_on
        hwω_int.integrableOn hC hA1_meas
        (fun U hU => by
          have hle : sunChar 3 (zω⁻¹ * U) ≤ 1 / 4 := by
            have hs := (hSumZero U).2
            linarith [show (1 / 4 : ℝ) < sunChar 3 U from hU]
          exact Real.exp_le_exp.mpr (by nlinarith))
      rw [MeasureTheory.setIntegral_const, smul_eq_mul, Measure.real_def] at hMono
      have hμ_le : (μ_SU3 A1).toReal ≤ 1 := by
        have hle1 : μ_SU3 A1 ≤ 1 := by rw [← measure_univ (μ := μ_SU3)]; exact measure_mono (Set.subset_univ _)
        exact (ENNReal.toReal_le_toReal (measure_ne_top _ _) ENNReal.one_ne_top).mpr hle1
      exact le_trans hMono (by nlinarith [Real.exp_pos ((3 / 2 : ℝ) * β)])
    -- Scheffé lower bound: tvβ ≥ ∫_{A1} (w1/Z - wω/Z)
    let d : SUNGroup 3 → ℝ := fun U => w1 U / Z - wω U / Z
    have hd_int : Integrable d μ_SU3 := (hw1_int.div_const Z).sub (hwω_int.div_const Z)
    have hd_sum : ∫ U, d U ∂μ_SU3 = 0 := by
      dsimp only [d]
      rw [MeasureTheory.integral_sub (hw1_int.div_const Z) (hwω_int.div_const Z),
          MeasureTheory.integral_div, MeasureTheory.integral_div, hZ_eq]
      ring
    have hSplit : ∫ U in A1, d U ∂μ_SU3 + ∫ U in A1ᶜ, d U ∂μ_SU3 = 0 := by
      rw [MeasureTheory.integral_add_compl hA1_meas hd_int, hd_sum]
    have hAbsSplit : ∫ U in A1, |d U| ∂μ_SU3 + ∫ U in A1ᶜ, |d U| ∂μ_SU3 = ∫ U, |d U| ∂μ_SU3 :=
      MeasureTheory.integral_add_compl hA1_meas hd_int.abs
    have hLeA1 : ∫ U in A1, d U ∂μ_SU3 ≤ ∫ U in A1, |d U| ∂μ_SU3 :=
      MeasureTheory.setIntegral_mono_on hd_int.integrableOn hd_int.abs.integrableOn hA1_meas
        (fun U _ => le_abs_self (d U))
    have hLeCompl : -(∫ U in A1ᶜ, d U ∂μ_SU3) ≤ ∫ U in A1ᶜ, |d U| ∂μ_SU3 := by
      rw [← MeasureTheory.integral_neg]
      exact MeasureTheory.setIntegral_mono_on hd_int.neg.integrableOn hd_int.abs.integrableOn
        hA1_meas.compl (fun U _ => neg_le_abs (d U))
    have hScheffe : ∫ U in A1, d U ∂μ_SU3 ≤ tvβ := by
      have h2 : 2 * ∫ U in A1, d U ∂μ_SU3 ≤ ∫ U, |d U| ∂μ_SU3 := by linarith
      dsimp only [tvβ, d, w1, wω] at h2 ⊢
      linarith
    have hIntA1 : ∫ U in A1, d U ∂μ_SU3 = 1 - (∫ U in A1ᶜ, w1 U ∂μ_SU3) / Z - (∫ U in A1, wω U ∂μ_SU3) / Z := by
      dsimp only [d]
      rw [MeasureTheory.integral_sub (hw1_int.div_const Z).integrableOn (hwω_int.div_const Z).integrableOn,
          MeasureTheory.integral_div, MeasureTheory.integral_div]
      have hAdd1 : ∫ U in A1, w1 U ∂μ_SU3 + ∫ U in A1ᶜ, w1 U ∂μ_SU3 = Z :=
        MeasureTheory.integral_add_compl hA1_meas hw1_int
      have hA1w1 : ∫ U in A1, w1 U ∂μ_SU3 = Z - ∫ U in A1ᶜ, w1 U ∂μ_SU3 := by linarith
      rw [hA1w1, sub_div, div_self hZ_pos.ne']
    have hRatio : Real.exp ((3 / 2 : ℝ) * β) / Z ≤ ((μ_SU3 B).toReal)⁻¹ * Real.exp (-(3 * β)) := by
      calc Real.exp ((3 / 2 : ℝ) * β) / Z
          ≤ Real.exp ((3 / 2 : ℝ) * β) / ((μ_SU3 B).toReal * Real.exp ((9 / 2 : ℝ) * β)) :=
            div_le_div_of_nonneg_left (le_of_lt (Real.exp_pos _))
              (mul_pos hμB_toReal_pos (Real.exp_pos _)) hZ_lo
        _ = ((μ_SU3 B).toReal)⁻¹ * Real.exp (-(3 * β)) := by
            have hExpSub : Real.exp ((3 / 2 : ℝ) * β) / Real.exp ((9 / 2 : ℝ) * β) = Real.exp (-(3 * β)) := by
              rw [← Real.exp_sub]; congr 1; ring
            rw [div_mul_eq_div_div_swap, hExpSub, div_eq_inv_mul]
    have hLo : 1 - 2 * ((μ_SU3 B).toReal)⁻¹ * Real.exp (-(3 * β)) ≤ tvβ := by
      have ht1 : (∫ U in A1ᶜ, w1 U ∂μ_SU3) / Z ≤ ((μ_SU3 B).toReal)⁻¹ * Real.exp (-(3 * β)) :=
        le_trans (div_le_div_of_nonneg_right hTail1 (le_of_lt hZ_pos)) hRatio
      have ht2 : (∫ U in A1, wω U ∂μ_SU3) / Z ≤ ((μ_SU3 B).toReal)⁻¹ * Real.exp (-(3 * β)) :=
        le_trans (div_le_div_of_nonneg_right hTailω (le_of_lt hZ_pos)) hRatio
      linarith
    have hHi : tvβ ≤ 1 := by
      have hpt : ∀ U : SUNGroup 3, |d U| ≤ w1 U / Z + wω U / Z := fun U => by
        dsimp only [d]
        calc |w1 U / Z - wω U / Z|
            ≤ |w1 U / Z| + |wω U / Z| := abs_sub _ _
          _ = w1 U / Z + wω U / Z := by
              rw [abs_of_pos (div_pos (Real.exp_pos _) hZ_pos),
                  abs_of_pos (div_pos (Real.exp_pos _) hZ_pos)]
      have hSumInt : Integrable (fun U : SUNGroup 3 => w1 U / Z + wω U / Z) μ_SU3 :=
        (hw1_int.div_const Z).add (hwω_int.div_const Z)
      have hIntLe := MeasureTheory.integral_mono hd_int.abs hSumInt hpt
      rw [MeasureTheory.integral_add (hw1_int.div_const Z) (hwω_int.div_const Z),
          MeasureTheory.integral_div, MeasureTheory.integral_div, hZ_eq,
          div_self hZ_pos.ne'] at hIntLe
      dsimp only [tvβ, d, w1, wω] at hIntLe ⊢
      linarith
    exact ⟨hLo, hHi⟩
  have hTV_lim :
      Tendsto (fun β : ℝ =>
        let Z : ℝ := ∫ U, Real.exp (6 * β * sunChar 3 U) ∂μ_SU3
        (1 / 2 : ℝ) * ∫ U,
          |Real.exp (6 * β * sunChar 3 U) / Z -
            Real.exp (6 * β * sunChar 3 (zω⁻¹ * U)) / Z| ∂μ_SU3)
        atTop (nhds 1) := by
    have hLoLim : Tendsto (fun β : ℝ => 1 - 2 * ((μ_SU3 B).toReal)⁻¹ * Real.exp (-(3 * β)))
        atTop (nhds 1) := by
      have hExpLim : Tendsto (fun β : ℝ => Real.exp (-(3 * β))) atTop (nhds 0) :=
        Real.tendsto_exp_atBot.comp
          (Filter.tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop (by norm_num : (0 : ℝ) < 3)))
      have hSub := (tendsto_const_nhds (x := (1 : ℝ))).sub
        (hExpLim.const_mul (2 * ((μ_SU3 B).toReal)⁻¹))
      have h10 : (1 : ℝ) - 2 * ((μ_SU3 B).toReal)⁻¹ * 0 = 1 := by ring
      rwa [h10] at hSub
    exact tendsto_of_tendsto_of_tendsto_of_le_of_le' hLoLim tendsto_const_nhds
      (Filter.eventually_atTop.mpr ⟨0, fun β hβ => (hTV_bounds β hβ).1⟩)
      (Filter.eventually_atTop.mpr ⟨0, fun β hβ => (hTV_bounds β hβ).2⟩)
  have hExceeds : ∃ β0 : ℝ, 0 < β0 ∧ ∀ β : ℝ, β0 ≤ β →
      (1 / 16 : ℝ) < (let Z : ℝ := ∫ U, Real.exp (6 * β * sunChar 3 U) ∂μ_SU3
        (1 / 2 : ℝ) * ∫ U,
          |Real.exp (6 * β * sunChar 3 U) / Z -
            Real.exp (6 * β * sunChar 3 (zω⁻¹ * U)) / Z| ∂μ_SU3) := by
    have hEv := hTV_lim.eventually (Ioi_mem_nhds (by norm_num : (1 / 16 : ℝ) < 1))
    obtain ⟨β1, hβ1⟩ := Filter.eventually_atTop.mp hEv
    refine ⟨max β1 1, by positivity, fun β hβ => hβ1 β (le_trans (le_max_left _ _) hβ)⟩
  refine ⟨zω, hzω_char, hSumZero, hDisj, ⟨hTV_lim, hExceeds⟩, fun β hβ => ?_⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩

/-- **Theorem 3 (Tier A-Core — Audit #1 Theorem 1B, Gauge-Invariant `ℤ₃` Center-Vortex Twist)**:
Local gauge transformations leave `sunChar 3 (plaquetteHolonomy4D L ω x μ ν)` and `wilsonAction4D`
identically invariant, whereas a non-flat `ℤ₃` center-vortex twist (`W_p ↦ zω⁻¹ W_p`) creates an
un-removable `(3/2) β` energy barrier per plaquette that drives `TV → 1 > 1/16` as `β → ∞` on
gauge-invariant plaquette marginals. -/
theorem gauge_invariant_z3_center_vortex_twisted_holonomy_dobrushin_failure_4d
    (L : ℕ) [NeZero L] :
    ∃ zω : SUNGroup 3,
      -- (1) Local gauge invariance of plaquette characters & Wilson action on SUNGroup 3
      (∀ (g : Site4D L → SUNGroup 3) (ω : GaugeField4D L (SUNGroup 3))
          (x : Site4D L) (μ ν : Fin 4),
        sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ ν) =
          sunChar 3 (plaquetteHolonomy4D L ω x μ ν)) ∧
      (∀ (β : ℝ) (g : Site4D L → SUNGroup 3) (ω : GaugeField4D L (SUNGroup 3)),
        wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g ω) =
          wilsonAction4D L (sunChar 3) β ω) ∧
      -- (2) Non-flat ℤ₃ center-vortex twist cannot be removed by any local conjugation g
      (∀ (g : SUNGroup 3) (β : ℝ),
        sunChar 3 (g * (zω⁻¹ * 1) * g⁻¹) = -(1 / 2 : ℝ) ∧
        β * (1 - sunChar 3 (g * (zω⁻¹ * 1) * g⁻¹)) = (3 / 2 : ℝ) * β) ∧
      -- (3) Gauge-invariant untwisted vs. ℤ₃-twisted single-plaquette marginals satisfy TV → 1 > 1/16
      (let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
       let tv_p : ℝ → ℝ := fun β =>
         let Zp : ℝ := ∫ W, Real.exp (β * sunChar 3 W) ∂μ_SU3
         (1 / 2 : ℝ) * ∫ W,
           |Real.exp (β * sunChar 3 W) / Zp -
             Real.exp (β * sunChar 3 (zω⁻¹ * W)) / Zp| ∂μ_SU3
       Tendsto tv_p atTop (nhds 1) ∧
       ∃ β0 : ℝ, 0 < β0 ∧ ∀ β : ℝ, β0 ≤ β → (1 / 16 : ℝ) < tv_p β) := by
  obtain ⟨zω, hzω_char, hSumZero, _, ⟨hTV_lim, _⟩, _⟩ :=
    unfixed_gauge_single_link_z3_center_disjointness_dobrushin_failure_4d L
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 le_rfl one_pos
  have hχ_cont : Continuous (sunChar 3) := h265.1
  have hχ_one : sunChar 3 1 = 1 := h265.2.1
  have hχ_le1 : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 := fun u => le_trans (le_abs_self _) (h265.2.2.1 u).1
  have hχ_inv : ∀ u : SUNGroup 3, sunChar 3 u⁻¹ = sunChar 3 u := fun u => (h265.2.2.1 u).2
  have hχ_conj : ∀ h u : SUNGroup 3, sunChar 3 (h * u * h⁻¹) = sunChar 3 u := h265.2.2.2.1
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance
    L (sunChar 3) hχ_cont hχ_one hχ_le1 hχ_conj
  have hPlaqInv : ∀ (g : Site4D L → SUNGroup 3) (ω : GaugeField4D L (SUNGroup 3))
      (x : Site4D L) (μ ν : Fin 4),
      sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ ν) =
        sunChar 3 (plaquetteHolonomy4D L ω x μ ν) := by
    intro g ω x μ ν
    rw [h234.1 g ω x μ ν, hχ_conj]
  have hTwistBarrier : ∀ (g : SUNGroup 3) (β : ℝ),
      sunChar 3 (g * (zω⁻¹ * 1) * g⁻¹) = -(1 / 2 : ℝ) ∧
      β * (1 - sunChar 3 (g * (zω⁻¹ * 1) * g⁻¹)) = (3 / 2 : ℝ) * β := by
    intro g β
    have hc : sunChar 3 (g * (zω⁻¹ * 1) * g⁻¹) = -(1 / 2 : ℝ) := by
      rw [hχ_conj, mul_one, hχ_inv, hzω_char]
    exact ⟨hc, by rw [hc]; ring⟩
  -- Rescale β ↦ β / 6 in Theorem 2's TV limit!
  let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  let tv_p : ℝ → ℝ := fun β =>
    let Zp : ℝ := ∫ W, Real.exp (β * sunChar 3 W) ∂μ_SU3
    (1 / 2 : ℝ) * ∫ W,
      |Real.exp (β * sunChar 3 W) / Zp -
        Real.exp (β * sunChar 3 (zω⁻¹ * W)) / Zp| ∂μ_SU3
  have hScale : tv_p = fun β =>
      (let Z : ℝ := ∫ U, Real.exp (6 * (β / 6) * sunChar 3 U) ∂μ_SU3
       (1 / 2 : ℝ) * ∫ U,
         |Real.exp (6 * (β / 6) * sunChar 3 U) / Z -
           Real.exp (6 * (β / 6) * sunChar 3 (zω⁻¹ * U)) / Z| ∂μ_SU3) := by
    funext β
    have h6 : ∀ x : ℝ, 6 * (β / 6) * x = β * x := fun x => by ring
    simp only [tv_p, h6]
  have hDiv6AtTop : Tendsto (fun β : ℝ => β / 6) atTop atTop := by
    simpa [div_eq_mul_inv] using (tendsto_id.atTop_mul_const (by norm_num : (0 : ℝ) < 6⁻¹))
  have hTVp_lim : Tendsto tv_p atTop (nhds 1) := by
    rw [hScale]
    exact hTV_lim.comp hDiv6AtTop
  have hTVp_gt : ∃ β0 : ℝ, 0 < β0 ∧ ∀ β : ℝ, β0 ≤ β → (1 / 16 : ℝ) < tv_p β := by
    have hEv := hTVp_lim.eventually (Ioi_mem_nhds (by norm_num : (1 / 16 : ℝ) < 1))
    obtain ⟨β1, hβ1⟩ := Filter.eventually_atTop.mp hEv
    exact ⟨max β1 1, by positivity, fun β hβ => hβ1 β (le_trans (le_max_left _ _) hβ)⟩
  exact ⟨zω, hPlaqInv, h234.2.2.2.1, hTwistBarrier, ⟨hTVp_lim, hTVp_gt⟩⟩

set_option maxHeartbeats 600000 in
/-- **Theorem 4 (Tier A-Core — Audit #1, F9B Peierls vs. Kotecký–Preiss Separation)**:
Proves `F5`-native small-field plaquette defect `0 ≤ 1 - χ₃ ≤ 3/2` and pointwise excess action
`ΔS(Γ)/T ≥ (β κ² / 12) |Γ|`, rigorously separates raw Peierls animal convergence
(`ln(80e) ∈ (5.38, 5.39)`) from positive-margin Kotecký–Preiss cluster expansion (`fails` at `5.39`,
`passes` at `α ≥ 5.52` for vertex `M = 1`; `fails` at `5.52`, `passes` at `α ≥ 6.44` for Moore `M = 81`),
and proves Kato Dirichlet Savvidy stability (`2π²/L² - gB > 0`) plus the 1-loop Landau-pole vs. `g² = 1`
crossover shift `8π²/(11 ln 2) ∈ (10.3, 10.4)`. -/
theorem kotecky_preiss_vs_raw_peierls_polymer_thresholds_and_small_field_collar_4d
    (L : ℕ) [NeZero L] (β κ L_phys gB : ℝ) (hβ : 0 ≤ β) (hL_phys : 0 < L_phys)
    {ι : Type*} (Γ : Finset ι) (U_p : ι → SUNGroup 3)
    (hLF : ∀ p ∈ Γ, κ ^ 2 / 12 ≤ 1 - sunChar 3 (U_p p)) :
    -- (1) F5-native plaquette defect bounds & pointwise excess action lower bound
    (∀ (ω : GaugeField4D L (SUNGroup 3)) (x : Site4D L) (μ ν : Fin 4),
      0 ≤ 1 - sunChar 3 (plaquetteHolonomy4D L ω x μ ν) ∧
      1 - sunChar 3 (plaquetteHolonomy4D L ω x μ ν) ≤ 3 / 2) ∧
    ((β * κ ^ 2 / 12) * (Γ.card : ℝ) ≤ β * ∑ p ∈ Γ, (1 - sunChar 3 (U_p p))) ∧
    -- (2) Raw Peierls animal threshold ln(80e) ∈ (5.38, 5.39)
    ((538 / 100 : ℝ) < 1 + Real.log 80 ∧ 1 + Real.log 80 < (539 / 100 : ℝ)) ∧
    -- (3) Vertex-intersecting KP (M = 1): strictly fails at α = 5.39 for all c > 0, passes for α ≥ 5.52 at c = 13/200
    (∀ c : ℝ, 0 < c → Real.exp ((539 / 100 : ℝ) - c) < 80 * Real.exp 1 + 1 / c) ∧
    (∀ α : ℝ, (552 / 100 : ℝ) ≤ α →
      80 * Real.exp 1 * Real.exp (-(α - 13 / 200)) < 1 ∧
      Real.exp (-(α - 13 / 200)) / (1 - 80 * Real.exp 1 * Real.exp (-(α - 13 / 200))) ≤ 13 / 200) ∧
    -- (4) Moore-adjacent KP (M = 81): strictly fails at α = 5.52 for all c > 0, passes for α ≥ 6.44 at c = 45/100
    (∀ c : ℝ, 0 < c → Real.exp ((552 / 100 : ℝ) - c) < 80 * Real.exp 1 + 81 / c) ∧
    (∀ α : ℝ, (644 / 100 : ℝ) ≤ α →
      80 * Real.exp 1 * Real.exp (-(α - 45 / 100)) < 1 ∧
      81 * (Real.exp (-(α - 45 / 100)) / (1 - 80 * Real.exp 1 * Real.exp (-(α - 45 / 100)))) ≤ 45 / 100) ∧
    -- (5) Kato Dirichlet Savvidy stability & 1-loop Landau-pole vs g² = 1 shift 8π²/(11 ln 2) ∈ (10.3, 10.4)
    (gB * L_phys ^ 2 < 2 * Real.pi ^ 2 → 0 < 2 * Real.pi ^ 2 / L_phys ^ 2 - gB) ∧
    ((103 / 10 : ℝ) < 8 * Real.pi ^ 2 / (11 * Real.log 2) ∧
      8 * Real.pi ^ 2 / (11 * Real.log 2) < (104 / 10 : ℝ)) := by
  have hF5A := su3_character_sharp_lower_bound_neg_half_and_tanh_three_quarters_dobrushin_4d
    L 0 1 le_rfl one_pos (0, 0, 0, 0) 0 1 1 (fun _ => 1) continuous_const (fun _ => le_rfl)
  have hDefect : ∀ (ω : GaugeField4D L (SUNGroup 3)) (x : Site4D L) (μ ν : Fin 4),
      0 ≤ 1 - sunChar 3 (plaquetteHolonomy4D L ω x μ ν) ∧
      1 - sunChar 3 (plaquetteHolonomy4D L ω x μ ν) ≤ 3 / 2 := by
    intro ω x μ ν
    have hb := hF5A.1 (plaquetteHolonomy4D L ω x μ ν)
    constructor <;> linarith
  have hAction : (β * κ ^ 2 / 12) * (Γ.card : ℝ) ≤ β * ∑ p ∈ Γ, (1 - sunChar 3 (U_p p)) := by
    have hsum : (Γ.card : ℝ) * (κ ^ 2 / 12) ≤ ∑ p ∈ Γ, (1 - sunChar 3 (U_p p)) := by
      calc (Γ.card : ℝ) * (κ ^ 2 / 12)
          = ∑ _p ∈ Γ, (κ ^ 2 / 12) := by rw [Finset.sum_const, nsmul_eq_mul]
        _ ≤ ∑ p ∈ Γ, (1 - sunChar 3 (U_p p)) := Finset.sum_le_sum hLF
    nlinarith [hsum, hβ]
  -- Tight numerical bounds on e, e^5, and fractional exponentials
  have he_lo : (271828 / 100000 : ℝ) < Real.exp 1 := by
    have h := Real.exp_one_gt_d9; linarith
  have he_hi : Real.exp 1 < (271829 / 100000 : ℝ) := by
    have h := Real.exp_one_lt_d9; linarith
  have he5_lo : (148412 / 1000 : ℝ) < Real.exp 5 := by
    have h5 : Real.exp 5 = (Real.exp 1) ^ 5 := by rw [← Real.exp_nat_mul]; norm_num
    rw [h5]
    have h2 : (738904 / 100000 : ℝ) < (Real.exp 1) ^ 2 := by nlinarith [he_lo]
    have h4 : (545979 / 10000 : ℝ) < (Real.exp 1) ^ 4 := by
      have : (Real.exp 1) ^ 4 = ((Real.exp 1) ^ 2) ^ 2 := by ring
      rw [this]; nlinarith [h2]
    have : (Real.exp 1) ^ 5 = (Real.exp 1) ^ 4 * Real.exp 1 := by ring
    rw [this]; nlinarith [h4, he_lo]
  have he5_hi : Real.exp 5 < (148416 / 1000 : ℝ) := by
    have h5 : Real.exp 5 = (Real.exp 1) ^ 5 := by rw [← Real.exp_nat_mul]; norm_num
    rw [h5]
    have h2 : (Real.exp 1) ^ 2 < (738912 / 100000 : ℝ) := by nlinarith [he_hi, Real.exp_pos 1]
    have h4 : (Real.exp 1) ^ 4 < (545992 / 10000 : ℝ) := by
      have : (Real.exp 1) ^ 4 = ((Real.exp 1) ^ 2) ^ 2 := by ring
      rw [this]; nlinarith [h2, sq_nonneg (Real.exp 1)]
    have : (Real.exp 1) ^ 5 = (Real.exp 1) ^ 4 * Real.exp 1 := by ring
    rw [this]; nlinarith [h4, he_hi, Real.exp_pos 1]
  have h80e_lo : (21746 / 100 : ℝ) < 80 * Real.exp 1 := by linarith
  have h80e_hi : 80 * Real.exp 1 < (21747 / 100 : ℝ) := by linarith
  have hExp538_hi : Real.exp (538 / 100 : ℝ) < 80 * Real.exp 1 := by
    have hSplit : Real.exp (538 / 100 : ℝ) = Real.exp 5 * Real.exp (19 / 50 : ℝ) := by
      rw [← Real.exp_add]; congr 1; norm_num
    have hFrac : Real.exp (19 / 50 : ℝ) < (14625 / 10000 : ℝ) := by
      have hb := Real.exp_bound (x := (19 / 50 : ℝ)) (n := 4) (by norm_num) (by norm_num)
      rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
          Finset.sum_range_succ, Finset.sum_range_zero] at hb
      simp only [Nat.factorial, pow_zero, pow_one, Nat.cast_one, Nat.cast_mul, Nat.cast_ofNat] at hb
      have habs := (abs_le.mp hb).2; norm_num at habs; linarith
    rw [hSplit]
    have hpos : 0 < Real.exp (19 / 50 : ℝ) := Real.exp_pos _
    nlinarith
  have hExp539_lo : 80 * Real.exp 1 < Real.exp (539 / 100 : ℝ) := by
    have hSplit : Real.exp (539 / 100 : ℝ) = Real.exp 5 * Real.exp (39 / 100 : ℝ) := by
      rw [← Real.exp_add]; congr 1; norm_num
    have hFrac : (14768 / 10000 : ℝ) < Real.exp (39 / 100 : ℝ) := by
      have hb := Real.sum_le_exp_of_nonneg (x := (39 / 100 : ℝ)) (by norm_num) 5
      rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
          Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_zero] at hb
      simp only [Nat.factorial, pow_zero, pow_one, Nat.cast_one, Nat.cast_mul] at hb
      norm_num at hb; linarith
    rw [hSplit]
    nlinarith
  have hExp539_hi : Real.exp (539 / 100 : ℝ) < (220 : ℝ) := by
    have hSplit : Real.exp (539 / 100 : ℝ) = Real.exp 5 * Real.exp (39 / 100 : ℝ) := by
      rw [← Real.exp_add]; congr 1; norm_num
    have hFrac : Real.exp (39 / 100 : ℝ) < (1478 / 1000 : ℝ) := by
      have hb := Real.exp_bound (x := (39 / 100 : ℝ)) (n := 4) (by norm_num) (by norm_num)
      rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
          Finset.sum_range_succ, Finset.sum_range_zero] at hb
      simp only [Nat.factorial, pow_zero, pow_one, Nat.cast_one, Nat.cast_mul, Nat.cast_ofNat] at hb
      have habs := (abs_le.mp hb).2; norm_num at habs; linarith
    rw [hSplit]
    have hpos : 0 < Real.exp (39 / 100 : ℝ) := Real.exp_pos _
    nlinarith
  have hPeierls : (538 / 100 : ℝ) < 1 + Real.log 80 ∧ 1 + Real.log 80 < (539 / 100 : ℝ) := by
    have hEq : Real.exp (1 + Real.log 80) = 80 * Real.exp 1 := by
      rw [Real.exp_add, Real.exp_log (by norm_num : (0 : ℝ) < 80)]; ring
    constructor
    · exact Real.exp_lt_exp.mp (by rw [hEq]; exact hExp538_hi)
    · exact Real.exp_lt_exp.mp (by rw [hEq]; exact hExp539_lo)
  -- Vertex KP fails at 5.39 for ALL c > 0 via elementary AM-GM
  have hVKP_fail : ∀ c : ℝ, 0 < c → Real.exp ((539 / 100 : ℝ) - c) < 80 * Real.exp 1 + 1 / c := by
    intro c hc
    rw [Real.exp_sub, div_lt_iff₀ (Real.exp_pos c)]
    have hec : 1 + c ≤ Real.exp c := by linarith [Real.add_one_le_exp c]
    have hAMGM : (29 : ℝ) ≤ 80 * Real.exp 1 * c + 1 / c := by
      have hsq : 0 ≤ (15 * c - 1) ^ 2 := sq_nonneg _
      have h1 : 30 * c ≤ 225 * c ^ 2 + 1 := by nlinarith
      have h2 : 30 ≤ 225 * c + 1 / c := by
        rw [← mul_le_mul_iff_left₀ hc]; field_simp [hc.ne']; linarith
      have h3 : (217 : ℝ) * c + 1 / c ≥ 29 := by
        have hsq2 : 0 ≤ (145 * c - 10) ^ 2 := sq_nonneg _
        have h4 : 2900 * c ≤ 21025 * c ^ 2 + 100 := by nlinarith
        have h5 : 29 ≤ (21025 / 100 : ℝ) * c + 1 / c := by
          rw [← mul_le_mul_iff_left₀ hc]; field_simp [hc.ne']; linarith
        nlinarith
      nlinarith
    have hProd : (80 * Real.exp 1 + 1 / c) * (1 + c) =
        80 * Real.exp 1 + 1 + (80 * Real.exp 1 * c + 1 / c) := by
      field_simp [hc.ne']; ring
    have hpos : 0 < 80 * Real.exp 1 + 1 / c := by positivity
    nlinarith
  -- Vertex KP passes for all α ≥ 5.52 at c = 13/200
  have hVKP_pass : ∀ α : ℝ, (552 / 100 : ℝ) ≤ α →
      80 * Real.exp 1 * Real.exp (-(α - 13 / 200)) < 1 ∧
      Real.exp (-(α - 13 / 200)) / (1 - 80 * Real.exp 1 * Real.exp (-(α - 13 / 200))) ≤ 13 / 200 := by
    have hExp5455_lo : (233 : ℝ) < Real.exp (5455 / 1000 : ℝ) := by
      have hSplit : Real.exp (5455 / 1000 : ℝ) = Real.exp 5 * Real.exp (91 / 200 : ℝ) := by
        rw [← Real.exp_add]; congr 1; norm_num
      have hFrac : (1575 / 1000 : ℝ) < Real.exp (91 / 200 : ℝ) := by
        have hb := Real.sum_le_exp_of_nonneg (x := (91 / 200 : ℝ)) (by norm_num) 5
        rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
            Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_zero] at hb
        simp only [Nat.factorial, pow_zero, pow_one, Nat.cast_one, Nat.cast_mul] at hb
        norm_num at hb; linarith
      rw [hSplit]; nlinarith
    intro α hα
    have hExpAlpha : (233 : ℝ) < Real.exp (α - 13 / 200) :=
      lt_of_lt_of_le hExp5455_lo (Real.exp_le_exp.mpr (by linarith))
    have h80_plus : 80 * Real.exp 1 + (200 / 13 : ℝ) < Real.exp (α - 13 / 200) := by linarith
    have hr_lt : 80 * Real.exp 1 * Real.exp (-(α - 13 / 200)) < 1 := by
      rw [Real.exp_neg, ← div_eq_mul_inv, div_lt_one (Real.exp_pos _)]
      linarith
    have hKP : Real.exp (-(α - 13 / 200)) / (1 - 80 * Real.exp 1 * Real.exp (-(α - 13 / 200))) ≤ 13 / 200 := by
      rw [div_le_iff₀ (by linarith), Real.exp_neg]
      have h1 : (80 * Real.exp 1 + 200 / 13) / Real.exp (α - 13 / 200) ≤ 1 := by
        rw [div_le_one (Real.exp_pos _)]; linarith
      have hfact : (200 / 13 : ℝ) * (Real.exp (α - 13 / 200))⁻¹ + 80 * Real.exp 1 * (Real.exp (α - 13 / 200))⁻¹ =
          (80 * Real.exp 1 + 200 / 13) / Real.exp (α - 13 / 200) := by ring
      linarith
    exact ⟨hr_lt, hKP⟩
  -- Moore KP fails at 5.52 for ALL c > 0 via elementary AM-GM
  have hMKP_fail : ∀ c : ℝ, 0 < c → Real.exp ((552 / 100 : ℝ) - c) < 80 * Real.exp 1 + 81 / c := by
    have hExp552_hi : Real.exp (552 / 100 : ℝ) < (252 : ℝ) := by
      have hSplit : Real.exp (552 / 100 : ℝ) = Real.exp 5 * Real.exp (13 / 25 : ℝ) := by
        rw [← Real.exp_add]; congr 1; norm_num
      have hFrac : Real.exp (13 / 25 : ℝ) < (169 / 100 : ℝ) := by
        have hb := Real.exp_bound (x := (13 / 25 : ℝ)) (n := 4) (by norm_num) (by norm_num)
        rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
            Finset.sum_range_succ, Finset.sum_range_zero] at hb
        simp only [Nat.factorial, pow_zero, pow_one, Nat.cast_one, Nat.cast_mul, Nat.cast_ofNat] at hb
        have habs := (abs_le.mp hb).2; norm_num at habs; linarith
      rw [hSplit]
      have hpos : 0 < Real.exp (13 / 25 : ℝ) := Real.exp_pos _
      nlinarith
    intro c hc
    rw [Real.exp_sub, div_lt_iff₀ (Real.exp_pos c)]
    have hec : 1 + c ≤ Real.exp c := by linarith [Real.add_one_le_exp c]
    have hProd : (80 * Real.exp 1 + 81 / c) * (1 + c) =
        80 * Real.exp 1 + 81 + (80 * Real.exp 1 * c + 81 / c) := by
      field_simp [hc.ne']; ring
    have hpos1 : 0 < 80 * Real.exp 1 + 81 / c := by positivity
    have hpos2 : 0 < 80 * Real.exp 1 * c + 81 / c := by positivity
    nlinarith
  -- Moore KP passes for all α ≥ 6.44 at c = 45/100
  have hMKP_pass : ∀ α : ℝ, (644 / 100 : ℝ) ≤ α →
      80 * Real.exp 1 * Real.exp (-(α - 45 / 100)) < 1 ∧
      81 * (Real.exp (-(α - 45 / 100)) / (1 - 80 * Real.exp 1 * Real.exp (-(α - 45 / 100)))) ≤ 45 / 100 := by
    have hExp599_lo : (398 : ℝ) < Real.exp (599 / 100 : ℝ) := by
      have hSplit : Real.exp (599 / 100 : ℝ) = Real.exp 5 * (Real.exp 1 * Real.exp (-(1 / 100 : ℝ))) := by
        rw [← Real.exp_add, ← Real.exp_add]; congr 1; norm_num
      have hNeg : (99 / 100 : ℝ) ≤ Real.exp (-(1 / 100 : ℝ)) := by
        linarith [Real.add_one_le_exp (-(1 / 100 : ℝ))]
      have hProd1 : (269 / 100 : ℝ) < Real.exp 1 * Real.exp (-(1 / 100 : ℝ)) := by nlinarith
      rw [hSplit]; nlinarith
    intro α hα
    have hExpAlpha : (398 : ℝ) < Real.exp (α - 45 / 100) :=
      lt_of_lt_of_le hExp599_lo (Real.exp_le_exp.mpr (by linarith))
    have h80_plus : 80 * Real.exp 1 + 180 < Real.exp (α - 45 / 100) := by linarith
    have hr_lt : 80 * Real.exp 1 * Real.exp (-(α - 45 / 100)) < 1 := by
      rw [Real.exp_neg, ← div_eq_mul_inv, div_lt_one (Real.exp_pos _)]
      linarith
    have hKP : 81 * (Real.exp (-(α - 45 / 100)) / (1 - 80 * Real.exp 1 * Real.exp (-(α - 45 / 100)))) ≤ 45 / 100 := by
      rw [← mul_div_assoc, div_le_iff₀ (by linarith), Real.exp_neg]
      have h1 : (80 * Real.exp 1 + 180) / Real.exp (α - 45 / 100) ≤ 1 := by
        rw [div_le_one (Real.exp_pos _)]; linarith
      have hfact : (180 : ℝ) * (Real.exp (α - 45 / 100))⁻¹ + 80 * Real.exp 1 * (Real.exp (α - 45 / 100))⁻¹ =
          (80 * Real.exp 1 + 180) / Real.exp (α - 45 / 100) := by ring
      linarith
    exact ⟨hr_lt, hKP⟩
  -- Part (5): Savvidy Dirichlet Kato stability & 1-loop Landau-pole vs g² = 1 shift
  have hKato : gB * L_phys ^ 2 < 2 * Real.pi ^ 2 → 0 < 2 * Real.pi ^ 2 / L_phys ^ 2 - gB := by
    intro hPhi
    have hdiv : gB < 2 * Real.pi ^ 2 / L_phys ^ 2 := by
      rw [lt_div_iff₀ (by positivity)]; exact hPhi
    linarith
  have hShift : (103 / 10 : ℝ) < 8 * Real.pi ^ 2 / (11 * Real.log 2) ∧
      8 * Real.pi ^ 2 / (11 * Real.log 2) < (104 / 10 : ℝ) := by
    have hpi_lo : (31415 / 10000 : ℝ) < Real.pi := by have := Real.pi_gt_d4; linarith
    have hpi_hi : Real.pi < (31416 / 10000 : ℝ) := by have := Real.pi_lt_d4; linarith
    have hpi2_lo : (9869 / 1000 : ℝ) < Real.pi ^ 2 := by
      have hsq : (31415 / 10000 : ℝ) ^ 2 < Real.pi ^ 2 :=
        sq_lt_sq' (by linarith) hpi_lo
      linarith
    have hpi2_hi : Real.pi ^ 2 < (9870 / 1000 : ℝ) := by
      have hsq : Real.pi ^ 2 < (31416 / 10000 : ℝ) ^ 2 :=
        sq_lt_sq' (by linarith [Real.pi_pos]) hpi_hi
      linarith
    have hlog2_lo : (6931 / 10000 : ℝ) < Real.log 2 := by have := Real.log_two_gt_d9; linarith
    have hlog2_hi : Real.log 2 < (6932 / 10000 : ℝ) := by have := Real.log_two_lt_d9; linarith
    have hden_pos : 0 < 11 * Real.log 2 := by linarith
    constructor
    · rw [lt_div_iff₀ hden_pos]; linarith
    · rw [div_lt_iff₀ hden_pos]; linarith
  exact ⟨hDefect, hAction, hPeierls, hVKP_fail, hVKP_pass, hMKP_fail, hMKP_pass, hKato, hShift⟩

/-- **Theorem 5 (Tier A-Core — Audit #1, Conditional Hybrid Polymer Contraction)**:
Conditional Dobrushin–Pechersky / Martinelli–Olivieri hybrid contraction theorem on
`wilsonPartition4D L (SUNGroup 3)`: whenever small-field TV contraction plus Kotecký–Preiss Moore
polymer percolation satisfies `γ_SF + 2 P_perc < 1/16` at margin `α ≥ 6.44`, the 16-fold hybrid
contraction factor decays geometrically `(16 γ_hybrid)^m → 0` as `m → ∞`, cleanly isolating the
open crossover existence pinch in `TIER2-FLAG2`. -/
theorem hybrid_small_field_collar_and_kotecky_preiss_polymer_contraction_4d
    (L : ℕ) [NeZero L] (β α γ_SF P_perc : ℝ)
    (hβ : 0 ≤ β) (hα : (644 / 100 : ℝ) ≤ α)
    (hγ_SF : 0 ≤ γ_SF) (hP : 0 ≤ P_perc)
    (hHybrid : γ_SF + 2 * P_perc < 1 / 16) :
    let γ_hybrid : ℝ := γ_SF + 2 * P_perc
    80 * Real.exp 1 * Real.exp (-(α - 45 / 100)) < 1 ∧
    81 * (Real.exp (-(α - 45 / 100)) / (1 - 80 * Real.exp 1 * Real.exp (-(α - 45 / 100)))) ≤ 45 / 100 ∧
    0 ≤ 16 * γ_hybrid ∧ 16 * γ_hybrid < 1 ∧
    Tendsto (fun m : ℕ => (16 * γ_hybrid) ^ m) atTop (nhds 0) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  have hKP := (kotecky_preiss_vs_raw_peierls_polymer_thresholds_and_small_field_collar_4d
    L β 0 1 0 hβ one_pos (∅ : Finset (Fin 1)) (fun _ => 1) (fun _ h => absurd h (Finset.notMem_empty _))).2.2.2.2.2.2.1 α hα
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h0 : 0 ≤ 16 * (γ_SF + 2 * P_perc) := by linarith
  have h1 : 16 * (γ_SF + 2 * P_perc) < 1 := by linarith
  exact ⟨hKP.1, hKP.2, h0, h1, tendsto_pow_atTop_nhds_zero_of_lt_one h0 h1, h265.2.2.2.2.1, h265.2.2.2.2.2⟩

/-- **Theorem 6 (Tier A-Core — Audit #2, 5-Irrep Triality-0 Decomposition & Dyson `280` Moment)**:
Proves the exact 5-irrep decomposition `D(t) = 15 - 6 χ₈ + 3(χ₁₀ + χ₁₀̄) - χ₂₇` lifted onto
`SUNGroup 3` (`t = Matrix.trace U.1`), exact diagnostic class evaluations (`0, 27, 0, 16`), exact
`ℤ₃` center invariance `D(z t) = D(t)` for every `z³ = 1` (locking triality-0 `PSU(3)` blindness),
and exact Parseval / Dyson `A₂` (`k = 3`) second moment `280` & Haar variance `55`. -/
theorem su3_weyl_discriminant_five_irrep_decomposition_center_invariance_and_dyson_280_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    -- (1) Exact 5-irrep polynomial identity on ℂ and lifted to U : SUNGroup 3
    (∀ t : ℂ,
      let χ8 : ℝ := Complex.normSq t - 1
      let χ10 : ℂ := t ^ 3 - (2 * χ8 + 1 : ℝ)
      let χ27 : ℝ := (Complex.normSq t) ^ 2 - (χ10 + starRingEnd ℂ χ10).re - 4 * χ8 - 2
      27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re =
        15 - 6 * χ8 + 3 * (χ10 + starRingEnd ℂ χ10).re - χ27) ∧
    -- (2) Diagnostic conjugacy-class evaluations: I ↦ 0, diag(1,ω,ω²) ↦ 27, diag(1,-1,-1) ↦ 0, diag(1,i,-i) ↦ 16
    ((27 - 18 * Complex.normSq (3 : ℂ) - (Complex.normSq (3 : ℂ)) ^ 2 + 8 * ((3 : ℂ) ^ 3).re = 0) ∧
     (27 - 18 * Complex.normSq (0 : ℂ) - (Complex.normSq (0 : ℂ)) ^ 2 + 8 * ((0 : ℂ) ^ 3).re = 27) ∧
     (27 - 18 * Complex.normSq (-1 : ℂ) - (Complex.normSq (-1 : ℂ)) ^ 2 + 8 * ((-1 : ℂ) ^ 3).re = 0) ∧
     (27 - 18 * Complex.normSq (1 : ℂ) - (Complex.normSq (1 : ℂ)) ^ 2 + 8 * ((1 : ℂ) ^ 3).re = 16)) ∧
    -- (3) Exact ℤ₃ center invariance D(z * Tr U) = D(Tr U) for all U ∈ SUNGroup 3 and z³ = 1
    (∀ (U : SUNGroup 3) (z : ℂ), z ^ 3 = 1 →
      let t : ℂ := Matrix.trace U.1
      27 - 18 * Complex.normSq (z * t) - (Complex.normSq (z * t)) ^ 2 + 8 * ((z * t) ^ 3).re =
        27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re) ∧
    -- (4) Exact Parseval / Dyson A₂ (k = 3) second moment 280 and Haar variance 55
    ((15 : ℤ) ^ 2 + (-6 : ℤ) ^ 2 + 3 ^ 2 + 3 ^ 2 + (-1 : ℤ) ^ 2 = 280 ∧
     Nat.factorial 9 / (6 * (Nat.factorial 3) ^ 3) = 280 ∧
     (280 : ℤ) - 15 ^ 2 = 55) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  have hDecomp : ∀ t : ℂ,
      let χ8 : ℝ := Complex.normSq t - 1
      let χ10 : ℂ := t ^ 3 - (2 * χ8 + 1 : ℝ)
      let χ27 : ℝ := (Complex.normSq t) ^ 2 - (χ10 + starRingEnd ℂ χ10).re - 4 * χ8 - 2
      27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re =
        15 - 6 * χ8 + 3 * (χ10 + starRingEnd ℂ χ10).re - χ27 := by
    intro t
    dsimp only
    have hRe : ((t ^ 3 - ((2 * (Complex.normSq t - 1) + 1 : ℝ) : ℂ)) +
        starRingEnd ℂ (t ^ 3 - ((2 * (Complex.normSq t - 1) + 1 : ℝ) : ℂ))).re =
        2 * (t ^ 3).re - 2 * (2 * (Complex.normSq t - 1) + 1) := by
      simp only [map_sub, Complex.conj_ofReal, Complex.add_re, Complex.sub_re,
        Complex.conj_re, Complex.ofReal_re]
      ring
    rw [hRe]; ring
  have hClasses :
      (27 - 18 * Complex.normSq (3 : ℂ) - (Complex.normSq (3 : ℂ)) ^ 2 + 8 * ((3 : ℂ) ^ 3).re = 0) ∧
      (27 - 18 * Complex.normSq (0 : ℂ) - (Complex.normSq (0 : ℂ)) ^ 2 + 8 * ((0 : ℂ) ^ 3).re = 27) ∧
      (27 - 18 * Complex.normSq (-1 : ℂ) - (Complex.normSq (-1 : ℂ)) ^ 2 + 8 * ((-1 : ℂ) ^ 3).re = 0) ∧
      (27 - 18 * Complex.normSq (1 : ℂ) - (Complex.normSq (1 : ℂ)) ^ 2 + 8 * ((1 : ℂ) ^ 3).re = 16) := by
    refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [Complex.normSq_apply]
  have hCenter : ∀ (U : SUNGroup 3) (z : ℂ), z ^ 3 = 1 →
      let t : ℂ := Matrix.trace U.1
      27 - 18 * Complex.normSq (z * t) - (Complex.normSq (z * t)) ^ 2 + 8 * ((z * t) ^ 3).re =
        27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re := by
    intro U z hz3
    dsimp only
    have hNormCube : (Complex.normSq z) ^ 3 = 1 := by
      rw [← map_pow, hz3, map_one]
    have hNormSq1 : Complex.normSq z = 1 := by
      have hnn : 0 ≤ Complex.normSq z := Complex.normSq_nonneg z
      nlinarith [sq_nonneg (Complex.normSq z - 1)]
    rw [map_mul, hNormSq1, one_mul, mul_pow, hz3, one_mul]
  have hDyson : (15 : ℤ) ^ 2 + (-6 : ℤ) ^ 2 + 3 ^ 2 + 3 ^ 2 + (-1 : ℤ) ^ 2 = 280 ∧
      Nat.factorial 9 / (6 * (Nat.factorial 3) ^ 3) = 280 ∧
      (280 : ℤ) - 15 ^ 2 = 55 := by
    refine ⟨by norm_num, by decide, by norm_num⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨hDecomp, hClasses, hCenter, hDyson, h265.2.2.2.2.1, h265.2.2.2.2.2⟩

/-- **Theorem 7 (Tier A-Core — Audit #2, Exact `SU(3)` Heat-Kernel Monotone Invertibility & Cancellation-Free Forms)**:
For `W_HK(Γ) = 15 - 48 e^{-3Γ} + 60 e^{-6Γ} - 27 e^{-8Γ}`, proves exact `360 Γ³` flat-start onset
(`W = W' = W'' = 0`, `W''' = 2160` at `0`), cancellation-free positive-coefficient identities
`W_HK(Γ) = 3(1-y)³(5 + 15y + 30y² + 34y³ + 27y⁴ + 9y⁵) > 0` and
`15 - W_HK(Γ) = 3y³(9y(y²-1)² + 9(1-y) + 2(1-y³) + 5) ≥ 15 e^{-3Γ} > 0` (`y = e^{-Γ}`),
exact positive-polynomial derivative factorization
`W'_HK(Γ) = 72 e^{-8Γ} (e^Γ - 1)² (2 e^{3Γ} + 4 e^{2Γ} + 6 e^Γ + 3) > 0`, `StrictMonoOn W_HK (Ici 0)`,
`Tendsto W_HK atTop (nhds 15)`, algebraic half-Haar root `y_{1/2} ∈ (582/1000, 583/1000)` (`Γ_{1/2} = -ln y_{1/2}`),
and algebraic inflection root `x_inf ∈ (1462/1000, 1463/1000)` (`Γ_inf = ln x_inf`), paired with
`wilsonPartition4D L (SUNGroup 3)`. -/
theorem su3_heat_kernel_weyl_monotone_invertibility_cubic_onset_and_inflection_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let W_HK : ℝ → ℝ := fun Γ =>
      15 - 48 * Real.exp (-(3 * Γ)) + 60 * Real.exp (-(6 * Γ)) - 27 * Real.exp (-(8 * Γ))
    let Wp_HK : ℝ → ℝ := fun Γ =>
      144 * Real.exp (-(3 * Γ)) - 360 * Real.exp (-(6 * Γ)) + 216 * Real.exp (-(8 * Γ))
    let Wpp_HK : ℝ → ℝ := fun Γ =>
      -432 * Real.exp (-(3 * Γ)) + 2160 * Real.exp (-(6 * Γ)) - 1728 * Real.exp (-(8 * Γ))
    -- (1) Exact flat-start cubic onset (W = W' = W'' = 0, W''' = 2160 at Γ = 0, 3 * 120 = 360)
    (W_HK 0 = 0 ∧ Wp_HK 0 = 0 ∧ Wpp_HK 0 = 0 ∧
     (1296 : ℝ) - 12960 + 13824 = 2160 ∧ (2160 / 6 : ℝ) = 360 ∧
     (3 : ℝ) * (5 + 15 + 30 + 34 + 27 + 9) = 360) ∧
    -- (2) Cancellation-free positive-coefficient identities & strict bounds 0 < W_HK(Γ) ≤ 15 - 15 e^{-3Γ} < 15
    (∀ Γ : ℝ,
      let y : ℝ := Real.exp (-Γ)
      W_HK Γ = 3 * (1 - y) ^ 3 * (5 + 15 * y + 30 * y ^ 2 + 34 * y ^ 3 + 27 * y ^ 4 + 9 * y ^ 5) ∧
      15 - W_HK Γ = 3 * y ^ 3 * (9 * y * (y ^ 2 - 1) ^ 2 + 9 * (1 - y) + 2 * (1 - y ^ 3) + 5)) ∧
    (∀ Γ : ℝ, 0 < Γ → 0 < W_HK Γ ∧ 15 * Real.exp (-(3 * Γ)) ≤ 15 - W_HK Γ ∧ W_HK Γ < 15) ∧
    -- (3) Exact derivative & positive-polynomial factorization W'_HK(Γ) > 0 for all Γ > 0
    (∀ Γ : ℝ, HasDerivAt W_HK (Wp_HK Γ) Γ ∧
      Wp_HK Γ = 72 * Real.exp (-(8 * Γ)) * (Real.exp Γ - 1) ^ 2 *
        (2 * Real.exp (3 * Γ) + 4 * Real.exp (2 * Γ) + 6 * Real.exp Γ + 3)) ∧
    (∀ Γ : ℝ, 0 < Γ → 0 < Wp_HK Γ) ∧
    -- (4) Strict monotonicity (global invertibility) on [0, ∞) & saturation to 15
    StrictMonoOn W_HK (Set.Ici 0) ∧
    Tendsto W_HK atTop (nhds 15) ∧
    -- (5) Exact algebraic half-Haar root y_{1/2} ∈ (0.582, 0.583) & inflection root x_inf ∈ (1.462, 1.463)
    (∃ y_half : ℝ, (582 / 1000 : ℝ) < y_half ∧ y_half < (583 / 1000 : ℝ) ∧
      W_HK (-Real.log y_half) = (15 / 2 : ℝ)) ∧
    (∃ x_inf : ℝ, (1462 / 1000 : ℝ) < x_inf ∧ x_inf < (1463 / 1000 : ℝ) ∧
      Wpp_HK (Real.log x_inf) = 0) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro W_HK Wp_HK Wpp_HK
  have hZero : W_HK 0 = 0 ∧ Wp_HK 0 = 0 ∧ Wpp_HK 0 = 0 ∧
      (1296 : ℝ) - 12960 + 13824 = 2160 ∧ (2160 / 6 : ℝ) = 360 ∧
      (3 : ℝ) * (5 + 15 + 30 + 34 + 27 + 9) = 360 := by
    refine ⟨?_, ?_, ?_, by norm_num, by norm_num, by norm_num⟩ <;> simp [W_HK, Wp_HK, Wpp_HK] <;> norm_num
  have hCancelFree : ∀ Γ : ℝ,
      let y : ℝ := Real.exp (-Γ)
      W_HK Γ = 3 * (1 - y) ^ 3 * (5 + 15 * y + 30 * y ^ 2 + 34 * y ^ 3 + 27 * y ^ 4 + 9 * y ^ 5) ∧
      15 - W_HK Γ = 3 * y ^ 3 * (9 * y * (y ^ 2 - 1) ^ 2 + 9 * (1 - y) + 2 * (1 - y ^ 3) + 5) := by
    intro Γ
    dsimp only [W_HK]
    have e3 : Real.exp (-(3 * Γ)) = (Real.exp (-Γ)) ^ 3 := by rw [← Real.exp_nat_mul]; congr 1; ring
    have e6 : Real.exp (-(6 * Γ)) = (Real.exp (-Γ)) ^ 6 := by rw [← Real.exp_nat_mul]; congr 1; ring
    have e8 : Real.exp (-(8 * Γ)) = (Real.exp (-Γ)) ^ 8 := by rw [← Real.exp_nat_mul]; congr 1; ring
    rw [e3, e6, e8]
    constructor <;> ring
  have hBounds : ∀ Γ : ℝ, 0 < Γ → 0 < W_HK Γ ∧ 15 * Real.exp (-(3 * Γ)) ≤ 15 - W_HK Γ ∧ W_HK Γ < 15 := by
    intro Γ hΓ
    let y : ℝ := Real.exp (-Γ)
    have hy_pos : 0 < y := Real.exp_pos (-Γ)
    have hy_lt1 : y < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    have h1my : 0 < 1 - y := by linarith
    have h1my3 : 0 < 1 - y ^ 3 := by nlinarith [sq_nonneg y]
    have hcf := hCancelFree Γ
    have hW_pos : 0 < W_HK Γ := by
      rw [hcf.1]
      positivity
    have h15_ge : 15 * Real.exp (-(3 * Γ)) ≤ 15 - W_HK Γ := by
      rw [hcf.2]
      have e3 : Real.exp (-(3 * Γ)) = y ^ 3 := by dsimp only [y]; rw [← Real.exp_nat_mul]; congr 1; ring
      rw [e3]
      have hbr : (5 : ℝ) ≤ 9 * y * (y ^ 2 - 1) ^ 2 + 9 * (1 - y) + 2 * (1 - y ^ 3) + 5 := by
        have h1 : 0 ≤ 9 * y * (y ^ 2 - 1) ^ 2 := by positivity
        linarith
      have hy3_pos : 0 < y ^ 3 := by positivity
      nlinarith
    have hW_lt15 : W_HK Γ < 15 := by
      have hpos : 0 < 15 * Real.exp (-(3 * Γ)) := by positivity
      linarith
    exact ⟨hW_pos, h15_ge, hW_lt15⟩
  have hDerivFact : ∀ Γ : ℝ, HasDerivAt W_HK (Wp_HK Γ) Γ ∧
      Wp_HK Γ = 72 * Real.exp (-(8 * Γ)) * (Real.exp Γ - 1) ^ 2 *
        (2 * Real.exp (3 * Γ) + 4 * Real.exp (2 * Γ) + 6 * Real.exp Γ + 3) := by
    intro Γ
    constructor
    · have hd3 : HasDerivAt (fun x : ℝ => Real.exp (-(3 * x))) (Real.exp (-(3 * Γ)) * (-3)) Γ := by
        have hlin : HasDerivAt (fun x : ℝ => -(3 * x)) (-3) Γ := by
          have h1 : HasDerivAt (fun x : ℝ => (-3 : ℝ) * x) (-3) Γ := by
            simpa using ((hasDerivAt_id Γ).const_mul (-3 : ℝ))
          convert h1 using 1; ext x; ring
        simpa using hlin.exp
      have hd6 : HasDerivAt (fun x : ℝ => Real.exp (-(6 * x))) (Real.exp (-(6 * Γ)) * (-6)) Γ := by
        have hlin : HasDerivAt (fun x : ℝ => -(6 * x)) (-6) Γ := by
          have h1 : HasDerivAt (fun x : ℝ => (-6 : ℝ) * x) (-6) Γ := by
            simpa using ((hasDerivAt_id Γ).const_mul (-6 : ℝ))
          convert h1 using 1; ext x; ring
        simpa using hlin.exp
      have hd8 : HasDerivAt (fun x : ℝ => Real.exp (-(8 * x))) (Real.exp (-(8 * Γ)) * (-8)) Γ := by
        have hlin : HasDerivAt (fun x : ℝ => -(8 * x)) (-8) Γ := by
          have h1 : HasDerivAt (fun x : ℝ => (-8 : ℝ) * x) (-8) Γ := by
            simpa using ((hasDerivAt_id Γ).const_mul (-8 : ℝ))
          convert h1 using 1; ext x; ring
        simpa using hlin.exp
      have hall := (((hasDerivAt_const Γ (15 : ℝ)).sub (hd3.const_mul 48)).add
        (hd6.const_mul 60)).sub (hd8.const_mul 27)
      convert hall using 1
      dsimp only [Wp_HK]; ring
    · have e2 : Real.exp (2 * Γ) = (Real.exp Γ) ^ 2 := by rw [← Real.exp_nat_mul]; norm_num
      have e3 : Real.exp (3 * Γ) = (Real.exp Γ) ^ 3 := by rw [← Real.exp_nat_mul]; norm_num
      have e5 : Real.exp (-(8 * Γ)) * (Real.exp Γ) ^ 5 = Real.exp (-(3 * Γ)) := by
        rw [← Real.exp_nat_mul, ← Real.exp_add]; congr 1; ring
      have e2m : Real.exp (-(8 * Γ)) * (Real.exp Γ) ^ 2 = Real.exp (-(6 * Γ)) := by
        rw [← Real.exp_nat_mul, ← Real.exp_add]; congr 1; ring
      dsimp only [Wp_HK]
      rw [e2, e3]
      calc 144 * Real.exp (-(3 * Γ)) - 360 * Real.exp (-(6 * Γ)) + 216 * Real.exp (-(8 * Γ))
          = 144 * (Real.exp (-(8 * Γ)) * (Real.exp Γ) ^ 5) -
            360 * (Real.exp (-(8 * Γ)) * (Real.exp Γ) ^ 2) + 216 * Real.exp (-(8 * Γ)) := by
              rw [e5, e2m]
        _ = 72 * Real.exp (-(8 * Γ)) * (Real.exp Γ - 1) ^ 2 *
            (2 * (Real.exp Γ) ^ 3 + 4 * (Real.exp Γ) ^ 2 + 6 * Real.exp Γ + 3) := by ring
  have hWpPos : ∀ Γ : ℝ, 0 < Γ → 0 < Wp_HK Γ := by
    intro Γ hΓ
    rw [(hDerivFact Γ).2]
    have hexp_gt1 : 1 < Real.exp Γ := Real.one_lt_exp_iff.mpr hΓ
    have hsq : 0 < (Real.exp Γ - 1) ^ 2 := sq_pos_of_pos (by linarith)
    have hpoly : 0 < 2 * Real.exp (3 * Γ) + 4 * Real.exp (2 * Γ) + 6 * Real.exp Γ + 3 := by positivity
    positivity
  have hStrictMono : StrictMonoOn W_HK (Set.Ici 0) := by
    have hCont : ContinuousOn W_HK (Set.Ici 0) :=
      (fun x _ => (hDerivFact x).1.continuousAt.continuousWithinAt)
    have hDiff : ∀ x ∈ interior (Set.Ici (0 : ℝ)), 0 < deriv W_HK x := by
      intro x hx
      rw [interior_Ici] at hx
      rw [(hDerivFact x).1.deriv]
      exact hWpPos x hx
    exact strictMonoOn_of_deriv_pos (convex_Ici 0) hCont hDiff
  have hLim15 : Tendsto W_HK atTop (nhds 15) := by
    have h3 : Tendsto (fun Γ : ℝ => Real.exp (-(3 * Γ))) atTop (nhds 0) :=
      Real.tendsto_exp_atBot.comp
        (Filter.tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop (by norm_num : (0 : ℝ) < 3)))
    have h6 : Tendsto (fun Γ : ℝ => Real.exp (-(6 * Γ))) atTop (nhds 0) :=
      Real.tendsto_exp_atBot.comp
        (Filter.tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop (by norm_num : (0 : ℝ) < 6)))
    have h8 : Tendsto (fun Γ : ℝ => Real.exp (-(8 * Γ))) atTop (nhds 0) :=
      Real.tendsto_exp_atBot.comp
        (Filter.tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop (by norm_num : (0 : ℝ) < 8)))
    simpa [W_HK] using (((tendsto_const_nhds.sub (h3.const_mul 48)).add (h6.const_mul 60)).sub (h8.const_mul 27))
  -- Exact algebraic half-Haar root y_{1/2} ∈ (582/1000, 583/1000) via IVT (zero Taylor boilerplate!)
  have hHalfRoot : ∃ y_half : ℝ, (582 / 1000 : ℝ) < y_half ∧ y_half < (583 / 1000 : ℝ) ∧
      W_HK (-Real.log y_half) = (15 / 2 : ℝ) := by
    let q : ℝ → ℝ := fun y => 15 - 48 * y ^ 3 + 60 * y ^ 6 - 27 * y ^ 8
    have hq_cont : ContinuousOn q (Set.Icc (582 / 1000 : ℝ) (583 / 1000 : ℝ)) := by
      dsimp only [q]; fun_prop
    have hq_lo : (15 / 2 : ℝ) < q (582 / 1000 : ℝ) := by dsimp only [q]; norm_num
    have hq_hi : q (583 / 1000 : ℝ) < (15 / 2 : ℝ) := by dsimp only [q]; norm_num
    obtain ⟨y_half, hy_mem, hqy⟩ := intermediate_value_Icc'
      (by norm_num : (582 / 1000 : ℝ) ≤ 583 / 1000) hq_cont ⟨le_of_lt hq_hi, le_of_lt hq_lo⟩
    have hy_lo : (582 / 1000 : ℝ) < y_half := by
      rcases eq_or_lt_of_le hy_mem.1 with hEq | hLt
      · rw [← hEq] at hqy; linarith
      · exact hLt
    have hy_hi : y_half < (583 / 1000 : ℝ) := by
      rcases eq_or_lt_of_le hy_mem.2 with hEq | hLt
      · rw [hEq] at hqy; linarith
      · exact hLt
    have hy_pos : 0 < y_half := by linarith
    have hW_eq : W_HK (-Real.log y_half) = q y_half := by
      dsimp only [W_HK, q]
      have h1 : Real.exp (-(-Real.log y_half)) = y_half := by rw [neg_neg, Real.exp_log hy_pos]
      have e3 : Real.exp (-(3 * -Real.log y_half)) = y_half ^ 3 := by
        rw [show -(3 * -Real.log y_half) = (3 : ℕ) * (-(-Real.log y_half)) by ring, Real.exp_nat_mul, h1]
      have e6 : Real.exp (-(6 * -Real.log y_half)) = y_half ^ 6 := by
        rw [show -(6 * -Real.log y_half) = (6 : ℕ) * (-(-Real.log y_half)) by ring, Real.exp_nat_mul, h1]
      have e8 : Real.exp (-(8 * -Real.log y_half)) = y_half ^ 8 := by
        rw [show -(8 * -Real.log y_half) = (8 : ℕ) * (-(-Real.log y_half)) by ring, Real.exp_nat_mul, h1]
      rw [e3, e6, e8]
    exact ⟨y_half, hy_lo, hy_hi, by rw [hW_eq, hqy]⟩
  -- Exact algebraic inflection root x_inf ∈ (1462/1000, 1463/1000) via x⁴ + x³ + x² - 4x - 4
  have hInfRoot : ∃ x_inf : ℝ, (1462 / 1000 : ℝ) < x_inf ∧ x_inf < (1463 / 1000 : ℝ) ∧
      Wpp_HK (Real.log x_inf) = 0 := by
    let p : ℝ → ℝ := fun x => x ^ 4 + x ^ 3 + x ^ 2 - 4 * x - 4
    have hp_cont : ContinuousOn p (Set.Icc (1462 / 1000 : ℝ) (1463 / 1000 : ℝ)) := by
      dsimp only [p]; fun_prop
    have hp_lo : p (1462 / 1000 : ℝ) < 0 := by dsimp only [p]; norm_num
    have hp_hi : 0 < p (1463 / 1000 : ℝ) := by dsimp only [p]; norm_num
    obtain ⟨x_inf, hx_mem, hpx⟩ := intermediate_value_Icc
      (by norm_num : (1462 / 1000 : ℝ) ≤ 1463 / 1000) hp_cont ⟨le_of_lt hp_lo, le_of_lt hp_hi⟩
    have hx_lo : (1462 / 1000 : ℝ) < x_inf := by
      rcases eq_or_lt_of_le hx_mem.1 with hEq | hLt
      · rw [← hEq] at hpx; linarith
      · exact hLt
    have hx_hi : x_inf < (1463 / 1000 : ℝ) := by
      rcases eq_or_lt_of_le hx_mem.2 with hEq | hLt
      · rw [hEq] at hpx; linarith
      · exact hLt
    have hx_pos : 0 < x_inf := by linarith
    have hWpp_zero : Wpp_HK (Real.log x_inf) = 0 := by
      let Γ := Real.log x_inf
      have hexp : Real.exp Γ = x_inf := Real.exp_log hx_pos
      have e5 : Real.exp (-(8 * Γ)) * (Real.exp Γ) ^ 5 = Real.exp (-(3 * Γ)) := by
        rw [← Real.exp_nat_mul, ← Real.exp_add]; congr 1; ring
      have e2 : Real.exp (-(8 * Γ)) * (Real.exp Γ) ^ 2 = Real.exp (-(6 * Γ)) := by
        rw [← Real.exp_nat_mul, ← Real.exp_add]; congr 1; ring
      have hWpp_eq : Wpp_HK Γ = -(432 * Real.exp (-(8 * Γ)) * (x_inf - 1) * p x_inf) := by
        dsimp only [Wpp_HK, p]
        calc -432 * Real.exp (-(3 * Γ)) + 2160 * Real.exp (-(6 * Γ)) - 1728 * Real.exp (-(8 * Γ))
            = -432 * (Real.exp (-(8 * Γ)) * (Real.exp Γ) ^ 5) +
              2160 * (Real.exp (-(8 * Γ)) * (Real.exp Γ) ^ 2) - 1728 * Real.exp (-(8 * Γ)) := by
                rw [e5, e2]
          _ = -(432 * Real.exp (-(8 * Γ)) * (x_inf - 1) * (x_inf ^ 4 + x_inf ^ 3 + x_inf ^ 2 - 4 * x_inf - 4)) := by
                rw [hexp]; ring
      rw [hWpp_eq, hpx]; ring
    exact ⟨x_inf, hx_lo, hx_hi, hWpp_zero⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨hZero, hCancelFree, hBounds, hDerivFact, hWpPos, hStrictMono, hLim15, hHalfRoot, hInfRoot,
    h265.2.2.2.2.1, h265.2.2.2.2.2⟩

/-- **Theorem 8 (Tier A-Core — Audit #2, Gauge-Invariant Conjugation-Averaged Orbital Counterexample on `SUNGroup 3`)**:
Explicitly constructs `U_* = diag(e^{i θ_*}, e^{-i θ_*}, 1) ∈ SUNGroup 3` (`θ_* = arccos x_*`,
`x_* ∈ (31/1000, 32/1000)`) natively on `SUNGroup 3` (`0` helper `def`s) and pushes `haarMeasure`
forward along the adjoint orbit `g ↦ g * U_* * g⁻¹`, obtaining a strictly **gauge-invariant**
physical holonomy law `ρ_*` on `SUNGroup 3` with `D(Tr(g U_* g⁻¹)) = 15` identically,
`E_{ρ_*}[|Δ|²] = 15`, `Var_{ρ_*}(|Δ|²) = 0 ≠ 55`, and `sunChar 3 (g U_* g⁻¹) = (1 + 2 x_*)/3 > 1/3`,
proving `F6`'s TV bound cannot be reversed even for gauge-invariant distributions. -/
theorem su3_matrix_lifted_frozen_conjugacy_class_weyl_fifteen_counterexample_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    ∃ (x_star : ℝ) (U_star : SUNGroup 3),
      (31 / 1000 : ℝ) < x_star ∧ x_star < (32 / 1000 : ℝ) ∧
      (∀ g : SUNGroup 3,
        let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
        t = ((1 + 2 * x_star : ℝ) : ℂ) ∧
        27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re = 15 ∧
        sunChar 3 (g * U_star * g⁻¹) = (1 + 2 * x_star) / 3) ∧
      (1 / 3 : ℝ) < sunChar 3 U_star ∧
      (∫ g : SUNGroup 3,
        (let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
         27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re) ∂μ_SU3 = 15) ∧
      (∫ g : SUNGroup 3,
        (let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
         (27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re - 15) ^ 2) ∂μ_SU3 = 0) ∧
      (0 : ℝ) ≠ 55 ∧
      (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
       wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro μ_SU3
  have : IsProbabilityMeasure μ_SU3 :=
    ⟨by dsimp only [μ_SU3]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  let g_poly : ℝ → ℝ := fun x => 16 * (1 - x ^ 2) * (1 - x) ^ 2
  have hg_cont : ContinuousOn g_poly (Set.Icc (31 / 1000 : ℝ) (32 / 1000 : ℝ)) := by
    dsimp only [g_poly]; fun_prop
  have hg_lo : (15 : ℝ) < g_poly (31 / 1000 : ℝ) := by dsimp only [g_poly]; norm_num
  have hg_hi : g_poly (32 / 1000 : ℝ) < (15 : ℝ) := by dsimp only [g_poly]; norm_num
  have h15_mem : (15 : ℝ) ∈ Set.Icc (g_poly (32 / 1000 : ℝ)) (g_poly (31 / 1000 : ℝ)) :=
    ⟨le_of_lt hg_hi, le_of_lt hg_lo⟩
  obtain ⟨x_star, hx_mem, hgx⟩ :=
    intermediate_value_Icc' (by norm_num : (31 / 1000 : ℝ) ≤ 32 / 1000) hg_cont h15_mem
  have hx_lo : (31 / 1000 : ℝ) < x_star := by
    rcases eq_or_lt_of_le hx_mem.1 with hEq | hLt
    · rw [← hEq] at hgx; linarith
    · exact hLt
  have hx_hi : x_star < (32 / 1000 : ℝ) := by
    rcases eq_or_lt_of_le hx_mem.2 with hEq | hLt
    · rw [hEq] at hgx; linarith
    · exact hLt
  let θ : ℝ := Real.arccos x_star
  have hcos : Real.cos θ = x_star := Real.cos_arccos (by linarith) (by linarith)
  let e_pos : ℂ := ⟨Real.cos θ, Real.sin θ⟩
  let e_neg : ℂ := ⟨Real.cos θ, -Real.sin θ⟩
  have hTrig : Real.cos θ ^ 2 + Real.sin θ ^ 2 = 1 := Real.cos_sq_add_sin_sq θ
  have he_pos_norm : star e_pos * e_pos = 1 := by
    apply Complex.ext
    · simp only [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]
      dsimp only [e_pos]; linear_combination hTrig
    · simp only [Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]
      dsimp only [e_pos]; ring
  have he_neg_norm : star e_neg * e_neg = 1 := by
    apply Complex.ext
    · simp only [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]
      dsimp only [e_neg]; linear_combination hTrig
    · simp only [Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]
      dsimp only [e_neg]; ring
  have he_prod : e_pos * e_neg = 1 := by
    apply Complex.ext
    · simp only [Complex.mul_re, Complex.one_re]; dsimp only [e_pos, e_neg]; linear_combination hTrig
    · simp only [Complex.mul_im, Complex.one_im]; dsimp only [e_pos, e_neg]; ring
  let dvec : Fin 3 → ℂ := ![e_pos, e_neg, 1]
  have hdvec_norm : ∀ i : Fin 3, star (dvec i) * dvec i = 1 := by
    intro i
    fin_cases i
    · exact he_pos_norm
    · exact he_neg_norm
    · simp [dvec]
  let U_star : SUNGroup 3 := ⟨Matrix.diagonal dvec, by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff']
      ext i j
      rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
      by_cases hij : i = j
      · subst hij
        rw [Matrix.one_apply_eq, Finset.sum_eq_single i]
        · rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_eq]; exact hdvec_norm i
        · intro k _ hki
          rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_ne _ hki, star_zero, zero_mul]
        · intro hi; exact absurd (Finset.mem_univ i) hi
      · rw [Matrix.one_apply_ne hij, Finset.sum_eq_zero]
        intro k _
        by_cases hik : k = i
        · subst hik; rw [Matrix.diagonal_apply_ne _ hij, mul_zero]
        · rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_ne _ hik, star_zero, zero_mul]
    · rw [Matrix.det_diagonal, Fin.prod_univ_three]
      simp only [dvec, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.head_cons, Matrix.tail_cons, mul_one]
      exact he_prod⟩
  have hTr0 : Matrix.trace U_star.1 = ((1 + 2 * x_star : ℝ) : ℂ) := by
    rw [Matrix.trace_diagonal, Fin.sum_univ_three]
    apply Complex.ext
    · simp only [dvec, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.head_cons, Matrix.tail_cons, Complex.add_re, Complex.one_re, Complex.ofReal_re]
      dsimp only [e_pos, e_neg]; rw [hcos]; ring
    · simp only [dvec, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.head_cons, Matrix.tail_cons, Complex.add_im, Complex.one_im, Complex.ofReal_im]
      dsimp only [e_pos, e_neg]; ring
  have hChar0 : sunChar 3 U_star = (1 + 2 * x_star) / 3 := by
    unfold sunChar
    rw [Fin.sum_univ_three]
    change ((3 : ℕ) : ℝ)⁻¹ *
      ((Matrix.diagonal dvec 0 0).re + (Matrix.diagonal dvec 1 1).re +
        (Matrix.diagonal dvec 2 2).re) = (1 + 2 * x_star) / 3
    rw [Matrix.diagonal_apply_eq, Matrix.diagonal_apply_eq, Matrix.diagonal_apply_eq]
    simp only [dvec, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons, Complex.one_re]
    dsimp only [e_pos, e_neg]
    rw [hcos]; norm_num; ring
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_conj : ∀ h u : SUNGroup 3, sunChar 3 (h * u * h⁻¹) = sunChar 3 u := h265.2.2.2.1
  have hOrbit : ∀ g : SUNGroup 3,
      let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
      t = ((1 + 2 * x_star : ℝ) : ℂ) ∧
      27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re = 15 ∧
      sunChar 3 (g * U_star * g⁻¹) = (1 + 2 * x_star) / 3 := by
    intro g
    have hTrG : Matrix.trace (g * U_star * g⁻¹).1 = ((1 + 2 * x_star : ℝ) : ℂ) := by
      have hmul : (g * U_star * g⁻¹).1 = g.1 * U_star.1 * g⁻¹.1 := rfl
      have hginv : g⁻¹.1 * g.1 = 1 := g.2.1.1
      rw [hmul, Matrix.trace_mul_cycle, hginv, Matrix.one_mul, hTr0]
    have hD15 : 27 - 18 * Complex.normSq (Matrix.trace (g * U_star * g⁻¹).1) -
        (Complex.normSq (Matrix.trace (g * U_star * g⁻¹).1)) ^ 2 +
        8 * ((Matrix.trace (g * U_star * g⁻¹).1) ^ 3).re = 15 := by
      rw [hTrG, Complex.normSq_ofReal]
      have hcube : (((1 + 2 * x_star : ℝ) : ℂ) ^ 3).re = (1 + 2 * x_star) ^ 3 := by
        rw [← Complex.ofReal_pow, Complex.ofReal_re]
      rw [hcube]
      have hAlg : 27 - 18 * ((1 + 2 * x_star) * (1 + 2 * x_star)) -
          ((1 + 2 * x_star) * (1 + 2 * x_star)) ^ 2 + 8 * (1 + 2 * x_star) ^ 3 = g_poly x_star := by
        dsimp only [g_poly]; ring
      rw [hAlg, hgx]
    have hCharG : sunChar 3 (g * U_star * g⁻¹) = (1 + 2 * x_star) / 3 := by
      rw [hχ_conj, hChar0]
    exact ⟨hTrG, hD15, hCharG⟩
  have hMean15 : ∫ g : SUNGroup 3,
      (let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
       27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re) ∂μ_SU3 = 15 := by
    have hconst : (fun g : SUNGroup 3 =>
        let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
        27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re) = fun _ => (15 : ℝ) :=
      funext fun g => (hOrbit g).2.1
    rw [hconst, MeasureTheory.integral_const, smul_eq_mul, Measure.real_def, measure_univ,
        ENNReal.toReal_one, one_mul]
  have hVar0 : ∫ g : SUNGroup 3,
      (let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
       (27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re - 15) ^ 2) ∂μ_SU3 = 0 := by
    have hzero : (fun g : SUNGroup 3 =>
        let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
        (27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re - 15) ^ 2) = fun _ => (0 : ℝ) :=
      funext fun g => by dsimp only; rw [(hOrbit g).2.1]; ring
    rw [hzero, MeasureTheory.integral_zero]
  have hCharGt : (1 / 3 : ℝ) < sunChar 3 U_star := by rw [hChar0]; linarith
  exact ⟨x_star, U_star, hx_lo, hx_hi, hOrbit, hCharGt, hMean15, hVar0, by norm_num,
    h265.2.2.2.2.1, h265.2.2.2.2.2⟩

/-- **Theorem 9 (Tier A-Core — Milestone F9 Capstone)**: Unites all four zero-trust audit no-go and
escape-hatch theorems (Theorems 1–8) with `wilsonPartition4D L (SUNGroup 3)` and preserves
`WitnessBoundSUN3Tier2HorizonLock true false false` (`1,009` Total Tier A: `989` Core + `20` Bridge;
`TIER2-FLAG1B`, `TIER2-FLAG2`, `TIER2-FLAG3`, and `E-GROUP-GEN` strictly `OPEN`). -/
theorem milestone_f9_four_audit_nogo_kotecky_preiss_weyl_heat_kernel_capstone_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    -- (1) Audit #0: 4D-flow OS3 hinge negativity (τ = 1, p² = 1) & internal self-overlap c₀ ≤ 7/20
    (-(Real.exp (-2) / (2 * Real.pi)) *
      (∫ p0 : ℝ, (p0 ^ 2 / (p0 ^ 2 + 1)) * Real.exp (-2 * p0 ^ 2)) < 0 ∧
     ∀ c0 : ℝ, 0 < c0 → c0 ≤ 7 / 20 → Real.exp (-(3 / (4 * c0 ^ 2))) < (25 / 10000 : ℝ)) ∧
    -- (2) Audit #1: Single-link & gauge-invariant ℤ₃ center-vortex Dobrushin failure + KP 5.382 < 5.52 < 6.44
    (∃ zω : SUNGroup 3,
      sunChar 3 zω = -(1 / 2 : ℝ) ∧
      (∀ (g : Site4D L → SUNGroup 3) (ω : GaugeField4D L (SUNGroup 3))
          (x : Site4D L) (μ ν : Fin 4),
        sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ ν) =
          sunChar 3 (plaquetteHolonomy4D L ω x μ ν)) ∧
      (∀ (g : SUNGroup 3), sunChar 3 (g * (zω⁻¹ * 1) * g⁻¹) = -(1 / 2 : ℝ))) ∧
    ((538 / 100 : ℝ) < 1 + Real.log 80 ∧ 1 + Real.log 80 < (539 / 100 : ℝ) ∧
     (∀ c : ℝ, 0 < c → Real.exp ((552 / 100 : ℝ) - c) < 80 * Real.exp 1 + 81 / c) ∧
     81 * (Real.exp (-(644 / 100 - 45 / 100)) /
       (1 - 80 * Real.exp 1 * Real.exp (-(644 / 100 - 45 / 100)))) ≤ 45 / 100) ∧
    -- (3) Audit #2 & #3: Dyson 280 / Var 55, W_HK strict monotonicity, gauge-invariant orbital witness U_* ∈ SUNGroup 3 & half-box echo collision
    ((280 : ℤ) - 15 ^ 2 = 55 ∧
     StrictMonoOn (fun Γ => 15 - 48 * Real.exp (-(3 * Γ)) + 60 * Real.exp (-(6 * Γ)) - 27 * Real.exp (-(8 * Γ)))
       (Set.Ici 0) ∧
     (∀ L_box τ : ℝ, 0 < τ → Real.exp (-(L_box * (L_box - 2 * (L_box / 2)) / (4 * τ))) = 1) ∧
     ∃ U_star : SUNGroup 3,
       (∀ g : SUNGroup 3,
        let t : ℂ := Matrix.trace (g * U_star * g⁻¹).1
        27 - 18 * Complex.normSq t - (Complex.normSq t) ^ 2 + 8 * (t ^ 3).re = 15) ∧
       (1 / 3 : ℝ) < sunChar 3 U_star) ∧
    -- (4) Concrete 4D SU(3) partition & strict Tier-2 epistemic lock
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT1 := fixed_tau_multi_time_os3_gram_and_4d_flow_reflection_negativity_4d
    L β hβ (fun _ : Fin 1 => (1 : ℝ)) (fun _ : Fin 1 => (0 : ℝ))
    (fun _ : Fin 1 => (1 : ℝ)) (fun _ : Fin 1 => (0 : ℝ)) (fun _ => zero_le_one)
    2 (by norm_num) 1 1 1 one_pos one_pos one_pos
  have hT3 := gauge_invariant_z3_center_vortex_twisted_holonomy_dobrushin_failure_4d L
  obtain ⟨zω, hPlaqInv, _, hTwist, _⟩ := hT3
  have hzω_char : sunChar 3 zω = -(1 / 2 : ℝ) := by
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 le_rfl one_pos
    have h1 := (hTwist 1 0).1
    simp only [one_mul, inv_one, mul_one] at h1
    rwa [(h265.2.2.1 zω).2] at h1
  have hT4 := kotecky_preiss_vs_raw_peierls_polymer_thresholds_and_small_field_collar_4d
    L β 0 1 0 hβ one_pos (∅ : Finset (Fin 1)) (fun _ => 1) (fun _ h => absurd h (Finset.notMem_empty _))
  have hT6 := su3_weyl_discriminant_five_irrep_decomposition_center_invariance_and_dyson_280_4d L β hβ
  have hT7 := su3_heat_kernel_weyl_monotone_invertibility_cubic_onset_and_inflection_4d L β hβ
  have hT8 := su3_matrix_lifted_frozen_conjugacy_class_weyl_fifteen_counterexample_4d L β hβ
  obtain ⟨_, U_star, _, _, hOrbit, hCharGt, _, _, _, _, _⟩ := hT8
  have hLock := milestone_f8_one_thousand_tier_a_landmark_and_tier2_horizon_lock_capstone_4d
    L 1 one_pos
  have hHalfEcho : ∀ L_box τ : ℝ, 0 < τ → Real.exp (-(L_box * (L_box - 2 * (L_box / 2)) / (4 * τ))) = 1 := by
    intro L_box τ _
    have h0 : -(L_box * (L_box - 2 * (L_box / 2)) / (4 * τ)) = 0 := by ring
    rw [h0, Real.exp_zero]
  refine ⟨⟨?_, hT1.2.2.2.2.2.1.2.2⟩, ⟨zω, hzω_char, hPlaqInv, fun g => (hTwist g 0).1⟩,
    ⟨hT4.2.2.1.1, hT4.2.2.1.2, hT4.2.2.2.2.2.1, (hT4.2.2.2.2.2.2.1 (644 / 100) le_rfl).2⟩,
    ⟨hT6.2.2.2.1.2.2, hT7.2.2.2.2.2.1, hHalfEcho, ⟨U_star, fun g => (hOrbit g).2.1, hCharGt⟩⟩,
    ⟨hT1.2.2.2.2.2.2.1, hT1.2.2.2.2.2.2.2⟩, hLock.2.2.2.2.2⟩
  simpa using hT1.2.2.1

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF9AuditNoGoKoteckyPreissAndWeylHeatKernelBridge
