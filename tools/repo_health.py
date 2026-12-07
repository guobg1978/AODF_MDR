# -*- coding: utf-8 -*-
"""repo_health.py - git 税三件套之一（章程 §7 环境项 11-27b · 用户裁定 2026-11-27）。

python-only 读路径闸门＋索引自愈（git.exe 的索引/ref 写路径被进程级拦截，见章程 11-27a；
本工具所有 git 调用均为只读 plumbing 或 --no-optional-locks，写 .git 仅限索引重建一种）。

用法：
  python -I tools/repo_health.py                # 开场闸门（索引旧则自动重建＝自愈）
  python -I tools/repo_health.py --no-heal      # 只报不修
  python -I tools/repo_health.py --rebuild-index # 无条件重建索引（落库管道尾挂点）

判词行（脚本可 grep 的稳定前缀 [GATE]）：
  HEAD / REMOTE / INDEX / WORKTREE / UNTRACKED / CIPHERTEXT-SPOT / RESULT
退出码：0＝PASS；9＝FAIL（密文命中·索引不可修·git 读失败）。
"""
import os, re, struct, subprocess, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GITDIR = os.path.join(ROOT, '.git')
MAGIC = b'\xe0\xa8\x91\xe7'  # Esafenet ciphertext header
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0')


def g(*a, inp=None):
    r = subprocess.run(['git', *a], cwd=ROOT, capture_output=True, env=ENV, input=inp)
    if r.returncode != 0:
        print('[GATE] GIT-READ-FAIL', ' '.join(a[:2]), '|', r.stderr.decode('utf-8', 'replace')[:200])
        sys.exit(9)
    return r.stdout


def read_index(idx):
    """Parse DIRC v2/v3 index -> dict path -> (mode:int, sha:str, stage:int, stat10:tuple)."""
    raw = open(idx, 'rb').read()
    assert raw[:4] == b'DIRC', 'not an index file'
    ver = int.from_bytes(raw[4:8], 'big')
    assert ver in (2, 3), 'index v%d unsupported' % ver
    n = int.from_bytes(raw[8:12], 'big')
    off, ents = 12, {}
    for _ in range(n):
        mode = int.from_bytes(raw[off + 24:off + 28], 'big')
        sha = raw[off + 40:off + 60].hex()
        flags = int.from_bytes(raw[off + 60:off + 62], 'big')
        stage = (flags >> 12) & 0x3
        start = off + 62
        if ver == 3 and flags & 0x4000:      # extended flags (skip-worktree etc.)
            start += 2
        namelen = flags & 0xFFF
        if namelen < 0xFFF:
            name = raw[start:start + namelen]
            consumed = 62 + namelen
        else:
            endx = raw.index(b'\0', start)
            name = raw[start:endx]
            consumed = 62 + (endx - start)
        path = name.decode('utf-8', 'surrogateescape')
        stat10 = struct.unpack('>10I', raw[off:off + 40])
        off += consumed + (8 - consumed % 8)
        ents[path] = (mode, sha, stage, stat10)
    return ents


def ls_tree_head(head):
    """HEAD tree -> dict path -> (mode:int, sha:str)."""
    out = {}
    for rec in g('ls-tree', '-r', '-z', head).split(b'\0'):
        if not rec:
            continue
        meta, path = rec.split(b'\t', 1)
        mode, typ, sha = meta.split(b' ')
        assert typ == b'blob'
        out[path.decode('utf-8', 'surrogateescape')] = (int(mode, 8), sha.decode())
    return out


def rebuild_index(head):
    """Rebuild .git/index v2 directly from HEAD tree (11-27a doctrine; never touches the worktree)."""
    tree = ls_tree_head(head)
    entries = []
    for path in sorted(tree):
        mode_i, sha = tree[path]
        p = os.path.join(ROOT, path)
        st = os.stat(p)
        entries.append((path.encode('utf-8', 'surrogateescape'), mode_i, sha, st))
    buf = bytearray(b'DIRC')
    buf += struct.pack('>II', 2, len(entries))
    for nb, mode_i, sha, st in entries:
        pe = bytearray()
        fields = [int(st.st_ctime), st.st_ctime_ns % 10 ** 9,
                  int(st.st_mtime), st.st_mtime_ns % 10 ** 9,
                  0, 0, mode_i, 0, 0, st.st_size & 0xFFFFFFFF]
        for f in fields:
            pe += struct.pack('>I', f & 0xFFFFFFFF)
        pe += bytes.fromhex(sha)
        flags = min(len(nb), 0xFFF)
        pe += struct.pack('>H', flags)
        pe += nb
        pe += b'\0' * (8 - len(pe) % 8)
        buf += pe
    buf += _sha1(bytes(buf))
    idx = os.path.join(GITDIR, 'index')
    open(idx, 'wb').write(bytes(buf))
    # self-check: re-parse and compare against HEAD tree
    got = {p: (m, s) for p, (m, s, _stg, _s10) in read_index(idx).items()}
    assert got == tree, 'rebuild self-check failed'
    # independent check: write-tree must reproduce HEAD tree (object writes never blocked; tolerate failure)
    wt = subprocess.run(['git', 'write-tree'], cwd=ROOT, capture_output=True, env=ENV)
    if wt.returncode == 0:
        ht = subprocess.run(['git', 'rev-parse', head + '^{tree}'], cwd=ROOT, capture_output=True, env=ENV)
        if ht.returncode == 0 and wt.stdout.strip() == ht.stdout.strip():
            return len(entries), True
        return len(entries), False
    print('[GATE] WARN write-tree verify skipped |', wt.stderr.decode('utf-8', 'replace')[:120])
    return len(entries), False


def _sha1(b):
    import hashlib
    return hashlib.sha1(b).digest()


def read_remote_ref(remote, branch):
    loose = os.path.join(GITDIR, 'refs', 'remotes', remote, branch)
    if os.path.exists(loose):
        return open(loose, 'rb').read().decode().strip(), 'loose'
    packed = os.path.join(GITDIR, 'packed-refs')
    if os.path.exists(packed):
        for line in open(packed, 'rb').read().decode('utf-8', 'replace').splitlines():
            if line.strip().endswith('refs/remotes/%s/%s' % (remote, branch)) and not line.startswith('#'):
                return line.split()[0], 'packed'
    return None, 'missing'


def main():
    heal = '--no-heal' not in sys.argv
    force_rebuild = '--rebuild-index' in sys.argv
    remote, branch = 'origin', 'main'
    fails = []

    head = g('rev-parse', 'HEAD').decode().strip()
    print('[GATE] HEAD %s tree %s' % (head[:12], g('rev-parse', head + '^{tree}').decode().strip()[:12]))

    ref, how = read_remote_ref(remote, branch)
    if ref is None:
        print('[GATE] REMOTE tracking ref missing (%s/%s)' % (remote, branch))
        fails.append('remote-ref-missing')
    else:
        ahead = int(g('rev-list', '--count', '%s/%s..%s' % (remote, branch, head)).decode().strip())
        behind = int(g('rev-list', '--count', '%s..%s/%s' % (head, remote, branch)).decode().strip())
        sync = 'SYNCED' if (ref == head and ahead == 0 and behind == 0) else 'DIVERGED'
        print('[GATE] REMOTE %s/%s=%s (%s) ahead=%d behind=%d %s'
              % (remote, branch, ref[:12], how, ahead, behind, sync))

    head_tree = ls_tree_head(head)
    idx_path = os.path.join(GITDIR, 'index')
    if not os.path.exists(idx_path):
        print('[GATE] INDEX missing - rebuilding')
        n, ok = rebuild_index(head)
        print('[GATE] INDEX-HEALED rebuilt %d entries (write-tree %s)' % (n, 'OK' if ok else 'UNVERIFIED'))
    else:
        idx = read_index(idx_path)
        imap = {p: (m, s) for p, (m, s, stg, _s10) in idx.items() if stg == 0}
        stages = [p for p, (_m, _s, stg, _s10) in idx.items() if stg != 0]
        idx_only = sorted(set(imap) - set(head_tree))
        head_only = sorted(set(head_tree) - set(imap))
        mism = sorted(p for p in set(imap) & set(head_tree) if imap[p] != head_tree[p])
        stale = bool(idx_only or head_only or mism or stages)
        if force_rebuild:
            n, ok = rebuild_index(head)
            print('[GATE] INDEX-REBUILT (forced) %d entries (write-tree %s)' % (n, 'OK' if ok else 'UNVERIFIED'))
            if not ok:
                fails.append('write-tree-unverified')
        elif stale:
            print('[GATE] INDEX STALE (idx-only=%d head-only=%d mismatch=%d conflicts=%d)'
                  % (len(idx_only), len(head_only), len(mism), len(stages)))
            if heal:
                n, ok = rebuild_index(head)
                print('[GATE] INDEX-HEALED rebuilt %d entries (write-tree %s)' % (n, 'OK' if ok else 'UNVERIFIED'))
                if not ok:
                    fails.append('write-tree-unverified')
            else:
                fails.append('index-stale-no-heal')
        else:
            print('[GATE] INDEX CLEAN (%d entries)' % len(idx))

    if not fails or not any(f.startswith(('index', 'git')) for f in fails):
        idx = read_index(idx_path)  # fresh read: reflects any heal/rebuild above
        modified, missing, nonreg, suspects = [], [], [], []
        for path, (mode, sha, stg, s10) in sorted(idx.items()):
            if stg != 0 or mode not in (0o100644, 0o100755):
                nonreg.append(path)
                continue
            p = os.path.join(ROOT, path)
            try:
                st = os.stat(p)
            except OSError:
                missing.append(path)
                continue
            cur = (int(st.st_ctime), st.st_ctime_ns % 10 ** 9,
                   int(st.st_mtime), st.st_mtime_ns % 10 ** 9, st.st_size & 0xFFFFFFFF)
            if cur == (s10[0], s10[1], s10[2], s10[3], s10[9]):
                continue
            suspects.append(path)
        # batch rehash of stat-suspects: ONE hash-object --stdin-paths subprocess (per-file spawns
        # cost ~1s each under the security driver - batched keeps the gate at seconds)
        got = {}
        if suspects:
            payload = b''.join(p.encode('utf-8', 'surrogateescape') + b'\n' for p in suspects)
            r = subprocess.run(['git', 'hash-object', '--stdin-paths'], cwd=ROOT,
                               capture_output=True, env=ENV, input=payload)
            if r.returncode == 0:
                lines = r.stdout.decode().split()
                assert len(lines) == len(suspects), 'hash-object batch count mismatch'
                got = dict(zip(suspects, lines))
            else:
                print('[GATE] WARN batch rehash failed, per-file fallback |',
                      r.stderr.decode('utf-8', 'replace')[:120])
                for p in suspects:
                    got[p] = g('hash-object', '--path=' + p,
                               os.path.join(ROOT, p)).decode().strip()
        rehash = len(got)
        for p, h in got.items():
            if h != idx[p][1]:
                modified.append(p)
        print('[GATE] WORKTREE rehashed=%d real-modified=%d missing=%d non-regular=%d'
              % (rehash, len(modified), len(missing), len(nonreg)))
        for p in modified[:10]:
            print('[GATE]   M ' + p)
        for p in missing[:10]:
            print('[GATE]   D ' + p)

    st_out = g('--no-optional-locks', 'status', '--porcelain', '--untracked-files=normal').decode('utf-8', 'replace')
    unt = [l[3:] for l in st_out.splitlines() if l.startswith('?? ')]
    print('[GATE] UNTRACKED %d%s' % (len(unt), (' top: ' + ', '.join(unt[:8])) if unt else ''))

    paths = sorted(p for p, (m, _s, _stg, _s10) in idx.items() if m in (0o100644, 0o100755))
    step = max(1, len(paths) // 20)
    samples, hits = 0, 0
    for p in paths[::step][:20]:
        fp = os.path.join(ROOT, p)
        try:
            with open(fp, 'rb') as fh:
                if MAGIC in fh.read(4096):
                    hits += 1
                    print('[GATE]   CIPHER ' + p)
            samples += 1
        except OSError:
            pass
    print('[GATE] CIPHERTEXT-SPOT %d samples %d hits' % (samples, hits))
    if hits:
        fails.append('ciphertext-spot-hit')

    if fails:
        print('[GATE] RESULT FAIL: ' + ', '.join(fails))
        sys.exit(9)
    print('[GATE] RESULT PASS')


if __name__ == '__main__':
    main()
