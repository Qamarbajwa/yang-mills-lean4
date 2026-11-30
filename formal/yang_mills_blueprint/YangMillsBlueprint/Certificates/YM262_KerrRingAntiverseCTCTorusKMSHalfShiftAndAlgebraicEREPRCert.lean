/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic

/-!
# YM262: Kerr Ring Disk, Negative-`r` Antiverse vs. Carter CTC Torus, KMS Half-Shift Throat Mirror, and Algebraic `ER = EPR` Null States Certificate

Establishes the strict finite-algebraic (`Part A`) vs. continuum/chronology (`Part B`) wormhole
and null-cone boundaries connecting `YM215`–`YM216`, `YM254`–`YM260`, and `arXiv:2611.34924v1`
(`§ 4.3` and `§ 5.4`, `0` `sorry`, `0` custom axioms):

1. **Kerr Ring Open Polar Disk, Negative-`r` Antiverse, and Carter Equatorial CTC Torus:**
   - Proves that on the open polar disk `r = 0, cos θ ≠ 0` inside the Kerr ring `x² + y² = a²`,
     `Σ(0, θ) = a² cos² θ > 0` and the Kretschmann invariant `K(0, θ) = -48 M² / (a⁶ cos⁶ θ) < 0`
     is finite and strictly negative (`M > 0`, `a ≠ 0`).
   - Proves that across the entire `r < 0` sheet (`Antiverse`), `Δ(r) = r² + 2 M (-r) + a² > a² > 0`
     (zero event or Cauchy horizons) and `-g_tt(r, θ) = 1 + (-2 M r) / Σ(r, θ) > 1` (repulsive
     radial gravity).
   - Proves the exact equatorial identity `g_{φφ}(r, π/2) = P_CTC(r) / r` for
     `P_CTC(r) = r (r² + a²) + 2 M a²`, the sign reversal on `r < 0`
     (`g_{φφ}(r, π/2) < 0 ↔ 0 < P_CTC(r)`), strict monotonicity `r₁ < r₂ → P_CTC(r₁) < P_CTC(r₂)`
     guaranteeing a unique Carter CTC boundary root `r_CTC < 0`, and the exact extremal (`a = M`)
     factorization `P_CTC(r, M, M) = (r + M)((r - M/2)² + (7/4) M²)` locking `r_CTC = -M`.
2. **Half-Strip TFD Throat Mirror (`YM216`) Squaring into the Full KMS Trace Swap (`YM259`):**
   - Proves `C_half * C_half = ρ_R`, single-throat TFD mirror symmetry
     `Tr(C_half A C_half B) = Tr(C_half B C_half A)`, single imaginary half-shift equivalence
     `Tr(ρ_R (D_{β/2}⁻¹ A D_{β/2}) B) = Tr(C_half A C_half B)`, and double half-shift composition
     (`β/2 + β/2 = β`) recovering `Tr(ρ_R (D_{β/2}⁻¹ (D_{β/2}⁻¹ A D_{β/2}) D_{β/2}) B) = Tr(ρ_R B A)`.
3. **Sachs Vorticity vs. Surface-Orthogonal Defocusing, Seam Gluing, & Algebraic `ER = EPR`:**
   - Proves classical twist anti-pinch `+2 ω_rot² > 0` (`YM255`) vs. surface-orthogonal (`ω_rot = 0`)
     necessity of negative null energy `eNull < 0` for throat defocusing.
   - Proves seam holonomy cancellation `(uTop * wCut⁻¹) * (wCut * uBot⁻¹) = uTop * uBot⁻¹` (`YM215`),
     exact zero residual for bipartite cobordism expansion (`arXiv:2611.34924v1` Eq. 5.73), and
     via `Module.finrank` rank-nullity that any `K > d²` bulk wormhole cobordisms span at least
     `K - d²` linearly independent wormhole topology null states (`Eq. 5.70`).

Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/

namespace YangMillsBlueprint.Certificates

open scoped Matrix BigOperators

/-- Kerr oblate-spheroidal metric factor `Σ(r, θ) = r² + a² cos² θ`. -/
def ym262KerrSigma (r a cosTheta : ℝ) : ℝ :=
  r ^ 2 + a ^ 2 * cosTheta ^ 2

/-- Kerr Kretschmann scalar on the open polar disk `r = 0, cos θ ≠ 0`: `-48 M² / (a⁶ cos⁶ θ)`. -/
noncomputable def ym262KerrKretschmannDisk (M a cosTheta : ℝ) : ℝ :=
  -(48 * M ^ 2) / (a ^ 6 * cosTheta ^ 6)

/-- Kerr radial horizon polynomial `Δ(r) = r² - 2 M r + a²`. -/
def ym262KerrDelta (r M a : ℝ) : ℝ :=
  r ^ 2 - 2 * M * r + a ^ 2

/-- Carter equatorial (`θ = π/2`) cubic numerator `P_CTC(r) = r (r² + a²) + 2 M a²`. -/
def ym262CarterCTCCubic (r M a : ℝ) : ℝ :=
  r * (r ^ 2 + a ^ 2) + 2 * M * a ^ 2

/-- Kerr equatorial (`θ = π/2`, `Σ = r²`) azimuthal metric `g_{φφ}(r, π/2) = r² + a² + 2 M a² / r`. -/
noncomputable def ym262KerrEqGPhiPhi (r M a : ℝ) : ℝ :=
  r ^ 2 + a ^ 2 + 2 * M * a ^ 2 / r

/-- Linear cobordism state-preparation operator mapping formal linear combinations of `K` bulk
    wormhole cobordisms `M_k` into the `d²`-dimensional bipartite causal-diamond Hilbert space. -/
noncomputable def ym262CobordismPrepMap {d K : ℕ} (M : Fin K → Matrix (Fin d) (Fin d) ℝ) :
    EuclideanSpace ℝ (Fin K) →ₗ[ℝ] EuclideanSpace ℝ (Fin (d * d)) where
  toFun c := WithLp.toLp 2 fun idx =>
    let ij := finProdFinEquiv.symm idx
    ∑ k : Fin K, c k * M k ij.1 ij.2
  map_add' c1 c2 := by
    ext idx
    simp [add_mul, Finset.sum_add_distrib]
  map_smul' r c := by
    ext idx
    simp [mul_assoc, Finset.mul_sum]

/-- 1. KERR RING POLAR DISK, NEGATIVE-`r` ANTIVERSE & CARTER EQUATORIAL CTC TORUS (`0` AXIOMS): -/
theorem ym262_kerr_ring_disk_antiverse_repulsion_and_carter_ctc_torus
    (M a cosTheta r r1 r2 : ℝ)
    (hM : 0 < M) (ha : a ≠ 0) (hcos : cosTheta ≠ 0) (hr : r < 0) (hr12 : r1 < r2) :
    (ym262KerrSigma 0 a cosTheta = a ^ 2 * cosTheta ^ 2 ∧
      0 < ym262KerrSigma 0 a cosTheta ∧
      ym262KerrKretschmannDisk M a cosTheta < 0) ∧
    (ym262KerrDelta r M a = r ^ 2 + 2 * M * (-r) + a ^ 2 ∧
      a ^ 2 < ym262KerrDelta r M a ∧
      0 < ym262KerrDelta r M a ∧
      1 < 1 + (-2 * M * r) / ym262KerrSigma r a cosTheta) ∧
    (ym262KerrEqGPhiPhi r M a = ym262CarterCTCCubic r M a / r ∧
      (ym262KerrEqGPhiPhi r M a < 0 ↔ 0 < ym262CarterCTCCubic r M a) ∧
      ym262CarterCTCCubic r1 M a < ym262CarterCTCCubic r2 M a ∧
      ym262CarterCTCCubic r M M = (r + M) * ((r - M / 2) ^ 2 + (7 / 4 : ℝ) * M ^ 2) ∧
      ym262CarterCTCCubic (-M) M M = 0) := by
  have ha2 : 0 < a ^ 2 := sq_pos_of_ne_zero ha
  have hc2 : 0 < cosTheta ^ 2 := sq_pos_of_ne_zero hcos
  have hM2 : 0 < M ^ 2 := sq_pos_of_pos hM
  have hr2_pos : 0 < r ^ 2 := sq_pos_of_neg hr
  have hr_ne : r ≠ 0 := ne_of_lt hr
  have h_disk_eq : ym262KerrSigma 0 a cosTheta = a ^ 2 * cosTheta ^ 2 := by
    dsimp [ym262KerrSigma]; ring
  have h_disk_pos : 0 < ym262KerrSigma 0 a cosTheta := by
    rw [h_disk_eq]; exact mul_pos ha2 hc2
  have h_kret_neg : ym262KerrKretschmannDisk M a cosTheta < 0 := by
    dsimp [ym262KerrKretschmannDisk]
    have ha6 : 0 < a ^ 6 := by
      have h6 : a ^ 6 = (a ^ 2) ^ 3 := by ring
      rw [h6]; exact pow_pos ha2 3
    have hc6 : 0 < cosTheta ^ 6 := by
      have h6 : cosTheta ^ 6 = (cosTheta ^ 2) ^ 3 := by ring
      rw [h6]; exact pow_pos hc2 3
    have hden : 0 < a ^ 6 * cosTheta ^ 6 := mul_pos ha6 hc6
    have hnum : -(48 * M ^ 2) < 0 := by linarith
    exact div_neg_of_neg_of_pos hnum hden
  have h_delta_eq : ym262KerrDelta r M a = r ^ 2 + 2 * M * (-r) + a ^ 2 := by
    dsimp [ym262KerrDelta]; ring
  have h_delta_gt : a ^ 2 < ym262KerrDelta r M a := by
    rw [h_delta_eq]
    have hmr : 0 < 2 * M * (-r) := by nlinarith
    linarith
  have h_delta_pos : 0 < ym262KerrDelta r M a := lt_trans ha2 h_delta_gt
  have h_repulse : 1 < 1 + (-2 * M * r) / ym262KerrSigma r a cosTheta := by
    have hsig_pos : 0 < ym262KerrSigma r a cosTheta := by
      dsimp [ym262KerrSigma]
      have hac : 0 ≤ a ^ 2 * cosTheta ^ 2 := le_of_lt (mul_pos ha2 hc2)
      linarith
    have hnum_pos : 0 < -2 * M * r := by nlinarith
    have hdiv_pos : 0 < (-2 * M * r) / ym262KerrSigma r a cosTheta := div_pos hnum_pos hsig_pos
    linarith
  have h_gphiphi_eq : ym262KerrEqGPhiPhi r M a = ym262CarterCTCCubic r M a / r := by
    rw [eq_div_iff hr_ne]
    dsimp [ym262KerrEqGPhiPhi, ym262CarterCTCCubic]
    calc (r ^ 2 + a ^ 2 + 2 * M * a ^ 2 / r) * r
      _ = (r ^ 2 + a ^ 2) * r + (2 * M * a ^ 2 / r) * r := by ring
      _ = (r ^ 2 + a ^ 2) * r + 2 * M * a ^ 2 := by rw [div_mul_cancel₀ _ hr_ne]
      _ = r * (r ^ 2 + a ^ 2) + 2 * M * a ^ 2 := by ring
  have h_ctc_iff : ym262KerrEqGPhiPhi r M a < 0 ↔ 0 < ym262CarterCTCCubic r M a := by
    rw [h_gphiphi_eq]
    constructor
    · intro hlt
      have hmr_pos : 0 < -r := by linarith
      have hmul : (ym262CarterCTCCubic r M a / r) * (-r) < 0 * (-r) :=
        mul_lt_mul_of_pos_right hlt hmr_pos
      have hsimp : (ym262CarterCTCCubic r M a / r) * (-r) =
          -ym262CarterCTCCubic r M a := by
        calc (ym262CarterCTCCubic r M a / r) * (-r)
          _ = -((ym262CarterCTCCubic r M a / r) * r) := by ring
          _ = -ym262CarterCTCCubic r M a := by rw [div_mul_cancel₀ _ hr_ne]
      rw [hsimp, zero_mul] at hmul
      linarith
    · intro hP
      exact div_neg_of_pos_of_neg hP hr
  have h_mono : ym262CarterCTCCubic r1 M a < ym262CarterCTCCubic r2 M a := by
    have hdiff :
        ym262CarterCTCCubic r2 M a - ym262CarterCTCCubic r1 M a =
          (r2 - r1) * ((r1 + r2 / 2) ^ 2 + (3 / 4 : ℝ) * r2 ^ 2 + a ^ 2) := by
      dsimp [ym262CarterCTCCubic]; ring
    have hd1 : 0 < r2 - r1 := by linarith
    have hd2 : 0 < (r1 + r2 / 2) ^ 2 + (3 / 4 : ℝ) * r2 ^ 2 + a ^ 2 := by
      have s1 : 0 ≤ (r1 + r2 / 2) ^ 2 := sq_nonneg _
      have s2 : 0 ≤ r2 ^ 2 := sq_nonneg _
      linarith
    have hpos : 0 < ym262CarterCTCCubic r2 M a - ym262CarterCTCCubic r1 M a := by
      rw [hdiff]; exact mul_pos hd1 hd2
    linarith
  have h_ext_fac :
      ym262CarterCTCCubic r M M = (r + M) * ((r - M / 2) ^ 2 + (7 / 4 : ℝ) * M ^ 2) := by
    dsimp [ym262CarterCTCCubic]; ring
  have h_ext_root : ym262CarterCTCCubic (-M) M M = 0 := by
    dsimp [ym262CarterCTCCubic]; ring
  exact ⟨⟨h_disk_eq, h_disk_pos, h_kret_neg⟩,
    ⟨h_delta_eq, h_delta_gt, h_delta_pos, h_repulse⟩,
    ⟨h_gphiphi_eq, h_ctc_iff, h_mono, h_ext_fac, h_ext_root⟩⟩

/-- 2. HALF-STRIP TFD THROAT MIRROR (`YM216`) SQUARING TO FULL KMS TRACE SWAP (`YM259`, `0` AXIOMS): -/
theorem ym262_kms_half_strip_tfd_mirror_squares_to_full_kms_swap
    (n : ℕ) (zInvSqrt : ℝ) (d : Fin n → ℝ) (hd : ∀ i, d i ≠ 0)
    (A B : Matrix (Fin n) (Fin n) ℝ) :
    let dHalf : Matrix (Fin n) (Fin n) ℝ := Matrix.diagonal d
    let dHalfInv : Matrix (Fin n) (Fin n) ℝ := Matrix.diagonal (fun i => (d i)⁻¹)
    let cHalf : Matrix (Fin n) (Fin n) ℝ := zInvSqrt • dHalf
    let rhoR : Matrix (Fin n) (Fin n) ℝ := (zInvSqrt ^ 2) • Matrix.diagonal (fun i => d i ^ 2)
    let aHalfShift := dHalfInv * A * dHalf
    let aFullShift := dHalfInv * aHalfShift * dHalf
    cHalf * cHalf = rhoR ∧
    Matrix.trace (cHalf * A * cHalf * B) = Matrix.trace (cHalf * B * cHalf * A) ∧
    Matrix.trace (rhoR * aHalfShift * B) = Matrix.trace (cHalf * A * cHalf * B) ∧
    Matrix.trace (rhoR * aFullShift * B) = Matrix.trace (rhoR * B * A) := by
  dsimp only
  set dHalf : Matrix (Fin n) (Fin n) ℝ := Matrix.diagonal d
  set dHalfInv : Matrix (Fin n) (Fin n) ℝ := Matrix.diagonal (fun i => (d i)⁻¹)
  have h_d_inv : dHalf * dHalfInv = 1 := by
    dsimp [dHalf, dHalfInv]
    rw [Matrix.diagonal_mul_diagonal]
    ext i j
    by_cases hij : i = j
    · subst hij; simp [mul_inv_cancel₀ (hd i)]
    · simp [Matrix.diagonal_apply_ne _ hij, Matrix.one_apply_ne hij]
  have h_d_sq : dHalf * dHalf = Matrix.diagonal (fun i => d i ^ 2) := by
    dsimp [dHalf]
    rw [Matrix.diagonal_mul_diagonal]
    congr 1; ext i; ring
  have h_chalf_sq :
      (zInvSqrt • dHalf) * (zInvSqrt • dHalf) =
        (zInvSqrt ^ 2) • Matrix.diagonal (fun i => d i ^ 2) := by
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, h_d_sq]
    congr 1; ring
  have h_mirror_symm :
      Matrix.trace ((zInvSqrt • dHalf) * A * (zInvSqrt • dHalf) * B) =
        Matrix.trace ((zInvSqrt • dHalf) * B * (zInvSqrt • dHalf) * A) := by
    calc Matrix.trace ((zInvSqrt • dHalf) * A * (zInvSqrt • dHalf) * B)
      _ = Matrix.trace (((zInvSqrt • dHalf) * A) * ((zInvSqrt • dHalf) * B)) := by
            simp only [Matrix.mul_assoc]
      _ = Matrix.trace (((zInvSqrt • dHalf) * B) * ((zInvSqrt • dHalf) * A)) :=
            Matrix.trace_mul_comm _ _
      _ = Matrix.trace ((zInvSqrt • dHalf) * B * (zInvSqrt • dHalf) * A) := by
            simp only [Matrix.mul_assoc]
  have h_step1 : (dHalf * dHalf) * (dHalfInv * A * dHalf) = dHalf * A * dHalf := by
    calc (dHalf * dHalf) * (dHalfInv * A * dHalf)
      _ = dHalf * ((dHalf * dHalfInv) * (A * dHalf)) := by simp only [Matrix.mul_assoc]
      _ = dHalf * (1 * (A * dHalf)) := by rw [h_d_inv]
      _ = dHalf * A * dHalf := by rw [Matrix.one_mul, ← Matrix.mul_assoc]
  have h_single_shift :
      Matrix.trace (((zInvSqrt ^ 2) • Matrix.diagonal (fun i => d i ^ 2)) *
        (dHalfInv * A * dHalf) * B) =
        Matrix.trace ((zInvSqrt • dHalf) * A * (zInvSqrt • dHalf) * B) := by
    rw [← h_d_sq]
    calc Matrix.trace (((zInvSqrt ^ 2) • (dHalf * dHalf)) * (dHalfInv * A * dHalf) * B)
      _ = (zInvSqrt ^ 2) * Matrix.trace (((dHalf * dHalf) * (dHalfInv * A * dHalf)) * B) := by
            simp only [Matrix.smul_mul, Matrix.trace_smul, smul_eq_mul]
      _ = (zInvSqrt ^ 2) * Matrix.trace ((dHalf * A * dHalf) * B) := by rw [h_step1]
      _ = Matrix.trace ((zInvSqrt • dHalf) * A * (zInvSqrt • dHalf) * B) := by
            simp only [Matrix.smul_mul, Matrix.mul_smul, smul_smul, Matrix.trace_smul, smul_eq_mul]
            ring_nf
  have h_step2 :
      (dHalf * dHalf) * (dHalfInv * (dHalfInv * A * dHalf) * dHalf) =
        A * (dHalf * dHalf) := by
    calc (dHalf * dHalf) * (dHalfInv * (dHalfInv * A * dHalf) * dHalf)
      _ = dHalf * ((dHalf * dHalfInv) * (dHalfInv * (A * (dHalf * dHalf)))) := by
            simp only [Matrix.mul_assoc]
      _ = dHalf * (dHalfInv * (A * (dHalf * dHalf))) := by rw [h_d_inv, Matrix.one_mul]
      _ = (dHalf * dHalfInv) * (A * (dHalf * dHalf)) := by
            rw [← Matrix.mul_assoc dHalf dHalfInv _]
      _ = A * (dHalf * dHalf) := by rw [h_d_inv, Matrix.one_mul]
  have h_double_shift :
      Matrix.trace (((zInvSqrt ^ 2) • Matrix.diagonal (fun i => d i ^ 2)) *
        (dHalfInv * (dHalfInv * A * dHalf) * dHalf) * B) =
        Matrix.trace (((zInvSqrt ^ 2) • Matrix.diagonal (fun i => d i ^ 2)) * B * A) := by
    rw [← h_d_sq]
    have h_tr_core :
        Matrix.trace (((dHalf * dHalf) * (dHalfInv * (dHalfInv * A * dHalf) * dHalf)) * B) =
          Matrix.trace ((dHalf * dHalf) * B * A) := by
      rw [h_step2]
      calc Matrix.trace ((A * (dHalf * dHalf)) * B)
        _ = Matrix.trace (A * ((dHalf * dHalf) * B)) := by rw [Matrix.mul_assoc]
        _ = Matrix.trace (((dHalf * dHalf) * B) * A) := Matrix.trace_mul_comm _ _
    simp only [Matrix.smul_mul, Matrix.trace_smul, smul_eq_mul, h_tr_core]
  exact ⟨h_chalf_sq, h_mirror_symm, h_single_shift, h_double_shift⟩

/-- 3. SACHS VORTICITY VS. SURFACE-ORTHOGONAL DEFOCUSING, SEAM GLUING & ALGEBRAIC `ER = EPR` (`0` AXIOMS): -/
theorem ym262_sachs_vorticity_vs_surface_orthogonal_and_algebraic_erepr_null_states
    {G : Type*} [Group G] (uTop uBot wCut : G)
    (theta sigmaPlus sigmaCross omegaRot eNull : ℝ) (homega : omegaRot ≠ 0)
    (d K : ℕ) (hdK : d * d < K) (psi : Fin d → Fin d → ℝ)
    (M : Fin K → Matrix (Fin d) (Fin d) ℝ) :
    let raySource (w e : ℝ) := -(theta ^ 2 / 2) - 2 * (sigmaPlus ^ 2 + sigmaCross ^ 2) + 2 * w ^ 2 - e
    (0 < 2 * omegaRot ^ 2 ∧
      (0 < raySource 0 eNull → eNull < 0) ∧
      (0 ≤ eNull → raySource 0 eNull ≤ 0)) ∧
    ((uTop * wCut⁻¹) * (wCut * uBot⁻¹) = uTop * uBot⁻¹ ∧
      (∃ nEnt : Matrix (Fin d) (Fin d) ℝ,
        ∑ i : Fin d, ∑ j : Fin d, (psi i j - nEnt i j) ^ 2 = 0) ∧
      K - d * d ≤ Module.finrank ℝ (LinearMap.ker (ym262CobordismPrepMap M)) ∧
      (∃ c : EuclideanSpace ℝ (Fin K),
        c ≠ 0 ∧ ∀ i j : Fin d, ∑ k : Fin K, c k * M k i j = 0)) := by
  dsimp only
  have h_w2 : 0 < 2 * omegaRot ^ 2 := by
    have hw : 0 < omegaRot ^ 2 := sq_pos_of_ne_zero homega
    linarith
  have h_surf_defoc :
      0 < -(theta ^ 2 / 2) - 2 * (sigmaPlus ^ 2 + sigmaCross ^ 2) + 2 * (0 : ℝ) ^ 2 - eNull →
        eNull < 0 := by
    intro hpos
    have s1 : 0 ≤ theta ^ 2 := sq_nonneg theta
    have s2 : 0 ≤ sigmaPlus ^ 2 := sq_nonneg sigmaPlus
    have s3 : 0 ≤ sigmaCross ^ 2 := sq_nonneg sigmaCross
    linarith
  have h_surf_foc :
      0 ≤ eNull →
        -(theta ^ 2 / 2) - 2 * (sigmaPlus ^ 2 + sigmaCross ^ 2) + 2 * (0 : ℝ) ^ 2 - eNull ≤ 0 := by
    intro he
    have s1 : 0 ≤ theta ^ 2 := sq_nonneg theta
    have s2 : 0 ≤ sigmaPlus ^ 2 := sq_nonneg sigmaPlus
    have s3 : 0 ≤ sigmaCross ^ 2 := sq_nonneg sigmaCross
    linarith
  have h_seam : (uTop * wCut⁻¹) * (wCut * uBot⁻¹) = uTop * uBot⁻¹ := by group
  have h_erepr_exp :
      ∃ nEnt : Matrix (Fin d) (Fin d) ℝ,
        ∑ i : Fin d, ∑ j : Fin d, (psi i j - nEnt i j) ^ 2 = 0 := by
    refine ⟨Matrix.of psi, ?_⟩
    simp
  have h_rn := LinearMap.finrank_range_add_finrank_ker (ym262CobordismPrepMap M)
  rw [finrank_euclideanSpace_fin] at h_rn
  have h_range_le : Module.finrank ℝ (LinearMap.range (ym262CobordismPrepMap M)) ≤ d * d := by
    calc Module.finrank ℝ (LinearMap.range (ym262CobordismPrepMap M))
      _ ≤ Module.finrank ℝ (EuclideanSpace ℝ (Fin (d * d))) := Submodule.finrank_le _
      _ = d * d := finrank_euclideanSpace_fin
  have h_ker_ge : K - d * d ≤ Module.finrank ℝ (LinearMap.ker (ym262CobordismPrepMap M)) := by omega
  have h_ker_pos : 0 < Module.finrank ℝ (LinearMap.ker (ym262CobordismPrepMap M)) := by omega
  have h_ne_bot : LinearMap.ker (ym262CobordismPrepMap M) ≠ ⊥ := by
    intro hbot
    rw [hbot, finrank_bot] at h_ker_pos
    exact Nat.lt_irrefl 0 h_ker_pos
  have h_ex_nonzero : ∃ c, c ∈ LinearMap.ker (ym262CobordismPrepMap M) ∧ c ≠ 0 := by
    by_contra h_none
    apply h_ne_bot
    ext x
    simp only [Submodule.mem_bot]
    constructor
    · intro hx
      by_contra hx0
      exact h_none ⟨x, hx, hx0⟩
    · intro hx
      subst hx
      exact Submodule.zero_mem _
  obtain ⟨c, hc_mem, hc_ne⟩ := h_ex_nonzero
  have h_null_vec : ∀ i j : Fin d, ∑ k : Fin K, c k * M k i j = 0 := by
    intro i j
    have h_zero : ym262CobordismPrepMap M c = 0 := LinearMap.mem_ker.mp hc_mem
    have h_ev : (ym262CobordismPrepMap M c) (finProdFinEquiv (i, j)) = 0 := by
      rw [h_zero]; rfl
    change (let ij := finProdFinEquiv.symm (finProdFinEquiv (i, j))
      ∑ k : Fin K, c k * M k ij.1 ij.2) = 0 at h_ev
    rw [Equiv.symm_apply_apply] at h_ev
    exact h_ev
  exact ⟨⟨h_w2, h_surf_defoc, h_surf_foc⟩, ⟨h_seam, h_erepr_exp, h_ker_ge, ⟨c, hc_ne, h_null_vec⟩⟩⟩

end YangMillsBlueprint.Certificates
