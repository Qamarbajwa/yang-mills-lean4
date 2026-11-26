import RiemannBlueprint.PipelineStageL110UDCContinuousHaarYM188Hypothesis41UnificationAndRung5Isolator

/-!
Pipeline Stage L111 — Hop 104 (Rung 5A / Contract C114): 4D Isoperimetric `R^3 / R^4` Boundary Collar
Cancellation, Concrete Mesoscopic `R^4` Cube Locality on `Site4D L` (`L >= R + 2`), and Unconditional
DLR-Uniform Exponential Local-Cube Peierls Suppression (`hpExp` of `YM188`) on `wilsonHaar4D L G`.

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

namespace RiemannBlueprint.PipelineStageL111UDCRung5A4DIsoperimetricCollarAndUniformDLRPeierls

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL103UDCProductHaarFactorizationAndUniformFreeEnergy
open RiemannBlueprint.PipelineStageL109UDC4DLocalCellHaarDisintegrationTranslationAndBlockPeierls

section Rung5AIsoperimetricDLRPeierls

/-- 1. EXACT 4D ISOPERIMETRIC POLYNOMIAL IDENTITY & EXPLICIT MESOSCOPIC RADIUS `R(eps)`:
       (a) For every `R : R`, `(R + 1)^4 - (R - 1)^4 = 8 * R^3 + 8 * R` (`O(R^3)` collar vs `R^4` core).
       (b) For every `eps > 0`, choosing `R := Nat.ceil (1024 / eps) + 2` (**completely independent of `L`!**)
           satisfies `2 <= R` and crushes worst-case boundary collar defect `32 * ((R+1)^4 - (R-1)^4)`
           below `4 * (R - 1)^4 * eps` (`1/4` of the interior large-field threshold `16 * (R - 1)^4 * eps`)! -/
theorem isoperimetric_4d_collar_subordinate_exists_R
    (ε : ℝ) (hε : 0 < ε) :
    (∀ R_r : ℝ, (R_r + 1) ^ 4 - (R_r - 1) ^ 4 = 8 * R_r ^ 3 + 8 * R_r) ∧
    ∃ R : ℕ, 2 ≤ R ∧
      32 * (((R : ℝ) + 1) ^ 4 - ((R : ℝ) - 1) ^ 4) ≤ 4 * (((R : ℝ) - 1) ^ 4) * ε := by
  have h_poly : ∀ R_r : ℝ, (R_r + 1) ^ 4 - (R_r - 1) ^ 4 = 8 * R_r ^ 3 + 8 * R_r := by
    intro R_r; ring
  let K : ℕ := Nat.ceil (1024 / ε)
  let R : ℕ := K + 2
  have hR_ge2 : 2 ≤ R := by omega
  refine ⟨h_poly, R, hR_ge2, ?_⟩
  let M : ℝ := (R : ℝ) - 1
  have hM_eq : M = (K : ℝ) + 1 := by
    dsimp [M, R]
    push_cast
    ring
  have hM_ge1 : 1 ≤ M := by
    rw [hM_eq]
    have hK0 : (0 : ℝ) ≤ (K : ℝ) := Nat.cast_nonneg K
    linarith
  have hK_ge : 1024 / ε ≤ (K : ℝ) := Nat.le_ceil (1024 / ε)
  have hM_gt : 1024 / ε ≤ M := by linarith
  have h1024_le : 1024 ≤ M * ε := (div_le_iff₀ hε).mp hM_gt
  have hR_le_2M : (R : ℝ) ≤ 2 * M := by
    have hR_M : (R : ℝ) = M + 1 := by dsimp [M]; ring
    linarith
  have hR_nonneg : (0 : ℝ) ≤ (R : ℝ) := Nat.cast_nonneg R
  have hR3_le : (R : ℝ) ^ 3 ≤ 8 * M ^ 3 := by
    have hp := pow_le_pow_left₀ hR_nonneg hR_le_2M 3
    linarith [show (2 * M) ^ 3 = 8 * M ^ 3 by ring]
  have hM_le_M3 : M ≤ M ^ 3 := by
    have hM2 : 1 ≤ M ^ 2 := by nlinarith
    nlinarith
  have hR_le_8M3 : (R : ℝ) ≤ 8 * M ^ 3 := by linarith
  have h_collar_le_M3 : 32 * (((R : ℝ) + 1) ^ 4 - ((R : ℝ) - 1) ^ 4) ≤ 4096 * M ^ 3 := by
    rw [h_poly (R : ℝ)]
    linarith
  have hM3_nonneg : 0 ≤ M ^ 3 := by positivity
  have h_step : 4096 * M ^ 3 ≤ 4 * (M ^ 4) * ε := by
    have hm := mul_le_mul_of_nonneg_left h1024_le (mul_nonneg (by norm_num : (0 : ℝ) ≤ 4) hM3_nonneg)
    linarith [show (4 * M ^ 3) * (M * ε) = 4 * (M ^ 4) * ε by ring,
      show (4 * M ^ 3) * 1024 = 4096 * M ^ 3 by ring]
  dsimp [M] at h_step h_collar_le_M3
  linarith

/-- Mesoscopic cube link predicate on `Site4D L`: all 4 site coordinates lie in `{0, ..., R - 1}`. -/
def isMesoscopicCubeLink4D (L R : ℕ) (ℓ : Site4D L × Fin 4) : Prop :=
  ℓ.1.1.val < R ∧ ℓ.1.2.1.val < R ∧ ℓ.1.2.2.1.val < R ∧ ℓ.1.2.2.2.val < R

instance instDecidableIsMesoscopicCubeLink4D (L R : ℕ) :
    DecidablePred (isMesoscopicCubeLink4D L R) := by
  intro ℓ
  unfold isMesoscopicCubeLink4D
  infer_instance

/-- Inner core sites `{0, ..., R - 2}^4` whose anchored plaquettes lie 100% inside `isMesoscopicCubeLink4D L R`. -/
def coreCubeSites4D (L R : ℕ) : Finset (Site4D L) :=
  Finset.univ.filter (fun x : Site4D L =>
    x.1.val < R - 1 ∧ x.2.1.val < R - 1 ∧ x.2.2.1.val < R - 1 ∧ x.2.2.2.val < R - 1)

/-- Touching cube sites (`x_d < R` or `x_d = L - 1`): the ONLY sites whose plaquettes can touch `isMesoscopicCubeLink4D L R`. -/
def touchCubeSites4D (L R : ℕ) : Finset (Site4D L) :=
  Finset.univ.filter (fun x : Site4D L =>
    (x.1.val < R ∨ x.1.val = L - 1) ∧
    (x.2.1.val < R ∨ x.2.1.val = L - 1) ∧
    (x.2.2.1.val < R ∨ x.2.2.1.val = L - 1) ∧
    (x.2.2.2.val < R ∨ x.2.2.2.val = L - 1))

/-- Boundary collar sites `touchCubeSites4D L R \ coreCubeSites4D L R`. -/
def collarCubeSites4D (L R : ℕ) : Finset (Site4D L) :=
  touchCubeSites4D L R \ coreCubeSites4D L R

private lemma card_fin_lt (L k : ℕ) (hk : k ≤ L) :
    (Finset.univ.filter (fun i : Fin L => i.val < k)).card = k := by
  let f : Fin k ↪ Fin L := ⟨fun j => ⟨j.val, Nat.lt_of_lt_of_le j.isLt hk⟩, by
    intro a b h
    ext
    exact Fin.mk.inj h⟩
  have h_eq : Finset.univ.filter (fun i : Fin L => i.val < k) = Finset.univ.map f := by
    ext i
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_map]
    constructor
    · intro hi
      exact ⟨⟨i.val, hi⟩, rfl⟩
    · rintro ⟨j, rfl⟩
      exact j.isLt
  rw [h_eq, Finset.card_map, Finset.card_fin]

private lemma card_fin_touch (L R : ℕ) (hL : R + 2 ≤ L) :
    (Finset.univ.filter (fun i : Fin L => i.val < R ∨ i.val = L - 1)).card = R + 1 := by
  have hRL : R ≤ L := by omega
  have hLpos : 0 < L := by omega
  let lastFin : Fin L := ⟨L - 1, by omega⟩
  have h_eq : Finset.univ.filter (fun i : Fin L => i.val < R ∨ i.val = L - 1) =
      insert lastFin (Finset.univ.filter (fun i : Fin L => i.val < R)) := by
    ext i
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert]
    constructor
    · rintro (hi | hi)
      · exact Or.inr hi
      · left; ext; exact hi
    · rintro (rfl | hi)
      · right; rfl
      · left; exact hi
  have h_not_mem : lastFin ∉ Finset.univ.filter (fun i : Fin L => i.val < R) := by
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, lastFin]
    omega
  rw [h_eq, Finset.card_insert_of_notMem h_not_mem, card_fin_lt L R hRL]

/-- 2. EXACT MESOSCOPIC CUBE CARDINALITIES & LINK-LOCALITY THEOREM (`L >= R + 2`):
       For every `R >= 2` and every 4D torus size `L >= R + 2`:
       (a) `coreCubeSites4D L R` has `(R - 1)^4` sites and `collarCubeSites4D L R` has `(R + 1)^4 - (R - 1)^4` sites;
       (b) `Fintype.card {ℓ // isMesoscopicCubeLink4D L R ℓ} = 4 * R^4` (**completely independent of `L`!**);
       (c) Every plaquette anchored in `coreCubeSites4D L R` evaluates ONLY links inside `isMesoscopicCubeLink4D L R`;
       (d) Every plaquette anchored outside `touchCubeSites4D L R` evaluates ONLY exterior links (`¬ isMesoscopicCubeLink4D L R`)! -/
theorem mesoscopicCube4D_cardinalities_and_locality
    (G : Type*) [Group G] (L R : ℕ) [NeZero L] (hR : 2 ≤ R) (hL : R + 2 ≤ L) :
    (coreCubeSites4D L R).card = (R - 1) ^ 4 ∧
    (collarCubeSites4D L R).card = (R + 1) ^ 4 - (R - 1) ^ 4 ∧
    Fintype.card {ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} = 4 * (R ^ 4) ∧
    (∀ x ∈ coreCubeSites4D L R, ∀ μ ν : Fin 4,
      isMesoscopicCubeLink4D L R (x, μ) ∧
      isMesoscopicCubeLink4D L R (shiftSite4D L x μ, ν) ∧
      isMesoscopicCubeLink4D L R (shiftSite4D L x ν, μ) ∧
      isMesoscopicCubeLink4D L R (x, ν)) ∧
    (∀ x ∉ touchCubeSites4D L R, ∀ (ω₁ ω₂ : GaugeField4D L G),
      (∀ ℓ : Site4D L × Fin 4, ¬ isMesoscopicCubeLink4D L R ℓ → ω₁ ℓ = ω₂ ℓ) →
      ∀ μ ν : Fin 4, plaquetteHolonomy4D L ω₁ x μ ν = plaquetteHolonomy4D L ω₂ x μ ν) := by
  have hRm1_le : R - 1 ≤ L := by omega
  have hR_le : R ≤ L := by omega
  -- (a) Cardinalities of `coreCubeSites4D` and `touchCubeSites4D` via 4-fold `Finset.product`
  let S_core1 := Finset.univ.filter (fun i : Fin L => i.val < R - 1)
  have h_core_prod : coreCubeSites4D L R = S_core1 ×ˢ (S_core1 ×ˢ (S_core1 ×ˢ S_core1)) := by
    ext ⟨x0, x1, x2, x3⟩
    simp [coreCubeSites4D, S_core1]
  have h_card_core : (coreCubeSites4D L R).card = (R - 1) ^ 4 := by
    rw [h_core_prod, Finset.card_product, Finset.card_product, Finset.card_product,
        card_fin_lt L (R - 1) hRm1_le]
    ring
  let S_touch1 := Finset.univ.filter (fun i : Fin L => i.val < R ∨ i.val = L - 1)
  have h_touch_prod : touchCubeSites4D L R = S_touch1 ×ˢ (S_touch1 ×ˢ (S_touch1 ×ˢ S_touch1)) := by
    ext ⟨x0, x1, x2, x3⟩
    simp [touchCubeSites4D, S_touch1]
  have h_card_touch : (touchCubeSites4D L R).card = (R + 1) ^ 4 := by
    rw [h_touch_prod, Finset.card_product, Finset.card_product, Finset.card_product,
        card_fin_touch L R hL]
    ring
  have h_sub_ct : coreCubeSites4D L R ⊆ touchCubeSites4D L R := by
    intro x hx
    simp only [coreCubeSites4D, Finset.mem_filter, Finset.mem_univ, true_and] at hx
    simp only [touchCubeSites4D, Finset.mem_filter, Finset.mem_univ, true_and]
    omega
  have h_card_collar : (collarCubeSites4D L R).card = (R + 1) ^ 4 - (R - 1) ^ 4 := by
    unfold collarCubeSites4D
    rw [Finset.card_sdiff, Finset.inter_eq_left.mpr h_sub_ct, h_card_touch, h_card_core]
  -- (b) Link cardinality `4 * R^4`
  let S_cube1 := Finset.univ.filter (fun i : Fin L => i.val < R)
  have h_card_links : Fintype.card {ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} = 4 * (R ^ 4) := by
    rw [Fintype.card_subtype]
    have h_lprod : Finset.univ.filter (isMesoscopicCubeLink4D L R) =
        (S_cube1 ×ˢ (S_cube1 ×ˢ (S_cube1 ×ˢ S_cube1))) ×ˢ (Finset.univ : Finset (Fin 4)) := by
      ext ⟨⟨x0, x1, x2, x3⟩, d⟩
      simp [isMesoscopicCubeLink4D, S_cube1]
    rw [h_lprod, Finset.card_product, Finset.card_product, Finset.card_product, Finset.card_product,
        card_fin_lt L R hR_le, Finset.card_fin]
    ring
  -- (c) Core plaquettes lie inside `isMesoscopicCubeLink4D L R`
  have h_step_lt : ∀ i : Fin L, i.val < R - 1 → (i.val + 1) % L < R := by
    intro i hi
    have hltL : i.val + 1 < L := by omega
    rw [Nat.mod_eq_of_lt hltL]
    omega
  have h_core_in : ∀ x ∈ coreCubeSites4D L R, ∀ μ ν : Fin 4,
      isMesoscopicCubeLink4D L R (x, μ) ∧
      isMesoscopicCubeLink4D L R (shiftSite4D L x μ, ν) ∧
      isMesoscopicCubeLink4D L R (shiftSite4D L x ν, μ) ∧
      isMesoscopicCubeLink4D L R (x, ν) := by
    intro ⟨x0, x1, x2, x3⟩ hx μ ν
    simp only [coreCubeSites4D, Finset.mem_filter, Finset.mem_univ, true_and] at hx
    have hx_cube : isMesoscopicCubeLink4D L R ((x0, x1, x2, x3), μ) := by
      dsimp [isMesoscopicCubeLink4D]; omega
    have hx_cube2 : isMesoscopicCubeLink4D L R ((x0, x1, x2, x3), ν) := by
      dsimp [isMesoscopicCubeLink4D]; omega
    have h_sh : ∀ d : Fin 4, ∀ e : Fin 4,
        isMesoscopicCubeLink4D L R (shiftSite4D L (x0, x1, x2, x3) d, e) := by
      intro d e
      fin_cases d <;>
        simp only [shiftSite4D, isMesoscopicCubeLink4D] <;>
        exact ⟨by first | exact h_step_lt _ hx.1 | omega,
               by first | exact h_step_lt _ hx.2.1 | omega,
               by first | exact h_step_lt _ hx.2.2.1 | omega,
               by first | exact h_step_lt _ hx.2.2.2 | omega⟩
    exact ⟨hx_cube, h_sh μ ν, h_sh ν μ, hx_cube2⟩
  -- (d) Exterior plaquettes outside `touchCubeSites4D L R` use ONLY `¬ isMesoscopicCubeLink4D L R`
  have h_step_back : ∀ i : Fin L, (i.val + 1) % L < R → i.val < R ∨ i.val = L - 1 := by
    intro i hmod
    have hiL := i.isLt
    by_cases hlast : i.val = L - 1
    · exact Or.inr hlast
    · left
      have hltL : i.val + 1 < L := by omega
      rw [Nat.mod_eq_of_lt hltL] at hmod
      omega
  have h_ext_plaq : ∀ x ∉ touchCubeSites4D L R, ∀ (ω₁ ω₂ : GaugeField4D L G),
      (∀ ℓ : Site4D L × Fin 4, ¬ isMesoscopicCubeLink4D L R ℓ → ω₁ ℓ = ω₂ ℓ) →
      ∀ μ ν : Fin 4, plaquetteHolonomy4D L ω₁ x μ ν = plaquetteHolonomy4D L ω₂ x μ ν := by
    intro ⟨x0, x1, x2, x3⟩ hx_not ω₁ ω₂ h_ext μ ν
    have hx_not_cube : ∀ e : Fin 4, ¬ isMesoscopicCubeLink4D L R ((x0, x1, x2, x3), e) := by
      intro e hc
      apply hx_not
      simp only [isMesoscopicCubeLink4D] at hc
      simp only [touchCubeSites4D, Finset.mem_filter, Finset.mem_univ, true_and]
      exact ⟨Or.inl hc.1, Or.inl hc.2.1, Or.inl hc.2.2.1, Or.inl hc.2.2.2⟩
    have hsh_not_cube : ∀ d e : Fin 4, ¬ isMesoscopicCubeLink4D L R (shiftSite4D L (x0, x1, x2, x3) d, e) := by
      intro d e hc
      apply hx_not
      simp only [touchCubeSites4D, Finset.mem_filter, Finset.mem_univ, true_and]
      fin_cases d
      · simp only [shiftSite4D, isMesoscopicCubeLink4D] at hc
        exact ⟨h_step_back x0 hc.1, Or.inl hc.2.1, Or.inl hc.2.2.1, Or.inl hc.2.2.2⟩
      · simp only [shiftSite4D, isMesoscopicCubeLink4D] at hc
        exact ⟨Or.inl hc.1, h_step_back x1 hc.2.1, Or.inl hc.2.2.1, Or.inl hc.2.2.2⟩
      · simp only [shiftSite4D, isMesoscopicCubeLink4D] at hc
        exact ⟨Or.inl hc.1, Or.inl hc.2.1, h_step_back x2 hc.2.2.1, Or.inl hc.2.2.2⟩
      · simp only [shiftSite4D, isMesoscopicCubeLink4D] at hc
        exact ⟨Or.inl hc.1, Or.inl hc.2.1, Or.inl hc.2.2.1, h_step_back x3 hc.2.2.2⟩
    unfold plaquetteHolonomy4D
    rw [h_ext _ (hx_not_cube μ), h_ext _ (hsh_not_cube μ ν),
        h_ext _ (hsh_not_cube ν μ), h_ext _ (hx_not_cube ν)]
  exact ⟨h_card_core, h_card_collar, h_card_links, h_core_in, h_ext_plaq⟩

/-- 3. UNCONDITIONAL DLR-UNIFORM EXPONENTIAL LOCAL-CUBE PEIERLS BOUND (`hpExp` OF `YM188`):
       For EVERY normalized continuous class character `χ : G → ℝ` and EVERY `ε > 0`, there exist
       EXPLICIT `L`-INDEPENDENT constants `R >= 2`, `σ_lg > 0`, and `β_DLR >= 0` (`σ_lg = 4 * (R-1)^4 * ε`)
       such that SIMULTANEOUSLY FOR ALL `β >= β_DLR`, ALL 4D torus sizes `L >= R + 2` (`L -> infty`),
       AND ALL exterior boundary gauge configurations `ω_ext`:
       (a) Conditional DLR probability on `coreCubeSites4D L R` obeys `P_{L, β}(S_core >= 16*(R-1)^4*ε | ω_ext) <= exp(-σ_lg * β)`!
       (b) Unconditional marginal local-cube probability `wilsonLocalBlockLargeFieldProb4D` obeys:
             `wilsonLocalBlockLargeFieldProb4D L G χ β (coreCubeSites4D L R) (16 * (R - 1)^4 * ε) <= exp(-σ_lg * β)`
           discharging `hpExp` of `YM188` (`Hypothesis 4.1`) UNCONDITIONALLY on `wilsonHaar4D L G`! -/
theorem wilsonLocalCube_dlr_exponential_peierls_uniform_in_L_and_ext
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_ge_neg_one : ∀ u : G, -1 ≤ χ u)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (ε : ℝ) (hε : 0 < ε) :
    ∃ (R : ℕ) (σ_lg β_DLR : ℝ), 2 ≤ R ∧ 0 < σ_lg ∧ 0 ≤ β_DLR ∧
      σ_lg = 4 * (((R : ℝ) - 1) ^ 4) * ε ∧
      (∀ (β : ℝ), β_DLR ≤ β → ∀ (L : ℕ) [NeZero L], R + 2 ≤ L →
        (∀ (ω_ext : {ℓ : Site4D L × Fin 4 // ¬ isMesoscopicCubeLink4D L R ℓ} → G),
          let e_dlr := MeasurableEquiv.piEquivPiSubtypeProd (fun _ : Site4D L × Fin 4 => G) (isMesoscopicCubeLink4D L R)
          let μ_loc := Measure.pi (fun _ : {ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} => haarSingleLink G)
          let mkCfg := fun (u : {ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} → G) => e_dlr.symm (u, ω_ext)
          let S_touch := wilsonBlockDefect4D L χ (touchCubeSites4D L R)
          let E_core : Set ({ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} → G) :=
            {u | 16 * (((R : ℝ) - 1) ^ 4) * ε ≤ wilsonBlockDefect4D L χ (coreCubeSites4D L R) (mkCfg u)}
          (∫ u in E_core, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc) /
            (∫ u, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc) ≤ Real.exp (-(σ_lg * β))) ∧
        wilsonLocalBlockLargeFieldProb4D L G χ β (coreCubeSites4D L R)
          (16 * (((R : ℝ) - 1) ^ 4) * ε) ≤ Real.exp (-(σ_lg * β))) := by
  obtain ⟨_, R, hR_ge2, h_iso⟩ := isoperimetric_4d_collar_subordinate_exists_R ε hε
  have hRm1_pos : (0 : ℝ) < (R : ℝ) - 1 := by
    have hR2 : (2 : ℝ) ≤ (R : ℝ) := by exact_mod_cast hR_ge2
    linarith
  have hM4_pos : (0 : ℝ) < ((R : ℝ) - 1) ^ 4 := by positivity
  let σ_lg : ℝ := 4 * (((R : ℝ) - 1) ^ 4) * ε
  have hσ_pos : 0 < σ_lg := by dsimp [σ_lg]; positivity
  -- Single-link open ball `V` with plaquette defect `< ε / 4` (`p_V = μ_G(V) > 0`, independent of `L`!)
  obtain ⟨V, hV_open, _, hp_pos, hp_le1, hV_plaq⟩ :=
    exists_singleLink_open_ball_plaquette_defect_lt G χ hχ_cont hχ_one (ε / 4) (by linarith)
  let p_V := (haarSingleLink G).real V
  let N_links : ℕ := 4 * (R ^ 4)
  have hp_pow_pos : 0 < p_V ^ N_links := pow_pos hp_pos N_links
  have hp_pow_le1 : p_V ^ N_links ≤ 1 := pow_le_one₀ (le_of_lt hp_pos) hp_le1
  let C_ent : ℝ := -Real.log (p_V ^ N_links)
  have hC_nonneg : 0 ≤ C_ent := by
    dsimp [C_ent]
    have hl := Real.log_nonpos (le_of_lt hp_pow_pos) hp_pow_le1
    linarith
  let β_DLR : ℝ := C_ent / σ_lg
  have hβ_DLR_nonneg : 0 ≤ β_DLR := div_nonneg hC_nonneg (le_of_lt hσ_pos)
  refine ⟨R, σ_lg, β_DLR, hR_ge2, hσ_pos, hβ_DLR_nonneg, rfl, ?_⟩
  intro β hβ L _ hL
  have hβ0 : 0 ≤ β := le_trans hβ_DLR_nonneg hβ
  have h_cube := mesoscopicCube4D_cardinalities_and_locality G L R hR_ge2 hL
  let e_dlr := MeasurableEquiv.piEquivPiSubtypeProd (fun _ : Site4D L × Fin 4 => G) (isMesoscopicCubeLink4D L R)
  let μ_loc := Measure.pi (fun _ : {ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} => haarSingleLink G)
  let μ_ext := Measure.pi (fun _ : {ℓ : Site4D L × Fin 4 // ¬ isMesoscopicCubeLink4D L R ℓ} => haarSingleLink G)
  have hμ_loc_prob : IsProbabilityMeasure μ_loc := MeasureTheory.Measure.pi.instIsProbabilityMeasure _
  have h_sub_ct : coreCubeSites4D L R ⊆ touchCubeSites4D L R := by
    intro x hx
    simp only [coreCubeSites4D, Finset.mem_filter, Finset.mem_univ, true_and] at hx
    simp only [touchCubeSites4D, Finset.mem_filter, Finset.mem_univ, true_and]
    omega
  have h_touch_split : ∀ ω : GaugeField4D L G,
      wilsonBlockDefect4D L χ (touchCubeSites4D L R) ω =
        wilsonBlockDefect4D L χ (coreCubeSites4D L R) ω +
        wilsonBlockDefect4D L χ (collarCubeSites4D L R) ω := by
    intro ω
    unfold wilsonBlockDefect4D collarCubeSites4D
    rw [← Finset.sum_union (Finset.disjoint_sdiff), Finset.union_sdiff_of_subset h_sub_ct]
  -- Conditional DLR bound for EVERY `ω_ext`!
  have h_cond_all : ∀ (ω_ext : {ℓ : Site4D L × Fin 4 // ¬ isMesoscopicCubeLink4D L R ℓ} → G),
      let mkCfg := fun (u : {ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} → G) => e_dlr.symm (u, ω_ext)
      let S_touch := wilsonBlockDefect4D L χ (touchCubeSites4D L R)
      let E_core : Set ({ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} → G) :=
        {u | 16 * (((R : ℝ) - 1) ^ 4) * ε ≤ wilsonBlockDefect4D L χ (coreCubeSites4D L R) (mkCfg u)}
      (∫ u in E_core, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc) ≤
        Real.exp (-(σ_lg * β)) * (∫ u, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc) ∧
      0 < (∫ u, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc) := by
    intro ω_ext mkCfg S_touch E_core
    have h_mk_cont : Continuous mkCfg := by
      refine continuous_pi (fun ℓ => ?_)
      by_cases h : isMesoscopicCubeLink4D L R ℓ
      · have heq : (fun u => mkCfg u ℓ) = (fun u => u ⟨ℓ, h⟩) := by
          funext u
          dsimp [mkCfg, e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
          simp [Equiv.piEquivPiSubtypeProd, h]
        rw [heq]
        exact continuous_apply _
      · have heq : (fun u => mkCfg u ℓ) = (fun _ => ω_ext ⟨ℓ, h⟩) := by
          funext u
          dsimp [mkCfg, e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
          simp [Equiv.piEquivPiSubtypeProd, h]
        rw [heq]
        exact continuous_const
    have hSt_cont : Continuous (fun u => S_touch (mkCfg u)) :=
      (continuous_wilsonBlockDefect4D L G χ hχ_cont (touchCubeSites4D L R)).comp h_mk_cont
    have hw_loc_int : Integrable (fun u => Real.exp (-(β * S_touch (mkCfg u)))) μ_loc :=
      (Real.continuous_exp.comp ((continuous_const.mul hSt_cont).neg)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    -- Small-ball `B_loc := Set.univ.pi (fun _ => V)` inside `μ_loc`
    let B_loc : Set ({ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} → G) :=
      Set.univ.pi (fun _ => V)
    have hB_open : IsOpen B_loc := isOpen_set_pi Set.finite_univ (fun _ _ => hV_open)
    have hB_meas_eq : μ_loc.real B_loc = p_V ^ N_links := by
      dsimp [μ_loc, B_loc, p_V, N_links]
      rw [Measure.real, Measure.pi_pi, Finset.prod_const, Finset.card_univ, h_cube.2.2.1, ENNReal.toReal_pow]
      rfl
    -- On `B_loc`, `S_touch (mkCfg u) <= 8 * (R - 1)^4 * ε = 2 * σ_lg`!
    have h_on_Bloc : ∀ u ∈ B_loc, S_touch (mkCfg u) ≤ 2 * σ_lg := by
      intro u hu
      dsimp [S_touch]
      rw [h_touch_split (mkCfg u)]
      have h_core_le : wilsonBlockDefect4D L χ (coreCubeSites4D L R) (mkCfg u) ≤ 4 * (((R : ℝ) - 1) ^ 4) * ε := by
        have h_site_le : ∀ x ∈ coreCubeSites4D L R, wilsonSiteDefect4D L χ x (mkCfg u) ≤ 4 * ε := by
          intro x hx
          unfold wilsonSiteDefect4D
          have h_p_le : ∀ μ ν : Fin 4, 1 - χ (plaquetteHolonomy4D L (mkCfg u) x μ ν) ≤ ε / 4 := by
            intro μ ν
            have hloc := h_cube.2.2.2.1 x hx μ ν
            have hm1 : mkCfg u (x, μ) ∈ V := by
              have hval : mkCfg u (x, μ) = u ⟨(x, μ), hloc.1⟩ := by
                dsimp [mkCfg, e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
                simp [Equiv.piEquivPiSubtypeProd, hloc.1]
              rw [hval]; exact hu ⟨(x, μ), hloc.1⟩ (Set.mem_univ _)
            have hm2 : mkCfg u (shiftSite4D L x μ, ν) ∈ V := by
              have hval : mkCfg u (shiftSite4D L x μ, ν) = u ⟨(shiftSite4D L x μ, ν), hloc.2.1⟩ := by
                dsimp [mkCfg, e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
                simp [Equiv.piEquivPiSubtypeProd, hloc.2.1]
              rw [hval]; exact hu ⟨(shiftSite4D L x μ, ν), hloc.2.1⟩ (Set.mem_univ _)
            have hm3 : mkCfg u (shiftSite4D L x ν, μ) ∈ V := by
              have hval : mkCfg u (shiftSite4D L x ν, μ) = u ⟨(shiftSite4D L x ν, μ), hloc.2.2.1⟩ := by
                dsimp [mkCfg, e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
                simp [Equiv.piEquivPiSubtypeProd, hloc.2.2.1]
              rw [hval]; exact hu ⟨(shiftSite4D L x ν, μ), hloc.2.2.1⟩ (Set.mem_univ _)
            have hm4 : mkCfg u (x, ν) ∈ V := by
              have hval : mkCfg u (x, ν) = u ⟨(x, ν), hloc.2.2.2⟩ := by
                dsimp [mkCfg, e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
                simp [Equiv.piEquivPiSubtypeProd, hloc.2.2.2]
              rw [hval]; exact hu ⟨(x, ν), hloc.2.2.2⟩ (Set.mem_univ _)
            exact le_of_lt (hV_plaq _ _ _ _ hm1 hm2 hm3 hm4)
          have hsum1 := Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4))) (fun μ _ =>
            Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4))) (fun ν _ => h_p_le μ ν))
          simp only [Finset.sum_const, Finset.card_fin, nsmul_eq_mul] at hsum1
          linarith
        unfold wilsonBlockDefect4D
        have hsum_c := Finset.sum_le_sum h_site_le
        rw [Finset.sum_const, h_cube.1, nsmul_eq_mul] at hsum_c
        have hcast : (((R - 1) ^ 4 : ℕ) : ℝ) = ((R : ℝ) - 1) ^ 4 := by
          have hR1 : 1 ≤ R := by omega
          simp [Nat.cast_sub hR1]
        rw [hcast] at hsum_c
        linarith
      have h_col_le : wilsonBlockDefect4D L χ (collarCubeSites4D L R) (mkCfg u) ≤ 4 * (((R : ℝ) - 1) ^ 4) * ε := by
        have h_site32 : ∀ x ∈ collarCubeSites4D L R, wilsonSiteDefect4D L χ x (mkCfg u) ≤ 32 := by
          intro x _
          unfold wilsonSiteDefect4D
          have h_p2 : ∀ μ ν : Fin 4, 1 - χ (plaquetteHolonomy4D L (mkCfg u) x μ ν) ≤ 2 :=
            fun μ ν => by linarith [hχ_ge_neg_one (plaquetteHolonomy4D L (mkCfg u) x μ ν)]
          have hs := Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4))) (fun μ _ =>
            Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4))) (fun ν _ => h_p2 μ ν))
          simp only [Finset.sum_const, Finset.card_fin, nsmul_eq_mul] at hs
          push_cast at hs
          linarith
        unfold wilsonBlockDefect4D
        have hsum_col := Finset.sum_le_sum h_site32
        rw [Finset.sum_const, h_cube.2.1, nsmul_eq_mul] at hsum_col
        have hle_pow : (R - 1) ^ 4 ≤ (R + 1) ^ 4 := Nat.pow_le_pow_left (by omega) 4
        have hcast_col : (((R + 1) ^ 4 - (R - 1) ^ 4 : ℕ) : ℝ) = ((R : ℝ) + 1) ^ 4 - ((R : ℝ) - 1) ^ 4 := by
          have hR1 : 1 ≤ R := by omega
          rw [Nat.cast_sub hle_pow]
          simp [Nat.cast_sub hR1]
        rw [hcast_col] at hsum_col
        linarith [h_iso]
      dsimp [σ_lg]
      linarith
    -- Denominator lower bound: `Z_loc >= p_V^{N_links} * exp(-2 * β * σ_lg) > 0`
    have h_den_lb : (p_V ^ N_links) * Real.exp (-(2 * β * σ_lg)) ≤
        ∫ u, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc := by
      have h_pt : ∀ u ∈ B_loc, Real.exp (-(2 * β * σ_lg)) ≤ Real.exp (-(β * S_touch (mkCfg u))) := by
        intro u hu
        apply Real.exp_le_exp.mpr
        have hb := mul_le_mul_of_nonneg_left (h_on_Bloc u hu) hβ0
        linarith
      have h_set_lb := setIntegral_mono_on (integrableOn_const (hs := measure_ne_top μ_loc B_loc))
        hw_loc_int.integrableOn hB_open.measurableSet h_pt
      rw [setIntegral_const, smul_eq_mul, hB_meas_eq] at h_set_lb
      have h_le_full := setIntegral_le_integral (s := B_loc) hw_loc_int
        (Filter.Eventually.of_forall (fun _ => le_of_lt (Real.exp_pos _)))
      linarith
    have h_den_pos : 0 < ∫ u, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc :=
      lt_of_lt_of_le (mul_pos hp_pow_pos (Real.exp_pos _)) h_den_lb
    -- Numerator upper bound on `E_core`: `S_touch >= S_core >= 4 * σ_lg`, so `num <= exp(-4 * β * σ_lg)`!
    have hEc_closed : IsClosed E_core :=
      isClosed_Ici.preimage ((continuous_wilsonBlockDefect4D L G χ hχ_cont (coreCubeSites4D L R)).comp h_mk_cont)
    have h_num_ub : (∫ u in E_core, Real.exp (-(β * S_touch (mkCfg u))) ∂μ_loc) ≤
        Real.exp (-(4 * β * σ_lg)) := by
      have h_pt_ub : ∀ u ∈ E_core, Real.exp (-(β * S_touch (mkCfg u))) ≤ Real.exp (-(4 * β * σ_lg)) := by
        intro u hu
        apply Real.exp_le_exp.mpr
        have hcol_nonneg := wilsonBlockDefect4D_nonneg L χ hχ_le_one (collarCubeSites4D L R) (mkCfg u)
        have hst_ge : 4 * σ_lg ≤ S_touch (mkCfg u) := by
          dsimp [S_touch]
          rw [h_touch_split (mkCfg u)]
          have hu_le : 16 * (((R : ℝ) - 1) ^ 4) * ε ≤ wilsonBlockDefect4D L χ (coreCubeSites4D L R) (mkCfg u) := hu
          dsimp [σ_lg]
          linarith
        have hm := mul_le_mul_of_nonneg_left hst_ge hβ0
        linarith
      have h_mono := setIntegral_mono_on hw_loc_int.integrableOn
        (integrableOn_const (hs := measure_ne_top μ_loc E_core)) hEc_closed.measurableSet h_pt_ub
      rw [setIntegral_const, smul_eq_mul] at h_mono
      have h_meas_le1 : μ_loc.real E_core ≤ 1 := by
        rw [Measure.real]
        have hsub : μ_loc E_core ≤ μ_loc Set.univ := measure_mono (Set.subset_univ E_core)
        rw [measure_univ] at hsub
        exact ENNReal.toReal_le_of_le_ofReal zero_le_one (by simpa using hsub)
      have h_mul1 := mul_le_mul_of_nonneg_right h_meas_le1 (le_of_lt (Real.exp_pos (-(4 * β * σ_lg))))
      linarith
    -- Entropy absorption for `β >= β_DLR = C_ent / σ_lg`: `exp(-4 β σ_lg) <= exp(-σ_lg β) * p_V^{N_links} * exp(-2 β σ_lg)`!
    have h_ent_le : C_ent ≤ σ_lg * β := by
      have hm := mul_le_mul_of_nonneg_left hβ (le_of_lt hσ_pos)
      have hc : σ_lg * β_DLR = C_ent := by
        dsimp [β_DLR]
        field_simp [ne_of_gt hσ_pos]
      linarith
    have h_exp_ent : Real.exp (-C_ent) = p_V ^ N_links := by
      dsimp [C_ent]
      rw [neg_neg, Real.exp_log hp_pow_pos]
    have h_chain : Real.exp (-(4 * β * σ_lg)) ≤
        Real.exp (-(σ_lg * β)) * ((p_V ^ N_links) * Real.exp (-(2 * β * σ_lg))) := by
      rw [← h_exp_ent, ← Real.exp_add, ← Real.exp_add]
      apply Real.exp_le_exp.mpr
      linarith
    have h_rhs_le := mul_le_mul_of_nonneg_left h_den_lb (le_of_lt (Real.exp_pos (-(σ_lg * β))))
    exact ⟨le_trans h_num_ub (le_trans h_chain h_rhs_le), h_den_pos⟩
  refine ⟨fun ω_ext => ?_, ?_⟩
  · have hc := h_cond_all ω_ext
    exact (div_le_iff₀ hc.2).mpr hc.1
  · -- Global marginal bound by disintegrating `wilsonHaar4D L G` via `e_dlr` and integrating `h_cond_all` over `ω_ext`!
    let S_touch := wilsonBlockDefect4D L χ (touchCubeSites4D L R)
    let S_rest := wilsonBlockDefect4D L χ (Finset.univ \ touchCubeSites4D L R)
    have h_base_split : ∀ ω : GaugeField4D L G, wilsonBaseDefect4D L χ ω = S_touch ω + S_rest ω := by
      intro ω
      dsimp [S_touch, S_rest]
      unfold wilsonBaseDefect4D wilsonBlockDefect4D wilsonSiteDefect4D
      rw [← Finset.sum_union (Finset.disjoint_sdiff), Finset.union_sdiff_of_subset (Finset.subset_univ _)]
    have h_rest_ext : ∀ ω₁ ω₂ : GaugeField4D L G,
        (∀ ℓ : Site4D L × Fin 4, ¬ isMesoscopicCubeLink4D L R ℓ → ω₁ ℓ = ω₂ ℓ) → S_rest ω₁ = S_rest ω₂ := by
      intro ω₁ ω₂ hext
      dsimp [S_rest]
      unfold wilsonBlockDefect4D wilsonSiteDefect4D
      refine Finset.sum_congr rfl (fun x hx => Finset.sum_congr rfl (fun μ _ =>
        Finset.sum_congr rfl (fun ν _ => ?_)))
      simp only [Finset.mem_sdiff, Finset.mem_univ, true_and] at hx
      rw [h_cube.2.2.2.2 x hx ω₁ ω₂ hext μ ν]
    have h_mp : MeasurePreserving e_dlr (wilsonHaar4D L G) (μ_loc.prod μ_ext) := by
      rw [wilsonHaar4D_eq_pi_singleLink G L]
      exact measurePreserving_piEquivPiSubtypeProd (fun _ : Site4D L × Fin 4 => haarSingleLink G)
        (isMesoscopicCubeLink4D L R)
    let E_glob : Set (GaugeField4D L G) :=
      {ω | 16 * (((R : ℝ) - 1) ^ 4) * ε ≤ wilsonBlockDefect4D L χ (coreCubeSites4D L R) ω}
    have hEg_closed : IsClosed E_glob :=
      isClosed_Ici.preimage (continuous_wilsonBlockDefect4D L G χ hχ_cont (coreCubeSites4D L R))
    have hEg_meas : MeasurableSet E_glob := hEg_closed.measurableSet
    have hw_pair := wilsonBoltzmannWeight4D_integrable L G χ hχ_cont hχ_one hχ_le_one hχ_conj β
    have hZ_pos := (wilsonPartition4D_haar_open_ball_positivity_and_upper_one
      L G χ hχ_cont hχ_one hχ_le_one hχ_conj β 1 hβ0 zero_lt_one).2.2.2
    unfold wilsonLocalBlockLargeFieldProb4D
    apply (div_le_iff₀ hZ_pos).mpr
    change (∫ ω in E_glob, wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G)) ≤
      Real.exp (-(σ_lg * β)) * (∫ ω, wilsonBoltzmannWeight4D L G χ β ω ∂(wilsonHaar4D L G))
    rw [← integral_indicator hEg_meas, ← integral_const_mul]
    let f_lhs : GaugeField4D L G → ℝ := E_glob.indicator (wilsonBoltzmannWeight4D L G χ β)
    let f_rhs : GaugeField4D L G → ℝ := fun ω => Real.exp (-(σ_lg * β)) * wilsonBoltzmannWeight4D L G χ β ω
    have h_lhs_int : Integrable (fun p => f_lhs (e_dlr.symm p)) (μ_loc.prod μ_ext) :=
      (h_mp.symm.integrable_comp_emb e_dlr.symm.measurableEmbedding).mpr (hw_pair.2.indicator hEg_meas)
    have h_rhs_int : Integrable (fun p => f_rhs (e_dlr.symm p)) (μ_loc.prod μ_ext) :=
      (h_mp.symm.integrable_comp_emb e_dlr.symm.measurableEmbedding).mpr (hw_pair.2.const_mul _)
    rw [← h_mp.symm.integral_comp e_dlr.symm.measurableEmbedding f_lhs,
        ← h_mp.symm.integral_comp e_dlr.symm.measurableEmbedding f_rhs,
        integral_prod_symm (fun p => f_lhs (e_dlr.symm p)) h_lhs_int,
        integral_prod_symm (fun p => f_rhs (e_dlr.symm p)) h_rhs_int]
    refine integral_mono h_lhs_int.integral_prod_right h_rhs_int.integral_prod_right (fun ω_ext => ?_)
    let ref_loc : {ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} → G := fun _ => 1
    let W_ext : ℝ := Real.exp (-(β * S_rest (e_dlr.symm (ref_loc, ω_ext))))
    have hW_pos : 0 ≤ W_ext := le_of_lt (Real.exp_pos _)
    have h_w_split : ∀ u, wilsonBoltzmannWeight4D L G χ β (e_dlr.symm (u, ω_ext)) =
        Real.exp (-(β * S_touch (e_dlr.symm (u, ω_ext)))) * W_ext := by
      intro u
      unfold wilsonBoltzmannWeight4D wilsonAction4D
      rw [h_base_split (e_dlr.symm (u, ω_ext))]
      have hre : S_rest (e_dlr.symm (u, ω_ext)) = S_rest (e_dlr.symm (ref_loc, ω_ext)) := by
        apply h_rest_ext
        intro ℓ hnot
        dsimp [e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
        simp [Equiv.piEquivPiSubtypeProd, hnot]
      rw [hre]
      dsimp [W_ext]
      rw [← Real.exp_add]
      congr 1; ring
    let E_core : Set ({ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} → G) :=
      {u | 16 * (((R : ℝ) - 1) ^ 4) * ε ≤ wilsonBlockDefect4D L χ (coreCubeSites4D L R) (e_dlr.symm (u, ω_ext))}
    have h_mk_ext_cont : Continuous (fun u : {ℓ : Site4D L × Fin 4 // isMesoscopicCubeLink4D L R ℓ} → G =>
        e_dlr.symm (u, ω_ext)) := by
      refine continuous_pi (fun ℓ => ?_)
      by_cases h : isMesoscopicCubeLink4D L R ℓ
      · have heq : (fun u => e_dlr.symm (u, ω_ext) ℓ) = (fun u => u ⟨ℓ, h⟩) := by
          funext u
          dsimp [e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
          simp [Equiv.piEquivPiSubtypeProd, h]
        rw [heq]; exact continuous_apply _
      · have heq : (fun u => e_dlr.symm (u, ω_ext) ℓ) = (fun _ => ω_ext ⟨ℓ, h⟩) := by
          funext u
          dsimp [e_dlr, MeasurableEquiv.piEquivPiSubtypeProd]
          simp [Equiv.piEquivPiSubtypeProd, h]
        rw [heq]; exact continuous_const
    have hEc_meas : MeasurableSet E_core :=
      (isClosed_Ici.preimage ((continuous_wilsonBlockDefect4D L G χ hχ_cont (coreCubeSites4D L R)).comp
        h_mk_ext_cont)).measurableSet
    have h_slice_lhs :
        (fun u => f_lhs (e_dlr.symm (u, ω_ext))) =
          (fun u => E_core.indicator (fun v => Real.exp (-(β * S_touch (e_dlr.symm (v, ω_ext))))) u * W_ext) := by
      funext u
      dsimp [f_lhs]
      by_cases hu : u ∈ E_core
      · have hg : e_dlr.symm (u, ω_ext) ∈ E_glob := hu
        simp [hu, hg, h_w_split u]
      · have hg : e_dlr.symm (u, ω_ext) ∉ E_glob := hu
        simp [hu, hg]
    have h_slice_rhs :
        (fun u => f_rhs (e_dlr.symm (u, ω_ext))) =
          (fun u => (Real.exp (-(σ_lg * β)) * Real.exp (-(β * S_touch (e_dlr.symm (u, ω_ext))))) * W_ext) := by
      funext u
      dsimp [f_rhs]
      rw [h_w_split u]
      ring
    rw [h_slice_lhs, h_slice_rhs, integral_mul_const, integral_mul_const,
        integral_indicator hEc_meas, integral_const_mul]
    exact mul_le_mul_of_nonneg_right (h_cond_all ω_ext).1 hW_pos

end Rung5AIsoperimetricDLRPeierls

end RiemannBlueprint.PipelineStageL111UDCRung5A4DIsoperimetricCollarAndUniformDLRPeierls
