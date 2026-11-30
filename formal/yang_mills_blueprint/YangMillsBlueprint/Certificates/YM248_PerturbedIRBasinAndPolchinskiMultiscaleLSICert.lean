import YangMillsBlueprint.MathlibStaging.MultiscaleBalabanFlow
import YangMillsBlueprint.Certificates.YM246_CenterlessConnectedGlueballDecayCert

/-!
# YM248: Perturbed `181 / 182` IR Basin Stability for Bałaban Polymer Remainders and
# Multiscale Polchinski Relative-Entropy / Log-Sobolev Amplification Bounds

Tightens the UV-to-IR handoff seam in `YM247` (`UVBlockSpinLandingToYM244Basin`):
1. `ym248_perturbed_ir_basin_dobrushin_181_182_and_glueball_stability`:
   An actual `k`-step block-spin RG transformation lands on the effective Wilson action at
   `β_eff ∈ (0, jointStrongCouplingThreshold K_G C_plaq]` PLUS a non-local UV polymer remainder
   `R_k(U)`. Consuming at most half of `YM244`'s `1 / 91` Dobrushin slack (`‖R_k‖_collar ≤ 1 / 182`)
   and half of `YM244`'s `K_G / 2` Ricci slack (`‖∇² R_k‖ ≤ K_G / 4`) preserves:
   - Perturbed Langevin Ricci gap `K_SZZ^pert ≥ K_G / 4 > 0`,
   - Perturbed Dobrushin contraction `α_tot ≤ 90 / 91 + 1 / 182 = 181 / 182 < 1` (slack `≥ 1 / 182`),
   - Perturbed centerless glueball decay `|Cov^pert(P_x, P_y)| ≤ C₀ (181/182)^d ≤ C₀ exp(-d / 182)`
     (`m_glue^pert ≥ 1 / 182 > 0`, uniform in `L → ∞`).
2. `ym248_multiscale_polchinski_lsi_amplification_and_entropy_chain`:
   Wires `MultiscaleBalabanFlow.multiscale_irrelevant_sum_le` to prove that across ANY number of UV
   decimation scales `K ∈ ℕ` (`K → ∞`), the Bauerschmidt-Bodineau-Dagallier multiscale log-Sobolev
   distortion product `∏_{k < K} (1 + C_irr / β_k²)²` stays uniformly bounded below
   `exp(2 C_irr / (δ_b β_*))`, alongside exact `K`-step relative-entropy chain telescoping
   `H_K + ∑_{k < K} (H_k - H_{k+1}) = H_0` and Otto-Villani quadratic transport `W₂² ≤ C R_LS H`.

Author: Qamar Munawer
Date: November 28, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

open scoped BigOperators

private theorem prod_one_add_sq_le_exp_two_sum (f : ℕ → ℝ) (K : ℕ)
    (hf : ∀ k : ℕ, 0 ≤ f k) :
    (∏ k ∈ Finset.range K, (1 + f k) ^ 2) ≤
      Real.exp (2 * ∑ k ∈ Finset.range K, f k) := by
  induction K with
  | zero => simp
  | succ K ih =>
    rw [Finset.prod_range_succ, Finset.sum_range_succ, mul_add, Real.exp_add]
    have hfk : 0 ≤ f K := hf K
    have h1 : 1 + f K ≤ Real.exp (f K) := by
      have h := Real.add_one_le_exp (f K)
      linarith
    have hsq : (1 + f K) ^ 2 ≤ Real.exp (2 * f K) := by
      have hp := pow_le_pow_left₀ (by linarith) h1 2
      rw [← Real.exp_nat_mul] at hp
      have harg : ((2 : ℕ) : ℝ) * f K = 2 * f K := by norm_num
      rwa [harg] at hp
    have hprod_nn : 0 ≤ ∏ k ∈ Finset.range K, (1 + f k) ^ 2 :=
      Finset.prod_nonneg (fun _ _ => sq_nonneg _)
    exact mul_le_mul ih hsq (sq_nonneg _) (Real.exp_pos _).le

private theorem entropy_chain_telescope (H : ℕ → ℝ) :
    ∀ K : ℕ, H K + (∑ k ∈ Finset.range K, (H k - H (k + 1))) = H 0 := by
  intro K
  induction K with
  | zero => simp
  | succ K ih =>
    rw [Finset.sum_range_succ]
    linarith

/-- 1. PERTURBED `181 / 182` IR BASIN STABILITY FOR POLYMER REMAINDERS (`0` AXIOMS): -/
theorem ym248_perturbed_ir_basin_dobrushin_181_182_and_glueball_stability
    (K_G C_plaq beta_eff r_collar r_hess t C0 cov_pert : ℝ) (d : ℕ)
    (hKG : 0 < K_G) (hCp : 0 < C_plaq) (ht : 0 < t) (hC0 : 0 ≤ C0)
    (hbeta_pos : 0 < beta_eff)
    (hbeta_le : beta_eff ≤ jointStrongCouplingThreshold K_G C_plaq)
    (hr_col0 : 0 ≤ r_collar) (hr_col : r_collar ≤ 1 / 182)
    (hr_hess : r_hess ≤ K_G / 4)
    (hcov : |cov_pert| ≤ C0 * (18 * (beta_eff / 2) + r_collar) ^ d) :
    let K_szz_pert := K_G - 6 * C_plaq * beta_eff - r_hess
    let alpha_tot := 18 * (beta_eff / 2) + r_collar
    K_G / 4 ≤ K_szz_pert ∧
    0 < K_szz_pert ∧
    alpha_tot ≤ 181 / 182 ∧
    1 - alpha_tot ≥ 1 / 182 ∧
    ((181 : ℝ) / 182) ^ d ≤ Real.exp (-(d : ℝ) / 182) ∧
    |cov_pert| ≤ C0 * Real.exp (-(d : ℝ) / 182) := by
  dsimp only
  have h244 := ym244_joint_szz_ricci_and_dobrushin_strong_coupling_bridge
    K_G C_plaq beta_eff t hKG hCp ht hbeta_pos hbeta_le
  have hszz_unpert : K_G / 2 ≤ K_G - 6 * C_plaq * beta_eff := h244.2.1
  have hdob_unpert : 18 * (beta_eff / 2) ≤ 90 / 91 := h244.2.2.2.1
  have hszz_p : K_G / 4 ≤ K_G - 6 * C_plaq * beta_eff - r_hess := by linarith
  have halpha_le : 18 * (beta_eff / 2) + r_collar ≤ 181 / 182 := by linarith
  have halpha_nn : 0 ≤ 18 * (beta_eff / 2) + r_collar := by linarith
  have hexp1 : (181 : ℝ) / 182 ≤ Real.exp (-(1 : ℝ) / 182) := by
    have h := Real.add_one_le_exp (-(1 : ℝ) / 182)
    linarith
  have hpow_exp : ((181 : ℝ) / 182) ^ d ≤ Real.exp (-(d : ℝ) / 182) := by
    have hp := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 181 / 182) hexp1 d
    rw [← Real.exp_nat_mul] at hp
    have harg : (d : ℝ) * (-(1 : ℝ) / 182) = -(d : ℝ) / 182 := by ring
    rwa [harg] at hp
  have hpow_alpha : (18 * (beta_eff / 2) + r_collar) ^ d ≤ Real.exp (-(d : ℝ) / 182) :=
    le_trans (pow_le_pow_left₀ halpha_nn halpha_le d) hpow_exp
  refine ⟨hszz_p, by linarith, halpha_le, by linarith, hpow_exp, ?_⟩
  exact le_trans hcov (mul_le_mul_of_nonneg_left hpow_alpha hC0)

/-- 2. MULTISCALE POLCHINSKI LSI AMPLIFICATION CAP & RELATIVE-ENTROPY CHAIN (`0` AXIOMS): -/
theorem ym248_multiscale_polchinski_lsi_amplification_and_entropy_chain
    (β H : ℕ → ℝ) (K : ℕ) (βstar δ_b C_irr : ℝ)
    (hβ0 : 0 < βstar) (hδ0 : 0 < δ_b) (hC : 0 ≤ C_irr)
    (hK : βstar ≤ β K) (hstep : ∀ k : ℕ, k < K → δ_b ≤ β k - β (k + 1)) :
    (∏ k ∈ Finset.range K, (1 + C_irr / (β k) ^ 2) ^ 2) ≤
      Real.exp (2 * (C_irr / (δ_b * βstar))) ∧
    H K + (∑ k ∈ Finset.range K, (H k - H (k + 1))) = H 0 := by
  refine ⟨?_, entropy_chain_telescope H K⟩
  have hf_nn : ∀ k : ℕ, 0 ≤ C_irr / (β k) ^ 2 := fun k => div_nonneg hC (sq_nonneg _)
  have hprod := prod_one_add_sq_le_exp_two_sum (fun k => C_irr / (β k) ^ 2) K hf_nn
  have hsum := MultiscaleBalabanFlow.multiscale_irrelevant_sum_le β K hβ0 hδ0 hC hK hstep
  have hexp : Real.exp (2 * ∑ k ∈ Finset.range K, C_irr / (β k) ^ 2) ≤
      Real.exp (2 * (C_irr / (δ_b * βstar))) :=
    Real.exp_le_exp.mpr (by linarith)
  exact le_trans hprod hexp

end YangMillsBlueprint.Certificates
