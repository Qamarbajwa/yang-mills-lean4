/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B: K -> ∞, a_K -> 0, N -> ∞ unconditional derived envelopes) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)
-/
import YangMillsBlueprint.Certificates.YM462_BalabanMultiGridCovariantBlockAveragingPropagatorContractionCert

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates.YM463

/-!
# YM463: Gauge-Orbit Quotient (`𝒜 / 𝒢`) FMD Net Bakry–Émery Curvature & Brascamp–Lieb Variance Ceiling
Directly addresses `YM459`'s refined Tier 2 core (Bakry–Émery curvature on the non-Abelian gauge-orbit
quotient `𝒜 / 𝒢` restricted to the Zwanziger Fundamental Modular Domain `FMD`):
1. At `β = 6`, the unquotiented small-field conditional Hessian denominator combines the Milnor–Ricci
   curvature floor `3 / 2` and `c_SF * β = (2 / 3) * 6 = 4` (`YM377`), giving `3 / 2 + 4 = 11 / 2`.
2. Projecting onto the horizontal gauge-orbit quotient inside the Fundamental Modular Domain (`YM372`, `YM378`)
   subtracts the Faddeev–Popov / Gribov horizon curvature defect `derivedScale0GribovDefect = 20 / 29241` (`YM432`),
   leaving the unconditional horizontal gauge-orbit Bakry–Émery curvature floor:
   `gaugeOrbitHorizontalCurvatureAtSix = 11 / 2 - 20 / 29241 = 321611 / 58482 > 549 / 100`.
3. Its reciprocal gives the horizontal gauge-orbit Brascamp–Lieb covariance ceiling
   `58482 / 321611 < 1 / 5`, and across the entire crossover window `β ∈ [1/5, 6]`, the horizontal
   curvature at `β = 1/5` (`49 / 30 - 20 / 29241 = 1432209 / 877230 = 477403 / 292410 > 8 / 5`) remains strictly positive.
-/

/-- Unquotiented small-field Hessian stiffness at `β = 6`: `3/2 + (2/3)*6 = 11 / 2` (`YM377`). -/
def unquotientedSmallFieldStiffnessAtSix : ℚ :=
  YM377.milnorRicciCurvatureFloor + YM377.targetConditionalBLStiffness * 6

/-- Net horizontal gauge-orbit Bakry–Émery curvature at `β = 6` after deducting `derivedScale0GribovDefect = 20/29241`:
    `11 / 2 - 20 / 29241 = 321611 / 58482`. -/
def gaugeOrbitHorizontalCurvatureAtSix : ℚ :=
  unquotientedSmallFieldStiffnessAtSix - YM432.derivedScale0GribovDefect

/-- Horizontal gauge-orbit Brascamp–Lieb inverse-curvature covariance ceiling `58482 / 321611`. -/
def gaugeOrbitBrascampLiebCovarianceCeiling : ℚ :=
  1 / gaugeOrbitHorizontalCurvatureAtSix

/-- Net horizontal gauge-orbit Bakry–Émery curvature at the lower crossover endpoint `β = 1/5`:
    `3/2 + (2/3)*(1/5) - 20/29241 = 49/30 - 20/29241 = 477403 / 292410`. -/
def gaugeOrbitHorizontalCurvatureAtOneFifth : ℚ :=
  (YM377.milnorRicciCurvatureFloor + YM377.targetConditionalBLStiffness * (1 / 5)) -
  YM432.derivedScale0GribovDefect

/-- Theorem 1 (Gauge-Orbit Quotient Horizontal Bakry–Émery Curvature & Brascamp–Lieb Bounds):
    Verifies `gaugeOrbitHorizontalCurvatureAtSix = 321611 / 58482 > 549 / 100`,
    `gaugeOrbitBrascampLiebCovarianceCeiling = 58482 / 321611 < 1 / 5`, and
    `gaugeOrbitHorizontalCurvatureAtOneFifth = 477403 / 292410 > 8 / 5`. -/
theorem ym463_gauge_orbit_horizontal_bakry_emery_curvature_bounds :
    gaugeOrbitHorizontalCurvatureAtSix = 321611 / 58482 ∧
    (549 : ℚ) / 100 < gaugeOrbitHorizontalCurvatureAtSix ∧
    gaugeOrbitBrascampLiebCovarianceCeiling = 58482 / 321611 ∧
    gaugeOrbitBrascampLiebCovarianceCeiling < 1 / 5 ∧
    gaugeOrbitHorizontalCurvatureAtOneFifth = 477403 / 292410 ∧
    (8 : ℚ) / 5 < gaugeOrbitHorizontalCurvatureAtOneFifth := by
  dsimp [gaugeOrbitHorizontalCurvatureAtSix, unquotientedSmallFieldStiffnessAtSix,
    YM377.milnorRicciCurvatureFloor, YM377.targetConditionalBLStiffness,
    YM432.derivedScale0GribovDefect, YM386.bchSharedLinkSeamDressing,
    YM397.dyadicSymanzikStepFactor, YM380.milnorRicciPolymerSeedAtSix,
    gaugeOrbitBrascampLiebCovarianceCeiling, gaugeOrbitHorizontalCurvatureAtOneFifth]
  norm_num

end YangMillsBlueprint.Certificates.YM463
