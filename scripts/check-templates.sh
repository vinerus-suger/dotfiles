#!/usr/bin/env bash
# 全テンプレートを OS・WSL の組み合わせでレンダリングし、スクリプトと zsh の構文を検査する
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0

for variant in "false false" "true false" "false true"; do
  read -r is_wsl is_mac <<<"$variant"
  printf 'sourceDir = "%s"\n[data]\nis_wsl = %s\nis_mac = %s\nis_devcontainer = false\n' \
    "$repo" "$is_wsl" "$is_mac" >"$tmp/chezmoi.toml"
  echo "── is_wsl=$is_wsl is_mac=$is_mac"

  while IFS= read -r tmpl; do
    case $tmpl in */.chezmoi.toml.tmpl) continue ;; esac
    if ! chezmoi --config "$tmp/chezmoi.toml" --source "$repo" execute-template <"$tmpl" >"$tmp/out"; then
      echo "❌ render: ${tmpl#"$repo"/}"
      fail=1
      continue
    fi
    case $tmpl in
      *.sh.tmpl) shellcheck --severity=warning "$tmp/out" || { echo "❌ shellcheck: ${tmpl#"$repo"/}"; fail=1; } ;;
      *.zsh.tmpl) command -v zsh >/dev/null && { zsh -n "$tmp/out" || fail=1; } ;;
    esac
  done < <(find "$repo/home" -name '*.tmpl')
done

chezmoi --source "$repo" execute-template --init <"$repo/home/.chezmoi.toml.tmpl" >/dev/null || fail=1
[ "$fail" -eq 0 ] && echo "✅ templates OK"
exit "$fail"
