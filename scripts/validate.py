#!/usr/bin/env python3
"""Validate the installable macOS plugin bundles before packaging."""
import json
import plistlib
from html.parser import HTMLParser
import re
import struct
import subprocess
import sys
from pathlib import Path

EXPECTED = {
    'activity', 'ai_usage', 'audio', 'battery', 'calendar',
    'github', 'image_key', 'media', 'rgb', 'spotify', 'system', 'weather',
}
ROOT = Path(__file__).resolve().parents[1]


def image(bundle: Path, relative: str, errors: list[str]) -> None:
    path = bundle / relative
    if not path.is_file():
        errors.append(f'{bundle.name}: missing image {relative}')
        return
    data = path.read_bytes()[:24]
    if len(data) != 24 or data[:8] != b'\x89PNG\r\n\x1a\n' or data[12:16] != b'IHDR':
        errors.append(f'{bundle.name}: invalid PNG {relative}')
        return
    if struct.unpack('>II', data[16:24]) != (126, 126):
        errors.append(f'{bundle.name}: expected 126x126 PNG {relative}')


class Page(HTMLParser):
    def __init__(self, path, errors):
        super().__init__()
        self.path, self.errors = path, errors
        self.feed(path.read_text())
        self.close()

    def handle_starttag(self, tag, attrs):
        key = {'script': 'src', 'link': 'href'}.get(tag)
        target = dict(attrs).get(key)
        if target:
            file = (self.path.parent / target).resolve()
            if self.path.parents[1].resolve() not in file.parents or not file.is_file():
                self.errors.append(f'{self.path}: missing or external asset {target}')


def signed(path, minimum, errors):
    executable = path
    if path.suffix == '.app':
        try:
            data = plistlib.loads((path / 'Contents/Info.plist').read_bytes())
            executable = path / 'Contents/MacOS' / data['CFBundleExecutable']
        except (OSError, KeyError, plistlib.InvalidFileException) as exc:
            errors.append(f'{path}: missing helper manifest: {exc}')
            return
    if not executable.is_file() or not executable.stat().st_mode & 0o111:
        errors.append(f'{executable}: missing executable')
        return
    checks = [
        (['lipo', '-archs', str(executable)], r'\barm64\b'),
        (['otool', '-arch', 'arm64', '-l', str(executable)], r'\bminos\s+' + re.escape(minimum) + r'\b'),
        (['codesign', '--verify', '--strict', str(path)], ''),
    ]
    for command, pattern in checks:
        result = subprocess.run(command, capture_output=True, text=True)
        if result.returncode or not re.search(pattern, result.stdout):
            errors.append(f'{path}: {command[0]} failed (expected signed arm64 macOS {minimum}) {result.stderr.strip()}')


def validate(name: str, seen: set[str], errors: list[str]) -> None:
    bundles = list((ROOT / 'plugins' / name).glob('*.sdPlugin'))
    if len(bundles) != 1:
        errors.append(f'{name}: expected one .sdPlugin bundle')
        return
    bundle = bundles[0]
    check_bundle(bundle, name, seen, errors)


def check_bundle(bundle, name, seen, errors):
    expected = f"com.theandreyzakharov.fifine.{name.replace('_', '')}.sdPlugin"
    if bundle.name != expected or bundle.is_symlink() or any(p.is_symlink() for p in bundle.rglob('*')):
        errors.append(f'{name}: unexpected bundle name or symlink')
        return
    try:
        manifest = json.loads((bundle / 'manifest.json').read_text())
    except (OSError, ValueError) as exc:
        errors.append(f'{name}: invalid manifest: {exc}')
        return
    def safe(value):
        return isinstance(value, str) and value and not Path(value).is_absolute() and '..' not in Path(value).parts

    for key in ['CodePath', 'CodePathMac', 'Icon']:
        if key in manifest and not safe(manifest[key]):
            errors.append(f'{name}: unsafe {key} path')
            return
    if manifest.get('Author') != 'TheAndreyZakharov':
        errors.append(f'{name}: incorrect Author')
    if not re.fullmatch(r'\d+\.\d+\.\d+', str(manifest.get('Version', ''))):
        errors.append(f'{name}: invalid Version')
    if manifest.get('SDKVersion') != 1:
        errors.append(f'{name}: unsupported SDKVersion')
    if not any(item.get('Platform') == 'mac' for item in manifest.get('OS', [])):
        errors.append(f'{name}: macOS platform missing')
    code = manifest.get('CodePathMac') or manifest.get('CodePath')
    if not code or not (bundle / code).is_file():
        errors.append(f'{name}: missing CodePathMac or CodePath target')
    elif 'CodePathMac' in manifest:
        minimum = next((o['MinimumVersion'] for o in manifest['OS'] if o['Platform'] == 'mac'), '')
        signed(bundle / code, minimum, errors)
        if name in ('calendar', 'github', 'spotify'):
            helpers = list((bundle / 'helper').glob('*.app'))
            if len(helpers) != 1:
                errors.append(f'{name}: expected one helper app')
            else:
                signed(helpers[0], minimum, errors)
        if name == 'media' and any((bundle / 'helper').glob('*.app')):
            errors.append(f'{name}: Media Canvas must not contain a picker helper')
    else:
        Page(bundle / code, errors)
    if name == 'image_key':
        if manifest.get('CodePathMac') != 'bin/imagekey':
            errors.append(f'{name}: expected bin/imagekey')
        if (bundle / 'helper').exists():
            errors.append(f'{name}: the inspector must not use a picker helper')
    if 'Icon' in manifest:
        image(bundle, manifest['Icon'], errors)
    else:
        errors.append(f'{name}: plugin icon missing')
    actions = manifest.get('Actions')
    if not isinstance(actions, list) or not actions:
        errors.append(f'{name}: actions missing')
        return
    if name == 'image_key':
        action_id = f'{bundle.stem}.image'
        if len(actions) != 1 or actions[0].get('UUID') != action_id or len(actions[0].get('States') or []) != 1:
            errors.append(f'{name}: expected one single-state Image action ({action_id})')
        try:
            russian = json.loads((bundle / 'ru.json').read_text())
            assert set(russian) == {'Name', 'Description', action_id}
            assert all(isinstance(text, str) and text.strip() for text in
                       (russian['Name'], russian['Description'], russian[action_id]['Name'], russian[action_id]['Tooltip']))
        except (OSError, ValueError, TypeError, KeyError, AssertionError):
            errors.append(f'{name}: missing or malformed Russian vendor catalogue (ru.json)')
    pages = set()
    for action in actions:
        uuid = action.get('UUID', '')
        if not uuid.startswith(bundle.stem + '.') or uuid in seen:
            errors.append(f'{name}: duplicate or invalid action UUID {uuid}')
        seen.add(uuid)
        if not action.get('Name'):
            errors.append(f'{name}: unnamed action {uuid}')
        if not safe(action.get('Icon')) or not safe(action.get('PropertyInspectorPath')):
            errors.append(f'{name}: invalid action path for {uuid}')
            continue
        if action.get('Icon'):
            image(bundle, action['Icon'], errors)
        else:
            errors.append(f'{name}: missing action icon {uuid}')
        if not action.get('States') or not all(state.get('Image') for state in action['States']):
            errors.append(f'{name}: missing state image for {uuid}')
        for state in action.get('States', []):
            if not safe(state.get('Image')):
                errors.append(f'{name}: invalid state image path {uuid}')
            else:
                image(bundle, state['Image'], errors)
        inspector = action.get('PropertyInspectorPath')
        if not inspector or not (bundle / inspector).is_file():
            errors.append(f'{name}: missing inspector for {uuid}')
        elif inspector not in pages:
            pages.add(inspector)
            Page(bundle / inspector, errors)


def main() -> int:
    if sys.argv[1:] == ['--names']:
        print(' '.join(sorted(EXPECTED)))
        return 0
    if len(sys.argv) != 2 or (sys.argv[1] != 'all' and sys.argv[1] not in EXPECTED):
        print('Usage: scripts/validate.py <plugin-name|all>', file=sys.stderr)
        return 2
    names = sorted(EXPECTED) if sys.argv[1] == 'all' else [sys.argv[1]]
    errors: list[str] = []
    if sys.argv[1] == 'all':
        found = {path.name for path in (ROOT / 'plugins').iterdir() if path.is_dir() and list(path.glob('*.sdPlugin'))}
        if found != EXPECTED:
            errors.append(f'plugin set mismatch: missing {sorted(EXPECTED - found)}, extra {sorted(found - EXPECTED)}')
    seen: set[str] = set()
    for name in names:
        validate(name, seen, errors)
    if sys.argv[1] == 'all' and len(seen) != 44:
        errors.append(f'expected 44 distinct actions, found {len(seen)}')
    if errors:
        print('\n'.join(errors), file=sys.stderr)
        return 1
    print(f'Validated {len(names)} plugin bundles and {len(seen)} unique actions')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
