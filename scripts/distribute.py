"""Publish verified runtime trees, never the development source directory."""
import argparse
import hashlib
import json
import os
import shutil
import subprocess
import tempfile
import uuid
from datetime import datetime
from pathlib import Path

from validate import ROOT, EXPECTED, check_bundle


def verify(folder, names):
    seen, errors = set(), []
    for name in names:
        bundle = folder / f"com.theandreyzakharov.fifine.{name.replace('_', '')}.sdPlugin"
        check_bundle(bundle, name, seen, errors)
    if errors:
        raise RuntimeError('\n'.join(errors))


def stage(folder, name):
    source, = (ROOT / 'plugins' / name).glob('*.sdPlugin')
    dest = folder / source.name
    dest.mkdir()
    shutil.copy2(source / 'manifest.json', dest / 'manifest.json')
    if name == 'image_key':
        shutil.copy2(source / 'ru.json', dest / 'ru.json')
    manifest = json.loads((source / 'manifest.json').read_text())
    for sub in ['inspector', 'images', 'plugin']:
        if (source / sub).is_dir():
            for path in (source / sub).rglob('*'):
                if path.is_file() and (path.suffix in {'.html', '.js', '.css', '.png', '.svg', '.json'}
                                       or path.name == 'Octicons-LICENSE.txt'):
                    target = dest / path.relative_to(source)
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(path, target)
    if 'CodePathMac' in manifest:
        entry = manifest['CodePathMac']
        (dest / 'bin').mkdir()
        shutil.copy2(source / entry, dest / entry)
    for helper in (() if name in ('media', 'image_key') else (source / 'helper').glob('*.app')):
        shutil.copytree(helper, dest / 'helper' / helper.name,
                        ignore=shutil.ignore_patterns('*.dSYM', '.DS_Store'))
    return dest


def install(folder, names):
    # A complete replacement prevents stale binary and resource files after updates.
    # The files are moved within one filesystem. Never merge into or traverse symlinks.
    for name in names:
        staged = folder / f"com.theandreyzakharov.fifine.{name.replace('_', '')}.sdPlugin"
        target = folder.parent / staged.name
        if target.is_symlink() or (target.exists() and not target.is_dir()):
            raise ValueError(f'Unexpected installation target: {target}')
        backup = None
        if target.exists():
            stamp = datetime.now().strftime('%Y%m%d%H%M%S')
            backup = target.with_name(f'{target.name}.backup.{stamp}.{uuid.uuid4().hex[:8]}')
            target.rename(backup)
            print('Backup:', backup)
        try:
            staged.rename(target)
            verify(target.parent, [name])
        except BaseException:
            if target.exists() and not staged.exists():
                target.rename(staged)
            if backup:
                backup.rename(target)
            raise
        print('Installed:', target)
    print('Restart FIFINE Control Deck to load the updated plugins.')


def package(folder, bundles):
    dist = folder.parent
    work = folder / '.archives'
    work.mkdir()
    groups = {name: [name] for name in bundles}
    if len(bundles) > 1:
        # Development only. Physical verification gates a future stable archive.
        groups['AllPlugins-Development'] = list(bundles)
    sums = []
    for title, names in groups.items():
        archive = work / f'{title}-macOS-arm64.zip'
        subprocess.run(['zip', '-q', '-X', '-r', str(archive), *(bundles[n].name for n in names)],
                       cwd=folder, check=True)
        with tempfile.TemporaryDirectory(dir=work) as check:
            subprocess.run(['ditto', '-x', '-k', str(archive), check], check=True)
            verify(Path(check), names)
        checksum = hashlib.sha256(archive.read_bytes()).hexdigest()
        sums.append(f'{checksum}  {archive.name}\n')
        (work / (archive.name + '.sha256')).write_text(sums[-1])
    if len(groups) > 1:
        (work / 'SHA256SUMS.txt').write_text(''.join(sums))
    elif (dist / 'SHA256SUMS.txt').exists():
        # A prior all-in-one index must not claim a new single archive has its old hash.
        index = (dist / 'SHA256SUMS.txt').read_text().splitlines(keepends=True)
        (work / 'SHA256SUMS.txt').write_text(''.join(
            sums[0] if line.endswith('  ' + archive.name + '\n') else line for line in index))
    for path in sorted(work.iterdir()):
        os.replace(path, dist / path.name)
    print(f'Packaged and revalidated {len(groups)} ZIPs in {dist}')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('task', choices=['install', 'package'])
    parser.add_argument('plugin', choices=['all', *sorted(EXPECTED)])
    args = parser.parse_args()
    names = sorted(EXPECTED) if args.plugin == 'all' else [args.plugin]
    root = (ROOT / 'dist' if args.task == 'package' else
            Path.home() / 'Library/Application Support/HotSpot/StreamDock/plugins')
    root.mkdir(parents=True, exist_ok=True)
    if root.is_symlink():
        raise ValueError(f'Unexpected symlink: {root}')
    with tempfile.TemporaryDirectory(prefix='.fifine-', dir=root) as tmp:
        folder = Path(tmp)
        bundles = {name: stage(folder, name) for name in names}
        verify(folder, names)
        if args.task == 'package':
            package(folder, bundles)
        else:
            install(folder, names)


if __name__ == '__main__':
    main()
