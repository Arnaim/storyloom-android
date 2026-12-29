#!/usr/bin/env python3
"""Install the pinned StoryYou artwork bundle, without extracting arbitrary ZIP paths."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import zipfile

PIN = 'dcfaea4078a2dcf1e636c90b36d56343f3fe2aa9a15b3f1df86703496f63ae14'
COUNT = 191
RECEIPT = 'tool/storyyou_art_manifest.json'
PATTERN = re.compile(r'assets/storyloom_v2/[a-z_]+/(?:cover|portrait_[a-z0-9_]+|bg_[a-z0-9_]+)\.webp')


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def manifest(raw):
    require(digest(raw) == PIN, 'Manifest is not the pinned, audited artwork edition.')
    records = json.loads(raw)['files']
    require(len(records) == COUNT, 'Unexpected asset count.')
    paths = [record['path'] for record in records]
    require(len(set(paths)) == COUNT and all(PATTERN.fullmatch(p) for p in paths), 'Invalid or duplicate asset paths.')
    return records


def safe_target(root, relative):
    target = root / relative
    require(target.resolve().is_relative_to(root), 'Path escapes repository: ' + relative)
    for item in [target, *target.parents]:
        if item == root:
            break
        require(not item.is_symlink(), 'Refusing symlink: ' + str(item))
    return target


def verify(root, *, required):
    receipt = safe_target(root, RECEIPT)
    existing = {p.relative_to(root).as_posix() for p in (root / 'assets/storyloom_v2').glob('*/*.webp')}
    if not receipt.exists():
        require(not required and all(p.startswith('assets/storyloom_v2/unhurried/') for p in existing), 'Artwork files present without a verified manifest; import the full pinned pack.')
        print('Artwork staging only; expanded binary assets not installed.')
        return False
    records = manifest(receipt.read_bytes())
    require(existing == {r['path'] for r in records}, 'Installed artwork set differs from pinned manifest.')
    for record in records:
        data = safe_target(root, record['path']).read_bytes()
        require(len(data) == record['bytes'] and digest(data) == record['sha256'], 'Installed checksum mismatch: ' + record['path'])
    print(f'Verified {COUNT} runtime WebP files across 14 stories.')
    return True


def install(root, pack):
    with zipfile.ZipFile(pack) as archive:
        names = archive.namelist()
        require(len(names) == len(set(names)), 'Duplicate ZIP entries.')
        info = archive.getinfo('manifest.json')
        require(info.file_size <= 500_000, 'Manifest exceeds size limit.')
        raw = archive.read(info)
        records = manifest(raw)
        expected = {r['path'] for r in records}
        require(expected.issubset(names), 'Missing archive assets.')
        existing = {p.relative_to(root).as_posix() for p in (root / 'assets/storyloom_v2').glob('*/*.webp')}
        require(existing <= expected, 'Unrecognized existing WebP files; refusing to replace artwork.')
        prepared = []
        for record in records:
            path = record['path']
            info = archive.getinfo(path)
            require(info.file_size == record['bytes'] <= 10_000_000, 'Unexpected archive size: ' + path)
            data = archive.read(info)
            require(digest(data) == record['sha256'], 'Archive checksum mismatch: ' + path)
            target = safe_target(root, path)
            require(not target.exists() or target.read_bytes() == data, 'Existing file differs: ' + path)
            prepared.append((target, data))
        receipt = safe_target(root, RECEIPT)
        require(not receipt.exists() or receipt.read_bytes() == raw, 'Existing artwork receipt differs.')
        for target, data in prepared:
            if not target.exists():
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
        receipt.parent.mkdir(parents=True, exist_ok=True)
        receipt.write_bytes(raw)
    verify(root, required=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', type=Path, default=Path(__file__).resolve().parents[1])
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument('--install', type=Path, metavar='ZIP')
    group.add_argument('--verify', action='store_true', help='Require the complete installed pack.')
    group.add_argument('--ci-check', action='store_true', help='Allow staging without new artwork; reject partial installations.')
    args = parser.parse_args()
    root = args.repo.resolve()
    require((root / 'pubspec.yaml').is_file(), 'Choose a StoryYou repository root.')
    if args.install:
        install(root, args.install)
    else:
        verify(root, required=args.verify)


if __name__ == '__main__':
    main()
