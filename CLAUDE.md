# CLAUDE.md

chezmoi で管理する個人の dotfiles。`.chezmoiroot` により `home/` が chezmoi のソース。構成は README.md を参照。
適用しないファイル（文書、検査、`Brewfile`）は `home/` の外に置く。

## 作業ルール

- `~/.local/share/chezmoi/` でブランチを切ったり編集したりしない（`chezmoi update` が壊れる）。別の場所に clone して作業する。
- `main` への直接 push は禁止。ブランチを切って PR を作り、CI が通ってからマージする。

## 設計方針

- 設定はスクリプトで書き込まず、ファイルとして `home/` に置く（消せば反映される）。
- スクリプトは、ファイルでは表せないことだけに使う（パッケージ、mise install、デフォルトシェル）。
- Linux が基本、Mac は例外。
- CLI ツールは mise（`home/dot_config/mise/config.toml.tmpl`、バージョンは固定せず `latest`）。mise にない土台だけを `packages/apt.txt` と `Brewfile` に書き、両方をそろえる。
- mise の設定ファイル名から `.tmpl` を外さない（リポジトリ内の設定として認識され、trust が必要になる）。
- マシン固有の値（ユーザー情報、秘密情報）は管理しない。範囲は README.md の「管理する範囲」。
- テンプレートの変数（`is_wsl`、`is_mac`、`is_devcontainer`）は `home/.chezmoi.toml.tmpl` で定義する。
- `home/dot_config/starship.toml` は `starship preset gruvbox-rainbow` の出力。
- リポジトリから消したファイルは、適用先には残る。

## zsh の設定

- `home/dot_config/zsh/NN-*.zsh` は番号順に読み込まれる。追加するときは役割ごとに分ける。
- zoxide と、入力候補・色付けのプラグインは順番に依存するので `dot_zshrc` の末尾に置く（`home/dot_zshrc`）。

## 変更の確認

```bash
./scripts/check-templates.sh   # テンプレートとスクリプト
./scripts/lint.sh              # シェル、zsh、TOML、YAML
```

CI のジョブ名は `main` の必須チェックに登録されている。macOS の Integration test は手動でだけ実行する。Mac に影響する変更は `gh workflow run test.yml --ref <ブランチ>` で実行し、結果を確認してからマージする。名前を変える場合は、ブランチ保護も合わせて変える。

`run_onchange_` と `run_once_` のスクリプトは、内容を変えると既存のマシンで再実行される。
