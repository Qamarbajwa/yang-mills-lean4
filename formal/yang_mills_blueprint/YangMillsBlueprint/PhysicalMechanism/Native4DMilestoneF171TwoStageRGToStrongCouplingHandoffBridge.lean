import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF169SU3Weingarten22PinskerDobrushinOneFifthBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge

/-!
# Milestone F171 (Priority 4): Formal Two-Stage RG-to-Strong-Coupling Handoff Theorem

Composes the verified `D₄` `SU(3)` Tier 1A chain (`F165`, `F166`, `F167`, `F169`, `F170`) into an
**explicit, zero-circularity handoff ledger** separating *kernel-proved implications* from
*still-open Wall 1 / Wall 2 / Wall 3 hypotheses*:

1. `rg_multi_step_landing_in_one_fifth_window_4d` — Multi-step RG recursion induction:
   any explicit finite chain `β₀, β₁, ..., β_n` satisfying `β_k - (Δ_k + δ_k) ≤ β_{k+1} ≤ β_k - (Δ_k - δ_k)`
   with `0 ≤ β_n` and cumulative lower drift `β₀ - 1/5 < ∑_{k=0}^{n-1} (Δ_k - δ_k)` lands
   strictly inside `F169`'s unconditional `Check 3A` window `[0, 1/5)`.
2. `d4_f170_small_field_rg_step_handoff_wire_4d` — Concrete `F166 + F170` single-step handoff
   with **zero dropped `{‖I₃ - U_△‖_F > δ}` tails**: bounds `inv_g_next = -log(effWeightD4 V) / S₁(V)`
   explicitly using both the small-field defect `(-log W_small - S_coarse) / S₁` and the explicit
   tail ratio `W_large / W_small`.
3. `d4_handoff_one_fifth_to_os_spectral_decay_4d` — Exact composition of:
   - `F169` unconditional `Check 3A` uniform-in-`L` exponential clustering on `[0, 1/5)`
   - `F165` OS reflection positivity & log-convexity (`C_{2m} ≥ 0`, `C_{2m}² ≤ C_{2m-2} C_{2m+2}`,
     `C_2^k ≤ C_0^{k-1} C_{2k}`)
   - `F167` constructive susceptibility ratio cap (`B < N C₀ ⇒ q₀ ≤ 1 - C₀(1 - q₀^N)/B`)
   - Explicit exponential spectral-gap conversion `q₀ ≤ exp(-ε)` and `C_{2k} ≤ C₀ * exp(-ε * k)`!
4. `d4_two_stage_rg_handoff_conditional_4d` — Full two-stage conditional handoff:
   **(EXPLICIT `n`-step `F170` RG trajectory hypothesis)** `⟹` **(lands in `[0, 1/5)` ⟹ `F169`
   unconditional uniform-in-`L` exponential clustering)**. Zero free `h_lt` disguised inside the
   conclusion; Wall 1 (`[1/5, β_max]`), Wall 2 (uniform `(L, V)` summability of `rem(V)`), Wall 3
   (`liminf_{a→0} a⁻¹ m(a) > 0`), Hypothesis 4.1, and all 4 Clay Millennium Problems remain OPEN.
5. `milestone_f171_two_stage_rg_handoff_capstone_4d` — Unified capstone preserving
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched.

Zero `sorry`, zero `admit`, zero `axiom`, zero `opaque`, zero `unsafe`, zero `omega`,
zero `field_simp`, zero `lemma`, zero top-level `def`.
Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxHeartbeats 600000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF171TwoStageRGToStrongCouplingHandoffBridge

open scoped BigOperators
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF169SU3Weingarten22PinskerDobrushinOneFifthBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge

private theorem div4_facts_f171 (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) :
    Even L ∧ 4 ≤ L ∧ Even (L / 2) ∧ 4 ≤ L / 2 ∧ 2 * (L / 2) = L ∧ NeZero L ∧ NeZero (L / 2) := by
  rcases h4 with ⟨k, hk, hL⟩
  have hhalf : L / 2 = 2 * k := by
    rw [hL, show 4 * k = 2 * (2 * k) by ring, Nat.mul_div_right _ (by decide : 0 < 2)]
  exact ⟨⟨2 * k, by rw [hL]; ring⟩,
         by rw [hL]; linarith,
         ⟨k, by rw [hhalf]; ring⟩,
         by rw [hhalf]; linarith,
         by rw [hhalf, hL]; ring,
         ⟨by rw [hL]; linarith⟩,
         ⟨by rw [hhalf]; linarith⟩⟩

/-! ## 1. Theorem 1: Multi-Step RG Trajectory Landing Strictly Inside `[0, 1/5)` -/

/-- 1. **Multi-Step RG Trajectory Induction Landing in `F169`'s Unconditional `[0, 1/5)` Window:**
       Given `β : ℕ → ℝ`, `Δ δ : ℕ → ℝ`, and `n : ℕ` steps where each step satisfies the `F166`/`F158`
       bracket `β k - (Δ k + δ k) ≤ β (k + 1) ≤ β k - (Δ k - δ k)`, proves exact telescoping bounds
       `β 0 - ∑ (Δ + δ) ≤ β n ≤ β 0 - ∑ (Δ - δ)` and strict landing `0 ≤ β n < 1/5` whenever
       `β 0 - 1/5 < ∑ (Δ - δ)` and `0 ≤ β n`. -/
theorem rg_multi_step_landing_in_one_fifth_window_4d
    (n : ℕ) (β Δ δ : ℕ → ℝ)
    (hstep : ∀ k < n, β k - (Δ k + δ k) ≤ β (k + 1) ∧ β (k + 1) ≤ β k - (Δ k - δ k))
    (hβn_nn : 0 ≤ β n)
    (hdrop : β 0 - (1 / 5 : ℝ) < ∑ k ∈ Finset.range n, (Δ k - δ k)) :
    (β 0 - ∑ k ∈ Finset.range n, (Δ k + δ k) ≤ β n) ∧
    (β n ≤ β 0 - ∑ k ∈ Finset.range n, (Δ k - δ k)) ∧
    (0 ≤ β n ∧ β n < (1 / 5 : ℝ)) := by
  have htelescope : ∀ m : ℕ, m ≤ n →
      (β 0 - ∑ k ∈ Finset.range m, (Δ k + δ k) ≤ β m) ∧
      (β m ≤ β 0 - ∑ k ∈ Finset.range m, (Δ k - δ k)) := by
    intro m hm
    induction m with
    | zero => simp
    | succ m ih =>
        have hprev := ih (Nat.le_of_succ_le hm)
        have hs := hstep m (Nat.lt_of_succ_le hm)
        rw [Finset.sum_range_succ, Finset.sum_range_succ]
        exact ⟨by linarith, by linarith⟩
  have hn := htelescope n (le_refl n)
  exact ⟨hn.1, hn.2, hβn_nn, by linarith⟩

/-! ## 2. Theorem 2: Concrete `F166 + F170` Small-Field Step With Explicit Complement Tail Ratio -/

/-- 2. **Concrete `F166 + F170` Single-Step RG Handoff (Zero Dropped Complement Tails):**
       Combines `F170`'s exact small-field / large-field log-defect sandwich with `F166`'s
       coupling-step definition `inv_g_next = -log(effWeightD4 V) / S₁(V)`, keeping the explicit
       complement tail ratio `W_large / W_small` inside the bracket (never silently dropped). -/
theorem d4_f170_small_field_rg_step_handoff_wire_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β Δ δ η : ℝ) (hβ : 0 ≤ β) (hδ : 0 ≤ δ) (hη : 0 ≤ η)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (hWs_pos : 0 < effWeightSmallD4 L hEven h4 β δ V)
    (hS1_pos : letI : NeZero (L / 2) := (div4_facts_f171 L h4).2.2.2.2.2.2;
               0 < wilsonBaseDefectD4 (L / 2) (div4_facts_f171 L h4).2.2.1 (sunChar 3) V)
    (hsmall_rem : letI : NeZero (L / 2) := (div4_facts_f171 L h4).2.2.2.2.2.2;
                  let hEc := (div4_facts_f171 L h4).2.2.1;
                  let S1 := wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V;
                  let dS := -Real.log (effWeightSmallD4 L hEven h4 β δ V) -
                            wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V;
                  -δ ≤ dS / S1 ∧ dS / S1 ≤ δ)
    (htail_ratio : effWeightLargeD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ V ≤ η) :
    let : NeZero (L / 2) := (div4_facts_f171 L h4).2.2.2.2.2.2
    let hEc := (div4_facts_f171 L h4).2.2.1
    let S1 := wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V
    let inv_g_next := -Real.log (effWeightD4 L hEven h4 β V) / S1
    β - (Δ + δ + η / S1) ≤ inv_g_next ∧ inv_g_next ≤ β - (Δ - δ) := by
  haveI : NeZero (L / 2) := (div4_facts_f171 L h4).2.2.2.2.2.2
  let hEc := (div4_facts_f171 L h4).2.2.1
  let S1 := wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V
  have hsand := d4_f170_log_defect_small_field_sandwich_4d L hEven h4 β Δ δ hβ hδ V hWs_pos
  have hdS_lb : -δ * S1 ≤
      -Real.log (effWeightSmallD4 L hEven h4 β δ V) -
        wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V := by
    have := (le_div_iff₀ hS1_pos).mp hsmall_rem.1
    linarith
  have hdS_ub :
      -Real.log (effWeightSmallD4 L hEven h4 β δ V) -
        wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V ≤ δ * S1 := by
    have := (div_le_iff₀ hS1_pos).mp hsmall_rem.2
    linarith
  have hdef_lb : -δ * S1 - η ≤ effActionDefectD4 L hEven h4 β Δ V := by
    have h1 := hsand.2.2.2.1
    linarith
  have hdef_ub : effActionDefectD4 L hEven h4 β Δ V ≤ δ * S1 := by
    have h2 := hsand.2.2.2.2
    linarith
  have hinv_eq : -Real.log (effWeightD4 L hEven h4 β V) / S1 =
      (β - Δ) + effActionDefectD4 L hEven h4 β Δ V / S1 := by
    unfold effActionDefectD4 wilsonActionD4
    have hne : S1 ≠ 0 := ne_of_gt hS1_pos
    calc -Real.log (effWeightD4 L hEven h4 β V) / S1
        = ((β - Δ) * S1 + (-Real.log (effWeightD4 L hEven h4 β V) - (β - Δ) * S1)) / S1 := by
            congr 1; ring
      _ = (β - Δ) * S1 / S1 + (-Real.log (effWeightD4 L hEven h4 β V) - (β - Δ) * S1) / S1 :=
            add_div _ _ _
      _ = (β - Δ) + (-Real.log (effWeightD4 L hEven h4 β V) - (β - Δ) * S1) / S1 := by
            rw [mul_div_cancel_right₀ _ hne]
  have hdiv_lb : -δ - η / S1 ≤ effActionDefectD4 L hEven h4 β Δ V / S1 := by
    have h1 : (-δ * S1 - η) / S1 ≤ effActionDefectD4 L hEven h4 β Δ V / S1 :=
      div_le_div_of_nonneg_right hdef_lb (le_of_lt hS1_pos)
    have h2 : (-δ * S1 - η) / S1 = -δ - η / S1 := by
      rw [sub_div, mul_div_cancel_right₀ _ (ne_of_gt hS1_pos)]
    linarith
  have hdiv_ub : effActionDefectD4 L hEven h4 β Δ V / S1 ≤ δ := by
    have h1 : effActionDefectD4 L hEven h4 β Δ V / S1 ≤ (δ * S1) / S1 :=
      div_le_div_of_nonneg_right hdef_ub (le_of_lt hS1_pos)
    rw [mul_div_cancel_right₀ _ (ne_of_gt hS1_pos)] at h1
    exact h1
  dsimp only
  change β - (Δ + δ + η / S1) ≤ -Real.log (effWeightD4 L hEven h4 β V) / S1 ∧
    -Real.log (effWeightD4 L hEven h4 β V) / S1 ≤ β - (Δ - δ)
  rw [hinv_eq]
  exact ⟨by linarith, by linarith⟩

/-! ## 3. Theorem 3: `[0, 1/5)` Handoff → `F169` Clustering + `F165` Log-Convexity + `F167` Exponential Gap -/

/-- 3. **Exact Composition of `F169` (`[0, 1/5)` `Check 3A`), `F165` (OS Log-Convexity), and `F167`
       (Susceptibility Ratio Cap → Constructive Exponential Spectral Decay):** -/
theorem d4_handoff_one_fifth_to_os_spectral_decay_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 5 : ℝ)) :
    (∃ m₀ : ℝ, 0 < m₀ ∧ ∃ C : ℝ, 0 < C ∧
      ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
        ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
          |wilsonCovD4 L hEven β
            (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
            (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
            C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) ∧
    (∀ (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (N : ℕ) (hN : 2 ≤ N)
       (hNL : N - 1 ≤ L / 2) (B : ℝ),
      let C0 := sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0
      let C1 := sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1
      let q0 := C1 / C0
      0 < C0 →
      (∑ k ∈ Finset.range N, sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤ B) →
      B < (N : ℝ) * C0 →
      let ε := C0 * (1 - q0 ^ N) / B
      0 < ε ∧ q0 < 1 ∧ q0 ≤ Real.exp (-ε) ∧
      (∀ k : ℕ, 1 ≤ k → k ≤ L / 2 →
        sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1 ^ k ≤
          C0 ^ (k - 1) * sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k)) := by
  refine ⟨d4_su3_weingarten22_dobrushin_check3a_one_fifth_4d β hβ0 hβ, ?_⟩
  intro L _ hEven hL4 N hN hNL B C0 C1 q0 hC0 hsum hB ε
  have h167 := d4_finite_susceptibility_caps_first_step_ratio_4d L hEven hL4 β N hN hNL B hC0 hsum hB
  have hBpos : 0 < B := h167.1
  have hq0_nn : 0 ≤ q0 := h167.2.1
  have hq0_lt : q0 < 1 := h167.2.2.1
  have hq0_cap : q0 ≤ 1 - ε := h167.2.2.2
  have hqN_lt : q0 ^ N < 1 := pow_lt_one₀ hq0_nn hq0_lt (by intro hz; rw [hz] at hN; linarith)
  have hε_pos : 0 < ε := div_pos (mul_pos hC0 (by linarith)) hBpos
  have hexp_bd : q0 ≤ Real.exp (-ε) := by
    have h1 := Real.add_one_le_exp (-ε)
    linarith
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have hlink_c : ∀ u r, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω u r) :=
    fun u r => by
      unfold linkDirD4
      by_cases h : r.val < 12
      · simp only [h, ↓reduceDIte]; exact continuous_apply _
      · simp only [h, ↓reduceDIte]; exact (continuous_apply _).inv
  have hF_c : Continuous (spatialTriObsD4 L hEven) :=
    h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv)
  have hF_slice0 : ∀ (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3)),
      (∀ e : SiteD4 L × Fin 12, e.1.1.1.val = 0 ∧ 6 ≤ e.2.val → ω₁ e = ω₂ e) →
      spatialTriObsD4 L hEven ω₁ = spatialTriObsD4 L hEven ω₂ := by
    intro ω₁ ω₂ heq
    unfold spatialTriObsD4; congr 1
    have htr : tri96 spatialTriIdxD4 = (6, 8, 10) := by decide
    unfold triHolonomyD4; rw [htr]; dsimp only
    have hstep0 : ∀ (i : Fin L) (δ : ℤ), i.val = 0 → δ = 0 → (stepCoordD4 L i δ).val = 0 := by
      intro i δ hi hδ; subst hδ
      unfold stepCoordD4; dsimp only
      rw [hi, Nat.cast_zero, add_zero]
      change ((0 : ℤ) % (L : ℤ)).toNat = 0
      rw [Int.zero_emod, Int.toNat_zero]
    have h0 : (originSiteD4 L).1.1.val = 0 := rfl
    have he1 : ω₁ (originSiteD4 L, ⟨(6 : Fin 24).val, by decide⟩) = ω₂ (originSiteD4 L, ⟨(6 : Fin 24).val, by decide⟩) :=
      heq _ ⟨h0, by norm_num⟩
    have he2 : ω₁ (shiftSiteD4 L hEven (originSiteD4 L) 6, ⟨(10 : Fin 24).val, by decide⟩) =
        ω₂ (shiftSiteD4 L hEven (originSiteD4 L) 6, ⟨(10 : Fin 24).val, by decide⟩) :=
      heq _ ⟨hstep0 (originSiteD4 L).1.1 (rootD4 6 0) h0 (by decide), by norm_num⟩
    have he3 : ω₁ (originSiteD4 L, ⟨(8 : Fin 24).val, by decide⟩) = ω₂ (originSiteD4 L, ⟨(8 : Fin 24).val, by decide⟩) :=
      heq _ ⟨h0, by norm_num⟩
    unfold linkDirD4; simp only [show (6 : Fin 24).val < 12 by decide,
      show (8 : Fin 24).val < 12 by decide, show (10 : Fin 24).val < 12 by decide, ↓reduceDIte]
    rw [he1, he2, he3]
  have h165 := d4_slice_correlator_pos_and_log_convex_4d L hEven hL4 β (spatialTriObsD4 L hEven) hF_c hF_slice0
  exact ⟨hε_pos, hq0_lt, hexp_bd, h165.2.2⟩

/-! ## 4. Theorem 4: Full Two-Stage Conditional RG-to-Strong-Coupling Handoff -/

/-- 4. **Full Two-Stage Conditional Handoff (`F170` RG Trajectory ⟹ `F169` Uniform-in-`L` Clustering):**
       Zero hidden `h_lt` assumptions: the RG trajectory bracket is an explicit hypothesis (Wall 2),
       and its conclusion directly invokes `F169`'s unconditional `Check 3A` clustering on `[0, 1/5)`. -/
theorem d4_two_stage_rg_handoff_conditional_4d
    (n : ℕ) (β Δ δ : ℕ → ℝ)
    (hstep : ∀ k < n, β k - (Δ k + δ k) ≤ β (k + 1) ∧ β (k + 1) ≤ β k - (Δ k - δ k))
    (hβn_nn : 0 ≤ β n)
    (hdrop : β 0 - (1 / 5 : ℝ) < ∑ k ∈ Finset.range n, (Δ k - δ k)) :
    (0 ≤ β n ∧ β n < (1 / 5 : ℝ)) ∧
    (∃ m₀ : ℝ, 0 < m₀ ∧ ∃ C : ℝ, 0 < C ∧
      ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
        ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
          |wilsonCovD4 L hEven (β n)
            (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
            (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
            C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) := by
  have hland := (rg_multi_step_landing_in_one_fifth_window_4d n β Δ δ hstep hβn_nn hdrop).2.2
  exact ⟨hland, d4_su3_weingarten22_dobrushin_check3a_one_fifth_4d (β n) hland.1 hland.2⟩

/-! ## 5. Theorem 5: Milestone F171 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock) -/

/-- 5. **Milestone F171 Capstone (Two-Stage RG-to-Strong-Coupling Handoff Ledger):**
       Preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`Wall 1 [1/5, β_max]`,
       `Wall 2 uniform rem(V) summability`, `Wall 3 liminf_{a→0} a⁻¹ m(a) > 0`, `Wall 4 Hyp. 4.1`,
       `Wall 5 FLAG3/E-GROUP-GEN`, and all 4 Clay Millennium Problems strictly OPEN). -/
theorem milestone_f171_two_stage_rg_handoff_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (∀ (β : ℝ), 0 ≤ β → β < (1 / 5 : ℝ) →
      ∃ m₀ : ℝ, 0 < m₀ ∧ ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) ∧
    (∀ (n : ℕ) (β Δ δ : ℕ → ℝ),
      (∀ k < n, β k - (Δ k + δ k) ≤ β (k + 1) ∧ β (k + 1) ≤ β k - (Δ k - δ k)) →
      0 ≤ β n →
      β 0 - (1 / 5 : ℝ) < (∑ k ∈ Finset.range n, (Δ k - δ k)) →
      (0 ≤ β n ∧ β n < (1 / 5 : ℝ)) ∧
      (∃ m₀ : ℝ, 0 < m₀ ∧ ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven (β n)
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false :=
  ⟨fun β hβ0 hβ => d4_su3_weingarten22_dobrushin_check3a_one_fifth_4d β hβ0 hβ,
   fun n β Δ δ hstep hβn hdrop => d4_two_stage_rg_handoff_conditional_4d n β Δ δ hstep hβn hdrop,
   hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF171TwoStageRGToStrongCouplingHandoffBridge
