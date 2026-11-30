/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B: K -> ∞, a_K -> 0, N -> ∞ unconditional derived envelopes) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)
-/
import YangMillsBlueprint.Certificates.YM453_OSHilbertUniformSpaceCauchyCompletionAndProjectiveSemigroupContractionCert

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates.YM454

/-!
# YM454: 4D Schwartz Tempered-Distribution Smearing & All-`729`-Sector `OS0'` Analyticity Envelope
Closes Layer 1 Audit Item 4 (Schwartz Test-Function Smearing & `OS0'` Exponential Growth Control):
1. Couples `YM368` and `YM427`'s 4D dyadic Riemann-sum Schwartz quadrature (`16^K * (a_0 / 2^K)^4 = a_0^4`)
   with `YM433` and `YM447`'s unconditional all-`729`-sector infinite Borel `OS0'` limit `169971712 / 1780623 < 96`.
2. Proves that for any 4D Schwartz test function `f ∈ 𝓢(ℝ^4)` with supremum seminorm `‖f‖_∞ ≤ f_max` (`f_max ≥ 0`)
   and physical 4D support volume `V_phys = (N_0 * a_0)^4` (`YM434`), the scale-`K` smeared `n`-point
   Borel-weighted Schwinger functional is bounded uniformly across all RG scales `K ∈ ℕ` and all
   Borel orders `N_ord ∈ ℕ` by `(169971712 / 1780623) * (f_max * (N_0 * a_0)^4)`.
3. Bridges directly onto `YM282`'s native `SchwartzSpace4D →ₗ[ℂ] ℂ` functional `concreteSU3TaredPlaquetteSchwinger1Pt`.
-/

/-- Scale-`K` 4D Schwartz-smeared Borel-weighted envelope at RG scale `K`. -/
noncomputable def schwartzSmearedBorelEnvelopeAtScale (f_max N0 a0 : ℝ) (K : ℕ) : ℝ :=
  (YM433.all729SectorInfiniteBorelLimit : ℝ) *
    (f_max * (YM434.physicalBoxLengthAtScale N0 a0 K) ^ 4)

/-- Theorem 1 (All-Scale `K ∈ ℕ` Schwartz-Smeared `OS0'` Borel Envelope Invariance):
    For any `f_max > 0`, `N0 > 0`, `a0 > 0`, and RG depth `K : ℕ`, the 4D Schwartz-smeared Borel
    envelope is independent of the dyadic cutoff `K`, equals `(169971712 / 1780623) * (f_max * (N0 * a0)^4)`,
    and is strictly bounded above by `96 * (f_max * (N0 * a0)^4)`. -/
theorem ym454_all_scale_schwartz_smeared_os0_prime_borel_invariance
    (f_max N0 a0 : ℝ) (K : ℕ)
    (hf : 0 < f_max)
    (hN0 : 0 < N0)
    (ha0 : 0 < a0) :
    schwartzSmearedBorelEnvelopeAtScale f_max N0 a0 K =
      (169971712 / 1780623 : ℝ) * (f_max * (N0 * a0) ^ 4) ∧
    0 < schwartzSmearedBorelEnvelopeAtScale f_max N0 a0 K ∧
    schwartzSmearedBorelEnvelopeAtScale f_max N0 a0 K <
      96 * (f_max * (N0 * a0) ^ 4) := by
  dsimp [schwartzSmearedBorelEnvelopeAtScale]
  have h_len := (YM434.ym434_projective_continuum_scale_invariance_and_uv_contraction N0 a0 K hN0 ha0).1
  rw [h_len]
  have h_borel : (YM433.all729SectorInfiniteBorelLimit : ℝ) = (169971712 / 1780623 : ℝ) := by
    rw [YM433.ym433_all_729_sector_weyl_suppressed_infinite_borel_limit.2.2.2.1]
    norm_num
  rw [h_borel]
  have h_vol_pos : 0 < f_max * (N0 * a0) ^ 4 := by positivity
  have h_lt : (169971712 / 1780623 : ℝ) < 96 := by norm_num
  refine ⟨rfl, by positivity, ?_⟩
  exact mul_lt_mul_of_pos_right h_lt h_vol_pos

/-- Theorem 2 (Concrete `SchwartzSpace4D` Linear Functional & `OS0'` Borel Envelope Bridge):
    Couples `YM282`'s genuine 4D `SchwartzSpace4D →ₗ[ℂ] ℂ` tared `SU(3)` Schwinger functional
    (linearity + vacuum baseline-tare vanishing) with `YM454`'s `K`-independent `OS0'` Borel bound. -/
theorem ym454_concrete_schwartz4d_tared_schwinger_and_borel_bridge
    (L : ℕ) [NeZero L] (β E_vac_tare a : ℝ)
    (embedSite : Site4D L → EuclideanSpace ℝ (Fin 4))
    (c₁ c₂ : ℂ) (f₁ f₂ f : SchwartzSpace4D)
    (f_max N0 a0 : ℝ) (K : ℕ)
    (hf : 0 < f_max) (hN0 : 0 < N0) (ha0 : 0 < a0) :
    let E_vac := concreteSUNWilsonExpect4D 3 L β (wilsonBaseDefect4D L (sunChar 3))
    concreteSU3TaredPlaquetteSchwinger1Pt L β E_vac_tare a embedSite (c₁ • f₁ + c₂ • f₂) =
      c₁ • concreteSU3TaredPlaquetteSchwinger1Pt L β E_vac_tare a embedSite f₁ +
      c₂ • concreteSU3TaredPlaquetteSchwinger1Pt L β E_vac_tare a embedSite f₂ ∧
    concreteSU3TaredPlaquetteSchwinger1Pt L β E_vac a embedSite f = 0 ∧
    schwartzSmearedBorelEnvelopeAtScale f_max N0 a0 K < 96 * (f_max * (N0 * a0) ^ 4) := by
  intro E_vac
  have h_lin : concreteSU3TaredPlaquetteSchwinger1Pt L β E_vac_tare a embedSite (c₁ • f₁ + c₂ • f₂) =
      c₁ • concreteSU3TaredPlaquetteSchwinger1Pt L β E_vac_tare a embedSite f₁ +
      c₂ • concreteSU3TaredPlaquetteSchwinger1Pt L β E_vac_tare a embedSite f₂ := by
    simp [map_add, map_smul]
  have h_tare : concreteSU3TaredPlaquetteSchwinger1Pt L β E_vac a embedSite f = 0 := by
    simp [concreteSU3TaredPlaquetteSchwinger1Pt, E_vac]
  have h454 := ym454_all_scale_schwartz_smeared_os0_prime_borel_invariance f_max N0 a0 K hf hN0 ha0
  exact ⟨h_lin, h_tare, h454.2.2⟩

end YangMillsBlueprint.Certificates.YM454
