"""Exercise signed menu updates on a disposable ESP with a throwaway certificate."""
import os
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

from omarchy.limine import PACKAGE, SHA256, digest, run, sync


def test_update():
    assert digest(PACKAGE, 'sha256') == SHA256
    with TemporaryDirectory() as tmp:
        root = Path(tmp)
        esp = root / 'EFI/LeeniumLimine'
        esp.mkdir(parents=True)
        run('bsdtar', '-xf', PACKAGE, '-C', root, 'usr/bin/limine', 'usr/share/limine/BOOTX64.EFI')
        run('openssl', 'req', '-new', '-x509', '-newkey', 'rsa:2048', '-nodes', '-quiet',
            '-subj', '/CN=Disposable/', '-keyout', root / 'db.key', '-out', root / 'db.pem')
        name = 'linux-omarchy-123456abcdef'
        folder = root / 'omarchy-12345678' / name
        folder.mkdir(parents=True)
        (root / 'entries').write_text(f'omarchy omarchy-12345678-{name}.conf Omarchy\n')
        (root / 'current').mkdir()
        (root / 'images').mkdir()
        (root / 'current/linux-omarchy').symlink_to(root / 'images' / name)
        store = root / 'images' / name
        store.mkdir()
        lines = ['/+Linux', '//Omarchy']
        for key, file in [('path', 'vmlinuz'), ('module_path', 'initramfs.img')]:
            (folder / file).write_text(file)
            (store / file).write_text(file)
            old = f'omarchy-12345678/linux-omarchy-aaaaaaaaaaaa/{file}'
            lines.append(f'    {key}: boot():/{old}#{digest(folder / file)}')
        menu = esp / 'limine.conf'
        loader = esp / 'limine.efi'
        tail = '//Snapshots\n///Snapshot 9\n' + lines[-1] + '\n//Windows\n'
        menu.write_text('\n'.join(lines) + '\n' + tail)
        image = root / 'usr/share/limine/BOOTX64.EFI'
        run(root / 'usr/bin/limine', 'enroll-config', image, digest(menu))
        run('sbsign', '--cert', root / 'db.pem', '--key', root / 'db.key', '--output', loader, image)
        args = (root, root, root, root)
        before = (digest(menu), digest(loader))
        sync(*args, True)
        assert before == (digest(menu), digest(loader))
        replace = os.replace

        def fail_once(src, dst):
            if dst == loader and digest(menu) != before[0]:
                raise OSError('simulated failure')
            replace(src, dst)

        with patch('os.replace', fail_once):
            try:
                sync(*args, False)
            except OSError as exc:
                assert str(exc) == 'simulated failure'
            else:
                raise AssertionError('rollback not exercised')
        assert before == (digest(menu), digest(loader))
        sync(*args, False)
        assert menu.read_text().count(name) == 2 and menu.read_text().endswith(tail)
        after = (digest(menu), digest(loader))
        sync(*args, False)
        assert after == (digest(menu), digest(loader))
        (folder / 'initramfs.img').write_text('mismatch')
        try:
            sync(*args, False)
        except ValueError as exc:
            assert 'differs' in str(exc)
        else:
            raise AssertionError('mismatched image accepted')


if __name__ == '__main__':
    test_update()
