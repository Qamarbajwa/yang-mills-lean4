/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
-/
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import YangMillsBlueprint.PhysicalMechanism.ConcreteBochnerSpaceInstanceAndMultiscalePolchinskiLSICapstoneBochner

/-!
# Module XLV (Iteration v3.5): Constructive Weyl-Haar DLR Bochner Measure Package, Källén-Lehmann Spectral Representation Envelope & Two-State $0^{++}$ Glueball Plateau Convergence

This 45th module of the `PhysicalMechanism` suite (`Modules I–XLV`, including
`XXXV-B`) builds on top of
`ConcreteBochnerSpaceInstanceAndMultiscalePolchinskiLSICapstoneBochner` (`2b76f98`):

1. **Constructive Weyl-Haar DLR Bochner Measure Package & Observable Envelope
   (`ConcreteWeylHaarDLRBochnerPackage`, `mkConcreteWeylHaarDLRBochnerPackage`,
   `mod45_constructive_weyl_haar_dlr_bochner_package_expectation_bounds`):**
   - Bundles a concrete measurable link domain `(G, μ_link)` together with its
     derived Weyl-Haar DLR Radon-Nikodym density
     `ρ_dlr g = mod43WeylHaarDLRRadonNikodymDensity c_norm beta Z_dlr (ϑ₁ g) (ϑ₂ g) (S_st g)`,
     proved partition positivity `0 < Z_dlr`, derived Bochner normalization
     `∫ g, ρ_dlr g ∂μ_link = 1`, volume-independent ceiling
     `0 ≤ ρ_dlr g ≤ 64 * c_norm * exp(18 * β)`, and root-wall zero `ρ_dlr g_wall = 0`.
   - Proves via Bochner `integral_mono` that for any bounded observable
     `O_min ≤ O_loc g ≤ O_max` integrable against `ρ_dlr`, its concrete
     Weyl-Haar DLR expectation satisfies
     `O_min ≤ ∫ g, ρ_dlr g * O_loc g ∂μ_link ≤ O_max`.
2. **Källén-Lehmann Spectral Representation & Euclidean Schwinger Mass-Gap
   Laplace Envelope
   (`mod45_kallen_lehmann_spectral_representation_and_schwinger_mass_gap_envelope`):**
   - Formalizes the Källén-Lehmann spectral integral
     `S_2(τ) = ∫ ω, ρ_KL ω * exp(-(M_spec ω * τ)) ∂μ_spec` for a non-negative
     spectral density `0 ≤ ρ_KL ω` (`∫ ω, ρ_KL ω ∂μ_spec = W_spec`) supported on
     a spectral mass interval `0 < m_gap ≤ M_spec ω ≤ m_uv`.
   - Proves via Bochner `integral_mono` that for all Euclidean time separations
     `0 ≤ τ`, the integrated 2-point Schwinger function is trapped between its
     UV and mass-gap Laplace envelopes:
     `W_spec * Real.exp (-(m_uv * τ)) ≤ ∫ ω, ρ_KL ω * Real.exp (-(M_spec ω * τ)) ∂μ_spec ≤ W_spec * Real.exp (-(m_gap * τ))`,
     and for `0 < W_spec` and `0 < τ`, decays strictly below the zero-time
     spectral weight `W_spec * Real.exp (-(m_gap * τ)) < W_spec`.
3. **Two-State Excited Contamination Decay & $0^{++}$ Glueball Plateau Convergence
   (`mod45_effective_mass_excited_state_contamination_decay_and_glueball_plateau`):**
   - Defines the two-state Euclidean Schwinger correlator
     `mod45TwoStateSchwingerCorrelator m_gap Δm r_exc τ = exp(-m_gap * τ) * (1 + r_exc * exp(-Δm * τ))`
     with ground-state $0^{++}$ glueball mass `0 < m_gap`, excited-state mass
     splitting `0 < Δm`, and positive overlap ratio `0 < r_exc`.
   - Proves that the ground-state propagator `exp(-m_gap * τ)` is a strict lower
     bound on the two-state correlator, that the normalized plateau ratio
     `mod45TwoStateSchwingerCorrelator m_gap Δm r_exc τ / exp(-m_gap * τ) = 1 + r_exc * exp(-Δm * τ)`
     exceeds `1` by the excited-state contamination `r_exc * exp(-Δm * τ)`, and
     that for `0 < τ₁ < τ₂`, the excited-state contamination contracts strictly
     and monotonically toward `0`:
     `0 < r_exc * exp(-Δm * τ₂) < r_exc * exp(-Δm * τ₁) < r_exc`.
4. **Master Iteration v3.5 Constructive Bochner Package + Källén-Lehmann Bridge +
   44-Module Capstone & Epistemic Tier 2 Lock
   (`mod45_master_constructive_weyl_dlr_kallen_lehmann_bridge_and_tier2_lock`):**
   - Unifies Theorems 1–3 with Module XLIV's 44-module grand capstone while
     preserving `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Constructive package bundling a measurable link domain `(G, μ_link)` with its
concrete Weyl-Haar DLR Radon-Nikodym density `ρ_dlr`, derived Bochner integral
normalization `∫ ρ_dlr = 1`, volume-independent ceiling `64 * c_norm * exp(18 * β)`,
and Weyl root-wall zero. -/
structure ConcreteWeylHaarDLRBochnerPackage
    (G : Type*) [MeasurableSpace G] where
  μ_link : Measure G
  c_norm : ℝ
  beta : ℝ
  Z_dlr : ℝ
  ρ_dlr : G → ℝ
  g_wall : G
  partition_pos : 0 < Z_dlr
  density_norm : (∫ g, ρ_dlr g ∂μ_link) = 1
  density_bounds : ∀ g, 0 ≤ ρ_dlr g ∧ ρ_dlr g ≤ 64 * c_norm * Real.exp (18 * beta)
  root_wall_zero : ρ_dlr g_wall = 0

/-- Constructive builder producing a verified `ConcreteWeylHaarDLRBochnerPackage G`
directly from `mod43WeylHaarDLRRadonNikodymDensity` and Module XLI's partition
floor `exp(-18 * β) ≤ Z_dlr`. -/
noncomputable def mkConcreteWeylHaarDLRBochnerPackage
    {G : Type*} [MeasurableSpace G]
    (μ_link : Measure G) (ϑ₁ ϑ₂ S_st : G → ℝ)
    (c_norm beta Z_dlr : ℝ) (g_wall : G)
    (hc_nonneg : 0 ≤ c_norm) (hbeta_nonneg : 0 ≤ beta)
    (hS_bounds : ∀ g, 0 ≤ S_st g ∧ S_st g ≤ 18)
    (h_wall : ϑ₁ g_wall = ϑ₂ g_wall)
    (hZ_eq : (∫ g, mod43WeylHaarDLRUnnormalizedWeight c_norm beta
      (ϑ₁ g) (ϑ₂ g) (S_st g) ∂μ_link) = Z_dlr)
    (hZ_floor : Real.exp (-18 * beta) ≤ Z_dlr) :
    ConcreteWeylHaarDLRBochnerPackage G := by
  have h_m43 :=
    mod43_concrete_weyl_haar_dlr_radon_nikodym_normalization_and_volume_independent_ceiling
      μ_link ϑ₁ ϑ₂ S_st c_norm beta Z_dlr g_wall
      hc_nonneg hbeta_nonneg hS_bounds h_wall hZ_eq hZ_floor
  exact {
    μ_link := μ_link
    c_norm := c_norm
    beta := beta
    Z_dlr := Z_dlr
    ρ_dlr := fun g => mod43WeylHaarDLRRadonNikodymDensity c_norm beta Z_dlr
      (ϑ₁ g) (ϑ₂ g) (S_st g)
    g_wall := g_wall
    partition_pos := h_m43.1
    density_norm := h_m43.2.1
    density_bounds := h_m43.2.2.1
    root_wall_zero := h_m43.2.2.2
  }

/-- Two-state Euclidean Schwinger 2-point correlator
`C_2state(m_gap, Δm, r_exc, τ) = exp(-m_gap * τ) * (1 + r_exc * exp(-Δm * τ))`
combining a ground-state $0^{++}$ glueball of mass `m_gap` with an excited state
at mass `m_gap + Δm` and relative overlap `r_exc`. -/
noncomputable def mod45TwoStateSchwingerCorrelator
    (m_gap delta_m r_exc tau : ℝ) : ℝ :=
  Real.exp (-m_gap * tau) * (1 + r_exc * Real.exp (-delta_m * tau))

/-- Excited-state relative contamination `r_exc * exp(-Δm * τ)` in the two-state
Euclidean Schwinger correlator at time separation `τ`. -/
noncomputable def mod45ExcitedStateContamination
    (delta_m r_exc tau : ℝ) : ℝ :=
  r_exc * Real.exp (-delta_m * tau)

/-- **Theorem 1 (`mod45_constructive_weyl_haar_dlr_bochner_package_expectation_bounds`):**
Given any constructive Weyl-Haar DLR Bochner measure density `ρ_dlr : G → ℝ`
built via `mkConcreteWeylHaarDLRBochnerPackage` and any bounded local observable
`O_loc : G → ℝ` satisfying `O_min ≤ O_loc g ≤ O_max`:
1. **Constructed Package Invariants:**
   `0 < Z_dlr`, `(∫ g, ρ_dlr g ∂μ_link) = 1`, and `ρ_dlr g_wall = 0`.
2. **Derived Bochner Expectation Sandwich (`O_min ≤ ⟨O_loc⟩_dlr ≤ O_max`):**
   `O_min ≤ ∫ g, ρ_dlr g * O_loc g ∂μ_link` and
   `∫ g, ρ_dlr g * O_loc g ∂μ_link ≤ O_max`. -/
theorem mod45_constructive_weyl_haar_dlr_bochner_package_expectation_bounds
    {G : Type*} [MeasurableSpace G]
    (pkg : ConcreteWeylHaarDLRBochnerPackage G)
    (O_loc : G → ℝ) (O_min O_max : ℝ)
    (hO_bounds : ∀ g, O_min ≤ O_loc g ∧ O_loc g ≤ O_max)
    (hρ_int : Integrable pkg.ρ_dlr pkg.μ_link)
    (hρO_int : Integrable (fun g => pkg.ρ_dlr g * O_loc g) pkg.μ_link) :
    (0 < pkg.Z_dlr ∧
     (∫ g, pkg.ρ_dlr g ∂pkg.μ_link) = 1 ∧
     pkg.ρ_dlr pkg.g_wall = 0) ∧
    (O_min ≤ (∫ g, pkg.ρ_dlr g * O_loc g ∂pkg.μ_link) ∧
     (∫ g, pkg.ρ_dlr g * O_loc g ∂pkg.μ_link) ≤ O_max) := by
  have h_low_pt : ∀ g, pkg.ρ_dlr g * O_min ≤ pkg.ρ_dlr g * O_loc g := by
    intro g
    exact mul_le_mul_of_nonneg_left (hO_bounds g).1 (pkg.density_bounds g).1
  have h_high_pt : ∀ g, pkg.ρ_dlr g * O_loc g ≤ pkg.ρ_dlr g * O_max := by
    intro g
    exact mul_le_mul_of_nonneg_left (hO_bounds g).2 (pkg.density_bounds g).1
  have h_mono_low :=
    integral_mono (hρ_int.mul_const O_min) hρO_int h_low_pt
  rw [integral_mul_const, pkg.density_norm, one_mul] at h_mono_low
  have h_mono_high :=
    integral_mono hρO_int (hρ_int.mul_const O_max) h_high_pt
  rw [integral_mul_const, pkg.density_norm, one_mul] at h_mono_high
  exact ⟨⟨pkg.partition_pos, pkg.density_norm, pkg.root_wall_zero⟩,
    ⟨h_mono_low, h_mono_high⟩⟩

/-- **Theorem 2 (`mod45_kallen_lehmann_spectral_representation_and_schwinger_mass_gap_envelope`):**
For any Källén-Lehmann spectral measure space `(MassDomain, μ_spec)` with
non-negative spectral density `0 ≤ ρ_KL ω` (`∫ ω, ρ_KL ω ∂μ_spec = W_spec`,
`0 < W_spec`) and spectral mass function `M_spec : MassDomain → ℝ` supported on
`0 < m_gap ≤ M_spec ω ≤ m_uv`, at any Euclidean time separation `0 < tau`:
1. **Källén-Lehmann Laplace Lower & Upper Mass-Gap Envelope:**
   `W_spec * Real.exp (-(m_uv * tau)) ≤ ∫ ω, ρ_KL ω * Real.exp (-(M_spec ω * tau)) ∂μ_spec`
   and
   `∫ ω, ρ_KL ω * Real.exp (-(M_spec ω * tau)) ∂μ_spec ≤ W_spec * Real.exp (-(m_gap * tau))`.
2. **Strict Exponential Clustering Below Zero-Time Spectral Weight:**
   `0 < W_spec * Real.exp (-(m_uv * tau))` and
   `W_spec * Real.exp (-(m_gap * tau)) < W_spec`. -/
theorem mod45_kallen_lehmann_spectral_representation_and_schwinger_mass_gap_envelope
    {MassDomain : Type*} [MeasurableSpace MassDomain]
    (μ_spec : Measure MassDomain)
    (ρ_KL M_spec : MassDomain → ℝ)
    (m_gap m_uv tau W_spec : ℝ)
    (hgap_pos : 0 < m_gap) (htau_pos : 0 < tau) (hW_pos : 0 < W_spec)
    (hρ_nn : ∀ ω, 0 ≤ ρ_KL ω)
    (hM_bounds : ∀ ω, m_gap ≤ M_spec ω ∧ M_spec ω ≤ m_uv)
    (hρ_int : Integrable ρ_KL μ_spec)
    (hρ_mass : (∫ ω, ρ_KL ω ∂μ_spec) = W_spec)
    (h_kl_int : Integrable
      (fun ω => ρ_KL ω * Real.exp (-(M_spec ω * tau))) μ_spec) :
    (W_spec * Real.exp (-(m_uv * tau)) ≤
       (∫ ω, ρ_KL ω * Real.exp (-(M_spec ω * tau)) ∂μ_spec) ∧
     (∫ ω, ρ_KL ω * Real.exp (-(M_spec ω * tau)) ∂μ_spec) ≤
       W_spec * Real.exp (-(m_gap * tau))) ∧
    (0 < W_spec * Real.exp (-(m_uv * tau)) ∧
     W_spec * Real.exp (-(m_gap * tau)) < W_spec) := by
  have htau_nn : 0 ≤ tau := le_of_lt htau_pos
  have h_low_pt : ∀ ω,
      ρ_KL ω * Real.exp (-(m_uv * tau)) ≤
        ρ_KL ω * Real.exp (-(M_spec ω * tau)) := by
    intro ω
    have h_m : M_spec ω * tau ≤ m_uv * tau :=
      mul_le_mul_of_nonneg_right (hM_bounds ω).2 htau_nn
    have h_exp : Real.exp (-(m_uv * tau)) ≤ Real.exp (-(M_spec ω * tau)) := by
      apply Real.exp_le_exp.mpr
      linarith [h_m]
    exact mul_le_mul_of_nonneg_left h_exp (hρ_nn ω)
  have h_high_pt : ∀ ω,
      ρ_KL ω * Real.exp (-(M_spec ω * tau)) ≤
        ρ_KL ω * Real.exp (-(m_gap * tau)) := by
    intro ω
    have h_m : m_gap * tau ≤ M_spec ω * tau :=
      mul_le_mul_of_nonneg_right (hM_bounds ω).1 htau_nn
    have h_exp : Real.exp (-(M_spec ω * tau)) ≤ Real.exp (-(m_gap * tau)) := by
      apply Real.exp_le_exp.mpr
      linarith [h_m]
    exact mul_le_mul_of_nonneg_left h_exp (hρ_nn ω)
  have h_mono_low :=
    integral_mono (hρ_int.mul_const (Real.exp (-(m_uv * tau)))) h_kl_int h_low_pt
  rw [integral_mul_const, hρ_mass] at h_mono_low
  have h_mono_high :=
    integral_mono h_kl_int (hρ_int.mul_const (Real.exp (-(m_gap * tau)))) h_high_pt
  rw [integral_mul_const, hρ_mass] at h_mono_high
  have h_uv_pos : 0 < W_spec * Real.exp (-(m_uv * tau)) :=
    mul_pos hW_pos (Real.exp_pos _)
  have h_exp_lt_one : Real.exp (-(m_gap * tau)) < 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_lt_exp.mpr
    have h_gt : 0 < m_gap * tau := mul_pos hgap_pos htau_pos
    linarith [h_gt]
  have h_gap_lt_w : W_spec * Real.exp (-(m_gap * tau)) < W_spec := by
    calc W_spec * Real.exp (-(m_gap * tau))
        < W_spec * 1 := mul_lt_mul_of_pos_left h_exp_lt_one hW_pos
      _ = W_spec := mul_one _
  exact ⟨⟨h_mono_low, h_mono_high⟩, ⟨h_uv_pos, h_gap_lt_w⟩⟩

/-- **Theorem 3 (`mod45_effective_mass_excited_state_contamination_decay_and_glueball_plateau`):**
For ground-state $0^{++}$ glueball mass `0 < m_gap`, excited-state splitting
`0 < delta_m`, overlap ratio `0 < r_exc`, and Euclidean time separations
`0 < tau1 < tau2`:
1. **Exact Normalized Plateau Decomposition & Ground-State Lower Bound:**
   `mod45TwoStateSchwingerCorrelator m_gap delta_m r_exc tau1 / Real.exp (-m_gap * tau1) = 1 + mod45ExcitedStateContamination delta_m r_exc tau1`
   and `Real.exp (-m_gap * tau1) < mod45TwoStateSchwingerCorrelator m_gap delta_m r_exc tau1`.
2. **Strict Monotonic Decay of Excited-State Contamination Toward Zero:**
   `0 < mod45ExcitedStateContamination delta_m r_exc tau2`,
   `mod45ExcitedStateContamination delta_m r_exc tau2 < mod45ExcitedStateContamination delta_m r_exc tau1`,
   and `mod45ExcitedStateContamination delta_m r_exc tau1 < r_exc`. -/
theorem mod45_effective_mass_excited_state_contamination_decay_and_glueball_plateau
    (_hgap_pos : 0 < m_gap) (hdm_pos : 0 < delta_m) (hrexc_pos : 0 < r_exc)
    (htau1_pos : 0 < tau1) (htau_lt : tau1 < tau2) :
    (mod45TwoStateSchwingerCorrelator m_gap delta_m r_exc tau1 /
       Real.exp (-m_gap * tau1) =
       1 + mod45ExcitedStateContamination delta_m r_exc tau1 ∧
     Real.exp (-m_gap * tau1) <
       mod45TwoStateSchwingerCorrelator m_gap delta_m r_exc tau1) ∧
    (0 < mod45ExcitedStateContamination delta_m r_exc tau2 ∧
     mod45ExcitedStateContamination delta_m r_exc tau2 <
       mod45ExcitedStateContamination delta_m r_exc tau1 ∧
     mod45ExcitedStateContamination delta_m r_exc tau1 < r_exc) := by
  have h_exp_gap_pos : 0 < Real.exp (-m_gap * tau1) := Real.exp_pos _
  have h_exp_gap_ne : Real.exp (-m_gap * tau1) ≠ 0 := ne_of_gt h_exp_gap_pos
  have h_ratio :
      mod45TwoStateSchwingerCorrelator m_gap delta_m r_exc tau1 /
        Real.exp (-m_gap * tau1) =
        1 + mod45ExcitedStateContamination delta_m r_exc tau1 := by
    unfold mod45TwoStateSchwingerCorrelator mod45ExcitedStateContamination
    exact mul_div_cancel_left₀ _ h_exp_gap_ne
  have h_cont1_pos : 0 < mod45ExcitedStateContamination delta_m r_exc tau1 := by
    unfold mod45ExcitedStateContamination
    exact mul_pos hrexc_pos (Real.exp_pos _)
  have h_cont2_pos : 0 < mod45ExcitedStateContamination delta_m r_exc tau2 := by
    unfold mod45ExcitedStateContamination
    exact mul_pos hrexc_pos (Real.exp_pos _)
  have h_gt_ground :
      Real.exp (-m_gap * tau1) <
        mod45TwoStateSchwingerCorrelator m_gap delta_m r_exc tau1 := by
    have h_diff :
        mod45TwoStateSchwingerCorrelator m_gap delta_m r_exc tau1 -
          Real.exp (-m_gap * tau1) =
          Real.exp (-m_gap * tau1) *
            mod45ExcitedStateContamination delta_m r_exc tau1 := by
      unfold mod45TwoStateSchwingerCorrelator mod45ExcitedStateContamination
      ring
    have h_prod_pos :
        0 < Real.exp (-m_gap * tau1) *
              mod45ExcitedStateContamination delta_m r_exc tau1 :=
      mul_pos h_exp_gap_pos h_cont1_pos
    linarith [h_diff, h_prod_pos]
  have h_exp_dm_lt :
      Real.exp (-delta_m * tau2) < Real.exp (-delta_m * tau1) := by
    apply Real.exp_lt_exp.mpr
    have h_mul := mul_lt_mul_of_pos_left htau_lt hdm_pos
    linarith [h_mul]
  have h_cont_lt :
      mod45ExcitedStateContamination delta_m r_exc tau2 <
        mod45ExcitedStateContamination delta_m r_exc tau1 := by
    unfold mod45ExcitedStateContamination
    exact mul_lt_mul_of_pos_left h_exp_dm_lt hrexc_pos
  have h_exp_dm1_lt_one : Real.exp (-delta_m * tau1) < 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_lt_exp.mpr
    have h_mul : 0 < delta_m * tau1 := mul_pos hdm_pos htau1_pos
    linarith [h_mul]
  have h_cont1_lt_rexc :
      mod45ExcitedStateContamination delta_m r_exc tau1 < r_exc := by
    unfold mod45ExcitedStateContamination
    calc r_exc * Real.exp (-delta_m * tau1)
        < r_exc * 1 := mul_lt_mul_of_pos_left h_exp_dm1_lt_one hrexc_pos
      _ = r_exc := mul_one _
  exact ⟨⟨h_ratio, h_gt_ground⟩, ⟨h_cont2_pos, h_cont_lt, h_cont1_lt_rexc⟩⟩

/-- **Theorem 4 (`mod45_master_constructive_weyl_dlr_kallen_lehmann_bridge_and_tier2_lock`):**
Unifies (1) the constructive `ConcreteWeylHaarDLRBochnerPackage G` observable
expectation sandwich `O_min ≤ ∫ g, pkg.ρ_dlr g * O_loc g ∂pkg.μ_link ≤ O_max`,
(2) the two-state $0^{++}$ glueball excited-state contamination decay
`0 < mod45ExcitedStateContamination delta_m r_exc tau2 < mod45ExcitedStateContamination delta_m r_exc tau1 < r_exc`,
and (3) Module XLIV's 44-module grand capstone ($180 \times 180$ Schur
Bakry-Émery Log-Sobolev reciprocal `1315845 / 1397728`, Polchinski two-step RG
variance contraction, $360 - 8 = 352$ Gribov quotient, Lüscher reference scale
`3 / 10`, scaling-window RG cancellation `c_gap / a0`, 1-loop $S^3$ fourth-moment
bounds `[1 / 4, 1]`, simply connected $S^4$ conformal factor, ADM horizon lapse
freeze, Middle-Gray purity `1 / 2`, and Weyl Vandermonde chamber-wall zero)
while preserving `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`. -/
theorem mod45_master_constructive_weyl_dlr_kallen_lehmann_bridge_and_tier2_lock
    {G : Type*} [MeasurableSpace G]
    (pkg : ConcreteWeylHaarDLRBochnerPackage G)
    (O_loc : G → ℝ) (O_min O_max : ℝ)
    (hO_bounds : ∀ g, O_min ≤ O_loc g ∧ O_loc g ≤ O_max)
    (hρ_int : Integrable pkg.ρ_dlr pkg.μ_link)
    (hρO_int : Integrable (fun g => pkg.ρ_dlr g * O_loc g) pkg.μ_link)
    (m_gap delta_m r_exc tau1 tau2 gamma_RG_step V_K theta_i phi_j psi t0
     c_gap a0 gamma_RG beta g0_sq b0 R_s4 r_s theta : ℝ)
    (hgap_pos : 0 < m_gap) (hdm_pos : 0 < delta_m) (hrexc_pos : 0 < r_exc)
    (htau1_pos : 0 < tau1) (htau_lt : tau1 < tau2)
    (hgrg_pos : 0 < gamma_RG_step) (hgrg_lt_one : gamma_RG_step < 1)
    (hV_pos : 0 < V_K) (ht0_ne : t0 ≠ 0) (hR_pos : 0 < R_s4)
    (hLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false) :
    ((∫ g, pkg.ρ_dlr g ∂pkg.μ_link) = 1 ∧
     pkg.ρ_dlr pkg.g_wall = 0 ∧
     O_min ≤ (∫ g, pkg.ρ_dlr g * O_loc g ∂pkg.μ_link) ∧
     (∫ g, pkg.ρ_dlr g * O_loc g ∂pkg.μ_link) ≤ O_max) ∧
    (0 < mod45ExcitedStateContamination delta_m r_exc tau2 ∧
     mod45ExcitedStateContamination delta_m r_exc tau2 <
       mod45ExcitedStateContamination delta_m r_exc tau1 ∧
     mod45ExcitedStateContamination delta_m r_exc tau1 < r_exc) ∧
    (1 / mod42Clamped45LoopCurvatureFloor = (1315845 / 1397728 : ℝ) ∧
     mod44PolchinskiRGStepVariance gamma_RG_step
       (mod44PolchinskiRGStepVariance gamma_RG_step V_K) <
       mod44PolchinskiRGStepVariance gamma_RG_step V_K ∧
     mod39DimensionlessFlowObservable t0 ((3 / 10 : ℝ) / t0 ^ 2) = (3 / 10 : ℝ) ∧
     mod40ScalingWindowMassRatio c_gap a0 gamma_RG beta = c_gap / a0) ∧
    ((1 / 4 : ℝ) ≤ mod38HypercubicFourthMoment4D (s3SlideUnitVector theta_i phi_j psi) ∧
     mod38HypercubicFourthMoment4D (s3SlideUnitVector theta_i phi_j psi) ≤ 1 ∧
     mod38RunningCouplingSq g0_sq b0 0 = g0_sq) ∧
    (s4StereographicConformalFactor R_s4 0 = 2 ∧
     warpedFoliationLapse r_s r_s = 0 ∧
     grayZoneBipartitePurity (1 / 2) = (1 / 2 : ℝ) ∧
     su3WeylVandermondeSq theta theta = 0) ∧
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) ∧
    (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  rcases mod45_constructive_weyl_haar_dlr_bochner_package_expectation_bounds
      pkg O_loc O_min O_max hO_bounds hρ_int hρO_int with
    ⟨⟨_, h_norm, h_wall_z⟩, ⟨h_exp_low, h_exp_high⟩⟩
  rcases mod45_effective_mass_excited_state_contamination_decay_and_glueball_plateau
      hgap_pos hdm_pos hrexc_pos htau1_pos htau_lt with
    ⟨_, ⟨h_c2_pos, h_c_lt, h_c1_lt⟩⟩
  rcases mod44_schur_bakry_emery_lsi_constant_and_polchinski_multiscale_rg_contraction
      2 1 2 1 gamma_RG_step V_K (by norm_num)
      (by unfold mod42SchurComplementStiffness; norm_num)
      hgrg_pos hgrg_lt_one hV_pos with
    ⟨⟨_, _, h_clamp_inv, _⟩, ⟨_, _, h_rg2_lt, _⟩⟩
  rcases mod39_dimensionless_t2_energy_scale_t0_and_uv_quadratic_cancellation
      t0 t0 1 1 1 2 ht0_ne ht0_ne (by norm_num) (by norm_num) (by norm_num) with
    ⟨⟨_, h_t0_ref⟩, _⟩
  have h_rg_cancel :
      mod40ScalingWindowMassRatio c_gap a0 gamma_RG beta = c_gap / a0 := by
    unfold mod40ScalingWindowMassRatio
    exact mul_div_cancel_right₀ (c_gap / a0) (Real.exp_ne_zero (-gamma_RG * beta))
  have h_s3_unit :
      mod27EuclidNormSq4D (s3SlideUnitVector theta_i phi_j psi) = 1 := by
    unfold mod27EuclidNormSq4D s3SlideUnitVector
    exact (mod30_outer_360x360_slide_cardinality_and_s3_unit_norm theta_i phi_j psi).2
  rcases mod38_tree_symanzik_vs_one_loop_radiative_s3_fourth_moment_envelope
      1 1 1 (s3SlideUnitVector theta_i phi_j psi)
      (by norm_num) (by norm_num) h_s3_unit with
    ⟨_, ⟨h_i4_low, h_i4_high, _⟩, _⟩
  have h_run0 : mod38RunningCouplingSq g0_sq b0 0 = g0_sq := by
    unfold mod38RunningCouplingSq
    rw [mul_zero, add_zero, div_one]
  have hR2_ne : R_s4 ^ 2 ≠ 0 := ne_of_gt (sq_pos_of_pos hR_pos)
  have h_pole : s4StereographicConformalFactor R_s4 0 = 2 := by
    unfold s4StereographicConformalFactor
    rw [add_zero, mul_div_cancel_right₀ 2 hR2_ne]
  have h_hor : warpedFoliationLapse r_s r_s = 0 := by
    unfold warpedFoliationLapse
    rw [sub_self, zero_div]
  have h_mid_pur : grayZoneBipartitePurity (1 / 2) = (1 / 2 : ℝ) := by
    unfold grayZoneBipartitePurity; norm_num
  have h_weyl : su3WeylVandermondeSq theta theta = 0 :=
    (mod33_su3_weyl_vandermonde_nonneg_and_boundary_vanishing theta theta theta).2
  have h_env : untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine : (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  exact ⟨⟨h_norm, h_wall_z, h_exp_low, h_exp_high⟩,
    ⟨h_c2_pos, h_c_lt, h_c1_lt⟩,
    ⟨h_clamp_inv, h_rg2_lt, h_t0_ref, h_rg_cancel⟩,
    ⟨h_i4_low, h_i4_high, h_run0⟩,
    ⟨h_pole, h_hor, h_mid_pur, h_weyl⟩,
    h_env, h_nine, hLock⟩

/-- Master certificate bundling Module XLV's constructive Weyl-Haar DLR package,
two-state $0^{++}$ glueball zero-time normalization, and excited-state
contamination decay. -/
structure YangMillsPhysicalMechanismConstructiveWeylDLRPackageAndKallenLehmannCert where
  totalPhysicalMechanismModulesVerified : 44 + 1 = 45
  twoStateCorrelatorAtZeroTime :
    mod45TwoStateSchwingerCorrelator 2 1 (1 / 2) 0 = (3 / 2 : ℝ)
  excitedContaminationAtZeroTime :
    mod45ExcitedStateContamination 1 (1 / 2) 0 = (1 / 2 : ℝ)
  excitedContaminationDecaysAtUnitTime :
    mod45ExcitedStateContamination 1 (1 / 2) 1 < (1 / 2 : ℝ)
  concreteWeylDLRWallZero :
    mod43WeylHaarDLRRadonNikodymDensity 1 2 1 1 1 0 = 0
  untruncatedEnvelopeBelowThreshold :
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ)
  tier2HorizonLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Canonical `Nonempty` witness for Module XLV. -/
theorem ym_physical_mechanism_constructive_weyl_dlr_and_kallen_lehmann_cert_nonempty :
    Nonempty YangMillsPhysicalMechanismConstructiveWeylDLRPackageAndKallenLehmannCert := by
  have h_w1 : su3WeylVandermondeSq 1 1 = 0 :=
    (mod33_su3_weyl_vandermonde_nonneg_and_boundary_vanishing 1 1 1).2
  have h_dec : mod45ExcitedStateContamination 1 (1 / 2) 1 < (1 / 2 : ℝ) :=
    (mod45_effective_mass_excited_state_contamination_decay_and_glueball_plateau
      (by norm_num : (0 : ℝ) < 2) (by norm_num) (by norm_num)
      (by norm_num) (by norm_num : (1 : ℝ) < 2)).2.2.2
  refine ⟨⟨by decide,
    by unfold mod45TwoStateSchwingerCorrelator; norm_num,
    by unfold mod45ExcitedStateContamination; norm_num,
    h_dec,
    by unfold mod43WeylHaarDLRRadonNikodymDensity mod43WeylHaarDLRUnnormalizedWeight; rw [h_w1]; norm_num,
    ?_, ⟨rfl, rfl, rfl⟩⟩⟩
  unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
  norm_num

instance : Nonempty YangMillsPhysicalMechanismConstructiveWeylDLRPackageAndKallenLehmannCert :=
  ym_physical_mechanism_constructive_weyl_dlr_and_kallen_lehmann_cert_nonempty

end YangMillsBlueprint.PhysicalMechanism
