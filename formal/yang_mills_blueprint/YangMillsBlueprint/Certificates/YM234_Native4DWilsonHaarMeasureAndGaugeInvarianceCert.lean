import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Tactic.Group
import Mathlib.Tactic.FinCases
import Mathlib.Tactic

/-!
# YM234 (Phase 2A): Native Continuous 4D Wilson-Haar Measure, Local `G^{L⁴}` Gauge Invariance,
# and Partition-Function Open-Ball Positivity

Ports the actual continuous `MeasureTheory.haarMeasure` 4D lattice gauge formulation natively into
`YangMillsBlueprint`:
1. `ym234_plaquette_gauge_covariance_and_action_invariance`: Proves exact `G^{L⁴}` local gauge
   invariance, vacuum vanishing, non-negativity, and product-topology continuity of `wilsonAction4D`.
2. `ym234_wilson_partition_haar_open_ball_positivity_and_upper_one`: On Mathlib's normalized compact
   `wilsonHaar4D L G`, proves `0 < μ.real B_η * exp(-β η) ≤ Z_{L,β} ≤ 1` for every `L ≥ 1`, `β ≥ 0`,
   and open small-field radius `η > 0`.

Author: Qamar Munawer
Date: November 27, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set

/-- 4D periodic hypercubic lattice sites `(Fin L)⁴`. -/
abbrev Site4D (L : ℕ) := Fin L × Fin L × Fin L × Fin L

/-- Continuous 4D lattice gauge field configuration space `Ω_{L,G} = (Site4D L × Fin 4) → G`. -/
abbrev GaugeField4D (L : ℕ) (G : Type*) := (Site4D L × Fin 4) → G

/-- Periodic unit lattice shift `x + e_μ` on `(Fin L)⁴`. -/
def shiftSite4D (L : ℕ) [NeZero L] (x : Site4D L) (μ : Fin 4) : Site4D L :=
  let step (i : Fin L) : Fin L := ⟨(i.val + 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩
  match μ with
  | ⟨0, _⟩ => (step x.1, x.2.1, x.2.2.1, x.2.2.2)
  | ⟨1, _⟩ => (x.1, step x.2.1, x.2.2.1, x.2.2.2)
  | ⟨2, _⟩ => (x.1, x.2.1, step x.2.2.1, x.2.2.2)
  | ⟨3, _⟩ => (x.1, x.2.1, x.2.2.1, step x.2.2.2)

/-- Exact commutativity of 4D unit shifts `(x + e_μ) + e_ν = (x + e_ν) + e_μ`. -/
theorem shiftSite4D_comm (L : ℕ) [NeZero L] (x : Site4D L) (μ ν : Fin 4) :
    shiftSite4D L (shiftSite4D L x μ) ν = shiftSite4D L (shiftSite4D L x ν) μ := by
  fin_cases μ <;> fin_cases ν <;> rfl

/-- Oriented 4D Wilson plaquette holonomy `U_μ(x) U_ν(x + e_μ) U_μ(x + e_ν)⁻¹ U_ν(x)⁻¹`. -/
def plaquetteHolonomy4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (ω : GaugeField4D L G) (x : Site4D L) (μ ν : Fin 4) : G :=
  ω (x, μ) * ω (shiftSite4D L x μ, ν) * (ω (shiftSite4D L x ν, μ))⁻¹ * (ω (x, ν))⁻¹

/-- Local `G^{L⁴}` lattice gauge transformation `ω^g(x, μ) = g(x) ω(x, μ) g(x + e_μ)⁻¹`. -/
def gaugeTransform4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (g : Site4D L → G) (ω : GaugeField4D L G) : GaugeField4D L G :=
  fun ⟨x, μ⟩ => g x * ω (x, μ) * (g (shiftSite4D L x μ))⁻¹

/-- Unscaled 4D Wilson plaquette defect sum `S₁(ω) = ∑_{x,μ,ν} (1 - χ(U_plaq))`. -/
def wilsonBaseDefect4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (ω : GaugeField4D L G) : ℝ :=
  ∑ x : Site4D L, ∑ μ : Fin 4, ∑ ν : Fin 4, (1 - χ (plaquetteHolonomy4D L ω x μ ν))

/-- Full 4D Wilson gauge action `S_{W,L,β}(ω) = β * S₁(ω)`. -/
def wilsonAction4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (β : ℝ) (ω : GaugeField4D L G) : ℝ :=
  β * wilsonBaseDefect4D L χ ω

/-- 1. UNCONDITIONAL 4D PLAQUETTE GAUGE COVARIANCE & ACTION INVARIANCE (`0` AXIOMS): -/
theorem ym234_plaquette_gauge_covariance_and_action_invariance
    (L : ℕ) [NeZero L] {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (χ : G → ℝ) (hχ_cont : Continuous χ)
    (hχ_one : χ 1 = 1) (hχ_le_one : ∀ u : G, χ u ≤ 1)
    (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u) :
    (∀ (g : Site4D L → G) (ω : GaugeField4D L G) (x : Site4D L) (μ ν : Fin 4),
      plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ ν =
        g x * plaquetteHolonomy4D L ω x μ ν * (g x)⁻¹) ∧
    wilsonBaseDefect4D L χ 1 = 0 ∧
    (∀ ω : GaugeField4D L G, 0 ≤ wilsonBaseDefect4D L χ ω) ∧
    (∀ (β : ℝ) (g : Site4D L → G) (ω : GaugeField4D L G),
      wilsonAction4D L χ β (gaugeTransform4D L g ω) = wilsonAction4D L χ β ω) ∧
    Continuous (wilsonBaseDefect4D L χ) := by
  have hcov : ∀ (g : Site4D L → G) (ω : GaugeField4D L G) (x : Site4D L) (μ ν : Fin 4),
      plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ ν =
        g x * plaquetteHolonomy4D L ω x μ ν * (g x)⁻¹ := by
    intro g ω x μ ν
    dsimp [plaquetteHolonomy4D, gaugeTransform4D]
    rw [shiftSite4D_comm L x ν μ]
    group
  refine ⟨hcov, ?_, ?_, ?_, ?_⟩
  · simp [wilsonBaseDefect4D, plaquetteHolonomy4D, hχ_one]
  · intro ω
    unfold wilsonBaseDefect4D
    exact Finset.sum_nonneg (fun x _ => Finset.sum_nonneg (fun μ _ =>
      Finset.sum_nonneg (fun ν _ => sub_nonneg.mpr (hχ_le_one _))))
  · intro β g ω
    unfold wilsonAction4D wilsonBaseDefect4D
    congr 1
    refine Finset.sum_congr rfl (fun x _ => Finset.sum_congr rfl (fun μ _ =>
      Finset.sum_congr rfl (fun ν _ => ?_)))
    rw [hcov, hχ_conj]
  · unfold wilsonBaseDefect4D
    refine continuous_finset_sum _ (fun x _ => continuous_finset_sum _ (fun μ _ =>
      continuous_finset_sum _ (fun ν _ => continuous_const.sub (hχ_cont.comp ?_))))
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv

section ContinuousHaarMeasure4D

variable (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]

/-- Normalized continuous Haar probability measure on `GaugeField4D L G`. -/
noncomputable def wilsonHaar4D : Measure (GaugeField4D L G) :=
  haarMeasure (⊤ : PositiveCompacts (GaugeField4D L G))

instance wilsonHaar4D_isHaarMeasure : IsHaarMeasure (wilsonHaar4D L G) :=
  isHaarMeasure_haarMeasure (⊤ : PositiveCompacts (GaugeField4D L G))

instance wilsonHaar4D_isProbabilityMeasure : IsProbabilityMeasure (wilsonHaar4D L G) :=
  ⟨by unfold wilsonHaar4D; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩

/-- Continuous 4D Wilson Boltzmann weight `exp(-S_{W,L,β}(ω))`. -/
noncomputable def wilsonBoltzmannWeight4D (χ : G → ℝ) (β : ℝ) (ω : GaugeField4D L G) : ℝ :=
  Real.exp (-wilsonAction4D L χ β ω)

/-- Continuous 4D Wilson-Haar partition function `Z_{L,β}`. -/
noncomputable def wilsonPartition4D (χ : G → ℝ) (β : ℝ) : ℝ :=
  ∫ ω : GaugeField4D L G, wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G)

theorem wilsonBoltzmannWeight4D_integrable
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u) (β : ℝ) :
    Continuous (wilsonBoltzmannWeight4D L G χ β) ∧
    Integrable (wilsonBoltzmannWeight4D L G χ β) (wilsonHaar4D L G) := by
  have hS1_cont := (ym234_plaquette_gauge_covariance_and_action_invariance L χ hχ_cont hχ_one hχ_le_one hχ_conj).2.2.2.2
  have hw_cont : Continuous (wilsonBoltzmannWeight4D L G χ β) := by
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    exact Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hS1_cont))
  exact ⟨hw_cont, hw_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)⟩

/-- 2. UNCONDITIONAL 4D WILSON-HAAR PARTITION SANDWICH (`0 < Z_{L,β} ≤ 1`, `0` AXIOMS): -/
theorem ym234_wilson_partition_haar_open_ball_positivity_and_upper_one
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (β η : ℝ) (hβ : 0 ≤ β) (hη : 0 < η) :
    let B_η : Set (GaugeField4D L G) := {ω | wilsonBaseDefect4D L χ ω < η}
    let μ := wilsonHaar4D L G
    0 < μ.real B_η ∧
    μ.real B_η * Real.exp (-(β * η)) ≤ wilsonPartition4D L G χ β ∧
    wilsonPartition4D L G χ β ≤ 1 ∧
    0 < wilsonPartition4D L G χ β := by
  intro B_η μ
  have h_base := ym234_plaquette_gauge_covariance_and_action_invariance L χ hχ_cont hχ_one hχ_le_one hχ_conj
  have hS1_one := h_base.2.1
  have hS1_nonneg := h_base.2.2.1
  have hS1_cont := h_base.2.2.2.2
  have hw_int := (wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β).2
  have hB_open : IsOpen B_η := isOpen_Iio.preimage hS1_cont
  have hB_ne : B_η.Nonempty := ⟨1, by simp [B_η, hS1_one, hη]⟩
  have hμB_enn : 0 < μ B_η := hB_open.measure_pos μ hB_ne
  have hμB_real : 0 < μ.real B_η := by
    rw [Measure.real]
    exact ENNReal.toReal_pos hμB_enn.ne' (measure_ne_top μ B_η)
  have h_on_B : ∀ ω ∈ B_η, Real.exp (-(β * η)) ≤ wilsonBoltzmannWeight4D L G χ β ω := by
    intro ω hω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    have hle : β * wilsonBaseDefect4D L χ ω ≤ β * η :=
      mul_le_mul_of_nonneg_left (le_of_lt hω) hβ
    exact Real.exp_le_exp.mpr (neg_le_neg hle)
  have h_set_lb : μ.real B_η * Real.exp (-(β * η)) ≤ ∫ ω in B_η, wilsonBoltzmannWeight4D L G χ β ω ∂μ := by
    have hm := setIntegral_mono_on integrableOn_const hw_int.integrableOn hB_open.measurableSet h_on_B
    rw [setIntegral_const, smul_eq_mul] at hm
    exact hm
  have hw_ae_nonneg : 0 ≤ᵐ[μ] wilsonBoltzmannWeight4D L G χ β :=
    Filter.Eventually.of_forall (fun _ => le_of_lt (Real.exp_pos _))
  have h_lb : μ.real B_η * Real.exp (-(β * η)) ≤ wilsonPartition4D L G χ β :=
    le_trans h_set_lb (setIntegral_le_integral hw_int hw_ae_nonneg)
  have h_le_one : ∀ ω : GaugeField4D L G, wilsonBoltzmannWeight4D L G χ β ω ≤ 1 := by
    intro ω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    have h_prod : 0 ≤ β * wilsonBaseDefect4D L χ ω := mul_nonneg hβ (hS1_nonneg ω)
    calc Real.exp (-(β * wilsonBaseDefect4D L χ ω))
      _ ≤ Real.exp 0 := Real.exp_le_exp.mpr (by linarith)
      _ = 1 := Real.exp_zero
  have h_ub : wilsonPartition4D L G χ β ≤ 1 := by
    unfold wilsonPartition4D
    have hm := integral_mono hw_int (integrable_const (1 : ℝ)) h_le_one
    have h1 : (∫ _ : GaugeField4D L G, (1 : ℝ) ∂μ) = 1 := by
      rw [integral_const, smul_eq_mul, mul_one, Measure.real, measure_univ, ENNReal.toReal_one]
    linarith
  exact ⟨hμB_real, h_lb, h_ub, lt_of_lt_of_le (mul_pos hμB_real (Real.exp_pos _)) h_lb⟩

end ContinuousHaarMeasure4D

end YangMillsBlueprint.Certificates
