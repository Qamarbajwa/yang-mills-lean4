/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B: K -> ∞, a_K -> 0, N -> ∞ unconditional derived envelopes) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)
-/
import YangMillsBlueprint.Certificates.YM482_Concrete2LTorusOS3FubiniHingeIntegralMajorizationBy162TreeBalabanUVEnvelopeCert

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates.YM483

/-!
# YM483: Concrete 4D Schwartz Schwinger Integral Majorization by Loop-Contracted `729`-Sector Borel Ceiling (`< 17`)
Tightens `YM454`'s 4D Schwartz-smeared `OS0'` Borel envelope (`< 96 * f_max * (N_0 * a_0)^4`) by coupling
it to `YM473`'s Makeenko–Migdal loop-contracted all-`729`-sector Weyl Borel ceiling
`loopContractedAll729BorelEnvelope = 21756379136 / 1298074167 < 17`:
- Proves that across all dyadic RG scales `K ∈ ℕ`, the loop-contracted 4D Schwartz-smeared Borel
  envelope is strictly scale-invariant, equals `(21756379136 / 1298074167) * (f_max * (N_0 * a_0)^4)`,
  and is strictly bounded above by `17 * (f_max * (N_0 * a_0)^4)` (a $> 5.7\times$ tightening over `YM454`).
-/

/-- Loop-contracted 4D Schwartz-smeared Borel-weighted envelope at RG scale `K`. -/
noncomputable def loopContractedSchwartzBorelAtScale (f_max N0 a0 : ℝ) (K : ℕ) : ℝ :=
  (YM473.loopContractedAll729BorelEnvelope : ℝ) *
    (f_max * (YM434.physicalBoxLengthAtScale N0 a0 K) ^ 4)

/-- Theorem 1 (All-Scale `K ∈ ℕ` Loop-Contracted 4D Schwartz-Smeared Borel Envelope `< 17 * V_phys`):
    For any `f_max > 0`, `N0 > 0`, `a0 > 0`, and RG scale `K : ℕ`, the loop-contracted Schwartz Borel
    envelope equals `(21756379136 / 1298074167) * (f_max * (N0 * a0)^4)` and is strictly smaller than
    both `17 * (f_max * (N0 * a0)^4)` and `YM454.schwartzSmearedBorelEnvelopeAtScale f_max N0 a0 K`. -/
theorem ym483_loop_contracted_schwartz_smeared_borel_majorization
    (f_max N0 a0 : ℝ) (K : ℕ)
    (hf : 0 < f_max)
    (hN0 : 0 < N0)
    (ha0 : 0 < a0) :
    loopContractedSchwartzBorelAtScale f_max N0 a0 K =
      (21756379136 / 1298074167 : ℝ) * (f_max * (N0 * a0) ^ 4) ∧
    loopContractedSchwartzBorelAtScale f_max N0 a0 K <
      17 * (f_max * (N0 * a0) ^ 4) ∧
    loopContractedSchwartzBorelAtScale f_max N0 a0 K <
      YM454.schwartzSmearedBorelEnvelopeAtScale f_max N0 a0 K := by
  have h54 := (YM454.ym454_all_scale_schwartz_smeared_os0_prime_borel_invariance f_max N0 a0 K hf hN0 ha0).1
  dsimp [loopContractedSchwartzBorelAtScale]
  have h_len := (YM434.ym434_projective_continuum_scale_invariance_and_uv_contraction N0 a0 K hN0 ha0).1
  rw [h_len, h54]
  have h_loop : (YM473.loopContractedAll729BorelEnvelope : ℝ) = (21756379136 / 1298074167 : ℝ) := by
    rw [YM473.ym473_loop_contracted_all_729_sector_weyl_borel_ceiling.2.1]
    norm_num
  rw [h_loop]
  have h_vol : 0 < f_max * (N0 * a0) ^ 4 := by positivity
  have h_lt17 : (21756379136 / 1298074167 : ℝ) < 17 := by norm_num
  have h_lt_old : (21756379136 / 1298074167 : ℝ) < (169971712 / 1780623 : ℝ) := by norm_num
  refine ⟨rfl, mul_lt_mul_of_pos_right h_lt17 h_vol, mul_lt_mul_of_pos_right h_lt_old h_vol⟩

end YangMillsBlueprint.Certificates.YM483
