import RiemannBlueprint.PipelineStageL115UDCTychonoffSchwingerCompactnessAndUnconditionalOSContinuumSubseq

/-!
Pipeline Stage L116 — Hop 109 (Phase A2 / Contract C119): Unconditional Inductive `2^m`-Fold Dyadic
Reflection Chessboard Factorization, 4-Observable Hyperplane Chessboard Estimate on `wilsonHaar4D (2 * L) G`,
and Tomboulis-Yaffe Magnetic Center-Vortex Twist Free-Energy Lower Bound Framework.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL116UDCContinuousHaarChessboardEstimateAndCenterVortexBound

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL108UDCOsterwalderSchraderHilbertQuotientAndTransferGap

section ChessboardAndCenterVortexBounds

/-- Binary tree of `2^m` homogeneous reflected cell expectations produced by `m` hyperplane reflections. -/
inductive DyadicChessboardTree : ℕ → Type
  | leaf (val : ℝ) : DyadicChessboardTree 0
  | split {m : ℕ} (left right : DyadicChessboardTree m) : DyadicChessboardTree (m + 1)

/-- Product of all `2^m` homogeneous cell expectations at the leaves of a `DyadicChessboardTree`. -/
def dyadicTreeProd : ∀ {m : ℕ}, DyadicChessboardTree m → ℝ
  | 0, .leaf v => v
  | _ + 1, .split L R => dyadicTreeProd L * dyadicTreeProd R

/-- Leaf count of a depth-`m` dyadic reflection tree (`= 2^m`). -/
def dyadicTreeLeafCount : ∀ {m : ℕ}, DyadicChessboardTree m → ℕ
  | 0, .leaf _ => 1
  | _ + 1, .split L R => dyadicTreeLeafCount L + dyadicTreeLeafCount R

/-- Hierarchical reflection Cauchy-Schwarz witness tree (`c^2 <= |c_L| * |c_R|` at every reflection plane). -/
inductive IsChessboardReflectionWitness : ∀ {m : ℕ}, ℝ → DyadicChessboardTree m → Prop
  | base (c v : ℝ) (hv : 0 ≤ v) (hle : |c| ≤ v) :
      IsChessboardReflectionWitness c (.leaf v)
  | step {m : ℕ} (c c_L c_R : ℝ) (T_L T_R : DyadicChessboardTree m)
      (h_cs : c ^ 2 ≤ |c_L| * |c_R|)
      (hL : IsChessboardReflectionWitness c_L T_L)
      (hR : IsChessboardReflectionWitness c_R T_R) :
      IsChessboardReflectionWitness c (.split T_L T_R)

/-- 1. UNCONDITIONAL `2^m`-FOLD DYADIC REFLECTION CHESSBOARD FACTORIZATION THEOREM:
       Every depth-`m` iterated reflection Cauchy-Schwarz tree `T : DyadicChessboardTree m` has
       `2^m` leaves, `0 <= dyadicTreeProd T`, and satisfies `|c| ^ (2 ^ m) <= dyadicTreeProd T`! -/
theorem dyadic_chessboard_tree_factorization_bound
    {m : ℕ} {c : ℝ} {T : DyadicChessboardTree m}
    (hw : IsChessboardReflectionWitness c T) :
    dyadicTreeLeafCount T = 2 ^ m ∧
    0 ≤ dyadicTreeProd T ∧
    |c| ^ (2 ^ m) ≤ dyadicTreeProd T := by
  induction hw with
  | base c v hv hle =>
    simp [dyadicTreeLeafCount, dyadicTreeProd, hv, hle]
  | @step k c c_L c_R T_L T_R h_cs _ _ ihL ihR =>
    refine ⟨?_, mul_nonneg ihL.2.1 ihR.2.1, ?_⟩
    · change dyadicTreeLeafCount T_L + dyadicTreeLeafCount T_R = 2 ^ (k + 1)
      rw [ihL.1, ihR.1]
      ring
    · change |c| ^ (2 ^ (k + 1)) ≤ dyadicTreeProd T_L * dyadicTreeProd T_R
      have h_pow_eq : |c| ^ (2 ^ (k + 1)) = (c ^ 2) ^ (2 ^ k) := by
        have h2 : 2 ^ (k + 1) = 2 * (2 ^ k) := by ring
        rw [h2, pow_mul, sq_abs]
      rw [h_pow_eq]
      calc (c ^ 2) ^ (2 ^ k)
        _ ≤ (|c_L| * |c_R|) ^ (2 ^ k) := pow_le_pow_left₀ (sq_nonneg c) h_cs (2 ^ k)
        _ = |c_L| ^ (2 ^ k) * |c_R| ^ (2 ^ k) := mul_pow |c_L| |c_R| (2 ^ k)
        _ ≤ dyadicTreeProd T_L * dyadicTreeProd T_R :=
          mul_le_mul ihL.2.2 ihR.2.2 (pow_nonneg (abs_nonneg c_R) _) ihL.2.1

/-- 2. UNCONDITIONAL 4-OBSERVABLE CHESSBOARD ESTIMATE ON `wilsonHaar4D (2 * L) G`:
       Directly on the continuous 4D Wilson Haar measure `wilsonHaar4D (2 * L) G`, for ANY four
       upper-half observables `F₁, F₂, F₃, F₄ : UpperHalfObs4D L G` and any two-plane observable
       expectation `C` satisfying `C ^ 2 <= |⟨F₁, F₂⟩_{OS}| * |⟨F₃, F₄⟩_{OS}|`, we have:
         `C ^ 4 <= (⟨F₁, F₁⟩_{OS} * ⟨F₂, F₂⟩_{OS}) * (⟨F₃, F₃⟩_{OS} * ⟨F₄, F₄⟩_{OS})`! -/
theorem wilsonOSPairing4D_four_fold_chessboard_inequality
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_inv : ∀ u : G, χ u⁻¹ = χ u)
    (β : ℝ) (hβ : 0 ≤ β)
    (F₁ F₂ F₃ F₄ : UpperHalfObs4D L G) (C : ℝ)
    (h_plane : C ^ 2 ≤ |wilsonOSPairing4D L G χ β F₁ F₂| * |wilsonOSPairing4D L G χ β F₃ F₄|) :
    (wilsonOSPairing4D L G χ β F₁ F₂) ^ 2 ≤
      wilsonOSPairing4D L G χ β F₁ F₁ * wilsonOSPairing4D L G χ β F₂ F₂ ∧
    C ^ 4 ≤
      (wilsonOSPairing4D L G χ β F₁ F₁ * wilsonOSPairing4D L G χ β F₂ F₂) *
        (wilsonOSPairing4D L G χ β F₃ F₃ * wilsonOSPairing4D L G χ β F₄ F₄) := by
  have h_cs12 := wilsonOSPairing4D_cauchy_schwarz L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁ F₂
  have h_cs34 := wilsonOSPairing4D_cauchy_schwarz L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₃ F₄
  have h11 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₁ F₂).2
  have h22 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₂ F₁).2
  have h33 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₃ F₄).2
  have h44 := (wilsonOSPairing4D_symm_and_nonneg L G χ hχ_cont hχ_one hχ_le_one hχ_conj hχ_inv β hβ F₄ F₃).2
  let T₁₂ : DyadicChessboardTree 1 := .split (.leaf (wilsonOSPairing4D L G χ β F₁ F₁))
    (.leaf (wilsonOSPairing4D L G χ β F₂ F₂))
  let T₃₄ : DyadicChessboardTree 1 := .split (.leaf (wilsonOSPairing4D L G χ β F₃ F₃))
    (.leaf (wilsonOSPairing4D L G χ β F₄ F₄))
  have hw12 : IsChessboardReflectionWitness (wilsonOSPairing4D L G χ β F₁ F₂) T₁₂ :=
    .step _ (wilsonOSPairing4D L G χ β F₁ F₁) (wilsonOSPairing4D L G χ β F₂ F₂) _ _
      (by rw [abs_of_nonneg h11, abs_of_nonneg h22]; exact h_cs12)
      (.base _ _ h11 (by rw [abs_of_nonneg h11]))
      (.base _ _ h22 (by rw [abs_of_nonneg h22]))
  have hw34 : IsChessboardReflectionWitness (wilsonOSPairing4D L G χ β F₃ F₄) T₃₄ :=
    .step _ (wilsonOSPairing4D L G χ β F₃ F₃) (wilsonOSPairing4D L G χ β F₄ F₄) _ _
      (by rw [abs_of_nonneg h33, abs_of_nonneg h44]; exact h_cs34)
      (.base _ _ h33 (by rw [abs_of_nonneg h33]))
      (.base _ _ h44 (by rw [abs_of_nonneg h44]))
  have hw_top : IsChessboardReflectionWitness C (.split T₁₂ T₃₄) :=
    .step C _ _ T₁₂ T₃₄ h_plane hw12 hw34
  have h_res := (dyadic_chessboard_tree_factorization_bound hw_top).2.2
  simp only [dyadicTreeProd, T₁₂, T₃₄] at h_res
  have hc4 : |C| ^ (2 ^ (1 + 1)) = C ^ 4 := by
    rw [show 2 ^ (1 + 1) = 2 * 2 from rfl, pow_mul, sq_abs]
    ring
  rw [hc4] at h_res
  exact ⟨h_cs12, h_res⟩

/-- 3. TOMBOULIS-YAFFE MAGNETIC CENTER-VORTEX TWIST PARTITION RATIO & FREE-ENERGY LOWER BOUND:
       For any continuous center-twisted action defect `S_twist : GaugeField4D L G → ℝ` (`0 <= S_twist <= M_tw`)
       on `wilsonHaar4D L G` (`β >= 0`), the twisted partition integral `Z_twist` satisfies `0 < Z_twist <= 1`,
       and whenever `Z_twist / wilsonPartition4D L G χ β <= exp(-ΔF_vortex)` (`ΔF_vortex > 0`),
       the magnetic vortex free-energy cost `-Real.log (Z_twist / Z_untwist)` is strictly `>= ΔF_vortex > 0`! -/
theorem wilsonCenterVortex_twisted_free_energy_lower_bound
    (L : ℕ) [NeZero L] (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (β M_tw : ℝ) (hβ : 0 ≤ β) (_hM : 0 ≤ M_tw)
    (S_twist : GaugeField4D L G → ℝ) (hSt_cont : Continuous S_twist)
    (hSt_bounds : ∀ ω : GaugeField4D L G, 0 ≤ S_twist ω ∧ S_twist ω ≤ M_tw) :
    let Z_twist := ∫ ω, Real.exp (-(β * S_twist ω)) ∂(wilsonHaar4D L G)
    let Z_untwist := wilsonPartition4D L G χ β
    0 < Z_twist ∧
    Z_twist ≤ 1 ∧
    (∀ ΔF_vortex : ℝ, 0 < ΔF_vortex → Z_twist / Z_untwist ≤ Real.exp (-ΔF_vortex) →
      ΔF_vortex ≤ -Real.log (Z_twist / Z_untwist) ∧ 0 < -Real.log (Z_twist / Z_untwist)) := by
  intro Z_twist Z_untwist
  let μ := wilsonHaar4D L G
  have hw_cont : Continuous (fun ω => Real.exp (-(β * S_twist ω))) :=
    Real.continuous_exp.comp ((continuous_const.mul hSt_cont).neg)
  have hw_int : Integrable (fun ω => Real.exp (-(β * S_twist ω))) μ :=
    hw_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hZ_lb : Real.exp (-(β * M_tw)) ≤ Z_twist := by
    have hpt : ∀ ω, Real.exp (-(β * M_tw)) ≤ Real.exp (-(β * S_twist ω)) := fun ω =>
      Real.exp_le_exp.mpr (by linarith [mul_le_mul_of_nonneg_left (hSt_bounds ω).2 hβ])
    have hm := integral_mono (integrable_const _) hw_int hpt
    simp [integral_const, Measure.real, measure_univ] at hm
    exact hm
  have hZ_pos : 0 < Z_twist := lt_of_lt_of_le (Real.exp_pos _) hZ_lb
  have hZ_le1 : Z_twist ≤ 1 := by
    have hpt1 : ∀ ω, Real.exp (-(β * S_twist ω)) ≤ (1 : ℝ) := fun ω =>
      Real.exp_le_one_iff.mpr (by linarith [mul_nonneg hβ (hSt_bounds ω).1])
    have hm1 := integral_mono hw_int (integrable_const (1 : ℝ)) hpt1
    simp [integral_const, Measure.real, measure_univ] at hm1
    exact hm1
  have hZu_pos := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
    L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ zero_lt_one).2.2.2
  refine ⟨hZ_pos, hZ_le1, fun ΔF hΔF h_rat => ?_⟩
  have h_rat_pos : 0 < Z_twist / Z_untwist := div_pos hZ_pos hZu_pos
  have h_log := Real.log_le_log h_rat_pos h_rat
  rw [Real.log_exp] at h_log
  exact ⟨by linarith, by linarith⟩

end ChessboardAndCenterVortexBounds

end RiemannBlueprint.PipelineStageL116UDCContinuousHaarChessboardEstimateAndCenterVortexBound
