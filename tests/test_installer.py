"""Offline installer, launch guard and release archive checks."""

import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
INSTALL = ROOT / 'installer/install.sh'
VERSION = re.search(r'^VERSION="([^"]+)"', INSTALL.read_text(), re.M)[1]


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

    def test_upgrade_reuses_existing_prefix(self):
        wine = self.install_root / 'wine/bin/wine'
        wine.parent.mkdir(parents=True)
        wine.write_text('#!/bin/bash\nexit 99\n')
        wine.chmod(0o755)
        launcher = self.install_root / 'play.sh'
        launcher.write_text('#!/bin/bash\nexit 99\n')
        launcher.chmod(0o755)
        (self.install_root / 'env.sh').touch()
        marker = self.install_root / 'release-version'
        save = self.install_root / 'prefix/save'
        save.parent.mkdir()
        save.write_bytes(b'keep')
        args = ('bash', INSTALL, '--no-desktop')
        macos = subprocess.check_output(['/usr/bin/sw_vers', '-productVersion'], text=True)
        for previous in ('0.6.0', '0.7.0', VERSION):
            with self.subTest(previous=previous):
                marker.write_text(previous + '\n')
                launcher.write_text('#!/bin/bash\nexit 99\n')
                dry_run = run(self.home, *args, '--dry-run')
                self.assertEqual(dry_run.returncode, 0, dry_run.stderr)
                self.assertEqual(marker.read_text().strip(), previous)
                if int(macos.split('.')[0]) < 27:
                    continue
                for _ in range(2):
                    update = run(self.home, *args)
                    self.assertEqual(update.returncode, 0, update.stderr)
                    self.assertEqual(launcher.read_bytes(), (ROOT / 'installer/mach9/play.sh').read_bytes())
                    self.assertTrue(os.access(launcher, os.X_OK))
                    self.assertEqual(marker.read_text().strip(), VERSION)
                    self.assertEqual(save.read_bytes(), b'keep')
        self.assertEqual(wine.read_text(), '#!/bin/bash\nexit 99\n')
        self.assertFalse(list(self.install_root.glob('.launcher-update.*')))

    def test_release_allowlist_excludes_old_runtime_and_private_payload(self):
        names = json.loads((ROOT / 'PUBLIC-FILES.json').read_text())
        self.assertIn('installer/mach9/play.sh', names)
        self.assertIn('installer/mach9/bin/fpsbar', names)
        self.assertFalse(any(name.startswith(('installer/vendor/', 'installer/freewine/', 'experiments/'))
                             for name in names))
        self.assertFalse(any(name.lower().endswith(('.dll', '.msi')) for name in names))

    def test_metal_startup_is_independent_of_renderer_version(self):
        source = (ROOT / 'installer/mach9/play.sh').read_text()
        detector = re.search(r'^metal_initialized\(\) \{\n.*?^\}', source, re.M | re.S)[0]
        log = self.home / 'renderer.log'
        for version in ('0.19.1', '0.20.0'):
            frontend = f'[INFO mtld3d::d3d9] d3d9.dll v{version} build loaded at 0x771a0000 as i686\n'
            backend = f'[INFO mtld3d::unix] mtld3d.so v{version} build initialized as aarch64\n'
            for contents, expected in ((backend + frontend, 0), (frontend, 1),
                                       (backend, 1), (frontend + backend.replace('aarch64', 'i686'), 1)):
                with self.subTest(version=version, log=contents):
                    log.write_text(contents)
                    result = run(self.home, '/bin/bash', '-c', detector + '\nmetal_initialized "$1"', 'bash', log)
                    self.assertEqual(result.returncode, expected, result.stderr)

    def test_archive_has_executable_launcher_when_built(self):
        prefix = f'xcom-mac-fix-{VERSION}'
        path = ROOT / 'release' / f'{prefix}.zip'
        if not path.is_file():
            self.skipTest('release zip has not been built')
        with zipfile.ZipFile(path) as archive:
            for name in ('installer/mach9/play.sh', 'mac-app/build.sh'):
                with self.subTest(name=name):
                    info = archive.getinfo(f'{prefix}/{name}')
                    self.assertTrue(info.external_attr >> 16 & 0o111)


if __name__ == '__main__':
    unittest.main()
