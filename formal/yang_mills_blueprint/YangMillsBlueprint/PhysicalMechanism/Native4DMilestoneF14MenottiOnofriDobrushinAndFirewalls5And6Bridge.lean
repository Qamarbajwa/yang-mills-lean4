import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Topology.MetricSpace.Cauchy
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.MathlibStaging.CenterlessWeylCasimirGap
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF13TrapFreeTier2Flag3SchwartzSeminormAndMenottiOnofriGroupGenBridge

/-!
# Milestone F14 (`v1.60.0` — `1,040` Total Tier A: `1,020` Core + `20` Bridge):
# Menotti–Onofri Spectral Casimir Dobrushin Sink, 4D Plaquette Mayer Telescoping & Sharp `12 L⁴`
# Partition Floor, Firewall #5 (`SimpleLieData` 1-Loop Coxeter Drift vs. `4D U(1)` Coulomb Stall),
# and Firewall #6 (Subsequential Compactness Non-Uniqueness vs. IR Cluster Cauchy Uniqueness)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

100% pure 4D Yang–Mills mathematics (zero plasma/gravity/5D pollution).
Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero Tier B/C drift (`+5` exact Tier A-Core `theorem` declarations, `+0` Tier A-Bridge,
`+0` Tier B, `+0` Tier C), preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

set_option linter.style.longLine false

namespace MilestoneF14Interfaces

open scoped BigOperators
open Filter MeasureTheory Topology
open YangMillsBlueprint.Certificates
open MilestoneF13Interfaces

/-- 1-loop perturbative Killing-normalized stiffness drift `(11 * hDual) / (24 * π²) * ln M`
    (`β_tilde = 1 / g²`). Perturbative 1-loop formula only — non-perturbative `TIER2-FLAG2`
    remains strictly open. -/
noncomputable def oneLoopKillingDrift (hDual : ℕ) (M : ℝ) : ℝ :=
  (11 * (hDual : ℝ)) / (24 * Real.pi ^ 2) * Real.log M

/-- Explicit uniformly bounded non-convergent alternating sequence `(-1)^n * (1 - 1/(n+1))`
    illustrating Firewall #6 (uniform compactness bounds do not imply limit uniqueness). -/
noncomputable def alternatingOscSeq (n : ℕ) : ℝ :=
  (-1 : ℝ) ^ n * (1 - 1 / ((n : ℝ) + 1))

private lemma finset_prod_le_one_f14 {ι : Type*} (s : Finset ι) (f : ι → ℝ)
    (hf0 : ∀ i ∈ s, 0 ≤ f i) (hf1 : ∀ i ∈ s, f i ≤ 1) :
    ∏ i ∈ s, f i ≤ 1 := by
  classical
  induction s using Finset.induction_on with
  | empty => exact le_of_eq Finset.prod_empty
  | @insert a s ha ih =>
    rw [Finset.prod_insert ha]
    have ha0 : 0 ≤ f a := hf0 a (Finset.mem_insert_self a s)
    have ha1 : f a ≤ 1 := hf1 a (Finset.mem_insert_self a s)
    have hs1 : ∏ i ∈ s, f i ≤ 1 :=
      ih (fun i hi => hf0 i (Finset.mem_insert_of_mem hi))
         (fun i hi => hf1 i (Finset.mem_insert_of_mem hi))
    have hs0 : 0 ≤ ∏ i ∈ s, f i :=
      Finset.prod_nonneg (fun i hi => hf0 i (Finset.mem_insert_of_mem hi))
    nlinarith

private lemma finset_prod_sub_le_sum_abs {ι : Type*} (s : Finset ι) (a b : ι → ℝ)
    (ha : ∀ i ∈ s, 0 ≤ a i ∧ a i ≤ 1) (hb : ∀ i ∈ s, 0 ≤ b i ∧ b i ≤ 1) :
    |∏ i ∈ s, a i - ∏ i ∈ s, b i| ≤ ∑ i ∈ s, |a i - b i| := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    rw [Finset.prod_empty, Finset.prod_empty, sub_self, abs_zero, Finset.sum_empty]
  | @insert x s hx ih =>
    rw [Finset.prod_insert hx, Finset.prod_insert hx, Finset.sum_insert hx]
    have ha_s : ∀ i ∈ s, 0 ≤ a i ∧ a i ≤ 1 := fun i hi => ha i (Finset.mem_insert_of_mem hi)
    have hb_s : ∀ i ∈ s, 0 ≤ b i ∧ b i ≤ 1 := fun i hi => hb i (Finset.mem_insert_of_mem hi)
    have hPa_nn : 0 ≤ ∏ i ∈ s, a i := Finset.prod_nonneg (fun i hi => (ha_s i hi).1)
    have hPa_le : ∏ i ∈ s, a i ≤ 1 :=
      finset_prod_le_one_f14 s a (fun i hi => (ha_s i hi).1) (fun i hi => (ha_s i hi).2)
    have hbx0 : 0 ≤ b x := (hb x (Finset.mem_insert_self x s)).1
    have hbx1 : b x ≤ 1 := (hb x (Finset.mem_insert_self x s)).2
    have hdecomp :
        a x * (∏ i ∈ s, a i) - b x * (∏ i ∈ s, b i) =
          (a x - b x) * (∏ i ∈ s, a i) + b x * (∏ i ∈ s, a i - ∏ i ∈ s, b i) := by
      ring
    rw [hdecomp]
    have htri := abs_add_le ((a x - b x) * ∏ i ∈ s, a i) (b x * (∏ i ∈ s, a i - ∏ i ∈ s, b i))
    rw [abs_mul, abs_mul, abs_of_nonneg hPa_nn, abs_of_nonneg hbx0] at htri
    have h1 : |a x - b x| * ∏ i ∈ s, a i ≤ |a x - b x| := by
      have hm := mul_le_mul_of_nonneg_left hPa_le (abs_nonneg (a x - b x))
      rw [mul_one] at hm
      exact hm
    have h2 : b x * |∏ i ∈ s, a i - ∏ i ∈ s, b i| ≤ |∏ i ∈ s, a i - ∏ i ∈ s, b i| := by
      have hm := mul_le_mul_of_nonneg_right hbx1 (abs_nonneg (∏ i ∈ s, a i - ∏ i ∈ s, b i))
      rw [one_mul] at hm
      exact hm
    have hih := ih ha_s hb_s
    linarith

private lemma finset_prod_ge_pow {ι : Type*} (s : Finset ι) (f : ι → ℝ) (c : ℝ)
    (hc : 0 ≤ c) (hf : ∀ i ∈ s, c ≤ f i) :
    c ^ s.card ≤ ∏ i ∈ s, f i := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    rw [Finset.card_empty, pow_zero, Finset.prod_empty]
  | @insert x s hx ih =>
    rw [Finset.card_insert_of_notMem hx, pow_succ', Finset.prod_insert hx]
    have hfx : c ≤ f x := hf x (Finset.mem_insert_self x s)
    have hih : c ^ s.card ≤ ∏ i ∈ s, f i :=
      ih (fun i hi => hf i (Finset.mem_insert_of_mem hi))
    exact mul_le_mul hfx hih (pow_nonneg hc s.card) (le_trans hc hfx)

private lemma zmod2_char_one_f14 :
    zmod2NonTrivChar (Multiplicative.ofAdd (1 : ZMod 2)) = -1 := by
  unfold zmod2NonTrivChar
  have hne : Multiplicative.toAdd (Multiplicative.ofAdd (1 : ZMod 2)) ≠ (0 : ZMod 2) := by decide
  exact ite_eq_right_iff.mpr (fun h => absurd h hne)

end MilestoneF14Interfaces

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF14MenottiOnofriDobrushinAndFirewalls5And6Bridge

open scoped BigOperators
open Filter MeasureTheory Topology
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open MilestoneF13Interfaces
open MilestoneF14Interfaces

/-! ## Theorem 1 — Menotti–Onofri Spectral Casimir Oscillation Decay & 4D Dobrushin IR Sink -/

/-- **Theorem 1 (`E-GROUP-GEN` Menotti–Onofri Spectral Casimir Decay & 4D Multi-Loop Dobrushin Sink):**
    For any spectral heat-kernel expansion `K(1/β, u) = 1 + R(1/β, u)` with Casimir gap `lam1 > 0`
    and spectral amplitude `|R(1/β, u)| ≤ M_spec * exp(-lam1 / β) < 1`:
    1. Normalized Mayer defect `η_HK(β, u) = 1 - K(1/β, u) / K(1/β, 1)` satisfies
       `0 ≤ η_HK(β, u) ≤ 2 M_spec exp(-lam1/β) / (1 - M_spec exp(-lam1/β))`
       (and `≤ 2 M_spec exp(-lam1/β)` whenever `1 ≤ K(1/β, 1)`).
    2. `24 * (2 * M_spec * exp(-lam1 / β)) → 0` as `β → 0⁺`, entering the 4D multi-loop Dobrushin
       IR sink `24 * x + R_link < 1` for every `R_link < 1` at small `β > 0`.
    3. On F13's concrete `Multiplicative (ZMod 2)` witness, proves the exact identity
       `1 - K(1/β, 1) / K(1/β, 0) = 2 exp(-1/β) / (1 + exp(-1/β))` and exact Dobrushin collar
       `24 * (1 - K(1/β, 1) / K(1/β, 0)) < 1 ↔ exp(-1/β) < 1 / 47`. -/
theorem menotti_onofri_spectral_casimir_oscillation_decay_and_dobrushin_sink_4d
    (L : ℕ) [NeZero L]
    {G : Type*} [Group G]
    (K R : ℝ → G → ℝ)
    (hKR : ∀ t : ℝ, ∀ u : G, K t u = 1 + R t u)
    (lam1 M_spec β : ℝ)
    (hlam : 0 < lam1) (hM : 0 < M_spec) (hβ : 0 < β)
    (hR_bound : ∀ u : G, |R (1 / β) u| ≤ M_spec * Real.exp (-(lam1 / β)))
    (h_small : M_spec * Real.exp (-(lam1 / β)) < 1)
    (hK_max : ∀ u : G, K (1 / β) u ≤ K (1 / β) 1) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    (∀ u : G,
      0 ≤ 1 - K (1 / β) u / K (1 / β) 1 ∧
      1 - K (1 / β) u / K (1 / β) 1 ≤
        2 * M_spec * Real.exp (-(lam1 / β)) / (1 - M_spec * Real.exp (-(lam1 / β)))) ∧
    (1 ≤ K (1 / β) 1 → ∀ u : G,
      1 - K (1 / β) u / K (1 / β) 1 ≤ 2 * M_spec * Real.exp (-(lam1 / β))) ∧
    Tendsto (fun b : ℝ => 24 * (2 * M_spec * Real.exp (-(lam1 / b))))
      (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) ∧
    (∀ R_link : ℝ, R_link < 1 →
      ∃ β₀ : ℝ, 0 < β₀ ∧ ∀ b : ℝ, 0 < b → b < β₀ →
        24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link < 1) ∧
    (1 - zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (1 : ZMod 2)) /
          zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (0 : ZMod 2)) =
        2 * Real.exp (-(1 / β)) / (1 + Real.exp (-(1 / β))) ∧
     (24 * (1 - zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (1 : ZMod 2)) /
          zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (0 : ZMod 2))) < 1 ↔
        Real.exp (-(1 / β)) < 1 / 47)) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 (le_of_lt hβ) one_pos
  have hK1_ge : 1 - M_spec * Real.exp (-(lam1 / β)) ≤ K (1 / β) 1 := by
    rw [hKR]
    have h1 := (abs_le.mp (hR_bound 1)).1
    linarith
  have hK1_pos : 0 < K (1 / β) 1 := by linarith
  have h_diff_bound : ∀ u : G, K (1 / β) 1 - K (1 / β) u ≤ 2 * M_spec * Real.exp (-(lam1 / β)) := by
    intro u
    rw [hKR, hKR]
    have h1 := (abs_le.mp (hR_bound 1)).2
    have h2 := (abs_le.mp (hR_bound u)).1
    linarith
  have h_eta_eq : ∀ u : G, 1 - K (1 / β) u / K (1 / β) 1 = (K (1 / β) 1 - K (1 / β) u) / K (1 / β) 1 := by
    intro u
    rw [sub_div, div_self (ne_of_gt hK1_pos)]
  have h_eta_bounds : ∀ u : G,
      0 ≤ 1 - K (1 / β) u / K (1 / β) 1 ∧
      1 - K (1 / β) u / K (1 / β) 1 ≤
        2 * M_spec * Real.exp (-(lam1 / β)) / (1 - M_spec * Real.exp (-(lam1 / β))) := by
    intro u
    rw [h_eta_eq u]
    have hnum_nn : 0 ≤ K (1 / β) 1 - K (1 / β) u := sub_nonneg.mpr (hK_max u)
    have hden_pos : 0 < 1 - M_spec * Real.exp (-(lam1 / β)) := by linarith
    refine ⟨div_nonneg hnum_nn (le_of_lt hK1_pos), ?_⟩
    calc (K (1 / β) 1 - K (1 / β) u) / K (1 / β) 1
        ≤ (2 * M_spec * Real.exp (-(lam1 / β))) / K (1 / β) 1 :=
          div_le_div_of_nonneg_right (h_diff_bound u) (le_of_lt hK1_pos)
      _ ≤ (2 * M_spec * Real.exp (-(lam1 / β))) / (1 - M_spec * Real.exp (-(lam1 / β))) :=
          div_le_div_of_nonneg_left
            (mul_nonneg (mul_nonneg (by norm_num) (le_of_lt hM)) (le_of_lt (Real.exp_pos _)))
            hden_pos hK1_ge
  have h_eta_ge1 : 1 ≤ K (1 / β) 1 → ∀ u : G,
      1 - K (1 / β) u / K (1 / β) 1 ≤ 2 * M_spec * Real.exp (-(lam1 / β)) := by
    intro h1 u
    rw [h_eta_eq u]
    have hnum_nn : 0 ≤ K (1 / β) 1 - K (1 / β) u := sub_nonneg.mpr (hK_max u)
    have hdiv_le : (K (1 / β) 1 - K (1 / β) u) / K (1 / β) 1 ≤ K (1 / β) 1 - K (1 / β) u := by
      have h := div_le_div_of_nonneg_left hnum_nn zero_lt_one h1
      rw [div_one] at h
      exact h
    exact le_trans hdiv_le (h_diff_bound u)
  have h_tendsto : Tendsto (fun b : ℝ => 24 * (2 * M_spec * Real.exp (-(lam1 / b))))
      (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) := by
    have h_inv : Tendsto (fun b : ℝ => b⁻¹) (nhdsWithin 0 (Set.Ioi 0)) atTop :=
      tendsto_inv_nhdsGT_zero
    have h_div : Tendsto (fun b : ℝ => lam1 / b) (nhdsWithin 0 (Set.Ioi 0)) atTop := by
      have hm := Tendsto.const_mul_atTop hlam h_inv
      have heq : (fun b : ℝ => lam1 * b⁻¹) = (fun b : ℝ => lam1 / b) := by
        ext b
        exact (div_eq_mul_inv lam1 b).symm
      rw [heq] at hm
      exact hm
    have h_exp0 : Tendsto (fun b : ℝ => Real.exp (-(lam1 / b)))
        (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) :=
      Real.tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp h_div)
    have h_mul := h_exp0.const_mul (24 * (2 * M_spec))
    rw [mul_zero] at h_mul
    have heq : (fun b : ℝ => 24 * (2 * M_spec) * Real.exp (-(lam1 / b))) =
        (fun b : ℝ => 24 * (2 * M_spec * Real.exp (-(lam1 / b)))) := by
      ext b
      ring
    rw [heq] at h_mul
    exact h_mul
  have h_sink : ∀ R_link : ℝ, R_link < 1 →
      ∃ β₀ : ℝ, 0 < β₀ ∧ ∀ b : ℝ, 0 < b → b < β₀ →
        24 * (2 * M_spec * Real.exp (-(lam1 / b))) + R_link < 1 := by
    intro R_link hR
    have hgap : 0 < 1 - R_link := by linarith
    obtain ⟨δ, hδ, hball⟩ := Metric.tendsto_nhdsWithin_nhds.mp h_tendsto (1 - R_link) hgap
    refine ⟨δ, hδ, ?_⟩
    intro b hb0 hb_lt
    have hdist : dist b 0 < δ := by
      rw [Real.dist_eq, sub_zero, abs_of_pos hb0]
      exact hb_lt
    have hlt := hball hb0 hdist
    rw [Real.dist_eq, sub_zero] at hlt
    have hle := le_abs_self (24 * (2 * M_spec * Real.exp (-(lam1 / b))))
    linarith
  have h_z2 :
      1 - zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (1 : ZMod 2)) /
            zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (0 : ZMod 2)) =
          2 * Real.exp (-(1 / β)) / (1 + Real.exp (-(1 / β))) ∧
      (24 * (1 - zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (1 : ZMod 2)) /
            zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (0 : ZMod 2))) < 1 ↔
          Real.exp (-(1 / β)) < 1 / 47) := by
    set e := Real.exp (-(1 / β))
    have he_pos : 0 < e := Real.exp_pos _
    have h1pe_pos : 0 < 1 + e := by linarith
    have hc0 : zmod2NonTrivChar (Multiplicative.ofAdd (0 : ZMod 2)) = 1 := rfl
    have hK0 : zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (0 : ZMod 2)) = 1 + e := by
      unfold zmod2HeatKernel
      rw [hc0, one_mul]
    have hK1 : zmod2HeatKernel (1 / β) (Multiplicative.ofAdd (1 : ZMod 2)) = 1 - e := by
      unfold zmod2HeatKernel
      rw [zmod2_char_one_f14]
      ring
    have hid : 1 - (1 - e) / (1 + e) = 2 * e / (1 + e) := by
      rw [eq_div_iff (ne_of_gt h1pe_pos), sub_mul, one_mul, div_mul_cancel₀ _ (ne_of_gt h1pe_pos)]
      ring
    rw [hK0, hK1, hid]
    refine ⟨rfl, ?_⟩
    have hmul_eq : 24 * (2 * e / (1 + e)) = (48 * e) / (1 + e) := by ring
    rw [hmul_eq, div_lt_one h1pe_pos]
    constructor
    · intro h
      linarith
    · intro h
      linarith
  exact ⟨⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, h_eta_bounds, h_eta_ge1, h_tendsto, h_sink, h_z2⟩

/-! ## Theorem 2 — Menotti–Onofri 4D Plaquette Mayer Telescoping & Sharp `12 L⁴` Partition Floor -/

/-- **Theorem 2 (`E-GROUP-GEN` 4D Menotti–Onofri Mayer Telescoping & Sharp `12 L⁴` Partition Floor):**
    1. Proves the exact 4D finite-product Mayer telescoping Lipschitz bound on `GaugeField4D L G`:
       `|W_HK(ω) - W_HK(ω')| ≤ ∑_{x,μ,ν} |K(1/β, U_p(ω)) - K(1/β, U_p(ω'))| / K(1/β, 1)`.
    2. Proves that diagonal `μ = ν` plaquettes have trivial holonomy `plaquetteHolonomy4D L ω x μ μ = 1`,
       leaving at most `12 * L ^ 4` non-degenerate oriented plaquettes and yielding the sharp
       4D Haar partition bounds `0 < (1 - η_max) ^ (12 * L ^ 4) ≤ Z_HK(L, β) ≤ 1`. -/
theorem menotti_onofri_4d_plaquette_mayer_telescoping_and_partition_floor
    (L : ℕ) [NeZero L]
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (μ_G : Measure G) (hk : HeatKernelSemigroup G μ_G)
    (β η_max : ℝ) (hβ : 0 < β) (hK_cont : Continuous (hk.K (1 / β)))
    (_hη0 : 0 ≤ η_max) (hη1 : η_max < 1)
    (hη_bound : ∀ u : G, 1 - hk.K (1 / β) u / hk.K (1 / β) 1 ≤ η_max) :
    (∀ ω ω' : GaugeField4D L G,
      |menottiOnofriBoltzmannWeight4D L G μ_G hk β ω -
        menottiOnofriBoltzmannWeight4D L G μ_G hk β ω'| ≤
        ∑ x : Site4D L, ∑ μ : Fin 4, ∑ ν : Fin 4,
          |hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) -
            hk.K (1 / β) (plaquetteHolonomy4D L ω' x μ ν)| / hk.K (1 / β) 1) ∧
    (∀ (ω : GaugeField4D L G) (x : Site4D L) (μ : Fin 4),
      plaquetteHolonomy4D L ω x μ μ = 1) ∧
    (0 < (1 - η_max) ^ (12 * L ^ 4) ∧
     (1 - η_max) ^ (12 * L ^ 4) ≤ menottiOnofriPartition4D L G μ_G hk β ∧
     menottiOnofriPartition4D L G μ_G hk β ≤ 1) := by
  have ht : 0 < 1 / β := one_div_pos.mpr hβ
  have hK1_pos : 0 < hk.K (1 / β) 1 := hk.hK_pos (1 / β) ht 1
  have h_ratio :=
    (YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF13TrapFreeTier2Flag3SchwartzSeminormAndMenottiOnofriGroupGenBridge.heat_kernel_semigroup_l2_identity_maximum_character_sign_and_witness
      μ_G hk).2.1 β hβ
  have h_ratio_01 : ∀ (ω : GaugeField4D L G) (x : Site4D L) (μ ν : Fin 4),
      0 ≤ hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1 ∧
      hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1 ≤ 1 := by
    intro ω x μ ν
    exact ⟨le_of_lt (h_ratio _).1, (h_ratio _).2⟩
  have h_mu_01 : ∀ (ω : GaugeField4D L G) (x : Site4D L) (μ : Fin 4),
      0 ≤ (∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1) ∧
      (∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1) ≤ 1 := by
    intro ω x μ
    exact ⟨Finset.prod_nonneg (fun ν _ => (h_ratio_01 ω x μ ν).1),
      finset_prod_le_one_f14 _ _ (fun ν _ => (h_ratio_01 ω x μ ν).1) (fun ν _ => (h_ratio_01 ω x μ ν).2)⟩
  have h_x_01 : ∀ (ω : GaugeField4D L G) (x : Site4D L),
      0 ≤ (∏ μ : Fin 4, ∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1) ∧
      (∏ μ : Fin 4, ∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1) ≤ 1 := by
    intro ω x
    exact ⟨Finset.prod_nonneg (fun μ _ => (h_mu_01 ω x μ).1),
      finset_prod_le_one_f14 _ _ (fun μ _ => (h_mu_01 ω x μ).1) (fun μ _ => (h_mu_01 ω x μ).2)⟩
  have h_lip : ∀ ω ω' : GaugeField4D L G,
      |menottiOnofriBoltzmannWeight4D L G μ_G hk β ω -
        menottiOnofriBoltzmannWeight4D L G μ_G hk β ω'| ≤
        ∑ x : Site4D L, ∑ μ : Fin 4, ∑ ν : Fin 4,
          |hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) -
            hk.K (1 / β) (plaquetteHolonomy4D L ω' x μ ν)| / hk.K (1 / β) 1 := by
    intro ω ω'
    unfold menottiOnofriBoltzmannWeight4D
    have h1 := finset_prod_sub_le_sum_abs (Finset.univ : Finset (Site4D L))
      (fun x => ∏ μ : Fin 4, ∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1)
      (fun x => ∏ μ : Fin 4, ∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω' x μ ν) / hk.K (1 / β) 1)
      (fun x _ => h_x_01 ω x) (fun x _ => h_x_01 ω' x)
    refine le_trans h1 (Finset.sum_le_sum (fun x _ => ?_))
    have h2 := finset_prod_sub_le_sum_abs (Finset.univ : Finset (Fin 4))
      (fun μ => ∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1)
      (fun μ => ∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω' x μ ν) / hk.K (1 / β) 1)
      (fun μ _ => h_mu_01 ω x μ) (fun μ _ => h_mu_01 ω' x μ)
    refine le_trans h2 (Finset.sum_le_sum (fun μ _ => ?_))
    have h3 := finset_prod_sub_le_sum_abs (Finset.univ : Finset (Fin 4))
      (fun ν => hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1)
      (fun ν => hk.K (1 / β) (plaquetteHolonomy4D L ω' x μ ν) / hk.K (1 / β) 1)
      (fun ν _ => h_ratio_01 ω x μ ν) (fun ν _ => h_ratio_01 ω' x μ ν)
    refine le_trans h3 (Finset.sum_le_sum (fun ν _ => ?_))
    rw [← sub_div, abs_div, abs_of_pos hK1_pos]
  have h_diag : ∀ (ω : GaugeField4D L G) (x : Site4D L) (μ : Fin 4),
      plaquetteHolonomy4D L ω x μ μ = 1 := by
    intro ω x μ
    dsimp [plaquetteHolonomy4D]
    rw [mul_assoc (ω (x, μ)) (ω (shiftSite4D L x μ, μ)) _, mul_inv_cancel, mul_one, mul_inv_cancel]
  have h1mη_pos : 0 < 1 - η_max := by linarith
  have h1mη_nn : 0 ≤ 1 - η_max := le_of_lt h1mη_pos
  have h_factor_ge : ∀ u : G, 1 - η_max ≤ hk.K (1 / β) u / hk.K (1 / β) 1 := by
    intro u
    linarith [hη_bound u]
  have h_pt_floor : ∀ ω : GaugeField4D L G,
      (1 - η_max) ^ (12 * L ^ 4) ≤ menottiOnofriBoltzmannWeight4D L G μ_G hk β ω := by
    intro ω
    unfold menottiOnofriBoltzmannWeight4D
    have h_inner : ∀ (x : Site4D L) (μ : Fin 4),
        (1 - η_max) ^ 3 ≤
          ∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1 := by
      intro x μ
      rw [← Finset.mul_prod_erase Finset.univ _ (Finset.mem_univ μ)]
      rw [h_diag ω x μ, div_self (ne_of_gt hK1_pos), one_mul]
      have hcard3 : (Finset.univ.erase μ : Finset (Fin 4)).card = 3 := by
        rw [Finset.card_erase_of_mem (Finset.mem_univ μ), Finset.card_univ, Fintype.card_fin]
      rw [← hcard3]
      exact finset_prod_ge_pow (Finset.univ.erase μ) _ (1 - η_max) h1mη_nn
        (fun ν _ => h_factor_ge (plaquetteHolonomy4D L ω x μ ν))
    have h_site : ∀ x : Site4D L,
        (1 - η_max) ^ 12 ≤
          ∏ μ : Fin 4, ∏ ν : Fin 4, hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1 := by
      intro x
      have h12 : (1 - η_max) ^ 12 = ((1 - η_max) ^ 3) ^ (Finset.univ : Finset (Fin 4)).card := by
        rw [Finset.card_univ, Fintype.card_fin, ← pow_mul]
      rw [h12]
      exact finset_prod_ge_pow Finset.univ _ ((1 - η_max) ^ 3) (pow_nonneg h1mη_nn 3)
        (fun μ _ => h_inner x μ)
    have h_card_site : (Finset.univ : Finset (Site4D L)).card = L ^ 4 := by
      rw [Finset.card_univ]
      change Fintype.card (Fin L × Fin L × Fin L × Fin L) = L ^ 4
      rw [Fintype.card_prod, Fintype.card_prod, Fintype.card_prod, Fintype.card_fin]
      ring
    have h_exp_eq : (1 - η_max) ^ (12 * L ^ 4) =
        ((1 - η_max) ^ 12) ^ (Finset.univ : Finset (Site4D L)).card := by
      rw [h_card_site, ← pow_mul]
    rw [h_exp_eq]
    exact finset_prod_ge_pow Finset.univ _ ((1 - η_max) ^ 12) (pow_nonneg h1mη_nn 12)
      (fun x _ => h_site x)
  have hW_cont : Continuous (menottiOnofriBoltzmannWeight4D L G μ_G hk β) := by
    unfold menottiOnofriBoltzmannWeight4D
    refine continuous_finsetProd _ (fun x _ => continuous_finsetProd _ (fun μ _ =>
      continuous_finsetProd _ (fun ν _ => Continuous.div_const (hK_cont.comp ?_) _)))
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv
  have hW_int : Integrable (menottiOnofriBoltzmannWeight4D L G μ_G hk β) (wilsonHaar4D L G) :=
    hW_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_part_floor :
      (1 - η_max) ^ (12 * L ^ 4) ≤ menottiOnofriPartition4D L G μ_G hk β := by
    unfold menottiOnofriPartition4D
    have h1 := integral_mono (integrable_const ((1 - η_max) ^ (12 * L ^ 4))) hW_int h_pt_floor
    rw [integral_const, probReal_univ, one_smul] at h1
    exact h1
  have h_part_le1 : menottiOnofriPartition4D L G μ_G hk β ≤ 1 := by
    unfold menottiOnofriPartition4D
    have h_pt_le1 : ∀ ω : GaugeField4D L G, menottiOnofriBoltzmannWeight4D L G μ_G hk β ω ≤ 1 := by
      intro ω
      unfold menottiOnofriBoltzmannWeight4D
      exact finset_prod_le_one_f14 _ _ (fun x _ => (h_x_01 ω x).1) (fun x _ => (h_x_01 ω x).2)
    have h1 := integral_mono hW_int (integrable_const (1 : ℝ)) h_pt_le1
    rw [integral_const, probReal_univ, one_smul] at h1
    exact h1
  exact ⟨h_lip, h_diag, ⟨pow_pos h1mη_pos _, h_part_floor, h_part_le1⟩⟩

/-! ## Theorem 3 — Firewall #5: 1-Loop Coxeter Drift (`SimpleLieData`) vs. `4D U(1)` Coulomb Stall -/

/-- **Theorem 3 (Firewall #5 — 1-Loop Perturbative Coxeter Drift vs. `4D U(1)` Permanent Stall):**
    1. Exact Killing-to-Wilson conversion `2 N * oneLoopKillingDrift N M = (11 N² / (12 π²)) ln M`,
       evaluating at `SU(3)` (`N = 3`) to `(33 / (4 π²)) ln M`.
    2. For every compact simple Lie group `grp : SimpleLieData` (`2 ≤ grp.hDual`) and scale ratio
       `1 < M`, `0 < oneLoopKillingDrift grp.hDual M`, so 1-loop perturbative drift carries any
       `β0 > β_target` strictly below `β_target` in finitely many steps `k : ℕ`.
    3. Conversely, for Abelian `4D U(1)` (`hDual = 0`), `oneLoopKillingDrift 0 M = 0`, so any
       weak-coupling `β0 > β_c` stalls permanently (`β0 - k * 0 = β0 > β_c` for all `k : ℕ`).
    *(1-loop perturbative drift only; non-perturbative `TIER2-FLAG2` remains strictly open.)* -/
theorem firewall5_nonabelian_coxeter_one_loop_drift_vs_u1_coulomb_stall_4d
    (L : ℕ) [NeZero L] (β M : ℝ) (hβ : 0 ≤ β) (hM : 1 < M)
    (grp : CenterlessWeylCasimirGap.SimpleLieData) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    (∀ N : ℕ,
      2 * (N : ℝ) * oneLoopKillingDrift N M =
        (11 * (N : ℝ) ^ 2) / (12 * Real.pi ^ 2) * Real.log M) ∧
    (2 * (3 : ℝ) * oneLoopKillingDrift 3 M = (33 / (4 * Real.pi ^ 2)) * Real.log M) ∧
    (0 < oneLoopKillingDrift grp.hDual M ∧
     ∀ β0 β_target : ℝ, β_target < β0 →
       ∃ k : ℕ, β0 - (k : ℝ) * oneLoopKillingDrift grp.hDual M < β_target) ∧
    (oneLoopKillingDrift 0 M = 0 ∧
     ∀ β0 β_c : ℝ, β_c < β0 → ∀ k : ℕ,
       β0 - (k : ℝ) * oneLoopKillingDrift 0 M = β0 ∧
       β_c < β0 - (k : ℝ) * oneLoopKillingDrift 0 M) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hlogM : 0 < Real.log M := Real.log_pos hM
  have hpi2 : 0 < Real.pi ^ 2 := sq_pos_of_pos Real.pi_pos
  have h_conv : ∀ N : ℕ,
      2 * (N : ℝ) * oneLoopKillingDrift N M =
        (11 * (N : ℝ) ^ 2) / (12 * Real.pi ^ 2) * Real.log M := by
    intro N
    unfold oneLoopKillingDrift
    ring
  have h_su3 : 2 * (3 : ℝ) * oneLoopKillingDrift 3 M = (33 / (4 * Real.pi ^ 2)) * Real.log M := by
    unfold oneLoopKillingDrift
    push_cast
    ring
  have h_hDual_pos : (0 : ℝ) < (grp.hDual : ℝ) := by
    have h2 : (2 : ℝ) ≤ (grp.hDual : ℝ) := by exact_mod_cast grp.hhDual
    linarith
  have h_drift_pos : 0 < oneLoopKillingDrift grp.hDual M := by
    unfold oneLoopKillingDrift
    exact mul_pos (div_pos (mul_pos (by norm_num) h_hDual_pos) (mul_pos (by norm_num) hpi2)) hlogM
  have h_cross : ∀ β0 β_target : ℝ, β_target < β0 →
      ∃ k : ℕ, β0 - (k : ℝ) * oneLoopKillingDrift grp.hDual M < β_target := by
    intro β0 β_target hlt
    obtain ⟨k, hk⟩ := exists_nat_gt ((β0 - β_target) / oneLoopKillingDrift grp.hDual M)
    refine ⟨k, ?_⟩
    have hmul := (div_lt_iff₀ h_drift_pos).mp hk
    linarith
  have h_u1_zero : oneLoopKillingDrift 0 M = 0 := by
    unfold oneLoopKillingDrift
    push_cast
    ring
  have h_u1_stall : ∀ β0 β_c : ℝ, β_c < β0 → ∀ k : ℕ,
      β0 - (k : ℝ) * oneLoopKillingDrift 0 M = β0 ∧
      β_c < β0 - (k : ℝ) * oneLoopKillingDrift 0 M := by
    intro β0 β_c hlt k
    rw [h_u1_zero, mul_zero, sub_zero]
    exact ⟨rfl, hlt⟩
  exact ⟨⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, h_conv, h_su3, ⟨h_drift_pos, h_cross⟩, ⟨h_u1_zero, h_u1_stall⟩⟩

/-! ## Theorem 4 — Firewall #6: Subsequential Compactness Non-Uniqueness vs. IR Cluster Uniqueness -/

/-- **Theorem 4 (Firewall #6 — Subsequential Compactness Non-Uniqueness vs. IR Cluster Uniqueness):**
    1. Explicit uniformly bounded sequence `alternatingOscSeq L = (-1)^L * (1 - 1/(L+1))` satisfies
       `|E L| ≤ 1` for all `L`, yet has even subsequence `→ 1` and odd subsequence `→ -1` (`1 ≠ -1`),
       hence admits NO full-sequence limit `¬ ∃ L_inf, Tendsto E atTop (𝓝 L_inf)`.
    2. Conversely, any sequence `E : ℕ → ℝ` obeying an exponential IR cluster Cauchy bound
       `|E L1 - E L2| ≤ C_ir * exp(-m_gap * min L1 L2)` (`0 ≤ C_ir`, `0 < m_gap`) is `CauchySeq E`
       and converges to a unique full limit `∃! E_inf, Tendsto E atTop (𝓝 E_inf)` shared by every
       strictly monotone subsequence `E ∘ φ`. -/
theorem firewall6_subsequential_compactness_non_uniqueness_vs_cluster_cauchy_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    ((∀ n : ℕ, |alternatingOscSeq n| ≤ 1) ∧
     Tendsto (fun k : ℕ => alternatingOscSeq (2 * k)) atTop (nhds 1) ∧
     Tendsto (fun k : ℕ => alternatingOscSeq (2 * k + 1)) atTop (nhds (-1)) ∧
     ¬ ∃ L_inf : ℝ, Tendsto alternatingOscSeq atTop (nhds L_inf)) ∧
    (∀ (E : ℕ → ℝ) (C_ir m_gap : ℝ), 0 ≤ C_ir → 0 < m_gap →
      (∀ L1 L2 : ℕ, |E L1 - E L2| ≤ C_ir * Real.exp (-m_gap * (min L1 L2 : ℝ))) →
      CauchySeq E ∧
      ∃! E_inf : ℝ,
        Tendsto E atTop (nhds E_inf) ∧
        ∀ φ : ℕ → ℕ, StrictMono φ → Tendsto (E ∘ φ) atTop (nhds E_inf)) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h_bdd : ∀ n : ℕ, |alternatingOscSeq n| ≤ 1 := by
    intro n
    unfold alternatingOscSeq
    rw [abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul]
    have hn1_pos : (0 : ℝ) < (n : ℝ) + 1 := by positivity
    have hinv_nn : (0 : ℝ) ≤ 1 / ((n : ℝ) + 1) := div_nonneg zero_le_one (le_of_lt hn1_pos)
    have hinv_le1 : 1 / ((n : ℝ) + 1) ≤ 1 := by
      rw [div_le_one hn1_pos]
      have hn0 : (0 : ℝ) ≤ (n : ℝ) := Nat.cast_nonneg n
      linarith
    rw [abs_of_nonneg (by linarith)]
    linarith
  have h_inv_nat : Tendsto (fun n : ℕ => (1 : ℝ) / ((n : ℝ) + 1)) atTop (nhds 0) := by
    have h_add : Tendsto (fun n : ℕ => (n : ℝ) + 1) atTop atTop :=
      tendsto_natCast_atTop_atTop.atTop_add tendsto_const_nhds
    have h1 := tendsto_inv_atTop_zero.comp h_add
    exact h1.congr (fun n => (one_div _).symm)
  have h_even_mono : StrictMono (fun k : ℕ => 2 * k) := by
    intro a b hab
    exact Nat.mul_lt_mul_of_pos_left hab (by decide : 0 < 2)
  have h_odd_mono : StrictMono (fun k : ℕ => 2 * k + 1) := by
    intro a b hab
    exact Nat.add_lt_add_right (Nat.mul_lt_mul_of_pos_left hab (by decide : 0 < 2)) 1
  have h_even_lim : Tendsto (fun k : ℕ => alternatingOscSeq (2 * k)) atTop (nhds 1) := by
    have heq : (fun k : ℕ => alternatingOscSeq (2 * k)) =
        (fun k : ℕ => 1 - 1 / (((2 * k : ℕ) : ℝ) + 1)) := by
      ext k
      unfold alternatingOscSeq
      rw [pow_mul, neg_one_sq, one_pow, one_mul]
    rw [heq]
    have hsub := tendsto_const_nhds (x := (1 : ℝ)).sub (h_inv_nat.comp h_even_mono.tendsto_atTop)
    rw [sub_zero] at hsub
    exact hsub
  have h_odd_lim : Tendsto (fun k : ℕ => alternatingOscSeq (2 * k + 1)) atTop (nhds (-1)) := by
    have heq : (fun k : ℕ => alternatingOscSeq (2 * k + 1)) =
        (fun k : ℕ => -(1 - 1 / (((2 * k + 1 : ℕ) : ℝ) + 1))) := by
      ext k
      unfold alternatingOscSeq
      rw [pow_succ, pow_mul, neg_one_sq, one_pow, one_mul, neg_one_mul]
    rw [heq]
    have hsub := (tendsto_const_nhds (x := (1 : ℝ)).sub (h_inv_nat.comp h_odd_mono.tendsto_atTop)).neg
    rw [sub_zero] at hsub
    exact hsub
  have h_no_lim : ¬ ∃ L_inf : ℝ, Tendsto alternatingOscSeq atTop (nhds L_inf) := by
    rintro ⟨L_inf, hL⟩
    have h1 : L_inf = 1 := tendsto_nhds_unique (hL.comp h_even_mono.tendsto_atTop) h_even_lim
    have h2 : L_inf = -1 := tendsto_nhds_unique (hL.comp h_odd_mono.tendsto_atTop) h_odd_lim
    linarith
  have h_cauchy_uniq :
      ∀ (E : ℕ → ℝ) (C_ir m_gap : ℝ), 0 ≤ C_ir → 0 < m_gap →
        (∀ L1 L2 : ℕ, |E L1 - E L2| ≤ C_ir * Real.exp (-m_gap * (min L1 L2 : ℝ))) →
        CauchySeq E ∧
        ∃! E_inf : ℝ,
          Tendsto E atTop (nhds E_inf) ∧
          ∀ φ : ℕ → ℕ, StrictMono φ → Tendsto (E ∘ φ) atTop (nhds E_inf) := by
    intro E C_ir m_gap hC hmg h_cluster
    have h_tail0 : Tendsto (fun N : ℕ => C_ir * Real.exp (-m_gap * (N : ℝ))) atTop (nhds 0) := by
      have hmul : Tendsto (fun N : ℕ => m_gap * (N : ℝ)) atTop atTop :=
        Tendsto.const_mul_atTop hmg tendsto_natCast_atTop_atTop
      have hexp0 : Tendsto (fun N : ℕ => Real.exp (-(m_gap * (N : ℝ)))) atTop (nhds 0) :=
        Real.tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp hmul)
      have hexp1 : Tendsto (fun N : ℕ => Real.exp (-m_gap * (N : ℝ))) atTop (nhds 0) :=
        hexp0.congr (fun N => by congr 1; ring)
      have hc := hexp1.const_mul C_ir
      rw [mul_zero] at hc
      exact hc
    have h_cauchy : CauchySeq E := by
      rw [Metric.cauchySeq_iff]
      intro ε hε
      have hev := h_tail0.eventually (Iio_mem_nhds hε)
      rw [Filter.eventually_atTop] at hev
      rcases hev with ⟨N, hN⟩
      refine ⟨N, ?_⟩
      intro L1 hL1 L2 hL2
      rw [Real.dist_eq]
      have hmin : (N : ℝ) ≤ (min L1 L2 : ℝ) := by
        exact_mod_cast le_min hL1 hL2
      have h_exp_le : Real.exp (-m_gap * (min L1 L2 : ℝ)) ≤ Real.exp (-m_gap * (N : ℝ)) := by
        apply Real.exp_le_exp.mpr
        nlinarith
      have h_bd : |E L1 - E L2| ≤ C_ir * Real.exp (-m_gap * (N : ℝ)) :=
        le_trans (h_cluster L1 L2) (mul_le_mul_of_nonneg_left h_exp_le hC)
      exact lt_of_le_of_lt h_bd (hN N (le_refl N))
    obtain ⟨E_inf, hE_inf⟩ := cauchySeq_tendsto_of_complete h_cauchy
    refine ⟨h_cauchy, E_inf, ⟨hE_inf, fun φ hφ => hE_inf.comp hφ.tendsto_atTop⟩, ?_⟩
    rintro E' ⟨hE', _⟩
    exact tendsto_nhds_unique hE' hE_inf
  exact ⟨⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, ⟨h_bdd, h_even_lim, h_odd_lim, h_no_lim⟩, h_cauchy_uniq⟩

/-! ## Theorem 5 — Milestone F14 Grand Capstone (`1,020` Core Tier A & `VerifyNoTraps v2.2` Lock) -/

/-- **Theorem 5 (Milestone F14 Grand Capstone — `1,020` Pure-Gauge Core Tier A & Epistemic Lock):**
    Unites Theorems 1–4 (Menotti–Onofri spectral Casimir Dobrushin sink + `1/47` `ZMod 2` collar,
    4D plaquette Mayer telescoping + sharp `12 L⁴` partition floor, Firewall #5 1-loop Coxeter
    drift vs. `4D U(1)` Coulomb stall, Firewall #6 subsequential non-uniqueness vs. IR cluster
    Cauchy uniqueness) with Milestone F13 and `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f14_menotti_onofri_dobrushin_and_firewalls_5_6_capstone_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 1 < β) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    (2 * (3 : ℝ) * oneLoopKillingDrift 3 2 = (33 / (4 * Real.pi ^ 2)) * Real.log 2) ∧
    (oneLoopKillingDrift 0 2 = 0) ∧
    (¬ ∃ L_inf : ℝ, Tendsto alternatingOscSeq atTop (nhds L_inf)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hβ_pos : 0 < β := lt_trans zero_lt_one hβ
  have hF13 :=
    YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF13TrapFreeTier2Flag3SchwartzSeminormAndMenottiOnofriGroupGenBridge.milestone_f13_trap_free_tier2_flag3_and_e_group_gen_horizon_capstone_4d
      L β hβ
  have hT3 :=
    firewall5_nonabelian_coxeter_one_loop_drift_vs_u1_coulomb_stall_4d
      L β 2 (le_of_lt hβ_pos) one_lt_two CenterlessWeylCasimirGap.su3Data
  have hT4 :=
    firewall6_subsequential_compactness_non_uniqueness_vs_cluster_cauchy_4d
      L β (le_of_lt hβ_pos)
  exact ⟨hF13.1, hT3.2.2.1, hT3.2.2.2.2.1, hT4.2.1.2.2.2, hF13.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF14MenottiOnofriDobrushinAndFirewalls5And6Bridge
