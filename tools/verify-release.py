#!/usr/bin/env python3
"""Verify the release CRC, exact public file set and every recorded checksum."""
import hashlib
import json
from pathlib import Path
import re
import zipfile

root = Path(__file__).resolve().parents[1]


def require(condition, message):
    if not condition:
        raise SystemExit('FAIL: ' + message)


version = re.search(r'^VERSION="([^"]+)"', (root / 'installer/install.sh').read_text(), re.M)[1]
require(re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+', version), 'invalid version')
prefix = f'xcom-mac-fix-{version}'
path = root / 'release' / f'{prefix}.zip'
expected_digest = path.with_suffix('.zip.sha256').read_text().split()[0]
require(hashlib.sha256(path.read_bytes()).hexdigest() == expected_digest, 'archive checksum')
allowed = set(json.loads((root / 'PUBLIC-FILES.json').read_text()))
with zipfile.ZipFile(path) as archive:
    require(archive.testzip() is None, 'archive CRC')
    expected = {f'{prefix}/{name}' for name in allowed | {'SHA256SUMS'}}
    require(len(archive.namelist()) == len(expected), 'duplicate or unexpected archive members')
    require(set(archive.namelist()) == expected, 'public archive membership')
    sums = archive.read(f'{prefix}/SHA256SUMS').decode().splitlines()
    require(len(sums) == len(allowed), 'checksum manifest length')
    seen = set()
    for line in sums:
        digest, name = line.split('  ', 1)
        require(name in allowed and name not in seen, 'unknown or duplicate checksum entry')
        seen.add(name)
        require(hashlib.sha256(archive.read(f'{prefix}/{name}')).hexdigest() == digest, 'file checksum: ' + name)
    require(seen == allowed, 'missing file checksum')
    require(not any('/experiments/' in name or '/Saves/' in name or '/logs/' in name for name in expected), 'private archive path')
print(f'PASS: CRC, archive checksum and {len(allowed)} public file checksums')
