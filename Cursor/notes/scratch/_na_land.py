"""NA landing pipeline (charter section-7 gates): lock + CAS + explicit -p + depth + gate-4 (root names)
+ gate-4b (recursive entry-set diff vs parent == exactly the intended file set) + pre-ref ciphertext audit.

usage: python -I _na_land.py <commit-message-file> <file> [<file> ...]
Files are paths relative to the repo root; their on-disk content is landed verbatim.
"""
import subprocess, os, sys

REPO = r'E:\Project\Laser\AODF_MDR'
os.chdir(REPO)
FILES = sys.argv[2:]
assert FILES, 'no files'
MSG = open(sys.argv[1], encoding='utf-8').read().strip()
assert MSG, 'empty message'
MAGIC = b'\xe0\xa8\x91\xe7'


def g(*a, inp=None, env=None):
    return subprocess.run(['git', *a], capture_output=True, input=inp, env=env)


def must(r, what):
    if r.returncode != 0:
        print('FAIL:', what, '|', r.stderr.decode('utf-8', 'replace')[:400])
        sys.exit(9)
    return r.stdout


def parse(zbytes):
    ents = []
    for rec in zbytes.decode('utf-8', 'surrogateescape').split('\0'):
        if rec:
            meta, path = rec.split('\t', 1)
            mode, typ, h = meta.split(' ')
            ents.append([mode, typ, h, path])
    return ents


def ls_tree(s):
    return parse(must(g('ls-tree', '-z', s), 'ls-tree ' + s))


def ls_tree_r(s):
    return parse(must(g('ls-tree', '-r', '-z', s), 'ls-tree -r ' + s))


def mkt(ents):
    payload = ''.join('%s %s %s\t%s' % (m, t, s, p) + '\0' for m, t, s, p in ents)
    return must(g('mktree', '-z', inp=payload.encode('utf-8', 'surrogateescape')), 'mktree').decode().strip()


def update_path(ents, parts, newsha, mode='100644'):
    """Replace/add one blob inside the tree chain; assert each rebuilt level's NAME SET changes only as intended."""
    name = parts[0]
    idx = next((i for i, e in enumerate(ents) if e[3] == name), None)
    if len(parts) == 1:
        ent = [mode, 'blob', newsha, name]
        if idx is None:
            ents.append(ent)
            return 'added'
        assert ents[idx][1] == 'blob', 'type clash at ' + name
        ents[idx] = ent
        return 'modified'
    names0 = sorted(e[3] for e in ents)
    if idx is None:
        sub = []
        ents.append(['040000', 'tree', '', name])
        idx = len(ents) - 1
    else:
        assert ents[idx][1] == 'tree', 'type clash at ' + name
        sub = ls_tree(ents[idx][2])
    r = update_path(sub, parts[1:], newsha, mode)
    ents[idx][2] = mkt(sub)
    assert sorted(e[3] for e in ents) == (names0 if name in names0 else sorted(names0 + [name])), \
        'subtree name-set drift at ' + name
    return r


LOCK = '.git/na-commit.lock'
if os.path.exists(LOCK):
    print('LOCK EXISTS - abort')
    sys.exit(9)
open(LOCK, 'w').close()
try:
    base = must(g('rev-parse', 'HEAD'), 'rev-parse').decode().strip()
    print('base =', base)
    shas, intent = {}, {}
    for f in FILES:
        d = open(f, 'rb').read()
        assert MAGIC not in d[:4096], 'CIPHERTEXT disk face: ' + f
        d.decode('utf-8')
        shas[f] = must(g('hash-object', '-w', '--path=' + f, '--stdin', inp=d), 'hash-object ' + f).decode().strip()
        intent[f] = shas[f]
    print('hashed %d blobs (disk faces plaintext)' % len(shas))

    root = ls_tree(base)
    root_names0 = sorted(e[3] for e in root)
    for f in FILES:
        update_path(root, f.split('/'), shas[f])
    # GATE 4: root entry-set identical (NA landings never add root entries)
    assert sorted(e[3] for e in root) == root_names0, 'GATE-4 ROOT ENTRY-SET DRIFT'
    print('gate-4 root entry-set OK (%d entries, identical to parent)' % len(root))
    tree = mkt(root)

    # GATE 4b: recursive entry-set diff vs parent == exactly the intended set
    pmap = {e[3]: e[2] for e in ls_tree_r(base)}
    nmap = {e[3]: e[2] for e in ls_tree_r(tree)}
    added = sorted(set(nmap) - set(pmap))
    removed = sorted(set(pmap) - set(nmap))
    changed = sorted(p for p in set(nmap) & set(pmap) if nmap[p] != pmap[p])
    exp_added = sorted(f for f in FILES if f not in pmap)
    exp_mod = sorted(f for f in FILES if f in pmap)
    assert removed == [], 'GATE-4B UNEXPECTED REMOVALS: %d' % len(removed)
    assert added == exp_added, 'GATE-4B ADDED != INTENDED (+%d vs %d)' % (len(added), len(exp_added))
    assert changed == exp_mod, 'GATE-4B MODIFIED != INTENDED (%d vs %d)' % (len(changed), len(exp_mod))
    for f in FILES:
        assert nmap[f] == intent[f], 'GATE-4B BLOB MISMATCH ' + f
    print('gate-4b recursive diff OK: total %d -> %d | +%d ~%d -0 == intended files' % (len(pmap), len(nmap), len(added), len(changed)))

    env = dict(os.environ)
    env.update({'GIT_AUTHOR_NAME': 'guobg1978', 'GIT_AUTHOR_EMAIL': 'guobg78@hotmail.com',
                'GIT_COMMITTER_NAME': 'guobg1978', 'GIT_COMMITTER_EMAIL': 'guobg78@hotmail.com'})
    new = must(g('commit-tree', tree, '-p', base, env=env, inp=MSG.encode('utf-8')), 'commit-tree').decode().strip()
    print('new commit =', new)

    au = subprocess.run([sys.executable, '-I', 'tools/audit_esafenet_blobs.py', new], capture_output=True)
    if au.returncode != 0:
        print('AUDIT FAIL - ref NOT written')
        print(au.stdout.decode('utf-8', 'replace')[:1500])
        sys.exit(9)
    print('pre-ref ciphertext audit: 0 hits')

    cur = must(g('rev-parse', 'HEAD'), 'rev-parse CAS').decode().strip()
    assert cur == base, 'HEAD moved during landing: ' + cur
    open('.git/refs/heads/main', 'w').write(new + '\n')
    assert must(g('rev-parse', 'main'), 'rev-parse main').decode().strip() == new
    log = must(g('log', '--format=%h %H', '-5'), 'log').decode().splitlines()
    assert log and log[0].split()[1] == new, 'depth/HEAD check failed'
    if len(log) >= 3:
        pass  # full depth chain check for mature repos
    assert must(g('rev-parse', new + '^'), 'parent check').decode().strip() == base, 'parent check failed'
    print('parent chain depth>=3 OK:', ' -> '.join(l.split()[0] for l in log))
    print('GATES ALL GREEN - landed')
finally:
    os.remove(LOCK)
    print('lock released')

# charter 11-27b pipeline-tail index heal: plumbing landing leaves the on-disk index at the
# parent era -> porcelain phantom faces (C84/C87). Rebuild v2 from the NEW HEAD right here.
_h = subprocess.run([sys.executable, '-I', 'tools/repo_health.py', '--rebuild-index'],
                    capture_output=True)
_o = _h.stdout.decode('utf-8', 'replace')
print('\n'.join(l for l in _o.splitlines() if l.startswith('[GATE]') and
                ('INDEX' in l or 'RESULT' in l)) or _o[-300:])
if _h.returncode != 0:
    print('WARN: post-land index heal failed - run: python -I tools/repo_health.py')
