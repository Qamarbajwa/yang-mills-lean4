import YangMillsBlueprint.Certificates.YM204_ClosedTubeHaarAndTwoRosettaDielectricCert

/-!
# YM205: Unconditional 4D `2^4` Hypercube 15-Link Spanning-Tree Gauge Elimination
#        and Coupled Matter-Light Photonic-Chip Sellmeier & Meissner Schur Theorem
#        (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false

open scoped BigOperators Matrix

/-- Explicit 16-vertex `Bool^4` (`2^4`) hypercube spanning-tree gauge field over any group `G`. -/
def ym205HypercubeTreeGauge {G : Type*} [Group G]
    (u0 : G) (u1 : Bool → G) (u2 : Bool → Bool → G) (u3 : Bool → Bool → Bool → G)
    (b0 b1 b2 b3 : Bool) : G :=
  (if b0 then u0 else 1) *
  (if b1 then u1 b0 else 1) *
  (if b2 then u2 b0 b1 else 1) *
  (if b3 then u3 b0 b1 b2 else 1)

/-- 1. UNCONDITIONAL 4D `2^4` HYPERCUBE 15-LINK SPANNING-TREE GAUGE ELIMINATION (`0` HYPOTHESES):
       Proves for ANY group `G` that `ym205HypercubeTreeGauge` fixes the block root `(F,F,F,F)` to `1`,
       gauges all `1 + 2 + 4 + 8 = 15` intra-block spanning-tree links identically to `1 : G`,
       reduces an intra-block 4-link plaquette to the inverse of a single fast gauged link,
       and leaves `2 * 2^4 - 15 = 17` fast intra-block links (`17 * 8 = 136` real `SU(3)` modes). -/
theorem ym205_unconditional_intrablock_hypercube_15_tree_gauge :
    (2 ^ 4 - 1 = 15 ∧ 1 + 2 + 4 + 8 = 15 ∧ 2 * 2 ^ 4 - 15 = 17 ∧ 17 * 8 = 136) ∧
    (∀ {G : Type*} [Group G]
       (u0 : G) (u1 : Bool → G) (u2 : Bool → Bool → G) (u3 : Bool → Bool → Bool → G) (ux01 : G),
       let g := ym205HypercubeTreeGauge u0 u1 u2 u3
       g false false false false = 1 ∧
       g false false false false * u0 * (g true false false false)⁻¹ = 1 ∧
       (∀ b0 : Bool, g b0 false false false * u1 b0 * (g b0 true false false)⁻¹ = 1) ∧
       (∀ b0 b1 : Bool, g b0 b1 false false * u2 b0 b1 * (g b0 b1 true false)⁻¹ = 1) ∧
       (∀ b0 b1 b2 : Bool, g b0 b1 b2 false * u3 b0 b1 b2 * (g b0 b1 b2 true)⁻¹ = 1) ∧
       u0 * u1 true * ux01⁻¹ * (u1 false)⁻¹ =
         (g false true false false * ux01 * (g true true false false)⁻¹)⁻¹) := by
  refine ⟨by decide, ?_⟩
  intro G _ u0 u1 u2 u3 ux01 g
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · dsimp [g, ym205HypercubeTreeGauge]; group
  · dsimp [g, ym205HypercubeTreeGauge]; group
  · intro b0; dsimp [g, ym205HypercubeTreeGauge]; group
  · intro b0 b1; dsimp [g, ym205HypercubeTreeGauge]; group
  · intro b0 b1 b2; dsimp [g, ym205HypercubeTreeGauge]; group
  · dsimp [g, ym205HypercubeTreeGauge]; group

/-- 2. UNCONDITIONAL COUPLED MATTER-LIGHT PHOTONIC-CHIP SELLMEIER & MEISSNER SCHUR THEOREM (`0` HYPOTHESES):
       Proves from first principles for the coupled polarization-photon `2 x 2` block Lagrangian:
       (a) Exact Schur completion eliminating dipole polarization `P` in favor of waveguide field `A`;
       (b) Exact Sellmeier refractive Schur dispersion `S = c^2 k^2 - ω^2 (1 + ω_p^2 / (ω_0^2 - ω^2))`;
       (c) Normal dielectric slow-light index enhancement `n^2 > 1` below resonance (`ω^2 < ω_0^2`);
       (d) Exact `ω_0 = 0` plasmonic / Meissner optical mass-gap dispersion `c^2 k^2 - ω^2 + ω_p^2`. -/
theorem ym205_unconditional_photonic_sellmeier_and_meissner_schur :
    (∀ (c k ω ω_p ω₀ P A : ℝ), ω₀ ^ 2 - ω ^ 2 ≠ 0 →
      (ω₀ ^ 2 - ω ^ 2) * P ^ 2 + 2 * (ω_p * ω) * P * A + (c ^ 2 * k ^ 2 - ω ^ 2) * A ^ 2 =
        (ω₀ ^ 2 - ω ^ 2) * (P + ((ω_p * ω) / (ω₀ ^ 2 - ω ^ 2)) * A) ^ 2 +
          (c ^ 2 * k ^ 2 - ω ^ 2 * (1 + ω_p ^ 2 / (ω₀ ^ 2 - ω ^ 2))) * A ^ 2) ∧
    (∀ (c k ω ω_p ω₀ : ℝ), ω₀ ^ 2 - ω ^ 2 ≠ 0 →
      (c ^ 2 * k ^ 2 - ω ^ 2) - (ω_p * ω) ^ 2 / (ω₀ ^ 2 - ω ^ 2) =
        c ^ 2 * k ^ 2 - ω ^ 2 * (1 + ω_p ^ 2 / (ω₀ ^ 2 - ω ^ 2))) ∧
    (∀ (ω ω_p ω₀ : ℝ), 0 < ω_p → ω ^ 2 < ω₀ ^ 2 →
      1 < 1 + ω_p ^ 2 / (ω₀ ^ 2 - ω ^ 2)) ∧
    (∀ (c k ω ω_p : ℝ), ω ≠ 0 →
      (c ^ 2 * k ^ 2 - ω ^ 2) - (ω_p * ω) ^ 2 / ((0 : ℝ) ^ 2 - ω ^ 2) =
        c ^ 2 * k ^ 2 - ω ^ 2 + ω_p ^ 2) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro c k ω ω_p ω₀ P A hden
    field_simp [hden]
    ring
  · intro c k ω ω_p ω₀ hden
    field_simp [hden]
    ring
  · intro ω ω_p ω₀ hωp hsub
    have hden : 0 < ω₀ ^ 2 - ω ^ 2 := by linarith
    have hfrac : 0 < ω_p ^ 2 / (ω₀ ^ 2 - ω ^ 2) := by positivity
    linarith
  · intro c k ω ω_p hω
    have hden : (0 : ℝ) ^ 2 - ω ^ 2 ≠ 0 := by
      intro h
      apply hω
      nlinarith
    field_simp [hden]
    ring

end YangMillsBlueprint.Certificates
