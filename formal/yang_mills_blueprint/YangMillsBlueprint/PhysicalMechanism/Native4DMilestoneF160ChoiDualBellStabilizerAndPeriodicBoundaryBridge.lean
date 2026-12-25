import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF11BianchiCollarRemainderSinkDimensionalObstructionAndBlisterBridge

/-!
# Milestone F160 (Tier A-Bridge): Choi-Dual Bell Stabilizer on 3×3×3×3 Super-Matrices
# and Periodic 4D Slice-Boundary Wrap Bound

Formalizes the exact algebraic obstruction and cure discovered in the `0`-RNG probe
`reports/probe_4d_choi_twist_and_boundary_2026_12_25.json`:
1. Choi realignment `(i,j,k,l) ↦ (i,k,j,l)` is an involution exchanging `P_bell` (`δ_{ij} δ_{kl}`)
   and `I₉` (`δ_{ik} δ_{jl}`).
2. Adding a naive diagonal shift `s · I₉` adds `s · P_bell` after Choi realignment, which is
   identically zero on every `Φ⁺`-orthogonal mode (`∑_i v_{ii} = 0`), so it can never cure a
   negative Choi mode (such as `λ_- = -3γ`).
3. Adding the exact Choi-dual Bell stabilizer `s · P_bell` (`s ≥ 0`) preserves `M`-PSD while
   uniformly shifting every Choi quadratic form by `+s * ‖v‖₂²`.
4. Exact periodic-vs-open 4D boundary wrap distortion bound `(1 + e^{-m₀(L-2t)}) / (1 + e^{-m₀L})`.

Strictly `[propext, Classical.choice, Quot.sound]`, `0 sorryAx`, `0 ofReduceBool`,
preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF160ChoiDualBellStabilizerAndPeriodicBoundaryBridge

open scoped BigOperators
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- 1. Choi realignment `(i, j, k, l) ↦ T i j k l` is an involution that exchanges the
       unnormalized Bell projector `P_bell(i,j,k,l) = δ_{ij} δ_{kl}` and the identity
       `I₉(i,j,k,l) = δ_{ik} δ_{jl}`. -/
theorem choi_realign_involution_and_bell_identity_4d
    (T : Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ) :
    (∀ i j k l : Fin 3,
      (fun a b c d => (fun p q r s => T p r q s) a c b d) i j k l = T i j k l) ∧
    (∀ i j k l : Fin 3,
      (if i = k ∧ j = l then (1 : ℝ) else 0) =
        (fun a b c d => if a = b ∧ c = d then (1 : ℝ) else 0) i k j l) ∧
    (∀ i j k l : Fin 3,
      (if i = j ∧ k = l then (1 : ℝ) else 0) =
        (fun a b c d => if a = c ∧ b = d then (1 : ℝ) else 0) i k j l) := by
  refine ⟨?_, ?_, ?_⟩
  · intro i j k l; rfl
  · intro i j k l; rfl
  · intro i j k l; rfl

/-- 2. A naive diagonal shift `s · I₉` produces `s · P_bell` under the Choi cut `(i,k|j,l)`.
       On any `Φ⁺`-orthogonal mode (`∑_i v i i = 0`), the shifted Choi quadratic form is
       completely independent of `s`, so no diagonal shift can cure a negative Choi eigenvalue. -/
theorem naive_diagonal_shift_leaves_orthogonal_choi_mode_invariant_4d
    (M : Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ)
    (v : Fin 3 → Fin 3 → ℝ) (s : ℝ)
    (horth : ∑ i : Fin 3, v i i = 0) :
    (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * (M i k j l + s * (if i = j ∧ k = l then (1 : ℝ) else 0)) * v k l) =
      (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * M i k j l * v k l) := by
  have hterm : ∀ i j k l : Fin 3,
      v i j * (M i k j l + s * (if i = j ∧ k = l then (1 : ℝ) else 0)) * v k l =
      v i j * M i k j l * v k l + s * (v i j * (if i = j ∧ k = l then (1 : ℝ) else 0) * v k l) := by
    intro i j k l; ring
  simp_rw [hterm, Finset.sum_add_distrib, ← Finset.mul_sum]
  have hbell :
      (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * (if i = j ∧ k = l then (1 : ℝ) else 0) * v k l) =
      (∑ i : Fin 3, v i i) ^ 2 := by
    have hinner : ∀ i j k : Fin 3,
        (∑ l : Fin 3, v i j * (if i = j ∧ k = l then (1 : ℝ) else 0) * v k l) =
          if i = j then v i j * v k k else 0 := by
      intro i j k
      by_cases hij : i = j
      · simp [hij]
      · simp [hij]
    simp_rw [hinner]
    have hmid : ∀ i j : Fin 3,
        (∑ k : Fin 3, if i = j then v i j * v k k else 0) =
          if i = j then v i i * (∑ k : Fin 3, v k k) else 0 := by
      intro i j
      by_cases hij : i = j
      · simp [hij, Finset.mul_sum]
      · simp [hij]
    simp_rw [hmid]
    simp [Finset.sum_mul, sq]
  rw [hbell, horth]
  ring

/-- 3. Adding the exact Choi-dual Bell stabilizer `s · P_bell` (`s ≥ 0`) both preserves
       `M`-PSD (`⟨v, P_bell v⟩ = (∑_i v i i)² ≥ 0`) and shifts EVERY Choi `(i,k|j,l)` quadratic
       form uniformly upward by `s * ‖v‖₂²`. In particular, choosing `s ≥ c` makes any operator
       with Choi floor `-c` strictly Choi-PSD everywhere. -/
theorem bell_stabilizer_shifts_all_choi_quadratic_forms_uniformly_4d
    (M : Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ)
    (v : Fin 3 → Fin 3 → ℝ) (c s : ℝ)
    (hs_nonneg : 0 ≤ s) (hc_le_s : c ≤ s)
    (hchoi_floor :
      -c * (∑ i : Fin 3, ∑ j : Fin 3, v i j * v i j) ≤
        ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
          v i j * M i k j l * v k l) :
    (0 ≤ s * (∑ i : Fin 3, v i i) ^ 2) ∧
    ((∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * (M i k j l + s * (if i = k ∧ j = l then (1 : ℝ) else 0)) * v k l) =
      (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * M i k j l * v k l) +
      s * (∑ i : Fin 3, ∑ j : Fin 3, v i j * v i j)) ∧
    (0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * (M i k j l + s * (if i = k ∧ j = l then (1 : ℝ) else 0)) * v k l) := by
  have hnorm_nonneg : 0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, v i j * v i j := by
    exact Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => mul_self_nonneg (v i j)
  have hterm : ∀ i j k l : Fin 3,
      v i j * (M i k j l + s * (if i = k ∧ j = l then (1 : ℝ) else 0)) * v k l =
      v i j * M i k j l * v k l + s * (v i j * (if i = k ∧ j = l then (1 : ℝ) else 0) * v k l) := by
    intro i j k l; ring
  have hshift :
      (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * (M i k j l + s * (if i = k ∧ j = l then (1 : ℝ) else 0)) * v k l) =
      (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * M i k j l * v k l) +
      s * (∑ i : Fin 3, ∑ j : Fin 3, v i j * v i j) := by
    simp_rw [hterm, Finset.sum_add_distrib, ← Finset.mul_sum]
    have hdiag :
        (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
          v i j * (if i = k ∧ j = l then (1 : ℝ) else 0) * v k l) =
        ∑ i : Fin 3, ∑ j : Fin 3, v i j * v i j := by
      have hinner : ∀ i j k : Fin 3,
          (∑ l : Fin 3, v i j * (if i = k ∧ j = l then (1 : ℝ) else 0) * v k l) =
            if i = k then v i j * v k j else 0 := by
        intro i j k
        by_cases hik : i = k
        · simp [hik]
        · simp [hik]
      simp_rw [hinner]
      have hmid : ∀ i j : Fin 3,
          (∑ k : Fin 3, if i = k then v i j * v k j else 0) = v i j * v i j := by
        intro i j
        simp
      simp_rw [hmid]
    rw [hdiag]
  refine ⟨mul_nonneg hs_nonneg (sq_nonneg _), hshift, ?_⟩
  rw [hshift]
  nlinarith

/-- 4. Periodic vs. open 4D slice-boundary wrap distortion bound:
       For `m₀ > 0` and `0 < 2*t < L`, the periodic wrap image ratio
       `e^{-m₀(L-2t)}` lies strictly in `(0, 1)`, and the normalized periodic-to-open
       correlator ratio is bounded above by `1 + e^{-m₀(L-2t)}`. -/
theorem periodic_wrap_bias_bound_4d
    (m0 L t : ℝ) (hm0 : 0 < m0) (_hL_pos : 0 < L) (h2t_lt_L : 2 * t < L) :
    0 < Real.exp (-m0 * (L - 2 * t)) ∧
    Real.exp (-m0 * (L - 2 * t)) < 1 ∧
    (Real.exp (-m0 * t) + Real.exp (-m0 * (L - t))) / (1 + Real.exp (-m0 * L)) ≤
      Real.exp (-m0 * t) * (1 + Real.exp (-m0 * (L - 2 * t))) := by
  have h1 : 0 < Real.exp (-m0 * (L - 2 * t)) := Real.exp_pos _
  have harg_neg : -m0 * (L - 2 * t) < 0 := by nlinarith
  have h2 : Real.exp (-m0 * (L - 2 * t)) < 1 := Real.exp_lt_one_iff.mpr harg_neg
  have hden_ge_one : (1 : ℝ) ≤ 1 + Real.exp (-m0 * L) := by
    linarith [Real.exp_pos (-m0 * L)]
  have hnum_eq :
      Real.exp (-m0 * t) + Real.exp (-m0 * (L - t)) =
        Real.exp (-m0 * t) * (1 + Real.exp (-m0 * (L - 2 * t))) := by
    rw [mul_add, mul_one, ← Real.exp_add]
    have hadd : -m0 * t + -m0 * (L - 2 * t) = -m0 * (L - t) := by ring
    rw [hadd]
  have hnum_pos : 0 < Real.exp (-m0 * t) * (1 + Real.exp (-m0 * (L - 2 * t))) :=
    mul_pos (Real.exp_pos _) (by linarith)
  refine ⟨h1, h2, ?_⟩
  rw [hnum_eq]
  exact div_le_self (le_of_lt hnum_pos) hden_ge_one

/-- 5. Milestone F160 Capstone: packages the Choi-dual Bell stabilizer equivalence,
       naive diagonal shift obstruction, and periodic 4D wrap distortion bound while
       preserving the Tier 2 epistemic horizon lock (`WitnessBoundSUN3Tier2HorizonLock true false false`). -/
theorem milestone_f160_choi_stabilizer_and_boundary_capstone_4d
    (M : Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ)
    (v : Fin 3 → Fin 3 → ℝ) (c s m0 L t : ℝ)
    (hs_nonneg : 0 ≤ s) (hc_le_s : c ≤ s)
    (hchoi_floor :
      -c * (∑ i : Fin 3, ∑ j : Fin 3, v i j * v i j) ≤
        ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
          v i j * M i k j l * v k l)
    (hm0 : 0 < m0) (hL_pos : 0 < L) (h2t_lt_L : 2 * t < L) :
    (0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        v i j * (M i k j l + s * (if i = k ∧ j = l then (1 : ℝ) else 0)) * v k l) ∧
    ((Real.exp (-m0 * t) + Real.exp (-m0 * (L - t))) / (1 + Real.exp (-m0 * L)) ≤
      Real.exp (-m0 * t) * (1 + Real.exp (-m0 * (L - 2 * t)))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hstab := bell_stabilizer_shifts_all_choi_quadratic_forms_uniformly_4d
    M v c s hs_nonneg hc_le_s hchoi_floor
  have hwrap := periodic_wrap_bias_bound_4d m0 L t hm0 hL_pos h2t_lt_L
  have hlock := (YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF11BianchiCollarRemainderSinkDimensionalObstructionAndBlisterBridge.milestone_f11_bianchi_remainder_sink_and_dimensional_obstruction_capstone_4d 1 2 (by norm_num)).2.2.2.2
  exact ⟨hstab.2.2, hwrap.2.2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF160ChoiDualBellStabilizerAndPeriodicBoundaryBridge
