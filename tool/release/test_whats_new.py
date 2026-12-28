import contextlib
import io
import json
import tempfile
import unittest
from pathlib import Path

import whats_new

TITLES = {"en": "Title", "de": "Titel"}


class WhatsNewTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        for directory in ("changes", "lib/features/whats_new", "lib/l10n"):
            (self.root / directory).mkdir(parents=True)
        self.dart = self.root / whats_new.DART
        self.dart.write_text(whats_new.ANCHOR + "      (\n        id: 4,\n      ),\n    ];\n")
        for language in whats_new.LANGUAGES:
            self.arb(language).write_text('{\n  "a": "b",\n  "@a": {"x": 1}\n}\n')

    def arb(self, language):
        return self.root / whats_new.ARB.format(language)

    def add(self, name, **data):
        data = {"icon": "star", "en": f"{name} en", "de": f"{name} dé", **data}
        (self.root / "changes" / f"{name}.json").write_text(json.dumps(data), encoding="utf-8")

    def run_tool(self, *args):
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            return whats_new.main(list(args), root=self.root)

    def test_bundle(self):
        self.add("b", highlight=False)
        self.add("a", icon="qr_code_2")
        self.assertEqual(whats_new.bundle(self.root, TITLES), 5)
        dart = self.dart.read_text()
        self.assertLess(dart.index("id: 5"), dart.index("id: 4"))
        self.assertIn("items: _items(l.whatsNew5, const [\n          Icons.qr_code_2,", dart)
        self.assertIn("more: _items(l.whatsNew5More, const [\n          Icons.star,", dart)
        german = self.arb("de").read_text(encoding="utf-8")
        self.assertTrue(german.startswith('{\n  "a": "b",\n  "@a": {"x": 1},\n'))
        self.assertEqual(json.loads(german)["whatsNew5"], "a dé")
        self.assertEqual(json.loads(german)["whatsNew5More"], "b dé")
        self.assertEqual(list((self.root / "changes").glob("*.json")), [])

    def test_highlights_are_capped(self):
        for i in range(10):
            self.add(f"f{i}")
        whats_new.bundle(self.root, TITLES)
        messages = json.loads(self.arb("en").read_text())
        self.assertEqual(len(messages["whatsNew5"].split("\n")), 8)
        self.assertEqual(len(messages["whatsNew5More"].split("\n")), 2)

    def test_released_fails_while_fragments_are_left(self):
        self.assertEqual(self.run_tool("released"), 0)
        self.add("a")
        self.assertEqual(self.run_tool("released"), 1)
        self.assertEqual(self.run_tool("validate"), 0)

    def test_broken_fragments(self):
        for data in ({"de": ""}, {"en": "a\nb"}, {"en": "{n}"}, {"icon": "Icons.star"}, {"id": 1}, {"highlight": "no"}):
            with self.subTest(data=data):
                self.add("a", **data)
                self.assertEqual(self.run_tool("validate"), 1)


class RepositoryFragmentsTest(unittest.TestCase):
    """The fragments of this checkout, so a broken one fails its pull request."""

    def test_valid(self):
        whats_new.load(Path(__file__).resolve().parents[2])


if __name__ == "__main__":
    unittest.main()
