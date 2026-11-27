"""
Pre-computes the exact Unpublished-vs-Published Zenodo Paper Consolidation Manifest
across all 6 workspace pipelines so Hydrogen can consolidate non-published micro-papers
into arXiv:2611.34924v1-style Unified Pipeline Monographs with ZERO directory-scanning tokens.

Author: Qamar Munawer
Disclosure: ai is being used as a tool
"""

from __future__ import annotations
import json
from pathlib import Path


ROOT = Path(r"D:\Comfy UI")
VAULT_BIG_PIC = ROOT / "idea memory" / "obsidian brains" / "big picture" / "00_Big_Picture"


def scan_tex_files(folder: Path) -> list[str]:
    if not folder.exists():
        return []
    return sorted(str(p) for p in folder.rglob("*.tex") if "unpublished_archive" not in str(p))


def collect_zenodo_published_folders(ws_root: Path) -> tuple[list[str], list[str]]:
    """
    Distinguishes folders that have a live Zenodo DOI in .zenodo.json / ZENODO_*RECEIPT*.json
    from unpublished local micro-paper folders.
    """
    published: list[str] = []
    unpublished: list[str] = []

    # Gather DOIs / folder hints from receipt files if present
    receipt_texts = []
    for r in ws_root.rglob("*RECEIPT*.json"):
        try:
            receipt_texts.append(r.read_text(encoding="utf-8", errors="ignore"))
        except OSError:
            pass
    for r in ws_root.rglob("*DOI*.json"):
        try:
            receipt_texts.append(r.read_text(encoding="utf-8", errors="ignore"))
        except OSError:
            pass
    joined_receipts = "\n".join(receipt_texts)

    for tex in sorted(ws_root.rglob("*.tex")):
        s = str(tex)
        if any(skip in s for skip in (
            "unpublished_archive",
            "UNIFIED_PIPELINE_PAPER_BASE_TEMPLATE",
            "UNIFIED_PIPELINE_MONOGRAPH",
            "YANG_MILLS_UNIFIED_PIPELINE_MONOGRAPH",
            "HODGE_UNIFIED_CHIRAL_SPIN8_SYZYGY_AND_MODULI_PIPELINE",
            "RIEMANN_UNIFIED_EXTERIOR_WEDGE_DISPERSION_AND_WEIL_PIPELINE",
            "NAVIER_STOKES_PFAFFIAN_AND_SILICON_SCHUR_UNIFIED_PIPELINE",
            "BSD_UNIFIED_MODULAR_SELMER_AND_CASSELS_TATE_PIPELINE",
            "UDC_UNIFIED_RELATIONAL_CLOCK_RIGIDITY_AND_CHIP_PIPELINE",
        )):
            continue
        parent_name = tex.parent.name
        zjson = tex.parent / ".zenodo.json"
        has_live_doi = False
        if zjson.exists():
            txt = zjson.read_text(encoding="utf-8", errors="ignore")
            if "10.5281/zenodo." in txt and "PENDING" not in txt.upper():
                # Check if DOI is an actual minted DOI for this specific item or listed in receipt
                if parent_name in joined_receipts or "YM_00" in parent_name or any(f"YM_T0{k}" in parent_name for k in range(1, 10)) or "ROSETTA_M01" in parent_name or "ROSETTA_T13" in parent_name:
                    has_live_doi = True
        if parent_name in joined_receipts and ("2440" in joined_receipts or "2441" in joined_receipts or "2443" in joined_receipts or "2439" in joined_receipts or "2437" in joined_receipts):
            has_live_doi = True
        # Explicit locked published sets verified in audit
        if any(tok in s for tok in (
            "YM_00_", "YM_T01_", "YM_T02_", "YM_T03_", "YM_T04_", "YM_T05_", "YM_T06_", "YM_T07_", "YM_T08_", "YM_T09_",
            "ROSETTA_M01_", "ROSETTA_T13_",
            "cl30_helical_schur_superfluid_monograph",
            "seeing_negatively_article_and_system_map",
            "Paper1_", "Paper2_", "Paper3_", "Paper4_", "Paper5_", "Paper6_",
        )):
            has_live_doi = True

        if has_live_doi:
            published.append(s)
        else:
            unpublished.append(s)

    return published, unpublished


def main() -> None:
    workspaces = [
        {
            "pipeline_id": "P1_YANG_MILLS_4D",
            "workspace_path": str(ROOT / "yang mills and the mass gap"),
            "target_unified_monograph": str(ROOT / "yang mills and the mass gap" / "paper" / "YANG_MILLS_UNIFIED_PIPELINE_MONOGRAPH.tex"),
            "status": "COMPLETED_REFERENCE_IMPLEMENTATION",
            "pipeline_stages": [
                "1. Holding-Disc 5-Energy Phase Space & Split-Disc Seam Geometry",
                "2. Block-LDU Schur Baseline Tare (U(1) 65.4505 -> 0) & SU(3) Edge-Mode Frame Matching (g_L = g_R)",
                "3. Hermitian Strang-Trotter Relational Clocks & Feshbach Resonance Decay",
                "4. Balaban/Alpoge Chained Running-Coupling & Dyadic Block Contraction",
                "5. Null-Cone Gravity (2611.34924v1), Bell Qubits, P-N & Torus Semiconductors (88.2%), Chiplet 4x FLOPs & Landauer Floor",
            ],
        },
        {
            "pipeline_id": "P2_HODGE_CONJECTURE",
            "workspace_path": str(ROOT / "hodge conjecture"),
            "target_unified_monograph": str(ROOT / "hodge conjecture" / "paper" / "HODGE_UNIFIED_CHIRAL_SPIN8_SYZYGY_AND_MODULI_PIPELINE.tex"),
            "status": "READY_FOR_HYDROGEN_BATCH",
            "pipeline_stages": [
                "1. Algebraic Cycle Cone & Holding-Disc Triality Prologue (diag(16, 432, 1152))",
                "2. Sp(8) Symplectic Bulk Bowl Subtraction (Schur Tare) & Edge-Mode Period Matching",
                "3. Split-Disc Chiral Half-Spinor Reconstruction (2 Z_CM = T_ch)",
                "4. CY4 Koszul Syzygy Hilbert Cascade [1..426] & Period Variation Flow",
                "5. Cross-Pipeline Bridges to Yang-Mills Self-Duality, Optical Polarization Chips & Moduli Stability",
            ],
        },
        {
            "pipeline_id": "P3_RIEMANN_HYPOTHESIS",
            "workspace_path": str(ROOT / "rheihman hypothesis"),
            "target_unified_monograph": str(ROOT / "rheihman hypothesis" / "paper" / "RIEMANN_UNIFIED_EXTERIOR_WEDGE_DISPERSION_AND_WEIL_PIPELINE.tex"),
            "status": "READY_FOR_HYDROGEN_BATCH",
            "pipeline_stages": [
                "1. Multiplicative Prime Wavepacket State & Relational Mellin Clock Prologue",
                "2. Anchor Rank-1 Tare (|b><1| subtraction, 94.70% L2 core, superdiag 1.22e-55)",
                "3. Split-Domain Chiral Kernel Reconstruction (K_half + K_half^T = 4 T_ch)",
                "4. Exterior Wedge Positivity, Alpoge-Style Dispersion/Uncertainty & Weil Quadratic Form",
                "5. Cross-Pipeline Bridges to Gauge Running Couplings, Signal-Processing Filterbanks & Thermal Noise Floors",
            ],
        },
        {
            "pipeline_id": "P4_NAVIER_STOKES_AND_COMPUTE",
            "workspace_path": str(ROOT / "tubulance"),
            "target_unified_monograph": str(ROOT / "tubulance" / "paper" / "NAVIER_STOKES_PFAFFIAN_AND_SILICON_SCHUR_UNIFIED_PIPELINE.tex"),
            "status": "READY_FOR_HYDROGEN_BATCH",
            "pipeline_stages": [
                "1. Solenoidal Vortex Holding-Disc & Helical Tube Prologue",
                "2. Pressure-Poisson & Guyan Block-Schur Tare (S_Schur = 2660.0, 50% Half / 75% Quarter)",
                "3. Split-Disc Helical Chirality & Skew-Symmetric Pfaffian Factorization (det M = Pf^2)",
                "4. Multiscale N=512..8192 Sparse Solver Scaling & Enstrophy Cascade",
                "5. Silicon Chiplet Interconnect Compression (4x FLOPs, 50% SRAM), Perimeter Micro-Cooling & Landauer Limits",
            ],
        },
        {
            "pipeline_id": "P5_BIRCH_SWINNERTON_DYER",
            "workspace_path": str(ROOT / "birch and swinnerton dyer"),
            "target_unified_monograph": str(ROOT / "birch and swinnerton dyer" / "paper" / "BSD_UNIFIED_MODULAR_SELMER_AND_CASSELS_TATE_PIPELINE.tex"),
            "status": "READY_FOR_HYDROGEN_BATCH",
            "pipeline_stages": [
                "1. Elliptic Period Lattice Torus & Modular E4 Weight Prologue",
                "2. Local-Global Baseline Tare & Height Pairing Gram Orthogonality",
                "3. Cassels-Tate Skew-Symmetric Split Pairing (det M = Pf(M)^2 -> even Sha rank)",
                "4. 2-Descent Exact Sequence & Selmer Rank Pipeline (dim Sel_p = r + dim Sha[p])",
                "5. Cross-Pipeline Bridges to Cryptographic ECC Hardware, Torus Winding & Error-Correcting Codes",
            ],
        },
        {
            "pipeline_id": "P6_UNIT_DISTANCE_AND_RELATIONAL_CHIP_GEOMETRY",
            "workspace_path": str(ROOT / "unit distance complexity"),
            "target_unified_monograph": str(ROOT / "unit distance complexity" / "paper" / "UDC_UNIFIED_RELATIONAL_CLOCK_RIGIDITY_AND_CHIP_PIPELINE.tex"),
            "status": "READY_FOR_HYDROGEN_BATCH",
            "pipeline_stages": [
                "1. Unit-Chord Holding-Disc Rigidity & Discrete Causal Graph Prologue",
                "2. Cayley-Menger & Incidence Baseline Subtraction",
                "3. Split-Graph Cutset Seam & Edge-Charge Matching Across Subgraphs",
                "4. Spectral Turan/Crossing Bounds & Relational Clock Synchronization",
                "5. VLSI Floorplanning, Wirelength/Thermal Routing Limits & Quantum Graph States",
            ],
        },
    ]

    total_pub = 0
    total_unpub = 0
    for item in workspaces:
        ws_dir = Path(item["workspace_path"])
        if ws_dir.exists():
            pub, unpub = collect_zenodo_published_folders(ws_dir)
        else:
            pub, unpub = [], []
        item["published_locked_count"] = len(pub)
        item["unpublished_to_consolidate_count"] = len(unpub)
        item["published_locked_tex"] = pub
        item["unpublished_source_tex"] = unpub
        total_pub += len(pub)
        total_unpub += len(unpub)

    manifest = {
        "schema_version": "1.0.0",
        "reference_model_paper": "arXiv:2611.34924v1 (An algebraic quantization of gravity from the null cone)",
        "base_template_tex": str(VAULT_BIG_PIC / "Templates" / "UNIFIED_PIPELINE_PAPER_BASE_TEMPLATE.tex"),
        "reference_compiled_monograph_tex": str(ROOT / "yang mills and the mass gap" / "paper" / "YANG_MILLS_UNIFIED_PIPELINE_MONOGRAPH.tex"),
        "author_lock": "Qamar Munawer",
        "forbidden_metadata": ["Rosetta", "rosetta", "university", "institution", "email", "city"],
        "methodology_disclosure": "In this research investigation, ai is being used as a tool.",
        "total_published_locked_tex_preserved": total_pub,
        "total_unpublished_micro_papers_to_consolidate": total_unpub,
        "pipelines": workspaces,
    }

    out_file = VAULT_BIG_PIC / "UNPUBLISHED_TO_UNIFIED_PIPELINE_CONSOLIDATION_MANIFEST.json"
    out_file.parent.mkdir(parents=True, exist_ok=True)
    out_file.write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"Wrote {out_file} | locked published={total_pub}, unpublished to consolidate={total_unpub}")


if __name__ == "__main__":
    main()
