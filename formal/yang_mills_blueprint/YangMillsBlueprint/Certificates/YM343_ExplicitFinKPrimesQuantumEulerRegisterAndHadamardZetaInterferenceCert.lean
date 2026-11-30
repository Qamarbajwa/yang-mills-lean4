/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM342_Hypothesis41Rung5CCrossoverEnvelopeAndRung5DContinuumSyncReductionCert

set_option linter.style.longLine false

/-!
# YM343: Explicit `Fin K_primes` Prime-Phase Quantum Euler Register (`2^K_primes` Composite State Compression in Depth 1), Additive Log-Prime Phase Linearity, and Hadamard-Test Zeta Interference Envelope

This certificate formalizes the quantum-circuit Euler-product factorization over `Fin K_primes`:

1. `ym343_prime_qubit_hadamard_overlap_unitarity_and_destructive_interference_dip`:
   For any prime qubit `p` with amplitude weight `w_p >= 0` (`w_p = p^{-\sigma}`) rotated by a
   single-qubit `R_z(theta_p)` gate (`theta_p = t * ln p`) with trigonometric components
   `(c_p, s_p)` satisfying `c_p^2 + s_p^2 = 1` and `-1 <= c_p <= 1`:
   - `primeQubitHadamardRe w_p c_p = (1 + w_p * c_p) / (1 + w_p)`
   - `primeQubitHadamardIm w_p s_p = -(w_p * s_p) / (1 + w_p)`
   - `primeQubitModSq w_p c_p s_p = (primeQubitHadamardRe w_p c_p)^2 + (primeQubitHadamardIm w_p s_p)^2`.
   Proves:
   - **Exact Cosine-Dip Interference Identity:**
     `primeQubitModSq w_p c_p s_p = (1 + 2 * w_p * c_p + w_p^2) / ((1 + w_p)^2)` and
     `primeQubitModSq w_p c_p s_p = 1 - (2 * w_p * (1 - c_p)) / ((1 + w_p)^2)`.
   - **Universal Quantum Unitarity Envelope & Destructive Minimum:**
     `((1 - w_p) / (1 + w_p))^2 <= primeQubitModSq w_p c_p s_p <= 1`, with constructive peak
     `primeQubitModSq w_p 1 0 = 1` at `t = 0` (`c_p = 1, s_p = 0`) and destructive interference
     minimum `primeQubitModSq w_p (-1) 0 = ((1 - w_p) / (1 + w_p))^2` when `t * ln p = pi`
     (`c_p = -1, s_p = 0`).

2. `ym343_fin_k_primes_euler_register_2_pow_k_state_compression_and_log_prime_linearity`:
   Across a `K_primes`-qubit quantum prime register (`k : Fin K_primes`):
   - **Exponential `2^K_primes` Composite State-Space Compression in Depth 1:**
     `Fintype.card (Fin K_primes → Bool) = 2 ^ K_primes` (and for `K_primes = 10`,
     `Fintype.card (Fin 10 → Bool) = 1024` square-free composite-integer basis states from 10 qubits).
   - **Additive Log-Prime Phase Factorization Across Composite Basis States:**
     For any binary occupation vector `b : Fin K_primes → ℝ` and prime log-frequencies
     `log_p : Fin K_primes → ℝ`, the composite phase `∑_{k : Fin K_primes} t * (b k * log_p k)`
     is strictly additive in time evolution (`t1 + t2`) and factors as
     `t * ∑_{k : Fin K_primes} (b k * log_p k)`.

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/-- Real part `(1 + w_p * c_p) / (1 + w_p)` of the single-qubit Hadamard-test overlap
    `<psi_p(sigma, 0) | psi_p(sigma, t)>` for prime weight `w_p = p^{-sigma}` and `c_p = cos(t * ln p)`. -/
noncomputable def primeQubitHadamardRe (w_p c_p : ℝ) : ℝ :=
  (1 + w_p * c_p) / (1 + w_p)

/-- Imaginary part `-(w_p * s_p) / (1 + w_p)` of the single-qubit Hadamard-test overlap
    for prime weight `w_p = p^{-sigma}` and `s_p = sin(t * ln p)`. -/
noncomputable def primeQubitHadamardIm (w_p s_p : ℝ) : ℝ :=
  -(w_p * s_p) / (1 + w_p)

/-- Squared modulus `Re^2 + Im^2` of the single-qubit Hadamard-test prime interference amplitude. -/
noncomputable def primeQubitModSq (w_p c_p s_p : ℝ) : ℝ :=
  (primeQubitHadamardRe w_p c_p) ^ 2 + (primeQubitHadamardIm w_p s_p) ^ 2

/--
**Theorem 1 (`YM343` Prime-Qubit Hadamard Overlap Unitarity & Destructive Interference Dip):**
-/
theorem ym343_prime_qubit_hadamard_overlap_unitarity_and_destructive_interference_dip
    (w_p c_p s_p : ℝ)
    (hw_nonneg : 0 ≤ w_p)
    (h_trig : c_p ^ 2 + s_p ^ 2 = 1)
    (hc_low : -1 ≤ c_p)
    (hc_high : c_p ≤ 1) :
    (primeQubitModSq w_p c_p s_p = (1 + 2 * w_p * c_p + w_p ^ 2) / ((1 + w_p) ^ 2) ∧
     primeQubitModSq w_p c_p s_p = 1 - (2 * w_p * (1 - c_p)) / ((1 + w_p) ^ 2)) ∧
    (((1 - w_p) / (1 + w_p)) ^ 2 ≤ primeQubitModSq w_p c_p s_p ∧
     primeQubitModSq w_p c_p s_p ≤ 1) ∧
    (primeQubitModSq w_p 1 0 = 1 ∧
     primeQubitModSq w_p (-1) 0 = ((1 - w_p) / (1 + w_p)) ^ 2) := by
  have h1w_pos : 0 < 1 + w_p := by linarith
  have h1w_ne : 1 + w_p ≠ 0 := ne_of_gt h1w_pos
  have h1w_sq_pos : 0 < (1 + w_p) ^ 2 := sq_pos_of_pos h1w_pos
  have h1w_sq_ne : (1 + w_p) ^ 2 ≠ 0 := ne_of_gt h1w_sq_pos
  have h_mod_eq :
      primeQubitModSq w_p c_p s_p = (1 + 2 * w_p * c_p + w_p ^ 2) / ((1 + w_p) ^ 2) := by
    dsimp [primeQubitModSq, primeQubitHadamardRe, primeQubitHadamardIm]
    have h_num : (1 + w_p * c_p) ^ 2 + (-(w_p * s_p)) ^ 2 =
        1 + 2 * w_p * c_p + (w_p ^ 2) * (c_p ^ 2 + s_p ^ 2) := by ring
    rw [div_pow, div_pow, ← add_div, h_num, h_trig]
    ring
  have h_dip_eq :
      primeQubitModSq w_p c_p s_p = 1 - (2 * w_p * (1 - c_p)) / ((1 + w_p) ^ 2) := by
    rw [h_mod_eq]
    field_simp [h1w_sq_ne]
    ring
  have h_low : ((1 - w_p) / (1 + w_p)) ^ 2 ≤ primeQubitModSq w_p c_p s_p := by
    rw [h_mod_eq, div_pow]
    have h_num_le : (1 - w_p) ^ 2 ≤ 1 + 2 * w_p * c_p + w_p ^ 2 := by
      nlinarith [hw_nonneg, hc_low]
    exact div_le_div_of_nonneg_right h_num_le (le_of_lt h1w_sq_pos)
  have h_high : primeQubitModSq w_p c_p s_p ≤ 1 := by
    rw [h_dip_eq]
    have h_nonneg_dip : 0 ≤ (2 * w_p * (1 - c_p)) / ((1 + w_p) ^ 2) := by
      have h1c : 0 ≤ 1 - c_p := by linarith [hc_high]
      positivity
    linarith
  have h_peak : primeQubitModSq w_p 1 0 = 1 := by
    dsimp [primeQubitModSq, primeQubitHadamardRe, primeQubitHadamardIm]
    field_simp [h1w_ne]
    ring
  have h_node : primeQubitModSq w_p (-1) 0 = ((1 - w_p) / (1 + w_p)) ^ 2 := by
    dsimp [primeQubitModSq, primeQubitHadamardRe, primeQubitHadamardIm]
    ring
  exact ⟨⟨h_mod_eq, h_dip_eq⟩, ⟨h_low, h_high⟩, ⟨h_peak, h_node⟩⟩

/--
**Theorem 2 (`YM343` `Fin K_primes` Euler Register `2^K_primes` State Compression & Log-Prime Phase Linearity):**
-/
theorem ym343_fin_k_primes_euler_register_2_pow_k_state_compression_and_log_prime_linearity
    (K_primes : ℕ) (t1 t2 : ℝ) (b log_p : Fin K_primes → ℝ) :
    (Fintype.card (Fin K_primes → Bool) = 2 ^ K_primes ∧
     Fintype.card (Fin 10 → Bool) = 1024) ∧
    ((Finset.univ : Finset (Fin K_primes)).sum (fun k => (t1 + t2) * (b k * log_p k)) =
      (Finset.univ : Finset (Fin K_primes)).sum (fun k => t1 * (b k * log_p k)) +
        (Finset.univ : Finset (Fin K_primes)).sum (fun k => t2 * (b k * log_p k)) ∧
     (Finset.univ : Finset (Fin K_primes)).sum (fun k => t1 * (b k * log_p k)) =
      t1 * (Finset.univ : Finset (Fin K_primes)).sum (fun k => b k * log_p k)) := by
  have h_card : Fintype.card (Fin K_primes → Bool) = 2 ^ K_primes := by
    simp
  have h_card10 : Fintype.card (Fin 10 → Bool) = 1024 := by
    simp
  have h_add :
      (Finset.univ : Finset (Fin K_primes)).sum (fun k => (t1 + t2) * (b k * log_p k)) =
        (Finset.univ : Finset (Fin K_primes)).sum (fun k => t1 * (b k * log_p k)) +
          (Finset.univ : Finset (Fin K_primes)).sum (fun k => t2 * (b k * log_p k)) := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro k _
    ring
  have h_factor :
      (Finset.univ : Finset (Fin K_primes)).sum (fun k => t1 * (b k * log_p k)) =
        t1 * (Finset.univ : Finset (Fin K_primes)).sum (fun k => b k * log_p k) := by
    rw [Finset.mul_sum]
  exact ⟨⟨h_card, h_card10⟩, ⟨h_add, h_factor⟩⟩

#print axioms ym343_prime_qubit_hadamard_overlap_unitarity_and_destructive_interference_dip
#print axioms ym343_fin_k_primes_euler_register_2_pow_k_state_compression_and_log_prime_linearity

end YangMillsBlueprint.Certificates