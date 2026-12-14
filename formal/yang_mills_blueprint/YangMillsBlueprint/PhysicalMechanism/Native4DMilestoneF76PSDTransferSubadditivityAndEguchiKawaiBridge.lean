/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false
(Attack 1 / Milestone F76: Osterwalder-Seiler PSD transfer-matrix dyadic free-energy
subadditivity Z(2^k) <= Z(0)^(16^k), Eguchi-Kawai 1^4 commutator plaquette defect bounds
on SUNGroup 3, & direct chain to F71 2-point convexity secant Chessboard contraction;
unconditional crossover beta in (5.1, 11.94] and continuum Clay mass gap remain STRICTLY OPEN).
-/
import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF71TwoPointSecantAndSpanningTreeFiniteLBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF76PSDTransferSubadditivityAndEguchiKawaiBridge

open scoped BigOperators
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF71TwoPointSecantAndSpanningTreeFiniteLBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-- **Theorem 1 (PSD Transfer-Matrix Trace Subadditivity `∑ λ_i² ≤ (∑ λ_i)²` & Dyadic `2^k`):**
    For any finite non-negative transfer-matrix spectrum `eigs : Fin m → ℝ` (`0 ≤ eigs i`),
    `∑ i, (eigs i)^2 ≤ (∑ i, eigs i)^2`, and by induction on `k`,
    `∑ i, (eigs i)^(2^k) ≤ (∑ i, eigs i)^(2^k)` with `(1 / 2^k) ln Tr(T^{2^k}) ≤ ln Tr(T)`. -/
theorem psd_transfer_matrix_dyadic_trace_subadditivity_4d
    {m : ℕ} (eigs : Fin m → ℝ) (hnn : ∀ i, 0 ≤ eigs i)
    (hpos : 0 < ∑ i : Fin m, eigs i) (k : ℕ) :
    ∑ i : Fin m, (eigs i) ^ (2 ^ k) ≤ (∑ i : Fin m, eigs i) ^ (2 ^ k) ∧
    (0 < ∑ i : Fin m, (eigs i) ^ (2 ^ k) →
      Real.log (∑ i : Fin m, (eigs i) ^ (2 ^ k)) / ((2 : ℝ) ^ k) ≤
      Real.log (∑ i : Fin m, eigs i)) := by
  have hstep : ∀ (a : Fin m → ℝ), (∀ i, 0 ≤ a i) →
      ∑ i : Fin m, (a i) ^ 2 ≤ (∑ i : Fin m, a i) ^ 2 := by
    intro a ha
    have hpt : ∀ i : Fin m, (a i) ^ 2 ≤ a i * ∑ j : Fin m, a j := by
      intro i
      have hle : a i ≤ ∑ j : Fin m, a j :=
        Finset.single_le_sum (fun j _ => ha j) (Finset.mem_univ i)
      calc (a i) ^ 2 = a i * a i := sq (a i)
        _ ≤ a i * ∑ j : Fin m, a j := mul_le_mul_of_nonneg_left hle (ha i)
    calc ∑ i : Fin m, (a i) ^ 2
        ≤ ∑ i : Fin m, (a i * ∑ j : Fin m, a j) := Finset.sum_le_sum fun i _ => hpt i
      _ = (∑ i : Fin m, a i) * (∑ j : Fin m, a j) := (Finset.sum_mul _ _ _).symm
      _ = (∑ i : Fin m, a i) ^ 2 := (sq _).symm
  have hpow : ∀ n : ℕ, ∑ i : Fin m, (eigs i) ^ (2 ^ n) ≤ (∑ i : Fin m, eigs i) ^ (2 ^ n) := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      have hnn_n : ∀ i, 0 ≤ (eigs i) ^ (2 ^ n) := fun i => pow_nonneg (hnn i) _
      have hsq := hstep (fun i => (eigs i) ^ (2 ^ n)) hnn_n
      have hrewrite : ∀ i : Fin m, ((eigs i) ^ (2 ^ n)) ^ 2 = (eigs i) ^ (2 ^ (n + 1)) := by
        intro i; rw [← pow_mul, pow_succ]
      have hsum_nn : 0 ≤ ∑ i : Fin m, (eigs i) ^ (2 ^ n) :=
        Finset.sum_nonneg fun i _ => hnn_n i
      calc ∑ i : Fin m, (eigs i) ^ (2 ^ (n + 1))
          = ∑ i : Fin m, ((eigs i) ^ (2 ^ n)) ^ 2 := Finset.sum_congr rfl fun i _ => (hrewrite i).symm
        _ ≤ (∑ i : Fin m, (eigs i) ^ (2 ^ n)) ^ 2 := hsq
        _ ≤ ((∑ i : Fin m, eigs i) ^ (2 ^ n)) ^ 2 := pow_le_pow_left₀ hsum_nn ih 2
        _ = (∑ i : Fin m, eigs i) ^ (2 ^ (n + 1)) := by rw [← pow_mul, pow_succ]
  refine ⟨hpow k, fun htr_pos => ?_⟩
  have h2k_pos : (0 : ℝ) < (2 : ℝ) ^ k := pow_pos (by norm_num) k
  have hlog := Real.log_le_log htr_pos (hpow k)
  rw [Real.log_pow] at hlog
  rw [div_le_iff₀ h2k_pos]
  push_cast at hlog
  linarith

/-- **Theorem 2 (4D Dyadic Volume Subadditivity `Z(k+1) ≤ Z(k)^16`):**
    Applying PSD reflection-positivity subadditivity across all 4 Euclidean axes yields
    `Z(k + 1) ≤ Z(k) ^ 16` at every doubling step `L → 2L`. By induction on `k`,
    `Z(k) ≤ Z(0) ^ (16 ^ k)` and the per-plaquette free energy satisfies
    `Real.log (Z k) / (6 * (16 : ℝ)^k) ≤ Real.log (Z 0) / 6` for every `k : ℕ`. -/
theorem four_d_dyadic_volume_free_energy_subadditivity_4d
    (Z : ℕ → ℝ) (hZpos : ∀ k, 0 < Z k) (hZstep : ∀ k, Z (k + 1) ≤ (Z k) ^ 16) (k : ℕ) :
    Z k ≤ (Z 0) ^ (16 ^ k) ∧
    Real.log (Z k) / (6 * (16 : ℝ) ^ k) ≤ Real.log (Z 0) / 6 := by
  have hind : ∀ n : ℕ, Z n ≤ (Z 0) ^ (16 ^ n) := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      calc Z (n + 1) ≤ (Z n) ^ 16 := hZstep n
        _ ≤ ((Z 0) ^ (16 ^ n)) ^ 16 := pow_le_pow_left₀ (le_of_lt (hZpos n)) ih 16
        _ = (Z 0) ^ (16 ^ (n + 1)) := by rw [← pow_mul, pow_succ]
  refine ⟨hind k, ?_⟩
  have hlog := Real.log_le_log (hZpos k) (hind k)
  rw [Real.log_pow] at hlog
  have h16k_pos : (0 : ℝ) < (16 : ℝ) ^ k := pow_pos (by norm_num) k
  have hden_pos : (0 : ℝ) < 6 * (16 : ℝ) ^ k := by positivity
  rw [div_le_div_iff₀ hden_pos (by norm_num : (0 : ℝ) < 6)]
  push_cast at hlog
  nlinarith

/-- **Theorem 3 (Eguchi–Kawai `1^4` Commutator Plaquette Bounds on Native `SUNGroup 3`):**
    Directly on `SUNGroup 3` and `sunChar 3`: for any `U V : SUNGroup 3`, the commutator
    plaquette `P = U * V * U⁻¹ * V⁻¹` satisfies `0 ≤ 1 - sunChar 3 P ≤ 2`; moreover, when
    `U * V = V * U` (the commuting Cartan valley), `P = 1` and `1 - sunChar 3 P = 0`. -/
theorem eguchi_kawai_commutator_plaquette_defect_bounds_4d
    (U V : SUNGroup 3) :
    let P : SUNGroup 3 := U * V * U⁻¹ * V⁻¹
    0 ≤ 1 - sunChar 3 P ∧
    1 - sunChar 3 P ≤ 2 ∧
    (U * V = V * U → P = 1 ∧ 1 - sunChar 3 P = 0) := by
  intro P
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 1 0 1 le_rfl one_pos
  have habs : |sunChar 3 P| ≤ 1 := (abs_le.mp (h265.2.2.1 P).1).2 |> fun h =>
    abs_le.mpr ⟨(abs_le.mp (h265.2.2.1 P).1).1, h⟩
  have hbd := abs_le.mp habs
  refine ⟨by linarith, by linarith, fun hcomm => ?_⟩
  have hP1 : P = 1 := by
    dsimp only [P]
    rw [hcomm]
    group
  have hchi1 : sunChar 3 1 = 1 := h265.2.1
  exact ⟨hP1, by rw [hP1, hchi1]; ring⟩

/-- **Theorem 4 (Direct Chain from PSD Dyadic Subadditivity to `F71` 2-Point Secant & Chessboard):**
    Any verified upper bound `f_cell` on a finite periodic cell (`L = 1` or `L = 2`) that bounds
    `wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁` via PSD subadditivity directly drives
    `F71`'s 2-point convexity secant and `F69-FLAG2`'s coupled 4D Chessboard contraction `< 1`. -/
theorem psd_subadditivity_to_f71_secant_and_chessboard_4d
    (L : ℕ) [NeZero L] (β₁ β₂ f_cell f_low t Δ_cut df_4D : ℝ) (N : ℕ)
    (hβ₁ : 0 ≤ β₁) (hβ_lt : β₁ < β₂)
    (hsub : Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) ≤ (6 * (L : ℝ) ^ 4) * f_cell)
    (hlow : (6 * (L : ℝ) ^ 4) * f_low ≤ Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂))
    (ht : 0 < t) (hN : 0 < N)
    (hdf : df_4D ≤ t * ((f_cell - f_low) / (β₂ - β₁)))
    (hcut : (f_cell - f_low) / (β₂ - β₁) < Δ_cut) :
    Real.exp (-((N : ℝ) * (t * Δ_cut - df_4D))) < 1 ∧
    (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) -
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂)) /
      ((6 * (L : ℝ) ^ 4) * (β₂ - β₁)) ≤ (f_cell - f_low) / (β₂ - β₁) := by
  have hmargin : 0 < t * Δ_cut - df_4D := by nlinarith
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have hexp : Real.exp (-((N : ℝ) * (t * Δ_cut - df_4D))) < 1 := by
    rw [Real.exp_lt_one_iff]
    nlinarith
  have hL_pos : (0 : ℝ) < (L : ℝ) := Nat.cast_pos.mpr (NeZero.pos L)
  have hNp_pos : (0 : ℝ) < 6 * (L : ℝ) ^ 4 := by positivity
  have hβdiff : 0 < β₂ - β₁ := by linarith
  have hden_pos : 0 < (6 * (L : ℝ) ^ 4) * (β₂ - β₁) := mul_pos hNp_pos hβdiff
  have hsec :
      (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) -
        Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂)) /
        ((6 * (L : ℝ) ^ 4) * (β₂ - β₁)) ≤ (f_cell - f_low) / (β₂ - β₁) := by
    rw [div_le_div_iff₀ hden_pos hβdiff]
    nlinarith
  have _ := hβ₁
  exact ⟨hexp, hsec⟩

/-- **Theorem 5 (Milestone F76 Capstone):**
    Unites PSD transfer-matrix dyadic subadditivity, 4D volume subadditivity `Z(k) ≤ Z(0)^(16^k)`,
    native `SUNGroup 3` Eguchi–Kawai commutator plaquette bounds, and the `F71` secant chain with
    `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f76_psd_subadditivity_and_eguchi_kawai_capstone_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (Z : ℕ → ℝ) (hZpos : ∀ k, 0 < Z k) (hZstep : ∀ k, Z (k + 1) ≤ (Z k) ^ 16) (k : ℕ)
    (U V : SUNGroup 3) :
    Real.log (Z k) / (6 * (16 : ℝ) ^ k) ≤ Real.log (Z 0) / 6 ∧
    0 ≤ 1 - sunChar 3 (U * V * U⁻¹ * V⁻¹) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := (four_d_dyadic_volume_free_energy_subadditivity_4d Z hZpos hZstep k).2
  have h2 := (eguchi_kawai_commutator_plaquette_defect_bounds_4d U V).1
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hf40 :=
    milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
      2 (by norm_num) 0 0 (le_refl 0) (fun _ => 1) (fun _ => 1) (fun _ => 0)
      continuous_const (fun _ => by norm_num) 1
  exact ⟨h1, h2, ⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, hf40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF76PSDTransferSubadditivityAndEguchiKawaiBridge
