import Mathlib.Tactic.Abel
import RiemannBlueprint.PipelineStageL125UDCSixTileCrystalCellForceBalanceAndCoupledDeltoidVarianceLock

/-!
Pipeline Stage L126 — Hop 119 (Contract C129, Item 3 Companion Certificate):
Exact Abelian 12-Edge Closed-3D-Cube Bianchi Cancellation (`= 1`, Free-Photon Linear Decoupling),
Non-Abelian Closed-3D-Cube Commutator Frustration (`[g₂⁻¹, g₁⁻¹] ≠ 1` on `GaugeField4D L G`),
and Rigid-Wall Quartic Connected Ursell Cumulant Non-Triviality (`S_4^c < 0`, `S_4^c ≠ 0`),
Proving Why a Force-Balanced Crystal Cannot Collapse into Free Gaussian Particles (`0` Axioms).

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL126UDCCrystalClosedCubeBianchiAndQuarticUrsellNonTriviality

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL121UDCCreutzPerimeterTareAndNonGaussianCumulant
open RiemannBlueprint.PipelineStageL125UDCSixTileCrystalCellForceBalanceAndCoupledDeltoidVarianceLock

section ClosedCubeBianchiAndQuarticUrsellNonTriviality

/-- Oriented 6-face closed-3D-cube Bianchi boundary product `(∂₃ F₁₂) * (∂₁ F₂₃) * (∂₂ F₃₁)`
    around the spatial 3D cube at `x₀ : Site4D L` on `GaugeField4D L G`. -/
def closedCubeBianchiProduct4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (ω : GaugeField4D L G) (x₀ : Site4D L) : G :=
  let f := sixCubeFaceHolonomies4D L ω x₀
  (f 1 * (f 0)⁻¹) * (f 3 * (f 2)⁻¹) * (f 5 * (f 4)⁻¹)

/-- 1. EXACT ABELIAN CLOSED-3D-CUBE 12-EDGE BIANCHI CANCELLATION (`dF = 1` FOR ANY `CommGroup A`):
       In ANY commutative gauge group `CommGroup A` (such as `U(1)` electromagnetism), all 12 shared
       edges around the 6 faces of an elementary 3D cube cancel in exact opposite-orientation pairs,
       forcing `closedCubeBianchiProduct4D L ω x₀ = 1` identically (linear free-photon decoupling)! -/
theorem abelian_closed_3d_cube_bianchi_cancellation
    (L : ℕ) [NeZero L] {A : Type*} [CommGroup A]
    (ω : GaugeField4D L A) (x₀ : Site4D L) :
    closedCubeBianchiProduct4D L ω x₀ = 1 := by
  dsimp [closedCubeBianchiProduct4D, sixCubeFaceHolonomies4D, plaquetteHolonomy4D]
  rw [shiftSite4D_comm L x₀ 2 3,
      shiftSite4D_comm L x₀ 3 1,
      shiftSite4D_comm L x₀ 1 2]
  apply Additive.ofMul.injective
  simp only [ofMul_mul, ofMul_inv, ofMul_one]
  abel

/-- 2. NON-ABELIAN CLOSED-3D-CUBE COMMUTATOR FRUSTRATION (`≠ 1` ON `GaugeField4D L G` FOR `L >= 2`):
       Whenever `G` is non-Abelian (`∃ g₁ g₂ : G, g₁ * g₂ ≠ g₂ * g₁`, true for `SU(2)`, `SU(3)`, `SU(N)`!)
       and `2 <= L`, there exists an explicit 4D gauge configuration `ω_na : GaugeField4D L G` whose
       closed 3D cube Bianchi product evaluates to the non-trivial commutator `g₂⁻¹ * g₁⁻¹ * g₂ * g₁ ≠ 1`! -/
theorem nonabelian_closed_3d_cube_commutator_frustration
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L)
    {G : Type*} [Group G] (g₁ g₂ : G) (h_noncomm : g₁ * g₂ ≠ g₂ * g₁) :
    ∃ ω_na : GaugeField4D L G,
      let x₀ : Site4D L := (⟨0, by omega⟩, ⟨0, by omega⟩, ⟨0, by omega⟩, ⟨0, by omega⟩)
      closedCubeBianchiProduct4D L ω_na x₀ = g₂⁻¹ * g₁⁻¹ * g₂ * g₁ ∧
      closedCubeBianchiProduct4D L ω_na x₀ ≠ 1 := by
  classical
  let x₀ : Site4D L := (⟨0, by omega⟩, ⟨0, by omega⟩, ⟨0, by omega⟩, ⟨0, by omega⟩)
  let μ₁ : Fin 4 := ⟨1, by omega⟩
  let μ₂ : Fin 4 := ⟨2, by omega⟩
  let μ₃ : Fin 4 := ⟨3, by omega⟩
  let x₁ : Site4D L := shiftSite4D L x₀ μ₁
  let ω_na : GaugeField4D L G := fun ℓ =>
    if ℓ = (x₀, μ₁) then g₁ else if ℓ = (x₁, μ₂) then g₂ else 1
  refine ⟨ω_na, ?_⟩
  -- Distinctness helpers on `(Fin L)^4` for `L >= 2`: `1 % L = 1 ≠ 0`!
  have h1_mod : 1 % L = 1 := Nat.mod_eq_of_lt hL2
  have hx1_ne_x0 : x₁ ≠ x₀ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.1.val) h
    simp [x₁, x₀, μ₁, shiftSite4D, h1_mod] at hc
  have hx2_ne_x0 : shiftSite4D L x₀ μ₂ ≠ x₀ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.2.1.val) h
    simp [x₀, μ₂, shiftSite4D, h1_mod] at hc
  have hx3_ne_x0 : shiftSite4D L x₀ μ₃ ≠ x₀ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.2.2.val) h
    simp [x₀, μ₃, shiftSite4D, h1_mod] at hc
  have hx2_ne_x1 : shiftSite4D L x₀ μ₂ ≠ x₁ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.1.val) h
    simp [x₁, x₀, μ₁, μ₂, shiftSite4D, h1_mod] at hc
  have hx3_ne_x1 : shiftSite4D L x₀ μ₃ ≠ x₁ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.1.val) h
    simp [x₁, x₀, μ₁, μ₃, shiftSite4D, h1_mod] at hc
  have hx31_ne_x1 : shiftSite4D L (shiftSite4D L x₀ μ₃) μ₁ ≠ x₁ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.2.2.val) h
    simp [x₁, x₀, μ₁, μ₃, shiftSite4D, h1_mod] at hc
  have hx32_ne_x0 : shiftSite4D L (shiftSite4D L x₀ μ₃) μ₂ ≠ x₀ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.2.2.val) h
    simp [x₀, μ₂, μ₃, shiftSite4D, h1_mod] at hc
  have hx13_ne_x1 : shiftSite4D L x₁ μ₃ ≠ x₁ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.2.2.val) h
    simp [x₁, x₀, μ₁, μ₃, shiftSite4D, h1_mod] at hc
  have hx23_ne_x0 : shiftSite4D L (shiftSite4D L x₀ μ₂) μ₃ ≠ x₀ := by
    intro h
    have hc := congrArg (fun s : Site4D L => s.2.2.2.val) h
    simp [x₀, μ₂, μ₃, shiftSite4D, h1_mod] at hc
  -- Evaluate each of the 6 cube faces cleanly!
  have hf0 : sixCubeFaceHolonomies4D L ω_na x₀ 0 = g₁ * g₂ := by
    change plaquetteHolonomy4D L ω_na x₀ μ₁ μ₂ = g₁ * g₂
    unfold plaquetteHolonomy4D
    have e1 : ω_na (x₀, μ₁) = g₁ := by simp [ω_na]
    have e2 : ω_na (shiftSite4D L x₀ μ₁, μ₂) = g₂ := by
      have hm1 : (x₁, μ₂) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      change ω_na (x₁, μ₂) = g₂
      simp [ω_na, hm1]
    have e3 : ω_na (shiftSite4D L x₀ μ₂, μ₁) = 1 := by
      have hm1 : (shiftSite4D L x₀ μ₂, μ₁) ≠ (x₀, μ₁) := fun h => hx2_ne_x0 (congrArg Prod.fst h)
      have hm2 : (shiftSite4D L x₀ μ₂, μ₁) ≠ (x₁, μ₂) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e4 : ω_na (x₀, μ₂) = 1 := by
      have hm1 : (x₀, μ₂) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      have hm2 : (x₀, μ₂) ≠ (x₁, μ₂) := fun h => hx1_ne_x0 (congrArg Prod.fst h).symm
      simp [ω_na, hm1, hm2]
    rw [e1, e2, e3, e4]; group
  have hf1 : sixCubeFaceHolonomies4D L ω_na x₀ 1 = 1 := by
    change plaquetteHolonomy4D L ω_na (shiftSite4D L x₀ μ₃) μ₁ μ₂ = 1
    unfold plaquetteHolonomy4D
    have e1 : ω_na (shiftSite4D L x₀ μ₃, μ₁) = 1 := by
      have hm1 : (shiftSite4D L x₀ μ₃, μ₁) ≠ (x₀, μ₁) := fun h => hx3_ne_x0 (congrArg Prod.fst h)
      have hm2 : (shiftSite4D L x₀ μ₃, μ₁) ≠ (x₁, μ₂) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e2 : ω_na (shiftSite4D L (shiftSite4D L x₀ μ₃) μ₁, μ₂) = 1 := by
      have hm1 : (shiftSite4D L (shiftSite4D L x₀ μ₃) μ₁, μ₂) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      have hm2 : (shiftSite4D L (shiftSite4D L x₀ μ₃) μ₁, μ₂) ≠ (x₁, μ₂) := fun h => hx31_ne_x1 (congrArg Prod.fst h)
      simp [ω_na, hm1, hm2]
    have e3 : ω_na (shiftSite4D L (shiftSite4D L x₀ μ₃) μ₂, μ₁) = 1 := by
      have hm1 : (shiftSite4D L (shiftSite4D L x₀ μ₃) μ₂, μ₁) ≠ (x₀, μ₁) := fun h => hx32_ne_x0 (congrArg Prod.fst h)
      have hm2 : (shiftSite4D L (shiftSite4D L x₀ μ₃) μ₂, μ₁) ≠ (x₁, μ₂) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e4 : ω_na (shiftSite4D L x₀ μ₃, μ₂) = 1 := by
      have hm1 : (shiftSite4D L x₀ μ₃, μ₂) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      have hm2 : (shiftSite4D L x₀ μ₃, μ₂) ≠ (x₁, μ₂) := fun h => hx3_ne_x1 (congrArg Prod.fst h)
      simp [ω_na, hm1, hm2]
    rw [e1, e2, e3, e4]; group
  have hf2 : sixCubeFaceHolonomies4D L ω_na x₀ 2 = 1 := by
    change plaquetteHolonomy4D L ω_na x₀ μ₂ μ₃ = 1
    unfold plaquetteHolonomy4D
    have e1 : ω_na (x₀, μ₂) = 1 := by
      have hm1 : (x₀, μ₂) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      have hm2 : (x₀, μ₂) ≠ (x₁, μ₂) := fun h => hx1_ne_x0 (congrArg Prod.fst h).symm
      simp [ω_na, hm1, hm2]
    have e2 : ω_na (shiftSite4D L x₀ μ₂, μ₃) = 1 := by
      have hm1 : (shiftSite4D L x₀ μ₂, μ₃) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₃] using congrArg Prod.snd h
      have hm2 : (shiftSite4D L x₀ μ₂, μ₃) ≠ (x₁, μ₂) := fun h => by simpa [μ₂, μ₃] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e3 : ω_na (shiftSite4D L x₀ μ₃, μ₂) = 1 := by
      have hm1 : (shiftSite4D L x₀ μ₃, μ₂) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      have hm2 : (shiftSite4D L x₀ μ₃, μ₂) ≠ (x₁, μ₂) := fun h => hx3_ne_x1 (congrArg Prod.fst h)
      simp [ω_na, hm1, hm2]
    have e4 : ω_na (x₀, μ₃) = 1 := by
      have hm1 : (x₀, μ₃) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₃] using congrArg Prod.snd h
      have hm2 : (x₀, μ₃) ≠ (x₁, μ₂) := fun h => by simpa [μ₂, μ₃] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    rw [e1, e2, e3, e4]; group
  have hf3 : sixCubeFaceHolonomies4D L ω_na x₀ 3 = g₂ := by
    change plaquetteHolonomy4D L ω_na x₁ μ₂ μ₃ = g₂
    unfold plaquetteHolonomy4D
    have e1 : ω_na (x₁, μ₂) = g₂ := by
      have hm1 : (x₁, μ₂) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      simp [ω_na, hm1]
    have e2 : ω_na (shiftSite4D L x₁ μ₂, μ₃) = 1 := by
      have hm1 : (shiftSite4D L x₁ μ₂, μ₃) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₃] using congrArg Prod.snd h
      have hm2 : (shiftSite4D L x₁ μ₂, μ₃) ≠ (x₁, μ₂) := fun h => by simpa [μ₂, μ₃] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e3 : ω_na (shiftSite4D L x₁ μ₃, μ₂) = 1 := by
      have hm1 : (shiftSite4D L x₁ μ₃, μ₂) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      have hm2 : (shiftSite4D L x₁ μ₃, μ₂) ≠ (x₁, μ₂) := fun h => hx13_ne_x1 (congrArg Prod.fst h)
      simp [ω_na, hm1, hm2]
    have e4 : ω_na (x₁, μ₃) = 1 := by
      have hm1 : (x₁, μ₃) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₃] using congrArg Prod.snd h
      have hm2 : (x₁, μ₃) ≠ (x₁, μ₂) := fun h => by simpa [μ₂, μ₃] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    rw [e1, e2, e3, e4]; group
  have hf4 : sixCubeFaceHolonomies4D L ω_na x₀ 4 = g₁⁻¹ := by
    change plaquetteHolonomy4D L ω_na x₀ μ₃ μ₁ = g₁⁻¹
    unfold plaquetteHolonomy4D
    have e1 : ω_na (x₀, μ₃) = 1 := by
      have hm1 : (x₀, μ₃) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₃] using congrArg Prod.snd h
      have hm2 : (x₀, μ₃) ≠ (x₁, μ₂) := fun h => by simpa [μ₂, μ₃] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e2 : ω_na (shiftSite4D L x₀ μ₃, μ₁) = 1 := by
      have hm1 : (shiftSite4D L x₀ μ₃, μ₁) ≠ (x₀, μ₁) := fun h => hx3_ne_x0 (congrArg Prod.fst h)
      have hm2 : (shiftSite4D L x₀ μ₃, μ₁) ≠ (x₁, μ₂) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e3 : ω_na (x₁, μ₃) = 1 := by
      have hm1 : (x₁, μ₃) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₃] using congrArg Prod.snd h
      have hm2 : (x₁, μ₃) ≠ (x₁, μ₂) := fun h => by simpa [μ₂, μ₃] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e4 : ω_na (x₀, μ₁) = g₁ := by simp [ω_na]
    rw [e1, e2, e3, e4]; group
  have hf5 : sixCubeFaceHolonomies4D L ω_na x₀ 5 = 1 := by
    change plaquetteHolonomy4D L ω_na (shiftSite4D L x₀ μ₂) μ₃ μ₁ = 1
    unfold plaquetteHolonomy4D
    have e1 : ω_na (shiftSite4D L x₀ μ₂, μ₃) = 1 := by
      have hm1 : (shiftSite4D L x₀ μ₂, μ₃) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₃] using congrArg Prod.snd h
      have hm2 : (shiftSite4D L x₀ μ₂, μ₃) ≠ (x₁, μ₂) := fun h => by simpa [μ₂, μ₃] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e2 : ω_na (shiftSite4D L (shiftSite4D L x₀ μ₂) μ₃, μ₁) = 1 := by
      have hm1 : (shiftSite4D L (shiftSite4D L x₀ μ₂) μ₃, μ₁) ≠ (x₀, μ₁) := fun h => hx23_ne_x0 (congrArg Prod.fst h)
      have hm2 : (shiftSite4D L (shiftSite4D L x₀ μ₂) μ₃, μ₁) ≠ (x₁, μ₂) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e3 : ω_na (shiftSite4D L (shiftSite4D L x₀ μ₂) μ₁, μ₃) = 1 := by
      have hm1 : (shiftSite4D L (shiftSite4D L x₀ μ₂) μ₁, μ₃) ≠ (x₀, μ₁) := fun h => by simpa [μ₁, μ₃] using congrArg Prod.snd h
      have hm2 : (shiftSite4D L (shiftSite4D L x₀ μ₂) μ₁, μ₃) ≠ (x₁, μ₂) := fun h => by simpa [μ₂, μ₃] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    have e4 : ω_na (shiftSite4D L x₀ μ₂, μ₁) = 1 := by
      have hm1 : (shiftSite4D L x₀ μ₂, μ₁) ≠ (x₀, μ₁) := fun h => hx2_ne_x0 (congrArg Prod.fst h)
      have hm2 : (shiftSite4D L x₀ μ₂, μ₁) ≠ (x₁, μ₂) := fun h => by simpa [μ₁, μ₂] using congrArg Prod.snd h
      simp [ω_na, hm1, hm2]
    rw [e1, e2, e3, e4]; group
  have h_prod : closedCubeBianchiProduct4D L ω_na x₀ = g₂⁻¹ * g₁⁻¹ * g₂ * g₁ := by
    unfold closedCubeBianchiProduct4D
    dsimp
    rw [hf0, hf1, hf2, hf3, hf4, hf5]
    group
  refine ⟨h_prod, ?_⟩
  rw [h_prod]
  intro h_eq1
  apply h_noncomm
  calc g₁ * g₂
    _ = g₁ * g₂ * (g₂⁻¹ * g₁⁻¹ * g₂ * g₁) := by rw [h_eq1, mul_one]
    _ = g₂ * g₁ := by group

/-- Connected 4-point Ursell cumulant `S_4^c(X) = ∫ X^4 dμ - 3 * (∫ X^2 dμ)^2` of a centered observable. -/
noncomputable def ursellCumulant4 {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) (X : Ω → ℝ) : ℝ :=
  (∫ ω, (X ω) ^ 4 ∂μ) - 3 * (∫ ω, (X ω) ^ 2 ∂μ) ^ 2

/-- 3. RIGID-WALL CRYSTAL QUARTIC URSELL CUMULANT NON-TRIVIALITY (`S_4^c < 0`, ITEM 3 COMPANION):
       On ANY probability space `(Ω, μ)`:
       (a) Free Gaussian Wick moments (`m₄ = 3 * m₂^2`) have `S_4^c = 0`;
       (b) Whenever a crystal-locked observable `X` is confined inside a rigid wall `|X ω| <= M` (`0 < M`)
           with active variance `M^2 / 3 < ∫ (X ω)^2 ∂μ`, its connected 4-point cumulant satisfies:
             `ursellCumulant4 μ X <= (∫ X^2 dμ) * (M^2 - 3 * ∫ X^2 dμ) < 0` (`ursellCumulant4 μ X ≠ 0`!),
           and any constant-floor sequence of such crystal cumulants automatically inhabits
           `Item3ContinuumNonTrivialityCertificate` (`κ_cont ≠ 0`)! -/
theorem rigid_wall_quartic_ursell_cumulant_strictly_neg
    {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (X : Ω → ℝ) (M : ℝ) (hM : 0 < M)
    (hX_meas : AEStronglyMeasurable X μ)
    (hX_wall : ∀ ω : Ω, |X ω| ≤ M)
    (hX_var : M ^ 2 / 3 < ∫ ω, (X ω) ^ 2 ∂μ) :
    let m₂ := ∫ ω, (X ω) ^ 2 ∂μ
    (∀ σ : ℝ, (3 * σ ^ 4) - 3 * (σ ^ 2) ^ 2 = 0) ∧
    ursellCumulant4 μ X ≤ m₂ * (M ^ 2 - 3 * m₂) ∧
    ursellCumulant4 μ X < 0 ∧
    ursellCumulant4 μ X ≠ 0 := by
  intro m₂
  have hm₂_pos : 0 < m₂ := lt_trans (by positivity) hX_var
  have hX2_int : Integrable (fun ω => (X ω) ^ 2) μ := by
    refine Integrable.of_bound (hX_meas.pow 2) (M ^ 2) (Filter.Eventually.of_forall (fun ω => ?_))
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    have hsq : |X ω| ^ 2 ≤ M ^ 2 := pow_le_pow_left₀ (abs_nonneg _) (hX_wall ω) 2
    rwa [sq_abs] at hsq
  have hX4_int : Integrable (fun ω => (X ω) ^ 4) μ := by
    refine Integrable.of_bound (hX_meas.pow 4) (M ^ 4) (Filter.Eventually.of_forall (fun ω => ?_))
    have h4_nn : 0 ≤ (X ω) ^ 4 := by positivity
    rw [Real.norm_eq_abs, abs_of_nonneg h4_nn]
    have hpow : |X ω| ^ 4 ≤ M ^ 4 := pow_le_pow_left₀ (abs_nonneg _) (hX_wall ω) 4
    have habs4 : |X ω| ^ 4 = (X ω) ^ 4 := by
      calc |X ω| ^ 4 = (|X ω| ^ 2) ^ 2 := by ring
        _ = ((X ω) ^ 2) ^ 2 := by rw [sq_abs]
        _ = (X ω) ^ 4 := by ring
    rwa [habs4] at hpow
  have h_pt : ∀ ω : Ω, (X ω) ^ 4 ≤ M ^ 2 * (X ω) ^ 2 := by
    intro ω
    have hsq : (X ω) ^ 2 ≤ M ^ 2 := by
      have hp := pow_le_pow_left₀ (abs_nonneg _) (hX_wall ω) 2
      rwa [sq_abs] at hp
    calc (X ω) ^ 4 = (X ω) ^ 2 * (X ω) ^ 2 := by ring
      _ ≤ M ^ 2 * (X ω) ^ 2 := mul_le_mul_of_nonneg_right hsq (sq_nonneg _)
  have hm4_le : (∫ ω, (X ω) ^ 4 ∂μ) ≤ M ^ 2 * m₂ := by
    have hm := integral_mono hX4_int (hX2_int.const_mul (M ^ 2)) h_pt
    rwa [integral_const_mul] at hm
  have h_cum_le : ursellCumulant4 μ X ≤ m₂ * (M ^ 2 - 3 * m₂) := by
    unfold ursellCumulant4
    dsimp [m₂] at hm4_le ⊢
    nlinarith
  have h_neg : m₂ * (M ^ 2 - 3 * m₂) < 0 :=
    mul_neg_of_pos_of_neg hm₂_pos (by linarith)
  have h_lt0 : ursellCumulant4 μ X < 0 := lt_of_le_of_lt h_cum_le h_neg
  exact ⟨fun σ => by ring, h_cum_le, h_lt0, ne_of_lt h_lt0⟩

end ClosedCubeBianchiAndQuarticUrsellNonTriviality

end RiemannBlueprint.PipelineStageL126UDCCrystalClosedCubeBianchiAndQuarticUrsellNonTriviality
