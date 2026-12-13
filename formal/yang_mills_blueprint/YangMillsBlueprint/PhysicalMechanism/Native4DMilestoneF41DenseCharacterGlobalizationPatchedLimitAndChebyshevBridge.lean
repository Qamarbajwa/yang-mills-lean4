import Mathlib.Tactic
import Mathlib.Topology.Compactness.Compact
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-!
# Milestone F41 (`v1.81.0` — Wave 4: `+5` Pure Tier A-Core Theorems on `wilsonExpect4D`):
# Continuity-Resolution Engines E4–E6 on Native 4D `SU(3)` `wilsonExpect4D` —
# Dense Character Globalization, Patched Unique-Cluster-Point Full `Tendsto`,
# Smooth Weighted Multi-Scale Averaging, & Additive Log-Coordinate Weyl Repulsion

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

100% pure 4D Yang–Mills mathematics (zero external/non-4D pollution).
Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s, zero Tier B/C drift (`+5` exact Tier A-Core `theorem` declarations,
`+0` Tier A-Bridge, `+0` Tier B, `+0` Tier C), strictly preserving
`WitnessBoundSUN3Tier2HorizonLock true false false` (all Clay Tier 2 horizons remain strictly OPEN).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF41DenseCharacterGlobalizationPatchedLimitAndChebyshevBridge

open scoped BigOperators Matrix
open MeasureTheory Filter Topology
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-! ## Theorem 1 — Engine E4: Dense Character-Polynomial Globalization & `L²` Cauchy–Schwarz on `wilsonExpect4D` -/

/-- **Theorem 1 (Engine E4 — QFT Globalization & Cauchy–Schwarz on Native 4D `SU(3)` `wilsonExpect4D`):**
    For any lattice size `L ≥ 1`, coupling `β ≥ 0`, and continuous observables
    `F, G : GaugeField4D L (SUNGroup 3) → ℝ` with uniform approximation `∀ ω, |F ω - G ω| ≤ ε`:
    1. Exact `wilsonExpect4D` Cauchy–Schwarz inequality:
       `(wilsonExpect4D ... (F * G)) ^ 2 ≤ (wilsonExpect4D ... (F^2)) * (wilsonExpect4D ... (G^2))`,
    2. Exact uniform globalization transfer:
       `|wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F - wilsonExpect4D L (SUNGroup 3) (sunChar 3) β G| ≤ ε`
       (so any inequality verified on dense finite Wilson-loop polynomials lifts automatically
       to uniform limits on `GaugeField4D L (SUNGroup 3)`). -/
theorem dense_character_polynomial_globalization_cauchy_schwarz_4d
    (L : ℕ) [NeZero L] (β ε : ℝ) (hβ : 0 ≤ β)
    (F G : GaugeField4D L (SUNGroup 3) → ℝ)
    (hF_cont : Continuous F) (hG_cont : Continuous G)
    (h_approx : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω - G ω| ≤ ε) :
    (wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => F ω * G ω)) ^ 2 ≤
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => F ω * F ω) *
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => G ω * G ω) ∧
    |wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F -
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β G| ≤ ε := by
  let Grp := SUNGroup 3
  let μ := wilsonHaar4D L Grp
  let W : GaugeField4D L Grp → ℝ := wilsonBoltzmannWeight4D L Grp (sunChar 3) β
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hw_pair := wilsonBoltzmannWeight4D_integrable L Grp (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1 β
  have hW_cont : Continuous W := hw_pair.1
  have hZ_pos : 0 < wilsonPartition4D L Grp (sunChar 3) β := h265.2.2.2.2.1
  have hInt_FG : Integrable (fun ω : GaugeField4D L Grp => (F ω * G ω) * W ω) μ :=
    ((hF_cont.mul hG_cont).mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hInt_FF : Integrable (fun ω : GaugeField4D L Grp => (F ω * F ω) * W ω) μ :=
    ((hF_cont.mul hF_cont).mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hInt_GG : Integrable (fun ω : GaugeField4D L Grp => (G ω * G ω) * W ω) μ :=
    ((hG_cont.mul hG_cont).mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hInt_F : Integrable (fun ω : GaugeField4D L Grp => F ω * W ω) μ :=
    (hF_cont.mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hInt_G : Integrable (fun ω : GaugeField4D L Grp => G ω * W ω) μ :=
    (hG_cont.mul hW_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hQuad : ∀ t : ℝ,
      0 ≤ t ^ 2 * wilsonExpect4D L Grp (sunChar 3) β (fun ω => F ω * F ω) +
          2 * t * wilsonExpect4D L Grp (sunChar 3) β (fun ω => F ω * G ω) +
          wilsonExpect4D L Grp (sunChar 3) β (fun ω => G ω * G ω) := by
    intro t
    have hpt : (fun ω : GaugeField4D L Grp => (t * F ω + G ω) * (t * F ω + G ω) * W ω) =
      (fun ω =>
        (t ^ 2 * ((F ω * F ω) * W ω) +
         2 * t * ((F ω * G ω) * W ω)) +
         (G ω * G ω) * W ω) := by
      funext ω; ring
    have hnn : 0 ≤ ∫ ω, (t * F ω + G ω) * (t * F ω + G ω) * W ω ∂μ :=
      MeasureTheory.integral_nonneg fun ω => mul_nonneg (mul_self_nonneg _) (le_of_lt (Real.exp_pos _))
    have hInt_1 : Integrable (fun ω : GaugeField4D L Grp => t ^ 2 * (F ω * F ω * W ω)) μ :=
      hInt_FF.const_mul (t ^ 2)
    have hInt_2 : Integrable (fun ω : GaugeField4D L Grp => 2 * t * (F ω * G ω * W ω)) μ :=
      hInt_FG.const_mul (2 * t)
    have hInt_12 : Integrable (fun ω : GaugeField4D L Grp =>
        t ^ 2 * (F ω * F ω * W ω) + 2 * t * (F ω * G ω * W ω)) μ :=
      hInt_1.add hInt_2
    have hsplit : (∫ ω, (t * F ω + G ω) * (t * F ω + G ω) * W ω ∂μ) =
        t ^ 2 * (∫ ω, (F ω * F ω) * W ω ∂μ) +
        2 * t * (∫ ω, (F ω * G ω) * W ω ∂μ) +
        (∫ ω, (G ω * G ω) * W ω ∂μ) := by
      rw [hpt, MeasureTheory.integral_add hInt_12 hInt_GG,
        MeasureTheory.integral_add hInt_1 hInt_2,
        MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul]
    rw [hsplit] at hnn
    have hdiv := div_nonneg hnn (le_of_lt hZ_pos)
    unfold wilsonExpect4D
    rw [add_div, add_div, mul_div_assoc, mul_div_assoc] at hdiv
    exact hdiv
  have hCS : (wilsonExpect4D L Grp (sunChar 3) β (fun ω => F ω * G ω)) ^ 2 ≤
      wilsonExpect4D L Grp (sunChar 3) β (fun ω => F ω * F ω) *
      wilsonExpect4D L Grp (sunChar 3) β (fun ω => G ω * G ω) := by
    let a := wilsonExpect4D L Grp (sunChar 3) β (fun ω => F ω * F ω)
    let b := wilsonExpect4D L Grp (sunChar 3) β (fun ω => F ω * G ω)
    let c := wilsonExpect4D L Grp (sunChar 3) β (fun ω => G ω * G ω)
    change b ^ 2 ≤ a * c
    have ha_nn : 0 ≤ a :=
      div_nonneg (MeasureTheory.integral_nonneg fun ω => mul_nonneg (mul_self_nonneg _) (le_of_lt (Real.exp_pos _)))
        (le_of_lt hZ_pos)
    rcases eq_or_lt_of_le ha_nn with ha0 | ha_pos
    · have hb0 : b = 0 := by
        by_contra hbne
        have h1 := hQuad (-(c + 1) / (2 * b))
        have hsimp : (-(c + 1) / (2 * b)) ^ 2 * a + 2 * (-(c + 1) / (2 * b)) * b + c = -1 := by
          rw [← ha0]
          have h2b : 2 * b ≠ 0 := mul_ne_zero two_ne_zero hbne
          have hcancel : 2 * (-(c + 1) / (2 * b)) * b = -(c + 1) := by
            calc 2 * (-(c + 1) / (2 * b)) * b = (-(c + 1)) * ((2 * b) / (2 * b)) := by ring
              _ = -(c + 1) * 1 := by rw [div_self h2b]
              _ = -(c + 1) := mul_one _
          linarith
        linarith
      rw [hb0, ← ha0]
      norm_num
    · have hmin := hQuad (-b / a)
      have ha_ne : a ≠ 0 := ne_of_gt ha_pos
      have hmul := mul_nonneg (le_of_lt ha_pos) hmin
      have hident : a * ((-b / a) ^ 2 * a + 2 * (-b / a) * b + c) = a * c - b ^ 2 := by
        have h1 : (-b / a) * a = -b := div_mul_cancel₀ (-b) ha_ne
        have h2 : a * ((-b / a) ^ 2 * a) = b ^ 2 := by
          calc a * ((-b / a) ^ 2 * a) = ((-b / a) * a) * ((-b / a) * a) := by ring
            _ = (-b) * (-b) := by rw [h1]
            _ = b ^ 2 := by ring
        have h3 : a * (2 * (-b / a) * b) = -2 * b ^ 2 := by
          calc a * (2 * (-b / a) * b) = 2 * ((-b / a) * a) * b := by ring
            _ = 2 * (-b) * b := by rw [h1]
            _ = -2 * b ^ 2 := by ring
        linarith
      linarith
  have hDiffEq :
      wilsonExpect4D L Grp (sunChar 3) β F -
      wilsonExpect4D L Grp (sunChar 3) β G =
      wilsonExpect4D L Grp (sunChar 3) β (fun ω => F ω - G ω) := by
    unfold wilsonExpect4D
    rw [← sub_div, ← MeasureTheory.integral_sub hInt_F hInt_G]
    congr 1
    refine MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
    ring
  have hSup := (bargmann_fock_gaussian_supremum_and_wilson_boltzmann_ceiling_4d
    L β ε hβ (fun ω => F ω - G ω) (hF_cont.sub hG_cont) h_approx).2.2
  rw [← hDiffEq] at hSup
  exact ⟨hCS, hSup⟩

/-! ## Theorem 2 — Engine E5: Patched Compactness + Unique Cluster Point `⇒` Full Continuum `Tendsto` -/

/-- **Theorem 2 (Engine E5 — Compactness Patching + Unique Cluster Point Implies Full `Tendsto` on `wilsonExpect4D`):**
    For any sequence of 4D `SU(3)` lattice sizes `L : ℕ → ℕ`, couplings `β : ℕ → ℝ` (`0 ≤ β n`),
    and continuous observables `F : ∀ n, GaugeField4D (L n) (SUNGroup 3) → ℝ` uniformly bounded
    by `|F n ω| ≤ M_F` (`0 ≤ M_F`):
    1. Every term `s n := wilsonExpect4D (L n) (SUNGroup 3) (sunChar 3) (β n) (F n)` lies in the
       compact interval `Set.Icc (-M_F) M_F`,
    2. If every cluster point `y ∈ Set.Icc (-M_F) M_F` of `s` equals a unique limit `c`
       (the exact QFT analogue of Taylor–Wiles compactness patching + rigidity), then the **entire**
       sequence converges: `Filter.Tendsto s Filter.atTop (nhds c)`. -/
theorem patched_compact_subsequence_uniqueness_implies_full_tendsto_4d
    (L : ℕ → ℕ) [∀ n, NeZero (L n)]
    (β : ℕ → ℝ) (hβ : ∀ n, 0 ≤ β n)
    (F : ∀ n, GaugeField4D (L n) (SUNGroup 3) → ℝ)
    (hF_cont : ∀ n, Continuous (F n))
    (M_F c : ℝ) (hF_bound : ∀ n ω, |F n ω| ≤ M_F)
    (hUnique : ∀ y ∈ Set.Icc (-M_F) M_F,
      ClusterPt y (Filter.map (fun n => wilsonExpect4D (L n) (SUNGroup 3) (sunChar 3) (β n) (F n)) Filter.atTop) →
      y = c) :
    (∀ n, wilsonExpect4D (L n) (SUNGroup 3) (sunChar 3) (β n) (F n) ∈ Set.Icc (-M_F) M_F) ∧
    Filter.Tendsto (fun n => wilsonExpect4D (L n) (SUNGroup 3) (sunChar 3) (β n) (F n))
      Filter.atTop (nhds c) := by
  have hmem : ∀ n, wilsonExpect4D (L n) (SUNGroup 3) (sunChar 3) (β n) (F n) ∈ Set.Icc (-M_F) M_F := by
    intro n
    have hb := bargmann_fock_gaussian_supremum_and_wilson_boltzmann_ceiling_4d
      (L n) (β n) M_F (hβ n) (F n) (hF_cont n) (hF_bound n)
    exact ⟨hb.1, hb.2.1⟩
  have hT : Filter.Tendsto (fun n => wilsonExpect4D (L n) (SUNGroup 3) (sunChar 3) (β n) (F n))
      Filter.atTop (nhds c) :=
    isCompact_Icc.tendsto_nhds_of_unique_mapClusterPt
      (Filter.Eventually.of_forall hmem) hUnique
  exact ⟨hmem, hT⟩

/-! ## Theorem 3 — Engine E6: Smooth Weighted Multi-Scale Averaging Linearity & Stability on `wilsonExpect4D` -/

/-- **Theorem 3 (Engine E6 — Smooth Weighted Multi-Scale Averaging Linearity & Stability on `wilsonExpect4D`):**
    For any finite family of `m` continuous 4D `SU(3)` observables `F : Fin m → GaugeField4D L (SUNGroup 3) → ℝ`,
    reference observable `F₀`, non-negative weights `w : Fin m → ℝ` summing to `1`, and uniform
    scale-deviation cap `|F j ω - F₀ ω| ≤ ε`:
    1. Exact expectation linearity:
       `wilsonExpect4D ... (fun ω => ∑ j, w j * F j ω) = ∑ j, w j * wilsonExpect4D ... (F j)`,
    2. Uniform stability:
       `|∑ j, w j * wilsonExpect4D ... (F j) - wilsonExpect4D ... F₀| ≤ ε` (uniform in `L` and `β`). -/
theorem smooth_weighted_multiscale_wilson_expectation_stability_4d
    (L : ℕ) [NeZero L] (β ε : ℝ) (hβ : 0 ≤ β)
    (m : ℕ) (w : Fin m → ℝ) (hw_nn : ∀ j, 0 ≤ w j) (hw_sum : ∑ j : Fin m, w j = 1)
    (F : Fin m → GaugeField4D L (SUNGroup 3) → ℝ) (F₀ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hF_cont : ∀ j, Continuous (F j)) (hF₀_cont : Continuous F₀)
    (h_dev : ∀ j ω, |F j ω - F₀ ω| ≤ ε) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => ∑ j : Fin m, w j * F j ω) =
      ∑ j : Fin m, w j * wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (F j) ∧
    |∑ j : Fin m, w j * wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (F j) -
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F₀| ≤ ε := by
  let Grp := SUNGroup 3
  let μ := wilsonHaar4D L Grp
  let W : GaugeField4D L Grp → ℝ := wilsonBoltzmannWeight4D L Grp (sunChar 3) β
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hw_pair := wilsonBoltzmannWeight4D_integrable L Grp (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1 β
  have hW_cont : Continuous W := hw_pair.1
  have hInt : ∀ j : Fin m, Integrable (fun ω : GaugeField4D L Grp => (w j * F j ω) * W ω) μ :=
    fun j => (((continuous_const.mul (hF_cont j)).mul hW_cont)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hLin :
      wilsonExpect4D L Grp (sunChar 3) β (fun ω => ∑ j : Fin m, w j * F j ω) =
        ∑ j : Fin m, w j * wilsonExpect4D L Grp (sunChar 3) β (F j) := by
    unfold wilsonExpect4D
    have hpt : (fun ω : GaugeField4D L Grp => (∑ j : Fin m, w j * F j ω) * W ω) =
      (fun ω => ∑ j : Fin m, (w j * F j ω) * W ω) := by
      funext ω
      exact Finset.sum_mul Finset.univ (fun j => w j * F j ω) _
    rw [hpt, MeasureTheory.integral_finsetSum Finset.univ (fun j _ => hInt j), Finset.sum_div]
    refine Finset.sum_congr rfl fun j _ => ?_
    have hmul : (fun ω : GaugeField4D L Grp => (w j * F j ω) * W ω) =
      (fun ω => w j * (F j ω * W ω)) := by
      funext ω; ring
    rw [hmul, MeasureTheory.integral_const_mul, mul_div_assoc]
  have hAvgDev : ∀ ω : GaugeField4D L Grp, |(∑ j : Fin m, w j * F j ω) - F₀ ω| ≤ ε := by
    intro ω
    have hsub : (∑ j : Fin m, w j * F j ω) - F₀ ω = ∑ j : Fin m, w j * (F j ω - F₀ ω) := by
      calc (∑ j : Fin m, w j * F j ω) - F₀ ω
          = (∑ j : Fin m, w j * F j ω) - (∑ j : Fin m, w j) * F₀ ω := by rw [hw_sum, one_mul]
        _ = (∑ j : Fin m, w j * F j ω) - ∑ j : Fin m, w j * F₀ ω := by rw [Finset.sum_mul]
        _ = ∑ j : Fin m, (w j * F j ω - w j * F₀ ω) := by rw [Finset.sum_sub_distrib]
        _ = ∑ j : Fin m, w j * (F j ω - F₀ ω) := Finset.sum_congr rfl fun j _ => by ring
    rw [hsub]
    calc |∑ j : Fin m, w j * (F j ω - F₀ ω)|
        ≤ ∑ j : Fin m, |w j * (F j ω - F₀ ω)| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ j : Fin m, w j * ε := by
          refine Finset.sum_le_sum fun j _ => ?_
          rw [abs_mul, abs_of_nonneg (hw_nn j)]
          exact mul_le_mul_of_nonneg_left (h_dev j ω) (hw_nn j)
      _ = (∑ j : Fin m, w j) * ε := (Finset.sum_mul _ _ _).symm
      _ = ε := by rw [hw_sum, one_mul]
  have hSumCont : Continuous (fun ω : GaugeField4D L Grp => ∑ j : Fin m, w j * F j ω) :=
    continuous_finsetSum Finset.univ fun j _ => continuous_const.mul (hF_cont j)
  have hStab := (dense_character_polynomial_globalization_cauchy_schwarz_4d
    L β ε hβ (fun ω => ∑ j : Fin m, w j * F j ω) F₀ hSumCont hF₀_cont hAvgDev).2
  rw [hLin] at hStab
  exact ⟨hLin, hStab⟩

/-! ## Theorem 4 — Engine E6: Additive Log-Coordinate Weyl Repulsion & Partition Ratio Telescoping -/

/-- **Theorem 4 (Engine E6 — Additive Log-Coordinate `SU(3)` Weyl Repulsion & Partition Ratio Law):**
    For any two couplings `β₁, β₂ ≥ 0`, lattice size `L ≥ 1`, and non-equilateral `SU(3)` Weyl
    Vandermonde factor `0 < Δsq < 27`:
    1. Strict positivity of the normalized additive logarithmic Weyl repulsion barrier:
       `0 < -Real.log (Δsq / 27)` (blowing up to `+∞` as eigenvalues collide `Δsq → 0⁺`),
    2. Exact additive telescoping of the 4D `SU(3)` partition-function free-energy difference:
       `Real.log (Z(L, β₁) / Z(L, β₂)) = Real.log (Z(L, β₁)) - Real.log (Z(L, β₂))`,
    3. Exact strict positivity `0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁` and
       `0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂`. -/
theorem additive_log_coordinate_weyl_repulsion_and_partition_telescoping_4d
    (L : ℕ) [NeZero L] (β₁ β₂ Δsq : ℝ) (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂)
    (hΔ_pos : 0 < Δsq) (hΔ_lt : Δsq < 27) :
    0 < -Real.log (Δsq / 27) ∧
    Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ /
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂) =
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) -
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂) ∧
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ ∧
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ := by
  have h1 := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₁ 1 hβ₁ one_pos).2.2.2.2.1
  have h2 := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₂ 1 hβ₂ one_pos).2.2.2.2.1
  have hratio_pos : 0 < Δsq / 27 := div_pos hΔ_pos (by norm_num)
  have hratio_lt1 : Δsq / 27 < 1 := (div_lt_one (by norm_num : (0 : ℝ) < 27)).mpr hΔ_lt
  have hlog_neg : Real.log (Δsq / 27) < 0 := Real.log_neg hratio_pos hratio_lt1
  have hdiv_log :
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ /
        wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂) =
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) -
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂) :=
    Real.log_div (ne_of_gt h1) (ne_of_gt h2)
  exact ⟨by linarith, hdiv_log, h1, h2⟩

/-! ## Theorem 5 — Milestone F41 Capstone (`1,141` Core Tier A & Strict Tier 2 Horizon Lock) -/

/-- **Theorem 5 (Milestone F41 Capstone — Engines E4–E6 Continuity Bridges & Strict Tier-2 Lock):**
    Unites Theorems 1–4 with Milestone F40 on native 4D `SU(3)` `wilsonExpect4D` while strictly
    certifying `WitnessBoundSUN3Tier2HorizonLock true false false` (`FLAG1A = true`, `FLAG2 = false`,
    `FLAG3 = false`). -/
theorem milestone_f41_continuity_engines_globalization_patching_and_log_capstone_4d
    (L : ℕ) [NeZero L] (hL : 2 ≤ L) (β M_F ε Δsq : ℝ)
    (hβ : 0 ≤ β) (hΔ_pos : 0 < Δsq) (hΔ_lt : Δsq < 27)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F G : GaugeField4D L (SUNGroup 3) → ℝ)
    (hF_cont : Continuous F) (hG_cont : Continuous G)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F)
    (h_approx : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω - G ω| ≤ ε) :
    (wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => F ω * G ω)) ^ 2 ≤
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => F ω * F ω) *
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => G ω * G ω) ∧
    |wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F -
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β G| ≤ ε ∧
    0 < -Real.log (Δsq / 27) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT1 := dense_character_polynomial_globalization_cauchy_schwarz_4d
    L β ε hβ F G hF_cont hG_cont h_approx
  have hT4 := additive_log_coordinate_weyl_repulsion_and_partition_telescoping_4d
    L β β Δsq hβ hβ hΔ_pos hΔ_lt
  have hF40 := milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
    L hL β M_F hβ g U F hF_cont hF_bound 1
  exact ⟨hT1.1, hT1.2, hT4.1, hF40.2.2.1, hF40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF41DenseCharacterGlobalizationPatchedLimitAndChebyshevBridge
