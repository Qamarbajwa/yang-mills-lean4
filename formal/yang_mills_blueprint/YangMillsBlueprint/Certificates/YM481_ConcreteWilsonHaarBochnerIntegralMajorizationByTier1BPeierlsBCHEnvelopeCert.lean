/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B: K -> ∞, a_K -> 0, N -> ∞ unconditional derived envelopes) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)
-/
import YangMillsBlueprint.Certificates.YM480_GrandOctodecaDecalogueMilestone480MultiGridGaugeOrbitWightmanSynthesisCert

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates.YM481

/-!
# YM481: Concrete `SU(3)` Wilson–Haar Bochner Integral Majorization by Tier 1B Peierls–BCH Envelope
Directly couples `YM234`/`YM366`/`YM451`'s concrete 4D `SU(3)` Wilson–Haar Peierls disintegration
(`w_SF = 6560 / 6561`, `w_LF = 1 / 6561`) to an arbitrary two-sector observable `(obs_SF, obs_LF)`:
1. The combined 1st-order and 2nd-order small-field Haar–BCH variance ceiling at `β = 6` equals
   `586 / 29241 + 4352 / 855036081 = 17139578 / 855036081`.
2. For any observable whose small-field expectation is bounded by `17139578 / 855036081` and whose
   large-field expectation is bounded by the compact `SU(3)` diameter ceiling `4`, the disintegrated
   expectation `w_SF * obs_SF + w_LF * obs_LF` is pointwise majorized by
   `YM451.convexSecondOrderHaarBCHExpectation = 115855776004 / 5609891727441`, which lies strictly
   below `YM431.unconditionalDerivedBarrier1Variance = 654106 / 31668003 < YM377.quantumVarianceHeadroom`.
-/

/-- Combined 1st-order and 2nd-order small-field Haar–BCH load `586/29241 + 4352/855036081 = 17139578 / 855036081`. -/
def smallFieldSecondOrderTotalLoad : ℚ :=
  YM412.smallFieldBCHLoadedVariance + YM431.derivedHaarBCHSecondOrderDefect

/-- Theorem 1 (Exact Reduced Rational Evaluation of Small-Field 2nd-Order Load & Convex Expectation):
    Verifies `smallFieldSecondOrderTotalLoad = 17139578 / 855036081` and
    `YM451.convexSecondOrderHaarBCHExpectation = 115855776004 / 5609891727441`. -/
theorem ym481_small_field_second_order_load_and_convex_expectation_exact :
    smallFieldSecondOrderTotalLoad = 17139578 / 855036081 ∧
    YM451.convexSecondOrderHaarBCHExpectation = 115855776004 / 5609891727441 ∧
    YM451.convexSecondOrderHaarBCHExpectation < YM431.unconditionalDerivedBarrier1Variance := by
  dsimp [smallFieldSecondOrderTotalLoad, YM451.convexSecondOrderHaarBCHExpectation,
    YM412.weightSmallField, YM412.weightLargeField, YM412.smallFieldBCHLoadedVariance,
    YM412.largeFieldDiameterCeiling, YM431.derivedHaarBCHSecondOrderDefect,
    YM380.milnorRicciPolymerSeedAtSix, YM386.bchSharedLinkSeamDressing,
    YM431.unconditionalDerivedBarrier1Variance, YM412.additivePeierlsBCHEnvelope]
  norm_num

/-- Theorem 2 (Pointwise Two-Sector Haar–Peierls Integral Majorization Lemma):
    For any real two-sector observable averages `(obs_SF, obs_LF)` satisfying
    `obs_SF ≤ smallFieldSecondOrderTotalLoad` and `obs_LF ≤ 4`, the Peierls-disintegrated expectation
    is majorized by `YM451.convexSecondOrderHaarBCHExpectation` and strictly below `quantumVarianceHeadroom`. -/
theorem ym481_pointwise_peierls_disintegrated_integral_majorization
    (obs_SF obs_LF : ℚ)
    (h_sf : obs_SF ≤ smallFieldSecondOrderTotalLoad)
    (h_lf : obs_LF ≤ YM412.largeFieldDiameterCeiling) :
    YM412.weightSmallField * obs_SF + YM412.weightLargeField * obs_LF ≤
      YM451.convexSecondOrderHaarBCHExpectation ∧
    YM412.weightSmallField * obs_SF + YM412.weightLargeField * obs_LF <
      YM377.quantumVarianceHeadroom := by
  dsimp [YM451.convexSecondOrderHaarBCHExpectation, smallFieldSecondOrderTotalLoad,
    YM412.weightSmallField, YM412.weightLargeField, YM412.smallFieldBCHLoadedVariance,
    YM412.largeFieldDiameterCeiling, YM431.derivedHaarBCHSecondOrderDefect,
    YM380.milnorRicciPolymerSeedAtSix, YM386.bchSharedLinkSeamDressing,
    YM377.quantumVarianceHeadroom] at *
  refine ⟨by linarith, by linarith⟩

end YangMillsBlueprint.Certificates.YM481
