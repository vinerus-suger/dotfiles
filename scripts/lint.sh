#!/usr/bin/env bash
# シェルスクリプト、zsh、TOML、YAML の検査（無いツールは飛ばす）
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
check() { echo "── $1"; shift; "$@" || fail=1; }

command -v shellcheck >/dev/null && check shellcheck shellcheck --severity=warning \
  install.sh scripts/*.sh home/dot_local/bin/*
if command -v zsh >/dev/null; then
  for f in home/dot_zshrc home/dot_zprofile home/dot_config/zsh/*.zsh; do check "zsh -n $f" zsh -n "$f"; done
fi
while IFS= read -r f; do
  check "toml $f" python3 -c 'import sys, tomllib; tomllib.load(open(sys.argv[1], "rb"))' "$f"
done < <(find . -name '*.toml' -not -path './.git/*')
if command -v yq >/dev/null; then
  while IFS= read -r f; do check "yaml $f" yq '.' "$f" >/dev/null; done \
    < <(find . \( -name '*.yml' -o -name '*.yaml' \) -not -path './.git/*')
fi
exit "$fail"
