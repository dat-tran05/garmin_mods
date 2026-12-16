"""Test the generator without a Garmin SDK, network connection or signing key."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from xml.etree import ElementTree


class StarterTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name) / "new checkout"
        shutil.copytree(Path(__file__).resolve().parent, self.root / "tools",
                        ignore=shutil.ignore_patterns("__pycache__", "bin"))
        self.faces = self.root / "faces"

    def generate(self, *args):
        return subprocess.run(
            [sys.executable, str(self.root / "tools/new_face.py"), *args],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)

    def test_unique_apps(self):
        ids = set()
        for slug, device in [("first_light", "fr265"), ("cloud", "fr265s")]:
            result = self.generate(slug, "--device", device)
            self.assertEqual(result.returncode, 0, result.stderr)
            folder = self.faces / slug
            app = ElementTree.parse(folder / "manifest.xml").getroot()[0]
            self.assertRegex(app.get("id"), r"^[0-9a-f]{32}$")
            ids.add(app.get("id"))
            self.assertEqual(app.find(".//{*}product").get("id"), device)
            self.assertIn(device, (folder / "build.sh").read_text())
            strings = ElementTree.parse(folder / "resources/strings/strings.xml")
            self.assertEqual(strings.getroot()[0].text, slug.replace("_", " ").title())
            self.assertTrue((folder / "source/FaceView.mc").is_file())
            self.assertTrue((folder / "tests/ClockTests.mc").is_file())
        self.assertEqual(len(ids), 2)

    def test_refuse_overwrite_and_invalid_names(self):
        self.assertEqual(self.generate("existing").returncode, 0)
        manifest = self.faces / "existing/manifest.xml"
        before = manifest.read_bytes()
        for name in ["existing", "../outside", ".", "Bad Name", "a" * 25, "a;exit"]:
            self.assertNotEqual(self.generate(name).returncode, 0)
        self.assertEqual(manifest.read_bytes(), before)
        self.assertFalse((self.root / "outside").exists())


if __name__ == "__main__":
    unittest.main()
