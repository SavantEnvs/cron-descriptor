#!/usr/bin/env bash
# RUN cron-descriptor's own pytest suite (known cron expression -> known description assertions).
# Nothing to build here: build.sh installed the project (editable) into the venv.
# Counts come from pytest's own summary line; if the interpreter is neutered or prints no summary,
# the run is reported as a failure.
set -uo pipefail
[ -n "${SOURCE_DATE_EPOCH:-}" ] || unset SOURCE_DATE_EPOCH
: "${SRC:=/mayhem}"
cd "$SRC"

emit_ctrf() {
  local tool="$1" passed="$2" failed="$3" skipped="${4:-0}" pending="${5:-0}" other="${6:-0}"
  local tests=$(( passed + failed + skipped + pending + other ))
  cat > "${CTRF_REPORT:-$SRC/ctrf-report.json}" <<JSON
{
  "results": {
    "tool": { "name": "$tool" },
    "summary": {
      "tests": $tests,
      "passed": $passed,
      "failed": $failed,
      "pending": $pending,
      "skipped": $skipped,
      "other": $other
    }
  }
}
JSON
  printf 'CTRF {"results":{"tool":{"name":"%s"},"summary":{"tests":%d,"passed":%d,"failed":%d,"pending":%d,"skipped":%d,"other":%d}}}\n' \
    "$tool" "$tests" "$passed" "$failed" "$pending" "$skipped" "$other"
  [ "$failed" -eq 0 ]
}

PY=/opt/toolchains/python/venv/bin/python3
[ -x "$PY" ] || { echo "missing $PY (Dockerfile bug)" >&2; emit_ctrf pytest 0 1; exit 1; }

out=$("$PY" -m pytest -q -p no:cacheprovider -p no:randomly tests 2>&1)
rc=$?
echo "$out" | tail -15
summary=$(echo "$out" | tail -1)
num() { echo "$summary" | grep -oE "[0-9]+ $1" | grep -oE '^[0-9]+' || echo 0; }
passed=$(num passed); failed=$(( $(num failed) + $(num error) )); skipped=$(num skipped)
if [ $(( passed + failed + skipped )) -eq 0 ] || { [ "$rc" -ne 0 ] && [ "$failed" -eq 0 ]; }; then
  echo "pytest produced no usable summary (rc=$rc)" >&2
  failed=$(( failed + 1 ))
fi
emit_ctrf pytest "$passed" "$failed" "$skipped"
