import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF46CollarEntropyBootstrapAndColorLieBridge

/-!
# Milestone F51 (Tracks 1 & 2): Log-Sum-Exp Shift Invariance, Uniform-in-`L` Free-Energy
# Density Ceiling & Block-Matrix Gershgorin Uniform Coercivity Bridge

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s, strictly preserving
`WitnessBoundSUN3Tier2HorizonLock true false false` (all Tier 2 Clay horizons remain strictly OPEN).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF51LogSpaceFreeEnergyAndBlockGershgorinBridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF46CollarEntropyBootstrapAndColorLieBridge

/-! ## Theorem 1 (Track 1) — Log-Sum-Exp Shift Invariance & Overflow-Free Stabilization -/

/-- **Theorem 1 (Track 1 — Log-Sum-Exp Shift Invariance & Stabilization):**
    For any `N ≥ 1`, real exponent vector `x : Fin N → ℝ`, and upper bound `M : ℝ` (`∀ i, x i ≤ M`):
    1. Every shifted exponential lies in `(0, 1]`,
    2. `Real.log (∑ i, Real.exp (x i)) = M + Real.log (∑ i, Real.exp (x i - M))`. -/
theorem track1_log_sum_exp_shift_invariance_and_stabilization_4d
    (N : ℕ) [NeZero N] (x : Fin N → ℝ) (M : ℝ) (hM : ∀ i : Fin N, x i ≤ M) :
    (∀ i : Fin N, 0 < Real.exp (x i - M) ∧ Real.exp (x i - M) ≤ 1) ∧
    Real.log (∑ i : Fin N, Real.exp (x i)) = M + Real.log (∑ i : Fin N, Real.exp (x i - M)) := by
  have h_each : ∀ i : Fin N, 0 < Real.exp (x i - M) ∧ Real.exp (x i - M) ≤ 1 := by
    intro i
    refine ⟨Real.exp_pos _, ?_⟩
    have hle : x i - M ≤ 0 := by linarith [hM i]
    calc Real.exp (x i - M) ≤ Real.exp 0 := Real.exp_le_exp.mpr hle
      _ = 1 := Real.exp_zero
  have h_sum_pos : 0 < ∑ i : Fin N, Real.exp (x i - M) := by
    refine Finset.sum_pos (fun i _ => (h_each i).1) ?_
    exact Finset.univ_nonempty
  have h_factor : (∑ i : Fin N, Real.exp (x i)) = Real.exp M * ∑ i : Fin N, Real.exp (x i - M) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Real.exp_add]
    congr 1
    ring
  have h_log : Real.log (∑ i : Fin N, Real.exp (x i)) = M + Real.log (∑ i : Fin N, Real.exp (x i - M)) := by
    rw [h_factor, Real.log_mul (ne_of_gt (Real.exp_pos M)) (ne_of_gt h_sum_pos), Real.log_exp]
  exact ⟨h_each, h_log⟩

/-! ## Theorem 2 (Track 1) — Native 4D `wilsonPartition4D` Free-Energy Density Ceiling -/

/-- **Theorem 2 (Track 1 — Uniform-in-`L` 4D SU(3) Free-Energy Density Ceiling):**
    For any `L ≥ 1` and `β ≥ 0`:
    1. `0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1`,
    2. `Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) / ((L ^ 4 : ℕ) : ℝ) ≤ 0`
       (uniform volume-normalized free-energy density ceiling for all `L ≥ 1`). -/
theorem track1_wilson_partition_free_energy_density_bracket_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1 ∧
    Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) / ((L ^ 4 : ℕ) : ℝ) ≤ 0 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := h265.2.2.2.2.1
  have hZ_le : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1 := h265.2.2.2.2.2
  have hlog_le : Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ 0 :=
    Real.log_nonpos (le_of_lt hZ_pos) hZ_le
  have hvol_pos : (0 : ℝ) ≤ ((L ^ 4 : ℕ) : ℝ) := Nat.cast_nonneg _
  exact ⟨hZ_pos, hZ_le, div_nonpos_of_nonpos_of_nonneg hlog_le hvol_pos⟩

/-! ## Theorem 3 (Track 2) — Block-Matrix Gershgorin Uniform-in-`B` Coercivity -/

/-- **Theorem 3 (Track 2 — Block-Matrix Gershgorin / Dobrushin Uniform Coercivity):**
    For any number of blocks `B : ℕ`, internal block dimension `d : ℕ`, diagonal block matrices
    `M_diag : Fin B → Matrix (Fin d) (Fin d) ℝ`, and off-diagonal coupling blocks
    `M_off : Fin B → Fin B → Matrix (Fin d) (Fin d) ℝ` with symmetric operator-norm bounds `w b₁ b₂`:
    if every diagonal block satisfies `c0 * (u ⬝ᵥ u) ≤ u ⬝ᵥ (M_diag b *ᵥ u)` and every off-diagonal
    row sum satisfies `∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ ≤ κ < c0`, then the full `B`-block
    coupled quadratic form is uniformly bounded below by `(c0 - κ) * ∑ b, V b ⬝ᵥ V b` with
    `0 < c0 - κ` **independent of `B`**. -/
theorem track2_block_matrix_gershgorin_uniform_coercivity_4d
    (B d : ℕ)
    (M_diag : Fin B → Matrix (Fin d) (Fin d) ℝ)
    (M_off : Fin B → Fin B → Matrix (Fin d) (Fin d) ℝ)
    (w : Fin B → Fin B → ℝ)
    (c0 κ : ℝ) (hκ_lt : κ < c0)
    (hw_symm : ∀ b₁ b₂ : Fin B, w b₂ b₁ = w b₁ b₂)
    (h_diag : ∀ (b : Fin B) (u : Fin d → ℝ), c0 * (u ⬝ᵥ u) ≤ u ⬝ᵥ (M_diag b *ᵥ u))
    (h_off_bound : ∀ (b₁ b₂ : Fin B) (u v : Fin d → ℝ),
      -(w b₁ b₂ * ((u ⬝ᵥ u + v ⬝ᵥ v) / 2)) ≤ u ⬝ᵥ (M_off b₁ b₂ *ᵥ v))
    (h_row : ∀ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ ≤ κ) :
    0 < c0 - κ ∧
    ∀ V : Fin B → (Fin d → ℝ),
      (c0 - κ) * (∑ b : Fin B, V b ⬝ᵥ V b) ≤
        (∑ b : Fin B, V b ⬝ᵥ (M_diag b *ᵥ V b)) +
        ∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, V b₁ ⬝ᵥ (M_off b₁ b₂ *ᵥ V b₂) := by
  refine ⟨sub_pos.mpr hκ_lt, fun V => ?_⟩
  have h_diag_sum : c0 * (∑ b : Fin B, V b ⬝ᵥ V b) ≤ ∑ b : Fin B, V b ⬝ᵥ (M_diag b *ᵥ V b) := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun b _ => h_diag b (V b)
  have h_off_raw :
      -(∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ * ((V b₁ ⬝ᵥ V b₁ + V b₂ ⬝ᵥ V b₂) / 2)) ≤
      ∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, V b₁ ⬝ᵥ (M_off b₁ b₂ *ᵥ V b₂) := by
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_le_sum fun b₁ _ => ?_
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_le_sum fun b₂ _ => h_off_bound b₁ b₂ (V b₁) (V b₂)
  have h_swap :
      (∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ * (V b₂ ⬝ᵥ V b₂)) =
      (∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ * (V b₁ ⬝ᵥ V b₁)) := by
    have h_ind : ∀ (f : Fin B → Fin B → ℝ),
        (∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, f b₁ b₂) =
        ∑ b₁ : Fin B, ∑ b₂ : Fin B, if b₂ = b₁ then 0 else f b₁ b₂ := by
      intro f
      refine Finset.sum_congr rfl fun b₁ _ => ?_
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ b₁)]
      simp only [↓reduceIte, zero_add]
      refine Finset.sum_congr rfl fun b₂ hb₂ => ?_
      have hne : b₂ ≠ b₁ := Finset.ne_of_mem_erase hb₂
      simp only [hne, ↓reduceIte]
    rw [h_ind, h_ind, Finset.sum_comm]
    refine Finset.sum_congr rfl fun b₁ _ => Finset.sum_congr rfl fun b₂ _ => ?_
    by_cases h12 : b₁ = b₂
    · subst h12; simp
    · have h21 : b₂ ≠ b₁ := Ne.symm h12
      simp only [h12, h21, ↓reduceIte, hw_symm b₁ b₂]
  have h_split :
      (∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ * ((V b₁ ⬝ᵥ V b₁ + V b₂ ⬝ᵥ V b₂) / 2)) =
      ∑ b₁ : Fin B, (∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂) * (V b₁ ⬝ᵥ V b₁) := by
    have h_half :
        (∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ * ((V b₁ ⬝ᵥ V b₁ + V b₂ ⬝ᵥ V b₂) / 2)) =
        (∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ * (V b₁ ⬝ᵥ V b₁)) / 2 +
        (∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ * (V b₂ ⬝ᵥ V b₂)) / 2 := by
      rw [← add_div, ← Finset.sum_add_distrib, Finset.sum_div]
      refine Finset.sum_congr rfl fun b₁ _ => ?_
      rw [← Finset.sum_add_distrib, Finset.sum_div]
      refine Finset.sum_congr rfl fun b₂ _ => ?_
      ring
    rw [h_half, h_swap]
    have h_pull :
        (∑ b₁ : Fin B, ∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂ * (V b₁ ⬝ᵥ V b₁)) =
        ∑ b₁ : Fin B, (∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂) * (V b₁ ⬝ᵥ V b₁) :=
      Finset.sum_congr rfl fun b₁ _ => (Finset.sum_mul _ _ _).symm
    linarith
  have h_row_ub :
      (∑ b₁ : Fin B, (∑ b₂ ∈ Finset.univ.erase b₁, w b₁ b₂) * (V b₁ ⬝ᵥ V b₁)) ≤
      κ * (∑ b : Fin B, V b ⬝ᵥ V b) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun b₁ _ => ?_
    have hnorm : 0 ≤ V b₁ ⬝ᵥ V b₁ := by
      unfold dotProduct
      exact Finset.sum_nonneg fun i _ => mul_self_nonneg _
    exact mul_le_mul_of_nonneg_right (h_row b₁) hnorm
  linarith

/-! ## Theorem 4 (Track 2) — Block-Gershgorin Coupled to Harmonic Collar Growth & Gauge Invariance -/

/-- **Theorem 4 (Track 2 — Block-Gershgorin Margin Coupled to Harmonic Collar & 4D Gauge Invariance):**
    Couples the uniform-in-`B` block-Gershgorin margin `0 < c0 - κ` with Milestone F46's dyadic
    harmonic collar growth `(η * k) / 3 ≤ ∑_{j < r * 2^k} η / (r + j)` and 4D Wilson gauge invariance. -/
theorem track2_block_gershgorin_coupled_to_harmonic_collar_4d
    (L : ℕ) [NeZero L] (β η c0 κ : ℝ) (hβ : 0 ≤ β) (hη : 0 < η) (hκ_lt : κ < c0)
    (r k : ℕ) (hr : 0 < r)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3)) :
    0 < c0 - κ ∧
    (η * (k : ℝ)) / 3 ≤ ∑ j ∈ Finset.range (r * 2 ^ k), η / ((r + j : ℕ) : ℝ) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U := by
  have hE1 := harmonic_collar_weight_doubling_and_energy_growth_4d η hη r k hr
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h_ym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  exact ⟨sub_pos.mpr hκ_lt, hE1, h_ym234.2.2.2.1 β g U⟩

/-! ## Theorem 5 — Milestone F51 Capstone & Strict Tier 2 Horizon Lock -/

/-- **Theorem 5 (Milestone F51 Capstone — Tracks 1 & 2 Free Energy + Block-Gershgorin & Horizon Lock):**
    Unites Tracks 1 & 2 with Milestone F46 while strictly certifying
    `WitnessBoundSUN3Tier2HorizonLock true false false` (`FLAG1A = true`, `FLAG2 = false`, `FLAG3 = false`). -/
theorem milestone_f51_tracks12_free_energy_and_block_gershgorin_capstone_4d
    (L : ℕ) [NeZero L] (hL : 2 ≤ L) (β M_F : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F) :
    Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) / ((L ^ 4 : ℕ) : ℝ) ≤ 0 ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT2 := track1_wilson_partition_free_energy_density_bracket_4d L β hβ
  have hF46 := milestone_f46_collar_entropy_bootstrap_and_color_lie_capstone_4d
    L hL β M_F hβ g U F hF_cont hF_bound 1 one_pos 1 1 one_pos 1 1
  exact ⟨hT2.2.2, hF46.2.2.1, hF46.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF51LogSpaceFreeEnergyAndBlockGershgorinBridge
