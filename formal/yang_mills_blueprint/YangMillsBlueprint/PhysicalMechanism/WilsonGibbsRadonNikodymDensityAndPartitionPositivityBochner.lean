import Mathlib.Tactic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import YangMillsBlueprint.PhysicalMechanism.ContinuumR4ProjectiveCauchyAndWightmanMassGapBochner

/-!
# Left-Hand-Side Physical Mechanism XII: Normalized Wilson-Gibbs Radon-Nikodym Density `ρ_β(U) = Z_β^{-1} J_Vand(θ(U)) W_Boltz(U)`, Partition Function Positivity & Twelve-Module Bochner Synthesis

Authors: Qamar Munawer
Methodology: ai is being used as a tool

Formalizes the explicit normalized Wilson-Gibbs Radon-Nikodym density
`ρ_β(U) = (1 / Z_β) * J_Vand(θ(U)) * W_Boltz(U)` and partition function
`Z_β = ∫ U, J_Vand(θ(U)) * W_Boltz(U) ∂μ_haar` directly on Mathlib's `MeasureTheory.integral`
Bochner space over `LatticeGaugeField4D L G`, chaining Modules I through XII:
1. `wilson_gibbs_partition_function_sandwich_and_pos` &
   `wilson_gibbs_radon_nikodym_density_nonneg_and_normalized`:
   Proves that for any positive Boltzmann weight `0 < w_min ≤ W_Boltz(U) ≤ w_max` on a
   Vandermonde-Haar measure space `(Config, μ_haar)`, the Wilson-Gibbs partition function
   satisfies `0 < w_min ≤ Z_β ≤ w_max`, and the Radon-Nikodym density `ρ_β(U)` is non-negative
   and integrates to `∫ U, ρ_β(U) ∂μ_haar = 1` via `MeasureTheory.integral_smul`.
2. `wilson_gibbs_bochner_expectation_const_and_sandwich` &
   `wilson_gibbs_radon_nikodym_pointwise_2and3_casimir_invariance`:
   Proves that the normalized Wilson-Gibbs expectation `<Obs>_{Gibbs, β} = ∫ U, ρ_β(U) * Obs(U) ∂μ_haar`
   preserves constants (`<c>_{Gibbs, β} = c`), obeys two-sided monotonicity via
   `MeasureTheory.integral_mono`, and cancels configuration-dependent 2-body/3-body mixing
   weights `w_2(U)` pointwise inside the Radon-Nikodym integrand to yield `-2 * g_s^2`.
3. `wilson_gibbs_two_zone_partition_function_decomposition_and_ratio_bound` &
   `wilson_gibbs_untruncated_two_zone_bochner_defect_sandwich`:
   Proves via `MeasureTheory.integral_add` that `Z_β = Z_{β, small} + Z_{β, large} ≥ Z_{β, small} > 0`
   (so `N_large / Z_β ≤ N_large / Z_{β, small}`), and proves that the untruncated normalized
   Wilson-Gibbs area defect `d_Gibbs(L, β)` splits into its small-field `K`-step dyadic 45-loop
   core plus large-field 80-neighbor Peierls tail with `0 ≤ d_Gibbs(L, β) < 1 / 108846 < 1 / 1222`.
4. `lhs_twelve_module_wilson_gibbs_radon_nikodym_bochner_master_synthesis`:
   Unifies all twelve Left-Hand-Side `PhysicalMechanism` modules (Modules I–XII) across
   arbitrary lattice size `L : ℕ`, dyadic depths `K1, K2 : ℕ`, crossover coupling `β ∈ [1/5, 6]`,
   and physical scale `μ_phys > 0` while preserving the honest Tier 2 epistemic lock (`false, false, false`).
-/

namespace YangMillsBlueprint.PhysicalMechanism.WilsonGibbsRadonNikodymDensityAndPartitionPositivityBochner

open Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.SymmetricTransferAndReflectionPositivityL2
open YangMillsBlueprint.PhysicalMechanism.Dyadic16CellBlockSpinAnd45LoopClampingBochner
open YangMillsBlueprint.PhysicalMechanism.SUN3MatrixTraceAndWeylAlcoveQuadraticCoercivity
open YangMillsBlueprint.PhysicalMechanism.TwoHandSO4ChiralProjectorsAndWeylDoubleCopyMatrix
open YangMillsBlueprint.PhysicalMechanism.CubicOhGlueballProjectorsAnd3DStandingWaveMasses
open YangMillsBlueprint.PhysicalMechanism.SingletSwapRankFactorizationAndTanner3BodyDecoupling
open YangMillsBlueprint.PhysicalMechanism.Z3CenterHolonomyMultiRoll4DTorusBochner
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.ContinuumR4ProjectiveCauchyAndWightmanMassGapBochner

-- ============================================================================
-- SECTION 1: Partition Function Positivity (Z_β > 0) & Radon-Nikodym Density ρ_β(U)
-- ============================================================================

/-- Unnormalized Vandermonde-Boltzmann measure weight
`W_unnorm(U) = J_Vand(θ_1(U), θ_2(U), θ_3(U)) * boltzmannFactor(U)` where `boltzmannFactor(U)`
represents the exponential Wilson action weight `exp(-β * S_Wil(U))`. -/
def unnormalizedVandermondeBoltzmannWeight {Config : Type*}
    (θ1 θ2 θ3 boltzmannFactor : Config → ℝ) (U : Config) : ℝ :=
  weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U) * boltzmannFactor U

/-- The Wilson-Gibbs partition function
`Z_β = ∫ U, J_Vand(θ(U)) * boltzmannFactor(U) ∂μ_haar` defined as a Mathlib Bochner integral
over `(Config, μ_haar)`. -/
noncomputable def wilsonGibbsPartitionFunction {Config : Type*} [MeasurableSpace Config]
    (μ_haar : MeasureTheory.Measure Config)
    (θ1 θ2 θ3 boltzmannFactor : Config → ℝ) : ℝ :=
  ∫ U, unnormalizedVandermondeBoltzmannWeight θ1 θ2 θ3 boltzmannFactor U ∂μ_haar

/-- The normalized Wilson-Gibbs Radon-Nikodym density
`ρ_β(U) = (1 / Z_β) * J_Vand(θ(U)) * boltzmannFactor(U)` with respect to `μ_haar`. -/
noncomputable def wilsonGibbsRadonNikodymDensity {Config : Type*} [MeasurableSpace Config]
    (μ_haar : MeasureTheory.Measure Config)
    (θ1 θ2 θ3 boltzmannFactor : Config → ℝ) (U : Config) : ℝ :=
  (1 / wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor) *
    unnormalizedVandermondeBoltzmannWeight θ1 θ2 θ3 boltzmannFactor U

/-- **Wilson-Gibbs Partition Function Two-Sided Sandwich & Strict Positivity Theorem (`0 < w_min ≤ Z_β ≤ w_max`):**
On any measurable configuration space `[MeasurableSpace Config]` with Haar measure `μ_haar`
and normalized Vandermonde Jacobian `(∫ U, J_Vand(θ(U)) ∂μ_haar) = 1`, if the Boltzmann factor
satisfies `0 < w_min ≤ boltzmannFactor U ≤ w_max` for all `U : Config` (for instance
`exp(-β * S_max) ≤ exp(-β * S_Wil(U)) ≤ 1`), then the partition function `Z_β` satisfies:
`w_min ≤ Z_β ∧ Z_β ≤ w_max ∧ 0 < Z_β`. -/
theorem wilson_gibbs_partition_function_sandwich_and_pos
    {Config : Type*} [MeasurableSpace Config]
    (μ_haar : MeasureTheory.Measure Config)
    (θ1 θ2 θ3 boltzmannFactor : Config → ℝ)
    (w_min w_max : ℝ)
    (hw_min_pos : 0 < w_min)
    (hNeutral : ∀ U : Config, isSU3CartanNeutral (θ1 U) (θ2 U) (θ3 U))
    (hVandInt : MeasureTheory.Integrable
      (fun U => weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U)) μ_haar)
    (hVandNorm :
      (∫ U, weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U) ∂μ_haar) = 1)
    (hBoltzInt : MeasureTheory.Integrable
      (unnormalizedVandermondeBoltzmannWeight θ1 θ2 θ3 boltzmannFactor) μ_haar)
    (hBoltzLow : ∀ U : Config, w_min ≤ boltzmannFactor U)
    (hBoltzHigh : ∀ U : Config, boltzmannFactor U ≤ w_max) :
    w_min ≤ wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor ∧
    wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor ≤ w_max ∧
    0 < wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor := by
  set B := mkMathlibVandermondeHaarBochnerExpectation μ_haar θ1 θ2 θ3 θ1 θ1 θ1
    hNeutral hVandInt hVandNorm
  have hLow :
      B.bochnerHaarIntegral (fun U => weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U) * w_min) ≤
        B.bochnerHaarIntegral (unnormalizedVandermondeBoltzmannWeight θ1 θ2 θ3 boltzmannFactor) := by
    apply B.integral_mono _ _ (B.integrable_vandermonde_const w_min) hBoltzInt
    intro U
    unfold unnormalizedVandermondeBoltzmannWeight
    exact mul_le_mul_of_nonneg_left (hBoltzLow U)
      (weyl_vandermonde_haar_weight_nonneg (θ1 U) (θ2 U) (θ3 U))
  have hNorm : B.bochnerHaarIntegral (fun U => weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U)) = 1 :=
    B.vandermonde_haar_normalized
  rw [B.integral_smul_const w_min, hNorm, one_mul] at hLow
  have hHigh :
      B.bochnerHaarIntegral (unnormalizedVandermondeBoltzmannWeight θ1 θ2 θ3 boltzmannFactor) ≤
        B.bochnerHaarIntegral (fun U => weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U) * w_max) := by
    apply B.integral_mono _ _ hBoltzInt (B.integrable_vandermonde_const w_max)
    intro U
    unfold unnormalizedVandermondeBoltzmannWeight
    exact mul_le_mul_of_nonneg_left (hBoltzHigh U)
      (weyl_vandermonde_haar_weight_nonneg (θ1 U) (θ2 U) (θ3 U))
  rw [B.integral_smul_const w_max, hNorm, one_mul] at hHigh
  change w_min ≤ wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor at hLow
  change wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor ≤ w_max at hHigh
  exact ⟨hLow, hHigh, lt_of_lt_of_le hw_min_pos hLow⟩

/-- **Pointwise Non-Negativity & Exact Unit Bochner Normalization of the Radon-Nikodym Density `ρ_β(U)`:**
Whenever `0 ≤ boltzmannFactor U` for all `U : Config` and the partition function is strictly
positive (`0 < Z_β`), the Wilson-Gibbs Radon-Nikodym density satisfies:
1. `∀ U : Config, 0 ≤ wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U`
2. `(∫ U, wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U ∂μ_haar) = 1`. -/
theorem wilson_gibbs_radon_nikodym_density_nonneg_and_normalized
    {Config : Type*} [MeasurableSpace Config]
    (μ_haar : MeasureTheory.Measure Config)
    (θ1 θ2 θ3 boltzmannFactor : Config → ℝ)
    (hBoltzNonneg : ∀ U : Config, 0 ≤ boltzmannFactor U)
    (hZpos : 0 < wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor) :
    (∀ U : Config, 0 ≤ wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U) ∧
    (∫ U, wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U ∂μ_haar) = 1 := by
  constructor
  · intro U
    unfold wilsonGibbsRadonNikodymDensity unnormalizedVandermondeBoltzmannWeight
    have hJ := weyl_vandermonde_haar_weight_nonneg (θ1 U) (θ2 U) (θ3 U)
    have hB := hBoltzNonneg U
    positivity
  · have hSmul :
        (fun U => wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U) =
        (fun U => (1 / wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor) •
          unnormalizedVandermondeBoltzmannWeight θ1 θ2 θ3 boltzmannFactor U) := by
      funext U
      unfold wilsonGibbsRadonNikodymDensity
      simp [smul_eq_mul]
    rw [hSmul, MeasureTheory.integral_smul, smul_eq_mul]
    change (1 / wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor) *
      wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor = 1
    have hZne : wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor ≠ 0 :=
      ne_of_gt hZpos
    field_simp [hZne]

-- ============================================================================
-- SECTION 2: Radon-Nikodym Wilson-Gibbs Expectation Functional & 2-and-3 Invariance
-- ============================================================================

/-- Normalized Wilson-Gibbs Bochner expectation
`<Obs>_{Gibbs, β} = ∫ U, ρ_β(U) * Obs(U) ∂μ_haar` of an observable `Obs : Config → ℝ`. -/
noncomputable def wilsonGibbsBochnerExpectation {Config : Type*} [MeasurableSpace Config]
    (μ_haar : MeasureTheory.Measure Config)
    (θ1 θ2 θ3 boltzmannFactor Obs : Config → ℝ) : ℝ :=
  ∫ U, wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U * Obs U ∂μ_haar

/-- **Constant Preservation & Two-Sided Monotonicity Sandwich for the Radon-Nikodym Wilson-Gibbs Expectation:**
Whenever `0 < Z_β`, `∀ U, 0 ≤ boltzmannFactor U`, `ρ_β` is `μ_haar`-integrable, and `ρ_β * Obs`
is `μ_haar`-integrable with `∀ U, c_low ≤ Obs U ∧ Obs U ≤ c_high`:
1. `∀ c : ℝ, wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor (fun _ => c) = c`
2. `c_low ≤ wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor Obs`
3. `wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor Obs ≤ c_high`. -/
theorem wilson_gibbs_bochner_expectation_const_and_sandwich
    {Config : Type*} [MeasurableSpace Config]
    (μ_haar : MeasureTheory.Measure Config)
    (θ1 θ2 θ3 boltzmannFactor Obs : Config → ℝ)
    (c_low c_high : ℝ)
    (hBoltzNonneg : ∀ U : Config, 0 ≤ boltzmannFactor U)
    (hZpos : 0 < wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor)
    (hRhoInt : MeasureTheory.Integrable
      (wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor) μ_haar)
    (hObsInt : MeasureTheory.Integrable
      (fun U => wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U * Obs U) μ_haar)
    (hLow : ∀ U : Config, c_low ≤ Obs U)
    (hHigh : ∀ U : Config, Obs U ≤ c_high) :
    (∀ c : ℝ, wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor (fun _ => c) = c) ∧
    c_low ≤ wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor Obs ∧
    wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor Obs ≤ c_high := by
  have hRho :=
    wilson_gibbs_radon_nikodym_density_nonneg_and_normalized
      μ_haar θ1 θ2 θ3 boltzmannFactor hBoltzNonneg hZpos
  have hConst : ∀ c : ℝ,
      wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor (fun _ => c) = c := by
    intro c
    unfold wilsonGibbsBochnerExpectation
    have hEq :
        (fun U => wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U * c) =
        (fun U => c • wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U) := by
      funext U
      simp [smul_eq_mul, mul_comm]
    rw [hEq, MeasureTheory.integral_smul, smul_eq_mul, hRho.2, mul_one]
  have hIntConst : ∀ c : ℝ,
      MeasureTheory.Integrable
        (fun U => wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U * c) μ_haar := by
    intro c
    have hEq :
        (fun U => wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U * c) =
        (fun U => c • wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U) := by
      funext U
      simp [smul_eq_mul, mul_comm]
    rw [hEq]
    exact hRhoInt.smul c
  have hMonoLow :
      wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor (fun _ => c_low) ≤
        wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor Obs := by
    unfold wilsonGibbsBochnerExpectation
    apply MeasureTheory.integral_mono (hIntConst c_low) hObsInt
    intro U
    exact mul_le_mul_of_nonneg_left (hLow U) (hRho.1 U)
  rw [hConst c_low] at hMonoLow
  have hMonoHigh :
      wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor Obs ≤
        wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor (fun _ => c_high) := by
    unfold wilsonGibbsBochnerExpectation
    apply MeasureTheory.integral_mono hObsInt (hIntConst c_high)
    intro U
    exact mul_le_mul_of_nonneg_left (hHigh U) (hRho.1 U)
  rw [hConst c_high] at hMonoHigh
  exact ⟨hConst, hMonoLow, hMonoHigh⟩

/-- **Pointwise 2-and-3 Simultaneous Casimir Cancellation Under the Normalized Wilson-Gibbs Radon-Nikodym Density:**
Even when weighted by the full non-Abelian Wilson-Gibbs Radon-Nikodym density
`ρ_β(U) = Z_β^{-1} J_Vand(θ(U)) W_Boltz(U)`, any configuration-dependent 2-body/3-body area
mixing functional `w2Obs : Config → ℝ` cancels pointwise inside the Bochner integrand, yielding
`<w_2(U) E_2body + (1 - w_2(U)) E_3body>_{Gibbs, β} = -2 * g_s_sq` without truncation. -/
theorem wilson_gibbs_radon_nikodym_pointwise_2and3_casimir_invariance
    {Config : Type*} [MeasurableSpace Config]
    (μ_haar : MeasureTheory.Measure Config)
    (θ1 θ2 θ3 boltzmannFactor w2Obs : Config → ℝ)
    (g_s_sq : ℝ)
    (hBoltzNonneg : ∀ U : Config, 0 ≤ boltzmannFactor U)
    (hZpos : 0 < wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor) :
    wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor
      (fun U =>
        let c3 := casimirFundamental 3
        let c3bar := casimirAntisymmetricDiquark 3
        let v_diquark := casimirPairInteraction c3bar c3 c3
        let v_tube := casimirPairInteraction 0 c3bar c3
        w2Obs U * ((v_diquark + v_tube) * g_s_sq) +
          (1 - w2Obs U) * ((3 * v_diquark) * g_s_sq)) = -2 * g_s_sq := by
  have hRho :=
    wilson_gibbs_radon_nikodym_density_nonneg_and_normalized
      μ_haar θ1 θ2 θ3 boltzmannFactor hBoltzNonneg hZpos
  unfold wilsonGibbsBochnerExpectation
  have hPointwise :
      (fun U : Config =>
        wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U *
          (let c3 := casimirFundamental 3
           let c3bar := casimirAntisymmetricDiquark 3
           let v_diquark := casimirPairInteraction c3bar c3 c3
           let v_tube := casimirPairInteraction 0 c3bar c3
           w2Obs U * ((v_diquark + v_tube) * g_s_sq) +
             (1 - w2Obs U) * ((3 * v_diquark) * g_s_sq))) =
      (fun U : Config =>
        (-2 * g_s_sq) • wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U) := by
    funext U
    have hCas := su3_simultaneous_2body_and_3body_casimir_invariance (w2Obs U) g_s_sq
    dsimp only at hCas
    rw [hCas]
    simp [smul_eq_mul, mul_comm]
  rw [hPointwise, MeasureTheory.integral_smul, smul_eq_mul, hRho.2, mul_one]

-- ============================================================================
-- SECTION 3: Two-Zone Partition Function Split & Untruncated Radon-Nikodym Defect Bound
-- ============================================================================

/-- **Two-Zone Partition Function Split (`Z_β = Z_{β, small} + Z_{β, large}`) & Small-Field Denominator Dominance:**
Under any two-zone partition of unity `isTwoZonePartitionOfUnity χ_small χ_large` on `Config`,
the Wilson-Gibbs partition function splits via `MeasureTheory.integral_add` into
`Z_β = Z_{β, small} + Z_{β, large}`, and whenever `0 < Z_{β, small}` and `0 ≤ Z_{β, large}`:
1. `Z_{β, small} ≤ Z_β` and `0 < Z_β`
2. `(1 / Z_{β, small}) - (1 / Z_β) = Z_{β, large} / (Z_{β, small} * Z_β) ≥ 0`
3. For every non-negative large-field numerator `0 ≤ N_large`,
   `N_large * (1 / Z_β) ≤ N_large * (1 / Z_{β, small})`. -/
theorem wilson_gibbs_two_zone_partition_function_decomposition_and_ratio_bound
    {Config : Type*} [MeasurableSpace Config]
    (μ_haar : MeasureTheory.Measure Config)
    (θ1 θ2 θ3 boltzmannFactor χ_small χ_large : Config → ℝ)
    (N_large : ℝ)
    (hN_nonneg : 0 ≤ N_large)
    (hPart : isTwoZonePartitionOfUnity χ_small χ_large)
    (hBoltzNonneg : ∀ U : Config, 0 ≤ boltzmannFactor U)
    (hIntSmallZ : MeasureTheory.Integrable
      (fun U => weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U) *
        (χ_small U * boltzmannFactor U)) μ_haar)
    (hIntLargeZ : MeasureTheory.Integrable
      (fun U => weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U) *
        (χ_large U * boltzmannFactor U)) μ_haar)
    (hZ_small_pos : 0 < (∫ U, weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U) *
        (χ_small U * boltzmannFactor U) ∂μ_haar)) :
    let J := fun U : Config => weylVandermondeHaarWeight (θ1 U) (θ2 U) (θ3 U)
    let Z_small := ∫ U, J U * (χ_small U * boltzmannFactor U) ∂μ_haar
    let Z_large := ∫ U, J U * (χ_large U * boltzmannFactor U) ∂μ_haar
    let Z_total := wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor
    Z_total = Z_small + Z_large ∧
    0 ≤ Z_large ∧
    Z_small ≤ Z_total ∧
    0 < Z_total ∧
    (1 / Z_small) - (1 / Z_total) = Z_large / (Z_small * Z_total) ∧
    N_large * (1 / Z_total) ≤ N_large * (1 / Z_small) := by
  intro J Z_small Z_large Z_total
  have hSplit : Z_total = Z_small + Z_large :=
    mathlib_bochner_integral_two_zone_partition_split
      μ_haar J boltzmannFactor χ_small χ_large hPart.2.2 hIntSmallZ hIntLargeZ
  have hZ_large_nonneg : 0 ≤ Z_large := by
    apply MeasureTheory.integral_nonneg
    intro U
    exact (two_zone_weighted_nonneg_of_nonneg J boltzmannFactor χ_small χ_large hPart
      (fun V => weyl_vandermonde_haar_weight_nonneg (θ1 V) (θ2 V) (θ3 V)) hBoltzNonneg U).2.1
  have hZ_small_le : Z_small ≤ Z_total := by linarith
  have hZ_total_pos : 0 < Z_total := by linarith
  have hInvId : (1 / Z_small) - (1 / Z_total) = Z_large / (Z_small * Z_total) := by
    have h1 : Z_small ≠ 0 := ne_of_gt hZ_small_pos
    have h2 : Z_total ≠ 0 := ne_of_gt hZ_total_pos
    rw [hSplit]
    have h3 : Z_small + Z_large ≠ 0 := by linarith
    field_simp [h1, h3]
    ring
  have hQuotNonneg : 0 ≤ Z_large / (Z_small * Z_total) := by
    have hDenPos : 0 < Z_small * Z_total := mul_pos hZ_small_pos hZ_total_pos
    exact div_nonneg hZ_large_nonneg (le_of_lt hDenPos)
  have hInvLe : 1 / Z_total ≤ 1 / Z_small := by linarith
  have hMulLe : N_large * (1 / Z_total) ≤ N_large * (1 / Z_small) :=
    mul_le_mul_of_nonneg_left hInvLe hN_nonneg
  exact ⟨hSplit, hZ_large_nonneg, hZ_small_le, hZ_total_pos, hInvId, hMulLe⟩

/-- **Untruncated Two-Zone Radon-Nikodym Wilson-Gibbs Defect Sandwich Over `LatticeGaugeField4D L G`:**
For any 4D lattice gauge measure `(LatticeGaugeField4D L G, μ_haar)` with normalized
Wilson-Gibbs Radon-Nikodym density `ρ_β(U) = wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U`,
if a two-zone partition of unity `isTwoZonePartitionOfUnity χ_small χ_large` has its small-field
zone clamped by the `K`-step dyadic 45-loop cascade and its large-field zone damped by the
80-neighbor hyper-collar Peierls tail, then the untruncated normalized Wilson-Gibbs area defect
`d_Gibbs(L, β) = wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor (fun U => sigma * areaObs U)`
satisfies:
1. Exact two-zone Gibbs additivity:
   `d_Gibbs = (∫ U, ρ_β U * (χ_small U * (sigma * areaObs U)) ∂μ_haar) + (∫ U, ρ_β U * (χ_large U * (sigma * areaObs U)) ∂μ_haar)`
2. `0 ≤ d_Gibbs < untruncatedSmallPlusLargePeierlsEnvelope < 1 / 108846 < 1 / 1222`. -/
theorem wilson_gibbs_untruncated_two_zone_bochner_defect_sandwich
    (L K : ℕ) (G : Type*) [MeasurableSpace (LatticeGaugeField4D L G)]
    (μ_haar : MeasureTheory.Measure (LatticeGaugeField4D L G))
    (θ1 θ2 θ3 boltzmannFactor areaObs χ_small χ_large : LatticeGaugeField4D L G → ℝ)
    (sigma : ℝ)
    (hBoltzNonneg : ∀ U, 0 ≤ boltzmannFactor U)
    (hZpos : 0 < wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor)
    (hRhoInt : MeasureTheory.Integrable
      (wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor) μ_haar)
    (hSig : 0 ≤ sigma)
    (hAreaNonneg : ∀ U, 0 ≤ areaObs U)
    (hPart : isTwoZonePartitionOfUnity χ_small χ_large)
    (hIntSmall : MeasureTheory.Integrable
      (fun U => wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U *
        (χ_small U * (sigma * areaObs U))) μ_haar)
    (hIntLarge : MeasureTheory.Integrable
      (fun U => wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U *
        (χ_large U * (sigma * areaObs U))) μ_haar)
    (hSmallDyadic : ∀ U,
      χ_small U * (sigma * areaObs U) ≤ dyadicPartialCascadeDefect K)
    (hLargePeierls : ∀ U,
      χ_large U * (sigma * areaObs U) ≤ peierls80NeighborHyperCollarTailBound) :
    let ρ := wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor
    let d_Gibbs := wilsonGibbsBochnerExpectation μ_haar θ1 θ2 θ3 boltzmannFactor
      (fun U => sigma * areaObs U)
    d_Gibbs =
      (∫ U, ρ U * (χ_small U * (sigma * areaObs U)) ∂μ_haar) +
        (∫ U, ρ U * (χ_large U * (sigma * areaObs U)) ∂μ_haar) ∧
    0 ≤ d_Gibbs ∧
    d_Gibbs < untruncatedSmallPlusLargePeierlsEnvelope ∧
    d_Gibbs < (1 / 108846 : ℝ) ∧
    d_Gibbs < (1 / 1222 : ℝ) := by
  intro ρ d_Gibbs
  have hRho :=
    wilson_gibbs_radon_nikodym_density_nonneg_and_normalized
      μ_haar θ1 θ2 θ3 boltzmannFactor hBoltzNonneg hZpos
  have hSplit :=
    mathlib_bochner_integral_two_zone_partition_split
      μ_haar ρ (fun U => sigma * areaObs U) χ_small χ_large hPart.2.2 hIntSmall hIntLarge
  have hSmallSandwich :=
    wilson_gibbs_bochner_expectation_const_and_sandwich
      μ_haar θ1 θ2 θ3 boltzmannFactor
      (fun U => χ_small U * (sigma * areaObs U))
      0 (dyadicPartialCascadeDefect K)
      hBoltzNonneg hZpos hRhoInt hIntSmall
      (fun U => mul_nonneg (hPart.1 U) (mul_nonneg hSig (hAreaNonneg U)))
      hSmallDyadic
  have hLargeSandwich :=
    wilson_gibbs_bochner_expectation_const_and_sandwich
      μ_haar θ1 θ2 θ3 boltzmannFactor
      (fun U => χ_large U * (sigma * areaObs U))
      0 peierls80NeighborHyperCollarTailBound
      hBoltzNonneg hZpos hRhoInt hIntLarge
      (fun U => mul_nonneg (hPart.2.1 U) (mul_nonneg hSig (hAreaNonneg U)))
      hLargePeierls
  unfold wilsonGibbsBochnerExpectation at hSmallSandwich hLargeSandwich
  have hDyadicLt : dyadicPartialCascadeDefect K < (3 / 349432 : ℝ) :=
    (multiscale_dyadic_45loop_clamped_defect_lt_nine_layer_envelope K).1
  have hEnv := untruncated_small_plus_large_peierls_lt_nine_layer_envelope
  have hd_nonneg : 0 ≤ d_Gibbs := by
    change 0 ≤ ∫ U, ρ U * (sigma * areaObs U) ∂μ_haar
    rw [hSplit]
    linarith [hSmallSandwich.2.1, hLargeSandwich.2.1]
  have hd_lt_env : d_Gibbs < untruncatedSmallPlusLargePeierlsEnvelope := by
    change (∫ U, ρ U * (sigma * areaObs U) ∂μ_haar) < untruncatedSmallPlusLargePeierlsEnvelope
    rw [hSplit]
    unfold untruncatedSmallPlusLargePeierlsEnvelope
    linarith [hSmallSandwich.2.2, hLargeSandwich.2.2, hDyadicLt]
  exact ⟨hSplit, hd_nonneg, hd_lt_env,
         lt_trans hd_lt_env hEnv.2.2.2.1,
         lt_trans (lt_trans hd_lt_env hEnv.2.2.2.2.1) hEnv.2.2.2.2.2⟩

-- ============================================================================
-- SECTION 4: Twelve-Module Left-Hand-Side Master Synthesis (Modules I–XII)
-- ============================================================================

/-- **Twelve-Module Left-Hand-Side Master Synthesis (Normalized Wilson-Gibbs Radon-Nikodym Density on Mathlib Bochner Space):**
Unifies all twelve Left-Hand-Side `PhysicalMechanism` modules (Modules I–XII) over
`LatticeGaugeField4D L G` across arbitrary lattice volume `L : ℕ`, dyadic refinement depths
`K1, K2 : ℕ`, crossover coupling `β ∈ [1/5, 6]`, and physical renormalization scale `μ_phys > 0`
under the honest Tier 2 epistemic lock (`false, false, false`):
1. Epistemic Lock: `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`.
2. Partition Function Positivity & Radon-Nikodym Normalization:
   `0 < w_min ≤ Z_β(L, β) ≤ w_max` and `(∫ U, ρ_β(U) ∂(μ_haar β)) = 1`.
3. Fluctuating 2-and-3 Casimir Invariance under `ρ_β`: `<E_{2and3}>_{Gibbs, β} = -2 * g_s_sq`.
4. Exact Dyadic Projective Cauchy Convergence:
   `dyadicPartialCascadeDefect K2 - dyadicPartialCascadeDefect K1 = (3 / 349432) * ((1 / 16)^K1 - (1 / 16)^K2)`.
5. Untruncated Two-Zone Normalized Wilson-Gibbs Defect Bound:
   `0 ≤ d_Gibbs(L, β) < 1 / 108846 < 1 / 1222`.
6. Reconstructed Physical Wightman Glueball Mass-Gap Hierarchy (`∀ μ_phys > 0`):
   `0 < (284/1000) * μ_phys < m_{0++}^W < (1424/1000) * μ_phys < m_{2++}^W < (1784/1000) * μ_phys < m_{0-+}^W`
   and `(886/1000) * μ_phys^2 < σ_phys^W`. -/
theorem lhs_twelve_module_wilson_gibbs_radon_nikodym_bochner_master_synthesis
    (L K1 K2 : ℕ) (G : Type*) [MeasurableSpace (LatticeGaugeField4D L G)]
    (μ_haar : ℝ → MeasureTheory.Measure (LatticeGaugeField4D L G))
    (θ1 θ2 θ3 boltzmannFactor areaObs w2Obs χ_small χ_large :
      ℝ → LatticeGaugeField4D L G → ℝ)
    (sigma : ℝ → ℝ)
    (β w_min w_max g_s_sq μ_phys : ℝ)
    (hβ : inCrossoverBelt β) (hw_min_pos : 0 < w_min) (hμ_phys : 0 < μ_phys)
    (hLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false)
    (hNeutral : ∀ U, isSU3CartanNeutral (θ1 β U) (θ2 β U) (θ3 β U))
    (hVandInt : MeasureTheory.Integrable
      (fun U => weylVandermondeHaarWeight (θ1 β U) (θ2 β U) (θ3 β U)) (μ_haar β))
    (hVandNorm :
      (∫ U, weylVandermondeHaarWeight (θ1 β U) (θ2 β U) (θ3 β U) ∂(μ_haar β)) = 1)
    (hBoltzInt : MeasureTheory.Integrable
      (unnormalizedVandermondeBoltzmannWeight (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β)) (μ_haar β))
    (hBoltzLow : ∀ U, w_min ≤ boltzmannFactor β U)
    (hBoltzHigh : ∀ U, boltzmannFactor β U ≤ w_max)
    (hRhoInt : MeasureTheory.Integrable
      (wilsonGibbsRadonNikodymDensity (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β)) (μ_haar β))
    (hSig : 0 ≤ sigma β)
    (hAreaNonneg : ∀ U, 0 ≤ areaObs β U)
    (hPart : isTwoZonePartitionOfUnity (χ_small β) (χ_large β))
    (hIntSmall : MeasureTheory.Integrable
      (fun U => wilsonGibbsRadonNikodymDensity (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β) U *
        (χ_small β U * (sigma β * areaObs β U))) (μ_haar β))
    (hIntLarge : MeasureTheory.Integrable
      (fun U => wilsonGibbsRadonNikodymDensity (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β) U *
        (χ_large β U * (sigma β * areaObs β U))) (μ_haar β))
    (hSmallDyadic : ∀ U,
      χ_small β U * (sigma β * areaObs β U) ≤ dyadicPartialCascadeDefect K1)
    (hLargePeierls : ∀ U,
      χ_large β U * (sigma β * areaObs β U) ≤ peierls80NeighborHyperCollarTailBound) :
    let Z_β := wilsonGibbsPartitionFunction (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β)
    let ρ_β := wilsonGibbsRadonNikodymDensity (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β)
    let d_Gibbs := wilsonGibbsBochnerExpectation (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β)
      (fun U => sigma β * areaObs β U)
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false ∧
    (w_min ≤ Z_β ∧ Z_β ≤ w_max ∧ 0 < Z_β ∧ (∫ U, ρ_β U ∂(μ_haar β)) = 1) ∧
    (wilsonGibbsBochnerExpectation (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β)
      (fun U =>
        let c3 := casimirFundamental 3
        let c3bar := casimirAntisymmetricDiquark 3
        let v_diquark := casimirPairInteraction c3bar c3 c3
        let v_tube := casimirPairInteraction 0 c3bar c3
        w2Obs β U * ((v_diquark + v_tube) * g_s_sq) +
          (1 - w2Obs β U) * ((3 * v_diquark) * g_s_sq)) = -2 * g_s_sq) ∧
    (dyadicPartialCascadeDefect K2 - dyadicPartialCascadeDefect K1 =
      dyadicContinuumLimitCoreDefect * ((1 / 16 : ℝ) ^ K1 - (1 / 16 : ℝ) ^ K2)) ∧
    0 ≤ d_Gibbs ∧
    d_Gibbs < (1 / 108846 : ℝ) ∧
    (284 / 1000 : ℝ) * μ_phys < wightmanPhysicalMass0pp μ_phys d_Gibbs ∧
    wightmanPhysicalMass0pp μ_phys d_Gibbs < (1424 / 1000 : ℝ) * μ_phys ∧
    (1424 / 1000 : ℝ) * μ_phys < wightmanPhysicalMass2pp μ_phys d_Gibbs ∧
    wightmanPhysicalMass2pp μ_phys d_Gibbs < (1784 / 1000 : ℝ) * μ_phys ∧
    (1784 / 1000 : ℝ) * μ_phys < wightmanPhysicalMass0mp μ_phys d_Gibbs ∧
    (886 / 1000 : ℝ) * (μ_phys ^ 2) < wightmanPhysicalStringTension μ_phys d_Gibbs := by
  intro Z_β ρ_β d_Gibbs
  have hZ :=
    wilson_gibbs_partition_function_sandwich_and_pos
      (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β) w_min w_max hw_min_pos
      hNeutral hVandInt hVandNorm hBoltzInt hBoltzLow hBoltzHigh
  have hBoltzNonneg : ∀ U, 0 ≤ boltzmannFactor β U :=
    fun U => le_trans (le_of_lt hw_min_pos) (hBoltzLow U)
  have hRho :=
    wilson_gibbs_radon_nikodym_density_nonneg_and_normalized
      (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β) hBoltzNonneg hZ.2.2
  have hCas23 :=
    wilson_gibbs_radon_nikodym_pointwise_2and3_casimir_invariance
      (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β) (w2Obs β) g_s_sq
      hBoltzNonneg hZ.2.2
  have hCauchy := (dyadic_projective_cauchy_difference_exact_and_bound K1 K2).1
  have hGibbsSand :=
    wilson_gibbs_untruncated_two_zone_bochner_defect_sandwich
      L K1 G (μ_haar β) (θ1 β) (θ2 β) (θ3 β) (boltzmannFactor β) (areaObs β)
      (χ_small β) (χ_large β) (sigma β)
      hBoltzNonneg hZ.2.2 hRhoInt hSig hAreaNonneg hPart hIntSmall hIntLarge
      hSmallDyadic hLargePeierls
  dsimp only at hGibbsSand
  have hWightman :=
    wightman_physical_mass_spectrum_from_untruncated_bochner_defect
      μ_phys d_Gibbs hμ_phys hGibbsSand.2.1 hGibbsSand.2.2.2.2
  have _ := hβ
  exact ⟨hLock,
         ⟨hZ.1, hZ.2.1, hZ.2.2, hRho.2⟩,
         hCas23,
         hCauchy,
         hGibbsSand.2.1,
         hGibbsSand.2.2.2.1,
         hWightman.2.1, hWightman.2.2.1, hWightman.2.2.2.1,
         hWightman.2.2.2.2.1, hWightman.2.2.2.2.2.1, hWightman.2.2.2.2.2.2⟩

-- ============================================================================
-- SECTION 5: Nonempty Witness Structure for VerifyNoTraps AST Audit
-- ============================================================================

/-- Master witness structure packaging the Wilson-Gibbs Radon-Nikodym density normalization,
two-zone partition function denominator dominance, and Tier 2 epistemic lock for
`VerifyNoTraps.lean`. -/
structure WilsonGibbsRadonNikodymDensityAndPartitionPositivityBochnerWitness : Prop where
  radon_nikodym_unit_integral :
    ∀ {Config : Type} [MeasurableSpace Config]
      (μ_haar : MeasureTheory.Measure Config)
      (θ1 θ2 θ3 boltzmannFactor : Config → ℝ),
      (∀ U : Config, 0 ≤ boltzmannFactor U) →
      0 < wilsonGibbsPartitionFunction μ_haar θ1 θ2 θ3 boltzmannFactor →
      (∫ U, wilsonGibbsRadonNikodymDensity μ_haar θ1 θ2 θ3 boltzmannFactor U ∂μ_haar) = 1
  tier2_lock_preserved :
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Master witness theorem for `VerifyNoTraps.lean`. -/
theorem lhs_wilson_gibbs_radon_nikodym_density_and_partition_positivity_bochner_witness :
    WilsonGibbsRadonNikodymDensityAndPartitionPositivityBochnerWitness :=
  ⟨fun μ_haar θ1 θ2 θ3 boltzmannFactor hNonneg hZpos =>
    (wilson_gibbs_radon_nikodym_density_nonneg_and_normalized
      μ_haar θ1 θ2 θ3 boltzmannFactor hNonneg hZpos).2,
   ⟨rfl, rfl, rfl⟩⟩

/-- Nonempty instance for `VerifyNoTraps` AST audit registration. -/
instance : Nonempty WilsonGibbsRadonNikodymDensityAndPartitionPositivityBochnerWitness :=
  ⟨lhs_wilson_gibbs_radon_nikodym_density_and_partition_positivity_bochner_witness⟩

#print axioms wilson_gibbs_partition_function_sandwich_and_pos
#print axioms wilson_gibbs_radon_nikodym_density_nonneg_and_normalized
#print axioms wilson_gibbs_bochner_expectation_const_and_sandwich
#print axioms wilson_gibbs_radon_nikodym_pointwise_2and3_casimir_invariance
#print axioms wilson_gibbs_two_zone_partition_function_decomposition_and_ratio_bound
#print axioms wilson_gibbs_untruncated_two_zone_bochner_defect_sandwich
#print axioms lhs_twelve_module_wilson_gibbs_radon_nikodym_bochner_master_synthesis
#print axioms lhs_wilson_gibbs_radon_nikodym_density_and_partition_positivity_bochner_witness

end YangMillsBlueprint.PhysicalMechanism.WilsonGibbsRadonNikodymDensityAndPartitionPositivityBochner