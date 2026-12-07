# -*- coding: utf-8 -*-
"""na_push.py - git 税三件套之三（章程 §7 环境项 11-27b · 用户裁定 2026-11-27）。

NA 推送封装＝章程 §3「推前自检」的自动化：密文审计 → push（TLS 瞬断重试）→
ls-remote 验真 → 跟踪 ref 直写愈合（11-22 已知项：push 后 update_ref 拒写·truncate 直写恒愈）
→ 回执提醒。仅 NA 使用（章程 §6）；其它角色会话永不 push。

用法：
  python -I tools/na_push.py            # 全门禁＋推送
  python -I tools/na_push.py --dry-run  # 只跑推前门（审计＋ahead 面）不推送
退出码：0＝成功/无积压；9＝门禁失败或重试耗尽。
"""
import os, re, subprocess, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0')
TRANSIENT = (b'schannel', b'SSL', b'handshake', b'Could not resolve', b'Connection',
             b'timed out', b'RPC failed')


def g(*a):
    r = subprocess.run(['git', *a], cwd=ROOT, capture_output=True, env=ENV)
    return r


def read_tracking_ref(remote, branch):
    loose = os.path.join(ROOT, '.git', 'refs', 'remotes', remote, branch)
    if os.path.exists(loose):
        return open(loose, 'rb').read().decode().strip()
    packed = os.path.join(ROOT, '.git', 'packed-refs')
    if os.path.exists(packed):
        tail = 'refs/remotes/%s/%s' % (remote, branch)
        for line in open(packed, 'rb').read().decode('utf-8', 'replace').splitlines():
            if not line.startswith('#') and line.strip().endswith(tail):
                return line.split()[0]
    return None


def main():
    dry = '--dry-run' in sys.argv
    remote = sys.argv[sys.argv.index('--remote') + 1] if '--remote' in sys.argv else 'origin'
    branch = sys.argv[sys.argv.index('--branch') + 1] if '--branch' in sys.argv else 'main'

    r = g('rev-parse', 'HEAD')
    if r.returncode != 0:
        print('[PUSH] FAIL rev-parse |', r.stderr.decode('utf-8', 'replace')[:200]); sys.exit(9)
    head = r.stdout.decode().strip()
    print('[PUSH] HEAD %s  remote=%s/%s%s' % (head[:12], remote, branch, '  (dry-run)' if dry else ''))

    ref = read_tracking_ref(remote, branch)
    if ref == head:
        print('[PUSH] up-to-date with %s/%s (ahead=0) - nothing to push' % (remote, branch))
        return
    ahead = g('rev-list', '--count', '%s/%s..%s' % (remote, branch, head) if ref else head)
    n_ahead = ahead.stdout.decode().strip() if ahead.returncode == 0 else '?'
    print('[PUSH] local tracking ref %s - ahead=%s' % ((ref[:12] if ref else 'missing'), n_ahead))

    au = subprocess.run([sys.executable, '-I', 'tools/audit_esafenet_blobs.py', head],
                        cwd=ROOT, capture_output=True)
    out = au.stdout.decode('utf-8', 'replace')
    if au.returncode != 0 or 'no ciphertext blobs found' not in out:
        print('[PUSH] FAIL pre-push ciphertext audit (charter §3)'); print(out[-1200:]); sys.exit(9)
    print('[PUSH] pre-push audit: 0 ciphertext hits')

    if dry:
        print('[PUSH] DRY-RUN - gates green, push skipped')
        return

    pushed, last_err = False, b''
    for attempt in (1, 2, 3):
        r = g('push', remote, branch)
        both = r.stdout + b'\n' + r.stderr  # git prints the 'To <url>' progress block on stderr
        okline = re.search(rb'[0-9a-f]+\.\.[0-9a-f]+\s+%s -> %s' % (branch.encode(), branch.encode()), both)
        if okline:
            print('[PUSH] pushed:', okline.group(0).decode())
            pushed = True
            break
        if b'Everything up-to-date' in both:
            print('[PUSH] remote says up-to-date')
            pushed = True
            break
        last_err = r.stderr
        if any(m in r.stderr for m in TRANSIENT) and attempt < 3:
            wait = 2 * attempt
            print('[PUSH] transient failure (attempt %d), retry in %ds |' % (attempt, wait),
                  r.stderr.decode('utf-8', 'replace')[:150].strip())
            time.sleep(wait)
            continue
        break
    if not pushed:
        print('[PUSH] FAIL after retries |', last_err.decode('utf-8', 'replace')[:400]); sys.exit(9)

    verified = False
    for attempt in (1, 2, 3):
        r = g('ls-remote', remote, 'refs/heads/%s' % branch)
        if r.returncode == 0:
            line = next((l for l in r.stdout.decode().splitlines()
                         if l.strip().endswith('refs/heads/%s' % branch)), '')
            remote_hash = line.split()[0] if line else ''
            if remote_hash == head:
                verified = True
                break
            print('[PUSH] ls-remote mismatch: %s vs HEAD %s' % (remote_hash[:12], head[:12]))
        if attempt < 3:
            print('[PUSH] ls-remote transient (attempt %d), retry in %ds' % (attempt, 2 * attempt))
            time.sleep(2 * attempt)
    if not verified:
        print('[PUSH] FAIL ls-remote verify - DO NOT record receipt'); sys.exit(9)
    print('[PUSH] ls-remote verified: %s/%s == HEAD' % (remote, branch))

    loose = os.path.join(ROOT, '.git', 'refs', 'remotes', remote, branch)
    os.makedirs(os.path.dirname(loose), exist_ok=True)
    tmp = loose + '.heal'
    open(tmp, 'w').write(head + '\n')
    os.replace(tmp, loose)
    print('[PUSH] tracking ref healed (direct write)')

    print('[PUSH] RESULT OK - receipt duty: board rev row with batch number')


if __name__ == '__main__':
    main()
