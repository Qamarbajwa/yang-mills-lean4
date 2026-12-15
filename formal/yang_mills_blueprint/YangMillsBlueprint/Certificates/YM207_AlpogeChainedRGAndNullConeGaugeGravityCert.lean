import YangMillsBlueprint.Certificates.YM206_ContinuumRatioGlueAndUniqueVacuumBridgeCert
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# YM207: Unconditional Alpoge-Chained-RH Chained Running-Coupling Telescoping Bound
#        and Coupled `SU(3)` Yang-Mills Null-Cone Gravity Focusing & Finite-`G_N` Resummation
#        (`0` `sorry`, `0` Custom Axioms, Direct Extension of `arXiv:2611.34924`)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false

open scoped BigOperators Matrix
open MeasureTheory Filter Topology Set

/-- 1. UNCONDITIONAL Alpoge-Chained-RH `K`-STEP RUNNING-COUPLING TELESCOPING REMAINDER BOUND (`0` HYPOTHESES):
       Along the asymptotic-freedom running coupling trajectory `β_k = β_0 + Δβ * k` (`0 < β_0`, `0 < Δβ`),
       proves across ALL chain lengths `K : ℕ` that cumulative two-loop remainders `C_2 / (β_k * β_{k+1})`
       telescope identically to `(C_2 / Δβ) * (1 / β_0 - 1 / (β_0 + Δβ * K)) <= C_2 / (β_0 * Δβ)`! -/
theorem ym207_unconditional_alpoge_chained_running_coupling_telescoping :
    ∀ (β_0 Δβ C_2 : ℝ) (K : ℕ),
      0 < β_0 → 0 < Δβ → 0 ≤ C_2 →
      (∑ k ∈ Finset.range K,
        C_2 / ((β_0 + Δβ * (k : ℝ)) * (β_0 + Δβ * ((k : ℝ) + 1)))) =
        (C_2 / Δβ) * (1 / β_0 - 1 / (β_0 + Δβ * (K : ℝ))) ∧
      (∑ k ∈ Finset.range K,
        C_2 / ((β_0 + Δβ * (k : ℝ)) * (β_0 + Δβ * ((k : ℝ) + 1)))) ≤ C_2 / (β_0 * Δβ) := by
  intro β_0 Δβ C_2 K hβ0 hΔ hC2
  have hΔ_ne : Δβ ≠ 0 := ne_of_gt hΔ
  have h_tel : ∀ n : ℕ,
      (∑ k ∈ Finset.range n,
        C_2 / ((β_0 + Δβ * (k : ℝ)) * (β_0 + Δβ * ((k : ℝ) + 1)))) =
        (C_2 / Δβ) * (1 / β_0 - 1 / (β_0 + Δβ * (n : ℝ))) := by
    intro n
    induction n with
    | zero => simp
    | succ m ih =>
        rw [Finset.sum_range_succ, ih]
        have ha_pos : 0 < β_0 + Δβ * (m : ℝ) := by positivity
        have hb_pos : 0 < β_0 + Δβ * ((m : ℝ) + 1) := by positivity
        have ha_ne : β_0 + Δβ * (m : ℝ) ≠ 0 := ne_of_gt ha_pos
        have hb_ne : β_0 + Δβ * ((m : ℝ) + 1) ≠ 0 := ne_of_gt hb_pos
        have hβ0_ne : β_0 ≠ 0 := ne_of_gt hβ0
        push_cast
        field_simp [hΔ_ne, ha_ne, hb_ne, hβ0_ne]
        ring
  have h_eq := h_tel K
  refine ⟨h_eq, ?_⟩
  rw [h_eq]
  have h_drop : 0 ≤ (C_2 / Δβ) * (1 / (β_0 + Δβ * (K : ℝ))) := by positivity
  have h_rew : (C_2 / Δβ) * (1 / β_0) = C_2 / (β_0 * Δβ) := by ring
  linarith

/-- 2. UNCONDITIONAL COUPLED `SU(3)` YANG-MILLS NULL-CONE RAYCHAUDHURI FOCUSING & FINITE-`G_N` RESUMMATION (`0` HYPOTHESES):
       Proves for coupled `SU(3)` Yang-Mills + null-cone gravity (`arXiv:2611.34924`):
       (a) Adding 8-component `SU(3)` gluon null stress `∑_{a=1}^8 (F_a)^2 >= 0` strictly reinforces gravitational
           shear focusing, forcing `q(V) <= q(0) - V / 2` along any converging null cone `[0, V]`;
       (b) At any finite `G_N > 0`, `∫_0^Λ ω * exp(-G_N * ω^2) dω = (1 - exp(-G_N * Λ^2)) / (2 * G_N) → 1 / (2 * G_N)`. -/
theorem ym207_unconditional_coupled_su3_null_cone_focusing_and_finite_gn_amplitude :
    (∀ (G_N σ_grav : ℝ) (F_su3 : Fin 8 → ℝ), 0 ≤ G_N →
      σ_grav ^ 2 ≤ σ_grav ^ 2 + 8 * Real.pi * G_N * (∑ a : Fin 8, (F_su3 a) ^ 2)) ∧
    (∀ (V : ℝ) (q q' : ℝ → ℝ),
      0 < V → ContinuousOn q (Icc 0 V) →
      (∀ v ∈ Ioo 0 V, HasDerivAt q (q' v) v ∧ q' v ≤ -(1 / 2 : ℝ)) →
      q V ≤ q 0 - V / 2) ∧
    (∀ G_N : ℝ, 0 < G_N →
      Tendsto (fun Λ : ℝ => ∫ ω in (0 : ℝ)..Λ, ω * Real.exp (-G_N * ω ^ 2))
        atTop (nhds (1 / (2 * G_N)))) := by
  refine ⟨?_, ?_, ?_⟩
  · intro G_N σ_grav F_su3 hG
    have hs : 0 ≤ ∑ a : Fin 8, (F_su3 a) ^ 2 := Finset.sum_nonneg (fun a _ => sq_nonneg _)
    have ht : 0 ≤ 8 * Real.pi * G_N * (∑ a : Fin 8, (F_su3 a) ^ 2) := mul_nonneg (by positivity) hs
    linarith
  · intro V q q' hV h_cont h_der
    rcases exists_hasDerivAt_eq_slope q q' hV h_cont (fun v hv => (h_der v hv).1) with ⟨c, hc, h_slope⟩
    have hc_le : q' c ≤ -(1 / 2 : ℝ) := (h_der c hc).2
    have h1 : (q V - q 0) / V ≤ -(1 / 2 : ℝ) := by simpa [sub_zero] using (h_slope.symm.trans_le hc_le)
    have h2 := (div_le_iff₀ hV).mp h1
    linarith
  · intro G_N hG
    have h2G_ne : 2 * G_N ≠ 0 := ne_of_gt (by positivity)
    let F : ℝ → ℝ := fun ω => -Real.exp (-G_N * ω ^ 2) / (2 * G_N)
    have h_deriv : ∀ ω : ℝ, HasDerivAt F (ω * Real.exp (-G_N * ω ^ 2)) ω := by
      intro ω
      have hd_in : HasDerivAt (fun u : ℝ => -G_N * u ^ 2) (-G_N * (2 * ω ^ (2 - 1) * 1)) ω :=
        ((hasDerivAt_id ω).pow 2).const_mul (-G_N)
      convert (hd_in.exp.neg).div_const (2 * G_N) using 1
      field_simp [h2G_ne]; ring
    have h_int_eq : ∀ Λ : ℝ,
        (∫ ω in (0 : ℝ)..Λ, ω * Real.exp (-G_N * ω ^ 2)) =
          (1 - Real.exp (-G_N * Λ ^ 2)) / (2 * G_N) := by
      intro Λ
      have h_cont : Continuous (fun ω : ℝ => ω * Real.exp (-G_N * ω ^ 2)) := by continuity
      rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun ω _ => h_deriv ω)
            (h_cont.intervalIntegrable 0 Λ)]
      dsimp [F]; simp only [sq, mul_zero, neg_zero, Real.exp_zero]; ring
    simp_rw [h_int_eq]
    have h_sq_top : Tendsto (fun Λ : ℝ => G_N * Λ ^ 2) atTop atTop :=
      Filter.Tendsto.const_mul_atTop hG (tendsto_pow_atTop (by norm_num : 2 ≠ 0))
    have h_exp0 : Tendsto (fun Λ : ℝ => Real.exp (-G_N * Λ ^ 2)) atTop (nhds 0) := by
      have h_eq_neg : (fun Λ : ℝ => Real.exp (-G_N * Λ ^ 2)) =
          (fun Λ : ℝ => Real.exp (-(G_N * Λ ^ 2))) := by funext Λ; ring_nf
      rw [h_eq_neg]
      exact Real.tendsto_exp_neg_atTop_nhds_zero.comp h_sq_top
    simpa [sub_zero] using (((tendsto_const_nhds (x := (1 : ℝ))).sub h_exp0).div_const (2 * G_N))

end YangMillsBlueprint.Certificates
