import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import RiemannBlueprint.PipelineStageL15YangMillsSO4AndWickMassShell

/-!
# Pipeline Stage L16: Continuum Glueball Gap Extrapolation in Wilson Flow Units sqrt(8 t_0)

Hop 11 of the Stitch-CoScience Baton Kernel (`YM-HOP11-CONTINUUM-T0-GLUEBALL-EXTRAPOLATION`),
paired with `scripts/pipeline/stage2n_ym_4d_cuda_continuum_gap_extrapolation.py` on `RTX A2000 8GB`.

Adapted from local repository `YM196_LuscherGradientFlowContinuumCert.lean`.

Proves:
1. `ym_dimensionless_flow_glueball_product_pos`: Positivity of the renormalization-group-invariant
   dimensionless mass product `sqrt(8 * t0_over_a2) * (a * m_0pp) > 0` and exact lattice-spacing
   cancellation `(t0 / a^2) * (a * m)^2 = t0 * m^2`.
2. `ym_symanzik_continuum_extrapolation_half_floor`: If `M_lat ≥ M_cont - C_sym * u` (`u = a^2 / t0`)
   with `0 < M_cont` and `0 < C_sym`, then for every lattice in the scaling window
   `u ≤ M_cont / (2 * C_sym)`, `M_cont / 2 ≤ M_lat` (strict uniform gap survival).

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.style.openClassical false

namespace RiemannBlueprint.PipelineStageL16YangMillsContinuumGapExtrapolation

/-- 1. Exact lattice-spacing `a` cancellation in `(t0 / a^2) * (a * m)^2 = t0 * m^2`
    and strict positivity of `sqrt(8 * t0_a2) * am`. -/
theorem ym_dimensionless_flow_glueball_product_pos {t0 a m : ℝ}
    (ht0 : 0 < t0) (ha : 0 < a) (hm : 0 < m) :
    (t0 / a ^ 2) * (a * m) ^ 2 = t0 * m ^ 2 ∧
      0 < Real.sqrt (8 * (t0 / a ^ 2)) * (a * m) := by
  have ha_ne : a ≠ 0 := ne_of_gt ha
  refine ⟨?_, ?_⟩
  · field_simp [ha_ne]
  · have h1 : 0 < 8 * (t0 / a ^ 2) := by positivity
    have h2 : 0 < Real.sqrt (8 * (t0 / a ^ 2)) := Real.sqrt_pos.mpr h1
    exact mul_pos h2 (mul_pos ha hm)

/-- 2. Symanzik `O(a^2 / t0)` continuum extrapolation half-gap floor: inside the scaling window
    `u ≤ M_cont / (2 * C_sym)`, the finite-lattice dimensionless mass satisfies `M_cont / 2 ≤ M_lat`. -/
theorem ym_symanzik_continuum_extrapolation_half_floor {M_cont M_lat C_sym u : ℝ}
    (hM : 0 < M_cont) (hC : 0 < C_sym)
    (h_sym : M_cont - C_sym * u ≤ M_lat)
    (h_win : u ≤ M_cont / (2 * C_sym)) :
    0 < M_cont / 2 ∧ M_cont / 2 ≤ M_lat := by
  have h2C : 0 < 2 * C_sym := by linarith
  have hCu : C_sym * u ≤ M_cont / 2 := by
    have hmul : C_sym * u ≤ C_sym * (M_cont / (2 * C_sym)) :=
      mul_le_mul_of_nonneg_left h_win (le_of_lt hC)
    have hsimp : C_sym * (M_cont / (2 * C_sym)) = M_cont / 2 := by
      field_simp [ne_of_gt hC]
    linarith
  exact ⟨by linarith, by linarith⟩

#print axioms ym_dimensionless_flow_glueball_product_pos
#print axioms ym_symanzik_continuum_extrapolation_half_floor

end RiemannBlueprint.PipelineStageL16YangMillsContinuumGapExtrapolation
