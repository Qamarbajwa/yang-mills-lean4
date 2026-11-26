import RiemannBlueprint.PipelineStageL122UDCGibbsChebyshevStrictCoolingAndBlockDisorderBridge
import RiemannBlueprint.PipelineStageL114UDCRung5DContinuumScalingOS0ToOS4AndClayFrontierSynthesis

/-!
Pipeline Stage L123 — Hop 116 (Item 2 Attack / Contract C126): Exact `(2^K)^2 = 4^K` Dyadic
Block-RG Dimensional Scale Cancellation (`(m_coarse / 2^K) / sqrt(σ_coarse / 4^K) = m_coarse / sqrt(σ_coarse)`
for ALL `K : ℕ`) and Automatic Construction of `Rung5DOpenContinuumSyncCertificate` from Multi-Scale
Block-RG Covariance + `Rung 5C` Entry (`0` Custom Axioms).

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

namespace RiemannBlueprint.PipelineStageL123UDCRGDimensionalScaleCancellationAndRung5DReduction

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL114UDCRung5DContinuumScalingOS0ToOS4AndClayFrontierSynthesis

section RGDimensionalScaleCancellationAndRung5DReduction

/-- 1. UNCONDITIONAL DYADIC BLOCK-RG `(2^K)^2 = 4^K` DIMENSIONAL SCALE CANCELLATION (`0` AXIOMS):
       Across `K` dyadic block-RG steps (`b = 2`), a 1D correlation length scales by `2^K`
       (`m_lat = m_coarse / 2^K`) while a 2D area-law Wilson loop scales by `(2^K)^2 = 4^K`
       (`σ_lat = σ_coarse / 4^K`). Their dimensionless Rung 5D ratio IDENTICALLY cancels `2^K`
       for EVERY `K : ℕ`:
         `(m_coarse / 2^K) / Real.sqrt (σ_coarse / 4^K) = m_coarse / Real.sqrt σ_coarse`! -/
theorem dyadic_block_rg_mass_to_sqrt_string_tension_scale_invariance
    (m_coarse σ_coarse : ℝ) (hσ : 0 < σ_coarse) (K : ℕ) :
    let m_lat := m_coarse / ((2 : ℝ) ^ K)
    let σ_lat := σ_coarse / ((4 : ℝ) ^ K)
    0 < σ_lat ∧
    Real.sqrt σ_lat = Real.sqrt σ_coarse / ((2 : ℝ) ^ K) ∧
    m_lat / Real.sqrt σ_lat = m_coarse / Real.sqrt σ_coarse := by
  intro m_lat σ_lat
  have h2K_pos : 0 < (2 : ℝ) ^ K := by positivity
  have h4K_pos : 0 < (4 : ℝ) ^ K := by positivity
  have hσ_lat_pos : 0 < σ_lat := div_pos hσ h4K_pos
  have h4_eq_sq : (4 : ℝ) ^ K = ((2 : ℝ) ^ K) ^ 2 := by
    calc (4 : ℝ) ^ K = ((2 : ℝ) ^ 2) ^ K := by norm_num
      _ = (2 : ℝ) ^ (2 * K) := (pow_mul 2 2 K).symm
      _ = (2 : ℝ) ^ (K * 2) := by rw [mul_comm]
      _ = ((2 : ℝ) ^ K) ^ 2 := pow_mul 2 K 2
  have h_sqrt_4K : Real.sqrt ((4 : ℝ) ^ K) = (2 : ℝ) ^ K := by
    rw [h4_eq_sq, Real.sqrt_sq (le_of_lt h2K_pos)]
  have h_sqrt_lat : Real.sqrt σ_lat = Real.sqrt σ_coarse / ((2 : ℝ) ^ K) := by
    dsimp [σ_lat]
    rw [Real.sqrt_div (le_of_lt hσ), h_sqrt_4K]
  refine ⟨hσ_lat_pos, h_sqrt_lat, ?_⟩
  rw [h_sqrt_lat]
  dsimp [m_lat]
  have hs_ne : Real.sqrt σ_coarse ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hσ)
  have h2_ne : (2 : ℝ) ^ K ≠ 0 := ne_of_gt h2K_pos
  field_simp [hs_ne, h2_ne]

/-- 2. ITEM 2 REDUCTION THEOREM: AUTOMATIC CONSTRUCTION OF `Rung5DOpenContinuumSyncCertificate`
       FROM DYADIC BLOCK-RG SCALE COVARIANCE + COARSE IR CLUSTER FLOOR!
       Suppose along `n -> infty` (`K_seq n -> infty` dyadic RG steps into `[0, β_IR]`):
       - Coarse IR string tension stays in `[σ_IR_min, σ_IR_max]` (`0 < σ_IR_min <= σ_coarse n <= σ_IR_max`),
       - Coarse IR mass gap stays above `m_IR_star > 0` (`m_IR_star <= m_coarse n`),
       - Fine lattice quantities obey dyadic RG scaling `m_lat n = m_coarse n / 2^{K_seq n}` and
         `σ_lat n = σ_coarse n / 4^{K_seq n}`, with `m_lat n / a_seq n -> Δ_phys` and Symanzik `O(a^2)`.
       Then `c_sync := m_IR_star / Real.sqrt σ_IR_max > 0` AUTOMATICALLY inhabits
       `Rung5DOpenContinuumSyncCertificate` and forces `0 < c_sync * Real.sqrt σ_phys <= Δ_phys`! -/
noncomputable def rung5D_certificate_from_dyadic_rg_covariance
    (K_seq : ℕ → ℕ) (hK_top : Tendsto K_seq atTop atTop)
    (m_coarse σ_coarse : ℕ → ℝ)
    (m_IR_star σ_IR_min σ_IR_max σ_phys Δ_phys C_Sym : ℝ)
    (hm_IR : 0 < m_IR_star) (hσ_min : 0 < σ_IR_min) (hσ_max_ge : σ_IR_min ≤ σ_IR_max)
    (hσ_phys : 0 < σ_phys) (hCSym : 0 ≤ C_Sym)
    (hm_floor : ∀ n, m_IR_star ≤ m_coarse n)
    (hσ_bounds : ∀ n, σ_IR_min ≤ σ_coarse n ∧ σ_coarse n ≤ σ_IR_max)
    (Δ_rot : ℝ → ℕ → ℝ)
    (h_rot : ∀ r : ℝ, 0 < r → ∀ n,
      |Δ_rot r n| ≤ C_Sym * (Real.sqrt ((σ_coarse n / ((4 : ℝ) ^ (K_seq n))) / σ_phys)) ^ 2 / (r ^ 6))
    (h_mass_lim : Tendsto
      (fun n => (m_coarse n / ((2 : ℝ) ^ (K_seq n))) /
        Real.sqrt ((σ_coarse n / ((4 : ℝ) ^ (K_seq n))) / σ_phys)) atTop (nhds Δ_phys)) :
    Rung5DOpenContinuumSyncCertificate := by
  have hσ_max_pos : 0 < σ_IR_max := lt_of_lt_of_le hσ_min hσ_max_ge
  let σ_lat : ℕ → ℝ := fun n => σ_coarse n / ((4 : ℝ) ^ (K_seq n))
  let m_lat : ℕ → ℝ := fun n => m_coarse n / ((2 : ℝ) ^ (K_seq n))
  let a_seq : ℕ → ℝ := fun n => Real.sqrt (σ_lat n / σ_phys)
  let c_sync : ℝ := m_IR_star / Real.sqrt σ_IR_max
  have hc_pos : 0 < c_sync := div_pos hm_IR (Real.sqrt_pos.mpr hσ_max_pos)
  have hσ_coarse_pos : ∀ n, 0 < σ_coarse n := fun n => lt_of_lt_of_le hσ_min (hσ_bounds n).1
  have hσ_lat_pos : ∀ n, 0 < σ_lat n := fun n =>
    (dyadic_block_rg_mass_to_sqrt_string_tension_scale_invariance
      (m_coarse n) (σ_coarse n) (hσ_coarse_pos n) (K_seq n)).1
  -- Prove `a_seq n -> 0` via `0 <= a_seq n <= (sqrt(σ_IR_max / σ_phys)) * (1/2)^{K_seq n} -> 0`!
  have ha_zero : Tendsto a_seq atTop (nhds 0) := by
    have h_a_nn : ∀ n, 0 ≤ a_seq n := fun n => Real.sqrt_nonneg _
    have h_a_ub : ∀ n, a_seq n ≤ Real.sqrt (σ_IR_max / σ_phys) * ((1 / 2 : ℝ) ^ (K_seq n)) := by
      intro n
      dsimp [a_seq]
      rw [Real.sqrt_div (le_of_lt (hσ_lat_pos n))]
      have h_sq := (dyadic_block_rg_mass_to_sqrt_string_tension_scale_invariance
        (m_coarse n) (σ_coarse n) (hσ_coarse_pos n) (K_seq n)).2.1
      rw [h_sq, Real.sqrt_div (le_of_lt hσ_max_pos)]
      have h_sc_le : Real.sqrt (σ_coarse n) ≤ Real.sqrt σ_IR_max :=
        Real.sqrt_le_sqrt (hσ_bounds n).2
      have h12 : ((1 / 2 : ℝ) ^ (K_seq n)) = 1 / ((2 : ℝ) ^ (K_seq n)) := one_div_pow 2 (K_seq n)
      rw [h12]
      have hs_ph : 0 < Real.sqrt σ_phys := Real.sqrt_pos.mpr hσ_phys
      have h2k : 0 < (2 : ℝ) ^ (K_seq n) := by positivity
      calc (Real.sqrt (σ_coarse n) / ((2 : ℝ) ^ (K_seq n))) / Real.sqrt σ_phys
        _ = (Real.sqrt (σ_coarse n) / Real.sqrt σ_phys) * (1 / ((2 : ℝ) ^ (K_seq n))) := by ring
        _ ≤ (Real.sqrt σ_IR_max / Real.sqrt σ_phys) * (1 / ((2 : ℝ) ^ (K_seq n))) := by
          apply mul_le_mul_of_nonneg_right
          · exact div_le_div_of_nonneg_right h_sc_le (le_of_lt hs_ph)
          · positivity
    have h_geom : Tendsto (fun k : ℕ => (1 / 2 : ℝ) ^ k) atTop (nhds 0) :=
      tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
    have h_comp : Tendsto (fun n => Real.sqrt (σ_IR_max / σ_phys) * ((1 / 2 : ℝ) ^ (K_seq n))) atTop (nhds 0) := by
      simpa using (h_geom.comp hK_top).const_mul (Real.sqrt (σ_IR_max / σ_phys))
    exact squeeze_zero h_a_nn h_a_ub h_comp
  -- Prove `c_sync * sqrt(σ_lat n) <= m_lat n` via exact `(2^K)^2 = 4^K` scale cancellation!
  have h_sync : ∀ n, c_sync * Real.sqrt (σ_lat n) ≤ m_lat n := by
    intro n
    have h_inv := dyadic_block_rg_mass_to_sqrt_string_tension_scale_invariance
      (m_coarse n) (σ_coarse n) (hσ_coarse_pos n) (K_seq n)
    have h_s_pos : 0 < Real.sqrt (σ_lat n) := Real.sqrt_pos.mpr (hσ_lat_pos n)
    rw [← le_div_iff₀ h_s_pos]
    change (m_IR_star / Real.sqrt σ_IR_max) ≤
      (m_coarse n / ((2 : ℝ) ^ (K_seq n))) / Real.sqrt (σ_coarse n / ((4 : ℝ) ^ (K_seq n)))
    rw [h_inv.2.2]
    have h_sc_le : Real.sqrt (σ_coarse n) ≤ Real.sqrt σ_IR_max :=
      Real.sqrt_le_sqrt (hσ_bounds n).2
    have h_sc_pos : 0 < Real.sqrt (σ_coarse n) := Real.sqrt_pos.mpr (hσ_coarse_pos n)
    calc m_IR_star / Real.sqrt σ_IR_max
      _ ≤ m_IR_star / Real.sqrt (σ_coarse n) :=
        div_le_div_of_nonneg_left (le_of_lt hm_IR) h_sc_pos h_sc_le
      _ ≤ m_coarse n / Real.sqrt (σ_coarse n) :=
        div_le_div_of_nonneg_right (hm_floor n) (le_of_lt h_sc_pos)
  exact
    { c_sync := c_sync
      σ_phys := σ_phys
      Δ_phys := Δ_phys
      C_Sym := C_Sym
      hc := hc_pos
      hσ_phys := hσ_phys
      hCSym := hCSym
      a_seq := a_seq
      σ_lat := σ_lat
      m_lat := m_lat
      Δ_rot := Δ_rot
      hσ_lat := hσ_lat_pos
      ha_def := fun _ => rfl
      ha_zero := ha_zero
      h_rot_bound := h_rot
      h_sync := h_sync
      h_mass_lim := h_mass_lim }

end RGDimensionalScaleCancellationAndRung5DReduction

end RiemannBlueprint.PipelineStageL123UDCRGDimensionalScaleCancellationAndRung5DReduction
