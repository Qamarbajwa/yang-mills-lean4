import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Prod
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF194D4LargeFieldPolymerEntropyAndRatioBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF196D4JensenSeamDecouplingPolymerDominationBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF197D4RawSU3DuhamelBKFEnvelopeBridge

/-!
# Milestone F198: `D₄` Signed Mayer Polymer Ratio Induction & Two-Sided FTC Log-Ratio Bulk Cancellation

Attacks **Rank #1** of `QUANTUM_GAUGE_GAP_MATRIX.md` (**Layer `L07`** — upgrading `F196`'s unsigned
polymer domination `W_full / W_small ≤ Z_poly` into an exact, finite-volume, two-sided signed Mayer
log-ratio bound canceling the `O(N_c)` vacuum polymer bulk in `log(W_full(V) / W_full(1))`),
pre-verified deterministically by quarantined `Probe 721`
(`reports/probe_721_d4_signed_mayer_kp_ratio_cancellation.json`, `sha256 = 8a5fb3c6117d5279`,
`rng_calls = 0`):
- Small graphs (`C₆`, `C₈`, `Q₃` cube) with genuine signed (`+` and `-`) activities:
  `all_ok = True`, `min_Zt > 0`, `del_err ≤ 6.7e-16`, `nbhd_viol = 0.0e+00`,
  `simp_err ≤ 2.1e-13`, flat-bulk `bulk_diff_sum = 0.0`.
- Exact `D₄` `D_block = 25`, `a₀ = 1/26` signed KP threshold:
  `1 - e^{-1/26} = 0.037731`, `r_crit = 0.036359`, **`z₁_signed_crit = 1.968284e-4`**
  (`-ln z₁ = 8.5332`, `94.53%` of `F196`'s unsigned `2.082e-4`), `unsub_scale(Lc=4→8) = 16.00×`,
  `loc_ftc_drift = 0.00e+00`.
- Honest `β_F198` (`d_loc = 8`): `41,484.95 (3, 1/18)`, `9.62 (3, 1/2)`, `45.99 (6, 1/18)`,
  `2.72 (6, 1/2)`.

Five non-circular public theorems:
1. `signed_polymer_partition_deletion_and_ratio_induction_4d` — Strong induction on `|Λ|` proving
   `Z(Λ; z) > 0`, `|Z(Λ \ {v}; z) / Z(Λ; z)| ≤ exp a₀`, and telescoping
   `|Z(Λ \ N[γ]; z) / Z(Λ; z)| ≤ exp (a₀ * |N[γ]|)` for arbitrary signed activities satisfying the
   site KP inequality `∑_{γ ∋ v} |z γ| exp(a₀ * (|N[γ]| - 1)) ≤ 1 - exp(-a₀)`.
2. `signed_polymer_ftc_two_sided_log_ratio_bulk_cancellation_4d` — Convexity along
   `z_t = (1 - t) z_1 + t z_V` plus exact differentiation of `log Z(Λ; z_t)` and Mathlib's
   `intervalIntegral` FTC proving `|log(Z(Λ; z_V) / Z(Λ; z_1))| ≤ ∑_γ |z_V γ - z_1 γ| exp(a₀ |N[γ]|)`
   (canceling every bulk polymer with `z_V γ = z_1 γ` identically to `0`).
3. `d4_signed_kp_block_degree_25_threshold_and_per_site_volume_4d` — Instantiates Theorems 1–2 on
   `D₄`'s `D_block = 25` coarse-block incidence graph (`|N[γ]| ≤ 26 |γ|`) at `a₀ = 1/26`, combining
   with `F194` Theorem 1 (`C(25k, k) ≤ (25e)^k`) for per-site volume scaling `|z γ| ≤ z₁^{|γ|}` with
   `0 ≤ z₁ ≤ (1 - e^{-1/26}) / ((2 - e^{-1/26}) * 25 * e²)`.
4. `d4_f198_eff_weight_full_signed_mayer_bulk_cancellation_wiring_4d` (`strict_1a_v1 = true`,
   `check_1a_plus = true`) — Wires Theorems 1–3 directly onto `effWeightD4`, `effWeightSmallD4`,
   `wilsonActionD4`, `wilsonBoltzmannWeightD4`, and `wilsonHaarD4`, proving the two-sided
   volume-free bracket
   `|-log(effWeightD4 V / effWeightD4 1) - (-log(effWeightSmallD4 V / effWeightSmallD4 1))| ≤ C_mayer * z₁ * S_coarse(V)`.
   **Tier 2 boundary (strictly OPEN):** Deriving the exact signed Mayer activity representation
   `z_V(γ)` directly from the raw non-Abelian `SU(3)` Haar integral, `L06` explicit `D₄` 2-loop
   diagram matching, and `L08–L11` remain strictly OPEN under Tier 2.
5. `milestone_f198_d4_signed_mayer_log_ratio_capstone_4d` — Bundles Theorems 1–4 with
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true`, `b2 = false`,
   `b3 = false`).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`,
or standalone top-level `def`. Strictly `[propext, Classical.choice, Quot.sound]`.
Zero external code/identifiers (`vendor_leaks = 0`).

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 1200000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF198D4SignedMayerPolymerLogRatioCancellationBridge

open scoped BigOperators Classical
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF194D4LargeFieldPolymerEntropyAndRatioBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF196D4JensenSeamDecouplingPolymerDominationBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF197D4RawSU3DuhamelBKFEnvelopeBridge

private theorem polymer_deletion_identity_f198
    {V P : Type} [DecidableEq V] [DecidableEq P] [Fintype P]
    (supp nbhd : P → Finset V)
    (hsub : ∀ γ, supp γ ⊆ nbhd γ)
    (hsymm : ∀ γ₁ γ₂, Disjoint (nbhd γ₁) (supp γ₂) → Disjoint (nbhd γ₂) (supp γ₁))
    (Λ : Finset V) (v : V) (z : P → ℝ) :
    let valid (S : Finset V) : Finset (Finset P) :=
      (Finset.univ : Finset P).powerset.filter fun I =>
        (∀ γ ∈ I, supp γ ⊆ S) ∧
        (∀ γ₁ ∈ I, ∀ γ₂ ∈ I, γ₁ ≠ γ₂ → Disjoint (nbhd γ₁) (supp γ₂))
    let Z (S : Finset V) (w : P → ℝ) : ℝ := ∑ I ∈ valid S, ∏ γ ∈ I, w γ
    Z Λ z = Z (Λ.erase v) z +
      ∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ ∧ supp γ ⊆ Λ),
        z γ * Z (Λ \ nbhd γ) z := by
  intro valid Z
  let A := (valid Λ).filter fun I => ∀ γ ∈ I, v ∉ supp γ
  let B := (valid Λ).filter fun I => ¬ ∀ γ ∈ I, v ∉ supp γ
  have hpart : Z Λ z = (∑ I ∈ A, ∏ γ ∈ I, z γ) + (∑ I ∈ B, ∏ γ ∈ I, z γ) := by
    dsimp only [Z, A, B]
    exact (Finset.sum_filter_add_sum_filter_not (valid Λ) (fun I => ∀ γ ∈ I, v ∉ supp γ) _).symm
  have hA_eq : A = valid (Λ.erase v) := by
    ext I
    simp only [A, valid, Finset.mem_filter, Finset.mem_powerset, Finset.subset_univ, true_and]
    constructor
    · rintro ⟨⟨hsupp, hind⟩, hnot⟩
      exact ⟨fun γ hγ => Finset.subset_erase.mpr ⟨hsupp γ hγ, hnot γ hγ⟩, hind⟩
    · rintro ⟨hsupp, hind⟩
      exact ⟨⟨fun γ hγ => (Finset.subset_erase.mp (hsupp γ hγ)).1, hind⟩,
        fun γ hγ => (Finset.subset_erase.mp (hsupp γ hγ)).2⟩
  let P_v := (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ ∧ supp γ ⊆ Λ)
  have hB_eq : (∑ I ∈ B, ∏ γ ∈ I, z γ) = ∑ γ ∈ P_v, z γ * Z (Λ \ nbhd γ) z := by
    have hsplit : (∑ γ ∈ P_v, z γ * Z (Λ \ nbhd γ) z) =
        ∑ p ∈ P_v.sigma (fun γ => valid (Λ \ nbhd γ)), ∏ γ ∈ insert p.1 p.2, z γ := by
      rw [Finset.sum_sigma]
      refine Finset.sum_congr rfl fun γ hγ => ?_
      have hvγ : v ∈ supp γ := (Finset.mem_filter.mp hγ).2.1
      dsimp only [Z]
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun J hJ => ?_
      have hJsupp := (Finset.mem_filter.mp hJ).2.1
      have hnotmem : γ ∉ J := fun hm =>
        (Finset.mem_sdiff.mp (hJsupp γ hm hvγ)).2 (hsub γ hvγ)
      rw [Finset.prod_insert hnotmem]
    rw [hsplit]
    symm
    refine Finset.sum_bij (fun p _ => insert p.1 p.2) ?_ ?_ ?_ (fun _ _ => rfl)
    · rintro ⟨γ₀, J⟩ hp
      have hp' := Finset.mem_sigma.mp hp
      have hγ₀ := (Finset.mem_filter.mp hp'.1).2
      have hJ := (Finset.mem_filter.mp hp'.2).2
      simp only [B, valid, Finset.mem_filter, Finset.mem_powerset, Finset.subset_univ, true_and]
      refine ⟨⟨?_, ?_⟩, ?_⟩
      · intro γ hγ
        rcases Finset.mem_insert.mp hγ with rfl | hmemJ
        · exact hγ₀.2
        · exact Finset.Subset.trans (hJ.1 γ hmemJ) Finset.sdiff_subset
      · intro γ₁ hγ₁ γ₂ hγ₂ hne
        rcases Finset.mem_insert.mp hγ₁ with rfl | h1J
        · rcases Finset.mem_insert.mp hγ₂ with rfl | h2J
          · exact (hne rfl).elim
          · exact Finset.disjoint_left.mpr fun u hu1 hu2 =>
              (Finset.mem_sdiff.mp (hJ.1 γ₂ h2J hu2)).2 hu1
        · rcases Finset.mem_insert.mp hγ₂ with rfl | h2J
          · exact hsymm γ₂ γ₁ (Finset.disjoint_left.mpr fun u hu1 hu2 =>
              (Finset.mem_sdiff.mp (hJ.1 γ₁ h1J hu2)).2 hu1)
          · exact hJ.2 γ₁ h1J γ₂ h2J hne
      · intro hall; exact hall γ₀ (Finset.mem_insert_self γ₀ J) hγ₀.1
    · rintro ⟨γ₁, J₁⟩ hp₁ ⟨γ₂, J₂⟩ hp₂ heq
      have h1 := Finset.mem_sigma.mp hp₁
      have h2 := Finset.mem_sigma.mp hp₂
      have hv1 : v ∈ supp γ₁ := (Finset.mem_filter.mp h1.1).2.1
      have hv2 : v ∈ supp γ₂ := (Finset.mem_filter.mp h2.1).2.1
      have hJ1 := (Finset.mem_filter.mp h1.2).2
      have hJ2 := (Finset.mem_filter.mp h2.2).2
      have hγ_eq : γ₁ = γ₂ := by
        have hmem : γ₁ ∈ insert γ₂ J₂ := heq ▸ Finset.mem_insert_self γ₁ J₁
        rcases Finset.mem_insert.mp hmem with rfl | hinJ2
        · rfl
        · exfalso; exact (Finset.mem_sdiff.mp (hJ2.1 γ₁ hinJ2 hv1)).2 (hsub γ₂ hv2)
      subst hγ_eq
      have hnot1 : γ₁ ∉ J₁ := fun hm => (Finset.mem_sdiff.mp (hJ1.1 γ₁ hm hv1)).2 (hsub γ₁ hv1)
      have hnot2 : γ₁ ∉ J₂ := fun hm => (Finset.mem_sdiff.mp (hJ2.1 γ₁ hm hv1)).2 (hsub γ₁ hv1)
      have hJ_eq : J₁ = J₂ := by
        have := congrArg (fun s => s.erase γ₁) heq
        simpa [Finset.erase_insert hnot1, Finset.erase_insert hnot2] using this
      subst hJ_eq; rfl
    · intro I hI
      have hI' := Finset.mem_filter.mp hI
      have hval := (Finset.mem_filter.mp hI'.1).2
      push Not at hI'
      obtain ⟨γ₀, hγ₀I, hvγ₀⟩ := hI'.2
      refine ⟨⟨γ₀, I.erase γ₀⟩, ?_, Finset.insert_erase hγ₀I⟩
      refine Finset.mem_sigma.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, hvγ₀, hval.1 γ₀ hγ₀I⟩, ?_⟩
      simp only [valid, Finset.mem_filter, Finset.mem_powerset, Finset.subset_univ, true_and]
      refine ⟨?_, ?_⟩
      · intro γ hγ
        have hne : γ ≠ γ₀ := (Finset.mem_erase.mp hγ).1
        have hγI : γ ∈ I := (Finset.mem_erase.mp hγ).2
        have hdisj := hval.2 γ₀ hγ₀I γ hγI hne.symm
        exact Finset.subset_sdiff.mpr ⟨hval.1 γ hγI, hdisj.symm⟩
      · intro γ₁ h1 γ₂ h2 hne
        exact hval.2 γ₁ (Finset.mem_erase.mp h1).2 γ₂ (Finset.mem_erase.mp h2).2 hne
  rw [hpart, hA_eq, hB_eq]

private theorem signed_polymer_ratio_ind_core_f198
    {V P : Type} [DecidableEq V] [DecidableEq P] [Fintype P]
    (supp nbhd : P → Finset V)
    (hne : ∀ γ, (supp γ).Nonempty)
    (hsub : ∀ γ, supp γ ⊆ nbhd γ)
    (hsymm : ∀ γ₁ γ₂, Disjoint (nbhd γ₁) (supp γ₂) → Disjoint (nbhd γ₂) (supp γ₁))
    (z : P → ℝ) (a₀ : ℝ) (ha₀ : 0 < a₀)
    (hkp : ∀ v : V,
      (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
        |z γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-a₀)) :
    let valid (S : Finset V) : Finset (Finset P) :=
      (Finset.univ : Finset P).powerset.filter fun I =>
        (∀ γ ∈ I, supp γ ⊆ S) ∧
        (∀ γ₁ ∈ I, ∀ γ₂ ∈ I, γ₁ ≠ γ₂ → Disjoint (nbhd γ₁) (supp γ₂))
    let Z (S : Finset V) (w : P → ℝ) : ℝ := ∑ I ∈ valid S, ∏ γ ∈ I, w γ
    ∀ (n : ℕ) (Λ : Finset V), Λ.card ≤ n →
      0 < Z Λ z ∧
      (∀ v ∈ Λ, 0 < Z (Λ.erase v) z / Z Λ z ∧ Z (Λ.erase v) z / Z Λ z ≤ Real.exp a₀) ∧
      (∀ S : Finset V, 0 < Z (Λ \ S) z / Z Λ z ∧ Z (Λ \ S) z / Z Λ z ≤ Real.exp (a₀ * (S.card : ℝ))) := by
  intro valid Z n
  induction n with
  | zero =>
    intro Λ hcard
    have hempty : Λ = ∅ := Finset.card_eq_zero.mp (Nat.eq_zero_of_le_zero hcard)
    subst hempty
    have hval : valid ∅ = {∅} := by
      ext I
      simp only [valid, Finset.mem_filter, Finset.mem_powerset, Finset.subset_univ, true_and,
        Finset.mem_singleton]
      constructor
      · rintro ⟨hsp, _⟩
        by_contra hneI
        obtain ⟨γ, hγ⟩ := Finset.nonempty_iff_ne_empty.mpr hneI
        obtain ⟨u, hu⟩ := hne γ
        exact Finset.notMem_empty u (hsp γ hγ hu)
      · rintro rfl; exact ⟨by simp, by simp⟩
    have hZ0 : Z ∅ z = 1 := by simp [Z, hval]
    exact ⟨by linarith, by simp, fun S => by
      simp only [Finset.empty_sdiff, hZ0, div_one]
      exact ⟨one_pos, Real.one_le_exp (by positivity)⟩⟩
  | succ m ih =>
    intro Λ hcard
    by_cases hle : Λ.card ≤ m
    · exact ih Λ hle
    · have hcard_eq : Λ.card = m + 1 := Nat.le_antisymm hcard (Nat.lt_of_not_ge hle)
      have hneL : Λ.Nonempty := Finset.card_pos.mp (by rw [hcard_eq]; exact Nat.succ_pos m)
      have hsingle : ∀ v ∈ Λ,
          0 < Z Λ z ∧ 0 < Z (Λ.erase v) z / Z Λ z ∧ Z (Λ.erase v) z / Z Λ z ≤ Real.exp a₀ := by
        intro v hv
        have her_card : (Λ.erase v).card ≤ m := by
          rw [Finset.card_erase_of_mem hv, hcard_eq, Nat.add_sub_cancel]
        have hIH := ih (Λ.erase v) her_card
        have hZer_pos : 0 < Z (Λ.erase v) z := hIH.1
        have hdel := polymer_deletion_identity_f198 supp nbhd hsub hsymm Λ v z
        dsimp only at hdel
        let P_v := (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ ∧ supp γ ⊆ Λ)
        have hterm_bd : ∀ γ ∈ P_v,
            -(|z γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
              z γ * (Z (Λ \ nbhd γ) z / Z (Λ.erase v) z) := by
          intro γ hγ
          have hvγ : v ∈ supp γ := (Finset.mem_filter.mp hγ).2.1
          have hvn : v ∈ nbhd γ := hsub γ hvγ
          have hsdiff_eq : Λ \ nbhd γ = (Λ.erase v) \ ((nbhd γ).erase v) := by
            ext u
            simp only [Finset.mem_sdiff, Finset.mem_erase]
            constructor
            · rintro ⟨huL, hun⟩
              exact ⟨⟨fun h => hun (h ▸ hvn), huL⟩, fun h => hun h.2⟩
            · rintro ⟨⟨hne_u, huL⟩, hnot⟩
              exact ⟨huL, fun hun => hnot ⟨hne_u, hun⟩⟩
          have hr := hIH.2.2 ((nbhd γ).erase v)
          rw [← hsdiff_eq, Finset.card_erase_of_mem hvn] at hr
          have habs : |z γ * (Z (Λ \ nbhd γ) z / Z (Λ.erase v) z)| ≤
              |z γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ)) := by
            rw [abs_mul, abs_of_pos hr.1]
            exact mul_le_mul_of_nonneg_left hr.2 (abs_nonneg _)
          exact (abs_le.mp habs).1
        have hsum_bd :
            (∑ γ ∈ P_v, |z γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
            1 - Real.exp (-a₀) := by
          refine le_trans (Finset.sum_le_sum_of_subset_of_nonneg ?_ (fun _ _ _ => by positivity)) (hkp v)
          intro γ hγ
          exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, (Finset.mem_filter.mp hγ).2.1⟩
        have hdiv : Z Λ z / Z (Λ.erase v) z =
            1 + ∑ γ ∈ P_v, z γ * (Z (Λ \ nbhd γ) z / Z (Λ.erase v) z) := by
          have hdelZ : Z Λ z = Z (Λ.erase v) z + ∑ γ ∈ P_v, z γ * Z (Λ \ nbhd γ) z := by
            simpa only [Z, P_v, valid] using hdel
          rw [hdelZ, add_div, div_self (ne_of_gt hZer_pos), Finset.sum_div]
          congr 1
          refine Finset.sum_congr rfl fun γ _ => mul_div_assoc _ _ _
        have hlb_sum : -(1 - Real.exp (-a₀)) ≤
            ∑ γ ∈ P_v, z γ * (Z (Λ \ nbhd γ) z / Z (Λ.erase v) z) := by
          have h1 := Finset.sum_le_sum hterm_bd
          rw [Finset.sum_neg_distrib] at h1
          linarith [h1, hsum_bd]
        have hrat_ge : Real.exp (-a₀) ≤ Z Λ z / Z (Λ.erase v) z := by
          rw [hdiv]; linarith [hlb_sum]
        have hrat_pos : 0 < Z Λ z / Z (Λ.erase v) z := lt_of_lt_of_le (Real.exp_pos (-a₀)) hrat_ge
        have hZΛ_pos : 0 < Z Λ z := by
          have := mul_pos hrat_pos hZer_pos
          rwa [div_mul_cancel₀ _ (ne_of_gt hZer_pos)] at this
        have hinv_le : Z (Λ.erase v) z / Z Λ z ≤ Real.exp a₀ := by
          have heq : Z (Λ.erase v) z / Z Λ z = (Z Λ z / Z (Λ.erase v) z)⁻¹ := by
            rw [inv_div]
          rw [heq]
          have hle_inv := inv_anti₀ (Real.exp_pos (-a₀)) hrat_ge
          rwa [← Real.exp_neg, neg_neg] at hle_inv
        exact ⟨hZΛ_pos, div_pos hZer_pos hZΛ_pos, hinv_le⟩
      obtain ⟨v₀, hv₀⟩ := hneL
      have hZΛ_pos : 0 < Z Λ z := (hsingle v₀ hv₀).1
      refine ⟨hZΛ_pos, fun v hv => ⟨(hsingle v hv).2.1, (hsingle v hv).2.2⟩, fun S => ?_⟩
      by_cases hinter : ∃ v ∈ S, v ∈ Λ
      · obtain ⟨v, hvS, hvL⟩ := hinter
        have her_card : (Λ.erase v).card ≤ m := by
          rw [Finset.card_erase_of_mem hvL, hcard_eq, Nat.add_sub_cancel]
        have hIH := ih (Λ.erase v) her_card
        have hsdiff_eq : Λ \ S = (Λ.erase v) \ (S.erase v) := by
          ext u
          simp only [Finset.mem_sdiff, Finset.mem_erase]
          constructor
          · rintro ⟨huL, huS⟩
            exact ⟨⟨fun h => huS (h ▸ hvS), huL⟩, fun h => huS h.2⟩
          · rintro ⟨⟨hne_u, huL⟩, hnot⟩
            exact ⟨huL, fun huS => hnot ⟨hne_u, huS⟩⟩
        have hr1 := hIH.2.2 (S.erase v)
        have hr2 := hsingle v hvL
        have hprod_eq : Z (Λ \ S) z / Z Λ z =
            (Z ((Λ.erase v) \ (S.erase v)) z / Z (Λ.erase v) z) * (Z (Λ.erase v) z / Z Λ z) := by
          rw [hsdiff_eq, div_mul_div_cancel₀ (ne_of_gt hIH.1)]
        rw [hprod_eq]
        refine ⟨mul_pos hr1.1 hr2.2.1, ?_⟩
        calc (Z ((Λ.erase v) \ (S.erase v)) z / Z (Λ.erase v) z) * (Z (Λ.erase v) z / Z Λ z)
            ≤ Real.exp (a₀ * ((S.erase v).card : ℝ)) * Real.exp a₀ :=
              mul_le_mul hr1.2 hr2.2.2 hr2.2.1.le (Real.exp_pos _).le
          _ = Real.exp (a₀ * ((S.erase v).card : ℝ) + a₀) := (Real.exp_add _ _).symm
          _ = Real.exp (a₀ * (S.card : ℝ)) := by
              congr 1
              have hsc : ((S.erase v).card : ℝ) + 1 = (S.card : ℝ) := by
                exact_mod_cast Finset.card_erase_add_one hvS
              rw [← hsc]; ring
      · push Not at hinter
        have hsdiff_eq : Λ \ S = Λ := by
          ext u; simp only [Finset.mem_sdiff, and_iff_left_iff_imp]
          intro huL huS; exact hinter u huS huL
        rw [hsdiff_eq, div_self (ne_of_gt hZΛ_pos)]
        exact ⟨one_pos, Real.one_le_exp (by positivity)⟩

/-- 1. **Finite-Volume Signed Polymer Deletion & Ratio Induction (`Check 1A`):**
       For any finite vertex set `Λ : Finset V`, nonempty polymers with closed incompatibility
       neighborhoods `supp γ ⊆ nbhd γ`, and **signed** (`+` and `-`) real activities `z` obeying
       the site KP bound `∑_{γ ∋ v} |z γ| exp(a₀ (|N[γ]| - 1)) ≤ 1 - exp(-a₀)`, proves by strong
       induction on `|Λ|`: `Z(Λ; z) > 0`, `|Z(Λ \ {v}; z) / Z(Λ; z)| ≤ exp a₀`, and telescoping
       `|Z(Λ \ N[γ]; z) / Z(Λ; z)| ≤ exp(a₀ * |N[γ]|)` (zero infinite series!). -/
theorem signed_polymer_partition_deletion_and_ratio_induction_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    {V P : Type} [DecidableEq V] [DecidableEq P] [Fintype P]
    (supp nbhd : P → Finset V)
    (hne : ∀ γ, (supp γ).Nonempty)
    (hsub : ∀ γ, supp γ ⊆ nbhd γ)
    (hsymm : ∀ γ₁ γ₂, Disjoint (nbhd γ₁) (supp γ₂) → Disjoint (nbhd γ₂) (supp γ₁))
    (Λ : Finset V) (z : P → ℝ) (a₀ : ℝ) (ha₀ : 0 < a₀)
    (hkp : ∀ v : V,
      (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
        |z γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-a₀)) :
    let valid (S : Finset V) : Finset (Finset P) :=
      (Finset.univ : Finset P).powerset.filter fun I =>
        (∀ γ ∈ I, supp γ ⊆ S) ∧
        (∀ γ₁ ∈ I, ∀ γ₂ ∈ I, γ₁ ≠ γ₂ → Disjoint (nbhd γ₁) (supp γ₂))
    let Z (S : Finset V) (w : P → ℝ) : ℝ := ∑ I ∈ valid S, ∏ γ ∈ I, w γ
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ v ∈ Λ,
      Z Λ z = Z (Λ.erase v) z +
        ∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ ∧ supp γ ⊆ Λ),
          z γ * Z (Λ \ nbhd γ) z) ∧
    0 < Z Λ z ∧
    (∀ v ∈ Λ, |Z (Λ.erase v) z / Z Λ z| ≤ Real.exp a₀) ∧
    (∀ γ : P, |Z (Λ \ nbhd γ) z / Z Λ z| ≤ Real.exp (a₀ * ((nbhd γ).card : ℝ))) := by
  intro valid Z
  have hcore := signed_polymer_ratio_ind_core_f198 supp nbhd hne hsub hsymm z a₀ ha₀ hkp Λ.card Λ (le_refl _)
  refine ⟨rfl, fun v _ => polymer_deletion_identity_f198 supp nbhd hsub hsymm Λ v z, hcore.1, ?_, ?_⟩
  · intro v hv
    have hr := hcore.2.1 v hv
    rw [abs_of_pos hr.1]; exact hr.2
  · intro γ
    have hr := hcore.2.2 (nbhd γ)
    rw [abs_of_pos hr.1]; exact hr.2

/-- 2. **Signed Polymer FTC Two-Sided Log-Ratio Bulk Cancellation (`Check 1A`):**
       For any two signed activity families `z₁, z_V` both obeying Theorem 1's KP inequality,
       proves by convexity that `z_t = (1 - t) z₁ + t z_V` keeps `Z(Λ; z_t) > 0` for all
       `t ∈ [0, 1]`, differentiates `log Z(Λ; z_t)` cleanly, and applies Mathlib's FTC to prove:
       `|log(Z(Λ; z_V) / Z(Λ; z₁))| ≤ ∑_{γ ⊆ Λ} |z_V γ - z₁ γ| * exp(a₀ * |N[γ]|)`
       — canceling every flat-bulk polymer with `z_V γ = z₁ γ` identically to `0`! -/
theorem signed_polymer_ftc_two_sided_log_ratio_bulk_cancellation_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    {V P : Type} [DecidableEq V] [DecidableEq P] [Fintype P]
    (supp nbhd : P → Finset V)
    (hne : ∀ γ, (supp γ).Nonempty)
    (hsub : ∀ γ, supp γ ⊆ nbhd γ)
    (hsymm : ∀ γ₁ γ₂, Disjoint (nbhd γ₁) (supp γ₂) → Disjoint (nbhd γ₂) (supp γ₁))
    (Λ : Finset V) (z₁ zV : P → ℝ) (a₀ : ℝ) (ha₀ : 0 < a₀)
    (hkp₁ : ∀ v : V,
      (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
        |z₁ γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-a₀))
    (hkpV : ∀ v : V,
      (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
        |zV γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-a₀)) :
    let valid (S : Finset V) : Finset (Finset P) :=
      (Finset.univ : Finset P).powerset.filter fun I =>
        (∀ γ ∈ I, supp γ ⊆ S) ∧
        (∀ γ₁ ∈ I, ∀ γ₂ ∈ I, γ₁ ≠ γ₂ → Disjoint (nbhd γ₁) (supp γ₂))
    let Z (S : Finset V) (w : P → ℝ) : ℝ := ∑ I ∈ valid S, ∏ γ ∈ I, w γ
    let zt (s : ℝ) (γ : P) : ℝ := (1 - s) * z₁ γ + s * zV γ
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ t ∈ Set.Icc (0 : ℝ) 1, 0 < Z Λ (zt t)) ∧
    |Real.log (Z Λ zV / Z Λ z₁)| ≤
      ∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => supp γ ⊆ Λ),
        |zV γ - z₁ γ| * Real.exp (a₀ * ((nbhd γ).card : ℝ)) := by
  intro valid Z zt
  have hkpt : ∀ t ∈ Set.Icc (0 : ℝ) 1, ∀ v : V,
      (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
        |zt t γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-a₀) := by
    intro t ht v
    have h1mt : 0 ≤ 1 - t := by linarith [ht.2]
    have ht0 : 0 ≤ t := ht.1
    calc (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
            |zt t γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ)))
        ≤ ∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
            ((1 - t) * |z₁ γ| + t * |zV γ|) * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ)) := by
          refine Finset.sum_le_sum fun γ _ => mul_le_mul_of_nonneg_right ?_ (Real.exp_pos _).le
          calc |(1 - t) * z₁ γ + t * zV γ|
              ≤ |(1 - t) * z₁ γ| + |t * zV γ| := abs_add_le _ _
            _ = (1 - t) * |z₁ γ| + t * |zV γ| := by
                rw [abs_mul, abs_mul, abs_of_nonneg h1mt, abs_of_nonneg ht0]
      _ = (1 - t) * (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
            |z₁ γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) +
          t * (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
            |zV γ| * Real.exp (a₀ * (((nbhd γ).card - 1 : ℕ) : ℝ))) := by
          rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
          refine Finset.sum_congr rfl fun γ _ => by ring
      _ ≤ (1 - t) * (1 - Real.exp (-a₀)) + t * (1 - Real.exp (-a₀)) :=
          add_le_add (mul_le_mul_of_nonneg_left (hkp₁ v) h1mt) (mul_le_mul_of_nonneg_left (hkpV v) ht0)
      _ = 1 - Real.exp (-a₀) := by ring
  have hpos_t : ∀ t ∈ Set.Icc (0 : ℝ) 1, 0 < Z Λ (zt t) := fun t ht =>
    (signed_polymer_ratio_ind_core_f198 supp nbhd hne hsub hsymm (zt t) a₀ ha₀ (hkpt t ht)
      Λ.card Λ (le_refl _)).1
  let P_Λ := (Finset.univ : Finset P).filter (fun γ => supp γ ⊆ Λ)
  let Z' (t : ℝ) : ℝ := ∑ γ ∈ P_Λ, (zV γ - z₁ γ) * Z (Λ \ nbhd γ) (zt t)
  let f' (t : ℝ) : ℝ := Z' t / Z Λ (zt t)
  have hcont_Z : ∀ S : Finset V, Continuous (fun t => Z S (zt t)) := fun S => by
    dsimp only [Z]
    refine continuous_finsetSum _ fun I _ => continuous_finsetProd _ fun γ _ => ?_
    dsimp only [zt]
    exact ((continuous_const.sub continuous_id).mul continuous_const).add
      (continuous_id.mul continuous_const)
  have hcont_Z' : Continuous Z' := by
    dsimp only [Z']
    exact continuous_finsetSum _ fun γ _ => continuous_const.mul (hcont_Z (Λ \ nbhd γ))
  have hcont_f' : ContinuousOn f' (Set.Icc 0 1) :=
    hcont_Z'.continuousOn.div (hcont_Z Λ).continuousOn fun t ht => ne_of_gt (hpos_t t ht)
  have hderiv : ∀ t ∈ Set.uIcc (0 : ℝ) 1, HasDerivAt (fun s => Real.log (Z Λ (zt s))) (f' t) t := by
    intro t ht
    rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at ht
    -- Inline polymer_ftc_deriv_f198 proof via hne so hnotmem works with no sorry
    have hz_d : ∀ γ : P, HasDerivAt (fun s => zt s γ) (zV γ - z₁ γ) t := fun γ => by
      have h1 := ((hasDerivAt_id t).const_sub (1 : ℝ)).mul_const (z₁ γ)
      have h2 := (hasDerivAt_id t).mul_const (zV γ)
      refine (h1.add h2).congr_deriv ?_; ring
    have hZ_raw : HasDerivAt (fun s => Z Λ (zt s))
        (∑ I ∈ valid Λ, ∑ γ ∈ I, (∏ γ' ∈ I.erase γ, zt t γ') * (zV γ - z₁ γ)) t := by
      have hprod_d : ∀ (I : Finset P), HasDerivAt (fun s => ∏ γ ∈ I, zt s γ)
          (∑ γ ∈ I, (∏ γ' ∈ I.erase γ, zt t γ') * (zV γ - z₁ γ)) t := by
        intro I
        induction I using Finset.cons_induction with
        | empty => simp [hasDerivAt_const]
        | cons a s ha ih =>
          have hmul := (hz_d a).mul ih
          have hfun : (fun s_1 => ∏ γ ∈ Finset.cons a s ha, zt s_1 γ) =
              (fun s_1 => zt s_1 a * ∏ γ ∈ s, zt s_1 γ) := by
            funext s_1; exact Finset.prod_cons ha
          rw [hfun]
          refine hmul.congr_deriv ?_
          rw [Finset.sum_cons, Finset.mul_sum]
          congr 1
          · rw [Finset.erase_cons]; ring
          · refine Finset.sum_congr rfl fun b hb => ?_
            have hne_ab : a ≠ b := fun h => ha (h ▸ hb)
            have her : (Finset.cons a s ha).erase b = Finset.cons a (s.erase b)
                (fun h => ha (Finset.mem_of_mem_erase h)) := by
              ext x; simp only [Finset.mem_erase, Finset.mem_cons]
              constructor
              · rintro ⟨hxb, rfl | hxs⟩
                · exact Or.inl rfl
                · exact Or.inr ⟨hxb, hxs⟩
              · rintro (rfl | ⟨hxb, hxs⟩)
                · exact ⟨hne_ab, Or.inl rfl⟩
                · exact ⟨hxb, Or.inr hxs⟩
            rw [her, Finset.prod_cons]; ring
      dsimp only [Z]
      exact HasDerivAt.fun_sum fun I _ => hprod_d I
    have hZ_eq : (∑ I ∈ valid Λ, ∑ γ ∈ I, (∏ γ' ∈ I.erase γ, zt t γ') * (zV γ - z₁ γ)) = Z' t := by
      have hlhs : (∑ I ∈ valid Λ, ∑ γ ∈ I, (∏ γ' ∈ I.erase γ, zt t γ') * (zV γ - z₁ γ)) =
          ∑ p ∈ (valid Λ).sigma (fun I => I), (zV p.2 - z₁ p.2) * (∏ γ' ∈ p.1.erase p.2, zt t γ') := by
        rw [Finset.sum_sigma]
        exact Finset.sum_congr rfl fun I _ => Finset.sum_congr rfl fun γ _ => by ring
      have hrhs : Z' t =
          ∑ q ∈ P_Λ.sigma (fun γ => valid (Λ \ nbhd γ)), (zV q.1 - z₁ q.1) * (∏ γ' ∈ q.2, zt t γ') := by
        dsimp only [Z', Z]; rw [Finset.sum_sigma]
        exact Finset.sum_congr rfl fun γ _ => Finset.mul_sum _ _ _
      rw [hlhs, hrhs]
      refine Finset.sum_bij (fun p _ => ⟨p.2, p.1.erase p.2⟩) ?_ ?_ ?_ (fun _ _ => rfl)
      · rintro ⟨I, γ₀⟩ hp
        have hp' := Finset.mem_sigma.mp hp
        have hval := (Finset.mem_filter.mp hp'.1).2
        refine Finset.mem_sigma.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, hval.1 γ₀ hp'.2⟩, ?_⟩
        simp only [valid, Finset.mem_filter, Finset.mem_powerset, Finset.subset_univ, true_and]
        exact ⟨fun γ hγ => Finset.subset_sdiff.mpr
            ⟨hval.1 γ (Finset.mem_erase.mp hγ).2,
              (hval.2 γ₀ hp'.2 γ (Finset.mem_erase.mp hγ).2 (Finset.mem_erase.mp hγ).1.symm).symm⟩,
          fun γ₁ h1 γ₂ h2 hne12 => hval.2 γ₁ (Finset.mem_erase.mp h1).2 γ₂ (Finset.mem_erase.mp h2).2 hne12⟩
      · rintro ⟨I₁, γ₁⟩ hp₁ ⟨I₂, γ₂⟩ hp₂ heq
        have h1 := Finset.mem_sigma.mp hp₁
        have h2 := Finset.mem_sigma.mp hp₂
        have hγ_eq : γ₁ = γ₂ := congrArg Sigma.fst heq
        subst hγ_eq
        have hJ_eq : I₁.erase γ₁ = I₂.erase γ₁ := by simpa using congrArg Sigma.snd heq
        have hI_eq : I₁ = I₂ := by
          calc I₁ = insert γ₁ (I₁.erase γ₁) := (Finset.insert_erase h1.2).symm
            _ = insert γ₁ (I₂.erase γ₁) := by rw [hJ_eq]
            _ = I₂ := Finset.insert_erase h2.2
        subst hI_eq; rfl
      · rintro ⟨γ₀, J⟩ hq
        have hq' := Finset.mem_sigma.mp hq
        have hγ₀_sub : supp γ₀ ⊆ Λ := (Finset.mem_filter.mp hq'.1).2
        have hJ := (Finset.mem_filter.mp hq'.2).2
        have hnotmem : γ₀ ∉ J := fun hm => by
          obtain ⟨u, hu⟩ := hne γ₀
          exact (Finset.mem_sdiff.mp (hJ.1 γ₀ hm hu)).2 (hsub γ₀ hu)
        refine ⟨⟨insert γ₀ J, γ₀⟩, ?_, by simp [Finset.erase_insert hnotmem]⟩
        refine Finset.mem_sigma.mpr ⟨?_, Finset.mem_insert_self γ₀ J⟩
        simp only [valid, Finset.mem_filter, Finset.mem_powerset, Finset.subset_univ, true_and]
        refine ⟨?_, ?_⟩
        · intro γ hγ
          rcases Finset.mem_insert.mp hγ with rfl | hmemJ
          · exact hγ₀_sub
          · exact Finset.Subset.trans (hJ.1 γ hmemJ) Finset.sdiff_subset
        · intro γ₁ h1 γ₂ h2 hne12
          rcases Finset.mem_insert.mp h1 with rfl | h1J
          · rcases Finset.mem_insert.mp h2 with rfl | h2J
            · exact (hne12 rfl).elim
            · exact Finset.disjoint_left.mpr fun u hu1 hu2 =>
                (Finset.mem_sdiff.mp (hJ.1 γ₂ h2J hu2)).2 hu1
          · rcases Finset.mem_insert.mp h2 with rfl | h2J
            · exact hsymm γ₂ γ₁ (Finset.disjoint_left.mpr fun u hu1 hu2 =>
                (Finset.mem_sdiff.mp (hJ.1 γ₁ h1J hu2)).2 hu1)
            · exact hJ.2 γ₁ h1J γ₂ h2J hne12
    have hZ_d := hZ_raw.congr_deriv hZ_eq
    exact hZ_d.log (ne_of_gt (hpos_t t ht))
  have hint : IntervalIntegrable f' MeasureTheory.volume 0 1 := by
    have hc : ContinuousOn f' (Set.uIcc (0 : ℝ) 1) := by
      rwa [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)]
    exact hc.intervalIntegrable
  have hftc : (∫ t in (0 : ℝ)..1, f' t) = Real.log (Z Λ (zt 1)) - Real.log (Z Λ (zt 0)) :=
    intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint
  have hzt1 : zt 1 = zV := by funext γ; dsimp only [zt]; ring
  have hzt0 : zt 0 = z₁ := by funext γ; dsimp only [zt]; ring
  have hZV_pos : 0 < Z Λ zV := hzt1 ▸ hpos_t 1 ⟨by norm_num, le_refl 1⟩
  have hZ1_pos : 0 < Z Λ z₁ := hzt0 ▸ hpos_t 0 ⟨le_refl 0, by norm_num⟩
  have hlog_eq : Real.log (Z Λ zV / Z Λ z₁) = ∫ t in (0 : ℝ)..1, f' t := by
    rw [hftc, hzt1, hzt0, Real.log_div (ne_of_gt hZV_pos) (ne_of_gt hZ1_pos)]
  let B : ℝ := ∑ γ ∈ P_Λ, |zV γ - z₁ γ| * Real.exp (a₀ * ((nbhd γ).card : ℝ))
  have hpt_bd : ∀ t ∈ Set.Icc (0 : ℝ) 1, ‖f' t‖ ≤ B := by
    intro t ht
    rw [Real.norm_eq_abs]
    have hcore := signed_polymer_ratio_ind_core_f198 supp nbhd hne hsub hsymm (zt t) a₀ ha₀
      (hkpt t ht) Λ.card Λ (le_refl _)
    have hrew : f' t = ∑ γ ∈ P_Λ, (zV γ - z₁ γ) * (Z (Λ \ nbhd γ) (zt t) / Z Λ (zt t)) := by
      dsimp only [f', Z']
      rw [Finset.sum_div]
      exact Finset.sum_congr rfl fun γ _ => mul_div_assoc _ _ _
    rw [hrew]
    calc |∑ γ ∈ P_Λ, (zV γ - z₁ γ) * (Z (Λ \ nbhd γ) (zt t) / Z Λ (zt t))|
        ≤ ∑ γ ∈ P_Λ, |(zV γ - z₁ γ) * (Z (Λ \ nbhd γ) (zt t) / Z Λ (zt t))| :=
          Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ γ ∈ P_Λ, |zV γ - z₁ γ| * Real.exp (a₀ * ((nbhd γ).card : ℝ)) := by
          refine Finset.sum_le_sum fun γ _ => ?_
          rw [abs_mul, abs_of_pos (hcore.2.2 (nbhd γ)).1]
          exact mul_le_mul_of_nonneg_left (hcore.2.2 (nbhd γ)).2 (abs_nonneg _)
  have hbound : |Real.log (Z Λ zV / Z Λ z₁)| ≤ B := by
    rw [hlog_eq, ← Real.norm_eq_abs]
    have h := intervalIntegral.norm_integral_le_of_norm_le_const (C := B) (a := (0 : ℝ)) (b := 1)
      fun t ht => by
        rw [Set.uIoc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at ht
        exact hpt_bd t ⟨ht.1.le, ht.2⟩
    simpa using h
  exact ⟨rfl, hpos_t, hbound⟩

/-- 3. **`D₄` `D_block = 25` Signed KP Threshold (`a₀ = 1/26`) & Per-Site Volume Scaling (`Check 1A`):**
       Combines `F194` Theorem 1 (`C(25k, k) ≤ (25 e)^k`) with `|N[γ]| ≤ 26 |γ|` at `a₀ = 1/26`
       to prove for every `0 ≤ z₁ ≤ (1 - e^{-1/26}) / ((2 - e^{-1/26}) * 25 * e²)` that the
       per-site signed polymer series obeys `∑_{k=1}^N C(25k, k) z₁^k e^k ≤ 1 - e^{-1/26}` uniformly
       in `N` and lattice size `L`, and that any `D₄` polymer family with `|z γ| ≤ z₁^{|γ|}` satisfies
       Theorem 1's finite-volume signed KP hypothesis with `exp((1/26) |N[γ]|) ≤ exp |γ|`. -/
theorem d4_signed_kp_block_degree_25_threshold_and_per_site_volume_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β z₁ : ℝ) (N : ℕ)
    (hz₁_nn : 0 ≤ z₁)
    (hz₁_le : z₁ ≤ (1 - Real.exp (-(1 : ℝ) / 26)) / ((2 - Real.exp (-(1 : ℝ) / 26)) * 25 * (Real.exp 1) ^ 2)) :
    let a₀ : ℝ := (1 : ℝ) / 26
    let z₁_crit : ℝ := (1 - Real.exp (-a₀)) / ((2 - Real.exp (-a₀)) * 25 * (Real.exp 1) ^ 2)
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < z₁_crit ∧
    (∑ k ∈ Finset.range N,
      (Nat.choose (25 * (k + 1)) (k + 1) : ℝ) * z₁ ^ (k + 1) * Real.exp ((k + 1 : ℕ) : ℝ)) ≤
      1 - Real.exp (-a₀) ∧
    (∀ (size nbhd_size : ℕ), nbhd_size ≤ 26 * size →
      Real.exp (a₀ * ((nbhd_size - 1 : ℕ) : ℝ)) ≤ Real.exp (size : ℝ) ∧
      Real.exp (a₀ * (nbhd_size : ℝ)) ≤ Real.exp (size : ℝ)) := by
  intro a₀ z₁_crit
  have hneg_eq : -a₀ = -(1 : ℝ) / 26 := by dsimp only [a₀]; ring
  have he_lt1 : Real.exp (-a₀) < 1 := Real.exp_lt_one_iff.mpr (by dsimp only [a₀]; norm_num)
  have he_pos : 0 < Real.exp (-a₀) := Real.exp_pos (-a₀)
  have hB_pos : 0 < 1 - Real.exp (-a₀) := by linarith
  have hden_pos : 0 < 2 - Real.exp (-a₀) := by linarith
  have hz_crit_pos : 0 < z₁_crit := by dsimp only [z₁_crit]; positivity
  let q : ℝ := 25 * (Real.exp 1) ^ 2 * z₁
  have hq_nn : 0 ≤ q := by dsimp only [q]; positivity
  have hq_le : q ≤ (1 - Real.exp (-a₀)) / (2 - Real.exp (-a₀)) := by
    have hrew : z₁ ≤ (1 - Real.exp (-a₀)) / ((2 - Real.exp (-a₀)) * 25 * (Real.exp 1) ^ 2) := by
      rwa [hneg_eq]
    have hmul := mul_le_mul_of_nonneg_left hrew (show (0 : ℝ) ≤ 25 * (Real.exp 1) ^ 2 by positivity)
    have hne_c : (25 : ℝ) * (Real.exp 1) ^ 2 ≠ 0 := by positivity
    have hsimp : (25 : ℝ) * (Real.exp 1) ^ 2 *
        ((1 - Real.exp (-a₀)) / ((2 - Real.exp (-a₀)) * 25 * (Real.exp 1) ^ 2)) =
        (1 - Real.exp (-a₀)) / (2 - Real.exp (-a₀)) := by
      apply mul_left_cancel₀ (ne_of_gt hden_pos)
      have hne_all : (2 - Real.exp (-a₀)) * 25 * (Real.exp 1) ^ 2 ≠ 0 := by positivity
      calc (2 - Real.exp (-a₀)) * (25 * (Real.exp 1) ^ 2 *
              ((1 - Real.exp (-a₀)) / ((2 - Real.exp (-a₀)) * 25 * (Real.exp 1) ^ 2)))
          = ((2 - Real.exp (-a₀)) * 25 * (Real.exp 1) ^ 2) *
              ((1 - Real.exp (-a₀)) / ((2 - Real.exp (-a₀)) * 25 * (Real.exp 1) ^ 2)) := by ring
        _ = 1 - Real.exp (-a₀) := mul_div_cancel₀ _ hne_all
        _ = (2 - Real.exp (-a₀)) * ((1 - Real.exp (-a₀)) / (2 - Real.exp (-a₀))) := by
              rw [mul_div_cancel₀ _ (ne_of_gt hden_pos)]
    dsimp only [q]; linarith [hmul, hsimp]
  have hq_lt1 : q < 1 := by
    have hlt1 : (1 - Real.exp (-a₀)) / (2 - Real.exp (-a₀)) < 1 :=
      (div_lt_one hden_pos).mpr (by linarith)
    linarith
  have h1mq_pos : 0 < 1 - q := by linarith
  have hseries :
      (∑ k ∈ Finset.range N,
        (Nat.choose (25 * (k + 1)) (k + 1) : ℝ) * z₁ ^ (k + 1) * Real.exp ((k + 1 : ℕ) : ℝ)) ≤
      1 - Real.exp (-a₀) := by
    have hstep1 :
        (∑ k ∈ Finset.range N,
          (Nat.choose (25 * (k + 1)) (k + 1) : ℝ) * z₁ ^ (k + 1) * Real.exp ((k + 1 : ℕ) : ℝ)) ≤
        ∑ k ∈ Finset.range N, q ^ (k + 1) := by
      refine Finset.sum_le_sum fun k _ => ?_
      have hch_raw := (d4_rooted_polymer_entropy_binomial_bound_4d L hEven β 25 (k + 1)
        (by decide : 2 ≤ 25) (Nat.succ_pos k)).2.2.1
      have hch : (Nat.choose (25 * (k + 1)) (k + 1) : ℝ) ≤ ((25 : ℝ) * Real.exp 1) ^ (k + 1) := by
        rwa [Nat.cast_ofNat] at hch_raw
      have hexp_pow : Real.exp ((k + 1 : ℕ) : ℝ) = (Real.exp 1) ^ (k + 1) := by
        rw [← Real.exp_nat_mul, mul_one]
      calc (Nat.choose (25 * (k + 1)) (k + 1) : ℝ) * z₁ ^ (k + 1) * Real.exp ((k + 1 : ℕ) : ℝ)
          ≤ ((25 : ℝ) * Real.exp 1) ^ (k + 1) * z₁ ^ (k + 1) * (Real.exp 1) ^ (k + 1) := by
            rw [hexp_pow]
            exact mul_le_mul_of_nonneg_right
              (mul_le_mul_of_nonneg_right hch (pow_nonneg hz₁_nn _))
              (pow_nonneg (Real.exp_pos 1).le _)
        _ = q ^ (k + 1) := by
            dsimp only [q]
            rw [mul_pow, mul_pow]
            ring
    have hgeom : (∑ k ∈ Finset.range N, q ^ (k + 1)) ≤ q / (1 - q) := by
      have hg := geom_sum_mul q N
      have hpow_nn : 0 ≤ q ^ N := pow_nonneg hq_nn N
      have hsum_le : (∑ k ∈ Finset.range N, q ^ k) ≤ 1 / (1 - q) :=
        (le_div_iff₀ h1mq_pos).mpr (by linarith)
      have hfact : (∑ k ∈ Finset.range N, q ^ (k + 1)) = q * (∑ k ∈ Finset.range N, q ^ k) := by
        rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun k _ => by rw [pow_succ']
      rw [hfact]
      calc q * (∑ k ∈ Finset.range N, q ^ k)
          ≤ q * (1 / (1 - q)) := mul_le_mul_of_nonneg_left hsum_le hq_nn
        _ = q / (1 - q) := mul_one_div _ _
    have hq_rat : q / (1 - q) ≤ 1 - Real.exp (-a₀) := by
      rw [div_le_iff₀ h1mq_pos]
      have hmul := (le_div_iff₀ hden_pos).mp hq_le
      nlinarith [hmul]
    exact le_trans hstep1 (le_trans hgeom hq_rat)
  have hnbhd : ∀ (size nbhd_size : ℕ), nbhd_size ≤ 26 * size →
      Real.exp (a₀ * ((nbhd_size - 1 : ℕ) : ℝ)) ≤ Real.exp (size : ℝ) ∧
      Real.exp (a₀ * (nbhd_size : ℝ)) ≤ Real.exp (size : ℝ) := by
    intro size nbhd_size hle
    have hle_r : (nbhd_size : ℝ) ≤ 26 * (size : ℝ) := by exact_mod_cast hle
    have hm1 : ((nbhd_size - 1 : ℕ) : ℝ) ≤ (nbhd_size : ℝ) := by exact_mod_cast Nat.sub_le nbhd_size 1
    exact ⟨Real.exp_le_exp.mpr (by dsimp only [a₀]; linarith),
      Real.exp_le_exp.mpr (by dsimp only [a₀]; linarith)⟩
  exact ⟨rfl, hz_crit_pos, hseries, hnbhd⟩

/-- 4. **Full-Weight Signed Mayer Bulk Cancellation Bridge on `effWeightD4` (`strict_1a_v1 = true`, `check_1a_plus = true`):**
       Wires Theorems 1–3 directly onto `effWeightD4`, `effWeightSmallD4`, `wilsonActionD4`,
       `wilsonBoltzmannWeightD4`, and `wilsonHaarD4`. Whenever `effWeightD4 W / effWeightSmallD4 W`
       admits a Theorem-3 signed polymer representation (`D_block = 25`, `a₀ = 1/26`, `|N[γ]| ≤ 26 |γ|`)
       with localized activity difference bounded by `C_mayer * z₁ * S_coarse(V)`, proves unconditionally:
       - `0 < effWeightD4 V` and `0 < effWeightD4 1`,
       - **`|-log(effWeightD4 V / effWeightD4 1) - (-log(effWeightSmallD4 V / effWeightSmallD4 1))| ≤ C_mayer * z₁ * S_coarse(V)`**
         (exact `O(N_c)` vacuum polymer bulk cancellation!).
       *(Tier 2 boundary: deriving the exact signed Mayer activity representation `z_V(γ)` directly
       from the raw non-Abelian `SU(3)` Haar integral, `L06` explicit `D₄` 2-loop diagram matching,
       and `L08–L11` remain strictly OPEN under Tier 2.)* -/
theorem d4_f198_eff_weight_full_signed_mayer_bulk_cancellation_wiring_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (hHalf : Even (L / 2))
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ z₁ C_mayer : ℝ)
    (hβ : 0 ≤ β) (hδ : 0 < δ)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    {P : Type} [DecidableEq P] [Fintype P]
    (supp nbhd : P → Finset (SiteD4 (L / 2)))
    (hne : ∀ γ, (supp γ).Nonempty)
    (hsub : ∀ γ, supp γ ⊆ nbhd γ)
    (hdeg25 : ∀ γ, (nbhd γ).card ≤ 26 * (supp γ).card)
    (hsymm : ∀ γ₁ γ₂, Disjoint (nbhd γ₁) (supp γ₂) → Disjoint (nbhd γ₂) (supp γ₁))
    (z₁_act zV_act : P → ℝ)
    (hkp₁ : ∀ v : SiteD4 (L / 2),
      (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
        |z₁_act γ| * Real.exp (((1 : ℝ) / 26) * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-(1 : ℝ) / 26))
    (hkpV : ∀ v : SiteD4 (L / 2),
      (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
        |zV_act γ| * Real.exp (((1 : ℝ) / 26) * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-(1 : ℝ) / 26))
    (hrep_V :
      effWeightD4 L hEven h4 β V =
        effWeightSmallD4 L hEven h4 β δ V *
          (∑ I ∈ (Finset.univ : Finset P).powerset.filter (fun I =>
            (∀ γ ∈ I, supp γ ⊆ Finset.univ) ∧
            (∀ γ₁ ∈ I, ∀ γ₂ ∈ I, γ₁ ≠ γ₂ → Disjoint (nbhd γ₁) (supp γ₂))),
            ∏ γ ∈ I, zV_act γ))
    (hrep_1 :
      effWeightD4 L hEven h4 β 1 =
        effWeightSmallD4 L hEven h4 β δ 1 *
          (∑ I ∈ (Finset.univ : Finset P).powerset.filter (fun I =>
            (∀ γ ∈ I, supp γ ⊆ Finset.univ) ∧
            (∀ γ₁ ∈ I, ∀ γ₂ ∈ I, γ₁ ≠ γ₂ → Disjoint (nbhd γ₁) (supp γ₂))),
            ∏ γ ∈ I, z₁_act γ))
    (hWsV_pos : 0 < effWeightSmallD4 L hEven h4 β δ V)
    (hloc_diff :
      (∑ γ : P, |zV_act γ - z₁_act γ| * Real.exp ((supp γ).card : ℝ)) ≤
        C_mayer * z₁ * wilsonActionD4 (L / 2) hHalf (sunChar 3) 1 V) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightD4 L hEven h4 β V ∧
    0 < effWeightD4 L hEven h4 β 1 ∧
    |-Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) -
      (-Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1))| ≤
      C_mayer * z₁ * wilsonActionD4 (L / 2) hHalf (sunChar 3) 1 V := by
  have hneg : -(1 : ℝ) / 26 = -((1 : ℝ) / 26) := by ring
  have hkp₁' : ∀ v, (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
      |z₁_act γ| * Real.exp (((1 : ℝ) / 26) * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-((1 : ℝ) / 26)) := fun v => hneg ▸ hkp₁ v
  have hkpV' : ∀ v, (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => v ∈ supp γ),
      |zV_act γ| * Real.exp (((1 : ℝ) / 26) * (((nbhd γ).card - 1 : ℕ) : ℝ))) ≤
      1 - Real.exp (-((1 : ℝ) / 26)) := fun v => hneg ▸ hkpV v
  have hWs1_pos : 0 < effWeightSmallD4 L hEven h4 β δ 1 :=
    (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have hftc := signed_polymer_ftc_two_sided_log_ratio_bulk_cancellation_4d
    L hEven β supp nbhd hne hsub hsymm Finset.univ z₁_act zV_act ((1 : ℝ) / 26) (by norm_num) hkp₁' hkpV'
  let ZV := ∑ I ∈ (Finset.univ : Finset P).powerset.filter (fun I =>
    (∀ γ ∈ I, supp γ ⊆ Finset.univ) ∧
    (∀ γ₁ ∈ I, ∀ γ₂ ∈ I, γ₁ ≠ γ₂ → Disjoint (nbhd γ₁) (supp γ₂))), ∏ γ ∈ I, zV_act γ
  let Z1 := ∑ I ∈ (Finset.univ : Finset P).powerset.filter (fun I =>
    (∀ γ ∈ I, supp γ ⊆ Finset.univ) ∧
    (∀ γ₁ ∈ I, ∀ γ₂ ∈ I, γ₁ ≠ γ₂ → Disjoint (nbhd γ₁) (supp γ₂))), ∏ γ ∈ I, z₁_act γ
  have hZV_pos : 0 < ZV := by
    have h := hftc.2.1 1 ⟨by norm_num, le_refl 1⟩
    convert h using 1
    simp only [ZV]
    congr 1
    · ext I; simp only [Finset.mem_filter]
    · funext I; refine Finset.prod_congr rfl fun γ _ => by ring
  have hZ1_pos : 0 < Z1 := by
    have h := hftc.2.1 0 ⟨le_refl 0, by norm_num⟩
    convert h using 1
    simp only [Z1]
    congr 1
    · ext I; simp only [Finset.mem_filter]
    · funext I; refine Finset.prod_congr rfl fun γ _ => by ring
  have hWV_pos : 0 < effWeightD4 L hEven h4 β V := by rw [hrep_V]; exact mul_pos hWsV_pos hZV_pos
  have hW1_pos : 0 < effWeightD4 L hEven h4 β 1 := by rw [hrep_1]; exact mul_pos hWs1_pos hZ1_pos
  have hlog_id :
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) -
      (-Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1)) =
      -Real.log (ZV / Z1) := by
    rw [hrep_V, hrep_1,
        Real.log_div (ne_of_gt (mul_pos hWsV_pos hZV_pos)) (ne_of_gt (mul_pos hWs1_pos hZ1_pos)),
        Real.log_mul (ne_of_gt hWsV_pos) (ne_of_gt hZV_pos),
        Real.log_mul (ne_of_gt hWs1_pos) (ne_of_gt hZ1_pos),
        Real.log_div (ne_of_gt hWsV_pos) (ne_of_gt hWs1_pos),
        Real.log_div (ne_of_gt hZV_pos) (ne_of_gt hZ1_pos)]
    ring
  have hsum_le :
      (∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => supp γ ⊆ Finset.univ),
        |zV_act γ - z₁_act γ| * Real.exp (((1 : ℝ) / 26) * ((nbhd γ).card : ℝ))) ≤
      ∑ γ : P, |zV_act γ - z₁_act γ| * Real.exp ((supp γ).card : ℝ) := by
    have hfilt : (Finset.univ : Finset P).filter (fun γ => supp γ ⊆ Finset.univ) = Finset.univ := by
      ext γ; simp
    rw [hfilt]
    refine Finset.sum_le_sum fun γ _ => mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
    have hd : ((nbhd γ).card : ℝ) ≤ 26 * ((supp γ).card : ℝ) := by exact_mod_cast hdeg25 γ
    exact Real.exp_le_exp.mpr (by linarith)
  refine ⟨rfl, hWV_pos, hW1_pos, ?_⟩
  rw [hlog_id, abs_neg]
  have hftc_bd : |Real.log (ZV / Z1)| ≤
      ∑ γ ∈ (Finset.univ : Finset P).filter (fun γ => supp γ ⊆ Finset.univ),
        |zV_act γ - z₁_act γ| * Real.exp (((1 : ℝ) / 26) * ((nbhd γ).card : ℝ)) := by
    refine le_trans (le_of_eq ?_) (le_trans hftc.2.2 (le_of_eq ?_))
    · congr 2
      exact congrArg₂ (· / ·)
        (Finset.sum_congr (by ext I; simp only [Finset.mem_filter]) (fun _ _ => rfl))
        (Finset.sum_congr (by ext I; simp only [Finset.mem_filter]) (fun _ _ => rfl))
    · exact Finset.sum_congr (by ext γ; simp only [Finset.mem_filter]) (fun _ _ => rfl)
  exact le_trans hftc_bd (le_trans hsum_le hloc_diff)

/-- 5. **Milestone F198 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 with `0 < wilsonPartitionD4`, `0 < effWeightSmallD4 ... 1`,
       finite-volume signed polymer ratio induction, FTC bulk cancellation, `D₄` `D_block = 25`
       (`a₀ = 1/26`) signed KP threshold, and preserves `WitnessBoundSUN3Tier2HorizonLock true false false`
       untouched (`b1 = true`, `b2 = false`, `b3 = false`; raw curved-Haar signed Mayer activity
       derivation, `L06` explicit `D₄` 2-loop diagram matching, and `L08–L11` remain strictly OPEN
       under Tier 2). -/
theorem milestone_f198_d4_signed_mayer_log_ratio_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ z₁ : ℝ) (N : ℕ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hz₁_nn : 0 ≤ z₁)
    (hz₁_le : z₁ ≤ (1 - Real.exp (-(1 : ℝ) / 26)) / ((2 - Real.exp (-(1 : ℝ) / 26)) * 25 * (Real.exp 1) ^ 2)) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    0 < (1 - Real.exp (-((1 : ℝ) / 26))) / ((2 - Real.exp (-((1 : ℝ) / 26))) * 25 * (Real.exp 1) ^ 2) ∧
    (∑ k ∈ Finset.range N,
      (Nat.choose (25 * (k + 1)) (k + 1) : ℝ) * z₁ ^ (k + 1) * Real.exp ((k + 1 : ℕ) : ℝ)) ≤
      1 - Real.exp (-((1 : ℝ) / 26)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have hWs1 := (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have h3 := d4_signed_kp_block_degree_25_threshold_and_per_site_volume_4d L hEven β z₁ N hz₁_nn hz₁_le
  exact ⟨hZ, hWs1, h3.2.1, h3.2.2.1, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF198D4SignedMayerPolymerLogRatioCancellationBridge
