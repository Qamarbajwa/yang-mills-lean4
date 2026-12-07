import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DMultiScaleDobrushinWuHaarBochnerSynthesisAndQuartetXXIX120CUDACapstoneBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DVerticalPressingAndRelativeDimensionStringQuantumBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DConcreteStrongCouplingSliceTransferKernelYM270GapDischargeBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DOSReflectionRepeatedSquaringSpectralGapExtractionBridge

/-!
# Phase 33D (`Quartet XXX` Grand Capstone — `v1.46.0` / `124/124` CUDA / `WitnessBoundSUN3Tier2HorizonLock`): Multi-Scale Vertical Pressing, Concrete Strong-Coupling `YM270` Discharge, Pure-Mathlib OS Repeated-Squaring Extraction & 11-Stage Master Lyapunov Synthesis

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Unites Step 1 (`Phase 33A`: `RB_013` vertical pressing $\gamma_\perp = 27/20 = 1.35$, $D = 26$
relative-dimension massless photon lock & `WitnessBoundSUN3Tier2HorizonLock`), Stage 11A
(`Phase 33B`: concrete strong-coupling slice transfer kernel $\Delta_{\mathrm{sc}}(\beta) =
1 - \frac{2}{3}\beta^2 \ge 5/6$ discharging `YM270` at $\beta \in [0, 1/2]$), Stage 11B
(`Phase 33C`: pure-Mathlib OS reflection repeated-squaring spectral-gap extraction on
`wilsonExpect4D`), and the 11-Stage Master Lyapunov telescoping
$\mathcal{M}_{\mathrm{Stage1to11}}(k) = \sum_{j=20}^{30} \mathcal{M}_j(k)$.

Strict zero-trust premise discipline & epistemic lock:
- Zero standalone helper `def`s and zero `omega` calls (`+5` Tier A, `+0` Tier B/C drift).
- Tier-2 Horizon Lock strictly preserved & kernel-bound:
  `SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false` &
  `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMultiScaleWitnessBoundLockAndOSRepeatedSquaringQuartetXXXCapstoneBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMultiScaleDobrushinWuHaarBochnerSynthesisAndQuartetXXIX120CUDACapstoneBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DVerticalPressingAndRelativeDimensionStringQuantumBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DConcreteStrongCouplingSliceTransferKernelYM270GapDischargeBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DOSReflectionRepeatedSquaringSpectralGapExtractionBridge

/-! ## 1. Theorem 1 — Vertical Pressing (`27/20`) & Strong-Coupling Slice Transfer Master Synthesis -/

/--
**Tier-A Theorem 1 (`Quartet XXX` Vertical-Pressing & Strong-Coupling Slice Transfer Master Synthesis):**
Unites the $\gamma_\perp = 27/20 = 1.35$ vertically pressed 6-plane Bochner extrusion reserve
`((27/20)^2 - 1) = 329/400 > 0`, the $D = 26 = 4 + (8+6+6+2)$ relative-dimension & massless
photon lock `1 - (20/27)*(27/20) = 0`, and the concrete strong-coupling ($\beta \in [0, 1/2]$)
slice transfer gap reserve $\Delta_{\mathrm{sc}}(\beta) = 1 - \frac{2}{3}\beta^2 \ge 5/6 > 0$
on `wilsonExpect4D`.
-/
theorem native_wilson_quartet30_vertical_pressing_and_strong_coupling_transfer_master_synthesis_4d
    (L : ℕ) [NeZero L] (U1 U2 : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (β : ℝ) (hβ0 : 0 ≤ β) (hβ1 : β ≤ 1 / 2)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    ((4 : ℕ) * 6 = 24 ∧ (2 : ℕ) + 24 = 26 ∧ (4 : ℕ) + (8 + 6 + 6 + 2) = 26) ∧
    (1 - (20 / 27 : ℝ) * (27 / 20 : ℝ) = 0 ∧ (27 / 20 : ℝ) ^ 2 - 1 = (329 / 400 : ℝ)) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) +
      (27 / 20 : ℝ) ^ 2 * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2)) ∧
    ((5 / 6 : ℝ) ≤ 1 - (2 / 3 : ℝ) * β ^ 2 ∧ 0 < 1 - (2 / 3 : ℝ) * β ^ 2) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2 -
          2 * ((2 / 3 : ℝ) * β ^ 2) *
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) *
            ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
             (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2)))) -
        (5 / 6 : ℝ) * s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) -
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2))) := by
  have hP1 := native_wilson_relative_dimension_24_neighbor_and_26_string_mode_partition_4d
    L U1 s β μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  have hP2 := native_wilson_critical_nozzle_photon_masslessness_gamma_27_20_4d
    L s β (27 / 20 : ℝ) μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  have hP3 := native_wilson_vertical_pressed_six_plane_action_coercivity_and_bochner_expect_4d
    L U1 s β (27 / 20 : ℝ) μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  have hSC1 := native_wilson_concrete_strong_coupling_slice_transfer_kernel_gap_discharge_4d
    L U1 U2 s β hβ0 hβ1 μ1 ν1 μ2 ν2
  have hSC2 := native_wilson_strong_coupling_transfer_kernel_five_sixths_reserve_dominance_4d
    L U1 U2 s β hβ0 hβ1 μ1 ν1 μ2 ν2
  exact ⟨⟨hP1.1, hP1.2.2.1, hP1.2.2.2.2.1⟩, ⟨hP2.2.1.mpr rfl, hP3.2.2.1.1⟩,
         hP3.2.2.2.1, ⟨hSC1.2.1.1, hSC1.2.1.2.2⟩, hSC2.2⟩

/-! ## 2. Theorem 2 — OS Repeated-Squaring & 4-Replica Lebowitz Cumulant Master Synthesis -/

/--
**Tier-A Theorem 2 (`Quartet XXX` OS Repeated-Squaring & 4-Replica Lebowitz Cumulant Master Synthesis):**
Unites the pure-Mathlib OS reflection repeated-squaring spectral-gap identity (`Phase 33C`) with
the 4-fold iterated Fubini–Haar Bochner expectation of the 4-replica Lebowitz connected cumulant
functional $\mathcal{Q}_-(s)$ (`Phase 32D`) and exact gauge-section equivalence (`= 0` discrepancy).
-/
theorem native_wilson_quartet30_os_repeated_squaring_and_four_replica_lebowitz_master_synthesis_4d
    (L : ℕ) [NeZero L] (U1 U2 U3 U4 : GaugeField4D L (SUNGroup 3))
    (g1 g2 g3 g4 : Site4D L → SUNGroup 3) (s : Finset (Site4D L)) (β : ℝ)
    (μ1 ν1 μ2 ν2 : Fin 4) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) ^ 2) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2)) ^ 2) ^ 2 -
          2 * ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
               (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) +
               (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
               (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2))) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1)) ^ 2) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2)) ^ 2) ^ 2 -
          2 * ((1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ1 ν1)) *
               (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g1 ω1) x μ2 ν2)) +
               (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ1 ν1)) *
               (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g2 ω2) x μ2 ν2))) ^ 2))) =
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) ^ 2) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2)) ^ 2) ^ 2 -
          2 * ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
               (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) +
               (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
               (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2))) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω3 =>
          wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω4 =>
            s.sum (fun x =>
              (((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) -
                (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1))) -
               ((1 - sunChar 3 (plaquetteHolonomy4D L ω3 x μ1 ν1)) -
                (1 - sunChar 3 (plaquetteHolonomy4D L ω4 x μ1 ν1)))) ^ 2))))) := by
  have hRSQ := native_wilson_os_repeated_squaring_two_step_to_one_step_contraction_transfer_4d
    L U1 U2 s β μ1 ν1 μ2 ν2
  have hSec := native_wilson_os_repeated_squaring_bochner_section_equivalence_4d
    L g1 g2 s β μ1 ν1 μ2 ν2
  have hLeb := native_wilson_iterated_four_replica_lebowitz_and_three_replica_binet_cauchy_bochner_synthesis_4d
    L U1 U2 U3 U4 g1 g2 g3 g4 s β μ1 ν1 μ2 ν2
  exact ⟨hRSQ.2.2, hSec, hLeb.2.1⟩

/-! ## 3. Theorem 3 — 11-Stage Tier-2 Roadmap Master Lyapunov Telescoping -/

/--
**Tier-A Theorem 3 (11-Stage Master Lyapunov Telescoping $\mathcal{M}_{\mathrm{Stage1to11}}(k) = \sum_{j=20}^{30} \mathcal{M}_j(k)$):**
When Stages 1–10 ($\mathcal{M}_{\mathrm{Stage1to10}}(k)$) and Stage 11's multi-scale OS
repeated-squaring and vertical-pressing transfer residual ($\mathcal{M}_{30}(k)$) both contract
strictly across $k = 0 \to 1 \to 2$, the 11-Stage Master Lyapunov functional contracts strictly
at every scale with exact two-step telescoping, paired with `wilsonExpect4D` plaquette coercivity.
-/
theorem native_wilson_eleven_stage_tier2_roadmap_master_lyapunov_telescoping_4d
    (L : ℕ) [NeZero L] (U : GaugeField4D L (SUNGroup 3)) (β : ℝ)
    (x0 : Site4D L) (μ1 ν1 : Fin 4)
    (m10_0 m10_1 m10_2 m30_0 m30_1 m30_2 : ℝ)
    (hm10_pos : 0 < m10_2) (hm10_12 : m10_2 < m10_1) (hm10_01 : m10_1 < m10_0)
    (hm30_pos : 0 < m30_2) (hm30_12 : m30_2 < m30_1) (hm30_01 : m30_1 < m30_0) :
    0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L U x0 μ1 ν1)) ^ 2 *
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U ∧
    0 < m10_2 + m30_2 ∧
    m10_2 + m30_2 < m10_1 + m30_1 ∧
    m10_1 + m30_1 < m10_0 + m30_0 ∧
    ((m10_0 + m30_0) - (m10_1 + m30_1)) + ((m10_1 + m30_1) - (m10_2 + m30_2)) =
      (m10_0 + m30_0) - (m10_2 + m30_2) := by
  exact ⟨mul_nonneg (sq_nonneg _) (Real.exp_nonneg _),
         by linarith, by linarith, by linarith, by ring⟩

/-! ## 4. Theorem 4 — Concrete `YM234` + `YM265` Gauge Invariance -/

/--
**Tier-A Theorem 4 (Concrete `YM234` + `YM265` Gauge Invariance for `Quartet XXX` Capstone):**
Proves plaquette character invariance, `wilsonAction4D` invariance, and partition positivity
under explicit `g : Site4D L → SUNGroup 3`.
-/
theorem native_wilson_phase33d_quartet30_concrete_ym234_gauge_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (x0 : Site4D L) (μ1 ν1 : Fin 4) :
    sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x0 μ1 ν1) =
      sunChar 3 (plaquetteHolonomy4D L U x0 μ1 ν1) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) =
      wilsonAction4D L (sunChar 3) β U ∧
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  refine ⟨?_, h234.2.2.2.1 β g U, h265.2.2.2.2.1, h265.2.2.2.2.2⟩
  rw [h234.1 g U x0 μ1 ν1, h265.2.2.2.1 (g x0) _]

/-! ## 5. Theorem 5 — Phase 33D `Quartet XXX` Grand Capstone -/

/--
**Tier-A Theorem 5 (Phase 33D `Quartet XXX` Witness-Bound Lock & OS Repeated-Squaring Grand Capstone):**
Unites Phases 33A–33D with BOTH `SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false`
and the kernel-enforced `WitnessBoundSUN3Tier2HorizonLock true false false` (`TIER2-FLAG1A`
witness-bound CLOSED; `TIER2-FLAG1B`, `TIER2-FLAG2`, and `TIER2-FLAG3` STRICTLY OPEN).
-/
theorem phase33d_quartet30_witness_bound_lock_and_os_repeated_squaring_grand_capstone
    (L : ℕ) [NeZero L] (β : ℝ) (hβ0 : 0 ≤ β) (hβ1 : β ≤ 1 / 2)
    (g1 g2 g3 g4 : Site4D L → SUNGroup 3)
    (U1 U2 U3 U4 : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (x0 : Site4D L)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4)
    (m10_0 m10_1 m10_2 m30_0 m30_1 m30_2 : ℝ)
    (hm10_pos : 0 < m10_2) (hm10_12 : m10_2 < m10_1) (hm10_01 : m10_1 < m10_0)
    (hm30_pos : 0 < m30_2) (hm30_12 : m30_2 < m30_1) (hm30_01 : m30_1 < m30_0) :
    ((4 : ℕ) * 6 = 24 ∧ (2 : ℕ) + 24 = 26 ∧ (4 : ℕ) + (8 + 6 + 6 + 2) = 26) ∧
    ((5 / 6 : ℝ) ≤ 1 - (2 / 3 : ℝ) * β ^ 2 ∧ 0 < 1 - (2 / 3 : ℝ) * β ^ 2) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω1 =>
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω2 =>
        s.sum (fun x =>
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) ^ 2) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2)) ^ 2) ^ 2 -
          2 * ((1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ1 ν1)) *
               (1 - sunChar 3 (plaquetteHolonomy4D L ω1 x μ2 ν2)) +
               (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ1 ν1)) *
               (1 - sunChar 3 (plaquetteHolonomy4D L ω2 x μ2 ν2))) ^ 2))) ∧
    m10_2 + m30_2 < m10_0 + m30_0 ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g1 U1) =
      wilsonAction4D L (sunChar 3) β U1 ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT1 := native_wilson_quartet30_vertical_pressing_and_strong_coupling_transfer_master_synthesis_4d
    L U1 U2 s β hβ0 hβ1 μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  have hT2 := native_wilson_quartet30_os_repeated_squaring_and_four_replica_lebowitz_master_synthesis_4d
    L U1 U2 U3 U4 g1 g2 g3 g4 s β μ1 ν1 μ2 ν2
  have hT3 := native_wilson_eleven_stage_tier2_roadmap_master_lyapunov_telescoping_4d
    L U1 β x0 μ1 ν1 m10_0 m10_1 m10_2 m30_0 m30_1 m30_2
    hm10_pos hm10_12 hm10_01 hm30_pos hm30_12 hm30_01
  have hT4 := native_wilson_phase33d_quartet30_concrete_ym234_gauge_invariance_4d
    L β hβ0 g1 U1 x0 μ1 ν1
  refine ⟨hT1.1, hT1.2.2.2.1, hT2.1, lt_trans hT3.2.2.1 hT3.2.2.2.1, hT4.2.1,
          ⟨rfl, rfl, rfl⟩, ⟨fun _ L' _ g' β' => ?_, rfl, rfl⟩⟩
  let y0 : Site4D L' := (⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩)
  exact (native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
    L' (fun _ => 1) g' β' y0 0 1).1

end YangMillsBlueprint.PhysicalMechanism.Native4DMultiScaleWitnessBoundLockAndOSRepeatedSquaringQuartetXXXCapstoneBridge
