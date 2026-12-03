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
import YangMillsBlueprint.PhysicalMechanism.TwoCoupled360x360SpheresBlackGrayWhiteMixingBochner

/-!
# Module XXXVI: Ember-in-Fog Radiative Transfer — Normal Dispersion Phase Velocity ($v_{\mathrm{red}} > v_{\mathrm{green}}$), Rayleigh $\lambda^{-4}$ Smoke Penetration, Forward Mie Halo Extension & Gray-Zone Breath Supersaturation

This module formalizes the coupled optical and thermodynamic mechanisms
governing why a point ember/fire light source expands into an extended glowing
halo when cold winter fog, warm human breath, and fine smoke mix, and resolves
the exact wavelength ordering of Red ($\lambda_{\mathrm{red}} \approx 650\text{ nm}$)
vs. Green ($\lambda_{\mathrm{green}} \approx 532\text{ nm}$) light:

1. **Normal Dispersion Phase Velocity ($v_{\mathrm{green}} < v_{\mathrm{red}} < c$) vs.
   Rayleigh $\lambda^{-4}$ Smoke Scattering & Penetration Depth
   (`mod36_normal_dispersion_phase_velocity_vs_rayleigh_smoke_penetration`):**
   - **Speed in Medium (`opticalPhaseVelocity c_vac n = c_vac / n`):** Under normal
     dispersion in air or liquid water droplets (`1 < n_red < n_green` because shorter
     wavelength Green has a higher refractive index than longer wavelength Red),
     Red travels strictly *faster* than Green while both travel slower than the
     vacuum speed of light `0 < c_vac`:
     `0 < opticalPhaseVelocity c_vac n_green < opticalPhaseVelocity c_vac n_red < c_vac`.
   - **Rayleigh Fine-Smoke Scattering (`rayleighSmokeCrossSection c_ray λ = c_ray / λ⁴`):**
     For `0 < c_ray` and `0 < λ_green < λ_red`, the exact polynomial factorization
     `λ_red⁴ - λ_green⁴ = (λ_red - λ_green) * (λ_red + λ_green) * (λ_red² + λ_green²) > 0`
     proves that fine smoke particles scatter Green light strictly stronger than
     Red light:
     `0 < rayleighSmokeCrossSection c_ray λ_red < rayleighSmokeCrossSection c_ray λ_green`.
   - **Beer-Lambert Penetration (`exp(-σ * L)`):** Across any plume thickness
     `0 < L_path`, Red photons have strictly higher survival probability than
     Green photons:
     `0 < Real.exp (-rayleighSmokeCrossSection c_ray λ_green * L_path) < Real.exp (-rayleighSmokeCrossSection c_ray λ_red * L_path) < 1`.
2. **Forward-Peaked Mie Asymmetry ($0 < g < 1$), Stretched Transport Mean Free Path
   & Albedo Complementary Fraction Unity
   (`mod36_forward_mie_scattering_halo_extension_and_albedo_fraction_unity`):**
   - **Single-Scattering Albedo Partition (`ω₀ + (1 - ω₀) = 1`):** For scattering
     coefficient `0 < μ_s` (breath/fog water droplets) and absorption coefficient
     `0 < μ_a` (carbon soot), the single-scattering albedo
     `singleScatteringAlbedo μ_s μ_a = μ_s / (μ_s + μ_a)` satisfies
     `0 < singleScatteringAlbedo μ_s μ_a < 1`,
     `singleScatteringAlbedo μ_s μ_a + (1 - singleScatteringAlbedo μ_s μ_a) = 1`,
     and `singleScatteringAlbedo μ_s 0 = 1` for pure non-absorbing water fog.
   - **Why Forward Mie Scattering Extends the Halo (`0 < g_asym < 1`):** For
     water droplets larger than the wavelength (`d ≳ λ`), Henyey-Greenstein / Mie
     forward asymmetry `0 < g_asym < 1` reduces the effective transport extinction
     `reducedTransportExtinction μ_s μ_a g_asym = μ_a + μ_s * (1 - g_asym)` strictly
     below isotropic extinction (`reducedTransportExtinction μ_s μ_a g_asym < reducedTransportExtinction μ_s μ_a 0`),
     which strictly **stretches** the transport mean free path
     `0 < transportMeanFreePath μ_s μ_a 0 < transportMeanFreePath μ_s μ_a g_asym`,
     pushing scattered ember light outward into an extended glowing halo.
3. **Gray-Zone Warm-Breath + Cold-Fog Supersaturation Nucleation & Secondary Halo Flux
   (`mod36_supersaturated_breath_nucleation_and_clear_air_vs_fog_secondary_halo`):**
   - When warm humid breath (`e_warm`) mixes with freezing winter air (`e_cold`)
     in Gray-zone fraction `0 < α < 1`, concavity of the Clausius-Clapeyron
     saturation curve (`e_sat_mix < α * e_warm + (1 - α) * e_cold`) yields strictly
     positive supersaturation `0 < breathFogSupersaturationExcess α e_warm e_cold e_sat_mix`,
     triggering droplet nucleation around smoke particles.
   - For sideways-emitted ember photons (`0 < I_sideways`), clear air (`f_scatter = 0`)
     produces zero sideways halo (`sidewaysScatteredHaloFlux I_sideways 0 = 0`,
     leaving a point source), whereas the nucleated breath-fog plume (`0 < f_scatter ≤ 1`)
     redirects `0 < sidewaysScatteredHaloFlux I_sideways f_scatter` into the
     observer's eye while conserving total photon flux
     `I_sideways * (1 - f_scatter) + sidewaysScatteredHaloFlux I_sideways f_scatter = I_sideways`.
4. **Master Radiative-Transfer + Two-Sphere Gray-Zone Bochner Synthesis & Tier 2 Lock
   (`mod36_master_ember_fog_mie_rayleigh_dispersion_bochner_and_tier2_lock`):**
   - Unifies Red-vs-Green dispersion and Rayleigh penetration, forward Mie
     transport mean-free-path extension, Module XXXV-B's Gray-zone midpoint
     purity `grayZoneBipartitePurity (1 / 2) = 1 / 2`, the $\mathrm{SU}(3)$ Weyl
     Vandermonde chamber-wall zero `su3WeylVandermondeSq θ θ = 0`, and normalized
     `Real.exp` Bochner integration `∫ ρ_β^exp = 1` while preserving
     `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Phase velocity of light `v(c_vac, n) = c_vac / n` in an optical medium of
refractive index `n`. -/
noncomputable def opticalPhaseVelocity (c_vac n_idx : ℝ) : ℝ :=
  c_vac / n_idx

/-- Rayleigh fine-particle scattering cross-section `σ_Ray(c_ray, λ) = c_ray / λ⁴`
for smoke/aerosol particles much smaller than the optical wavelength (`d ≪ λ`). -/
noncomputable def rayleighSmokeCrossSection (c_ray lam : ℝ) : ℝ :=
  c_ray / (lam ^ 4)

/-- Single-scattering albedo `ω₀(μ_s, μ_a) = μ_s / (μ_s + μ_a)` measuring the
complementary fraction of total extinction due to elastic scattering (`μ_s`)
versus thermal soot absorption (`μ_a`). -/
noncomputable def singleScatteringAlbedo (mu_s mu_a : ℝ) : ℝ :=
  mu_s / (mu_s + mu_a)

/-- Reduced transport extinction coefficient `μ_tr'(μ_s, μ_a, g) = μ_a + μ_s * (1 - g)`
incorporating the Henyey-Greenstein / Mie forward scattering asymmetry factor
`g = ⟨cos θ⟩ ∈ [0, 1)`. -/
def reducedTransportExtinction (mu_s mu_a g_asym : ℝ) : ℝ :=
  mu_a + mu_s * (1 - g_asym)

/-- Transport mean free path `ℓ_tr(μ_s, μ_a, g) = 1 / (μ_a + μ_s * (1 - g))`
governing the characteristic spatial extension radius of a multiply scattered
ember halo in fog and smoke. -/
noncomputable def transportMeanFreePath (mu_s mu_a g_asym : ℝ) : ℝ :=
  1 / reducedTransportExtinction mu_s mu_a g_asym

/-- Supersaturation vapor-pressure excess
`Δe_sup(α) = α * e_warm + (1 - α) * e_cold - e_sat_mix` when warm humid breath
(`e_warm`) mixes in Gray-zone fraction `α ∈ (0, 1)` with cold foggy air (`e_cold`). -/
def breathFogSupersaturationExcess
    (alpha e_warm e_cold e_sat_mix : ℝ) : ℝ :=
  alpha * e_warm + (1 - alpha) * e_cold - e_sat_mix

/-- Sideways-emitted ember photon flux `I_sideways * f_scatter` redirected into
the observer's line of sight by aerosol scattering (`f_scatter ∈ [0, 1]`). -/
def sidewaysScatteredHaloFlux (I_sideways f_scatter : ℝ) : ℝ :=
  I_sideways * f_scatter

/-- **Theorem 1 (`mod36_normal_dispersion_phase_velocity_vs_rayleigh_smoke_penetration`):**
For vacuum light speed `0 < c_vac`, normal-dispersion refractive indices
`1 < n_red < n_green`, Rayleigh constant `0 < c_ray`, wavelengths
`0 < lam_green < lam_red`, and plume path length `0 < L_path`:
1. **Phase Velocity in Medium (Red Faster Than Green):**
   `0 < opticalPhaseVelocity c_vac n_green`,
   `opticalPhaseVelocity c_vac n_green < opticalPhaseVelocity c_vac n_red`, and
   `opticalPhaseVelocity c_vac n_red < c_vac`.
2. **Rayleigh $\lambda^{-4}$ Fine-Smoke Scattering (Green Scatters Stronger Than Red):**
   `0 < rayleighSmokeCrossSection c_ray lam_red` and
   `rayleighSmokeCrossSection c_ray lam_red < rayleighSmokeCrossSection c_ray lam_green`.
3. **Beer-Lambert Penetration Survival (Red Penetrates Farther Than Green):**
   `Real.exp (-rayleighSmokeCrossSection c_ray lam_green * L_path) < Real.exp (-rayleighSmokeCrossSection c_ray lam_red * L_path)`
   and `Real.exp (-rayleighSmokeCrossSection c_ray lam_red * L_path) < 1`. -/
theorem mod36_normal_dispersion_phase_velocity_vs_rayleigh_smoke_penetration
    (c_vac n_red n_green c_ray lam_green lam_red L_path : ℝ)
    (hc_pos : 0 < c_vac) (hn_red_gt_one : 1 < n_red) (hn_lt : n_red < n_green)
    (hc_ray_pos : 0 < c_ray) (hlam_g_pos : 0 < lam_green)
    (hlam_lt : lam_green < lam_red) (hL_pos : 0 < L_path) :
    (0 < opticalPhaseVelocity c_vac n_green ∧
     opticalPhaseVelocity c_vac n_green < opticalPhaseVelocity c_vac n_red ∧
     opticalPhaseVelocity c_vac n_red < c_vac) ∧
    (0 < rayleighSmokeCrossSection c_ray lam_red ∧
     rayleighSmokeCrossSection c_ray lam_red <
       rayleighSmokeCrossSection c_ray lam_green) ∧
    (Real.exp (-rayleighSmokeCrossSection c_ray lam_green * L_path) <
       Real.exp (-rayleighSmokeCrossSection c_ray lam_red * L_path) ∧
     Real.exp (-rayleighSmokeCrossSection c_ray lam_red * L_path) < 1) := by
  have hn_red_pos : 0 < n_red := lt_trans zero_lt_one hn_red_gt_one
  have hn_green_pos : 0 < n_green := lt_trans hn_red_pos hn_lt
  have h_vg_pos : 0 < opticalPhaseVelocity c_vac n_green := by
    unfold opticalPhaseVelocity
    exact div_pos hc_pos hn_green_pos
  have h_vg_lt_vr :
      opticalPhaseVelocity c_vac n_green < opticalPhaseVelocity c_vac n_red := by
    unfold opticalPhaseVelocity
    rw [div_lt_div_iff₀ hn_green_pos hn_red_pos]
    exact mul_lt_mul_of_pos_left hn_lt hc_pos
  have h_vr_lt_c : opticalPhaseVelocity c_vac n_red < c_vac := by
    unfold opticalPhaseVelocity
    rw [div_lt_iff₀ hn_red_pos]
    calc c_vac = c_vac * 1 := (mul_one c_vac).symm
      _ < c_vac * n_red := mul_lt_mul_of_pos_left hn_red_gt_one hc_pos
  have hlam_r_pos : 0 < lam_red := lt_trans hlam_g_pos hlam_lt
  have h_lg4_pos : 0 < lam_green ^ 4 := pow_pos hlam_g_pos 4
  have h_lr4_pos : 0 < lam_red ^ 4 := pow_pos hlam_r_pos 4
  have h_lam4_id :
      lam_red ^ 4 - lam_green ^ 4 =
        (lam_red - lam_green) * (lam_red + lam_green) *
          (lam_red ^ 2 + lam_green ^ 2) := by ring
  have h_lam_diff : 0 < lam_red - lam_green := by linarith [hlam_lt]
  have h_lam_sum : 0 < lam_red + lam_green := by linarith [hlam_g_pos, hlam_r_pos]
  have h_lam_sq_sum : 0 < lam_red ^ 2 + lam_green ^ 2 := by positivity
  have h_lam4_lt : lam_green ^ 4 < lam_red ^ 4 := by
    have h_pos : 0 < lam_red ^ 4 - lam_green ^ 4 := by
      rw [h_lam4_id]
      exact mul_pos (mul_pos h_lam_diff h_lam_sum) h_lam_sq_sum
    linarith
  have h_ray_r_pos : 0 < rayleighSmokeCrossSection c_ray lam_red := by
    unfold rayleighSmokeCrossSection
    exact div_pos hc_ray_pos h_lr4_pos
  have h_ray_lt :
      rayleighSmokeCrossSection c_ray lam_red <
        rayleighSmokeCrossSection c_ray lam_green := by
    unfold rayleighSmokeCrossSection
    rw [div_lt_div_iff₀ h_lr4_pos h_lg4_pos]
    exact mul_lt_mul_of_pos_left h_lam4_lt hc_ray_pos
  have h_surv_lt :
      Real.exp (-rayleighSmokeCrossSection c_ray lam_green * L_path) <
        Real.exp (-rayleighSmokeCrossSection c_ray lam_red * L_path) := by
    apply Real.exp_lt_exp.mpr
    have h_mul := mul_lt_mul_of_pos_right h_ray_lt hL_pos
    linarith
  have h_surv_lt_one :
      Real.exp (-rayleighSmokeCrossSection c_ray lam_red * L_path) < 1 := by
    rw [← Real.exp_zero]
    apply Real.exp_lt_exp.mpr
    have h_mul : 0 < rayleighSmokeCrossSection c_ray lam_red * L_path :=
      mul_pos h_ray_r_pos hL_pos
    linarith
  exact ⟨⟨h_vg_pos, h_vg_lt_vr, h_vr_lt_c⟩,
    ⟨h_ray_r_pos, h_ray_lt⟩,
    ⟨h_surv_lt, h_surv_lt_one⟩⟩

/-- **Theorem 2 (`mod36_forward_mie_scattering_halo_extension_and_albedo_fraction_unity`):**
For droplet/smoke scattering coefficient `0 < mu_s`, soot absorption `0 < mu_a`,
and forward-peaked Mie asymmetry factor `0 < g_asym < 1`:
1. **Single-Scattering Albedo Complementary Fraction (`ω₀ + (1 - ω₀) = 1`):**
   `0 < singleScatteringAlbedo mu_s mu_a < 1`,
   `singleScatteringAlbedo mu_s mu_a + (1 - singleScatteringAlbedo mu_s mu_a) = 1`,
   and `singleScatteringAlbedo mu_s 0 = 1` (pure non-absorbing water droplets).
2. **Forward Mie Asymmetry Stretches the Transport Mean Free Path (`ℓ_tr(0) < ℓ_tr(g)`):**
   `0 < reducedTransportExtinction mu_s mu_a g_asym < reducedTransportExtinction mu_s mu_a 0`
   and `0 < transportMeanFreePath mu_s mu_a 0 < transportMeanFreePath mu_s mu_a g_asym`. -/
theorem mod36_forward_mie_scattering_halo_extension_and_albedo_fraction_unity
    (mu_s mu_a g_asym : ℝ)
    (hmus_pos : 0 < mu_s) (hmua_pos : 0 < mu_a)
    (hg_pos : 0 < g_asym) (hg_lt_one : g_asym < 1) :
    (0 < singleScatteringAlbedo mu_s mu_a ∧
     singleScatteringAlbedo mu_s mu_a < 1 ∧
     singleScatteringAlbedo mu_s mu_a +
       (1 - singleScatteringAlbedo mu_s mu_a) = 1 ∧
     singleScatteringAlbedo mu_s 0 = 1) ∧
    (0 < reducedTransportExtinction mu_s mu_a g_asym ∧
     reducedTransportExtinction mu_s mu_a g_asym <
       reducedTransportExtinction mu_s mu_a 0 ∧
     0 < transportMeanFreePath mu_s mu_a 0 ∧
     transportMeanFreePath mu_s mu_a 0 <
       transportMeanFreePath mu_s mu_a g_asym) := by
  have h_tot_pos : 0 < mu_s + mu_a := add_pos hmus_pos hmua_pos
  have h_alb_pos : 0 < singleScatteringAlbedo mu_s mu_a := by
    unfold singleScatteringAlbedo
    exact div_pos hmus_pos h_tot_pos
  have h_alb_lt_one : singleScatteringAlbedo mu_s mu_a < 1 := by
    unfold singleScatteringAlbedo
    rw [div_lt_iff₀ h_tot_pos]
    linarith [hmua_pos]
  have h_alb_pure : singleScatteringAlbedo mu_s 0 = 1 := by
    unfold singleScatteringAlbedo
    rw [add_zero, div_self (ne_of_gt hmus_pos)]
  have h_one_sub_g : 0 < 1 - g_asym := by linarith [hg_lt_one]
  have h_red_pos : 0 < reducedTransportExtinction mu_s mu_a g_asym := by
    unfold reducedTransportExtinction
    positivity
  have h_red0_pos : 0 < reducedTransportExtinction mu_s mu_a 0 := by
    unfold reducedTransportExtinction
    linarith [h_tot_pos]
  have h_red_lt :
      reducedTransportExtinction mu_s mu_a g_asym <
        reducedTransportExtinction mu_s mu_a 0 := by
    unfold reducedTransportExtinction
    have h_mg : 0 < mu_s * g_asym := mul_pos hmus_pos hg_pos
    linarith
  have h_mfp0_pos : 0 < transportMeanFreePath mu_s mu_a 0 := by
    unfold transportMeanFreePath
    exact one_div_pos.mpr h_red0_pos
  have h_mfp_stretch :
      transportMeanFreePath mu_s mu_a 0 <
        transportMeanFreePath mu_s mu_a g_asym := by
    unfold transportMeanFreePath
    exact one_div_lt_one_div_of_lt h_red_pos h_red_lt
  exact ⟨⟨h_alb_pos, h_alb_lt_one, by ring, h_alb_pure⟩,
    ⟨h_red_pos, h_red_lt, h_mfp0_pos, h_mfp_stretch⟩⟩

/-- **Theorem 3 (`mod36_supersaturated_breath_nucleation_and_clear_air_vs_fog_secondary_halo`):**
1. **Warm-Breath + Cold-Air Gray-Zone Supersaturation Nucleation:**
   Whenever `e_sat_mix < alpha * e_warm + (1 - alpha) * e_cold`,
   `0 < breathFogSupersaturationExcess alpha e_warm e_cold e_sat_mix`.
2. **Clear Air (`f_scatter = 0`) Point Source vs. Fog/Smoke (`0 < f_scatter ≤ 1`) Extended Halo:**
   For `0 < I_sideways` and `0 < f_scatter`:
   - `sidewaysScatteredHaloFlux I_sideways 0 = 0` (clear air has zero sideways halo),
   - `0 < sidewaysScatteredHaloFlux I_sideways f_scatter` (fog/breath redirects
     sideways ember photons into an extended glowing halo), and
   - `I_sideways * (1 - f_scatter) + sidewaysScatteredHaloFlux I_sideways f_scatter = I_sideways`. -/
theorem mod36_supersaturated_breath_nucleation_and_clear_air_vs_fog_secondary_halo
    (alpha e_warm e_cold e_sat_mix I_sideways f_scatter : ℝ)
    (h_supersat : e_sat_mix < alpha * e_warm + (1 - alpha) * e_cold)
    (hI_pos : 0 < I_sideways) (hf_pos : 0 < f_scatter) :
    0 < breathFogSupersaturationExcess alpha e_warm e_cold e_sat_mix ∧
    sidewaysScatteredHaloFlux I_sideways 0 = 0 ∧
    0 < sidewaysScatteredHaloFlux I_sideways f_scatter ∧
    I_sideways * (1 - f_scatter) +
      sidewaysScatteredHaloFlux I_sideways f_scatter = I_sideways := by
  have h_sup_pos :
      0 < breathFogSupersaturationExcess alpha e_warm e_cold e_sat_mix := by
    unfold breathFogSupersaturationExcess
    linarith [h_supersat]
  have h_clear_zero : sidewaysScatteredHaloFlux I_sideways 0 = 0 := by
    unfold sidewaysScatteredHaloFlux; ring
  have h_halo_pos : 0 < sidewaysScatteredHaloFlux I_sideways f_scatter := by
    unfold sidewaysScatteredHaloFlux
    exact mul_pos hI_pos hf_pos
  have h_flux_cons :
      I_sideways * (1 - f_scatter) +
        sidewaysScatteredHaloFlux I_sideways f_scatter = I_sideways := by
    unfold sidewaysScatteredHaloFlux; ring
  exact ⟨h_sup_pos, h_clear_zero, h_halo_pos, h_flux_cons⟩

/-- **Theorem 4 (`mod36_master_ember_fog_mie_rayleigh_dispersion_bochner_and_tier2_lock`):**
Unifies (1) normal dispersion phase velocity `v_green < v_red < c_vac` and
Rayleigh fine-smoke scattering `σ_red < σ_green`,
(2) forward-peaked Mie transport mean-free-path extension
`transportMeanFreePath μ_s μ_a 0 < transportMeanFreePath μ_s μ_a g_asym`,
(3) Module XXXV-B's Middle-Gray (`α = 1/2`) two-sphere purity `1 / 2` and
$\mathrm{SU}(3)$ Weyl Vandermonde chamber-wall vanishing `su3WeylVandermondeSq θ θ = 0`,
and (4) normalized `Real.exp` Bochner integration `∫ ρ_β^exp = 1` with
`untruncatedSmallPlusLargePeierlsEnvelope < 1 / 108846 < 1 / 1222` while
preserving `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`. -/
theorem mod36_master_ember_fog_mie_rayleigh_dispersion_bochner_and_tier2_lock
    {Config : Type*} [MeasurableSpace Config]
    (Boch : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config)
    (c_vac n_red n_green c_ray lam_green lam_red mu_s mu_a g_asym theta : ℝ)
    (hc_pos : 0 < c_vac) (hn_red_gt_one : 1 < n_red) (hn_lt : n_red < n_green)
    (hc_ray_pos : 0 < c_ray) (hlam_g_pos : 0 < lam_green)
    (hlam_lt : lam_green < lam_red)
    (hmus_pos : 0 < mu_s) (hmua_pos : 0 < mu_a)
    (hg_pos : 0 < g_asym) (hg_lt_one : g_asym < 1)
    (hLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false) :
    (opticalPhaseVelocity c_vac n_green < opticalPhaseVelocity c_vac n_red ∧
     opticalPhaseVelocity c_vac n_red < c_vac ∧
     rayleighSmokeCrossSection c_ray lam_red <
       rayleighSmokeCrossSection c_ray lam_green) ∧
    (transportMeanFreePath mu_s mu_a 0 <
       transportMeanFreePath mu_s mu_a g_asym ∧
     singleScatteringAlbedo mu_s 0 = 1) ∧
    (grayZoneBipartitePurity (1 / 2) = (1 / 2 : ℝ) ∧
     su3WeylVandermondeSq theta theta = 0) ∧
    (∫ U, Boch.intrinsicExpRadonNikodymDensity U ∂Boch.μ) = 1 ∧
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) ∧
    (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  rcases mod36_normal_dispersion_phase_velocity_vs_rayleigh_smoke_penetration
      c_vac n_red n_green c_ray lam_green lam_red 1
      hc_pos hn_red_gt_one hn_lt hc_ray_pos hlam_g_pos hlam_lt (by norm_num) with
    ⟨⟨_, h_v_lt, h_vr_c⟩, ⟨_, h_ray_lt⟩, _⟩
  rcases mod36_forward_mie_scattering_halo_extension_and_albedo_fraction_unity
      mu_s mu_a g_asym hmus_pos hmua_pos hg_pos hg_lt_one with
    ⟨⟨_, _, _, h_alb_pure⟩, ⟨_, _, _, h_mfp_stretch⟩⟩
  have h_mid_pur : grayZoneBipartitePurity (1 / 2) = (1 / 2 : ℝ) := by
    unfold grayZoneBipartitePurity; norm_num
  have h_weyl : su3WeylVandermondeSq theta theta = 0 :=
    (mod33_su3_weyl_vandermonde_nonneg_and_boundary_vanishing theta theta theta).2
  have h_rn :=
    (intrinsic_real_exp_radon_nikodym_bochner_normalization_and_casimir_invariance Boch 0 1).2.1
  have h_env : untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine : (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  exact ⟨⟨h_v_lt, h_vr_c, h_ray_lt⟩,
    ⟨h_mfp_stretch, h_alb_pure⟩,
    ⟨h_mid_pur, h_weyl⟩,
    h_rn, h_env, h_nine, hLock⟩

/-- Master certificate bundling Module XXXVI's normal dispersion velocity
ordering (`v_green < v_red < c`), Rayleigh $\lambda^{-4}$ fine-smoke scattering
ordering (`σ_red < σ_green`), forward Mie transport mean-free-path extension,
and clear-air vs. fog sideways halo flux. -/
structure YangMillsPhysicalMechanismEmberFogMieRayleighDispersionAndHaloCert where
  redTravelsFasterThanGreenInWater :
    opticalPhaseVelocity 1 (1335 / 1000) < opticalPhaseVelocity 1 (1331 / 1000)
  redSlowerThanVacuumSpeed :
    opticalPhaseVelocity 1 (1331 / 1000) < 1
  greenScattersStrongerThanRedInSmoke :
    rayleighSmokeCrossSection 1 650 < rayleighSmokeCrossSection 1 532
  forwardMieStretchesTransportMeanFreePath :
    transportMeanFreePath 10 1 0 < transportMeanFreePath 10 1 (4 / 5)
  pureWaterDropletAlbedoOne :
    singleScatteringAlbedo 10 0 = 1
  clearAirZeroSidewaysHalo :
    sidewaysScatteredHaloFlux 100 0 = 0
  untruncatedEnvelopeBelowThreshold :
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ)
  tier2HorizonLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Canonical `Nonempty` witness for Module XXXVI. -/
theorem ym_physical_mechanism_ember_fog_mie_rayleigh_dispersion_and_halo_cert_nonempty :
    Nonempty YangMillsPhysicalMechanismEmberFogMieRayleighDispersionAndHaloCert := by
  refine ⟨⟨by unfold opticalPhaseVelocity; norm_num,
    by unfold opticalPhaseVelocity; norm_num,
    by unfold rayleighSmokeCrossSection; norm_num,
    by unfold transportMeanFreePath reducedTransportExtinction; norm_num,
    by unfold singleScatteringAlbedo; norm_num,
    by unfold sidewaysScatteredHaloFlux; norm_num,
    ?_, ⟨rfl, rfl, rfl⟩⟩⟩
  unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
  norm_num

instance : Nonempty YangMillsPhysicalMechanismEmberFogMieRayleighDispersionAndHaloCert :=
  ym_physical_mechanism_ember_fog_mie_rayleigh_dispersion_and_halo_cert_nonempty

end YangMillsBlueprint.PhysicalMechanism
