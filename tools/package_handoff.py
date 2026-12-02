"""Build and audit a portable ROOTS source + release-preview transfer ZIP."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


ROOT_FILES = (
    '.gitignore', '.metadata', 'analysis_options.yaml', 'pubspec.yaml',
    'pubspec.lock', 'README.md', 'run.ps1', 'HANDOFF.md',
    'CONTINUE-PROMPT.txt', 'START-HERE.html', 'ENVIRONMENT.json', 'run.sh',
    'EASY-START.txt', 'Open-iPhone.command', 'Open-iPhone.cmd',
)
SOURCE_DIRS = ('android', 'assets', 'design', 'docs', 'lib', 'reference',
               'test', 'tools', 'verification', 'web')
IGNORED_PARTS = {'.git', '.tooling', '.dart_tool', '.idea', '.gradle',
                 '.kotlin', '.cxx', '__pycache__', 'node_modules'}


def json_bytes(value: object) -> bytes:
    return (json.dumps(value, ensure_ascii=False, indent=2) + '\n').encode('utf-8')


def wanted(relative: Path) -> bool:
    if any(part in IGNORED_PARTS for part in relative.parts):
        return False
    if relative.name.endswith(('.iml', '.pyc', '.log', '.jks', '.keystore')):
        return False
    if relative.name.startswith('.env'):
        return False
    if relative.name in {'local.properties', 'key.properties',
                          'GeneratedPluginRegistrant.java', '.DS_Store'}:
        return False
    return not (relative.parts[0] == 'android' and 'build' in relative.parts)


def audit(archive: Path) -> dict:
    with ZipFile(archive) as bundle:
        names = bundle.namelist()
        if len(names) != len(set(names)):
            raise ValueError('Duplicate archive entries')
        for name in names:
            path = PurePosixPath(name)
            if path.is_absolute() or '..' in path.parts or path.parts[0] != 'ROOTS' or ':' in name or '\\' in name:
                raise ValueError(f'Unsafe archive path: {name}')
        manifest = json.loads(bundle.read('ROOTS/FILE-MANIFEST.json'))
        expected = {'ROOTS/' + entry['path'] for entry in manifest['files']}
        expected.add('ROOTS/FILE-MANIFEST.json')
        if set(names) != expected:
            raise ValueError('Archive entries do not match manifest')
        for entry in manifest['files']:
            data = bundle.read('ROOTS/' + entry['path'])
            if len(data) != entry['bytes'] or hashlib.sha256(data).hexdigest() != entry['sha256']:
                raise ValueError(f"Checksum mismatch: {entry['path']}")
        for required in ('lib/main.dart', 'pubspec.lock', 'assets/images/farm-landscape.png',
                         'design/organic-v2/roots-organic-board.png', 'preview/index.html',
                         'preview/main.dart.js', 'preview/canvaskit/canvaskit.wasm',
                         'preview/iphone-preview.html', 'verification/iphone-dynamic-island.png',
                         'HANDOFF.md', 'CONTINUE-PROMPT.txt', 'START-HERE.html',
                         'run.sh', 'EASY-START.txt', 'Open-iPhone.command', 'Open-iPhone.cmd'):
            if 'ROOTS/' + required not in expected:
                raise ValueError(f'Required handoff file missing: {required}')
        loader = bundle.read('ROOTS/preview/flutter_bootstrap.js')
        if b'canvasKitBaseUrl: "canvaskit/"' not in loader:
            raise ValueError('Portable preview must use its local CanvasKit assets')
        if 'ROOTS/android/local.properties' in expected:
            raise ValueError('Machine-local Android SDK path must not be transferred')
    return manifest


def package(root: Path, output: Path) -> dict:
    environment = root / 'ENVIRONMENT.json'
    if not environment.is_file():
        raise FileNotFoundError('ENVIRONMENT.json is required')
    files: dict[str, Path] = {}
    for filename in ROOT_FILES:
        path = root / filename
        if not path.is_file():
            raise FileNotFoundError(path)
        files[filename] = path
    for dirname in SOURCE_DIRS:
        for path in sorted((root / dirname).rglob('*')):
            relative = path.relative_to(root)
            if path.is_file() and wanted(relative):
                if not path.resolve().is_relative_to(root.resolve()):
                    raise ValueError(f'Source escapes workspace: {path}')
                files[relative.as_posix()] = path
    # Transfer the exact preview currently served by serve_preview.py.
    preview = root / 'preview'
    if not (preview / 'main.dart.js').is_file():
        preview = root / 'build/web'
    if not (preview / 'main.dart.js').is_file():
        raise FileNotFoundError('Build the release web app before packaging')
    for path in sorted(preview.rglob('*')):
        if path.is_file() and path.name != '.last_build_id':
            files['preview/' + path.relative_to(preview).as_posix()] = path
    loader_key = 'preview/flutter_bootstrap.js'
    loader = files[loader_key].read_text(encoding='utf-8')
    if 'canvasKitBaseUrl: "canvaskit/"' not in loader:
        target = '_flutter.loader.load({'
        if loader.count(target) != 1:
            raise ValueError('Unexpected Flutter loader format; review before patching')
        loader = loader.replace(target, target + '\n  config: { canvasKitBaseUrl: "canvaskit/" },', 1)
    overrides = {loader_key: loader.encode('utf-8')}
    entries = []
    output.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(output, 'w', compression=ZIP_DEFLATED, compresslevel=6) as bundle:
        for relative, path in sorted(files.items()):
            data = overrides.get(relative)
            if data is None:
                data = path.read_bytes()
            entries.append({'path': relative, 'bytes': len(data),
                            'sha256': hashlib.sha256(data).hexdigest()})
            info = ZipInfo.from_file(path, arcname='ROOTS/' + relative)
            info.compress_type = ZIP_DEFLATED
            bundle.writestr(info, data)
        manifest = {
            'project': 'ROOTS', 'handoff_date': '2026-10-22',
            'current_design': 'organic-v2', 'sdk_bundled': False,
            'iphone_frame': 'preview/iphone-preview.html',
            'preview_loader_adjustment': 'Use included canvaskit/ locally; no UI changes.',
            'file_count_excluding_manifest': len(entries),
            'uncompressed_bytes': sum(entry['bytes'] for entry in entries),
            'files': entries,
        }
        bundle.writestr('ROOTS/FILE-MANIFEST.json', json_bytes(manifest))
    verified = audit(output)
    checksum = hashlib.sha256(output.read_bytes()).hexdigest()
    output.with_suffix(output.suffix + '.sha256').write_text(
        f'{checksum}  {output.name}\n', encoding='ascii')
    return {'archive': str(output), 'files': verified['file_count_excluding_manifest'] + 1,
            'zip_bytes': output.stat().st_size, 'sha256': checksum,
            'uncompressed_bytes': verified['uncompressed_bytes'], 'audit': 'all file hashes verified'}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verify', type=Path)
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    if args.verify:
        manifest = audit(args.verify.resolve())
        print(json.dumps({'audit': 'passed', 'files': manifest['file_count_excluding_manifest'] + 1}))
    else:
        output = args.output or root / 'handoff/ROOTS-continue-2026-10-22.zip'
        print(json.dumps(package(root, output.resolve()), indent=2))


if __name__ == '__main__':
    main()
