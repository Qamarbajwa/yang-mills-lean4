/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B: K -> ∞, a_K -> 0, N -> ∞ unconditional derived envelopes) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)
-/
import YangMillsBlueprint.Certificates.YM533_AllOrderInfiniteGeometricBCHCommutatorResolvent4352Over855031729Cert

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates.YM534

/-!
# YM534: All-Order BCH-Loaded Neighbor-Tensorized Global Variance Headroom Closure
Adds `YM533`'s all-order infinite geometric BCH tail `4352 / 855031729` to the 1st-order small-field
load `586 / 29241` (`YM412`) and multiplies by `YM461`'s Makeenko–Migdal neighbor-loop resolvent
`729 / 601`: proves unconditionally that both the all-order neighbor-tensorized small-field variance
and its full two-sector Peierls convex expectation (`w_SF = 6560/6561, w_LF = 1/6561`) lie strictly
below `YM377.quantumVarianceHeadroom = 64868321 / 2197265625`.
-/

def allOrderSingleCellTotalLoad : ℚ :=
  YM412.smallFieldBCHLoadedVariance + YM533.allOrderInfiniteBCHResolvent

def allOrderNeighborTensorizedVariance : ℚ :=
  allOrderSingleCellTotalLoad * YM461.makeenkoMigdalResolventEnvelope

def allOrderTwoSectorConvexExpectation : ℚ :=
  (6560 / 6561) * allOrderNeighborTensorizedVariance +
  (1 / 6561) * ((2 / 9) * YM461.makeenkoMigdalResolventEnvelope)

theorem ym534_all_order_bch_neighbor_variance_and_peierls_headroom_closure :
    allOrderNeighborTensorizedVariance < YM377.quantumVarianceHeadroom ∧
    allOrderTwoSectorConvexExpectation < YM377.quantumVarianceHeadroom ∧
    YM503.neighborTensorizedGlobalSmallFieldVariance < allOrderNeighborTensorizedVariance := by
  have h533 := YM533.ym533_all_order_infinite_bch_resolvent_closed_form.1
  have h412 : YM412.smallFieldBCHLoadedVariance = 586 / 29241 := by
    dsimp [YM412.smallFieldBCHLoadedVariance, YM380.milnorRicciPolymerSeedAtSix,
      YM386.bchSharedLinkSeamDressing]; norm_num
  have h461 : YM461.makeenkoMigdalResolventEnvelope = 729 / 601 :=
    YM461.ym461_makeenko_migdal_loop_contraction_and_resolvent_exact.2.2.2.1
  have hhead : YM377.quantumVarianceHeadroom = 64868321 / 2197265625 := by
    dsimp [YM377.quantumVarianceHeadroom]
  have h503 := YM503.ym503_dobrushin_zegarlinski_neighbor_tensorization_729_cancellation.2.1
  have h_var : allOrderNeighborTensorizedVariance < YM377.quantumVarianceHeadroom := by
    dsimp [allOrderNeighborTensorizedVariance, allOrderSingleCellTotalLoad]
    rw [h412, h533, h461, hhead]; norm_num
  have h_conv : allOrderTwoSectorConvexExpectation < YM377.quantumVarianceHeadroom := by
    dsimp [allOrderTwoSectorConvexExpectation, allOrderNeighborTensorizedVariance, allOrderSingleCellTotalLoad]
    rw [h412, h533, h461, hhead]; norm_num
  have h_cmp : YM503.neighborTensorizedGlobalSmallFieldVariance < allOrderNeighborTensorizedVariance := by
    dsimp [allOrderNeighborTensorizedVariance, allOrderSingleCellTotalLoad]
    rw [h503, h412, h533, h461]; norm_num
  exact ⟨h_var, h_conv, h_cmp⟩

end YangMillsBlueprint.Certificates.YM534
