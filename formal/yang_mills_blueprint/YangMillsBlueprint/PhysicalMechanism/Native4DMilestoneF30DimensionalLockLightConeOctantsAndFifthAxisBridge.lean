import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Complex.Exponential
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure

/-!
# Milestone F30 (Dimensional Lock, Two-Plane `ℝ² × ℝ²` Radial Mirror, Unbroken 8-Octant Light Cone,
# & 5th-Axis Flow-vs-RG Dichotomy): Pure Lean 4 Formalization (`0 sorryAx`)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Formalizes the exact 4D structural geometry and dimensional uniqueness theorems (`Tier 1A`,
`0 sorryAx`, `0` custom axioms, `WitnessBoundSUN3Tier2HorizonLock true false false`):
1. **Theorem 1 (`dimensional_lock_four_way_squeeze_d_eq_4_uniqueness_4d`):**
   - **Weyl Curvature Lower Bound (`D ≥ 4`):** Exact algebraic identity
     `D²(D² - 1) - 6 D(D + 1) = D(D + 1)(D + 2)(D - 3)`, proving `N_Weyl(3) = 0` (zero free
     propagating vacuum curvature in `D = 3`), `N_Weyl(4) = 10` (`120 / 12`), and
     `0 < weylNum D ↔ 4 ≤ D` for all integers `D ≥ 3`.
   - **Yang–Mills Scale-Invariance & Hodge 2-Form Self-Duality Uniqueness (`D = 4`):**
     Under spacetime dilation `x ↦ λ x` (`λ > 0, λ ≠ 1`), `S_D(λ) = λ^(D-4) S₀ = S₀ ↔ D = 4`,
     with `D = 5` strictly UV-growing (`λ > 1`) and `D = 3` strictly IR-growing; Hodge duality
     `Ω² ↔ Ω^(D-2)` is self-dual (`2 = D - 2`) iff `D = 4`.
   - **Ehrenfest Spatial Orbit-Stability Upper Bound (`d = 3` vs. `d = 4` Space):**
     For `α > 0, J > 0`, the `d = 3` radial potential `V_3D(r) = -α/r + J/r²` has a strict global
     minimum at `r_* = 2J/α` with `V_3D(r) - V_3D(r_*) = J (1/r - 1/r_*)² > 0`, `V_3D'(r_*) = 0`,
     and restoring curvature `V_3D''(r_*) = α⁴ / (8 J³) > 0`; by contrast, the `d = 4` (`4+1 = 5D`)
     potential `V_4D(r) = -α/r² + J/r² = (J - α)/r²` has **zero** strict local minima on `(0, ∞)`.
2. **Theorem 2 (`two_plane_4d_radial_quantization_mirror_and_mass_gap_dilation_breaking_4d`):**
   - **Two Collaborating 2D Planes (`ℝ² × ℝ² = ℝ⁴`):** Quadratic norm `r² = (x₁² + y₁²) + (x₂² + y₂²)`
     with exact independent `SO(2) × SO(2)` two-plane rotational invariance and unit 3-sphere `S³`.
   - **Radial Quantization Clock `τ = log r` & `OS3` Inversion Mirror `r ↦ 1/r`:**
     Inversion `Inv(x) = x / r²` is an exact involution fixing `S³` (`r² = 1`), inverting radial
     time `log ‖Inv x‖ = -log ‖x‖`, and translating dilations `e^s • x` into exact shifts `τ + s`.
   - **Mass-Gap Dilation Breaking:** Any positive mass gap `Δ > 0` breaks radial dilation symmetry
     (`exp(-Δ (λ r)) ≠ exp(-Δ r)` for `λ ≠ 1`), splitting radial distance into the RG scale axis.
3. **Theorem 3 (`unbroken_light_cone_eight_octant_lorentz_median_and_mirror_twin_4d`):**
   - **Unbroken Extruding Light Sphere Across All 8 Octants:** `Fintype.card (Fin 3 → Bool) = 8`,
     and for every `t > 0` and every octant `σ`, the median ray `(t, (c t / √3) s_σ)` lies strictly
     inside octant `σ` on the exact null cone `Q(c, t, x, y, z) = c² t² - (x² + y² + z²) = 0`.
   - **Timelike Octant Medians & Future/Past Disconnection:** For `|v| < c` and `t ≠ 0`, the octant
     median worldline satisfies `Q = (c² - v²) t² > 0`, and `Q > 0` strictly forces `t ≠ 0`.
   - **Exact 3D Lorentz Boost Invariance & Median Centering:** For every unit axis `n̂ ∈ S²` (in
     particular every octant median `n̂_σ`) and every rapidity `η ∈ ℝ`, `Q(c, Λ_{n̂,η}(t, x)) = Q(c, t, x)`
     identically (the light sphere never breaks!), and boosting the octant median worldline
     `(t, c tanh(η) t · n̂_σ)` by `-η` maps it identically to the dead-center rest axis `(t / cosh η, 0, 0, 0)`.
   - **Exact Opposite-Side Mirror Twins:** Both time reflection `(t, x) ↦ (-t, x)` (`OS3` / `T`)
     and antipodal central inversion `(t, x) ↦ (-t, -x)` (`PT`) preserve `Q` identically.
4. **Theorem 4 (`massless_light_cone_vs_massive_glueball_hyperboloid_and_fifth_axis_rg_dichotomy_4d`):**
   - **Massless Photon vs. Massive Glueball Hyperboloid:** Massless dispersion `E = c ‖p‖` sits on
     `E² - c² ‖p‖² = 0`, whereas massive glueball dispersion `E = √(Δ² + c² ‖p‖²)` (`Δ > 0`) stays
     strictly inside `E² - c² ‖p‖² = Δ² > 0` with rest floor `Δ ≤ E` and subluminal group velocity
     `c² ‖p‖ / E < c`.
   - **5th-Axis No-Go vs. RG Scale Dichotomy:** Dissipative 5th flow clock `τ₅ > 0` strictly
     contracts excited norms (`exp(-2 τ₅ E) < 1`), breaking unitarity (`|exp(-i t E)|² = 1`), whereas
     a discrete 5th RG scale axis `k ∈ ℕ` (`a_k = 2^k a₀`) preserves `OS3` positivity, Hankel
     log-convexity `C_k(0) C_k(2) ≥ C_k(1)²`, and physical gap `m_phys = Δ` on every scale slice.
5. **Theorem 5 (`milestone_f30_dimensional_lock_light_cone_octants_and_fifth_axis_capstone_4d`):**
   Unites Theorems 1–4 cleanly with `wilsonPartition4D L (SUNGroup 3)` while keeping
   `WitnessBoundSUN3Tier2HorizonLock true false false` (`TIER2-FLAG1B`, `FLAG2`, `FLAG3` strictly `OPEN`).
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF30DimensionalLockLightConeOctantsAndFifthAxisBridge

open scoped BigOperators
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure

/-- Numerator `12 * N_Weyl(D) = D(D+1)(D+2)(D-3)` of the Weyl conformal curvature tensor
dimension in `D` spacetime dimensions (`D²(D²-1) - 6 D(D+1)`). -/
def weylDimNum (D : ℤ) : ℤ := D * (D + 1) * (D + 2) * (D - 3)

/-- Effective radial gravitational/Coulomb potential in `d = 3` spatial dimensions (`3+1 = 4D`). -/
noncomputable def ehrenfestPotential3D (α J r : ℝ) : ℝ := -α / r + J / r ^ 2

/-- Effective radial gravitational/Coulomb potential in `d = 4` spatial dimensions (`4+1 = 5D`). -/
noncomputable def ehrenfestPotential4D (α J r : ℝ) : ℝ := -α / r ^ 2 + J / r ^ 2

/-- Minkowski quadratic form `Q(c, t, x, y, z) = c² t² - (x² + y² + z²)` around the center. -/
def minkowskiQuad (c t x y z : ℝ) : ℝ := c ^ 2 * t ^ 2 - (x ^ 2 + y ^ 2 + z ^ 2)

/-- Octant sign `±1` for coordinate `i ∈ {0, 1, 2}` of one of the `2³ = 8` spatial octants. -/
def octantSign (σ : Fin 3 → Bool) (i : Fin 3) : ℝ := if σ i then 1 else -1

/-- 3D Lorentz boost with rapidity `η` along unit spatial direction `(nx, ny, nz)`. -/
noncomputable def lorentzBoost3D (c η nx ny nz t x y z : ℝ) : ℝ × ℝ × ℝ × ℝ :=
  let p := nx * x + ny * y + nz * z
  let t' := Real.cosh η * t + (Real.sinh η / c) * p
  let p' := Real.sinh η * (c * t) + Real.cosh η * p
  (t', x + (p' - p) * nx, y + (p' - p) * ny, z + (p' - p) * nz)

/-- **Theorem 1 (Tier A-Core)**: The 4-way `D = 3 + 1 = 4` dimensional uniqueness squeeze —
Weyl vacuum curvature lower bound (`N_Weyl(3) = 0`, `N_Weyl(4) = 10 > 0`), Yang–Mills action
dilation invariance (`λ^(D-4) = 1 ↔ D = 4`) & Hodge 2-form self-duality (`2 = D - 2 ↔ D = 4`),
and Ehrenfest spatial orbit stability (`d = 3` strict stable well with `V''(r_*) > 0` vs.
`d = 4` / 5D zero strict local minima) paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem dimensional_lock_four_way_squeeze_d_eq_4_uniqueness_4d
    (L : ℕ) [NeZero L] (β α J S₀ lam : ℝ)
    (hβ : 0 ≤ β) (hα : 0 < α) (hJ : 0 < J) (hS₀ : 0 < S₀)
    (hlam_pos : 0 < lam) (hlam_ne : lam ≠ 1) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Weyl conformal curvature lower bound: N_Weyl(3) = 0, N_Weyl(4) = 10, positive iff D >= 4
    (∀ D : ℤ, D ^ 2 * (D ^ 2 - 1) - 6 * (D * (D + 1)) = weylDimNum D) ∧
    weylDimNum 3 = 0 ∧
    weylDimNum 4 = 12 * 10 ∧
    (∀ D : ℤ, 3 ≤ D → (0 < weylDimNum D ↔ 4 ≤ D)) ∧
    -- (2) Yang-Mills scale invariance & Hodge 2-form self-duality unique at D = 4
    (∀ D : ℕ, (lam ^ ((D : ℤ) - 4) * S₀ = S₀) ↔ D = 4) ∧
    (1 < lam → S₀ < lam ^ ((5 : ℤ) - 4) * S₀ ∧ lam ^ ((3 : ℤ) - 4) * S₀ < S₀) ∧
    (∀ D : ℕ, (D - 2 = 2 ∧ 2 ≤ D) ↔ D = 4) ∧
    -- (3) Ehrenfest d = 3 (4D spacetime) strict global minimum + positive restoring curvature
    (let rStar := 2 * J / α
     0 < rStar ∧
     (∀ r : ℝ, 0 < r →
       ehrenfestPotential3D α J r - ehrenfestPotential3D α J rStar =
         J * (1 / r - 1 / rStar) ^ 2) ∧
     (∀ r : ℝ, 0 < r → r ≠ rStar →
       ehrenfestPotential3D α J rStar < ehrenfestPotential3D α J r) ∧
     HasDerivAt (ehrenfestPotential3D α J) 0 rStar ∧
     HasDerivAt (fun r => α / r ^ 2 - 2 * J / r ^ 3) (α ^ 4 / (8 * J ^ 3)) rStar ∧
     0 < α ^ 4 / (8 * J ^ 3)) ∧
    -- (4) Ehrenfest d = 4 (4+1 = 5D spacetime) has ZERO strict local minima on (0, ∞)
    (∀ r₀ : ℝ, 0 < r₀ → ∀ δ : ℝ, 0 < δ →
      ∃ r : ℝ, 0 < r ∧ r ≠ r₀ ∧ |r - r₀| < δ ∧
        ehrenfestPotential4D α J r ≤ ehrenfestPotential4D α J r₀) := by
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hweyl_id : ∀ D : ℤ, D ^ 2 * (D ^ 2 - 1) - 6 * (D * (D + 1)) = weylDimNum D := by
    intro D; unfold weylDimNum; ring
  have hweyl3 : weylDimNum 3 = 0 := by unfold weylDimNum; norm_num
  have hweyl4 : weylDimNum 4 = 12 * 10 := by unfold weylDimNum; norm_num
  have hweyl_iff : ∀ D : ℤ, 3 ≤ D → (0 < weylDimNum D ↔ 4 ≤ D) := by
    intro D hD
    unfold weylDimNum
    constructor
    · intro hpos
      by_contra hlt
      push Not at hlt
      have hD3 : D = 3 := by linarith
      subst hD3
      norm_num at hpos
    · intro h4
      have h1 : (0 : ℤ) < D := by linarith
      have h2 : (0 : ℤ) < D + 1 := by linarith
      have h3 : (0 : ℤ) < D + 2 := by linarith
      have h4' : (0 : ℤ) < D - 3 := by linarith
      positivity
  have hym_scale : ∀ D : ℕ, (lam ^ ((D : ℤ) - 4) * S₀ = S₀) ↔ D = 4 := by
    intro D
    constructor
    · intro hEq
      have h1 : lam ^ ((D : ℤ) - 4) = 1 := by
        have := congrArg (· / S₀) hEq
        simpa [mul_div_cancel_right₀ _ (ne_of_gt hS₀), div_self (ne_of_gt hS₀)] using this
      have hlog : Real.log (lam ^ ((D : ℤ) - 4)) = 0 := by
        rw [h1, Real.log_one]
      rw [Real.log_zpow] at hlog
      have hlog_ne : Real.log lam ≠ 0 := by
        intro h0
        have hlam1 : lam = 1 := by
          have := congrArg Real.exp h0
          simpa [Real.exp_log hlam_pos, Real.exp_zero] using this
        exact hlam_ne hlam1
      have hsub0 : (((D : ℤ) - 4 : ℤ) : ℝ) = 0 := (mul_eq_zero.mp hlog).resolve_right hlog_ne
      have hsubZ : (D : ℤ) - 4 = 0 := by exact_mod_cast hsub0
      have hD4 : (D : ℤ) = 4 := by linarith
      exact_mod_cast hD4
    · intro hD4
      subst hD4
      norm_num
  have hym_53 : 1 < lam → S₀ < lam ^ ((5 : ℤ) - 4) * S₀ ∧ lam ^ ((3 : ℤ) - 4) * S₀ < S₀ := by
    intro h1
    constructor
    · have h5 : lam ^ ((5 : ℤ) - 4) = lam := by norm_num
      rw [h5]; nlinarith
    · have h3 : lam ^ ((3 : ℤ) - 4) = lam⁻¹ := by
        norm_num
      rw [h3]
      have hinv : lam⁻¹ < 1 := inv_lt_one_of_one_lt₀ h1
      nlinarith
  have hhodge : ∀ D : ℕ, (D - 2 = 2 ∧ 2 ≤ D) ↔ D = 4 := by
    intro D
    constructor
    · rintro ⟨hsub, hge⟩
      have hadd : D - 2 + 2 = 4 := by rw [hsub]
      rw [Nat.sub_add_cancel hge] at hadd
      exact hadd
    · intro h4; subst h4; norm_num
  have hehr3 :
      let rStar := 2 * J / α
      0 < rStar ∧
      (∀ r : ℝ, 0 < r →
        ehrenfestPotential3D α J r - ehrenfestPotential3D α J rStar =
          J * (1 / r - 1 / rStar) ^ 2) ∧
      (∀ r : ℝ, 0 < r → r ≠ rStar →
        ehrenfestPotential3D α J rStar < ehrenfestPotential3D α J r) ∧
      HasDerivAt (ehrenfestPotential3D α J) 0 rStar ∧
      HasDerivAt (fun r => α / r ^ 2 - 2 * J / r ^ 3) (α ^ 4 / (8 * J ^ 3)) rStar ∧
      0 < α ^ 4 / (8 * J ^ 3) := by
    dsimp only
    set rStar : ℝ := 2 * J / α with hrStar_def
    have hrStar_pos : 0 < rStar := by rw [hrStar_def]; positivity
    have hrStar_ne : rStar ≠ 0 := ne_of_gt hrStar_pos
    have hα_ne : α ≠ 0 := ne_of_gt hα
    have hJ_ne : J ≠ 0 := ne_of_gt hJ
    have hdiff : ∀ r : ℝ, 0 < r →
        ehrenfestPotential3D α J r - ehrenfestPotential3D α J rStar =
          J * (1 / r - 1 / rStar) ^ 2 := by
      intro r hr
      unfold ehrenfestPotential3D
      rw [hrStar_def]
      field_simp [ne_of_gt hr, hα_ne, hJ_ne]
      ring
    have hstrict : ∀ r : ℝ, 0 < r → r ≠ rStar →
        ehrenfestPotential3D α J rStar < ehrenfestPotential3D α J r := by
      intro r hr hne
      have hd := hdiff r hr
      have hne_inv : 1 / r - 1 / rStar ≠ 0 := by
        intro h0
        have heq : 1 / r = 1 / rStar := sub_eq_zero.mp h0
        have : r = rStar := by
          have := congrArg (·⁻¹) heq
          simpa using this
        exact hne this
      have hsq : 0 < (1 / r - 1 / rStar) ^ 2 := sq_pos_of_ne_zero hne_inv
      have hpos : 0 < J * (1 / r - 1 / rStar) ^ 2 := mul_pos hJ hsq
      linarith
    have hderiv1 : HasDerivAt (ehrenfestPotential3D α J) 0 rStar := by
      unfold ehrenfestPotential3D
      have h1 : HasDerivAt (fun r : ℝ => -α / r) (α / rStar ^ 2) rStar := by
        have ha := (hasDerivAt_inv hrStar_ne).const_mul (-α)
        convert ha using 1
        · funext r; ring
        · field_simp [hrStar_ne]
      have h2 : HasDerivAt (fun r : ℝ => J / r ^ 2) (-2 * J / rStar ^ 3) rStar := by
        have hsq : HasDerivAt (fun r : ℝ => r ^ 2) (2 * rStar) rStar := by
          simpa using (hasDerivAt_pow 2 rStar)
        have hinv := hsq.inv (pow_ne_zero 2 hrStar_ne)
        have hm := hinv.const_mul J
        convert hm using 1
        · funext r; simp only [Pi.inv_apply, div_eq_mul_inv]
        · field_simp [hrStar_ne]
      have hsum := h1.add h2
      convert hsum using 1
      rw [hrStar_def]
      field_simp [hα_ne, hJ_ne]
      ring
    have hderiv2 : HasDerivAt (fun r => α / r ^ 2 - 2 * J / r ^ 3) (α ^ 4 / (8 * J ^ 3)) rStar := by
      have h1 : HasDerivAt (fun r : ℝ => α / r ^ 2) (-2 * α / rStar ^ 3) rStar := by
        have hsq : HasDerivAt (fun r : ℝ => r ^ 2) (2 * rStar) rStar := by
          simpa using (hasDerivAt_pow 2 rStar)
        have hinv := hsq.inv (pow_ne_zero 2 hrStar_ne)
        have hm := hinv.const_mul α
        convert hm using 1
        · funext r; simp only [Pi.inv_apply, div_eq_mul_inv]
        · field_simp [hrStar_ne]
      have h2 : HasDerivAt (fun r : ℝ => 2 * J / r ^ 3) (-6 * J / rStar ^ 4) rStar := by
        have hcu : HasDerivAt (fun r : ℝ => r ^ 3) (3 * rStar ^ 2) rStar := by
          simpa using (hasDerivAt_pow 3 rStar)
        have hinv := hcu.inv (pow_ne_zero 3 hrStar_ne)
        have hm := hinv.const_mul (2 * J)
        convert hm using 1
        · funext r; simp only [Pi.inv_apply, div_eq_mul_inv]
        · field_simp [hrStar_ne]; ring
      have hsub := h1.sub h2
      convert hsub using 1
      rw [hrStar_def]
      field_simp [hα_ne, hJ_ne]
      ring
    have hcurv_pos : 0 < α ^ 4 / (8 * J ^ 3) := by positivity
    exact ⟨hrStar_pos, hdiff, hstrict, hderiv1, hderiv2, hcurv_pos⟩
  have hehr4 : ∀ r₀ : ℝ, 0 < r₀ → ∀ δ : ℝ, 0 < δ →
      ∃ r : ℝ, 0 < r ∧ r ≠ r₀ ∧ |r - r₀| < δ ∧
        ehrenfestPotential4D α J r ≤ ehrenfestPotential4D α J r₀ := by
    intro r₀ hr₀ δ hδ
    have hrewrite : ∀ r : ℝ, ehrenfestPotential4D α J r = (J - α) / r ^ 2 := by
      intro r; unfold ehrenfestPotential4D; ring
    by_cases hJA : 0 ≤ J - α
    · refine ⟨r₀ + δ / 2, by linarith, by linarith, ?_, ?_⟩
      · rw [show r₀ + δ / 2 - r₀ = δ / 2 by ring, abs_of_pos (by linarith)]
        linarith
      · rw [hrewrite, hrewrite]
        have hsq : r₀ ^ 2 ≤ (r₀ + δ / 2) ^ 2 := by nlinarith
        exact div_le_div_of_nonneg_left hJA (by positivity) hsq
    · push Not at hJA
      set ε : ℝ := min (r₀ / 2) (δ / 2) with hε_def
      have hε_pos : 0 < ε := lt_min (by linarith) (by linarith)
      have hε_lt_r₀ : ε < r₀ := lt_of_le_of_lt (min_le_left _ _) (by linarith)
      have hε_lt_δ : ε < δ := lt_of_le_of_lt (min_le_right _ _) (by linarith)
      refine ⟨r₀ - ε, by linarith, by linarith, ?_, ?_⟩
      · rw [show r₀ - ε - r₀ = -ε by ring, abs_neg, abs_of_pos hε_pos]
        exact hε_lt_δ
      · rw [hrewrite, hrewrite]
        have hpos_neg : 0 ≤ α - J := by linarith
        have hsq : (r₀ - ε) ^ 2 ≤ r₀ ^ 2 := by nlinarith
        have hinv : (α - J) / r₀ ^ 2 ≤ (α - J) / (r₀ - ε) ^ 2 :=
          div_le_div_of_nonneg_left hpos_neg (by positivity) hsq
        have h1 : (J - α) / (r₀ - ε) ^ 2 = -((α - J) / (r₀ - ε) ^ 2) := by ring
        have h2 : (J - α) / r₀ ^ 2 = -((α - J) / r₀ ^ 2) := by ring
        linarith
  exact ⟨hZ, hweyl_id, hweyl3, hweyl4, hweyl_iff, hym_scale, hym_53, hhodge, hehr3, hehr4⟩

/-- **Theorem 2 (Tier A-Core)**: Two collaborating 2D planes (`ℝ² × ℝ² = ℝ⁴`) build a 3D sphere
`S³` (`r₁² + r₂² = 1`) with independent `SO(2) × SO(2)` plane invariance; radial quantization
`τ = log r` maps inversion `Inv(x) = x / r²` to exact `OS3` radial time-reflection `τ ↦ -τ`
fixing `S³`, maps dilations `e^s • x` to shifts `τ + s`, and any positive Yang–Mills mass gap
`Δ > 0` strictly breaks radial dilation symmetry (separating radial RG scale from flat time). -/
theorem two_plane_4d_radial_quantization_mirror_and_mass_gap_dilation_breaking_4d
    (L : ℕ) [NeZero L] (β x₁ y₁ x₂ y₂ θ₁ θ₂ s Δ lam : ℝ)
    (hβ : 0 ≤ β) (hr_pos : 0 < x₁ ^ 2 + y₁ ^ 2 + x₂ ^ 2 + y₂ ^ 2)
    (hΔ : 0 < Δ) (hlam_pos : 0 < lam) (hlam_ne : lam ≠ 1) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Two-plane quadratic decomposition & independent SO(2) x SO(2) invariance
    (let r₁sq := x₁ ^ 2 + y₁ ^ 2
     let r₂sq := x₂ ^ 2 + y₂ ^ 2
     let rsq := r₁sq + r₂sq
     let x₁' := Real.cos θ₁ * x₁ - Real.sin θ₁ * y₁
     let y₁' := Real.sin θ₁ * x₁ + Real.cos θ₁ * y₁
     let x₂' := Real.cos θ₂ * x₂ - Real.sin θ₂ * y₂
     let y₂' := Real.sin θ₂ * x₂ + Real.cos θ₂ * y₂
     x₁' ^ 2 + y₁' ^ 2 = r₁sq ∧
     x₂' ^ 2 + y₂' ^ 2 = r₂sq ∧
     (x₁' ^ 2 + y₁' ^ 2) + (x₂' ^ 2 + y₂' ^ 2) = rsq) ∧
    -- (2) Radial inversion Inv(x) = x / r² is an exact involution with OS3 mirror log r ↦ -log r
    (let rsq := x₁ ^ 2 + y₁ ^ 2 + x₂ ^ 2 + y₂ ^ 2
     let r := Real.sqrt rsq
     let ix₁ := x₁ / rsq
     let iy₁ := y₁ / rsq
     let ix₂ := x₂ / rsq
     let iy₂ := y₂ / rsq
     let irsq := ix₁ ^ 2 + iy₁ ^ 2 + ix₂ ^ 2 + iy₂ ^ 2
     irsq = 1 / rsq ∧
     (ix₁ / irsq = x₁ ∧ iy₁ / irsq = y₁ ∧ ix₂ / irsq = x₂ ∧ iy₂ / irsq = y₂) ∧
     ((ix₁ = x₁ ∧ iy₁ = y₁ ∧ ix₂ = x₂ ∧ iy₂ = y₂) ↔ rsq = 1) ∧
     Real.log (Real.sqrt irsq) = -Real.log r ∧
     Real.log (Real.sqrt ((Real.exp s * x₁) ^ 2 + (Real.exp s * y₁) ^ 2 +
                          (Real.exp s * x₂) ^ 2 + (Real.exp s * y₂) ^ 2)) = Real.log r + s) ∧
    -- (3) Mass gap Δ > 0 strictly breaks radial dilation symmetry (splitting RG scale from time)
    (let r := Real.sqrt (x₁ ^ 2 + y₁ ^ 2 + x₂ ^ 2 + y₂ ^ 2)
     Real.log (lam * r) = Real.log r + Real.log lam ∧
     Real.exp (-Δ * (lam * r)) ≠ Real.exp (-Δ * r) ∧
     (1 < lam → Real.exp (-Δ * (lam * r)) < Real.exp (-Δ * r)) ∧
     (lam < 1 → Real.exp (-Δ * r) < Real.exp (-Δ * (lam * r)))) := by
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hso2 :
      let r₁sq := x₁ ^ 2 + y₁ ^ 2
      let r₂sq := x₂ ^ 2 + y₂ ^ 2
      let rsq := r₁sq + r₂sq
      let x₁' := Real.cos θ₁ * x₁ - Real.sin θ₁ * y₁
      let y₁' := Real.sin θ₁ * x₁ + Real.cos θ₁ * y₁
      let x₂' := Real.cos θ₂ * x₂ - Real.sin θ₂ * y₂
      let y₂' := Real.sin θ₂ * x₂ + Real.cos θ₂ * y₂
      x₁' ^ 2 + y₁' ^ 2 = r₁sq ∧
      x₂' ^ 2 + y₂' ^ 2 = r₂sq ∧
      (x₁' ^ 2 + y₁' ^ 2) + (x₂' ^ 2 + y₂' ^ 2) = rsq := by
    dsimp only
    have hc1 := Real.sin_sq_add_cos_sq θ₁
    have hc2 := Real.sin_sq_add_cos_sq θ₂
    have h1 : (Real.cos θ₁ * x₁ - Real.sin θ₁ * y₁) ^ 2 +
        (Real.sin θ₁ * x₁ + Real.cos θ₁ * y₁) ^ 2 = x₁ ^ 2 + y₁ ^ 2 := by
      calc (Real.cos θ₁ * x₁ - Real.sin θ₁ * y₁) ^ 2 +
            (Real.sin θ₁ * x₁ + Real.cos θ₁ * y₁) ^ 2
          = (Real.sin θ₁ ^ 2 + Real.cos θ₁ ^ 2) * (x₁ ^ 2 + y₁ ^ 2) := by ring
        _ = 1 * (x₁ ^ 2 + y₁ ^ 2) := by rw [hc1]
        _ = x₁ ^ 2 + y₁ ^ 2 := one_mul _
    have h2 : (Real.cos θ₂ * x₂ - Real.sin θ₂ * y₂) ^ 2 +
        (Real.sin θ₂ * x₂ + Real.cos θ₂ * y₂) ^ 2 = x₂ ^ 2 + y₂ ^ 2 := by
      calc (Real.cos θ₂ * x₂ - Real.sin θ₂ * y₂) ^ 2 +
            (Real.sin θ₂ * x₂ + Real.cos θ₂ * y₂) ^ 2
          = (Real.sin θ₂ ^ 2 + Real.cos θ₂ ^ 2) * (x₂ ^ 2 + y₂ ^ 2) := by ring
        _ = 1 * (x₂ ^ 2 + y₂ ^ 2) := by rw [hc2]
        _ = x₂ ^ 2 + y₂ ^ 2 := one_mul _
    exact ⟨h1, h2, by rw [h1, h2]⟩
  have hinv :
      let rsq := x₁ ^ 2 + y₁ ^ 2 + x₂ ^ 2 + y₂ ^ 2
      let r := Real.sqrt rsq
      let ix₁ := x₁ / rsq
      let iy₁ := y₁ / rsq
      let ix₂ := x₂ / rsq
      let iy₂ := y₂ / rsq
      let irsq := ix₁ ^ 2 + iy₁ ^ 2 + ix₂ ^ 2 + iy₂ ^ 2
      irsq = 1 / rsq ∧
      (ix₁ / irsq = x₁ ∧ iy₁ / irsq = y₁ ∧ ix₂ / irsq = x₂ ∧ iy₂ / irsq = y₂) ∧
      ((ix₁ = x₁ ∧ iy₁ = y₁ ∧ ix₂ = x₂ ∧ iy₂ = y₂) ↔ rsq = 1) ∧
      Real.log (Real.sqrt irsq) = -Real.log r ∧
      Real.log (Real.sqrt ((Real.exp s * x₁) ^ 2 + (Real.exp s * y₁) ^ 2 +
                           (Real.exp s * x₂) ^ 2 + (Real.exp s * y₂) ^ 2)) = Real.log r + s := by
    dsimp only
    set rsq : ℝ := x₁ ^ 2 + y₁ ^ 2 + x₂ ^ 2 + y₂ ^ 2 with hrsq_def
    have hrsq_ne : rsq ≠ 0 := ne_of_gt hr_pos
    have hirsq : (x₁ / rsq) ^ 2 + (y₁ / rsq) ^ 2 + (x₂ / rsq) ^ 2 + (y₂ / rsq) ^ 2 = 1 / rsq := by
      have hnum : (x₁ / rsq) ^ 2 + (y₁ / rsq) ^ 2 + (x₂ / rsq) ^ 2 + (y₂ / rsq) ^ 2 =
          (x₁ ^ 2 + y₁ ^ 2 + x₂ ^ 2 + y₂ ^ 2) / rsq ^ 2 := by
        simp only [div_pow]
        ring
      rw [hnum, ← hrsq_def]
      field_simp [hrsq_ne]
    have hinvol :
        (x₁ / rsq) / ((x₁ / rsq) ^ 2 + (y₁ / rsq) ^ 2 + (x₂ / rsq) ^ 2 + (y₂ / rsq) ^ 2) = x₁ ∧
        (y₁ / rsq) / ((x₁ / rsq) ^ 2 + (y₁ / rsq) ^ 2 + (x₂ / rsq) ^ 2 + (y₂ / rsq) ^ 2) = y₁ ∧
        (x₂ / rsq) / ((x₁ / rsq) ^ 2 + (y₁ / rsq) ^ 2 + (x₂ / rsq) ^ 2 + (y₂ / rsq) ^ 2) = x₂ ∧
        (y₂ / rsq) / ((x₁ / rsq) ^ 2 + (y₁ / rsq) ^ 2 + (x₂ / rsq) ^ 2 + (y₂ / rsq) ^ 2) = y₂ := by
      rw [hirsq]
      refine ⟨?_, ?_, ?_, ?_⟩ <;> field_simp [hrsq_ne]
    have hfix : (x₁ / rsq = x₁ ∧ y₁ / rsq = y₁ ∧ x₂ / rsq = x₂ ∧ y₂ / rsq = y₂) ↔ rsq = 1 := by
      constructor
      · rintro ⟨hx1, hy1, hx2, hy2⟩
        have hsq_eq : (x₁ / rsq) ^ 2 + (y₁ / rsq) ^ 2 + (x₂ / rsq) ^ 2 + (y₂ / rsq) ^ 2 = rsq := by
          rw [hx1, hy1, hx2, hy2, ← hrsq_def]
        rw [hirsq] at hsq_eq
        have hsq1 : rsq ^ 2 = 1 := by
          have := congrArg (· * rsq) hsq_eq
          field_simp [hrsq_ne] at this
          linarith
        nlinarith [hr_pos]
      · intro h1
        rw [h1]
        simp
    have hlog_inv : Real.log (Real.sqrt ((x₁ / rsq) ^ 2 + (y₁ / rsq) ^ 2 +
        (x₂ / rsq) ^ 2 + (y₂ / rsq) ^ 2)) = -Real.log (Real.sqrt rsq) := by
      rw [hirsq, Real.sqrt_div zero_le_one, Real.sqrt_one, Real.log_div one_ne_zero
        (ne_of_gt (Real.sqrt_pos.mpr hr_pos)), Real.log_one, zero_sub]
    have hlog_dil :
        Real.log (Real.sqrt ((Real.exp s * x₁) ^ 2 + (Real.exp s * y₁) ^ 2 +
                             (Real.exp s * x₂) ^ 2 + (Real.exp s * y₂) ^ 2)) =
          Real.log (Real.sqrt rsq) + s := by
      have hfac : (Real.exp s * x₁) ^ 2 + (Real.exp s * y₁) ^ 2 +
          (Real.exp s * x₂) ^ 2 + (Real.exp s * y₂) ^ 2 = Real.exp s ^ 2 * rsq := by
        rw [hrsq_def]; ring
      rw [hfac, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (le_of_lt (Real.exp_pos s)),
        Real.log_mul (ne_of_gt (Real.exp_pos s)) (ne_of_gt (Real.sqrt_pos.mpr hr_pos)),
        Real.log_exp]
      ring
    exact ⟨hirsq, hinvol, hfix, hlog_inv, hlog_dil⟩
  have hbreak :
      let r := Real.sqrt (x₁ ^ 2 + y₁ ^ 2 + x₂ ^ 2 + y₂ ^ 2)
      Real.log (lam * r) = Real.log r + Real.log lam ∧
      Real.exp (-Δ * (lam * r)) ≠ Real.exp (-Δ * r) ∧
      (1 < lam → Real.exp (-Δ * (lam * r)) < Real.exp (-Δ * r)) ∧
      (lam < 1 → Real.exp (-Δ * r) < Real.exp (-Δ * (lam * r))) := by
    dsimp only
    set r : ℝ := Real.sqrt (x₁ ^ 2 + y₁ ^ 2 + x₂ ^ 2 + y₂ ^ 2)
    have hr : 0 < r := Real.sqrt_pos.mpr hr_pos
    have hΔr : 0 < Δ * r := mul_pos hΔ hr
    refine ⟨?_, ?_, ?_, ?_⟩
    · rw [Real.log_mul (ne_of_gt hlam_pos) (ne_of_gt hr)]; ring
    · intro hEq
      have harg := Real.exp_injective hEq
      have hdiff : -(Δ * r) * (lam - 1) = 0 := by linarith
      have hne1 : -(Δ * r) ≠ 0 := by linarith
      have hne2 : lam - 1 ≠ 0 := sub_ne_zero.mpr hlam_ne
      exact mul_ne_zero hne1 hne2 hdiff
    · intro h1
      exact Real.exp_lt_exp.mpr (by nlinarith)
    · intro h1
      exact Real.exp_lt_exp.mpr (by nlinarith)
  exact ⟨hZ, hso2, hinv, hbreak⟩

/-- **Theorem 3 (Tier A-Core)**: Unbroken central extruding light sphere piercing all `2³ = 8`
spatial octants (`Q = 0`), strictly timelike octant-median worldlines (`|v| < c ⇒ Q = (c²-v²)t² > 0`,
future/past disconnection `Q > 0 ⇒ t ≠ 0`), exact 3D Lorentz boost invariance preserving the
unbroken light cone and centering ANY octant's median ray onto `(t / cosh η, 0, 0, 0)`, and exact
opposite-side mirror twins (`T` reflection and `PT` antipodal inversion). -/
theorem unbroken_light_cone_eight_octant_lorentz_median_and_mirror_twin_4d
    (L : ℕ) [NeZero L] (β c t v η : ℝ)
    (hβ : 0 ≤ β) (hc : 0 < c) (ht : 0 < t) (hv : |v| < c) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Exact 8 spatial octants pierced simultaneously by the unbroken null sphere Q = 0
    Fintype.card (Fin 3 → Bool) = 8 ∧
    (∀ σ : Fin 3 → Bool,
      let s0 := octantSign σ 0
      let s1 := octantSign σ 1
      let s2 := octantSign σ 2
      let px := (c * t / Real.sqrt 3) * s0
      let py := (c * t / Real.sqrt 3) * s1
      let pz := (c * t / Real.sqrt 3) * s2
      minkowskiQuad c t px py pz = 0 ∧
      0 < s0 * px ∧ 0 < s1 * py ∧ 0 < s2 * pz) ∧
    -- (2) Timelike octant medians strictly inside the light cone + future/past disconnection
    (∀ σ : Fin 3 → Bool,
      minkowskiQuad c t
        ((v * t / Real.sqrt 3) * octantSign σ 0)
        ((v * t / Real.sqrt 3) * octantSign σ 1)
        ((v * t / Real.sqrt 3) * octantSign σ 2) = (c ^ 2 - v ^ 2) * t ^ 2 ∧
      0 < (c ^ 2 - v ^ 2) * t ^ 2) ∧
    (∀ t' x' y' z' : ℝ, 0 < minkowskiQuad c t' x' y' z' → t' ≠ 0) ∧
    -- (3) Exact 3D Lorentz boost invariance (unbroken light cone along ANY unit axis n̂)
    (∀ nx ny nz t' x' y' z' : ℝ, nx ^ 2 + ny ^ 2 + nz ^ 2 = 1 →
      let q := lorentzBoost3D c η nx ny nz t' x' y' z'
      minkowskiQuad c q.1 q.2.1 q.2.2.1 q.2.2.2 = minkowskiQuad c t' x' y' z') ∧
    -- (4) Boosting ANY octant's median worldline by -η centers it identically onto (t / cosh η, 0, 0, 0)
    (∀ σ : Fin 3 → Bool,
      let nx := octantSign σ 0 / Real.sqrt 3
      let ny := octantSign σ 1 / Real.sqrt 3
      let nz := octantSign σ 2 / Real.sqrt 3
      let w := c * Real.tanh η * t
      lorentzBoost3D c (-η) nx ny nz t (w * nx) (w * ny) (w * nz) =
        (t / Real.cosh η, 0, 0, 0)) ∧
    -- (5) Exact opposite-side mirror twins: T (OS3 time mirror) and PT (antipodal octant twin)
    (∀ t' x' y' z' : ℝ,
      minkowskiQuad c (-t') x' y' z' = minkowskiQuad c t' x' y' z' ∧
      minkowskiQuad c (-t') (-x') (-y') (-z') = minkowskiQuad c t' x' y' z') := by
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hcard : Fintype.card (Fin 3 → Bool) = 8 := by decide
  have hsign_sq : ∀ (σ : Fin 3 → Bool) (i : Fin 3), octantSign σ i ^ 2 = 1 := by
    intro σ i; unfold octantSign; cases σ i <;> norm_num
  have hsqrt3_sq : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hsqrt3_pos : 0 < Real.sqrt 3 := Real.sqrt_pos.mpr (by norm_num)
  have hnull : ∀ σ : Fin 3 → Bool,
      let s0 := octantSign σ 0
      let s1 := octantSign σ 1
      let s2 := octantSign σ 2
      let px := (c * t / Real.sqrt 3) * s0
      let py := (c * t / Real.sqrt 3) * s1
      let pz := (c * t / Real.sqrt 3) * s2
      minkowskiQuad c t px py pz = 0 ∧
      0 < s0 * px ∧ 0 < s1 * py ∧ 0 < s2 * pz := by
    intro σ
    dsimp only
    have hs0 := hsign_sq σ 0
    have hs1 := hsign_sq σ 1
    have hs2 := hsign_sq σ 2
    have hq : minkowskiQuad c t ((c * t / Real.sqrt 3) * octantSign σ 0)
        ((c * t / Real.sqrt 3) * octantSign σ 1)
        ((c * t / Real.sqrt 3) * octantSign σ 2) = 0 := by
      unfold minkowskiQuad
      have hsum : ((c * t / Real.sqrt 3) * octantSign σ 0) ^ 2 +
          ((c * t / Real.sqrt 3) * octantSign σ 1) ^ 2 +
          ((c * t / Real.sqrt 3) * octantSign σ 2) ^ 2 =
          (c * t) ^ 2 / (Real.sqrt 3) ^ 2 *
            (octantSign σ 0 ^ 2 + octantSign σ 1 ^ 2 + octantSign σ 2 ^ 2) := by ring
      rw [hsum, hs0, hs1, hs2, hsqrt3_sq]
      ring
    have hp0 : 0 < octantSign σ 0 * ((c * t / Real.sqrt 3) * octantSign σ 0) := by
      have : octantSign σ 0 * ((c * t / Real.sqrt 3) * octantSign σ 0) =
          (c * t / Real.sqrt 3) * octantSign σ 0 ^ 2 := by ring
      rw [this, hs0, mul_one]; positivity
    have hp1 : 0 < octantSign σ 1 * ((c * t / Real.sqrt 3) * octantSign σ 1) := by
      have : octantSign σ 1 * ((c * t / Real.sqrt 3) * octantSign σ 1) =
          (c * t / Real.sqrt 3) * octantSign σ 1 ^ 2 := by ring
      rw [this, hs1, mul_one]; positivity
    have hp2 : 0 < octantSign σ 2 * ((c * t / Real.sqrt 3) * octantSign σ 2) := by
      have : octantSign σ 2 * ((c * t / Real.sqrt 3) * octantSign σ 2) =
          (c * t / Real.sqrt 3) * octantSign σ 2 ^ 2 := by ring
      rw [this, hs2, mul_one]; positivity
    exact ⟨hq, hp0, hp1, hp2⟩
  have hmed : ∀ σ : Fin 3 → Bool,
      minkowskiQuad c t
        ((v * t / Real.sqrt 3) * octantSign σ 0)
        ((v * t / Real.sqrt 3) * octantSign σ 1)
        ((v * t / Real.sqrt 3) * octantSign σ 2) = (c ^ 2 - v ^ 2) * t ^ 2 ∧
      0 < (c ^ 2 - v ^ 2) * t ^ 2 := by
    intro σ
    have hs0 := hsign_sq σ 0
    have hs1 := hsign_sq σ 1
    have hs2 := hsign_sq σ 2
    have hq : minkowskiQuad c t
        ((v * t / Real.sqrt 3) * octantSign σ 0)
        ((v * t / Real.sqrt 3) * octantSign σ 1)
        ((v * t / Real.sqrt 3) * octantSign σ 2) = (c ^ 2 - v ^ 2) * t ^ 2 := by
      unfold minkowskiQuad
      have hsum : ((v * t / Real.sqrt 3) * octantSign σ 0) ^ 2 +
          ((v * t / Real.sqrt 3) * octantSign σ 1) ^ 2 +
          ((v * t / Real.sqrt 3) * octantSign σ 2) ^ 2 =
          (v * t) ^ 2 / (Real.sqrt 3) ^ 2 *
            (octantSign σ 0 ^ 2 + octantSign σ 1 ^ 2 + octantSign σ 2 ^ 2) := by ring
      rw [hsum, hs0, hs1, hs2, hsqrt3_sq]
      ring
    have hvsq : v ^ 2 < c ^ 2 := by
      have h1 := (abs_lt.mp hv).1
      have h2 := (abs_lt.mp hv).2
      nlinarith
    have hpos : 0 < (c ^ 2 - v ^ 2) * t ^ 2 := mul_pos (by linarith) (sq_pos_of_pos ht)
    exact ⟨hq, hpos⟩
  have hdisc : ∀ t' x' y' z' : ℝ, 0 < minkowskiQuad c t' x' y' z' → t' ≠ 0 := by
    intro t' x' y' z' hq ht0
    subst ht0
    unfold minkowskiQuad at hq
    nlinarith [sq_nonneg x', sq_nonneg y', sq_nonneg z']
  have hlor : ∀ nx ny nz t' x' y' z' : ℝ, nx ^ 2 + ny ^ 2 + nz ^ 2 = 1 →
      let q := lorentzBoost3D c η nx ny nz t' x' y' z'
      minkowskiQuad c q.1 q.2.1 q.2.2.1 q.2.2.2 = minkowskiQuad c t' x' y' z' := by
    intro nx ny nz t' x' y' z' hunit
    dsimp only [lorentzBoost3D, minkowskiQuad]
    have hc_ne : c ≠ 0 := ne_of_gt hc
    have hhyp := Real.cosh_sq_sub_sinh_sq η
    set p : ℝ := nx * x' + ny * y' + nz * z'
    set p' : ℝ := Real.sinh η * (c * t') + Real.cosh η * p
    have hspace :
        (x' + (p' - p) * nx) ^ 2 + (y' + (p' - p) * ny) ^ 2 + (z' + (p' - p) * nz) ^ 2 =
          x' ^ 2 + y' ^ 2 + z' ^ 2 + (p' ^ 2 - p ^ 2) := by
      calc (x' + (p' - p) * nx) ^ 2 + (y' + (p' - p) * ny) ^ 2 + (z' + (p' - p) * nz) ^ 2
          = x' ^ 2 + y' ^ 2 + z' ^ 2 + 2 * (p' - p) * (nx * x' + ny * y' + nz * z') +
              (p' - p) ^ 2 * (nx ^ 2 + ny ^ 2 + nz ^ 2) := by ring
        _ = x' ^ 2 + y' ^ 2 + z' ^ 2 + 2 * (p' - p) * p + (p' - p) ^ 2 * 1 := by rw [hunit]
        _ = x' ^ 2 + y' ^ 2 + z' ^ 2 + (p' ^ 2 - p ^ 2) := by ring
    rw [hspace]
    have htime : c ^ 2 * (Real.cosh η * t' + Real.sinh η / c * p) ^ 2 - p' ^ 2 =
        c ^ 2 * t' ^ 2 - p ^ 2 := by
      have hct : c * (Real.cosh η * t' + Real.sinh η / c * p) =
          Real.cosh η * (c * t') + Real.sinh η * p := by
        field_simp [hc_ne]
      have hsq_eq : c ^ 2 * (Real.cosh η * t' + Real.sinh η / c * p) ^ 2 =
          (c * (Real.cosh η * t' + Real.sinh η / c * p)) ^ 2 := by ring
      rw [hsq_eq, hct]
      calc (Real.cosh η * (c * t') + Real.sinh η * p) ^ 2 -
            (Real.sinh η * (c * t') + Real.cosh η * p) ^ 2
          = (Real.cosh η ^ 2 - Real.sinh η ^ 2) * (c ^ 2 * t' ^ 2 - p ^ 2) := by ring
        _ = 1 * (c ^ 2 * t' ^ 2 - p ^ 2) := by rw [hhyp]
        _ = c ^ 2 * t' ^ 2 - p ^ 2 := one_mul _
    linarith
  have hcenter : ∀ σ : Fin 3 → Bool,
      let nx := octantSign σ 0 / Real.sqrt 3
      let ny := octantSign σ 1 / Real.sqrt 3
      let nz := octantSign σ 2 / Real.sqrt 3
      let w := c * Real.tanh η * t
      lorentzBoost3D c (-η) nx ny nz t (w * nx) (w * ny) (w * nz) =
        (t / Real.cosh η, 0, 0, 0) := by
    intro σ
    dsimp only [lorentzBoost3D]
    have hc_ne : c ≠ 0 := ne_of_gt hc
    have hcosh_ne : Real.cosh η ≠ 0 := ne_of_gt (Real.cosh_pos η)
    have hhyp := Real.cosh_sq_sub_sinh_sq η
    have hunit :
        (octantSign σ 0 / Real.sqrt 3) ^ 2 +
        (octantSign σ 1 / Real.sqrt 3) ^ 2 +
        (octantSign σ 2 / Real.sqrt 3) ^ 2 = 1 := by
      have hs0 := hsign_sq σ 0
      have hs1 := hsign_sq σ 1
      have hs2 := hsign_sq σ 2
      calc (octantSign σ 0 / Real.sqrt 3) ^ 2 +
            (octantSign σ 1 / Real.sqrt 3) ^ 2 +
            (octantSign σ 2 / Real.sqrt 3) ^ 2
          = (octantSign σ 0 ^ 2 + octantSign σ 1 ^ 2 + octantSign σ 2 ^ 2) / Real.sqrt 3 ^ 2 := by ring
        _ = (1 + 1 + 1) / 3 := by rw [hs0, hs1, hs2, hsqrt3_sq]
        _ = 1 := by norm_num
    set nx := octantSign σ 0 / Real.sqrt 3
    set ny := octantSign σ 1 / Real.sqrt 3
    set nz := octantSign σ 2 / Real.sqrt 3
    set w := c * Real.tanh η * t
    have hp : nx * (w * nx) + ny * (w * ny) + nz * (w * nz) = w := by
      calc nx * (w * nx) + ny * (w * ny) + nz * (w * nz)
          = w * (nx ^ 2 + ny ^ 2 + nz ^ 2) := by ring
        _ = w * 1 := by rw [hunit]
        _ = w := mul_one _
    have hp' : Real.sinh (-η) * (c * t) + Real.cosh (-η) * w = 0 := by
      rw [Real.sinh_neg, Real.cosh_neg]
      show -Real.sinh η * (c * t) + Real.cosh η * (c * Real.tanh η * t) = 0
      rw [Real.tanh_eq_sinh_div_cosh]
      field_simp [hcosh_ne]
      ring
    have ht' : Real.cosh (-η) * t + Real.sinh (-η) / c * w = t / Real.cosh η := by
      rw [Real.cosh_neg, Real.sinh_neg]
      show Real.cosh η * t + -Real.sinh η / c * (c * Real.tanh η * t) = t / Real.cosh η
      rw [Real.tanh_eq_sinh_div_cosh]
      field_simp [hc_ne, hcosh_ne]
      nlinarith [hhyp]
    rw [hp, hp', ht']
    refine Prod.ext rfl (Prod.ext ?_ (Prod.ext ?_ ?_)) <;> ring
  have hmirror : ∀ t' x' y' z' : ℝ,
      minkowskiQuad c (-t') x' y' z' = minkowskiQuad c t' x' y' z' ∧
      minkowskiQuad c (-t') (-x') (-y') (-z') = minkowskiQuad c t' x' y' z' := by
    intro t' x' y' z'; unfold minkowskiQuad; constructor <;> ring
  exact ⟨hZ, hcard, hnull, hmed, hdisc, hlor, hcenter, hmirror⟩

/-- **Theorem 4 (Tier A-Core)**: Massless light cone (`E = c ‖p‖`, `m = 0`) vs. massive 4D
Yang–Mills glueball hyperboloid (`E = √(Δ² + c² ‖p‖²)` with `E² - c² ‖p‖² = Δ² > 0`, strict
rest floor `Δ ≤ E`, subluminal group velocity `c² ‖p‖ / E < c`), combined with the **5th-Axis
No-Go vs. RG Scale Dichotomy** (dissipative 5th flow clock `τ₅ > 0` strictly breaks unitarity
`|e^{-τ₅ E}|² < 1`, whereas a discrete 5th RG scale axis `k ∈ ℕ` preserves `OS3` positivity,
Hankel log-convexity, and the physical mass gap `Δ` on every scale slice). -/
theorem massless_light_cone_vs_massive_glueball_hyperboloid_and_fifth_axis_rg_dichotomy_4d
    (L M : ℕ) [NeZero L] [NeZero M] (β c Δ a₀ τ₅ t_real px py pz : ℝ)
    (hβ : 0 ≤ β) (hc : 0 < c) (hΔ : 0 < Δ) (ha₀ : 0 < a₀) (hτ₅ : 0 < τ₅)
    (w : ℕ → Fin M → ℝ) (E_rg : ℕ → Fin M → ℝ)
    (hw : ∀ k n, 0 ≤ w k n) (hE_rg : ∀ k n, Δ ≤ E_rg k n) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Massless photon sits on the null cone vs. massive glueball strictly inside hyperboloid
    (let pnorm := Real.sqrt (px ^ 2 + py ^ 2 + pz ^ 2)
     let E_light := c * pnorm
     let E_glue := Real.sqrt (Δ ^ 2 + c ^ 2 * pnorm ^ 2)
     E_light ^ 2 - c ^ 2 * pnorm ^ 2 = 0 ∧
     E_glue ^ 2 - c ^ 2 * pnorm ^ 2 = Δ ^ 2 ∧
     Δ ≤ E_glue ∧
     0 < E_glue ∧
     c ^ 2 * pnorm / E_glue < c) ∧
    -- (2) Dissipative 5th cooling clock τ₅ > 0 breaks unitarity vs. real quantum time |e^{-i t E}|² = 1
    (∀ E : ℝ, Δ ≤ E →
      Real.exp (-2 * τ₅ * E) ≤ Real.exp (-2 * τ₅ * Δ) ∧
      Real.exp (-2 * τ₅ * E) < 1 ∧
      Complex.normSq (Complex.exp (-Complex.I * (t_real * E : ℝ))) = 1) ∧
    -- (3) Discrete 5th RG scale axis k ∈ ℕ preserves OS3, Hankel log-convexity & physical mass Δ
    (∀ k : ℕ,
      let a_k : ℝ := (2 : ℝ) ^ k * a₀
      let C_k : ℝ → ℝ := fun τ => ∑ n : Fin M, w k n * Real.exp (-τ * E_rg k n)
      0 < a_k ∧
      (a_k * Δ) / a_k = Δ ∧
      (∀ τ : ℝ, 0 ≤ C_k τ) ∧
      (∀ τ : ℝ, 0 ≤ τ → C_k τ ≤ Real.exp (-τ * Δ) * C_k 0) ∧
      C_k 1 ^ 2 ≤ C_k 0 * C_k 2) := by
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hdisp :
      let pnorm := Real.sqrt (px ^ 2 + py ^ 2 + pz ^ 2)
      let E_light := c * pnorm
      let E_glue := Real.sqrt (Δ ^ 2 + c ^ 2 * pnorm ^ 2)
      E_light ^ 2 - c ^ 2 * pnorm ^ 2 = 0 ∧
      E_glue ^ 2 - c ^ 2 * pnorm ^ 2 = Δ ^ 2 ∧
      Δ ≤ E_glue ∧
      0 < E_glue ∧
      c ^ 2 * pnorm / E_glue < c := by
    dsimp only
    set pnorm : ℝ := Real.sqrt (px ^ 2 + py ^ 2 + pz ^ 2)
    have hp_nn : 0 ≤ pnorm := Real.sqrt_nonneg _
    have hinside : 0 < Δ ^ 2 + c ^ 2 * pnorm ^ 2 := by positivity
    have hE_pos : 0 < Real.sqrt (Δ ^ 2 + c ^ 2 * pnorm ^ 2) := Real.sqrt_pos.mpr hinside
    have hE_sq : Real.sqrt (Δ ^ 2 + c ^ 2 * pnorm ^ 2) ^ 2 = Δ ^ 2 + c ^ 2 * pnorm ^ 2 :=
      Real.sq_sqrt (le_of_lt hinside)
    have hlight : (c * pnorm) ^ 2 - c ^ 2 * pnorm ^ 2 = 0 := by ring
    have hglue : Real.sqrt (Δ ^ 2 + c ^ 2 * pnorm ^ 2) ^ 2 - c ^ 2 * pnorm ^ 2 = Δ ^ 2 := by
      linarith
    have hfloor : Δ ≤ Real.sqrt (Δ ^ 2 + c ^ 2 * pnorm ^ 2) := by
      have : Δ = Real.sqrt (Δ ^ 2) := (Real.sqrt_sq (le_of_lt hΔ)).symm
      rw [this]
      exact Real.sqrt_le_sqrt (by nlinarith)
    have hvsub : c ^ 2 * pnorm / Real.sqrt (Δ ^ 2 + c ^ 2 * pnorm ^ 2) < c := by
      rw [div_lt_iff₀ hE_pos]
      have hcp_lt : c * pnorm < Real.sqrt (Δ ^ 2 + c ^ 2 * pnorm ^ 2) := by
        have hcp_sq : (c * pnorm) ^ 2 < Δ ^ 2 + c ^ 2 * pnorm ^ 2 := by nlinarith
        have hcp_eq : c * pnorm = Real.sqrt ((c * pnorm) ^ 2) :=
          (Real.sqrt_sq (mul_nonneg (le_of_lt hc) hp_nn)).symm
        rw [hcp_eq]
        exact Real.sqrt_lt_sqrt (sq_nonneg _) hcp_sq
      nlinarith
    exact ⟨hlight, hglue, hfloor, hE_pos, hvsub⟩
  have hfifth : ∀ E : ℝ, Δ ≤ E →
      Real.exp (-2 * τ₅ * E) ≤ Real.exp (-2 * τ₅ * Δ) ∧
      Real.exp (-2 * τ₅ * E) < 1 ∧
      Complex.normSq (Complex.exp (-Complex.I * (t_real * E : ℝ))) = 1 := by
    intro E hE
    refine ⟨Real.exp_le_exp.mpr (by nlinarith), ?_, ?_⟩
    · calc Real.exp (-2 * τ₅ * E) < Real.exp 0 := Real.exp_lt_exp.mpr (by nlinarith)
        _ = 1 := Real.exp_zero
    · have harg : -Complex.I * ((t_real * E : ℝ) : ℂ) = ↑(-(t_real * E)) * Complex.I := by
        push_cast; ring
      rw [harg, Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin, Complex.normSq_apply]
      simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, mul_zero,
        Complex.ofReal_im, Complex.I_im, mul_one, sub_zero, add_zero, Complex.add_im,
        Complex.mul_im, zero_add]
      have hcs := Real.cos_sq_add_sin_sq (-(t_real * E))
      nlinarith
  have hrg : ∀ k : ℕ,
      let a_k : ℝ := (2 : ℝ) ^ k * a₀
      let C_k : ℝ → ℝ := fun τ => ∑ n : Fin M, w k n * Real.exp (-τ * E_rg k n)
      0 < a_k ∧
      (a_k * Δ) / a_k = Δ ∧
      (∀ τ : ℝ, 0 ≤ C_k τ) ∧
      (∀ τ : ℝ, 0 ≤ τ → C_k τ ≤ Real.exp (-τ * Δ) * C_k 0) ∧
      C_k 1 ^ 2 ≤ C_k 0 * C_k 2 := by
    intro k
    dsimp only
    have hak : 0 < (2 : ℝ) ^ k * a₀ := by positivity
    have hgap : ((2 : ℝ) ^ k * a₀ * Δ) / ((2 : ℝ) ^ k * a₀) = Δ :=
      mul_div_cancel_left₀ Δ (ne_of_gt hak)
    have hpos : ∀ τ : ℝ, 0 ≤ ∑ n : Fin M, w k n * Real.exp (-τ * E_rg k n) := by
      intro τ
      exact Finset.sum_nonneg (fun n _ => mul_nonneg (hw k n) (le_of_lt (Real.exp_pos _)))
    have hdec : ∀ τ : ℝ, 0 ≤ τ →
        (∑ n : Fin M, w k n * Real.exp (-τ * E_rg k n)) ≤
          Real.exp (-τ * Δ) * (∑ n : Fin M, w k n * Real.exp (-(0 : ℝ) * E_rg k n)) := by
      intro τ hτ
      rw [Finset.mul_sum]
      apply Finset.sum_le_sum
      intro n _
      simp only [neg_zero, zero_mul, Real.exp_zero, mul_one]
      have hexp : Real.exp (-τ * E_rg k n) ≤ Real.exp (-τ * Δ) :=
        Real.exp_le_exp.mpr (by nlinarith [hE_rg k n])
      calc w k n * Real.exp (-τ * E_rg k n)
          ≤ w k n * Real.exp (-τ * Δ) := mul_le_mul_of_nonneg_left hexp (hw k n)
        _ = Real.exp (-τ * Δ) * w k n := mul_comm _ _
    have hhankel :
        (∑ n : Fin M, w k n * Real.exp (-(1 : ℝ) * E_rg k n)) ^ 2 ≤
          (∑ n : Fin M, w k n * Real.exp (-(0 : ℝ) * E_rg k n)) *
          (∑ n : Fin M, w k n * Real.exp (-(2 : ℝ) * E_rg k n)) := by
      have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
        (fun n : Fin M => Real.sqrt (w k n))
        (fun n : Fin M => Real.sqrt (w k n) * Real.exp (-E_rg k n))
      have hL : (∑ n : Fin M, Real.sqrt (w k n) *
          (Real.sqrt (w k n) * Real.exp (-E_rg k n))) =
          ∑ n : Fin M, w k n * Real.exp (-(1 : ℝ) * E_rg k n) := by
        apply Finset.sum_congr rfl
        intro n _
        have hsq : Real.sqrt (w k n) * Real.sqrt (w k n) = w k n := Real.mul_self_sqrt (hw k n)
        calc Real.sqrt (w k n) * (Real.sqrt (w k n) * Real.exp (-E_rg k n))
            = (Real.sqrt (w k n) * Real.sqrt (w k n)) * Real.exp (-E_rg k n) := by ring
          _ = w k n * Real.exp (-(1 : ℝ) * E_rg k n) := by rw [hsq]; simp
      have hR1 : (∑ n : Fin M, Real.sqrt (w k n) ^ 2) =
          ∑ n : Fin M, w k n * Real.exp (-(0 : ℝ) * E_rg k n) := by
        apply Finset.sum_congr rfl
        intro n _
        rw [Real.sq_sqrt (hw k n)]
        simp
      have hR2 : (∑ n : Fin M, (Real.sqrt (w k n) * Real.exp (-E_rg k n)) ^ 2) =
          ∑ n : Fin M, w k n * Real.exp (-(2 : ℝ) * E_rg k n) := by
        apply Finset.sum_congr rfl
        intro n _
        rw [mul_pow, Real.sq_sqrt (hw k n), ← Real.exp_nat_mul]
        congr 1
        ring_nf
      rw [hL, hR1, hR2] at hcs
      exact hcs
    exact ⟨hak, hgap, hpos, hdec, hhankel⟩
  exact ⟨hZ, hdisp, hfifth, hrg⟩

/-- **Theorem 5 (Tier A-Core Capstone)**: Milestone F30 Capstone uniting the 4-way `D = 3 + 1 = 4`
uniqueness squeeze, the two-plane `ℝ² × ℝ²` radial mirror & mass-gap dilation breaking, the
unbroken 8-octant Minkowski light cone & Lorentz-boosted octant medians, and the massless-light
vs. massive-glueball hyperboloid & 5th-axis RG dichotomy with `wilsonPartition4D L (SUNGroup 3)`
while keeping `WitnessBoundSUN3Tier2HorizonLock true false false` strictly locked. -/
theorem milestone_f30_dimensional_lock_light_cone_octants_and_fifth_axis_capstone_4d
    (L M : ℕ) [NeZero L] [NeZero M] (β α J c t v η Δ a₀ τ₅ : ℝ)
    (hβ : 0 ≤ β) (hα : 0 < α) (hJ : 0 < J) (hc : 0 < c) (ht : 0 < t)
    (hv : |v| < c) (hΔ : 0 < Δ) (ha₀ : 0 < a₀) (hτ₅ : 0 < τ₅)
    (w : ℕ → Fin M → ℝ) (E_rg : ℕ → Fin M → ℝ)
    (hw : ∀ k n, 0 ≤ w k n) (hE_rg : ∀ k n, Δ ≤ E_rg k n) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- 4-way D = 4 squeeze highlights
    (weylDimNum 3 = 0 ∧ weylDimNum 4 = 12 * 10 ∧
      0 < α ^ 4 / (8 * J ^ 3) ∧
      (∀ r₀ : ℝ, 0 < r₀ → ∀ δ : ℝ, 0 < δ →
        ∃ r : ℝ, 0 < r ∧ r ≠ r₀ ∧ |r - r₀| < δ ∧
          ehrenfestPotential4D α J r ≤ ehrenfestPotential4D α J r₀)) ∧
    -- Two-plane S³ inversion + 8-octant unbroken light cone + Lorentz median centering
    (Fintype.card (Fin 3 → Bool) = 8 ∧
      (∀ σ : Fin 3 → Bool,
        minkowskiQuad c t
          ((c * t / Real.sqrt 3) * octantSign σ 0)
          ((c * t / Real.sqrt 3) * octantSign σ 1)
          ((c * t / Real.sqrt 3) * octantSign σ 2) = 0 ∧
        lorentzBoost3D c (-η)
          (octantSign σ 0 / Real.sqrt 3)
          (octantSign σ 1 / Real.sqrt 3)
          (octantSign σ 2 / Real.sqrt 3)
          t
          ((c * Real.tanh η * t) * (octantSign σ 0 / Real.sqrt 3))
          ((c * Real.tanh η * t) * (octantSign σ 1 / Real.sqrt 3))
          ((c * Real.tanh η * t) * (octantSign σ 2 / Real.sqrt 3)) =
            (t / Real.cosh η, 0, 0, 0))) ∧
    -- Massive glueball floor & 5th-axis dissipative vs. RG scale dichotomy
    (Real.exp (-2 * τ₅ * Δ) < 1 ∧
      (∀ k : ℕ,
        (∑ n : Fin M, w k n * Real.exp (-(1 : ℝ) * E_rg k n)) ^ 2 ≤
          (∑ n : Fin M, w k n * Real.exp (-(0 : ℝ) * E_rg k n)) *
          (∑ n : Fin M, w k n * Real.exp (-(2 : ℝ) * E_rg k n)))) ∧
    -- Strict Tier-2 epistemic lock preserved
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := dimensional_lock_four_way_squeeze_d_eq_4_uniqueness_4d
    L β α J 1 2 hβ hα hJ one_pos two_pos (by norm_num)
  have h3 := unbroken_light_cone_eight_octant_lorentz_median_and_mirror_twin_4d
    L β c t v η hβ hc ht hv
  have h4 := massless_light_cone_vs_massive_glueball_hyperboloid_and_fifth_axis_rg_dichotomy_4d
    L M β c Δ a₀ τ₅ 0 0 0 0 hβ hc hΔ ha₀ hτ₅ w E_rg hw hE_rg
  have hlock : WitnessBoundSUN3Tier2HorizonLock true false false := by
    refine ⟨fun _ L' _ g' β' => ?_, rfl, rfl⟩
    let y0 : Site4D L' := (⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩)
    exact (native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
      L' (fun _ => 1) g' β' y0 0 1).1
  rcases h1 with ⟨hZ, _, hw3, hw4, _, _, _, _, hehr3, hehr4⟩
  rcases h3 with ⟨_, hcard, hnull, _, _, _, hcenter, _⟩
  rcases h4 with ⟨_, _, hfifth, hrg⟩
  refine ⟨hZ, ?_, ?_, ?_, hlock⟩
  · exact ⟨hw3, hw4, hehr3.2.2.2.2.2, hehr4⟩
  · refine ⟨hcard, fun σ => ⟨(hnull σ).1, hcenter σ⟩⟩
  · exact ⟨(hfifth Δ le_rfl).2.1, fun k => (hrg k).2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF30DimensionalLockLightConeOctantsAndFifthAxisBridge
