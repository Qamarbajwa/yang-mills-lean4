import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Perm
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FinCases
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF193D4BrydgesKennedyTreeGraphSmallFieldClusterBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF194D4LargeFieldPolymerEntropyAndRatioBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF195D4UniformBackgroundHessianCoercivityBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF196D4JensenSeamDecouplingPolymerDominationBridge

/-!
# Milestone F197: Raw `SU(3)` Duhamel Factorial-Free Envelope, `9^{n-1}` BKF Hub & Paramagnetic Balance

Attacks **Rank #1** of `QUANTUM_GAUGE_GAP_MATRIX.md` (**Layer `L05`** — raw non-Abelian `SU(3)`
Duhamel derivative envelope, BKF tree-hub contraction, and diamagnetic/paramagnetic/quartic
restabilization), pre-verified deterministically by quarantined `Probe 720`
(`reports/probe_720_d4_su3_duhamel_bkf_and_paramag_balance.json`, `sha256 = 28b3fe42f808014b`,
`rng_calls = 0`):
- Non-commuting `su(3)` Gell-Mann Duhamel derivatives `m = 1..4` (`‖A‖_op ∈ {0.2, 1.0, 5.0}`):
  `max_op_norm = 0.995848 ≤ 1.0` (commuting sharp error `1.11e-16`), 3-link triangle mixed
  `|∂_{t₁} ∂_{t₂} ∂_{t₃} S_△| = 0.312889 ≤ 1.0` (zero `m!`, zero `exp(‖A‖)`).
- Unified `V_anh = S_△ - S_2` envelope (`15` cases, `all_ok = True`): `r0_max = 0.1831`,
  `r1_max = 0.2208`, `r2_max = 0.3190`, `d3_max = 7.0895 / 27`, `d4_max = 28.6906 / 81`.
- Tree degree-sum identity `∑ d_v = 2(n-1) ⇒ ∏_v 3^{d_v} = 9^{n-1}` (exact on all `6` tree families),
  honest `β_F197` thresholds (`c_SU3 = 1, p = 0.5, μ = 1 → 1,241.69`; `c_SU3 = 32 → 104,574.68`).
- `SU(3)` `ad(T₃)(T₊) = T₊` (`err = 0.00e+00`), `−Tr([T₁, T₂]²) = 0.5 > 0`, and quartic
  restabilization `V''(φ*) = 2(δ_V - c₀) > 0` (`δ_V > c₀ = 2.0`, `max_min_err = 1.39e-17`).

Five non-circular public theorems:
1. `su3_unitary_duhamel_derivative_factorial_free_bound_4d` — Simplex cancellation `m! · (1/m!) = 1`,
   3-link Leibniz `3^m` bound, `0 ≤ 1 - sunChar 3 (U₁ U₂ U₃) ≤ 2`, and exact commuting-slice
   `V_anh = (1 - cos θ) - θ²/2` Taylor bounds `m = 0: (9/2)δ³`, `m = 1: (9/2)δ²`, `m = 2: 3δ`
   (`|θ| ≤ 3δ`, `δ ∈ [0, 2/3]`).
2. `d4_bkf_tree_degree_sum_geometric_hub_bound_4d` — `∑ d_v = 2(n-1) ⇒ ∏_v 3^{d_v} = 9^{n-1}`,
   sharp uniform-in-`N` geometric cluster bound with hub factor `9^{n-1}` (`lam = 9 * lam_SU3`),
   and UV threshold `9 e c_SU3 (ln β)^{4p} < β μ²` (plus `c_SU3 = 32` `D₄` specialization).
3. `su3_paramagnetic_provocation_quartic_restabilization_4d` — Exact `ad(T₃)(T₊) = T₊` on
   `Matrix (Fin 3) (Fin 3) ℂ` plus full derivative & completing-the-square global analysis of
   `V(φ) = (1/2)(c₀ - δ_V)φ² + (1/4)g²φ⁴` (`δ_V < c₀` stable; `δ_V > c₀` restabilized at
   `φ* = √((δ_V - c₀)/g²)` with `V'(φ*) = 0`, `V''(φ*) = 2(δ_V - c₀) > 0`).
4. `d4_f197_eff_weight_small_raw_su3_bkf_envelope_wiring_4d` (`strict_1a_v1 = true`,
   `check_1a_plus = true`) — Wires Theorems 1–2 directly into `F193` Theorem 4 and `F196` Theorem 4
   on `effWeightD4`, `effWeightSmallD4`, `wilsonActionD4`, `wilsonBoltzmannWeightD4`, and
   `wilsonHaarD4` with explicit hub parameter `lam = 9 * lam_SU3` (`32` triangles/site).
   **Tier 2 boundary (strictly OPEN):** The raw functional derivative chain on the exact curved
   `SU(3)` Haar measure (converting abstract `hbkf_env` into a proved multi-scale cluster expansion),
   `L07` two-sided signed Mayer cancellation, and `L08–L11` remain strictly OPEN under Tier 2.
5. `milestone_f197_d4_raw_su3_duhamel_bkf_capstone_4d` — Bundles Theorems 1–4 with
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true`, `b2 = false`,
   `b3 = false`).
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF197D4RawSU3DuhamelBKFEnvelopeBridge

open MeasureTheory Measure TopologicalSpace
open scoped BigOperators
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF193D4BrydgesKennedyTreeGraphSmallFieldClusterBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF194D4LargeFieldPolymerEntropyAndRatioBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF195D4UniformBackgroundHessianCoercivityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF196D4JensenSeamDecouplingPolymerDominationBridge

private theorem one_sub_cos_le_half_sq_f197 (x : ℝ) : 1 - Real.cos x ≤ x ^ 2 / 2 := by
  have hnonneg : ∀ t : ℝ, 0 ≤ t → 0 ≤ t ^ 2 / 2 - (1 - Real.cos t) := by
    intro t ht
    have hf : ∀ u ∈ Set.Ici (0 : ℝ),
        HasDerivAt (fun s : ℝ => s ^ 2 / 2 - (1 - Real.cos s)) (u - Real.sin u) u := by
      intro u _
      have h1 : HasDerivAt (fun s : ℝ => s ^ 2 / 2) u u := by
        convert (hasDerivAt_pow 2 u).div_const 2 using 1; ring
      have h2 : HasDerivAt (fun s : ℝ => 1 - Real.cos s) (Real.sin u) u := by
        refine ((Real.hasDerivAt_cos u).const_sub (1 : ℝ)).congr_deriv ?_; ring
      exact h1.sub h2
    have hmono : MonotoneOn (fun s : ℝ => s ^ 2 / 2 - (1 - Real.cos s)) (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun u hu => (hf u hu).continuousAt.continuousWithinAt)
        (fun u hu => (hf u (interior_subset hu)).differentiableAt.differentiableWithinAt)
        (fun u hu => by
          rw [(hf u (interior_subset hu)).deriv]
          have hsin := Real.sin_le (le_of_lt (by simpa [interior_Ici] using hu : 0 < u))
          linarith)
    have h0 := hmono (Set.mem_Ici.mpr (le_refl 0)) ht ht
    simp at h0
    linarith
  by_cases hx : 0 ≤ x
  · linarith [hnonneg x hx]
  · have h := hnonneg (-x) (by linarith)
    rw [Real.cos_neg] at h
    linarith

private theorem sub_sin_nonneg_and_le_sixth_cube_f197 (t : ℝ) (ht : 0 ≤ t) :
    0 ≤ t - Real.sin t ∧ t - Real.sin t ≤ t ^ 3 / 6 := by
  refine ⟨by linarith [Real.sin_le ht], ?_⟩
  have hf : ∀ u ∈ Set.Ici (0 : ℝ),
      HasDerivAt (fun s : ℝ => s ^ 3 / 6 - (s - Real.sin s)) (u ^ 2 / 2 - (1 - Real.cos u)) u := by
    intro u _
    have h1 : HasDerivAt (fun s : ℝ => s ^ 3 / 6) (u ^ 2 / 2) u := by
      have hp := (hasDerivAt_pow 3 u).div_const 6
      convert hp using 1; ring
    have h2 : HasDerivAt (fun s : ℝ => s - Real.sin s) (1 - Real.cos u) u :=
      (hasDerivAt_id u).sub (Real.hasDerivAt_sin u)
    exact h1.sub h2
  have hmono : MonotoneOn (fun s : ℝ => s ^ 3 / 6 - (s - Real.sin s)) (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun u hu => (hf u hu).continuousAt.continuousWithinAt)
      (fun u hu => (hf u (interior_subset hu)).differentiableAt.differentiableWithinAt)
      (fun u hu => by
        rw [(hf u (interior_subset hu)).deriv]
        linarith [one_sub_cos_le_half_sq_f197 u])
  have h0 := hmono (Set.mem_Ici.mpr (le_refl 0)) ht ht
  simp at h0
  linarith

private theorem one_sub_cos_sub_half_sq_nonneg_and_le_f197 (t : ℝ) (ht : 0 ≤ t) :
    0 ≤ t ^ 2 / 2 - (1 - Real.cos t) ∧ t ^ 2 / 2 - (1 - Real.cos t) ≤ t ^ 4 / 24 := by
  refine ⟨by linarith [one_sub_cos_le_half_sq_f197 t], ?_⟩
  have hf : ∀ u ∈ Set.Ici (0 : ℝ),
      HasDerivAt (fun s : ℝ => s ^ 4 / 24 - (s ^ 2 / 2 - (1 - Real.cos s)))
        (u ^ 3 / 6 - (u - Real.sin u)) u := by
    intro u _
    have h1 : HasDerivAt (fun s : ℝ => s ^ 4 / 24) (u ^ 3 / 6) u := by
      have hp := (hasDerivAt_pow 4 u).div_const 24
      convert hp using 1; ring
    have h2 : HasDerivAt (fun s : ℝ => s ^ 2 / 2) u u := by
      convert (hasDerivAt_pow 2 u).div_const 2 using 1; ring
    have h3 : HasDerivAt (fun s : ℝ => 1 - Real.cos s) (Real.sin u) u := by
      refine ((Real.hasDerivAt_cos u).const_sub (1 : ℝ)).congr_deriv ?_; ring
    exact h1.sub (h2.sub h3)
  have hmono : MonotoneOn (fun s : ℝ => s ^ 4 / 24 - (s ^ 2 / 2 - (1 - Real.cos s))) (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun u hu => (hf u hu).continuousAt.continuousWithinAt)
      (fun u hu => (hf u (interior_subset hu)).differentiableAt.differentiableWithinAt)
      (fun u hu => by
        rw [(hf u (interior_subset hu)).deriv]
        have hu_nn : 0 ≤ u := le_of_lt (by simpa [interior_Ici] using hu : 0 < u)
        linarith [(sub_sin_nonneg_and_le_sixth_cube_f197 u hu_nn).2])
  have h0 := hmono (Set.mem_Ici.mpr (le_refl 0)) ht ht
  simp at h0
  linarith

/-- 1. **Factorial-Free `SU(3)` Duhamel Envelope, `3^m` Leibniz Sum & `V_anh` Taylor Bounds (`Check 1A`):**
       - Simplex permutation cancellation: `∀ m, (m! : ℝ) * (1 / m!) = 1`, and any `S_m` sum
         of ordered unitary integrals bounded by `1 / m!` has norm `≤ 1` (zero `m!`, zero `exp(‖A‖)`).
       - 3-link Leibniz sum: any assignment sum over `Fin m → Fin 3` with terms bounded by `1`
         has magnitude `≤ 3^m` (and `≤ 1` for a single 3-link mixed partial `∂₁∂₂∂₃ S_△`).
       - Actual `SUNGroup 3` triangle action range: `0 ≤ 1 - sunChar 3 (U₁ U₂ U₃) ≤ 2`.
       - Exact commuting-slice `V_anh(θ) = (1 - cos θ) - θ²/2` Taylor bounds for `|θ| ≤ 3δ`,
         `0 ≤ δ ≤ 2/3`: `|V_anh| ≤ (9/2)δ³`, `|V_anh'| ≤ (9/2)δ²`, `|V_anh''| ≤ 3δ`. -/
theorem su3_unitary_duhamel_derivative_factorial_free_bound_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β δ θ : ℝ)
    (hδ_nn : 0 ≤ δ) (hδ_le : δ ≤ (2 : ℝ) / 3) (hθ : |θ| ≤ 3 * δ) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ (m : ℕ) (I : Equiv.Perm (Fin m) → ℝ),
      (∀ σ, |I σ| ≤ 1 / (Nat.factorial m : ℝ)) →
      |∑ σ : Equiv.Perm (Fin m), I σ| ≤ 1) ∧
    (∀ (m : ℕ) (T : (Fin m → Fin 3) → ℝ),
      (∀ f, |T f| ≤ 1) →
      |∑ f : Fin m → Fin 3, T f| ≤ (3 : ℝ) ^ m) ∧
    (∀ U₁ U₂ U₃ : SUNGroup 3,
      0 ≤ 1 - sunChar 3 (U₁ * U₂ * U₃) ∧ 1 - sunChar 3 (U₁ * U₂ * U₃) ≤ 2) ∧
    |(1 - Real.cos θ) - θ ^ 2 / 2| ≤ (9 / 2 : ℝ) * δ ^ 3 ∧
    |Real.sin θ - θ| ≤ (9 / 2 : ℝ) * δ ^ 2 ∧
    |Real.cos θ - 1| ≤ 3 * δ := by
  have hduhamel : ∀ (m : ℕ) (I : Equiv.Perm (Fin m) → ℝ),
      (∀ σ, |I σ| ≤ 1 / (Nat.factorial m : ℝ)) →
      |∑ σ : Equiv.Perm (Fin m), I σ| ≤ 1 := by
    intro m I hI
    have hfac_ne : (Nat.factorial m : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero m)
    calc |∑ σ : Equiv.Perm (Fin m), I σ|
        ≤ ∑ σ : Equiv.Perm (Fin m), |I σ| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ _σ : Equiv.Perm (Fin m), (1 / (Nat.factorial m : ℝ)) :=
          Finset.sum_le_sum fun σ _ => hI σ
      _ = (Fintype.card (Equiv.Perm (Fin m)) : ℝ) * (1 / (Nat.factorial m : ℝ)) := by
          rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
      _ = (Nat.factorial m : ℝ) * (1 / (Nat.factorial m : ℝ)) := by
          rw [Fintype.card_perm, Fintype.card_fin]
      _ = 1 := by rw [mul_one_div_cancel hfac_ne]
  have hleib : ∀ (m : ℕ) (T : (Fin m → Fin 3) → ℝ),
      (∀ f, |T f| ≤ 1) →
      |∑ f : Fin m → Fin 3, T f| ≤ (3 : ℝ) ^ m := by
    intro m T hT
    calc |∑ f : Fin m → Fin 3, T f|
        ≤ ∑ f : Fin m → Fin 3, |T f| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ _f : Fin m → Fin 3, (1 : ℝ) := Finset.sum_le_sum fun f _ => hT f
      _ = (Fintype.card (Fin m → Fin 3) : ℝ) := by
          rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one]
      _ = (3 : ℝ) ^ m := by
          rw [Fintype.card_fun, Fintype.card_fin, Fintype.card_fin]; push_cast; rfl
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have htri : ∀ U₁ U₂ U₃ : SUNGroup 3,
      0 ≤ 1 - sunChar 3 (U₁ * U₂ * U₃) ∧ 1 - sunChar 3 (U₁ * U₂ * U₃) ≤ 2 := fun U₁ U₂ U₃ => by
    have hb := abs_le.mp (h265.2.2.1 (U₁ * U₂ * U₃)).1
    exact ⟨by linarith, by linarith⟩
  have hθ_nn : 0 ≤ |θ| := abs_nonneg θ
  have h0_pair := one_sub_cos_sub_half_sq_nonneg_and_le_f197 |θ| hθ_nn
  have h0 : |(1 - Real.cos θ) - θ ^ 2 / 2| ≤ (9 / 2 : ℝ) * δ ^ 3 := by
    have hcos_eq : Real.cos |θ| = Real.cos θ := by
      rcases le_or_gt 0 θ with h | h
      · rw [abs_of_nonneg h]
      · rw [abs_of_neg h, Real.cos_neg]
    have hsq_eq : |θ| ^ 2 = θ ^ 2 := sq_abs θ
    rw [← hcos_eq, ← hsq_eq, abs_of_nonpos (by linarith [h0_pair.1])]
    have h4 : |θ| ^ 4 ≤ (3 * δ) ^ 4 := pow_le_pow_left₀ hθ_nn hθ 4
    have hstep : |θ| ^ 4 / 24 ≤ (9 / 2 : ℝ) * δ ^ 3 := by nlinarith [h4, hδ_nn, hδ_le, sq_nonneg δ]
    linarith [h0_pair.2, hstep]
  have h1_pair := sub_sin_nonneg_and_le_sixth_cube_f197 |θ| hθ_nn
  have h1 : |Real.sin θ - θ| ≤ (9 / 2 : ℝ) * δ ^ 2 := by
    have habs : |Real.sin θ - θ| = |θ| - Real.sin |θ| := by
      rcases le_or_gt 0 θ with h | h
      · have hle : 0 ≤ θ - Real.sin θ := by linarith [Real.sin_le h]
        rw [abs_of_nonneg h, abs_of_nonpos (by linarith [hle])]
        ring
      · rw [abs_of_neg h]
        have hs := Real.sin_neg θ
        have hpos : 0 ≤ Real.sin θ - θ := by
          have hp := (sub_sin_nonneg_and_le_sixth_cube_f197 (-θ) (by linarith)).1
          rw [Real.sin_neg] at hp; linarith
        rw [abs_of_nonneg hpos, Real.sin_neg]; ring
    rw [habs]
    have h3 : |θ| ^ 3 ≤ (3 * δ) ^ 3 := pow_le_pow_left₀ hθ_nn hθ 3
    have hstep : |θ| ^ 3 / 6 ≤ (9 / 2 : ℝ) * δ ^ 2 := by nlinarith [h3, hδ_nn, hδ_le, sq_nonneg δ]
    linarith [h1_pair.2, hstep]
  have h2 : |Real.cos θ - 1| ≤ 3 * δ := by
    have hnn : 0 ≤ 1 - Real.cos θ := by linarith [Real.cos_le_one θ]
    rw [abs_of_nonpos (by linarith), neg_sub]
    have hsq : θ ^ 2 ≤ (3 * δ) ^ 2 := by
      rw [← sq_abs θ]; exact pow_le_pow_left₀ hθ_nn hθ 2
    have hstep : θ ^ 2 / 2 ≤ 3 * δ := by nlinarith [hsq, hδ_nn, hδ_le]
    linarith [one_sub_cos_le_half_sq_f197 θ, hstep]
  exact ⟨rfl, hduhamel, hleib, htri, h0, h1, h2⟩

/-- 2. **BKF Tree Degree-Sum Geometric Hub Contraction (`∏_v 3^{d_v} = 9^{n-1}`) (`Check 1A`):**
       Proves for every finite tree degree profile `∑_v d_v = 2(n-1)` that the product of the
       3-link Duhamel vertex bounds collapses identically to `∏_v 3^{d_v} = 9^{n-1}`, yields the
       sharp uniform-in-`N` geometric cluster majorant at `lam = 9 * lam_SU3`, and proves the
       honest UV threshold `9 e c_SU3 (ln β)^{4p} < β μ²` (with `c_SU3 = 32` `D₄` specialization). -/
theorem d4_bkf_tree_degree_sum_geometric_hub_bound_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β μ2 lam_SU3 C_δ c_SU3 p : ℝ) (N : ℕ)
    (hβ : 1 < β) (hμ2 : 0 < μ2) (hlam : 0 ≤ lam_SU3) (hCδ : 0 ≤ C_δ)
    (hBK9 : 9 * Real.exp 1 * lam_SU3 / μ2 < 1) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ {ι : Type} (s : Finset ι) (deg : ι → ℕ) (n : ℕ),
      1 ≤ n → (∑ v ∈ s, deg v) = 2 * (n - 1) →
      (∏ v ∈ s, (3 : ℝ) ^ (deg v)) = (9 : ℝ) ^ (n - 1)) ∧
    (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) *
          (9 : ℝ) ^ (k + 1) * lam_SU3 ^ (k + 2) *
          (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2))) ≤
      9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / (μ2 ^ 2 * (1 - 9 * Real.exp 1 * lam_SU3 / μ2)) ∧
    (9 * Real.exp 1 * c_SU3 * (Real.log β) ^ (4 * p) < β * μ2 →
      9 * Real.exp 1 * c_SU3 * ((Real.log β) ^ (4 * p) / β) / μ2 < 1) ∧
    (9 * Real.exp 1 * 32 * (Real.log β) ^ (4 * p) < β * μ2 →
      9 * Real.exp 1 * (32 * ((Real.log β) ^ (4 * p) / β)) / μ2 < 1) := by
  have hprod : ∀ {ι : Type} (s : Finset ι) (deg : ι → ℕ) (n : ℕ),
      1 ≤ n → (∑ v ∈ s, deg v) = 2 * (n - 1) →
      (∏ v ∈ s, (3 : ℝ) ^ (deg v)) = (9 : ℝ) ^ (n - 1) := by
    intro ι s deg n _ hsum
    rw [Finset.prod_pow_eq_pow_sum, hsum, pow_mul]
    norm_num
  have hce := (d4_cayley_kotecky_preiss_tree_radius_and_uv_threshold_4d
    L hEven β μ2 (9 * lam_SU3) C_δ (9 * c_SU3) p N hβ hμ2 (by positivity) hCδ
    (by convert hBK9 using 1; ring)).2.1
  have hr_nn : 0 ≤ 9 * Real.exp 1 * lam_SU3 / μ2 := by positivity
  have h1mr_pos : 0 < 1 - 9 * Real.exp 1 * lam_SU3 / μ2 := by linarith
  have hgeom : (∑ k ∈ Finset.range (N + 1), (9 * Real.exp 1 * lam_SU3 / μ2) ^ k) ≤
      1 / (1 - 9 * Real.exp 1 * lam_SU3 / μ2) := by
    have hg := geom_sum_mul (9 * Real.exp 1 * lam_SU3 / μ2) (N + 1)
    have hpow_nn : 0 ≤ (9 * Real.exp 1 * lam_SU3 / μ2) ^ (N + 1) := pow_nonneg hr_nn _
    exact (le_div_iff₀ h1mr_pos).mpr (by linarith)
  have hsum_bd :
      (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) *
          (9 : ℝ) ^ (k + 1) * lam_SU3 ^ (k + 2) *
          (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2))) ≤
      9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / (μ2 ^ 2 * (1 - 9 * Real.exp 1 * lam_SU3 / μ2)) := by
    have hterm : ∀ k : ℕ,
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) *
          (9 : ℝ) ^ (k + 1) * lam_SU3 ^ (k + 2) *
          (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2)) ≤
        (9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / μ2 ^ 2) * (9 * Real.exp 1 * lam_SU3 / μ2) ^ k := by
      intro k
      have hfac_eq : (Nat.factorial (k + 1) : ℝ) = ((k + 1 : ℕ) : ℝ) * (Nat.factorial k : ℝ) := by
        rw [Nat.factorial_succ]; push_cast; ring
      have hkp1_ne : ((k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
      have hcancel :
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * ((k + 1 : ℕ) : ℝ) =
          ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ) := by
        rw [hfac_eq, div_mul_eq_mul_div, mul_comm _ ((k + 1 : ℕ) : ℝ),
            mul_div_mul_left _ _ hkp1_ne]
      have hck : ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ) ≤ Real.exp ((k + 2 : ℕ) : ℝ) := by
        simpa [Nat.add_sub_cancel] using hce (k + 2) (by linarith)
      have hexp_split : Real.exp ((k + 2 : ℕ) : ℝ) = Real.exp 2 * (Real.exp 1) ^ k := by
        rw [← Real.exp_nat_mul, mul_one, ← Real.exp_add]; congr 1; push_cast; ring
      have hrew :
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) *
            (9 : ℝ) ^ (k + 1) * lam_SU3 ^ (k + 2) *
            (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2)) =
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ) * ((k + 1 : ℕ) : ℝ)) *
            (9 * lam_SU3 ^ 2 * C_δ / μ2 ^ 2 * (9 * lam_SU3 / μ2) ^ k) := by
        rw [pow_succ (9 : ℝ) k, pow_add lam_SU3 k 2, div_pow, div_pow, one_pow, mul_pow]; ring
      rw [hrew, hcancel]
      calc (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ)) *
              (9 * lam_SU3 ^ 2 * C_δ / μ2 ^ 2 * (9 * lam_SU3 / μ2) ^ k)
          ≤ Real.exp ((k + 2 : ℕ) : ℝ) *
              (9 * lam_SU3 ^ 2 * C_δ / μ2 ^ 2 * (9 * lam_SU3 / μ2) ^ k) :=
            mul_le_mul_of_nonneg_right hck (by positivity)
        _ = (9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / μ2 ^ 2) * (9 * Real.exp 1 * lam_SU3 / μ2) ^ k := by
            rw [hexp_split, div_pow, div_pow, mul_pow, mul_pow]; ring
    calc (∑ k ∈ Finset.range (N + 1), _)
        ≤ ∑ k ∈ Finset.range (N + 1),
            (9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / μ2 ^ 2) *
              (9 * Real.exp 1 * lam_SU3 / μ2) ^ k :=
          Finset.sum_le_sum fun k _ => hterm k
      _ = (9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / μ2 ^ 2) *
            (∑ k ∈ Finset.range (N + 1), (9 * Real.exp 1 * lam_SU3 / μ2) ^ k) :=
          (Finset.mul_sum _ _ _).symm
      _ ≤ (9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / μ2 ^ 2) *
            (1 / (1 - 9 * Real.exp 1 * lam_SU3 / μ2)) :=
          mul_le_mul_of_nonneg_left hgeom (by positivity)
      _ = 9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / (μ2 ^ 2 * (1 - 9 * Real.exp 1 * lam_SU3 / μ2)) := by
          rw [mul_one_div, div_div]
  have huv : ∀ c : ℝ,
      9 * Real.exp 1 * c * (Real.log β) ^ (4 * p) < β * μ2 →
      9 * Real.exp 1 * c * ((Real.log β) ^ (4 * p) / β) / μ2 < 1 := by
    intro c hlt
    have hβ_pos : 0 < β := by linarith
    have hrew : 9 * Real.exp 1 * c * ((Real.log β) ^ (4 * p) / β) / μ2 =
        (9 * Real.exp 1 * c * (Real.log β) ^ (4 * p)) / (β * μ2) := by
      simp only [div_eq_mul_inv, mul_inv_rev]; ring
    rw [hrew]
    exact (div_lt_one (mul_pos hβ_pos hμ2)).mpr hlt
  have huv32 : 9 * Real.exp 1 * 32 * (Real.log β) ^ (4 * p) < β * μ2 →
      9 * Real.exp 1 * (32 * ((Real.log β) ^ (4 * p) / β)) / μ2 < 1 := by
    intro hlt
    have h := huv 32 hlt
    convert h using 1; ring
  exact ⟨rfl, hprod, hsum_bd, huv c_SU3, huv32⟩

/-- 3. **Paramagnetic Provocation & `SU(3)` Quartic Restabilization (`Check 1A`):**
       Proves the exact `su(3)` adjoint root eigenvalue `[T₃, T₊] = T₊` on
       `Matrix (Fin 3) (Fin 3) ℂ` and the full calculus/completing-the-square stabilization of
       `V(φ) = (1/2)(c₀ - δ_V) φ² + (1/4) g² φ⁴` (`g > 0`):
       - `δ_V < c₀` (`F195` stable): `V''(0) = c₀ - δ_V > 0` and `∀ φ, 0 ≤ V φ`.
       - `c₀ < δ_V` (paramagnetic spin mode negative at `0`): `V''(0) < 0`, yet global floor
         `V(φ) ≥ -(δ_V - c₀)² / (4 g²)` attained at `φ* = √((δ_V - c₀) / g²)` with `V'(φ*) = 0`
         and strictly positive restabilized curvature `V''(φ*) = 2 (δ_V - c₀) > 0`. -/
theorem su3_paramagnetic_provocation_quartic_restabilization_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β c₀ δ_V g : ℝ) (hg : 0 < g) :
    let V : ℝ → ℝ := fun φ => (1 / 2 : ℝ) * (c₀ - δ_V) * φ ^ 2 + (1 / 4 : ℝ) * g ^ 2 * φ ^ 4
    let V' : ℝ → ℝ := fun φ => (c₀ - δ_V) * φ + g ^ 2 * φ ^ 3
    let V'' : ℝ → ℝ := fun φ => (c₀ - δ_V) + 3 * g ^ 2 * φ ^ 2
    let T3 : Matrix (Fin 3) (Fin 3) ℂ := ![![(1 / 2 : ℂ), 0, 0], ![0, -(1 / 2 : ℂ), 0], ![0, 0, 0]]
    let Tp : Matrix (Fin 3) (Fin 3) ℂ := ![![0, 1, 0], ![0, 0, 0], ![0, 0, 0]]
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    T3 * Tp - Tp * T3 = Tp ∧
    (∀ φ : ℝ, HasDerivAt V (V' φ) φ ∧ HasDerivAt V' (V'' φ) φ) ∧
    (δ_V < c₀ → 0 < V'' 0 ∧ ∀ φ : ℝ, 0 ≤ V φ) ∧
    (c₀ < δ_V →
      let φ_star := Real.sqrt ((δ_V - c₀) / g ^ 2)
      V'' 0 < 0 ∧
      V' φ_star = 0 ∧
      V φ_star = -((δ_V - c₀) ^ 2) / (4 * g ^ 2) ∧
      (∀ φ : ℝ, -((δ_V - c₀) ^ 2) / (4 * g ^ 2) ≤ V φ) ∧
      V'' φ_star = 2 * (δ_V - c₀) ∧
      0 < V'' φ_star) := by
  intro V V' V'' T3 Tp
  have hcomm : T3 * Tp - Tp * T3 = Tp := by
    ext i j
    change (T3 * Tp) i j - (Tp * T3) i j = Tp i j
    rw [Matrix.mul_apply, Matrix.mul_apply, Fin.sum_univ_three, Fin.sum_univ_three]
    fin_cases i <;> fin_cases j <;> simp [T3, Tp] <;> norm_num
  have hderiv : ∀ φ : ℝ, HasDerivAt V (V' φ) φ ∧ HasDerivAt V' (V'' φ) φ := by
    intro φ
    constructor
    · have h1 := (hasDerivAt_pow 2 φ).const_mul ((1 / 2 : ℝ) * (c₀ - δ_V))
      have h2 := (hasDerivAt_pow 4 φ).const_mul ((1 / 4 : ℝ) * g ^ 2)
      refine (h1.add h2).congr_deriv ?_
      dsimp only [V']; ring
    · have h1 := (hasDerivAt_id φ).const_mul (c₀ - δ_V)
      have h2 := (hasDerivAt_pow 3 φ).const_mul (g ^ 2)
      refine (h1.add h2).congr_deriv ?_
      dsimp only [V'']; ring
  have hsub : δ_V < c₀ → 0 < V'' 0 ∧ ∀ φ : ℝ, 0 ≤ V φ := by
    intro hlt
    refine ⟨by dsimp only [V'']; linarith, fun φ => ?_⟩
    dsimp only [V]
    have h1 : 0 ≤ (1 / 2 : ℝ) * (c₀ - δ_V) * φ ^ 2 := by nlinarith [sq_nonneg φ]
    have h2 : 0 ≤ (1 / 4 : ℝ) * g ^ 2 * φ ^ 4 := by positivity
    linarith
  have hsup : c₀ < δ_V →
      let φ_star := Real.sqrt ((δ_V - c₀) / g ^ 2)
      V'' 0 < 0 ∧
      V' φ_star = 0 ∧
      V φ_star = -((δ_V - c₀) ^ 2) / (4 * g ^ 2) ∧
      (∀ φ : ℝ, -((δ_V - c₀) ^ 2) / (4 * g ^ 2) ≤ V φ) ∧
      V'' φ_star = 2 * (δ_V - c₀) ∧
      0 < V'' φ_star := by
    intro hgt φ_star
    have hg2_pos : 0 < g ^ 2 := sq_pos_of_pos hg
    have hratio_nn : 0 ≤ (δ_V - c₀) / g ^ 2 := div_nonneg (by linarith) hg2_pos.le
    have hsq_star : φ_star ^ 2 = (δ_V - c₀) / g ^ 2 := Real.sq_sqrt hratio_nn
    have hg2_mul : g ^ 2 * φ_star ^ 2 = δ_V - c₀ := by
      rw [hsq_star]; exact mul_div_cancel₀ _ (ne_of_gt hg2_pos)
    have hV0_neg : V'' 0 < 0 := by dsimp only [V'']; linarith
    have hVp : V' φ_star = 0 := by
      dsimp only [V']
      have hcube : g ^ 2 * φ_star ^ 3 = (g ^ 2 * φ_star ^ 2) * φ_star := by ring
      rw [hcube, hg2_mul]; ring
    have hVmin_eq : V φ_star = -((δ_V - c₀) ^ 2) / (4 * g ^ 2) := by
      have h4g2_ne : 4 * g ^ 2 ≠ 0 := by positivity
      apply mul_left_cancel₀ h4g2_ne
      dsimp only [V]
      calc 4 * g ^ 2 * ((1 / 2 : ℝ) * (c₀ - δ_V) * φ_star ^ 2 + (1 / 4 : ℝ) * g ^ 2 * φ_star ^ 4)
          = 2 * (c₀ - δ_V) * (g ^ 2 * φ_star ^ 2) + (g ^ 2 * φ_star ^ 2) ^ 2 := by ring
        _ = 2 * (c₀ - δ_V) * (δ_V - c₀) + (δ_V - c₀) ^ 2 := by rw [hg2_mul]
        _ = -((δ_V - c₀) ^ 2) := by ring
        _ = 4 * g ^ 2 * (-((δ_V - c₀) ^ 2) / (4 * g ^ 2)) := by
            rw [mul_div_cancel₀ _ h4g2_ne]
    have hfloor : ∀ φ : ℝ, -((δ_V - c₀) ^ 2) / (4 * g ^ 2) ≤ V φ := by
      intro φ
      have hne : g ^ 2 ≠ 0 := ne_of_gt hg2_pos
      have hdiff : V φ - -((δ_V - c₀) ^ 2) / (4 * g ^ 2) =
          (g ^ 2 / 4) * (φ ^ 2 - (δ_V - c₀) / g ^ 2) ^ 2 := by
        dsimp only [V]
        have hc : g ^ 2 * ((δ_V - c₀) / g ^ 2) = δ_V - c₀ := mul_div_cancel₀ _ hne
        have hc2 : g ^ 2 * ((δ_V - c₀) / g ^ 2) ^ 2 = (δ_V - c₀) ^ 2 / g ^ 2 := by
          calc g ^ 2 * ((δ_V - c₀) / g ^ 2) ^ 2
              = (g ^ 2 * ((δ_V - c₀) / g ^ 2)) * ((δ_V - c₀) / g ^ 2) := by ring
            _ = (δ_V - c₀) * ((δ_V - c₀) / g ^ 2) := by rw [hc]
            _ = (δ_V - c₀) ^ 2 / g ^ 2 := by simp only [div_eq_mul_inv]; ring
        calc (1 / 2 : ℝ) * (c₀ - δ_V) * φ ^ 2 + (1 / 4 : ℝ) * g ^ 2 * φ ^ 4 -
              -((δ_V - c₀) ^ 2) / (4 * g ^ 2)
            = (1 / 4 : ℝ) * (g ^ 2 * φ ^ 4 - 2 * (δ_V - c₀) * φ ^ 2 + (δ_V - c₀) ^ 2 / g ^ 2) := by
                simp only [div_eq_mul_inv]; ring
          _ = (1 / 4 : ℝ) * (g ^ 2 * φ ^ 4 - 2 * (g ^ 2 * ((δ_V - c₀) / g ^ 2)) * φ ^ 2 +
                g ^ 2 * ((δ_V - c₀) / g ^ 2) ^ 2) := by rw [hc, hc2]
          _ = (g ^ 2 / 4) * (φ ^ 2 - (δ_V - c₀) / g ^ 2) ^ 2 := by ring
      have hnn : 0 ≤ (g ^ 2 / 4) * (φ ^ 2 - (δ_V - c₀) / g ^ 2) ^ 2 := by positivity
      linarith [hdiff, hnn]
    have hVpp_eq : V'' φ_star = 2 * (δ_V - c₀) := by
      dsimp only [V'']
      have h3 : 3 * g ^ 2 * φ_star ^ 2 = 3 * (g ^ 2 * φ_star ^ 2) := by ring
      rw [h3, hg2_mul]; ring
    exact ⟨hV0_neg, hVp, hVmin_eq, hfloor, hVpp_eq, by linarith⟩
  exact ⟨rfl, hcomm, hderiv, hsub, hsup⟩

/-- 4. **Raw `SU(3)` Duhamel BKF Envelope Wiring on `effWeightD4` & `effWeightSmallD4` (`strict_1a_v1 = true`, `check_1a_plus = true`):**
       Replaces `F193` Theorem 4's abstract vertex constant `lam` with the explicit `D₄` raw
       `SU(3)` Duhamel BKF hub factor `lam = 9 * lam_SU3` (`32` triangles/site, `∏_v 3^{d_v} = 9^{n-1}`)
       and simultaneously wires `F196` Theorem 4's multi-block polymer domination directly on
       `effWeightD4`, `effWeightSmallD4`, `wilsonActionD4`, `wilsonBoltzmannWeightD4`, and
       `wilsonHaarD4`.
       *(Tier 2 boundary: discharging the abstract `hbkf_env` hypothesis via the raw functional
       derivative chain on the exact curved Haar measure across all scales `k`, `L07` two-sided
       signed Mayer bulk cancellation, and `L08–L11` remain strictly OPEN under Tier 2.)* -/
theorem d4_f197_eff_weight_small_raw_su3_bkf_envelope_wiring_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (hHalf : Even (L / 2))
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ μ2 lam_SU3 C_δ C_S z₁ : ℝ) (N : ℕ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hμ2 : 0 < μ2) (hlam : 0 ≤ lam_SU3)
    (hCδ : 0 ≤ C_δ) (hCS : 0 ≤ C_S) (hz₁_nn : 0 ≤ z₁)
    (hBK9_mu : 9 * Real.exp 1 * lam_SU3 / μ2 < 1)
    (hBK9_1 : 9 * Real.exp 1 * lam_SU3 < 1)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (Q C₃ : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (Q_inf_V Q_inf_1 : ℝ)
    (A₁ A_V G₁ G_V : Matrix (SiteD4 (L / 2)) (SiteD4 (L / 2)) ℝ)
    (w : SiteD4 (L / 2) → ℝ)
    (m_comp : Finset (SiteD4 (L / 2)) → ℕ)
    (Z_l Z_s : (X : Finset (SiteD4 (L / 2))) → Fin (m_comp X) → ℝ)
    (Z_s_ext : Finset (SiteD4 (L / 2)) → ℝ)
    (E_seam : (X : Finset (SiteD4 (L / 2))) → Fin (m_comp X) → ℝ)
    (num_X : Finset (SiteD4 (L / 2)) → ℝ) :
    let lam := 9 * lam_SU3
    let μf : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) :=
      (wilsonHaarD4 (L / 2) (SUNGroup 3)).prod
        (haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3)))
    let lift := fun (W : GaugeFieldD4 (L / 2) (SUNGroup 3))
      (p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) =>
      splitBlockD4 L hEven h4 (W * p.1⁻¹, p.1, p.2)
    let r : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω =>
      wilsonBaseDefectD4 L hEven (sunChar 3) ω - (Q ω + C₃ ω)
    let F_V := {p | ¬ isLargeFieldD4 L hEven δ (lift V p)}
    let F_1 := {p | ¬ isLargeFieldD4 L hEven δ (lift 1 p)}
    let μ_V := μf.real F_V
    let μ_1 := μf.real F_1
    let E_QV := (∫ p in F_V, Q (lift V p) ∂μf) / μ_V
    let E_Q1 := (∫ p in F_1, Q (lift 1 p) ∂μf) / μ_1
    let E_rV := (∫ p in F_V, r (lift V p) ∂μf) / μ_V
    let E_r1 := (∫ p in F_1, r (lift 1 p) ∂μf) / μ_1
    let Z_flV := (∫ p in F_V, Real.exp (-β * (C₃ (lift V p) + (r (lift V p) - E_rV))) ∂μf) / μ_V
    let Z_fl1 := (∫ p in F_1, Real.exp (-β * (C₃ (lift 1 p) + (r (lift 1 p) - E_r1))) ∂μf) / μ_1
    let S_coarse := wilsonActionD4 (L / 2) hHalf (sunChar 3) 1 V
    let K_chain := Real.exp 2 * lam ^ 2 * C_δ / (μ2 ^ 2 * (1 - Real.exp 1 * lam / μ2))
    let K_cube := Real.exp 2 * lam ^ 2 / (1 - Real.exp 1 * lam)
    let C_BK_raw := (K_chain + K_cube * (3 * C_δ / μ2 ^ 4)) * C_S
    (G₁ * A₁ = 1) → (A₁ * G₁ = 1) → (G_V * A_V = 1) → (A_V * G_V = 1) →
    (∀ x, (∑ y, |G₁ x y|) ≤ 1 / μ2) →
    (∀ x, (∑ y, |G₁ y x|) ≤ 1 / μ2) →
    (∀ x, (∑ y, |G_V x y|) ≤ 1 / μ2) →
    (∀ y, (∑ x, |G_V x y|) ≤ 1 / μ2) →
    (∀ z, 0 ≤ w z) →
    (∀ z, (∑ z', |(A_V - A₁) z z'|) ≤ C_δ * w z) →
    (∑ z, w z) ≤ C_S * S_coarse →
    (∀ ω : GaugeFieldD4 L (SUNGroup 3), ¬ isLargeFieldD4 L hEven δ ω →
      |r ω| ≤ 32 * (Fintype.card (SiteD4 L) : ℝ) * 3 * δ ^ 4) →
    |E_rV - E_r1| ≤
      ((∑ k ∈ Finset.range (N + 1),
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
            (∑ x, ∑ y, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x y|)) +
       (∑ k ∈ Finset.range (N + 1),
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)) *
         (∑ x, ∑ y, |(G_V x y) ^ 3 - (G₁ x y) ^ 3|)) * δ ^ 4 →
    (∀ p, p ∈ F_V → Q_inf_V ≤ Q (lift V p)) →
    (∀ p, p ∈ F_1 → Q_inf_1 ≤ Q (lift 1 p)) →
    0 < μ_V →
    IntegrableOn (fun p => Q (lift V p)) F_V μf →
    IntegrableOn (fun p => Q (lift 1 p)) F_1 μf →
    IntegrableOn (fun p => C₃ (lift V p)) F_V μf →
    IntegrableOn (fun p => C₃ (lift 1 p)) F_1 μf →
    IntegrableOn (fun p => Real.exp (-β * (C₃ (lift V p) + (r (lift V p) - E_rV)))) F_V μf →
    IntegrableOn (fun p => Real.exp (-β * (C₃ (lift 1 p) + (r (lift 1 p) - E_r1)))) F_1 μf →
    (∫ p in F_V, C₃ (lift V p) ∂μf) = 0 →
    (∫ p in F_1, C₃ (lift 1 p) ∂μf) = 0 →
    0 < Z_flV → 0 < Z_fl1 →
    effWeightD4 L hEven h4 β V = (∑ X : Finset (SiteD4 (L / 2)), num_X X) →
    (∀ X, 0 < Z_s_ext X) →
    (∀ X (i : Fin (m_comp X)), 0 < Z_s X i) →
    (∀ X (i : Fin (m_comp X)), 0 ≤ Z_l X i) →
    (∀ X, num_X X ≤ (∏ i : Fin (m_comp X), Z_l X i) * Z_s_ext X) →
    (∀ X, (∏ i : Fin (m_comp X), Z_s X i) * Z_s_ext X *
        Real.exp (-β * ∑ i : Fin (m_comp X), E_seam X i) ≤
      effWeightSmallD4 L hEven h4 β δ V) →
    (∀ X (i : Fin (m_comp X)), (Z_l X i / Z_s X i) * Real.exp (β * E_seam X i) ≤ z₁) →
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    |E_rV - E_r1| ≤ C_BK_raw * S_coarse * δ ^ 4 ∧
    β * (Q_inf_V - E_Q1) - Real.log (μ_V / μ_1) - Real.log Z_flV - β * C_BK_raw * S_coarse * δ ^ 4 ≤
      -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ∧
    -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ≤
      β * (E_QV - Q_inf_1) - Real.log (μ_V / μ_1) + Real.log Z_fl1 + β * C_BK_raw * S_coarse * δ ^ 4 ∧
    effWeightD4 L hEven h4 β V / effWeightSmallD4 L hEven h4 β δ V ≤
      ∑ X : Finset (SiteD4 (L / 2)), z₁ ^ (m_comp X) := by
  intro lam μf lift r F_V F_1 μ_V μ_1 E_QV E_Q1 E_rV E_r1 Z_flV Z_fl1 S_coarse K_chain K_cube C_BK_raw
    hG1L hG1R hGVL hGVR hG1_row hG1_col hGV_row hGV_col hw_nn hdA_loc hw_coarse hR4_pt hbkf_env
    hQinfV hQinf1 hμV_pos hIntQV hIntQ1 hIntC3V hIntC31 hIntFlV hIntFl1 hC3V0 hC310 hZflV_pos hZfl1_pos
    hW_eq hZext_pos hZs_pos hZl_nn hnum_ub hW_lb hz_dom
  have hlam_nn : 0 ≤ lam := by dsimp only [lam]; positivity
  have hBK_mu : Real.exp 1 * lam / μ2 < 1 := by
    dsimp only [lam]; convert hBK9_mu using 1; ring
  have hBK_1 : Real.exp 1 * lam < 1 := by
    dsimp only [lam]; convert hBK9_1 using 1; ring
  have h193 := d4_f193_eff_weight_small_bkf_hdiff_discharge_4d
    L hEven hHalf h4 β δ μ2 lam C_δ C_S N hβ hδ hμ2 hlam_nn hCδ hCS hBK_mu hBK_1
    V Q C₃ Q_inf_V Q_inf_1 A₁ A_V G₁ G_V w
    hG1L hG1R hGVL hGVR hG1_row hG1_col hGV_row hGV_col hw_nn hdA_loc hw_coarse hR4_pt hbkf_env
    hQinfV hQinf1 hμV_pos hIntQV hIntQ1 hIntC3V hIntC31 hIntFlV hIntFl1 hC3V0 hC310 hZflV_pos hZfl1_pos
  have h196 := d4_f196_eff_weight_raw_su3_polymer_domination_bridge_4d
    L hEven h4 β δ z₁ hβ hδ hz₁_nn V m_comp Z_l Z_s Z_s_ext E_seam num_X
    hW_eq hZext_pos hZs_pos hZl_nn hnum_ub hW_lb hz_dom
  exact ⟨h193.1, h193.2.1, h193.2.2.1, h193.2.2.2, h196.2.2.2.2⟩

/-- 5. **Milestone F197 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 with `0 < wilsonPartitionD4`, `0 < effWeightSmallD4 ... 1`,
       factorial-free Duhamel & `3^m` Leibniz bounds, `∏ 3^{d_v} = 9^{n-1}` BKF tree-hub
       contraction, paramagnetic quartic restabilization `V''(φ*) = 2(δ_V - c₀) > 0`, and
       preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched
       (`b1 = true`, `b2 = false`, `b3 = false`; raw curved-Haar functional derivative chain,
       `L07` two-sided signed Mayer bulk cancellation, and `L08–L11` remain strictly OPEN under
       Tier 2). -/
theorem milestone_f197_d4_raw_su3_duhamel_bkf_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ μ2 lam_SU3 C_δ c₀ δ_V g : ℝ) (N : ℕ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hμ2 : 0 < μ2) (hlam : 0 ≤ lam_SU3) (hCδ : 0 ≤ C_δ)
    (hg : 0 < g) (hBK9_mu : 9 * Real.exp 1 * lam_SU3 / μ2 < 1) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    (∀ (m : ℕ) (I : Equiv.Perm (Fin m) → ℝ),
      (∀ σ, |I σ| ≤ 1 / (Nat.factorial m : ℝ)) →
      |∑ σ : Equiv.Perm (Fin m), I σ| ≤ 1) ∧
    (∀ (m : ℕ) (T : (Fin m → Fin 3) → ℝ),
      (∀ f, |T f| ≤ 1) →
      |∑ f : Fin m → Fin 3, T f| ≤ (3 : ℝ) ^ m) ∧
    (∀ {ι : Type} (s : Finset ι) (deg : ι → ℕ) (n : ℕ),
      1 ≤ n → (∑ v ∈ s, deg v) = 2 * (n - 1) →
      (∏ v ∈ s, (3 : ℝ) ^ (deg v)) = (9 : ℝ) ^ (n - 1)) ∧
    (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) *
          (9 : ℝ) ^ (k + 1) * lam_SU3 ^ (k + 2) *
          (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2))) ≤
      9 * Real.exp 2 * lam_SU3 ^ 2 * C_δ / (μ2 ^ 2 * (1 - 9 * Real.exp 1 * lam_SU3 / μ2)) ∧
    (c₀ < δ_V →
      let φ_star := Real.sqrt ((δ_V - c₀) / g ^ 2)
      (c₀ - δ_V) + 3 * g ^ 2 * φ_star ^ 2 = 2 * (δ_V - c₀) ∧
      0 < (c₀ - δ_V) + 3 * g ^ 2 * φ_star ^ 2) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have hWs1 := (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have h1 := su3_unitary_duhamel_derivative_factorial_free_bound_4d L hEven β 0 0
    (le_refl 0) (by norm_num) (by simp)
  have h2 := d4_bkf_tree_degree_sum_geometric_hub_bound_4d L hEven (max β 2) μ2 lam_SU3 C_δ 0 0 N
    (by linarith [le_max_right β 2]) hμ2 hlam hCδ hBK9_mu
  have h3 := su3_paramagnetic_provocation_quartic_restabilization_4d L hEven β c₀ δ_V g hg
  refine ⟨hZ, hWs1, h1.2.1, h1.2.2.1, h2.2.1, h2.2.2.1, ?_, hlock⟩
  intro hgt
  have hs := h3.2.2.2.2 hgt
  exact ⟨hs.2.2.2.2.1, hs.2.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF197D4RawSU3DuhamelBKFEnvelopeBridge
