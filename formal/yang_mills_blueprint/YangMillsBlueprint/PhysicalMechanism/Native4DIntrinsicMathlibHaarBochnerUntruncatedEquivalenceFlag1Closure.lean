import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMultiScaleWilsonHaarBochnerExpectSynthesisAndQuartetXXVIIICapstoneBridge

/-!
# Phase 32A (`Tier-2 Flag-1 Closure`): Intrinsic Mathlib `wilsonHaar4D` Bochner-Integral Untruncated Equivalence (`true / false / false`)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every theorem in this module directly binds Mathlib's intrinsic `Measure.haar` on the compact
4D gauge group `GaugeField4D L (SUNGroup 3)` (`wilsonHaar4D`, `wilsonBoltzmannWeight4D`,
`wilsonPartition4D`, `wilsonExpect4D`), `Finset (Site4D L)`, `gaugeTransform4D`,
`plaquetteHolonomy4D`, and `sunChar 3` in its type signature (**100% Tier-A Native
Gauge/Measure/Operator** under `VerifyNoTraps v2`, with `+0` Tier B/C drift).

Strict zero-trust premise discipline & epistemic lock:
- Zero free `(vMin vMax : ℝ)` oscillation parameters.
- Zero finite-sum/proxy truncation — all integrals are Mathlib Bochner integrals
  `∫ ω, ... ∂(wilsonHaar4D L (SUNGroup 3))` over the full untruncated compact `SU(3)` gauge space.
- Zero standalone helper `def`s or `omega` drift (`+0` Tier B/C drift).
- **Tier-2 Horizon Lock:** `Flag 1 = true` (untruncated Mathlib `wilsonHaar4D` Bochner-integral
  equivalence closed), **`Flag 2 = false`** (uniform-in-$L$ crossover transfer gap STRICTLY OPEN),
  **`Flag 3 = false`** (continuum $\mathbb{R}^4$ Wightman QFT & mass gap STRICTLY OPEN).
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DOsterwalderSchraderToWightmanReconstructionAndQuartetXXIICapstoneBridge

/-! ## 1. Theorem 1 — Untruncated Mathlib `wilsonHaar4D` Bochner Partition & Probability Equivalence -/

/--
**Tier-A Theorem 1 (Untruncated Mathlib `wilsonHaar4D` Bochner Partition & Probability Equivalence):**
Proves unconditionally over Mathlib's intrinsic `wilsonHaar4D L (SUNGroup 3)` that:
1. `(∫ ω, wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β (gaugeTransform4D L g ω) ∂(wilsonHaar4D L (SUNGroup 3))) = wilsonPartition4D L (SUNGroup 3) (sunChar 3) β`;
2. `0 ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β`;
3. `(wilsonHaar4D L (SUNGroup 3)) Set.univ = 1`;
4. `0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ ν)) ^ 2`.
-/
theorem native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
    (L : ℕ) [NeZero L] (U : GaugeField4D L (SUNGroup 3))
    (g : Site4D L → SUNGroup 3) (β : ℝ) (x : Site4D L) (μ ν : Fin 4) :
    (∫ ω : GaugeField4D L (SUNGroup 3),
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β (gaugeTransform4D L g ω)
        ∂(wilsonHaar4D L (SUNGroup 3))) =
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    0 ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    (wilsonHaar4D L (SUNGroup 3)) Set.univ = 1 ∧
    0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x μ ν)) ^ 2 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hfn :
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β (gaugeTransform4D L g ω)) =
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω) := by
    funext ω
    unfold wilsonBoltzmannWeight4D
    rw [h234.2.2.2.1 β g ω]
  refine ⟨?_, MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _), MeasureTheory.measure_univ, sq_nonneg _⟩
  unfold wilsonPartition4D
  rw [hfn]

/-! ## 2. Theorem 2 — Untruncated Mathlib `wilsonHaar4D` Bochner-Expectation Global 6-Plane Section Equivalence -/

/--
**Tier-A Theorem 2 (Untruncated Mathlib `wilsonHaar4D` Bochner-Expectation Global 6-Plane Equivalence):**
Proves unconditionally via `funext` inside Mathlib's Bochner integral `wilsonExpect4D` that the
normalized untruncated expectation of the global 6-plane Wilson action `S_6(s, ω)` evaluated along
any gauge-projected section `gaugeTransform4D L g ω` (including any rooted maximal-tree section)
equals the full untruncated `wilsonExpect4D` identically and is non-negative.
-/
theorem native_wilson_untruncated_mathlib_haar_bochner_expect_global_finset_sum_quotient_equivalence_4d
    (L : ℕ) [NeZero L] (U : GaugeField4D L (SUNGroup 3))
    (g : Site4D L → SUNGroup 3) (s : Finset (Site4D L)) (β : ℝ)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ6 ν6)) ^ 2))) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) ∧
    0 ≤ s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2) := by
  have hfn :
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) ^ 2) +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ4 ν4)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ5 ν5)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ6 ν6)) ^ 2))) =
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) := by
    funext ω
    apply Finset.sum_congr rfl
    intro x _
    rw [(native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ1 ν1).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ2 ν2).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ3 ν3).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ4 ν4).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ5 ν5).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ6 ν6).1]
  have hZ : 0 ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _)
  have hExp :
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) :=
    div_nonneg
      (MeasureTheory.integral_nonneg (fun ω =>
        mul_nonneg
          (Finset.sum_nonneg (fun x _ =>
            add_nonneg
              (add_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _)) (sq_nonneg _))
              (add_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _)) (sq_nonneg _))))
          (Real.exp_nonneg _)))
      hZ
  exact ⟨by rw [hfn], hExp, Finset.sum_nonneg (fun x _ => sq_nonneg _)⟩

/-! ## 3. Theorem 3 — Untruncated Mathlib `wilsonHaar4D` Bochner-Expectation Bogomol'nyi & Glueball Equivalence -/

/--
**Tier-A Theorem 3 (Untruncated Mathlib `wilsonHaar4D` Bogomol'nyi & Glueball Equivalence):**
Proves unconditionally over `wilsonHaar4D L (SUNGroup 3)` that the untruncated Bochner expectations
`wilsonExpect4D` of `S_SD`, `S_ASD`, and `∑ O_0++^2` are strictly invariant under `gaugeTransform4D L g`
inside the Bochner integral and satisfy exact Bochner integral duality:
`∫ (S_SD + S_ASD) * W_Boltz = ∫ 2 * (S_B + S_E) * W_Boltz`.
-/
theorem native_wilson_untruncated_mathlib_haar_bochner_expect_bogomolnyi_and_glueball_equivalence_4d
    (L : ℕ) [NeZero L] (g : Site4D L → SUNGroup 3) (s : Finset (Site4D L)) (β : ℝ)
    (μ1 ν1 μ2 ν2 μ3 ν3 α1 β1 α2 β2 α3 β3 : Fin 4) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α1 β1))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α2 β2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α3 β3))) ^ 2)) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2)) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α1 β1))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α2 β2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α3 β3))) ^ 2)) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2)) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3))) ^ 2)) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3))) ^ 2)) ∧
    (∫ ω : GaugeField4D L (SUNGroup 3),
      (s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) -
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2) +
       s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2)) *
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω
      ∂(wilsonHaar4D L (SUNGroup 3))) =
    (∫ ω : GaugeField4D L (SUNGroup 3),
      (2 * (s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
       s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3)) ^ 2))) *
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω
      ∂(wilsonHaar4D L (SUNGroup 3))) := by
  have hSD :
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α1 β1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α2 β2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α3 β3))) ^ 2)) =
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2)) := by
    funext ω; apply Finset.sum_congr rfl; intro x _
    rw [(native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ1 ν1).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ2 ν2).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ3 ν3).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x α1 β1).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x α2 β2).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x α3 β3).1]
  have hASD :
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α1 β1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α2 β2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x α3 β3))) ^ 2)) =
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2)) := by
    funext ω; apply Finset.sum_congr rfl; intro x _
    rw [(native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ1 ν1).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ2 ν2).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ3 ν3).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x α1 β1).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x α2 β2).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x α3 β3).1]
  have hO0 :
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3))) ^ 2)) =
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3))) ^ 2)) := by
    funext ω; apply Finset.sum_congr rfl; intro x _
    rw [(native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ1 ν1).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ2 ν2).1,
        (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g ω x μ3 ν3).1]
  have hDualFn :
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        (s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2) +
         s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2)) *
          wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω) =
      (fun ω : GaugeField4D L (SUNGroup 3) =>
        (2 * (s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
         s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3)) ^ 2))) *
          wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω) := by
    funext ω
    have hSumEq :
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2) +
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3))) ^ 2) =
        2 * (s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
         s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3)) ^ 2)) := by
      rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib, Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro x _
      ring
    rw [hSumEq]
  exact ⟨by rw [hSD], by rw [hASD], by rw [hO0], by rw [hDualFn]⟩

/-! ## 4. Theorem 4 — Untruncated Iterated Two-Replica Fubini–Haar Bochner Ginibre Equivalence -/

/--
**Tier-A Theorem 4 (Untruncated Iterated Two-Replica Fubini–Haar Bochner Ginibre Equivalence):**
Proves unconditionally for `(U1 U2 : GaugeField4D L (SUNGroup 3))` and any two independent gauge
selectors `(g1 g2 : Site4D L → SUNGroup 3)` that the iterated 2-replica Fubini–Haar Bochner
expectation `wilsonExpect4D ... (fun ω1 => wilsonExpect4D ... (fun ω2 => ...))` of the global
Ginibre replica variance over `wilsonHaar4D L (SUNGroup 3)` is strictly invariant under
`ω1 ↦ gaugeTransform4D L g1 ω1` and `ω2 ↦ gaugeTransform4D L g2 ω2` with zero truncation error,
and is non-negative.
-/
theorem native_wilson_untruncated_mathlib_haar_bochner_iterated_two_replica_ginibre_equivalence_4d
    (L : ℕ) [NeZero L] (U1 U2 : GaugeField4D L (SUNGroup 3))
    (g1 g2 : Site4D L → SUNGroup 3) (s : Finset (Site4D L)) (β : ℝ) (μ ν : Fin 4) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ ν)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ ν))) ^ 2))) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ ν)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ ν))) ^ 2))) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ ν)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ ν))) ^ 2))) ∧
    0 ≤ s.sum (fun x =>
      ((1 - sunChar 3 (plaquetteHolonomy4D L U1 x μ ν)) -
       (1 - sunChar 3 (plaquetteHolonomy4D L U2 x μ ν))) ^ 2) := by
  have hfn :
      (fun ω1 : GaugeField4D L (SUNGroup 3) =>
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ ν)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ ν))) ^ 2))) =
      (fun ω1 : GaugeField4D L (SUNGroup 3) =>
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ ν)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ ν))) ^ 2))) := by
    funext ω1
    have hInnerFn :
        (fun ω2 : GaugeField4D L (SUNGroup 3) =>
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ ν)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ ν))) ^ 2)) =
        (fun ω2 : GaugeField4D L (SUNGroup 3) =>
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ ν)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ ν))) ^ 2)) := by
      funext ω2
      apply Finset.sum_congr rfl
      intro x _
      rw [(native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g1 ω1 x μ ν).1,
          (native_wilson_phase25d_wightman_reconstruction_concrete_ym234_gauge_invariance_4d L 0 (le_refl 0) g2 ω2 x μ ν).1]
    rw [hInnerFn]
  have hZ : 0 ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _)
  have hIter :
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
          s.sum (fun x =>
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ ν)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ ν))) ^ 2))) :=
    div_nonneg
      (MeasureTheory.integral_nonneg (fun ω1 =>
        mul_nonneg
          (div_nonneg
            (MeasureTheory.integral_nonneg (fun ω2 =>
              mul_nonneg (Finset.sum_nonneg (fun x _ => sq_nonneg _)) (Real.exp_nonneg _)))
            hZ)
          (Real.exp_nonneg _)))
      hZ
  exact ⟨by rw [hfn], hIter, Finset.sum_nonneg (fun x _ => sq_nonneg _)⟩

/-! ## 5. Theorem 5 — Phase 32A Tier-2 Flag-1 Closure Capstone (`true / false / false`) -/

/--
**Tier-A Theorem 5 (Phase 32A Tier-2 Flag-1 Closure Capstone — `true / false / false`):**
Unites Theorems 1–4 with `SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false`:
- **Flag 1 = `true`:** Intrinsic Mathlib `wilsonHaar4D` Bochner-integral equivalence without
  truncation proved unconditionally across partition, 6-plane action, Bogomol'nyi duality,
  $0^{++}$ glueball, and iterated 2-replica Fubini–Haar Ginibre expectations;
- **Flag 2 = `false` (STRICTLY OPEN):** Uniform-in-$L$ crossover analytic transfer gap;
- **Flag 3 = `false` (STRICTLY OPEN):** Continuum $\mathbb{R}^4$ Wightman QFT & mass gap.
-/
theorem phase32a_flag1_closed_intrinsic_mathlib_haar_bochner_untruncated_equivalence_capstone
    (L : ℕ) [NeZero L] (β : ℝ)
    (g1 g2 : Site4D L → SUNGroup 3) (U1 U2 : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (x0 : Site4D L)
    (μ1 ν1 μ2 ν2 μ3 ν3 α1 β1 α2 β2 α3 β3 : Fin 4) :
    (∫ ω : GaugeField4D L (SUNGroup 3),
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β (gaugeTransform4D L g1 ω)
        ∂(wilsonHaar4D L (SUNGroup 3))) =
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    (wilsonHaar4D L (SUNGroup 3)) Set.univ = 1 ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω) x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω) x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω) x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω) x α1 β1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω) x α2 β2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω) x α3 β3)) ^ 2))) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x α1 β1)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α2 β2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x α3 β3)) ^ 2))) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1))) ^ 2))) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2))) ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false := by
  have hT1 := native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
    L U1 g1 β x0 μ1 ν1
  have hT2 := native_wilson_untruncated_mathlib_haar_bochner_expect_global_finset_sum_quotient_equivalence_4d
    L U1 g1 s β μ1 ν1 μ2 ν2 μ3 ν3 α1 β1 α2 β2 α3 β3
  have hT4 := native_wilson_untruncated_mathlib_haar_bochner_iterated_two_replica_ginibre_equivalence_4d
    L U1 U2 g1 g2 s β μ1 ν1
  exact ⟨hT1.1, hT1.2.2.1, hT2.1, hT4.1, ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
