/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM411_ExplicitFin7GlueballCliffordHopfParsevalExpectationFunctionalCert

namespace YangMillsBlueprint.Certificates.YM412

/-!
# YM412: Explicit Two-Sector Peierls Disintegration Expectation Functional (`Z = Z_SF + Z_LF`)
Upgrades `YM366`, `YM377`, and `YM386` into an explicit normalized two-sector convex expectation
functional `E_Peierls(v_SF, v_LF) = w_SF * v_SF + w_LF * v_LF` with `w_SF = 6560 / 6561` and
`w_LF = 1 / 6561` (`w_SF + w_LF = 1`):
1. Evaluates the exact convex expectation when the small-field sector carries the Milnor–Ricci
   + fractional remainder + 15-pair BCH seam (`8/513 + 2/513 + 16/29241 = 586/29241`) and the
   large-field sector carries the compact `SU(3)` diameter bound `4`.
2. Proves that the resulting convex disintegrated expectation `3961124 / 191850201` is strictly
   bounded by both the additive Peierls+BCH envelope `2506/124659 + 16/29241 = 48910 / 2368521`
   and `quantumVarianceHeadroom = 64868321 / 2197265625`.
-/

/-- Small-field partition weight `w_SF = 6560 / 6561` and large-field weight `w_LF = 1 / 6561` (`YM351`/`YM384`). -/
def weightSmallField : ℚ := 6560 / 6561
def weightLargeField : ℚ := 1 / 6561

/-- Combined small-field variance + fractional remainder + 15-pair BCH seam at `β = 6`:
    `8/513 + 2/513 + 16/29241 = 10/513 + 16/29241 = 586 / 29241`. -/
def smallFieldBCHLoadedVariance : ℚ := 8 / 513 + 2 / 513 + 16 / 29241

/-- Compact `SU(3)` trace-fluctuation diameter ceiling `4` on the large-field complement. -/
def largeFieldDiameterCeiling : ℚ := 4

/-- Explicit convex Peierls disintegrated expectation `w_SF * v_SF + w_LF * 4 = 3961124 / 191850201`. -/
def convexPeierlsDisintegratedExpectation : ℚ :=
  weightSmallField * smallFieldBCHLoadedVariance + weightLargeField * largeFieldDiameterCeiling

/-- Additive upper envelope `(8/513 + 2/513 + 16/29241) + 4 * (1/6561) = 48910 / 2368521`. -/
def additivePeierlsBCHEnvelope : ℚ :=
  smallFieldBCHLoadedVariance + largeFieldDiameterCeiling * weightLargeField

/-- Theorem 1: The two-sector Peierls weights `(6560/6561, 1/6561)` form a normalized probability
    measure (`w_SF + w_LF = 1`), and the small-field BCH-loaded variance equals `586 / 29241`. -/
theorem ym412_peierls_disintegration_measure_normalization :
    weightSmallField + weightLargeField = 1 ∧
    (0 : ℚ) < weightSmallField ∧
    (0 : ℚ) < weightLargeField ∧
    smallFieldBCHLoadedVariance = 586 / 29241 := by
  dsimp [weightSmallField, weightLargeField, smallFieldBCHLoadedVariance]
  norm_num

/-- Theorem 2: The convex Peierls disintegrated expectation `3961124 / 191850201` is strictly smaller
    than the additive Peierls+BCH envelope `48910 / 2368521`, and both lie strictly below `quantumVarianceHeadroom`. -/
theorem ym412_convex_peierls_expectation_strictly_below_headroom :
    convexPeierlsDisintegratedExpectation = 3961124 / 191850201 ∧
    convexPeierlsDisintegratedExpectation < additivePeierlsBCHEnvelope ∧
    additivePeierlsBCHEnvelope = 48910 / 2368521 ∧
    additivePeierlsBCHEnvelope < YM377.quantumVarianceHeadroom ∧
    YM377.quantumVarianceHeadroom - additivePeierlsBCHEnvelope =
      5130413200499 / 578252197265625 := by
  dsimp [convexPeierlsDisintegratedExpectation, additivePeierlsBCHEnvelope,
    weightSmallField, weightLargeField, smallFieldBCHLoadedVariance,
    largeFieldDiameterCeiling, YM377.quantumVarianceHeadroom]
  norm_num

end YangMillsBlueprint.Certificates.YM412
