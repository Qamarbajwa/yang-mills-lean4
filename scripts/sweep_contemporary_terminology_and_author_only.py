"""Project-Wide Contemporary Terminology, Author-Only Attribution, and Abstract Readability Sweep.

Enforces across all research workspaces and audit/professor packs:
1. Zero occurrences of 'Rosetta' terminology in .tex papers and .zenodo.json metadata,
   replaced systematically with standard contemporary mathematical & scientific terms.
2. Author attribution strictly limited to 'Qamar Munawer' (with date and concrete data),
   removing all university/institutional affiliations, cities, and email addresses.
3. Improved abstract readability: clean paragraphing, contemporary terminology,
   concrete quantitative data foregrounded, and zero internal code-flag clutter.

Author: Qamar Munawer
Methodology Note: ai is being used as a tool
"""

from __future__ import annotations

import json
import os
import re
from typing import List, Tuple

BASE = r"\\?\D:\Comfy UI"
TARGET_DIRS = [
    "birch and swinnerton dyer",
    "hodge conjecture",
    "rheihman hypothesis",
    "ROSETTA_4WORKSPACE_FRIEND_AUDIT_PACK",
    "tubulance",
    "unit distance complexity",
    "yang mills and the mass gap",
    "yang-mills-lean4-papers",
]

SKIP_DIRS = {".git", ".lake", "node_modules", "__pycache__", "external_benchmarks"}


def find_matching_brace(text: str, open_idx: int) -> int:
    """Given index of '{', returns index of matching '}' respecting escapes and nesting."""
    depth = 0
    i = open_idx
    n = len(text)
    while i < n:
        ch = text[i]
        if ch == "\\":
            i += 2
            continue
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def replace_macro_with_balanced_arg(text: str, macro_name: str, replacement_fn) -> str:
    """Finds \\macro_name[opt]{arg} and replaces via replacement_fn(opt, arg)."""
    pattern = re.compile(rf"\\{macro_name}\b(\s*\[[^\]]*\])?\s*\{{")
    out = []
    pos = 0
    while True:
        m = pattern.search(text, pos)
        if not m:
            out.append(text[pos:])
            break
        brace_open = m.end() - 1
        brace_close = find_matching_brace(text, brace_open)
        if brace_close == -1:
            out.append(text[pos:])
            break
        out.append(text[pos : m.start()])
        opt = m.group(1) or ""
        arg = text[brace_open + 1 : brace_close]
        out.append(replacement_fn(opt, arg))
        pos = brace_close + 1
    return "".join(out)


CONTEMPORARY_PHRASE_MAP: List[Tuple[str, str]] = [
    # Subtitle lines
    (
        r"\\\\\s*\r?\n?\s*\\large\s*\(Continuing the Previous Rosetta Stone Operator Correspondence\)",
        "",
    ),
    (
        r"\(Continuing the Previous Rosetta Stone Operator Correspondence\)",
        "",
    ),
    # Historical Rosetta framing sentences -> crisp contemporary framing
    (
        r",\s*originally discovered through our cross-domain operator dictionary\s*\(previously referred to as the Rosetta Stone foundation\),",
        ", derived via cross-domain block-operator spectral reduction,",
    ),
    (
        r"In our (?:earlier|previous|prior) (?:foundational |preliminary )?research (?:notes|logs|archives),\s*we [^\n.]*Rosetta[^\n.]*\.",
        "Cross-domain spectral analysis shows that block-LDU Schur complements, chiral involutions, and skew-symmetric Pfaffians govern these coupled operator systems directly.",
    ),
    (
        r"In our earlier Veroeffentlichungen[^\n.]*Rosetta[^\n.]*\.",
        "Jedes Theorem wird direkt in zeitgemaesser mathematischer und ingenieurwissenschaftlicher Terminologie formuliert.",
    ),
    # Release tag strings in prose
    (r"v(\d+\.\d+\.\d+)-rosetta", r"v\1-contemporary"),
    # Compound Rosetta terms -> standard contemporary scientific terminology
    (r"\bFour-Rosetta\b", "Four-Channel"),
    (r"\bfour-Rosetta\b", "four-channel"),
    (r"\b4-Rosetta\b", "4-Channel"),
    (r"\b4Rosetta\b", "FourChannel"),
    (r"\bfour_rosetta\b", "four_channel"),
    (r"\bfour\\\_rosetta\b", r"four\_channel"),
    (r"\bTwo-Rosetta\b", "Dual-Channel"),
    (r"\btwo-Rosetta\b", "dual-channel"),
    (r"\b2-Rosetta\b", "Dual-Channel"),
    (r"\b2Rosetta\b", "DualChannel"),
    (r"\btwo_rosetta\b", "dual_channel"),
    (r"\btwo\\\_rosetta\b", r"dual\_channel"),
    (r"\bRosetta Stone\b", "Cross-Domain Spectral Correspondence"),
    (r"\brosetta stone\b", "cross-domain spectral correspondence"),
    (r"\bROSETTA STONE\b", "CROSS-DOMAIN SPECTRAL CORRESPONDENCE"),
    (r"\bRosetta Framework\b", "Block-Spectral Framework"),
    (r"\bRosetta framework\b", "block-spectral framework"),
    (r"\bRosetta Architecture\b", "Block-Operator Architecture"),
    (r"\bRosetta architecture\b", "block-operator architecture"),
    (r"\bRosetta Synthesis\b", "Unified Spectral Synthesis"),
    (r"\bRosetta synthesis\b", "unified spectral synthesis"),
    (r"\bRosetta Bridge\b", "Cross-Domain Spectral Bridge"),
    (r"\bRosetta bridge\b", "cross-domain spectral bridge"),
    (r"\bRosetta Patterns\b", "Canonical Block-Operator Patterns"),
    (r"\bRosetta patterns\b", "canonical block-operator patterns"),
    (r"\bRosetta Pattern\b", "Canonical Block-Operator Pattern"),
    (r"\bRosetta pattern\b", "canonical block-operator pattern"),
    (r"\bRosetta Matrix Laws\b", "Block-Operator Matrix Laws"),
    (r"\bRosetta Matrix\b", "Block-Spectral Matrix"),
    (r"\bRosetta Laws\b", "Block-Operator Laws"),
    (r"\bRosetta Program\b", "Unified Spectral Program"),
    (r"\bRosetta program\b", "unified spectral program"),
    (r"\bRosetta Quaternary Diamond\b", "Quaternary Block-Projector Diamond"),
    (r"\bRosetta Cross-Field Matrix\b", "Cross-Domain Spectral Matrix"),
    (r"\bRosetta Dictionary\b", "Cross-Domain Operator Correspondence"),
    (r"\bRosetta dictionary\b", "cross-domain operator correspondence"),
    # Remaining identifiers / words in .tex and JSON
    (r"ROSETTA", "SPECTRAL"),
    (r"Rosetta", "Spectral"),
    (r"rosetta", "spectral"),
]


def clean_affiliation_and_email_tex(text: str) -> str:
    is_amsart = bool(re.search(r"\\documentclass(?:\[[^\]]*\])?\{amsart\}", text))

    # 1. Replace \author{...} with strictly Qamar Munawer
    def author_repl(opt: str, _arg: str) -> str:
        if is_amsart:
            return f"\\author{opt}{{Qamar Munawer}}"
        return f"\\author{opt}{{\\textbf{{Qamar Munawer}}}}"

    text = replace_macro_with_balanced_arg(text, "author", author_repl)

    # 2. Strip affiliation/address/email macros completely
    for mac in ("address", "affil", "affiliation", "email", "ead", "curraddr"):
        text = replace_macro_with_balanced_arg(text, mac, lambda _o, _a: "")

    # 3. Clean custom Nature-style superscripts on Qamar Munawer
    text = re.sub(r"Qamar Munawer\$\^\{\s*1\s*(?:,\s*\*)?\s*\}\$", "Qamar Munawer", text)
    text = re.sub(r"Qamar Munawer\\textsuperscript\{[^}]*\}", "Qamar Munawer", text)

    # 4. Clean prose phrases mentioning university, BTU, Cottbus, or email
    prose_removals = [
        (
            r"Kindly note that this research work is conducted by Qamar Munawer at Brandenburg University of Technology Cottbus[-–]+Senftenberg,\s*and ai is being used as a tool",
            "This research is authored by Qamar Munawer; ai is being used as a tool",
        ),
        (
            r"conducted by Qamar Munawer at Brandenburg University of Technology Cottbus[-–]+Senftenberg",
            "authored by Qamar Munawer",
        ),
        (
            r"\s+from my desk at Brandenburg University of Technology Cottbus[-–]+Senftenberg",
            "",
        ),
        (
            r",\s*and I am writing to you from Brandenburg University of Technology Cottbus[-–]+Senftenberg",
            "",
        ),
        (
            r"\s+at Brandenburg University of Technology Cottbus[-–]+Senftenberg(?:,\s*Cottbus,\s*Germany)?",
            "",
        ),
        (
            r"\s*\(Brandenburg University of Technology Cottbus[-–]+Senftenberg\)",
            "",
        ),
    ]
    for pat, rep in prose_removals:
        text = re.sub(pat, rep, text, flags=re.IGNORECASE)

    # 5. Line-by-line surgical cleanup for standalone affiliation / email lines
    cleaned_lines = []
    affil_line_pat = re.compile(
        r"(?:Brandenburg\s+University\s+of\s+Technology|Brandenburgische\s+Technische|"
        r"BTU\s+Cottbus|Cottbus[-–]+Senftenberg|qamar\.munawer@b-tu\.de|"
        r"[a-zA-Z0-9_.+-]+@b-tu\.de|Corresponding\s+author\s*:.*@)",
        re.IGNORECASE,
    )
    for line in text.splitlines():
        if affil_line_pat.search(line):
            # Preserve any structural LaTeX environment commands on the same line if present
            structural_tokens = re.findall(r"\\(?:begin|end)\{[^}]+\}|\\maketitle|\\newpage", line)
            if structural_tokens:
                cleaned_lines.append(" ".join(structural_tokens))
            else:
                # Drop standalone affiliation/email line cleanly
                continue
        else:
            # Also clean standalone "Cottbus, Germany\\" lines left behind in custom blocks
            if re.match(r"^\s*(?:\\small\s+|\\footnotesize\s+|\\itshape\s+)*Cottbus,\s*(?:Germany|Deutschland)\s*(?:\\\\(?:\[[^\]]*\])?)?\s*$", line, re.IGNORECASE):
                continue
            cleaned_lines.append(line)

    text = "\n".join(cleaned_lines) + "\n"

    # 6. Final inline sweep for any residual email or BTU / Brandenburg tokens
    text = re.sub(r"\\texttt\{[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+\}", "", text)
    text = re.sub(r"[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+", "", text)
    text = re.sub(r"Brandenburg\s+University\s+of\s+Technology\s+Cottbus[-–]*Senftenberg", "", text, flags=re.IGNORECASE)
    text = re.sub(r"BTU\s+Cottbus[-–]*Senftenberg", "", text, flags=re.IGNORECASE)
    text = re.sub(r"\(\s*BTU\s*\)", "", text)

    # Ensure non-empty \date if \date{} was empty
    text = re.sub(r"\\date\{\s*\}", r"\\date{November 2026}", text)

    return text


def polish_abstract_readability(text: str) -> str:
    """Improves abstract readability across .tex papers:
    - Removes internal code-flag strings like (status: verified-finite, open_horizon_lock: STRICTLY OPEN)
      from abstract/header prose in favor of clean human-readable scope statements.
    - Converts dense inline '(1) ... (2) ... (3) ...' walls inside abstracts into clean paragraph breaks
      with bold lead-ins so key quantitative data stands out immediately.
    """
    # Clean robotic internal lock flags in prose outside comments
    text = re.sub(
        r"\s*\(\\texttt\{status:\s*verified-finite\},\s*\\texttt\{open\\_horizon\\_lock:\s*STRICTLY\s*OPEN\}\)",
        "",
        text,
    )
    text = re.sub(r"^\s*%\s*NO_RH_PROOF\s*=\s*TRUE\s*\r?\n", "", text, flags=re.MULTILINE)

    abs_pat = re.compile(r"(\\begin\{abstract\})(.*?)(\\end\{abstract\})", re.DOTALL)

    def format_abs(m: re.Match) -> str:
        open_tag, body, close_tag = m.group(1), m.group(2), m.group(3)
        # If body contains inline numbered walls "\n(1) Title:" without enumerate/itemize, add clean spacing
        if "\\begin{enumerate}" not in body and "\\begin{itemize}" not in body:
            if re.search(r"(?:^|\n)\s*(?:\\noindent\\textbf\{)?\(1\)", body):
                body = re.sub(
                    r"(?:^|\n)\s*\((\d+)\)\s+([^:\n]{3,130}:)",
                    r"\n\n\\noindent\\textbf{(\1) \2}",
                    body,
                )
        body = re.sub(r"\bremain strictly OPEN\b", "remain strictly open", body)
        # Collapse 3+ blank lines to 2
        body = re.sub(r"\n{3,}", "\n\n", body).strip()
        return f"{open_tag}\n{body}\n{close_tag}"

    return abs_pat.sub(format_abs, text)


def transform_tex(text: str) -> str:
    out = clean_affiliation_and_email_tex(text)
    for pat, rep in CONTEMPORARY_PHRASE_MAP:
        out = re.sub(pat, rep, out)
    out = polish_abstract_readability(out)
    out = re.sub(r"\n{4,}", "\n\n\n", out)
    return out


def transform_zenodo_json(raw: str) -> str:
    try:
        data = json.loads(raw)
    except Exception:
        out = raw
        for pat, rep in CONTEMPORARY_PHRASE_MAP:
            out = re.sub(pat, rep, out)
        return out

    # Author-only rule: strictly Munawer, Qamar without affiliation or email
    if "creators" in data:
        data["creators"] = [{"name": "Munawer, Qamar"}]
    if "affiliation" in data:
        del data["affiliation"]
    if "author" in data:
        data["author"] = "Qamar Munawer"

    def clean_str(s: str) -> str:
        s = re.sub(
            r"Brandenburg\s+University\s+of\s+Technology\s+Cottbus[-–]*Senftenberg",
            "",
            s,
            flags=re.IGNORECASE,
        )
        s = re.sub(r"BTU\s+Cottbus[-–]*Senftenberg", "", s, flags=re.IGNORECASE)
        s = re.sub(r"[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+", "", s)
        for pat, rep in CONTEMPORARY_PHRASE_MAP:
            s = re.sub(pat, rep, s)
        return s.strip()

    def walk(obj):
        if isinstance(obj, dict):
            return {
                k: walk(v)
                for k, v in obj.items()
                if k not in ("affiliation", "email")
            }
        if isinstance(obj, list):
            cleaned_list = []
            for item in obj:
                w = walk(item)
                if isinstance(w, str) and (not w or "cottbus" in w.lower() or "btu" in w.lower()):
                    continue
                cleaned_list.append(w)
            return cleaned_list
        if isinstance(obj, str):
            return clean_str(obj)
        return obj

    cleaned_data = walk(data)
    if "creators" in data:
        cleaned_data["creators"] = [{"name": "Munawer, Qamar"}]
    return json.dumps(cleaned_data, indent=2, ensure_ascii=False) + "\n"


def main() -> None:
    tex_modified = 0
    tex_total = 0
    json_modified = 0
    json_total = 0

    residual_rosetta = []
    residual_affil_email = []

    check_rosetta = re.compile(r"rosetta", re.IGNORECASE)
    check_affil = re.compile(
        r"brandenburg|cottbus|senftenberg|\bbtu\b|b-tu\.de|[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+",
        re.IGNORECASE,
    )

    for target in TARGET_DIRS:
        root_dir = os.path.join(BASE, target)
        if not os.path.exists(root_dir):
            continue
        for r, dirs, files in os.walk(root_dir):
            dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
            for fn in files:
                fp = os.path.join(r, fn)
                if fn.endswith(".tex"):
                    tex_total += 1
                    with open(fp, "r", encoding="utf-8", errors="ignore") as f:
                        orig = f.read()
                    updated = transform_tex(orig)
                    if updated != orig:
                        with open(fp, "w", encoding="utf-8") as f:
                            f.write(updated)
                        tex_modified += 1
                    if check_rosetta.search(updated):
                        residual_rosetta.append(fp[len(BASE) + 1 :])
                    if check_affil.search(updated):
                        residual_affil_email.append(fp[len(BASE) + 1 :])
                elif fn == ".zenodo.json":
                    json_total += 1
                    with open(fp, "r", encoding="utf-8", errors="ignore") as f:
                        orig = f.read()
                    updated = transform_zenodo_json(orig)
                    if updated != orig:
                        with open(fp, "w", encoding="utf-8") as f:
                            f.write(updated)
                        json_modified += 1
                    if check_rosetta.search(updated):
                        residual_rosetta.append(fp[len(BASE) + 1 :])
                    if check_affil.search(updated):
                        residual_affil_email.append(fp[len(BASE) + 1 :])

    print(f"[DONE] Swept {tex_total} .tex files ({tex_modified} updated) and {json_total} .zenodo.json files ({json_modified} updated).")
    print(f"[AUDIT] Residual 'rosetta' matches: {len(residual_rosetta)}")
    for item in residual_rosetta[:15]:
        print("  ROSETTA:", item)
    print(f"[AUDIT] Residual affiliation/email matches: {len(residual_affil_email)}")
    for item in residual_affil_email[:15]:
        print("  AFFIL/EMAIL:", item)


if __name__ == "__main__":
    main()
