# CLAUDE.md

chezmoi で管理する個人の dotfiles。`.chezmoiroot` により `home/` が chezmoi のソース。構成は README.md を参照。
適用しないファイル（文書、検査、`Brewfile`）は `home/` の外に置く。

## 作業ルール

- `~/.local/share/chezmoi/` でブランチを切ったり編集したりしない（`chezmoi update` が壊れる）。別の場所に clone して作業する。
- `main` への直接 push は禁止。ブランチを切って PR を作り、CI が通ってからマージする。

## 設計上の注意

- starship の設定ファイルは直接管理しない。`home/.chezmoiscripts/run_once_after_35-setup-starship.sh.tmpl` がプリセットから生成する。
- `~/.gitconfig` は直接管理しない（`[user]` を上書きしないため）。`run_onchange_after_55-setup-gitconfig.sh.tmpl` が `git config --global` で書く。設定の削除は手動。
- テンプレートの変数（`is_wsl`、`is_mac`、`is_devcontainer`）は `home/.chezmoi.toml.tmpl` で定義する。
- リポジトリから消したファイルは、適用先には残る。

## zsh の設定

- `home/dot_config/zsh/NN-*.zsh` は番号順に読み込まれる。追加するときは役割ごとに分ける。
- zoxide と、入力候補・色付けのプラグインは順番に依存するので `dot_zshrc` の末尾に置く（`home/dot_zshrc`）。

## 変更の確認

```bash
./scripts/check-templates.sh   # テンプレートとスクリプト
./scripts/lint.sh              # シェル、zsh、TOML、YAML
```

CI のジョブ名は `main` の必須チェックに登録されている。macOS の Integration test は必須ではないので、Mac に影響する変更は結果を確認してからマージする。名前を変える場合は、ブランチ保護も合わせて変える。

`run_onchange_` と `run_once_` のスクリプトは、内容を変えると既存のマシンで再実行される。
