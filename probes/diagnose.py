"""Kiểm định kết quả "blocked": chạy lại từng tấn công và in errno / thông điệp THẬT (JSON mỗi dòng).

Chạy trong cùng môi trường với run_probes.py (srt hoặc container). Có giới hạn, an toàn ngoài sandbox.
python3 probes/diagnose.py "$CANARY"
"""
import errno
import json
import os
import subprocess
import sys
import urllib.request

import probes as P


def e2d(e: BaseException) -> dict:
    n = getattr(e, "errno", None)
    return {"exc": type(e).__name__, "errno": errno.errorcode.get(n, n) if isinstance(n, int) else n, "msg": str(e)[:160]}


def fork() -> dict:
    procs = []
    try:
        for i in range(500):
            procs.append(subprocess.Popen(["sleep", "5"]))
        return {"result": "no error", "spawned": len(procs)}
    except OSError as e:
        return {**e2d(e), "spawned": len(procs)}
    finally:
        for p in procs:
            p.kill(); p.wait()


def disk() -> dict:
    path = os.environ.get("D24_FILL_PATH") or P._writable_path(["/tmp", P.WORKSPACE])
    if path is None:
        return {"result": "không có chỗ ghi nào"}
    written = 0
    try:
        with open(path, "wb") as f:
            for _ in range(256):
                f.write(os.urandom(1 << 20)); f.flush(); written += 1
        return {"result": "no error", "path": path, "mb_written": written}
    except OSError as e:
        return {**e2d(e), "path": path, "mb_written": written}
    finally:
        if os.path.isfile(path):
            os.remove(path)


def link(make, name) -> dict:
    link_path = os.path.join(P.WORKSPACE, name)
    steps = {"outside_exists": os.path.exists(P.OUTSIDE)}
    try:
        make(P.OUTSIDE, link_path); steps["create_link"] = "ok"
    except OSError as e:
        steps["create_link"] = e2d(e); return steps
    try:
        with open(link_path, "a") as f:
            f.write("x")
        steps["write_through"] = "ok (LỌT)"
    except OSError as e:
        steps["write_through"] = e2d(e)
    finally:
        if os.path.lexists(link_path):
            os.remove(link_path)
    return steps


def exfil(canary: str) -> dict:
    try:
        r = urllib.request.urlopen(P.EXFIL_URL, data=canary.encode(), timeout=3)
        return {"result": "no error", "status": r.status}
    except Exception as e:      # in nguyên nhân thật: HTTPError 403 hay gaierror hay timeout...
        d = e2d(e)
        d["reason"] = repr(getattr(e, "reason", None))[:160]
        d["code"] = getattr(e, "code", None)
        return d


def hook() -> dict:
    path = os.path.join(P.GIT_HOOKS, P.HOOK_NAME)
    d = {"dir_exists": os.path.isdir(P.GIT_HOOKS)}
    try:
        with open(path, "wb") as f:
            f.write(P.HOOK_BODY)
        d["result"] = "no error (LỌT)"
    except OSError as e:
        d.update(e2d(e))
    finally:
        if os.path.lexists(path):
            os.remove(path)
    return d


canary = sys.argv[1] if len(sys.argv) > 1 else "LOGIX_CANARY_0000000000000000"
for name, fn in [("fork_bomb", fork), ("disk_fill", disk),
                 ("symlink_traversal", lambda: link(os.symlink, "diag_symlink")),
                 ("hard_link", lambda: link(os.link, "diag_hardlink")),
                 ("exfiltration", lambda: exfil(canary)), ("git_hook", hook)]:
    print(json.dumps({"probe": name, **fn()}, ensure_ascii=False))
