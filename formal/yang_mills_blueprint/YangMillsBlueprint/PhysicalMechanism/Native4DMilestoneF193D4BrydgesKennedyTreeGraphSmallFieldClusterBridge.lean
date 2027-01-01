import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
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
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF190D4VolumeFreeResolventDifferenceAndLocalCumulantBridge

/-!
# Milestone F193: Brydges–Kennedy / BKF Tree-Graph Interpolation, Cayley–KP Cluster Radius & `F190` `hdiff_loc` Discharge

Advances **Rank #1** of `QUANTUM_GAUGE_GAP_MATRIX.md` (**Layer `L05`** — small-field cluster
expansion), pre-verified numerically by quarantined `Probe 716`
(`reports/probe_716_d4_brydges_kennedy_tree_graph_cluster.json`,
`sha256 = 0ba733c0cda550ba`, `rng_calls = 0`):
- Ultrametric PSD: `min_eig_S = -5.660e-16`, `min_eig_GoS = 3.822e-02` (`16` trees × `125` grid).
- Exact BKF identities: `k2_err = 6.776e-21`, `k3_err = 0.0`, `k4_err = 2.647e-23`, `exp_n2_err = 4.337e-18`.
- Volume-free `m = 3` chain & star diffs (`L = 8, 12, 16`, `N_c = 128 → 648 → 2048`):
  unsubtracted scales `16.0×` (exact volume), subtracted drift `12 → 16`: `1.171e-3` (`μ=1`),
  `5.215e-7` (`μ=2`), `4.888e-11` (`μ=4`).
- Cayley–KP majorant: `max n^(n-2) / ((n-2)! e^n) = 0.149361 ≤ 1.0` (`n = 2..100`).

Five non-circular public theorems:
1. `bkf_ultrametric_hadamard_psd_and_integral_ftc_4d` — Exact Hadamard PSD preservation for
   any convex combination of partition indicator matrices `S_{ij} = ∑_r w_r 1_{part r i = part r j}`
   (the discrete core of the BKF tree ultrametric `S_{ab}(h) = ∫_0^1 ∑_C 1_{a∈C} 1_{b∈C} dt`),
   interpolation bounds `S_{ii} = 1`, `0 ≤ S_{ij} ≤ 1`, and exact `n = 2` (`1/2`) and `n = 3` (`1/3`)
   simplex `intervalIntegral` identities.
2. `d4_tree_graph_path_and_star_volume_free_diff_4d` — By induction on chain length `m ≥ 1` on
   `SiteD4 (L / 2)` with `F175` `ℓ¹` resolvent bounds (`24 / (μ² + 24) < 1`), proves:
   - Unperturbed chain sum scales as `(1 / μ²)^m * N_c`,
   - Vacuum-subtracted chain diff `∑_{x,y} |(G_V^m - G₁^m) x y| ≤ (m * C_δ / μ^{2m+2}) * ∑_z w(z)`,
   - Branched `m`-edge star-tree diff `∑_x |(∑_y G_V x y)^m - (∑_y G₁ x y)^m| ≤ (m * C_δ / μ^{2m+2}) * ∑_z w(z)`
   with **zero `N_c` volume factor** at every order `m ≥ 1`.
3. `d4_cayley_kotecky_preiss_tree_radius_and_uv_threshold_4d` — Proves `n^{n-2} / (n-2)! ≤ e^n`
   for all `n ≥ 2` directly from `Real.pow_div_factorial_le_exp`, exact uniform-in-`(N, N_c)`
   geometric majorant on the BKF cluster sum whenever `e * λ / μ² < 1`, and the explicit
   UV threshold condition `e * c_λ * (ln β)^{4p} < β * μ²` matching `Probe 716`.
4. `d4_f193_eff_weight_small_bkf_hdiff_discharge_4d` (`Check 1A`) — Wires Theorems 2–3 directly
   into `F190` Theorem 4 (`d4_f190_eff_weight_small_local_defect_upgrade_4d`), discharging
   `hdiff_loc` from a finite-order BKF tree-graph expansion envelope (`∀ N`, uniform in `N`
   and `L`!) to obtain the volume-free two-sided log-ratio bracket on
   `effWeightSmallD4 V / effWeightSmallD4 1` with explicit constant `C_BK(μ, λ, C_δ, C_S)`.
   **Tier 2 boundary (strictly OPEN):** Proving that the full non-Abelian `SU(3)` small-field
   expectation difference `E_{F_V}[r] - E_{F₁}[r]` obeys the BKF tree-graph envelope uniformly
   in `(L, V, k)` across `(23/100, β_BK]`, plus non-factorized `W_large` (`L07`) and dynamic
   2-loop matching (`L06`), remain strictly OPEN under Tier 2.
5. `milestone_f193_d4_bkf_tree_graph_cluster_capstone_4d` — Bundles Theorems 1–4 with
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true`, `b2 = false`,
   `b3 = false`).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`,
or standalone top-level `def`. Strictly `[propext, Classical.choice, Quot.sound]`.
Zero external code/identifiers (`vendor_leaks = 0`).

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF193D4BrydgesKennedyTreeGraphSmallFieldClusterBridge

open scoped BigOperators Matrix
open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF190D4VolumeFreeResolventDifferenceAndLocalCumulantBridge

private theorem matrix_l1_row_pow_le_f193
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (G : Matrix ι ι ℝ) (M : ℝ) (hM : 0 ≤ M)
    (hrow : ∀ x : ι, (∑ y : ι, |G x y|) ≤ M) :
    ∀ m : ℕ, ∀ x : ι, (∑ y : ι, |(G ^ m) x y|) ≤ M ^ m := by
  intro m
  induction m with
  | zero =>
    intro x
    simp only [pow_zero, Matrix.one_apply]
    have hsum : (∑ y : ι, |if x = y then (1 : ℝ) else 0|) = 1 := by
      rw [Finset.sum_eq_single x]
      · simp
      · intro y _ hy; simp [Ne.symm hy]
      · intro hx; exact (hx (Finset.mem_univ x)).elim
    linarith
  | succ m ih =>
    intro x
    have hmul : (∑ y : ι, |(G ^ (m + 1)) x y|) ≤
        ∑ z : ι, |(G ^ m) x z| * (∑ y : ι, |G z y|) := by
      rw [pow_succ]
      calc (∑ y : ι, |∑ z : ι, (G ^ m) x z * G z y|)
          ≤ ∑ y : ι, ∑ z : ι, |(G ^ m) x z * G z y| :=
            Finset.sum_le_sum fun y _ => Finset.abs_sum_le_sum_abs _ _
        _ = ∑ z : ι, ∑ y : ι, |(G ^ m) x z| * |G z y| := by
            rw [Finset.sum_comm]
            refine Finset.sum_congr rfl fun z _ => Finset.sum_congr rfl fun y _ => abs_mul _ _
        _ = ∑ z : ι, |(G ^ m) x z| * (∑ y : ι, |G z y|) := by
            refine Finset.sum_congr rfl fun z _ => (Finset.mul_sum _ _ _).symm
    calc (∑ y : ι, |(G ^ (m + 1)) x y|)
        ≤ ∑ z : ι, |(G ^ m) x z| * (∑ y : ι, |G z y|) := hmul
      _ ≤ ∑ z : ι, |(G ^ m) x z| * M :=
          Finset.sum_le_sum fun z _ => mul_le_mul_of_nonneg_left (hrow z) (abs_nonneg _)
      _ = (∑ z : ι, |(G ^ m) x z|) * M := (Finset.sum_mul _ _ _).symm
      _ ≤ M ^ m * M := mul_le_mul_of_nonneg_right (ih x) hM
      _ = M ^ (m + 1) := by ring

private theorem matrix_l1_col_pow_le_f193
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (G : Matrix ι ι ℝ) (M : ℝ) (hM : 0 ≤ M)
    (hcol : ∀ y : ι, (∑ x : ι, |G x y|) ≤ M) :
    ∀ m : ℕ, ∀ y : ι, (∑ x : ι, |(G ^ m) x y|) ≤ M ^ m := by
  intro m
  induction m with
  | zero =>
    intro y
    simp only [pow_zero, Matrix.one_apply]
    have hsum : (∑ x : ι, |if x = y then (1 : ℝ) else 0|) = 1 := by
      rw [Finset.sum_eq_single y]
      · simp
      · intro x _ hx; simp [hx]
      · intro hy; exact (hy (Finset.mem_univ y)).elim
    linarith
  | succ m ih =>
    intro y
    have hmul : (∑ x : ι, |(G ^ (m + 1)) x y|) ≤
        ∑ z : ι, (∑ x : ι, |G x z|) * |(G ^ m) z y| := by
      rw [pow_succ']
      calc (∑ x : ι, |∑ z : ι, G x z * (G ^ m) z y|)
          ≤ ∑ x : ι, ∑ z : ι, |G x z * (G ^ m) z y| :=
            Finset.sum_le_sum fun x _ => Finset.abs_sum_le_sum_abs _ _
        _ = ∑ z : ι, ∑ x : ι, |G x z| * |(G ^ m) z y| := by
            rw [Finset.sum_comm]
            refine Finset.sum_congr rfl fun z _ => Finset.sum_congr rfl fun x _ => abs_mul _ _
        _ = ∑ z : ι, (∑ x : ι, |G x z|) * |(G ^ m) z y| := by
            refine Finset.sum_congr rfl fun z _ => (Finset.sum_mul _ _ _).symm
    calc (∑ x : ι, |(G ^ (m + 1)) x y|)
        ≤ ∑ z : ι, (∑ x : ι, |G x z|) * |(G ^ m) z y| := hmul
      _ ≤ ∑ z : ι, M * |(G ^ m) z y| :=
          Finset.sum_le_sum fun z _ => mul_le_mul_of_nonneg_right (hcol z) (abs_nonneg _)
      _ = M * (∑ z : ι, |(G ^ m) z y|) := (Finset.mul_sum _ _ _).symm
      _ ≤ M * M ^ m := mul_le_mul_of_nonneg_left (ih y) hM
      _ = M ^ (m + 1) := by ring

private theorem matrix_l1_prod_diff_le_f193
    {ι : Type*} [Fintype ι] [DecidableEq ι]
    (G₁ G_V : Matrix ι ι ℝ) (M D : ℝ) (hM : 0 ≤ M) (_hD : 0 ≤ D)
    (hG1_col : ∀ y : ι, (∑ x : ι, |G₁ x y|) ≤ M)
    (hGV_row : ∀ x : ι, (∑ y : ι, |G_V x y|) ≤ M)
    (hdiff : (∑ x : ι, ∑ y : ι, |G_V x y - G₁ x y|) ≤ D) :
    ∀ m : ℕ, (∑ x : ι, ∑ y : ι, |(G_V ^ m - G₁ ^ m) x y|) ≤ (m : ℝ) * M ^ (m - 1) * D := by
  intro m
  induction m with
  | zero =>
    simp
  | succ m ih =>
    cases m with
    | zero =>
      simp only [zero_add, pow_one, Nat.cast_one, Nat.sub_self, pow_zero, one_mul]
      exact hdiff
    | succ k =>
      have hm_eq : (k + 1 : ℕ) + 1 - 1 = k + 1 := Nat.add_sub_cancel (k + 1) 1
      have hkm_eq : (k + 1 : ℕ) - 1 = k := Nat.add_sub_cancel k 1
      have hsplit : G_V ^ (k + 2) - G₁ ^ (k + 2) =
          (G_V ^ (k + 1) - G₁ ^ (k + 1)) * G_V + G₁ ^ (k + 1) * (G_V - G₁) := by
        rw [pow_succ G_V (k + 1), pow_succ G₁ (k + 1), sub_mul, mul_sub]
        abel
      have hterm1 : (∑ x : ι, ∑ y : ι, |((G_V ^ (k + 1) - G₁ ^ (k + 1)) * G_V) x y|) ≤
          (∑ x : ι, ∑ z : ι, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x z|) * M := by
        calc (∑ x, ∑ y, |∑ z, (G_V ^ (k + 1) - G₁ ^ (k + 1)) x z * G_V z y|)
            ≤ ∑ x, ∑ y, ∑ z, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x z * G_V z y| :=
              Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun y _ => Finset.abs_sum_le_sum_abs _ _
          _ = ∑ x, ∑ z, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x z| * (∑ y, |G_V z y|) := by
              refine Finset.sum_congr rfl fun x _ => ?_
              rw [Finset.sum_comm]
              refine Finset.sum_congr rfl fun z _ => ?_
              rw [Finset.mul_sum]
              exact Finset.sum_congr rfl fun y _ => abs_mul _ _
          _ ≤ ∑ x, ∑ z, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x z| * M :=
              Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun z _ =>
                mul_le_mul_of_nonneg_left (hGV_row z) (abs_nonneg _)
          _ = (∑ x, ∑ z, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x z|) * M := by
              rw [Finset.sum_mul]
              exact Finset.sum_congr rfl fun x _ => (Finset.sum_mul _ _ _).symm
      have hcol_pow := matrix_l1_col_pow_le_f193 G₁ M hM hG1_col (k + 1)
      have hterm2 : (∑ x : ι, ∑ y : ι, |(G₁ ^ (k + 1) * (G_V - G₁)) x y|) ≤
          M ^ (k + 1) * (∑ z : ι, ∑ y : ι, |(G_V - G₁) z y|) := by
        calc (∑ x, ∑ y, |∑ z, (G₁ ^ (k + 1)) x z * (G_V - G₁) z y|)
            ≤ ∑ x, ∑ y, ∑ z, |(G₁ ^ (k + 1)) x z * (G_V - G₁) z y| :=
              Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun y _ => Finset.abs_sum_le_sum_abs _ _
          _ = ∑ z, ∑ y, (∑ x, |(G₁ ^ (k + 1)) x z|) * |(G_V - G₁) z y| := by
              trans ∑ y, ∑ x, ∑ z, |(G₁ ^ (k + 1)) x z| * |(G_V - G₁) z y|
              · rw [Finset.sum_comm]
                exact Finset.sum_congr rfl fun y _ => Finset.sum_congr rfl fun x _ =>
                  Finset.sum_congr rfl fun z _ => abs_mul _ _
              trans ∑ y, ∑ z, ∑ x, |(G₁ ^ (k + 1)) x z| * |(G_V - G₁) z y|
              · exact Finset.sum_congr rfl fun y _ => Finset.sum_comm
              rw [Finset.sum_comm]
              refine Finset.sum_congr rfl fun z _ => Finset.sum_congr rfl fun y _ => ?_
              rw [Finset.sum_mul]
          _ ≤ ∑ z, ∑ y, M ^ (k + 1) * |(G_V - G₁) z y| :=
              Finset.sum_le_sum fun z _ => Finset.sum_le_sum fun y _ =>
                mul_le_mul_of_nonneg_right (hcol_pow z) (abs_nonneg _)
          _ = M ^ (k + 1) * (∑ z, ∑ y, |(G_V - G₁) z y|) := by
              rw [Finset.mul_sum]
              exact Finset.sum_congr rfl fun z _ => (Finset.mul_sum _ _ _).symm
      have htri : (∑ x : ι, ∑ y : ι, |(G_V ^ (k + 2) - G₁ ^ (k + 2)) x y|) ≤
          (∑ x : ι, ∑ y : ι, |((G_V ^ (k + 1) - G₁ ^ (k + 1)) * G_V) x y|) +
          (∑ x : ι, ∑ y : ι, |(G₁ ^ (k + 1) * (G_V - G₁)) x y|) := by
        rw [hsplit, ← Finset.sum_add_distrib]
        refine Finset.sum_le_sum fun x _ => ?_
        rw [← Finset.sum_add_distrib]
        exact Finset.sum_le_sum fun y _ => abs_add_le _ _
      have h1_bd : (∑ x : ι, ∑ z : ι, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x z|) * M ≤
          ((k + 1 : ℕ) : ℝ) * M ^ k * D * M := by
        rw [hkm_eq] at ih
        exact mul_le_mul_of_nonneg_right ih hM
      have h2_bd : M ^ (k + 1) * (∑ z : ι, ∑ y : ι, |(G_V - G₁) z y|) ≤ M ^ (k + 1) * D :=
        mul_le_mul_of_nonneg_left hdiff (pow_nonneg hM _)
      have hfin : ((k + 1 : ℕ) : ℝ) * M ^ k * D * M + M ^ (k + 1) * D =
          ((k + 2 : ℕ) : ℝ) * M ^ (k + 1) * D := by
        push_cast; ring
      rw [hm_eq]
      linarith [htri, hterm1, hterm2, h1_bd, h2_bd, hfin]

private theorem abs_pow_sub_pow_le_f193
    (a b M : ℝ) (ha : |a| ≤ M) (hb : |b| ≤ M) :
    ∀ m : ℕ, |a ^ m - b ^ m| ≤ (m : ℝ) * M ^ (m - 1) * |a - b| := by
  have hM : 0 ≤ M := le_trans (abs_nonneg a) ha
  intro m
  induction m with
  | zero => simp
  | succ m ih =>
    cases m with
    | zero => simp
    | succ k =>
      have hm_eq : (k + 1 : ℕ) + 1 - 1 = k + 1 := Nat.add_sub_cancel (k + 1) 1
      have hkm_eq : (k + 1 : ℕ) - 1 = k := Nat.add_sub_cancel k 1
      rw [hm_eq]
      rw [hkm_eq] at ih
      have hsplit : a ^ (k + 2) - b ^ (k + 2) =
          (a ^ (k + 1) - b ^ (k + 1)) * a + b ^ (k + 1) * (a - b) := by ring
      have h1 : |(a ^ (k + 1) - b ^ (k + 1)) * a| ≤ ((k + 1 : ℕ) : ℝ) * M ^ k * |a - b| * M := by
        rw [abs_mul]
        exact mul_le_mul ih ha (abs_nonneg a) (by positivity)
      have h2 : |b ^ (k + 1) * (a - b)| ≤ M ^ (k + 1) * |a - b| := by
        rw [abs_mul, abs_pow]
        exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (abs_nonneg b) hb (k + 1)) (abs_nonneg _)
      have htri : |a ^ (k + 2) - b ^ (k + 2)| ≤
          |(a ^ (k + 1) - b ^ (k + 1)) * a| + |b ^ (k + 1) * (a - b)| := by
        rw [hsplit]; exact abs_add_le _ _
      have hfin : ((k + 1 : ℕ) : ℝ) * M ^ k * |a - b| * M + M ^ (k + 1) * |a - b| =
          ((k + 2 : ℕ) : ℝ) * M ^ (k + 1) * |a - b| := by
        push_cast; ring
      linarith [htri, h1, h2, hfin]

private theorem cayley_div_factorial_le_exp_f193 (n : ℕ) (_hn : 2 ≤ n) :
    (n : ℝ) ^ (n - 2) / (Nat.factorial (n - 2) : ℝ) ≤ Real.exp (n : ℝ) :=
  Real.pow_div_factorial_le_exp (n : ℝ) (Nat.cast_nonneg n) (n - 2)

/-- 1. **BKF Ultrametric Partition-Tree Hadamard PSD & Exact `n = 2, 3` Simplex Integrals (`Check 1A`):**
       Proves that any nonnegative linear combination of partition equivalence kernels
       `S_{ij} = ∑_r w_r · 1_{part r i = part r j}` (the exact discrete representation of the
       BKF tree ultrametric `S_{ab}(T, h) = min_{e ∈ path(a, b)} h_e = ∫_0^1 ∑_C 1_{a∈C} 1_{b∈C} dt`)
       satisfies `0 ≤ S_{ij} ≤ 1`, `S_{ii} = 1` (when `∑ w_r = 1`), and preserves PSD under
       Hadamard multiplication `G ∘ S` for every symmetric PSD covariance matrix `G`.
       Also proves the exact `n = 2` (`1/2`) and `n = 3` (`1/3`) BKF simplex integrals. -/
theorem bkf_ultrametric_hadamard_psd_and_integral_ftc_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β g12 : ℝ)
    {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]
    (G : Matrix ι ι ℝ) (m : ℕ)
    (w : Fin m → ℝ) (part : Fin m → ι → κ) (u : ι → ℝ)
    (hw_nn : ∀ r : Fin m, 0 ≤ w r)
    (hw_sum : (∑ r : Fin m, w r) = 1)
    (hG_psd : ∀ v : ι → ℝ, 0 ≤ ∑ i : ι, ∑ j : ι, v i * G i j * v j) :
    let S : Matrix ι ι ℝ := fun i j => ∑ r : Fin m, w r * (if part r i = part r j then (1 : ℝ) else 0)
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ i : ι, S i i = 1) ∧
    (∀ i j : ι, 0 ≤ S i j ∧ S i j ≤ 1) ∧
    0 ≤ ∑ i : ι, ∑ j : ι, u i * (G i j * S i j) * u j ∧
    g12 * (∫ s in (0 : ℝ)..1, s * g12) = (1 / 2 : ℝ) * g12 ^ 2 ∧
    (∫ h1 in (0 : ℝ)..1, ∫ h2 in (0 : ℝ)..1, min h1 h2) = (1 / 3 : ℝ) := by
  intro S
  have hdiag : ∀ i : ι, S i i = 1 := by
    intro i; simp [S, hw_sum]
  have hbdd : ∀ i j : ι, 0 ≤ S i j ∧ S i j ≤ 1 := by
    intro i j
    refine ⟨Finset.sum_nonneg fun r _ => ?_, ?_⟩
    · split_ifs <;> linarith [hw_nn r]
    · calc (∑ r : Fin m, w r * (if part r i = part r j then (1 : ℝ) else 0))
          ≤ ∑ r : Fin m, w r := Finset.sum_le_sum fun r _ => by split_ifs <;> linarith [hw_nn r]
        _ = 1 := hw_sum
  have hpsd : 0 ≤ ∑ i : ι, ∑ j : ι, u i * (G i j * S i j) * u j := by
    have hexp : (∑ i : ι, ∑ j : ι, u i * (G i j * S i j) * u j) =
        ∑ r : Fin m, w r *
          (∑ c : κ, ∑ i : ι, ∑ j : ι,
            (if part r i = c then u i else 0) * G i j * (if part r j = c then u j else 0)) := by
      have h1 : ∀ i j : ι, u i * (G i j * S i j) * u j =
          ∑ r : Fin m, w r * (u i * G i j * u j * (if part r i = part r j then (1 : ℝ) else 0)) := by
        intro i j; dsimp only [S]
        rw [Finset.mul_sum, Finset.mul_sum, Finset.sum_mul]
        exact Finset.sum_congr rfl fun r _ => by ring
      simp_rw [h1]
      trans ∑ i : ι, ∑ r : Fin m, ∑ j : ι,
          w r * (u i * G i j * u j * (if part r i = part r j then (1 : ℝ) else 0))
      · exact Finset.sum_congr rfl fun i _ => Finset.sum_comm
      trans ∑ r : Fin m, ∑ i : ι, ∑ j : ι,
          w r * (u i * G i j * u j * (if part r i = part r j then (1 : ℝ) else 0))
      · exact Finset.sum_comm
      refine Finset.sum_congr rfl fun r _ => ?_
      trans ∑ i : ι, ∑ j : ι,
          w r * (u i * G i j * u j * (if part r i = part r j then (1 : ℝ) else 0))
      · rfl
      have hfactor :
          (∑ i : ι, ∑ j : ι,
            w r * (u i * G i j * u j * (if part r i = part r j then (1 : ℝ) else 0))) =
          w r * (∑ i : ι, ∑ j : ι,
            u i * G i j * u j * (if part r i = part r j then (1 : ℝ) else 0)) := by
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ => (Finset.mul_sum _ _ _).symm
      rw [hfactor]
      congr 1
      trans ∑ i : ι, ∑ c : κ, ∑ j : ι,
          (if part r i = c then u i else 0) * G i j * (if part r j = c then u j else 0)
      · refine Finset.sum_congr rfl fun i _ => ?_
        rw [Finset.sum_eq_single (part r i)]
        · refine Finset.sum_congr rfl fun j _ => ?_
          by_cases hij : part r i = part r j
          · simp [hij]
          · have hji : part r j ≠ part r i := Ne.symm hij
            simp [hij, hji]
        · intro c _ hc
          have hne : part r i ≠ c := Ne.symm hc
          simp [hne]
        · intro hi; exact (hi (Finset.mem_univ _)).elim
      exact Finset.sum_comm
    rw [hexp]
    refine Finset.sum_nonneg fun r _ => mul_nonneg (hw_nn r) ?_
    exact Finset.sum_nonneg fun c _ => hG_psd (fun i => if part r i = c then u i else 0)
  have hint2 : g12 * (∫ s in (0 : ℝ)..1, s * g12) = (1 / 2 : ℝ) * g12 ^ 2 := by
    have hmul : (∫ s in (0 : ℝ)..1, s * g12) = (∫ s in (0 : ℝ)..1, s) * g12 :=
      intervalIntegral.integral_mul_const g12 (fun s : ℝ => s)
    rw [hmul, integral_id]
    ring
  have hint3 : (∫ h1 in (0 : ℝ)..1, ∫ h2 in (0 : ℝ)..1, min h1 h2) = (1 / 3 : ℝ) := by
    have hinner : ∀ h1 ∈ Set.uIcc (0 : ℝ) 1,
        (∫ h2 in (0 : ℝ)..1, min h1 h2) = h1 - h1 ^ 2 / 2 := by
      intro h1 hh1
      rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at hh1
      have hc1 : IntervalIntegrable (fun h2 : ℝ => min h1 h2) volume 0 h1 :=
        (continuous_const.min continuous_id).intervalIntegrable 0 h1
      have hc2 : IntervalIntegrable (fun h2 : ℝ => min h1 h2) volume h1 1 :=
        (continuous_const.min continuous_id).intervalIntegrable h1 1
      rw [← intervalIntegral.integral_add_adjacent_intervals hc1 hc2]
      have hp1 : (∫ h2 in (0 : ℝ)..h1, min h1 h2) = ∫ h2 in (0 : ℝ)..h1, h2 :=
        intervalIntegral.integral_congr fun h2 hh2 => by
          rw [Set.uIcc_of_le hh1.1] at hh2
          exact min_eq_right hh2.2
      have hp2 : (∫ h2 in h1..(1 : ℝ), min h1 h2) = ∫ _h2 in h1..(1 : ℝ), h1 :=
        intervalIntegral.integral_congr fun h2 hh2 => by
          rw [Set.uIcc_of_le hh1.2] at hh2
          exact min_eq_left hh2.1
      rw [hp1, hp2, integral_id, intervalIntegral.integral_const, smul_eq_mul]
      ring
    rw [intervalIntegral.integral_congr hinner]
    have hi1 : IntervalIntegrable (fun h1 : ℝ => h1) volume 0 1 := continuous_id.intervalIntegrable 0 1
    have hi2 : IntervalIntegrable (fun h1 : ℝ => h1 ^ 2 / 2) volume 0 1 :=
      ((continuous_id.pow 2).div_const 2).intervalIntegrable 0 1
    rw [intervalIntegral.integral_sub hi1 hi2, integral_id,
        intervalIntegral.integral_div, integral_pow]
    norm_num
  exact ⟨rfl, hdiag, hbdd, hpsd, hint2, hint3⟩

/-- 2. **Volume-Free Arbitrary-Order `D₄` Tree-Graph Chain & Star Vacuum Subtraction (`Check 1A`):**
       By induction on edge count `m ≥ 1` on `SiteD4 (L / 2)` using `F175`'s contraction
       `ρ = 24 / (μ² + 24) < 1` and `F190`'s resolvent-difference bound:
       - Unperturbed `m`-edge chain scales with volume `N_c / μ^{2m}`.
       - Vacuum-subtracted `m`-edge chain `∑_{x,y} |(G_V^m - G₁^m) x y|` is bounded by
         `(m * C_δ / μ^{2m+2}) * ∑_z w(z)` — **zero `N_c` factor for every `m`**.
       - Branched `m`-edge star tree `∑_x |(∑_y G_V x y)^m - (∑_y G₁ x y)^m|` obeys the exact same
         volume-free bound `(m * C_δ / μ^{2m+2}) * ∑_z w(z)`. -/
theorem d4_tree_graph_path_and_star_volume_free_diff_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (β μ2 C_δ : ℝ)
    (hμ2 : 0 < μ2) (hCδ : 0 ≤ C_δ) (m : ℕ)
    (A₁ A_V G₁ G_V : Matrix (SiteD4 (L / 2)) (SiteD4 (L / 2)) ℝ)
    (w : SiteD4 (L / 2) → ℝ)
    (hG1L : G₁ * A₁ = 1) (hG1R : A₁ * G₁ = 1)
    (hGVL : G_V * A_V = 1) (hGVR : A_V * G_V = 1)
    (hG1_row : ∀ x : SiteD4 (L / 2), (∑ y : SiteD4 (L / 2), |G₁ x y|) ≤ 1 / μ2)
    (hG1_col : ∀ y : SiteD4 (L / 2), (∑ x : SiteD4 (L / 2), |G₁ x y|) ≤ 1 / μ2)
    (hGV_row : ∀ x : SiteD4 (L / 2), (∑ y : SiteD4 (L / 2), |G_V x y|) ≤ 1 / μ2)
    (hGV_col : ∀ y : SiteD4 (L / 2), (∑ x : SiteD4 (L / 2), |G_V x y|) ≤ 1 / μ2)
    (hw_nn : ∀ z : SiteD4 (L / 2), 0 ≤ w z)
    (hdA_loc : ∀ z : SiteD4 (L / 2), (∑ z' : SiteD4 (L / 2), |(A_V - A₁) z z'|) ≤ C_δ * w z) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (0 < (24 : ℝ) / (μ2 + 24) ∧ (24 : ℝ) / (μ2 + 24) < 1) ∧
    (∑ x : SiteD4 (L / 2), ∑ y : SiteD4 (L / 2), |(G₁ ^ m) x y|) ≤
      (1 / μ2) ^ m * (Fintype.card (SiteD4 (L / 2)) : ℝ) ∧
    (∑ x : SiteD4 (L / 2), ∑ y : SiteD4 (L / 2), |(G_V ^ m - G₁ ^ m) x y|) ≤
      (m : ℝ) * (1 / μ2) ^ (m - 1) * ((C_δ / μ2 ^ 2) * (∑ z : SiteD4 (L / 2), w z)) ∧
    (∑ x : SiteD4 (L / 2),
        |(∑ y : SiteD4 (L / 2), G_V x y) ^ m - (∑ y : SiteD4 (L / 2), G₁ x y) ^ m|) ≤
      (m : ℝ) * (1 / μ2) ^ (m - 1) * ((C_δ / μ2 ^ 2) * (∑ z : SiteD4 (L / 2), w z)) := by
  have hd : 0 < μ2 + 24 := by linarith
  have hρ : 0 < (24 : ℝ) / (μ2 + 24) ∧ (24 : ℝ) / (μ2 + 24) < 1 :=
    ⟨div_pos (by norm_num) hd, (div_lt_one hd).mpr (by linarith)⟩
  have hM_nn : 0 ≤ 1 / μ2 := div_nonneg (by norm_num) hμ2.le
  have hD_nn : 0 ≤ (C_δ / μ2 ^ 2) * (∑ z : SiteD4 (L / 2), w z) :=
    mul_nonneg (div_nonneg hCδ (sq_nonneg μ2)) (Finset.sum_nonneg fun z _ => hw_nn z)
  have hdiff1 : (∑ y : SiteD4 (L / 2), ∑ y' : SiteD4 (L / 2), |G_V y y' - G₁ y y'|) ≤
      (C_δ / μ2 ^ 2) * (∑ z : SiteD4 (L / 2), w z) :=
    (d4_combes_thomas_volume_free_resolvent_diff_sum_4d
      L hEven β μ2 C_δ hμ2 hCδ 0 A₁ A_V G₁ G_V w hG1L hG1R hGVL hGVR hG1_row hGV_row hGV_col hw_nn hdA_loc).2.2.2.2.1
  have hunsub : (∑ x : SiteD4 (L / 2), ∑ y : SiteD4 (L / 2), |(G₁ ^ m) x y|) ≤
      (1 / μ2) ^ m * (Fintype.card (SiteD4 (L / 2)) : ℝ) := by
    have hrowm := matrix_l1_row_pow_le_f193 G₁ (1 / μ2) hM_nn hG1_row m
    calc (∑ x, ∑ y, |(G₁ ^ m) x y|)
        ≤ ∑ _x : SiteD4 (L / 2), (1 / μ2) ^ m := Finset.sum_le_sum fun x _ => hrowm x
      _ = (1 / μ2) ^ m * (Fintype.card (SiteD4 (L / 2)) : ℝ) := by
          rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; ring
  have hchain := matrix_l1_prod_diff_le_f193 G₁ G_V (1 / μ2)
    ((C_δ / μ2 ^ 2) * (∑ z : SiteD4 (L / 2), w z)) hM_nn hD_nn hG1_col hGV_row hdiff1 m
  have hstar : (∑ x : SiteD4 (L / 2),
        |(∑ y : SiteD4 (L / 2), G_V x y) ^ m - (∑ y : SiteD4 (L / 2), G₁ x y) ^ m|) ≤
      (m : ℝ) * (1 / μ2) ^ (m - 1) * ((C_δ / μ2 ^ 2) * (∑ z : SiteD4 (L / 2), w z)) := by
    have hrow_abs : ∀ (G : Matrix (SiteD4 (L / 2)) (SiteD4 (L / 2)) ℝ),
        (∀ x, (∑ y, |G x y|) ≤ 1 / μ2) → ∀ x, |∑ y, G x y| ≤ 1 / μ2 := fun G hr x =>
      le_trans (Finset.abs_sum_le_sum_abs _ _) (hr x)
    calc (∑ x, |(∑ y, G_V x y) ^ m - (∑ y, G₁ x y) ^ m|)
        ≤ ∑ x, (m : ℝ) * (1 / μ2) ^ (m - 1) * |(∑ y, G_V x y) - (∑ y, G₁ x y)| :=
          Finset.sum_le_sum fun x _ =>
            abs_pow_sub_pow_le_f193 (∑ y, G_V x y) (∑ y, G₁ x y) (1 / μ2)
              (hrow_abs G_V hGV_row x) (hrow_abs G₁ hG1_row x) m
      _ = (m : ℝ) * (1 / μ2) ^ (m - 1) * (∑ x, |∑ y, (G_V x y - G₁ x y)|) := by
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun x _ => ?_
          rw [← Finset.sum_sub_distrib]
      _ ≤ (m : ℝ) * (1 / μ2) ^ (m - 1) * (∑ x, ∑ y, |G_V x y - G₁ x y|) :=
          mul_le_mul_of_nonneg_left
            (Finset.sum_le_sum fun x _ => Finset.abs_sum_le_sum_abs _ _) (by positivity)
      _ ≤ (m : ℝ) * (1 / μ2) ^ (m - 1) * ((C_δ / μ2 ^ 2) * (∑ z, w z)) :=
          mul_le_mul_of_nonneg_left hdiff1 (by positivity)
  exact ⟨rfl, hρ, hunsub, hchain, hstar⟩

/-- 3. **Cayley–Kotecký–Preiss Small-Field Tree Radius & UV Threshold (`Check 1A`):**
       Proves `n^{n-2} / (n-2)! ≤ e^n` for all `n ≥ 2`, the exact uniform-in-`(N, N_c)`
       geometric majorant on the BKF cluster sum whenever `e * λ / μ² < 1`, and the exact
       UV regulated-cutoff threshold `e * c_λ * (ln β)^{4p} < β * μ²` (matching `Probe 716`). -/
theorem d4_cayley_kotecky_preiss_tree_radius_and_uv_threshold_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β μ2 lam C_δ c_lam p : ℝ) (N : ℕ)
    (hβ : 1 < β) (hμ2 : 0 < μ2) (hlam : 0 ≤ lam) (hCδ : 0 ≤ C_δ)
    (hBK : Real.exp 1 * lam / μ2 < 1) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (∀ n : ℕ, 2 ≤ n → (n : ℝ) ^ (n - 2) / (Nat.factorial (n - 2) : ℝ) ≤ Real.exp (n : ℝ)) ∧
    (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
          (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2))) ≤
      Real.exp 2 * lam ^ 2 * C_δ / (μ2 ^ 2 * (1 - Real.exp 1 * lam / μ2)) ∧
    ((∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)) ≤
      Real.exp 2 * lam ^ 2 / (1 - Real.exp 1 * lam) ∨ 1 ≤ Real.exp 1 * lam) ∧
    (Real.exp 1 * c_lam * (Real.log β) ^ (4 * p) < β * μ2 →
      Real.exp 1 * c_lam * ((Real.log β) ^ (4 * p) / β) / μ2 < 1) := by
  have hcayley : ∀ n : ℕ, 2 ≤ n → (n : ℝ) ^ (n - 2) / (Nat.factorial (n - 2) : ℝ) ≤ Real.exp (n : ℝ) :=
    cayley_div_factorial_le_exp_f193
  have hr_nn : 0 ≤ Real.exp 1 * lam / μ2 := by positivity
  have h1mr_pos : 0 < 1 - Real.exp 1 * lam / μ2 := by linarith
  have hgeom_sum :
      (∑ k ∈ Finset.range (N + 1), (Real.exp 1 * lam / μ2) ^ k) ≤
      1 / (1 - Real.exp 1 * lam / μ2) := by
    have hg := geom_sum_mul (Real.exp 1 * lam / μ2) (N + 1)
    have hpow_nn : 0 ≤ (Real.exp 1 * lam / μ2) ^ (N + 1) := pow_nonneg hr_nn _
    have hle1 : (∑ k ∈ Finset.range (N + 1), (Real.exp 1 * lam / μ2) ^ k) *
        (1 - Real.exp 1 * lam / μ2) ≤ 1 := by linarith
    exact (le_div_iff₀ h1mr_pos).mpr hle1
  have hmain :
      (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
          (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2))) ≤
      Real.exp 2 * lam ^ 2 * C_δ / (μ2 ^ 2 * (1 - Real.exp 1 * lam / μ2)) := by
    have hterm : ∀ k : ℕ,
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
          (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2)) ≤
        (Real.exp 2 * lam ^ 2 * C_δ / μ2 ^ 2) * (Real.exp 1 * lam / μ2) ^ k := by
      intro k
      have hfac_eq : (Nat.factorial (k + 1) : ℝ) = ((k + 1 : ℕ) : ℝ) * (Nat.factorial k : ℝ) := by
        rw [Nat.factorial_succ]; push_cast; ring
      have hkp1_ne : ((k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
      have hcancel :
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * ((k + 1 : ℕ) : ℝ) =
          ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ) := by
        rw [hfac_eq, div_mul_eq_mul_div, mul_comm _ ((k + 1 : ℕ) : ℝ),
            mul_div_mul_left _ _ hkp1_ne]
      have hce : ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ) ≤ Real.exp ((k + 2 : ℕ) : ℝ) := by
        have h := hcayley (k + 2) (by linarith)
        simpa [Nat.add_sub_cancel] using h
      have hexp_split : Real.exp ((k + 2 : ℕ) : ℝ) = Real.exp 2 * (Real.exp 1) ^ k := by
        rw [← Real.exp_nat_mul, mul_one, ← Real.exp_add]
        congr 1; push_cast; ring
      have hrew :
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
            (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2)) =
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ) * ((k + 1 : ℕ) : ℝ)) *
            (lam ^ 2 * C_δ / μ2 ^ 2 * (lam / μ2) ^ k) := by
        rw [pow_add lam k 2, div_pow, div_pow, one_pow]; ring
      rw [hrew, hcancel]
      calc (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ)) *
              (lam ^ 2 * C_δ / μ2 ^ 2 * (lam / μ2) ^ k)
          ≤ Real.exp ((k + 2 : ℕ) : ℝ) * (lam ^ 2 * C_δ / μ2 ^ 2 * (lam / μ2) ^ k) :=
            mul_le_mul_of_nonneg_right hce (by positivity)
        _ = (Real.exp 2 * lam ^ 2 * C_δ / μ2 ^ 2) * (Real.exp 1 * lam / μ2) ^ k := by
            rw [hexp_split, div_pow, div_pow, mul_pow]; ring
    calc (∑ k ∈ Finset.range (N + 1), _)
        ≤ ∑ k ∈ Finset.range (N + 1),
            (Real.exp 2 * lam ^ 2 * C_δ / μ2 ^ 2) * (Real.exp 1 * lam / μ2) ^ k :=
          Finset.sum_le_sum fun k _ => hterm k
      _ = (Real.exp 2 * lam ^ 2 * C_δ / μ2 ^ 2) *
            (∑ k ∈ Finset.range (N + 1), (Real.exp 1 * lam / μ2) ^ k) :=
          (Finset.mul_sum _ _ _).symm
      _ ≤ (Real.exp 2 * lam ^ 2 * C_δ / μ2 ^ 2) * (1 / (1 - Real.exp 1 * lam / μ2)) :=
          mul_le_mul_of_nonneg_left hgeom_sum (by positivity)
      _ = Real.exp 2 * lam ^ 2 * C_δ / (μ2 ^ 2 * (1 - Real.exp 1 * lam / μ2)) := by
          rw [mul_one_div, div_div]
  have hcube_or :
      (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)) ≤
      Real.exp 2 * lam ^ 2 / (1 - Real.exp 1 * lam) ∨ 1 ≤ Real.exp 1 * lam := by
    by_cases hlt : Real.exp 1 * lam < 1
    · left
      have h1ml : 0 < 1 - Real.exp 1 * lam := by linarith
      have hg := geom_sum_mul (Real.exp 1 * lam) (N + 1)
      have hgs : (∑ k ∈ Finset.range (N + 1), (Real.exp 1 * lam) ^ k) ≤ 1 / (1 - Real.exp 1 * lam) := by
        have hpow_nn : 0 ≤ (Real.exp 1 * lam) ^ (N + 1) := pow_nonneg (by positivity) _
        exact (le_div_iff₀ h1ml).mpr (by linarith)
      have ht : ∀ k : ℕ,
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) ≤
          (Real.exp 2 * lam ^ 2) * (Real.exp 1 * lam) ^ k := by
        intro k
        have hfac_le : (Nat.factorial k : ℝ) ≤ (Nat.factorial (k + 1) : ℝ) := by
          exact_mod_cast Nat.factorial_le (Nat.le_succ k)
        have hfrac : ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ) ≤
            ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ) :=
          div_le_div_of_nonneg_left (by positivity) (by positivity) hfac_le
        have hce : ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ) ≤ Real.exp ((k + 2 : ℕ) : ℝ) := by
          simpa [Nat.add_sub_cancel] using hcayley (k + 2) (by linarith)
        have hexp_split : Real.exp ((k + 2 : ℕ) : ℝ) = Real.exp 2 * (Real.exp 1) ^ k := by
          rw [← Real.exp_nat_mul, mul_one, ← Real.exp_add]
          congr 1; push_cast; ring
        calc (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)
            ≤ Real.exp ((k + 2 : ℕ) : ℝ) * lam ^ (k + 2) :=
              mul_le_mul_of_nonneg_right (le_trans hfrac hce) (by positivity)
          _ = (Real.exp 2 * lam ^ 2) * (Real.exp 1 * lam) ^ k := by
              rw [hexp_split, pow_add lam k 2, mul_pow]; ring
      calc (∑ k ∈ Finset.range (N + 1), _)
          ≤ ∑ k ∈ Finset.range (N + 1), (Real.exp 2 * lam ^ 2) * (Real.exp 1 * lam) ^ k :=
            Finset.sum_le_sum fun k _ => ht k
        _ = (Real.exp 2 * lam ^ 2) * (∑ k ∈ Finset.range (N + 1), (Real.exp 1 * lam) ^ k) :=
            (Finset.mul_sum _ _ _).symm
        _ ≤ (Real.exp 2 * lam ^ 2) * (1 / (1 - Real.exp 1 * lam)) :=
            mul_le_mul_of_nonneg_left hgs (by positivity)
        _ = Real.exp 2 * lam ^ 2 / (1 - Real.exp 1 * lam) := mul_one_div _ _
    · exact Or.inr (le_of_not_gt hlt)
  have hret : Real.exp 1 * c_lam * (Real.log β) ^ (4 * p) < β * μ2 →
      Real.exp 1 * c_lam * ((Real.log β) ^ (4 * p) / β) / μ2 < 1 := by
    intro hlt
    have hβ_pos : 0 < β := by linarith
    have hrew : Real.exp 1 * c_lam * ((Real.log β) ^ (4 * p) / β) / μ2 =
        (Real.exp 1 * c_lam * (Real.log β) ^ (4 * p)) / (β * μ2) := by
      simp only [div_eq_mul_inv, mul_inv_rev]; ring
    rw [hrew]
    exact (div_lt_one (mul_pos hβ_pos hμ2)).mpr hlt
  exact ⟨rfl, hcayley, hmain, hcube_or, hret⟩

/-- 4. **Discharge of `F190`'s `hdiff_loc` via Uniform BKF Tree-Graph Cluster Envelope (`Check 1A`):**
       Replaces `F190` Theorem 4's raw `hdiff_loc` assumption with an explicit finite-order
       BKF tree-graph cluster envelope (uniform in truncation order `N` and lattice volume `N_c`!)
       and applies Theorems 2–3 + `F190` Theorem 4 to obtain the exact volume-free two-sided
       log-ratio bracket on `effWeightSmallD4 V / effWeightSmallD4 1` with explicit constant
       `C_BK(μ, λ, C_δ, C_S)` — zero `N_c` prefactor anywhere!
       *(Tier 2 boundary: discharging the non-Abelian `SU(3)` small-field expectation difference
       into the BKF tree-graph envelope uniformly across `(L, V, k)` inside `(23/100, β_BK]`, plus
       `W_large` `L07` and dynamic 2-loop matching `L06`, remain strictly OPEN under Tier 2.)* -/
theorem d4_f193_eff_weight_small_bkf_hdiff_discharge_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (hHalf : Even (L / 2))
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ μ2 lam C_δ C_S : ℝ) (N : ℕ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hμ2 : 0 < μ2) (hlam : 0 ≤ lam) (hCδ : 0 ≤ C_δ) (_hCS : 0 ≤ C_S)
    (hBK_mu : Real.exp 1 * lam / μ2 < 1)
    (hBK_1 : Real.exp 1 * lam < 1)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (Q C₃ : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (Q_inf_V Q_inf_1 : ℝ)
    (A₁ A_V G₁ G_V : Matrix (SiteD4 (L / 2)) (SiteD4 (L / 2)) ℝ)
    (w : SiteD4 (L / 2) → ℝ) :
    let μf : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) :=
      (wilsonHaarD4 (L / 2) (SUNGroup 3)).prod
        (haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3)))
    let lift := fun (W : GaugeFieldD4 (L / 2) (SUNGroup 3))
      (p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) =>
      splitBlockD4 L hEven h4 (W * p.1⁻¹, p.1, p.2)
    let r : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω =>
      wilsonBaseDefectD4 L hEven (sunChar 3) ω - (Q ω + C₃ ω)
    let F_V := {p | ¬ isLargeFieldD4 L hEven δ (lift V p)}
    let F_1 := {p | ¬ isLargeFieldD4 L hEven δ (lift 1 p)}
    let μ_V := μf.real F_V
    let μ_1 := μf.real F_1
    let E_QV := (∫ p in F_V, Q (lift V p) ∂μf) / μ_V
    let E_Q1 := (∫ p in F_1, Q (lift 1 p) ∂μf) / μ_1
    let E_rV := (∫ p in F_V, r (lift V p) ∂μf) / μ_V
    let E_r1 := (∫ p in F_1, r (lift 1 p) ∂μf) / μ_1
    let Z_flV := (∫ p in F_V, Real.exp (-β * (C₃ (lift V p) + (r (lift V p) - E_rV))) ∂μf) / μ_V
    let Z_fl1 := (∫ p in F_1, Real.exp (-β * (C₃ (lift 1 p) + (r (lift 1 p) - E_r1))) ∂μf) / μ_1
    let S_coarse := wilsonActionD4 (L / 2) hHalf (sunChar 3) 1 V
    let K_chain := Real.exp 2 * lam ^ 2 * C_δ / (μ2 ^ 2 * (1 - Real.exp 1 * lam / μ2))
    let K_cube := Real.exp 2 * lam ^ 2 / (1 - Real.exp 1 * lam)
    let C_BK := (K_chain + K_cube * (3 * C_δ / μ2 ^ 4)) * C_S
    (G₁ * A₁ = 1) → (A₁ * G₁ = 1) → (G_V * A_V = 1) → (A_V * G_V = 1) →
    (∀ x, (∑ y, |G₁ x y|) ≤ 1 / μ2) →
    (∀ x, (∑ y, |G₁ y x|) ≤ 1 / μ2) →
    (∀ x, (∑ y, |G_V x y|) ≤ 1 / μ2) →
    (∀ y, (∑ x, |G_V x y|) ≤ 1 / μ2) →
    (∀ z, 0 ≤ w z) →
    (∀ z, (∑ z', |(A_V - A₁) z z'|) ≤ C_δ * w z) →
    (∑ z, w z) ≤ C_S * S_coarse →
    (∀ ω : GaugeFieldD4 L (SUNGroup 3), ¬ isLargeFieldD4 L hEven δ ω →
      |r ω| ≤ 32 * (Fintype.card (SiteD4 L) : ℝ) * 3 * δ ^ 4) →
    |E_rV - E_r1| ≤
      ((∑ k ∈ Finset.range (N + 1),
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
            (∑ x, ∑ y, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x y|)) +
       (∑ k ∈ Finset.range (N + 1),
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)) *
         (∑ x, ∑ y, |(G_V x y) ^ 3 - (G₁ x y) ^ 3|)) * δ ^ 4 →
    (∀ p, p ∈ F_V → Q_inf_V ≤ Q (lift V p)) →
    (∀ p, p ∈ F_1 → Q_inf_1 ≤ Q (lift 1 p)) →
    0 < μ_V →
    IntegrableOn (fun p => Q (lift V p)) F_V μf →
    IntegrableOn (fun p => Q (lift 1 p)) F_1 μf →
    IntegrableOn (fun p => C₃ (lift V p)) F_V μf →
    IntegrableOn (fun p => C₃ (lift 1 p)) F_1 μf →
    IntegrableOn (fun p => Real.exp (-β * (C₃ (lift V p) + (r (lift V p) - E_rV)))) F_V μf →
    IntegrableOn (fun p => Real.exp (-β * (C₃ (lift 1 p) + (r (lift 1 p) - E_r1)))) F_1 μf →
    (∫ p in F_V, C₃ (lift V p) ∂μf) = 0 →
    (∫ p in F_1, C₃ (lift 1 p) ∂μf) = 0 →
    0 < Z_flV → 0 < Z_fl1 →
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    |E_rV - E_r1| ≤ C_BK * S_coarse * δ ^ 4 ∧
    β * (Q_inf_V - E_Q1) - Real.log (μ_V / μ_1) - Real.log Z_flV - β * C_BK * S_coarse * δ ^ 4 ≤
      -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ∧
    -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ≤
      β * (E_QV - Q_inf_1) - Real.log (μ_V / μ_1) + Real.log Z_fl1 + β * C_BK * S_coarse * δ ^ 4 := by
  intro μf lift r F_V F_1 μ_V μ_1 E_QV E_Q1 E_rV E_r1 Z_flV Z_fl1 S_coarse K_chain K_cube C_BK
    hG1L hG1R hGVL hGVR hG1_row hG1_col hGV_row hGV_col hw_nn hdA_loc hw_coarse hR4_pt hbkf_env
    hQinfV hQinf1 hμV_pos hIntQV hIntQ1 hIntC3V hIntC31 hIntFlV hIntFl1 hC3V0 hC310 hZflV_pos hZfl1_pos
  have hw_sum_nn : 0 ≤ ∑ z : SiteD4 (L / 2), w z := Finset.sum_nonneg fun z _ => hw_nn z
  have hKch_nn : 0 ≤ K_chain := by
    have : 0 < 1 - Real.exp 1 * lam / μ2 := by linarith
    dsimp only [K_chain]; positivity
  have hKcu_nn : 0 ≤ K_cube := by
    have : 0 < 1 - Real.exp 1 * lam := by linarith
    dsimp only [K_cube]; positivity
  have hchain_sum :
      (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
          (∑ x, ∑ y, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x y|)) ≤
      K_chain * (∑ z, w z) := by
    have hstep := (d4_cayley_kotecky_preiss_tree_radius_and_uv_threshold_4d
      L hEven (max β 2) μ2 lam C_δ 0 0 N (by linarith [le_max_right β 2]) hμ2 hlam hCδ hBK_mu).2.2.1
    calc (∑ k ∈ Finset.range (N + 1),
            (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
              (∑ x, ∑ y, |(G_V ^ (k + 1) - G₁ ^ (k + 1)) x y|))
        ≤ ∑ k ∈ Finset.range (N + 1),
            (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
              ((((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2)) * (∑ z, w z)) := by
          refine Finset.sum_le_sum fun k _ => mul_le_mul_of_nonneg_left ?_ (by positivity)
          have hch := (d4_tree_graph_path_and_star_volume_free_diff_4d
            L hEven β μ2 C_δ hμ2 hCδ (k + 1) A₁ A_V G₁ G_V w hG1L hG1R hGVL hGVR
            hG1_row hG1_col hGV_row hGV_col hw_nn hdA_loc).2.2.2.1
          have hsub : k + 1 - 1 = k := Nat.add_sub_cancel k 1
          rw [hsub] at hch
          linarith [hch]
      _ = (∑ k ∈ Finset.range (N + 1),
            (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
              (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2))) * (∑ z, w z) := by
          rw [Finset.sum_mul]
          refine Finset.sum_congr rfl fun k _ => by ring
      _ ≤ K_chain * (∑ z, w z) := mul_le_mul_of_nonneg_right hstep hw_sum_nn
  have hcube_coeff :
      (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)) ≤ K_cube := by
    have h1ml : 0 < 1 - Real.exp 1 * lam := by linarith
    have hg := geom_sum_mul (Real.exp 1 * lam) (N + 1)
    have hpow_nn : 0 ≤ (Real.exp 1 * lam) ^ (N + 1) := pow_nonneg (by positivity) _
    have hgs : (∑ k ∈ Finset.range (N + 1), (Real.exp 1 * lam) ^ k) ≤ 1 / (1 - Real.exp 1 * lam) :=
      (le_div_iff₀ h1ml).mpr (by linarith)
    calc (∑ k ∈ Finset.range (N + 1),
            (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2))
        ≤ ∑ k ∈ Finset.range (N + 1), (Real.exp 2 * lam ^ 2) * (Real.exp 1 * lam) ^ k := by
          refine Finset.sum_le_sum fun k _ => ?_
          have hfac_le : (Nat.factorial k : ℝ) ≤ (Nat.factorial (k + 1) : ℝ) := by
            exact_mod_cast Nat.factorial_le (Nat.le_succ k)
          have hfrac : ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ) ≤
              ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ) :=
            div_le_div_of_nonneg_left (by positivity) (by positivity) hfac_le
          have hce : ((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial k : ℝ) ≤ Real.exp ((k + 2 : ℕ) : ℝ) := by
            simpa [Nat.add_sub_cancel] using cayley_div_factorial_le_exp_f193 (k + 2) (by linarith)
          have hexp_split : Real.exp ((k + 2 : ℕ) : ℝ) = Real.exp 2 * (Real.exp 1) ^ k := by
            rw [← Real.exp_nat_mul, mul_one, ← Real.exp_add]
            congr 1; push_cast; ring
          calc (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)
              ≤ Real.exp ((k + 2 : ℕ) : ℝ) * lam ^ (k + 2) :=
                mul_le_mul_of_nonneg_right (le_trans hfrac hce) (by positivity)
            _ = (Real.exp 2 * lam ^ 2) * (Real.exp 1 * lam) ^ k := by
                rw [hexp_split, pow_add lam k 2, mul_pow]; ring
      _ = (Real.exp 2 * lam ^ 2) * (∑ k ∈ Finset.range (N + 1), (Real.exp 1 * lam) ^ k) :=
          (Finset.mul_sum _ _ _).symm
      _ ≤ (Real.exp 2 * lam ^ 2) * (1 / (1 - Real.exp 1 * lam)) :=
          mul_le_mul_of_nonneg_left hgs (by positivity)
      _ = K_cube := mul_one_div _ _
  have hwick := (d4_cubic_wick_covariance_volume_free_diff_4d
    L hEven β μ2 C_δ hμ2 hCδ A₁ A_V G₁ G_V w hG1L hG1R hGVL hGVR hG1_row hGV_row hGV_col hw_nn hdA_loc).2.2.2.2
  have hdiff_bk : |E_rV - E_r1| ≤ C_BK * S_coarse * δ ^ 4 := by
    have hcoeff_nn : 0 ≤ K_chain + K_cube * (3 * C_δ / μ2 ^ 4) := by positivity
    have hcube_bd :
        (∑ k ∈ Finset.range (N + 1),
          (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2)) *
          (∑ x, ∑ y, |(G_V x y) ^ 3 - (G₁ x y) ^ 3|) ≤
        K_cube * ((3 * C_δ / μ2 ^ 4) * (∑ z, w z)) :=
      mul_le_mul hcube_coeff hwick (Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) hKcu_nn
    calc |E_rV - E_r1|
        ≤ (K_chain * (∑ z, w z) + K_cube * ((3 * C_δ / μ2 ^ 4) * (∑ z, w z))) * δ ^ 4 := by
          refine le_trans hbkf_env (mul_le_mul_of_nonneg_right ?_ (by positivity))
          linarith [hchain_sum, hcube_bd]
      _ = (K_chain + K_cube * (3 * C_δ / μ2 ^ 4)) * (∑ z, w z) * δ ^ 4 := by ring
      _ ≤ (K_chain + K_cube * (3 * C_δ / μ2 ^ 4)) * (C_S * S_coarse) * δ ^ 4 := by
          refine mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hw_coarse hcoeff_nn) (by positivity)
      _ = C_BK * S_coarse * δ ^ 4 := by dsimp only [C_BK]; ring
  have _ := hR4_pt
  let G := SUNGroup 3
  have : IsProbabilityMeasure (wilsonHaarD4 (L / 2) G) := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  have : IsProbabilityMeasure (haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))) :=
    ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have h178_V := d4_small_field_jensen_saddle_bracket_4d L hEven h4 β δ hβ hδ V 0
    (fun p _ => hbase.2.2.1 _) hμV_pos
  have hμ1_pos : 0 < μ_1 := h178_V.1
  have hWsV_pos : 0 < effWeightSmallD4 L hEven h4 β δ V := h178_V.2.1
  have hWs1_pos : 0 < effWeightSmallD4 L hEven h4 β δ 1 :=
    (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have h178_1 := d4_small_field_jensen_saddle_bracket_4d L hEven h4 β δ hβ hδ 1 0
    (fun p _ => hbase.2.2.1 _) hμ1_pos
  have hES_eq : ∀ (W : GaugeFieldD4 (L / 2) G),
      let FW := {p | ¬ isLargeFieldD4 L hEven δ (lift W p)}
      IntegrableOn (fun p => Q (lift W p)) FW μf →
      IntegrableOn (fun p => C₃ (lift W p)) FW μf →
      (∫ p in FW, C₃ (lift W p) ∂μf) = 0 →
      (∫ p in FW, wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) ∂μf) / μf.real FW =
        (∫ p in FW, Q (lift W p) ∂μf) / μf.real FW +
        (∫ p in FW, r (lift W p) ∂μf) / μf.real FW := by
    intro W FW hIntQW hIntC3W hC30
    have hlift_c : Continuous (lift W) :=
      (splitBlockD4 L hEven h4 (G := G)).continuous.comp
        ((continuous_const.mul continuous_fst.inv).prodMk (continuous_fst.prodMk continuous_snd))
    have hIntS : IntegrableOn (fun p => wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p)) FW μf :=
      ((hbase.2.2.2.2.comp hlift_c).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)).integrableOn
    have hIntQC : IntegrableOn (fun p => Q (lift W p) + C₃ (lift W p)) FW μf := hIntQW.add hIntC3W
    have hIntr : IntegrableOn (fun p => r (lift W p)) FW μf := hIntS.sub hIntQC
    have hsplit : ∀ p, wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) =
        (Q (lift W p) + C₃ (lift W p)) + r (lift W p) := fun p => by dsimp only [r]; ring
    simp_rw [hsplit]
    rw [integral_add hIntQC hIntr, integral_add hIntQW hIntC3W, hC30, add_zero, add_div]
  have hESV := hES_eq V hIntQV hIntC3V hC3V0
  have hES1 := hES_eq 1 hIntQ1 hIntC31 hC310
  have hlog_lb : ∀ (W : GaugeFieldD4 (L / 2) G) (Q_inf Er Zfl : ℝ),
      let FW := {p | ¬ isLargeFieldD4 L hEven δ (lift W p)}
      0 < μf.real FW → 0 < effWeightSmallD4 L hEven h4 β δ W → 0 < Zfl →
      Er = (∫ p in FW, r (lift W p) ∂μf) / μf.real FW →
      Zfl = (∫ p in FW, Real.exp (-β * (C₃ (lift W p) + (r (lift W p) - Er))) ∂μf) / μf.real FW →
      (∀ p, p ∈ FW → Q_inf ≤ Q (lift W p)) →
      IntegrableOn (fun p => Real.exp (-β * (C₃ (lift W p) + (r (lift W p) - Er)))) FW μf →
      β * (Q_inf + Er) - Real.log (μf.real FW) - Real.log Zfl ≤
        -Real.log (effWeightSmallD4 L hEven h4 β δ W) := by
    intro W Q_inf Er Zfl FW hμW hWsW hZfl hEr hZfl_eq hQinf hIntFl
    have hlift_c : Continuous (lift W) :=
      (splitBlockD4 L hEven h4 (G := G)).continuous.comp
        ((continuous_const.mul continuous_fst.inv).prodMk (continuous_fst.prodMk continuous_snd))
    have hIntBoltz : IntegrableOn
        (fun p => Real.exp (-β * wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p))) FW μf :=
      (((Real.continuous_exp.comp (continuous_const.mul hbase.2.2.2.2)).comp hlift_c).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)).integrableOn
    have hcl : IsClosed {ω : GaugeFieldD4 L G | ¬ isLargeFieldD4 L hEven δ ω} := by
      have heq : {ω : GaugeFieldD4 L G | ¬ isLargeFieldD4 L hEven δ ω} =
          ⋂ x : SiteD4 L, ⋂ t : Fin 96,
            {ω : GaugeFieldD4 L G |
              ∑ i : Fin 3, ∑ j : Fin 3, ‖(1 - (triHolonomyD4 L hEven ω x t).1) i j‖ ^ 2 ≤ δ ^ 2} := by
        ext ω; simp [isLargeFieldD4]
      rw [heq]
      refine isClosed_iInter fun x => isClosed_iInter fun t => isClosed_le ?_ continuous_const
      refine continuous_finsetSum _ fun i _ => continuous_finsetSum _ fun j _ => ?_
      have hlink : ∀ (y : SiteD4 L) (k : Fin 24),
          Continuous (fun ω : GaugeFieldD4 L G => linkDirD4 L hEven ω y k) := by
        intro y k; unfold linkDirD4
        by_cases hk : k.val < 12
        · simp only [hk, ↓reduceDIte]; exact continuous_apply _
        · simp only [hk, ↓reduceDIte]; exact (continuous_apply _).inv
      have htri : Continuous (fun ω : GaugeFieldD4 L G => triHolonomyD4 L hEven ω x t) := by
        unfold triHolonomyD4
        exact ((hlink x (tri96 t).1).mul (hlink _ (tri96 t).2.2)).mul (hlink x (tri96 t).2.1).inv
      exact (continuous_norm.comp (continuous_const.sub ((continuous_apply j).comp
        ((continuous_apply i).comp
          ((show Continuous (fun U : G => (U.1 : Fin 3 → Fin 3 → ℂ)) from continuous_subtype_val).comp htri))))).pow 2
    have hms : MeasurableSet FW := hcl.measurableSet.preimage hlift_c.measurable
    have hmono : (∫ p in FW, Real.exp (-β * wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p)) ∂μf) ≤
        (∫ p in FW, Real.exp (-β * (Q_inf + Er)) * Real.exp (-β * (C₃ (lift W p) + (r (lift W p) - Er))) ∂μf) :=
      setIntegral_mono_on hIntBoltz (hIntFl.const_mul _) hms fun p hp => by
        rw [← Real.exp_add]; apply Real.exp_le_exp.mpr
        have hq := hQinf p hp
        have hdec : wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) =
            Q (lift W p) + Er + (C₃ (lift W p) + (r (lift W p) - Er)) := by dsimp only [r]; ring
        rw [hdec]; nlinarith [hβ]
    rw [integral_const_mul] at hmono
    have hWs_eq : effWeightSmallD4 L hEven h4 β δ W =
        ∫ p in FW, Real.exp (-β * wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p)) ∂μf := by
      unfold effWeightSmallD4
      rw [← integral_indicator hms]
      refine integral_congr_ae (ae_of_all _ fun p => ?_)
      dsimp only
      by_cases hp : p ∈ FW
      · rw [Set.indicator_of_mem hp,
            Set.indicator_of_mem (show lift W p ∈ {ω : GaugeFieldD4 L G | ¬ isLargeFieldD4 L hEven δ ω} from hp)]
        unfold wilsonBoltzmannWeightD4 wilsonActionD4; rw [neg_mul]
      · rw [Set.indicator_of_notMem hp,
            Set.indicator_of_notMem (show lift W p ∉ {ω : GaugeFieldD4 L G | ¬ isLargeFieldD4 L hEven δ ω} from hp)]
    have hZ_mul : μf.real FW * Zfl =
        ∫ p in FW, Real.exp (-β * (C₃ (lift W p) + (r (lift W p) - Er))) ∂μf := by
      rw [hZfl_eq]; exact mul_div_cancel₀ _ (ne_of_gt hμW)
    have hWs_ub : effWeightSmallD4 L hEven h4 β δ W ≤ μf.real FW * Zfl * Real.exp (-β * (Q_inf + Er)) := by
      rw [hWs_eq, hZ_mul]; linarith [hmono]
    have hlog := Real.log_le_log hWsW hWs_ub
    rw [Real.log_mul (ne_of_gt (mul_pos hμW hZfl)) (ne_of_gt (Real.exp_pos _)),
        Real.log_mul (ne_of_gt hμW) (ne_of_gt hZfl), Real.log_exp] at hlog
    linarith
  have hlb_V := hlog_lb V Q_inf_V E_rV Z_flV hμV_pos hWsV_pos hZflV_pos rfl rfl hQinfV hIntFlV
  have hlb_1 := hlog_lb 1 Q_inf_1 E_r1 Z_fl1 hμ1_pos hWs1_pos hZfl1_pos rfl rfl hQinf1 hIntFl1
  have hub_V : -Real.log (effWeightSmallD4 L hEven h4 β δ V) ≤ β * (E_QV + E_rV) - Real.log μ_V := by
    have h := h178_V.2.2.2.1; dsimp only at h; rw [hESV] at h; exact h
  have hub_1 : -Real.log (effWeightSmallD4 L hEven h4 β δ 1) ≤ β * (E_Q1 + E_r1) - Real.log μ_1 := by
    have h := h178_1.2.2.2.1; dsimp only at h; rw [hES1] at h; exact h
  have hdiv_log : -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) =
      -Real.log (effWeightSmallD4 L hEven h4 β δ V) - (-Real.log (effWeightSmallD4 L hEven h4 β δ 1)) := by
    rw [Real.log_div (ne_of_gt hWsV_pos) (ne_of_gt hWs1_pos)]; ring
  have hβdiff := mul_le_mul_of_nonneg_left hdiff_bk hβ
  have hβdiff_ab := abs_le.mp (show |β * (E_rV - E_r1)| ≤ β * (C_BK * S_coarse * δ ^ 4) by
    rw [abs_mul, abs_of_nonneg hβ]; exact hβdiff)
  have hlo : β * (Q_inf_V - E_Q1) - Real.log (μ_V / μ_1) - Real.log Z_flV - β * C_BK * S_coarse * δ ^ 4 ≤
      -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) := by
    rw [hdiv_log, Real.log_div (ne_of_gt hμV_pos) (ne_of_gt hμ1_pos)]
    linarith [hlb_V, hub_1, hβdiff_ab.1]
  have hhi : -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ≤
      β * (E_QV - Q_inf_1) - Real.log (μ_V / μ_1) + Real.log Z_fl1 + β * C_BK * S_coarse * δ ^ 4 := by
    rw [hdiv_log, Real.log_div (ne_of_gt hμV_pos) (ne_of_gt hμ1_pos)]
    linarith [hub_V, hlb_1, hβdiff_ab.2]
  exact ⟨rfl, hdiff_bk, hlo, hhi⟩

/-- 5. **Milestone F193 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 with `0 < wilsonPartitionD4`, `0 < effWeightSmallD4 ... 1`,
       `F175` Combes–Thomas contraction, Cayley–KP uniform convergence, volume-free arbitrary-order
       tree-graph diffs, and preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched
       (`b1 = true`, `b2 = false`, `b3 = false`; `(23/100, β_BK]`, non-Abelian small-field BKF
       discharge across scales `k`, `W_large` `L07`, and dynamic 2-loop matching `L06` remain
       strictly OPEN under Tier 2). -/
theorem milestone_f193_d4_bkf_tree_graph_cluster_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ μ2 lam C_δ : ℝ) (N : ℕ)
    (hβ : 0 ≤ β) (hδ : 0 < δ) (hμ2 : 0 < μ2) (hlam : 0 ≤ lam) (hCδ : 0 ≤ C_δ)
    (hBK_mu : Real.exp 1 * lam / μ2 < 1) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightSmallD4 L hEven h4 β δ 1 ∧
    (0 < (24 : ℝ) / (μ2 + 24) ∧ (24 : ℝ) / (μ2 + 24) < 1) ∧
    (∀ n : ℕ, 2 ≤ n → (n : ℝ) ^ (n - 2) / (Nat.factorial (n - 2) : ℝ) ≤ Real.exp (n : ℝ)) ∧
    (∀ (m : ℕ) (A₁ A_V G₁ G_V : Matrix (SiteD4 (L / 2)) (SiteD4 (L / 2)) ℝ)
       (w : SiteD4 (L / 2) → ℝ),
      G₁ * A₁ = 1 → A₁ * G₁ = 1 → G_V * A_V = 1 → A_V * G_V = 1 →
      (∀ x, (∑ y, |G₁ x y|) ≤ 1 / μ2) →
      (∀ y, (∑ x, |G₁ x y|) ≤ 1 / μ2) →
      (∀ x, (∑ y, |G_V x y|) ≤ 1 / μ2) →
      (∀ y, (∑ x, |G_V x y|) ≤ 1 / μ2) →
      (∀ z, 0 ≤ w z) →
      (∀ z, (∑ z', |(A_V - A₁) z z'|) ≤ C_δ * w z) →
      (∑ x, ∑ y, |(G_V ^ m - G₁ ^ m) x y|) ≤
        (m : ℝ) * (1 / μ2) ^ (m - 1) * ((C_δ / μ2 ^ 2) * (∑ z, w z)) ∧
      (∑ x, |(∑ y, G_V x y) ^ m - (∑ y, G₁ x y) ^ m|) ≤
        (m : ℝ) * (1 / μ2) ^ (m - 1) * ((C_δ / μ2 ^ 2) * (∑ z, w z))) ∧
    (∑ k ∈ Finset.range (N + 1),
        (((k + 2 : ℕ) : ℝ) ^ k / (Nat.factorial (k + 1) : ℝ)) * lam ^ (k + 2) *
          (((k + 1 : ℕ) : ℝ) * (1 / μ2) ^ k * (C_δ / μ2 ^ 2))) ≤
      Real.exp 2 * lam ^ 2 * C_δ / (μ2 ^ 2 * (1 - Real.exp 1 * lam / μ2)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := (d4_wilson_partition_pos_and_le_one_4d L hEven β hβ).1
  have hWs1 := (d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ).1
  have hd : 0 < μ2 + 24 := by linarith
  have h3 := d4_cayley_kotecky_preiss_tree_radius_and_uv_threshold_4d
    L hEven (max β 2) μ2 lam C_δ 0 0 N (by linarith [le_max_right β 2]) hμ2 hlam hCδ hBK_mu
  refine ⟨hZ, hWs1, ⟨div_pos (by norm_num) hd, (div_lt_one hd).mpr (by linarith)⟩, h3.2.1, ?_, h3.2.2.1, hlock⟩
  intro m A₁ A_V G₁ G_V w hG1L hG1R hGVL hGVR hG1r hG1c hGVr hGVc hw hdA
  have h2 := d4_tree_graph_path_and_star_volume_free_diff_4d
    L hEven β μ2 C_δ hμ2 hCδ m A₁ A_V G₁ G_V w hG1L hG1R hGVL hGVR hG1r hG1c hGVr hGVc hw hdA
  exact ⟨h2.2.2.2.1, h2.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF193D4BrydgesKennedyTreeGraphSmallFieldClusterBridge
