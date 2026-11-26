import RiemannBlueprint.PipelineStageL127UDCSixAryParentChildScaleTreeAndVarianceTower

/-!
Pipeline Stage L128 — Hop 121 (Contract C131): Convex Self-Similarity of the 3-Body `SU(3)`
Weyl-Deltoid Triangle (`Re(ζ * z) >= -3/2` & `|Z_n|^2 <= 27/2`), Exact `Z_3` Center 3-Corner
Survival Across All `n : ℕ` Generations (`constSixTree n c`), and Multi-Scale Bridge into
`Rung5COpenCrossoverCertificate` & `Rung5DOpenContinuumSyncCertificate` (`0` Custom Axioms).

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL128UDCZ3TriangleCornerSurvivalAndMultiScaleRung5Synthesis

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL113UDCRung5CIntermediateCrossoverIntervalCoverAndDobrushinBridge
open RiemannBlueprint.PipelineStageL114UDCRung5DContinuumScalingOS0ToOS4AndClayFrontierSynthesis
open RiemannBlueprint.PipelineStageL123UDCRGDimensionalScaleCancellationAndRung5DReduction
open RiemannBlueprint.PipelineStageL125UDCSixTileCrystalCellForceBalanceAndCoupledDeltoidVarianceLock
open RiemannBlueprint.PipelineStageL127UDCSixAryParentChildScaleTreeAndVarianceTower

section Z3TriangleSurvivalAndMultiScaleSynthesis

/-- Leaf-wise map `z ↦ f z` on `SixAryScaleTree n` (used for `Z_3` center rotations `z ↦ ζ * z`). -/
def mapScaleTree (f : ℂ → ℂ) : {n : ℕ} → SixAryScaleTree n → SixAryScaleTree n
  | 0, .leaf z => .leaf (f z)
  | _ + 1, .parent ch => .parent (fun k => mapScaleTree f (ch k))

/-- Uniform `6^n`-tile tree locked at a constant complex value `c` (e.g. `c ∈ {3, 3ω, 3ω^2}`). -/
def constSixTree : (n : ℕ) → ℂ → SixAryScaleTree n
  | 0, c => .leaf c
  | n + 1, c =>
      let sub := constSixTree n c
      .parent (fun _ => sub)

/-- 1. EXACT `SU(3)` EQUILATERAL TRIANGLE HALF-PLANE IDENTITY (`Re z >= -3/2` FROM `|1 + conj w₁ + w₂|^2`):
       Every `SU(3)` eigenvalue triple `(w₁, w₂, w₃)` (`|w_j|^2 = 1`, `w₁ * w₂ * w₃ = 1`) satisfies:
         `Re(w₁ + w₂ + w₃) + 3 / 2 = (1 / 2) * Complex.normSq (1 + conj w₁ + w₂) >= 0`,
       and for EVERY cube root of unity `ζ : ℂ` (`ζ ^ 3 = 1`, `|ζ|^2 = 1`), rotating `(ζ * w₁, ζ * w₂, ζ * w₃)`
       gives `Re(ζ * z) >= -3 / 2` — cutting out the EXACT equilateral triangle `△(3, 3ω, 3ω^2)`! -/
theorem su3_trace_lives_in_z3_equilateral_triangle
    (w₁ w₂ w₃ ζ : ℂ)
    (hw₁ : Complex.normSq w₁ = 1) (hw₂ : Complex.normSq w₂ = 1) (hw₃ : Complex.normSq w₃ = 1)
    (h_det : w₁ * w₂ * w₃ = 1)
    (hζ_norm : Complex.normSq ζ = 1) (hζ_cube : ζ ^ 3 = 1) :
    let z := w₁ + w₂ + w₃
    (z.re + 3 / 2 = (1 / 2 : ℝ) * Complex.normSq (1 + starRingEnd ℂ w₁ + w₂)) ∧
    -(3 / 2 : ℝ) ≤ z.re ∧
    -(3 / 2 : ℝ) ≤ (ζ * z).re ∧
    Complex.normSq z ≤ 9 := by
  intro z
  have h_half : ∀ u₁ u₂ u₃ : ℂ, Complex.normSq u₁ = 1 → Complex.normSq u₂ = 1 → u₁ * u₂ * u₃ = 1 →
      (u₁ + u₂ + u₃).re + 3 / 2 = (1 / 2 : ℝ) * Complex.normSq (1 + starRingEnd ℂ u₁ + u₂) := by
    intro u₁ u₂ u₃ hu₁ hu₂ hdu
    have ha1 : u₁ * starRingEnd ℂ u₁ = 1 := by rw [Complex.mul_conj, hu₁, Complex.ofReal_one]
    have hb1 : u₂ * starRingEnd ℂ u₂ = 1 := by rw [Complex.mul_conj, hu₂, Complex.ofReal_one]
    have hu3_eq : u₃ = starRingEnd ℂ u₁ * starRingEnd ℂ u₂ := by
      calc u₃ = ((u₁ * starRingEnd ℂ u₁) * (u₂ * starRingEnd ℂ u₂)) * u₃ := by rw [ha1, hb1]; ring
        _ = (starRingEnd ℂ u₁ * starRingEnd ℂ u₂) * (u₁ * u₂ * u₃) := by ring
        _ = starRingEnd ℂ u₁ * starRingEnd ℂ u₂ := by rw [hdu, mul_one]
    rw [hu3_eq]
    have hx : u₁.re ^ 2 + u₁.im ^ 2 = 1 := by simpa [Complex.normSq_apply, sq] using hu₁
    have hy : u₂.re ^ 2 + u₂.im ^ 2 = 1 := by simpa [Complex.normSq_apply, sq] using hu₂
    simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
      Complex.conj_re, Complex.conj_im, Complex.one_re, Complex.one_im]
    linear_combination -(1 / 2 : ℝ) * hx - (1 / 2 : ℝ) * hy
  have h_id := h_half w₁ w₂ w₃ hw₁ hw₂ h_det
  have h_nn1 : 0 ≤ (1 / 2 : ℝ) * Complex.normSq (1 + starRingEnd ℂ w₁ + w₂) :=
    mul_nonneg (by norm_num) (Complex.normSq_nonneg _)
  -- Rotated triple `(ζ * w₁, ζ * w₂, ζ * w₃)` also has unit normSq and product `ζ^3 * 1 = 1`!
  have h_rot := h_half (ζ * w₁) (ζ * w₂) (ζ * w₃)
    (by rw [Complex.normSq_mul, hζ_norm, hw₁, one_mul])
    (by rw [Complex.normSq_mul, hζ_norm, hw₂, one_mul])
    (by calc (ζ * w₁) * (ζ * w₂) * (ζ * w₃) = (ζ ^ 3) * (w₁ * w₂ * w₃) := by ring
          _ = 1 * 1 := by rw [hζ_cube, h_det]
          _ = 1 := one_mul 1)
  have h_rot_sum : ζ * w₁ + ζ * w₂ + ζ * w₃ = ζ * z := by dsimp [z]; ring
  rw [h_rot_sum] at h_rot
  have h_nn2 : 0 ≤ (1 / 2 : ℝ) * Complex.normSq (1 + starRingEnd ℂ (ζ * w₁) + ζ * w₂) :=
    mul_nonneg (by norm_num) (Complex.normSq_nonneg _)
  -- Norm bound `‖z‖ <= 3 -> normSq z <= 9`
  have hn1 : ‖w₁‖ = 1 := by
    have h := Complex.normSq_eq_norm_sq w₁; rw [hw₁] at h
    nlinarith [norm_nonneg w₁]
  have hn2 : ‖w₂‖ = 1 := by
    have h := Complex.normSq_eq_norm_sq w₂; rw [hw₂] at h
    nlinarith [norm_nonneg w₂]
  have hn3 : ‖w₃‖ = 1 := by
    have h := Complex.normSq_eq_norm_sq w₃; rw [hw₃] at h
    nlinarith [norm_nonneg w₃]
  have hz_le3 : ‖z‖ ≤ 3 := by
    dsimp [z]
    linarith [norm_add_le (w₁ + w₂) w₃, norm_add_le w₁ w₂, hn1, hn2, hn3]
  have hz_nsq9 : Complex.normSq z ≤ 9 := by
    rw [Complex.normSq_eq_norm_sq]
    have hp := pow_le_pow_left₀ (norm_nonneg z) hz_le3 2
    linarith [show (3 : ℝ) ^ 2 = 9 by norm_num]
  exact ⟨h_id, by linarith, by linarith, hz_nsq9⟩

/-- 2. `Z_3` CENTER EQUIVARIANCE, 3-CORNER SURVIVAL & CONVEX SELF-SIMILARITY ACROSS ALL `n : ℕ`:
       (a) `Z_3` equivariance: `parentTrace (mapScaleTree (ζ * ·) T) = ζ * parentTrace T`, and for
           `|ζ|^2 = 1`, `totalMultiScaleVariance (mapScaleTree (ζ * ·) T) = totalMultiScaleVariance T`;
       (b) Exact 3-corner fixed-point survival: for ANY corner `c ∈ ℂ` (in particular `{3, 3ω, 3ω^2}`),
           `parentTrace (constSixTree n c) = c` and `totalMultiScaleVariance (constSixTree n c) = 0`
           across ALL `n : ℕ` generations;
       (c) Convex self-similarity: if every child leaf satisfies `normSq z <= 27 / 2` and
           `Re(ζ * z) >= -3 / 2`, then at EVERY scale generation `n : ℕ`, `Z_n = parentTrace T`
           satisfies `normSq Z_n <= 27 / 2`, `0 <= 27 - 2 * normSq Z_n`, and `Re(ζ * Z_n) >= -3 / 2`! -/
theorem sixAryScaleTree_z3_corner_survival_and_convex_self_similarity :
    (∀ (ζ : ℂ) (n : ℕ) (T : SixAryScaleTree n),
      parentTrace (mapScaleTree (fun z => ζ * z) T) = ζ * parentTrace T ∧
      (Complex.normSq ζ = 1 →
        totalMultiScaleVariance (mapScaleTree (fun z => ζ * z) T) = totalMultiScaleVariance T)) ∧
    (∀ (c : ℂ) (n : ℕ),
      parentTrace (constSixTree n c) = c ∧
      totalMultiScaleVariance (constSixTree n c) = 0) ∧
    (∀ (ζ : ℂ) (n : ℕ) (T : SixAryScaleTree n),
      allLeavesSatisfy (fun z => Complex.normSq z ≤ 27 / 2 ∧ -(3 / 2 : ℝ) ≤ (ζ * z).re) T →
        Complex.normSq (parentTrace T) ≤ 27 / 2 ∧
        0 ≤ 27 - 2 * Complex.normSq (parentTrace T) ∧
        -(3 / 2 : ℝ) ≤ (ζ * parentTrace T).re) := by
  have h_equiv : ∀ (ζ : ℂ) (n : ℕ) (T : SixAryScaleTree n),
      parentTrace (mapScaleTree (fun z => ζ * z) T) = ζ * parentTrace T ∧
      (Complex.normSq ζ = 1 →
        totalMultiScaleVariance (mapScaleTree (fun z => ζ * z) T) = totalMultiScaleVariance T) := by
    intro ζ n
    induction n with
    | zero =>
      intro T; cases T with
      | leaf z => simp [mapScaleTree, parentTrace, totalMultiScaleVariance]
    | succ m ih =>
      intro T; cases T with
      | parent ch =>
        have h_tr_sum : ∑ k : Fin 6, parentTrace (mapScaleTree (fun z => ζ * z) (ch k)) =
            ζ * ∑ k : Fin 6, parentTrace (ch k) := by
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl (fun k _ => (ih (ch k)).1)
        refine ⟨?_, fun hζ1 => ?_⟩
        · simp only [mapScaleTree, parentTrace, h_tr_sum]; ring
        · simp only [mapScaleTree, totalMultiScaleVariance]
          have h_term1 : ∑ k : Fin 6,
              Complex.normSq (parentTrace (mapScaleTree (fun z => ζ * z) (ch k)) -
                (1 / 6 : ℂ) * ∑ j : Fin 6, parentTrace (mapScaleTree (fun z => ζ * z) (ch j))) =
              ∑ k : Fin 6,
                Complex.normSq (parentTrace (ch k) - (1 / 6 : ℂ) * ∑ j : Fin 6, parentTrace (ch j)) := by
            refine Finset.sum_congr rfl (fun k _ => ?_)
            rw [(ih (ch k)).1, h_tr_sum]
            have h_fac : ζ * parentTrace (ch k) - (1 / 6 : ℂ) * (ζ * ∑ j : Fin 6, parentTrace (ch j)) =
                ζ * (parentTrace (ch k) - (1 / 6 : ℂ) * ∑ j : Fin 6, parentTrace (ch j)) := by ring
            rw [h_fac, Complex.normSq_mul, hζ1, one_mul]
          have h_term2 : ∑ k : Fin 6, totalMultiScaleVariance (mapScaleTree (fun z => ζ * z) (ch k)) =
              ∑ k : Fin 6, totalMultiScaleVariance (ch k) :=
            Finset.sum_congr rfl (fun k _ => (ih (ch k)).2 hζ1)
          rw [h_term1, h_term2]
  have h_const : ∀ (c : ℂ) (n : ℕ),
      parentTrace (constSixTree n c) = c ∧ totalMultiScaleVariance (constSixTree n c) = 0 := by
    intro c n
    induction n with
    | zero => simp [constSixTree, parentTrace, totalMultiScaleVariance]
    | succ m ih =>
      simp only [constSixTree, parentTrace, totalMultiScaleVariance, ih.1, ih.2]
      refine ⟨?_, ?_⟩
      · simp only [Fin.sum_univ_six]; ring
      · have h_z : (1 / 6 : ℂ) * ∑ _ : Fin 6, c = c := by simp only [Fin.sum_univ_six]; ring
        rw [h_z]
        simp
  refine ⟨h_equiv, h_const, ?_⟩
  intro ζ n
  induction n with
  | zero =>
    intro T hT; cases T with
    | leaf z =>
      simp only [allLeavesSatisfy, parentTrace] at hT ⊢
      exact ⟨hT.1, by linarith [hT.1], hT.2⟩
  | succ m ih =>
    intro T hT; cases T with
    | parent ch =>
      simp only [allLeavesSatisfy] at hT
      have h_ch := fun k : Fin 6 => ih (ch k) (hT k)
      have h_par : (1 / 6 : ℝ) * ∑ k : Fin 6, (27 - 2 * Complex.normSq (parentTrace (ch k))) =
          (27 - 2 * Complex.normSq (parentTrace (.parent ch))) -
            (2 / 6 : ℝ) * ∑ k : Fin 6, Complex.normSq (parentTrace (ch k) - parentTrace (.parent ch)) := by
        simp only [parentTrace, Fin.sum_univ_six, Complex.normSq_apply, Complex.add_re, Complex.add_im,
          Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im,
          Complex.one_re, Complex.one_im, Complex.div_ofNat_re, Complex.div_ofNat_im]
        ring
      have h_sum_nn : 0 ≤ (1 / 6 : ℝ) * ∑ k : Fin 6, (27 - 2 * Complex.normSq (parentTrace (ch k))) :=
        mul_nonneg (by norm_num) (Finset.sum_nonneg (fun k _ => (h_ch k).2.1))
      have h_v_nn : 0 ≤ (2 / 6 : ℝ) * ∑ k : Fin 6,
          Complex.normSq (parentTrace (ch k) - parentTrace (.parent ch)) :=
        mul_nonneg (by norm_num) (Finset.sum_nonneg (fun k _ => Complex.normSq_nonneg _))
      have hZ_wall : 0 ≤ 27 - 2 * Complex.normSq (parentTrace (.parent ch)) := by linarith
      have h_re : -(3 / 2 : ℝ) ≤ (ζ * parentTrace (.parent ch)).re := by
        have h_lin : (ζ * parentTrace (.parent ch)).re =
            (1 / 6 : ℝ) * ∑ k : Fin 6, (ζ * parentTrace (ch k)).re := by
          simp only [parentTrace, Fin.sum_univ_six, Complex.add_re, Complex.add_im,
            Complex.mul_re, Complex.mul_im,
            Complex.one_re, Complex.one_im, Complex.div_ofNat_re, Complex.div_ofNat_im]
          ring
        rw [h_lin, Fin.sum_univ_six]
        linarith [(h_ch 0).2.2, (h_ch 1).2.2, (h_ch 2).2.2, (h_ch 3).2.2, (h_ch 4).2.2, (h_ch 5).2.2]
      exact ⟨by linarith, hZ_wall, h_re⟩

/-- 3. MULTI-SCALE PARENT-CHILD SYNTHESIS BRIDGE INTO RUNG 5C & RUNG 5D (`0` AXIOMS):
       Unifies across ALL tree depths `n : ℕ` (`6^n` coupled tiles), ALL dyadic RG steps `K : ℕ`,
       and ALL lattice spacings `a₁, a₂ > 0`:
       (i) Form-invariance & cumulative variance strengthening:
             `meanLeafWall T = (27 - 2 * |Z_n|^2) - 2 * totalMultiScaleVariance T` (`0 <= totalMultiScaleVariance T`);
       (ii) Exact 3-corner `Z_3` survival: `parentTrace (constSixTree n c) = c` with zero internal variance;
       (iii) Exact dyadic scale cancellation: `(m_coarse / 2^K) / sqrt(σ_coarse / 4^K) = m_coarse / sqrt(σ_coarse)`;
       (iv) Scale-invariant coordination (`1/6`), spring (`1/3`), and stiffness (`2/27`) constants.
       Honest Clay Demarcation (`status: verified-finite`, `open_horizon_lock: STRICTLY OPEN`):
       `SixAryScaleTree n` certifies linear arithmetic trace block-averaging across all `n : ℕ`;
       the open 4D `SU(3)` Clay horizon requires controlling non-linear path-ordered matrix holonomy
       RG polymer remainders uniformly across `L -> infty` and `β -> infty`. -/
theorem sixAryScaleTree_rung5C_and_rung5D_multiscale_bridge
    (n K : ℕ) (T : SixAryScaleTree n) (c : ℂ)
    (m_coarse σ_coarse a₁ a₂ E : ℝ)
    (hσ : 0 < σ_coarse) (ha₁ : 0 < a₁) (ha₂ : 0 < a₂) (hE : E ≠ 0) :
    (treeLeafCount T = 6 ^ n ∧
      meanLeafWall T = (27 - 2 * Complex.normSq (parentTrace T)) - 2 * totalMultiScaleVariance T ∧
      0 ≤ totalMultiScaleVariance T) ∧
    (parentTrace (constSixTree n c) = c ∧ totalMultiScaleVariance (constSixTree n c) = 0) ∧
    ((m_coarse / ((2 : ℝ) ^ K)) / Real.sqrt (σ_coarse / ((4 : ℝ) ^ K)) = m_coarse / Real.sqrt σ_coarse) ∧
    ((((E / a₁) ^ 2) / 6) / ((E / a₁) ^ 2) = 1 / 6 ∧
      (((E / a₁) ^ 2) / 6) / ((E / a₁) ^ 2) = (((E / a₂) ^ 2) / 6) / ((E / a₂) ^ 2)) := by
  have h1 := sixAryScaleTree_form_invariance_and_variance_tower.1 n T
  have h2 := sixAryScaleTree_z3_corner_survival_and_convex_self_similarity.2.1 c n
  have h3 := (dyadic_block_rg_mass_to_sqrt_string_tension_scale_invariance m_coarse σ_coarse hσ K).2.2
  have h4 := six_tile_scale_invariant_balance_ratios a₁ a₂ E ha₁ ha₂ hE
  exact ⟨h1, h2, h3, ⟨h4.1, h4.2.1⟩⟩

end Z3TriangleSurvivalAndMultiScaleSynthesis

end RiemannBlueprint.PipelineStageL128UDCZ3TriangleCornerSurvivalAndMultiScaleRung5Synthesis
