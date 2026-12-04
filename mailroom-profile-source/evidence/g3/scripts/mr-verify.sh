# sourced; mr_verify <logdir> <expected_passed>
mr_verify() {
  local D="$1" EP="$2"
  mkdir -p "$D"
  ! lsof -nP -iTCP:18765 -sTCP:LISTEN > "$D/port-before.txt" 2>&1 \
  && .venv/bin/pytest > "$D/pytest.log" 2>&1 \
  && .venv/bin/ruff check > "$D/ruff-check.log" 2>&1 \
  && .venv/bin/ruff format --check > "$D/ruff-format.log" 2>&1 \
  && python3 -I - "$D" "$EP" <<'PY'
import re, sys, pathlib
d, ep = pathlib.Path(sys.argv[1]), int(sys.argv[2])
last = [l for l in (d/"pytest.log").read_text(errors="replace").splitlines() if l.strip()][-1]
p = re.search(r"(\d+) passed", last); bad = re.search(r"\d+ (failed|error|errors)\b", last)
checks = {f"pytest passed={ep}": bool(p) and int(p.group(1)) == ep, "pytest no failed/error": not bad}
lines = [f"{k}: {'OK' if v else 'MISMATCH'}" for k,v in checks.items()] + [f"pytest summary: {last.strip('= ')}", "ruff check: exit 0", "ruff format --check: exit 0"]
(d/"summary.txt").write_text("\n".join(lines)+"\n"); print("\n".join(lines))
sys.exit(0 if all(checks.values()) else 1)
PY
}
