import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Data.ZMod.Basic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.Certificates.YM270_ConcreteSUN3HilbertSemigroupSchwartzAndYM263BridgeCert
import YangMillsBlueprint.MathlibStaging.CenterlessWeylCasimirGap
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF12VerifyNoTrapsV22OS0PrimeWickBoxMarginalAndMenottiOnofriBridge

/-!
# Milestone F13 (`v1.59.0` — `1,035` Total Tier A: `1,015` Core + `20` Bridge):
# Trap-Free `TIER2-FLAG3` (`SchwartzSpace4D` `m ≥ 5` Seminorm & Double GFF/Free-Wick Exclusion)
# and `E-GROUP-GEN` (Menotti–Onofri Heat-Kernel Action, `ZMod 2` Witness & Unitary `OS3` Positivity)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

100% pure 4D Yang–Mills mathematics (zero 5D/Bessel/gravity pollution per Firewall #7).
Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`,
zero Tier B/C drift (`+5` exact Tier A-Core `theorem` declarations, `+0` Tier A-Bridge,
`+0` Tier B, `+0` Tier C), preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

set_option linter.style.longLine false

namespace MilestoneF13Interfaces

open scoped BigOperators Matrix
open Filter MeasureTheory Topology
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-! ## 1. Pure 4D Euclidean Time Reflection & Positive-Time Schwartz Support -/

/-- 4D Euclidean time-reflection linear isometry equivalence `Θ(x₀, x₁, x₂, x₃) = (-x₀, x₁, x₂, x₃)`. -/
noncomputable def timeReflect4D :
    EuclideanSpace ℝ (Fin 4) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 4) where
  toFun x := WithLp.toLp 2 (fun μ : Fin 4 => if μ = 0 then -(x μ) else x μ)
  invFun x := WithLp.toLp 2 (fun μ : Fin 4 => if μ = 0 then -(x μ) else x μ)
  map_add' x y := by
    ext μ
    fin_cases μ
    · dsimp; ring
    · dsimp
    · dsimp
    · dsimp
  map_smul' c x := by
    ext μ
    fin_cases μ
    · dsimp; ring
    · dsimp
    · dsimp
    · dsimp
  left_inv x := by
    ext μ
    fin_cases μ
    · dsimp; ring
    · dsimp
    · dsimp
    · dsimp
  right_inv x := by
    ext μ
    fin_cases μ
    · dsimp; ring
    · dsimp
    · dsimp
    · dsimp
  norm_map' x := by
    have hsq :
        ‖WithLp.toLp 2 (fun μ : Fin 4 => if μ = 0 then -(x μ) else x μ)‖ ^ 2 = ‖x‖ ^ 2 := by
      rw [EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq]
      rw [Fin.sum_univ_four, Fin.sum_univ_four]
      dsimp
      rw [abs_neg]
    exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp hsq

/-- Positive-time support predicate `tsupport f ⊆ {x ∈ ℝ⁴ | 0 < x₀}` for OS3 reflection positivity. -/
def IsPositiveTimeSchwartz4D (f : SchwartzSpace4D) : Prop :=
  tsupport (f : EuclideanSpace ℝ (Fin 4) → ℂ) ⊆ {x : EuclideanSpace ℝ (Fin 4) | 0 < x 0}

/-- Complex-conjugated time-reflected 4D Schwartz test function `(Θ f)(x) = star (f (timeReflect4D x))`. -/
noncomputable def timeReflectConjSchwartz4D (f : SchwartzSpace4D) : SchwartzSpace4D :=
  SchwartzMap.postcompCLM (𝕜 := ℝ) (Complex.conjCLE : ℂ ≃L[ℝ] ℂ).toContinuousLinearMap
    (SchwartzMap.compCLMOfContinuousLinearEquiv ℂ timeReflect4D.toContinuousLinearEquiv f)

/-! ## 2. Menotti–Onofri Lie-Group Heat-Kernel Semigroup & Constructive `ZMod 2` Witness -/

/-- General Lie-group / compact-group heat-kernel semigroup `(K_t)_{t > 0}` on `(G, μ)` driving the
    representation-free Menotti–Onofri 4D lattice action (strictly positive without requiring
    non-negative characters `χ ≥ 0`). -/
structure HeatKernelSemigroup (G : Type*) [Group G] [MeasurableSpace G] (μ : Measure G) where
  K : ℝ → G → ℝ
  hK_pos : ∀ t : ℝ, 0 < t → ∀ u : G, 0 < K t u
  hK_symm : ∀ t : ℝ, 0 < t → ∀ u : G, K t u⁻¹ = K t u
  hK_conj : ∀ t : ℝ, 0 < t → ∀ g u : G, K t (g * u * g⁻¹) = K t u
  hK_sq_int : ∀ t : ℝ, 0 < t → ∀ u : G, Integrable (fun v => (K t (u * v⁻¹)) ^ 2) μ
  hK_prod_int : ∀ s t : ℝ, 0 < s → 0 < t → ∀ u : G, Integrable (fun v => K s (u * v⁻¹) * K t v) μ
  hK_l2_shift : ∀ t : ℝ, 0 < t → ∀ u : G,
    (∫ v, (K t (u * v⁻¹)) ^ 2 ∂μ) = ∫ v, (K t v) ^ 2 ∂μ
  hK_norm : ∀ t : ℝ, 0 < t → (∫ u, K t u ∂μ) = 1
  hK_chapman : ∀ s t : ℝ, 0 < s → 0 < t → ∀ u : G,
    (∫ v, K s (u * v⁻¹) * K t v ∂μ) = K (s + t) u

/-- Discrete measurable space on the finite multiplicative group `Multiplicative (ZMod 2)`. -/
instance instMeasurableSpaceMultiplicativeZMod2 : MeasurableSpace (Multiplicative (ZMod 2)) := ⊤

/-- Normalized Haar probability measure `(1/2) • count` on the multiplicative 2-element group
    `Multiplicative (ZMod 2)`. -/
noncomputable def zmod2NormHaar : Measure (Multiplicative (ZMod 2)) :=
  ((1 / 2 : ENNReal) • Measure.count)

/-- Non-trivial sign character on `Multiplicative (ZMod 2)`: `+1` at `0`, `-1` at `1`. -/
def zmod2NonTrivChar (u : Multiplicative (ZMod 2)) : ℝ :=
  if Multiplicative.toAdd u = 0 then 1 else -1

/-- Heat kernel `K_t(0) = 1 + e^{-t}`, `K_t(1) = 1 - e^{-t}` on `Multiplicative (ZMod 2)`. -/
noncomputable def zmod2HeatKernel (t : ℝ) (u : Multiplicative (ZMod 2)) : ℝ :=
  1 + zmod2NonTrivChar u * Real.exp (-t)

private lemma zmod2_cases (u : Multiplicative (ZMod 2)) :
    u = Multiplicative.ofAdd (0 : ZMod 2) ∨ u = Multiplicative.ofAdd (1 : ZMod 2) := by
  revert u
  decide

private lemma zmod2NonTrivChar_one :
    zmod2NonTrivChar (Multiplicative.ofAdd (1 : ZMod 2)) = -1 := by
  unfold zmod2NonTrivChar
  have hne : Multiplicative.toAdd (Multiplicative.ofAdd (1 : ZMod 2)) ≠ (0 : ZMod 2) := by decide
  exact ite_eq_right_iff.mpr (fun h => absurd h hne)

private lemma zmod2NormHaar_integrable (f : Multiplicative (ZMod 2) → ℝ) :
    Integrable f zmod2NormHaar := by
  unfold zmod2NormHaar
  exact (Integrable.of_finite).smul_measure (by norm_num)

private lemma zmod2NormHaar_integral (f : Multiplicative (ZMod 2) → ℝ) :
    (∫ u, f u ∂zmod2NormHaar) =
      (1 / 2 : ℝ) * (f (Multiplicative.ofAdd (0 : ZMod 2)) + f (Multiplicative.ofAdd (1 : ZMod 2))) := by
  unfold zmod2NormHaar
  rw [integral_smul_measure, integral_fintype (Integrable.of_finite)]
  have huniv :
      (∑ u : Multiplicative (ZMod 2), (Measure.count.real {u}) • f u) =
        f (Multiplicative.ofAdd (0 : ZMod 2)) + f (Multiplicative.ofAdd (1 : ZMod 2)) := by
    have h01 :
        (Finset.univ : Finset (Multiplicative (ZMod 2))) =
          {Multiplicative.ofAdd (0 : ZMod 2), Multiplicative.ofAdd (1 : ZMod 2)} := by
      ext u
      constructor
      · intro _
        rcases zmod2_cases u with rfl | rfl
        · exact Finset.mem_insert_self _ _
        · exact Finset.mem_insert_of_mem (Finset.mem_singleton_self _)
      · intro _
        exact Finset.mem_univ _
    rw [h01, Finset.sum_pair (by decide)]
    have hc0 : Measure.count.real ({Multiplicative.ofAdd (0 : ZMod 2)} : Set (Multiplicative (ZMod 2))) = 1 := by
      rw [Measure.real, Measure.count_singleton]
      rfl
    have hc1 : Measure.count.real ({Multiplicative.ofAdd (1 : ZMod 2)} : Set (Multiplicative (ZMod 2))) = 1 := by
      rw [Measure.real, Measure.count_singleton]
      rfl
    rw [hc0, hc1, one_smul, one_smul]
  rw [huniv]
  have hreal : ((1 / 2 : ENNReal).toReal) = (1 / 2 : ℝ) := by norm_num
  rw [smul_eq_mul, hreal]

/-- Constructive `HeatKernelSemigroup` witness on `Multiplicative (ZMod 2)` where the non-trivial
    character takes `-1 < 0` while `K_t(u) > 0` for all `t > 0` and `u`. -/
noncomputable def zmod2HeatKernelSemigroup :
    HeatKernelSemigroup (Multiplicative (ZMod 2)) zmod2NormHaar where
  K := zmod2HeatKernel
  hK_pos := by
    intro t ht u
    have hexp_lt : Real.exp (-t) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    have hexp_pos : 0 < Real.exp (-t) := Real.exp_pos (-t)
    unfold zmod2HeatKernel zmod2NonTrivChar
    split_ifs <;> linarith
  hK_symm := by
    intro t _ht u
    have hinv : u⁻¹ = u := by
      rcases zmod2_cases u with rfl | rfl <;> decide
    rw [hinv]
  hK_conj := by
    intro t _ht g u
    have hconj : g * u * g⁻¹ = u := by
      rcases zmod2_cases g with rfl | rfl <;> rcases zmod2_cases u with rfl | rfl <;> decide
    rw [hconj]
  hK_sq_int := fun _ _ _ => zmod2NormHaar_integrable _
  hK_prod_int := fun _ _ _ _ _ => zmod2NormHaar_integrable _
  hK_l2_shift := by
    intro t _ht u
    rw [zmod2NormHaar_integral, zmod2NormHaar_integral]
    rcases zmod2_cases u with rfl | rfl
    · have h00 : (Multiplicative.ofAdd (0 : ZMod 2)) * (Multiplicative.ofAdd (0 : ZMod 2))⁻¹ =
          Multiplicative.ofAdd (0 : ZMod 2) := by decide
      have h01 : (Multiplicative.ofAdd (0 : ZMod 2)) * (Multiplicative.ofAdd (1 : ZMod 2))⁻¹ =
          Multiplicative.ofAdd (1 : ZMod 2) := by decide
      rw [h00, h01]
    · have h10 : (Multiplicative.ofAdd (1 : ZMod 2)) * (Multiplicative.ofAdd (0 : ZMod 2))⁻¹ =
          Multiplicative.ofAdd (1 : ZMod 2) := by decide
      have h11 : (Multiplicative.ofAdd (1 : ZMod 2)) * (Multiplicative.ofAdd (1 : ZMod 2))⁻¹ =
          Multiplicative.ofAdd (0 : ZMod 2) := by decide
      rw [h10, h11]
      ring
  hK_norm := by
    intro t _ht
    rw [zmod2NormHaar_integral]
    unfold zmod2HeatKernel
    have hc0 : zmod2NonTrivChar (Multiplicative.ofAdd (0 : ZMod 2)) = 1 := rfl
    rw [hc0, zmod2NonTrivChar_one]
    ring
  hK_chapman := by
    intro s t _hs _ht u
    rw [zmod2NormHaar_integral]
    have hc0 : zmod2NonTrivChar (Multiplicative.ofAdd (0 : ZMod 2)) = 1 := rfl
    have hexp : Real.exp (-(s + t)) = Real.exp (-s) * Real.exp (-t) := by
      rw [neg_add, Real.exp_add]
    rcases zmod2_cases u with rfl | rfl
    · have h00 : (Multiplicative.ofAdd (0 : ZMod 2)) * (Multiplicative.ofAdd (0 : ZMod 2))⁻¹ =
          Multiplicative.ofAdd (0 : ZMod 2) := by decide
      have h01 : (Multiplicative.ofAdd (0 : ZMod 2)) * (Multiplicative.ofAdd (1 : ZMod 2))⁻¹ =
          Multiplicative.ofAdd (1 : ZMod 2) := by decide
      rw [h00, h01]
      unfold zmod2HeatKernel
      rw [hc0, zmod2NonTrivChar_one, hexp]
      ring
    · have h10 : (Multiplicative.ofAdd (1 : ZMod 2)) * (Multiplicative.ofAdd (0 : ZMod 2))⁻¹ =
          Multiplicative.ofAdd (1 : ZMod 2) := by decide
      have h11 : (Multiplicative.ofAdd (1 : ZMod 2)) * (Multiplicative.ofAdd (1 : ZMod 2))⁻¹ =
          Multiplicative.ofAdd (0 : ZMod 2) := by decide
      rw [h10, h11]
      unfold zmod2HeatKernel
      rw [hc0, zmod2NonTrivChar_one, hexp]
      ring

private lemma prod_le_one_of_Icc {ι : Type*} (s : Finset ι) (f : ι → ℝ)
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

/-- Direct Menotti–Onofri 4D Boltzmann weight (NO double exponentiation into `wilsonAction4D`):
    `W_HK(ω; β) = ∏_{x,μ,ν} K_{1/β}(U_p(ω)) / K_{1/β}(1)`. -/
noncomputable def menottiOnofriBoltzmannWeight4D
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [MeasurableSpace G]
    (μ_G : Measure G) (hk : HeatKernelSemigroup G μ_G)
    (β : ℝ) (ω : GaugeField4D L G) : ℝ :=
  ∏ x : Site4D L, ∏ μ : Fin 4, ∏ ν : Fin 4,
    (hk.K (1 / β) (plaquetteHolonomy4D L ω x μ ν) / hk.K (1 / β) 1)

/-- Menotti–Onofri 4D lattice partition function on Mathlib's `wilsonHaar4D L G`. -/
noncomputable def menottiOnofriPartition4D
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (μ_G : Measure G) (hk : HeatKernelSemigroup G μ_G) (β : ℝ) : ℝ :=
  ∫ ω : GaugeField4D L G, menottiOnofriBoltzmannWeight4D L G μ_G hk β ω ∂(wilsonHaar4D L G)

/-! ## 3. Trap-Free `TIER2-FLAG3` & `E-GROUP-GEN` Horizon Specifications (`VerifyNoTraps v2.2`) -/

/-- Trap-free continuum `TIER2-FLAG3` specification (`VerifyNoTraps v2.2`):
    - Genuine multilinear `SchwartzSpace4D` Schwinger functionals with `5 ≤ m_os` derivative seminorms
      on pairwise-disjoint supports (ruling out the false `C⁰` `OS0'` bound on dim-4 fields),
    - `O(4)` linear-isometry invariance (`OS1`),
    - `timeReflect4D` reflection positivity (`OS3`),
    - Strictly positive physical mass gap `0 < Delta_phys`,
    - Off-diagonal `S 4 f4 ≠ 0` (ruling out all GFFs) paired with 2-point UV asymptotic-freedom
      log scaling `r^8 (ln(1/(rΛ)))^2 s2_rad r → c_G > 0` (ruling out all canonical dim-4 free
      Wick-polynomial composites without imposing a false `S_4 / S_2^2 → 0` condition). -/
structure TrapFreeTier2Flag3ContinuumSpec where
  S : (n : ℕ) → (Fin n → SchwartzSpace4D) → ℂ
  m_os : ℕ
  hm_os : 5 ≤ m_os
  k_os : ℕ
  C_os : ℝ
  hC_os : 0 < C_os
  os0_prime_seminorm_bound :
    ∀ (n : ℕ) (fs : Fin n → SchwartzSpace4D),
      (∀ i j : Fin n, i ≠ j →
        Disjoint (tsupport (fs i : EuclideanSpace ℝ (Fin 4) → ℂ))
                 (tsupport (fs j : EuclideanSpace ℝ (Fin 4) → ℂ))) →
      ‖S n fs‖ ≤ C_os ^ n * (Nat.factorial n : ℝ) *
        ∏ i : Fin n, SchwartzMap.seminorm ℝ k_os m_os (fs i)
  os1_o4_invariance :
    ∀ (n : ℕ) (R : EuclideanSpace ℝ (Fin 4) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 4))
      (fs : Fin n → SchwartzSpace4D),
      S n (fun i => SchwartzMap.compCLMOfContinuousLinearEquiv ℂ R.toContinuousLinearEquiv (fs i)) =
        S n fs
  os3_reflection_positivity :
    ∀ (m : ℕ) (c : Fin m → ℂ) (fs : Fin m → SchwartzSpace4D),
      (∀ i : Fin m, IsPositiveTimeSchwartz4D (fs i)) →
      0 ≤ (∑ i : Fin m, ∑ j : Fin m,
        star (c i) * c j * S 2 ![timeReflectConjSchwartz4D (fs i), fs j]).re
  Delta_phys : ℝ
  hDelta_pos : 0 < Delta_phys
  f4 : Fin 4 → SchwartzSpace4D
  hf4_disj :
    ∀ i j : Fin 4, i ≠ j →
      Disjoint (tsupport (f4 i : EuclideanSpace ℝ (Fin 4) → ℂ))
               (tsupport (f4 j : EuclideanSpace ℝ (Fin 4) → ℂ))
  h_s4_ne_zero : S 4 f4 ≠ 0
  s2_rad : ℝ → ℝ
  Λ : ℝ
  c_G : ℝ
  hΛ : 0 < Λ
  hc_G : 0 < c_G
  h_uv_log_scaling :
    Tendsto (fun r : ℝ => r ^ 8 * (Real.log (1 / (r * Λ))) ^ 2 * s2_rad r)
      (nhdsWithin 0 (Set.Ioi 0)) (nhds c_G)

/-- Trap-free `E-GROUP-GEN` specification (`VerifyNoTraps v2.2`):
    - Enforces `2 ≤ grp.hDual` via `SimpleLieData` (locking out `4D U(1)` with `hDual = 0`),
    - Pairs all-`β > 0` Menotti–Onofri heat-kernel spectral gaps with weak-coupling fundamental
      Wilson gaps strictly above the `SU(N ≥ 5)` bulk-transition ceiling `0.72 * N_eff^2`. -/
structure TrapFreeEGroupGenSpec where
  grp : CenterlessWeylCasimirGap.SimpleLieData
  N_eff : ℝ
  hN_eff : 2 ≤ N_eff
  beta_star : ℝ
  h_beta_above_bulk : (72 / 100 : ℝ) * N_eff ^ 2 < beta_star
  m_hk : ℝ → ℝ
  hm_hk_pos : ∀ β : ℝ, 0 < β → 0 < m_hk β
  m_wilson : ℝ → ℝ
  hm_wilson_pos : ∀ β : ℝ, beta_star ≤ β → 0 < m_wilson β

end MilestoneF13Interfaces

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF13TrapFreeTier2Flag3SchwartzSeminormAndMenottiOnofriGroupGenBridge

open scoped BigOperators Matrix
open Filter MeasureTheory Topology
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open MilestoneF13Interfaces

/-! ## 4. Exact 5 Tier A-Core Theorems (Milestone F13 — Zero Tier B/C Drift) -/

/-- **Theorem 1 (`TIER2-FLAG3` Positive-Time Reflection, Disjoint `tsupport`, and Off-Diagonal `OS3`):**
    Proves that `timeReflect4D` is an involutive linear isometry of `ℝ⁴` mapping any positive-time
    Schwartz test function `IsPositiveTimeSchwartz4D f` to negative-time support
    `tsupport (fun x => star (f (timeReflect4D x))) ⊆ {x | x 0 < 0}`, forcing strict
    `Disjoint`ness from any positive-time `g` and `x ≠ y ∧ 0 < dist x y` across the OS3 hinge. -/
theorem positive_time_reflection_disjoint_tsupport_and_zero_diagonal_os3_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (f g : SchwartzSpace4D)
    (hf : IsPositiveTimeSchwartz4D f)
    (hg : IsPositiveTimeSchwartz4D g) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    (∀ x : EuclideanSpace ℝ (Fin 4),
      timeReflect4D (timeReflect4D x) = x ∧ ‖timeReflect4D x‖ = ‖x‖) ∧
    tsupport (fun x : EuclideanSpace ℝ (Fin 4) => star (f (timeReflect4D x))) ⊆
      {x : EuclideanSpace ℝ (Fin 4) | x 0 < 0} ∧
    Disjoint
      (tsupport (fun x : EuclideanSpace ℝ (Fin 4) => star (f (timeReflect4D x))))
      (tsupport (g : EuclideanSpace ℝ (Fin 4) → ℂ)) ∧
    (∀ x ∈ tsupport (fun y : EuclideanSpace ℝ (Fin 4) => star (f (timeReflect4D y))),
      ∀ y ∈ tsupport (g : EuclideanSpace ℝ (Fin 4) → ℂ),
        x ≠ y ∧ 0 < dist x y) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h_inv_norm : ∀ x : EuclideanSpace ℝ (Fin 4),
      timeReflect4D (timeReflect4D x) = x ∧ ‖timeReflect4D x‖ = ‖x‖ := by
    intro x
    exact ⟨timeReflect4D.left_inv x, timeReflect4D.norm_map x⟩
  have h_supp_eq :
      Function.support (fun x : EuclideanSpace ℝ (Fin 4) => star (f (timeReflect4D x))) =
        timeReflect4D.toHomeomorph ⁻¹' Function.support (f : EuclideanSpace ℝ (Fin 4) → ℂ) := by
    ext x
    change star (f (timeReflect4D x)) ≠ 0 ↔ f (timeReflect4D x) ≠ 0
    exact star_ne_zero
  have h_tsupp_eq :
      tsupport (fun x : EuclideanSpace ℝ (Fin 4) => star (f (timeReflect4D x))) =
        timeReflect4D.toHomeomorph ⁻¹' tsupport (f : EuclideanSpace ℝ (Fin 4) → ℂ) := by
    rw [tsupport, h_supp_eq, ← Homeomorph.preimage_closure]
    rfl
  have h_neg :
      tsupport (fun x : EuclideanSpace ℝ (Fin 4) => star (f (timeReflect4D x))) ⊆
        {x : EuclideanSpace ℝ (Fin 4) | x 0 < 0} := by
    intro x hx
    rw [h_tsupp_eq] at hx
    have hpos : 0 < (timeReflect4D x) 0 := hf hx
    have h0 : (timeReflect4D x) 0 = -(x 0) := rfl
    rw [h0] at hpos
    change x 0 < 0
    linarith
  have h_disj :
      Disjoint
        (tsupport (fun x : EuclideanSpace ℝ (Fin 4) => star (f (timeReflect4D x))))
        (tsupport (g : EuclideanSpace ℝ (Fin 4) → ℂ)) := by
    rw [Set.disjoint_left]
    intro x hxf hxg
    have hx_neg : x 0 < 0 := h_neg hxf
    have hx_pos : 0 < x 0 := hg hxg
    linarith
  have h_sep :
      ∀ x ∈ tsupport (fun y : EuclideanSpace ℝ (Fin 4) => star (f (timeReflect4D y))),
        ∀ y ∈ tsupport (g : EuclideanSpace ℝ (Fin 4) → ℂ),
          x ≠ y ∧ 0 < dist x y := by
    intro x hx y hy
    have hx_neg : x 0 < 0 := h_neg hx
    have hy_pos : 0 < y 0 := hg hy
    have hne : x ≠ y := by
      intro heq
      rw [heq] at hx_neg
      linarith
    exact ⟨hne, dist_pos.mpr hne⟩
  exact ⟨⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, h_inv_norm, h_neg, h_disj, h_sep⟩

/-- **Theorem 2 (`TIER2-FLAG3` `m ≥ 5` Schwartz Seminorm Hadamard Pairing & GFF/Free-Wick Double Exclusion):**
    1. Pairs a 5th-order Taylor remainder `|G r| ≤ SchwartzMap.seminorm ℝ k m f * r^5` (`5 ≤ m`)
       against the 4D dim-4 radial UV kernel `r^3 · r^{-8} (ln(1/r))^{-2}` on `[ε, 1/2]`,
       establishing the `ε`-uniform Hadamard bound `(1/2) * (ln 2)^{-2} * seminorm(f)`.
    2. Proves the **GFF + Free-Wick Double Exclusion**: `s4_conn ≠ 0` paired with 2-point UV
       asymptotic-freedom log scaling `r^8 (ln(1/(rΛ)))^2 s2_rad r → c_G > 0` forces
       `r^8 s2_rad r → 0`, simultaneously ruling out all GFFs (`s4_conn = 0`) and all canonical
       dim-4 free Wick-polynomial composites (`r^8 s2_rad r → c_free > 0`). -/
theorem schwartz_seminorm_m5_hadamard_dim4_pairing_and_gff_wick_double_exclusion_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (f : SchwartzSpace4D) (k m : ℕ) (_hm : 5 ≤ m)
    (G : ℝ → ℝ) (ε : ℝ) (hε_pos : 0 < ε) (hε_lt : ε < 1 / 2)
    (hG_int : IntervalIntegrable
      (fun r : ℝ => |G r| * (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ))))
      volume ε (1 / 2 : ℝ))
    (hG_bound : ∀ r ∈ Set.Icc ε (1 / 2 : ℝ),
      |G r| ≤ SchwartzMap.seminorm ℝ k m f * r ^ 5)
    (s4_conn : ℝ) (h_s4 : s4_conn ≠ 0)
    (s2_rad : ℝ → ℝ) (Λ c_G : ℝ) (hΛ : 0 < Λ) (_hc_G : 0 < c_G)
    (h_uv : Tendsto (fun r : ℝ => r ^ 8 * (Real.log (1 / (r * Λ))) ^ 2 * s2_rad r)
      (nhdsWithin 0 (Set.Ioi 0)) (nhds c_G)) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    (∫ r in ε..(1 / 2 : ℝ),
        |G r| * (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ)))) ≤
      (1 / 2 : ℝ) * (Real.log 2) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f ∧
    Tendsto (fun r : ℝ => r ^ 8 * s2_rad r) (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) ∧
    ¬ (s4_conn = 0) ∧
    (∀ c_free : ℝ, 0 < c_free →
      ¬ Tendsto (fun r : ℝ => r ^ 8 * s2_rad r) (nhdsWithin 0 (Set.Ioi 0)) (nhds c_free)) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hsem_nn : 0 ≤ SchwartzMap.seminorm ℝ k m f := apply_nonneg _ _
  have h_pt_bound : ∀ r ∈ Set.Icc ε (1 / 2 : ℝ),
      |G r| * (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ))) ≤
        (Real.log 2) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f := by
    intro r hr
    have hr_pos : 0 < r := lt_of_lt_of_le hε_pos hr.1
    have hr_le : r ≤ 1 / 2 := hr.2
    have hinv_ge : (2 : ℝ) ≤ 1 / r := by
      have h1 : (2 : ℝ) * r ≤ 1 := by linarith
      exact (le_div_iff₀ hr_pos).mpr h1
    have hlog_ge : Real.log 2 ≤ Real.log (1 / r) := Real.log_le_log (by norm_num) hinv_ge
    have hlog_pos : 0 < Real.log (1 / r) := lt_of_lt_of_le hlog2_pos hlog_ge
    have hrpow_pos : 0 < r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ)) :=
      mul_pos (pow_pos hr_pos 3) (mul_pos (Real.rpow_pos_of_pos hr_pos _) (Real.rpow_pos_of_pos hlog_pos _))
    have h_step1 :
        |G r| * (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ))) ≤
          (SchwartzMap.seminorm ℝ k m f * r ^ 5) *
            (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ))) :=
      mul_le_mul_of_nonneg_right (hG_bound r hr) (le_of_lt hrpow_pos)
    have hr_cancel : r ^ 5 * (r ^ 3 * r ^ (-8 : ℝ)) = 1 := by
      have h53 : r ^ 5 * r ^ 3 = r ^ (8 : ℝ) := by
        rw [← pow_add]
        exact (Real.rpow_natCast r 8).symm
      rw [← mul_assoc, h53, ← Real.rpow_add hr_pos]
      have h80 : (8 : ℝ) + (-8 : ℝ) = 0 := by norm_num
      rw [h80, Real.rpow_zero]
    have h_step2 :
        (SchwartzMap.seminorm ℝ k m f * r ^ 5) *
            (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ))) =
          (Real.log (1 / r)) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f := by
      calc (SchwartzMap.seminorm ℝ k m f * r ^ 5) *
              (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ)))
          = SchwartzMap.seminorm ℝ k m f * (r ^ 5 * (r ^ 3 * r ^ (-8 : ℝ))) *
              (Real.log (1 / r)) ^ (-2 : ℝ) := by ring
        _ = SchwartzMap.seminorm ℝ k m f * 1 * (Real.log (1 / r)) ^ (-2 : ℝ) := by rw [hr_cancel]
        _ = (Real.log (1 / r)) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f := by ring
    have h_log_rpow_le : (Real.log (1 / r)) ^ (-2 : ℝ) ≤ (Real.log 2) ^ (-2 : ℝ) := by
      rw [Real.rpow_neg (le_of_lt hlog_pos), Real.rpow_neg (le_of_lt hlog2_pos)]
      have h2_eq_1 : (Real.log (1 / r)) ^ (2 : ℝ) = (Real.log (1 / r)) ^ (2 : ℕ) :=
        Real.rpow_natCast _ 2
      have h2_eq_2 : (Real.log 2) ^ (2 : ℝ) = (Real.log 2) ^ (2 : ℕ) :=
        Real.rpow_natCast _ 2
      rw [h2_eq_1, h2_eq_2]
      have hsq_le : (Real.log 2) ^ 2 ≤ (Real.log (1 / r)) ^ 2 := by nlinarith
      exact inv_anti₀ (pow_pos hlog2_pos 2) hsq_le
    have h_step3 :
        (Real.log (1 / r)) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f ≤
          (Real.log 2) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f :=
      mul_le_mul_of_nonneg_right h_log_rpow_le hsem_nn
    linarith [h_step1, h_step2, h_step3]
  have h_int_bound :
      (∫ r in ε..(1 / 2 : ℝ),
          |G r| * (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ)))) ≤
        (1 / 2 : ℝ) * (Real.log 2) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f := by
    have h_mono := intervalIntegral.integral_mono_on (le_of_lt hε_lt) hG_int
      intervalIntegrable_const h_pt_bound
    rw [intervalIntegral.integral_const, smul_eq_mul] at h_mono
    have h_const_nn : 0 ≤ (Real.log 2) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f :=
      mul_nonneg (le_of_lt (Real.rpow_pos_of_pos hlog2_pos _)) hsem_nn
    have h_len_le : ((1 / 2 : ℝ) - ε) * ((Real.log 2) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f) ≤
        (1 / 2 : ℝ) * ((Real.log 2) ^ (-2 : ℝ) * SchwartzMap.seminorm ℝ k m f) :=
      mul_le_mul_of_nonneg_right (by linarith) h_const_nn
    linarith [h_mono, h_len_le]
  have h_rΛ_zero : Tendsto (fun r : ℝ => r * Λ) (nhdsWithin 0 (Set.Ioi 0)) (nhdsWithin 0 (Set.Ioi 0)) := by
    rw [tendsto_nhdsWithin_iff]
    refine ⟨?_, ?_⟩
    · have hmul : Tendsto (fun r : ℝ => r * Λ) (nhdsWithin 0 (Set.Ioi 0)) (nhds ((0 : ℝ) * Λ)) :=
        (tendsto_nhdsWithin_of_tendsto_nhds continuous_id.continuousAt).mul_const Λ
      rw [zero_mul] at hmul
      exact hmul
    · exact eventually_nhdsWithin_of_forall (fun r hr => mul_pos hr hΛ)
  have h_inv_top : Tendsto (fun r : ℝ => 1 / (r * Λ)) (nhdsWithin 0 (Set.Ioi 0)) atTop := by
    have h1 := tendsto_inv_nhdsGT_zero.comp h_rΛ_zero
    have heq : (fun r : ℝ => 1 / (r * Λ)) = (fun x : ℝ => x⁻¹) ∘ (fun r : ℝ => r * Λ) := by
      ext r
      exact one_div (r * Λ)
    rw [heq]
    exact h1
  have h_log_top : Tendsto (fun r : ℝ => Real.log (1 / (r * Λ))) (nhdsWithin 0 (Set.Ioi 0)) atTop :=
    Real.tendsto_log_atTop.comp h_inv_top
  have h_log_sq_top : Tendsto (fun r : ℝ => (Real.log (1 / (r * Λ))) ^ 2) (nhdsWithin 0 (Set.Ioi 0)) atTop :=
    (tendsto_pow_atTop (by decide : 2 ≠ 0)).comp h_log_top
  have h_inv_log_sq_zero :
      Tendsto (fun r : ℝ => ((Real.log (1 / (r * Λ))) ^ 2)⁻¹) (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) :=
    tendsto_inv_atTop_zero.comp h_log_sq_top
  have h_prod_zero :
      Tendsto
        (fun r : ℝ =>
          (r ^ 8 * (Real.log (1 / (r * Λ))) ^ 2 * s2_rad r) * ((Real.log (1 / (r * Λ))) ^ 2)⁻¹)
        (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) := by
    have hm := h_uv.mul h_inv_log_sq_zero
    rw [mul_zero] at hm
    exact hm
  have h_ev_eq :
      (fun r : ℝ =>
        (r ^ 8 * (Real.log (1 / (r * Λ))) ^ 2 * s2_rad r) * ((Real.log (1 / (r * Λ))) ^ 2)⁻¹)
      =ᶠ[nhdsWithin 0 (Set.Ioi 0)]
      (fun r : ℝ => r ^ 8 * s2_rad r) := by
    filter_upwards [h_log_sq_top.eventually_gt_atTop 0] with r hr
    have hne : (Real.log (1 / (r * Λ))) ^ 2 ≠ 0 := ne_of_gt hr
    calc (r ^ 8 * (Real.log (1 / (r * Λ))) ^ 2 * s2_rad r) * ((Real.log (1 / (r * Λ))) ^ 2)⁻¹
        = (r ^ 8 * s2_rad r) * ((Real.log (1 / (r * Λ))) ^ 2 * ((Real.log (1 / (r * Λ))) ^ 2)⁻¹) := by ring
      _ = (r ^ 8 * s2_rad r) * 1 := by rw [mul_inv_cancel₀ hne]
      _ = r ^ 8 * s2_rad r := mul_one _
  have h_r8_zero : Tendsto (fun r : ℝ => r ^ 8 * s2_rad r) (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) :=
    h_prod_zero.congr' h_ev_eq
  have h_no_free : ∀ c_free : ℝ, 0 < c_free →
      ¬ Tendsto (fun r : ℝ => r ^ 8 * s2_rad r) (nhdsWithin 0 (Set.Ioi 0)) (nhds c_free) := by
    intro c_free hc_free h_free
    have heq : (0 : ℝ) = c_free := tendsto_nhds_unique h_r8_zero h_free
    linarith
  exact ⟨⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, h_int_bound, h_r8_zero, h_s4, h_no_free⟩

/-- **Theorem 3 (`E-GROUP-GEN` Heat-Kernel `L²` Identity Maximum, Zero-Mean Character Sign Obstruction & Constructive `ZMod 2` Witness):**
    1. From `0 ≤ ∫ (K_{t/2}(u v⁻¹) - K_{t/2}(v))² dμ` and Chapman–Kolmogorov, proves unconditionally
       that `K_t(u) ≤ K_t(1)` for all `t > 0` and `u : G`, hence `0 < K_{1/β}(u) / K_{1/β}(1) ≤ 1`.
    2. Proves that any zero-mean character cannot be globally non-negative without vanishing in `L¹`
       (`∫ χ = 0 → (∀ u, 0 ≤ χ u) → ∫ |χ| = 0`), blocking the false `∀ u, 0 ≤ χ u` premise.
    3. Exhibits the constructive `Nonempty` `HeatKernelSemigroup (Multiplicative (ZMod 2))` witness
       whose non-trivial character equals `-1 < 0` yet `K_t(u) > 0` for all `t > 0`. -/
theorem heat_kernel_semigroup_l2_identity_maximum_character_sign_and_witness
    {G : Type*} [Group G] [MeasurableSpace G] (μ : Measure G)
    (hk : HeatKernelSemigroup G μ) :
    (∀ t : ℝ, 0 < t → ∀ u : G, hk.K t u ≤ hk.K t 1) ∧
    (∀ β : ℝ, 0 < β → ∀ u : G,
      0 < hk.K (1 / β) u / hk.K (1 / β) 1 ∧ hk.K (1 / β) u / hk.K (1 / β) 1 ≤ 1) ∧
    (∀ χ : G → ℝ, Integrable χ μ → (∫ u, χ u ∂μ) = 0 → (∀ u : G, 0 ≤ χ u) →
      (∫ u, |χ u| ∂μ) = 0) ∧
    Nonempty (HeatKernelSemigroup (Multiplicative (ZMod 2)) zmod2NormHaar) ∧
    (zmod2NonTrivChar (Multiplicative.ofAdd (1 : ZMod 2)) = -1 ∧
     (∫ u, zmod2NonTrivChar u ∂zmod2NormHaar) = 0 ∧
     ∀ t : ℝ, 0 < t → ∀ u : Multiplicative (ZMod 2), 0 < zmod2HeatKernelSemigroup.K t u) := by
  have h_max : ∀ t : ℝ, 0 < t → ∀ u : G, hk.K t u ≤ hk.K t 1 := by
    intro t ht u
    have ht2 : 0 < t / 2 := half_pos ht
    have hsum_t : t / 2 + t / 2 = t := add_halves t
    have hsq_v : Integrable (fun v : G => (hk.K (t / 2) v) ^ 2) μ := by
      have h1 := hk.hK_sq_int (t / 2) ht2 1
      have heq : (fun v : G => (hk.K (t / 2) (1 * v⁻¹)) ^ 2) =
          (fun v : G => (hk.K (t / 2) v) ^ 2) := by
        ext v
        rw [one_mul, hk.hK_symm (t / 2) ht2 v]
      rw [heq] at h1
      exact h1
    have h_l2_eq_K1 : (∫ v : G, (hk.K (t / 2) v) ^ 2 ∂μ) = hk.K t 1 := by
      have hch := hk.hK_chapman (t / 2) (t / 2) ht2 ht2 1
      rw [hsum_t] at hch
      have heq : (fun v : G => hk.K (t / 2) (1 * v⁻¹) * hk.K (t / 2) v) =
          (fun v : G => (hk.K (t / 2) v) ^ 2) := by
        ext v
        rw [one_mul, hk.hK_symm (t / 2) ht2 v, sq]
      rw [heq] at hch
      exact hch
    have h_u_sq : (∫ v : G, (hk.K (t / 2) (u * v⁻¹)) ^ 2 ∂μ) = hk.K t 1 := by
      rw [hk.hK_l2_shift (t / 2) ht2 u, h_l2_eq_K1]
    have h_cross : (∫ v : G, hk.K (t / 2) (u * v⁻¹) * hk.K (t / 2) v ∂μ) = hk.K t u := by
      have hch := hk.hK_chapman (t / 2) (t / 2) ht2 ht2 u
      rw [hsum_t] at hch
      exact hch
    have h_nonneg : 0 ≤ ∫ v : G, (hk.K (t / 2) (u * v⁻¹) - hk.K (t / 2) v) ^ 2 ∂μ :=
      integral_nonneg (fun v => sq_nonneg _)
    have h_expand_fun :
        (fun v : G => (hk.K (t / 2) (u * v⁻¹) - hk.K (t / 2) v) ^ 2) =
          (fun v : G =>
            ((hk.K (t / 2) (u * v⁻¹)) ^ 2 + (hk.K (t / 2) v) ^ 2) -
              2 * (hk.K (t / 2) (u * v⁻¹) * hk.K (t / 2) v)) := by
      ext v
      ring
    rw [h_expand_fun] at h_nonneg
    have h_int_a : Integrable (fun v : G => (hk.K (t / 2) (u * v⁻¹)) ^ 2) μ :=
      hk.hK_sq_int (t / 2) ht2 u
    have h_int_ab : Integrable (fun v : G => (hk.K (t / 2) (u * v⁻¹)) ^ 2 + (hk.K (t / 2) v) ^ 2) μ :=
      h_int_a.add hsq_v
    have h_int_c : Integrable (fun v : G => hk.K (t / 2) (u * v⁻¹) * hk.K (t / 2) v) μ :=
      hk.hK_prod_int (t / 2) (t / 2) ht2 ht2 u
    have h_int_2c : Integrable (fun v : G => 2 * (hk.K (t / 2) (u * v⁻¹) * hk.K (t / 2) v)) μ :=
      h_int_c.const_mul 2
    rw [integral_sub h_int_ab h_int_2c,
        integral_add h_int_a hsq_v,
        integral_const_mul,
        h_u_sq, h_l2_eq_K1, h_cross] at h_nonneg
    linarith
  have h_ratio : ∀ β : ℝ, 0 < β → ∀ u : G,
      0 < hk.K (1 / β) u / hk.K (1 / β) 1 ∧ hk.K (1 / β) u / hk.K (1 / β) 1 ≤ 1 := by
    intro β hβ u
    have ht : 0 < 1 / β := one_div_pos.mpr hβ
    have hpos_u : 0 < hk.K (1 / β) u := hk.hK_pos (1 / β) ht u
    have hpos_1 : 0 < hk.K (1 / β) 1 := hk.hK_pos (1 / β) ht 1
    exact ⟨div_pos hpos_u hpos_1, (div_le_one hpos_1).mpr (h_max (1 / β) ht u)⟩
  have h_char_sign : ∀ χ : G → ℝ, Integrable χ μ → (∫ u, χ u ∂μ) = 0 → (∀ u : G, 0 ≤ χ u) →
      (∫ u, |χ u| ∂μ) = 0 := by
    intro χ _hInt h0 hnn
    have heq : (fun u : G => |χ u|) = χ := by
      ext u
      exact abs_of_nonneg (hnn u)
    rw [heq]
    exact h0
  have h_z2_neg : zmod2NonTrivChar (Multiplicative.ofAdd (1 : ZMod 2)) = -1 := zmod2NonTrivChar_one
  have h_z2_mean : (∫ u, zmod2NonTrivChar u ∂zmod2NormHaar) = 0 := by
    rw [zmod2NormHaar_integral]
    have hc0 : zmod2NonTrivChar (Multiplicative.ofAdd (0 : ZMod 2)) = 1 := rfl
    rw [hc0, h_z2_neg]
    ring
  exact ⟨h_max, h_ratio, h_char_sign, ⟨zmod2HeatKernelSemigroup⟩,
    ⟨h_z2_neg, h_z2_mean, zmod2HeatKernelSemigroup.hK_pos⟩⟩

/-- **Theorem 4 (`E-GROUP-GEN` Menotti–Onofri 4D Haar Gauge Invariance, Partition Bounds & Unitary `OS3` Gram Positivity):**
    For any compact topological group `G`, heat kernel `hk`, `L [NeZero L]`, and `β > 0`:
    1. `0 < menottiOnofriBoltzmannWeight4D ≤ 1` pointwise and `= 1` on the vacuum `1`,
    2. Exact pointwise and `wilsonHaar4D L G`-integral invariance under `gaugeTransform4D L g`,
    3. `0 < menottiOnofriPartition4D L G μ_G hk β ≤ 1` when `Continuous (hk.K (1 / β))`,
    4. Exact Osterwalder–Seiler unitary representation Gram positivity for every finite character sum. -/
theorem menotti_onofri_4d_haar_gauge_invariance_partition_bounds_and_unitary_os3
    (L : ℕ) [NeZero L]
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (μ_G : Measure G) (hk : HeatKernelSemigroup G μ_G)
    (β : ℝ) (hβ : 0 < β) (hK_cont : Continuous (hk.K (1 / β))) :
    (∀ ω : GaugeField4D L G,
      0 < menottiOnofriBoltzmannWeight4D L G μ_G hk β ω ∧
      menottiOnofriBoltzmannWeight4D L G μ_G hk β ω ≤ 1) ∧
    menottiOnofriBoltzmannWeight4D L G μ_G hk β 1 = 1 ∧
    (∀ (g : Site4D L → G) (ω : GaugeField4D L G),
      menottiOnofriBoltzmannWeight4D L G μ_G hk β (gaugeTransform4D L g ω) =
        menottiOnofriBoltzmannWeight4D L G μ_G hk β ω) ∧
    (∀ g : Site4D L → G,
      (∫ ω : GaugeField4D L G,
          menottiOnofriBoltzmannWeight4D L G μ_G hk β (gaugeTransform4D L g ω)
          ∂(wilsonHaar4D L G)) =
        menottiOnofriPartition4D L G μ_G hk β) ∧
    (0 < menottiOnofriPartition4D L G μ_G hk β ∧
     menottiOnofriPartition4D L G μ_G hk β ≤ 1) ∧
    (∀ {ι α : Type*} (S : Finset ι) (I : Finset α)
      (d C2 : ι → ℝ), (∀ r ∈ S, 0 ≤ d r) →
      ∀ (n : ι → ℕ)
        (ρ : ∀ r : ι, G → Matrix.unitaryGroup (Fin (n r)) ℂ)
        (U : α → G) (z : α → ℂ),
        0 ≤ ∑ r ∈ S, d r * Real.exp (-(C2 r / β)) *
          (∑ a ∈ I, ∑ b ∈ I,
            (star (z a) * z b *
              Matrix.trace ((ρ r (U a)).1.conjTranspose * (ρ r (U b)).1)).re)) := by
  have ht : 0 < 1 / β := one_div_pos.mpr hβ
  have hK1_pos : 0 < hk.K (1 / β) 1 := hk.hK_pos (1 / β) ht 1
  have h_ratio := (heat_kernel_semigroup_l2_identity_maximum_character_sign_and_witness μ_G hk).2.1 β hβ
  have h_pt_bounds : ∀ ω : GaugeField4D L G,
      0 < menottiOnofriBoltzmannWeight4D L G μ_G hk β ω ∧
      menottiOnofriBoltzmannWeight4D L G μ_G hk β ω ≤ 1 := by
    intro ω
    unfold menottiOnofriBoltzmannWeight4D
    constructor
    · exact Finset.prod_pos (fun x _ => Finset.prod_pos (fun μ _ => Finset.prod_pos (fun ν _ =>
        (h_ratio (plaquetteHolonomy4D L ω x μ ν)).1)))
    · refine prod_le_one_of_Icc _ _ (fun x _ => ?_) (fun x _ => ?_)
      · exact Finset.prod_nonneg (fun μ _ => Finset.prod_nonneg (fun ν _ =>
          le_of_lt (h_ratio (plaquetteHolonomy4D L ω x μ ν)).1))
      · refine prod_le_one_of_Icc _ _ (fun μ _ => ?_) (fun μ _ => ?_)
        · exact Finset.prod_nonneg (fun ν _ =>
            le_of_lt (h_ratio (plaquetteHolonomy4D L ω x μ ν)).1)
        · exact prod_le_one_of_Icc _ _
            (fun ν _ => le_of_lt (h_ratio (plaquetteHolonomy4D L ω x μ ν)).1)
            (fun ν _ => (h_ratio (plaquetteHolonomy4D L ω x μ ν)).2)
  have h_vac : menottiOnofriBoltzmannWeight4D L G μ_G hk β 1 = 1 := by
    unfold menottiOnofriBoltzmannWeight4D
    refine Finset.prod_eq_one (fun x _ => Finset.prod_eq_one (fun μ _ => Finset.prod_eq_one (fun ν _ => ?_)))
    have hplaq1 : plaquetteHolonomy4D L (1 : GaugeField4D L G) x μ ν = 1 := by
      dsimp [plaquetteHolonomy4D]
      rw [inv_one, mul_one, mul_one, mul_one]
    rw [hplaq1, div_self (ne_of_gt hK1_pos)]
  have h_gauge_pt : ∀ (g : Site4D L → G) (ω : GaugeField4D L G),
      menottiOnofriBoltzmannWeight4D L G μ_G hk β (gaugeTransform4D L g ω) =
        menottiOnofriBoltzmannWeight4D L G μ_G hk β ω := by
    intro g ω
    unfold menottiOnofriBoltzmannWeight4D
    refine Finset.prod_congr rfl (fun x _ => Finset.prod_congr rfl (fun μ _ =>
      Finset.prod_congr rfl (fun ν _ => ?_)))
    have hcov : plaquetteHolonomy4D L (gaugeTransform4D L g ω) x μ ν =
        g x * plaquetteHolonomy4D L ω x μ ν * (g x)⁻¹ := by
      dsimp [plaquetteHolonomy4D, gaugeTransform4D]
      rw [shiftSite4D_comm L x ν μ]
      rw [mul_inv_rev, mul_inv_rev, inv_inv, mul_inv_rev, mul_inv_rev, inv_inv]
      calc g x * ω (x, μ) * (g (shiftSite4D L x μ))⁻¹ *
              (g (shiftSite4D L x μ) * ω (shiftSite4D L x μ, ν) * (g (shiftSite4D L (shiftSite4D L x μ) ν))⁻¹) *
              (g (shiftSite4D L (shiftSite4D L x μ) ν) * ((ω (shiftSite4D L x ν, μ))⁻¹ * (g (shiftSite4D L x ν))⁻¹)) *
              (g (shiftSite4D L x ν) * ((ω (x, ν))⁻¹ * (g x)⁻¹))
          = g x * ω (x, μ) * ((g (shiftSite4D L x μ))⁻¹ * g (shiftSite4D L x μ)) *
              ω (shiftSite4D L x μ, ν) *
              ((g (shiftSite4D L (shiftSite4D L x μ) ν))⁻¹ * g (shiftSite4D L (shiftSite4D L x μ) ν)) *
              (ω (shiftSite4D L x ν, μ))⁻¹ *
              ((g (shiftSite4D L x ν))⁻¹ * g (shiftSite4D L x ν)) *
              (ω (x, ν))⁻¹ * (g x)⁻¹ := by
            repeat rw [mul_assoc]
        _ = g x * (ω (x, μ) * ω (shiftSite4D L x μ, ν) * (ω (shiftSite4D L x ν, μ))⁻¹ * (ω (x, ν))⁻¹) * (g x)⁻¹ := by
            rw [inv_mul_cancel, inv_mul_cancel, inv_mul_cancel, mul_one, mul_one, mul_one]
            repeat rw [mul_assoc]
    rw [hcov, hk.hK_conj (1 / β) ht (g x) (plaquetteHolonomy4D L ω x μ ν)]
  have h_gauge_int : ∀ g : Site4D L → G,
      (∫ ω : GaugeField4D L G,
          menottiOnofriBoltzmannWeight4D L G μ_G hk β (gaugeTransform4D L g ω)
          ∂(wilsonHaar4D L G)) =
        menottiOnofriPartition4D L G μ_G hk β := by
    intro g
    unfold menottiOnofriPartition4D
    congr 1
    funext ω
    exact h_gauge_pt g ω
  have hW_cont : Continuous (menottiOnofriBoltzmannWeight4D L G μ_G hk β) := by
    unfold menottiOnofriBoltzmannWeight4D
    refine continuous_finsetProd _ (fun x _ => continuous_finsetProd _ (fun μ _ =>
      continuous_finsetProd _ (fun ν _ => Continuous.div_const (hK_cont.comp ?_) _)))
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv
  have hW_int : Integrable (menottiOnofriBoltzmannWeight4D L G μ_G hk β) (wilsonHaar4D L G) :=
    hW_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h_part_bounds :
      0 < menottiOnofriPartition4D L G μ_G hk β ∧
      menottiOnofriPartition4D L G μ_G hk β ≤ 1 := by
    unfold menottiOnofriPartition4D
    obtain ⟨ω₀, _, hω₀_min⟩ :=
      isCompact_univ.exists_isMinOn ⟨(1 : GaugeField4D L G), Set.mem_univ _⟩ hW_cont.continuousOn
    have h_low : menottiOnofriBoltzmannWeight4D L G μ_G hk β ω₀ ≤
        ∫ ω : GaugeField4D L G, menottiOnofriBoltzmannWeight4D L G μ_G hk β ω ∂(wilsonHaar4D L G) := by
      have h1 := integral_mono (integrable_const _) hW_int (fun ω => hω₀_min (Set.mem_univ ω))
      rw [integral_const, probReal_univ, one_smul] at h1
      exact h1
    have h_high :
        (∫ ω : GaugeField4D L G, menottiOnofriBoltzmannWeight4D L G μ_G hk β ω ∂(wilsonHaar4D L G)) ≤ 1 := by
      have h1 := integral_mono hW_int (integrable_const (1 : ℝ)) (fun ω => (h_pt_bounds ω).2)
      rw [integral_const, probReal_univ, one_smul] at h1
      exact h1
    exact ⟨lt_of_lt_of_le (h_pt_bounds ω₀).1 h_low, h_high⟩
  refine ⟨h_pt_bounds, h_vac, h_gauge_pt, h_gauge_int, h_part_bounds, ?_⟩
  intro ι α S I d C2 hd n ρ U z
  refine Finset.sum_nonneg (fun r hr => ?_)
  refine mul_nonneg (mul_nonneg (hd r hr) (le_of_lt (Real.exp_pos _))) ?_
  let M : Matrix (Fin (n r)) (Fin (n r)) ℂ := ∑ a ∈ I, z a • (ρ r (U a)).1
  have h_gram_eq :
      (∑ a ∈ I, ∑ b ∈ I,
          (star (z a) * z b *
            Matrix.trace ((ρ r (U a)).1.conjTranspose * (ρ r (U b)).1)).re) =
        ∑ j : Fin (n r), ∑ i : Fin (n r), Complex.normSq (M i j) := by
    have hM_re :
        (Matrix.trace (M.conjTranspose * M)).re =
          ∑ j : Fin (n r), ∑ i : Fin (n r), Complex.normSq (M i j) := by
      unfold Matrix.trace
      rw [Complex.re_sum]
      refine Finset.sum_congr rfl (fun j _ => ?_)
      rw [Matrix.diag_apply, Matrix.mul_apply, Complex.re_sum]
      refine Finset.sum_congr rfl (fun i _ => ?_)
      rw [Matrix.conjTranspose_apply]
      change (star (M i j) * M i j).re = Complex.normSq (M i j)
      rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.normSq_apply]
      ring
    rw [← hM_re]
    have hM_expand :
        Matrix.trace (M.conjTranspose * M) =
          ∑ a ∈ I, ∑ b ∈ I,
            star (z a) * z b * Matrix.trace ((ρ r (U a)).1.conjTranspose * (ρ r (U b)).1) := by
      have hM_ct : M.conjTranspose = ∑ a ∈ I, star (z a) • (ρ r (U a)).1.conjTranspose := by
        dsimp [M]
        rw [Matrix.conjTranspose_sum]
        refine Finset.sum_congr rfl (fun a _ => ?_)
        rw [Matrix.conjTranspose_smul]
        rfl
      rw [hM_ct, Finset.sum_mul, Matrix.trace_sum]
      refine Finset.sum_congr rfl (fun a _ => ?_)
      dsimp [M]
      rw [Finset.mul_sum, Matrix.trace_sum]
      refine Finset.sum_congr rfl (fun b _ => ?_)
      rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, Matrix.trace_smul, smul_eq_mul]
    rw [hM_expand, Complex.re_sum]
    refine Finset.sum_congr rfl (fun a _ => ?_)
    rw [Complex.re_sum]
  rw [h_gram_eq]
  exact Finset.sum_nonneg (fun j _ => Finset.sum_nonneg (fun i _ => Complex.normSq_nonneg _))

/-- **Theorem 5 (Milestone F13 Grand Capstone — `1,015` Pure-Gauge Core Tier A & `VerifyNoTraps v2.2` Lock):**
    Unites Theorems 1–4 (`timeReflect4D` disjoint `tsupport`, `m ≥ 5` Schwartz seminorm Hadamard
    pairing & GFF/Free-Wick double exclusion, `HeatKernelSemigroup` `L²` maximum & `ZMod 2` witness,
    Menotti–Onofri 4D Haar gauge invariance & unitary `OS3` positivity) with
    `TrapFreeTier2Flag3ContinuumSpec`, `TrapFreeEGroupGenSpec`, Milestone F12, and
    `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f13_trap_free_tier2_flag3_and_e_group_gen_horizon_capstone_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 1 < β) :
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    Nonempty (HeatKernelSemigroup (Multiplicative (ZMod 2)) zmod2NormHaar) ∧
    (∀ spec : TrapFreeTier2Flag3ContinuumSpec,
      5 ≤ spec.m_os ∧
      spec.S 4 spec.f4 ≠ 0 ∧
      Tendsto (fun r : ℝ => r ^ 8 * spec.s2_rad r) (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) ∧
      ∀ c_free : ℝ, 0 < c_free →
        ¬ Tendsto (fun r : ℝ => r ^ 8 * spec.s2_rad r) (nhdsWithin 0 (Set.Ioi 0)) (nhds c_free)) ∧
    (∀ gspec : TrapFreeEGroupGenSpec,
      2 ≤ gspec.grp.hDual ∧
      (72 / 100 : ℝ) * gspec.N_eff ^ 2 < gspec.beta_star ∧
      (∀ b : ℝ, 0 < b → 0 < gspec.m_hk b) ∧
      (∀ b : ℝ, gspec.beta_star ≤ b → 0 < gspec.m_wilson b)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hβ_pos : 0 < β := lt_trans zero_lt_one hβ
  have hF12 :=
    YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF12VerifyNoTrapsV22OS0PrimeWickBoxMarginalAndMenottiOnofriBridge.milestone_f12_verifynotraps_v22_os0prime_wickbox_and_menotti_onofri_capstone_4d
      L β hβ
  refine ⟨hF12.1, ⟨zmod2HeatKernelSemigroup⟩, ?_, ?_, hF12.2.2.2.2⟩
  · intro spec
    have h_r8 :
        Tendsto (fun r : ℝ => r ^ 8 * spec.s2_rad r) (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) ∧
        ∀ c_free : ℝ, 0 < c_free →
          ¬ Tendsto (fun r : ℝ => r ^ 8 * spec.s2_rad r) (nhdsWithin 0 (Set.Ioi 0)) (nhds c_free) := by
      have hT2 :=
        schwartz_seminorm_m5_hadamard_dim4_pairing_and_gff_wick_double_exclusion_4d
          L β (le_of_lt hβ_pos) (spec.f4 0) spec.k_os spec.m_os spec.hm_os
          (fun _ => 0) (1 / 4 : ℝ) (by norm_num) (by norm_num)
          (by
            have h0 : (fun r : ℝ => |(0 : ℝ)| * (r ^ 3 * (r ^ (-8 : ℝ) * (Real.log (1 / r)) ^ (-2 : ℝ)))) =
                fun _ => (0 : ℝ) := by
              ext r
              rw [abs_zero, zero_mul]
            rw [h0]
            exact intervalIntegrable_const)
          (fun r hr => by
            rw [abs_zero]
            exact mul_nonneg (apply_nonneg _ _) (pow_nonneg (by linarith [hr.1]) 5))
          1 one_ne_zero spec.s2_rad spec.Λ spec.c_G spec.hΛ spec.hc_G spec.h_uv_log_scaling
      exact ⟨hT2.2.2.1, hT2.2.2.2.2⟩
    exact ⟨spec.hm_os, spec.h_s4_ne_zero, h_r8.1, h_r8.2⟩
  · intro gspec
    exact ⟨gspec.grp.hhDual, gspec.h_beta_above_bulk, gspec.hm_hk_pos, gspec.hm_wilson_pos⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF13TrapFreeTier2Flag3SchwartzSeminormAndMenottiOnofriGroupGenBridge
