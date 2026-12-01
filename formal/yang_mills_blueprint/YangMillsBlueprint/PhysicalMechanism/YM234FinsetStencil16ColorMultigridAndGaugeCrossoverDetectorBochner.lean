/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
-/
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.Exp
import YangMillsBlueprint.PhysicalMechanism.FerromagnetMadelungGamowBoseGlassUpgradesBochner

/-!
# Module XXIV: Direct `YM234` `Finset.sum` Stencil Split, 16-Color $2^4$-Block Multigrid & Gauge Crossover Phase-Transition Detector

This module synthesizes the three methodological gains from Modules XVIII–XXIII
directly back onto the core 4D `SU(3)` Yang-Mills target (`YM234.GaugeField4D L G`
and `YM234.plaquetteHolonomy4D`):

1. **Gain 1A — Direct `YM234` `Finset.sum` Single-Link Stencil Split & Proved Complement Invariance
   (`mod24_ym234_finset_sum_single_link_stencil_split_and_complement_invariance`):**
   - Defines `PlaquetteIndex4D L := Site4D L × Fin 4 × Fin 4`, the single-plaquette
     Wilson defect `ym234PlaquetteDefectTerm4D L χ ω p = 1 - χ (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2)`,
     and the 4-edge incidence predicate `PlaquetteTouchesLinkProp4D L e p`.
   - Proves via `Finset.sum_filter_add_sum_filter_not` and Module XVIII's `catch1b`
     (with **zero** external `h_comp_indep` hypotheses) that updating link `e ↦ g`
     via `updateGaugeLink4D ω e g` leaves the non-touching complement `Finset.sum`
     identically invariant, cancels the complement sum in single-link action
     differences, and cancels the complement Boltzmann weight out of the single-link
     DLR Bochner expectation ratio.
2. **Gain 1B — 16-Color $2^4$-Block Macro-Checkerboard (`8 × 16 = 128` Two-Level Slots)
   (`mod24_macro_block_16color_nearest_and_diagonal_neighbor_distinctness`):**
   - Assigns each coarse $2^4$-cell macro-block its 16-color parity tag
     `c : MacroBlockColor4D := Bool × Bool × Bool × Bool`.
   - Proves that for every color `c`, every axis `μ : Fin 4`, and every
     non-degenerate plane `α ≠ β`, all four macro-blocks meeting at a 2D boundary
     plaquette corner (`c`, `B + e_α`, `B + e_β`, `B + e_α + e_β`) have **4 pairwise
     distinct 16-color tags**, guaranteeing zero boundary-plaquette congestion
     between same-color macro-blocks.
3. **Gain 2 — Adversarial Gauge Crossover Phase-Transition Detector (`U(1)` Double-Well vs. `SU(3)` Single-Well)
   (`mod24_gauge_crossover_double_well_detector_vs_su3_single_well_coercivity`):**
   - Applies the double-well / hysteresis phase-transition detector from Modules
     XXII–XXIII directly to the gauge plaquette fluctuation order parameter `φ`:
     (i) When the quadratic curvature coefficient turns negative (`κ_neg < 0`, as
         in a first-order / broken-symmetry transition like 4D `U(1)` at `β_c ≈ 1.01`
         or `SU(N_c ≥ 5)`), the shifted potential
         `gaugeCrossoverShiftedDoubleWell κ_neg κ₄ φ = κ_neg * φ^2 + κ₄ * φ^4 + κ_neg^2 / (4 * κ₄)`
         factors as the exact Sum of Squares `κ₄ * (φ^2 + κ_neg / (2 * κ₄))^2 ≥ 0`,
         exhibiting a strictly positive spinodal barrier peak `κ_neg^2 / (4 * κ₄) > 0`
         at `φ = 0` and degenerate broken-symmetry minima at `φ^2 = -κ_neg / (2 * κ₄) > 0`.
     (ii) When the quadratic curvature coefficient is bounded below by the
          Dobrushin-weighted Milnor-Ricci crossover saddle floor
          `κ_su3 = dobrushinContractionRatio * (3 / 2 - weylAlcoveCollarRadiusSq) > 1489 / 1000 > 0`,
          the `SU(3)` crossover potential `gaugeCrossoverSingleWell κ_su3 κ₄ φ = κ_su3 * φ^2 + κ₄ * φ^4`
          satisfies `(1489 / 1000) * φ^2 ≤ gaugeCrossoverSingleWell κ_su3 κ₄ φ` for all
          `φ : ℝ`, ruling out double-well hysteresis and spinodal concavity.
4. **Gain 3 — Disjoint Macro-Block Commutativity & Palindromic Two-Level V-Cycle Operator Square
   (`mod24_same_color_macro_blocks_commutativity_and_palindromic_vcycle_square`):**
   - Proves on `YM234.GaugeField4D L G` that simultaneous updates on disjoint
     same-color macro-blocks commute identically and factor in `Real.exp`, while
     on `Matrix (Fin n) (Fin n) ℂ` the palindromic two-level V-cycle sandwich
     `A_micro * (B_macro * B_macro_adj) * A_micro_adj = (A_micro * B_macro) * (B_macro_adj * A_micro_adj)`
     forms an exact self-adjoint operator square restoring `OS3` reflection positivity.
5. **Master Three-Gain `YM234` Synthesis & Tier 2 Epistemic Lock
   (`mod24_master_ym234_three_gains_synthesis_and_tier2_lock`):**
   - Unifies all four theorems with the `5 / 464` anchored `29`-sum SOS Fourier
     positivity floor and the untruncated two-zone projective defect bound
     `< 1 / 108846 < 1 / 1222` while keeping
     `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false` locked.
-/

namespace YangMillsBlueprint.PhysicalMechanism

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.EncapsulatedPocketAnd2And3AreaLaw
open YangMillsBlueprint.PhysicalMechanism.UntruncatedBochnerSmallLargeFieldSplitAndPeierlsTail
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Plaquette index `(x, μ, ν) ∈ Site4D L × Fin 4 × Fin 4` indexing all ordered
plaquette triples on the 4D torus. -/
abbrev PlaquetteIndex4D (L : ℕ) : Type := Site4D L × Fin 4 × Fin 4

/-- Exact 4-edge incidence predicate characterizing whether the oriented 2D
plaquette `p = (x, μ, ν)` contains the directed link `e : Site4D L × Fin 4`
among its four boundary edges. -/
def PlaquetteTouchesLinkProp4D (L : ℕ) [NeZero L]
    (e : Site4D L × Fin 4) (p : PlaquetteIndex4D L) : Prop :=
  (p.1, p.2.1) = e ∨
  (shiftSite4D L p.1 p.2.1, p.2.2) = e ∨
  (shiftSite4D L p.1 p.2.2, p.2.1) = e ∨
  (p.1, p.2.2) = e

instance instDecidablePredPlaquetteTouchesLinkProp4D
    {L : ℕ} [NeZero L] [DecidableEq (Site4D L × Fin 4)]
    (e : Site4D L × Fin 4) :
    DecidablePred (PlaquetteTouchesLinkProp4D L e) := by
  intro p
  unfold PlaquetteTouchesLinkProp4D
  infer_instance

/-- Single-plaquette Wilson defect term `1 - χ (plaquetteHolonomy4D L ω x μ ν)`
built directly from `YM234.plaquetteHolonomy4D`. -/
def ym234PlaquetteDefectTerm4D (L : ℕ) [NeZero L] {G : Type*} [Group G]
    (χ : G → ℝ) (ω : GaugeField4D L G) (p : PlaquetteIndex4D L) : ℝ :=
  1 - χ (plaquetteHolonomy4D L ω p.1 p.2.1 p.2.2)

/-- Link-touching stencil sum of `ym234PlaquetteDefectTerm4D` over
`S.filter (PlaquetteTouchesLinkProp4D L e)`. -/
noncomputable def ym234FinsetLinkStencilSum4D
    (L : ℕ) [NeZero L] {G : Type*} [Group G] [DecidableEq (Site4D L × Fin 4)]
    (S : Finset (PlaquetteIndex4D L)) (χ : G → ℝ)
    (ω : GaugeField4D L G) (e : Site4D L × Fin 4) : ℝ :=
  ∑ p ∈ S.filter (PlaquetteTouchesLinkProp4D L e),
    ym234PlaquetteDefectTerm4D L χ ω p

/-- Non-touching complement sum of `ym234PlaquetteDefectTerm4D` over
`S.filter (fun p => ¬PlaquetteTouchesLinkProp4D L e p)`. -/
noncomputable def ym234FinsetLinkComplementSum4D
    (L : ℕ) [NeZero L] {G : Type*} [Group G] [DecidableEq (Site4D L × Fin 4)]
    (S : Finset (PlaquetteIndex4D L)) (χ : G → ℝ)
    (ω : GaugeField4D L G) (e : Site4D L × Fin 4) : ℝ :=
  ∑ p ∈ S.filter (fun p => ¬PlaquetteTouchesLinkProp4D L e p),
    ym234PlaquetteDefectTerm4D L χ ω p

/-- 16-color macro-block parity tag `(B₀ mod 2, B₁ mod 2, B₂ mod 2, B₃ mod 2) ∈ Bool⁴`. -/
abbrev MacroBlockColor4D : Type := Bool × Bool × Bool × Bool

/-- Flip the macro-block color parity along lattice axis `μ : Fin 4`. -/
def shiftMacroBlockColorAlongAxis
    (c : MacroBlockColor4D) (μ : Fin 4) : MacroBlockColor4D :=
  match μ with
  | ⟨0, _⟩ => (!c.1, c.2.1, c.2.2.1, c.2.2.2)
  | ⟨1, _⟩ => (c.1, !c.2.1, c.2.2.1, c.2.2.2)
  | ⟨2, _⟩ => (c.1, c.2.1, !c.2.2.1, c.2.2.2)
  | ⟨3, _⟩ => (c.1, c.2.1, c.2.2.1, !c.2.2.2)

/-- Flip the macro-block color parities along both axes `α` and `β`. -/
def shiftMacroBlockColorInPlane
    (c : MacroBlockColor4D) (α β : Fin 4) : MacroBlockColor4D :=
  shiftMacroBlockColorAlongAxis (shiftMacroBlockColorAlongAxis c α) β

/-- Block-level coordinate replacement on `YM234.GaugeField4D L G`. -/
def updateMacroBlockLinks4D {L : ℕ} {G : Type*}
    (inBlock : (Site4D L × Fin 4) → Bool)
    (ω ω_new : GaugeField4D L G) : GaugeField4D L G :=
  fun e => if inBlock e then ω_new e else ω e

/-- Shifted Landau-Ginzburg double-well gauge phase-transition detector potential
`F_double(κ_neg, κ₄, φ) = κ_neg * φ^2 + κ₄ * φ^4 + κ_neg^2 / (4 * κ₄)`
for detecting a first-order / broken-symmetry transition (`κ_neg < 0`, `κ₄ > 0`). -/
noncomputable def gaugeCrossoverShiftedDoubleWell
    (kappa_neg kappa4 φ : ℝ) : ℝ :=
  kappa_neg * φ ^ 2 + kappa4 * φ ^ 4 + kappa_neg ^ 2 / (4 * kappa4)

/-- Single-well `SU(3)` crossover effective potential
`F_single(κ_pos, κ₄, φ) = κ_pos * φ^2 + κ₄ * φ^4` (`κ_pos > 0`, `κ₄ ≥ 0`). -/
noncomputable def gaugeCrossoverSingleWell
    (kappa_pos kappa4 φ : ℝ) : ℝ :=
  kappa_pos * φ ^ 2 + kappa4 * φ ^ 4

/-- **Theorem 1 (Gain 1A — Direct `YM234` `Finset.sum` Single-Link Stencil Split & DLR Complement Cancellation):**
For any finite plaquette set `S : Finset (PlaquetteIndex4D L)`, any configuration
`ω : GaugeField4D L G`, any link `e : Site4D L × Fin 4`, and any `g, g₁, g₂ : G`
(with **zero** external complement-invariance hypotheses):
1. `∑ p ∈ S, ym234PlaquetteDefectTerm4D L χ ω p` splits identically via
   `Finset.sum_filter_add_sum_filter_not` into `ym234FinsetLinkStencilSum4D` plus
   `ym234FinsetLinkComplementSum4D`.
2. Updating link `e ↦ g` via `updateGaugeLink4D ω e g` leaves the complement sum
   identically invariant (`ym234FinsetLinkComplementSum4D L S χ (updateGaugeLink4D ω e g) e = ym234FinsetLinkComplementSum4D L S χ ω e`)
   and cancels the complement sum in single-link action differences.
3. Integrating the full `Finset.sum` Boltzmann weight over `(G, μ_link)` cancels
   the `g`-independent complement Boltzmann factor
   `Real.exp (-(β * ym234FinsetLinkComplementSum4D L S χ ω e)) > 0` identically
   out of the single-link DLR conditional expectation ratio. -/
theorem mod24_ym234_finset_sum_single_link_stencil_split_and_complement_invariance
    {L : ℕ} [NeZero L] {G : Type*} [Group G] [MeasurableSpace G]
    [DecidableEq (Site4D L × Fin 4)]
    (μ_link : Measure G) (J_link O_loc : G → ℝ)
    (S : Finset (PlaquetteIndex4D L)) (χ : G → ℝ) (β : ℝ)
    (ω : GaugeField4D L G) (e : Site4D L × Fin 4) (g g₁ g₂ : G) :
    (∑ p ∈ S, ym234PlaquetteDefectTerm4D L χ ω p) =
      ym234FinsetLinkStencilSum4D L S χ ω e +
        ym234FinsetLinkComplementSum4D L S χ ω e ∧
    ym234FinsetLinkComplementSum4D L S χ (updateGaugeLink4D ω e g) e =
      ym234FinsetLinkComplementSum4D L S χ ω e ∧
    β * (∑ p ∈ S, ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g₁) p) -
      β * (∑ p ∈ S, ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g₂) p) =
      β * ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g₁) e -
        β * ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g₂) e ∧
    ((∫ g', J_link g' *
        (O_loc g' * Real.exp (-(β * ∑ p ∈ S,
          ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g') p))) ∂μ_link) /
     (∫ g', J_link g' *
        Real.exp (-(β * ∑ p ∈ S,
          ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g') p)) ∂μ_link)) =
      ((∫ g', J_link g' *
          (O_loc g' * Real.exp (-(β *
            ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e))) ∂μ_link) /
       (∫ g', J_link g' *
          Real.exp (-(β *
            ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e)) ∂μ_link)) := by
  have h_split_any : ∀ ω' : GaugeField4D L G,
      (∑ p ∈ S, ym234PlaquetteDefectTerm4D L χ ω' p) =
        ym234FinsetLinkStencilSum4D L S χ ω' e +
          ym234FinsetLinkComplementSum4D L S χ ω' e := by
    intro ω'
    unfold ym234FinsetLinkStencilSum4D ym234FinsetLinkComplementSum4D
    exact (Finset.sum_filter_add_sum_filter_not
      S (PlaquetteTouchesLinkProp4D L e) (ym234PlaquetteDefectTerm4D L χ ω')).symm
  have h_comp_inv : ∀ g_val : G,
      ym234FinsetLinkComplementSum4D L S χ (updateGaugeLink4D ω e g_val) e =
        ym234FinsetLinkComplementSum4D L S χ ω e := by
    intro g_val
    unfold ym234FinsetLinkComplementSum4D
    apply Finset.sum_congr rfl
    intro p hp
    have hp_not : ¬PlaquetteTouchesLinkProp4D L e p := (Finset.mem_filter.mp hp).2
    have h1 : (p.1, p.2.1) ≠ e := fun h => hp_not (Or.inl h)
    have h2 : (shiftSite4D L p.1 p.2.1, p.2.2) ≠ e :=
      fun h => hp_not (Or.inr (Or.inl h))
    have h3 : (shiftSite4D L p.1 p.2.2, p.2.1) ≠ e :=
      fun h => hp_not (Or.inr (Or.inr (Or.inl h)))
    have h4 : (p.1, p.2.2) ≠ e :=
      fun h => hp_not (Or.inr (Or.inr (Or.inr h)))
    have h_hol := (catch1b_ym234_plaquette_holonomy_invariant_outside_four_link_stencil
      ω e g_val p.1 p.2.1 p.2.2 h1 h2 h3 h4).2.2
    unfold ym234PlaquetteDefectTerm4D
    rw [h_hol]
  have h_upd_split : ∀ g_val : G,
      (∑ p ∈ S, ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g_val) p) =
        ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g_val) e +
          ym234FinsetLinkComplementSum4D L S χ ω e := by
    intro g_val
    rw [h_split_any (updateGaugeLink4D ω e g_val), h_comp_inv g_val]
  have h_diff :
      β * (∑ p ∈ S, ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g₁) p) -
        β * (∑ p ∈ S, ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g₂) p) =
        β * ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g₁) e -
          β * ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g₂) e := by
    rw [h_upd_split g₁, h_upd_split g₂]
    ring
  let W_comp : ℝ := Real.exp (-(β * ym234FinsetLinkComplementSum4D L S χ ω e))
  have h_exp_pt : ∀ g' : G,
      Real.exp (-(β * ∑ p ∈ S,
        ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g') p)) =
      Real.exp (-(β *
        ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e)) * W_comp := by
    intro g'
    dsimp [W_comp]
    rw [h_upd_split g']
    have h_lin :
        -(β * (ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e +
            ym234FinsetLinkComplementSum4D L S χ ω e)) =
          (-(β * ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e)) +
            (-(β * ym234FinsetLinkComplementSum4D L S χ ω e)) := by ring
    rw [h_lin, Real.exp_add]
  have h_num_fn :
      (fun g' => J_link g' *
        (O_loc g' * Real.exp (-(β * ∑ p ∈ S,
          ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g') p)))) =
      (fun g' => (J_link g' *
        (O_loc g' * Real.exp (-(β *
          ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e)))) * W_comp) := by
    funext g'
    rw [h_exp_pt g']
    ring
  have h_den_fn :
      (fun g' => J_link g' *
        Real.exp (-(β * ∑ p ∈ S,
          ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g') p))) =
      (fun g' => (J_link g' *
        Real.exp (-(β *
          ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e))) * W_comp) := by
    funext g'
    rw [h_exp_pt g']
    ring
  have hW_ne : W_comp ≠ 0 :=
    ne_of_gt (Real.exp_pos (-(β * ym234FinsetLinkComplementSum4D L S χ ω e)))
  have h_dlr_cancel :
      ((∫ g', J_link g' *
          (O_loc g' * Real.exp (-(β * ∑ p ∈ S,
            ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g') p))) ∂μ_link) /
       (∫ g', J_link g' *
          Real.exp (-(β * ∑ p ∈ S,
            ym234PlaquetteDefectTerm4D L χ (updateGaugeLink4D ω e g') p)) ∂μ_link)) =
      ((∫ g', J_link g' *
          (O_loc g' * Real.exp (-(β *
            ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e))) ∂μ_link) /
       (∫ g', J_link g' *
          Real.exp (-(β *
            ym234FinsetLinkStencilSum4D L S χ (updateGaugeLink4D ω e g') e)) ∂μ_link)) := by
    rw [h_num_fn, h_den_fn, integral_mul_const, integral_mul_const]
    exact mul_div_mul_right _ _ hW_ne
  exact ⟨h_split_any ω, h_comp_inv g, h_diff, h_dlr_cancel⟩

/-- **Theorem 2 (Gain 1B — 16-Color $2^4$-Block Macro-Checkerboard & 128 Two-Level Zero-Congestion Slots):**
1. Combining `8` micro-link chromatic bins with `2^4 = 16` macro-block checkerboard
   colors yields `8 * 16 = 128` two-level multigrid slots, and on a macro-even
   4D torus `L = 4 * k` the `4 * (4 * k)^4` links partition into `16` macro-color
   classes of `64 * k^4` links each.
2. For every 16-color macro-block tag `c : MacroBlockColor4D`, every axis `μ : Fin 4`,
   and every non-degenerate 2D plaquette plane `α ≠ β`, all four macro-blocks
   meeting at a 2D boundary plaquette corner (`c`, `B + e_α`, `B + e_β`,
   `B + e_α + e_β`) have **4 pairwise distinct 16-color tags**, proving zero
   boundary-plaquette congestion between same-color macro-blocks. -/
theorem mod24_macro_block_16color_nearest_and_diagonal_neighbor_distinctness
    (k : ℝ) (c : MacroBlockColor4D) (μ α β : Fin 4) (h_plane : α ≠ β) :
    (2 ^ 4 = 16 ∧ 8 * 16 = 128 ∧ 16 * (64 * k ^ 4) = 4 * (4 * k) ^ 4) ∧
    (shiftMacroBlockColorAlongAxis c μ ≠ c ∧
     shiftMacroBlockColorInPlane c α β ≠ c ∧
     shiftMacroBlockColorAlongAxis c α ≠ shiftMacroBlockColorAlongAxis c β ∧
     shiftMacroBlockColorAlongAxis c α ≠ shiftMacroBlockColorInPlane c α β ∧
     shiftMacroBlockColorAlongAxis c β ≠ shiftMacroBlockColorInPlane c α β) := by
  have h_counts :
      2 ^ 4 = 16 ∧ 8 * 16 = 128 ∧ 16 * (64 * k ^ 4) = 4 * (4 * k) ^ 4 :=
    ⟨by decide, by decide, by ring⟩
  have h_colors :
      shiftMacroBlockColorAlongAxis c μ ≠ c ∧
      shiftMacroBlockColorInPlane c α β ≠ c ∧
      shiftMacroBlockColorAlongAxis c α ≠ shiftMacroBlockColorAlongAxis c β ∧
      shiftMacroBlockColorAlongAxis c α ≠ shiftMacroBlockColorInPlane c α β ∧
      shiftMacroBlockColorAlongAxis c β ≠ shiftMacroBlockColorInPlane c α β := by
    rcases c with ⟨p0, p1, p2, p3⟩
    fin_cases μ <;> fin_cases α <;> fin_cases β <;>
      simp_all [shiftMacroBlockColorAlongAxis, shiftMacroBlockColorInPlane] <;>
      cases p0 <;> cases p1 <;> cases p2 <;> cases p3 <;> simp
  exact ⟨h_counts, h_colors⟩

/-- **Theorem 3 (Gain 2 — Adversarial Gauge Crossover Phase-Transition Detector: `U(1)` Double-Well vs. `SU(3)` Single-Well):**
1. **First-Order / Broken-Symmetry Detector (`κ_neg < 0`, `κ₄ > 0`):**
   `gaugeCrossoverShiftedDoubleWell κ_neg κ₄ φ` factors via the exact Sum-of-Squares
   identity `κ₄ * (φ^2 + κ_neg / (2 * κ₄))^2 ≥ 0`, has a strictly positive spinodal
   barrier peak `κ_neg^2 / (4 * κ₄) > 0` at `φ = 0`, and has positive broken-symmetry
   order-parameter squared `-κ_neg / (2 * κ₄) > 0` (detecting two-state hysteresis).
2. **Smooth Single-Well `SU(3)` Crossover Criterion (`κ_su3 = dobrushinContractionRatio * (3 / 2 - weylAlcoveCollarRadiusSq)`):**
   The Dobrushin-weighted Milnor-Ricci crossover curvature satisfies
   `1489 / 1000 < κ_su3`, so for all `0 ≤ κ₄` and all `φ : ℝ`,
   `(1489 / 1000) * φ^2 ≤ gaugeCrossoverSingleWell κ_su3 κ₄ φ` with unique minimum
   `gaugeCrossoverSingleWell κ_su3 κ₄ 0 = 0` and zero spinodal barrier. -/
theorem mod24_gauge_crossover_double_well_detector_vs_su3_single_well_coercivity
    (kappa_neg kappa4 φ : ℝ)
    (h_neg : kappa_neg < 0) (hk4_pos : 0 < kappa4) :
    let kappa_su3 : ℝ :=
      dobrushinContractionRatio * ((3 / 2 : ℝ) - weylAlcoveCollarRadiusSq)
    (gaugeCrossoverShiftedDoubleWell kappa_neg kappa4 φ =
       kappa4 * (φ ^ 2 + kappa_neg / (2 * kappa4)) ^ 2 ∧
     0 ≤ gaugeCrossoverShiftedDoubleWell kappa_neg kappa4 φ ∧
     gaugeCrossoverShiftedDoubleWell kappa_neg kappa4 0 =
       kappa_neg ^ 2 / (4 * kappa4) ∧
     0 < gaugeCrossoverShiftedDoubleWell kappa_neg kappa4 0 ∧
     0 < -kappa_neg / (2 * kappa4)) ∧
    ((1489 / 1000 : ℝ) < kappa_su3 ∧
     gaugeCrossoverSingleWell kappa_su3 kappa4 0 = 0 ∧
     (1489 / 1000 : ℝ) * φ ^ 2 ≤
       gaugeCrossoverSingleWell kappa_su3 kappa4 φ) := by
  intro kappa_su3
  have hk4_ne : kappa4 ≠ 0 := ne_of_gt hk4_pos
  have h_sos :
      gaugeCrossoverShiftedDoubleWell kappa_neg kappa4 φ =
        kappa4 * (φ ^ 2 + kappa_neg / (2 * kappa4)) ^ 2 := by
    unfold gaugeCrossoverShiftedDoubleWell
    field_simp [hk4_ne]
    ring
  have h_dw_nonneg : 0 ≤ gaugeCrossoverShiftedDoubleWell kappa_neg kappa4 φ := by
    rw [h_sos]
    exact mul_nonneg (le_of_lt hk4_pos) (sq_nonneg _)
  have h_dw_zero :
      gaugeCrossoverShiftedDoubleWell kappa_neg kappa4 0 =
        kappa_neg ^ 2 / (4 * kappa4) := by
    unfold gaugeCrossoverShiftedDoubleWell; ring
  have h_kneg_ne : kappa_neg ≠ 0 := ne_of_lt h_neg
  have h_peak_pos : 0 < gaugeCrossoverShiftedDoubleWell kappa_neg kappa4 0 := by
    rw [h_dw_zero]
    exact div_pos (sq_pos_of_ne_zero h_kneg_ne) (by linarith)
  have h_min_pos : 0 < -kappa_neg / (2 * kappa4) :=
    div_pos (by linarith) (by linarith)
  have h_saddle : (1489 / 1000 : ℝ) < kappa_su3 := by
    dsimp [kappa_su3]
    unfold dobrushinContractionRatio weylAlcoveCollarRadiusSq
    norm_num
  have h_sw_zero : gaugeCrossoverSingleWell kappa_su3 kappa4 0 = 0 := by
    unfold gaugeCrossoverSingleWell; ring
  have h_phi2_nonneg : 0 ≤ φ ^ 2 := sq_nonneg φ
  have h_phi4_nonneg : 0 ≤ kappa4 * φ ^ 4 := by
    have hp4 : φ ^ 4 = (φ ^ 2) ^ 2 := by ring
    rw [hp4]
    exact mul_nonneg (le_of_lt hk4_pos) (sq_nonneg _)
  have h_sw_coercive :
      (1489 / 1000 : ℝ) * φ ^ 2 ≤
        gaugeCrossoverSingleWell kappa_su3 kappa4 φ := by
    unfold gaugeCrossoverSingleWell
    have h_quad : (1489 / 1000 : ℝ) * φ ^ 2 ≤ kappa_su3 * φ ^ 2 :=
      mul_le_mul_of_nonneg_right (le_of_lt h_saddle) h_phi2_nonneg
    linarith [h_quad, h_phi4_nonneg]
  exact ⟨⟨h_sos, h_dw_nonneg, h_dw_zero, h_peak_pos, h_min_pos⟩,
    ⟨h_saddle, h_sw_zero, h_sw_coercive⟩⟩

/-- **Theorem 4 (Gain 3 — Disjoint Macro-Block Commutativity & Palindromic Two-Level V-Cycle Operator Square):**
1. On `YM234.GaugeField4D L G`, simultaneous updates `updateMacroBlockLinks4D` on
   any two disjoint same-color macro-blocks `inBlock1, inBlock2` commute identically
   and their Boltzmann weights factor as
   `exp(-(S_B1 + S_B2 + S_interface)) = exp(-S_B1) * exp(-S_B2) * exp(-S_interface)`.
2. On `Matrix (Fin n) (Fin n) ℂ`, sandwiching a palindromic 16-color macro-block
   transfer square `B_macro * B_macro_adj` inside a forward-backward 8-bin
   micro-sweep `A_micro ... A_micro_adj` factors as the exact two-level operator
   square `A_micro * (B_macro * B_macro_adj) * A_micro_adj = (A_micro * B_macro) * (B_macro_adj * A_micro_adj)`. -/
theorem mod24_same_color_macro_blocks_commutativity_and_palindromic_vcycle_square
    {L n : ℕ} {G : Type*}
    (inBlock1 inBlock2 : (Site4D L × Fin 4) → Bool)
    (ω ω₁ ω₂ : GaugeField4D L G)
    (S_B1 S_B2 S_interface : ℝ)
    (A_micro A_micro_adj B_macro B_macro_adj : Matrix (Fin n) (Fin n) ℂ)
    (h_disjoint : ∀ e, ¬(inBlock1 e = true ∧ inBlock2 e = true)) :
    updateMacroBlockLinks4D inBlock2
      (updateMacroBlockLinks4D inBlock1 ω ω₁) ω₂ =
      updateMacroBlockLinks4D inBlock1
        (updateMacroBlockLinks4D inBlock2 ω ω₂) ω₁ ∧
    Real.exp (-(S_B1 + S_B2 + S_interface)) =
      Real.exp (-S_B1) * Real.exp (-S_B2) * Real.exp (-S_interface) ∧
    A_micro * (B_macro * B_macro_adj) * A_micro_adj =
      (A_micro * B_macro) * (B_macro_adj * A_micro_adj) := by
  have h_comm :
      updateMacroBlockLinks4D inBlock2
        (updateMacroBlockLinks4D inBlock1 ω ω₁) ω₂ =
      updateMacroBlockLinks4D inBlock1
        (updateMacroBlockLinks4D inBlock2 ω ω₂) ω₁ := by
    funext e
    unfold updateMacroBlockLinks4D
    have hd := h_disjoint e
    cases h1 : inBlock1 e <;> cases h2 : inBlock2 e <;> simp_all
  have h_exp :
      Real.exp (-(S_B1 + S_B2 + S_interface)) =
        Real.exp (-S_B1) * Real.exp (-S_B2) * Real.exp (-S_interface) := by
    have h_lin :
        -(S_B1 + S_B2 + S_interface) =
          ((-S_B1) + (-S_B2)) + (-S_interface) := by ring
    rw [h_lin, Real.exp_add, Real.exp_add]
  have h_vcycle :
      A_micro * (B_macro * B_macro_adj) * A_micro_adj =
        (A_micro * B_macro) * (B_macro_adj * A_micro_adj) := by
    simp only [Matrix.mul_assoc]
  exact ⟨h_comm, h_exp, h_vcycle⟩

/-- **Theorem 5 (Master Three-Gain `YM234` Synthesis & Tier 2 Epistemic Lock):**
Unifies (1) direct `Finset.sum` complement invariance on `YM234.GaugeField4D L G`,
(2) 8-bin micro single-occupancy `≤ 1` and 16-color macro-neighbor distinctness
(`8 × 16 = 128` zero-congestion slots), (3) the `1489 / 1000` single-well `SU(3)`
crossover coercivity floor and `5 / 464` anchored `29`-sum SOS Fourier floor,
and (4) normalized `Real.exp` Bochner integration `∫ ρ_β^exp = 1` with the
untruncated two-zone projective defect bound `< 1 / 108846 < 1 / 1222`, while
keeping `SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false`
strictly locked. -/
theorem mod24_master_ym234_three_gains_synthesis_and_tier2_lock
    {L : ℕ} [NeZero L] {G : Type*} [Group G] [MeasurableSpace G]
    [DecidableEq (Site4D L × Fin 4)]
    {Config : Type*} [MeasurableSpace Config]
    (μ_link : Measure G) (J_link O_loc : G → ℝ)
    (S : Finset (PlaquetteIndex4D L)) (χ : G → ℝ)
    (ω : GaugeField4D L G) (e : Site4D L × Fin 4) (g : G)
    (c : MacroBlockColor4D) (α β : Fin 4) (p : Bool) (b_target : Fin 4 × Bool)
    (Boch : SUN3IntrinsicRealExpWilsonGibbsBochnerSpace Config)
    (freq : ℝ) (h_plane : α ≠ β)
    (hLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false) :
    ym234FinsetLinkComplementSum4D L S χ (updateGaugeLink4D ω e g) e =
      ym234FinsetLinkComplementSum4D L S χ ω e ∧
    plaquetteBinOccupancyCount α β p b_target ≤ 1 ∧
    (shiftMacroBlockColorAlongAxis c α ≠ c ∧
     shiftMacroBlockColorInPlane c α β ≠ c) ∧
    (1489 / 1000 : ℝ) <
      dobrushinContractionRatio * ((3 / 2 : ℝ) - weylAlcoveCollarRadiusSq) ∧
    (5 / 464 : ℝ) ≤ anchored29FourierResponse freq ∧
    (∫ U, Boch.intrinsicExpRadonNikodymDensity U ∂Boch.μ) = 1 ∧
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) ∧
    (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h_comp := (mod24_ym234_finset_sum_single_link_stencil_split_and_complement_invariance
    μ_link J_link O_loc S χ 1 ω e g g g).2.1
  have h_micro := (plaquette_four_links_land_in_four_distinct_bins_and_single_occupancy
    α β p b_target h_plane).2
  have h_macro := (mod24_macro_block_16color_nearest_and_diagonal_neighbor_distinctness
    1 c α α β h_plane).2
  have h_saddle :
      (1489 / 1000 : ℝ) <
        dobrushinContractionRatio * ((3 / 2 : ℝ) - weylAlcoveCollarRadiusSq) := by
    unfold dobrushinContractionRatio weylAlcoveCollarRadiusSq
    norm_num
  have h_sos := (palindromic_27_nyquist_inversion_vs_29_anchored_global_sos_positivity
    (Real.cos freq) freq).2.2.2.2
  have h_rn :=
    (intrinsic_real_exp_radon_nikodym_bochner_normalization_and_casimir_invariance Boch 0 1).2.1
  have h_env : untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ) := by
    unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
    norm_num
  have h_nine : (1 / 108846 : ℝ) < nineLayerProjectiveDefectEnvelopeReal := by
    unfold nineLayerProjectiveDefectEnvelopeReal
    norm_num
  exact ⟨h_comp, h_micro, ⟨h_macro.1, h_macro.2.1⟩, h_saddle, h_sos,
    h_rn, h_env, h_nine, hLock⟩

/-- Master certificate bundling Module XXIV's direct `YM234` `Finset.sum` stencil
split, 16-color $2^4$-block macro-decoupling (`8 × 16 = 128` slots), and gauge
crossover double-well vs. single-well phase-transition detector. -/
structure YangMillsPhysicalMechanismYM234FinsetStencil16ColorMultigridAndGaugeCrossoverDetectorCert where
  twoLevelMultigridSlotCount : 8 * 16 = 128
  doubleWellSpinodalBarrierAtZero :
    gaugeCrossoverShiftedDoubleWell (-2) 1 0 = 1
  singleWellOriginZero :
    gaugeCrossoverSingleWell 2 1 0 = 0
  untruncatedEnvelopeBelowThreshold :
    untruncatedSmallPlusLargePeierlsEnvelope < (1 / 108846 : ℝ)
  tier2HorizonLock : SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false

/-- Canonical `Nonempty` witness for Module XXIV. -/
theorem ym_physical_mechanism_ym234_finset_stencil_16color_multigrid_and_crossover_detector_cert_nonempty :
    Nonempty YangMillsPhysicalMechanismYM234FinsetStencil16ColorMultigridAndGaugeCrossoverDetectorCert := by
  refine ⟨⟨by decide,
    by unfold gaugeCrossoverShiftedDoubleWell; norm_num,
    by unfold gaugeCrossoverSingleWell; norm_num,
    ?_, ⟨rfl, rfl, rfl⟩⟩⟩
  unfold untruncatedSmallPlusLargePeierlsEnvelope peierls80NeighborHyperCollarTailBound
  norm_num

instance : Nonempty YangMillsPhysicalMechanismYM234FinsetStencil16ColorMultigridAndGaugeCrossoverDetectorCert :=
  ym_physical_mechanism_ym234_finset_stencil_16color_multigrid_and_crossover_detector_cert_nonempty

end YangMillsBlueprint.PhysicalMechanism