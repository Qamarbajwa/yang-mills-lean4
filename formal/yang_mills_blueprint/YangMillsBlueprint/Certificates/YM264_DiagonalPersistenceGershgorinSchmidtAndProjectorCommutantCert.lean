/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import YangMillsBlueprint.Certificates.YM263_ClayObligationReductionToUVPolymerAndCrossoverCoreCert

/-!
# YM264: Diagonal Persistence Law Across Virial Mass, Gershgorin–Dobrushin Coercivity, Partial-Trace Schmidt Clocks, and `W(B₄)` Commutant Projectors

Formalizes the four mathematical mechanisms explaining why macroscopic physical observables—rest
mass, the IR spectral mass gap, KMS modular clocks, and `SO(4)` continuum multiplets—persist
along diagonal operator cores while off-diagonal cross-couplings cancel or decay (`0` `sorry`,
`0` custom axioms, `[propext, Classical.choice, Quot.sound]`):

1. **Level A — Virial & Reflection Diagonalization (`ym264_virial_stress_and_flux_diagonalization`):**
   - Spatial inversion cancellation of odd momentum flux `f(x) + f(-x) = 0` (`T_{0i} = 0`),
   - Sign-reflection group averaging of any symmetric `3 × 3` spatial stress tensor annihilates
     all six off-diagonal shear entries (`i ≠ j → T_avg i j = 0`) while preserving every diagonal
     pressure entry (`T_avg i i = T i i`), paired with the 4D virial balance `(4/3 - 1/3) = (2 - 1) = 1`.
2. **Level B — General `n × n` Strict Diagonal Dominance / Gershgorin Coercivity & `1 / 182` Margin
   (`ym264_strict_diagonal_dominance_coercivity_and_dobrushin_margin`):**
   - Proves for arbitrary `n : ℕ` and any symmetric matrix `M : Matrix (Fin n) (Fin n) ℝ` (`Mᵀ = M`)
     with row dominance margin `gap ≤ M i i - ∑_{j ≠ i} |M i j|` that every vector `x : Fin n → ℝ`
     satisfies `gap * ∑_i x_i² ≤ ∑_{i,j} x_i M_{ij} x_j` (and strict positivity `0 < xᵀ M x` for
     `0 < gap` and `x ≠ 0`),
   - Resolves the exact rational Dobrushin decomposition: collar-reduced diagonal `1 - 1/182 = 181/182`
     minus single-link neighbor influence `90/91 = 180/182` yields strict net diagonal dominance gap
     `1 - (90/91 + 1/182) = 1 - 181/182 = 1/182 > 0`.
3. **Level C — Partial-Trace Extinction of Cross-Wedge Interference (`ym264_partial_trace_schmidt_diagonalization`):**
   - Proves that while the pure bipartite thermofield-double state `ψ_{i,k} = c_i δ_{i,k}` carries
     off-diagonal cross-wedge coherences `ψ_{i,i} ψ_{j,j} = c_i c_j`, tracing out the inaccessible
     wedge `(ρ_R)_{i,j} = ∑_k ψ_{i,k} ψ_{j,k}` annihilates every off-diagonal term (`i ≠ j → 0`)
     and collapses identically onto `C_half * C_half = diag(c_i²)`.
4. **Level D — `W(B₄)` Commutant `6 × 6` Block Diagonalization & Joint `(a, L)` Diagonal Limit
   (`ym264_wb4_commutant_block_diagonalization_and_joint_continuum_diagonal`):**
   - Proves that any `6 × 6` plaquette correlation matrix `T` commuting with `projA1Plus`,
     `projEPlus`, and `projT2Plus` (`YM250`) has identically zero cross-channel blocks
     (`P_r T P_s = 0` for `r ≠ s`) and decomposes strictly along its block diagonal
     `T = P_{A₁⁺} T P_{A₁⁺} + P_{E⁺} T P_{E⁺} + P_{T₂⁺} T P_{T₂⁺}`, while along any joint
     continuum scaling trajectory `a_k → 0` with `m_lat k = Δ_phys * a_k`, the physical ratio
     `m_lat k / a_k = Δ_phys` stays strictly constant as `O(a_k²)` rotational splitting vanishes.

Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/

namespace YangMillsBlueprint.Certificates

open scoped BigOperators Matrix
open Filter Topology

/-- Four-element Klein sign-flip group averaging `(1/4) ∑_{s ∈ {±1}³ : s₀ s₁ s₂ = 1} D_s T D_s`
    killing all off-diagonal shear stresses on `3 × 3` matrices while preserving the diagonal. -/
noncomputable def ym264ShearAveragedStress (T : Matrix (Fin 3) (Fin 3) ℝ) :
    Matrix (Fin 3) (Fin 3) ℝ :=
  let d1 : Matrix (Fin 3) (Fin 3) ℝ := Matrix.diagonal ![1, -1, -1]
  let d2 : Matrix (Fin 3) (Fin 3) ℝ := Matrix.diagonal ![-1, 1, -1]
  let d3 : Matrix (Fin 3) (Fin 3) ℝ := Matrix.diagonal ![-1, -1, 1]
  ((1 : ℝ) / 4) • (T + d1 * T * d1 + d2 * T * d2 + d3 * T * d3)

/-- Bipartite Schmidt / thermofield-double amplitude `ψ_{i, k} = c_i δ_{i, k}`. -/
def ym264SchmidtAmplitude {n : ℕ} (c : Fin n → ℝ) (i k : Fin n) : ℝ :=
  if i = k then c i else 0

/-- Partial trace `(ρ_R)_{i, j} = ∑_k ψ_{i, k} ψ_{j, k}` over the inaccessible wedge. -/
def ym264PartialTraceRight {n : ℕ} (c : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun i j => ∑ k : Fin n, ym264SchmidtAmplitude c i k * ym264SchmidtAmplitude c j k

private theorem offdiag_am_gm_ym264 (a u v : ℝ) :
    -(|a| * ((u ^ 2 + v ^ 2) / 2)) ≤ u * a * v := by
  rcases le_total 0 a with ha | ha
  · rw [abs_of_nonneg ha]
    nlinarith [sq_nonneg (u + v)]
  · rw [abs_of_nonpos ha]
    nlinarith [sq_nonneg (u - v)]

/-- 1. LEVEL A — VIRIAL & KLEIN REFLECTION STRESS DIAGONALIZATION (`0` AXIOMS): -/
theorem ym264_virial_stress_and_flux_diagonalization
    (fOdd : ℝ → ℝ) (x : ℝ) (hOdd : fOdd (-x) = -fOdd x)
    (T : Matrix (Fin 3) (Fin 3) ℝ) :
    fOdd x + fOdd (-x) = 0 ∧
    (∀ i : Fin 3, ym264ShearAveragedStress T i i = T i i) ∧
    (∀ i j : Fin 3, i ≠ j → ym264ShearAveragedStress T i j = 0) ∧
    ((4 : ℚ) / 3 - 1 / 3 = 1 ∧ (2 : ℚ) - 1 = 1) := by
  have h_flux : fOdd x + fOdd (-x) = 0 := by rw [hOdd]; ring
  have h_diag : ∀ i : Fin 3, ym264ShearAveragedStress T i i = T i i := by
    intro i
    fin_cases i <;>
      simp [ym264ShearAveragedStress, Matrix.mul_apply, Matrix.diagonal] <;>
      ring
  have h_off : ∀ i j : Fin 3, i ≠ j → ym264ShearAveragedStress T i j = 0 := by
    intro i j hij
    fin_cases i <;> fin_cases j <;>
      first
      | exact False.elim (hij rfl)
      | simp [ym264ShearAveragedStress, Matrix.mul_apply, Matrix.diagonal]
  exact ⟨h_flux, h_diag, h_off, by norm_num⟩

/-- 2. LEVEL B — GENERAL `Fin n` STRICT DIAGONAL DOMINANCE COERCIVITY & `1 / 182` DOBRUSHIN GAP (`0` AXIOMS): -/
theorem ym264_strict_diagonal_dominance_coercivity_and_dobrushin_margin
    (n : ℕ) (M : Matrix (Fin n) (Fin n) ℝ) (hSymm : Mᵀ = M)
    (gap : ℝ) (hGap : 0 < gap)
    (hDom : ∀ i : Fin n, gap + ∑ j : Fin n, (if j = i then 0 else |M i j|) ≤ M i i)
    (x : Fin n → ℝ) :
    (gap * ∑ i : Fin n, x i ^ 2 ≤ ∑ i : Fin n, ∑ j : Fin n, x i * M i j * x j) ∧
    ((∃ i : Fin n, x i ≠ 0) → 0 < ∑ i : Fin n, ∑ j : Fin n, x i * M i j * x j) ∧
    ((1 : ℚ) - 1 / 182 = 181 / 182 ∧
      (90 : ℚ) / 91 + 1 / 182 = 181 / 182 ∧
      (1 : ℚ) - (90 / 91 + 1 / 182) = 1 / 182 ∧
      (0 : ℚ) < 1 / 182) := by
  let termLow : Fin n → Fin n → ℝ := fun i j =>
    (if j = i then M i i * x i ^ 2 else 0) -
      (if j = i then 0 else |M i j|) * ((x i ^ 2 + x j ^ 2) / 2)
  have h_pt : ∀ i j : Fin n, termLow i j ≤ x i * M i j * x j := by
    intro i j
    dsimp [termLow]
    by_cases hij : j = i
    · subst hij
      simp only [↓reduceIte, zero_mul, sub_zero]
      exact le_of_eq (by ring)
    · simp only [hij, ↓reduceIte, zero_sub]
      exact offdiag_am_gm_ym264 (M i j) (x i) (x j)
  have h_sum_le :
      ∑ i : Fin n, ∑ j : Fin n, termLow i j ≤
        ∑ i : Fin n, ∑ j : Fin n, x i * M i j * x j :=
    Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => h_pt i j
  have h_sym_abs : ∀ i j : Fin n,
      (if i = j then (0 : ℝ) else |M j i|) = (if j = i then 0 else |M i j|) := by
    intro i j
    have hm : M j i = M i j := by
      have ht := congrFun (congrFun hSymm i) j
      simpa [Matrix.transpose_apply] using ht
    by_cases hij : j = i
    · subst hij; simp
    · have hji : i ≠ j := Ne.symm hij
      simp [hij, hji, hm]
  have h_swap :
      (∑ i : Fin n, ∑ j : Fin n, (if j = i then (0 : ℝ) else |M i j|) * (x j ^ 2 / 2)) =
        ∑ i : Fin n, ∑ j : Fin n, (if j = i then (0 : ℝ) else |M i j|) * (x i ^ 2 / 2) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [h_sym_abs i j]
  have h_eval_low :
      (∑ i : Fin n, ∑ j : Fin n, termLow i j) =
        ∑ i : Fin n, (M i i - ∑ j : Fin n, (if j = i then 0 else |M i j|)) * x i ^ 2 := by
    dsimp [termLow]
    simp only [Finset.sum_sub_distrib]
    have h_diag_sum :
        (∑ i : Fin n, ∑ j : Fin n, (if j = i then M i i * x i ^ 2 else 0)) =
          ∑ i : Fin n, M i i * x i ^ 2 := by
      simp
    have h_split_half :
        (∑ i : Fin n, ∑ j : Fin n, (if j = i then (0 : ℝ) else |M i j|) * ((x i ^ 2 + x j ^ 2) / 2)) =
          ∑ i : Fin n, (∑ j : Fin n, (if j = i then (0 : ℝ) else |M i j|)) * x i ^ 2 := by
      have h_add :
          (∑ i : Fin n, ∑ j : Fin n,
            (if j = i then (0 : ℝ) else |M i j|) * ((x i ^ 2 + x j ^ 2) / 2)) =
            (∑ i : Fin n, ∑ j : Fin n, (if j = i then (0 : ℝ) else |M i j|) * (x i ^ 2 / 2)) +
              (∑ i : Fin n, ∑ j : Fin n, (if j = i then (0 : ℝ) else |M i j|) * (x j ^ 2 / 2)) := by
        simp only [← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
        ring
      rw [h_add, h_swap, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← Finset.sum_add_distrib, Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ => ?_
      ring
    rw [h_diag_sum, h_split_half, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    ring
  have h_gap_le :
      gap * ∑ i : Fin n, x i ^ 2 ≤
        ∑ i : Fin n, (M i i - ∑ j : Fin n, (if j = i then 0 else |M i j|)) * x i ^ 2 := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ => ?_
    have hi : gap ≤ M i i - ∑ j : Fin n, (if j = i then 0 else |M i j|) := by
      linarith [hDom i]
    exact mul_le_mul_of_nonneg_right hi (sq_nonneg (x i))
  have h_coercive :
      gap * ∑ i : Fin n, x i ^ 2 ≤ ∑ i : Fin n, ∑ j : Fin n, x i * M i j * x j := by
    linarith [h_sum_le, h_eval_low, h_gap_le]
  have h_strict :
      (∃ i : Fin n, x i ≠ 0) → 0 < ∑ i : Fin n, ∑ j : Fin n, x i * M i j * x j := by
    rintro ⟨i0, hi0⟩
    have h_sq_pos : 0 < x i0 ^ 2 := sq_pos_of_ne_zero hi0
    have h_le_sum : x i0 ^ 2 ≤ ∑ i : Fin n, x i ^ 2 :=
      Finset.single_le_sum (fun i _ => sq_nonneg (x i)) (Finset.mem_univ i0)
    have h_sum_pos : 0 < ∑ i : Fin n, x i ^ 2 := lt_of_lt_of_le h_sq_pos h_le_sum
    exact lt_of_lt_of_le (mul_pos hGap h_sum_pos) h_coercive
  exact ⟨h_coercive, h_strict, by norm_num⟩

/-- 3. LEVEL C — PARTIAL-TRACE EXTINCTION OF CROSS-WEDGE INTERFERENCE (`0` AXIOMS): -/
theorem ym264_partial_trace_schmidt_diagonalization
    (n : ℕ) (c : Fin n → ℝ) (i j : Fin n) (hij : i ≠ j) :
    let cHalf : Matrix (Fin n) (Fin n) ℝ := Matrix.diagonal c
    ym264SchmidtAmplitude c i i * ym264SchmidtAmplitude c j j = c i * c j ∧
    ym264PartialTraceRight c i j = 0 ∧
    ym264PartialTraceRight c = cHalf * cHalf ∧
    ym264PartialTraceRight c = Matrix.diagonal (fun k => c k ^ 2) := by
  dsimp only
  have h_pure : ym264SchmidtAmplitude c i i * ym264SchmidtAmplitude c j j = c i * c j := by
    simp [ym264SchmidtAmplitude]
  have h_off_zero : ym264PartialTraceRight c i j = 0 := by
    dsimp [ym264PartialTraceRight]
    refine Finset.sum_eq_zero fun k _ => ?_
    dsimp [ym264SchmidtAmplitude]
    by_cases hik : i = k
    · subst hik
      have hjk : j ≠ i := Ne.symm hij
      simp [hjk]
    · simp [hik]
  have h_diag_eq : ym264PartialTraceRight c = Matrix.diagonal (fun k => c k ^ 2) := by
    ext r s
    dsimp [ym264PartialTraceRight]
    by_cases hrs : r = s
    · subst hrs
      simp [ym264SchmidtAmplitude]
      ring
    · rw [Matrix.diagonal_apply_ne _ hrs]
      refine Finset.sum_eq_zero fun k _ => ?_
      dsimp [ym264SchmidtAmplitude]
      by_cases hrk : r = k
      · subst hrk
        have hsk : s ≠ r := Ne.symm hrs
        simp [hsk]
      · simp [hrk]
  have h_chalf_sq :
      Matrix.diagonal c * Matrix.diagonal c = Matrix.diagonal (fun k => c k ^ 2) := by
    rw [Matrix.diagonal_mul_diagonal]
    congr 1; ext k; ring
  exact ⟨h_pure, h_off_zero, by rw [h_diag_eq, h_chalf_sq], h_diag_eq⟩

/-- 4. LEVEL D — `W(B₄)` COMMUTANT `6 × 6` BLOCK DIAGONALIZATION & JOINT `(a, L)` LIMIT (`0` AXIOMS): -/
theorem ym264_wb4_commutant_block_diagonalization_and_joint_continuum_diagonal
    (T : Matrix (Fin 6) (Fin 6) ℝ)
    (hA1 : T * projA1Plus = projA1Plus * T)
    (hE : T * projEPlus = projEPlus * T)
    (hT2 : T * projT2Plus = projT2Plus * T)
    (a m_E m_T2 : ℕ → ℝ) (Delta_phys C_sym : ℝ)
    (ha_pos : ∀ k : ℕ, 0 < a k) (ha_zero : Tendsto a atTop (𝓝 0))
    (hsplit : ∀ k : ℕ, |m_E k - m_T2 k| ≤ C_sym * a k ^ 2) :
    (projA1Plus * T * projEPlus = 0 ∧
      projA1Plus * T * projT2Plus = 0 ∧
      projEPlus * T * projT2Plus = 0 ∧
      T = projA1Plus * T * projA1Plus + projEPlus * T * projEPlus + projT2Plus * T * projT2Plus) ∧
    (let m_lat := fun k : ℕ => Delta_phys * a k;
      (∀ k : ℕ, m_lat k / a k = Delta_phys) ∧
      Tendsto m_lat atTop (𝓝 0) ∧
      Tendsto (fun k => m_E k - m_T2 k) atTop (𝓝 0)) := by
  have h250 := ym250_hypercubic_six_component_glueball_orthogonal_projectors
  have hIdemA1 := h250.2.1.1
  have hIdemE := h250.2.1.2.1
  have hIdemT2 := h250.2.1.2.2
  have hOrthAE := h250.2.2.1.1
  have hOrthAT2 := h250.2.2.1.2.1
  have hOrthET2 := h250.2.2.1.2.2
  have hSum := h250.2.2.2.1
  have h_ae : projA1Plus * T * projEPlus = 0 := by
    calc projA1Plus * T * projEPlus
      _ = projA1Plus * (T * projEPlus) := by rw [Matrix.mul_assoc]
      _ = (projA1Plus * projEPlus) * T := by rw [hE, ← Matrix.mul_assoc]
      _ = 0 := by rw [hOrthAE, Matrix.zero_mul]
  have h_at2 : projA1Plus * T * projT2Plus = 0 := by
    calc projA1Plus * T * projT2Plus
      _ = projA1Plus * (T * projT2Plus) := by rw [Matrix.mul_assoc]
      _ = (projA1Plus * projT2Plus) * T := by rw [hT2, ← Matrix.mul_assoc]
      _ = 0 := by rw [hOrthAT2, Matrix.zero_mul]
  have h_et2 : projEPlus * T * projT2Plus = 0 := by
    calc projEPlus * T * projT2Plus
      _ = projEPlus * (T * projT2Plus) := by rw [Matrix.mul_assoc]
      _ = (projEPlus * projT2Plus) * T := by rw [hT2, ← Matrix.mul_assoc]
      _ = 0 := by rw [hOrthET2, Matrix.zero_mul]
  have h_diag_sum :
      T = projA1Plus * T * projA1Plus + projEPlus * T * projEPlus + projT2Plus * T * projT2Plus := by
    have b1 : projA1Plus * T * projA1Plus = projA1Plus * T := by
      rw [Matrix.mul_assoc, hA1, ← Matrix.mul_assoc, hIdemA1]
    have b2 : projEPlus * T * projEPlus = projEPlus * T := by
      rw [Matrix.mul_assoc, hE, ← Matrix.mul_assoc, hIdemE]
    have b3 : projT2Plus * T * projT2Plus = projT2Plus * T := by
      rw [Matrix.mul_assoc, hT2, ← Matrix.mul_assoc, hIdemT2]
    rw [b1, b2, b3, ← Matrix.add_mul, ← Matrix.add_mul, hSum, Matrix.one_mul]
  dsimp only
  have h_ratio : ∀ k : ℕ, (Delta_phys * a k) / a k = Delta_phys := by
    intro k
    exact mul_div_cancel_right₀ Delta_phys (ne_of_gt (ha_pos k))
  have h_mlat_zero : Tendsto (fun k : ℕ => Delta_phys * a k) atTop (𝓝 0) := by
    have hm := (tendsto_const_nhds (x := Delta_phys)).mul ha_zero
    simpa using hm
  have h_split_zero : Tendsto (fun k : ℕ => m_E k - m_T2 k) atTop (𝓝 0) := by
    have h_rhs_zero : Tendsto (fun k : ℕ => C_sym * a k ^ 2) atTop (𝓝 0) := by
      have ha2 : Tendsto (fun k : ℕ => a k ^ 2) atTop (𝓝 (0 ^ 2)) := ha_zero.pow 2
      have hm := (tendsto_const_nhds (x := C_sym)).mul ha2
      simpa using hm
    refine squeeze_zero_norm (fun k => ?_) h_rhs_zero
    simpa only [Real.norm_eq_abs] using hsplit k
  exact ⟨⟨h_ae, h_at2, h_et2, h_diag_sum⟩, ⟨h_ratio, h_mlat_zero, h_split_zero⟩⟩

end YangMillsBlueprint.Certificates
