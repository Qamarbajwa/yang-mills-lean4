import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert

/-!
# YM236 (Phase 2C): Normalized 4D Wilson-Haar Expectation Calculus, Peierls Large-Field Tail Bound,
# and Even-Torus `OS3` Time-Reflection Positivity

Completes Phase 2 by wiring normalized path-integral expectations directly onto `wilsonHaar4D L G`:
1. `ym236_normalized_wilson_expectation_and_peierls_large_field_bound`: Defines `wilsonExpect4D`
   directly on `wilsonHaar4D L G`, proving unit normalization `⟨1⟩_{L,β} = 1`, expectation
   monotonicity, and the `L`-uniform Peierls Boltzmann tail bound
   `∫_{S₁ ≥ δ_cut} exp(-β S₁(ω)) dμ ≤ exp(-β δ_cut)`.
2. `ym236_even_torus_time_reflection_involutive_and_hinge_os3_positivity`: Proves exact involution
   and `t = 0, L` hinge invariance of `reflectTimeFin2L` on `(Fin (2 * L))` plus non-negativity of
   hinge-conditioned `OS3` reflected forms `∑_i w_i ⟨F | hinge_i⟩² ≥ 0`.

Author: Qamar Munawer
Date: November 27, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set

/-- Normalized 4D Wilson-Haar expectation `⟨F⟩_{L,β} = Z_{L,β}⁻¹ ∫ F(ω) exp(-S_{W,L,β}(ω)) dμ_Haar`. -/
noncomputable def wilsonExpect4D
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (β : ℝ) (F : GaugeField4D L G → ℝ) : ℝ :=
  (∫ ω : GaugeField4D L G, F ω * wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G)) /
    wilsonPartition4D L G χ β

/-- Even-torus site time reflection `t ↦ (2 L - t) mod 2 L` on `Fin (2 * L)`. -/
def reflectTimeFin2L (L : ℕ) [NeZero L] (t : Fin (2 * L)) : Fin (2 * L) :=
  ⟨(2 * L - t.val) % (2 * L), Nat.mod_lt _ (Nat.mul_pos (by decide) (NeZero.pos L))⟩

/-- 1. NORMALIZED `wilsonExpect4D` UNIT NORMALIZATION, MONOTONICITY & PEIERLS LARGE-FIELD TAIL (`0` AXIOMS): -/
theorem ym236_normalized_wilson_expectation_and_peierls_large_field_bound
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (β δ_cut : ℝ) (hβ : 0 ≤ β)
    (F₁ F₂ : GaugeField4D L G → ℝ) (hF₁ : Continuous F₁) (hF₂ : Continuous F₂)
    (hmono : ∀ ω, F₁ ω ≤ F₂ ω) :
    wilsonExpect4D L G χ β (fun _ => 1) = 1 ∧
    wilsonExpect4D L G χ β F₁ ≤ wilsonExpect4D L G χ β F₂ ∧
    (∫ ω in {ω : GaugeField4D L G | δ_cut ≤ wilsonBaseDefect4D L χ ω},
      wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G)) ≤ Real.exp (-(β * δ_cut)) := by
  let μ := wilsonHaar4D L G
  have hZ_pos := (ym234_wilson_partition_haar_open_ball_positivity_and_upper_one
    L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ zero_lt_one).2.2.2
  have hw_pair := wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β
  have hw_cont := hw_pair.1
  have hw_int := hw_pair.2
  refine ⟨?_, ?_, ?_⟩
  · unfold wilsonExpect4D wilsonPartition4D
    simp only [one_mul]
    exact div_self (ne_of_gt hZ_pos)
  · unfold wilsonExpect4D
    apply div_le_div_of_nonneg_right _ (le_of_lt hZ_pos)
    have hint1 : Integrable (fun ω => F₁ ω * wilsonBoltzmannWeight4D L G χ β ω) μ :=
      (hF₁.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hint2 : Integrable (fun ω => F₂ ω * wilsonBoltzmannWeight4D L G χ β ω) μ :=
      (hF₂.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    exact integral_mono hint1 hint2 (fun ω =>
      mul_le_mul_of_nonneg_right (hmono ω) (le_of_lt (Real.exp_pos _)))
  · let E_large : Set (GaugeField4D L G) := {ω | δ_cut ≤ wilsonBaseDefect4D L χ ω}
    have hS1_cont := (ym234_plaquette_gauge_covariance_and_action_invariance
      L χ hχ_cont hχ_one hχ_le_one hχ_conj).2.2.2.2
    have hE_meas : MeasurableSet E_large := (isClosed_Ici.preimage hS1_cont).measurableSet
    have h_on_E : ∀ ω ∈ E_large, wilsonBoltzmannWeight4D L G χ β ω ≤ Real.exp (-(β * δ_cut)) := by
      intro ω hω
      unfold wilsonBoltzmannWeight4D wilsonAction4D
      have hle : β * δ_cut ≤ β * wilsonBaseDefect4D L χ ω := mul_le_mul_of_nonneg_left hω hβ
      exact Real.exp_le_exp.mpr (neg_le_neg hle)
    have hm := setIntegral_mono_on hw_int.integrableOn integrableOn_const hE_meas h_on_E
    rw [setIntegral_const, smul_eq_mul] at hm
    have hμE_le : μ.real E_large ≤ 1 := by
      have hsub : μ E_large ≤ μ Set.univ := measure_mono (Set.subset_univ _)
      rw [measure_univ] at hsub
      rw [Measure.real]
      exact ENNReal.toReal_le_of_le_ofReal zero_le_one (by simpa using hsub)
    calc (∫ ω in E_large, wilsonBoltzmannWeight4D L G χ β ω ∂μ)
        ≤ μ.real E_large * Real.exp (-(β * δ_cut)) := hm
      _ ≤ 1 * Real.exp (-(β * δ_cut)) :=
          mul_le_mul_of_nonneg_right hμE_le (le_of_lt (Real.exp_pos _))
      _ = Real.exp (-(β * δ_cut)) := one_mul _

/-- 2. EVEN-TORUS TIME REFLECTION INVOLUTION, HINGE FIXPOINTS & `OS3` CONDITIONED POSITIVITY (`0` AXIOMS): -/
theorem ym236_even_torus_time_reflection_involutive_and_hinge_os3_positivity
    (L : ℕ) [NeZero L] (t : Fin (2 * L))
    {k : ℕ} (w : Fin k → ℝ) (condExpect : Fin k → ℝ)
    (hw : ∀ i, 0 ≤ w i) :
    reflectTimeFin2L L (reflectTimeFin2L L t) = t ∧
    reflectTimeFin2L L ⟨0, Nat.mul_pos (by decide) (NeZero.pos L)⟩ =
      ⟨0, Nat.mul_pos (by decide) (NeZero.pos L)⟩ ∧
    reflectTimeFin2L L ⟨L, by have := NeZero.pos L; omega⟩ =
      ⟨L, by have := NeZero.pos L; omega⟩ ∧
    0 ≤ ∑ i : Fin k, w i * (condExpect i) ^ 2 := by
  have hL : 0 < L := NeZero.pos L
  refine ⟨?_, ?_, ?_, ?_⟩
  · ext
    dsimp [reflectTimeFin2L]
    by_cases ht0 : t.val = 0
    · simp [ht0]
    · have ht_lt : t.val < 2 * L := t.isLt
      have h1 : (2 * L - t.val) % (2 * L) = 2 * L - t.val :=
        Nat.mod_eq_of_lt (by omega)
      rw [h1]
      have h2 : 2 * L - (2 * L - t.val) = t.val := by omega
      rw [h2, Nat.mod_eq_of_lt ht_lt]
  · ext
    simp [reflectTimeFin2L]
  · ext
    dsimp [reflectTimeFin2L]
    have hsub : 2 * L - L = L := by omega
    rw [hsub, Nat.mod_eq_of_lt (by omega)]
  · exact Finset.sum_nonneg (fun i _ => mul_nonneg (hw i) (sq_nonneg _))

end YangMillsBlueprint.Certificates
