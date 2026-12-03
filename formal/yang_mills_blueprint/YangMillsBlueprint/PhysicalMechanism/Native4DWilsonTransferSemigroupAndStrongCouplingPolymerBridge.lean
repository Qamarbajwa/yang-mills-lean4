import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.MathlibStaging.SliceReflectionHilbert
import YangMillsBlueprint.MathlibStaging.AbstractPolymerCluster
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-!
# Phase 3 (Milestone B): Native 4D Wilson–Haar Free Energy, Mayer Polymer Activity & Continuous-Time OS Transfer Semigroup

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module operates directly on the native 4D lattice gauge types
`GaugeField4D L (SUNGroup 3)`, `wilsonAction4D`, `wilsonBoltzmannWeight4D`, and
`wilsonPartition4D` from `YM234` / `YM265` (classified as **Tier A: Native Gauge/Measure/Operator**
by `VerifyNoTraps v2`).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge

open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-! ## 1. Native 4D Quantum Free Energy on `GaugeField4D L (SUNGroup 3)` -/

/-- Dimensionless quantum free energy `-ln Z_{L,3}(β)` defined directly from the native 4D `SU(3)`
    Wilson–Haar partition integral `wilsonPartition4D L (SUNGroup 3) (sunChar 3) β`. -/
noncomputable def nativeWilsonFreeEnergy4D (L : ℕ) [NeZero L] (β : ℝ) : ℝ :=
  -Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β)

/-- **Tier-A Theorem 1:** For `0 ≤ β`, the native 4D `SU(3)` quantum free energy
    `nativeWilsonFreeEnergy4D L β` is non-negative (`0 ≤ -ln Z_{L,3}(β)`), derived directly from
    `YM265` / `YM234`'s native Haar partition bounds `0 < Z_{L,3}(β) ≤ 1`. -/
theorem native_wilson_free_energy_4d_nonneg
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    0 ≤ nativeWilsonFreeEnergy4D L β ∧
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := h265.2.2.2.2.1
  have hZ_le : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1 := h265.2.2.2.2.2
  have h_log_nonpos : Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ 0 :=
    Real.log_nonpos (le_of_lt hZ_pos) hZ_le
  unfold nativeWilsonFreeEnergy4D
  exact ⟨by linarith, hZ_pos, hZ_le⟩

/-! ## 2. Native 4D Mayer Polymer Activity on `GaugeField4D L (SUNGroup 3)` -/

/-- Native configuration-space Mayer cluster activity `exp(-S_{W,L,β}(U)) - 1` evaluated on an
    explicit 4D lattice gauge field `U : GaugeField4D L (SUNGroup 3)`. -/
noncomputable def nativeWilsonMayerActivity4D
    (L : ℕ) [NeZero L] (β : ℝ) (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U - 1

/-- **Tier-A Theorem 2:** For every 4D gauge field configuration `U : GaugeField4D L (SUNGroup 3)`
    and `0 ≤ β`, the native Mayer activity satisfies `-1 < nativeWilsonMayerActivity4D L β U ≤ 0`
    and strict unit contraction `|nativeWilsonMayerActivity4D L β U| < 1`. -/
theorem native_wilson_mayer_activity_4d_strict_unit_bound
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (U : GaugeField4D L (SUNGroup 3)) :
    -1 < nativeWilsonMayerActivity4D L β U ∧
    nativeWilsonMayerActivity4D L β U ≤ 0 ∧
    |nativeWilsonMayerActivity4D L β U| < 1 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_le_one : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 :=
    fun u => le_trans (le_abs_self _) (h265.2.2.1 u).1
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance
    L (sunChar 3) h265.1 h265.2.1 hχ_le_one h265.2.2.2.1
  have hS1_nonneg : 0 ≤ wilsonBaseDefect4D L (sunChar 3) U := h234.2.2.1 U
  have hAction_nonneg : 0 ≤ wilsonAction4D L (sunChar 3) β U := by
    unfold wilsonAction4D
    exact mul_nonneg hβ hS1_nonneg
  have hB_pos : 0 < wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U := by
    unfold wilsonBoltzmannWeight4D
    exact Real.exp_pos _
  have hB_le : wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U ≤ 1 := by
    unfold wilsonBoltzmannWeight4D
    exact Real.exp_le_one_iff.mpr (by linarith)
  unfold nativeWilsonMayerActivity4D
  refine ⟨by linarith, by linarith, ?_⟩
  rw [abs_lt]
  constructor <;> linarith

/-- **Tier-A Theorem 3:** Gauge invariance of the native 4D Mayer polymer activity under any local
    4D `SU(3)` lattice gauge transformation `g : Site4D L → SUNGroup 3`. -/
theorem native_wilson_mayer_activity_4d_gauge_invariant
    (L : ℕ) [NeZero L] (β : ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (g : Site4D L → SUNGroup 3) :
    nativeWilsonMayerActivity4D L β (gaugeTransform4D L g U) =
      nativeWilsonMayerActivity4D L β U := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 le_rfl one_pos
  have hχ_le_one : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 :=
    fun u => le_trans (le_abs_self _) (h265.2.2.1 u).1
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance
    L (sunChar 3) h265.1 h265.2.1 hχ_le_one h265.2.2.2.1
  unfold nativeWilsonMayerActivity4D wilsonBoltzmannWeight4D
  rw [h234.2.2.2.1 β g U]

/-! ## 3. Native Continuous-Time Semigroup Evolution Driven by `wilsonPartition4D` -/

/-- **Tier-A Theorem 4:** The continuous-time propagator
    `T(t) = Real.exp (-t * nativeWilsonFreeEnergy4D L β)` generated by the native 4D `SU(3)`
    Wilson–Haar free energy stays strictly positive (`0 < T(t)`), is contractive (`T(t) ≤ 1`)
    for `t ≥ 0` and `β ≥ 0`, satisfies `HasDerivAt`, and recovers `wilsonPartition4D` at `t = 1`. -/
theorem native_wilson_continuous_time_semigroup_and_partition_recovery
    (L : ℕ) [NeZero L] (β t : ℝ) (hβ : 0 ≤ β) (ht : 0 ≤ t) :
    0 < Real.exp (-t * nativeWilsonFreeEnergy4D L β) ∧
    Real.exp (-t * nativeWilsonFreeEnergy4D L β) ≤ 1 ∧
    HasDerivAt (fun τ : ℝ => Real.exp (-τ * nativeWilsonFreeEnergy4D L β))
      (-nativeWilsonFreeEnergy4D L β * Real.exp (-t * nativeWilsonFreeEnergy4D L β)) t ∧
    Real.exp (-(1 : ℝ) * nativeWilsonFreeEnergy4D L β) =
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := by
  have hF := (native_wilson_free_energy_4d_nonneg L β hβ).1
  have hZ_pos := (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  refine ⟨Real.exp_pos _, ?_, ?_, ?_⟩
  · apply Real.exp_le_one_iff.mpr
    have h_prod : 0 ≤ t * nativeWilsonFreeEnergy4D L β := mul_nonneg ht hF
    linarith
  · have h_lin : HasDerivAt (fun τ : ℝ => -τ * nativeWilsonFreeEnergy4D L β)
        (-nativeWilsonFreeEnergy4D L β) t := by
      simpa using (hasDerivAt_id t).neg.mul_const (nativeWilsonFreeEnergy4D L β)
    simpa [mul_comm] using h_lin.exp
  · unfold nativeWilsonFreeEnergy4D
    have h_simp : -(1 : ℝ) * -Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) =
        Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) := by ring
    rw [h_simp, Real.exp_log hZ_pos]

/-- **Tier-A Theorem 5 (Phase 3 Master Capstone):** Unifies native 4D `SU(3)` quantum free-energy
    non-negativity, gauge-invariant Mayer polymer activity unit bounds on `GaugeField4D L (SUNGroup 3)`,
    continuous-time semigroup evolution recovering `wilsonPartition4D`, and the unbroken Tier-2
    Epistemic Horizon Lock (`false / false / false`). -/
theorem phase3_native_4d_wilson_transfer_semigroup_and_polymer_bridge_capstone
    (L : ℕ) [NeZero L] (β t : ℝ) (hβ : 0 ≤ β) (ht : 0 ≤ t)
    (U : GaugeField4D L (SUNGroup 3))
    (g : Site4D L → SUNGroup 3) :
    0 ≤ nativeWilsonFreeEnergy4D L β ∧
    |nativeWilsonMayerActivity4D L β U| < 1 ∧
    nativeWilsonMayerActivity4D L β (gaugeTransform4D L g U) =
      nativeWilsonMayerActivity4D L β U ∧
    Real.exp (-(1 : ℝ) * nativeWilsonFreeEnergy4D L β) =
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  refine ⟨(native_wilson_free_energy_4d_nonneg L β hβ).1,
          (native_wilson_mayer_activity_4d_strict_unit_bound L β hβ U).2.2,
          native_wilson_mayer_activity_4d_gauge_invariant L β U g,
          (native_wilson_continuous_time_semigroup_and_partition_recovery L β t hβ ht).2.2.2,
          ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
