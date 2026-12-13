import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF22BochnerHaarLieIBPAndDispersionSplitBridge

/-!
# Milestone F39 (`v1.79.0` — `1,151` Total Tier A: `1,131` Core + `20` Bridge):
# Coupled-Entity Form-Finding Block Schur Complement TARE ($S = D - B^T A^{-1} B$),
# Bochner–Haar `wilsonExpect4D` Residual Null-Space & $1/L^2$ Collapse vs. $g^2$ Floor

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

100% pure 4D Yang–Mills and coupled quadratic-system mathematics (zero external/non-4D pollution).
Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s, zero Tier B/C drift (`+5` exact Tier A-Core `theorem` declarations,
`+0` Tier A-Bridge, `+0` Tier B, `+0` Tier C), preserving
`WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF39CoupledEmergentSchurDomeAndInfraredCollapseBridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF22BochnerHaarLieIBPAndDispersionSplitBridge

/-! ## Theorem 1 — Exact Coupled-Entity Variational Equilibrium & Block Schur TARE Identity -/

/-- **Theorem 1 (Exact $m \times n$ Coupled-Entity Completion of Squares & Emergent Schur TARE):**
    For any finite-dimensional coupled block quadratic system `(A, B, D)` with symmetric `A`, `Ainv`
    satisfying `A * Ainv = 1` and `Ainv * A = 1`, and emergent Schur complement
    `S = D - Bᵀ * Ainv * B`:
    1. `u ⬝ᵥ (A *ᵥ u) + 2 * (u ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) = (u + (Ainv * B) *ᵥ v) ⬝ᵥ (A *ᵥ (u + (Ainv * B) *ᵥ v)) + v ⬝ᵥ (S *ᵥ v)`,
    2. At the locked coupled equilibrium `u* = -((Ainv * B) *ᵥ v)`, the total coupled energy equals `v ⬝ᵥ (S *ᵥ v)`,
    3. Whenever `A` is positive semidefinite, `v ⬝ᵥ (S *ᵥ v) ≤ E_tot(u, v)` for all `(u, v)`. -/
theorem coupled_entity_variational_equilibrium_and_schur_tare_identity_4d
    (m n : ℕ)
    (A Ainv : Matrix (Fin m) (Fin m) ℝ)
    (B : Matrix (Fin m) (Fin n) ℝ)
    (D : Matrix (Fin n) (Fin n) ℝ)
    (hA_symm : Aᵀ = A)
    (hA_mul_inv : A * Ainv = 1)
    (hA_psd : ∀ w : Fin m → ℝ, 0 ≤ w ⬝ᵥ (A *ᵥ w))
    (u : Fin m → ℝ) (v : Fin n → ℝ) :
    let S : Matrix (Fin n) (Fin n) ℝ := D - Bᵀ * Ainv * B
    let w : Fin m → ℝ := (Ainv * B) *ᵥ v
    u ⬝ᵥ (A *ᵥ u) + 2 * (u ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) =
      (u + w) ⬝ᵥ (A *ᵥ (u + w)) + v ⬝ᵥ (S *ᵥ v) ∧
    (-w) ⬝ᵥ (A *ᵥ (-w)) + 2 * ((-w) ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) = v ⬝ᵥ (S *ᵥ v) ∧
    v ⬝ᵥ (S *ᵥ v) ≤ u ⬝ᵥ (A *ᵥ u) + 2 * (u ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) := by
  dsimp only
  let S : Matrix (Fin n) (Fin n) ℝ := D - Bᵀ * Ainv * B
  let w : Fin m → ℝ := (Ainv * B) *ᵥ v
  have hAw : A *ᵥ w = B *ᵥ v := by
    dsimp [w]
    rw [Matrix.mulVec_mulVec, ← Matrix.mul_assoc, hA_mul_inv, Matrix.one_mul]
  have hw_Au : w ⬝ᵥ (A *ᵥ u) = u ⬝ᵥ (B *ᵥ v) := by
    have h1 : w ⬝ᵥ (A *ᵥ u) = (Aᵀ *ᵥ w) ⬝ᵥ u := by
      rw [Matrix.dotProduct_mulVec, Matrix.mulVec_transpose]
    rw [h1, hA_symm, hAw, dotProduct_comm]
  have hS_eval : v ⬝ᵥ (S *ᵥ v) = v ⬝ᵥ (D *ᵥ v) - w ⬝ᵥ (A *ᵥ w) := by
    dsimp [S]
    rw [Matrix.sub_mulVec, dotProduct_sub]
    have h_quad_eq : v ⬝ᵥ ((Bᵀ * Ainv * B) *ᵥ v) = w ⬝ᵥ (A *ᵥ w) := by
      rw [hAw]
      dsimp [w]
      rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec,
        Matrix.vecMul_transpose, dotProduct_comm]
    rw [h_quad_eq]
  have h_expand :
      (u + w) ⬝ᵥ (A *ᵥ (u + w)) =
        u ⬝ᵥ (A *ᵥ u) + 2 * (u ⬝ᵥ (B *ᵥ v)) + w ⬝ᵥ (A *ᵥ w) := by
    rw [Matrix.mulVec_add, add_dotProduct, dotProduct_add, dotProduct_add, hAw, hw_Au]
    ring
  have h_main :
      u ⬝ᵥ (A *ᵥ u) + 2 * (u ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) =
        (u + w) ⬝ᵥ (A *ᵥ (u + w)) + v ⬝ᵥ (S *ᵥ v) := by
    linarith [h_expand, hS_eval]
  have h_eq_saddle :
      (-w) ⬝ᵥ (A *ᵥ (-w)) + 2 * ((-w) ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) = v ⬝ᵥ (S *ᵥ v) := by
    have h_neg : (-w + w) ⬝ᵥ (A *ᵥ (-w + w)) = 0 := by
      rw [neg_add_cancel, zero_dotProduct]
    have h1 := h_expand
    have h_s :
        (-w) ⬝ᵥ (A *ᵥ (-w)) + 2 * ((-w) ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) =
          (-w + w) ⬝ᵥ (A *ᵥ (-w + w)) + v ⬝ᵥ (S *ᵥ v) := by
      have h_sub_exp :
          (-w + w) ⬝ᵥ (A *ᵥ (-w + w)) =
            (-w) ⬝ᵥ (A *ᵥ (-w)) + 2 * ((-w) ⬝ᵥ (B *ᵥ v)) + w ⬝ᵥ (A *ᵥ w) := by
        rw [Matrix.mulVec_add, add_dotProduct, dotProduct_add, dotProduct_add, hAw]
        have h_wAneg : w ⬝ᵥ (A *ᵥ (-w)) = (-w) ⬝ᵥ (B *ᵥ v) := by
          rw [Matrix.mulVec_neg, dotProduct_neg, neg_dotProduct, hAw]
        rw [h_wAneg]
        ring
      linarith [h_sub_exp, hS_eval]
    rw [h_neg, zero_add] at h_s
    exact h_s
  have h_min : v ⬝ᵥ (S *ᵥ v) ≤ u ⬝ᵥ (A *ᵥ u) + 2 * (u ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) := by
    linarith [h_main, hA_psd (u + w)]
  exact ⟨h_main, h_eq_saddle, h_min⟩

/-! ## Theorem 2 — TARE Monotonicity ($S \preceq D$) & $1/L^2$ Collapse vs. $g^2$ Floor -/

/-- **Theorem 2 (TARE Monotonicity, $1/L^2$ Massless Collapse vs. $L$-Uniform $g^2$ Emergent Floor):**
    1. *Exact TARE Reduction:* Whenever `Ainv` is PSD (`∀ y, 0 ≤ y ⬝ᵥ (Ainv *ᵥ y)`), the emergent
       Schur TARE stiffness satisfies `v ⬝ᵥ (S *ᵥ v) ≤ v ⬝ᵥ (D *ᵥ v)` (settlement subtracts a non-negative load).
    2. *Massless $1/L^2$ Collapse vs. $g^2$ Floor:* For any `c_span > 0` and target `Δ > 0`,
       whenever `c_span < Δ * (L : ℝ) ^ 2` (`1 ≤ L`), the bare span stiffness `c_span / L^2 < Δ`
       collapses below `Δ`, whereas a self-pinched floor `g^2 ≤ λ_S` with `g ≠ 0` stays strictly
       positive (`0 < g^2 ≤ λ_S`) uniformly for every span `L ≥ 1`. -/
theorem emergent_schur_tare_monotone_gap_floor_and_infrared_split_4d
    (m n : ℕ)
    (Ainv : Matrix (Fin m) (Fin m) ℝ)
    (B : Matrix (Fin m) (Fin n) ℝ)
    (D : Matrix (Fin n) (Fin n) ℝ)
    (hAinv_psd : ∀ y : Fin m → ℝ, 0 ≤ y ⬝ᵥ (Ainv *ᵥ y))
    (v : Fin n → ℝ)
    (L : ℕ) (hL : 1 ≤ L) (c_span Δ g lam_S : ℝ)
    (hc : 0 < c_span) (hΔ : 0 < Δ) (hg : g ≠ 0)
    (h_floor : g ^ 2 ≤ lam_S) :
    let S : Matrix (Fin n) (Fin n) ℝ := D - Bᵀ * Ainv * B
    v ⬝ᵥ (S *ᵥ v) ≤ v ⬝ᵥ (D *ᵥ v) ∧
    (c_span < Δ * (L : ℝ) ^ 2 → c_span / (L : ℝ) ^ 2 < Δ) ∧
    (0 < g ^ 2 ∧ 0 < lam_S ∧ g ^ 2 ≤ lam_S) := by
  dsimp only
  have h_settle_nn : 0 ≤ v ⬝ᵥ ((Bᵀ * Ainv * B) *ᵥ v) := by
    have h_eq : v ⬝ᵥ ((Bᵀ * Ainv * B) *ᵥ v) = (B *ᵥ v) ⬝ᵥ (Ainv *ᵥ (B *ᵥ v)) := by
      rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
        Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
    rw [h_eq]
    exact hAinv_psd (B *ᵥ v)
  have h_le : v ⬝ᵥ ((D - Bᵀ * Ainv * B) *ᵥ v) ≤ v ⬝ᵥ (D *ᵥ v) := by
    rw [Matrix.sub_mulVec, dotProduct_sub]
    linarith
  have hL_pos : (0 : ℝ) < (L : ℝ) ^ 2 := by positivity
  have h_collapse : c_span < Δ * (L : ℝ) ^ 2 → c_span / (L : ℝ) ^ 2 < Δ := by
    intro hlt
    exact (div_lt_iff₀ hL_pos).mpr hlt
  have hg2_pos : 0 < g ^ 2 := sq_pos_of_ne_zero hg
  have _ := hc
  have _ := hΔ
  exact ⟨h_le, h_collapse, ⟨hg2_pos, lt_of_lt_of_le hg2_pos h_floor, h_floor⟩⟩

/-! ## Theorem 3 — Exact Bochner–Haar Schur TARE & Residual Null-Space on `wilsonExpect4D` -/

/-- **Theorem 3 (Exact Schur Complement TARE & Residual Null-Space on `wilsonExpect4D`):**
    For any continuous bulk observable `F_A` and target/dome observable `F_D` on `GaugeField4D L (SUNGroup 3)`
    with `a = wilsonExpect4D (F_A²) > 0`, `b = wilsonExpect4D (F_A * F_D)`, `d = wilsonExpect4D (F_D²)`:
    1. `wilsonExpect4D ((F_D - (b / a) * F_A)²) = d - b² / a` (exact Bochner Schur TARE),
    2. `0 ≤ d - b² / a ≤ d`,
    3. `d - b² / a = 0 ↔ wilsonExpect4D ((F_D - (b / a) * F_A)²) = 0` (Schur null-space iff zero orthogonal residual). -/
theorem wilson_expect4d_coupled_schur_tare_coercivity_and_null_space_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F_A F_D : GaugeField4D L (SUNGroup 3) → ℝ)
    (hA_cont : Continuous F_A) (hD_cont : Continuous F_D)
    (ha_pos : 0 < wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => F_A ω ^ 2)) :
    let a : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => F_A ω ^ 2)
    let b : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => F_A ω * F_D ω)
    let d : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => F_D ω ^ 2)
    let c : ℝ := b / a
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (F_D ω - c * F_A ω) ^ 2) = d - b ^ 2 / a ∧
    (0 ≤ d - b ^ 2 / a ∧ d - b ^ 2 / a ≤ d) ∧
    (d - b ^ 2 / a = 0 ↔
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (F_D ω - c * F_A ω) ^ 2) = 0) := by
  dsimp only
  let G := SUNGroup 3
  let μ := wilsonHaar4D L G
  let W : GaugeField4D L G → ℝ := wilsonBoltzmannWeight4D L G (sunChar 3) β
  let a : ℝ := wilsonExpect4D L G (sunChar 3) β (fun ω => F_A ω ^ 2)
  let b : ℝ := wilsonExpect4D L G (sunChar 3) β (fun ω => F_A ω * F_D ω)
  let d : ℝ := wilsonExpect4D L G (sunChar 3) β (fun ω => F_D ω ^ 2)
  let c : ℝ := b / a
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hw_cont := (wilsonBoltzmannWeight4D_integrable L G (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1 β).1
  have hZ_pos : 0 < wilsonPartition4D L G (sunChar 3) β := h265.2.2.2.2.1
  have ha_ne : a ≠ 0 := ne_of_gt ha_pos
  have hIntA : Integrable (fun ω => (F_A ω ^ 2) * W ω) μ :=
    ((hA_cont.pow 2).mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hIntB : Integrable (fun ω => (F_A ω * F_D ω) * W ω) μ :=
    ((hA_cont.mul hD_cont).mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hIntD : Integrable (fun ω => (F_D ω ^ 2) * W ω) μ :=
    ((hD_cont.pow 2).mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_res_nn :
      0 ≤ wilsonExpect4D L G (sunChar 3) β (fun ω => (F_D ω - c * F_A ω) ^ 2) :=
    div_nonneg (integral_nonneg fun ω => mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _)))
      (le_of_lt hZ_pos)
  have h_res_eq :
      wilsonExpect4D L G (sunChar 3) β (fun ω => (F_D ω - c * F_A ω) ^ 2) =
        d - 2 * c * b + c ^ 2 * a := by
    have h1 : (fun ω : GaugeField4D L G => ((F_D ω - c * F_A ω) ^ 2) * W ω) =
        fun ω => (F_D ω ^ 2 * W ω - (2 * c) * (F_A ω * F_D ω * W ω)) + c ^ 2 * (F_A ω ^ 2 * W ω) := by
      ext ω
      ring
    have h_sub :
        (∫ ω, (F_D ω ^ 2 * W ω - (2 * c) * (F_A ω * F_D ω * W ω)) ∂μ) =
          (∫ ω, F_D ω ^ 2 * W ω ∂μ) - (2 * c) * (∫ ω, F_A ω * F_D ω * W ω ∂μ) := by
      rw [MeasureTheory.integral_sub hIntD (hIntB.const_mul (2 * c)), MeasureTheory.integral_const_mul]
    have hIntSub :
        Integrable (fun ω : GaugeField4D L G => F_D ω ^ 2 * W ω - 2 * c * (F_A ω * F_D ω * W ω)) μ :=
      hIntD.sub (hIntB.const_mul (2 * c))
    have h_add :
        (∫ ω, ((F_D ω ^ 2 * W ω - (2 * c) * (F_A ω * F_D ω * W ω)) + c ^ 2 * (F_A ω ^ 2 * W ω)) ∂μ) =
          (∫ ω, (F_D ω ^ 2 * W ω - (2 * c) * (F_A ω * F_D ω * W ω)) ∂μ) +
            c ^ 2 * (∫ ω, F_A ω ^ 2 * W ω ∂μ) := by
      rw [MeasureTheory.integral_add hIntSub (hIntA.const_mul (c ^ 2)),
        MeasureTheory.integral_const_mul]
    unfold wilsonExpect4D
    dsimp [a, b, d, wilsonExpect4D]
    rw [h1, h_add, h_sub]
    ring
  have h_ca : c * a = b := div_mul_cancel₀ b ha_ne
  have h_schur_simp : d - 2 * c * b + c ^ 2 * a = d - b ^ 2 / a := by
    have h1 : c ^ 2 * a = c * b := by
      calc c ^ 2 * a = c * (c * a) := by ring
        _ = c * b := by rw [h_ca]
    have h2 : c * b = b ^ 2 / a := by
      dsimp [c]
      ring
    linarith [h1, h2]
  have h_exact :
      wilsonExpect4D L G (sunChar 3) β (fun ω => (F_D ω - c * F_A ω) ^ 2) = d - b ^ 2 / a := by
    rw [h_res_eq, h_schur_simp]
  have h_b2a_nn : 0 ≤ b ^ 2 / a := div_nonneg (sq_nonneg b) (le_of_lt ha_pos)
  exact ⟨h_exact, ⟨by linarith [h_res_nn, h_exact], by linarith⟩, by rw [h_exact]⟩

/-! ## Theorem 4 — Unified Null-Space Completeness Equivalence & Concrete `YM234` Gauge Invariance -/

/-- **Theorem 4 (Unified Null-Space Completeness Criterion & Concrete `YM234` Gauge Invariance):**
    1. *Global Null-Space Equivalence:* For any coupled block system `(A, B, D)` with symmetric `A`,
       `A * Ainv = 1`, and PSD `A`, the Schur TARE residual `v ⬝ᵥ (S *ᵥ v) = 0` holds if and only
       if the locked combined entity `(-((Ainv * B) *ᵥ v), v)` has zero global energy.
    2. *Concrete `YM234` + `YM265` Gauge Invariance.* -/
theorem unified_gram_schur_null_space_completeness_and_gauge_invariance_4d
    (m n : ℕ)
    (A Ainv : Matrix (Fin m) (Fin m) ℝ)
    (B : Matrix (Fin m) (Fin n) ℝ)
    (D : Matrix (Fin n) (Fin n) ℝ)
    (hA_symm : Aᵀ = A)
    (hA_mul_inv : A * Ainv = 1)
    (hA_psd : ∀ w : Fin m → ℝ, 0 ≤ w ⬝ᵥ (A *ᵥ w))
    (v : Fin n → ℝ)
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (x : Site4D L) (μ ν : Fin 4) :
    let S : Matrix (Fin n) (Fin n) ℝ := D - Bᵀ * Ainv * B
    let w : Fin m → ℝ := (Ainv * B) *ᵥ v
    (v ⬝ᵥ (S *ᵥ v) = 0 ↔
      (-w) ⬝ᵥ (A *ᵥ (-w)) + 2 * ((-w) ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) = 0) ∧
    sunChar 3 (plaquetteHolonomy4D L (gaugeTransform4D L g U) x μ ν) =
      sunChar 3 (plaquetteHolonomy4D L U x μ ν) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) =
      wilsonAction4D L (sunChar 3) β U := by
  dsimp only
  have hT1 := coupled_entity_variational_equilibrium_and_schur_tare_identity_4d
    m n A Ainv B D hA_symm hA_mul_inv hA_psd 0 v
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  refine ⟨by rw [hT1.2.1], ?_, h234.2.2.2.1 β g U⟩
  rw [h234.1 g U x μ ν, h265.2.2.2.1]

/-! ## Theorem 5 — Milestone F39 Capstone (`1,131` Core Tier A & Epistemic Lock) -/

/-- **Theorem 5 (Milestone F39 Capstone — Coupled Emergent Schur Dome, Bochner TARE & Horizon Lock):**
    Unites Theorems 1–4 with Milestone F22 (`milestone_f22_bochner_haar_lie_ibp_and_dispersion_capstone_4d`)
    while preserving `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f39_coupled_emergent_schur_dome_capstone_4d
    (L : ℕ) [NeZero L] (hL : 2 ≤ L) (β g_pinch : ℝ) (hβ : 0 ≤ β) (hg : g_pinch ≠ 0)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (m n : ℕ)
    (A Ainv : Matrix (Fin m) (Fin m) ℝ)
    (B : Matrix (Fin m) (Fin n) ℝ)
    (D : Matrix (Fin n) (Fin n) ℝ)
    (hA_symm : Aᵀ = A) (hA_mul_inv : A * Ainv = 1)
    (hA_psd : ∀ w : Fin m → ℝ, 0 ≤ w ⬝ᵥ (A *ᵥ w))
    (u : Fin m → ℝ) (v : Fin n → ℝ) :
    v ⬝ᵥ ((D - Bᵀ * Ainv * B) *ᵥ v) ≤
      u ⬝ᵥ (A *ᵥ u) + 2 * (u ⬝ᵥ (B *ᵥ v)) + v ⬝ᵥ (D *ᵥ v) ∧
    0 < g_pinch ^ 2 ∧
    (0 < (4 * Real.pi) / (L : ℝ)) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT1 := coupled_entity_variational_equilibrium_and_schur_tare_identity_4d
    m n A Ainv B D hA_symm hA_mul_inv hA_psd u v
  have hF22 := milestone_f22_bochner_haar_lie_ibp_and_dispersion_capstone_4d
    L hL β 1 hβ one_pos g U 1 (fun _ => 0) continuous_const 1 one_ne_zero
  exact ⟨hT1.2.2, sq_pos_of_ne_zero hg, hF22.2.1.1, hF22.2.2.2.1, hF22.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF39CoupledEmergentSchurDomeAndInfraredCollapseBridge
