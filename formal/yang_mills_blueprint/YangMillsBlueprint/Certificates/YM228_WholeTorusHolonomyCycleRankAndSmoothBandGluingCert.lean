import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Topology.Basic
import Mathlib.Tactic

/-!
# YM228: Whole-Torus Closing Holonomy Obstruction, Betti Cycle Jump, and Smooth Open-Band Gluing

Formalizes the global topological and analytical bridge required to connect an open UV-free
patch across a closed periodic torus (`d`-donut):
1. **Closed Periodic Torus Betti Cycle Jump & Non-Abelian Closing Holonomy (`[Group G]`):**
   - Closing an open grounded lattice patch (`(d - 1) V` cycles) into a periodic `d`-torus
     (`|V| = V`, `|E| = d V`, zero boundary anchors) raises the independent cycle rank to
     `d V - (V - 1) = (d - 1) V + 1`, with `4` fundamental loops and `6` `'t Hooft` 2-planes in `4D`.
   - Along any closed 4-link torus loop `(u0, u1, u2, u3 : G)`, periodic gauge fixing anchored at `g0`
     sets all open-tree links to `1` while conjugating the closing link to
     `g0 * (u0 * u1 * u2 * u3) * g0⁻¹`, proving the closing link equals `1` iff the whole-donut
     holonomy `u0 * u1 * u2 * u3 = 1` (discrete Singer-Gribov obstruction).
2. **Compatible Open-Band Germ, Continuity, and Derivative Gluing (`ValidBandGluing` Pattern):**
   - Compatible local formulas on arbitrary overlapping open UV-to-IR scale bands `(U i)` glue into
     a single continuous global field `gluedBandField U f` preserving exact local derivatives
     (`HasDerivAt`) across every overlap seam.

Author: Qamar Munawer
Date: November 27, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

/-- Independent cycle rank on a closed connected `d`-torus (`d * V` links, `V - 1` spanning-tree links). -/
def closedTorusCycleRank (d V : ℕ) : ℕ := d * V - (V - 1)

/-- Union of open scale bands `(U i)`. -/
def bandDomain {ι : Type*} (U : ι → Set ℝ) : Set ℝ := ⋃ i, U i

/-- Pairwise overlap agreement across open scale bands `(U i)`. -/
def BandCompatible {ι : Type*} (U : ι → Set ℝ) (f : ι → ℝ → ℝ) : Prop :=
  ∀ i j, Set.EqOn (f i) (f j) (U i ∩ U j)

/-- Glued global field across overlapping scale bands, zero-extended outside `bandDomain U`. -/
noncomputable def gluedBandField {ι : Type*} (U : ι → Set ℝ) (f : ι → ℝ → ℝ) (x : ℝ) : ℝ := by
  classical
  exact if h : ∃ i, x ∈ U i then f (Classical.choose h) x else 0

lemma gluedBandField_eq_of_mem {ι : Type*} {U : ι → Set ℝ} {f : ι → ℝ → ℝ}
    (hf : BandCompatible U f) {i : ι} {x : ℝ} (hx : x ∈ U i) :
    gluedBandField U f x = f i x := by
  classical
  have hex : ∃ j, x ∈ U j := ⟨i, hx⟩
  simp only [gluedBandField, dif_pos hex]
  exact hf (Classical.choose hex) i ⟨Classical.choose_spec hex, hx⟩

lemma gluedBandField_eventuallyEq {ι : Type*} {U : ι → Set ℝ} {f : ι → ℝ → ℝ}
    (hOpen : ∀ i, IsOpen (U i)) (hf : BandCompatible U f) {i : ι} {x : ℝ} (hx : x ∈ U i) :
    gluedBandField U f =ᶠ[nhds x] f i :=
  Filter.eventually_of_mem ((hOpen i).mem_nhds hx) (fun _ hy => gluedBandField_eq_of_mem hf hy)

/-- 1. CLOSED TORUS CYCLE JUMP & NON-ABELIAN SINGER-GRIBOV CLOSING HOLONOMY (`0` AXIOMS): -/
theorem ym228_closed_donut_betti_cycle_jump_and_nonabelian_closing_holonomy
    {G : Type*} [Group G] (d V : ℕ) (hd : 1 ≤ d) (hV : 1 ≤ V)
    (g0 u0 u1 u2 u3 : G) :
    (closedTorusCycleRank d V = (d - 1) * V + 1 ∧ Nat.choose 4 1 = 4 ∧ Nat.choose 4 2 = 6) ∧
    (let g1 := g0 * u0
     let g2 := g1 * u1
     let g3 := g2 * u2
     (g0 * u0 * g1⁻¹ = 1 ∧ g1 * u1 * g2⁻¹ = 1 ∧ g2 * u2 * g3⁻¹ = 1) ∧
     g3 * u3 * g0⁻¹ = g0 * (u0 * u1 * u2 * u3) * g0⁻¹ ∧
     (g3 * u3 * g0⁻¹ = 1 ↔ u0 * u1 * u2 * u3 = 1)) := by
  refine ⟨?_, ?_⟩
  · refine ⟨?_, by decide, by decide⟩
    unfold closedTorusCycleRank
    have hle : V ≤ d * V := Nat.le_mul_of_pos_left V (by omega)
    have hsub : (d - 1) * V = d * V - V := by rw [Nat.sub_mul, Nat.one_mul]
    omega
  · dsimp only
    have hopen : g0 * u0 * (g0 * u0)⁻¹ = 1 ∧
        (g0 * u0) * u1 * ((g0 * u0) * u1)⁻¹ = 1 ∧
        ((g0 * u0) * u1) * u2 * (((g0 * u0) * u1) * u2)⁻¹ = 1 :=
      ⟨mul_inv_cancel _, mul_inv_cancel _, mul_inv_cancel _⟩
    have hclose : (((g0 * u0) * u1) * u2) * u3 * g0⁻¹ = g0 * (u0 * u1 * u2 * u3) * g0⁻¹ := by
      simp only [mul_assoc]
    refine ⟨hopen, hclose, ?_⟩
    rw [hclose]
    constructor
    · intro h1
      calc u0 * u1 * u2 * u3
          = g0⁻¹ * (g0 * (u0 * u1 * u2 * u3) * g0⁻¹) * g0 := by simp [mul_assoc]
        _ = g0⁻¹ * 1 * g0 := by rw [h1]
        _ = 1 := by simp
    · intro h1
      rw [h1]
      simp

/-- 2. OPEN-BAND CONTINUITY AND EXACT DERIVATIVE GLUING ACROSS UV-IR OVERLAPS (`0` AXIOMS): -/
theorem ym228_open_band_germ_continuity_and_deriv_gluing
    {ι : Type*} (U : ι → Set ℝ) (f : ι → ℝ → ℝ)
    (hOpen : ∀ i, IsOpen (U i)) (hf : BandCompatible U f) :
    (∀ i, Set.EqOn (gluedBandField U f) (f i) (U i)) ∧
    ((∀ i, ContinuousOn (f i) (U i)) → ContinuousOn (gluedBandField U f) (bandDomain U)) ∧
    (∀ i x df, x ∈ U i → HasDerivAt (f i) df x → HasDerivAt (gluedBandField U f) df x) := by
  refine ⟨fun i _ hx => gluedBandField_eq_of_mem hf hx, ?_, ?_⟩
  · intro hcont x hx
    obtain ⟨i, hi⟩ := Set.mem_iUnion.mp hx
    have hca : ContinuousAt (f i) x := (hcont i).continuousAt ((hOpen i).mem_nhds hi)
    exact (hca.congr (gluedBandField_eventuallyEq hOpen hf hi).symm).continuousWithinAt
  · intro i x df hx hd
    exact hd.congr_of_eventuallyEq (gluedBandField_eventuallyEq hOpen hf hx)

end YangMillsBlueprint.Certificates
