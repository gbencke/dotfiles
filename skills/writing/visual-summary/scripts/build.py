#!/usr/bin/env python3
"""Build a visual summary and report layout problems.

Usage: build.py summary.tex [--preview DIR]

Writes summary.pdf next to the source. Auxiliary files stay in a temporary
directory. With --preview, also writes one PNG per page to DIR.
Exit codes: 0 clean, 1 built with layout problems, 2 not built.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ASSETS = Path(__file__).resolve().parent.parent / "assets"
PASSES = 3  # contents list, then page references, then settle
TIMEOUT_SECONDS = 180
OVERFULL_LIMIT_PT = 3.0  # smaller overruns are not visible

OVERFULL = re.compile(r"Overfull \\([hv])box \(([\d.]+)pt too (?:wide|high)\)(.*)")
NAMED_PROBLEMS = re.compile(
    r"(Topic \d+ runs past one page|Drawing too wide: .*|Missing character: .*"
    r"|(?:Reference|Citation) .* undefined.*)"
)


class BuildError(Exception):
    """The PDF could not be built."""


def find_problems(log: str) -> list[str]:
    """Return each distinct layout problem recorded in a XeLaTeX log."""
    problems = []
    for line in log.splitlines():
        overfull = OVERFULL.search(line)
        if overfull:
            direction, points, place = overfull.groups()
            if float(points) > OVERFULL_LIMIT_PT:
                edge = "right" if direction == "h" else "bottom"
                problems.append(f"Content passes the {edge} edge by {points}pt{place}")
            continue
        named = NAMED_PROBLEMS.search(line)
        if named:
            problems.append(named.group(1).strip())
    return list(dict.fromkeys(problems))


def tex_error(output: str) -> str:
    """Return the part of xelatex output that starts at the first error."""
    start = output.find("\n!")
    return output[start:start + 1500].strip() if start >= 0 else output[-1500:].strip()


def require_tools(names: list[str]) -> None:
    missing = [name for name in names if shutil.which(name) is None]
    if missing:
        raise BuildError(
            f"Missing: {', '.join(missing)}. Install TeX Live (xelatex) and Poppler (pdftoppm)."
        )


def compile_tex(source: Path, build_dir: Path) -> str:
    """Compile source into build_dir and return the log of the last pass."""
    env = os.environ | {
        "TEXINPUTS": f"{ASSETS}{os.pathsep}{os.environ.get('TEXINPUTS', '')}{os.pathsep}",
        "max_print_line": "1000",  # keep each warning on one line
    }
    command = [
        "xelatex", "-no-shell-escape", "-interaction=nonstopmode", "-halt-on-error",
        f"-output-directory={build_dir}", source.name,
    ]
    for _ in range(PASSES):
        try:
            run = subprocess.run(
                command, cwd=source.parent, env=env, capture_output=True,
                text=True, errors="replace", timeout=TIMEOUT_SECONDS, check=False,
            )
        except subprocess.TimeoutExpired as error:
            raise BuildError(f"xelatex ran past {TIMEOUT_SECONDS}s on {source.name}") from error
        if run.returncode != 0:
            raise BuildError(f"xelatex failed on {source.name}:\n{tex_error(run.stdout)}")
    return (build_dir / f"{source.stem}.log").read_text(errors="replace")


def render_preview(pdf: Path, preview_dir: Path) -> None:
    preview_dir.mkdir(parents=True, exist_ok=True)
    for old_page in preview_dir.glob(f"{pdf.stem}-page-*.png"):
        old_page.unlink()
    subprocess.run(
        ["pdftoppm", "-r", "90", "-png", str(pdf), str(preview_dir / f"{pdf.stem}-page")],
        check=True, timeout=TIMEOUT_SECONDS,
    )


def build(source: Path, preview_dir: Path | None = None) -> tuple[Path, list[str]]:
    """Build the PDF next to source. Return its path and the layout problems."""
    if source.suffix != ".tex" or not source.is_file():
        raise BuildError(f"Not a .tex file: {source}")
    require_tools(["xelatex"] + (["pdftoppm"] if preview_dir else []))
    source = source.resolve()
    with tempfile.TemporaryDirectory(prefix="visual-summary-") as temp:
        log = compile_tex(source, Path(temp))
        pdf = source.with_suffix(".pdf")
        shutil.copyfile(Path(temp) / pdf.name, pdf)
    if preview_dir:
        render_preview(pdf, preview_dir)
    return pdf, find_problems(log)


def main() -> int:
    parser = argparse.ArgumentParser(description="Build a visual summary PDF.")
    parser.add_argument("source", type=Path)
    parser.add_argument("--preview", type=Path, metavar="DIR", help="write one PNG per page here")
    args = parser.parse_args()
    try:
        pdf, problems = build(args.source, args.preview)
    except BuildError as error:
        print(error, file=sys.stderr)
        return 2
    print(f"Built {pdf}")
    for problem in problems:
        print(f"PROBLEM: {problem}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
