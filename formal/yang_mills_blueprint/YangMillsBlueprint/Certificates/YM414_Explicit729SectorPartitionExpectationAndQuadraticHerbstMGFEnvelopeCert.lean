/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM413_ExplicitMultiscaleRGContractionAndPolchinskiGribovTelescopicSumCert

namespace YangMillsBlueprint.Certificates.YM414

/-!
# YM414: Explicit `729`-Sector Partition Expectation & Quadratic Herbst MGF Taylor Envelope
Combines the `729`-sector (`728` twisted + `1` untwisted toron) partition decomposition (`YM388` / `YM408`)
with the Herbst sub-Gaussian log-MGF bound `ln E[exp(t (F - E[F]))] ≤ (c_LSI / 2) * L_F² * t²`
(`c_LSI / 2 = 239 / 3591` from `YM402` / `YM409`):
1. At unit Lipschitz constant `L_F = 1` and benchmark coupling `t = 1`, the Herbst quadratic log-MGF
   exponent is `239 / 3591`, and its second-order exponential Taylor ceiling `1 + x + x²/2` evaluates to
   `1 + 239/3591 + (239/3591)² / 2 = 27564181 / 25790562 < 15 / 14`.
2. Across the `729` center-vortex sectors, weighting the twisted complement (`728/729`) by its finite
   area-law string tension floor `10/81` and the single toron sector (`1/729`) by an arbitrary finite-volume
   twist penalty `τ_pin ≥ 0` yields `7280/59049 + τ_pin / 729 ≥ 7280/59049 > 1/9`.
-/

/-- Herbst quadratic log-MGF exponent at `L_F = 1, t = 1`: `x = 239 / 3591` (`YM409`). -/
def herbstUnitExponent : ℚ := 239 / 3591

/-- Second-order exponential Taylor polynomial `1 + x + x² / 2` evaluated at `x = 239 / 3591`. -/
def herbstSecondOrderTaylorMGF : ℚ :=
  1 + herbstUnitExponent + herbstUnitExponent ^ 2 / 2

/-- Theorem 1: The second-order Taylor MGF envelope at `x = 239 / 3591` equals
    `27564181 / 25790562` and satisfies `1 < herbstSecondOrderTaylorMGF < 15 / 14`. -/
theorem ym414_herbst_second_order_taylor_mgf_exact :
    herbstSecondOrderTaylorMGF = 27564181 / 25790562 ∧
    (1 : ℚ) < herbstSecondOrderTaylorMGF ∧
    herbstSecondOrderTaylorMGF < 15 / 14 := by
  dsimp [herbstSecondOrderTaylorMGF, herbstUnitExponent]
  norm_num

/-- Theorem 2: For any non-negative finite-volume toron-sector twist penalty `tau_pin ≥ 0`,
    the full `729`-sector expectation `(728/729)*(10/81) + (1/729)*tau_pin` is at least
    `7280 / 59049 > 1 / 9`, and matches the uniform `10 / 81` floor whenever `tau_pin = 10 / 81`. -/
theorem ym414_729_sector_pinned_toron_expectation_floor
    (tau_pin : ℚ)
    (h_pin : 0 ≤ tau_pin) :
    7280 / 59049 ≤ (728 / 729 : ℚ) * (10 / 81) + (1 / 729 : ℚ) * tau_pin ∧
    (728 / 729 : ℚ) * (10 / 81) + (1 / 729 : ℚ) * (10 / 81 : ℚ) = 10 / 81 := by
  refine ⟨by linarith, by norm_num⟩

end YangMillsBlueprint.Certificates.YM414
