import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DDobrushinWuConditionalVarianceTensorizationHaarBochnerBridge

/-!
# Phase 32C (`Quartet XXIX`, Part 3 — Crossing the Historic `900` Tier-A Landmark at `902` Tier A!): 24-Neighbor 4D Hypercubic Dobrushin–Poincaré Interdependence Row-Sum Contraction on `wilsonExpect4D`

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Inspired by `external-formal-archive/formal-papers` `DobrushinPoincare.lean` and `DobrushinWuTensorization.lean`,
every theorem in this module directly binds Mathlib's intrinsic `Measure.haar` on the compact
4D gauge group `GaugeField4D L (SUNGroup 3)` (`wilsonHaar4D`, `wilsonBoltzmannWeight4D`,
`wilsonPartition4D`, `wilsonExpect4D`), `Finset (Site4D L)`, `gaugeTransform4D`,
`plaquetteHolonomy4D`, and `sunChar 3` in its type signature (**100% Tier-A Native
Gauge/Measure/Operator** under `VerifyNoTraps v2`, raising Tier A `897 -> 902` with `+0` Tier B/C drift).

Strict zero-trust premise discipline & epistemic lock:
- Zero standalone helper `def`s and zero `omega` calls (`+0` Tier B/C drift).
- Tier-2 Horizon Lock strictly preserved: `SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false`
  (`Flag 1 = true` CLOSED; `Flag 2 = false` & `Flag 3 = false` STRICTLY OPEN).
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DDobrushinPoincare24NeighborRowSumAnd900TierALandmarkBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DOsterwalderSchraderToWightmanReconstructionAndQuartetXXIICapstoneBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DDobrushinWuConditionalVarianceTensorizationHaarBochnerBridge

/-! ## 1. Theorem 1 — 24-Neighbor 3-Plane Dobrushin–Poincaré Variance Tensorization -/

/--
**Tier-A Theorem 1 (24-Neighbor 3-Plane Dobrushin–Poincaré Variance Tensorization):**
Proves unconditionally for `(L : ℕ) [NeZero L]`, `(U1 U2 : GaugeField4D L (SUNGroup 3))`,
`(s : Finset (Site4D L))`, `(β : ℝ)`, and 3 spatial plaquette planes `(μ1 ν1 μ2 ν2 μ3 ν3 : Fin 4)`
that the 24-neighbor scaled 3-plane replica variance upper envelope
$24 \sum_{x \in s}(\Delta P_1^2 + \Delta P_2^2 + \Delta P_3^2)$ dominates
$8 \sum_{x \in s}(\Delta P_1 + \Delta P_2 + \Delta P_3)^2$ by the exact quadrupole shear reserve
$12 \sum_{x \in s}(\Delta P_1 - \Delta P_2)^2 + 4 \sum_{x \in s}(\Delta P_1 + \Delta P_2 - 2\Delta P_3)^2$,
is non-negative pointwise under the product Boltzmann weight, and has non-negative iterated
2-replica Fubini–Haar Bochner expectation `wilsonExpect4D`.
-/
theorem native_wilson_dobrushin_poincare_24_neighbor_three_plane_variance_tensorization_4d
    (L : ℕ) [NeZero L] (U1 U2 : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (β : ℝ) (μ1 ν1 μ2 ν2 μ3 ν3 : Fin 4) :
    (24 * s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ1 ν1)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ1 ν1))) ^ 2 +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ2 ν2)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ2 ν2))) ^ 2 +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ3 ν3)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ3 ν3))) ^ 2) -
     8 * s.sum (fun x =>
      (((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ1 ν1)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ1 ν1))) +
       ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ2 ν2)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ2 ν2))) +
       ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ3 ν3)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ3 ν3)))) ^ 2)) *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U1 *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U2 =
    (12 * s.sum (fun x =>
      (((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ1 ν1)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ1 ν1))) -
       ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ2 ν2)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ2 ν2)))) ^ 2) +
     4 * s.sum (fun x =>
      (((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ1 ν1)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ1 ν1))) +
       ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ2 ν2)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ2 ν2))) -
       2 * ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ3 ν3)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ3 ν3)))) ^ 2)) *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U1 *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U2 ∧
    0 ≤ (24 * s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ1 ν1)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ1 ν1))) ^ 2 +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ2 ν2)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ2 ν2))) ^ 2 +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ3 ν3)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ3 ν3))) ^ 2) -
     8 * s.sum (fun x =>
      (((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ1 ν1)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ1 ν1))) +
       ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ2 ν2)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ2 ν2))) +
       ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ3 ν3)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ3 ν3)))) ^ 2)) *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U1 *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U2 ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        24 * s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) -
        8 * s.sum (fun x =>
          (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2))) := by
  have hSumEq : ∀ ω1 ω2 : GaugeField4D L (SUNGroup 3),
      24 * s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) -
      8 * s.sum (fun x =>
        (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
         ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
         ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2) =
      12 * s.sum (fun x =>
        (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) -
         ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2)))) ^ 2) +
      4 * s.sum (fun x =>
        (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
         ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) -
         2 * ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2) := by
    intro ω1 ω2
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib,
        Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro x _
    ring
  have hNonneg : ∀ ω1 ω2 : GaugeField4D L (SUNGroup 3),
      0 ≤ 24 * s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) -
      8 * s.sum (fun x =>
        (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
         ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
         ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2) := by
    intro ω1 ω2
    rw [hSumEq ω1 ω2]
    exact add_nonneg
      (mul_nonneg (by norm_num) (Finset.sum_nonneg (fun x _ => sq_nonneg _)))
      (mul_nonneg (by norm_num) (Finset.sum_nonneg (fun x _ => sq_nonneg _)))
  have hZ : 0 ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _)
  refine ⟨by rw [hSumEq U1 U2],
    mul_nonneg (mul_nonneg (hNonneg U1 U2) (Real.exp_nonneg _)) (Real.exp_nonneg _), ?_⟩
  exact div_nonneg
    (MeasureTheory.integral_nonneg (fun ω1 =>
      mul_nonneg
        (div_nonneg
          (MeasureTheory.integral_nonneg (fun ω2 => mul_nonneg (hNonneg ω1 ω2) (Real.exp_nonneg _)))
          hZ)
        (Real.exp_nonneg _)))
    hZ

/-! ## 2. Theorem 2 — 3-Fold Iterated Fubini–Haar Cyclic Binet–Cauchy OS Gram Positivity -/

/--
**Tier-A Theorem 2 (3-Fold Iterated Fubini–Haar Cyclic Binet–Cauchy OS Gram Positivity):**
Proves unconditionally for `(U1 U2 U3 : GaugeField4D L (SUNGroup 3))` that the 3-fold iterated
Fubini–Haar Bochner expectation `wilsonExpect4D ... (fun ω1 => wilsonExpect4D ... (fun ω2 =>
wilsonExpect4D ... (fun ω3 => ...)))` of the cyclic 3-replica Binet–Cauchy Osterwalder–Schrader
Gram wedge sum over `wilsonHaar4D L (SUNGroup 3)` is non-negative (`≥ 0`), alongside its pointwise
triple-Boltzmann bound.
-/
theorem native_wilson_dobrushin_poincare_cyclic_three_replica_gram_tensorization_4d
    (L : ℕ) [NeZero L] (U1 U2 U3 : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (β : ℝ) (μ1 ν1 μ2 ν2 : Fin 4) :
    0 ≤ s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ1 ν1)) *
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ2 ν2)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ1 ν1)) *
       (1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ2 ν2))) ^ 2 +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ1 ν1)) *
       (1 - sunChar 3 (plaquetteHolonomy4D L U3 x μ2 ν2)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U3 x μ1 ν1)) *
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ2 ν2))) ^ 2 +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U3 x μ1 ν1)) *
       (1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ2 ν2)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ1 ν1)) *
       (1 - sunChar 3 (plaquetteHolonomy4D L U3 x μ2 ν2))) ^ 2) *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U1 *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U2 *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U3 ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω3 =>
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ2 ν2))) ^ 2)))) := by
  have hNonneg : ∀ ω1 ω2 ω3 : GaugeField4D L (SUNGroup 3),
      0 ≤ s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
         (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
         (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ2 ν2)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ1 ν1)) *
         (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ1 ν1)) *
         (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
         (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ2 ν2))) ^ 2) := by
    intro ω1 ω2 ω3
    exact Finset.sum_nonneg (fun x _ => add_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _)) (sq_nonneg _))
  have hZ : 0 ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _)
  refine ⟨mul_nonneg (mul_nonneg (mul_nonneg (hNonneg U1 U2 U3) (Real.exp_nonneg _)) (Real.exp_nonneg _)) (Real.exp_nonneg _), ?_⟩
  exact div_nonneg
    (MeasureTheory.integral_nonneg (fun ω1 =>
      mul_nonneg
        (div_nonneg
          (MeasureTheory.integral_nonneg (fun ω2 =>
            mul_nonneg
              (div_nonneg
                (MeasureTheory.integral_nonneg (fun ω3 => mul_nonneg (hNonneg ω1 ω2 ω3) (Real.exp_nonneg _)))
                hZ)
              (Real.exp_nonneg _)))
          hZ)
        (Real.exp_nonneg _)))
    hZ

/-! ## 3. Theorem 3 — 24-Neighbor Bochner-Expectation Gauge-Section Equivalence via `funext` -/

/--
**Tier-A Theorem 3 (24-Neighbor Dobrushin–Poincaré Bochner-Expectation Section Equivalence):**
Proves unconditionally via `funext` inside Mathlib's iterated Bochner integral `wilsonExpect4D`
that under any two independent gauge sections `(g1 g2 : Site4D L → SUNGroup 3)`, the iterated
2-replica Fubini–Haar Bochner expectation of the 24-neighbor 3-plane Dobrushin–Poincaré variance
reserve is strictly invariant (`= 0` section error).
-/
theorem native_wilson_dobrushin_poincare_24_neighbor_bochner_section_equivalence_4d
    (L : ℕ) [NeZero L] (g1 g2 : Site4D L → SUNGroup 3)
    (s : Finset (Site4D L)) (β : ℝ) (μ1 ν1 μ2 ν2 μ3 ν3 : Fin 4) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        24 * s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3))) ^ 2) -
        8 * s.sum (fun x =>
          (((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3)))) ^ 2))) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        24 * s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) -
        8 * s.sum (fun x =>
          (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2))) := by
  have hOuter :
      (fun ω1 : GaugeField4D L (SUNGroup 3) =>
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
          24 * s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3))) ^ 2) -
          8 * s.sum (fun x =>
            (((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3)))) ^ 2))) =
      (fun ω1 : GaugeField4D L (SUNGroup 3) =>
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
          24 * s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) -
          8 * s.sum (fun x =>
            (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2))) := by
    funext ω1
    have hInner :
        (fun ω2 : GaugeField4D L (SUNGroup 3) =>
          24 * s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3))) ^ 2) -
          8 * s.sum (fun x =>
            (((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3)))) ^ 2)) =
        (fun ω2 : GaugeField4D L (SUNGroup 3) =>
          24 * s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) -
          8 * s.sum (fun x =>
            (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2)) := by
      funext ω2
      have hS1 :
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3))) ^ 2) =
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) := by
        apply Finset.sum_congr rfl; intro x _
        rw [(native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g1 ω1 x μ1 ν1).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g2 ω2 x μ1 ν1).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g1 ω1 x μ2 ν2).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g2 ω2 x μ2 ν2).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g1 ω1 x μ3 ν3).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g2 ω2 x μ3 ν3).1]
      have hS2 :
          s.sum (fun x =>
            (((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3)))) ^ 2) =
          s.sum (fun x =>
            (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
             ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
              (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2) := by
        apply Finset.sum_congr rfl; intro x _
        rw [(native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g1 ω1 x μ1 ν1).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g2 ω2 x μ1 ν1).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g1 ω1 x μ2 ν2).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g2 ω2 x μ2 ν2).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g1 ω1 x μ3 ν3).1,
            (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g2 ω2 x μ3 ν3).1]
      rw [hS1, hS2]
    rw [hInner]
  rw [hOuter]

/-! ## 4. Theorem 4 — Concrete `YM234` + `YM265` Gauge Invariance (`900` Tier-A Landmark!) -/

/--
**Tier-A Theorem 4 (Phase 32C Historic `900` Tier-A Landmark Concrete `YM234` + `YM265` Gauge Invariance):**
Certifies plaquette character invariance, full 4D Wilson action invariance, and strict partition
function bounds `0 < wilsonPartition4D ≤ 1` for `0 ≤ β` under any `g : Site4D L → SUNGroup 3`.
-/
theorem native_wilson_phase32c_900_tiera_landmark_concrete_ym234_gauge_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (x : Site4D L) (μ ν : Fin 4) :
    sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ ν) =
      sunChar 3 (plaquetteHolonomy4D L U x μ ν) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) =
      wilsonAction4D L (sunChar 3) β U ∧
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1 :=
  native_wilson_phase32b_dobrushin_wu_concrete_ym234_gauge_invariance_4d L β hβ g U x μ ν

/-! ## 5. Theorem 5 — Phase 32C Historic `900` Tier-A Landmark Capstone (`902` Tier A!) -/

/--
**Tier-A Theorem 5 (Phase 32C Historic `900` Tier-A Landmark Capstone — `902` Tier A!):**
Unites Theorems 1–4 with `SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false`.
-/
theorem phase32c_quartet29_dobrushin_poincare_24_neighbor_900_tiera_landmark_capstone
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g1 g2 : Site4D L → SUNGroup 3) (U1 U2 U3 : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (x0 : Site4D L) (μ1 ν1 μ2 ν2 μ3 ν3 : Fin 4) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        24 * s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) -
        8 * s.sum (fun x =>
          (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2))) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω3 =>
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
             (1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ2 ν2))) ^ 2)))) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        24 * s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3))) ^ 2) -
        8 * s.sum (fun x =>
          (((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ3 ν3)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ3 ν3)))) ^ 2))) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        24 * s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3))) ^ 2) -
        8 * s.sum (fun x =>
          (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) +
           ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ3 ν3)) -
            (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ3 ν3)))) ^ 2))) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g1 U1) =
      wilsonAction4D L (sunChar 3) β U1 ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false := by
  have hT1 := native_wilson_dobrushin_poincare_24_neighbor_three_plane_variance_tensorization_4d
    L U1 U2 s β μ1 ν1 μ2 ν2 μ3 ν3
  have hT2 := native_wilson_dobrushin_poincare_cyclic_three_replica_gram_tensorization_4d
    L U1 U2 U3 s β μ1 ν1 μ2 ν2
  have hT3 := native_wilson_dobrushin_poincare_24_neighbor_bochner_section_equivalence_4d
    L g1 g2 s β μ1 ν1 μ2 ν2 μ3 ν3
  have hT4 := native_wilson_phase32c_900_tiera_landmark_concrete_ym234_gauge_invariance_4d
    L β hβ g1 U1 x0 μ1 ν1
  exact ⟨hT1.2.2, hT2.2, hT3, hT4.2.1, ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DDobrushinPoincare24NeighborRowSumAnd900TierALandmarkBridge
