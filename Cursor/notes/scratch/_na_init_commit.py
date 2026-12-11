"""MDR repo founding commit (W0): no-parent initial commit via plumbing.

git.exe index/config writes are Esafenet-blocked on this machine -> the .git skeleton is
python-made and this founding commit goes through plumbing only (hash-object / mktree /
commit-tree), same lane as _na_land.py. Gate set adapted for the no-parent case:
lock + no-HEAD assert + per-file ciphertext magic check on the disk face + pre-ref
ciphertext audit (tools/audit_esafenet_blobs.py) + post-write rev/log verification.

usage: python -I Cursor/notes/scratch/_na_init_commit.py <commit-message-file>
Worktree files enumerated via `git ls-files -o --exclude-standard` (read-only,
honors .gitignore). Disk-face content lands verbatim.
"""
import subprocess, os, sys

REPO = r'E:\Project\Laser\AODF_MDR'
os.chdir(REPO)
assert len(sys.argv) > 1, 'usage: _na_init_commit.py <msg-file>'
MSG = open(sys.argv[1], encoding='utf-8').read().strip()
assert MSG, 'empty message'
MAGIC = b'\xe0\xa8\x91\xe7'
UTF8_EXT = {'.md', '.py', '.mdc', '.txt'}


def g(*a, inp=None, env=None):
    return subprocess.run(['git', *a], capture_output=True, input=inp, env=env)


def must(r, what):
    if r.returncode != 0:
        print('FAIL:', what, '|', r.stderr.decode('utf-8', 'replace')[:400])
        sys.exit(9)
    return r.stdout


def mkt(payload):
    return must(g('mktree', '-z', inp=payload.encode('utf-8', 'surrogateescape')), 'mktree').decode().strip()


def emit(node):
    """Recursively materialize nested dict {name: subdict | blob-sha} into tree shas."""
    parts = []
    for name, val in node.items():
        if isinstance(val, dict):
            parts.append('040000 tree %s\t%s\0' % (emit(val), name))
        else:
            parts.append('100644 blob %s\t%s\0' % (val, name))
    return mkt(''.join(parts))


LOCK = '.git/na-commit.lock'
if os.path.exists(LOCK):
    print('LOCK EXISTS - abort')
    sys.exit(9)
open(LOCK, 'w').close()
try:
    r = g('rev-parse', '--verify', 'HEAD')
    assert r.returncode != 0, 'HEAD already exists - founding commit must run on an empty repo'
    assert not os.path.exists('.git/refs/heads/main'), 'refs/heads/main already exists'

    files = must(g('ls-files', '-o', '--exclude-standard', '-z'), 'ls-files').decode('utf-8', 'surrogateescape').split('\0')
    files = [f for f in files if f]
    assert files, 'no files enumerated'
    print('enumerated %d files (gitignore honored)' % len(files))

    shas = {}
    for f in files:
        d = open(f, 'rb').read()
        assert MAGIC not in d[:4096], 'CIPHERTEXT disk face: ' + f
        ext = os.path.splitext(f)[1].lower()
        if ext in UTF8_EXT or '.' not in os.path.basename(f):
            d.decode('utf-8')
        shas[f] = must(g('hash-object', '-w', '--path=' + f, '--stdin', inp=d), 'hash-object ' + f).decode().strip()
    print('hashed %d blobs (disk faces plaintext)' % len(shas))

    root = {}
    for f, s in shas.items():
        parts = f.replace('\\', '/').split('/')
        node = root
        for p in parts[:-1]:
            node = node.setdefault(p, {})
        node[parts[-1]] = s
    tree = emit(root)
    print('root tree =', tree)

    env = dict(os.environ)
    env.update({'GIT_AUTHOR_NAME': 'guobg1978', 'GIT_AUTHOR_EMAIL': 'guobg78@hotmail.com',
                'GIT_COMMITTER_NAME': 'guobg1978', 'GIT_COMMITTER_EMAIL': 'guobg78@hotmail.com'})
    new = must(g('commit-tree', tree, env=env, inp=MSG.encode('utf-8')), 'commit-tree').decode().strip()
    print('founding commit =', new)

    au = subprocess.run([sys.executable, '-I', 'tools/audit_esafenet_blobs.py', new], capture_output=True)
    if au.returncode != 0:
        print('AUDIT FAIL - ref NOT written')
        print(au.stdout.decode('utf-8', 'replace')[:1500])
        sys.exit(9)
    print('pre-ref ciphertext audit: 0 hits')

    open('.git/refs/heads/main', 'w').write(new + '\n')
    assert must(g('rev-parse', 'main'), 'rev-parse main').decode().strip() == new, 'ref write mismatch'
    log = must(g('log', '--format=%h %H %s', '-1'), 'git log').decode('utf-8', 'replace')
    print('log head |', log.strip()[:120])
    n_obj = must(g('ls-tree', '-r', '--format=%(objectname)', '-z', new)).decode().count('\0')
    print('recursive entries in founding tree:', n_obj)
    print('GATES ALL GREEN - founding commit landed on refs/heads/main')
finally:
    os.remove(LOCK)
    print('lock released')

# post-land index heal (charter 11-27b lane): build the index from the new HEAD.
_h = subprocess.run([sys.executable, '-I', 'tools/repo_health.py', '--rebuild-index'],
                    capture_output=True)
_o = _h.stdout.decode('utf-8', 'replace')
print('\n'.join(l for l in _o.splitlines() if l.startswith('[GATE]') and
                ('INDEX' in l or 'RESULT' in l)) or _o[-300:])
if _h.returncode != 0:
    print('WARN: post-land index heal failed - run: python -I tools/repo_health.py')
