# syntax=docker/dockerfile:1.7
# Commit image for cron-descriptor (pure Python, atheris harnesses). Build from the repo root:
#   docker build -f mayhem/Dockerfile --build-arg COMMIT=$(git rev-parse HEAD) -t cron-descriptor-commit:test .
FROM ghcr.io/savantenvs/base:20261023

ARG COMMIT
ARG REPO_URL
ARG SOURCE_DATE_EPOCH
ARG SANITIZER_FLAGS
ARG MAYHEM_JOBS=

# Python toolchain + its package cache at a fixed, $HOME-independent prefix (SPEC 6.2 items 8/9, 6.5).
# --copies: the interpreter is a real file under /opt/toolchains, not a symlink to /usr/bin/python3.
# Everything the build needs (atheris, setuptools for the offline editable install, test deps) is
# installed here once, so mayhem/build.sh runs with no network.
USER root
RUN if [ -n "$SOURCE_DATE_EPOCH" ]; then repro-sources-list.sh; fi; \
    apt-get update && apt-get install -yq --no-install-recommends python3-venv \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /opt/toolchains/python \
 && python3 -m venv --copies /opt/toolchains/python/venv \
 && /opt/toolchains/python/venv/bin/pip install --no-cache-dir \
      atheris==3.1.0 setuptools==80.9.0 wheel babel typing_extensions pytest polib \
 && chown -R 2000:2000 /opt/toolchains/python && chmod -R a+rX /opt/toolchains/python

USER mayhem
WORKDIR /mayhem
COPY --chown=2000:2000 . /mayhem

RUN bash mayhem/build.sh
RUN if [ -f mayhem/test.sh ]; then bash mayhem/test.sh; else echo "no mayhem/test.sh"; fi

LABEL org.opencontainers.image.source="${REPO_URL}" \
      org.opencontainers.image.revision="${COMMIT}" \
      rlenv.tier="commit" \
      rlenv.source_date_epoch="${SOURCE_DATE_EPOCH}" \
      rlenv.user="mayhem"

USER mayhem
WORKDIR /mayhem
