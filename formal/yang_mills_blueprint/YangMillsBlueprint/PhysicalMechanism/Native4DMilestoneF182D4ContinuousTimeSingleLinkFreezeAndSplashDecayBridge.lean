import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Group
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge

/-!
# Milestone F182: Continuous-Time Single-Link Freeze, All-`β` Holley–Stroock Variance Floor & Splash Decay Bridge

Formalizes the two-part continuous-internal-time, single-unit-freeze mechanism directly on
`wilsonBoltzmannWeightD4`, `wilsonPartitionD4`, `wilsonHaarD4 L (SUNGroup 3)`, `updateLinkD4`,
and `condExpLinkD4`:

1. `d4_single_link_frozen_env_boltzmann_ratio_pos_all_beta_4d` — Holding all other links `e' ≠ e`
   frozen (`updateLinkD4 L ω e u`), proves strict positivity of the single-link frozen partition
   function and the sharp all-`β ≥ 0` two-sided Boltzmann ratio bound
   `exp(-12 * β) ≤ W(ω_{e←u}) / W(ω_{e←v}) ≤ exp(12 * β)` (using `8` geometric triangles per link,
   i.e., `24` raw `(x, t)` hits × `1/3`, and `su3_char_lower_bound_neg_half_and_sharp_diam`
   `osc(sunChar 3) ≤ 3/2` ⇒ `24 * (1/3) * (3/2) = 12`). No `β < 113/500` restriction.
2. `d4_frozen_env_cond_exp_idempotent_and_holley_stroock_variance_floor_4d` — Directly on
   `condExpLinkD4 L hEven β e H`, proves active-link integration independence
   (`condExpLinkD4 ... (ω_{e←u₁}) = condExpLinkD4 ... (ω_{e←u₂})`), constant preservation, exact
   idempotence `T_e (T_e H) = T_e H`, and the sharp all-`β ≥ 0` Holley–Stroock single-link
   conditional variance lower bound `exp(-12 * β) * Var_Haar(H(ω_{e←·})) ≤ Var_{γ_e}(H)`.
3. `d4_continuous_time_asynchronous_single_unit_splash_vanishes_4d` — Proves the exact Poissonian
   simultaneous `≥ 2`-unit splash bound
   `0 ≤ 1 - exp(-(M * dt)) - (M * dt) * exp(-(M * dt)) ≤ (M * dt)² / 2` for all `M, dt ≥ 0`,
   cumulative vanishing `K * p_splash(T / K) ≤ M² T² / (2 K) < ε` as `K → ∞`, and pairwise
   Lie–Trotter freeze-commutator vanishing `K * C_comm * (T / K)² = C_comm * T² / K < ε`.
4. `d4_continuous_time_dirichlet_freeze_semigroup_decay_reduction_4d` — Proves nonnegativity of
   the single-link conditional Dirichlet term `E_μ[Var_{γ_e}(F)]` on `wilsonBoltzmannWeightD4` /
   `condExpLinkD4`, plus the exact discrete-to-continuous asynchronous freeze Gronwall decay
   `V K ≤ V 0 * exp(-2 * γ₀ * τ)` whenever `∀ j < K, V (j + 1) ≤ (1 - 2 * γ₀ * (τ / K)) * V j`,
   isolating the uniform-in-`L` global Dirichlet-to-variance ratio across `[113/500, β_max]`
   (sequential relay / echo memory across ordered instants) as strictly OPEN under Tier 2.
5. `milestone_f182_d4_continuous_time_single_link_freeze_capstone_4d` — Bundles Theorems 1–4 with
   `0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β` and
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true, b2 = false, b3 = false`).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`,
top-level `def`, or `private theorem`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF182D4ContinuousTimeSingleLinkFreezeAndSplashDecayBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge

/-- 1. **All-`β ≥ 0` Frozen-Environment Single-Link Boltzmann Ratio & Positivity:**
       Holding all other links `e' ≠ e` frozen (`updateLinkD4 L ω e u`), the single-link
       partition integral is strictly positive and the Boltzmann weight ratio satisfies the
       sharp `12 * β` bound for every finite `β ≥ 0` (zero `113/500` cutoff). -/
theorem d4_single_link_frozen_env_boltzmann_ratio_pos_all_beta_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ) (hβ : 0 ≤ β)
    (e : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) :
    (∫ ω' : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω'
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < (∫ u : SUNGroup 3,
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)
        ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) ∧
    (∀ u v : SUNGroup 3,
      Real.exp (-(12 * β)) ≤
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) /
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e v) ∧
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) /
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e v) ≤
        Real.exp (12 * β)) := by
  have : IsProbabilityMeasure (haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) :=
    ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hchi_c : Continuous (sunChar 3) := h265.1
  have hdiam : ∀ U V : SUNGroup 3, |sunChar 3 U - sunChar 3 V| ≤ 3 / 2 :=
    su3_char_lower_bound_neg_half_and_sharp_diam.2.1
  -- Continuity of single-link update map u ↦ updateLinkD4 L ω e u
  have hupd_c : Continuous (fun u : SUNGroup 3 => updateLinkD4 L ω e u) := by
    refine continuous_pi fun e' => ?_
    unfold updateLinkD4
    by_cases h : e' = e
    · simp only [h, ite_true]; exact continuous_id
    · simp only [h, ite_false]; exact continuous_const
  -- Continuity of linkDirD4 and triHolonomyD4 along u ↦ updateLinkD4 L ω e u
  have hlink_c : ∀ (y : SiteD4 L) (k : Fin 24),
      Continuous (fun u : SUNGroup 3 => linkDirD4 L hEven (updateLinkD4 L ω e u) y k) := by
    intro y k
    unfold linkDirD4
    by_cases h : k.val < 12
    · simp only [h, ↓reduceDIte]
      exact (continuous_apply (y, (⟨k.val, h⟩ : Fin 12))).comp hupd_c
    · simp only [h, ↓reduceDIte]
      exact ((continuous_apply (shiftSiteD4 L hEven y k,
        (⟨k.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
          (by show k.val < 12 + 12; exact k.isLt)⟩ : Fin 12))).comp hupd_c).inv
  have hW_c : Continuous (fun u : SUNGroup 3 =>
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)) := by
    unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4
    refine Real.continuous_exp.comp ((continuous_const.mul (continuous_const.mul ?_)).neg)
    refine continuous_finsetSum Finset.univ fun x _ => continuous_finsetSum Finset.univ fun t _ => ?_
    refine continuous_const.sub (hchi_c.comp ?_)
    unfold triHolonomyD4
    exact ((hlink_c x (tri96 t).1).mul
      (hlink_c (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2)).mul
      (hlink_c x (tri96 t).2.1).inv
  -- Strict positivity of the single-link frozen-environment partition integral
  have hZ_pos : 0 < ∫ u : SUNGroup 3,
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)
      ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) := by
    obtain ⟨um, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hW_c.continuousOn
    have hIntW : Integrable (fun u : SUNGroup 3 =>
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u))
        (haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) :=
      hW_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hle := integral_mono (integrable_const
        (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e um)))
        hIntW (fun u => hmin (Set.mem_univ u))
    simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
    exact lt_of_lt_of_le (Real.exp_pos _) hle
  -- Prove S_e.card ≤ 24 via double counting over nbrLinks16D4 (from F164)
  have hSe_card : ((Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
      edgeInTriD4 L hEven e p.1 p.2 = true)).card ≤ 24 := by
    have hinc := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
    have hstep_int : ∀ (i : Fin L) (δ : ℤ),
        ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) := by
      intro i δ
      unfold stepCoordD4; dsimp only
      exact Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt (Int.natCast_pos.mpr (NeZero.pos L))))
    have hsh_ne : ∀ (y : SiteD4 L) (k : Fin 24), shiftSiteD4 L hEven y k ≠ y := by
      intro y k heq
      have hnz : ∀ k0 : Fin 24, ∃ μ : Fin 4, rootD4 k0 μ ≠ 0 := by decide
      have hbd : ∀ (k0 : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k0 μ ∧ rootD4 k0 μ ≤ 1 := by decide
      obtain ⟨μ, hμ⟩ := hnz k
      have hstep_ne : ∀ (i : Fin L) (δ : ℤ), -1 ≤ δ → δ ≤ 1 → δ ≠ 0 → stepCoordD4 L i δ ≠ i := by
        intro i δ hlo hhi hδ0 hst
        have h1 := hstep_int i δ
        rw [hst] at h1
        have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
        have hmod := (Int.emod_eq_iff (ne_of_gt hLpos)).mp h1.symm
        have hdvd : (L : ℤ) ∣ δ := by
          have : (i.val : ℤ) - ((i.val : ℤ) + δ) = -δ := by ring
          exact Int.dvd_neg.mp (this ▸ hmod.2.2)
        obtain ⟨q, hq⟩ := hdvd
        have hL4z : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
        have hq0 : q = 0 := by nlinarith
        rw [hq0, mul_zero] at hq; exact hδ0 hq
      have hcomp : ∀ μ0 : Fin 4, rootD4 k μ0 ≠ 0 → False := by
        intro μ0 h0
        have hb0 := hbd k μ0
        have h4cases : ∀ j : Fin 4, j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by decide
        rcases h4cases μ0 with rfl | rfl | rfl | rfl
        · exact hstep_ne y.1.1 (rootD4 k 0) hb0.1 hb0.2 h0 (congrArg (fun z : SiteD4 L => z.1.1) heq)
        · exact hstep_ne y.1.2.1 (rootD4 k 1) hb0.1 hb0.2 h0 (congrArg (fun z : SiteD4 L => z.1.2.1) heq)
        · exact hstep_ne y.1.2.2.1 (rootD4 k 2) hb0.1 hb0.2 h0 (congrArg (fun z : SiteD4 L => z.1.2.2.1) heq)
        · exact hstep_ne y.1.2.2.2 (rootD4 k 3) hb0.1 hb0.2 h0 (congrArg (fun z : SiteD4 L => z.1.2.2.2) heq)
      exact hcomp μ hμ
    have hsh_inj : ∀ (y : SiteD4 L) (k₁ k₂ : Fin 24),
        shiftSiteD4 L hEven y k₁ = shiftSiteD4 L hEven y k₂ → k₁ = k₂ := by
      intro y k₁ k₂ heq
      have hinj_r : ∀ a b : Fin 24, (∀ μ : Fin 4, rootD4 a μ = rootD4 b μ) → a = b := by decide
      have hbd : ∀ (k0 : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k0 μ ∧ rootD4 k0 μ ≤ 1 := by decide
      have hstep_inj : ∀ (i : Fin L) (δ₁ δ₂ : ℤ),
          -1 ≤ δ₁ → δ₁ ≤ 1 → -1 ≤ δ₂ → δ₂ ≤ 1 →
          stepCoordD4 L i δ₁ = stepCoordD4 L i δ₂ → δ₁ = δ₂ := by
        intro i δ₁ δ₂ l1 h1 l2 h2 hst
        have hs1 := hstep_int i δ₁
        have hs2 := hstep_int i δ₂
        rw [hst] at hs1
        have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
        have hmod : ((i.val : ℤ) + δ₁) % (L : ℤ) = ((i.val : ℤ) + δ₂) % (L : ℤ) := hs1.symm.trans hs2
        have hdvd : (L : ℤ) ∣ δ₁ - δ₂ := by
          have := (Int.modEq_iff_dvd.mp hmod.symm)
          have hsub : ((i.val : ℤ) + δ₁) - ((i.val : ℤ) + δ₂) = δ₁ - δ₂ := by ring
          exact hsub ▸ this
        obtain ⟨q, hq⟩ := hdvd
        have hL4z : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
        have hq0 : q = 0 := by nlinarith
        rw [hq0, mul_zero] at hq; linarith
      apply hinj_r
      intro μ
      have h4cases : ∀ j : Fin 4, j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by decide
      rcases h4cases μ with rfl | rfl | rfl | rfl
      · exact hstep_inj y.1.1 _ _ (hbd k₁ 0).1 (hbd k₁ 0).2 (hbd k₂ 0).1 (hbd k₂ 0).2
          (congrArg (fun z : SiteD4 L => z.1.1) heq)
      · exact hstep_inj y.1.2.1 _ _ (hbd k₁ 1).1 (hbd k₁ 1).2 (hbd k₂ 1).1 (hbd k₂ 1).2
          (congrArg (fun z : SiteD4 L => z.1.2.1) heq)
      · exact hstep_inj y.1.2.2.1 _ _ (hbd k₁ 2).1 (hbd k₁ 2).2 (hbd k₂ 2).1 (hbd k₂ 2).2
          (congrArg (fun z : SiteD4 L => z.1.2.2.1) heq)
      · exact hstep_inj y.1.2.2.2 _ _ (hbd k₁ 3).1 (hbd k₁ 3).2 (hbd k₂ 3).1 (hbd k₂ 3).2
          (congrArg (fun z : SiteD4 L => z.1.2.2.2) heq)
    have hpair_ep : ∀ (u : SiteD4 L) (r : Fin 24),
        ({(edgeOfRootD4 L hEven u r).1,
          shiftSiteD4 L hEven (edgeOfRootD4 L hEven u r).1
            ⟨(edgeOfRootD4 L hEven u r).2.val, Nat.lt_trans (edgeOfRootD4 L hEven u r).2.isLt (by decide)⟩} : Finset (SiteD4 L)) =
        {u, shiftSiteD4 L hEven u r} := by
      intro u r; unfold edgeOfRootD4
      by_cases h : r.val < 12
      · simp only [h, ↓reduceDIte]
      · simp only [h, ↓reduceDIte]
        have hback : shiftSiteD4 L hEven (shiftSiteD4 L hEven u r)
            ⟨r.val - 12, Nat.lt_trans (Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
              (by show r.val < 12 + 12; exact r.isLt)) (by decide)⟩ = u := by
          have hn : (⟨r.val - 12, Nat.lt_trans (Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
              (by show r.val < 12 + 12; exact r.isLt)) (by decide)⟩ : Fin 24) = negRootD4 r := by
            apply Fin.ext; unfold negRootD4; dsimp only
            have hge : 12 ≤ r.val := Nat.le_of_not_lt h
            have hsub : r.val - 12 + 12 = r.val := Nat.sub_add_cancel hge
            have hlt24 : r.val - 12 < 24 := by linarith [r.isLt]
            rw [show r.val + 12 = (r.val - 12) + 24 by linarith, Nat.add_mod_right, Nat.mod_eq_of_lt hlt24]
          rw [hn, shiftSiteD4_neg_cancel]
        rw [hback, Finset.pair_comm]
    have htri_card3 : ∀ (x : SiteD4 L) (t : Fin 96), (triEdgesD4 L hEven x t).card = 3 := by
      intro x t
      have hne_ab : ∀ t0 : Fin 96, (tri96 t0).1 ≠ (tri96 t0).2.1 := by decide
      have hcl := shiftSiteD4_tri_closes L hEven x t
      have hv01 : x ≠ shiftSiteD4 L hEven x (tri96 t).1 := (hsh_ne x _).symm
      have hv02 : x ≠ shiftSiteD4 L hEven x (tri96 t).2.1 := (hsh_ne x _).symm
      have hv12 : shiftSiteD4 L hEven x (tri96 t).1 ≠ shiftSiteD4 L hEven x (tri96 t).2.1 :=
        fun h => hne_ab t (hsh_inj x _ _ h)
      have hne_ac : edgeOfRootD4 L hEven x (tri96 t).1 ≠
          edgeOfRootD4 L hEven (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2 := by
        intro h
        have hp := (hpair_ep x (tri96 t).1).symm.trans
          ((congrArg (fun f : SiteD4 L × Fin 12 =>
            ({f.1, shiftSiteD4 L hEven f.1 ⟨f.2.val, Nat.lt_trans f.2.isLt (by decide)⟩} : Finset (SiteD4 L))) h).trans
            (hpair_ep (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2))
        rw [hcl] at hp
        have hm : x ∈ ({shiftSiteD4 L hEven x (tri96 t).1, shiftSiteD4 L hEven x (tri96 t).2.1} : Finset (SiteD4 L)) :=
          hp ▸ Finset.mem_insert_self _ _
        simp only [Finset.mem_insert, Finset.mem_singleton] at hm
        rcases hm with r | r <;> [exact hv01 r; exact hv02 r]
      have hne_ab_e : edgeOfRootD4 L hEven x (tri96 t).1 ≠ edgeOfRootD4 L hEven x (tri96 t).2.1 := by
        intro h
        have hp := (hpair_ep x (tri96 t).1).symm.trans
          ((congrArg (fun f : SiteD4 L × Fin 12 =>
            ({f.1, shiftSiteD4 L hEven f.1 ⟨f.2.val, Nat.lt_trans f.2.isLt (by decide)⟩} : Finset (SiteD4 L))) h).trans
            (hpair_ep x (tri96 t).2.1))
        have hm : shiftSiteD4 L hEven x (tri96 t).1 ∈ ({x, shiftSiteD4 L hEven x (tri96 t).2.1} : Finset (SiteD4 L)) :=
          hp ▸ Finset.mem_insert_of_mem (Finset.mem_singleton_self _)
        simp only [Finset.mem_insert, Finset.mem_singleton] at hm
        rcases hm with r | r <;> [exact hv01 r.symm; exact hv12 r]
      have hne_cb : edgeOfRootD4 L hEven (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2 ≠
          edgeOfRootD4 L hEven x (tri96 t).2.1 := by
        intro h
        have hp := (hpair_ep (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2).symm.trans
          ((congrArg (fun f : SiteD4 L × Fin 12 =>
            ({f.1, shiftSiteD4 L hEven f.1 ⟨f.2.val, Nat.lt_trans f.2.isLt (by decide)⟩} : Finset (SiteD4 L))) h).trans
            (hpair_ep x (tri96 t).2.1))
        rw [hcl] at hp
        have hm : shiftSiteD4 L hEven x (tri96 t).1 ∈ ({x, shiftSiteD4 L hEven x (tri96 t).2.1} : Finset (SiteD4 L)) :=
          hp ▸ Finset.mem_insert_self _ _
        simp only [Finset.mem_insert, Finset.mem_singleton] at hm
        rcases hm with r | r <;> [exact hv01 r.symm; exact hv12 r]
      unfold triEdgesD4
      cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr] at hne_ac hne_ab_e hne_cb ⊢
        simp [Finset.card_insert_of_notMem, hne_ac, hne_ab_e, hne_cb]
    let S_e := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true)
    let N_e := (nbrLinks16D4 L hEven e).toFinset
    have hN_card : N_e.card = 16 := by rw [List.toFinset_card_of_nodup hinc.2.2.1, hinc.2.1]
    have hdouble : 2 * S_e.card ≤ ∑ e' ∈ N_e, (S_e.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card := by
      calc 2 * S_e.card = ∑ _p ∈ S_e, 2 := by rw [Finset.sum_const, smul_eq_mul, mul_comm]
        _ ≤ ∑ p ∈ S_e, (N_e.filter (fun e' => edgeInTriD4 L hEven e' p.1 p.2 = true)).card := by
            refine Finset.sum_le_sum fun p hp => ?_
            have hpe : edgeInTriD4 L hEven e p.1 p.2 = true := (Finset.mem_filter.mp hp).2
            have hmem : e ∈ triEdgesD4 L hEven p.1 p.2 := of_decide_eq_true (by simpa [edgeInTriD4] using hpe)
            have hsub : (triEdgesD4 L hEven p.1 p.2).erase e ⊆
                N_e.filter (fun e' => edgeInTriD4 L hEven e' p.1 p.2 = true) := by
              intro e' he'
              have hne := (Finset.mem_erase.mp he').1
              have hpe' : edgeInTriD4 L hEven e' p.1 p.2 = true := decide_eq_true (Finset.mem_erase.mp he').2
              exact Finset.mem_filter.mpr ⟨List.mem_toFinset.mpr (hinc.2.2.2.2.2.1 p.1 p.2 e' hpe hpe' hne), hpe'⟩
            have hec : ((triEdgesD4 L hEven p.1 p.2).erase e).card = 2 := by
              rw [Finset.card_erase_of_mem hmem, htri_card3 p.1 p.2]
            rw [← hec]
            exact Finset.card_le_card hsub
        _ = ∑ e' ∈ N_e, (S_e.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card := by
            simp_rw [Finset.card_filter]; exact Finset.sum_comm
    have hupper : ∑ e' ∈ N_e, (S_e.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card ≤ 48 := by
      calc _ ≤ ∑ _e' ∈ N_e, 3 := Finset.sum_le_sum fun e' he' => by
            have hne : e' ≠ e := fun h => by subst h; exact hinc.2.2.2.1 (List.mem_toFinset.mp he')
            have heq_f : S_e.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true) =
                (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
                  edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true) := by
              ext p; simp [S_e]
            rw [heq_f]; exact hinc.2.2.2.2.2.2 e' hne
        _ = N_e.card * 3 := by rw [Finset.sum_const, smul_eq_mul]
        _ = 48 := by rw [hN_card]
    exact Nat.le_of_mul_le_mul_left (le_trans hdouble hupper) (by decide : 0 < 2)
  -- Two-sided sharp 12*beta Boltzmann ratio bound
  have hratio : ∀ u v : SUNGroup 3,
      Real.exp (-(12 * β)) ≤
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) /
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e v) ∧
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) /
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e v) ≤
        Real.exp (12 * β) := by
    intro u v
    have hlink_indep : ∀ (y : SiteD4 L) (k : Fin 24),
        edgeOfRootD4 L hEven y k ≠ e →
        linkDirD4 L hEven (updateLinkD4 L ω e u) y k = linkDirD4 L hEven (updateLinkD4 L ω e v) y k := by
      intro y k hne; unfold linkDirD4; unfold edgeOfRootD4 at hne
      by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hne ⊢
      · unfold updateLinkD4; simp [hne]
      · exact congrArg Inv.inv (by unfold updateLinkD4; simp [hne])
    have hdiff_eq : wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω e v) -
        wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω e u) =
        (1 / 3 : ℝ) * ∑ p ∈ (Finset.univ : Finset (SiteD4 L × Fin 96)).filter
          (fun p => edgeInTriD4 L hEven e p.1 p.2 = true),
          (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) p.1 p.2) -
           sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e v) p.1 p.2)) := by
      unfold wilsonBaseDefectD4
      rw [← mul_sub]; congr 1
      have htot :
          (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e v) x t))) -
          (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t))) =
          ∑ p : SiteD4 L × Fin 96,
            (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) p.1 p.2) -
             sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e v) p.1 p.2)) := by
        rw [← Finset.sum_sub_distrib, Fintype.sum_prod_type]
        refine Finset.sum_congr rfl fun x _ => ?_
        rw [← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun t _ => by ring
      rw [htot, Finset.sum_filter]
      refine Finset.sum_congr rfl fun p _ => ?_
      by_cases hin : edgeInTriD4 L hEven e p.1 p.2 = true
      · rw [ite_eq_left hin]
      · rw [ite_eq_right hin]
        have hnot : e ∉ triEdgesD4 L hEven p.1 p.2 :=
          of_decide_eq_false (by simpa [edgeInTriD4] using Bool.eq_false_iff.mpr hin)
        unfold triEdgesD4 at hnot
        have hsame : triHolonomyD4 L hEven (updateLinkD4 L ω e u) p.1 p.2 =
            triHolonomyD4 L hEven (updateLinkD4 L ω e v) p.1 p.2 := by
          unfold triHolonomyD4
          cases htr : tri96 p.2 with
          | mk a bc => cases bc with | mk b c =>
            simp only [htr, Finset.mem_insert, Finset.mem_singleton, not_or] at hnot ⊢
            rw [hlink_indep p.1 a (Ne.symm hnot.1),
                hlink_indep (shiftSiteD4 L hEven p.1 a) c (Ne.symm hnot.2.1),
                hlink_indep p.1 b (Ne.symm hnot.2.2)]
        rw [hsame, sub_self]
    have hdiff_abs : |wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω e v) -
        wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω e u)| ≤ 12 := by
      rw [hdiff_eq, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 3)]
      set S_e := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true)
      have hsb : |∑ p ∈ S_e, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) p.1 p.2) -
          sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e v) p.1 p.2))| ≤ 36 := by
        calc _ ≤ ∑ p ∈ S_e, |sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) p.1 p.2) -
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e v) p.1 p.2)| :=
                Finset.abs_sum_le_sum_abs _ _
          _ ≤ ∑ _p ∈ S_e, (3 / 2 : ℝ) := Finset.sum_le_sum fun p _ => hdiam _ _
          _ = (S_e.card : ℝ) * (3 / 2 : ℝ) := by simp
          _ ≤ 24 * (3 / 2 : ℝ) := mul_le_mul_of_nonneg_right (by exact_mod_cast hSe_card) (by norm_num)
          _ = 36 := by norm_num
      linarith
    have hbd_pair := abs_le.mp hdiff_abs
    have hratio_eq :
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) /
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e v) =
        Real.exp (β * (wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω e v) -
          wilsonBaseDefectD4 L hEven (sunChar 3) (updateLinkD4 L ω e u))) := by
      unfold wilsonBoltzmannWeightD4 wilsonActionD4
      rw [← Real.exp_sub]; congr 1; ring
    rw [hratio_eq]
    exact ⟨Real.exp_le_exp.mpr (by nlinarith [hbd_pair.1]),
           Real.exp_le_exp.mpr (by nlinarith [hbd_pair.2])⟩
  exact ⟨rfl, hZ_pos, hratio⟩

/-- 2. **Frozen-Environment Conditional Expectation Idempotence & All-`β ≥ 0` Holley–Stroock Variance Floor:**
       Directly on `condExpLinkD4 L hEven β e H`, proves active-link independence (only frozen
       neighbors determine `T_e H`), constant preservation, exact idempotence `T_e (T_e H) = T_e H`,
       and the sharp all-`β ≥ 0` Holley–Stroock single-link variance floor `exp(-12 * β) * Var_Haar ≤ Var_{γ_e}`. -/
theorem d4_frozen_env_cond_exp_idempotent_and_holley_stroock_variance_floor_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ) (hβ : 0 ≤ β)
    (e : SiteD4 L × Fin 12)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H)
    (ω : GaugeFieldD4 L (SUNGroup 3)) :
    (∫ ω' : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω'
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ u₁ u₂ : SUNGroup 3,
      condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₁) =
      condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₂)) ∧
    (∀ c : ℝ, condExpLinkD4 L hEven β e (fun _ => c) ω = c) ∧
    condExpLinkD4 L hEven β e (condExpLinkD4 L hEven β e H) ω =
      condExpLinkD4 L hEven β e H ω ∧
    Real.exp (-(12 * β)) *
        (∫ u : SUNGroup 3,
          (H (updateLinkD4 L ω e u) -
            (∫ v : SUNGroup 3, H (updateLinkD4 L ω e v)
              ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))))) ^ 2
          ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) ≤
      (∫ u : SUNGroup 3,
          (H (updateLinkD4 L ω e u) - condExpLinkD4 L hEven β e H ω) ^ 2 *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)
          ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) /
        (∫ u : SUNGroup 3,
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)
          ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h1 := d4_single_link_frozen_env_boltzmann_ratio_pos_all_beta_4d L hEven hL4 β hβ e ω
  have hZ_pos : 0 < ∫ u : SUNGroup 3,
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG := h1.2.1
  have hZ_ne : (∫ u : SUNGroup 3,
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) ≠ 0 := ne_of_gt hZ_pos
  have hup_idem : ∀ u v : SUNGroup 3,
      updateLinkD4 L (updateLinkD4 L ω e u) e v = updateLinkD4 L ω e v := by
    intro u v; funext e'; unfold updateLinkD4; by_cases h : e' = e <;> simp [h]
  have hindep : ∀ u₁ u₂ : SUNGroup 3,
      condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₁) =
      condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u₂) := by
    intro u₁ u₂; unfold condExpLinkD4; simp_rw [hup_idem]
  have hconst : ∀ c : ℝ, condExpLinkD4 L hEven β e (fun _ => c) ω = c := by
    intro c; unfold condExpLinkD4
    change (∫ u : SUNGroup 3, c * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) /
      (∫ u : SUNGroup 3, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) = c
    rw [integral_const_mul, mul_div_cancel_right₀ c hZ_ne]
  have hidem : condExpLinkD4 L hEven β e (condExpLinkD4 L hEven β e H) ω =
      condExpLinkD4 L hEven β e H ω := by
    have hval : ∀ u : SUNGroup 3,
        condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u) = condExpLinkD4 L hEven β e H ω := by
      intro u; unfold condExpLinkD4; simp_rw [hup_idem]
    unfold condExpLinkD4
    change (∫ u : SUNGroup 3,
        condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) /
      (∫ u : SUNGroup 3, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) =
      condExpLinkD4 L hEven β e H ω
    have hcongr : (∫ u : SUNGroup 3,
        condExpLinkD4 L hEven β e H (updateLinkD4 L ω e u) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) =
      (∫ u : SUNGroup 3,
        condExpLinkD4 L hEven β e H ω *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) :=
      integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hval u])
    rw [hcongr, integral_const_mul, mul_div_cancel_right₀ _ hZ_ne]
  -- Continuity of u ↦ H(ω_{e←u}) and u ↦ W(ω_{e←u})
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hupd_c : Continuous (fun u : SUNGroup 3 => updateLinkD4 L ω e u) := by
    refine continuous_pi fun e' => ?_
    unfold updateLinkD4
    by_cases h : e' = e
    · simp only [h, ite_true]; exact continuous_id
    · simp only [h, ite_false]; exact continuous_const
  have hlink_c : ∀ (y : SiteD4 L) (k : Fin 24),
      Continuous (fun u : SUNGroup 3 => linkDirD4 L hEven (updateLinkD4 L ω e u) y k) := by
    intro y k; unfold linkDirD4
    by_cases h : k.val < 12
    · simp only [h, ↓reduceDIte]
      exact (continuous_apply (y, (⟨k.val, h⟩ : Fin 12))).comp hupd_c
    · simp only [h, ↓reduceDIte]
      exact ((continuous_apply (shiftSiteD4 L hEven y k,
        (⟨k.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h)
          (by show k.val < 12 + 12; exact k.isLt)⟩ : Fin 12))).comp hupd_c).inv
  have hW_c : Continuous (fun u : SUNGroup 3 =>
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)) := by
    unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4
    refine Real.continuous_exp.comp ((continuous_const.mul (continuous_const.mul ?_)).neg)
    refine continuous_finsetSum Finset.univ fun x _ => continuous_finsetSum Finset.univ fun t _ => ?_
    refine continuous_const.sub (h265.1.comp ?_)
    unfold triHolonomyD4
    exact ((hlink_c x (tri96 t).1).mul
      (hlink_c (shiftSiteD4 L hEven x (tri96 t).1) (tri96 t).2.2)).mul
      (hlink_c x (tri96 t).2.1).inv
  have hh_c : Continuous (fun u : SUNGroup 3 => H (updateLinkD4 L ω e u)) := hH.comp hupd_c
  set h : SUNGroup 3 → ℝ := fun u => H (updateLinkD4 L ω e u)
  set w : SUNGroup 3 → ℝ := fun u => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)
  set Z : ℝ := ∫ u : SUNGroup 3, w u ∂μG
  set m_nu : ℝ := condExpLinkD4 L hEven β e H ω
  set m_mu : ℝ := ∫ u : SUNGroup 3, h u ∂μG
  have hW_int : Integrable w μG := hW_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_int : Integrable h μG := hh_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  -- Pointwise normalized density lower bound: exp(-12 * β) ≤ w u / Z
  have hdens_lb : ∀ u : SUNGroup 3, Real.exp (-(12 * β)) ≤ w u / Z := by
    intro u
    rw [le_div_iff₀ hZ_pos]
    have hpt : ∀ v : SUNGroup 3, Real.exp (-(12 * β)) * w v ≤ w u := by
      intro v
      have hrv := (h1.2.2 u v).1
      have hwv_pos : 0 < w v := Real.exp_pos _
      exact (le_div_iff₀ hwv_pos).mp hrv
    have hle := integral_mono (hW_int.const_mul (Real.exp (-(12 * β)))) (integrable_const (w u)) hpt
    rw [integral_const_mul] at hle
    simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
    exact hle
  -- Bias-variance identity under Haar probability measure: ∫ (h - m_mu)^2 ≤ ∫ (h - m_nu)^2
  have hvar_min : (∫ u : SUNGroup 3, (h u - m_mu) ^ 2 ∂μG) ≤ (∫ u : SUNGroup 3, (h u - m_nu) ^ 2 ∂μG) := by
    have hI1 : Integrable (fun u : SUNGroup 3 => (h u - m_mu) ^ 2) μG :=
      ((hh_c.sub continuous_const).pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hI2 : Integrable (fun u : SUNGroup 3 => 2 * (m_mu - m_nu) * (h u - m_mu)) μG :=
      (continuous_const.mul (hh_c.sub continuous_const)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hI12 : Integrable (fun u : SUNGroup 3 =>
        (h u - m_mu) ^ 2 + 2 * (m_mu - m_nu) * (h u - m_mu)) μG := hI1.add hI2
    have hcross0 : ∫ u : SUNGroup 3, 2 * (m_mu - m_nu) * (h u - m_mu) ∂μG = 0 := by
      rw [integral_const_mul, integral_sub h_int (integrable_const m_mu)]
      simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul]
      change 2 * (m_mu - m_nu) * (m_mu - m_mu) = 0
      ring
    have hexp_eq : ∫ u : SUNGroup 3, (h u - m_nu) ^ 2 ∂μG =
        (∫ u : SUNGroup 3, (h u - m_mu) ^ 2 ∂μG) + (m_mu - m_nu) ^ 2 := by
      have hcon : (∫ u : SUNGroup 3, (h u - m_nu) ^ 2 ∂μG) =
          ∫ u : SUNGroup 3, ((h u - m_mu) ^ 2 + 2 * (m_mu - m_nu) * (h u - m_mu)) + (m_mu - m_nu) ^ 2 ∂μG :=
        integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
      rw [hcon, integral_add hI12 (integrable_const _), integral_add hI1 hI2, hcross0, add_zero]
      simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul]
    linarith [sq_nonneg (m_mu - m_nu), hexp_eq]
  -- Combine pointwise density bound and bias-variance minimization
  have hhs : Real.exp (-(12 * β)) * (∫ u : SUNGroup 3, (h u - m_mu) ^ 2 ∂μG) ≤
      (∫ u : SUNGroup 3, (h u - m_nu) ^ 2 * w u ∂μG) / Z := by
    have hI_sq : Integrable (fun u : SUNGroup 3 => (h u - m_nu) ^ 2) μG :=
      ((hh_c.sub continuous_const).pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hI_ws : Integrable (fun u : SUNGroup 3 => (h u - m_nu) ^ 2 * (w u / Z)) μG :=
      (((hh_c.sub continuous_const).pow 2).mul (hW_c.div_const Z)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hstep1 : Real.exp (-(12 * β)) * (∫ u : SUNGroup 3, (h u - m_mu) ^ 2 ∂μG) ≤
        Real.exp (-(12 * β)) * (∫ u : SUNGroup 3, (h u - m_nu) ^ 2 ∂μG) :=
      mul_le_mul_of_nonneg_left hvar_min (le_of_lt (Real.exp_pos _))
    have hstep2 : Real.exp (-(12 * β)) * (∫ u : SUNGroup 3, (h u - m_nu) ^ 2 ∂μG) ≤
        ∫ u : SUNGroup 3, (h u - m_nu) ^ 2 * (w u / Z) ∂μG := by
      rw [← integral_const_mul]
      refine integral_mono (hI_sq.const_mul _) hI_ws fun u => ?_
      have := mul_le_mul_of_nonneg_left (hdens_lb u) (sq_nonneg (h u - m_nu))
      linarith
    have hstep3 : ∫ u : SUNGroup 3, (h u - m_nu) ^ 2 * (w u / Z) ∂μG =
        (∫ u : SUNGroup 3, (h u - m_nu) ^ 2 * w u ∂μG) / Z := by
      rw [← integral_div]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
    exact le_trans hstep1 (hstep3 ▸ hstep2)
  exact ⟨rfl, hindep, hconst, hidem, hhs⟩

/-- 3. **Continuous-Time Asynchronous Single-Unit Freeze: Simultaneous `≥ 2`-Unit Splash Vanishes:**
       In continuous internal time `T ≥ 0` partitioned into `K ≥ 1` instants `dt = T / K` across
       `M ≥ 0` units, simultaneous `≥ 2`-unit splash probability is bounded by `(M * dt)² / 2`,
       so both cumulative Poisson splash and cumulative pairwise Lie–Trotter freeze-commutator
       error vanish as `O(T² / K) → 0` when `K → ∞`. -/
theorem d4_continuous_time_asynchronous_single_unit_splash_vanishes_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β M T C_comm : ℝ)
    (hM : 0 ≤ M) (hT : 0 ≤ T) (hC : 0 ≤ C_comm) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ dt : ℝ, 0 ≤ dt →
      0 ≤ 1 - Real.exp (-(M * dt)) - (M * dt) * Real.exp (-(M * dt)) ∧
      1 - Real.exp (-(M * dt)) - (M * dt) * Real.exp (-(M * dt)) ≤ (M * dt) ^ 2 / 2) ∧
    (∀ K : ℕ, 1 ≤ K →
      (K : ℝ) * (1 - Real.exp (-(M * (T / (K : ℝ)))) -
          (M * (T / (K : ℝ))) * Real.exp (-(M * (T / (K : ℝ))))) ≤
        M ^ 2 * T ^ 2 / (2 * (K : ℝ)) ∧
      (K : ℝ) * (C_comm * (T / (K : ℝ)) ^ 2) = C_comm * T ^ 2 / (K : ℝ)) ∧
    (∀ ε : ℝ, 0 < ε → ∀ K : ℕ, 1 ≤ K →
      M ^ 2 * T ^ 2 / (2 * ε) < (K : ℝ) →
      C_comm * T ^ 2 / ε < (K : ℝ) →
      (K : ℝ) * (1 - Real.exp (-(M * (T / (K : ℝ)))) -
          (M * (T / (K : ℝ))) * Real.exp (-(M * (T / (K : ℝ))))) < ε ∧
      (K : ℝ) * (C_comm * (T / (K : ℝ)) ^ 2) < ε) := by
  have _ := hC
  have hpois : ∀ x : ℝ, 0 ≤ x →
      0 ≤ 1 - Real.exp (-x) - x * Real.exp (-x) ∧
      1 - Real.exp (-x) - x * Real.exp (-x) ≤ x ^ 2 / 2 := by
    intro x hx
    have hlb : 0 ≤ 1 - Real.exp (-x) - x * Real.exp (-x) := by
      have h1 : x + 1 ≤ Real.exp x := Real.add_one_le_exp x
      have hmul : (x + 1) * Real.exp (-x) ≤ Real.exp x * Real.exp (-x) :=
        mul_le_mul_of_nonneg_right h1 (le_of_lt (Real.exp_pos (-x)))
      rw [← Real.exp_add, add_neg_cancel, Real.exp_zero] at hmul
      linarith
    have hub : 1 - Real.exp (-x) - x * Real.exp (-x) ≤ x ^ 2 / 2 := by
      let g : ℝ → ℝ := fun t => t ^ 2 / 2 - 1 + (1 + t) * Real.exp (-t)
      have hmono : MonotoneOn g (Set.Ici 0) := by
        refine monotoneOn_of_deriv_nonneg (convex_Ici 0) ?_ ?_ ?_
        · fun_prop
        · fun_prop
        · intro t ht
          have htnn : 0 ≤ t := le_of_lt (by simpa [interior_Ici] using ht)
          have hd1 : HasDerivAt (fun s : ℝ => s ^ 2 / 2 - 1) t t := by
            have := ((hasDerivAt_pow 2 t).div_const 2).sub_const 1
            exact this.congr_deriv (by ring)
          have hd2 : HasDerivAt (fun s : ℝ => 1 + s) 1 t :=
            (hasDerivAt_id t).const_add 1
          have hd3 : HasDerivAt (fun s : ℝ => Real.exp (-s)) (-Real.exp (-t)) t := by
            have := (Real.hasDerivAt_exp (-t)).comp t (hasDerivAt_neg t)
            exact this.congr_deriv (by ring)
          have hd : HasDerivAt g (t * (1 - Real.exp (-t))) t :=
            (hd1.add (hd2.mul hd3)).congr_deriv (by ring)
          rw [hd.deriv]
          have hexp_le1 : Real.exp (-t) ≤ 1 := by
            rw [← Real.exp_zero]
            exact Real.exp_le_exp.mpr (by linarith)
          exact mul_nonneg htnn (by linarith)
      have hg0 : g 0 ≤ g x := hmono (le_refl (0 : ℝ)) hx hx
      have h0 : g 0 = 0 := by simp [g]
      rw [h0] at hg0
      dsimp only [g] at hg0
      linarith
    exact ⟨hlb, hub⟩
  have hdt_bd : ∀ dt : ℝ, 0 ≤ dt →
      0 ≤ 1 - Real.exp (-(M * dt)) - (M * dt) * Real.exp (-(M * dt)) ∧
      1 - Real.exp (-(M * dt)) - (M * dt) * Real.exp (-(M * dt)) ≤ (M * dt) ^ 2 / 2 :=
    fun dt hdt => hpois (M * dt) (mul_nonneg hM hdt)
  have hcum : ∀ K : ℕ, 1 ≤ K →
      (K : ℝ) * (1 - Real.exp (-(M * (T / (K : ℝ)))) -
          (M * (T / (K : ℝ))) * Real.exp (-(M * (T / (K : ℝ))))) ≤
        M ^ 2 * T ^ 2 / (2 * (K : ℝ)) ∧
      (K : ℝ) * (C_comm * (T / (K : ℝ)) ^ 2) = C_comm * T ^ 2 / (K : ℝ) := by
    intro K hK
    have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (Nat.lt_of_lt_of_le Nat.zero_lt_one hK)
    have hKne : (K : ℝ) ≠ 0 := ne_of_gt hKpos
    have hstep := (hdt_bd (T / (K : ℝ)) (div_nonneg hT (le_of_lt hKpos))).2
    have hmul := mul_le_mul_of_nonneg_left hstep (le_of_lt hKpos)
    have halg1 : (K : ℝ) * ((M * (T / (K : ℝ))) ^ 2 / 2) = M ^ 2 * T ^ 2 / (2 * (K : ℝ)) := by
      have : (T / (K : ℝ)) ^ 2 = T ^ 2 / (K : ℝ) ^ 2 := div_pow T (K : ℝ) 2
      rw [mul_pow, this]
      calc (K : ℝ) * (M ^ 2 * (T ^ 2 / (K : ℝ) ^ 2) / 2)
          = (K : ℝ) * (M ^ 2 * T ^ 2 / (2 * (K : ℝ) ^ 2)) := by ring
        _ = (M ^ 2 * T ^ 2) * ((K : ℝ) / (2 * (K : ℝ) * (K : ℝ))) := by ring
        _ = (M ^ 2 * T ^ 2) * (1 / (2 * (K : ℝ))) := by
            congr 1; rw [show 2 * (K : ℝ) * (K : ℝ) = (K : ℝ) * (2 * (K : ℝ)) by ring,
              div_mul_eq_div_div, div_self hKne]
        _ = M ^ 2 * T ^ 2 / (2 * (K : ℝ)) := by ring
    have halg2 : (K : ℝ) * (C_comm * (T / (K : ℝ)) ^ 2) = C_comm * T ^ 2 / (K : ℝ) := by
      rw [div_pow]
      calc (K : ℝ) * (C_comm * (T ^ 2 / (K : ℝ) ^ 2))
          = C_comm * T ^ 2 * ((K : ℝ) / ((K : ℝ) * (K : ℝ))) := by ring
        _ = C_comm * T ^ 2 * (1 / (K : ℝ)) := by
            congr 1; rw [div_mul_eq_div_div, div_self hKne]
        _ = C_comm * T ^ 2 / (K : ℝ) := by ring
    exact ⟨halg1 ▸ hmul, halg2⟩
  have hvan : ∀ ε : ℝ, 0 < ε → ∀ K : ℕ, 1 ≤ K →
      M ^ 2 * T ^ 2 / (2 * ε) < (K : ℝ) →
      C_comm * T ^ 2 / ε < (K : ℝ) →
      (K : ℝ) * (1 - Real.exp (-(M * (T / (K : ℝ)))) -
          (M * (T / (K : ℝ))) * Real.exp (-(M * (T / (K : ℝ))))) < ε ∧
      (K : ℝ) * (C_comm * (T / (K : ℝ)) ^ 2) < ε := by
    intro ε hε K hK hK1 hK2
    have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (Nat.lt_of_lt_of_le Nat.zero_lt_one hK)
    have hc := hcum K hK
    have hb1 : M ^ 2 * T ^ 2 / (2 * (K : ℝ)) < ε := by
      have hm := (div_lt_iff₀ (by linarith : (0 : ℝ) < 2 * ε)).mp hK1
      exact (div_lt_iff₀ (by linarith : (0 : ℝ) < 2 * (K : ℝ))).mpr (by linarith)
    have hb2 : C_comm * T ^ 2 / (K : ℝ) < ε := by
      have hm := (div_lt_iff₀ hε).mp hK2
      exact (div_lt_iff₀ hKpos).mpr (by linarith)
    exact ⟨lt_of_le_of_lt hc.1 hb1, hc.2 ▸ hb2⟩
  exact ⟨rfl, hdt_bd, hcum, hvan⟩

/-- 4. **Single-Link Dirichlet Form Positivity & Continuous-Time Freeze Semigroup Decay Reduction:**
       Proves nonnegativity of every single-link conditional Dirichlet term `E_μ[Var_{γ_e}(F)]`
       directly on `wilsonBoltzmannWeightD4` / `condExpLinkD4`, plus the exact discrete-to-continuous
       exponential variance decay envelope `V K ≤ V 0 * exp(-2 * γ₀ * τ)` under asynchronous
       single-unit contraction, isolating uniform-in-`L` control of `γ₀(β) > 0` across
       `β ∈ [113/500, β_max]` (sequential relay / echo memory) as strictly OPEN under Tier 2. -/
theorem d4_continuous_time_dirichlet_freeze_semigroup_decay_reduction_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β)
    (e : SiteD4 L × Fin 12) (F : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (γ₀ τ : ℝ) (hγ : 0 ≤ γ₀) (hτ : 0 ≤ τ) (K : ℕ) (hK : 1 ≤ K)
    (hstep_small : 2 * γ₀ * τ ≤ (K : ℝ))
    (V : ℕ → ℝ) (hV0 : 0 ≤ V 0)
    (hdec : ∀ j : ℕ, j < K → V (j + 1) ≤ (1 - 2 * γ₀ * (τ / (K : ℝ))) * V j) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 ≤ (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        (F ω - condExpLinkD4 L hEven β e F ω) ^ 2 *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) /
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    V K ≤ V 0 * Real.exp (-(2 * γ₀ * τ)) := by
  have _ := hγ
  have _ := hτ
  have hZ_pos : 0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β :=
    (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  -- Nonnegativity of single-link Dirichlet term E_μ[(F - T_e F)^2]
  have hdir_nn : 0 ≤ (∫ ω : GaugeFieldD4 L (SUNGroup 3),
      (F ω - condExpLinkD4 L hEven β e F ω) ^ 2 *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
      ∂(wilsonHaarD4 L (SUNGroup 3))) /
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β :=
    div_nonneg (integral_nonneg fun ω => mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _)))
      (le_of_lt hZ_pos)
  -- Discrete-to-continuous Gronwall decay envelope
  have hKpos : (0 : ℝ) < (K : ℝ) := Nat.cast_pos.mpr (Nat.lt_of_lt_of_le Nat.zero_lt_one hK)
  have hKne : (K : ℝ) ≠ 0 := ne_of_gt hKpos
  set r : ℝ := 1 - 2 * γ₀ * (τ / (K : ℝ))
  have hr_nn : 0 ≤ r := by
    have : 2 * γ₀ * (τ / (K : ℝ)) ≤ 1 := by
      have hmul : 2 * γ₀ * τ / (K : ℝ) ≤ 1 := (div_le_one hKpos).mpr hstep_small
      rw [mul_div_assoc] at hmul
      exact hmul
    dsimp only [r]; linarith
  have hiter : ∀ n : ℕ, n ≤ K → V n ≤ r ^ n * V 0 := by
    intro n
    induction n with
    | zero => intro _; simp
    | succ m ih =>
      intro hm
      have hm_lt : m < K := Nat.lt_of_succ_le hm
      calc V (m + 1) ≤ r * V m := hdec m hm_lt
        _ ≤ r * (r ^ m * V 0) := mul_le_mul_of_nonneg_left (ih (Nat.le_of_lt hm_lt)) hr_nn
        _ = r ^ (m + 1) * V 0 := by rw [pow_succ]; ring
  have hpow_le : r ^ K ≤ Real.exp (-(2 * γ₀ * τ)) := by
    have hr_exp : r ≤ Real.exp (-(2 * γ₀ * (τ / (K : ℝ)))) := by
      have := Real.add_one_le_exp (-(2 * γ₀ * (τ / (K : ℝ))))
      dsimp only [r]; linarith
    have hp := pow_le_pow_left₀ hr_nn hr_exp K
    have heq : (Real.exp (-(2 * γ₀ * (τ / (K : ℝ))))) ^ K = Real.exp (-(2 * γ₀ * τ)) := by
      rw [← Real.exp_nat_mul]; congr 1
      calc (K : ℝ) * -(2 * γ₀ * (τ / (K : ℝ)))
          = -(2 * γ₀ * τ * ((K : ℝ) / (K : ℝ))) := by ring
        _ = -(2 * γ₀ * τ * 1) := by rw [div_self hKne]
        _ = -(2 * γ₀ * τ) := by ring
    exact heq ▸ hp
  have hdecay : V K ≤ V 0 * Real.exp (-(2 * γ₀ * τ)) := by
    calc V K ≤ r ^ K * V 0 := hiter K (le_refl K)
      _ ≤ Real.exp (-(2 * γ₀ * τ)) * V 0 := mul_le_mul_of_nonneg_right hpow_le hV0
      _ = V 0 * Real.exp (-(2 * γ₀ * τ)) := by ring
  exact ⟨rfl, hdir_nn, hdecay⟩

/-- 5. **Milestone F182 Capstone (Continuous-Time Single-Link Freeze, All-`β` Holley–Stroock
       Variance Floor & Simultaneous Splash Decay):**
       Bundles Theorems 1–4 directly on `wilsonBoltzmannWeightD4`, `wilsonPartitionD4`,
       `wilsonHaarD4 L (SUNGroup 3)`, and `condExpLinkD4`, while keeping
       `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true, b2 = false, b3 = false`;
       uniform-in-`L` sequential relay / echo memory across `[113/500, β_max]` remains strictly OPEN
       under Tier 2). -/
theorem milestone_f182_d4_continuous_time_single_link_freeze_capstone_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ) (hβ : 0 ≤ β)
    (e : SiteD4 L × Fin 12)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H)
    (ω : GaugeFieldD4 L (SUNGroup 3))
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < (∫ u : SUNGroup 3,
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)
        ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) ∧
    (∀ u v : SUNGroup 3,
      Real.exp (-(12 * β)) ≤
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) /
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e v)) ∧
    condExpLinkD4 L hEven β e (condExpLinkD4 L hEven β e H) ω =
      condExpLinkD4 L hEven β e H ω ∧
    (∀ M dt : ℝ, 0 ≤ M → 0 ≤ dt →
      1 - Real.exp (-(M * dt)) - (M * dt) * Real.exp (-(M * dt)) ≤ (M * dt) ^ 2 / 2) ∧
    (∀ (γ₀ τ : ℝ) (K : ℕ) (V : ℕ → ℝ),
      0 ≤ γ₀ → 0 ≤ τ → 1 ≤ K → 2 * γ₀ * τ ≤ (K : ℝ) → 0 ≤ V 0 →
      (∀ j : ℕ, j < K → V (j + 1) ≤ (1 - 2 * γ₀ * (τ / (K : ℝ))) * V j) →
      V K ≤ V 0 * Real.exp (-(2 * γ₀ * τ))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := d4_single_link_frozen_env_boltzmann_ratio_pos_all_beta_4d L hEven hL4 β hβ e ω
  have h2 := d4_frozen_env_cond_exp_idempotent_and_holley_stroock_variance_floor_4d L hEven hL4 β hβ e H hH ω
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have h3 : ∀ M dt : ℝ, 0 ≤ M → 0 ≤ dt →
      1 - Real.exp (-(M * dt)) - (M * dt) * Real.exp (-(M * dt)) ≤ (M * dt) ^ 2 / 2 :=
    fun M dt hM hdt => ((d4_continuous_time_asynchronous_single_unit_splash_vanishes_4d
      L hEven β M 0 0 hM (le_refl 0) (le_refl 0)).2.1 dt hdt).2
  have h4 : ∀ (γ₀ τ : ℝ) (K : ℕ) (V : ℕ → ℝ),
      0 ≤ γ₀ → 0 ≤ τ → 1 ≤ K → 2 * γ₀ * τ ≤ (K : ℝ) → 0 ≤ V 0 →
      (∀ j : ℕ, j < K → V (j + 1) ≤ (1 - 2 * γ₀ * (τ / (K : ℝ))) * V j) →
      V K ≤ V 0 * Real.exp (-(2 * γ₀ * τ)) :=
    fun γ₀ τ K V hγ hτ hK hsm hV0 hdec =>
      (d4_continuous_time_dirichlet_freeze_semigroup_decay_reduction_4d
        L hEven β hβ e H γ₀ τ hγ hτ K hK hsm V hV0 hdec).2.2
  exact ⟨hZ, h1.2.1, fun u v => (h1.2.2 u v).1, h2.2.2.2.1, h3, h4, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF182D4ContinuousTimeSingleLinkFreezeAndSplashDecayBridge
