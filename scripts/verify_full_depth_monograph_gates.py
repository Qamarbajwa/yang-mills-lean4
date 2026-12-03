r"""
Hard Automated Quality & Depth Gate Verifier for Hydrogen's Unified Pipeline Monographs (P1..P7).
Fails with non-zero exit code unless EVERY checked monograph meets true arXiv:2611.34924v1-style
monograph standards:
  1. Compiled PDF >= 20 pages (compiled twice with pdflatex, 0 undefined references/citations)
  2. >= 40 display equation/align environments AND >= 8 subequations groups
  3. >= 12 subsections across main text + >= 3 Technical Appendices (\section inside \appendix)
  4. >= 3 inline TikZ figures (\begin{tikzpicture}) AND >= 3 data/verification tables
  5. >= 12 bibliography items (\bibitem)
  6. ZERO isolated \begin{theorem} / \begin{lemma} / \begin{proposition} boxes in main text
  7. ZERO matches for Rosetta|rosetta|Brandenburg|Cottbus|@b-tu
  8. Strictly `\author{Qamar Munawer}` + AI tool methodology note
  9. Zero severe Overfull \hbox (> 10pt)

Usage:
  python scripts/verify_full_depth_monograph_gates.py              # checks all P1..P6
  python scripts/verify_full_depth_monograph_gates.py P2_HODGE     # checks single pipeline
"""

from __future__ import annotations
import re
import subprocess
import sys
from pathlib import Path


TARGETS = {
    "P1_YM": Path(r"D:\Comfy UI\yang mills and the mass gap\paper\YANG_MILLS_UNIFIED_PIPELINE_MONOGRAPH.tex"),
    "P2_HODGE": Path(r"D:\Comfy UI\hodge conjecture\paper\HODGE_UNIFIED_CHIRAL_SPIN8_SYZYGY_AND_MODULI_PIPELINE.tex"),
    "P3_RH": Path(r"D:\Comfy UI\rheihman hypothesis\paper\RIEMANN_UNIFIED_EXTERIOR_WEDGE_DISPERSION_AND_WEIL_PIPELINE.tex"),
    "P4_NS": Path(r"D:\Comfy UI\tubulance\paper\NAVIER_STOKES_PFAFFIAN_AND_SILICON_SCHUR_UNIFIED_PIPELINE.tex"),
    "P5_BSD": Path(r"D:\Comfy UI\birch and swinnerton dyer\paper\BSD_UNIFIED_MODULAR_SELMER_AND_CASSELS_TATE_PIPELINE.tex"),
    "P6_UDC": Path(r"D:\Comfy UI\unit distance complexity\paper\UDC_UNIFIED_RELATIONAL_CLOCK_RIGIDITY_AND_CHIP_PIPELINE.tex"),
    "P7_TIME_GRAVITY": Path(r"D:\Comfy UI\yang mills and the mass gap\paper\TIME_AND_GRAVITY_UNIFIED_PIPELINE_MONOGRAPH.tex"),
    "P8_GRAVITY_MAGNETISM": Path(r"D:\Comfy UI\yang mills and the mass gap\paper\GRAVITY_AND_MAGNETISM_UNIFIED_PIPELINE_MONOGRAPH.tex"),
    "P9_QG_SCIENTIFIC": Path(r"D:\Comfy UI\yang mills and the mass gap\paper\STRUCTURAL_LAWS_OF_QUANTUM_GRAVITATIONAL_REGIMES.tex"),
    "P10_COMMON_READER": Path(r"D:\Comfy UI\yang mills and the mass gap\paper\HOW_ENERGY_TIME_MAGNETISM_AND_GRAVITY_FIT_TOGETHER_FOR_EVERYONE.tex"),
}

NO_PIPELINE_WORD_TARGETS = {"P9_QG_SCIENTIFIC", "P10_COMMON_READER"}

FORBIDDEN_RE = re.compile(r"Rosetta|rosetta|Brandenburg|Cottbus|@b-tu")


def check_one(code: str, tex_path: Path) -> list[str]:
    errors: list[str] = []
    if not tex_path.exists():
        return [f"{code}: missing {tex_path}"]

    for pass_num in (1, 2):
        res = subprocess.run(
            ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", tex_path.name],
            cwd=str(tex_path.parent),
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        if res.returncode != 0:
            return [f"{code}: pdflatex pass {pass_num} FAILED:\n{res.stdout[-1200:]}"]

    txt = tex_path.read_text(encoding="utf-8", errors="ignore")
    lg = tex_path.with_suffix(".log").read_text(encoding="utf-8", errors="ignore")

    m_pg = re.search(r"Output written on .*?\(\s*(\d+)\s*p\s*a\s*g\s*e", lg, re.DOTALL)
    pages = int(m_pg.group(1)) if m_pg else 0
    subsecs = len(re.findall(r"\\subsection\{", txt))
    subeq = len(re.findall(r"\\begin\{subequations\}", txt))
    eqs = len(re.findall(r"\\begin\{(equation|align|gather|multline)\*?\}", txt))
    tikz = len(re.findall(r"\\begin\{tikzpicture\}", txt))
    tables = len(re.findall(r"\\begin\{(table|longtable)", txt))
    bibs = len(re.findall(r"\\bibitem", txt))
    app_secs = len(re.findall(r"\\section\{", txt.split("\\appendix", 1)[1])) if "\\appendix" in txt else 0
    thm_boxes = len(re.findall(r"\\begin\{(theorem|lemma|proposition|corollary)\}", txt))
    forb = FORBIDDEN_RE.findall(txt)
    undef = re.findall(r"LaTeX Warning: (?:Reference|Citation) .*? undefined", lg)
    severe_overfull = [float(x) for x in re.findall(r"Overfull \\hbox \(([0-9.]+)pt too wide\)", lg) if float(x) > 10.0]

    print(
        f"[{code}] pages={pages} | subsecs={subsecs} | app_secs={app_secs} | "
        f"eqs={eqs} | subeq={subeq} | tikz={tikz} | tables={tables} | bibs={bibs} | "
        f"severe_overfull={len(severe_overfull)}"
    )

    if pages < 20:
        errors.append(f"{code}: pages={pages} < 20 minimum")
    if eqs < 40:
        errors.append(f"{code}: display equations={eqs} < 40 minimum")
    if subeq < 8:
        errors.append(f"{code}: subequations={subeq} < 8 minimum")
    if subsecs < 12:
        errors.append(f"{code}: subsections={subsecs} < 12 minimum")
    if app_secs < 3:
        errors.append(f"{code}: appendix sections={app_secs} < 3 minimum")
    if tikz < 3:
        errors.append(f"{code}: tikz figures={tikz} < 3 minimum")
    if tables < 3:
        errors.append(f"{code}: tables={tables} < 3 minimum")
    if bibs < 12:
        errors.append(f"{code}: bibitems={bibs} < 12 minimum")
    if thm_boxes > 0:
        errors.append(f"{code}: contains {thm_boxes} isolated theorem/lemma boxes (must be 0)")
    if forb:
        errors.append(f"{code}: forbidden tokens found: {forb[:5]}")
    if code in NO_PIPELINE_WORD_TARGETS and re.search(r"\bpipeline\b", txt, re.IGNORECASE):
        errors.append(f"{code}: contains internal jargon word 'pipeline' (must be 0 for audience-tailored papers)")
    if "\\author{Qamar Munawer}" not in txt:
        errors.append(f"{code}: missing exact '\\author{{Qamar Munawer}}'")
    if "ai is being used as a tool" not in txt:
        errors.append(f"{code}: missing AI disclosure note")
    if undef:
        errors.append(f"{code}: undefined refs/citations: {undef[:5]}")
    if severe_overfull:
        errors.append(f"{code}: severe overfull \\hbox (>10pt): {severe_overfull}")
    return errors


def main() -> None:
    filt = sys.argv[1].upper() if len(sys.argv) > 1 else None
    all_errors: list[str] = []
    for code, path in TARGETS.items():
        if filt and filt not in code:
            continue
        all_errors.extend(check_one(code, path))
    if all_errors:
        print("\n=== GATE FAILURES ===")
        for e in all_errors:
            print(" -", e)
        sys.exit(1)
    print("\nALL FULL-DEPTH MONOGRAPH GATES PASSED.")


if __name__ == "__main__":
    main()
