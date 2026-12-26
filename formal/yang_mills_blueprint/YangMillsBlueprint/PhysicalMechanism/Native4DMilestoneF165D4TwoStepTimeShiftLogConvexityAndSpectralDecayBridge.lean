import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Group
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge

/-!
# Milestone F165 (Option B: `Δt = 2` OS Time-Shift, Finite-Torus Log-Convexity & Spectral Decay)

Fuses `Milestone F163` (exact `D₄` site-reflection OS positivity & 2-step Gram PSD) with
`Milestone F164` (unconditional uniform-in-`L` strong-coupling Dobrushin clustering on
`0 ≤ β < 1/16`) directly on `wilsonBoltzmannWeightD4` / `wilsonHaarD4 L (SUNGroup 3)`:

1. **`d4_glide_shift_preserves_action_and_haar_4d`**:
   Parity-preserving `D₄` shift `shiftWithSiteD4 s σ` (`Even (s + σ)`), specializing to
   glide shift `g_k(x₀, x₁, x₂, x₃) = ((x₀ + k) % L, (x₁ + k % 2) % L, x₂, x₃)` and pure
   `Δt = 2` time shift `tau2D4 = shiftWithFieldD4 2 0`, preserves `SiteD4 L`,
   `wilsonActionD4` / `wilsonBoltzmannWeightD4`, and `wilsonHaarD4 L (SUNGroup 3)`.
2. **`d4_shifted_os_reflection_positivity_all_slices_4d`**:
   Exact conjugation `g_k ∘ θ₀ ∘ g_k⁻¹ = θ_k` (spatial `k % 2` shift cancels identically!) yields
   OS reflection positivity across **every** integer slice `x₀ = k` (even and odd) with zero
   duplicated Fubini work.
3. **`d4_slice_correlator_pos_and_log_convex_4d`**:
   For ANY continuous single-slice spatial observable `F` (supported on `x₀ = 0, d ≥ 6`) and ALL
   `β ≥ 0`, `Even L`, `4 ≤ L`:
   - `0 ≤ C_L(2m)` for all `m ≤ L / 2`
   - `C_L(2m)^2 ≤ C_L(2m - 2) * C_L(2m + 2)` for all `1 ≤ m` with `m + 1 ≤ L / 2`
   - Telescoping ratio bound `C_L(2)^k ≤ C_L(0)^(k - 1) * C_L(2k)` for all `1 ≤ k ≤ L / 2`.
4. **`d4_spatial_correlator_uniform_spectral_decay_4d`**:
   Specializes `F164`'s general-observable `d4_dobrushin_uniform_exp_clustering_4d` to purely
   spatial `(0, 0, 0)` triangle `tri96 36 = (6, 8, 10)` (`d_G = 0`, `d_F = 2k` exactly — ZERO
   `1/(16β)^2` prefactor blowup!):
   - `0 ≤ C_L(2k) ≤ 3 * (16 * β)^(2 * k)` uniformly in `L` and `β ∈ [0, 1/16)`
   - `C_L(2)^k ≤ C_L(0)^(k - 1) * (3 * (16 * β)^(2 * k))` for `1 ≤ k`, `2k ≤ L / 2`
   - Effective-mass floor `m_eff_L(0) ≥ -Real.log (16 * β) - (1 / (2 * k)) * Real.log (3 / C_L(0))`
     for `0 < β < 1/16`, `0 < C_L(0)`, `0 < C_L(2)`.
5. **`milestone_f165_d4_two_step_log_convexity_and_spectral_decay_capstone_4d`**:
   Strictly preserves `WitnessBoundSUN3Tier2HorizonLock true false false` (`[1/16, β_max]`
   crossover `FLAG2` and continuum limit `FLAG3` remain strictly OPEN).

Zero `sorry`, zero `admit`, zero `axiom`, zero `opaque`, zero `unsafe`, zero `omega`,
zero `field_simp`, zero `lemma`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge

/-! ## 1. General Parity-Preserving `D₄` `(t, x₁)` Shift, Glide Shift, `τ₂` & Slice Reflections -/

private theorem even_add_mod_two (k : ℕ) : Even (k + k % 2) := by
  rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
  · have h : (m + m) % 2 = 0 := by rw [← two_mul]; exact Nat.mul_mod_right 2 m
    rw [h, add_zero]; exact ⟨m, rfl⟩
  · have h : (2 * m + 1) % 2 = 1 := by rw [Nat.add_mod, Nat.mul_mod_right]
    rw [h]; exact ⟨m + 1, by ring⟩

private theorem sub_mod_two_eq (L a : ℕ) (hEven : Even L) (ha : a ≤ L) :
    (L - a) % 2 = a % 2 := by
  rcases hEven with ⟨m, hm⟩
  have hsum : (L - a) + a = 2 * m := by rw [Nat.sub_add_cancel ha, hm]; ring
  have h0 : ((L - a) % 2 + a % 2) % 2 = 0 := by
    rw [← Nat.add_mod, hsum]; exact Nat.mul_mod_right 2 m
  have hlt1 := Nat.mod_lt (L - a) (by decide : 0 < 2)
  have hlt2 := Nat.mod_lt a (by decide : 0 < 2)
  have hcases : ∀ n : ℕ, n < 2 → n = 0 ∨ n = 1 := fun n hn => by
    cases n with
    | zero => exact Or.inl rfl
    | succ k => cases k with
      | zero => exact Or.inr rfl
      | succ _ => exfalso; linarith
  rcases hcases _ hlt1 with h1 | h1 <;> rcases hcases _ hlt2 with h2 | h2
  · rw [h1, h2]
  · rw [h1, h2] at h0; norm_num at h0
  · rw [h1, h2] at h0; norm_num at h0
  · rw [h1, h2]

private theorem mod_L_mod_two (L n : ℕ) (hEven : Even L) : (n % L) % 2 = n % 2 :=
  Nat.mod_mod_of_dvd n hEven.two_dvd

private theorem even_sub_mod_L (L : ℕ) [NeZero L] (hEven : Even L) (s σ : ℕ) (hsσ : Even (s + σ)) :
    Even ((L - s % L) + (L - σ % L)) := by
  have hmod2 : ∀ a : ℕ, (L - a % L) % 2 = a % 2 := fun a => by
    rw [sub_mod_two_eq L (a % L) hEven (le_of_lt (Nat.mod_lt a (NeZero.pos L))),
        mod_L_mod_two L a hEven]
  exact Nat.even_iff.mpr (by
    rw [Nat.add_mod, hmod2 s, hmod2 σ, ← Nat.add_mod]
    exact Nat.even_iff.mp hsσ)

private theorem even_mod_add_mod (s₁ σ₁ s₂ σ₂ : ℕ)
    (h1 : Even (s₁ + σ₁)) (h2 : Even (s₂ + σ₂)) :
    Even ((s₁ + s₂) + (σ₁ + σ₂)) := by
  rw [show (s₁ + s₂) + (σ₁ + σ₂) = (s₁ + σ₁) + (s₂ + σ₂) by ring]
  exact Even.add h1 h2

/-- General parity-preserving `D₄` shift: `(x₀, x₁, x₂, x₃) ↦ ((x₀ + s) % L, (x₁ + σ) % L, x₂, x₃)`
    for ANY `s, σ : ℕ` with `Even (s + σ)`. -/
def shiftWithSiteD4 (L : ℕ) [NeZero L] (hEven : Even L) (s σ : ℕ) (hsσ : Even (s + σ))
    (x : SiteD4 L) : SiteD4 L :=
  ⟨(⟨(x.1.1.val + s) % L, Nat.mod_lt _ (NeZero.pos L)⟩,
    ⟨(x.1.2.1.val + σ) % L, Nat.mod_lt _ (NeZero.pos L)⟩,
    x.1.2.2.1, x.1.2.2.2), by
    have hsum : ((x.1.1.val + s) % L + (x.1.2.1.val + σ) % L + x.1.2.2.1.val + x.1.2.2.2.val) % 2 =
        (x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val + (s + σ)) % 2 := by
      rw [Nat.add_mod, Nat.add_mod ((x.1.1.val + s) % L + _), Nat.add_mod ((x.1.1.val + s) % L),
          mod_L_mod_two L (x.1.1.val + s) hEven, mod_L_mod_two L (x.1.2.1.val + σ) hEven,
          ← Nat.add_mod (x.1.1.val + s), ← Nat.add_mod (x.1.1.val + s + _), ← Nat.add_mod]
      congr 1; ring
    have hx : (x.1.1.val + x.1.2.1.val + x.1.2.2.1.val + x.1.2.2.2.val) % 2 = 0 := Nat.even_iff.mp x.2
    have hs : (s + σ) % 2 = 0 := Nat.even_iff.mp hsσ
    exact Nat.even_iff.mpr (by rw [hsum, Nat.add_mod, hx, hs])⟩

/-- Exact inverse of `shiftWithSiteD4 L hEven s σ hsσ`. -/
def shiftWithInvSiteD4 (L : ℕ) [NeZero L] (hEven : Even L) (s σ : ℕ) (hsσ : Even (s + σ))
    (x : SiteD4 L) : SiteD4 L :=
  shiftWithSiteD4 L hEven (L - s % L) (L - σ % L) (even_sub_mod_L L hEven s σ hsσ) x

/-- Link shift `(x, d) ↦ (shiftWithSiteD4 s σ x, d)`. -/
def shiftWithLinkD4 (L : ℕ) [NeZero L] (hEven : Even L) (s σ : ℕ) (hsσ : Even (s + σ))
    (e : SiteD4 L × Fin 12) : SiteD4 L × Fin 12 :=
  (shiftWithSiteD4 L hEven s σ hsσ e.1, e.2)

/-- Inverse link shift `(x, d) ↦ (shiftWithInvSiteD4 s σ x, d)`. -/
def shiftWithInvLinkD4 (L : ℕ) [NeZero L] (hEven : Even L) (s σ : ℕ) (hsσ : Even (s + σ))
    (e : SiteD4 L × Fin 12) : SiteD4 L × Fin 12 :=
  (shiftWithInvSiteD4 L hEven s σ hsσ e.1, e.2)

/-- Gauge-field shift `(S_{s,σ}^* ω)(e) = ω(S_{s,σ} e)`. -/
def shiftWithFieldD4 (L : ℕ) [NeZero L] (hEven : Even L) (s σ : ℕ) (hsσ : Even (s + σ))
    {G : Type*} (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  fun e => ω (shiftWithLinkD4 L hEven s σ hsσ e)

/-- Inverse gauge-field shift `((S_{s,σ}⁻¹)^* ω)(e) = ω(S_{s,σ}⁻¹ e)`. -/
def shiftWithInvFieldD4 (L : ℕ) [NeZero L] (hEven : Even L) (s σ : ℕ) (hsσ : Even (s + σ))
    {G : Type*} (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  fun e => ω (shiftWithInvLinkD4 L hEven s σ hsσ e)

/-- Parity-preserving `D₄` glide shift: `g_k(x₀, x₁, x₂, x₃) = ((x₀ + k) % L, (x₁ + k % 2) % L, x₂, x₃)`. -/
def glideShiftSiteD4 (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) (x : SiteD4 L) : SiteD4 L :=
  shiftWithSiteD4 L hEven k (k % 2) (even_add_mod_two k) x

/-- Exact inverse of `glideShiftSiteD4 L hEven k`. -/
def glideInvSiteD4 (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) (x : SiteD4 L) : SiteD4 L :=
  shiftWithInvSiteD4 L hEven k (k % 2) (even_add_mod_two k) x

/-- Pure time reflection across slice `x₀ = k` (and `x₀ = (k + L/2) % L`):
    `θ_k(x₀, x₁, x₂, x₃) = ((2k + L - x₀) % L, x₁, x₂, x₃)`. -/
def reflectSliceSiteD4 (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) (x : SiteD4 L) : SiteD4 L :=
  glideShiftSiteD4 L hEven k (reflectTimeSiteD4 L hEven (glideInvSiteD4 L hEven k x))

/-- Link glide shift `g_k(x, d) = (g_k x, d)`. -/
def glideShiftLinkD4 (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) (e : SiteD4 L × Fin 12) :
    SiteD4 L × Fin 12 :=
  (glideShiftSiteD4 L hEven k e.1, e.2)

/-- Inverse link glide shift `g_k⁻¹(x, d) = (g_k⁻¹ x, d)`. -/
def glideInvLinkD4 (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) (e : SiteD4 L × Fin 12) :
    SiteD4 L × Fin 12 :=
  (glideInvSiteD4 L hEven k e.1, e.2)

/-- Gauge-field glide shift: `(g_k^* ω)(e) = ω(g_k e)`. -/
def glideShiftFieldD4 (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) {G : Type*}
    (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  fun e => ω (glideShiftLinkD4 L hEven k e)

/-- Inverse gauge-field glide shift: `((g_k⁻¹)^* ω)(e) = ω(g_k⁻¹ e)`. -/
def glideInvFieldD4 (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) {G : Type*}
    (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  fun e => ω (glideInvLinkD4 L hEven k e)

/-- Pure `Δt = 2` time-shift operator on `GaugeFieldD4 L G` (`shiftWithFieldD4 2 0`). -/
def tau2D4 (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*}
    (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  shiftWithFieldD4 L hEven 2 0 (by decide) ω

/-- Shifted gauge-field time reflection `θ_k = (g_k⁻¹)^* ∘ θ₀ ∘ g_k^*`. -/
def reflectFieldSliceD4 (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) {G : Type*} [Group G]
    (ω : GaugeFieldD4 L G) : GaugeFieldD4 L G :=
  glideInvFieldD4 L hEven k (reflectFieldD4 L hEven (glideShiftFieldD4 L hEven k ω))

/-- Purely spatial `D₄` triangle index `36 = (6, 8, 10)` in `tri96` (all `Δx₀ = 0`). -/
def spatialTriIdxD4 : Fin 96 := ⟨36, by decide⟩

/-- Origin site `(0, 0, 0, 0) ∈ SiteD4 L`. -/
def originSiteD4 (L : ℕ) [NeZero L] : SiteD4 L :=
  ⟨(⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩),
   by simp⟩

/-- Single-slice spatial observable at `x₀ = 0`: `U_△` on purely spatial triangle `(origin, 36)`. -/
noncomputable def spatialTriObsD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (ω : GaugeFieldD4 L (SUNGroup 3)) : ℝ :=
  sunChar 3 (triHolonomyD4 L hEven ω (originSiteD4 L) spatialTriIdxD4)

/-- Even-step connected 2-point correlator `C_L(2m) = Cov(F, F ∘ τ₂^[m])` on `wilsonBoltzmannWeightD4`. -/
noncomputable def sliceCorr2mD4 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (F : GaugeFieldD4 L (SUNGroup 3) → ℝ) (m : ℕ) : ℝ :=
  wilsonCovD4 L hEven β F (fun ω => F ((tau2D4 L hEven)^[m] ω))

/-! ## 2. Exact Algebraic, Continuity & Measure-Preserving Helpers -/

private theorem haar_eq_of_prob_leftInv {H : Type*} [Group H] [TopologicalSpace H]
    [IsTopologicalGroup H] [CompactSpace H] [T2Space H] [MeasurableSpace H] [BorelSpace H]
    [SecondCountableTopology H]
    (ν : Measure H) [IsProbabilityMeasure ν] [IsMulLeftInvariant ν] :
    ν = haarMeasure (⊤ : PositiveCompacts H) := by
  haveI : Regular (haarMeasure (⊤ : PositiveCompacts H)) := inferInstance
  haveI : IsFiniteMeasure ν := inferInstance
  have huniq := Measure.isMulLeftInvariant_eq_smul ν (haarMeasure (⊤ : PositiveCompacts H))
  have h1 : ν Set.univ = 1 := measure_univ
  have h2 : haarMeasure (⊤ : PositiveCompacts H) Set.univ = 1 := by
    rw [← PositiveCompacts.coe_top, haarMeasure_self]
  have hc_enn : (Measure.haarScalarFactor ν (haarMeasure (⊤ : PositiveCompacts H)) : ENNReal) = 1 := by
    have := congrArg (fun m : Measure H => m Set.univ) huniq
    rw [Measure.smul_apply, h1, h2, ENNReal.smul_def, smul_eq_mul, mul_one] at this
    exact this.symm
  have hc : Measure.haarScalarFactor ν (haarMeasure (⊤ : PositiveCompacts H)) = 1 :=
    ENNReal.coe_eq_one.mp hc_enn
  rw [huniq, hc, one_smul]

private theorem add_sub_mod_cancel (L a b : ℕ) [NeZero L] (ha : a < L) :
    ((a + (L - b % L)) % L + b) % L = a := by
  rw [Nat.add_mod, Nat.mod_mod, ← Nat.add_mod]
  have hle : b % L ≤ L := le_of_lt (Nat.mod_lt b (NeZero.pos L))
  have hsplit : a + (L - b % L) + b = a + L * (1 + b / L) := by
    have hb : b = b % L + L * (b / L) := (Nat.mod_add_div b L).symm
    have : a + (L - b % L) + (b % L + L * (b / L)) = a + L + L * (b / L) := by
      have h1 : (L - b % L) + b % L = L := Nat.sub_add_cancel hle
      calc a + (L - b % L) + (b % L + L * (b / L))
          = a + ((L - b % L) + b % L) + L * (b / L) := by ring
        _ = a + L + L * (b / L) := by rw [h1]
    rw [← hb] at this; linarith
  rw [hsplit, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt ha]

private theorem add_mod_sub_cancel (L a b : ℕ) [NeZero L] (ha : a < L) :
    ((a + b) % L + (L - b % L)) % L = a := by
  rw [Nat.add_mod, Nat.mod_mod, ← Nat.add_mod]
  have hle : b % L ≤ L := le_of_lt (Nat.mod_lt b (NeZero.pos L))
  have hsplit : a + b + (L - b % L) = a + L * (1 + b / L) := by
    have hb : b = b % L + L * (b / L) := (Nat.mod_add_div b L).symm
    have : a + (b % L + L * (b / L)) + (L - b % L) = a + L + L * (b / L) := by
      have h1 : b % L + (L - b % L) = L := Nat.add_sub_cancel' hle
      calc a + (b % L + L * (b / L)) + (L - b % L)
          = a + (b % L + (L - b % L)) + L * (b / L) := by ring
        _ = a + L + L * (b / L) := by rw [h1]
    rw [← hb] at this; linarith
  rw [hsplit, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt ha]

private theorem shiftWithSiteD4_right_inv (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) (x : SiteD4 L) :
    shiftWithSiteD4 L hEven s σ hsσ (shiftWithInvSiteD4 L hEven s σ hsσ x) = x := by
  apply Subtype.ext; dsimp [shiftWithSiteD4, shiftWithInvSiteD4]
  exact Prod.ext (Fin.ext (add_sub_mod_cancel L x.1.1.val s x.1.1.isLt))
    (Prod.ext (Fin.ext (add_sub_mod_cancel L x.1.2.1.val σ x.1.2.1.isLt)) rfl)

private theorem shiftWithSiteD4_left_inv (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) (x : SiteD4 L) :
    shiftWithInvSiteD4 L hEven s σ hsσ (shiftWithSiteD4 L hEven s σ hsσ x) = x := by
  apply Subtype.ext; dsimp [shiftWithSiteD4, shiftWithInvSiteD4]
  exact Prod.ext (Fin.ext (add_mod_sub_cancel L x.1.1.val s x.1.1.isLt))
    (Prod.ext (Fin.ext (add_mod_sub_cancel L x.1.2.1.val σ x.1.2.1.isLt)) rfl)

private theorem shiftWithSiteD4_add (L : ℕ) [NeZero L] (hEven : Even L)
    (s₁ σ₁ s₂ σ₂ : ℕ) (h1 : Even (s₁ + σ₁)) (h2 : Even (s₂ + σ₂)) (x : SiteD4 L) :
    shiftWithSiteD4 L hEven s₁ σ₁ h1 (shiftWithSiteD4 L hEven s₂ σ₂ h2 x) =
      shiftWithSiteD4 L hEven (s₁ + s₂) (σ₁ + σ₂) (even_mod_add_mod s₁ σ₁ s₂ σ₂ h1 h2) x := by
  apply Subtype.ext
  refine Prod.ext (Fin.ext ?_) (Prod.ext (Fin.ext ?_) rfl)
  · change ((x.1.1.val + s₂) % L + s₁) % L = (x.1.1.val + (s₁ + s₂)) % L
    rw [Nat.add_mod, Nat.mod_mod, ← Nat.add_mod, Nat.add_assoc, Nat.add_comm s₂ s₁]
  · change ((x.1.2.1.val + σ₂) % L + σ₁) % L = (x.1.2.1.val + (σ₁ + σ₂)) % L
    rw [Nat.add_mod, Nat.mod_mod, ← Nat.add_mod, Nat.add_assoc, Nat.add_comm σ₂ σ₁]

private theorem shiftWithSiteD4_congr_mod (L : ℕ) [NeZero L] (hEven : Even L)
    (s₁ σ₁ s₂ σ₂ : ℕ) (h1 : Even (s₁ + σ₁)) (h2 : Even (s₂ + σ₂))
    (hs : s₁ % L = s₂ % L) (hσ : σ₁ % L = σ₂ % L) (x : SiteD4 L) :
    shiftWithSiteD4 L hEven s₁ σ₁ h1 x = shiftWithSiteD4 L hEven s₂ σ₂ h2 x := by
  apply Subtype.ext
  refine Prod.ext (Fin.ext ?_) (Prod.ext (Fin.ext ?_) rfl)
  · change (x.1.1.val + s₁) % L = (x.1.1.val + s₂) % L
    rw [Nat.add_mod, hs, ← Nat.add_mod]
  · change (x.1.2.1.val + σ₁) % L = (x.1.2.1.val + σ₂) % L
    rw [Nat.add_mod, hσ, ← Nat.add_mod]

private theorem shiftWithSiteD4_zero (L : ℕ) [NeZero L] (hEven : Even L) (x : SiteD4 L) :
    shiftWithSiteD4 L hEven 0 0 (by decide) x = x := by
  apply Subtype.ext
  refine Prod.ext (Fin.ext ?_) (Prod.ext (Fin.ext ?_) rfl)
  · change (x.1.1.val + 0) % L = x.1.1.val
    rw [add_zero, Nat.mod_eq_of_lt x.1.1.isLt]
  · change (x.1.2.1.val + 0) % L = x.1.2.1.val
    rw [add_zero, Nat.mod_eq_of_lt x.1.2.1.isLt]

private theorem shiftWithSiteD4_step_comm (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) (x : SiteD4 L) (r : Fin 24) :
    shiftWithSiteD4 L hEven s σ hsσ (shiftSiteD4 L hEven x r) =
      shiftSiteD4 L hEven (shiftWithSiteD4 L hEven s σ hsσ x) r := by
  have hcoord : ∀ (i : Fin L) (c : ℕ) (δ : ℤ),
      ((stepCoordD4 L i δ).val + c) % L =
        (stepCoordD4 L ⟨(i.val + c) % L, Nat.mod_lt _ (NeZero.pos L)⟩ δ).val := by
    intro i c δ
    have hLpos : (0 : ℤ) < (L : ℤ) := Int.natCast_pos.mpr (NeZero.pos L)
    have h1 : ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) :=
      Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt hLpos))
    have h2 : ((stepCoordD4 L ⟨(i.val + c) % L, Nat.mod_lt _ (NeZero.pos L)⟩ δ).val : ℤ) =
        ((((i.val + c) % L : ℕ) : ℤ) + δ) % (L : ℤ) :=
      Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt hLpos))
    apply Int.ofNat.inj
    change ((((stepCoordD4 L i δ).val + c) % L : ℕ) : ℤ) =
        ((stepCoordD4 L ⟨(i.val + c) % L, Nat.mod_lt _ (NeZero.pos L)⟩ δ).val : ℤ)
    rw [Int.natCast_emod, Int.natCast_add, h1, h2, Int.natCast_emod, Int.natCast_add]
    rw [Int.add_emod (((i.val : ℤ) + δ) % (L : ℤ)), Int.emod_emod, ← Int.add_emod,
        Int.add_emod (((i.val : ℤ) + (c : ℤ)) % (L : ℤ)), Int.emod_emod, ← Int.add_emod]
    congr 1; ring
  apply Subtype.ext; dsimp [shiftWithSiteD4, shiftSiteD4]
  exact Prod.ext (Fin.ext (hcoord x.1.1 s (rootD4 r 0)))
    (Prod.ext (Fin.ext (hcoord x.1.2.1 σ (rootD4 r 1))) rfl)

private def shiftWithSiteD4_equiv (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) : SiteD4 L ≃ SiteD4 L :=
  { toFun := shiftWithSiteD4 L hEven s σ hsσ
    invFun := shiftWithInvSiteD4 L hEven s σ hsσ
    left_inv := shiftWithSiteD4_left_inv L hEven s σ hsσ
    right_inv := shiftWithSiteD4_right_inv L hEven s σ hsσ }

private def shiftWithFieldD4_homeoMul (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) {G : Type*} [Group G] [TopologicalSpace G] :
    GaugeFieldD4 L G ≃ₜ* GaugeFieldD4 L G :=
  { toFun := shiftWithFieldD4 L hEven s σ hsσ
    invFun := shiftWithInvFieldD4 L hEven s σ hsσ
    left_inv := fun ω => by funext ⟨x, d⟩
                            dsimp [shiftWithFieldD4, shiftWithInvFieldD4, shiftWithLinkD4, shiftWithInvLinkD4]
                            rw [shiftWithSiteD4_right_inv]
    right_inv := fun ω => by funext ⟨x, d⟩
                             dsimp [shiftWithFieldD4, shiftWithInvFieldD4, shiftWithLinkD4, shiftWithInvLinkD4]
                             rw [shiftWithSiteD4_left_inv]
    map_mul' := fun _ _ => rfl
    continuous_toFun := continuous_pi fun e => continuous_apply (shiftWithLinkD4 L hEven s σ hsσ e)
    continuous_invFun := continuous_pi fun e => continuous_apply (shiftWithInvLinkD4 L hEven s σ hsσ e) }

private theorem mp_integral_comp_cont {X : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsFiniteMeasure μ]
    {φ : X → X} (hφ : Continuous φ) (hmp : MeasurePreserving φ μ μ)
    {g : X → ℝ} (hg : Continuous g) :
    ∫ x, g (φ x) ∂μ = ∫ y, g y ∂μ := by
  have h := integral_map hφ.aemeasurable hg.aestronglyMeasurable (μ := μ)
  rw [hmp.map_eq] at h
  exact h.symm

private theorem wilsonHaarD4_isProb (L : ℕ) [NeZero L] :
    IsProbabilityMeasure (wilsonHaarD4 L (SUNGroup 3)) := by
  unfold wilsonHaarD4
  exact ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩

private theorem shiftWithFieldD4_measurePreserving (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) :
    MeasurePreserving (shiftWithFieldD4 L hEven s σ hsσ (G := SUNGroup 3))
      (wilsonHaarD4 L (SUNGroup 3)) (wilsonHaarD4 L (SUNGroup 3)) := by
  let G := SUNGroup 3
  let φ : GaugeFieldD4 L G ≃ₜ* GaugeFieldD4 L G := shiftWithFieldD4_homeoMul L hEven s σ hsσ
  let f : GaugeFieldD4 L G → GaugeFieldD4 L G := φ
  have hf_cont : Continuous f := φ.continuous
  let μ : Measure (GaugeFieldD4 L G) := wilsonHaarD4 L G
  haveI : IsProbabilityMeasure μ := wilsonHaarD4_isProb L
  haveI : IsProbabilityMeasure (Measure.map f μ) :=
    ⟨by rw [Measure.map_apply hf_cont.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  haveI : IsMulLeftInvariant (Measure.map f μ) := by
    refine ⟨fun g => ?_⟩
    ext t ht
    rw [Measure.map_apply (continuous_const_mul g).measurable ht,
        Measure.map_apply hf_cont.measurable ((continuous_const_mul g).measurable ht),
        Measure.map_apply hf_cont.measurable ht]
    have hpre : f ⁻¹' ((fun x => g * x) ⁻¹' t) =
        (fun x => φ.symm g * x) ⁻¹' (f ⁻¹' t) := by
      ext ω; simp only [Set.mem_preimage]
      change g * φ ω ∈ t ↔ φ (φ.symm g * ω) ∈ t
      rw [map_mul, φ.apply_symm_apply]
    rw [hpre, (measurePreserving_mul_left μ (φ.symm g)).measure_preimage (hf_cont.measurable ht).nullMeasurableSet]
  exact ⟨hf_cont.measurable, haar_eq_of_prob_leftInv (Measure.map f μ)⟩

private theorem shiftWithInvFieldD4_measurePreserving (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) :
    MeasurePreserving (shiftWithInvFieldD4 L hEven s σ hsσ (G := SUNGroup 3))
      (wilsonHaarD4 L (SUNGroup 3)) (wilsonHaarD4 L (SUNGroup 3)) := by
  let G := SUNGroup 3
  let φ : GaugeFieldD4 L G ≃ₜ* GaugeFieldD4 L G := (shiftWithFieldD4_homeoMul L hEven s σ hsσ).symm
  let f : GaugeFieldD4 L G → GaugeFieldD4 L G := φ
  have hf_cont : Continuous f := φ.continuous
  let μ : Measure (GaugeFieldD4 L G) := wilsonHaarD4 L G
  haveI : IsProbabilityMeasure μ := wilsonHaarD4_isProb L
  haveI : IsProbabilityMeasure (Measure.map f μ) :=
    ⟨by rw [Measure.map_apply hf_cont.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  haveI : IsMulLeftInvariant (Measure.map f μ) := by
    refine ⟨fun g => ?_⟩
    ext t ht
    rw [Measure.map_apply (continuous_const_mul g).measurable ht,
        Measure.map_apply hf_cont.measurable ((continuous_const_mul g).measurable ht),
        Measure.map_apply hf_cont.measurable ht]
    have hpre : f ⁻¹' ((fun x => g * x) ⁻¹' t) =
        (fun x => φ.symm g * x) ⁻¹' (f ⁻¹' t) := by
      ext ω; simp only [Set.mem_preimage]
      change g * φ ω ∈ t ↔ φ (φ.symm g * ω) ∈ t
      rw [map_mul, φ.apply_symm_apply]
    rw [hpre, (measurePreserving_mul_left μ (φ.symm g)).measure_preimage (hf_cont.measurable ht).nullMeasurableSet]
  exact ⟨hf_cont.measurable, haar_eq_of_prob_leftInv (Measure.map f μ)⟩

private theorem linkDirD4_shiftWithFieldD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) {G : Type*} [Group G] (ω : GaugeFieldD4 L G)
    (x : SiteD4 L) (r : Fin 24) :
    linkDirD4 L hEven (shiftWithFieldD4 L hEven s σ hsσ ω) x r =
      linkDirD4 L hEven ω (shiftWithSiteD4 L hEven s σ hsσ x) r := by
  unfold linkDirD4 shiftWithFieldD4 shiftWithLinkD4
  by_cases h : r.val < 12
  · simp only [h, ↓reduceDIte]
  · simp only [h, ↓reduceDIte]; congr 1
    exact congrArg (fun u => ω (u, _)) (shiftWithSiteD4_step_comm L hEven s σ hsσ x r)

private theorem triHolonomyD4_shiftWithFieldD4 (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) {G : Type*} [Group G] (ω : GaugeFieldD4 L G)
    (x : SiteD4 L) (t : Fin 96) :
    triHolonomyD4 L hEven (shiftWithFieldD4 L hEven s σ hsσ ω) x t =
      triHolonomyD4 L hEven ω (shiftWithSiteD4 L hEven s σ hsσ x) t := by
  unfold triHolonomyD4
  cases htr : tri96 t with
  | mk a bc => cases bc with | mk b c =>
    simp only [htr]
    rw [linkDirD4_shiftWithFieldD4, linkDirD4_shiftWithFieldD4, linkDirD4_shiftWithFieldD4,
        shiftWithSiteD4_step_comm]

private theorem shiftWithFieldD4_preserves_action (L : ℕ) [NeZero L] (hEven : Even L)
    (s σ : ℕ) (hsσ : Even (s + σ)) (β : ℝ) (ω : GaugeFieldD4 L (SUNGroup 3)) :
    wilsonBaseDefectD4 L hEven (sunChar 3) (shiftWithFieldD4 L hEven s σ hsσ ω) =
      wilsonBaseDefectD4 L hEven (sunChar 3) ω ∧
    wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (shiftWithFieldD4 L hEven s σ hsσ ω) =
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω := by
  have hdef : wilsonBaseDefectD4 L hEven (sunChar 3) (shiftWithFieldD4 L hEven s σ hsσ ω) =
      wilsonBaseDefectD4 L hEven (sunChar 3) ω := by
    unfold wilsonBaseDefectD4
    let g : SiteD4 L → ℝ := fun x => ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven ω x t))
    have hsum : (∑ x : SiteD4 L, ∑ t : Fin 96,
        (1 - sunChar 3 (triHolonomyD4 L hEven (shiftWithFieldD4 L hEven s σ hsσ ω) x t))) =
      ∑ x : SiteD4 L, g x := by
      calc (∑ x : SiteD4 L, ∑ t : Fin 96,
              (1 - sunChar 3 (triHolonomyD4 L hEven (shiftWithFieldD4 L hEven s σ hsσ ω) x t)))
          = ∑ x : SiteD4 L, g (shiftWithSiteD4 L hEven s σ hsσ x) :=
            Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun t _ => by
              rw [triHolonomyD4_shiftWithFieldD4]
        _ = ∑ x : SiteD4 L, g x :=
            Equiv.sum_comp (shiftWithSiteD4_equiv L hEven s σ hsσ) g
    exact congrArg (fun S => (1 / 3 : ℝ) * S) hsum
  exact ⟨hdef, by unfold wilsonBoltzmannWeightD4 wilsonActionD4; rw [hdef]⟩

private theorem spatialTriObsD4_cont (L : ℕ) [NeZero L] (hEven : Even L) :
    Continuous (spatialTriObsD4 L hEven) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hlink_c : ∀ u r, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω u r) :=
    fun u r => by unfold linkDirD4; by_cases h : r.val < 12 <;> simp only [h, ↓reduceDIte]
                  · exact continuous_apply _
                  · exact (continuous_apply _).inv
  exact h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv)

private theorem shift_origin_r6_time (L : ℕ) [NeZero L] (hEven : Even L) :
    (shiftSiteD4 L hEven (originSiteD4 L) 6).1.1.1 = 0 := by
  have hr6 : rootD4 (6 : Fin 24) 0 = 0 := by decide
  change (stepCoordD4 L ⟨0, NeZero.pos L⟩ (rootD4 6 0)).val = 0
  rw [hr6]; unfold stepCoordD4
  simp only [Int.natCast_zero, add_zero]
  change ((0 : ℤ) % (L : ℤ)).toNat = 0
  rw [Int.zero_emod, Int.toNat_zero]

private theorem spatialTriObsD4_slice0 (L : ℕ) [NeZero L] (hEven : Even L)
    (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3))
    (heq : ∀ e : SiteD4 L × Fin 12, (e.1.1.1.val = 0 ∧ 6 ≤ e.2.val) → ω₁ e = ω₂ e) :
    spatialTriObsD4 L hEven ω₁ = spatialTriObsD4 L hEven ω₂ := by
  unfold spatialTriObsD4; congr 1
  have htr : tri96 spatialTriIdxD4 = (6, 8, 10) := by decide
  unfold triHolonomyD4; rw [htr]; dsimp only
  have hlk : ∀ (x : SiteD4 L) (r : Fin 24), x.1.1.val = 0 → (r = 6 ∨ r = 8 ∨ r = 10) →
      linkDirD4 L hEven ω₁ x r = linkDirD4 L hEven ω₂ x r := by
    intro x r hx hr; unfold linkDirD4
    rcases hr with rfl | rfl | rfl
    · rw [dite_eq_left (by decide : (6 : Fin 24).val < 12)]; exact heq _ ⟨hx, by change 6 ≤ 6; norm_num⟩
    · rw [dite_eq_left (by decide : (8 : Fin 24).val < 12)]; exact heq _ ⟨hx, by change 6 ≤ 8; norm_num⟩
    · rw [dite_eq_left (by decide : (10 : Fin 24).val < 12)]; exact heq _ ⟨hx, by change 6 ≤ 10; norm_num⟩
  rw [hlk _ 6 rfl (Or.inl rfl),
      hlk _ 10 (shift_origin_r6_time L hEven) (Or.inr (Or.inr rfl)),
      hlk _ 8 rfl (Or.inr (Or.inl rfl))]

/-! ## 3. Theorem 1: Glide Shift & `τ₂` Preserve `wilsonActionD4` / `wilsonBoltzmannWeightD4` / `wilsonHaarD4` -/

/-- 1. **Glide Shift & `τ₂` Symmetry of `D₄` Yang–Mills:**
       `glideShiftFieldD4 k` (and pure time shift `tau2D4`) is bijective, preserves
       `wilsonBaseDefectD4`, `wilsonActionD4`, and `wilsonBoltzmannWeightD4`, and is
       `MeasurePreserving` on `wilsonHaarD4 L (SUNGroup 3)`. -/
theorem d4_glide_shift_preserves_action_and_haar_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (k : ℕ) (β : ℝ) :
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      glideInvFieldD4 L hEven k (glideShiftFieldD4 L hEven k ω) = ω ∧
      glideShiftFieldD4 L hEven k (glideInvFieldD4 L hEven k ω) = ω) ∧
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      wilsonBaseDefectD4 L hEven (sunChar 3) (glideShiftFieldD4 L hEven k ω) =
        wilsonBaseDefectD4 L hEven (sunChar 3) ω) ∧
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (glideShiftFieldD4 L hEven k ω) =
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) ∧
    MeasurePreserving (glideShiftFieldD4 L hEven k (G := SUNGroup 3))
      (wilsonHaarD4 L (SUNGroup 3)) (wilsonHaarD4 L (SUNGroup 3)) := by
  refine ⟨fun ω => ⟨by funext ⟨x, d⟩; dsimp [glideInvFieldD4, glideShiftFieldD4, glideInvLinkD4, glideShiftLinkD4, glideInvSiteD4, glideShiftSiteD4]; rw [shiftWithSiteD4_right_inv],
                    by funext ⟨x, d⟩; dsimp [glideInvFieldD4, glideShiftFieldD4, glideInvLinkD4, glideShiftLinkD4, glideInvSiteD4, glideShiftSiteD4]; rw [shiftWithSiteD4_left_inv]⟩,
          fun ω => (shiftWithFieldD4_preserves_action L hEven k (k % 2) (even_add_mod_two k) β ω).1,
          fun ω => (shiftWithFieldD4_preserves_action L hEven k (k % 2) (even_add_mod_two k) β ω).2,
          shiftWithFieldD4_measurePreserving L hEven k (k % 2) (even_add_mod_two k)⟩

/-! ## 4. Theorem 2: Shifted OS Reflection Positivity Across Every Slice `x₀ = k` -/

/-- Exact conjugation formula `(g_k ∘ θ₀ ∘ g_k⁻¹)(x₀, x₁, x₂, x₃) = ((2k + L - x₀) % L, x₁, x₂, x₃)`:
    the auxiliary `k % 2` spatial shift cancels identically! -/
theorem reflectSliceSiteD4_time_and_space (L : ℕ) [NeZero L] (hEven : Even L)
    (k : ℕ) (x : SiteD4 L) :
    (reflectSliceSiteD4 L hEven k x).1.1.val = (2 * k + L - x.1.1.val) % L ∧
    (reflectSliceSiteD4 L hEven k x).1.2.1 = x.1.2.1 ∧
    (reflectSliceSiteD4 L hEven k x).1.2.2 = x.1.2.2 := by
  refine ⟨?_, ?_, rfl⟩
  · change ((L - (x.1.1.val + (L - k % L)) % L) % L + k) % L = (2 * k + L - x.1.1.val) % L
    have hle1 : (x.1.1.val + (L - k % L)) % L ≤ L := le_of_lt (Nat.mod_lt _ (NeZero.pos L))
    have hle2 : k % L ≤ L := le_of_lt (Nat.mod_lt _ (NeZero.pos L))
    have hle3 : x.1.1.val ≤ 2 * k + L := le_trans (le_of_lt x.1.1.isLt) (Nat.le_add_left _ _)
    apply Int.ofNat.inj
    change ((((L - (x.1.1.val + (L - k % L)) % L) % L + k) % L : ℕ) : ℤ) =
        (((2 * k + L - x.1.1.val) % L : ℕ) : ℤ)
    rw [Int.natCast_emod, Int.natCast_add, Int.natCast_emod, Int.ofNat_sub hle1,
        Int.natCast_emod, Int.natCast_add, Int.ofNat_sub hle2]
    rw [Int.natCast_emod (2 * k + L - x.1.1.val), Int.ofNat_sub hle3, Int.natCast_add]
    rw [Int.add_emod ((L - _ : ℤ) % L), Int.emod_emod, ← Int.add_emod]
    rw [Int.add_emod ((L : ℤ) - _), Int.sub_emod (L : ℤ), Int.emod_emod, ← Int.sub_emod, ← Int.add_emod]
    have hk_eq : (k : ℤ) = (k % L : ℕ) + (L : ℤ) * ((k / L : ℕ) : ℤ) := by
      exact_mod_cast (Nat.mod_add_div k L).symm
    have hdiff : ((L : ℤ) - ((x.1.1.val : ℤ) + ((L : ℤ) - ((k % L : ℕ) : ℤ))) + (k : ℤ)) =
        (((2 * k : ℕ) : ℤ) + (L : ℤ) - (x.1.1.val : ℤ)) + (L : ℤ) * (-1 - ((k / L : ℕ) : ℤ)) := by
      have h2k : ((2 * k : ℕ) : ℤ) = 2 * (k : ℤ) := by exact_mod_cast rfl
      rw [h2k]; linarith [hk_eq]
    rw [hdiff, Int.add_mul_emod_self_left]
  · apply Fin.ext
    dsimp [reflectSliceSiteD4, glideShiftSiteD4, reflectTimeSiteD4, glideInvSiteD4,
           shiftWithSiteD4, shiftWithInvSiteD4]
    have h := add_sub_mod_cancel L x.1.2.1.val (k % 2) x.1.2.1.isLt
    simpa only [Nat.mod_mod] using h

/-- 2. **Shifted OS Reflection Positivity Across Every Integer Slice `x₀ = k` (Even & Odd):**
       Conjugating `F163`'s `d4_os_reflection_positivity_on_wilson_haar_4d` by `glideShiftFieldD4 k`
       proves reflection positivity across every slice `k : ℕ` with zero duplicated Fubini work. -/
theorem d4_shifted_os_reflection_positivity_all_slices_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ) (k : ℕ)
    (F : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_upper : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3),
      (∀ e : SiteD4 L × Fin 12,
        (isBndLinkD4 L (glideInvLinkD4 L hEven k e) = true ∨
         isUpperLinkD4 L (glideInvLinkD4 L hEven k e) = true) → ω₁ e = ω₂ e) →
      F ω₁ = F ω₂) :
    0 ≤ ∫ ω : GaugeFieldD4 L (SUNGroup 3),
        (F (reflectFieldSliceD4 L hEven k ω) * F ω) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3)) := by
  let G := SUNGroup 3
  let F' : GaugeFieldD4 L G → ℝ := fun ω => F (glideInvFieldD4 L hEven k ω)
  have hF'_cont : Continuous F' :=
    hF_cont.comp (shiftWithFieldD4_homeoMul L hEven k (k % 2) (even_add_mod_two k)).symm.continuous
  have hF'_up : ∀ ω₁ ω₂ : GaugeFieldD4 L G,
      (∀ e : SiteD4 L × Fin 12, (isBndLinkD4 L e = true ∨ isUpperLinkD4 L e = true) → ω₁ e = ω₂ e) →
      F' ω₁ = F' ω₂ := by
    intro ω₁ ω₂ heq
    apply hF_upper
    intro e he
    exact heq (glideInvLinkD4 L hEven k e) he
  have hos := d4_os_reflection_positivity_on_wilson_haar_4d L hEven hL4 β F' hF'_cont hF'_up
  have hsym := d4_glide_shift_preserves_action_and_haar_4d L hEven k β
  haveI : IsProbabilityMeasure (wilsonHaarD4 L G) := wilsonHaarD4_isProb L
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun w => (abs_le.mp (h265.2.2.1 w).1).2) h265.2.2.2.1
  have hW_cont : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  have hrefl_cont : Continuous (reflectFieldD4 L hEven (G := G)) := continuous_pi fun e => by
    dsimp [reflectFieldD4]; by_cases h6 : e.2.val < 6
    · simp only [h6, ↓reduceIte]; exact (continuous_apply _).inv
    · simp only [h6, ↓reduceIte]; exact continuous_apply _
  have hchange := mp_integral_comp_cont
    (shiftWithFieldD4_homeoMul L hEven k (k % 2) (even_add_mod_two k)).continuous
    hsym.2.2.2
    (g := fun ω' : GaugeFieldD4 L G =>
      (F' (reflectFieldD4 L hEven ω') * F' ω') *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω')
    (((hF'_cont.comp hrefl_cont).mul hF'_cont).mul hW_cont)
  have heq_int : (∫ ω : GaugeFieldD4 L G,
        (F' (reflectFieldD4 L hEven (glideShiftFieldD4 L hEven k ω)) *
         F' (glideShiftFieldD4 L hEven k ω)) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (glideShiftFieldD4 L hEven k ω)
        ∂(wilsonHaarD4 L G)) =
      ∫ ω : GaugeFieldD4 L G,
        (F (reflectFieldSliceD4 L hEven k ω) * F ω) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L G) := by
    refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
    dsimp [F', reflectFieldSliceD4]
    rw [(hsym.1 ω).1, hsym.2.2.1 ω]
  rw [← hchange] at hos
  have hos' : 0 ≤ ∫ ω : GaugeFieldD4 L G,
        (F' (reflectFieldD4 L hEven (glideShiftFieldD4 L hEven k ω)) *
         F' (glideShiftFieldD4 L hEven k ω)) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (glideShiftFieldD4 L hEven k ω)
        ∂(wilsonHaarD4 L G) := by
    refine le_trans hos (le_of_eq (integral_congr_ae (Filter.Eventually.of_forall fun ω => rfl)))
  rwa [heq_int] at hos'

/-! ## 5. Theorem 3: Exact Finite-Torus Correlator Positivity, Log-Convexity & Telescoping -/

/-- Purely algebraic log-convexity telescoping (zero divisions, zero `Real.log`, handles `c_j = 0`):
    if `c_j ≥ 0` and `c_j^2 ≤ c_{j-1} * c_{j+1}` for `1 ≤ j < k`, then `c_1^k ≤ c_0^(k-1) * c_k`. -/
private theorem log_convex_telescope (c : ℕ → ℝ) (hc_nn : ∀ j, 0 ≤ c j)
    (k : ℕ) (hk : 1 ≤ k)
    (hlc : ∀ j, 1 ≤ j → j < k → c j ^ 2 ≤ c (j - 1) * c (j + 1)) :
    c 1 ^ k ≤ c 0 ^ (k - 1) * c k := by
  have hind : ∀ j : ℕ, 1 ≤ j → j ≤ k →
      c 1 ^ j ≤ c 0 ^ (j - 1) * c j ∧ c 1 * c (j - 1) ≤ c 0 * c j := by
    intro j hj1 hjk
    induction j with
    | zero => exact absurd hj1 (by decide)
    | succ j ih =>
      by_cases hj0 : j = 0
      · subst hj0; simp [mul_comm]
      · have hj_ge1 : 1 ≤ j := Nat.pos_of_ne_zero hj0
        have hj_lt : j < k := hjk
        obtain ⟨ih_pow, ih_rat⟩ := ih hj_ge1 (le_of_lt hj_lt)
        have hlc_j := hlc j hj_ge1 hj_lt
        have hrat_next : c 1 * c j ≤ c 0 * c (j + 1) := by
          by_cases hcj0 : c j = 0
          · have hprod0 : c 1 * c (j - 1) ≤ 0 := by rw [hcj0, mul_zero] at ih_rat; exact ih_rat
            have h1_nn : 0 ≤ c 1 := hc_nn 1
            have hjm_nn : 0 ≤ c (j - 1) := hc_nn (j - 1)
            have hc1_eq0 : c 1 = 0 := by
              by_cases hc1z : c 1 = 0
              · exact hc1z
              · have hc1_pos : 0 < c 1 := lt_of_le_of_ne h1_nn (Ne.symm hc1z)
                have hpow0 : c 1 ^ j ≤ 0 := by rw [hcj0, mul_zero] at ih_pow; exact ih_pow
                exact False.elim (not_le_of_gt (pow_pos hc1_pos j) hpow0)
            rw [hc1_eq0, zero_mul]; exact mul_nonneg (hc_nn 0) (hc_nn (j + 1))
          · have hcj_pos : 0 < c j := lt_of_le_of_ne (hc_nn j) (Ne.symm hcj0)
            have hcjm_pos : 0 < c (j - 1) := by
              by_contra hle; have hz : c (j - 1) = 0 := le_antisymm (le_of_not_gt hle) (hc_nn (j - 1))
              rw [hz, zero_mul] at hlc_j; nlinarith [sq_pos_of_pos hcj_pos]
            have hmul : c (j - 1) * (c 1 * c j) ≤ c (j - 1) * (c 0 * c (j + 1)) := by
              calc c (j - 1) * (c 1 * c j) = c j * (c 1 * c (j - 1)) := by ring
                _ ≤ c j * (c 0 * c j) := mul_le_mul_of_nonneg_left ih_rat (le_of_lt hcj_pos)
                _ = c 0 * c j ^ 2 := by ring
                _ ≤ c 0 * (c (j - 1) * c (j + 1)) := mul_le_mul_of_nonneg_left hlc_j (hc_nn 0)
                _ = c (j - 1) * (c 0 * c (j + 1)) := by ring
            exact le_of_mul_le_mul_left hmul hcjm_pos
        refine ⟨?_, ?_⟩
        · calc c 1 ^ (j + 1) = c 1 ^ j * c 1 := by rw [pow_succ]
            _ ≤ (c 0 ^ (j - 1) * c j) * c 1 := mul_le_mul_of_nonneg_right ih_pow (hc_nn 1)
            _ = c 0 ^ (j - 1) * (c 1 * c j) := by ring
            _ ≤ c 0 ^ (j - 1) * (c 0 * c (j + 1)) := mul_le_mul_of_nonneg_left hrat_next (pow_nonneg (hc_nn 0) _)
            _ = c 0 ^ j * c (j + 1) := by
                have hjpow : c 0 ^ (j - 1) * c 0 = c 0 ^ j := by
                  rw [← pow_succ, Nat.sub_add_cancel hj_ge1]
                calc c 0 ^ (j - 1) * (c 0 * c (j + 1)) = (c 0 ^ (j - 1) * c 0) * c (j + 1) := by ring
                  _ = c 0 ^ j * c (j + 1) := by rw [hjpow]
        · simpa using hrat_next
  exact (hind k hk (le_refl k)).1

/-- Helper: `wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β > 0`. -/
private theorem wilsonPartitionD4_pos_sun3 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hW_cont : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  haveI : IsProbabilityMeasure (wilsonHaarD4 L (SUNGroup 3)) := wilsonHaarD4_isProb L
  obtain ⟨ωm, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hW_cont.continuousOn
  unfold wilsonPartitionD4
  have hle := integral_mono (μ := wilsonHaarD4 L (SUNGroup 3))
    (f := fun _ => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ωm)
    (g := wilsonBoltzmannWeightD4 L hEven (sunChar 3) β)
    (integrable_const _)
    (hW_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    (fun ω => hmin (Set.mem_univ ω))
  simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
  exact lt_of_lt_of_le (Real.exp_pos _) hle

/-- Helper: `tau2D4^[m] = shiftWithFieldD4 (2 * m) 0` for every `m : ℕ` (exact zero `x₁` shift!). -/
private theorem tau2D4_iterate_eq (L : ℕ) [NeZero L] (hEven : Even L) {G : Type*} (m : ℕ)
    (ω : GaugeFieldD4 L G) :
    (tau2D4 L hEven)^[m] ω = shiftWithFieldD4 L hEven (2 * m) 0 (by rw [add_zero]; exact even_two_mul m) ω := by
  induction m generalizing ω with
  | zero =>
    simp only [Function.iterate_zero, id_eq, mul_zero]
    funext ⟨x, d⟩; dsimp [shiftWithFieldD4, shiftWithLinkD4]
    rw [shiftWithSiteD4_zero]
  | succ m ih =>
    rw [Function.iterate_succ_apply, ih]
    funext ⟨x, d⟩; dsimp [tau2D4, shiftWithFieldD4, shiftWithLinkD4]
    rw [shiftWithSiteD4_add]
    exact congrArg (fun s => ω (s, d)) (shiftWithSiteD4_congr_mod L hEven _ _ _ _ _ _
      (by rw [show 2 + 2 * m = 2 * (m + 1) by ring]) (by simp) x)

/-- Helper: `x₁` parity-cancel identity for any `a, b` with `a % 2 = b % 2` on `Even L`:
    `((x₁ + b % 2) % L + (L - a % 2)) % L = x₁`. -/
private theorem x1_parity_cancel (L : ℕ) [NeZero L] (hEven : Even L) (x₁ a b : ℕ)
    (hx₁ : x₁ < L) (hpar : a % 2 = b % 2) :
    ((x₁ + b % 2) % L + (L - a % 2)) % L = x₁ := by
  have h := add_mod_sub_cancel L x₁ (a % 2) hx₁
  have ha2_lt : a % 2 < L := by
    rcases hEven with ⟨q, hq⟩
    have hq_pos : 0 < q := by
      by_contra h0; have : q = 0 := Nat.eq_zero_of_not_pos h0; rw [this, add_zero] at hq
      exact NeZero.ne L hq
    have := Nat.mod_lt a (by decide : 0 < 2)
    linarith
  rw [hpar] at h ⊢
  simpa only [Nat.mod_eq_of_lt (by
    rcases hEven with ⟨q, hq⟩
    have hq_pos : 0 < q := by
      by_contra h0; have : q = 0 := Nat.eq_zero_of_not_pos h0; rw [this, add_zero] at hq
      exact NeZero.ne L hq
    have := Nat.mod_lt b (by decide : 0 < 2); linarith : b % 2 < L)] using h

/-- 3. **Unconditional Correlator Positivity, Finite-Torus OS Log-Convexity & Telescoping (`∀ β ≥ 0`):**
       For ANY continuous single-slice spatial observable `F` supported strictly on slice
       `x₀ = 0, d ≥ 6`, `C_L(2m) = wilsonCovD4 L hEven β F (F ∘ τ₂^[m])` obeys:
       - `0 ≤ C_L(2m)` for all `m ≤ L / 2`,
       - `C_L(2m)^2 ≤ C_L(2m - 2) * C_L(2m + 2)` for all `1 ≤ m` with `m + 1 ≤ L / 2`,
       - `C_L(2)^k ≤ C_L(0)^(k - 1) * C_L(2k)` for all `1 ≤ k ≤ L / 2`. -/
theorem d4_slice_correlator_pos_and_log_convex_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ)
    (F : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_slice0 : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3),
      (∀ e : SiteD4 L × Fin 12, (e.1.1.1.val = 0 ∧ 6 ≤ e.2.val) → ω₁ e = ω₂ e) →
      F ω₁ = F ω₂) :
    (∀ m : ℕ, m ≤ L / 2 → 0 ≤ sliceCorr2mD4 L hEven β F m) ∧
    (∀ m : ℕ, 1 ≤ m → m + 1 ≤ L / 2 →
      sliceCorr2mD4 L hEven β F m ^ 2 ≤
        sliceCorr2mD4 L hEven β F (m - 1) * sliceCorr2mD4 L hEven β F (m + 1)) ∧
    (∀ k : ℕ, 1 ≤ k → k ≤ L / 2 →
      sliceCorr2mD4 L hEven β F 1 ^ k ≤
        sliceCorr2mD4 L hEven β F 0 ^ (k - 1) * sliceCorr2mD4 L hEven β F k) := by
  let G := SUNGroup 3
  let mF : ℝ := wilsonExpectD4 L hEven β F
  let G0 : GaugeFieldD4 L G → ℝ := fun ω => F ω - mF
  have hG0_cont : Continuous G0 := hF_cont.sub continuous_const
  have hG0_slice0 : ∀ ω₁ ω₂ : GaugeFieldD4 L G,
      (∀ e : SiteD4 L × Fin 12, (e.1.1.1.val = 0 ∧ 6 ≤ e.2.val) → ω₁ e = ω₂ e) →
      G0 ω₁ = G0 ω₂ := fun ω₁ ω₂ h => by dsimp [G0]; rw [hF_slice0 ω₁ ω₂ h]
  have hZ_pos := wilsonPartitionD4_pos_sun3 L hEven β
  haveI : IsProbabilityMeasure (wilsonHaarD4 L G) := wilsonHaarD4_isProb L
  have hW_c_global : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) := by
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
    have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
      (sunChar 3) h265.1 h265.2.1 (fun w => (abs_le.mp (h265.2.2.1 w).1).2) h265.2.2.2.1
    exact Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  have hE_shift : ∀ (s σ : ℕ) (hsσ : Even (s + σ)) (Φ : GaugeFieldD4 L G → ℝ),
      Continuous Φ →
      wilsonExpectD4 L hEven β (fun ω => Φ (shiftWithFieldD4 L hEven s σ hsσ ω)) =
        wilsonExpectD4 L hEven β Φ := by
    intro s σ hsσ Φ hΦ_c; unfold wilsonExpectD4; congr 1
    have hmp := shiftWithFieldD4_measurePreserving L hEven s σ hsσ
    have hchange := mp_integral_comp_cont
      (shiftWithFieldD4_homeoMul L hEven s σ hsσ).continuous hmp
      (g := fun ω' : GaugeFieldD4 L G => Φ ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω')
      (hΦ_c.mul hW_c_global)
    rw [← hchange]
    exact integral_congr_ae (Filter.Eventually.of_forall fun ω => by
      dsimp only
      exact congrArg (fun w => Φ (shiftWithFieldD4 L hEven s σ hsσ ω) * w)
        (shiftWithFieldD4_preserves_action L hEven s σ hsσ β ω).2.symm)
  have hcorr_eq_int : ∀ m : ℕ,
      sliceCorr2mD4 L hEven β F m =
        (∫ ω : GaugeFieldD4 L G,
          (G0 (shiftWithFieldD4 L hEven (2 * m) 0 (by rw [add_zero]; exact even_two_mul m) ω) * G0 ω) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
          ∂(wilsonHaarD4 L G)) /
        wilsonPartitionD4 L hEven G (sunChar 3) β := by
    intro m; unfold sliceCorr2mD4 wilsonCovD4
    have hEm : wilsonExpectD4 L hEven β (fun ω => F ((tau2D4 L hEven)^[m] ω)) = mF := by
      have : (fun ω => F ((tau2D4 L hEven)^[m] ω)) =
          (fun ω => F (shiftWithFieldD4 L hEven (2 * m) 0 (by rw [add_zero]; exact even_two_mul m) ω)) :=
        funext fun ω => by rw [tau2D4_iterate_eq]
      rw [this, hE_shift _ _ _ _ hF_cont]
    rw [hEm]; unfold wilsonExpectD4; congr 1
    refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
    dsimp only [G0]
    rw [tau2D4_iterate_eq]
    change ((F ω - mF) * (F (shiftWithFieldD4 L hEven (2 * m) 0 _ ω) - mF)) * _ = _
    ring
  have hG_upper : ∀ a : ℕ, a ≤ L / 2 →
      ∀ ω₁ ω₂ : GaugeFieldD4 L G,
        (∀ e : SiteD4 L × Fin 12, (isBndLinkD4 L e = true ∨ isUpperLinkD4 L e = true) → ω₁ e = ω₂ e) →
        G0 (glideShiftFieldD4 L hEven a ω₁) = G0 (glideShiftFieldD4 L hEven a ω₂) := by
    intro a ha ω₁ ω₂ heq
    apply hG0_slice0; intro ⟨x, d⟩ ⟨hx0, hd6⟩
    dsimp [glideShiftFieldD4, glideShiftLinkD4]
    have ht_eq : (glideShiftSiteD4 L hEven a x).1.1.val = a := by
      dsimp [glideShiftSiteD4, shiftWithSiteD4]; rw [hx0, zero_add]
      have ha_lt : a < L := by
        rcases hEven with ⟨q, hq⟩
        have hq_pos : 0 < q := by linarith
        have hh : L / 2 = q := by rw [hq, ← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
        linarith
      exact Nat.mod_eq_of_lt ha_lt
    apply heq; by_cases hbd : a = 0 ∨ a = L / 2
    · left; unfold isBndLinkD4; exact decide_eq_true ⟨hd6, by rw [ht_eq]; exact hbd⟩
    · right; unfold isUpperLinkD4; exact decide_eq_true (by
        rw [ht_eq]
        have ha_pos : 0 < a := Nat.pos_of_ne_zero (fun h => hbd (Or.inl h))
        have ha_lt : a < L / 2 := lt_of_le_of_ne ha (fun h => hbd (Or.inr h))
        exact Or.inr ⟨hd6, ha_pos, ha_lt⟩)
  -- Exact inner product ⟨θ₀ (G0 ∘ g_a), G0 ∘ g_b⟩ = Z * C_L((a + b) / 2) for ALL a ≡ b (mod 2)
  -- via pure change of variables ω = shiftWithFieldD4 a (L - a%2) ω' (exact zero x₁ shift!)
  have hinner_ab : ∀ a b : ℕ, a ≤ L / 2 → b ≤ L / 2 → a % 2 = b % 2 →
      (∫ ω : GaugeFieldD4 L G,
        (G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven ω)) *
         G0 (glideShiftFieldD4 L hEven b ω)) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L G)) =
      wilsonPartitionD4 L hEven G (sunChar 3) β *
        sliceCorr2mD4 L hEven β F ((a + b) / 2) := by
    intro a b ha hb hpar
    have ha_even : Even (a + (L - a % 2)) := by
      have ha_mod2 : (L - a % 2) % 2 = a % 2 := by
        rw [sub_mod_two_eq L (a % 2) hEven (by have := Nat.mod_lt a (by decide : 0 < 2); linarith),
            Nat.mod_mod]
      exact Nat.even_iff.mpr (by
        rw [Nat.add_mod, ha_mod2, ← two_mul, Nat.mul_mod_right])
    have ha_lt : a < L := by
      rcases hEven with ⟨q, hq⟩
      have hh : L / 2 = q := by rw [hq, ← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
      linarith
    have ha2_lt : a % 2 < L := by
      have := Nat.mod_lt a (by decide : 0 < 2); linarith
    have heven_ab : 2 * ((a + b) / 2) = a + b := by
      have : (a + b) % 2 = 0 := by
        rw [Nat.add_mod, hpar]
        have := Nat.mod_lt b (by decide : 0 < 2)
        cases h : b % 2 with
        | zero => simp
        | succ n => cases n with | zero => simp | succ _ => exfalso; linarith
      exact Nat.mul_div_cancel' (Nat.dvd_of_mod_eq_zero this)
    -- Factor 1: G0 (g_a (θ₀ (S_{a, L-a%2} ω'))) = G0 ω'
    have hfac1 : ∀ ω' : GaugeFieldD4 L G,
        G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven
            (shiftWithFieldD4 L hEven a (L - a % 2) ha_even ω'))) = G0 ω' := by
      intro ω'; apply hG0_slice0; intro ⟨x, d⟩ ⟨hx0, hd6⟩
      dsimp [glideShiftFieldD4, glideShiftLinkD4, reflectFieldD4, reflectLinkD4,
             shiftWithFieldD4, shiftWithLinkD4]
      rw [ite_eq_right (by linarith : ¬ d.val < 6)]
      have hsite : shiftWithSiteD4 L hEven a (L - a % 2) ha_even
          (reflectTimeSiteD4 L hEven (glideShiftSiteD4 L hEven a x)) = x := by
        apply Subtype.ext
        refine Prod.ext (Fin.ext ?_) (Prod.ext (Fin.ext ?_) rfl)
        · change ((L - (x.1.1.val + a) % L) % L + a) % L = x.1.1.val
          rw [hx0, zero_add, Nat.mod_eq_of_lt ha_lt]
          by_cases ha0 : a = 0
          · subst ha0; simp
          · rw [Nat.mod_eq_of_lt (Nat.sub_lt (NeZero.pos L) (Nat.pos_of_ne_zero ha0)),
                Nat.sub_add_cancel (le_of_lt ha_lt), Nat.mod_self]
        · change ((x.1.2.1.val + a % 2) % L + (L - a % 2)) % L = x.1.2.1.val
          have h := add_mod_sub_cancel L x.1.2.1.val (a % 2) x.1.2.1.isLt
          simpa only [Nat.mod_eq_of_lt ha2_lt] using h
      simp only [ite_eq_right (by linarith : ¬ d.val < 6), hsite]
    -- Factor 2: G0 (g_b (S_{a, L-a%2} ω')) = G0 (S_{a+b, 0} ω')
    have hfac2 : ∀ ω' : GaugeFieldD4 L G,
        G0 (glideShiftFieldD4 L hEven b
            (shiftWithFieldD4 L hEven a (L - a % 2) ha_even ω')) =
          G0 (shiftWithFieldD4 L hEven (2 * ((a + b) / 2)) 0
              (by rw [add_zero]; exact even_two_mul _) ω') := by
      intro ω'; congr 1; funext ⟨x, d⟩
      dsimp [glideShiftFieldD4, glideShiftLinkD4, shiftWithFieldD4, shiftWithLinkD4]
      apply congrArg (fun u => ω' (u, d))
      apply Subtype.ext
      refine Prod.ext (Fin.ext ?_) (Prod.ext (Fin.ext ?_) rfl)
      · change ((x.1.1.val + b) % L + a) % L = (x.1.1.val + 2 * ((a + b) / 2)) % L
        rw [Nat.add_mod, Nat.mod_mod, ← Nat.add_mod, Nat.add_assoc, Nat.add_comm b a, heven_ab]
      · change ((x.1.2.1.val + b % 2) % L + (L - a % 2)) % L = (x.1.2.1.val + 0) % L
        rw [x1_parity_cancel L hEven x.1.2.1.val a b x.1.2.1.isLt hpar, add_zero,
            Nat.mod_eq_of_lt x.1.2.1.isLt]
    have hmp := shiftWithFieldD4_measurePreserving L hEven a (L - a % 2) ha_even
    have hrefl_c : Continuous (reflectFieldD4 L hEven (G := G)) := continuous_pi fun e => by
      dsimp [reflectFieldD4]; by_cases h6 : e.2.val < 6
      · simp only [h6, ↓reduceIte]; exact (continuous_apply _).inv
      · simp only [h6, ↓reduceIte]; exact continuous_apply _
    have hgA_c : Continuous (fun ω : GaugeFieldD4 L G => G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven ω))) :=
      (hG0_cont.comp (shiftWithFieldD4_homeoMul L hEven a (a % 2) (even_add_mod_two a)).continuous).comp hrefl_c
    have hgB_c : Continuous (fun ω : GaugeFieldD4 L G => G0 (glideShiftFieldD4 L hEven b ω)) :=
      hG0_cont.comp (shiftWithFieldD4_homeoMul L hEven b (b % 2) (even_add_mod_two b)).continuous
    have hchange := mp_integral_comp_cont
      (shiftWithFieldD4_homeoMul L hEven a (L - a % 2) ha_even).continuous hmp
      (g := fun ω : GaugeFieldD4 L G =>
        (G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven ω)) *
         G0 (glideShiftFieldD4 L hEven b ω)) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
      ((hgA_c.mul hgB_c).mul hW_c_global)
    have hstep1 :
        (∫ ω : GaugeFieldD4 L G,
          (G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven ω)) *
           G0 (glideShiftFieldD4 L hEven b ω)) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
          ∂(wilsonHaarD4 L G)) =
        ∫ ω' : GaugeFieldD4 L G,
          (G0 (shiftWithFieldD4 L hEven (2 * ((a + b) / 2)) 0
              (by rw [add_zero]; exact even_two_mul _) ω') * G0 ω') *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω'
          ∂(wilsonHaarD4 L G) := by
      rw [← hchange]
      refine integral_congr_ae (Filter.Eventually.of_forall fun ω' => ?_)
      dsimp only
      change (G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven
                (shiftWithFieldD4 L hEven a (L - a % 2) ha_even ω'))) *
              G0 (glideShiftFieldD4 L hEven b
                (shiftWithFieldD4 L hEven a (L - a % 2) ha_even ω'))) *
             wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
               (shiftWithFieldD4 L hEven a (L - a % 2) ha_even ω') = _
      rw [hfac1 ω', hfac2 ω', (shiftWithFieldD4_preserves_action L hEven a (L - a % 2) ha_even β ω').2,
          mul_comm (G0 ω')]
    rw [hstep1, hcorr_eq_int ((a + b) / 2), mul_div_cancel₀ _ (ne_of_gt hZ_pos)]
  -- 3a. Positivity: 0 ≤ C_L(2m)
  have hpos_m : ∀ m : ℕ, m ≤ L / 2 → 0 ≤ sliceCorr2mD4 L hEven β F m := by
    intro m hm
    have hos := d4_os_reflection_positivity_on_wilson_haar_4d L hEven hL4 β
      (fun ω => G0 (glideShiftFieldD4 L hEven m ω))
      (hG0_cont.comp (shiftWithFieldD4_homeoMul L hEven m (m % 2) (even_add_mod_two m)).continuous)
      (hG_upper m hm)
    rw [hinner_ab m m hm hm rfl,
        show (m + m) / 2 = m by rw [← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]] at hos
    exact nonneg_of_mul_nonneg_right hos hZ_pos
  -- 3b. Log-convexity: C_L(2m)^2 ≤ C_L(2m-2) * C_L(2m+2) via 2x2 Gram PSD on θ₀
  have hlc_m : ∀ m : ℕ, 1 ≤ m → m + 1 ≤ L / 2 →
      sliceCorr2mD4 L hEven β F m ^ 2 ≤
        sliceCorr2mD4 L hEven β F (m - 1) * sliceCorr2mD4 L hEven β F (m + 1) := by
    intro m hm1 hm_hi
    set a := m - 1
    set b := m + 1
    have ha : a ≤ L / 2 := le_trans (Nat.sub_le m 1) (le_trans (Nat.le_succ m) hm_hi)
    have hb : b ≤ L / 2 := hm_hi
    have hpar : a % 2 = b % 2 := by
      have : b = a + 2 := by
        dsimp [a, b]
        calc m + 1 = (m - 1 + 1) + 1 := by rw [Nat.sub_add_cancel hm1]
          _ = m - 1 + 2 := by ring
      rw [this, Nat.add_mod_right]
    let p := sliceCorr2mD4 L hEven β F (m - 1)
    let q := sliceCorr2mD4 L hEven β F m
    let r := sliceCorr2mD4 L hEven β F (m + 1)
    have hquad : ∀ u v : ℝ, 0 ≤ u ^ 2 * p + 2 * u * v * q + v ^ 2 * r := by
      intro u v
      let Fs : Fin 2 → GaugeFieldD4 L G → ℝ :=
        fun i ω => if i.val = 0 then G0 (glideShiftFieldD4 L hEven a ω) else G0 (glideShiftFieldD4 L hEven b ω)
      let c : Fin 2 → ℝ := fun i => if i.val = 0 then u else v
      have hA_c : Continuous (fun ω : GaugeFieldD4 L G => G0 (glideShiftFieldD4 L hEven a ω)) :=
        hG0_cont.comp (shiftWithFieldD4_homeoMul L hEven a (a % 2) (even_add_mod_two a)).continuous
      have hB_c : Continuous (fun ω : GaugeFieldD4 L G => G0 (glideShiftFieldD4 L hEven b ω)) :=
        hG0_cont.comp (shiftWithFieldD4_homeoMul L hEven b (b % 2) (even_add_mod_two b)).continuous
      have hgram := d4_two_step_transfer_gram_psd_4d L hEven hL4 β 2 c Fs
        (fun i => by fin_cases i
                     · exact hA_c
                     · exact hB_c)
        (fun i ω₁ ω₂ he => by fin_cases i
                              · exact hG_upper a ha ω₁ ω₂ he
                              · exact hG_upper b hb ω₁ ω₂ he)
      have hrefl_c : Continuous (reflectFieldD4 L hEven (G := G)) := continuous_pi fun e => by
        dsimp [reflectFieldD4]; by_cases h6 : e.2.val < 6
        · simp only [h6, ↓reduceIte]; exact (continuous_apply _).inv
        · simp only [h6, ↓reduceIte]; exact continuous_apply _
      have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
      have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
        (sunChar 3) h265.1 h265.2.1 (fun w => (abs_le.mp (h265.2.2.1 w).1).2) h265.2.2.2.1
      have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
        Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
      have hexp :
          (∫ ω : GaugeFieldD4 L G,
            ((∑ i : Fin 2, c i * Fs i (reflectFieldD4 L hEven ω)) *
             (∑ j : Fin 2, c j * Fs j ω)) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
            ∂(wilsonHaarD4 L G)) =
          wilsonPartitionD4 L hEven G (sunChar 3) β * (u ^ 2 * p + 2 * u * v * q + v ^ 2 * r) := by
        have hI_aa := hinner_ab a a ha ha rfl
        have hI_ab := hinner_ab a b ha hb hpar
        have hI_ba := hinner_ab b a hb ha hpar.symm
        have hI_bb := hinner_ab b b hb hb rfl
        have h_aa : (a + a) / 2 = m - 1 := by dsimp [a]; rw [← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
        have h_bb : (b + b) / 2 = m + 1 := by dsimp [b]; rw [← two_mul, Nat.mul_div_right _ (by decide : 0 < 2)]
        have h_ab : (a + b) / 2 = m := by
          have : a + b = 2 * m := by
            dsimp [a, b]
            rw [show m - 1 + (m + 1) = (m - 1 + 1) + m by ring, Nat.sub_add_cancel hm1]; ring
          rw [this, Nat.mul_div_right _ (by decide : 0 < 2)]
        have h_ba : (b + a) / 2 = m := by rw [Nat.add_comm]; exact h_ab
        rw [h_aa] at hI_aa; rw [h_bb] at hI_bb; rw [h_ab] at hI_ab; rw [h_ba] at hI_ba
        have hpt : ∀ ω : GaugeFieldD4 L G,
            ((∑ i : Fin 2, c i * Fs i (reflectFieldD4 L hEven ω)) *
             (∑ j : Fin 2, c j * Fs j ω)) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω =
            u ^ 2 * ((G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven ω)) *
                      G0 (glideShiftFieldD4 L hEven a ω)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) +
            u * v * ((G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven ω)) *
                      G0 (glideShiftFieldD4 L hEven b ω)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) +
            u * v * ((G0 (glideShiftFieldD4 L hEven b (reflectFieldD4 L hEven ω)) *
                      G0 (glideShiftFieldD4 L hEven a ω)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) +
            v ^ 2 * ((G0 (glideShiftFieldD4 L hEven b (reflectFieldD4 L hEven ω)) *
                      G0 (glideShiftFieldD4 L hEven b ω)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) := by
          intro ω; simp [Fin.sum_univ_two, c, Fs]; ring
        let g_aa : GaugeFieldD4 L G → ℝ := fun ω =>
          (G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven ω)) *
           G0 (glideShiftFieldD4 L hEven a ω)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        let g_ab : GaugeFieldD4 L G → ℝ := fun ω =>
          (G0 (glideShiftFieldD4 L hEven a (reflectFieldD4 L hEven ω)) *
           G0 (glideShiftFieldD4 L hEven b ω)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        let g_ba : GaugeFieldD4 L G → ℝ := fun ω =>
          (G0 (glideShiftFieldD4 L hEven b (reflectFieldD4 L hEven ω)) *
           G0 (glideShiftFieldD4 L hEven a ω)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        let g_bb : GaugeFieldD4 L G → ℝ := fun ω =>
          (G0 (glideShiftFieldD4 L hEven b (reflectFieldD4 L hEven ω)) *
           G0 (glideShiftFieldD4 L hEven b ω)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        have i_aa : Integrable g_aa (wilsonHaarD4 L G) :=
          (((hA_c.comp hrefl_c).mul hA_c).mul hW_c).integrable_of_hasCompactSupport
            (HasCompactSupport.of_compactSpace _)
        have i_ab : Integrable g_ab (wilsonHaarD4 L G) :=
          (((hA_c.comp hrefl_c).mul hB_c).mul hW_c).integrable_of_hasCompactSupport
            (HasCompactSupport.of_compactSpace _)
        have i_ba : Integrable g_ba (wilsonHaarD4 L G) :=
          (((hB_c.comp hrefl_c).mul hA_c).mul hW_c).integrable_of_hasCompactSupport
            (HasCompactSupport.of_compactSpace _)
        have i_bb : Integrable g_bb (wilsonHaarD4 L G) :=
          (((hB_c.comp hrefl_c).mul hB_c).mul hW_c).integrable_of_hasCompactSupport
            (HasCompactSupport.of_compactSpace _)
        rw [integral_congr_ae (Filter.Eventually.of_forall hpt)]
        change (∫ ω, (u ^ 2 * g_aa ω + u * v * g_ab ω + u * v * g_ba ω + v ^ 2 * g_bb ω) ∂(wilsonHaarD4 L G)) = _
        have h12 : Integrable (fun ω => u ^ 2 * g_aa ω + u * v * g_ab ω) (wilsonHaarD4 L G) :=
          (i_aa.const_mul (u ^ 2)).add (i_ab.const_mul (u * v))
        have h123 : Integrable (fun ω => u ^ 2 * g_aa ω + u * v * g_ab ω + u * v * g_ba ω) (wilsonHaarD4 L G) :=
          h12.add (i_ba.const_mul (u * v))
        rw [integral_add h123 (i_bb.const_mul (v ^ 2)),
            integral_add h12 (i_ba.const_mul (u * v)),
            integral_add (i_aa.const_mul (u ^ 2)) (i_ab.const_mul (u * v)),
            integral_const_mul, integral_const_mul, integral_const_mul, integral_const_mul]
        dsimp only [g_aa, g_ab, g_ba, g_bb]
        rw [hI_aa, hI_ab, hI_ba, hI_bb]
        dsimp only [p, q, r]; ring
      rw [hexp] at hgram
      exact nonneg_of_mul_nonneg_right hgram hZ_pos
    have hr_nn : 0 ≤ r := hpos_m (m + 1) hm_hi
    by_cases hr0 : r = 0
    · have hq0 : q = 0 := by
        by_contra hqnz
        have hbad := hquad 1 (-(p + 1) / (2 * q))
        rw [hr0] at hbad
        have : 2 * 1 * (-(p + 1) / (2 * q)) * q = -(p + 1) := by
          rw [mul_one, show 2 * (-(p + 1) / (2 * q)) * q = (-(p + 1) / (2 * q)) * (2 * q) by ring,
              div_mul_cancel₀ _ (mul_ne_zero (by norm_num) hqnz)]
        linarith
      change q ^ 2 ≤ p * r; rw [hq0, hr0]; norm_num
    · have hr_pos : 0 < r := lt_of_le_of_ne hr_nn (Ne.symm hr0)
      have hbad := hquad r (-q)
      have hfac : r ^ 2 * p + 2 * r * (-q) * q + (-q) ^ 2 * r = r * (p * r - q ^ 2) := by ring
      rw [hfac] at hbad
      nlinarith
  -- 3c. Telescoping ratio bound
  have htel : ∀ k : ℕ, 1 ≤ k → k ≤ L / 2 →
      sliceCorr2mD4 L hEven β F 1 ^ k ≤
        sliceCorr2mD4 L hEven β F 0 ^ (k - 1) * sliceCorr2mD4 L hEven β F k := by
    intro k hk1 hk_hi
    let c_ext : ℕ → ℝ := fun j => if j ≤ L / 2 then sliceCorr2mD4 L hEven β F j else 0
    have hc_ext_nn : ∀ j, 0 ≤ c_ext j := fun j => by
      dsimp [c_ext]; split_ifs with h
      · exact hpos_m j h
      · exact le_refl 0
    have hres := log_convex_telescope c_ext hc_ext_nn k hk1 (fun j hj1 hjk => by
      dsimp [c_ext]
      rw [if_pos (le_trans (le_of_lt hjk) hk_hi),
          if_pos (le_trans (Nat.sub_le j 1) (le_trans (le_of_lt hjk) hk_hi)),
          if_pos (le_trans hjk hk_hi)]
      exact hlc_m j hj1 (le_trans hjk hk_hi))
    dsimp [c_ext] at hres
    simp only [if_pos (le_trans hk1 hk_hi), if_pos (Nat.zero_le (L / 2)), if_pos hk_hi] at hres
    exact hres
  exact ⟨hpos_m, hlc_m, htel⟩

/-! ## 6. Theorem 4: Prefactor-Clean Strong-Coupling Spectral Decay (`0 ≤ β < 1/16`, No `1/(16β)²` Blowup!) -/

/-- Exact torus distance `torusTimeDist L (2 * k) 0 = 2 * k` whenever `2 * k ≤ L / 2`. -/
private theorem torusTimeDist_two_mul_zero (L k : ℕ) [NeZero L] (hk : 2 * k ≤ L / 2) :
    torusTimeDist L (2 * k) 0 = 2 * k := by
  have hle : 2 * k + 2 * k ≤ L := le_trans (by linarith) (Nat.mul_div_le L 2)
  have hlt : 2 * k < L := by
    by_cases hz : k = 0
    · subst hz; exact NeZero.pos L
    · have : 0 < k := Nat.pos_of_ne_zero hz; linarith
  unfold torusTimeDist
  have h1 : (2 * k + L - 0) % L = 2 * k := by
    rw [Nat.sub_zero, Nat.add_mod_right, Nat.mod_eq_of_lt hlt]
  by_cases hz : k = 0
  · subst hz; simp
  · have hk_pos : 0 < k := Nat.pos_of_ne_zero hz
    have h2 : (0 + L - 2 * k) % L = L - 2 * k := by
      rw [zero_add, Nat.mod_eq_of_lt (Nat.sub_lt (NeZero.pos L) (by linarith))]
    rw [h1, h2]; exact min_eq_left (Nat.le_sub_of_add_le hle)

/-- 4. **Prefactor-Clean Strong-Coupling Spectral Contraction (`F163 + F164` Fusion):**
       Specializes `F164`'s general-observable `d4_dobrushin_uniform_exp_clustering_4d` to the
       purely spatial `(0, 0, 0)` triangle `spatialTriIdxD4 = 36 = (6, 8, 10)` so `d_G = 0` and
       `d_F = 2 * k` **exactly** — yielding constant **`3`** independent of BOTH `L` AND `β`,
       plus the exact finite-torus telescoping contraction and effective-mass floor! -/
theorem d4_spatial_correlator_uniform_spectral_decay_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 16 : ℝ)) :
    (∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L →
      ∀ (k : ℕ), 2 * k ≤ L / 2 →
        0 ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ∧
        sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤ 3 * (16 * β) ^ (2 * k)) ∧
    (∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L →
      ∀ (k : ℕ), 1 ≤ k → 2 * k ≤ L / 2 →
        sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1 ^ k ≤
          sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0 ^ (k - 1) *
            (3 * (16 * β) ^ (2 * k))) ∧
    (0 < β → ∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L →
      ∀ (k : ℕ), 1 ≤ k → 2 * k ≤ L / 2 →
        0 < sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0 →
        0 < sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1 →
        -(1 / 2 : ℝ) * Real.log (sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1 /
            sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0) ≥
          -Real.log (16 * β) -
            (1 / (2 * (k : ℝ))) * Real.log (3 / sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0)) := by
  have hbound : ∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L →
      ∀ (k : ℕ), 2 * k ≤ L / 2 →
        0 ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ∧
        sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤ 3 * (16 * β) ^ (2 * k) := by
    intro L _ hEven hL4 k hk
    have hsp_edges : ∀ e ∈ triEdgesD4 L hEven (originSiteD4 L) spatialTriIdxD4,
        e.1.1.1.val = 0 ∧ 6 ≤ e.2.val := by
      intro e he; unfold triEdgesD4 spatialTriIdxD4 at he
      have htr : tri96 ⟨36, by decide⟩ = (6, 8, 10) := by decide
      simp only [htr, Finset.mem_insert, Finset.mem_singleton] at he
      rcases he with rfl | rfl | rfl
      · exact ⟨rfl, by dsimp [edgeOfRootD4]; norm_num⟩
      · exact ⟨shift_origin_r6_time L hEven, by dsimp [edgeOfRootD4]; norm_num⟩
      · exact ⟨rfl, by dsimp [edgeOfRootD4]; norm_num⟩
    have hF_c := spatialTriObsD4_cont L hEven
    have hF_slice0 := spatialTriObsD4_slice0 L hEven
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
    have hchi_bd : ∀ U : SUNGroup 3, |sunChar 3 U| ≤ 1 := fun U => (h265.2.2.1 U).1
    have hpos := (d4_slice_correlator_pos_and_log_convex_4d L hEven hL4 β (spatialTriObsD4 L hEven) hF_c hF_slice0).1
      k (le_trans (Nat.le_mul_of_pos_left k (by decide : 0 < 2)) hk)
    refine ⟨hpos, ?_⟩
    have h2k_even : Even (2 * k + 0) := by rw [add_zero]; exact even_two_mul k
    let SG := triEdgesD4 L hEven (originSiteD4 L) spatialTriIdxD4
    let SF := SG.image (shiftWithLinkD4 L hEven (2 * k) 0 h2k_even)
    let b0 : (SiteD4 L × Fin 12) → ℝ := fun v => if v ∈ SG then 2 else 0
    let Hk : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω => spatialTriObsD4 L hEven ((tau2D4 L hEven)^[k] ω)
    have hHk_c : Continuous Hk := hF_c.comp (by
      have heq : (tau2D4 L hEven (G := SUNGroup 3))^[k] =
          shiftWithFieldD4 L hEven (2 * k) 0 h2k_even := funext (tau2D4_iterate_eq L hEven k)
      rw [heq]; exact (shiftWithFieldD4_homeoMul L hEven (2 * k) 0 h2k_even).continuous)
    have hF_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ SF, ω₁ e = ω₂ e) →
        Hk ω₁ = Hk ω₂ := by
      intro ω₁ ω₂ heq; dsimp [Hk]; rw [tau2D4_iterate_eq, tau2D4_iterate_eq]
      unfold spatialTriObsD4; congr 1
      have htr : tri96 spatialTriIdxD4 = (6, 8, 10) := by decide
      unfold triHolonomyD4; rw [htr]; dsimp only
      have hlink : ∀ (x : SiteD4 L) (r : Fin 24),
          edgeOfRootD4 L hEven x r ∈ SG →
          linkDirD4 L hEven (shiftWithFieldD4 L hEven (2 * k) 0 h2k_even ω₁) x r =
          linkDirD4 L hEven (shiftWithFieldD4 L hEven (2 * k) 0 h2k_even ω₂) x r := by
        intro x r hm; rw [linkDirD4_shiftWithFieldD4, linkDirD4_shiftWithFieldD4]
        unfold linkDirD4; unfold edgeOfRootD4 at hm
        by_cases h : r.val < 12
        · simp only [h, ↓reduceDIte] at hm ⊢
          exact heq _ (Finset.mem_image.mpr ⟨(x, ⟨r.val, h⟩), hm, rfl⟩)
        · simp only [h, ↓reduceDIte] at hm ⊢
          have hmem : shiftWithLinkD4 L hEven (2 * k) 0 h2k_even
              (shiftSiteD4 L hEven x r, ⟨r.val - 12, by have := r.isLt; exact Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h) this⟩) ∈ SF :=
            Finset.mem_image.mpr ⟨_, hm, rfl⟩
          rw [shiftWithLinkD4, shiftWithSiteD4_step_comm] at hmem
          exact congrArg Inv.inv (heq _ hmem)
      rw [hlink _ 6 (by simp [SG, triEdgesD4, htr]),
          hlink _ 10 (by simp [SG, triEdgesD4, htr]),
          hlink _ 8 (by simp [SG, triEdgesD4, htr])]
    have hG_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ SG, ω₁ e = ω₂ e) →
        spatialTriObsD4 L hEven ω₁ = spatialTriObsD4 L hEven ω₂ := by
      intro ω₁ ω₂ heq; unfold spatialTriObsD4; congr 1
      have htr : tri96 spatialTriIdxD4 = (6, 8, 10) := by decide
      unfold triHolonomyD4; rw [htr]; dsimp only
      have hlink : ∀ (x : SiteD4 L) (r : Fin 24),
          edgeOfRootD4 L hEven x r ∈ SG →
          linkDirD4 L hEven ω₁ x r = linkDirD4 L hEven ω₂ x r := by
        intro x r hm; unfold linkDirD4; unfold edgeOfRootD4 at hm
        by_cases h : r.val < 12
        · simp only [h, ↓reduceDIte] at hm ⊢; exact heq _ hm
        · simp only [h, ↓reduceDIte] at hm ⊢; exact congrArg Inv.inv (heq _ hm)
      rw [hlink _ 6 (by simp [SG, triEdgesD4, htr]),
          hlink _ 10 (by simp [SG, triEdgesD4, htr]),
          hlink _ 8 (by simp [SG, triEdgesD4, htr])]
    have hsum_b0 : ∑ v ∈ SG, b0 v ≤ 6 := by
      have hSG_card : SG.card ≤ 3 := by
        unfold SG triEdgesD4; exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (Finset.card_le_two))
      calc ∑ v ∈ SG, b0 v = ∑ _v ∈ SG, (2 : ℝ) := Finset.sum_congr rfl fun v hv => by simp [b0, hv]
        _ = (SG.card : ℝ) * 2 := by simp
        _ ≤ 3 * 2 := mul_le_mul_of_nonneg_right (by exact_mod_cast hSG_card) (by norm_num)
        _ = 6 := by norm_num
    have h2k_lt : 2 * k < L := by
      have := Nat.mul_div_le L 2; by_cases hz : k = 0
      · subst hz; exact NeZero.pos L
      · linarith
    have hmain := d4_dobrushin_uniform_exp_clustering_4d L hEven hL4 β hβ0 hβ SF SG Hk
      (spatialTriObsD4 L hEven) hHk_c hF_c hF_supp hG_supp
      2 (by norm_num)
      (fun ω₁ ω₂ => by
        dsimp [Hk, spatialTriObsD4]
        calc _ ≤ |sunChar 3 _| + |sunChar 3 _| := abs_sub _ _
          _ ≤ 1 + 1 := add_le_add (hchi_bd _) (hchi_bd _)
          _ = 2 := by norm_num)
      b0 (fun v => by dsimp [b0]; split_ifs <;> norm_num)
      (fun v hv => by simp [b0, hv])
      (fun v ω u₁ u₂ => by
        dsimp [b0]; by_cases hv : v ∈ SG
        · rw [if_pos hv]; dsimp [spatialTriObsD4]
          calc _ ≤ |sunChar 3 _| + |sunChar 3 _| := abs_sub _ _
            _ ≤ 1 + 1 := add_le_add (hchi_bd _) (hchi_bd _)
            _ = 2 := by norm_num
        · rw [if_neg hv]
          have heq := hG_supp (updateLinkD4 L ω v u₁) (updateLinkD4 L ω v u₂) fun z hz => by
            unfold updateLinkD4; simp [show z ≠ v from fun h => hv (h ▸ hz)]
          rw [heq, sub_self, abs_zero])
      0 (NeZero.pos L) (2 * k) 0
      (fun u hu => by
        rcases Finset.mem_image.mp hu with ⟨v, hv, rfl⟩
        have hv0 := (hsp_edges v hv).1
        dsimp [shiftWithLinkD4, shiftWithSiteD4]; rw [hv0, zero_add, Nat.mod_eq_of_lt h2k_lt]
        rw [torusTimeDist_two_mul_zero L k hk])
      (fun v hv => by rw [(hsp_edges v hv).1]; unfold torusTimeDist; simp)
    have hcov_sym : sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k =
        wilsonCovD4 L hEven β Hk (spatialTriObsD4 L hEven) := by
      unfold sliceCorr2mD4 wilsonCovD4 wilsonExpectD4; congr 1
      refine integral_congr_ae (Filter.Eventually.of_forall fun ω => by dsimp [Hk]; ring)
    rw [← hcov_sym, Nat.sub_zero] at hmain
    refine le_trans (le_trans (le_abs_self _) hmain) ?_
    exact mul_le_mul_of_nonneg_right (by linarith) (pow_nonneg (by linarith) _)
  refine ⟨hbound, ?_, ?_⟩
  · intro L _ hEven hL4 k hk1 hk
    have htel := (d4_slice_correlator_pos_and_log_convex_4d L hEven hL4 β (spatialTriObsD4 L hEven)
      (spatialTriObsD4_cont L hEven) (spatialTriObsD4_slice0 L hEven)).2.2
      k hk1 (le_trans (Nat.le_mul_of_pos_left k (by decide : 0 < 2)) hk)
    have hbd_k := (hbound L hEven hL4 k hk).2
    have hC0_nn := (hbound L hEven hL4 0 (by simp)).1
    exact le_trans htel (mul_le_mul_of_nonneg_left hbd_k (pow_nonneg hC0_nn _))
  · intro hβ_pos L _ hEven hL4 k hk1 hk hC0_pos hC1_pos
    set C0 := sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 0
    set C1 := sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) 1
    set Ck := sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k
    have htel := (d4_slice_correlator_pos_and_log_convex_4d L hEven hL4 β (spatialTriObsD4 L hEven)
      (spatialTriObsD4_cont L hEven) (spatialTriObsD4_slice0 L hEven)).2.2
      k hk1 (le_trans (Nat.le_mul_of_pos_left k (by decide : 0 < 2)) hk)
    have hbd_k := (hbound L hEven hL4 k hk).2
    have hrat_pow : (C1 / C0) ^ k ≤ (3 / C0) * (16 * β) ^ (2 * k) := by
      have hpow0 : C0 ^ k = C0 ^ (k - 1) * C0 := by rw [← pow_succ, Nat.sub_add_cancel hk1]
      rw [div_pow, div_le_iff₀ (pow_pos hC0_pos k)]
      calc C1 ^ k ≤ C0 ^ (k - 1) * Ck := htel
        _ ≤ C0 ^ (k - 1) * (3 * (16 * β) ^ (2 * k)) := mul_le_mul_of_nonneg_left hbd_k (pow_nonneg (le_of_lt hC0_pos) _)
        _ = (3 / C0) * (16 * β) ^ (2 * k) * C0 ^ k := by
            rw [hpow0, show (3 / C0) * (16 * β) ^ (2 * k) * (C0 ^ (k - 1) * C0) =
                (3 / C0 * C0) * (C0 ^ (k - 1) * (16 * β) ^ (2 * k)) by ring,
                div_mul_cancel₀ 3 (ne_of_gt hC0_pos)]; ring
    have hlog := Real.log_le_log (pow_pos (div_pos hC1_pos hC0_pos) k) hrat_pow
    rw [Real.log_pow, Real.log_mul (by positivity) (by positivity), Real.log_pow] at hlog
    have hk_pos : (0 : ℝ) < (k : ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le (by decide) hk1)
    have hdiv := (div_le_div_iff_of_pos_right (by positivity : (0 : ℝ) < 2 * (k : ℝ))).mpr hlog
    have h1 : (k : ℝ) * Real.log (C1 / C0) / (2 * (k : ℝ)) = (1 / 2 : ℝ) * Real.log (C1 / C0) := by
      rw [show (k : ℝ) * Real.log (C1 / C0) / (2 * (k : ℝ)) = ((k : ℝ) / (k : ℝ)) * ((1 / 2 : ℝ) * Real.log (C1 / C0)) by ring,
          div_self (ne_of_gt hk_pos), one_mul]
    have h2 : (Real.log (3 / C0) + ((2 * k : ℕ) : ℝ) * Real.log (16 * β)) / (2 * (k : ℝ)) =
        (1 / (2 * (k : ℝ))) * Real.log (3 / C0) + Real.log (16 * β) := by
      rw [add_div, Nat.cast_mul, Nat.cast_ofNat,
          show 2 * (k : ℝ) * Real.log (16 * β) / (2 * (k : ℝ)) = Real.log (16 * β) by
            exact mul_div_cancel_left₀ _ (by positivity)]; ring
    rw [h1, h2] at hdiv
    linarith

/-- Non-capstone `Check 3A` uniform-in-`L` spatial-correlator exponential decay (prefactor `3`, NO `1/(16β)²` blowup!). -/
theorem d4_spatial_correlator_check3a_prefactor3_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 16 : ℝ)) :
    ∃ m₀ : ℝ, 0 < m₀ ∧
      ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
        ∀ (k : ℕ), 2 * k ≤ L / 2 →
          0 ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ∧
          sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤
            3 * Real.exp (-m₀ * (2 * (k : ℝ))) := by
  have hbd := (d4_spatial_correlator_uniform_spectral_decay_4d β hβ0 hβ).1
  by_cases hβz : β = 0
  · subst hβz; refine ⟨1, by norm_num, fun L _ hEven hL4 k hk => ?_⟩
    obtain ⟨hp, hu⟩ := hbd L hEven hL4 k hk
    refine ⟨hp, ?_⟩
    by_cases hk0 : k = 0
    · subst hk0; simpa using hu
    · have : (0 : ℝ) ^ (2 * k) = 0 := zero_pow (by positivity)
      rw [mul_zero, this, mul_zero] at hu
      exact le_trans hu (by positivity)
  · have hα_pos : 0 < 16 * β := by linarith [lt_of_le_of_ne hβ0 (Ne.symm hβz)]
    have hα_lt1 : 16 * β < 1 := by linarith
    refine ⟨-Real.log (16 * β), neg_pos.mpr (Real.log_neg hα_pos hα_lt1),
            fun L _ hEven hL4 k hk => ?_⟩
    obtain ⟨hp, hu⟩ := hbd L hEven hL4 k hk
    refine ⟨hp, ?_⟩
    have hexp : Real.exp (-(-Real.log (16 * β)) * (2 * (k : ℝ))) = (16 * β) ^ (2 * k) := by
      rw [neg_neg, show (2 * (k : ℝ)) = ((2 * k : ℕ) : ℝ) by push_cast; rfl,
          Real.exp_mul, Real.exp_log hα_pos, Real.rpow_natCast]
    rwa [hexp]

/-! ## 7. Theorem 5: Milestone F165 Capstone -/

/-- 5. **Milestone F165 Capstone (Option B: `Δt = 2` OS Shift, Log-Convexity & Prefactor-3 Spectral Decay):**
       Fuses `F163` (exact `D₄` site reflection positivity) and `F164` (strong-coupling Dobrushin
       clustering) to prove unconditional finite-torus log-convexity (`∀ β ≥ 0`), prefactor-`3`
       uniform exponential decay (`0 ≤ C_L(2k) ≤ 3 * exp(-m₀ * 2k)` on `0 ≤ β < 1/16`), and the
       effective-mass lower bound `m_eff_L(0) ≥ -log(16β) - (1/(2k)) log(3/C_L(0))` for `0 < β < 1/16`.
       Preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`[1/16, β_max]`
       crossover `FLAG2` and continuum `FLAG3` remain strictly OPEN). -/
theorem milestone_f165_d4_two_step_log_convexity_and_spectral_decay_capstone_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 16 : ℝ))
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (∃ m₀ : ℝ, 0 < m₀ ∧
      ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
        ∀ (k : ℕ), 2 * k ≤ L / 2 →
          0 ≤ sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ∧
          sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) k ≤
            3 * Real.exp (-m₀ * (2 * (k : ℝ)))) ∧
    (∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
      ∀ (m : ℕ), 1 ≤ m → m + 1 ≤ L / 2 →
        sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) m ^ 2 ≤
          sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) (m - 1) *
            sliceCorr2mD4 L hEven β (spatialTriObsD4 L hEven) (m + 1)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false :=
  ⟨d4_spatial_correlator_check3a_prefactor3_4d β hβ0 hβ,
   fun L _ hEven hL4 m hm1 hm_hi =>
     (d4_slice_correlator_pos_and_log_convex_4d L hEven hL4 β (spatialTriObsD4 L hEven)
       (spatialTriObsD4_cont L hEven) (spatialTriObsD4_slice0 L hEven)).2.1 m hm1 hm_hi,
   hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge
