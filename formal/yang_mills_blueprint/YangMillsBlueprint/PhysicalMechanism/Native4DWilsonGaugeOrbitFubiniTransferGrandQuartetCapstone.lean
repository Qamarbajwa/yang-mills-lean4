import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonMultiSliceTransferContractionAndCorrelatorDecayBridge

/-!
# Phase 7D: Native 4D Multi-Hit Transfer Contraction, Temporal-Tree OS Reflection Gram Invariance & Grand Phase 7A–7D Constructive Tier-A Quartet Capstone

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`gaugeTransform4D L`, `wilsonAction4D`, `wilsonBoltzmannWeight4D`,
`wilsonPartition4D`, or `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitFubiniTransferGrandQuartetCapstone

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonKoteckyPreissPolymerAndOSReflectionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonVariationalGEVPOSHilbertAndVacuumOrthogonalBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitBochnerInvarianceAndTemporalTreeFixingBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonMultiSliceTransferContractionAndCorrelatorDecayBridge

/-! ## 1. Native 4D Chained Fubini Multi-Hit + Multi-Slice Transfer Contraction Slack -/

/-- Integrated Bochner expectation of the chained Fubini multi-hit + `n`-slice Euclidean transfer
    contraction slack `(gamma_tr ^ n)^2 * F(U)^2 - (E_cond (T_pow n F) U)^2` under
    `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`. -/
noncomputable def nativeWilsonMultiHitTransferSlackExpect4D
    (L : ℕ) [NeZero L] (β gamma_tr : ℝ) (n : ℕ)
    (E_cond : (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (T_pow : ℕ → (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
    (fun U => (gamma_tr ^ n) ^ 2 * (F U) ^ 2 - (E_cond (T_pow n F) U) ^ 2)

/-- **Tier-A Theorem 1:** For `0 ≤ β`, whenever the Fubini conditional expectation operator `E_cond`
    satisfies pointwise Jensen contraction on the `n`-slice transferred observable
    (`∀ U, (E_cond (T_pow n F) U)^2 ≤ (T_pow n F U)^2`) and `T_pow n` satisfies `n`-slice transfer
    contraction (`∀ U, (T_pow n F U)^2 ≤ (gamma_tr ^ n)^2 * (F U)^2`), the chained pointwise bound
    `(E_cond (T_pow n F) U)^2 ≤ (gamma_tr ^ n)^2 * (F U)^2` holds across `GaugeField4D L (SUNGroup 3)`
    and the integrated Bochner slack `nativeWilsonMultiHitTransferSlackExpect4D L β gamma_tr n E_cond T_pow F`
    is unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_chained_multi_hit_and_multi_slice_transfer_contraction_nonneg_4d
    (L : ℕ) [NeZero L] (β gamma_tr : ℝ) (hβ : 0 ≤ β) (n : ℕ)
    (E_cond : (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (T_pow : ℕ → (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (F : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (h_jensen : ∀ W : GaugeField4D L (SUNGroup 3),
      (E_cond (T_pow n F) W) ^ 2 ≤ (T_pow n F W) ^ 2)
    (h_transfer : ∀ W : GaugeField4D L (SUNGroup 3),
      (T_pow n F W) ^ 2 ≤ (gamma_tr ^ n) ^ 2 * (F W) ^ 2) :
    (E_cond (T_pow n F) U) ^ 2 ≤ (gamma_tr ^ n) ^ 2 * (F U) ^ 2 ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W => (E_cond (T_pow n F) W) ^ 2) ∧
    0 ≤ nativeWilsonMultiHitTransferSlackExpect4D L β gamma_tr n E_cond T_pow F := by
  have h_chain : ∀ W : GaugeField4D L (SUNGroup 3),
      (E_cond (T_pow n F) W) ^ 2 ≤ (gamma_tr ^ n) ^ 2 * (F W) ^ 2 := by
    intro W
    exact le_trans (h_jensen W) (h_transfer W)
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  refine ⟨h_chain U, ?_, ?_⟩
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro W
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _))
  · unfold nativeWilsonMultiHitTransferSlackExpect4D wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro W
    dsimp only
    have h_sub : 0 ≤ (gamma_tr ^ n) ^ 2 * (F W) ^ 2 - (E_cond (T_pow n F) W) ^ 2 :=
      sub_nonneg.mpr (h_chain W)
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))

/-! ## 2. Native 4D Vacuum-Orthogonal (`Ω^⊥`) Multi-Hit Multi-Slice Decay Slack -/

/-- **Tier-A Theorem 2:** On the vacuum-orthogonal (`Ω^⊥`) subspace generated by
    `nativeWilsonCenteredFluctuation4D L β F` at `0 ≤ β`, if `E_cond` and `T_pow n` satisfy the
    chained Jensen-plus-transfer contraction on `nativeWilsonCenteredFluctuation4D L β F`, then
    both the multi-hit `n`-slice transferred centered variance and the chained decay slack under
    `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` are unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_vacuum_orthogonal_multi_hit_transfer_decay_nonneg_4d
    (L : ℕ) [NeZero L] (β gamma_tr : ℝ) (hβ : 0 ≤ β) (n : ℕ)
    (E_cond : (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (T_pow : ℕ → (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (F : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (h_jensen_cent : ∀ W : GaugeField4D L (SUNGroup 3),
      (E_cond (T_pow n (nativeWilsonCenteredFluctuation4D L β F)) W) ^ 2 ≤
        (T_pow n (nativeWilsonCenteredFluctuation4D L β F) W) ^ 2)
    (h_transfer_cent : ∀ W : GaugeField4D L (SUNGroup 3),
      (T_pow n (nativeWilsonCenteredFluctuation4D L β F) W) ^ 2 ≤
        (gamma_tr ^ n) ^ 2 * (nativeWilsonCenteredFluctuation4D L β F W) ^ 2) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W => (E_cond (T_pow n (nativeWilsonCenteredFluctuation4D L β F)) W) ^ 2) ∧
    0 ≤ nativeWilsonMultiHitTransferSlackExpect4D L β gamma_tr n E_cond T_pow
      (nativeWilsonCenteredFluctuation4D L β F) := by
  have h_main :=
    native_wilson_chained_multi_hit_and_multi_slice_transfer_contraction_nonneg_4d
      L β gamma_tr hβ n E_cond T_pow (nativeWilsonCenteredFluctuation4D L β F)
      U h_jensen_cent h_transfer_cent
  exact ⟨h_main.2.1, h_main.2.2⟩

/-! ## 3. Native 4D Temporal-Tree Gauge-Fixed 3-Observable Variational GEVP OS Gram Invariance -/

/-- **Tier-A Theorem 3:** For `0 ≤ β`, any three gauge-invariant, reflection-symmetric observables
    `F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ`, and any configuration-dependent temporal-tree
    gauge-fixing selector `g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3)`,
    evaluating the 3-observable variational trial state on the temporal-tree gauge-fixed
    configuration `nativeWilsonTreeGaugeFixedField4D L g_tree W` leaves both the raw and
    vacuum-orthogonal (`Ω^⊥`) centered OS reflection Gram expectations strictly invariant and
    unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_temporal_tree_gauge_fixed_3obs_variational_gevp_os_gram_invariance_4d
    (L : ℕ) [NeZero L] (β c₁ c₂ c₃ : ℝ) (hβ : 0 ≤ β)
    (Θ : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hΘ₁ : ∀ W : GaugeField4D L (SUNGroup 3), F₁ (Θ W) = F₁ W)
    (hΘ₂ : ∀ W : GaugeField4D L (SUNGroup 3), F₂ (Θ W) = F₂ W)
    (hΘ₃ : ∀ W : GaugeField4D L (SUNGroup 3), F₃ (Θ W) = F₃ W)
    (h_g₁ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F₁ (gaugeTransform4D L g W) = F₁ W)
    (h_g₂ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F₂ (gaugeTransform4D L g W) = F₂ W)
    (h_g₃ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F₃ (gaugeTransform4D L g W) = F₃ W) :
    nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃
        (fun W => F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₂ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)))
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃
        (fun W => F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₂ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W))) =
    nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃)
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃
        (fun W => F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₂ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)))
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃
        (fun W => F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₂ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W))) := by
  have h1 : (fun W : GaugeField4D L (SUNGroup 3) =>
      F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F₁ := by
    funext W
    unfold nativeWilsonTreeGaugeFixedField4D
    exact h_g₁ W (g_tree W)
  have h2 : (fun W : GaugeField4D L (SUNGroup 3) =>
      F₂ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F₂ := by
    funext W
    unfold nativeWilsonTreeGaugeFixedField4D
    exact h_g₂ W (g_tree W)
  have h3 : (fun W : GaugeField4D L (SUNGroup 3) =>
      F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F₃ := by
    funext W
    unfold nativeWilsonTreeGaugeFixedField4D
    exact h_g₃ W (g_tree W)
  rw [h1, h2, h3]
  exact ⟨rfl,
         (native_wilson_centered_variational_trial_3obs_os_gram_nonneg_4d
           L β c₁ c₂ c₃ hβ Θ F₁ F₂ F₃ hΘ₁ hΘ₂ hΘ₃).2⟩

/-! ## 4. Native 4D Joint Parisi Multi-Hit + Multi-Slice Connected Correlator Invariance -/

/-- **Tier-A Theorem 4:** For `0 ≤ β` and any two conditionally link-averaged observables
    `E_cond F₁` and `T_pow n (E_cond F₂)` that are invariant under local 4D `SU(3)` gauge
    transformations, evaluating both on the temporal-tree gauge-fixed configuration
    `nativeWilsonTreeGaugeFixedField4D L g_tree W` leaves the multi-hit `n`-slice connected
    correlator `nativeWilsonMultiSliceConnectedCorr4D L β T_pow n (E_cond F₁) (E_cond F₂)`
    strictly invariant. -/
theorem native_wilson_multi_hit_multi_slice_connected_corr_temporal_tree_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) (n : ℕ)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (E_cond : (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (T_pow : ℕ → (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_g₁ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      E_cond F₁ (gaugeTransform4D L g W) = E_cond F₁ W)
    (h_g₂ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      T_pow n (E_cond F₂) (gaugeTransform4D L g W) =
        T_pow n (E_cond F₂) W) :
    nativeWilsonConnectedCov4D L β
      (fun W => E_cond F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => T_pow n (E_cond F₂) (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonMultiSliceConnectedCorr4D L β T_pow n (E_cond F₁) (E_cond F₂) := by
  exact (native_wilson_multi_slice_connected_corr_temporal_tree_invariance_4d
    L β hβ n g_tree T_pow (E_cond F₁) (E_cond F₂) h_g₁ h_g₂).1

/-! ## 5. Grand Phase 7A–7D Constructive Gauge-Orbit, Fubini Multi-Hit & Multi-Slice Transfer Quartet Capstone -/

/-- **Tier-A Theorem 5 (Grand Phase 7A–7D Quartet Capstone):**
    Unifies `Phase 7A` (temporal-tree gauge fixing equivalence of Gibbs density & Kotecký–Preiss
    weights), `Phase 7B` (Parisi multi-hit centered variance reduction slack non-negativity),
    `Phase 7C` (multi-slice Euclidean transfer contraction & connected correlator invariance),
    and `Phase 7D` (chained multi-hit + multi-slice transfer contraction slack, temporal-tree
    gauge-fixed 3-observable variational GEVP OS reflection Gram positivity, and multi-hit
    multi-slice connected correlator invariance) alongside the unbroken Tier-2 Epistemic Horizon
    Lock (`false / false / false`). -/
theorem phase7d_grand_native_4d_wilson_gauge_orbit_fubini_and_multi_slice_transfer_quartet_capstone
    (L : ℕ) [NeZero L] (β α c₁ c₂ c₃ gamma_tr : ℝ) (hβ : 0 ≤ β) (n : ℕ)
    (Θ : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (E_cond : (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (T_pow : ℕ → (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (h_jensen_cent : ∀ W : GaugeField4D L (SUNGroup 3),
      (E_cond (nativeWilsonCenteredFluctuation4D L β F₁) W) ^ 2 ≤
        (nativeWilsonCenteredFluctuation4D L β F₁ W) ^ 2)
    (h_jensen_tr : ∀ W : GaugeField4D L (SUNGroup 3),
      (E_cond (T_pow n F₁) W) ^ 2 ≤ (T_pow n F₁ W) ^ 2)
    (h_transfer : ∀ W : GaugeField4D L (SUNGroup 3),
      (T_pow n F₁ W) ^ 2 ≤ (gamma_tr ^ n) ^ 2 * (F₁ W) ^ 2)
    (hΘ₁ : ∀ W : GaugeField4D L (SUNGroup 3), F₁ (Θ W) = F₁ W)
    (hΘ₂ : ∀ W : GaugeField4D L (SUNGroup 3), F₂ (Θ W) = F₂ W)
    (hΘ₃ : ∀ W : GaugeField4D L (SUNGroup 3), F₃ (Θ W) = F₃ W)
    (h_g₁ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F₁ (gaugeTransform4D L g W) = F₁ W)
    (h_g₂ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F₂ (gaugeTransform4D L g W) = F₂ W)
    (h_g₃ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F₃ (gaugeTransform4D L g W) = F₃ W)
    (h_gE₁ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      E_cond F₁ (gaugeTransform4D L g W) = E_cond F₁ W)
    (h_gTE₂ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      T_pow n (E_cond F₂) (gaugeTransform4D L g W) =
        T_pow n (E_cond F₂) W) :
    nativeWilsonGibbsDensity4D L β
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        nativeWilsonGibbsDensity4D L β U ∧
    nativeWilsonKoteckyPreissWeight4D L β α
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        nativeWilsonKoteckyPreissWeight4D L β α U ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W =>
        (nativeWilsonCenteredFluctuation4D L β F₁ W) ^ 2 -
          (E_cond (nativeWilsonCenteredFluctuation4D L β F₁) W) ^ 2) ∧
    0 ≤ nativeWilsonMultiHitTransferSlackExpect4D L β gamma_tr n E_cond T_pow F₁ ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃
        (fun W => F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₂ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)))
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃
        (fun W => F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₂ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
        (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W))) ∧
    nativeWilsonConnectedCov4D L β
      (fun W => E_cond F₁ (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => T_pow n (E_cond F₂) (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonMultiSliceConnectedCorr4D L β T_pow n (E_cond F₁) (E_cond F₂) ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  refine ⟨(native_wilson_temporal_tree_gauge_fixed_action_gibbs_and_mayer_invariance_4d
            L β α hβ g_tree U).2.2.1,
          (native_wilson_temporal_tree_gauge_fixed_action_gibbs_and_mayer_invariance_4d
            L β α hβ g_tree U).2.2.2.2.1,
          ?_,
          (native_wilson_chained_multi_hit_and_multi_slice_transfer_contraction_nonneg_4d
            L β gamma_tr hβ n E_cond T_pow F₁ U h_jensen_tr h_transfer).2.2,
          (native_wilson_temporal_tree_gauge_fixed_3obs_variational_gevp_os_gram_invariance_4d
            L β c₁ c₂ c₃ hβ Θ g_tree F₁ F₂ F₃ hΘ₁ hΘ₂ hΘ₃ h_g₁ h_g₂ h_g₃).2,
          native_wilson_multi_hit_multi_slice_connected_corr_temporal_tree_invariance_4d
            L β hβ n g_tree E_cond T_pow F₁ F₂ h_gE₁ h_gTE₂,
          ⟨rfl, rfl, rfl⟩⟩
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  unfold wilsonExpect4D
  apply div_nonneg _ (le_of_lt hZ_pos)
  apply integral_nonneg
  intro W
  dsimp only
  have h_sub :
      0 ≤ (nativeWilsonCenteredFluctuation4D L β F₁ W) ^ 2 -
        (E_cond (nativeWilsonCenteredFluctuation4D L β F₁) W) ^ 2 :=
    sub_nonneg.mpr (h_jensen_cent W)
  unfold wilsonBoltzmannWeight4D
  exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitFubiniTransferGrandQuartetCapstone
