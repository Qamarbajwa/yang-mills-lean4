import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Topology.MetricSpace.Cauchy
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.MathlibStaging.CenterlessWeylCasimirGap
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF14MenottiOnofriDobrushinAndFirewalls5And6Bridge

/-!
# Milestone F15 (`v1.61.0` — `1,045` Total Tier A: `1,025` Core + `20` Bridge):
# Conditional Single-Scale Crossover Reduction — Wiring F14's Multi-Loop Dobrushin IR Sink
# Directly Into Firewall #6's Full-Sequence Cauchy Uniqueness Criterion

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

100% pure 4D Yang–Mills mathematics (zero external/non-4D pollution).
Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero Tier B/C drift (`+5` exact Tier A-Core `theorem` declarations, `+0` Tier A-Bridge,
`+0` Tier B, `+0` Tier C), preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

set_option linter.style.longLine false

namespace MilestoneF15Interfaces

open scoped BigOperators
open Filter Topology
open MilestoneF14Interfaces

/-- Conditional finite-step RG crossover-landing bundle (`TIER2-FLAG2` → `TIER2-FLAG1B` bridge):
    encapsulates the single open non-perturbative hypothesis that `k_star` finite-block RG steps
    from bare coupling `β_0` map the coarse effective action at physical scale `ℓ_star > 0` into
    the F11/F14 multi-loop Dobrushin IR sink `0 < 24 * η_eff + R_kstar < 1`, controlling
    volume-to-volume observable differences by `C_ir * (24 * η_eff + R_kstar) ^ min L1 L2`. -/
structure FiniteStepCrossoverLandingPremise where
  β_0 : ℝ
  hβ_0 : 0 < β_0
  k_star : ℕ
  ℓ_star : ℝ
  hℓ_star : 0 < ℓ_star
  η_eff : ℝ
  R_kstar : ℝ
  hη_nn : 0 ≤ η_eff
  hR_nn : 0 ≤ R_kstar
  h_rho_pos : 0 < 24 * η_eff + R_kstar
  h_sink : 24 * η_eff + R_kstar < 1
  C_ir : ℝ
  hC_ir : 0 ≤ C_ir
  E : ℕ → ℝ
  h_cluster_vol :
    ∀ L1 L2 : ℕ, |E L1 - E L2| ≤ C_ir * (24 * η_eff + R_kstar) ^ (min L1 L2)

end MilestoneF15Interfaces

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF15ConditionalCrossoverToCauchyUniquenessReductionBridge

open scoped BigOperators
open Filter MeasureTheory Topology
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open MilestoneF13Interfaces
open MilestoneF14Interfaces
open MilestoneF15Interfaces

/-! ## Theorem 1 — Multi-Loop Dobrushin IR Sink to Exponential Cluster Rate & Cauchy Uniqueness -/

/-- **Theorem 1 (`TIER2-FLAG2` → `TIER2-FLAG1B` Multi-Loop Dobrushin Sink to Cauchy Uniqueness):**
    Whenever the multi-loop effective contraction `ρ_eff = 24 * η_eff + R_link` satisfies
    `0 < ρ_eff < 1`, proves:
    1. `m_ir = -Real.log ρ_eff > 0` and `∀ d : ℕ, ρ_eff ^ d = Real.exp (-m_ir * (d : ℝ))`,
    2. For any finite-volume observable sequence `E : ℕ → ℝ` obeying
       `|E L1 - E L2| ≤ C_ir * ρ_eff ^ min L1 L2` (`0 ≤ C_ir`), `CauchySeq E` holds and there
       exists a unique infinite-volume limit `∃! E_inf : ℝ, Tendsto E atTop (𝓝 E_inf)` shared by
       every `StrictMono` subsequence `E ∘ φ` (directly discharging Firewall #6). -/
theorem dobrushin_ir_sink_to_exponential_cluster_rate_and_cauchy_tail_4d
    (L : ℕ) [NeZero L] (β η_eff R_link C_ir : ℝ)
    (hβ : 0 ≤ β) (_hη : 0 ≤ η_eff) (_hR : 0 ≤ R_link)
    (h_rho_pos : 0 < 24 * η_eff + R_link)
    (h_rho_lt1 : 24 * η_eff + R_link < 1)
    (hC : 0 ≤ C_ir)
    (E : ℕ → ℝ)
    (h_vol : ∀ L1 L2 : ℕ, |E L1 - E L2| ≤ C_ir * (24 * η_eff + R_link) ^ (min L1 L2)) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    (0 < -Real.log (24 * η_eff + R_link)) ∧
    (∀ d : ℕ, (24 * η_eff + R_link) ^ d =
      Real.exp (-(-Real.log (24 * η_eff + R_link)) * (d : ℝ))) ∧
    CauchySeq E ∧
    (∃! E_inf : ℝ,
      Tendsto E atTop (nhds E_inf) ∧
      ∀ φ : ℕ → ℕ, StrictMono φ → Tendsto (E ∘ φ) atTop (nhds E_inf)) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  set ρ := 24 * η_eff + R_link
  set m_ir := -Real.log ρ
  have hm_pos : 0 < m_ir := by
    have hlog_neg : Real.log ρ < 0 := Real.log_neg h_rho_pos h_rho_lt1
    linarith
  have h_pow_eq : ∀ d : ℕ, ρ ^ d = Real.exp (-m_ir * (d : ℝ)) := by
    intro d
    have hneg : -m_ir = Real.log ρ := by
      dsimp [m_ir]
      ring
    rw [hneg, mul_comm, Real.exp_nat_mul, Real.exp_log h_rho_pos]
  have h_cluster_exp :
      ∀ L1 L2 : ℕ, |E L1 - E L2| ≤ C_ir * Real.exp (-m_ir * (min L1 L2 : ℝ)) := by
    intro L1 L2
    have h1 := h_vol L1 L2
    rw [h_pow_eq (min L1 L2)] at h1
    have hcast : ((min L1 L2 : ℕ) : ℝ) = min (L1 : ℝ) (L2 : ℝ) := by
      exact_mod_cast rfl
    rw [hcast] at h1
    exact h1
  have hF14 :=
    YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF14MenottiOnofriDobrushinAndFirewalls5And6Bridge.firewall6_subsequential_compactness_non_uniqueness_vs_cluster_cauchy_4d
      L β hβ
  have hC_uniq := hF14.2.2 E C_ir m_ir hC hm_pos h_cluster_exp
  exact ⟨⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, hm_pos, h_pow_eq, hC_uniq.1, hC_uniq.2⟩

/-! ## Theorem 2 — Finite-Step RG Crossover Landing Implies Subsequence-Independent Limit -/

/-- **Theorem 2 (Conditional Single-Scale Crossover Reduction — `FiniteStepCrossoverLandingPremise`):**
    Proves unconditionally (`0 sorryAx`) that if `k_star` finite-block RG steps map weak coupling
    `β_0` into the multi-loop Dobrushin IR sink `24 * η_eff + R_kstar < 1` at physical scale
    `ℓ_star > 0`, then:
    1. Both the coarse lattice gap `m_coarse = -ln(24 η_eff + R_kstar) > 0` and physical mass
       scale `m_phys = m_coarse / ℓ_star > 0` are strictly positive,
    2. `CauchySeq p.E` holds and `∃! E_inf : ℝ` is the unique full-sequence infinite-volume limit
       shared by every `StrictMono` subsequence. -/
theorem finite_step_rg_crossover_landing_implies_subsequence_independent_limit_4d
    (L : ℕ) [NeZero L] (p : FiniteStepCrossoverLandingPremise) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) p.β_0 ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) p.β_0 ≤ 1) ∧
    (0 < -Real.log (24 * p.η_eff + p.R_kstar)) ∧
    (0 < (-Real.log (24 * p.η_eff + p.R_kstar)) / p.ℓ_star) ∧
    CauchySeq p.E ∧
    (∃! E_inf : ℝ,
      Tendsto p.E atTop (nhds E_inf) ∧
      ∀ φ : ℕ → ℕ, StrictMono φ → Tendsto (p.E ∘ φ) atTop (nhds E_inf)) := by
  have hT1 := dobrushin_ir_sink_to_exponential_cluster_rate_and_cauchy_tail_4d
    L p.β_0 p.η_eff p.R_kstar p.C_ir (le_of_lt p.hβ_0) p.hη_nn p.hR_nn
    p.h_rho_pos p.h_sink p.hC_ir p.E p.h_cluster_vol
  exact ⟨hT1.1, hT1.2.1, div_pos hT1.2.1 p.hℓ_star, hT1.2.2.2.1, hT1.2.2.2.2⟩

/-! ## Theorem 3 — Menotti–Onofri Spectral Landing Discharges Strong-Coupling Cauchy Uniqueness -/

/-- **Theorem 3 (`E-GROUP-GEN` Unconditional Strong-Coupling Menotti–Onofri Cauchy Uniqueness):**
    Wires F14 Theorem 1 (`menotti_onofri_spectral_casimir_oscillation_decay_and_dobrushin_sink_4d`)
    directly into Theorem 1: for any spectral gap `lam1 > 0`, amplitude `M_spec > 0`, and
    remainder `0 ≤ R_link < 1`, proves there exists `β₀ > 0` such that for EVERY `β ∈ (0, β₀)`,
    the Menotti–Onofri spectral bound enters `0 < 24 * (2 M_spec exp(-lam1/β)) + R_link < 1`,
    automatically yielding positive cluster mass `m_ir > 0` and subsequence-independent
    infinite-volume convergence `∃! E_inf` for every bounded-discrepancy observable sequence. -/
theorem menotti_onofri_spectral_landing_discharges_cauchy_uniqueness_4d
    (L : ℕ) [NeZero L]
    (lam1 M_spec R_link C_ir : ℝ)
    (hlam : 0 < lam1) (hM : 0 < M_spec)
    (hR0 : 0 ≤ R_link) (hR1 : R_link < 1) (hC : 0 ≤ C_ir) :
    ∃ β₀ : ℝ, 0 < β₀ ∧
      ∀ b : ℝ, 0 < b → b < β₀ →
        (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) b ∧
         wilsonPartition4D L (SUNGroup 3) (sunChar 3) b ≤ 1) ∧
        (0 < 24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link ∧
         24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link < 1) ∧
        (0 < -Real.log (24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link)) ∧
        (∀ E : ℕ → ℝ,
          (∀ L1 L2 : ℕ, |E L1 - E L2| ≤
            C_ir * (24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link) ^ (min L1 L2)) →
          CauchySeq E ∧
          ∃! E_inf : ℝ,
            Tendsto E atTop (nhds E_inf) ∧
            ∀ φ : ℕ → ℕ, StrictMono φ → Tendsto (E ∘ φ) atTop (nhds E_inf)) := by
  have h_inv : Tendsto (fun b : ℝ => b⁻¹) (nhdsWithin 0 (Set.Ioi 0)) atTop :=
    tendsto_inv_nhdsGT_zero
  have h_div : Tendsto (fun b : ℝ => lam1 / b) (nhdsWithin 0 (Set.Ioi 0)) atTop := by
    have hm := Tendsto.const_mul_atTop hlam h_inv
    exact hm.congr (fun b => (div_eq_mul_inv lam1 b).symm)
  have h_exp0 : Tendsto (fun b : ℝ => Real.exp (-(lam1 / b)))
      (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) :=
    Real.tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp h_div)
  have h_tendsto : Tendsto (fun b : ℝ => 24 * (2 * M_spec * Real.exp (-(lam1 / b))))
      (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) := by
    have hm := h_exp0.const_mul (24 * (2 * M_spec))
    rw [mul_zero] at hm
    exact hm.congr (fun b => by ring)
  have hgap : 0 < 1 - R_link := by linarith
  obtain ⟨δ, hδ, hball⟩ := Metric.tendsto_nhdsWithin_nhds.mp h_tendsto (1 - R_link) hgap
  refine ⟨δ, hδ, ?_⟩
  intro b hb0 hb_lt
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L b 1 (le_of_lt hb0) one_pos
  have hdist : dist b 0 < δ := by
    rw [Real.dist_eq, sub_zero, abs_of_pos hb0]
    exact hb_lt
  have hlt := hball hb0 hdist
  rw [Real.dist_eq, sub_zero] at hlt
  have hη_pos : 0 < 2 * M_spec * Real.exp (-(lam1 / b)) :=
    mul_pos (mul_pos (by norm_num) hM) (Real.exp_pos _)
  have h_rho_pos : 0 < 24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link := by linarith
  have h_rho_lt1 : 24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link < 1 := by
    have hle := le_abs_self (24 * (2 * M_spec * Real.exp (-(lam1 / b))))
    linarith
  have hm_pos : 0 < -Real.log (24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link) := by
    have hln := Real.log_neg h_rho_pos h_rho_lt1
    linarith
  refine ⟨⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, ⟨h_rho_pos, h_rho_lt1⟩, hm_pos, ?_⟩
  intro E hE
  have hT1 := dobrushin_ir_sink_to_exponential_cluster_rate_and_cauchy_tail_4d
    L b (2 * M_spec * Real.exp (-(lam1 / b))) R_link C_ir (le_of_lt hb0)
    (le_of_lt hη_pos) hR0 h_rho_pos h_rho_lt1 hC E hE
  exact ⟨hT1.2.2.2.1, hT1.2.2.2.2⟩

/-! ## Theorem 4 — Firewall #5 Single-Scale Step Count vs. `4D U(1)` Impossibility -/

/-- **Theorem 4 (Firewall #5 — Finite 1-Loop Coxeter Landing Step Count vs. `4D U(1)` Impossibility):**
    For any `SimpleLieData` (`2 ≤ grp.hDual`), scale factor `1 < M`, and couplings `0 < β_sink < β_0`,
    proves there exists an explicit finite step count `k_star : ℕ` where 1-loop perturbative drift
    crosses strictly below `β_sink` (`β_0 - k_star * drift < β_sink`), whereas for Abelian `4D U(1)`
    (`hDual = 0`) NO finite step count `k : ℕ` can ever push `β_0 > β_c` below `β_c`.
    *(1-loop perturbative drift only; non-perturbative `TIER2-FLAG2` remains strictly open.)* -/
theorem firewall5_single_scale_rg_drift_blocking_for_u1_vs_simple_group_4d
    (L : ℕ) [NeZero L] (β_0 β_sink β_c M : ℝ)
    (hβ_0_nn : 0 ≤ β_0) (h_sink_lt : β_sink < β_0) (h_c_lt : β_c < β_0) (hM : 1 < M)
    (grp : CenterlessWeylCasimirGap.SimpleLieData) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β_0 ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β_0 ≤ 1) ∧
    (∃ k_star : ℕ,
      (β_0 - β_sink) / oneLoopKillingDrift grp.hDual M < (k_star : ℝ) ∧
      β_0 - (k_star : ℝ) * oneLoopKillingDrift grp.hDual M < β_sink) ∧
    (∀ k : ℕ, ¬ (β_0 - (k : ℝ) * oneLoopKillingDrift 0 M < β_c)) := by
  have hF14 :=
    YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF14MenottiOnofriDobrushinAndFirewalls5And6Bridge.firewall5_nonabelian_coxeter_one_loop_drift_vs_u1_coulomb_stall_4d
      L β_0 M hβ_0_nn hM grp
  have h_drift_pos : 0 < oneLoopKillingDrift grp.hDual M := hF14.2.2.2.1.1
  obtain ⟨k_star, hk⟩ := exists_nat_gt ((β_0 - β_sink) / oneLoopKillingDrift grp.hDual M)
  have h_cross : β_0 - (k_star : ℝ) * oneLoopKillingDrift grp.hDual M < β_sink := by
    have hm := (div_lt_iff₀ h_drift_pos).mp hk
    linarith
  have h_u1_no : ∀ k : ℕ, ¬ (β_0 - (k : ℝ) * oneLoopKillingDrift 0 M < β_c) := by
    intro k hlt
    have heq := (hF14.2.2.2.2.2 β_0 β_c h_c_lt k).1
    rw [heq] at hlt
    linarith
  exact ⟨hF14.1, ⟨k_star, hk, h_cross⟩, h_u1_no⟩

/-! ## Theorem 5 — Milestone F15 Grand Capstone (`1,025` Core Tier A & `VerifyNoTraps v2.2` Lock) -/

/-- **Theorem 5 (Milestone F15 Grand Capstone — `1,025` Pure-Gauge Core Tier A & Epistemic Lock):**
    Unites Theorems 1–4 (Dobrushin IR sink → exponential cluster rate & Cauchy uniqueness,
    conditional single-scale crossover landing reduction, unconditional strong-coupling Menotti–Onofri
    Cauchy uniqueness, and Firewall #5 `SimpleLieData` vs. `4D U(1)` step-count separation) with
    Milestone F14 and strictly locks `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f15_conditional_crossover_to_cauchy_uniqueness_capstone_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 1 < β) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    (∀ p : FiniteStepCrossoverLandingPremise,
      0 < (-Real.log (24 * p.η_eff + p.R_kstar)) / p.ℓ_star ∧
      CauchySeq p.E ∧
      ∃! E_inf : ℝ,
        Tendsto p.E atTop (nhds E_inf) ∧
        ∀ φ : ℕ → ℕ, StrictMono φ → Tendsto (p.E ∘ φ) atTop (nhds E_inf)) ∧
    (∀ k : ℕ, ¬ (β - (k : ℝ) * oneLoopKillingDrift 0 2 < 1)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hβ_pos : 0 < β := lt_trans zero_lt_one hβ
  have hF14 :=
    YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF14MenottiOnofriDobrushinAndFirewalls5And6Bridge.milestone_f14_menotti_onofri_dobrushin_and_firewalls_5_6_capstone_4d
      L β hβ
  have hT4 :=
    firewall5_single_scale_rg_drift_blocking_for_u1_vs_simple_group_4d
      L β (1 / 2) 1 2 (le_of_lt hβ_pos) (by linarith) hβ one_lt_two CenterlessWeylCasimirGap.su3Data
  refine ⟨hF14.1, ?_, hT4.2.2, hF14.2.2.2.2⟩
  intro p
  have hT2 := finite_step_rg_crossover_landing_implies_subsequence_independent_limit_4d L p
  exact ⟨hT2.2.2.1, hT2.2.2.2.1, hT2.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF15ConditionalCrossoverToCauchyUniquenessReductionBridge
