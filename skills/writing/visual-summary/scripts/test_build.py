"""Tests for build.py. Run: python3 -m unittest discover -s scripts

The build tests need xelatex and are skipped without it.
"""
import re
import shutil
import tempfile
import unittest
from pathlib import Path

import build

SKILL = Path(__file__).resolve().parent.parent
FIELDGUIDE = (
    "\\documentclass{fieldguide}\\title{T}\\shorttitle{T}\\begin{document}\\maketitle\n"
    "%s\n\\end{document}\n"
)
HANDBOOK = "\\documentclass{handbook}\\title{T}\\shorttitle{T}\\begin{document}\n%s\n\\end{document}\n"


class FindProblems(unittest.TestCase):
    def test_reports_visible_overrun(self):
        log = "Overfull \\hbox (12.5pt too wide) in paragraph at lines 4--5"
        self.assertEqual(
            build.find_problems(log),
            ["Content passes the right edge by 12.5pt in paragraph at lines 4--5"],
        )

    def test_ignores_invisible_overrun(self):
        self.assertEqual(build.find_problems("Overfull \\hbox (0.4pt too wide) at line 4"), [])

    def test_reports_missing_character(self):
        log = "Missing character: There is no X in font Y!"
        self.assertEqual(build.find_problems(log), [log])

    def test_reports_repeated_problem_once(self):
        log = "Missing character: There is no X in font Y!\n" * 2
        self.assertEqual(len(build.find_problems(log)), 1)


@unittest.skipUnless(shutil.which("xelatex"), "xelatex is not installed")
class Build(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.folder = Path(temp.name)

    def build_text(self, text):
        source = self.folder / "summary.tex"
        source.write_text(text)
        return build.build(source)

    def test_examples_build_clean(self):
        for name in ("handbook", "fieldguide"):
            with self.subTest(name):
                source = self.folder / f"{name}.tex"
                shutil.copyfile(SKILL / "examples" / source.name, source)
                self.assertEqual(build.build(source)[1], [])

    def test_leaves_only_source_and_pdf(self):
        self.build_text(FIELDGUIDE % "Text")
        self.assertEqual(
            sorted(p.name for p in self.folder.iterdir()), ["summary.pdf", "summary.tex"]
        )

    def test_every_recipe_fits_a_column(self):
        reference = (SKILL / "references" / "authoring.md").read_text()
        recipes = re.findall(r"```latex\n(\\begin\{tikzpicture\}.*?)```", reference, re.S)
        self.assertGreater(len(recipes), 0)
        body = "\n".join(f"\\begin{{drawing}}{r}\\end{{drawing}}" for r in recipes)
        self.assertEqual(self.build_text(FIELDGUIDE % body)[1], [])

    def test_reports_topic_past_one_page(self):
        body = "\\topic{A}{B}" + "Some words. \\par " * 80
        self.assertEqual(self.build_text(HANDBOOK % body)[1], ["Topic 1 runs past one page"])

    def test_reports_wide_drawing(self):
        body = "\\begin{drawing}\\tikz\\draw (0,0) -- (12,0);\\end{drawing}"
        self.assertIn("Drawing too wide", self.build_text(FIELDGUIDE % body)[1][0])

    def test_shows_tex_error(self):
        with self.assertRaisesRegex(build.BuildError, "Undefined control sequence"):
            self.build_text(FIELDGUIDE % "\\nosuchcommand")


if __name__ == "__main__":
    unittest.main()
