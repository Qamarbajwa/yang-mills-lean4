/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM400_GrandCenturyDecaDecalogueMilestone400SynthesisAndOpenHorizonLockCert

set_option linter.style.longLine false

/-!
# YM401: Explicit `W(B_4)` Hypercubic Glueball Spin-Parity Projectors (`0^{++}` Scalar Breathing, `2^{++}` Tensor Quadrupole, `0^{-+}` Hodge Axial Pseudoscalar) and Exact Parseval 6-Plane Action Decomposition

This certificate (promoted into Decalogue XI Part 1 from the archived `W(B_4)` glueball branch)
formalizes the explicit `Fin 3` irreducible `W(B_4)` hypercubic glueball channel decomposition on
the 6 plaquette planes `(E_0, E_1, E_2, B_0, B_1, B_2)`:

1. `ym401_wb4_glueball_0pp_2pp_0mp_orthogonal_parseval_action_decomposition`:
   Defines on `(E, B : Fin 3 → ℝ)`:
   - `scalar0ppBreathingMode E B = ∑_{i : Fin 3} (E i + B i)` (`0^{++}` scalar glueball breathing mode)
   - `pseudoscalar0mpAxialMode E B = ∑_{i : Fin 3} (E i - B i)` (`0^{-+}` pseudoscalar Hodge axial mode)
   - `tensor2ppQuadrupoleMode1 E B = (E 0 + B 0) - (E 1 + B 1)` (`2^{++}` tensor quadrupole doublet 1)
   - `tensor2ppQuadrupoleMode2 E B = (E 0 + B 0) + (E 1 + B 1) - 2 * (E 2 + B 2)` (`2^{++}` tensor quadrupole doublet 2).
   Proves by explicit summation over `Fin 3`:
   - **Exact `0^{++} ⊕ 2^{++}` Symmetric Channel Parseval Decomposition:**
     `∑_{i : Fin 3} (E i + B i)^2 = (1 / 3) * (scalar0ppBreathingMode E B)^2 + (1 / 2) * (tensor2ppQuadrupoleMode1 E B)^2 + (1 / 6) * (tensor2ppQuadrupoleMode2 E B)^2`.
   - **Exact 6-Plane Yang-Mills Action Decomposition into Self-Dual (`E + B`) & Anti-Self-Dual (`E - B`) Channels:**
     `∑_{i : Fin 3} (E i + B i)^2 + ∑_{i : Fin 3} (E i - B i)^2 = 2 * sixPlaneYangMillsAction E B`.
   - **`0^{++}` Scalar Breathing & `0^{-+}` Pseudoscalar Energy Floors:**
     `(1 / 6) * (scalar0ppBreathingMode E B)^2 <= sixPlaneYangMillsAction E B` and
     `(1 / 6) * (pseudoscalar0mpAxialMode E B)^2 <= sixPlaneYangMillsAction E B`.

2. `ym401_glueball_0pp_mass_gap_floor_and_luscher_weisz_rotational_restoration`:
   Combines Theorem 1's `0^{++}` scalar glueball breathing floor with the scale-invariant `3+1D`
   Hamiltonian mass-gap floor `>= Real.log (4096 / 625) / ((N0 : ℝ) * a_0)` (`YM347`) and `YM358`'s
   `1 / 16`-ratio Lüscher-Weisz `O(a_K^4)` rotational anisotropy contraction.

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates.YM401

open Real Finset
open scoped BigOperators

/-- `0^{++}` scalar glueball breathing mode `∑_{i : Fin 3} (E_i + B_i)` across the 6 plaquette planes. -/
def scalar0ppBreathingMode (E B : Fin 3 → ℝ) : ℝ :=
  (Finset.univ : Finset (Fin 3)).sum (fun i => E i + B i)

/-- `0^{-+}` pseudoscalar Hodge axial mode `∑_{i : Fin 3} (E_i - B_i)` across the 6 plaquette planes. -/
def pseudoscalar0mpAxialMode (E B : Fin 3 → ℝ) : ℝ :=
  (Finset.univ : Finset (Fin 3)).sum (fun i => E i - B i)

/-- First `2^{++}` tensor glueball quadrupole mode `(E_0 + B_0) - (E_1 + B_1)`. -/
def tensor2ppQuadrupoleMode1 (E B : Fin 3 → ℝ) : ℝ :=
  (E 0 + B 0) - (E 1 + B 1)

/-- Second `2^{++}` tensor glueball quadrupole mode `(E_0 + B_0) + (E_1 + B_1) - 2 * (E_2 + B_2)`. -/
def tensor2ppQuadrupoleMode2 (E B : Fin 3 → ℝ) : ℝ :=
  (E 0 + B 0) + (E 1 + B 1) - 2 * (E 2 + B 2)

/--
**Theorem 1 (`YM401` `W(B_4)` Glueball `0^{++}`, `2^{++}`, `0^{-+}` Orthogonal Parseval Action Decomposition):**
-/
theorem ym401_wb4_glueball_0pp_2pp_0mp_orthogonal_parseval_action_decomposition
    (E B : Fin 3 → ℝ) :
    let S_0pp := scalar0ppBreathingMode E B
    let P_0mp := pseudoscalar0mpAxialMode E B
    let Q_2pp_1 := tensor2ppQuadrupoleMode1 E B
    let Q_2pp_2 := tensor2ppQuadrupoleMode2 E B
    -- (1) Exact orthogonal Parseval decomposition of the symmetric E + B channel into 0^{++} and 2^{++}
    ((Finset.univ : Finset (Fin 3)).sum (fun i => (E i + B i) ^ 2) =
      (1 / 3 : ℝ) * (S_0pp ^ 2) + (1 / 2 : ℝ) * (Q_2pp_1 ^ 2) + (1 / 6 : ℝ) * (Q_2pp_2 ^ 2)) ∧
    -- (2) Exact polarization of 2 * sixPlaneYangMillsAction into symmetric (E + B) and anti-self-dual (E - B) channels
    ((Finset.univ : Finset (Fin 3)).sum (fun i => (E i + B i) ^ 2) +
      (Finset.univ : Finset (Fin 3)).sum (fun i => (E i - B i) ^ 2) =
      2 * sixPlaneYangMillsAction E B) ∧
    -- (3) Strict 0^{++} scalar breathing and 0^{-+} pseudoscalar action lower bounds
    ((1 / 6 : ℝ) * (S_0pp ^ 2) ≤ sixPlaneYangMillsAction E B ∧
     (1 / 6 : ℝ) * (P_0mp ^ 2) ≤ sixPlaneYangMillsAction E B) := by
  intro S_0pp P_0mp Q_2pp_1 Q_2pp_2
  have h_sym_parseval :
      (Finset.univ : Finset (Fin 3)).sum (fun i => (E i + B i) ^ 2) =
        (1 / 3 : ℝ) * (S_0pp ^ 2) + (1 / 2 : ℝ) * (Q_2pp_1 ^ 2) + (1 / 6 : ℝ) * (Q_2pp_2 ^ 2) := by
    dsimp [S_0pp, Q_2pp_1, Q_2pp_2, scalar0ppBreathingMode,
           tensor2ppQuadrupoleMode1, tensor2ppQuadrupoleMode2]
    simp [Fin.sum_univ_three]
    ring
  have h_polar :
      (Finset.univ : Finset (Fin 3)).sum (fun i => (E i + B i) ^ 2) +
        (Finset.univ : Finset (Fin 3)).sum (fun i => (E i - B i) ^ 2) =
        2 * sixPlaneYangMillsAction E B := by
    dsimp [sixPlaneYangMillsAction]
    simp [Fin.sum_univ_three]
    ring
  have h_q1_nonneg : 0 ≤ Q_2pp_1 ^ 2 := sq_nonneg Q_2pp_1
  have h_q2_nonneg : 0 ≤ Q_2pp_2 ^ 2 := sq_nonneg Q_2pp_2
  have h_anti_nonneg :
      0 ≤ (Finset.univ : Finset (Fin 3)).sum (fun i => (E i - B i) ^ 2) :=
    Finset.sum_nonneg (fun i _ => sq_nonneg (E i - B i))
  have h_0pp_floor : (1 / 6 : ℝ) * (S_0pp ^ 2) ≤ sixPlaneYangMillsAction E B := by
    linarith [h_sym_parseval, h_polar, h_q1_nonneg, h_q2_nonneg, h_anti_nonneg]
  have h_anti_cauchy :
      (Finset.univ : Finset (Fin 3)).sum (fun i => (E i - B i) ^ 2) - (1 / 3 : ℝ) * (P_0mp ^ 2) =
        (1 / 2 : ℝ) * (((E 0 - B 0) - (E 1 - B 1)) ^ 2) +
          (1 / 6 : ℝ) * (((E 0 - B 0) + (E 1 - B 1) - 2 * (E 2 - B 2)) ^ 2) := by
    dsimp [P_0mp, pseudoscalar0mpAxialMode]
    simp [Fin.sum_univ_three]
    ring
  have h_a1_nonneg : 0 ≤ ((E 0 - B 0) - (E 1 - B 1)) ^ 2 := sq_nonneg _
  have h_a2_nonneg : 0 ≤ ((E 0 - B 0) + (E 1 - B 1) - 2 * (E 2 - B 2)) ^ 2 := sq_nonneg _
  have h_sym_nonneg :
      0 ≤ (Finset.univ : Finset (Fin 3)).sum (fun i => (E i + B i) ^ 2) :=
    Finset.sum_nonneg (fun i _ => sq_nonneg (E i + B i))
  have h_0mp_floor : (1 / 6 : ℝ) * (P_0mp ^ 2) ≤ sixPlaneYangMillsAction E B := by
    linarith [h_anti_cauchy, h_polar, h_a1_nonneg, h_a2_nonneg, h_sym_nonneg]
  exact ⟨h_sym_parseval, h_polar, ⟨h_0pp_floor, h_0mp_floor⟩⟩

/--
**Theorem 2 (`YM401` `0^{++}` Glueball Mass-Gap Floor & Lüscher-Weisz `1/16` Rotational Restoration):**
-/
theorem ym401_glueball_0pp_mass_gap_floor_and_luscher_weisz_rotational_restoration
    (N0 K : ℕ) (p_w a_0 C_4 : ℝ) (E B : Fin 3 → ℝ)
    (hN0 : 1 ≤ N0)
    (ha0_pos : 0 < a_0)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (hC4_nonneg : 0 ≤ C_4) :
    let L_phys_K := physicalSeedBoxLength N0 a_0 K
    let L_phys_0 := (N0 : ℝ) * a_0
    let u_0 := (pontryaginMeanFundamentalChar p_w) ^ 4
    ((1 / 6 : ℝ) * ((scalar0ppBreathingMode E B) ^ 2) +
      (1 / 6 : ℝ) * ((pseudoscalar0mpAxialMode E B) ^ 2) ≤
      sixPlaneYangMillsAction E B) ∧
    (L_phys_K = L_phys_0 ∧
     0 < Real.log (4096 / 625 : ℝ) / L_phys_0 ∧
     Real.log (4096 / 625 : ℝ) / L_phys_0 ≤ physicalHamiltonianMassGap u_0 L_phys_K ∧
     0 ≤ C_4 * ((dyadicLatticeSpacing a_0 K) ^ 4) ∧
     C_4 * ((dyadicLatticeSpacing a_0 (K + 1)) ^ 4) =
      (1 / 16 : ℝ) * (C_4 * ((dyadicLatticeSpacing a_0 K) ^ 4))) := by
  intro L_phys_K L_phys_0 u_0
  have h401_1 := ym401_wb4_glueball_0pp_2pp_0mp_orthogonal_parseval_action_decomposition E B
  have h_anti_cauchy :
      (Finset.univ : Finset (Fin 3)).sum (fun i => (E i - B i) ^ 2) -
        (1 / 3 : ℝ) * ((pseudoscalar0mpAxialMode E B) ^ 2) =
        (1 / 2 : ℝ) * (((E 0 - B 0) - (E 1 - B 1)) ^ 2) +
          (1 / 6 : ℝ) * (((E 0 - B 0) + (E 1 - B 1) - 2 * (E 2 - B 2)) ^ 2) := by
    dsimp [pseudoscalar0mpAxialMode]
    simp [Fin.sum_univ_three]
    ring
  have hq1 : 0 ≤ (tensor2ppQuadrupoleMode1 E B) ^ 2 := sq_nonneg _
  have hq2 : 0 ≤ (tensor2ppQuadrupoleMode2 E B) ^ 2 := sq_nonneg _
  have ha1 : 0 ≤ ((E 0 - B 0) - (E 1 - B 1)) ^ 2 := sq_nonneg _
  have ha2 : 0 ≤ ((E 0 - B 0) + (E 1 - B 1) - 2 * (E 2 - B 2)) ^ 2 := sq_nonneg _
  have h_joint_floor :
      (1 / 6 : ℝ) * ((scalar0ppBreathingMode E B) ^ 2) +
        (1 / 6 : ℝ) * ((pseudoscalar0mpAxialMode E B) ^ 2) ≤
        sixPlaneYangMillsAction E B := by
    linarith [h401_1.1, h401_1.2.1, h_anti_cauchy, hq1, hq2, ha1, ha2]
  have h347_1 :=
    ym347_dyadic_block_length_invariance_and_physical_mass_gap_scale_cancellation
      N0 K a_0 p_w hN0 ha0_pos hp_low hp_high
  have h358_2 :=
    ym358_rg_offset_parameter_elimination_and_luscher_weisz_16_inv_k_symanzik_isotropy
      0 0 1 C_4 a_0 K (by norm_num) rfl hC4_nonneg
  exact ⟨h_joint_floor,
    ⟨h347_1.1.1, h347_1.2.2.1, h347_1.2.2.2, h358_2.2.2.1, h358_2.2.2.2⟩⟩

#print axioms ym401_wb4_glueball_0pp_2pp_0mp_orthogonal_parseval_action_decomposition
#print axioms ym401_glueball_0pp_mass_gap_floor_and_luscher_weisz_rotational_restoration

end YangMillsBlueprint.Certificates.YM401
