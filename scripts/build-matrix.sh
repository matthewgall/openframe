#!/usr/bin/env bash
# Reproducible cross-compile matrix sweep for the release targets.
# Prints OK/FAIL per (GOOS, GOARCH[, GOARM]) pair for both cmd/ mains.
# The supported set in .goreleaser.yaml was derived from this sweep
# (go1.26.12, 2026-12-15). Rerun after Go upgrades or new dependencies.
set -u
cd "$(dirname "$0")/.."
combos=(
  "linux amd64" "linux arm64" "linux arm 6" "linux arm 7" "linux 386"
  "linux riscv64" "linux loong64" "linux ppc64" "linux ppc64le" "linux s390x"
  "linux mips" "linux mipsle" "linux mips64" "linux mips64le"
  "darwin amd64" "darwin arm64"
  "windows amd64" "windows 386" "windows arm64"
  "freebsd amd64" "freebsd arm64" "freebsd 386" "freebsd riscv64"
  "openbsd amd64" "openbsd arm64" "openbsd 386"
  "netbsd amd64" "netbsd arm64" "netbsd 386"
  "dragonfly amd64" "solaris amd64" "aix ppc64"
  "js wasm" "wasip1 wasm"
)
for combo in "${combos[@]}"; do
  # shellcheck disable=SC2086
  set -- $combo
  os=$1 arch=$2 arm=${3:-}
  out=$(CGO_ENABLED=0 GOOS=$os GOARCH=$arch GOARM=$arm \
    go build -o /dev/null ./cmd/openframe ./cmd/openframe-updater 2>&1)
  if [ -z "$out" ]; then
    printf 'OK    %s\n' "$combo"
  else
    printf 'FAIL  %s  (%s)\n' "$combo" "$(echo "$out" | head -1 | cut -c1-60)"
  fi
done
