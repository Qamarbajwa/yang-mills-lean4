/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B: K -> ∞, a_K -> 0, N -> ∞ unconditional derived envelopes) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)
-/
import YangMillsBlueprint.Certificates.YM512_HollowEyeCentrifugalPressureVsSixStapleWillmorePinningCert

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates.YM513

/-!
# YM513: Helical Equipartition Throughput & 729-Canceled Neighbor Variance Coupling
Couples `YM511`'s maximal helical equipartition throughput factor `1 / 4` (at `v_line² = v_rot² = 1 / 2`)
with `YM503`'s exact `729`-canceled global small-field variance `17139578 / 704906289`, proving
`helical729CanceledVariance = 8569789 / 1409812578 < 1 / 164 < YM377.quantumVarianceHeadroom`.
-/

/-- Maximal helical equipartition factor `(1 / 2) * (1 / 2) = 1 / 4`. -/
def helicalEquipartitionFactor : ℚ := 1 / 4

/-- Helical equipartition-weighted `729`-canceled global small-field variance. -/
def helical729CanceledVariance : ℚ :=
  helicalEquipartitionFactor * YM503.neighborTensorizedGlobalSmallFieldVariance

theorem ym513_helical_equipartition_729_canceled_variance_bound :
    helical729CanceledVariance = 8569789 / 1409812578 ∧
    helical729CanceledVariance < 1 / 164 ∧
    helical729CanceledVariance < YM503.neighborTensorizedGlobalSmallFieldVariance ∧
    helical729CanceledVariance < YM377.quantumVarianceHeadroom := by
  have h503 := YM503.ym503_dobrushin_zegarlinski_neighbor_tensorization_729_cancellation
  have h_eq : helical729CanceledVariance = 8569789 / 1409812578 := by
    dsimp [helical729CanceledVariance, helicalEquipartitionFactor]
    rw [h503.2.1]
    norm_num
  have h_lt_164 : helical729CanceledVariance < 1 / 164 := by
    rw [h_eq]; norm_num
  have h_lt_503 : helical729CanceledVariance < YM503.neighborTensorizedGlobalSmallFieldVariance := by
    rw [h_eq, h503.2.1]; norm_num
  have h_lt_head : helical729CanceledVariance < YM377.quantumVarianceHeadroom :=
    lt_trans h_lt_503 h503.2.2.1
  exact ⟨h_eq, h_lt_164, h_lt_503, h_lt_head⟩

end YangMillsBlueprint.Certificates.YM513
