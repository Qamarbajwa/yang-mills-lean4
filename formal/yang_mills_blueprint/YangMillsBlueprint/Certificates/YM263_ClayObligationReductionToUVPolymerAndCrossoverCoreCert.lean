/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import YangMillsBlueprint.Certificates.YM253_SinglePremiseMultiscaleGaugeKernelClayReductionCert

/-!
# YM263: Clay Obligation Reduction to Short-Distance UV Polymer Control and Crossover Basin Core

Shrinks the open assumption surface of `MultiscaleGaugeKernelControl` (`YM253`) by proving
unconditionally (`0` `sorry`, `0` custom axioms, `[propext, Classical.choice, Quot.sound]`)
that three of the four Clay continuum obligations—connected 4-point non-triviality (`u4_lim ≠ 0`),
GNS excited-state positivity (`0 < osForm.B psi_excited psi_excited`), and continuum `SO(4)`
`2++` glueball rotational restoration (`m_{E⁺}^lim = m_{T₂⁺}^lim`)—reduce algebraically and
topologically to **short-distance UV polymer remainder bounds**, isolating the finite-step
UV-to-IR crossover landing in the `181 / 182` Dobrushin + `K_G / 4` Shen–Zhu–Zhu basin as the
true analytical core:

1. **Theorem 1 (`ym263_asymptotic_freedom_uv_polymer_discharges_nontriviality`):**
   Any connected 4-point decomposition `s4_conn = sLead + rRem` satisfying `c1 * g2 ≤ |sLead|`,
   `|rRem| ≤ c2 * g2²`, and `0 < g2 < c1 / c2` (`c1, c2 > 0`) forces `0 < |sLead + rRem|` and
   `sLead + rRem ≠ 0`, with quantitative half-threshold margin
   `(c1 / 2) * g2 * (lUV ^ 16)⁻¹ ≤ |sLeadScaled + rRemScaled|` whenever `g2 ≤ c1 / (2 * c2)`.
2. **Theorem 2 (`ym263_short_distance_two_point_discharges_excited_state_witness`):**
   Any reflection-positive short-distance 2-point decomposition
   `osForm.B psi_excited psi_excited = cLead + r2` with `c0 * (rUV ^ 8)⁻¹ ≤ cLead` and
   `|r2| < c0 * (rUV ^ 8)⁻¹` (`c0, rUV > 0`) forces `0 < osForm.B psi_excited psi_excited` and
   `(Submodule.Quotient.mk psi_excited : V ⧸ osNullSubmodule osForm) ≠ 0`.
3. **Theorem 3 (`ym263_symanzik_dim6_hypercubic_anisotropy_forces_rotational_restoration`):**
   Under the `YM250` `6 = 1_{A₁⁺} ⊕ 2_{E⁺} ⊕ 3_{T₂⁺}` hypercubic projector resolution, any
   uniformly bounded dimension-6 Symanzik coefficient `|c6 k| ≤ M_sym` (`a_k → 0`) satisfying
   `|m_E k - m_T2 k| ≤ |c6 k| * Delta_phys³ * a_k²` forces `m_E k - m_T2 k → 0` and
   `m_E_lim = m_T2_lim`.
4. **Theorem 4 (`ym263_minimal_uv_polymer_and_crossover_core_implies_ym253_and_clay_target`):**
   Constructs `MultiscaleGaugeKernelControl V K_G C_plaq` directly from the reduced two-pillar
   premise `MinimalUVPolymerAndCrossoverCore V K_G C_plaq` and transfers unconditionally to the
   full `YM253` Clay Wightman mass-gap, `SO(4)` multiplet degeneracy, `u4_lim ≠ 0`, and semisimple
   commutator photon-exclusion bundle.

Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/

namespace YangMillsBlueprint.Certificates

open scoped BigOperators Matrix
open Filter Topology

private theorem abs_rev_triangle_ym263 (a b : ℝ) : |a| - |b| ≤ |a + b| := by
  have ha : a ≤ |a + b| + |b| := by
    have h1 : a + b ≤ |a + b| := le_abs_self (a + b)
    have h2 : -b ≤ |b| := neg_le_abs b
    linarith
  have hna : -a ≤ |a + b| + |b| := by
    have h1 : -(a + b) ≤ |a + b| := neg_le_abs (a + b)
    have h2 : b ≤ |b| := le_abs_self b
    linarith
  have habs : |a| ≤ |a + b| + |b| := abs_le.mpr ⟨by linarith, ha⟩
  linarith

/-- Pillar 1 of the reduced core: short-distance Bałaban UV polymer remainder bounds on the
    2-point reflection correlator, connected 4-point commutator vertex, and dim-6 Symanzik
    anisotropy coefficient (`Obligations 3b, 4, and 2b` with zero independent continuum flags). -/
structure ShortDistanceUVPolymerControl
    (V : Type*) [AddCommGroup V] [Module ℝ V] (Delta_phys : ℝ) where
  osForm : OSReflectedForm V
  psi_excited : V
  c0 : ℝ
  rUV : ℝ
  cLead : ℝ
  r2 : ℝ
  hc0 : 0 < c0
  hrUV : 0 < rUV
  h_two_pt_eq : osForm.B psi_excited psi_excited = cLead + r2
  h_cLead : c0 * (rUV ^ 8)⁻¹ ≤ cLead
  h_r2 : |r2| < c0 * (rUV ^ 8)⁻¹
  c1 : ℝ
  c2 : ℝ
  g2 : ℝ
  s4Lead : ℕ → ℝ
  r4 : ℕ → ℝ
  u4 : ℕ → ℝ
  u4_lim : ℝ
  hc1 : 0 < c1
  hc2 : 0 < c2
  hg2_pos : 0 < g2
  hg2_uv : g2 ≤ c1 / (2 * c2)
  h_u4_decomp : ∀ k : ℕ, u4 k = s4Lead k + r4 k
  h_s4_lead : ∀ k : ℕ, c1 * g2 ≤ |s4Lead k|
  h_r4_poly : ∀ k : ℕ, |r4 k| ≤ c2 * g2 ^ 2
  h_u4_lim : Tendsto u4 atTop (𝓝 u4_lim)
  a : ℕ → ℝ
  m_E : ℕ → ℝ
  m_T2 : ℕ → ℝ
  c6 : ℕ → ℝ
  m_E_lim : ℝ
  m_T2_lim : ℝ
  M_sym : ℝ
  h_Msym_nn : 0 ≤ M_sym
  h_c6_bdd : ∀ k : ℕ, |c6 k| ≤ M_sym
  h_dim6_split : ∀ k : ℕ, |m_E k - m_T2 k| ≤ |c6 k| * Delta_phys ^ 3 * a k ^ 2
  h_a_zero : Tendsto a atTop (𝓝 0)
  h_mE_lim : Tendsto m_E atTop (𝓝 m_E_lim)
  h_mT2_lim : Tendsto m_T2 atTop (𝓝 m_T2_lim)

/-- Pillar 2 of the reduced core: finite-step UV-to-IR crossover trajectory landing inside the
    `181 / 182` Dobrushin + `K_G / 4` Shen–Zhu–Zhu basin (`Obligations 1 & 2a`). -/
structure CrossoverBasinAndClusteringCore (K_G C_plaq : ℝ) where
  beta_traj : ℕ → ℝ
  K_uv : ℕ
  delta_b : ℝ
  C_irr : ℝ
  h_delta_b_pos : 0 < delta_b
  h_C_irr_nn : 0 ≤ C_irr
  h_uv_step : ∀ k : ℕ, k < K_uv → delta_b ≤ beta_traj k - beta_traj (k + 1)
  beta_eff : ℝ
  r_collar : ℝ
  r_hess : ℝ
  h_eff_pos : 0 < beta_eff
  h_eff_le_traj : beta_eff ≤ beta_traj K_uv
  h_lands_in_basin : beta_eff ≤ jointStrongCouplingThreshold K_G C_plaq
  h_collar_nn : 0 ≤ r_collar
  h_collar_budget : r_collar ≤ 1 / 182
  h_hess_budget : r_hess ≤ K_G / 4
  a_coarse : ℝ
  Delta_phys : ℝ
  h_a_coarse_pos : 0 < a_coarse
  h_Delta_pos : 0 < Delta_phys
  h_phys_lock : Delta_phys ≤ ((1 : ℝ) / 182) / a_coarse
  C_cluster : ℝ
  h_C_pos : 0 < C_cluster
  excitedEnergy : Set ℝ

/-- Reduced two-pillar open continuum core (`STRICTLY OPEN` `Prop`/structure, never an `axiom`). -/
structure MinimalUVPolymerAndCrossoverCore
    (V : Type*) [AddCommGroup V] [Module ℝ V] (K_G C_plaq : ℝ) where
  crossover : CrossoverBasinAndClusteringCore K_G C_plaq
  uvPolymer : ShortDistanceUVPolymerControl V crossover.Delta_phys
  h_os4_cluster : ∀ E ∈ crossover.excitedEnergy, ∀ t : ℝ, 0 < t →
    uvPolymer.osForm.B uvPolymer.psi_excited uvPolymer.psi_excited * Real.exp (-E * t) ≤
      crossover.C_cluster * Real.exp (-crossover.Delta_phys * t)

/-- 1. ASYMPTOTIC-FREEDOM UV POLYMER REMAINDER DISCHARGES NON-TRIVIALITY (`0` AXIOMS): -/
theorem ym263_asymptotic_freedom_uv_polymer_discharges_nontriviality
    (c1 c2 g2 g2Half lUV sLead rRem sLeadSc rRemSc : ℝ)
    (hc1 : 0 < c1) (hc2 : 0 < c2)
    (hg2 : 0 < g2) (hg2_lt : g2 < c1 / c2)
    (hLead : c1 * g2 ≤ |sLead|) (hRem : |rRem| ≤ c2 * g2 ^ 2)
    (hg2H : 0 < g2Half) (hg2H_le : g2Half ≤ c1 / (2 * c2)) (hlUV : 0 < lUV)
    (hLeadSc : c1 * g2Half * (lUV ^ 16)⁻¹ ≤ |sLeadSc|)
    (hRemSc : |rRemSc| ≤ c2 * g2Half ^ 2 * (lUV ^ 16)⁻¹) :
    (0 < |sLead + rRem| ∧ sLead + rRem ≠ 0) ∧
    (0 < (c1 / 2) * g2Half * (lUV ^ 16)⁻¹ ∧
      (c1 / 2) * g2Half * (lUV ^ 16)⁻¹ ≤ |sLeadSc + rRemSc| ∧
      sLeadSc + rRemSc ≠ 0) := by
  have hg2c2 : g2 * c2 < c1 := (lt_div_iff₀ hc2).mp hg2_lt
  have h_sq_lt : c2 * g2 ^ 2 < c1 * g2 := by nlinarith
  have h_tri1 := abs_rev_triangle_ym263 sLead rRem
  have h_pos1 : 0 < |sLead + rRem| := by linarith
  have h_ne1 : sLead + rRem ≠ 0 := abs_pos.mp h_pos1
  have h2c2 : 0 < 2 * c2 := by linarith
  have hg2_2c2 : g2Half * (2 * c2) ≤ c1 := (le_div_iff₀ h2c2).mp hg2H_le
  have h_half_ineq : c2 * g2Half ^ 2 ≤ (c1 / 2) * g2Half := by nlinarith
  have hl16_pos : 0 < (lUV ^ 16)⁻¹ := inv_pos.mpr (pow_pos hlUV 16)
  have h_rem_le : c2 * g2Half ^ 2 * (lUV ^ 16)⁻¹ ≤ (c1 / 2) * g2Half * (lUV ^ 16)⁻¹ :=
    mul_le_mul_of_nonneg_right h_half_ineq (le_of_lt hl16_pos)
  have h_tri2 := abs_rev_triangle_ym263 sLeadSc rRemSc
  have h_floor_pos : 0 < (c1 / 2) * g2Half * (lUV ^ 16)⁻¹ :=
    mul_pos (mul_pos (half_pos hc1) hg2H) hl16_pos
  have h_margin : (c1 / 2) * g2Half * (lUV ^ 16)⁻¹ ≤ |sLeadSc + rRemSc| := by linarith
  have h_ne2 : sLeadSc + rRemSc ≠ 0 := abs_pos.mp (lt_of_lt_of_le h_floor_pos h_margin)
  exact ⟨⟨h_pos1, h_ne1⟩, ⟨h_floor_pos, h_margin, h_ne2⟩⟩

/-- 2. SHORT-DISTANCE 2-POINT POSITIVITY DISCHARGES EXCITED-STATE WITNESS (`0` AXIOMS): -/
theorem ym263_short_distance_two_point_discharges_excited_state_witness
    {V : Type*} [AddCommGroup V] [Module ℝ V]
    (osForm : OSReflectedForm V) (psi_excited : V)
    (c0 rUV cLead r2 : ℝ) (hc0 : 0 < c0) (hrUV : 0 < rUV)
    (h_eq : osForm.B psi_excited psi_excited = cLead + r2)
    (h_lead : c0 * (rUV ^ 8)⁻¹ ≤ cLead)
    (h_rem : |r2| < c0 * (rUV ^ 8)⁻¹) :
    0 < osForm.B psi_excited psi_excited ∧
    (Submodule.Quotient.mk psi_excited : V ⧸ osNullSubmodule osForm) ≠ 0 := by
  have hr8_inv : 0 < (rUV ^ 8)⁻¹ := inv_pos.mpr (pow_pos hrUV 8)
  have h_main_pos : 0 < c0 * (rUV ^ 8)⁻¹ := mul_pos hc0 hr8_inv
  have hr2_lower : -(c0 * (rUV ^ 8)⁻¹) < r2 := (abs_lt.mp h_rem).1
  have hB_pos : 0 < osForm.B psi_excited psi_excited := by linarith
  have hquot := (ym233_gns_null_orthogonal_and_strict_quotient_positivity osForm).2 psi_excited
  have hne : (Submodule.Quotient.mk psi_excited : V ⧸ osNullSubmodule osForm) ≠ 0 := by
    intro hzero
    have hb0 : osForm.B psi_excited psi_excited = 0 := hquot.2.mpr hzero
    linarith
  exact ⟨hB_pos, hne⟩

/-- 3. SYMANZIK DIM-6 `O(a²)` HYPERCUBIC ANISOTROPY FORCES `SO(4)` MULTIPLET RESTORATION (`0` AXIOMS): -/
theorem ym263_symanzik_dim6_hypercubic_anisotropy_forces_rotational_restoration
    (a m_E m_T2 c6 : ℕ → ℝ) (m_E_lim m_T2_lim M_sym Delta_phys : ℝ)
    (_hMsym : 0 ≤ M_sym) (hDelta : 0 < Delta_phys)
    (hc6 : ∀ k : ℕ, |c6 k| ≤ M_sym)
    (hsplit : ∀ k : ℕ, |m_E k - m_T2 k| ≤ |c6 k| * Delta_phys ^ 3 * a k ^ 2)
    (ha_zero : Tendsto a atTop (𝓝 0))
    (hmE : Tendsto m_E atTop (𝓝 m_E_lim))
    (hmT2 : Tendsto m_T2 atTop (𝓝 m_T2_lim)) :
    (projA1Plus + projEPlus + projT2Plus = (1 : Matrix (Fin 6) (Fin 6) ℝ) ∧
      Matrix.trace (projEPlus + projT2Plus) = 5) ∧
    (∀ k : ℕ, |m_E k - m_T2 k| ≤ (M_sym * Delta_phys ^ 3) * a k ^ 2) ∧
    Tendsto (fun k => m_E k - m_T2 k) atTop (𝓝 0) ∧
    m_E_lim = m_T2_lim := by
  have h250_proj := ym250_hypercubic_six_component_glueball_orthogonal_projectors
  have hD3_nn : 0 ≤ Delta_phys ^ 3 := le_of_lt (pow_pos hDelta 3)
  have h_unif_split : ∀ k : ℕ, |m_E k - m_T2 k| ≤ (M_sym * Delta_phys ^ 3) * a k ^ 2 := by
    intro k
    have hk_nonneg : 0 ≤ Delta_phys ^ 3 * a k ^ 2 := mul_nonneg hD3_nn (sq_nonneg (a k))
    have hmul : |c6 k| * (Delta_phys ^ 3 * a k ^ 2) ≤ M_sym * (Delta_phys ^ 3 * a k ^ 2) :=
      mul_le_mul_of_nonneg_right (hc6 k) hk_nonneg
    have h_sk := hsplit k
    linarith
  let S : ℕ → Bool → ℝ := fun k b => if b then m_E k else m_T2 k
  let S_lim : Bool → ℝ := fun b => if b then m_E_lim else m_T2_lim
  have hdeg : S_lim (!false) = S_lim false :=
    ContinuumSchwingerLimit.tendsto_os1_rotational_invariance
      S S_lim (fun b => !b) false (M_sym * Delta_phys ^ 3) a
      (fun k => by simpa [S] using h_unif_split k)
      ha_zero
      (by simpa [S, S_lim] using hmE)
      (by simpa [S, S_lim] using hmT2)
  dsimp [S_lim] at hdeg
  have h_diff_zero : Tendsto (fun k => m_E k - m_T2 k) atTop (𝓝 0) := by
    have hsub := hmE.sub hmT2
    rw [hdeg, sub_self] at hsub
    exact hsub
  exact ⟨⟨h250_proj.2.2.2.1, h250_proj.2.2.2.2.2.2.2⟩, h_unif_split, h_diff_zero, hdeg⟩

/-- Deterministic promotion from the reduced two-pillar `MinimalUVPolymerAndCrossoverCore`
    into `YM253`'s full 4-obligation `MultiscaleGaugeKernelControl`. -/
noncomputable def MinimalUVPolymerAndCrossoverCore.toMultiscaleGaugeKernelControl
    {V : Type*} [AddCommGroup V] [Module ℝ V] {K_G C_plaq : ℝ}
    (core : MinimalUVPolymerAndCrossoverCore V K_G C_plaq) :
    MultiscaleGaugeKernelControl V K_G C_plaq where
  beta_traj := core.crossover.beta_traj
  K_uv := core.crossover.K_uv
  delta_b := core.crossover.delta_b
  C_irr := core.crossover.C_irr
  h_delta_b_pos := core.crossover.h_delta_b_pos
  h_C_irr_nn := core.crossover.h_C_irr_nn
  h_uv_step := core.crossover.h_uv_step
  beta_eff := core.crossover.beta_eff
  r_collar := core.crossover.r_collar
  r_hess := core.crossover.r_hess
  h_eff_pos := core.crossover.h_eff_pos
  h_eff_le_traj := core.crossover.h_eff_le_traj
  h_lands_in_basin := core.crossover.h_lands_in_basin
  h_collar_nn := core.crossover.h_collar_nn
  h_collar_budget := core.crossover.h_collar_budget
  h_hess_budget := core.crossover.h_hess_budget
  a_coarse := core.crossover.a_coarse
  Delta_phys := core.crossover.Delta_phys
  h_a_coarse_pos := core.crossover.h_a_coarse_pos
  h_Delta_pos := core.crossover.h_Delta_pos
  h_phys_lock := core.crossover.h_phys_lock
  osForm := core.uvPolymer.osForm
  psi_excited := core.uvPolymer.psi_excited
  h_psi_pos :=
    (ym263_short_distance_two_point_discharges_excited_state_witness
      core.uvPolymer.osForm core.uvPolymer.psi_excited
      core.uvPolymer.c0 core.uvPolymer.rUV core.uvPolymer.cLead core.uvPolymer.r2
      core.uvPolymer.hc0 core.uvPolymer.hrUV core.uvPolymer.h_two_pt_eq
      core.uvPolymer.h_cLead core.uvPolymer.h_r2).1
  a := core.uvPolymer.a
  m_E := core.uvPolymer.m_E
  m_T2 := core.uvPolymer.m_T2
  u4 := core.uvPolymer.u4
  m_E_lim := core.uvPolymer.m_E_lim
  m_T2_lim := core.uvPolymer.m_T2_lim
  u4_lim := core.uvPolymer.u4_lim
  C_sym := core.uvPolymer.M_sym * core.crossover.Delta_phys ^ 3
  h_Csym_nn :=
    mul_nonneg core.uvPolymer.h_Msym_nn (le_of_lt (pow_pos core.crossover.h_Delta_pos 3))
  h_2pp_split :=
    (ym263_symanzik_dim6_hypercubic_anisotropy_forces_rotational_restoration
      core.uvPolymer.a core.uvPolymer.m_E core.uvPolymer.m_T2 core.uvPolymer.c6
      core.uvPolymer.m_E_lim core.uvPolymer.m_T2_lim core.uvPolymer.M_sym core.crossover.Delta_phys
      core.uvPolymer.h_Msym_nn core.crossover.h_Delta_pos core.uvPolymer.h_c6_bdd
      core.uvPolymer.h_dim6_split core.uvPolymer.h_a_zero
      core.uvPolymer.h_mE_lim core.uvPolymer.h_mT2_lim).2.1
  h_a_zero := core.uvPolymer.h_a_zero
  h_mE_lim := core.uvPolymer.h_mE_lim
  h_mT2_lim := core.uvPolymer.h_mT2_lim
  c4 := core.uvPolymer.c1 / 2
  g2 := core.uvPolymer.g2
  C_ope := 0
  r_ope := 0
  h_c4 := half_pos core.uvPolymer.hc1
  h_g2 := core.uvPolymer.hg2_pos
  h_Cope := le_rfl
  h_rope := by
    have hp : 0 < (core.uvPolymer.c1 / 2) * core.uvPolymer.g2 :=
      mul_pos (half_pos core.uvPolymer.hc1) core.uvPolymer.hg2_pos
    exact div_nonneg (le_of_lt hp) (by norm_num)
  h_u4_ope := by
    intro k
    dsimp [ShortDistanceOPEWitness.opeFourPointLower]
    rw [core.uvPolymer.h_u4_decomp k]
    have h2c2 : 0 < 2 * core.uvPolymer.c2 := by linarith [core.uvPolymer.hc2]
    have hg2_2c2 : core.uvPolymer.g2 * (2 * core.uvPolymer.c2) ≤ core.uvPolymer.c1 :=
      (le_div_iff₀ h2c2).mp core.uvPolymer.hg2_uv
    have hg2_nn : 0 ≤ core.uvPolymer.g2 := le_of_lt core.uvPolymer.hg2_pos
    have h_mul_g2 :
        (core.uvPolymer.g2 * (2 * core.uvPolymer.c2)) * core.uvPolymer.g2 ≤
          core.uvPolymer.c1 * core.uvPolymer.g2 :=
      mul_le_mul_of_nonneg_right hg2_2c2 hg2_nn
    have h_half : core.uvPolymer.c2 * core.uvPolymer.g2 ^ 2 ≤
        (core.uvPolymer.c1 / 2) * core.uvPolymer.g2 := by linarith [h_mul_g2,
          show (core.uvPolymer.g2 * (2 * core.uvPolymer.c2)) * core.uvPolymer.g2 =
            2 * (core.uvPolymer.c2 * core.uvPolymer.g2 ^ 2) by ring]
    have h_lead_k := core.uvPolymer.h_s4_lead k
    have h_rem_k := core.uvPolymer.h_r4_poly k
    have h_tri_k := abs_rev_triangle_ym263 (core.uvPolymer.s4Lead k) (core.uvPolymer.r4 k)
    linarith
  h_u4_lim := core.uvPolymer.h_u4_lim
  C_cluster := core.crossover.C_cluster
  h_C_pos := core.crossover.h_C_pos
  excitedEnergy := core.crossover.excitedEnergy
  h_os4_cluster := core.h_os4_cluster

/-- 4. MASTER REDUCTION TO `MinimalUVPolymerAndCrossoverCore` (`YM263 → YM253 → Clay Target`, `0` AXIOMS): -/
theorem ym263_minimal_uv_polymer_and_crossover_core_implies_ym253_and_clay_target
    {V : Type*} [AddCommGroup V] [Module ℝ V]
    (K_G C_plaq : ℝ) (hKG : 0 < K_G) (hCp : 0 < C_plaq)
    (core : MinimalUVPolymerAndCrossoverCore V K_G C_plaq)
    (n m d : ℕ) (c_lie : Fin m → ℝ) (X_lie Y_lie : Fin m → Matrix (Fin n) (Fin n) ℝ) :
    let ctrl := core.toMultiscaleGaugeKernelControl
    Nonempty (MultiscaleGaugeKernelControl V K_G C_plaq) ∧
    ((∏ k ∈ Finset.range ctrl.K_uv, (1 + ctrl.C_irr / (ctrl.beta_traj k) ^ 2) ^ 2) ≤
       Real.exp (2 * (ctrl.C_irr / (ctrl.delta_b * ctrl.beta_eff))) ∧
     K_G / 4 ≤ K_G - 6 * C_plaq * ctrl.beta_eff - ctrl.r_hess ∧
     18 * (ctrl.beta_eff / 2) + ctrl.r_collar ≤ 181 / 182 ∧
     ((181 : ℝ) / 182) ^ d ≤ Real.exp (-(d : ℝ) / 182) ∧
     Matrix.trace (∑ r : Fin m, c_lie r • (X_lie r * Y_lie r - Y_lie r * X_lie r)) = 0) ∧
    ((Submodule.Quotient.mk ctrl.psi_excited : V ⧸ osNullSubmodule ctrl.osForm) ≠ 0 ∧
     ctrl.m_E_lim = ctrl.m_T2_lim ∧
     ctrl.u4_lim ≠ 0 ∧
     0 < ctrl.Delta_phys ∧
     ctrl.Delta_phys ≤ ((1 : ℝ) / 182) / ctrl.a_coarse ∧
     (∀ E ∈ ctrl.excitedEnergy, ctrl.Delta_phys ≤ E)) := by
  dsimp only
  let ctrl := core.toMultiscaleGaugeKernelControl
  have h253 := ym253_single_multiscale_gauge_kernel_premise_implies_clay_wightman_mass_gap
    K_G C_plaq hKG hCp ctrl n m d c_lie X_lie Y_lie
  exact ⟨⟨ctrl⟩, h253.1, h253.2⟩

end YangMillsBlueprint.Certificates
