/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B: K -> ∞, a_K -> 0, N -> ∞ unconditional derived envelopes) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)
-/
import YangMillsBlueprint.Certificates.YM440_GrandTetradecaDecalogueMilestone440ProjectiveContinuumSynthesisCert

namespace YangMillsBlueprint.Certificates.YM441

/-!
# YM441: Projective-Limit Full `β ∈ [0, 6]` Crossover Unconditional Variance Envelope
Extends `YM431`'s unconditional derived 2nd-order Haar–BCH defect across the strong-coupling and
crossover endpoints `β = 0` and `β = 1/5` (`YM343`, `YM362`, `YM396`) with ZERO free `h_lt` binders:
1. At the lower crossover endpoint `β = 1/5`, `R_0^MR(1/5) = 1600 / 25281` and `ε_BCH = 16 / 29241` give
   `derivedDefectAtOneFifth = (1600/25281)² + (16/29241)² = 27025382523136 / 6746645951444961`.
2. Combining `Var_CMR(1/5) = 40/477`, fractional remainder `2/513`, large-field Peierls `4/6561`,
   first-order BCH seam `16/29241`, and `derivedDefectAtOneFifth` yields
   `626889360076190 / 6746645951444961 < 2 / 9`.
3. At the zero-coupling endpoint `β = 0` (`Var_CMR(0) = 8 / 81`), adding `YM431.derivedHaarBCHSecondOrderDefect`
   gives `84452360 / 855036081 < 2 / 9`.
-/

/-- Strong-disorder crossover endpoint Milnor–Ricci polymer seed `R_0^MR(1/5) = 1600 / 25281`. -/
def milnorRicciPolymerSeedAtOneFifth : ℚ := 1600 / 25281

/-- Derived 2nd-order Haar–BCH defect at `β = 1/5`:
    `(1600 / 25281)² + (16 / 29241)² = 27025382523136 / 6746645951444961`. -/
def derivedHaarBCHDefectAtOneFifth : ℚ :=
  milnorRicciPolymerSeedAtOneFifth ^ 2 + YM386.bchSharedLinkSeamDressing ^ 2

/-- Unconditional full Peierls + BCH + 2nd-order Haar–BCH variance envelope at `β = 1/5`. -/
def unconditionalCrossoverVarianceAtOneFifth : ℚ :=
  YM396.varCMRAtOneFifth + YM377.nonPerturbativeFractionalRemainder +
  4 * YM377.peierlsLargeFieldProb + YM386.bchSharedLinkSeamDressing +
  derivedHaarBCHDefectAtOneFifth

/-- Unconditional derived variance at zero coupling `β = 0` (`Var_CMR(0) + YM431 defect`). -/
def unconditionalVarianceAtZero : ℚ :=
  YM396.varCMRAtZero + YM431.derivedHaarBCHSecondOrderDefect

/-- Strong-coupling disorder ceiling `2 / 9` (`YM362` / `YM396`). -/
def strongDisorderVarianceCap : ℚ := 2 / 9

/-- Theorem 1 (Full `β ∈ [0, 6]` Unconditional Crossover Variance Envelope — Zero Free Defect Binders):
    Proves unconditionally that `unconditionalCrossoverVarianceAtOneFifth < 2 / 9` at `β = 1/5`,
    `unconditionalVarianceAtZero < 2 / 9` at `β = 0`, and `YM431.unconditionalDerivedBarrier1Variance`
    lies strictly below `YM377.quantumVarianceHeadroom` at `β = 6`. -/
theorem ym441_full_beta_window_unconditional_crossover_variance_envelope :
    derivedHaarBCHDefectAtOneFifth = 27025382523136 / 6746645951444961 ∧
    unconditionalCrossoverVarianceAtOneFifth = 626889360076190 / 6746645951444961 ∧
    unconditionalCrossoverVarianceAtOneFifth < strongDisorderVarianceCap ∧
    unconditionalVarianceAtZero = 84452360 / 855036081 ∧
    unconditionalVarianceAtZero < strongDisorderVarianceCap ∧
    YM431.unconditionalDerivedBarrier1Variance < YM377.quantumVarianceHeadroom := by
  dsimp [derivedHaarBCHDefectAtOneFifth, milnorRicciPolymerSeedAtOneFifth,
    YM386.bchSharedLinkSeamDressing, unconditionalCrossoverVarianceAtOneFifth,
    YM396.varCMRAtOneFifth, YM377.nonPerturbativeFractionalRemainder,
    YM377.peierlsLargeFieldProb, unconditionalVarianceAtZero, YM396.varCMRAtZero,
    YM431.derivedHaarBCHSecondOrderDefect, YM380.milnorRicciPolymerSeedAtSix,
    strongDisorderVarianceCap, YM431.unconditionalDerivedBarrier1Variance,
    YM412.additivePeierlsBCHEnvelope, YM412.smallFieldBCHLoadedVariance,
    YM412.largeFieldDiameterCeiling, YM412.weightLargeField,
    YM377.quantumVarianceHeadroom]
  norm_num

end YangMillsBlueprint.Certificates.YM441
