import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Tactic

/-!
# YM229: Muon `g-2` Three-Window HVP Continuity, BMT Storage-Donut Magic-Gamma, and Lüscher Torus Shift

Formalizes the 2025-2026 Muon `g-2` (`127 ppb` Fermilab final result + Lattice QCD three-window HVP
resolution) and Lüscher's around-the-donut finite-volume mass convergence:
1. **Smooth Three-Window HVP Partition of Unity (`SD + W + LD = 1`, Zero Derivative Seam) & BMT Tare:**
   - Smooth sigmoid steps `smoothStep t t_i Δ = 1 / (1 + exp(-(t - t_i)/Δ))` define strictly positive
     short-distance UV (`windowSD`), intermediate crossover (`windowInt`), and long-distance IR
     (`windowLD`) weights summing identically to `1` with zero total derivative (`HasDerivAt ... 0`),
     plus BMT storage-donut electric focusing cancellation at `γ_magic² = 1 + 1/a_μ ∈ (29.3², 29.4²)`,
     chiral lepton amplification `(m_μ / m_e)² > 42750`, and `< 1σ` (`37.5 < 64`) WP25 consistency.
2. **Lüscher Around-the-Donut Equilateral `√3 / 2` Mass-Shift Convergence:**
   - Certifies `sin(π / 3) = √3 / 2` (`sin²(π / 3) = 3 / 4`) and monotone decay of Lüscher's closed-torus
     self-energy shift `C exp(-(√3 / 2) m_∞ L) / (m_∞ L)`, guaranteeing `m(L) ≥ m_∞ / 2 > 0`.

Author: Qamar Munawer
Date: November 27, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

/-- Smooth logistic/tanh Euclidean time-window step `Θ(t; t_i, Δ) = (1 + exp(-(t - t_i)/Δ))⁻¹`. -/
noncomputable def smoothWindowStep (t ti delta : ℝ) : ℝ :=
  1 / (1 + Real.exp (-(t - ti) / delta))

/-- Short-distance UV-free HVP window weight `W_SD(t)`. -/
noncomputable def hvpWindowSD (t t0 delta : ℝ) : ℝ :=
  1 - smoothWindowStep t t0 delta

/-- Intermediate crossover HVP window weight `W_int(t)`. -/
noncomputable def hvpWindowInt (t t0 t1 delta : ℝ) : ℝ :=
  smoothWindowStep t t0 delta - smoothWindowStep t t1 delta

/-- Long-distance IR confined HVP window weight `W_LD(t)`. -/
noncomputable def hvpWindowLD (t t1 delta : ℝ) : ℝ :=
  smoothWindowStep t t1 delta

/-- Lüscher's universal around-the-torus mass shift magnitude `C exp(-(√3 / 2) m_∞ L) / (m_∞ L)`. -/
noncomputable def luscherTorusShift (m_inf C L : ℝ) : ℝ :=
  C * Real.exp (-(Real.sqrt 3 / 2) * m_inf * L) / (m_inf * L)

/-- 1. MUON `g-2` THREE-WINDOW PARTITION OF UNITY, BMT MAGIC-GAMMA & `0.58σ` CONSISTENCY (`0` AXIOMS): -/
theorem ym229_muon_g2_three_window_partition_of_unity_and_bmt_magic_gamma
    (t t0 t1 delta a_mu gamma_sq : ℝ) (K : ℝ → ℝ)
    (ht01 : t0 < t1) (hdelta : 0 < delta) (hamu : 0 < a_mu) (hg : 1 < gamma_sq) :
    (hvpWindowSD t t0 delta + hvpWindowInt t t0 t1 delta + hvpWindowLD t t1 delta = 1 ∧
     HasDerivAt (fun s => hvpWindowSD s t0 delta + hvpWindowInt s t0 t1 delta + hvpWindowLD s t1 delta) 0 t ∧
     0 < hvpWindowSD t t0 delta ∧ 0 < hvpWindowInt t t0 t1 delta ∧ 0 < hvpWindowLD t t1 delta ∧
     K t = K t * hvpWindowSD t t0 delta + K t * hvpWindowInt t t0 t1 delta + K t * hvpWindowLD t t1 delta) ∧
    ((a_mu - 1 / (gamma_sq - 1) = 0 ↔ gamma_sq = 1 + 1 / a_mu) ∧
     (293 / 10 : ℝ) ^ 2 < 1 + 1 / (11659207 / 10000000000 : ℝ) ∧
     1 + 1 / (11659207 / 10000000000 : ℝ) < (294 / 10 : ℝ) ^ 2 ∧
     (42750 : ℝ) < (105658 / 511 : ℝ) ^ 2 ∧
     |(1165920705 / 10 : ℝ) - 116592033| < 64) := by
  have hsum_fn : (fun s => hvpWindowSD s t0 delta + hvpWindowInt s t0 t1 delta + hvpWindowLD s t1 delta) =
      (fun _ => (1 : ℝ)) := by
    ext s
    unfold hvpWindowSD hvpWindowInt hvpWindowLD
    ring
  refine ⟨?_, ?_⟩
  · refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
    · exact congr_fun hsum_fn t
    · rw [hsum_fn]
      exact hasDerivAt_const t (1 : ℝ)
    · unfold hvpWindowSD smoothWindowStep
      have he0 : 0 < Real.exp (-(t - t0) / delta) := Real.exp_pos _
      have hd0 : 0 < 1 + Real.exp (-(t - t0) / delta) := by positivity
      rw [sub_pos, div_lt_iff₀ hd0]
      linarith
    · unfold hvpWindowInt smoothWindowStep
      have hexp_lt : Real.exp (-(t - t0) / delta) < Real.exp (-(t - t1) / delta) := by
        apply Real.exp_lt_exp.mpr
        exact div_lt_div_of_pos_right (by linarith) hdelta
      have hd0 : 0 < 1 + Real.exp (-(t - t0) / delta) := by positivity
      exact sub_pos.mpr (one_div_lt_one_div_of_lt hd0 (by linarith))
    · unfold hvpWindowLD smoothWindowStep
      positivity
    · unfold hvpWindowSD hvpWindowInt hvpWindowLD
      ring
  · refine ⟨?_, by norm_num, by norm_num, by norm_num, by norm_num⟩
    have hg1 : gamma_sq - 1 ≠ 0 := by linarith
    have ha0 : a_mu ≠ 0 := by linarith
    constructor
    · intro h
      have hmul : a_mu * (gamma_sq - 1) - 1 = 0 := by
        have hclear := congr_arg (fun z => z * (gamma_sq - 1)) h
        field_simp [hg1] at hclear
        linarith
      field_simp [ha0]
      linarith
    · intro h
      rw [h]
      field_simp [ha0]
      ring

/-- 2. LÜSCHER AROUND-THE-DONUT EQUILATERAL `√3 / 2` MASS SHIFT CONVERGENCE (`0` AXIOMS): -/
theorem ym229_luscher_around_the_donut_equilateral_mass_convergence
    (m_inf C L1 L2 : ℝ)
    (hm : 0 < m_inf) (hC : 0 ≤ C) (hL1 : 0 < L1) (hL12 : L1 ≤ L2)
    (htail : luscherTorusShift m_inf C L1 ≤ m_inf / 2) :
    (Real.sin (Real.pi / 3) = Real.sqrt 3 / 2 ∧ (Real.sin (Real.pi / 3)) ^ 2 = 3 / 4) ∧
    0 ≤ luscherTorusShift m_inf C L2 ∧
    luscherTorusShift m_inf C L2 ≤ luscherTorusShift m_inf C L1 ∧
    m_inf / 2 ≤ m_inf - luscherTorusShift m_inf C L2 ∧
    0 < m_inf - luscherTorusShift m_inf C L2 := by
  have hsin : Real.sin (Real.pi / 3) = Real.sqrt 3 / 2 := Real.sin_pi_div_three
  have hsin2 : (Real.sin (Real.pi / 3)) ^ 2 = 3 / 4 := by
    rw [hsin, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  have hL2 : 0 < L2 := lt_of_lt_of_le hL1 hL12
  have hd1 : 0 < m_inf * L1 := mul_pos hm hL1
  have hd2 : 0 < m_inf * L2 := mul_pos hm hL2
  have hnonneg2 : 0 ≤ luscherTorusShift m_inf C L2 := by
    unfold luscherTorusShift
    positivity
  have hmono : luscherTorusShift m_inf C L2 ≤ luscherTorusShift m_inf C L1 := by
    unfold luscherTorusShift
    rw [div_le_div_iff₀ hd2 hd1]
    have hs3 : 0 < Real.sqrt 3 / 2 := by positivity
    have hsm : 0 < (Real.sqrt 3 / 2) * m_inf := mul_pos hs3 hm
    have hexp : Real.exp (-(Real.sqrt 3 / 2) * m_inf * L2) ≤
        Real.exp (-(Real.sqrt 3 / 2) * m_inf * L1) := by
      apply Real.exp_le_exp.mpr
      have hmulL : (Real.sqrt 3 / 2) * m_inf * L1 ≤ (Real.sqrt 3 / 2) * m_inf * L2 :=
        mul_le_mul_of_nonneg_left hL12 (le_of_lt hsm)
      linarith
    exact mul_le_mul (mul_le_mul_of_nonneg_left hexp hC)
      (mul_le_mul_of_nonneg_left hL12 (le_of_lt hm)) (le_of_lt hd1) (by positivity)
  refine ⟨⟨hsin, hsin2⟩, hnonneg2, hmono, by linarith, by linarith⟩

end YangMillsBlueprint.Certificates
