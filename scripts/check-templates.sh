#!/usr/bin/env bash
# 全テンプレートを OS・WSL の組み合わせでレンダリングし、スクリプトと zsh の構文を検査する
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0

if [ -n "${CI:-}" ] && ! command -v zsh >/dev/null; then
  echo "❌ zsh is required in CI"
  exit 1
fi

for variant in "false false false" "true false false" "false true false" "false false true"; do
  read -r is_wsl is_mac is_devcontainer <<<"$variant"
  printf 'sourceDir = "%s"\n[data]\nis_wsl = %s\nis_mac = %s\nis_devcontainer = %s\n' \
    "$repo" "$is_wsl" "$is_mac" "$is_devcontainer" >"$tmp/chezmoi.toml"
  echo "── is_wsl=$is_wsl is_mac=$is_mac is_devcontainer=$is_devcontainer"

  while IFS= read -r tmpl; do
    case $tmpl in */.chezmoi.toml.tmpl) continue ;; esac
    if ! chezmoi --config "$tmp/chezmoi.toml" --source "$repo" execute-template <"$tmpl" >"$tmp/out"; then
      echo "❌ render: ${tmpl#"$repo"/}"
      fail=1
      continue
    fi
    case $tmpl in
      *.sh.tmpl)
        # 対象外の OS では空になる
        if grep -q '[^[:space:]]' "$tmp/out"; then
          shellcheck --severity=warning "$tmp/out" || { echo "❌ shellcheck: ${tmpl#"$repo"/}"; fail=1; }
        fi
        ;;
      *.zsh.tmpl) command -v zsh >/dev/null && { zsh -n "$tmp/out" || fail=1; } ;;
    esac
  done < <(find "$repo/home" -name '*.tmpl')

  # git が読める形式か確認する
  chezmoi --config "$tmp/chezmoi.toml" --source "$repo" execute-template \
    <"$repo/home/dot_config/git/config.tmpl" >"$tmp/gitconfig"
  git config --file "$tmp/gitconfig" --list >/dev/null || fail=1

  chezmoi --config "$tmp/chezmoi.toml" --source "$repo" execute-template \
    <"$repo/home/dot_config/mise/config.toml.tmpl" |
    python3 -c 'import sys, tomllib; tomllib.loads(sys.stdin.read())' || fail=1
done

chezmoi --source "$repo" execute-template --init <"$repo/home/.chezmoi.toml.tmpl" >/dev/null || fail=1
[ "$fail" -eq 0 ] && echo "✅ templates OK"
exit "$fail"
