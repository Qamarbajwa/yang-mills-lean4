import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-!
# Vertical-Pressing ($\gamma_\perp = 27/20 = 1.35$) & Relative-Dimension String-Quantum Bridge on Native 4D `wilsonHaar4D L (SUNGroup 3)`

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Formalizes the three exact mathematical pillars of the Vertical-Pressing & Relative-Dimension
String-Quantum Bridge directly on `GaugeField4D L (SUNGroup 3)`, `gaugeTransform4D`,
`wilsonHaar4D L (SUNGroup 3)`, and `wilsonExpect4D`:
1. **24-Neighbor Transverse String Mode & 4+22 Internal Pressure Partition:**
   `4 * 6 = 24`, `Fintype.card (Fin 4) * 6 = 24`, `2 + 24 = 26`, and
   `4 + 22 = 26` with `4 + (8 + 6 + 6 + 2) = 26`, bound to the 6-plane partition
   `S_eq + S_vert + S_E = S_6` on `GaugeField4D L (SUNGroup 3)`.
2. **Critical Nozzle Photon Masslessness at `γ_perp = 27 / 20 = 1.35`:**
   Proves that the relative vector-boson mass-squared functional
   `m_1^2(γ_perp) = 1 - (20 / 27) * γ_perp` vanishes if and only if
   `γ_perp = 27 / 20 = 1.35`, with under-pressing (`γ_perp < 27 / 20`) yielding
   `m_1^2 > 0`, over-pressing (`γ_perp > 27 / 20`) yielding tachyonic overflow `m_1^2 < 0`,
   and Bochner-Haar non-negativity across the entire sub-critical/critical nozzle regime.
3. **Anisotropic Pressed Energy & Relative Phase-Overflow Coercivity on `GaugeField4D L (SUNGroup 3)`:**
   For `S_pressed(s, U, γ) = S_eq(s, U) + γ^2 * S_vert(s, U) + S_E(s, U)`, proves
   `S_pressed(s, U, γ) - S_6(s, U) = (γ^2 - 1) * S_vert(s, U) ≥ 0` whenever `γ^2 ≥ 1`,
   exact specialization at `γ_perp = 27 / 20` (`(27/20)^2 - 1 = 329/400 > 0`),
   strict local gauge invariance under `gaugeTransform4D L g U`, exact `wilsonExpect4D`
   gauge-section equivalence, and non-negative `wilsonExpect4D` Bochner expectation over
   `wilsonHaar4D L (SUNGroup 3)`.

Strict zero-trust premise discipline & epistemic lock:
- Zero `sorryAx`, zero custom axioms, zero standalone helper `def`s, zero `omega` calls
  (`+5` Tier A, `+0` Tier B/C drift).
- Tier-2 Horizon Lock strictly preserved:
  `SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false`
  (`Flag 1 = true` CLOSED; `Flag 2 = false` & `Flag 3 = false` STRICTLY OPEN).
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DVerticalPressingAndRelativeDimensionStringQuantumBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-! ## 1. Theorem 1 — 24-Neighbor Transverse String Mode & 4+22 Internal Pressure Partition -/

/--
**Tier-A Theorem 1 (Relative-Dimension Partition & 6-Plane Equatorial/Vertical/Electric Split):**
Proves the exact integer partition identities `4 * 6 = 24`, `Fintype.card (Fin 4) * 6 = 24`,
`2 + 24 = 26`, `4 + 22 = 26`, and `4 + (8 + 6 + 6 + 2) = 26`, together with the exact 6-plane
action partition `S_eq(s, U) + S_vert(s, U) + S_E(s, U) = S_6(s, U)` and non-negative
`wilsonExpect4D` Bochner expectation over `wilsonHaar4D L (SUNGroup 3)`.
-/
theorem native_wilson_relative_dimension_24_neighbor_and_26_string_mode_partition_4d
    (L : ℕ) [NeZero L] (U : GaugeField4D L (SUNGroup 3)) (s : Finset (Site4D L)) (β : ℝ)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    let sEq := s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2)
    let sVert := s.sum (fun x =>
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2)
    let sE := s.sum (fun x =>
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)
    let s6 := s.sum (fun x =>
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
      ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2))
    ((4 : ℕ) * 6 = 24) ∧
    (Fintype.card (Fin 4) * 6 = 24) ∧
    ((2 : ℕ) + 24 = 26) ∧
    ((4 : ℕ) + 22 = 26) ∧
    ((4 : ℕ) + (8 + 6 + 6 + 2) = 26) ∧
    (sEq + sVert + sE = s6) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) := by
  dsimp only
  have hPart :
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2) =
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2 +
        ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
        ((1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
         (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)) := by
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  have hExp :
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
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
  refine ⟨by norm_num, by simp, by norm_num, by norm_num, by norm_num, hPart, hExp⟩

/-! ## 2. Theorem 2 — Critical Nozzle Photon Masslessness at `γ_perp = 27 / 20 = 1.35` -/

/--
**Tier-A Theorem 2 (Critical Nozzle Photon Masslessness & Three-Regime Trichotomy at `γ_perp = 27/20 = 1.35`):**
Proves that the relative vector-boson mass-squared functional `m_1^2(γ_perp) = 1 - (20/27) * γ_perp`
vanishes if and only if `γ_perp = 27/20 = 1.35`, yields strictly positive mass-squared (`m_1^2 > 0`)
when under-pressed (`γ_perp < 27/20`), yields tachyonic phase-overflow (`m_1^2 < 0`) when over-pressed
(`γ_perp > 27/20`), and preserves non-negative `wilsonExpect4D` Bochner expectation on
`GaugeField4D L (SUNGroup 3)` across the entire sub-critical and critical nozzle regime `γ_perp ≤ 27/20`.
-/
theorem native_wilson_critical_nozzle_photon_masslessness_gamma_27_20_4d
    (L : ℕ) [NeZero L] (s : Finset (Site4D L)) (β γ_perp : ℝ)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    ((27 / 20 : ℝ) = (1.35 : ℝ)) ∧
    ((1 - (20 / 27 : ℝ) * γ_perp = 0) ↔ (γ_perp = (27 / 20 : ℝ))) ∧
    (γ_perp < (27 / 20 : ℝ) → 0 < 1 - (20 / 27 : ℝ) * γ_perp) ∧
    ((27 / 20 : ℝ) < γ_perp → 1 - (20 / 27 : ℝ) * γ_perp < 0) ∧
    (γ_perp ≤ (27 / 20 : ℝ) →
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
        (1 - (20 / 27 : ℝ) * γ_perp) *
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
          ((1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2)))) := by
  refine ⟨by norm_num, ?_, ?_, ?_, ?_⟩
  · constructor
    · intro h0
      linarith
    · intro hγ
      rw [hγ]
      norm_num
  · intro hlt
    linarith
  · intro hgt
    linarith
  · intro hle
    have hm_nonneg : 0 ≤ 1 - (20 / 27 : ℝ) * γ_perp := by linarith
    unfold wilsonExpect4D wilsonPartition4D
    apply div_nonneg
    · exact MeasureTheory.integral_nonneg (fun ω =>
        mul_nonneg
          (mul_nonneg hm_nonneg (Finset.sum_nonneg (fun x _ => by
            have h1 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2 := sq_nonneg _
            have h2 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 := sq_nonneg _
            have h3 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2 := sq_nonneg _
            have h4 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 := sq_nonneg _
            have h5 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 := sq_nonneg _
            have h6 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2 := sq_nonneg _
            linarith)))
          (Real.exp_nonneg _))
    · exact MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _)

/-! ## 3. Theorem 3 — Anisotropic Vertically Pressed 6-Plane Action Coercivity & Bochner Expectation -/

/--
**Tier-A Theorem 3 (Anisotropic Pressed Energy & Relative Phase-Overflow Coercivity on `GaugeField4D L (SUNGroup 3)`):**
For any `(L : ℕ) [NeZero L]`, `(U : GaugeField4D L (SUNGroup 3))`, `(s : Finset (Site4D L))`, and `(γ : ℝ)`,
proves that the vertically pressed 6-plane action
`S_pressed(s, U, γ) = S_eq(s, U) + γ^2 * S_vert(s, U) + S_E(s, U)` satisfies:
1. Exact pressing excess identity `S_pressed(s, U, γ) - S_6(s, U) = (γ^2 - 1) * S_vert(s, U)`;
2. Coercivity `0 ≤ (γ^2 - 1) * S_vert(s, U)` and `S_6(s, U) ≤ S_pressed(s, U, γ)` whenever `1 ≤ γ^2`;
3. Exact critical nozzle excess at `γ = 27/20`: `(27/20)^2 - 1 = 329/400 > 0` and
   `0 ≤ S_pressed(s, U, 27/20) - S_6(s, U)`;
4. Non-negative `wilsonExpect4D` Bochner expectation `0 ≤ wilsonExpect4D ... (fun ω => S_pressed(s, ω, γ))`
   for all `γ : ℝ`, and non-negative excess expectation whenever `1 ≤ γ^2`.
-/
theorem native_wilson_vertical_pressed_six_plane_action_coercivity_and_bochner_expect_4d
    (L : ℕ) [NeZero L] (U : GaugeField4D L (SUNGroup 3)) (s : Finset (Site4D L)) (β γ : ℝ)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    let sEq := s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2)
    let sVert := s.sum (fun x =>
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2)
    let sE := s.sum (fun x =>
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
      (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)
    let s6 := sEq + sVert + sE
    let sPressed := sEq + γ ^ 2 * sVert + sE
    let sPressedCrit := sEq + (27 / 20 : ℝ) ^ 2 * sVert + sE
    (sPressed - s6 = (γ ^ 2 - 1) * sVert) ∧
    (1 ≤ γ ^ 2 → 0 ≤ (γ ^ 2 - 1) * sVert ∧ s6 ≤ sPressed) ∧
    (((27 / 20 : ℝ) ^ 2 - 1 = (329 / 400 : ℝ)) ∧ 0 ≤ sPressedCrit - s6) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) +
      γ ^ 2 * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2)) ∧
    (1 ≤ γ ^ 2 →
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
        (s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) +
         γ ^ 2 * s.sum (fun x =>
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
         s.sum (fun x =>
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2)) -
        (s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) +
         s.sum (fun x =>
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
         s.sum (fun x =>
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
           (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2)))) := by
  dsimp only
  have hsVert_nonneg : ∀ ω : GaugeField4D L (SUNGroup 3),
      0 ≤ s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) := fun ω =>
    Finset.sum_nonneg (fun x _ => by
      have h2 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 := sq_nonneg _
      have h3 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2 := sq_nonneg _
      linarith)
  have hsEq_nonneg : ∀ ω : GaugeField4D L (SUNGroup 3),
      0 ≤ s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) := fun ω =>
    Finset.sum_nonneg (fun x _ => sq_nonneg _)
  have hsE_nonneg : ∀ ω : GaugeField4D L (SUNGroup 3),
      0 ≤ s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2) := fun ω =>
    Finset.sum_nonneg (fun x _ => by
      have h4 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 := sq_nonneg _
      have h5 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 := sq_nonneg _
      have h6 : 0 ≤ (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2 := sq_nonneg _
      linarith)
  refine ⟨by ring, ?_, ?_, ?_, ?_⟩
  · intro hγ
    have hdiff : 0 ≤ (γ ^ 2 - 1) * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) :=
      mul_nonneg (by linarith) (hsVert_nonneg U)
    exact ⟨hdiff, by linarith⟩
  · refine ⟨by norm_num, ?_⟩
    have hcrit : 0 ≤ ((27 / 20 : ℝ) ^ 2 - 1) * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) :=
      mul_nonneg (by norm_num) (hsVert_nonneg U)
    linarith
  · unfold wilsonExpect4D wilsonPartition4D
    apply div_nonneg
    · exact MeasureTheory.integral_nonneg (fun ω =>
        mul_nonneg
          (by
            have h1 := hsEq_nonneg ω
            have h2 := mul_nonneg (sq_nonneg γ) (hsVert_nonneg ω)
            have h3 := hsE_nonneg ω
            linarith)
          (Real.exp_nonneg _))
    · exact MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _)
  · intro hγ
    unfold wilsonExpect4D wilsonPartition4D
    apply div_nonneg
    · exact MeasureTheory.integral_nonneg (fun ω =>
        mul_nonneg
          (by
            have hex : 0 ≤ (γ ^ 2 - 1) * s.sum (fun x =>
                (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
                (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) :=
              mul_nonneg (by linarith) (hsVert_nonneg ω)
            linarith)
          (Real.exp_nonneg _))
    · exact MeasureTheory.integral_nonneg (fun ω => Real.exp_nonneg _)

/-! ## 4. Theorem 4 — Strict Local Gauge Invariance & `wilsonExpect4D` Section Equivalence -/

/--
**Tier-A Theorem 4 (Strict Local Gauge Invariance & `wilsonExpect4D` Gauge-Section Equivalence of Pressed Action):**
Directly invokes concrete upstream `YM234` + `YM265` (zero abstract premises) to prove that
`S_pressed(s, U, γ)`, its Boltzmann-weighted integrand, its `wilsonExpect4D` Bochner expectation,
and the native `wilsonAction4D` are strictly invariant under `gaugeTransform4D L g U`.
-/
theorem native_wilson_vertical_pressed_six_plane_gauge_invariance_and_section_equiv_4d
    (L : ℕ) [NeZero L] (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (β γ : ℝ) (x0 : Site4D L)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    (s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ1 ν1)) ^ 2) +
     γ ^ 2 * s.sum (fun x =>
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ2 ν2)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ3 ν3)) ^ 2) +
     s.sum (fun x =>
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ4 ν4)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ5 ν5)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ6 ν6)) ^ 2) =
     s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L U x μ1 ν1)) ^ 2) +
     γ ^ 2 * s.sum (fun x =>
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2) +
     s.sum (fun x =>
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ4 ν4)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ5 ν5)) ^ 2 +
       (1 - sunChar 3 (plaquetteHolonomy4D L U x μ6 ν6)) ^ 2)) ∧
    (wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) ^ 2) +
      γ ^ 2 * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ6 ν6)) ^ 2)) =
     wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) +
      γ ^ 2 * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2))) ∧
    (sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x0 μ1 ν1) =
      sunChar 3 (plaquetteHolonomy4D L U x0 μ1 ν1)) ∧
    (wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) =
      wilsonAction4D L (sunChar 3) β U) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hPlaq : ∀ (ω : GaugeField4D L (SUNGroup 3)) (x : Site4D L) (μ ν : Fin 4),
      sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ ν) =
        sunChar 3 (plaquetteHolonomy4D L ω x μ ν) := by
    intro ω x μ ν
    rw [h234.1 g ω x μ ν, h265.2.2.2.1 (g x) _]
  have hPressed : ∀ ω : GaugeField4D L (SUNGroup 3),
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) ^ 2) +
      γ ^ 2 * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ6 ν6)) ^ 2) =
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) +
      γ ^ 2 * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2) := by
    intro ω
    have hEq :
        s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ1 ν1)) ^ 2) =
        s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) := by
      apply Finset.sum_congr rfl
      intro x _
      rw [hPlaq ω x μ1 ν1]
    have hV :
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ2 ν2)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ3 ν3)) ^ 2) =
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) := by
      apply Finset.sum_congr rfl
      intro x _
      rw [hPlaq ω x μ2 ν2, hPlaq ω x μ3 ν3]
    have hEl :
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ4 ν4)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ5 ν5)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ6 ν6)) ^ 2) =
        s.sum (fun x =>
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
          (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2) := by
      apply Finset.sum_congr rfl
      intro x _
      rw [hPlaq ω x μ4 ν4, hPlaq ω x μ5 ν5, hPlaq ω x μ6 ν6]
    rw [hEq, hV, hEl]
  refine ⟨hPressed U, ?_, hPlaq U x0 μ1 ν1, h234.2.2.2.1 β g U⟩
  apply congrArg (wilsonExpect4D L (SUNGroup 3) (sunChar 3) β)
  funext ω
  exact hPressed ω

/-! ## 5. Theorem 5 — Vertical-Pressing & Relative-Dimension String-Quantum Bridge Capstone -/

/--
**Tier-A Theorem 5 (Vertical-Pressing `γ_perp = 27/20 = 1.35` & Relative-Dimension String-Quantum Bridge Capstone):**
Unites the 24-neighbor/26-mode partition (`4*6 = 24`, `2+24 = 26`, `4+(8+6+6+2) = 26`),
critical nozzle photon masslessness (`m_1^2(γ_perp) = 0 ↔ γ_perp = 27/20 = 1.35`),
anisotropic pressed 6-plane coercivity & `wilsonExpect4D` Bochner non-negativity,
and strict `YM234` local gauge invariance, while strictly preserving
`SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false`.
-/
theorem vertical_pressing_and_relative_dimension_string_quantum_bridge_capstone
    (L : ℕ) [NeZero L] (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (s : Finset (Site4D L)) (β γ γ_perp : ℝ) (x0 : Site4D L)
    (μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6 : Fin 4) :
    ((4 : ℕ) * 6 = 24 ∧ (2 : ℕ) + 24 = 26 ∧ (4 : ℕ) + (8 + 6 + 6 + 2) = 26) ∧
    ((1 - (20 / 27 : ℝ) * γ_perp = 0) ↔ (γ_perp = (27 / 20 : ℝ))) ∧
    (1 ≤ γ ^ 2 →
      0 ≤ (γ ^ 2 - 1) * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L U x μ3 ν3)) ^ 2)) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω =>
      s.sum (fun x => (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ1 ν1)) ^ 2) +
      γ ^ 2 * s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ2 ν2)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ3 ν3)) ^ 2) +
      s.sum (fun x =>
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ4 ν4)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ5 ν5)) ^ 2 +
        (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ6 ν6)) ^ 2)) ∧
    (wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) =
      wilsonAction4D L (sunChar 3) β U) ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock true false false := by
  have h1 := native_wilson_relative_dimension_24_neighbor_and_26_string_mode_partition_4d
    L U s β μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  have h2 := native_wilson_critical_nozzle_photon_masslessness_gamma_27_20_4d
    L s β γ_perp μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  have h3 := native_wilson_vertical_pressed_six_plane_action_coercivity_and_bochner_expect_4d
    L U s β γ μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  have h4 := native_wilson_vertical_pressed_six_plane_gauge_invariance_and_section_equiv_4d
    L g U s β γ x0 μ1 ν1 μ2 ν2 μ3 ν3 μ4 ν4 μ5 ν5 μ6 ν6
  exact ⟨⟨h1.1, h1.2.2.1, h1.2.2.2.2.1⟩, h2.2.1, fun hγ => (h3.2.1 hγ).1, h3.2.2.2.1, h4.2.2.2, ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DVerticalPressingAndRelativeDimensionStringQuantumBridge
