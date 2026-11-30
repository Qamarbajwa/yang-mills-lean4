/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM337_ExplicitFin3WeylVandermondeMeasure27PeakAndLog27EntropyDerivationCert

/-!
# YM338: Explicit `Fin N_modes` Transfer-Matrix Spectral Expansion and Derived Schwinger Clustering

Eliminates the external `hS2_bound` hypothesis of `YM328`–`YM330` by deriving exponential
Schwinger clustering and integrated susceptibility bounds directly from the spectral expansion
of a finite-mode reflection-positive Osterwalder–Schrader transfer matrix:
1. `ym338_spectral_expansion_derives_schwinger_clustering_and_step_decay`:
   For `spectralTwoPointCorrelator N_modes c lam K_dist = ∑ m : Fin N_modes, c m ^ 2 * lam m ^ K_dist`
   with `0 <= lam m <= u_0 <= 625 / 4096`, proves:
   - `0 <= S_2(K)` and `S_2(K + 1) <= u_0 * S_2(K)`.
   - `S_2(K) <= S_2(0) * u_0^K <= S_2(0) * (625 / 4096)^K = S_2(0) * exp(-K * ln(4096 / 625))`.
2. `ym338_spectral_expansion_wires_ym328_clustering_and_susceptibility_without_external_hS2`:
   Wires Theorem 1 directly into `YM328` clustering and the `4096 / 3471 < 6 / 5` susceptibility
   ceiling with zero external `hS2` hypothesis.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Spectral expansion `S_2(K) = ∑_{m : Fin N_modes} c_m² λ_m^K` of the OS transfer matrix. -/
noncomputable def spectralTwoPointCorrelator
    (N_modes : ℕ) (c lam : Fin N_modes → ℝ) (K_dist : ℕ) : ℝ :=
  ∑ m : Fin N_modes, c m ^ 2 * lam m ^ K_dist

/--
**Theorem 1 (`YM338` Spectral Expansion Derives Schwinger Clustering & Stepwise Transfer Decay):**
-/
theorem ym338_spectral_expansion_derives_schwinger_clustering_and_step_decay
    (N_modes : ℕ) (c lam : Fin N_modes → ℝ) (u_0 : ℝ) (K_dist : ℕ)
    (hu0_nonneg : 0 ≤ u_0)
    (hu0_le : u_0 ≤ 625 / 4096)
    (hlam_nonneg : ∀ m : Fin N_modes, 0 ≤ lam m)
    (hlam_le : ∀ m : Fin N_modes, lam m ≤ u_0) :
    (spectralTwoPointCorrelator N_modes c lam 0 = ∑ m : Fin N_modes, c m ^ 2 ∧
     0 ≤ spectralTwoPointCorrelator N_modes c lam 0) ∧
    0 ≤ spectralTwoPointCorrelator N_modes c lam K_dist ∧
    spectralTwoPointCorrelator N_modes c lam (K_dist + 1) ≤
      u_0 * spectralTwoPointCorrelator N_modes c lam K_dist ∧
    spectralTwoPointCorrelator N_modes c lam K_dist ≤
      spectralTwoPointCorrelator N_modes c lam 0 * u_0 ^ K_dist ∧
    spectralTwoPointCorrelator N_modes c lam K_dist ≤
      spectralTwoPointCorrelator N_modes c lam 0 * ((625 / 4096 : ℝ) ^ K_dist) ∧
    spectralTwoPointCorrelator N_modes c lam K_dist ≤
      spectralTwoPointCorrelator N_modes c lam 0 *
        Real.exp (-(K_dist : ℝ) * Real.log (4096 / 625 : ℝ)) := by
  have hS0_eq : spectralTwoPointCorrelator N_modes c lam 0 = ∑ m : Fin N_modes, c m ^ 2 := by
    simp [spectralTwoPointCorrelator]
  have hS0_nonneg : 0 ≤ spectralTwoPointCorrelator N_modes c lam 0 := by
    rw [hS0_eq]
    exact Finset.sum_nonneg (fun _ _ => sq_nonneg _)
  have hSK_nonneg : ∀ K : ℕ, 0 ≤ spectralTwoPointCorrelator N_modes c lam K := by
    intro K
    dsimp [spectralTwoPointCorrelator]
    exact Finset.sum_nonneg (fun m _ =>
      mul_nonneg (sq_nonneg (c m)) (pow_nonneg (hlam_nonneg m) K))
  have h_step :
      spectralTwoPointCorrelator N_modes c lam (K_dist + 1) ≤
        u_0 * spectralTwoPointCorrelator N_modes c lam K_dist := by
    dsimp [spectralTwoPointCorrelator]
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum (fun m _ => ?_)
    have h_term_nonneg : 0 ≤ c m ^ 2 * lam m ^ K_dist :=
      mul_nonneg (sq_nonneg (c m)) (pow_nonneg (hlam_nonneg m) K_dist)
    have h_mul := mul_le_mul_of_nonneg_left (hlam_le m) h_term_nonneg
    have h_lhs : c m ^ 2 * lam m ^ (K_dist + 1) = (c m ^ 2 * lam m ^ K_dist) * lam m := by
      rw [pow_succ]
      ring
    have h_rhs : u_0 * (c m ^ 2 * lam m ^ K_dist) = (c m ^ 2 * lam m ^ K_dist) * u_0 := by
      ring
    linarith
  have h_u0_bound :
      spectralTwoPointCorrelator N_modes c lam K_dist ≤
        spectralTwoPointCorrelator N_modes c lam 0 * u_0 ^ K_dist := by
    dsimp [spectralTwoPointCorrelator]
    rw [Finset.sum_mul]
    refine Finset.sum_le_sum (fun m _ => ?_)
    simp only [pow_zero, mul_one]
    exact mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (hlam_nonneg m) (hlam_le m) K_dist) (sq_nonneg (c m))
  have h_625_bound :
      spectralTwoPointCorrelator N_modes c lam K_dist ≤
        spectralTwoPointCorrelator N_modes c lam 0 * ((625 / 4096 : ℝ) ^ K_dist) := by
    refine le_trans h_u0_bound ?_
    exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hu0_nonneg hu0_le K_dist) hS0_nonneg
  have h_inv : (625 / 4096 : ℝ) = Real.exp (-Real.log (4096 / 625 : ℝ)) := by
    rw [Real.exp_neg, Real.exp_log (by norm_num)]
    norm_num
  have h_pow_exp :
      ∀ n : ℕ, (625 / 4096 : ℝ) ^ n = Real.exp (-(n : ℝ) * Real.log (4096 / 625 : ℝ)) := by
    intro n
    induction' n with k ih
    · simp
    · rw [pow_succ, ih, h_inv, ← Real.exp_add]
      congr 1
      push_cast
      ring
  have h_exp_bound :
      spectralTwoPointCorrelator N_modes c lam K_dist ≤
        spectralTwoPointCorrelator N_modes c lam 0 *
          Real.exp (-(K_dist : ℝ) * Real.log (4096 / 625 : ℝ)) := by
    rwa [← h_pow_exp K_dist]
  exact ⟨⟨hS0_eq, hS0_nonneg⟩, hSK_nonneg K_dist, h_step, h_u0_bound, h_625_bound, h_exp_bound⟩

/--
**Theorem 2 (`YM338` Spectral Expansion Wires `YM328` Clustering & Susceptibility Without External `hS2`):**
-/
theorem ym338_spectral_expansion_wires_ym328_clustering_and_susceptibility_without_external_hS2
    (N_modes M_boxes K_dist : ℕ) (c lam : Fin N_modes → ℝ) (u_0 : ℝ)
    (hu0_nonneg : 0 ≤ u_0)
    (hu0_le : u_0 ≤ 625 / 4096)
    (hlam_nonneg : ∀ m : Fin N_modes, 0 ≤ lam m)
    (hlam_le : ∀ m : Fin N_modes, lam m ≤ u_0) :
    |spectralTwoPointCorrelator N_modes c lam K_dist| ≤
      spectralTwoPointCorrelator N_modes c lam 0 * ((625 / 4096 : ℝ) ^ K_dist) ∧
    |spectralTwoPointCorrelator N_modes c lam K_dist| ≤
      spectralTwoPointCorrelator N_modes c lam 0 *
        Real.exp (-(K_dist : ℝ) * Real.log (4096 / 625 : ℝ)) ∧
    (Finset.range M_boxes).sum (fun K => spectralTwoPointCorrelator N_modes c lam K) ≤
      (4096 / 3471 : ℝ) * spectralTwoPointCorrelator N_modes c lam 0 ∧
    (Finset.range M_boxes).sum (fun K => spectralTwoPointCorrelator N_modes c lam K) ≤
      (6 / 5 : ℝ) * spectralTwoPointCorrelator N_modes c lam 0 := by
  have h1 :=
    ym338_spectral_expansion_derives_schwinger_clustering_and_step_decay
      N_modes c lam u_0 K_dist hu0_nonneg hu0_le hlam_nonneg hlam_le
  have hS0_nonneg : 0 ≤ spectralTwoPointCorrelator N_modes c lam 0 := h1.1.2
  have h_abs_u0 :
      |spectralTwoPointCorrelator N_modes c lam K_dist| ≤
        spectralTwoPointCorrelator N_modes c lam 0 * u_0 ^ K_dist := by
    rw [abs_of_nonneg h1.2.1]
    exact h1.2.2.2.1
  have h328_c :=
    ym328_infinite_volume_uniform_exponential_schwinger_clustering
      (spectralTwoPointCorrelator N_modes c lam 0) u_0 K_dist
      (spectralTwoPointCorrelator N_modes c lam)
      hS0_nonneg hu0_nonneg hu0_le h_abs_u0
  have h328_s :=
    ym328_infinite_volume_susceptibility_geometric_ceiling_4096_over_3471
      u_0 M_boxes hu0_nonneg hu0_le
  have h_sum_le :
      (Finset.range M_boxes).sum (fun K => spectralTwoPointCorrelator N_modes c lam K) ≤
        spectralTwoPointCorrelator N_modes c lam 0 *
          (Finset.range M_boxes).sum (fun K => u_0 ^ K) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum (fun K _ => ?_)
    have hK :=
      (ym338_spectral_expansion_derives_schwinger_clustering_and_step_decay
        N_modes c lam u_0 K hu0_nonneg hu0_le hlam_nonneg hlam_le).2.2.2.1
    exact hK
  have h_sus_4096 :
      (Finset.range M_boxes).sum (fun K => spectralTwoPointCorrelator N_modes c lam K) ≤
        (4096 / 3471 : ℝ) * spectralTwoPointCorrelator N_modes c lam 0 := by
    have h_mul := mul_le_mul_of_nonneg_left h328_s.2.2.1 hS0_nonneg
    linarith
  have h_sus_65 :
      (Finset.range M_boxes).sum (fun K => spectralTwoPointCorrelator N_modes c lam K) ≤
        (6 / 5 : ℝ) * spectralTwoPointCorrelator N_modes c lam 0 := by
    have h_cmp : (4096 / 3471 : ℝ) * spectralTwoPointCorrelator N_modes c lam 0 ≤
        (6 / 5 : ℝ) * spectralTwoPointCorrelator N_modes c lam 0 :=
      mul_le_mul_of_nonneg_right (by norm_num) hS0_nonneg
    exact le_trans h_sus_4096 h_cmp
  exact ⟨h328_c.2.1, h328_c.2.2, h_sus_4096, h_sus_65⟩

#print axioms ym338_spectral_expansion_derives_schwinger_clustering_and_step_decay
#print axioms ym338_spectral_expansion_wires_ym328_clustering_and_susceptibility_without_external_hS2

end YangMillsBlueprint.Certificates
