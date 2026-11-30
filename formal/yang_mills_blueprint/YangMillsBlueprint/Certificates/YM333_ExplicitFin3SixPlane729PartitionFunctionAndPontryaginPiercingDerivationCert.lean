/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM332_ExplicitFin8GellMannCasimirOperatorSumAndLieDerivativeGradientCeilingCert

/-!
# YM333: Explicit `Fin 3` Six-Plane `729`-Sector Partition Function and First-Principles Pontryagin Piercing Derivation

Formalizes the finite combinatorial statistical mechanics of the `3^6 = 729` `ℤ₃` vortex sectors on `𝕋⁴₂`:
1. `ym333_explicit_fin3_six_plane_729_partition_factorization_and_unity_count`:
   - 1-plane `Fin 3` sum: `z3OnePlanePartition w = 1 + 2 * w`.
   - 9-state dual-plane `Fin 3 × Fin 3` sum: `z3DualPlanePartition w = (1 + 2 * w)^2`.
   - 6-plane `729`-sector sum over `Fin 6 → Fin 3`:
     `z3SixPlanePartition w = (z3DualPlanePartition w)^3 = (1 + 2 * w)^6`.
   - Exact sector count and uniform limit (`w = 1`): `Fintype.card (Fin 6 → Fin 3) = 729` and
     `z3SixPlanePartition 1 = 729`.
2. `ym333_dual_plane_linking_sum_six_w_sq_derives_pontryagin_piercing_prob`:
   - Explicit 9-state `Fin 3 × Fin 3` dual-plane linking sum:
     `z3DualPlaneLinkingSum w = 6 * w^2`.
   - Exact character phase relation `z3DualPlanePhaseWeightedSum w = z3DualPlanePartition w - z3DualPlaneLinkingSum w`.
   - 6-plane phase expectation factorization `z3SixPlanePhaseWeightedSum w = (z3DualPlanePhaseWeightedSum w)^3`.
   - First-principles derivation of `pontryagin729PiercingProb w = (2/3) * (1 - (1 - 6*w^2/(1+2*w)^2)^3)`
     from the finite 729-sector partition ratio `(2/3) * (1 - z3SixPlanePhaseWeightedSum w / z3SixPlanePartition w)`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Single-plane `ℤ₃` Boltzmann weight (`0` untwisted has weight `1`, `±1` twists have weight `w`). -/
noncomputable def z3PlaneWeight (w : ℝ) : Fin 3 → ℝ
  | ⟨0, _⟩ => 1
  | ⟨1, _⟩ => w
  | ⟨2, _⟩ => w

/-- Real part of the `ℤ₃` Pontryagin phase `Re(ω^{k₁ k₂})` on a dual-plane pair `(k₁, k₂) : Fin 3 × Fin 3`. -/
noncomputable def z3DualPlanePhaseRe (k1 k2 : Fin 3) : ℝ :=
  if (k1.val * k2.val) % 3 = 0 then 1 else -(1 / 2 : ℝ)

/-- 1-plane `Fin 3` partition function `∑ k : Fin 3, z3PlaneWeight w k = 1 + 2 * w`. -/
noncomputable def z3OnePlanePartition (w : ℝ) : ℝ :=
  ∑ k : Fin 3, z3PlaneWeight w k

/-- 9-state dual-plane `Fin 3 × Fin 3` partition function `(1 + 2 * w)^2`. -/
noncomputable def z3DualPlanePartition (w : ℝ) : ℝ :=
  ∑ k1 : Fin 3, ∑ k2 : Fin 3, z3PlaneWeight w k1 * z3PlaneWeight w k2

/-- Full 6-plane `729`-sector `𝕋⁴₂` partition function over `Fin 6 → Fin 3`. -/
noncomputable def z3SixPlanePartition (w : ℝ) : ℝ :=
  ∑ k : Fin 6 → Fin 3, ∏ m : Fin 6, z3PlaneWeight w (k m)

/-- 9-state dual-plane linking sum `∑_{k₁,k₂} W(k₁) W(k₂) (1 - Re(ω^{k₁ k₂})) = 6 * w^2`. -/
noncomputable def z3DualPlaneLinkingSum (w : ℝ) : ℝ :=
  ∑ k1 : Fin 3, ∑ k2 : Fin 3,
    z3PlaneWeight w k1 * z3PlaneWeight w k2 * (1 - z3DualPlanePhaseRe k1 k2)

/-- 9-state dual-plane Pontryagin phase-weighted sum `∑_{k₁,k₂} W(k₁) W(k₂) Re(ω^{k₁ k₂})`. -/
noncomputable def z3DualPlanePhaseWeightedSum (w : ℝ) : ℝ :=
  ∑ k1 : Fin 3, ∑ k2 : Fin 3,
    z3PlaneWeight w k1 * z3PlaneWeight w k2 * z3DualPlanePhaseRe k1 k2

/-- Full 3-pair (6-plane) Pontryagin phase-weighted sum over all `(Fin 3 × Fin 3)^3 = 729` sectors. -/
noncomputable def z3SixPlanePhaseWeightedSum (w : ℝ) : ℝ :=
  ∑ k : Fin 3 → Fin 3 × Fin 3,
    ∏ p : Fin 3,
      z3PlaneWeight w (k p).1 * z3PlaneWeight w (k p).2 * z3DualPlanePhaseRe (k p).1 (k p).2

/--
**Theorem 1 (`YM333` Explicit `Fin 3` Six-Plane `729`-Sector Partition Factorization):**
Derives `z3OnePlanePartition w = 1 + 2 * w`, `z3DualPlanePartition w = (1 + 2 * w)^2`,
`z3SixPlanePartition w = (z3DualPlanePartition w)^3 = (1 + 2 * w)^6`, and `Z(1) = 729`.
-/
theorem ym333_explicit_fin3_six_plane_729_partition_factorization_and_unity_count (w : ℝ) :
    z3OnePlanePartition w = 1 + 2 * w ∧
    z3DualPlanePartition w = (1 + 2 * w) ^ 2 ∧
    z3SixPlanePartition w = z3DualPlanePartition w ^ 3 ∧
    z3SixPlanePartition w = (1 + 2 * w) ^ 6 ∧
    (Fintype.card (Fin 6 → Fin 3) = 729 ∧ z3SixPlanePartition 1 = 729) := by
  have h1 : z3OnePlanePartition w = 1 + 2 * w := by
    simp [z3OnePlanePartition, Fin.sum_univ_three, z3PlaneWeight]
    ring
  have h2 : z3DualPlanePartition w = (1 + 2 * w) ^ 2 := by
    simp [z3DualPlanePartition, Fin.sum_univ_three, z3PlaneWeight]
    ring
  have h6 : z3SixPlanePartition w = (1 + 2 * w) ^ 6 := by
    dsimp [z3SixPlanePartition]
    rw [← Fintype.prod_sum (fun (_ : Fin 6) (c : Fin 3) => z3PlaneWeight w c)]
    rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
    have h1_sum : (∑ c : Fin 3, z3PlaneWeight w c) = 1 + 2 * w := h1
    rw [h1_sum]
  have h_pair3 : z3SixPlanePartition w = z3DualPlanePartition w ^ 3 := by
    rw [h6, h2]
    ring
  have h_card : Fintype.card (Fin 6 → Fin 3) = 729 := by
    simp
  have h_at_one : z3SixPlanePartition 1 = 729 := by
    dsimp [z3SixPlanePartition]
    rw [← Fintype.prod_sum (fun (_ : Fin 6) (c : Fin 3) => z3PlaneWeight 1 c)]
    rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
    have h_one_sum : (∑ c : Fin 3, z3PlaneWeight 1 c) = 3 := by
      simp [Fin.sum_univ_three, z3PlaneWeight]
      norm_num
    rw [h_one_sum]
    norm_num
  exact ⟨h1, h2, h_pair3, h6, h_card, h_at_one⟩

/--
**Theorem 2 (`YM333` Dual-Plane Linking Sum `6*w^2` & Exact `729`-Sector Piercing Derivation):**
Derives `z3DualPlaneLinkingSum w = 6 * w^2`, `z3SixPlanePhaseWeightedSum w = (z3DualPlanePhaseWeightedSum w)^3`,
and recovers `pontryagin729PiercingProb w` identically from the finite 729-sector partition ratio.
-/
theorem ym333_dual_plane_linking_sum_six_w_sq_derives_pontryagin_piercing_prob
    (w : ℝ) (hw : 1 + 2 * w ≠ 0) :
    z3DualPlaneLinkingSum w = 6 * w ^ 2 ∧
    z3DualPlanePhaseWeightedSum w = z3DualPlanePartition w - z3DualPlaneLinkingSum w ∧
    z3SixPlanePhaseWeightedSum w = z3DualPlanePhaseWeightedSum w ^ 3 ∧
    (2 / 3 : ℝ) * (1 - z3SixPlanePhaseWeightedSum w / z3SixPlanePartition w) =
      pontryagin729PiercingProb w ∧
    (2 / 3 : ℝ) * (1 - (1 - z3DualPlaneLinkingSum w / z3DualPlanePartition w) ^ 3) =
      pontryagin729PiercingProb w := by
  have h_link : z3DualPlaneLinkingSum w = 6 * w ^ 2 := by
    simp [z3DualPlaneLinkingSum, Fin.sum_univ_three, z3PlaneWeight, z3DualPlanePhaseRe]
    ring
  have h_phase : z3DualPlanePhaseWeightedSum w = z3DualPlanePartition w - z3DualPlaneLinkingSum w := by
    simp only [z3DualPlanePhaseWeightedSum, z3DualPlanePartition, z3DualPlaneLinkingSum]
    simp only [Fin.sum_univ_three, z3PlaneWeight, z3DualPlanePhaseRe]
    ring
  have h_six_phase : z3SixPlanePhaseWeightedSum w = z3DualPlanePhaseWeightedSum w ^ 3 := by
    dsimp [z3SixPlanePhaseWeightedSum]
    rw [← Fintype.prod_sum (fun (_ : Fin 3) (c : Fin 3 × Fin 3) =>
      z3PlaneWeight w c.1 * z3PlaneWeight w c.2 * z3DualPlanePhaseRe c.1 c.2)]
    rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
    have h_prod_sum :
        (∑ c : Fin 3 × Fin 3, z3PlaneWeight w c.1 * z3PlaneWeight w c.2 * z3DualPlanePhaseRe c.1 c.2) =
          z3DualPlanePhaseWeightedSum w := by
      rw [Fintype.sum_prod_type]
      rfl
    rw [h_prod_sum]
  have h_part := ym333_explicit_fin3_six_plane_729_partition_factorization_and_unity_count w
  have h_dual_eq : z3DualPlanePartition w = (1 + 2 * w) ^ 2 := h_part.2.1
  have h_six_eq : z3SixPlanePartition w = z3DualPlanePartition w ^ 3 := h_part.2.2.1
  have h_dual_ne : z3DualPlanePartition w ≠ 0 := by
    rw [h_dual_eq]
    exact pow_ne_zero 2 hw
  have h_ratio_link :
      (2 / 3 : ℝ) * (1 - (1 - z3DualPlaneLinkingSum w / z3DualPlanePartition w) ^ 3) =
        pontryagin729PiercingProb w := by
    rw [h_link, h_dual_eq]
    rfl
  have h_ratio_six :
      (2 / 3 : ℝ) * (1 - z3SixPlanePhaseWeightedSum w / z3SixPlanePartition w) =
        pontryagin729PiercingProb w := by
    rw [h_six_phase, h_six_eq, ← div_pow, h_phase]
    have h_split :
        (z3DualPlanePartition w - z3DualPlaneLinkingSum w) / z3DualPlanePartition w =
          1 - z3DualPlaneLinkingSum w / z3DualPlanePartition w := by
      field_simp [h_dual_ne]
    rw [h_split, h_ratio_link]
  exact ⟨h_link, h_phase, h_six_phase, h_ratio_six, h_ratio_link⟩

#print axioms ym333_explicit_fin3_six_plane_729_partition_factorization_and_unity_count
#print axioms ym333_dual_plane_linking_sum_six_w_sq_derives_pontryagin_piercing_prob

end YangMillsBlueprint.Certificates
