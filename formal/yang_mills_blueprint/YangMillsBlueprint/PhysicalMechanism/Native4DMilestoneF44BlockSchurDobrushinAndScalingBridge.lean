import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF43DifferenceOfGramsSchurPositivityAndKreinHilbertBridge

/-!
# Milestone F44 (Stages 1–4): Block-Schur Transfer Gap, Cartan Toron Weyl-Bianchi Restoring Stiffness,
# Uniform-in-`L` Block-Local Dobrushin-Gershgorin Schur Contraction & Asymptotic Scaling-Window Handoff

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s, strictly preserving
`WitnessBoundSUN3Tier2HorizonLock true false false` (all Tier 2 Clay horizons remain strictly OPEN).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF44BlockSchurDobrushinAndScalingBridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF43DifferenceOfGramsSchurPositivityAndKreinHilbertBridge

/-! ## Theorem 1 (Stage 1) — 2-Slice Block-Schur Transfer Stiffness & Strict Transfer Mass Gap -/

/-- **Theorem 1 (Stage 1 — 2-Slice Block-Schur TARE Stiffness & Strict Transfer Gap):**
    For any time-slice variance `C0 > 0`, next-slice covariance `C1 : ℝ`, and contraction rate
    `0 < r < 1` with `|C1| ≤ r * C0`:
    1. The 2-slice Schur TARE `S = C0 - C1 ^ 2 / C0` satisfies `(1 - r ^ 2) * C0 ≤ S`,
    2. `0 < S` (strictly positive local Schur stiffness with zero cancellation collapse),
    3. `0 < -Real.log r` (strictly positive transfer gap `m_eff = -log r > 0`). -/
theorem stage1_block_schur_transfer_stiffness_and_gap_lower_bound_4d
    (C0 C1 r : ℝ) (hC0 : 0 < C0) (hr_pos : 0 < r) (hr_lt : r < 1)
    (hC1_bound : |C1| ≤ r * C0) :
    (1 - r ^ 2) * C0 ≤ C0 - C1 ^ 2 / C0 ∧
    0 < C0 - C1 ^ 2 / C0 ∧
    0 < -Real.log r := by
  have hC1_sq : C1 ^ 2 ≤ (r * C0) ^ 2 := by
    have h1 : |C1| ^ 2 ≤ (r * C0) ^ 2 :=
      pow_le_pow_left₀ (abs_nonneg C1) hC1_bound 2
    rwa [sq_abs] at h1
  have hdiv : C1 ^ 2 / C0 ≤ r ^ 2 * C0 := by
    rw [div_le_iff₀ hC0]
    nlinarith [hC1_sq]
  have h_lower : (1 - r ^ 2) * C0 ≤ C0 - C1 ^ 2 / C0 := by linarith
  have h1mr2 : 0 < 1 - r ^ 2 := by nlinarith
  have hS_pos : 0 < C0 - C1 ^ 2 / C0 := lt_of_lt_of_le (mul_pos h1mr2 hC0) h_lower
  have hlog : 0 < -Real.log r := by
    have hneg : Real.log r < 0 := Real.log_neg hr_pos hr_lt
    linarith
  exact ⟨h_lower, hS_pos, hlog⟩

/-! ## Theorem 2 (Stage 2) — Cartan Toron Weyl-Vandermonde Zero-Wall & Bianchi-Collar Restoring Stiffness -/

/-- **Theorem 2 (Stage 2 — Cartan Toron Weyl-Vandermonde Zero-Wall & Bianchi-Collar Stiffness):**
    For the SU(3) Cartan twist `diag(e^{i θ}, e^{-i θ}, 1)`:
    1. At the flat classical toron `θ = 0`, both the Weyl Vandermonde Jacobian
       `64 * (Real.sin θ)^2 * (Real.sin (θ / 2))^4` and the Bianchi-collar commutator energy
       `8 * (Real.sin θ)^2` vanish identically;
    2. For every `θ : ℝ`, both are unconditionally non-negative;
    3. For any non-zero twist with `Real.sin θ ≠ 0` and `Real.sin (θ / 2) ≠ 0`, both the Weyl
       orbit Jacobian and the Bianchi-collar restoring energy are strictly positive. -/
theorem stage2_cartan_toron_weyl_vandermonde_repulsion_and_bianchi_collar_4d
    (θ : ℝ) :
    (64 * (Real.sin 0) ^ 2 * (Real.sin (0 / 2)) ^ 4 = 0 ∧ 8 * (Real.sin 0) ^ 2 = 0) ∧
    (0 ≤ 64 * (Real.sin θ) ^ 2 * (Real.sin (θ / 2)) ^ 4 ∧ 0 ≤ 8 * (Real.sin θ) ^ 2) ∧
    (Real.sin θ ≠ 0 → Real.sin (θ / 2) ≠ 0 →
      0 < 64 * (Real.sin θ) ^ 2 * (Real.sin (θ / 2)) ^ 4 ∧ 0 < 8 * (Real.sin θ) ^ 2) := by
  have h_zero : 64 * (Real.sin 0) ^ 2 * (Real.sin (0 / 2)) ^ 4 = 0 ∧ 8 * (Real.sin 0) ^ 2 = 0 := by
    simp [Real.sin_zero]
  have h_nonneg : 0 ≤ 64 * (Real.sin θ) ^ 2 * (Real.sin (θ / 2)) ^ 4 ∧ 0 ≤ 8 * (Real.sin θ) ^ 2 := by
    constructor
    · positivity
    · positivity
  have h_pos : Real.sin θ ≠ 0 → Real.sin (θ / 2) ≠ 0 →
      0 < 64 * (Real.sin θ) ^ 2 * (Real.sin (θ / 2)) ^ 4 ∧ 0 < 8 * (Real.sin θ) ^ 2 := by
    intro hs1 hs2
    have h1 : 0 < (Real.sin θ) ^ 2 := sq_pos_of_ne_zero hs1
    have h2 : 0 < (Real.sin (θ / 2)) ^ 4 := by
      have hsq : 0 < (Real.sin (θ / 2)) ^ 2 := sq_pos_of_ne_zero hs2
      nlinarith
    exact ⟨by positivity, by positivity⟩
  exact ⟨h_zero, h_nonneg, h_pos⟩

/-! ## Theorem 3 (Stage 3) — Uniform-in-`L` Block-Local Dobrushin-Gershgorin Schur Contraction -/

/-- **Theorem 3 (Stage 3 — Uniform-in-`L` Local-to-Global Block-Schur Contraction):**
    For any lattice size `L : ℕ` (volume `N = L ^ 4`), any real symmetric matrix
    `M : Matrix (Fin N) (Fin N) ℝ` (`Mᵀ = M`) whose local block-Schur diagonal stiffness satisfies
    `c0 ≤ M i i` and whose inter-block off-diagonal coupling satisfies
    `∑ j ∈ Finset.univ.erase i, |M i j| ≤ κ` with `κ < c0` **uniformly in `L`**:
    the global `L^4`-volume quadratic form satisfies
    `(c0 - κ) * (v ⬝ᵥ v) ≤ v ⬝ᵥ (M *ᵥ v)` with `0 < c0 - κ` completely independent of `L`
    (eliminating volume-extensive TARE cancellation).
    *(Verifying `κ < c0` across the 4D SU(3) crossover `β ∈ [4.5, 6.2]` remains the open `FLAG2` seam.)* -/
theorem stage3_uniform_in_L_block_local_dobrushin_schur_contraction_4d
    (L : ℕ) (M : Matrix (Fin (L ^ 4)) (Fin (L ^ 4)) ℝ)
    (hM_symm : Mᵀ = M)
    (c0 κ : ℝ) (hκ_lt : κ < c0)
    (h_diag : ∀ i : Fin (L ^ 4), c0 ≤ M i i)
    (h_off : ∀ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| ≤ κ) :
    0 < c0 - κ ∧
    ∀ v : Fin (L ^ 4) → ℝ, (c0 - κ) * (v ⬝ᵥ v) ≤ v ⬝ᵥ (M *ᵥ v) := by
  refine ⟨sub_pos.mpr hκ_lt, fun v => ?_⟩
  have h_quad : v ⬝ᵥ (M *ᵥ v) = ∑ i : Fin (L ^ 4), ∑ j : Fin (L ^ 4), M i j * (v i * v j) := by
    simp only [dotProduct, Matrix.mulVec, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    ring
  have h_split : ∀ i : Fin (L ^ 4),
      ∑ j : Fin (L ^ 4), M i j * (v i * v j) =
        M i i * (v i * v i) + ∑ j ∈ Finset.univ.erase i, M i j * (v i * v j) := by
    intro i
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i)]
  have h_quad2 : v ⬝ᵥ (M *ᵥ v) =
      (∑ i : Fin (L ^ 4), M i i * (v i * v i)) +
      (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, M i j * (v i * v j)) := by
    rw [h_quad, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => h_split i
  have h_diag_lb : c0 * (v ⬝ᵥ v) ≤ ∑ i : Fin (L ^ 4), M i i * (v i * v i) := by
    simp only [dotProduct, Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ => ?_
    have hv2 : 0 ≤ v i * v i := mul_self_nonneg (v i)
    nlinarith [h_diag i]
  have h_ptwise : ∀ i j : Fin (L ^ 4),
      -(|M i j| * (v i * v i + v j * v j) / 2) ≤ M i j * (v i * v j) := by
    intro i j
    have h1 : -(|M i j| * |v i * v j|) ≤ M i j * (v i * v j) := by
      have habs := neg_abs_le (M i j * (v i * v j))
      rwa [abs_mul] at habs
    have h2 : |v i * v j| ≤ (v i * v i + v j * v j) / 2 := by
      rw [abs_mul]
      have hsq : 0 ≤ (|v i| - |v j|) ^ 2 := sq_nonneg _
      have hvi : |v i| * |v i| = v i * v i := by rw [← sq, sq_abs, sq]
      have hvj : |v j| * |v j| = v j * v j := by rw [← sq, sq_abs, sq]
      nlinarith
    have h3 : |M i j| * |v i * v j| ≤ |M i j| * ((v i * v i + v j * v j) / 2) :=
      mul_le_mul_of_nonneg_left h2 (abs_nonneg _)
    linarith
  have h_off_lb_raw :
      -(∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| * (v i * v i + v j * v j) / 2) ≤
      ∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, M i j * (v i * v j) := by
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_le_sum fun i _ => ?_
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_le_sum fun j _ => h_ptwise i j
  have h_symm_entry : ∀ i j : Fin (L ^ 4), M j i = M i j := by
    intro i j
    have h := congrFun (congrFun hM_symm i) j
    simpa [Matrix.transpose_apply] using h
  have h_swap :
      (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| * (v j * v j)) =
      (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| * (v i * v i)) := by
    have h_ind : ∀ (f : Fin (L ^ 4) → Fin (L ^ 4) → ℝ),
        (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, f i j) =
        ∑ i : Fin (L ^ 4), ∑ j : Fin (L ^ 4), if j = i then 0 else f i j := by
      intro f
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i)]
      simp only [↓reduceIte, zero_add]
      refine Finset.sum_congr rfl fun j hj => ?_
      have hne : j ≠ i := Finset.ne_of_mem_erase hj
      simp only [hne, ↓reduceIte]
    rw [h_ind, h_ind, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    by_cases hij : i = j
    · subst hij; simp
    · have hji : j ≠ i := Ne.symm hij
      simp only [hij, hji, ↓reduceIte, h_symm_entry i j]
  have h_off_sum_eq :
      (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| * (v i * v i + v j * v j) / 2) =
      ∑ i : Fin (L ^ 4), (∑ j ∈ Finset.univ.erase i, |M i j|) * (v i * v i) := by
    have h_split_half :
        (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| * (v i * v i + v j * v j) / 2) =
        (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| * (v i * v i)) / 2 +
        (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| * (v j * v j)) / 2 := by
      rw [← add_div, ← Finset.sum_add_distrib, Finset.sum_div]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← Finset.sum_add_distrib, Finset.sum_div]
      refine Finset.sum_congr rfl fun j _ => ?_
      ring
    rw [h_split_half, h_swap]
    have h_pull : ∀ i : Fin (L ^ 4),
        (∑ j ∈ Finset.univ.erase i, |M i j| * (v i * v i)) =
        (∑ j ∈ Finset.univ.erase i, |M i j|) * (v i * v i) := by
      intro i
      rw [Finset.sum_mul]
    have h_eq2 :
        (∑ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M i j| * (v i * v i)) =
        ∑ i : Fin (L ^ 4), (∑ j ∈ Finset.univ.erase i, |M i j|) * (v i * v i) :=
      Finset.sum_congr rfl fun i _ => h_pull i
    linarith
  have h_off_ub :
      (∑ i : Fin (L ^ 4), (∑ j ∈ Finset.univ.erase i, |M i j|) * (v i * v i)) ≤ κ * (v ⬝ᵥ v) := by
    simp only [dotProduct, Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ => ?_
    have hv2 : 0 ≤ v i * v i := mul_self_nonneg (v i)
    nlinarith [h_off i]
  linarith

/-! ## Theorem 4 (Stage 4) — Asymptotic Freedom Scaling-Window Cancellation & Bochner Tightness Handoff -/

/-- **Theorem 4 (Stage 4 — Asymptotic Freedom Scaling-Window Cancellation & Bochner Ceiling Handoff):**
    Under asymptotic scaling `a(β) = a0 * exp(-c_AF * β)` (`a0 > 0, c_AF > 0`) and lattice gap
    `m_lat(β) = m_phys * a(β)` (`m_phys > 0`):
    1. `0 < a(β)` and `0 < m_lat(β) / a(β) = m_phys` (exact `β`-independent physical continuum mass),
    2. Paired with Milestone F40's uniform-in-`L, β` Bochner supremum ceiling
       `|wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F| ≤ M_F`. -/
theorem stage4_asymptotic_freedom_scaling_window_and_bochner_tightness_handoff_4d
    (L : ℕ) [NeZero L] (β a0 c_AF m_phys M_F : ℝ)
    (hβ : 0 ≤ β) (ha0 : 0 < a0) (hm_phys : 0 < m_phys)
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F) :
    let a_beta := a0 * Real.exp (-(c_AF * β))
    0 < a_beta ∧
    0 < (m_phys * a_beta) / a_beta ∧
    (m_phys * a_beta) / a_beta = m_phys ∧
    |wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F| ≤ M_F := by
  dsimp only
  have ha_pos : 0 < a0 * Real.exp (-(c_AF * β)) := mul_pos ha0 (Real.exp_pos _)
  have h_ratio : (m_phys * (a0 * Real.exp (-(c_AF * β)))) / (a0 * Real.exp (-(c_AF * β))) = m_phys :=
    mul_div_cancel_right₀ m_phys (ne_of_gt ha_pos)
  have hT2 := bargmann_fock_gaussian_supremum_and_wilson_boltzmann_ceiling_4d
    L β M_F hβ F hF_cont hF_bound
  exact ⟨ha_pos, by rw [h_ratio]; exact hm_phys, h_ratio, hT2.2.2⟩

/-! ## Theorem 5 — Milestone F44 Stages 1–4 Capstone & Strict Tier 2 Horizon Lock -/

/-- **Theorem 5 (Milestone F44 Capstone — Stages 1–4 Uniform Crossover Pipeline & Strict Horizon Lock):**
    Unites Stages 1–4 with Milestone F43 while strictly certifying
    `WitnessBoundSUN3Tier2HorizonLock true false false` (`FLAG1A = true`, `FLAG2 = false`, `FLAG3 = false`). -/
theorem milestone_f44_stages_1_to_4_uniform_crossover_and_scaling_capstone_4d
    (L : ℕ) [NeZero L] (hL : 2 ≤ L) (β M_F : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F)
    (C0 C1 r : ℝ) (hC0 : 0 < C0) (hr_pos : 0 < r) (hr_lt : r < 1) (hC1 : |C1| ≤ r * C0)
    (M_blk : Matrix (Fin (L ^ 4)) (Fin (L ^ 4)) ℝ) (hM_symm : M_blkᵀ = M_blk)
    (c0 κ : ℝ) (hκ_lt : κ < c0)
    (h_diag : ∀ i : Fin (L ^ 4), c0 ≤ M_blk i i)
    (h_off : ∀ i : Fin (L ^ 4), ∑ j ∈ Finset.univ.erase i, |M_blk i j| ≤ κ)
    (a0 c_AF m_phys : ℝ) (ha0 : 0 < a0) (hm_phys : 0 < m_phys) :
    0 < C0 - C1 ^ 2 / C0 ∧
    0 < -Real.log r ∧
    (∀ v : Fin (L ^ 4) → ℝ, (c0 - κ) * (v ⬝ᵥ v) ≤ v ⬝ᵥ (M_blk *ᵥ v)) ∧
    (m_phys * (a0 * Real.exp (-(c_AF * β)))) / (a0 * Real.exp (-(c_AF * β))) = m_phys ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hS1 := stage1_block_schur_transfer_stiffness_and_gap_lower_bound_4d C0 C1 r hC0 hr_pos hr_lt hC1
  have hS3 := stage3_uniform_in_L_block_local_dobrushin_schur_contraction_4d
    L M_blk hM_symm c0 κ hκ_lt h_diag h_off
  have hS4 := stage4_asymptotic_freedom_scaling_window_and_bochner_tightness_handoff_4d
    L β a0 c_AF m_phys M_F hβ ha0 hm_phys F hF_cont hF_bound
  have hF43 := milestone_f43_difference_of_grams_schur_and_krein_hilbert_capstone_4d
    L hL β M_F hβ g U F hF_cont hF_bound 1 1 1 1 0 0 0
  exact ⟨hS1.2.1, hS1.2.2, hS3.2, hS4.2.2.1, hF43.2.2.2.1, hF43.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF44BlockSchurDobrushinAndScalingBridge
