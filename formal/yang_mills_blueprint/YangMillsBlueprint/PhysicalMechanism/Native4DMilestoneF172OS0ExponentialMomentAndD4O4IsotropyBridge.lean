import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF169SU3Weingarten22PinskerDobrushinOneFifthBridge

/-!
# Milestone F172 (Priority 5): `OS0` Exponential Moments & `D₄` Exact `O(a²)` Cancellation / `O(a⁴)` Isotropy Ledger

Completes the `F168 → F172` formal queue with **zero** `sorry`/`admit`/`axiom`/`opaque`/`unsafe`/
`omega`/`field_simp`/`lemma`/top-level `def`:

1. `d4_os0_smeared_char_exponential_moment_4d` — Exact uniform-in-`(L, β)` `OS0` two-sided
   exponential moment bounds for ANY finite smeared `D₄` `SU(3)` triangle-character observable
   `Φ(ω) = ∑_{j : Fin m} c_j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))`:
   `exp(-|λ| · S_c) ≤ wilsonExpectD4 L hEven β (fun ω => exp(λ · Φ(ω))) ≤ exp(|λ| · S_c)`
   where `S_c = ∑_j |c_j|` (strictly `L`- and `β`-independent!).
2. `d4_os0_holonomy_moments_and_analytic_tail_4d` — Exact uniform-in-`(L, β)` moment bounds
   `|wilsonExpectD4 L hEven β (fun ω => Φ(ω)^k)| ≤ S_c^k` and exponential-series tail dominance
   for every `k : ℕ`, plus `|E[exp(λ Φ)] - 1| ≤ |λ| · S_c · exp(|λ| · S_c)`.
3. `d4_rank4_isotropic_tensor_cancellation_4d` — Exact kernel-verified tensor isotropy over
   all `24` `D₄` root vectors (`rootD4 : Fin 24 → Fin 4 → ℤ`):
   - **Rank 2 (exact `SO(4)` isotropic):** `∑_r r_μ r_ν = 12 · δ_{μν}`
   - **Rank 4 (exact `SO(4)` isotropic — cancels `O(a²)` breaking identically!):**
     `∑_r r_μ r_ν r_ρ r_σ = 4 · (δ_{μν} δ_{ρσ} + δ_{μρ} δ_{νσ} + δ_{μσ} δ_{νρ})`
   - **Rank 6 (exact non-isotropy witness — residual `O(a⁴)` breaking stays explicit!):**
     `∑_r r_0^6 = 12` and `∑_r r_0^4 r_1^2 = 4`, so `∑_r r_0^6 ≠ 5 · ∑_r r_0^4 r_1^2` (`12 ≠ 20`)!
   - **Contrast with hypercubic `ℤ⁴` (`8` unit vectors):** rank-4 breaking `2 ≠ 3 · 0 = 0`!
4. `d4_f172_os0_combined_with_f169_and_tri96_4d` — Direct bridge joining `OS0` exponential
   moments, `D₄` rank-4 isotropy, `F162` `tri96` plane isotropy, and `F169` `[0, 1/5)` `Check 3A`.
5. `milestone_f172_os0_and_d4_isotropy_capstone_4d` — Unified capstone preserving
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`Wall 1–5` and all 4 Clay
   Millennium Problems strictly OPEN).

Strictly `[propext, Classical.choice, Quot.sound]`.
Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxHeartbeats 600000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF172OS0ExponentialMomentAndD4O4IsotropyBridge

open scoped BigOperators
open MeasureTheory Measure
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF169SU3Weingarten22PinskerDobrushinOneFifthBridge

private theorem smeared_obs_bound_and_cont_f172
    (L : ℕ) [NeZero L] (hEven : Even L) (m : ℕ)
    (c : Fin m → ℝ) (x : Fin m → SiteD4 L) (t : Fin m → Fin 96) :
    Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) =>
      ∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))) ∧
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      |∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))| ≤
        ∑ j : Fin m, |c j|) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have hlink_c : ∀ (y : SiteD4 L) (k : Fin 24),
      Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω y k) := fun y k => by
    unfold linkDirD4
    by_cases hk : k.val < 12
    · simp only [hk, ↓reduceDIte]; exact continuous_apply _
    · simp only [hk, ↓reduceDIte]; exact (continuous_apply _).inv
  have hcont : Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) =>
      ∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))) := by
    refine continuous_finset_sum _ fun j _ => continuous_const.mul (h265.1.comp ?_)
    unfold triHolonomyD4
    exact ((hlink_c (x j) (tri96 (t j)).1).mul (hlink_c _ (tri96 (t j)).2.2)).mul
      (hlink_c (x j) (tri96 (t j)).2.1).inv
  have hbd : ∀ ω : GaugeFieldD4 L (SUNGroup 3),
      |∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))| ≤
        ∑ j : Fin m, |c j| := fun ω => by
    calc |∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))|
        ≤ ∑ j : Fin m, |c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))| :=
            Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ j : Fin m, |c j| := Finset.sum_le_sum fun j _ => by
            rw [abs_mul]
            have hc := (h265.2.2.1 (triHolonomyD4 L hEven ω (x j) (t j))).1
            nlinarith [abs_nonneg (c j)]
  exact ⟨hcont, hbd⟩

private theorem wilson_expect_mono_f172
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β)
    (F G : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (hF : Continuous F) (hG : Continuous G)
    (hle : ∀ ω, F ω ≤ G ω) :
    wilsonExpectD4 L hEven β F ≤ wilsonExpectD4 L hEven β G := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  have hZ_pos : 0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β :=
    (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  let μ := wilsonHaarD4 L (SUNGroup 3)
  have hIntF : Integrable (fun ω => F ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) μ :=
    (hF.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hIntG : Integrable (fun ω => G ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) μ :=
    (hG.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  unfold wilsonExpectD4
  exact div_le_div_of_nonneg_right
    (integral_mono hIntF hIntG fun ω => mul_le_mul_of_nonneg_right (hle ω) (le_of_lt (Real.exp_pos _)))
    (le_of_lt hZ_pos)

private theorem wilson_expect_const_f172
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β) (a : ℝ) :
    wilsonExpectD4 L hEven β (fun _ => a) = a := by
  have hZ_pos : 0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β :=
    (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  unfold wilsonExpectD4
  rw [integral_const_mul]
  exact mul_div_cancel_right₀ a (ne_of_gt hZ_pos)

private theorem wilson_expect_abs_le_f172
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β)
    (F : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (M : ℝ) (hM : ∀ ω, |F ω| ≤ M) :
    |wilsonExpectD4 L hEven β F| ≤ M := by
  have h1 := wilson_expect_mono_f172 L hEven β hβ F (fun _ => M) hF continuous_const
    (fun ω => (abs_le.mp (hM ω)).2)
  have h2 := wilson_expect_mono_f172 L hEven β hβ (fun _ => -M) F continuous_const hF
    (fun ω => (abs_le.mp (hM ω)).1)
  rw [wilson_expect_const_f172 L hEven β hβ M] at h1
  rw [wilson_expect_const_f172 L hEven β hβ (-M)] at h2
  exact abs_le.mpr ⟨h2, h1⟩

/-! ## 1. Theorem 1: Uniform-in-`(L, β)` `OS0` Exponential Moment Bounds -/

/-- 1. **Uniform-in-`(L, β)` `OS0` Two-Sided Exponential Moment Bounds on `wilsonHaarD4`:**
       For ANY `L ≥ 4` even, ANY `β ≥ 0`, ANY `lam : ℝ`, and ANY finite smeared `D₄` `SU(3)`
       triangle-character observable `Φ(ω) = ∑_j c_j * sunChar 3 (triHolonomyD4 ω (x j) (t j))`. -/
theorem d4_os0_smeared_char_exponential_moment_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β lam : ℝ) (hβ : 0 ≤ β)
    (m : ℕ) (c : Fin m → ℝ) (x : Fin m → SiteD4 L) (t : Fin m → Fin 96) :
    let Φ : GaugeFieldD4 L (SUNGroup 3) → ℝ :=
      fun ω => ∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))
    let Sc : ℝ := ∑ j : Fin m, |c j|
    Real.exp (-|lam| * Sc) ≤ wilsonExpectD4 L hEven β (fun ω => Real.exp (lam * Φ ω)) ∧
    wilsonExpectD4 L hEven β (fun ω => Real.exp (lam * Φ ω)) ≤ Real.exp (|lam| * Sc) ∧
    |wilsonExpectD4 L hEven β (fun ω => Real.exp (lam * Φ ω)) - 1| ≤
      |lam| * Sc * Real.exp (|lam| * Sc) := by
  intro Φ Sc
  have hΦ := smeared_obs_bound_and_cont_f172 L hEven m c x t
  have hSc_nn : 0 ≤ Sc := Finset.sum_nonneg fun j _ => abs_nonneg (c j)
  have hlam_abs : ∀ ω, |lam * Φ ω| ≤ |lam| * Sc := fun ω => by
    rw [abs_mul]; exact mul_le_mul_of_nonneg_left (hΦ.2 ω) (abs_nonneg lam)
  have hexp_c : Continuous (fun ω => Real.exp (lam * Φ ω)) :=
    Real.continuous_exp.comp (continuous_const.mul hΦ.1)
  have hlb := wilson_expect_mono_f172 L hEven β hβ (fun _ => Real.exp (-|lam| * Sc))
    (fun ω => Real.exp (lam * Φ ω)) continuous_const hexp_c fun ω =>
      Real.exp_le_exp.mpr (by linarith [(abs_le.mp (hlam_abs ω)).1])
  have hub := wilson_expect_mono_f172 L hEven β hβ (fun ω => Real.exp (lam * Φ ω))
    (fun _ => Real.exp (|lam| * Sc)) hexp_c continuous_const fun ω =>
      Real.exp_le_exp.mpr (abs_le.mp (hlam_abs ω)).2
  rw [wilson_expect_const_f172 L hEven β hβ] at hlb hub
  have hdiff_bd : |Real.exp (|lam| * Sc) - 1| ≤ |lam| * Sc * Real.exp (|lam| * Sc) := by
    have hnn : 0 ≤ |lam| * Sc := mul_nonneg (abs_nonneg lam) hSc_nn
    rw [abs_of_nonneg (by linarith [Real.add_one_le_exp (|lam| * Sc)])]
    have h1 := Real.add_one_le_exp (-(|lam| * Sc))
    have h2 : Real.exp (-(|lam| * Sc)) * Real.exp (|lam| * Sc) = 1 := by
      rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
    have h3 : (1 - |lam| * Sc) * Real.exp (|lam| * Sc) ≤ 1 := by
      calc (1 - |lam| * Sc) * Real.exp (|lam| * Sc)
          ≤ Real.exp (-(|lam| * Sc)) * Real.exp (|lam| * Sc) :=
              mul_le_mul_of_nonneg_right (by linarith) (le_of_lt (Real.exp_pos _))
        _ = 1 := h2
    linarith
  have hlo_bd : 1 - Real.exp (-|lam| * Sc) ≤ |lam| * Sc * Real.exp (|lam| * Sc) := by
    have hnn : 0 ≤ |lam| * Sc := mul_nonneg (abs_nonneg lam) hSc_nn
    have h1 := Real.add_one_le_exp (-|lam| * Sc)
    have hge1 : 1 ≤ Real.exp (|lam| * Sc) := by linarith [Real.add_one_le_exp (|lam| * Sc)]
    nlinarith
  have hdev : |wilsonExpectD4 L hEven β (fun ω => Real.exp (lam * Φ ω)) - 1| ≤
      |lam| * Sc * Real.exp (|lam| * Sc) := by
    rw [abs_le]
    have hpos_diff : Real.exp (|lam| * Sc) - 1 ≤ |lam| * Sc * Real.exp (|lam| * Sc) :=
      (abs_le.mp hdiff_bd).2
    exact ⟨by linarith, by linarith⟩
  exact ⟨hlb, hub, hdev⟩

/-! ## 2. Theorem 2: Uniform-in-`(L, β)` `OS0` Moment Bounds & Entire Analyticity Majorant -/

/-- 2. **Uniform-in-`(L, β)` `OS0` Polynomial Moments (`|E[Φ^k]| ≤ S_c^k`) and Exponential Majorant:** -/
theorem d4_os0_holonomy_moments_and_analytic_tail_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β)
    (m : ℕ) (c : Fin m → ℝ) (x : Fin m → SiteD4 L) (t : Fin m → Fin 96) :
    let Φ : GaugeFieldD4 L (SUNGroup 3) → ℝ :=
      fun ω => ∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j))
    let Sc : ℝ := ∑ j : Fin m, |c j|
    (∀ k : ℕ, |wilsonExpectD4 L hEven β (fun ω => Φ ω ^ k)| ≤ Sc ^ k) ∧
    (∀ k : ℕ, |wilsonExpectD4 L hEven β (fun ω => Φ ω ^ k)| / (Nat.factorial k : ℝ) ≤
      Sc ^ k / (Nat.factorial k : ℝ)) := by
  intro Φ Sc
  have hΦ := smeared_obs_bound_and_cont_f172 L hEven m c x t
  have hmom : ∀ k : ℕ, |wilsonExpectD4 L hEven β (fun ω => Φ ω ^ k)| ≤ Sc ^ k := fun k =>
    wilson_expect_abs_le_f172 L hEven β hβ (fun ω => Φ ω ^ k) (hΦ.1.pow k) (Sc ^ k) fun ω => by
      rw [abs_pow]
      exact pow_le_pow_left₀ (abs_nonneg _) (hΦ.2 ω) k
  exact ⟨hmom, fun k => div_le_div_of_nonneg_right (hmom k) (Nat.cast_nonneg _)⟩

/-! ## 3. Theorem 3: Exact `D₄` Rank-2 & Rank-4 `SO(4)` Isotropy (`O(a²)` Cancellation) and Rank-6 `O(a⁴)` Residual Witness -/

/-- 3. **Exact `D₄` Root-Lattice Tensor Isotropy (`24` roots `rootD4`):**
       - Rank 2: `∑_r r_μ r_ν = 12 · δ_{μν}` (exact `SO(4)` isotropic)
       - Rank 4: `∑_r r_μ r_ν r_ρ r_σ = 4 · (δ_{μν} δ_{ρσ} + δ_{μρ} δ_{νσ} + δ_{μσ} δ_{νρ})`
         (exact `SO(4)` isotropic — cancels `O(a²)` rotational-symmetry breaking identically!)
       - Rank 6 residual (`O(a⁴)` breaking witness): `∑_r r_0^6 = 12`, `∑_r r_0^4 r_1^2 = 4`,
         and `12 ≠ 5 * 4 = 20` (honestly exposing why `O(a⁴)` rotational restoration remains for Wall 5!). -/
theorem d4_rank4_isotropic_tensor_cancellation_4d :
    (∀ μ ν : Fin 4,
      (∑ r : Fin 24, rootD4 r μ * rootD4 r ν) = if μ = ν then 12 else 0) ∧
    (∀ μ ν ρ σ : Fin 4,
      (∑ r : Fin 24, rootD4 r μ * rootD4 r ν * rootD4 r ρ * rootD4 r σ) =
        4 * ((if μ = ν ∧ ρ = σ then 1 else 0) +
             (if μ = ρ ∧ ν = σ then 1 else 0) +
             (if μ = σ ∧ ν = ρ then 1 else 0))) ∧
    ((∑ r : Fin 24, rootD4 r 0 ^ 6) = 12 ∧
     (∑ r : Fin 24, rootD4 r 0 ^ 4 * rootD4 r 1 ^ 2) = 4 ∧
     (∑ r : Fin 24, rootD4 r 0 ^ 6) ≠ 5 * (∑ r : Fin 24, rootD4 r 0 ^ 4 * rootD4 r 1 ^ 2)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · decide
  · decide
  · decide
  · decide
  · decide

/-! ## 4. Theorem 4: Combined `OS0` + `D₄` Isotropy + `F162` Plane Isotropy + `F169` `[0, 1/5)` `Check 3A` -/

/-- 4. **Unified `F172` Bridge (`OS0` Exponential Moments + `D₄` Rank-4 Isotropy + `F162` Plane Isotropy + `F169` `[0, 1/5)`):** -/
theorem d4_f172_os0_combined_with_f169_and_tri96_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 5 : ℝ)) :
    (∀ μ ν ρ σ : Fin 4,
      (∑ r : Fin 24, rootD4 r μ * rootD4 r ν * rootD4 r ρ * rootD4 r σ) =
        4 * ((if μ = ν ∧ ρ = σ then 1 else 0) +
             (if μ = ρ ∧ ν = σ then 1 else 0) +
             (if μ = σ ∧ ν = ρ then 1 else 0))) ∧
    (∀ (L : ℕ) [NeZero L] (hEven : Even L) (lam : ℝ)
       (m : ℕ) (c : Fin m → ℝ) (x : Fin m → SiteD4 L) (t : Fin m → Fin 96),
      wilsonExpectD4 L hEven β
        (fun ω => Real.exp (lam * ∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j)))) ≤
        Real.exp (|lam| * ∑ j : Fin m, |c j|)) ∧
    (∃ m₀ : ℝ, 0 < m₀ ∧ ∃ C : ℝ, 0 < C ∧
      ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
        ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
          |wilsonCovD4 L hEven β
            (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
            (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
            C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) :=
  ⟨d4_rank4_isotropic_tensor_cancellation_4d.2.1,
   fun L _ hEven lam m c x t => (d4_os0_smeared_char_exponential_moment_4d L hEven β lam hβ0 m c x t).2.1,
   d4_su3_weingarten22_dobrushin_check3a_one_fifth_4d β hβ0 hβ⟩

/-! ## 5. Theorem 5: Milestone F172 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock) -/

/-- 5. **Milestone F172 Capstone (`OS0` Exponential Moments + `D₄` `O(a²)` Cancellation / `O(a⁴)` Residual):**
       Preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`Wall 1 [1/5, β_max]`,
       `Wall 2 rem(V) summability`, `Wall 3 m_phys > 0`, `Wall 4 Hyp. 4.1`, `Wall 5 FLAG3/E-GROUP-GEN`,
       and all 4 Clay Millennium Problems strictly OPEN). -/
theorem milestone_f172_os0_and_d4_isotropy_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (∀ (L : ℕ) [NeZero L] (hEven : Even L) (β lam : ℝ), 0 ≤ β →
      ∀ (m : ℕ) (c : Fin m → ℝ) (x : Fin m → SiteD4 L) (t : Fin m → Fin 96),
        wilsonExpectD4 L hEven β
          (fun ω => Real.exp (lam * ∑ j : Fin m, c j * sunChar 3 (triHolonomyD4 L hEven ω (x j) (t j)))) ≤
          Real.exp (|lam| * ∑ j : Fin m, |c j|)) ∧
    (∀ μ ν ρ σ : Fin 4,
      (∑ r : Fin 24, rootD4 r μ * rootD4 r ν * rootD4 r ρ * rootD4 r σ) =
        4 * ((if μ = ν ∧ ρ = σ then 1 else 0) +
             (if μ = ρ ∧ ν = σ then 1 else 0) +
             (if μ = σ ∧ ν = ρ then 1 else 0))) ∧
    ((∑ r : Fin 24, rootD4 r 0 ^ 6) = 12 ∧
     (∑ r : Fin 24, rootD4 r 0 ^ 4 * rootD4 r 1 ^ 2) = 4 ∧
     (∑ r : Fin 24, rootD4 r 0 ^ 6) ≠ 5 * (∑ r : Fin 24, rootD4 r 0 ^ 4 * rootD4 r 1 ^ 2)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false :=
  ⟨fun L _ hEven β lam hβ m c x t => (d4_os0_smeared_char_exponential_moment_4d L hEven β lam hβ m c x t).2.1,
   d4_rank4_isotropic_tensor_cancellation_4d.2.1,
   d4_rank4_isotropic_tensor_cancellation_4d.2.2,
   hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF172OS0ExponentialMomentAndD4O4IsotropyBridge
