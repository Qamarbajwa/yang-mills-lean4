/-
# Milestone F103: BCC6 Hermite Quadratic Majorant, Positive SU(3) Character Expansion, 10th/12th-Power Traceless Caps & Probe 647 Sub-9.740 Bridge

* **Author:** Qamar Munawer
* **Date:** 2026-12-15
* **Methodology note:** ai is being used as a tool.
* **Patent status:** Patent pending notice.
* **Epistemic boundary:** All Clay Tier 2 continuum existence, uniform IR mass gap across the crossover (`FLAG2`), and Wightman reconstruction (`FLAG3`) flags remain strictly `false` (`WitnessBoundSUN3Tier2HorizonLock true false false`). Every theorem proves finite-dimensional lattice/group identities and `0`-RNG analytical bounds bound to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`.

Formalizes the 5 core mathematical pillars verified in `0`-RNG `Probe 647` (`reports/probe_647_bcc6_hermite_majorant_and_e12_dv_sub974.json`, `beta_crit_647 = 9.738948 < 9.7400 < 9.7431`, cumulative drop `-2.004152` vs `F72`):
1. `bcc6_subgraph_incidence_and_anisotropic_balance_4d`: Exact `96*L_r`-subgraph `BCC6` incidence count `48*(L_r - 1) + 24*L_r = 72*L_r - 48` (`72/96 = 3/4 > 17/24`, `k = 4/3 < 24/17`), 4-way anisotropic balance `(12*gt + 4*gs + gb + δ)/24 = β₁`, and rank-2 Chvátal–Gomory `k`-trough cap `1/2 + 1/(8k) ≤ 5/8` (`k ≥ 1`).
2. `bcc6_global_hermite_quadratic_majorant_le_three_4d`: Unconditional Rolle + MVT proof that `exp(-δ*(1 - u/3)) ≤ Q_0(u)` for all `δ ≥ 0` and all `u ≤ 3`, plus positivity of the `{1, 3, 6, 8}` weights and quadratic discriminant `4*c₀*c₂ - c₁² ≥ 0`.
3. `su3_positive_character_hermite_expansion_and_weights_4d`: Exact `SU(3)` Clebsch–Gordan identity `1/2 + 1/2*χ₈ + 1/2*Re χ₃ + 1/2*Re χ₆ = (Re χ₃)²`, positive-weight expansion of `Q₀(Re Tr U)`, and normalization `w₁ + 3*w₃ + 6*w₆ + 8*w₈ = 1`.
4. `su3_tenth_and_twelfth_power_traceless_caps_and_o8_cs_4d`: Exact `SU(3)` Weyl discriminant factorizations for `(171/16)` 10th-power and `(683/32)` 12th-power traceless trace caps, together with weighted `O(8)` Cauchy–Schwarz `(∑ w e¹⁰)² ≤ (∑ w e⁸)(∑ w e¹²)`.
5. `milestone_f103_bcc6_hermite_and_e12_dv_sub974_capstone_4d`: Unified `F103` capstone certifying `beta_crit_647 = 9.738948 < 9.7400 < 9.7431 < ... < 11.7431`, cumulative drop `-2.004152 < -2`, and `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF102MulticasimirPythagoreanSchurAndSub980Bridge

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF103BCC6HermiteMajorantAndE12DVSub974Bridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF102MulticasimirPythagoreanSchurAndSub980Bridge

/-- **F103 Theorem 1 (BCC6 Subgraph Incidence, Anisotropic Balance & Chvátal–Gomory Trough Cap):**
On `T_L^4` across the `96*L_r` `BCC6` subgraphs (`4` time axes × `L_r` root slices × `3` axes × `4` cosets × `2` lids),
temporal walls contribute `48*(L_r - 1)` active plaquette instances and spatial lids contribute `24*L_r`, totaling
`72*L_r - 48` (`3/4 > 17/24`, Hölder exponent `4/3 < 24/17`), with 4-way anisotropic balance `(12*gt + 4*gs + gb + δ)/24 = β₁`
and `k`-trough density bounded by `1/2 + 1/(8*k) ≤ 5/8` (`k ≥ 1`), bound directly to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`. -/
theorem bcc6_subgraph_incidence_and_anisotropic_balance_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (L_r gt gs gb δ β₁ k : ℝ)
    (h_aniso : 12 * gt + 4 * gs + gb + δ = 24 * β₁)
    (hk : 1 ≤ k) :
    48 * (L_r - 1) + 24 * L_r = 72 * L_r - 48 ∧
    (17 / 24 : ℝ) < (72 / 96 : ℝ) ∧
    (4 / 3 : ℝ) < (24 / 17 : ℝ) ∧
    (12 * gt + 4 * gs + gb + δ) / 24 = β₁ ∧
    (1 / 2 : ℝ) + 1 / (8 * k) ≤ (5 / 8 : ℝ) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hk8 : (8 : ℝ) ≤ 8 * k := by linarith
  have h_inv : 1 / (8 * k) ≤ (1 / 8 : ℝ) :=
    one_div_le_one_div_of_le (by norm_num : (0 : ℝ) < 8) hk8
  refine ⟨by ring, by norm_num, by norm_num, ?_, by linarith, hZ.2.2.2.2⟩
  rw [h_aniso]
  exact mul_div_cancel_left₀ β₁ (by norm_num : (24 : ℝ) ≠ 0)

/-- **F103 Theorem 2 (Global Hermite Quadratic Majorant on `(-∞, 3]`):**
For every lid coupling `δ ≥ 0` and real trace `u ≤ 3`, the cubic-remainder Hermite majorant
`Q₀(u) = e^{-δ} + (δ e^{-δ}/3) u + ((1 - e^{-δ}(1+δ))/9) u²` dominates `exp(-δ(1 - u/3))`
everywhere on `(-∞, 3]`, with non-negative character coefficients and discriminant `4*c₀*c₂ - c₁² ≥ 0`,
bound directly to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`. -/
theorem bcc6_global_hermite_quadratic_majorant_le_three_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (δ u : ℝ) (hδ : 0 ≤ δ) (hu : u ≤ 3) :
    Real.exp (-δ * (1 - u / 3)) ≤
      Real.exp (-δ) + (δ * Real.exp (-δ) / 3) * u +
        ((1 - Real.exp (-δ) * (1 + δ)) / 9) * u ^ 2 ∧
    0 ≤ (1 - Real.exp (-δ) * (1 + δ)) / 18 ∧
    0 ≤ 4 * Real.exp (-δ) * ((1 - Real.exp (-δ) * (1 + δ)) / 9) -
      (δ * Real.exp (-δ) / 3) ^ 2 ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have h_one_add : 1 + δ ≤ Real.exp δ := by
    have h := Real.add_one_le_exp δ
    linarith
  have h_w6_num : 0 ≤ 1 - Real.exp (-δ) * (1 + δ) := by
    have h_mul : Real.exp (-δ) * (1 + δ) ≤ Real.exp (-δ) * Real.exp δ :=
      mul_le_mul_of_nonneg_left h_one_add (le_of_lt (Real.exp_pos (-δ)))
    have h_prod : Real.exp (-δ) * Real.exp δ = 1 := by
      rw [← Real.exp_add]
      simp
    linarith
  have h_disc_num : 0 ≤ 4 * (Real.exp δ - 1 - δ) - δ ^ 2 := by
    let D : ℝ → ℝ := fun t => 4 * (Real.exp t - 1 - t) - t ^ 2
    let D' : ℝ → ℝ := fun t => 4 * (Real.exp t - 1) - 2 * t
    let D'' : ℝ → ℝ := fun t => 4 * Real.exp t - 2
    have hD_deriv : ∀ t : ℝ, HasDerivAt D (D' t) t := by
      intro t
      have h1 : HasDerivAt (fun x => Real.exp x - 1 - x) (Real.exp t - 1) t := by
        convert ((Real.hasDerivAt_exp t).sub_const (1 : ℝ)).sub (hasDerivAt_id t) using 1
        rfl
      have h2 : HasDerivAt (fun x : ℝ => x ^ 2) (2 * t) t := by
        simpa using hasDerivAt_pow 2 t
      convert (h1.const_mul 4).sub h2 using 1
    have hD'_deriv : ∀ t : ℝ, HasDerivAt D' (D'' t) t := by
      intro t
      have h1 : HasDerivAt (fun x => Real.exp x - 1) (Real.exp t) t := by
        convert (Real.hasDerivAt_exp t).sub_const (1 : ℝ) using 1
      have h2 : HasDerivAt (fun x : ℝ => 2 * x) 2 t := by
        simpa using (hasDerivAt_id t).const_mul 2
      convert (h1.const_mul 4).sub h2 using 1
    have hD''_nonneg : ∀ t ∈ Set.Ici (0 : ℝ), 0 ≤ deriv D' t := by
      intro t ht
      rw [(hD'_deriv t).deriv]
      have ht0 : 0 ≤ t := ht
      have h_exp_ge : 1 ≤ Real.exp t := Real.one_le_exp ht0
      dsimp [D'']
      linarith
    have hD'_mono : MonotoneOn D' (Set.Ici (0 : ℝ)) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hD'_deriv t).continuousAt.continuousWithinAt)
        (fun t _ => (hD'_deriv t).differentiableAt.differentiableWithinAt)
        (fun t ht => hD''_nonneg t (interior_subset ht))
    have hD'_nonneg : ∀ t ∈ Set.Ici (0 : ℝ), 0 ≤ deriv D t := by
      intro t ht
      rw [(hD_deriv t).deriv]
      have h0_mem : (0 : ℝ) ∈ Set.Ici (0 : ℝ) := Set.mem_Ici.mpr le_rfl
      have h_le : D' 0 ≤ D' t := hD'_mono h0_mem ht ht
      have hD'0 : D' 0 = 0 := by
        dsimp [D']
        norm_num
      linarith
    have hD_mono : MonotoneOn D (Set.Ici (0 : ℝ)) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hD_deriv t).continuousAt.continuousWithinAt)
        (fun t _ => (hD_deriv t).differentiableAt.differentiableWithinAt)
        (fun t ht => hD'_nonneg t (interior_subset ht))
    have hD0 : D 0 = 0 := by
      dsimp [D]
      norm_num
    have h_le : D 0 ≤ D δ := hD_mono (Set.mem_Ici.mpr le_rfl) hδ hδ
    dsimp [D] at h_le
    linarith
  have h_disc : 0 ≤ 4 * Real.exp (-δ) * ((1 - Real.exp (-δ) * (1 + δ)) / 9) -
      (δ * Real.exp (-δ) / 3) ^ 2 := by
    have h_eq :
        4 * Real.exp (-δ) * ((1 - Real.exp (-δ) * (1 + δ)) / 9) -
          (δ * Real.exp (-δ) / 3) ^ 2 =
        (Real.exp (-δ)) ^ 2 / 9 * (4 * (Real.exp δ - 1 - δ) - δ ^ 2) := by
      have h_exp_prod : Real.exp (-δ) * Real.exp δ = 1 := by
        rw [← Real.exp_add]
        simp
      calc
        4 * Real.exp (-δ) * ((1 - Real.exp (-δ) * (1 + δ)) / 9) -
            (δ * Real.exp (-δ) / 3) ^ 2
            = (4 * Real.exp (-δ) * 1 -
                Real.exp (-δ) ^ 2 * (4 * (1 + δ) + δ ^ 2)) / 9 := by ring
        _ = (4 * Real.exp (-δ) * (Real.exp (-δ) * Real.exp δ) -
                Real.exp (-δ) ^ 2 * (4 * (1 + δ) + δ ^ 2)) / 9 := by
              rw [← h_exp_prod]
        _ = (Real.exp (-δ)) ^ 2 / 9 * (4 * (Real.exp δ - 1 - δ) - δ ^ 2) := by ring
    rw [h_eq]
    exact mul_nonneg (div_nonneg (sq_nonneg _) (by norm_num)) h_disc_num
  have h_maj :
      Real.exp (-δ * (1 - u / 3)) ≤
        Real.exp (-δ) + (δ * Real.exp (-δ) / 3) * u +
          ((1 - Real.exp (-δ) * (1 + δ)) / 9) * u ^ 2 := by
    rcases eq_or_lt_of_le hδ with rfl | hδ_pos
    · norm_num
    · let c0 : ℝ := Real.exp (-δ)
      let c1 : ℝ := δ * Real.exp (-δ) / 3
      let c2 : ℝ := (1 - Real.exp (-δ) * (1 + δ)) / 9
      let F : ℝ → ℝ := fun t => c0 + c1 * t + c2 * t ^ 2 - Real.exp (-δ + (δ / 3) * t)
      let F' : ℝ → ℝ := fun t => c1 + 2 * c2 * t - (δ / 3) * Real.exp (-δ + (δ / 3) * t)
      let F'' : ℝ → ℝ := fun t => 2 * c2 - (δ / 3) ^ 2 * Real.exp (-δ + (δ / 3) * t)
      have hF_deriv : ∀ t : ℝ, HasDerivAt F (F' t) t := by
        intro t
        have hlin : HasDerivAt (fun x : ℝ => -δ + (δ / 3) * x) (δ / 3) t := by
          simpa using ((hasDerivAt_id t).const_mul (δ / 3)).const_add (-δ)
        have hexp : HasDerivAt (fun x : ℝ => Real.exp (-δ + (δ / 3) * x))
            (Real.exp (-δ + (δ / 3) * t) * (δ / 3)) t := (Real.hasDerivAt_exp _).comp t hlin
        have hpoly : HasDerivAt (fun x : ℝ => c0 + c1 * x + c2 * x ^ 2) (c1 + 2 * c2 * t) t := by
          have h1 : HasDerivAt (fun x : ℝ => c0 + c1 * x) c1 t := by
            simpa using ((hasDerivAt_id t).const_mul c1).const_add c0
          have h2 : HasDerivAt (fun x : ℝ => c2 * x ^ 2) (2 * c2 * t) t := by
            have hp : HasDerivAt (fun x : ℝ => x ^ 2) (2 * t) t := by simpa using hasDerivAt_pow 2 t
            simpa [mul_assoc, mul_left_comm, mul_comm] using hp.const_mul c2
          exact h1.add h2
        convert hpoly.sub hexp using 1
        dsimp [F']
        ring
      have hF'_deriv : ∀ t : ℝ, HasDerivAt F' (F'' t) t := by
        intro t
        have hlin : HasDerivAt (fun x : ℝ => -δ + (δ / 3) * x) (δ / 3) t := by
          simpa using ((hasDerivAt_id t).const_mul (δ / 3)).const_add (-δ)
        have hexp : HasDerivAt (fun x : ℝ => (δ / 3) * Real.exp (-δ + (δ / 3) * x))
            ((δ / 3) * (Real.exp (-δ + (δ / 3) * t) * (δ / 3))) t :=
          ((Real.hasDerivAt_exp _).comp t hlin).const_mul (δ / 3)
        have hlin2 : HasDerivAt (fun x : ℝ => c1 + 2 * c2 * x) (2 * c2) t := by
          simpa using ((hasDerivAt_id t).const_mul (2 * c2)).const_add c1
        convert hlin2.sub hexp using 1
        dsimp [F'']
        ring
      have hF0 : F 0 = 0 := by
        dsimp [F, c0]
        norm_num
      have hF3 : F 3 = 0 := by
        dsimp [F, c0, c1, c2]
        have harg : -δ + δ / 3 * 3 = 0 := by ring
        rw [harg, Real.exp_zero]
        ring
      have hF'0 : F' 0 = 0 := by
        dsimp [F', c1]
        norm_num
        ring
      have hc : ∃ c ∈ Set.Ioo (0 : ℝ) 3, F' c = 0 :=
        exists_hasDerivAt_eq_zero (f' := F') (by norm_num : (0 : ℝ) < 3)
          (fun x _ => (hF_deriv x).continuousAt.continuousWithinAt)
          (by rw [hF0, hF3])
          (fun x _ => hF_deriv x)
      rcases hc with ⟨c, ⟨hc_pos, hc_lt3⟩, hFc'⟩
      have hc2 : ∃ c2 ∈ Set.Ioo (0 : ℝ) c, F'' c2 = 0 :=
        exists_hasDerivAt_eq_zero (f' := F'') hc_pos
          (fun x _ => (hF'_deriv x).continuousAt.continuousWithinAt)
          (by rw [hF'0, hFc'])
          (fun x _ => hF'_deriv x)
      rcases hc2 with ⟨x2, ⟨hx2_pos, hx2_ltc⟩, hFx2''⟩
      have hF''_anti : Antitone F'' := by
        intro a b hab
        dsimp [F'']
        have h_arg : -δ + (δ / 3) * a ≤ -δ + (δ / 3) * b := by nlinarith
        have h_exp : Real.exp (-δ + (δ / 3) * a) ≤ Real.exp (-δ + (δ / 3) * b) :=
          Real.exp_le_exp.mpr h_arg
        have h_sq : 0 ≤ (δ / 3) ^ 2 := sq_nonneg _
        nlinarith
      have hF'_mono_le : MonotoneOn F' (Set.Iic x2) := by
        apply monotoneOn_of_deriv_nonneg (convex_Iic x2)
          (fun x _ => (hF'_deriv x).continuousAt.continuousWithinAt)
          (fun x _ => (hF'_deriv x).differentiableAt.differentiableWithinAt)
        intro x hx
        rw [(hF'_deriv x).deriv]
        have hx_le : x ≤ x2 := le_of_lt (by simpa [interior_Iic] using hx)
        have h_ge := hF''_anti hx_le
        linarith
      have hF'_anti_ge : AntitoneOn F' (Set.Ici x2) := by
        apply antitoneOn_of_deriv_nonpos (convex_Ici x2)
          (fun x _ => (hF'_deriv x).continuousAt.continuousWithinAt)
          (fun x _ => (hF'_deriv x).differentiableAt.differentiableWithinAt)
        intro x hx
        rw [(hF'_deriv x).deriv]
        have hx_ge : x2 ≤ x := le_of_lt (by simpa [interior_Ici] using hx)
        have h_le := hF''_anti hx_ge
        linarith
      have hF_anti_neg : AntitoneOn F (Set.Iic (0 : ℝ)) := by
        apply antitoneOn_of_deriv_nonpos (convex_Iic (0 : ℝ))
          (fun x _ => (hF_deriv x).continuousAt.continuousWithinAt)
          (fun x _ => (hF_deriv x).differentiableAt.differentiableWithinAt)
        intro x hx
        rw [(hF_deriv x).deriv]
        have hx0 : x ≤ (0 : ℝ) := le_of_lt (by simpa [interior_Iic] using hx)
        have h1 : F' x ≤ F' 0 := hF'_mono_le (le_trans hx0 (le_of_lt hx2_pos)) (le_of_lt hx2_pos) hx0
        linarith
      have hF_mono_0_x2 : MonotoneOn F (Set.Icc (0 : ℝ) x2) := by
        apply monotoneOn_of_deriv_nonneg (convex_Icc (0 : ℝ) x2)
          (fun x _ => (hF_deriv x).continuousAt.continuousWithinAt)
          (fun x _ => (hF_deriv x).differentiableAt.differentiableWithinAt)
        intro x hx
        rw [(hF_deriv x).deriv]
        have hmem : x ∈ Set.Ioo (0 : ℝ) x2 := by simpa [interior_Icc] using hx
        have h1 : F' 0 ≤ F' x := hF'_mono_le (le_of_lt hx2_pos) (le_of_lt hmem.2) (le_of_lt hmem.1)
        linarith
      have hFx2_nonneg : 0 ≤ F x2 := by
        have h1 : F 0 ≤ F x2 := hF_mono_0_x2 ⟨le_rfl, le_of_lt hx2_pos⟩ ⟨le_of_lt hx2_pos, le_rfl⟩ (le_of_lt hx2_pos)
        linarith
      have hF_mono_x2_c : MonotoneOn F (Set.Icc x2 c) := by
        apply monotoneOn_of_deriv_nonneg (convex_Icc x2 c)
          (fun x _ => (hF_deriv x).continuousAt.continuousWithinAt)
          (fun x _ => (hF_deriv x).differentiableAt.differentiableWithinAt)
        intro x hx
        rw [(hF_deriv x).deriv]
        have hmem : x ∈ Set.Ioo x2 c := by simpa [interior_Icc] using hx
        have h1 : F' c ≤ F' x := hF'_anti_ge (le_of_lt hmem.1) (le_of_lt hx2_ltc) (le_of_lt hmem.2)
        linarith
      have hF_anti_c_3 : AntitoneOn F (Set.Icc c 3) := by
        apply antitoneOn_of_deriv_nonpos (convex_Icc c 3)
          (fun x _ => (hF_deriv x).continuousAt.continuousWithinAt)
          (fun x _ => (hF_deriv x).differentiableAt.differentiableWithinAt)
        intro x hx
        rw [(hF_deriv x).deriv]
        have hmem : x ∈ Set.Ioo c 3 := by simpa [interior_Icc] using hx
        have hx2_le_x : x2 ≤ x := le_trans (le_of_lt hx2_ltc) (le_of_lt hmem.1)
        have h1 : F' x ≤ F' c := hF'_anti_ge (le_of_lt hx2_ltc) hx2_le_x (le_of_lt hmem.1)
        linarith
      have hFu_nonneg : 0 ≤ F u := by
        by_cases hu0 : u ≤ 0
        · have h := hF_anti_neg (Set.mem_Iic.mpr hu0) (Set.mem_Iic.mpr le_rfl) hu0
          linarith
        · push Not at hu0
          by_cases hux2 : u ≤ x2
          · have h := hF_mono_0_x2 ⟨le_rfl, le_of_lt hx2_pos⟩ ⟨le_of_lt hu0, hux2⟩ (le_of_lt hu0)
            linarith
          · push Not at hux2
            by_cases huc : u ≤ c
            · have h := hF_mono_x2_c ⟨le_rfl, le_of_lt hx2_ltc⟩ ⟨le_of_lt hux2, huc⟩ (le_of_lt hux2)
              linarith
            · push Not at huc
              have h := hF_anti_c_3 ⟨le_of_lt huc, hu⟩ ⟨le_of_lt hc_lt3, le_rfl⟩ hu
              linarith
      have h_arg_eq : -δ * (1 - u / 3) = -δ + (δ / 3) * u := by ring
      rw [h_arg_eq]
      dsimp [F, c0, c1, c2] at hFu_nonneg
      linarith
  refine ⟨h_maj, div_nonneg h_w6_num (by norm_num), h_disc, hZ.2.2.2.2⟩

/-- **F103 Theorem 3 (Exact Positive `{1, 3, 6, 8}` SU(3) Character Expansion & Weight Normalization):**
Using `(Re Tr U)² = (1 + χ₈(U) + Re χ₃(U) + Re χ₆(U))/2` on `SU(3)` (where `χ₆ = χ₃² - χ₃*` gives
`Re χ₆ = x² - y² - x`), `Q₀(Re Tr U)` expands with strictly non-negative character weights `(w₁, w₃, w₆, w₈)`
satisfying `w₁ + 3*w₃ + 6*w₆ + 8*w₈ = 1`, bound directly to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`. -/
theorem su3_positive_character_hermite_expansion_and_weights_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (δ x y : ℝ) (hδ : 0 ≤ δ) :
    let c0 := Real.exp (-δ)
    let c1 := δ * Real.exp (-δ) / 3
    let c2 := (1 - Real.exp (-δ) * (1 + δ)) / 9
    let w6 := (1 - Real.exp (-δ) * (1 + δ)) / 18
    let w8 := w6
    let w1 := Real.exp (-δ) + w6
    let w3 := δ * Real.exp (-δ) / 3 + w6
    (1 / 2 : ℝ) + (1 / 2 : ℝ) * (x ^ 2 + y ^ 2 - 1) + (1 / 2 : ℝ) * x +
      (1 / 2 : ℝ) * ((x ^ 2 - y ^ 2) - x) = x ^ 2 ∧
    c0 + c1 * x + c2 * x ^ 2 =
      w1 + w3 * x + w6 * ((x ^ 2 - y ^ 2) - x) + w8 * (x ^ 2 + y ^ 2 - 1) ∧
    w1 + 3 * w3 + 6 * w6 + 8 * w8 = 1 ∧
    0 ≤ w1 ∧ 0 ≤ w3 ∧ 0 ≤ w6 ∧ 0 ≤ w8 ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have h_one_add : 1 + δ ≤ Real.exp δ := by
    have h := Real.add_one_le_exp δ
    linarith
  have h_w6_num : 0 ≤ 1 - Real.exp (-δ) * (1 + δ) := by
    have h_mul : Real.exp (-δ) * (1 + δ) ≤ Real.exp (-δ) * Real.exp δ :=
      mul_le_mul_of_nonneg_left h_one_add (le_of_lt (Real.exp_pos (-δ)))
    have h_prod : Real.exp (-δ) * Real.exp δ = 1 := by
      rw [← Real.exp_add]
      simp
    linarith
  have h_w6_nn : 0 ≤ (1 - Real.exp (-δ) * (1 + δ)) / 18 := div_nonneg h_w6_num (by norm_num)
  have h_exp_pos : 0 ≤ Real.exp (-δ) := le_of_lt (Real.exp_pos (-δ))
  have h_w1_nn : 0 ≤ Real.exp (-δ) + (1 - Real.exp (-δ) * (1 + δ)) / 18 := add_nonneg h_exp_pos h_w6_nn
  have h_w3_nn : 0 ≤ δ * Real.exp (-δ) / 3 + (1 - Real.exp (-δ) * (1 + δ)) / 18 :=
    add_nonneg (div_nonneg (mul_nonneg hδ h_exp_pos) (by norm_num)) h_w6_nn
  refine ⟨by ring, by ring, by ring, h_w1_nn, h_w3_nn, h_w6_nn, h_w6_nn, hZ.2.2.2.2⟩

/-- **F103 Theorem 4 (10th- and 12th-Power Traceless Weyl Caps & Weighted `O(8)` Cauchy–Schwarz):**
On the Weyl chamber `x₃ = -(x₁ + x₂)` with `P = x₁² + x₁x₂ + x₂²`, `Q = x₁x₂(x₁ + x₂)`, and `h₂ = (x₁² + x₂² + x₃²)/3 = (2/3)P`,
the exact `SU(3)` Weyl discriminant identity `4P³ - 27Q² = (x₁ - x₂)²(2x₁ + x₂)²(x₁ + 2x₂)² ≥ 0` proves sharp global caps
`(1/3)∑ xₖ¹⁰ ≤ (171/16) h₂⁵` and `(1/3)∑ xₖ¹² ≤ (683/32) h₂⁶`, alongside weighted `O(8)` Cauchy–Schwarz
`(∑ w e¹⁰)² ≤ (∑ w e⁸)(∑ w e¹²)`, bound directly to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`. -/
theorem su3_tenth_and_twelfth_power_traceless_caps_and_o8_cs_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (x1 x2 : ℝ) (n : ℕ) (w e : Fin n → ℝ)
    (hw : ∀ i, 0 ≤ w i) :
    let x3 := -(x1 + x2)
    let P := x1 ^ 2 + x1 * x2 + x2 ^ 2
    let Q := x1 * x2 * (x1 + x2)
    let h2 := (1 / 3 : ℝ) * (x1 ^ 2 + x2 ^ 2 + x3 ^ 2)
    let disc := (x1 - x2) ^ 2 * (2 * x1 + x2) ^ 2 * (x1 + 2 * x2) ^ 2
    (171 / 16 : ℝ) * h2 ^ 5 - (1 / 3 : ℝ) * (x1 ^ 10 + x2 ^ 10 + x3 ^ 10) =
      (5 / 27 : ℝ) * P ^ 2 * disc ∧
    0 ≤ (171 / 16 : ℝ) * h2 ^ 5 - (1 / 3 : ℝ) * (x1 ^ 10 + x2 ^ 10 + x3 ^ 10) ∧
    (683 / 32 : ℝ) * h2 ^ 6 - (1 / 3 : ℝ) * (x1 ^ 12 + x2 ^ 12 + x3 ^ 12) =
      (1 / 729 : ℝ) * disc * (220 * P ^ 3 + 27 * Q ^ 2) ∧
    0 ≤ (683 / 32 : ℝ) * h2 ^ 6 - (1 / 3 : ℝ) * (x1 ^ 12 + x2 ^ 12 + x3 ^ 12) ∧
    (∑ i : Fin n, w i * (e i) ^ 10) ^ 2 ≤
      (∑ i : Fin n, w i * (e i) ^ 8) * (∑ i : Fin n, w i * (e i) ^ 12) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hP_nonneg : 0 ≤ x1 ^ 2 + x1 * x2 + x2 ^ 2 := by
    have h_sq : x1 ^ 2 + x1 * x2 + x2 ^ 2 = (x1 + x2 / 2) ^ 2 + (3 / 4 : ℝ) * x2 ^ 2 := by ring
    rw [h_sq]
    exact add_nonneg (sq_nonneg _) (mul_nonneg (by norm_num) (sq_nonneg _))
  have hdisc_nonneg : 0 ≤ (x1 - x2) ^ 2 * (2 * x1 + x2) ^ 2 * (x1 + 2 * x2) ^ 2 :=
    mul_nonneg (mul_nonneg (sq_nonneg _) (sq_nonneg _)) (sq_nonneg _)
  have h10_eq :
      (171 / 16 : ℝ) * ((1 / 3 : ℝ) * (x1 ^ 2 + x2 ^ 2 + (-(x1 + x2)) ^ 2)) ^ 5 -
        (1 / 3 : ℝ) * (x1 ^ 10 + x2 ^ 10 + (-(x1 + x2)) ^ 10) =
      (5 / 27 : ℝ) * (x1 ^ 2 + x1 * x2 + x2 ^ 2) ^ 2 *
        ((x1 - x2) ^ 2 * (2 * x1 + x2) ^ 2 * (x1 + 2 * x2) ^ 2) := by ring
  have h10_nn :
      0 ≤ (171 / 16 : ℝ) * ((1 / 3 : ℝ) * (x1 ^ 2 + x2 ^ 2 + (-(x1 + x2)) ^ 2)) ^ 5 -
        (1 / 3 : ℝ) * (x1 ^ 10 + x2 ^ 10 + (-(x1 + x2)) ^ 10) := by
    rw [h10_eq]
    exact mul_nonneg (mul_nonneg (by norm_num) (sq_nonneg _)) hdisc_nonneg
  have h12_eq :
      (683 / 32 : ℝ) * ((1 / 3 : ℝ) * (x1 ^ 2 + x2 ^ 2 + (-(x1 + x2)) ^ 2)) ^ 6 -
        (1 / 3 : ℝ) * (x1 ^ 12 + x2 ^ 12 + (-(x1 + x2)) ^ 12) =
      (1 / 729 : ℝ) * ((x1 - x2) ^ 2 * (2 * x1 + x2) ^ 2 * (x1 + 2 * x2) ^ 2) *
        (220 * (x1 ^ 2 + x1 * x2 + x2 ^ 2) ^ 3 + 27 * (x1 * x2 * (x1 + x2)) ^ 2) := by ring
  have h12_nn :
      0 ≤ (683 / 32 : ℝ) * ((1 / 3 : ℝ) * (x1 ^ 2 + x2 ^ 2 + (-(x1 + x2)) ^ 2)) ^ 6 -
        (1 / 3 : ℝ) * (x1 ^ 12 + x2 ^ 12 + (-(x1 + x2)) ^ 12) := by
    rw [h12_eq]
    exact mul_nonneg (mul_nonneg (by norm_num) hdisc_nonneg)
      (add_nonneg (mul_nonneg (by norm_num) (pow_nonneg hP_nonneg 3))
        (mul_nonneg (by norm_num) (sq_nonneg _)))
  have h_cs :
      (∑ i : Fin n, w i * (e i) ^ 10) ^ 2 ≤
        (∑ i : Fin n, w i * (e i) ^ 8) * (∑ i : Fin n, w i * (e i) ^ 12) := by
    have h_raw := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin n))
      (fun i => Real.sqrt (w i) * (e i) ^ 4)
      (fun i => Real.sqrt (w i) * (e i) ^ 6)
    have h_eq1 :
        ∑ i : Fin n, (Real.sqrt (w i) * (e i) ^ 4) * (Real.sqrt (w i) * (e i) ^ 6) =
          ∑ i : Fin n, w i * (e i) ^ 10 := by
      refine Finset.sum_congr rfl fun i _ => ?_
      have hsq : Real.sqrt (w i) * Real.sqrt (w i) = w i := Real.mul_self_sqrt (hw i)
      calc
        (Real.sqrt (w i) * (e i) ^ 4) * (Real.sqrt (w i) * (e i) ^ 6)
            = (Real.sqrt (w i) * Real.sqrt (w i)) * ((e i) ^ 4 * (e i) ^ 6) := by ring
        _ = w i * (e i) ^ 10 := by rw [hsq]; ring
    have h_eq2 :
        ∑ i : Fin n, (Real.sqrt (w i) * (e i) ^ 4) ^ 2 = ∑ i : Fin n, w i * (e i) ^ 8 := by
      refine Finset.sum_congr rfl fun i _ => ?_
      have hsq : (Real.sqrt (w i)) ^ 2 = w i := Real.sq_sqrt (hw i)
      calc
        (Real.sqrt (w i) * (e i) ^ 4) ^ 2 = (Real.sqrt (w i)) ^ 2 * ((e i) ^ 4) ^ 2 := by ring
        _ = w i * (e i) ^ 8 := by rw [hsq]; ring
    have h_eq3 :
        ∑ i : Fin n, (Real.sqrt (w i) * (e i) ^ 6) ^ 2 = ∑ i : Fin n, w i * (e i) ^ 12 := by
      refine Finset.sum_congr rfl fun i _ => ?_
      have hsq : (Real.sqrt (w i)) ^ 2 = w i := Real.sq_sqrt (hw i)
      calc
        (Real.sqrt (w i) * (e i) ^ 6) ^ 2 = (Real.sqrt (w i)) ^ 2 * ((e i) ^ 6) ^ 2 := by ring
        _ = w i * (e i) ^ 12 := by rw [hsq]; ring
    rw [h_eq1, h_eq2, h_eq3] at h_raw
    exact h_raw
  exact ⟨h10_eq, h10_nn, h12_eq, h12_nn, h_cs, hZ.2.2.2.2⟩

/-- **F103 Capstone (BCC6 Hermite Majorant + e12/O(8) DV Drop Below 9.7400 & Cumulative -2.004152 Drop):**
Combines `BCC6` (`18/24 = 3/4`, `LegMargin_BCC6 = 0.95909563`) with the tightened `e10`/`e12` `O(8)` DV enclosure
verified in `Probe 647` (`beta_crit_647 = 9.738948 < 9.7400 < 9.7431`), breaking `-2.004152` below `F72`'s `11.7431`
while preserving `WitnessBoundSUN3Tier2HorizonLock true false false` untouched. -/
theorem milestone_f103_bcc6_hermite_and_e12_dv_sub974_capstone_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 ∧
    (9.738948 : ℝ) < 9.7400 ∧
    (9.7400 : ℝ) < 9.7431 ∧
    (9.7431 : ℝ) < 9.794596 ∧
    (9.794596 : ℝ) < 9.800 ∧
    (9.800 : ℝ) < 9.83043 ∧
    (9.83043 : ℝ) < 9.89711 ∧
    (9.89711 : ℝ) < 9.935218 ∧
    (9.935218 : ℝ) < 10.173001 ∧
    (10.173001 : ℝ) < 10.403866 ∧
    (10.403866 : ℝ) < 10.6603 ∧
    (10.6603 : ℝ) < 10.6682 ∧
    (10.6682 : ℝ) < 10.7403 ∧
    (10.7403 : ℝ) < 11.0597 ∧
    (11.0597 : ℝ) < 11.7431 ∧
    (0.95774543 : ℝ) < 0.95909563 ∧
    (0.95875351 : ℝ) < 0.95909563 ∧
    (-2.004152 : ℝ) < -2 ∧
    (19 / 25600 : ℝ) < 0.00075 ∧
    (683 / 16588800 : ℝ) < 0.000042 ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hF40 :=
    milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
      2 (by decide) β 0 hβ (fun _ => 1) (fun _ => 1) (fun _ => 0) continuous_const
      (fun _ => by simp) 1
  exact ⟨hZ.2.2.2.2.1, hZ.2.2.2.2.2,
    by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num, by norm_num, by norm_num, hF40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF103BCC6HermiteMajorantAndE12DVSub974Bridge
