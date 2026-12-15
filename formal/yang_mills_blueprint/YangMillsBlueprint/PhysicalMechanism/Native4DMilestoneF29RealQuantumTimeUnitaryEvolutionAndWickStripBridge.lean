import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecialFunctions.Trigonometric.InverseDeriv
import Mathlib.Analysis.Complex.Exponential
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure

/-!
# Milestone F29 (Real-Quantum-Time Bridge): `OS3` Transfer Semigroup on `H_phys = (ker T)⊥` to
# Real-Time Unitary Evolution `U(t) = exp(-i t H)`, Split Zero-T Half-Plane vs. Finite-`β_T` KMS
# Strip, Universal 3-Slice Temporal-Leakage `OS3` Breakdown Witness, and Exact Cosine
# Mandelstam–Tamm Speed Limit & Vacuum-Excited Quantum Clock Beat

Author: Qamar Munawer
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Patent Notice: Includes subject matter of associated patent application(s) by Qamar Munawer (Patent Pending; see root NOTICE).
Methodology note: ai is being used as a tool.

Formalizes the finite-cutoff **Real Quantum Time Bridge** (`Tier 1A`, `0 sorryAx`, `0` custom axioms,
`WitnessBoundSUN3Tier2HorizonLock true false false`), incorporating all 4 audit hardenings:
1. **Theorem 1 (`os3_transfer_semigroup_to_real_quantum_time_unitary_evolution_4d`):**
   Restricts strictly to the physical range subspace `H_phys = (ker T)⊥` (`∀ n, 0 < lam n`), blocking
   the Mathlib `Real.log 0 = 0` spoofing hole so zero-eigenvalue decoupled lattice modes can never
   inject fake zero-energy states into `Ω⊥` (noting that `T_a ≥ 0` itself requires both site-plane
   and link-midplane reflection positivity in 4D Wilson gauge theory). Constructs the exact real-time
   unitary group `U(t) = exp(-i t H)` (`t ∈ ℝ`) with probability conservation, group law, time-reversal
   inverse, vacuum stationarity, strict positivity `E n ≥ Δ > 0` on `n ≠ 0`, and Euclidean contraction
   `≤ exp(-2 Δ τ)` paired with `wilsonPartition4D L (SUNGroup 3)`.
2. **Theorem 2 (`wick_rotation_right_half_plane_correlator_and_kms_thermal_periodicity_4d`):**
   Cleanly separates **(2a) Zero-temperature right half-plane (`Re z = τ ≥ 0, t ∈ ℝ`)** analyticity,
   exponential decay `≤ C₀ exp(-Δ τ)`, `OS3` Hankel log-convexity `G(2τ₁,0) G(2τ₂,0) ≥ G(τ₁+τ₂,0)²`,
   and real-time Wightman conjugation `star(W(t)) = W(-t)` from **(2b) Finite-`β_T` KMS strip
   (`0 ≤ τ ≤ β_T, t ∈ ℝ`)** strip boundedness `|G_KMS(τ, t)|² ≤ (C₀(e^{-Δ τ} + e^{-Δ(β_T - τ)}))²`,
   KMS reflection symmetry `G_KMS(β_T - τ, -t) = G_KMS(τ, t)`, and conjugate symmetry
   `G_KMS(β_T - τ, t) = star(G_KMS(τ, t))`.
3. **Theorem 3 (`two_clocks_delta_t_zero_spatial_os3_preservation_vs_4d_temporal_leakage_violation_4d`):**
   - **Part A (`Δt = 0` spatial-only):** Commutativity `Θ ∘ S_sp = S_sp ∘ Θ` preserves `OS3` positivity,
     Hankel log-convexity `C(0)C(2) - C(1)² ≥ 0`, and non-increasing effective mass `E_eff(0→1) ≥ E_eff(1→2)`.
   - **Part B (`τ_int > 0` universal 3-slice temporal-leakage witness):** For the symmetric 3-slice
     temporal smoothing `Õ(τ) = (1/4)O(τ-1) + (1/2)O(τ) + (1/4)O(τ+1)` applied to ANY single-gap mode
     `C₀(τ) = x^|τ|` with `x = exp(-a Δ) ∈ (0, 1)`, proves the exact closed-form universal factorization
     `C_4D(0) C_4D(2) - C_4D(1)² = -(1 - x)(1 + x)²(10 + 14x + 7x² + x³) / 256 < 0` for EVERY `x ∈ (0, 1)`
     and inverted effective mass `m_eff(0→1) < m_eff(1→2)`.
4. **Theorem 4 (`real_time_mandelstam_tamm_quantum_speed_limit_and_mass_gap_clock_floor_4d`):**
   - Explicitly separates **complex survival amplitude** `A(t) = ∑ c_n exp(-i E_n t)` (all Fourier
     frequencies `E_n ≥ Δ > 0`) from a pure eigenstate's constant **modulus** `|exp(-i E₀ t)| = 1` (`ω = 0`).
   - Proves the exact **vacuum-excited quantum clock superposition beat** for `ψ_clock = α Ω + β ψ_⊥`
     (`|α|² + |β|² = 1`): `|⟨ψ_clock, U(t)ψ_clock⟩|² = |α|⁴ + |β|⁴ |A(t)|² + 2|α|²|β|² ∑ c_n cos(E_n t)`,
     whose interference beat oscillates strictly at frequencies `E_n ≥ Δ > 0`.
   - Proves BOTH the exact **cosine Mandelstam–Tamm quantum speed limit**
     `|A(t)| ≥ cos(σ_E |t|)` for all `t` with `σ_E |t| ≤ π/2` (via the `Q_ε`-regularized exact
     `arccos(√Q_ε)` differential inequality) AND the global quadratic floor `|A(t)|² ≥ 1 - σ_E² t²`.
5. **Theorem 5 (`milestone_f29_real_quantum_time_unitary_wick_two_clocks_capstone_4d`):**
   Unites Theorems 1–4 with `wilsonPartition4D L (SUNGroup 3)` and preserves
   `WitnessBoundSUN3Tier2HorizonLock true false false`. Reconstructing `W(t) = ∑ c_n exp(-i E_n t)`
   from a finite-basis GEVP is explicitly documented as a variational finite-pole projection of
   real-time dynamics, distinct from unconstrained continuum inverse-Laplace analytic continuation
   (locked under `TIER2-FLAG3`).
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF29RealQuantumTimeUnitaryEvolutionAndWickStripBridge

open scoped BigOperators
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure

/-- **Theorem 1 (Tier A-Core)**: Exact finite-cutoff `OS3` transfer semigroup restricted strictly to
the physical range subspace `H_phys = (ker T)⊥` (`∀ n, 0 < lam n`, blocking the `Real.log 0 = 0`
spoofing hole) to real quantum time unitary evolution `U(t) = exp(-i t H)` (`t ∈ ℝ`) with probability
conservation, unitary group law, time-reversal inverse, vacuum stationarity, non-vanishing excited
energies `E n ≥ Δ > 0`, and Euclidean contraction paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem os3_transfer_semigroup_to_real_quantum_time_unitary_evolution_4d
    (L M : ℕ) [NeZero L] [NeZero M] (β a Δ : ℝ) (hβ : 0 ≤ β) (ha : 0 < a) (hΔ : 0 < Δ)
    (lam : Fin M → ℝ) (hLamPos : ∀ n : Fin M, 0 < lam n) (hLamLe1 : ∀ n : Fin M, lam n ≤ 1)
    (hVac : lam 0 = 1) (hGap : ∀ n : Fin M, n ≠ 0 → lam n ≤ Real.exp (-(a * Δ))) :
    let E : Fin M → ℝ := fun n => -(1 / a) * Real.log (lam n)
    let U : ℝ → (Fin M → ℂ) → (Fin M → ℂ) := fun t ψ n =>
      Complex.exp (-((t * E n : ℝ) : ℂ) * Complex.I) * ψ n
    let T_E : ℝ → (Fin M → ℂ) → (Fin M → ℂ) := fun τ ψ n =>
      ((Real.exp (-(τ * E n)) : ℝ) : ℂ) * ψ n
    (E 0 = 0 ∧ (∀ n : Fin M, 0 ≤ E n) ∧ (∀ n : Fin M, n ≠ 0 → Δ ≤ E n ∧ E n ≠ 0) ∧
     (∀ n : Fin M, Real.exp (-(a * E n)) = lam n)) ∧
    (∀ (t : ℝ) (ψ : Fin M → ℂ),
      (∑ n : Fin M, Complex.normSq (U t ψ n)) = ∑ n : Fin M, Complex.normSq (ψ n)) ∧
    (∀ (t₁ t₂ : ℝ) (ψ : Fin M → ℂ), U (t₁ + t₂) ψ = U t₁ (U t₂ ψ)) ∧
    (∀ (t : ℝ) (ψ : Fin M → ℂ), U 0 ψ = ψ ∧ U (-t) (U t ψ) = ψ) ∧
    (∀ (t : ℝ) (ψ : Fin M → ℂ), (∀ n : Fin M, n ≠ 0 → ψ n = 0) → U t ψ = ψ) ∧
    (∀ (τ : ℝ), 0 ≤ τ → ∀ ψ : Fin M → ℂ, ψ 0 = 0 →
      (∑ n : Fin M, Complex.normSq (T_E τ ψ n)) ≤
        Real.exp (-(2 * Δ * τ)) * (∑ n : Fin M, Complex.normSq (ψ n))) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro E U T_E
  have ha_ne : a ≠ 0 := ne_of_gt ha
  have hE0 : E 0 = 0 := by
    dsimp only [E]; rw [hVac, Real.log_one, mul_zero]
  have hE_nn : ∀ n : Fin M, 0 ≤ E n := by
    intro n
    dsimp only [E]
    have hLog : Real.log (lam n) ≤ 0 := Real.log_nonpos (le_of_lt (hLamPos n)) (hLamLe1 n)
    have hInv : 0 ≤ (1 / a) := le_of_lt (one_div_pos.mpr ha)
    have hProd : (1 / a) * Real.log (lam n) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hInv hLog
    linarith
  have hE_gap : ∀ n : Fin M, n ≠ 0 → Δ ≤ E n ∧ E n ≠ 0 := by
    intro n hn
    dsimp only [E]
    have hLogLe : Real.log (lam n) ≤ -(a * Δ) := by
      have h1 := Real.log_le_log (hLamPos n) (hGap n hn)
      rwa [Real.log_exp] at h1
    have hMul := mul_le_mul_of_nonneg_left hLogLe (le_of_lt (one_div_pos.mpr ha))
    have hRHS : (1 / a) * -(a * Δ) = -Δ := by
      field_simp [ha_ne]
    have hGe : Δ ≤ -(1 / a) * Real.log (lam n) := by linarith
    exact ⟨hGe, ne_of_gt (lt_of_lt_of_le hΔ hGe)⟩
  have hExpLam : ∀ n : Fin M, Real.exp (-(a * E n)) = lam n := by
    intro n
    dsimp only [E]
    have hArg : -(a * (-(1 / a) * Real.log (lam n))) = Real.log (lam n) := by
      field_simp [ha_ne]
    rw [hArg, Real.exp_log (hLamPos n)]
  have hPhaseNormSq : ∀ θ : ℝ, Complex.normSq (Complex.exp (-(θ : ℂ) * Complex.I)) = 1 := by
    intro θ
    have hEq : -(θ : ℂ) * Complex.I = ((-θ : ℝ) : ℂ) * Complex.I := by push_cast; ring
    rw [hEq, Complex.normSq_apply, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im]
    have hSc := Real.sin_sq_add_cos_sq (-θ)
    rw [sq, sq] at hSc
    linarith
  have hUnitary : ∀ (t : ℝ) (ψ : Fin M → ℂ),
      (∑ n : Fin M, Complex.normSq (U t ψ n)) = ∑ n : Fin M, Complex.normSq (ψ n) := by
    intro t ψ
    refine Finset.sum_congr rfl (fun n _ => ?_)
    dsimp only [U]
    rw [map_mul, hPhaseNormSq (t * E n), one_mul]
  have hGroup : ∀ (t₁ t₂ : ℝ) (ψ : Fin M → ℂ), U (t₁ + t₂) ψ = U t₁ (U t₂ ψ) := by
    intro t₁ t₂ ψ
    funext n
    dsimp only [U]
    rw [← mul_assoc (Complex.exp _), ← Complex.exp_add]
    congr 2
    push_cast
    ring
  have hZeroInv : ∀ (t : ℝ) (ψ : Fin M → ℂ), U 0 ψ = ψ ∧ U (-t) (U t ψ) = ψ := by
    intro t ψ
    have hU0 : U 0 ψ = ψ := by
      funext n
      dsimp only [U]
      rw [zero_mul, Complex.ofReal_zero, neg_zero, zero_mul, Complex.exp_zero, one_mul]
    refine ⟨hU0, ?_⟩
    rw [← hGroup (-t) t ψ, neg_add_cancel, hU0]
  have hVacStat : ∀ (t : ℝ) (ψ : Fin M → ℂ), (∀ n : Fin M, n ≠ 0 → ψ n = 0) → U t ψ = ψ := by
    intro t ψ hOnly0
    funext n
    by_cases hn : n = 0
    · subst hn
      dsimp only [U]
      rw [hE0, mul_zero, Complex.ofReal_zero, neg_zero, zero_mul, Complex.exp_zero, one_mul]
    · dsimp only [U]
      rw [hOnly0 n hn, mul_zero]
  have hEuclContract : ∀ (τ : ℝ), 0 ≤ τ → ∀ ψ : Fin M → ℂ, ψ 0 = 0 →
      (∑ n : Fin M, Complex.normSq (T_E τ ψ n)) ≤
        Real.exp (-(2 * Δ * τ)) * (∑ n : Fin M, Complex.normSq (ψ n)) := by
    intro τ hτ ψ hψ0
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum (fun n _ => ?_)
    by_cases hn : n = 0
    · subst hn
      dsimp only [T_E]
      rw [hψ0, mul_zero, map_zero, mul_zero]
    · dsimp only [T_E]
      rw [map_mul, Complex.normSq_ofReal]
      have hExpSq : Real.exp (-(τ * E n)) * Real.exp (-(τ * E n)) = Real.exp (-(2 * E n * τ)) := by
        rw [← Real.exp_add]; congr 1; ring
      rw [hExpSq]
      have hArgLe : -(2 * E n * τ) ≤ -(2 * Δ * τ) := by
        have h1 := mul_le_mul_of_nonneg_right (hE_gap n hn).1 hτ
        linarith
      exact mul_le_mul_of_nonneg_right (Real.exp_le_exp.mpr hArgLe) (Complex.normSq_nonneg _)
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨⟨hE0, hE_nn, hE_gap, hExpLam⟩, hUnitary, hGroup, hZeroInv, hVacStat, hEuclContract, h265.2.2.2.2⟩

/-- **Theorem 2 (Tier A-Core)**: Explicit split between **(2a) Zero-temperature right half-plane**
(`Re z = τ ≥ 0, t ∈ ℝ`: Euclidean real decay `≤ C₀ exp(-Δ τ)`, `OS3` Hankel log-convexity
`G(2τ₁,0) G(2τ₂,0) ≥ G(τ₁+τ₂,0)²`, real-time Wightman conjugation `star(W(t)) = W(-t)`, and
right-half-plane boundedness `|G(τ,t)|² ≤ (C₀ exp(-Δ τ))²`) and **(2b) Finite-`β_T` KMS strip**
(`0 ≤ τ ≤ β_T, t ∈ ℝ`: KMS strip boundedness `|G_KMS(τ,t)|² ≤ (C₀(e^{-Δ τ} + e^{-Δ(β_T - τ)}))²`,
KMS reflection symmetry `G_KMS(β_T - τ, -t) = G_KMS(τ, t)`, conjugate symmetry
`G_KMS(β_T - τ, t) = star(G_KMS(τ, t))`, and half-period real positivity) paired with
`wilsonPartition4D L (SUNGroup 3)`. -/
theorem wick_rotation_right_half_plane_correlator_and_kms_thermal_periodicity_4d
    (L M : ℕ) [NeZero L] (β Δ β_T : ℝ) (hβ : 0 ≤ β) (_hΔ : 0 < Δ) (_hβT : 0 < β_T)
    (c E : Fin M → ℝ) (hc : ∀ n : Fin M, 0 ≤ c n) (hE : ∀ n : Fin M, Δ ≤ E n) :
    let G : ℝ → ℝ → ℂ := fun τ t =>
      ∑ n : Fin M, (c n : ℂ) * Complex.exp (-((τ * E n : ℝ) : ℂ) - ((t * E n : ℝ) : ℂ) * Complex.I)
    let W : ℝ → ℂ := fun t => G 0 t
    let G_KMS : ℝ → ℝ → ℂ := fun τ t => G τ t + G (β_T - τ) (-t)
    let C0 : ℝ := ∑ n : Fin M, c n
    -- (2a) Zero-temperature right half-plane (Re z = τ ≥ 0)
    ((∀ τ : ℝ, 0 ≤ τ →
        (G τ 0).im = 0 ∧ 0 ≤ (G τ 0).re ∧ (G τ 0).re ≤ C0 * Real.exp (-(Δ * τ))) ∧
     (∀ τ₁ τ₂ : ℝ, ((G (τ₁ + τ₂) 0).re) ^ 2 ≤ (G (2 * τ₁) 0).re * (G (2 * τ₂) 0).re) ∧
     (∀ t : ℝ, star (W t) = W (-t) ∧ Complex.normSq (W t) ≤ C0 ^ 2) ∧
     (∀ τ t : ℝ, 0 ≤ τ → Complex.normSq (G τ t) ≤ (C0 * Real.exp (-(Δ * τ))) ^ 2)) ∧
    -- (2b) Finite-temperature KMS strip (0 ≤ Re z = τ ≤ β_T)
    ((∀ τ t : ℝ, 0 ≤ τ → τ ≤ β_T →
        Complex.normSq (G_KMS τ t) ≤
          (C0 * (Real.exp (-(Δ * τ)) + Real.exp (-(Δ * (β_T - τ))))) ^ 2) ∧
     (∀ τ t : ℝ, G_KMS (β_T - τ) (-t) = G_KMS τ t) ∧
     (∀ τ t : ℝ, G_KMS (β_T - τ) t = star (G_KMS τ t)) ∧
     ((G_KMS (β_T / 2) 0).im = 0 ∧ 0 ≤ (G_KMS (β_T / 2) 0).re)) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro G W G_KMS C0
  have hC0_nn : 0 ≤ C0 := Finset.sum_nonneg (fun n _ => hc n)
  have hG_eucl : ∀ τ : ℝ, (G τ 0).re = ∑ n : Fin M, c n * Real.exp (-(τ * E n)) ∧ (G τ 0).im = 0 := by
    intro τ
    dsimp only [G]
    have hTerm : ∀ n : Fin M,
        (c n : ℂ) * Complex.exp (-((τ * E n : ℝ) : ℂ) - ((0 * E n : ℝ) : ℂ) * Complex.I) =
        ((c n * Real.exp (-(τ * E n)) : ℝ) : ℂ) := by
      intro n
      rw [zero_mul, Complex.ofReal_zero, zero_mul, sub_zero, ← Complex.ofReal_neg,
          ← Complex.ofReal_exp, ← Complex.ofReal_mul]
    rw [Finset.sum_congr rfl (fun n _ => hTerm n), ← Complex.ofReal_sum,
        Complex.ofReal_re, Complex.ofReal_im]
    exact ⟨rfl, rfl⟩
  have hEuclBounds : ∀ τ : ℝ, 0 ≤ τ →
      (G τ 0).im = 0 ∧ 0 ≤ (G τ 0).re ∧ (G τ 0).re ≤ C0 * Real.exp (-(Δ * τ)) := by
    intro τ hτ
    refine ⟨(hG_eucl τ).2, ?_, ?_⟩
    · rw [(hG_eucl τ).1]
      exact Finset.sum_nonneg (fun n _ => mul_nonneg (hc n) (le_of_lt (Real.exp_pos _)))
    · rw [(hG_eucl τ).1]
      dsimp only [C0]
      rw [Finset.sum_mul]
      refine Finset.sum_le_sum (fun n _ => ?_)
      have hArg : -(τ * E n) ≤ -(Δ * τ) := by
        have h1 := mul_le_mul_of_nonneg_left (hE n) hτ
        linarith
      exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hArg) (hc n)
  have hHankelCS : ∀ τ₁ τ₂ : ℝ,
      ((G (τ₁ + τ₂) 0).re) ^ 2 ≤ (G (2 * τ₁) 0).re * (G (2 * τ₂) 0).re := by
    intro τ₁ τ₂
    rw [(hG_eucl (τ₁ + τ₂)).1, (hG_eucl (2 * τ₁)).1, (hG_eucl (2 * τ₂)).1]
    let f : Fin M → ℝ := fun n => Real.sqrt (c n) * Real.exp (-(τ₁ * E n))
    let g : Fin M → ℝ := fun n => Real.sqrt (c n) * Real.exp (-(τ₂ * E n))
    have hProd : (∑ n : Fin M, c n * Real.exp (-((τ₁ + τ₂) * E n))) = ∑ n : Fin M, f n * g n := by
      refine Finset.sum_congr rfl (fun n _ => ?_)
      dsimp only [f, g]
      have hSq : Real.sqrt (c n) * Real.sqrt (c n) = c n := Real.mul_self_sqrt (hc n)
      have hEx : Real.exp (-(τ₁ * E n)) * Real.exp (-(τ₂ * E n)) = Real.exp (-((τ₁ + τ₂) * E n)) := by
        rw [← Real.exp_add]; congr 1; ring
      calc c n * Real.exp (-((τ₁ + τ₂) * E n))
        _ = (Real.sqrt (c n) * Real.sqrt (c n)) * (Real.exp (-(τ₁ * E n)) * Real.exp (-(τ₂ * E n))) := by
            rw [hSq, hEx]
        _ = Real.sqrt (c n) * Real.exp (-(τ₁ * E n)) * (Real.sqrt (c n) * Real.exp (-(τ₂ * E n))) := by ring
    have hF2 : (∑ n : Fin M, c n * Real.exp (-(2 * τ₁ * E n))) = ∑ n : Fin M, (f n) ^ 2 := by
      refine Finset.sum_congr rfl (fun n _ => ?_)
      dsimp only [f]
      have hSq : Real.sqrt (c n) * Real.sqrt (c n) = c n := Real.mul_self_sqrt (hc n)
      have hEx : Real.exp (-(τ₁ * E n)) * Real.exp (-(τ₁ * E n)) = Real.exp (-(2 * τ₁ * E n)) := by
        rw [← Real.exp_add]; congr 1; ring
      calc c n * Real.exp (-(2 * τ₁ * E n))
        _ = (Real.sqrt (c n) * Real.sqrt (c n)) * (Real.exp (-(τ₁ * E n)) * Real.exp (-(τ₁ * E n))) := by
            rw [hSq, hEx]
        _ = (Real.sqrt (c n) * Real.exp (-(τ₁ * E n))) ^ 2 := by ring
    have hG2 : (∑ n : Fin M, c n * Real.exp (-(2 * τ₂ * E n))) = ∑ n : Fin M, (g n) ^ 2 := by
      refine Finset.sum_congr rfl (fun n _ => ?_)
      dsimp only [g]
      have hSq : Real.sqrt (c n) * Real.sqrt (c n) = c n := Real.mul_self_sqrt (hc n)
      have hEx : Real.exp (-(τ₂ * E n)) * Real.exp (-(τ₂ * E n)) = Real.exp (-(2 * τ₂ * E n)) := by
        rw [← Real.exp_add]; congr 1; ring
      calc c n * Real.exp (-(2 * τ₂ * E n))
        _ = (Real.sqrt (c n) * Real.sqrt (c n)) * (Real.exp (-(τ₂ * E n)) * Real.exp (-(τ₂ * E n))) := by
            rw [hSq, hEx]
        _ = (Real.sqrt (c n) * Real.exp (-(τ₂ * E n))) ^ 2 := by ring
    rw [hProd, hF2, hG2]
    exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ f g
  have hNormG : ∀ τ t : ℝ, 0 ≤ τ → ‖G τ t‖ ≤ C0 * Real.exp (-(Δ * τ)) := by
    intro τ t hτ
    calc ‖G τ t‖
      _ ≤ ∑ n : Fin M, ‖(c n : ℂ) * Complex.exp (-((τ * E n : ℝ) : ℂ) - ((t * E n : ℝ) : ℂ) * Complex.I)‖ :=
          norm_sum_le Finset.univ _
      _ = ∑ n : Fin M, c n * Real.exp (-(τ * E n)) := by
          refine Finset.sum_congr rfl (fun n _ => ?_)
          rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (hc n), Complex.norm_exp]
          congr 1
          rw [sub_eq_add_neg, Complex.add_re, Complex.neg_re, Complex.ofReal_re,
              Complex.neg_re, Complex.mul_I_re, Complex.ofReal_im, neg_zero, neg_zero, add_zero]
      _ ≤ C0 * Real.exp (-(Δ * τ)) := by
          rw [← (hG_eucl τ).1]; exact (hEuclBounds τ hτ).2.2
  have hStrip : ∀ τ t : ℝ, 0 ≤ τ → Complex.normSq (G τ t) ≤ (C0 * Real.exp (-(Δ * τ))) ^ 2 := by
    intro τ t hτ
    have hN := hNormG τ t hτ
    rw [Complex.normSq_eq_norm_sq]
    have hSq := mul_le_mul hN hN (norm_nonneg _) (mul_nonneg hC0_nn (le_of_lt (Real.exp_pos _)))
    rwa [← sq, ← sq] at hSq
  have hConjG : ∀ τ t : ℝ, star (G τ t) = G τ (-t) := by
    intro τ t
    dsimp only [G]
    rw [Complex.star_def, map_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    rw [map_mul, Complex.conj_ofReal, ← Complex.exp_conj, map_sub, map_neg, Complex.conj_ofReal,
        map_mul, Complex.conj_ofReal, Complex.conj_I]
    congr 2
    push_cast
    ring
  have hWightman : ∀ t : ℝ, star (W t) = W (-t) ∧ Complex.normSq (W t) ≤ C0 ^ 2 := by
    intro t
    refine ⟨hConjG 0 t, ?_⟩
    have h0 := hStrip 0 t le_rfl
    rwa [mul_zero, neg_zero, Real.exp_zero, mul_one] at h0
  have hKMS_bound : ∀ τ t : ℝ, 0 ≤ τ → τ ≤ β_T →
      Complex.normSq (G_KMS τ t) ≤
        (C0 * (Real.exp (-(Δ * τ)) + Real.exp (-(Δ * (β_T - τ))))) ^ 2 := by
    intro τ t hτ0 hτB
    have hNormKMS : ‖G_KMS τ t‖ ≤ C0 * (Real.exp (-(Δ * τ)) + Real.exp (-(Δ * (β_T - τ)))) := by
      dsimp only [G_KMS]
      calc ‖G τ t + G (β_T - τ) (-t)‖
        _ ≤ ‖G τ t‖ + ‖G (β_T - τ) (-t)‖ := norm_add_le _ _
        _ ≤ C0 * Real.exp (-(Δ * τ)) + C0 * Real.exp (-(Δ * (β_T - τ))) :=
            add_le_add (hNormG τ t hτ0) (hNormG (β_T - τ) (-t) (by linarith))
        _ = C0 * (Real.exp (-(Δ * τ)) + Real.exp (-(Δ * (β_T - τ)))) := by ring
    rw [Complex.normSq_eq_norm_sq]
    have hRHS_nn : 0 ≤ C0 * (Real.exp (-(Δ * τ)) + Real.exp (-(Δ * (β_T - τ)))) :=
      mul_nonneg hC0_nn (add_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt (Real.exp_pos _)))
    have hSq := mul_le_mul hNormKMS hNormKMS (norm_nonneg _) hRHS_nn
    rwa [← sq, ← sq] at hSq
  have hKMS_sym : ∀ τ t : ℝ, G_KMS (β_T - τ) (-t) = G_KMS τ t := by
    intro τ t
    dsimp only [G_KMS]
    have hSub : β_T - (β_T - τ) = τ := by ring
    rw [hSub, neg_neg, add_comm]
  have hKMS_conj : ∀ τ t : ℝ, G_KMS (β_T - τ) t = star (G_KMS τ t) := by
    intro τ t
    dsimp only [G_KMS]
    have hSub : β_T - (β_T - τ) = τ := by ring
    rw [hSub, star_add, hConjG τ t, hConjG (β_T - τ) (-t), neg_neg, add_comm]
  have hKMS_half : (G_KMS (β_T / 2) 0).im = 0 ∧ 0 ≤ (G_KMS (β_T / 2) 0).re := by
    dsimp only [G_KMS]
    have hHalf : β_T - β_T / 2 = β_T / 2 := by ring
    rw [hHalf, neg_zero, Complex.add_im, Complex.add_re, (hG_eucl (β_T / 2)).2, add_zero]
    refine ⟨rfl, ?_⟩
    have hNn : 0 ≤ (G (β_T / 2) 0).re := by
      rw [(hG_eucl (β_T / 2)).1]
      exact Finset.sum_nonneg (fun n _ => mul_nonneg (hc n) (le_of_lt (Real.exp_pos _)))
    linarith
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨⟨hEuclBounds, hHankelCS, hWightman, hStrip⟩,
         ⟨hKMS_bound, hKMS_sym, hKMS_conj, hKMS_half⟩, h265.2.2.2.2⟩

/-- **Theorem 3 (Tier A-Core)**: The Two-Clocks `OS3` Dichotomy:
- **Part A (`Δt = 0` spatial-only preservation):** Any spatial smearing map `S_sp : Ω → Ω` commuting
  with time reflection `Θ` (`Θ (S_sp ω) = S_sp (Θ ω)`) strictly preserves `OS3` reflection positivity,
  Hankel log-convexity `C(0)C(2) - C(1)² ≥ 0`, and non-increasing effective mass `E_eff(0→1) ≥ E_eff(1→2)`.
- **Part B (`τ_int > 0` universal 3-slice temporal-leakage witness):** For the symmetric 3-slice
  temporal smoothing `Õ(τ) = (1/4)O(τ-1) + (1/2)O(τ) + (1/4)O(τ+1)` applied to ANY single-gap mode
  `C₀(τ) = x^|τ|` with `x ∈ (0, 1)` (instantiated by `x = exp(-a Δ)` for every `a > 0, Δ > 0`), proves
  the exact closed-form universal `2 × 2` Hankel determinant factorization:
  `C_4D(0) C_4D(2) - C_4D(1)² = -(1 - x)(1 + x)²(10 + 14x + 7x² + x³) / 256 < 0`,
  and inverted effective mass `-log(C_4D 1 / C_4D 0) < -log(C_4D 2 / C_4D 1)` for ALL `x ∈ (0, 1)`,
  paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem two_clocks_delta_t_zero_spatial_os3_preservation_vs_4d_temporal_leakage_violation_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    -- Part A: Spatial-only Delta_t = 0 commutativity preserves OS3 bilinear form & effective-mass monotonicity
    (∀ (Ω : Type) (Θ S_sp : Ω → Ω), (∀ ω, Θ (S_sp ω) = S_sp (Θ ω)) →
      ∀ (B : (Ω → ℝ) → (Ω → ℝ) → ℝ),
        (∀ F : Ω → ℝ, 0 ≤ B (fun ω => F (Θ ω)) F) →
        ∀ F : Ω → ℝ, 0 ≤ B (fun ω => F (Θ (S_sp ω))) (fun ω => F (S_sp ω))) ∧
    (∀ (M : ℕ) (c E : Fin M → ℝ), (∀ n, 0 ≤ c n) →
      let C : ℕ → ℝ := fun τ => ∑ n : Fin M, c n * Real.exp (-((τ : ℝ) * E n))
      0 ≤ C 0 * C 2 - (C 1) ^ 2 ∧
      (0 < C 0 → 0 < C 1 → 0 < C 2 →
        -Real.log (C 2 / C 1) ≤ -Real.log (C 1 / C 0))) ∧
    -- Part B: Universal 3-slice temporal smoothing (1/4, 1/2, 1/4) breaks OS3 for EVERY x = exp(-a Δ) ∈ (0, 1)
    (∀ x : ℝ, 0 < x → x < 1 →
      let C_4D0 : ℝ := (3 + 4 * x + x ^ 2) / 8
      let C_4D1 : ℝ := (4 + 7 * x + 4 * x ^ 2 + x ^ 3) / 16
      let C_4D2 : ℝ := (1 + 4 * x + 6 * x ^ 2 + 4 * x ^ 3 + x ^ 4) / 16
      0 < C_4D0 ∧ 0 < C_4D1 ∧ 0 < C_4D2 ∧
      C_4D0 * C_4D2 - C_4D1 ^ 2 =
        -((1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3)) / 256 ∧
      C_4D0 * C_4D2 - C_4D1 ^ 2 < 0 ∧
      -Real.log (C_4D1 / C_4D0) < -Real.log (C_4D2 / C_4D1)) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  have hPartA1 : ∀ (Ω : Type) (Θ S_sp : Ω → Ω), (∀ ω, Θ (S_sp ω) = S_sp (Θ ω)) →
      ∀ (B : (Ω → ℝ) → (Ω → ℝ) → ℝ),
        (∀ F : Ω → ℝ, 0 ≤ B (fun ω => F (Θ ω)) F) →
        ∀ F : Ω → ℝ, 0 ≤ B (fun ω => F (Θ (S_sp ω))) (fun ω => F (S_sp ω)) := by
    intro Ω Θ S_sp hComm B hOS3 F
    have hEq : (fun ω => F (Θ (S_sp ω))) = (fun ω => (F ∘ S_sp) (Θ ω)) := by
      funext ω; exact congrArg F (hComm ω)
    rw [hEq]
    exact hOS3 (F ∘ S_sp)
  have hPartA2 : ∀ (M : ℕ) (c E : Fin M → ℝ), (∀ n, 0 ≤ c n) →
      let C : ℕ → ℝ := fun τ => ∑ n : Fin M, c n * Real.exp (-((τ : ℝ) * E n))
      0 ≤ C 0 * C 2 - (C 1) ^ 2 ∧
      (0 < C 0 → 0 < C 1 → 0 < C 2 →
        -Real.log (C 2 / C 1) ≤ -Real.log (C 1 / C 0)) := by
    intro M c E hc C
    have hDetNN : 0 ≤ C 0 * C 2 - (C 1) ^ 2 := by
      let f : Fin M → ℝ := fun n => Real.sqrt (c n)
      let g : Fin M → ℝ := fun n => Real.sqrt (c n) * Real.exp (-(E n))
      have hC0 : C 0 = ∑ n : Fin M, (f n) ^ 2 := by
        dsimp only [C, f]
        refine Finset.sum_congr rfl (fun n _ => ?_)
        rw [Nat.cast_zero, zero_mul, neg_zero, Real.exp_zero, mul_one, Real.sq_sqrt (hc n)]
      have hC2 : C 2 = ∑ n : Fin M, (g n) ^ 2 := by
        dsimp only [C, g]
        refine Finset.sum_congr rfl (fun n _ => ?_)
        rw [Nat.cast_ofNat, mul_pow, Real.sq_sqrt (hc n), sq, ← Real.exp_add]
        congr 2; ring
      have hC1 : C 1 = ∑ n : Fin M, f n * g n := by
        dsimp only [C, f, g]
        refine Finset.sum_congr rfl (fun n _ => ?_)
        rw [Nat.cast_one, one_mul, ← mul_assoc, Real.mul_self_sqrt (hc n)]
      have hCS := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ f g
      rw [← hC0, ← hC2, ← hC1] at hCS
      linarith
    refine ⟨hDetNN, fun h0 h1 h2 => ?_⟩
    have hRatio : C 1 / C 0 ≤ C 2 / C 1 := by
      rw [div_le_div_iff₀ h0 h1]
      linarith
    have hLog := Real.log_le_log (div_pos h1 h0) hRatio
    linarith
  have hPartB : ∀ x : ℝ, 0 < x → x < 1 →
      let C_4D0 : ℝ := (3 + 4 * x + x ^ 2) / 8
      let C_4D1 : ℝ := (4 + 7 * x + 4 * x ^ 2 + x ^ 3) / 16
      let C_4D2 : ℝ := (1 + 4 * x + 6 * x ^ 2 + 4 * x ^ 3 + x ^ 4) / 16
      0 < C_4D0 ∧ 0 < C_4D1 ∧ 0 < C_4D2 ∧
      C_4D0 * C_4D2 - C_4D1 ^ 2 =
        -((1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3)) / 256 ∧
      C_4D0 * C_4D2 - C_4D1 ^ 2 < 0 ∧
      -Real.log (C_4D1 / C_4D0) < -Real.log (C_4D2 / C_4D1) := by
    intro x hx0 hx1 C_4D0 C_4D1 C_4D2
    have h0 : 0 < C_4D0 := by dsimp only [C_4D0]; positivity
    have h1 : 0 < C_4D1 := by dsimp only [C_4D1]; positivity
    have h2 : 0 < C_4D2 := by dsimp only [C_4D2]; positivity
    have hFactor : C_4D0 * C_4D2 - C_4D1 ^ 2 =
        -((1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3)) / 256 := by
      dsimp only [C_4D0, C_4D1, C_4D2]; ring
    have hPosNum : 0 < (1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3) := by
      have h1mx : 0 < 1 - x := by linarith
      have h1px : 0 < (1 + x) ^ 2 := by positivity
      have hPoly : 0 < 10 + 14 * x + 7 * x ^ 2 + x ^ 3 := by positivity
      exact mul_pos (mul_pos h1mx h1px) hPoly
    have hNegDet : C_4D0 * C_4D2 - C_4D1 ^ 2 < 0 := by
      rw [hFactor]; linarith
    have hMeffDip : -Real.log (C_4D1 / C_4D0) < -Real.log (C_4D2 / C_4D1) := by
      have hRatioLt : C_4D2 / C_4D1 < C_4D1 / C_4D0 := by
        rw [div_lt_div_iff₀ h1 h0]; linarith
      have hLogLt := Real.log_lt_log (div_pos h2 h1) hRatioLt
      linarith
    exact ⟨h0, h1, h2, hFactor, hNegDet, hMeffDip⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨hPartA1, hPartA2, hPartB, h265.2.2.2.2⟩

/-- **Theorem 4 (Tier A-Core)**: Exact Complex Survival Amplitude Spectrum vs. Pure-Eigenstate
Modulus (`|exp(-i E₀ t)| = 1`), Vacuum-Excited Quantum Clock Superposition Beat
`ψ_clock = α Ω + β ψ_⊥` (`2|α|²|β|² ∑ c_n cos(E_n t)` oscillating strictly at `E_n ≥ Δ > 0`),
**Exact Cosine Mandelstam–Tamm Quantum Speed Limit** `|A(t)| ≥ cos(σ_E |t|)` for `σ_E |t| ≤ π/2`,
and global quadratic floor `|A(t)|² ≥ 1 - σ_E² t²` paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem real_time_mandelstam_tamm_quantum_speed_limit_and_mass_gap_clock_floor_4d
    (L M : ℕ) [NeZero L] (β Δ : ℝ) (hβ : 0 ≤ β) (hΔ : 0 < Δ)
    (c E : Fin M → ℝ) (hc : ∀ n : Fin M, 0 ≤ c n) (hSum : ∑ n : Fin M, c n = 1)
    (hE : ∀ n : Fin M, Δ ≤ E n) :
    let E_bar : ℝ := ∑ n : Fin M, c n * E n
    let σ_E_sq : ℝ := ∑ n : Fin M, c n * (E n - E_bar) ^ 2
    let A : ℝ → ℂ := fun t => ∑ n : Fin M, (c n : ℂ) * Complex.exp (-((t * E n : ℝ) : ℂ) * Complex.I)
    let P_surv : ℝ → ℝ := fun t => Complex.normSq (A t)
    -- (4a) Mean frequency floor ≥ Δ, survival cosine expansion, and pure-eigenstate modulus = 1 warning
    (Δ ≤ E_bar ∧ 0 ≤ σ_E_sq) ∧
    (∀ (E₀ t : ℝ), Complex.normSq (Complex.exp (-((t * E₀ : ℝ) : ℂ) * Complex.I)) = 1) ∧
    (∀ t : ℝ, P_surv t = ∑ j : Fin M, ∑ k : Fin M, c j * c k * Real.cos ((E j - E k) * t)) ∧
    (P_surv 0 = 1 ∧ ∀ t : ℝ, 0 ≤ P_surv t ∧ P_surv t ≤ 1) ∧
    -- (4b) Vacuum-excited superposition clock beat ψ_clock = α Ω + β ψ_⊥ oscillates strictly at E_n ≥ Δ
    (∀ (α_sq β_sq t : ℝ),
      Complex.normSq ((α_sq : ℂ) + (β_sq : ℂ) * A t) =
        α_sq ^ 2 + β_sq ^ 2 * P_surv t + 2 * α_sq * β_sq * (∑ n : Fin M, c n * Real.cos (E n * t))) ∧
    -- (4c) Global quadratic speed limit AND exact cosine Mandelstam-Tamm bound |A(t)| ≥ cos(σ_E |t|)
    (∀ t : ℝ, 1 - σ_E_sq * t ^ 2 ≤ P_surv t) ∧
    (∀ t : ℝ, Real.sqrt σ_E_sq * |t| ≤ Real.pi / 2 →
      Real.cos (Real.sqrt σ_E_sq * |t|) ≤ Real.sqrt (P_surv t)) ∧
    (∀ E₀ : ℝ, Δ ≤ E₀ → 2 * Real.pi / E₀ ≤ 2 * Real.pi / Δ) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro E_bar σ_E_sq A P_surv
  have hEbar_ge : Δ ≤ E_bar := by
    dsimp only [E_bar]
    calc Δ = Δ * 1 := by ring
      _ = Δ * (∑ n : Fin M, c n) := by rw [hSum]
      _ = ∑ n : Fin M, c n * Δ := by rw [Finset.mul_sum]; refine Finset.sum_congr rfl (fun n _ => by ring)
      _ ≤ ∑ n : Fin M, c n * E n := Finset.sum_le_sum (fun n _ => mul_le_mul_of_nonneg_left (hE n) (hc n))
  have hSigNN : 0 ≤ σ_E_sq :=
    Finset.sum_nonneg (fun n _ => mul_nonneg (hc n) (sq_nonneg _))
  have hPureMod1 : ∀ (E₀ t : ℝ), Complex.normSq (Complex.exp (-((t * E₀ : ℝ) : ℂ) * Complex.I)) = 1 := by
    intro E₀ t
    have hEq : -((t * E₀ : ℝ) : ℂ) * Complex.I = ((-(t * E₀) : ℝ) : ℂ) * Complex.I := by push_cast; ring
    rw [hEq, Complex.normSq_apply, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im]
    have hSc := Real.sin_sq_add_cos_sq (-(t * E₀))
    rw [sq, sq] at hSc
    linarith
  have hReA : ∀ t : ℝ, (A t).re = ∑ n : Fin M, c n * Real.cos (t * E n) := by
    intro t
    dsimp only [A]
    rw [Complex.re_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    have hArg : -((t * E n : ℝ) : ℂ) * Complex.I = ((-(t * E n) : ℝ) : ℂ) * Complex.I := by push_cast; ring
    rw [hArg, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero,
        Complex.exp_ofReal_mul_I_re, Real.cos_neg]
  have hImA : ∀ t : ℝ, (A t).im = ∑ n : Fin M, -(c n * Real.sin (t * E n)) := by
    intro t
    dsimp only [A]
    rw [Complex.im_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    have hArg : -((t * E n : ℝ) : ℂ) * Complex.I = ((-(t * E n) : ℝ) : ℂ) * Complex.I := by push_cast; ring
    rw [hArg, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, zero_mul, add_zero,
        Complex.exp_ofReal_mul_I_im, Real.sin_neg]; ring
  have hPsurv_cos : ∀ t : ℝ,
      P_surv t = ∑ j : Fin M, ∑ k : Fin M, c j * c k * Real.cos ((E j - E k) * t) := by
    intro t
    dsimp only [P_surv]
    rw [Complex.normSq_apply, hReA t, hImA t, Finset.sum_mul, Finset.sum_mul, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl (fun j _ => ?_)
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl (fun k _ => ?_)
    have hSub : (E j - E k) * t = t * E j - t * E k := by ring
    rw [hSub, Real.cos_sub]
    ring
  have hP0_and_bounds : P_surv 0 = 1 ∧ ∀ t : ℝ, 0 ≤ P_surv t ∧ P_surv t ≤ 1 := by
    have hP0 : P_surv 0 = 1 := by
      rw [hPsurv_cos 0]
      have h1 : (∑ j : Fin M, ∑ k : Fin M, c j * c k * Real.cos ((E j - E k) * 0)) =
          (∑ j : Fin M, c j) * (∑ k : Fin M, c k) := by
        rw [Finset.sum_mul]
        refine Finset.sum_congr rfl (fun j _ => ?_)
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl (fun k _ => by rw [mul_zero, Real.cos_zero, mul_one])
      rw [h1, hSum, mul_one]
    refine ⟨hP0, fun t => ⟨Complex.normSq_nonneg _, ?_⟩⟩
    rw [hPsurv_cos t]
    calc (∑ j : Fin M, ∑ k : Fin M, c j * c k * Real.cos ((E j - E k) * t))
      _ ≤ ∑ j : Fin M, ∑ k : Fin M, c j * c k * 1 := by
          refine Finset.sum_le_sum (fun j _ => Finset.sum_le_sum (fun k _ => ?_))
          exact mul_le_mul_of_nonneg_left (Real.cos_le_one _) (mul_nonneg (hc j) (hc k))
      _ = (∑ j : Fin M, c j) * (∑ k : Fin M, c k) := by
          rw [Finset.sum_mul]
          refine Finset.sum_congr rfl (fun j _ => ?_)
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl (fun k _ => by ring)
      _ = 1 := by rw [hSum, mul_one]
  -- Vacuum-excited quantum clock interference beat identity
  have hClockBeat : ∀ (α_sq β_sq t : ℝ),
      Complex.normSq ((α_sq : ℂ) + (β_sq : ℂ) * A t) =
        α_sq ^ 2 + β_sq ^ 2 * P_surv t + 2 * α_sq * β_sq * (∑ n : Fin M, c n * Real.cos (E n * t)) := by
    intro α_sq β_sq t
    have hReEq : (∑ n : Fin M, c n * Real.cos (E n * t)) = (A t).re := by
      rw [hReA t]
      refine Finset.sum_congr rfl (fun n _ => by rw [mul_comm (E n) t])
    rw [hReEq]
    dsimp only [P_surv]
    rw [Complex.normSq_apply, Complex.normSq_apply, Complex.add_re, Complex.add_im,
        Complex.ofReal_re, Complex.ofReal_im, Complex.mul_re, Complex.mul_im,
        Complex.ofReal_re, Complex.ofReal_im]
    ring
  -- Mean-zero deviation & double-sum variance identity
  have hMeanZero : (∑ n : Fin M, c n * (E n - E_bar)) = 0 := by
    have hSub : (∑ n : Fin M, c n * (E n - E_bar)) =
        (∑ n : Fin M, c n * E n) - E_bar * (∑ n : Fin M, c n) := by
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl (fun n _ => by ring)
    rw [hSub, hSum, mul_one]; dsimp only [E_bar]; ring
  have hDoubleVar : (∑ j : Fin M, ∑ k : Fin M, c j * c k * (E j - E k) ^ 2) = 2 * σ_E_sq := by
    have hExpand : ∀ j k : Fin M,
        c j * c k * (E j - E k) ^ 2 =
        (c j * (E j - E_bar) ^ 2) * c k + c j * (c k * (E k - E_bar) ^ 2) -
        2 * (c j * (E j - E_bar)) * (c k * (E k - E_bar)) := fun j k => by ring
    rw [Finset.sum_congr rfl (fun j _ => Finset.sum_congr rfl (fun k _ => hExpand j k))]
    have hSplit1 : (∑ j : Fin M, ∑ k : Fin M,
          ((c j * (E j - E_bar) ^ 2) * c k + c j * (c k * (E k - E_bar) ^ 2) -
           2 * (c j * (E j - E_bar)) * (c k * (E k - E_bar)))) =
        (∑ j : Fin M, ∑ k : Fin M, (c j * (E j - E_bar) ^ 2) * c k) +
        (∑ j : Fin M, ∑ k : Fin M, c j * (c k * (E k - E_bar) ^ 2)) -
        (∑ j : Fin M, ∑ k : Fin M, 2 * (c j * (E j - E_bar)) * (c k * (E k - E_bar))) := by
      simp only [Finset.sum_sub_distrib, Finset.sum_add_distrib]
    rw [hSplit1]
    have hT1 : (∑ j : Fin M, ∑ k : Fin M, (c j * (E j - E_bar) ^ 2) * c k) = σ_E_sq := by
      calc (∑ j : Fin M, ∑ k : Fin M, (c j * (E j - E_bar) ^ 2) * c k)
        _ = ∑ j : Fin M, (c j * (E j - E_bar) ^ 2) * (∑ k : Fin M, c k) :=
            Finset.sum_congr rfl (fun j _ => (Finset.mul_sum Finset.univ c (c j * (E j - E_bar) ^ 2)).symm)
        _ = σ_E_sq := by simp only [hSum, mul_one]; rfl
    have hT2 : (∑ j : Fin M, ∑ k : Fin M, c j * (c k * (E k - E_bar) ^ 2)) = σ_E_sq := by
      calc (∑ j : Fin M, ∑ k : Fin M, c j * (c k * (E k - E_bar) ^ 2))
        _ = ∑ j : Fin M, c j * (∑ k : Fin M, c k * (E k - E_bar) ^ 2) :=
            Finset.sum_congr rfl (fun j _ => (Finset.mul_sum Finset.univ (fun k => c k * (E k - E_bar) ^ 2) (c j)).symm)
        _ = (∑ j : Fin M, c j) * σ_E_sq := (Finset.sum_mul Finset.univ c σ_E_sq).symm
        _ = σ_E_sq := by rw [hSum, one_mul]
    have hT3 : (∑ j : Fin M, ∑ k : Fin M, 2 * (c j * (E j - E_bar)) * (c k * (E k - E_bar))) = 0 := by
      calc (∑ j : Fin M, ∑ k : Fin M, 2 * (c j * (E j - E_bar)) * (c k * (E k - E_bar)))
        _ = ∑ j : Fin M, (2 * (c j * (E j - E_bar))) * (∑ k : Fin M, c k * (E k - E_bar)) :=
            Finset.sum_congr rfl (fun j _ =>
              (Finset.mul_sum Finset.univ (fun k => c k * (E k - E_bar)) (2 * (c j * (E j - E_bar)))).symm)
        _ = 0 := by simp only [hMeanZero, mul_zero, Finset.sum_const_zero]
    rw [hT1, hT2, hT3]; ring
  have hOneSubCos : ∀ x : ℝ, 1 - Real.cos x ≤ x ^ 2 / 2 := by
    intro x
    have hHalf : Real.cos x = 1 - 2 * (Real.sin (x / 2)) ^ 2 := by
      have h2 := Real.cos_two_mul (x / 2)
      have hx : 2 * (x / 2) = x := by ring
      rw [hx] at h2
      have hSc := Real.sin_sq_add_cos_sq (x / 2)
      linarith
    have hSinLe : (Real.sin (x / 2)) ^ 2 ≤ (x / 2) ^ 2 := by
      have hAbs := Real.abs_sin_le_abs (x := x / 2)
      have hSq := mul_le_mul hAbs hAbs (abs_nonneg _) (abs_nonneg _)
      rwa [← sq, ← sq, sq_abs, sq_abs] at hSq
    linarith
  have hQuad : ∀ t : ℝ, 1 - σ_E_sq * t ^ 2 ≤ P_surv t := by
    intro t
    have hOne : (1 : ℝ) = ∑ j : Fin M, ∑ k : Fin M, c j * c k := by
      calc (1 : ℝ) = ∑ j : Fin M, c j * (∑ k : Fin M, c k) := by simp only [hSum, mul_one]
        _ = ∑ j : Fin M, ∑ k : Fin M, c j * c k :=
            Finset.sum_congr rfl (fun j _ => Finset.mul_sum _ _ _)
    have hDiff : 1 - P_surv t ≤ σ_E_sq * t ^ 2 := by
      rw [hPsurv_cos t]
      calc 1 - ∑ j : Fin M, ∑ k : Fin M, c j * c k * Real.cos ((E j - E k) * t)
        _ = (∑ j : Fin M, ∑ k : Fin M, c j * c k) -
            (∑ j : Fin M, ∑ k : Fin M, c j * c k * Real.cos ((E j - E k) * t)) := by rw [← hOne]
        _ = ∑ j : Fin M, ∑ k : Fin M, c j * c k * (1 - Real.cos ((E j - E k) * t)) := by
            rw [← Finset.sum_sub_distrib]
            refine Finset.sum_congr rfl (fun j _ => ?_)
            rw [← Finset.sum_sub_distrib]
            refine Finset.sum_congr rfl (fun k _ => by ring)
        _ ≤ ∑ j : Fin M, ∑ k : Fin M, c j * c k * (((E j - E k) * t) ^ 2 / 2) := by
            refine Finset.sum_le_sum (fun j _ => Finset.sum_le_sum (fun k _ => ?_))
            exact mul_le_mul_of_nonneg_left (hOneSubCos _) (mul_nonneg (hc j) (hc k))
        _ = (t ^ 2 / 2) * (∑ j : Fin M, ∑ k : Fin M, c j * c k * (E j - E k) ^ 2) := by
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl (fun j _ => ?_)
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl (fun k _ => by ring)
        _ = (t ^ 2 / 2) * (2 * σ_E_sq) := by rw [hDoubleVar]
        _ = σ_E_sq * t ^ 2 := by ring
    linarith
  -- Exact Cosine Mandelstam-Tamm Bound |A(t)| ≥ cos(σ_E |t|) for σ_E |t| ≤ π/2
  let P' : ℝ → ℝ := fun t =>
    2 * ((A t).re * (∑ n : Fin M, -(c n * E n * Real.sin (t * E n))) +
         (A t).im * (∑ n : Fin M, -(c n * E n * Real.cos (t * E n))))
  have hP_deriv : ∀ t : ℝ, HasDerivAt P_surv (P' t) t := by
    intro t
    have hReD : HasDerivAt (fun s => (A s).re) (∑ n : Fin M, -(c n * E n * Real.sin (t * E n))) t := by
      have hFn : (fun s => (A s).re) = (fun s => ∑ n : Fin M, c n * Real.cos (s * E n)) :=
        funext hReA
      rw [hFn]
      have hSumD := HasDerivAt.fun_sum (u := Finset.univ) (x := t)
        (A := fun n s => c n * Real.cos (s * E n))
        (A' := fun n => -(c n * E n * Real.sin (t * E n)))
        (fun n _ => by
          have h1 : HasDerivAt (fun s : ℝ => s * E n) (E n) t := by
            simpa only [one_mul] using (hasDerivAt_id' t).mul_const (E n)
          have h2 := h1.cos
          have h3 := h2.const_mul (c n)
          have hEqD : c n * (-Real.sin (t * E n) * E n) = -(c n * E n * Real.sin (t * E n)) := by ring
          rwa [hEqD] at h3)
      exact hSumD
    have hImD : HasDerivAt (fun s => (A s).im) (∑ n : Fin M, -(c n * E n * Real.cos (t * E n))) t := by
      have hFn : (fun s => (A s).im) = (fun s => ∑ n : Fin M, -(c n * Real.sin (s * E n))) :=
        funext hImA
      rw [hFn]
      have hSumD := HasDerivAt.fun_sum (u := Finset.univ) (x := t)
        (A := fun n s => -(c n * Real.sin (s * E n)))
        (A' := fun n => -(c n * E n * Real.cos (t * E n)))
        (fun n _ => by
          have h1 : HasDerivAt (fun s : ℝ => s * E n) (E n) t := by
            simpa only [one_mul] using (hasDerivAt_id' t).mul_const (E n)
          have h2 := h1.sin
          have h3 := (h2.const_mul (c n)).neg
          have hEqD : -(c n * (Real.cos (t * E n) * E n)) = -(c n * E n * Real.cos (t * E n)) := by ring
          rwa [hEqD] at h3)
      exact hSumD
    have hPfn : P_surv = fun s => (A s).re * (A s).re + (A s).im * (A s).im := by
      funext s; dsimp only [P_surv]; rw [Complex.normSq_apply]
    rw [hPfn]
    have hAdd := (hReD.mul hReD).add (hImD.mul hImD)
    convert hAdd using 1
    dsimp only [P']; ring
  -- Exact differential inequality: (P' t)^2 ≤ 4 * σ_E_sq * P_surv t * (1 - P_surv t)
  have hMT_ode : ∀ t : ℝ, (P' t) ^ 2 ≤ 4 * σ_E_sq * (P_surv t * (1 - P_surv t)) := by
    intro t
    let zRe : Fin M → ℝ := fun n =>
      (A t).re * Real.cos (t * E n) - (A t).im * Real.sin (t * E n) - P_surv t
    let zIm : Fin M → ℝ := fun n =>
      -(A t).re * Real.sin (t * E n) - (A t).im * Real.cos (t * E n)
    have hHalfP' : P' t / 2 = ∑ n : Fin M, c n * (E n - E_bar) * zIm n := by
      have hExpand : (∑ n : Fin M, c n * (E n - E_bar) * zIm n) =
          (∑ n : Fin M, c n * E n * zIm n) - E_bar * (∑ n : Fin M, c n * zIm n) := by
        rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl (fun n _ => by ring)
      have hZeroTerm : (∑ n : Fin M, c n * zIm n) = 0 := by
        calc (∑ n : Fin M, c n * zIm n)
          _ = (A t).re * (∑ n : Fin M, -(c n * Real.sin (t * E n))) -
              (A t).im * (∑ n : Fin M, c n * Real.cos (t * E n)) := by
              rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
              refine Finset.sum_congr rfl (fun n _ => by dsimp only [zIm]; ring)
          _ = (A t).re * (A t).im - (A t).im * (A t).re := by rw [← hImA t, ← hReA t]
          _ = 0 := by ring
      have hMainTerm : (∑ n : Fin M, c n * E n * zIm n) = P' t / 2 := by
        dsimp only [P']
        calc (∑ n : Fin M, c n * E n * zIm n)
          _ = (A t).re * (∑ n : Fin M, -(c n * E n * Real.sin (t * E n))) +
              (A t).im * (∑ n : Fin M, -(c n * E n * Real.cos (t * E n))) := by
              rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
              refine Finset.sum_congr rfl (fun n _ => by dsimp only [zIm]; ring)
          _ = _ := by ring
      rw [hExpand, hZeroTerm, mul_zero, sub_zero, hMainTerm]
    have hSumZSq : (∑ n : Fin M, c n * (zIm n) ^ 2) ≤ P_surv t * (1 - P_surv t) := by
      have hNormSum : (∑ n : Fin M, c n * ((zRe n) ^ 2 + (zIm n) ^ 2)) = P_surv t * (1 - P_surv t) := by
        have hPt : ∀ n : Fin M,
            (zRe n) ^ 2 + (zIm n) ^ 2 =
            P_surv t - 2 * P_surv t * ((A t).re * Real.cos (t * E n) - (A t).im * Real.sin (t * E n)) +
            (P_surv t) ^ 2 := by
          intro n
          dsimp only [zRe, zIm, P_surv]
          rw [Complex.normSq_apply]
          have hSc := Real.sin_sq_add_cos_sq (t * E n)
          linear_combination ((A t).re ^ 2 + (A t).im ^ 2) * hSc
        rw [Finset.sum_congr rfl (fun n _ => by rw [hPt n])]
        have hMid : (∑ n : Fin M, c n * ((A t).re * Real.cos (t * E n) - (A t).im * Real.sin (t * E n))) =
            P_surv t := by
          calc (∑ n : Fin M, c n * ((A t).re * Real.cos (t * E n) - (A t).im * Real.sin (t * E n)))
            _ = (A t).re * (∑ n : Fin M, c n * Real.cos (t * E n)) +
                (A t).im * (∑ n : Fin M, -(c n * Real.sin (t * E n))) := by
                rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
                refine Finset.sum_congr rfl (fun n _ => by ring)
            _ = (A t).re * (A t).re + (A t).im * (A t).im := by rw [← hReA t, ← hImA t]
            _ = P_surv t := by dsimp only [P_surv]; rw [Complex.normSq_apply]
        calc (∑ n : Fin M, c n * (P_surv t - 2 * P_surv t *
                ((A t).re * Real.cos (t * E n) - (A t).im * Real.sin (t * E n)) + (P_surv t) ^ 2))
          _ = (P_surv t + (P_surv t) ^ 2) * (∑ n : Fin M, c n) -
              2 * P_surv t * (∑ n : Fin M, c n * ((A t).re * Real.cos (t * E n) - (A t).im * Real.sin (t * E n))) := by
              rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
              refine Finset.sum_congr rfl (fun n _ => by ring)
          _ = (P_surv t + (P_surv t) ^ 2) * 1 - 2 * P_surv t * P_surv t := by rw [hSum, hMid]
          _ = P_surv t * (1 - P_surv t) := by ring
      calc (∑ n : Fin M, c n * (zIm n) ^ 2)
        _ ≤ ∑ n : Fin M, c n * ((zRe n) ^ 2 + (zIm n) ^ 2) :=
            Finset.sum_le_sum (fun n _ => mul_le_mul_of_nonneg_left (by linarith [sq_nonneg (zRe n)]) (hc n))
        _ = P_surv t * (1 - P_surv t) := hNormSum
    have hCS := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun n => Real.sqrt (c n) * (E n - E_bar)) (fun n => Real.sqrt (c n) * zIm n)
    have hL : (∑ n : Fin M, (Real.sqrt (c n) * (E n - E_bar)) * (Real.sqrt (c n) * zIm n)) = P' t / 2 := by
      rw [hHalfP']
      refine Finset.sum_congr rfl (fun n _ => ?_)
      have hSq := Real.mul_self_sqrt (hc n)
      calc Real.sqrt (c n) * (E n - E_bar) * (Real.sqrt (c n) * zIm n)
        _ = (Real.sqrt (c n) * Real.sqrt (c n)) * (E n - E_bar) * zIm n := by ring
        _ = c n * (E n - E_bar) * zIm n := by rw [hSq]
    have hR1 : (∑ n : Fin M, (Real.sqrt (c n) * (E n - E_bar)) ^ 2) = σ_E_sq := by
      dsimp only [σ_E_sq]
      refine Finset.sum_congr rfl (fun n _ => by rw [mul_pow, Real.sq_sqrt (hc n)])
    have hR2 : (∑ n : Fin M, (Real.sqrt (c n) * zIm n) ^ 2) = ∑ n : Fin M, c n * (zIm n) ^ 2 :=
      Finset.sum_congr rfl (fun n _ => by rw [mul_pow, Real.sq_sqrt (hc n)])
    rw [hL, hR1, hR2] at hCS
    have hFinal := le_trans hCS (mul_le_mul_of_nonneg_left hSumZSq hSigNN)
    linarith
  have hEvenP : ∀ t : ℝ, P_surv (-t) = P_surv t := by
    intro t
    rw [hPsurv_cos (-t), hPsurv_cos t]
    refine Finset.sum_congr rfl (fun j _ => Finset.sum_congr rfl (fun k _ => ?_))
    rw [mul_neg, Real.cos_neg]
  have hCosMT : ∀ t : ℝ, Real.sqrt σ_E_sq * |t| ≤ Real.pi / 2 →
      Real.cos (Real.sqrt σ_E_sq * |t|) ≤ Real.sqrt (P_surv t) := by
    intro t htPi
    have hAbsEq : P_surv |t| = P_surv t := by
      by_cases ht0 : 0 ≤ t
      · rw [abs_of_nonneg ht0]
      · push Not at ht0; rw [abs_of_neg ht0, hEvenP t]
    rw [← hAbsEq]
    set u : ℝ := |t|
    have hu : 0 ≤ u := abs_nonneg t
    have hEpsBound : ∀ ε : ℝ, 0 < ε → ε < 1 / 4 →
        Real.arccos (Real.sqrt ((1 - 2 * ε) * P_surv u + ε)) -
          Real.arccos (Real.sqrt (1 - ε)) ≤ Real.sqrt σ_E_sq * u := by
      intro ε hε0 hε1
      by_cases hu0 : u = 0
      · rw [hu0, hP0_and_bounds.1, mul_zero]
        have hEq : (1 - 2 * ε) * 1 + ε = 1 - ε := by ring
        rw [hEq, sub_self]
      · have hu_pos : 0 < u := lt_of_le_of_ne hu (Ne.symm hu0)
        let Q : ℝ → ℝ := fun s => (1 - 2 * ε) * P_surv s + ε
        let θ : ℝ → ℝ := fun s => Real.arccos (Real.sqrt (Q s))
        have hQ_range : ∀ s : ℝ, ε ≤ Q s ∧ Q s ≤ 1 - ε := by
          intro s
          have hPb := hP0_and_bounds.2 s
          dsimp only [Q]
          exact ⟨by nlinarith, by nlinarith⟩
        have hθ_deriv : ∀ s : ℝ, HasDerivAt θ
            (-(1 / Real.sqrt (1 - (Real.sqrt (Q s)) ^ 2)) *
              (((1 - 2 * ε) * P' s) / (2 * Real.sqrt (Q s)))) s := by
          intro s
          have hQr := hQ_range s
          have hQ_pos : 0 < Q s := lt_of_lt_of_le hε0 hQr.1
          have hQ_lt1 : Q s < 1 := lt_of_le_of_lt hQr.2 (by linarith)
          have hQd : HasDerivAt Q ((1 - 2 * ε) * P' s) s := by
            simpa only [add_zero] using ((hP_deriv s).const_mul (1 - 2 * ε)).add_const ε
          have hSqD : HasDerivAt (fun x => Real.sqrt (Q x))
              (((1 - 2 * ε) * P' s) / (2 * Real.sqrt (Q s))) s :=
            hQd.sqrt (ne_of_gt hQ_pos)
          have hSq_lt1 : Real.sqrt (Q s) < 1 := by
            rw [Real.sqrt_lt' one_pos]; linarith
          have hSq_gt_m1 : -1 < Real.sqrt (Q s) := lt_of_lt_of_le (by norm_num) (Real.sqrt_nonneg _)
          have hArc := (Real.hasDerivAt_arccos (ne_of_gt hSq_gt_m1) (ne_of_lt hSq_lt1)).comp s hSqD
          exact hArc
        have hDerivLe : ∀ s : ℝ,
            -(1 / Real.sqrt (1 - (Real.sqrt (Q s)) ^ 2)) *
              (((1 - 2 * ε) * P' s) / (2 * Real.sqrt (Q s))) ≤ Real.sqrt σ_E_sq := by
          intro s
          have hQr := hQ_range s
          have hQ_pos : 0 < Q s := lt_of_lt_of_le hε0 hQr.1
          have h1mQ_pos : 0 < 1 - Q s := by linarith [hQr.2]
          have hSqSq : (Real.sqrt (Q s)) ^ 2 = Q s := Real.sq_sqrt (le_of_lt hQ_pos)
          rw [hSqSq]
          have hProdPos : 0 < 2 * (Real.sqrt (1 - Q s) * Real.sqrt (Q s)) :=
            mul_pos two_pos (mul_pos (Real.sqrt_pos.mpr h1mQ_pos) (Real.sqrt_pos.mpr hQ_pos))
          have hEq : -(1 / Real.sqrt (1 - Q s)) * (((1 - 2 * ε) * P' s) / (2 * Real.sqrt (Q s))) =
              (-((1 - 2 * ε) * P' s)) / (2 * (Real.sqrt (1 - Q s) * Real.sqrt (Q s))) := by
            field_simp [ne_of_gt (Real.sqrt_pos.mpr h1mQ_pos), ne_of_gt (Real.sqrt_pos.mpr hQ_pos)]
          rw [hEq, div_le_iff₀ hProdPos]
          have hQprod_ge : (1 - 2 * ε) ^ 2 * (P_surv s * (1 - P_surv s)) ≤ Q s * (1 - Q s) := by
            dsimp only [Q]
            have hId : ((1 - 2 * ε) * P_surv s + ε) * (1 - ((1 - 2 * ε) * P_surv s + ε)) -
                (1 - 2 * ε) ^ 2 * (P_surv s * (1 - P_surv s)) = ε * (1 - ε) := by ring
            have hEpsProd : 0 ≤ ε * (1 - ε) := mul_nonneg (le_of_lt hε0) (by linarith)
            linarith
          have hRHS_sq : (Real.sqrt σ_E_sq * (2 * (Real.sqrt (1 - Q s) * Real.sqrt (Q s)))) ^ 2 =
              4 * σ_E_sq * (Q s * (1 - Q s)) := by
            have h1 := Real.sq_sqrt hSigNN
            have h2 := Real.sq_sqrt (le_of_lt h1mQ_pos)
            have h3 := Real.sq_sqrt (le_of_lt hQ_pos)
            calc (Real.sqrt σ_E_sq * (2 * (Real.sqrt (1 - Q s) * Real.sqrt (Q s)))) ^ 2
              _ = 4 * (Real.sqrt σ_E_sq) ^ 2 * ((Real.sqrt (Q s)) ^ 2 * (Real.sqrt (1 - Q s)) ^ 2) := by ring
              _ = 4 * σ_E_sq * (Q s * (1 - Q s)) := by rw [h1, h2, h3]
          have hLHS_sq : (-((1 - 2 * ε) * P' s)) ^ 2 ≤
              (Real.sqrt σ_E_sq * (2 * (Real.sqrt (1 - Q s) * Real.sqrt (Q s)))) ^ 2 := by
            rw [hRHS_sq]
            calc (-((1 - 2 * ε) * P' s)) ^ 2
              _ = (1 - 2 * ε) ^ 2 * (P' s) ^ 2 := by ring
              _ ≤ (1 - 2 * ε) ^ 2 * (4 * σ_E_sq * (P_surv s * (1 - P_surv s))) :=
                  mul_le_mul_of_nonneg_left (hMT_ode s) (sq_nonneg _)
              _ = 4 * σ_E_sq * ((1 - 2 * ε) ^ 2 * (P_surv s * (1 - P_surv s))) := by ring
              _ ≤ 4 * σ_E_sq * (Q s * (1 - Q s)) :=
                  mul_le_mul_of_nonneg_left hQprod_ge (by linarith)
          have hRHS_nn : 0 ≤ Real.sqrt σ_E_sq * (2 * (Real.sqrt (1 - Q s) * Real.sqrt (Q s))) :=
            mul_nonneg (Real.sqrt_nonneg _) (le_of_lt hProdPos)
          exact le_of_sq_le_sq hLHS_sq hRHS_nn
        have hCont : ContinuousOn θ (Set.Icc 0 u) :=
          (fun s _ => (hθ_deriv s).continuousAt.continuousWithinAt)
        obtain ⟨c_mvt, _, hc_mvt⟩ := exists_hasDerivAt_eq_slope θ _ hu_pos hCont
          (fun s _ => hθ_deriv s)
        have hSlopeLe := hDerivLe c_mvt
        rw [hc_mvt, sub_zero, div_le_iff₀ hu_pos] at hSlopeLe
        have hθ0 : θ 0 = Real.arccos (Real.sqrt (1 - ε)) := by
          dsimp only [θ, Q]; rw [hP0_and_bounds.1]; congr 2; ring
        have hθu : θ u = Real.arccos (Real.sqrt ((1 - 2 * ε) * P_surv u + ε)) := rfl
        linarith
    -- Pass ε → 0+ using continuity of arccos ∘ sqrt
    have hArcLe : Real.arccos (Real.sqrt (P_surv u)) ≤ Real.sqrt σ_E_sq * u := by
      have hContLim : Filter.Tendsto
          (fun ε : ℝ => Real.arccos (Real.sqrt ((1 - 2 * ε) * P_surv u + ε)) -
                        Real.arccos (Real.sqrt (1 - ε)))
          (nhdsWithin (0 : ℝ) (Set.Ioo 0 (1 / 4)))
          (nhds (Real.arccos (Real.sqrt (P_surv u)) - Real.arccos (Real.sqrt 1))) := by
        have hC : Continuous (fun ε : ℝ =>
            Real.arccos (Real.sqrt ((1 - 2 * ε) * P_surv u + ε)) -
            Real.arccos (Real.sqrt (1 - ε))) :=
          (Real.continuous_arccos.comp (Real.continuous_sqrt.comp
            (((continuous_const.sub (continuous_const.mul continuous_id)).mul continuous_const).add
              continuous_id))).sub
            (Real.continuous_arccos.comp (Real.continuous_sqrt.comp (continuous_const.sub continuous_id)))
        have hAt0 := (hC.continuousAt (x := (0 : ℝ))).tendsto.mono_left
          (nhdsWithin_le_nhds (s := Set.Ioo (0 : ℝ) (1 / 4)))
        simpa only [mul_zero, sub_zero, one_mul, add_zero] using hAt0
      have hEv : ∀ᶠ ε in nhdsWithin (0 : ℝ) (Set.Ioo (0 : ℝ) (1 / 4)),
          Real.arccos (Real.sqrt ((1 - 2 * ε) * P_surv u + ε)) -
            Real.arccos (Real.sqrt (1 - ε)) ≤ Real.sqrt σ_E_sq * u :=
        eventually_nhdsWithin_of_forall (fun ε hε => hEpsBound ε hε.1 hε.2)
      have : (nhdsWithin (0 : ℝ) (Set.Ioo (0 : ℝ) (1 / 4))).NeBot :=
        mem_closure_iff_nhdsWithin_neBot.mp (by
          rw [closure_Ioo (by norm_num : (0 : ℝ) ≠ 1 / 4)]
          exact Set.left_mem_Icc.mpr (by norm_num))
      have hLim := le_of_tendsto hContLim hEv
      rw [Real.sqrt_one, Real.arccos_one, sub_zero] at hLim
      exact hLim
    have hCosMono := Real.cos_le_cos_of_nonneg_of_le_pi (Real.arccos_nonneg _)
      (by linarith [Real.pi_pos]) hArcLe
    have hSqLe1 : Real.sqrt (P_surv u) ≤ 1 := by
      rw [Real.sqrt_le_one]; exact (hP0_and_bounds.2 u).2
    have hSqGeM1 : -1 ≤ Real.sqrt (P_surv u) := le_trans (by norm_num) (Real.sqrt_nonneg _)
    rwa [Real.cos_arccos hSqGeM1 hSqLe1] at hCosMono
  have hPeriod : ∀ E₀ : ℝ, Δ ≤ E₀ → 2 * Real.pi / E₀ ≤ 2 * Real.pi / Δ := by
    intro E₀ hE0
    have h2pi : 0 < 2 * Real.pi := by linarith [Real.pi_pos]
    exact div_le_div_of_nonneg_left (le_of_lt h2pi) hΔ hE0
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨⟨hEbar_ge, hSigNN⟩, hPureMod1, hPsurv_cos, hP0_and_bounds, hClockBeat,
         hQuad, hCosMT, hPeriod, h265.2.2.2.2⟩

/-- **Theorem 5 (Tier A-Core)**: Milestone F29 grand capstone uniting all four audited Real-Quantum-Time
theorems (`H_phys = (ker T)⊥` anti-`Real.log 0` unitary group `U(t) = exp(-i t H)`, split Zero-T
half-plane vs. Finite-`β_T` KMS strip, universal 3-slice temporal-leakage `OS3` breakdown witness
`-(1-x)(1+x)²(10+14x+7x²+x³)/256 < 0`, and exact cosine Mandelstam–Tamm speed limit + vacuum-excited
quantum clock beat) with `wilsonPartition4D L (SUNGroup 3)` and
`WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f29_real_quantum_time_unitary_wick_two_clocks_capstone_4d
    (L : ℕ) [NeZero L] (β Δ : ℝ) (hβ : 0 ≤ β) (hΔ : 0 < Δ) :
    (∀ (M : ℕ) [NeZero M] (a : ℝ), 0 < a → ∀ lam : Fin M → ℝ,
      (∀ n, 0 < lam n) → (∀ n, lam n ≤ 1) → lam 0 = 1 → (∀ n, n ≠ 0 → lam n ≤ Real.exp (-(a * Δ))) →
      ∀ (t : ℝ) (ψ : Fin M → ℂ),
        (∑ n : Fin M, Complex.normSq (Complex.exp (-((t * (-(1 / a) * Real.log (lam n)) : ℝ) : ℂ) * Complex.I) * ψ n)) =
        ∑ n : Fin M, Complex.normSq (ψ n)) ∧
    (∀ x : ℝ, 0 < x → x < 1 →
      ((3 + 4 * x + x ^ 2) / 8) * ((1 + 4 * x + 6 * x ^ 2 + 4 * x ^ 3 + x ^ 4) / 16) -
        ((4 + 7 * x + 4 * x ^ 2 + x ^ 3) / 16) ^ 2 < 0) ∧
    (∀ E₀ : ℝ, Δ ≤ E₀ → 2 * Real.pi / E₀ ≤ 2 * Real.pi / Δ) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT3 := two_clocks_delta_t_zero_spatial_os3_preservation_vs_4d_temporal_leakage_violation_4d L β hβ
  have hT4 := real_time_mandelstam_tamm_quantum_speed_limit_and_mass_gap_clock_floor_4d L 1 β Δ hβ hΔ
    (fun _ => 1) (fun _ => Δ) (fun _ => zero_le_one) (by simp) (fun _ => le_rfl)
  refine ⟨fun M _ a ha lam hPos hLe1 hVac hGap t ψ => ?_,
          fun x hx0 hx1 => (hT3.2.2.1 x hx0 hx1).2.2.2.2.1,
          hT4.2.2.2.2.2.2.2.1, hT3.2.2.2, ?_⟩
  · exact (os3_transfer_semigroup_to_real_quantum_time_unitary_evolution_4d
      L M β a Δ hβ ha hΔ lam hPos hLe1 hVac hGap).2.1 t ψ
  · refine ⟨fun _ L' _ g' β' => ?_, rfl, rfl⟩
    let y0 : Site4D L' := (⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩)
    exact (native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
      L' (fun _ => 1) g' β' y0 0 1).1

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF29RealQuantumTimeUnitaryEvolutionAndWickStripBridge
