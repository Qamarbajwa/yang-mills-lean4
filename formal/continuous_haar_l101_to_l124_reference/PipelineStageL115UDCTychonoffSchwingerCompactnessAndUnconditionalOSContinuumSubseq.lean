import Mathlib.Topology.Sequences
import RiemannBlueprint.PipelineStageL114UDCRung5DContinuumScalingOS0ToOS4AndClayFrontierSynthesis

/-!
Pipeline Stage L115 — Hop 108 (Phase A1 / Contract C118): Unconditional Uniform `wilsonOSPairing4D`
Tempering Bound (`|⟨F_1, F_2⟩_{OS}| <= M_1 * M_2`) and Tychonoff Sequential Compactness Existence
of Convergent Continuum Schwinger Subsequences Satisfying `OS0 + OS2 + OS3` & Cauchy-Schwarz
Without Assuming `Filter.Tendsto` on `wilsonHaar4D (2 * L_n) G`.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL115UDCTychonoffSchwingerCompactnessAndUnconditionalOSContinuumSubseq

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL107UDCContinuousHaarReflectionPositivityOS2
open RiemannBlueprint.PipelineStageL108UDCOsterwalderSchraderHilbertQuotientAndTransferGap
open RiemannBlueprint.PipelineStageL114UDCRung5DContinuumScalingOS0ToOS4AndClayFrontierSynthesis

section TychonoffContinuumSchwingerSubsequence

/-- 1. UNCONDITIONAL `L`- AND `β`-UNIFORM `OS0` TEMPERING BOUND ON `wilsonOSPairing4D`:
       For EVERY 4D torus half-size `L >= 1`, EVERY coupling `β >= 0`, and ANY upper-half
       observables `F₁, F₂ : UpperHalfObs4D L G` uniformly bounded by `M₁, M₂ >= 0`
       (e.g., `M₁ = M₂ = 1` for normalized Wilson loops `χ(W_C)`), the reflected Osterwalder-Schrader
       pairing satisfies `|wilsonOSPairing4D L G χ β F₁ F₂| <= M₁ * M₂`! -/
theorem wilsonOSPairing4D_uniform_abs_bound
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (β : ℝ) (hβ : 0 ≤ β)
    (F₁ F₂ : UpperHalfObs4D L G) (M₁ M₂ : ℝ) (hM₁ : 0 ≤ M₁) (hM₂ : 0 ≤ M₂)
    (hF₁ : ∀ ω : GaugeField4D (2 * L) G, |F₁.toFun ω| ≤ M₁)
    (hF₂ : ∀ ω : GaugeField4D (2 * L) G, |F₂.toFun ω| ≤ M₂) :
    |wilsonOSPairing4D L G χ β F₁ F₂| ≤ M₁ * M₂ := by
  let μ := wilsonHaar4D (2 * L) G
  have hw_pair := wilsonBoltzmannWeight4D_integrable (2 * L) G χ hχ_cont hχ_one hχ_le_one hχ_conj β
  have hZ_pos := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
    (2 * L) G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ zero_lt_one).2.2.2
  have hFR_cont : Continuous (fun ω => F₁.toFun (wilsonTimeReflect4D L G ω)) :=
    F₁.continuous_toFun.comp (wilsonTimeReflect4D_continuous L G)
  have h_prod_int : Integrable (fun ω => F₁.toFun (wilsonTimeReflect4D L G ω) * F₂.toFun ω *
      wilsonBoltzmannWeight4D (2 * L) G χ β ω) μ :=
    ((hFR_cont.mul F₂.continuous_toFun).mul hw_pair.1).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  unfold wilsonOSPairing4D wilsonBoltzmannExpectation4D
  rw [abs_div, abs_of_pos hZ_pos]
  apply (div_le_iff₀ hZ_pos).mpr
  calc |∫ ω, F₁.toFun (wilsonTimeReflect4D L G ω) * F₂.toFun ω * wilsonBoltzmannWeight4D (2 * L) G χ β ω ∂μ|
    _ ≤ ∫ ω, |F₁.toFun (wilsonTimeReflect4D L G ω) * F₂.toFun ω * wilsonBoltzmannWeight4D (2 * L) G χ β ω| ∂μ :=
      abs_integral_le_integral_abs
    _ ≤ ∫ ω, (M₁ * M₂) * wilsonBoltzmannWeight4D (2 * L) G χ β ω ∂μ := by
      refine integral_mono h_prod_int.abs (hw_pair.2.const_mul (M₁ * M₂)) (fun ω => ?_)
      have hw_pos : 0 < wilsonBoltzmannWeight4D (2 * L) G χ β ω := Real.exp_pos _
      rw [abs_mul, abs_mul, abs_of_pos hw_pos]
      have h12 : |F₁.toFun (wilsonTimeReflect4D L G ω)| * |F₂.toFun ω| ≤ M₁ * M₂ :=
        mul_le_mul (hF₁ _) (hF₂ _) (abs_nonneg _) hM₁
      exact mul_le_mul_of_nonneg_right h12 (le_of_lt hw_pos)
    _ = (M₁ * M₂) * wilsonPartition4D (2 * L) G χ β := by
      rw [integral_const_mul]
      rfl

/-- 2. UNCONDITIONAL TYCHONOFF SEQUENTIAL COMPACTNESS EXISTENCE OF CONTINUUM SCHWINGER SUBSEQUENCES:
       Eliminates the `Filter.Tendsto` existence hypothesis of Stage `L114`!
       For EVERY scaling sequence `(L_seq n, β_seq n)` (`L_seq n >= 1`, `β_seq n >= 0`) and EVERY
       countable infinite family of uniformly bounded upper-half observables `F_fam k n` (`|F_fam k n| <= M_fam k`),
       Tychonoff compactness on `(ℕ × ℕ) → ℝ` (`isCompact_univ_pi` + `IsCompact.tendsto_subseq`)
       UNCONDITIONALLY produces a strictly monotone subsequence `φ : ℕ → ℕ` and a continuum Schwinger
       kernel `S_cont : ℕ × ℕ → ℝ` along which ALL pairings `(j, k)` converge simultaneously and satisfy:
       - `OS0` Uniform Boundedness: `|S_cont (j, k)| <= M_fam j * M_fam k`,
       - `OS3` Euclidean Symmetry: `S_cont (j, k) = S_cont (k, j)`,
       - `OS2` Reflection Positivity: `0 <= S_cont (j, j)`, and
       - Continuum Osterwalder-Schrader Cauchy-Schwarz: `(S_cont (j, k))^2 <= S_cont (j, j) * S_cont (k, k)`! -/
theorem unconditional_tychonoff_continuum_schwinger_subsequence_OS0_OS2_OS3
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (L_seq : ℕ → ℕ) [∀ n, NeZero (L_seq n)] (β_seq : ℕ → ℝ) (hβ : ∀ n, 0 ≤ β_seq n)
    (F_fam : ℕ → ∀ n, UpperHalfObs4D (L_seq n) G)
    (M_fam : ℕ → ℝ) (hM_nonneg : ∀ k, 0 ≤ M_fam k)
    (hF_bound : ∀ k n (ω : GaugeField4D (2 * L_seq n) G), |(F_fam k n).toFun ω| ≤ M_fam k) :
    ∃ (φ : ℕ → ℕ) (S_cont : ℕ × ℕ → ℝ),
      StrictMono φ ∧
      (∀ j k : ℕ, Tendsto (fun m => wilsonOSPairing4D (L_seq (φ m)) G χ (β_seq (φ m))
        (F_fam j (φ m)) (F_fam k (φ m))) atTop (nhds (S_cont (j, k)))) ∧
      (∀ j k : ℕ, |S_cont (j, k)| ≤ M_fam j * M_fam k) ∧
      (∀ j k : ℕ, S_cont (j, k) = S_cont (k, j)) ∧
      (∀ j : ℕ, 0 ≤ S_cont (j, j)) ∧
      (∀ j k : ℕ, (S_cont (j, k)) ^ 2 ≤ S_cont (j, j) * S_cont (k, k)) := by
  let x_seq : ℕ → (ℕ × ℕ → ℝ) := fun n p =>
    wilsonOSPairing4D (L_seq n) G χ (β_seq n) (F_fam p.1 n) (F_fam p.2 n)
  let K : Set (ℕ × ℕ → ℝ) :=
    Set.univ.pi (fun p : ℕ × ℕ => Set.Icc (-(M_fam p.1 * M_fam p.2)) (M_fam p.1 * M_fam p.2))
  have hK_compact : IsCompact K := isCompact_univ_pi (fun _ => isCompact_Icc)
  have hx_mem : ∀ n : ℕ, x_seq n ∈ K := by
    intro n p _
    exact abs_le.mp (wilsonOSPairing4D_uniform_abs_bound (L_seq n) G χ hχ_cont hχ_one hχ_le_one hχ_conj
      (β_seq n) (hβ n) (F_fam p.1 n) (F_fam p.2 n) (M_fam p.1) (M_fam p.2)
      (hM_nonneg p.1) (hM_nonneg p.2) (hF_bound p.1 n) (hF_bound p.2 n))
  obtain ⟨S_cont, hS_mem, φ, hφ_mono, hφ_tend⟩ := hK_compact.tendsto_subseq hx_mem
  have h_coord : ∀ j k : ℕ,
      Tendsto (fun m => wilsonOSPairing4D (L_seq (φ m)) G χ (β_seq (φ m))
        (F_fam j (φ m)) (F_fam k (φ m))) atTop (nhds (S_cont (j, k))) := by
    intro j k
    exact ((continuous_apply (j, k)).tendsto S_cont).comp hφ_tend
  have h_os0 : ∀ j k : ℕ, |S_cont (j, k)| ≤ M_fam j * M_fam k := by
    intro j k
    exact abs_le.mpr (hS_mem (j, k) (Set.mem_univ _))
  have h_os_props : ∀ j k : ℕ,
      S_cont (j, k) = S_cont (k, j) ∧
      0 ≤ S_cont (j, j) ∧
      0 ≤ S_cont (k, k) ∧
      (S_cont (j, k)) ^ 2 ≤ S_cont (j, j) * S_cont (k, k) := by
    intro j k
    exact continuum_limit_preserves_OS2_OS3_and_cauchy_schwarz
      G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv
      (fun m => L_seq (φ m)) (fun m => β_seq (φ m)) (fun m => hβ (φ m))
      (fun m => F_fam j (φ m)) (fun m => F_fam k (φ m))
      (S_cont (j, j)) (S_cont (k, k)) (S_cont (j, k)) (S_cont (k, j))
      (h_coord j j) (h_coord k k) (h_coord j k) (h_coord k j)
  exact ⟨φ, S_cont, hφ_mono, h_coord, h_os0,
    fun j k => (h_os_props j k).1,
    fun j => (h_os_props j j).2.1,
    fun j k => (h_os_props j k).2.2.2⟩

end TychonoffContinuumSchwingerSubsequence

end RiemannBlueprint.PipelineStageL115UDCTychonoffSchwingerCompactnessAndUnconditionalOSContinuumSubseq
