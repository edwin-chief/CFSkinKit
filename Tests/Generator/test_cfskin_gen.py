"""Tests for Scripts/cfskin-gen. Requires SwiftGen on PATH.

Run: python3 -m unittest discover -s Tests/Generator -v
"""
import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GENERATOR = ROOT / "Scripts" / "cfskin-gen"


def write(path: Path, text: str) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")
    return path


def colorset(catalog: Path, name: str, with_value: bool = True) -> None:
    colors = [{"idiom": "universal", "color": {"color-space": "srgb",
              "components": {"red": "1", "green": "0", "blue": "0", "alpha": "1"}}}] if with_value else []
    write(catalog / "Contents.json", '{"info":{"author":"xcode","version":1}}')
    write(catalog / f"{name}.colorset" / "Contents.json",
          json.dumps({"colors": colors, "info": {"author": "xcode", "version": 1}}))


@unittest.skipUnless(shutil.which("swiftgen"), "SwiftGen is not installed")
class GeneratorTests(unittest.TestCase):

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)

    def tearDown(self):
        self.temp.cleanup()

    def run_generator(self, config: dict, *flags):
        path = write(self.root / "cfskin.json", json.dumps(config))
        return subprocess.run([str(GENERATOR), "--config", str(path), *flags], capture_output=True, text=True)

    def output(self, name: str) -> str:
        return (self.root / "Generated" / name).read_text(encoding="utf-8")

    def test_strings_union_typed_arguments_and_default_language_order(self):
        write(self.root / "Res/en.lproj/Localizable.strings", '"title" = "Title";\n"count" = "%d items for %@";\n')
        write(self.root / "Res/fr.lproj/Localizable.strings", '"title" = "Titre";\n"only_fr" = "Seulement";\n')
        result = self.run_generator({"output": "Generated", "strings": {"directory": "Res"}})
        self.assertEqual(result.returncode, 0, result.stderr)
        text = self.output("SkinText+Generated.swift")
        self.assertIn('static let only_fr = SkinText("only_fr")', text)  # key union
        self.assertIn("static func count(_ p1: Int, _ p2: String) -> SkinText", text)
        self.assertIn("/// Title", text)  # `en` comes first when no order is given

    def test_invalid_keys_are_skipped_with_a_warning(self):
        write(self.root / "Res/en.lproj/Localizable.strings", '"ok" = "OK";\n"has space" = "x";\n')
        result = self.run_generator({"output": "Generated", "strings": {"directory": "Res"}})
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("has space", result.stderr)
        self.assertNotIn("has space", self.output("SkinText+Generated.swift"))

    def test_identifier_collision_fails(self):
        write(self.root / "Res/en.lproj/Localizable.strings", '"Title" = "A";\n"title" = "B";\n')
        result = self.run_generator({"output": "Generated", "strings": {"directory": "Res"}})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("collision", result.stderr)

    def test_empty_colorset_is_skipped(self):
        colorset(self.root / "Colors.xcassets", "accent")
        colorset(self.root / "Colors.xcassets", "empty", with_value=False)
        result = self.run_generator({"output": "Generated", "colors": ["Colors.xcassets"]})
        self.assertEqual(result.returncode, 0, result.stderr)
        text = self.output("SkinColor+Generated.swift")
        self.assertIn('static let accent = SkinColor(name: "accent")', text)
        self.assertNotIn('"empty"', text)

    def test_public_access_level(self):
        colorset(self.root / "Colors.xcassets", "accent")
        result = self.run_generator({"output": "Generated", "accessLevel": "public", "colors": ["Colors.xcassets"]})
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("public extension SkinColor", self.output("SkinColor+Generated.swift"))

    def test_font_tokens_default_weight_and_custom_font(self):
        write(self.root / "tokens.yml",
              "tokens:\n  - { name: body16, size: 16 }\n  - { name: mono, size: 14, weight: bold, font: Menlo-Bold }\n")
        result = self.run_generator({"output": "Generated", "fonts": {"tokens": "tokens.yml"}})
        self.assertEqual(result.returncode, 0, result.stderr)
        text = self.output("SkinFont+Generated.swift")
        self.assertIn("static let body16 = SkinFont(size: 16, weight: .regular)", text)
        self.assertIn('static let mono = SkinFont(name: "Menlo-Bold", size: 14, weight: .bold)', text)

    def test_unknown_weight_fails(self):
        write(self.root / "tokens.yml", "tokens:\n  - { name: body, size: 16, weight: heavy }\n")
        result = self.run_generator({"output": "Generated", "fonts": {"tokens": "tokens.yml"}})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("unknown weight", result.stderr)

    def test_font_missing_from_font_files_fails(self):
        (self.root / "Fonts").mkdir()
        write(self.root / "tokens.yml", "tokens:\n  - { name: brand, size: 16, font: Missing-Font }\n")
        result = self.run_generator({"output": "Generated", "fonts": {"tokens": "tokens.yml", "files": ["Fonts"]}})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Missing-Font", result.stderr)

    def test_check_detects_stale_output(self):
        colorset(self.root / "Colors.xcassets", "accent")
        config = {"output": "Generated", "colors": ["Colors.xcassets"]}
        self.assertEqual(self.run_generator(config).returncode, 0)
        self.assertEqual(self.run_generator(config, "--check").returncode, 0)
        colorset(self.root / "Colors.xcassets", "secondary")
        result = self.run_generator(config, "--check")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("out of date", result.stderr)


if __name__ == "__main__":
    unittest.main()
