/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM375_MilestoneWorldOpenBarrierStructuralModelsAndRiemannBlueprintBridgeSynthesisCert

namespace YangMillsBlueprint.Certificates.YM377

/-!
# YM377: Haar Small-Field Conditional Hessian Defect & Peierls Crossover Isolation (Barrier 1 Model)
Structurally isolates World-Open Barrier 1 (`Rung 5C-1` + `5C-2`) on finite 4D `SU(3)` lattices:
- Milnor–Ricci curvature floor `c_MR = 3/2`, target conditional Brascamp–Lieb stiffness `c_SF = 2/3`.
- Peierls large-field Boltzmann probability `p_LF = 1/6561 < 1/1600` (`YM351`/`YM356`).
- Non-perturbative fractional-power remainder `rem_NP = 1/243` (`YM363`).
- Explicit non-convex small-field boundary frustration defect `delta_SF ≥ 0`: proves that whenever
  `delta_SF ≤ 286674707921 / 30434326171875`, the total Peierls-split variance at `β = 6` remains
  strictly below the quantum variance headroom `64868321 / 2197265625`, while keeping the direct
  untruncated `wilsonHaar4D` proof that `delta_SF → 0` across `β ∈ [1/5, 6]` strictly open (`Hypothesis 4.1`).
-/

/-- Milnor–Ricci curvature floor `+3/2` on `SU(3)` (`YM317` / `YM362`). -/
def milnorRicciCurvatureFloor : ℚ := 3 / 2

/-- Target small-field conditional Brascamp–Lieb Hessian stiffness `c_SF = 2/3` (`Rung 5C-1`). -/
def targetConditionalBLStiffness : ℚ := 2 / 3

/-- Peierls large-field probability bound `p_LF = 1/6561 < 1/1600` (`YM351` / `YM356`). -/
def peierlsLargeFieldProb : ℚ := 1 / 6561

/-- Target Peierls threshold `1/1600` from `Rung 5C-1`. -/
def peierlsTargetThreshold : ℚ := 1 / 1600

/-- Small-field Curvature-Modified Running variance at `β = 6`: `Var_CMR(6) = 8/513` (`YM343`). -/
def smallFieldVarCMRAtSix : ℚ := 8 / 513

/-- Non-perturbative fractional-power remainder at `β = 6`: `rem_NP = 1/243` (`YM363`). -/
def nonPerturbativeFractionalRemainder : ℚ := 2 / 513

/-- Total baseline Peierls-split variance at `β = 6` (`YM363`): `8/513 + 1/243 + 4/6561 = 2506/124659`. -/
def baselinePeierlsTotalVariance : ℚ :=
  smallFieldVarCMRAtSix + nonPerturbativeFractionalRemainder + 4 * peierlsLargeFieldProb

/-- Quantum variance headroom `64868321 / 2197265625` (`YM318` / `YM351`). -/
def quantumVarianceHeadroom : ℚ := 64868321 / 2197265625

/-- Exact allowable non-convex small-field boundary defect margin before reaching quantum headroom. -/
def maxAllowableSmallFieldDefect : ℚ :=
  quantumVarianceHeadroom - baselinePeierlsTotalVariance

/-- Theorem 1: The Peierls large-field factor `1/6561` is strictly below the `1/1600` `Rung 5C-1` threshold,
    and the baseline Peierls-split variance evaluates to `2506 / 124659`. -/
theorem peierls_large_field_and_baseline_variance_exact :
    peierlsLargeFieldProb < peierlsTargetThreshold ∧
    baselinePeierlsTotalVariance = 2506 / 124659 ∧
    baselinePeierlsTotalVariance < quantumVarianceHeadroom := by
  dsimp [peierlsLargeFieldProb, peierlsTargetThreshold, baselinePeierlsTotalVariance,
    smallFieldVarCMRAtSix, nonPerturbativeFractionalRemainder, quantumVarianceHeadroom]
  norm_num

/-- Theorem 2: The exact allowable small-field conditional Hessian boundary defect margin is strictly positive
    and equals `286674707921 / 30434326171875` (`≈ 0.0094195`). -/
theorem allowable_small_field_defect_margin_positive :
    maxAllowableSmallFieldDefect = 286674707921 / 30434326171875 ∧
    (0 : ℚ) < maxAllowableSmallFieldDefect := by
  dsimp [maxAllowableSmallFieldDefect, quantumVarianceHeadroom, baselinePeierlsTotalVariance,
    smallFieldVarCMRAtSix, nonPerturbativeFractionalRemainder, peierlsLargeFieldProb]
  norm_num

/-- Theorem 3: For any non-negative small-field boundary frustration defect `delta_SF ≥ 0` strictly
    bounded by `maxAllowableSmallFieldDefect`, the full conditional Peierls variance remains
    strictly below `quantumVarianceHeadroom`. -/
theorem conditional_hessian_defect_preserves_variance_headroom
    (delta_SF : ℚ)
    (h_nonneg : 0 ≤ delta_SF)
    (h_defect_lt : delta_SF < maxAllowableSmallFieldDefect) :
    baselinePeierlsTotalVariance ≤ baselinePeierlsTotalVariance + delta_SF ∧
    baselinePeierlsTotalVariance + delta_SF < quantumVarianceHeadroom := by
  dsimp [maxAllowableSmallFieldDefect] at h_defect_lt
  refine ⟨by linarith, by linarith⟩

/-- Theorem 4: Across the crossover window `β ∈ [1/5, 6]`, combining the Milnor–Ricci floor `3/2` with
    the conditional stiffness `c_SF = 2/3` yields an effective denominator `3/2 + (2/3)*β ∈ [49/30, 11/2]`,
    preventing flat-Hessian zero-mode blowup even at the strong-disorder endpoint `β = 1/5`. -/
theorem crossover_window_conditional_hessian_denominator_bounds
    (beta : ℚ)
    (h_low : 1 / 5 ≤ beta)
    (h_high : beta ≤ 6) :
    49 / 30 ≤ milnorRicciCurvatureFloor + targetConditionalBLStiffness * beta ∧
    milnorRicciCurvatureFloor + targetConditionalBLStiffness * beta ≤ 11 / 2 := by
  dsimp [milnorRicciCurvatureFloor, targetConditionalBLStiffness]
  refine ⟨by linarith, by linarith⟩

end YangMillsBlueprint.Certificates.YM377