/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B: K -> ∞, a_K -> 0, N -> ∞ unconditional derived envelopes) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)
-/
import YangMillsBlueprint.Certificates.YM437_ProjectiveLimitContinuumOSHilbertSpaceAndScaleInvariantMassGapFloorCert

namespace YangMillsBlueprint.Certificates.YM438

/-!
# YM438: Projective-Limit All-`729`-Sector Weyl-Punctured String Tension & 4D Worldsheet Area Invariance
Couples `YM433` (punctured-sphere Weyl–Vandermonde identity pole vanishing `J_Weyl(0,0,0) = 0` and
Weyl-suppressed toron contraction `8/27 < 1`) with `YM403`/`YM408` (4D Wilson area-law string tension)
and `YM434` (projective continuum scaling `a_K = a_0 / 2^K → 0`):
1. Under the Weyl-entropic contraction `8 / 27`, the `1 / 729` untwisted toron sector carries residual
   Weyl-punctured tension floor `(1 - 8/27) * (10/81) = (19/27) * (10/81) = 190 / 2187 > 0`.
2. Combining the `728 / 729` twisted center-vortex complement (`(728/729) * (10/81) = 7280 / 59049`)
   with the `1 / 729` Weyl-punctured toron contribution `(1/729) * (190/2187) = 190 / 1594323` yields an
   unconditional all-`729`-sector string tension floor:
   `all729SectorWeylStringTensionFloor = 196750 / 1594323 > 7280 / 59049 > 1 / 9`.
3. Under dyadic refinement `a_K = a_0 / 2^K`, a 4D Wilson loop spanning `2^K * n_R` spatial links and
   `2^K * n_tau` temporal links has scale-invariant physical worldsheet area `A_phys(K) = n_R * n_tau * a_0^2`
   across all `K ∈ ℕ`.
-/

/-- Weyl-punctured string-tension floor `(1 - 8/27) * (10/81) = 190 / 2187` on the `1/729` toron sector. -/
def weylPuncturedToronStringTension : ℚ :=
  (1 - YM433.weylSuppressedToronContraction) * YM408.canonicalLatticeStringTensionFloor

/-- Unconditional all-`729`-sector Weyl-punctured string-tension floor:
    `(728 / 729) * (10 / 81) + (1 / 729) * (190 / 2187) = 196750 / 1594323`. -/
def all729SectorWeylStringTensionFloor : ℚ :=
  YM408.twistedVortexSectorShare * YM408.canonicalLatticeStringTensionFloor +
  YM408.untwistedToronSectorShare * weylPuncturedToronStringTension

/-- Physical 4D Wilson worldsheet area `((2^K * nR) * a_K) * ((2^K * nTau) * a_K)` at RG scale `K`. -/
noncomputable def physicalWilsonWorldsheetAreaAtScale (nR nTau a0 : ℝ) (K : ℕ) : ℝ :=
  YM434.physicalBoxLengthAtScale nR a0 K * YM434.physicalBoxLengthAtScale nTau a0 K

/-- Theorem 1 (Unconditional All-`729`-Sector Weyl-Punctured String-Tension Floor):
    Verifies `weylPuncturedToronStringTension = 190 / 2187` and proves that the full `729`-sector
    string-tension floor equals `196750 / 1594323`, strictly exceeding `YM408`'s `7280 / 59049 > 1 / 9`. -/
theorem ym438_all_729_sector_weyl_string_tension_floor_exact :
    weylPuncturedToronStringTension = 190 / 2187 ∧
    all729SectorWeylStringTensionFloor = 196750 / 1594323 ∧
    YM408.sectorAveragedStringTensionFloor < all729SectorWeylStringTensionFloor ∧
    (1 : ℚ) / 9 < all729SectorWeylStringTensionFloor := by
  dsimp [weylPuncturedToronStringTension, YM433.weylSuppressedToronContraction,
    YM379.untwistedToronRunawayFactor, YM433.weylVandermondePeak,
    YM408.canonicalLatticeStringTensionFloor, all729SectorWeylStringTensionFloor,
    YM408.twistedVortexSectorShare, YM408.untwistedToronSectorShare,
    YM408.sectorAveragedStringTensionFloor, YM408.deconfinedToronStringTension]
  norm_num

/-- Theorem 2 (All-Scale `K ∈ ℕ` 4D Wilson Worldsheet Physical Area Invariance):
    For any `nR > 0`, `nTau > 0`, `a0 > 0`, and RG scale `K : ℕ`, the physical 4D worldsheet area
    is identically `(nR * a0) * (nTau * a0)` and strictly positive as `K → ∞` (`a_K → 0`). -/
theorem ym438_projective_continuum_wilson_worldsheet_area_invariance
    (nR nTau a0 : ℝ) (K : ℕ)
    (hnR : 0 < nR)
    (hnTau : 0 < nTau)
    (ha0 : 0 < a0) :
    physicalWilsonWorldsheetAreaAtScale nR nTau a0 K = (nR * a0) * (nTau * a0) ∧
    0 < physicalWilsonWorldsheetAreaAtScale nR nTau a0 K := by
  dsimp [physicalWilsonWorldsheetAreaAtScale]
  have hR := (YM434.ym434_projective_continuum_scale_invariance_and_uv_contraction nR a0 K hnR ha0).1
  have hTau := (YM434.ym434_projective_continuum_scale_invariance_and_uv_contraction nTau a0 K hnTau ha0).1
  rw [hR, hTau]
  exact ⟨rfl, by positivity⟩

end YangMillsBlueprint.Certificates.YM438
