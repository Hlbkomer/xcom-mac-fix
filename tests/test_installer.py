"""Offline installer, launch guard and release archive checks."""

import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
INSTALL = ROOT / 'installer/install.sh'


def run(home, *args):
    return subprocess.run(args, cwd=ROOT, env={**os.environ, 'HOME': str(home)},
                          capture_output=True, text=True, timeout=30)


class InstallerTests(unittest.TestCase):
    def setUp(self):
        home = tempfile.TemporaryDirectory()
        self.addCleanup(home.cleanup)
        self.home = Path(home.name)
        (self.home / 'Desktop').mkdir()
        self.install_root = self.home / 'Library/Application Support/XCOM Mac Fix Mach9'

    def test_dry_run_does_not_create_installation_or_shortcut(self):
        result = run(self.home, 'bash', INSTALL, '--dry-run')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse(self.install_root.exists())
        self.assertEqual(list((self.home / 'Desktop').iterdir()), [])

    def test_existing_unowned_installation_is_refused(self):
        self.install_root.mkdir(parents=True)
        sentinel = self.install_root / 'important-file'
        sentinel.write_text('keep')
        result = run(self.home, 'bash', INSTALL, '--dry-run')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(sentinel.read_text(), 'keep')
        self.assertIn('already exists', result.stderr)

    def test_user_shortcut_is_refused_and_no_desktop_is_available(self):
        shortcut = self.home / 'Desktop/XCOM Enemy Within (Mach9).command'
        shortcut.write_text('my own launcher')
        result = run(self.home, 'bash', INSTALL, '--dry-run')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('shortcut already exists', result.stderr)
        self.assertEqual(shortcut.read_text(), 'my own launcher')
        result = run(self.home, 'bash', INSTALL, '--dry-run', '--no-desktop')
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_bad_cache_digest_fails_before_install_creation(self):
        version = subprocess.check_output(['/usr/bin/sw_vers', '-productVersion'], text=True)
        if int(version.split('.')[0]) < 27:
            self.skipTest('Mach9 installation requires macOS 27')
        cache = self.home / 'cache'
        cache.mkdir()
        (cache / 'wine-v0.8.1-macos-arm64.tar.xz').write_bytes(b'wrong runtime')
        result = run(self.home, 'bash', INSTALL, '--cache', cache, '--no-desktop')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('SHA-256 mismatch', result.stderr)
        self.assertFalse(self.install_root.exists())

    def test_release_allowlist_excludes_old_runtime_and_private_payload(self):
        names = json.loads((ROOT / 'PUBLIC-FILES.json').read_text())
        self.assertIn('installer/mach9/play.sh', names)
        self.assertIn('installer/mach9/bin/fpsbar', names)
        self.assertFalse(any(name.startswith(('installer/vendor/', 'installer/freewine/', 'experiments/'))
                             for name in names))
        self.assertFalse(any(name.lower().endswith(('.dll', '.msi')) for name in names))

    def test_archive_has_executable_launcher_when_built(self):
        path = ROOT / 'release/xcom-mac-fix-0.6.0.zip'
        if not path.is_file():
            self.skipTest('release zip has not been built')
        with zipfile.ZipFile(path) as archive:
            info = archive.getinfo('xcom-mac-fix-0.6.0/installer/mach9/play.sh')
            self.assertTrue(info.external_attr >> 16 & 0o111)


if __name__ == '__main__':
    unittest.main()
