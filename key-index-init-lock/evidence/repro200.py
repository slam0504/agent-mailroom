"""200 輪重現：每輪新目錄，N 個獨立程序同時首次 record()，主程序以 lookup() 逐筆查回驗證。
用法：uv run python repro200.py <runs> <workers> <runs_dir>"""
import collections, secrets, shutil, sys, tempfile, traceback
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import agent_mailroom.identity as ident
from agent_mailroom.identity import KeyIndex


def rec(d, m, key):
    try:
        KeyIndex(Path(d)).record(room_id="r", member_name=m, runtime="claude",
                                 profile_id="default", terminal_id="t-" + m, session_key=key)
        return None
    except Exception as e:
        tb = traceback.extract_tb(e.__traceback__)
        return f"{type(e).__name__}: {e} @ " + " <- ".join(f"{f.name}:{f.lineno}:{f.line}" for f in tb[-2:])


if __name__ == "__main__":
    runs, workers, base = int(sys.argv[1]), int(sys.argv[2]), Path(sys.argv[3])
    base.mkdir(parents=True, exist_ok=True)
    print("identity module:", ident.__file__)
    exc_c = collections.Counter(); failed_runs = lookup_fail = exc_total = 0
    with ProcessPoolExecutor(max_workers=workers) as pool:
        for _ in range(runs):
            d = tempfile.mkdtemp(dir=base)
            names = [f"m{j}" for j in range(workers)]
            keys = {n: "session_" + secrets.token_hex(16) for n in names}
            res = list(pool.map(rec, [d] * workers, names, [keys[n] for n in names]))
            errs = [r for r in res if r]
            exc_total += len(errs); exc_c.update(errs)
            bad = 0
            idx = KeyIndex(Path(d))
            for n in names:
                rows = idx.lookup(runtime="claude", profile_id="default", terminal_id="t-" + n, room_id="r")
                if not (len(rows) == 1 and rows[0]["member_name"] == n
                        and rows[0]["terminal_id"] == "t-" + n and rows[0]["session_key"] == keys[n]):
                    bad += 1
            lookup_fail += bad
            failed_runs += bool(errs or bad)
            shutil.rmtree(d, ignore_errors=True)
    print(f"runs={runs} workers={workers} failed_runs={failed_runs} exceptions={exc_total} lookup_failures={lookup_fail}")
    for k, v in exc_c.most_common(): print(v, k)
