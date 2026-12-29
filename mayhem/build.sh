#!/usr/bin/env bash
# Build the cron-descriptor fuzz environment. Pure Python: nothing to compile. The interpreter,
# atheris and deps live in /opt/toolchains/python/venv (baked by mayhem/Dockerfile), so this runs
# offline and is idempotent. The project is installed EDITABLE, so atheris instruments
# /mayhem/cron_descriptor itself and an edited source is picked up on re-run.
set -euo pipefail
[ -n "${SOURCE_DATE_EPOCH:-}" ] || unset SOURCE_DATE_EPOCH
: "${SRC:=/mayhem}"
# Pure Python: there is no native code of ours to sanitize or give DWARF. The contract knobs are
# still honored/exported so any native extension pip builds (none today) would pick them up.
: "${SANITIZER_FLAGS=-fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer}"
: "${DEBUG_FLAGS:=-g -gdwarf-3}"
export CFLAGS="${CFLAGS:-} $SANITIZER_FLAGS $DEBUG_FLAGS"
PY=/opt/toolchains/python/venv/bin/python3
cd "$SRC"
"$PY" -m pip install --no-index --no-deps --no-build-isolation --no-cache-dir -e "$SRC"
# Fail the build now if a harness cannot import (atheris + project).
"$PY" -c 'import atheris, cron_descriptor; print("cron_descriptor", cron_descriptor.__version__)'
# Mayhem needs an ELF cmd: one tiny C launcher per atheris harness, built with the contract flags
# (DWARF 3, ASan+UBSan, halting) that execs the venv python on the harness script.
for h in fuzz_cron fuzz_locale; do
  chmod +x "mayhem/$h.py"
  $CC $SANITIZER_FLAGS $DEBUG_FLAGS -DSCRIPT="\"$SRC/mayhem/$h.py\"" mayhem/launcher.c -o "$SRC/$h"
done
