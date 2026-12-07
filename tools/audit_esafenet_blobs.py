#!/usr/bin/env python3
"""Audit git blobs for Esafenet DLP ciphertext containers.

Background (BUILD_UNDER_ESAFENET.md / NEW-ARCH ruling 2026-11-20 §5): on this
project's machines the Esafenet DLP driver encrypts working-tree copies of
marked content while the git object store normally holds plaintext. A blob
whose payload starts with the Esafenet container magic ``e0 a8 91 e7`` (or
carries the literal driver signature near the head) means the *committed*
content itself is ciphertext - unreadable to unauthorized processes and to
CI, which breaks the "contracts live only in repo documents" rule. This
script scans every blob of a given commit and lists offenders.

Usage:
    python tools/audit_esafenet_blobs.py [COMMIT]   # default HEAD

Exit code 0 = clean, 1 = ciphertext blobs found (CI guard friendly).
Implementation note: requests are issued strictly one at a time against a
single ``git cat-file --batch`` process; pipelining all requests up front
deadlocks when a large blob response fills the stdout pipe before stdin
consumption.
"""

import subprocess
import sys

MAGIC = b"\xe0\xa8\x91\xe7"


def _iter_head_blobs(commit: str):
    out = subprocess.run(
        ["git", "ls-tree", "-r", "-z", commit],
        capture_output=True,
        check=True,
    ).stdout
    for rec in out.split(b"\0"):
        if not rec:
            continue
        meta, path = rec.split(b"\t", 1)
        mode, typ, sha = meta.decode("ascii").split()
        if typ == "blob":
            yield sha, path.decode("utf-8", "replace")


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass
    commit = sys.argv[1] if len(sys.argv) > 1 else "HEAD"
    entries = list(_iter_head_blobs(commit))

    p = subprocess.Popen(
        ["git", "cat-file", "--batch"],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
    )
    assert p.stdin is not None and p.stdout is not None

    offenders = []
    scanned = 0
    for sha, path in entries:
        p.stdin.write(sha.encode("ascii") + b"\n")
        p.stdin.flush()
        header = p.stdout.readline()  # "<sha> blob <size>\n"
        if not header:
            break
        size = int(header.strip().split()[-1])
        # Only the head of the payload is needed for the verdict, but the
        # stream must be drained exactly or the next response desyncs.
        head = p.stdout.read(min(size, 64))
        rest = size - len(head)
        while rest > 0:
            chunk = p.stdout.read(min(rest, 1 << 20))
            if not chunk:
                break
            rest -= len(chunk)
        p.stdout.read(1)  # trailing newline after each object
        scanned += 1
        # Verdict is the container magic at offset 0 only; matching the
        # literal word "Esafenet" false-positives on plaintext documents
        # that legitimately mention the driver (e.g. BUILD_UNDER_ESAFENET.md).
        if head[:4] == MAGIC:
            offenders.append((path, head[:4].hex()))
        if scanned % 2000 == 0:
            print("...scanned", scanned, "blobs")

    p.stdin.close()
    p.wait()
    print("audit commit:", commit)
    print("blobs scanned:", scanned)
    if offenders:
        print("CIPHERTEXT BLOBS:", len(offenders))
        for path, head in offenders:
            print("  %s  head=%s" % (path, head))
        return 1
    print("no ciphertext blobs found (blob layer plaintext)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
