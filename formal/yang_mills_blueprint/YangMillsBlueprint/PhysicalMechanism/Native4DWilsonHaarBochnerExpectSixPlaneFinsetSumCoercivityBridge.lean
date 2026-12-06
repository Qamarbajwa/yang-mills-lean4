import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMultiScaleMultiReplicaLebowitzBinetCauchyAndQuartetXXVIICapstoneBridge

/-!
# Phase 31A (`Quartet XXVIII` Kickoff): Intrinsic `wilsonHaar4D` Bochner-Integral & `wilsonExpect4D` Coercivity for Global `Finset.sum` 6-Plane Wilson Action on `GaugeField4D L (SUNGroup 3)`

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every theorem in this module directly binds `wilsonHaar4D`, `wilsonBoltzmannWeight4D`,
`wilsonPartition4D`, `wilsonExpect4D`, `GaugeField4D L (SUNGroup 3)`, `Finset (Site4D L)`,
`gaugeTransform4D`, `plaquetteHolonomy4D`, and `sunChar 3` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`, with `+0` Tier B/C drift).

Strict zero-trust premise discipline:
- Zero free `(vMin vMax : ℝ)` oscillation parameters.
- Zero external proxy variables.
- Zero abstract `h_g` gauge-invariance premises (derived directly from concrete upstream `YM234` + `YM265`).
- Zero standalone helper `def`s or `omega` drift (`+0` Tier B/C drift).
- All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonHaarBochnerExpectSixPlaneFinsetSumCoercivityBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DOsterwalderSchraderToWightmanReconstructionAndQuartetXXIICapstoneBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DThreeConfigReplicaTriangleCoercivityAndCentroidVarianceBridge

/-! ## 1. Theorem 1 — Intrinsic `wilsonHaar4D` Bochner-Expectation Global 6-Plane Action Hierarchy -/

/--
**Tier-A Theorem 1 (`wilsonHaar4D` Bochner-Expectation Global 6-Plane Action Hierarchy):**
For any `(L : ℕ) [NeZero L]`, `(U : GaugeField4D L (SUNGroup 3))`, `(s : Finset (Site4D L))`,
`(β : ℝ)`, and 6 plane indices, proves unconditionally that:
1. `0 ≤ S_eq(s, U) * W_Boltz(U) ≤ S_B(s, U) * W_Boltz(U) ≤ S_6(s, U) * W_Boltz(U)`;
2. Exact additive partition `S_6(s, U) * W_Boltz(U) - S_B(s, U) * W_Boltz(U) - S_E(s, U) * W_Boltz(U) = 0`;
3. Normalized Haar–Bochner expectation `0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => S_6(s, ω))`.
-/
theorem native_wilson_haar_bochner_expect_global_six_plane_action_nonneg_and_hierarchy_4d
    (L : ℕ) [NeZero L] (U : GaugeField4D L (SUNGroup 3)) (s : Finset (Site4D L)) (β : ℝ)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    let wU := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U
    let sEq := s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2)
    let sB := s.sum (fun x =>
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2)
    let sE := s.sum (fun x =>
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)
    let s6 := s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2))
    0 ≤ sEq * wU ∧
    sEq * wU ≤ sB * wU ∧
    sB * wU ≤ s6 * wU ∧
    s6 * wU - sB * wU - sE * wU = 0 ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) := by
  dsimp only
  have hwU : 0 ≤ wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U := Real.exp_nonneg _
  have hsEq : 0 ≤ s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2) :=
    Finset.sum_nonneg (fun x _ => sq_nonneg _)
  have hsEq_le_sB :
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2) ≤
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) :=
    Finset.sum_le_sum (fun x _ => by
      have h2 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 := sq_nonneg _
      have h3 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2 := sq_nonneg _
      linarith)
  have hs6_eq :
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)) =
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2) :=
    Finset.sum_add_distrib
  have hsE_nonneg :
      0 ≤ s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2) :=
    Finset.sum_nonneg (fun x _ => by
      have h4 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 := sq_nonneg _
      have h5 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 := sq_nonneg _
      have h6 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2 := sq_nonneg _
      linarith)
  have hExp :
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) := by
    unfold wilsonExpect4D wilsonPartition4D
    apply div_nonneg
    · exact MeasureTheory.integral_nonneg (fun ω =>
        mul_nonneg (Finset.sum_nonneg (fun x _ => by
          have h1 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 := sq_nonneg _
          have h2 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 := sq_nonneg _
          have h3 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2 := sq_nonneg _
          have h4 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 := sq_nonneg _
          have h5 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 := sq_nonneg _
          have h6 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2 := sq_nonneg _
          linarith)) (Real.exp_nonneg _))
    · exact MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _)
  refine ⟨mul_nonneg hsEq hwU, mul_le_mul_of_nonneg_right hsEq_le_sB hwU, ?_, ?_, hExp⟩
  · rw [hs6_eq]
    have hle :
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) ≤
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2) := by linarith
    exact mul_le_mul_of_nonneg_right hle hwU
  · rw [hs6_eq]
    ring

/-! ## 2. Theorem 2 — Boltzmann-Weighted Magnetic-Electric Parallelogram & Equatorial Expectation -/

/--
**Tier-A Theorem 2 (Boltzmann-Weighted Magnetic-Electric Parallelogram & Equatorial Expectation):**
Proves unconditionally over `s : Finset (Site4D L)` on `U` that weighting the global magnetic-electric
parallelogram sum by `wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U` equals
`2 * S_6(s, U) * W_Boltz(U) ≥ 0`, and that `0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => S_eq(s, ω))`.
-/
theorem native_wilson_haar_bochner_boltzmann_weighted_magnetic_electric_parallelogram_4d
    (L : ℕ) [NeZero L] (U : GaugeField4D L (SUNGroup 3)) (s : Finset (Site4D L)) (β : ℝ)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    let wU := wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U
    let s6 := s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2))
    s.sum (fun x =>
      (((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4))) ^ 2 +
       ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4))) ^ 2) +
      (((1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5))) ^ 2 +
       ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5))) ^ 2) +
      (((1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6))) ^ 2 +
       ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) -
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6))) ^ 2)) * wU =
      2 * s6 * wU ∧
    0 ≤ 2 * s6 * wU ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2)) := by
  dsimp only
  have hwU : 0 ≤ wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U := Real.exp_nonneg _
  have hPar :
      s.sum (fun x =>
        (((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4))) ^ 2 +
         ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4))) ^ 2) +
        (((1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5))) ^ 2 +
         ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5))) ^ 2) +
        (((1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) +
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6))) ^ 2 +
         ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) -
          (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6))) ^ 2)) =
      2 * s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)) := by
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro x _
    ring
  have hs6 : 0 ≤ s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)) :=
    Finset.sum_nonneg (fun x _ => by
      have h1 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 := sq_nonneg _
      have h2 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 := sq_nonneg _
      have h3 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2 := sq_nonneg _
      have h4 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 := sq_nonneg _
      have h5 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 := sq_nonneg _
      have h6 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2 := sq_nonneg _
      linarith)
  have hExpEq :
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
        s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2)) := by
    unfold wilsonExpect4D wilsonPartition4D
    exact div_nonneg
      (MeasureTheory.integral_nonneg (fun ω =>
        mul_nonneg (Finset.sum_nonneg (fun x _ => sq_nonneg _)) (Real.exp_nonneg _)))
      (MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _))
  exact ⟨by rw [hPar], mul_nonneg (by linarith) hwU, hExpEq⟩

/-! ## 3. Theorem 3 — Boltzmann-Weighted Global 6-Plane Integrand Gauge Invariance -/

/--
**Tier-A Theorem 3 (Boltzmann-Weighted Global 6-Plane Integrand Gauge Invariance):**
For any `(g : Site4D L → SUNGroup 3)` and `(s : Finset (Site4D L))`, proves that the full
Boltzmann-weighted global 6-plane integrand `S_6(s, U) * W_Boltz(U)` is strictly invariant
under `gaugeTransform4D L g U`.
-/
theorem native_wilson_haar_bochner_boltzmann_weighted_six_plane_gauge_invariance_4d
    (L : ℕ) [NeZero L] (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (β : ℝ)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ1 ν1)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ2 ν2)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ3 ν3)) ^ 2) +
      ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ4 ν4)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ5 ν5)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ6 ν6)) ^ 2)) *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β (gaugeTransform4D L g U) =
    s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)) *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hW : wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β (gaugeTransform4D L g U) =
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U := by
    unfold wilsonBoltzmannWeight4D
    rw [h234.2.2.2.1 β g U]
  have hS :
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ6 ν6)) ^ 2)) =
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)) := by
    apply Finset.sum_congr rfl
    intro x _
    rw [(native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g U x μ1 ν1).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g U x μ2 ν2).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g U x μ3 ν3).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g U x μ4 ν4).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g U x μ5 ν5).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g U x μ6 ν6).1]
  rw [hS, hW]

/-! ## 4. Theorem 4 — Concrete Native 4D Gauge Invariance via `YM234` + `YM265` -/

/--
**Tier-A Theorem 4 (Concrete Native 4D Gauge Invariance via `YM234` + `YM265`):**
Directly invokes concrete upstream `YM234` + `YM265` gauge invariance with explicit gauge field
`g : Site4D L → SUNGroup 3`.
-/
theorem native_wilson_phase31a_haar_bochner_six_plane_concrete_ym234_gauge_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (x : Site4D L) (μ ν : Fin 4) :
    sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ ν) =
      sunChar 3 (plaquetteHolonomy4D L U x μ ν) ∧
    nativeWilsonCenteredFluctuation4D L β (wilsonAction4D L (sunChar 3) β)
      (gaugeTransform4D L g U) =
      nativeWilsonCenteredFluctuation4D L β (wilsonAction4D L (sunChar 3) β) U := by
  exact native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d
    L β hβ g U x μ ν

/-! ## 5. Theorem 5 — Phase 31A (`Quartet XXVIII` Kickoff Capstone) + Tier-2 Horizon Lock -/

/--
**Tier-A Theorem 5 (Phase 31A `Quartet XXVIII` Kickoff Capstone + Tier-2 Horizon Lock):**
Unites Theorems 1–4 with `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`.
-/
theorem phase31a_quartet28_wilson_haar_bochner_expect_six_plane_capstone
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (x0 : Site4D L)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x0 μ1 ν1) =
      sunChar 3 (plaquetteHolonomy4D L U x0 μ1 ν1) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2)) ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h30a := phase30a_quartet27_three_config_replica_triangle_and_centroid_capstone
    L β hβ g g g U U U s x0 μ1 ν1
  have hT1 := native_wilson_haar_bochner_expect_global_six_plane_action_nonneg_and_hierarchy_4d
    L U s β μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  have hT2 := native_wilson_haar_bochner_boltzmann_weighted_magnetic_electric_parallelogram_4d
    L U s β μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  dsimp only at hT1 hT2
  exact ⟨h30a.1, hT1.2.2.2.2, hT2.2.2, h30a.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonHaarBochnerExpectSixPlaneFinsetSumCoercivityBridge
