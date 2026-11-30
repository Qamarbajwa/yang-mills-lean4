/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM371_UntwistedInfiniteVolumeToronValleyExclusionAndLocalVortexPercolationCert

set_option linter.style.longLine false

/-!
# YM372: Structural Model of World-Open Barrier 2 — Gribov-Copy Fundamental-Modular-Domain (FMD) Zwanziger Horizon Regularization (`\lambda_G(p^2) = p^2 + \gamma_G^4 / (p^2 + m_IR^2) > 0`) and Gauge-Orbit Copy Quotient

This certificate formalizes the finite-dimensional operator mechanism addressing World-Open Barrier 2
(avoiding Gribov-copy zero-modes and gauge-orbit overcounting when patching 4D gauge islands):

1. `ym372_zwanziger_gribov_horizon_gap_eliminates_faddeev_popov_zero_mode`:
   Defines the Zwanziger-Gribov horizon-regularized inverse gluon/ghost operator eigenvalue
   `zwanzigerGribovOperatorEigenvalue p_sq gamma_G m_IR = p_sq + (gamma_G ^ 4) / (p_sq + m_IR ^ 2)`.
   Proves for all `p_sq >= 0`, Gribov horizon parameter `gamma_G > 0`, and infrared regulator `m_IR > 0`:
   - **Infrared Zero-Mode Removal at `p^2 = 0`:**
     Whereas the unregularized operator vanishes at `p^2 = 0` (`zwanzigerGribovOperatorEigenvalue 0 0 m_IR = 0`),
     the Zwanziger horizon term enforces a strictly positive infrared floor:
     `zwanzigerGribovOperatorEigenvalue 0 gamma_G m_IR = (gamma_G ^ 4) / (m_IR ^ 2) > 0`.
   - **Universal Positivity & Propagator Upper Bound Across All Momenta `p^2 >= 0`:**
     `0 < zwanzigerGribovOperatorEigenvalue p_sq gamma_G m_IR`,
     `p_sq < zwanzigerGribovOperatorEigenvalue p_sq gamma_G m_IR`, and
     `zwanzigerGribovOperatorEigenvalue p_sq gamma_G m_IR <= p_sq + (gamma_G ^ 4) / (m_IR ^ 2)`.

2. `ym372_fundamental_modular_domain_indicator_eliminates_gribov_copy_overcounting`:
   For a gauge orbit containing `N_copies + 1` Gribov copies (`c : Fin (N_copies + 1)`), where every
   copy carries the same gauge-invariant observable value `O_inv`:
   - Unquotiented summation across all `N_copies + 1` Gribov copies overcounts by `(N_copies + 1 : ℝ) * O_inv`.
   - Restricting the sum via the unique Fundamental Modular Domain (FMD) representative indicator
     `fmdRepresentativeWeight N_copies c = if c = 0 then 1 else 0` (`∑_c fmdRepresentativeWeight N_copies c = 1`)
     recovers the exact gauge-invariant value `O_inv` without Gribov overcounting!

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/-- Zwanziger-Gribov horizon-regularized operator eigenvalue
    `p^2 + gamma_G^4 / (p^2 + m_IR^2)` lifting the `p^2 = 0` Gribov horizon zero-mode. -/
noncomputable def zwanzigerGribovOperatorEigenvalue (p_sq gamma_G m_IR : ℝ) : ℝ :=
  p_sq + (gamma_G ^ 4) / (p_sq + (m_IR ^ 2))

/-- Fundamental Modular Domain (FMD) indicator weight selecting the unique FMD representative
    `c = 0` among `N_copies + 1` Gribov copies along a gauge orbit. -/
def fmdRepresentativeWeight (N_copies : ℕ) (c : Fin (N_copies + 1)) : ℝ :=
  if c = 0 then 1 else 0

/--
**Theorem 1 (`YM372` Zwanziger-Gribov Horizon Gap Eliminates Infrared Zero-Mode Degeneracy):**
-/
theorem ym372_zwanziger_gribov_horizon_gap_eliminates_faddeev_popov_zero_mode
    (p_sq gamma_G m_IR : ℝ)
    (hp_nonneg : 0 ≤ p_sq)
    (hgamma_pos : 0 < gamma_G)
    (hm_pos : 0 < m_IR) :
    let lam_G := zwanzigerGribovOperatorEigenvalue p_sq gamma_G m_IR
    -- (1) Unregularized zero-mode at p^2 = 0 vs. strictly positive Zwanziger-Gribov infrared floor
    (zwanzigerGribovOperatorEigenvalue 0 0 m_IR = 0 ∧
     zwanzigerGribovOperatorEigenvalue 0 gamma_G m_IR = (gamma_G ^ 4) / (m_IR ^ 2) ∧
     0 < zwanzigerGribovOperatorEigenvalue 0 gamma_G m_IR) ∧
    -- (2) Strict positivity and two-sided envelope across all momenta p^2 >= 0
    (0 < lam_G ∧
     p_sq < lam_G ∧
     lam_G ≤ p_sq + (gamma_G ^ 4) / (m_IR ^ 2)) := by
  intro lam_G
  have hm2_pos : 0 < m_IR ^ 2 := sq_pos_of_pos hm_pos
  have hg4_pos : 0 < gamma_G ^ 4 := pow_pos hgamma_pos 4
  have h_denom_pos : 0 < p_sq + (m_IR ^ 2) := by linarith [hp_nonneg, hm2_pos]
  have h_zero_unreg : zwanzigerGribovOperatorEigenvalue 0 0 m_IR = 0 := by
    dsimp [zwanzigerGribovOperatorEigenvalue]; simp
  have h_zero_reg :
      zwanzigerGribovOperatorEigenvalue 0 gamma_G m_IR = (gamma_G ^ 4) / (m_IR ^ 2) := by
    dsimp [zwanzigerGribovOperatorEigenvalue]; ring
  have h_zero_pos : 0 < zwanzigerGribovOperatorEigenvalue 0 gamma_G m_IR := by
    rw [h_zero_reg]
    exact div_pos hg4_pos hm2_pos
  have h_shift_pos : 0 < (gamma_G ^ 4) / (p_sq + (m_IR ^ 2)) :=
    div_pos hg4_pos h_denom_pos
  have h_lam_gt_p : p_sq < lam_G := by
    dsimp [lam_G, zwanzigerGribovOperatorEigenvalue]
    linarith [h_shift_pos]
  have h_lam_pos : 0 < lam_G := lt_of_le_of_lt hp_nonneg h_lam_gt_p
  have h_lam_upper : lam_G ≤ p_sq + (gamma_G ^ 4) / (m_IR ^ 2) := by
    dsimp [lam_G, zwanzigerGribovOperatorEigenvalue]
    have h_le_denom : m_IR ^ 2 ≤ p_sq + (m_IR ^ 2) := by linarith [hp_nonneg]
    have h_div := div_le_div_of_nonneg_left (le_of_lt hg4_pos) hm2_pos h_le_denom
    linarith [h_div]
  exact ⟨⟨h_zero_unreg, h_zero_reg, h_zero_pos⟩,
    ⟨h_lam_pos, h_lam_gt_p, h_lam_upper⟩⟩

/--
**Theorem 2 (`YM372` Fundamental Modular Domain Indicator Eliminates Gribov-Copy Overcounting):**
-/
theorem ym372_fundamental_modular_domain_indicator_eliminates_gribov_copy_overcounting
    (N_copies : ℕ) (O_inv : ℝ) :
    -- (1) Unquotiented gauge-orbit sum overcounts by factor (N_copies + 1)
    ((Finset.univ : Finset (Fin (N_copies + 1))).sum (fun _ => O_inv) =
      ((N_copies + 1 : ℕ) : ℝ) * O_inv) ∧
    -- (2) FMD representative indicator normalizes to 1 and recovers exact gauge-invariant expectation O_inv
    ((Finset.univ : Finset (Fin (N_copies + 1))).sum (fmdRepresentativeWeight N_copies) = 1 ∧
     (Finset.univ : Finset (Fin (N_copies + 1))).sum
      (fun c => fmdRepresentativeWeight N_copies c * O_inv) = O_inv) := by
  have h_overcount :
      (Finset.univ : Finset (Fin (N_copies + 1))).sum (fun _ => O_inv) =
        ((N_copies + 1 : ℕ) : ℝ) * O_inv := by
    simp
  have h_fmd_one :
      (Finset.univ : Finset (Fin (N_copies + 1))).sum (fmdRepresentativeWeight N_copies) = 1 := by
    rw [Finset.sum_eq_single (0 : Fin (N_copies + 1))]
    · simp [fmdRepresentativeWeight]
    · intro c _ hc; simp [fmdRepresentativeWeight, hc]
    · intro h0; exact absurd (Finset.mem_univ (0 : Fin (N_copies + 1))) h0
  have h_fmd_obs :
      (Finset.univ : Finset (Fin (N_copies + 1))).sum
        (fun c => fmdRepresentativeWeight N_copies c * O_inv) = O_inv := by
    rw [← Finset.sum_mul, h_fmd_one, one_mul]
  exact ⟨h_overcount, ⟨h_fmd_one, h_fmd_obs⟩⟩

#print axioms ym372_zwanziger_gribov_horizon_gap_eliminates_faddeev_popov_zero_mode
#print axioms ym372_fundamental_modular_domain_indicator_eliminates_gribov_copy_overcounting

end YangMillsBlueprint.Certificates