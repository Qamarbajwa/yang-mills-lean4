import YangMillsBlueprint.Certificates.YM209_AlpogeDispersionUncertaintyAndHorizonCellCert

/-!
# YM210: Omnipresent Mexican-Hat Condensate, `Z^0`-Photon `2×2` Weinberg-Cayley Mixing &
#        Invisible-Width Tare, and Short-Lifetime Breit-Wigner & Chained Norm Decay
#        (`0` `sorry`, `0` Custom Axioms)

Author: Qamar Munawer
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false

open scoped BigOperators
open Filter Topology

/-- Iterated operator chain `T_{k-1} ∘ ⋯ ∘ T_0` on any normed space (`PipelineStageL151` bridge). -/
def ym210IterChain {E : Type*} [SeminormedAddCommGroup E] [NormedSpace ℝ E]
    (T : ℕ → E →L[ℝ] E) : ℕ → E → E
  | 0, x => x
  | k + 1, x => T k (ym210IterChain T k x)

/-- 1. MEXICAN-HAT OMNIPRESENT CONDENSATE & RADIAL HIGGS CURVATURE (`0` HYPOTHESES):
       For mass parameter `μ > 0` and quartic self-coupling `λ_h > 0`, `V(ρ) = -μ^2 * ρ^2 + λ_h * ρ^4`:
       (a) Completes the square identically to `λ_h * (ρ^2 - μ^2 / (2 * λ_h))^2 - μ^4 / (4 * λ_h)`;
       (b) The omnipresent condensate `v = √(μ^2 / (2 * λ_h)) > 0` achieves strictly lower energy
           `V(v) = -μ^4 / (4 * λ_h) < 0 = V(0)` than empty `ρ = 0` space;
       (c) Expanding `ρ = v + h` yields `V(v + h) - V(v) = 2 * μ^2 * h^2 + 4 * λ_h * v * h^3 + λ_h * h^4 ≥ 0`
           with strictly positive radial mass-squared curvature `2 * μ^2 > 0`. -/
theorem ym210_mexican_hat_omnipresent_condensate_and_radial_curvature :
    ∀ (μ lam_h : ℝ), 0 < μ → 0 < lam_h →
      let V : ℝ → ℝ := fun ρ => -μ ^ 2 * ρ ^ 2 + lam_h * ρ ^ 4
      let v : ℝ := Real.sqrt (μ ^ 2 / (2 * lam_h))
      (∀ ρ : ℝ, V ρ = lam_h * (ρ ^ 2 - μ ^ 2 / (2 * lam_h)) ^ 2 - μ ^ 4 / (4 * lam_h)) ∧
      0 < v ∧
      V v = -μ ^ 4 / (4 * lam_h) ∧
      V v < V 0 ∧
      0 < 2 * μ ^ 2 ∧
      (∀ h : ℝ,
        V (v + h) - V v = 2 * μ ^ 2 * h ^ 2 + 4 * lam_h * v * h ^ 3 + lam_h * h ^ 4 ∧
        0 ≤ V (v + h) - V v) := by
  intro μ lam_h hμ hlam V v
  have hlam_ne : lam_h ≠ 0 := ne_of_gt hlam
  have hv2_pos : 0 < μ ^ 2 / (2 * lam_h) := by positivity
  have hv_pos : 0 < v := Real.sqrt_pos.mpr hv2_pos
  have hv_sq : v ^ 2 = μ ^ 2 / (2 * lam_h) := Real.sq_sqrt (le_of_lt hv2_pos)
  have h_comp : ∀ ρ : ℝ, V ρ = lam_h * (ρ ^ 2 - μ ^ 2 / (2 * lam_h)) ^ 2 - μ ^ 4 / (4 * lam_h) := by
    intro ρ
    dsimp [V]
    field_simp [hlam_ne]; try ring
  have hVv : V v = -μ ^ 4 / (4 * lam_h) := by
    rw [h_comp v, hv_sq]
    ring
  have hV0 : V 0 = 0 := by dsimp [V]; ring
  have hVv_lt : V v < V 0 := by
    rw [hVv, hV0, neg_div]
    have h_pos : 0 < μ ^ 4 / (4 * lam_h) := by positivity
    linarith
  refine ⟨h_comp, hv_pos, hVv, hVv_lt, by positivity, ?_⟩
  intro h
  have h_mu_eq : μ ^ 2 = 2 * lam_h * v ^ 2 := by
    rw [hv_sq]; field_simp [hlam_ne]
  have h_diff_sq : V (v + h) - V v = lam_h * (h * (2 * v + h)) ^ 2 := by
    rw [h_comp (v + h), hVv, ← hv_sq]
    ring
  have h_expand : V (v + h) - V v = 2 * μ ^ 2 * h ^ 2 + 4 * lam_h * v * h ^ 3 + lam_h * h ^ 4 := by
    rw [h_diff_sq, h_mu_eq]
    ring
  exact ⟨h_expand, by rw [h_diff_sq]; positivity⟩

/-- 2. `Z^0`-PHOTON `2×2` WEINBERG-CAYLEY MIXING & INVISIBLE-WIDTH TARING (`0` HYPOTHESES):
       (a) For `g, g', v > 0`, the `2×2` neutral gauge squared-mass matrix `(v^2/4) [[g^2, -g*g'], [-g*g', g'^2]]`
           has zero determinant (massless photon), positive trace `m_Z^2 = v^2*(g^2+g'^2)/4 > m_W^2 = v^2*g^2/4 > 0`,
           exact photon null-mode `(g', g)`, exact `Z^0` eigenmode `(g, -g')`, and Alpoge-Chained-RH Cayley unit-circle
           parametrization `((1 - t^2)/(1 + t^2))^2 + (2*t/(1 + t^2))^2 = 1`;
       (b) Subtracting visible decay width `Γ_vis` from total `Z^0` width `Γ_tot` (`Seeing Negatively`) isolates
           the dark neutrino sector `N_ν = (Γ_tot - Γ_vis) / Γ_ν` (`= 3` on `(24952, 19963, 1663)`). -/
theorem ym210_z_boson_weinberg_cayley_mixing_and_invisible_width_tare :
    (∀ (g gp v : ℝ), 0 < g → 0 < gp → 0 < v →
      let m11 := v ^ 2 * g ^ 2 / 4
      let m12 := -(v ^ 2 * g * gp / 4)
      let m22 := v ^ 2 * gp ^ 2 / 4
      let mW_sq := v ^ 2 * g ^ 2 / 4
      let mZ_sq := v ^ 2 * (g ^ 2 + gp ^ 2) / 4
      m11 * m22 - m12 ^ 2 = 0 ∧
      m11 + m22 = mZ_sq ∧
      0 < mW_sq ∧
      mW_sq < mZ_sq ∧
      mW_sq / mZ_sq + (gp ^ 2 / (g ^ 2 + gp ^ 2)) = 1 ∧
      (m11 * gp + m12 * g = 0 ∧ m12 * gp + m22 * g = 0) ∧
      (m11 * g + m12 * (-gp) = mZ_sq * g ∧ m12 * g + m22 * (-gp) = mZ_sq * (-gp))) ∧
    (∀ t : ℝ, ((1 - t ^ 2) / (1 + t ^ 2)) ^ 2 + (2 * t / (1 + t ^ 2)) ^ 2 = 1) ∧
    (((24952 : ℝ) - 19963) / 1663 = 3) := by
  refine ⟨?_, ?_, by norm_num⟩
  · intro g gp v hg hgp hv m11 m12 m22 mW_sq mZ_sq
    have hggp_pos : 0 < g ^ 2 + gp ^ 2 := by positivity
    have hggp_ne : g ^ 2 + gp ^ 2 ≠ 0 := ne_of_gt hggp_pos
    have hv_ne : v ^ 2 ≠ 0 := ne_of_gt (by positivity)
    have h_det : m11 * m22 - m12 ^ 2 = 0 := by dsimp [m11, m12, m22]; ring
    have h_tr : m11 + m22 = mZ_sq := by dsimp [m11, m22, mZ_sq]; ring
    have hmW_pos : 0 < mW_sq := by dsimp [mW_sq]; positivity
    have hmW_lt : mW_sq < mZ_sq := by
      dsimp [mW_sq, mZ_sq]
      have h_extra : 0 < v ^ 2 * gp ^ 2 / 4 := by positivity
      linarith
    have h_wein : mW_sq / mZ_sq + (gp ^ 2 / (g ^ 2 + gp ^ 2)) = 1 := by
      dsimp [mW_sq, mZ_sq]
      field_simp [hggp_ne, hv_ne]; try ring
    refine ⟨h_det, h_tr, hmW_pos, hmW_lt, h_wein, ?_, ?_⟩
    · dsimp [m11, m12, m22]; constructor <;> ring
    · dsimp [m11, m12, m22, mZ_sq]; constructor <;> ring
  · intro t
    have h1t : 1 + t ^ 2 ≠ 0 := by positivity
    field_simp [h1t]; try ring

/-- 3. SHORT-LIFETIME BREIT-WIGNER BACKGROUND TARE & CHAINED OPERATOR NORM DECAY (`0` HYPOTHESES):
       (a) For lifetime `τ > 0` and width `Γ = 1 / τ > 0`, taring background `B(E)` from
           `I_obs(E) = B(E) + A_0 / ((E - M)^2 + (Γ/2)^2)` yields peak `S_tare(M) = 4 * A_0 * τ^2`
           and exact half-maximum `S_tare(M ± Γ/2) = S_tare(M) / 2` (`FWHM = Γ = 1 / τ`);
       (b) On any normed space `E`, a `k`-step operator chain with `‖T n‖ ≤ γ` (`0 ≤ γ < 1`) satisfies
           `‖ym210IterChain T k x‖ ≤ γ^k * ‖x‖` and decays to `0` as `k → ∞`. -/
theorem ym210_short_lifetime_breit_wigner_tare_and_normed_iter_decay :
    (∀ (A₀ M τ : ℝ) (B : ℝ → ℝ), 0 < A₀ → 0 < τ →
      let Γ := 1 / τ
      let I_obs : ℝ → ℝ := fun E => B E + A₀ / ((E - M) ^ 2 + (Γ / 2) ^ 2)
      let S_tare : ℝ → ℝ := fun E => I_obs E - B E
      S_tare M = 4 * A₀ * τ ^ 2 ∧
      S_tare (M + Γ / 2) = S_tare M / 2 ∧
      S_tare (M - Γ / 2) = S_tare M / 2) ∧
    (∀ {E : Type*} [SeminormedAddCommGroup E] [NormedSpace ℝ E]
      (T : ℕ → E →L[ℝ] E) (γ : ℝ) (x : E),
      0 ≤ γ → γ < 1 → (∀ n : ℕ, ‖T n‖ ≤ γ) →
      (∀ k : ℕ, ‖ym210IterChain T k x‖ ≤ γ ^ k * ‖x‖) ∧
      Tendsto (fun k : ℕ => ‖ym210IterChain T k x‖) atTop (nhds 0)) := by
  refine ⟨?_, ?_⟩
  · intro A₀ M τ B hA hτ Γ I_obs S_tare
    have hτ_ne : τ ≠ 0 := ne_of_gt hτ
    have hΓ_pos : 0 < Γ := by dsimp [Γ]; positivity
    have hΓ_ne : Γ ≠ 0 := ne_of_gt hΓ_pos
    have h_peak : S_tare M = 4 * A₀ * τ ^ 2 := by
      dsimp [S_tare, I_obs, Γ]
      field_simp [hτ_ne]; try ring
    have h_plus : S_tare (M + Γ / 2) = S_tare M / 2 := by
      rw [h_peak]
      dsimp [S_tare, I_obs, Γ]
      field_simp [hτ_ne]; try ring
    have h_minus : S_tare (M - Γ / 2) = S_tare M / 2 := by
      rw [h_peak]
      dsimp [S_tare, I_obs, Γ]
      field_simp [hτ_ne]; try ring
    exact ⟨h_peak, h_plus, h_minus⟩
  · intro E _ _ T γ x hγ0 hγ1 hT
    have h_bound : ∀ k : ℕ, ‖ym210IterChain T k x‖ ≤ γ ^ k * ‖x‖ := by
      intro k
      induction k with
      | zero => simp [ym210IterChain]
      | succ m ih =>
          dsimp [ym210IterChain]
          have h1 : ‖T m (ym210IterChain T m x)‖ ≤ ‖T m‖ * ‖ym210IterChain T m x‖ :=
            ContinuousLinearMap.le_opNorm (T m) _
          have h2 : ‖T m‖ * ‖ym210IterChain T m x‖ ≤ γ * (γ ^ m * ‖x‖) :=
            mul_le_mul (hT m) ih (norm_nonneg _) hγ0
          calc ‖T m (ym210IterChain T m x)‖
            _ ≤ γ * (γ ^ m * ‖x‖) := le_trans h1 h2
            _ = γ ^ (m + 1) * ‖x‖ := by rw [pow_succ']; ring
    refine ⟨h_bound, ?_⟩
    have h_pow0 : Tendsto (fun k : ℕ => γ ^ k * ‖x‖) atTop (nhds 0) := by
      simpa [ zero_mul ] using (tendsto_pow_atTop_nhds_zero_of_lt_one hγ0 hγ1).mul_const ‖x‖
    exact squeeze_zero (fun k => norm_nonneg _) h_bound h_pow0

end YangMillsBlueprint.Certificates
