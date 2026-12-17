#!/usr/bin/env python3
"""Validate the ten installable macOS plugin bundles before packaging."""
import json
import re
import struct
import subprocess
import sys
from pathlib import Path

EXPECTED = {
    'activity', 'ai_usage', 'audio', 'battery', 'calendar',
    'github', 'media', 'rgb', 'system', 'weather',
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


def validate(name: str, seen: set[str], errors: list[str]) -> None:
    bundles = list((ROOT / 'plugins' / name).glob('*.sdPlugin'))
    if len(bundles) != 1:
        errors.append(f'{name}: expected one .sdPlugin bundle')
        return
    bundle = bundles[0]
    try:
        manifest = json.loads((bundle / 'manifest.json').read_text())
    except (OSError, ValueError) as exc:
        errors.append(f'{name}: invalid manifest: {exc}')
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
        path = bundle / code
        if not path.stat().st_mode & 0o111:
            errors.append(f'{name}: native entrypoint is not executable')
        result = subprocess.run(['lipo', '-archs', str(path)], capture_output=True, text=True)
        if result.returncode != 0 or 'arm64' not in result.stdout.split():
            errors.append(f'{name}: native entrypoint lacks arm64')
    if manifest.get('Icon'):
        image(bundle, manifest['Icon'], errors)
    else:
        errors.append(f'{name}: plugin icon missing')
    actions = manifest.get('Actions')
    if not isinstance(actions, list) or not actions:
        errors.append(f'{name}: actions missing')
        return
    for action in actions:
        uuid = action.get('UUID', '')
        if not uuid.startswith('com.theandreyzakharov.fifine.') or uuid in seen:
            errors.append(f'{name}: duplicate or invalid action UUID {uuid}')
        seen.add(uuid)
        if not action.get('Name'):
            errors.append(f'{name}: unnamed action {uuid}')
        if action.get('Icon'):
            image(bundle, action['Icon'], errors)
        else:
            errors.append(f'{name}: missing action icon {uuid}')
        for state in action.get('States', []):
            if state.get('Image'):
                image(bundle, state['Image'], errors)
        inspector = action.get('PropertyInspectorPath')
        if not inspector or not (bundle / inspector).is_file():
            errors.append(f'{name}: missing inspector for {uuid}')


def main() -> int:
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
    if errors:
        print('\n'.join(errors), file=sys.stderr)
        return 1
    print(f'Validated {len(names)} plugin bundles and {len(seen)} unique actions')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
