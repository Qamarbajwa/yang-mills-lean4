import YangMillsBlueprint.Certificates.YM235_StrongCouplingClusterAndShenZhuLangevinRicciGapCert
import YangMillsBlueprint.Certificates.YM240_RationalBesselCharacterAnd2x2BlockIntervalEnclosureCert

/-!
# YM244: Unified Strong-Coupling Bridge Cross-Linking Shen-Zhu-Zhu Langevin Ricci Curvature (`YM235`)
# and 18-Neighbor Dobrushin Gibbs Uniqueness (`YM240`) on Shared Rational Intervals

Cross-links the continuous stochastic Langevin side (`YM235`) and the combinatorial lattice Gibbs
contraction side (`YM240`) on a single explicit positive threshold:
1. `ym244_joint_szz_ricci_and_dobrushin_strong_coupling_bridge`:
   Defines `jointStrongCouplingThreshold K_G C_plaq = min (10 / 91) (K_G / (12 * C_plaq)) > 0`
   and proves that for EVERY `β ∈ (0, jointStrongCouplingThreshold K_G C_plaq]`:
   - The Shen-Zhu-Zhu Langevin Bakry-Émery curvature floor satisfies `K_SZZ(β) ≥ K_G / 2 > 0`
     with strict exponential correlation decay `exp(-K_SZZ(β) * t) < 1` (`∀ t > 0`), AND
   - The 4D 18-plaquette Dobrushin uniqueness sum satisfies `18 * (β / 2) ≤ 90 / 91 < 1` with
     rational slack `≥ 1 / 91`, alongside the Bessel ratio sandwich `0 < I₂^[2]/I₁^[2] < β / 4`
     and global Padé block contraction `Q_flow(β) ≤ 321 / 500 < 1`.
2. `ym244_cartan_killing_concrete_rational_strong_windows`:
   Certifies exact rational coupling windows and simultaneous SZZ + Dobrushin margins for
   `SU(3)` (`K_G = 3/4, β_* = 1/16`), `SO(17)` (`K_G = 15/4, β_* = 10/91`), and `E_8`
   (`K_G = 15/2, β_* = 10/91`).

Author: Qamar Munawer
Date: November 27, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

/-- Shared strong-coupling threshold `min(10/91, K_G / (12 C_plaq))` for SZZ + Dobrushin uniqueness. -/
noncomputable def jointStrongCouplingThreshold (K_G C_plaq : ℝ) : ℝ :=
  min ((10 : ℝ) / 91) (K_G / (12 * C_plaq))

/-- 1. UNIFIED SZZ RICCI GAP + DOBRUSHIN GIBBS UNIQUENESS STRONG-COUPLING BRIDGE (`0` AXIOMS): -/
theorem ym244_joint_szz_ricci_and_dobrushin_strong_coupling_bridge
    (K_G C_plaq beta t : ℝ)
    (hKG : 0 < K_G) (hCp : 0 < C_plaq) (ht : 0 < t)
    (hbeta_pos : 0 < beta)
    (hbeta_le : beta ≤ jointStrongCouplingThreshold K_G C_plaq) :
    0 < jointStrongCouplingThreshold K_G C_plaq ∧
    K_G / 2 ≤ K_G - 6 * C_plaq * beta ∧
    Real.exp (-(K_G - 6 * C_plaq * beta) * t) < 1 ∧
    18 * (beta / 2) ≤ 90 / 91 ∧
    1 - 18 * (beta / 2) ≥ 1 / 91 ∧
    (0 < besselI2Approx beta / besselI1Approx beta ∧
     besselI2Approx beta / besselI1Approx beta < beta / 4) ∧
    rationalFlowedContraction beta ≤ 321 / 500 := by
  have h12 : 0 < 12 * C_plaq := by linarith
  have h6 : 0 < 6 * C_plaq := by linarith
  have hthresh_pos : 0 < jointStrongCouplingThreshold K_G C_plaq := by
    unfold jointStrongCouplingThreshold
    exact lt_min (by norm_num) (div_pos hKG h12)
  have hle_dob : beta ≤ 10 / 91 := by
    have hm : jointStrongCouplingThreshold K_G C_plaq ≤ 10 / 91 := min_le_left _ _
    linarith
  have hle_szz12 : beta ≤ K_G / (12 * C_plaq) := by
    have hm : jointStrongCouplingThreshold K_G C_plaq ≤ K_G / (12 * C_plaq) := min_le_right _ _
    linarith
  have hprod12 : beta * (12 * C_plaq) ≤ K_G := (le_div_iff₀ h12).mp hle_szz12
  have hszz_half : K_G / 2 ≤ K_G - 6 * C_plaq * beta := by linarith
  have hstrong : beta < K_G / (6 * C_plaq) := by
    rw [lt_div_iff₀ h6]
    linarith
  have hszz := ym235_shen_zhu_zhu_langevin_bakry_emery_ricci_mass_gap
    K_G C_plaq beta t hKG hCp (le_of_lt hbeta_pos) hstrong ht
  have hdob := ym240_rational_bessel_character_ratio_and_4d_dobrushin_strong_window
    beta beta hbeta_pos (le_of_lt hbeta_pos) hle_dob
  have hpade := ym240_rational_pade_flowed_crossover_contraction_ceiling beta
  exact ⟨hthresh_pos, hszz_half, hszz.2.2, hdob.2.1, hdob.2.2, hdob.1, hpade.2.1⟩

/-- 2. CONCRETE CARTAN-KILLING RATIONAL WINDOWS (`SU(3)`, `SO(17)`, `E_8`, `0` AXIOMS): -/
theorem ym244_cartan_killing_concrete_rational_strong_windows :
    (jointStrongCouplingThreshold (3 / 4) 1 = 1 / 16 ∧
     (3 : ℝ) / 4 - 6 * 1 * (1 / 16) = 3 / 8 ∧
     18 * ((1 : ℝ) / 16 / 2) = 9 / 16 ∧ (9 : ℝ) / 16 < 90 / 91) ∧
    (jointStrongCouplingThreshold (15 / 4) 1 = 10 / 91 ∧
     (15 : ℝ) / 4 - 6 * 1 * (10 / 91) = 1125 / 364 ∧
     18 * ((10 : ℝ) / 91 / 2) = 90 / 91) ∧
    (jointStrongCouplingThreshold (15 / 2) 1 = 10 / 91 ∧
     (15 : ℝ) / 2 - 6 * 1 * (10 / 91) = 1245 / 182) := by
  unfold jointStrongCouplingThreshold
  norm_num

end YangMillsBlueprint.Certificates
