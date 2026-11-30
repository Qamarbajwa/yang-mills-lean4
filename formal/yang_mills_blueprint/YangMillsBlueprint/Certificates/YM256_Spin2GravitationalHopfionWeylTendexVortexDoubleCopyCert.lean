import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM250_HypercubicGlueballProjectorsAndContinuumOSBridgeCert

/-!
# YM256: Spin-2 Gravitational Hopfion Weyl Tendex/Vortex Double Copy (`Maxwell ⊙ Maxwell`)

Formalizes the algebraic Weyl double copy mapping null electromagnetic Rañada hopfions (`YM230`)
into spin-2 radiative gravitational hopfions (`Petrov Type N`), connecting directly to the `5`-dimensional
spin-2 tensor subspace `ran(P_{E⁺} + P_{T₂⁺})` of `YM250`:
1. `ym256_weyl_tendex_vortex_symmetric_tracefree_and_petrov_null_invariants`:
   Given orthogonal equal-amplitude `ℝ³` vectors `(E, B)` (`E · B = 0`, `‖E‖² = ‖B‖² = I₀`), defines
   the `3×3` gravito-electric tendex matrix `ℰ_{ij} = E_i E_j - B_i B_j` and gravito-magnetic vortex
   matrix `ℬ_{ij} = E_i B_j + B_i E_j`, proving:
   - Symmetry (`ℰᵀ = ℰ`, `ℬᵀ = ℬ`) and exact trace-freeness (`Tr(ℰ) = 0`, `Tr(ℬ) = 0`),
   - Exact annihilation by the `0++` scalar projector `projA1Plus` (`YM250`) and fixed-point
     invariance under the `5D` spin-2 projector `projEPlus + projT2Plus`,
   - Petrov Type-N null Weyl invariants `Tr(ℰ * ℰ) = 2 I₀²`, `Tr(ℬ * ℬ) = 2 I₀²`, `Tr(ℰ * ℬ) = 0`,
     and Bel–Robinson super-energy quadrupling `T₀₀₀₀ = Tr(ℰ * ℰ + ℬ * ℬ) = 4 u_EM²`.
2. `ym256_spin2_hopf_phase_doubling_and_helicity_quadrupling`:
   Under a `U(1)` Hopf fiber / duality rotation `(E', B') = (c E - s B, s E + c B)` (`c² + s² = 1`),
   `(ℰ', ℬ')` rotates at **double the angle** `(c² - s², 2 c s) = (cos 2α, sin 2α)` with unit norm
   `(c² - s²)² + (2 c s)² = 1`, leaves the Bel–Robinson super-energy `T₀₀₀₀` strictly invariant,
   and quadruples quadratic topological winding `(2 k)² = 4 k²`.

Author: Qamar Munawer
Date: November 28, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

open scoped Matrix BigOperators

/-- `3×3` gravito-electric Weyl tendex tensor `ℰ_{ij} = E_i E_j - B_i B_j`. -/
def weylTendex (E B : Fin 3 → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  Matrix.of fun i j => E i * E j - B i * B j

/-- `3×3` gravito-magnetic Weyl vortex tensor `ℬ_{ij} = E_i B_j + B_i E_j`. -/
def weylVortex (E B : Fin 3 → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  Matrix.of fun i j => E i * B j + B i * E j

/-- Embeds a symmetric `3×3` matrix into `ℝ⁶` as `(M₀₀, M₁₁, M₂₂, M₀₁, M₀₂, M₁₂)` matching `YM250`. -/
def symMat3ToVec6 (M : Matrix (Fin 3) (Fin 3) ℝ) : Fin 6 → ℝ
  | ⟨0, _⟩ => M 0 0
  | ⟨1, _⟩ => M 1 1
  | ⟨2, _⟩ => M 2 2
  | ⟨3, _⟩ => M 0 1
  | ⟨4, _⟩ => M 0 2
  | ⟨5, _⟩ => M 1 2

/-- Bel–Robinson gravitational super-energy density `T₀₀₀₀ = Tr(ℰ² + ℬ²)`. -/
def belRobinsonT0000 (E B : Fin 3 → ℝ) : ℝ :=
  Matrix.trace (weylTendex E B * weylTendex E B + weylVortex E B * weylVortex E B)

/-- 1. SPIN-2 WEYL TENDEX/VORTEX TRACE-FREENESS, `2++` SUBSPACE & BEL–ROBINSON QUADRUPLING (`0` AXIOMS): -/
theorem ym256_weyl_tendex_vortex_symmetric_tracefree_and_petrov_null_invariants
    (E B : Fin 3 → ℝ) (I0 : ℝ)
    (horth : E 0 * B 0 + E 1 * B 1 + E 2 * B 2 = 0)
    (hE : E 0 ^ 2 + E 1 ^ 2 + E 2 ^ 2 = I0)
    (hB : B 0 ^ 2 + B 1 ^ 2 + B 2 ^ 2 = I0) :
    let u_EM := (E 0 ^ 2 + E 1 ^ 2 + E 2 ^ 2 + (B 0 ^ 2 + B 1 ^ 2 + B 2 ^ 2)) / 2
    ((weylTendex E B)ᵀ = weylTendex E B ∧ (weylVortex E B)ᵀ = weylVortex E B) ∧
    (Matrix.trace (weylTendex E B) = 0 ∧ Matrix.trace (weylVortex E B) = 0) ∧
    (projA1Plus.mulVec (symMat3ToVec6 (weylTendex E B)) = 0 ∧
     projA1Plus.mulVec (symMat3ToVec6 (weylVortex E B)) = 0 ∧
     (projEPlus + projT2Plus).mulVec (symMat3ToVec6 (weylTendex E B)) =
       symMat3ToVec6 (weylTendex E B)) ∧
    (Matrix.trace (weylTendex E B * weylTendex E B) = 2 * I0 ^ 2 ∧
     Matrix.trace (weylVortex E B * weylVortex E B) = 2 * I0 ^ 2 ∧
     Matrix.trace (weylTendex E B * weylVortex E B) = 0 ∧
     belRobinsonT0000 E B = 4 * u_EM ^ 2) := by
  dsimp only
  have hE2 : Matrix.trace (weylTendex E B * weylTendex E B) = 2 * I0 ^ 2 := by
    have hpoly : Matrix.trace (weylTendex E B * weylTendex E B) =
        (E 0 ^ 2 + E 1 ^ 2 + E 2 ^ 2) ^ 2 + (B 0 ^ 2 + B 1 ^ 2 + B 2 ^ 2) ^ 2 -
          2 * (E 0 * B 0 + E 1 * B 1 + E 2 * B 2) ^ 2 := by
      simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, weylTendex, Matrix.of_apply,
        Fin.sum_univ_three]
      ring
    rw [hpoly, hE, hB, horth]
    ring
  have hB2 : Matrix.trace (weylVortex E B * weylVortex E B) = 2 * I0 ^ 2 := by
    have hpoly : Matrix.trace (weylVortex E B * weylVortex E B) =
        2 * (E 0 ^ 2 + E 1 ^ 2 + E 2 ^ 2) * (B 0 ^ 2 + B 1 ^ 2 + B 2 ^ 2) +
          2 * (E 0 * B 0 + E 1 * B 1 + E 2 * B 2) ^ 2 := by
      simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, weylVortex, Matrix.of_apply,
        Fin.sum_univ_three]
      ring
    rw [hpoly, hE, hB, horth]
    ring
  have hEB : Matrix.trace (weylTendex E B * weylVortex E B) = 0 := by
    have hpoly : Matrix.trace (weylTendex E B * weylVortex E B) =
        ((E 0 ^ 2 + E 1 ^ 2 + E 2 ^ 2) - (B 0 ^ 2 + B 1 ^ 2 + B 2 ^ 2)) *
          (E 0 * B 0 + E 1 * B 1 + E 2 * B 2) * 2 := by
      simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, weylTendex, weylVortex,
        Matrix.of_apply, Fin.sum_univ_three]
      ring
    rw [hpoly, hE, hB, horth]
    ring
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨hE2, hB2, hEB, ?_⟩⟩
  · ext i j; fin_cases i <;> fin_cases j <;> simp [weylTendex, mul_comm]
  · ext i j; fin_cases i <;> fin_cases j <;> simp [weylVortex, mul_comm, add_comm]
  · simp only [Matrix.trace, Matrix.diag, weylTendex, Matrix.of_apply,
      Fin.sum_univ_three]
    nlinarith
  · simp only [Matrix.trace, Matrix.diag, weylVortex, Matrix.of_apply,
      Fin.sum_univ_three]
    linarith
  · ext i; fin_cases i <;>
      simp [Matrix.mulVec, dotProduct, projA1Plus, symMat3ToVec6, weylTendex,
        Fin.sum_univ_succ] <;> nlinarith
  · ext i; fin_cases i <;>
      simp [Matrix.mulVec, dotProduct, projA1Plus, symMat3ToVec6, weylVortex,
        Fin.sum_univ_succ] <;> linarith
  · ext i; fin_cases i <;>
      simp [Matrix.mulVec, dotProduct, projEPlus, projT2Plus, symMat3ToVec6, weylTendex,
        Fin.sum_univ_succ] <;> nlinarith
  · unfold belRobinsonT0000
    rw [Matrix.trace_add, hE2, hB2, hE, hB]
    ring

/-- 2. SPIN-2 HOPF FIBER DOUBLED PHASE `(cos 2α, sin 2α)` & HELICITY QUADRUPLING (`0` AXIOMS): -/
theorem ym256_spin2_hopf_phase_doubling_and_helicity_quadrupling
    (E B : Fin 3 → ℝ) (c s : ℝ) (k : ℤ)
    (hcs : c ^ 2 + s ^ 2 = 1) :
    let E' : Fin 3 → ℝ := fun i => c * E i - s * B i
    let B' : Fin 3 → ℝ := fun i => s * E i + c * B i
    let c2 := c ^ 2 - s ^ 2
    let s2 := 2 * c * s
    (c2 ^ 2 + s2 ^ 2 = 1) ∧
    (weylTendex E' B' = c2 • weylTendex E B - s2 • weylVortex E B ∧
     weylVortex E' B' = s2 • weylTendex E B + c2 • weylVortex E B) ∧
    (belRobinsonT0000 E' B' = belRobinsonT0000 E B ∧
     ((2 * k) ^ 2 : ℤ) = 4 * k ^ 2) := by
  dsimp only
  have hc2s2 : (c ^ 2 - s ^ 2) ^ 2 + (2 * c * s) ^ 2 = 1 := by
    calc (c ^ 2 - s ^ 2) ^ 2 + (2 * c * s) ^ 2
        = (c ^ 2 + s ^ 2) ^ 2 := by ring
      _ = 1 := by rw [hcs]; norm_num
  have hTen :
      weylTendex (fun i => c * E i - s * B i) (fun i => s * E i + c * B i) =
        (c ^ 2 - s ^ 2) • weylTendex E B - (2 * c * s) • weylVortex E B := by
    ext i j
    simp only [weylTendex, weylVortex, Matrix.sub_apply, Matrix.smul_apply,
      Matrix.of_apply, smul_eq_mul]
    ring
  have hVor :
      weylVortex (fun i => c * E i - s * B i) (fun i => s * E i + c * B i) =
        (2 * c * s) • weylTendex E B + (c ^ 2 - s ^ 2) • weylVortex E B := by
    ext i j
    simp only [weylTendex, weylVortex, Matrix.add_apply, Matrix.smul_apply,
      Matrix.of_apply, smul_eq_mul]
    ring
  refine ⟨hc2s2, ⟨hTen, hVor⟩, ⟨?_, by ring⟩⟩
  unfold belRobinsonT0000
  rw [hTen, hVor]
  set A := weylTendex E B
  set V := weylVortex E B
  set c2 := c ^ 2 - s ^ 2
  set s2 := 2 * c * s
  have hexp :
      (c2 • A - s2 • V) * (c2 • A - s2 • V) + (s2 • A + c2 • V) * (s2 • A + c2 • V) =
        (c2 ^ 2 + s2 ^ 2) • (A * A + V * V) := by
    ext i j
    simp only [Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply, Matrix.mul_apply,
      Fin.sum_univ_three, smul_eq_mul]
    ring
  rw [hexp, hc2s2, one_smul]

end YangMillsBlueprint.Certificates
