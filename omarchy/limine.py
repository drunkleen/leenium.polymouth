"""Refresh the signed standalone Leenium Limine entry for a splash-only rebuild."""
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

PACKAGE = Path('/var/cache/pacman/pkg/limine-12.11.3-1-x86_64.pkg.tar.zst')
SHA256 = 'c511ee5f61c6c2e0d2dc5345690b207b297e05e71d92c9d11512fa90392f6767'


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(path, algorithm='blake2b'):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, algorithm).hexdigest()


def render(menu, folder, hashes):
    # Only the two paths inside the exact //Omarchy entry may change.
    sections = list(re.finditer(rb'(?m)^//Omarchy[ \t]*\r?\n', menu))
    require(len(sections) == 1, 'Expected one //Omarchy entry')
    start = sections[0].end()
    body = re.split(rb'(?m)^[ \t]*/', menu[start:], 1)[0]
    require(len(re.findall(rb'(?mi)^\s*(?:module_path|path):', body)) == 2,
            'Unexpected Omarchy boot paths')
    updated = body
    for key, name in [('path', 'vmlinuz'), ('module_path', 'initramfs.img')]:
        pattern = (rb'(?m)^([ \t]*' + key.encode() + rb':[ \t]*boot\(\):/)'
                   + re.escape(folder.parent.name.encode()) + rb'/linux-omarchy-[a-f0-9]{12}/'
                   + re.escape(name.encode()) + rb'#([a-f0-9]{128})(?=[ \t]*\r?$)')
        match = re.search(pattern, updated)
        require(match, f'Unexpected {key} in Limine menu')
        if name == 'vmlinuz':
            require(match[2].decode() == hashes[name],
                    'Kernel changed. Review kernel and command line with the bootloader manager.')
        target = f'{folder.parent.name}/{folder.name}/{name}#{hashes[name]}'
        updated = updated[:match.end(1)] + target.encode() + updated[match.end():]
    return menu[:start] + updated + menu[start + len(body):]


def run(*args):
    subprocess.run(args, check=True)


def sync(boot, store, db, backups, check):
    esp = boot / 'EFI/LeeniumLimine'
    conf, loader = esp / 'limine.conf', esp / 'limine.efi'
    cert, key = db / 'db.pem', db / 'db.key'
    require(key.is_file(), 'Missing sbctl signing key')
    lines = [line.split()[1] for line in (store / 'entries').read_text().splitlines()
             if line.split()[:1] == ['omarchy']]
    require(len(lines) == 1, 'Ambiguous Omarchy boot entry')
    entry = re.fullmatch(r'(omarchy-[a-f0-9]{8})-(linux-omarchy-[a-f0-9]{12})\.conf', lines[0])
    require(entry, 'Unsupported Omarchy entry format')
    folder = boot / entry[1] / entry[2]
    current = (store / 'current/linux-omarchy').resolve(strict=True)
    require(current == store / 'images' / entry[2], 'Boot store and menu disagree')
    hashes = {}
    for name in ('vmlinuz', 'initramfs.img'):
        hashes[name] = digest(current / name)
        require(hashes[name] == digest(folder / name), f'Published {name} differs from boot store')

    original = conf.read_bytes()
    loader_hash = digest(loader)
    run('sbverify', '--cert', cert, loader)
    require(hashlib.blake2b(original).hexdigest().encode() in loader.read_bytes(),
            'Signed loader does not match Limine menu')
    new = render(original, folder, hashes)
    for command in ('sbattach', 'sbsign', 'sbverify'):
        require(shutil.which(command), f'Missing {command}')
    tool = shutil.which('limine')
    if not tool:
        require(shutil.which('bsdtar') and digest(PACKAGE, 'sha256') == SHA256,
                'Verified Limine enrollment tool unavailable')
    print(f'Verified standalone Limine and Omarchy image {folder.name}', flush=True)
    if check or original == new:
        return

    work = Path(tempfile.mkdtemp(prefix='leenium-limine-', dir=backups))
    print(f'Limine backup: {work}', flush=True)
    shutil.copyfile(conf, work / conf.name)
    shutil.copyfile(loader, work / loader.name)
    if not tool:
        run('bsdtar', '-xf', PACKAGE, '-C', work, 'usr/bin/limine')
        tool = work / 'usr/bin/limine'
    unsigned, signed = work / 'unsigned.efi', work / 'new.efi'
    shutil.copyfile(work / loader.name, unsigned)
    run('sbattach', '--remove', unsigned)
    checksum = hashlib.blake2b(new).hexdigest()
    run(tool, 'enroll-config', unsigned, checksum)
    run('sbsign', '--key', key, '--cert', cert, '--output', signed, unsigned)
    run('sbverify', '--cert', cert, signed)
    require(checksum.encode() in signed.read_bytes(), 'Config enrollment failed')
    require(conf.read_bytes() == original and digest(loader) == loader_hash
            and digest(work / loader.name) == loader_hash and (work / conf.name).read_bytes() == original,
            'Limine changed during update')
    with tempfile.TemporaryDirectory(dir=esp) as temp:
        stage = Path(temp)
        (stage / conf.name).write_bytes(new)
        shutil.copyfile(signed, stage / loader.name)
        os.sync()
        require((stage / conf.name).read_bytes() == new and digest(stage / loader.name) == digest(signed),
                'ESP staging failed')
        try:
            os.replace(stage / conf.name, conf)
            os.replace(stage / loader.name, loader)
            os.sync()
            run('sbverify', '--cert', cert, loader)
            require(conf.read_bytes() == new and digest(loader) == digest(signed), 'ESP verification failed')
        except BaseException:
            for file in (conf, loader):
                shutil.copyfile(work / file.name, stage / file.name)
                os.replace(stage / file.name, file)
            os.sync()
            raise


if __name__ == '__main__':
    try:
        require(sys.argv[1:] in (['--check'], ['--sync']), 'Expected --check or --sync')
        sync(Path('/boot'), Path('/var/lib/omarchy/boot'), Path('/var/lib/sbctl/keys/db'),
             '/var/tmp', sys.argv[1] == '--check')
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        sys.exit(f'Leenium Limine: {error}')
